// ===== Nature, resource nodes, props =====
const MESH={};let START_CRATE=null,EXPONDS=[];
function buildNodeMeshes(gl){
 const mk=f=>{const mb=new MB();mb.auto=1;f(mb);return mb.up(gl)};
 const R=mulberry32(5);
 const leafy=(seed,dark)=>mk(mb=>{const R=mulberry32(seed);const tr=H('#4a3524');
  mb.hexa([[-.16,0,-.16],[.16,0,-.16],[.16,0,.16],[-.16,0,.16],[-.1,1.3,-.1],[.1,1.3,-.1],[.1,1.3,.1],[-.1,1.3,.1]],tr,{ao:.6});
  const g=[H('#3a4a24'),H('#45552a'),H('#4e5c2c'),H('#36421f')];
  for(let k=0;k<4;k++){const s=.75-k*.1+R()*.2,y=1+k*.38;const p=mb.push(chain(m4.T((R()-.5)*.5,y,(R()-.5)*.5),m4.Ry(R()*3),m4.Rx((R()-.5)*.3)));
   mb.box(-s,0,-s,s,s*1.05,s,mulc(g[k%4],dark?.8:1),{ao:.75,top:mulc(g[k%4],1.2)});mb.m=p}});
const TT=n=>window.TX&&TX[n]?{top:TX[n],s:[TX[n],TX[n],TX[n],TX[n]]}:null,LT=()=>window.TX?{top:TX.leaf_a,s:[TX.leaf_b,TX.leaf_a,TX.leaf_b,TX.leaf_a]}:null;
const trunkM=(mb,r,h,col,tn)=>mb.thexa([[-r,0,-r],[r,0,-r],[r,0,r],[-r,0,r],[-r*.65,h,-r*.65],[r*.65,h,-r*.65],[r*.65,h,r*.65],[-r*.65,h,r*.65]],col,{ao:.6},TT(tn||'bark'));
 const blobM=(mb,R,x,y,z,s,col,h)=>{const p=mb.push(chain(m4.T(x,y,z),m4.Ry(R()*3)));mb.tbox(-s,-s*(h||.8),-s,s,s*(h||.8),s,col,{ao:.7,top:mulc(col,1.12)},LT());mb.m=p};
 const oakT=seed=>mk(mb=>{const R=mulberry32(seed);trunkM(mb,.2,1.5,H('#5a4128'));const g=[H('#55803a'),H('#5f8a42'),H('#4a7034'),H('#688f46')];
  [[0,2.3,0,.95],[.6,2.0,.2,.7],[-.6,2.1,-.2,.7],[.1,2.0,.65,.65],[-.1,2.1,-.65,.65],[0,2.9,0,.6]].forEach(([x,y,z,s],k)=>blobM(mb,R,x,y,z,s,g[k%4]))});
 const decayT=seed=>mk(mb=>{const R=mulberry32(seed);const tr=H('#3e3026');trunkM(mb,.18,2.2,tr);
  for(const [a,y,l] of[[.3,1.2,1.1],[2.2,1.6,1.0],[4.0,1.9,.9],[5.2,1.4,1.0]]){const p=mb.push(chain(m4.T(0,y,0),m4.Ry(a),m4.Rz(-.75)));mb.box(0,-.05,-.05,l,.05,.05,tr);mb.m=p}
  const g=[H('#6a6a34'),H('#7a6a30'),H('#5a5a2c'),H('#8a5a28')];for(let k=0;k<5;k++){const a=R()*6.28,d=.5+R()*.4,s=.28+R()*.18;blobM(mb,R,Math.cos(a)*d,1.5+R()*1.0,Math.sin(a)*d,s,g[k%4],.6)}});
 const birchT=seed=>mk(mb=>{const R=mulberry32(seed);trunkM(mb,.11,2.0,H('#d8d4c8'),'birch');for(let k=0;k<5;k++)mb.box(-.115,.25+k*.38,-.115,.115,.31+k*.38,.115,H('#2a2824'));
  const g=[H('#7c9a40'),H('#889f48'),H('#6e8c3a')];[[0,2.3,0,.7],[.45,1.9,.15,.5],[-.45,2.0,-.1,.5],[0,2.8,.05,.45]].forEach(([x,y,z,s],k)=>blobM(mb,R,x,y,z,s,g[k%3],.9))});
 const acaciaT=seed=>mk(mb=>{const R=mulberry32(seed);const tr=H('#5a4630');trunkM(mb,.16,2.3,tr);const p=mb.push(chain(m4.T(.2,1.4,0),m4.Rz(-.5)));mb.box(0,0,-.07,.9,.1,.07,tr);mb.m=p;
  const g=[H('#7a8a34'),H('#869640'),H('#6a7a2e')];for(const [x,z,s] of[[0,0,1.25],[.9,.2,.7],[-.8,-.3,.75],[.1,.9,.65],[-.2,-.9,.7]])blobM(mb,R,x,2.6+R()*.15,z,s,g[R()*3|0],.28)});
 const spruceT=seed=>mk(mb=>{const R=mulberry32(seed);mb.box(-.1,0,-.1,.1,1.0,.1,H('#3e2e20'),{ao:.6});const g=[H('#243a28'),H('#2c4430'),H('#1f3223')];
  for(let k=0;k<8;k++){const s=.62-k*.065,y=.55+k*.42;for(const a of[0,.785]){const p=mb.push(chain(m4.T(0,y,0),m4.Ry(a+k*.5)));mb.tbox(-s,0,-s,s,.34,s,g[k%3],{ao:.75,top:mulc(g[k%3],1.2)},TT('needle'));mb.m=p}}
  mb.box(-.07,3.9,-.07,.07,4.4,.07,H('#2c4430'))});
 MESH.tree=[oakT(1),oakT(2),decayT(3),decayT(4),birchT(5),birchT(6),acaciaT(7),acaciaT(8),spruceT(9),spruceT(10)];
 MESH.deadTree=mk(mb=>{const c=H('#4f4639');mb.hexa([[-.14,0,-.14],[.14,0,-.14],[.14,0,.14],[-.14,0,.14],[-.07,2,-.07],[.07,2,-.07],[.07,2,.07],[-.07,2,.07]],c,{ao:.6});
  for(const [y,a,l] of[[1,.7,.9],[1.4,-.9,.8],[1.7,2.2,.6],[.8,3.6,.7]]){const p=mb.push(chain(m4.T(0,y,0),m4.Ry(a),m4.Rz(-.9)));mb.box(-.04,0,-.04,.04,l,.04,c);mb.m=p}});
 MESH.stump=mk(mb=>{mb.cyl('y',0,0,0,.2,.28,8,H('#4a3524'),H('#9a7a52'))});
 const rock=seed=>mk(mb=>{const R=mulberry32(seed),c=H('#6b6a64');const r=()=>.45+R()*.2;
  const b=[[-r(),0,-r()],[r(),0,-r()],[r(),0,r()],[-r(),0,r()]],t=b.map(p=>[p[0]*.6+(R()-.5)*.15,.45+R()*.3,p[2]*.6+(R()-.5)*.15]);
  mb.hexa([...b,...t],c,{ao:.6,top:H('#807e76')});const p=mb.push(m4.T(.45,0,.3));mb.box(-.2,0,-.2,.2,.28,.18,H('#5e5d58'),{ao:.6});mb.m=p});
 MESH.rock=[rock(11),rock(12)];
 MESH.scrap=mk(mb=>{const R=mulberry32(21);const cs=[H('#6e3f24'),H('#5a5550'),H('#7a4a2e'),H('#3f4a52')];
  for(let k=0;k<7;k++){const p=mb.push(chain(m4.T((R()-.5)*.8,R()*.25,(R()-.5)*.8),m4.Ry(R()*6),m4.Rz((R()-.5)*.8)));mb.box(-.3,0,-.15,.3,.12+R()*.2,.15,cs[k%4],{ao:.7});mb.m=p}
  mb.cyl('y',.35,0,-.3,.26,.16,10,TIRE,RIM)});
 const limbF=(mb,c,c2,cut,x,z,a,segs,w0)=>{let px=x,pz=z,ang=a;for(let i=0;i<segs.length;i++){const [len,bend]=segs[i],w=w0*(1-i*.17);ang+=bend;const p=mb.push(chain(m4.T(px,0,pz),m4.Ry(ang)));
    mb.box(-w/2,0,0,w/2,w*.95,len+.02,i%2?c2:c,{ao:.7});if(i===segs.length-1)mb.box(-w/2*.8,.005,len,w/2*.8,w*.9,len+.025,cut);mb.m=p;px+=Math.sin(ang)*len;pz+=Math.cos(ang)*len}};
 const dalV=f=>mk(mb=>f(mb,H('#6e5238'),H('#5a4230'),H('#c2a374')));
 MESH.pickDal=[
  dalV((mb,c,c2,cut)=>{limbF(mb,c,c2,cut,-.04,-.5,.12,[[.26,0],[.24,.16],[.24,-.2],[.22,.1]],.085);limbF(mb,c,c2,cut,.01,-.12,1.02,[[.2,0],[.17,.25]],.052);mb.box(-.03,.01,-.52,.04,.075,-.47,cut)}),
  dalV((mb,c,c2,cut)=>{limbF(mb,c,c2,cut,0,-.45,0,[[.45,0],[.45,.05]],.07);mb.box(-.03,.02,-.47,.04,.075,-.43,cut)}),
  dalV((mb,c,c2,cut)=>{limbF(mb,c,c2,cut,-.3,-.3,-.6,[[.2,.0],[.2,.35],[.2,.3],[.2,.3],[.18,.3]],.07)}),
  dalV((mb,c,c2,cut)=>{limbF(mb,c,c2,cut,0,-.35,0,[[.3,0],[.25,.02]],.075);limbF(mb,c,c2,cut,0,-.05,.7,[[.22,0],[.15,.1]],.05);limbF(mb,c,c2,cut,0,-.1,-.65,[[.2,0],[.18,-.1]],.05)}),
  dalV((mb,c,c2,cut)=>{limbF(mb,c,c2,cut,0,-.25,.3,[[.3,0]],.1);mb.box(-.08,0,.02,.0,.09,.08,c2);limbF(mb,c,c2,cut,.03,-.05,1.6,[[.1,0]],.045)}),
  dalV((mb,c,c2,cut)=>{limbF(mb,c,c2,cut,-.1,-.5,.05,[[.25,0],[.25,-.12],[.25,-.1],[.2,.05]],.065);limbF(mb,c,c2,cut,-.09,-.12,-.75,[[.16,0],[.15,-.1]],.04);limbF(mb,c,c2,cut,-.06,.28,.8,[[.12,0]],.035)})];
 const pondMesh=(rx,rz,lob,ph)=>mk(mb=>{const S=22,p=[];for(let k=0;k<S;k++){const a=k/S*6.2832,j=1+Math.sin(a*3+1+ph)*.08+Math.sin(a*5+ph)*.05+Math.sin(a*2+ph*2)*lob;p.push([Math.cos(a)*rx*j,Math.sin(a)*rz*j])}
  const mud=H('#4a3b28'),mud2=H('#5a4a30');for(let k=0;k<S;k++){const q=p[k],r=p[(k+1)%S],g=1.22;mb.quad([q[0]*g,.012,q[1]*g],[r[0]*g,.012,r[1]*g],[r[0],.012,r[1]],[q[0],.012,q[1]],mud2,mud2,mud,mud,[0,-1,0])}
  const cc=H('#3d5f66');for(let k=0;k<S;k++){const q=p[k],r=p[(k+1)%S];mb.quad([0,.03,0],[q[0],.03,q[1]],[r[0],.03,r[1]],[0,.03,0],cc,cc,cc,cc,[0,-1,0])}
  const R=mulberry32(88);for(let k=0;k<9;k++){const a=R()*6.28,d=1.12+R()*.1,x=Math.cos(a)*rx*d,z=Math.sin(a)*rz*d;mb.box(x-.025,0,z-.025,x+.025,.7+R()*.5,z+.025,H('#5a6a30'));mb.box(x-.05,.6,z-.05,x+.05,.82,z+.05,H('#5a3a22'))}});
 MESH.pond=pondMesh(PONDC.rx,PONDC.rz,0,0);MESH.pondMesh=pondMesh;
 MESH.zpole=mk(mb=>{const w=H('#5a4128'),m=H('#8a8f94'),r=H('#c0392b');mb.box(-.12,0,-.12,.12,4.1,.12,w,{ao:.6});mb.box(-.2,3.7,-.2,.2,4.2,.2,w);mb.box(-.5,4.05,-.06,.5,4.15,.06,m);mb.box(-.22,2.2,-.14,.22,2.5,.14,r)});
MESH.heli=mk(mb=>{const b=H('#4a5448'),b2=H('#343b34'),g=H('#2b3a44'),m=H('#1e1f1e');
 mb.box(-.55,0,-1.1,.55,1.1,.9,b,{ao:.6});mb.box(-.5,.3,.9,.5,.95,1.5,b2);mb.box(-.4,.2,-1.1,.4,.9,-1.6,g);
 mb.box(-.14,.5,-1.5,.14,.95,-3.6,b2);mb.box(-.05,.9,-3.4,.05,1.9,-3.7,b2);mb.box(-.5,-.12,-.9,-.4,0,.8,m);mb.box(.4,-.12,-.9,.5,0,.8,m);
 mb.box(-.5,1.1,-.3,.5,1.25,.3,m);mb.box(-.1,1.25,-.1,.1,1.5,.1,m)});
MESH.rotor=mk(mb=>{const m=H('#15161a');mb.box(-3.4,0,-.09,3.4,.04,.09,m);mb.box(-.09,0,-3.4,.09,.04,3.4,m)});
MESH.rope=mk(mb=>{const a=H('#8a7a52'),d=H('#5e5238');for(let k=0;k<20;k++){const y0=-1+k*.05;mb.box(-.04,y0,-.04,.04,y0+.05,.04,k%2?a:d)}mb.box(-.07,-.04,-.07,.07,0,.07,H('#2a2c2e'))});
MESH.zcable=mk(mb=>{mb.box(0,-.025,-.025,1,.025,.025,H('#2a2a2a'))});
MESH.zhandle=mk(mb=>{const m=H('#8a8f94');mb.box(-.07,0,-.05,.07,.12,.05,m);mb.box(-.4,-.5,-.04,.4,-.43,.04,H('#3a3a3a'))});
MESH.boatG=mk(mb=>{const w=H('#8a6a44'),w2=H('#6a4c2e'),tr=H('#5a7a8a'),s=H('#9a7a52');
 mb.box(-.5,0,-1.2,.5,.1,1.2,w2);for(const sx of[-1,1]){mb.box(sx*.5-.05,.08,-1.3,sx*.5+.05,.5,1.3,w);mb.box(sx*.53-.05,.42,-1.3,sx*.53+.05,.5,1.3,tr)}
 mb.box(-.45,.08,1.15,.45,.5,1.25,w);mb.box(-.3,.08,-1.45,.3,.5,-1.3,w);mb.box(-.5,.3,-.4,.5,.36,-.1,s);mb.box(-.5,.3,.5,.5,.36,.8,s);
 const p=mb.push(m4.Ry(.3));mb.box(.55,.35,-.9,.62,.4,.9,w2);mb.m=p;});
const yacht=(broken)=>mk(mb=>{const hw=broken?H('#6e6a60'):H('#f0efe8'),st=broken?H('#7a2f28'):H('#c62f2a'),dk=broken?H('#5a4c3c'):H('#7a6a56'),gl=broken?H('#3a474c'):H('#2f5a72'),sd=broken?H('#4a4e50'):H('#2a2e32'),en=broken?H('#3a3a38'):H('#202226');
 const p0=mb.push(broken?chain(m4.Rz(.38),m4.Rx(.12),m4.T(0,-.08,0)):m4.T(0,.1,0));
 mb.box(-.5,0,-1.25,.5,.4,.55,hw,{ao:.8});mb.box(-.4,0,.55,.4,.4,1.05,hw);mb.box(-.26,0,1.05,.26,.4,1.4,hw);mb.box(-.1,.12,1.4,.1,.4,1.6,hw);
 mb.box(-.52,.2,-1.27,.52,.27,.55,st);mb.box(-.42,.2,.55,.42,.27,1.05,st);mb.box(-.28,.2,1.05,.28,.27,1.4,st);
 mb.box(-.46,.4,-1.2,.46,.44,.5,dk);mb.box(-.36,.4,.5,.36,.44,.98,hw);mb.box(-.3,.4,.98,.3,.46,1.28,hw);
 mb.box(-.44,.44,.05,.44,.6,.12,hw);mb.box(-.4,.46,-.1,.4,.8,.0,gl);mb.box(-.42,.8,-.12,.42,.84,.02,hw);
 mb.box(-.34,.44,-.3,.34,.52,-.12,sd);mb.box(-.34,.44,-.9,-.04,.7,-.45,sd);mb.box(.04,.44,-.9,.34,.7,-.45,sd);
 mb.box(-.14,.44,-1.3,.14,.9,-1.2,en);mb.box(-.1,.9,-1.34,.1,1.0,-1.16,en);mb.box(-.04,.0,-1.32,.04,.45,-1.28,en);
 if(broken){mb.box(-.3,.5,-.85,.2,.62,-.5,H('#3a2c20'));mb.box(.2,.4,.2,.45,.6,.5,H('#58503e'));
 const bk=H('#1e1a16'),rs=H('#6a3a22');
 mb.box(-.5,.28,.1,-.2,.42,.55,bk);mb.box(.15,.3,.3,.52,.44,.6,bk);mb.box(-.2,.36,-.5,.1,.44,-.2,bk);
 mb.box(-.38,.84,-.08,-.3,1.05,-.02,rs);mb.box(.3,.7,-.1,.4,.82,-.04,rs);mb.box(-.08,.82,-.1,.08,.9,-.02,rs);
 mb.box(-.5,.1,.2,-.46,.3,.34,bk);mb.box(.46,.14,-.6,.5,.32,-.4,bk);mb.box(.2,.44,-.9,.34,.52,-.7,bk);
 mb.box(-.1,.12,1.5,.1,.3,1.6,bk);mb.box(-.26,.3,1.1,-.06,.4,1.3,bk)}
 mb.m=p0});
MESH.yachtG=yacht(false);MESH.yachtB=yacht(true);
MESH.vapur=mk(mb=>{const hl=H('#3a3f46'),rd=H('#8a2b22'),wh=H('#d9d5c8'),w2=H('#b9b4a4'),gl=H('#2b3b4b'),bk=H('#222');
 mb.box(-2.4,0,-8,2.4,1.7,6.5,hl,{ao:.8});mb.box(-1.9,0,6.5,1.9,1.7,8.2,hl);mb.box(-1.2,0,8.2,1.2,1.7,9.2,hl);mb.box(-2.5,.5,-8,2.5,.8,6.5,rd);
 mb.box(-2.2,1.7,-7,2.2,3.0,5.5,wh);mb.box(-1.7,3.0,-5,1.7,4.3,3.5,w2);mb.box(-1.75,3.4,-5.05,1.75,3.9,3.55,gl);mb.box(-1.2,4.3,-2.5,1.2,5.1,1.5,wh);mb.box(-1.15,4.5,-2.55,1.15,4.9,1.55,gl);
 mb.cyl('y',0,4.3,-4.2,.55,2.6,8,rd,rd);mb.box(-.6,6.7,-4.8,.6,7.1,-3.6,bk);mb.cyl('y',.9,1.7,6,.07,5,5,bk,bk);for(let q=-6;q<5;q+=1.8)mb.box(-2.25,2.0,q,-2.2,2.5,q+.9,gl),mb.box(2.2,2.0,q,2.25,2.5,q+.9,gl);
});
MESH.boatB=mk(mb=>{const w=H('#6b5a40'),w2=H('#4d3d2a'),m=H('#4d5a2e'),k=H('#9a8a66');
 const p=mb.push(chain(m4.Rz(.28),m4.T(0,.1,0)));
 mb.box(-.5,0,-1.2,.5,.1,-.2,w2);mb.box(-.5,0,.45,.5,.1,1.2,w2);mb.box(-.25,.02,-.2,.3,.06,.45,m);
 mb.box(-.55,.08,-1.3,-.45,.5,.2,w);mb.box(-.55,.08,.7,-.45,.42,1.3,w2);mb.box(.45,.08,-1.3,.55,.5,-.3,w);mb.box(.45,.08,.3,.55,.28,.9,w2);
 mb.box(-.4,.08,1.15,.4,.4,1.25,w);mb.box(-.3,.08,-1.45,.3,.5,-1.3,w2);mb.box(-.5,.3,.2,.5,.34,.4,k);
 mb.m=p;mb.box(.7,.04,-.4,1.2,.1,.55,w2);mb.box(-1.1,.03,.2,-.7,.09,.95,m);
 const q=mb.push(chain(m4.T(.2,.25,-.9),m4.Rz(-.5),m4.Rx(.3)));mb.box(-.05,0,-.05,.05,.7,.05,k);mb.m=q;});
const GLY={'Ş':[' ####','#    ','#    ',' ### ','    #','    #','#### ','  #  '],'E':['#####','#    ','#    ','#### ','#    ','#    ','#####'],'H':['#   #','#   #','#   #','#####','#   #','#   #','#   #'],'İ':['#####','  #  ','  #  ','  #  ','  #  ','  #  ','#####','','  #  '],'R':['#### ','#   #','#   #','#### ','# #  ','#  # ','#   #'],'M':['#   #','## ##','# # #','# # #','#   #','#   #','#   #'],'K':['#   #','#  # ','# #  ','##   ','# #  ','#  # ','#   #'],'Z':['#####','    #','   # ','  #  ',' #   ','#    ','#####'],'>':['#####','##   ','# #  ','#  # ','#   #','     ','     ']};
function signText(mb,txt,col){const n=txt.length,u=3.3/(n*6-1);let x=-.15-1.65;for(const ch of txt){const g=GLY[ch];if(g){if(ch==='İ'){mb.box(x+2*u,.16+u,.09,x+3*u,.16+2*u,.104,col)}
  if(ch==='Ş'){}
  g.forEach((row,r)=>{if(!row)return;let rr=r;if(ch==='İ'&&r===8)return;for(let c=0;c<5;c++)if(row[c]==='#'){const yy=r===7&&ch==='Ş'?-.04+(-6-0)*u+.16:.16-(rr)*u;mb.box(x+c*u,yy-u,.09,x+(c+1)*u,yy,.104,col)}})}x+=6*u}}
const SGC=H('#8c9a84');
const mkSign=(txt)=>mk(mb=>{const w=H('#4a3d2d'),w2=H('#3a3024'),b=H('#33463b'),f=H('#a89d7c'),dk=H('#16140f');
 mb.box(-1.84,0,-.1,-1.66,1.15,.1,w,{ao:.6});mb.box(-1.9,1.1,-.12,-1.6,1.3,.1,w2);mb.box(-1.8,.9,-.12,-1.7,1.2,.1,w2);
 {const p=mb.push(chain(m4.T(1.2,.12,1.25),m4.Ry(.55),m4.Rz(.04)));mb.box(-.09,0,-.09,.09,1.7,.09,w2);mb.m=p}
 {const p=mb.push(chain(m4.T(.15,.34,-.35),m4.Ry(.16),m4.Rz(.07),m4.Rx(-1.36)));mb.box(-2.2,-.7,-.07,1.9,.7,.07,f);mb.box(-2.12,-.62,-.09,1.82,.62,.09,b);mb.box(-2.12,.3,-.1,-1.7,.62,.1,H('#2a2a22'));mb.box(1.55,-.62,-.1,1.82,-.2,.1,H('#2a2a22'));signText(mb,txt,SGC);mb.m=p}
 mb.box(-2.4,.02,.3,-1.6,.1,.6,w2)});
MESH.signB=mkSign('ŞEHİR MERKEZİ');MESH.signA=mkSign('ŞEHİR MERKEZİ >');
MESH.sign=mk(mb=>{const w=H('#5a4128'),b=H('#2f4a3a'),f=H('#d9cfa8');for(const x of[-1.75,1.75])mb.box(x-.09,0,-.09,x+.09,3.3,.09,w,{ao:.6});mb.box(-2.2,2.15,-.07,2.2,3.55,.07,f);mb.box(-2.12,2.23,-.09,2.12,3.47,.09,b);mb.box(-1.8,2.05,-.04,1.8,2.15,.04,w)});
 const mush=(cap,spot)=>mk(mb=>{const st=H('#e8dcc2');for(const [x,z,s] of [[0,0,1],[.11,.07,.65],[-.08,.1,.5]]){mb.box(x-.025*s,0,z-.025*s,x+.025*s,.09*s,z+.025*s,st);mb.box(x-.07*s,.08*s,z-.07*s,x+.07*s,.115*s,z+.07*s,H(cap));mb.box(x-.045*s,.115*s,z-.045*s,x+.045*s,.135*s,z+.045*s,H(cap));if(spot){mb.box(x-.02*s,.135*s,z-.02*s,x+.012*s,.142*s,z+.012*s,H('#f6f1e4'));mb.box(x+.03*s,.115*s,z-.05*s,x+.055*s,.121*s,z-.03*s,H('#f6f1e4'))}}});
 MESH.pickMantar=[mush('#8a5a34',0),mush('#c8472e',1)];
 MESH.spark=mk(mb=>{const y=H('#fff3b0');mb.box(-.03,-.1,-.03,.03,.1,.03,y);mb.box(-.1,-.03,-.03,.1,.03,.03,y);mb.box(-.03,-.03,-.1,.03,.03,.1,H('#fffbe0'))});
 MESH.pickKutu=mk(mb=>{const c=H('#8d8f8a');mb.cyl('y',0,0,0,.075,.11,10,c,H('#1d1d1c'));mb.box(-.075,.0,-.005,-.07,.11,.005,H('#b5b7b0'))});
 MESH.pickTas=mk(mb=>{const c=H('#8a8a84'),d=H('#5e5e5a'),l=H('#b4b4ac');
  const rock=(x,z,w,h,dd,cc)=>{mb.hexa([[x-w,0,z-dd],[x+w,0,z-dd*.8],[x+w*.9,0,z+dd],[x-w*.8,0,z+dd*.9],[x-w*.6,h*.8,z-dd*.5],[x+w*.5,h,z-dd*.4],[x+w*.5,h*.9,z+dd*.5],[x-w*.5,h*.85,z+dd*.4]],cc,{ao:.7,top:mulc(cc,1.25)})};
  rock(-.08,-.02,.17,.15,.14,c);rock(.17,.07,.12,.11,.1,mulc(c,.9));rock(.0,.17,.1,.09,.09,mulc(c,1.1));mb.box(-.14,.14,-.05,-.06,.16,.02,l);mb.box(.0,0,-.16,.07,.03,-.11,d)});
}
function placeNature(sp){
 const R=mulberry32(sp.seed+321);const F=N*N/4096,FC=Math.max(.01,CITY*FOREST_Z/1408);
 const freeCell=(x,z,r)=>(!PATH.length||pathD(x,z)>2.1)&&hmAt(x,z)===0&&hmAt(x-r,z-r)===0&&hmAt(x+r,z+r)===0&&hmAt(x-r,z+r)===0&&hmAt(x+r,z-r)===0;
 const clearB=(x,z,r)=>{for(let a=0;a<8;a++){if(hmAt(x+Math.cos(a*.785)*r,z+Math.sin(a*.785)*r)>0)return false}return true};
 for(const s of SIGNS)markRect(s.x-2.5*s.s,s.z-.8,s.x+2.5*s.s,s.z+.8,.01,0);
 const inPlot=(x,z,m=0)=>(sp.ponds&&sp.ponds.some(p=>Math.hypot(x-p.x,z-p.z)<Math.max(p.rx,p.rz)*1.25+1.4+m))||(sp.camp&&Math.hypot(x-sp.camp.x,z-sp.camp.z)<9+m)||(typeof inCampOV==='function'&&inCampOV(sp.k,x,z,m))||(sp.prison&&Math.abs(x-sp.prison.x)<52+m&&Math.abs(z-sp.prison.z)<40+m)||(x>PLOT.x0-m&&x<PLOT.x1+m&&z>PLOT.z0-m&&z<PLOT.z1+m)||(sp.island&&typeof ISLP!=='undefined'&&Math.hypot(x-ISLP.fl[0],z-ISLP.fl[1])<7+m)||(sp.pier&&sp.island&&x>sp.pier.px-24&&Math.abs(z-sp.pier.pz)<12+m)||(sp.jetty&&x>sp.pier.px-12&&Math.abs(z-sp.jetty.z)<4+m)||(sp.pier&&!sp.island&&x>sp.pier.px-1&&x<sp.pier.px+10&&Math.abs(z-sp.pier.pz)<4.5+m);
 const treeV=(x,z,R)=>{const sp=fbm(x*.022+7,z*.022+3),dc=fbm(x*.045+20,z*.045+9),r=R();if(sp>.56)return r<.92?8+(R()*2|0):(R()*2|0);if(dc>.6&&r<.55)return 2+(R()*2|0);if(r<.3)return R()*2|0;if(r<.55)return 4+(R()*2|0);if(r<.75)return 6+(R()*2|0);if(r<.88)return 8+(R()*2|0);return 2+(R()*2|0)};
 const add=(type,x,z,extra)=>{const n=Object.assign({type,x,z,yaw:R()*6.28,s:.85+R()*.35,hp:0,alive:true,v:R()*3|0},extra);if(type==='tree')n.v=treeV(x,z,R);
  n.max=n.hp=type==='tree'?6:type==='rock'?6:5;nodes.push(n);markRect(x-.35,z-.35,x+.35,z+.35,type==='tree'?2.6:.6,1,true);return n};
 // little pond (solid ellipse, built first so trees stay out)
 for(let dz=-PONDC.rz*.92;dz<PONDC.rz*.92;dz+=.5){const f=1-(dz/(PONDC.rz*.95))**2;if(f<=0)continue;const hw=PONDC.rx*.9*Math.sqrt(f);markRect(PONDC.x-hw,PONDC.z+dz,PONDC.x+hw,PONDC.z+dz+.5,.1,1)}
 EXPONDS=sp.ponds||[];for(const p of EXPONDS){if(!p.m)p.m=MESH.pondMesh(p.rx,p.rz,p.lob,p.ph);markPondE(p)}
 // el yapımı harita: MAPOV[k].n (ağaç/kaya/ölü ağaç/hurda) ve .k (dal/taş/mantar) listeleri varsa rastgele üretim yerine onlar kullanılır
 const _ov=(typeof MAPOV!=='undefined'&&MAPOV&&MAPOV[sp.k])||null,OVN=_ov&&_ov.n,OVK=_ov&&_ov.k;
 // dense forest in the south & east (player start)
 if(!OVN)for(let t=0;t<700*F;t++){const x=1.6+R()*(N-3.2),z=1.6+R()*(N-3.2);if(!inForest(x,z)||inPlot(x,z,1.4))continue;if(Math.hypot(x-PC.x,z-PC.z)<14&&R()<.7)continue;if(sp.island&&(T[id(Math.floor(x),Math.floor(z))]!==0||(!isleForest(x,z,N)&&R()<.93)))continue;if(Math.hypot(x-PONDC.x,z-PONDC.z)<5.2)continue;if(!freeCell(x,z,.7)||!clearB(x,z,1.9))continue;
  const r=R();add(r<.66?'tree':r<.88?'rock':r<.94?'dead':'scrap',x,z)}
 // guaranteed rocks & trees near the start clearing
 if(!OVN)for(let k=0;k<13;k++){const a=R()*6.28,d=5.6+R()*3.2,x=PC.x+Math.cos(a)*d,z=PC.z+Math.sin(a)*d;if(inPlot(x,z,.6)||!freeCell(x,z,.8))continue;add(k%3===0?'rock':'tree',x,z)}
 // scattered in the city
 if(!OVN)for(let t=0;t<(CITY>8?900*F:0);t++){const x=1.5+R()*(N-3),z=1.5+R()*(N-3);const tt=T[id(Math.floor(x),Math.floor(z))];
  if(tt!==0||inForest(x,z)||inPlot(x,z,2)||nearExit(x,z,5))continue;if(!freeCell(x,z,.8)||!clearB(x,z,1.9))continue;if(R()<.6)continue;
  const r=R();add(r<.55?(R()<.25?'dead':'tree'):r<.8?'rock':'scrap',x,z)}
 if(OVN)for(const q of OVN){const x=q[1],z=q[2];if(x<.5||z<.5||x>N-.5||z>N-.5)continue;if(typeof inCampOV==='function'&&inCampOV(sp.k,x,z,0))continue;const bi=BI[id(Math.floor(x),Math.floor(z))];if(bi>=0)continue;const nd=add(q[0],x,z);if(q[0]==='tree'&&q[3]!=null)nd.v=q[3]}
 if(OVK)for(const q of OVK){if(typeof inCampOV==='function'&&inCampOV(sp.k,q[1],q[2],0))continue;pickups.push({x:q[1],z:q[2],kind:q[0],yaw:R()*6,alive:true})}
 // pickups
 if(!OVK)for(let t=0,k=0;t<900*F&&k<5+7*F;t++){const a=R()*6.28,d=2+R()*9,x=k<6?PC.x+Math.cos(a)*d:1.8+R()*(N-3.6),z=k<6?PC.z+Math.sin(a)*d:1.8+R()*(N-3.6);if(x<1.5||z<1.5||x>N-1.5||z>N-1.5)continue;if(k>=6&&!inForest(x,z))continue;if(!freeCell(x,z,.3)||Math.hypot(x-PONDC.x,z-PONDC.z)<3.6)continue;pickups.push({x,z,kind:R()<.08?'zmantar':'mantar',yaw:R()*6,alive:true});k++}
 if(!OVK)for(let t=0;t<600*F&&pickups.length<30*FC;t++){const x=1.5+R()*(N-3),z=1.5+R()*(N-3);if(inForest(x,z)||!freeCell(x,z,.3))continue;if(T[id(Math.floor(x),Math.floor(z))]===1&&R()<.7)continue;
  pickups.push({x,z,kind:R()<.55?'dal':'tas',yaw:R()*6,alive:true})}
 if(!OVK)for(let t=0,k=0;t<500&&k<20;t++){const a=R()*6.28,d=1.4+R()*7,x=PC.x+Math.cos(a)*d,z=PC.z+Math.sin(a)*d;if(x<1.5||z<1.5||x>N-1.5||z>N-1.5||!freeCell(x,z,.3))continue;pickups.push({x,z,kind:k%2?'tas':'dal',yaw:R()*6,alive:true});k++}
 if(!OVK)for(let t=0,k=0;t<500*F&&k<26*F;t++){const x=1.8+R()*(N-3.6),z=1.8+R()*(N-3.6);if(!inForest(x,z)||!freeCell(x,z,.3))continue;pickups.push({x,z,kind:R()<.55?'dal':'tas',yaw:R()*6,alive:true});k++}
}
function placeExtras(sp){
START_CRATE=null;
{ // empty tin cans: one close to the start clearing, a few more further out
 const R=mulberry32(sp.seed+77),ok=(x,z)=>x>2&&z>2&&x<N-2&&z<N-2&&hmAt(x,z)===0&&hmAt(x+.4,z)===0&&hmAt(x-.4,z)===0&&hmAt(x,z+.4)===0&&hmAt(x,z-.4)===0&&Math.hypot(x-PONDC.x,z-PONDC.z)>4;
 if(sp.start)for(let t=0;t<300;t++){const a=Math.PI*(1.15+R()*.7),d=4.2+R()*2;const x=PC.x+Math.cos(a)*d,z=PC.z+Math.sin(a)*d;if(!ok(x,z)||(x>PLOT.x0-.5&&x<PLOT.x1+.5&&z>PLOT.z0-.5&&z<PLOT.z1+.5))continue;pickups.push({x,z,kind:'bosKonserve',yaw:R()*6,alive:true,start:true});break}
 for(let t=0,k=0;t<600*(N*N/4096)&&k<3+4*(N*N/4096);t++){const x=2+R()*(N-4),z=2+R()*(N-4);if(!ok(x,z))continue;pickups.push({x,z,kind:'bosKonserve',yaw:R()*6,alive:true});k++}
}
for(const sg of SIGNS)markRect(sg.x-1.75*sg.s-.2,sg.z-.2,sg.x-1.75*sg.s+.2,sg.z+.2,3,1);
if(sp.start){ // plane wreck near the start: holds cloth, a knife and a broken phone
 const R=mulberry32(9),fr=(x,z)=>{for(let dx=-4.6;dx<=3;dx+=.5)for(let dz=-2.4;dz<=2.4;dz+=.5)if(hmAt(x+dx,z+dz)!==0)return false;return true};
 for(let t=0;t<3000;t++){const a=R()*6.2832,d=46+R()*8+t/150,x=PC.x+Math.cos(a)*d,z=PC.z+Math.sin(a)*d;if(x<8||x>N-5||z<5||z>N-8)continue;
  if(x-4.8<PLOT.x1+1&&x+3.2>PLOT.x0-1&&z-2.6<PLOT.z1+1&&z+2.6>PLOT.z0-1)continue;
  if(!fr(x,z)||Math.hypot(x-PONDC.x,z-PONDC.z)<7)continue;
  if((typeof inCampOV==='function'&&inCampOV(sp.k,x,z,8))||(sp.camp&&Math.hypot(x-sp.camp.x,z-sp.camp.z)<14))continue;
  props.push({t:'wreck',x,z,yaw:0});markRect(x-2.2,z-.8,x+1.7,z+.8,1.3,1);markRect(x-4.3,z-.55,x-2.7,z+.55,1.3,1);markRect(x-.6,z+.7,x+.5,z+2.2,.4,1);
  const lx=x-.4,lz=z+1.7+.7;lootables.push({x:lx,z:lz,kind:'wreck',full:true,r:1.5,name:'Uçak Enkazı',start:true,cont:{kumas:4,__tool:'bicak',telefon:1},cont0:{kumas:4,__tool:'bicak',telefon:1},keep:1});START_CRATE={x:lx,z:lz};break}
 if(!START_CRATE)for(let t=0;t<4000;t++){const a=R()*6.2832,d=56+R()*10+t/120,x=PC.x+Math.cos(a)*d,z=PC.z+Math.sin(a)*d;if(x<8||x>N-5||z<5||z>N-8)continue;if(x-4.8<PLOT.x1+1&&x+3.2>PLOT.x0-1&&z-2.6<PLOT.z1+1&&z+2.6>PLOT.z0-1)continue;if(hmAt(x,z)!==0||hmAt(x-2,z)!==0||hmAt(x+1,z)!==0||hmAt(x-.4,z+2.3)!==0||hmAt(x-3.5,z)!==0)continue;if((typeof inCampOV==='function'&&inCampOV(sp.k,x,z,8))||(sp.camp&&Math.hypot(x-sp.camp.x,z-sp.camp.z)<14))continue;
  props.push({t:'wreck',x,z,yaw:0});markRect(x-2.2,z-.8,x+1.7,z+.8,1.3,1);markRect(x-4.3,z-.55,x-2.7,z+.55,1.3,1);const lx=x-.4,lz=z+2.4;lootables.push({x:lx,z:lz,kind:'wreck',full:true,r:1.5,name:'Uçak Enkazı',start:true,cont:{kumas:4,__tool:'bicak',telefon:1},cont0:{kumas:4,__tool:'bicak',telefon:1},keep:1});START_CRATE={x:lx,z:lz};break}}
}
const FIRE_BARRELS=[];

