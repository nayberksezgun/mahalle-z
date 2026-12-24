import json,sys,subprocess,numpy as np,glob
from PIL import Image,ImageDraw,ImageFont
ad,W,H,kay,cik,bas=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),sys.argv[4],sys.argv[5],sys.argv[6]
V='/home/claude/mahalle-z/godot-proje/varliklar/'; J=json.load(open('/tmp/yan/%s.json'%ad)); L=J['log']; k=W/390; F={}
f=lambda n:F.setdefault(n,ImageFont.truetype(V+'font/Rubik.ttf',int(n*k)))
el=Image.open(V+'arayuz/hand.png').convert('RGBA'); el=el.resize((int(36*k),)*2,1); mz=Image.open(glob.glob(V+'esya/mizrak*.png')[0] if glob.glob(V+'esya/mizrak*.png') else glob.glob(V+'aletler/*mizrak*.png')[0]).convert('RGBA'); mz=mz.crop(mz.getbbox()); mz.thumbnail((int(42*k),)*2)
if mz.width<30*k: mz=mz.resize((int(mz.width*2),int(mz.height*2)),0)
def ust(q,i):
    hava,der,g,jx,jy,tus,tam,ka,kp=q; o=Image.new('RGBA',(W,int(110*k)),(0,0,0,0)); d=ImageDraw.Draw(o)
    d.rounded_rectangle((14*k,16*k,176*k,64*k),8*k,fill=(8,14,18,175)); d.text((24*k,30*k),'HAVA',font=f(12),fill='#cfe8ea',anchor='lm'); d.text((166*k,30*k),'%d m'%der,font=f(12),fill='#f0b43c',anchor='rm')
    for u in range(12): d.rectangle(((24+u*12)*k,42*k,(24+u*12+9)*k,54*k),fill=('#5ad0dc' if hava>.3 or i//12%2 else '#e0563c') if u<hava*12 else (40,56,62,220))
    t=g; w=d.textlength(t,font=f(13)); d.rounded_rectangle((14*k,72*k,40*k+w,98*k),8*k,fill=(30,74,52,215) if tam else (8,14,18,175)); d.text((27*k,85*k),t,font=f(13),fill='#f4ecd8',anchor='lm')
    a=Image.new('RGBA',(W,int(150*k)),(0,0,0,0)); d=ImageDraw.Draw(a); h=a.height
    d.ellipse((26*k,h-140*k,126*k,h-40*k),outline=(230,240,240,110),width=int(2*k),fill=(8,14,18,70)); x,y=76+jx*27,90-jy*27; d.ellipse(((x-20)*k,h-(y+20)*k,(x+20)*k,h-(y-20)*k),fill=(220,232,232,165))
    for x,y,r,p,b in((338,92,34,mz,tus),(268,64,24,el,False)):
        r*=.9 if b else 1; d.ellipse(((x-r)*k,h-(y+r)*k,(x+r)*k,h-(y-r)*k),fill=(120,150,150,190) if b else (8,14,18,150),outline=(230,240,240,150),width=int(2*k)); a.alpha_composite(p,(int(x*k-p.width/2),int(h-y*k-p.height/2)))
    return o,a
# --- ses
SR=44100; n=int(len(L)/30*SR); mix=np.zeros(n+SR*6)
def coz(p): return np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',p,'-f','f32le','-ac','1','-ar',str(SR),'-'],capture_output=True).stdout,'f4').astype(float)
def alc(x,fc): 
    X=np.fft.rfft(x); q=np.fft.rfftfreq(len(x),1/SR); return np.fft.irfft(X/(1+(q/fc)**4),len(x))
C={}
for t,s,g in J['ses']:
    if s not in C:
        a=coz(V+'ses/sfx_%s.mp3'%s); a=a/(np.abs(a).max()+1e-6); C[s]=alc(np.pad(a,(0,4000)),6000 if 'fokur' in s or 'gorev' in s else 1500)
    a=C[s]; b=int(t*SR); mix[b:b+len(a)]+=a[:max(0,len(mix)-b)]*g*.55
r=np.random.default_rng(1).normal(size=len(mix)); t=np.arange(len(mix))/SR; am=alc(r,110)*(1+.35*np.sin(t*.7)); mix+=am/np.abs(am).max()*.24
u=coz(V+'ses/amb_urkunc.mp3'); u=alc(np.tile(u,len(mix)//len(u)+1)[:len(mix)],1400); mix+=u/(np.abs(u).max()+1e-6)*.22
mix=mix[:n]; mix[-SR:]*=np.linspace(1,0,SR); mix=np.tanh(mix*1.1)*.9; (mix*32000).astype('<i2').tofile('/tmp/yan/%s.pcm'%ad)
# --- görüntü
gi=subprocess.Popen(['ffmpeg','-loglevel','error']+(['-framerate','30'] if '%' in kay else [])+['-i',kay,'-f','rawvideo','-pix_fmt','rgb24','-'],stdout=subprocess.PIPE)
ci=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s','%dx%d'%(W,H),'-r','30','-i','-','-f','s16le','-ar',str(SR),'-ac','1','-i','/tmp/yan/%s.pcm'%ad,'-c:v','libx264','-crf',sys.argv[7],'-preset','medium','-pix_fmt','yuv420p','-c:a','aac','-b:a','128k','-shortest','-movflags','+faststart',cik],stdin=subprocess.PIPE)
def koy(a,o,y):
    h=o.shape[0]; s=a[y:y+h]; al=o[...,3:4].astype('u2'); s[:]=(s*(255-al)+o[...,:3]*al)//255
for i,q in enumerate(L):
    b=gi.stdout.read(W*H*3)
    if len(b)<W*H*3: break
    a=np.frombuffer(b,'u1').reshape(H,W,3).copy(); o,p=ust(q,i); koy(a,np.array(o),0); koy(a,np.array(p),H-p.height)
    if i<75:
        z=Image.new('RGBA',(W,int(60*k)),(0,0,0,0)); d=ImageDraw.Draw(z); al=int(255*min(1,(75-i)/15)); d.rounded_rectangle((60*k,8*k,330*k,50*k),8*k,fill=(8,14,18,al*3//4)); d.text((195*k,29*k),bas,font=f(17),fill=(240,180,60,al),anchor='mm'); koy(a,np.array(z),int(H*.2))
    if q[7]<1: a=(a*q[7]).astype('u1')
    ci.stdin.write(a.tobytes())
ci.stdin.close(); ci.wait(); print(cik,i+1)
