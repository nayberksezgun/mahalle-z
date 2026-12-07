// ===== Mini WebGL engine =====
const H=h=>{const n=parseInt(h.slice(1),16);return[(n>>16&255)/255,(n>>8&255)/255,(n&255)/255]};
const mixc=(a,b,t)=>[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t];
const mulc=(a,f)=>[a[0]*f,a[1]*f,a[2]*f];
const clamp=(v,a,b)=>v<a?a:v>b?b:v,lerp=(a,b,t)=>a+(b-a)*t;
function mulberry32(a){return function(){a|=0;a=a+0x6D2B79F5|0;let t=Math.imul(a^a>>>15,1|a);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296}}
const m4={
 I(){const m=new Float32Array(16);m[0]=m[5]=m[10]=m[15]=1;return m},
 mul(a,b){const o=new Float32Array(16);for(let c=0;c<4;c++)for(let r=0;r<4;r++){let s=0;for(let k=0;k<4;k++)s+=a[k*4+r]*b[c*4+k];o[c*4+r]=s}return o},
 T(x,y,z){const m=m4.I();m[12]=x;m[13]=y;m[14]=z;return m},
 S(x,y,z){const m=m4.I();m[0]=x;m[5]=y;m[10]=z;return m},
 Ry(a){const m=m4.I(),c=Math.cos(a),s=Math.sin(a);m[0]=c;m[2]=-s;m[8]=s;m[10]=c;return m},
 Rx(a){const m=m4.I(),c=Math.cos(a),s=Math.sin(a);m[5]=c;m[6]=s;m[9]=-s;m[10]=c;return m},
 Rz(a){const m=m4.I(),c=Math.cos(a),s=Math.sin(a);m[0]=c;m[1]=s;m[4]=-s;m[5]=c;return m},
 persp(f,asp,n,fa){const t=1/Math.tan(f/2),m=new Float32Array(16);m[0]=t/asp;m[5]=t;m[10]=(fa+n)/(n-fa);m[11]=-1;m[14]=2*fa*n/(n-fa);return m},
 look(e,c,u){let zx=e[0]-c[0],zy=e[1]-c[1],zz=e[2]-c[2],l=Math.hypot(zx,zy,zz);zx/=l;zy/=l;zz/=l;
  let xx=u[1]*zz-u[2]*zy,xy=u[2]*zx-u[0]*zz,xz=u[0]*zy-u[1]*zx;l=Math.hypot(xx,xy,xz);xx/=l;xy/=l;xz/=l;
  const yx=zy*xz-zz*xy,yy=zz*xx-zx*xz,yz=zx*xy-zy*xx,m=new Float32Array(16);
  m[0]=xx;m[4]=xy;m[8]=xz;m[1]=yx;m[5]=yy;m[9]=yz;m[2]=zx;m[6]=zy;m[10]=zz;
  m[12]=-(xx*e[0]+xy*e[1]+xz*e[2]);m[13]=-(yx*e[0]+yy*e[1]+yz*e[2]);m[14]=-(zx*e[0]+zy*e[1]+zz*e[2]);m[15]=1;return m}
};
const chain=(...ms)=>ms.reduce((a,b)=>m4.mul(a,b));
class MB{
 constructor(){this.d=[];this.t=[];this.m=null}
 v(p,n,c,tu,tv){let x=p[0],y=p[1],z=p[2],nx=n[0],ny=n[1],nz=n[2];const m=this.m;
  if(m){const X=m[0]*x+m[4]*y+m[8]*z+m[12],Y=m[1]*x+m[5]*y+m[9]*z+m[13],Z=m[2]*x+m[6]*y+m[10]*z+m[14];x=X;y=Y;z=Z;
   const NX=m[0]*nx+m[4]*ny+m[8]*nz,NY=m[1]*nx+m[5]*ny+m[9]*nz,NZ=m[2]*nx+m[6]*ny+m[10]*nz;nx=NX;ny=NY;nz=NZ}
  if(tu===undefined)this.d.push(x,y,z,nx,ny,nz,c[0],c[1],c[2]);else this.t.push(x,y,z,nx,ny,nz,c[0],c[1],c[2],tu,tv)}
 // dokulu kare: a=sol alt, b=sag alt, c=sag ust, d=sol ust; r=TX[ad] karosu; (u0,v0..u1,v1) ile karonun bir kismi da alinabilir
 tq(a,b,c,d,ca,cb,cc,cd,ref,r,fv){
  const ux=b[0]-a[0],uy=b[1]-a[1],uz=b[2]-a[2],vx=c[0]-a[0],vy=c[1]-a[1],vz=c[2]-a[2];
  let nx=uy*vz-uz*vy,ny=uz*vx-ux*vz,nz=ux*vy-uy*vx;const l=Math.hypot(nx,ny,nz)||1;nx/=l;ny/=l;nz/=l;
  if(ref){const cx=(a[0]+c[0])/2-ref[0],cy=(a[1]+c[1])/2-ref[1],cz=(a[2]+c[2])/2-ref[2];if(cx*nx+cy*ny+cz*nz<0){nx=-nx;ny=-ny;nz=-nz}}
  const n=[nx,ny,nz],W=window.TEXW,Hh=window.TEXH,u0=(r[0]+.5)/W,u1=(r[0]+r[2]-.5)/W,t0=(r[1]+.5)/Hh,t1=(r[1]+(fv==null?r[3]:r[3]*fv)-.5)/Hh;
  this.v(a,n,ca,u0,t1);this.v(b,n,cb,u1,t1);this.v(c,n,cc,u1,t0);this.v(a,n,ca,u0,t1);this.v(c,n,cc,u1,t0);this.v(d,n,cd,u0,t0)}
 quad(a,b,c,d,ca,cb,cc,cd,ref){
  const ux=b[0]-a[0],uy=b[1]-a[1],uz=b[2]-a[2],vx=c[0]-a[0],vy=c[1]-a[1],vz=c[2]-a[2];
  let nx=uy*vz-uz*vy,ny=uz*vx-ux*vz,nz=ux*vy-uy*vx;
  if(!nx&&!ny&&!nz){const wx=d[0]-a[0],wy=d[1]-a[1],wz=d[2]-a[2];nx=vy*wz-vz*wy;ny=vz*wx-vx*wz;nz=vx*wy-vy*wx}
  const l=Math.hypot(nx,ny,nz)||1;nx/=l;ny/=l;nz/=l;
  if(ref){const cx=(a[0]+c[0])/2-ref[0],cy=(a[1]+c[1])/2-ref[1],cz=(a[2]+c[2])/2-ref[2];if(cx*nx+cy*ny+cz*nz<0){nx=-nx;ny=-ny;nz=-nz}}
  const n=[nx,ny,nz];cb=cb||ca;cc=cc||ca;cd=cd||cc;
  this.v(a,n,ca);this.v(b,n,cb);this.v(c,n,cc);this.v(a,n,ca);this.v(c,n,cc);this.v(d,n,cd)}
 hexa(P,col,o={}){
  if(this.auto&&window.TX&&!o.notex){let big=0;const th=this.auto===2?.14:.28;for(let i=0;i<8&&!big;i++)for(let j=i+1;j<8;j++)if(Math.hypot(P[i][0]-P[j][0],P[i][1]-P[j][1],P[i][2]-P[j][2])>th){big=1;break}
   if(big){const r=this.autoRect(col);return this.thexa(P,col,o,{top:r,s:[r,r,r,r]})}}
  const ref=[0,0,0];for(const p of P){ref[0]+=p[0]/8;ref[1]+=p[1]/8;ref[2]+=p[2]/8}
  const cb=o.ao?mulc(col,o.ao):col,top=o.top||col;
  this.quad(P[4],P[5],P[6],P[7],top,top,top,top,ref);
  const F=[[0,1,5,4],[1,2,6,5],[2,3,7,6],[3,0,4,7]];
  F.forEach((f,k)=>{if(o.skip&&o.skip[k])return;const c=o.sides?o.sides[k]:col,b=o.ao?mulc(c,o.ao):c;this.quad(P[f[0]],P[f[1]],P[f[2]],P[f[3]],b,b,c,c,ref)});
  if(o.bottom)this.quad(P[3],P[2],P[1],P[0],cb,cb,cb,cb,ref)}
 // buyuk yuzleri ~1 m'lik karolara boler (doku yogunlugu bina ile ayni kalir); a=sol alt, b=sag alt, c=sag ust, d=sol ust
 tqs(a,b,c,d,ca,cb,cc,cd,ref,r){
  const L=(p,q)=>Math.hypot(p[0]-q[0],p[1]-q[1],p[2]-q[2]),nu=Math.min(8,Math.max(1,Math.round(L(a,b)/1))),nv=Math.min(8,Math.max(1,Math.round(L(a,d)/1)));
  if(nu===1&&nv===1)return this.tq(a,b,c,d,ca,cb,cc||ca,cd||cc||ca,ref,r);cb=cb||ca;cc=cc||ca;cd=cd||cc;
  const P=(s,t)=>[0,1,2].map(k=>a[k]*(1-s)*(1-t)+b[k]*s*(1-t)+c[k]*s*t+d[k]*(1-s)*t),C=(s,t)=>[0,1,2].map(k=>ca[k]*(1-s)*(1-t)+cb[k]*s*(1-t)+cc[k]*s*t+cd[k]*(1-s)*t);
  for(let i=0;i<nu;i++)for(let j=0;j<nv;j++){const s0=i/nu,s1=(i+1)/nu,t0=j/nv,t1=(j+1)/nv;
   this.tq(P(s0,t0),P(s1,t0),P(s1,t1),P(s0,t1),C(s0,t0),C(s1,t0),C(s1,t1),C(s0,t1),ref,r)}}
 // malzeme sec: kahverengi -> ahsap, gri -> tas, digerleri -> boyali metal
 autoRect(c){if(this.auto===2){const mx=Math.max(c[0],c[1],c[2]),mn=Math.min(c[0],c[1],c[2]),s=mx>0?(mx-mn)/mx:0;
  return window.TX[((c[0]>=c[1]&&c[1]>=c[2]&&s>.18&&s<.7&&mx>.5)||(c[1]>c[0]&&c[1]>=c[2]&&s<.42&&mx>.33))?'m_skin':'m_cloth']}
  const mx=Math.max(c[0],c[1],c[2]),mn=Math.min(c[0],c[1],c[2]),s=mx>0?(mx-mn)/mx:0;let n='m_metal';
  if(s<.2)n='m_stone';else if(c[0]>=c[1]&&c[1]>=c[2]&&mx<.62&&c[1]/Math.max(.001,c[0])>.45&&c[1]/Math.max(.001,c[0])<.85&&s>.25)n='m_wood';return window.TX[n]}
 // dokulu hexa: tr={top:rect,s:[4 yan rect],bottom:rect}; rect yoksa o yuz duz renkli cizilir, tr/TX yoksa hexa ile ayni
 thexa(P,col,o,tr){o=o||{};if(!tr||!window.TX)return this.hexa(P,col,o);
  const ref=[0,0,0];for(const p of P){ref[0]+=p[0]/8;ref[1]+=p[1]/8;ref[2]+=p[2]/8}
  const cb=o.ao?mulc(col,o.ao):col,top=o.top||col,Q=(a,b,c,d,ca,cb2,cc,cd,r)=>r?this.tqs(a,b,c,d,ca,cb2,cc,cd,ref,r):this.quad(a,b,c,d,ca,cb2,cc,cd,ref);
  Q(P[4],P[5],P[6],P[7],top,top,top,top,tr.top);
  [[0,1,5,4],[1,2,6,5],[2,3,7,6],[3,0,4,7]].forEach((f,k)=>{if(o.skip&&o.skip[k])return;const c=o.sides?o.sides[k]:col,b=o.ao?mulc(c,o.ao):c;Q(P[f[0]],P[f[1]],P[f[2]],P[f[3]],b,b,c,c,tr.s&&tr.s[k])});
  if(o.bottom)this.quad(P[3],P[2],P[1],P[0],cb,cb,cb,cb,ref)}
 tbox(x0,y0,z0,x1,y1,z1,col,o,tr){this.thexa([[x0,y0,z0],[x1,y0,z0],[x1,y0,z1],[x0,y0,z1],[x0,y1,z0],[x1,y1,z0],[x1,y1,z1],[x0,y1,z1]],col,o,tr)}
 box(x0,y0,z0,x1,y1,z1,col,o){this.hexa([[x0,y0,z0],[x1,y0,z0],[x1,y0,z1],[x0,y0,z1],[x0,y1,z0],[x1,y1,z0],[x1,y1,z1],[x0,y1,z1]],col,o)}
 cbox(cx,y,cz,w,h,d,col,o){this.box(cx-w/2,y,cz-d/2,cx+w/2,y+h,cz+d/2,col,o)}
 cyl(axis,cx,cy,cz,r,len,sides,col,capc){
  const pts=a=>{const c=Math.cos(a)*r,s=Math.sin(a)*r;return axis==='x'?[[cx-len/2,cy+c,cz+s],[cx+len/2,cy+c,cz+s]]:axis==='z'?[[cx+c,cy+s,cz-len/2],[cx+c,cy+s,cz+len/2]]:[[cx+c,cy,cz+s],[cx+c,cy+len,cz+s]]};
  const ref=axis==='y'?[cx,cy+len/2,cz]:[cx,cy,cz];
  const c0=axis==='x'?[cx-len/2,cy,cz]:axis==='z'?[cx,cy,cz-len/2]:[cx,cy,cz],c1=axis==='x'?[cx+len/2,cy,cz]:axis==='z'?[cx,cy,cz+len/2]:[cx,cy+len,cz];
  const cr=this.auto&&window.TX&&!(r<.06&&len<.14)?this.autoRect(col):null;
  for(let k=0;k<sides;k++){const a=pts(k/sides*6.2832),b=pts((k+1)/sides*6.2832);if(cr)this.tq(a[0],b[0],b[1],a[1],col,col,col,col,ref,cr);else this.quad(a[0],b[0],b[1],a[1],col,col,col,col,ref);
   const cc=capc||mulc(col,1.1);this.quad(c1,a[1],b[1],b[1],cc,cc,cc,cc,[ref[0]-(c1[0]-ref[0]),ref[1]-(c1[1]-ref[1]),ref[2]-(c1[2]-ref[2])]);
   this.quad(c0,b[0],a[0],a[0],cc,cc,cc,cc,[ref[0]-(c0[0]-ref[0]),ref[1]-(c0[1]-ref[1]),ref[2]-(c0[2]-ref[2])])}}
 push(m){const prev=this.m;this.m=prev?m4.mul(prev,m):m;return prev}
 up(gl){const a=new Float32Array(this.d);const b=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,b);gl.bufferData(gl.ARRAY_BUFFER,a,gl.STATIC_DRAW);const o={b,n:a.length/9};
  if(this.t.length){const t=new Float32Array(this.t),bt=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,bt);gl.bufferData(gl.ARRAY_BUFFER,t,gl.STATIC_DRAW);o.bt=bt;o.nt=t.length/11}return o}
}
const VS=`attribute vec3 aP;attribute vec3 aN;attribute vec3 aC;attribute vec2 aT;uniform mat4 uVP;uniform mat4 uM;varying vec3 vC;varying vec3 vN;varying vec3 vW;varying vec2 vT;
void main(){vec4 w=uM*vec4(aP,1.0);vW=w.xyz;vN=(uM*vec4(aN,0.0)).xyz;vC=aC;vT=aT;gl_Position=uVP*w;}`;
const FS=`precision mediump float;varying vec3 vC;varying vec3 vN;varying vec3 vW;varying vec2 vT;uniform sampler2D uTx;uniform float uUseT;
uniform vec3 uL;uniform vec3 uSun;uniform vec3 uAmb;uniform vec3 uFogC;uniform vec3 uCam;uniform vec3 uPly;uniform vec3 uTint;
uniform vec3 uPLp[4];uniform vec3 uPLc[4];uniform float uPLr[4];
uniform float uFogN;uniform float uFogF;uniform float uAlpha;uniform float uFlash;uniform float uEmit;uniform float uOcc;
void main(){
 if(uOcc>0.5){vec2 dd=(vW.xz-uPly.xz)*vec2(1.0,0.7);if(vW.z>uPly.z+0.5&&vW.y>1.1&&length(dd)<3.4){if(mod(floor(gl_FragCoord.x)+floor(gl_FragCoord.y),2.0)<1.0)discard;}}
 vec3 n=normalize(vN);
 vec3 lit=uAmb*(0.72+0.28*n.y)+uSun*max(dot(n,-uL),0.0);
 for(int i=0;i<4;i++){vec3 lp=uPLp[i]-vW;float d=length(lp);float a=max(0.0,1.0-d/uPLr[i]);a*=a;lit+=uPLc[i]*a*(0.4+0.6*max(dot(n,lp/max(d,0.001)),0.0));}
 vec3 base=vC*uTint;if(uUseT>0.5){vec4 tx=texture2D(uTx,vT);float lm=clamp(dot(vC,vec3(0.333))*1.5,0.35,1.0);base=mix(tx.rgb*lm*uTint,vC*uTint*tx.rgb*1.12,tx.a);}vec3 col=mix(base*lit,base,uEmit);col=mix(col,vec3(1.0,0.96,0.9),uFlash);
 float f=clamp((distance(vW,uCam)-uFogN)/(uFogF-uFogN),0.0,1.0);col=mix(col,uFogC,f);
 gl_FragColor=vec4(col,uAlpha);}`;
