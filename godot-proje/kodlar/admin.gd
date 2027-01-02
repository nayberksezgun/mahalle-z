extends CanvasLayer
## Geliştirici paneli (web: initAdmin). Ana menüde logoya 5 kez basınca açılır; oyunda sol üstte ⚙ düğmesi çıkar.
## Şimdilik oyunda olan şeylere bağlı: karakter, eşya/alet, dünya (saat, kamera).

const UI := preload("res://kodlar/ui.gd")
const SEKMELER := ["Harita", "Kişi", "Silah", "Eşya", "Dünya", "Test"]
const S_TEST := 5
## Harita sekmesi, hikâye sırasıyla: [bölge, ad, "Hızlı geçiş" düğmelerinin öneki, neye bakılacağı]
const HARITALAR := [
	["ogretici", "Öğretici", "", "Baştan sona bitiyor mu, yazılar anlaşılıyor mu"],
	["inis", "İniş alanı", "", "Yağız yetişiyor mu, dövüş zor mu kolay mı"],
	["sessiz_vadi", "Sessiz Vadi", "Vadi: |Şehir: ", "Kamp, köprü, Azra, dükkânlar, kamyonet"],
	["sal", "Salla dere inişi (Değirmendere yolu)", "Sal: ", "Akıntı, kayalar, suda tutunan zombi, şelale; zor mu kolay mı"],
	["degirmendere", "Değirmendere", "Değirmendere: ", "Halime, su çarkı, un bombası"],
	["korkuteli", "Korkuteli", "Korkuteli: |Yol: Korkuteli", "Işıkla sürüyü gütme, eczane, son gece"],
	["sarikaya", "Sarıkaya", "Sarıkaya: |Yol: Sarıkaya", "Durmuş, koyunlar, toz fırtınası"],
	["motor", "Motorla kaçış (Panematikos yolu)", "Motor: ", "Yön, vuruş, tünel, sürü, köprüden uçuş; zor mu kolay mı"],
	["panematikos", "Panematikos", "Panematikos: ", "Ayakta uyuyanlar, gramofon, Dr. Nevin"],
	["belediye", "Belediye", "Belediye: |Yol: Belediye", "Sirenler, arşiv, seçim"],
	["fabrika", "Fabrika", "Fabrika: |Yol: Fabrika", "Makineler, hain, gece savunması"],
	["kurt_deresi", "Kurt Deresi", "Kurt Deresi: |Yol: Kurt Deresi", "Çırayla ateşten ateşe, kule yayını"],
	["sisli_koru", "Sisli Koru", "Sisli Koru: |Yol: Sisli Koru", "Çanla yoklama, kayıplar, ağaç ev"],
	["kurtbeli", "Kurtbeli Gişeleri", "Kurtbeli: |Yol: Kurtbeli", "Sürünün içinden yürüyüş, siren"],
	["hapishane", "Hapishane", "Hapishane: |Yol: Hapishane", "Işıldaklar, köpekler, iç odalar"],
	["camlibel", "Çamlıbel", "Çamlıbel: |Yol: Çamlıbel", "Fener zinciri, kafile, dürbün"],
	["sualti", "Su Altı", "Su altı: |Tekne: ", "Batış, dalgıç, vanalar"],
	["burgaz", "Burgaz", "Burgaz: ", "İskele, kilise, çan, kurna"],
	["tesis", "Ana Merkez", "Ana Merkez: ", "Sarnıç, çalışanlar, makam, kaçış"],
	["final", "Final", "Final: ", "Son Vapur, üç dalga, iki son"],
	["yesilkoy", "Yeşilköy", "", "Finalden sonra: geceleri ışığı ayakta tut"],
	["karanlik_koru", "Karanlık Koru", "Karanlık Koru: |Yol: Karanlık Koru", "Gizli yer: kameralar"],
	["yaban_tepe", "Yaban Tepe", "Yaban Tepe: |Yol: Yaban Tepe", "Gizli yer: Topal"],
	["sarnic", "Sarnıç", "Sarnıç: |Yol: Sarnıç", "Gizli yer: dört vana"],
]
const KIM := ["—", "Ayberk", "Mehmet"]
const DURUM := ["Bakılmadı", "Sorun var", "Tamam"]
const TEST_YOL := "user://test.cfg"
# Test listesi: [grup, [[id, metin], ...]] — denendikçe işaretlenir, "Sıfırla" ile temizlenir.
const TESTLER := [
	["Menü ve giriş", [
		["m1", "Ana menü: Yeni oyun → dosya oluştur → Dosyayı onayla"],
		["m2", "Yeni oyun başlıyor (helikopter girişinden sonra), tabanca ve 2 şarjör var"],
		["m3", "Ayarlar açılıyor, duraklat menüsü (II) çalışıyor"],
	]],
	["Çanta ve üretim", [
		["c1", "Çantada konserve ye: açlık artıyor"],
		["c2", "Üretim: Taş Balta yapılıyor, ağaç kesiliyor"],
		["c3", "Eşya bırak, yerden geri al"],
	]],
	["Zombiler", [
		["z1", "Zombi seni görünce kovalıyor, yavaş yürüyor"],
		["z2", "Eğilince geç fark ediyor, koşunca erken"],
		["z3", "Vurunca geri tepiyor, ölünce eşya düşüyor"],
		["z4", "Can bitince ÖLDÜN yazısı, menüye dönüyor"],
		["z5", "Gece zombi sayısı artıyor"],
		["z6", "Görünmezlik açıkken zombiler fark etmiyor"],
	]],
	["Tabanca", [
		["t1", "Ateş edince şarjör sayacı düşüyor (sağ altta)"],
		["t2", "Şarjör bitince otomatik doluyor, mermi bitince uyarı"],
		["t3", "Ateş sesi yakındaki zombileri çekiyor"],
	]],
	["Haydutlar", [
		["h1", "Pusuya 11 m yaklaşınca hepsi saldırıya geçiyor"],
		["h2", "Silahlılar uzaktan ateş ediyor, silahsızlar yakına geliyor"],
		["h3", "Dördü ölünce 'Haydut Pususu temizlendi!' çıkıyor"],
		["h4", "Haydutlar ganimet düşürüyor (mermi dahil)"],
	]],
	["NPC ve görevler", [
		["n1", "NPC'ye yaklaşınca adı çıkıyor, el düğmesi yanıyor, konuşuyor"],
		["n2", "Orhan: 3 pil + 4 konserve → ödül alınıyor"],
		["n3", "Sabri önce kilitli, Orhan'dan sonra açılıyor"],
		["n4", "Pusuyu temizleyince Kazım ödül veriyor"],
		["n5", "Nuray: 8 kumaş → okul çantası"],
		["n6", "Sol üstte görev ve eşya sayacı görünüyor"],
	]],
	["Yağma", [
		["y1", "Kasa/konteyner/tır: ara penceresi açılıyor, Al ve Hepsini al"],
		["y2", "Çanta doluyken 'Çanta dolu!' uyarısı"],
		["y3", "Pusudaki Yağmacı Kasası'ndan Mangal Körüğü çıkıyor"],
		["y4", "Sabaha atlayınca bazı kasalar yeniden doluyor"],
	]],
	["Ses ve müzik", [
		["s1", "Menüde müzik çalıyor; ilk dokunuştan sonra ses açılıyor"],
		["s2", "Oyunda gündüz/gece müziği ve orman/gece ortam sesi var"],
		["s3", "Vuruş, ağaç kesme, adım, tabanca ve zombi sesleri geliyor"],
		["s4", "Ayarlardan müzik/efekt/ses kapatınca susuyor"],
	]],
	["Silahlar (menzilli)", [
		["a1", "Alev atar: basılı tut, zombi yanıyor; odunla yakıt doluyor"],
		["a2", "Dikiş Makinesi: çivi harcar, kol boşalınca kendiliğinden kuruluyor"],
		["a3", "Arbalet: ok harcar, uzaktan sessiz vurur"],
	]],
	["Üs kurma", [
		["u1", "Çantada İnşa sekmesi: Kur'a bas, hayalet çıkıyor; Döndür/Kur/İptal"],
		["u2", "Kamp ateşi gece ışık veriyor, yanında can doluyor"],
		["u3", "Çit ve barikat yolu kapatıyor"],
		["u4", "Çivili tuzak zombiye hasar veriyor, ayı kapanı kilitliyor"],
		["u5", "Üretim masası: yanındayken masa tarifleri yapılabiliyor"],
		["u6", "Yatak: gece uyuyunca sabah oluyor, can doluyor"],
		["u7", "Sandık: eşya Koy / Al çalışıyor"],
		["u8", "Bostan: tohum ek, 150 sn sonra sebze topla; toplayıcı su veriyor"],
		["u10", "Baraka kur, kapısına gel: GİR. İçeride yatak/sandık/masa kurulur, kapıdan ÇIK"],
		["u11", "Kümes: tavuk yakala (eğilip yaklaş), kümese koy, yem ver, sabah yumurta topla"],
		["u12", "Bostan 2. ve 3. seviye (3. seviyede 10 tohum yeri) yükseltmesi çalışıyor"],
		["u9", "Çık-gir 'Devam et': kurulan yapılar yerinde"],
	]],
	["Yeni görünümler (kontrol)", [
		["g1", "Menü: hareketli Burgazada arka planı, dikenli MAHALLE logosu (2. A aşağı iner), tahta düğmeler okunuyor"],
		["g2", "Yeni oyun: helikopter iniş girişi 7 sn oynuyor, sonra oyun başlıyor"],
		["g3", "Çam ağaçları (voxel) ve koyu kayalar her yerde, ağaç kesilince çalışıyor"],
		["g4", "Zemin toprak/çim tonunda, kamp (62,103) görünümü: Mehmet Amca, Ali, ateş, tabela"],
		["g5", "Köprüde yürürken oyuncu tahtaya gömülmüyor"],
		["g6", "Haritada oyuncu işareti: ceket/ten/saç rengi karaktere uyuyor, yön oku dönüyor"],
		["g7", "Tavuk yeni voxel modeli, kümes yeni model"],
		["g8", "Sandık ve Geliştirilmiş Sandık yeni voxel modelle kuruluyor (evin içi), boyut uygun"],
		["g9", "İnşa süresi: Kur'a basınca çekiçle 'İnşa ediliyor %' çıkıyor, uzaklaşınca duruyor"],
		["g10", "Yağız konuşması bitince karakter kendi kendine yürümüyor"],
		["g12", "Ahşap/Taş Barikat, Ayı Kapanı, Teneke Alarm, Yağmur Toplayıcı yeni voxel modelle kuruluyor"],
		["g13", "Hafif çam ağaçları: iPad/eski telefonda akıcı, WebGL hatasıyla kapanma yok"],
		["g14", "iPad: tavuk yakala, çantayı aç: WebGL hatası vermiyor (MSAA kapatıldı)"],
		["g15", "Menü arka planı aydınlık: iskele, vapur ve helikopter net görünüyor, yazılar okunuyor"],
		["g16", "Menüde slogan tabelası (HAYATTA KAL / SIRLARI ÇÖZ / KARDEŞİNİ BUL) görünüyor, sürüm yazısı en altta"],
		["g17", "Tahta menü düğmelerinde yazı oyulmuş gibi görünüyor (koyu çukur yazı, alt kenarda açık vurgu)"],
		["g18", "Kulübe ve Ev yükseltmesi, Bostan yeni voxel modelle görünüyor (kiremit çatı, taş temel, sıralı fidan)"],
		["g19", "Yerdeki dallar, mantar, taş, hurda yığını ve kuru ağaç yeni voxel modelle; toplanınca kayboluyor"],
		["g20", "Daha küçük oyun paketi (45 MB): karakterler ve NPC yüzleri net görünüyor, iPad çökmüyor"],
		["g21", "Link paylaşınca görselli önizleme; ana ekrana ekleyince yanan Z ikonu"],
		["g22", "Ayarlar > Hata bildir: sürüm ve cihaz bilgisi kopyalanabilir pencerede çıkıyor"],
		["g23", "Açılışta Godot logosu yerine yalnız yanan Z harfli yükleme ekranı (ateş, kıvılcım, duman, deniz, yıldız hareketli) ve yüzdeli çubuk görünüyor"],
		["g24", "Ölüp yeniden doğunca suyun/nehrin içinde ya da dibinde doğmuyor"],
		["g25", "Su kenarında düğme yazısı İÇ (boş konserve varsa DOLDUR)"],
		["g26", "Yeni oyunda tabanca elde başlıyor"],
		["g27", "Yeni oyunda öğretici görevleri yok; haritanın altında hikâye görevi"],
		["g28", "iPhone: joystick takılı kalmıyor, parmağı kaldırınca karakter duruyor"],
		["g29", "Konuşmadan sonra Yağız önden kampa götürüyor, geride kalınca bekliyor, kaybolmuyor"],
		["g30", "Cansel’le konuşunca Yağız Azra izine götürüyor, yolda gece olup yaralanıyor"],
		["g33", "Ad yazmadan Yeni Oyun başlamıyor, ad soruyor"],
		["g34", "Alttaki 1-2-3 kutuları üst üste binmiyor"],
		["g35", "Üretim listesinde kıyafet ve çantaların kendi ikonu var (el yok)"],
		["g36", "Elde balta ile yürürken sallanmıyor (eğilince de)"],
		["g37", "Baraka kurarken süre çubuğu ve ne yapacağın yazıyor"],
		["g38", "Kamplar çitli: kapıdan giriliyor, zombi giremiyor, nöbetçi vuruyor"],
		["g39", "Yağız yolun ileri kısmında yaralanıyor (kamptan çıkar çıkmaz değil), kapıdan geçiyor"],
		["g40", "Personel sicil formunda karakter net görünüyor, parmakla döndürülüyor"],
		["g41", "Duraklat ve harita açıkken alttaki düğmeler üstte kalmıyor"],
		["g42", "İpucu yazısı joystick ve vuruş düğmesine binmiyor"],
		["g43", "Yeni oyunda tabanca dolu geliyor (8 / 8)"],
		["g44", "Yükleme ekranında sadece yanan Z var (arka plan yok); yükleme bitince yakınlaşarak menüye geçiyor"],
		["g45", "Fabrika / Korkuteli / Panematikos: görev bitince sağ üstteki ana görev yazısı ilerliyor"],
		["g46", "Korkuteli ve Panematikos kamp kapılarından rahatça girilip çıkılıyor"],
		["g47", "Deniz / Hasan Usta / Dr. Nevin: Atlas kaydını dinleyince görev tamamlanıyor, sonraki yol açılıyor"],
		["g48", "Jeneratör yakıtı (tırlarda), pil ve telefon görevlere yetecek kadar bulunuyor"],
		["g49", "Hapishanede Mahkum Kemal’le parmaklığın dışından konuşulabiliyor"],
		["g50", "Harita kenarına yürüyünce başka bölgeye geçilmiyor"],
		["g51", "Ayarlar → Emeği Geçenler: atıf satırında CC BY 4.0 yazıyor"],
		["g52", "Yeni oyun küçük iniş alanında başlıyor: dalga, Yağız, Taş Balta, kuzey patikasından vadiye (dönüş ve dünya haritası yok)"],
		["g53", "Dost kampların çevresinde zombi doğmuyor"],
		["g54", "Sessiz Vadi: köprünün bizim yakasında en fazla 1 zombi doğuyor"],
		["g55", "Nehrin ağzında iskele, tekne ve kıyı çizgisi yok"],
	["g56", "Sessiz Vadi: nehir aşağı alındı, karşı taraf geniş ve boş, kamplar dar şeritte (köprü, kamplar, görevler)"],
	["g57", "İlk harita gece: yıkık binalar, kulübeler, enkaz; dalga oyuncuya ulaşıyor, vadide gün ağarıyor"],
		["g58", "Kuzeydeki orman geçidinde silik ayak izleri: her yeni oyunda başka yerden ve başka şekilde çıkıyor"],
	["g63", "Açılışta küplerden yamalı helikopter geliyor, pervanesi dönüyor, sesi var, oyuncu halatla iniyor"],
		["g59", "Harita ekranı eski kâğıt harita gibi; mini harita keşfedilmemiş yeri soluk gösteriyor"],
		["g60", "Çanta, üretim, inşa, ayarlar ve duraklatma ahşap; yazı ve düğmeler ekrana sığıyor"],
		["g61", "Çalılar küp yapraklı, kamp ateşi titriyor, vadide gece ay ışığı var"],
		["g62", "Vadide kulübe gölgeleri yerinde, nehrin karşısında görünmez engel yok, başlangıcın altı orman"],
		["g64", "Görev sırası doğru: Mehmet Amca’dan sonra önce Usta Talha ve köprü, köprü bitince radyo, sonra telsiz odası"],
	["g65", "Haritada ana görevin yeri sarı halkayla görünüyor, açıklamada “Görev” yazıyor"],
	["g66", "Köprü onarılmadan ölünce şehir yakasında doğmuyorsun; doğduğun yer kapalı değil"],
	["g67", "Duyuru çıkınca görev kutusu kayboluyor, üst üste binmiyor; konuşma ve ölüm ekranı ahşap/kâğıt görünüyor"],
	["g68", "Diğer 15 haritada da çalılar küp yapraklı; hiçbir haritada kayanın, ağacın ya da çalının içinde başlamıyorsun"],
	["g69", "Şehrin güney yolunda mavi bozuk kamyonet var; akü, lastik ve benzin yerleri haritada sarı işaretli, toplanınca tamir oluyor"],
	["g70", "Kamyonete binince yol haritası açılıyor; Korkuteli’ye gidiliyor, kamyonet orada da yanında, vadiye dönüş benzinsiz"],
	["g71", "Düğme yazısı doğru: bina GİR, kasa ARA, kamyonet BİN, hurda SÖK"],
	["g72", "Baraka kurulunca oyuncu duvarın içinde kalmıyor; durduğun yerin üstüne kurulamıyor"],
	["g73", "Usta Talha, Nuray, Salih ve Gülay duvarın içinde değil, yanlarına gidip konuşuluyor"],
	["g74", "Atlas’ın kaydını bulur bulmaz akü, lastik ve benzin sökülebiliyor (kamyonete bakmadan da)"],
	["g75", "Ateş edince mermi silahın namlusundan çıkıyor; alev, kovan ve duman var, tabanca iki elle tutuluyor"],
	["g76", "Eğilince karakter gerçekten çömeliyor, yürürken dizleri bükülü; çalının içinde “Gizlendin” yazıyor"],
	["g77", "Seni görmemiş zombiye eğilerek arkadan vurunca “SESSİZ VURUŞ” çıkıyor, üç kat hasar veriyor"],
	["g78", "Dört zombi türü var: normal, koşan, zırhlı, zehirli. Bölge ilerledikçe zorlaşıyor"],
	["g79", "Haydutlar yeni modellerle geliyor, ellerinde silah var, nişan alıp ateş ediyor"],
	["g80", "Hapishane: Kemal’in 8 görevi, mutfakta Aşçı Şükrü, B Blok’ta Yaşlı Halil; ana görev kapı kapı yönlendiriyor"],
	["g81", "Halil’in mektubu Korkuteli’de Salih’e veriliyor"],
	["g82", "Panematikos’ta “Gece nöbeti”, Fabrika’da “Bacanın dibi” ve “Yol azığı” görevleri var"],
	["g83", "Duraklat menüsünde “Görevler” listesi var; ayarlarda “Düşük grafik” açılıp kapanıyor"],
	["g84", "Yeni sesler: silah, şarjör, kovan, adım (çim, taş, tahta, su), sandık, ağaç devrilmesi, yağmur, ateş, hapishane"],
	["g85", "Kapının ya da kişinin yanındaki kasa da açılabiliyor (en yakındaki seçiliyor)"],
	["g86", "Atlas’ın kaydını dinledikten sonra Hasan Usta, Dr. Nevin ve Deniz’le tekrar konuşunca oyun donmuyor"],
	["g87", "Konuşmalar düzeltildi: radyo yayını, Cansel, Mehmet, Azra, Hasan Usta, Dr. Nevin, Deniz, Bora"],
	["g88", "Köprü malzemesi: bölüm başına 10 kalas, 6 kontrplak, 5 çivi, 10 taş, 2 çelik"],
	["g89", "Köprü bitene kadar nehrin güneyindeki kasalar sabahları yeniden doluyor; Ali 4 oduna 2 kumaş veriyor"],
	["g90", "Yağız arbaletle birlikte 15 ok veriyor"],
	["g91", "Hareket ederken haydutların mermisi daha sık ıskalıyor"],
	["g92", "Zırhlı zombi geri savrulmuyor; ileri bölgelerde bir savuruş en fazla 3 zombiye değiyor"],
	["g93", "Hapishanede A Blok’un sonundaki dolap siyah değil, ahşap görünüyor"],
	["g94", "Ölünce kart, anahtar, mektup gibi görev eşyaları üstünde kalıyor; çantadan atılamıyor, çanta doluyken de alınıyor"],
	["g95", "Müdürü ya da gardiyan amirini öldürünce kart/anahtar doğrudan çantaya giriyor"],
	["g96", "Görevde eksik kalan malzeme kutulardan ve zombilerden de çıkabiliyor"],
	["g97", "Haritada kırık köprü kırmızı nokta değil, çarpı"],
	["g98", "Hapishane yeni görünüm: boyalı duvar, karo zemin, ranzalar, parmaklıklar, tuvaletler"],
	["g99", "Öğretici alanı yeni görünüm: çimen, çiçek, patika, küçük kamp"],
	["g100", "Bütün bölgelerde zemin yeni: piksel çimen, toprak, asfalt, kaldırım, çimen tutamları"],
	["g101", "Yıkık binaların içi görünüyor, kapıdan girilebiliyor; bazılarında “Yıkıntı Sandığı” var"],
	["g102", "Girilen binaların içi yeni: ev, bakkal, çay ocağı, berber, ofis, depo, durak, balıkçı, bodrum, yanmış binalar"],
	["g103", "Kendi evinin içi ahşap duvarlı ve pencereli; içine kurduğun eşyalar yerinde duruyor"],
	["g104", "Arabalar ve tırlar yeni modelli: sağlam, yanık, hurda"],
	["g105", "Haydut peşini bırakınca kampına dönüyor"],
	["g106", "Gölgeler gerçek şekilde: sabah sola/arkaya, akşam sağa uzun, gece soluk"],
	["g107", "Yağmurda zemin ıslanıyor, su birikiyor, damla halkası ve şimşek var"],
	["g108", "Sabah sisi, akşam kızıllığı, yerde kayan bulut gölgesi"],
	["g109", "Çantada el feneri varsa gece ışık öne koni gibi vuruyor"],
	["g110", "Vurulan zombi geriye sendeliyor, ceset ve kan lekesi bir süre yerde kalıyor"],
	["g111", "Hasar alınca ekran sallanıyor ve kenarlar kızarıyor"],
	["g112", "Kargalar yaklaşınca havalanıyor, kuş sürüsü geçiyor, ağaçlar rüzgârda sallanıyor"],
	["g113", "Ayarlar > Zorluk: Gerçekçi seçilince yara kanıyor, bandaj durduruyor, dolu çanta yavaşlatıyor"],
	["g114", "Yeni tahta HUD: barlar üstte tek şeritte, dokununca sayılar da yazıyor"],
	["g115", "Can, açlık ya da su azalınca o bar kırmızı yanıp sönüyor; soğuk, ıslak, kanama simge olarak çıkıyor"],
	["g116", "Altta tahta kemer: çanta, 3 hızlı göz, üretim. Mermi vuruş düğmesinin içinde yazıyor"],
	["g117", "Haritanın altındaki görev yazısına dokununca ayrıntısı açılıyor"],
	["g118", "Mermi bitince kendiliğinden en güçlü yakın dövüş aletine, yoksa yumruğa geçiyor"],
	["g119", "Alttaki seçili alete yeniden dokununca yumruğa geçiyor, bir daha dokununca alet geri geliyor"],
	["g120", "Yükleme ekranı: yanan tahta çubuk, yüzde ve değişen ipuçları"],
	["g121", "Menü: Devam et'in altında gün, seviye ve bölge yazıyor; sis, kargalar, uzak şimşek ve telsiz satırı var"],
	["g122", "Bölge değiştirince yanan Z, bölgenin adı ve ipucu olan geçiş ekranı çıkıyor"],
	["g123", "Oyun telefonda daha akıcı: 3B görüntünün çözünürlüğü sınırlı, takılırsa kendiliğinden biraz iniyor"],
	["g124", "Sürünen zombi: yerde geliyor, zor görülüyor"],
	["g125", "Çığlıkçı (solgun zombi): seni görünce bağırıp çevredekileri çağırıyor"],
	["g126", "Kıran (iri zombi): kollarını kaldırıp vuruyor, geri çekilince ıskalıyor; barikatı 4 kat hızlı kırıyor"],
	["g127", "Her bölgenin havası farklı: Sisli Koru sisli, Fabrika'da kül yağıyor, Sarıkaya tozlu"],
	["g128", "Konuşma kutusu tahta; konuşanın yüzü ve ismi görünüyor, notlar kâğıtta"],
	["g129", "Personel formu tahta panoya raptiyeli; seçilen cinsiyet ve meslek kırmızı"],
		["g130", "Kayalar köşeli ve dört çeşit, yerdeki taşlar da yeni"],
		["g131", "Sokak lambaları gece yanıyor: sabit, titreyen ve sönük/kırık olanlar var"],
		["g132", "Lambalar yolu, kapıyı ya da kampı kapatmıyor"],
		["g133", "Personel formunda karakter gövdeden yukarı, yakından görünüyor"],
		["g134", "Çantada taş, demir ve çelik ikonları birbirinden ayrı"],
		["g135", "Oyunda herkes tişört ve kotla başlıyor, üstünde mesleğinden tek parça var (kask, önlük, baret, yelek, şapka, kapüşonlu)"],
		["g136", "Bulunan giysi eskisinin yerine geçiyor, üst üste binmiyor (kafa, gövde, el, bacak, ayak)"],
		["g137", "Sırt çantası sırtta duruyor; eğilince ve yüzünce karakterle birlikte hareket ediyor"],
		["g138", "Yüzerken karakter suda yatıyor"],
		["g139", "Sessiz Vadi ve Burgaz kıyısı su ve ıslak kum; çimenin üstünde yüzülmüyor"],
		["g140", "Kişilerin sırtında ve bacak arasında beyaz lekeler yok"],
		["g141", "Her bölgenin ağaçları kendi renginde: Sarıkaya sonbahar, Fabrika kurumuş, Kurt Deresi mavimsi"],
		["g142", "Uçak enkazı yenilendi (Sessiz Vadi, Işınlan > Uçak enkazı); yanındaki enkaz aranabiliyor"],
		["g143", "Belediye, Yeşilköy, Sisli Koru, Korkuteli, Değirmendere, Sarıkaya: şehir dışındaki arabaların altında eski karayolu var"],
		["g144", "Göletler yosunlu su, içinde çalı yok; zeminde eski binalardan kalan kara lekeler yok"],
		["g145", "Çığlıkçı tiz bağırıyor, Kıran vurmadan önce kalın homurduyor, Sürünen sürtünme sesi çıkarıyor"],
		["g146", "Otlar ve çiçekler yerinde duruyor, rüzgârda sallanıyor; kapkara ot kümesi yok"],
		["g147", "Yeni bölgeye geçerken yükleme eskisinden belirgin kısa sürüyor"],
		["g148", "Yüksek bina arkasına geçince binada pencere açılıyor, karakterim görünüyor"],
		["g149", "Çanta, üretim ve yapı ekranındaki ikonlar yeni; hepsi aynı elden çıkmış gibi, ne oldukları anlaşılıyor"],
		["g150", "Yangın baltası, balyoz, cop, sopa, dikiş makinesi ve körük elde yeni haliyle görünüyor"],
		["g151", "Yerdeki eşyanın üstünde Türkçe adı yazıyor (kartMavi değil Mavi Kart)"],
		["g152", "Zıpkın Atıcı'nın adı artık Arbalet, cephanesi Arbalet Oku; elde yayı gövdeye çapraz duruyor (T şekli)"],
		["g153", "Üç arbalet: Dal (Sv.2, masasız) → Makaslı (Sv.4) → Dişli (Sv.6); hasar ve hız artıyor. Yağız Dal Arbalet veriyor"],
		["g154", "Taşlı Çorap, Teneke Topuz, Sac Kıymığı masasız yapılıyor, 10-14 vuruşta kırılıyor"],
		["g155", "Sapan taş atıyor; boşa atılan taş zombileri düştüğü yere çekiyor"],
		["g156", "Serpme Ağ üstüne düşen zombileri birkaç saniye tutuyor"],
		["g157", "Tencere Kapağı eldeyken önden gelen darbe azalıyor, zombi itiliyor"],
		["g158", "Tırpan dört zombiye birden vuruyor; Kasap Satırı hapishane mutfağında (Aşçı Dolabı)"],
		["g159", "Dikiş Makinesi Çivi Atar tarifi Hurdacı Sabri'nin işi bitince açılıyor; Mangal Körüğü pusudaki sandıkta"],
		["g160", "Mermi artık az; görevler ok veriyor. Susturucu tabancanın sesini kısıyor, 10 atışta patlıyor"],
		["g161", "Boşa sallanan alet artık tabanca kadar ses çıkarmıyor"],
		["g162", "Köşeye takılınca karakter kendiliğinden kenara kayıyor (kamp kapısı, kaya araları)"],
		["g163", "Kamp kapıları yeni: kütük direkler, fener ve KAMP tabelası"],
		["g164", "Köpek, tavşan, geyik ve kümes gece karanlıkta parlamıyor; atılan mızrak gerçek mızrak"],
		["g165", "Yeni silahların kendi sesi var: sapan, ağ, kapak, topuz, çorap, satır, dikiş makinesi, körük"],
		["g166", "Dükkânların üstünde tabela var: KASAP, BAKKAL, BERBER, KAHVE"],
		["g167", "Kasap: Sessiz Vadi'nin kuzeyinde (25, 5). İçinde askıda etler; ilk açılan Kasap Tezgâhı'ndan Kasap Satırı çıkıyor"],
		["g168", "Köpek (5 tür), geyik, tavşan ve yaban domuzu yeni voksel tasarımda; koşarken bacakları, beklerken başları oynuyor"],
		["g169", "Kamp dersi: Mehmet Amca’dan sonra Ali sapan yaptırıyor, 3 teneke vuruluyor (kampın güneyi)"],
		["g170", "Kamp dersi devamı: Yağız ağ ve kapak veriyor, güney kapısı önünde ikisi de denenince bitiyor"],
		["g171", "Ali’ye “Şimdi olmaz” deyince ana görev beklemeden köprüye geçiyor, Ali’yle takas hâlâ yapılıyor"],
		["g172", "Yeni hikâye: Ramo telsizde araç vermiyor; helikopterde pilot Rasim ile konuşma var, GEÇ düğmesi çalışıyor"],
		["g173", "İniş alanı: Rasim gidince, dalga bitince, ayak izlerine ve patikaya gelince kısa yazılar çıkıyor"],
		["g174", "Yağız’la ilk konuşma yeni; ayak izini gördüysen “Senin miydi?” diye soruyorsun"],
		["g175", "Azra kampa dönünce uçak enkazından köprüye giden eski, iri ayak izleri var; yanına gelince yazı çıkıyor"],
		["g176", "Oyun dosyası küçüldü (29 → 22 MB): menü, giriş ekranı ve karakterler eksiksiz görünüyor"],
		["g177", "Sessiz Vadi köprüsü yeniden çizildi: eski uçlar yosunlu, onarılan orta taze tahta; her bölümde doğru görünüyor"],
		["g178", "Köprünün iki ucundaki fener gece yanıyor"],
		["g179", "El düğmesinin resmi yazıya göre değişiyor: bak=göz, iç=su, doldur=şişe, ara=büyüteç, konuş=balon, gir/çık=kapı, bin=direksiyon, söküp takma=anahtar, pişir=ateş, okşa=kalp"],
		["g207", "Azra’yı getirince Cansel Hanım’ın yanında duruyor; Mehmet Amca’nın yanında KONUŞ onu seçiyor"],
		["g208", "İniş alanında dal/taş başka şeye harcanınca eksik kalan yerde yeniden çıkıyor; uyarı kaç dal, kaç taş kaldığını yazıyor"],
		["g209", "Arka arkaya herkesle konuş: KONUŞ düğmesi her seferinde ilk basışta açılıyor (Cansel, Mehmet, Ali, Zeynep, Yağız)"],
		["g210", "İlk harita: dalga sırasında Yağız kuzeyden yetişiyor, tanışıyor, “bi balta yap, lazım olur” diyor (ilk görev); balta olunca mızrak verip vadiye götürüyor"],
		["g211", "Yeni oyunda vadiye geçince Cansel Hanım Azra görevini veriyor (atlanmıyor); eski kayıtta atlandıysa geri geliyor"],
		["g212", "Sayfayı yenileyince Azra kampta/yanında duruyor, Ali’nin tenekeleri yerinde"],
		["g214", "Yenileyince yerdeki mızrak (dayanıklılığıyla), bıraktığın kıyafet, zombiden düşen eşya, zehir, kanama ve fener pili duruyor"],
		["g215", "Yere bırakıp geri aldığın eşya ertesi gün yerde yeniden çıkmıyor"],
		["g216", "Joystick basılıyken çanta/harita/menü açıp parmağını çek, kapat: karakter kendi kendine yürümüyor"],
		["g217", "Ölüp çantanı geri alınca aletler kaldığı dayanıklılıkta, tabanca kaldığı mermide geliyor (bedava tamir yok)"],
		["g218", "Duvar ya da çit dibinde bir şey kurunca karakter uzaklara yürümüyor, iş yarım kalmadan bitiyor"],
		["g219", "Görevler bölge bölge zorlaşıyor: Korkuteli’de az, Panematikos ve Fabrika’da daha çok malzeme; tecrübe ödülü de artıyor"],
		["g220", "Vadideki ve Korkuteli’deki haydutlar daha zayıf, Panematikos ve Fabrika’dakiler daha sert"],
		["g221", "Uzakta yarım bıraktığın yapı varken yenisini kur: eskisi sökülüyor, malzemesi geri geliyor"],
		["g222", "Bostan büyütme: yanına git, bostan parça parça genişliyor; ekili sebzeler duruyor"],
		["g223", "Korkuteli: görev bittikçe barikat, Gülay’ın tezgâhı, Şerife Nine’nin bankı; trafo çalışınca bütün sokak lambaları yanıyor, Bakkal Rıza kazan kaynatıyor (günde bir kâse) (Test > Bölge +1)"],
		["g224", "Panematikos: çocuklar oyunda, kuyu, battaniyeler, revir jeneratörü ve lambalar; Fabrika: anten, variller, sandıklar, siper, yol arabası"],
		["g225", "Sessiz Vadi: köprünün karşısındaki şehir büyüdü (hastane, itfaiye, meydan, çarşı, pazar, otogar, karantina noktası, mahalle evleri)"],
		["g226", "Yeni girilen binalar: Devlet Hastanesi, İtfaiye, Otogar, Fırın, Kahvehane, Elektrikçi, Daire 3, Daire 5"],
		["g227", "Şehir görevleri: Saatçi Nazmi (meydan), İtfaiyeci Sema (itfaiye), Şoför Kadir (otogar), üçer görev, gittikçe zorlaşıyor"],
		["g228", "Nazmi’nin son görevinden sonra kulenin dibinde ÇANI ÇAL: zombiler meydana yürür (günde bir kez)"],
		["g229", "Kadir’in ilk görevinden sonra Elvan ile Umut otobüsten çıkıyor"],
		["g230", "Bostan yükseltmesi artık inşaat gibi yapılıyor, 2. ve 3. seviye bostan yeni çizildi"],
		["g231", "Uzakta yarım kalan yapı yeni inşaatı engellemiyor: sökülüyor, malzemesi geri geliyor"],
		["g232", "Duvar ya da ağaç köşesine verev yürüyünce karakter yerinde titremiyor, kayıp geçiyor"],
		["g233", "Tekne sahnesi (henüz hikâyeye bağlı değil): gece yolculuğu, kabloya takılma, dalgıç elbisesi, batış, deniz dibi"],
		["g234", "Doktor, inşaat ustası, asker, çiftçi: seçince karakter hemen bir tur dönüyor, yüzler üzgün değil"],
		["g235", "Sicil ekranı yeni düzen: dosya no, damga, yeşil ARTISI / kırmızı EKSİSİ kartları okunuyor"],
		["g236", "Ayarlar penceresinde ✕ ve Geri düğmesi var, bilgisayarda Esc ile kapanıyor"],
		["g237", "Çanta düğmesine ikinci kez basınca çanta kapanıyor; can, enerji, açlık, su çanta açıkken görünüyor"],
		["g238", "Alet ve zırh dayanıklılığı yeşilden kırmızıya giden çubukla görünüyor"],
		["g239", "Büyük harita: + / − düğmesi, iki parmak, tekerlek ile yakınlaşıyor, sürükleyince kayıyor"],
		["g240", "Mini haritanın yanındaki + / − ile yakınlık değişiyor, oyunu kapatıp açınca hatırlıyor"],
		["g241", "Admin arama kutusu: \"köprü\", \"balta\" yazınca yalnız eşleşenler kalıyor"],
		["g242", "Helikopter halatı örgülü; oyuncu iki eliyle tutunup iniyor, halat gövdenin içinden geçmiyor"],
		["g243", "Bilgisayar tarayıcısında oyun akıcı (ekran kartı kapalıysa uyarı çıkıyor)"],
		["g244", "Fırlatılan mızrağın üstünden geçince kendiliğinden alınıyor"],
		["g246", "Kamplardaki ateşler de ısıtıyor, üstünde yemek pişiyor"],
		["g247", "Tavşan, geyik, köpek ve tavuk nehre girmiyor"],
		["g248", "Azra: kırmızı elbise, örgülü saç, kendi portresi"],
		["g249", "Azra uçağın tepesinde, zombiler etrafını sarmış; hepsi ölünce iniyor"],
		["g250", "Kamp kapıları küçük ve elle yapılmış gibi, KAMP yazısı yok; çit baştan başa görünüyor, görünmez duvar yok"],
		["g251", "Mehmet Amca’nın emaneti: mesleğe göre balta, neşter, çekiç, süngülü tüfek, tırpan ya da levye geliyor"],
		["g252", "Neşter, Usta Çekici ve Süngülü Tüfek: ikonları ve eldeki görünüşleri"],
		["g253", "Köprüdeki üçler: üç künye toplanınca Usta Talha köprüye geliyor, köprüyü niye kestiğini anlatıyor"],
		["g254", "Dürbün: köprünün karşısı, meydan, belediyenin kırmızı ışığı; dokununca geçiyor"],
		["g255", "Köprünün ağzını tut: karşıdaki zombiler barikata dayanıyor, suya düşmüyor, bu yandan vuruluyor"],
		["g256", "Köprü yapılırken Usta Talha köprünün başında çekiç sallıyor"],
		["g257", "Köprü nöbetleri 1-5: karşıdan gelenler, suya kaçan kalaslar, usta acıktı, arkadan gelenler, son çivi; bitince bölüm hemen tamamlanıyor"],
		["g258", "Yarım köprüde barikatın yanından suya düşülmüyor, korkuluktan geçilmiyor"],
		["g259", "Eski Belediye binası: çatıda ışıklı telsiz direği, içeride telsiz masası ve Atlas’ın kaydı"],
		["g260", "Su altı bölümü (karşıdan görünüş): “Su altı: baştan” düğmesiyle açılıyor; ÇIK deyip “Su altı: kaldığı yerden” ile son nefeslikten devam ediyor"],
		["g261", "Su altı: yürüme, yukarı itince yükselme, uçurumdan süzülme; hava saati azalıyor, kabarcıkta ve Nefeslikte doluyor"],
		["g262", "Su altı: zıpkın öne saplanıyor, zombiler sendeliyor, ölünce suda yavaşça devriliyor"],
		["g263", "Su altı: şilepte ölü dalgıcın tahtası, mağarada 3 kafes, boru salonunda 7 numaralı vana"],
		["g264", "Su altı: vana kapanınca Pirinç Künye geliyor (çantada, arkasında KURU KALSIN)"],
		["g265", "Su altı: HERMES kapağında çark çevrilirken zombiler geliyor, kapak açılıyor, bölüm bitiyor"],
		["g266", "Hapishane: Kemal’in son işi bitince iskelede Tarkan Kaptan; 8 odun, 4 kumaş, 10 çivi istiyor, sonra gece yola çıkılıyor"],
		["g267", "Tekne batıyor, ardından su altı bölümü başlıyor; bitince sabah Burgaz rıhtımındasın, Tarkan orada, geri götürüyor"],
		["g268", "Fabrika bitince Hapishane’ye giderken yol Kurtbeli Gişeleri’nde kapanıyor (denemek için “Kurtbeli: baştan” düğmesi)"],
		["g269", "Kurtbeli: Çaycı Niyazi, benzinlikten benzin, jeneratör, telsizden Perihan, otobüsten ilaç torbası, tel kapı açılıyor"],
		["g270", "Kurtbeli: sürüye temiz girince fark edip üstüne çullanıyorlar, kapının önünde kendine geliyorsun"],
		["g271", "Kurtbeli: cesede dokununca üstün kan oluyor, KOKU çubuğu çıkıyor; yavaş yürüyünce zombiler aldırmıyor, karakter onlar gibi yürüyor"],
		["g272", "Kurtbeli: hızlı yürüyünce, vurunca, sürü durduğunda kıpırdayınca ŞÜPHE artıyor; su birikintisi kokuyu alıyor"],
		["g273", "Kurtbeli: iki tır ve ambulans sığınak, yakalanınca son sığınaktan devam; oyunu kapatıp açınca da öyle"],
		["g274", "Kurtbeli: Perihan ilacı alıp anahtar veriyor, siren çalınca sürü doğudaki gedikten akıp gidiyor, kamyonet Hapishane’ye gidiyor"],
		["g275", "Burgaz Adası baştan çizildi: gerçek kıyı ve sokaklar, 108 girilebilen bina, Su Sporları Kulübü’nün havuzu, Bayrak Tepe, Aya Yani, iskele"],
		["g276", "Burgaz: eski kayıtla adadayken açınca denizde ya da duvarda kalmıyorsun, rıhtımda başlıyorsun"],
		["g277", "Burgaz görevleri: iskeleyi temizle, muhtarlık panosu + posta kutusu + şadırvan notları (“Burgaz: görev baştan” düğmesi)"],
		["g278", "Burgaz: bahçelerde buhar çıkan üç ızgara, sonra kilisenin çevresindeki zombiler"],
		["g279", "Burgaz: kulüpten halat, kulenin dibinden çan; çan çalınca zombiler geliyor, 40 saniye dayanınca kurna açılıyor"],
		["g280", "Deniz kenarında artık KİRLİ SU İÇ çıkmıyor (gölet ve nehirde duruyor)"],
		["g281", "Aya Yani: çan görevi bitince SARNICA İN çıkıyor; sarnıçtan YUKARI ÇIK ile adaya dönülüyor (Test > “Ana Merkez” düğmeleri)"],
		["g282", "Çelik kapı: tuş takımı; şifre yeni oyunda doldurulan dosyanın numarası (HR-4719). Üç yanlışta ipucu çıkıyor"],
		["g283", "Soyunma dolabından çalışan kıyafeti; koşunca, çömelince, kıyafetsiz gezince ŞÜPHE çubuğu doluyor, dolunca sarnıca atıyorlar"],
		["g284", "Çalışanlar: geziyor, oturuyor, yaklaşınca dönüp bakıyor, KONUŞ ile laf ediyor; Danışma numara soruyor"],
		["g285", "İzleme odası: Tümgeneral Korur ve yaveri; ekran büyüyor, son kamerada kendini canlı görüyorsun"],
		["g286", "Komutanın çayı > makam odası > arşivde üç raf > teknisyeni yolla > şalter"],
		["g287", "Elektrik kesilince alarm lambaları, koğuşlar açılıyor; 7. Koğuş (7 numaralı vana kapalıysa künyeyle, değilse vana dairesinden)"],
		["g288", "Atlas peşinden geliyor; yedek güç, deniz odalara yayılıyor, asansörde 22 saniye dayan, adaya çıkış"],
		["g289", "Harita düzenleyicide Ana Merkez var"],
		["g290", "Final: Atlas’la konuşunca adada anons; Tarkan > yakıt, dişli, dümen anahtarı > Umut vapurunun ışıkları yanıyor (Test > “Final” düğmeleri)"],
		["g291", "Final, kamp: Cansel, KAM 01 direğini sökme, Mehmet’i ikna, telsizden herkesi çağırma, kafileyi kıyıya götürme (meşaleli ya da sessiz)"],
		["g292", "Final, iskele: üç dalga; Bora ve Yağız ateş ediyor, KAZAN çubuğu doluyor"],
		["g293", "Final, Korur: askeri botla geliyor; iki seçenek, iki ayrı kapanış sahnesi"],
		["g294", "Kapanış: herkesin kartı, kurtarılan sayısı, Öteki sonu gör / Dünyada kal / Ana menü"],
		["g295", "Korkuteli yeniden çizildi: beş mahalle, Taş Han, saat kulesi, cami, Elma Hali, çay ve üç köprü (Test > “Korkuteli” düğmeleri)"],
		["g296", "Korkuteli ışık oyunu: panodan mahalleyi yak, sürü oraya gider; aynı anda en çok iki mahalle, bir süre sonra sigorta atar"],
		["g297", "Korkuteli: Şerife Nine, Efe ve Bakkal Rıza’yı camiden Taş Han’a yürütme; zombiye yaklaşırlarsa bağırırlar"],
		["g298", "Korkuteli, Lojmanlar: Kara Bayrak ışığı açıp sürüyü üstüne salıyor; pano kapanınca ilaç alınıyor"],
		["g299", "Korkuteli son gece: ana şalter, Elma Hali, sürü dolunca kepenk; Kilitli kalsınlar / Hali yak seçimi, sonra bütün lambalar yanıyor"],
		["g300", "Hasan Usta’nın elektrik krokisi çantada (hapishane ışıldakları için, yeni ikon)"],
		["g301", "Fabrika yeniden çizildi: demir çelik, yüksek fırın, üretim holü, mıknatıslı vinç, hurda treni, cüruf tepesi (Test > “Fabrika” düğmeleri)"],
		["g302", "Fabrika makineleri: kazan (basılı tut), vinç (yığının üstünde bas), fırın (vana sırası), döküm (çizgide bırak), pres (yeşilde vur)"],
		["g303", "Fabrika: hain kim? Üç ipucu, üç şüpheli, Bora’ya söyleme; Kasım kalsın / kapı dışarı"],
		["g304", "Yeni silah: Ocak Balyozu (ikon, eldeki görünüş, önündeki beş zombiye kadar vurur)"],
		["g305", "Fabrika gece savunması: pres, bant ve ergimiş çelik tuzakları, üç dalga, Kara Bayrak’ın ateşi"],
		["g306", "İşaret fişeği: Bora verir, Burgaz’daki son savunmada iskelede ateşlenince Kara Bayrak yardıma gelir"],
		["g307", "Panematikos yeni harita: tepede sanatoryum, taş köy, teraslar, yel değirmeni, sera, şapel"],
		["g308", "Panematikos ses çubuğu: eğilince sessiz, koşunca gürültülü, cam ve yaprak ses çıkarır, dolunca yakındaki hastalar uyanır"],
		["g309", "Gramofon: köydeki üç plak, kurulunca halkanın içinde sesin duyulmaz, müzik çalar"],
		["g310", "Değirmen ve kuyu: sarmaşığı kes, freni boşalt, kanat döner, su gelir"],
		["g311", "Yanık 3. Koğuş ve Dr. Nevin’in itirafı: affet ya da affetme (affedilirse Burgaz’daki son savunmada yarayı sarar)"],
		["g312", "Kaçış gecesi: çanla şapele toplama ya da merdivende köyü savunma"],
		["g313", "Uyku ilacı: seradan kediotu, Dr. Nevin yapar (hapishanenin köpekleri için, ikon yeni)"],
		["g314", "Hapishane burnu yeni harita: taş köprü, kayalık kıyı, deniz, fener, iskele, yeni duvarlar, bloklar ve avlu"],
		["g315", "Işıldaklar: siperin dibinde SİPERDESİN yazar, ışıkta çubuk dolar, sirende en yakın kule ateş eder, 5 saniye saklanınca biter"],
		["g316", "Zincirli köpekler: yaklaşınca havlar, uyku ilacı varsa İLAÇLI ET AT, köpek uyur"],
		["g317", "Dağıtım kutusu: Hasan Usta’nın krokisi doğru kolu gösterir, kroki yoksa üç koldan biri (yanlışı siren)"],
		["g318", "Nizamiye telsizi: 100 saniye karanlık, parola bilmecesi, askerler bota biner, kapılar açılır"],
		["g319", "Er Cemil: bırakılırsa Ana Merkez’de arşiv koridorunda yardım eder, bağlanırsa tabanca ve 24 mermi"],
		["g320", "Telsiz şifresi: Ana Merkez’de arınma odasının sağındaki telsizden verilince iki dakika şüphe çok yavaş artar"],
		["g321", "Tarkan Kaptan artık hapishanenin iskelesinde bekliyor"],
		["g322", "Sessiz Vadi: iki yanda çamlı dik yamaç, kıvrılan nehir; sol üstteki deniz yok"],
		["g323", "Şelale: kasabanın doğusundaki patikanın sonunda, suyu dökülüyor ve sesi yaklaştıkça artıyor"],
		["g324", "Tren viyadüğü ve üstündeki vagon (geçiş yok, manzara)"],
		["g325", "Kasaba: meydan, belediye, hastane, itfaiye, otogar, dükkânlar; hepsine giriliyor"],
		["g326", "Sabahları nehrin üstünde sis var, güneş yükselince dağılıyor"],
		["g327", "Eski kayıt: barakan yeni haritada boş bir yerde duruyor, eşyaların içinde"],
		["g328", "Bozuk kamyonet Ana Cadde’nin batı ucunda; akü, lastik ve benzin haritada bulunuyor"],
		["g329", "Yeni tahta pencereler: kasa, sandık (artık resimli), köprü inşaatı, Emeği Geçenler; inşada Döndür / Kur / İptal"],
		["g330", "Balık tutma çubuğu tahta çerçeveli, ibre balık resmi; duyurunun üstüne kişi adları binmiyor"],
		["g331", "Sessiz Vadi güney kampları yeni: barakalar, çadırlar, kule, uçak enkazı, kütük oturaklar, KASABA tabelası"],
		["g332", "Hapishanenin içi yeni: A Blok, B Blok (hücre 7), mutfak ve revir, Müdür Katı, bodrum, Atölye; duvarda alarm panoları"],
		["g333", "Elde üç yeni olta: tahta (makarasız), demir (gri makara), çelik (altın makara); yerde yeni çivili tuzak"],
		["g334", "Yan bölgeler yeni: Sisli Koru (göl, iskele, kereste atölyesi), Kurt Deresi (çökmüş köprü, taş köprü, kurt ini)"],
		["g335", "Yan bölgeler yeni: Belediye (meydan, belediye binası, anıt), Yeşilköy (seralar, bostanlar, elma bahçesi)"],
		["g336", "Yan bölgeler yeni: Karanlık Koru (dev ağaçlar, maden, parlayan mantarlar), Çamlıbel (yayla evleri, ağıl, gölet)"],
		["g337", "Yan bölgeler yeni: Yaban Tepe (verici kulesi), Değirmendere (su değirmeni, iki taş köprü)"],
		["g338", "Yan bölgeler yeni: Sarıkaya (kerpiç evler, peri bacaları), Sarnıç (sütunlu yol, su kemeri, sarnıç)"],
		["g339", "Değirmendere bölümü: kamyonetle gidiş, Halime, su kapağı (İsmail), derede üç kanat, öğütme gecesi, söyle/sakla seçimi"],
		["g340", "Değirmen üs oldu: sedirde uyu, her gün 2 ekmek + 1 un bombası, çark dönüyor"],
		["g341", "Un bombası ve dikkat dağıtıcı: çantadan Fırlat ya da hızlı slot; un patlar, teneke zombileri çeker"],
		["g342", "Finalde Halime: söylediysen iskelede çuval veriyor, sakladıysan iki bomba yolluyor"],
		["g343", "Sarıkaya bölümü: Çoban Durmuş, toz fırtınası, beş koyunu ağıla getirme, yel çarkının gösterdiği kiler, mektup"],
		["g344", "Keçe çarık: çantada durdukça gürültü çemberi küçülür, Panematikos’ta uyuyanlar daha geç uyanır"],
		["g345", "Durmuş Korkuteli’ye indiyse Taş Han’ın önünde üç koyunla; kaldıysa Sarıkaya’da sedir ve günlük peynir"],
		["g346", "Belediye bölümü: İtfaiyeci Yıldız, üç kollu siren, sürüyü sesle çekip hastaneye girme, seçim, üs"],
		["g347", "El sireni: çantadan Kur ya da hızlı slot; 12 sn öter, zombiler ona gider, 45 sn sonra yeniden kurulur"],
		["g348", "Kurt Deresi bölümü (zorunlu): Ayşe Nine, çırayla ateşten ateşe, aç köpekler, röle kulesi, Ramo’nun telsizi, yayını koruma, boş bardak"],
		["g349", "Sisli Koru bölümü (zorunlu): Muhtar Fikret, çanla dört kayıp, ağaç ev, yoklama, tenekeli iplerin yönünden gelen saldırı"],
		["g350", "Hapishane yolu artık Kurt Deresi ve Sisli Koru’dan sonra açılıyor; Hapishane’ye varmış eski kayıtlar etkilenmiyor"],
		["g351", "Çamlıbel bölümü: altı fener, kafileyi yukarı çıkarma, dürbünle yedinci binayı bulma, fener kararı, sedir ve ortak kazan"],
		["g352", "Gizli yerler: haritada “?” görünür. Karanlık Koru: Sisli Koru’daki ağaç evin haritası; Yaban Tepe: Kurt Deresi’ndeki mağaranın notu; Sarnıç: Belediye girişindeki su haritası"],
		["g353", "Karanlık Koru: dönen kameraların kırmızı ışığından kaç, arkadan kabloyu kes, nöbetçinin defteri, asker yeleği"],
		["g354", "Yaban Tepe: Avcı Nafiz, beş iz, Topal’ı kayaya toslatma, vur ya da bırak, yaban dişi"],
		["g355", "Sarnıç: dalgalı taşlar, vanaları azdan çoğa kapatma, su çekilince mozaik, kamış nefeslik (su altında hava %28 yavaş biter)"],
		["g356", "Atlas’ın kayıtları 5-9 oyunda: Kurt Deresi, Sisli Koru, Karanlık Koru, Çamlıbel, Sarnıç"],
		["g357", "Finalde yardım: Yıldız’ın hortumu, Fikret’in mermisi, Nafiz’in tüfeği; kapanış kartlarında yeni kişiler. Halime artık suda değil iskelede"],
		["g358", "Üç yeni başarım: Dokuz Kayıt, Yol Üstü Dostlar, Haritada Olmayan"],
		["g359", "İniş alanı: Yağız balta isteyince patikanın başına gidip sınırda bekliyor, peşinden gelmiyor"],
		["g361", "Yağız’ın ve nöbetçilerin öldürdüğü zombi senin sayına yazılmıyor; öldürme sayısı harita değişince sıfırlanmıyor"],
		["g362", "Bilgisayarda görüntü iki kat çözünürlükte, kısa takılmada kalite düşmüyor, 120-240 Hz ekranda kareler düzenli"],
		["g363", "Korkuteli, Panematikos ve Fabrika bitince bir bidon benzin veriliyor; sonraki bölgeye gidecek yakıt hep oluyor"],
		["g364", "Final, belgeleri yayınla: Atlas vericinin kolunu çeviriyor, vapur açılınca Rasim’in helikopteri gelip onu halatla alıyor"],
		["g365", "Akıcılık: çam ağaçları hafifledi (görüntü aynı), bölge değiştirince eski bölge bellekten atılıyor; iniş haritası telefonda daha akıcı olmalı"],
		["g366", "Yeni müzikler (Test > “Müzik” düğmeleri 45 sn dinletir): gündüz 2, gece 2, ateş başı, Kurtbeli, su altı, Ana Merkez, final, kapanış yazıları"],
		["g367", "Ses belleği: müzik ve ortam sesleri yalnız duyulurken yükleniyor; uygulama arka plana alınınca müzik susuyor"],
		["g368", "Üç kayıt yeri: menüde Kayıtlar (Oyna, Yedekle, Sil, Yedekten yükle); yeni oyun eski kaydı silmiyor, boş yere açılıyor"],
		["g369", "Kayıt bozulursa bir önceki oyun gününün yedeği açılıyor"],
		["g370", "Köprü malzemesi yarıya indi, kamptakiler her sabah malzeme bırakıyor (Talha’yla konuştuktan sonra)"],
		["g371", "Bölge zorluğu sırayla artıyor: Değirmendere 2, Kurt Deresi ve Sisli Koru 4, Çamlıbel ve Burgaz 5"],
		["g372", "Geliştirici paneli şifreli: logoya 5 kez bas, şifreyi yaz"],
		["g373", "Dövüş (Korkuteli’den sonra): zombiler çevreni sarıp birlikte dalıyor, arkadan gelen daha çok vuruyor (ARKADAN! yazısı)"],
		["g374", "Türler: koşan arkana dolanır, zırhlı arkadakine siper olur, zehirli ölünce duman bırakır, çığlıkçı ötekileri hızlandırır"],
		["g375", "Her silahın tek özelliği var; çantada silaha dokununca ve üretimde sarı yazıyla görünüyor"],
		["g376", "Finalden sonra “Dünyada kal”: Rasim iskeleye geliyor, halata tutununca Yeşilköy"],
		["g377", "Yeşilköy: Nurcan’la konuş, dinamoyu çalıştır, üç dalga; sabah bir ödül seç. Her gece zorlaşıyor, 5. gecede kıran"],
		["g378", "Sessiz Vadi: Bakkal’da veresiye defteri, Kapıcı Dairesi’nde muhtarın anonsu; çantadan Oku"],
		["g379", "Yeni harita: mini haritada görev yeri dışarıdaysa kenarda sarı ok, peşindeki zombi kırmızı nokta. Büyük haritaya dokun: yeşil bayrak dikilir, mini haritada yön ve mesafe çıkar; bayrağa dokununca kalkar."],
		["g380", "Büyük haritayı yakınlaştır: dükkân ve kurum adları yazar. Yan bölgelerde (Belediye, Çamlıbel...) görev yeri haritada ve sağ üstte metreyle görünür."],
		["g381", "İlk harita: zombiler dibine girince Yağız hemen yetişiyor, iki okta bir zombi indiriyor. Toplam 12 zombi, iki grup. Ölünce olduğun yerde kalkıp devam ediyorsun."],
		["g382", "Yağız’la Sessiz Vadi’ye geçince başarım çıkmıyor; İlk Zombi vadide ilk zombiyi indirince geliyor"],
		["g383", "Yağız Azra’nın izinde bacağını kesiyor, seni Azra’ya yolluyor, kendisi topallayarak kampa dönüyor"],
		["g384", "Baraka işi artık Azra döndükten sonra Cansel Hanım’dan geliyor; 4 kumaş ve 5 odun veriyor"],
		["g385", "Tezgâh, inşa, çanta ve bütün listeler: parmağın düğmenin ya da kartın üstündeyken de kayıyor, kaydırırken yanlışlıkla basmıyor"],
		["g386", "Köpek eşyanın içine girip kalmıyor; takılınca çevresinden dolaşıyor"],
		["g388", "Köprü bitince Usta Talha kaybolmuyor: başında bekliyor, vedalaşıyor, sonra yürüyerek kampa dönüyor"],
		["g389", "Bina içinde (Bakkal vb.) tabanca ve bütün silahlar çalışıyor; içeride atılan mızrak geri alınıyor"],
		["g390", "Ölünce: eski seni indir, çantanın üstüne yürü, eşyalar kendiliğinden geri gelir. İki kez ölünce ilk çanta silinmiyor"],
		["g391", "Ayarlar > Ses sekmesi: müzik, efekt, ortam ve genel ses ayrı ayrı"],
		["g387", "Uçak enkazı ve Azra artık kampın dibinde değil, güneybatı ormanında (Işınlan > Uçak enkazı); Yağız yolu bulup götürüyor, ayak izleri oraya gidiyor"],
		["g392", "Öğretici baştan sona bitiyor: baraka adımında 4 kumaş veriliyor, dövüş adımında zombi kalmazsa yenisi geliyor"],
		["g393", "Zombiler yanlarındaki insanlara da saldırıyor (Saatçi Nazmi’nin yanına zombi çek): silahını çekip dövüşüyor, bağırıyor, ölmüyor"],
		["g394", "İsimler: Yağız, Azra, Talha, Cansel, Mehmet Çam (konuşmalarda da)"],
		["g395", "Üşüme yok; açlık ve susuzluk çok yavaş düşüyor; uçaktan bozuk telefon çıkmıyor"],
		["g396", "Ana görev ve yan görev can çubuğunun altında alt alta"],
		["g397", "Peşinden biri gelirken yerdeki eşya alınabiliyor (kişi ve köpek en son sırada)"],
		["g398", "Dükkân ve kapı tabelalarında okunur yazı yok, karalanmış; Sessiz Vadi’de bir ucu düşmüş"],
		["g399", "Menüde ve yüklenirken Z ortada; söz değişirken telsiz hışırtısı"],
		["g400", "Gölet, ağaç kütüğü, meşale, konserve ve bostan fidesi yeni model"],
		["g401", "Rasim’in emanet tabancası çantada 51. gözde; ölünce düşmüyor, finalde Rasim’e geri veriliyor"],
		["g402", "Yürüme, koşma ve durma artık yumuşak: dizler, dirsekler ve gövde oynuyor"],
		["g403", "Her silahın vuruşu ayrı: balta yukarıdan, beyzbol yandan, bıçak saplama; vuruşta kısa duraksama, zombi geri savruluyor"],
		["g404", "Yeni silahlar: yaba, nacak, taşlı ip (bacağa dolanır), kancalı ip (kendine çeker)"],
		["g405", "Zombilerin 54 ayrı kıyafeti var, her haritada başkası çıkıyor"],
		["g406", "Hayvanlar sürü geziyor, zombiden ve silahtan kaçıyor; domuz dövüşüyor; zombiler hayvan avlıyor, yere atılan çiğ ete geliyor"],
		["g407", "İnsanlar gündüz geziyor, gece ateş başında oturuyor; yanlarına gidince duruyorlar"],
		["g408", "Balık: olta, şamandıra, üç yeni balık; Mehmet Çam’ın “Paşa” görevi"],
		["g409", "Her yeni bölgeye ilk gidiş ayrı: sal, traktör, motor, ambulans, drezin, bisiklet, yaya, teleferik, otobüs. Sonraki gidişler kamyonetle"],
		["g410", "Motorla kaçış: parmakla yön, düğmeyle vuruş, tünel, sürü, köprüden uçuş; dönüşte Hasan Usta motorunu soruyor"],
		["g411", "Salla dere inişi (Değirmendere’ye ilk gidiş): akıntı, kayalar, salı tutan zombiler, şelale"],
		["g412", "Yardım sandığı: 4. günden sonra uçak geçer, paraşütle sandık iner, dumanı tüter; zombiler de gelir (admin: Dünya → Sandık at)"],
		["g413", "Eskici Bekir: 3. günden sonra bazı sabahlar arabasıyla gelir, takas yapar, akşam gider"],
		["g414", "Define haritası: zombiden ya da Bekir’den; çantadan Haritaya bak → işarete git → KAZ"],
		["g415", "Telefonu yan çevir: oyun yatay düzene geçer (sol çubuk, sağ düğmeler); çanta, harita, menü yan ekrana göre. Ayarlar → Yan çevirince"],
		["g416", "İngilizce: menüde sağ alttaki düğme ya da Ayarlar → Dil; konuşmalar, görevler, eşyalar, harita İngilizce"],
		["g417", "Ana görev haritanın altında, yan görevler (en çok 3) can barının altında alt alta"],
		["g418", "Yağma azaldı: kutularda yemek, su, bandaj seyrek; bazı kutular boş, her zombiden eşya düşmüyor; görevin istediği eksik kalmıyor"],
		["g419", "Dükkânların tabelası yanında resimli pano: kahvede fincan, kasapta et, fırında ekmek, hastanede artı"],
		["g420", "Üs: evin yanına İş Tahtası kur, Kadir gelir. İş ver, sabah ambara bak, üssü büyüt (Dünya > Üs)"],
		["g421", "Üs baskını: gece üsteyken iki dalga gelir, nöbetçi yardım eder; uzaktaysan defterde yazar"],
		["g422", "Boss: Kasap (Sessiz Vadi sonu) koşarken ağaca, kayaya çarpınca sersemler, o an vur (Dünya > Boss çağır)"],
		["g423", "Boss: Gece Bekçisi (Korkuteli sonu) projektör yanınca ışığa dalar; düdüğü çalarken vurursan kesilir"],
		["g424", "Boss: Başhekim (Panematikos sonu) serum askıları durdukça iyileşir, üçünü de devir"],
		["g425", "Boss: Kaynakçı (Fabrika sonu) buhar vanasının yanına çek, üç levhası düşsün"],
		["g426", "Fırtına: bazı yağmurlar fırtınaya döner; zombiler duymaz, yıldırım düştüğü yerdeki zombiyi öldürür (Dünya > Fırtına)"],
		["g427", "Sis: bazı sabahlar; görüş daralır, zombiler de seni zor görür (Dünya > Sis)"],
		["g429", "Kara Bayrak'tan iki kişi kampa gelip haraç istiyor (yeni oyunda, ilk insan dövüşü burada başlıyor)"],
		["g430", "Yolda yardım isteyen: zombileri indir, konuş; yemek verirsen 3 gün sonra karşılığı geliyor (Dünya > Olay çağır)"],
		["g431", "Yanan kulübe: kapıyı ıslatıp gir ya da omuz at; geç kalırsan çatı çöküyor"],
		["g432", "Yol kenarındaki yaralı: bazen tuzak. Etrafa göz atınca ipucu veriyor"],
		["g433", "Terk edilmiş kervan: üç bavul, bir defter"],
		["g434", "Haydutlar artık vurmadan önce silahını kaldırıyor; geri çekilince ıskalıyor. Hepsi aynı anda ateş etmiyor"],
		["g435", "Üs baskınında zombiler çite takılıp uzakta kalmıyor"],
		["g436", "Üstekilerin görevleri: Kadir tohumluk (sıcak soğuk), Feride kırılacak paketler, Haluk karantina hattı"],
		["g437", "Üstekilerin görevleri: Sultan düğün kazanı (karıştırma), İsmail Usta dört direk (sıra bulmacası), Defne kedi (eğilerek yaklaş)"],
		["g438", "Kedi Siren görevden sonra üste yaşıyor, sevilince enerjin doluyor"],
		["g439", "Hız: takılmalar azaldı, ilk açılış %18 daha az indiriyor"],
		["g440", "Nöbet (ana menüde): dalga dalga zombi, her dalgadan sonra üç karttan biri, 5'in katlarında boss. Ana oyunun kaydına dokunmaz"],
		["g441", "Nöbet: en iyi derece menüdeki düğmede yazıyor"],
		["g442", "Kapıların önü açık: Burgaz (Çay Bahçesi, PTT, Pyrgos), Belediye ve Kurt Deresi’nde kapıyı ağaç, bisiklet ya da çöp kapatmıyor"],
		["g444", "Bölge indirme: internet kopunca kendisi yeniden dener, yarım inen dosya oyunu kilitlemez"],
		["g447", "Kara Bayrak kampa artık hemen gelmiyor: baraka bittikten en az bir gün sonra, sen kamptayken öğleden sonra (Işınlan > Kara Bayrak kampa)"],
		["g455", "Bot oynasın: panelin en üstündeki düğme. Bot yeni oyuna başlar, sen izlersin; hata bulunca durur, kırmızı halkayla yerini gösterir"],
		["g456", "Bot oynarken soldaki düğmeler: DUR, hız (1x 2x 3x), BEN (sen oynarsın, BOT'a basınca devam eder), NOT, RAPOR (Kopyala)"],
		["g457", "Bot kapanınca kendi kaydın ve ayarların aynen duruyor"],
		["g458", "İlk haritada uzakta takılmış tek zombi kalsa da Yağız konuşup baltayı görüyor"],
		["g459", "GEÇ düğmesinin dolması şeklin içinde kalıyor, köşelerden taşmıyor"],
		["g460", "Bot 1x’te yürüyor, 2x ve 3x’te koşuyor; iniş alanında Rasim’in tabancasıyla ateş ediyor, mermi bitince yumruğa geçiyor"],
		["g461", "Yeni oyunda tanımadığın kişinin adı yazmıyor (Yabancı, Yaşlı Adam, Nöbetçi); adını söyleyince ya da biri anınca çıkıyor"],
		["g462", "Azra’yı bul görevinde küçük ayak izleri kamptan enkaza kadar gidiyor; büyük kanlı izler ayrı ve gerçek ayak izi şeklinde"],
		["g463", "Kayaların ve hurdaların içine girilmiyor, kenarından kayıyorsun"],
		["g464", "Haritanın kıyısında mini haritada çizgiler yok, dışarısı koyu orman"],
		["g465", "Yeni ışık: gündüz gölgeler derin, gece ateşin çevresi sıcak, köşeler hafif karanlık; “düşük grafik” açıkken kapalı"],
		["g466", "Ağaçlar yeni: gür çam, ladin, kızılçam, meşe, huş; oyuncunun önüne giren ağaç seyrelip onu gösterir"],
		["g467", "Evlerde baca, anten, çanak, güneş enerjisi, klima, çamaşır, sarmaşık, afiş; duvar dibinde odun, çöp, saksı. Kapılar kapanmıyor"],
		["g468", "Kaldırım ve çarşı zemini taş taş döşeli, aralarından ot çıkıyor"],
		["g469", "Deniz koyu mavi, kıyıda sert beyaz kareler yok"],
		["g470", "Karakter dönerken yumuşak dönüyor, koşarken dönüşe yatıyor, dururken nefes alıp etrafa bakıyor"],
		["g471", "Başıboş zombinin kolları sarkık; seni görünce kaldırıyor, her biri farklı tutuyor"],
		["g472", "Vuruşta silah izi, kıvılcım; ağaç keserken yaprak ve talaş"],
		["g473", "Öğreticideki çit artık kesintisiz: aralıklı görünüp geçilmeyen yer yok, ortadaki açıklıktan geçiliyor"],
		["g474", "Eve ya da binaya girince çevre siyah değil, dışarısı bulanık ve puslu görünüyor; gece koyulaşıyor"],
		["g475", "Kamptaki bank direkten uzaklaştı; bütün haritalarda yarım metrelik aralıklardan geçiliyor (hapishane hariç)"],
		["g476", "Kampın batısında ve doğusunda da kapı var"],
		["g477", "Çantada karakter yakından görünüyor: kıyafeti ve elindeki alet, sürükleyince dönüyor, seçtiğin aleti eline alıyor"],
		["g478", "Köprüdeki üçlerden sonra Usta Talha köprüye kendisi geliyor; dürbün, nöbet ve malzeme işleri için kampa dönülmüyor"],
		["g479", "Köprüyü onar görevinin altında eksik malzemeler yazıyor: çantadaki / gereken (baraka görevinde de)"],
		["g480", "Kampın güneyindeki tepenin dibinde karakter görünüyor"],
		["g481", "Sürünen zombi ölünce arkaya fırlamıyor, olduğu yerde kalıyor"],
		["g482", "Köprüden belediyeye: kahve ile bakkalın arasında geniş sokak, içinde 4 zombi; meydana çıkıyor"],
		["g483", "Geliştirici paneli telefonda ekrana sığıyor, Test sekmesi dahil"],
		["g484", "Vuruş ve nişan tek hedefe kilitleniyor (ayağında kırmızı halka): yabancı araya girince ya da yürürken kaymıyor, tabanca baktığın yöndekine gidiyor"],
		["g485", "Köprü 3 bölümde bitiyor: her bölüm 14 kalas, 8 kontrplak, 8 çivi, 14 taş, 3 çelik; eski kayıtta bölüm sayısı doğru çevriliyor"],
		["g486", "Köprü nöbetleri zor: 1) karşıda 12 zombi 2) 3 bağ kalas, her birinde 3 zombi 3) arkadan 8, sonra karşıdan 12 (ikisi iri)"],
		["g487", "Demir bol: kampın çevresinde 9 yeni hurda yığını, hurdaya her vuruşta bir demir fazla, kutularda daha çok demir"],
		["g451", "Çantada sargı, yemek ya da alet seç: altta üç hızlı yuva çıkar, dokununca atar, seçili olana dokununca çıkarır"],
		["g452", "Dolu hızlı slota uzun bas: Slotu boşalt düğmesi var; biten eşya yuvayı boşaltır"],
		["g453", "Otomatik vuruş çalışıyor: elde balta, sopa ya da yumruk varken yanına gelen zombiye kendiliğinden vurur (Ayarlar’dan kapanır; tabanca ateş etmez, eğilirken vurmaz)"],
		["g454", "İlk haritada zombiden yalnız dal ya da taş düşüyor, o da balta yapılana kadar; başka yerlerde aynı eşyalar tek yığın"],
		["g449", "Kaçırılma: Kara Bayrak konuşuyor, seni ormandaki kampına götürüyor; ipi kes, çantanı al, kaç ya da kapış; düşersen ipi kestiğin yerden devam (Işınlan > Kara Bayrak kampa)"],
		["g450", "Kaçırılmadan dönünce Azra sana koşuyor, sonra yerine dönüyor; Mehmet Amca Bora’yı anlatıyor"],
		["g448", "Baskında ya da zombi yaklaşınca Azra ve kamptakiler kaçıp saklanıyor, tehlike geçince yerine dönüyor"],
		["g446", "iPhone: ilk haritadan Sessiz Vadi’ye geçerken bölge iniyor, yükleme çubuğu doluyor"],
		["g445", "Üretim: Taş Balta listede en üstte, seviyesi yetmeyenler en altta"],
		["g443", "Yürüyüş: insanlar ve zombiler yerde kaymıyor, adım hızları yürüdükleri yola uyuyor; zombiler itişirken sekmiyor, saldırırken öne ışınlanmıyor"],
		["g428", "İkinci tur: oyunu bitirince menüde Yeni oyun > 2. Tur; zombiler sert, eşyalar başka yerde, bir eşya seninle gelir (Dünya > İkinci turu aç)"],
		["g180", "Köprü bitince yanında artık boşuna BAK çıkmıyor; yatakta UYU, sandıkta AÇ, tezgâhta ÜRET yazıyor"],
		["g181", "Tezgâhta silah, alet, zırh ve çanta yaparken karakter masaya geçip çekiçle dövüyor, bitince müziksiz, sessizce alıyor"],
		["g182", "Üretim sırasında yürüyünce ya da hasar alınca iş yarım kalıyor, malzeme eksilmiyor"],
		["g183", "Baraka, çit, kümes, bostan… kurarken karakter çevresinde dolaşıp çekiç sallıyor, parçalar uçup yerine oturuyor, yapı yükseliyor"],
		["g184", "İnşaatta yürüyünce iş duruyor, durunca sürüyor; oyunu kapatıp açınca kaldığı yerden devam ediyor"],
		["g185", "Oyun ağırlaşınca arada bir an ekranın kararması düzeldi"],
		["g186", "Kur’a basınca önce yer seçme ekranı açılıyor: oyun duruyor, parmakla sürükle, DÖNDÜR, KUR, VAZGEÇ; kırmızı karede kurulmuyor"],
		["g187", "Yer uzaktaysa karakter önce oraya yürüyüp sonra kuruyor; yapının altındaki çalı ve otlar temizleniyor"],
		["g188", "Ateşte PİŞİR ve KAYNAT: karakter diz çöküyor, balık ve et şişte, yumurta tavada, pilav ve su tencerede; malzeme bitene kadar sürüyor"],
		["g189", "Bandaj ve ilk yardım kolu sararak uygulanıyor (1,5–2 sn), sararken ağır yürünüyor, vurunca bozuluyor ama bandaj gitmiyor"],
		["g190", "Hızlı slota yemek konabiliyor; yerken ve içerken hareketi var, yürürken yenebiliyor"],
		["g191", "Pişmiş balıklar artık yeniyor (hamsi 25 … lüfer 75 tokluk); Zeynep her cins pişmiş balığı kabul ediyor"],
		["g192", "Yol sahnesi: Korkuteli, Panematikos, Fabrika ve Hapishane’ye ilk gidişte kamyonet yolda, ufukta bölge, karakter konuşuyor (Test > Hızlı geçiş > Yol düğmeleri)"],
		["g193", "Yol sahnesinde ekrana dokununca sıradaki söz, GEÇ ile atlama; bölge bu sırada iniyor"],
		["g194", "Bölgeye varınca kamyonet sürerek geliyor, duruyor, karakter iniyor"],
		["g195", "Yer seçerken kamp ateşi, kapan ve tuzağın üstüne bir şey kurulamıyor"],
		["g196", "Titreşim: hasar, silah, ağaç kesme, balık vurması, seviye, ölüm (Ayarlar > Titreşim; iPhone tarayıcısı desteklemiyor, Android’de çalışır)"],
		["g197", "Yatakta UYU: karakter yorganın altında, üstte ay batıp güneş doğuyor, sabah aydınlık başlıyor; dokununca uyanıyor"],
		["g198", "Uyku Tulumu artık çalışıyor: çantadan UYU; can %75’e kadar dolar, açıkta üşütür, 22 m içinde zombi varsa uyutmaz"],
		["g200", "Yeni binalar: Korkuteli’de karakol ve eczane, Panematikos’ta ilkokul, Fabrika’da benzinlik (Test > Hızlı geçiş, o bölgedeyken Bina düğmesi)"],
		["g201", "Karakolda silah dolabı ve nezarethane, okulda okul çantası çıkabilen dolaplar, benzinlikte aranabilen iki pompa"],
		["g202", "Başarımlar: kazanınca üstten rozetli levha iniyor; Duraklat > Başarımlar listesinde 22 rozet, ilerleme çubukları"],
		["g203", "Kamp büyüyor: Zeynep’in her işi bitince yeni yapı (revir çadırı, balık askısı, kapı siperi, bostan, nöbet kulesi, kundura tezgâhı) (Test > Kamp +1)"],
		["g204", "Azra dönünce salıncak, altı iş bitince ateşin üstünde ışık dizisi"],
		["g205", "Hemşire Selma günde bir kez canı dolduruyor, Bekçi Yunus kulenin yanında"],
		["g213", "Kule kurulunca kampa zombi yaklaşırsa Yunus çanı çalıyor ve yönü söylüyor (45 sn’de bir)"],
		["g206", "Kulübe ve Taş Ev iskeleyle, parça parça yükseliyor; yarım kalırsa yanına dönünce sürüyor"],
	["g11", "Baraka, yatak, tezgâh, çit, kamp ateşi yeni voxel modelleriyle görünüyor"],
	]],
	["Kayıt", [
		["k1", "Çık, 'Devam et': konum, çanta, kesilen ağaçlar aynı"],
		["k2", "Yeni oyun eski kaydı siliyor"],
		["k3", "Telefonda siteyi kapat-aç: Devam et çalışıyor"],
	]],
]

