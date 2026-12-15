// ===== Kamplar: harita düzenleyicide "Kamp ekle" ile konan, 5 seviyeli kamp çeşitleri =====
// Veri: MAPOV[bölge].c = [[kampTürü, x, z, yaw], ...]. Düzenleyici (harita.html) ve oyun aynı yerleşimi (campLayout) kullanır.
// k: 'f' zararsız (hayatta kalanlar), 'n' silahlı nöbetçi (yaklaşırsan uyarır, yaklaşmaya devam edersen saldırır), 'h' düşman (görünce saldırır)
const CAMPK={f:['Zararsız','#5fc45a'],n:['Silahlı nöbetçi','#e6c34a'],h:['Düşman','#e0483a']};
const CAMPD={
 tek:{lv:1,k:'f',r:5,n:'Tek Çadır',d:'Yalnız bir gezginin çadırı, küçük ateş, bir kasa.',f:b=>{b.tent(-1.5,.2,.4,1);b.fire(1.7,.5);b.logs(1.7,.5);b.crate(.3,-2.2,.2)}},
 avci:{lv:1,k:'f',r:5.5,n:'Avcı Sığınağı',d:'Çardak, kurutma askısı ve bir avcı.',f:b=>{b.lean(-1.3,-.7,.3);b.fire(1.8,.9);b.rack(.1,2.5,0);b.crate(2.4,-1.7,.5);b.npc(-.3,1.2,'hunter')}},
 gezgin:{lv:2,k:'f',r:7.5,n:'Gezgin Kampı',d:'İki çadır, ateş başı, iki kasa. Zararsız.',f:b=>{b.tent(-3.2,-1.6,.3,0);b.tent(2.9,-2.3,-.4,1);b.fire(0,1.2);b.logs(0,1.2);b.crate(-1.8,3.3,.3);b.crate(4.3,.8,1.2);b.npc(-.9,2.6,'surv')}},
 pusu:{lv:3,k:'h',r:9,n:'Haydut Pususu',d:'Gizlenmiş dört haydut, ikisi silahlı. Yaklaşırsan saldırırlar. Çadırın arkasındaki sandıkta özel bir silah var.',f:b=>{b.tent(-3.3,-2.2,.5,2);b.tent(3.1,-2.7,-.3,2);b.fire(0,.7);b.barr(0,-5,0,5);b.crate(-1.4,-3.9,.2,{__tool:'alevAtar'});b.crate(1.6,-4.2,-.3);b.barrel(4.6,1.6);b.tires(-4.8,1);b.npc(-2.2,3,'raider');b.npc(2.6,2.6,'raider');b.npc(-5,.4,'raider',1);b.npc(5.2,.8,'raider',1)}},
 surv:{lv:3,k:'f',r:11,n:'Hayatta Kalan Kampı',d:'Çitle çevrili küçük kamp: üç çadır, ortak ateş, kasalar.',f:b=>{b.fence(9,.5);b.tent(-4.6,-3.5,.3,0);b.tent(4.7,-3,-.4,1);b.tent(-.3,-6,3.3,2);b.fire(0,.3);b.logs(0,.3);b.crate(-3,3.3,.4);b.crate(3.3,3.6,-.4);b.barrel(6.2,2);b.barrel(-6.2,1.4);b.npc(-1.6,1.8,'surv');b.npc(1.9,1.6,'surv');b.npc(0,-2.4,'surv')}},
 nobet:{lv:3,k:'n',r:10,n:'Nöbetçi Kampı',d:'Kum torbası siper, gözetleme kulesi, iki silahlı nöbetçi.',f:b=>{b.sandbag(-3.7,5,0,5.2);b.sandbag(3.9,5,0,4.6);b.tower(-6,-3,.5);b.btent(-.5,-3.6,0,0);b.fire(3.8,-1.2);b.logs(3.8,-1.2);b.crate(-3,-.4,.3);b.crate(6,-3.2,-.4);b.npc(-2.6,3.2,'guard',1);b.npc(2.9,3.4,'guard')}},
 hurda:{lv:3,k:'f',r:9.5,n:'Hurdacı Kampı',d:'Varil, lastik, hurda yığını. Takasçı bir hurdacı.',f:b=>{b.tent(-3.8,-2.8,.4,1);b.lean(3.9,-2.6,-.3);b.barrel(-6,1);b.barrel(-5.2,2.1);b.barrel(5.9,.6);b.barrel(6.4,2);b.tires(-1.6,4.6);b.tires(1.8,4.9);b.bag(0,-4.4);b.bag(.9,-4.8);b.crate(-1.6,-1.2,.3);b.crate(2.6,.5,-.2);b.crate(.6,2.4,.8);b.rack(0,-6.4,0);b.fire(0,.2);b.npc(-1.2,1.2,'trader')}},
 karakol:{lv:4,k:'h',r:14.5,n:'Yağmacı Karakolu',d:'Çit, kule, dört silahlı yağmacı. Geçişe izin vermezler.',f:b=>{b.fence(12,.45);b.tower(-8.3,-8.3,.6);b.tower(8.3,-8.3,-.6);b.btent(0,-6,0,3);b.tent(-6.3,-1.6,.2,2);b.tent(6.4,-1.2,-.2,2);b.fire(0,2.8);b.logs(0,2.8);b.crate(-3.4,-2.8,.3);b.crate(3.8,-3.1,-.3);b.crate(-7.5,4.4,.5);b.barrel(7.3,4.6);b.tires(-8.4,.9);b.flag(5.2,6.4,3);b.npc(-2.6,4.8,'raider');b.npc(3,5.4,'raider');b.npc(-4.4,.3,'raider',1);b.npc(4.9,1.8,'raider',1)}},
 koy:{lv:4,k:'f',r:15,n:'Büyük Kamp',d:'Beş çadır, ortak ateş, sebze kasaları, dört hayatta kalan.',f:b=>{b.fence(12.5,.5);b.ring(7.2,5,.6,(x,z,a)=>b.tent(x,z,-a,Math.abs(Math.round(a*7))%3));b.fire(0,0);b.logs(0,0);b.rack(-2.5,-3.5,.4);b.lean(3,-3.8,0);b.crate(-2.9,3.1,.3);b.crate(3.1,3.4,-.4);b.crate(.4,-2.2,.9);b.flag(-5.2,10,0);b.npc(-1.4,1.4,'surv');b.npc(1.6,1.2,'surv');b.npc(.2,-1.8,'surv');b.npc(-4,5.6,'surv')}},
 devriye:{lv:4,k:'n',r:13,n:'Silahlı Devriye Kampı',d:'Kum torbası halka, iki kule, dört silahlı nöbetçi.',f:b=>{b.sbring(9.4,.45);b.tower(-6.3,-6.3,.5);b.tower(6.3,-6.3,-.5);b.btent(-3.8,-1.5,.15,0);b.btent(3.8,-1.8,-.15,0);b.fire(0,3);b.logs(0,3);b.crate(-1.6,-5.4,.2);b.crate(1.9,-5.7,-.3);b.crate(0,-2.4,0);b.tires(-7.2,3.6);b.npc(-2.8,6,'guard',1);b.npc(3,6.2,'guard',1);b.npc(-5,1.8,'guard');b.npc(5.2,1.4,'guard')}},
 kale:{lv:5,k:'h',r:19,n:'Kale Kamp',d:'Kalın çit, iki kule, geniş bir karargâh, altı silahlı haydut. En iyi ganimet.',f:b=>{b.fence(16,.32);b.tower(-4.6,15.2,0);b.tower(4.6,15.2,0);b.flag(-7,16.4,0);b.flag(7,16.4,3);b.btent(0,-9.5,0,3);b.ring(9,4,.8,(x,z,a)=>b.tent(x,z,-a,Math.abs(Math.round(a*5))%3));b.fire(0,1.4);b.logs(0,1.4);b.crate(-3.8,-6.4,.2);b.crate(3.6,-6.8,-.2);b.crate(-12,2,.5);b.crate(12.2,3,-.5);b.crate(0,-12.8,0);b.barrel(-11,-5.4);b.barrel(11.3,-5.2);b.tires(9,10.5);b.npc(-3,7,'raider',1);b.npc(3.4,7.2,'raider',1);b.npc(-8.4,11,'raider',1);b.npc(0,-5.2,'raider');b.npc(-6.4,-1.6,'raider');b.npc(6.8,-1.4,'raider')}},
 asker:{lv:5,k:'h',r:19.5,n:'Askeri Üs',d:'Kum torbası halka, kuleler, üç karargâh çadırı, sekiz silahlı asker.',f:b=>{b.sbring(15.4,.34);b.tower(-9.5,-9.5,.5);b.tower(9.5,-9.5,-.5);b.tower(-6.4,13.4,0);b.tower(6.4,13.4,0);b.btent(-8.2,-3,.15,0);b.btent(8.2,-2.6,-.15,0);b.btent(0,-9,0,0);b.flag(0,10,0);b.fire(0,2);b.logs(0,2);b.crate(-4,-5.5,.2);b.crate(4.4,-5.2,-.2);b.crate(-12.6,2.6,.5);b.crate(12.8,3.2,-.5);b.crate(0,-13,0);b.barrel(-11.4,-8);b.barrel(11.7,-8.4);b.tires(-1.5,8);b.npc(-3.2,6.4,'soldier',1);b.npc(3.4,6.6,'soldier',1);b.npc(-7.6,.6,'soldier',1);b.npc(7.9,1,'soldier',1);b.npc(-10.5,-6,'soldier',1);b.npc(10.6,-6.4,'soldier',1);b.npc(-1.8,-2,'soldier');b.npc(2.1,-2.3,'soldier')}},
 sehir:{lv:5,k:'f',r:19.5,n:'Sığınak Kasabası',d:'Yedi çadır, üç ateş, bayrak, çit. On kişilik zararsız bir topluluk.',f:b=>{b.fence(16.5,.34);b.flag(-6.5,16.8,0);b.flag(6.5,16.8,1);b.ring(11,7,.5,(x,z,a)=>b.tent(x,z,-a,Math.abs(Math.round(a*5))%3));b.fire(0,0);b.logs(0,0);b.fire(-5.4,4.4);b.logs(-5.4,4.4);b.fire(5.4,4.4);b.logs(5.4,4.4);b.lean(-5,-3.6,.2);b.lean(5.2,-3.6,-.2);b.rack(0,-5.4,0);b.crate(-2.8,-1.2,.3);b.crate(2.9,-1.4,-.3);b.crate(0,7,.1);b.crate(-8,1.4,.6);b.crate(8.2,1.2,-.6);b.npc(-1.6,1.6,'surv');b.npc(1.8,1.4,'surv');b.npc(-6.4,5.8,'surv');b.npc(6.6,5.6,'surv');b.npc(-3.8,-2.6,'trader');b.npc(0,-3.2,'surv')}}
};
const CAMPSZ={tent:[2.8,2.6],cfire:[1.2,1.2],barr:[5,.4],sandbag:[5,.7],tower:[1.9,1.9],btent:[4.4,3.2],lean:[2.8,2],rack:[2.3,.5],logs:[2.9,2.9],crate:[.7,.7],barrel:[.55,.55],tires:[.6,.6],bag:[.5,.4],flag:[.3,.3]};
const CAMPOUT={ // kıyafet
 surv:{id:'cs',n:'Hayatta Kalan',ic:'#6a5a3a',jk:'#6a5a3a',pa:'#3e4452',boot:'#2a2220',belt:'#8a6a2a',hat:'#5a4a30',hatT:'cap'},
 hunter:{id:'cv',n:'Avcı',ic:'#4a5a34',jk:'#4a5a34',pa:'#5a4a36',boot:'#2a2018',belt:'#7a5a2a',hat:'#3e4a2c',hatT:'cap'},
 trader:{id:'ct',n:'Hurdacı',ic:'#7a4a2a',jk:'#7a4a2a',pa:'#3a3a40',boot:'#2a2220',belt:'#c8a23a',hat:'#5a3a22',hatT:'cap'},
 raider:{id:'cr',n:'Haydut',ic:'#3a2a26',jk:'#3a2a26',pa:'#26262a',boot:'#141212',belt:'#a83a2a',hat:'#2a1c1a',hatT:'cap'},
 guard:{id:'cg',n:'Nöbetçi',ic:'#4a5a3a',jk:'#4a5a3a',pa:'#3a4630',boot:'#1c1a14',belt:'#8a6a2a',hat:'#38442c',hatT:'cap'},
 soldier:{id:'cx',n:'Asker',ic:'#55603f',jk:'#55603f',pa:'#464f35',boot:'#16140f',belt:'#2a2a24',hat:'#3d4630',hatT:'cap'}};
