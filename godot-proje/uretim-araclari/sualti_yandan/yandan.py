import pickle,json,sys,math,glob,os,subprocess
import numpy as np, cv2
from PIL import Image
sys.path.insert(0,'/tmp'); import spr
S=spr.yukle(); K=pickle.load(open('/tmp/yan/katman.pkl','rb')); C,I,LM,NES,E,AC,PUS=[K[k] for k in('C','I','lm','nes','E','acik','pus')]
H,W=NES.shape; P=20; GOK=14; A=AC[2::5,2::5]; hx=lambda s:np.array([int(s[i:i+2],16) for i in(1,3,5)])/255.
def yer(x,d):
    i=int(np.clip(x*4,0,A.shape[1]-1)); j=int((d+GOK)*4)
    while j<A.shape[0]-1 and A[j,i]: j+=1
    return j/4-GOK
def zem(x,y): return float(np.mean([yer(x+a,y-1.3) for a in(-.3,-.15,0,.15,.3)]))
def oku(f):
    a=np.array(Image.open(f).convert('RGB')).astype('f4'); m=~((a[...,0]>240)&(a[...,1]<12)&(a[...,2]>240)); ys,xs=np.where(m); y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1
    return a[y0:y1,x0:x1]/255,m[y0:y1,x0:x1],a.shape[1]//2-x0,a.shape[0]-60-y0
Q={os.path.basename(f)[:-4]:oku(f) for f in glob.glob('/tmp/spv/*.png')}
R=np.random.default_rng(3); dt=1/30; T=0.; LOG=[]; SES=[]; KAB=[]
ses=lambda ad,g=1.:SES.append([T,ad,g])
BAL=[]
for x,y,k,n in((19,8,0,18),(27.5,9.8,1,9),(42,13,0,26),(47,21,1,10),(56,20.5,1,14),(61.5,23.2,0,12),(66,13,0,20),(24.5,42,1,8),(61,41.6,0,10),(52,41,0,10),(75,58.3,0,12),(80,57.2,1,7)):
    f=R.random()*6
    for _ in range(n): BAL.append([x+R.normal()*1.4,y+R.normal()*.7,k,1 if R.random()<.35 else 2,f+R.normal()*.25,x,y])
ANA=[(x,y,R.random()*6) for x,y in((40.8,8),(39.6,16),(46,17),(61,9),(70.5,20),(74.6,31),(71.2,36.5),(76.6,41),(56,40),(47,40.6),(66,57),(72.6,56.8),(80.6,56))]
BO=[dict(b=(13.8,11.5),y=[(25.5,1.9,'can'),(38.5,0,''),(57.3,2.0,'dalgic'),(72.7,0,''),(52.6,.3,'')],z=[(21.6,0),(33.2,1),(45.2,2),(65.0,3),(65.0,4),(57.5,5)],g='Dalgıç çanına gir'),
    dict(b=(70.6,60),y=[(82.4,3.0,'kapak')],z=[(75.6,2)],g='Kapağı aç')]
Yd=dict(e=(0,0)); out=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s','768x1600','-r','30','-i','-','-c:v','libx264','-crf','12','-preset','veryfast','-pix_fmt','yuv420p','/tmp/yan/k2.mp4'],stdin=subprocess.PIPE)
hava=.96; no=0
def kab(x,y,s,h=1.): KAB.append([x,y,s,h,R.random()*6,0.])
class Ekran: pass
e=Ekran()
def bas(c,m,x,y,ox,oy,ay=False,s=1,k=1.,em=False,sal=0,don=0.,vur=0.):
    if s!=1: c=c.repeat(s,0).repeat(s,1); m=m.repeat(s,0).repeat(s,1); ox*=s; oy*=s
    if ay: c=c[:,::-1]; m=m[:,::-1]; ox=m.shape[1]-ox
    if sal:
        h,w=m.shape; sh=np.round(np.linspace(1,0,h)**1.6*sal).astype(int); ix=np.arange(w)[None]-sh[:,None]; ok=(ix>=0)&(ix<w); ix=ix.clip(0,w-1); r=np.arange(h)[:,None]; c=c[r,ix]; m=m[r,ix]&ok
    if don:
        n=int(np.hypot(*m.shape))+2; M=cv2.getRotationMatrix2D((float(ox),float(oy)),don,1); M[0,2]+=n-ox; M[1,2]+=n-oy; c=cv2.warpAffine(c.astype('f4'),M,(2*n,2*n),flags=0); m=cv2.warpAffine(m.astype('f4'),M,(2*n,2*n),flags=0)>.5; ox=oy=n
    px=int(round(x*P))-ox-e.x; py=int(round((y+GOK)*P))-oy-e.y; h,w=m.shape; a0,b0,a1,b1=max(0,py),max(0,px),min(e.h,py+h),min(e.w,px+w)
    if a1<=a0 or b1<=b0: return
    M=m[a0-py:a1-py,b0-px:b1-px]; cc=c[a0-py:a1-py,b0-px:b1-px][M]*k; q=e.s[a0:a1,b0:b1]
    q[M]=(cc*1.1+.1) if em else cc*e.i[a0:a1,b0:b1][M]*(1-e.p[a0:a1,b0:b1][M][:,None])+hx('#1f6f7c')*e.p[a0:a1,b0:b1][M][:,None]+vur
