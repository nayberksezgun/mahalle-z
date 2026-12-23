#!/usr/bin/env python3
"""Bölge haritalarını hafifletip paketler (godot/*.pck).
1) eski araba/yıkıntı/enkaz üçgenlerini (susler.gd'nin zaten gizlediği) haritadan çıkarır, 2) teğet, gölge kopyası ve LOD'suz içe aktarır,
3) paketi yeniden kurar; eski betik kopyalarını almaz. Kaynak: /home/claude/proj/godot (bölge glb'leri) ve godot-proje (sessiz_vadi).
Kullanım: python3 bolge_paket.py <cikti_klasoru> [bölge ...]"""
import json,struct,sys,os,math,glob,shutil,subprocess
import numpy as np
KOK=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')); KAY='/home/claude/proj/godot'; G='/home/claude/godotbin/Godot_v4.8-stable_linux.x86_64'
CT={5120:'i1',5121:'u1',5122:'<i2',5123:'<u2',5125:'<u4',5126:'<f4'}; NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}; PK=6
def maske(b):
    s=json.load(open(KOK+'/veri/susler.json')).get(b); d=json.load(open('%s/veri/%s.json'%(KOK if os.path.exists('%s/veri/%s.json'%(KOK,b)) else KAY,b))); n=int(d['N'])*PK; m=np.zeros((n,n),bool)
    if not s: return None
    for q in s['y']: m[max(0,int(q['z']*PK)-1):int(q['z']*PK)+int(q['d']*PK)+1,max(0,int(q['x']*PK)-1):int(q['x']*PK)+int(q['w']*PK)+1]=True
    Z,X=np.mgrid[0:n,0:n]; X=(X+.5)/PK; Z=(Z+.5)/PK
    for a,l0,l1,en in [(a,-1.42,1.42,.72) for a in s['a']]+[(a,-4.75,4.05,.86) for a in s['t']]:
        px,pz=X-a[0],Z-a[1]; c,q=math.cos(a[2]),math.sin(a[2]); lx=px*c-pz*q; lz=px*q+pz*c; m|=(abs(lx)<en)&(lz>l0)&(lz<l1)
    if b=='sessiz_vadi': m[int(105.9*PK):int(111.9*PK),int(40.2*PK):int(52.2*PK)]=True
    return m
