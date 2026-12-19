// Mahalle Z -> Godot dışa aktarıcı. Web oyununun kendi kodu Node içinde çalışır, üretilen meshler GLB olarak yazılır.
(function(){
const fs=__fs,OUT=__out;fs.mkdirSync(OUT,{recursive:true});
const isM=o=>o&&typeof o==='object'&&'b' in o&&'n' in o;

// ---------- GLB yazıcı ----------
function glb(file,entries,atlasPng){
 // entries: [{name, mesh, T:[x,y,z]?, R:yaw?, S:s?}]
 const bin=[];let off=0;const views=[],accs=[],meshes=[],nodes=[];
 const push=(arr,type,count,mm)=>{const buf=Buffer.from(arr.buffer,arr.byteOffset,arr.byteLength);bin.push(buf);const pad=(4-buf.length%4)%4;if(pad)bin.push(Buffer.alloc(pad));
  views.push({buffer:0,byteOffset:off,byteLength:buf.length,target:34962});off+=buf.length+pad;
  const a={bufferView:views.length-1,componentType:5126,count,type};if(mm){a.min=mm[0];a.max=mm[1]}accs.push(a);return accs.length-1};
 const pushI=(arr)=>{const buf=Buffer.from(arr.buffer,arr.byteOffset,arr.byteLength);bin.push(buf);const pad=(4-buf.length%4)%4;if(pad)bin.push(Buffer.alloc(pad));
  views.push({buffer:0,byteOffset:off,byteLength:buf.length,target:34963});off+=buf.length+pad;accs.push({bufferView:views.length-1,componentType:5125,count:arr.length,type:'SCALAR'});return accs.length-1};
 const pushC=(arr,n)=>{const buf=Buffer.from(arr.buffer,arr.byteOffset,arr.byteLength);bin.push(buf);const pad=(4-buf.length%4)%4;if(pad)bin.push(Buffer.alloc(pad));
  views.push({buffer:0,byteOffset:off,byteLength:buf.length,byteStride:4,target:34962});off+=buf.length+pad;accs.push({bufferView:views.length-1,componentType:5121,normalized:true,count:n,type:'VEC3'});return accs.length-1};
 const prim=(data,stride,mat)=>{const n0=data.length/stride;if(!n0)return null;
  const raw=Buffer.from(data.buffer,data.byteOffset,data.byteLength),map=new Map(),idx=new Uint32Array(n0);const uniq=[];
  for(let i=0;i<n0;i++){const k=raw.toString('latin1',i*stride*4,(i+1)*stride*4);let u=map.get(k);if(u===undefined){u=uniq.length;map.set(k,u);uniq.push(i)}idx[i]=u}
  const n=uniq.length,P=new Float32Array(n*3),N=new Float32Array(n*3),C=new Uint8Array(n*4),UV=stride===11?new Float32Array(n*2):null;
  const mn=[1e9,1e9,1e9],mx=[-1e9,-1e9,-1e9];
  for(let q=0;q<n;q++){const o=uniq[q]*stride;for(let k=0;k<3;k++){const v=data[o+k];P[q*3+k]=v;if(v<mn[k])mn[k]=v;if(v>mx[k])mx[k]=v}
   let nx=data[o+3],ny=data[o+4],nz=data[o+5];const l=Math.hypot(nx,ny,nz);if(l>1e-6){nx/=l;ny/=l;nz/=l}else{nx=0;ny=1;nz=0}N[q*3]=nx;N[q*3+1]=ny;N[q*3+2]=nz;
   for(let k=0;k<3;k++)C[q*4+k]=Math.round(Math.max(0,Math.min(1,data[o+6+k]))*255);C[q*4+3]=255;
   if(UV){UV[q*2]=data[o+9];UV[q*2+1]=data[o+10]}}
  const at={POSITION:push(P,'VEC3',n,[mn,mx]),NORMAL:push(N,'VEC3',n),COLOR_0:pushC(C,n)};if(UV)at.TEXCOORD_0=push(UV,'VEC2',n);
  return{attributes:at,indices:pushI(idx),material:mat,mode:4}};
 for(const e of entries){const m=e.mesh,pr=[];
  if(m.b&&m.b.data&&m.n){const p=prim(m.b.data,9,0);if(p)pr.push(p)}
  if(m.bt&&m.bt.data&&m.nt){const p=prim(m.bt.data,11,1);if(p)pr.push(p)}
  if(!pr.length)continue;meshes.push({name:e.name,primitives:pr});
  const nd={name:e.name,mesh:meshes.length-1};if(e.T)nd.translation=e.T;if(e.R)nd.rotation=[0,Math.sin(e.R/2),0,Math.cos(e.R/2)];if(e.S)nd.scale=[e.S,e.S,e.S];nodes.push(nd)}
 const png=atlasPng;const imgOff=off;bin.push(png);const pad=(4-png.length%4)%4;if(pad)bin.push(Buffer.alloc(pad));views.push({buffer:0,byteOffset:imgOff,byteLength:png.length});off+=png.length+pad;
 const json={asset:{version:'2.0',generator:'MahalleZ-export'},scene:0,scenes:[{nodes:nodes.map((_,i)=>i)}],nodes,meshes,accessors:accs,bufferViews:views,buffers:[{byteLength:off}],
  images:[{bufferView:views.length-1,mimeType:'image/png',name:'atlas'}],samplers:[{magFilter:9728,minFilter:9728,wrapS:33071,wrapT:33071}],textures:[{source:0,sampler:0}],
  materials:[{name:'mz_flat',pbrMetallicRoughness:{baseColorFactor:[1,1,1,1],metallicFactor:0,roughnessFactor:1},doubleSided:true},
             {name:'mz_tex',pbrMetallicRoughness:{baseColorTexture:{index:0},metallicFactor:0,roughnessFactor:1},doubleSided:true}]};
 let js=Buffer.from(JSON.stringify(json));const jp=(4-js.length%4)%4;js=Buffer.concat([js,Buffer.alloc(jp,0x20)]);
 const bb=Buffer.concat(bin);const hdr=Buffer.alloc(12);hdr.writeUInt32LE(0x46546C67,0);hdr.writeUInt32LE(2,4);hdr.writeUInt32LE(12+8+js.length+8+bb.length,8);
 const c0=Buffer.alloc(8);c0.writeUInt32LE(js.length,0);c0.writeUInt32LE(0x4E4F534A,4);const c1=Buffer.alloc(8);c1.writeUInt32LE(bb.length,0);c1.writeUInt32LE(0x004E4942,4);
 fs.writeFileSync(OUT+'/'+file,Buffer.concat([hdr,c0,js,c1,bb]));console.log('yazıldı',file,meshes.length,'mesh',(off/1024|0)+'KB')}

const atlas=Buffer.from(TEXURL.split(',')[1],'base64');fs.writeFileSync(OUT+'/atlas.png',atlas);

// ---------- dünya (Sessiz Vadi) ----------
const W=[];CHK.forEach((c,i)=>W.push({name:'chunk_'+String(i).padStart(2,'0'),mesh:c.m}));
if(isM(WORLD))W.push({name:'world_base',mesh:WORLD});
if(SEAM)W.push({name:'sea',mesh:SEAM});
{const h=Math.ceil(W.length/2);glb('sessiz_vadi_1.glb',W.slice(0,h),atlas);glb('sessiz_vadi_2.glb',W.slice(h),atlas)}

// ---------- objeler ----------
const PR=[];const walk=(o,p)=>{if(isM(o)){PR.push({name:p,mesh:o});return}if(Array.isArray(o))o.forEach((x,i)=>x&&walk(x,p+'_'+i));else if(o&&typeof o==='object')for(const k in o)walk(o[k],p?p+'_'+k:k)};
for(const k in MESH){if(k==='skyline')continue;walk(MESH[k],k)}
glb('objeler.glb',PR,atlas);

// ---------- karakter parçaları ----------
const SKINS=['#e8c4a0','#d9a47a','#a8714a','#6e4630'],HAIRS=['#2b211c','#6b4a2b','#c9a35c','#8a8a8a','#7a2e1f'];
const CH=[];const jobs=[-1,0,1,2,3,4,5],jn=j=>j<0?'siv':JOBS[j].id;
for(const g of['m','f'])for(const j of jobs){const look={g,job:j,skin:H('#d9a47a'),hair:H('#2b211c'),si:1,hi:0};const P=getParts(look,false);
 for(const part of['leg','torso','arm','head'])CH.push({name:`${g}_${jn(j)}_${part}`,mesh:P[part]})}
for(const j of jobs){const look={g:'m',job:j,skin:H('#7c8a6a'),hair:H('#2b211c'),si:1,hi:0};const P=getParts(look,true);for(const part of['leg','torso','arm','head'])CH.push({name:`z_${jn(j)}_${part}`,mesh:P[part]})}
glb('karakter.glb',CH,atlas);

// ---------- bölge verisi ----------
const r3=v=>Math.round(v*1000)/1000;
const pk=pickups.map(p=>{const h=Math.abs(Math.sin(p.x*12.9+p.z*78.2)*43758.5)%1,h2=Math.abs(Math.sin(p.x*3.7+p.z*9.1)*12345.6)%1;
 const s=p.kind==='dal'?.38+h*.5:p.kind.indexOf('mantar')>=0?1.3+h*.8:1,v=Math.floor(h2*6)%6;
 const mesh=p.kind==='dal'?'pickDal_'+v:p.kind==='mantar'?'pickMantar_0':p.kind==='zmantar'?'pickMantar_1':p.kind==='bosKonserve'?'pickKutu':'pickTas';
 return[p.kind,mesh,r3(p.x),r3(p.z),r3(p.yaw||0),r3(s)]});
const nd=nodes.map(n=>{const mesh=n.type==='tree'?'tree_'+n.v:n.type==='dead'?'deadTree':n.type==='rock'?'rock_'+(n.v&1):'scrap';return[n.type,mesh,r3(n.x),r3(n.z),r3(n.yaw),r3(n.s),n.hp|0]});
const data={seed:WSEED0??null,key:CUR_KEY,N,R2,pc:PC,start:{x:PC.x,z:PC.z+2.6},crate:START_CRATE,sun:SUN,nodes:nd,pickups:pk,
 signs:SIGNS.map(s=>[s.arrow?'signA':'signB',r3(s.x),r3(s.z),r3(s.s||1)]),pond:PONDC,fires:FIRE_BARRELS.map(f=>[r3(f.x),r3(f.z)]),
 boats:BOATS.map(b=>({x:r3(b.x),z:r3(b.z),dock:!!b.dock,start:!!b.start,sea:!!b.sea}))};
fs.writeFileSync(OUT+'/sessiz_vadi.json',JSON.stringify(data));
fs.writeFileSync(OUT+'/sessiz_vadi_engel.bin',Buffer.from(SG.buffer,SG.byteOffset,SG.byteLength));
// deniz maskesi (yüzme için ileride)
const SEA=new Uint8Array(R2*R2);for(let j=0;j<R2;j++)for(let i=0;i<R2;i++)SEA[j*R2+i]=isSea((i+.5)/2,(j+.5)/2)?1:0;
fs.writeFileSync(OUT+'/sessiz_vadi_deniz.bin',Buffer.from(SEA.buffer));
console.log('veri: nodes',nd.length,'pickups',pk.length,'N',N,'R2',R2,'SG tip',SG.constructor.name);
})();
