# NPC karakter kartları: Sessiz Vadi

Çalışma notu, oyunun parçası değil. Her NPC için hikâye rolü, oyundaki işlevi ve görev bağlantısı tek yerde. Yeni NPC eklerken en alttaki boş kartı kopyala.

## Görev zinciri özeti
```
Nöbetçi Orhan (u4) -> Hurdacı Sabri (u1) -> Yaralı Kazım (u0, pusu temizle) -> Nuray (u2) -> Usta Remzi (u3, köprü listesi)
```
Kilit mantığı: Sabri, Orhan bitmeden; Kazım, Sabri bitmeden; Nuray, Kazım bitmeden görev vermez. Remzi zincire bağlı değil. Zincir köprüyü açmaz; köprü ayrı malzeme ister.
Ödüller (hazır köprü malzemesi): Orhan 15 kalas + 15 çivi (+15 mermi) · Sabri 10 çelik + 15 çivi + 20 taş (+dişli, bakır tel) · Kazım 20 kalas + 10 kontrplak + 20 taş (+2 bakır tel, 5 bandaj) · Nuray 20 kalas + 20 kontrplak + 10 çelik + 20 taş (+okul çantası).

---

## NÖBETÇİ ORHAN
- **Yer:** Nöbetçi Kampı (34,90), kulenin yanı. Görünüm: `ali` tipi.
- **Hikâye rolü:** Nehir kıyısını gözetleyen kamp nöbetçisi. Zombilerin suya dalıp gittiğini ilk o fark etti.
- **Kişilik / ses:** Gergin ama dost. İlk söz: "Dur, dur! Silahı indir, ateş etmeyeceğiz."
- **Motivasyon:** Telsizi çalıştırıp kampı uyarabilmek. Pili bitti, fener yok.
- **Oyundaki işlevi:** Zincirin ilk görevi "Nöbetçi Malzemesi": 3 pil + 4 konserve.
- **Ödül:** 15 mermi, 15 kalas, 15 çivi.
- **Sonraki halka:** Hurdacı Sabri'ye selam söyler ("telsiz parçalarını o satar").
- **Teknik:** `mapov.js` u[4]. Nöbetçi Kampı artık barışçıl (yalnızca vurulursa saldırır).

## HURDACI SABRİ
- **Yer:** Hurdacı Kampı (82,84). Görünüm: `ali` tipi.
- **Hikâye rolü:** Şehirden çıkan her şeyi alan takasçı. Nöbetçilerle iyi geçinir.
- **Kişilik / ses:** İşine bakan, pazarlıkçı. "Hurdacı derler bana."
- **Motivasyon:** Bir makine yapıyor, parça lazım.
- **Oyundaki işlevi:** "Hurda Malzemesi": 8 demir + 2 bozuk telefon. Orhan bitmeden vermez.
- **Ödül:** dişli, bakır tel, 10 çelik, 15 çivi, 20 taş.
- **Sonraki halka:** Doğuda yaralı yatan Kazım'ı gösterir.
- **Teknik:** u[1]. `req:"u4"`.

## YARALI KAZIM
- **Yer:** Haydut Pususu yanı (101,92). Görünüm: `cem` tipi.
- **Hikâye rolü:** Haydutların soyduğu yolcu. Pusudaki silahı (alev atar) görmüş.
- **Kişilik / ses:** Zayıf, yorgun, minnettar. "Burada… burada biraz dinleniyorum. Bacağım…"
- **Motivasyon:** Pusunun temizlenmesi, eşyalarını geri almak.
- **Oyundaki işlevi:** "Pusuyu Temizle": 4 haydutu öldür. Sabri bitmeden vermez.
- **Ödül:** 2 bakır tel, 5 bandaj, 20 kalas, 10 kontrplak, 20 taş.
- **Sonraki halka:** Eski köprü planından söz eder, Nuray'ın yanında köprü ustası olduğunu söyler.
- **Teknik:** u[0]. `t:"clear"`, `cid:0` (pusu), `req:"u1"`.

