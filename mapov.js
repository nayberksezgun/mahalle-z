// El yapımı harita verisi. Bu dosyayı harita.html düzenleyicisi üretir ("Dışa aktar"); elle düzenleme.
// Biçim: window.MAPOV = { "<bölge no>": { b:[binalar], n:[ağaç/kaya], k:[toplanabilir], p:[göller], c:[[kampTürü,x,z,yaw]], u:[[x,z,yaw,ad,"cümle|cümle",görünüm,görev?]], t:[[satır,sütun,uzunluk,zemin]] } }
// Bir bölge burada varsa, buradaki listeler rastgele/varsayılan yerine kullanılır; eksik anahtarlar (b, n, k, p, t) o bölgede yine rastgele/varsayılan üretilir.
// Ada (Burgaz) varsayılanı isle.js içindedir.
// NPC görevi (7. eleman): {n:ad, h:ipucu, a:istek, r:hatırlatma, ok:teşekkür, done:bitince, t:'bring'|'clear', it:{eşya:adet}, cid:kampNo (c listesindeki sıra), rw:{eşya:adet}, xp}
window.MAPOV={
// Sessiz Vadi (başlangıç, bölge 6): oyuncu güneyden (72,129) doğar, şehir kuzeybatıda (0-44, 0-32). Yol boyunca 4 kamp ve 3 NPC.
"6":{
 c:[
  ["pusu",60,72,3.9],      // 2: Haydut Pususu (düşman, temizlenebilir)
  ["nobet",28,62,.8],      // 3: Nöbetçi Kampı (yaklaşırsan uyarır)
  ["hurda",58,48,2.4],     // 4: Hurdacı Kampı (zararsız)
  ["surv",24,46,0]         // 5: Hayatta Kalanlar Kampı (zararsız, şehre yakın)
 ],
 u:[
  [50,64,1.6,"YARALI KAZIM","Burada… burada biraz dinleniyorum. Bacağım…|Haydutlar çantamı aldı. Bir de bandajım yok.|Doğudaki pusuda dört haydut var. Çadırların arkasındaki sandıkta tuhaf bir silah gördüm, semaver gibi bir şey. Tek başına yaklaşma.","cem",
   {n:"Yaralı Yolcu",h:"5 bandaj ve 10 su getir, Kazım'a ver.",a:"Yarası derin, çok kan kaybettim. Beş bandaj, on şişe su lazım. Getirirsen sana işe yarar bir şey veririm.",r:"Beş bandaj, on su. Eksik olursa yetmez.",ok:"Allah senden razı olsun. Elimde sadece bu bakır tel kaldı, al.",done:"Bacağım daha iyi. Sağ ol.",t:"bring",it:{bandaj:5,su:10},rw:{bakir:2},xp:40}],
  [61,51,3.9,"HURDACI SABRİ","Hurdacı derler bana. Şehirden ne çıkarsa alırım.|Kuzeybatıdaki nöbetçiler kimseyi sevmiyor. Yaklaşırsan bağırırlar.","ali",
   {n:"Hurda Malzemesi",h:"8 demir ve 2 bozuk telefon getir, Sabri'ye ver.",a:"Bir makine yapıyorum. Sekiz demir ve iki bozuk telefon lazım, içlerindeki parçaları söküp kullanacağım. Karşılığında dişli ve tel veririm.",r:"Sekiz demir, iki telefon. İkisi de tam olsun.",ok:"Tam istediğim gibi. Al, dişli ve biraz bakır tel.",done:"Alışverişin hayırlısı olsun.",t:"bring",it:{demir:8,telefon:2},rw:{disli:1,bakir:1},xp:45}],
  [27,49,0,"NURAY","Şehre mi gidiyorsun? Orada bir radyo bulabilirsin. Çay ocaklarına, marketlerin dolaplarına bak.|Biz hayatta kalanlarız. Şehre yakın olduğumuz için gece çok ses duyuyoruz.","hat",
   {n:"Çocuklara Kıyafet",h:"8 kumaş getir, Nuray'a ver.",a:"Çocukların üstü başı paramparça, kış da yaklaşıyor. Sekiz kumaş getirirsen onlara kıyafet dikerim. Karşılığında sana okul çantası veririm.",r:"Sekiz kumaş. Çocuklar soğukta kalmasın.",ok:"Çocuklar çok sevinecek. Bu çanta artık senin.",done:"Radyoyu bulursan bize de haber ver.",t:"bring",it:{kumas:8},rw:{okulCanta:1},xp:40}]
 ]
}
};
// Test: oyunu ?harita=yerel ile açınca düzenleyicinin tarayıcıya kaydettiği harita kullanılır.
window.MAPOFF=window.MAPOFF||[];
(function(){try{if(/[?&]harita=yerel/.test(location.search)){var o=JSON.parse(localStorage.getItem('mz_mapov')||'null');if(o)window.MAPOV=o;var f=JSON.parse(localStorage.getItem('mz_mapoff')||'null');if(f)window.MAPOFF=f}}catch(e){}})();
