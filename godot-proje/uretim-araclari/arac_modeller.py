#!/usr/bin/env python3
"""Yol kenarı araçları: sedan, hatchback, minibüs (sağlam / yanık / hurda) ve tır.  -> varliklar/araclar.glb
Gövde açık gri çizilir, oyunda renk çarpanıyla boyanır. Ön taraf +z, zemin y=0."""
import sys, os, math
sys.path.insert(0, os.path.dirname(__file__))
from voxel_modeller import Voxel, hs, hexc, yaz_glb
import numpy as np
G='#d9d5ca'; G2='#c2beb2'; G3='#a9a599'; CAM='#27343b'; CAM2='#3d525c'; LAS='#1b1b1c'; JANT='#8d8f8e'; KROM='#b9bbb8'; ALT='#26241f'
PAS='#7d4526'; PAS2='#5d3520'; KOM='#1c1917'; KOM2='#2a2420'; KOLT='#5a4a3c'; KOLT2='#4a3c30'
R=.08

def teker(v,cx,cz,r=.25,w=.18,yan=1,las=LAS,jant=JANT):
    n=int(round(r/R))
    for i in range(int(round(w/R))):
        for a in range(-n,n+1):
            for b in range(-n,n+1):
                d=math.hypot(a,b)
                if d>n+.25: continue
                x=cx+(i-int(round(w/R))/2)*R*1.0
                dis=(i==(int(round(w/R))-1) if cx>0 else i==0)
                c=las if d>n*.62 else (jant if dis else ALT)
                if d<.6 and dis: c=ALT
                v.put(x+.001,r+a*R+.001,cz+b*R+.001,c)

def yasla(v,f):
    """v.v üzerinde renk işle: f(i,j,k,c)->c"""
    for q in list(v.v):
        c=f(*q,v.v[q])
        if c is None: del v.v[q]
        else: v.v[q]=np.clip(c,0,1)

