# Mahalle Z Yeni (kopya)

- Eski oyun: `godot/` (yayın) ve `godot-proje/` (kaynak). Dokunulmaz.
- Yeni kopya: `godot-yeni/` (yayın, nayberksezgun.github.io/mahalle-z/godot-yeni/) ve `godot-yeni-proje/` (kaynak).
- Yeni kopyanın proje adı "Mahalle Z Yeni": kayıtlar eski oyundan ayrı.
- Bölge paketleri (`*.pck`) eski oyunun klasöründen (`../godot/`) indirilir; kopyalanmadı.
- Yayın: `godot --headless --path godot-yeni-proje --export-release Web <cikti>/index.html`, sonra `index.*` dosyalarını `godot-yeni/` içine koy.
- Karakter denemesi (Blender, itfaiyeci): `arsiv/itf_blender/`, şu an oyunda kapalı.
- Hedef görünüm: düşük poligon, boyalı doku, piksel değil. Karakter için Gemini görseli -> 3D (.glb) -> Blender'da kemik/animasyon planlanıyor.
