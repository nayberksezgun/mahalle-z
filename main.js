// ===== main loop / render =====
const cv=document.getElementById('c');
const E=makeGL(cv),gl=E.gl;
let W=0,Hh=0,DPR=1;
function resize(){const r=cv.getBoundingClientRect();W=r.width;Hh=r.height;DPR=Math.min(2,devicePixelRatio||1);cv.width=W*DPR|0;cv.height=Hh*DPR|0;gl.viewport(0,0,cv.width,cv.height);if(window.onResize)onResize()}
addEventListener('resize',resize);resize();
setWorldSeed((Math.random()*1e9)|0);genRegion(START_KEY,true);WORLD=buildStatic(gl);
buildNodeMeshes(gl);buildCharMeshes(gl);buildBaseMeshes(gl);
const player={x:PC.x,z:PC.z+2.6,fx:0,fz:1,walk:0};
const look={g:'m',job:0,skin:H('#d9a47a'),hair:H('#2b211c'),si:1,hi:0};
const cam={x:PC.x,z:PC.z+2.6};
var WHOV=0,MNU={x:5.5,z:13.4},MBG={v:0,fn:9,ff:26,laneZ:0,fire:null};let camMode='create',T0=performance.now(),tod=.12,lastVP=null,introK=1;
// character-creation framing: centre the hero in the free space between the title and the panel (works on any screen ratio)
let cfT=0,cfV={d:6.6,ey:1.3,ty:-.55};
function createFrame(){if(window.BAGV)return{d:8.6,ey:1.05,ty:-.8};const now=performance.now();if(now-cfT>200&&Hh){cfT=now;
 const pn=document.querySelector('#create .panel'),tp=document.querySelector('#create .top');
 if(pn&&tp&&pn.offsetHeight){const top=tp.getBoundingClientRect().bottom,bot=pn.getBoundingClientRect().top,gap=Math.max(110,bot-top),fy=(top+bot)/2/Hh;
  const Vh=1.95/clamp(gap/Hh*.8,.12,.62),d=clamp(Vh*1.33*.62,2.7,window.FILEV?6:11),vis=2*d*Math.tan(.36),ty=.95+(fy-.5)*vis;cfV={d,ty,ey:ty+1.85}}}
 return cfV}
