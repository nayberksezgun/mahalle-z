extends Node
## Bölgelerdeki özel binalar: karakol, eczane (Korkuteli), ilkokul (Panematikos), benzinlik (Fabrika).
## Eski haritadaki yapı gölgelendiricide kesilir (susler.gd maskesi), yerine varliklar/yeni_binalar.glb'deki model konur.
## Dış modeller: uretim-araclari/bina_model.py · içler: ic_yeni.gd
const GLB := "res://varliklar/yeni_binalar.glb"
## x,z: kapının önü (ön cephe) · en,boy: taban · sil: haritadan kesilecek alan · eski: yerini aldığı binanın kapısı · yik: yerini aldığı yıkıntı
const YER := {
	"korkuteli": [
		{"id": "karakol", "x": 73.25, "z": 29.0, "en": 7.5, "boy": 5.0, "sil": [], "nm": "Karakol", "type": "ofis", "W": 10, "D": 8, "bi": 900, "tabut": 2,
			"loot": [["silahDolap", "Silah Dolabı"], ["kanit", "Kanıt Dolabı"], ["cabinet", "Dosya Dolabı"], ["cabinet", "Dosya Dolabı"], ["drawer", "Masa Çekmecesi"], ["medkit", "İlk Yardım Dolabı"]]},
		{"id": "eczane", "x": 23.5, "z": 45.0, "en": 5.0, "boy": 3.0, "sil": [20.7, 41.7, 26.3, 45.9], "eski": [23.5, 45.0], "nm": "Eczane", "type": "market", "W": 9, "D": 8, "tabut": 1,
			"loot": [["eczaRaf", "İlaç Rafı"], ["eczaRaf", "İlaç Rafı"], ["eczaRaf", "İlaç Rafı"], ["shelf", "Raf"], ["medkit", "İlaç Dolabı"], ["bakkalBuz", "Buzdolabı"], ["bakkalKasa", "Kasa"]]},
	],
	"panematikos": [
		{"id": "okul", "x": 63.5, "z": 103.0, "en": 5.0, "boy": 5.0, "sil": [60.7, 97.7, 66.3, 104.0], "eski": [63.5, 103.0], "nm": "İlkokul", "type": "ofis", "W": 9, "D": 8, "tabut": 2,
			"loot": [["okulDolap", "Öğretmen Masası"], ["okulDolap", "Okul Dolabı"], ["okulDolap", "Okul Dolabı"], ["okulDolap", "Okul Dolabı"], ["vending", "Otomat"], ["medkit", "İlk Yardım Dolabı"]]},
	],
	"fabrika": [
		{"id": "benzinlik", "x": 80.5, "z": 37.5, "en": 5.0, "boy": 2.5, "sil": [77.7, 34.7, 83.3, 39.3], "yik": [78, 35], "nm": "Benzinlik", "type": "market", "W": 9, "D": 7, "bi": 901, "tabut": 1,
			"loot": [["shelf", "Market Rafı"], ["shelf", "Market Rafı"], ["shelf", "Market Rafı"], ["toolbox", "Takım Çantası"], ["bakkalBuz", "Buzdolabı"], ["vending", "Otomat"], ["bakkalKasa", "Kasa"]],
			"pompa": [[79.1, 41.45], [81.9, 41.45]],
			"kati": [[78.8, 40.8, 79.45, 42.55], [81.55, 40.8, 82.2, 42.55], [77.7, 39.8, 78.1, 40.2], [83.0, 39.8, 83.4, 40.2], [77.7, 43.2, 78.1, 43.6], [83.0, 43.2, 83.4, 43.6], [77.3, 43.7, 77.7, 44.1]]},
	],
}

var o: Node3D
var isiklar: Array = []
var _t := 0.0


static func liste(bolge: String) -> Array:
	return YER.get(bolge, [])


## Haritadan kesilecek alanlar (susler.gd)
static func maskeler(bolge: String) -> Array:
	return liste(bolge).filter(func(b): return not b.sil.is_empty()).map(func(b): return b.sil)


## Kapısı burada olan eski binanın yerine yenisi mi kondu (eski tabelası asılmasın)
static func yerinde(bolge: String, x: float, z: float) -> bool:
	return liste(bolge).any(func(b): return b.has("eski") and absf(x - b.eski[0]) < 0.3 and absf(z - b.eski[1]) < 0.3)


## Yerini aldığı yıkıntı çizilmesin mi
static func yikik_mi(bolge: String, x: int, z: int) -> bool:
	return liste(bolge).any(func(b): return b.has("yik") and int(b.yik[0]) == x and int(b.yik[1]) == z)


func kur(oyun: Node3D) -> void:
	o = oyun
	var L := liste(o.bolge)
	if L.is_empty() or not ResourceLoader.exists(GLB):
		return
	Modeller.glb_ekle(GLB)
	for b in L:
		var t := Transform3D(Basis.IDENTITY, Vector3(b.x, 0.0, b.z))
		var ad: String = "yb_" + b.id
		Modeller.golge_ek(o._tek(ad, t, Color(0.95, 0.93, 0.9), 0.0, true), ad)
		if Modeller.var_mi(ad + "_cati"):
			Modeller.golge_ek(o._tek(ad + "_cati", t, Color(0.95, 0.93, 0.9), 0.0, true), ad + "_cati")
		if Modeller.var_mi(ad + "_isik"):
			isiklar.append([o._tek(ad + "_isik", t, Color.WHITE, 0.9, true), b.id])
		_engel(b)
		_kapi(b)


