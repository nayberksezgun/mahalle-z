# Mahalle Z — proje notları

Dikey mobil zombi hayatta kalma oyunu. Özel mini WebGL 1.0 motoru, derleme/paket yok: `index.html` dosyasını açmak yeter (olmazsa klasörde `python -m http.server`). Sunucusuz `file://` ile açınca ses için bir kez dokunmak gerekir (Edge'e `--autoplay-policy=no-user-gesture-required` verilebilir).

## Yayın ve çalışma kuralları (önce bunu oku)
- Yayın adresi: https://nayberksezgun.github.io/mahalle-z/ — GitHub Pages, depo `nayberksezgun/mahalle-z`, dal `main`. `git push` sonrası ~1–2 dk içinde yayınlanır, link değişmez.
- **Sadece kullanıcı "yükle" derse commit/push yap.** Önce yerelde göster/önizle, onay iste.
- **Sürüm kuralı:** her yayında `version.js` içindeki `GAME_VER` ile `sw.js` içindeki `CACHE='mz-<sürüm>'` AYNI sayıya artırılır. Yeni dosya (ses, resim) eklenirse `sw.js` içindeki `FILES` listesine de eklenir. Sürüm oyun içinde `#verL` etiketinde ve menüde görünür. Son sürüm: **0.2.18**.
- Service worker "önce ağ, olmazsa önbellek" çalışır; kullanıcı telefonda sayfayı yenileyince yeni sürüm gelir.
- Commit mesajı sonuna eklenir: `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`. Commit mesajları ASCII, Türkçe karakter yok. Git yoksa: `C:\Program Files\Git\cmd\git.exe`.
- **Türkçe karakter bozulması:** PowerShell 5.1'de `Get-Content`/`Set-Content` UTF-8'i bozar. Dosya düzenlerken Edit/Write araçlarını kullan ya da `[IO.File]::ReadAllText/WriteAllText` ile `UTF8Encoding($false)` ver. Commit öncesi kontrol: `Select-String -Pattern 'Ã.|Â·'` (eşleşme olmamalı).
- Kullanıcı Türkçe konuşur, kısa ve net cevap sever. Tasarımda sık görüş değiştirir; küçük adımlarla önizleme göster.
- Oyun tuşları: üretim menüsü `V` (eskiden `C`, çömelme ile çakışıyordu).

## Dosyalar (yükleme sırası index.html'deki gibi)
- engine.js: WebGL motoru (mesh builder MB, matrisler, E.draw, sis, ağaç/oyuncu dither gizleme)
- world.js: ızgara dünya (N=64, şehir CITY=44, orman FOREST_Z=32), yollar, binalar, PC (başlangıç), PONDC (gölet), SIGN (şehir tabelası)
- isle.js: Burgazada kara maskesi (104x104, 1 hücre = 1 m; 0 deniz, 1 kara, 2 orman) + mesafe alanı (ISLSDF). Şekil kullanıcının verdiği haritadan çıkarıldı
- vehicles.js: araba/tır meshleri
- nature.js: ağaç, kaya, dal/taş/mantar yerden toplananlar, gölet, başlangıç sandığı (START_CRATE)
- chars.js: karakter ve zombi çizimi (drawChar, eğilme pozu CRV=1/2/3), alet meshleri
- base.js: üs parçaları (çit, ateş, tezgah, bostan, yatak), yerleştirme, çit otomatik yanaşma game.js'te
- interior.js: bina içleri ve ev içi (makeHome; kulübe 9x7, taş ev 11x8)
- region.js: bölge dünyası — 4x4 bölge ızgarası (RGN=4, bölge boyutu 128–192), her bölge dünya tohumundan (WSEED) üretilir; START_KEY/CUR_KEY, tekneler (BOATS), kamera çarpanı CAMM/CZ
- main.js: render döngüsü, kameralar (menu/create/intro/oyun), gün/gece ışığı (tod)
- sounds.js: zombi sesleri (ZSND: g/n/h), kullanıcının `sesler` klasöründen mono mp3 32kHz, base64 gömülü
- sfxlib.js: efekt kütüphanesi (SFXLIB; Meta Oculus Audio Pack CC BY 4.0 + Kenney CC0), base64 mp3
- ambs.js: ortam döngüleri (AMBLIB, örn. forest), base64 mp3
- musiclib.js: müzik parçaları (MUSLIB: menu, gunduz, gece, dalga), base64 mp3
- audio.js: WebAudio; prosedürel sesler + yukarıdaki kütüphaneleri çözüp çalar (LB_load, AMB_load, MUS_load)
- game.js: oyun mantığı, menüler, tarifler (RECIPES/BUILDS/ITEMS), öğretici (TUT), yabancı olayı, ölüm sıfırlama (resetGame), giriş sahnesi (intro), telsiz sesleri (VO, voPlay/voStop), window.MZ test API
- version.js: sürüm, service worker kaydı, menü başlığındaki A harfi bölme kodu (`mzSplitA`)
- sw.js: önbellek; manifest.webmanifest + icon-192/512.png: "ana ekrana ekle" (PWA)
- vo_a.mp3, vo_b.mp3, vo_d.mp3: giriş sahnesi telsiz sesleri

Not: ambs/musiclib/sfxlib/sounds.js base64 ses içerdiği için büyük (toplam ~3,8 MB); elle düzenlenmez, üretilip değiştirilir. Ses ekleme/kredi için `oyun-ses-muzik-kutuphanesi` skill'i var.

## Menü logosu (index.html, `<svg class="on-pulse on-flicker on-hand">`)
- Piksel sanat Z (`mz-z-logo.png`, 64x64 ızgara, x3 büyütülmüş) ve eller (`mz-hand.png` zombi, `mz-hand-human.png` insan: bilim insanı önlüğü kolluğu). Resimler `pixel-sprite` skill'inin Python aracıyla üretildi; üretim betikleri (z_icon.py, hand2.py, build_fx.py) depoda yok, yerel geçici klasördeydi. Resim değişikliği gerekiyorsa yeniden çizilir.
- Başlık `MAHALLE` Anton yazı tipiyle, `<g id="ttl">` içinde iki `<text>` (gölge + dolgu).
- Efektler: nabız (Z parlaması), titreyen neon, el. **Kaldırılanlar (kullanıcı istemedi, geri getirme):** Z'deki yarık/kıymıklar, akan kan damlaları, parçalanıp birleşme, kor, ışık süpürmesi.
- 15 sn'lik el döngüsü (`.fx-hand`, CSS keyframes `zhand/zhz/zhh/zaA`): zombi eli çıkar, titrer → pikselleşerek insan eline döner → yukarı uzanıp **A harfini (MAHALLE'nin 4. harfi) ayağından tutar** → aşağı çeker; A eğilip yassılarak çizgide (clipPath `chand`, y<107) elle birlikte kaybolur → birkaç kez belli belirsiz yanıp sönerek geri gelir.
- El altında kol var (`.hz`/`.hh` grupları, zombide kirli kol, insanda beyaz kol) — el yükselince boşluk kalmasın diye.
- `mzSplitA()` (version.js): sayfa yazı tipiyle yüklenince A'yı ayrı `.aA` grubuna böler. **A'nın animasyon başlangıcı elin animasyonunun `startTime` değerine eşitlenir** (aksi halde döngüler kayar; geçmişte bu hata yaşandı).
- Tagline: "Hayatta kal. / Kardeşini bul. / Sırları çöz." üç satır.

