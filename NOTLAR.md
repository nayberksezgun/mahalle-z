# Mahalle Z â€” proje notlarÄ±

Dikey mobil zombi hayatta kalma oyunu. Ã–zel mini WebGL 1.0 motoru, derleme/paket yok: `index.html` dosyasÄ±nÄ± aÃ§mak yeter (olmazsa klasÃ¶rde `python -m http.server`). Sunucusuz `file://` ile aÃ§Ä±nca ses iÃ§in bir kez dokunmak gerekir (Edge'e `--autoplay-policy=no-user-gesture-required` verilebilir).

## YayÄ±n ve Ã§alÄ±ÅŸma kurallarÄ± (Ã¶nce bunu oku)
- YayÄ±n adresi: https://nayberksezgun.github.io/mahalle-z/ â€” GitHub Pages, depo `nayberksezgun/mahalle-z`, dal `main`. `git push` sonrasÄ± ~1â€“2 dk iÃ§inde yayÄ±nlanÄ±r, link deÄŸiÅŸmez.
- **Sadece kullanÄ±cÄ± "yÃ¼kle" derse commit/push yap.** Ã–nce yerelde gÃ¶ster/Ã¶nizle, onay iste.
- **SÃ¼rÃ¼m kuralÄ±:** her yayÄ±nda `version.js` iÃ§indeki `GAME_VER` ile `sw.js` iÃ§indeki `CACHE='mz-<sÃ¼rÃ¼m>'` AYNI sayÄ±ya artÄ±rÄ±lÄ±r. Yeni dosya (ses, resim) eklenirse `sw.js` iÃ§indeki `FILES` listesine de eklenir. SÃ¼rÃ¼m oyun iÃ§inde `#verL` etiketinde ve menÃ¼de gÃ¶rÃ¼nÃ¼r. Son sÃ¼rÃ¼m: **0.2.18**.
- Service worker "Ã¶nce aÄŸ, olmazsa Ã¶nbellek" Ã§alÄ±ÅŸÄ±r; kullanÄ±cÄ± telefonda sayfayÄ± yenileyince yeni sÃ¼rÃ¼m gelir.
- Commit mesajÄ± sonuna eklenir: `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`. Commit mesajlarÄ± ASCII, TÃ¼rkÃ§e karakter yok. Git yoksa: `C:\Program Files\Git\cmd\git.exe`.
- **TÃ¼rkÃ§e karakter bozulmasÄ±:** PowerShell 5.1'de `Get-Content`/`Set-Content` UTF-8'i bozar. Dosya dÃ¼zenlerken Edit/Write araÃ§larÄ±nÄ± kullan ya da `[IO.File]::ReadAllText/WriteAllText` ile `UTF8Encoding($false)` ver. Commit Ã¶ncesi kontrol: `Select-String -Pattern 'Ãƒ.|Ã‚Â·'` (eÅŸleÅŸme olmamalÄ±).
- KullanÄ±cÄ± TÃ¼rkÃ§e konuÅŸur, kÄ±sa ve net cevap sever. TasarÄ±mda sÄ±k gÃ¶rÃ¼ÅŸ deÄŸiÅŸtirir; kÃ¼Ã§Ã¼k adÄ±mlarla Ã¶nizleme gÃ¶ster.
- Oyun tuÅŸlarÄ±: Ã¼retim menÃ¼sÃ¼ `V` (eskiden `C`, Ã§Ã¶melme ile Ã§akÄ±ÅŸÄ±yordu).

## Dosyalar (yÃ¼kleme sÄ±rasÄ± index.html'deki gibi)
- engine.js: WebGL motoru (mesh builder MB, matrisler, E.draw, sis, aÄŸaÃ§/oyuncu dither gizleme)
- world.js: Ä±zgara dÃ¼nya (N=64, ÅŸehir CITY=44, orman FOREST_Z=32), yollar, binalar, PC (baÅŸlangÄ±Ã§), PONDC (gÃ¶let), SIGN (ÅŸehir tabelasÄ±)
- isle.js: Burgazada kara maskesi (104x104, 1 hÃ¼cre = 1 m; 0 deniz, 1 kara, 2 orman) + mesafe alanÄ± (ISLSDF). Åekil kullanÄ±cÄ±nÄ±n verdiÄŸi haritadan Ã§Ä±karÄ±ldÄ±
- vehicles.js: araba/tÄ±r meshleri
- nature.js: aÄŸaÃ§, kaya, dal/taÅŸ/mantar yerden toplananlar, gÃ¶let, baÅŸlangÄ±Ã§ sandÄ±ÄŸÄ± (START_CRATE)
- chars.js: karakter ve zombi Ã§izimi (drawChar, eÄŸilme pozu CRV=1/2/3), alet meshleri
- base.js: Ã¼s parÃ§alarÄ± (Ã§it, ateÅŸ, tezgah, bostan, yatak), yerleÅŸtirme, Ã§it otomatik yanaÅŸma game.js'te
- interior.js: bina iÃ§leri ve ev iÃ§i (makeHome; kulÃ¼be 9x7, taÅŸ ev 11x8)
- region.js: bÃ¶lge dÃ¼nyasÄ± â€” 4x4 bÃ¶lge Ä±zgarasÄ± (RGN=4, bÃ¶lge boyutu 128â€“192), her bÃ¶lge dÃ¼nya tohumundan (WSEED) Ã¼retilir; START_KEY/CUR_KEY, tekneler (BOATS), kamera Ã§arpanÄ± CAMM/CZ
- main.js: render dÃ¶ngÃ¼sÃ¼, kameralar (menu/create/intro/oyun), gÃ¼n/gece Ä±ÅŸÄ±ÄŸÄ± (tod)
- sounds.js: zombi sesleri (ZSND: g/n/h), kullanÄ±cÄ±nÄ±n `sesler` klasÃ¶rÃ¼nden mono mp3 32kHz, base64 gÃ¶mÃ¼lÃ¼
- sfxlib.js: efekt kÃ¼tÃ¼phanesi (SFXLIB; Meta Oculus Audio Pack CC BY 4.0 + Kenney CC0), base64 mp3
- ambs.js: ortam dÃ¶ngÃ¼leri (AMBLIB, Ã¶rn. forest), base64 mp3
- musiclib.js: mÃ¼zik parÃ§alarÄ± (MUSLIB: menu, gunduz, gece, dalga), base64 mp3
- audio.js: WebAudio; prosedÃ¼rel sesler + yukarÄ±daki kÃ¼tÃ¼phaneleri Ã§Ã¶zÃ¼p Ã§alar (LB_load, AMB_load, MUS_load)
- game.js: oyun mantÄ±ÄŸÄ±, menÃ¼ler, tarifler (RECIPES/BUILDS/ITEMS), Ã¶ÄŸretici (TUT), yabancÄ± olayÄ±, Ã¶lÃ¼m sÄ±fÄ±rlama (resetGame), giriÅŸ sahnesi (intro), telsiz sesleri (VO, voPlay/voStop), window.MZ test API
- version.js: sÃ¼rÃ¼m, service worker kaydÄ±, menÃ¼ baÅŸlÄ±ÄŸÄ±ndaki A harfi bÃ¶lme kodu (`mzSplitA`)
- sw.js: Ã¶nbellek; manifest.webmanifest + icon-192/512.png: "ana ekrana ekle" (PWA)
- vo_a.mp3, vo_b.mp3, vo_d.mp3: giriÅŸ sahnesi telsiz sesleri

Not: ambs/musiclib/sfxlib/sounds.js base64 ses iÃ§erdiÄŸi iÃ§in bÃ¼yÃ¼k (toplam ~3,8 MB); elle dÃ¼zenlenmez, Ã¼retilip deÄŸiÅŸtirilir. Ses ekleme/kredi iÃ§in `oyun-ses-muzik-kutuphanesi` skill'i var.

## MenÃ¼ logosu (index.html, `<svg class="on-pulse on-flicker on-hand">`)
- Piksel sanat Z (`mz-z-logo.png`, 64x64 Ä±zgara, x3 bÃ¼yÃ¼tÃ¼lmÃ¼ÅŸ) ve eller (`mz-hand.png` zombi, `mz-hand-human.png` insan: bilim insanÄ± Ã¶nlÃ¼ÄŸÃ¼ kolluÄŸu). Resimler `pixel-sprite` skill'inin Python aracÄ±yla Ã¼retildi; Ã¼retim betikleri (z_icon.py, hand2.py, build_fx.py) depoda yok, yerel geÃ§ici klasÃ¶rdeydi. Resim deÄŸiÅŸikliÄŸi gerekiyorsa yeniden Ã§izilir.
- BaÅŸlÄ±k `MAHALLE` Anton yazÄ± tipiyle, `<g id="ttl">` iÃ§inde iki `<text>` (gÃ¶lge + dolgu).
- Efektler: nabÄ±z (Z parlamasÄ±), titreyen neon, el. **KaldÄ±rÄ±lanlar (kullanÄ±cÄ± istemedi, geri getirme):** Z'deki yarÄ±k/kÄ±ymÄ±klar, akan kan damlalarÄ±, parÃ§alanÄ±p birleÅŸme, kor, Ä±ÅŸÄ±k sÃ¼pÃ¼rmesi.
- 15 sn'lik el dÃ¶ngÃ¼sÃ¼ (`.fx-hand`, CSS keyframes `zhand/zhz/zhh/zaA`): zombi eli Ã§Ä±kar, titrer â†’ pikselleÅŸerek insan eline dÃ¶ner â†’ yukarÄ± uzanÄ±p **A harfini (MAHALLE'nin 4. harfi) ayaÄŸÄ±ndan tutar** â†’ aÅŸaÄŸÄ± Ã§eker; A eÄŸilip yassÄ±larak Ã§izgide (clipPath `chand`, y<107) elle birlikte kaybolur â†’ birkaÃ§ kez belli belirsiz yanÄ±p sÃ¶nerek geri gelir.
- El altÄ±nda kol var (`.hz`/`.hh` gruplarÄ±, zombide kirli kol, insanda beyaz kol) â€” el yÃ¼kselince boÅŸluk kalmasÄ±n diye.
- `mzSplitA()` (version.js): sayfa yazÄ± tipiyle yÃ¼klenince A'yÄ± ayrÄ± `.aA` grubuna bÃ¶ler. **A'nÄ±n animasyon baÅŸlangÄ±cÄ± elin animasyonunun `startTime` deÄŸerine eÅŸitlenir** (aksi halde dÃ¶ngÃ¼ler kayar; geÃ§miÅŸte bu hata yaÅŸandÄ±).
- Tagline: "Hayatta kal. / KardeÅŸini bul. / SÄ±rlarÄ± Ã§Ã¶z." Ã¼Ã§ satÄ±r.

