const PLC={'Bakkal':{shelf:'bakkalRaf',register:'bakkalKasa',fridge:'bakkalBuz'},'Çay Ocağı':{shelf:'cayRaf',register:'cayKasa',fridge:'cayBuz'},'Berber':{shelf:'berberRaf',register:'berberRaf',fridge:'cayBuz'},'Kapıcı Dairesi':{wardrobe:'kapici',kitchen:'kapici',bed:'kapici',drawer:'kapici'},'Apartman Bodrumu':{wardrobe:'bodrum',kitchen:'bodrum',bed:'bodrum',drawer:'bodrum'},'Dolmuş Durağı':{crateI:'durak',rack:'durak',toolbox:'durak'},'Balıkçı Barınağı':{crateI:'balikci',rack:'balikci',toolbox:'balikci'}};
const PLN={bakkalRaf:'Bakkal Rafı',bakkalKasa:'Bakkal Kasası',bakkalBuz:'Bakkal Buzdolabı',cayRaf:'Çay Ocağı Rafı',cayKasa:'Çay Ocağı Kasası',cayBuz:'Küçük Buzdolabı',berberRaf:'Berber Çekmecesi',kapici:'Kapıcı Dolabı',bodrum:'Bodrum Dolabı',durak:'Durak Sandığı',balikci:'Balıkçı Kasası'};
const NMS={market:['Bakkal','Bakkal','Çay Ocağı','Berber','Bakkal','Çay Ocağı'],ev:[null,null,'Kapıcı Dairesi',null,null,'Apartman Bodrumu',null],depo:['Dolmuş Durağı','Balıkçı Barınağı']};let NMC={};
function nmB(b){const L=NMS[b.type];if(!L)return;const c=NMC[b.type]=(NMC[b.type]||0)+1;b.nm=L[(c-1)%L.length]||null}
// ===== World generation =====
let N=64,CITY=44,FOREST_Z=32,OX=0,OZ=0,RXs=new Set(),RZs=new Set(),SXs=new Set(),SZs=new Set(),BX=[],BZ=[]; // region size N; city rect CITY x FOREST_Z in the north-west corner, forest elsewhere
let ROAD=[12,13,14,29,30,31],SIDE=[11,15,28,32],BLOCKS=[[1,10],[16,27],[33,42]],ROADC=[13,30];
let PC={x:34,z:57};
let PONDC={x:24.5,z:52,rx:2.9,rz:2.0}; // little pond
let PIERR=null,SIGN={x:21.5,z:15.55}; // city-centre sign
let PLOT={x0:PC.x-4,z0:PC.z-4,x1:PC.x+4,z1:PC.z+4}; // player base plot
let GATES=[]; // region exits {x,z,side,c}
const GATEW=7;
function pathD(x,z){let d=99;for(const p of PATH){const e=Math.abs(p[0]-x)+Math.abs(p[1]-z);if(e<d*1.5){const h=Math.hypot(p[0]-x,p[1]-z);if(h<d)d=h}}return d}
const nearExit=(x,z,r)=>GATES.some(e=>Math.hypot(e.x-x,e.z-z)<r);
const inForest=(x,z)=>z<OZ||z>=OZ+FOREST_Z||x<OX||x>=OX+CITY;
let T,BH,BI,R2,HM,HS,SG,ZB,SEA,SEAM=null,ISL=false,ISLD=false;
function allocWorld(n){N=n;R2=2*N;T=new Uint8Array(N*N);BH=new Float32Array(N*N);BI=new Int16Array(N*N).fill(-1);HM=new Float32Array(R2*R2);HS=new Float32Array(R2*R2);SG=new Uint8Array(R2*R2);ZB=new Uint8Array(R2*R2);SEA=new Uint8Array(R2*R2)}
allocWorld(64);
const id=(i,j)=>j*N+i,inb=(i,j)=>i>=0&&j>=0&&i<N&&j<N;
const buildings=[],cars=[],trucks=[],props=[],lootables=[],fires=[],nodes=[],pickups=[];
const FH=1.5;
function hmAt(x,z){const i=Math.floor(x*2),j=Math.floor(z*2);if(i<0||j<0||i>=R2||j>=R2)return 0;return HM[j*R2+i]}
let BAYZ=-1;
function sD(x,z,S){if(BAYZ>=0)return(Math.hypot((x+6)/15,(z-BAYZ)/14)-1)*14+(fbm(x*.12,z*.12)-.5)*2.6;return islD(x,z,S)}
function isSea(x,z){if(!ISL)return false;const i=Math.floor(x*2),j=Math.floor(z*2);if(i<0||j<0||i>=R2||j>=R2)return true;return SEA[j*R2+i]===1}
function hsAt(x,z){const i=Math.floor(x*2),j=Math.floor(z*2);if(i<0||j<0||i>=R2||j>=R2)return 0;return HS[j*R2+i]}
function markRect(x0,z0,x1,z1,h,sol,node){for(let j=Math.floor(z0*2);j<Math.ceil(z1*2);j++)for(let i=Math.floor(x0*2);i<Math.ceil(x1*2);i++){if(i<0||j<0||i>=R2||j>=R2)continue;const k=j*R2+i;if(h>HM[k])HM[k]=h;if(!node&&h>HS[k])HS[k]=h;if(sol)SG[k]=1}}
function markPondE(p){const c=Math.cos(p.rot),s=Math.sin(p.rot),r=Math.max(p.rx,p.rz)*1.2+.5,ex=p.rx*.9,ez=p.rz*.9;
 for(let j=Math.floor((p.z-r)*2);j<Math.ceil((p.z+r)*2);j++)for(let i=Math.floor((p.x-r)*2);i<Math.ceil((p.x+r)*2);i++){
  if(i<0||j<0||i>=R2||j>=R2)continue;const px=(i+.5)/2-p.x,pz=(j+.5)/2-p.z,lx=px*c-pz*s,lz=px*s+pz*c;
  if((lx/ex)**2+(lz/ez)**2<=1){const k=j*R2+i;if(.1>HM[k])HM[k]=.1;if(.1>HS[k])HS[k]=.1;SG[k]=1}}}
