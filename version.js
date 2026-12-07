// SÃ¼rÃ¼m: her yayÄ±nda burayÄ± artÄ±r (sw.js iÃ§indeki CACHE adÄ±nÄ± da aynÄ± yap).
window.GAME_VER='0.2.2';window.GAME_DATE='2026-12-07';
if('serviceWorker' in navigator&&/^https?:$/.test(location.protocol))addEventListener('load',function(){navigator.serviceWorker.register('sw.js').catch(function(){})});
document.addEventListener('DOMContentLoaded',function(){var e=document.getElementById('verL');if(e)e.textContent='v'+GAME_VER+' Â· '+GAME_DATE});