var test_durum := {}


var oyun: Node
var panel: PanelContainer
var icerik: VBoxContainer
var sekme := 0
var acik_bolum := {}
var sekme_dugme: Array = []
var ara_e: LineEdit
var _ara_t := 0.0
var _hepsi := false      # arama: bütün bölümler açık çizilir


func _init() -> void:
	layer = 31
	process_mode = Node.PROCESS_MODE_ALWAYS


func kur(o: Node) -> void:
	oyun = o
	var d := UI.dugme("⚙", false, 38, 18)
	d.position = Vector2(10, 114)
	d.size = Vector2(38, 38)
	d.custom_minimum_size = Vector2(38, 38)
	d.pressed.connect(func() -> void:
		panel.visible = not panel.visible
		_ciz())
	add_child(d)

	panel = UI.panel(Color(0.08, 0.08, 0.06, 0.96))
	panel.visible = false
	panel.anchor_right = 1.0
	panel.offset_left = 8
	panel.offset_right = -8
	panel.offset_top = 160
	panel.offset_bottom = 640
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	panel.add_child(v)
	v.add_child(UI.etiket("GELİŞTİRİCİ PANELİ — oyuncular görmez", 11, Color("#c0392b"), 800))
	var bh := HBoxContainer.new()      # izlenen bot (izle.gd)
	bh.add_theme_constant_override("separation", 6)
	_dugme(bh, "Bot oynasın (sıfırdan)", func() -> void:
		if Oturum.bot_izle:
			return
		oyun.kaydet()
		load("res://kodlar/izle.gd").baslat())
	_dugme(bh, "Son bot raporu", func() -> void:
		var I = load("res://kodlar/izle.gd")
		I.rapor_ekrani(self, I.son_rapor(), func() -> void: pass))
	v.add_child(bh)
	var s := HBoxContainer.new()
	s.add_theme_constant_override("separation", 4)
	for i in SEKMELER.size():
		var b := UI.dugme(SEKMELER[i], false, 34, 12)
		b.custom_minimum_size.x = 0
		for st in ["normal", "hover", "pressed", "focus"]:
			var sb: StyleBox = b.get_theme_stylebox(st).duplicate()
			sb.content_margin_left = 3
			sb.content_margin_right = 3
			b.add_theme_stylebox_override(st, sb)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			sekme = i
			_ciz())
		s.add_child(b)
		sekme_dugme.append(b)
	v.add_child(s)
	var ah := HBoxContainer.new()   # arama: bütün sekmelerde
	ah.add_theme_constant_override("separation", 6)
	ara_e = LineEdit.new()
	ara_e.placeholder_text = "Ara: balta, köprü, hastane…"
	ara_e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ara_e.custom_minimum_size.y = 38
	ara_e.add_theme_font_override("font", UI.HUD.yazi_tipi(700))
	ara_e.add_theme_font_size_override("font_size", 14)
	ara_e.text_changed.connect(func(_t: String) -> void: _ara_t = 0.25)
	ara_e.gui_input.connect(_ara_dokun)
	ah.add_child(ara_e)
	ah.add_child(UI.carpi(func() -> void:
		ara_e.text = ""
		_ciz()))
	v.add_child(ah)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	icerik = VBoxContainer.new()
	icerik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	icerik.add_theme_constant_override("separation", 4)
	sc.add_child(icerik)