## GiriÅŸ sahnesi (helikopter) â€” game.js `updateGame` iÃ§inde `state==='intro'`
Zaman `T` (sn) = `introK*12`; `T<5` kÄ±smÄ± (kesit sahnesi) 2.4 kat yavaÅŸlatÄ±ldÄ± (ses sÄ±ÄŸsÄ±n diye). Ekrana dokunmak sahneyi atlar (`finishIntro`, sesi de keser).

| T | KonuÅŸan | Metin | Ses |
|---|---|---|---|
| 0â€“1,7 | Kurt-1 Â· telsiz | Vadiye yaklaÅŸÄ±yoruz. BÄ±rakma noktasÄ±na on saniye. | vo_a.mp3 |
| 1,7â€“3,4 | Kurt-1 Â· telsiz | KarÄ±ÅŸtÄ±rÄ±cÄ± aÃ§Ä±k. Yere inince cevap veremezsin. | vo_b.mp3 |
| 3,4â€“5 | Sen | Atlasâ€¦ Geliyorum. | yok (kayÄ±t bekleniyor) |
| 5â€“9 | Kurt-1 Â· telsiz | KardeÅŸin bu vadide bir yerde. Bul onu. | vo_d.mp3 |
| 9+ | Elinde hiÃ§bir ÅŸey yok | Yerdeki dal ve taÅŸlarla baÅŸla. | yok |

