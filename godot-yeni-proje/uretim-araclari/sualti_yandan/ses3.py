import json,sys,subprocess,numpy as np,glob,os
kl,cik,crf=sys.argv[1],sys.argv[2],sys.argv[3]; J=json.load(open(kl+'.json')); n0=J['kare']; SR=44100; V='/home/claude/mahalle-z/godot-proje/varliklar/ses/'; n=int(n0/30*SR); mix=np.zeros(n+SR*10); r=np.random.default_rng(2); C={}
def coz(p): return np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',p,'-f','f32le','-ac','1','-ar',str(SR),'-'],capture_output=True).stdout,'f4').astype(float)
def hiz(a,h): m=int(len(a)/h); return np.interp(np.arange(m)*h,np.arange(len(a)),a)
for t,s,v,h in J['ses']:
    L=sorted(glob.glob(V+('z_%s_*.mp3'%s if len(s)==1 else 'sfx_%s_*.mp3'%s)))
    if not L: print('yok',s); continue
    f=L[r.integers(len(L))]
    if f not in C: C[f]=coz(f)
    a=hiz(C[f],h*r.uniform(.94,1.06))[:SR*6]; b=int(t*SR); mix[b:b+len(a)]+=a[:max(0,len(mix)-b)]*v*.9
def dongu(f,h,g): a=hiz(coz(V+f),h); return np.tile(a,len(mix)//len(a)+1)[:len(mix)]*g
mix+=dongu('amb_flow.mp3',.42,.5); mix+=dongu('amb_urkunc.mp3',.7,.30)*np.clip((np.arange(len(mix))/SR-45)/10,0,1)
mix=mix[:n]; mix[-SR:]*=np.linspace(1,0,SR); mix=np.tanh(mix*1.2)*.9; print('tepe',abs(mix).max(),'rms',mix.std()); (mix*32000).astype('<i2').tofile('/tmp/yan/ses3.pcm')
subprocess.run(['ffmpeg','-y','-loglevel','error','-framerate','30','-i',kl+'/%05d.jpg','-f','s16le','-ar',str(SR),'-ac','1','-i','/tmp/yan/ses3.pcm','-c:v','libx264','-crf',crf,'-preset','medium','-pix_fmt','yuv420p','-c:a','aac','-b:a','128k','-shortest','-movflags','+faststart',cik])
