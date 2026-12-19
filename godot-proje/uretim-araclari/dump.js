const isM=o=>o&&typeof o==='object'&&'b' in o&&('n' in o);
const keys=[];const walk=(o,p)=>{if(isM(o)){keys.push(p+' n='+o.n+' nt='+(o.nt||0));return}if(Array.isArray(o))o.forEach((x,i)=>walk(x,p+'['+i+']'));else if(o&&typeof o==='object'&&p.split('.').length<3)for(const k in o)walk(o[k],p+'.'+k)};
walk(MESH,'MESH');console.log(keys.join('\n'));
console.log('CHK0',Object.keys(CHK[0]),CHK[0].x0,CHK[0].z0,'CK',CK);
console.log('node0',JSON.stringify(nodes[0]),'types',[...new Set(nodes.map(n=>n.type))]);
console.log('R2',R2,'SG',SG.length,'SUN',JSON.stringify(SUN));
console.log('pickups',pickups.length,JSON.stringify(pickups[0]),'SIGNS',SIGNS.length,'PONDC',JSON.stringify(PONDC),'EXPONDS',EXPONDS.length,'SUNK',SUNK.length,'BOATS',BOATS.length,'FIRE',FIRE_BARRELS.length,'SEAM',!!SEAM, 'START_CRATE',JSON.stringify(START_CRATE),'buildings',buildings.length);
console.log('globals with b:',Object.keys(globalThis).filter(k=>isM(globalThis[k])));
