# Burgazada OSM -> mapov.js (ada bolgesi). Kullanim: python tools/osm2mapov.py tools/burgaz_osm.json
# Veri (c) OpenStreetMap contributors, ODbL. Gercek olcek ~1:16: bina ayak izleri 5 hucrelik bloklara kumelenir.
import json,math,re,sys,os
HERE=os.path.dirname(os.path.abspath(__file__))
d=json.load(open(sys.argv[1],encoding='utf8'))
src=open(os.path.join(HERE,'..','isle.js'),encoding='utf8').read()
ISLM=re.findall(r'"([012]{104})"',src.split('const ISLM=')[1].split('];')[0]);N=104
assert len(ISLM)==N
LAT0,LON0=40.88,29.0667
def pr(p):return ((p['lon']-LON0)*111320*math.cos(math.radians(LAT0)),-(p['lat']-LAT0)*110574)
coast=[e for e in d['elements'] if e['tags'].get('natural')=='coastline']
isl=max(coast,key=lambda e:len(e['geometry']) if min(p['lon'] for p in e['geometry'])<29.06 else 0)
poly=[pr(p) for p in isl['geometry']]
xs=[p[0] for p in poly];zs=[p[1] for p in poly]
W=max(xs)-min(xs);H=max(zs)-min(zs)
li=[i for j in range(N) for i in range(N) if ISLM[j][i]!='0'];lj=[j for j in range(N) for i in range(N) if ISLM[j][i]!='0']
cw=max(li)-min(li)+1;ch=max(lj)-min(lj)+1
print('real m',round(W),round(H),'cells',cw,ch,'scale x',round(W/cw,2),'z',round(H/ch,2))
# ---- hizalama: OSM kiyi cokgenini ISLM kara maskesine oturt (ayni olcek, merkezler ustuste) ----
S=max(W/cw,H/ch)
ci=(min(li)+max(li)+1)/2;cj=(min(lj)+max(lj)+1)/2
mxc=(min(xs)+max(xs))/2;mzc=(min(zs)+max(zs))/2
def cell(x,z):return ((x-mxc)/S+ci,(z-mzc)/S+cj)
def inpoly(px,pz,pg):
    c=False;n=len(pg);j=n-1
    for i in range(n):
        xi,zi=pg[i];xj,zj=pg[j]
        if (zi>pz)!=(zj>pz) and px<(xj-xi)*(pz-zi)/(zj-zi)+xi:c=not c
        j=i
    return c
cp=[cell(*p) for p in poly]
inter=uni=0
for j in range(N):
    for i in range(N):
        a=inpoly(i+.5,j+.5,cp);b=ISLM[j][i]!='0'
        inter+=a and b;uni+=a or b
print('olcek m/hucre',round(S,1),'IoU kara',round(inter/uni,3))
land=lambda i,j:0<=i<N and 0<=j<N and ISLM[j][i]!='0'
# ---- bina bloklari ----
def area(pg):
    a=0
    for k in range(len(pg)):
        x1,z1=pg[k];x2,z2=pg[(k+1)%len(pg)];a+=x1*z2-x2*z1
    return abs(a)/2
