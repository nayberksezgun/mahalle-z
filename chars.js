// ===== Characters: "Hayatta Kalan" style (6 jobs, zombies wear job clothes) + tools =====
const WHITE=[1,1,1],DARK=[.18,.16,.15];
const SC=.72; // model is ~1.9 tall; world scale
const C=h=>H(h);
const JOB0={id:'siv',n:'Sivil',ic:'#8a8a7a',jk:'#454b52',pa:'#2c3036',boot:'#121212',belt:'#3c3c3a',hat:'#2a2d31',hatT:'cap',story:'',ab:'Mesleksiz',abd:'Bir yerde mesleğini seçeceksin.'};
const JOBS=[
 {id:'itf',n:'İtfaiyeci',ic:'#c23b2a',jk:'#a9782c',pa:'#25272e',boot:'#1c1a18',belt:'#2a2018',hat:'#b8321e',hatT:'fire',
  story:'Eskiden yanan binalardan insanları, ağaç tepesindeki yavru kedileri kurtarıyordun. Vakit artık değişti, kendini kurtarma vakti. Eski yoldaşın ise hâlâ elinin altında gibi.',
  ab:'Balta Ustası',abd:'Ağaçlardan +1 odun. Balta ağaçta daha az yıpranır.'},
 {id:'dok',n:'Doktor',ic:'#4a9ab0',jk:'#d9d7cf',pa:'#2d6b80',boot:'#e2e0d8',belt:'#d9d7cf',hat:'#3f8ea6',hatT:'cap',
  story:'Yoğun nöbetlerin etkisi hâlâ sürüyor. Eskiden kurtardığın canların bir çoğu karşına dikilmiş durumda. Artık sarabileceğin yaraları kalmamış.',
  ab:'Şifacı',abd:'Bandaj iki kat etkili. Enerjin %7 daha az harcanır.'},
 {id:'ins',n:'İnşaat Ustası',ic:'#e0a02a',jk:'#6d6e6a',pa:'#4b4638',boot:'#3a2c1e',belt:'#2a2018',hat:'#e8c23a',hatT:'hard',vest:'#e0701f',
  story:'Eskiden insanların yaşayabileceği alanlar inşa ediyordun. Artık onları uzak tutmak için kendi alanını inşa etmek zorundasın.',
  ab:'Usta Eller',abd:'İnşaat ve üretim malzemeleri %25 daha ucuz.'},
 {id:'ask',n:'Asker',ic:'#5a6a3c',jk:'#56603c',pa:'#4a4f34',boot:'#1a1816',belt:'#2a2820',hat:'#4a5234',hatT:'mil',camo:1,
  story:'Savaşın ön saflarında yer aldın, ne kadar korkunç olabileceğini çok iyi biliyorsun. Disiplinin ve soğukkanlılığının seni buradan kurtaracağını biliyorsun.',
  ab:'Savaşçı',abd:'Silah hasarı %25, maksimum can +25 artar.'},
 {id:'cif',n:'Çiftçi',ic:'#b0662c',jk:'#9a4a38',pa:'#37506e',boot:'#4a3524',belt:'#4a3524',hat:'#cfae62',hatT:'straw',plaid:1,
  story:'Sabrın neler kazandırabileceğini çok iyi biliyorsun, seni hayatta tutacak yegâne şeyin bu olduğunu biliyorsun. Toprağı, mevsimi ve havayı okumakta üstüne yoktur.',
  ab:'Yeşil Parmak',abd:'Bostan 2 kat hızlı ürün verir. Açlık ve susuzluk %15 daha yavaş azalır.'},
 {id:'isz',n:'İşsiz',ic:'#7a7e82',jk:'#6a6c6e',pa:'#3a4460',boot:'#2a2622',belt:'#2a2622',hat:'#2c2c30',hatT:'beanie',hood:1,
  story:'Ev genci.',
  ab:'Sokak Zekâsı',abd:'XP kazancı %30 artar. Zombilerin seni fark etme mesafesi %15 azalır.'}
];
const tapb=(mb,cx,y,cz,w0,d0,w1,d1,h,c,o)=>mb.hexa([[cx-w0/2,y,cz-d0/2],[cx+w0/2,y,cz-d0/2],[cx+w0/2,y,cz+d0/2],[cx-w0/2,y,cz+d0/2],[cx-w1/2,y+h,cz-d1/2],[cx+w1/2,y+h,cz-d1/2],[cx+w1/2,y+h,cz+d1/2],[cx-w1/2,y+h,cz+d1/2]],c,o);
const BLD=H('#5a120e'),BONE=H('#d8d0b8');
// torso overlay patch: slightly proud of the tapered torso (y 0.86..1.48)
function ov(mb,x,y,w,h,col,bw){const t=clamp((y+h/2-.86)/.62,0,1),dz=(.28+.04*t)+.014;mb.cbox(x,y,0,w,h,dz,col)}
function buildLeg(mb,S,z){const pa=C(S.pa);
 tapb(mb,0,-.86,0,.15,.16,.2,.22,.86,pa,{ao:.75});mb.cbox(0,-.88,.04,.2,.15,.3,C(S.boot));mb.cbox(0,-.76,0,.21,.1,.23,mulc(C(S.boot),1.25));
 if(S.id==='siv'&&!z){mb.cbox(0,-.5,.1,.19,.18,.05,C('#3a3e44'));mb.cbox(0,-.5,.14,.15,.03,.02,C('#55595f'));mb.cbox(.1,-.28,0,.04,.2,.2,C('#25282c'));mb.cbox(0,-.9,.1,.22,.03,.26,C('#0a0a0a'));mb.cbox(0,-.8,.12,.14,.03,.2,C('#3a3a3a'))}
 if(z){mb.cbox(.05,-.5,.1,.06,.2,.01,BLD)}}
