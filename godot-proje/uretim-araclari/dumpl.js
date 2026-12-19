const L=lootables.map(l=>({kind:l.kind,x:+l.x.toFixed(2),z:+l.z.toFixed(2),r:l.r,name:l.name||null,cont:l.cont0||l.cont||null,once:!!l.once,start:!!l.start,keep:!!l.keep}));
__fs.writeFileSync('/tmp/lootables.json',JSON.stringify(L));
const c={};L.forEach(l=>c[l.kind]=(c[l.kind]||0)+1);
console.log('LDUMP',L.length,JSON.stringify(c),'CUR',CUR_KEY,'start crate',JSON.stringify(START_CRATE));