function lightState(){
 const nt=tod<.06?1-tod/.06:tod<.64?0:tod<.76?(tod-.64)/.12:1;
 const dk=tod>.56&&tod<.8?Math.sin((tod-.56)/.24*Math.PI):tod<.12?Math.sin(tod/.12*Math.PI)*.5:0;
 let sun=mixc([1,.93,.82],[.12,.15,.26],nt),amb=mixc([.5,.52,.56],[.06,.07,.12],nt),fog=mixc([.33,.34,.31],[.02,.025,.045],nt);
 if(dk>0){sun=mixc(sun,[1,.55,.3],dk*.6);amb=mixc(amb,[.45,.36,.4],dk*.35);fog=mixc(fog,[.35,.25,.22],dk*.45)}
 return{nt,sun,amb,fog};
}
function render(t){
 const L=lightState(),U=E.U,inn=!!IN;
 if(inn)gl.clearColor(.025,.025,.03,1);else gl.clearColor(L.fog[0],L.fog[1],L.fog[2],1);
 gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
 let eye,ctr,fov;
 const e=1-Math.pow(1-clamp(introK,0,1),3);
 if(camMode==='menu'){const mt=performance.now()/1000;eye=[MNU.x+Math.sin(mt*.18)*.7,1.75+Math.sin(mt*.11)*.12,MNU.z+Math.cos(mt*.13)*.35];ctr=[MNU.x+13,1.3,MNU.z+.2+Math.sin(mt*.15)*.5];fov=.82}
 else if(camMode==='create'){const cf=createFrame();const bx=window.BAGV?(-.69):0;eye=[player.x+.4+bx,cf.ey,player.z-(WHOV?-1:1)*cf.d];ctr=[player.x+bx,cf.ty,player.z];fov=.72}
 else{const cm=inn?1:CAMM,cy=(inn?10:12.5)*(1-.5*CZ)*cm,zo=(inn?7.6:10.5)*(1-.55*CZ)*cm;eye=[cam.x,lerp(64,cy,e),cam.z+lerp(.6,zo,e)];ctr=[cam.x,0,cam.z];fov=lerp(1.2,.95,e)}
 var SKYF=window.SKYF||200;const far=camMode!=='create';
 const VP=m4.mul(m4.persp(fov,W/Hh,.3,140),m4.look(eye,ctr,[0,1,0]));lastVP=VP;
 let sun=L.sun,amb=L.amb,fogC=L.fog;
 if(!far){sun=mulc(sun,1.25);amb=mulc(amb,1.55)}
 if(inn){const dk=IN.b.st===2?.8:1;sun=mulc(L.sun,.2);amb=mulc(mixc([.78,.76,.78],[.26,.26,.32],L.nt*.7),dk);fogC=[.02,.02,.025]}
 gl.uniformMatrix4fv(U.uVP,false,VP);gl.uniform3fv(U.uL,SUN);gl.uniform3fv(U.uSun,sun);gl.uniform3fv(U.uAmb,amb);gl.uniform3fv(U.uFogC,fogC);
 gl.uniform3fv(U.uCam,eye);gl.uniform3fv(U.uPly,!far?[0,-99,-999]:[player.x,0,player.z]);
 gl.uniform1f(U.uFogN,camMode==='menu'?MBG.fn:!far?9:inn?30:(16+(1-e)*90)*CAMM);gl.uniform1f(U.uFogF,camMode==='menu'?MBG.ff:!far?26:inn?60:(34+(1-e)*110)*CAMM);
 const pl=new Float32Array(12),pc=new Float32Array(12),pr=new Float32Array([1,1,1,1]);
 let lights=[];
 if(inn){if(IN.lamp)lights.push([IN.W/2,2.3,IN.D/2,13,1.1,.95,.68])}
 else{lights=FIRE_BARRELS.map(f=>[f.x,.9,f.z,6,1,.5,.2]);for(const it of BASE.items)if(it.k==='fire')lights.push([it.x,.8,it.z,7.5,1.1,.55,.22]);
  if(camMode==='menu'&&MBG.fire)lights.push([MBG.fire.x,.8,MBG.fire.z,9,1.25,.6,.24]);lights.sort((a,b)=>Math.hypot(a[0]-player.x,a[2]-player.z)-Math.hypot(b[0]-player.x,b[2]-player.z))}
 const tn=inn?.95:L.nt;
 const mes=typeof P!=='undefined'&&P.mes>0,fl2=mes?1+Math.sin(t*13)*.07+Math.sin(t*23)*.05:1,tn2=mes?Math.max(tn,.75):tn;window.__tt=t;
 const torch=tn2>.05?[player.x+player.fx*1.2,1.6,player.z+player.fz*1.2,mes?(inn?10:15):(inn?6:8),(mes?1.5:1.25)*tn2*fl2,(mes?1.0:1.05)*tn2*fl2,(mes?.55:.75)*tn2*fl2]:null;
 const LL=(torch?[torch]:[]).concat(lights).slice(0,4);
 LL.forEach((l,k)=>{pl.set([l[0],l[1],l[2]],k*3);pr[k]=l[3];const f=l===torch?1:inn?(.9+Math.sin(t*7+k)*.05):(.35+L.nt*1.1)*(.9+Math.sin(t*9+k)*.1);pc.set([l[4]*f,l[5]*f,l[6]*f],k*3)});
 gl.uniform3fv(U.uPLp,pl);gl.uniform3fv(U.uPLc,pc);gl.uniform1fv(U.uPLr,pr);
 if(inn){drawInterior(t,L);if(window.drawGame)drawGame(t,L);return}
 E.draw(WORLD,null,null,0,1,0,1);
 {const rf=camMode==='create'?player:cam,R0=e<1?150:64;for(const c of CHK){const dx=Math.max(c.x0-rf.x,0,rf.x-c.x0-CK),dz=Math.max(c.z0-rf.z,0,rf.z-c.z0-CK);if(dx*dx+dz*dz<R0*R0)E.draw(c.m,null,null,0,1,0,1)}}
 const kk=(1-e)*45,vis=(x,z)=>Math.abs(x-player.x)<13*CAMM+kk&&z-player.z<12*CAMM+kk&&player.z-z<22*CAMM+kk;
 for(const n of nodes){if(!vis(n.x,n.z))continue;if(camMode==='menu'&&MBG.v>0&&Math.abs(n.z-MBG.laneZ)<2.9&&n.x>MNU.x-1.5)continue;
  const M=chain(m4.T(n.x,0,n.z),m4.Ry(n.yaw),m4.S(n.s,n.s,n.s));
  if(!n.alive){if(n.type==='tree'||n.type==='dead')E.draw(MESH.stump,M);continue}
  if(camMode==='create'&&Math.abs(n.x-player.x)<10&&(WHOV?(n.z>player.z-1.2&&n.z-player.z<16):(n.z<player.z+1.2&&player.z-n.z<16)))continue;
  const shake=n.hit>0?Math.sin(t*60)*.06:0;
  const mesh=n.type==='tree'?MESH.tree[n.v]:n.type==='dead'?MESH.deadTree:n.type==='rock'?MESH.rock[n.v&1]:MESH.scrap;
  E.draw(mesh,chain(M,m4.Rz(shake)),null,0,1,n.hit>0?.35:0,n.type==='tree'?1:0)}
 if(camMode==='menu'&&MBG.v){for(let i=0;i<30;i++){const side=i%2?1:-1,x=MNU.x+.5+i*1.05,z=MBG.laneZ+side*(1.75+((i*37)%7)*.14),sc=1.05+((i*53)%5)*.09;E.draw(i%7===3?MESH.deadTree:MESH.tree[(i*3)%10],chain(m4.T(x,0,z),m4.Ry(i*2.1),m4.S(sc,sc,sc)),null,0,1,0,i%7===3?0:1)}}
 if(camMode==='menu'){gl.uniform1f(U.uFogN,MBG.fn+2);gl.uniform1f(U.uFogF,MBG.ff+SKYF);E.draw(MESH.skyline,m4.T(MNU.x,0,MNU.z),null,.4);gl.uniform1f(U.uFogN,MBG.fn);gl.uniform1f(U.uFogF,MBG.ff)}
 if(camMode==='menu'&&MBG.v){for(let i=0;i<34;i++){const x=MNU.x+2+i*1.35+((i*13)%5)*.2,z=MBG.laneZ-(2.6+((i*29)%9)*1.15),sc=1.0+((i*41)%6)*.1;E.draw(i%6===2?MESH.deadTree:MESH.tree[((i+1)*3)%10],chain(m4.T(x,0,z),m4.Ry(i*1.7),m4.S(sc,sc,sc)),null,0,1,0,i%6===2?0:1)}}
 if(camMode==='menu'&&MBG.v){for(let i=0;i<9;i++){const x=MNU.x+9+i*3.2+((i*7)%3)*.5,z=MBG.laneZ-(3.4+((i*17)%5)*.9),sc=1.35+((i*23)%4)*.12;E.draw(MESH.tree[(i*3)%10],chain(m4.T(x,0,z),m4.Ry(i*2.9),m4.S(sc,sc,sc)),null,0,1,0,1)}}
 for(const s of SUNK)if(vis(s.x,s.z))E.draw(s.vapur?MESH.vapur:MESH.boatB,chain(m4.T(s.x,-s.sink+Math.sin(t*1.1+s.z)*.02,s.z),m4.Ry(s.yaw),m4.Rz(s.tilt),m4.Rx(s.pitch)),s.tint,0);
 for(const b of BOATS)if(vis(b.x,b.z))E.draw(b.dock?MESH.boatG:b.start?(BOATFIX?MESH.yachtG:MESH.yachtB):(BOATFIX?MESH.boatG:MESH.boatB),chain(m4.T(b.x,b.dock||b.sea?-.1+Math.sin(t*1.3+b.x)*.03:0,b.z),m4.Ry(b.dock?1.5708:1.5708)));
 if(SEAM)E.draw(SEAM,null,[.92+Math.sin(t*1.1)*.05,.97,1.02+Math.sin(t*.8+1)*.03],0);
 E.draw(MESH.pond,m4.T(PONDC.x,0,PONDC.z),[.88+Math.sin(t*1.3)*.08,.95,1],0);
 for(const p of EXPONDS)if(p.m&&vis(p.x,p.z))E.draw(p.m,chain(m4.T(p.x,0,p.z),m4.Ry(p.rot)),[.88+Math.sin(t*1.3+p.x)*.08,.95,1],0);
 if(typeof rivDraw==='function'&&!IN)rivDraw(t);
 for(const sg of SIGNS)if(vis(sg.x,sg.z))E.draw(sg.arrow?MESH.signA:MESH.signB,chain(m4.T(sg.x,0,sg.z),m4.S(sg.s,sg.s,sg.s)));
 if(ZIP&&!IN){const A=ZIP.a,B=ZIP.b,dx=B.x-A.x,dz=B.z-A.z,L=Math.hypot(dx,dz),dy=B.h-A.h;
  if([0,.15,.3,.45,.6,.75,.9,1].some(q=>vis(A.x+dx*q,A.z+dz*q))){E.draw(MESH.zpole,m4.T(A.x,0,A.z));E.draw(MESH.zpole,m4.T(B.x,0,B.z));
   E.draw(MESH.zcable,chain(m4.T(A.x,A.h+.35,A.z),m4.Ry(Math.atan2(-dz,dx)),m4.Rz(Math.atan2(dy,L)),m4.S(L,1,1)));
   if(!ZR)E.draw(MESH.zhandle,chain(m4.T(A.x+dx*.03,A.h-.1,A.z+dz*.03),m4.Ry(Math.atan2(-dz,dx))))}}
 if(ZR)E.draw(MESH.zhandle,chain(m4.T(player.x,player.y+1.95,player.z),m4.Ry(Math.atan2(-(ZR.to.z-ZR.from.z),ZR.to.x-ZR.from.x))));
 drawBase(t);
 if(camMode==='menu'&&MBG.fire){const f=MBG.fire,fl=.85+Math.sin(t*13)*.1+Math.sin(t*7.3)*.08;E.draw(MESH.fire,m4.T(f.x,0,f.z));E.draw(MESH.flame,chain(m4.T(f.x,.05,f.z),m4.Ry(t*2),m4.S(1,fl,1)),WHITE,1)}
 for(const f of FIRE_BARRELS){if(!vis(f.x,f.z))continue;const fl=.8+Math.sin(t*11+f.x)*.12;E.draw(MESH.flame,chain(m4.T(f.x,.6,f.z),m4.Ry(t*2+f.z),m4.S(.9,fl,.9)),WHITE,1)}
 for(const p of pickups){if(!p.alive||!vis(p.x,p.z))continue;if(p.s==null){const h=Math.abs(Math.sin(p.x*12.9+p.z*78.2)*43758.5)%1,h2=Math.abs(Math.sin(p.x*3.7+p.z*9.1)*12345.6)%1;p.s=p.kind==='dal'?.38+h*.5:p.kind.indexOf('mantar')>=0?1.3+h*.8:1;p.v=Math.floor(h2*6)%6}E.draw(p.kind==='dal'?MESH.pickDal[p.v]:p.kind==='mantar'?MESH.pickMantar[0]:p.kind==='zmantar'?MESH.pickMantar[1]:p.kind==='bosKonserve'?MESH.pickKutu:MESH.pickTas,chain(m4.T(p.x,0,p.z),m4.Ry(p.yaw),m4.S(p.s,p.s,p.s)))}
 if(window.drawGame)drawGame(t,L);
}
let last=performance.now();
function frame(now){const dt=Math.min(.05,(now-last)/1000);last=now;if(window.updateGame)updateGame(dt);render((now-T0)/1000);requestAnimationFrame(frame)}
requestAnimationFrame(frame);