function makeGL(cv){
 const gl=cv.getContext('webgl',{antialias:true,alpha:false});
 const sh=(t,s)=>{const o=gl.createShader(t);gl.shaderSource(o,s);gl.compileShader(o);if(!gl.getShaderParameter(o,gl.COMPILE_STATUS))throw gl.getShaderInfoLog(o);return o};
 const p=gl.createProgram();gl.attachShader(p,sh(gl.VERTEX_SHADER,VS));gl.attachShader(p,sh(gl.FRAGMENT_SHADER,FS));gl.linkProgram(p);gl.useProgram(p);
 const U={};for(const n of['uVP','uM','uL','uSun','uAmb','uFogC','uCam','uPly','uTint','uPLp','uPLc','uPLr','uFogN','uFogF','uAlpha','uFlash','uEmit','uOcc','uTx','uUseT'])U[n]=gl.getUniformLocation(p,n);
 const A={P:gl.getAttribLocation(p,'aP'),N:gl.getAttribLocation(p,'aN'),C:gl.getAttribLocation(p,'aC'),T:gl.getAttribLocation(p,'aT')};
 gl.enableVertexAttribArray(A.P);gl.enableVertexAttribArray(A.N);gl.enableVertexAttribArray(A.C);
 gl.enable(gl.DEPTH_TEST);
 // bina dokusu atlasi (tex.js, data URI). Yuklenene kadar dokulu parcalar cizilmez.
 let TEXOK=false;{const tx=gl.createTexture();gl.activeTexture(gl.TEXTURE0);gl.bindTexture(gl.TEXTURE_2D,tx);gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,1,1,0,gl.RGBA,gl.UNSIGNED_BYTE,new Uint8Array([255,255,255,255]));
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.NEAREST);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.NEAREST);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE);
  gl.uniform1i(U.uTx,0);gl.uniform1f(U.uUseT,0);
  if(window.TEXURL){const im=new Image();im.onload=()=>{gl.activeTexture(gl.TEXTURE0);gl.bindTexture(gl.TEXTURE_2D,tx);gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL,false);gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,im);TEXOK=true};im.src=window.TEXURL}}
 const ONE=[1,1,1];
 function draw(mesh,M,tint,emit,alpha,flash,occ){
  gl.bindBuffer(gl.ARRAY_BUFFER,mesh.b);
  gl.vertexAttribPointer(A.P,3,gl.FLOAT,false,36,0);gl.vertexAttribPointer(A.N,3,gl.FLOAT,false,36,12);gl.vertexAttribPointer(A.C,3,gl.FLOAT,false,36,24);
  gl.uniformMatrix4fv(U.uM,false,M||IDM);gl.uniform3fv(U.uTint,tint||ONE);gl.uniform1f(U.uEmit,emit||0);gl.uniform1f(U.uAlpha,alpha==null?1:alpha);gl.uniform1f(U.uFlash,flash||0);gl.uniform1f(U.uOcc,occ||0);
  if(mesh.n)gl.drawArrays(gl.TRIANGLES,0,mesh.n);
  if(mesh.bt){gl.bindBuffer(gl.ARRAY_BUFFER,mesh.bt);gl.vertexAttribPointer(A.P,3,gl.FLOAT,false,44,0);gl.vertexAttribPointer(A.N,3,gl.FLOAT,false,44,12);gl.vertexAttribPointer(A.C,3,gl.FLOAT,false,44,24);gl.vertexAttribPointer(A.T,2,gl.FLOAT,false,44,36);
   gl.enableVertexAttribArray(A.T);gl.uniform1f(U.uUseT,1);gl.drawArrays(gl.TRIANGLES,0,mesh.nt);gl.uniform1f(U.uUseT,0);gl.disableVertexAttribArray(A.T)}}
 const IDM=m4.I();
 return{gl,U,draw};
}
