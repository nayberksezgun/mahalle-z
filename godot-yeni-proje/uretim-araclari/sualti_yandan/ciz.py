import sys; sys.path.insert(0,'/tmp')
import numpy as np, cv2
from PIL import Image
from spr import yukle
S=yukle(); P=20; GOK=14.; WM,DM=96,66; W,H=WM*P,int((DM+GOK)*P); rng=np.random.default_rng(7)
Yp=lambda d:(d+GOK)*P
lerp=lambda a,b,t:a+(b-a)*t
hx=lambda s:np.array([int(s[i:i+2],16) for i in(1,3,5)])/255.
def gur(b,s,h=H,w=W):
    r=np.random.default_rng(s).random((h//b+2,w//b+2)); return np.repeat(np.repeat(r,b,0),b,1)[:h,:w]
# --- arazi (0.25 m basamak)
C=5; ch,cw=H//C,W//C; acik=np.zeros((ch,cw),np.uint8)
def poli(pts,v=1): cv2.fillPoly(acik,[np.array([[x*4,(y+GOK)*4] for x,y in pts],np.int32)],v)
F=[(0,8),(3,9.5),(5,12.3),(16,12.8),(18,14.4),(26,15.2),(34,15.8),(36.3,17.0),(37.4,20.4),(37.6,26.8),(42,27.4),(46,28.2),(57,28.8),(69.5,28.6),(75,29),(76.5,22),(79,18.5),(81,12),(84,8.5),(86,3),(88.5,0.6),(90,-1.2),(96,-1.8)]
poli([(0,-GOK),(96,-GOK)]+F[::-1])
poli([(70.2,27),(74.6,27),(75.4,36),(79,38.2),(80.5,42),(79,46.2),(64,46.6),(50,45.6),(36,46.4),(27.5,46.2),(27,52),(31,54),(44,54.6),(58,53),(70,54.6),(80,52),(88,53),(89,56),(88.8,62),(74,62.4),(60,61.2),(46,62.2),(30,61),(21,60.4),(18.6,56),(20.5,48),(18,44),(19.5,39),(26,36.4),(38,37.6),(48,35.4),(60,37),(69,35.4)])
poli([(29.6,24),(32,22.6),(37.6,22.9),(39,23),(39,27),(37,27.2),(31,27)])                       # gizli oyuk
nz=np.repeat(np.repeat(rng.random((ch//3+1,cw//3+1)),3,0),3,1)[:ch,:cw]*.6+np.repeat(np.repeat(rng.random((ch//6+1,cw//6+1)),6,0),6,1)[:ch,:cw]*.6
sd=cv2.distanceTransform(acik,cv2.DIST_L2,5)-cv2.distanceTransform(1-acik,cv2.DIST_L2,5); A=(sd>(nz-.6)*5).astype(np.uint8)
A[:int(GOK*4),:int(88*4)]=1
A=cv2.medianBlur(A,3); acikP=np.repeat(np.repeat(A,C,0),C,1)[:H,:W].astype(bool)
def yer(x,d):                                    # d derinliğinden aşağı ilk zemin
    i=int(np.clip(x*4,0,cw-1)); j=int((d+GOK)*4)
    while j<ch-1 and A[j,i]: j+=1
    return j/4-GOK
YY,XX=np.mgrid[0:H,0:W]; dep=YY/P-GOK; X=XX/P
# --- arka plan: gece göğü ve deniz
g1,g2,g3=gur(2,1),gur(6,2),gur(16,3)
t=np.clip(dep/34,0,1)[...,None]; im=lerp(hx('#2c8f97'),hx('#0b3546'),np.floor(t**.75*26)/26)
kat=lambda per,s:np.interp(np.arange(W)//10*10,np.arange(W//per+2)*per,np.random.default_rng(s).random(W//per+2))
for k,(per,s,ust,gen,ren) in enumerate(((170,11,15,13,'#1c6472'),(110,12,20,12,'#154f5e'),(80,13,25,9,'#0f3f4e'))):
    hz=ust+kat(per,s)*gen-np.clip((np.arange(W)/P-62)/30,0,1)*22+np.clip((14-np.arange(W)/P)/14,0,1)*-8; hz=np.round(hz*2)/2
    m=(dep>hz[None,:]+(gur(10,s+30)-.5)*1.0)&(dep>1); im[m]=im[m]*.25+hx(ren)*.75*(.93+.14*g2[m][:,None])
isin=np.zeros((H,W))                                  # ışık huzmeleri
for x0,w,g in((8,1.6,.5),(14,3,.8),(22.5,1.4,.55),(31,3.4,.85),(41,2,.6),(49,3.6,.8),(60,2.2,.55),(69,2.6,.5)):
    u=(X-x0-dep*.30)/(w*(1+dep*.02)); isin+=g*np.clip(1.15-np.abs(u),0,.6)*np.clip(1-dep/36,0,1)*(dep>0)
isin=np.floor(isin*14)/14; im+=isin[...,None]*np.array([.20,.36,.33])
gk=dep<0; tt=np.clip((dep+GOK)/GOK,0,1)[...,None]; gok=lerp(hx('#0e1526'),hx('#3a4a5e'),np.floor(tt*16)/16); im[gk]=gok[gk]
yil=(g1>.9975)&(dep<-3.5)&(XX%2==0); im[yil]=hx('#c8d4e0')
ay=np.hypot(X-20,dep+8.6); im[(ay<1.5)]=hx('#e6e8d8'); im[(ay<1.5)&(np.hypot(X-20.5,dep+8.9)<.42)]=hx('#c8ccbc'); im[(ay>=1.5)]+=(np.clip(1-ay/9,0,1)**2*.14)[ay>=1.5][:,None]
for x0,y0,n in((38,-9,9),(58,-7.6,11),(6,-6,6)):
    for _ in range(n): a,b=x0+rng.uniform(-4,4),y0+rng.uniform(-.5,.5); w=rng.uniform(1,3); q=(np.abs(X-a)<w)&(np.abs(dep-b)<.18); im[q]=im[q]*.6+hx('#4a5a6e')*.4
isinA=np.zeros((H,W,3))
E=np.zeros((H,W))                                    # kendi ışığı
C_=im.copy(); nes=np.zeros((H,W),bool)              # C_: renk (ışıksız), nes: ışık uygulanacak
# --- mağara arka duvarı (aşağı bölge)
ic=acikP&(dep+gur(5,51)*3.2>32)|acikP&(dep>21)&(X+gur(5,52)*1.6<38)&(X>28); 
dv=(.60+.25*gur(10,21)+.18*gur(20,22)+.12*g1); bk=lerp(hx('#33525a'),hx('#2a4149'),(gur(30,23)>.5)[...,None]*1.)*dv[...,None]
kn=cv2.distanceTransform(acikP.astype(np.uint8),cv2.DIST_L2,5); bk*=np.clip(.55+kn/90,0,1)[...,None]
bk[(gur(4,25)>.985)]*=1.5
yum=np.clip((dep-29)/4,0,1)*1.; m=ic; C_[m]=bk[m]; nes|=m
gec=acikP&~ic&(dep>27)&(X>69); gt=np.clip((dep-27)/5,0,1)[...,None]*.6; C_[gec]=(C_*(1-gt)+bk*.42*gt)[gec]
# --- kaya
kaya=~acikP; ku=cv2.distanceTransform(kaya.astype(np.uint8),cv2.DIST_L2,5)
ren=lerp(hx('#5a6a68'),hx('#46565a'),(gur(12,31)*.6+gur(26,32)*.6>.6)[...,None]*1.); strat=((dep*1.6+gur(20,33)*.8).astype(int)%4==0)
ren=ren*(.80+.22*np.floor(g1*3)/2*.6+.14*g2)[...,None]; ren[strat]*=.86; ren[gur(4,34)>.982]*=1.35
dr=np.clip(1.08-ku/64,.17,1)[...,None]; ren=ren*np.floor(dr*12)/12
C_[kaya]=ren[kaya]; nes|=kaya
ustu=np.zeros((H,W),int); a=np.zeros(W,int)
for j in range(H): a=np.where(kaya[j],a+1,0); ustu[j]=a             # yüzeyden kaç piksel içeride
altu=np.zeros((H,W),int); a=np.zeros(W,int)
for j in range(H-1,-1,-1): a=np.where(kaya[j],a+1,0); altu[j]=a
kl=7+(gur(8,35)*7).astype(int); kum=(ustu>0)&(ustu<=kl)&(dep>1); C_[kum]=(lerp(hx('#b0a27a'),hx('#96906e'),(g2>.5)[...,None]*1.)*(.84+.2*np.floor(g1*3)[...,None]/2))[kum]; C_[(ustu>0)&(ustu<=2)&(dep>1)]*=1.16
yos=(ustu>0)&(ustu<=3+(gur(4,36)*7).astype(int))&(gur(30,37)+gur(8,38)*.5>.72)&(dep>1)&(dep<52); C_[yos]=(lerp(hx('#3f7a48'),hx('#62a052'),g1[...,None]))[yos]
sark=(altu>0)&(altu<=2+(gur(4,39)*6).astype(int))&(gur(12,40)>.4); C_[sark]*=.62
ad=kaya&(dep<=1.); C_[ad]=(lerp(hx('#3c4a34'),hx('#55603e'),g1[...,None])*(1-.2*g2[...,None]))[ad]; q=ad&(ustu<=5); C_[q]=(lerp(hx('#51703c'),hx('#6f8f4a'),g1[...,None]))[q]
# --- çizim
def bas(ad,x,d,s=1.,ay=False,don=0.,arka=1.,y0=0.,seffaf=1.):
    q=S[ad]; c,m,e=q['c'],q['m'],q['e']; ox,oy=q['ox'],q['oy']
    if s!=1: k=int(s) if s>=1 else s; c,m,e=[np.repeat(np.repeat(v,k,0),k,1) for v in(c,m,e)]; ox*=k; oy*=k
    if ay: c,m,e=c[:,::-1],m[:,::-1],e[:,::-1]; ox=m.shape[1]-ox
    if don:
        h,w=m.shape; R=cv2.getRotationMatrix2D((float(ox),float(oy)),don,1); n=int(np.hypot(h,w))+4; R[0,2]+=n-ox; R[1,2]+=n-oy
        c,m,e=[cv2.warpAffine(v.astype(np.float32),R,(2*n,2*n),flags=cv2.INTER_NEAREST) for v in(c,m,e)]; m=m>.5; ox=oy=n
    px,py=int(round(x*P))-ox,int(round(Yp(d-y0)))-oy; h,w=m.shape; a0,b0,a1,b1=max(0,py),max(0,px),min(H,py+h),min(W,px+w)
    if a1<=a0 or b1<=b0: return
    M=m[a0-py:a1-py,b0-px:b1-px]; cc=c[a0-py:a1-py,b0-px:b1-px]*arka; al=C_[a0:a1,b0:b1]; al[M]=al[M]*(1-seffaf)+cc[M]*seffaf; nes[a0:a1,b0:b1]|=M; E[a0:a1,b0:b1][M]=e[a0-py:a1-py,b0-px:b1-px][M]
def zem(ad,x,d,**k): bas(ad,x,yer(x,d),**k)
LAMBA=[]; L=lambda x,d,r,c,g=1.:LAMBA.append((x,d,r,np.array(c)*g))
SARI,YES,KIR,MAV=(1.5,1.02,.5),(.5,1.2,.86),(1.6,.36,.2),(.4,.8,1.)
q_=S['tkAda_0_0']; hh,ww=q_['m'].shape; yy,xx=np.mgrid[0:hh,0:ww]; tep=hh-(xx/P*1.9+gur(10,61,hh,ww)*1.4+.4)*P*.9; q_['m']=q_['m']&(yy>tep//5*5)|q_['m']&(xx>92)&(yy<140); q_['m']&=(yy<hh-46); bas('tkAda_0_0',96-ww/P+q_['ox']/P,2.2); adk=kaya&(dep<4)&(ustu<=5+(gur(6,63)*16).astype(int))&(X>85); C_[adk]=np.where((ustu<=5)[...,None],lerp(hx('#51703c'),hx('#6f8f4a'),g1[...,None]),lerp(hx('#3c4a34'),hx('#55603e'),g1[...,None]))[adk]; E[adk]=0
# yüzey dalgası ve batan teknenin izi
# 0 tekne
bas('tkTekne_2_0',9.8,yer(9.8,8)-.1,don=-9); zem('suCapa_2_0',17.6,10)
for u in range(20): x=11+rng.uniform(-1.4,1.4); d=rng.uniform(0.6,9); s=int(rng.integers(1,4)); cv2.rectangle(C_,(int(x*P),int(Yp(d))),(int(x*P)+s,int(Yp(d))+s),(.75,.95,.95),-1)
for x,d in((14.4,8),(15.3,8)): zem('tkSandik_0_0',x,d)
# 1 çan: zinciri yüzeye kadar
xc=27.6; dc=yer(xc,8); q=S['suCan_0_0']; zc=q['c'][8:24]; zm=q['m'][8:24]; y=int(Yp(dc-6.0)); 
while y>Yp(-1.6): 
    x0=int(xc*P)-q['ox']; sl=C_[y-16:y,x0:x0+zm.shape[1]]; sl[zm]=zc[zm]; nes[y-16:y,x0:x0+zm.shape[1]]|=zm; y-=16
cv2.rectangle(C_,(int((xc-1.7)*P),int(Yp(-.5))),(int((xc+1.7)*P),int(Yp(.45))),tuple(hx('#8a5a34')),-1); cv2.rectangle(C_,(int((xc-1.7)*P),int(Yp(-.5))),(int((xc+1.7)*P),int(Yp(-.3))),tuple(hx('#b07a48')),-1); cv2.rectangle(C_,(int((xc-.3)*P),int(Yp(-1.9))),(int((xc+.3)*P),int(Yp(-.5))),tuple(hx('#d8a030')),-1); cv2.rectangle(C_,(int((xc-1.9)*P),int(Yp(.1))),(int((xc-1.3)*P),int(Yp(.7))),tuple(hx('#4a5560')),-1); cv2.rectangle(C_,(int((xc+1.3)*P),int(Yp(.1))),(int((xc+1.9)*P),int(Yp(.7))),tuple(hx('#4a5560')),-1)
bas('suCan_0_0',xc,dc); L(xc,dc-1.4,8.5,SARI,1.15); L(xc,-1.4,2.5,SARI,.7)
# 3 şilep
bas('suBurun_2_0',52.4,yer(52,24),don=5,y0=-.1,ay=True); bas('suKic_2_0',64.2,yer(64,24),don=-4,y0=-.1,ay=False)
L(58.3,27.6,5.5,SARI,1.1); zem('dgFener_0_0',58.7,26); 
# 4 kafes mağarası
for i,(x,ac) in enumerate(((68.5,0),(62.5,1),(54,0),(47.5,1),(40.5,0),(33.5,0))): d=yer(x,41); ac or bas('zombi_2_%d'%(i%8),x-.2,d-.1,ay=i%4>1,arka=1.6); bas('suKafesA_0_0' if ac else 'suKafes_0_0',x,d); L(x,d-2.4,4.6,KIR if ac else YES,.8)
for x in(72.4,58.4,44,30): d=yer(x,41); bas('suLamba_0_0',x,d); L(x,d-2.3,8.5,YES,1.05)
for x in(65.6,51,37.2): zem('suVaril_0_0',x,41)
# 5 kapak ve son tünel
for x in(38,50.5,64,75.5): d=yer(x,57); bas('suLamba_0_0',x,d); L(x,d-2.3,8.,YES,.95)
d=yer(84.6,57); bas('suKapak_0_0',84.6,d); L(81.4,d-2.8,6.5,KIR,1.0); L(87.8,d-2.8,6.5,KIR,1.0); L(84.6,d-1.6,5,(1.1,1.2,1.),.6); zem('suVaril_0_0',72.6,57)
zem('suAg_0_0',45.2,24,s=1) if 0 else bas('suAg_0_0',45.6,yer(45.6,24)-2.2) if 0 else None; tv=lambda x,d:(lambda j:j/4-GOK)(next(j for j in range(int((d+GOK)*4),0,-1) if not A[j,int(x*4)])+1); bas('suAg_0_0',57,tv(57,57)+2.3); bas('suAg_0_0',38.6,tv(38.6,42)+2.0)
# amforalar, gizli oyuk
for ad,x,d in(('suAmfora0_0_0',42.6,24),('suAmfora1_0_0',35.6,24.5),('suAmfora1_2_0',33.4,24.5),('suVaril_0_0',48,58),('suVaril_0_0',69.6,58)): zem(ad,x,d)
zem('tkSandik_0_0',32.2,24.5); L(33.5,25,4.6,MAV,.9)
# hava bacaları
BAC=[(22.4,10),(44.8,24),(70.0,24.5),(60.2,41),(26.4,41) ,(24.5,57),(57,57),(70.8,57)]; KAB=[]
for x,d in BAC:
    y=yer(x,d); bas('suBaca_0_0',x,y); L(x,y-.8,3.6,MAV,.9)
    for u in range(16): KAB.append((x+rng.uniform(-.12,.12)*(1+u*.25),y-.6-u*.42-rng.random()*.3,int(rng.integers(1,5))))
# kablo
def kablo(N):
    p=[]
    for a,b in zip(N[:-1],N[1:]):
        n=max(2,int(max(abs(b[0]-a[0]),abs(b[1]-a[1]))*P))
        for q in np.linspace(0,1,n,endpoint=False):
            x=lerp(a[0],b[0],q); y=lerp(a[1],b[1],q)
            if a[2]and b[2]: y=yer(x,y-3)-.16
            p.append((x,y))
    p=np.array(p); k=np.ones(41)/41; pp=np.pad(p,((20,20),(0,0)),'edge'); p=np.stack([np.convolve(pp[:,i],k,'valid') for i in(0,1)],1); ln=0.; son=p[0]
    for i,(x,y) in enumerate(p):
        ln+=np.hypot(*(np.array([x,y])-son)); son=np.array([x,y]); px,py=int(x*P),int(Yp(y)); kl=ln%1.5<.22
        for a in range(-3,4):
            for b in(-3,-2,-1,0,1,2,3):
                if a*a+b*b>10: continue
                r=(hx('#c87a34') if b<1 else hx('#8a4e24')) if kl else (hx('#4a5a64') if b==-2 else hx('#28323a') if b<2 else hx('#161c22'))
                if 0<=py+b<H and 0<=px+a<W: C_[py+b,px+a]=r; nes[py+b,px+a]=True; E[py+b,px+a]=0
kablo([(2,8,1),(35.6,15,1),(36.9,16.6,0),(38.0,19.5,0),(38.3,23.5,0),(39.6,26.6,0),(40.6,27,1),(69.4,28,1),(71.6,29.6,0),(73,37,0),(73.6,43,0),(72.4,45.6,1),(28.6,45.6,1),(26,46.6,0),(24.2,49,0),(23.4,53,0),(24,58.6,0),(26,60,1),(82,61,1)])
# bitki
dolu=[9.6,27.6]
for i in range(560):
    x=rng.uniform(.5,86); d0=rng.choice([3,41,57],p=[.46,.24,.30]); y=yer(x,d0) if d0>3 else yer(x,1.5); q=rng.random()
    if y<1.5 or not A[int((y+GOK-1)*4),int(x*4)]: continue
    if d0==3 and y<19:
        if abs(x-27.6)<2 or abs(x-9.6)<4 or np.sin(x*1.3)+np.sin(x*.47)<-.35 or q>.93: continue
        bas('suCayir%d_%d_0'%((0,0),(0,2),(1,0),(1,2),(2,0))[rng.integers(5)] if 1 else '',x,y+.05,s=1 if q<.72 else 2,arka=rng.uniform(.75,1.05),ay=q>.5)
    elif q<.13 and not(47<x<69 and d0==3): bas(['suYelpaze0_0_0','suYelpaze1_0_0','suSunger0_0_0','suSunger1_0_0','saYosun0_0_0','saYosun1_0_0','suMidye_0_0','saKaya0_0_0','saKaya1_0_0'][rng.integers(9)],x,y+.05,ay=q>.08,s=1)
for x,s in((46.6,2),(43.4,1),(74,2),(3,2),(16.6,2)): bas('suYelpaze0_0_0' if x!=43.4 else 'suYelpaze1_0_0',x,yer(x,8 if x<30 else 20),s=s)
for x in(31,41,53,61.5,67,73): bas(['suYelpaze0_0_0','suYelpaze1_0_0','suSunger0_0_0'][int(x)%3],x,yer(x,57),s=2)
for j in range(60):                                       # mağara tavanından sarkan yosun
    x=rng.uniform(20,90); i=int(x*4); jj=int(((40 if rng.random()<.5 else 57)+GOK)*4)
    if not A[jj,i] or 70<x<75: continue
    while A[jj,i]: jj-=1
    n=int(rng.integers(6,34)) if jj>(33+GOK)*4 else 0; px=int(x*P)
    for u in range(n):
        o=int(round(np.sin(u*.25+x)*1.2)); C_[(jj+1)*C+u,px+o:px+o+3]=lerp(hx('#2f5a40'),hx('#5a8a4a'),u/n*(.6+.4*(u%3==0))); 
# canlılar
for x,y,k,n,s in((20,6,0,22,2),(42,11,0,30,2),(35,8,1,12,2),(56,18,1,16,2),(66,13,0,24,2),(50,24,0,10,1),(24.5,42,1,8,2),(50,40.2,0,10,2),(66,57,0,14,2),(43,57.6,1,8,2)):
    f=rng.random()<.5
    for _ in range(n): bas('suBalik%d_2_0'%k,x+rng.normal()*1.5,y+rng.normal()*.8,s=s if rng.random()<.7 else 1,ay=f)
for x,y in((40,6),(46,16),(47.6,14.4),(61,9),(72,17),(73.4,20),(23.6,50),(24.6,54),(22.4,52),(36,39.4),(61,55.6),(56,56.4),(77,40.4),(32,57)): bas('suAna_0_0',x,y,s=2); L(x,y,2.6,(.8,.7,1.4),.55); px,py=int(x*P),int(Yp(y)); E[py-16:py+4,px-12:px+12]=np.maximum(E[py-16:py+4,px-12:px+12],.5*nes[py-16:py+4,px-12:px+12]*0+.0)
D=[(21.4,10,0,False),(59.6,26,1,True),(56.6,43,2,True),(79.0,58.5,3,False)]
if len(sys.argv)>1: D=[D[int(sys.argv[1])]]
OY=[]
for x,d,k,ay in D:
    y=yer(x,d); bas('dalgic_2_%d'%k,x,y+.02,s=1,ay=ay); s=-1 if ay else 1; L(x+s*1.6,y-1.0,4.2,SARI,.75); OY.append((x,y,s))
    for u in range(9): KAB.append((x+s*.1+rng.uniform(-.1,.1)*(1+u*.3),y-2.5-u*.36,int(rng.integers(1,4))))
for i,(x,d,ay) in enumerate(((24.6,10,1),(33,12,1),(48.4,26,0),(66.4,24.4,1),(55.6,26.4,0),(65.4,43,1),(52,43,0),(45.6,43,0),(36.4,43,0),(28.6,43,0),(33.6,58,1),(45,58,1),(53.6,58,1),(66.6,58,1),(74.4,58.5,0))):
    y=yer(x,d); bas('zombi_2_%d'%(i%8),x,y+.02,ay=bool(ay),arka=1.15 if y<20 else 1.9); s_=-1 if ay else 1; ex,ey=int(x*P)+s_*2-(ay>0),int(Yp(y))-33; C_[ey:ey+1,ex:ex+2]=[1.,.55,.25]; E[ey:ey+1,ex:ex+2]=1
# --- ışık
amb=lerp(np.array([.86,1.02,.98]),np.array([.30,.44,.50]),np.clip(dep/30,0,1)[...,None]**.8); amb=np.where((dep>30)[...,None],lerp(np.array([.30,.44,.50]),np.array([.17,.27,.33]),np.clip((dep-30)/12,0,1)[...,None]),amb); amb[dep<0]=[.62,.70,.84]
isikli=amb+isin[...,None]*np.array([.35,.55,.48]); q4=2
xs=X[::q4,::q4]; ds=dep[::q4,::q4]; lm=np.zeros(xs.shape+(3,))
for x,d,r,c in LAMBA:
    u=np.clip(1-np.hypot(xs-x,ds-d)/r,0,1); u=np.floor(u*u*22+gur(1,5,*xs.shape)*.9)/22; lm+=u[...,None]*c
lm=np.repeat(np.repeat(lm,q4,0),q4,1)[:H,:W]; isikli+=lm*1.25
kau=np.abs(np.sin(X*1.9+np.sin(dep*1.3+X*.4)*1.3)+np.sin(X*1.1-dep*1.7)); k_=(kau<.28)&(dep>0)&(dep<24)&(dep>1.2)&nes&~adk; isikli[k_]+=(np.clip(1-dep/24,0,1)*.55)[k_][:,None]*np.array([.7,1,.85])
son=np.where(nes[...,None],C_*isikli,C_+lm*.055)
son=np.where((E>.5)[...,None],C_*1.15+.08,son)
pus=np.clip(dep/40,0,1)*np.where(nes&~kaya,.13,.05)*(dep>0)*np.clip((31-dep)/7,0,1); son=lerp(son,hx('#1f6f7c'),pus[...,None])
son+=lm*.035
for x,y,s in KAB:
    if y<.3 or not acikP[int(np.clip(Yp(y),0,H-1)),int(np.clip(x*P,0,W-1))]: continue
    px,py=int(x*P),int(Yp(y)); b=son[py:py+s+1,px:px+s+1]; b[:]=b*.35+np.array([.62,.90,.94])*.65*np.clip(isikli[py,px].mean()+.35,.5,1); son[py,px]=[.95,1,1]
# su yüzeyi
yz=np.round(np.sin(np.arange(W)/P*1.3)*2+np.sin(np.arange(W)/P*.47+1)*2).astype(int)//2*2+int(Yp(0)); k=np.arange(W)/P<88.4
for i in np.where(k)[0]:
    if not acikP[yz[i],i]: continue
    son[int(Yp(0))-6:yz[i],i]=np.where(nes[int(Yp(0))-6:yz[i],i][:,None],son[int(Yp(0))-6:yz[i],i],gok[int(Yp(0))-6:yz[i],i]); son[yz[i]:yz[i]+2,i]=[.72,.90,.90]; son[yz[i]+2:yz[i]+6,i]=son[yz[i]+2:yz[i]+6,i]*.5+np.array([.35,.68,.70])*.5
son=np.clip(son,0,1); out=Image.fromarray((son*255).astype('u1')); out.save('/tmp/yan/genel.png'); print(out.size,OY)
np.save('/tmp/yan/oy.npy',np.array(OY,float))
