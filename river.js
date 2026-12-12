// ===== Nehir ve vadi yamaçları (Sessiz Vadi) =====
// MAPOV[k].rv = [{w:genişlik, p:[[x,z],...], b:[x,z]?}]  el çizimi nehir (ilk noktadan son noktaya akar). b: köprü yeri (yoksa yolun nehri kestiği yer)
// MAPOV[k].vl = 1  doğu ve batı vadi yamaçları (kaya duvar basamakları)
// Suya giren oyuncuyu akıntı alıp götürür (game.js rvPlayer), zombiler de öyle (rvZ). Köprü kırık başlar, odun+dal ile onarılır.
let RIVS=[],RSAM=[],RVG=null,RVF=null,RVB=null,RIX=[],RBR=null,RVM=null;
const rivFixed=()=>typeof window.RV_FIXED==='function'&&!!window.RV_FIXED();
// kontrol noktalarından ~1 m aralıklı örnek (Catmull-Rom); her örnekte teğet, yay uzunluğu ve yarı genişlik
function rivSample(P,w){
 const out=[],n=P.length,g=i=>P[Math.max(0,Math.min(n-1,i))];let s=0;
 for(let i=0;i<n-1;i++){const p0=g(i-1),p1=g(i),p2=g(i+1),p3=g(i+2),L=Math.hypot(p2[0]-p1[0],p2[1]-p1[1]),m=Math.max(1,Math.ceil(L));
  for(let k=0;k<m;k++){const t=k/m,t2=t*t,t3=t2*t,f=(a,b,c,d)=>.5*(2*b+(-a+c)*t+(2*a-5*b+4*c-d)*t2+(-a+3*b-3*c+d)*t3);out.push({x:f(p0[0],p1[0],p2[0],p3[0]),z:f(p0[1],p1[1],p2[1],p3[1])})}}
 out.push({x:P[n-1][0],z:P[n-1][1]});
 for(let i=0;i<out.length;i++){const a=out[Math.max(0,i-2)],b=out[Math.min(out.length-1,i+2)],dx=b.x-a.x,dz=b.z-a.z,l=Math.hypot(dx,dz)||1;out[i].tx=dx/l;out[i].tz=dz/l;if(i)s+=Math.hypot(out[i].x-out[i-1].x,out[i].z-out[i-1].z);out[i].s=s;
  out[i].hw=w/2*(1+.1*Math.sin(s*.09+1)+.07*Math.sin(s*.23))}
 return out}
// köprü yeri: elle verilmişse oraya en yakın örnek, yoksa toprak yolun nehri kestiği yer
function rivBridgeIdx(sam,S,b){let best=-1,bd=1e9;
 for(let q=0;q<sam.length;q++){const a=sam[q];if(a.x<8||a.x>S-8||a.z<8||a.z>S-8)continue;
  const d=b?Math.hypot(a.x-b[0],a.z-b[1]):(typeof PATH!=='undefined'&&PATH.length&&typeof pathD==='function'?pathD(a.x,a.z):Math.abs(a.z-S*.55));
  if(d<bd){bd=d;best=q}}
 return best<0?sam.length>>1:best}
