# Burgazada (OpenStreetMap) -> isle.js : 192x192 kara maskesi, iskele konumlari, binalar ve yollar.
# Kullanim: python -I tools/osm2isle.py tools/burgaz_osm.json tools/burgaz_poi.json
# Veri (c) OpenStreetMap contributors, ODbL. Olcek ~10.5 m/hucre (1 hucre = oyunda 1 m).
import json,math,sys,os,random
HERE=os.path.dirname(os.path.abspath(__file__))
d=json.load(open(sys.argv[1],encoding='utf8'));poi=json.load(open(sys.argv[2],encoding='utf8'))
N=192;LAT0,LON0=40.88,29.0667
def pr(la,lo):return ((lo-LON0)*111320*math.cos(math.radians(LAT0)),-(la-LAT0)*110574)
def P(p):return pr(p['lat'],p['lon'])
coast=[e for e in d['elements'] if e['tags'].get('natural')=='coastline' and min(p['lon'] for p in e['geometry'])<29.06][0]
poly=[P(p) for p in coast['geometry']]
xs=[p[0] for p in poly];zs=[p[1] for p in poly]
W=max(xs)-min(xs);H=max(zs)-min(zs)
S=W/160.0
ox=8-min(xs)/S;oz=(N-H/S)/2-min(zs)/S
OX0,OZ0=ox,oz  # ox/oz sonradan bina dongusunde ezilir; cell() sabit kopyayi kullanir
def cell(x,z):return (x/S+OX0,z/S+OZ0)
def ll(la,lo):return cell(*pr(la,lo))
cp=[cell(*p) for p in poly]
def inpoly(px,pz,pg):
    c=False;n=len(pg);j=n-1
    for i in range(n):
        xi,zi=pg[i];xj,zj=pg[j]
        if (zi>pz)!=(zj>pz) and px<(xj-xi)*(pz-zi)/(zj-zi)+xi:c=not c
        j=i
    return c
land=[[1 if inpoly(i+.5,j+.5,cp) else 0 for i in range(N)] for j in range(N)]
isl=lambda i,j:0<=i<N and 0<=j<N and land[j][i]
print('olcek m/hucre',round(S,2),'kara hucre',sum(map(sum,land)))
# kiyiya uzaklik (hucre)
INF=99
cd=[[INF]*N for _ in range(N)]
from collections import deque
q=deque()
for j in range(N):
    for i in range(N):
        if not land[j][i]:cd[j][i]=0;q.append((i,j))
while q:
    i,j=q.popleft()
    for a,b in((1,0),(-1,0),(0,1),(0,-1)):
        x,y=i+a,j+b
        if 0<=x<N and 0<=y<N and cd[y][x]>cd[j][i]+1:cd[y][x]=cd[j][i]+1;q.append((x,y))
# ---- yollar ve kumsal ----
RD={'residential':(1,1),'tertiary':(1,2),'service':(1,1),'unclassified':(1,1),'living_street':(1,1),'pedestrian':(2,1),'footway':(3,1),'track':(3,1),'path':(3,1),'steps':(3,1)}
terr={}
def stamp(i,j,ty,w):
    for b in range(w):
        for a in range(w):
            x=i+a-(w-1)//2;y=j+b-(w-1)//2
            if isl(x,y):terr[(x,y)]=ty
for e in d['elements']:
    t=e['tags'];hw=t.get('highway')
    if hw in RD:
        ty,w=RD[hw];g=[cell(*P(p)) for p in e['geometry']]
        for k in range(len(g)-1):
            (x1,z1),(x2,z2)=g[k],g[k+1];n=max(1,int(math.hypot(x2-x1,z2-z1)*3))
            for qq in range(n+1):stamp(int(x1+(x2-x1)*qq/n),int(z1+(z2-z1)*qq/n),ty,w)
    elif t.get('natural')=='beach':
        for p in e['geometry']:
            x,z=cell(*P(p))
            if isl(int(x),int(z)):terr[(int(x),int(z))]=5
