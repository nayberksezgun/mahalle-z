"""Karakter modellerinden kıyafet parçası kesme ve birleştirme araçları (kiyafet_uret.py kullanır)."""
import json,struct,io,numpy as np
from PIL import Image
CT={5120:'i1',5121:'u1',5122:'<i2',5123:'<u2',5125:'<u4',5126:'<f4'};NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}
def oku(f):
    b=open(f,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); bn=b[28+n:]
    def acc(i):
        a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; t=np.dtype(CT[a['componentType']]); c=NC[a['type']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); st=v.get('byteStride',0) or t.itemsize*c
        raw=np.frombuffer(bn,'u1',st*(a['count']-1)+t.itemsize*c,o); ix=np.arange(a['count'])[:,None]*st+np.arange(t.itemsize*c); r=raw[ix].copy().view(t).reshape(-1,c)
        return r.astype(float)/np.iinfo(t).max if a.get('normalized') else r
    p=j['meshes'][0]['primitives'][0]; A={k:acc(i) for k,i in p['attributes'].items()}; I=acc(p['indices']).astype(int).ravel()
    s=j['skins'][0]; ad=[j['nodes'][q]['name'] for q in s['joints']]; ib=acc(s['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1)
    iv=j['bufferViews'][j['images'][0]['bufferView']]; im=Image.open(io.BytesIO(bn[iv.get('byteOffset',0):iv.get('byteOffset',0)+iv['byteLength']])).convert('RGB')
    return A,I,ad,ib,im,j
from scipy import ndimage as nd
import os
KOK=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..')
K=os.path.join(KOK,'varliklar','karakterler','%s.glb')
KEM=['Hips','Spine','Chest','Neck','Head','Shoulder.L','UpperArm.L','LowerArm.L','Hand.L','Shoulder.R','UpperArm.R','LowerArm.R','Hand.R','UpperLeg.L','LowerLeg.L','Foot.L','UpperLeg.R','LowerLeg.R','Foot.R']
OM,EL=np.array([.13,.264]),np.array([.298,-.064]); KY=(EL-OM)/np.linalg.norm(EL-OM); KU=np.linalg.norm(EL-OM)
kol=lambda P:(np.c_[abs(P[...,0]).ravel(),P[...,1].ravel()]-OM)@KY/KU   # 0 omuz, 1 bilek
class M:
    def __init__(s,f):
        A,I,ad,ib,im,j=oku(K%f); s.im=np.asarray(im).astype(float)/255; W=np.zeros((len(A['POSITION']),19)); J=A['JOINTS_0'].astype(int)
        for k in range(4): np.add.at(W,(np.arange(len(W)),np.array([KEM.index(a) for a in ad])[J[:,k]]),A['WEIGHTS_0'][:,k])
        s.T=np.c_[A['POSITION'],A['NORMAL'],A['TEXCOORD_0'],W][I].reshape(-1,3,27)
        U,P,N=A['TEXCOORD_0'],A['POSITION'],A['NORMAL']; s.uv=[]
        for h in (0,1):
            m=(U[:,0]>.5)==bool(h); s.uv.append(np.linalg.lstsq(np.c_[P[m][:,:2],np.ones(m.sum())],U[m],rcond=None)[0])
        H,Wd=s.im.shape[:2]; u=(np.arange(Wd)+.5)/Wd; v=(np.arange(H)+.5)/H; s.X=np.zeros((H,Wd)); s.Y=np.zeros((H,Wd))
        for h in (0,1):
            c=s.uv[h]; q=(u>.5)==bool(h); s.X[:,q]=((u[q]-c[2,0])/c[0,0])[None]; s.Y[:,q]=((v-c[2,1])/c[1,1])[:,None]
        s.arka=np.broadcast_to(u>.5,(H,Wd))
        # arka plan (resimdeki stüdyo zemini) modele sızmasın: en yakın gerçek renkle doldur
        g=s.im; bg=(g.min(-1)>.70)&(g.max(-1)-g.min(-1)<.09)&(g[...,2]>=g[...,0]-.004)
        s.bg=bg
    def zemin_doldur(s,ek=2):
        L,n=nd.label(s.bg); sz=nd.sum(s.bg,L,range(1,n+1)); b=np.isin(L,1+np.where(sz>1500)[0]); b=nd.binary_dilation(b,iterations=ek)
        ix=nd.distance_transform_edt(b,return_distances=False,return_indices=True); s.im=s.im[ix[0],ix[1]]; return s
    def sec(s,f):   # üçgen ortasına göre
        P=s.T[:,:,:3].mean(1); s.T=s.T[f(P,s.T[:,:,8:].mean(1))]; return s
    def kes(s,n,d):   # n·p <= d tarafı kalır, sınırdaki üçgenler bölünür
        n=np.array(n,float); o=[]
        for t in s.T:
            q=t[:,:3]@n-d; ic=q<=0
            if ic.all(): o.append(t); continue
            if not ic.any(): continue
            p=[]
            for a in range(3):
                b=(a+1)%3
                if ic[a]: p.append(t[a])
                if ic[a]!=ic[b]: p.append(t[a]+(t[b]-t[a])*(q[a]/(q[a]-q[b])))
            for k in range(1,len(p)-1): o.append(np.array([p[0],p[k],p[k+1]]))
        s.T=np.array(o); return s
    def kop(s):
        import copy; c=copy.copy(s); c.T=s.T.copy(); c.im=None if s.im is None else s.im.copy(); return c
def kutular(L,seed=1,piks=.0125,pay=.22):
    """L: [(x0,y0,z0,x1,y1,z1,renk,kemik)] kutular; her yüz tek dörtgen, dokusu piksel piksel boyanır."""
    r=np.random.default_rng(seed); T=[]; Y=[]
    for x0,y0,z0,x1,y1,z1,c,b in L:
        c=np.array([int(c[i:i+2],16) for i in (1,3,5)])/255; lo=np.array([x0,y0,z0]); hi=np.array([x1,y1,z1]); w=np.zeros(19); w[KEM.index(b)]=1
        for ax in range(3):
            for yn in (0,1):
                o=[q for q in range(3) if q!=ax]; n=[max(1,int(round((hi[q]-lo[q])/piks))) for q in o]
                y=np.clip(c*(1+(r.random((n[1],n[0],1))-.5)*pay)*(1.0 if ax!=1 or yn else .7),0,1).repeat(4,0).repeat(4,1)
                ps=[]
                for di,dk in ((0,0),(1,0),(1,1),(0,1)):
                    p=np.zeros(3); p[ax]=(lo,hi)[yn][ax]; p[o[0]]=(lo,hi)[di][o[0]]; p[o[1]]=(lo,hi)[dk][o[1]]; ps.append((p,di,dk))
                nn=np.zeros(3); nn[ax]=yn*2-1
                if np.dot(np.cross(ps[1][0]-ps[0][0],ps[2][0]-ps[0][0]),nn)<0: ps=ps[::-1]
                q=[np.r_[p,nn,di,dk,w] for p,di,dk in ps]; T.append(np.array([[q[0],q[1],q[2]],[q[0],q[2],q[3]]])); Y.append(y)
    s=M.__new__(M); s.kutu=list(zip(T,Y)); s.T=np.concatenate(T); s.im=None; return s
def yamalar(p):
    """parça -> [(üçgenler, uv 0..1, resim)]"""
    if getattr(p,'kutu',None): return p.kutu
    o=[]; H,W=p.im.shape[:2]; h=p.T[:,:,6].mean(1)>.5
    for k in (False,True):
        t=p.T[h==k].copy()
        if not len(t): continue
        u=t[:,:,6]*W; v=t[:,:,7]*H; a=int(max(0,u.min()-2)); b=int(min(W,u.max()+3)); c=int(max(0,v.min()-2)); d=int(min(H,v.max()+3))
        if k: a=max(a,W//2)
        else: b=min(b,W//2)
        t[:,:,6]=np.clip((u-a)/(b-a),0,1); t[:,:,7]=np.clip((v-c)/(d-c),0,1); o.append((t,p.im[c:d,a:b]))
    return o
def birlestir(parcalar,olcek=1.0,pay=2):
    """parçaları tek dokuya dizer -> (üçgenler, resim)"""
    Y=[y for p in parcalar for y in yamalar(p)]; R=[]
    for t,im in Y:
        if olcek<1 and max(im.shape[:2])>40: q=Image.fromarray((np.clip(im,0,1)*255).astype('u1')); q=q.resize((max(8,int(q.width*olcek)),max(8,int(q.height*olcek))),Image.LANCZOS); im=np.asarray(q)/255.
        R.append(np.pad(im,((pay,pay),(pay,pay),(0,0)),'edge'))
    sira=sorted(range(len(R)),key=lambda i:-R[i].shape[0]); al=sum(r.shape[0]*r.shape[1] for r in R); W=max(max(r.shape[1] for r in R),int(al**.5*1.1)); W=(W+3)//4*4
    x=y=sh=0; yer={}
    for i in sira:
        h,w=R[i].shape[:2]
        if x+w>W: x=0; y+=sh; sh=0
        yer[i]=(x,y); x+=w; sh=max(sh,h)
    H=(y+sh+3)//4*4; im=np.zeros((H,W,3)); T=[]
    for i,(t,_) in enumerate(Y):
        x,y=yer[i]; r=R[i]; h,w=r.shape[:2]; im[y:y+h,x:x+w]=r; t=t.copy(); t[:,:,6]=(x+pay+t[:,:,6]*(w-2*pay))/W; t[:,:,7]=(y+pay+t[:,:,7]*(h-2*pay))/H; T.append(t)
    return np.concatenate(T),im
def yaz(parcalar,yol,olcek=1.0,ad='k'):
    q=M.__new__(M); q.T,q.im=birlestir(parcalar,olcek); parcalar=[q]
    j=oku(K%'doktor_e')[5]; b=open(K%'doktor_e','rb').read(); n=struct.unpack('<I',b[12:16])[0]; bn=b[28+n:]
    ibv=j['accessors'][j['skins'][0]['inverseBindMatrices']]; v=j['bufferViews'][ibv['bufferView']]; o=v.get('byteOffset',0)+ibv.get('byteOffset',0); ib=bn[o:o+19*64]
    ad=[j['nodes'][q]['name'] for q in j['skins'][0]['joints']]; sira=[ad.index(k) for k in KEM]
    g=bytearray(); bv=[]; ac=[]
    def ek(x,ct,ty,norm=False,mm=False):
        while len(g)%4: g.append(0)
        d=dict(bufferView=len(bv),componentType=ct,count=len(x),type=ty)
        if norm: d['normalized']=True
        if mm: d['min']=x.min(0).astype(float).tolist(); d['max']=x.max(0).astype(float).tolist()
        bv.append(dict(buffer=0,byteOffset=len(g),byteLength=x.nbytes)); g.extend(x.tobytes()); ac.append(d); return len(ac)-1
    pr=[]; mt=[]; tx=[]; ims=[]
    for p in parcalar:
        V,ters=np.unique(np.round(p.T.reshape(-1,27),5),axis=0,return_inverse=True); ters=ters.ravel(); W=V[:,8:]; t=np.argsort(-W,1)[:,:4]; w=np.take_along_axis(W,t,1); w/=w.sum(1,keepdims=True); t=np.array(sira)[t]
        N=V[:,3:6]/np.maximum(np.linalg.norm(V[:,3:6],axis=1,keepdims=True),1e-6)
        pr.append(dict(attributes=dict(POSITION=ek(V[:,:3].astype('<f4'),5126,'VEC3',mm=True),NORMAL=ek(N.astype('<f4'),5126,'VEC3'),TEXCOORD_0=ek(V[:,6:8].astype('<f4'),5126,'VEC2'),JOINTS_0=ek(t.astype('<u2'),5123,'VEC4'),WEIGHTS_0=ek(w.astype('<f4'),5126,'VEC4')),indices=ek(ters.astype('<u4'),5125,'SCALAR'),material=len(mt)))
        q=io.BytesIO(); Image.fromarray((np.clip(p.im,0,1)*255).astype('u1')).save(q,'JPEG',quality=90); d=np.frombuffer(q.getvalue(),'u1')
        while len(g)%4: g.append(0)
        bv.append(dict(buffer=0,byteOffset=len(g),byteLength=len(d))); g.extend(d.tobytes()); ims.append(dict(bufferView=len(bv)-1,mimeType='image/jpeg')); tx.append(dict(source=len(ims)-1)); mt.append(dict(pbrMetallicRoughness=dict(baseColorTexture=dict(index=len(tx)-1),metallicFactor=0,roughnessFactor=1),doubleSided=True))
    while len(g)%4: g.append(0)
    bv.append(dict(buffer=0,byteOffset=len(g),byteLength=len(ib))); g.extend(ib); ac.append(dict(bufferView=len(bv)-1,componentType=5126,count=19,type='MAT4'))
    s=dict(j['skins'][0]); s['inverseBindMatrices']=len(ac)-1
    while len(g)%4: g.append(0)
    y=dict(asset=dict(version='2.0'),scene=0,scenes=j['scenes'],nodes=j['nodes'],skins=[s],meshes=[dict(name=ad,primitives=pr)],materials=mt,textures=tx,images=ims,accessors=ac,bufferViews=bv,buffers=[dict(byteLength=len(g))])
    js=json.dumps(y).encode(); js+=b' '*(-len(js)%4); open(yol,'wb').write(struct.pack('<III',0x46546C67,2,28+len(js)+len(g))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(g),0x4E4942)+bytes(g)); print('%-22s %5d ucgen %4d KB  doku %dx%d'%(os.path.basename(yol),len(parcalar[0].T),len(g)//1024,parcalar[0].im.shape[1],parcalar[0].im.shape[0]))
