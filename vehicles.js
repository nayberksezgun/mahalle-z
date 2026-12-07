// ===== Vehicles: cars (normal / burned / wrecked) and trucks =====
const CARC=['#7a3a2e','#3f5566','#8a8370','#4c5c3e','#9c9a92','#6b5a3a'].map(H);
const RUST=H('#6e3f24'),CHAR=H('#141211'),TIRE=H('#1b1b1b'),RIM=H('#55534f');
function rusty(c,R,amt){return mixc(c,RUST,clamp(amt*(.4+R()*.8),0,1))}
function carMesh(mb,R,v,col){
 // v: 0 normal, 1 burned, 2 wrecked. local: length along z (front +z), centered
 const L=1.28,Wd=.6,burn=v===1;
 const body=burn?mixc(CHAR,RUST,R()*.22):rusty(col,R,.35);
 const lowY=burn?.08:.22;
 const crushF=v===2?.45:0;
 // lower body hexa
 const X=window.TX,TD=X?{top:X.car_hood,s:[null,X.car_door,null,X.car_door]}:null;
 mb.thexa([[-Wd,lowY,-L],[Wd,lowY,-L],[Wd,lowY,L-crushF],[-Wd,lowY,L-crushF],[-Wd,.66,-L+.05],[Wd,.66,-L+.05],[Wd,.62-crushF*.4,L-.12-crushF],[-Wd,.62-crushF*.4,L-.12-crushF]],body,{ao:.7,sides:[mulc(body,.9),body,mulc(body,.95),body]},TD);
 // cabin
 const g=burn?H('#0c0b0a'):v===2?H('#1c2326'):H('#2a3740');
 const cy0=.64-crushF*.3,cy1=burn?1.0:1.08-crushF*.35;
 const CP=[[-Wd+.04,cy0,-.82],[Wd-.04,cy0,-.82],[Wd-.04,cy0,.38-crushF*.5],[-Wd+.04,cy0,.38-crushF*.5],[-Wd+.1,cy1,-.62],[Wd-.1,cy1,-.62],[Wd-.1,cy1,.08-crushF*.4],[-Wd+.1,cy1,.08-crushF*.4]];
 if(X&&!burn)mb.thexa(CP,body,{top:mulc(body,1.05)},{top:X.car_roof,s:[X.car_glass,X.car_win,X.car_glass,X.car_win]});
 else mb.hexa(CP,g,{top:burn?mulc(body,.8):mulc(body,1.05)});
 // pillars
 const pc=mulc(body,.85);
 for(const sx of[-1,1]){mb.box(sx*(Wd-.12)-.03,cy0,-.84,sx*(Wd-.12)+.03,cy1,-.76,pc);}
 // bumpers / lights
 if(!burn){mb.box(-Wd,.2,L-crushF-.04,Wd,.34,L-crushF+.06,H('#3c3c3a'));mb.box(-Wd,.2,-L-.06,Wd,.34,-L+.02,H('#3c3c3a'));
  if(v===0){for(const sx of[-1,1]){mb.box(sx*.42-.1,.44,L-.1,sx*.42+.1,.54,L-.05,H('#c9c2a0'));mb.box(sx*.45-.08,.46,-L-.02,sx*.45+.08,.56,-L+.02,H('#7a2620'))}}}
 // wheels
 const wh=[[-.62,.85],[.62,.85],[-.62,-.85],[.62,-.85]];
 wh.forEach(([x,z],k)=>{
  if(burn){mb.cyl('x',x*.95,.13,z,.14,.1,8,RIM);return}
  if(v===2&&k===0)return;
  mb.cyl('x',x,.24,z,.24,.18,8,TIRE,RIM)});
 // rust / soot patches
 for(let k=0;k<(burn?5:3);k++){const sx=R()<.5?-1:1,z=(R()-.5)*1.8,y=.3+R()*.25;mb.box(sx*Wd-.005+(sx>0?0:-.0),y,z,sx*Wd+sx*.012,y+.12+R()*.1,z+.2+R()*.3,burn?H('#4a2a18'):RUST)}
 if(v===2){mb.box(-.3,.62-crushF*.4,L-.6,.25,.68,L-.2,mulc(body,.8))} // buckled hood
}
function truckMesh(mb,R,tip){
 const cabC=rusty([H('#8a3b2a'),H('#2f4a5e'),H('#a09a88')][R()*3|0],R,.4);
 const conC=rusty([H('#7c3028'),H('#3a5a6e'),H('#b8b2a2'),H('#4f6a3c')][R()*4|0],R,.3);
 // chassis
 mb.box(-.55,.35,-3.9,.55,.6,3.8,H('#232220'));
 // cab
 mb.hexa([[-.72,.5,2.5],[.72,.5,2.5],[.72,.5,3.85],[-.72,.5,3.85],[-.72,2.2,2.5],[.72,2.2,2.5],[.72,2.05,3.55],[-.72,2.05,3.55]],cabC,{ao:.6});
 mb.quad([-.62,1.45,3.73],[.62,1.45,3.73],[.62,1.98,3.57],[-.62,1.98,3.57],H('#1e272b'),null,null,null,[0,1.2,3]);
 for(const sx of[-1,1])mb.quad([sx*.725,1.45,2.75],[sx*.725,1.45,3.45],[sx*.725,1.95,3.4],[sx*.725,1.95,2.8],H('#1e272b'),null,null,null,[0,1.5,3.1]);
 mb.box(-.72,.4,3.85,.72,.75,3.98,H('#3a3a38'));mb.box(-.5,.8,3.86,.5,1.3,3.9,H('#2c2c2a'));
 // container with ribs
 mb.box(-.75,.62,-3.95,.75,2.65,2.35,conC,{ao:.6});
 for(let z=-3.7;z<2.3;z+=.5){for(const sx of[-1,1])mb.box(sx*.75-.02,.66,z,sx*.75+.02,2.6,z+.08,mulc(conC,.78))}
 mb.box(-.78,2.62,-3.97,.78,2.7,2.37,mulc(conC,.85));
 // rear: open door
 mb.quad([-.7,.65,-3.96],[.7,.65,-3.96],[.7,2.6,-3.96],[-.7,2.6,-3.96],H('#090909'),null,null,null,[0,1.6,0]);
 mb.box(.7,.65,-3.96,.78,2.6,-3.9,mulc(conC,.7));
 const prev=mb.push(chain(m4.T(-.75,0,-3.98),m4.Ry(-1.9)));mb.box(0,.66,-.06,.74,2.58,0,mulc(conC,.9));mb.m=prev;
 // wheels
 for(const z of[3.1,-1.9,-2.8])for(const sx of[-1,1])mb.cyl('x',sx*.68,.38,z,.38,.3,10,TIRE,RIM);
 // some cargo spilled
 for(let k=0;k<4;k++){const x=(R()-.5)*1.6,z=-4.4-R()*1.4;const c=[H('#7a6040'),H('#5a5a52')][R()*2|0];const p2=mb.push(chain(m4.T(x,0,z),m4.Ry(R()*6)));mb.box(-.22,0,-.18,.22,.32,.18,c,{ao:.7});mb.m=p2}
}
function placeVehicles(sp){
 const R=mulberry32(sp.seed+808),FC=CITY*FOREST_Z/1408;
 if(CITY<14)return;
 const used=[];
 const okPos=(x,z,r)=>!nearExit(x,z,6.5)&&!(sp.start&&z>11&&z<16&&x>6&&x<40)&&used.every(u=>Math.hypot(u[0]-x,u[1]-z)>u[2]+r+.4);
 // trucks
 const nT=Math.max(1,Math.round(3*FC));
 for(let t=0,k=0;t<400&&k<nT;t++){const vert=R()<.5,rc=ROADC[R()*ROADC.length|0],al=6+R()*((vert?FOREST_Z:CITY)-12);
  if(ROAD.includes(Math.floor(al))||ROAD.includes(Math.floor(al+4.4))||ROAD.includes(Math.floor(al-4.4)))continue;
  const x=vert?rc+OX+.4:al+OX,z=vert?al+OZ:rc+OZ+.05,yaw=vert?(R()<.5?0:3.14):(R()<.5?1.57:-1.57);
  if(!okPos(x,z,4.4)||hmAt(x,z)>0)continue;k++;
  trucks.push({x,z,yaw,seed:R()*1e6|0});used.push([x,z,4.4]);
  markOBB(x,z,8,1.6,yaw,2.7,1);
  const lx=x-Math.sin(yaw)*4.5,lz=z-Math.cos(yaw)*4.5;lootables.push({x:lx,z:lz,kind:'truck',full:true,r:1.8,name:'Tır'})}
 // cars
 let n=0;const nMax=Math.round(24*FC);
 for(let t=0;t<3000*FC&&n<nMax;t++){
  const road=ROADC[R()*ROADC.length|0],lane=road+(R()<.5?-.95:.95)+.5,vert=R()<.5,along=2+R()*((vert?FOREST_Z-3:CITY)-4);
  if(ROAD.includes(Math.floor(along)))continue;
  const x=vert?lane+OX:along+OX,z=vert?along+OZ:lane+OZ;
  if(!okPos(x,z,1.5)||nearExit(x,z,6.5)||cars.some(q=>Math.hypot(q.x-x,q.z-z)<5.2))continue;
  const v=R()<.4?0:R()<.55?1:2;
  const yaw=(vert?0:1.5708)+(R()<.5?0:3.1416)+(R()-.5)*(v===2?.8:.3);
  const c=CARC[R()*CARC.length|0];
  cars.push({x,z,yaw,v,c,seed:R()*1e6|0});used.push([x,z,1.4]);n++;
  markOBB(x,z,2.6,1.25,yaw,v===1?.75:1,1);
  if(v===0&&R()<.7)lootables.push({x:x-Math.sin(yaw)*1.7,z:z-Math.cos(yaw)*1.7,kind:'car',full:true,r:1.1,name:'Bagaj'});
 }
 // a few cars parked on sidewalks / lots
 for(let t=0;t<200*FC&&n<nMax+10*FC;t++){const s=SIDE[R()*SIDE.length|0],k=2+R()*(CITY-4),vert=R()<.5,x=vert?s+.5+OX:k+OX,z=vert?k+OZ:s+.5+OZ;
  if(ROAD.includes(Math.floor(k))||inForest(x,z)||z-OZ>=FOREST_Z-.4||hmAt(x,z)>0||!okPos(x,z,1.5)||cars.some(q=>Math.hypot(q.x-x,q.z-z)<5.2))continue;
  const v=R()<.5?1:2,yaw=(vert?0:1.57)+(R()-.5)*1.2;cars.push({x,z,yaw,v,c:CARC[R()*6|0],seed:R()*1e6|0});used.push([x,z,1.4]);n++;markOBB(x,z,2.6,1.25,yaw,.9,1)}
}
function buildVehicles(mbAt){
 for(const c of cars){const mb=mbAt(c.x,c.z),R=mulberry32(c.seed);
  const roll=c.v===2?(R()-.5)*.25:c.v===1?(R()-.5)*.08:0;
  const prev=mb.push(chain(m4.T(c.x,0,c.z),m4.Ry(c.yaw),m4.Rz(roll)));carMesh(mb,R,c.v,c.c);mb.m=prev;
  if(c.v===2){ // detached door + glass bits
   const a=c.yaw+1.2+R(),dx=c.x+Math.cos(a)*1.3,dz=c.z+Math.sin(a)*1.3;const p2=mb.push(chain(m4.T(dx,0,dz),m4.Ry(R()*6),m4.Rx(-1.5)));mb.box(-.35,0,-.02,.35,.5,.04,rusty(c.c,R,.3));mb.m=p2;
   for(let k=0;k<6;k++){const gx=c.x+(R()-.5)*2.4,gz=c.z+(R()-.5)*2.4;mb.box(gx,0,gz,gx+.06,.012,gz+.05,H('#9fb3b8'))}}
 }
 for(const t of trucks){const mb=mbAt(t.x,t.z),R=mulberry32(t.seed);const prev=mb.push(chain(m4.T(t.x,0,t.z),m4.Ry(t.yaw)));truckMesh(mb,R);mb.m=prev}
}
