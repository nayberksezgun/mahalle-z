// El yapımı harita verisi. Bu dosyayı harita.html düzenleyicisi üretir ("Dışa aktar"); elle düzenleme.
// Biçim: window.MAPOV = { "<bölge no>": { b:[binalar], n:[ağaç/kaya], k:[toplanabilir], p:[göller], c:[[kampTürü,x,z,yaw]], u:[[x,z,yaw,ad,"cümle|cümle",görünüm,görev?]], t:[[satır,sütun,uzunluk,zemin]] } }
// Bir bölge burada varsa, buradaki listeler rastgele/varsayılan yerine kullanılır; eksik anahtarlar (b, n, k, p, t) o bölgede yine rastgele/varsayılan üretilir.
// Ada (Burgaz) varsayılanı isle.js içindedir.
// NPC görevi (7. eleman): {n:ad, h:ipucu, a:istek, r:hatırlatma, ok:teşekkür, done:bitince, t:'bring'|'clear', it:{eşya:adet}, cid:kampNo (c listesindeki sıra), rw:{eşya:adet}, xp, req:önce bitmesi gereken NPC no ('u4'), lock:kilitliyken söylediği}
// Özel: {brg:1} = köprü ustası (köprü malzeme listesini söyler).
window.MAPOV_VER=9; // harita düzenleyici: bu sayı değişince tarayıcıdaki eski kayıt yerine bu dosya kullanılır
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
 l:[[30.5,13.5,"Belediye Telsiz Odası",{atlasKayit:1}]], // Atlas'ın 1. kaydı (şehir, nehrin karşısı)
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
,
// Korkuteli (bölge 7, hikâye parseli 2): kasaba kuzeybatıda (0-44, 0-61), geçit batıdan (Sessiz Vadi). Sokaklar x=13.5/30.5 ve z=13.5/30.5/47.5 üzerinde.
// GÖREV ZİNCİRİ: Bekçi Salih (u0: barikat > Kara Bayrak izi), Gülay (u1: eczane > ilaç listesi > karanlık sokak), Hasan Usta (u2: sigortalar > jeneratör yakıtı > kablo hattı).
"7":{
 l:[[62,31,"Kilitli Depo",{depoListe:1,konserve:2,mermi:6}]],  // karakol deposu (Salih'in 3. görevi)
 c:[
  ["pusu",13.5,47.5,0],     // 0: Eczaneyi saran haydutlar (Gülay)
  ["karakol",62,26,1.5]     // 1: Terk edilmiş karakol, Kara Bayrak izi (Salih)
 ],
 u:[
  [8,30.5,1.57,"SOKAK BEKÇİSİ SALİH","Dur bakalım. Buralar bir zamanlar sessiz bir kasabaydı, şimdi barikatlar ve karanlık sokaklar var.|Elektrik gitti, sesler çoğaldı. Gece kimse dışarı çıkmıyor.","cem",[
   {n:"Barikat",h:"6 kalas getir, Salih'e ver.",a:"Giriş barikatı çürüdü. Geceleri o yoldan bir şey geçerse bütün kasaba uyanır. Altı kalas getirirsen yeniden çakarım.",r:"Altı kalas. Hâlâ eksik.",ok:"Sağlam oldu. Artık geceleri yola bakmayı bırakabilirim. Şunlar senin.",done:"Barikat ayakta. Gece rahat uyuyorum.",t:"bring",it:{kalas:6},rw:{konserve:2,mermi:6},xp:40},
   {n:"Kara Bayrak izi",h:"Doğudaki terk edilmiş karakolu temizle, Salih'e haber ver.",a:"Duvarlarda kara bayrak çizilmiş. Kara Bayrak adlı bir takım buraya uğrayıp karakolu üs yapmış. Orada ne aradıklarını bilmek isterim.",r:"Karakolda hâlâ onlar var.",ok:"Demek bayrağı oraya astılar. Bu kasabayı da aradılar demek. Atlas diye birini sordular mı, bilmiyorum.",done:"Karakol temizlendi, kasaba biraz rahatladı.",t:"clear",cid:1,req:"u0",lock:"Önce barikatı onaralım.",rw:{bandaj:2,mermi:10,konserve:1},xp:70},
   {n:"Karakol deposu",h:"Karakol civarındaki kilitli depodan Kara Bayrak listesini bul, Salih'e ver.",a:"Karakolun arkasında kilitli bir depo var. Kara Bayrak oradan bir şey almış, listesi de içeride kalmış olmalı. Temiz karakola girip depoyu aç, listeyi getir.",r:"Karakolun deposunda bir liste olmalı.",ok:"Bunlar kablo, yakıt ve harita. Hattı kimin denize çektiğini soruyorlar. Atlas'ı aradıkları belli.",done:"Liste bende. Ne yapacağımı düşünüyorum.",t:"bring",it:{depoListe:1},req:"u0.1",lock:"Önce karakolu temizleyelim.",rw:{mermi:12,bandaj:2,fener:1},xp:90}
  ]],
  [13.5,38,3.14,"GÜLAY","Eczanemin vitrinine bir daha bakmadım. Camlar kırıldı, raflar boşaldı.|İlaç yok, ama ağrı kesici niyetine sohbet var. Otur, anlat.","zey",[
   {n:"Eczaneyi sar",h:"Güneydeki eczaneye yerleşen haydutları temizle, Gülay'a haber ver.",a:"Eczaneye birkaç adam yerleşmiş. İçeride kalan ilaçlar hâlâ benim sayılır. Onları dışarı atabilir misin?",r:"Eczane hâlâ onların elinde.",ok:"İşte raflarım. Boş ama benim.",done:"Eczane yeniden benim. Raflar boş ama benim.",t:"clear",cid:0,rw:{bandaj:2,su:2},xp:50},
   {n:"İlaç listesi",h:"4 bandaj ve 3 su getir, Gülay'a ver.",a:"Hasan Usta'nın dizi kötü, çocuklardan biri ateşli. Dört bandaj ve üç su getirirsen kendi ilacımı yaparım.",r:"Dört bandaj, üç su.",ok:"Bu işe yarar. Al, bu ilk yardım çantası sende dursun.",done:"İlaçlar yerini buldu.",t:"bring",it:{bandaj:4,su:3},rw:{ilkYardim:1},xp:50},
   {n:"Karanlık sokak",h:"1 el feneri ve 2 pil getir, Gülay'a ver.",a:"Alt mahalle karanlıkta kaldı. Oradaki yaşlılar dışarı çıkamıyor. Bir el feneri ve iki pil getirirsen sokak sokak dolaşıp onlara bakarım.",r:"Bir el feneri, iki pil.",ok:"Alt mahalle seni sordu. Yaşlılar dua ediyor; ben fenerin pilini sayıyorum.",done:"Alt mahallede yine fener yanıyor.",t:"bring",it:{fener:1,pil:2},rw:{konserve:3,su:2},xp:60}
  ]],
  [30.5,22,3.14,"HASAN USTA","Kablo yalan söylemez. Direk eğri durursa kablo gerilir, kopar, o kadar.|Ben burada trafoya bakıyorum. Eski işim.|Elektrik gelirse kasaba ayağa kalkar. Gelmezse bu karanlıkta herkes birbirini yer.","ali",[
   {n:"Sigortalar",h:"4 demir ve 4 bakır tel getir, Hasan Usta'ya ver.",a:"Sigorta kutularının içi yanmış. Dört demir ve dört bakır telden yenisini yaparım. Bakır telde ince iş var, sen toparla.",r:"Dört demir, dört bakır tel. Daha fazlasını yapamam.",ok:"Sigorta tamam. Bakalım hat tutacak mı.",done:"Sigortalar yerinde.",t:"bring",it:{demir:4,bakir:4},rw:{konserve:2,pil:2},xp:60},
   {n:"Jeneratör yakıtı",h:"2 jeneratör yakıtı getir, Hasan Usta'ya ver.",a:"Trafoyu çalıştırmadan önce jeneratörle hattı denemem lazım. İki bidon yakıt lazım. Şehirdeki benzinlik, depo, garaj, bir yerlerde bulursun.",r:"İki bidon yakıt, ikisi de dolu olsun.",ok:"Güzel. Jeneratör homurdandı. Hat ölü değil, sadece uyuyor.",done:"Jeneratör hazır.",t:"bring",it:{yakit:2},req:"u2",lock:"Önce sigortaları yenileyelim.",rw:{mermi:8,bandaj:1},xp:80},
   {n:"Kablo hattı",h:"4 ince ip ve 4 bakır tel getir, Hasan Usta'ya ver.",a:"Direkler arasındaki kablo koptu. Dört ince ip ve dört bakır telle yeniden çekerim. Bu iş bitince trafo çalışır.",r:"Dört ince ip, dört bakır tel.",ok:"Hat bağlandı. Kablo yalan söylemez dedim, bu sefer doğruyu söyledi. Şimdi trafoyu çalıştırmak kaldı. Ama ses duyan gelir, hazır ol.",done:"Hat bağlı. Trafoyu çalıştırmaya hazırız.",t:"bring",it:{ip:4,bakir:4},req:"u2.1",lock:"Önce jeneratörü deneyelim.",rw:{pil:4,fener:1,bandaj:2,jenParca:1},xp:120},
   {n:"Trafoyu çalıştır",h:"Trafoyu çalıştır. Üç dalga zombiye karşı Hasan'ı ve trafoyu koru.",a:"Şalteri kaldırınca ses çıkar, ses de ne varsa çeker. Üç dalga bekle. Ben şalterdeyim, sen kapıyı tut.",b:"Şalter elimde. Kapıyı tutabilecek misin?",r:"Kapıyı bırakma!",ok:"Başardık! Duydun mu? Kasaba uyandı.",done:"Trafo çalıştı. Kasaba bir dakikalığına ışığa kavuştu.",t:"wave",req:"u2.2",lock:"Önce kabloyu bağlayalım.",rw:{konserve:3,mermi:12,bandaj:3},xp:160,fin:"korkuFin"},
   {n:"Atlas'ın kaydı",h:"Hasan Usta'yla konuş: trafo odasında sana sakladığı bir şey var.",a:"Kardeşin buradan geçti, trafoda bir gece kaldı. Bunu bıraktı: “Peşimden gelen olursa ver.” Dinlemek ister misin?",done:"Hat kuzeye iniyor, Panematikos’a. Kablo yalan söylemez.",req:"u2.3",t:"rec",rec:2,xp:100}
  ]]
 ]
}
,
// Panematikos (bölge 3, hikâye parseli 3): sanatoryum köyü, kasaba x 44-122, z 41-119; giriş güney kenardan (Korkuteli). Sokaklar x=57.5/74.5/91.5/108.5, z=54.5/71.5/88.5/105.5.
// GÖREV ZİNCİRİ: Yusuf (u0: güven > kuyu > bahçe kapısı > battaniye), Dr. Nevin (u1: ilaç dolabı > yanık koğuş > elektrik > arşiv > kaçış > Atlas'ın kaydı).
"3":{
 c:[
  ["pusu",74.5,88.5,0],      // 0: kuyuyu saran zombi/haydut kampı (Yusuf)
  ["karakol",100,50,1.5]     // 1: Yanık koğuş (Dr. Nevin)
 ],
 l:[
  [57.5,112,"Bekçi Evi",{sanKey:1,konserve:1}],
  [74.5,54.5,"İlaç Dolabı",{ilacKutu:1}],[91.5,54.5,"İlaç Dolabı",{ilacKutu:1}],[108.5,64,"İlaç Dolabı",{ilacKutu:1}],
  [57.5,71.5,"Arşiv Rafı",{hastaDosya:1}],[74.5,71.5,"Arşiv Rafı",{hastaDosya:1}],[108.5,71.5,"Arşiv Rafı",{hastaDosya:1}],[74.5,105.5,"Arşiv Rafı",{hastaDosya:1}],[108.5,105.5,"Arşiv Rafı",{hastaDosya:1}]
 ],
 u:[
  [57.5,98,3.14,"YUSUF","Dur! Orada kal. Gece kimseye kapı açmıyoruz. Sana da.|Çocuklar içeride. Bir yabancı iyi haber getirmez.|Ama senin yürüyüşün başka. Kovalayan yok mu arkanda?","cem",[
   {n:"Yusuf'un güveni",h:"4 konserve ve 2 su getir, Yusuf'a ver.",a:"Çocuklar iki gündür aç. Dört konserve ve iki su getirirsen sana güvenirim.",r:"Dört konserve, iki su.",ok:"Çocuklar yedi. İçeri girebilirsin.",done:"Çocuklar sana güveniyor.",t:"bring",it:{konserve:4,su:2},rw:{bandaj:2,mermi:6},xp:50},
   {n:"Su kuyusu",h:"Köy kuyusunu saran kampı temizle, Yusuf'a haber ver.",a:"Kuyunun başında bir şey var. Bir zombi sürüsü, belki de kötü adamlar. Suya gidemiyoruz. Temizler misin?",r:"Kuyu hâlâ kapalı.",ok:"Su akıyor. Sonunda içebiliriz.",done:"Kuyu açık. Çocuklar sudan korkmuyor artık.",t:"clear",cid:0,req:"u0",lock:"Önce çocukları doyuralım.",rw:{su:3,konserve:2},xp:70},
   {n:"Bahçe kapısı",h:"Bekçi Evi'ndeki sandıktan sanatoryum bahçe kapısı anahtarını bul, Yusuf'a ver.",a:"Sanatoryumun bahçe kapısı kilitli. Anahtar bekçinin evinde, köyün güneyinde. Bulursan sana yolu gösteririm.",r:"Bekçi Evi'nde bir anahtar olmalı.",ok:"Bu bahçe kapısının anahtarı. İçeride Dr. Nevin var, revirde. Ona güven.",done:"Anahtar sende, kapı açık.",t:"bring",it:{sanKey:1},req:"u0.1",lock:"Önce kuyuyu açalım.",rw:{bandaj:1,mermi:8},xp:70},
   {n:"Çocuklara battaniye",h:"6 kumaş getir, Yusuf'a ver.",a:"Çocuklar üşüyor. Altı kumaş getirirsen battaniye dikerim. Dönüşte seni daha rahat karşılarım.",r:"Altı kumaş.",ok:"Battaniyeler hazır. Çocuklar seni anlatıyor.",done:"Çocuklar sıcak.",t:"bring",it:{kumas:6},req:"u0.2",lock:"Önce anahtarı bulalım.",rw:{konserve:3,su:2},xp:60}
  ]],
  [91.5,75,3.14,"DR. NEVİN","Sen kimsin? Seni Yusuf mu gönderdi?|Ben burada doktordum. Şimdi bir şeyin bekçisiyim.|Biz tedavi ettiğimizi sanıyorduk.","zey",[
   {n:"İlaç dolabı",h:"Köydeki 3 ilaç dolabından 3 ilaç kutusu topla, Dr. Nevin'e ver.",a:"Kaçarken herkes revirden bir şey kaptı. Dolapların üçü köyde kaldı. Üç kutu getir.",r:"Üç ilaç kutusu.",ok:"Etiketleri silik ama içlerinde işe yarar şeyler var. Sağ ol.",done:"İlaçlar yerinde.",t:"bring",it:{ilacKutu:3},req:"u0.2",lock:"Önce bahçe kapısını aç, sonra konuşuruz.",rw:{ilkYardim:1,bandaj:3},xp:70},
   {n:"Yanık koğuş",h:"Kuzeydeki yanık koğuşu temizle, Dr. Nevin'e haber ver.",a:"Yanık koğuşta bir şey kaldı. Yıllardır orada. Temizlersen arşive yol açılır.",r:"Koğuş hâlâ dolu.",ok:"Gördün mü? İsimleri gördün mü?",done:"Koğuş temiz.",t:"clear",cid:1,req:"u1",lock:"Önce ilaçları getir.",rw:{bandaj:2,mermi:10,konserve:2},xp:100,fin:"panFin"},
   {n:"Elektrik",h:"1 jeneratör parçası (Hasan Usta'dan) ve 1 jeneratör yakıtı getir, Dr. Nevin'e ver.",a:"Bodrumdaki jeneratör parçasız çalışmaz. Korkuteli'de Hasan Usta'dan aldığın parça işe yarar. Bir de yakıt.",r:"Bir jeneratör parçası, bir yakıt.",ok:"Jeneratör çalıştı. Arşivin ışığı yanıyor.",done:"Elektrik geri geldi.",t:"bring",it:{jenParca:1,yakit:1},req:"u1.1",lock:"Önce koğuşu temizle.",rw:{pil:2,fener:1},xp:90},
   {n:"Arşiv",h:"Köydeki 5 arşiv rafından 5 hasta dosyası topla, Dr. Nevin'e ver.",a:"Dosyaları da köylüler saklamış, yakacak diye. Beş dosya bul. Kayıtta bir şey saklıyorlar.",r:"Beş hasta dosyası.",ok:"Hepsi aynı iki işaret: B-7. Burası yalnız bir sanatoryum değilmiş.",done:"Arşiv elimizde.",t:"bring",it:{hastaDosya:5},req:"u1.2",lock:"Önce elektriği getirelim.",rw:{mermi:12,bandaj:3,konserve:3},xp:120},
   {n:"Kaçış",h:"Alarm çalacak. Üç dalga zombiyi karşıla, Dr. Nevin'i koru.",a:"Dosyaları arşiv odasına geri koyunca kapı kilitlenir, alarm çalar. Üç dalga gelir. Ben kapıdayım, sen dayan.",b:"Alarm başlayınca kapı kilitlenir. Hazır mısın?",r:"Koridoru tut!",ok:"Başardık. Alarm sustu.",done:"Sanatoryumdan çıktık.",t:"wave",wid:"u1",req:"u1.3",lock:"Önce arşivi topla.",rw:{konserve:3,mermi:14,bandaj:3},xp:160},
   {n:"Atlas'ın kaydı",h:"Dr. Nevin'le konuş: arşiv odasında Atlas'ın kaydı var.",a:"Arşiv odasında bir kayıt cihazı var. Üstünde senin adın yazıyor. Dinlemek ister misin?",done:"Kayıt sende. Ben kalıyorum; birilerinin bu adları hatırlaması lazım.",req:"u1.4",t:"rec",rec:3,xp:100}
  ]]
 ]
},
// Fabrika (bölge 2, parsel 4): Kara Bayrak üssü, giriş doğu kenardan (Panematikos), kapı z=33 veya 89
"2":{
 c:[["pusu",100,110,0]],
 u:[
  [138,46,3.14,"DENİZ","Yaklaşma! ...Tamam, silahın yok. Bora seni içeri aldıysa konuşuruz.|Bacadaki telsiz benim. Atlas diye birinin bütün yayınlarını kaydediyorum.|Bu adam ya deli ya da buradaki tek dürüst kişi.","zey",[
   {n:"Kırık anten",h:"3 bakır tel ve 2 ip getir, Deniz'e ver.",a:"Anten çatıdan kopmuş. Üç bakır tel, iki ip. Onarırsam Atlas’ı yine duyarız.",r:"Üç bakır tel, iki ip.",ok:"Anten yerinde. Kanal açıldı.",done:"Anten çalışıyor.",t:"bring",it:{bakir:3,ip:2},rw:{pil:2,mermi:8},xp:70},
   {n:"Yayın kayıtları",h:"3 pil getir, Deniz'e ver.",a:"Kayıt cihazı pil yiyor. Üç pil getirirsen eski bantları da dinleteceğim.",r:"Üç pil.",ok:"Bantlar hazır. Biraz sonra sana çalacağım.",done:"Bantlar sırada.",t:"bring",it:{pil:3},req:"u0",lock:"Önce anteni onaralım.",rw:{konserve:2,bandaj:2},xp:70},
   {n:"Bacadaki yayın",h:"Deniz'le konuş: Atlas'ın yayınlanmamış bandını dinle.",a:"Gece oldu. Çatıya çıkalım. Sana bir şey çalacağım.",done:"Son yayın Kurt Deresi’nden geldi. Yenisi gelince seni ilk ben çağırırım.",req:"u0.1",t:"rec",rec:4,xp:120}
  ]],
  [118,60,3.14,"REİS BORA","Sen buraya nasıl girdin?|Ben kötü adam değilim. Sadece en son ölen olmak istiyorum.|Burada herkes bir şey arıyor. Önce işe yarar mısın, onu göreyim.","cem",[
   {n:"Sınav: yakıt",h:"3 jeneratör yakıtı getir, Bora'ya ver.",a:"Tanker kamyon boş. Üç yakıt getirirsen seni dinlerim.",r:"Üç yakıt.",ok:"Fena değil. Devam.",done:"Yakıt tamam.",t:"bring",it:{yakit:3},rw:{mermi:10,konserve:2},xp:80},
   {n:"Sınav: depo",h:"Zombi dolu depoyu temizle, Bora'ya haber ver.",a:"Depo kapısı kilitli, içi dolu. Temizlersen güvenirim.",r:"Depo hâlâ dolu.",ok:"Depoyu temizledin. Artık içeridesin.",done:"Depo bizim.",t:"clear",cid:0,req:"u1",lock:"Önce yakıt sınavını geç.",rw:{mermi:12,bandaj:2,yakit:1},xp:100},
   {n:"Gece saldırısı",h:"Sürü fabrikaya akıyor. Kara Bayrak'la birlikte savun.",a:"Gece sürü gelecek. Adamlarım kapıda, sen yanımda. Hazır mısın?",b:"Adamlarım yerinde. Sen de yerini al.",r:"Avluyu tut!",ok:"Birlikte savunduk. Sana güvenebilirim. Ana Merkez’i birlikte arayalım. Düşün.",done:"Teklifim açık.",t:"wave",wid:"u1",req:"u1.1",lock:"Önce depoyu temizle.",rw:{mermi:16,bandaj:3,konserve:3,yakit:2},xp:160}
  ]]
 ]
},
// ===== FAZ 3: Kurt Deresi (bölge 1), Sisli Koru (bölge 0), Karanlık Koru (bölge 4) =====
// Kurt Deresi: giriş doğu kenardan (Fabrika, z 13-31). Ayşe Nine (u0) > Röle kulesi (u1). Batı kapısı kafile hazır olunca açılır.
"1":{
 c:[
  ["pusu",140,66,0],        // 0: köpek sürüsü (Ayşe Nine)
  ["karakol",110,126,1.5]   // 1: kule yolu
 ],
 u:[
  [150,28,3.14,"AYŞE NİNE","Kapıyı çalmadan girene çay vermem. Sen çaldın.|Tek başıma yaşıyorum. Derenin sesi iyi geliyor.|Şuradaki tabureyi görüyorsun. Kimse oturmaz.","zey",[
   {n:"Çay için odun",h:"3 kalas ve 2 su getir, Ayşe Nine’ye ver.",a:"Soba sönmek üzere. Üç kalas, iki su getirirsen çay koyarım.",r:"Üç kalas, iki su.",ok:"Otur, çay hazır. Hayır, o taburede değil.",done:"Çay hep sıcak burada.",t:"bring",it:{kalas:3,su:2},rw:{konserve:2,bandaj:1},xp:50,fin:"bardakSahne"},
   {n:"Vahşi köpekler",h:"Derede saldıran köpek sürüsünü savuştur, Ayşe Nine’ye haber ver.",a:"Dere kenarında bir köpek sürüsü var. Kuzuları da kapıyı da yiyorlar. Savuşturur musun?",r:"Köpekler hâlâ dolaşıyor.",ok:"Sesleri kesildi. Kuş sesi duyuyorum, yıllar oldu.",done:"Dere sakin.",t:"clear",cid:0,req:"u0",lock:"Önce çayını iç, sonra konuşuruz.",rw:{bandaj:2,mermi:8},xp:70},
   {n:"Kule yolu",h:"Röle kulesine giden eski askeri yolu temizle, Ayşe Nine’ye haber ver.",a:"Tepedeki kuleye eski bir askeri yol çıkar. Orada bir şey kımıldıyor. Kardeşin de o yöne baktı.",r:"Yol hâlâ kapalı.",ok:"Kuleye yol açıldı. Kardeşin oradan telsizle konuşurdu.",done:"Kule yolu açık.",t:"clear",cid:1,req:"u0.1",lock:"Önce köpekleri savuştur.",rw:{mermi:10,konserve:2},xp:80},
   {n:"Ayşe Nine’yi uyar",h:"2 konserve ve 2 kumaş getir, Ayşe Nine’ye ver; ona tahliyeyi anlat.",a:"Yüzün solgun. Kuleden ne duydun?|Anlıyorum. Burası güvenli kalmayacak. İki konserve, iki kumaş getir; kafile geçerken yanıma alırım.",r:"İki konserve, iki kumaş.",ok:"Giderim evladım. Ocağı bırakmam ama kafile geçerken beni alırlar.",done:"Kardeşin ormana girdi. Sisin içine.",t:"bring",it:{konserve:2,kumas:2},req:"u1.1",lock:"Önce kuleye çık, telsizi dinle.",rw:{konserve:3,kumas:2},xp:80}
  ]],
  [60,112,3.14,"RÖLE KULESİ","Kulenin telsiz masası. Tozlu bir ekran, kopuk bir anten kablosu.|Akünün kutbunda yeşil pas var.|Biri son zamanlarda buraya oturmuş.","cem",[
   {n:"Akü",h:"2 pil ve 2 demir getir, kule telsizi için.",a:"Telsizin aküsü bitmiş. İki pil, iki demir kelepçeyle yeniden bağlanır.",r:"İki pil, iki demir.",ok:"Akü yerinde. Ekran kendiliğinden yandı.",done:"Telsiz çalışıyor.",t:"bring",it:{pil:2,demir:2},req:"u0.2",lock:"Önce kule yolunu temizle.",rw:{mermi:6,bandaj:1},xp:60},
   {n:"Uyarı yayını",h:"Kule telsizinde Atlas’ın ham kaydını dinle.",a:"Telsiz kendiliğinden çalışıyor. Kayıtta Atlas’ın sesi var. Dinlemek ister misin?",done:"Telsiz sustu. Hat açık, ama artık seni biri dinliyor.",req:"u1",t:"rec",rec:5,xp:120},
   {n:"İlk saldırı",h:"Telsiz sinyali sürüyü çekti. Üç dalgaya dayan.",a:"Anten çalışınca sürü kuleye akıyor. Üç dalga bekle.",b:"Sinyal ses çıkardı. Hazır mısın?",r:"Kuleyi tut!",ok:"Sürü dağıldı. Telsiz hâlâ ayakta.",done:"Kule sağlam.",t:"wave",wid:"u1",req:"u1.1",lock:"Önce kaydı dinle.",rw:{mermi:14,bandaj:3,konserve:2},xp:150},
   {n:"Kampı topla",h:"2 pil getir, kamp telsiziyle Murat’a seslen.",a:"Kamp telsizinden Murat’a seslen: kampı toplasın. Yolu açtın, kafile bu gece Sessiz Vadi’den çıkar. Telsiz için iki pil lazım.",r:"İki pil.",ok:"Murat: “Anlaşıldı. Hatice’yle Elif’i alıp çıkıyoruz.” Kafile yola çıktı.",done:"Kafile yolda. Sisli Koru’ya git.",t:"bring",it:{pil:2},req:"u1.2",lock:"Önce kuleyi savun.",rw:{konserve:3,bandaj:2},xp:100,fin:"kampiTopla"}
  ]]
 ]
},
// Sisli Koru: giriş doğu kenardan (Kurt Deresi, z 35-70). Muhtar Fikret (u0). Çıkış güney kenardan (Karanlık Koru).
"0":{
 c:[["pusu",70,116,0]],   // 0: sisin içindeki sürü (yoklamada eksik)
 l:[
  [138,62,"Ateş Otu",{atesOtu:1}],[112,144,"Ateş Otu",{atesOtu:1}],[42,40,"Ateş Otu",{atesOtu:1}]
 ],
 u:[
  [96.5,89,3.14,"MUHTAR FİKRET","Dur! Adını söyle. Burada herkes bir ses duyar, kimin sesi olduğunu kimse bilmez.|Yayla sürüye düşünce halkımı buraya kaçırdım. Listemde on dört kişi var.|Her şeyin bir listesi olmalı. Listede olmayan kurtulmaz.","cem",[
   {n:"Fikret’in grubu",h:"4 konserve ve 3 su getir, Muhtar Fikret’e ver.",a:"Grup iki gündür aç. Dört konserve, üç su getirirsen adını listeme yazarım.",r:"Dört konserve, üç su.",ok:"Adın listede. Dur, sana bir şey göstermem lazım.",done:"Liste elimde.",t:"bring",it:{konserve:4,su:3},rw:{bandaj:2,mermi:8},xp:60,fin:"yoklamaSahne"},
   {n:"Yoklamada eksik",h:"Sisin içindeki sürüyü temizle, kayıp 2 kişiyi getir; Fikret’e haber ver.",a:"Yoklamada iki kişi cevap vermedi. Batıda sisin içinde bir sürü var. Temizle, onları getir.",r:"Sürü hâlâ orada.",ok:"İkisi de sağ. Üşümüşler, o kadar.",done:"Yoklama tam.",t:"clear",cid:0,req:"u0",lock:"Önce grubun karnını doyuralım.",rw:{ilkYardim:1,konserve:2},xp:80},
   {n:"Ateş otu",h:"Sisli bataklıktan 3 ateş otu topla, Fikret’e ver.",a:"Yaralı çocuğa ateş otu lazım. Bataklıkta yetişir. Üç demet getir.",r:"Üç demet ateş otu.",ok:"Ateşi düşüyor. Sağ ol.",done:"Çocuk iyileşiyor.",t:"bring",it:{atesOtu:3},req:"u0.1",lock:"Önce kayıp iki kişiyi getir.",rw:{bandaj:3,su:2},xp:70},
   {n:"Sisin içindekiler",h:"Gece ağıla yaklaşan görünmez sürüye karşı üç dalgaya dayan.",a:"Geceleri ağıla görünmez bir sürü yaklaşıyor. Fener yak, üç dalgayı karşıla.",b:"Fener yandı. Hazır mısın?",r:"Ağılı tut!",ok:"Sis yeniden sustu. Teşekkürler.",done:"Ağıl güvende.",t:"wave",wid:"u0",req:"u0.2",lock:"Önce ateş otunu getir.",rw:{mermi:14,bandaj:3,konserve:2},xp:150},
   {n:"Toplanma yeri",h:"6 kalas ve 3 ip getir, Fikret’e ver.",a:"Gruba korunaklı bir ağıl kuracağım. Altı kalas, üç ip yeter.",r:"Altı kalas, üç ip.",ok:"Ağıl sağlam. Herkes sığıyor.",done:"Toplanma yeri hazır.",t:"bring",it:{kalas:6,ip:3},req:"u0.3",lock:"Önce geceyi atlat.",rw:{konserve:3,su:2},xp:90},
   {n:"Emanet kaset",h:"Fikret’le konuş: Atlas’ın emanet bıraktığı kaseti dinle.",a:"Defterimde senin için bir satır var. Atlas bir kaset emanet etti. Dinlemek ister misin?",done:"Kaset sende. Fikret defterine bir çizgi çekti.",req:"u0.4",t:"rec",rec:6,xp:120},
   {n:"Hermes noktası",h:"2 pil getir, sisin ortasındaki açıklığa bakalım.",a:"Sisin ortasındaki açıklığa bir şey iniyor. Fenerimin pili bitti. İki pil getir, birlikte bakalım.",r:"İki pil.",ok:"Fener yandı. Bakalım ne inmiş.",done:"Açıklığa bir daha gitmeyeceğim.",t:"bring",it:{pil:2},req:"u0.5",lock:"Önce kaseti dinle.",rw:{mermi:6},xp:100,fin:"hermesNokta"},
   {n:"Çoban yolu",h:"2 ip getir, çoban yolunu kafile için işaretle.",a:"Grubu çoban yoluna çıkarmam gerek. Taş yığınlarını iple bağlayıp yolu işaretleyeceğim. İki ip getir.",r:"İki ip.",ok:"Yol işaretlendi. Kardeşin kara ormana girdi. Orası kapalıydı, kendisi açtı.",done:"Biz yaylada bekleriz. Listeyi ben tutarım.",t:"bring",it:{ip:2},req:"u0.6",lock:"Önce açıklığa bakalım.",rw:{konserve:3,bandaj:2,mermi:10},xp:120,fin:"ciobanYolu"}
  ]]
 ]
},
// Karanlık Koru: giriş kuzey kenardan (Sisli Koru, x 49 veya 120). Yeni NPC yok: nöbetçinin defteri (u0) konuşur.
"4":{
 c:[
  ["karakol",94,52,1.5],   // 0: askeri depo nöbet kulübesi
  ["pusu",122,90,0]        // 1: zırhlı zombiler
 ],
 l:[
  [64,64.5,"Askeri Sandık",{mermi:14,bandaj:2}],[28,76,"Askeri Sandık",{mermi:12,pil:3}],
  [24,44,"Gözetleme Kamerası",{kameraKayit:1}],[152,104,"Gözetleme Kamerası",{kameraKayit:1}],[28,134,"Gözetleme Kamerası",{kameraKayit:1}]
 ],
 u:[
  [72,94,3.14,"NÖBETÇİ DEFTERİ","Gözetleme kulesi. Nöbet koltuğunda, kulaklığı takılı bir asker ölmüş.|Önünde çentikle dolu bir defter. Kamyon geçişlerini saymış.|Son sayfada titrek bir yazı: “Bugün on bir. Saymayı bırakıyorum.”","ali",[
   {n:"Askeri depo",h:"Depoyu koruyan nöbet kulübesini temizle, deftere bak.",a:"Defterdeki krokiye göre bir depo var. Önündeki nöbet kulübesini temizlemeden açılmaz.",r:"Nöbet kulübesi hâlâ dolu.",ok:"Depo açıldı. Mermi ve batarya var.",done:"Depo boş.",t:"clear",cid:0,rw:{mermi:14,pil:3,bandaj:2},xp:90},
   {n:"Ağır zombi",h:"Zırhlı (eski asker) zombi grubunu indir.",a:"Defterin ortasında bir not: “Ağır olanlar doğuda toplanıyor.” Onları indir.",r:"Zırhlılar hâlâ ayakta.",ok:"Ağır adımlar kesildi. Orman biraz nefes aldı.",done:"Doğu sessiz.",t:"clear",cid:1,req:"u0",lock:"Önce depoyu aç.",rw:{mermi:16,bandaj:3},xp:110},
   {n:"Gözetleme ağı",h:"3 gözetleme kamerasının kaydını topla, deftere getir.",a:"Defterin arkasında üç kameranın yeri çizili. Kayıtlarını topla.",r:"Üç kamera kaydı.",ok:"Kayıtlar tamam. Biri gece çekilmiş.",done:"Kayıtlar elinde.",t:"bring",it:{kameraKayit:3},req:"u0.1",lock:"Önce ağır zombileri indir.",rw:{pil:2,konserve:2},xp:100,fin:"kameraSahne"},
   {n:"Kulenin kaydı",h:"Kulenin kayıt cihazında Atlas’ın kaydını dinle.",a:"Kulenin kayıt cihazı kulaklığa bağlı. Üstünde Atlas’ın sesi var. Dinlemek ister misin?",done:"Cihaz sustu.",req:"u0.2",t:"rec",rec:7,xp:120},
   {n:"Hermes noktası",h:"6 mermi getir, kuledeki telsiz için hazırlan.",a:"Kulenin telsizi kendiliğinden çalıyor. Hazır ol: altı mermi getir.",r:"Altı mermi.",ok:"Telsiz çalıyor. Dinle.",done:"Telsiz sustu.",t:"bring",it:{mermi:6},req:"u0.3",lock:"Önce kaydı dinle.",rw:{bandaj:2},xp:90,fin:"karanlikHermes"},
   {n:"Ormandan çıkış",h:"Gece kaçışı: takipçileri at, şafakta sırta çık.",a:"Takipçiler kuleye geliyor. Üç dalgaya dayan, sonra sırta çık.",b:"Ormanda hareket var. Hazır mısın?",r:"Kuleyi tut!",ok:"Takipçiler kesildi. Şafak sökmeden sırta çık.",done:"Sırt açık.",t:"wave",wid:"u0",req:"u0.4",lock:"Önce telsizi dinle.",rw:{mermi:16,bandaj:3,konserve:3},xp:200,fin:"faz3Fin"}
  ]]
 ]
}
};
// Test: oyunu ?harita=yerel ile açınca düzenleyicinin tarayıcıya kaydettiği harita kullanılır.
window.FAZ4=0; // 1: hapishane iskelesi/Tarkan/ada geçişi açılır (hikâye Faz 4)
window.MAPOFF_VER=2;
window.MAPOFF=[5,8,9,10,11,12,13,14,15]; // kapatilan bolgeler (dunya haritasinda yok, gecit yok)
(function(){try{if(/[?&]harita=yerel/.test(location.search)){var o=JSON.parse(localStorage.getItem('mz_mapov')||'null');if(o)window.MAPOV=o;var f=JSON.parse(localStorage.getItem('mz_mapoff')||'null');if(f)window.MAPOFF=f}}catch(e){}})();
