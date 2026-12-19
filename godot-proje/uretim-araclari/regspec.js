const out=[];for(let k=0;k<16;k++){const s=baseSpec(k);out.push([k,s.name,s.biome,s.S,s.island?1:0,s.start?1:0,rOff(k)?1:0].join(' '))}console.log('REG\n'+out.join('\n'));
