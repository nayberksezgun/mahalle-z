extends CanvasLayer
## Geliştirici paneli (web: initAdmin). Ana menüde logoya 5 kez basınca açılır; oyunda sol üstte ⚙ düğmesi çıkar.
## Şimdilik oyunda olan şeylere bağlı: karakter, eşya/alet, dünya (saat, kamera).

const UI := preload("res://kodlar/ui.gd")
const SEKMELER := ["Karakter", "Eşya", "Dünya", "Test"]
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
		["g4", "Zemin toprak/çim tonunda, kamp (62,103) görünümü: Cemal Amca, Ali, ateş, tabela"],
		["g5", "Köprüde yürürken oyuncu tahtaya gömülmüyor"],
		["g6", "Haritada oyuncu işareti: ceket/ten/saç rengi karaktere uyuyor, yön oku dönüyor"],
		["g7", "Tavuk yeni voxel modeli, kümes yeni model"],
		["g8", "Sandık ve Geliştirilmiş Sandık yeni voxel modelle kuruluyor (evin içi), boyut uygun"],
		["g9", "İnşa süresi: Kur'a basınca çekiçle 'İnşa ediliyor %' çıkıyor, uzaklaşınca duruyor"],
		["g10", "Murat konuşması bitince karakter kendi kendine yürümüyor"],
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
		["g29", "Konuşmadan sonra Murat önden kampa götürüyor, geride kalınca bekliyor, kaybolmuyor"],
		["g30", "Hatice’yle konuşunca Murat Elif izine götürüyor, yolda gece olup yaralanıyor"],
		["g31", "Baraka kurunca Murat yanında yatıyor, sabah oluyor"],
		["g32", "Baraka kurmadan Elif bulunamıyor; sonrasında enkazda bulunuyor"],
		["g33", "Ad yazmadan Yeni Oyun başlamıyor, ad soruyor"],
		["g34", "Alttaki 1-2-3 kutuları üst üste binmiyor"],
		["g35", "Üretim listesinde kıyafet ve çantaların kendi ikonu var (el yok)"],
		["g36", "Elde balta ile yürürken sallanmıyor (eğilince de)"],
		["g37", "Baraka kurarken süre çubuğu ve ne yapacağın yazıyor"],
		["g38", "Kamplar çitli: kapıdan giriliyor, zombi giremiyor, nöbetçi vuruyor"],
		["g39", "Murat yolun ileri kısmında yaralanıyor (kamptan çıkar çıkmaz değil), kapıdan geçiyor"],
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
		["g52", "Yeni oyun küçük iniş alanında başlıyor: dalga, Murat, Taş Balta, kuzey patikasından vadiye (dönüş ve dünya haritası yok)"],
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
		["g64", "Görev sırası doğru: Cemal Amca’dan sonra önce Usta Remzi ve köprü, köprü bitince radyo, sonra telsiz odası"],
	["g65", "Haritada ana görevin yeri sarı halkayla görünüyor, açıklamada “Görev” yazıyor"],
	["g66", "Köprü onarılmadan ölünce şehir yakasında doğmuyorsun; doğduğun yer kapalı değil"],
	["g67", "Duyuru çıkınca görev kutusu kayboluyor, üst üste binmiyor; konuşma ve ölüm ekranı ahşap/kâğıt görünüyor"],
	["g68", "Diğer 15 haritada da çalılar küp yapraklı; hiçbir haritada kayanın, ağacın ya da çalının içinde başlamıyorsun"],
	["g69", "Şehrin güney yolunda mavi bozuk kamyonet var; akü, lastik ve benzin yerleri haritada sarı işaretli, toplanınca tamir oluyor"],
	["g70", "Kamyonete binince yol haritası açılıyor; Korkuteli’ye gidiliyor, kamyonet orada da yanında, vadiye dönüş benzinsiz"],
	["g71", "Düğme yazısı doğru: bina GİR, kasa ARA, kamyonet BİN, hurda SÖK"],
	["g72", "Baraka kurulunca oyuncu duvarın içinde kalmıyor; durduğun yerin üstüne kurulamıyor"],
	["g73", "Usta Remzi, Nuray, Salih ve Gülay duvarın içinde değil, yanlarına gidip konuşuluyor"],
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
	["g87", "Konuşmalar düzeltildi: radyo yayını, Hatice, Cemal, Elif, Hasan Usta, Dr. Nevin, Deniz, Bora"],
	["g88", "Köprü malzemesi azaldı: bölüm başına 20 kalas, 12 kontrplak, 10 çivi, 20 taş, 4 çelik"],
	["g89", "Köprü bitene kadar nehrin güneyindeki kasalar sabahları yeniden doluyor; Ali 4 oduna 2 kumaş veriyor"],
	["g90", "Murat arbaletle birlikte 15 ok veriyor"],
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
		["g153", "Üç arbalet: Dal (Sv.2, masasız) → Makaslı (Sv.4) → Dişli (Sv.6); hasar ve hız artıyor. Murat Dal Arbalet veriyor"],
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
		["g169", "Kamp dersi: Cemal Amca’dan sonra Ali sapan yaptırıyor, 3 teneke vuruluyor (kampın güneyi)"],
		["g170", "Kamp dersi devamı: Murat ağ ve kapak veriyor, güney kapısı önünde ikisi de denenince bitiyor"],
		["g171", "Ali’ye “Şimdi olmaz” deyince ana görev beklemeden köprüye geçiyor, Ali’yle takas hâlâ yapılıyor"],
		["g172", "Yeni hikâye: Ramo telsizde araç vermiyor; helikopterde pilot Rasim ile konuşma var, GEÇ düğmesi çalışıyor"],
		["g173", "İniş alanı: Rasim gidince, dalga bitince, ayak izlerine ve patikaya gelince kısa yazılar çıkıyor"],
		["g174", "Murat’la ilk konuşma yeni; ayak izini gördüysen “Senin miydi?” diye soruyorsun"],
		["g175", "Elif kampa dönünce uçak enkazından köprüye giden eski, iri ayak izleri var; yanına gelince yazı çıkıyor"],
		["g176", "Oyun dosyası küçüldü (29 → 22 MB): menü, giriş ekranı ve karakterler eksiksiz görünüyor"],
		["g177", "Sessiz Vadi köprüsü yeniden çizildi: eski uçlar yosunlu, onarılan orta taze tahta; 5 bölümde de doğru görünüyor"],
		["g178", "Köprünün iki ucundaki fener gece yanıyor"],
		["g179", "El düğmesinin resmi yazıya göre değişiyor: bak=göz, iç=su, doldur=şişe, ara=büyüteç, konuş=balon, gir/çık=kapı, bin=direksiyon, söküp takma=anahtar, pişir=ateş, okşa=kalp"],
		["g207", "Elif’i getirince Hatice Hanım’ın yanında duruyor; Cemal Amca’nın yanında KONUŞ onu seçiyor"],
		["g208", "İniş alanında dal/taş başka şeye harcanınca eksik kalan yerde yeniden çıkıyor; uyarı kaç dal, kaç taş kaldığını yazıyor"],
		["g209", "Arka arkaya herkesle konuş: KONUŞ düğmesi her seferinde ilk basışta açılıyor (Hatice, Cemal, Ali, Zeynep, Murat)"],
		["g210", "İlk harita: dalga sırasında Murat kuzeyden yetişiyor, tanışıyor, “bi balta yap, lazım olur” diyor (ilk görev); balta olunca mızrak verip vadiye götürüyor"],
		["g211", "Yeni oyunda vadiye geçince Hatice Hanım Elif görevini veriyor (atlanmıyor); eski kayıtta atlandıysa geri geliyor"],
		["g212", "Sayfayı yenileyince Elif kampta/yanında duruyor, Ali’nin tenekeleri yerinde"],
		["g214", "Yenileyince yerdeki mızrak (dayanıklılığıyla), bıraktığın kıyafet, zombiden düşen eşya, zehir, kanama ve fener pili duruyor"],
		["g215", "Yere bırakıp geri aldığın eşya ertesi gün yerde yeniden çıkmıyor"],
		["g216", "Joystick basılıyken çanta/harita/menü açıp parmağını çek, kapat: karakter kendi kendine yürümüyor"],
		["g217", "Ölüp çantanı geri alınca aletler kaldığı dayanıklılıkta, tabanca kaldığı mermide geliyor (bedava tamir yok)"],
		["g218", "Duvar ya da çit dibinde bir şey kurunca karakter uzaklara yürümüyor, iş yarım kalmadan bitiyor"],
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
		["g199", "Murat yaralandığı gece barakanın yanında nöbet sahnesi, sonra sabah"],
		["g200", "Yeni binalar: Korkuteli’de karakol ve eczane, Panematikos’ta ilkokul, Fabrika’da benzinlik (Test > Hızlı geçiş, o bölgedeyken Bina düğmesi)"],
		["g201", "Karakolda silah dolabı ve nezarethane, okulda okul çantası çıkabilen dolaplar, benzinlikte aranabilen iki pompa"],
		["g202", "Başarımlar: kazanınca üstten rozetli levha iniyor; Duraklat > Başarımlar listesinde 22 rozet, ilerleme çubukları"],
		["g203", "Kamp büyüyor: Zeynep’in her işi bitince yeni yapı (revir çadırı, balık askısı, kapı siperi, bostan, nöbet kulesi, kundura tezgâhı) (Test > Kamp +1)"],
		["g204", "Elif dönünce salıncak, altı iş bitince ateşin üstünde ışık dizisi"],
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
	var s := HBoxContainer.new()
	s.add_theme_constant_override("separation", 6)
	for i in SEKMELER.size():
		var b := UI.dugme(SEKMELER[i], false, 34, 13)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			sekme = i
			_ciz())
		s.add_child(b)
		sekme_dugme.append(b)
	v.add_child(s)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	icerik = VBoxContainer.new()
	icerik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	icerik.add_theme_constant_override("separation", 4)
	sc.add_child(icerik)


