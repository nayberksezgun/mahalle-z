#!/usr/bin/env python3
"""Karakter dokularında arka resmin stüdyo zeminini (bacak arası, omuz kenarındaki beyazlık) en yakın gerçek renkle doldurur.
Kullanım: python3 arka_temizle.py <girdi.glb> <cikti.glb> [eşik .52; kır saçlılarda .80]"""
import sys
from parca import *
def temizle(gir,cik,sert=.52):
    b=open(gir,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); bn=bytearray(b[28+n:]); iv=j['images'][0]['bufferView']; v=j['bufferViews'][iv]
    im=np.asarray(Image.open(io.BytesIO(bytes(bn[v.get('byteOffset',0):v.get('byteOffset',0)+v['byteLength']]))).convert('RGB')).astype(float)/255; H,W=im.shape[:2]
    bg=(im.min(-1)>sert)&(im.max(-1)-im.min(-1)<.11)&(im[...,2]>=im[...,0]-.02); bg[:,:W//2]=False
    L,k=nd.label(bg); 
    if not k: return 0
    sz=nd.sum(bg,L,range(1,k+1)); m=np.isin(L,1+np.where(sz>900)[0]); oran=m.mean(); m=nd.binary_dilation(m,iterations=4); m[:,:W//2]=False
    kay=m.copy(); kay[:,:W//2]=True   # rengi yalnız arka yarıdan al
    ix=nd.distance_transform_edt(kay,return_distances=False,return_indices=True); y=im.copy(); y[m]=im[ix[0],ix[1]][m]
    q=io.BytesIO(); Image.fromarray((y*255).round().astype('u1')).save(q,'JPEG',quality=90); d=q.getvalue(); d+=b'\0'*(-len(d)%4)
    P=[bytes(bn[x.get('byteOffset',0):x.get('byteOffset',0)+x['byteLength']]) for x in j['bufferViews']]; P[iv]=d; g=bytearray()
    for x,t in zip(j['bufferViews'],P):
        while len(g)%4: g.append(0)
        x['byteOffset']=len(g); x['byteLength']=len(t); g+=t
    while len(g)%4: g.append(0)
    j['images'][0]['mimeType']='image/jpeg'; j['buffers']=[dict(byteLength=len(g))]; js=json.dumps(j,separators=(',',':')).encode(); js+=b' '*(-len(js)%4)
    open(cik,'wb').write(struct.pack('<III',0x46546C67,2,28+len(js)+len(g))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(g),0x4E4942)+bytes(g)); return oran
if __name__=='__main__': print('%-26s zemin orani %.3f'%(os.path.basename(sys.argv[1]),temizle(sys.argv[1],sys.argv[2],float(sys.argv[3]) if len(sys.argv)>3 else .52)))
