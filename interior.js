// zemin karosu: tur -> doku (ahsap/fayans/hali/beton); doku yoksa duz renk
function flq(mb,i,j,c,type){const nm={ev:'f_plank',market:'f_tile',ofis:'f_carpet',depo:'f_conc'}[type],r=window.TX&&nm&&TX[nm];if(r)mb.tq([i,0,j],[i,0,j+1],[i+1,0,j+1],[i+1,0,j],c,c,c,c,[i,-1,j],r);else mb.quad([i,0,j],[i,0,j+1],[i+1,0,j+1],[i+1,0,j],c,c,c,c,[i,-1,j])}
// ===== Building interiors (cut-away rooms, enter through the door) =====
let IN=null;const INTC={};
// harita düzenleyicisinde bina içine konan eşyalar: bina.fu=[[tür,x,z,dön(0/1)]]; bina.fe=1 ise türe özel varsayılan eşyalar konmaz
const INTFU={yatak:{n:'Yatak',w:1.4,d:2.1,h:.5,c:'#6a4e30',top:'#c9bfae',loot:'bed'},masa:{n:'Masa',w:1.7,d:1.0,h:.78,c:'#7a5a38'},sandalye:{n:'Sandalye',w:.5,d:.5,h:.5,c:'#5e4630'},
 dolap:{n:'Dolap',w:1.1,d:.6,h:1.8,c:'#5a4028',loot:'cabinet'},raf:{n:'Raf',w:2.0,d:.5,h:1.6,c:'#707a80',loot:'shelf'},kasa:{n:'Kasa',w:.8,d:.8,h:.8,c:'#6e5232',loot:'crateI'},
 koltuk:{n:'Koltuk',w:2.0,d:.9,h:.8,c:'#3a5470',top:'#2f4560'},buzdolabi:{n:'Buzdolabı',w:.9,d:.8,h:1.8,c:'#d8d6cf',loot:'fridge'},tezgah:{n:'Tezgâh',w:2.2,d:.7,h:.95,c:'#8a8a84',loot:'kitchen'}};
