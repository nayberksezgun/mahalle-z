const o={};for(let k=0;k<16;k++){try{const s=baseSpec(k);o[k]=[s.name,s.biome,!!s.island,!!s.start]}catch(e){}}
console.log('BIOME',JSON.stringify(o),'PK',prisonKey());