function buildTorso(mb,S,f,z,R){
 const jk=z?mixc(C(S.jk),C('#4f5244'),.45):C(S.jk),bw=f?.88:1;
 // hips -> shoulders
 tapb(mb,0,.86,0,.46*bw,.28,.54*bw,.32,.62,jk,{ao:.8});
 if(S.id!=='dok')mb.cbox(0,.86,0,.48*bw,.08,.3,C(S.belt));
 const band=(y,h,col)=>{const t=clamp((y+h/2-.86)/.62,0,1);mb.cbox(0,y,0,(.46+.08*t)*bw+.02,h,(.28+.04*t)+.02,col)};
 if(f)mb.cbox(0,1.16,.1,.4*bw,.16,.14,jk);
 switch(S.id){
  case'itf':band(1.0,.06,C('#d6dcc0'));band(1.26,.06,C('#d6dcc0'));ov(mb,0,1.1,.06,.38,C('#2a2420'));for(const s of[-1,1])mb.cbox(s*.12,1.3,.152,.05,.05,.02,C('#e0c050'));break;
  case'dok':
   tapb(mb,0,.46,0,.52*bw,.3,.48*bw,.28,.42,jk,{ao:.8});          // long coat skirt
   ov(mb,0,1.0,.14,.46,C('#2d6b80'));                                // scrubs under coat
   mb.cbox(0,1.34,.16,.22,.03,.02,C('#202428'));mb.cbox(.1,1.22,.17,.03,.2,.02,C('#202428'));mb.cbox(-.1,1.22,.17,.03,.2,.02,C('#202428'));
   mb.cbox(-.13,1.22,.165,.1,.08,.02,mulc(jk,.8));break;
  case'ins':
   for(const s of[-1,1])mb.cbox(s*.15,.9,0,.2,.52,.33,C(S.vest));
   for(const s of[-1,1]){mb.cbox(s*.15,1.02,0,.21,.06,.335,C('#d6dcc0'));mb.cbox(s*.15,1.24,0,.22,.06,.34,C('#d6dcc0'))}break;
  case'ask':
   for(let k=0;k<14;k++){const x=(R()-.5)*.44,y=.9+R()*.52,w=.08+R()*.1,h=.06+R()*.1;ov(mb,x,y,w,h,[C('#3d4228'),C('#7a7a50'),C('#2f321f')][k%3])}
   ov(mb,0,1.14,.38,.2,C('#37382c'));for(const x of[-.12,0,.12])mb.cbox(x,1.1,.17,.08,.1,.03,C('#2a2a20'));break;
  case'cif':
   for(let k=0;k<5;k++)ov(mb,-.2+k*.1,.88,.03,.6,C('#6a2a24'));for(let k=0;k<5;k++)ov(mb,0,.92+k*.13,.5,.03,C('#6a2a24'));
   ov(mb,0,.88,.3,.4,C('#37506e'));for(const s of[-1,1])mb.cbox(s*.11,1.1,0,.06,.4,.33,C('#37506e'));ov(mb,0,1.0,.14,.1,mulc(C('#37506e'),.8));break;
  case'siv':{const vs=C('#22252a'),vh=C('#4a4f55'),bl=C('#6a7078');
   ov(mb,0,1.14,.46*bw,.44,vs);                 // plaka taşıyıcı yelek
   for(const s of[-1,1]){mb.cbox(s*.17,1.45,0,.12,.05,.33,vh);} // omuz kayışı + omuz
   for(const s of[-1,1]){mb.cbox(s*.13,1.03,.185,.14,.13,.05,vh);mb.cbox(s*.13,1.1,.21,.14,.015,.02,bl)}  // şarjör kılıfı
   mb.cbox(0,1.3,.18,.3,.1,.03,vh);mb.cbox(-.1,1.3,.2,.07,.05,.015,C('#8a8f94'));mb.cbox(.1,1.3,.2,.06,.04,.015,C('#a3441f')); // telsiz + yama
   mb.cbox(0,.94,.18,.4,.07,.03,vh);                                                  // kemer paneli
   mb.cbox(.25*bw,.93,0,.1,.18,.14,vh);mb.cbox(-.25*bw,.93,0,.1,.18,.14,vh);          // yan kılıf
   break}
  case'isz':
   ov(mb,0,.92,.3,.14,mulc(jk,.8));mb.cbox(0,1.36,-.17,.34,.14,.12,mulc(jk,.88));
   for(const s of[-1,1])mb.cbox(s*.04,1.28,.162,.015,.16,.01,C('#e8e8e0'));break;
 }
 if(z){ // torn flesh, ribs, blood
  mb.cbox(0,1.04,.162,.2,.26,.012,mulc(C('#a56a5a'),.9));for(let k=0;k<3;k++)mb.cbox(0,1.07+k*.07,.168,.22,.025,.01,BONE);
  mb.cbox(.17,.9,.16,.13,.3,.012,BLD);mb.cbox(-.1,.5,.14,.14,.2,.012,BLD)}}
function buildArm(mb,S,f,z){const jk=z?mixc(C(S.jk),C('#4f5244'),.45):C(S.jk),sk=S.sk;
 const short=S.id==='cif';
 tapb(mb,0,-.64,0,.13,.13,.17,.17,.64,jk);if(short)mb.cbox(0,-.62,0,.12,.28,.12,sk);
 if(S.id==='itf'||S.id==='ins'){mb.cbox(0,-.34,0,.19,.05,.19,C('#d6dcc0'))}
 if(S.id==='ask')mb.cbox(0,-.2,0,.19,.07,.19,C('#2f321f'));
 if(S.id==='siv'&&!z){mb.cbox(0,-.3,0,.19,.12,.19,C('#2c3036'));mb.cbox(0,-.76,0,.14,.1,.14,sk);mb.cbox(0,-.72,0,.15,.07,.15,C('#16181a'));mb.cbox(0,-.8,.05,.14,.04,.06,C('#16181a'))}else
 mb.cbox(0,-.78,0,.12,.14,.12,z?mixc(sk,C('#7d8f6a'),0):sk);
 if(z)mb.cbox(0,-.4,.0,.14,.14,.01,BLD)}
function buildHead(mb,S,f,z,R){
 const sk=S.sk,hr=S.hr;
 tapb(mb,0,0,0,.2,.22,.26,.26,.3,sk,{ao:.9});
 for(const s of[-1,1]){mb.cbox(s*.06,.17,.135,.04,.035,.01,z?C('#ddd8a0'):C('#1a1410'));mb.cbox(s*.06,.215,.135,.06,.015,.01,mulc(hr,.8))}
 mb.cbox(0,.1,.14,.04,.06,.03,mulc(sk,.88));
 if(z){mb.cbox(0,.035,.135,.1,.04,.012,C('#2a0a0a'));mb.cbox(.07,.12,.135,.07,.1,.012,BLD)}
 // hair
 if(f){mb.cbox(0,.27,0,.29,.05,.29,hr);mb.cbox(0,-.34,-.15,.3,.62,.08,hr);for(const s of[-1,1])mb.cbox(s*.14,-.05,-.04,.04,.34,.2,hr);mb.cbox(0,.2,.1,.27,.09,.07,hr)}
 else{mb.cbox(0,.2,-.125,.27,.14,.03,hr);for(const s of[-1,1])mb.cbox(s*.135,.14,-.02,.03,.14,.2,hr);
  if(!z||S.zbeard)tapb(mb,0,0,.03,.2,.18,.26,.2,.13,hr)}
 // hat
 const hc=z?mixc(C(S.hat),C('#4f5244'),.4):C(S.hat);
 if(z&&S.nohat)return;
 switch(S.hatT){
  case'fire':tapb(mb,0,.24,0,.34,.34,.3,.3,.12,hc);mb.cbox(0,.22,-.2,.32,.04,.16,hc);mb.cbox(0,.3,.17,.15,.07,.02,C('#e0d8a0'));mb.cbox(0,.36,0,.05,.03,.24,mulc(hc,.8));break;
  case'cap':tapb(mb,0,.25,-.01,.31,.3,.27,.27,.09,hc);mb.cbox(0,.22,-.15,.28,.08,.04,hc);if(S.id==='siv'&&!z){mb.cbox(0,.25,.15,.29,.03,.2,mulc(hc,.85));mb.cbox(0,.31,.0,.1,.03,.1,C('#3a3e44'));mb.cbox(0,.15,.145,.3,.025,.012,C('#16181a'))}break;
  case'hard':tapb(mb,0,.25,0,.32,.32,.28,.28,.11,hc);mb.cbox(0,.25,.14,.3,.025,.18,mulc(hc,.92));mb.cbox(0,.35,0,.05,.03,.26,mulc(hc,1.1));break;
  case'mil':tapb(mb,0,.23,0,.34,.34,.29,.29,.14,hc);mb.cbox(0,.24,0,.35,.03,.35,mulc(hc,.8));for(const s of[-1,1])mb.cbox(s*.17,.1,.03,.015,.15,.03,C('#1a1812'));break;
  case'straw':mb.cbox(0,.27,0,.6,.03,.6,hc);mb.cbox(0,.28,0,.3,.11,.3,mulc(hc,1.1));mb.cbox(0,.29,0,.31,.03,.31,C('#5a3a24'));break;
  case'beanie':tapb(mb,0,.24,0,.3,.3,.26,.26,.13,hc);mb.cbox(0,.23,0,.32,.05,.32,mulc(hc,.8));break;
 }}
