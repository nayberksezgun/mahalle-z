// Ãƒâ€“nce aÃ„Å¸, olmazsa ÃƒÂ¶nbellek: online iken hep son sÃƒÂ¼rÃƒÂ¼m gelir, ÃƒÂ§evrimdÃ„Â±Ã…Å¸Ã„Â±yken oyun aÃƒÂ§Ã„Â±lÃ„Â±r.
const CACHE='mz-0.2.100';
const FILES=['./','index.html','version.js','mapov.js','kodlar.js','tex.js','engine.js','world.js','isle.js','vehicles.js','nature.js','camps.js','river.js','rivlib.js','chars.js','base.js','interior.js','prison.js','region.js','main.js','sounds.js','sfxlib.js','ambs.js','musiclib.js','audio.js','game.js','manifest.webmanifest','icon-192.png','icon-512.png','mz-z-logo.png','mz-hand.png','mz-hand-human.png','vo_a.mp3','vo_b.mp3','vo_d.mp3'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(CACHE).then(c=>Promise.all(FILES.map(f=>c.add(new Request(f,{cache:'reload'})).catch(()=>{})))).then(()=>self.skipWaiting()))});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(n=>n!==CACHE).map(n=>caches.delete(n)))).then(()=>self.clients.claim()))});
self.addEventListener('fetch',e=>{
  const r=e.request;if(r.method!=='GET'||new URL(r.url).origin!==location.origin)return;
  e.respondWith(fetch(r,{cache:'no-cache'}).then(res=>{if(res.ok){const cp=res.clone();caches.open(CACHE).then(c=>c.put(r,cp))}return res}).catch(()=>caches.match(r,{ignoreSearch:true})));
});
