Not (2026-12-23, v0.2.200): 1.1, 1.2, 1.4, 1.5 (metin), 1.7, 1.8, 1.9, 1.10, 1.11 ve 2. bölümün çoğu Godot sürümüne işlendi. Görünüm (3.7) ve "Açık uçlar" işlenmedi.

# Mahalle Z — Oyun içi diyalog incelemesi (Sessiz Vadi, Korkuteli, Panematikos, Fabrika)

Kaynaklar: `HIKAYE-kararlar.md` (geçerli olan bu), `HIKAYE-parseller.md`, `HIKAYE-sinopsis.md`, `HIKAYE-hatiralar.md`, `HIKAYE-giris.md`, `NPC-*.md`.
İncelenen kod: `game.js` (giriş, Murat/Elif, kamp konuşmaları, radyo, `mainQ`, `REC`, `korkuFin`/`panFin`, tekne notu, meslek görevi), `mapov.js` (6, 7, 3, 2), `region.js` (kamp NPC'leri). Kod değiştirilmedi.
Satır numaraları yaklaşık. "Öneri" satırları olduğu gibi yapıştırılabilir.

---

## 1. Belgelerle çelişenler (önce bunlar)

**1.1 İlk radyo yayını Atlas'ı Ana Merkez'de, güvende gösteriyor** — `game.js` ~2197–2199 `atlasScene`
> "…kşşt… burası Ana Merkez… sağ kalan varsa…" / "…adım Atlas. Burada güvendeyiz. Yiyecek ve ilaç var…"
> İç ses: "Kardeşim… yaşıyor! Ana Merkez'e ulaşmalıyım." Banner: "Yeni hedef: Ana Merkez … Cemal Amca yolu biliyor."

Sorun: Kararlara göre Atlas hep bir adım önde ve Ana Merkez'e ancak finalde ulaşılıyor. Yayınlar uyarı yayını, "güvendeyiz" yayını değil. Kayıt 1 de "Ana Merkez burada değil, bir adada" diyerek bu yayınla çelişiyor. Cemal yalnızca söylenti biliyor, "yolu biliyor" değil.
Öneri:
- `'“…kşşt… adım Atlas… sağ kalan varsa beni dinlesin… kşşt…”'`
- `'“…yoldayım. Geçtiğim yere bir iz bırakıyorum…”'`
- `'“…telsizinizi açık tutun. İki günde bir yayındayım. Kşşt…”'`
- İç ses: `'Kardeşim… yaşıyor! İzini bulmalıyım.'`
- Banner: `'Yeni hedef: Atlas’ın izi','Hatice’nin kampındaki Cemal Amca nereye gittiğini biliyor olabilir.'`

**1.2 Ana görev ipucu hâlâ "Atlas Ana Merkez'den yayın yapıyor" diyor** — `game.js` ~1336 `mainQ`
> "Atlas Ana Merkez'den yayın yapıyor. Hatice'nin kampındaki yaşlı adam oraya giden yolu biliyor."

Sorun: `HIKAYE-parseller.md` "Güncellenmesi gereken eski metinler" bölümünde bu metnin değişmesi açıkça isteniyor.
Öneri: `h:'Atlas yolda, ardında iz bırakıyor. Hatice’nin kampındaki Cemal Amca nereye gittiğini biliyor.'`

**1.3 Hatice hâlâ "Liman" diyor** — `game.js` ~1521
> "Dikkat et evladım. Liman'a gitmeden önce hazırlığını yap."

Sorun: Kararlarda (v0.2.114) "Hatice/Cemal repliklerinden Liman ve Tarkan çıktı" yazıyor. Admin Test maddesi `tk3` de bunu doğrulanmış sayıyor, yani test maddesi yanlış.
Öneri: `'Dikkat et evladım. Yola çıkmadan önce hazırlığını yap. Ali’yle takas yapabilirsin, Zeynep’in de işleri var.'`

**1.4 Deniz oyuncunun Atlas'ın kardeşi olduğunu baştan biliyor** — `mapov.js` 97 (Deniz `ln`) ve `game.js` ~1474 `REC[4]`
> Selam: "Yaklaşma! ...Ha, sensin. Atlas'ın kardeşi."
> Bandın sonu: "Bunu kırk kere dinledim. Senin için olduğunu bilmiyordum."

Sorun: İki replik birbirini yalanlıyor. Sahnenin etkisi Deniz'in bilmemesine dayanıyor.
Öneri (selam): `"Yaklaşma! ...Tamam, silahın yok. Bora seni içeri aldıysa konuşuruz.|Bacadaki telsiz benim. Atlas diye birinin bütün yayınlarını kaydediyorum.|Bu adam ya deli ya da buradaki tek dürüst kişi."`

**1.5 Meslek görevi, oyuncuyu vadide yaşamış biri gibi konuşturuyor** — `game.js` ~2091–2096 `JOBX.say`, ~1337 `mainQ`
> "Eski istasyonumun dolabı… Yangın baltam hâlâ orada olmalı." / "Tarladaki sandığımda tohumlarım vardı." / görev ipucu: "Hapishane öncesi ekipmanını al."

Sorun: Oyuncu helikopterle gelen bir ajan, meslek yalnızca kılıf (sinopsis, giriş). Ayrıca Faz 1'de "Hapishane" adı geçiyor; Hapishane Faz 4'e kadar kapalı ve oyuncu orayı daha bilmiyor. Kodla ilgili bir not (hata avcısı için): `neighborKey()` `MAPOFF`'u elemiyor. Bu yüzden 📦 kapalı bir bölgeye (ör. 10) ya da henüz açılmamış Fabrika'ya düşebilir.
Öneri (örnek, her meslek için aynı kalıp):
- itf: `'Kılıfım itfaiyeci. Vadideki eski istasyonda bir yangın baltası kalmış olmalı.'`
- dok: `'Kılıfım doktor. Bir kliniğin çantası işime yarar.'`
- ipucu: `'Haritada 📦 ile işaretli bölgeye git. Kılıfına uygun ekipmanı al.'`

**1.6 Tarkan'ın notu "Tekne benimle" diyor ama tekne iskelede duruyor** — `game.js` ~863, `region.js` 68 (`BOATS` FAZ4'ten bağımsız ekleniyor)
> "Hapishane iskelesine döndüm. Tekne benimle." (not, tekneye dokununca okunuyor)