function markOBB(cx,cz,len,wid,yaw,h,sol){ // len along local z
 const c=Math.cos(yaw),s=Math.sin(yaw),r=Math.hypot(len,wid)/2+.5;
 for(let j=Math.floor((cz-r)*2);j<Math.ceil((cz+r)*2);j++)for(let i=Math.floor((cx-r)*2);i<Math.ceil((cx+r)*2);i++){
  if(i<0||j<0||i>=R2||j>=R2)continue;const px=(i+.5)/2-cx,pz=(j+.5)/2-cz;
  const lx=px*c-pz*s,lz=px*s+pz*c; // inverse rotate
  if(Math.abs(lx)<=wid/2&&Math.abs(lz)<=len/2){const k=j*R2+i;if(h>HM[k])HM[k]=h;if(h>HS[k])HS[k]=h;if(sol)SG[k]=1}}}
const WALL=['#9a9080','#8f7c68','#858c86','#a39580','#767f78','#92735f','#9d988a'].map(H);
const BTYPES=['ev','market','ofis','depo'];
const BTN={ev:'Ev',market:'Market',ofis:'Ofis',depo:'Depo'};
// ---- el yapımı bina yerleşimi (harita.html düzenleyicisinin çıktısı: mapov.js -> window.MAPOV[bölgeNo].b) ----
function ovList(k){return (typeof MAPOV!=='undefined'&&MAPOV&&MAPOV[k]&&MAPOV[k].b)||null}
// el yapımı zemin: MAPOV[k].t = [[satır j, başlangıç sütun i, uzunluk, zemin türü], ...] (0 çimen 1 yol 2 kaldırım 3 toprak 5 kum)
function applyTerrainOV(k){const o=typeof MAPOV!=='undefined'&&MAPOV&&MAPOV[k];if(!o||!o.t)return;for(const [j,i0,len,ty] of o.t)for(let i=i0;i<i0+len;i++)if(inb(i,j)&&T[id(i,j)]!==4)T[id(i,j)]=ty}
function placeOV(list){for(const o of list){const b={x:o.x,z:o.z,w:o.w,d:o.d,floors:o.floors,st:o.st|0,type:o.type,h:o.floors*FH+.25,wall:H(o.wall),roof:H(o.roof),door:o.door!=null?o.door:o.x+(o.w>>1),seed:o.seed|0,island:!!o.island};
  const bi=buildings.push(b)-1,RR=mulberry32(b.seed+11),ruinSide=RR()<.5;if(o.nm!==undefined)b.nm=o.nm||null;else nmB(b);
  for(let j=b.z;j<b.z+b.d;j++)for(let i=b.x;i<b.x+b.w;i++){if(!inb(i,j))continue;let h=b.h;
   if(b.st===1){const bk=j===b.z,sd1=ruinSide?i===b.x:i===b.x+b.w-1,fr=j===b.z+b.d-1,sd2=ruinSide?i===b.x+b.w-1:i===b.x;
    if(bk||sd1)h=b.h-(RR()<.35?.4+RR()*.6:0);else if(fr||sd2)h=Math.min(b.h,.5+RR()*.55);else h=.2+RR()*.25;if(fr&&i===b.door)h=.2;h=Math.round(h*5)/5}
   BH[id(i,j)]=Math.min(h,b.h);BI[id(i,j)]=bi;markRect(i,j,i+1,j+1,BH[id(i,j)],1)}}}
const ROOF=['#5f5c56','#6a645a','#57524c','#6c6155'].map(H);
const SOOT=H('#2a2420'),GLASS=H('#151b1e'),HOLE=H('#070707'),WOOD=H('#5e4630');
function setLayout(sp){
 N=sp.S;CITY=sp.cw;FOREST_Z=sp.ch;OX=sp.ox|0;OZ=sp.oz|0;
 const D=Math.max(CITY,FOREST_Z);ROAD=[];SIDE=[];ROADC=[];BLOCKS=[];let st=1;
 for(let p=12;p+2<D;p+=17){ROAD.push(p,p+1,p+2);SIDE.push(p-1,p+3);ROADC.push(p+1);BLOCKS.push([st,p-2]);st=p+4}
 BLOCKS.push([st,D-2]);if(D<12){ROAD=[];SIDE=[];ROADC=[];BLOCKS=[]}
 RXs=new Set(ROAD.map(v=>v+OX));RZs=new Set(ROAD.map(v=>v+OZ));SXs=new Set(SIDE.map(v=>v+OX));SZs=new Set(SIDE.map(v=>v+OZ));BX=BLOCKS.map(([a,b])=>[a+OX,b+OX]);BZ=BLOCKS.map(([a,b])=>[a+OZ,b+OZ]);
 BAYZ=sp.bay?sp.bay.z:-1;ISL=!!(sp.island||sp.bay);ISLD=!!sp.island;PC=sp.pc;PONDC=sp.pond;SIGN=sp.sign;PIERR=sp.pier&&!sp.island?sp.pier:null;PLOT=sp.plot;GATES=sp.gates||[]}
