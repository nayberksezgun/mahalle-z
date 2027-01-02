#!/usr/bin/env python3
"""Ormanın ağaçları: dalları seçilen çamlar, meşe, huş -> varliklar/agac.glb
python3 agac_model.py <cikti.glb>   sonra: agac_hafiflet.py <cikti> <son> 24 yeniAgac"""
import sys, math, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from voxel_modeller import Voxel, hs, hexc, yaz_glb, centre
R=.115
def C(*a): return [hexc(x)**1.9 for x in a]      # köşe rengi doğrusal uzayda
# dipten uca: iç karanlık, gövde, açık uç, güneş gören uç
CAM=C('#14261a','#21402a','#335a34','#55793f','#7c9a50'); LADIN=C('#122720','#1c3d30','#2c5540','#456f4b','#6b8f5c'); KIZIL=C('#1d2d1a','#304b28','#456431','#5f7b3b','#7b9148')
MESE=C('#1a2913','#2e431c','#435b25','#5d7632','#7c9040'); HUS=C('#26371a','#3f5826','#597432','#768f42','#98a552')
def ton(P,t):
    """basamaklı renk (yakın kareler birleşsin), doygunluğu kırık"""
    t=round(min(max(t,0),1)*7)/7*(len(P)-1); i=min(int(t),len(P)-2); c=P[i]+(P[i+1]-P[i])*(t-i); g=float(c@[.3,.59,.11]); return g+(c-g)*.74