// ---- part cache ----
let GLC=null;const PARTS={};
const CAMPJ={hat:{id:'k1',n:'Hatice',ic:'#6a4a5a',jk:'#6a4a5a',pa:'#3a3238',boot:'#2a2220',belt:'#6a4a5a',hat:'#8a7a86',hatT:'cap'},cem:{id:'k2',n:'Cemal',ic:'#7a6a4a',jk:'#7a6a4a',pa:'#4a4a42',boot:'#2a2220',belt:'#3a2a1a',hat:'#6a5a3a',hatT:'cap'},zey:{id:'k3',n:'Zeynep',ic:'#4a6a6a',jk:'#4a6a6a',pa:'#3a3a40',boot:'#2a2220',belt:'#4a6a6a',hat:'#4a6a6a',hatT:'cap'},mur:{id:'k5',n:'Murat',ic:'#4a5a3a',jk:'#4a5a3a',pa:'#3a3a32',boot:'#2a2220',belt:'#2a2018',hat:'#3a4a2a',hatT:'cap'},ali:{id:'k4',n:'Ali',ic:'#8a5a3a',jk:'#8a5a3a',pa:'#2a3a52',boot:'#2a2220',belt:'#2a2018',hat:'#8a5a3a',hatT:'cap'}};
const PRIJ={pris:{id:'p1',n:'Mahkum',ic:'#d9731a',jk:'#d9731a',pa:'#d9731a',boot:'#2a2220',belt:'#b05a10',hat:'#d9731a',hatT:'cap'},guard:{id:'p2',n:'Gardiyan',ic:'#2a3550',jk:'#2a3550',pa:'#1e2638',boot:'#111',belt:'#8a6a2a',hat:'#222c44',hatT:'cap'},boss:{id:'p3',n:'Müdür',ic:'#1c1c20',jk:'#1c1c20',pa:'#2a2a30',boot:'#111',belt:'#6a1a1a',hat:'#1c1c20',hatT:'cap'}};
const CAPJOB={id:'kap',n:'Kaptan',ic:'#1e2f50',jk:'#1e2f50',pa:'#e4e0d2',boot:'#1c1a18',belt:'#c8a23a',hat:'#ecebe4',hatT:'cap'};
function specFor(look,z){
 const J=look.jobObj||(look.job<0?JOB0:JOBS[look.job||0]),sk=look.skin,hr=look.hair;
 if(!z)return Object.assign({},J,{sk,hr});
 return Object.assign({},J,{sk:look.skin,hr:look.hair,nohat:look.nohat,zbeard:look.zbeard});}
function getParts(look,z){
 const key=[z?'z':'s',look.jobObj?(look.ck||'cap'):'',look.g,look.job,look.si,look.hi,look.nohat?1:0].join('|');if(PARTS[key])return PARTS[key];
 const S=specFor(look,z),f=look.g==='f',R=mulberry32(7+look.job*13+(z?5:0));
 const mk=fn=>{const mb=Object.assign(new MB(),{auto:2});fn(mb);return mb.up(GLC)};
 return PARTS[key]={leg:mk(mb=>buildLeg(mb,S,z)),torso:mk(mb=>buildTorso(mb,S,f,z,R)),arm:mk(mb=>buildArm(mb,S,f,z)),head:mk(mb=>buildHead(mb,S,f,z,R))};}
