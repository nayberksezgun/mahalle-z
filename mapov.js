// El yapımı harita verisi. Bu dosyayı harita.html düzenleyicisi üretir ("Dışa aktar"); elle düzenleme.
// Biçim: window.MAPOV = { "<bölge no>": { b:[binalar], n:[ağaç/kaya], k:[toplanabilir], p:[göller], c:[[kampTürü,x,z,yaw]], u:[[x,z,yaw,ad,"cümle|cümle",görünüm,görev?]], t:[[satır,sütun,uzunluk,zemin]] } }
// Bir bölge burada varsa, buradaki listeler rastgele/varsayılan yerine kullanılır; eksik anahtarlar (b, n, k, p, t) o bölgede yine rastgele/varsayılan üretilir.
// Ada (Burgaz) varsayılanı isle.js içindedir.
// NPC görevi (7. eleman): {n:ad, h:ipucu, a:istek, r:hatırlatma, ok:teşekkür, done:bitince, t:'bring'|'clear', it:{eşya:adet}, cid:kampNo (c listesindeki sıra), rw:{eşya:adet}, xp, req:önce bitmesi gereken NPC no ('u4'), lock:kilitliyken söylediği}
// Özel: {brg:1} = köprü ustası (köprü malzeme listesini söyler).
window.MAPOV_VER=3; // harita düzenleyici: bu sayı değişince tarayıcıdaki eski kayıt yerine bu dosya kullanılır
window.MAPOV={
// Sessiz Vadi (başlangıç, bölge 6): oyuncu güneyden (72,129) doğar, şehir kuzeybatıda (0-44, 0-32).
// Vadiyi doğudan batıya (denize doğru) bir nehir ikiye böler (rv). Köprü kırık: malzemeyle onarılır. Kamplar ve NPC'ler nehrin güney (orman, başlangıç) yakasında; şehir kuzeyde. vl: doğu/batı yamaçlar.
// GÖREV ZİNCİRİ: Nöbetçi Orhan (u4) -> Hurdacı Sabri (u1) -> Yaralı Kazım + Pusu (u0) -> Nuray (u2). Usta Remzi (u3) köprü listesini söyler.
"6":{
 rv:[{w:10,p:[[142,58],[120,58],[96,56],[72,59],[48,57],[26,56],[8,54],[-6,52]]}],
 vl:1,
 c:[
  ["pusu",112,96,3.9],      // 0: Haydut Pususu (düşman, temizlenebilir)
  ["nobet",34,90,.8],      // 1: Nöbetçi Kampı (barışçıl, saldırmaz)
  ["hurda",82,84,2.4],     // 2: Hurdacı Kampı (zararsız)
  ["surv",110,118,0]         // 3: Hayatta Kalanlar Kampı (zararsız)
 ],
 u:[
  [101,92,1.6,"YARALI KAZIM","Burada… burada biraz dinleniyorum. Bacağım…|Haydutlar çantamı aldı. Bir de bandajım yok.|Doğudaki pusuda dört haydut var. Çadırların arkasındaki sandıkta tuhaf bir silah gördüm, semaver gibi bir şey. Tek başına yaklaşma.","cem",
   {n:"Pusuyu Temizle",h:"Haydut Pususu'ndaki dört haydutu temizle, Kazım'a haber ver.",a:"Dört haydut, ikisi silahlı. Çantamı ve bandajlarımı onlar aldı. Pusuyu temizlersen ben de rahat ederim, kimse bu yoldan korkmadan geçer. Yapabilir misin?",r:"Pusu hâlâ ayakta. Dört haydutu da temizlemen lazım.",ok:"Başardın! Allah senden razı olsun. Çantamda eski bir köprü planı vardı, ustalar bilir. Hayatta Kalanlar Kampı'nda Nuray’ın yanında köprü işinden anlayan biri var. Al, bunlar senin.",done:"Bacağım daha iyi. Nuray’a selamımı ilet.",t:"clear",cid:0,rw:{bakir:2,bandaj:5,kalas:20,kontrplak:10,tas:20},xp:90,req:"u1",lock:"Önce Hurdacı Sabri’ye uğra. Haydutlarla baş edebilmen için ondan bir şeyler öğrenmelisin."}],
  [85,87,3.9,"HURDACI SABRİ","Hurdacı derler bana. Şehirden ne çıkarsa alırım.|Nöbetçiler bana güvenir, ben de onlara. Önce onların işini hallet, sonra konuşuruz.","ali",
   {n:"Hurda Malzemesi",h:"8 demir ve 2 bozuk telefon getir, Sabri'ye ver.",a:"Bir makine yapıyorum. Sekiz demir ve iki bozuk telefon lazım, içlerindeki parçaları söküp kullanacağım. Karşılığında dişli ve tel veririm.",r:"Sekiz demir, iki telefon. İkisi de tam olsun.",ok:"Tam istediğim gibi. Al, dişli ve biraz bakır tel. Doğuda Yaralı Kazım yatıyor; haydutlar yüzünden kimse yanına gidemiyor. Ona bir bak, işine yarar.",done:"Alışverişin hayırlısı olsun.",t:"bring",it:{demir:8,telefon:2},rw:{disli:1,bakir:1,celik:10,civi:15,tas:20},xp:60,req:"u4",lock:"Batıdaki Nöbetçi Kampı’nda Orhan diye biri var, onun işini bitirmeden seninle iş yapmam. Beni oradan tanır."}],
  [113,121,0,"NURAY","Şehre mi gidiyorsun? Nehrin köprüsü kırık. Kampımda köprü işinden anlayan biri var: Usta Remzi. Köprüyü onarmak istiyorsan ona sor, sana yardımcı olacak. Karşıda bir radyo bulabilirsin, çay ocaklarına, marketlerin dolaplarına bak.|Biz hayatta kalanlarız. Nehrin bu yakasındayız ama geceleri yine çok ses duyuyoruz.","hat",
   {n:"Çocuklara Kıyafet",h:"8 kumaş getir, Nuray'a ver.",a:"Çocukların üstü başı paramparça, kış da yaklaşıyor. Sekiz kumaş getirirsen onlara kıyafet dikerim. Karşılığında sana okul çantası veririm.",r:"Sekiz kumaş. Çocuklar soğukta kalmasın.",ok:"Çocuklar çok sevinecek. Bu çanta artık senin. Köprü için Usta Remzi’ye git, bize yardım ettin, o da sana yardım edecek.",done:"Radyoyu bulursan bize de haber ver.",t:"bring",it:{kumas:8},rw:{okulCanta:1,kalas:20,kontrplak:20,celik:10,tas:20},xp:70,req:"u0",lock:"Haydutlar yüzünden kamp çok tedirgin. Yaralı Kazım’a ulaşıp pusuyu temizlersen sana yardım edebilirim."}],
  [106,114,2.4,"USTA REMZİ","Köprüyü soruyorsan buradayım evladım.","cem",{brg:1}],
  [31,93,.6,"NÖBETÇİ ORHAN","Dur, dur! Silahı indir, ateş etmeyeceğiz.|Biz nehrin kıyısını gözetliyoruz. Dünden beri zombiler suya dalıp gidiyor, ama ne zaman köprüye gelirler bilemiyoruz.|Telsizimizin pili bitti, fener de yok. Gözümüz kör gibi.","ali",
   {n:"Nöbetçi Malzemesi",h:"3 pil ve 4 konserve getir, Nöbetçi Orhan’a ver.",a:"Telsiz çalışmazsa kampı uyaramayız. Üç pil ve nöbet için dört konserve getirirsen sana yardım ederim, silah için de mermi veririm.",r:"Üç pil, dört konserve. Pil olmadan telsiz susuyor.",ok:"Sağ ol! Telsiz çalıştı. Al şu mermileri. Doğuda Hurdacı Sabri var; telsiz parçalarını o satar, ona selam söyle.",done:"Nöbet bende, rahat ol.",t:"bring",it:{pil:3,konserve:4},rw:{mermi:15,kalas:15,civi:15},xp:50}]
 ]
}
};
// Test: oyunu ?harita=yerel ile açınca düzenleyicinin tarayıcıya kaydettiği harita kullanılır.
window.MAPOFF_VER=2;
window.MAPOFF=[0,1,2,3,4,8,9,10,11,12,13,14,15]; // kapatilan bolgeler (dunya haritasinda yok, gecit yok)
(function(){try{if(/[?&]harita=yerel/.test(location.search)){var o=JSON.parse(localStorage.getItem('mz_mapov')||'null');if(o)window.MAPOV=o;var f=JSON.parse(localStorage.getItem('mz_mapoff')||'null');if(f)window.MAPOFF=f}}catch(e){}})();