Sonra oyuncu: "Neredeyim ben? Etrafa bakÄ±nmalÄ±yÄ±mâ€¦". Metinler `cp.innerHTML` nesnesinde (anahtarlar aâ€“e), sesler `VO={a,b,d}`.
- Sesler kullanÄ±cÄ±nÄ±n kendi kayÄ±tlarÄ± (`D:\Mahalle Z\KAYITLAR\KayÄ±t (10/11/12).m4a`, depoda yok). FFmpeg (winget `Gyan.FFmpeg`) ile: sessizlik kÄ±rpÄ±ldÄ±, 900â€“2000 Hz bant, sert sÄ±kÄ±ÅŸtÄ±rma, bit kÄ±rma, titreme, Ã§Ä±nlama, kopmalar, yoÄŸun statik; baÅŸta/sonda **sentetik** tuÅŸ "Ã§ak" + statik + bitiÅŸ bipi eklendi. KullanÄ±cÄ± sentetik baÅŸ/son seslerini beÄŸenmedi, "sonra bakarÄ±z": ileride Freesound/OpenGameArt'tan CC0 telsiz tuÅŸ/roger bip Ã¶rneÄŸi ile deÄŸiÅŸtirilecek.
- Metinler kullanÄ±cÄ± tarafÄ±ndan dÃ¼zeltilecekti; deÄŸiÅŸirse sesler yeniden kaydedilmeli.
- KonuÅŸma sesi (TTS) iÃ§in lisansÄ± sorunsuz kaynak aranÄ±rsa: Piper `tr_TR-dfki` ticari DEÄÄ°L (CC BY-NC-SA), XTTS v2 ticari deÄŸil. Apache-2.0 adaylar: FreyaTTS-small, YazgÄ±-tts-1, zerre-tts; ya da Ã¼cretli plan (ElevenLabs/Google/Azure) veya gerÃ§ek kayÄ±t.

