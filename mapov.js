// El yapımı harita verisi. Bu dosyayı harita.html düzenleyicisi üretir ("Dışa aktar"); elle düzenleme.
// Biçim: window.MAPOV = { "<bölge no>": { b:[binalar], n:[ağaç/kaya], k:[toplanabilir], p:[göller], c:[[kampTürü,x,z,yaw]], u:[[x,z,yaw,ad,"cümle|cümle",görünüm,görev?]], t:[[satır,sütun,uzunluk,zemin]] } }
// Bir bölge burada varsa, buradaki listeler rastgele/varsayılan yerine kullanılır; eksik anahtarlar (b, n, k, p, t) o bölgede yine rastgele/varsayılan üretilir.
// Ada (Burgaz) varsayılanı isle.js içindedir.
// NPC görevi (7. eleman): {n:ad, h:ipucu, a:istek, r:hatırlatma, ok:teşekkür, done:bitince, t:'bring'|'clear', it:{eşya:adet}, cid:kampNo (c listesindeki sıra), rw:{eşya:adet}, xp}
window.MAPOV={
// Sessiz Vadi (başlangıç, bölge 6): oyuncu güneyden (72,129) doğar, şehir kuzeybatıda (0-44, 0-32). Yol boyunca 6 kamp ve 5 NPC.
"6":{
 c:[
  ["avci",56,112,.8],      // 0: Avcı Sığınağı (zararsız)
  ["gezgin",44,92,.8],     // 1: Gezgin Kampı (zararsız)
  ["pusu",60,72,3.9],      // 2: Haydut Pususu (düşman, temizlenebilir)
  ["nobet",28,62,.8],      // 3: Nöbetçi Kampı (yaklaşırsan uyarır)
  ["hurda",58,48,2.4],     // 4: Hurdacı Kampı (zararsız)
  ["surv",24,46,0]         // 5: Hayatta Kalanlar Kampı (zararsız, şehre yakın)
 ],
 u:[
  [59,115,.8,"AVCI RECEP","Bu vadide yeni misin? Gece olmadan ateşini kur.|Şehir kuzeybatıda. Yolda üç beş kamp var, hepsi dost değil.","mur",
   {n:"Kuru Odun",h:"5 odun getir, Recep'e ver.",a:"Etleri kurutmak için ateşim sönmesin istiyorum. Bana beş odun getirir misin?",r:"Odun getirmeyi unutma evlat. Beş tane yeter.",ok:"Tam zamanında. Al, bu da senin payın. Yolun açık olsun.",done:"Ateş yanıyor, sağ ol evlat.",t:"bring",it:{odun:5},rw:{konserve:1,su:1},xp:20}],
  [47,95,3.9,"GEZGİN SELMA","Şehre gidiyorsan dikkat et. Kuzeydoğuda, yolun üstünde haydutlar pusu kurmuş.|Bizden iki kişiyi soydular. Biri hâlâ yatıyor.","zey",
   {n:"Pusuyu Temizle",h:"Kuzeydoğudaki haydut pususunu temizle, Selma'ya dön.",a:"O haydutlar yüzünden kimse kuzeye geçemiyor. Pususunu dağıtırsan sana yiyecek ve bandaj veririm.",r:"Haydutlar hâlâ yerinde. Kuzeydoğuya bak, dumanı görürsün.",ok:"Yaptın demek! Allah razı olsun. Al, hepsi senin.",done:"Artık yol açık. Sana borçluyuz.",t:"clear",cid:2,rw:{bandaj:2,konserve:2},xp:60}],
  [50,64,1.6,"YARALI KAZIM","Burada… burada biraz dinleniyorum. Bacağım…|Haydutlar çantamı aldı. Bir de bandajım yok.","cem",
   {n:"Yaralı Yolcu",h:"1 bandaj ve 1 su getir, Kazım'a ver.",a:"Bir bandajla biraz su verebilir misin? Sana bir şeyler veririm.",r:"Bandaj ve su… ikisi birden lazım.",ok:"Allah senden razı olsun. Cebimde bunlar kalmıştı, al.",done:"Bacağım daha iyi. Sağ ol.",t:"bring",it:{bandaj:1,su:1},rw:{civi:6,kumas:2},xp:30}],
  [61,51,3.9,"HURDACI SABRİ","Hurdacı derler bana. Şehirden ne çıkarsa alırım.|Kuzeybatıdaki nöbetçiler kimseyi sevmiyor. Yaklaşırsan bağırırlar.","ali",
   {n:"Hurda Malzemesi",h:"3 kumaş ve 4 çivi getir, Sabri'ye ver.",a:"Bir tamirat için kumaş ve çiviye ihtiyacım var. Getirirsen sana yiyecek veririm.",r:"Üç kumaş, dört çivi. Eksik olmasın.",ok:"Tam istediğim gibi. Al, bunlar senin.",done:"Alışverişin hayırlısı olsun.",t:"bring",it:{kumas:3,civi:4},rw:{konserve:2,pil:1},xp:30}],
  [27,49,0,"NURAY","Şehre mi gidiyorsun? Orada bir radyo bulabilirsin. Çay ocaklarına, marketlerin dolaplarına bak.|Biz hayatta kalanlarız. Şehre yakın olduğumuz için gece çok ses duyuyoruz.","hat",
   {n:"Temiz Su",h:"3 su getir, Nuray'a ver.",a:"Çocuklar için temiz suyumuz kalmadı. Üç su getirir misin? Bandaj veririm.",r:"Üç şişe temiz su. Kaynatılmış olsun.",ok:"Çocuklar çok sevinecek. Bandajlar senin.",done:"Radyoyu bulursan bize de haber ver.",t:"bring",it:{su:3},rw:{bandaj:2},xp:30}]
 ]
}
};
// Test: oyunu ?harita=yerel ile açınca düzenleyicinin tarayıcıya kaydettiği harita kullanılır.
(function(){try{if(/[?&]harita=yerel/.test(location.search)){var o=JSON.parse(localStorage.getItem('mz_mapov')||'null');if(o)window.MAPOV=o}}catch(e){}})();
