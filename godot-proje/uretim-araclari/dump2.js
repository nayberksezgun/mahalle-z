console.log('N',N,'R2',R2,'PC',JSON.stringify(PC),'CUR_KEY',typeof CUR_KEY!=='undefined'?CUR_KEY:'?','START_KEY',START_KEY);
let mn=[1e9,1e9,1e9],mx=[-1e9,-1e9,-1e9];for(const c of CHK)for(const a of [c.m.b.data,c.m.bt&&c.m.bt.data]){if(!a)continue;const st=a===c.m.b.data?9:11;for(let i=0;i<a.length;i+=st)for(let k=0;k<3;k++){mn[k]=Math.min(mn[k],a[i+k]);mx[k]=Math.max(mx[k],a[i+k])}}
console.log('chunk bounds',mn,mx);
console.log('HM nonzero',HM.filter(v=>v!==0).length,'max',Math.max(...HM.slice(0,20000)));
console.log('player-ish free at PC', free?typeof free:'');