func _bolum(ad: String, id: String, govde: Callable) -> void:
	var b := UI.dugme("%s  %s" % [ad, "▾" if acik_bolum.get(id, false) else "▸"], false, 36, 13)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(func() -> void:
		acik_bolum[id] = not acik_bolum.get(id, false)
		_ciz())
	icerik.add_child(b)
	if acik_bolum.get(id, false):
		var g := GridContainer.new()
		g.columns = 3
		g.add_theme_constant_override("h_separation", 4)
		g.add_theme_constant_override("v_separation", 4)
		g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		icerik.add_child(g)
		govde.call(g)


func _dugme(kap: Control, yazi: String, f: Callable) -> void:
	var b := UI.dugme(yazi, false, 34, 11)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
	_bolum("Hızlı geçiş ve eşya", "tgit", func(g: Control) -> void:
		_dugme(g, "Başlangıç", func() -> void: o.isinla(o.veri.start.x, o.veri.start.z))
		_dugme(g, "Uçak enkazı", func() -> void: o.isinla(46.0, 113.0))
		_dugme(g, "Kamyonet", func() -> void: o.isinla(37.0, 33.2))
		_dugme(g, "Kamyonet hazır", func() -> void:
			for k in ["rec1", "arcG", "arcA", "arcL", "arcB", "arcT", "arc"]:
				o._bayrak[k] = 1
			o._bayrak["arcY"] = 5
			o.arac_yon._gorunum()
			o.isinla(37.0, 33.2))
		for yb in [["korkuteli", "Yol: Korkuteli"], ["panematikos", "Yol: Panematikos"], ["fabrika", "Yol: Fabrika"], ["hapishane", "Yol: Hapishane"]]:   # sahneyi yolculuk etmeden izle
			_dugme(g, yb[1], func() -> void:
				var du: bool = get_tree().paused
				get_tree().paused = true
				var y = load("res://kodlar/yol.gd").new()
				y.kur(o, yb[0])
				y.hazir = true
				await y.bitti
				y.queue_free()
				get_tree().paused = du)
		for yb2 in load("res://kodlar/yeni_bina.gd").liste(o.bolge):
			_dugme(g, "Bina: " + str(yb2.nm), func() -> void: o.isinla(yb2.x, yb2.z + 1.6))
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
				o.ver(k, {"pil": 3, "konserve": 4, "demir": 8, "telefon": 2, "kumas": 8}[k])))
	for g in TESTLER:
		icerik.add_child(UI.etiket(String(g[0]).to_upper(), 12, Color("#c9bfa6"), 800))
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


