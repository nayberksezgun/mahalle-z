#!/usr/bin/env python3
"""Eski haritadan gerçek ot tutamı örneklerini alıp varliklar/ot.glb yapar (ot_0 ot, ot_1 sarı başaklı, ot_2 çiçekli).
Kullanım: python3 ot_model.py <ham bölge glb'si>"""
import sys,os,json,struct
import numpy as np
import scipy.sparse as sp, scipy.sparse.csgraph as cg
from scipy.spatial import cKDTree
from bolge_paket import CT,NC,KOK
b=open(sys.argv[1],'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); bn=b[28+n:]
def ham(i):
    a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; t=np.dtype(CT[a['componentType']]); c=NC[a['type']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); st=v.get('byteStride',0) or t.itemsize*c
    r=np.frombuffer(bn,'u1',st*(a['count']-1)+t.itemsize*c,o); return r[np.arange(a['count'])[:,None]*st+np.arange(t.itemsize*c)].copy().view(t).reshape(-1,c)
T=[]
for me in j['meshes']:
    for p in me['primitives']:
        P=ham(p['attributes']['POSITION']).astype(float); I=ham(p['indices']).ravel().astype(int).reshape(-1,3); C=ham(p['attributes']['COLOR_0']); C=C[...,:3]/(255. if C.dtype==np.uint8 else 65535. if C.dtype==np.uint16 else 1.); T.append(np.concatenate([P[I],C[I]],2))
T=np.concatenate(T); T=T[np.linalg.norm(np.cross(T[:,1,:3]-T[:,0,:3],T[:,2,:3]-T[:,0,:3]),axis=1)>1e-9]; h=T[:,:,1].max(1); T=T[(h>.0115)&(h<1.3)]
u,t=np.unique(T[:,:,:3].reshape(-1,3).round(3),axis=0,return_inverse=True); t=t.reshape(-1,3); L=cg.connected_components(sp.coo_matrix((np.ones(len(t)*2),(np.r_[t[:,0],t[:,1]],np.r_[t[:,1],t[:,2]])),(len(u),)*2),False)[1][t[:,0]]; s=np.bincount(L); o=np.argsort(L,kind='stable')
def al(k): return T[o[s[L[o]]==k]].reshape(-1,k*3,6)
Y=al(3); y=Y[:,:,1]; R=Y[:,:,3:].mean(1); Y=Y[(y.min(1)<.03)&(R[:,2]<R[:,1]*.75)]; tb=Y[np.arange(len(Y)),Y[:,:,1].argmin(1)][:,[0,2]]
S=al(10); S=S[(np.ptp(S[:,:,[0,2]],1).max(1)<.16)&(S[:,:,1].max(1)<1.25)]; sm=S[:,:,[0,2]].mean(1); sr=S[:,:,3:].mean(1)
q=cKDTree(tb).query_pairs(.18,output_type='ndarray'); n,K=cg.connected_components(sp.coo_matrix((np.ones(len(q)),(q[:,0],q[:,1])),(len(tb),)*2),False); k=np.bincount(K); m=np.stack([np.bincount(K,tb[:,i])/k for i in (0,1)],1); d,i=cKDTree(m).query(sm)
top=lambda a: (sr[a,0]>.6)&((sr[a,1]<sr[a,0]*.72)|(sr[a].min(1)>.6)|(sr[a,2]<.45)&(sr[a,1]>.7))
rng=np.random.default_rng(3); out={}
def kur(a,saplar,ust=14):
    W=[Y[K==a][:ust]]; W=[W[0].reshape(-1,3,6)]+([S[saplar].reshape(-1,3,6)] if len(saplar) else []); W=np.concatenate(W); W[:,:,0]-=m[a,0]; W[:,:,2]-=m[a,1]; return W
bos=[a for a in np.where((k>=13)&(k<=15))[0] if (i==a).sum()<=1 or not (sr[i==a].max(1)>.42).any()]; hh=[Y[K==a][:,:,1].max(1).mean() for a in bos]; A0=bos[int(np.argsort(hh)[len(hh)//2])]; out['ot_0']=kur(A0,[]); print('bos',len(bos),'sap/tutam',np.bincount(i,minlength=n)[k>=10].mean())
def sec(kosul,en):
    for a in rng.permutation(np.where((k>=12)&(k<=17))[0]):
        c=np.where((i==a)&(d<.3))[0]
        if len(c)>=en and kosul(c): return kur(a,c)
out['ot_1']=sec(lambda c:((sr[c,0]>.42)&(sr[c,2]<.45)&~top(c)).sum()>=3,3)
F=[sec(lambda c,w=w: w(sr[c]).any(),2) for w in (lambda r:(r[:,0]>.75)&(r[:,1]>.75)&(r[:,2]>.6),lambda r:(r[:,0]>.6)&(r[:,1]<r[:,0]*.72))]
f0=F[0]; f1=F[1].copy(); sap=f1[(f1[:,:,1].max(1)>0)]; f1=f1[np.isin(np.arange(len(f1)),np.arange(14*3,len(f1)))]; f1[:,:,0]+=.10; f1[:,:,2]-=.07; out['ot_2']=np.concatenate([f0,f1])
g=bytearray(); bv=[]; ac=[]
def ek(x,ct,ty,mm=False,norm=False):
    while len(g)%4: g.append(0)
    dd=dict(bufferView=len(bv),componentType=ct,count=len(x),type=ty); bv.append(dict(buffer=0,byteOffset=len(g),byteLength=x.nbytes)); g.extend(x.tobytes())
    if mm: dd['min']=x.min(0).astype(float).tolist(); dd['max']=x.max(0).astype(float).tolist()
    if norm: dd['normalized']=True
    ac.append(dd); return len(ac)-1
ms=[]; nd=[]
for ad,W in out.items():
    P=W[:,:,:3]; nn=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]); nn/=np.maximum(np.linalg.norm(nn,axis=1,keepdims=True),1e-9); nn[nn[:,1]<0]*=-1; nn=nn*.5+[0,.7,0]; nn/=np.linalg.norm(nn,axis=1,keepdims=True); V=np.c_[P.reshape(-1,3),np.repeat(nn,3,0),W[:,:,3:].reshape(-1,3)]; V,ix=np.unique(V.round(4),axis=0,return_inverse=True); c=np.c_[np.round(V[:,6:]*255),np.full(len(V),255)].astype('u1')
    ms.append(dict(name=ad,primitives=[dict(attributes=dict(POSITION=ek(V[:,:3].astype('<f4'),5126,'VEC3',True),NORMAL=ek(V[:,3:6].astype('<f4'),5126,'VEC3'),COLOR_0=ek(c,5121,'VEC4',norm=True)),indices=ek(ix.ravel().astype('<u4'),5125,'SCALAR'))])); nd.append(dict(name=ad,mesh=len(ms)-1)); yb=W[:14*3] if ad!='x' else W; print(ad,'ucgen',len(W),'yaprak boyu %.3f'%W[:42].reshape(14,-1,6)[:,:,1].max(1).mean() if len(W)>=42 else '','L %.3f'%W[:42,:,3:].mean())
while len(g)%4: g.append(0)
js=json.dumps(dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=list(range(len(nd))))],nodes=nd,meshes=ms,accessors=ac,bufferViews=bv,buffers=[dict(byteLength=len(g))])).encode(); js+=b' '*(-len(js)%4); open(KOK+'/varliklar/ot.glb','wb').write(struct.pack('<III',0x46546C67,2,28+len(js)+len(g))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(g),0x4E4942)+bytes(g)); print(len(g),'bayt')
