#!/usr/bin/env python3
"""Esnaf işi hurda helikopterler (üçüncü seçki, 11-15).  python3 heli_esnaf.py <çıkış klasörü>
Gövde 10 cm, tabela ve boncuk gibi ince işler 4 cm voksel (yazi düğümü)."""
import sys, os, math, random, json, struct
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from voxel_modeller import Voxel, hs, hexc, yaz_glb
from heli_model import *
F=.04
FONT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','varliklar','font','Rubik.ttf')

def yaz(t,punto=12):
    f=ImageFont.truetype(FONT,punto)
    try: f.set_variation_by_axes([850])
    except Exception: pass
    w=int(f.getlength(t))+4; im=Image.new('L',(w,punto*2),0); ImageDraw.Draw(im).text((2,2),t,font=f,fill=255)
    a=np.array(im)>115; ys,xs=np.where(a); return a[ys.min():ys.max()+1,xs.min():xs.max()+1]

def tabela(v,t,x,y,z,yon=1,zemin='#e9dfc4',yazi='#a82a22',golge='#2b2b2b',kenar='#3a2a1c',punto=12,pay=3,pas=.08,eksen='z',satir=None):
    """Elle boyanmış levha; (x,y,z) orta nokta. yon: +1/-1 bakan yüz. eksen 'z' yan, 'x' ön/arka"""
    S=[(yaz(t,punto),yazi)]+([(yaz(satir[0],satir[1]),satir[2])] if satir else [])
    W=max(a.shape[1] for a,_ in S)+pay*2; H=sum(a.shape[0] for a,_ in S)+pay*2+(len(S)-1)*3
    g=np.zeros((H,W),int); yy=pay
    for n,(a,c) in enumerate(S):
        h,w=a.shape; x0=(W-w)//2
        for p in range(h):
            for q in range(w):
                if a[p,q]:
                    if golge and yy+p+1<H and q+x0+1<W and g[yy+p+1,q+x0+1]==0: g[yy+p+1,q+x0+1]=9
        for p in range(h):
            for q in range(w):
                if a[p,q]: g[yy+p,q+x0]=n+1
        yy+=h+3
    R_={9:golge or yazi}; 
    for n,(a,c) in enumerate(S): R_[n+1]=c
    for p in range(H):
        for q in range(W):
            c=hexc(R_.get(g[p,q],zemin))
            if g[p,q]==0 and (p in(0,H-1) or q in(0,W-1)): c=hexc(kenar)
            if hs(p//2,q//2,len(t),5)<pas: c=c*.5+hexc(PAS)*.5
            u=(q-W/2)*F*yon; yk=y+(H/2-p)*F
            for d in range(2):
                if eksen=='z': v.put(x+u,yk,z+d*F*yon,c,.05)
                else: v.put(x+d*F*yon,yk,z-u,c,.05)
    return W*F,H*F

def boncuk(v,x,y,z,r=.2,eksen='z',yon=1):
    n=int(r/F)
    for a in range(-n,n+1):
        for b in range(-n,n+1):
            d=math.hypot(a,b)/n
            if d<=1.02:
                c='#1f4fa8' if d>.66 else('#eef2f4' if d>.42 else('#58b4dc' if d>.2 else '#10131c'))
                if eksen=='z': v.put(x+a*F,y+b*F,z,c)
                else: v.put(x,y+b*F,z+a*F,c)
    for s in range(6): 
        if eksen=='z': v.put(x,y+r+s*F,z,'#c9b88a')
        else: v.put(x,y+r+s*F,z,'#c9b88a')

def sacak(v,x,y,z0,z1,renk=('#b23a2e','#d9a92f','#2f7d4a'),boy=4):
    """ön camın üstünden sarkan püsküller"""
    for q in range(int((z1-z0)/F)):
        c=renk[(q//4)%3]
        v.put(x,y,z0+q*F,'#d9a92f')
        if q%4<3:
            for s in range(1,boy+(1 if q%4==1 else 0)): v.put(x,y-s*F,z0+q*F,c)

def boru(v,a,b,r,col,hal=6,bilez='#8d9194'):
    """soba borusu: parlak saç, aralıklı bilezik"""
    n=int(max(abs(b[i]-a[i]) for i in range(3))/R*1.5)+1; q=int(round(r/R))
    for s in range(n+1):
        t=s/n; p=[a[i]+(b[i]-a[i])*t for i in range(3)]; i0=int(p[0]/R)
        for m in range(-q,q+1):
            for k in range(-q,q+1):
                if math.hypot(m,k)<=q+.25: v.put(p[0],p[1]+m*R,p[2]+k*R,hexc(bilez)*1.1 if i0%hal==0 else (hexc(col) if not callable(col) else col(i0,m,k)))

def kabin(v,x0,x1,W,ust,g,on=.55,alt=0.0,cam_y=.85):
    """araba kabini: dik arka, yatık ön cam"""
    n=int(round((ust-alt)/R))
    for j in range(n):
        y=alt+j*R; t=max(0,(y-cam_y)/(ust-cam_y)); xe=x1-on*t
        w=W-.12*t
        for i in range(int(round(x0/R)),int(round(xe/R))):
            for k in range(-int(round(w/R)),int(round(w/R))+1):
                c=g(i,j+int(round(alt/R)),k); v.v[(i,j+int(round(alt/R)),k)]=np.clip(c*(1+(hs(i,j,k)-.5)*.08),0,1)

# ------------------------------------------------------- 1 KAPORTACI: araba kapılarından gövde, soba borusu kuyruk
def kaportaci():
    v=Voxel(R); f=Voxel(F); W=.8
    g=yama(['#9c3b31','#c9c2ae','#4f7896','#9c3b31','#6d7a52'],61,9,8,20,.1)
    kabin(v,-1.5,1.6,W,1.8,g); v.box(1.5,0,-W,2.1,.75,W+.1,yama(['#c9c2ae','#4f7896'],3,8,8,8,.15)); v.box(1.6,.7,-W+.1,2.1,.8,W,'#b9b29e')
    ki=int(round(W/R))
    cam(v,lambda i,j,k:9<=j<=15 and abs(k)>=ki-2 and ((-11<=i<=-4) or (-1<=i<=7-(j-9)*.5)),4,seed=6)
    cam(v,lambda i,j,k:j>=9 and j<=16 and i>=15-(j-8)*.68 and abs(k)<=ki-2,4,lambda i,j,k:abs(k-j+9)<1,seed=7)
    for s in(1,-1):
        kk=lambda k:k*s>=ki-1
        boya(v,lambda i,j,k:kk(k) and i in(-2,-3) and j<17,'#2a2622'); boya(v,lambda i,j,k:kk(k) and i in(8,-12) and j<9,'#2a2622')
        v.box(-.35,.62,s*(W+.02),-.1,.7,s*(W+.14),'#c9cdd0'); v.box(.9,.62,s*(W+.02),1.1,.7,s*(W+.14),'#c9cdd0')
    boya(v,lambda i,j,k:j in(0,1) and (i+k)%5!=0,'#2f2b28')
    # kaynak dikişleri
    boya(v,lambda i,j,k:j==8 and i%2==0 and i<8,'#8f8878')
    # ön: bir yuvarlak bir kare far, ızgara, eğri tampon
    for a in range(-2,3):
        for b in range(-2,3):
            if a*a+b*b<=5: v.put(2.1,.45+a*R,.5+b*R,'#f2e7b6' if a*a+b*b<4 else '#8d9194')
    v.box(2.05,.3,-.65,2.2,.6,-.35,'#f2e7b6'); v.box(2.05,.3,-.2,2.15,.6,.25,'#1d1d1f'); 
    for q in range(3): v.box(2.1,.35+q*.1,-.2,2.2,.38+q*.1,.25,'#9a9ea1')
    v.box(2.1,.0,-.95,2.25,.15,.95,'#a9adb0'); 
    tabela(f,'MAŞALLAH',2.24,.1,0,1,'#1f4f8a','#f0ead8',None,'#12305a',10,2,.0,'x')
    for s in(1,-1): tabela(f,'KAPORTA BOYA',-.2,.35,s*(W+.06),s,'#1f4f8a','#f0ead8',None,'#12305a',10,2,.05)
    sacak(f,1.32,1.62,-.6,.62)
    boncuk(f,2.24,.72,0,.16,'x')
    # kuyruk: soba borusu
    boru(v,(-1.4,1.25,0),(-4.3,1.65,0),.2,lambda i,m,k:hexc('#a5aaad')*(1.12 if m>0 else .82 if m<0 else 1)); 
    v.line((-4.3,1.6,0),(-4.7,2.5,0),'#9c3b31',2); v.line((-4.2,1.6,0),(-4.6,2.5,0),'#c9c2ae',1); v.line((-4.4,1.7,-.5),(-4.4,1.7,.6),'#4f7896')
    tabela(f,'USTA RASİM',-3.1,1.44,.32,1,'#f0e4c2','#a82a22','#3a2a1c','#7a5533',12,3,.03)
    tabela(f,'USTA RASİM',-3.1,1.44,-.36,-1,'#f0e4c2','#a82a22','#3a2a1c','#7a5533',12,3,.03)
    # tavan: motor, egzoz, takım çantası, stepne
    v.box(-.9,1.8,-.4,.3,2.05,.4,yama(['#54575a','#6a5a48','#3d4043'],3,3,3,3,.3)); v.box(-.35,2.05,-.15,-.05,2.4,.15,BORU)
    v.line((-.8,1.95,.45),(-1.5,1.95,.6),'#b9bdc0',2)
    cember(v,-1.2,2.0,-.2,.28,gen=2); v.box(.35,1.8,.0,.75,2.05,.5,'#b23a2e'); v.box(.5,2.05,.2,.6,2.12,.35,'#1d1d1f')
    kizak(v,-1.2,1.5,-.55,.95,.0,'#8d6a3a',(-.8,1.1),True)
    return {'govde':v,'yazi':f,'rotor0':(pervane(2,3.1,3,('#8d9194','#a5aaad'),'#b23a2e',None,True,1),(-.2,2.35,0)),'kuyruk':(kuyrukp(4,.5,'#c9cdd0'),(-4.3,1.65,.3))}

# ------------------------------------------------------- 2 HURDACI: üç teker ön, kafes kasa, hoparlör
def hurdaci():
    v=Voxel(R); f=Voxel(F)
    g=yama(['#4b7d86','#4b7d86','#3f6a72','#8a4a26'],71,8,6,8,.13)
    loft(v,[(.7,.7,0,1.75),(1.5,.68,-.05,1.7),(2.0,.5,0,1.35),(2.35,.28,.1,.95)],g,n=4)
    cam(v,lambda i,j,k:j>=8 and j<=15 and i>=15 and abs(k)<=5,4,lambda i,j,k:abs(k+2)<1,seed=9,cerceve=lambda i,j,k:k==0)
    boya(v,lambda i,j,k:8<=i<=13 and 8<=j<=15 and abs(k)>=6,'#22303a'); v.box(.8,.75,.72,1.5,.8,.8,'#9a9ea1')
    for a in range(-2,3):
        for b in range(-2,3):
            if a*a+b*b<=5: v.put(2.35,.55+a*R,b*R,'#f2e7b6' if a*a+b*b<4 else '#8d9194')
    cember(v,1.9,-.3,0,.35,gen=2); boya(v,lambda i,j,k:False,'#000')
    # kasa: ahşap taban, demir kafes
    v.box(-2.0,.0,-.85,.7,.15,.9,lambda i,j,k:AHSAP if k%3 else '#55391f')
    for s in(-.85,.85):
        for x in(-2.0,-1.1,-.2,.6): v.line((x,.1,s),(x,1.35,s),PAS)
        for y in(.5,.9,1.35): v.line((-2.0,y,s),(.6,y,s),PAS if y!=.9 else '#4b7d86')
    for y in(.5,.9,1.35): v.line((-2.0,y,-.85),(-2.0,y,.85),PAS)
    # yük: çamaşır makinesi, radyatör, tencere, bisiklet tekeri, bakır kazan
    v.box(-.5,.15,.05,.25,1.0,.75,'#dcd9cf'); 
    for a in range(-3,4):
        for b in range(-3,4):
            if 4<=a*a+b*b<=9: v.put(-.1+a*R,.55+b*R,.76,'#6f7477')
            elif a*a+b*b<4: v.put(-.1+a*R,.55+b*R,.74,'#26323a')
    for q in range(6): v.box(-1.5+q*.16,.15,.45,-1.41+q*.16,1.05,.65,'#d5d0c0')
    for j in range(0,6):
        for a in range(-4,5):
            for b in range(-4,5):
                if 9<=a*a+b*b<=17: v.put(-1.3+a*R,.9+j*R*.9,-.3+b*R,'#b5693a')
    cember(v,-.4,1.35,-.5,.45,'#1c1c1e','#b9bdbf',tel_=True); v.line((-1.9,.2,.3),(-.2,1.75,.2),'#9a9ea1'); v.box(-.9,1.0,.2,-.5,1.3,.6,'#3f4a8a')
    # pervane kulesi kasanın üstünde, motor çıplak
    for s in(-1,1): v.line((-1.1,1.35,.8*s),(-.1,2.1,.15*s),DEMIR,1); v.line((.6,1.35,.8*s),(.05,2.1,.15*s),DEMIR,1)
    v.box(-.5,1.9,-.3,.4,2.25,.3,yama(['#54575a','#77736a'],5,3,3,3,.3)); v.box(-.15,2.25,-.15,.15,2.5,.15,BORU); v.line((-.4,2.1,.35),(-1.0,2.3,.5),PAS2,2)
    # hoparlörler
    for s in(-1,1):
        for d in range(16):
            r=.07+.28*(d/15)**1.7
            for m in range(56): a=math.tau*m/56; f.put(1.2+d*F,2.02+math.sin(a)*r,.4*s+math.cos(a)*r,'#ded9ca' if d<14 else '#9a9ea1',.03)
        f.box(1.0,1.95,.4*s-.08,1.25,2.1,.4*s+.08,'#5c5f62'); v.line((1.2,1.7,.38*s),(1.2,1.9,.38*s),DEMIR)
    # kuyruk: merdiven
    for s in(-.2,.2): v.line((-2.0,.95,s),(-4.5,1.55,s),AHSAP,1)
    for q in range(9): x=-2.2-q*.27; y=.95+(-2.0-x)*.24; v.line((x,y,-.2),(x,y,.2),'#8d6540')
    v.line((-2.0,1.35,0),(-4.4,1.65,0),'#3a3a3a'); v.box(-4.7,1.45,-.05,-4.2,2.35,.05,yama(['#dcd9cf','#4b7d86'],8,3,3,3,.2))
    [tabela(f,'HURDACI',-.7,.4,s*.97,s,'#e3bd3e','#1d1d1f','#8a5a1c','#1d1d1f',14,2,.07) for s in(1,-1)]
    tabela(f,'BAĞIR',-2.1,.35,0,-1,'#f0ead8','#a82a22',None,'#a82a22',11,2,.02,'x')
    boncuk(f,1.95,1.05,.5,.13,'x'); sacak(f,1.86,1.55,-.45,.45)
    for s in(-1,1): cember(v,-1.3,-.3,(.75 if s>0 else -.9),.35,gen=2)
    return {'govde':v,'yazi':f,'rotor0':(pervane(3,2.8,3,('#77736a','#54575a'),'#e3bd3e',1),(0,2.45,0)),'kuyruk':(kuyrukp(3,.55,'#b9bdc0'),(-4.4,1.5,.3))}

def tup(v,x,y,z,c,boy=.8,r=.25):
    n=int(round(r/R))
    for j in range(int(boy/R)):
        q=n if 0<j<int(boy/R)-1 else n-.6
        for a in range(-n,n+1):
            for b in range(-n,n+1):
                if math.hypot(a,b)<=q+.25: v.put(x+a*R,y+j*R,z+b*R,hexc(c)*(.72 if j==int(boy/R/2) else 1))
    v.box(x-.05,y+boy,z-.05,x+.1,y+boy+.12,z+.1,'#c2a24a'); 
    for a in(-1,1): v.put(x+a*.15,y+boy,z,hexc(c)*.7)

# ------------------------------------------------------- 3 TÜPÇÜ
def tupcu():
    v=Voxel(R); f=Voxel(F); W=.75
    g=yama(['#d06a25','#d06a25','#b95a1e','#d9d2be','#3f6fa0'],81,8,7,9,.1)
    loft(v,[(.2,.72,0,1.65),(1.0,.78,-.05,1.75),(1.7,.66,0,1.55),(2.3,.4,.1,1.05),(2.5,.2,.25,.8)],g,n=3.2)
    cam(v,lambda i,j,k:j>=8 and i>=13 and abs(k)>0,5,lambda i,j,k:abs(j-12+k*.4)<.7,seed=10); boya(v,lambda i,j,k:j>=8 and i>=13 and k==0,'#d9d2be')
    cam(v,lambda i,j,k:5<=i<=11 and 8<=j<=13 and abs(k)>=5,2,seed=11)
    for s in(-1,1): boya(v,lambda i,j,k:k*s>=5 and i in(4,12) and 1<=j<=14,'#3a2a1c'); v.box(.5,.55,s*.74,.75,.62,s*.84,'#c9cdd0')
    # açık kasa ve tüpler
    v.box(-2.0,0,-.85,.3,.12,.9,'#5c5f62'); 
    for s in(-.85,.85): v.line((-2.0,.95,s),(.2,.95,s),'#d9d2be'); v.line((-2.0,.5,s),(.2,.5,s),'#d9d2be'); [v.line((x,.1,s),(x,.95,s),'#d9d2be') for x in(-2.0,-1.3,-.6,.1)]
    rk=['#3f6fa0','#9a9ea1','#3f6fa0','#d06a25','#9a9ea1','#3f6fa0','#d06a25','#3f6fa0']
    for q in range(4):
        for m,z in enumerate((-.5,.5)):
            if (q,m)==(1,0): continue
            tup(v,-1.7+q*.56,.12,z,rk[q*2+m],.8+.1*((q+m)%2))
    tup(v,-1.15,.12,0,'#9a9ea1',.6,.2)
    # motor, direk; tüpten motora giden turuncu hortum
    for s in(-1,1): v.line((-.9,.95,.8*s),(-.2,2.0,.15*s),DEMIR); v.line((.2,1.6,.5*s),(.05,2.0,.15*s),DEMIR)
    v.box(-.55,1.75,-.3,.35,2.1,.3,yama(['#54575a','#6a5a48'],4,3,3,3,.3)); v.box(-.2,2.1,-.15,.1,2.45,.15,BORU)
    v.line((-1.15,.85,0),(-1.2,1.7,.1),'#d9782a',1); v.line((-1.2,1.7,.1),(-.5,1.9,.1),'#d9782a',1); v.line((-.5,1.95,-.35),(-1.1,2.05,-.5),'#b9bdc0',2)
    # kuyruk: su borusu + dirsekler
    v.line((-1.9,.95,0),(-3.2,1.2,0),'#9aa0a3',2); v.box(-3.35,1.1,-.1,-3.1,1.4,.25,'#c2a24a'); v.line((-3.2,1.2,0),(-4.5,1.55,0),'#9aa0a3',2)
    v.line((-2.0,.1,0),(-3.1,1.15,0),PAS); v.box(-4.75,1.5,-.05,-4.3,2.4,.05,g); v.line((-4.4,1.5,-.45),(-4.4,1.5,.5),'#d06a25')
    [tabela(f,'TÜPÇÜ',-.85,.38,q*.98,q,'#f4efe0','#c4451c','#3a2a1c','#c4451c',14,2,.05) for q in(1,-1)]
    tabela(f,'41',-4.52,2.0,.08,1,'#d9d2be','#3a2a1c',None,'#3a2a1c',12,2,.1)
    boncuk(f,1.3,.45,.78,.17); sacak(f,1.72,1.5,-.5,.52)
    # zil
    v.box(2.0,1.2,-.1,2.2,1.4,.15,'#d9b23a'); v.put(2.1,1.15,0,'#3a2a1c')
    kizak(v,-1.7,1.6,-.5,.85,.0,'#5c5f62',(-1.3,1.1),False)
    return {'govde':v,'yazi':f,'rotor0':(pervane(2,3.0,3,('#d9d2be','#b9b3a0'),'#c4451c',None,True,0),(-.05,2.4,0)),'kuyruk':(kuyrukp(2,.65,'#d9d2be','#c4451c'),(-4.45,1.55,.2))}

# ------------------------------------------------------- 4 PAZARCI: çizgili tente, kasalar, terazi
def pazarci():
    v=Voxel(R); f=Voxel(F)
    g=yama(['#5f8a4a','#5f8a4a','#50763e','#d5cfb8','#8a4a26'],91,7,6,8,.12)
    loft(v,[(-1.6,.5,.15,.9),(-.8,.72,0,.95),(1.0,.75,-.05,.9),(1.8,.6,0,.85),(2.3,.3,.15,.65)],g,n=3.4)
    v.erase(-.5,.35,-.5,1.3,1.0,.55); boya(v,lambda i,j,k:-5<=i<=12 and 1<=j<=3 and abs(k)<=5,lambda i,j,k:AHSAP if k%3 else '#55391f')
    # bank, direksiyon, yarım ön cam
    v.box(-.1,.35,-.45,.3,.65,.5,AHSAP); v.box(-.25,.35,-.45,-.1,1.15,.5,'#8d6540'); v.box(-.1,.65,-.4,.3,.72,.45,'#9c3b31')
    v.line((1.1,.6,-.2),(.85,1.0,-.2),KOYU); [v.put(.8+math.cos(a)*.05,1.05+math.sin(a)*.2,-.2+math.cos(a)*.2,KOYU) for a in np.arange(0,6.3,.4)]
    for j in range(5):
        for k in range(-6,7): v.put(1.5-j*.06,.9+j*R,k*R,hexc('#8fc0c8')*(.8+.07*j) if abs(k)<6 and j<4 else hexc('#d5cfb8'))
    # tente: dört direk, kırmızı beyaz çizgili bez, dalgalı etek
    for x in(-1.3,1.4):
        for s in(-.8,.8): v.line((x,.8,s),(x,1.85,s),'#b9bdc0')
    for i in range(-16,19):
        for k in range(-10,11):
            y=2.15-abs(k)*.03; c='#b5372c' if ((i+16)//3)%2 else '#ece4cf'
            if hs(i//2,k//2,1,8)<.02: continue
            v.put(i*R,y,k*R,c,.06)
        for s in(-1,1):
            for d in range(1,3+(1 if (i+16)%3==1 else 0)): v.put(i*R,1.85-d*R+.05,1.0*s,'#b5372c' if ((i+16)//3)%2 else '#ece4cf',.06)
    # motor tentenin üstünde
    v.box(-.5,2.15,-.35,.45,2.45,.35,yama(['#54575a','#77736a','#3d4043'],6,3,3,3,.3)); v.box(-.15,2.45,-.15,.15,2.75,.15,BORU); v.line((-.4,2.3,-.4),(-1.0,2.5,-.5),PAS2,2)
    # yan kasalar: domates, portakal, yeşillik, patlıcan
    def kasa(x,z,cs,seed):
        v.box(x,.05,z,x+.75,.35,z+.5,lambda i,j,k:'#a8794a' if j%2 else '#8a6038'); v.erase(x+.08,.2,z+.08,x+.67,.5,z+.42)
        for a in range(6):
            for b in range(4): v.put(x+.1+a*.1,.25+(.1 if hs(a,b,seed)>.45 else 0),z+.08+b*.1,cs[int(hs(a,b,seed,2)*len(cs))],.14); v.put(x+.1+a*.1,.2,z+.08+b*.1,cs[0],.14)
    for s in(-1,1):
        z=.75 if s>0 else -1.25
        v.box(-1.5,-.05,z,1.45,.05,z+.5,'#5c5f62')
        kasa(-1.45,z,['#c0392b','#b5302a','#d0503a'],3+s); kasa(-.65,z,['#d98a2b','#e09a3a'],5+s); kasa(.15,z,['#4f8a3a','#6aa348','#3f7030'],7+s)
        kasa(.8,z,['#4a2f5c','#5a3a70'],9+s)
    # terazi
    v.line((1.25,1.9,.8),(1.25,1.55,.8),'#3a3a3a'); v.box(1.1,1.35,.7,1.4,1.55,.9,'#c9cdd0'); v.box(1.05,1.1,.65,1.45,1.15,.95,'#b9bdc0')
    # kuyruk: çardak direkleri, ip
    for p in((.9,.25),(.9,-.25),(.3,0)): v.line((-1.5,p[0],p[1]),(-4.4,1.5,p[1]*.3),'#8d6540' if p[1] else '#b9bdc0')
    for x in(-2.2,-2.9,-3.6): v.line((x,.3+(-1.5-x)*.41,0),(x,.95+(-1.5-x)*.2,.15),'#c9b88a')
    v.box(-4.7,1.35,-.05,-4.25,2.2,.05,'#d5cfb8')
    tabela(f,'PAZARCI',-.05,.72,.82,1,'#f4efe0','#2f6b35','#1d1d1f','#2f6b35',13,3,.05); tabela(f,'PAZARCI',-.05,.72,-.84,-1,'#f4efe0','#2f6b35','#1d1d1f','#2f6b35',13,3,.05)
    tabela(f,'3 KİLO',-2.9,1.05,.28,1,'#f0c93a','#1d1d1f',None,'#1d1d1f',12,3,.04,satir=('10 LİRA',12,'#a82a22'))
    boncuk(f,1.9,.5,.58,.15)
    for s in(-1,1): cember(v,-1.0,-.35,(.55 if s>0 else -.7),.35,gen=2)
    cember(v,1.6,-.35,0,.35,gen=2)
    return {'govde':v,'yazi':f,'rotor0':(pervane(4,2.7,3,('#8d6540','#7a5533'),'#b5372c',2),(0,2.7,0)),'kuyruk':(kuyrukp(4,.5,'#d5cfb8','#b5372c'),(-4.45,1.55,.2))}

# ------------------------------------------------------- 5 ÇAYCI: semaver motor, bakır tepsi
def cayci():
    v=Voxel(R); f=Voxel(F)
    g=yama(['#2f7f86','#2f7f86','#276a70','#d5cfb8','#8a4a26'],101,8,6,8,.1)
    loft(v,[(-1.7,.45,.25,1.3),(-.9,.75,0,1.6),(.6,.82,-.05,1.75),(1.4,.72,0,1.6),(2.0,.48,.05,1.15),(2.35,.22,.25,.75)],g,n=3)
    cam(v,lambda i,j,k:j>=8 and i>=12 and abs(k)>=0,5,lambda i,j,k:abs(j-11-k*.3)<.7,seed=13,cerceve=lambda i,j,k:k==0 or j==8)
    # ocak tezgâhı: yan kapı açık, içeride raf ve bardaklar
    boya(v,lambda i,j,k:-7<=i<=6 and 7<=j<=13 and abs(k)>=4,'#1a1f22')
    for s in(-1,1):
        v.box(-.8,.6,s*.72,.75,.7,s*1.05,AHSAP)
        for q in range(5): v.box(-.65+q*.28,.7,s*.86,-.55+q*.28,.85,s*.95,'#b5522a' if q!=3 else '#dfe6e6')
    boya(v,lambda i,j,k:i in(-8,7) and j<15 and abs(k)>=4,'#3a2a1c')
    # semaver: pirinç gövde, baca, musluk; pervane milinin arkasında
    for j in range(0,10):
        r=[3,2,3,4,4,4,4,3,3,2][j]
        for a in range(-4,5):
            for b in range(-4,5):
                if a*a+b*b<=r*r+1: v.put(-.95+a*R,1.55+j*R,b*R,hexc('#c9963a')*(1.15 if j in(3,7) else .85 if j==1 else 1))
    v.box(-1.05,2.5,-.1,-.85,2.75,.15,'#54575a'); v.box(-1.15,2.7,-.2,-.75,2.8,.25,'#3a3a3a')
    for s in(-1,1): v.box(-1.0,2.0,s*.45,-.9,2.1,s*.65,'#e0b04a'); v.put(-.95,1.9,s*.6,'#e0b04a')
    v.box(-.25,1.7,-.35,.55,2.0,.35,yama(['#54575a','#6a5a48'],3,3,3,3,.3)); v.box(0,2.0,-.15,.3,3.0,.15,BORU); v.line((-.2,2.0,.3),(.1,2.8,.1),DEMIR); v.line((.5,2.0,-.3),(.2,2.8,0),DEMIR); v.line((-.6,1.9,0),(-.2,1.9,0),'#c9963a',2)
    # askılı çay tepsisi
    for a in range(-4,5):
        for b in range(-4,5):
            if a*a+b*b<=17: v.put(1.9+a*R*.9,-.25,.0+b*R*.9,'#c9cdd0' if a*a+b*b>11 else '#b9bdc0')
    for a in(0,2.1,4.2): v.line((1.9+math.cos(a)*.35,-.2,math.sin(a)*.35),(1.9,.15,0),'#c2a24a')
    for p in((1.75,.1),(2.05,.15),(1.9,-.2)): v.box(p[0],-.15,p[1],p[0]+.08,.0,p[1]+.08,'#b5522a')
    # kuyruk: soba borusu dirsekli, ucunda teneke tepsi dümen
    boru(v,(-1.6,.9,0),(-3.0,1.15,0),.2,lambda i,m,k:hexc('#4c4f52')*(1.15 if m>0 else .85 if m<0 else 1),5,'#77736a'); boru(v,(-3.0,1.25,0),(-4.4,1.6,0),.1,'#5c5f62',5,'#8d9194')
    for a in range(-5,6):
        for b in range(-5,6):
            d=math.hypot(a,b)
            if d<=5.2: v.put(-4.65+a*R,2.05+b*R,0,'#9c3b31' if d>3.8 else('#d5cfb8' if d>2.6 else '#9c3b31'))
    tabela(f,'ÇAY OCAĞI',-.05,.3,.9,1,'#9c2f26','#f4e6c2','#3a1512','#d9b23a',13,3,.05); tabela(f,'ÇAY OCAĞI',-.05,.3,-.92,-1,'#9c2f26','#f4e6c2','#3a1512','#d9b23a',13,3,.05)
    tabela(f,'DEMLİ',-2.7,1.12,.3,1,'#f4efe0','#1d1d1f',None,'#9c2f26',12,3,.03); tabela(f,'DEMLİ',-2.7,1.12,-.33,-1,'#f4efe0','#1d1d1f',None,'#9c2f26',12,3,.03)
    boncuk(f,1.35,.45,.76,.17); sacak(f,1.5,1.45,-.5,.52)
    kizak(v,-1.2,1.5,-.5,.9,.0,'#8d6a3a',(-.8,1.0),False)
    return {'govde':v,'yazi':f,'rotor0':(pervane(3,2.8,3,('#b9b3a0','#8d9194'),'#9c2f26',0,True,2),(.1,2.95,0)),'kuyruk':(kuyrukp(2,.6,'#c9963a'),(-4.55,1.6,.2))}

ADLAR=[('Kaportacı',kaportaci),('Hurdacı',hurdaci),('Tüpçü',tupcu),('Pazarcı',pazarci),('Çay Ocağı',cayci)]
if __name__=='__main__':
    cik=sys.argv[1]; os.makedirs(cik,exist_ok=True); eski=Voxel.mesh
    for n,(ad,fn) in enumerate(ADLAR):
        m=fn(); M={}; yer={}
        for k,q in m.items():
            vx,p=q if isinstance(q,tuple) else (q,(0,0,0)); M[k]=vx; yer[k]=p
            for u,c in vx.v.items():
                g=float(np.mean(c)); vx.v[u]=np.clip((g+(c-g)*.88)*.94,0,1)
        Voxel.mesh=lambda self,ground=False: eski(self,False)
        yol=f'{cik}/heli_{n+11}.glb'; yaz_glb(M,yol); Voxel.mesh=eski
        b=open(yol,'rb').read(); L=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+L]); kal=b[20+L:]
        for d in j['nodes']: d['translation']=list(map(float,yer[d['name']]))
        s=json.dumps(j).encode(); s+=b' '*(-len(s)%4)
        open(yol,'wb').write(b'glTF'+struct.pack('<II',2,20+len(s)+len(kal))+struct.pack('<I',len(s))+b'JSON'+s+kal)
