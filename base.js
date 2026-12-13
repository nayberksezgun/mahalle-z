// ===== Player base =====
const BASE={home:-1,hx:0,hz:0,hyaw:0,items:[],fence:0,fire:0,bench:0,garden:0,collector:0,water:0,veg:0,wT:0,vT:0,bed:null,benchIn:null,chests:[]};
const NOSOLID={tuzak:1,alarm:1,kapan:1};
const PHALF={barikat3:[.65,.2],barikat2:[.6,.14],kumes:[.65,.5],tuzak:[.45,.3],alarm:[.75,.06],kapan:[.3,.3],barikat:[.6,.14],fire:[.45,.45],fence:[.5,.06],bench:[.7,.35],garden:[.8,.6],collector:[.35,.35],bed:[.45,.95],chest:[.45,.3],chest2:[.5,.32]};
const HHALF=[[1.3,1.1],[1.7,1.5],[2,1.7]];
let PG=new Uint8Array(R2*R2);function clearBaseRaw(){BASE.items=[];BASE.home=-1;BASE.bed=null;BASE.benchIn=null;BASE.chests=[];BASE.water=BASE.veg=BASE.wT=BASE.vT=0;BASE.gl=0;BASE.gub=0;BASE.hens=0;BASE.eggs=0;BASE.feed=0;BASE.hd=0;recountBase();PG=new Uint8Array(R2*R2)} // cells taken by fence pieces (fences may touch each other)
function obbCells(cx,cz,hx,hz,yaw,S,GWd,GHd,fn){const c=Math.cos(yaw),s=Math.sin(yaw),e=(hz<.15?.6:.08)/S,r=Math.hypot(hx,hz)+e+1/S;
 for(let j=Math.floor((cz-r)*S);j<Math.ceil((cz+r)*S);j++)for(let i=Math.floor((cx-r)*S);i<Math.ceil((cx+r)*S);i++){if(i<0||j<0||i>=GWd||j>=GHd)continue;
  const px=(i+.5)/S-cx,pz=(j+.5)/S-cz,lx=px*c-pz*s,lz=px*s+pz*c;if(Math.abs(lx)<=hx+e&&Math.abs(lz)<=hz+e)fn(j*GWd+i)}}
function setSolid(cx,cz,hx,hz,yaw,val,inside){if(inside)obbCells(cx,cz,hx,hz,yaw,IN.S,IN.GW,IN.GD,k=>{IN.sg[k]=val});else obbCells(cx,cz,hx,hz,yaw,2,R2,R2,k=>{SG[k]=val})}
function recountBase(){for(const k of['fence','fire','bench','garden','collector','barikat','barikat2','barikat3','tuzak','alarm','kapan','kumes'])BASE[k]=0;for(const it of BASE.items)BASE[it.k]++}
function resetBase(){for(const it of BASE.items){const h=PHALF[it.k];if(!NOSOLID[it.k])setSolid(it.x,it.z,h[0],h[1],it.yaw,0,false)}
 if(BASE.home>=0){const h=HHALF[BASE.home];setSolid(BASE.hx,BASE.hz,h[0],h[1],BASE.hyaw,0,false)}
 PG.fill(0);BASE.items=[];BASE.home=-1;BASE.bed=null;BASE.benchIn=null;BASE.chests=[];BASE.water=BASE.veg=BASE.wT=BASE.vT=0;BASE.gl=0;BASE.gub=0;BASE.hens=0;BASE.eggs=0;BASE.feed=0;BASE.hd=0;recountBase()}
