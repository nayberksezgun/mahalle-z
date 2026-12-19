let n=buildings.length,tot=0,loots=0,types={};
for(let i=0;i<Math.min(n,400);i++){try{const I=makeInterior(i);const m=I.mesh;const nb=(m&&m.b&&m.b.data?m.b.data.length*4:0)+(m&&m.bt&&m.bt.data?m.bt.data.length*4:0);tot+=nb;loots+=I.loot.length;types[I.type]=(types[I.type]||0)+1}catch(e){console.log('err',i,e.message);break}}
console.log('ICDUMP',n,'bytes',tot,'loot',loots,JSON.stringify(types),Object.keys(INTC).length);
const I=INTC[Object.keys(INTC)[0]];console.log(Object.keys(I).join(','));
console.log(JSON.stringify(I.loot.slice(0,2)),I.zs.length,I.W,I.D);
