extends Node
## Bölgelerdeki özel binalar: karakol, eczane (Korkuteli), ilkokul (Panematikos), benzinlik (Fabrika).
## Eski haritadaki yapı gölgelendiricide kesilir (susler.gd maskesi), yerine varliklar/yeni_binalar.glb'deki model konur.
## Dış modeller: uretim-araclari/bina_model.py · içler: ic_yeni.gd
const GLB := "res://varliklar/yeni_binalar.glb"
## x,z: kapının önü (ön cephe) · en,boy: taban · sil: haritadan kesilecek alan · eski: yerini aldığı binanın kapısı · yik: yerini aldığı yıkıntı
const EV_G := [["bed", "Yatak"], ["cabinet", "Komodin"], ["wardrobe", "Gardırop"], ["kitchen", "Mutfak Dolabı"], ["fridge", "Buzdolabı"], ["crateI", "Kasa"]]
const YER := {
	"sessiz_vadi": [   # vadi kasabası: binalar haritada (veri.yer), yalnız kapı ve içi burada; yerleri veri.kapi
		{"id": "hastane", "sil": [], "nm": "Devlet Hastanesi", "type": "ofis", "W": 12, "D": 9, "bi": 910, "tabut": 4,
			"loot": [["medkit", "İlk Yardım Dolabı"], ["eczaRaf", "İlaç Dolabı"], ["eczaRaf", "İlaç Dolabı"], ["cabinet", "Hasta Dosyaları"], ["cabinet", "Hasta Dosyaları"], ["drawer", "Danışma Bankosu"], ["vending", "Otomat"]]},
		{"id": "belediye", "sil": [], "nm": "Eski Belediye", "type": "ofis", "W": 10, "D": 8, "bi": 918, "tabut": 3,
			"loot": [["telsiz", "Belediye Telsiz Odası", {"atlasKayit": 1}], ["cabinet", "Evrak Dolabı"], ["cabinet", "Evrak Dolabı"], ["cabinet", "Evrak Dolabı"], ["drawer", "Memur Masası"], ["vending", "Otomat"], ["medkit", "İlk Yardım Dolabı"]]},
		{"id": "itfaiye", "sil": [], "nm": "İtfaiye", "type": "depo", "W": 10, "D": 8, "bi": 911, "tabut": 2,
			"loot": [["toolbox", "Takım Dolabı"], ["crate", "Malzeme Sandığı"], ["crate", "Malzeme Sandığı"], ["medkit", "İlk Yardım Dolabı"], ["toolbox", "Tezgâh"]]},
		{"id": "otogar", "sil": [], "nm": "Otogar", "type": "depo", "W": 10, "D": 7, "bi": 912, "tabut": 2,
			"loot": [["durak", "Emanet Dolabı"], ["wardrobe", "Bavul"], ["wardrobe", "Bavul"], ["durak", "Bilet Gişesi"], ["drawer", "Tezgâh"]]},
		{"id": "firin", "sil": [], "nm": "Fırın", "type": "market", "W": 9, "D": 7, "bi": 913, "tabut": 1,
			"loot": [["shelf", "Ekmek Rafı"], ["bakkalRaf", "Un Rafı"], ["bakkalRaf", "Raf"], ["shelf", "Raf"], ["bakkalBuz", "Buzdolabı"], ["bakkalBuz", "Buzdolabı"], ["bakkalKasa", "Kasa"]]},
		{"id": "kahve", "sil": [], "nm": "Kahvehane", "type": "market", "W": 9, "D": 7, "bi": 914, "tabut": 2,
			"loot": [["cayRaf", "Ocak"], ["cayRaf", "Çay Rafı"], ["drawer", "Masa"], ["drawer", "Masa"], ["cayBuz", "Buzdolabı"], ["cayBuz", "Buzdolabı"], ["cayKasa", "Kasa"]]},
		{"id": "elektrik", "sil": [], "nm": "Elektrikçi", "type": "depo", "W": 9, "D": 7, "bi": 915, "tabut": 1,
			"loot": [["toolbox", "Kablo Makarası"], ["toolbox", "Malzeme Kolisi"], ["crate", "Koli"], ["cabinet", "Raf"], ["toolbox", "Tezgâh"]]},
		{"id": "apart1", "sil": [], "nm": "Daire 3", "type": "ev", "W": 11, "D": 8, "bi": 916, "tabut": 1, "loot": EV_G},
		{"id": "apart2", "sil": [], "nm": "Daire 5", "type": "ev", "W": 10, "D": 8, "bi": 917, "tabut": 2, "loot": EV_G},
		{"id": "manav", "sil": [], "nm": "Manav", "type": "market", "W": 8, "D": 7, "bi": 919, "tabut": 1,
			"loot": [["shelf", "Sebze Kasası"], ["shelf", "Raf"], ["bakkalRaf", "Raf"], ["bakkalKasa", "Kasa"]]},
		{"id": "terzi", "sil": [], "nm": "Terzi", "type": "ev", "W": 9, "D": 7, "bi": 920, "tabut": 1,
			"loot": [["wardrobe", "Kumaş Dolabı"], ["wardrobe", "Dikilmiş Elbiseler"], ["drawer", "Dikiş Masası"]]},
	],
	"korkuteli": [
		{"id": "karakol", "x": 129.5, "z": 141.6, "en": 7.5, "boy": 5.0, "sil": [], "nm": "Karakol", "type": "ofis", "W": 10, "D": 8, "bi": 900, "tabut": 2,
			"loot": [["silahDolap", "Silah Dolabı"], ["kanit", "Kanıt Dolabı"], ["cabinet", "Dosya Dolabı"], ["cabinet", "Dosya Dolabı"], ["drawer", "Masa Çekmecesi"], ["medkit", "İlk Yardım Dolabı"]]},
		{"id": "eczane", "x": 105.6, "z": 44.9, "en": 5.0, "boy": 3.0, "sil": [], "nm": "Eczane", "type": "market", "W": 9, "D": 8, "bi": 901, "tabut": 1,
			"loot": [["eczaRaf", "İlaç Rafı"], ["eczaRaf", "İlaç Rafı"], ["eczaRaf", "İlaç Rafı"], ["shelf", "Raf"], ["medkit", "İlaç Dolabı"], ["bakkalBuz", "Buzdolabı"], ["bakkalKasa", "Kasa"]]},
		{"id": "okul", "x": 126.0, "z": 44.8, "en": 5.0, "boy": 5.0, "sil": [], "nm": "İlkokul", "type": "ofis", "W": 9, "D": 8, "bi": 902, "tabut": 2,
			"loot": [["okulDolap", "Öğretmen Masası"], ["okulDolap", "Okul Dolabı"], ["okulDolap", "Okul Dolabı"], ["okulDolap", "Okul Dolabı"], ["vending", "Otomat"], ["medkit", "İlk Yardım Dolabı"]]},
		{"id": "benzinlik", "x": 143.0, "z": 139.4, "en": 5.0, "boy": 2.5, "sil": [], "nm": "Benzinlik", "type": "market", "W": 9, "D": 7, "bi": 903, "tabut": 1,
			"loot": [["shelf", "Market Rafı"], ["shelf", "Market Rafı"], ["shelf", "Market Rafı"], ["toolbox", "Takım Çantası"], ["bakkalBuz", "Buzdolabı"], ["vending", "Otomat"], ["bakkalKasa", "Kasa"]],
			"pompa": [[141.6, 143.35], [144.4, 143.35]],
			"kati": [[141.3, 142.7, 141.95, 144.45], [144.05, 142.7, 144.7, 144.45], [140.2, 141.7, 140.6, 142.1], [145.5, 141.7, 145.9, 142.1], [140.2, 145.1, 140.6, 145.5], [145.5, 145.1, 145.9, 145.5], [139.8, 145.6, 140.2, 146.0]]},
		{"id": "otogar", "x": 109.0, "z": 141.6, "en": 10.0, "boy": 3.5, "sil": [], "nm": "Otogar", "type": "depo", "W": 10, "D": 7, "bi": 904, "tabut": 2,
			"loot": [["durak", "Emanet Dolabı"], ["wardrobe", "Bavul"], ["wardrobe", "Bavul"], ["durak", "Bilet Gişesi"], ["drawer", "Tezgâh"]]},
		{"id": "firin", "x": 86.4, "z": 119.2, "en": 5.0, "boy": 4.0, "sil": [], "nm": "Fırın", "type": "market", "W": 9, "D": 7, "bi": 905, "tabut": 1,
			"loot": [["shelf", "Ekmek Rafı"], ["bakkalRaf", "Un Rafı"], ["bakkalRaf", "Raf"], ["shelf", "Raf"], ["bakkalBuz", "Buzdolabı"], ["bakkalBuz", "Buzdolabı"], ["bakkalKasa", "Kasa"]]},
		{"id": "kahve", "x": 72.0, "z": 119.2, "en": 6.0, "boy": 4.0, "sil": [], "nm": "Kahvehane", "type": "market", "W": 9, "D": 7, "bi": 906, "tabut": 1,
			"loot": [["cayRaf", "Ocak"], ["cayRaf", "Çay Rafı"], ["drawer", "Masa"], ["drawer", "Masa"], ["cayBuz", "Buzdolabı"], ["cayBuz", "Buzdolabı"], ["cayKasa", "Kasa"]]},
		{"id": "elektrik", "x": 103.2, "z": 119.2, "en": 6.0, "boy": 4.0, "sil": [], "nm": "Elektrikçi", "type": "depo", "W": 9, "D": 7, "bi": 907, "tabut": 1,
			"loot": [["toolbox", "Kablo Makarası"], ["toolbox", "Malzeme Kolisi"], ["crate", "Koli"], ["cabinet", "Raf"], ["toolbox", "Tezgâh"]]},
	],
	"panematikos": [
		{"id": "okul", "x": 84.2, "z": 101.4, "en": 5.0, "boy": 5.0, "sil": [], "nm": "İlkokul", "type": "ofis", "W": 9, "D": 8, "tabut": 2,
			"loot": [["okulDolap", "Öğretmen Masası"], ["okulDolap", "Okul Dolabı"], ["okulDolap", "Okul Dolabı"], ["okulDolap", "Okul Dolabı"], ["vending", "Otomat"], ["medkit", "İlk Yardım Dolabı"]]},
	],
	"fabrika": [
		{"id": "benzinlik", "x": 92.0, "z": 131.0, "en": 5.0, "boy": 2.5, "sil": [], "nm": "Benzinlik", "type": "market", "W": 9, "D": 7, "bi": 901, "tabut": 1,
			"loot": [["shelf", "Market Rafı"], ["shelf", "Market Rafı"], ["shelf", "Market Rafı"], ["toolbox", "Takım Çantası"], ["bakkalBuz", "Buzdolabı"], ["vending", "Otomat"], ["bakkalKasa", "Kasa"]],
			"pompa": [[90.6, 134.95], [93.4, 134.95]],
			"kati": [[90.3, 134.3, 90.95, 136.05], [93.05, 134.3, 93.7, 136.05], [89.2, 133.3, 89.6, 133.7], [94.5, 133.3, 94.9, 133.7], [89.2, 136.7, 89.6, 137.1], [94.5, 136.7, 94.9, 137.1], [88.8, 137.2, 89.2, 137.6]]},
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
	if o.veri.has("kapi"):
		isiklar.clear()
		for b0 in liste(o.bolge):
			if o.veri.kapi.has(b0.id):
				_kapi(b0)
		return
	var L := liste(o.bolge)
	var dosya: String = GLB
	if L.is_empty() or not ResourceLoader.exists(dosya):
		return
	Modeller.glb_ekle(dosya)
	if o.bolge == "korkuteli":
		Modeller.glb_ekle("res://varliklar/sehir.glb")
	for b in L:
		var t := Transform3D(Basis.IDENTITY, Vector3(b.x, 0.0, b.z))
		var ad: String = "yb_" + b.id
		var mi: MeshInstance3D = o._tek(ad, t, Color(0.95, 0.93, 0.9), 0.0, true)
		Modeller.golge_ek(mi, ad)
		preload("res://kodlar/sehir.gd").pencere(mi)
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
		var kp: Array = o.veri.kapi[b.id] if o.veri.has("kapi") else [b.x, b.z, b.x, b.z + 0.95]
		q = {"bi": b.get("bi", 950), "dx": kp[0], "dz": kp[1], "ex": kp[2], "ez": kp[3], "lamp": 0}
		o.bina_yon.liste.append(q)
	q.merge({"type": b.type, "nm": b.nm, "st": 0, "W": b.W, "D": b.D, "S": 8, "GW": b.W * 8, "GD": b.D * 8, "sg": "", "sgb": PackedByteArray(), "ozel": b.id}, true)
	q["loot"] = b.loot.map(func(l): return {"x": 1.0, "z": 1.0, "kind": l[0], "name": l[1], "r": 1.9, "full": not (l.size() > 2 and l[2].has("atlasKayit") and o._bayrak.has("rec1")), "cont": l[2] if l.size() > 2 else null})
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
	if o.veri.has("kapi"):
		return
	for b in liste(o.bolge):
		var pay := 1.7 if b.has("pompa") else 0.7
		var x0: float = b.x - b.en * 0.5 - pay
		var x1: float = b.x + b.en * 0.5 + pay
		var z0: float = b.z - b.boy - 0.5
		var z1: float = b.z + (7.3 if b.has("pompa") else 1.4)
		for n in o.dugumler:
			if n.x > x0 and n.x < x1 and n.z > z0 and n.z < z1:
				if n.alive:
					_dikdortgen(n.x - 0.35, n.z - 0.35, n.x + 0.35, n.z + 0.35, 0)
					o._dugum_ek_ac(n)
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
		elif q[1] in ["hastane", "otogar"]:   # titrek saçak lambası
			e = 0.0 if g < 0.2 else (0.9 if int(_t * 7.0 + q[0].position.x) % 17 != 0 else 0.25)
		var m: ShaderMaterial = q[0].mesh.surface_get_material(0)
		if m != null:
			m.set_shader_parameter("emit", e * lerpf(0.45, 1.0, g))