const PWALL=['#d9c9a8','#c9a37a','#9fb7c4','#d6a89a','#e6e0d2','#b9c79a','#c7b08a','#a8b4c9','#d8b46a'].map(H),PROOF=['#a14630','#8c3b2a','#b25a38','#9a4a34'].map(H);
function placeTown(sp,R){
 const px=sp.pier.px,pz=Math.round(sp.pier.pz),S=sp.S,land=(x,z)=>sD(x,z,S)>2.2;
 sp.docks=[];markRect(px-14.2,pz-9.2,px,pz+9.2,.001,0,true);
 const lane=(x0,z0,x1,z1)=>{for(let j=Math.floor(z0);j<=Math.floor(z1);j++)for(let i=Math.floor(x0);i<=Math.floor(x1);i++)if(inb(i,j)&&land(i+.5,j+.5)&&!isleForest(i,j,S)&&(T[id(i,j)]===0||T[id(i,j)]===5))T[id(i,j)]=2};
 const clearSea=(x0,z0,x1,z1)=>{for(let j=Math.floor(z0*2);j<=Math.ceil(z1*2);j++)for(let i=Math.floor(x0*2);i<=Math.ceil(x1*2);i++)if(i>=0&&j>=0&&i<R2&&j<R2)SEA[j*R2+i]=0};
 const fits=(x,z,w,d,m)=>{if(x<6||z<6||z+d>S-6)return false;for(const [a,b] of[[x,z],[x+w,z],[x,z+d],[x+w,z+d],[x+w/2,z+d/2]])if(!land(a,b)||isleForest(a,b,S))return false;
  for(let j=z-2;j<=z+d+1;j++)for(let i=x-2;i<=x+w+1;i++){if(inb(i,j)&&BI[id(i,j)]>=0)return false}
  for(let j=z-m;j<=z+d+m-1;j++)for(let i=x-m;i<=x+w+m-1;i++){if(!inb(i,j)||T[id(i,j)]===4||hmAt(i+.5,j+.5)>0)return false;if(i>=x&&i<x+w&&j>=z&&j<z+d&&T[id(i,j)]===2)return false}return true};
 const spot=(tx,tz,w,d)=>{for(let r=0;r<24;r+=1)for(let k=0;k<(r?16:1);k++){const a=k*.3927,x=Math.round(tx+Math.cos(a)*r-w/2),z=Math.round(tz+Math.sin(a)*r-d/2);if(fits(x,z,w,d,0))return[x,z]}return null};
 // ---- sea club (south-east shore): building + pool + pontoons
 {const cx=66,cz=56,dx=.5,dz=.87;let rs=8;while(rs<60&&sD(cx+dx*rs,cz+dz*rs,S)>3)rs+=.5;
  const sx=cx+dx*rs,sz=cz+dz*rs,bx=Math.round(sx-3),bz=Math.round(sz-6);
  props.push({t:'club',x:bx,z:bz,yaw:0});markRect(bx-5.5,bz-3,bx+5.5,bz+3,4.4,1);
  props.push({t:'pool',x:bx-12,z:bz+.5,yaw:0});markRect(bx-17,bz-2.8,bx-7,bz+3.8,.12,0,true);
  lane(bx-19,bz-5,bx+8,bz+6.5);
  let dz0=bz+8;while(dz0<S&&sD(bx+8,dz0,S)>1.2)dz0+=.5;
  const ds=bx+8;props.push({t:'sdock',x:ds,z:dz0-2,yaw:0});clearSea(ds-.9,dz0-2,ds+.9,dz0+16);for(const o of[4,8,12])clearSea(ds-5.4,dz0+o-.7,ds+5.4,dz0+o+.7)}
 // ---- streets
 const lx=[px-13,px-30,px-47],lz=[pz-22,pz,pz+16];
 for(const x of lx)lane(x,6,x+.9,S-6);for(const z of lz)lane(8,z,px,z+.9);lane(px-7,pz-30,px-6.1,pz+30);
 for(const x of lx)for(let z=10;z<S-10;z+=7){const a=z+1,b=z+5.2;for(const wx of[x-.45,x+1.35]){let ok=true;for(let q=a;q<=b;q+=.8){const i=Math.floor(wx),j=Math.floor(q);if(!inb(i,j)||T[id(i,j)]===4||isleForest(wx,q,S)||!land(wx,q)||T[id(i,j)]===2||BI[id(i,j)]>=0){ok=false;break}}if(ok){props.push({t:'swall',x:wx,z:(a+b)/2,yaw:0,len:b-a});markRect(wx-.2,a,wx+.2,b,.9,1)}}}
 {const sc=spot(66,38,7,9);if(sc){const cx=sc[0]+3.5,cz=sc[1]+4.5;lane(cx-6,cz+4.5,cx+6,cz+8);props.push({t:'church',x:cx,z:cz,yaw:0});markRect(cx-3.3,cz-4.4,cx+3.4,cz+4.3,6,1);markRect(cx+2,cz+2.3,cx+4,cz+4.6,6,1)}}
 {const fx=44,fz=57;props.push({t:'flag',x:fx,z:fz,yaw:0});markRect(fx-.3,fz-.3,fx+.3,fz+.3,5,1);props.push({t:'ruin',x:fx+3.5,z:fz+1,yaw:.3});markRect(fx+1.5,fz-.5,fx+5.5,fz+2.5,1.2,1)}
 {const sm=spot(59,28,5,4);if(sm){const mx=sm[0]+2.5,mz=sm[1]+2;props.push({t:'ruin',x:mx,z:mz,yaw:0});markRect(mx-2,mz-.6,mx+2,mz+1.8,1.2,1)}}
 const mk1=(b)=>{const bi=buildings.push(b)-1,ruinSide=R()<.5;nmB(b);
  for(let j=b.z;j<b.z+b.d;j++)for(let i=b.x;i<b.x+b.w;i++){let h=b.h;
   if(b.st===1){const bk=j===b.z,sd1=ruinSide?i===b.x:i===b.x+b.w-1,fr=j===b.z+b.d-1,sd2=ruinSide?i===b.x+b.w-1:i===b.x;
    if(bk||sd1)h=b.h-(R()<.35?.4+R()*.6:0);else if(fr||sd2)h=Math.min(b.h,.5+R()*.55);else h=.2+R()*.25;if(fr&&i===b.door)h=.2;h=Math.round(h*5)/5}
   BH[id(i,j)]=Math.min(h,b.h);BI[id(i,j)]=bi;markRect(i,j,i+1,j+1,BH[id(i,j)],1)}};
 if(!ovList(sp.k)){const bw=7,bd=7,bx=Math.round(px-22),bz=Math.round(pz-bd/2);for(let j=bz-1;j<bz+bd+1;j++)for(let i=bx-1;i<bx+bw+1;i++)if(inb(i,j)&&T[id(i,j)]!==4)T[id(i,j)]=0;
  mk1({x:bx,z:bz,w:bw,d:bd,floors:3,st:0,type:'ofis',h:3*FH+.25,wall:H('#d1c3a6'),roof:PROOF[1],door:bx+(bw>>1),seed:777,island:true});lane(px-14,pz-9,px+.5,pz+9)}
 // ---- ruined shops along the harbour front
 if(!ovList(sp.k))for(let z=pz-27;z<pz+27;z+=5){if(Math.abs(z+2-pz)<4)continue;const w=4+(R()*2|0),d=3+(R()*2|0),x=px-6-w-1-(R()*2|0);if(!fits(x,z,w,d,1))continue;
  mk1({x,z,w,d,floors:1+(R()<.4?1:0),st:1,type:'market',h:0,wall:PWALL[R()*PWALL.length|0],roof:PROOF[0],door:x+(w>>1),seed:R()*1e6|0});buildings[buildings.length-1].h=buildings[buildings.length-1].floors*FH+.25}
 // ---- houses everywhere except the north-west forest
 let n=0;
 if(!ovList(sp.k))for(let t=0;t<20000&&n<110;t++){
  const w=3+(R()*3|0),d=3+(R()*3|0),x=Math.round(8+R()*(px-6)),z=Math.round(8+R()*(S-18));
  if(!fits(x,z,w,d,1))continue;
  const front=x>px-36&&Math.abs(z-pz)<16,floors=1+(R()*2|0)+(R()<.25?1:0)+(front?1:0),sd=R()*1e6|0;
  mk1({x,z,w,d,floors,st:0,type:(front||R()>=.8)?'market':'ev',h:floors*FH+.25,wall:PWALL[R()*PWALL.length|0],roof:PROOF[R()*PROOF.length|0],door:x+(w>>1),seed:sd,island:true});n++}
}
function genWorld(sp){NMC={};
 setLayout(sp);allocWorld(sp.S);
 for(const a of[buildings,cars,trucks,props,lootables,fires,nodes,pickups])a.length=0;
 const R=mulberry32(sp.seed);
 for(let j=0;j<N;j++)for(let i=0;i<N;i++){let t=0;if(RXs.has(i)||RZs.has(j))t=1;else if(SXs.has(i)||SZs.has(j))t=2;
  if(j<OZ||j>=OZ+FOREST_Z||i<OX||i>=OX+CITY)t=0;
  if(i>=PLOT.x0&&i<PLOT.x1&&j>=PLOT.z0&&j<PLOT.z1)t=3;T[id(i,j)]=t}
 if(ISL){for(let j=0;j<R2;j++)for(let i=0;i<R2;i++){const x=(i+.5)/2,z=(j+.5)/2,d=sD(x,z,N);if(d<0){const k=j*R2+i;SEA[k]=1;HM[k]=.001;ZB[k]=1}}
  if(sp.pier)for(let j=Math.floor(sp.pier.z0*2);j<=Math.ceil(sp.pier.z1*2);j++)for(let i=Math.floor(sp.pier.x0*2);i<=Math.ceil(sp.pier.x1*2);i++)if(i>=0&&j>=0&&i<R2&&j<R2)SEA[j*R2+i]=0;
  for(let j=0;j<N;j++)for(let i=0;i<N;i++){const d=sD(i+.5,j+.5,N),k=id(i,j);if(d<0)T[k]=4;else if(d<3&&T[k]===0)T[k]=5}}
 // map edge: dense blocked border
 {const seg=(side,fix)=>{const cs=GATES.filter(g=>g.side===side).map(g=>g.c).sort((p,q)=>p-q);let a=0;for(const c of cs.concat([N+GATEW])){const b=Math.min(N,c-GATEW/2);if(b>a)fix(a,b);a=c+GATEW/2}};
  seg('n',(a,b)=>markRect(a,0,b,1,2.5,1));seg('s',(a,b)=>markRect(a,N-1,b,N,2.5,1));seg('w',(a,b)=>markRect(0,a,1,b,2.5,1));seg('e',(a,b)=>markRect(N-1,a,N,b,2.5,1))}
 if(sp.island&&sp.pier)placeTown(sp,R);
 if(!ovList(sp.k))for(const [x0,x1c] of BX)for(const [z0,z1c] of BZ){
  const x1=Math.min(x1c,OX+CITY-2),z1=Math.min(z1c,OZ+FOREST_Z-2);if(x0>=OX+CITY-3||z0>=OZ+FOREST_Z-3||x1-x0<3||z1-z0<3)continue;
  for(let t=0;t<300;t++){
   const w=3+(R()*3|0),d=3+(R()*3|0),x=x0+(R()*(x1-x0+2-w)|0),z=z0+(R()*(z1-z0+2-d)|0);
   if(x+w-1>x1||z+d-1>z1)continue;let ok=true;
   for(let j=z-2;j<=z+d+1&&ok;j++)for(let i=x-2;i<=x+w+1;i++)if(inb(i,j)&&BI[id(i,j)]>=0){ok=false;break}
   if(!ok)continue;
   const floors=1+(R()*3|0),st=R()<.45?0:R()<.6?1:2; // 0 dirty 1 ruined 2 burned
   const sd=R()*1e6|0,tr=((sd*2654435761)>>>0)%100;
   const b={x,z,w,d,floors,st,type:tr<40?'ev':tr<62?'market':tr<82?'ofis':'depo',h:floors*FH+.25,wall:WALL[R()*WALL.length|0],roof:ROOF[R()*ROOF.length|0],door:x+(w>>1),seed:sd};
   const bi=buildings.push(b)-1;nmB(b);
   const ruinSide=R()<.5;
   for(let j=z;j<z+d;j++)for(let i=x;i<x+w;i++){
    let h=b.h;
    if(st===1){const bk=j===z,sd1=ruinSide?i===x:i===x+w-1,fr=j===z+d-1,sd2=ruinSide?i===x+w-1:i===x;
     if(bk||sd1)h=b.h-(R()<.35?.4+R()*.6:0); // standing walls (back + one side), a few broken
     else if(fr||sd2)h=Math.min(b.h,.5+R()*.55); // broken low walls
     else h=.2+R()*.25; // gutted interior: rubble floor
     if(fr&&i===b.door)h=.2;h=Math.round(h*5)/5}
    BH[id(i,j)]=Math.min(h,b.h);BI[id(i,j)]=bi;markRect(i,j,i+1,j+1,BH[id(i,j)],1)}
  }
 }
 if(ovList(sp.k))placeOV(ovList(sp.k));
}

