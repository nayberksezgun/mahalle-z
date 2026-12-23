// Yıkık binaların (st 1) ayak izi ve hücre yükseklikleri -> veri/yikik.json  (kodlar/yikik.gd süsler)
(function(){const RK=+process.env.REGION;if(RK!==CUR_KEY)genRegion(RK,false);
const L=[];buildings.forEach((b,bi)=>{if(b.st!==1)return;const h=[];for(let j=b.z;j<b.z+b.d;j++)for(let i=b.x;i<b.x+b.w;i++)h.push(inb(i,j)&&BI[id(i,j)]===bi?Math.round(BH[id(i,j)]*100)/100:0);
 L.push({x:b.x,z:b.z,w:b.w,d:b.d,k:b.floors,t:b.type,c:b.wall.map(v=>Math.round(v*1000)/1000),s:b.seed,dr:b.door,h})});
const D=buildings.filter(b=>b.st===2&&!b.nodoor).map(b=>[b.door+.5,b.z+b.d]);
__fs.writeFileSync('/tmp/yk_'+RK+'.json',JSON.stringify({L,D}))})();
// zemin türleri (0 çimen 1 yol 2 kaldırım 3 toprak 4 su 5 kum) -> veri/zemin.json
__fs.writeFileSync('/tmp/zm_'+process.env.REGION+'.json',JSON.stringify({N,T:Buffer.from(Array.from(T)).toString('base64')}));
// araçlar -> veri/susler.json
__fs.writeFileSync('/tmp/ar_'+process.env.REGION+'.json',JSON.stringify({a:cars.map(c=>[+c.x.toFixed(2),+c.z.toFixed(2),+c.yaw.toFixed(3),c.v,c.seed,c.c.map(v=>+v.toFixed(3))]),t:trucks.map(c=>[+c.x.toFixed(2),+c.z.toFixed(2),+c.yaw.toFixed(3),c.seed])}));