TYPE={'retail':'market','commercial':'market','supermarket':'market','kiosk':'market','office':'ofis','hotel':'ofis','school':'ofis','public':'ofis','civic':'ofis','government':'ofis','church':'ofis','mosque':'ofis','industrial':'depo','warehouse':'depo','garage':'depo','garages':'depo','hangar':'depo'}
P=4;blocks={}
for e in d['elements']:
    t=e['tags']
    if 'building' not in t:continue
    pg=[pr(p) for p in e['geometry']]
    if len(pg)<3:continue
    a=area(pg);cx=sum(p[0] for p in pg)/len(pg);cz=sum(p[1] for p in pg)/len(pg)
    ux,uz=cell(cx,cz)
    if not land(int(ux),int(uz)):continue
    try:lv=float(t.get('building:levels') or (float(t['height'])/3 if 'height' in t else 2))
    except:lv=2
    b=blocks.setdefault((int(ux)//P,int(uz)//P),{'a':0,'n':0,'lv':0,'ty':{}})
    b['a']+=a;b['n']+=1;b['lv']+=lv*a;ty=TYPE.get(t['building'],'ev');b['ty'][ty]=b['ty'].get(ty,0)+a
# ---- yollar / patikalar / kumsal -> arazi ----
RD={'residential':1,'tertiary':1,'service':1,'unclassified':1,'living_street':1,'pedestrian':2,'footway':3,'track':3,'path':3,'steps':3}
terr={}
def stamp(i,j,ty,w):
    for b in range(w):
        for a in range(w):
            x=i+a-(w-1)//2;y=j+b-(w-1)//2
            if land(x,y) and ISLM[y][x]!='2' or (land(x,y) and ty==3):terr[(x,y)]=ty
for e in d['elements']:
    t=e['tags'];hw=t.get('highway')
    if hw in RD:
        ty=RD[hw];w=2 if ty==1 else 1
        g=[cell(*pr(p)) for p in e['geometry']]
        for k in range(len(g)-1):
            (x1,z1),(x2,z2)=g[k],g[k+1];n=max(1,int(math.hypot(x2-x1,z2-z1)*3))
            for q in range(n+1):stamp(int(x1+(x2-x1)*q/n),int(z1+(z2-z1)*q/n),ty,w)
    elif t.get('natural')=='beach':
        for p in e['geometry']:
            x,z=cell(*pr(p))
            if land(int(x),int(z)):terr[(int(x),int(z))]=5
road={k for k,v in terr.items() if v in(1,2)}
# ---- yerlestirme ----
rowsE=[i for i in range(N) if land(i,58)];px=max(rowsE)-1
def excluded(x,z,w,d):
    if x+w>px-19 and z<68 and z+d>48:return True
    for (cx,cz,r) in((52,73,9),(42.5,68,6)):
        if x-r<cx<x+w+r and z-r<cz<z+d+r and math.hypot(max(x-cx,0,cx-x-w),max(z-cz,0,cz-z-d))<r:return True
    return False
import random
rnd=random.Random(30901938)
WP=['#9a9080','#8f7c68','#858c86','#a39580','#767f78','#92735f','#9d988a','#d9c9a8','#c9a37a','#9fb7c4','#d6a89a','#e6e0d2','#b9c79a','#c7b08a','#a8b4c9','#d8b46a']
RP=['#5f5c56','#6a645a','#57524c','#6c6155','#a14630','#8c3b2a','#b25a38','#9a4a34']
placed=[];out=[]
def clash(x,z,w,d):
    for q in placed:
        if x<q[0]+q[2]+1 and q[0]<x+w+1 and z<q[1]+q[3]+1 and q[1]<z+d+1:return True
    return False
for (bi,bj),b in sorted(blocks.items(),key=lambda kv:-kv[1]['a']):
    A=b['a'];w,dd=(5,4) if A>5000 else (4,4) if A>1500 else (4,3) if A>500 else (3,3)
    w=min(w,3);dd=min(dd,3)
    fl=max(1,min(4,round(b['lv']/A))) if A>0 else 1
    if b['n']>=10:fl=max(fl,2)
    ty=max(b['ty'],key=b['ty'].get)
    ok=None
    for oz in(0,1):
        for ox in(0,1):
            x=bi*P+ox;z=bj*P+oz
            if x<1 or z<1 or x+w>N-1 or z+dd>N-1:continue
            if not all(land(i,j) for j in range(z,z+dd+1) for i in range(x,x+w)):continue
            if excluded(x,z,w,dd) or clash(x,z,w,dd):continue
            ok=(x,z);break
        if ok:break
    if not ok:continue
    x,z=ok;placed.append((x,z,w,dd))
    out.append({'x':x,'z':z,'w':w,'d':dd,'floors':fl,'st':0,'type':ty,'door':x+(w>>1),'wall':rnd.choice(WP),'roof':rnd.choice(RP),'seed':rnd.randrange(1000000),'island':True,'nm':None})
print('blok',len(blocks),'yerlesen bina',len(out),'yol hucresi',len(road),'arazi hucresi',len(terr))
# ---- ada bolge anahtari ----
def mb(a):
    a&=0xffffffff
    def f():
        nonlocal a
        a=(a+0x6D2B79F5)&0xffffffff;t=((a^(a>>15))*(1|a))&0xffffffff;t=((t+((t^(t>>7))*(61|t)&0xffffffff))&0xffffffff)^t
        return (((t^(t>>14))&0xffffffff))/4294967296
    return f
R=mb(30901938+17);sk=(1+int(R()*2))*4+1+int(R()*2);key=sk-1
print('baslangic bolge',sk,'ada bolge anahtari',key)
rle=[]
for j in range(N):
    i=0
    while i<N:
        ty=terr.get((i,j))
        if ty is None:i+=1;continue
        l=1
        while i+l<N and terr.get((i+l,j))==ty:l+=1
        rle.append([j,i,l,ty]);i+=l
js='// El yapimi harita verisi (Burgazada, OpenStreetMap verisinden: (c) OpenStreetMap contributors, ODbL). tools/osm2mapov.py uretir; duzenleyici de acip duzeltebilir.\n// Bicim: window.MAPOV = { "<bolge no>": { b:[binalar], n:[agac/kaya], k:[toplanabilir], p:[goller], c:[kamplar], t:[[satir,sutun,uzunluk,zemin]] } }\nwindow.MAPOV={\n "%d":{\n  b:[\n%s\n  ],\n  n:[],\n  k:[],\n  p:[],\n  c:[],\n  t:%s\n }\n};\n'%(key,',\n'.join('   '+json.dumps(b,ensure_ascii=False) for b in out),json.dumps(rle))
js+="// Test: oyunu ?harita=yerel ile acinca duzenleyicinin tarayiciya kaydettigi harita kullanilir.\n(function(){try{if(/[?&]harita=yerel/.test(location.search)){var o=JSON.parse(localStorage.getItem('mz_mapov')||'null');if(o)window.MAPOV=o}}catch(e){}})();\n"
open(os.path.join(HERE,'..','mapov.js'),'w',encoding='utf8').write(js)