function intDims(b){return[Math.round(8+(b.w-3)*1.4),Math.round(7+(b.d-3)*1.3)]}
const ZLOOK=(R)=>({g:R()<.5?'m':'f',job:R()*6|0,skin:H(['#7d9a6a','#8a9a78'][R()*2|0]),hair:H(['#2b2a24','#4a3a2a'][R()*2|0]),si:R()*2|0,hi:R()*2|0,nohat:R()<.35});
function makeInterior(bi){
 if(INTC[bi])return INTC[bi];
 const b=buildings[bi],R=mulberry32(b.seed+11),type=b.type,st=b.st,burn=st===2,ruin=st===1;
 const W=Math.round(8+(b.w-3)*1.4),D=Math.round(7+(b.d-3)*1.3),GW=W*8,GD=D*8,sg=new Uint8Array(GW*GD);
 const I={bi,b,type,W,D,GW,GD,S:8,sg,r:[],loot:[],zs:[],bags:[],mesh:null,win:null,lamp:burn?0:1,exit:{x:W/2,z:D-.2},dw:{x:b.door+.5,z:b.z+b.d+.95},done:false};
 const solid=(x0,z0,x1,z1)=>{I.r.push([x0,z0,x1,z1]);for(let j=Math.floor(z0*8);j<Math.ceil(z1*8);j++)for(let i=Math.floor(x0*8);i<Math.ceil(x1*8);i++)if(i>=0&&j>=0&&i<GW&&j<GD)sg[j*GW+i]=1};
 const isFree=(x0,z0,x1,z1)=>{for(let j=Math.floor(z0*8);j<Math.ceil(z1*8);j++)for(let i=Math.floor(x0*8);i<Math.ceil(x1*8);i++){if(i<0||j<0||i>=GW||j>=GD||sg[j*GW+i])return false}return true};
 const mb=Object.assign(new MB(),{auto:1}),wb=new MB();
 const dim=burn?.52:ruin?.82:1;
 const wallC=mulc(mixc(b.wall,H('#c8c0b0'),.3),burn?.32:ruin?.78:.92);
 const base=mulc(wallC,.6);
 const fl={ev:[H('#6b5338'),H('#5e4830')],market:[H('#8d8d86'),H('#7a7a74')],ofis:[H('#47505e'),H('#3f4752')],depo:[H('#6c6a64'),H('#625f59')]}[type];
 for(let j=0;j<D;j++)for(let i=0;i<W;i++){const c=mulc(fl[(i+j)&1],dim*(.9+R()*.16));flq(mb,i,j,c,type)}
 // walls
 const wh=()=>ruin?1.5+R()*1.2:2.6;
 for(let i=0;i<W;i++){const h=wh();mb.box(i,0,-.3,i+1,h,0,mulc(wallC,.94+R()*.1),{ao:.75,top:mulc(wallC,1.2)});mb.box(i,0,0,i+1,.14,.06,base)}
 for(let j=0;j<D;j++){const h1=wh(),h2=wh();mb.box(-.3,0,j,0,h1,j+1,mulc(wallC,.9+R()*.1),{ao:.75,top:mulc(wallC,1.2)});mb.box(W,0,j,W+.3,h2,j+1,mulc(wallC,.9+R()*.1),{ao:.75,top:mulc(wallC,1.2)});
  mb.box(0,0,j,.06,.14,j+1,base);mb.box(W-.06,0,j,W,.14,j+1,base)}
 mb.box(-.3,0,-.3,0,2.6,0,wallC);mb.box(W,0,-.3,W+.3,2.6,0,wallC);
 // low front wall with door gap
 const cx=W/2,fc=mulc(wallC,.85);
 mb.box(-.3,0,D,cx-.9,.5,D+.25,fc,{ao:.8,top:mulc(fc,1.25)});mb.box(cx+.9,0,D,W+.3,.5,D+.25,fc,{ao:.8,top:mulc(fc,1.25)});
 const dcol={ev:H('#5e4630'),market:H('#2a3a38'),ofis:H('#2a3348'),depo:H('#5a5c5f')}[type];
 for(const sx of[cx-1,cx+.9]){mb.box(sx,0,D-.05,sx+.1,1.7,D+.25,mulc(dcol,1.3))}mb.box(cx-1,1.7,D-.05,cx+1,1.8,D+.25,mulc(dcol,1.3));
 mb.quad([cx-.9,.012,D-.9],[cx-.9,.012,D+.2],[cx+.9,.012,D+.2],[cx+.9,.012,D-.9],H('#2a2622'),H('#2a2622'),H('#2a2622'),H('#2a2622'),[cx,-1,D]);
 // windows (separate mesh, glows by day)
 const wc=burn?H('#2a2a2a'):ruin?H('#d8e4e8'):H('#b8ccd4');
 for(let k=0,x=1.1;x<W-1.8;x+=3.2,k++){wb.quad([x,1.1,.02],[x+1.3,1.1,.02],[x+1.3,2.1,.02],[x,2.1,.02],wc,wc,mulc(wc,1.1),mulc(wc,1.1),[x,1,6]);
  mb.box(x-.06,1.05,0,x+1.36,1.12,.1,base);mb.box(x-.06,2.08,0,x+1.36,2.15,.1,base);mb.box(x+.62,1.1,0,x+.68,2.1,.1,base)}
 for(const side of[0,1]){const x=side?W-.02:.02,z0=D*.3;wb.quad([x,1.1,z0],[x,1.1,z0+1.3],[x,2.1,z0+1.3],[x,2.1,z0],wc,wc,mulc(wc,1.1),mulc(wc,1.1),[W/2,1,D/2])}
 // helpers
 const blk=(x0,z0,x1,z1,h,col,o)=>{if(x0<.7)x0=0;if(z0<.7)z0=0;if(x1>W-.7)x1=W;solid(x0,z0,x1,z1);mb.box(x0,0,z0,x1,h,z1,mulc(col,dim),Object.assign({ao:.72,top:mulc(col,dim*1.15)},o||{}))};
 const dec=(x0,z0,x1,z1,y0,y1,col)=>mb.box(x0,y0,z0,x1,y1,z1,mulc(col,dim));
 const lt=(kind,name,x,z,r)=>{const k2=(b.nm&&PLC[b.nm]&&PLC[b.nm][kind])||kind;I.loot.push({x,z,kind:k2,name:(PLN[k2]||name),r,full:burn?R()<.5:ruin?R()<.8:true})};
 const WOODC=H('#6a4e30'),WHF=H('#d8d6cf'),METAL=H('#707a80'),CLOTH=[H('#7a3a34'),H('#3a5470'),H('#5a6a3a'),H('#8a7a4a')];
 const fridge=(x,z,sx)=>{blk(x-.45,z-.4,x+.45,z+.4,1.8,WHF);dec(x-.4,z+.4,x+.4,z+.42,1.0,1.03,H('#3a3a38'));dec(x+(sx||.3),z+.4,x+(sx||.3)+.05,z+.45,.4,1.4,H('#8a8a86'));lt('fridge','Buzdolabı',x,z,1.5)};
 const goods=(x0,z0,x1,z1,y)=>{for(let k=0;k<5;k++){const gx=x0+R()*(x1-x0-.3),gz=z0+R()*(z1-z0-.2);mb.box(gx,y,gz,gx+.28,y+.22+R()*.2,gz+.18,mulc([H('#c0463a'),H('#d8a43a'),H('#4a8a5a'),H('#3a6aa0'),H('#c8c0b0')][R()*5|0],dim))}};
 if(b.fe){}
 else if(type==='ev'){
  blk(.3,.3,1.7,2.4,.45,WOODC);dec(.35,.35,1.65,2.35,.45,.6,H('#c9bfae'));dec(.45,.4,1.55,.85,.6,.72,H('#e8e4dc'));lt('bed','Yatak',1.0,1.4,1.7);
  blk(2.4,.3,2.95,.85,.62,WOODC);lt('cabinet','Komodin',2.65,.6,1.2);
  blk(W-2.1,.3,W-.4,1.0,2.0,H('#5a4028'));dec(W-1.3,1.0,W-1.2,1.02,.2,1.9,H('#2a2018'));lt('wardrobe','Gardırop',W-1.25,.95,1.6);
  blk(W-.95,2.8,W-.3,4.8,.9,H('#8a8a84'));dec(W-.95,2.8,W-.3,4.8,.9,.95,H('#3a3a38'));lt('kitchen','Mutfak Dolabı',W-.6,3.8,1.6);
  fridge(W-.45,5.9,-.3);
  blk(2.6,2.5,4.3,3.8,.78,H('#7a5a38'));for(const [x,z] of[[2.3,3.0],[4.6,3.0],[3.4,2.2],[3.4,4.1]])dec(x-.2,z-.2,x+.2,z+.2,0,.5,H('#5e4630'));
  blk(.8,D-2.4,3.0,D-1.4,.8,CLOTH[R()*4|0]);dec(.8,D-1.65,3.0,D-1.4,.8,1.25,mulc(CLOTH[1],.9));
  mb.quad([3.4,.01,D-2.6],[3.4,.01,D-.6],[6.2,.01,D-.6],[6.2,.01,D-2.6],mulc(H('#7a4a3a'),dim),null,null,null,[4,-1,3])
 }else if(type==='market'){
  for(const z of[2.3,4.0])for(const [x0,x1] of[[1.0,Math.min(3.7,W/2-1.1)],[Math.max(W-3.7,W/2+1.1),W-1.0]]){blk(x0,z-.3,x1,z+.3,1.5,H('#8a8478'));goods(x0,z-.3,x1,z+.3,1.5);for(const y of[.5,1.0])dec(x0,z-.34,x1,z-.3,y,y+.04,H('#5a554a'));lt('shelf','Market Rafı',(x0+x1)/2,z,2.1)}
  fridge(W-.9,.6,.3);fridge(W-2.65,.6,.3);
  blk(W-3.0,D-1.9,W-.5,D-1.1,1.0,H('#6a5a46'));dec(W-2.4,D-1.9,W-1.9,D-1.5,1.0,1.2,H('#2a2a2a'));lt('register','Kasa',W-1.75,D-1.5,1.8);
  blk(.4,D-1.7,1.3,D-.8,.6,H('#6e5232'));blk(2.2,D-1.5,2.9,D-.8,.45,H('#6e5232'))
 }else if(type==='ofis'){
  const dk=H('#6a5a46');
  [[1.2,2.0],[W-3.2,2.0],[1.2,4.2],[W-3.2,4.2]].forEach(([x,z],k)=>{blk(x,z,x+2.0,z+.9,.78,dk);dec(x+.7,z+.2,x+1.3,z+.3,.78,1.15,H('#1a1c20'));dec(x+.8,z+.3,x+1.2,z+.4,.78,.82,H('#2a2a2a'));dec(x+.7,z+1.1,x+1.2,z+1.6,0,.5,H('#2a2a30'));if(k%2===0)lt('drawer','Masa Çekmecesi',x+1,z+.5,1.5)});
  for(let k=0;k<3;k++){const x=1.2+k*1.6;blk(x,.3,x+.85,.95,1.4,H('#7a8084'));dec(x+.1,.95,x+.75,.97,.4,1.3,H('#4a4e52'));lt('cabinet','Dosya Dolabı',x+.42,.9,1.4)}
  blk(W-1.5,.3,W-.4,1.1,1.9,H('#a8352c'));dec(W-1.35,1.1,W-.55,1.12,.9,1.7,H('#2a3a48'));lt('vending','Otomat',W-.95,1.0,1.5);
  dec(.02,D/2-.3,.3,D/2+.3,1.3,1.7,H('#e4e2dc'));dec(.28,D/2-.05,.32,D/2+.05,1.4,1.6,H('#c23b2a'));lt('medkit','İlk Yardım Dolabı',.7,D/2,1.5);solid(0,D/2-.3,.3,D/2+.3)
 }else{
  [[1.5,1.6],[4.6,1.6],[1.5,4.5]].forEach(([x,z])=>{blk(x,z,x+1.5,z+1.5,1.3,H('#7a6244'));dec(x,z,x+1.5,z+1.5,.4,.45,H('#4a3a28'));dec(x,z,x+1.5,z+1.5,.85,.9,H('#4a3a28'));lt('crateI','Kasa Yığını',x+.75,z+.75,1.9)});
  blk(W-4.4,.3,W-.4,1.0,1.9,METAL);for(const y of[.55,1.1,1.65])dec(W-4.4,.3,W-.4,1.0,y,y+.05,H('#4a3a28'));goods(W-4.4,.3,W-.4,1.0,1.9);lt('rack','Depo Rafı',W-2.4,.95,2.6);
  blk(.3,D-4.2,1.1,D-2.0,.9,H('#6a5036'));dec(.4,D-3.4,.8,D-2.8,.9,1.1,H('#a8352c'));lt('toolbox','Alet Çantası',.7,D-3.1,1.6);
  for(const [x,z] of[[W-1.1,D-1.4],[W-1.1,D-2.8],[W-2.4,D-1.4]]){solid(x-.28,z-.28,x+.28,z+.28);mb.cyl('y',x,0,z,.28,.8,10,mulc(H('#2f4f6e'),dim),mulc(H('#2f4f6e'),dim*1.2))}
 }
 // düzenleyiciden gelen eşyalar
 if(b.fu)for(const f of b.fu){const F=INTFU[f[0]];if(!F)continue;const sw=f[3]?F.d:F.w,sd=f[3]?F.w:F.d,x=Math.max(sw/2,Math.min(W-sw/2,f[1])),z=Math.max(sd/2,Math.min(D-sd/2,f[2]));
  if(Math.abs(x-W/2)<1.1+sw/2&&z+sd/2>D-1.5)continue;const c=H(F.c);blk(x-sw/2,z-sd/2,x+sw/2,z+sd/2,F.h,c);if(F.top)dec(x-sw/2+.05,z-sd/2+.05,x+sw/2-.05,z+sd/2-.05,F.h,F.h+.08,H(F.top));if(F.loot)lt(F.loot,F.n,x,z,Math.max(1.4,Math.min(sw,sd)+1))}
 // extra crates for taller buildings
 for(let k=0;k<b.floors-1;k++)for(let t=0;t<40;t++){const x=1+R()*(W-3),z=1+R()*(D-4);if(!isFree(x-.75,z-.75,x+1.55,z+1.55)||(z>D-3.4&&Math.abs(x+.4-W/2)<2))continue;blk(x,z,x+.8,z+.8,.8,H('#6e5232'));lt('crateI','Kasa',x+.4,z+.4,1.5);break}
 // rubble in ruined / burned rooms
 for(let k=0;k<(ruin?9:burn?6:2);k++){const x=.8+R()*(W-1.6),z=.8+R()*(D-2.4);if(!isFree(x-.3,z-.3,x+.3,z+.3))continue;const s=.15+R()*.25;mb.box(x-s,0,z-s,x+s,s*1.2,z+s,mulc(wallC,.55))}
 I.mesh=mb.up(gl);I.win=wb.up(gl);
 // zombies
 const zn=(burn?1:ruin?2:2)+(R()<.5?1:0)+(type==='market'?1:0);
 for(let k=0,t=0;k<zn&&t<80;t++){const x=1+R()*(W-2),z=1+R()*(D-5);if(!isFree(x-.5,z-.5,x+.5,z+.5))continue;
  I.zs.push({x,z,fx:0,fz:1,hp:3,max:3,cd:0,hit:0,walk:R()*6,spd:.8+R()*.3,wander:R()*6.28,wt:0,turn:1,look:ZLOOK(R)});k++}
 if(typeof INTPEND!=='undefined'&&INTPEND&&INTPEND[bi])applyInt(I,INTPEND[bi]);
 return INTC[bi]=I;
}
function applyInt(I,st){I.loot.forEach((l,k)=>{const q=st.l[k];if(q){l.full=!!q[0];if(q[1])l.cont=q[1];else delete l.cont;l.cnt=q[2]}});I.done=!!st.d;if(st.z<I.zs.length)I.zs.length=st.z;if(st.b)I.bags=st.b}
function drawInterior(t,L){
 const I=IN;E.draw(I.mesh,null,null,0,1,0,1);if(I.gate&&!I.gOpen)E.draw(I.gate,null,null,0,1,0,1);E.draw(I.win,null,WHITE,burnOr(I)?.1:clamp(.95-L.nt*.75,.12,.95),1,0,0);
 if(BASE.bed&&I.home){E.draw(MESH.bed,chain(m4.T(BASE.bed.x,0,BASE.bed.z),m4.Ry(BASE.bed.yaw)))}
 if(I.home)for(const ch of BASE.chests)E.draw(ch.t?MESH.chest2:MESH.chest,chain(m4.T(ch.x,0,ch.z),m4.Ry(ch.yaw)));
 if(BASE.benchIn&&I.home){E.draw(MESH.bench,chain(m4.T(BASE.benchIn.x,0,BASE.benchIn.z),m4.Ry(BASE.benchIn.yaw)))}
}
function burnOr(I){return I.b.st===2}
// ---- player's own home (inside view) ----
const HOMEC={};
function makeHome(lv){
 if(HOMEC[lv])return HOMEC[lv];
 const [W,D]=[[6,5],[9,7],[11,8]][lv],S=4,GW=W*S,GD=D*S,sg=new Uint8Array(GW*GD),R=mulberry32(77+lv);
 const wallC=[H('#7a5c3c'),H('#6b4e33'),H('#8a8780')][lv],base=mulc(wallC,.6);
 const I={bi:-1,home:true,type:'home',b:{st:0,wall:wallC},W,D,GW,GD,S,sg,loot:[],zs:[],bags:[],mesh:null,win:null,lamp:1,exit:{x:W/2,z:D-.2},bed:null,done:true};
 const mb=Object.assign(new MB(),{auto:1}),wb=new MB();
 const f0=[H('#6b5338'),H('#5e4830')];
 for(let j=0;j<D;j++)for(let i=0;i<W;i++){const c=mulc(f0[(i+j)&1],.9+R()*.14);flq(mb,i,j,c,"ev")}
 const wh=2.5;
 for(let i=0;i<W;i++){mb.box(i,0,-.3,i+1,wh,0,mulc(wallC,.94+R()*.1),{ao:.75,top:mulc(wallC,1.2)});mb.box(i,0,0,i+1,.14,.06,base)}
 for(let j=0;j<D;j++){mb.box(-.3,0,j,0,wh,j+1,mulc(wallC,.9+R()*.1),{ao:.75,top:mulc(wallC,1.2)});mb.box(W,0,j,W+.3,wh,j+1,mulc(wallC,.9+R()*.1),{ao:.75,top:mulc(wallC,1.2)});mb.box(0,0,j,.06,.14,j+1,base);mb.box(W-.06,0,j,W,.14,j+1,base)}
 mb.box(-.3,0,-.3,0,wh,0,wallC);mb.box(W,0,-.3,W+.3,wh,0,wallC);
 const cx=W/2,fc=mulc(wallC,.85);
 mb.box(-.3,0,D,cx-.9,.5,D+.25,fc,{ao:.8,top:mulc(fc,1.25)});mb.box(cx+.9,0,D,W+.3,.5,D+.25,fc,{ao:.8,top:mulc(fc,1.25)});
 const dc=H('#4a3422');for(const sx of[cx-1,cx+.9])mb.box(sx,0,D-.05,sx+.1,1.7,D+.25,dc);mb.box(cx-1,1.7,D-.05,cx+1,1.8,D+.25,dc);
 const wc=H('#b8ccd4');wb.quad([1.2,1.0,.02],[2.5,1.0,.02],[2.5,2.0,.02],[1.2,2.0,.02],wc,wc,wc,wc,[2,1,6]);wb.quad([W-2.5,1.0,.02],[W-1.2,1.0,.02],[W-1.2,2.0,.02],[W-2.5,2.0,.02],wc,wc,wc,wc,[2,1,6]);
 // rug + small stool + crate decor
 const rg=H('#7a4a3a');mb.quad([W/2-1.3,.012,D/2-1.0],[W/2-1.3,.012,D/2+.6],[W/2+1.3,.012,D/2+.6],[W/2+1.3,.012,D/2-1.0],rg,rg,rg,rg,[4,-1,3]);
 mb.box(W-1.1,0,.4,W-.4,.5,1.1,H('#6e5232'),{ao:.7});mb.box(W-1.0,.5,.5,W-.5,.7,1.0,H('#7a6040'));
 for(let j=Math.floor(.4*S);j<Math.ceil(1.1*S);j++)for(let i=Math.floor((W-1.1)*S);i<Math.ceil((W-.4)*S);i++)sg[j*GW+i]=1;
 I.mesh=mb.up(gl);I.win=wb.up(gl);
 return HOMEC[lv]=I}