function rivCell(x,z){const i=Math.floor(x*2),j=Math.floor(z*2);return i<0||j<0||i>=R2||j>=R2?-1:j*R2+i}
// 0 kara, 1 su, 2 çamurlu kıyı, 3 kumlu kıyı
function rivWet(x,z){if(!RVG)return 0;const k=rivCell(x,z);return k<0?0:RVG[k]}
// suyun içinde ve köprü güvertesinde değil mi (ölümcül)
function rivIn(x,z){if(!RVG)return false;const k=rivCell(x,z);return k>=0&&RVG[k]===1&&!RVB[k]}
function rivNear(x,z,m){if(!RVG)return false;const r=Math.ceil((m||0)*2)+1,i0=Math.floor(x*2),j0=Math.floor(z*2);for(let j=j0-r;j<=j0+r;j+=2)for(let i=i0-r;i<=i0+r;i+=2){if(i<0||j<0||i>=R2||j>=R2)continue;if(RVG[j*R2+i])return true}return false}
function rivFlowAt(x,z){const k=rivCell(x,z);if(k<0||RVF[k]<0)return[0,1];const a=RSAM[RVF[k]];return[a.tx,a.tz]}
function rivBuild(sp){
 RIVS=[];RSAM=[];RVG=null;RVF=null;RVB=null;RIX=[];RBR=null;RVM=null;
 const o=typeof MAPOV!=='undefined'&&MAPOV&&MAPOV[sp.k],L=o&&o.rv;if(!L||!L.length)return;
 RVG=new Uint8Array(R2*R2);RVB=new Uint8Array(R2*R2);RVF=new Int32Array(R2*R2).fill(-1);const RD=new Float32Array(R2*R2).fill(1e9);
 for(const rv of L){if(!rv.p||rv.p.length<2)continue;const sam=rivSample(rv.p,rv.w||7),base=RSAM.length;for(const a of sam)RSAM.push(a);
  for(let q=0;q<sam.length;q++){const a=sam[q],R=a.hw+2.6;
   for(let j=Math.floor((a.z-R)*2);j<=Math.ceil((a.z+R)*2);j++)for(let i=Math.floor((a.x-R)*2);i<=Math.ceil((a.x+R)*2);i++){
    if(i<0||j<0||i>=R2||j>=R2)continue;const k=j*R2+i,d=Math.hypot((i+.5)/2-a.x,(j+.5)/2-a.z);
    if(d<RD[k]){RD[k]=d;RVF[k]=base+q}
    if(d<=a.hw)RVG[k]=1;else if(d<=a.hw+1.1){if(!RVG[k])RVG[k]=2}else if(d<=a.hw+2.6){if(!RVG[k])RVG[k]=3}}}
  RIVS.push({w:rv.w||7,sam,base,b:rv.b})}
 // zemin: su altı toprak, kıyı kum; ağaç/eşya üretimi nehre ve kıyıya girmesin
 for(let j=0;j<N;j++)for(let i=0;i<N;i++){const v=RVG[(2*j+1)*R2+(2*i+1)],k=id(i,j);if(T[k]===4||T[k]===1||T[k]===2)continue;if(v===1||v===2)T[k]=3;else if(v===3&&T[k]===0)T[k]=5}
 for(let k=0;k<RVG.length;k++)if(RVG[k]&&.1>HM[k])HM[k]=.1;
 // köprü
 const R0=RIVS[0];
 if(R0){const q=rivBridgeIdx(R0.sam,sp.S,R0.b),a=R0.sam[q];RBR={x:a.x,z:a.z,yaw:Math.atan2(-a.tz,a.tx),hw:a.hw,Lh:a.hw+3.4,bw:1.35,gap:2.3};brgApply()}
 // el yapımı ağaç/toplanabilir listesi varsa (editör kaydı) nehre ve köprüye düşenleri ayıkla
 const B=RBR,bc=B?Math.cos(B.yaw):0,bs=B?Math.sin(B.yaw):0,okp=q=>{const v=rivWet(q[1],q[2]);if(v===1||v===2)return false;if(B){const px=q[1]-B.x,pz=q[2]-B.z;if(Math.abs(px*bc-pz*bs)<B.bw+1.2&&Math.abs(px*bs+pz*bc)<B.Lh+1.2)return false}return true};
 if(o.n)o.n=o.n.filter(okp);if(o.k)o.k=o.k.filter(okp)}
// köprü: güvenli güverte, korkuluk, kırık boşluğun önündeki bant. Onarım sonrası yeniden çağrılır.
function brgApply(){
 const B=RBR;if(!B||!RVB)return;const st=rivStage(),fx=st>=5,gE=B.gap*(1-st/5),c=Math.cos(B.yaw),s=Math.sin(B.yaw),r=B.Lh+2;
 for(let j=Math.floor((B.z-r)*2);j<Math.ceil((B.z+r)*2);j++)for(let i=Math.floor((B.x-r)*2);i<Math.ceil((B.x+r)*2);i++){
  if(i<0||j<0||i>=R2||j>=R2)continue;const k=j*R2+i,px=(i+.5)/2-B.x,pz=(j+.5)/2-B.z,ax=Math.abs(px*c-pz*s),az=Math.abs(px*s+pz*c);
  if(ax<=B.bw+1.2&&az<=B.Lh+1.2&&.1>HM[k])HM[k]=.1;
  if(ax<=B.bw+.45&&az<=B.hw+2.2){SG[k]=0;HS[k]=0}
  RVB[k]=ax<=B.bw&&az<=B.Lh&&(fx||az>=gE)?1:0;
  if(ax>B.bw+.05&&ax<=B.bw+.3&&az<=B.hw+1.6&&(fx||az>gE+.2)){SG[k]=1;HS[k]=1}
  if(!fx&&az>=gE&&az<=gE+.35&&ax<=B.bw+.3){SG[k]=1;HS[k]=.9}}
 const sx=Math.sin(B.yaw),cz=Math.cos(B.yaw),mk=u=>({x:B.x+sx*u,z:B.z+cz*u,r:4.4,off:()=>rivFixed(),lab:()=>typeof window.RV_LAB==='function'?window.RV_LAB():'KÖPRÜYÜ ONAR',fn:()=>{if(typeof window.RV_REPAIR==='function')window.RV_REPAIR()}});
 RIX=[mk(gE+1.3),mk(-(gE+1.3))]}