func _dikdortgen(x0: float, z0: float, x1: float, z1: float, v: int) -> void:
	for j in range(floori(z0 * 2.0 + 0.01), ceili(z1 * 2.0 - 0.01)):
		for i in range(floori(x0 * 2.0 + 0.01), ceili(x1 * 2.0 - 0.01)):
			if i >= 0 and j >= 0 and i < o.R2 and j < o.R2:
				o.engel[j * o.R2 + i] = v


func _engel(b: Dictionary) -> void:
	if b.has("yik"):
		_dikdortgen(b.sil[0] + 0.3, b.sil[1] + 0.3, b.sil[2] - 0.3, b.sil[3] - 0.3, 0)
	_dikdortgen(b.x - b.en * 0.5, b.z - b.boy, b.x + b.en * 0.5, b.z, 1)
	for k in b.get("kati", []):
		_dikdortgen(k[0], k[1], k[2], k[3], 1)


## Girilebilir bina kaydı: varsa eski binanınki değişir, yoksa yenisi eklenir
func _kapi(b: Dictionary) -> void:
	var q: Dictionary = {}
	if b.has("eski"):
		for e in o.bina_yon.liste:
			if absf(float(e.dx) - b.eski[0]) < 0.3 and absf(float(e.dz) - b.eski[1]) < 0.3:
				q = e
	if q.is_empty():
		q = {"bi": b.get("bi", 950), "dx": b.x, "dz": b.z, "ex": b.x, "ez": b.z + 0.95, "lamp": 0}
		o.bina_yon.liste.append(q)
	q.merge({"type": b.type, "nm": b.nm, "st": 0, "W": b.W, "D": b.D, "S": 8, "GW": b.W * 8, "GD": b.D * 8, "sg": "", "sgb": PackedByteArray(), "ozel": b.id}, true)
	q["loot"] = b.loot.map(func(l): return {"x": 1.0, "z": 1.0, "kind": l[0], "name": l[1], "r": 1.9, "full": true})
	q["zs"] = []
	for i in int(b.tabut):
		q.zs.append({"x": 2.0 + i, "z": 3.0, "hp": 3.0, "g": "m" if i % 2 == 0 else "f"})


## Dışarıda aranabilen yerler (benzin pompaları)
func ganimet(y: Node) -> void:
	for b in liste(o.bolge):
		for p in b.get("pompa", []):
			y.liste.append({"kind": "pompa", "x": p[0], "z": p[1], "r": 1.7, "name": "Benzin Pompası", "cont": null, "cont0": {}, "once": false, "start": false, "keep": false,
				"full": true, "cnt": 0, "nz": false, "dyn": true, "yk": "pmp%d_%d" % [int(p[0]), int(p[1])]})


## Yeni binanın yerindeki ağaç, kaya ve yerdeki eşyalar kalkar (kayıt yüklendikten sonra da çağrılır)
func temizle() -> void:
	for b in liste(o.bolge):
		var pay := 1.7 if b.has("pompa") else 0.7
		var x0: float = b.x - b.en * 0.5 - pay
		var x1: float = b.x + b.en * 0.5 + pay
		var z0: float = b.z - b.boy - 0.5
		var z1: float = b.z + (7.3 if b.has("pompa") else 1.4)
		for n in o.dugumler:
			if n.x > x0 and n.x < x1 and n.z > z0 and n.z < z1:
				if n.alive:
					_dikdortgen(n.x - 0.3, n.z - 0.3, n.x + 0.3, n.z + 0.3, 0)
				n.alive = false
				n["yok"] = true
				if n.kutuk:
					n.kutuk.queue_free()
					n.kutuk = null
		for p in o.toplananlar:
			if p.alive and p.x > x0 and p.x < x1 and p.z > z0 and p.z < b.z + 0.2:
				p.alive = false
				p["yok"] = true
		_engel(b)
	o._gorunurluk(true)


## Karakolun mavi lambası ağır ağır, eczanenin artısı titreyerek yanar
func _process(dt: float) -> void:
	if isiklar.is_empty():
		return
	_t += dt
	var g: float = o._gece()
	for q in isiklar:
		var e := 0.55 + 0.45 * sin(_t * 2.4)
		if q[1] == "eczane":
			e = 0.9 if fmod(_t, 5.0) < 3.6 or int(_t * 14.0) % 2 == 0 else 0.15
		elif q[1] == "benzinlik":
			e = 0.0 if g < 0.2 else (0.9 if int(_t * 9.0) % 13 != 0 else 0.3)
		var m: ShaderMaterial = q[0].mesh.surface_get_material(0)
		if m != null:
			m.set_shader_parameter("emit", e * lerpf(0.45, 1.0, g))
