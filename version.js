// Sürüm: her yayında burayı artır (sw.js içindeki CACHE adını da aynı yap).
window.GAME_VER='0.2.12';window.GAME_DATE='2026-12-07';
if('serviceWorker' in navigator&&/^https?:$/.test(location.protocol))addEventListener('load',function(){navigator.serviceWorker.register('sw.js').catch(function(){})});
document.addEventListener('DOMContentLoaded',function(){var e=document.getElementById('verL');if(e)e.textContent='v'+GAME_VER+' · '+GAME_DATE});