def pasla(v,oran,seed,alt=True):
    pr=hexc(PAS); p2=hexc(PAS2); tz=hexc('#8a7a5c')
    def f(i,j,k,c):
        if c.mean()<.45: return c
        h=hs(i//3,j//2,k//3,seed); h2=hs(i,j,k,seed+3)
        if (h<oran*.6 and h2<.62) or h2<oran*.25: return c*.35+pr*.65*(0.8+.5*h2) if h2>.25 else c*.2+p2*.8
        if alt and j*R<.42 and h2<.45: return c*.55+tz*.45*.8
        return c
    yasla(v,f)

def govde(tip,hal):
    v=Voxel(R); yan=hal=='yanik'; hur=hal=='hurda'
    W=.6; L=1.28
    B,B2,B3=(G,G2,G3)
    prof={ # (z0,z1,y) kaput/kabin/bagaj
     'sedan':dict(kap=(.48,1.28,.68),bag=(-1.28,-.72,.72),tav=1.16,ca=(-.80,.56),ct=(-.56,.16)),
     'hatch':dict(kap=(.56,1.24,.68),bag=None,tav=1.20,ca=(-1.24,.64),ct=(-1.12,.24)),
     'minibus':dict(kap=(1.04,1.28,.80),bag=None,tav=1.60,ca=(-1.28,1.12),ct=(-1.28,.80))}[tip]
    # alt gövde
    v.box(-W+.04,.18,-L+.04,W-.04,.30,L-.04,ALT)
    bel=.72 if tip!='minibus' else .84
    v.box(-W-.02,.24,-L,W+.02,bel,L,B)
    v.erase(-W+.08,.34,-L+.10,W-.08,bel+.1,L-.10)      # içi boş
    v.box(-W+.08,.26,-L+.1,W-.08,.34,L-.1,'#2b2824')
    # yan çizgi, kapı araları, kollar
    for s in(-1,1):
        x0,x1=(W-.06,W+.04) if s>0 else(-W-.04,-W+.06)
        v.box(x0,.24,-L,x1,.32,L,B3)
        v.box(x0,.50,-L+.06,x1,.56,L-.06,B2 if tip!='minibus' else '#8a3a2c')
        for zz in((-.36,.20) if tip!='minibus' else(-.5,.24,.72)): v.box(x0,.32,zz,x1,bel,zz+.05,G3)
        v.box(x0,.58,-.02,x1,.62,.08,KROM)
    # kaput
    a,b,h=prof['kap']; v.box(-W,h-.04,a-.06,W,h+.02,b,B); v.box(-.04,h,a,.04,h+.04,b-.05,B2)
    v.box(-W,h,a-.06,W,h+.03,a+.02,'#33332f')
    if prof['bag']:
        a,b,h=prof['bag']; v.box(-W,h-.04,a,W,h+.02,b+.06,B); v.box(-W,h+.02,a,W,h+.04,a+.04,B2)
    # kabin
    y0=bel; y1=prof['tav']; ca=prof['ca']; ct=prof['ct']; n=int(round((y1-y0)/R))
    for j in range(n):
        t=j/max(1,n-1); z0=ca[0]+(ct[0]-ca[0])*t; z1=ca[1]+(ct[1]-ca[1])*t; y=y0+j*R+.01; w=W-.02-(.08*t if tip!='minibus' else .03*t)
        v.box(-w,y,z0,w,y+.05,z1,B)
        v.erase(-w+.08,y,z0+.08,w-.08,y+.05,z1-.08)
        ust=j==n-1
        if not ust:
            # camlar
            v.box(-w+.10,y,z1-.08,w-.10,y+.05,z1,CAM2 if (j%3==2) else CAM)
            v.box(-w+.12,y,z0,w-.12,y+.05,z0+.08,CAM)
            for s in(-1,1):
                xa,xb=((w-.08,w) if s>0 else(-w,-w+.08))
                if tip=='minibus':
                    if j>=2:
                        for q0,q1 in((-1.12,-.62),(-.50,.14),(.28,.70)): v.box(xa,y,q0,xb,y+.05,q1,CAM2 if (j+int(q0*9))%4==0 else CAM)
                else:
                    zo=(ca[0]+ca[1])/2+(.02 if tip=='sedan' else .1)
                    v.box(xa,y,z0+.14,xb,y+.05,zo-.04,CAM); v.box(xa,y,zo+.06,xb,y+.05,z1-.12,CAM2 if j%3==1 else CAM)
    # tavan
    v.box(-W+.10,y1-.06,ct[0]+.02,W-.10,y1+.02,ct[1]-.04,B)
    if tip=='minibus':
        v.box(-.3,y1+.02,.3,.3,y1+.16,.5,'#e0b23c'); v.box(-.22,y1+.06,.5,.22,y1+.12,.52,'#2a2620')
        for zz in(-1.0,-.4,.1): v.box(-W+.06,y1+.02,zz,W-.06,y1+.08,zz+.05,G3)
    # koltuklar
    for zz in((-.5,.0) if tip!='minibus' else(-.9,-.3,.4)):
        for s in(-1,1): v.box(s*.28-.18,.34,zz,s*.28+.18,.60,zz+.3,KOLT); v.box(s*.28-.18,.60,zz,s*.28+.18,.92,zz+.09,KOLT2)
    v.box(-.45,.60,ca[1]-.22,.45,.74,ca[1]-.1,'#2a2a28')
    # tamponlar, ışıklar, plaka
    v.box(-W-.02,.24,L-.02,W+.02,.38,L+.06,KROM if tip!='minibus' else '#4a4a46'); v.box(-W-.02,.24,-L-.06,W+.02,.38,-L+.02,KROM if tip!='minibus' else '#4a4a46')
    v.box(-.32,.42,L-.02,.32,.60,L+.02,'#33332f')
    for q in range(-3,4): v.box(q*.1-.01,.42,L-.02,q*.1+.03,.60,L+.03,G3)
    for s in(-1,1):
        v.box(s*.46-.11,.42,L-.04,s*.46+.11,.60,L+.03,'#e8e2c0'); v.box(s*.46-.1,.44,-L-.03,s*.46+.1,.60,-L+.04,'#a8302a'); v.box(s*.32-.04,.44,-L-.03,s*.32+.04,.60,-L+.04,'#d8903a')
        v.box(s*(W+.06)-.05,bel+.02,ca[1]-.22,s*(W+.06)+.05,bel+.14,ca[1]-.12,'#3a3a38')
    v.box(-.18,.40,-L-.04,.18,.50,-L-.01,'#e4e2da')
    # tekerlek boşluğu + teker
    for cz in(.82,-.80):
        for s in(-1,1):
            for q in list(v.v):
                x,y,z=[(c+.5)*R for c in q]
                if abs(x)>.38 and x*s>0 and math.hypot(y-.24,z-cz)<.33: del v.v[q]
    r=__import__('random').Random(hash((tip,hal))%99991 if False else sum(map(ord,tip+hal)))
    if yan:
        def f(i,j,k,c):
            h=hs(i//2,j//2,k//2,5); h2=hs(i,j,k,8); y=(j+.5)*R
            if (c-hexc(CAM)).__abs__().sum()<.12 or (c-hexc(CAM2)).__abs__().sum()<.14: return None
            if c.mean()<.2: return hexc(KOM)*(.8+.5*h2)
            if h<.30: return hexc(PAS2)*(.8+.4*h2)
            if h<.40: return hexc(PAS)*(.75+.4*h2)
            if h>.93: return hexc('#6a645c')*(.8+.3*h2)
            return hexc(KOM2)*(.75+.6*h2)
        yasla(v,f)
        # patlamış delikler
        yasla(v,lambda i,j,k,c: None if (j+.5)*R>bel and hs(i//3,j//3,k//3,21)<.10 else c)
        for cz in(.82,-.80):
            for s in(-1,1): teker(v,s*.52,cz,.17,.10,las=PAS2,jant='#4a4642')
        alcalt(v,.08)
        for _ in range(26):
            x=r.uniform(-.8,.8); z=r.uniform(-1.5,1.5); v.box(x,0,z,x+.12,.05,z+.12,r.choice([KOM,'#3a352f',PAS2]))
    elif hur:
        pasla(v,.16,31)
        # ön ezik: z>0.7 geriye it, aşağı bastır
        nv={}
        for (i,j,k),c in v.v.items():
            z=(k+.5)*R; y=(j+.5)*R; x=(i+.5)*R
            if z>.62:
                e=(z-.62)*.45*(1.0 if x<.1 else .7); z2=z-e; y2=y+(.10*math.sin((z-.6)*7+x*3) if y>.5 else 0)
                nv[(i,int(math.floor(y2/R)),int(math.floor(z2/R)))]=c*(.85+.2*hs(i,j,k,2))
            else: nv[(i,j,k)]=c
        v.v=nv
        # kırık camlar
        yasla(v,lambda i,j,k,c: (None if hs(i//2,j//2,k//2,77)<.55 else hexc('#9fb2b6')*(.7+.4*hs(i,j,k,4))) if (abs(c-hexc(CAM)).sum()<.12 or abs(c-hexc(CAM2)).sum()<.14) and (j+.5)*R>bel else c)
        for n_,(cz,s) in enumerate([(.62,-1),(.70,1),(-.80,-1),(-.80,1)]):
            if n_==0: continue
            teker(v,s*.56,cz,.24,.16)
        v.box(.62,.30,.0,1.10,.98 if tip!='minibus' else 1.3,.07,G2); v.box(.70,.72,.0,1.02,.92,.08,CAM)   # açık kapı
        for _ in range(16):
            x=r.uniform(-.8,.9); z=r.uniform(.8,1.5); v.box(x,0,z,x+.07,.04,z+.07,r.choice(['#9fb2b6',G2,ALT]))
        egil(v)
    else:
        pasla(v,.05,11)
        for cz in(.82,-.80):
            for s in(-1,1): teker(v,s*.56,cz,.24,.16)
        yp=[hexc('#7a6a34'),hexc('#5d6b34'),hexc('#8a5a30')]
        ust={}
        for (i,j,k) in v.v: ust[(i,k)]=max(ust.get((i,k),-9),j)
        for (i,k),j in ust.items():
            if hs(i,k,3,55)<.05 and j*R>.6: v.v[(i,j+1,k)]=yp[int(hs(i,k,9)*3)]
    return v

def alcalt(v,d):
    n=int(round(d/R)); v.v={(i,j-n if (j-n)>=0 else 0,k):c for (i,j,k),c in v.v.items()}
def egil(v):
    v.v={(i,max(0,int(math.floor(j-(.10/R)*max(0,(-i*R))*max(0,(k*R+.4))*.9+.5))) if j*R>.02 else j,k):c for (i,j,k),c in v.v.items()}

def tir_kabin():
    v=Voxel(.1); 
    v.box(-.55,.35,2.0,.55,.60,3.8,ALT)
    v.box(-.75,.50,2.5,.75,2.10,3.8,G); v.erase(-.62,.9,2.6,.62,2.0,3.7)
    v.box(-.75,2.1,2.5,.75,2.3,3.6,G); v.box(-.75,2.3,2.5,.75,2.6,3.1,G2); v.box(-.65,2.6,2.5,.65,2.7,2.9,G2)
    v.box(-.60,1.4,3.72,.60,1.95,3.85,CAM); v.box(.0,1.4,3.72,.06,1.95,3.86,G2); v.box(-.5,1.7,3.72,-.2,1.9,3.86,CAM2)
    for s in(-1,1):
        xa,xb=((.66,.76) if s>0 else(-.76,-.66))
        v.box(xa,1.4,2.8,xb,1.95,3.6,CAM); v.box(xa,1.7,3.0,xb,1.9,3.2,CAM2); v.box(xa,.6,2.7,xb,.65,3.7,G3); v.box(xa,1.15,2.75,xb,1.25,2.95,KROM); v.box(xa,.6,2.65,xb,2.0,2.7,G3)
        v.box(s*.85-.06,1.4,3.7,s*.85+.06,1.9,3.8,'#2e2e2c'); v.box(s*.62-.05,.6,2.3,s*.62+.05,2.8,2.4,KROM)
        v.box(s*.5-.14,.62,3.78,s*.5+.14,.86,3.92,'#e8e2c0')
        v.box(s*.6-.2,.40,1.7,s*.6+.2,.75,2.3,'#8f918e')
    v.box(-.5,.9,3.78,.5,1.3,3.88,'#2c2c2a')
    for q in(.95,1.1,1.25): v.box(-.5,q,3.8,.5,q+.05,3.92,KROM)
    v.box(-.78,.35,3.8,.78,.60,3.98,'#4a4a46'); v.box(-.2,.42,3.9,.2,.55,4.0,'#e4e2da')
    v.box(-.62,.9,2.6,.62,1.35,2.9,KOLT)
    pasla(v,.08,3)
    global R
    r0=R; R=.1
    for s in(-1,1): teker(v,s*.66,3.1,.38,.3)
    R=r0
    return v
def tir_dorse():
    global R
    v=Voxel(.1)
    v.box(-.5,.40,-3.9,.5,.62,2.3,ALT)
    v.box(-.75,.62,-3.9,.75,2.65,2.35,G); v.erase(-.65,.75,-4.0,.65,2.55,2.2)
    v.box(-.65,.66,-3.9,.65,.75,2.2,'#6a5236')
    for q in range(12):
        z=-3.8+q*.5
        for s in(-1,1): v.box(s*.78-.05,.7,z,s*.78+.05,2.6,z+.15,G2)
        v.box(-.75,2.62,z,.75,2.72,z+.12,G2)
    for s in(-1,1): v.box(s*.76-.05,1.45,-3.9,s*.76+.05,1.75,2.3,G3); v.box(s*.76-.05,.62,-3.9,s*.76+.05,.72,2.35,G3); v.box(s*.76-.05,2.55,-3.9,s*.76+.05,2.68,2.35,G3)
    # açık arka kapı + içeride koliler
    for (x,y,z,w,h) in [(-.55,.75,-2.9,.5,.5),(.05,.75,-2.6,.55,.6),(-.6,1.25,-2.8,.45,.4),(-.5,.75,-1.9,1.0,1.2)]:
        v.box(x,y,z,x+w,y+h,z+.6,'#a07c4c'); v.box(x+w/2-.05,y,z-.02,x+w/2+.05,y+h,z+.6,'#c9b98e')
    v.box(.75,.66,-4.6,.85,2.55,-3.9,G2); v.box(-.85,.66,-4.5,-.75,2.55,-3.9,G2)
    v.box(.7,.6,-3.98,.8,.8,-3.9,'#a8302a'); v.box(-.8,.6,-3.98,-.7,.8,-3.9,'#a8302a'); v.box(-.75,.35,-4.0,.75,.50,-3.9,'#4a4a46')
    pasla(v,.10,9)
    r0=R; R=.1
    for z in(-1.9,-2.8):
        for s in(-1,1): teker(v,s*.62,z,.38,.3)
    R=r0
    for s in(-1,1): v.box(s*.55-.03,.0,1.2,s*.55+.03,.6,1.3,'#4a4a46')
    return v
M={}
for t in('sedan','hatch','minibus'):
    for h in('saglam','yanik','hurda'): M['oto_%s_%s'%(t,h)]=govde(t,h)
M['tir_kabin']=tir_kabin(); M['tir_dorse']=tir_dorse()
def doldur(v):
    """Dışarıdan görünmeyen boşlukları doldur (iç yüzler çizilmesin)."""
    a=np.array(list(v.v)); mn=a.min(0)-1; mx=a.max(0)+2; g=np.zeros(mx-mn,bool)
    for q in v.v: g[tuple(np.array(q)-mn)]=True
    dis=np.zeros_like(g); yig=[(0,g.shape[1]-1,0)]; dis[yig[0]]=True
    while yig:
        x,y,z=yig.pop()
        for d in((1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)):
            n=(x+d[0],y+d[1],z+d[2])
            if all(0<=n[i]<g.shape[i] for i in range(3)) and not g[n] and not dis[n]: dis[n]=True; yig.append(n)
    for q in np.argwhere(~g&~dis): v.v[tuple(int(i) for i in q+mn)]=hexc(ALT)
for q in M.values(): doldur(q)
yaz_glb(M,sys.argv[1] if len(sys.argv)>1 else os.path.join(os.path.dirname(__file__),'../varliklar/araclar.glb'))