function rivStage(){try{return typeof window.RV_STAGE==='function'?window.RV_STAGE():(rivFixed()?5:0)}catch(e){return 0}}
// ---- çizim ----
function rivMakeMeshes(){
 if(typeof gl==='undefined'||!RIVS.length)return;
 const mk=f=>{const mb=new MB();mb.auto=1;f(mb);return mb.up(gl)},S=N,ref=[0,-1,0];
 const wc=H('#3e6f7a'),ec=H('#5f949a'),mud=H('#4a3b28'),mud2=H('#5a4a30'),R=mulberry32(4401);
 const pt=(a,off,y)=>[a.x-a.tz*off,y,a.z+a.tx*off];
 RVM={fs:[]};
 RVM.w=mk(mb=>{
  for(const rv of RIVS){const sm=rv.sam;
   for(let q=0;q<sm.length-1;q++){const a=sm[q],b=sm[q+1];if((a.x<-3||a.x>S+3||a.z<-3||a.z>S+3)&&(b.x<-3||b.x>S+3||b.z<-3||b.z>S+3))continue;
    mb.quad(pt(a,0,.035),pt(b,0,.035),pt(b,b.hw,.035),pt(a,a.hw,.035),wc,wc,ec,ec,ref);
    mb.quad(pt(a,0,.035),pt(b,0,.035),pt(b,-b.hw,.035),pt(a,-a.hw,.035),wc,wc,ec,ec,ref);
    mb.quad(pt(a,a.hw,.012),pt(b,b.hw,.012),pt(b,b.hw+.6,.012),pt(a,a.hw+.6,.012),mud,mud,mud2,mud2,ref);
    mb.quad(pt(a,-a.hw,.012),pt(b,-b.hw,.012),pt(b,-b.hw-.6,.012),pt(a,-a.hw-.6,.012),mud,mud,mud2,mud2,ref)}
   // kıyıda taş ve sazlık
   for(let q=3;q<sm.length-3;q+=3){const a=sm[q];if(a.x<1||a.x>S-1||a.z<1||a.z>S-1)continue;const side=R()<.5?1:-1,off=side*(a.hw+.5+R()*1.1),p=pt(a,off,0);
    if(R()<.55){const w=.14+R()*.3,h=.1+R()*.25,c=[H('#8a8a84'),H('#6f6e68'),H('#9a968a')][R()*3|0];mb.hexa([[p[0]-w,0,p[2]-w*.8],[p[0]+w,0,p[2]-w*.7],[p[0]+w*.9,0,p[2]+w],[p[0]-w*.8,0,p[2]+w*.9],[p[0]-w*.6,h,p[2]-w*.4],[p[0]+w*.5,h*1.1,p[2]-w*.4],[p[0]+w*.5,h,p[2]+w*.5],[p[0]-w*.5,h*.9,p[2]+w*.4]],c,{ao:.7,top:mulc(c,1.2)})}
    else for(let k=0;k<4;k++){const x=p[0]+(R()-.5)*.6,z=p[2]+(R()-.5)*.6,h=.6+R()*.5;mb.box(x-.025,0,z-.025,x+.025,h,z+.025,H('#5a6a30'));mb.box(x-.05,h-.1,z-.05,x+.05,h+.12,z+.05,H('#5a3a22'))}}}});
 RVM.foam=mk(mb=>{mb.box(-.035,0,-.8,.035,.012,.8,H('#eaf6f8'))});
 for(let r=0;r<RIVS.length;r++){const L=RIVS[r].sam[RIVS[r].sam.length-1].s;for(let i=0;i<Math.floor(L/1.9);i++)RVM.fs.push({r,L,off:(R()-.5)*1.7,ph:R()*L,spd:2.4+R()*1.3})}
 const B=RBR;
 if(B){const bw=B.bw,Lh=B.Lh,gap=B.gap,wd=[H('#8a6a42'),H('#7a5c38'),H('#6e5232')],post=H('#5a4128'),beam=H('#6b4f30'),dark=H('#3b2c1c');
  const make=st=>{const fixed=st>=5,gap=B.gap*(1-st/5);return mk(mb=>{
   for(let z=-Lh+.25,i=0;z<Lh-.1;z+=.46,i++){if(!fixed&&Math.abs(z)<gap-.05)continue;mb.box(-bw,.2,z-.19,bw,.29,z+.19,wd[i%3],{ao:.7})}
   for(const sx of[-1,1]){const x=sx*(bw-.22);
    if(fixed)mb.box(x-.11,.08,-Lh,x+.11,.22,Lh,beam,{ao:.7});else for(const sz of[-1,1])mb.box(x-.11,.08,sz>0?gap+.5:-Lh,x+.11,.22,sz>0?Lh:-(gap+.5),beam,{ao:.7});
    for(let z=-(B.hw+1.5);z<=B.hw+1.5;z+=1.65){if(!fixed&&Math.abs(z)<gap+.3)continue;mb.box(sx*(bw+.12)-.06,0,z-.06,sx*(bw+.12)+.06,1.05,z+.06,post,{ao:.7})}
    const zz=fixed?[[-(B.hw+1.5),B.hw+1.5]]:[[-(B.hw+1.5),-(gap+.3)],[gap+.3,B.hw+1.5]];for(const [z0,z1] of zz){mb.box(sx*(bw+.12)-.04,.92,z0,sx*(bw+.12)+.04,1.02,z1,beam);mb.box(sx*(bw+.12)-.03,.55,z0,sx*(bw+.12)+.03,.62,z1,beam)}}
   for(const z of[-(B.hw+.6),B.hw+.6])for(const sx of[-1,1])mb.box(sx*(bw-.25)-.1,-.7,z-.1,sx*(bw-.25)+.1,.2,z+.1,dark,{ao:.6});
   if(!fixed){for(const sz of[-1,1]){const zz=sz*gap;mb.box(-bw-.1,.78,zz-.03,bw+.1,.9,zz+.03,H('#c0392b'));mb.box(-bw*.5-.05,.78,zz-.035,-bw*.5+.2,.9,zz+.035,H('#f2eee8'));mb.box(bw*.4,.78,zz-.035,bw*.4+.25,.9,zz+.035,H('#f2eee8'))}
    for(const [x,z,l] of[[-.8,-gap+.3,.6],[.6,gap-.4,.5],[-.2,gap-.2,.4]])mb.box(x-.1,.04,z-l/2,x+.1,.1,z+l/2,wd[1])}})};
  RVM.s=[0,1,2,3,4,5].map(make)}}