// ===== PRISON =====
let PRISON=null;
function prisonReserve(sp){const c=sp.prison;markRect(c.x-52,c.z-40,c.x+52,c.z+40,.03,0)}
function placePrison(sp){
 const c=sp.prison,cx=c.x,cz=c.z,sec=!!(typeof tutS!=='undefined'&&tutS&&tutS.sec);PRISON={cx,cz,lock:null,opened:!!(typeof tutS!=='undefined'&&tutS&&tutS.kemal),sec,dark:[]};
 const B=(x0,z0,x1,z1,y1,col,sol=1,y0=0)=>{const w=x1-x0,d=z1-z0;props.push({t:'pbx',x:cx+(x0+x1)/2,z:cz+(z0+z1)/2,yaw:0,w,d,y0,y1,c:col});if(sol)markRect(cx+x0,cz+z0,cx+x1,cz+z1,y1,1);return 0};
 const FC='#b9bcbf',FW='#3a3a3a',BR='#8a4a3a';
 const fence=(x0,z0,x1,z1)=>{B(x0,z0,x1,z1,2.1,FC);B(x0-.05,z0-.05,x1+.05,z1+.05,2.45,FW,0,2.1)};
 // zemin
 B(-47,-37,47,37,.03,'#8a7f6a',0);B(-34,-26,34,26,.05,'#7f8286',0);B(-14,-8,22,11,.07,'#7a6e55',0);B(-31,-22,-17,4,.07,'#5e6166',0);
 // dış çit + iç çit
 fence(-46,-36,46,-35.8);fence(-46,35.8,-5,36);fence(5,35.8,46,36);fence(-46,-36,-45.8,36);fence(45.8,-36,46,36);
 B(-5.5,35.4,-4.9,36.4,2.8,'#555');B(4.9,35.4,5.5,36.4,2.8,'#555');
 fence(-34,-26,34,-25.8);fence(-34,25.8,-4,26);fence(4,25.8,34,26);fence(-34,-26,-33.8,26);fence(33.8,-26,34,26);
 B(-4.6,25.4,-4,26.6,3.0,'#555');B(4,25.4,4.6,26.6,3.0,'#555');
 // kuleler
 for(const [tx,tz] of[[-34,-26],[34,-26],[-34,26],[34,26]]){B(tx-1.6,tz-1.6,tx+1.6,tz+1.6,6.4,'#7a7468');B(tx-2.2,tz-2.2,tx+2.2,tz+2.2,7.0,'#4a2a22',0,6.4)}
 for(const [tx,tz] of[[0,-36],[-46,0],[46,0]]){B(tx-1.4,tz-1.4,tx+1.4,tz+1.4,5.2,'#6a5a46');B(tx-1.9,tz-1.9,tx+1.9,tz+1.9,5.9,'#4a2a22',0,5.2)}
 const room=(x0,z0,x1,z1,h,col,side,dc,dw)=>{const t=.4;
  if(side==='n'){B(x0,z0,dc-dw/2,z0+t,h,col);B(dc+dw/2,z0,x1,z0+t,h,col)}else B(x0,z0,x1,z0+t,h,col);
  if(side==='s'){B(x0,z1-t,dc-dw/2,z1,h,col);B(dc+dw/2,z1-t,x1,z1,h,col)}else B(x0,z1-t,x1,z1,h,col);
  if(side==='w'){B(x0,z0+t,x0+t,dc-dw/2,h,col);B(x0,dc+dw/2,x0+t,z1-t,h,col)}else B(x0,z0+t,x0+t,z1-t,h,col);
  if(side==='e'){B(x1-t,z0+t,x1,dc-dw/2,h,col);B(x1-t,dc+dw/2,x1,z1-t,h,col)}else B(x1-t,z0+t,x1,z1-t,h,col)};
 const block=(x0,z0,x1,z1,h)=>{B(x0,z0,x1,z1,h,BR);B(x0-.3,z0-.3,x1+.3,z1+.3,h+.35,'#9a9a94',0,h);
  for(const y of[1.4,3.1,4.8,6.5]){if(y+.9>h)continue;B(x0+.6,z1,x1-.6,z1+.1,y+.9,'#1c2024',0,y);B(x0+.6,z0-.1,x1-.6,z0,y+.9,'#1c2024',0,y);B(x1,z0+.6,x1+.1,z1-.6,y+.9,'#1c2024',0,y);B(x0-.1,z0+.6,x0,z1-.6,y+.9,'#1c2024',0,y)}
  B((x0+x1)/2-1.2,(z0+z1)/2-1.2,(x0+x1)/2+1.2,(z0+z1)/2+1.2,h+1.3,'#6a6a64',0,h+.35)};
 // A BLOKU: hücre bloğu x[-31,-17] z[-22,4], kuzey-güney koridor x[-26,-22]
 {const t=.4;B(-31,-22,-25,-21.6,3.0,'#8c8a82');B(-23,-22,-17,-21.6,3.0,'#8c8a82');B(-26,-22,-25,-21.6,3.0,'#8c8a82',0);
  B(-31,-21.6,-30.6,3.6,3.0,'#8c8a82');B(-17.4,-21.6,-17,3.6,3.0,'#8c8a82');B(-31,3.6,-25.2,4,3.0,'#8c8a82');B(-22.8,3.6,-17,4,3.0,'#8c8a82')}
 for(let i=1;i<5;i++){const z=-22+i*5.2;B(-31,z-.15,-26,z+.15,2.0,'#8c8a82');B(-22,z-.15,-17,z+.15,2.0,'#8c8a82')}
 for(let i=0;i<5;i++){const z0=-22+i*5.2,z1=z0+5.2;
  const bars=(x,open)=>{if(open){B(x-.08,z0,x+.08,z0+1.1,2.0,'#b8b8b0');B(x-.08,z1-1.9,x+.08,z1,2.0,'#b8b8b0')}else B(x-.08,z0,x+.08,z1,2.0,'#b8b8b0',0)};
  bars(-26,true);bars(-22,i!==0);
  B(-30.5,z0+.5,-29.5,z0+2.4,.55,'#6a5a3a',0);B(-18.5,z0+.5,-17.5,z0+2.4,.55,'#6a5a3a',0);B(-27.4,z1-1.4,-26.6,z1-.6,.5,'#d8d8d4',0);B(-21.4,z1-1.4,-22.4,z1-.6,.5,'#d8d8d4',0)}
 // galeri (üst kat görünümü), korkuluk, merdiven
 for(const gx of[-26,-23.2]){B(gx,-21,gx+1.2,-3,3.2,'#6c6e70',0,3.0);B(gx<-24?gx+1.1:gx,-21,gx<-24?gx+1.2:gx+.1,-3,4.0,'#c8b060',0,3.2)}
 for(let k=0;k<6;k++)B(-25,-2.6+k*.5,-23,-2.1+k*.5,.4+k*.46,'#c8b060');
 PRISON.lock=[cx-22.12,cz-22,cx-21.88,cz-16.8];if(!PRISON.opened)markRect(PRISON.lock[0],PRISON.lock[1],PRISON.lock[2],PRISON.lock[3],2.0,1);
 PRISON.dark.push([-31,-22,-17,4]);
 // gizli oda: A'nın kuzeyinde, dolabın arkasında
 B(-26.4,-25.6,-21.6,-25.2,3.0,'#8c8a82');B(-26.4,-25.6,-26,-21.6,3.0,'#8c8a82');B(-22,-25.6,-21.6,-21.6,3.0,'#8c8a82');B(-26,-25.2,-22,-21.6,.06,'#4a4a4a',0);PRISON.dark.push([-26.4,-25.6,-21.6,-21.6]);
 B(-25.4,-25,-23,-24.4,.6,'#6a5a3a',0);
 {const dx0=-25,dz0=-22,dx1=-23,dz1=-21.2;PRISON.secRect=[cx+dx0,cz+dz0,cx+dx1,cz+dz1];PRISON.secPos={x:cx-24,z:cz-20.6};
  if(!sec){props.push({t:'pbx',x:cx-24,z:cz-21.6,yaw:0,w:2,d:.8,y0:0,y1:2.6,c:'#5a4630',hid:1});markRect(cx+dx0,cz+dz0,cx+dx1,cz+dz1,2.6,1)}}
 // B, B2, D, C çok katlı kapalı bloklar
 block(6,-23,22,-11,7.6);block(22,-23,32,-8,7.6);block(23,-4,32,16,7.6);block(-31,8,-13,19,7.6);
 // İDARİ BİNA + müdür odası
 room(-14,-22,4,-8,3.0,'#a89c84','s',-6,2.4);PRISON.dark.push([-14,-22,4,-8]);
 B(-4.2,-22,-3.8,-14.8,3.0,'#a89c84');B(-4,-15,-1.2,-14.6,3.0,'#a89c84');B(1.4,-15,4,-14.6,3.0,'#a89c84');
 B(-13,-21,-10,-19.6,.9,'#5a3e22');B(-13,-11,-11,-9,.9,'#4a4a4a');B(-9,-13,-6,-11.8,.9,'#5a3e22');
 // güney yemekhane + nöbetçi kulübesi
 room(6,13,20,22,3.2,'#a89c84','w',17.5,2.4);B(12,14,16,15,.9,'#5a3e22');
 room(-14,16,-6,23,2.8,'#8a8678','e',19.5,2);B(-13,17,-10,18,.9,'#5a3e22');PRISON.dark.push([-14,16,-6,23]);
 // iç avlu
 for(const [x,z,yw,k] of[[-9,0,.3,0],[-5,5,-.4,1],[-11,7,3.3,2],[0,8,.7,0]]){props.push({t:'tent',x:cx+x,z:cz+z,yaw:yw,c:k,fall:0});markRect(cx+x-1.4,cz+z-1.3,cx+x+1.4,cz+z+1.3,1.6,1)}
 for(let k=0;k<3;k++){B(0,-6+k*1.6,10,-5.1+k*1.6,.18,'#4a3a22',0,.07);B(.2,-5.8+k*1.6,9.8,-5.4+k*1.6,.45,'#4f8a3a',0,.07)}
 for(let k=0;k<3;k++){B(12,1+k*1.6,21,1.9+k*1.6,.18,'#4a3a22',0,.07);B(12.2,1.2+k*1.6,20.8,1.6+k*1.6,.45,'#6a9a3a',0,.07)}
 B(-3.8,-6,-1.6,-3.8,2.4,'#7a8086');B(10.5,-7.5,12.7,-5.3,2.4,'#7a8086');B(21,-6,23,-4,2.4,'#7a8086');
 for(const [x,z] of[[-8,-3,2.2,1.2],[8,4,1.2,1.2],[16,8,2,1.2],[-2,12,1.2,1.2]].map(a=>[a[0],a[1]]))B(x-.8,z-.5,x+.8,z+.5,.8,'#6a5a3a');
 // dış avlu: araçlar (içlerinden birinde tabanca + fener, her oyun rastgele)
 const rr=mulberry32((typeof WSEED!=='undefined'?WSEED:7)+777),pick=(rr()*4)|0;
 [[-26,31,0,'#8a3a2a'],[-14,31.5,1,'#4a5a6a'],[14,31,0,'#a8a290'],[26,32,1,'#5a4a3a']].forEach(([x,z,v,col],k)=>{
  const w=v?1.9:4.4,d=v?4.4:1.9;B(x-w/2,z-d/2,x+w/2,z+d/2,.9,col);B(x-w/2+(v?.15:1),z-d/2+(v?1:.15),x+w/2-(v?.15:1),z+d/2-(v?1:.15),1.5,'#2a3238',0,.9);B(x-w/2,z-d/2,x+w/2,z+d/2,.25,'#1a1a1a',0,0);
  const cont=k===pick?{__tool:'tabanca',fener:1,sarjor:1,pil:1}:[{konserve:1},{su:1,kumas:1},{civi:2}][k%3];
  lootables.push({x:cx+x,z:cz+z+(v?0:2.0),kind:'carwreck',full:true,r:2.4,name:'Terk Edilmiş Araç',cont0:cont,cont:JSON.parse(JSON.stringify(cont)),once:1,keep:1})});
 for(const [x,z] of[[-12,30],[12,28],[-36,-31],[36,-31],[-40,20],[40,10]])B(x-.5,z-.5,x+.5,z+.5,1.0,'#6a2a20');
 // loot (az, tek seferlik)
 const L=(x,z,name,cont,kind='locker')=>lootables.push({x:cx+x,z:cz+z,kind,full:true,r:1.5,name,cont0:cont,cont:JSON.parse(JSON.stringify(cont)),once:1,keep:1});
 L(-24,-24,'Gizli Sandık',{pil:2,bandaj:2});
 L(-28.5,-12,'Hücre Dolabı',{konserve:1,pil:1});L(-19.5,-8.5,'Hücre Dolabı',{kumas:2,civi:2});L(-28.5,-1.4,'Hücre Dolabı',{su:1,mermi:2});
 L(-11.5,-20.3,'Müdür Masası',{mermi:3,kumas:2,konserve:1,pil:1});L(2.8,-20.5,'Müdür Kasası',{sarjor:1,civi:3,bandaj:2});
 L(-9.5,19,'Gardiyan Dolabı',{konserve:1,pil:1});
 L(-8,-3,'Yardım Kasası',{konserve:1,bandaj:1},'crate');L(16,8,'Kasa',{civi:2,kumas:1},'crate');
 if(typeof prisonInit==='function')prisonInit(B,cx,cz);
}
function placeProps(sp){
 const R=mulberry32(sp.seed+654);
 for(const q of CAPT)markRect(q.x-.28,q.z-.28,q.x+.28,q.z+.28,1.9,1);
 if(sp.camp){const c=sp.camp;
  for(const [dx,dz,yw,i,fl] of[[-5,-3.4,.3,0,0],[5.2,-2.8,-.4,1,0],[-.6,5.6,3.3,2,1],[-6.4,3.2,.7,3,1]]){props.push({t:'tent',x:c.x+dx,z:c.z+dz,yaw:yw,c:i,fall:fl});markRect(c.x+dx-1.4,c.z+dz-1.3,c.x+dx+1.4,c.z+dz+1.3,fl?.4:1.6,1)}
  props.push({t:'cfire',x:c.x,z:c.z,yaw:0});markRect(c.x-.6,c.z-.6,c.x+.6,c.z+.6,.5,1);
   for(const [t,dx,dz,yw] of[['logs',-4.2,-.8,.3],['cbench',-4.8,.9,1.57],['cbucket',4,3.4,0],['crate',4.5,2.2,.2],['ctrunk',3.1,-3.2,.15],['cstump',1.2,-3.8,0],['cbench',5.5,.4,1.57],['cpot',-1,1.1,0],['cstump',3.2,-.9,0]])props.push({t,x:c.x+dx,z:c.z+dz,yaw:yw}); // kamp is esyalari (CWORK noktalarinin yaninda)
  for(const [dx,dz,yw,ln] of[[7.2,-.6,1.2,5],[-8,-1.5,.4,4]]){props.push({t:'barr',x:c.x+dx,z:c.z+dz,yaw:yw,len:ln});markOBB(c.x+dx,c.z+dz,ln,.3,yw+1.5708,1.4,1)}}
 if(sp.pier&&!sp.island){const q=sp.pier;props.push({t:'pier',x:q.px,z:q.pz,yaw:q.yaw})}
 if(sp.pier&&sp.island){const q=sp.pier;props.push({t:'quay',x:q.px,z:q.pz,yaw:0});if(sp.jetty)props.push({t:'jetty',x:q.px-.5,z:sp.jetty.z,yaw:0});if(typeof ISLP!=='undefined'&&ISLP.fl){const fx=ISLP.fl[0]+.5,fz=ISLP.fl[1]+.5;props.push({t:'bflag',x:fx,z:fz,yaw:0});for(const s of[-1,1])markRect(fx+s*3.2-.25,fz-.25,fx+s*3.2+.25,fz+.25,6,1)}props.push({t:'plaza',x:q.px-14,z:q.pz,yaw:0});props.push({t:'terminal',x:q.px,z:q.pz,yaw:0});markRect(q.px,q.pz-7.25,q.px+14.6,q.pz-6.85,1.1,1);markRect(q.px,q.pz+6.85,q.px+14.6,q.pz+7.25,1.1,1);markRect(q.px+14.2,q.pz-7.25,q.px+14.6,q.pz+7.25,1.1,1);markRect(q.px+.5,q.pz-3.5,q.px+6.5,q.pz+3.5,6.6,1)}
 // dumpsters & crates near buildings
 for(const b of buildings){
  const fx=b.door+.5,fz=b.z+b.d+.7;
  if(hmAt(fx+.9,fz)===0&&R()<.75){props.push({t:'crate',x:fx+.9,z:fz,yaw:R()*.6});markRect(fx+.6,fz-.3,fx+1.2,fz+.3,.5,1);lootables.push({x:fx+.9,z:fz,kind:'crate',full:true,r:1.1,name:'Kasa'})}
  if(R()<.35){const x=b.x-.8,z=b.z+R()*b.d;if(hmAt(x,z)===0&&T[id(Math.floor(x),Math.floor(z))]!==1){props.push({t:'dumpster',x,z,yaw:1.57});markOBB(x,z,1.4,.8,1.57,.9,1);lootables.push({x:x-.7,z,kind:'dumpster',full:true,r:1.3,name:'Çöp Konteyneri'})}}
 }
 // fire barrels & misc junk on sidewalks
 for(let t=0;t<300&&FIRE_BARRELS.length<8*Math.max(.01,CITY*FOREST_Z/1408)&&SIDE.length;t++){const s=SIDE[R()*SIDE.length|0],k=2+R()*(N-4),vert=R()<.5,x=vert?s+.5+OX:k+OX,z=vert?k+OZ:s+.5+OZ;
  if(hmAt(x,z)>0||inForest(x,z)||z-OZ>=FOREST_Z-.4)continue;FIRE_BARRELS.push({x,z});props.push({t:'fireBarrel',x,z});markRect(x-.3,z-.3,x+.3,z+.3,.9,1)}
 for(let t=0;t<120*(N*N/4096);t++){const x=1.5+R()*(N-3),z=1.5+R()*(N-3);if(hmAt(x,z)>0||inForest(x,z))continue;
  const r=R();props.push({t:r<.3?'barrel':r<.55?'tires':r<.8?'bag':'pallet',x,z,yaw:R()*6})}
}
// kamp ici: baska uretimlerden kalan gorunmez engelleri temizle, sonra sadece cadir ve atesi yeniden isaretle (oyuncu kampta rahat yurusun)
function campClear(c){
 for(let j=Math.floor((c.z-6.5)*2);j<Math.ceil((c.z+7)*2);j++)for(let i=Math.floor((c.x-8)*2);i<Math.ceil((c.x+7.5)*2);i++){if(i<0||j<0||i>=R2||j>=R2)continue;const k=j*R2+i;if(T[Math.floor(j/2)*N+Math.floor(i/2)]===1)continue;SG[k]=0;HM[k]=0;HS[k]=0}
 for(const [dx,dz,fl] of[[-5,-3.4,0],[5.2,-2.8,0],[-.6,5.6,1],[-6.4,3.2,1]])markRect(c.x+dx-1.4,c.z+dz-1.3,c.x+dx+1.4,c.z+dz+1.3,fl?.4:1.6,1);
 markRect(c.x-.6,c.z-.6,c.x+.6,c.z+.6,.5,1)}