def sp(ad,x,y,**k): q=S[ad]; bas(q['c'].astype('f4'),q['m'],x,y,q['ox'],q['oy'],**k)
def spv(ad,x,y,**k): c,m,ox,oy=Q[ad]; bas(c,m,x,y,ox,oy,**k)
HU=((8,1.6,.5),(14,3,.8),(22.5,1.4,.55),(31,3.4,.85),(41,2,.6),(49,3.6,.8),(60,2.2,.55),(69,2.6,.5))
maxT=float(os.environ.get('MT','999'))
for bn,b in enumerate(BO):
    x,y=b['b']; y=zem(x,y+2 if bn else y); wi=0; vx=0.; vy=0.; bek=0.; sal=-1.; yon=1; gorev=b['g']; bt=0.; yur=0.; tus=0.; tam=0.; dusu=0.; kz=0.; dal=[]
    Z=[dict(x=zx,y=zem(zx,{0:12,1:14,2:26,3:26,4:44,5:44}[q] if bn==0 else 60),hp=2,olu=-1.,vur=0.,g=0.,w=R.random()*6,t=q%4,ay=True) for zx,q in b['z']]; cx,cy=x,y
    if bn: ses('gorevYeni_0',.5)
    while wi<len(b['y']) and T<maxT:
        T+=dt; bt+=dt; hx_,bekle,olay=b['y'][wi]; hed=None; git=True; joy=0
        fy=zem(x,y); havada=fy-y>.55
        for z in Z:
            if z['olu']<0 and abs(z['y']-y)<1.6 and abs(z['x']-x)<2.35: hed=z
        if havada:
            dusu+=dt; vy=min(3.1,vy+dt*4); y=min(fy,y+vy*dt); d=np.sign(hx_-x); vx+=(d*(1.0 if y<20 else .5)*(abs(hx_-x)>.1)*(1 if (y<20 and x<38.6) or (y>28 and x<72.9 and wi<=3) else 0)-vx)*dt*3; x+=vx*dt; joy=np.sign(vx) if abs(vx)>.2 else 0
        else:
            if dusu>.8: ses('adimTas_1',.8); [kab(x+R.uniform(-.5,.5),y-.1,int(R.integers(1,4)),.6) for _ in range(9)]
            dusu=0.; vy=0.; y+=(fy-y)*.25
            if hed: 
                git=False; yon=1 if hed['x']>x else -1; vx*=.7
                if sal<0 and abs(hed['x']-x)<1.95: sal=0.; tus=.16; ses('swing_%d'%R.integers(3),.5)
            elif bek>0:
                git=False; bek-=dt; vx*=.7
                if olay=='can': hava=min(1,hava+dt*.3)
                if olay=='kapak':
                    for _ in range(2): a=R.random()*6.28; kab(84.6+math.cos(a)*1.6,y-1.9+math.sin(a)*1.5,int(R.integers(2,5)),1.3)
                if bek<=0:
                    if olay in('can','dalgic'): gorev='Kabloyu izle' if olay=='can' else 'Kafesleri kontrol et'; tam=1.6; ses('gorevTamam_0',.6)
                    wi+=1; continue
            if git:
                d=hx_-x; joy=np.sign(d); yon=int(joy) or yon; vx+=(joy*2.45-vx)*dt*6; x+=vx*dt
                if abs(d)<.1:
                    if bekle: 
                        bek=bekle; tus=.2
                        if olay=='can': ses('fokur_0'); ses('koruk_0',.5)
                        if olay=='dalgic': ses('urperti_0',.5); gorev='Kayıp dalgıç bulundu'
                        if olay=='kapak': ses('kilitAc_0',.9); ses('agirKapi_0'); gorev='Kapak açılıyor...'
                    else: wi+=1; continue
        yk=yur; yur+=abs(vx)*dt*2.95*(0 if havada else 1); hava-=dt*.0112
        if int(yur/math.pi)!=int(yk/math.pi): ses('adimTas_%d'%R.integers(4),.35)
        if sal>=0:
            on=sal; sal+=dt/.55
            if on<.45<=sal and hed:
                hed['hp']-=1; hed['vur']=.2; hed['g']=2.6*yon; ses('sapla_%d'%R.integers(2),.9); [kab(hed['x']+R.uniform(-.2,.2),hed['y']-1.3+R.uniform(-.3,.3),int(R.integers(1,4)),.8) for _ in range(8)]
                if hed['hp']<=0: hed['olu']=0.
            if sal>=1: sal=-1.
        for z in Z:
            z['x']+=z['g']*dt; z['g']*=.86; z['vur']=max(0,z['vur']-dt); d=x-z['x']; z['y']+=(zem(z['x'],z['y'])-z['y'])*.2
            if z['olu']>=0: z['olu']+=dt; continue
            z['ay']=d<0
            if abs(d)<7 and abs(z['y']-y)<4:
                if abs(d)>1.25: z['x']+=np.sign(d)*dt*.95; z['w']+=dt*4.4
        kz=(kz+dt)%2.6
        if kz<dt: ses('fokur_%d'%(1+R.integers(2)),.3)
        if kz<.6 and R.random()<.4: kab(x+yon*.15,y-2.0,int(R.integers(1,4)))
        for bx,by in K['BAC']:
            if abs(bx-x)<9 and abs(by-y)<22 and R.random()<dt*6: kab(bx+R.uniform(-.12,.12),by-.5,int(R.integers(1,5)))
        for q in KAB: q[5]+=dt; q[1]-=dt*1.5*q[3]; q[0]+=math.sin(q[5]*4+q[4])*dt*.3
        KAB=[q for q in KAB if q[5]<5 and q[1]>.4]
        # --- kare
        cx+=(x+yon*.9-cx)*(.055 if bt>.1 else 1); cy+=(y-cy)*(.12 if bt>.1 else 1)
        fx=np.clip(cx*P-96,0,W-194); fyy=np.clip((cy+GOK)*P-262,0,H-402); e.x,e.y=int(fx),int(fyy); e.w,e.h=193,401; sl=np.s_[e.y:e.y+401,e.x:e.x+193]
        X=(np.arange(193)+e.x)[None]/P; Y=(np.arange(401)+e.y)[:,None]/P-GOK; n=NES[sl]; c=C[sl]; i=I[sl].copy(); lm=LM[sl]; e.p=PUS[sl]
        isi=np.zeros((401,193),'f4')
        if e.y<(36+GOK)*P:
            for k,(x0,w,g) in enumerate(HU): u=(X-x0-Y*.30-.5*math.sin(T*.35+k*1.7))/(w*(1+Y*.02)); isi+=g*(.85+.15*math.sin(T*.8+k*2.1))*np.clip(1.15-np.abs(u),0,.6)*np.clip(1-Y/36,0,1)*(Y>0)
            isi=np.floor(isi*14)/14; i+=isi[...,None]*np.array([.35,.55,.48],'f4')
            ka=np.abs(np.sin(X*1.9+np.sin(Y*1.3+X*.4+T*.9)*1.3+T*.5)+np.sin(X*1.1-Y*1.7-T*.7)); kk=(ka<.28)&(Y>1.2)&(Y<24)&n; i[kk]+=(np.clip(1-Y/24,0,1)*.55*np.ones_like(ka))[kk][:,None]*np.array([.7,1,.85],'f4')
        fe=np.clip(1-np.hypot(X-x-yon*1.5,Y-y+1.0)/4.4,0,1)**2; fe=np.floor(fe*22)/22*(.28 if y<20 else 1.0); lam=fe[...,None]*np.array([1.5,1.02,.5],'f4')
        for ax,ay_,af in ANA:
            if abs(ax-cx)<9 and abs(ay_-cy)<16: q=np.clip(1-np.hypot(X-ax-math.sin(T*.4+af)*.4,Y-ay_-math.sin(T*.9+af)*.4)/2.6,0,1)**2; lam=lam+q[...,None]*np.array([.44,.38,.77],'f4')
        i+=lam*1.25; e.i=i; s=np.where(n[...,None],c*i,c+lm*.055+isi[...,None]*np.array([.20,.36,.33],'f4')+lam*.05); ee=E[sl]; s[ee]=c[ee]*1.15+.08; p_=e.p[...,None]; s=s*(1-p_)+hx('#1f6f7c')*p_; e.s=s
        for q in BAL:
            fx_=q[4]+T*.55; ox=math.cos(fx_)*1.6
            if abs(q[5]-cx)<10 and abs(q[6]-cy)<16:
                dx,dy=q[0]+ox-x,q[1]+math.sin(T*1.7+q[4])*.12-y+1; kc=max(0,1-math.hypot(dx,dy)/2.6); sp('suBalik%d_2_0'%q[2],q[0]+ox+np.sign(dx)*kc*.7,q[1]+math.sin(T*1.7+q[4])*.12-kc*.8,s=q[3],ay=math.sin(fx_)>0)
        for ax,ay_,af in ANA:
            if abs(ax-cx)<8 and abs(ay_-cy)<16: sp('suAna_0_0',ax+math.sin(T*.4+af)*.4,ay_+math.sin(T*.9+af)*.4,s=2,em=True)
        on_=[]
        for q in K['BIT']:
            if abs(q[1]-cx)<7 and abs(q[2]-cy)<16:
                if int(q[1]*97)%4==0: on_.append(q); continue
                sp(q[0],q[1],q[2],s=q[3],k=q[4],ay=q[5],sal=math.sin(T*1.1+q[1]*.6)*2.4*q[3])
        if bn==0 and abs(58.6-cx)<8: bas(S['dalgic_2_0']['c'].astype('f4')*np.array([.62,.80,.74],'f4'),S['dalgic_2_0']['m'],58.5,28.75,S['dalgic_2_0']['ox'],S['dalgic_2_0']['oy'],don=86)
        for z in Z:
            u=min(1,max(0,z['olu'])/1.0); u=u*u*(3-2*u); kr='z%d_yuru_%d'%(z['t'],int(z['w']/6.283*12)%12)
            spv(kr,z['x'],z['y']-.05-.18*u,ay=z['ay'],k=1.15 if z['y']<20 else 1.7,don=(-88 if z['ay'] else 88)*u,vur=z['vur']*2.2)
        if havada and dusu>.12: kr='d_dus_%d'%(int(T*4)%8)
        elif sal>=0: kr='d_vur_%d'%min(5,int(sal*6))
        elif abs(vx)>.35: kr='d_yuru_%d'%(int(yur/6.283*12)%12)
        else: kr='d_dur_0'
        spv(kr,x+(yon*.38*math.sin(min(1,sal)*math.pi) if sal>=0 else 0),y+.02,ay=yon<0,k=1.1)
        for q in on_: sp(q[0],q[1],q[2]+.12,s=q[3],k=q[4]*.9,ay=q[5],sal=math.sin(T*1.1+q[1]*.6)*2.4*q[3])
        s=e.s; s+=lm*.035+lam*.03
        for q in KAB:
            px,py=int(q[0]*P)-e.x,int((q[1]+GOK)*P)-e.y; r=q[2]
            if 0<=px<190 and 0<=py<398 and AC[py+e.y,px+e.x]: s[py:py+r+1,px:px+r+1]=s[py:py+r+1,px:px+r+1]*.35+np.array([.62,.90,.94])*.65*min(1,max(.5,i[py,px].mean()+.35)); s[py,px]=[.95,1,1]
        f=(s.clip(0,1)*255).astype('u1'); f=cv2.resize(f,(772,1604),interpolation=cv2.INTER_NEAREST); ax,ay_=int((fx-e.x)*4),int((fyy-e.y)*4); out.stdin.write(f[ay_:ay_+1600,ax:ax+768].tobytes())
        if no%int(os.environ.get('KN','60'))==0: cv2.imwrite('/tmp/yan/k2/%05d.jpg'%no,f[ay_:ay_+1600,ax:ax+768,::-1])
        no+=1; tus=max(0,tus-dt); tam=max(0,tam-dt); son=bek if wi==len(b['y'])-1 and bek>0 else 9
        LOG.append([hava,y,gorev,float(joy),0. if not havada else .6,tus>0,tam>0,min(1,bt/.35)*min(1,son/(.3 if bn==0 else .7)),bek if olay=='kapak' and bek>0 else 0.])
out.stdin.close(); out.wait(); json.dump({'log':LOG,'ses':SES},open('/tmp/yan/k2.json','w'),default=float); print(no,T)
