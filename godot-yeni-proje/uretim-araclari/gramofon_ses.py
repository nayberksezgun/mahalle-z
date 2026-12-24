# özgün küçük vals: gramofon sesi (dar bant, dalgalanan devir, iğne çıtırtısı)
import numpy as np, subprocess
sr=32000; bpm=138; b=60/bpm; bars=16; T=bars*3*b; n=int(T*sr); y=np.zeros(n+sr*2); rng=np.random.default_rng(4)
def f(m): return 440*2**((m-69)/12)
def nota(m,t,d,a,tip):
    k=int(d*sr); tt=np.arange(k)/sr; w=f(m)*(1+.004*np.sin(2*np.pi*5.5*tt)*(tip=='k')); ph=2*np.pi*np.cumsum(w)/sr
    if tip=='k': s=sum(np.sin(ph*h)*c for h,c in((1,1),(2,.5),(3,.35),(4,.18),(5,.1))); e=np.minimum(1,tt/.05)*np.minimum(1,(d-tt)/.08)
    else: s=sum(np.sin(ph*h)*c for h,c in((1,1),(2,.4),(3,.15))); e=np.exp(-tt*5)*np.minimum(1,tt/.004)
    i=int(t*sr); y[i:i+k]+=s*e*a
# la minör; akorlar: Am Am Dm Dm E7 E7 Am Am | F F C C E7 E7 Am Am
A={'Am':(45,(57,60,64)),'Dm':(50,(57,62,65)),'E7':(40,(56,62,64)),'F':(41,(57,60,65)),'C':(48,(55,60,64))}
S='Am Am Dm Dm E7 E7 Am Am F F C C E7 E7 Am Am'.split()
for i,c in enumerate(S):
    t=i*3*b; bas,ak=A[c]; nota(bas,t,b*1.2,.5,'p'); [nota(m,t+q*b,b*.7,.16,'p') for q in (1,2) for m in ak]
M=[(76,2),(75,.5),(76,.5),(72,2),(69,1),(77,2),(76,.5),(74,.5),(69,3),(71,1),(74,1),(77,1),(76,2),(68,1),(72,1),(71,1),(69,1),(69,3),
   (81,2),(79,.5),(77,.5),(77,1),(76,1),(74,1),(76,2),(79,1),(72,3),(74,1),(71,1),(68,1),(76,1.5),(74,.5),(71,1),(72,1),(71,1),(68,1),(69,3)]
t=0
for m,d in M: nota(m,t*b,d*b*.97,.34,'k'); t+=d
print(t,bars*3); y=y[:n]+np.pad(y[n:],(0,n-len(y[n:])))   # kuyruğu başa sar: döngü
u=np.arange(n)/sr; per=T/round(T/1.28); kay=.0016*np.sin(2*np.pi*u/per); y=np.interp((u+kay)%T,u,y,period=T)
Y=np.fft.rfft(y); fr=np.fft.rfftfreq(n,1/sr); Y*=1/(1+(260/np.maximum(fr,1))**4)*1/(1+(fr/2900)**6)*(1+1.4*np.exp(-((fr-1100)/420)**2)); y=np.fft.irfft(Y,n); y=np.tanh(y/np.abs(y).max()*1.8)*.7
c=np.zeros(n); 
for p in rng.integers(0,n-200,int(T*9)): c[p:p+30]+=rng.normal(0,1,30)*np.exp(-np.arange(30)/6)*rng.uniform(.1,.5)
h=np.fft.irfft(np.fft.rfft(rng.normal(0,1,n))*(1/(1+(900/np.maximum(fr,1))**2))/(1+(fr/5000)**4),n); y=y+c*.35+h/np.abs(h).max()*.035; y=y/np.abs(y).max()*.8
import wave
w=wave.open('/tmp/gram.wav','wb'); w.setparams((1,2,sr,n,'NONE','')); w.writeframes((y*32767).astype('<i2').tobytes()); w.close(); print(T)
