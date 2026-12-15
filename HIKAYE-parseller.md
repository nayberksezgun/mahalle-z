Taslak. Onaylanmadan oyuna işlenmedi.

# Mahalle Z — 10 parselin hikâye iskeleti

Kaynak: `HIKAYE-kararlar.md` (onaylı). Bu dosya onunla çelişirse kararlar geçerlidir.
Sıra: Sessiz Vadi → Korkuteli → Panematikos → Fabrika → Kurt Deresi → Sisli Koru → Karanlık Koru → Çamlıbel → Hapishane → Burgaz.
İlgili dosyalar: hatıralar `HIKAYE-hatiralar.md`; yeni NPC kartları `NPC-parseller.md` (8 NPC); ana karakterler `NPC-ana-karakterler.md`.

---

## Üretim planı

Oyun dört fazda yayınlanır. Her faz kendi içinde kapanan bir hikâye parçasıdır: oyuncu bir fazın sonunda bıraksa bile son sahne bir soruyu kapatır, bir sonrakini yalnızca işaret eder. Hikâye dışındaki altı bölge (Yeşilköy, Sarnıç, Belediye, Yaban Tepe, Değirmendere, Sarıkaya) hiçbir fazda yoktur, kapalı kalır.

| Faz | Parseller | Kapattığı soru | İşaret ettiği soru | Kayıtlar |
|---|---|---|---|---|
| 1 | Sessiz Vadi, Korkuteli | Kardeşim yaşıyor mu? (Evet, adaya gidiyor.) | Denizdeki sönmeyen ışık ne? | 2/9 |
| 2 | Panematikos, Fabrika | Ana Merkez ne, kim arıyor? (Burgaz; Kara Bayrak da peşinde.) | Atlas neden "geri dön" diyor? | 4/9 |
| 3 | Kurt Deresi, Sisli Koru, Karanlık Koru | Hermes neyi saklıyor? (Bombalama.) Dal seçimi. | Herkes yetişecek mi? | 7/9 |
| 4 | Çamlıbel, Hapishane, Burgaz | Hepsi: son ve epilog. | — | 9/9 |

### Faz sınırı kuralları (her faz için)
- Fazın son parseli bitince sonraki parsel haritada görünür ama kilitlidir ("Yakında").
- Kapanış sahnesi bir kez oynar, ardından kısa bir kapanış kartı gelir. Sonra oyuncu serbest dolaşımda kalır (yan görev, toplama, inşa).
- Faz 3 bittiğinde geri sayım başlamış olur. **Faz sınırında sayaç donar:** Faz 4 açılana kadar uyku dahil hiçbir şey sayacı ilerletmez. Kapanış kartı bunu açıkça söyler.
- Kayıt paneli hep "x/9" gösterir; henüz gelmeyen kayıtlar gri durur.

### Faz 1 — Sessiz Vadi + Korkuteli (ilk yayın)
**Kapanış sahnesi: "Denizdeki ışık."** Trafo çalışır, Atlas'ın 2. kaydı çalar. Hasan Usta oyuncuyu trafonun çatısına çıkarır, kasaba bir dakikalığına aydınlanır. Hasan hattı korumak için şalteri indirir: "Yeter. Kablo yorulur." Her yer kararır; çok uzakta, denizin üstünde tek bir ışık sönmeden yanmaya devam eder. Kamp telsizinden Elif: "Biz de gördük. Kardeşin orada mı?" Oyuncu: "Orada. Gidiyorum."
Kart: "Atlas'ın kayıtları 2/9. Kardeşin yaşıyor ve bir adaya gidiyor. Yol Panematikos'tan geçiyor. (Yakında)"

**Faz 1 için kodda gereken her şey**
1. Personel dosyası: oyuncu adı girişi; kod adı ORION ve HR-4719 sabit (mevcut girişte yoksa eklenir).
2. Ana görev paneli 10 parsel sırasıyla; Faz 1'de yalnızca 1–2 açık, diğerleri "Yakında".
3. "Atlas'ın kayıtları: x/9" paneli ve kayıt çalma ekranı (yalnız ses kutusu, `cdSeq` benzeri). Kayıt 1: Sessiz Vadi şehri, belediye telsiz odası. Kayıt 2: Korkuteli trafo odası.
4. Hatıra ekranı: Hatıra 1 ve 2 (`HIKAYE-hatiralar.md`), kayıttan hemen sonra açılır. Kayıtlar ekranında "Hatıralar x/10" sekmesi.
5. Sessiz Vadi görev zinciri 1–15 (mevcut zincire ek: Enkazı ara, şehir, telsiz odası, kamp telsizi). Cemal'in replikleri yeni ipucuyla (Liman/Tarkan geçmez).
6. Tekne ara dönem çözümü (bkz. "Kod yapılacakları: tekne ara dönemi").
7. Hapishane ve Burgaz bölgeleri Faz 4'e kadar kapalı. Mevcut hapishane içeriği (Kemal, gri kart, Atlas'ın notu) silinmez, Faz 4'te yeni zincire bağlanır.
8. Kamp telsizi eşyası (Murat verir, kanal 3) ve akşam telsiz anları: Faz 1'de 2 an (bkz. "Murat, Elif, Hatice" tablosu).
9. Korkuteli bölgesi: harita (yokuş ve barikat, eczane, alt mahalle, terk edilmiş karakol, direk hattı, trafo), NPC'ler Hasan Usta ve Gülay, 12 görev, kara bayrak duvar işaretleri, trafo savunması (dalga).
10. Ödül eşyaları: el feneri, bakır tel, ilk yardım çantası, kablo haritası (Faz 2'de Panematikos'u açar).
11. Unutulmaz sahneler 1 ve 2; Faz 1 kapanış sahnesi ve "Yakında" kartı.
12. Kayıt dosyası uyumu: eski kayıtlarda tekne/Tarkan ilerlemesi (`tutS.boat`, `BOATFIX`) varsa bozulmadan saklanır, Faz 4'te kullanılır.
13. Admin Test sekmesine her yeni madde.

### Faz 2 — Panematikos + Fabrika
**Kapanış sahnesi: "Bacadaki yayın"** (Fabrika'nın unutulmaz sahnesi; Faz 2 bunun üstüne kapanır). Sahne bittikten sonra Deniz: "Son yayın Kurt Deresi'nden geldi. Yenisi gelince seni ilk ben çağırırım." Oyuncu bacanın dibinde, Atlas'ın "geri dön" cümlesine kendi kendine cevap verir: "Dönmüyorum."
Kart: "Atlas'ın kayıtları 4/9. Ana Merkez Burgaz'da. Kara Bayrak da yolda. Kardeşin seni neden geri çeviriyor? (Yakında: Kurt Deresi)"
**Kod:** Panematikos (köy, sanatoryum iç mekânı, bodrum, arşiv), Fabrika (gözcü kuleleri, depo, çatı telsiz odası); NPC'ler Dr. Nevin, Yusuf, Reis Bora, Deniz; Fabrika kilidi (Panematikos'taki Kara Bayrak haritası açar); Bora ilişki değeri (esir kaçırma düşürür); el telsizi (Deniz); hatıra 3–4; unutulmaz sahneler 3–4; telsiz anları.

### Faz 3 — Kurt Deresi + Sisli Koru + Karanlık Koru
**Kapanış sahnesi: "Yayladaki fenerler."** Oyuncu Karanlık Koru'dan şafakta çıkar. Sırtın altında, Çamlıbel yaylasının eteğinde çamların arasında onlarca fener yanıyor: kafile gelmiş. Kamp telsizi, Murat: "Buradayız. Herkes, Cemal'in ayağı bile." / "Yaylanın üstü dolu, çıkamıyoruz. Seni bekliyoruz." Dal A'da ardından Ramo: "Raporun gecikti, evlat." Dal B'de Kurt-1: "Hâlâ buradayım." Sayaç donar.
Kart: "Atlas'ın kayıtları 7/9. Kafile yaylanın eteğinde. Geri sayım: X gün (Çamlıbel açılınca devam eder)."
**Kod:** dal bayrağı; Ramo'yla telsiz sahnesi (seçim); geri sayım sayacı ve kuralları (bkz. "Geri sayım ve gün bütçesi"); Kurt-1 özel frekans; kafile durumu (panelde "Kafile: yer · kişi sayısı"); Kafile Yolu telsiz olayları (KY-1, KY-2); Hermes noktası (Dal A ikmal sandığı, Dal B dron ve ikinci ekip düşman tipi); Karanlık Koru erişim kilidi; sis ve karanlık/fener mekaniği; mayın; NPC'ler Ayşe Nine ve Muhtar Fikret; tahliye listesi ilk kez (Sisli Koru'da sayım çizelgesi); hatıra 5–7; unutulmaz sahneler 5–7.

### Faz 4 — Çamlıbel + Hapishane + Burgaz
**Kapanış:** oyunun sonu (Son 1 ya da Son 2) ve epilog kartları.
**Kod:** tahliye paneli (sefer listesi, kişileri seferler arasında taşıma); Tarkan'ın hapishane iskelesine taşınması; tekne seferleri ve "Kurtarılan / Sefer" göstergesi; iskele sığınağı; Kafile Yolu eskortları (KY-3, KY-4, KY-5); Burgaz ada görevleri; Aya Yani çan ipi, vaftiz kurnası, sarnıç kapısı (4719); yer altı haritası (Ana Merkez); iki son ekranı; epilog kartları; hatıra 8–10; unutulmaz sahneler 8–10.

---

## Genel kurallar (tüm parseller)
- **Atlas'ın kayıtları:** Parsel 1–9'da birer kayıt, toplam 9. Panelde "Atlas'ın kayıtları: 3/9". Burgaz'da kayıt yok, orada Atlas'ın kendisi var. Her kayıttan sonra bir hatıra açılır (`HIKAYE-hatiralar.md`).
- **İpucu zinciri:** Kayıtlar adadaki gizli girişi adım adım daraltır: ada → hep ışığı yanan eski yapı → B-7 kodu → tepeye bakan havalandırmalar → su sesi (sarnıç) → dua edilen yer → çan kulesi → soldan yedinci bina = kilise → kesin yer (Hapishane). Giriş: **Burgaz'daki Aya Yani Kilisesi**, vaftiz kurnasının altındaki eski sarnıç (`isle.js`'te bina var).
- **Geri sayım:** Kurt Deresi'nde gerçek ortaya çıkınca başlar: **Dal A'da 40 gün, Dal B'de 28 gün** (2026-12-15'te değişti; eski 30/20; neden ve kurallar: "Geri sayım ve gün bütçesi"). Biterse son daha kötü olur, oyun kilitlenmez.
- **Tahliye:** Yalnızca Tarkan'ın teknesiyle, hapishane iskelesinden karantinanın dışındaki karşı kıyı köyü **Yalıçam**'a. Toplam **~60 kişi**, sefer başı **~12 kişi**, **5 sefer**, her gidiş-dönüş **1 oyun günü**. İnsanlar iskeleye **kafileyle** gelir (bkz. "Tahliye lojistiği"). Listeyi **oyuncu sıralar** (Muhtar Fikret öneri sunar); **Elif ve Hatice ilk seferde**. Geç kalınırsa son seferlerdekiler kurtulamaz. Kurtarılan kişi sayısı sonu değiştirir.
- **Son tekne:** Oyuncu adadan Tarkan'ın son çıkışıyla ayrılır; **Murat hep onunla** (Dal A'da Atlas da). Oyuncu kurtulduğu için onlar da kurtulur. **Kemal son teknede değildir:** Ana Merkez'de kalır (Dal A'da yer altında kaybolur, Dal B'de Atlas'la kontrol odasında kalır). Bu tekne iskele seferlerinin listesine girmez.
- **Telsiz sesleri:** Hermes hattının başında **Ramo** (Albay, çağrı adı HERMES-1) var; oyuncuyu ve Atlas'ı yetiştirmiş biri, bu yüzden her telsiz sahnesi kişiseldir. Ramo hiç görünmez. **Kurt-1** yalnızca ses; ara sıra ipucu sızdırır, finalde rolü yok (kartlar: `NPC-ana-karakterler.md`).
- **Kamp telsizi:** Murat Sessiz Vadi'nin sonunda verir (kanal 3). Murat, Elif ve Hatice uzaktayken (parsel 2–7) onlarla bağ bu telsizdir: akşam anları ve Kafile Yolu olayları.
- **Murat:** Sessiz Vadi'de kampta kalır. Kurt Deresi'nden sonra kampı kafile olarak yola çıkarır; Çamlıbel'de oyuncuya yeniden katılır ve son günlerde (Çamlıbel, Hapishane, Burgaz) yanında savaşır; son teknede oyuncuyla birlikte.
- **Oyuncu:** Adını kendisi girer. Kod adı **ORION**, personel numarası **HR-4719** (sarnıç kapısının şifresi 4719). Atlas'ınki HR-4718; "Atlas" onun gerçek adı.
- **Dal A (sessiz):** Ramo'ya sadık görün. İkmal sürer, her parselde bir "telsiz raporu" yalanı. Silah kullanımı kılıfı zorlar.
- **Dal B (açık):** Kılıf bozuk. İkmal yok, Hermes'in ikinci ekibi peşte (adsız, yüzsüz bir birlik; NPC'si yok, sesi Ramo'dur). Silah serbest, Kara Bayrak'la ittifak ya da savaş.
- **İki dal, tek iskelet:** bkz. "İki dal: ortak iskelet".
- **Atlas'a hitap:** Hep "kardeşim". Yaş farkı yok.

