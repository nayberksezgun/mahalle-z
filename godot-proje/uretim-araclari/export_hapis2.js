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

globalThis.IN=null;
if(typeof piG==='undefined'){globalThis.piG=()=>({tutS:{},inv:{}})}
const KEYS={k:'hapis_k',b:'hapis_b',m:'hapis_m',z:'hapis_z'};
for(const key in KEYS){
 const I=piBuild(key),PFX=KEYS[key];
 const atlas=Buffer.from(TEXURL.split(',')[1],'base64');
 const ent=[{name:'oda',mesh:I.mesh}];if(I.win)ent.push({name:'pencere',mesh:I.win});if(I.gate)ent.push({name:'kafes',mesh:I.gate});
 glb(PFX+'_1.glb',ent,atlas);
 const N=Math.max(I.W,I.D),R2=N*2,eng=new Uint8Array(R2*R2).fill(1);
 for(let j=0;j<I.D*2;j++)for(let i=0;i<I.W*2;i++){let c=0;for(let b=0;b<4;b++)for(let a=0;a<4;a++){const ii=i*4+a,jj=j*4+b;if(I.sg[jj*I.GW+ii])c++}eng[j*R2+i]=c>=5?1:0}
 const zs=I.zs.map(q=>({x:+q.x.toFixed(2),z:+q.z.toFixed(2),hp:q.hp,max:q.max,dmg:q.dmg||0,spd:+(q.spd||1).toFixed(2),nm:q.nm||null,boss:q.boss||0,key:q.keyGuard||0,drop:q.drop?Object.assign({},q.drop):null,sl:q.sl?1:0,xp:q.xp||0,ck:q.look&&q.look.ck||'pris'}));
 const loot=I.loot.map(l=>({x:+l.x.toFixed(2),z:+l.z.toFixed(2),r:l.r,name:l.name,cont:l.cont,full:l.full!==false,trap:l.trap?1:0}));
 const data={key:key,N,W:I.W,D:I.D,R2,exit:{x:I.exit.x,z:I.exit.z},zs,loot,rects:I.r,dark:I.dk?1:0};
 fs.writeFileSync(OUT+'/'+PFX+'.json',JSON.stringify(data));
 fs.writeFileSync(OUT+'/'+PFX+'_engel.bin',Buffer.from(eng.buffer));
 console.log(PFX,I.W,I.D,'zs',zs.length,'loot',loot.length,'ix',I.ix.length);
}

})();