// can piece k stand at x,z? (inside=true: in the home interior)
// cit hucreleri SG'de 2 olarak isaretlenir: carpisma hucre yerine citin gercek ince kutusuyla bakilir (gorunmez kalin duvar olmasin)
function fenceHit(x,z,r){const q=r*.5;for(const it of BASE.items){if(it.k!=='fence')continue;const px=x-it.x,pz=z-it.z;if(px>1.3||px<-1.3||pz>1.3||pz<-1.3)continue;const c=Math.cos(it.yaw),s=Math.sin(it.yaw),lx=px*c-pz*s,lz=px*s+pz*c;if(Math.abs(lx)<=.5+q&&Math.abs(lz)<=.06+q)return true}return false}
const pgOf=k=>k==='fence'?1:/^barikat/.test(k)?2:0; // birbirine bitisebilen parca gruplari: cit=1, barikatlar=2
function canPlace(k,x,z,yaw,inside){
 const h=k==='home'?HHALF[0]:PHALF[k],hx=h[0],hz=Math.max(h[1],.2),c=Math.cos(yaw),s=Math.sin(yaw);
 if(!inside&&Math.hypot(x-player.x,z-player.z)>9)return false;
 {const px=player.x-x,pz=player.z-z,lx=px*c-pz*s,lz=px*s+pz*c;if(Math.abs(lx)<hx+.75&&Math.abs(lz)<hz+.75)return false}
 for(let a=-hx;a<=hx+.001;a+=Math.min(.25,hx)){for(let bz=-hz;bz<=hz+.001;bz+=Math.min(.25,hz)){
   const wx=x+a*c+bz*s,wz=z-a*s+bz*c;
   if(inside){if(wx<.3||wz<.4||wx>IN.W-.3||wz>IN.D-.45)return false;if(wz>IN.D-1.7&&Math.abs(wx-IN.W/2)<1.5)return false;
    const i=Math.floor(wx*IN.S),j=Math.floor(wz*IN.S);if(IN.sg[j*IN.GW+i])return false}
   else{if(wx<1.5||wz<1.5||wx>N-1.5||wz>N-1.5||!inForest(wx,wz)||isSea(wx,wz)||isSea(wx,wz-.4))return false;const i=Math.floor(wx*2),j=Math.floor(wz*2),q=j*R2+i;if(SG[q]&&!(PG[q]&&PG[q]===pgOf(k)))return false}}}
 return true}
function addPiece(k,x,z,yaw,inside){
 if(inside&&k==='bench'){BASE.benchIn={x,z,yaw};IN.benchRef=BASE.benchIn;const h=PHALF.bench;setSolid(x,z,h[0],h[1],yaw,1,true);return}
 if(inside&&(k==='chest'||k==='chest2')){const ch={t:k==='chest2'?1:0,x,z,yaw,inv:{}};BASE.chests.push(ch);(IN.chR||(IN.chR=[])).push(ch);const h=PHALF[k];setSolid(x,z,h[0],h[1],yaw,1,true);return}
 if(inside){BASE.bed={x,z,yaw};IN.bed=BASE.bed;IN.bedRef=BASE.bed;const h=PHALF.bed;setSolid(x,z,h[0],h[1],yaw,1,true);return}
 if(k==='home'){BASE.home=0;BASE.hx=x;BASE.hz=z;BASE.hyaw=yaw;const h=HHALF[0];setSolid(x,z,h[0],h[1],yaw,1,false);return}
 const h=PHALF[k];BASE.items.push({k,x,z,yaw,hp:BHP[k]!=null?bhpOf(k):undefined});if(!NOSOLID[k])setSolid(x,z,h[0],h[1],yaw,k==='fence'?2:1,false);if(pgOf(k))obbCells(x,z,h[0],h[1],yaw,2,R2,R2,q=>{PG[q]=pgOf(k)});recountBase()}
function upgradeHome(lv){const o=HHALF[BASE.home],n=HHALF[lv];setSolid(BASE.hx,BASE.hz,o[0],o[1],BASE.hyaw,0,false);
 // new, larger footprint must be clear (the old one is cleared above)
 let ok=true;const c=Math.cos(BASE.hyaw),s=Math.sin(BASE.hyaw);
 for(let a=-n[0];a<=n[0]+.01&&ok;a+=.25)for(let bz=-n[1];bz<=n[1]+.01;bz+=.25){const wx=BASE.hx+a*c+bz*s,wz=BASE.hz-a*s+bz*c;if(SG[Math.floor(wz*2)*R2+Math.floor(wx*2)]){ok=false;break}}
 if(!ok){setSolid(BASE.hx,BASE.hz,o[0],o[1],BASE.hyaw,1,false);return false}
 BASE.home=lv;setSolid(BASE.hx,BASE.hz,n[0],n[1],BASE.hyaw,1,false);return true}
