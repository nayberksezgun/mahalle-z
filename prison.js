// ===== Hapishane: ayri ic katlar (Mutfak/Revir, B Blok, Mudur Kati, Bodrum) =====
// Her kat ayri bir ic mekan. Kartlar/anahtarlar kapilari acar, uyuyan zombiler gurultuyle uyanir, tuzakli dolap alarm calar.
const TS=()=>piG().tutS,INV=()=>piG().inv;
const PIN={k:'Mutfak ve Revir',b:'B Blok',m:'Müdür Katı',z:'Bodrum'};
const PIS={k:'Uyuyanları uyandırma. Revirde jeneratör yakıtı var.',b:'Üç gardiyandan birer hücre anahtarı al. 7. hücrede Mavi Kart var.',m:'Müdür Zombi odasında. Kırmızı Kart onda.',z:'Karanlık ve kalabalık. El feneri ya da meşale lazım.'};
function piLook(job,R){return{g:R()<.8?'m':'f',job:0,jobObj:PRIJ[job],ck:job,skin:H(['#7d9a6a','#8a9a78'][R()*2|0]),hair:H(['#2b2a24','#4a3a2a'][R()*2|0]),si:R()*2|0,hi:R()*2|0,nohat:job==='pris'}}
function piShell(key,W,D,c){
 const GW=W*8,GD=D*8,sg=new Uint8Array(GW*GD),R=mulberry32(5150+key.charCodeAt(0)*31),dim=c.dim||.7,WH=2.9;
 const I={bi:'pi_'+key,pi:key,type:'depo',b:{st:0,nm:PIN[key],wall:c.wall},W,D,GW,GD,S:8,sg,r:[],loot:[],zs:[],bags:[],ix:[],mesh:null,win:null,lamp:1,exit:{x:W/2,z:D-.2},dw:{x:0,z:0},done:false,dk:c.dk?1:0,vent:c.vent||{x:W/2,z:D/2}};
 const mb=Object.assign(new MB(),{auto:1}),gb=new MB(),wb=new MB();
 const wallC=c.wall,base=mulc(wallC,.55);
 for(let j=0;j<D;j++)for(let i=0;i<W;i++)flq(mb,i,j,mulc(c.floor[(i+j)&1],dim*(.9+R()*.16)),'depo');
 for(let i=0;i<W;i++){mb.box(i,0,-.3,i+1,WH,0,mulc(wallC,.94+R()*.1),{ao:.75,top:mulc(wallC,1.2)});mb.box(i,0,0,i+1,.14,.06,base)}
 for(let j=0;j<D;j++){mb.box(-.3,0,j,0,WH,j+1,mulc(wallC,.9+R()*.1),{ao:.75,top:mulc(wallC,1.2)});mb.box(W,0,j,W+.3,WH,j+1,mulc(wallC,.9+R()*.1),{ao:.75,top:mulc(wallC,1.2)});mb.box(0,0,j,.06,.14,j+1,base);mb.box(W-.06,0,j,W,.14,j+1,base)}
 mb.box(-.3,0,-.3,0,WH,0,wallC);mb.box(W,0,-.3,W+.3,WH,0,wallC);
 {const wc=H('#7a8a92');for(let x=3;x<W-2;x+=6)wb.quad([x,1.2,.02],[x+1.2,1.2,.02],[x+1.2,2.1,.02],[x,2.1,.02],wc,wc,mulc(wc,1.1),mulc(wc,1.1),[x,1,6])}
 const cx=W/2,fc=mulc(wallC,.85),dcol=H('#4a4f55');
 mb.box(-.3,0,D,cx-.9,.5,D+.25,fc,{ao:.8,top:mulc(fc,1.25)});mb.box(cx+.9,0,D,W+.3,.5,D+.25,fc,{ao:.8,top:mulc(fc,1.25)});
 for(const sx of[cx-1,cx+.9])mb.box(sx,0,D-.05,sx+.1,1.7,D+.25,mulc(dcol,1.3));mb.box(cx-1,1.7,D-.05,cx+1,1.8,D+.25,mulc(dcol,1.3));
 mb.quad([cx-.9,.012,D-.9],[cx-.9,.012,D+.2],[cx+.9,.012,D+.2],[cx+.9,.012,D-.9],H('#2a2622'),H('#2a2622'),H('#2a2622'),H('#2a2622'),[cx,-1,D]);
 const solid=(x0,z0,x1,z1)=>{I.r.push([x0,z0,x1,z1]);for(let j=Math.floor(z0*8);j<Math.ceil(z1*8);j++)for(let i=Math.floor(x0*8);i<Math.ceil(x1*8);i++)if(i>=0&&j>=0&&i<GW&&j<GD)sg[j*GW+i]=1};
 const isFree=(x0,z0,x1,z1)=>{for(let j=Math.floor(z0*8);j<Math.ceil(z1*8);j++)for(let i=Math.floor(x0*8);i<Math.ceil(x1*8);i++){if(i<0||j<0||i>=GW||j>=GD||sg[j*GW+i])return false}return true};
 const blk=(x0,z0,x1,z1,h,col,o)=>{solid(x0,z0,x1,z1);mb.box(x0,0,z0,x1,h,z1,mulc(col,dim),Object.assign({ao:.72,top:mulc(col,dim*1.15)},o||{}))};
 const dec=(x0,z0,x1,z1,y0,y1,col)=>mb.box(x0,y0,z0,x1,y1,z1,mulc(col,dim));
 const bc=mulc(H('#9a9a94'),dim);
 const bars=(x0,z0,x1,z1,m,sol)=>{const t=m||mb;if(sol!==0)solid(x0,z0,x1,z1);
  if(x1-x0>=z1-z0){for(let x=x0+.12;x<x1;x+=.42)t.box(x-.04,0,z0,x+.04,2.0,z1,bc);t.box(x0,1.9,z0,x1,2.0,z1,bc);t.box(x0,0,z0,x1,.12,z1,bc)}
  else{for(let z=z0+.12;z<z1;z+=.42)t.box(x0,0,z-.04,x1,2.0,z+.04,bc);t.box(x0,1.9,z0,x1,2.0,z1,bc);t.box(x0,0,z0,x1,.12,z1,bc)}};
 const lt=(name,x,z,cont,o)=>{const l=Object.assign({x,z,kind:'cabinet',name,r:1.7,full:true,cont:JSON.parse(JSON.stringify(cont)),once:1,keep:1},o||{});I.loot.push(l);return l};
 const ix=(x,z,lab,fn,o)=>{const q=Object.assign({x,z,r:1.7,lab,fn},o||{});I.ix.push(q);return q};
 const look=j=>piLook(j,R);
 const TY={
  pris:()=>({look:look('pris'),drop:R()<.15?{konserve:1}:R()<.15?{pil:1}:null}),
  run:()=>({look:look('pris'),hp:2,max:2,spd:1.9,dmg:7,xp:14}),
  guard:()=>({look:look('guard'),hp:7,max:7,dmg:11,spd:1.05,xp:25,drop:R()<.4?{mermi:2}:{konserve:1,su:1}}),
  big:()=>({look:look('pris'),nm:'DEV MAHKUM',hp:14,max:14,dmg:14,spd:.95,xp:60,drop:{mermi:3,bandaj:1}}),
  boss:()=>({look:look('boss'),nm:'MÜDÜR ZOMBİ',hp:42,max:42,dmg:15,spd:1.05,xp:150,boss:1,drop:{kartKirmizi:1,sarjor:1,mermi:6,pil:1,bandaj:2,__tool:'cop'}})};
 const Z=(type,x,z,o)=>{let p=null;for(let r=0;r<2.5&&!p;r+=.4)for(let a=0;a<8&&!p;a++){const px=x+Math.cos(a*.785)*r,pz=z+Math.sin(a*.785)*r;if(px>.6&&pz>.6&&px<W-.6&&pz<D-2&&isFree(px-.35,pz-.35,px+.35,pz+.35))p={x:px,z:pz}}if(!p)return null;
  const q=Object.assign({x:p.x,z:p.z,fx:0,fz:1,hp:3,max:3,cd:0,hit:0,walk:R()*6,spd:.8+R()*.3,wander:R()*6.28,wt:0,turn:1,sl:1,mv:0},TY[type](),o||{});I.zs.push(q);return q};
 const clearSolid=(x0,z0,x1,z1)=>{for(let j=Math.floor(z0*8);j<Math.ceil(z1*8);j++)for(let i=Math.floor(x0*8);i<Math.ceil(x1*8);i++)if(i>=0&&j>=0&&i<GW&&j<GD)sg[j*GW+i]=0};
 const panel=(x,z,px,pz)=>{dec(x-.25,z-.2,x+.25,z+.2,1.0,1.6,H('#a02020'));dec(x-.15,z-.22,x+.15,z-.2,1.2,1.4,H('#e8d878'));
  ix(px,pz,()=>IN&&IN.noAlarm?'ALARM KAPALI':IN&&IN.alarm?'ALARMI SUSTUR':'ALARM PANOSUNU KAPAT',()=>{const I=IN;if(I.noAlarm){tipMsg('Alarm zaten devre dışı.');return}I.noAlarm=1;I.alarm=0;SFX.play('craft');banner('Alarm devre dışı','Tuzaklı dolaplar artık ses çıkarmaz.',2400);addXP(10)},{r:1.8})};
 return{I,mb,gb,wb,R,W,D,wallC,dim,solid,isFree,blk,dec,bars,lt,ix,Z,panel,clearSolid};
}
function piBuild(key){
 const o=({
  k:()=>{const S=piShell('k',22,16,{wall:H('#9a9a90'),floor:[H('#7a7a72'),H('#6c6c66')],dim:.78,vent:{x:3,z:3}}),{I,blk,dec,lt,ix,Z,panel,W,D}=S,wc=S.wallC;
   blk(10.8,.3,11.2,8.2,1.5,wc);blk(10.8,11.0,11.2,13.0,1.5,wc);
   blk(.3,.3,7.5,1.1,.95,H('#8a8a84'));lt('Mutfak Tezgâhı',3.9,1.1,{konserve:1,su:1});
   blk(8.2,.3,9.1,1.1,1.8,H('#d8d6cf'));lt('Buzdolabı',8.65,1.2,{konserve:2,makarna:1});
   blk(2.2,4.2,6.2,5.4,.85,H('#7a5a38'));lt('Hazırlık Masası',4.2,5.9,{pirinc:1,makarna:1});
   blk(.3,8.8,1.1,10.3,1.9,H('#5a4028'));lt('Aşçı Dolabı',1.8,9.5,{bandaj:1,kumas:2},{trap:1});
   panel(10.4,7.4,9.6,7.2);
   for(let k=0;k<4;k++){const x=11.8+k*2.5;blk(x,.3,x+1.5,2.4,.5,H('#c9bfae'))}
   blk(20.6,4.0,21.7,5.6,1.8,H('#d8d6cf'));lt('İlaç Dolabı',20.0,4.8,{bandaj:2,ilkYardim:1});
   blk(15.8,9.0,17.4,10.0,1.8,H('#7a8084'));lt('Revir Dolabı',16.6,10.9,{bandaj:1,su:1},{trap:1});
   blk(14,5.6,16.2,6.6,.8,H('#6a5036'));
   if(!TS().pwr&&!(INV().yakit>0)){blk(20.7,8.5,21.6,9.5,.7,H('#c8602a'));lt('Yakıt Bidonu',20.0,9.0,{yakit:1})}
   for(const [x,z] of[[3.2,6.8],[6.8,7.4],[4.6,10.6],[13.5,6.2],[18.8,6.6],[14.2,10.4]])Z('pris',x,z);
   Z('run',7.4,10.5);Z('run',19,11.5);Z('guard',16.5,7.2);
   return S},
  b:()=>{const S=piShell('b',24,18,{wall:H('#8c8a82'),floor:[H('#6f6f6a'),H('#62625e')],dim:.72,vent:{x:12,z:8.5}}),{I,blk,dec,bars,lt,ix,Z,panel,solid,clearSolid,gb,W,D}=S,wc=S.wallC;
   for(const z of[4.8,9.3,13.8]){blk(.3,z-.1,8.0,z+.1,1.5,wc);blk(16.0,z-.1,23.7,z+.1,1.5,wc)}
   for(const [a,b] of[[.3,1.4],[3.0,4.8],[4.8,5.9],[7.5,9.3],[9.3,10.4],[12.0,13.8]]){bars(8.1,a,8.4,b);bars(15.6,a,15.9,b)}
   for(const z0 of[.3,4.9,9.4]){blk(.4,z0+.4,1.4,z0+2.4,.5,H('#6a5a3a'));blk(22.4,z0+.4,23.4,z0+2.4,.5,H('#6a5a3a'))}
   blk(10.5,13.0,13.5,14.0,.9,H('#5a4a32'));lt('Gardiyan Masası',12,14.5,{mermi:2,pil:1,bandaj:1});
   blk(8.7,15.0,9.5,16.4,1.9,H('#5a4028'));lt('Gardiyan Dolabı',9.9,15.7,{konserve:1,su:1},{trap:1});
   blk(14.5,15.0,15.3,16.4,1.9,H('#5a4028'));lt('Gardiyan Dolabı',14.1,15.7,{bandaj:1,kumas:1},{trap:1});
   panel(15.2,7.6,14.5,7.6);
   // 7. hucre: kafes kapi (gb ayri mesh), acinca kutu acilir
   bars(8.5,3.8,15.5,4.1,gb);
   const box=lt('Zimmet Kasası',12,1.6,{kartMavi:1,mermi:3,bandaj:2},{full:false,r:2});
   blk(10.8,.4,13.2,1.2,.8,H('#4a4a50'));
   ix(12,5.0,()=>TS().mavi?'HÜCRE 7 AÇIK':(INV().hKey|0)>=3?'HÜCRE 7’Yİ AÇ':'HÜCRE 7 (anahtar '+(INV().hKey|0)+'/3)',()=>{const I=IN;if(I.gOpen||TS().mavi){tipMsg('Hücre zaten açık.');return}if((INV().hKey|0)<3){tipMsg('Üç gardiyandan birer Hücre Anahtarı gerekiyor ('+(INV().hKey|0)+'/3).');SFX.play('knock');return}INV().hKey-=3;I.gOpen=1;TS().mavi=1;S.clearSolid(8.5,3.8,15.5,4.1);box.full=true;SFX.play('door');addXP(50);banner('7. hücre açıldı','Zimmet kasasında Mavi Kart var.',3000);updHud(true)},{r:2.4});
   if(TS().mavi){I.gOpen=1;S.clearSolid(8.5,3.8,15.5,4.1);box.full=true}
   Z('guard',10.2,9.5,{keyGuard:1,nm:'GARDİYAN',drop:{hKey:1,mermi:1}});Z('guard',13.8,6.6,{keyGuard:1,nm:'GARDİYAN',drop:{hKey:1,konserve:1}});Z('guard',12,11.6,{keyGuard:1,nm:'GARDİYAN',drop:{hKey:1,pil:1}});
   for(const [x,z] of[[3.8,2.4],[3.8,7.0],[3.8,11.5],[19.6,2.4],[19.6,7.0],[19.6,11.5]])Z('pris',x,z);
   Z('run',5.5,7.6);Z('run',21,11.6);Z('big',12,6.0);
   return S},
  m:()=>{const S=piShell('m',24,18,{wall:H('#a89c84'),floor:[H('#5a3a3a'),H('#4e3030')],dim:.8,vent:{x:12,z:9}}),{I,blk,dec,lt,ix,Z,panel,W,D}=S,wc=S.wallC;
   blk(.3,6.8,10.6,7.2,1.5,wc);blk(13.4,6.8,23.7,7.2,1.5,wc);
   blk(8.5,1.6,15.5,2.8,.9,H('#5a3e22'));lt('Müdür Masası',12,3.4,{mermi:4,bandaj:2,pil:1});
   blk(21.2,.4,23.2,1.8,1.4,H('#4a4a4a'));lt('Müdür Kasası',22.2,2.6,{sarjor:2,civi:3,konserve:1});
   blk(.4,.4,3.4,1.2,1.9,H('#6a4a2a'));lt('Kitaplık',1.9,2.0,{kumas:2,pil:1},{trap:1});
   blk(3,10.5,8,11.5,.5,H('#5a4a32'));blk(16,10.5,21,11.5,.5,H('#5a4a32'));
   blk(9.5,13.0,14.5,14.0,.95,H('#6a5a46'));lt('Danışma Masası',12,14.6,{kumas:1,konserve:1});
   blk(.4,13.8,1.2,15.4,1.9,H('#5a4028'));lt('Personel Dolabı',1.9,14.6,{bandaj:1},{trap:1});
   blk(22.8,13.8,23.6,15.4,1.9,H('#5a4028'));lt('Personel Dolabı',21.9,14.6,{konserve:1,su:1},{trap:1});
   panel(3.4,7.0,3.2,8.0);
   if(!TS().bossK)Z('boss',12,4.6);
   Z('pris',5,4.4);Z('pris',19,4.2);
   for(const [x,z] of[[5,9.2],[19,9.2],[7.5,13.5],[17,13.8]])Z('guard',x,z);
   for(const [x,z] of[[3.5,9],[9,9.5],[15.5,9],[21,9.5],[4,12.8],[20,12.8],[9.4,11.8]])Z('pris',x,z);
   Z('run',2.4,11.2);Z('run',21.6,11.4);Z('run',12,12);
   return S},
  z:()=>{const S=piShell('z',26,20,{wall:H('#5a5a56'),floor:[H('#4a4a46'),H('#42423e')],dim:.5,dk:1,vent:{x:13,z:12.5}}),{I,blk,dec,lt,ix,Z,W,D}=S,wc=S.wallC;
   blk(.3,14.8,17,15.2,1.6,wc);blk(8,9.8,25.7,10.2,1.6,wc);blk(.3,4.8,17,5.2,1.6,wc);
   for(const [x,z] of[[6,17],[20.5,17.5],[8,12.5],[13,12],[18,7],[5,7.5]])blk(x,z,x+.8,z+.8,1.9,H('#4a4a46'));
   blk(20,16.4,21.2,17.6,.9,H('#6e5232'));blk(2,17.2,3.2,18.4,.9,H('#6e5232'));blk(23.4,12.4,24.6,13.6,.9,H('#6e5232'));
   blk(23.6,.4,25.6,1.4,2.0,H('#3a3a3e'));dec(23.7,1.4,25.5,1.5,.2,1.9,H('#d8b03a'));
   ix(24.6,2.4,'TÜNEL KAPISI',()=>{tipMsg('Zincirli kalın bir demir kapı. Arkası tünele açılıyor. Şimdilik açılmıyor.');SFX.play('knock')},{r:2});
   lt('Atlas’ın Çantası',2.6,1.9,TS().dnot?{pil:3,bandaj:3,mermi:6,sarjor:1,konserve:2}:{dnot:1,pil:3,bandaj:3,mermi:6,sarjor:1,konserve:2},{r:2.2});
   blk(.4,.4,1.6,1.2,.7,H('#6e5232'));
   for(const [x,z] of[[4,17.5],[21.5,17.8],[20,12.2],[12,12.8],[5,12.2],[6,7.6],[16,7.6],[4,3.4],[18,2.2]])Z('pris',x,z);
   Z('run',9,13.2);Z('run',20,8.2);Z('run',24,3.4);Z('guard',10,7.4);Z('guard',8,2.8);Z('big',14,2.6);
   return S}
 })[key]();
 const I=o.I;
 I.mesh=o.mb.up(gl);I.win=o.wb.up(gl);if(key==='b')I.gate=o.gb.up(gl);
 return I}