func _process(dt: float) -> void:
	if _ara_t > 0.0:
		_ara_t -= dt
		if _ara_t <= 0.0:
			_ciz()


## Telefonda tarayıcının ekran klavyesi açılmıyor: kendi kutusuyla sorulur
func _ara_dokun(e: InputEvent) -> void:
	if not OS.has_feature("web") or not (e is InputEventMouseButton and e.pressed) or not bool(JavaScriptBridge.eval("matchMedia('(pointer: coarse)').matches", true)):
		return
	get_viewport().set_input_as_handled()
	ara_e.release_focus()
	var r = JavaScriptBridge.eval("window.prompt('Ne arıyorsun?', %s)" % JSON.stringify(ara_e.text), true)
	if r != null:
		ara_e.text = str(r)
		_ciz()


static func _sade(t: String) -> String:
	t = t.replace("İ", "i").replace("I", "i").to_lower()
	for p in [["ı", "i"], ["ş", "s"], ["ğ", "g"], ["ü", "u"], ["ö", "o"], ["ç", "c"], ["â", "a"], ["î", "i"], ["’", "'"]]:
		t = t.replace(p[0], p[1])
	return t


func _uyar(t: String, q: PackedStringArray) -> bool:
	var s := _sade(t)
	for k in q:
		if not s.contains(k):
			return false
	return true


