// ===== World of regions: 4x4 grid, each region is generated from the world seed =====
const RGN=4,RMIN=128,RMAX=192;
let PK=-1,PRISONC=null,BOATS=[],SUNK=[],CAPT=[],BOATFIX=0,CAMM=1,CZ=0,ZR=null,ZF=null,ZIP=null,PATH=[],SIGNS=[],WSEED=1,START_KEY=5,CUR_KEY=5,WORLD=null;
const _rb={},_re={};
const WSEED0=30901938,RNAMES=['Sisli Koru','Kurt Deresi','Fabrika','Panematikos','Karanlık Koru','Kıyı Köyü','Sessiz Vadi','Korkuteli','Çamlıbel','Hapishane','Belediye','Yaban Tepe','Yeşilköy','Değirmendere','Sarıkaya','Sarnıç']; // hikâye yılanı: 6 Sessiz Vadi > 7 Korkuteli > 3 Panematikos > 2 Fabrika > 1 Kurt Deresi > 0 Sisli Koru > 4 Karanlık Koru > 8 Çamlıbel > 9 Hapishane > 5 Burgaz (ada). Komşu bölgeler arası geçit yalnızca yılan boyunca açık (MAPOFF).
function setWorldSeed(ws){PK=-1;WSEED=ws>>>0;for(const o of[_rb,_re])for(const k in o)delete o[k];const R=mulberry32(WSEED+17);START_KEY=(1+(R()*2|0))*RGN+1+(R()*2|0);CUR_KEY=START_KEY}
function roadCs(D){const a=[];for(let p=12;p+2<D;p+=17)a.push(p+1.5);return a}
function baseSpec(k){
 if(_rb[k])return _rb[k];
 const R=mulberry32(WSEED*31+k*7919+1),S1=RMIN+2*(R()*((RMAX-RMIN)/2+1)|0),start=k===START_KEY,isl=k===START_KEY-1&&k%RGN<RGN-1,S=isl?192:S1,r=R();
 let biome=start?'start':isl?'island':r<.3?'city':r<.6?'mixed':'forest',cw=0,ch=0;
 const Km=Math.floor((S-34)/17);
 if(start){cw=44;ch=32}
 else if(isl){cw=0;ch=0}
 else if(biome==='city'){cw=10+17*(3+(R()*(Km-2)|0));ch=10+17*(3+(R()*(Km-2)|0))}
 else if(biome==='mixed'){cw=10+17*(2+(R()<.4?1:0));ch=10+17*(2+(R()<.4?1:0))}
 let ox=0,oz=0;
 if(!start&&!isl&&cw>0){const mx=Math.max(0,S-2-cw-(biome==='city'?0:0)),mz=Math.max(0,S-2-ch);ox=Math.round(R()*mx);oz=Math.round(R()*mz);if(R()<.35)ox=0;if(R()<.35)oz=0}
 let pc;
 if(start)pc={x:Math.round(S*.53),z:S-7};
 else if(isl)pc={x:ISLP.pc[0],z:ISLP.pc[1]};
 else{pc={x:S-22,z:S-22};for(let t=0;t<60;t++){const x=20+R()*(S-40),z=20+R()*(S-40);if(x<ox-16||x>=ox+cw+16||z<oz-16||z>=oz+ch+16){pc={x:Math.round(x),z:Math.round(z)};break}}}
 const pond={x:pc.x-9.5,z:pc.z-5,rx:2.9,rz:2};
 const sign=cw>28&&ch>=20?{x:21.5+ox,z:15.55+oz}:{x:-99,z:-99};
 {const mo=typeof MAPOV!=='undefined'&&MAPOV&&MAPOV[k];if(mo&&mo.pc&&mo.pc.length>1)pc={x:Math.round(mo.pc[0]),z:Math.round(mo.pc[1])}} // haritada elle seçilen başlangıç
 const plot=start?{x0:pc.x-4,z0:pc.z-4,x1:pc.x+4,z1:pc.z+4}:{x0:0,z0:0,x1:0,z1:0};
 const camp=(k===START_KEY&&start)?(()=>{const mo=(typeof MAPOV_CAMPREF!=='undefined'&&MAPOV_CAMPREF&&MAPOV_CAMPREF[k])||(typeof MAPOV!=='undefined'&&MAPOV&&MAPOV[k]),obs=[];if(mo){for(const c of mo.c||[])obs.push([c[1],c[2],24]);for(const u of mo.u||[])obs.push([u[0],u[1],12]);for(const b of mo.b||[])obs.push([b.x+b.w/2,b.z+b.d/2,Math.max(b.w,b.d)/2+11]);for(const rv of mo.rv||[])for(const q of rv.p)obs.push([q[0],q[1],(rv.w||7)/2+16])}let best=null,bs=-1;for(const [fx,fz] of[[.44,102],[.4,100],[.52,104],[.3,106],[.6,100],[.36,112]]){const x=Math.round(S*fx),z=fz,sc=obs.reduce((m,o)=>Math.min(m,Math.hypot(x-o[0],z-o[1])-o[2]),1e9);if(sc>0)return{x,z};if(sc>bs){bs=sc;best={x,z}}}return best})():null; // kamp nehrin orman (guney) yakasinda, baslangicin kuzeyinde, elle konan kamplardan uzak
 const ponds=[];if(!start&&!isl){const np=1+(R()*2.3|0),shp=[[5.5,3.2,.2],[3.6,3.6,.05],[7,2.4,.3],[4.4,2.8,.12]];
  for(let i=0;i<np;i++)for(let t=0;t<50;t++){if(camp&&i===0&&t>0)break;const sh=shp[R()*shp.length|0];let x=16+R()*(S-32),z=16+R()*(S-32);
   if(camp&&i===0){x=camp.x+3;z=camp.z+15;if(z>S-10)z=camp.z-16;ponds.push({x,z,rx:5.5,rz:3.2,rot:.5,lob:.2,ph:1.3});continue}
   else if(x>ox-14&&x<ox+cw+14&&z>oz-14&&z<oz+ch+14)continue;
   if(Math.hypot(x-pc.x,z-pc.z)<16||Math.hypot(x-pond.x,z-pond.z)<12||ponds.some(p=>Math.hypot(p.x-x,p.z-z)<20))continue;
   ponds.push({x,z,rx:sh[0],rz:sh[1],rot:R()*3.14,lob:sh[2],ph:R()*6});break}}
 const name=isl?'Burgaz':start?'Sessiz Vadi':RNAMES[k]||'Bölge';
 return _rb[k]={ponds,camp,k,S,island:isl,biome,cw,ch,ox,oz,pc,pond,sign,plot,name,start,seed:(WSEED+k*1000003)>>>0}}