## Giriş sahnesi (helikopter) — game.js `updateGame` içinde `state==='intro'`
Zaman `T` (sn) = `introK*12`; `T<5` kısmı (kesit sahnesi) 2.4 kat yavaşlatıldı (ses sığsın diye). Ekrana dokunmak sahneyi atlar (`finishIntro`, sesi de keser).

| T | Konuşan | Metin | Ses |
|---|---|---|---|
| 0–1,7 | Kurt-1 · telsiz | Vadiye yaklaşıyoruz. Bırakma noktasına on saniye. | vo_a.mp3 |
| 1,7–3,4 | Kurt-1 · telsiz | Karıştırıcı açık. Yere inince cevap veremezsin. | vo_b.mp3 |
| 3,4–5 | Sen | Atlas… Geliyorum. | yok (kayıt bekleniyor) |
| 5–9 | Kurt-1 · telsiz | Kardeşin bu vadide bir yerde. Bul onu. | vo_d.mp3 |
| 9+ | Elinde hiçbir şey yok | Yerdeki dal ve taşlarla başla. | yok |

Sonra oyuncu: "Neredeyim ben? Etrafa bakınmalıyım…". Metinler `cp.innerHTML` nesnesinde (anahtarlar a–e), sesler `VO={a,b,d}`.
- Sesler kullanıcının kendi kayıtları (`D:\Mahalle Z\KAYITLAR\Kayıt (10/11/12).m4a`, depoda yok). FFmpeg (winget `Gyan.FFmpeg`) ile: sessizlik kırpıldı, 900–2000 Hz bant, sert sıkıştırma, bit kırma, titreme, çınlama, kopmalar, yoğun statik; başta/sonda **sentetik** tuş "çak" + statik + bitiş bipi eklendi. Kullanıcı sentetik baş/son seslerini beğenmedi, "sonra bakarız": ileride Freesound/OpenGameArt'tan CC0 telsiz tuş/roger bip örneği ile değiştirilecek.
- Metinler kullanıcı tarafından düzeltilecekti; değişirse sesler yeniden kaydedilmeli.
- Konuşma sesi (TTS) için lisansı sorunsuz kaynak aranırsa: Piper `tr_TR-dfki` ticari DEĞİL (CC BY-NC-SA), XTTS v2 ticari değil. Apache-2.0 adaylar: FreyaTTS-small, Yazgı-tts-1, zerre-tts; ya da ücretli plan (ElevenLabs/Google/Azure) veya gerçek kayıt.