const CAMPNM={surv:'Hayatta Kalan',hunter:'Avcı',trader:'Hurdacı',raider:'Haydut',guard:'Nöbetçi',soldier:'Asker'};
const CAMPLOOT=[
 [{konserve:1},{su:1,kumas:1},{civi:2,kumas:1}],
 [{konserve:1,su:1},{kumas:2,civi:2},{bandaj:1,su:1}],
 [{konserve:2,bandaj:1},{mermi:3,civi:3},{su:2,kumas:2,pil:1}],
 [{konserve:2,bandaj:2,mermi:4},{sarjor:1,pil:1,civi:3},{su:2,konserve:2,fener:1}],
 [{sarjor:2,mermi:6,bandaj:3},{konserve:2,bandaj:2,pil:2},{konserve:3,su:3,bandaj:3,pil:2}]];
const CAMPMELEE=['sopa','levye','beysbol','mizrak','demirBalta'];
let CAMPG=[],CAMPC=[]; // CAMPC: zombi girmeyen kamp merkezleri {x,z,r}
function campList(k){const o=typeof MAPOV!=='undefined'&&MAPOV&&MAPOV[k];return(o&&o.c)||null}
function inCampOV(k,x,z,m){const l=campList(k);if(!l)return false;for(const c of l){const D=CAMPD[c[0]];if(D&&Math.hypot(x-c[1],z-c[2])<D.r+(m||0))return true}return false}
// Bir kampın yerleşimini (kamp merkezine göre, yaw kadar döndürülmüş) üretir: {P:parçalar, G:nöbetçiler, K:ganimet kasaları}
function campLayout(cid,ya){
 const D=CAMPD[cid];if(!D)return null;ya=ya||0;
 const P=[],G=[],K=[],C=Math.cos(ya),S=Math.sin(ya);let ci=0;
 const add=(a,t,x,z,yw,o)=>{a.push(Object.assign({t,x:x*C+z*S,z:-x*S+z*C,yaw:(yw||0)+ya},o))};
 const b={
  tent:(x,z,yw,c)=>add(P,'tent',x,z,yw,{c:c|0,fall:0}),fire:(x,z)=>add(P,'cfire',x,z,0),logs:(x,z)=>add(P,'logs',x,z,.4),
  barr:(x,z,yw,len)=>add(P,'barr',x,z,yw,{len}),sandbag:(x,z,yw,len)=>add(P,'sandbag',x,z,yw,{len}),tower:(x,z,yw)=>add(P,'tower',x,z,yw),
  btent:(x,z,yw,c)=>add(P,'btent',x,z,yw,{c}),lean:(x,z,yw)=>add(P,'lean',x,z,yw),rack:(x,z,yw)=>add(P,'rack',x,z,yw),flag:(x,z,c)=>add(P,'flag',x,z,0,{c}),
  barrel:(x,z)=>add(P,'barrel',x,z,0),tires:(x,z)=>add(P,'tires',x,z,0),bag:(x,z)=>add(P,'bag',x,z,0),
  crate:(x,z,yw,o)=>{add(P,'crate',x,z,yw);add(K,'crate',x,z,0,{i:ci++,o})},
  npc:(x,z,who,gun)=>add(G,'npc',x,z,0,{who,gun:gun?1:0}),
  ring:(rad,n,a0,fn)=>{for(let i=0;i<n;i++){const a=a0+i*6.2832/n;fn(Math.cos(a)*rad,Math.sin(a)*rad,a)}},
  fence:(rad,gap)=>seg('barr',rad,gap,4.7),sbring:(rad,gap)=>seg('sandbag',rad,gap,3.6)};
 function seg(t,rad,gap,stepL){const n=Math.max(8,Math.round(6.2832*rad/stepL)),len=6.2832*rad/n*.98;for(let i=0;i<n;i++){const a=i*6.2832/n+3.1416/n;let d=Math.abs(((a-1.5708)%6.2832+9.4248)%6.2832-3.1416);if(d>3.1416)d=6.2832-d;if(Math.abs(Math.atan2(Math.sin(a-1.5708),Math.cos(a-1.5708)))<gap)continue;add(P,t,Math.cos(a)*rad,Math.sin(a)*rad,a-1.5708,{len})}}
 D.f(b);return{P,G,K,r:D.r}}