Sorun: Oyuncu notu teknenin üstünde okuyor, yani tekne yerinde.
Öneri (metinle çözüm): `'Çiviyle tutturulmuş bir not: “Bu tekne artık yüzmez. Ben ötekiyle hapishane iskelesine döndüm. Kimseyi o adaya bir daha götürmem. — T.”'`
(Ya da kodda Faz 1–3'te tekne hiç konmaz, not bağlama halkasına konur. Bu kod tarafının işi.)

**1.7 Elif "uçaktan düşen büyük adam" cümlesini hiç söylemiyor; bulunduktan sonraki replikleri olayla çelişiyor** — `game.js` ~614 `mxTalk`
> "Abim beni buldu… Sen de beni buldun." / "Artık ağaca saklanmıyorum."

Sorun: Kararlar ve sinopsis Elif'in Atlas'ı gördüğünü söylemesini ana bağ sayıyor ("Elif'in 'uçaktan düşen büyük adam' cümlesi doğru"). Oyunda bu cümleyi yalnızca Murat ve Hatice ikinci elden söylüyor. Elif'i Murat değil oyuncu buldu. v0.2.110'dan beri Elif ağaçta değil, enkazda saklanıyor.
Öneri (`tutS.elf===3` listesi): `['Büyük bir adam vardı. Uçaktan düşen.','Abim aradı, sen buldun.','Artık enkaza gitmiyorum. Ama hâlâ bakıyorum.']`

**1.8 Elif'in nereye gittiği üç farklı yönde anlatılıyor** — `game.js` ~556 (Murat'ın toka ipucu), ~1515 (Hatice), ~1332 (`mainQ`)
> Oyuncu: "Küçük ayak izleri de var. Kuzeye gidiyorlar." / Hatice: "Kampın batısı… yerde izlerine bak." / mainQ: "…uçak enkazına çıkıyor."