def govde(v,h,r0,r1,kab,eg=(0,0),y0=0):
    for j in range(int(h/R)):
        t=j*R/h; r=r0+(r1-r0)*t; n=int(r/R)+1; cx=eg[0]*t*t; cz=eg[1]*t*t
        for i in range(-n,n+1):
            for k in range(-n,n+1):
                if math.hypot(i*R,k*R)<=r+.02: v.put(cx+i*R,y0+j*R,cz+k*R,hexc(kab[int(hs(i,j//2,k,3)*len(kab))])**1.9,.02)
def kh(h): c=hexc(h)**1.9; return '#%02x%02x%02x'%tuple(int(round(x*255)) for x in c)
def dal(v,c,a,L,en,egim,sark,P,t0,t1,sd,kal=1):
    """tek dal: gövdeden dışa, uca doğru daralıp sarkan iğne demeti; ucu açık, içi koyu"""
    ca,sa=math.cos(a),math.sin(a); n=int(L/(R*.5))
    for s in range(n+1):
        u=s/n; d=u*L; y=c[1]+egim*d-sark*d*d; w=en*(1-u)**.55*(.55+.45*math.sin(min(1,u*2.4)*math.pi/2))+.03
        m=int(w/(R*.5))
        for q in range(-m,m+1):
            b=q*R*.5; x=c[0]+ca*d-sa*b; z=c[2]+sa*d+ca*b; kn=abs(b)/max(w,.01)
            if hs(int(x/R*7),int(z/R*7),sd)<.10*kn: continue      # kenar tırtıklı
            t=t0+(t1-t0)*(u**1.25)+.10*(1-kn)-.05+(hs(int(x/R)//2,int(y/R),int(z/R)//2,sd)-.5)*.14
            v.put(x,y-kn*.05,z,ton(P,t),0)
            if u<.75 and kal: v.put(x,y-R,z,ton(P,t*.35),0)
def cam(h,r,kat,P,sd,taban=.45,dal_n=8,uc=1.0,bosluk=0.0,kab=('#4a3626','#5b4430','#3b2b1f')):
    v=Voxel(R); govde(v,h*.86,.16,.06,kab); rng=np.random.RandomState(sd)
    for q in range(kat):
        t=q/(kat-1); y=taban+(h-taban-.25)*t**.94; L=r*(1-t)**.82+.20; n=max(4,int(round(dal_n*(1-.45*t))))
        a0=rng.rand()*6.28+q*1.9
        for k in range(n):
            if rng.rand()<bosluk: continue
            dal(v,(0,y+rng.uniform(-.06,.06),0),a0+k*6.283/n+rng.uniform(-.16,.16),L*rng.uniform(.82,1.10),.17+L*.17,.10,.20+.10*(1-t),P,.10+.22*t,(.66+.30*t)*uc,sd+k)
    for j in range(4): v.put(0,h-.3+j*R,0,ton(P,.8+.05*j),0)
    return v
def kume(v,c,r,P,sd,t0=.0,yas=.72):
    """yaprak topağı: üstü açık altı koyu, kenarı dağınık"""
    n=int(r/R)+1
    for i in range(-n,n+1):
        for j in range(-n,n+1):
            for k in range(-n,n+1):
                x,y,z=i*R,j*R,k*R; d=math.sqrt(x*x+(y/yas)**2+z*z)/r
                g=hs(int((c[0]+x)/R)//2,int((c[1]+y)/R)//2,int((c[2]+z)/R)//2,sd)
                if d>1-.24*g or d<.55: continue
                t=.46+.44*(y/(r*yas))+.10*(z/r)+(hs(int((c[0]+x)/R),int((c[1]+y)/R),int((c[2]+z)/R)//2,sd+1)-.5)*.22+t0
                v.put(c[0]+x,c[1]+y,c[2]+z,ton(P,t),0)
def mese():
    v=Voxel(R); kab=('#54402c','#65503a','#43321f'); govde(v,1.3,.2,.13,kab,(.05,0)); K=[(0,2.35,0,.72),(.62,1.95,.12,.55),(-.60,2.0,.20,.58),(.12,1.85,.66,.56),(-.10,1.95,-.64,.56),(.46,2.42,-.42,.42),(-.42,2.55,-.28,.42),(-.5,1.62,-.45,.36),(.55,1.55,.55,.36)]
    for x,y,z,r in K: v.line((.05,1.15,0),(x*.8,y-.2,z*.8),kh(kab[0]),1)
    for n,(x,y,z,r) in enumerate(K): kume(v,(x,y,z),r,MESE,60+n,(y-2.1)*.16)
    return v
def hus():
    v=Voxel(R); 
    for j in range(23):
        cx=.10*math.sin(j*.13); 
        for i in(0,1):
            for k in(0,1): v.put(cx+i*R-.1,j*R,k*R-.1,hexc('#d9d4c4')**1.9 if hs(i,j//1,k,4)>.24 else hexc('#3a352e')**1.9,.02)
    K=[(0,2.95,0,.44),(.34,2.5,.14,.42),(-.34,2.42,-.10,.44),(.06,2.15,.38,.40),(.02,2.25,-.40,.38),(-.28,1.85,.30,.32),(.36,1.9,-.24,.32),(0,3.35,.02,.28)]
    for n,(x,y,z,r) in enumerate(K): kume(v,(x,y,z),r,HUS,80+n,(y-2.4)*.13,.95)
    return v
def kizil():
    """yaşlı kızılçam: uzun kızıl gövde, tepede ayrık şemsiye dallar, altta kuru çubuklar"""
    v=Voxel(R); kab=('#7a4a2e','#8b5836','#5e3823'); govde(v,2.9,.17,.09,kab,(.28,.10)); rng=np.random.RandomState(9)
    for q,(y,L) in enumerate(((1.75,1.0),(2.15,1.05),(2.55,.9),(2.92,.62))):
        t=y/2.9; cx,cz=.28*t*t,.10*t*t; n=(4,5,5,4)[q]
        for k in range(n):
            a=q*1.1+k*6.283/n+rng.uniform(-.25,.25); l=L*rng.uniform(.75,1.05); ex,ez=cx+math.cos(a)*l*.72,cz+math.sin(a)*l*.72
            v.line((cx,y-.1,cz),(ex,y+.08,ez),kh(kab[2]),1)
            for m in range(7): dal(v,(ex,y+.10,ez),m*6.283/7+a,.36+.1*rng.rand(),.13,.18,.55,KIZIL,.28,.95,90+q*9+k+m,0)
    for a,y in((.6,.8),(2.9,1.1),(4.6,1.35)): v.line((.02,y,0),(.02+math.cos(a)*.42,y+.10,math.sin(a)*.42),kh('#5a4636'),1)
    return v
def genc():
    return cam(1.9,.78,6,CAM,31,.22,7,1.05)
A=[cam(3.1,1.18,8,CAM,11,.42,9),cam(3.35,.92,10,LADIN,12,.35,8,.95),kizil(),mese(),hus(),genc()]
if __name__=='__main__':
    M={}
    for n,t in enumerate(A): 
        a=np.array(list(t.v)); print(n,len(t.v),(a.max(0)-a.min(0)+1)*R); M['agac_%d'%n]=t
    yaz_glb(M,sys.argv[1])