func _ciz() -> void:
	for i in sekme_dugme.size():
		UI.stil(sekme_dugme[i], UI.TURUNCU if i == sekme else UI.KAHVE, Color("#2a1a08") if i == sekme else UI.KREM)
	for c in icerik.get_children():
		c.queue_free()
	var o := oyun
	if sekme == 3:
		_test_ciz()
		return
	if sekme == 0:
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
	elif sekme == 1:
		_bolum("Aletler", "alet", func(g: Control) -> void:
			for k in o.ALETLER:
				if k == "el":
					continue
				_dugme(g, o.ALETLER[k].n, func() -> void:
					o.aletler.append({"id": k, "dur": o.ALETLER[k].max})
					o.ipucu(o.ALETLER[k].n + " eklendi"))
			_dugme(g, "Tüm aletler", func() -> void:
				for k in o.ALETLER:
					if k != "el":
						o.aletler.append({"id": k, "dur": o.ALETLER[k].max})))
		_bolum("Eşyalar · +10", "esya", func(g: Control) -> void:
			for k in o.ESYALAR:
				_dugme(g, o.ESYALAR[k][0], func() -> void: o.ver(k, 10)))
		_bolum("Hızlı paket", "paket", func(g: Control) -> void:
			_dugme(g, "Malzeme +10", func() -> void:
				for k in ["dal", "tas", "odun", "demir", "civi"]:
					o.ver(k, 10))
			_dugme(g, "Malzeme +50", func() -> void:
				for k in ["dal", "tas", "odun", "demir", "civi"]:
					o.ver(k, 50)))
	else:
		_bolum("Kamera ve saat", "dunya", func(_g: Control) -> void: pass)
		icerik.add_child(UI.satir("Saat", UI.kaydirici(o.tod, func(v: float) -> void: o.tod = clampf(v, 0.0, 0.99))))
		icerik.add_child(UI.satir("Kamera yüksekliği", UI.kaydirici((o.kamera_carpan - 1.0) / 2.0, func(v: float) -> void: o.kamera_carpan = 1.0 + v * 2.0)))
		var sabah := UI.dugme("Sabaha atla", false, 34, 12)
		sabah.pressed.connect(func() -> void:
			o.tod = 0.02
			o._yeni_gun())
		icerik.add_child(sabah)