Sorun: Elif enkazda saklanıyor. Kuzey de batı da yanlış yönlendiriyor. `NPC-sessiz-vadi.md` Elif kartı da eski yeri yazıyor (aşağıda, Belgeler).
Öneri:
- Toka sahnesi, oyuncu: `'Küçük ayak izleri. Taze değil.'` Murat: `'Buradan geçmiş demek. Önce kampa, annem nerede aradıklarını bilir.'`
- Hatice: `'Önce Elif’i bul evladım. İzleri uçak enkazına doğru gidiyor.'`

**1.9 Hasan ve Gülay, Atlas'ı hiç görmemiş gibi konuşuyor; kayıt 4'te ise Atlas onları adlarıyla sayıyor** — `mapov.js` 59 (Hasan, kayıt), `game.js` ~1474 `REC[4]`
> Hasan: "Trafo odasında eski bir kayıt cihazı buldum. Üstünde 'ATLAS' yazıyor. Bunu senin için sakladım, çocuğum."
> REC 4: "Gülay, eczacı. Hasan, trafo."
> Nevin (kayıt 3): "Üstünde senin adın yazıyor."

Sorun: Atlas, Hasan'la yüz yüze görüşmüş olmalı. Hasan oyuncunun kim olduğunu bilmeden "senin için sakladım" diyor. Kayıt cihazının üstünde Korkuteli'de "ATLAS", Panematikos'ta oyuncunun adı yazıyor.
Öneri (Hasan): `a:"Kardeşin buradan geçti, trafoda bir gece kaldı. Bunu bıraktı: “Peşimden gelen olursa ver.” Dinlemek ister misin?"`
Öneri (Gülay `ln` ek satırı, isteğe bağlı): `"Senden önce biri daha geçti. İlaç sormadı, adımı sordu."`

**1.10 Trafoyu açmak da kapatmak da "şalteri indirmek"** — `mapov.js` 58, `game.js` ~1485 `korkuFin`
> Görev: "Şalteri indirince ses çıkar…" / Sahne: "HASAN şalteri indirir: “Yeter. Kablo yorulur.” Her yer yeniden kararır."

Öneri (görev): `a:"Şalteri kaldırınca ses çıkar, ses de ne varsa çeker. Üç dalga bekle. Ben şalterdeyim, sen kapıyı tut."`

**1.11 Kayıt 4'te ipucunun yarısı eksik** — `game.js` ~1474 `REC[4].t[2]`
> "…Yerin altı nefes alıyor, kardeşim." (Belgede devamı: "Izgaraların baktığı yere git.")

Sorun: İpucu zincirinde bu cümle Burgaz görevi 5'in ("Havalandırmalar") dayanağı.
Öneri: `'“Adanın bahçelerinde demir ızgaralar var. Hepsi aynı yöne, tepeye bakıyor. Yerin altı nefes alıyor, kardeşim. Izgaraların baktığı yere git.”'`

**1.12 Murat kampta sopayla duruyor** — `region.js` 63 `mk('murat',…,'sopa')`
Sorun: Kararlara göre Murat'ın silahı Zıpkın Atıcı ve "Sopa/balta geçen yerler buna göre düzelir". Pusu sahnesinde (`game.js` 541) zaten `zipkinAtici` taşıyor.
Öneri: kamp NPC'sinin aracı `'zipkinAtici'` olsun (kod işi).