// Oyuna yerleştirme (genRegion içinden, placeProps'tan sonra)
// harita düzenleyicideki NPC'ler: MAPOV[k].u = [[x,z,yaw,ad,"cümle|cümle",görünüm]] -> dokununca konuşan kamp-tipi NPC (CAPT)
function placeUNPC(sp){
 const o=typeof MAPOV!=='undefined'&&MAPOV&&MAPOV[sp.k],U=o&&o.u;if(!U)return;
 const SK=['#d8a47e','#c89878','#b98a68'],HR=['#2a2018','#5a3a22','#8a8a90','#3a2a22'];
 U.forEach((u,n)=>{const [x,z,yw,nm,tx,oc,qs]=u,jo=CAMPJ[oc]?oc:'cem';if(x<1||z<1||x>N-1||z>N-1)return;
  CAPT.push({x,z,y:0,fx:Math.sin(yw||0),fz:Math.cos(yw||0),walk:0,mv:0,camp:1,id:'u'+n,nm:(nm||'').toUpperCase()||'YABANCI',ln:String(tx||'').split('|').filter(Boolean),qst:qs||null,
   look:{g:(jo==='hat'||jo==='zey')?'f':'m',job:1,jobObj:CAMPJ[jo],ck:jo,skin:H(SK[n%3]),hair:H(HR[n%4]),si:1,hi:n%4,nohat:true}})})}
