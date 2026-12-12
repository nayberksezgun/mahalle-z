// ===== Mahalle Z audio: procedural WebAudio (music, ambience, sfx) =====
(function(){
let fireB=0,ctx=null,master,musB,ambB,sfxB,noiseBuf,on=true,fireG,windG,cricG,droneG,tensG,hbT=0,stingT=18,birdT=0,stepD=0,fireT=0;
const R=Math.random;
function init(){
 if(ctx){if(ctx.state==='suspended')ctx.resume();return}
 const AC=window.AudioContext||window.webkitAudioContext;if(!AC)return;
 try{ctx=new AC()}catch(e){return}
 master=ctx.createGain();master.gain.value=on?(cfgS?cfgS.vol:.85):0;master.connect(ctx.destination);
 musB=ctx.createGain();musB.gain.value=cfgS&&!cfgS.mus?0:.5*(cfgS&&cfgS.mvol!=null?cfgS.mvol:.7)/.7;musB.connect(master);
 ambB=ctx.createGain();ambB.gain.value=cfgS&&cfgS.amb===0?0:.7;ambB.connect(master);
 sfxB=ctx.createGain();sfxB.gain.value=cfgS&&!cfgS.sfx?0:.9;sfxB.connect(master);
 noiseBuf=ctx.createBuffer(1,ctx.sampleRate*2,ctx.sampleRate);const d=noiseBuf.getChannelData(0);for(let i=0;i<d.length;i++)d[i]=R()*2-1;
 const loopN=(type,f,q,bus)=>{const s=ctx.createBufferSource();s.buffer=noiseBuf;s.loop=true;const fl=ctx.createBiquadFilter();fl.type=type;fl.frequency.value=f;fl.Q.value=q||.7;const g=ctx.createGain();g.gain.value=0;s.connect(fl);fl.connect(g);g.connect(bus);s.start();return g};
 fireG=loopN('lowpass',420,.8,ambB);windG=loopN('lowpass',500,.6,ambB);
 ZB_load();LB_load();
 // crickets
 const co=ctx.createOscillator();co.frequency.value=4300;const cm=ctx.createOscillator();cm.type='square';cm.frequency.value=26;const cmg=ctx.createGain();cmg.gain.value=.5;cricG=ctx.createGain();cricG.gain.value=0;const ca=ctx.createGain();ca.gain.value=.5;
 cm.connect(cmg);cmg.connect(ca.gain);co.connect(ca);ca.connect(cricG);cricG.connect(ambB);co.start();cm.start();
}

const ZB={g:[],n:[],h:[]};
function ZB_load(){if(!window.ZSND||ZB.done)return;ZB.done=1;for(const k of['g','n','h'])for(const b of(ZSND[k]||[])){try{const bin=atob(b),u=new Uint8Array(bin.length);for(let i=0;i<bin.length;i++)u[i]=bin.charCodeAt(i);const p=ctx.decodeAudioData(u.buffer,buf=>ZB[k].push(buf),()=>{});if(p&&p.catch)p.catch(()=>{})}catch(e){}}}
window.ZBpool=()=>[ZB.g.length,ZB.n.length,ZB.h.length];
function zplay(k,vol,rate,bus){const a=ZB[k];if(!ctx||!a.length)return false;const b=a[R()*a.length|0],s=ctx.createBufferSource();s.buffer=b;s.playbackRate.value=rate*(.9+R()*.2);const g=ctx.createGain();g.gain.value=vol;s.connect(g);g.connect(bus||sfxB);s.start();return true}
function tone(f,dur,type,vol,slide,bus,delay){if(!ctx)return;const t=ctx.currentTime+(delay||0),o=ctx.createOscillator(),g=ctx.createGain();o.type=type||'sine';o.frequency.setValueAtTime(f,t);if(slide)o.frequency.exponentialRampToValueAtTime(Math.max(20,slide),t+dur);g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(vol,t+Math.min(.012,dur/3));g.gain.exponentialRampToValueAtTime(.0001,t+dur);o.connect(g);g.connect(bus||sfxB);o.start(t);o.stop(t+dur+.05)}
function noise(dur,vol,type,f,f2,bus,delay){if(!ctx)return;const t=ctx.currentTime+(delay||0),s=ctx.createBufferSource();s.buffer=noiseBuf;const fl=ctx.createBiquadFilter();fl.type=type||'lowpass';fl.frequency.setValueAtTime(f,t);if(f2)fl.frequency.exponentialRampToValueAtTime(f2,t+dur);fl.Q.value=1;const g=ctx.createGain();g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(vol,t+.008);g.gain.exponentialRampToValueAtTime(.0001,t+dur);s.connect(fl);fl.connect(g);g.connect(bus||sfxB);s.start(t,R()*1.5);s.stop(t+dur+.05)}
const S={
 fireOn:()=>{fireB=1;noise(.5,.3,'highpass',1800,3500,ambB);noise(.9,.18,'lowpass',700,250,ambB)},
 alarm:()=>{for(let i=0;i<6;i++){tone(1400+R()*900,.06,'square',.06,900,null,i*.07);noise(.05,.12,'highpass',3000,5000,null,i*.07)}},
 bark:()=>{for(const dl of[0,.17]){tone(560,.07,'sawtooth',.16,300,null,dl);noise(.08,.28,'bandpass',1100,650,null,dl)}},
 growl:()=>{tone(95,.55,'sawtooth',.09,75);noise(.5,.08,'lowpass',260,180)},
 whine:()=>{tone(900,.35,'sine',.1,620);tone(820,.3,'sine',.08,560,null,.4)},
 pick:()=>{tone(520,.09,'sine',.22,780)},
 chop:()=>{noise(.1,.5,'lowpass',900,300);tone(120,.12,'triangle',.4,70)},
 mine:()=>{noise(.1,.5,'lowpass',1100,320);tone(130,.12,'triangle',.4,70)},
 swing:()=>{},
 shot:()=>{noise(.16,.95,'highpass',2200,700);noise(.3,.75,'lowpass',1100,140);tone(92,.24,'sine',.75,38)},
 shotS:()=>{noise(.07,.32,'bandpass',1500,800);tone(150,.09,'sine',.28,70)},
 hit:()=>{noise(.09,.45,'lowpass',600,200);tone(90,.14,'sine',.5,50)},
 zhit:()=>{zplay('h',.5,1);noise(.1,.4,'lowpass',500,180);tone(150,.2,'sawtooth',.18,55)},
 hurt:()=>{tone(210,.28,'sawtooth',.28,85);noise(.1,.3,'lowpass',700,200)},
 groan:()=>{if(zplay('g',.55,1,ambB))return;const f=70+R()*35;tone(f*1.6,.8,'sawtooth',.11,f*.8);tone(f,.85,'triangle',.14,f*.6)},
 notice:()=>{if(zplay('n',.7,1))return;tone(330,.2,'sawtooth',.1,160);tone(340,.22,'sawtooth',.08,150)},
 craft:()=>{for(let i=0;i<3;i++){tone(170+i*15,.06,'square',.04,90,sfxB,i*.13);noise(.05,.1,'highpass',1500,null,sfxB,i*.13)}},
 place:()=>{tone(95,.18,'triangle',.5,55);noise(.12,.3,'lowpass',800,250)},
 door:()=>{noise(.3,.28,'bandpass',300,900);tone(130,.2,'triangle',.18,90)},
 eat:()=>{for(let i=0;i<3;i++)noise(.07,.35,'lowpass',1400,500,sfxB,i*.11)},
 drink:()=>{for(let i=0;i<3;i++)tone(420,.1,'sine',.2,260,sfxB,i*.13)},
 click:()=>{tone(820,.035,'square',.05)},
 level:()=>{[523,659,784,1046].forEach((f,i)=>tone(f,.28,'triangle',.18,null,sfxB,i*.09))},
 poison:()=>{tone(140,.7,'triangle',.3,70);tone(146,.7,'sine',.25,65)},
 death:()=>{tone(220,1.4,'sawtooth',.3,36);noise(.9,.3,'lowpass',900,100)},
 knock:()=>{for(let i=0;i<3;i++){tone(150,.08,'triangle',.5,100,sfxB,i*.22);noise(.05,.3,'lowpass',700,null,sfxB,i*.22)}},
 step:()=>{noise(.05,.1,'lowpass',420+R()*180,200)},
 sleep:()=>{[392,330,262].forEach((f,i)=>tone(f,.6,'sine',.12,null,sfxB,i*.35))},
 water:()=>{for(let i=0;i<2;i++)tone(300+i*80,.12,'sine',.18,500,sfxB,i*.1)},
 radyo:(d)=>{if(!ctx)return;d=d||4.2;
  noise(.18,.28,'bandpass',2600,1800,sfxB);tone(1500,.07,'square',.07,null,sfxB,.16);tone(2000,.07,'square',.07,null,sfxB,.25);
  noise(d-.2,.05,'bandpass',2400,2400,sfxB,.35);
  noise(.22,.3,'bandpass',2400,1500,sfxB,d+.15);tone(1000,.08,'square',.06,null,sfxB,d+.1)},
 radyo2:(d)=>{if(!ctx)return;d=d||4.2;
  noise(1.3,.16,'bandpass',500,3200,sfxB);tone(500,1.0,'sine',.05,1900,sfxB);
  noise(.9,.14,'bandpass',3000,700,sfxB,1.2);tone(1700,.7,'sine',.04,650,sfxB,1.2);
  tone(100,d-1.8,'sine',.05,null,sfxB,2.1);noise(d-1.8,.06,'bandpass',1800,1800,sfxB,2.1);
  noise(.4,.2,'bandpass',2000,600,sfxB,d+.2)},
 radyo3:(d)=>{if(!ctx)return;d=d||4.2;
  for(let i=0;i<3;i++)tone(1000,.12,'square',.09,null,sfxB,i*.22);
  noise(d,.07,'bandpass',2200,2200,sfxB,.8);tone(1000,.5,'square',.06,null,sfxB,d+.9)},
 sting:()=>{if(!ctx)return;tone(880,3.2,'sine',.05,870,musB);tone(932,3.2,'sine',.05,925,musB)},
 birds:(v)=>{const n=2+(R()*3|0),b=1800+R()*1600;for(let i=0;i<n;i++)tone(b,.07,'sine',.09*v,b*(1.25+R()*.4),ambB,i*.1)}
};
// ---- dosya tabanlı ses kütüphanesi (window.SFXLIB: Meta Oculus Audio Pack CC BY 4.0 + Kenney CC0) ----
const LB={};let lbDone=0;
function LB_load(){if(lbDone||!ctx||!window.SFXLIB)return;lbDone=1;for(const k in SFXLIB){LB[k]={v:SFXLIB[k].v,a:[]};for(const b64 of SFXLIB[k].b){try{const bin=atob(b64),u=new Uint8Array(bin.length);for(let i=0;i<bin.length;i++)u[i]=bin.charCodeAt(i);const cb=buf=>LB[k].a.push(buf);const pr=ctx.decodeAudioData(u.buffer,cb,()=>{});if(pr&&pr.catch)pr.catch(()=>{})}catch(e){}}}}
window.LBN=()=>Object.fromEntries(Object.entries(LB).map(([k,e])=>[k,e.a.length]));
function lp(k,vol,rate,bus){const e=LB[k];if(!ctx||!e||!e.a.length)return false;const s=ctx.createBufferSource();s.buffer=e.a[R()*e.a.length|0];s.playbackRate.value=(rate||1)*(.94+R()*.12);const g=ctx.createGain();g.gain.value=(vol==null?1:vol)*e.v;s.connect(g);g.connect(bus||sfxB);s.start();return true}
const g_=()=>{try{return look&&look.g==='f'?'F':'M'}catch(e){return 'M'}};
const wrap=(n,f)=>{const o=S[n];S[n]=(v)=>{if(!f(v))o&&o(v)}};
wrap('chop',()=>lp('chop',.9));wrap('mine',()=>lp('mine',.8));wrap('hit',()=>lp('hit',.9));wrap('zhit',()=>{const ok=lp('zhit',.9);if(R()<.3)lp('bones',.7);return ok});
wrap('hurt',()=>lp('hurt'+g_(),.9));wrap('death',()=>{const a=lp('death'+g_(),1);lp('lose',.6);return a});
wrap('notice',()=>lp('notice',.55));wrap('door',()=>lp('door',.8));wrap('step',()=>lp('step',.45));
wrap('swing',()=>lp('swing',.45));wrap('level',()=>lp('level',.7));wrap('pick',()=>lp('pick',.7));wrap('craft',()=>lp('craft',.8));
wrap('sting',()=>lp('sting',.7,1,musB));wrap('birds',v=>R()<.7?lp('birds',.4*(v||1),1,ambB):false);
wrap('bark',()=>lp('bark',.85));wrap('alarm',()=>{const ok=lp('can',.8);if(ok){setTimeout(()=>lp('can',.6,1.15),110);setTimeout(()=>lp('can',.5,.9),240)}return ok});wrap('knock',()=>lp('wood',.8,1.1));S.cluck=()=>{lp('cluck',.45,1,ambB)};S.dogAtt=()=>{lp('dogAtt',.6)};
// zemine göre ayak sesi (bina içi: tahta; dışarısı: çim, toprak, taş, kum, su)
{const stepWood=S.step;S.step=(kind)=>{if(!kind||kind==='wood'){stepWood();return}
 if(kind==='grass'){noise(.09,.075,'lowpass',700+R()*250,250);noise(.05,.03,'highpass',3000,2000)}
 else if(kind==='dirt'){noise(.07,.11,'lowpass',1100+R()*300,350)}
 else if(kind==='stone'){noise(.035,.13,'highpass',1600+R()*500,900);tone(150+R()*40,.05,'triangle',.07,90)}
 else if(kind==='sand'){noise(.13,.09,'highpass',1700+R()*600,900)}
 else if(kind==='water'){noise(.15,.12,'bandpass',900+R()*300,500);tone(260+R()*120,.1,'sine',.09,480)}
 else stepWood()}}
S.bWood=()=>{lp('bwood',.8)};S.bMetal=()=>{lp('bmetal',.7)};S.bStone=()=>{lp('bwood',.9,.7)};S.paper=()=>{lp('paper',.9)};S.unlock=()=>{lp('unlock',.9)};S.creak=()=>{lp('creak',.6)};S.bush=()=>{lp('bush',.5)};
// ---- Hermes-1 telsiz sahnesi: terminal tıkları, bas-konuş, modem, parazit yatağı ----
S.trmS=()=>{tone(1250+R()*120,.03,'square',.035,900)};
S.trmM=()=>{tone(640+R()*90,.035,'square',.04,420)};
S.trmY=()=>{noise(.02,.05,'highpass',3500,null)};
S.pttM=()=>{noise(.1,.3,'bandpass',2200,900);tone(520,.06,'sine',.12,300)};
S.pttS=()=>{noise(.08,.26,'bandpass',2800,1400);tone(900,.05,'sine',.1,700)};
S.pttOff=()=>{tone(400,.04,'square',.07,250);noise(.14,.22,'bandpass',1800,500,null,.04)};
S.modem=()=>{for(let i=0;i<6;i++)tone(1100+(i%3)*500+R()*150,.09,'square',.04,null,null,i*.1);noise(.7,.1,'bandpass',2400,1400,null,.2)};
S.lockT=()=>{tone(220,.12,'square',.09,160);tone(165,.18,'square',.09,110,null,.13)};
S.glitch=()=>{for(let i=0;i<5;i++){noise(.05+R()*.05,.3,'bandpass',800+R()*3500,null,null,i*.07);tone(300+R()*1500,.04,'square',.05,null,null,i*.07)}};
let bed=null;
function bedSet(o){if(!ctx)return;const t=ctx.currentTime;
 if(!o){if(!bed)return;const b=bed;bed=null;for(const g of[b.st,b.dr,b.ro])g.gain.setTargetAtTime(0,t,.4);setTimeout(()=>{try{b.src.forEach(s=>s.stop())}catch(e){}},2200);return}
 if(!bed){const ln=(f,type,q)=>{const s=ctx.createBufferSource();s.buffer=noiseBuf;s.loop=true;const fl=ctx.createBiquadFilter();fl.type=type;fl.frequency.value=f;fl.Q.value=q;s.connect(fl);s.start();return[s,fl]};
  const gg=()=>{const g=ctx.createGain();g.gain.value=0;g.connect(sfxB);return g};
  const [s1,f1]=ln(2800,'bandpass',.6),st=gg();f1.connect(st);
  const [s2,f2]=ln(190,'lowpass',.8),am=ctx.createGain(),ro=gg();am.gain.value=.55;f2.connect(am);am.connect(ro);
  const lf=ctx.createOscillator();lf.frequency.value=11;const lg=ctx.createGain();lg.gain.value=.45;lf.connect(lg);lg.connect(am.gain);lf.start();
  const dr=gg(),o1=ctx.createOscillator(),o2=ctx.createOscillator();o1.frequency.value=55;o2.type='triangle';o2.frequency.value=82.4;o1.connect(dr);o2.connect(dr);o1.start();o2.start();
  bed={st,dr,ro,src:[s1,s2,lf,o1,o2]}}
 if(o.st!=null)bed.st.gain.setTargetAtTime(o.st,t,o.k||.3);if(o.dr!=null)bed.dr.gain.setTargetAtTime(o.dr,t,o.k||.3);if(o.ro!=null)bed.ro.gain.setTargetAtTime(o.ro,t,o.k||.3)}
function play(n,v){if(!ctx||!on)return;if(ctx.state==='suspended')ctx.resume();const f=S[n];if(f)f(v)}
function ramp(g,v,k){if(g)g.gain.value+=(v-g.gain.value)*k}

// ---- ortam döngüleri (window.AMBLIB) ----
const AMB={};window.__AMB=AMB;let ambDone=0;
function AMB_load(){if(ambDone||!ctx||!window.AMBLIB)return;ambDone=1;for(const k in AMBLIB){try{const bin=atob(AMBLIB[k].b),u=new Uint8Array(bin.length);for(let i=0;i<bin.length;i++)u[i]=bin.charCodeAt(i);ctx.decodeAudioData(u.buffer,buf=>{const s=ctx.createBufferSource();s.buffer=buf;s.loop=true;s.loopStart=.06;s.loopEnd=Math.max(.5,buf.duration-.06);const g=ctx.createGain();g.gain.value=0;s.connect(g);g.connect(ambB);s.start(0,Math.random()*buf.duration*.8);AMB[k]=g},()=>{})}catch(e){}}}
function ambTick(o,k){if(!ambDone&&ctx&&ctx.state==='running')AMB_load();const T={forest:0,night:0,city:0,sea:0,rain:0,flow:0,saw:0};
 if(o.play||o.menu){const h=(o.tod*24+6)%24,nt=h>=20.5||h<4.6?1:h>=19?(h-19)/1.5:h<5.6?(5.6-h):0,dy=1-nt,b=o.bio,inn=o.inside?.25:1;
  if(o.menu){T.forest=.5}else{
  if(b==='city'){T.city=(.55*dy+.25*nt)*inn;T.night=.25*nt*inn}else if(b==='mixed'){T.city=.22*dy*inn;T.forest=.45*dy*inn;T.night=.6*nt*inn}else{T.forest=.7*dy*inn;T.night=.75*nt*inn}
  T.sea=(o.sea||0)*.8*inn;if(o.rain){T.rain=o.inside?.45:.85;T.forest*=.4}if(o.wave){T.forest*=.3;T.city*=.3}}}
 if(o.play){const inn2=o.inside?.25:1;T.flow=(o.rv||0)*.9*inn2;T.saw=o.work&&!o.inside?.5:0}
 if(ambForce!==null)for(const n in T)T[n]=n===ambForce?.8:0;
 for(const n in AMB)AMB[n].gain.value+=(T[n]-AMB[n].gain.value)*Math.min(1,k*.6)}
// o:{dt,tod,zd,fd,mv,run,crouch,play}
// ---- müzik (window.MUSLIB) ----
const MUS={};window.__MUS=MUS;let musDone=0,musCur='',musForce=null,ambForce=null;
const MUSB={};
function MUS_load(){if(musDone||!ctx||!window.MUSLIB)return;musDone=1;const ord=['menu','gunduz','gece','dalga','gerilim'];
 const one=(idx)=>{if(idx>=ord.length)return;const k=ord[idx];if(!MUSLIB[k]){one(idx+1);return}try{const bin=atob(MUSLIB[k].b),u=new Uint8Array(bin.length);for(let i=0;i<bin.length;i++)u[i]=bin.charCodeAt(i);ctx.decodeAudioData(u.buffer,buf=>{MUSB[k]=buf;setTimeout(()=>one(idx+1),50)},()=>one(idx+1))}catch(e){one(idx+1)}};one(0)}
function MUS_start(){if(!ctx||ctx.state!=='running')return;for(const k in MUSB){if(MUS[k])continue;const buf=MUSB[k],s=ctx.createBufferSource();s.buffer=buf;s.loop=true;s.loopStart=.05;s.loopEnd=Math.max(.5,buf.duration-.05);const g=ctx.createGain();g.gain.value=0;s.connect(g);g.connect(musB);s.start(0,0);MUS[k]=g}}
function musTick(o,k){if(!musDone)MUS_load();if(ctx&&ctx.state!=='running'){try{ctx.resume()}catch(e){}}MUS_start();
 if(o.menu)musCur='menu';else if(o.play){const h=(o.tod*24+6)%24,nt=h>=20.5||h<4.6;musCur=o.wave?'dalga':(o.zd!=null&&o.zd<9&&!o.inside)?'gerilim':nt?'gece':'gunduz'}
 if(musForce!==null)musCur=musForce;const L={menu:.9,gunduz:.8,gece:.85,dalga:.9,gerilim:.8},inn=o.inside&&!o.menu?.6:1;
 for(const n in MUS){const t=n===musCur?L[n]*inn*1:0;MUS[n].gain.value+=(t-MUS[n].gain.value)*Math.min(1,k*((n==='menu'||musCur==='menu')?1.6:.6))}}
let hamT=0;
function tick(o){
 if(!ctx||!on)return;const dt=Math.min(.1,o.dt||.016),k=Math.min(1,dt*1.5);
 const h=(o.tod*24+6)%24,night=h>=20.5||h<4.6?1:h>=19?(h-19)/1.5:h<5.6?(5.6-h)/1:0;
 const dawn=h>=4.2&&h<6.9?Math.min(1,(h-4.2)*1.5,(6.9-h)*1.2):0,day=h>=7&&h<18?1:0;
 const tens=Math.max(0,Math.min(1,(16-(o.zd==null?99:o.zd))/12));
 ramp(cricG,0,k);ramp(windG,(.02+night*.24)*(ambDone?.35:1),k);ambTick(o,k);musTick(o,k);
 const fn=o.fd==null?0:Math.max(0,1-o.fd/9);fireB=Math.max(0,fireB-dt/7);ramp(fireG,fn*(.004+.05*fireB)+fn*fn*fn*.005,k);
 if(fn>0&&(fireT-=dt)<=0){fireT=.04+R()*.22;noise(.02+R()*.03,.12*fn,'highpass',2500+R()*2500,null,ambB)}
 if(o.work&&!o.inside){hamT-=dt;if(hamT<=0){hamT=.4+R()*.1;lp('bham',.9)}}
 birdT-=dt;if(birdT<=0){birdT=dawn>0?.7+R()*1.6:day?7+R()*12:20;if(dawn>0)S.birds(dawn);else if(day&&R()<.5)S.birds(.35)}
 if(o.mv>.15&&o.play){stepD-=dt*(o.run?3.4:o.crouch?1.3:2.1);if(stepD<=0){stepD=1;if(!o.crouch||R()<.5)S.step(o.surf)}}
}
// iOS: ses bağlamı ancak dokunma bitişi/tıklamada açılır
let _unl=0;['touchstart','touchend','pointerup','mousedown','click','keydown'].forEach(ev=>document.addEventListener(ev,()=>{try{init();if(ctx){if(ctx.state!=='running')ctx.resume();if(!_unl){_unl=1;const b=ctx.createBuffer(1,1,22050),s=ctx.createBufferSource();s.buffer=b;s.connect(ctx.destination);s.start(0)}}}catch(e){}},true));
function setCfg(c){cfgS=c;window.__mvol=c.mvol==null?.7:c.mvol;if(musB)musB.gain.value=c.mus?.5*(c.mvol==null?.7:c.mvol)/.7:0;if(sfxB)sfxB.gain.value=c.sfx?.9:0;if(ambB)ambB.gain.value=c.amb===0?0:.7;if(master&&on)master.gain.value=c.vol}
let cfgS=null;
function toggle(){on=!on;if(master)master.gain.value=on?(cfgS?cfgS.vol:.85):0;return on}
// sayfa açılır açılmaz ses bağlamını hazırla ve müziği arka planda çöz (dokunuş gelince hemen çalsın)
try{init();MUS_load()}catch(e){}
// ses kilitliyse menüde "dokun" uyarısı
(function(){const el=document.createElement('div');el.id='sndHint';el.textContent='🔊 Ses için ekrana dokun';el.style.cssText='position:fixed;left:50%;bottom:calc(64px + env(safe-area-inset-bottom));transform:translateX(-50%);z-index:90;font:700 13px Rubik,sans-serif;color:#f1e8d6;background:rgba(0,0,0,.55);padding:6px 12px;border-radius:12px;pointer-events:none;display:none';document.body.appendChild(el);
 setInterval(()=>{const mm=document.getElementById('mainMenu'),vis=mm&&!mm.classList.contains('hide'),on=vis&&ctx&&ctx.state!=='running';if(on){const t=mm.querySelector('.mtop'),b=mm.querySelector('.mbox:not(.hide)');if(t&&b){const y=(t.getBoundingClientRect().bottom+b.getBoundingClientRect().top)/2;el.style.bottom='auto';el.style.top=y+'px';el.style.transform='translate(-50%,-50%)'}}el.style.display=on?'block':'none'},400)})();
window.SFX={bedSet,musForce:k=>{musForce=k},ambForce:k=>{ambForce=k},list:()=>Object.keys(S),get mf(){return musForce},get af(){return ambForce},init,play,tick,toggle,setCfg,get on(){return on}};
})();