---

## 2. Bilgi akışı hataları

**2.1 Oyuncu, radyoyu duymadan "sesini duydum" diyor** — `game.js` ~1520 (Hatice, "Bilmiyorum…" dalı sonrası iç ses)
> "Atlas… sesini duyduğumda içim titredi. Onu bulmalıyım."
Öneri: `'Atlas… yayın yapıyormuş. Demek yaşıyor. Onu bulmalıyım.'`

**2.2 Hatice "Onu tanıyor musun?" diye soruyor ama oyuncu kardeşini zaten Murat'a söyledi** — `game.js` ~1518–1520
Sorun: Oyuncu Murat'a "Kardeşim Atlas bu vadide kayboldu" dedi, Hatice de "Atlas için ne biliyorsam anlatırım" dedi. "Bilmiyorum…" seçeneğinin anlamı kalmıyor.
Öneri: soru `'Murat’a kardeşin dedin. Doğru mu?'`; seçenekler `'Doğru, o benim kardeşim.'` / `'Bunu konuşmayalım.'`; ikinci dalın ilk satırı `'Anlıyorum… Kimse kimseye güvenmiyor artık.'`

**2.3 Hatice, kayıt 1'den önce "Ana Merkez" adını kullanıyor** — `game.js` ~1520
> "Ana Merkez'e ulaşmadan onlara yakalanma."
Sorun: 1.1 düzeltilince oyuncu bu adı ilk kez kayıt 1'de duyacak.
Öneri: `'(fısıldar) Kara Bayrak da o yayını dinliyor. Eski fabrikayı üs yapmışlar. Atlas’a ulaşmadan onlara yakalanma.'`

