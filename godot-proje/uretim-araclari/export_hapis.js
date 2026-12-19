// hapishane ic katlari -> Godot (her kat ayri mini bolge)
{
const fs=__fs,OUT=__out;fs.mkdirSync(OUT,{recursive:true});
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
}
