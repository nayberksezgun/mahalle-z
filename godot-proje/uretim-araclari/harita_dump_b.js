// Harita yenile: MAPOV (harita editörü) -> Godot veri dosyaları (npc, kamplar, yagma)
{
const fs=__fs,OUT=__out;const RK=+(process.env.REGION||CUR_KEY),PF=process.env.PFX?process.env.PFX+'_':'';if(RK!==CUR_KEY){genRegion(RK,false)}fs.mkdirSync(OUT,{recursive:true});
const M=(window.MAPOV||{})[CUR_KEY]||{};
const npc=(M.u||[]).map((u,i)=>{const o={id:'u'+i,x:u[0],z:u[1],yaw:u[2],ad:u[3],ln:String(u[4]||'').split('|'),gorunum:u[5]};if(u[6])o.gor=u[6];
 const t=['ln','gor','gorunum'];const r={id:o.id,x:o.x,z:o.z,yaw:o.yaw,ad:o.ad,ln:o.ln};if(o.gor)r.gor=o.gor;r.gorunum=o.gorunum;return r});
fs.writeFileSync(OUT+'/'+PF+'npc.json',JSON.stringify(npc));
const AD={pusu:'Haydut Pususu'};
const kamp=[];
(M.c||[]).forEach((c,i)=>{const L=campLayout(c[0],c[3]);const G=(L&&L.G)||[];const yer=G.filter(g=>g.t==='npc'&&g.who==='raider').map(g=>[+(c[1]+g.x).toFixed(3),+(c[2]+g.z).toFixed(3),g.gun?1:0]);
 if(!yer.length)return;const nq=npc.find(n=>n.gor&&n.gor.t==='clear'&&n.gor.cid===i);
 kamp.push({id:c[0]+i,bayrak:(nq?nq.id:'c'+i)+'_temiz',ad:AD[c[0]]||'Haydut Kampı',lv:3,yer})});
fs.writeFileSync(OUT+'/'+PF+'kamplar.json',JSON.stringify(kamp));
const L=lootables.map(l=>({kind:l.kind,x:+l.x.toFixed(2),z:+l.z.toFixed(2),r:l.r,name:l.name||null,cont:l.cont0||l.cont||null,once:!!l.once,start:!!l.start,keep:!!l.keep}));
const gsrc=fs.readFileSync(process.argv[2]+'/game.js','utf8'),lm=gsrc.match(/^const LOOT=(\{[\s\S]*?\});\s*$/m);const loot=(new Function('return '+lm[1]))();
fs.writeFileSync(OUT+'/'+PF+'yagma.json',JSON.stringify({loot,yerler:L}));
console.log('HARITA npc',npc.length,'kamp',kamp.length,'yagma',L.length);
}