// gates on the edge between a (upper/left) and b (lower/right); c = coordinate along the edge, identical on both sides
function edgeCs(a,b,vert){
 const key=a+'_'+b;if(_re[key])return _re[key];
 const A=baseSpec(a),B=baseSpec(b),m=Math.min(A.S,B.S)-10,R=mulberry32(WSEED*13+a*97+b*89);
 let cs=[];const D=vert?B.cw:B.ch,sh=vert?B.ox:B.oz;
 if(D>=26)cs=roadCs(D).map(c=>c+sh).filter(c=>c<m).slice(0,3);
 if(!cs.length){const ng=1+(R()*2.2|0);for(let i=0;i<ng;i++)cs.push(Math.round(14+(i+.1+R()*.7)*(m-14)/ng))}
 return _re[key]=cs}
function rOff(k){return k!==START_KEY&&typeof MAPOFF!=='undefined'&&Array.isArray(MAPOFF)&&MAPOFF.indexOf(k)>=0} // haritada kapatilan bolge
function regGates(k,off){
 if(off)return[];const rx=k%RGN,ry=k>>2,S=baseSpec(k).S,g=[];
 if(ry>0&&!rOff(k-RGN))for(const c of edgeCs(k-RGN,k,true))g.push({side:'n',c,x:c,z:2});
 if(ry<RGN-1&&!rOff(k+RGN))for(const c of edgeCs(k,k+RGN,true))g.push({side:'s',c,x:c,z:S-2});
 if(rx>0&&k!==START_KEY&&!rOff(k-1))for(const c of edgeCs(k-1,k,false))g.push({side:'w',c,x:2,z:c});
 if(rx<RGN-1&&k!==START_KEY-1&&!rOff(k+1))for(const c of edgeCs(k,k+1,false))g.push({side:'e',c,x:S-2,z:c});
 return g}