## Aranan sözcükler bütün sekmelerde süzülür: eşleşmeyen düğme, ayar ve test satırı gizlenir
func _ara_ciz(q: PackedStringArray) -> void:
	_hepsi = true
	var es := sekme
	for i in SEKMELER.size():
		sekme = i
		var b := icerik.get_child_count()
		if i == S_TEST:
			_test_ciz()
		else:
			_sekme_ciz()
		var bas := UI.etiket(str(SEKMELER[i]).to_upper(), 12, Color("#f0b04a"), 900)
		icerik.add_child(bas)
		icerik.move_child(bas, b)
		var var_mi := false
		for k in range(b + 1, icerik.get_child_count()):
			var c: Control = icerik.get_child(k)
			if c is GridContainer:
				var n := 0
				for d in c.get_children():
					d.visible = _uyar(str(d.get("text")), q)
					n += int(d.visible)
				c.visible = n > 0
			elif c is HBoxContainer:
				var y := ""
				for e in c.get_children():
					if e is Label:
						y += str(e.text) + " "
				c.visible = _uyar(y, q) and not (i == S_TEST and k == b + 1)
			elif c is Button:
				c.visible = false if (str(c.text).ends_with("▾") or str(c.text).ends_with("▸")) else _uyar(str(c.text), q)
			else:
				c.visible = false
			var_mi = var_mi or c.visible
		bas.visible = var_mi
	sekme = es
	_hepsi = false
	if not icerik.get_children().any(func(c): return c.visible and not c.is_queued_for_deletion()):
		icerik.add_child(UI.etiket("Bir şey bulunamadı.", 13, UI.KREM, 700))