// ===== sun & shadow bake =====
const SUN=(()=>{const v=[.5,-1,-.45],l=Math.hypot(...v);return v.map(a=>a/l)})();
const SHX=-SUN[0]/Math.hypot(SUN[0],SUN[2]),SHZ=-SUN[2]/Math.hypot(SUN[0],SUN[2]),SHL=-SUN[1]/Math.hypot(SUN[0],SUN[2]);
function shadowAt(x,z,y){let s=0;for(const o of[-.36,-.18,0,.18,.36]){for(let t=.2;t<16;t+=.2){const px=x+SHX*t+o*SHZ,pz=z+SHZ*t-o*SHX;if(hsAt(px,pz)>y+t*SHL){s+=.2*(1-Math.min(.6,t*.035));break}}}return Math.min(1,s*1.05)}
// value noise
const NZ=mulberry32(99),NG=new Float32Array(64*64).map(()=>NZ());
function vn(x,z){const xi=Math.floor(x),zi=Math.floor(z),xf=x-xi,zf=z-zi,g=(a,b)=>NG[((b&63)*64)+(a&63)];const u=xf*xf*(3-2*xf),v=zf*zf*(3-2*zf);return lerp(lerp(g(xi,zi),g(xi+1,zi),u),lerp(g(xi,zi+1),g(xi+1,zi+1),u),v)}
const fbm=(x,z)=>vn(x,z)*.55+vn(x*2.1,z*2.1)*.3+vn(x*4.3,z*4.3)*.15;