function placeLoots(sp){const o=typeof MAPOV!=='undefined'&&MAPOV&&MAPOV[sp.k];if(o&&o.l)for(const l of o.l)lootables.push({x:l[0],z:l[1],kind:'crate',full:true,r:1.3,name:l[2],cont0:l[3],cont:JSON.parse(JSON.stringify(l[3])),once:1,keep:1})} // harita düzenleyici dışı özel sandıklar (kamplardan sonra eklenir: eski kayıtlardaki sandık sırası bozulmasın)
function placeCamps(sp){
 placeUNPC(sp);CAMPG=[];CAMPC=[];const L=campList(sp.k);if(!L)return;
 for(const c of L){const cid=c[0],cx=c[1],cz=c[2],D=CAMPD[cid];if(!D)continue;if(D.k!=='h')CAMPC.push({x:cx,z:cz,r:D.r});const Ly=campLayout(cid,c[3]||0),lv=D.lv,g={id:cid,i:L.indexOf(c),lv,k:D.k,al:0,list:[]};
  const ok=(x,z)=>x>1&&z>1&&x<N-1&&z<N-1&&!isSea(x,z)&&T[id(Math.floor(x),Math.floor(z))]!==4&&!(typeof BI!=='undefined'&&BI[id(Math.floor(x),Math.floor(z))]>=0);
  for(const p of Ly.P){const x=cx+p.x,z=cz+p.z;if(!ok(x,z))continue;const q={t:p.t,x,z,yaw:p.yaw};if(p.c!=null)q.c=p.c;if(p.len)q.len=p.len;q.fall=0;props.push(q);
   const t=p.t,yw=p.yaw+1.5708;
   if(t==='tent')markRect(x-1.4,z-1.3,x+1.4,z+1.3,1.6,1);
   else if(t==='cfire')markRect(x-.6,z-.6,x+.6,z+.6,.5,1);
   else if(t==='barr')markOBB(x,z,p.len,.3,yw,1.4,1);
   else if(t==='sandbag')markOBB(x,z,p.len,.55,yw,.9,1);
   else if(t==='tower')markRect(x-.95,z-.95,x+.95,z+.95,3.4,1);
   else if(t==='btent')markOBB(x,z,4.4,3.2,yw,2.2,1);
   else if(t==='lean')markOBB(x,z,2.6,1.8,yw,1.5,1);
   else if(t==='rack')markOBB(x,z,2.3,.4,yw,1.4,1);
   else if(t==='crate'||t==='barrel'||t==='tires'||t==='bag')markRect(x-.3,z-.3,x+.3,z+.3,.7,1)}
  for(const k of Ly.K){const x=cx+k.x,z=cz+k.z;if(!ok(x,z))continue;const co=Object.assign(JSON.parse(JSON.stringify(CAMPLOOT[lv-1][k.i%3])),k.o||{});
   lootables.push({x,z,kind:'crate',full:true,r:1.2,name:D.k==='f'?'Kamp Kasası':'Yağmacı Kasası',cont0:co,cont:JSON.parse(JSON.stringify(co)),once:1,keep:1})}
  for(const n of Ly.G){const x=cx+n.x,z=cz+n.z;if(!ok(x,z))continue;const gun=n.gun?1:0;
   CAMPG.push({x,z,g,nm:CAMPNM[n.who]||'Kampçı',out:CAMPOUT[n.who],gun,tool:gun?'tabanca':CAMPMELEE[Math.min(4,lv-1+(n.who==='raider'||n.who==='soldier'?1:0))],hp:Math.round(8+lv*5+(gun?3:0)),dmg:Math.round(4+lv*2.3),lr:D.r+3,xp:Math.round(20+lv*14),
    drop:D.k==='f'?{konserve:1,su:1,bandaj:1}:{konserve:2,su:1,bandaj:1+(lv>2?1:0),mermi:gun?2+lv:0,kumas:2},sp:0})}}}