func _bolum(ad: String, id: String, govde: Callable) -> void:
	var b := UI.dugme("%s  %s" % [ad, "▾" if acik_bolum.get(id, false) else "▸"], false, 36, 13)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(func() -> void:
		acik_bolum[id] = not acik_bolum.get(id, false)
		_ciz())
	icerik.add_child(b)
	if _hepsi or acik_bolum.get(id, false):
		var g := GridContainer.new()
		g.columns = 3
		g.add_theme_constant_override("h_separation", 4)
		g.add_theme_constant_override("v_separation", 4)
		g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		icerik.add_child(g)
		govde.call(g)


var _topla = null   # dizi ise düğme çizilmez, [yazı, işlev] olarak toplanır (harita sekmesi)


func _dugme(kap: Control, yazi: String, f: Callable) -> void:
	if _topla != null:
		_topla.append([yazi, f])
		return
	var b := UI.dugme(yazi, false, 34, 11)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART      # uzun yazı alta geçer, panel ekrandan taşmaz
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_vertical = Control.SIZE_FILL
	b.pressed.connect(f)
	kap.add_child(b)


func _anahtar(ad: String, ozellik: String) -> void:
	icerik.add_child(UI.satir(ad, UI.ac_kapa(Oturum.get(ozellik), func(v: bool) -> void: Oturum.set(ozellik, v))))