function pickHd(mb,c,c2,band,L){const z0=.58;for(const s of[-1,1]){let py=0,pz=z0;for(let k=0;k<5;k++){const t=(k+1)/5,ny=s*L*t,nz=z0+.04-.15*t*t,w=.06*(1-t*.9),h=.05*(1-t*.7);mb.hexa([[-.06,Math.min(py,ny),pz-.05],[.06,Math.min(py,ny),pz-.05],[.06,Math.max(py,ny),pz-.05],[-.06,Math.max(py,ny),pz-.05],[-w,Math.min(py,ny),nz+.035],[w,Math.min(py,ny),nz+.035],[w,Math.max(py,ny),nz+.035],[-w,Math.max(py,ny),nz+.035]],k>2?c2:c);py=ny;pz=nz}}mb.box(-.05,-.06,z0-.05,.05,.06,z0+.07,c);mb.box(-.05,-.05,z0-.08,.05,.05,z0-.04,band)}
function buildCharMeshes(gl){
 GLC=gl;
 const mk=f=>{const mb=Object.assign(new MB(),{auto:1});f(mb);return mb.up(gl)};
 // tools: grip at origin, extends +z
 const wood=H('#7a5a38'),stone=H('#7c7b75'),iron=H('#9aa0a4');
 const tap=(mb,z0,z1,r0,r1,c)=>mb.hexa([[-r0,-r0,z0],[r0,-r0,z0],[r0,r0,z0],[-r0,r0,z0],[-r1,-r1,z1],[r1,-r1,z1],[r1,r1,z1],[-r1,r1,z1]],c);
 const rod=(mb,L,body,grip,rope,reel,gl,bob)=>{tap(mb,-.1,L,.024,.008,body);tap(mb,-.1,.34,.034,.03,grip);for(let k=0;k<4;k++)mb.box(-.036,-.036,.0+k*.07,.036,.036,.03+k*.07,rope);mb.box(-.05,-.036,.34,.05,.036,.4,grip);mb.box(.034,-.03,.16,.09,.03,.3,reel);mb.box(.09,-.012,.2,.12,.012,.26,gl);mb.box(.04,-.034,.2,.07,.034,.26,mulc(reel,.7));for(const z of[.62,.98,1.3,L-.05])mb.box(-.016,-.03,z,.016,.0,z+.025,gl);mb.box(-.012,-.012,L,.012,.012,L+.04,gl);mb.box(-.016,.0,.52,.016,.03,.58,bob)};
 MESH.tool={
  tabanca:mk(mb=>{const d=H('#2a2c30');mb.box(-.03,-.05,-.04,.03,.02,.2,d);mb.box(-.025,-.1,.0,.025,-.04,.06,H('#3a2a1c'));mb.box(-.02,.0,.2,.02,.03,.3,d)}),
  tahtaOlta:mk(mb=>rod(mb,1.6,H('#6a4a30'),H('#8a6a40'),H('#d6b985'),H('#c9a050'),H('#e0d6c0'),H('#c4302a'))),
  tasOlta:mk(mb=>{rod(mb,1.65,H('#6a4a2a'),H('#8a8f94'),H('#928e85'),H('#7c7b75'),H('#cfd4d8'),H('#c4302a'));mb.box(-.02,-.02,.9,.02,.02,.94,stone)}),
  celikOlta:mk(mb=>rod(mb,1.7,H('#6a7077'),H('#2d5680'),H('#4a82ae'),H('#c8a23a'),H('#e0e6ea'),H('#d2ab38'))),
  bicak:mk(mb=>{const hd=H('#1a150d'),bl=H('#e9dbdb'),bh=H('#fff0f0');mb.box(-.03,-.04,-.12,.03,.04,.12,hd);mb.box(-.036,-.07,.12,.036,.07,.16,H('#110f0c'));mb.box(-.016,-.05,.16,.016,.05,.46,bl);mb.box(-.016,-.04,.46,.016,.04,.54,bl);mb.box(-.016,-.02,.54,.016,.02,.6,bh);mb.box(-.018,.0,.17,.018,.05,.44,bh)}),
  demirOlta:mk(mb=>rod(mb,1.65,H('#3a3a40'),H('#585e65'),H('#858c94'),H('#6a7078'),H('#cfd4d8'),H('#c4302a'))),
  sopa:mk(mb=>{const w1=H('#8d6b47'),w2=H('#b79468'),w0=H('#64462e'),rp=H('#d6b985');tap(mb,-.08,.78,.026,.062,w1);tap(mb,.0,.62,.02,.05,w2);mb.box(-.05,-.05,.76,.05,.05,.8,w2);mb.box(-.03,-.03,.8,.03,.03,.81,w0);for(let k=0;k<4;k++)mb.box(-.034,-.034,-.06+k*.06,.034,.034,-.03+k*.06,k%2?H('#ad8a5a'):rp);mb.box(-.07,.0,.42,-.04,.03,.46,w0);mb.box(.04,-.02,.58,.07,.02,.62,w0)}),
  civili:mk(mb=>{mb.hexa([[-.03,-.03,-.08],[.03,-.03,-.08],[.03,.03,-.08],[-.03,.03,-.08],[-.07,-.07,.74],[.07,-.07,.74],[.07,.07,.74],[-.07,.07,.74]],mulc(wood,.85));mb.box(-.04,-.04,-.1,.04,.04,.08,H('#2a2a2a'));for(let k=0;k<3;k++){const z=.4+k*.12;for(const s of[-1,1]){mb.box(s*.05,-.012,z,s*.16,.012,z+.024,iron);mb.box(-.012,s*.05,z+.06,.012,s*.16,z+.084,iron)}}}),
  tasBalta:mk(mb=>{mb.box(-.03,-.03,-.08,.03,.03,.6,wood);mb.hexa([[-.03,-.2,.42],[.03,-.2,.42],[.03,-.2,.64],[-.03,-.2,.64],[-.04,.02,.44],[.04,.02,.44],[.04,.02,.62],[-.04,.02,.62]],stone);mb.box(-.045,-.045,.48,.045,.045,.58,H('#5a4a30'))}),
  tasKazma:mk(mb=>{mb.box(-.03,-.03,-.08,.03,.03,.62,wood);const st=H('#6c6b66'),st2=H('#8a8984');pickHd(mb,st,st2,H('#5a4a30'),.34)}),
  yanginBalta:mk(mb=>{mb.box(-.035,-.035,-.08,.035,.035,.7,H('#d8b03a'));mb.hexa([[-.014,-.28,.42],[.014,-.28,.42],[.014,-.28,.76],[-.014,-.28,.76],[-.028,.03,.48],[.028,.03,.48],[.028,.03,.7],[-.028,.03,.7]],H('#c4302a'));mb.box(-.015,.03,.55,.015,.16,.62,H('#9aa0a4'))}),
  balyoz:mk(mb=>{mb.box(-.035,-.035,-.1,.035,.035,.62,H('#4a3a2a'));mb.box(-.09,-.07,.5,.09,.07,.72,iron)}),
  cop:mk(mb=>{const bk=H('#17181b'),gd=H('#d8b03a');mb.box(-.032,-.032,-.1,.032,.032,.74,bk);mb.box(-.042,-.042,0,.042,.042,.06,gd);mb.box(-.042,-.042,.62,.042,.042,.68,gd);mb.box(-.052,-.052,.74,.052,.052,.8,H('#a02020'));mb.box(-.07,-.012,.18,0,.012,.24,bk)}),
  demirBalta:mk(mb=>{mb.box(-.035,-.035,-.08,.035,.035,.66,H('#4a3a2a'));mb.hexa([[-.012,-.26,.4],[.012,-.26,.4],[.012,-.26,.72],[-.012,-.26,.72],[-.025,.03,.46],[.025,.03,.46],[.025,.03,.66],[-.025,.03,.66]],iron)}),
  demirKazma:mk(mb=>{mb.box(-.035,-.035,-.08,.035,.035,.66,H('#4a3a2a'));pickHd(mb,H('#7a8086'),H('#c4cad0'),H('#2a2c30'),.38)}),
  zipkinAtici:mk(mb=>{const br=H('#b08a3a'),cu=H('#a8582e'),dk=H('#2e2f33');mb.box(-.035,-.05,-.12,.035,.03,.78,wood);mb.box(-.02,.03,.1,.02,.06,.8,dk);mb.box(-.3,-.02,.62,.3,.03,.66,br);mb.box(-.3,-.03,.6,-.26,.04,.7,cu);mb.box(.26,-.03,.6,.3,.04,.7,cu);mb.box(-.045,-.06,.18,.045,.0,.3,br);mb.box(-.05,.0,.22,.05,.07,.28,cu);mb.box(-.008,.05,.4,.008,.075,.98,H('#c8ccd0'))}),
  civiAtar:mk(mb=>{const st=H('#8aa0b0'),cu=H('#b0703a'),dk=H('#2e2f33'),br=H('#b08a3a');mb.box(-.07,-.06,-.1,.07,.14,.3,st);mb.box(-.075,.12,-.1,.075,.16,.3,H('#b8c8d4'));mb.box(-.03,-.02,.3,.03,.05,.72,cu);mb.box(-.036,-.026,.66,.036,.056,.78,dk);mb.box(-.02,-.1,-.08,.02,-.06,.04,H('#3a2a1c'));mb.box(-.05,.14,.0,.05,.2,.08,br)}),
  alevAtar:mk(mb=>{const cu=H('#b8683a'),cl=H('#e0a468'),br=H('#b08a3a'),dk=H('#2e2f33');mb.box(-.08,-.08,-.14,.08,.16,.24,cu);mb.box(-.085,.13,-.14,.085,.17,.24,cl);mb.box(-.03,.16,-.02,.03,.24,.08,br);mb.box(-.03,-.02,.24,.03,.05,.8,br);mb.box(-.04,-.03,.76,.04,.06,.86,dk);mb.box(-.012,.0,.84,.012,.03,.9,H('#f0a030'))}),
  mizrak:mk(mb=>{mb.box(-.03,-.03,-.45,.03,.03,1.2,wood);mb.box(-.035,-.035,-.45,.035,.035,-.3,H('#3a2a1c'));mb.hexa([[-.04,-.012,1.16],[.04,-.012,1.16],[.04,.012,1.16],[-.04,.012,1.16],[-.004,-.004,1.52],[.004,-.004,1.52],[.004,.004,1.52],[-.004,.004,1.52]],stone);mb.box(-.045,-.045,1.1,.045,.045,1.16,H('#5a4a30'))}),
  levye:mk(mb=>{const c=H('#858c94'),c2=H('#bcc2c6'),c0=H('#585e65'),rs=H('#a05634');tap(mb,-.1,.66,.026,.026,c);mb.box(-.026,-.026,-.1,-.008,.0,.66,c2);mb.box(-.04,-.014,-.2,.04,.014,-.08,c2);mb.box(-.04,-.014,-.2,.04,.0,-.19,c0);mb.box(-.026,-.026,.62,.026,.05,.72,c);mb.box(-.026,.03,.66,.026,.13,.74,c);mb.box(-.026,.09,.5,-.004,.13,.7,c);mb.box(.004,.09,.5,.026,.13,.7,c);mb.box(-.026,.09,.5,-.004,.11,.54,c2);mb.box(.004,.09,.5,.026,.11,.54,c2);for(const z of[.1,.3,.46])mb.box(.01,-.028,z,.04,.0,z+.04,rs);mb.box(-.03,-.03,.2,.0,.0,.24,rs)}),
  beysbol:mk(mb=>{const c=H('#5c3522');mb.hexa([[-.025,-.025,-.08],[.025,-.025,-.08],[.025,.025,-.08],[-.025,.025,-.08],[-.055,-.055,.74],[.055,-.055,.74],[.055,.055,.74],[-.055,.055,.74]],c);mb.box(-.03,-.03,-.1,.03,.03,.1,H('#2a2a2a'))})
 };
MESH.torch=mk(mb=>{mb.box(-.03,-.03,-.12,.03,.03,.5,wood);mb.box(-.045,-.045,.42,.045,.045,.62,H('#2e2218'))});MESH.torchF=mk(mb=>{mb.box(-.055,-.055,.6,.055,.055,.72,H('#ff7a1e'));mb.box(-.035,-.035,.7,.035,.035,.84,H('#ffb43a'));mb.box(-.016,-.016,.82,.016,.016,.92,H('#ffe08a'))});
MESH.book=mk(mb=>{const cv=H('#5a3a22'),pg=H('#efe6cc'),ln=H('#8a8068');
  mb.box(-.27,-.19,.02,.27,.19,.05,cv);mb.box(-.014,-.2,-.03,.014,.2,.05,H('#3a2414'));
  mb.box(-.255,-.175,-.012,-.016,.175,.022,pg);mb.box(.016,-.175,-.012,.255,.175,.022,pg);
  for(let k=0;k<7;k++){const y=-.13+k*.04;mb.box(-.225,y,-.016,-.05,y+.011,-.011,ln);mb.box(.05,y,-.016,.225,y+.011,-.011,ln)}
  mb.box(.02,-.215,-.02,.045,-.09,-.011,H('#b03a2a'));
  mb.box(-.27,-.19,.05,.27,.19,.056,H('#7a5030'));mb.box(-.014,-.2,.05,.014,.2,.062,H('#3a2414'));mb.box(-.11,-.06,.056,.11,.09,.064,H('#e6d8b4'));mb.box(-.08,.0,.064,.08,.014,.068,H('#6a5a3a'));mb.box(-.08,.04,.064,.04,.054,.068,H('#6a5a3a'));
  for(const sx of[-1,1])for(const sy of[-1,1])mb.box(sx*.23-.04,sy*.15-.04,.056,sx*.23+.04,sy*.15+.04,.066,H('#2e1c10'))});
  {const mc=fn=>{const mb=Object.assign(new MB(),{auto:1});fn(mb);return mb.up(gl)},K=(h)=>C(h);
   MESH.gK=[null,mc(mb=>{mb.cbox(0,.27,0,.31,.14,.31,K('#4a5a48'));mb.cbox(0,.2,0,.32,.07,.32,K('#3a4838'));mb.cbox(0,.37,0,.07,.07,.07,K('#6a7c64'));mb.cbox(0,.29,.13,.1,.04,.05,K('#6a7c64'))}),
    mc(mb=>{mb.cbox(0,.22,-.01,.34,.4,.35,K('#5a6068'));mb.cbox(0,.4,0,.3,.06,.3,K('#8a929a'));mb.cbox(0,.2,.18,.27,.11,.03,K('#1c2530'));mb.cbox(.06,.22,.195,.1,.03,.01,K('#7cb0d0'));mb.cbox(0,.05,.1,.3,.1,.22,K('#3e4348'))}),
    mc(mb=>{mb.cbox(0,.29,0,.34,.2,.34,K('#8a929a'));mb.cbox(0,.2,0,.36,.05,.36,K('#5a6068'));mb.cbox(0,.4,0,.05,.05,.32,K('#6a727a'));mb.cbox(0,.16,.18,.045,.17,.03,K('#6a727a'));mb.cbox(0,.33,.17,.14,.06,.02,K('#c4cad0'))})];
   MESH.gT=[null,mc(mb=>{tapb(mb,0,.86,0,.475,.295,.555,.335,.62,K('#9a9a88'),{ao:.85});mb.cbox(0,1.46,0,.2,.05,.3,K('#5e5e50'));mb.cbox(.1,1.1,.17,.09,.13,.01,K('#d8a878'));mb.cbox(-.12,1.28,.17,.05,.05,.01,K('#7a7a6a'));mb.cbox(.05,.92,.17,.14,.1,.01,K('#7a7a6a'))}),
    mc(mb=>{tapb(mb,0,.86,0,.48,.3,.56,.34,.62,K('#6a4426'),{ao:.85});mb.cbox(0,1.2,.16,.025,.62,.03,K('#2a1a0e'));mb.cbox(0,1.46,0,.22,.06,.32,K('#8a5a32'));for(const y of[1.05,1.22,1.38])mb.cbox(.05,y,.175,.03,.03,.01,K('#c4883a'));mb.cbox(0,.9,0,.5,.07,.32,K('#4e3119'))}),
    mc(mb=>{tapb(mb,0,.86,0,.48,.3,.56,.34,.62,K('#2e3a2a'),{ao:.85});for(const s of[-1,1]){mb.cbox(s*.11,1.3,.17,.16,.16,.03,K('#4a5a40'));mb.cbox(s*.11,1.08,.17,.16,.14,.03,K('#4a5a40'));mb.cbox(s*.14,1.47,0,.1,.04,.3,K('#c4cad0'))}mb.cbox(0,.9,.0,.5,.06,.32,K('#8a929a'));mb.cbox(0,1.2,.175,.02,.6,.02,K('#222c1f'))})];
   MESH.gE=[null,mc(mb=>{mb.cbox(0,-.79,0,.14,.18,.14,K('#d8cdb0'));mb.cbox(0,-.76,0,.15,.03,.15,K('#b8ad92'));mb.cbox(0,-.82,0,.15,.03,.15,K('#b8ad92'));mb.cbox(0,-.7,0,.155,.07,.155,K('#c4b998'))}),
    mc(mb=>{mb.cbox(0,-.79,0,.14,.18,.14,K('#8a5a32'));mb.cbox(0,-.69,0,.16,.09,.16,K('#6a4426'));mb.cbox(0,-.76,.075,.1,.04,.01,K('#9a6a3a'))}),
    mc(mb=>{mb.cbox(0,-.79,0,.145,.19,.145,K('#5a6a3e'));mb.cbox(0,-.68,0,.165,.1,.165,K('#3e4a2a'));mb.cbox(0,-.74,.078,.11,.04,.012,K('#8a929a'));mb.cbox(0,-.84,.075,.1,.03,.012,K('#2e3624'))})];
   MESH.gC=[null,
    mc(mb=>{mb.cbox(0,.9,0,.52,.06,.34,K('#3a2a1a'));mb.cbox(0,.9,.2,.26,.15,.1,K('#8a6a40'));mb.cbox(0,.93,.255,.2,.04,.02,K('#6a4a2a'));mb.cbox(0,.9,.255,.05,.05,.02,K('#c4883a'))}),
    mc(mb=>{mb.cbox(0,1.16,-.4,.36,.46,.2,K('#4a5a3a'));mb.cbox(0,1.4,-.4,.3,.08,.18,K('#6a4a2a'));mb.cbox(0,1.1,-.52,.26,.2,.06,K('#5a6a48'));mb.cbox(0,1.08,-.555,.05,.05,.02,K('#c4883a'));for(const s of[-1,1])mb.cbox(s*.14,1.2,-.2,.05,.46,.3,K('#2a3220'))}),
    mc(mb=>{mb.cbox(0,1.2,-.44,.44,.58,.26,K('#3a4a30'));mb.cbox(0,1.5,-.44,.4,.1,.24,K('#7a5a3a'));mb.cbox(0,1.62,-.44,.46,.12,.12,K('#8a8a70'));for(const s of[-1,1]){mb.cbox(s*.26,1.04,-.44,.1,.24,.2,K('#2e3a26'));mb.cbox(s*.15,1.22,-.2,.05,.52,.3,K('#2a3220'))}mb.cbox(0,1.12,-.585,.18,.22,.04,K('#4a5a3a'));mb.cbox(0,1.0,-.605,.08,.04,.02,K('#c8ced2'))})];
   MESH.gP=[null,mc(mb=>{tapb(mb,0,-.7,0,.17,.185,.215,.235,.7,K('#7a7260'));mb.cbox(.04,-.35,.115,.06,.1,.01,K('#d8a878'));mb.cbox(-.03,-.55,.1,.05,.04,.01,K('#5e5748'))}),
    mc(mb=>{tapb(mb,0,-.7,0,.17,.185,.215,.235,.7,K('#5c6a48'));mb.cbox(0,-.34,.12,.14,.12,.03,K('#6e7e56'));mb.cbox(0,-.34,.125,.15,.012,.03,K('#44502f'))}),
    mc(mb=>{tapb(mb,0,-.7,0,.17,.185,.215,.235,.7,K('#6a4426'));mb.cbox(0,-.46,.12,.15,.13,.04,K('#8a8f94'));mb.cbox(0,-.46,.14,.1,.02,.01,K('#c4cad0'));mb.cbox(0,-.05,0,.22,.06,.24,K('#c4883a'))})];
   MESH.gB=[null,mc(mb=>{mb.cbox(0,-.78,.01,.19,.22,.24,K('#d8cdb0'));mb.cbox(0,-.74,.01,.2,.02,.25,K('#b8ad92'));mb.cbox(0,-.82,.01,.2,.02,.25,K('#b8ad92'));mb.cbox(0,-.9,.05,.2,.06,.33,K('#7a5a38'));mb.cbox(0,-.8,.06,.19,.14,.3,K('#d8cdb0'))}),
    mc(mb=>{mb.cbox(0,-.7,.01,.2,.36,.24,K('#3a7a3c'));mb.cbox(0,-.54,0,.2,.05,.24,K('#5aa05c'));mb.cbox(0,-.9,.05,.205,.06,.34,K('#1c3a1e'));mb.cbox(0,-.8,.06,.2,.15,.3,K('#3a7a3c'))}),
    mc(mb=>{mb.cbox(0,-.7,.01,.2,.36,.24,K('#2e3238'));mb.cbox(0,-.54,0,.2,.04,.245,K('#454a52'));mb.cbox(0,-.9,.05,.205,.06,.34,K('#14161a'));mb.cbox(0,-.8,.06,.2,.15,.3,K('#2e3238'));mb.cbox(0,-.72,.125,.11,.22,.01,K('#8a929a'))})]}
  MESH.shadow=mk(mb=>{const s=16;for(let k=0;k<s;k++){const a=k/s*6.2832,b=(k+1)/s*6.2832;mb.quad([0,.015,0],[Math.cos(a)*.4,.015,Math.sin(a)*.4],[Math.cos(b)*.4,.015,Math.sin(b)*.4],[Math.cos(b)*.4,.015,Math.sin(b)*.4],[0,0,0],[0,0,0],[0,0,0],[0,0,0],[0,-1,0])}});
}
// look: {g:'m'|'f', job, skin:[rgb], hair:[rgb], si, hi}   zombie: same fields, job = clothing variant
function drawChar(c,look,o){
 const f=look.g==='f',z=!!o.zombie,yaw=Math.atan2(c.fx,c.fz),P=getParts(look,z);
 const s=SC*(f?.95:1)*(c.sc||1),cr=o.crouch|0,base=chain(m4.T(c.x,c.y||0,c.z),m4.Ry(yaw),m4.S(s,s,s));
 const CR=[null,{dy:-.46,lean:.22,ls:.55,lg:-1.05,arm:-.85,hx:0},{dy:-.13,lean:.62,ls:.9,lg:-.3,arm:-.55,hx:0},{dy:-.34,lean:1.2,ls:.66,lg:-.55,arm:-1.45,hx:0}][cr]||{dy:0,lean:0,ls:1,lg:0,arm:0};
 const mv=o.move||0,sw=Math.sin(c.walk||0)*.65*mv*(cr?.95:1),bob=Math.abs(Math.cos(c.walk||0))*.04*mv,fl=o.flash||0;
 const sm=!!o.swim&&!z,bb=sm?chain(base,m4.T(0,.9,0),m4.Rx(1.1),m4.T(0,-.9,0)):cr?chain(base,m4.T(0,.88+CR.dy,0),m4.Rx(CR.lean),m4.T(0,-.88,0)):base;
 const GR_=o.gear;for(const sx of[-1,1]){const lgm=chain(sm?bb:base,m4.T(sx*.13,.88+(cr?CR.dy*.45:0),0),m4.Rx(cr?CR.lg+sx*sw*(z?.7:1):sx*sw*(z?.7:1)),cr?m4.S(1,CR.ls,1):m4.S(1,1,1));E.draw(P.leg,lgm,WHITE,0,1,fl);if(GR_){if(GR_[2])E.draw(MESH.gP[GR_[2]],lgm,WHITE,0,1,fl);if(GR_[3])E.draw(MESH.gB[GR_[3]],lgm,WHITE,0,1,fl)}}
 {const tm_=chain(bb,m4.T(0,bob,0));E.draw(P.torso,tm_,WHITE,0,1,fl);if(o.gear&&o.gear[4])E.draw(MESH.gT[o.gear[4]],tm_,WHITE,0,1,fl);if(o.gear&&o.gear[5])E.draw(MESH.gC[o.gear[5]],tm_,WHITE,0,1,fl)}
 let la,ra;
 if(sm){const k=(c.walk||0)*.8;la=-2.5+Math.sin(k)*1.1;ra=o.atk!=null?o.atk:-2.5-Math.sin(k)*1.1}
 else if(o.rope&&!z){la=-2.85;ra=-2.95}
 else if(o.book&&!z){la=-1.2;ra=-1.2}
 else if(z){la=-1.45+Math.sin((c.walk||0)*.7)*.12;ra=-1.35-Math.sin((c.walk||0)*.7)*.12}
 else if(cr){la=CR.arm-sw*.4;ra=o.atk!=null?o.atk:(CR.arm+sw*.4)}
 else{la=o.torch?-.85:-sw*.8;ra=o.atk!=null?o.atk:(o.tool&&o.tool!=='el'?-.45:sw*.8)}
 const sx=f?.29:.32;
 const BK=!!o.book&&!z&&!sm&&!cr,lm=chain(bb,m4.T(-sx,1.44+bob,0),m4.Rx(la),m4.Rz(BK?.3:-.1)),rm=chain(bb,m4.T(sx,1.44+bob,0),m4.Ry(o.atkY||0),m4.Rx(ra),m4.Rz(BK?-.3:o.atk!=null?.05+(o.atkZ||0):.1));
 E.draw(P.arm,lm,WHITE,0,1,fl);E.draw(P.arm,rm,WHITE,0,1,fl);if(GR_&&GR_[1]){E.draw(MESH.gE[GR_[1]],lm,WHITE,0,1,fl);E.draw(MESH.gE[GR_[1]],rm,WHITE,0,1,fl)}
 if(BK)E.draw(MESH.book,chain(bb,m4.T(0,1.2+bob,.62),m4.Ry(o.bookY||0),m4.Rx(.2),m4.S(1.25/s,1.25/s,1.25/s)),WHITE,0,1,fl);
 if(o.torch&&!BK&&!z&&MESH.torch){const tq=chain(lm,m4.T(0,-.74,0),m4.Rx(-.55),m4.S(1/s,1/s,1/s));E.draw(MESH.torch,tq,WHITE,0,1,fl);E.draw(MESH.torchF,chain(tq,m4.S(1,1,1+Math.sin((window.__tt||0)*14)*.12)),WHITE,1,1,0)}
 if(!BK&&o.tool&&MESH.tool[o.tool]){const tm=chain(rm,m4.T(0,-.76,0),m4.Rx(o.gunA||0),m4.S(1/s,1/s,1/s));if(/Olta/.test(o.tool))window.RODM=tm;E.draw(MESH.tool[o.tool],tm,WHITE,0,1,fl)}
 {const hm_=chain(bb,m4.T(0,1.5+bob,0),m4.Rx(z?.35:sm?-.9:cr?-CR.lean*.55:0));E.draw(P.head,hm_,WHITE,0,1,fl);if(GR_&&GR_[0])E.draw(MESH.gK[GR_[0]],hm_,WHITE,0,1,fl)}
}

