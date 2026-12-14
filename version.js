// SÃ¼rÃ¼m: her yayÄ±nda burayÄ± artÄ±r (sw.js iÃ§indeki CACHE adÄ±nÄ± da aynÄ± yap).
window.GAME_VER='0.2.101';window.GAME_DATE='2026-12-11';
if('serviceWorker' in navigator&&/^https?:$/.test(location.protocol))addEventListener('load',function(){navigator.serviceWorker.register('sw.js').catch(function(){})});
// MenÃ¼ baÅŸlÄ±ÄŸÄ±: 4. harf (A) ayrÄ± grup olur, el onu Ã§ekip gÃ¶tÃ¼rÃ¼r (index.html .aA animasyonu). Konum yazÄ± tipinden Ã¶lÃ§Ã¼lÃ¼r.
function mzSplitA(){var g=document.getElementById('ttl');if(!g||g.querySelector('.aA'))return;var ts=g.querySelectorAll('text');
 try{if(!g.getBBox().width)return}catch(e){return}
 if(ts.length<2||!ts[0].getStartPositionOfChar||ts[0].getNumberOfChars()<7)return;var NS='http://www.w3.org/2000/svg',a=document.createElementNS(NS,'g'),i,t,p,c,s;a.setAttribute('class','aA');
 for(i=0;i<2;i++){t=ts[i];p=t.getStartPositionOfChar(3);
  c=document.createElementNS(NS,'text');c.setAttribute('x',p.x);c.setAttribute('y',t.getAttribute('y'));c.setAttribute('fill',t.getAttribute('fill'));
  if(t.getAttribute('opacity'))c.setAttribute('opacity',t.getAttribute('opacity'));c.setAttribute('text-anchor','start');c.textContent='A';a.appendChild(c);
  t.textContent='MAH';s=document.createElementNS(NS,'tspan');s.setAttribute('fill-opacity','0');s.textContent='A';t.appendChild(s);t.appendChild(document.createTextNode('LLE'))}
 var w=document.createElementNS(NS,'g');w.setAttribute('clip-path','url(#chand)');w.appendChild(a);g.appendChild(w);
 // A, el animasyonundan sonra (yazÄ± tipi yÃ¼klenince) oluÅŸtuÄŸu iÃ§in dÃ¶ngÃ¼sÃ¼ geÃ§ baÅŸlar: elin dÃ¶ngÃ¼sÃ¼ne eÅŸitle
 try{var h=document.querySelector('.fx-hand'),ha=h&&h.getAnimations()[0],aa=a.getAnimations()[0];if(ha&&aa&&ha.startTime!=null)aa.startTime=ha.startTime}catch(e){}}
addEventListener('load',function(){(document.fonts&&document.fonts.ready?document.fonts.ready:Promise.resolve()).then(function(){setTimeout(mzSplitA,50)})});
document.addEventListener('DOMContentLoaded',function(){var e=document.getElementById('verL');if(e)e.textContent='v'+GAME_VER+' Â· '+GAME_DATE});