def kirp(gir,cik,m,ot=None):
    b=open(gir,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); bn=b[28+n:]
    def ham(i):
        a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; t=np.dtype(CT[a['componentType']]); c=NC[a['type']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); st=v.get('byteStride',0) or t.itemsize*c
        r=np.frombuffer(bn,'u1',st*(a['count']-1)+t.itemsize*c,o); return r[np.arange(a['count'])[:,None]*st+np.arange(t.itemsize*c)].copy().view(t).reshape(-1,c)
    g=bytearray(); bv=[]; ac=[]
    def ek(x,a,mm=False):
        while len(g)%4: g.append(0)
        s=x.shape[1]*x.itemsize; y=x
        v=dict(buffer=0,byteOffset=len(g)); 
        if a['type']!='SCALAR' and s%4: y=np.zeros((len(x),(s+3)//4*4//x.itemsize),x.dtype); y[:,:x.shape[1]]=x; v['byteStride']=y.shape[1]*x.itemsize
        t=y.tobytes(); v['byteLength']=len(t); bv.append(v); g.extend(t); d=dict(bufferView=len(bv)-1,componentType=a['componentType'],count=len(x),type=a['type'])
        if a.get('normalized'): d['normalized']=True
        if mm: d['min']=x.min(0).astype(float).tolist(); d['max']=x.max(0).astype(float).tolist()
        ac.append(d); return len(ac)-1
    once=sonra=0; T={}
    for nd in j['nodes']:
        if 'mesh' in nd: T[nd['mesh']]=np.array(nd.get('translation',[0,0,0]),float); assert 'matrix' not in nd and nd.get('scale',[1,1,1])==[1,1,1] and 'rotation' not in nd,nd
    for mi,me in enumerate(j['meshes']):
        yeni=[]
        for p in me['primitives']:
            A={k:ham(i) for k,i in p['attributes'].items()}; I=ham(p['indices']).ravel().astype(int).reshape(-1,3) if 'indices' in p else np.arange(len(A['POSITION'])).reshape(-1,3); once+=len(I)
            P=A['POSITION'].astype(float)+T.get(mi,0)
            if m is not None:
                q=P[I]; i=np.clip((q[...,0]*PK).astype(int),0,m.shape[0]-1); k=np.clip((q[...,2]*PK).astype(int),0,m.shape[0]-1); ic=m[k,i].all(1)&(q[...,1].max(1)>.0115)
                o=q.mean(1); ic&=m[np.clip((o[:,2]*PK).astype(int),0,m.shape[0]-1),np.clip((o[:,0]*PK).astype(int),0,m.shape[0]-1)]; I=I[~ic]
            al=np.linalg.norm(np.cross(P[I[:,1]]-P[I[:,0]],P[I[:,2]]-P[I[:,0]]),axis=1)>1e-9; I=I[al]; sonra+=len(I)
            if ot is not None: k0=len(I); I=ot_ayikla(P,A,I,ot); sonra-=k0-len(I)
            if not len(I): continue
            Y=[]; k1=len(I)
            if 'TEXCOORD_0' in A and not np.any(T.get(mi,0)): I,Y=zemin_topla(P,A,I); sonra-=k1-len(I)-2*len(Y)
            u,ters=np.unique(I,return_inverse=True); ters=ters.reshape(-1,3).astype('<u4'); A={k:x[u] for k,x in A.items()}
            if Y:
                n0=len(u); q=np.array([[(x0-.02,-.0015,z0-.02),(x0-.02,-.0015,z1+.02),(x1+.02,-.0015,z1+.02),(x1+.02,-.0015,z0-.02)] for x0,z0,x1,z1,_,_ in Y]).reshape(-1,3); or_=np.repeat([np.searchsorted(u,y[5]) if y[5] in u else 0 for y in Y],4)
                ek_={k:x[or_].copy() for k,x in A.items()}; ek_['POSITION']=q.astype(A['POSITION'].dtype); c=np.repeat([y[4] for y in Y],4,0); C=A['COLOR_0']; ka=255 if C.dtype==np.uint8 else 65535 if C.dtype==np.uint16 else 1; ek_['COLOR_0'][:,:3]=(c*ka).round() if ka>1 else c
                nr=ek_['NORMAL']; nr[:]=0; nr[:,1]=1 if nr.dtype.kind=='f' else np.iinfo(nr.dtype).max
                A={k:np.concatenate([x,ek_[k]]) for k,x in A.items()}; b4=np.arange(len(Y))[:,None]*4+n0; ters=np.concatenate([ters,(b4+[0,1,2]),(b4+[0,2,3])]).astype('<u4')
            p=dict(p); p['attributes']={k:ek(x,j['accessors'][p['attributes'][k]],k=='POSITION') for k,x in A.items() if k!='TANGENT'}; p['indices']=ek(ters.reshape(-1,1),dict(componentType=5125,type='SCALAR')); yeni.append(p)
        me['primitives']=yeni
    bos={i for i,me in enumerate(j['meshes']) if not me['primitives']}
    if bos:   # boş kalan meshleri at
        kal=[i for i in range(len(j['meshes'])) if i not in bos]; j['meshes']=[j['meshes'][i] for i in kal]
        for nd in j['nodes']:
            if 'mesh' in nd: nd.pop('mesh') if nd['mesh'] in bos else nd.__setitem__('mesh',kal.index(nd['mesh']))
    for im in j.get('images',[]):
        if 'bufferView' in im:
            v=j['bufferViews'][im['bufferView']]
            while len(g)%4: g.append(0)
            t=bn[v.get('byteOffset',0):v.get('byteOffset',0)+v['byteLength']]; bv.append(dict(buffer=0,byteOffset=len(g),byteLength=len(t))); g.extend(t); im['bufferView']=len(bv)-1
    while len(g)%4: g.append(0)
    j['bufferViews']=bv; j['accessors']=ac; j['buffers']=[dict(byteLength=len(g))]; js=json.dumps(j,separators=(',',':')).encode(); js+=b' '*(-len(js)%4)
    open(cik,'wb').write(struct.pack('<III',0x46546C67,2,28+len(js)+len(g))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(g),0x4E4942)+bytes(g)); print('  %-26s ucgen %6d -> %6d'%(os.path.basename(gir),once,sonra)); return sonra
OT=[]   # (yaprak: taban x,z, boy, renk) ve (sap: x,z,tepe,renk) toplanır
def ot_ayikla(P,A,I,al_):
    """Eski ot tutamları: 3 üçgenlik yapraklar ve yanlarındaki 10 üçgenlik saplar haritadan çıkar, yerleri OT'a yazılır."""
    import scipy.sparse as sp, scipy.sparse.csgraph as cg
    from scipy.spatial import cKDTree
    Q=P[I]; h=Q[:,:,1].max(1); ad=np.where((h>.0115)&(h<1.3))[0]
    if len(ad)<30: return I
    q=Q[ad]; u,t=np.unique(q.reshape(-1,3).round(3),axis=0,return_inverse=True); t=t.reshape(-1,3); L=cg.connected_components(sp.coo_matrix((np.ones(len(t)*2),(np.r_[t[:,0],t[:,1]],np.r_[t[:,1],t[:,2]])),(len(u),)*2),False)[1][t[:,0]]
    C=A['COLOR_0']; C=C[...,:3]/(255. if C.dtype==np.uint8 else 65535. if C.dtype==np.uint16 else 1.); c=C[I[ad]].mean(1); b=np.bincount(L); o=np.argsort(L,kind='stable'); sil=np.zeros(len(I),bool)
    def al(sz): m=o[b[L[o]]==sz]; return m.reshape(-1,sz),q[m].reshape(-1,sz*3,3),c[m].reshape(-1,sz,3).mean(1)
    m,K,R=al(3); y=K[:,:,1]; e=np.ptp(K,1); iyi=(y.min(1)<.03)&(R[:,2]<R[:,1]*.75)&(R[:,1]>R[:,0]*.92)&(e[:,1]<1.0)&(np.maximum(e[:,0],e[:,2])<.6); m,K,R,y=m[iyi],K[iyi],R[iyi],y[iyi]
    if len(m)<8: return I
    tb=K[np.arange(len(K)),y.argmin(1)]; al_[0]+=[(a[0],a[2],h_,*r) for a,h_,r in zip(tb,y.max(1),R)]; sil[ad[m.ravel()]]=True
    m,K,R=al(10)
    if len(m):
        e=np.ptp(K,1); o_=K.mean(1); d,_=cKDTree(tb[:,[0,2]]).query(o_[:,[0,2]]); iyi=(np.maximum(e[:,0],e[:,2])<.16)&(K[:,:,1].max(1)<1.25)&(d<.4); al_[1]+=[(a[0],a[2],h_,*r,lo) for a,h_,r,lo in zip(o_[iyi],K[iyi][:,:,1].max(1),R[iyi],K[iyi][:,:,1].min(1))]; sil[ad[m[iyi].ravel()]]=True
    return I[~sil]
def ot_yaz(b,al_):
    """tutam başına 8 bayt: x,z (cm, u16), boy (u8, /200 m), açıklık (u8, /160), tür (0 ot, 1 sarı başak, 2 beyaz, 3 sarı, 4 pembe çiçek), boş"""
    import scipy.sparse as sp, scipy.sparse.csgraph as cg
    from scipy.spatial import cKDTree
    Y=np.array(al_[0]); S=np.array(al_[1]) if al_[1] else np.zeros((0,7)); q=cKDTree(Y[:,:2]).query_pairs(.18,output_type='ndarray'); n,L=cg.connected_components(sp.coo_matrix((np.ones(len(q)),(q[:,0],q[:,1])),(len(Y),)*2),False); O=[]; k=np.bincount(L)
    mx,mz,mh,ml=[np.bincount(L,Y[:,i])/k for i in (0,1,2)]+[np.bincount(L,Y[:,3:6].mean(1))/k]; tur=np.zeros(n,int)
    if len(S):
        _,i=cKDTree(np.c_[mx,mz]).query(S[:,:2]); r,g,bb=S[:,3:6].T; t=np.where((r>.75)&(g>.75)&(bb>.6),2,np.where((r>.75)&(g>.7)&(bb<.45),3,np.where((r>.6)&(g<r*.72),4,np.where((r>.42)&(bb<.45),1,0))))
        for a,b_ in zip(i,t): tur[a]=max(tur[a],b_)
    for a in range(n):
        for _ in range(max(1,int(round(k[a]/16)))):
            if k[a]>=4: O.append((mx[a],mz[a],mh[a],ml[a],tur[a]))
    O=np.array(O); w=np.zeros(len(O),dtype=[('x','<u2'),('z','<u2'),('h','u1'),('l','u1'),('t','u1'),('b','u1')]); w['x']=np.clip(O[:,0]*100,0,65535); w['z']=np.clip(O[:,1]*100,0,65535); w['h']=np.clip(O[:,2]*200,0,255); w['l']=np.clip(O[:,3]/.22*160,40,255); w['t']=O[:,4]
    os.makedirs(KOK+'/veri/ot',exist_ok=True); w.tofile(KOK+'/veri/ot/%s.bin'%b); print('  ot: yaprak %d tutam %d turler %s, %d KB'%(len(Y),len(w),np.bincount(w['t']).tolist(),w.nbytes//1024))
def zemin_topla(P,A,I):
    """Düz çimen ve asfalt karelerini (0,5 m) en çok 8 m'lik dörtgenlere toplar. Desen gölgelendiricide yer konumundan üretildiği için görüntü aynı kalır.
    -> (kalan üçgenler, [(x0,z0,x1,z1,renk,örnek köşe)])"""
    Q=P[I]; n=np.cross(Q[:,1]-Q[:,0],Q[:,2]-Q[:,0]); lo=Q.min(1); hi=Q.max(1); e=(hi-lo).round(3)
    duz=(abs(Q[:,:,1]).max(1)<.003)&(n[:,1]>1e-9)&(e[:,0]==e[:,2])&np.isin(e[:,0],(.5,1.))
    if duz.sum()<64: return I,[]
    C=A['COLOR_0']; C=C[...,:3]/(255. if C.dtype==np.uint8 else 65535. if C.dtype==np.uint16 else 1.); C=C[I]; r,g,b=np.moveaxis(C,-1,0); L=C.mean(-1); gri=C.max(-1)-C.min(-1)
    cim=(gri>.06)&(r-g<.026)&(b<r*.84)&(L<.42)&(L>.05); asf=(gri<.05)&(r<g*1.08)&(L<.30)&(L>.05); s=np.zeros(len(I),int)
    s[duz&cim.all(1)&(L.min(1)>=.225)]=1; s[duz&cim.all(1)&(L.max(1)<.232)]=2
    for k,(a0,a1) in enumerate(((.0,.192),(.192,.215),(.215,.25),(.25,.30))): s[duz&asf.all(1)&(L.mean(1)>=a0)&(L.mean(1)<a1)&(np.ptp(L,axis=1)<.05)]=3+k
    RENK={1:(.271,.338,.177),2:(.207,.258,.135),3:(.186,)*3,4:(.204,)*3,5:(.235,)*3,6:(.272,)*3}
    out=[]; sil=np.zeros(len(I),bool)
    for bo in (.5,1.):
        K={}; 
        for t in np.where((s>0)&(e[:,0]==bo))[0]:
            k=(round(lo[t,0]/bo),round(lo[t,2]/bo))
            if abs(lo[t,0]/bo-k[0])<1e-3 and abs(lo[t,2]/bo-k[1])<1e-3: K.setdefault(k,[]).append(t)
        K={k:v for k,v in K.items() if len(v)==2 and s[v[0]]==s[v[1]]}
        if not K: continue
        ks=np.array(list(K)); o=ks.min(0); G_=np.zeros(ks.max(0)-o+1,int); 
        for k,v in K.items(): G_[k[0]-o[0],k[1]-o[1]]=s[v[0]]
        B=int(8/bo)
        while G_.any():
            i,j=np.argwhere(G_)[0]; c=G_[i,j]; f=j
            while f<G_.shape[1] and f-j<B and G_[i,f]==c: f+=1
            h=i
            while h<G_.shape[0] and h-i<B and (G_[h,j:f]==c).all(): h+=1
            v=[t for a in range(i,h) for b_ in range(j,f) for t in K[(a+o[0],b_+o[1])]]
            G_[i:h,j:f]=0
            if len(v)>2: sil[v]=True; out.append(((i+o[0])*bo,(j+o[1])*bo,(h+o[0])*bo,(f+o[1])*bo,RENK[c],I[v[0],0]))
    return I[~sil],out
def pck_ac(f):
    b=open(f,'rb').read(); base=struct.unpack('<Q',b[24:32])[0]; p=struct.unpack('<Q',b[32:40])[0]; n=struct.unpack('<I',b[p:p+4])[0]; p+=4; D={}
    for _ in range(n):
        l=struct.unpack('<I',b[p:p+4])[0]; p+=4; a=b[p:p+l].rstrip(b'\0').decode(); p+=l; o,s=struct.unpack('<QQ',b[p:p+16]); p+=36; D[a]=b[base+o:base+o+s]
    return D
def ana_harita():
    """sessiz_vadi: ham glb'ler uretim-araclari/ham'da durur, hafif halleri varliklar'a yazılır"""
    H='/home/claude/ham_harita'; os.makedirs(H,exist_ok=True); m=maske('sessiz_vadi'); ot=[[],[]]
    for k in (1,2,3):
        f='sessiz_vadi_%d.glb'%k
        if not os.path.exists(H+'/'+f): shutil.copy(KOK+'/varliklar/'+f,H+'/'+f)
        kirp(H+'/'+f,KOK+'/varliklar/'+f,m,ot)
    ot_yaz('sessiz_vadi',ot)
def veri_yenile():
    """Modellere dokunmadan paketlerdeki veri/*.json dosyalarını projedekilerle değiştirir (görev, yağma değişince)"""
    W='/tmp/vpaket'; shutil.rmtree(W,ignore_errors=True); os.makedirs(W); is_=[]
    open(W+'/project.godot','w').write('config_version=5\n[application]\nconfig/name="v"\n')
    for f in sorted(glob.glob(KOK+'/../godot/*.pck')):
        b=os.path.basename(f)[:-4]
        if b=='index': continue
        D=pck_ac(f); n=0
        for a in D:
            if a.startswith('veri/') and a.endswith('.json') and os.path.exists(KOK+'/'+a):
                v=open(KOK+'/'+a,'rb').read(); n+=v!=D[a]; D[a]=v
        if not n: continue
        print(b,n,'dosya yenilendi')
        for a,v in D.items():
            y='%s/pk/%s/%s'%(W,b,a); os.makedirs(os.path.dirname(y),exist_ok=True); open(y,'wb').write(v); is_.append([W+'/%s.pck'%b,'res://'+a,y])
    json.dump(is_,open(W+'/is.json','w'))
    open(W+'/p.gd','w').write('extends SceneTree\nfunc _initialize():\n\tvar L = JSON.parse_string(FileAccess.get_file_as_string("res://is.json"))\n\tvar p: PCKPacker = null\n\tvar son := ""\n\tfor q in L:\n\t\tif q[0] != son:\n\t\t\tif p: p.flush()\n\t\t\tp = PCKPacker.new(); p.pck_start(q[0]); son = q[0]\n\t\tif p.add_file(q[1], q[2]) != OK: print("HATA ", q)\n\tif p: p.flush()\n\tprint("PAKET TAMAM"); quit()\n')
    print(subprocess.run([G,'--headless','--path',W,'-s','res://p.gd'],capture_output=True,text=True,env=dict(os.environ,HOME='/tmp/thome')).stdout[-60:])
    for f in glob.glob(W+'/*.pck'): shutil.copy(f,KOK+'/../godot/'+os.path.basename(f))
if __name__=='__main__' and sys.argv[1:]==['--veri']: veri_yenile()
elif __name__=='__main__' and sys.argv[1:]==['--ana']: ana_harita()
elif __name__=='__main__':
    CIK=os.path.abspath(sys.argv[1]); L=sys.argv[2:] or [os.path.basename(f)[:-4] for f in sorted(glob.glob(KOK+'/../godot/*.pck')) if 'index' not in f]; W='/tmp/bpaket'; shutil.rmtree(W,ignore_errors=True); os.makedirs(W+'/varliklar'); os.makedirs(CIK,exist_ok=True)
    open(W+'/project.godot','w').write('config_version=5\n[application]\nconfig/name="p"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n'); D={}
    for b in L:
        D[b]=pck_ac(KOK+'/../godot/%s.pck'%b); m=maske(b); ot=[[],[]]; print(b)
        for a in D[b]:
            if a.startswith('varliklar/') and a.endswith('.import'):
                f=a[:-7]
                if f.endswith('.glb'): kirp(KAY+'/'+f,W+'/'+f,*((m,ot) if '_ic_' not in f and not f.startswith('varliklar/hapis_') else (None,)))
                else: shutil.copy(KAY+'/'+f,W+'/'+f)
                t=open(KAY+'/'+a).read()
                for k in ('meshes/ensure_tangents','meshes/create_shadow_meshes','meshes/generate_lods'): t=t.replace(k+'=true',k+'=false')
                open(W+'/'+a,'w').write(t)
        if ot[0]: ot_yaz(b,ot)
    subprocess.run([G,'--headless','--path',W,'--import'],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,env=dict(os.environ,HOME='/tmp/thome'))
    is_=[]; 
    for b in L:
        k=W+'/pk/'+b
        for a,v in D[b].items():
            if a.startswith(('kodlar/','icon','project','.godot/uid','.godot/global')): continue
            y=W+'/'+a
            if a.endswith('.scn') or (a.startswith('.godot/imported') and os.path.exists(y)):
                if not os.path.exists(y): sys.exit('eksik '+a)
            else:
                y=k+'/'+a; os.makedirs(os.path.dirname(y),exist_ok=True); open(y,'wb').write(v)
            is_.append([CIK+'/%s.pck'%b,'res://'+a,y])
    json.dump(is_,open(W+'/is.json','w'))
    open(W+'/p.gd','w').write('extends SceneTree\nfunc _initialize():\n\tvar L = JSON.parse_string(FileAccess.get_file_as_string("res://is.json"))\n\tvar p: PCKPacker = null\n\tvar son := ""\n\tfor q in L:\n\t\tif q[0] != son:\n\t\t\tif p: p.flush()\n\t\t\tp = PCKPacker.new(); p.pck_start(q[0]); son = q[0]\n\t\tif p.add_file(q[1], q[2]) != OK: print("HATA ", q)\n\tp.flush(); print("PAKET TAMAM"); quit()\n')
    print(subprocess.run([G,'--headless','--path',W,'-s','res://p.gd'],capture_output=True,text=True,env=dict(os.environ,HOME='/tmp/thome')).stdout[-200:])
    for b in L: print('%-14s %6.1f MB -> %5.1f MB'%(b,os.path.getsize(KOK+'/../godot/%s.pck'%b)/1e6,os.path.getsize(CIK+'/%s.pck'%b)/1e6))