function rivDraw(t){
 if(!RIVS.length)return;if(!RVM)rivMakeMeshes();if(!RVM)return;
 E.draw(RVM.w,null,[.88+Math.sin(t*1.3)*.06,.95,1],0);
 for(const f of RVM.fs){const sm=RIVS[f.r].sam,u=(f.ph+t*f.spd)%f.L,q=Math.min(sm.length-1,Math.floor(u/f.L*(sm.length-1))),a=sm[q];if(Math.abs(a.x-cam.x)>24||Math.abs(a.z-cam.z)>26)continue;
  const w=1-Math.abs(f.off)*.9/ (a.hw||1),off=f.off*a.hw*.9;E.draw(RVM.foam,chain(m4.T(a.x-a.tz*off,.04,a.z+a.tx*off),m4.Ry(Math.atan2(a.tx,a.tz))),[.85,.95,1],.3,.55)}
 const B=RBR;if(B&&Math.abs(B.x-cam.x)<30&&Math.abs(B.z-cam.z)<32)E.draw(RVM.s[Math.min(5,rivStage())],chain(m4.T(B.x,0,B.z),m4.Ry(B.yaw)),null,0)}
// ---- vadi yamaçları: doğu ve batı kenarda kaya basamakları (içinden geçilemez); geçit olan yerler açık kalır ----
function valleyBuild(sp){
 const o=typeof MAPOV!=='undefined'&&MAPOV&&MAPOV[sp.k];if(!o||!o.vl)return;
 const S=sp.S,R=mulberry32(sp.seed+9090),gz=(sp.gates||[]).filter(g=>g.side==='e').map(g=>g.z),camps=typeof campList==='function'?campList(sp.k):null;
 const ok=(x,z,r)=>hmAt(x,z)===0&&!rivNear(x,z,r+1)&&sD(x,z,S)>3&&!(sp.camp&&Math.hypot(x-sp.camp.x,z-sp.camp.z)<14)&&!(camps&&camps.some(c=>Math.hypot(x-c[1],z-c[2])<18))&&!(typeof inCampOV==='function'&&inCampOV(sp.k,x,z,r+2))&&!(x>PLOT.x0-6&&x<PLOT.x1+6&&z>PLOT.z0-6&&z<PLOT.z1+6);
 const bands=[[0,4.5,6.5,9.5,1],[4.5,8.5,3.8,6,1],[8.5,12,1.5,3,.6]],put=(x,z,w,d,h)=>{if(!ok(x,z,Math.max(w,d)))return;markRect(x-w,z-d,x+w,z+d,h,1);props.push({t:'cliff',x,z,w,d,h,yaw:0})};
 for(let z=-1;z<S+1;z+=2.2+R()*1){if(gz.some(g=>Math.abs(g-z)<7.5))continue;
  for(const [e0,e1,h0,h1,pr] of bands){if(R()>pr)continue;put(S-e0-(e1-e0)*R(),z+(R()-.5)*1.5,1.3+R()*1.3,1.3+R()*1.3,h0+R()*(h1-h0))}}
 const wz0=Math.max(sp.ch+8,sp.bay?sp.bay.z+16:0);
 for(let z=wz0;z<S+1;z+=2.2+R()*1){
  for(const [e0,e1,h0,h1,pr] of bands){if(R()>pr)continue;put(e0+(e1-e0)*R(),z+(R()-.5)*1.5,1.3+R()*1.3,1.3+R()*1.3,h0+R()*(h1-h0))}}}