**2.4 Cemal'in replikleri** — `game.js` ~1524
> "Hatice'yle konuştun mu?" (Cemal zaten ancak Hatice'yle konuşulunca açılıyor) / "Atlas gibi bir genç buradan geçmişti…" (bir önceki satırda "Atlas vadiden çıktı" diye kesin konuşmuştu)
Sorun: Kart, Cemal'in Korkuteli'yi anmasını istiyor; kodda Korkuteli geçmiyor.
Öneri:
- `'Hatice anlattı mı? İyi kadındır. Ama çok umut besler…'`
- `'Dinle evlat. Atlas vadiden çıktı, nehrin karşısındaki şehre. Oradan doğu yolu, Korkuteli.'`
- `'Önce köprüyü onar, şehirde telsiz odasına bak. Umut iyidir, ama gerçeklerden kaçma.'`

**2.5 Dr. Nevin, kapı açılmadan "Bahçe kapısını kim açtı?" diyor** — `mapov.js` 83
Sorun: Nevin köyde duruyor, anahtardan önce de konuşulabiliyor.
Öneri: `"Sen kimsin? Seni Yusuf mu gönderdi?|Ben burada doktordum. Şimdi bir şeyin bekçisiyim.|Biz tedavi ettiğimizi sanıyorduk."`

**2.6 Reis Bora teklifini ilk cümlede yapıyor** — `mapov.js` 102
> "Ana Merkez'i ben de arıyorum. Belgeler, ilaçlar. Bunu paylaşabiliriz."
Sorun: Belgede teklif, sınavlardan sonra gelen görev 10. Gece saldırısının `ok` satırı da aynı teklifi tekrarlıyor.
Öneri (3. satır): `"Burada herkes bir şey arıyor. Önce işe yarar mısın, onu göreyim."`

**2.7 Bayatlamış "Yakında" ve olmayan eşya** — `game.js` ~1329 `mainQ` (Korkuteli tamam)
> "Kablo haritası Panematikos'a gidiyor. (Hikâye burada devam edecek: Panematikos yakında.)"
Sorun: Panematikos açık. Kablo haritası diye bir eşya verilmiyor.
Öneri: `{t:'Korkuteli tamam',h:'Hat kuzeye, Panematikos’a gidiyor. Kuzey yolu açık: Panematikos.'}`

**2.8 Fabrika'ya neden gidildiği oyunda söylenmiyor** — `game.js` ~1474 `REC[3].k`, ~1328 `mainQ`
> "Yol Fabrika'dan geçiyor."
Sorun: Belgede Fabrika'yı "Kara Bayrak baskını" ve düşen harita açıyor; bu görev kodda yok. Oyuncu Kara Bayrak'ın üssüne gerekçesiz gidiyor.
Öneri (`REC[3].k`): `'Atlas’ın kayıtları 3/9. Hastalar geceleri Burgaz’a götürülmüş: B-7. Kara Bayrak da bu kodu arıyor; izleri batıdaki Fabrika’ya çıkıyor.'`

**2.9 Panematikos ana görevi, gerekmeyen bir görevi şart koşuyor** — `game.js` ~1328
Sorun: Panel `u0.3`'ü (Yusuf, "Çocuklara battaniye") bekliyor, ama Nevin'in zinciri `u0.2`'de (bahçe kapısı) açılıyor. İpucu metni battaniyeden söz etmiyor.
Öneri: kontrol `u0.2` olsun (kod işi) ya da ipucu `'…kuyuyu aç, bahçe kapısının anahtarını bul, çocuklara battaniye getir.'` olsun.

**2.10 "Arşiv" yeri tutarsız** — `mapov.js` 84–89
> "Revirin dolapları köye dağılmış." / "Hasta dosyaları köye dağılmış." / "Arşivi açınca alarm çalacak." / "Arşiv odasında bir kayıt cihazı var."
Sorun: Dosyalar köydeki raflardan toplanıyor, ardından "arşivi açınca" alarm çalıyor. "Köye dağılmış" iki kez arka arkaya geliyor ve gerekçesi yok.
Öneri:
- İlaç dolabı: `a:"Kaçarken herkes revirden bir şey kaptı. Dolapların üçü köyde kaldı. Üç kutu getir."`
- Arşiv: `a:"Dosyaları da köylüler saklamış, yakacak diye. Beş dosya bul. Kayıtta bir şey saklıyorlar."`
- Kaçış: `a:"Dosyaları arşiv odasına geri koyunca kapı kilitlenir, alarm çalar. Üç dalga gelir. Ben kapıdayım, sen dayan."`

**2.11 Kayıt görevlerinden sonra NPC "yabancı" diyor** — `game.js` ~1491 (`Q.done` yoksa varsayılan)
> "Sağ ol, yabancı. Yolun açık olsun."
Sorun: Hasan, Dr. Nevin ve Deniz'in kayıt görevlerinde `done` yok. Kaydı verdikten sonra hepsi bu cümleyi söylüyor.
Öneri (`done` alanları):
- Hasan: `"Hat kuzeye iniyor, Panematikos’a. Kablo yalan söylemez."`
- Nevin: `"Kayıt sende. Ben kalıyorum; birilerinin bu adları hatırlaması lazım."`
- Deniz: `"Son yayın Kurt Deresi’nden geldi. Yenisi gelince seni ilk ben çağırırım."` (belgedeki Faz 2 kapanış repliği)

**2.12 Görev metni ile belge arasındaki istek/ödül farkları** (bilgi için; tasarım sadeleştirmesi olabilir)
- Gülay "İlaç listesi": belgede bandaj + alkol, kodda 4 bandaj + 3 su.
- Hasan "Sigortalar": belgede 4 kutuyu bul, kodda 4 demir + 4 bakır getir. Ödüldeki kablo haritası ve el feneri yok.
- Bora sınavları: belgede depo sonra yakıt, kodda yakıt sonra depo. Belgede "tanker kamyondan yakıt boşalt", kodda "Tanker kamyon boş, yakıt getir".

---

## 3. Karakter sesi sorunları

**3.1 "Evlat" Ramo'nun imzası, ama başkaları da kullanıyor** — `game.js` ~1522, ~1524 (Cemal, kamp varsayılanı)
Sorun: Kurt Deresi'ndeki "Evlat. Seni duyuyorum." sahnesi, bu kelimenin yalnızca Ramo'ya ait olmasına dayanıyor. Hatice ve Remzi'nin "evladım" demesi sorun değil.
Öneri: Cemal'de `'Dinle.'`, kamp varsayılanında `'Önce Hatice Hanım’la konuş. O bizim sözcümüz.'`

**3.2 Hatice, Atlas'ın adını takma ad gibi anlatıyor** — `game.js` ~1518
> "Atlas diyor kendine."
Sorun: Kararlara göre "Atlas" gerçek adı.
Öneri: `'Telsizi dinliyor musun? Bir genç her iki günde bir yayın yapıyor. Adı Atlas. Devlet göndermiş, öyle diyor.'`

**3.3 Gülay "kuru şakalı" kartından çıkıyor** — `mapov.js` 52
> "Karanlıktan korkmayan biri çıkardı bu işi. Alt mahallenin yaşlıları sana dua ediyor."
Öneri: `ok:"Alt mahalle seni sordu. Yaşlılar dua ediyor; ben fenerin pilini sayıyorum."`

**3.4 Dr. Nevin'de melodram ve "siz"** — `mapov.js` 84
> "çünkü ilaçsız bir revir mezardır" / lock: "Önce kapıyı açın, sonra konuşuruz."
Öneri: `a:"…Üç kutu getirirsen sana yardım ederim."`; lock: `"Önce bahçe kapısını aç, sonra konuşuruz."`

**3.5 Hasan Usta'nın "çocuğum"u** — `mapov.js` 59. Kart huysuz ve teknik bir ses istiyor. 1.9'daki öneri bu kelimeyi zaten kaldırıyor.

**3.6 Yusuf'un ilk cümlesi sahneye uymuyor** — `mapov.js` 77
> "Dur! Kapıyı kapat."
Sorun: Oyuncu dışarıda duruyor, kapatacağı bir kapı yok.
Öneri: `"Dur! Orada kal. Gece kimseye kapı açmıyoruz. Sana da.|Çocuklar içeride. Bir yabancı iyi haber getirmez.|Ama senin yürüyüşün başka. Kovalayan yok mu arkanda?"`

**3.7 Görünüm kartlarla uyuşmuyor** (ses değil, ama kimlik): Gülay ve Dr. Nevin `zey` (kartta `hat`), Hasan `ali` (kartta `cem`), Yusuf `cem` (kartta `ali`). Deniz, Gülay ve Nevin üçü de aynı tipte, bu yüzden yan yana karışıyorlar.

---

## 4. Tekrar eden ve yapay kalıplar

- **"Sağ ol":** `mapov.js`'de 5, `game.js`'de 3 kez geçiyor. Gülay iki satır üst üste söylüyor ("Sağ ol, gerçekten." / "Eczane yeniden benim. Sağ ol."). Öneri: Gülay `done:"Eczane yeniden benim. Raflar boş ama benim."`; Salih `done:"Barikat ayakta. Gece rahat uyuyorum."`; Yusuf `done:"Kuyu açık. Çocuklar sudan korkmuyor artık."`
- **Dalga görevleri birebir aynı:** Hasan ve Nevin'de `b:"Hazır mısın? Başlayınca dönüş yok."`, üçünde de `r:"Dayan! Hepsini temizle."`. Öneri: Hasan `b:"Şalter elimde. Kapıyı tutabilecek misin?"`, Nevin `b:"Alarm başlayınca kapı kilitlenir. Hazır mısın?"`, Bora `b:"Adamlarım yerinde. Sen de yerini al."`; `r` için Hasan `"Kapıyı bırakma!"`, Nevin `"Koridoru tut!"`, Bora `"Avluyu tut!"`.
- **"Nefes":** Hasan "Kasaba nefes aldı", Gülay "Alt mahalle yeniden nefes alıyor", Bora'nın fabrikası ve kayıt 4 "Yerin altı nefes alıyor". Kayıt 4'teki ipucu ve H4 ("nefes alıyor" tetiği) bu kelimeye dayandığı için öncekiler etkisini azaltıyor. Öneri: Hasan `ok:"Başardık! Duydun mu? Kasaba uyandı."`, Gülay `done:"Alt mahallede yine fener yanıyor."`
- **"Kapı açıyorum":** Yusuf "Sana kapı açıyorum." ve Bora "Sana kapıyı açıyorum." Öneri (Bora): `ok:"Depoyu temizledin. Artık içeridesin."`
- **"Borç":** Hatice "Bunun borcunu ömrümce ödeyemem", Murat "borcum büyük" ve "Sana borcum var". Öneri (Murat, `elf===3` listesi): `'Elif’i sen buldun. Bunu unutmam.'`
- **"…al, işine yarar":** Salih ("Al şunu, işine yarar.") ile Zeynep ("Bunları al, işine yarar.") aynı kalıbı kullanıyor. Öneri (Salih): `ok:"Sağlam oldu. Artık geceleri yola bakmayı bırakabilirim. Şunlar senin."`
- **Murat'ın "Zıpkınımı unutma":** Zıpkın atıcısını verdikten sonra geliyor, kafa karıştırıyor. Öneri: `'Yedek zıpkın sende. Babamdan kaldı, iyi bak.'` (`HIKAYE-giris.md`: "Benimkinin eşi. Babamdan kaldı.")

---

## 5. Yazım ve dil

| Yer | Yanlış | Doğru |
|---|---|---|
| `mapov.js` 59 (`h`), `game.js` ~1485 (`korkuFin` banner) | saklıdığı | sakladığı |
| `mapov.js` 80 (Yusuf `ok`) | İçeri Dr. Nevin var | İçeride Dr. Nevin var |
| `game.js` ~1327 (Fabrika `mainQ`) | antenı | anteni |
| `mapov.js` genel | ' ve ’ karışık (Hasan Usta'nın / Atlas’ı / Nuray’ın) | tek biçim, ’ |
| `brgTalk` (Remzi) | "Boyaların kuruması…" | boya listede yok; `"Kalasların oturması zaman ister."` |