---

## Tahliye lojistiği: kafile

~60 kişi tek seferde değil, üç aşamada iskeleye gelir. Oyuncu kafileye her adımda eşlik etmez; kafile arka planda ilerler, oyuncu telsizle karar verir ve son iki aşamada eskort eder.

1. **Kafile yola çıkar (Kurt Deresi, seçim gecesi).** Oyuncu kamp telsiziyle Murat'a "Kampı topla" der. Murat, Hatice ve Elif'le Sessiz Vadi'deki kampları (16 kişi) yola çıkarır. Kafile oyuncunun önceden açtığı yoldan ilerler: Sessiz Vadi → Korkuteli → Panematikos → Kurt Deresi → Sisli Koru'nun kenarındaki çoban yolu → Çamlıbel yaylasının eteği. **Karanlık Koru'ya ve Fabrika'ya girmez.**
2. **Kafile büyür (parsel 6–7, arka planda).** Her uyku kafileyi bir durak ilerletir. Kafile her durakta oyuncunun daha önce yardım ettiği insanları alır. Panelde bir satır: "Kafile: Panematikos · 28 kişi". İki durakta telsiz olayı çıkar (KY-1, KY-2).
3. **Yayla ve iskele (parsel 8–9).** Kafile yaylanın eteğinde bekler; oyuncu yaylayı temizleyince yukarı çıkarır (KY-3). Hapishane alınınca Muhtar Fikret iskelede sığınağı kurar, kafile iki eskortla iskeleye iner (KY-4, KY-5). Seferler iskeleden başlar.

### Kim nerede katılır (toplam 60)
| Nereden | Kişi | Kimler | Nerede katılır |
|---|---|---|---|
| Sessiz Vadi kampları | 16 | Hatice, Elif, Ali, Zeynep, Cemal Amca, Orhan, Sabri, Kazım, Nuray, Usta Remzi + 6 kamp sakini (Murat sayılmaz) | Kafilenin çekirdeği |
| Korkuteli | 4 | Gülay, Hasan Usta, 2 kasabalı | Kafile durağı (KY-1) |
| Panematikos | 8 | Yusuf ve 2 çocuğu, Dr. Nevin, 4 köylü | Kafile durağı |
| Fabrika | 3 | Deniz; esirler kurtarıldıysa 2 eski esir | Dal A: Bora'yla Çamlıbel'e gelir. Dal B: oyuncuyla. Esirler oyuncuyla Kurt Deresi'nde kafileye bırakılır |
| Kurt Deresi | 1 | Ayşe Nine | Kafile durağı (KY-2) |
| Sisli Koru | 14 | Muhtar Fikret ve grubu (yayladan kaçanlar ve korudaki sağ kalanlar) | Çoban yolundan yaylaya kendileri gider |
| Çamlıbel | 4 | Yayla evlerinde saklananlar | Yayla geri alınınca |
| Hapishane | 10 | B blokta hayatta kalan mahkûmlar (Kemal sayılmaz) | İskele sığınağında |

Bir durakta kişi katılır, çünkü oyuncu o parselin görevlerini bitirmiştir (parsel 2–4 zorunlu olduğu için hep biter). Sayıyı yalnızca Kafile Yolu seçimleri ve isteğe bağlı esir görevi değiştirir: en az 55, en çok 60. Dal A'da Bora tekneye alınırsa onun adamları bu sayının dışında gelir ve yer kaplar.

### Kafile Yolu görevleri
| Kod | Parsel | Tür | Ne olur | Seçim ve sonuç |
|---|---|---|---|---|
| KY-1 | Sisli Koru | Telsiz olayı (bir uykudan sonra) | Kafile Korkuteli'de. Hasan Usta trafoyu bırakmak istemiyor. Hatice: "Adam trafosuna âşık. Bir gün ver, ikna ederim." | "Bekleyin" (+1 gün, Hasan katılır) ya da "Devam edin" (Hasan kalır, Gülay gelir) |
| KY-2 | Karanlık Koru | Telsiz olayı | Kafile Kurt Deresi'nde, Ayşe Nine'yi aldı. Dere yolunu köpek sürüsü tutmuş. Murat: "Geceyi bekleyelim mi, geçelim mi?" | "Sabahı bekleyin" (+1 gün) ya da "Gece geçin" (Panematikos'tan 2 köylü kaybolur). Ayşe Nine her durumda katılır |
| KY-3 | Çamlıbel | Eskort (görev 5) | Kafileyi yaylanın eteğinden kampa çıkar, sürünün arasından. Murat'la ilk kez yan yana | Başarısızlıkta yeniden dene; kayıp yok |
| KY-4 | Hapishane | Eskort (görev 16) | Yayla inişi: kafilenin ilk yarısı (çocuklar, yaşlılar) kamyon yolundan iner | Kayıp yok, süre baskısı var |
| KY-5 | Hapishane | Eskort (görev 17) | Kamyon virajı: ikinci yarısı; devrik mahkûm kamyonunun yanından geçilir | Kayıp yok |

### İskele sığınağı (Muhtar Fikret)
Hapishane iskelesinin yanındaki eski kayıkhane. Fikret yayladan önden 4 kişiyle iner (görev 15). Oyuncu kayıkhaneyi hazırlar: kapı barikatı (6 kalas), yer yatakları (8 kumaş), su (4 bidon). Kafile buraya iner ve seferleri burada bekler. Fikret sefer listesini kayıkhanenin duvarına tebeşirle yazar; oyuncu kişileri buradaki tahliye panelinden seferler arasında taşır. Her kalkışta Fikret adları tek tek okur.

### Sefer listesi (Muhtar'ın önerisi; oyuncu değiştirir)
**Elif ve Hatice Sefer 1'de sabit.** Murat listede yok (oyuncuyla son teknede). Kemal listede yok (Ana Merkez'de kalır).
- **Sefer 1 (12):** Elif, Hatice, Ali, Zeynep, Nuray, Yusuf'un 2 çocuğu, Ayşe Nine, Sessiz Vadi'den 4 kamp sakini.
- **Sefer 2 (12):** Yusuf, Gülay, Panematikos'tan 4 köylü, Fikret'in grubundan 6 kişi.
- **Sefer 3 (12):** Fikret'in grubundan 7 kişi, Hasan Usta, Dr. Nevin, Korkuteli'den 2 kasabalı, Çamlıbel'den 1.
- **Sefer 4 (12):** Muhtar Fikret, Orhan, Kazım, Usta Remzi, Sabri, Sessiz Vadi'den 2 kamp sakini, Çamlıbel'den 2, mahkûmlardan 3.
- **Sefer 5 (12):** Cemal Amca (sona kalmak ister: "Benim yerime bir çocuk binsin."), Deniz, 2 eski esir, Çamlıbel'den 1, mahkûmlardan 7; Dal A'da Bora tekneye alındıysa o ve adamları da (başkaları taşar).
Liste, kalan güne göre kimin yetişemeyeceğini kırmızıyla gösterir. Mahkûmlar en sonda kalırsa Tarkan bir kez söyler: "Yine en sona onları koydunuz." / "Ben de öyle yapardım. Eskiden."

### Hatice'nin kampı iskeleye nasıl gelir
Sessiz Vadi (Kurt Deresi seçiminin gecesi yola çıkar) → Korkuteli (KY-1) → Panematikos → Kurt Deresi (KY-2, Ayşe Nine) → Sisli Koru kenarı, Fikret'in işaretlediği çoban yolu → Çamlıbel eteği (Faz 3 kapanışı) → yayla (KY-3; Murat oyuncuya katılır, Hatice kampın mutfağını kurar) → yaylada bekleyiş (oyuncu ve Murat hapishaneyi alırken) → hapishane iskelesi (KY-4, KY-5) → kayıkhane sığınağı → **Sefer 1: Elif ve Hatice ilk teknede.** Murat iskelede kalır ve oyuncuyla son teknede gider.