const GC=[H('#454b2c'),H('#3b3d3c'),H('#6a675f'),H('#5b4d38'),H('#4f8f8a'),H('#cdbd8c')];
function groundColor(i,j){const t=T[id(clamp(i,0,N-1),clamp(j,0,N-1))];return GC[t]}
function buildGround(mbAt,glob,hi){
 const oc=H('#262c1c');glob.quad([-120,-.04,-120],[-120,-.04,N+120],[N+120,-.04,N+120],[N+120,-.04,-120],oc,oc,oc,oc,[0,-5,0]);
 const S=2,V=N*S+1,cols=new Array(V*V);
 for(let vj=0;vj<V;vj++)for(let vi=0;vi<V;vi++){
  const x=vi/S,z=vj/S;let c=[0,0,0];
  for(const [ox,oz] of[[-.25,-.25],[.25,-.25],[-.25,.25],[.25,.25]]){const g=groundColor(Math.floor(x+ox),Math.floor(z+oz));c[0]+=g[0]/4;c[1]+=g[1]/4;c[2]+=g[2]/4}
  const n=fbm(x*.35,z*.35),n2=vn(x*1.7+40,z*1.7);
  const t=T[id(clamp(Math.floor(x),0,N-1),clamp(Math.floor(z),0,N-1))];
  if(t===0){c=mixc(c,H('#5a5236'),clamp((n-.45)*2.2,0,.8));c=mixc(c,H('#57602f'),clamp((n2-.5)*1.5,0,.6))}
  else if(t===1){c=mulc(c,.85+n*.3);if(n2>.78)c=mulc(c,.7)}
  else if(t===2&&ISLD){c=mixc(mulc(c,.9),H('#464a4f'),.8);c=mulc(c,.9+n2*.2)}else if(t===2){c=mulc(c,.85+n2*.25);c=mixc(c,H('#4d5030'),clamp((n-.6)*1.5,0,.5))}
  else if(t===4)c=mulc(c,.9+n2*.2);else if(t===5){c=mulc(c,.88+n2*.24);c=mixc(c,H('#9c8f6a'),clamp((n-.5)*1.6,0,.5))}else c=mixc(c,H('#4c4330'),n*.5);
  if(PATH.length&&t===0){const pd=pathD(x,z);if(pd<1.7){const wgt=clamp(1-pd/1.7,0,1)*(.3+.7*clamp((n2-.22)*2.4,0,1));c=mixc(c,H('#76603f'),wgt*.85)}}
  const sh=shadowAt(x,z,.02);c=mulc(c,1-sh*.5);
  let ao=0;for(const [ox,oz] of[[.3,0],[-.3,0],[0,.3],[0,-.3]])if(hsAt(x+ox,z+oz)>.5)ao++;c=mulc(c,1-ao*.07);
  cols[vj*V+vi]=c}
 for(let vj=0;vj<V-1;vj++)for(let vi=0;vi<V-1;vi++){
  const cx=Math.floor(vi/S/CK),cz=Math.floor(vj/S/CK),st=hi(cx,cz)?1:2;if(vi%st||vj%st)continue;
  const vi1=Math.min(V-1,vi+st),vj1=Math.min(V-1,vj+st);
  const x0=vi/S,z0=vj/S,x1=vi1/S,z1=vj1/S;
  if(ISL&&isSea(x0+.1,z0+.1)&&isSea(x1-.1,z0+.1)&&isSea(x0+.1,z1-.1)&&isSea(x1-.1,z1-.1)&&isSea((x0+x1)/2,(z0+z1)/2))continue;
  const c0=cols[vj*V+vi],c1=cols[vj1*V+vi],c2=cols[vj1*V+vi1],c3=cols[vj*V+vi1];
  if(window.TX){ // zemin dokusu: tur ve hucreye gore karo; ince kareler 8x8 alt karo, kaba kareler tam karo
   const ci=Math.floor(x0+.01),cj=Math.floor(z0+.01),tt=T[id(clamp(ci,0,N-1),clamp(cj,0,N-1))],hh=((ci*73856093)^(cj*19349663))>>>0;
   const nm=tt===1?'g_road'+(hh&1):tt===2?'g_walk'+(hh&1):tt===5?'g_sand'+(hh&1):(tt===3||tt===6)?'g_dirt'+(hh&1):'g_grass'+(hh&3),r=TX[nm];
   if(r){const rr=st===1?[r[0]+((vi&1)?8:0),r[1]+((vj&1)?8:0),8,8]:r;mbAt(x0,z0).tq([x0,0,z0],[x0,0,z1],[x1,0,z1],[x1,0,z0],c0,c1,c2,c3,[x0,-1,z0],rr);continue}}
  mbAt(x0,z0).quad([x0,0,z0],[x0,0,z1],[x1,0,z1],[x1,0,z0],c0,c1,c2,c3,[x0,-1,z0])}
}
function buildRoads(mbAt,R){
 // curbs
 const curb=H('#76736a');
 for(const s of SXs)for(let k=1;k<N-1;k++){if(RZs.has(k)||k<OZ||k>=OZ+FOREST_Z||s>=OX+CITY)continue;const off=RXs.has(s+1)?1:0;mbAt(s,k).box(s+off-.06,0,k,s+off+.06,.09,k+1,curb)}
 for(const s of SZs)for(let k=1;k<N-1;k++){if(RXs.has(k)||k<OX||k>=OX+CITY||s>=OZ+FOREST_Z)continue;const off=RZs.has(s+1)?1:0;mbAt(k,s).box(k,0,s+off-.06,k+1,.09,s+off+.06,curb)}
 // faded lane dashes
 const dash=H('#8f8a74');
 for(const c0 of ROADC)for(let k=1;k<N-1;k+=2){const cx=c0+OX,cz=c0+OZ;if(R()<.3)continue;
  if(!RZs.has(k)&&k>=OZ&&k<OZ+FOREST_Z)mbAt(cx,k).box(cx+.45,0,k+.1,cx+.55,.012,k+.9,dash);if(!RXs.has(k)&&k>=OX&&k<OX+CITY)mbAt(k,cz).box(k+.1,0,cz+.45,k+.9,.012,cz+.55,dash)}
 // cracks
 const crack=H('#262827');
 for(let n=0;n<(ROAD.length?160*ROAD.length/6:0);n++){const r=ROAD[R()*ROAD.length|0],vert=R()<.5,k=1+R()*((vert?FOREST_Z:CITY)-2),x=vert?r+OX+R():OX+k,z=vert?OZ+k:r+OZ+R();
  const mb=mbAt(x,z);let px=0,pz=0,ang=R()*6.28;const prev=mb.push(m4.T(x,0,z));
  for(let s=0;s<5;s++){ang+=(R()-.5)*1.4;const l=.12+R()*.18,nx=px+Math.cos(ang)*l,nz=pz+Math.sin(ang)*l,ox=-Math.sin(ang)*.012,oz=Math.cos(ang)*.012;
   mb.quad([px-ox,.006,pz-oz],[px+ox,.006,pz+oz],[nx+ox,.006,nz+oz],[nx-ox,.006,nz-oz],crack,crack,crack,crack,[px,-1,pz]);px=nx;pz=nz}
  mb.m=prev}
}
function buildBuilding(mb,b){
 if(b.door!=null&&b.st!==1){const fz=b.z+b.d;let bl=false;for(const [ix,iz] of[[b.door,fz],[b.door,fz+1],[b.door-1,fz],[b.door+1,fz]])if(inb(ix,iz)&&BI[id(ix,iz)]>=0&&BI[id(ix,iz)]!==buildings.indexOf(b))bl=true;b.nodoor=bl}

 const R=mulberry32(b.seed);
 const wallC=b.st===2?mixc(b.wall,SOOT,.55):b.wall;
 const roofC=b.st===2?H('#262220'):b.st===1?H('#6d665b'):b.roof;
 const TXO=typeof TX!=='undefined'&&window.TX,sty=(b.type==='depo'||b.seed%3===0)?'brick':'plaster';
 const hAt=(i,j)=>(inb(i,j)&&BI[id(i,j)]===buildings.indexOf(b))?BH[id(i,j)]:0;
 const dirs=[[1,0],[-1,0],[0,1],[0,-1]];
 for(let j=b.z;j<b.z+b.d;j++)for(let i=b.x;i<b.x+b.w;i++){
  const h=BH[id(i,j)];
  const tc=b.st===1&&h<b.h-.1?mixc(H('#6b6559'),wallC,.3):mulc(roofC,.92+R()*.12);
  if(TXO){const rk=b.st===1?(R()<.5?'r_rubble':'r_gravel'):b.st===2?'r_rubble':b.type==='depo'?'r_metal':b.type==='ofis'?'r_concrete':b.type==='ev'&&b.seed%2?'r_tile':(R()<.25?'r_gravel':'r_tar');
   mb.tq([i,h,j],[i+1,h,j],[i+1,h,j+1],[i,h,j+1],tc,tc,tc,tc,[i+.5,h-1,j+.5],TX[rk])}
  else mb.quad([i,h,j],[i+1,h,j],[i+1,h,j+1],[i,h,j+1],tc,tc,tc,tc,[i+.5,h-1,j+.5]);
  for(const [dx,dz] of dirs){
   const nh=hAt(i+dx,j+dz);if(nh>=h)continue;
   let a,bq,c,d;
   if(dx===1){a=[i+1,nh,j];bq=[i+1,nh,j+1];c=[i+1,h,j+1];d=[i+1,h,j]}
   else if(dx===-1){a=[i,nh,j+1];bq=[i,nh,j];c=[i,h,j];d=[i,h,j+1]}
   else if(dz===1){a=[i+1,nh,j+1];bq=[i,nh,j+1];c=[i,h,j+1];d=[i+1,h,j+1]}
   else{a=[i,nh,j];bq=[i+1,nh,j];c=[i+1,h,j];d=[i,h,j]}
   const wc=mulc(wallC,.94+R()*.1),top=b.st===2?mixc(wc,SOOT,.35):wc,bot=mulc(wc,nh===0?.55:.8);
   if(!TXO||nh>0)mb.quad(a,bq,c,d,bot,bot,top,top,[i+.5,h/2,j+.5]);
   if(nh>0)continue;
   // windows & door on exterior faces
   const out=.02,P=(u,y)=>dx===1?[i+1+out,y,j+u]:dx===-1?[i-out,y,j+1-u]:dz===1?[i+1-u,y,j+1+out]:[i+u,y,j-out];
   const face=(u0,u1,y0,y1,col,col2)=>mb.quad(P(u0,y0),P(u1,y0),P(u1,y1),P(u0,y1),col,col,col2||col,col2||col,[i+.5,y0,j+.5]);
   if(TXO){ // dokulu cephe: her kat icin bir karo (pencere/kapi/duz), sol->sag dis gorunum
    const PT=(u,y)=>dx===1?[i+1,y,j+1-u]:dx===-1?[i,y,j+u]:dz===1?[i+u,y,j+1]:[i+1-u,y,j],cl=y=>mixc(bot,top,Math.min(1,y/h)),T=k=>TX[sty+'_'+k];
    const pk=(...a)=>a[R()*a.length|0];
    for(let f=0,y0=0;y0<h-.02;f++,y0=f*FH){const y1=Math.min(h,y0+FH),fr=(y1-y0)/FH;let k;
     if(f===0&&dz===1&&i===b.door&&!b.nodoor)k=R()<.3?'d_open':'d_'+b.type;
     else if(fr<.9||f>=b.floors)k='plain'+(R()*2|0);
     else{const r=R();
      if(b.st===2)k=r<.7?'burnwin':'burnwall';
      else if(b.st===1)k=r<.3?'hole0':r<.5?'broken0':r<.65?'board0':r<.75?'crack0':r<.85?'glass1':'plain0';
      else k=r<.12?'hole'+(R()*2|0):r<.26?'broken0':r<.36?'board0':r<.46?'shutter0':r<.56?'curtain0':r<.62?'crack0':r<.66?'graf0':(f===0&&r<.7)?'vines0':'glass'+(R()*2|0)}
     mb.tq(PT(0,y0),PT(1,y0),PT(1,y1),PT(0,y1),cl(y0),cl(y0),cl(y1),cl(y1),[i+.5,y0,j+.5],T(k),fr)}
    if(R()<.16){const u0=.05+R()*.4;face(u0,u0+.3+R()*.4,.04,.25+R()*.7,R()<.5?H('#6b4033'):mulc(wallC,.5))}
    if(dz===1&&i===b.door&&!b.nodoor){const aw={market:H('#3f5f3a'),ofis:H('#2c3c5c'),depo:H('#6a6c6e'),ev:null}[b.type];
     if(aw){const ac=b.st===2?mulc(aw,.3):aw;mb.box(i-.25,1.4,j+1,i+1.25,1.5,j+1.5,ac,{ao:.8});for(let q=0;q<4;q++)mb.box(i-.25+q*.4,1.4,j+1.5,i-.25+q*.4+.2,1.5,j+1.52,mulc(ac,1.3))}
     else mb.box(i+.1,0,j+1,i+.9,.1,j+1.35,H('#6a675f'),{ao:.8})}
    continue}
   for(let f=0;f<b.floors;f++){
    const y0=f*FH+.55,y1=y0+.62;if(y1>h-.12)break;
    if(f===0&&dz===1&&i===b.door&&!b.nodoor){ // door
     const dcm={ev:mulc(WOOD,.8+R()*.3),market:H('#1b2b29'),ofis:H('#1d2538'),depo:H('#5a5c5f')};
     const dc=R()<.3?HOLE:dcm[b.type];face(.2,.8,0,1.3,dc);face(.16,.84,1.3,1.38,mulc(wallC,.7));
     const aw={market:H('#3f5f3a'),ofis:H('#2c3c5c'),depo:H('#6a6c6e'),ev:null}[b.type];
     if(aw){const ac=b.st===2?mulc(aw,.3):aw;mb.box(i-.25,1.4,j+1,i+1.25,1.5,j+1.5,ac,{ao:.8});for(let q=0;q<4;q++)mb.box(i-.25+q*.4,1.4,j+1.5,i-.25+q*.4+.2,1.5,j+1.52,mulc(ac,1.3))}
     else mb.box(i+.1,0,j+1,i+.9,.1,j+1.35,H('#6a675f'),{ao:.8});
     continue}
    const r=R();
    if(r<.3){face(.27,.73,y0,y1,HOLE)}
    else if(r<.55){face(.27,.73,y0,y1,GLASS);const pc=mulc(WOOD,.9+R()*.4);for(let p=0;p<3;p++){const py=y0+.08+p*.2;face(.2,.8,py,py+.12,pc)}}
    else{face(.27,.73,y0,y1,mulc(GLASS,1.2+R()*.6))}
    face(.22,.78,y0-.07,y0,mulc(wallC,.75)); // sill
    if(b.st===2&&r<.55)face(.25,.75,y1,Math.min(h-.05,y1+.6),SOOT,wallC); // soot
   }
   if(R()<.16){const u0=.05+R()*.4;face(u0,u0+.3+R()*.4,.04,.25+R()*.7,R()<.5?H('#6b4033'):mulc(wallC,.5))}
   if(R()<.07)face(.05,.65,.05,Math.min(h-.1,1.5),H('#3a5226'),H('#4a6430'));
  }
  // parapet
  if(h>=b.h-.01){const pc=mulc(roofC,1.15);
   if(hAt(i+1,j)===0)mb.box(i+.9,h,j,i+1,h+.16,j+1,pc);if(hAt(i-1,j)===0)mb.box(i,h,j,i+.1,h+.16,j+1,pc);
   if(hAt(i,j+1)===0)mb.box(i,h,j+.9,i+1,h+.16,j+1,pc);if(hAt(i,j-1)===0)mb.box(i,h,j,i+1,h+.16,j+.1,pc)}
 }
 if(b.island){const o=.35,y=b.h,yp=y+Math.min(b.w,b.d)*.3+.5,rc=b.roof,rd=mulc(rc,.78),gw=mulc(wallC,.95);
  if(b.w>=b.d){const x0=b.x-o,x1=b.x+b.w+o,zc=b.z+b.d/2,zs=b.z+b.d+o,zn=b.z-o;
   mb.quad([x0,yp,zc],[x1,yp,zc],[x1,y,zs],[x0,y,zs],rc,rc,rd,rd,[b.x,y,b.z]);mb.quad([x0,y,zn],[x1,y,zn],[x1,yp,zc],[x0,yp,zc],rd,rd,rc,rc,[b.x,y,b.z]);
   mb.quad([b.x,y,b.z+b.d],[b.x,y,b.z],[b.x,yp,zc],[b.x,yp,zc],gw,gw,gw,gw,[b.x,y,zc]);mb.quad([b.x+b.w,y,b.z],[b.x+b.w,y,b.z+b.d],[b.x+b.w,yp,zc],[b.x+b.w,yp,zc],gw,gw,gw,gw,[b.x,y,zc])}
  else{const z0=b.z-o,z1=b.z+b.d+o,xc=b.x+b.w/2,xw=b.x-o,xe=b.x+b.w+o;
   mb.quad([xw,y,z0],[xc,yp,z0],[xc,yp,z1],[xw,y,z1],rd,rc,rc,rd,[b.x,y,b.z]);mb.quad([xc,yp,z0],[xe,y,z0],[xe,y,z1],[xc,yp,z1],rc,rd,rd,rc,[b.x,y,b.z]);
   mb.quad([b.x+b.w,y,b.z+b.d],[b.x,y,b.z+b.d],[xc,yp,b.z+b.d],[xc,yp,b.z+b.d],gw,gw,gw,gw,[xc,y,b.z]);mb.quad([b.x,y,b.z],[b.x+b.w,y,b.z],[xc,yp,b.z],[xc,yp,b.z],gw,gw,gw,gw,[xc,y,b.z])}}
 // rooftop props
 if(!b.island&&b.st!==1&&R()<.6){const tx=b.x+1+R()*(b.w-2),tz=b.z+1+R()*(b.d-2);const rust=H('#7a4a2e');mb.cyl('y',tx,b.h,tz,.35,.7,8,rust,mulc(rust,1.2));for(const [a,c] of[[-.25,-.25],[.25,.25]])mb.box(tx+a-.03,b.h,tz+c-.03,tx+a+.03,b.h+.1,tz+c+.03,rust)}
 if(R()<.5){const ax=b.x+.5+R()*(b.w-1),az=b.z+.5+R()*(b.d-1),ah=BH[id(Math.floor(ax),Math.floor(az))];mb.cbox(ax,ah,az,.5,.3,.4,H('#8d8c86'))}
 // rubble around ruined/burned
 const rubN=b.st===1?18:b.st===2?8:3;
 for(let k=0;k<rubN;k++){const side=R()*4|0;let x,z;
  if(side===0){x=b.x-R()*1.2;z=b.z+R()*b.d}else if(side===1){x=b.x+b.w+R()*1.2;z=b.z+R()*b.d}else if(side===2){x=b.x+R()*b.w;z=b.z-R()*1.2}else{x=b.x+R()*b.w;z=b.z+b.d+R()*1.2}
  const s=.15+R()*.4,col=R()<.6?mulc(wallC,.55+R()*.25):H('#4f4b45');
  const prev=mb.push(chain(m4.T(x,0,z),m4.Ry(R()*6.28),m4.Rz((R()-.5)*.6)));mb.box(-s,-.05,-s*.7,s,s*.8,s*.7,col,{ao:.7});mb.m=prev}
 // sign board on front
 if(b.st!==1&&R()<.55){const sc=[H('#6b3a2c'),H('#33504a'),H('#4a4a6a'),H('#7a6a3a')][R()*4|0];const y=FH-.05;mb.box(b.x+.3,y,b.z+b.d,b.x+b.w-.3,y+.42,b.z+b.d+.1,mulc(sc,.7+R()*.3))}
}
function buildSea(gl){
 const sb=new MB(),S=N,st=2,sh=H('#5fb8b2'),dp=H('#1a5876'),foam=H('#dff3ec'),x0=-40,x1=S+40,z0=-40,z1=S;
 const col=(x,z)=>{const d=sD(x,z,S),k=clamp(-d/10,0,1),n=vn(x*.2,z*.2)*.12+.94;let c=mixc(sh,dp,Math.pow(k,.7));c=mixc(foam,c,clamp(-d/1.6,0,1));return mulc(c,n)};
 for(let z=z0;z<z1;z+=st)for(let x=x0;x<x1;x+=st){
  const d0=sD(x,z,S),d1=sD(x+st,z,S),d2=sD(x,z+st,S),d3=sD(x+st,z+st,S);if(Math.min(d0,d1,d2,d3)>1.5)continue;
  sb.quad([x,-.02,z],[x,-.02,z+st],[x+st,-.02,z+st],[x+st,-.02,z],col(x,z),col(x,z+st),col(x+st,z+st),col(x+st,z),[x,-1,z])}
 return sb.up(gl)}
