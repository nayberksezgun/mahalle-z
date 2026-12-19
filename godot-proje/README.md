# Mahalle Z — Godot projesi (tek kaynak)

Bu klasör Godot 4.8 projesinin kaynağıdır. Herkes bu klasörde çalışır; ayrı kopya tutulmaz.

- Büyük bölge dosyaları (`varliklar/*_1.glb`, `*_2.glb`...) repoda yok (yüzlerce MB). Web dünyasından `uretim-araclari/export*.js` ile üretilir.
- Yayın: Godot ile Web'e dışa aktar, çıktıyı `../godot/` içine kopyala.
- Yayınlamadan önce `git pull` yap; başkasının değişikliğini ezme.
- Bölge pck dosyaları `../godot/*.pck` olarak zaten yayında.
