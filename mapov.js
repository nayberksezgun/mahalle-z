// El yapımı harita verisi. Bu dosyayı harita.html düzenleyicisi üretir ("Dışa aktar"); elle düzenleme.
// Biçim: window.MAPOV = { "<bölge no>": { b: [ {x,z,w,d,floors,st,type,door,wall,roof,seed,nm?,island?} ] } }
// Bir bölge burada varsa o bölgenin binaları rastgele üretilmez, buradaki liste kullanılır.
window.MAPOV={};
// Test: oyunu ?harita=yerel ile açınca düzenleyicinin tarayıcıya kaydettiği harita kullanılır.
(function(){try{if(/[?&]harita=yerel/.test(location.search)){var o=JSON.parse(localStorage.getItem('mz_mapov')||'null');if(o)window.MAPOV=o}}catch(e){}})();