// ===== Dogs: 5 breeds, 3 tones. faces +z, ground y=0 =====
const DOGB=[
 {n:'Sokak köpeği',b:'#bc8a44',l:'#d8a860',d:'#8a622c',ear:'flop',tail:'curl',sz:1,w:.11},
 {n:'Siyah-beyaz',b:'#2c2c30',l:'#e8e6e0',d:'#1a1a1e',ear:'semi',tail:'long',sz:1,w:.1,white:1},
 {n:'Kangal',b:'#c9a870',l:'#dcc490',d:'#2e2a26',ear:'flop',tail:'curl',sz:1.2,w:.14,mask:1},
 {n:'Kurt tipi',b:'#7c7e82',l:'#b4b6ba',d:'#4a4c50',ear:'up',tail:'bush',sz:1.12,w:.11},
 {n:'Tüylü ufaklık',b:'#6a4528',l:'#d8c098',d:'#463018',ear:'semi',tail:'upbush',sz:.78,w:.12,fluff:1}
];
const DOGT=[.88,1,1.12],DOGM={};
function getDogMesh(type,tone){
 const key=type*3+tone;if(DOGM[key])return DOGM[key];
 const B=DOGB[type],f=DOGT[tone],c=h=>mulc(H(h),f),b=c(B.b),l=mulc(H(B.l),Math.min(1.05,f)),d=c(B.d),nose=H('#141414'),w=B.w,fl=B.fluff?.025:0;
 const mk=fn=>{const mb=Object.assign(new MB(),{auto:2});fn(mb);return mb.up(GLC)};
 const bodyC=b,chestC=B.white?l:b,maskC=B.mask?d:l;
 const M={};
 M.body=mk(mb=>{mb.box(-w-fl,.3,-.27,w+fl,.52+fl,.25,bodyC);mb.box(-w+.01,.3,.1,w-.01,.5,.26,chestC);mb.box(-w+.02,.28,-.2,w-.02,.32,.18,l);
  if(B.fluff||B.ear==='up'){mb.box(-w-fl-.01,.46,.0,w+fl+.01,.56,.2,mulc(b,1.08))}
  mb.box(-.04,.44,.18,.04,.64,.3,bodyC);
  if(B.white)mb.box(-w-.002,.36,-.1,w+.002,.5,.0,l)});
 M.head=mk(mb=>{const hw=.085+fl;
  mb.box(-hw,.46,.2,hw,.66,.4,bodyC);
  mb.box(-.055,.46,.4,.055,.57,.54,maskC);
  mb.box(-.058,.55,.4,.058,.58,.43,maskC);
  mb.box(-.03,.54,.53,.03,.59,.56,nose);
  mb.box(-hw-.002,.58,.33,-hw+.03,.62,.36,H('#0c0c0c'));mb.box(hw-.03,.58,.33,hw+.002,.62,.36,H('#0c0c0c'));
  if(B.mask){mb.box(-hw-.002,.6,.28,hw+.002,.64,.34,d)}
  if(B.white){mb.box(-.02,.56,.38,.02,.66,.4,l)}
  const e=B.ear;
  if(e==='flop'){mb.box(-hw-.03,.5,.24,-hw+.01,.66,.32,B.mask?d:mulc(b,.75));mb.box(hw-.01,.5,.24,hw+.03,.66,.32,B.mask?d:mulc(b,.75))}
  else if(e==='up'){mb.hexa([[-hw+.005,.66,.24],[-.02,.66,.24],[-.02,.66,.32],[-hw+.005,.66,.32],[-hw+.03,.8,.27],[-.035,.8,.27],[-.035,.8,.3],[-hw+.03,.8,.3]],bodyC);mb.hexa([[.02,.66,.24],[hw-.005,.66,.24],[hw-.005,.66,.32],[.02,.66,.32],[.035,.8,.27],[hw-.03,.8,.27],[hw-.03,.8,.3],[.035,.8,.3]],bodyC)}
  else{mb.box(-hw-.015,.6,.25,-.02,.74,.31,B.white?d:mulc(b,.8));mb.box(.02,.6,.25,hw+.015,.74,.31,B.white?d:mulc(b,.8))}
 });
 M.tail=mk(mb=>{const t=B.tail;
  if(t==='long'){mb.box(-.02,-.04,-.22,.02,.04,0,bodyC);mb.box(-.02,-.08,-.34,.02,-.02,-.2,l)}
  else if(t==='curl'){mb.box(-.025,-.02,-.12,.025,.04,0,bodyC);mb.box(-.025,.0,-.2,.025,.14,-.1,bodyC)}
  else if(t==='bush'){mb.box(-.045,-.1,-.3,.045,.04,0,bodyC);mb.box(-.04,-.14,-.34,.04,-.04,-.24,mulc(b,.7))}
  else{mb.box(-.05,-.02,-.1,.05,.18,0,bodyC);mb.box(-.05,.14,-.14,.05,.2,-.04,l)}
 });
 M.leg=mk(mb=>{const lw=B.sz>1.1?.045:.035;mb.box(-lw,-.32,-lw,lw,0,lw,B.white?l:mulc(b,.92));mb.box(-lw-.005,-.32,-lw,lw+.005,-.26,lw+.012,l)});
 return DOGM[key]=M;
}
function drawDog(d,fl){
 const B=DOGB[d.type],M=getDogMesh(d.type,d.tone),s=B.sz*.95,yaw=Math.atan2(d.fx,d.fz),mv=d.mv||0,lie=d.lie;
 const sw=Math.sin(d.walk||0)*.75*mv,bob=lie?-.2:Math.abs(Math.cos(d.walk||0))*.03*mv;
 const base=chain(m4.T(d.x,d.y||0,d.z),m4.Ry(yaw),m4.S(s,s,s));
 const tl=Math.sin((d.t||0)*(d.wag||5))*(d.wag?.55:.12);
 E.draw(M.body,chain(base,m4.T(0,bob,0)),WHITE,0,1,fl);
 E.draw(M.head,chain(base,m4.T(0,bob+(lie?-.02:0),0),m4.Rx(lie?.5:d.sniff?.35:0)),WHITE,0,1,fl);
 E.draw(M.tail,chain(base,m4.T(0,.44+bob,-.26),m4.Ry(tl),m4.Rx(lie?.2:d.scared?-.9:0)),WHITE,0,1,fl);
 const lp=[[-.07,.2,sw],[.07,.2,-sw],[-.07,-.19,-sw],[.07,-.19,sw]];
 for(const [x,z,a] of lp){if(lie)E.draw(M.leg,chain(base,m4.T(x,.1,z>0?.2:-.2),m4.Rx(z>0?-1.5:1.5)),WHITE,0,1,fl);else E.draw(M.leg,chain(base,m4.T(x,.32+bob,z),m4.Rx(a)),WHITE,0,1,fl)}
}
// ikmal / gizli sandık
let DROPM=null;
function getDropMesh(){if(DROPM)return DROPM;const mk=fn=>{const mb=Object.assign(new MB(),{auto:1});fn(mb);return mb.up(GLC)};
 DROPM={ikmal:mk(mb=>{const g=H('#4f5a34'),d=H('#353d22'),w=H('#e6e2d2');mb.box(-.45,0,-.32,.45,.55,.32,g);mb.box(-.47,.5,-.34,.47,.6,.34,d);mb.box(-.47,0,-.34,-.4,.6,.34,d);mb.box(.4,0,-.34,.47,.6,.34,d);mb.box(-.12,.18,.322,.12,.42,.33,w);mb.box(-.04,.22,.33,.04,.38,.335,H('#c0392b'));mb.box(-.14,.26,.33,.14,.34,.335,H('#c0392b'))}),
  gizli:mk(mb=>{const c=H('#6a4a2c'),d=H('#3e2a18'),m=H('#b89a52');mb.box(-.4,0,-.28,.4,.42,.28,c);mb.box(-.42,.38,-.3,.42,.5,.3,d);mb.box(-.06,.22,.28,.06,.36,.31,m)}),
  kamp:mk(mb=>{const c=H('#7a6040'),b=H('#2a5a7a');mb.box(-.4,0,-.28,.4,.42,.28,c);mb.box(-.42,.4,-.3,.42,.46,.3,b);mb.box(-.42,.2,-.3,.42,.26,.3,b)})};return DROPM}
