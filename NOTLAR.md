# Mahalle Z — proje notları

Dikey mobil zombi hayatta kalma oyunu. Özel mini WebGL 1.0 motoru, derleme/paket yok: `index.html` dosyasını açmak yeter (olmazsa klasörde `python -m http.server`).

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
- audio.js: WebAudio; prosedürel sesler + yukarıdaki kütüphaneleri çözüp çalar (LB_load, AMB_load, MUS_load). Not: eski "müzik YOK" notu artık geçersiz, müzik var
- game.js: oyun mantığı, menüler, tarifler (RECIPES/BUILDS/ITEMS), öğretici (TUT), yabancı olayı, ölüm sıfırlama (resetGame), window.MZ test API

Not: ambs/musiclib/sfxlib/sounds.js base64 ses içerdiği için büyük (toplam ~3,8 MB); elle düzenlenmez, üretilip değiştirilir. Ses ekleme/kredi için `oyun-ses-muzik-kutuphanesi` skill'i var.

## Test
Playwright + headless Chrome ile; window.MZ içinde test kancaları var (finishIntro, give, addTool, eh, pl...). window.MZhold=true giriş animasyonunu dondurur.

## Git
- 2026-12-07: Git 2.56 kuruldu (winget), depo `D:\Mahalle Z\oyun` içinde başlatıldı, dal `main`, ilk commit devralınan durumu içerir. Uzak depo (remote) yok.
- Commit kimliği yalnızca bu depoya özel (local config). `.gitignore`: node_modules, *.log, .claude/
- Yeni git oturumunda PATH yoksa: `C:\Program Files\Git\cmd\git.exe`

## Yapılacak
- Karakter yetenekleri (her karaktere 1, kullanıcı yazacak)
- Eşya açıklamalarının kullanıcı tarafından düzenlenmesi (game.js: ITEM_DS, TOOL_DS)