func _test_yukle() -> void:
	var c := ConfigFile.new()
	if c.load(TEST_YOL) == OK:
		for k in c.get_section_keys("test"):
			test_durum[k] = c.get_value("test", k, false)


func _test_kaydet() -> void:
	var c := ConfigFile.new()
	for k in test_durum:
		c.set_value("test", k, test_durum[k])
	c.save(TEST_YOL)


func _test_ciz() -> void:
	var o := oyun
	if test_durum.is_empty():
		_test_yukle()
	var top := 0
	var tam := 0
	for g in TESTLER:
		for t in g[1]:
			top += 1
			if test_durum.get(t[0], false):
				tam += 1
	var ust := HBoxContainer.new()
	var sy := UI.etiket("%d / %d denendi" % [tam, top], 14, Color("#f0b04a"), 800)
	sy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ust.add_child(sy)
	var sf := UI.dugme("Sıfırla", false, 32, 12)
	sf.custom_minimum_size.x = 84
	sf.pressed.connect(func() -> void:
		test_durum.clear()
		_test_kaydet()
		_ciz())
	ust.add_child(sf)
	icerik.add_child(ust)
	_bolum("Hızlı geçiş ve eşya (hepsi)", "tgit", _hizli)
	var gr: Array = []      # uzun gruplar 25'erlik parçalara bölünür, en yenisi en üstte
	for g in TESTLER:
		var L: Array = g[1]
		if L.size() <= 30:
			gr.append([g[0], L])
			continue
		var sr: Array = L.duplicate()
		sr.sort_custom(func(x, y): return int(str(x[0]).substr(1)) > int(str(y[0]).substr(1)))
		var i0 := 0
		while i0 < sr.size():
			gr.insert(int(i0 / 25.0), ["Son eklenenler" if i0 == 0 else "%s %d" % [g[0], int(i0 / 25.0) + 1], sr.slice(i0, i0 + 25)])
			i0 += 25
	for g in gr:
		var gid := "t_" + str(g[0])
		var bit: int = g[1].filter(func(t): return test_durum.get(t[0], false)).size()
		_bolum("%s  %d/%d" % [g[0], bit, g[1].size()], gid, func(_g: Control) -> void: pass)
		if not _hepsi and not acik_bolum.get(gid, false):
			continue
		for t in g[1]:
			var id: String = t[0]
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 8)
			var b := UI.dugme("☑" if test_durum.get(id, false) else "☐", test_durum.get(id, false), 34, 16)
			b.custom_minimum_size.x = 40
			b.pressed.connect(func() -> void:
				test_durum[id] = not test_durum.get(id, false)
				_test_kaydet()
				_ciz())
			h.add_child(b)
			var l := UI.etiket(t[1], 13, UI.KREM, 600)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(l)
			icerik.add_child(h)