road={k for k,v in terr.items() if v in(1,2)}
# ---- binalar ----
def area(pg):
    a=0
    for k in range(len(pg)):
        x1,z1=pg[k];x2,z2=pg[(k+1)%len(pg)];a+=x1*z2-x2*z1
    return abs(a)/2
TYPE={'retail':'market','commercial':'market','supermarket':'market','kiosk':'market','office':'ofis','hotel':'ofis','school':'ofis','public':'ofis','civic':'ofis','government':'ofis','church':'ofis','mosque':'ofis','chapel':'ofis','industrial':'depo','warehouse':'depo','garage':'depo','garages':'depo','hangar':'depo'}
PB=4;blocks={}
for e in d['elements']:
    t=e['tags']
    if 'building' not in t:continue
    pg=[P(p) for p in e['geometry']]
    if len(pg)<3:continue
    a=area(pg);cx=sum(p[0] for p in pg)/len(pg);cz=sum(p[1] for p in pg)/len(pg);ux,uz=cell(cx,cz)
    if not isl(int(ux),int(uz)):continue
    try:lv=float(t.get('building:levels') or (float(t['height'])/3 if 'height' in t else 2))
    except:lv=2
    b=blocks.setdefault((int(ux)//PB,int(uz)//PB),{'a':0,'n':0,'lv':0,'ty':{}})
    b['a']+=a;b['n']+=1;b['lv']+=lv*a;ty=TYPE.get(t['building'],'ev');b['ty'][ty]=b['ty'].get(ty,0)+a
# ---- iskeleler ----
def way(name):
    for e in poi['elements']:
        if e['tags'].get('name','').startswith(name) and e['type']=='way':return e
vap=[e for e in poi['elements'] if e['type']=='way' and 'Vapur' in e['tags'].get('name','')][0]['center']
_,pz=ll(vap['lat'],vap['lon']);pz=int(round(pz))
px=max(i for i in range(N) if land[pz][i])-1
jz=pz-17
print('iskele pz',pz,'px',px,'ikinci iskele z',jz)
fx,fz=ll(40.8777801,29.0598571);FL=[int(round(fx)),int(round(fz))]  # Bayraktepe (157 m zirve, OSM natural=peak)
print('Bayraktepe hucre',FL,'kara' if isl(*FL) else 'DENIZ')
def clear(x,z,w,dd):return all(isl(i,j) for j in range(z,z+dd+1) for i in range(x,x+w))
# ---- baslangic noktasi (pc): iskeleye yakin, bina/yola uzak acik kara ----
def free_spot(cx,cz):
    best=None
    for j in range(20,N-20):
        for i in range(20,N-20):
            if cd[j][i]<8:continue
            if any(isl(a,b)==0 for a,b in((i-12,j),(i+12,j),(i,j-12),(i,j+12))):continue
            if any((a,b) in road for b in range(j-8,j+9) for a in range(i-12,i+9)):continue
            s=math.hypot(i-(px-34),j-(pz+6))
            if best is None or s<best[0]:best=(s,i,j)
    return best
# ---- bina yerlestirme ----
rnd=random.Random(30901938)
WP=['#9a9080','#8f7c68','#858c86','#a39580','#767f78','#92735f','#9d988a','#d9c9a8','#c9a37a','#9fb7c4','#d6a89a','#e6e0d2','#b9c79a','#c7b08a','#a8b4c9','#d8b46a']
RP=['#5f5c56','#6a645a','#57524c','#6c6155','#a14630','#8c3b2a','#b25a38','#9a4a34']
pc=None
NAMED_FREE=False  # adli yerler iskele civarina da konabilir; yalnizca iskele koridoru bos kalir
def excluded(x,z,w,dd):
    if x-9<FL[0]<x+w+9 and z-9<FL[1]<z+dd+9:return True
    if NAMED_FREE:return (x+w>px-9 and z<pz+5 and z+dd>pz-5) or (x+w>px-8 and z<jz+4 and z+dd>jz-4)
    if x+w>px-20 and z<pz+12 and z+dd>pz-12:return True
    if x+w>px-8 and z<jz+4 and z+dd>jz-4:return True
    return False
placed=[];out=[]
GAP=2  # binalar arasi en az 2 hucre bosluk: yurunecek yer kalsin
def onroad(x,z,w,dd):return any((i,j) in road for j in range(z,z+dd+1) for i in range(x,x+w))
def clash(x,z,w,dd):
    for q in placed:
        if x<q[0]+q[2]+GAP and q[0]<x+w+GAP and z<q[1]+q[3]+GAP and q[1]<z+dd+GAP:return True
    return False
pcs=free_spot(0,0)
pc=(pcs[1],pcs[2]);print('pc',pc)
def nearpc(x,z,w,dd):return x-14<pc[0]<x+w+14 and z-12<pc[1]<z+dd+12
for (bi,bj),b in sorted(blocks.items(),key=lambda kv:-kv[1]['a']):
    A=b['a'];w,dd=(5,4) if A>2500 else (4,4) if A>1000 else (4,3) if A>400 else (3,3)
    fl=max(1,min(4,round(b['lv']/A))) if A>0 else 1
    if b['n']>=12:fl=max(fl,2)
    ty=max(b['ty'],key=b['ty'].get);ok=None
    for oz in(0,1,-1,2,3):
        for ox in(0,1,-1,2,3):
            x=bi*PB+ox;z=bj*PB+oz
            if x<2 or z<2 or x+w>N-2 or z+dd>N-2:continue
            if not clear(x,z,w,dd) or onroad(x,z,w,dd):continue
            if excluded(x,z,w,dd) or nearpc(x,z,w,dd) or clash(x,z,w,dd):continue
            ok=(x,z);break
        if ok:break
    if not ok:continue
    x,z=ok;placed.append((x,z,w,dd))
    out.append({'x':x,'z':z,'w':w,'d':dd,'floors':fl,'st':0,'type':ty,'door':x+(w>>1),'wall':rnd.choice(WP),'roof':rnd.choice(RP),'seed':rnd.randrange(1000000),'island':True,'nm':None})
# adli yerler
NM={'restaurant':'market','cafe':'market','school':'ofis','place_of_worship':'ofis','museum':'ofis','hotel':'ofis'}
def fixname(s):
    SH={'Burgazada Sait Faik Abasıyanık İlkokulu':'Sait Faik İlkokulu','Sait Faik Abasıyanık Museum':'Sait Faik Müzesi','Kalpazankaya Restaurant':'Kalpazankaya Restoran','Terki Dünya Manastırı':'Terk-i Dünya Manastırı','Metamorphosis Manastırı':'Metamorfoz Manastırı','Pyrgos Otel Restaurant':'Pyrgos Otel Restoran'}
    s=SH.get(s,s)
    return s if len(s)<=26 else s[:26].rstrip()
# (ad, tur, enlem, boylam): OSM'de ad etiketi olmayan ama haritada gorunen yerler (OSM kartindan elle okundu, yaklasik konum)
EXTRA=[('Burgazada PTT','ofis',137,91),('Burgazada Eczanesi','market',142,97),('Aile Sağlığı Merkezi','ofis',142,101),
 ('Burgazada İtfaiyesi','depo',148,103),('Adalar Su Sporları Kulübü','ofis',156,105),('Deniz Otobüsü İskelesi','ofis',141,79),
 ('Burgazada Muhtarlığı','ofis',138,100)]  # konumlar hucre (x,z): OSM kartindaki goruntuden olcekleyerek
named=[]
GAP=1  # adli yerler icin bosluk payi daha dar
NAMED_FREE=True
def nameit(nm,ty,x,z):
    best=None
    for b in out:
        if b['nm'] is not None:continue
        dx=max(b['x']-x,0,x-(b['x']+b['w']));dz=max(b['z']-z,0,z-(b['z']+b['d']));d=math.hypot(dx,dz)
        if d<=3.2 and (best is None or d<best[0]):best=(d,b)
    if best:
        best[1]['nm']=fixname(nm);best[1]['type']=ty;named.append((nm,'bina',round(best[0],1)));return
    # yakinda bina yok: bos kara hucresinde yeni bina ekle
    w,dd=4,3
    for r in range(0,13):
        for oz in range(-r,r+1):
            for ox in range(-r,r+1):
                if max(abs(ox),abs(oz))!=r:continue
                bx=int(x)-1+ox;bz=int(z)-1+oz
                if bx<2 or bz<2 or bx+w>N-2 or bz+dd>N-2:continue
                if not clear(bx,bz,w,dd) or clash(bx,bz,w,dd) or excluded(bx,bz,w,dd):continue
                placed.append((bx,bz,w,dd))
                out.append({'x':bx,'z':bz,'w':w,'d':dd,'floors':2,'st':0,'type':ty,'door':bx+(w>>1),'wall':rnd.choice(WP),'roof':rnd.choice(RP),'seed':rnd.randrange(1000000),'island':True,'nm':fixname(nm)})
                named.append((nm,'yeni',r));return
    named.append((nm,'YER YOK',0))
for e in poi['elements']:
    t=e['tags'];nm=t.get('name')
    kind=t.get('amenity') or t.get('tourism')
    if not nm or kind not in NM:continue
    if e['type']=='way' and False:continue
    c=e.get('center') or e;x,z=ll(c['lat'],c['lon'])
    nameit(nm,NM[kind],x,z)
for e in poi['elements']:
    t=e['tags'];nm=t.get('name','')
    if e['type']=='way' and t.get('amenity')=='place_of_worship' and nm and not any(n[0]==nm for n in named):
        c=e.get('center');x,z=ll(c['lat'],c['lon']);nameit(nm,'ofis',x,z)
for nm,ty,x,z in EXTRA:
    nameit(nm,ty,x,z)
for n in named:print('AD',*n)
# orman bolgesi: kiyidan >=4 hucre, bina/yoldan >=3 hucre
bd=set()
for b in out:
    for j in range(b['z']-3,b['z']+b['d']+3):
        for i in range(b['x']-3,b['x']+b['w']+3):bd.add((i,j))
for (i,j) in list(road):
    for b in range(-2,3):
        for a in range(-2,3):bd.add((i+a,j+b))
rows=[]
for j in range(N):
    r=''
    for i in range(N):
        r+='0' if not land[j][i] else '2' if (cd[j][i]>=5 and (i,j) not in bd and not (i>px-26 and abs(j-pz)<18)) else '1'
    rows.append(r)
rle=[]
for j in range(N):
    i=0
    while i<N:
        ty=terr.get((i,j))
        if ty is None or (i,j) in set():i+=1;continue
        l=1
        while i+l<N and terr.get((i+l,j))==ty:l+=1
        rle.append([j,i,l,ty]);i+=l
js='// Burgazada kara maskesi (0 deniz, 1 kara, 2 orman), 192x192, 1 hucre = 1 m (~10.5 m gercek). tools/osm2isle.py uretir.\n// Kaynak: (c) OpenStreetMap contributors, ODbL (kiyi cizgisi, binalar, yollar, iskeleler).\n'
js+='const ISLM=['+', '.join('"'+r+'"' for r in rows)+'];\n'
js+='// Ada parametreleri: pz ana iskele (Vapur iskelesi) z, jz ikinci iskele z, pc baslangic/kamp noktasi, fl Bayraktepe bayragi\nconst ISLP={pz:%d,jz:%d,pc:[%d,%d],fl:[%d,%d]};\n'%(pz,jz,pc[0],pc[1],FL[0],FL[1])
js+='// Varsayilan bina ve zemin (MAPOV[ada] varsa o kullanilir)\nconst ISLO={b:[\n'+',\n'.join(json.dumps(b,ensure_ascii=False) for b in out)+'\n],t:'+json.dumps(rle)+'};\n'
tail=open(os.path.join(HERE,'isle_tail.js'),encoding='utf8').read()
open(os.path.join(HERE,'..','isle.js'),'w',encoding='utf8').write(js+tail)
print('bina',len(out),'adli',sum(1 for b in out if b['nm']),'orman hucre',sum(r.count('2') for r in rows),'arazi',len(rle))