// ===== Tavuk + kümes =====
const HENC=[['#efe9dc','#cfc6b2'],['#b07040','#86522c'],['#3a3634','#24201e']],HENM={};
function getHenMesh(c){if(HENM[c])return HENM[c];const mk=fn=>{const mb=Object.assign(new MB(),{auto:2});fn(mb);return mb.up(GLC)};const b=H(HENC[c][0]),d=H(HENC[c][1]),r=H('#d0342a'),y=H('#e8b43a');
 return HENM[c]={body:mk(mb=>{mb.box(-.09,.12,-.13,.09,.28,.1,b);mb.box(-.1,.15,-.1,-.085,.26,.06,d);mb.box(.085,.15,-.1,.1,.26,.06,d);mb.box(-.06,.22,-.2,.06,.36,-.11,d)}),
  head:mk(mb=>{mb.box(-.05,.26,.06,.05,.38,.15,b);mb.box(-.015,.37,.07,.015,.42,.14,r);mb.box(-.02,.31,.15,.02,.34,.2,y);mb.box(-.015,.27,.13,.015,.3,.16,r);mb.box(-.052,.33,.11,-.048,.35,.13,H('#111'));mb.box(.048,.33,.11,.052,.35,.13,H('#111'))}),
  leg:mk(mb=>{mb.box(-.012,-.12,-.012,.012,0,.012,y);mb.box(-.025,-.12,-.01,.025,-.11,.04,y)})}}