function prisonKey(){if(PK>=0)return PK;if(START_KEY===6)return PK=9; // hikâyedeki Hapishane parseli
 const sx=START_KEY%RGN,sy=START_KEY>>2;let best=-1,bs=-1;
 for(const forest of[true,false]){if(best>=0)break;for(let k=0;k<RGN*RGN;k++){if(k===START_KEY||k===START_KEY-1||k===START_KEY-RGN||rOff(k))continue;const s=baseSpec(k);if(forest?s.biome!=='forest':s.biome==='city')continue;
  const dx=Math.abs(k%RGN-sx),dy=Math.abs((k>>2)-sy),sc=dx+dy+Math.max(dx,dy)*.01;if(sc>bs){bs=sc;best=k}}}
 return PK=best}
function campNPCs(c){
 const mk=(id,nm,dx,dz,fx,fz,g,jk,skin,hair,hi,tool)=>CAPT.push({x:c.x+dx,z:c.z+dz,y:0,fx,fz,walk:0,mv:0,camp:1,id,nm,tool,look:{g,job:1,jobObj:CAMPJ[jk],ck:jk,skin:H(skin),hair:H(hair),si:1,hi,nohat:true}});
 mk('hatice','HATİCE HANIM',-1.8,1.3,.7,-.6,'f','hat','#d8a47e','#8a8a90',3);
 mk('cemal','CEMAL AMCA',2.0,.9,-.8,-.5,'m','cem','#c89878','#cfcfd2',3,'sopa');
 mk('zeynep','ZEYNEP',-3.6,-.4,.9,.3,'f','zey','#b98a68','#3a2a22',1);
 mk('ali','ALİ',3.8,2.8,-.7,-.7,'m','ali','#d8a47e','#5a3a22',0);
 mk('murat','MURAT',7,2,-1,0,'m','mur','#c89878','#2a2018',2,'sopa');const hm=CAPT[CAPT.length-1];CAPT.forEach(q=>{if(q.camp)q.cc={x:c.x,z:c.z}})}
