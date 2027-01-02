#!/usr/bin/env python3
"""Bina modellerinde ayrıntı takılacak yerleri bulur -> veri/ayrinti.json
{model: {"c": çatı [x,y,z,geniş], "d": ön duvar [x,y,z], "a": afiş/sarmaşık [x,z], "y": duvar dibi [x,z]}}  (model uzayı, ön yüz +z)"""
import json, struct, glob, re, os, sys
import numpy as np
K=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'); S=.1
AD=re.compile(r'^(ks(Dukkan|Blok|Konak|Bag|Han|Hal|Hamam|Trafo)\d?|vd(Ev|Apart|Bakkal|Kasap|Berber|Cay|Firin|Manav|Kahve|Terzi|Kirtasiye|Elektrik|Otogar|Hastane|Belediye|Baraka)\d?|ad(Lokanta|Kule|Sira|Kosk|Bahce|Kalpazan|Sait|Kulup)\d?|pm(Ev|Kahve|Firin|Bekci)\d?|cl(Isci|Yemek|Revir|Atolye|Depo|Idare)\d?|ya(KutukEv|Yayla|Kerpic|Belediye)\d?)$')
CT={5120:'i1',5121:'u1',5122:'<i2',5123:'<u2',5125:'<u4',5126:'<f4'}; NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def oku(f):
    b=open(f,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); bn=b[28+n:]
    def acc(i):
        a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; t=np.dtype(CT[a['componentType']]); c=NC[a['type']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); st=v.get('byteStride') or t.itemsize*c
        raw=np.frombuffer(bn,'u1',st*(a['count']-1)+t.itemsize*c,o); ix=np.arange(a['count'])[:,None]*st+np.arange(t.itemsize*c); r=raw[ix].copy().view(t).reshape(-1,c).astype(float)
        return r/np.iinfo(t).max if a.get('normalized') else r
    for x in j['nodes']:
        if 'mesh' in x and AD.match(x['name']):
            P,C=[],[]
            for p in j['meshes'][x['mesh']]['primitives']:
                v=acc(p['attributes']['POSITION']); i=acc(p['indices']).reshape(-1,3).astype(int); c=acc(p['attributes']['COLOR_0'])[:,:3] if 'COLOR_0' in p['attributes'] else np.ones_like(v); P.append(v[i]); C.append(c[i].mean(1))
            yield x['name'],np.concatenate(P),np.concatenate(C)
def tara(T,C,u,w,e,yon,lo,n):
    """e ekseni yönünde en dıştaki yüzey: derinlik ve renk haritası (u,w eksenlerinde)"""
    D=np.full(n,-1e9); R=np.zeros(n+(3,)); N=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); ok=np.abs(N[:,e])>1e-9
    for t,c in zip(T[ok],C[ok]):
        a=t[:,u]; b=t[:,w]; i0,i1=int((a.min()-lo[0])/S),int(np.ceil((a.max()-lo[0])/S)); j0,j1=int((b.min()-lo[1])/S),int(np.ceil((b.max()-lo[1])/S))
        I,J=np.meshgrid(np.arange(max(i0,0),min(i1+1,n[0])),np.arange(max(j0,0),min(j1+1,n[1])),indexing='ij'); x=lo[0]+(I+.5)*S; y=lo[1]+(J+.5)*S
        d=(b[1]-b[2])*(a[0]-a[2])+(a[2]-a[1])*(b[0]-b[2])
        if abs(d)<1e-12: continue
        l1=((b[1]-b[2])*(x-a[2])+(a[2]-a[1])*(y-b[2]))/d; l2=((b[2]-b[0])*(x-a[2])+(a[0]-a[2])*(y-b[2]))/d; m=(l1>=-.01)&(l2>=-.01)&(l1+l2<=1.01)
        z=yon*(l1*t[0,e]+l2*t[1,e]+(1-l1-l2)*t[2,e]); I,J,z=I[m],J[m],z[m]; q=z>D[I,J]; D[I[q],J[q]]=z[q]; R[I[q],J[q]]=c
    return D,R
