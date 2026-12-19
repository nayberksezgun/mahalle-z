# NAS için not (Godot birleştirme)

1. Godot kaynağı artık bu klasörde (`godot-proje/`). Tek kaynak burası. Kendi ayrı kopyanda çalışmayı bırak.
2. Önce kendi sicil formu / karakter ekranı değişikliklerini (menu.gd vb.) bu klasördeki dosyalara taşı, sonra commit et. Taşımadan buradan Godot yayını yapma, ben de yapmıyorum.
3. Sayı kutuları (eksik karakter) düzeltmesi bu klasörde hazır:
   - `varliklar/font/Simge.ttf`
   - `kodlar/hud.gd` içinde `SIMGE` sabiti ve `yazi_tipi` / `piksel_tipi` / `isim_tipi` fonksiyonlarındaki `fallbacks` satırları
   Sicil formundaki ✗ ✓ ← ⚙ gibi karakterler için aynı yedek yazı tipi kullanılmalı.
4. Bölge `.glb` dosyaları repoda yok; `uretim-araclari/export*.js` ile üretilir.