**Mobil ölçü (en fazla 2 kısa cümle):** Şu satırlar aşıyor:
- Nuray `ln[0]` (4 cümle). Öneri: `"Şehre mi gidiyorsun? Köprü kırık.|Kampımda Usta Remzi var, köprüden o anlar.|Karşıda radyo bulabilirsin. Çay ocaklarına, market dolaplarına bak."`
- Kazım `ok` (5 cümle), Remzi'nin 2.–4. satırları, Salih "Karakol deposu" `a` (3 cümle), Hasan "Kablo hattı" `ok` (4 cümle), Murat'ın ilk karşılama satırı. Bunlar `|` ya da `cdSeq` satırlarına bölünmeli.

**"Parsel" sözcüğü oyuncuya görünüyor:** girişte "parselleri tek tek aşacaksın", kayıt banner'ında "Atlas'ın kaydı · 2. parsel". Bu bir tasarım terimi. Öneri: `'bölgeleri tek tek aşacaksın'`, `'Atlas’ın kaydı · '+n+'/9'` (kullanıcı kararı, aşağıda).

**Kardeşim/ağabey ve sen/siz:** "Ağabey" hiçbir yerde geçmiyor, hitap hep "kardeşim". Belgelerle uyumlu. "Siz" kayması yalnızca Nevin'de var (3.4).