function genRegion(k,noGates){
 const sp=Object.assign({},baseSpec(k),{gates:regGates(k,noGates)});
 const ov=(typeof MAPOV!=='undefined'&&MAPOV&&MAPOV[k])||null;if(ov&&ov.p)sp.ponds=ov.p.map(p=>Object.assign({},p)); // el yapımı göller
 CUR_KEY=k;PATH=[];if(sp.start&&sp.ch<N-30){const pc=sp.pc,sx=pc.x-5,sz=pc.z-15,pts=[[30.5,sp.ch],[33.5,sp.ch+13],[sx-6,sz-8],[sx,sz],[pc.x-1,pc.z-6],[pc.x,pc.z-3]];for(let t=0;t<=1.0001;t+=.01){const q=t*(pts.length-1),i=Math.min(pts.length-2,Math.floor(q)),f=q-i,a=pts[i],b=pts[i+1];PATH.push([a[0]+(b[0]-a[0])*f+Math.sin(t*14)*1.4*Math.min(1,t*6),a[1]+(b[1]-a[1])*f])}}
 BOATS=[];SUNK=[];CAPT=[];BAYZ=-1;if(sp.start){const bz=Math.min(sp.S-20,sp.ch+18);sp.bay={z:bz};BAYZ=bz;let px=9;for(let x=0;x<30;x+=.5)if(sD(x,bz,sp.S)>1.5){px=x;break}sp.pier={px:px+.6,pz:bz,yaw:1.5708,x0:px-13.4,x1:px+1.8,z0:bz-1.2,z1:bz+1.2};BOATS.push({x:px-4.6,z:bz+2.1,ax:px-2.6,az:bz,sea:1,start:1});if(window.FAZ4)CAPT.push({x:px-1.1,z:bz-.5,y:.4,fx:-.45,fz:.9,walk:0,mv:0,look:{g:'m',job:1,jobObj:CAPJOB,skin:H('#d8a47e'),hair:H('#cfcfd2'),si:1,hi:3,nohat:false}})}
 if(sp.island){let px=sp.S-1;const pz=ISLP.pz;sp.jetty={z:ISLP.jz};for(let x=sp.S;x>0;x-=.5)if(sD(x,pz,sp.S)>1.5){px=x;break}sp.pier={px:px-1,pz,yaw:0,x0:px-2,x1:px+13.8,z0:pz-7.6,z1:pz+7.6};BOATS.push({x:px+15.4,z:pz,ax:px+12.4,az:pz,yaw:0,dock:1});
  const tn=[[.8,.9,1],[1,.85,.8],[.85,1,.9],[1,1,.85],[.9,.85,1],[.8,.95,1]],rr=mulberry32(sp.seed+4242);let q=0;
  const rowN=[],rowS=[];for(let k=0;k<9;k++){rowN.push([px+1+k*1.45,pz-9.7]);rowS.push([px+1+k*1.45,pz+9.7])}
  for(const [x0,z0] of rowN.concat(rowS)){const x=x0+(rr()-.5)*.2,z=z0+(rr()-.5)*.25;if(sD(x,z,sp.S)>-1.5)continue;SUNK.push({x,z,yaw:(rr()-.5)*.3+(z0>pz?3.1416:0),tilt:(rr()-.5)*.9,pitch:.1+rr()*.3,sink:.24+rr()*.1,tint:tn[q++%6]})}
  SUNK.push({x:px+18.8,z:pz+1,yaw:0,tilt:.16,pitch:.05,sink:1.45,tint:[1,1,1],vapur:1})}
 if(sp.camp)campNPCs(sp.camp);
 {const pk=!sp.start&&!sp.island&&k===prisonKey();sp.prison=pk?{x:Math.round(sp.S/2),z:Math.round(sp.S/2)}:null;PRISONC=sp.prison;if(pk){sp.ponds=(sp.ponds||[]).filter(p=>Math.abs(p.x-sp.prison.x)>62||Math.abs(p.z-sp.prison.z)>50);if(sp.pond&&Math.abs(sp.pond.x-sp.prison.x)<64&&Math.abs(sp.pond.z-sp.prison.z)<52)sp.pond={x:-99,z:-99,rx:sp.pond.rx,rz:sp.pond.rz};CAPT.push({x:sp.prison.x-19.5,z:sp.prison.z-19.4,y:0,fx:0,fz:1,walk:0,mv:0,camp:1,id:'kemal',nm:'MAHKUM KEMAL',look:{g:'m',job:1,jobObj:PRIJ.pris,ck:'pris',skin:H('#c89878'),hair:H('#2a2218'),si:1,hi:1,nohat:true}})}}
 SIGNS=[];if(sp.sign.x>0)SIGNS.push({x:sp.sign.x,z:sp.sign.z,t:'ŞEHİR MERKEZİ',s:1});if(sp.start)SIGNS.push({x:Math.max(8,Math.min(sp.S-8,sp.pc.x-(ov&&ov.rv?5:37))),z:Math.max(8,Math.min(sp.S-8,sp.pc.z-(ov&&ov.rv?27:76))),t:'ŞEHİR MERKEZİ ↖',arrow:1,s:.8});ZIP=null;
genWorld(sp);if(typeof applyTerrainOV==='function')applyTerrainOV(k);if(typeof rivBuild==='function'){rivBuild(sp);valleyBuild(sp)}if(sp.prison)prisonReserve(sp);placeVehicles(sp);placeNature(sp);placeExtras(sp);placeProps(sp);if(sp.prison)placePrison(sp);if(typeof placeCamps==='function')placeCamps(sp);if(typeof placeLoots==='function')placeLoots(sp);if(typeof elifPlace==='function')elifPlace(sp);if(sp.camp&&typeof campClear==='function')campClear(sp.camp);
for(const g of SIGNS)markRect(g.x-2.2*g.s,g.z-.2,g.x+2.2*g.s,g.z+.2,0,1);
return sp}