## Harita düzenleyici (harita.html + mapov.js)
- `harita.html`: oyunun kendi üreticisini (engine/world/isle/vehicles/nature/chars/base/interior/region .js) tarayıcıda çalıştırıp seçilen bölgenin binalarını sürüklenebilir kutular olarak gösterir. Bölge listesi (16 bölge, `baseSpec(k)`), taşı/boyutlandır/ekle/çoğalt/sil/geri al, tür, kat, durum (kirli/yıkık/yanık), kapı konumu, duvar-çatı rengi, dükkân adı. Fare tekerleği ya da iki parmakla yakınlaştırma, boş yeri sürükleyerek kaydırma. Kırmızı çerçeve: üst üste/kenarda, mavi: suda. Test için `harita.html?r=<bölge no>&sel=<bina no>` açar.
- Düzenleyici taban arazi/yol/su/gölet/başlangıç noktasını OYUNDAN alır; yalnızca **bina listesi** değişir. Ağaç, kaya, araba, eşya yerleşimi yine rastgele üretilir ama binaların etrafından kaçınır.
- Veri akışı: düzenleyici her değişiklikte tarayıcıya (`localStorage['mz_mapov']`) kaydeder. "Oyunda dene" → `index.html?harita=yerel` oyunu o kayıtla açar. "Dışa aktar" → `mapov.js` indirir/panoya kopyalar; kalıcı olması için dosya `oyun/` klasörüne konur ve commit edilir (telefondan çalışırken dosyayı Claude'a ver).
- Oyun tarafı: `world.js` içinde `ovList(k)` + `placeOV(list)`. `window.MAPOV[bölge no]` varsa o bölgede rastgele bina üretimi atlanır (şehir blokları, ada evleri/dükkânları/ofisi) ve liste kullanılır. Her bina kendi `seed`'iyle yıkık görünümünü üretir; bir binayı değiştirmek diğerlerini oynatmaz. Bölge no'ları dünya tohumuna (`WSEED0`, sabit) bağlı; tohum değişirse haritalar kayar.
- Kayıtlı oyunlarda bina sırası değişirse (ör. içeride yağmalanmış durumlar) eski kayıtlar uyumsuz olabilir.
- Sonraki adımlar (yapılmadı): yol/arazi/su düzenleme, ağaç-eşya yerleştirme, NPC/görev noktası, bina içi düzenleme.

## Test
Playwright + headless Chrome ile; window.MZ içinde test kancaları var (finishIntro, give, addTool, eh, pl...). window.MZhold=true giriş animasyonunu dondurur. Menü animasyonlarını önizlemek için gömülü tarayıcı panelinde betikler çalışmaz (statik görüntü); CSS animasyonları durdurulmuş `animation-delay:-Ns` ile kare kare görülür.

## Yapılacak
- Karakter yetenekleri (her karaktere 1, kullanıcı yazacak)
- Eşya açıklamalarının kullanıcı tarafından düzenlenmesi (game.js: ITEM_DS, TOOL_DS)
- Giriş sahnesinde "Sen" repliği için kayıt (efektsiz, yakın ses) ve gerçek telsiz tuş sesleri
- Giriş sahnesi metinlerinin kullanıcı düzeltmesi
- v2 (0.2.20): araçlar Seç/taşı, Ağaç ekle (meşe/çürük/huş/akasya/ladin/kaya/ölü ağaç/hurda/karışık), Orman fırçası, Silgi, Göl ekle (rx/rz/açı/kıvrım), Toplanabilir (dal/taş/mantar/zehirli mantar), Zemin boya (çimen/yol/kaldırım/toprak/kum; deniz değişmez), Bina ekle; katman açma-kapama.
- v2 veri biçimi: `MAPOV[k]={b:[binalar], n:[[tür,x,z,v?]] (tree/rock/dead/scrap; v: 0-1 meşe 2-3 çürük 4-5 huş 6-7 akasya 8-9 ladin), k:[[tür,x,z]], p:[göller {x,z,rx,rz,rot,lob,ph}], t:[[satır,sütun,uzunluk,zemin]] (tabana göre RLE fark)}`. Anahtar yoksa o şey rastgele üretilir; varsa listeler kullanılır (region.js göller + `applyTerrainOV`, nature.js `placeNature` n/k).

## Bina dokulari (0.2.21)
- Motora doku destegi eklendi (engine.js): `MB.tq` dokulu kare uretir, ayri tampona (`mesh.bt`, 11 float/vertex: konum, normal, renk, uv) yazilir; `draw` once duz tamponu, sonra dokulu tamponu cizer. Tek shader, `uUseT` ile acilir. Eski meshler (duz renk) aynen calisir.
- Atlas: `tex.js` (data URI; file:// ile de calisir). Elle duzenlenmez; `python -I tools/mktex.py` ile uretilir (Pillow). Duvar karolari 16x24 px (1 m x 1 kat): duz/catlak/graffiti/sarmasik, cam/kirik cam/tahta/panjur/perde/bos pencere, kapilar (ev/market/ofis/depo/acik), yanik pencere-duvar; her biri sıva ve tugla. Cati karolari 16x16 (katran, cakil, kiremit, sac, beton, tahta, moloz).
- Alfa kurali: alfa=255 piksel duvar/cati rengiyle carpilir; alfa=0 piksel kendi rengini korur (cam, kapi, tahta). Yeni karo eklemek: mktex.py'ye fonksiyon ekle, world.js buildBuilding'de adini sec.
- world.js buildBuilding: dis cephe kat kat karolanir (kat 0'da kapi, ust katlarda pencere turleri duruma gore: yikik binada kirik/bos, yanikta kor pencere). `b.seed%3==0` ya da depo ise tugla, digerleri siva. `window.TX` yoksa eski duz renkli cizime duser.
- 0.2.22: ayni atlasa zemin (cimen/toprak/yol/kaldirim/kum, hucre hash'ine gore varyant; ince karelerde 8x8 alt karo), yaprak/igne/govde ve araba karolari eklendi. Motorda `MB.thexa`/`tbox` (hexa/kutu icin dokulu surum). Agac: nature.js blobM/trunkM/ladin; araba: vehicles.js carMesh (kaput, tavan, cam, kapi; yanik araba duz kalir); zemin: world.js buildGround. Kamyon (truckMesh) henuz dokusuz.
- 0.2.23: otomatik malzeme dokusu. `MB.auto=1` olan builder'larda her `hexa/box` (en az bir kenari >0.28 m) renge gore karo alir: kahverengi -> `m_wood`, gri -> `m_stone`, digerleri -> `m_metal` (`MB.autoRect`). Buyuk yuzler `tqs` ile ~1 m karolara bolunur. auto acik: nature.js mk, base.js mk (alev haric), world.js yigin MB'leri (kamyon, prop, enkaz, cati nesneleri), interior.js ana mesh. Karakter ve kopek parcalari `auto=2` (kucuk kutular >0.14 m de dokulanir; deri tonu -> `m_skin`, zombi yesili de deri, digerleri -> `m_cloth` dokuma). Silindirler (cyl), ic mekan zemini ve isikli/emisif nesneler dokusuz kalir. Bir mesh'i dokusuz yapmak icin builder'da `mb.auto=0` ya da kutuda `{notex:1}`.
- 0.2.23 (devam): silindir yan yuzleri (`cyl`) auto'da malzeme karosu alir (kapaklar duz); ic mekan zemini `flq` ile tur'e gore doku (ev: f_plank, market: f_tile, ofis: f_carpet, depo: f_conc); alev `m_flame` dokulu. Dokusuz kalan: silindir kapaklari, cam, rug/kucuk dekor quad'lari.

## Kamplar ve 3D gezinti (0.2.24)
- `camps.js`: harita düzenleyicideki "Kamp ekle" aracının kamp türleri (5 seviye, 13 çeşit) ve yerleşimleri. Veri: `MAPOV[bölge].c=[[tür,x,z,yaw]]`. Düzenleyici ve oyun aynı `campLayout()` fonksiyonunu kullanır.
- Türler: Sv1 tek, avci · Sv2 gezgin, pusu(düşman) · Sv3 surv, nobet(silahlı nöbetçi), hurda · Sv4 karakol(düşman), koy, devriye(nöbetçi) · Sv5 kale(düşman), asker(düşman), sehir. Renk: yeşil zararsız, sarı nöbetçi (7.5 m'de uyarır, yaklaşırsan saldırır), kırmızı düşman (11 m).
- Kampçılar `zombies` dizisine `human:true, ai:'guard', cg:grup` olarak oyuncu 46 m yaklaşınca eklenir (`ovCampTick`). `ai:'guard'` olduğunda yerinde durur; grup uyarılınca hepsi `hostile` olur (`campAlert`). `gun:1` olanlar tabancayla 11 m'den ateş eder (`ovCampAI`). Bölge yeniden üretilince kampçılar da yeniden doğar (kalıcı değil).
- Kamp kasaları seviyeye göre ganimet verir (`CAMPLOOT`). Yeni prop türleri: sandbag, tower, flag, btent, lean, rack, logs (`CAMPMESH`, nature.js buildProps'tan çağrılır).
- Kamp yarıçapındaki ağaç/kaya/toplanabilir üretilmez (nature.js `inPlot`, `OVN`, `OVK`).
- Editör: "3D gez" düğmesi oyunu `?harita=yerel&gez=bölge,x,z` ile açar: o bölgeyi o noktada yükler, kayıt yapmaz, zombiler görmez. Seçili nesne varsa onun yanında, yoksa ekran ortasında başlar.

## Burgazada yeniden tasarım (0.2.26)
- Ada bölgesi 104 → 192×192. Kıyı, yollar, binalar, iskeleler OpenStreetMap'ten (© OpenStreetMap contributors, ODbL). Ölçek ≈ 10.6 m/hücre. Eski ada tasarımı (placeTown: kulüp, kilise, harabe dükkânlar, rastgele evler) tamamen silindi.
- `tools/osm2isle.py` (girdi: `tools/burgaz_osm.json`, `tools/burgaz_poi.json`; `tools/isle_tail.js` sabit kısım) `isle.js` üretir: `ISLM` (192×192 maske), `ISLP` (pz ana iskele z, jz ikinci iskele z, pc başlangıç noktası), `ISLO` (varsayılan bina listesi `b` ve zemin `t`). `mapov.js` içinde ada kaydı varsa o kullanılır; zemin için önce ISLO.t sonra MAPOV.t uygulanır.
- Ana iskele gerçek Burgazada Vapur İskelesi'nin konumunda (doğu kıyı). Ikinci iskele (`jetty`, camps.js CAMPMESH) ana iskelenin 17 hücre kuzeyinde: iskeleden karaya çıkınca sağda.
- Binalar 4 hücrelik bloklara kümelenir (186 bina; 3×3 – 5×4), kat sayısı OSM'den, bazı adlı yerler (müze, okul, restoran) dükkân adı alır. Orman bölgesi (`2`): kıyıdan ≥5 hücre, bina/yoldan ≥3 hücre uzak.
- Ağaç üretimi: ada yolları ve kasaba çevresinde seyrek (yalnız orman hücrelerinde sık).
- `?harita=yerel&gez=...` artık önce `setWorldSeed(WSEED0)` çağırır (editörle aynı bölge numaraları).
- Bayraktepe (0.2.27): OSM zirvesi (157 m) hücresi ISLP.fl; orada iki direkte 6×4 m, iki yüzlü Türk bayrağı (flag, camps.js CAMPMESH). Çevresinde 9 hücre bina ve 7 hücre ağaç yok.

## Editör eklentileri (0.2.28)
- **Yol çiz** (harita.html): sürükleyerek düz yol; genişlik 1–10, kaldırım var/yok. Yeni veri yok, mevcut zemin (`t`) yazılır (1 yol, 2 kaldırım). Diyagonal yollar kare ızgarada basamaklı çıkar.
- **NPC ekle**: `MAPOV[k].u=[[x,z,yaw,ad,"cümle|cümle",görünüm]]`. Görünüm = CAMPJ anahtarı (hat, zey, cem, mur, ali). Oyunda `placeUNPC` (camps.js) kamp-tipi NPC'yi `CAPT`'a koyar; dokununca `campTalk` -> `q.say` varsa `cdSeq` ile sırayla konuşur. Saldırmaz, hareket etmez.
- **İç mekân düzenle** (bina panelinde): `bina.fu=[[tür,x,z,dön]]` eşyalar (`INTFU`, interior.js: yatak, masa, sandalye, dolap, raf, kasa, koltuk, buzdolabı, tezgâh; bazıları yağmalanabilir), `bina.fe=1` türe özel varsayılan eşyaları kapatır. `placeOV` bu alanları taşır. Kapı önü (alt orta) boş bırakılır; oraya konan eşya oyunda atlanır.
- Test kancaları: `MZ.ent(binaNo)`, `MZ.talk(i)`, `MZ.cpt()`.

## Başlangıç yolu: 6 kamp, 5 NPC, yan görevler (0.2.29)
- `mapov.js` artık gerçek veri taşıyor: bölge 6 (Sessiz Vadi, başlangıç, 136x136; oyuncu (72,129)'da doğar, şehir kuzeybatıda 0-44 x 0-32). Yalnızca `c` (kamplar) ve `u` (NPC) var; bina/ağaç/zemin yine rastgele üretilir (düzenleyici bölgeyi açınca eksik anahtarları tabandan doldurur, dışa aktarınca hepsini yazar).
- Kamplar (sıra = `c` indeksi): 0 Avcı Sığınağı (56,112), 1 Gezgin Kampı (44,92), 2 Haydut Pususu (60,72, düşman), 3 Nöbetçi Kampı (28,62), 4 Hurdacı Kampı (58,48), 5 Hayatta Kalanlar Kampı (24,46). Uçak enkazı (77,107) civarında; kampı oraya koyma (START_CRATE sabit tohumda aynı yerde).
- NPC görevleri (`u` 7. eleman, `uQuest` game.js): `t:'bring'` eşya getir, `t:'clear'` kamp temizle (`cid` = `c` indeksi). Durum `tutS.uq['bölge:id']` (0 yok, 1 kabul, 2 bitti), temizlenen kamplar `tutS.cc['bölge:kampNo']`: temizlenmiş kamp bölgeye dönünce yeniden doğmaz. Kayıtta saklanır (tutS).
- Görevler: Recep 5 odun; Selma pusuyu temizle; Kazım 1 bandaj + 1 su; Sabri 3 kumaş + 4 çivi; Nuray 3 su (radyo ipucu verir).
- Test: `?gez=6,x,z` ile aç; gömülü tarayıcı paneli gizliyken oyun kareleri ilerlemez (kamplar doğmaz), `mcp__ccd_view__show_pane preview` ya da ekran görüntüsü al. Kancalar: `MZ.kcg()` (kamp üyelerini öldür), `MZ.cgs()`, `MZ.uq()`.
## Kimlik akışı (0.2.30): personel dosyası + Kurt-1 doğrulaması
- Enkazda "Ben kimdim ben?" sahnesi artık tetiklenmiyor (kahraman kim olduğunu biliyor). `whoUpdate` yalnızca `look.job<0` iken çalışır; meslek artık girişte seçildiği için atlanır. Enkaz yine bıçak/kumaş/telefon veriyor. `openWho/finishWho` eski kayıtlar için duruyor.
- Yeni oyun/Öğretici: önce **Gizli personel dosyası** ekranı (`openFile`, create paneli, meslek ve hikâye gizli, buton "Dosyayı onayla": ad, cinsiyet, ten, saç). Sonra helikopter girişi başlar, `window.IVH` ile giriş donar ve `introVerify` Kurt-1 doğrulamasını gösterir: "Sesimi alıyor musun?" → "Eski görevin neydi?" (6 meslek) → "Doğrulandı…" → "Tek yakının Atlas, kardeşin." Bitince giriş (vo_a…) kaldığı yerden sürer. Metin yalnızca yazı; ses kaydı yok (SFX 'radyo2' çalar).
- finishIntro balonu: "Vadi… Telsiz sustu. Önce hayatta kalmalıyım."
## MERKEZ animasyonu (0.2.31)
- Yeni oyun/Öğretici: önce `merkezIntro` (game.js): siyah ekran, tarama çizgileri, daktilo yazısıyla MERKEZ şifreli hat konuşması (~20 sn, "GEÇ ›" tuşu), sonra personel dosyası ekranı. Merkez (devletin komuta yeri) ile Ana Merkez (bilim kenti) karışabilir; gerekirse Karargâh yapılır.
- Kurt-1 doğrulaması beklerken (`window.IVH`) arkada artık havadan harita yerine helikopter kesiti (`cutDraw`) görünür.
## Meslek seçimi geri geldi (0.2.32)
- Personel dosyası ekranı artık eski karakter seçme ekranı: ad, cinsiyet, ten, saç ve **meslek listesi** (hikâye, artı ve eksi yetenekler görünür). Kurt-1 doğrulaması artık soru sormaz: seçilen mesleği teyit eder ("Kimlik doğrulaması: Asker…").
- MERKEZ animasyonu: ekran baştan opak (sahne görünmez), çıkışta önce dosya ekranının kamerası hazırlanır sonra perde kalkar. Dosya ekranında (state 'create') NPC isim yazıları çizilmez.
- NPC konuşma alanı `q.ln` (eskiden `q.say`; `q.say` CAPT konuşma balonu için ayrılmış).
## 0.2.33 - Dosya ekrani yeniden tasarim
- Dosya ekrani koyu gradyan + fade-in, menudeki MAHALLE Z logosu (Z yanda), karakter yakin (FILEV d<=6), kilif meslek anlatimi Merkez ve Kurt-1 konusmasinda.

## 0.2.34 - MERKEZ konusmasi bitince otomatik gecmez, DEVAM butonu bekler.

## 0.2.35 - Zombi ve kamp insanlari birbirine saldirir (zfight, game.js). Test kancalari MZ.za(x,z) / MZ.zq().

## 0.2.36 - zfight yalniz saldirgan (hostile) yabancilarla; kamptakiler (guard) zombilerden etkilenmez.

## 0.2.37 - Kamplara zombi girmez (CAMPC merkezleri, zfight basinda disari itme). Haydut (h) kamplari haric.

## 0.2.38 - Uretim sekmesi yalniz yapilabilenleri gosterir; altinda insa (kurulabilenler) bolumu. Tam liste Insa sekmesinde. bindBuild() ortak.

## 0.2.39 - Cantada can/ac/susuz barlari (HUD) gorunur; kamp zombi siniri daraltildi (r=kamp yaricapi).

## 0.2.40 - Oyun ici Yerel harita surukleyerek kaydirilir (vc merkezi); kisa dokunus isaret koyar.

## 0.2.41 - Evde UYKU bari (sleepLevel, #sleepBar; %70 esik = yatilabilir). Vurusta yon yardimi: en yakin zombi/dugume doner (act() icinde).

## 0.2.42 - Ogretici: Ucak enkazini bul adimi kaldirildi (enkaz dunyada kasa olarak duruyor: kumas, bicak, telefon); sira hayatta kalma once: dal/tas, balta, odun, zombi, mizrak, kazma, konserve, su, ates, kaynat, baraka, egil, tavuk, harita, sehir, ara, kamp.

## 0.2.43 - Erisim kodu kapisi: Ogretici/Yeni oyun oncesi kod sorar (kodlar.js ozetleri, KODLAR bos ise kapi acik). Kod ekle/sil: python kod-uret.py <adet> | sil KOD | liste. Acik kodlar kodlar-gizli.txt (gitignore). Not: istemci tarafi, gercek guvenlik degil.