---

## Geri sayım ve gün bütçesi

**Değişti (2026-12-15): Dal A 40 gün, Dal B 28 gün** (eski 30/20).
**Neden:** Sayaç başladıktan sonra 5 parsel ve 5 sefer kalıyor. Kusursuz oynayan biri bile en az 24 gün harcıyor (tablo). 20 günle Dal B'de hiçbir oyuncu beş seferi yetiştiremezdi; 30 günle Dal A'da sıradan bir oyuncunun payı 6 gün kalıyordu. 40 günde Dal A rahat ama gevşek değil; 28 günde Dal B'de kusursuz oyuncu her şeyi yetiştirir, sıradan oyuncu son bir-iki seferi kaçırabilir. Bu, "Dal B daha zor ve kısa" kararını korur.

### Sayaç kuralları
1. **Gece uykusu: +1 gün** (yatak ya da tulum). Gündüz kısa uyku sayacı ilerletmez.
2. **Parsel geçişi: +1 gün** (yolculuk). İleri ya da geri fark etmez; eski parsele dönüş de gün yer.
3. **Sabit bekleme adımları: +1 gün.** Yalnızca: tekne tamiri (Hapishane) ve Kafile Yolu'nda "bekle" kararları.
4. **Savaş, keşif, toplama, inşa, menü ve gerçek zaman sayacı ilerletmez.** Oyunun gün/gece döngüsü sürer ama sayaç ona bağlı değildir.
5. **Uykusuzluk sınırı:** Oyuncu uykusuzluk çubuğu dolana kadar uyumazsa bayılır; bayılma uyku sayılır (+1). Böylece uyumamak avantaj olmaz.
6. **Burgaz'da her gece uykusu bir sefer demektir.** Tarkan son seferi bitirmeden son tekneyle gelmez: "Son sefer bitmeden seni almam."
7. **Faz sınırında sayaç donar** (bkz. Üretim planı).
8. **Sayaç sıfırlanınca oyun kilitlenmez.** Hermes "son 24 saat" ilan eder, kalan seferler iptal olur, oyuncu Burgaz görevlerini bitirip son tekneyle çıkar. **Sefer 1 her durumda yapılır:** tekne onarıldığı gün sayaç sıfırda olsa bile ilk tekne kalkar (Elif ve Hatice'nin "her zaman" kurtulması bu yüzden korunur). Seferler 2–5 durur.

### Gün bütçesi
| Bölüm | Kusursuz oyuncu | Sıradan oyuncu (öngörü) |
|---|---|---|
| Kurt Deresi, seçimden sonrası (3 görev + uyku) | 1 | 1 |
| Geçiş → Sisli Koru | 1 | 1 |
| Sisli Koru (13 görev) | 3 | 4 |
| Geçiş → Karanlık Koru | 1 | 1 |
| Karanlık Koru (12 görev) | 3 | 4 |
| Kafile Yolu "bekle" kararları (KY-1, KY-2) | 0 | 1–2 |
| Geçiş → Çamlıbel | 1 | 1 |
| Çamlıbel (13 görev) | 4 | 5 |
| Geçiş → Hapishane | 1 | 1 |
| Hapishane (20 görev, tekne tamiri +1 dahil) | 4 | 5 |
| Sefer 1 ve son gece | 1 | 1 |
| Burgaz'a geçiş (tekne yolda Sefer 2'yi götürür) | 1 | 1 |
| Burgaz: Sefer 3, 4, 5 (3 gece) | 3 | 3 |
| **Toplam** | **24** | **~30–31** |
| **Pay, Dal A (40)** | 16 | ~9 |
| **Pay, Dal B (28)** | 4 | ~-3 (Sefer 4–5 tehlikede) |

Not: Geri dönüş yolculukları (eski parsele malzeme için gitmek) ve fazladan uykular payı yer. Sayılar oyun dengesine göre sonra ayarlanabilir.

---

## İki dal: ortak iskelet

**Kural:** Dal A ve Dal B aynı görev listesini, aynı yerleri ve aynı görev sayısını paylaşır. Dal yalnızca üç şeyi değiştirir:
1. **Diyalog** (Ramo, Kurt-1, Bora, Deniz, Fikret replikleri).
2. **Birkaç görevin sahnesi:** aynı görev, aynı yer, farklı karşılaşma. Örnek: "Hermes noktası" Dal A'da ikmal sandığı ve yalan rapor, Dal B'de aynı noktada dron ya da ikinci ekibin pususu.
3. **Final** (Son 1 / Son 2, epilog cümleleri).