## Bölümlere ve sahnelere atlayan bütün düğmeler
func _hizli(g: Control) -> void:
	var o := oyun
	_dugme(g, "Başlangıç", func() -> void: o.isinla(o.veri.start.x, o.veri.start.z))
	_dugme(g, "Uçak enkazı", func() -> void: o.isinla(14.5, 125.5))
	for yr in [["Meydan", 56.0, 27.4], ["Hastane", 56.0, 10.6], ["İtfaiye", 75.0, 9.4], ["Çarşı", 40.0, 39.4], ["Pazar", 58.6, 42.0], ["Otogar", 73.0, 41.6], ["Karantina noktası", 30.5, 59.0]]:
		_dugme(g, "Şehir: " + yr[0], func() -> void: o.isinla(yr[1], yr[2]))
	_dugme(g, "Eski Belediye", func() -> void: o.isinla(40.5, 11.0))
	_dugme(g, "Kırık köprü", func() -> void: o.isinla(39.0, 99.5))
	_dugme(g, "Azra kuşatması", func() -> void:
		for k in {"murF": 1, "inisBit": 1, "elfH": 1, "elf": 1, "ms": 5}:
			o._bayrak[k] = {"murF": 1, "inisBit": 1, "elfH": 1, "elf": 1, "ms": 5}[k]
		o.isinla(46.0, 122.0))
	_dugme(g, "Kara Bayrak kampa", func() -> void:
		if o.kacir_yon.aktif():
			return
		for k in ["kbz", "kbA", "kbC", "kbS2", "kbD", "kbS"]:
			o._bayrak.erase(k)
		o._bayrak["elf"] = 3
		o._bayrak["cmp"] = 1
		o.isinla(58.5, 118.5)
		o.baskin_yon.kb_getir())
	_dugme(g, "Köprü görevi +1", func() -> void:   # Mehmet'in emanetinden Talha'ya: sıradaki adım
		for k in {"murF": 1, "inisBit": 1, "elfH": 1, "elf": 3, "ms": 6, "cmp": 1, "cem": 1, "silS": 1}:
			o._bayrak[k] = {"murF": 1, "inisBit": 1, "elfH": 1, "elf": 3, "ms": 6, "cmp": 1, "cem": 1, "silS": 1}[k]
		o._bayrak["kg"] = mini(10, int(o._bayrak.get("kg", 0)) + 1)
		if int(o._bayrak.kg) == 10:
			o._bayrak["brgInfo"] = 1
		o.hud.duyur("Köprü görevi %d" % int(o._bayrak.kg), str(o.ana_gorev().get("t", "")), 3.0)
		o.dg_goster())
	_dugme(g, "Köprü bölümü başlat", func() -> void:
		o._bayrak["brgInfo"] = 1
		if not o.nehir_yon.yapiliyor() and not o._bayrak.has("brg"):
			o.nehir_yon._insaat_basla()
		o.isinla(39.0, 99.5))
	_dugme(g, "Kamyonet", func() -> void: o.isinla(36.4, 31.7))
	_dugme(g, "Kamyonet hazır", func() -> void:
		for k in ["rec1", "arcG", "arcA", "arcL", "arcB", "arcT", "arc"]:
			o._bayrak[k] = 1
		o._bayrak["arcY"] = 5
		o.arac_yon._gorunum()
		o.isinla(36.4, 31.7))
	for yb in [["korkuteli", "Yol: Korkuteli"], ["fabrika", "Yol: Fabrika"], ["hapishane", "Yol: Hapishane"], ["sarikaya", "Yol: Sarıkaya"], ["belediye", "Yol: Belediye"], ["kurt_deresi", "Yol: Kurt Deresi"], ["sisli_koru", "Yol: Sisli Koru"], ["camlibel", "Yol: Çamlıbel"], ["karanlik_koru", "Yol: Karanlık Koru"], ["yaban_tepe", "Yol: Yaban Tepe"], ["sarnic", "Yol: Sarnıç"], ["kurtbeli", "Yol: Kurtbeli"], ["panematikos", "Motor: oyna"], ["degirmendere", "Sal: oyna"]]:   # sahneyi yolculuk etmeden izle
		_dugme(g, yb[1], func() -> void:
			if not await Oturum.ek_hazirla():
				return
			var du: bool = get_tree().paused
			get_tree().paused = true
			var y = load("res://kodlar/%s.gd" % {"panematikos": "motor", "degirmendere": "sal"}.get(yb[0], "yol")).new()
			y.kur(o, yb[0])
			y.hazir = true
			await y.bitti
			y.queue_free()
			get_tree().paused = du)
	_dugme(g, "Tekne: batış ve dalgıç", func() -> void:
		var du2: bool = get_tree().paused
		get_tree().paused = true
		if not await Oturum.bolge_hazirla("sualti"):   # modeller ayrı pakette
			get_tree().paused = du2
			return
		var tk = load("res://kodlar/tekne.gd").new()
		tk.kur(o)
		await tk.bitti
		tk.queue_free()
		get_tree().paused = du2)
	for kb2 in [["Kurtbeli: baştan", 0, 78.4, 143.4], ["Kurtbeli: sürünün önü", 5, 80.0, 120.0], ["Kurtbeli: siren", 6, 86.6, 19.0]]:
		_dugme(g, kb2[0], func() -> void:
			for kb in ["krt", "krt_bitti", "krtK", "krtN", "krtD", "krtDok", "krtKoku"]:
				o._bayrak.erase(kb)
			if kb2[1] > 0:
				o._bayrak["krt"] = kb2[1]
			if kb2[1] == 6:
				o._bayrak["krtK"] = 1
			o._bolgeye_git("kurtbeli", kb2[2], kb2[3], 0.0, -1.0, false))
	for mz in [["gündüz 2", "gunduz2", ""], ["gece 2", "gece2", ""], ["ateş başı", "kamp", ""], ["Kurtbeli", "suru", "kurtbeli"], ["su altı", "su", "sualti"], ["Ana Merkez", "tesis", "tesis"], ["final", "final", "burgaz"], ["kapanış", "kapanis", "burgaz"]]:
		_dugme(g, "Müzik: " + mz[0], func() -> void:
			if mz[2] != "":
				await Oturum.bolge_hazirla(mz[2])
			Ses.dene(mz[1]))
	for kb3 in [["Burgaz: görev baştan", 0, 149.9, 86.0], ["Burgaz: kilise", 3, 128.4, 99.0], ["Burgaz: çan", 5, 125.6, 96.0]]:
		_dugme(g, kb3[0], func() -> void:
			for kb in ["ada", "ada_pano", "ada_posta", "ada_sadirvan", "ada_izgara0", "ada_izgara1", "ada_izgara2"]:
				o._bayrak.erase(kb)
			o._bayrak["su_bitti"] = 1
			o._bayrak["ada"] = kb3[1]
			o._bolgeye_git("burgaz", kb3[2], kb3[3], 0.0, -1.0, false))
	for kb5 in [["Final: baştan", "burgaz", 1, 160.9, 86.0], ["Final: kamp", "sessiz_vadi", 4, 58.0, 121.0], ["Final: iskele", "burgaz", 8, 162.0, 86.0], ["Final: Korur", "burgaz", 10, 166.0, 86.0]]:
		_dugme(g, kb5[0], func() -> void:
			for kb in o._bayrak.keys():
				if str(kb).begins_with("fin") or kb == "bitti":
					o._bayrak.erase(kb)
			o._bayrak.merge({"su_bitti": 1, "ada": 9, "tes": 12, "fin": kb5[2], "fin_herkes": 1}, true)
			if kb5[2] > 4:
				o._bayrak["fin_cemal"] = 1
			if kb5[1] == "sessiz_vadi":
				o._bayrak.merge({"cmp": 1, "elf": 3, "murF": 9, "brg": 1, "cem": 1}, true)
			o._bolgeye_git(kb5[1], kb5[3], kb5[4], 0.0, -1.0, false))
	for vb in [["Vadi: şelale", 114.8, 20.6], ["Vadi: viyadük", 106.4, 57.0], ["Vadi: meydan", 54.0, 67.0], ["Vadi: köprünün kuzeyi", 38.6, 80.0], ["Vadi: kamyonet", 10.6, 75.4]]:
		_dugme(g, vb[0], func() -> void:
			if o.bolge == "sessiz_vadi":
				o.isinla(vb[1], vb[2])
			else:
				o._bolgeye_git("sessiz_vadi", vb[1], vb[2], 1.0, 0.0, false))
	for kb9 in [["Hapishane: baştan", 0, 166.0, 134.2, 0], ["Hapishane: ilaç ve kroki", 0, 166.0, 134.2, 1], ["Hapishane: kutu", 0, 38.0, 125.0, 1], ["Hapishane: kapı açık", 3, 88.0, 128.0, 0]]:
		_dugme(g, kb9[0], func() -> void:
			for kb in o._bayrak.keys():
				if str(kb).begins_with("brn"):
					o._bayrak.erase(kb)
			if kb9[1] == 0:
				for kb in ["kemal", "pwr", "mavi", "bossK", "sec", "tar"]:
					o._bayrak.erase(kb)
				for i in 8:
					o.gorev.erase("hapishane:kemal" + ("" if i == 0 else ".%d" % i))
			o._bayrak["brn"] = kb9[1]
			if kb9[4] == 1:
				o.envanter["kroki"] = 1
				o.envanter["uykuIlaci"] = 3
			o._bolgeye_git("hapishane", kb9[2], kb9[3], 0.0, -1.0, false))
	for kb8 in [["Panematikos: baştan", 0, 60.0, 121.0], ["Panematikos: değirmen", 1, 110.0, 80.0], ["Panematikos: bahçe", 3, 60.0, 60.0], ["Panematikos: koğuş", 4, 92.0, 36.0], ["Panematikos: dosyalar", 6, 62.0, 34.0], ["Panematikos: kaçış gecesi", 7, 64.0, 32.0]]:
		_dugme(g, kb8[0], func() -> void:
			for kb in o._bayrak.keys():
				if str(kb).begins_with("pn") or str(kb) in ["panematikos:c0_temiz", "panematikos:c1_temiz", "panematikos:pnPusu"]:
					o._bayrak.erase(kb)
			var sr := ["u0", "u0.1", "u0.2", "u1", "u1.1", "u1.2", "u1.3", "u1.4", "u1.5"]
			for i in sr.size():
				o.gorev.erase("panematikos:" + sr[i])
				if i < kb8[1]:
					o.gorev["panematikos:" + sr[i]] = 2
			o._bayrak["pn"] = 0
			if kb8[1] in [1, 4, 6]:   # sıradaki iş alınmış olsun
				o.gorev["panematikos:" + sr[kb8[1]]] = 1
			if kb8[1] >= 2:
				o._bayrak.merge({"pn_deg": 3, "panematikos:pnPusu": 1, "pn_p0": 1, "pn_p1": 1, "pn_p2": 1}, true)
			if kb8[1] >= 5:
				o._bayrak["pnNevin"] = 1
			o._bolgeye_git("panematikos", kb8[2], kb8[3], 0.0, -1.0, false))
	for kb7 in [["Fabrika: baştan", 0, 74.0, 137.0], ["Fabrika: kazan", 2, 40.4, 53.0], ["Fabrika: vinç", 3, 117.8, 78.0], ["Fabrika: fırın", 4, 73.6, 49.0], ["Fabrika: döküm", 5, 56.4, 68.0], ["Fabrika: hain", 6, 82.2, 77.6], ["Fabrika: pres", 7, 82.2, 77.6], ["Fabrika: gece", 8, 87.6, 117.0]]:
		_dugme(g, kb7[0], func() -> void:
			for kb in o._bayrak.keys():
				if str(kb).begins_with("clk"):
					o._bayrak.erase(kb)
			for i in 4:
				o.gorev.erase("fabrika:u1" + ("" if i == 0 else ".%d" % i))
			o._bayrak["clk"] = kb7[1]
			if kb7[1] >= 2:
				o.gorev["fabrika:u1"] = 2
			if kb7[1] >= 7:
				o._bayrak["clkSon"] = 1
			if kb7[1] == 8:
				o.gorev["fabrika:u1.1"] = 2
				o.aletler.append({"id": "ocakBalyoz", "dur": 180.0})
			o._bolgeye_git("fabrika", kb7[2], kb7[3], 0.0, -1.0, false))
	for yb in [["Belediye: baştan", "belediye", "bel", 0, 122.0, 79.0, {}], ["Belediye: sirenler hazır", "belediye", "bel", 2, 100.0, 116.0, {"belK": [0, 1, 2]}], ["Belediye: seçim", "belediye", "bel", 3, 124.0, 79.0, {"belK": [0, 1, 2]}],
		["Kurt Deresi: baştan", "kurt_deresi", "krd", 0, 54.0, 128.0, {}], ["Kurt Deresi: ateşler", "kurt_deresi", "krd", 1, 64.0, 126.0, {"krdA": 1}], ["Kurt Deresi: kule", "kurt_deresi", "krd", 2, 152.0, 134.0, {"krdA": 5}], ["Kurt Deresi: yayın", "kurt_deresi", "krd", 3, 155.0, 122.0, {"krdA": 5, "krdAku": 1, "krdRamo": 2}],
		["Sisli Koru: baştan", "sisli_koru", "sis", 0, 38.0, 126.0, {}], ["Sisli Koru: kayıplar", "sisli_koru", "sis", 1, 48.0, 127.0, {}], ["Sisli Koru: beşinci ses", "sisli_koru", "sis", 2, 104.0, 122.0, {"sisB": [0, 1, 2, 3]}], ["Sisli Koru: yoklama", "sisli_koru", "sis", 3, 50.0, 127.0, {"sisB": [0, 1, 2, 3]}],
		["Çamlıbel: baştan", "camlibel", "cam", 0, 80.0, 90.0, {}], ["Çamlıbel: fenerler", "camlibel", "cam", 1, 74.0, 136.0, {}], ["Çamlıbel: dürbün", "camlibel", "cam", 2, 111.0, 66.0, {}], ["Çamlıbel: karar", "camlibel", "cam", 3, 82.0, 86.0, {}],
		["Karanlık Koru: baştan", "karanlik_koru", "kko", 0, 66.0, 99.0, {"karAcik": 1}], ["Karanlık Koru: kule", "karanlik_koru", "kko", 1, 34.0, 44.0, {"karAcik": 1, "kkoK": [0, 1, 2, 3]}],
		["Yaban Tepe: baştan", "yaban_tepe", "yab", 0, 58.0, 35.0, {"yabAcik": 1}], ["Yaban Tepe: Topal", "yaban_tepe", "yab", 2, 121.0, 118.0, {"yabAcik": 1, "yabI": 5}],
		["Sarnıç: baştan", "sarnic", "srn", 0, 80.0, 92.0, {"belArsiv": 1}], ["Sarnıç: vanalar", "sarnic", "srn", 1, 80.0, 88.0, {"belArsiv": 1, "srnG": [0, 1, 2, 3]}], ["Sarnıç: su çekildi", "sarnic", "srn", 2, 80.0, 86.0, {"belArsiv": 1, "srnV": 4}],
		]:
		_dugme(g, yb[0], func() -> void:
			for kb in o._bayrak.keys():
				if str(kb).begins_with(yb[2]):
					o._bayrak.erase(kb)
			o._bayrak[yb[2]] = yb[3]
			o._bayrak.merge(yb[6], true)
			o._bolgeye_git(yb[1], yb[4], yb[5], 0.0, -1.0, false))
	for kb11 in [["Sarıkaya: baştan", 0, 42.0, 68.0, {}], ["Sarıkaya: koyunlar", 1, 40.0, 67.0, {}], ["Sarıkaya: kiler", 2, 63.0, 62.0, {"sarK": [0, 1, 2, 3, 4], "sarT": 1}], ["Sarıkaya: mektup", 3, 41.0, 67.0, {"sarK": [0, 1, 2, 3, 4], "sarT": 1}]]:
		_dugme(g, kb11[0], func() -> void:
			for kb in o._bayrak.keys():
				if str(kb).begins_with("sar"):
					o._bayrak.erase(kb)
			o._bayrak["sar"] = kb11[1]
			o._bayrak.merge(kb11[4], true)
			o._bolgeye_git("sarikaya", kb11[2], kb11[3], 0.0, -1.0, false))
	for kb10 in [["Değirmendere: baştan", 0, 66.0, 57.0, {}], ["Değirmendere: kanatlar", 2, 74.0, 60.0, {}], ["Değirmendere: öğütme", 3, 60.0, 34.0, {"degK": [0, 1, 2]}], ["Değirmendere: Halime’ye haber", 5, 60.0, 35.0, {"degK": [0, 1, 2], "degUn": 3}]]:
		_dugme(g, kb10[0], func() -> void:
			for kb in o._bayrak.keys():
				if str(kb).begins_with("deg"):
					o._bayrak.erase(kb)
			o._bayrak["rec1"] = 1
			o._bayrak["deg"] = kb10[1]
			o._bayrak.merge(kb10[4], true)
			o._bolgeye_git("degirmendere", kb10[2], kb10[3], 0.0, -1.0, false))
	_dugme(g, "Un bombası ×5, dikkat dağıtıcı ×5", func() -> void:
		o.ver("unBomba", 5)
		o.ver("sesBomba", 5))
	for kb6 in [["Korkuteli: baştan", 0, 95.5, 161.0], ["Korkuteli: cami", 3, 82.5, 100.5], ["Korkuteli: eczane", 5, 96.0, 60.0], ["Korkuteli: Hasan Usta", 8, 91.6, 30.0], ["Korkuteli: son gece", 10, 93.0, 17.5], ["Korkuteli: hal", 11, 62.0, 151.0]]:
		_dugme(g, kb6[0], func() -> void:
			o._bayrak["kas"] = kb6[1]
			o._bayrak.erase("kasSon")
			o._bayrak.erase("korkuteli:c0_temiz")
			for i in 5:
				o.gorev.erase("korkuteli:u2" + ("" if i == 0 else ".%d" % i))
				if kb6[1] >= 10 and i < 4:
					o.gorev["korkuteli:u2" + ("" if i == 0 else ".%d" % i)] = 2
			o._bolgeye_git("korkuteli", kb6[2], kb6[3], 0.0, -1.0, false))
	for kb4 in [["Ana Merkez: baştan", 0, 65.6, 142.0, ""], ["Ana Merkez: çalışanlar", 2, 80.0, 110.0, ""], ["Ana Merkez: makam", 4, 66.5, 100.0, ""], ["Ana Merkez: şalter", 6, 112.5, 78.0, "tekn"], ["Ana Merkez: kaçış", 9, 80.0, 24.0, "bul"]]:
		_dugme(g, kb4[0], func() -> void:
			for kb in o._bayrak.keys():
				if str(kb).begins_with("tes"):
					o._bayrak.erase(kb)
			o._bayrak["ada"] = 7
			o._bayrak["su_bitti"] = 1
			o._bayrak["tes"] = kb4[1]
			if kb4[4] != "":
				o._bayrak["tes_" + kb4[4]] = 1
			o._bolgeye_git("tesis", kb4[2], kb4[3], 0.0, -1.0, false))
	_dugme(g, "Tarkan’a git", func() -> void:   # hapishane bitmiş gibi
		for i in 8:
			o.gorev["hapishane:kemal" + ("" if i == 0 else ".%d" % i)] = 2
		for kb in ["kemal", "pwr", "mavi", "bossK", "dnotV", "sec"]:
			o._bayrak[kb] = 1
		o._bayrak.merge({"brn": 3, "brnAsker": 1}, true)
		for kb in ["tar", "su", "su_bitti", "tar_ada"]:
			o._bayrak.erase(kb)
		for kb in {"odun": 8, "kumas": 4, "civi": 10}:
			o.envanter[kb] = 20
		o._bolgeye_git("hapishane", 86.0, 155.0, 0.0, 1.0, false))
	for sb in [["Su altı: baştan", false], ["Su altı: kaldığı yerden", true]]:
		_dugme(g, sb[0], func() -> void:
			var du3: bool = get_tree().paused
			get_tree().paused = true
			if not await Oturum.bolge_hazirla("sualti"):
				get_tree().paused = du3
				return
			var su = load("res://kodlar/sualti.gd").new()
			su.kur(o, o._bayrak.get("su", {}) if sb[1] else {})
			await su.bitti
			su.queue_free()
			get_tree().paused = du3)
	for yb2 in load("res://kodlar/yeni_bina.gd").liste(o.bolge):
		_dugme(g, "Bina: " + str(yb2.nm), func() -> void: o.isinla(o.veri.kapi[yb2.id][2], o.veri.kapi[yb2.id][3]) if o.veri.has("kapi") else o.isinla(yb2.x, yb2.z + 1.6))
	_dugme(g, "Bölge +1", func() -> void:   # Korkuteli, Panematikos, Fabrika: sıradaki değişiklik
		for k in o.buyume_yon.yapi:
			var gk: String = o.on_ek() + str(k).rstrip("abc")
			if o.bolge != "sessiz_vadi" and int(o.gorev.get(gk, 0)) < 2:
				o.gorev[gk] = 2
				o.isinla(o.buyume_yon.yapi[k][1], o.buyume_yon.yapi[k][2] + 2.0)
				break)
	_dugme(g, "Kamp +1", func() -> void:   # Zeynep'in sıradaki işi bitmiş gibi
		o.buyume_yon.bitenler()
		for i in 6:
			if not o._bayrak.zk.any(func(q): return int(q) == i):
				o.buyume_yon.is_bitti(i)
				break
		o.isinla(60.0, 117.5))
	_dugme(g, "Nöbetçi Kampı", func() -> void: o.isinla(29.0, 120.0))
	_dugme(g, "Hurdacı Kampı", func() -> void: o.isinla(83.0, 116.0))
	_dugme(g, "Haydut Pususu", func() -> void: o.isinla(106.0, 120.0))
	_dugme(g, "Körük kasası", func() -> void: o.isinla(115.7, 115.5))
	_dugme(g, "Kasap", func() -> void: o.isinla(25.5, 7.0))
	_dugme(g, "Nuray Kampı", func() -> void: o.isinla(102.0, 128.0))
	_dugme(g, "Tabanca+mermi", func() -> void:
		o.aletler.append({"id": "tabanca", "dur": 0.0})
		o.ver("sarjor", 2)
		o.ver("mermi", 30))
	_dugme(g, "İnşa malzemesi", func() -> void:
		o.lvl = maxi(o.lvl, 6)
		for k in ["odun", "tas", "demir", "dal", "kalas", "civi", "kumas", "bosKonserve", "tohum", "su"]:
			o.ver(k, 10))
	_dugme(g, "Mahalle silahları", func() -> void:
		for t in ["alevAtar", "civiAtar", "zipkinAtici", "arbalet2", "arbalet3", "sapan", "ag", "corap", "topuz", "kiymik", "tirpan", "kalkan", "satir"]:
			o.aletler.append({"id": t, "dur": float(o.ALETLER[t].max)})
		o.ver("tas", 10)
		o.ver("zipkin", 10)
		o.ver("civi", 20)
		o.ver("odun", 5))
	_dugme(g, "Haydutları sil", func() -> void:
		for q in o.zombi_yon.liste.duplicate():
			if q.has("insan"):
				o.zombi_yon._oldur(q))
	_dugme(g, "Görevi bitir", func() -> void:
		for n in o.npc_yon.liste:
			var gq = o.npc_yon._gecerli(n)
			if gq != null and o.npc_yon._durum(n) == 1:
				o.npc_yon._tamamla(n, gq))
	_dugme(g, "Görev eşyaları", func() -> void:
		for k in {"pil": 3, "konserve": 4, "demir": 8, "telefon": 2, "kumas": 8}.keys():
			o.ver(k, {"pil": 3, "konserve": 4, "demir": 8, "telefon": 2, "kumas": 8}[k]))