## NURAY
- **Yer:** Hayatta Kalanlar Kampı (110,118). Görünüm: `hat` tipi.
- **Hikâye rolü:** Kampın sözcüsü, çocuklara bakıyor. Nehrin bu yakasında kalan topluluğun sesi.
- **Kişilik / ses:** Sıcak ama kaygılı. "Biz hayatta kalanlarız… geceleri yine çok ses duyuyoruz."
- **Motivasyon:** Çocuklar için kıyafet, kampın güvenliği.
- **Oyundaki işlevi:** "Çocuklara Kıyafet": 8 kumaş. Kazım bitmeden vermez. İlk konuşmada şehir ve köprü için Usta Remzi'yi gösterir.
- **Ödül:** okul çantası, 20 kalas, 20 kontrplak, 10 çelik, 20 taş.
- **Sonraki halka:** Usta Remzi'ye yönlendirir.
- **Teknik:** u[2]. `req:"u0"`.

## USTA REMZİ
- **Yer:** Hayatta Kalanlar Kampı (106,114). Görünüm: `cem` tipi.
- **Hikâye rolü:** Köprüyü eskiden yürümüş, köprü işinden anlayan usta.
- **Kişilik / ses:** Sakin, titiz. "Yarım iş olmaz."
- **Motivasyon:** Köprünün sağlam yapılması, selde gitmemesi.
- **Oyundaki işlevi:** Görev vermez. Köprü listesini söyler: 100 kalas, 100 kontrplak, 50 çivi, 150 taş, 20 çelik. Zanaat ipuçları verir (kalas odundan, kontrplak kalas+kumaştan, çelik demirden). Sonraki konuşmalarda eksik listeyi söyler.
- **Zincirle ilişki:** Bağlı değil. Köprü 5 bölümde yapılır: her bölüm için 20 kalas, 20 kontrplak, 10 çivi, 30 taş, 4 çelik. Köprü başındaki "KÖPRÜ İNŞAATI" panelinden bırakılır; bölümün malzemesi tamamlanınca inşaat başlar ve 1 oyun günü sürer, sonra sıradaki bölüm. 5. bölüm bitince köprü açılır.
- **Teknik:** u[3]. `{brg:1}`; `brgTalk` ve `brgPanel` (game.js).

---

## Hatice'nin kampı (sabit, kodla kurulur; (60,102))
Hatice, Cemal Amca, Zeynep, Ali, Murat, Elif. Konuşmaları `campTalk`, `aliTalk`, `zeyTalk` içinde. Burada kart tutulmadı; Elif/Atlas hikâyesi `HIKAYE-*.md` dosyalarında.

## HATİCE HANIM
- **Rol:** Murat ve Elif'in annesi, kampın sözcüsü. Elif'i bulana minnettar; Atlas hakkında bildiğini anlatır. Tahliyede Elif'le birlikte ilk seferdedir.
- **İşlev:** Elif görevi bitişi, harita parçası, Ali/Zeynep/Cemal'e yönlendirme.

## MURAT
- **Rol:** Kampın genç nöbetçisi, Elif'in ağabeyi. Kendi silahı Zıpkın Atıcı (arbalet benzeri). Oyuncuyu yönlendirir, mızrak verir, savaşta destek olur. Elif bulununca kendi zıpkın atıcısının yedeğini (eşini) oyuncuya verir.
- **İşlev:** Ortam yoldaşı, nehre girmez (suya girerse oyuncunun yanına geçer).
- **Parsellerdeki yeri:** Sessiz Vadi'de ayrılır, kampta kalır ("Ben kampı bırakamam."); ayrılırken kamp telsizini verir (kanal 3). Kurt Deresi'ndeki seçim gecesi oyuncunun çağrısıyla kampı kafile olarak yola çıkarır. Çamlıbel'de Hatice'nin kampıyla, kafileyle döner; son günlerde (Çamlıbel, Hapishane, Burgaz) oyuncunun yanında savaşır. Tahliye listesine girmez; hep oyuncuyla son teknededir, oyuncu kurtulduğu için o da kurtulur (bkz. `HIKAYE-parseller.md`).