Dal B'nin "ikmal yok" bedeli yeni görev eklemez; yalnızca ödülleri kısar ve toplama hedeflerini büyütür. Dal A'nın "kılıf" bedeli yeni görev eklemez; yalnızca telsiz seçimleri ve bir bayrak (Ramo'nun şüphesi) tutar. Her parselde dal farkı "Dal farkı" başlığında en çok üç maddedir.

---

## Murat, Elif, Hatice: parsel parsel

Parsel 2–7'de üçü uzakta; bağ kamp telsizidir (akşam, bir uykudan önce, kısa). Kafile ilerledikçe ilişkiler değişir: Murat'ın kuşkusu güvene, Elif'in sessizliği konuşmaya, Hatice'nin umudu yorgunluğa ve sonra kararlılığa döner.

| Parsel | Kim | An | Ne değişir |
|---|---|---|---|
| 1. Sessiz Vadi | Murat, Elif | Murat kamp telsizini verir: "Kanal 3. Akşamları açık tut." / "Elif sesini duymak ister. Söylemez ama." Elif enkazda saklanır (unutulmaz sahne). | Murat oyuncuyu "deli" sanıyor ama kapıyı açık bırakıyor. |
| 2. Korkuteli | Elif | Trafo yanınca telsizden: "Işığı gördük. Sen mi yaktın?" / "Bir daha yak. Murat abim inanmadı." | Elif oyuncuyla ilk kez kendiliğinden konuşur. |
| 3. Panematikos | Hatice | Yusuf'un çocuklarını duyunca: "Onlara söyle, korkunca saysınlar." / "Elif'e ben öyle öğrettim." | Hatice'nin şefkati telsizden başka bir kampa uzanır. |
| 4. Fabrika | Murat | "Kara Bayrak'la masaya oturdun demek." / "Sırtını duvara ver. Ben olsam uyumazdım." | Murat'ın ilk açık kuşkusu. |
| 5. Kurt Deresi | Murat, Elif | Seçimden sonra: "Kampı topla." Murat: "Herkesi mi? Cemal'in ayağı kırık." / "Herkesi." "...Tamam. Yolda görüşürüz." Arkadan Elif: "Deniz mi göreceğiz?" | Murat ilk kez oyuncunun sözüyle yola çıkar. Kafile başlar. |
| 6. Sisli Koru | Hatice | KY-1: Hasan Usta'yı ikna etmek için bir gün ister. Kabul edilirse ertesi akşam: "Trafosunu bıraktı. Bir de kablo makarası getirdi, neyse." | Hatice kafilenin sözcüsü olur; yorgun ama kararlı. |
| 7. Karanlık Koru | Murat, Elif | KY-2'den sonra Murat'ın sesi titrer: "Elif yok." Uzun sessizlik. "Buldum. Çalıların içinde saklanmış." Elif: "Senin gibi yaptım. Kimse bulamadı." | Murat ilk kez korktuğunu oyuncuya gösterir. |
| 8. Çamlıbel | Murat, Elif, Hatice | Murat katılır: "Kampı getirdim. Şimdi seninleyim." Elif denizi ilk kez görür (unutulmaz sahne). Hatice Fikret'le kazan başında: "Listeyle çorba pişmez, Muhtar." | Üçü yeniden yan yana; Murat artık savaş arkadaşı. |
| 9. Hapishane | Elif, Hatice, Murat | Sefer 1'de Elif oyuncuya bir çizim verir. Murat iskelede kalır: "Abin sonra gelecek, söz." Hatice oyuncuya: "Onu bana geri getir." | Ayrılık: oyuncu artık Murat'ın sözünün de sahibi. |
| 10. Burgaz | Murat | Atlas'la ilk karşılaşmada: "Elif seni 'büyük adam' diye anlatıyordu." / "O kadar da büyük değilmişsin." Son teknede Hatice'nin sesi Yalıçam'dan telsize düşer: "Elif iskelede. Saymayı bırakmıyor." | Kuru bir gülüş; aile tamamlanıyor. |

---

## 1. Sessiz Vadi

**Unutulmaz sahne: "Enkazın gölgesindeki çocuk."** Elif'in izleri kamptan çıkıp oyuncuyu uçak enkazına götürür. Kırık gövdenin gölgesinde, kanadın altında Elif büzülmüş oturuyor; kucağında bir künye var. Oyuncuyu görünce kaçmaz, künyeyi uzatır: üstündeki ad Atlas'ın değil, ekibinden birinin. "Büyük adam bunu bıraktı. Geri gelecek diye her gün buraya geliyorum." Dışarıda bir zombi enkazın gövdesine sürtünür; ikisi de nefesini tutar, ses uzaklaşır. Elif ilk kez gülümser: "Sen de iyi saklanıyorsun." Duygu: kardeşin yaşadığına dair ilk umut ve bu yerin bir çocuğa yaptığı şeyin sessiz ağırlığı. (Kod: v0.2.110'da Elif enkazın yanında saklanıyor.)

**Tema:** Sisli, sakin bir vadi; düşmüş bir uçağın enkazı, nehrin ikiye böldüğü vadi ve karşı yakada bir şehir. Oyuncu burada yalnız olmadığını ve kardeşinin yaşadığını öğrenir.
**İşlevi:** Öğretici. Kamp güveni, ilk iz (enkaz = Atlas'ın ekibinin uçağı), köprüyle şehre geçiş, ilk kayıt.
**Hatıra:** H1 (kayıt 1'den sonra).

**Ana NPC'ler (mevcut)**
- Murat — kurtarıcı, Elif'in ağabeyi. "O helikopterden mi indin? Tabancayla mı geldin buraya, deli misin!"
- Hatice Hanım — kampın sözcüsü, annenin sıcaklığı.
- Elif — 8 yaş, az konuşur. "Büyük bir adam vardı. Uçaktan düşen."
- Cemal Amca — vadinin dışını bilen yaşlı. "Umut iyidir, ama gerçeklerden kaçma."
- Orhan, Sabri, Kazım, Nuray, Usta Remzi — kamp zinciri ve köprü.

**Atlas'ın kaydı (1/9)** — şehirde, köprünün karşısında, eski belediye telsiz odası (öneri).
> "Uçak düştü. Ekipten kimse kalmadı, bir tek ben."
> "Ana Merkez burada değil, kardeşim. Denizin öbür tarafında, bir adada."
- İpucu: Ana Merkez bir adada.

**Görevler (kolaydan zora)**
1. İniş — Helikopterden in, iki şarjörle hayatta kal.
2. Murat'ın kurtarışı — Murat'la kampa yürü.
3. Hatice ile konuş — Kampı tanı, Elif'in kaybını öğren.
4. Elif'i bul — Ayak izlerini izle, Elif'i sessizce kampa getir.
5. Enkazı ara — Uçak enkazından kumaş, bıçak, ekip künyesi topla.
6. Cemal Amca'nın ipucu — Atlas'ın vadiden çıktığını öğren.
7. Nöbetçi Malzemesi (Orhan) — 3 pil + 4 konserve getir.
8. Hurda Malzemesi (Sabri) — 8 demir + 2 bozuk telefon getir.
9. Pusuyu Temizle (Kazım) — 4 haydutu indir, Alev Atar sandığını aç.
10. Çocuklara Kıyafet (Nuray) — 8 kumaş getir.
11. Köprü listesi (Remzi) — Malzeme listesini al.
12. Köprü, 5 bölüm — Her bölümü malzemeyle tamamla, 1'er gün bekle.
13. Şehre geç — Köprüden karşıya geç, zombili sokakları aş.
14. Telsiz odası — Belediye binasında Atlas'ın kaydını bul.
15. Kamp telsizi — Kampa dön, Murat'tan kamp telsizini al. Ödül: kamp telsizi (kanal 3).

**Bitiş / geçiş:** Kayıt çalar, Atlas'ın yaşadığı kesinleşir. Şehrin batı çıkışı Korkuteli'ye açılır. Murat kampta kalır: "Ben kampı bırakamam. Ama yolu sana gösteririm." Telsizi uzatır: "Kanal 3. Akşamları açık tut."

---

## 2. Korkuteli

**Unutulmaz sahne: "Bir dakikalık kasaba."** Trafo kükreyerek çalışır ve Korkuteli yıllar sonra ilk kez aydınlanır. Sokak lambaları sırayla yanar, bir kahvede unutulmuş radyo eski bir şarkıyla açılır. Sokaklardaki zombiler olduğu yerde durur, hepsi başını ışığa çevirir; bir an kasaba neredeyse eski hâline benzer. Gülay eczanenin kapısında ağlayarak güler: "Vitrinimi unutmuşum. Ne çirkinmiş." Sonra Hasan Usta şalteri indirir, karanlık geri gelir ve uzakta, denizde sönmeyen tek ışık kalır. Duygu: kısa bir hayranlık, ardından o ışığın kime ait olduğunu düşündüren ürperti. (Faz 1 kapanış sahnesi bunun devamıdır.)

**Tema:** Yokuşlu, terk edilmiş bir dağ kasabası; trafolar, kesik kablolar, karanlık sokaklar. Elektriğin nereye gittiği sorusu doğar.
**İşlevi:** Ana Merkez'in kasabadan elektrik çektiğini gösterir. Kara Bayrak'ın adı ilk kez duyulur.
**Hatıra:** H2 (kayıt 2'den sonra).

**Ana NPC'ler**
- Hasan Usta (yeni) — eski elektrik işçisi, trafoda yaşıyor. Huysuz, teknik. "Kablo yalan söylemez."
- Gülay (yeni) — eczacı, kasabada kalan son kişi. Sakin, kuru şakalı. "İlaç yok, ama ağrı kesici niyetine sohbet var."

**Atlas'ın kaydı (2/9)** — trafo binası.
> "Bu hattın hepsi denize iniyor. Kasaba karanlıkta, ada aydınlıkta."
> "Adada ışığı hiç sönmeyen bir yapı var, kardeşim. Ev değil, çok eski."
- İpucu: Denizaltı kablosu adaya gidiyor; giriş, gece de ışığı yanan eski bir yapıda (kilise).

**Görevler**
1. Kasabaya gir — Yokuştan çık, girişteki barikatı aş.
2. Gülay'ın eczanesi — Eczaneyi sar, içindeki 5 zombiyi temizle.
3. İlaç listesi — Gülay'a bandaj ve alkol getir.
4. Hasan Usta'yı bul — Trafo yolundaki işaretleri izle.
5. Sigortalar — 4 sigorta kutusunu bul, düzelt.
6. Jeneratör yakıtı — 2 bidon benzin getir.
7. Karanlık sokak — Fenerle geceleyin kasabanın alt mahallesini geç.
8. Kara Bayrak izi — Duvarlara çizilmiş kara bayrağı izle, terk edilmiş karakolu bul.
9. Karakol deposu — Kilitli depoyu aç, Kara Bayrak'ın aldığı listeyi gör.
10. Kablo hattı — Direkleri izleyerek trafoya ulaş.
11. Trafoyu çalıştır — Hasan Usta'yla trafoyu kur, saldırıya dayan.
12. Atlas'ın kaydı — Trafo odasındaki kaydı dinle.

**Bitiş / geçiş:** Trafo çalışınca kablo haritası çıkar; hat Panematikos'tan geçiyor. Hasan: "Orası hastaneydi. Sonra hastane olmaktan çıktı." (Faz 1 burada kapanır.)

---

## 3. Panematikos

**Unutulmaz sahne: "Duvardaki adlar."** Yanık koğuşun duvarları tırnakla, kaşıkla, kömürle yazılmış adlarla dolu; her adın yanında bir tarih ve aynı iki işaret: "B-7". Dr. Nevin feneri duvarda gezdirirken bir adın önünde durur ve parmağını üstüne koyar. "Bunu ben taburcu ettim. İyileşti sanmıştım." Bir süre kimse konuşmaz; koridorun sonunda bir sedye kendi kendine gıcırdar. Nevin fenerini oyuncuya verir: "Sen oku. Ben artık okuyamıyorum." Duygu: suçun yüzü ilk kez bir insan; öfkeyle karışık bir acıma.

**Tema:** Çamların arasında eski bir sanatoryum ve çevresindeki köy; beyaz koridorlar, kırık sedyeler. Salgının ilk izleri.
**İşlevi:** Ana Merkez'in ilk hastaları buraya getirdiği ortaya çıkar. Sevkiyat kayıtları adaya bağlanır. (Panematikos = sanatoryum köyü, kararlaştı.)
**Hatıra:** H3 (kayıt 3'ten sonra).

**Ana NPC'ler**
- Dr. Nevin (yeni) — sanatoryumun eski doktoru, suçluluk duyuyor. Kısık sesli, kesin. "Biz tedavi ettiğimizi sanıyorduk."
- Yusuf (yeni) — köyde çocuklarla saklanan baba. Tedirgin. "Gece kapıyı kimseye açmıyoruz. Sana da."

**Atlas'ın kaydı (3/9)** — sanatoryumun arşiv odası.
> "Hastaları buradan gece aldılar. Kâğıtlarda hep aynı kod var: B-7."
> "B, Burgaz. Yedi ne, bilmiyorum."
- İpucu: Hedef Burgaz adası. "7" Çamlıbel'de çözülür: iskeleden bakınca soldan yedinci bina, yani Aya Yani Kilisesi.

**Görevler**
1. Köye gir — Yusuf'un evine kadar sessizce ilerle.
2. Yusuf'un güveni — Çocuklara yiyecek bırak.
3. Su kuyusu — Kuyudaki zombiyi temizle, suyu aç.
4. Sanatoryum kapısı — Bahçe kapısının anahtarını köydeki bekçi evinde bul.
5. Dr. Nevin — Revir katında Dr. Nevin'i bul, kapıyı aç.
6. İlaç dolabı — Revirden ilaç kutuları topla.
7. Yanık koğuş — Yangın çıkmış koğuşu geç, sürünen zombilere dikkat.
8. Elektrik — Bodrum jeneratörünü Korkuteli'den getirdiğin parçayla çalıştır.
9. Arşiv — Hasta dosyalarını topla (5 dosya).
10. Kaçış — Alarm çalar, sanatoryumdan çık.
11. Dr. Nevin'i köye götür — Yolda ona eşlik et.
12. Kara Bayrak baskını — Köye gelen Kara Bayrak keşif ekibini savuştur.
13. Atlas'ın kaydı — Arşivdeki kaydı dinle.

**Bitiş / geçiş:** Yakalanan bir Kara Bayrak'lı (ya da düşürdüğü harita) Fabrika'yı gösterir: "Atlas'ın yayınını biz de dinliyoruz." Fabrika parseli açılır. Dr. Nevin köyde, Yusuf'un yanında kalır; kafile geçerken katılacaktır.

---

## 4. Fabrika

**Unutulmaz sahne: "Bacadaki yayın."** Gece, en yüksek bacanın dibindeki telsiz odasında Deniz bir bant takar: Atlas'ın yayınlanmamış eski bir kaydı. Atlas, yolda karşılaştığı insanların adlarını tek tek okuyor; "Gülay, eczacı. Hasan, trafo." Aşağıda avluda iş yapan Kara Bayrak'lılar birer birer durur, kimse emir vermeden susar. Bandın sonunda Atlas'ın sesi değişir: "Kardeşim, bunu duyuyorsan geri dön. Lütfen." Deniz bandı durdurur, oyuncuya bakmaz: "Bunu kırk kere dinledim. Senin için olduğunu bilmiyordum." Duygu: kardeşin sesi ilk kez canlı ve doğrudan; düşman sanılanların da dinlediği bir umut. (Faz 2 bu sahneyle kapanır.)

**Tema:** Paslı bir sanayi bölgesi, bacalar, kara bayraklar asılı kuleler. Kural yok, Kara Bayrak'ın kuralı var.
**İşlevi:** Kara Bayrak'la tanışma; onların da Ana Merkez'i (belge ve ilaç) aradığı öğrenilir. Kurt Deresi'ndeki seçimin zemini.
**Hatıra:** H4 (kayıt 4'ten sonra).

**Ana NPC'ler**
- Reis Bora (yeni) — Kara Bayrak'ın lideri. Sakin, tehlikeli, mantıklı. "Ben kötü adam değilim. Sadece en son ölen olmak istiyorum."
- Deniz (yeni) — Kara Bayrak'ın telsizcisi, Atlas'ın yayınlarını kaydediyor. Meraklı, açık sözlü. "Bu adam ya deli ya da tek dürüst kişi."
- Sabri (mevcut, misafir) — Hurdacı, Fabrika'yla takas yapıyor; içeri sokan kişi olabilir.

**Atlas'ın kaydı (4/9)** — Deniz'in kayıt arşivinde, yayınlanmamış bir bant.
> "Adanın bahçelerinde demir ızgaralar var. Hepsi aynı yöne, tepeye bakıyor."
> "Yerin altı nefes alıyor, kardeşim. Izgaraların baktığı yere git."
- İpucu: Havalandırmalar adanın tepesindeki yapıyı gösteriyor (kilise tepeye yakın).

**Görevler**
1. Fabrikaya yaklaş — Gözcü kulelerini fark edilmeden geç.
2. Kapıda pazarlık — Sabri'nin takas kartıyla içeri gir (ya da çit deliğini bul).
3. Reis Bora — Bora'yla konuş, "işe yarar mısın" sınavını kabul et.
4. Sınav: depo — Zombi dolu deponun kapısını aç.
5. Sınav: yakıt — Tanker kamyondan yakıt boşalt.
6. Deniz'in telsizi — Kırık anteni çatıdan onar.
7. Yayın kayıtları — Deniz'le Atlas'ın eski yayınlarını dinle.
8. Ezilenler — Kara Bayrak'ın tuttuğu iki esiri gör, kararı ertele.
9. Gece saldırısı — Fabrikaya akan sürüye karşı Kara Bayrak'la birlikte savun.
10. Bora'nın teklifi — Ana Merkez'i birlikte arama teklifini dinle.
11. Esirleri kurtar (gizli) — İsteğe bağlı: esirleri gece kaçır. Bora'yla ilişki düşer. Esirler oyuncuyla Kurt Deresi'ne gelir, kafileye katılır (tahliye listesine 2 kişi).
12. Arşiv bandı — Deniz'in arşivinden Atlas'ın kaydını al.
13. Fabrikadan çık — Bora'ya "düşüneceğim" de, Kurt Deresi yoluna çık.

**Bitiş / geçiş:** Deniz, Atlas'ın son yayınının Kurt Deresi'ndeki eski röle kulesinden geldiğini söyler. "Yeni yayın geliyor. Bu sefer sesi farklı."
- Not (dallar için zemin): Deniz yayınların bir kısmının şifreli olduğunu söyler. Dal A'da bu şifreyi sonradan kendisi çözer ve Bora gerçeği oyuncudan değil Deniz'den öğrenir.

---

## 5. Kurt Deresi (seçim parseli)

**Unutulmaz sahne: "Boş bardak."** Ayşe Nine iki bardak çay koyar; birini oyuncuya, ötekini kimsenin oturmadığı tabureye. "Kardeşin orada oturdu. Bardağı hâlâ ona koyuyorum, alışkanlık." Saatler sonra kulenin tepesinde Atlas'ın uyarı yayını biter biter, telsiz cızırdar ve tanıdık, sıcak bir ses gelir: "Evlat. Seni duyuyorum." Ramo hiç acele etmez; oyuncunun ilk atış dersini, ilk yarasını hatırlatır, sonra aynı sesle belgeleri ister. Seçim yapıldığı anda ekranın köşesinde ilk kez bir sayı belirir ve bir daha kaybolmaz. Duygu: ihanetin en kötü hâli, sevgiyle söylenmesi; ve geri dönülmez bir saatin başlaması.

**Tema:** Dar, taşlı bir dere vadisi; tepede eski bir telsiz röle kulesi. Sessizlik kulağı tırmalar.
**İşlevi:** Gerçek ortaya çıkar: Hermes'in asıl planı Ana Merkez'i ve Mahalle'yi bombalamak. Ramo'yla telsiz sahnesi, dal seçimi, geri sayımın başlaması, kafilenin yola çıkması.
**Hatıra:** H5 (kayıt 5'ten sonra, seçimden hemen önce).

**Ana NPC'ler**
- Ramo / HERMES-1 (ses) — oyuncuyu yetiştiren albay. Sıcak başlar, soğuk biter. "Evlat, belgeleri al ve dön. Gerisi seni ilgilendirmez."
- Kurt-1 (ses) — helikopter pilotu, Hermes hattında. Kısa ve vicdanlı. "Sana söylenmeyen şeyler var. Ben de söyleyemem."
- Ayşe Nine (yeni) — derenin başında tek başına yaşayan yaşlı kadın; Atlas'ı görmüş. "Kardeşin buraya oturdu, çay içti, ağladı. Sonra gitti."

**Atlas'ın kaydı (5/9)** — röle kulesinde, uyarı yayınının ham kaydı.
> "Ramo belgeleri istiyor, sonra her şeyi silecek. Ana Merkez'i de, Mahalle'yi de."
> "Bunu duyan herkes denize doğru gelsin. Kardeşim, sana da yalan söylediler."
> "Kapının altında su sesi var. Eski bir sarnıç."
- İpucu: Giriş bir sarnıcın üstünde.

**Görevler**
1. Dereye in — Kayan taşlardan dikkatle in.
2. Ayşe Nine — Kulübede Ayşe Nine'yi bul, Atlas'ı dinle.
3. Vahşi köpekler — Derede saldıran köpek sürüsünü savuştur.
4. Çay için odun — Ayşe Nine'ye odun ve su getir.
5. Kule yolu — Eski askeri yolu temizle.
6. Kule kapısı — Mayın uyarısı olan çitten güvenli geçidi bul.
7. Kuleye tırman — Merdiveni onar, yukarı çık.
8. Akü — Kulenin aküsünü değiştir.
9. Uyarı yayını — Atlas'ın kaydını tam dinle.
10. Ramo'yla telsiz — Telsiz sahnesi, **dal seçimi**. Ramo: "Atlas'ı dinleme. Onu ben yetiştirdim, seni de."
11. İlk saldırı — Seçimden hemen sonra kuleye gelen sürüye dayan.
12. Ayşe Nine'yi uyar — Ona tahliyeyi anlat; kafile geçerken onu alacak. Tahliye listesine ilk yazılan kişi.
13. Kara Bayrak'a haber — Deniz'in el telsiziyle Bora'ya haber ver (iki dalda aynı görev; ne söylendiği dala göre değişir).
14. Kampı topla — Kamp telsiziyle Murat'a seslen. Kafile o gece Sessiz Vadi'den yola çıkar; panelde "Kafile" satırı açılır.

**Dal farkı**
- **Dal A:** "Anlaşıldı. Belgeleri alıyorum." Ramo: "Aferin. Seni tanıyorum." Kurt-1: "...Dikkatli ol." İkmal sürer. Geri sayım: "40 gün kaldı." Görev 13'te Bora'ya yalnızca "Ana Merkez adada" denir.
- **Dal B:** "Her şeyi biliyorum." Ramo uzun süre susar: "Demek o da sana bulaştı. Yazık." Hat kesilir. Kurt-1 sonra özel frekanstan bir kez: "Kendini koru. Ben buradayım." Geri sayım: "28 gün kaldı." Görev 13'te Bora'ya gerçek anlatılır.

**Bitiş / geçiş:** Ayşe Nine: "Kardeşin ormana girdi. Sisin içine." Sisli Koru açılır.

---

## 6. Sisli Koru

**Unutulmaz sahne: "Sisteki yoklama."** Muhtar Fikret grubunu ağılın önüne dizer ve defterinden adları tek tek okur; her ad sisin içine gidip bir "burada" ile geri döner. On ikinci adda cevap gelmez. Fikret adı bir daha, daha yüksek okur; sis sesi yutar, bir yerden teneke çıngırdar. Sonra defterin son sayfasını oyuncuya çevirir: en altta Atlas'ın el yazısı, "Misafir, 1 gece. Emanet: 1 kaset. Kardeşi gelince verilsin." Fikret gözlüğünü düzeltir: "Listede olan kurtulur. Sen de yazıldın." Duygu: insanların bir sayıya dönüştüğü anın ağırlığı ve Atlas'ın oyuncuyu beklediğini bilmenin sıcaklığı.

**Tema:** Gün boyu kalkmayan sis, birkaç metreden ötesi görünmüyor; sesler yön değiştiriyor. Korku ilk kez görünmeyen şeyden gelir.
**İşlevi:** Atlas'ın tahliye ağının ilk durağı; Atlas'ın yayınını dinleyip toplanan küçük bir grup. Kapasite (kaç kişi kurtulacak) burada somutlaşır: tahliye listesi ilk kez açılır.
**Hatıra:** H6 (kayıt 6'dan sonra).

**Ana NPC'ler**
- Muhtar Fikret (yeni) — Çamlıbel yaylasının muhtarı; yayla düşünce halkını sise kaçırdı, korudaki sağ kalanları da topladı. Atlas bir gece onlarda kaldı ve kasetini ona emanet etti. "Her şeyin bir listesi olmalı. Listede olmayan kurtulmaz."
- Kurt-1 (ses, Dal B) — ikinci ekibi haber verir.

**Atlas'ın kaydı (6/9)** — Fikret'in emanet çantasında, Atlas'ın bıraktığı kaset.
> "Ana Merkez'in kapısı dua edilen bir yerde. Kimse orada aramaz."
> "Tekneyi süren kaptanı da bul. O yolu bilir."
- İpucu: Giriş bir ibadet yerinde. Kaptan ilk kez anılır (Tarkan).

**Görevler**
1. Sise gir — Pusulayla korunun içine ilerle.
2. Ses tuzağı — Teneke ipleri bul, çaldırmadan geç.
3. Fikret'in grubu — İplerin sahibini bul: Muhtar Fikret ve 13 kişi. Adını listesine yazdır, güvenini kazan.
4. Yoklamada eksik — Cevap vermeyen 2 kişiyi sisin içinde bul ve geri getir (gizli takip).
5. Ağaç ev — Atlas'ın bir gece kaldığı ağaç evi bul; duvara çizdiği kıyı haritasını kopyala.
6. Ateş otu — Gruptaki yaralı için şifalı ot topla (sisli bataklık).
7. Sisin içindekiler — Görünmeyen zombi grubunu fenerle avla.
8. Toplanma yeri — Grup için korunaklı ağıl kur.
9. Kapasite sayımı — Fikret'le grubu say; tahliye listesi ilk kez açılır (60 satırlık çizelge, çoğu boş).
10. Emanet kaset — Fikret'in listesindeki "Emanet: 1 kaset" satırını göster, kaseti al, dinle.
11. Hermes noktası — Sisin ortasındaki açıklığa bir şey iner (aynı görev, dala göre sahne).
12. Çoban yolu — Grubu korunun kenarındaki çoban yoluna çıkar. Fikret yolu kafile için taş yığınlarıyla işaretler, grubuyla yaylanın eteğine gider.
13. Kafile Yolu (KY-1) — Uykudan sonra telsiz olayı: Korkuteli'de Hasan Usta.

**Dal farkı**
- **Dal A:** Görev 11'de inen şey ikmal sandığıdır; oyuncu Ramo'ya rapor verir. Fikret sandığı görür: "Kimden geliyor bu yardım? Listeye bir ad yazmam lazım." Yalan söylenirse Fikret bir şey demez ama defterine soru işareti koyar.
- **Dal B:** Görev 11'de aynı açıklığa Hermes'in keşif dronu iner; düşürülür. Kurt-1 özel frekansta: "İkinci ekip indi. Sisin içindeler." Açıklıkta boş kovanlar ve kesilmiş bir telsiz bulunur.

**Bitiş / geçiş:** Fikret: "Kardeşin kara ormana girdi. Orası kapalıydı, kendisi açtı." / "Biz yaylada bekleriz. Listeyi ben tutarım." Karanlık Koru açılır (kararlar: başta erişilemez, sırası gelince açılır).

---

## 7. Karanlık Koru

**Unutulmaz sahne: "Kameraya kaldırılan el."** Gözetleme kulesinde nöbetçi koltuğunda, kulaklığı takılı bir asker ölmüş; önünde bir defter, kamyon geçişlerini çentiklerle saymış. Son sayfada titrek bir yazı: "Bugün on bir. Saymayı bırakıyorum." Oyuncu kameraların kayıtlarını oynatır: gece, sisli bir görüntü, çitin yanından geçen yorgun bir adam. Adam kameranın önünde durur, yukarı bakar ve elini kaldırır; kimseye değil, birinin bir gün bu kaydı izleyeceğini bilerek. Atlas. Kayıt biter; oyuncunun yansıması kararmış ekranda kalır. Duygu: kardeşe hiç bu kadar yaklaşılmamış olmanın ve yine de geç kalmanın sızısı.

**Tema:** Gün ışığının yere inmediği sık orman, eski askeri çitler ve gözetleme noktaları. En tehlikeli zombiler burada.
**İşlevi:** Ana Merkez'in kara tarafındaki eski güvenlik hattı. Oyuncu Ana Merkez'in kendini nasıl sakladığını ve mahkûmların nasıl taşındığını görür. Dal B'de ikinci ekiple ilk çatışma.
**Hatıra:** H7 (kayıt 7'den sonra).

**Ana NPC'ler**
- Yeni NPC yok (yalnızlık bilinçli). Yerine **nöbetçinin defteri** konuşur: kroki, kamyon çetelesi, kamyonların yolu.
- Ramo / HERMES-1 (ses, Dal A) ve Kurt-1 (ses, Dal B).
- Murat ve Elif (kamp telsizi, KY-2).

**Atlas'ın kaydı (7/9)** — askeri gözetleme kulesinin kayıt cihazı.
> "Burası eskiden kapıydı. Şimdi ada tek kapı."
> "Kapı bir çan kulesinin dibinde. Çan yıllardır çalmıyor, ama ipi yeni."
- İpucu: Çan kulesi olan bir yapı; çan ipi bir mekanizmaya bağlı.

**Görevler**
1. Çitten geç — Elektrikli çitte kesik noktayı bul.
2. Karanlık — Sadece fener ve ateşle ilerle; ışık yakıtı yönet.
3. Gözetleme kulesi — Kuleye çık, ölü nöbetçinin defterini al.
4. Mayın tarlası — Defterdeki krokiyle güvenli yolu izle.
5. Askeri depo — Depoyu aç, mermi ve bataryaları al.
6. Ağır zombi — Zırhlı (eski asker) zombi grubunu indir.
7. Gözetleme ağı — 3 kameranın kaydını topla (biri Atlas'ı gösterir).
8. Defterin son sayfaları — Kamyon çetelesini oku: gece kamyonları, mahkûmlar, "Çamlıbel'den hapishaneye".
9. Kulenin kaydı — Atlas'ın kaydını al.
10. Hermes noktası — Kulede, dala göre sahne (aşağıda).
11. Kafile Yolu (KY-2) — Telsiz olayı: Kurt Deresi'nde köpek sürüsü; ardından Elif anı.
12. Ormandan çıkış — Gece kaçışı, takipçileri at, şafakta sırta çık (Faz 3 kapanışı).

**Dal farkı**
- **Dal A:** Görev 10'da Ramo telsizde: "Kulede kayıt var mı? Bana yalan söyleme, evlat." Doğruyu söylersen Ramo defteri yakmanı ister ve defter yanar (Hapishane'de kanıt bir parça eksik kalır). Yalan söylersen defter kalır ama Ramo'nun şüphe bayrağı açılır (sonraki raporlarda daha çok soru).
- **Dal B:** Görev 10'da aynı kulede ikinci ekibin pususu; Kurt-1 yönünü sızdırır: "Doğudan. Üç kişi." Ekibin telsizinde Ramo'nun sesi duyulur: "Hiçbir şey kişisel değil." Oyuncu bunun yalan olduğunu bilir. Görev 12'deki kaçış zorlaşır.

**Bitiş / geçiş:** Defterin son satırı: "Kamyonlar Çamlıbel'den geçip hapishaneye iniyor. Tekne iskelede bekliyor." Çamlıbel açılır. (Faz 3 burada kapanır.)

---

## 8. Çamlıbel

**Unutulmaz sahne: "Elif denizi görüyor."** Kafile yaylanın sırtına çıktığında Elif herkesin önüne koşar ve durur. Aşağıda deniz uzanıyor, ortasında küçük, sakin bir ada. Elif hiç deniz görmemiştir; uzun süre konuşmaz, sonra Murat'ın elini çeker: "Büyük adam orada mı?" Murat oyuncuya bakar, oyuncu başını sallar. O gece yaylanın bütün fenerleri ilk kez aynı anda yanar ve Hatice kazanın başında kimseye sormadan herkese çorba dağıtır. Duygu: yolculuğun ilk kez bir varış noktası olduğu umudu; ailenin yeniden bir arada olması.

**Tema:** Yüksek yayla, çam ağaçları, rüzgârla çınlayan boş yayla evleri. Uzakta ilk kez deniz ve Burgaz adası görünür.
**İşlevi:** Tahliyenin toplanma yeri. Kafile (Hatice'nin kampı, Korkuteli, Panematikos, Ayşe Nine) ve Fikret'in grubu burada bir araya gelir. Kapasite ve süre gerçek bir yük olur.
**Hatıra:** H8 (kayıt 8'den sonra).

**Ana NPC'ler**
- Muhtar Fikret (yeni, Sisli Koru'dan) — yaylanın muhtarı, kampı yönetir. Bürokratik, iyi niyetli. "Her şeyin bir listesi olmalı. Listede olmayan kurtulmaz."
- Hatice, Murat, Elif (mevcut) — kafileyle gelirler. Murat burada yeniden katılır: "Kampı getirdim. Şimdi seninleyim."
- Dr. Nevin (yeni, kafileyle) — kampın doktoru.
- Reis Bora ve Deniz (Fabrika) — Dal'a göre müttefik ya da düşman olarak gelir.

**Atlas'ın kaydı (8/9)** — yayladaki eski yangın gözetleme kulesi; adaya bakan dürbünün yanında.
> "İskeleden soldan say: yedinci bina, çan kulesi olan. Aya Yani Kilisesi."
> "B-7 buymuş, kardeşim. Kilisenin neresi, hapishanede öğreneceksin."
- İpucu: "B-7" = Burgaz, iskeleden soldan yedinci bina = Aya Yani Kilisesi. Kilisenin içindeki kesin yeri Hapishane söyler.

**Görevler**
1. Yaylaya çık — Rüzgârlı patikayı tırman.
2. Yaylayı geri al — Muhtarlık evinin çevresindeki sürüyü temizle. Fikret grubuyla çoban yolundan gelir, kamp listesini açar; yayla evlerinde saklanan 4 kişi çıkar.
3. Barınak — 3 yayla evini onar (kalas, kontrplak).
4. Su ve yiyecek — Kampa haftalık erzak topla.
5. Kafileyi yukarı çıkar (KY-3) — Yaylanın eteğindeki kafileyi sürünün arasından kampa getir. Murat bundan sonra oyuncunun yanında savaşır.
6. Ortak kazan — Hatice ile Fikret'in mutfak kavgasını çöz: kazanı kur (odun, tencere, su).
7. Hastalık — Kampta ateşlenen çocuk için Dr. Nevin'in istediği ilacı yayladaki eski sağlık ocağından getir.
8. Kara Bayrak geldi — Bora'yla yüzleşme (aynı görev, dala göre sahne).
9. Gözetleme kulesi — Kuleyi onar, dürbünle adayı incele.
10. Atlas'ın kaydı — Kuledeki kaydı al.
11. Gece savunması — Kampa gelen büyük sürüye karşı Murat'la birlikte dayan.
12. Kapasite kararı — Fikret'in öneri listesini aç, ilk sıralamayı yap (5 sefer, her seferde ~12 kişi; Elif ve Hatice Sefer 1'de sabit; Murat listeye girmez). Sıra iskelede yeniden değiştirilebilir.
13. Hapishane yolu — Kamyon yolundan Murat'la hapishaneye in. Kafile Fikret'le yaylada bekler.

**Dal farkı**
- **Dal A:** Ramo telsizde "kaç kişi var" diye sorar; rakamı düşük söylemek gerekir (şüphe bayrağı açıksa iki kez sorar). Görev 8'de Bora gerçeği bilmiyor: gergin ateşkes. Deniz kampta şifreli yayınlar üstünde çalışır: "Bir şey saklıyorsun. Ben de bulacağım."
- **Dal B:** İkmal yok: görev 4'ün hedefi iki katı. Görev 8'de Bora gerçeği bildiği için ittifak ya da savaş seçilir: ittifakta adamları kampı korur, savaşta Kara Bayrak görev 11'deki saldırıya katılır.

**Bitiş / geçiş:** Kafile hazır, ama tekne yok. Fikret: "Mahkûmları taşıyan teknenin kaptanı hâlâ hapishane iskelesindeymiş." / "Yaylada herkes bilir. Kimse söylemez."

---

## 9. Hapishane

**Unutulmaz sahne: "İlk tekne."** Şafakta kayıkhanenin önünde Fikret ilk on iki adı okur. Elif en son biner; inmeden önce oyuncunun eline katlanmış bir kâğıt sıkıştırır: bir adada iki çöp adam, birinin elinde fener. Hatice Murat'ın yüzünü iki eliyle tutar, bir şey söylemez, sonra oyuncuya döner: "Onu bana geri getir." Tarkan dümene geçmeden iskeleye, yıllarca mahkûm bindirdiği tahtalara bakar: "Bu sefer geri getireceğim." Tekne sisin içinde kaybolana kadar kimse konuşmaz; Murat zıpkın atıcısını omzuna asar ve iskelenin ucuna oturur. Duygu: ayrılığın acısı içinde ilk somut kurtuluş; artık geri dönülecek bir yer olduğu.

**Tema:** Kıyıda, taş duvarlı eski bir cezaevi; A blok, B blok, Müdür Katı, Bodrum, iskele. Ana Merkez'in insanlık dışı yüzü burada.
**İşlevi:** Kesin kanıt: Ana Merkez deneklerini mahkûmlardan seçiyordu. Tekne ve son kayıt (giriş yeri) burada. Kafile iskeleye iner, seferler başlar. Görevler bitince adaya geçilir.
**Hatıra:** H9 (kayıt 9'dan sonra).

**Ana NPC'ler**
- Kemal (mevcut) — haksız yere içeride: eski Ana Merkez teknisyeni, gördüklerini anlatınca suç uydurulup hapse atıldı ve denek listesine yazıldı. A blokta. Adanın içini bilir. Kısa, sert. "Beni seçtiler, sonra unuttular. Şanslıyım herhalde."
- Murat (mevcut) — Çamlıbel'den beri yanında; iskele savunmasında birlikte savaşırsınız.
- Muhtar Fikret (yeni) — iskele sığınağını kurar, sefer listesini yönetir.
- Gardiyan Amiri (mevcut, düşman) — anahtarı taşır.
- Tarkan Kaptan (mevcut) — hapishane iskelesinde, mahkûmları adaya taşıyan teknenin eski kaptanı. Vicdan azabı çeker. "Her gece on kişi götürdüm. Bir tanesini geri getirmedim."

**Atlas'ın kaydı (9/9, son)** — Müdür Katı'ndaki kasada (öneri), Kemal'in yerini bildiği.
> "Aya Yani'de vaftiz kurnasının altı boş. Aşağısı eski sarnıç, kapı orada."
> "Çan ipini çek, kurna kayar. Şifre benim numaram değil, seninki. Ben önden iniyorum, kardeşim."
- İpucu: Gizli girişin kesin yeri: Aya Yani Kilisesi, vaftiz kurnasının altındaki sarnıç; çan ipi açma mekanizması. "Seninki" = oyuncunun personel numarası (girişteki dosyadan).

**Görevler**
1. Hapishaneye gir — Dış avlunun zombilerini temizle.
2. Silah hazırla — Mevcut "Silah hazırla" adımı (mızrak ya da daha iyisi).
3. Gardiyan Amiri — Amiri indir, A blok anahtarını al.
4. Kemal'i bul — A blokta Kemal'in hücresini aç.
5. Gri kart — Kemal'den gri kartı al, Mutfak/Revir'e gir.
6. Revir kayıtları — Denek seçim formlarını topla.
7. B Blok — Kilitli B Blok'u aç, sevkiyat defterini bul; hayatta kalan 10 mahkûmu çıkar.
8. Atlas'ın notu — Atlas'ın yazılı notunu bul (koddaki mevcut not ve metin aynen kalır; çantanın yeri haritaya işlenir). Not kayıt sayılmaz, ek ipucudur.
9. Müdür Katı — Müdürün kasasını aç, teknenin rota kayıtlarını al.
10. Kesin kanıt — Kemal'le kayıtları okuyup gerçeği birleştir (dala göre sahne).
11. Atlas'ın son kaydı — Kasadaki kaydı dinle.
12. İskele — Tarkan Kaptan'ı bul.
13. Tarkan'ın vicdanı — Tarkan'a sevkiyat defterini göster, ikna et.
14. Tekne tamiri — Tamir malzemesini topla (mevcut liste), seviye 15. Tamir +1 gün.
15. İskele sığınağı — Fikret önden 4 kişiyle iner; kayıkhaneyi hazırla (6 kalas, 8 kumaş, 4 bidon su).
16. Kafile Yolu: yayla inişi (KY-4) — Kafilenin ilk yarısını kamyon yolundan iskeleye indir.
17. Kafile Yolu: kamyon virajı (KY-5) — İkinci yarısını devrik mahkûm kamyonunun yanından geçir. Sefer listesini kayıkhanede son kez düzenle.
18. İskelede Kara Bayrak — Bora gece iskeleye gelir (aynı görev, dala göre sahne).
19. İlk sefer — Listedeki ilk ~12 kişiyi (Elif ve Hatice dahil) tekneye bindir, Yalıçam'a gönder.
20. Son gece — Tekne dönene kadar iskeleyi Murat'la birlikte sürüye karşı savun. Kurt-1 telsizde sızdırır: "Rotanız biliniyor. Gece kalkın, ışık yakmayın."

**Dal farkı**
- **Dal A:** Görev 10'da oyuncu Ramo için sahte nüsha hazırlar (Kemal ve Dr. Nevin yardım eder); gerçeğin bir kopyası gizlice saklanır. Görev 18'de Bora, Deniz'in çözdüğü yayından gerçeği öğrenmiş olarak gelir: "Bize yalan söyledin. Tekne bizim." Oyuncu seçer: **Bora'yı ve adamlarını tekneye al** (listedeki bazı kişiler sonraki sefere kayar; Bora Yalıçam yolunda ayrılır: "Borçlu kalmam.") ya da **savaş** (görev 20 zorlaşır, Deniz'in telsizi kaybedilebilir).
- **Dal B:** Görev 10'da kanıt yayın için Deniz'e verilir. Görev 18'de Bora müttefikse adamları iskeleyi tutar; Çamlıbel'de savaşıldıysa Kara Bayrak'ın kalanları saldırır. Görev 20'de ikinci ekip hapishaneyi kuşatır; savunma daha zor.

**Bitiş / geçiş:** Sabah tekne döner. Tarkan oyuncuyu, Murat'ı ve Kemal'i Sefer 2'yle birlikte alır, Burgaz'a bırakır ve Yalıçam'a devam eder (Kemal adaya gitmek istemez ama yolu bilen tek kişi odur).

---

## 10. Burgaz (son parsel)

**Unutulmaz sahne: "Çan."** Oyuncu kulenin tepesinde yeni çan ipini iki eliyle çeker. Yıllardır susan çan bir kez çalar ve ses boş adanın üstüne, kafelere, iskeleye, denize yayılır. Adadaki bütün zombiler aynı anda başını kiliseye çevirir; aşağıda taş taşa sürtünür ve vaftiz kurnası yavaşça kayar. Murat aşağıdan bağırır: "Ne yaptıysan çabuk yap!" Sarnıcın karanlığından serin, makine kokan bir hava yükselir. Oyuncu merdivenden inerken çan ikinci kez, bu sefer kendi kendine, rüzgârla çalar. Duygu: her şeyin bu ana çıktığı doruk; geri dönüşü olmayan bir kapının açılması.

**Tema:** Sessiz, güzel bir ada; boş kafeler, PTT, cami, muhtarlık. Fazla sakin. Altında Ana Merkez nefes alıyor.
**İşlevi:** Adayı keşfet, gizli girişi bul, yer altına in, Atlas'ı bul, sonu oyna. En az 10 görev.
**Hatıra:** H10 (Atlas'la karşılaşınca).

**Ana NPC'ler**
- Tarkan Kaptan (mevcut) — seferleri sürdürür, her gece uğrar; son tekneyi o kaldırır.
- Atlas (ilk kez yüz yüze) — yer altında. Yorgun ama dimdik. "Geç kaldın, kardeşim. Tam zamanında."
- Kemal (mevcut) — eski teknisyen; adanın içini bilir, koridorlarda yol gösterir. Geri gelmek zorunda kalmanın ağırlığını taşır. Adadan dönmez (bkz. sonlar).
- Murat (mevcut) — son günlerde yanında savaşır; yer altına da iner.
- Ramo / HERMES-1 (ses) — sonun sesi. Hiç görünmez.

**Atlas'ın kaydı:** Yok. Atlas'ın kendisi var.

**Görevler**
1. Adaya çık — İskelede zombileri temizle, tekneyi bağla.
2. Sefer planı — Tarkan'la anlaş: o Yalıçam'a seferleri sürdürür, sen adada çalışırsın. Panelde "Kurtarılan: 12/60 · Sefer: 2/5 (yolda)" görünür. Burada her gece uykusu bir seferdir.
3. Ada keşfi — Muhtarlık, PTT, cami, kafe çevresini tara (harita parçaları).
4. Eczane — Burgazada Eczanesi'nden ilaç topla (Dal B'de ilaç çalışmasıyla bağlantı).
5. Havalandırmalar — Bahçelerdeki 3 demir ızgarayı bul; hepsi tepedeki yapıyı gösterir (kayıt 4).
6. Aya Yani Kilisesi — İskeleden soldan yedinci binayı say, kiliseye ulaş, içini temizle (kayıt 3, 6, 8).
7. Çan kulesi — Kuleye tırman, yeni çan ipini çek; aşağıda vaftiz kurnası kayar (kayıt 7, 9).
8. Sarnıç kapısı — Kurnanın altındaki sarnıca in, personel numaranla kapıyı aç (kayıt 5, 9).
9. İniş — Karanlık servis merdivenlerinden yer altına in.
10. Ana Merkez koridorları — Kemal'in tarifiyle, Murat'la birlikte deney koğuşlarını geç (en ağır zombiler).
11. Arşiv — Asıl belgeleri bul.
12. Atlas — Kontrol odasında Atlas'ı bul.
13. Geri sayım odası — Bombalama sinyalinin bağlı olduğu sistemi bul.
14. Son tekne — Murat'la, Dal A'da Atlas'la (Dal B'de Atlas'sız) adanın iskelesine dön, Tarkan'ın son çıkışıyla Yalıçam'a geç. Tarkan son seferi bitirmeden gelmez. Kurtarılan sayısı burada kesinleşir.
15. Son telsiz — Ramo'yla son konuşma (dala göre).

**Dal farkı (yalnız final)**
Görevler iki dalda aynıdır; fark 12–15'teki sahnelerde ve sondadır.

**Dal A → Son 1: Sessiz kurtuluş**
- Sahte nüsha Ramo'ya verilir. Gerçek belgeler, Atlas, Murat ve oyuncu Tarkan'ın son teknesiyle Yalıçam'a geçer; kafile seferlerle taşınmıştır (yetişebildiği kadarıyla).
- Kemal çıkışa gelmez. Son görüldüğünde koridorlarda bir kapıyı tutuyordu; yer altında kaybolur, kimse ne olduğunu bilmez.
- Bora tekneye alındıysa Yalıçam yolunda ayrılır: "Borçlu kalmam." Kara Bayrak'ın hikâyesi açık kalır.
- Hermes bombalar; sahteyi fark ettiğinde ada ve Mahalle boştur. Dünya hiçbir şey öğrenmez, saklanarak yaşanır.
- **Ramo'nun son repliği** (telsiz, sessizce): "Sahte. Ama iyi sahte." Kısa sessizlik. "İyi yetiştirmişim." Hat kapanır, bir daha açılmaz.

**Dal B → Son 2: Gerçek ve bedel**
- Belgeler Deniz'in telsiziyle yayınlanır. Geri sayımı durdurmak için birinin kontrol odasında kalması gerekir: Atlas kalır. Tesisi bildiği için Kemal de onunla kalır: "Bu kapıları ben kurdum. Ben kapatırım."
- Atlas: "Bu sefer sen önden git, kardeşim." Kardeşini bulduğun yerde kaybedersin. Sağ kalanlar çıkar, açık mücadele başlar.
- **Ramo'nun son repliği** (yayın başlayınca): "Ne yaptığını biliyor musun, evlat?" Cevap beklemeden hattı kapatır. Son metni: "Üç gün sonra Hermes birimi hakkında soruşturma açıldı. Albay Ramo ifade vermeye çağrıldı."

**Kurtarılan sayısı ve son:** Toplam ~60 kişi, 5 sefer, her sefer ~12 kişi ve 1 gün. Kaç seferin yetiştiği, geri sayımda kalan güne bağlıdır. Son ekranı kurtarılan sayısını söyler ve metni ona göre değişir (ör. hemen herkes / yarısı / bir avuç).

**Geri sayım biterse:** Son yine gelir ama seferler durur (Sefer 1 her durumda yapılmıştır). İskele sığınağında bekleyenler kurtulamaz; yalnızca o güne kadar taşınanlar ve son teknedekiler (oyuncu, Murat; Dal A'da Atlas) kurtulur.

### Epilog kartları
Son ekranında, ana sondan sonra kısa kartlar art arda gelir: her önemli NPC için tek cümle, sakin tonda. Koşul çoğunlukla **o kişinin seferinin yetişip yetişmediği**; sefer, oyuncunun sıraladığı listeye göredir (aşağıdaki sefer numaraları Muhtar'ın önerisi).

| NPC | Koşul | Dal A (Sessiz kurtuluş) | Dal B (Gerçek ve bedel) |
|---|---|---|---|
| Atlas | Dala bağlı | "Atlas Yalıçam'da bir balkonda oturuyor. Telsizi hâlâ açık, ama artık kimseye seslenmiyor." | "Atlas'ın adı yayının ilk satırında okundu. Sinyal onun elinde durdu." |
| Murat | Her zaman (oyuncuyla son teknede) | "Murat bir balıkçı teknesinde çalışıyor. Zıpkın atıcısını hâlâ yatağının altında tutuyor." | Aynı, ek: "Yayını dinleyenlere kampı o anlattı." |
| Elif | Her zaman (ilk sefer) | "Elif okula başladı. Saklambaçta onu hâlâ kimse bulamıyor." | Aynı |
| Hatice | Her zaman (ilk sefer) | "Hatice Yalıçam'da yeni bir kamp kurdu. Bu sefer kapısında kilit yok." | Aynı |
| Cemal Amca | Seferi yetişti (öneri: 5) | "Cemal Amca son teknedeydi. 'Umut iyidir,' dedi. 'Bu sefer kaçmadım.'" | Aynı |
| Cemal Amca | Yetişmedi | "Cemal Amca yerini bir çocuğa verdi. İskelede, denize bakarak bekledi." | Aynı |
| Kemal | Her zaman (Ana Merkez'de kalır) | "Kemal yer altında kayboldu. Kimse ne olduğunu bilmiyor; adı hâlâ bir mahkûm listesinde." | "Kemal, Atlas'la kontrol odasında kaldı. Kapıları kuran adam, onları son kez kapattı." |
| Tarkan Kaptan | Her zaman | "Tarkan beş seferin hepsini yaptı. Yalıçam'da balıkçılığa döndü; teknesinin adını değiştirdi." | Aynı |
| Reis Bora | Tekneye alındı (yalnız Dal A) | "Bora Yalıçam yolunda indi. 'Borçlu kalmam,' dedi. Bir gün gelecek." | — |
| Reis Bora | Savaşıldı | "Kara Bayrak iskelede dağıldı. Bora'nın cesedi bulunmadı." | "Kara Bayrak Çamlıbel'de yenildi. Bayrakları yakıldı." |
| Reis Bora | Müttefik (yalnız Dal B) | — | "Bora ve adamları iskeleyi son tekne kalkana kadar tuttu. Bora son teknede değildi, ama kimse öldüğünü görmedi." |
| Deniz | Seferi yetişti (öneri: 5), Dal A'da telsiz kaybedilmedi | "Deniz Atlas'ın kayıtlarını hâlâ saklıyor. Hiçbirini yayınlamadı. Henüz." | "Yayını yapan kişi Deniz'di. Sesi artık her radyoda tanınıyor." |
| Deniz | Dal A'da savaşta telsiz kaybedildi | "Deniz o gece kayboldu. Arşivi onunla gitti." | — |
| Dr. Nevin | Seferi yetişti (öneri: 3) | "Dr. Nevin ilaç çalışmasını gizlice sürdürüyor. İlk deneği kendisi." | "Dr. Nevin belgelerle birlikte mahkemeye çıktı. Hiçbir şeyi inkâr etmedi." |
| Ayşe Nine | Seferi yetişti (öneri: 1) | "Ayşe Nine Yalıçam'da çay ocağı açtı. Atlas'a her gün bir bardak ayırıyor." | Aynı |
| Muhtar Fikret | Seferi yetişti (öneri: 4) | "Fikret listeyi saklıyor. Kurtulamayanların adları en altta, kırmızı kalemle." | Aynı |
| Gülay, Yusuf ve ailesi | Seferi yetişti (öneri: 2) | "Korkuteli ve Panematikos'tan gelenler aynı sokakta oturuyor. Gülay'ın vitrini yine çirkin." | Aynı |
| Hasan Usta | KY-1'de kafileye katıldı ve seferi yetişti (öneri: 3) | "Hasan Usta Yalıçam'ın elektriğini tek başına düzeltti. Kimseye teşekkür ettirmiyor." | Aynı |
| Hasan Usta | KY-1'de trafoda kaldı | "Hasan Usta trafosunda kaldı. O gece kasabanın ışıkları son bir kez yandı." | Aynı |
| B blok mahkûmları | Seferi yetişti (öneri: 4–5) | "B bloktan çıkan on kişi Yalıçam'da ilk kez adlarıyla çağrıldı." | Aynı, ek: "Adları yayında tek tek okundu." |
| Yetişmeyen seferler | Geri sayım bitti | "Son seferi bekleyenler iskeleden denizi izledi. Tarkan'ın feneri sabaha kadar yandı." | Aynı |

Not: Kurtulamayan her kişi için kart kısa ve sakin tutulur, suçlamaz. Kurtarılan toplam sayı en sonda ayrı bir kartta yazar ("60 kişiden 48'i Yalıçam'a ulaştı.").

---

## Kod yapılacakları: tekne ara dönemi

**Hikâye gerekçesi (Faz 1–3):** Tarkan Sessiz Vadi'de yok. Güney iskelesinde yalnızca boş bir bağlama halkası, kırık bir tabela ("Gece Yolcusu") ve çiviyle tutturulmuş bir not var: "Hapishane iskelesine döndüm. Tekne benimle. Kimseyi o adaya bir daha götürmem. — T." Notu okuyan oyuncunun iç sesi: "T. kim? Hapishane nerede?" (Cemal Tarkan'ı ve hapishane iskelesini bilmez, `NPC-sessiz-vadi.md`; ad ilk kez kayıt 6'da, yeri Çamlıbel'de Fikret'ten öğrenilir.) Oyuncu adaya erken gidemez; tekne ve Tarkan Faz 4'te hapishane iskelesinde çıkar.

**Kod listesi (kodu kod tarafı yazar):**
1. Sessiz Vadi güney iskelesindeki Tarkan NPC'si (`CAPT` içindeki kaptan, `game.js` ~861 "15. seviye" konuşması) Faz 1–3'te gizlenir; yerine etkileşimli not (yukarıdaki metin).
2. Tekne tamiri ve ada geçişi (`tutS.boat`, `BOATFIX`, `BOATS`) Faz 4 bayrağı olmadan çalışmaz. Eski kayıtlardaki ilerleme silinmez, saklanır.
3. ANA GÖREV metni (`game.js` ~1337–1339: "Liman'da Tarkan Kaptan'ı bul", "Sessiz Vadi'nin güneyindeki iskele", "Liman iskelesindeki tekne") Faz 1'de parsel zincirine döner: "Korkuteli'ye git" / "Atlas'ın kayıtları".
4. Cemal'in replikleri (`game.js` ~1500–1501: "Liman'dan geçer", "Önce hapishane, sonra Liman'da Tarkan Kaptan") yeni metne: Atlas vadiden çıktı, yol şehirden ve Korkuteli'den geçiyor. Cemal Tarkan'ı ve hapishaneyi anmaz.
5. Hatice'nin repliği (`game.js` ~1497: "Liman'a gitmeden önce hazırlığını yap") yeni metne: "Yola çıkmadan önce hazırlığını yap."
6. Radyo (`game.js` ~1315, gün 7 "Liman" yayını) "Liman" adı kalabilir (balıkçı barınağı) ama tekneye işaret etmemeli; gözden geçirilir.
7. Hapishane ve Burgaz (`prison.js`, `isle.js`) Faz 4'e kadar kilitli; kapıda kısa gerekçe: "Kapı içeriden zincirli."
8. Faz 4'te: Tarkan ve tekne hapishane iskelesine taşınır; seviye 15 ve mevcut tamir listesi korunur; tamir +1 gün; tahliye paneli ve sefer göstergesi.
9. Admin Test sekmesine her madde için test satırı.

---

## Açık sorular
Yok. (Hikâye dışındaki 6 bölge — Yeşilköy, Sarnıç, Belediye, Yaban Tepe, Değirmendere, Sarıkaya — kapalı kalır, yan içerik için saklanır; Kıyı Köyü'nün yeri Burgaz adası.)

## Güncellenmesi gereken eski metinler
- `.md` taslakları (sinopsis, harita, NPC, giriş) kararlara göre güncellendi.
- Kod v0.2.102'de düzeltildi: Hatice/Ali "Kara Bayrak" replikleri, Atlas notunda "kardeşim".
- Kodda kalanlar: "Kod yapılacakları: tekne ara dönemi" listesi. Ana görev ipucu "Atlas Ana Merkez'den yayın yapıyor" (Cemal adımı) da değişir: Atlas Ana Merkez'e henüz ulaşmadı, yayınlar yoldan.