## Harita dÃ¼zenleyici (harita.html + mapov.js)
- `harita.html`: oyunun kendi Ã¼reticisini (engine/world/isle/vehicles/nature/chars/base/interior/region .js) tarayÄ±cÄ±da Ã§alÄ±ÅŸtÄ±rÄ±p seÃ§ilen bÃ¶lgenin binalarÄ±nÄ± sÃ¼rÃ¼klenebilir kutular olarak gÃ¶sterir. BÃ¶lge listesi (16 bÃ¶lge, `baseSpec(k)`), taÅŸÄ±/boyutlandÄ±r/ekle/Ã§oÄŸalt/sil/geri al, tÃ¼r, kat, durum (kirli/yÄ±kÄ±k/yanÄ±k), kapÄ± konumu, duvar-Ã§atÄ± rengi, dÃ¼kkÃ¢n adÄ±. Fare tekerleÄŸi ya da iki parmakla yakÄ±nlaÅŸtÄ±rma, boÅŸ yeri sÃ¼rÃ¼kleyerek kaydÄ±rma. KÄ±rmÄ±zÄ± Ã§erÃ§eve: Ã¼st Ã¼ste/kenarda, mavi: suda. Test iÃ§in `harita.html?r=<bÃ¶lge no>&sel=<bina no>` aÃ§ar.
- DÃ¼zenleyici taban arazi/yol/su/gÃ¶let/baÅŸlangÄ±Ã§ noktasÄ±nÄ± OYUNDAN alÄ±r; yalnÄ±zca **bina listesi** deÄŸiÅŸir. AÄŸaÃ§, kaya, araba, eÅŸya yerleÅŸimi yine rastgele Ã¼retilir ama binalarÄ±n etrafÄ±ndan kaÃ§Ä±nÄ±r.
- Veri akÄ±ÅŸÄ±: dÃ¼zenleyici her deÄŸiÅŸiklikte tarayÄ±cÄ±ya (`localStorage['mz_mapov']`) kaydeder. "Oyunda dene" â†’ `index.html?harita=yerel` oyunu o kayÄ±tla aÃ§ar. "DÄ±ÅŸa aktar" â†’ `mapov.js` indirir/panoya kopyalar; kalÄ±cÄ± olmasÄ± iÃ§in dosya `oyun/` klasÃ¶rÃ¼ne konur ve commit edilir (telefondan Ã§alÄ±ÅŸÄ±rken dosyayÄ± Claude'a ver).
- Oyun tarafÄ±: `world.js` iÃ§inde `ovList(k)` + `placeOV(list)`. `window.MAPOV[bÃ¶lge no]` varsa o bÃ¶lgede rastgele bina Ã¼retimi atlanÄ±r (ÅŸehir bloklarÄ±, ada evleri/dÃ¼kkÃ¢nlarÄ±/ofisi) ve liste kullanÄ±lÄ±r. Her bina kendi `seed`'iyle yÄ±kÄ±k gÃ¶rÃ¼nÃ¼mÃ¼nÃ¼ Ã¼retir; bir binayÄ± deÄŸiÅŸtirmek diÄŸerlerini oynatmaz. BÃ¶lge no'larÄ± dÃ¼nya tohumuna (`WSEED0`, sabit) baÄŸlÄ±; tohum deÄŸiÅŸirse haritalar kayar.
- KayÄ±tlÄ± oyunlarda bina sÄ±rasÄ± deÄŸiÅŸirse (Ã¶r. iÃ§eride yaÄŸmalanmÄ±ÅŸ durumlar) eski kayÄ±tlar uyumsuz olabilir.
- Sonraki adÄ±mlar (yapÄ±lmadÄ±): yol/arazi/su dÃ¼zenleme, aÄŸaÃ§-eÅŸya yerleÅŸtirme, NPC/gÃ¶rev noktasÄ±, bina iÃ§i dÃ¼zenleme.

## Test
Playwright + headless Chrome ile; window.MZ iÃ§inde test kancalarÄ± var (finishIntro, give, addTool, eh, pl...). window.MZhold=true giriÅŸ animasyonunu dondurur. MenÃ¼ animasyonlarÄ±nÄ± Ã¶nizlemek iÃ§in gÃ¶mÃ¼lÃ¼ tarayÄ±cÄ± panelinde betikler Ã§alÄ±ÅŸmaz (statik gÃ¶rÃ¼ntÃ¼); CSS animasyonlarÄ± durdurulmuÅŸ `animation-delay:-Ns` ile kare kare gÃ¶rÃ¼lÃ¼r.

## YapÄ±lacak
- Karakter yetenekleri (her karaktere 1, kullanÄ±cÄ± yazacak)
- EÅŸya aÃ§Ä±klamalarÄ±nÄ±n kullanÄ±cÄ± tarafÄ±ndan dÃ¼zenlenmesi (game.js: ITEM_DS, TOOL_DS)
- GiriÅŸ sahnesinde "Sen" repliÄŸi iÃ§in kayÄ±t (efektsiz, yakÄ±n ses) ve gerÃ§ek telsiz tuÅŸ sesleri
- GiriÅŸ sahnesi metinlerinin kullanÄ±cÄ± dÃ¼zeltmesi
- v2 (0.2.20): araÃ§lar SeÃ§/taÅŸÄ±, AÄŸaÃ§ ekle (meÅŸe/Ã§Ã¼rÃ¼k/huÅŸ/akasya/ladin/kaya/Ã¶lÃ¼ aÄŸaÃ§/hurda/karÄ±ÅŸÄ±k), Orman fÄ±rÃ§asÄ±, Silgi, GÃ¶l ekle (rx/rz/aÃ§Ä±/kÄ±vrÄ±m), Toplanabilir (dal/taÅŸ/mantar/zehirli mantar), Zemin boya (Ã§imen/yol/kaldÄ±rÄ±m/toprak/kum; deniz deÄŸiÅŸmez), Bina ekle; katman aÃ§ma-kapama.
- v2 veri biÃ§imi: `MAPOV[k]={b:[binalar], n:[[tÃ¼r,x,z,v?]] (tree/rock/dead/scrap; v: 0-1 meÅŸe 2-3 Ã§Ã¼rÃ¼k 4-5 huÅŸ 6-7 akasya 8-9 ladin), k:[[tÃ¼r,x,z]], p:[gÃ¶ller {x,z,rx,rz,rot,lob,ph}], t:[[satÄ±r,sÃ¼tun,uzunluk,zemin]] (tabana gÃ¶re RLE fark)}`. Anahtar yoksa o ÅŸey rastgele Ã¼retilir; varsa listeler kullanÄ±lÄ±r (region.js gÃ¶ller + `applyTerrainOV`, nature.js `placeNature` n/k).

## Bina dokulari (0.2.21)
- Motora doku destegi eklendi (engine.js): `MB.tq` dokulu kare uretir, ayri tampona (`mesh.bt`, 11 float/vertex: konum, normal, renk, uv) yazilir; `draw` once duz tamponu, sonra dokulu tamponu cizer. Tek shader, `uUseT` ile acilir. Eski meshler (duz renk) aynen calisir.
- Atlas: `tex.js` (data URI; file:// ile de calisir). Elle duzenlenmez; `python -I tools/mktex.py` ile uretilir (Pillow). Duvar karolari 16x24 px (1 m x 1 kat): duz/catlak/graffiti/sarmasik, cam/kirik cam/tahta/panjur/perde/bos pencere, kapilar (ev/market/ofis/depo/acik), yanik pencere-duvar; her biri sÄ±va ve tugla. Cati karolari 16x16 (katran, cakil, kiremit, sac, beton, tahta, moloz).
- Alfa kurali: alfa=255 piksel duvar/cati rengiyle carpilir; alfa=0 piksel kendi rengini korur (cam, kapi, tahta). Yeni karo eklemek: mktex.py'ye fonksiyon ekle, world.js buildBuilding'de adini sec.
- world.js buildBuilding: dis cephe kat kat karolanir (kat 0'da kapi, ust katlarda pencere turleri duruma gore: yikik binada kirik/bos, yanikta kor pencere). `b.seed%3==0` ya da depo ise tugla, digerleri siva. `window.TX` yoksa eski duz renkli cizime duser.
- 0.2.22: ayni atlasa zemin (cimen/toprak/yol/kaldirim/kum, hucre hash'ine gore varyant; ince karelerde 8x8 alt karo), yaprak/igne/govde ve araba karolari eklendi. Motorda `MB.thexa`/`tbox` (hexa/kutu icin dokulu surum). Agac: nature.js blobM/trunkM/ladin; araba: vehicles.js carMesh (kaput, tavan, cam, kapi; yanik araba duz kalir); zemin: world.js buildGround. Kamyon (truckMesh) henuz dokusuz.
- 0.2.23: otomatik malzeme dokusu. `MB.auto=1` olan builder'larda her `hexa/box` (en az bir kenari >0.28 m) renge gore karo alir: kahverengi -> `m_wood`, gri -> `m_stone`, digerleri -> `m_metal` (`MB.autoRect`). Buyuk yuzler `tqs` ile ~1 m karolara bolunur. auto acik: nature.js mk, base.js mk (alev haric), world.js yigin MB'leri (kamyon, prop, enkaz, cati nesneleri), interior.js ana mesh. Karakter ve kopek parcalari `auto=2` (kucuk kutular >0.14 m de dokulanir; deri tonu -> `m_skin`, zombi yesili de deri, digerleri -> `m_cloth` dokuma). Silindirler (cyl), ic mekan zemini ve isikli/emisif nesneler dokusuz kalir. Bir mesh'i dokusuz yapmak icin builder'da `mb.auto=0` ya da kutuda `{notex:1}`.
- 0.2.23 (devam): silindir yan yuzleri (`cyl`) auto'da malzeme karosu alir (kapaklar duz); ic mekan zemini `flq` ile tur'e gore doku (ev: f_plank, market: f_tile, ofis: f_carpet, depo: f_conc); alev `m_flame` dokulu. Dokusuz kalan: silindir kapaklari, cam, rug/kucuk dekor quad'lari.

## Kamplar ve 3D gezinti (0.2.24)
- `camps.js`: harita dÃ¼zenleyicideki "Kamp ekle" aracÄ±nÄ±n kamp tÃ¼rleri (5 seviye, 13 Ã§eÅŸit) ve yerleÅŸimleri. Veri: `MAPOV[bÃ¶lge].c=[[tÃ¼r,x,z,yaw]]`. DÃ¼zenleyici ve oyun aynÄ± `campLayout()` fonksiyonunu kullanÄ±r.
- TÃ¼rler: Sv1 tek, avci Â· Sv2 gezgin, pusu(dÃ¼ÅŸman) Â· Sv3 surv, nobet(silahlÄ± nÃ¶betÃ§i), hurda Â· Sv4 karakol(dÃ¼ÅŸman), koy, devriye(nÃ¶betÃ§i) Â· Sv5 kale(dÃ¼ÅŸman), asker(dÃ¼ÅŸman), sehir. Renk: yeÅŸil zararsÄ±z, sarÄ± nÃ¶betÃ§i (7.5 m'de uyarÄ±r, yaklaÅŸÄ±rsan saldÄ±rÄ±r), kÄ±rmÄ±zÄ± dÃ¼ÅŸman (11 m).
- KampÃ§Ä±lar `zombies` dizisine `human:true, ai:'guard', cg:grup` olarak oyuncu 46 m yaklaÅŸÄ±nca eklenir (`ovCampTick`). `ai:'guard'` olduÄŸunda yerinde durur; grup uyarÄ±lÄ±nca hepsi `hostile` olur (`campAlert`). `gun:1` olanlar tabancayla 11 m'den ateÅŸ eder (`ovCampAI`). BÃ¶lge yeniden Ã¼retilince kampÃ§Ä±lar da yeniden doÄŸar (kalÄ±cÄ± deÄŸil).
- Kamp kasalarÄ± seviyeye gÃ¶re ganimet verir (`CAMPLOOT`). Yeni prop tÃ¼rleri: sandbag, tower, flag, btent, lean, rack, logs (`CAMPMESH`, nature.js buildProps'tan Ã§aÄŸrÄ±lÄ±r).
- Kamp yarÄ±Ã§apÄ±ndaki aÄŸaÃ§/kaya/toplanabilir Ã¼retilmez (nature.js `inPlot`, `OVN`, `OVK`).
- EditÃ¶r: "3D gez" dÃ¼ÄŸmesi oyunu `?harita=yerel&gez=bÃ¶lge,x,z` ile aÃ§ar: o bÃ¶lgeyi o noktada yÃ¼kler, kayÄ±t yapmaz, zombiler gÃ¶rmez. SeÃ§ili nesne varsa onun yanÄ±nda, yoksa ekran ortasÄ±nda baÅŸlar.

## Burgazada yeniden tasarÄ±m (0.2.26)
- Ada bÃ¶lgesi 104 â†’ 192Ã—192. KÄ±yÄ±, yollar, binalar, iskeleler OpenStreetMap'ten (Â© OpenStreetMap contributors, ODbL). Ã–lÃ§ek â‰ˆ 10.6 m/hÃ¼cre. Eski ada tasarÄ±mÄ± (placeTown: kulÃ¼p, kilise, harabe dÃ¼kkÃ¢nlar, rastgele evler) tamamen silindi.
- `tools/osm2isle.py` (girdi: `tools/burgaz_osm.json`, `tools/burgaz_poi.json`; `tools/isle_tail.js` sabit kÄ±sÄ±m) `isle.js` Ã¼retir: `ISLM` (192Ã—192 maske), `ISLP` (pz ana iskele z, jz ikinci iskele z, pc baÅŸlangÄ±Ã§ noktasÄ±), `ISLO` (varsayÄ±lan bina listesi `b` ve zemin `t`). `mapov.js` iÃ§inde ada kaydÄ± varsa o kullanÄ±lÄ±r; zemin iÃ§in Ã¶nce ISLO.t sonra MAPOV.t uygulanÄ±r.
- Ana iskele gerÃ§ek Burgazada Vapur Ä°skelesi'nin konumunda (doÄŸu kÄ±yÄ±). Ikinci iskele (`jetty`, camps.js CAMPMESH) ana iskelenin 17 hÃ¼cre kuzeyinde: iskeleden karaya Ã§Ä±kÄ±nca saÄŸda.
- Binalar 4 hÃ¼crelik bloklara kÃ¼melenir (186 bina; 3Ã—3 â€“ 5Ã—4), kat sayÄ±sÄ± OSM'den, bazÄ± adlÄ± yerler (mÃ¼ze, okul, restoran) dÃ¼kkÃ¢n adÄ± alÄ±r. Orman bÃ¶lgesi (`2`): kÄ±yÄ±dan â‰¥5 hÃ¼cre, bina/yoldan â‰¥3 hÃ¼cre uzak.
- AÄŸaÃ§ Ã¼retimi: ada yollarÄ± ve kasaba Ã§evresinde seyrek (yalnÄ±z orman hÃ¼crelerinde sÄ±k).
- `?harita=yerel&gez=...` artÄ±k Ã¶nce `setWorldSeed(WSEED0)` Ã§aÄŸÄ±rÄ±r (editÃ¶rle aynÄ± bÃ¶lge numaralarÄ±).
- Bayraktepe (0.2.27): OSM zirvesi (157 m) hÃ¼cresi ISLP.fl; orada iki direkte 6Ã—4 m, iki yÃ¼zlÃ¼ TÃ¼rk bayraÄŸÄ± (flag, camps.js CAMPMESH). Ã‡evresinde 9 hÃ¼cre bina ve 7 hÃ¼cre aÄŸaÃ§ yok.

## EditÃ¶r eklentileri (0.2.28)
- **Yol Ã§iz** (harita.html): sÃ¼rÃ¼kleyerek dÃ¼z yol; geniÅŸlik 1â€“10, kaldÄ±rÄ±m var/yok. Yeni veri yok, mevcut zemin (`t`) yazÄ±lÄ±r (1 yol, 2 kaldÄ±rÄ±m). Diyagonal yollar kare Ä±zgarada basamaklÄ± Ã§Ä±kar.
- **NPC ekle**: `MAPOV[k].u=[[x,z,yaw,ad,"cÃ¼mle|cÃ¼mle",gÃ¶rÃ¼nÃ¼m]]`. GÃ¶rÃ¼nÃ¼m = CAMPJ anahtarÄ± (hat, zey, cem, mur, ali). Oyunda `placeUNPC` (camps.js) kamp-tipi NPC'yi `CAPT`'a koyar; dokununca `campTalk` -> `q.say` varsa `cdSeq` ile sÄ±rayla konuÅŸur. SaldÄ±rmaz, hareket etmez.
- **Ä°Ã§ mekÃ¢n dÃ¼zenle** (bina panelinde): `bina.fu=[[tÃ¼r,x,z,dÃ¶n]]` eÅŸyalar (`INTFU`, interior.js: yatak, masa, sandalye, dolap, raf, kasa, koltuk, buzdolabÄ±, tezgÃ¢h; bazÄ±larÄ± yaÄŸmalanabilir), `bina.fe=1` tÃ¼re Ã¶zel varsayÄ±lan eÅŸyalarÄ± kapatÄ±r. `placeOV` bu alanlarÄ± taÅŸÄ±r. KapÄ± Ã¶nÃ¼ (alt orta) boÅŸ bÄ±rakÄ±lÄ±r; oraya konan eÅŸya oyunda atlanÄ±r.
- Test kancalarÄ±: `MZ.ent(binaNo)`, `MZ.talk(i)`, `MZ.cpt()`.

## BaÅŸlangÄ±Ã§ yolu: 6 kamp, 5 NPC, yan gÃ¶revler (0.2.29)
- `mapov.js` artÄ±k gerÃ§ek veri taÅŸÄ±yor: bÃ¶lge 6 (Sessiz Vadi, baÅŸlangÄ±Ã§, 136x136; oyuncu (72,129)'da doÄŸar, ÅŸehir kuzeybatÄ±da 0-44 x 0-32). YalnÄ±zca `c` (kamplar) ve `u` (NPC) var; bina/aÄŸaÃ§/zemin yine rastgele Ã¼retilir (dÃ¼zenleyici bÃ¶lgeyi aÃ§Ä±nca eksik anahtarlarÄ± tabandan doldurur, dÄ±ÅŸa aktarÄ±nca hepsini yazar).
- Kamplar (sÄ±ra = `c` indeksi): 0 AvcÄ± SÄ±ÄŸÄ±naÄŸÄ± (56,112), 1 Gezgin KampÄ± (44,92), 2 Haydut Pususu (60,72, dÃ¼ÅŸman), 3 NÃ¶betÃ§i KampÄ± (28,62), 4 HurdacÄ± KampÄ± (58,48), 5 Hayatta Kalanlar KampÄ± (24,46). UÃ§ak enkazÄ± (77,107) civarÄ±nda; kampÄ± oraya koyma (START_CRATE sabit tohumda aynÄ± yerde).
- NPC gÃ¶revleri (`u` 7. eleman, `uQuest` game.js): `t:'bring'` eÅŸya getir, `t:'clear'` kamp temizle (`cid` = `c` indeksi). Durum `tutS.uq['bÃ¶lge:id']` (0 yok, 1 kabul, 2 bitti), temizlenen kamplar `tutS.cc['bÃ¶lge:kampNo']`: temizlenmiÅŸ kamp bÃ¶lgeye dÃ¶nÃ¼nce yeniden doÄŸmaz. KayÄ±tta saklanÄ±r (tutS).
- GÃ¶revler: Recep 5 odun; Selma pusuyu temizle; KazÄ±m 1 bandaj + 1 su; Sabri 3 kumaÅŸ + 4 Ã§ivi; Nuray 3 su (radyo ipucu verir).
- Test: `?gez=6,x,z` ile aÃ§; gÃ¶mÃ¼lÃ¼ tarayÄ±cÄ± paneli gizliyken oyun kareleri ilerlemez (kamplar doÄŸmaz), `mcp__ccd_view__show_pane preview` ya da ekran gÃ¶rÃ¼ntÃ¼sÃ¼ al. Kancalar: `MZ.kcg()` (kamp Ã¼yelerini Ã¶ldÃ¼r), `MZ.cgs()`, `MZ.uq()`.
## Kimlik akÄ±ÅŸÄ± (0.2.30): personel dosyasÄ± + Kurt-1 doÄŸrulamasÄ±
- Enkazda "Ben kimdim ben?" sahnesi artÄ±k tetiklenmiyor (kahraman kim olduÄŸunu biliyor). `whoUpdate` yalnÄ±zca `look.job<0` iken Ã§alÄ±ÅŸÄ±r; meslek artÄ±k giriÅŸte seÃ§ildiÄŸi iÃ§in atlanÄ±r. Enkaz yine bÄ±Ã§ak/kumaÅŸ/telefon veriyor. `openWho/finishWho` eski kayÄ±tlar iÃ§in duruyor.
- Yeni oyun/Ã–ÄŸretici: Ã¶nce **Gizli personel dosyasÄ±** ekranÄ± (`openFile`, create paneli, meslek ve hikÃ¢ye gizli, buton "DosyayÄ± onayla": ad, cinsiyet, ten, saÃ§). Sonra helikopter giriÅŸi baÅŸlar, `window.IVH` ile giriÅŸ donar ve `introVerify` Kurt-1 doÄŸrulamasÄ±nÄ± gÃ¶sterir: "Sesimi alÄ±yor musun?" â†’ "Eski gÃ¶revin neydi?" (6 meslek) â†’ "DoÄŸrulandÄ±â€¦" â†’ "Tek yakÄ±nÄ±n Atlas, kardeÅŸin." Bitince giriÅŸ (vo_aâ€¦) kaldÄ±ÄŸÄ± yerden sÃ¼rer. Metin yalnÄ±zca yazÄ±; ses kaydÄ± yok (SFX 'radyo2' Ã§alar).
- finishIntro balonu: "Vadiâ€¦ Telsiz sustu. Ã–nce hayatta kalmalÄ±yÄ±m."
## MERKEZ animasyonu (0.2.31)
- Yeni oyun/Ã–ÄŸretici: Ã¶nce `merkezIntro` (game.js): siyah ekran, tarama Ã§izgileri, daktilo yazÄ±sÄ±yla MERKEZ ÅŸifreli hat konuÅŸmasÄ± (~20 sn, "GEÃ‡ â€º" tuÅŸu), sonra personel dosyasÄ± ekranÄ±. Merkez (devletin komuta yeri) ile Ana Merkez (bilim kenti) karÄ±ÅŸabilir; gerekirse KarargÃ¢h yapÄ±lÄ±r.
- Kurt-1 doÄŸrulamasÄ± beklerken (`window.IVH`) arkada artÄ±k havadan harita yerine helikopter kesiti (`cutDraw`) gÃ¶rÃ¼nÃ¼r.
## Meslek seÃ§imi geri geldi (0.2.32)
- Personel dosyasÄ± ekranÄ± artÄ±k eski karakter seÃ§me ekranÄ±: ad, cinsiyet, ten, saÃ§ ve **meslek listesi** (hikÃ¢ye, artÄ± ve eksi yetenekler gÃ¶rÃ¼nÃ¼r). Kurt-1 doÄŸrulamasÄ± artÄ±k soru sormaz: seÃ§ilen mesleÄŸi teyit eder ("Kimlik doÄŸrulamasÄ±: Askerâ€¦").
- MERKEZ animasyonu: ekran baÅŸtan opak (sahne gÃ¶rÃ¼nmez), Ã§Ä±kÄ±ÅŸta Ã¶nce dosya ekranÄ±nÄ±n kamerasÄ± hazÄ±rlanÄ±r sonra perde kalkar. Dosya ekranÄ±nda (state 'create') NPC isim yazÄ±larÄ± Ã§izilmez.
- NPC konuÅŸma alanÄ± `q.ln` (eskiden `q.say`; `q.say` CAPT konuÅŸma balonu iÃ§in ayrÄ±lmÄ±ÅŸ).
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

## 0.2.45 - ANA GOREV paneli (mainQ): ogretici sonrasi gunluk hedefin yerine; zincir Hatice > Cemal > Hapishane (Kemal, gizli oda, Atlas notu) > Liman (Tarkan Kaptan, seviye 15, tekne tamiri) > Burgaz adasi (tutS.arr). Sonu acik. Ucak enkazi = Atlas'in ucagi: telefonda son mesaj kuzey kampi gosterir. Kurt-1 telsizi kuzeydeki dumani soyler. Cemal metni Liman laboratuvari yerine hapishane + Kaptan.
Ogretici sirasi (0.2.45): dal/tas, balta, odun, zombi, gurultu(egil), mizrak, kazma, konserve, su, ates, kaynat, tavuk, harita, baraka, iceri gir, sehir, ara, kamp. Ana Merkez ada DEGIL: ayri harita olacak (Burgaz adasi sadece ara durak). Olu kod: look.job<0 'kimdim ben' sahnesi ve ILK HEDEF enkaz yazisi hic calismiyor (eski kayitlar icin birakildi).
FIRLATILAN MIZRAK (0.2.45): mizrak secili iken FIRLAT butonu (#thr) / F tusu. Duz ucar (28 b/s, menzil 9), zombiye 2.2x hasar, saplanir (STK); zombi olunce ya da menzil/duvar sonunda yere duser (tutS.gsp, kayda girer); uzerinden gecince otomatik geri alinir. Her atis dayanikliligi 2 dusurur. Binada atilmaz. Test kancalari: MZ.sp, MZ.zo, MZ.pz, MZ.mq, MZ.ts.

Mizrak firlatma SESSIZ: gurultu (noiseAt) ve savurma sesi yok; zombileri cekmez. Yalniz isabet sesi (zhit) kalir.

Giris (Merkez ekrani) yeni acilis: SEN: Merkez, beni duyuyor musunuz? Atlamak icin izin istiyorum. > MERKEZ: Tam zamanında. Hat güvenli, seni net duyuyorum. 'Saha gorevlisi' hitabi kaldirildi. Replik turu 's' mavi renk. Sen repligi icin ses kaydi hala bekliyor (vo_*.mp3 duzeni).
Merkez sonuna eklendi: MERKEZ: Atlama izni onaylandi. Bol sans.

## 0.2.46 - Giris (Merkez) metni: SEN atlama izni istegi, Merkez cevabi ve izin onayi.

## 0.2.47 - Radyo yan gorevi (Ara: Apartman Bodrumu) artik yalniz Hatice ile konusulduktan sonra (tutS.cmp) baslar; oyun basinda tek gorev ANA GOREV (Kuzeydeki kampa git). Meslek gorevi radyodan sonra geldigi icin o da sonra.

0.2.47 GOREV ZINCIRI (mainQ, tek panel): Hatice(cmp) > radyo bul (rq yan gorevi panelde ana gorev adimi) > radyoyu ac (atlas) > Cemal(cem) > meslek sandigi (jq0 artik cem ile tetiklenir, rq===2 degil) > silah hazirla (mizrak ya da dmg>=1.7/silah) > Hapishane Kemal(kemal) > gizli oda Atlas notu(dnot) > Liman: Tarkan Kaptan (seviye 15 + odun8/kumas4/civi10, panel eksikleri ve Ali takasi/Zeynep ipucunu yazar) > tekneyle Burgaz (arr). Eski MESLEK GOREVI ve YAN GOREV paneli dgShow'dan kaldirildi. Hatice radyo ipucu verir. Not: ada adi sabit 'Burgaz' ve RNAMES[5] da 'Burgaz' (bazi dunya tohumlarinda ayni isim).

## 0.2.48 - STEAMPUNK SILAHLAR (TOOLS rng:1, act() basinda rngFire): Zipkin Atici (zip; mermi 'zipkin', SPF ty:'zip' 42 b/s menzil 16, dmg 4.2, saplanir, yerden geri alinir %25 kirilir, sessiz), Buharli Civi Atar (nail; civi + basinc P.bas, ateşin yaninda hizli dolar, dmg 1.5/atis, dusuk ses), Semaver Alev Atar (flame; yakit odun, P.fuel 24/odun, koni 3.5, yanma z.burn 3.2s, basili tut = holdAct tekrar). Yeni malzemeler: boru, disli, bakir (hurda %42, araba/kamyon yagma, boru/disli demirden atolyede de yapilir; bakir sadece bulunur). Tarifler hepsi tezgah (bench), seviye 3-6. Elde modeller chars.js MESH.tool, ikonlar icon0 shapes/tl. Silah olarak rng:1 sayilir (mainQ silah kontrolu); autoHit rng silahlarda kapali.

## 0.2.49 - Giris: inis pususu, Murat, Elif gorevi
- Yeni oyun: inis noktasinda 14 zombi (hp 6), elde tabanca + 2 sarjor. Mermi bitince (ya da 75 sn) Murat zipkin atici ile gelip temizler, sohbet eder (AMB, ambStart/ambTick/ambTalk). Pusu sirasinda can %28 altina inmez.
- Murat kardesi Elif'i (8 yas, Hatice'nin kizi) arar: tutS.elf 1=kabul, elfH=Hatice konustu, 2=bulundu (Elif takip eder), 3=teslim. Elif kamp bolgesinde en yakin agacin yaninda saklanir (elifPlace, region.js sonunda cagrilir); yere yakin mesafede kucuk ayak izi (FPR, drawFoot), buyuk iz yanlis yol.
- ANA GOREV: elf<3 iken Elif basamaklari, sonra eski zincir (Hatice > radyo > Cemal ...). Hatice Atlas konusmasi Elif teslim edilince baslar.
- Tabanca gerekcesi: devlet vadiye silah sokmamis. Mermi/sarjor URETILEMEZ: Mermi Dok tarifi ve Ali'nin deri>mermi takasi silindi. Susturucu (pet sise x2 + bos konserve + bez) tek uretilen sey.
- Kamp sandiklarindan tabanca kaldirildi; hapishane arac tabancasi 1 sarjor, Askeri Sandik 8 mermi.
- Kanama: sans %5 (insan %12), sure 18 sn.
- chars.js drawChar: c.sc ile boy olcegi (Elif .62).
- Test kancalari: MZ.amb(), MZ.adv(n,dt), MZ.er(k), MZ.sk(), MZ.cap().
## 0.2.121 - Erisim kodu kapisi kaldirildi: kodlar.js bos (KODLAR=[]), kapi acik. Geri acmak icin python kod-uret.py <adet>.