## CEMAL AMCA
- **Yer:** Hatice'nin kampı. Görünüm: yaşlı erkek.
- **Hikâye rolü:** Kampın en yaşlısı, ayağı kırık, kamptan ayrılamıyor. Vadinin dışını bilen tek kişi.
- **Kişilik / ses:** Ağırbaşlı, gerçekçi. "Umut iyidir, ama gerçeklerden kaçma."
- **Motivasyon:** Oyuncuyu doğru yöne yönlendirip boşuna ölmesini engellemek.
- **Oyundaki işlevi:** Hatice'yle konuşulduktan sonra bilgi verir: Atlas köprüden şehre geçmiş, oradan batıya, Korkuteli yoluna gitmiş. Ana Merkez'in yeri hakkında yalnızca söylenti bilir ("denize doğru bir yer derler"). Tarkan'ı ve hapishane iskelesini bilmez.
- **Ödül:** 30 XP ve "Önemli ipucu: Atlas'ın izi şehirde, sonra Korkuteli".
- **Sonraki halka:** Köprü ve şehir (belediye telsiz odası, Atlas'ın 1. kaydı), sonra Korkuteli.
- **Teknik:** `campTalk` (id `cemal`), `tutS.cem`. Hatice ile konuşulmadan konuşmaz (`tutS.cmp`).

## ZEYNEP
- **Yer:** Hatice'nin kampı. Görünüm: genç kadın, kolu yaralı.
- **Hikâye rolü:** Kampın yardıma ihtiyacı olan gençlerinden. Geceleri çocukların uyuyamadığını söyler.
- **Kişilik / ses:** Yorgun, korkak ama çalışkan. "Kolum hâlâ ağrıyor ama… yaşıyoruz, değil mi?"
- **Motivasyon:** Kampın günlük ihtiyaçlarını karşılamak.
- **Oyundaki işlevi:** Günlük küçük işler: bir eşya iste, teslimde ödül ve XP verir. Günde bir iş; yapamazsan ("başka iş var mı?") günde bir kez değiştirilebilir.
- **Ödül:** işe göre eşya + XP.
- **Sonraki halka:** Yok, tekrarlanan yan görev.
- **Teknik:** `zeyTalk`, `ZQ` listesi; `tutS.zq`, `tutS.zqD`, `tutS.zsD`.

## ALİ
- **Yer:** Hatice'nin kampı. Görünüm: çocuk.
- **Hikâye rolü:** Kampın küçük takasçısı, "abim öğretti" der; abisini rol model alıyor.
- **Kişilik / ses:** Cesur ve çocuksu. "Ben büyüyünce asker olacağım!"
- **Motivasyon:** Büyümek, kampa yararlı olmak.
- **Oyundaki işlevi:** Takas: her takas günde 3 kez, stok her sabah yenilenir. Hatice'yle konuşmadan takas yapmaz.
- **Ödül:** Takas tablosundaki eşyalar.
- **Sonraki halka:** Yok.
- **Teknik:** `aliTalk`, `openTrade`, `TRADE`; Hatice'yle konuşma şartı `tutS.cmp`.

## ELİF (8 yaş)
- **Yer:** Başta saklanıyor (kampın batısındaki harabe bahçe, ağaç dibi). Bulununca Hatice'nin yanında.
- **Hikâye rolü:** Hatice'nin son kızı, Murat'ın kız kardeşi. Üç gün önce kayboldu, saklambaç oynuyor sanıyor.
- **Kişilik / ses:** Küçük, çok iyi saklanır. Kırmızı tokası ilk ipucu.
- **Motivasyon:** Ailesine dönmek, korktuğu için saklanıyor.
- **Oyundaki işlevi:** Elif görevinin hedefi. Bulunca eve getirilir; Hatice 150 XP, konserve, bandaj verir; Murat kendi zıpkın atıcısının yedeğini verir.
- **Sonraki halka:** Hatice'nin Atlas hakkındaki bilgisi.
- **Teknik:** `elifPlace`, `ELF`, `tutS.elf` (0-3), `FPR` ayak izleri. Saklandığı yer artık nehrin güneyinde, kampın güneyinde.

(Diğer parsellerin NPC'leri: `NPC-parseller.md`. Atlas, oyuncu, Ramo, Kurt-1, Kemal, Tarkan Kaptan: `NPC-ana-karakterler.md`.)

---

## Boş kart (kopyala)
```
## AD
- Yer: <kamp, koordinat>. Görünüm: <cem|ali|hat|zey>
- Hikâye rolü:
- Kişilik / ses (örnek cümle):
- Motivasyon:
- Oyundaki işlevi (görev, takas, bilgi):
- Ödül:
- Sonraki halka:
- Teknik: <mapov.js u[n], req/lock, özel alanlar>
```