function makePI(key){if(INTC['pi_'+key])return INTC['pi_'+key];const I=piBuild(key);INTC['pi_'+key]=I;if(typeof INTPEND!=='undefined'&&INTPEND&&INTPEND['pi_'+key])applyInt(I,INTPEND['pi_'+key]);return I}
// ---- alarm ----
function piAlarm(){const I=IN;if(!I||!I.pi||I.alarm||I.noAlarm)return;I.alarm=1;I.alT=26;I.alS=0;I.alR=3;I.alN=0;
 for(const z of I.zs)if(z.sl){z.sl=0;z.ch=1}
 banner('ALARM!','Uyuyan herkes uyanıyor. Sirenin sesi yayılıyor!',3200)}
function piTick(dt){let fx=document.getElementById('alarmFx');const I=IN;
 if(!I||!I.pi||!I.alarm){if(fx&&fx.style.opacity!=='0')fx.style.opacity=0;return}
 if(!fx){fx=document.createElement('div');fx.id='alarmFx';fx.style.cssText='position:fixed;inset:0;pointer-events:none;z-index:6;background:radial-gradient(ellipse at center,rgba(255,0,0,0) 40%,rgba(255,0,0,.55) 100%);opacity:0;transition:opacity .25s';document.body.appendChild(fx)}
 fx.style.opacity=(Math.sin(performance.now()/160)>0?.95:.35);
 I.alT-=dt;I.alS-=dt;if(I.alS<=0){I.alS=1.3;SFX.play('alarm')}
 I.alR-=dt;if(I.alR<=0&&I.alN<4){I.alR=6.5;I.alN++;const v=I.vent,R=Math.random;I.zs.push({x:v.x+(R()-.5)*1.5,z:v.z+(R()-.5)*1.5,fx:0,fz:1,hp:2,max:2,cd:0,hit:0,walk:R()*6,spd:1.7,wander:R()*6.28,wt:0,turn:1,mv:0,ch:1,dmg:7,xp:12,look:piLook('pris',R)});tipMsg('Havalandırmadan koşucular geliyor!')}
 if(I.alT<=0){I.alarm=0;banner('Alarm sustu','',1600)}}
