// El yapimi harita verisi. Bu dosyayi harita.html duzenleyicisi uretir ("Disa aktar"); elle duzenleme.
// Bicim: window.MAPOV = { "<bolge no>": { b:[binalar], n:[agac/kaya], k:[toplanabilir], p:[goller], c:[kamplar], t:[[satir,sutun,uzunluk,zemin]] } }
// Bir bolge burada varsa o bolgenin listeleri rastgele/varsayilan yerine buradakiler kullanilir. Ada (Burgaz) varsayilani isle.js icindedir.
window.MAPOV={};
// Test: oyunu ?harita=yerel ile acinca duzenleyicinin tarayiciya kaydettigi harita kullanilir.
(function(){try{if(/[?&]harita=yerel/.test(location.search)){var o=JSON.parse(localStorage.getItem('mz_mapov')||'null');if(o)window.MAPOV=o}}catch(e){}})();