// ---- Mesh'ler (nature.js buildProps içinden çağrılır; mb yerel koordinatta, yaw uygulanmış) ----
const CAMPMESH={
 bflag(mb){ // Bayraktepe: iki direkte buyuk Turk bayragi (6x4 m, iki yuzlu)
  const red=H('#d8281e'),red2=H('#b8200f'),wh=H('#f2eee6'),st=H('#5a5d62'),cy=3.7;
  for(const s of[-1,1]){mb.box(s*3.2-.09,0,-.09,s*3.2+.09,6.1,.09,st,{ao:.7});mb.box(s*3.2-.2,0,-.2,s*3.2+.2,.4,.2,H('#6a6a64'),{ao:.7})}
  mb.box(-3.1,cy-2,-.035,3.1,cy+2,.035,red,{ao:.6});mb.box(-3.1,cy-2,-.035,3.1,cy-1.92,.035,red2);
  const ox=-1.1,or=1.2,ix=-.78,ir=.97,g=.17;
  for(let y=-or;y<=or;y+=g)for(let x=ox-or;x<=ox+or;x+=g){const px=x+g/2,py=y+g/2;if(Math.hypot(px-ox,py)<=or&&Math.hypot(px-ix,py)>ir){for(const z of[.035,-.075])mb.box(x,cy+y,z,x+g,cy+y+g,z+.04,wh)}}
  const sx=1.05,sr=.62,pts=[];for(let k=0;k<5;k++){const a=Math.PI/2+k*Math.PI*2/5;pts.push([Math.cos(a)*sr,Math.sin(a)*sr])}
  const inStar=(px,py)=>{const q=[];for(let k=0;k<5;k++){const a=Math.PI/2+k*Math.PI*2/5;q.push([Math.cos(a)*sr,Math.sin(a)*sr]);const b=a+Math.PI/5;q.push([Math.cos(b)*sr*.382,Math.sin(b)*sr*.382])}let c=false;for(let i=0,j=q.length-1;i<q.length;j=i++){if((q[i][1]>py)!==(q[j][1]>py)&&px<(q[j][0]-q[i][0])*(py-q[i][1])/(q[j][1]-q[i][1])+q[i][0])c=!c}return c};
  const sg=.11;for(let y=-sr;y<=sr;y+=sg)for(let x=-sr;x<=sr;x+=sg)if(inStar(x+sg/2,y+sg/2)){for(const z of[.035,-.075])mb.box(sx+x,cy+y,z,sx+x+sg,cy+y+sg,z+.04,wh)}},
 jetty(mb){const a=H('#6a5238'),b=H('#7a6244'),d=H('#3a2c1c'),r=H('#8a7a5a');for(let x=0,k=0;x<13.4;x+=.6,k++)mb.box(x,-.04,-1.15,x+.57,.12,1.15,k%2?a:b,{ao:.7});
  for(let x=.3;x<13.4;x+=2.4)for(const s of[-1,1])mb.box(x,-1.3,s*1.1-.07,x+.15,.75,s*1.1+.07,d);for(const s of[-1,1])mb.box(0,.7,s*1.1-.03,13.4,.76,s*1.1+.03,r);
  for(const x of[.2,6.8,13.1])mb.cyl('y',x,.12,0,.12,.34,6,H('#2a2a2a'),H('#2a2a2a'))},
 sandbag(mb,p){const L=p.len/2,a=H('#8c8266'),b=H('#7a7056'),c=H('#6a634a');for(let x=-L,k=0;x<L-.1;x+=.56,k++){mb.box(x,0,-.26,x+.52,.24,.26,k%2?a:b,{ao:.7})}for(let x=-L+.28,k=0;x<L-.4;x+=.56,k++){mb.box(x,.24,-.22,x+.52,.48,.22,k%2?b:c,{ao:.7})}for(let x=-L+.56,k=0;x<L-.8;x+=.56,k++){mb.box(x,.48,-.18,x+.5,.7,.18,k%2?a:c,{ao:.7})}},
 tower(mb){const w=H('#5a4630'),w2=H('#7a6444'),d=H('#3a2c1c');for(const sx of[-1,1])for(const sz of[-1,1]){mb.box(sx*.8-.08,0,sz*.8-.08,sx*.8+.08,4.1,sz*.8+.08,w)}
  for(const sx of[-1,1]){mb.box(sx*.8-.03,.9,-.8,sx*.8+.03,1.0,.8,w2);mb.box(sx*.8-.03,2.0,-.8,sx*.8+.03,2.1,.8,w2)}for(const sz of[-1,1]){mb.box(-.8,.9,sz*.8-.03,.8,1.0,sz*.8+.03,w2);mb.box(-.8,2.0,sz*.8-.03,.8,2.1,sz*.8+.03,w2)}
  mb.box(-1.0,3.0,-1.0,1.0,3.14,1.0,w2,{ao:.7});for(const sz of[-1,1])mb.box(-1.0,3.14,sz*.96-.04,1.0,3.9,sz*.96+.04,w);mb.box(-1.0,3.14,-.96,-.92,3.9,.96,w);mb.box(.92,3.14,-.96,1.0,3.9,.96,w);
  mb.box(-1.15,4.1,-1.15,1.15,4.2,1.15,d,{ao:.7});mb.hexa([[-1.25,4.2,-1.25],[1.25,4.2,-1.25],[1.25,4.2,1.25],[-1.25,4.2,1.25],[-.25,4.75,-.25],[.25,4.75,-.25],[.25,4.75,.25],[-.25,4.75,.25]],H('#4a3a28'),{ao:.7});
  mb.box(-.06,0,1.04,.06,3.1,1.1,w);mb.box(.5,0,1.04,.62,3.1,1.1,w);for(let y=.3;y<3;y+=.4)mb.box(-.06,y,1.02,.62,y+.05,1.1,w2)},
 flag(mb,p){const cl=[H('#a83a2a'),H('#2f5a8a'),H('#c8a23a'),H('#3a3a3a'),H('#4a6a3a')][(p.c|0)%5];mb.box(-.04,0,-.04,.04,4.4,.04,H('#5a4630'));mb.box(.04,3.2,-.015,1.25,4.2,.015,cl);mb.box(.04,3.7,-.02,1.25,3.76,.02,mulc(cl,.7))},
 btent(mb,p){const cl=[H('#556044'),H('#8a7a58'),H('#4a5a62'),H('#6a3a30')][(p.c|0)%4],dk=mulc(cl,.72);for(let k=0;k<8;k++){const y0=k*.27,w=1.62-k*.2;mb.box(-2.2,y0,-w,2.2,y0+.27,w,k%2?cl:dk,{ao:.7})}mb.box(-2.25,0,-.4,-2.2,1.5,.4,H('#201a14'));mb.box(2.2,0,-.4,2.25,1.4,.4,H('#201a14'));mb.box(-2.2,2.15,-.05,2.2,2.25,.05,mulc(cl,.55))},
 lean(mb){const w=H('#5a4630'),roof=H('#6a6a58');for(const sx of[-1,1]){mb.box(sx*1.3-.06,0,-.96,sx*1.3+.06,1.7,-.84,w);mb.box(sx*1.3-.06,0,.84,sx*1.3+.06,.95,.96,w)}
  mb.hexa([[-1.45,1.62,-1.05],[1.45,1.62,-1.05],[1.45,.9,1.05],[-1.45,.9,1.05],[-1.45,1.72,-1.05],[1.45,1.72,-1.05],[1.45,1.0,1.05],[-1.45,1.0,1.05]],roof,{ao:.7});mb.box(-1.1,0,-.6,.6,.12,.3,H('#7a5a3a'),{ao:.7})},
 rack(mb){const w=H('#5a4630'),h1=H('#8a6a48'),h2=H('#6a5038');for(const sx of[-1,1])mb.box(sx*1.05-.05,0,-.05,sx*1.05+.05,1.55,.05,w);mb.box(-1.1,1.4,-.045,1.1,1.47,.045,w);for(let k=0;k<5;k++){const x=-.9+k*.4;mb.box(x,.55+(k%2)*.1,-.02,x+.26,1.4,.02,k%2?h2:h1)}},
 logs(mb){const w=H('#4a3422'),w2=H('#5a4630');for(let a=0;a<4;a++){const q=mb.push(chain(m4.Ry(a*1.5708+.35),m4.T(1.35,0,0)));mb.box(-.13,0,-.46,.13,.27,.46,a%2?w:w2,{ao:.7});mb.m=q}}
};
