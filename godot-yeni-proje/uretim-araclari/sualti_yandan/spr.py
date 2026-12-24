import numpy as np, glob, os
from PIL import Image
def yukle():
    S={}
    for f in sorted(glob.glob('/tmp/sp/*_0.png')):
        ad=os.path.basename(f)[:-6]; a=np.array(Image.open(f).convert('RGB')).astype(int); H,W,_=a.shape
        m=~((a[...,0]>240)&(a[...,1]<12)&(a[...,2]>240))
        if not m.any(): print('bos',ad); continue
        ys,xs=np.where(m); y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1
        c=a[y0:y1,x0:x1].astype(float)/255; m=m[y0:y1,x0:x1]; em=np.zeros(m.shape)
        g=f[:-5]+'1.png'
        if os.path.exists(g):
            d=np.array(Image.open(g).convert('RGB')).astype(float)[y0:y1,x0:x1]; em=(d[...,2]>128)&m; z=np.where(m,d[...,0]/255*32-16,-99.)
            p=np.pad(z,1,constant_values=-99); f_=np.ones(m.shape)      # derinlikten kenar ışığı / gölge
            ust=p[:-2,1:-1]; alt=p[2:,1:-1]; sol=p[1:-1,:-2]; sag=p[1:-1,2:]
            f_+=.28*(z-ust>.13); f_-=.22*(ust-z>.13); f_-=.16*(z-alt>.13); f_-=.10*(sol-z>.13)+.10*(sag-z>.13)
            zz=np.where(m,z,np.nan); f_*=np.clip(1-(np.nanmax(zz)-z)*.07,.45,1); c=c*f_[...,None]
        S[ad]=dict(c=np.clip(c,0,1),m=m,e=em.astype(float),ox=W//2-x0,oy=(H-60)-y0)
    return S
if __name__=='__main__':
    S=yukle(); o=Image.new('RGB',(1500,1100),(40,70,80)); x=y=h=0
    for k,s in S.items():
        w=s['m'].shape[1]; H=s['m'].shape[0]
        if x+w+6>1500: x=0; y+=h+6; h=0
        o.paste(Image.fromarray((s['c']*255).astype('u1')),(x,y),Image.fromarray((s['m']*255).astype('u1'))); x+=w+6; h=max(h,H)
    print({k:s['m'].shape for k,s in S.items()}); o.crop((0,0,1500,y+h)).save('/tmp/gz/x.png')