function drawHen(h){const M=getHenMesh(h.c),base=chain(m4.T(h.x,0,h.z),m4.Ry(Math.atan2(h.fx,h.fz)));const bob=h.mv?Math.abs(Math.sin(h.walk))*.02:0,pk=h.peck>0?Math.sin(h.peck*14)*.35+.4:0;
 E.draw(M.body,chain(base,m4.T(0,bob,0)));E.draw(M.head,chain(base,m4.T(0,.28+bob,.06),m4.Rx(pk),m4.T(0,-.28,-.06)));
 const sw=h.mv?Math.sin(h.walk)*.6:0;E.draw(M.leg,chain(base,m4.T(-.04,.12,0),m4.Rx(sw)));E.draw(M.leg,chain(base,m4.T(.04,.12,0),m4.Rx(-sw)))}
// ===== Av hayvanları: tavşan, geyik, yaban domuzu (yüz +z yönüne bakar; bacaklar kalçadan sallanır) =====
const ANM={};
function getAnimMesh(sp){if(ANM[sp])return ANM[sp];const mk=fn=>{const mb=Object.assign(new MB(),{auto:2});fn(mb);return mb.up(GLC)};let o;
 if(sp==='tavsan'){const b=H('#b8a080'),w=H('#efe9dc'),d=H('#6a5a44'),k=H('#1c1814'),p=H('#e0a0a0');
  o={hy:.11,legs:[[-.07,-.1,1],[.07,-.1,-1],[-.06,.1,-1],[.06,.1,1]],
   body:mk(mb=>{mb.box(-.1,.11,-.17,.1,.3,.13,b);mb.box(-.05,.13,-.22,.05,.22,-.16,w)}),
   head:mk(mb=>{mb.box(-.07,.2,.1,.07,.34,.22,b);mb.box(-.055,.33,.1,-.02,.52,.14,b);mb.box(.02,.33,.1,.055,.52,.14,b);mb.box(-.045,.34,.105,-.03,.48,.135,p);mb.box(.03,.34,.105,.045,.48,.135,p);mb.box(-.062,.27,.215,-.045,.29,.225,k);mb.box(.045,.27,.215,.062,.29,.225,k)}),
   leg:mk(mb=>{mb.box(-.025,-.11,-.03,.025,0,.07,d)})}}
 else if(sp==='geyik'){const b=H('#9a6a3c'),w=H('#d8c8a8'),d=H('#4a3020'),k=H('#1c1814'),a=H('#c8b890');
  o={hy:.66,legs:[[-.11,-.34,1],[.11,-.34,-1],[-.11,.34,-1],[.11,.34,1]],
   body:mk(mb=>{mb.box(-.17,.62,-.46,.17,1.0,.44,b);mb.box(-.14,.64,-.44,.14,.72,.4,w);mb.box(-.06,.95,.38,.06,1.35,.55,b);mb.box(-.05,.78,-.5,.05,.9,-.44,w)}),
   head:mk(mb=>{mb.box(-.09,1.25,.46,.09,1.45,.74,b);mb.box(-.05,1.28,.72,.05,1.38,.8,d);mb.box(-.095,1.4,.5,-.075,1.5,.56,b);mb.box(.075,1.4,.5,.095,1.5,.56,b);mb.box(-.11,1.37,.55,-.09,1.4,.58,k);mb.box(.09,1.37,.55,.11,1.4,.58,k);
    mb.box(-.07,1.45,.5,-.05,1.78,.52,a);mb.box(.05,1.45,.5,.07,1.78,.52,a);mb.box(-.14,1.6,.5,-.07,1.62,.52,a);mb.box(.07,1.6,.5,.14,1.62,.52,a)}),
   leg:mk(mb=>{mb.box(-.035,-.66,-.035,.035,0,.035,d);mb.box(-.04,-.66,-.04,.04,-.6,.05,k)})}}
 else{const b=H('#4a3a30'),d=H('#2a1e18'),w=H('#e8e0cc'),k=H('#1c1814'),n=H('#6a5048');
  o={hy:.32,legs:[[-.16,-.34,1],[.16,-.34,-1],[-.16,.3,-1],[.16,.3,1]],
   body:mk(mb=>{mb.box(-.28,.32,-.5,.28,.78,.5,b);mb.box(-.2,.72,-.35,.2,.84,.35,d);mb.box(-.05,.4,-.56,.05,.5,-.5,d)}),
   head:mk(mb=>{mb.box(-.2,.34,.46,.2,.72,.82,b);mb.box(-.13,.36,.8,.13,.56,.98,n);mb.box(-.19,.46,.78,-.15,.52,.9,w);mb.box(.15,.46,.78,.19,.52,.9,w);mb.box(-.2,.68,.5,-.12,.82,.58,d);mb.box(.12,.68,.5,.2,.82,.58,d);mb.box(-.19,.6,.74,-.14,.64,.78,k);mb.box(.14,.6,.74,.19,.64,.78,k)}),
   leg:mk(mb=>{mb.box(-.05,-.33,-.05,.05,0,.05,d)})}}
 return ANM[sp]=o}