function cliffProp(mb,p){
 const r=mulberry32(((p.x*73856)^(p.z*19349))|0),cs=[H('#6d675c'),H('#7d7466'),H('#5e594f'),H('#867a68')],g=H('#5d7a3a');
 const n=p.h>6?4:p.h>3.5?3:2;let y=0,tw=p.w,td=p.d;
 for(let i=0;i<n;i++){const hh=p.h/n*(.85+r()*.3),c=cs[r()*cs.length|0],ox=(r()-.5)*.5,oz=(r()-.5)*.5,k=.82;
  mb.hexa([[-tw+ox,y,-td+oz],[tw+ox,y,-td+oz],[tw+ox,y,td+oz],[-tw+ox,y,td+oz],[-tw*k+ox,y+hh,-td*k+oz],[tw*k+ox,y+hh,-td*k+oz],[tw*k+ox,y+hh,td*k+oz],[-tw*k+ox,y+hh,td*k+oz]],c,{ao:.7,top:i===n-1?g:mulc(c,1.15)});
  y+=hh*.96;tw*=.78;td*=.78}}

// akıntı sesi için: oyuncunun nehre uzaklığına göre 0..1 (yakınsa 1); ~4 kez/sn hesaplanır
let _rsT=0,_rsV=0;
window.RV_SND=function(){if(typeof RIVS==='undefined'||!RIVS.length)return 0;const t=performance.now();if(t-_rsT<250)return _rsV;_rsT=t;let m=99;const px=player.x,pz=player.z;for(const rv of RIVS)for(let i=0;i<rv.sam.length;i+=3){const a=rv.sam[i],d=Math.hypot(a.x-px,a.z-pz)-a.hw;if(d<m)m=d}_rsV=Math.max(0,Math.min(1,1-m/22));return _rsV};
