const ISLN=ISLM.length;
const ISLSDF=(()=>{const n=ISLN,INF=1e9,land=new Uint8Array(n*n);for(let j=0;j<n;j++)for(let i=0;i<n;i++)land[j*n+i]=ISLM[j][i]!=='0'?1:0;
 const dist=t=>{const d=new Float32Array(n*n).fill(INF);for(let k=0;k<n*n;k++)if(land[k]!==t)d[k]=0;
  for(let j=0;j<n;j++)for(let i=0;i<n;i++){const k=j*n+i;if(i>0)d[k]=Math.min(d[k],d[k-1]+1);if(j>0){d[k]=Math.min(d[k],d[k-n]+1);if(i>0)d[k]=Math.min(d[k],d[k-n-1]+1.414);if(i<n-1)d[k]=Math.min(d[k],d[k-n+1]+1.414)}}
  for(let j=n-1;j>=0;j--)for(let i=n-1;i>=0;i--){const k=j*n+i;if(i<n-1)d[k]=Math.min(d[k],d[k+1]+1);if(j<n-1){d[k]=Math.min(d[k],d[k+n]+1);if(i<n-1)d[k]=Math.min(d[k],d[k+n+1]+1.414);if(i>0)d[k]=Math.min(d[k],d[k+n-1]+1.414)}}return d};
 const dl=dist(1),ds=dist(0);let f=new Float32Array(n*n);for(let k=0;k<n*n;k++)f[k]=land[k]?Math.max(.3,dl[k]-.5):-Math.max(.3,ds[k]-.5);
 for(let it=0;it<2;it++){const g=new Float32Array(n*n);for(let j=0;j<n;j++)for(let i=0;i<n;i++){let s=0,c=0;for(let b=-1;b<=1;b++)for(let a=-1;a<=1;a++){const x=i+a,y=j+b;if(x<0||y<0||x>=n||y>=n)continue;s+=f[y*n+x];c++}g[j*n+i]=s/c}f=g}
 return f})();
function islD(x,z,S){const n=ISLN,u=x-.5,v=z-.5,cu=Math.max(0,Math.min(n-1.001,u)),cv=Math.max(0,Math.min(n-1.001,v)),i=Math.floor(cu),j=Math.floor(cv),fu=cu-i,fv=cv-j,g=(a,b)=>ISLSDF[b*n+a];
 let d=(g(i,j)*(1-fu)+g(i+1,j)*fu)*(1-fv)+(g(i,j+1)*(1-fu)+g(i+1,j+1)*fu)*fv;const ox=u-cu,oz=v-cv;if(ox||oz)d-=Math.hypot(ox,oz);
 return d+(fbm(x*.12,z*.12)-.5)*1.4}
function isleForest(x,z,S){const i=Math.floor(x),j=Math.floor(z);if(i<0||j<0||i>=ISLN||j>=ISLN)return false;return ISLM[j][i]==='2'}