// ---- dis avlu: kapilar, jenerator, bodrum kapagi ----
function prisonInit(B,cx,cz){
 const P=PRISON;P.ix=[];
 const Sd=(x,z,col)=>{B(x-1,z,x+1,z+.14,2.3,'#3c4249',0);B(x-1.15,z-.02,x+1.15,z+.18,2.65,col,0,2.3)};
 const Wd=(x,z,col)=>{B(x-.14,z-1,x,z+1,2.3,'#3c4249',0);B(x-.18,z-1.15,x+.02,z+1.15,2.65,col,0,2.3)};
 Sd(cx+27,cz-8,'#9aa0a6');Sd(cx+14,cz-11,'#9aa0a6');Wd(cx+23,cz+6,'#3a6fd0');
 B(cx+17.2,cz-10.8,cx+18.8,cz-9.6,1.1,'#3a4a2a');B(cx+17.5,cz-10.2,cx+17.9,cz-9.9,1.5,'#2a2a2a',0,1.1);
 P.ix.push({x:cx+27,z:cz-7.0,r:1.9,lab:()=>INV().kartGri>0?'MUTFAK / REVİR’E GİR':'KİLİTLİ KAPI',fn:()=>{if(!(INV().kartGri>0)){tipMsg('Kilitli. Gri kart gerekiyor. Kemal’de olmalı.');SFX.play('knock');return}enterPI('k',cx+27,cz-6.9,0,1)}});
 P.ix.push({x:cx+14,z:cz-10.0,r:1.9,lab:()=>!(INV().kartGri>0)?'KİLİTLİ KAPI':!TS().pwr?'KAPI: ELEKTRİK YOK':'B BLOK’A GİR',fn:()=>{if(!(INV().kartGri>0)){tipMsg('Kilitli. Gri kart gerekiyor.');SFX.play('knock');return}if(!TS().pwr){tipMsg('Kapıda elektrik yok. Yandaki jeneratöre yakıt dök. Yakıt revirde.');SFX.play('knock');return}enterPI('b',cx+14,cz-9.9,0,1)}});
 P.ix.push({x:cx+22.0,z:cz+6,r:1.9,lab:()=>INV().kartMavi>0?'MÜDÜR KATI’NA GİR':'KİLİTLİ KAPI',fn:()=>{if(!(INV().kartMavi>0)){tipMsg('Kilitli. Mavi kart gerekiyor: B Blok’un 7. hücresinde.');SFX.play('knock');return}enterPI('m',cx+21.9,cz+6,-1,0)}});
 P.ix.push({x:cx+18,z:cz-8.9,r:1.8,lab:()=>TS().pwr?'JENERATÖR ÇALIŞIYOR':INV().yakit>0?'YAKIT DÖK':'JENERATÖR: YAKIT YOK',fn:()=>{if(TS().pwr){tipMsg('Jeneratör çalışıyor.');return}if(!(INV().yakit>0)){tipMsg('Jeneratörde yakıt yok. Revirde bir yakıt bidonu olmalı.');return}INV().yakit--;TS().pwr=1;addXP(40);SFX.play('craft');banner('Elektrik geldi','B Blok kapısı açıldı.',2600);updHud(true)}});
 P.ix.push({x:cx-23,z:cz-22.8,r:1.8,off:()=>!P.sec,lab:()=>INV().kartKirmizi>0?'BODRUMA İN':'BODRUM KAPAĞI (KİLİTLİ)',fn:()=>{if(!(INV().kartKirmizi>0)){tipMsg('Kilitli. Kırmızı kart gerekiyor.');SFX.play('knock');return}enterPI('z',cx-24,cz-20.6,0,1)}});
}