function drawAnimal(a){const M=getAnimMesh(a.sp),base=chain(m4.T(a.x,0,a.z),m4.Ry(Math.atan2(a.fx,a.fz)));const bob=a.mv?Math.abs(Math.sin(a.walk))*.03:0,sw=a.mv?Math.sin(a.walk)*.7:0,pk=a.peck>0?Math.sin(a.peck*12)*.3+.3:0;
 E.draw(M.body,chain(base,m4.T(0,bob,0)));E.draw(M.head,chain(base,m4.T(0,bob+M.hy+.2,.3),m4.Rx(pk),m4.T(0,-M.hy-.2,-.3)));
 for(const [x,z,ph] of M.legs)E.draw(M.leg,chain(base,m4.T(x,M.hy,z),m4.Rx(sw*ph)))}
let COOPM=null;function getCoopMesh(){if(COOPM)return COOPM;const mb=Object.assign(new MB(),{auto:1}),w=H('#9a6e44'),d=H('#6e4c2c'),r=H('#a8402e');
 mb.box(-.6,0,-.45,.6,.75,.45,w);for(const x of[-.3,0,.3])mb.box(x-.02,0,.45,x+.02,.75,.47,d);mb.box(-.14,0,.45,.14,.36,.48,H('#2c2018'));
 mb.hexa([[-.7,.75,-.55],[.7,.75,-.55],[.7,.75,0],[-.7,.75,0],[-.7,1.05,0],[.7,1.05,0],[.7,1.05,.0],[-.7,1.05,0]],r);
 mb.hexa([[-.7,.75,0],[.7,.75,0],[.7,.75,.55],[-.7,.75,.55],[-.7,1.05,0],[.7,1.05,0],[.7,1.05,0],[-.7,1.05,0]],mulc(r,.8));
 mb.box(.05,0,.47,.12,.04,.9,d);for(let i=0;i<4;i++)mb.box(.04,.04,.52+i*.1,.13,.05,.54+i*.1,mulc(d,.8));return COOPM=mb.up(GLC)}
