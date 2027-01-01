#!/usr/bin/env python3
"""Hurda helikopterler (ikinci seçki, 6-10).  python3 heli_model.py <çıkış klasörü>
Burun +x, yukarı +y. Düğümler: govde, rotor0 (rotor1), kuyruk; oyundaki ucus.gd / heli_giris.gd aynı adları döndürür."""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from voxel_modeller import Voxel, hs, hexc, yaz_glb
import voxel_modeller as vm
R=.1
DEMIR='#4a4d50'; KOYU='#26282b'; PAS='#8a4a26'; PAS2='#5e3320'; BORU='#6f7477'; AHSAP='#7a5533'; BANT='#b9b5a6'; LAS='#1c1c1e'; CAM='#5f8fa0'; CAM2='#86b3bd'; CAT='#cfe0e0'

def yama(pal, seed, bx=6, by=5, bz=6, pas=.16, dikis=True):
    """Saç yamalar: bölgeyi levhalara böler, her levha ayrı renkten; kenarı koyu dikiş, köşesi perçin, aralara pas"""
    P=[hexc(c) for c in pal]; p1=hexc(PAS); p2=hexc(PAS2)
    def f(i,j,k):
        kay=int(hs(j//by,k//bz,0,seed+9)*bx)
        a,b,c=(i+kay)//bx,j//by,k//bz
        r=hs(a,b,c,seed); col=P[0] if r<.42 else P[1+int((r-.42)/.58*(len(P)-1))%(len(P)-1)]
        col=col*(.9+.2*hs(a,b,c,seed+1))
        u,v=(i+kay)%bx,j%by
        if dikis and (u==0 or v==0):
            col=col*.66
            if (u+v)%2==0 and hs(i,j,k,seed+2)<.5: col=col*1.5
        h=hs(i//2,j//2,k//2,seed+3); h2=hs(i,j,k,seed+4)
        if h<pas and h2<.75: col=(p1 if h2<.45 else p2)*(.85+.3*h2)
        elif h2<pas*.18: col=p2
        return np.clip(col,0,1)
    return f

def loft(v, kes, col, ic=True, n=2.6):
    """kes: [(x, yarımgen, alt, üst)] kesitlerini yumuşak dolgu ile birleştirir"""
    a=int(round(kes[0][0]/R)); b=int(round(kes[-1][0]/R))
    for i in range(a,b+1):
        x=i*R
        for q in range(len(kes)-1):
            if kes[q][0]-1e-6<=x<=kes[q+1][0]+1e-6: break
        t=(x-kes[q][0])/max(1e-6,kes[q+1][0]-kes[q][0]); t=max(0,min(1,t))
        w,y0,y1=[kes[q][m]+(kes[q+1][m]-kes[q][m])*t for m in(1,2,3)]
        cy=(y0+y1)/2; h=(y1-y0)/2
        for j in range(int(math.floor(y0/R)),int(math.ceil(y1/R))+1):
            for k in range(-int(w/R)-1,int(w/R)+2):
                e=abs((j*R-cy)/max(h,.05))**n+abs(k*R/max(w,.05))**n
                if e<=1.0:
                    c=col(i,j,k) if callable(col) else hexc(col)
                    v.v[(i,j,k)]=np.clip(c*(1+(hs(i,j,k)-.5)*.08),0,1)

def boya(v, kosul, col, seed=0):
    for q in list(v.v):
        if kosul(*q):
            c=col(*q) if callable(col) else col; c=hexc(c) if isinstance(c,str) else c; v.v[q]=np.clip(c*(1+(hs(*q,seed)-.5)*.1),0,1)

def cam(v, kosul, cat=3, bant=None, seed=5, cerceve=None):
    """Cam bölgesi: üstü açık altı koyu; çatlak ve koli bandı"""
    L=[q for q in v.v if kosul(*q)]
    if not L: return
    y0=min(q[1] for q in L); y1=max(q[1] for q in L)
    for q in L:
        t=(q[1]-y0)/max(1,y1-y0); c=hexc('#35525e')*(1-t)+hexc('#8fc0c8')*t
        if (q[0]+q[1]+q[2])%7==0: c=c*1.18
        if hs(q[0]//2,q[1]//2,q[2]//2,seed)<.06: c=hexc('#1a2326')        # kırık göz
        if cerceve and cerceve(*q): c=hexc(KOYU)*1.3
        v.v[q]=np.clip(c,0,1)
    rng=random.Random(seed)
    for _ in range(cat):
        q=rng.choice(L); x,y,z=q; dx,dy,dz=rng.choice([1,-1,0]),rng.choice([1,-1]),rng.choice([1,-1,0])
        for s in range(5):
            p=(x+dx*s,y+dy*(s//2),z+dz*s)
            for e in((0,0,0),(1,0,0),(-1,0,0),(0,0,1),(0,0,-1)):
                u=(p[0]+e[0],p[1]+e[1],p[2]+e[2])
                if u in v.v and kosul(*u): v.v[u]=hexc(CAT); break
    if bant:
        for q in L:
            if bant(*q): v.v[q]=np.clip(hexc(BANT)*(1+(hs(*q)-.5)*.12),0,1)

def tel(v,a,b,c=BORU,th=1): v.line(a,b,c,th)

def kizak(v,x0,x1,y,z,ust,c=DEMIR,ayak=None,kirik=False):
    for s in(-1,1):
        zz=z*s
        v.line((x0,y,zz),(x1,y,zz),c); v.line((x1,y,zz),(x1+.35,y+.25,zz),c)
        for ax in(ayak or (x0+.5,x1-.5)): v.line((ax,y,zz),(ax,ust,zz*.6),c)
    if kirik:      # öbür ayağı kalasla desteklenmiş
        v.box(x0+.2,y-.02,z-.05,x0+1.0,y+.1,z+.15,AHSAP)

def pervane(kol,boy,gen=3,pal=('#5b6e8c','#4b5b74'),uc=PAS,kirik=None,gobek=True,sar=None):
    """kol sayısı, uzunluk; kirik: ucu kopmuş kol; sar: kumaş/bantla sarılmış kol"""
    v=Voxel(R)
    for q in range(kol):
        a=math.tau*q/kol; L=boy-(0.8 if kirik==q else 0)
        for s in range(3,int(L/R)*2):
            d=s*R/2; cx,cz=math.cos(a)*d,math.sin(a)*d
            for g in range(gen):
                o=(g-(gen-1)/2)*R
                x,z=cx-math.sin(a)*o,cz+math.cos(a)*o
                c=pal[int(hs(s//12,q,0,3)*len(pal))%len(pal)]
                if d>L-.35: c=uc
                if kirik==q and d>L-.15 and g==0: continue
                if sar==q and boy*.45<d<boy*.62: c=BANT if (s//2)%2 else '#8f8b7e'
                v.put(x,.1+(0.0 if d<L*.6 else -.0),z,c)
    if gobek:
        v.box(-.2,0,-.2,.3,.1,.3,DEMIR); v.box(-.1,.1,-.1,.2,.3,.2,PAS); 
        for q in range(kol):
            a=math.tau*q/kol; v.line((0,.2,0),(math.cos(a)*.5,.2,math.sin(a)*.5),KOYU)
    return v

def kuyrukp(kol,boy,c='#8b8f92',uc=PAS):
    v=Voxel(R)
    for q in range(kol):
        a=math.tau*q/kol+.3
        for s in range(0,int(boy/R)*2): v.put(math.cos(a)*s*R/2,math.sin(a)*s*R/2,0,uc if s*R/2>boy-.2 else c)
    v.put(0,0,.1,KOYU); return v

def delik(v,n,seed,kosul=lambda *q:True):
    rng=random.Random(seed); L=[q for q in v.v if kosul(*q)]
    for _ in range(n):
        q=rng.choice(L); v.v[q]=hexc('#141416')
        for e in((1,0,0),(0,1,0),(-1,0,0),(0,-1,0)):
            u=(q[0]+e[0],q[1]+e[1],q[2])
            if u in v.v and rng.random()<.6: v.v[u]=v.v[u]*.6

def cember(v,x,y,z,r,c=LAS,jant='#8d8f8e',gen=1,tel_=False):
    n=int(round(r/R))
    for a in range(-n,n+1):
        for b in range(-n,n+1):
            d=math.hypot(a,b)
            if d>n+.3: continue
            if tel_ and n*.35<d<n-.6 and abs(a)>0 and abs(b)>0 and abs(a)!=abs(b): continue
            for g in range(gen): v.put(x+a*R,y+b*R,z+g*R,c if d>n-.7 else(jant if d>.6 else KOYU))

# ---------------------------------------------------------------- 1. Cam fanus: kafes kuyruklu eski ilaçlama helikopteri
def fanus():
    v=Voxel(R)
    # kafes kuyruk
    U=[(-.5,1.4,.45),(-.5,1.4,-.45),(-.5,.3,0)]; S=[(-4.5,1.45,.1),(-4.5,1.45,-.1),(-4.5,1.2,0)]
    for a,b in zip(U,S): v.line(a,b,'#a8632f',1)
    def p(h,t): return tuple(U[h][m]+(S[h][m]-U[h][m])*t for m in range(3))
    for s in range(6):
        t0,t1=s/6,(s+1)/6; c=['#6f7477','#8a4a26'][s%2]
        for(h,g)in((1,2),(2,0)): v.line(p(h,t0 if s%2 else t1),p(g,t1 if s%2 else t0),c)
        v.line(p(0,t0),p(1,t0),c)
    v.box(-3.3,.9,-.15,-2.8,1.45,.2,'#3f6fa0')      # kafesi tutan mavi saç yama
    v.line((-4.5,1.3,0),(-4.5,.55,0),PAS); v.line((-4.9,.95,0),(-4.3,.95,0),PAS)
    # motor: ortada açıkta
    f=yama(['#54575a','#6a5a48','#3d4043'],11,3,3,3,.3)
    v.box(-.7,.35,-.45,.3,1.35,.45,f); 
    for s in(-1,1):
        for q in range(3): v.box(-.6+q*.3,.6,.45*s-.05,-.45+q*.3,1.2,.45*s+.25*s,'#77736a')
        v.line((-.6,.55,.5*s),(-1.3,.3,.6*s),PAS2,2)
    v.box(-.35,1.35,-.1,-.05,2.0,.2,BORU); 
    for s in(-1,1): v.line((-.6,1.3,.35*s),(-.2,1.85,0),DEMIR); v.line((.25,1.3,.35*s),(-.2,1.85,0),DEMIR)
    # eyer depolar: biri kırmızı bidon, biri süt güğümü rengi
    for s,c in((1,'#a33a2a'),(-1,'#b8b3a2')):
        for a in range(-3,4):
            for b in range(-3,4):
                if a*a+b*b<=9:
                    for i in range(-8,1): v.put(i*R,1.2+a*R,(.75*s)+b*R,hexc(c)*(.75 if i in(-8,-4,0) else 1))
    # fanus
    cx,cy,r=1.15,.95,1.0
    for i in range(-11,12):
        for j in range(-11,12):
            for k in range(-10,11):
                d=math.sqrt((i*R/1.0)**2+(j*R/1.0)**2+(k*R/.95)**2)
                if r-.14<d<=r: v.put(cx+i*R,cy+j*R,k*R,CAM)
    i0=int(round(cx/R)); j0=int(round(cy/R))
    ic=lambda i,j,k: i>=i0-4 and math.sqrt((i-i0)**2+(j-j0)**2+(k/.95)**2)>8.2 and j>j0-7
    cam(v,ic,7,lambda i,j,k:(abs((i-i0)-(j-j0)*.6+3)<1 and k>0) or (abs((j-j0)+(i-i0)*.5-6)<.8 and k<1),seed=3,cerceve=lambda i,j,k:k in(0,) or i==i0-4 or j==j0-6)
    boya(v,lambda i,j,k:i>=i0-11 and j<=j0-7 and math.sqrt((i-i0)**2+(j-j0)**2+k*k)<11,yama(['#c9a13a','#8a4a26','#5f7d4a'],4,4,3,4,.2))
    boya(v,lambda i,j,k:i<i0-4 and i>=i0-10 and math.sqrt((i-i0)**2+(j-j0)**2+k*k)<10.4 and math.sqrt((i-i0)**2+(j-j0)**2+k*k)>8.2,yama(['#c9a13a','#b98d2c','#5f7d4a','#8a4a26'],6,4,4,4,.18))
    v.box(.6,.2,-.4,1.0,1.05,.4,'#6b3f2a')          # içerideki koltuk fanusun camından görünmese de kenardan seçilir
    kizak(v,-1.0,1.7,-.5,.9,.4,'#6f7477',(-.6,1.1),True)
    delik(v,6,2)
    return {'govde':v,'rotor0':(pervane(2,3.1,3,('#9aa0a3','#7b8184'),'#c9a13a',None,True,1),(-.2,2.0,0)),'kuyruk':(kuyrukp(2,.7,'#c9a13a','#a33a2a'),(-4.5,1.4,.2))}

# ---------------------------------------------------------------- 2. Dolmuş: minibüs gövdesine pervane takılmış
def dolmus():
    v=Voxel(R); W=.85
    g=yama(['#d8a526','#d8a526','#cf9a20','#8a4a26','#5b7f9a'],21,7,6,7,.1)
    v.box(-1.8,-.1,-W,1.7,1.75,W,g); 
    v.erase(1.2,.95,-W,1.8,1.8,W); v.box(1.1,.9,-W,1.3,1.75,W,g); v.box(1.2,-.1,-W,2.0,.9,W,g)      # burun
    v.box(1.6,.8,-W,2.0,.9,W,'#b5861a')
    v.box(-1.8,1.65,-W,1.3,1.8,W,'#e5e0d0'); v.box(-1.8,.75,-W-.02,2.0,.85,W+.02,'#2f2c28')
    # camlar
    def c1(i,j,k): return 9<=j<=15 and ((abs(k)>=8 and -17<=i<=10 and (i+17)%6!=0) or (i>=11 and i<=13 and abs(k)<=6))
    cam(v,c1,5,lambda i,j,k:(i>=11 and abs(k+j-10)<1),seed=8)
    boya(v,lambda i,j,k:k>=8 and -5<=i<=-1 and 9<=j<=15,AHSAP)      # bir cam yerine tahta
    boya(v,lambda i,j,k:k>=8 and i in(-5,-1) and 9<=j<=15,'#55391f')
    # ön yüz: farlar, panjur, plaka, tampon
    for s in(-1,1): v.box(1.95,.35,.45*s-.1,2.1,.6,.45*s+.15,'#f0e6b8' if s>0 else '#2b2b2b')
    v.box(1.95,.3,-.25,2.05,.6,.3,KOYU); v.box(2.0,.02,-.3,2.1,.18,.35,'#e9e6da'); v.box(1.95,-.15,-.9,2.15,0,.9,'#8d9194')
    # tavan bagajı, üstünde bidon ve sandık
    for z in(-.7,.7): v.line((-1.6,2.0,z),(-.9,2.0,z),DEMIR)
    v.box(-1.7,1.8,-.6,-1.0,2.25,.0,'#7a5533'); v.box(-1.6,1.8,.15,-1.1,2.35,.6,'#3f6fa0')
    # pervane kulesi
    v.box(-.6,1.8,-.35,.5,2.05,.35,yama(['#54575a','#6a5a48'],3,3,3,3,.3)); v.box(-.15,2.05,-.15,.15,2.45,.15,BORU)
    for s in(-1,1): v.line((-.5,2.05,.3*s),(0,2.4,0),DEMIR); v.line((.45,2.05,.3*s),(0,2.4,0),DEMIR)
    v.line((-.6,1.95,-.45),(-1.0,1.95,-.9),PAS2,2)
    # kuyruk: sokak lambası direği, ucunda trafik levhası
    v.line((-1.7,1.3,0),(-4.5,1.75,0),'#7d8588',2); v.line((-1.7,.6,0),(-3.2,1.45,0),PAS,1)
    for x in(-2.3,-3.1,-3.9): v.box(x-.1,1.2+(-x-1.7)*.16,-.1,x+.1,1.6+(-x-1.7)*.16,.25,BANT)
    for a in range(-5,6):
        for b in range(-5,6):
            d=math.hypot(a,b)
            if d<=5.3: v.put(-4.6+a*R,2.1+b*R,0,'#ece8dc' if abs(b)<=1 and abs(a)<=3 else ('#a8352a' if d<4.6 else '#d8d2c2'))
    # tekerlekler duruyor
    for x in(-1.2,1.2):
        for s in(-1,1): cember(v,x,-.15,(.8 if s>0 else -.9),.35,gen=2)
    delik(v,7,4,lambda i,j,k:j<8)
    return {'govde':v,'rotor0':(pervane(4,2.9,3,('#4a4d50','#6b6f72'),'#d8a526',2),(0,2.4,0)),'kuyruk':(kuyrukp(3,.6),(-4.4,1.75,.3))}

# ---------------------------------------------------------------- 3. Muz: iki pervaneli nakliye
def muz():
    v=Voxel(R)
    g=yama(['#5c6b45','#5c6b45','#4b5838','#8a4a26','#8c8a78','#3f6fa0'],31,7,5,7,.14)
    loft(v,[(-3.9,.35,1.1,1.9),(-3.2,.6,.7,2.0),(-1.8,.75,.25,1.65),(0,.8,0,1.4),(1.4,.78,0,1.5),(2.3,.62,.1,1.55),(2.9,.35,.3,1.2)],g,n=3.2)
    loft(v,[(-4.0,.15,1.7,2.3),(-3.5,.28,1.6,2.9),(-2.9,.25,1.6,2.9),(-2.4,.1,1.5,2.1)],g)      # arka kule
    loft(v,[(1.0,.12,1.3,1.6),(1.5,.25,1.3,2.0),(2.0,.2,1.3,1.9)],yama(['#8c8a78','#5c6b45'],5,4,4,4,.2))
    cam(v,lambda i,j,k:i>=20 and j>=7 and not(k==0),5,lambda i,j,k:abs(j-10-k*.5)<.7,seed=12)
    boya(v,lambda i,j,k:i>=20 and j>=7 and k==0,KOYU)
    for q in range(6):      # lombozlar
        x=-2.2+q*.65; i0=int(round(x/R)); j0=8+max(0,int((-x-.6)*2.2))
        for s in(-1,1):
            boya(v,lambda i,j,k:abs(i-i0)<=1 and abs(j-j0)<=1 and k*s>=5,'#30474f' if q!=3 else AHSAP)
    # yan kapı yok: karanlık, içinden halat sarkar
    boya(v,lambda i,j,k:8<=i<=14 and 2<=j<=11 and k>=6,'#15171a'); v.box(.75,.1,.75,1.55,.2,.95,BORU)
    boya(v,lambda i,j,k:-9<=i<=-7,'#c9a13a')        # solmuş sarı kuşak
    boya(v,lambda i,j,k:i in(-10,-6) and j%3!=0,'#2a2c2a')
    for s in(-1,1): cember(v,-2.4,.0,.75*s,.3); v.line((-2.4,0,.7*s),(-2.2,.8,.5*s),DEMIR)
    cember(v,2.0,-.35,0,.3,gen=2); v.line((2.0,-.3,0),(2.0,.2,0),DEMIR)
    v.box(1.4,2.0,-.1,1.7,2.15,.15,BORU); v.box(-3.35,2.85,-.1,-3.05,3.0,.15,BORU)
    v.line((-2.9,1.9,.45),(-3.6,1.7,.75),PAS2,2)      # egzoz
    delik(v,12,9)
    return {'govde':v,'rotor0':(pervane(3,2.5,3,('#5b5f62','#474b4e'),'#c9a13a',None,True,0),(1.5,2.1,0)),'rotor1':(pervane(3,2.5,3,('#6b5a46','#5b5f62'),'#a33a2a',1),(-3.2,2.95,0))}

# ---------------------------------------------------------------- 4. İskelet: boru kafes, araba koltuğu, bisiklet tekeri
def iskelet():
    v=Voxel(R); B='#9a4a2a'
    for s in(-1,1):
        z=.5*s
        P=[(1.9,.25,z*.5),(1.3,0,z),(-.9,0,z),(-1.2,.9,z*.8),(-.2,1.75,z*.4),(1.1,1.45,z*.7),(1.9,.25,z*.5)]
        for a,b in zip(P,P[1:]): v.line(a,b,B if s>0 else '#3f6fa0')
        v.line((1.3,0,z),(1.1,1.45,z*.7),BORU); v.line((-.9,0,z),(-.2,1.75,z*.4),BORU)
    for a in((1.3,0),(-.9,0),(1.1,1.45)): v.line((a[0],a[1],-.5),(a[0],a[1],.5),BORU)
    v.box(-.8,-.05,-.45,1.3,.05,.5,lambda i,j,k: AHSAP if k%3 else '#55391f')       # tahta döşeme
    # koltuklar: araba koltuğu + mutfak sandalyesi
    v.box(.1,.1,-.45,.65,.35,.0,'#7b2f2a'); v.box(-.05,.1,-.45,.15,1.05,.0,'#8f3a33')
    v.box(.1,.35,.1,.5,.45,.45,AHSAP); v.box(.1,.1,.1,.15,1.0,.15,AHSAP); v.box(.1,.1,.4,.15,1.0,.45,AHSAP); v.box(.1,.75,.1,.15,1.0,.45,AHSAP)
    v.box(.35,.1,.1,.5,.35,.15,AHSAP); v.box(.35,.1,.4,.5,.35,.45,AHSAP)
    # ön panel: araba direksiyonu, tek far
    v.box(1.3,.1,-.4,1.45,.8,.4,yama(['#5b7f9a','#8a4a26'],3,3,3,3,.2)); v.line((1.2,.85,-.35),(1.2,.85,-.05),KOYU); v.line((1.1,1.0,-.35),(1.1,1.0,-.05),KOYU)
    v.box(1.9,.3,-.15,2.1,.55,.2,'#f0e6b8')
    # motosiklet motoru ve mavi plastik bidon
    v.box(-.9,.1,-.35,-.3,.85,.35,yama(['#54575a','#77736a','#3d4043'],7,2,3,2,.25))
    for s in(-1,1): v.line((-.6,.3,.4*s),(-1.7,.15,.45*s),'#a7abad',1)
    for a in range(-3,4):
        for b in range(-3,4):
            if a*a+b*b<=10:
                for j in range(9,15): v.put(-.75+a*R,j*R,b*R,hexc('#2f62a8')*(.75 if j in(9,12,14) else 1))
    v.box(-.3,1.7,-.15,.1,1.85,.2,DEMIR); v.box(-.2,1.8,-.05,.05,2.1,.1,BORU)
    # kuyruk: uç uca bağlanmış borular, ip ve bez
    v.line((-1.1,.9,0),(-2.5,1.05,0),'#9aa0a3',2); v.line((-2.4,1.05,0),(-4.3,1.3,0),B,1); v.line((-2.4,1.15,0),(-4.3,1.4,0),B,1)
    for x in(-2.5,-3.4): v.box(x-.15,.95,-.1,x+.15,1.35,.2,BANT)
    v.line((-.3,1.75,0),(-4.2,1.5,0),'#3a3a3a'); v.line((-.9,0,0),(-3.0,1.1,0),PAS)
    for a in range(0,7):
        for b in range(0,8-a): v.put(-4.7+a*R,1.3+b*R,0,'#c9c3b0' if (a+b)%4 else '#a33a2a')         # tabela parçasından dümen
    # bisiklet tekerleri
    for s in(-1,1): cember(v,-.6,-.35,.7*s,.45,'#1c1c1e','#b9bdbf',tel_=True); v.line((-.6,-.35,.5*s),(-.6,0,.5*s),BORU)
    cember(v,1.5,-.3,0,.4,'#1c1c1e','#b9bdbf',tel_=True); v.line((1.5,-.3,.1),(1.5,.15,.1),BORU)
    # tente: yırtık branda
    for i in range(-2,12):
        for k in range(-5,6):
            if hs(i//2,k//2,0,4)>.14: v.put(i*R,1.55-max(0,i-2)*.02+ (.1 if i<3 else 0),k*R,'#6d7a4a' if (k//2)%2 else '#8b9668')
    return {'govde':v,'rotor0':(pervane(2,2.8,2,('#7a5533','#8d6540'),'#a33a2a',None,True,0),(-.1,2.1,0)),'kuyruk':(kuyrukp(2,.5,'#c9c3b0'),(-4.2,1.4,.2))}

# ---------------------------------------------------------------- 5. Vinç: altına kamyon kasası asılmış omurga helikopter
def vinc():
    v=Voxel(R); g=yama(['#b5532a','#b5532a','#9c4522','#d2cdbb','#6b6f72'],51,6,4,6,.18)
    loft(v,[(1.1,.55,.95,2.0),(1.7,.65,.75,2.0),(2.3,.55,.7,1.85),(2.8,.3,.85,1.45)],g,n=3)      # küçük kabin
    cam(v,lambda i,j,k:i>=19 and j>=11,5,lambda i,j,k:abs(k-2)<1 and j>12,seed=14,cerceve=lambda i,j,k:abs(k)==0 or j==11)
    cam(v,lambda i,j,k:13<=i<=17 and 12<=j<=17 and abs(k)>=5,2,seed=15)
    v.box(-1.9,1.5,-.25,1.3,1.95,.25,g)                     # omurga
    loft(v,[(-4.6,.1,1.95,2.15),(-1.8,.22,1.5,1.95)],g)
    v.line((-4.5,2.0,0),(-4.9,2.9,0),'#b5532a',2); v.line((-4.4,2.0,0),(-4.8,2.9,0),'#d2cdbb',1); v.line((-4.7,2.4,-.5),(-4.7,2.4,.5),PAS)
    for s in(-1,1):                                         # üstte iki açık motor
        for i in range(-10,5):
            for a in range(-2,3):
                for b in range(-2,3):
                    if a*a+b*b<=5: v.put(i*R,2.2+a*R,.35*s+b*R,hexc('#6f7477' if i%4 else '#3b3e41')*(1 if s>0 else .85))
        v.put(-1.1,2.2,.35*s,'#15171a')
    v.box(-.35,2.0,-.15,.0,2.6,.2,BORU)
    for s in(-1,1):                                         # uzun bacaklar
        v.line((-.9,1.6,.2*s),(-1.1,-.3,1.0*s),DEMIR,1); v.line((.3,1.6,.2*s),(-1.1,.4,.9*s),BORU); cember(v,-1.1,-.4,1.0*s,.35)
    cember(v,2.1,-.4,0,.3,gen=2); v.line((2.1,-.3,0),(2.1,.8,0),DEMIR)
    # asılı yolcu kutusu: kamyon kasasından
    k=yama(['#4d7391','#4d7391','#3f6180','#d2cdbb','#8a4a26'],55,8,4,8,.12)
    v.box(-1.0,.0,-.6,1.0,1.0,.6,k); v.box(-1.05,.95,-.65,1.05,1.05,.65,'#33383b'); v.box(-1.05,-.05,-.65,1.05,.05,.65,'#33383b')
    for i in range(-9,10,3): v.box(i*R,.1,.6,i*R+.05,.95,.68,'#3a566e')
    boya(v,lambda i,j,k_:-4<=i<=2 and 1<=j<=8 and k_>=5,'#14171a')                                     # açık kapı
    v.box(-.45,.05,.62,.35,.15,.8,AHSAP)
    boya(v,lambda i,j,k_:5<=i<=8 and 4<=j<=7 and k_>=5,'#86b3bd'); boya(v,lambda i,j,k_:i==7 and 4<=j<=7 and k_>=5,CAT)
    for x in(-.9,.9):
        for s in(-1,1): v.line((x,1.05,.5*s),(x*.6,1.55,.15*s),'#8d9194')
    for s in range(4): v.put(.0,-.1-s*R,.7,'#a88a56')     # sarkan halat
    delik(v,9,6)
    return {'govde':v,'rotor0':(pervane(5,2.9,3,('#3d4043','#54575a','#6b5a46'),'#d2cdbb',3,True,1),(-.2,2.6,0)),'kuyruk':(kuyrukp(4,.7),(-4.8,2.75,.2))}

ADLAR=[('Cam Fanus',fanus),('Uçan Dolmuş',dolmus),('Çift Pervane',muz),('Boru İskelet',iskelet),('Vinç Helikopter',vinc)]
if __name__=='__main__':
    import json,struct
    cik=sys.argv[1]; os.makedirs(cik,exist_ok=True)
    for n,(ad,f) in enumerate(ADLAR):
        m=f(); M={}; yer={}
        for q in m.values():
            vx=q[0] if isinstance(q,tuple) else q
            for u,c in vx.v.items():
                g=float(c.mean()); vx.v[u]=np.clip((g+(c-g)*.8)*.92,0,1)
        for k,q in m.items():
            vx,p=q if isinstance(q,tuple) else (q,(0,0,0)); M[k]=vx; yer[k]=p
        eski=Voxel.mesh; Voxel.mesh=lambda self,ground=False: eski(self,False)
        yol=f'{cik}/heli_{n+6}.glb'; yaz_glb(M,yol); Voxel.mesh=eski
        b=open(yol,'rb').read(); L=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+L]); kal=b[20+L:]
        for d in j['nodes']:
            if d.get('name') in yer: d['translation']=list(map(float,yer[d['name']]))
        s=json.dumps(j).encode(); s+=b' '*(-len(s)%4)
        open(yol,'wb').write(b'glTF'+struct.pack('<II',2,20+len(s)+len(kal))+struct.pack('<I',len(s))+b'JSON'+s+kal)
        print(ad,sum(len(x.v) for x in M.values()),os.path.getsize(yol)//1024,'KB')