const CK=32;let CHK=[],CHN=1;
function buildStatic(gl){
 CHN=Math.ceil(N/CK);const mbs=new Array(CHN*CHN).fill(null),glob=new MB();
 const mbAt=(x,z)=>{const cx=Math.max(0,Math.min(CHN-1,Math.floor(x/CK))),cz=Math.max(0,Math.min(CHN-1,Math.floor(z/CK))),k=cz*CHN+cx;return mbs[k]||(mbs[k]=Object.assign(new MB(),{auto:1}))};
 const R=mulberry32(77);
 const hs=new Set();for(let cz=0;cz*CK<N;cz++)for(let cx=0;cx*CK<N;cx++){if((cx*CK<OX+CITY+CK&&(cx+1)*CK>OX-CK&&cz*CK<OZ+FOREST_Z+CK&&(cz+1)*CK>OZ-CK&&CITY>8)||(Math.abs((cx+.5)*CK-PC.x)<CK*1.2&&Math.abs((cz+.5)*CK-PC.z)<CK*1.2))hs.add(cz*CHN+cx)}
 for(const p of PATH)hs.add(Math.floor(p[1]/CK)*CHN+Math.floor(p[0]/CK));
 buildGround(mbAt,glob,(cx,cz)=>hs.has(cz*CHN+cx));SEAM=ISL?buildSea(gl):null;if(ROAD.length)buildRoads(mbAt,R);
 for(const b of buildings)buildBuilding(mbAt(b.x,b.z),b);
 if(typeof buildVehicles!=="undefined")buildVehicles(mbAt);
 if(typeof buildProps!=="undefined")buildProps(mbAt);
 CHK=[];for(let k=0;k<mbs.length;k++)if(mbs[k])CHK.push({m:mbs[k].up(gl),x0:(k%CHN)*CK,z0:Math.floor(k/CHN)*CK});
 return glob.up(gl)}
