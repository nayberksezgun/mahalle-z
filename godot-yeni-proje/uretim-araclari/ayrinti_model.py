#!/usr/bin/env python3
"""Evlere takılan ayrıntılar: baca, anten, çanak, güneş enerjisi, klima, çamaşır, sarmaşık, afiş, odun, çöp, koli, saksı, bidon -> ayrinti.glb
Kök: duvara takılanlarda duvar yüzü z=0 (dışarı +z), çatıdakilerde çatı y=0, yerdekilerde duvar dibi z=0."""
import sys, math, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from voxel_modeller import Voxel, hs, hexc, yaz_glb
import heli_esnaf as H
R=.05
def L(h): return hexc(h)**2.0
class V(Voxel):
    """renkler doğrusal uzayda"""
    def put(s,x,y,z,c,j=0.0): super().put(x,y,z,L(c) if isinstance(c,str) else c,j)
def kut(v,x0,y0,z0,x1,y1,z1,c,d=.06):
    r=v.r
    for i in range(int(round((x1-x0)/r))):
        for j in range(int(round((y1-y0)/r))):
            for k in range(int(round((z1-z0)/r))):
                q=c(i,j,k) if callable(c) else c
                if q is None: continue
                q=L(q) if isinstance(q,str) else q
                v.put(x0+(i+.5)*r,y0+(j+.5)*r,z0+(k+.5)*r,q*(1+(hs(i//2,j//2,k//2,7)-.5)*2*d))
def baca():
    v=V(R); t=['#9a5a44','#8b4f3c','#a7664d']
    kut(v,-.25,-.6,-.2,.25,.85,.2,lambda i,j,k:'#b9a894' if j%3==2 or (i+(j//3%2)*2+k)%5==0 else t[int(hs((i+(j//3%2)*2)//5,j//3,k//5)*3)],.03)
    kut(v,-.3,.85,-.25,.3,.95,.25,'#a79d8c'); 
    for x in(-.15,.1): kut(v,x-.05,.95,-.1,x+.1,1.15,.05,'#8a4a34'); kut(v,x,1.1,-.05,x+.05,1.15,0,'#1a1614')
    return v
def anten():
    v=V(R); kut(v,0,-.5,0,.05,1.5,.05,'#8d9194'); kut(v,-.6,1.35,0,.6,1.4,.05,'#a9adb0')
    for n,x in enumerate((-.55,-.35,-.15,.1,.3,.5)): l=.32-.03*n; kut(v,x,1.35,-l,x+.05,1.4,l,'#b9bdc0')
    kut(v,-.25,1.0,0,.25,1.05,.05,'#a9adb0'); return v
def canak():
    v=V(R); kut(v,0,-.4,0,.05,.35,.05,'#7d8285')
    for a in range(-7,8):
        for b in range(-7,8):
            d=math.hypot(a,b)/7
            if d<=1.04:
                y,z=b*R,(.10 if d>.72 else .05)      # dik duran, kenarı öne çıkık tabak
                c='#8f8c83' if d>.9 else '#b3b0a6' if d>.72 else '#a19e95'
                if b<-3 and hs(a//2,b//2,5)>.72: c='#8a6248'
                v.put(a*R,.60+y,z,c); v.put(a*R,.60+y,z-R,'#77746c')
    for s in range(7): v.put(0,.30+s*.04,.10+s*.05,'#5f6467')
    kut(v,-.05,.54,.38,.05,.62,.46,'#3a3d40'); return v
def gunes():
    v=V(R)
    for p in(-1,1):
        for a in range(0,13):
            for b in range(0,20):
                y=.10+b*R*.62; z=.50-b*R*.80; x=p*.36+(a-6)*R
                c='#a9adb0' if a in(0,12) or b in(0,19) else('#1b2d42' if a%4 else '#2b4560'); v.put(x,y,z,c); v.put(x,y-R,z,'#6f7477')
    for i in range(-15,16):
        for a in range(-4,5):
            for b in range(-4,5):
                if a*a+b*b<=17: v.put(i*R,.92+a*R,-.42+b*R,('#a8a59b' if i%10 else '#8e8b82') if abs(i)<14 else '#85827a')
    for x in(-.6,.6):
        kut(v,x,-.5,-.45,x+.05,.75,-.4,'#7d8285'); kut(v,x,-.5,.4,x+.05,.1,.45,'#7d8285')
    for i in range(-15,15): 
        if hs(i//3,3,0)>.6: v.put(i*R,.72,-.25,'#7d5238')
    return v
def klima():
    v=V(R); kut(v,-.4,0,.1,.4,.5,.4,lambda i,j,k:'#8f8c82' if hs(i//2,j,k)>.93 else '#d3d0c4',.03)
    for a in range(-4,5):
        for b in range(-4,5):
            if a*a+b*b<=17: v.put(-.12+a*R,.25+b*R,.38,'#2a2d30' if (a*a+b*b)%5 and a*a+b*b>1 else '#6f7477')
    for x in(-.3,.25): kut(v,x,-.1,0,x+.05,0,.4,'#6f7477')
    for s in range(16): v.put(.42,.3-s*R,.04,'#c9c5b6')
    for s in range(7): v.put(.1,-.05-s*R,.01,'#7a5a3a')
    return v
def camasir(n):
    v=V(R); 
    for x in(-.85,.85): kut(v,x,0,0,x+.05,.05,.45,'#6f7477')
    for i in range(-17,18): v.put(i*R,.02-.05*(1-(i/17)**2),.42,'#d8d3c4')
    rn=[['#b5453a','#e2dccb','#3f6b8a','#d9a441'],['#e2dccb','#6a7f4a','#8a4a6a','#e2dccb']][n]; x=-.72
    for q,(w,h) in enumerate(((.30,.55),(.35,.38),(.25,.62),(.35,.45))):
        for i in range(int(w/R)):
            for j in range(int(h/R)):
                if q==0 and j>7 and 2<=i<=3: continue        # pantolon
                if q==2 and j>2 and i in(0,int(w/R)-1): continue   # gömlek
                v.put(x+i*R,-.05-j*R,.42+(.02 if (i//2)%2 else 0),L(rn[q])*(.9 if (i//2)%2 else 1))
        x+=w+.06
    return v
def sarmasik(n):
    v=V(.08); rng=np.random.RandomState(40+n); g=['#2f4a22','#3f6030','#56773a','#6f8d48','#243a1b']
    for kol in range(6):
        x=rng.uniform(-.5,.5); y=0; yon=rng.uniform(-.3,.3)
        while y<rng.uniform(1.3,2.3):
            w=.28*(1-y/2.6)+.08
            for s in range(5):
                v.put(x+rng.uniform(-w,w),y+rng.uniform(-.1,.1),rng.choice([.0,.0,.08]),g[rng.randint(5)])
            y+=.07; x+=yon*.08+rng.uniform(-.04,.04)
    return v
def afis(n):
    v=V(.02); w,h=26,34; T=[('KAYIP','#f0ead8','#a82a22'),('TAHLİYE','#e3c04a','#1d1d1f'),('ARANIYOR','#e6dfc6','#1d1d1f')][n]; a=H.yaz(T[0],9 if n==0 else 7 if n==1 else 6); H_,W_=a.shape
    for i in range(w):
        for j in range(h):
            if (n!=1 and i+j>w+h-9-int(hs(i,3,0)*3)) or (i<5 and j<4+int(hs(i,j,0)*2) and n): continue      # yırtık köşe
            c=T[1]; jj=h-1-j
            if 3<=jj<3+H_ and 0<=i-(w-W_)//2<W_ and a[jj-3,i-(w-W_)//2]: c=T[2]
            elif n!=1 and 13<=jj<=26 and 7<=i<=18: c='#8f8a7c' if (i-12.5)**2+(jj-18)**2<14 or jj>23 else '#c9c2ae'
            elif jj>=28 and jj%2==0 and 3<i<w-4: c='#8f8a7c'
            elif n==1 and 15<=jj<=26 and jj%3==0 and 3<i<w-4: c='#5a4a1c'
            v.put((i-w/2)*.02,j*.02,0,c)
    return v
def odun():
    v=V(R); rng=np.random.RandomState(3)
    for s in range(4):
        for q in range(7-s%2):
            cx=-.5+q*.155+(s%2)*.08; cy=.07+s*.135; t=rng.uniform(.85,1.1)
            for a in(-1,0,1):
                for b in(-1,0,1):
                    for k in range(2,11): 
                        if abs(a)+abs(b)<2 or hs(q,s,a,b)>.5: v.put(cx+a*R,cy+b*R,k*R-.05,(L('#c9a06a') if k==10 else L('#6a4a30'))*t)
    for x in(-.62,.56): kut(v,x,0,.1,x+.05,.75,.15,'#5a4632')
    return v
def cop():
    v=V(.06); 
    for cx,cz,r,c in((-.22,.28,.26,'#22252a'),(.16,.34,.22,'#2b3036'),(-.02,.16,.20,'#3a4a5a')):
        n=int(r/.06)+1
        for a in range(-n,n+1):
            for b in range(0,2*n):
                for d in range(-n,n+1):
                    x,y,z=a*.06,b*.06,d*.06
                    if math.sqrt(x*x+((y-r*.8)/.95)**2+z*z)<=r+(hs(a,b,d)-.5)*.05: v.put(cx+x,y,cz+z,L(c)*(1.5 if hs(a,b//2,d,3)>.86 else 1))
        v.put(cx,r*1.85,cz,L(c)*1.3)
    for x,z,c in((.42,.3,'#c9c2ae'),(-.5,.45,'#a8452f'),(.3,.58,'#d8d3c4')): v.put(x,.03,z,c)
    return v
def koli():
    v=V(R); b=lambda i,j,k:'#c9b48a' if i in(5,6) else '#a07d4c'
    kut(v,-.35,0,.08,.25,.4,.5,b); kut(v,-.25,.4,.12,.15,.7,.42,b); kut(v,.28,0,.2,.6,.3,.55,lambda i,j,k:None if (j>3 and 0<i<5 and 0<k<6) else '#8f6d40'); return v
def saksi():
    v=V(R); rng=np.random.RandomState(8)
    for cx,h,c,g in((-.25,.3,'#a0553a',1),(.2,.25,'#8a8f92',0)):
        n=4
        for j in range(int(h/R)):
            r=.13+.05*j/(h/R)
            for a in range(-n,n+1):
                for b in range(-n,n+1):
                    if math.hypot(a,b)*R<=r: v.put(cx+a*R,j*R,.25+b*R,c if j<int(h/R)-1 or math.hypot(a,b)*R>r-.05 else '#3a2c20')
        for s in range(46 if g else 20):
            a=rng.rand()*6.28; t=rng.rand(); v.put(cx+math.cos(a)*.17*t,h+.05+rng.rand()*.34,.25+math.sin(a)*.17*t,rng.choice(['#4d6d33','#5f8040','#39552a','#c0453a'] if g else ['#8a7a4a','#75643a']))
    return v
def bidon():
    v=V(R)
    for cx,c in((-.22,'#3a6a94'),(.14,'#c9c5b6')):
        kut(v,cx-.13,0,.12,cx+.12,.45,.38,c,.05); kut(v,cx-.05,.45,.2,cx+.05,.52,.3,c); kut(v,cx-.03,.5,.22,cx+.04,.57,.28,'#a8452f')
    return v
M={'dtBaca':baca(),'dtAnten':anten(),'dtCanak':canak(),'dtGunes':gunes(),'dtKlima':klima(),'dtCamasir0':camasir(0),'dtCamasir1':camasir(1),'dtSarmasik0':sarmasik(0),'dtSarmasik1':sarmasik(1),'dtAfis0':afis(0),'dtAfis1':afis(1),'dtAfis2':afis(2),'dtOdun':odun(),'dtCop':cop(),'dtKoli':koli(),'dtSaksi':saksi(),'dtBidon':bidon()}
m0=Voxel.mesh; Voxel.mesh=lambda s,ground=False:m0(s,False)
yaz_glb(M,sys.argv[1])