---

## Belgelerdeki tutarsızlıklar (oyun değil, `.md` tarafı)
- `NPC-sessiz-vadi.md`, Cemal kartı: "oradan batıya, Korkuteli yoluna". Kararlara göre doğu olmalı.
- `NPC-sessiz-vadi.md`, Elif kartı: "kampın batısındaki harabe bahçe" ve "nehrin güneyinde, kampın güneyinde". Kodda Elif uçak enkazında.
- `HIKAYE-parseller.md` 234: "Şehrin batı çıkışı Korkuteli'ye açılır" (kararlar "doğu" okunmasını istiyor).
- **Bekçi Salih** kodda var, ama hiçbir NPC kartı yok. `NPC-parseller.md` "8 yeni NPC" listesinde de geçmiyor.
- Nuray da Hatice de "kampın sözcüsü" diye geçiyor.

## Açık uçlar (kodda henüz olmayan, hikâyenin dayandığı şeyler)
- Girişte ORION kod adı ve HR-4719 yok. Ramo'nun "silah sokma" şartı ve Kurt-1'in "özel izin" tabancası da yok. Kararlara göre numara finaldeki şifre olacak.
- Sessiz Vadi görev 5 (enkaz, künye) ve görev 15 (Murat'tan kamp telsizi, kanal 3) yok. Faz 1 kapanışındaki Elif telsiz anı ("Işığı gördük. Sen mi yaktın?") bu telsize bağlı.
- Panematikos "Kara Bayrak baskını" ve Fabrika'da esirler, Bora'nın teklifi, el telsizi görevleri yok.
- Faz 2 kapanış kartı belgedekinden farklı. Deniz'in "Son yayın Kurt Deresi'nden geldi…" repliği ve oyuncunun "Dönmüyorum." cevabı yok (2.11'de Deniz `done` olarak önerildi).
- Hapishane'deki Atlas notu (`game.js` ~734, "Ana Merkez'e gidiyorum. Oradan yayın yapacağım.") Faz 4 kapsamında, ama 1.1 ile aynı sorunu taşıyor. Faz 4'te ele alınmalı.

## Kullanıcıya sorular
1. Bekçi Salih kalıcı mı? Kalıcıysa `NPC-parseller.md`'ye kart ekleyeyim mi (8 NPC kararına bir istisna)?
2. Kayıt cihazlarının üstünde ne yazsın: "ATLAS" mı, oyuncunun adı mı? (1.9)
3. Ali'nin "abim öğretti" dediği kim? Ali Hatice'ye "teyze" diyor, demek ki Murat değil.
4. "Parsel" sözcüğü oyuncuya görünsün mü, yoksa "bölge" mi denesin?
5. Meslek görevi kılıf olarak mı anlatılsın (1.5 önerisi), yoksa oyuncunun gerçekten o meslekten geldiği mi kabul edilsin?

---

## Hemen düzeltilmesi gerekenler
1. İlk radyo yayını ve ardından gelen iç ses/banner (1.1) ile `mainQ` Cemal ipucu (1.2): Atlas "Ana Merkez'de, güvende" olmamalı.
2. Hatice'nin "Liman" repliği (1.3) ve Admin Test `tk3`'ün yanlış "geçmiyor" iddiası.
3. Deniz'in "Atlas'ın kardeşi" selamı (1.4).
4. Elif'in "Büyük bir adam vardı. Uçaktan düşen." repliği ve "Abim beni buldu" / "ağaca" satırları (1.7). Elif'in yönü (1.8).
5. Meslek görevindeki "eski istasyonum" ve "Hapishane öncesi" metinleri; `neighborKey` kapalı bölge seçebiliyor (1.5).
6. Kayıt görevlerinden sonraki "Sağ ol, yabancı" (2.11), Korkuteli "Panematikos yakında" (2.7), oyuncunun "sesini duyduğumda" iç sesi (2.1).
7. Yazım: "saklıdığı" (2 yer), "İçeri Dr. Nevin", "antenı".