def seyrek(L,ara,en):
    r=[]
    for p in L:
        if all(np.hypot(p[0]-q[0],p[1]-q[1])>=ara for q in r): r.append(p)
        if len(r)>=en: break
    return r
Y={}
for f in sorted(glob.glob(K+'/varliklar/*.glb')):
    for ad,T,C in oku(f):
        if ad in Y: continue
        lo=T.reshape(-1,3).min(0); hi=T.reshape(-1,3).max(0); nx,ny,nz=[int(np.ceil((hi[i]-lo[i])/S))+1 for i in range(3)]; rng=np.random.RandomState(len(ad)*7+ord(ad[-1]))
        H,_=tara(T,C,0,2,1,1,(lo[0],lo[2]),(nx,nz)); F,R=tara(T,C,0,1,2,1,(lo[0],lo[1]),(nx,ny)); c=[]; g=[]
        for i in range(4,nx-4):
            for k in range(4,nz-4):
                p=H[i-3:i+4,k-3:k+4]
                if p.min()<max(2.2,.5*hi[1]) or p.max()-p.min()>.5: continue
                W=H[max(i-7,0):i+8,max(k-6,0):k+7]; gn=int(W.shape==(15,13) and W.min()>2 and W.max()-W.min()<1.0)
                c.append((lo[0]+(i+.5)*S,lo[2]+(k+.5)*S,p.min() if not gn else min(p.min(),H[i,k]),gn))
        rng.shuffle(c); c=sorted(c,key=lambda q:-q[3]); cat=[[round(p[0],2),round(p[2],2),round(p[1],2),p[3]] for p in seyrek(c[:400]+c[400:],1.1,7)]
        # duvar rengi: zeminden 0.4-2.4 arası öndeki yüzeylerin en sık rengi
        on=np.median(F[F>-1e8]); m=(F>-1e8); m[:, :int(.4/S)]=False; q=np.round(R[m]*14).astype(int); u,s=np.unique(q,axis=0,return_counts=True); ana=u[s.argmax()]/14
        lum=R@[.3,.59,.11]; al=float(ana@[.3,.59,.11]); mavi=R[:,:,2]>R[:,:,0]*1.25+.02
        duz=(F>-1e8)&(lum>al*.42)&(lum<al*2.1)&~(mavi&(not ana[2]>ana[0]*1.25)); d=[];a=[];y=[]
        def pat(i,j,w,h,oran=.90,der=.14):
            z=F[i:i+w,j:j+h]
            if z.shape!=(w,h) or duz[i:i+w,j:j+h].mean()<oran: return False
            z=z[z>-1e8]; return len(z)>.9*w*h and np.percentile(z,96)-np.percentile(z,6)<der and np.median(z)>hi[2]-3.4
        mz=lambda i,j,w,h: float(np.percentile(F[i:i+w,j:j+h],97))
        for i in range(0,nx):
            for jj in range(int((1.9-lo[1])/S),ny):
                if pat(i,jj,8,6): d.append((lo[0]+(i+4)*S,lo[1]+jj*S,mz(i,jj,8,6)))
            if pat(i,int(.6/S),6,9): a.append((lo[0]+(i+3)*S,0,mz(i,6,6,9)))
            if pat(i,int(.2/S),9,8,.80,.30): y.append((lo[0]+(i+4.5)*S,0,mz(i,2,9,8)))
        for l in(d,a,y): rng.shuffle(l)
        Y[ad]={'c':cat,'d':[[round(v,2) for v in p] for p in seyrek(d,1.2,6)],'a':[[round(p[0],2),round(p[2],2)] for p in seyrek(a,.9,4)],'y':[[round(p[0],2),round(p[2],2)] for p in seyrek(y,1.1,4)]}
        print(ad,{k:len(v) for k,v in Y[ad].items()},sum(p[3] for p in cat))
json.dump(Y,open(K+'/veri/ayrinti.json','w'),separators=(',',':')); print(len(Y),os.path.getsize(K+'/veri/ayrinti.json'))
