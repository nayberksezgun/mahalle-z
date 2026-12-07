# Mahalle Z — proje notları

Dikey mobil zombi hayatta kalma oyunu. Özel mini WebGL 1.0 motoru, derleme/paket yok: `index.html` dosyasını açmak yeter (olmazsa klasörde `python -m http.server`).

## Dosyalar (yükleme sırası index.html'deki gibi)
- engine.js: WebGL motoru (mesh builder MB, matrisler, E.draw, sis, ağaç/oyuncu dither gizleme)
- world.js: ızgara dünya (N=64, şehir CITY=44, orman FOREST_Z=32), yollar, binalar, PC (başlangıç), PONDC (gölet), SIGN (şehir tabelası)
- vehicles.js: araba/tır meshleri
- nature.js: ağaç, kaya, dal/taş/mantar yerden toplananlar, gölet, başlangıç sandığı (START_CRATE)
- chars.js: karakter ve zombi çizimi (drawChar, eğilme pozu CRV=1/2/3), alet meshleri
- base.js: üs parçaları (çit, ateş, tezgah, bostan, yatak), yerleştirme, çit otomatik yanaşma game.js'te
- interior.js: bina içleri ve ev içi (makeHome; kulübe 9x7, taş ev 11x8)
- main.js: render döngüsü, kameralar (menu/create/intro/oyun)
- audio.js: WebAudio sesleri (SFX.play/tick); müzik YOK, sadece efekt + ortam
- game.js: oyun mantığı, menüler, tarifler (RECIPES/BUILDS/ITEMS), öğretici (TUT), yabancı olayı, ölüm sıfırlama (resetGame), window.MZ test API

## Test
Playwright + headless Chrome ile; window.MZ içinde test kancaları var (finishIntro, give, addTool, eh, pl...). window.MZhold=true giriş animasyonunu dondurur.

## Yapılacak
- Karakter yetenekleri (her karaktere 1, kullanıcı yazacak)
- Eşya açıklamalarının kullanıcı tarafından düzenlenmesi (game.js: ITEM_DS, TOOL_DS)