func _harita_ciz() -> void:
	var o := oyun
	if test_durum.is_empty():
		_test_yukle()
	_topla = []
	_hizli(null)
	var dug: Array = _topla
	_topla = null
	var tam := HARITALAR.filter(func(h): return int(test_durum.get("hd_" + h[0], 0)) == 2).size()
	icerik.add_child(UI.etiket("%d / %d harita tamam. Haritaya dokun: açılır." % [tam, HARITALAR.size()], 13, Color("#f0b04a"), 800))
	for h in HARITALAR:
		var id: String = h[0]
		var dr := int(test_durum.get("hd_" + id, 0))
		var km := int(test_durum.get("hk_" + id, 0))
		_bolum("%s%s%s" % [h[1], "  · buradasın" if o.bolge == id else "", ("  · %s" % DURUM[dr] if dr > 0 else "") + ("  · %s" % KIM[km] if km > 0 else "")], "h_" + id, func(g: Control) -> void:
			if not id in ["sualti", "final", "motor", "sal"]:
				_dugme(g, "HARİTAYA GİT", func() -> void: _haritaya(id))
			for d in dug:
				for on in str(h[2]).split("|", false):
					if str(d[0]).begins_with(on) and not (on == "Vadi: " and o.bolge != "sessiz_vadi") and not (on == "Şehir: " and o.bolge != "sessiz_vadi"):
						_dugme(g, str(d[0]).get_slice(": ", 1).capitalize() if on.ends_with(": ") else "Yolculuk sahnesi", d[1])
			_dugme(g, "Kim: " + KIM[km], func() -> void:
				test_durum["hk_" + id] = (km + 1) % KIM.size()
				_test_kaydet()
				_ciz())
			_dugme(g, DURUM[dr], func() -> void:
				test_durum["hd_" + id] = (dr + 1) % DURUM.size()
				_test_kaydet()
				_ciz()))
		if _hepsi or acik_bolum.get("h_" + id, false):
			var n := UI.etiket("Bak: " + str(h[3]), 12, Color("#c9bfa6"), 700)
			n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			icerik.add_child(n)


func _haritaya(id: String) -> void:
	var o := oyun
	for k in {"inisBit": 1, "murF": 1, "rec1": 1, "belArsiv": 1, "yabAcik": 1, "karAcik": 1}:
		if id != "inis" and not o._bayrak.has(k):
			o._bayrak[k] = 1
	o.get_tree().paused = false
	o._bolgeye_git(id, 0.0, 0.0, 0.0, -1.0, true)


func _ciz() -> void:
	for i in sekme_dugme.size():
		UI.stil(sekme_dugme[i], UI.TURUNCU if i == sekme else UI.KAHVE, Color("#2a1a08") if i == sekme else UI.KREM)
	for c in icerik.get_children():
		icerik.remove_child(c)
		c.queue_free()
	var q := _sade(ara_e.text.strip_edges()).split(" ", false)
	if not q.is_empty():
		_ara_ciz(q)
	elif sekme == S_TEST:
		_test_ciz()
	else:
		_sekme_ciz()


func _sekme_ciz() -> void:
	var o := oyun
	if sekme == 0:
		_harita_ciz()
	elif sekme == 1:
		_anahtar("Ölümsüzlük", "god")
		_anahtar("Sınırsız stamina", "sinirsiz_enerji")
		_anahtar("Görünmezlik (zombi, haydut)", "gorunmez")
		_anahtar("Hızlı koşu (x2)", "hizli")
		icerik.add_child(UI.etiket("ANINDA", 12, Color("#c9bfa6"), 800))
		_bolum("Hızlı işlemler", "an", func(g: Control) -> void:
			_dugme(g, "Canı doldur", func() -> void: o.can = o.can_max())
			_dugme(g, "Açlık/Susuzluk doldur", func() -> void:
				o.aclik = 100.0
				o.su = 100.0)
			_dugme(g, "Stamina doldur", func() -> void:
				o.enerji = 100.0
				o.yorgun = false)
			_dugme(g, "Zombi çağır (5)", func() -> void:
				for i in 5:
					o.zombi_yon.dogur(true))
			_dugme(g, "Zombileri sil", func() -> void:
				for q in o.zombi_yon.liste:
					q.node.queue_free()
					q.golge.queue_free()
				o.zombi_yon.liste.clear())
			_dugme(g, "+100 XP", func() -> void: o.xp_ekle(100))
			_dugme(g, "Seviye +1", func() -> void: o.xp_ekle(o.gereken_xp(o.lvl) - o.xp)))
	elif sekme == 2:
		var grup := {"Balta, kazma, çekiç": ["tasBalta", "demirBalta", "tasKazma", "demirKazma", "cekic", "yanginBalta"], "Ateşli ve uzak": [], "Olta": [], "Yakın dövüş": []}
		for k in o.ALETLER:
			if k == "el" or grup["Balta, kazma, çekiç"].has(k):
				continue
			var t: Dictionary = o.ALETLER[k]
			grup["Olta" if int(t.get("rod", 0)) > 0 else ("Ateşli ve uzak" if t.has("gun") or t.has("bow") or t.has("flame") or k in ["sapan", "zipkinAtici", "civiAtar", "arbalet2", "arbalet3"] else "Yakın dövüş")].append(k)
		for ad in ["Yakın dövüş", "Ateşli ve uzak", "Balta, kazma, çekiç", "Olta"]:
			_bolum(ad, "s_" + ad, func(g: Control) -> void:
				for k in grup[ad]:
					if o.ALETLER.has(k):
						_dugme(g, o.ALETLER[k].n, func() -> void:
							o.aletler.append({"id": k, "dur": o.ALETLER[k].max})
							o.ipucu(o.ALETLER[k].n + " eklendi")))
		_bolum("Mermi ve ok", "mermi", func(g: Control) -> void:
			for k in ["mermi", "sarjor", "zipkin", "civi", "tas", "susturucu"]:
				_dugme(g, o.ESYALAR[k][0] + " +10", func() -> void: o.ver(k, 10)))
		_bolum("Silahları temizle", "sil", func(g: Control) -> void:
			_dugme(g, "Yalnız yumruk kalsın", func() -> void:
				o.aletler = o.aletler.filter(func(a): return a.id == "el")
				o.alet_i = 0))
	elif sekme == 3:
		var ayr := {"Yiyecek ve içecek": [], "Sağlık": ["bandaj", "ilkYardim", "ihlamur"], "Malzeme": [], "Görev eşyası": []}
		for k in o.ESYALAR:
			if ayr["Sağlık"].has(k):
				continue
			var ye: bool = o.ESYAVERI.BESIN.has(k) or k in ["konserve", "su", "kirliSu", "cay", "termos", "sebze", "mantar", "zmantar", "curuk", "curukBalik", "etCig", "pirinc", "makarna", "yumurta"]
			ayr["Yiyecek ve içecek" if ye else ("Görev eşyası" if k in o.ESYAVERI.GOREV_ESYA or str(k).begins_with("not") or k in ["dnot", "mektup", "saat", "radyo"] else "Malzeme")].append(k)
		_bolum("Hızlı paket", "paket", func(g: Control) -> void:
			for m in [10, 50]:
				_dugme(g, "Malzeme +%d" % m, func() -> void:
					for k in ["dal", "tas", "odun", "demir", "civi", "kumas"]:
						o.ver(k, m)))
		for ad in ayr:
			_bolum(ad, "e_" + ad, func(g: Control) -> void:
				for k in ayr[ad]:
					_dugme(g, o.ESYALAR[k][0], func() -> void: o.ver(k, 1 if ad == "Görev eşyası" else 10)))
		_bolum("Giyim ve çanta", "giy", func(g: Control) -> void:
			for sl in o.ESYAVERI.GEARN:
				for lv in o.ESYAVERI.GEARN[sl].size():
					_dugme(g, str(o.ESYAVERI.GEARN[sl][lv]), func() -> void:
						o.hava_yon.gear()[sl] = {"l": lv + 1, "d": 60.0}
						o.ipucu("Giyildi")))
	else:
		_bolum("Olay çağır", "olay", func(g: Control) -> void:
			_dugme(g, "Sandık at", func() -> void:
				o.get_tree().paused = false
				o._bayrak.erase("hvS")
				if not o.kis_yon.sandik_cagir():
					o.ipucu("Şu an olmadı: zaten bir sandık var ya da yer yok."))
			_dugme(g, "Eskici gelsin", func() -> void:
				if not o.kis_yon.eskici_cagir():
					o.ipucu("Eskici zaten burada."))
			for oy in [["Yardım isteyen", "yardim"], ["Yanan kulübe", "yangin"], ["Yaralı adam (tuzak)", "tuzak"], ["Terk edilmiş kervan", "kervan"]]:
				_dugme(g, oy[0], func() -> void:
					o.olay_yon._bitir()
					if not o.olay_yon.cagir(oy[1]):
						o.ipucu("Yakında uygun yer yok, biraz yürü."))
			_dugme(g, "İkinci turu aç (menü > Yeni oyun)", func() -> void:
				Oturum.ayar["bittiN"] = maxi(1, int(Oturum.ayar.get("bittiN", 0)))
				Oturum.kaydet()
				o.ipucu("Açıldı. Ana menüde Yeni oyun’a bas."))
			_dugme(g, "Fırtına", func() -> void:
				if not o.hava_yon.olay_baslat("firtina"):
					o.ipucu("Bu haritanın kendi havası var."))
			_dugme(g, "Sis", func() -> void:
				if not o.hava_yon.olay_baslat("sis"):
					o.ipucu("Bu haritanın kendi havası var."))
			_dugme(g, "Yıldırım", func() -> void:
				o.get_tree().paused = false
				o.hava_yon.yildirim())
			_dugme(g, "Define haritası ver", func() -> void: o.ver("defineHaritasi", 1)))
		_bolum("Üs", "us", func(g: Control) -> void:
			_dugme(g, "Hazır üs kur", func() -> void:
				o.get_tree().paused = false
				o.ipucu(o.us_yon.hazir_kur()))
			for kg in o.ug_yon.KIM:
				_dugme(g, "Görev: %s" % o.ug_yon.G[kg][0], func() -> void:
					o.get_tree().paused = false
					o.us_yon.hazir_kur()
					if not o.us_yon.burada():
						o.ipucu("Önce üs kurulacak açık bir yere git.")
						return
					var ud: Dictionary = o.us_yon.d()
					if not ud.k.has(kg):
						ud["sv"] = maxi(int(ud.sv), 4)
						o.us_yon.kabul(kg)
					if str(ud.get("gvA", "")) != "":
						ud.gv.erase(ud.gvA)
						ud["gvA"] = ""
					o.ug_yon._temizle()
					o.ug_yon._basla(kg))
			_dugme(g, "Üssü büyüt", func() -> void:
				if o.us_yon.burada():
					o.us_yon.buyut(true))
			_dugme(g, "Biri gelsin", func() -> void:
				if o.us_yon.var_mi():
					o.us_yon.d().g0 = -99
					o.us_yon.d().gs = -99
					o.us_yon._gelen_bak())
			_dugme(g, "Üs baskını", func() -> void:
				o.get_tree().paused = false
				if not o.us_yon.baskin(true):
					o.ipucu("Önce hazır üs kur ve orada dur."))
			_dugme(g, "Ertesi gün", func() -> void: o._yeni_gun()))
		_bolum("Boss çağır", "boss", func(g: Control) -> void:
			for b in o.boss_yon.LISTE:
				var bb: String = b
				_dugme(g, UI.ad_duz(str(o.boss_yon.LISTE[b][1])), func() -> void:
					o.get_tree().paused = false
					if not o.boss_yon.baslat(bb):
						o.ipucu("Şu an olmadı: açık bir alana git."))
			_dugme(g, "Boss’u yarala", func() -> void:
				if o.boss_yon.q != null:
					o.boss_yon.q.hp = 1.0))
		_bolum("Kamera ve saat", "dunya", func(_g: Control) -> void: pass)
		icerik.add_child(UI.satir("Saat", UI.kaydirici(o.tod, func(v: float) -> void: o.tod = clampf(v, 0.0, 0.99))))
		icerik.add_child(UI.satir("Kamera yüksekliği", UI.kaydirici((o.kamera_carpan - 1.0) / 2.0, func(v: float) -> void: o.kamera_carpan = 1.0 + v * 2.0)))
		var sabah := UI.dugme("Sabaha atla", false, 34, 12)
		sabah.pressed.connect(func() -> void:
			o.tod = 0.02
			o._yeni_gun())
		icerik.add_child(sabah)