const homeDoor=()=>{const h=HHALF[BASE.home],L=h[1]+.45,s=Math.sin(BASE.hyaw),c=Math.cos(BASE.hyaw);return{x:BASE.hx+s*L,z:BASE.hz+c*L,nx:s,nz:c}};
function buildBaseMeshes(gl){
 const mk=f=>{const mb=new MB();mb.auto=1;f(mb);return mb.up(gl)};
 const plank=[H('#6a5036'),H('#5e4630'),H('#73583b')],tin=H('#4a3a2e');
 MESH.home=[
  mk(mb=>{ // baraka: plank shack, tin roof
   const R=mulberry32(3);mb.box(-1.3,0,-1.1,1.3,.08,1.1,H('#4a3a2a'));
   for(let k=0;k<13;k++){const x=-1.2+k*.2,c=plank[k%3];mb.box(x,0,-1.05,x+.19,1.5+R()*.08,-.95,c,{ao:.65});if(k<5||k>7)mb.box(x,0,.95,x+.19,1.38+R()*.08,1.05,c,{ao:.65})}
   for(let k=0;k<10;k++){const z=-.95+k*.2,c=plank[(k+1)%3];mb.box(-1.25,0,z,-1.15,1.45,z+.19,c,{ao:.65});mb.box(1.15,0,z,1.25,1.45,z+.19,c,{ao:.65})}
   mb.box(-.3,0,.98,.3,1.15,1.0,H('#140f0b'));mb.box(-.34,1.12,.97,.34,1.2,1.06,plank[0]);
   mb.hexa([[-1.45,1.42,1.3],[1.45,1.42,1.3],[1.45,1.68,-1.3],[-1.45,1.68,-1.3],[-1.45,1.5,1.3],[1.45,1.5,1.3],[1.45,1.76,-1.3],[-1.45,1.76,-1.3]].map(p=>[p[0],p[1],p[2]]),tin,{top:tin});
   for(let k=0;k<7;k++){const x=-1.4+k*.42;mb.hexa([[x,1.5,1.3],[x+.08,1.5,1.3],[x+.08,1.76,-1.3],[x,1.76,-1.3],[x,1.53,1.3],[x+.08,1.53,1.3],[x+.08,1.79,-1.3],[x,1.79,-1.3]],mulc(tin,k%2?.8:1.15))}
   mb.box(-1,0,1.1,-.6,.45,1.5,H('#6e5232'),{ao:.6}); // crate outside
  }),
  mk(mb=>{ // kulübe: log cabin
   const log=[H('#6b4e33'),H('#5a412b')];mb.box(-1.7,0,-1.5,1.7,.12,1.5,H('#4a3a2a'));
   for(let k=0;k<9;k++){const y=k*.2,c=log[k%2];mb.box(-1.6,y,-1.4,1.6,y+.2,-1.25,c,{ao:k?1:.6});mb.box(-1.6,y,-1.4,-1.45,y+.2,1.4,c);mb.box(1.45,y,-1.4,1.6,y+.2,1.4,c);
    if(y>1.1||Math.abs(0)>0){mb.box(-1.6,y,1.25,1.6,y+.2,1.4,c)}else{mb.box(-1.6,y,1.25,-.4,y+.2,1.4,c);mb.box(.4,y,1.25,1.6,y+.2,1.4,c)}}
   mb.box(-.4,0,1.3,.4,1.2,1.32,H('#3a2a1c'));mb.box(.9,.7,1.4,1.3,1.1,1.42,H('#1d2629'));
   const rf=H('#3d4a3e');mb.hexa([[-1.85,1.75,-1.65],[1.85,1.75,-1.65],[1.85,1.75,1.65],[-1.85,1.75,1.65],[-1.85,2.7,0],[1.85,2.7,0],[1.85,2.7,0],[-1.85,2.7,0]],rf,{sides:[mulc(rf,.8),rf,rf,rf]});
   mb.box(.8,1.9,-.9,1.15,3,-.55,H('#5e5a54'),{ao:.7})}),
  mk(mb=>{ // taş ev
   const st=[H('#7d7a72'),H('#6e6b64'),H('#88857c')];const R=mulberry32(9);mb.box(-2,0,-1.7,2,.15,1.7,H('#555'));
   for(let y=0;y<2.1;y+=.3)for(let x=-1.9;x<1.9;x+=.48){const o=(y*10|0)%2?.24:0,c=st[R()*3|0];const xx=x+o;if(xx>1.75)continue;
    mb.box(xx,y,1.48,Math.min(xx+.46,1.9),y+.28,1.6,c);mb.box(xx,y,-1.6,Math.min(xx+.46,1.9),y+.28,-1.48,c)}
   mb.box(-1.9,0,-1.5,-1.75,2.1,1.5,st[0]);mb.box(1.75,0,-1.5,1.9,2.1,1.5,st[1]);
   mb.box(-.4,0,1.58,.4,1.3,1.62,H('#3a2a1c'));for(const x of[-1.2,1.2])mb.box(x-.3,.8,1.58,x+.3,1.4,1.62,H('#1d2629'));
   const rf=H('#8a4a34');mb.hexa([[-2.15,2.05,-1.9],[2.15,2.05,-1.9],[2.15,2.05,1.9],[-2.15,2.05,1.9],[-2.15,3.1,0],[2.15,3.1,0],[2.15,3.1,0],[-2.15,3.1,0]],rf,{sides:[mulc(rf,.8),rf,rf,rf]})})
 ];
 MESH.chest=mk(mb=>{const bd=H('#8d6b47'),lid=H('#6e5034'),bnd=H('#64462e'),mt=H('#858c94'),dk=H('#1f1a17');
  mb.box(-.45,0,-.3,.45,.28,.3,bd,{ao:.8});mb.box(-.47,.28,-.32,.47,.42,.32,lid,{ao:.85});mb.box(-.4,.42,-.27,.4,.48,.27,lid);
  mb.box(-.48,0,-.33,-.36,.42,.33,bnd);mb.box(.36,0,-.33,.48,.42,.33,bnd);
  mb.box(-.47,.27,-.325,.47,.295,.325,dk);
  mb.box(-.08,.2,.3,.08,.36,.345,mt);mb.box(-.02,.26,.345,.02,.32,.35,dk)});
 MESH.chest2=mk(mb=>{const bd=H('#5a3f29'),lid=H('#5e442c'),m=H('#858c94'),m3=H('#9aa1a8'),m1=H('#585e65'),dk=H('#1f1a17'),or=H('#c98552');
  mb.box(-.5,0,-.32,.5,.3,.32,bd,{ao:.8});mb.box(-.52,.3,-.34,.52,.44,.34,lid,{ao:.85});mb.box(-.45,.44,-.29,.45,.5,.29,lid);
  for(const x of[-.3,.3]){mb.box(x-.055,0,-.35,x+.055,.5,.35,m);mb.box(x-.055,.48,-.3,x+.055,.52,.3,m)}
  mb.box(-.52,0,-.345,.52,.04,.345,m1);mb.box(-.53,.285,-.355,.53,.325,.355,m1);
  for(const x of[-.5,.5])for(const y of[.03,.46])mb.box(x-.035,y-.02,-.36,x+.035,y+.04,.36,m);
  mb.box(-.11,.2,.34,.11,.42,.385,m3);mb.box(-.07,.25,.385,.07,.37,.39,or);mb.box(-.02,.28,.39,.02,.34,.395,dk)});
 MESH.bed=mk(mb=>{const w=H('#6a4e30');mb.box(-.45,0,-.95,.45,.22,.95,w,{ao:.7});mb.box(-.42,.22,-.92,.42,.36,.92,H('#d8d2c4'),{ao:.9});mb.box(-.42,.36,-.1,.42,.42,.92,H('#486a8a'),{ao:.9});mb.box(-.3,.36,-.88,.3,.46,-.5,H('#f0ece4'));mb.box(-.45,.22,-.98,.45,.7,-.92,w);mb.box(-.45,0,.9,.45,.34,.96,w)});
 
MESH.skyline=mk(mb=>{let s=5;const r=()=>(s=(s*16807)%2147483647)/2147483647;
 const walls=['#9a9080','#8f7c68','#858c86','#a39580','#767f78','#92735f','#9d988a','#8a5a48','#6e7e8a'].map(H),roofs=['#5f5c56','#6a645a','#57524c','#6c6155'].map(H);
 const glass=H('#151b1e'),lit=H('#e0b45c'),hole=H('#070707'),wood=H('#5e4630');
 const list=[[44.5, -7.2], [46.9, 4.8], [53.0, -1.2], [56.7, -10.8], [59.1, 8.4], [66.4, 2.4], [68.9, -6.0], [73.8, 10.8], [78.6, -2.4], [83.5, 7.2], [88.4, -9.6], [93.3, 2.4]];
 for(const [x,z] of list){const w=7+r()*5,d=7+r()*4,fl=3+(r()*4|0),h=fl*1.5+.5,wc=walls[r()*walls.length|0],rc=roofs[r()*roofs.length|0];
  const x0=x-w/2,x1=x+w/2,z0=z-d/2,z1=z+d/2;
  mb.box(x0,0,z0,x1,h,z1,wc,{ao:.85});
  mb.box(x0-.2,h,z0-.2,x1+.2,h+.25,z1+.2,rc);
  if(r()<.5)mb.box(x0+1,h+.25,z0+1,x0+2,h+1,z0+2,mulc(rc,.8));
  for(let f=0;f<fl;f++){const y0=f*1.5+.65,y1=y0+.7;
   for(let k=0;k<Math.floor(d/1.5);k++){const zc=z0+.75+k*1.5+.4*0;const col=r()<.12?lit:r()<.3?hole:glass;mb.box(x0-.06,y0,zc-.3,x0,y1,zc+.3,col);}
   for(let k=0;k<Math.floor(w/1.5);k++){const xc=x0+.75+k*1.5;const col=r()<.12?lit:r()<.3?hole:glass;mb.box(xc-.3,y0,z0-.06,xc+.3,y1,z0,col);mb.box(xc-.3,y0,z1,xc+.3,y1,z1+.06,col)}}
  mb.box(x0-.07,0,z0+d/2-.4,x0,1.3,z0+d/2+.4,wood)}
});
MESH.tuzak=mk(mb=>{const w=H('#7a5a36'),m=H('#9aa0a6');mb.box(-.45,0,-.3,.45,.05,.3,w);for(let i=0;i<5;i++)for(let j=0;j<3;j++){const x=-.36+i*.18,z=-.2+j*.2;mb.box(x-.015,.05,z-.015,x+.015,.2+((i+j)%2)*.06,z+.015,m)}});
MESH.alarm=mk(mb=>{const w=H('#5e4630'),r=H('#cfc4a0'),m=H('#a6aab0');for(const x of[-.75,.75])mb.box(x-.04,0,-.04,x+.04,.75,.04,w);mb.box(-.75,.62,-.008,.75,.63,.008,r);for(const x of[-.45,-.15,.15,.45])mb.box(x-.06,.4,-.06,x+.06,.56,.06,m)});
MESH.kapan=mk(mb=>{const m=H('#7a7e84'),d=H('#4a4e54'),l=H('#c8ccd2');mb.box(-.3,0,-.04,.3,.04,.04,d);mb.box(-.04,0,-.3,.04,.04,.3,d);mb.box(-.26,.02,-.26,.26,.05,.26,m);mb.box(-.08,.05,-.08,.08,.08,.08,l);for(let i=-2;i<=2;i++){mb.box(i*.1-.02,.05,.22,i*.1+.02,.14,.26,l);mb.box(i*.1-.02,.05,-.26,i*.1+.02,.14,-.22,l)}});
MESH.kapanK=mk(mb=>{const m=H('#7a7e84'),l=H('#c8ccd2');mb.box(-.28,0,-.05,.28,.28,.05,m);for(let i=-2;i<=2;i++)mb.box(i*.1-.02,.24,-.06,i*.1+.02,.32,.06,l)});
MESH.plate=mk(mb=>{const m=H('#7c8288'),r=H('#5a3a2a');mb.box(-.46,.2,.075,-.04,.62,.1,m);mb.box(.04,.3,.075,.46,.72,.1,mulc(m,.9));for(const [x,y] of[[-.42,.24],[-.08,.24],[-.42,.58],[-.08,.58],[.08,.34],[.42,.34],[.08,.68],[.42,.68]])mb.box(x-.015,y-.015,.1,x+.015,y+.015,.11,r)});
MESH.barikat=mk(mb=>{const w=H('#7a5a36'),d=H('#4e3820'),m=H('#8a8e94');for(const x of[-.5,.5]){mb.box(x-.07,0,-.12,x+.07,1.0,.12,d)}for(const [y,t] of[[.18,0],[.46,1],[.74,0]])mb.box(-.62,y,-.06+t*.02,.62,y+.2,.06+t*.02,mulc(w,t?.9:1));mb.hexa([[-.6,.15,.07],[-.5,.15,.07],[-.5,.25,.07],[-.6,.25,.07],[.5,.85,.07],[.6,.85,.07],[.6,.95,.07],[.5,.95,.07]],mulc(w,.75));for(const x of[-.35,0,.35])mb.box(x-.02,.55,.06,x+.02,.59,.32,m)});
MESH.fenceSeg=mk(mb=>{const c=H('#5e4630');mb.box(-.06,0,-.06,.06,1.1,.06,mulc(c,.8));mb.box(-.5,.3,-.03,.5,.42,.03,c);mb.box(-.5,.7,-.03,.5,.82,.03,c);
  for(let k=0;k<4;k++){const x=-.4+k*.26;mb.hexa([[x-.05,0,-.04],[x+.05,0,-.04],[x+.05,0,.04],[x-.05,0,.04],[x-.05,.95,-.04],[x+.05,.95,-.04],[x,1.1,0],[x,1.1,0]],k%2?c:mulc(c,.85))}});
 MESH.fire=mk(mb=>{for(let k=0;k<9;k++){const a=k/9*6.28;mb.cbox(Math.cos(a)*.42,0,Math.sin(a)*.42,.2,.16,.2,H('#6b6a64'),{ao:.7})}
  for(const a of[0,1.57,.78]){const p=mb.push(m4.Ry(a));mb.box(-.35,.02,-.05,.35,.12,.05,H('#3a2a1c'));mb.m=p}});
 MESH.flame=mk(mb=>{mb.auto=0;const fr=window.TX&&{top:TX.m_flame,s:[TX.m_flame,TX.m_flame,TX.m_flame,TX.m_flame]};mb.thexa([[-.18,0,-.18],[.18,0,-.18],[.18,0,.18],[-.18,0,.18],[-.02,.6,-.02],[.02,.6,-.02],[.02,.6,.02],[-.02,.6,.02]],H('#ff7a1a'),{},fr);
  mb.thexa([[-.1,0,-.1],[.1,0,-.1],[.1,0,.1],[-.1,0,.1],[0,.42,0],[0,.42,0],[0,.42,0],[0,.42,0]].map(p=>[p[0]+.05,p[1]+.02,p[2]+.05]),H('#ffd24a'),{},fr)});
 MESH.bench=mk(mb=>{const c=H('#6a5036');mb.box(-.7,.7,-.35,.7,.8,.35,c,{ao:.8});for(const [x,z] of[[-.6,-.25],[.6,-.25],[-.6,.25],[.6,.25]])mb.box(x-.05,0,z-.05,x+.05,.7,z+.05,mulc(c,.8));
  mb.box(.3,.8,-.1,.5,.95,.1,H('#555'));mb.box(-.5,.8,-.2,-.1,.82,.15,H('#9a9a95'));mb.box(-.55,.8,.2,-.05,.84,.24,H('#7a5a38'))});
 MESH.garden2=mk(mb=>{const w=H('#8a6a42');for(const [x,z] of[[-.86,-.66],[.86,-.66],[-.86,.66],[.86,.66],[0,-.66],[0,.66]])mb.box(x-.05,0,z-.05,x+.05,.42,z+.05,w);mb.box(-.88,.3,-.68,.88,.36,-.62,w);mb.box(-.88,.3,.62,.88,.36,.68,w)});
 MESH.garden3=mk(mb=>{const c=H('#3f6a8a'),d=H('#2a4a62');mb.box(.92,0,-.2,1.24,.5,.12,c);mb.box(.9,.46,-.22,1.26,.52,.14,d);mb.box(-.2,.27,-.5,-.1,.3,.5,H('#6a8ab0'))});
 MESH.ubox=mk(mb=>{mb.box(0,0,0,1,1,1,[1,1,1])});
 MESH.egg=mk(mb=>{const e=H('#f4ecd6');mb.box(-.035,0,-.03,.035,.09,.03,e);mb.box(-.025,.09,-.02,.025,.11,.02,e)});
 MESH.garden=mk(mb=>{const c=H('#5e4630');mb.box(-.8,0,-.6,.8,.25,.6,c,{ao:.7});mb.box(-.72,.25,-.52,.72,.27,.52,H('#3a2c1e'))});
 MESH.sprout=mk(mb=>{const g=H('#5a7a2c');for(let k=0;k<6;k++){const x=-.5+(k%3)*.5,z=k<3?-.25:.25;mb.box(x-.08,.27,z-.08,x+.08,.5,z+.08,g,{top:H('#7a9a3a')})}});
 MESH.collector=mk(mb=>{mb.cyl('y',0,0,0,.32,.8,10,H('#2f4f6e'),H('#284660'));const t=H('#3a5a7a');
  mb.hexa([[-.15,.85,-.15],[.15,.85,-.15],[.15,.85,.15],[-.15,.85,.15],[-.6,1.25,-.6],[.6,1.25,-.6],[.6,1.25,.6],[-.6,1.25,.6]],t,{top:t});for(const [x,z] of[[-.55,-.55],[.55,.55],[-.55,.55],[.55,-.55]])mb.box(x-.03,0,z-.03,x+.03,1.25,z+.03,H('#5e4630'))});
}
function drawBase(t){
 if(BASE.home>=0)E.draw(MESH.home[BASE.home],chain(m4.T(BASE.hx,0,BASE.hz),m4.Ry(BASE.hyaw)));
 for(const it of BASE.items){const M=chain(m4.T(it.x,0,it.z),m4.Ry(it.yaw));
  if(it.k==='fence')E.draw(MESH.fenceSeg,M,WHITE,0,1,it.fl||0);
  else if(it.k==='kumes')E.draw(getCoopMesh(),M,it.hp<12?[1,.8,.7]:WHITE,0,1,it.fl||0);
  else if(it.k==='tuzak')E.draw(MESH.tuzak,M,WHITE,0,1,it.fl||0);
  else if(it.k==='alarm')E.draw(MESH.alarm,chain(M,m4.T(0,0,0),m4.Ry((it.fl>0)?Math.sin(t*40)*.03:0)),WHITE,0,1,it.fl||0);
  else if(it.k==='kapan')E.draw(it.used?MESH.kapanK:MESH.kapan,M);
  else if(it.k==='barikat2'){const q=it.hp/bhpOf('barikat2');const MM=chain(M,m4.S(1,.55+.45*q,1));E.draw(MESH.barikat,MM,q<.35?[1,.75,.65]:WHITE,0,1,it.fl||0);E.draw(MESH.plate,MM,WHITE,0,1,it.fl||0)}
  else if(it.k==='barikat3'){const q=it.hp/bhpOf('barikat3');E.draw(MESH.barikat,chain(M,m4.S(1.05,1.15*(.55+.45*q),1.8)),q<.35?[.75,.65,.62]:[.55,.56,.6],0,1,it.fl||0)}
  else if(it.k==='barikat'){const q=it.hp/bhpOf('barikat');E.draw(MESH.barikat,chain(M,m4.S(1,.55+.45*q,1)),q<.35?[1,.75,.65]:WHITE,0,1,it.fl||0)}
  else if(it.k==='fire'){E.draw(MESH.fire,M);const fl=.85+Math.sin(t*13)*.1+Math.sin(t*7.3)*.08;E.draw(MESH.flame,chain(m4.T(it.x,.05,it.z),m4.Ry(t*2),m4.S(1,fl,1)),WHITE,1)}
  else if(it.k==='bench')E.draw(MESH.bench,M);
  else if(it.k==='garden'){E.draw(MESH.garden,M);if(BASE.gl>=1)E.draw(MESH.garden2,M);if(BASE.gl>=2)E.draw(MESH.garden3,M);const g=clamp(BASE.vT/60+BASE.veg*.3,.3,1);E.draw(MESH.sprout,chain(M,m4.S(1,g,1)))}
  else if(it.k==='collector')E.draw(MESH.collector,M)}
}