function buildProps(mbAt){
 const R=mulberry32(987);
 for(const p of props){const mb=mbAt(p.x,p.z),prev=mb.push(chain(m4.T(p.x,0,p.z),m4.Ry(p.yaw||0)));
  if(p.t==='wreck'){const W=H('#b9bcc0'),W2=H('#c9ccd0'),BK=H('#3a332d'),GL=H('#14181b'),RD=H('#a83a2a'),SC=H('#1c1a17'),MT=H('#8a8f94');
   mb.box(-4.8,0,-2.3,3.4,.03,2.6,SC);
   mb.box(-2.2,.15,-.75,1.6,.75,.75,W,{ao:.6});mb.box(-2.0,.75,-.65,1.4,1.3,.65,W2);mb.box(1.6,.2,-.62,2.3,.95,.62,BK);mb.box(-2.2,.55,-.76,1.6,.62,.76,RD);
   for(let k=0;k<7;k++){mb.box(-1.7+k*.5,.85,-.67,-1.45+k*.5,1.08,.67,GL)}
   mb.box(-2.2,.2,-.6,-2.15,1.2,.6,BK);mb.box(-2.15,.2,.2,-1.7,.6,.6,MT);
   mb.box(-4.3,.3,-.55,-2.7,1.2,.55,W);mb.box(-4.3,.55,-.56,-2.7,.62,.56,RD);mb.box(-4.2,1.2,-.05,-3.4,2.5,.05,W2);mb.box(-4.2,2.2,-.06,-3.9,2.5,.06,RD);
   mb.box(-.6,.2,.7,.5,.32,2.3,W);mb.box(-.6,.2,.7,.5,.34,1.2,BK);mb.box(1.9,.1,.9,2.4,.3,1.3,MT);mb.box(-3.3,.05,1.0,-2.9,.25,1.4,BK);mb.box(.6,.05,-1.7,1.1,.2,-1.3,MT)}
  else if(p.t==='cliff'){cliffProp(mb,p)}
  else if(p.t==='crate'){const c=H('#6e5232');mb.box(-.3,0,-.3,.3,.55,.3,c,{ao:.6});mb.box(-.31,.25,-.31,.31,.3,.31,mulc(c,.7))}
  else if(p.t==='dumpster'){const c=H('#3a5240');mb.box(-.7,0,-.4,.7,.85,.4,c,{ao:.6});const p2=mb.push(chain(m4.T(0,.85,-.4),m4.Rx(.5)));mb.box(-.72,0,0,.72,.05,.8,mulc(c,1.1));mb.m=p2;mb.box(-.6,0,-.42,-.4,.15,-.38,TIRE)}
  else if(p.t==='fireBarrel'){mb.cyl('y',0,0,0,.24,.62,10,H('#4a3a2c'),H('#140e0a'))}
  else if(p.t==='barrel'){const c=[H('#2f4f6e'),H('#7a3a24'),H('#5a6a3a')][R()*3|0];if(R()<.4){const p2=mb.push(chain(m4.T(0,.24,0),m4.Rz(1.57)));mb.cyl('y',0,-.32,0,.24,.64,10,c);mb.m=p2}else mb.cyl('y',0,0,0,.24,.64,10,c)}
  else if(p.t==='tires'){for(let k=0;k<1+(R()*3|0);k++)mb.cyl('y',0,k*.16,0,.27,.15,10,TIRE,H('#0a0a0a'))}
  else if(p.t==='bag'){mb.hexa([[-.22,0,-.18],[.22,0,-.18],[.22,0,.18],[-.22,0,.18],[-.12,.3,-.1],[.12,.3,-.1],[.12,.3,.1],[-.12,.3,.1]],H('#1a1a1c'),{ao:.7})}
  else if(p.t==='quay'){const sl=H('#a65a42'),ln=H('#86442f'),kb=H('#7d7468'),gr=H('#5b7b3a'),rl=H('#4a4d52');
   mb.box(0,-.2,-7,14.6,.05,7,sl,{ao:.8});
   for(let k=1;k<7;k++)mb.box(k*2.0,.05,-7,k*2.0+.06,.057,7,ln);for(let m=1;m<7;m++)mb.box(0,.05,m*2-7,14.6,.057,m*2-6.94,ln);
   mb.box(0,.05,-.18,14.6,.06,.18,mulc(ln,.85));
   mb.box(14.2,-.1,-7.2,14.7,.34,7.2,kb);mb.box(0,-.1,-7.25,14.7,.34,-6.85,kb);mb.box(0,-.1,6.85,14.7,.34,7.25,kb);
   for(let k=0;k<12;k++){const x=1+k*1.2;for(const z of[-7,7])mb.box(x-.04,.34,z-.04,x+.04,1.15,z+.04,rl);}
   mb.box(1,1.05,-7.03,14.4,1.1,-6.97,rl);mb.box(1,1.05,6.97,14.4,1.1,7.03,rl);mb.box(1,.7,-7.03,14.4,.74,-6.97,rl);mb.box(1,.7,6.97,14.4,.74,7.03,rl);
   for(let k=0;k<12;k++){const z=-6.6+k*1.2;mb.box(14.26,.34,z-.04,14.34,1.15,z+.04,rl)}mb.box(14.26,1.05,-7,14.34,1.1,7,rl);mb.box(14.26,.7,-7,14.34,.74,7,rl);
   for(const z of[-3.2,3.2]){mb.box(7.2,.0,z-.8,10.2,.38,z+.8,kb);mb.box(7.3,.38,z-.7,10.1,.44,z+.7,gr);mb.cyl('y',8.7,.44,z,.1,1.7,6,H('#5a4430'),H('#5a4430'));mb.cyl('y',8.7,1.9,z,.8,1.3,8,H('#4a6a30'),H('#6a8a40'))}
   mb.cyl('y',11.6,0,0,.07,5.2,6,H('#4b4f55'),H('#4b4f55'));mb.box(11.5,5.1,-.8,11.7,5.18,.8,H('#4b4f55'));mb.box(11.45,4.98,-.9,11.75,5.1,-.65,H('#e8e2c8'));mb.box(11.45,4.98,.65,11.75,5.1,.9,H('#e8e2c8'));
   mb.box(-.1,.0,-5.9,.1,6.2,-5.7,H('#d7d3c8'));mb.box(.1,4.6,-5.85,1.8,5.9,-5.75,H('#c3272b'));mb.box(.5,5.0,-5.86,.95,5.45,-5.74,H('#f2eee8'))}
  else if(p.t==='plaza'){const sl=H('#a65a42'),ln=H('#86442f'),kb=H('#7d7468'),gr=H('#5b7b3a');
   mb.box(0,-.2,-9,14.3,.04,9,sl,{ao:.8});
   for(let k=1;k<7;k++)mb.box(k*2.0,.04,-9,k*2.0+.06,.047,9,ln);for(let m=1;m<9;m++)mb.box(0,.04,m*2-9,14.3,.047,m*2-8.94,ln);
   mb.box(0,.04,-.18,14.3,.05,.18,mulc(ln,.85));mb.box(6.9,.04,-9,7.2,.05,9,mulc(ln,.85));
   mb.box(0,-.1,-9.2,14.3,.2,-8.9,kb);mb.box(0,-.1,8.9,14.3,.2,9.2,kb);
   for(const [x,z] of[[3.2,-6],[3.2,6],[10.4,-6],[10.4,6]]){mb.box(x-1.2,0,z-.8,x+1.2,.36,z+.8,kb);mb.box(x-1.1,.36,z-.7,x+1.1,.42,z+.7,gr);mb.cyl('y',x,.42,z,.1,1.6,6,H('#5a4430'),H('#5a4430'));mb.cyl('y',x,1.8,z,.75,1.2,8,H('#4a6a30'),H('#6a8a40'))}
   for(const [x,z] of[[7,-3],[7,3]]){mb.cyl('y',x,0,z,.07,4.6,6,H('#4b4f55'),H('#4b4f55'));mb.box(x-.08,4.5,z-.7,x+.08,4.58,z+.7,H('#4b4f55'));mb.box(x-.12,4.4,z-.8,x+.12,4.5,z-.55,H('#e8e2c8'));mb.box(x-.12,4.4,z+.55,x+.12,4.5,z+.8,H('#e8e2c8'))}
   for(const [x,z] of[[1.5,-4.2],[3.6,-3],[1.5,4.2],[3.6,3],[1.2,-7.4],[1.2,7.4],[5.2,-7.4],[5.2,7.4]]){mb.cyl('y',x,0,z,.05,.72,5,H('#333'),H('#333'));mb.box(x-.4,.72,z-.4,x+.4,.78,z+.4,H('#1f8a86'));for(const [dx,dz] of[[-.7,0],[.7,0],[0,-.7],[0,.7]])mb.box(x+dx-.2,.0,z+dz-.2,x+dx+.2,.46,z+dz+.2,H('#2e5fa8'))}
   for(const z of[-1.6,1.6]){mb.box(4.6,.0,z-.35,6.0,.45,z+.35,H('#6b5238'));mb.box(4.6,.45,z-.35,4.7,.85,z+.35,H('#6b5238'))}}
  else if(p.t==='terminal'){const wl=H('#b8764a'),wl2=H('#9d6038'),fr=H('#e9e5da'),gl=H('#2b3b4b'),rf=H('#5d6269'),aw=H('#7a8087');
   const x0=.5,x1=6.5,z0=-3.5,z1=3.5;
   mb.box(x0,0,z0,x1,6.2,z1,wl,{ao:.7});mb.box(x0,3.1,z0-.05,x1,3.3,z1+.05,wl2);
   // front (east) arcade: glass ground floor + white frames, canopy
   for(let k=0;k<7;k++){const z=z0+.4+k*.9;mb.box(x1,.2,z,x1+.05,2.8,z+.7,gl);mb.box(x1,.15,z-.04,x1+.1,2.9,z+.04,fr)}
   mb.box(x1,.15,z1-.04,x1+.1,2.9,z1+.04,fr);mb.box(x1,2.8,z0,x1+.1,2.95,z1,fr);
   mb.box(x1,3.0,z0-.2,x1+1.6,3.18,z1+.2,aw,{ao:.8});for(const z of[z0+.2,0,z1-.2])mb.box(x1+1.45,0,z-.08,x1+1.55,3.0,z+.08,fr);
   for(let k=0;k<6;k++){const z=z0+.5+k*1.05;mb.box(x1,3.7,z,x1+.05,5.3,z+.7,gl);mb.box(x1,3.65,z-.04,x1+.1,5.35,z+.04,fr)}
   for(const [a,b,c] of[[x0,x1,z0],[x0,x1,z1]])for(let k=0;k<5;k++){const x=a+.5+k*1.15;mb.box(x,.9,c-.04,x+.7,2.2,c+.04,gl);mb.box(x,3.8,c-.04,x+.7,5.2,c+.04,gl)}
   mb.box(x0-.1,6.1,z0-.15,x1+.1,6.3,z1+.15,rf);
   mb.hexa([[x0,6.2,z0],[x1,6.2,z0],[x1,6.2,z1],[x0,6.2,z1],[x0+1.2,7.7,-.8],[x1-1.2,7.7,-.8],[x1-1.2,7.7,.8],[x0+1.2,7.7,.8]],rf,{ao:.8});
   mb.box(3,0,-.5,4,2.4,.5,gl);mb.box(x0-.1,2.6,-1.2,x0,3.1,1.2,H('#2f6fa8'))}
  else if(p.t==='church'){const st=H('#e0d9c8'),st2=H('#c9c1ae'),pb=H('#7f8f96'),rd=H('#9a4a34'),dk=H('#2a2f35');
   mb.box(-2.9,0,-4,2.9,3.4,4,st,{ao:.7});mb.box(-3.1,3.3,-4.2,3.1,3.45,4.2,st2);
   for(let k=0;k<3;k++){mb.box(-3,.8,-3+k*2.6,-2.88,2.4,-2.2+k*2.6,dk);mb.box(2.88,.8,-3+k*2.6,3,2.4,-2.2+k*2.6,dk)}
   mb.box(-.7,0,4,.7,2,4.12,H('#4a3626'));
   mb.cyl('y',0,3.4,-.4,2.1,2.0,14,st,st2);mb.cyl('y',0,5.4,-.4,2.2,.25,14,st2,st2);mb.cyl('y',0,5.65,-.4,1.8,.45,14,pb,pb);mb.cyl('y',0,6.1,-.4,1.2,.4,12,pb,pb);mb.cyl('y',0,6.5,-.4,.6,.35,10,pb,pb);mb.box(-.04,6.8,-.44,.04,7.6,-.36,st);mb.box(-.3,7.2,-.44,.3,7.28,-.36,st);
   mb.box(2.2,0,2.4,3.7,5.2,3.9,st,{ao:.7});mb.box(2.0,5.2,2.2,3.9,5.5,4.1,st2);for(let a=0;a<4;a++){const q=mb.push(chain(m4.T(2.95,5.5,3.15),m4.Ry(a*1.5708)));mb.box(-.75,0,.55,.75,.04,.75,rd);mb.m=q}
   mb.box(2.2+.55,5.5,2.4+.55,2.2+.95,6.6,2.4+.95,rd);mb.box(2.45,3.2,2.35,2.95,4.4,2.4,dk)}
  else if(p.t==='pbx'){if(p.hid&&typeof PRISON!=='undefined'&&PRISON&&PRISON.sec){}else mb.box(-p.w/2,p.y0||0,-p.d/2,p.w/2,p.y1,p.d/2,H(p.c),{ao:.6})}
  else if(p.t==='tent'){const cl=[H('#6a6a58'),H('#7a5a3a'),H('#4a5a62')][p.c%3],dk=mulc(cl,.7),f=p.fall;
   if(f){mb.box(-1.4,0,-1.1,1.2,.35,1.0,cl,{ao:.8});mb.box(-.9,.3,-.5,.8,.55,.5,dk);mb.box(-1.5,0,.7,-.9,1.0,.8,H('#4a3a2a'));mb.box(1.1,0,-.9,1.2,.8,-.8,H('#4a3a2a'))}
   else{for(let k=0;k<8;k++){const y0=k*.2,w=1.3-k*.16;mb.box(-1.2,y0,-w,1.2,y0+.2,w,k%2?cl:dk,{ao:.7})}mb.box(-1.25,0,-.15,-1.2,1.1,.15,H('#201a14'))}}
  else if(p.t==='cfire'){const st=H('#6e6a62'),wd=H('#4a3422');for(let a=0;a<8;a++){const q=mb.push(chain(m4.Ry(a*.785),m4.T(.55,0,0)));mb.box(-.14,0,-.12,.14,.2,.12,st);mb.m=q}
   for(let a=0;a<4;a++){const q=mb.push(chain(m4.Ry(a*.785),m4.Rz(.5)));mb.box(-.5,.1,-.07,.5,.2,.07,wd);mb.m=q}mb.box(-.2,.1,-.2,.2,.45,.2,H('#e8801c'));mb.box(-.1,.4,-.1,.1,.7,.1,H('#f4c030'))}
  else if(p.t==='barr'){const wd=H('#5a4630'),wd2=H('#7a6444'),L=p.len/2;for(let x=-L;x<L;x+=1.1){const h=.9+((x*7.3)%1+1)%1*.7;mb.box(x,0,-.1,x+.18,h,.1,x*3%2?wd:wd2);if(((x*5)%3+3)%3>1.2)mb.box(x-.1,h*.35,-.14,x+.5,h*.35+.1,.14,wd)}
   mb.box(-L,.5,-.06,L,.6,.06,H('#888888'))}
  else if(p.t==='cstump'){const w=H('#6a4a2c'),w2=H('#b79468');mb.box(-.3,0,-.3,.3,.4,.3,w,{ao:.7});mb.box(-.27,.38,-.27,.27,.42,.27,w2);mb.box(-.03,.42,-.03,.03,.78,.03,H('#5a4630'));mb.box(-.02,.64,0,.02,.76,.22,H('#8a8984'))}
   else if(p.t==='ctrunk'){const w=H('#5a4630'),w2=H('#7a6444'),w3=H('#c6a46c');mb.box(-1.3,0,-.26,1.3,.46,.26,w,{ao:.7});mb.box(-1.2,.44,-.2,1.2,.5,.2,w2);mb.box(-1.32,.04,-.2,-1.3,.42,.2,w3);mb.box(1.3,.04,-.2,1.32,.42,.2,w3);mb.box(-.5,.46,-.3,-.45,.5,.3,H('#3a2a1a'))}
   else if(p.t==='cbench'){const w=H('#7a5a3a'),w2=H('#5a4630');mb.box(-.75,.58,-.32,.75,.65,.32,w);for(const sx of[-.65,.6])for(const sz of[-.26,.2])mb.box(sx,0,sz,sx+.08,.58,sz+.08,w2);mb.box(-.5,.65,-.2,.1,.68,.2,H('#a86a6a'));mb.box(.3,.65,-.1,.4,.72,0,H('#d8c8a8'));mb.box(.45,.65,.05,.52,.7,.12,H('#c4302a'))}
   else if(p.t==='cbucket'){mb.box(-.2,0,-.2,.2,.36,.2,H('#6c6b66'),{ao:.7});mb.box(-.17,.34,-.17,.17,.38,.17,H('#4a7ab0'));mb.box(-.22,.34,-.02,.22,.52,.02,H('#3a3a3a'))}
   else if(p.t==='cpot'){const d=H('#2e2e30');for(const [sx,sz] of[[-.28,-.28],[.24,-.28],[-.02,.26]])mb.box(sx,0,sz,sx+.06,.42,sz+.06,H('#5a4630'));mb.box(-.34,.42,-.34,.34,.78,.34,d,{ao:.7});mb.box(-.4,.74,-.4,.4,.82,.4,d);mb.box(-.28,.8,-.28,.28,.84,.28,H('#a8553a'));mb.box(-.05,.84,-.05,.05,.9,.05,H('#e8d8a8'))}
   else if(typeof CAMPMESH!=='undefined'&&CAMPMESH[p.t])CAMPMESH[p.t](mb,p);
  else if(p.t==='club'){const wl=H('#dfe3e5'),bl=H('#2f6fa8'),dk=H('#233a52'),gr=H('#8b9094');
   mb.box(-5.5,0,-3,5.5,4.2,3,wl,{ao:.7});mb.box(-5.7,4.1,-3.2,5.7,4.4,3.2,gr);mb.box(-5.55,2.0,-3.05,5.55,2.5,3.05,bl);
   for(let k=0;k<6;k++){mb.box(-4.8+k*1.8,.7,3,-3.8+k*1.8,1.7,3.06,dk);mb.box(-4.8+k*1.8,2.9,3,-3.8+k*1.8,3.8,3.06,dk)}
   mb.box(-1,0,3,1,2,3.1,dk);mb.box(-5.6,1.9,3.0,5.6,2.0,3.9,bl);
   for(let k=0;k<7;k++){const a=-5.2+k*1.75;mb.cyl('y',a,4.4,-2.6,.5,.15,10,H('#cfd6da'),H('#cfd6da'))}
   mb.box(-1.2,4.4,-.3,1.2,5.4,1.2,wl)}
  else if(p.t==='pool'){const dk=H('#c9c4b6'),wt=H('#58b9d6'),ln=H('#2f86a8');
   mb.box(-5,0,-3.3,5,.12,3.3,dk,{ao:.8});mb.quad([-4.4,.14,-2.7],[-4.4,.14,2.7],[4.4,.14,2.7],[4.4,.14,-2.7],wt,wt,mulc(wt,1.08),mulc(wt,1.08),[0,-1,0]);
   for(let k=-1;k<=1;k++)mb.box(-4.4,.15,k*1.2-.03,4.4,.17,k*1.2+.03,ln);
   for(const sx of[-1,1])mb.box(sx*4.6-.05,.1,-2.7,sx*4.6+.05,.5,-2.5,H('#aab0b5'))}
  else if(p.t==='sdock'){const w=H('#7b6a4e'),w2=H('#5a4b36'),bc=[H('#e8e6e0'),H('#c4513f'),H('#3d7ab0'),H('#e6d9a8')];
   for(let k=0;k<36;k++)mb.box(-.8,.25,k*.5,.8,.34,k*.5+.46,k%2?w:w2,{ao:.8});
   for(const o of[4,8,12])for(let k=0;k<22;k++){mb.box(-5.4+k*.5,.25,o-.55,-5.4+k*.5+.46,.33,o+.55,k%2?w:w2)}
   for(const [o,xs] of[[4,-4.4],[4,4.4],[8,-4.4],[8,4.4],[12,-4.4],[12,4.4]]){const c=bc[(o+(xs>0?1:0)*3+(xs<0?1:0))%4],q=mb.push(chain(m4.T(xs*.9,.05,o+.9),m4.Ry(xs>0?.1:-.1)));mb.box(-.5,0,-1.2,.5,.32,1.2,c);mb.box(-.4,.32,-.9,.4,.36,.9,H('#caa97a'));mb.box(-.3,.36,-.1,.3,.8,.5,H('#dfe9ee'));mb.m=q}}
  else if(p.t==='swall'){const L=p.len/2,sc=H('#8d8678'),sc2=H('#a39b8b');mb.box(-.2,0,-L,.2,.8,L,sc,{ao:.8});mb.box(-.25,.8,-L,.25,.9,L,sc2);for(let q=-L+.5;q<L;q+=1.1)mb.box(-.21,.25,q,.21,.27,q+.05,mulc(sc,.7))}
  else if(p.t==='flag'){const g=H('#d7d3c8'),r=H('#c3272b');mb.box(-.12,0,-.12,.12,.5,.12,H('#8b877d'));mb.box(-.05,.5,-.05,.05,5.4,.05,g);mb.box(.05,4.0,-.02,1.9,5.3,.02,r);mb.box(.45,4.45,-.03,.95,4.85,.03,H('#f2eee8'));mb.box(.7,4.4,-.04,1.0,4.9,.04,r)}
  else if(p.t==='ruin'){const s=H('#8d877b'),s2=H('#76716a');mb.box(-2,0,-.3,2,1.1,.3,s,{ao:.7});mb.box(-2,0,-.3,-1.4,1.7,1.6,s2);mb.box(1.5,0,.3,2,.7,2.2,s);mb.box(-.5,0,1.1,.9,.35,1.5,s2);mb.box(.2,0,-1.2,.9,.5,-.6,s)}
  else if(p.t==='pier'){const w=H('#6b5238'),w2=H('#52402b'),rp=H('#8a7a55');
   for(let k=0;k<26;k++){const c=mulc(k%2?w:w2,.9+((k*37)%7)*.03);mb.box(-.85,.3,-k*.5,.85,.4,-k*.5-.46,c,{ao:.8})}
   for(let k=0;k<8;k++)for(const sx of[-.8,.8]){mb.box(sx-.08,-.5,-k*1.7-.06,sx+.08,.95,-k*1.7+.1,w2);if(k<7)mb.box(sx-.03,.78,-k*1.7,sx+.03,.84,-k*1.7-1.7,rp)}}
  else if(p.t==='pallet'){const c=H('#7a6244');for(let k=-2;k<=2;k++)mb.box(k*.15-.06,.08,-.4,k*.15+.06,.12,.4,c);for(const z of[-.32,0,.32])mb.box(-.38,0,z-.05,.38,.08,z+.05,mulc(c,.8))}
  mb.m=prev}
 // grass tufts & bushes
 for(let k=0;k<1400*(N*N/4096);k++){const x=1+R()*(N-2),z=1+R()*(N-2);const t=T[id(Math.floor(x),Math.floor(z))];if(hmAt(x,z)>0)continue;
  if(t===1&&R()<.85)continue;if(t===2&&R()<.5)continue;
  const pal=['#3f5a24','#56702e','#6c8038','#7e8a42','#8f8a4a'],base=H(pal[Math.min(4,Math.floor(R()*R()*5.4))]),H0=.3+R()*.4,nb=12+Math.floor(R()*7),tw=R()<.12;
  for(let q=0;q<nb;q++){const a=R()*6.28,sp=R()*.2,ox=x+Math.cos(a)*sp,oz=z+Math.sin(a)*sp,h=H0*(.55+R()*.6),w=.04+R()*.025,bd=(R()-.5)*.14,ba=R()*3.14,
    c=mixc(mixc(base,H('#9aa04c'),R()*.35),H('#2f4a1c'),R()<.25?.5:0),cd=mulc(c,.45),dx=Math.cos(ba)*w,dz=Math.sin(ba)*w,mx=ox+Math.cos(a)*bd,mz=oz+Math.sin(a)*bd,tx=ox+Math.cos(a)*bd*2.6,tz=oz+Math.sin(a)*bd*2.6,mh=h*.55,mb_=mbAt(x,z);
   mb_.quad([ox-dx,0,oz-dz],[ox+dx,0,oz+dz],[mx+dx*.6,mh,mz+dz*.6],[mx-dx*.6,mh,mz-dz*.6],cd,cd,mulc(c,.85),mulc(c,.85));
   mb_.quad([mx-dx*.6,mh,mz-dz*.6],[mx+dx*.6,mh,mz+dz*.6],[tx,h,tz],[tx,h,tz],mulc(c,.85),mulc(c,.85),mulc(c,1.15),mulc(c,1.15))}
  if(H0>.55&&R()<.5){const mb_=mbAt(x,z);for(let q=0;q<3;q++){const ox=x+(R()-.5)*.2,oz=z+(R()-.5)*.2,sh=H0*(1.05+R()*.3),sc=H('#a8985a');mb_.box(ox-.008,0,oz-.008,ox+.008,sh,oz+.008,H('#7a8a44'));mb_.box(ox-.014,sh,oz-.014,ox+.014,sh+.09,oz+.014,sc)}}
  if(R()<.1){const mb_=mbAt(x,z),fc=mixc(H('#2f5a2a'),H('#4a7a34'),R());for(let q=0;q<6;q++){const a=q/6*6.28+R()*.4,L=.22+R()*.1;mb_.quad([x,.04,z],[x+Math.cos(a+.25)*L*.5,.1,z+Math.sin(a+.25)*L*.5],[x+Math.cos(a)*L,.05,z+Math.sin(a)*L],[x+Math.cos(a-.25)*L*.5,.1,z+Math.sin(a-.25)*L*.5],mulc(fc,.7),fc,mulc(fc,1.15),fc)}}
  if(tw){const fc=[H('#e8d84a'),H('#e8e4d8'),H('#c46a8a')][Math.floor(R()*3)],mb_=mbAt(x,z),fh=H0*1.1;mb_.box(x-.012,0,z-.012,x+.012,fh,z+.012,H('#4a6a2a'));mb_.box(x-.04,fh,z-.04,x+.04,fh+.05,z+.04,fc)}}
 for(let k=0;k<160*(N*N/4096);k++){const x=1+R()*(N-2),z=1+R()*(N-2);if(hmAt(x,z)>0||T[id(Math.floor(x),Math.floor(z))]===1)continue;if(x>PLOT.x0&&x<PLOT.x1&&z>PLOT.z0&&z<PLOT.z1)continue;
  const g=mixc(H('#34401e'),H('#4a5226'),R()),mb=mbAt(x,z);for(let q=0;q<3;q++){const s=.22+R()*.2,p=mb.push(chain(m4.T(x+(R()-.5)*.5,0,z+(R()-.5)*.5),m4.Ry(R()*3)));mb.box(-s,0,-s,s,s*1.2,s,g,{ao:.6,top:mulc(g,1.2)});mb.m=p}}
 // map border: dense wall of dark trees/bushes
 const bc=H('#26301a');const gtd=(side,c)=>GATES.some(g=>g.side===side&&Math.abs(g.c-c)<GATEW/2+.5);for(let k=0;k<N;k+=.7)for(const [x,z,sd] of[[k,.5,'n'],[.5,k,'w'],[k,N-.5,'s'],[N-.5,k,'e']]){if(gtd(sd,k)||isSea(x,z))continue;const mb=mbAt(x,z),s=.5+R()*.35,p=mb.push(chain(m4.T(x,0,z),m4.Ry(R()*3)));mb.box(-s,0,-s,s,1.6+R()*1.2,s,mulc(bc,.8+R()*.4),{ao:.6});mb.m=p}
}
