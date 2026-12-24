extends RefCounted
## Girilebilen binaların yeni içi. Her bina kendi tohumuyla kurulur: yerleşim, duvar kâğıdı, zemin, eşya farklıdır.
## Ganimet noktaları (sayı ve sıra) eski veriyle aynıdır; yalnız yerleri yeni yerleşime taşınır.
const KUTU := preload("res://kodlar/kutu.gd")
const IS := Color("#1d1a18")

var b: Dictionary
var W := 8.0
var D := 7.0
var tur := "ev"
var yan := false            # yanmış bina
var rng := RandomNumberGenerator.new()
var dolu: Array = []        # [x0,z0,x1,z1] çarpışma
var esya: Array = []        # [ad, yön, x0,z0,x1,z1, ek]
var yer: Array = []         # ganimet yerleri (Vector2)
var ayna := false
var K                       # ana mesh
var P                       # parlayan (pencere, ekran)
var tema: Dictionary = {}


static func tur_bul(q: Dictionary) -> String:
	var nm := str(q.nm) if q.nm != null else ""
	match str(q.type):
		"ev":
			return "kapici" if nm.begins_with("Kap") else ("bodrum" if nm.begins_with("Apart") else "ev")
		"market":
			if nm.begins_with("Çay O"): return "cay"
			if nm == "Berber": return "berber"
			if nm == "Kasap": return "kasap"
			if nm.contains("Eczane"): return "eczane"
			for k in ["Cafe", "Restoran", "Çay Bah", "Yani", "Köşe", "Kardeş", "Çardak", "Akasya", "Yasemin", "Sahil", "Ergün", "Kahve"]:
				if nm.contains(k): return "lokanta"
			return "bakkal"
		"ofis":
			if nm == "Karakol": return "karakol"
			if nm.contains("Hastane"): return "hastane"
			if nm == "Eski Belediye": return "belediye"
			if nm.contains("Okul") or nm.contains("okul"): return "okul"
			return "ofis"
		"depo":
			if nm.begins_with("Dolmuş") or nm == "Otogar": return "durak"
			if nm.begins_with("Balık"): return "balikci"
	return "depo"


## Yerleşimi kurar ve bina verisini (çarpışma, ganimet, zombi yerleri) günceller
func hazirla(q: Dictionary, bolge: String) -> void:
	b = q
	W = float(b.W)
	D = float(b.D)
	yan = int(b.st) == 2
	tur = tur_bul(b)
	rng.seed = hash("%s:%d" % [bolge, int(b.bi)])
	ayna = rng.randf() < 0.5
	_tema()
	match tur:
		"ev", "kapici": _ev()
		"bodrum": _bodrum()
		"bakkal", "eczane": _bakkal()
		"cay", "lokanta": _cay()
		"berber": _berber()
		"kasap": _kasap()
		"ofis": _ofis()
		"okul": _okul()
		"karakol": _karakol()
		"hastane": _hastane()
		"belediye": _belediye()
		_: _depo()
	if ayna:
		for e in esya:
			var t: float = e[2]
			e[2] = W - e[4]
			e[4] = W - t
			e[1] = {"s": "r", "r": "s"}.get(e[1], e[1])
		for r in dolu:
			var t2: float = r[0]
			r[0] = W - r[2]
			r[2] = W - t2
		for i in yer.size():
			yer[i] = Vector2(W - yer[i].x, yer[i].y)
	# fazladan kasalar: boş yere
	var ek: Array = b.loot
	while yer.size() < ek.size():
		var p := _bos_yer(0.42)
		if p.x < 0:
			p = Vector2(0.55 + yer.size() % 2 * 0.0, D - 0.6)
		else:
			esya.append(["sandik", "a", p.x - 0.36, p.y - 0.36, p.x + 0.36, p.y + 0.36, null])
			dolu.append([p.x - 0.36, p.y - 0.36, p.x + 0.36, p.y + 0.36])
		yer.append(p)
	_grid_yaz()
	for i in ek.size():
		ek[i].x = yer[i].x
		ek[i].z = yer[i].y
	for z in b.zs:
		var p := _bos_yer(0.4)
		if p.x > 0:
			z.x = p.x
			z.z = p.y
	b["yeni"] = self


func _grid_yaz() -> void:
	var S := int(b.S)
	var gw := int(b.GW)
	var gd := int(b.GD)
	var sg := PackedByteArray()
	sg.resize(gw * gd)
	for r in dolu:
		for j in range(maxi(0, floori(r[1] * S)), mini(gd, ceili(r[3] * S))):
			for i in range(maxi(0, floori(r[0] * S)), mini(gw, ceili(r[2] * S))):
				sg[j * gw + i] = 1
	b.sgb = sg


func _bos_yer(r: float) -> Vector2:
	for t in 160:
		var pay := 0.55 if t < 90 else 0.35
		var p := Vector2(rng.randf_range(0.5, W - 0.5), rng.randf_range(0.6, D - 1.0))
		if absf(p.x - W / 2.0) < 1.0 + r and p.y > D - 2.6:
			continue
		var ok := true
		for q in dolu:
			if p.x + r + pay > q[0] and p.x - r - pay < q[2] and p.y + r + pay > q[1] and p.y - r - pay < q[3]:
				ok = false
				break
		if ok:
			return p
	return Vector2(-1, -1)


## Eşya yerleştir: g ganimet noktası olsun mu (loot sırasına eklenir), kati: çarpışır mı
func _e(ad: String, yn: String, x0: float, z0: float, x1: float, z1: float, ek = null, kati := true) -> void:
	esya.append([ad, yn, x0, z0, x1, z1, ek])
	if kati:
		dolu.append([x0, z0, x1, z1])


func _g(x: float, z: float) -> void:
	yer.append(Vector2(x, z))


func _tema() -> void:
	var ev_d := [[Color("#b7a184"), Color("#7a5a3c")], [Color("#8fa39a"), Color("#6a5236")], [Color("#b58f7c"), Color("#5f4631")], [Color("#a7a585"), Color("#6f573a")], [Color("#9a97ad"), Color("#5d4a3a")], [Color("#c0ab74"), Color("#68492e")]]
	var ev_z := [[1, Color("#94683f"), Color("#7c5533")], [1, Color("#7f5a3a"), Color("#6a4a2f")], [5, Color("#9c8f74"), Color("#7b8a78")], [1, Color("#a47a4c"), Color("#8b653e")]]
	var i := rng.randi() % ev_d.size()
	var z: Array = ev_z[rng.randi() % ev_z.size()]
	match tur:
		"ev", "kapici": tema = {"d": 11, "r1": ev_d[i][0], "r2": ev_d[i][1], "z": z}
		"bodrum": tema = {"d": 14, "r1": Color("#7d5444"), "r2": Color("#6a4738"), "z": [4, Color("#6d6a63"), Color("#5c5953")]}
		"bakkal": tema = {"d": [12, 13][rng.randi() % 2], "r1": Color("#c4bba2"), "r2": [Color("#6f9488"), Color("#a7b3b0"), Color("#93643f")][rng.randi() % 3], "z": [2, Color("#b3ad9c"), Color("#8f8f86")]}
		"eczane": tema = {"d": 12, "r1": Color("#cfd2c8"), "r2": Color("#8fb3a3"), "z": [2, Color("#c0c2ba"), Color("#a4aca8")]}
		"cay", "lokanta": tema = {"d": [13, 11][rng.randi() % 2], "r1": [Color("#c2ab7c"), Color("#a9b096"), Color("#bd9a78")][rng.randi() % 3], "r2": [Color("#6b4a30"), Color("#58694f"), Color("#7a4032")][rng.randi() % 3], "z": [[2, Color("#a9a08c"), Color("#7d4f40")], [5, Color("#a3977a"), Color("#8a5a44")]][rng.randi() % 2]}
		"kasap": tema = {"d": 12, "r1": Color("#cbc8bb"), "r2": Color("#8f453b"), "z": [2, Color("#b9b5a8"), Color("#8a8880")]}
		"berber": tema = {"d": 12, "r1": Color("#c9c3b0"), "r2": [Color("#6f97a6"), Color("#a56a5c"), Color("#7e9c86")][rng.randi() % 3], "z": [2, Color("#a9a69b"), Color("#5a5c5d")]}
		"ofis": tema = {"d": 13, "r1": [Color("#b4b3a6"), Color("#b9ad94"), Color("#a2acae")][rng.randi() % 3], "r2": [Color("#5f7484"), Color("#7a6248"), Color("#5f7566")][rng.randi() % 3], "z": [[3, Color("#4c5868"), Color("#424d5b")], [3, Color("#5b5148"), Color("#4f463e")], [5, Color("#8f8c80"), Color("#767a76")]][rng.randi() % 3]}
		"karakol": tema = {"d": 13, "r1": Color("#b9bdb8"), "r2": Color("#3f5a7a"), "z": [2, Color("#8d8b82"), Color("#6f6e68")]}
		"belediye": tema = {"d": 11, "r1": Color("#b9ad8c"), "r2": Color("#6a4a30"), "z": [1, Color("#7f5a3a"), Color("#6a4a2f")]}
		"hastane": tema = {"d": 12, "r1": Color("#cdd2cc"), "r2": Color("#7fa39c"), "z": [2, Color("#bcc0b8"), Color("#9fa9a6")]}
		"okul": tema = {"d": 13, "r1": Color("#c6c0a4"), "r2": Color("#6b8a84"), "z": [1, Color("#94683f"), Color("#7c5533")]}
		"durak": tema = {"d": 13, "r1": Color("#b9b6a6"), "r2": Color("#a8752f"), "z": [2, Color("#8d8b82"), Color("#77766f")]}
		"balikci": tema = {"d": 13, "r1": Color("#a9b4b0"), "r2": Color("#3f6276"), "z": [4, Color("#77756d"), Color("#64635c")]}
		_: tema = {"d": 14, "r1": Color("#80584a"), "r2": Color("#6b4a3e"), "z": [4, Color("#74716a"), Color("#615f58")]}


# ---------------- yerleşimler (kapı önde ortada) ----------------
func _ev() -> void:
	var t := rng.randi() % 3
	var kap := tur == "kapici"
	if t == 0:
		_e("yatak", "a", 0.3, 0, 1.7, 2.1); _g(1.0, 1.6)
		_e("komodin", "a", 1.8, 0, 2.3, 0.48); _g(2.05, 0.6)
		_e("gardirop", "a", W - 2.1, 0, W - 0.5, 0.65); _g(W - 1.3, 0.9)
		_e("mutfak", "r", W - 0.68, 2.2, W, 4.3); _g(W - 0.75, 3.2)
		_e("buzdolabi", "r", W - 0.75, 4.35, W, 5.1); _g(W - 0.8, 4.7)
		_e("masa", "a", 3.0, 2.6, 4.4, 3.5)
		_e("kanepe", "s", 0, D - 3.2, 0.95, D - 1.1)
		_e("hali", "a", 1.1, D - 3.3, 3.0, D - 1.2, null, false)
		_e("sehpa", "a", 1.55, D - 2.6, 2.15, D - 1.75)
		if D >= 8.0:
			_e("tv", "r", W - 0.5, D - 1.7, W, D - 0.6)
		if W >= 9.0:
			_e("kitaplik" if not kap else "soba", "a", 2.9, 0, 3.9, 0.42)
	elif t == 1:
		_e("yatak", "a", W - 1.7, 0, W - 0.3, 2.1); _g(W - 1.0, 1.6)
		_e("komodin", "a", W - 2.3, 0, W - 1.8, 0.48); _g(W - 2.05, 0.6)
		_e("gardirop", "r", W - 0.65, 2.7, W, 4.3); _g(W - 0.9, 3.5)
		_e("mutfak", "a", 0.2, 0, 2.6, 0.68); _g(1.4, 0.8)
		_e("buzdolabi", "a", 2.65, 0, 3.4, 0.75); _g(3.0, 0.85)
		_e("masa", "a", 1.0, 2.1, 2.4, 3.0)
		_e("kanepe", "s", 0, D - 2.9, 0.95, D - 0.8)
		_e("hali", "a", 1.1, D - 3.0, 3.0, D - 0.9, null, false)
		_e("tv", "r", W - 0.5, D - 1.7, W, D - 0.6)
		if W >= 9.0:
			_e("soba" if kap or rng.randf() < 0.5 else "kitaplik", "a", 3.9, 0, 4.9, 0.45)
	else:
		_e("yatak", "s", 0, 0.25, 2.1, 1.65); _g(1.5, 1.0)
		_e("komodin", "s", 0, 1.72, 0.48, 2.2); _g(0.7, 2.0)
		_e("gardirop", "s", 0, 2.4, 0.65, 3.6); _g(0.9, 3.0)
		_e("bolme", "s", 2.95, 0, 3.09, 2.3)
		_e("mutfak", "a", 3.3, 0, minf(W - 1.3, 5.7), 0.68); _g(4.4, 0.8)
		_e("buzdolabi", "a", W - 0.95, 0, W - 0.2, 0.75); _g(W - 0.6, 0.85)
		_e("masa", "a", W - 2.8, 2.0, W - 1.4, 2.9)
		_e("kanepe", "r", W - 0.95, D - 3.2, W, D - 1.1)
		_e("hali", "a", W - 3.0, D - 3.3, W - 1.1, D - 1.2, null, false)
		_e("sehpa", "a", W - 2.15, D - 2.6, W - 1.55, D - 1.75)
		_e("soba" if kap else "tv", "s", 0, D - 1.7, 0.5, D - 0.6)
	if kap:
		_e("anahtarlik", "a", W / 2.0 - 0.6, 0, W / 2.0 + 0.6, 0.1, null, false)


func _bodrum() -> void:
	_e("rafdolap", "a", 0.3, 0, 2.3, 0.6, 0); _g(1.3, 0.9)
	_e("komodin", "a", 2.5, 0, 3.0, 0.48); _g(2.75, 0.6)
	_e("rafdolap", "r", W - 0.6, 1.0, W, 2.8, 1); _g(W - 0.8, 1.9)
	_e("rafdolap", "r", W - 0.6, 3.1, W, 4.7, 2); _g(W - 0.8, 3.9)
	_e("buzdolabi", "a", W - 1.6, 0, W - 0.85, 0.75); _g(W - 1.2, 0.85)
	_e("kazan", "s", 0, 1.4, 1.2, 2.8)
	_e("camasir", "s", 0, 3.2, 0.7, 3.9)
	_e("dosek", "s", 0.2, D - 2.6, 1.5, D - 0.6)
	_e("bisiklet", "r", W - 1.0, D - 1.9, W - 0.2, D - 0.5)
	_e("borular", "a", 0, 0, W, 0.2, null, false)
	if W >= 9.0:
		_e("koliler", "a", 3.6, 0, 4.8, 0.9)


func _bakkal() -> void:
	var t := rng.randi() % 2
	var ec := tur == "eczane"
	if t == 0:
		var rx := minf(3.3, W / 2.0 - 1.0)
		for z in [2.0, 3.6]:
			_e("gondol", "a", 0.9, z, rx, z + 0.6, ec); _g((0.9 + rx) / 2.0, z + 0.9)
			_e("gondol", "a", W - rx, z, W - 0.9, z + 0.6, ec); _g(W - (0.9 + rx) / 2.0, z + 0.9)
		_e("camdolap", "a", 0.4, 0, 1.4, 0.75); _g(0.9, 0.9)
		_e("camdolap", "a", 1.5, 0, 2.5, 0.75); _g(2.0, 0.9)
		_e("duvarraf", "a", 2.8, 0, W - 0.5, 0.4, ec)
	else:
		_e("duvarraf", "s", 0, 0.8, 0.45, 2.6, ec); _g(0.7, 1.7)
		_e("duvarraf", "s", 0, 2.8, 0.45, 4.6, ec); _g(0.7, 3.7)
		_e("gondol", "s", 1.7, 1.0, 2.3, 3.6, ec); _g(2.6, 2.3)
		_e("gondol", "a", W - 3.6, 1.9, W - 1.5, 2.5, ec); _g(W - 2.6, 2.8)
		_e("camdolap", "r", W - 0.75, 1.2, W, 2.2); _g(W - 0.9, 1.7)
		_e("camdolap", "r", W - 0.75, 2.3, W, 3.3); _g(W - 0.9, 2.8)
		_e("duvarraf", "a", 1.0, 0, W - 1.0, 0.4, ec)
	_e("kasa", "o", W - 2.9, D - 1.9, W - 0.6, D - 1.2, ec); _g(W - 1.75, D - 1.6)
	if not ec:
		_e("sebze", "s", 0.2, D - 1.6, 1.9, D - 0.7)


func _cay() -> void:
	var lok := tur == "lokanta"
	_e("ocak", "a", 0.5, 0, 3.0, 0.7, lok); _g(1.7, 0.9)
	_e("duvarraf", "a", 3.1, 0, 4.6, 0.4, "cay"); _g(3.8, 0.7)
	_e("masatakim", "a", 1.0, 2.2, 1.9, 3.1, lok); _g(1.45, 2.7)
	_e("masatakim", "a", W - 2.3, 2.5, W - 1.4, 3.4, lok); _g(W - 1.85, 3.0)
	_e("camdolap", "a", W - 2.1, 0, W - 1.2, 0.7); _g(W - 1.65, 0.85)
	_e("camdolap", "a", W - 1.15, 0, W - 0.25, 0.7); _g(W - 0.7, 0.85)
	_e("kasa", "o", W - 2.4, D - 1.7, W - 0.7, D - 1.05, null); _g(W - 1.55, D - 1.4)
	_e("masatakim", "a", 1.0, D - 2.3, 1.9, D - 1.4, lok)
	if W >= 9.0:
		_e("masatakim", "a", W / 2.0 - 0.6, 1.9, W / 2.0 + 0.3, 2.8, lok)
	_e("tvduvar", "s", 0, 1.0, 0.4, 1.9, null, false)


func _kasap() -> void:
	# camlı tezgâh ortada, arkasında askıda etler ve doğrama kütüğü; sağdan geçilir
	var tz := 2.75
	_e("etvitrin", "a", 0.7, tz, W - 2.3, tz + 0.75); _g(1.7, tz + 1.1); _g(W - 3.2, tz + 1.1)
	_e("etaski", "a", 0.4, 0, W - 3.0, 0.5); _g(1.4, 0.85)
	_e("dograma", "a", W - 2.75, 0.75, W - 2.05, 1.4); _g(W - 2.4, 1.75)
	_e("camdolap", "r", W - 0.75, 0.5, W, 1.5); _g(W - 0.95, 1.0)
	_e("camdolap", "r", W - 0.75, 1.65, W, 2.65); _g(W - 0.95, 2.15)
	_e("kasa", "o", W - 2.6, D - 1.8, W - 0.6, D - 1.1, null); _g(W - 1.6, D - 1.45)
	if D >= 8.0:
		_e("koliler", "s", 0.2, D - 1.7, 1.0, D - 0.8)


func _berber() -> void:
	_e("aynatezgah", "s", 0, 0.8, 0.5, 2.2); _g(0.8, 1.5)
	_e("koltukb", "s", 1.0, 1.1, 1.7, 1.8)
	_e("aynatezgah", "s", 0, 2.7, 0.5, 4.1); _g(0.8, 3.4)
	_e("koltukb", "s", 1.0, 3.0, 1.7, 3.7)
	_e("aynatezgah", "r", W - 0.5, 2.2, W, 3.6); _g(W - 0.8, 2.9)
	_e("koltukb", "r", W - 1.7, 2.5, W - 1.0, 3.2)
	_e("lavabo", "a", 2.4, 0, 4.0, 0.55); _g(3.2, 0.8)
	_e("camdolap", "a", W - 1.9, 0, W - 1.1, 0.65); _g(W - 1.5, 0.8)
	_e("camdolap", "a", W - 1.05, 0, W - 0.25, 0.65); _g(W - 0.65, 0.8)
	_e("kasa", "o", W - 2.2, D - 1.6, W - 0.7, D - 1.0, null); _g(W - 1.45, D - 1.3)
	_e("bank", "s", 0, D - 2.3, 0.6, D - 0.6)


func _ofis() -> void:
	var t := rng.randi() % 2
	if t == 0:
		_e("masao", "a", 1.0, 1.9, 2.8, 2.7); _g(1.9, 2.9)
		_e("masao", "a", 1.0, 4.0, 2.8, 4.8); _g(1.9, 5.0)
		_e("masao", "a", W - 2.8, 1.9, W - 1.0, 2.7)
		_e("masao", "a", W - 2.8, 4.0, W - 1.0, 4.8)
	else:
		_e("masao", "s", 0.9, 1.4, 1.7, 3.2); _g(1.9, 2.3)
		_e("masao", "r", W - 1.7, 1.9, W - 0.9, 3.7); _g(W - 1.9, 2.8)
		_e("toplanti", "a", W / 2.0 - 1.0, 1.7, W / 2.0 + 0.6, 2.7)
		_e("bank", "s", 0, D - 2.3, 0.6, D - 0.6)
		_e("bitki", "r", W - 0.7, D - 1.3, W - 0.2, D - 0.8)
	for k in 3:
		_e("dosya", "a", 1.0 + k * 1.05, 0, 1.0 + k * 1.05 + 0.85, 0.6, k); _g(1.42 + k * 1.05, 0.85)
	_e("otomat", "a", W - 1.5, 0, W - 0.5, 0.8); _g(W - 1.0, 0.95)
	_e("ecza", "s", 0, 3.4, 0.25, 3.9); _g(0.5, 3.65)
	if W >= 9.0:
		_e("sebil", "a", W - 2.3, 0, W - 1.9, 0.4)


## Eski belediye: arkada telsiz masası, solda evrak dolapları, girişte danışma
func _belediye() -> void:
	_e("telsiz", "a", W / 2.0 - 1.1, 0, W / 2.0 + 1.1, 0.8); _g(W / 2.0, 1.1)
	for k in 3:
		_e("dosya", "s", 0, 0.4 + k * 0.9, 0.6, 1.2 + k * 0.9, k); _g(0.9, 0.8 + k * 0.9)
	_e("masao", "a", W - 3.0, 3.4, W - 1.2, 4.2); _g(W - 2.1, 4.5)
	_e("otomat", "r", W - 0.8, 1.2, W, 2.2); _g(W - 1.05, 1.7)
	_e("ecza", "r", W - 0.25, 5.2, W, 5.7); _g(W - 0.5, 5.45)
	_e("bank", "s", 0, D - 2.6, 0.6, D - 0.9)
	_e("bitki", "a", W - 0.8, 0.1, W - 0.3, 0.6)
	_e("pano", "s", 0, 3.6, 0.08, 5.2, null, false)


## Telsiz masası: çelik kutu telsiz, kadranlar, mikrofon, kulaklık, makaralı teyp, harita
func _c_telsiz(w: float, d: float, _x) -> void:
	var a := Color("#6a5138")
	K.b(0, 0.7, 0, w, 0.76, d, a.lightened(0.1))
	for q in [0.03, w - 0.13]:
		K.b(q, 0, 0.05, q + 0.1, 0.7, d - 0.05, a)
	K.b(0.13, 0.3, 0.05, w - 0.13, 0.7, 0.09, a.darkened(0.12))
	var g := Color("#4a5648")
	K.b(0.35, 0.76, 0.08, 1.25, 1.3, 0.45, g)
	K.b(0.38, 0.79, 0.45, 1.22, 1.27, 0.47, g.lightened(0.12))
	for q in 3:
		K.b(0.44 + q * 0.26, 1.02, 0.47, 0.64 + q * 0.26, 1.2, 0.485, Color("#d8d0a8"))
		K.b(0.53 + q * 0.26, 1.04, 0.485, 0.55 + q * 0.26, 1.15, 0.49, Color("#8a2a20"))
		K.b(0.5 + q * 0.26, 0.85, 0.47, 0.58 + q * 0.26, 0.93, 0.51, Color("#23262a"))
	K.b(1.14, 0.84, 0.47, 1.19, 0.89, 0.49, Color("#ff5a3a"))
	K.b(1.4, 0.76, 0.12, 1.9, 0.98, 0.45, Color("#7a7c78"))   # teyp
	for q in [1.44, 1.68]:
		K.b(q, 0.98, 0.18, q + 0.18, 1.0, 0.36, Color("#b9b4a2"))
		K.b(q + 0.06, 1.0, 0.24, q + 0.12, 1.02, 0.3, Color("#5a2f24"))
	K.b(0.7, 0.76, 0.56, 0.86, 0.79, 0.7, Color("#23262a"))   # mikrofon
	K.b(0.77, 0.79, 0.62, 0.79, 0.95, 0.64, Color("#8a8c88"))
	K.b(0.74, 0.95, 0.59, 0.82, 1.03, 0.67, Color("#23262a"))
	K.b(1.05, 0.76, 0.54, 1.27, 0.8, 0.72, Color("#2f3133"))   # kulaklık
	K.b(1.98, 0.76, 0.3, 2.06, 0.86, 0.38, _r(MAL))
	K.b(1.42, 0.76, 0.52, 1.9, 0.765, 0.74, Color("#dcd7c6"))
	K.b(1.5, 0.765, 0.56, 1.7, 0.768, 0.58, Color("#7a2a20"))
	# duvarda bölge haritası
	K.b(0.4, 1.45, 0, 1.9, 2.05, 0.02, Color("#c9b98a"))
	K.b(0.5, 1.6, 0.02, 1.1, 1.75, 0.025, Color("#7f9a78"))
	K.b(1.05, 1.52, 0.02, 1.75, 1.62, 0.025, Color("#7796a6"))
	K.b(1.3, 1.8, 0.02, 1.34, 1.84, 0.035, Color("#c02a20"))
	var u := w * 0.5 - 0.22   # sandalye
	var dd := d + 0.1
	K.b(u, 0.4, dd, u + 0.44, 0.46, dd + 0.42, Color("#6a4a30"))
	for q in [[0.02, 0.02], [0.38, 0.02], [0.02, 0.38], [0.38, 0.38]]:
		K.b(u + q[0], 0, dd + q[1], u + q[0] + 0.04, 0.4, dd + q[1] + 0.04, Color("#4a3322"))
	K.b(u, 0.46, dd + 0.38, u + 0.44, 0.95, dd + 0.42, Color("#6a4a30"))


func _okul() -> void:
	_e("tahta", "a", W / 2.0 - 1.7, 0, W / 2.0 + 1.7, 0.1, null, false)
	_e("masao", "a", W / 2.0 - 0.9, 0.7, W / 2.0 + 0.9, 1.4); _g(W / 2.0, 1.6)
	_e("sira", "a", 1.0, 2.5, 2.4, 3.3); _g(1.7, 3.5)
	_e("sira", "a", W - 2.4, 2.5, W - 1.0, 3.3)
	_e("sira", "a", 1.0, 4.1, 2.4, 4.9)
	_e("sira", "a", W - 2.4, 4.1, W - 1.0, 4.9)
	for k in 3:
		_e("dosya", "s", 0, 0.3 + k * 0.72, 0.6, 0.3 + k * 0.72 + 0.68, k); _g(0.85, 0.64 + k * 0.72)
	_e("otomat", "a", W - 1.0, 0, W - 0.1, 0.8); _g(W - 0.6, 0.95)
	_e("ecza", "r", W - 0.25, 3.4, W, 3.9); _g(W - 0.5, 3.65)


## Karakol: girişte banko, solda nezarethane, arkada silah ve dosya dolapları
func _karakol() -> void:
	_e("silahdolap", "a", W - 1.6, 0, W - 0.3, 0.6); _g(W - 0.95, 0.9)
	_e("dosya", "a", W - 2.6, 0, W - 1.75, 0.6, 1); _g(W - 2.2, 0.9)
	_e("dosya", "a", W - 3.55, 0, W - 2.7, 0.6, 0); _g(W - 3.1, 0.9)
	_e("dosya", "r", W - 0.6, 1.5, W, 2.3, 2); _g(W - 0.9, 1.9)
	_e("masao", "a", W - 3.6, 2.9, W - 1.8, 3.7); _g(W - 2.7, 3.95)
	_e("ecza", "r", W - 0.25, 3.4, W, 3.9); _g(W - 0.5, 3.65)
	_e("bank", "r", W - 0.6, D - 2.4, W, D - 0.7)
	# nezarethane: parmaklık + içeride ranza; kapısı açık kalmış
	_e("parmaklik", "a", 0.0, 3.6, 2.6, 3.75)
	_e("parmaklik", "s", 3.6, 0.0, 3.75, 3.75)
	_e("dosek", "s", 0.15, 0.3, 1.05, 2.1)
	_e("pano", "s", 0, 4.2, 0.08, 6.0, null, false)


## Hastane koğuşu: solda dört yatak, sağda danışma ve ilaç dolapları
func _hastane() -> void:
	_e("ecza", "a", W - 1.4, 0, W - 0.9, 0.25); _g(W - 1.15, 0.7)
	_e("camdolap", "a", W - 2.6, 0, W - 1.6, 0.65); _g(W - 2.1, 0.9)
	_e("camdolap", "a", W - 3.7, 0, W - 2.7, 0.65); _g(W - 3.2, 0.9)
	_e("dosya", "r", W - 0.6, 1.2, W, 2.0, 0); _g(W - 0.9, 1.6)
	_e("dosya", "r", W - 0.6, 2.05, W, 2.85, 1); _g(W - 0.9, 2.45)
	_e("masao", "a", W - 3.6, 3.6, W - 1.8, 4.4); _g(W - 2.7, 4.65)
	_e("otomat", "r", W - 0.8, D - 2.4, W, D - 1.4); _g(W - 1.05, D - 1.9)
	for z in [0.0, 3.3]:
		for k in 2:
			_e("yatak", "a", 0.7 + k * 2.1, z, 1.7 + k * 2.1, z + 2.0)
			_e("sebil" if z > 0.0 and k == 1 else "komodin", "a", 1.8 + k * 2.1, z, 2.25 + k * 2.1, z + 0.45)
	_e("bank", "s", 0, D - 2.3, 0.6, D - 0.6)


func _depo() -> void:
	var a := "kolistok"
	if tur == "durak": a = "bavul"
	if tur == "balikci": a = "balikkasa"
	_e(a, "a", 1.0, 1.1, 2.3, 2.3, 0); _g(1.65, 1.8)
	_e(a, "a", 3.5, 1.1, 4.8, 2.3, 1); _g(4.15, 1.8)
	_e(a, "a", 1.0, 3.5, 2.3, 4.7, 2); _g(1.65, 4.1)
	_e("depraf" if tur != "durak" else "gise", "a", W - 3.0, 0, W - 0.3, 0.75); _g(W - 1.65, 1.0)
	if tur == "balikci":
		_e("tezgah", "s", 0, D - 1.9, 0.7, D - 0.5); _g(0.9, D - 1.2)
		_e("tekne", "r", W - 1.6, 2.6, W - 0.4, minf(D - 0.9, 5.4))
		_e("ag", "s", 0, 0.6, 0.12, 3.0, null, false)
	elif tur == "durak":
		_e("tezgah", "s", 0, D - 1.9, 0.7, D - 0.5); _g(0.9, D - 1.2)
		_e("bank", "r", W - 0.6, 2.0, W, 3.8)
		_e("bank", "r", W - 0.6, 4.0, W, 5.6)
		_e("pano", "s", 0, 1.0, 0.08, 2.8, null, false)
	else:
		_e("tezgah", "s", 0, D - 1.9, 0.7, D - 0.5); _g(0.9, D - 1.2)
		_e("variller", "r", W - 1.3, 3.0, W - 0.1, 4.2)
		_e("palet", "r", W - 1.4, D - 1.6, W - 0.2, D - 0.5)


# ---------------- çizim ----------------
func ciz(kok: Node3D) -> void:
	K = KUTU.new()
	P = KUTU.new()
	if yan:
		K.renk = func(r: Color) -> Color: return r.lerp(IS, 0.62 + 0.25 * fmod(r.r * 37.0 + r.b * 91.0, 1.0)).lerp(Color("#4a3427"), 0.12)
	rng.seed = rng.seed + 99
	_oda(kok)
	for e in esya:
		K.cerceve(e[1], e[2], e[3], e[4], e[5])
		Callable(self, "_c_" + e[0]).call(K.en(), K.der(), e[6])
	_duvar_susu()
	_dagitim()
	if yan:
		_yanik()
	K.ekle(kok, KUTU.malzeme({"mz_nokta": 0.16}))
	P.ekle(kok, KUTU.malzeme({}, false, Color.WHITE, 0.1 if yan else 0.42))


func _r(L: Array) -> Color:
	return L[rng.randi() % L.size()]


func _oda(kok: Node3D) -> void:
	var yik := 0.95 if yan else rng.randf_range(0.35, 0.75)
	var zm = KUTU.new()
	zm.kutu(Vector3(0, -0.1, 0), Vector3(W, 0, D + 0.25), Color.WHITE)
	var ort := {"mz_kok": kok.position, "mz_oda": Vector2(W, D), "mz_yan": 1.0 if yan else 0.0}
	zm.ekle(kok, KUTU.malzeme(ort.merged({"mz_desen": tema.z[0], "mz_r1": tema.z[1], "mz_r2": tema.z[2], "mz_yik": 0.5 if yan else yik * 0.6})))
	var d = KUTU.new()
	var h := 2.6
	# yanmış binada duvarın üstü yer yer yıkık
	var x := 0.0
	while x < W - 0.01:
		var x2 := minf(W, x + (0.5 if yan else W))
		var hh := h - (floorf(rng.randf() * rng.randf() * 5.0) * 0.25 if yan else 0.0)
		d.kutu(Vector3(x, 0, -0.3), Vector3(x2, hh, 0), Color.WHITE)
		x = x2
	for s in 2:
		var z := 0.0
		while z < D - 0.01:
			var z2 := minf(D, z + (0.5 if yan else D))
			var hh := h - (floorf(rng.randf() * rng.randf() * 5.0) * 0.25 if yan else 0.0)
			d.kutu(Vector3(-0.3 if s == 0 else W, 0, z), Vector3(0.0 if s == 0 else W + 0.3, hh, z2), Color.WHITE)
			z = z2
		d.kutu(Vector3(-0.3 if s == 0 else W, 0, -0.3), Vector3(0.0 if s == 0 else W + 0.3, h, 0), Color.WHITE)
	d.kutu(Vector3(-0.3, 0, D), Vector3(W / 2.0 - 0.9, 0.5, D + 0.25), Color.WHITE)
	d.kutu(Vector3(W / 2.0 + 0.9, 0, D), Vector3(W + 0.3, 0.5, D + 0.25), Color.WHITE)
	d.ekle(kok, KUTU.malzeme(ort.merged({"mz_desen": tema.d, "mz_r1": tema.r1, "mz_r2": tema.r2, "mz_yik": yik * 0.85})))
	# süpürgelik üstü çıta, tavan pervazı
	var pr: Color = Color(tema.r2).darkened(0.25)
	if not yan and tur != "bodrum" and tur != "depo":
		K.kutu(Vector3(0, 2.48, 0), Vector3(W, 2.6, 0.06), pr.lightened(0.35), true)
		K.kutu(Vector3(0, 2.48, 0), Vector3(0.06, 2.6, D), pr.lightened(0.3), true)
		K.kutu(Vector3(W - 0.06, 2.48, 0), Vector3(W, 2.6, D), pr.lightened(0.3), true)
	# kapı kasası ve paspas
	var kr := Color("#5a4028") if tur in ["ev", "kapici", "bodrum"] else Color("#4a5254")
	for sx in [W / 2.0 - 1.0, W / 2.0 + 0.9]:
		K.kutu(Vector3(sx, 0, D - 0.05), Vector3(sx + 0.1, 1.7, D + 0.27), kr)
	K.kutu(Vector3(W / 2.0 - 1.0, 1.7, D - 0.05), Vector3(W / 2.0 + 1.0, 1.82, D + 0.27), kr.lightened(0.1), true)
	K.kutu(Vector3(W / 2.0 - 0.6, 0, D - 0.75), Vector3(W / 2.0 + 0.6, 0.015, D - 0.1), Color("#4a3a30"))
	for q in 6:
		K.kutu(Vector3(W / 2.0 - 0.55 + q * 0.19, 0.015, D - 0.7), Vector3(W / 2.0 - 0.47 + q * 0.19, 0.022, D - 0.15), Color("#6b5542"))


func _bos_duvar(u0: float, u1: float, ust: float) -> bool:
	# arka duvarın u0..u1 aralığında yüksek eşya var mı
	for e in esya:
		if e[3] < 0.3 and e[4] > u0 and e[2] < u1 and (ust < 1.0 or e[0] in ["gardirop", "buzdolabi", "kitaplik", "duvarraf", "camdolap", "otomat", "depraf", "gise", "rafdolap", "mutfak", "ocak", "lavabo", "dosya", "tahta", "anahtarlik", "soba", "bolme"]):
			return false
	return true


func _duvar_susu() -> void:
	K.cerceve("a", 0, 0, W, D)
	P.cerceve("a", 0, 0, W, D)
	var cer := Color("#d5cfc0") if not tur in ["bodrum", "depo", "balikci"] else Color("#6a6f70")
	var perde := _r([Color("#a8564a"), Color("#5f7f8a"), Color("#b08f4a"), Color("#7a8a5a"), Color("#9a7a8a")])
	var x := 1.1
	while x < W - 1.8:
		if _bos_duvar(x, x + 1.3, 2.0) or tur in ["ofis", "okul"]:
			var y0 := 1.15 if tur != "bodrum" else 1.85
			var y1 := 2.15 if tur != "bodrum" else 2.25
			var gk := Color("#b9cdd2") if not yan else Color("#3a4448")
			P.b(x, y0, 0.0, x + 1.3, y1, 0.02, gk)
			P.b(x + 0.1, y0 + 0.55, 0.0, x + 0.55, y1 - 0.12, 0.024, gk.lightened(0.25))
			for q in [[x - 0.07, y0 - 0.07, x + 1.37, y0], [x - 0.07, y1, x + 1.37, y1 + 0.07], [x - 0.07, y0, x, y1], [x + 1.3, y0, x + 1.37, y1], [x + 0.62, y0, x + 0.68, y1]]:
				K.b(q[0], q[1], 0, q[2], q[3], 0.07, cer)
			K.b(x - 0.1, y0 - 0.12, 0, x + 1.4, y0 - 0.07, 0.18, cer.darkened(0.08))
			var r := rng.randf()
			if tur in ["ev", "kapici", "berber", "lokanta"] and not yan and r < 0.8:
				K.b(x - 0.25, y1 + 0.1, 0.02, x + 1.55, y1 + 0.15, 0.1, Color("#6a4a2c"))
				for q in [[x - 0.2, x + 0.16], [x + 1.14, x + 1.5]]:
					for p in 3:
						var uu: float = q[0] + p * 0.12
						K.b(uu, y0 - 0.2, 0.04 + (p % 2) * 0.03, uu + 0.12, y1 + 0.1, 0.09 + (p % 2) * 0.03, perde.darkened(0.1 * (p % 2)))
			elif r > 0.72 or yan:   # tahta çakılmış
				for p in 3:
					var yy := y0 + 0.08 + p * 0.32
					K.b(x - 0.12, yy, 0.05, x + 1.42, yy + 0.16, 0.1, _r([Color("#8a6238"), Color("#7a5430"), Color("#94703f")]))
			if tur in ["ev", "ofis", "okul"] and _bos_duvar(x, x + 1.3, 0.5):   # radyatör
				for p in 9:
					K.b(x + 0.12 + p * 0.12, 0.2, 0.04, x + 0.21 + p * 0.12, 0.78, 0.15, Color("#cfcabb"))
		elif tur in ["ev", "kapici", "cay", "lokanta", "berber", "ofis"] and false:
			pass
		x += 3.2
	# pencereler arasına: tablo, takvim, saat
	x = 2.55
	while x < W - 0.8:
		if _bos_duvar(x, x + 0.7, 2.0):
			_cerceve_sus(x + 0.05)
		x += 3.2
	# yan duvarlarda tablo/afiş
	for kn in ["s", "r"]:
		K.cerceve(kn, 0, 0, W, D)
		for t in 2:
			var u := rng.randf_range(0.6, D - 1.6)
			var ok := true
			for e in esya:
				if e[1] == kn and (e[2] < 0.1 or e[4] > W - 0.1):
					var a: float = (D - e[5]) if kn == "s" else e[3]
					var c: float = (D - e[3]) if kn == "s" else e[5]
					if u + 0.8 > a and u < c and not e[0] in ["kanepe", "tv", "bank", "yatak", "komodin", "masao", "dosek", "tezgah"]:
						ok = false
			if ok:
				_cerceve_sus(u)


func _cerceve_sus(u: float) -> void:
	var r := rng.randi() % 5
	var y := 1.35
	if tur in ["bodrum", "depo", "balikci"]:
		r = 3 + rng.randi() % 2
	match r:
		0, 1:   # manzara tablosu
			var w := 0.55
			K.b(u, y, 0, u + w, y + 0.45, 0.05, _r([Color("#6a4a2a"), Color("#9a7a3a"), Color("#2e2a26")]))
			var g := _r([Color("#8fb0ba"), Color("#c79a6a"), Color("#6a7f9a")])
			K.b(u + 0.05, y + 0.05, 0.05, u + w - 0.05, y + 0.4, 0.056, g)
			K.b(u + 0.05, y + 0.05, 0.056, u + w - 0.05, y + 0.18, 0.06, Color("#5f7a42"))
			K.b(u + 0.2, y + 0.18, 0.056, u + 0.36, y + 0.3, 0.06, Color("#6b5a6a"))
		2:   # saat
			K.b(u + 0.1, y + 0.2, 0, u + 0.45, y + 0.55, 0.05, Color("#4a3322"))
			K.b(u + 0.14, y + 0.24, 0.05, u + 0.41, y + 0.51, 0.055, Color("#e6dfca"))
			K.b(u + 0.26, y + 0.37, 0.055, u + 0.29, y + 0.49, 0.06, Color("#22201e"))
			K.b(u + 0.26, y + 0.36, 0.055, u + 0.36, y + 0.39, 0.06, Color("#22201e"))
		3:   # takvim / afiş
			K.b(u + 0.08, y, 0, u + 0.42, y + 0.5, 0.015, Color("#ddd5bd"))
			K.b(u + 0.08, y + 0.3, 0.015, u + 0.42, y + 0.5, 0.02, _r([Color("#a8432f"), Color("#3f6a80"), Color("#5f7a42")]))
			for q in 3:
				K.b(u + 0.12, y + 0.05 + q * 0.08, 0.015, u + 0.36, y + 0.08 + q * 0.08, 0.02, Color("#8a8270"))
		4:   # sigorta kutusu / kablo
			K.b(u + 0.1, y, 0, u + 0.45, y + 0.5, 0.1, Color("#8d9290"))
			K.b(u + 0.15, y + 0.06, 0.1, u + 0.4, y + 0.44, 0.11, Color("#6d7270"))
			K.b(u + 0.26, y + 0.5, 0.02, u + 0.3, 2.45, 0.06, Color("#3a3a38"))


func _dagitim() -> void:
	# yerdeki dağınıklık: kâğıt, şişe, teneke, kitap, cam kırığı
	for k in int(W * D * (0.16 if not yan else 0.1)):
		var p := Vector3(rng.randf_range(0.3, W - 0.3), 0.004 + rng.randf() * 0.006, rng.randf_range(0.6, D - 0.4))
		var kapali := false
		for q in dolu:
			if p.x > q[0] - 0.1 and p.x < q[2] + 0.1 and p.z > q[1] - 0.1 and p.z < q[3] + 0.1:
				kapali = true
				break
		if kapali:
			continue
		var bz := Basis(Vector3.UP, rng.randf() * TAU)
		match rng.randi() % 6:
			0, 1, 2:
				K.donuk(p, Vector3(0.09, 0.004, 0.13), bz, _r([Color("#cfc8b4"), Color("#b9b19a"), Color("#d8d2c2")]))
			3:
				K.donuk(p + Vector3(0, 0.035, 0), Vector3(0.035, 0.035, 0.12), bz, _r([Color("#4a6a4a"), Color("#6a4a2a"), Color("#7f9aa0")]))
			4:
				K.donuk(p + Vector3(0, 0.05, 0), Vector3(0.045, 0.05, 0.045), bz, _r([Color("#a8432f"), Color("#9a9c98"), Color("#b08a3a")]))
			5:
				K.donuk(p + Vector3(0, 0.02, 0), Vector3(0.09, 0.02, 0.12), bz, _r([Color("#7a3a34"), Color("#3a5470"), Color("#5a6a3a")]))


func _yanik() -> void:
	# düşmüş tavan kirişleri, kül yığınları, köz
	var say := 3 if W < 10.0 else 4
	for k in say:
		var x := rng.randf_range(0.9, W - 0.9)
		var z := rng.randf_range(0.8, D * 0.45)
		var bz := Basis(Vector3.UP, rng.randf_range(-0.7, 0.7)) * Basis(Vector3.RIGHT, rng.randf_range(0.65, 1.0))
		K.donuk(Vector3(x, 1.15, z), Vector3(0.08, 1.35, 0.08), bz, Color("#6a4a30"))
	for k in 9:
		var p := Vector3(rng.randf_range(0.5, W - 0.5), 0.0, rng.randf_range(0.5, D - 0.8))
		if absf(p.x - W / 2.0) < 0.8 and p.z > D - 2.0:
			continue
		for q in 5:
			var s := rng.randf_range(0.05, 0.14)
			K.donuk(p + Vector3(rng.randf_range(-0.25, 0.25), s * 0.4, rng.randf_range(-0.25, 0.25)), Vector3(s, s * 0.5, s * 0.8), Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.4, 0.4)), _r([Color("#8a8378"), Color("#4a4038"), Color("#7a4a34")]))
	for k in 5:
		var p2 := Vector3(rng.randf_range(0.6, W - 0.6), 0.012, rng.randf_range(0.6, D - 1.2))
		P.donuk(p2, Vector3(0.03, 0.012, 0.03), Basis(Vector3.UP, rng.randf()), Color("#ff7a2a"))


# ---------------- eşyalar (u: genişlik, y, d: duvardan uzaklık) ----------------
const AHS := [Color("#7a5534"), Color("#6a4a2e"), Color("#8a6440"), Color("#5c4029")]
const MAL := [Color("#b8473a"), Color("#d2a03c"), Color("#4f8d5e"), Color("#3f6da0"), Color("#cfc7b4"), Color("#8a5a8a"), Color("#d07a3a")]


func _c_yatak(w: float, d: float, _x) -> void:
	var a := _r(AHS)
	var bt := _r([Color("#5f7f94"), Color("#94544a"), Color("#7a8a58"), Color("#a88f5a"), Color("#7a6a8a")])
	K.b(0, 0, 0, w, 1.0, 0.09, a)
	K.b(0.06, 0.4, 0.09, w - 0.06, 0.9, 0.11, a.lightened(0.12))
	K.b(0, 0, d - 0.07, w, 0.5, d, a)
	K.b(0.02, 0.12, 0.09, w - 0.02, 0.3, d - 0.07, a.darkened(0.12))
	K.b(0.05, 0.3, 0.1, w - 0.05, 0.5, d - 0.08, Color("#cbc2ae"))
	for s in ([0] if w < 1.3 else [0, 1]):
		var u = 0.12 + s * (w - 0.24) / 2.0
		K.b(u, 0.5, 0.16, u + (w - 0.3) / 2.0, 0.6, 0.55, Color("#ddd8cb"))
	K.b(0.03, 0.5, 0.85, w - 0.03, 0.57, d - 0.07, bt)
	K.b(0.0, 0.25, 0.85, 0.05, 0.57, d - 0.1, bt.darkened(0.15))
	K.b(w - 0.05, 0.25, 0.85, w, 0.57, d - 0.1, bt.darkened(0.15))
	K.b(0.03, 0.57, 0.8, w - 0.03, 0.62, 1.05, bt.lightened(0.25))
	for q in 3:
		K.b(0.03, 0.57, 1.25 + q * 0.25, w - 0.03, 0.575, 1.31 + q * 0.25, bt.lightened(0.15))


func _c_komodin(w: float, d: float, _x) -> void:
	var a := _r(AHS)
	K.b(0, 0, 0, w, 0.55, d - 0.03, a)
	K.b(-0.02, 0.55, 0, w + 0.02, 0.6, d, a.lightened(0.12))
	for q in 2:
		K.b(0.04, 0.08 + q * 0.24, d - 0.03, w - 0.04, 0.28 + q * 0.24, d - 0.015, a.lightened(0.06))
		K.b(w / 2.0 - 0.04, 0.17 + q * 0.24, d - 0.015, w / 2.0 + 0.04, 0.2 + q * 0.24, d + 0.01, Color("#c0a060"))
	K.b(w / 2.0 - 0.06, 0.6, 0.12, w / 2.0 + 0.06, 0.66, 0.26, Color("#8a7a5a"))
	K.b(w / 2.0 - 0.02, 0.66, 0.17, w / 2.0 + 0.02, 0.8, 0.21, Color("#8a7a5a"))
	K.b(w / 2.0 - 0.13, 0.8, 0.06, w / 2.0 + 0.13, 1.0, 0.32, Color("#d8bf8a"))
	K.b(0.03, 0.6, 0.3, 0.17, 0.63, 0.42, Color("#8a3a30"))


func _c_gardirop(w: float, d: float, _x) -> void:
	var a := _r(AHS)
	K.b(0, 0, 0, w, 2.05, d - 0.05, a)
	K.b(-0.03, 2.05, 0, w + 0.03, 2.13, d, a.lightened(0.1))
	K.b(0, 0, d - 0.05, w, 0.1, d - 0.02, a.darkened(0.25))
	var kp := w / 2.0
	K.b(0.03, 0.12, d - 0.05, kp - 0.02, 2.0, d - 0.02, a.lightened(0.08))
	K.b(0.1, 0.25, d - 0.02, kp - 0.1, 0.95, d - 0.01, a.darkened(0.06))
	K.b(0.1, 1.08, d - 0.02, kp - 0.1, 1.88, d - 0.01, a.darkened(0.06))
	if rng.randf() < 0.6:   # aralık kapı, içeride giysiler
		K.b(kp + 0.02, 0.12, d - 0.05, w - 0.03, 2.0, d - 0.04, Color("#1e1712"))
		for q in 4:
			K.b(kp + 0.08 + q * 0.15, 0.8 + rng.randf() * 0.3, d - 0.045, kp + 0.19 + q * 0.15, 1.8, d - 0.02, _r([Color("#94544a"), Color("#5f7f94"), Color("#c0b48f"), Color("#4a5a40")]))
		K.b(w - 0.06, 0.12, d - 0.05, w - 0.02, 2.0, d + 0.5, a.lightened(0.05))
	else:
		K.b(kp + 0.02, 0.12, d - 0.05, w - 0.03, 2.0, d - 0.02, a.lightened(0.08))
		K.b(kp + 0.1, 0.25, d - 0.02, w - 0.1, 0.95, d - 0.01, a.darkened(0.06))
		K.b(kp + 0.1, 1.08, d - 0.02, w - 0.1, 1.88, d - 0.01, a.darkened(0.06))
	K.b(kp - 0.08, 0.95, d - 0.02, kp - 0.05, 1.15, d + 0.02, Color("#c0a060"))
	K.b(0.15, 2.13, 0.1, 0.75, 2.33, 0.45, _r([Color("#7a4a34"), Color("#4a5a6a")]))
	K.b(w - 0.6, 2.13, 0.12, w - 0.2, 2.27, 0.42, Color("#a88a5a"))


func _c_mutfak(w: float, d: float, _x) -> void:
	var a := _r([Color("#c8c2ae"), Color("#8fa08f"), Color("#a8845a"), Color("#7f98a4")])
	K.b(0, 0, 0, w, 0.1, d - 0.08, Color("#2e2b28"))
	K.b(0, 0.1, 0, w, 0.86, d - 0.04, a)
	K.b(-0.01, 0.86, 0, w + 0.01, 0.93, d, Color("#8d8a82"))
	var n := maxi(2, int(w / 0.6))
	var g := w / n
	for q in n:
		K.b(q * g + 0.03, 0.14, d - 0.04, (q + 1) * g - 0.03, 0.82, d - 0.02, a.lightened(0.1))
		K.b((q + 1) * g - 0.12, 0.6, d - 0.02, (q + 1) * g - 0.08, 0.76, d + 0.01, Color("#6a6a66"))
	# fayans arası, ocak, evye, üst dolap
	for q in int(w / 0.2):
		for t in 3:
			K.b(q * 0.2 + 0.01, 0.95 + t * 0.18, 0, q * 0.2 + 0.19, 1.11 + t * 0.18, 0.012, [Color("#cfd3cb"), Color("#c3c9c2")][(q + t) % 2])
	K.b(0.1, 0.93, 0.1, 0.62, 0.96, d - 0.1, Color("#2a2a2a"))
	for q in [[0.16, 0.15], [0.42, 0.15], [0.16, 0.36], [0.42, 0.36]]:
		K.b(q[0], 0.96, q[1], q[0] + 0.14, 0.98, q[1] + 0.13, Color("#4a4a48"))
	K.b(0.15, 0.98, 0.34, 0.34, 1.12, 0.52, _r([Color("#a8432f"), Color("#7f8a8c"), Color("#4a6a7a")]))
	K.b(0.34, 1.05, 0.42, 0.44, 1.08, 0.45, Color("#2a2a2a"))
	K.b(w * 0.5, 0.9, 0.14, w * 0.5 + 0.5, 0.935, d - 0.12, Color("#55585a"))
	K.b(w * 0.5 + 0.22, 0.93, 0.06, w * 0.5 + 0.27, 1.18, 0.11, Color("#b8bab8"))
	K.b(w * 0.5 + 0.22, 1.13, 0.06, w * 0.5 + 0.27, 1.18, 0.27, Color("#b8bab8"))
	for q in 3:
		K.b(w - 0.42, 0.93 + q * 0.03, 0.2, w - 0.14, 0.955 + q * 0.03, 0.46, _r([Color("#d8d4c8"), Color("#b9c4c4")]))
	K.b(0.0, 1.55, 0, w * 0.45, 2.15, 0.34, a.darkened(0.05))
	K.b(w * 0.62, 1.55, 0, w, 2.15, 0.34, a.darkened(0.05))
	for q in [[0.03, w * 0.22], [w * 0.235, w * 0.44], [w * 0.64, w * 0.8], [w * 0.815, w - 0.03]]:
		K.b(q[0], 1.6, 0.34, q[1], 2.1, 0.36, a.lightened(0.08))


func _c_buzdolabi(w: float, d: float, _x) -> void:
	var a := _r([Color("#cfccc1"), Color("#b9c0be"), Color("#a9b8a8"), Color("#c8b48a")])
	K.b(0.02, 0.04, 0, w - 0.02, 1.85, d - 0.08, a)
	K.b(0.02, 0.08, d - 0.08, w - 0.02, 1.2, d - 0.02, a.lightened(0.07))
	K.b(0.02, 1.24, d - 0.08, w - 0.02, 1.83, d - 0.02, a.lightened(0.07))
	K.b(0.08, 0.7, d - 0.02, 0.12, 1.12, d + 0.02, Color("#7a7c78"))
	K.b(0.08, 1.32, d - 0.02, 0.12, 1.6, d + 0.02, Color("#7a7c78"))
	for q in 4:
		var u := rng.randf_range(0.25, w - 0.2)
		var y := rng.randf_range(0.85, 1.7)
		K.b(u, y, d - 0.02, u + 0.08, y + 0.08, d - 0.01, _r(MAL))
	K.b(0.3, 1.38, d - 0.02, 0.48, 1.62, d - 0.012, Color("#e2dcc6"))
	for q in 5:
		var u := rng.randf_range(0.05, w - 0.15)
		K.b(u, 0.08, d - 0.02, u + 0.07, 0.12 + rng.randf() * 0.12, d - 0.013, Color("#8a5434"))
	K.b(0.12, 1.85, 0.1, 0.5, 1.98, 0.4, Color("#9a7a4a"))


func _sandalye(u: float, dd: float, yn: int, a: Color) -> void:
	# yn: arkalığın yönü 0 duvar, 1 ön, 2 sol, 3 sağ
	for q in [[0.02, 0.02], [0.34, 0.02], [0.02, 0.34], [0.34, 0.34]]:
		K.b(u + q[0], 0, dd + q[1], u + q[0] + 0.05, 0.42, dd + q[1] + 0.05, a.darkened(0.12))
	K.b(u, 0.42, dd, u + 0.41, 0.47, dd + 0.41, a.lightened(0.08))
	match yn:
		0: K.b(u, 0.47, dd, u + 0.41, 0.95, dd + 0.05, a)
		1: K.b(u, 0.47, dd + 0.36, u + 0.41, 0.95, dd + 0.41, a)
		2: K.b(u, 0.47, dd, u + 0.05, 0.95, dd + 0.41, a)
		3: K.b(u + 0.36, 0.47, dd, u + 0.41, 0.95, dd + 0.41, a)


func _c_masa(w: float, d: float, _x) -> void:
	var a := _r(AHS)
	for q in [[0.05, 0.05], [w - 0.12, 0.05], [0.05, d - 0.12], [w - 0.12, d - 0.12]]:
		K.b(q[0], 0, q[1], q[0] + 0.07, 0.7, q[1] + 0.07, a.darkened(0.15))
	K.b(0, 0.7, 0, w, 0.77, d, a)
	var o2 := _r([Color("#c9bfa4"), Color("#a8564a"), Color("#6f8f94"), Color("#a9a05a")])
	if rng.randf() < 0.7:
		K.b(0.08, 0.77, -0.01, w - 0.08, 0.78, d + 0.01, o2)
		K.b(0.08, 0.55, d, w - 0.08, 0.78, d + 0.012, o2.darkened(0.1))
		for q in int(w / 0.25):
			K.b(0.14 + q * 0.25, 0.78, 0, 0.2 + q * 0.25, 0.783, d, o2.lightened(0.25))
	for q in 2:
		var u := 0.25 + q * (w - 0.75)
		K.b(u, 0.78, d * 0.3, u + 0.24, 0.8, d * 0.3 + 0.24, Color("#dcd8cc"))
		K.b(u + 0.05, 0.8, d * 0.3 + 0.05, u + 0.18, 0.815, d * 0.3 + 0.18, Color("#8a5a3a"))
	K.b(w * 0.5, 0.78, d * 0.55, w * 0.5 + 0.08, 1.02, d * 0.55 + 0.08, Color("#4f6f4f"))
	K.b(w * 0.3, 0.78, d * 0.7, w * 0.3 + 0.08, 0.88, d * 0.7 + 0.08, Color("#cfd6d4"))
	_sandalye(w * 0.5 - 0.6, -0.36, 0, a.lightened(0.05))
	_sandalye(w * 0.5 + 0.15, d - 0.05, 1, a.lightened(0.05))
	if rng.randf() < 0.6:
		_sandalye(w + 0.02, d * 0.25, 3, a.lightened(0.05))


func _c_kanepe(w: float, d: float, _x) -> void:
	var a := _r([Color("#4f6b80"), Color("#7a4a40"), Color("#66754a"), Color("#8a7044"), Color("#5a5068")])
	K.b(0.05, 0, 0.05, w - 0.05, 0.12, d - 0.05, Color("#2e241c"))
	K.b(0, 0.12, 0, w, 0.34, d - 0.02, a.darkened(0.12))
	K.b(0, 0.34, 0, w, 0.92, 0.24, a)
	K.b(0, 0.34, 0, 0.2, 0.62, d, a.lightened(0.05))
	K.b(w - 0.2, 0.34, 0, w, 0.62, d, a.lightened(0.05))
	var n := 3 if w > 1.9 else 2
	var g := (w - 0.4) / n
	for q in n:
		K.b(0.2 + q * g + 0.015, 0.34, 0.24, 0.2 + (q + 1) * g - 0.015, 0.5, d - 0.02, a.lightened(0.1))
		K.b(0.2 + q * g + 0.015, 0.5, 0.2, 0.2 + (q + 1) * g - 0.015, 0.86, 0.34, a.lightened(0.05))
	K.b(0.24, 0.5, 0.32, 0.6, 0.8, 0.46, _r([Color("#c9a05a"), Color("#b9b09a"), Color("#94544a")]))
	if rng.randf() < 0.6:   # battaniye
		var bt := _r([Color("#a8564a"), Color("#b9a878"), Color("#6f8f94")])
		K.b(w - 0.85, 0.5, 0.2, w - 0.35, 0.53, d, bt)
		K.b(w - 0.85, 0.2, d - 0.02, w - 0.35, 0.53, d + 0.015, bt.darkened(0.1))
		K.b(w - 0.85, 0.86, -0.0, w - 0.35, 0.95, 0.3, bt)


func _c_hali(w: float, d: float, _x) -> void:
	var a := _r([Color("#8a3f34"), Color("#3f5a70"), Color("#7a6a3a"), Color("#6a4a5a")])
	K.b(0, 0, 0, w, 0.014, d, a.darkened(0.2))
	K.b(0.12, 0.014, 0.12, w - 0.12, 0.018, d - 0.12, a)
	K.b(0.2, 0.018, 0.2, w - 0.2, 0.021, d - 0.2, a.lightened(0.18))
	K.b(0.28, 0.021, 0.28, w - 0.28, 0.024, d - 0.28, a)
	for q in 5:
		for t in 5:
			if (q + t) % 2 == 0 and absf(q - 2) + absf(t - 2) < 3.5:
				var u := w * 0.5 + (q - 2) * 0.2
				var v := d * 0.5 + (t - 2) * 0.24
				K.b(u - 0.07, 0.024, v - 0.08, u + 0.07, 0.027, v + 0.08, Color("#c9b07a"))
	for q in int(w / 0.12):
		K.b(q * 0.12 + 0.03, 0, -0.07, q * 0.12 + 0.07, 0.008, 0, Color("#c9bfa4"))
		K.b(q * 0.12 + 0.03, 0, d, q * 0.12 + 0.07, 0.008, d + 0.07, Color("#c9bfa4"))


func _c_sehpa(w: float, d: float, _x) -> void:
	var a := _r(AHS)
	for q in [[0.03, 0.03], [w - 0.09, 0.03], [0.03, d - 0.09], [w - 0.09, d - 0.09]]:
		K.b(q[0], 0, q[1], q[0] + 0.06, 0.36, q[1] + 0.06, a.darkened(0.15))
	K.b(0, 0.36, 0, w, 0.41, d, a.lightened(0.05))
	K.b(0.1, 0.41, 0.12, 0.42, 0.425, 0.42, Color("#cfc9b8"))
	K.b(0.14, 0.425, 0.16, 0.38, 0.43, 0.26, Color("#6a665c"))
	K.b(w - 0.2, 0.41, d - 0.25, w - 0.11, 0.51, d - 0.16, _r(MAL))


func _c_tv(w: float, d: float, _x) -> void:
	var a := _r(AHS)
	K.b(0, 0.06, 0, w, 0.45, d - 0.03, a)
	K.b(w * 0.5 - 0.01, 0.1, d - 0.03, w * 0.5 + 0.01, 0.42, d - 0.02, a.darkened(0.4))
	K.b(w * 0.18, 0.45, 0.04, w * 0.82, 0.98, d - 0.08, Color("#3a3632"))
	K.b(w * 0.22, 0.51, d - 0.08, w * 0.66, 0.93, d - 0.065, Color("#1b2a2c"))
	K.b(w * 0.25, 0.75, d - 0.065, w * 0.4, 0.9, d - 0.06, Color("#3f5a5c"))
	for q in 3:
		K.b(w * 0.7, 0.58 + q * 0.12, d - 0.08, w * 0.76, 0.64 + q * 0.12, d - 0.06, Color("#a8a294"))
	K.b(w * 0.45, 0.98, 0.15, w * 0.47, 1.3, 0.17, Color("#a8a8a4"))
	K.b(w * 0.55, 0.98, 0.15, w * 0.57, 1.24, 0.17, Color("#a8a8a4"))
	K.b(w * 0.3, 0.98, 0.1, w * 0.7, 0.985, d - 0.05, Color("#d8d0ba"))


func _c_kitaplik(w: float, d: float, _x) -> void:
	var a := _r(AHS)
	K.b(0, 0, 0, w, 1.95, 0.04, a.darkened(0.3))
	for s in [0.0, w - 0.05]:
		K.b(s, 0, 0, s + 0.05, 1.95, d, a)
	for t in 6:
		K.b(0, t * 0.38, 0, w, t * 0.38 + 0.04, d, a.lightened(0.05))
		if t < 5:
			var u := 0.07
			while u < w - 0.12:
				if rng.randf() < 0.82:
					K.b(u, t * 0.38 + 0.04, 0.06, u + 0.05, t * 0.38 + 0.04 + rng.randf_range(0.2, 0.3), d - 0.06, _r([Color("#8a3f34"), Color("#3f5a70"), Color("#5f6f3f"), Color("#b09a5a"), Color("#5a4a5a"), Color("#c0b8a0")]))
				u += 0.06


func _c_soba(w: float, _d: float, _x) -> void:
	var m := w * 0.5
	var a := Color("#57504a")
	K.b(m - 0.4, 0, 0.0, m + 0.4, 0.03, 0.5, Color("#8a8a86"))
	for q in [[m - 0.24, 0.06], [m + 0.18, 0.06], [m - 0.24, 0.38], [m + 0.18, 0.38]]:
		K.b(q[0], 0.03, q[1], q[0] + 0.06, 0.16, q[1] + 0.06, a.darkened(0.2))
	K.b(m - 0.26, 0.16, 0.05, m + 0.26, 0.85, 0.45, a)
	K.b(m - 0.3, 0.85, 0.02, m + 0.3, 0.9, 0.48, a.lightened(0.12))
	K.b(m - 0.16, 0.3, 0.45, m + 0.16, 0.58, 0.47, a.lightened(0.18))
	P.cerceve(K.yon, K.x0, K.z0, K.x1, K.z1)
	P.b(m - 0.1, 0.36, 0.47, m + 0.1, 0.48, 0.475, Color("#7a2f18"))
	K.b(m - 0.07, 0.9, 0.12, m + 0.07, 2.3, 0.26, Color("#6e6a64"))
	K.b(m - 0.07, 2.16, 0.0, m + 0.07, 2.3, 0.26, Color("#6e6a64"))
	K.b(m + 0.06, 0.9, 0.2, m + 0.26, 1.06, 0.4, Color("#a9aeac"))


func _c_bolme(w: float, d: float, _x) -> void:
	var c := Color(tema.r1).darkened(0.1)
	K.b(0, 0, 0, w, 1.5, d, c)
	K.b(-0.01, 1.5, -0.02, w + 0.01, 1.56, d + 0.02, Color(tema.r2))
	K.b(0, 0, d, w, 0.13, d + 0.02, Color(tema.r2).darkened(0.3))


func _c_anahtarlik(w: float, _d: float, _x) -> void:
	K.b(0, 1.3, 0, w, 2.0, 0.04, Color("#6a4a2c"))
	for q in 5:
		for t in 3:
			if rng.randf() < 0.75:
				K.b(0.12 + q * 0.21, 1.42 + t * 0.2, 0.04, 0.16 + q * 0.21, 1.54 + t * 0.2, 0.06, _r([Color("#c9a94a"), Color("#a9aeac")]))


func _c_rafdolap(w: float, d: float, x) -> void:
	var m := Color("#6f7a7c") if int(x) != 1 else Color("#6a4f33")
	for s in [0.0, w - 0.05]:
		for q in [0.0, d - 0.05]:
			K.b(s, 0, q, s + 0.05, 1.9, q + 0.05, m)
	for t in 4:
		var y := 0.1 + t * 0.55
		K.b(0, y, 0, w, y + 0.04, d, m.lightened(0.08))
		if t == 3: continue
		var u := 0.08
		while u < w - 0.25:
			var r := rng.randf()
			if r < 0.35:   # kavanoz
				K.b(u, y + 0.04, 0.12, u + 0.14, y + 0.24, 0.26, _r([Color("#a8432f"), Color("#7f8a3a"), Color("#c08a3a"), Color("#8f9a90")]))
				K.b(u, y + 0.24, 0.12, u + 0.14, y + 0.28, 0.26, Color("#b8b09a"))
				u += 0.18
			elif r < 0.7:   # koli
				K.b(u, y + 0.04, 0.06, u + 0.36, y + 0.34, d - 0.08, _r([Color("#a07c4c"), Color("#8f6d42")]))
				K.b(u + 0.15, y + 0.05, d - 0.08, u + 0.21, y + 0.34, d - 0.07, Color("#c9b98e"))
				u += 0.42
			else:
				u += 0.22


func _c_kazan(w: float, d: float, _x) -> void:
	var a := Color("#7a4034")
	K.b(0.1, 0, 0.1, w - 0.1, 0.15, d - 0.1, Color("#4a4844"))
	K.b(0.15, 0.15, 0.12, w - 0.15, 1.5, d - 0.12, a)
	K.b(0.05, 0.15, 0.25, w - 0.05, 1.5, d - 0.25, a.darkened(0.06))
	for y in [0.4, 1.2]:
		K.b(0.04, y, 0.1, w - 0.04, y + 0.06, d - 0.1, Color("#5a2e26"))
	K.b(w * 0.35, 0.3, d - 0.12, w * 0.65, 0.65, d - 0.06, Color("#3a3836"))
	K.b(w * 0.4, 0.9, d - 0.12, w * 0.52, 1.02, d - 0.08, Color("#d8d2bd"))
	K.b(w * 0.42, 1.5, d * 0.4, w * 0.58, 2.5, d * 0.4 + 0.2, Color("#8a8680"))
	K.b(-0.2, 0.7, 0.1, 0.15, 0.82, 0.22, Color("#9a6a3a"))


func _c_camasir(w: float, d: float, _x) -> void:
	K.b(0, 0, 0, w, 0.9, d - 0.03, Color("#c4c2b8"))
	K.b(0.14, 0.2, d - 0.03, w - 0.14, 0.62, d - 0.01, Color("#8a8f8f"))
	K.b(0.2, 0.26, d - 0.01, w - 0.2, 0.56, d, Color("#26343a"))
	K.b(0.05, 0.74, d - 0.03, w - 0.05, 0.86, d - 0.015, Color("#a4a69e"))
	K.b(0.1, 0.9, 0.1, 0.5, 1.12, 0.5, Color("#6f8f94"))
	K.b(0.14, 1.12, 0.14, 0.46, 1.2, 0.46, Color("#c9bfa4"))


func _c_dosek(w: float, d: float, _x) -> void:
	K.b(0, 0, 0, w, 0.16, d, Color("#a89d86"))
	for q in int(w / 0.3):
		K.b(q * 0.3 + 0.05, 0.16, 0.02, q * 0.3 + 0.1, 0.165, d - 0.02, Color("#7f8a94"))
	K.b(0.05, 0.16, 0.2, 0.5, 0.26, d - 0.2, Color("#c9c2b0"))
	K.b(w * 0.45, 0.16, 0.05, w - 0.02, 0.22, d + 0.05, Color("#5a6a4a"))


func _c_bisiklet(w: float, d: float, _x) -> void:
	var m := d * 0.5
	for u in [0.3, w - 0.3]:
		for k in 10:
			var a := k * TAU / 10.0
			K.b(u + cos(a) * 0.27 - 0.04, 0.3 + sin(a) * 0.27 - 0.04, m - 0.025, u + cos(a) * 0.27 + 0.04, 0.3 + sin(a) * 0.27 + 0.04, m + 0.025, Color("#22201e"))
	var r := Color("#a8432f")
	K.b(0.3, 0.3, m - 0.02, w * 0.5, 0.35, m + 0.02, r)
	K.b(0.45, 0.6, m - 0.02, w - 0.4, 0.65, m + 0.02, r)
	K.b(w * 0.45, 0.3, m - 0.02, w * 0.45 + 0.05, 0.8, m + 0.02, r)
	K.b(w - 0.42, 0.3, m - 0.02, w - 0.37, 0.88, m + 0.02, r)
	K.b(w * 0.45 - 0.1, 0.8, m - 0.05, w * 0.45 + 0.14, 0.86, m + 0.05, Color("#2a2420"))
	K.b(w - 0.45, 0.86, m - 0.24, w - 0.4, 0.9, m + 0.24, Color("#8a8c88"))


func _c_borular(w: float, _d: float, _x) -> void:
	for q in [[2.3, Color("#8a6a3a")], [2.12, Color("#6f7a7c")]]:
		K.b(0, q[0], 0.04, w, q[0] + 0.1, 0.14, q[1])
		for t in int(w / 1.6):
			K.b(0.8 + t * 1.6, q[0] - 0.02, 0.02, 0.88 + t * 1.6, q[0] + 0.12, 0.16, Color(q[1]).darkened(0.25))
	K.b(3.3, 0, 0.04, 3.4, 2.3, 0.14, Color("#8a6a3a"))
	K.b(3.24, 1.1, 0.02, 3.46, 1.2, 0.26, Color("#a8432f"))


func _c_koliler(w: float, d: float, _x) -> void:
	_koli(0, 0, 0.05, w * 0.55, 0.5, d - 0.1)
	_koli(w * 0.58, 0, 0.1, w, 0.4, d - 0.2)
	_koli(0.1, 0.5, 0.1, w * 0.5, 0.88, d - 0.25)


func _koli(u0: float, y: float, d0: float, u1: float, y1: float, d1: float) -> void:
	var c := _r([Color("#a07c4c"), Color("#8f6d42"), Color("#ad8a58")])
	K.b(u0, y, d0, u1, y1, d1, c)
	var m := (u0 + u1) / 2.0
	K.b(m - 0.04, y + 0.01, d0, m + 0.04, y1 + 0.004, d1 + 0.004, Color("#cbbb90"))
	K.b(u1 - 0.2, y + 0.08, d1, u1 - 0.06, y + 0.2, d1 + 0.006, Color("#d8d2bd"))


func _urunler(u0: float, u1: float, y: float, d0: float, d1: float, ec, doluluk := 0.5) -> void:
	var u := u0
	while u < u1 - 0.08:
		if rng.randf() > doluluk:
			u += 0.14
			continue
		var c: Color = _r(MAL) if not (ec is bool and ec) else _r([Color("#d8dcd6"), Color("#b9d0c8"), Color("#c0cfe0"), Color("#d8b8b0"), Color("#e0dcc0")])
		if ec is String:   # çay ocağı: bardak, kutu
			c = _r([Color("#a8432f"), Color("#c9d0cc"), Color("#7a4a2c"), Color("#c9a94a")])
		var g := rng.randf_range(0.08, 0.15)
		var kk := mini(3, int((u1 - u) / g))
		var hh := rng.randf_range(0.12, 0.24)
		for q in maxi(1, rng.randi() % maxi(1, kk + 1)):
			if u + g > u1:
				break
			K.b(u + 0.008, y, d0, u + g - 0.008, y + hh, d1, c)
			K.b(u + 0.02, y + hh * 0.35, d1, u + g - 0.02, y + hh * 0.65, d1 + 0.006, c.lightened(0.35))
			u += g
		u += 0.03


func _c_gondol(w: float, d: float, x) -> void:
	_dusen(w, d, x)
	var m := Color("#b9b6a8") if not (x is bool and x) else Color("#d2d6cf")
	K.b(0, 0, 0, w, 0.14, d, m.darkened(0.3))
	K.b(0, 0.14, d * 0.5 - 0.03, w, 1.45, d * 0.5 + 0.03, m.darkened(0.12))
	for s in [0.0, w - 0.04]:
		K.b(s, 0.14, 0, s + 0.04, 1.45, d, m)
	for t in 3:
		var y := 0.14 + t * 0.44
		K.b(0, y, 0, w, y + 0.035, d, m.lightened(0.06))
		K.b(0, y - 0.02, d, w, y + 0.035, d + 0.015, _r([Color("#a8432f"), Color("#c9a94a")]) if t == 1 else m)
		_urunler(0.06, w - 0.06, y + 0.035, d * 0.55, d - 0.04, x)
	K.b(0, 1.45, 0, w, 1.49, d, m.lightened(0.06))
	_urunler(0.06, w - 0.06, 1.49, d * 0.25, d * 0.7, x, 0.28)


func _dusen(w: float, d: float, x) -> void:
	for q in 3 + rng.randi() % 4:
		var u := rng.randf_range(0.0, w)
		var v := d + rng.randf_range(0.08, 0.5)
		var c := _r(MAL) if not (x is bool and x) else Color("#d0d6d0")
		K.b(u, 0.0, v, u + rng.randf_range(0.08, 0.2), 0.08, v + rng.randf_range(0.07, 0.14), c)


func _c_duvarraf(w: float, d: float, x) -> void:
	_dusen(w, d, x)
	var m := _r([Color("#8a6440"), Color("#b9b6a8")]) if not (x is bool and x) else Color("#d2d6cf")
	K.b(0, 0, 0, w, 2.0, 0.04, m.darkened(0.25))
	for s in range(0, int(w / 1.2) + 2):
		var u := minf(s * 1.2, w - 0.05)
		K.b(u, 0, 0, u + 0.05, 2.0, d, m)
	for t in 5:
		var y := 0.08 + t * 0.42
		K.b(0, y, 0, w, y + 0.035, d, m.lightened(0.07))
		if t < 4:
			_urunler(0.08, w - 0.08, y + 0.035, 0.1, d - 0.05, x, 0.46)


func _c_camdolap(w: float, d: float, _x) -> void:
	var a := _r([Color("#b8443a"), Color("#3f6da0"), Color("#d2d0c6")])
	K.b(0, 0, 0, w, 0.18, d - 0.03, a.darkened(0.25))
	K.b(0, 0.18, 0, w, 1.7, d - 0.06, Color("#d0cec4"))
	K.b(0, 1.7, 0, w, 1.98, d - 0.03, a)
	K.b(w * 0.15, 1.77, d - 0.03, w * 0.85, 1.9, d - 0.02, a.lightened(0.55))
	K.b(0.05, 0.22, d - 0.06, w - 0.05, 1.66, d - 0.05, Color("#22343a"))
	for t in 4:
		var y := 0.26 + t * 0.35
		K.b(0.06, y - 0.02, d - 0.05, w - 0.06, y, d - 0.04, Color("#9aa4a4"))
		var u := 0.1
		while u < w - 0.16:
			if rng.randf() < 0.6:
				var c := _r([Color("#a8432f"), Color("#c98a2f"), Color("#4f8d5e"), Color("#cfd6d4"), Color("#6a4a2a")])
				K.b(u, y, d - 0.05, u + 0.08, y + 0.18, d - 0.03, c)
				K.b(u + 0.02, y + 0.18, d - 0.05, u + 0.06, y + 0.24, d - 0.035, c.lightened(0.3))
			u += 0.11
	K.b(w - 0.12, 0.7, d - 0.03, w - 0.07, 1.2, d + 0.01, Color("#8a8c88"))
	K.b(w * 0.2, 0.5, d - 0.03, w * 0.24, 1.5, d - 0.025, Color("#5a7078"))


func _c_kasa(w: float, d: float, x) -> void:
	var a := Color("#d0d4cc") if x is bool and x else _r(AHS)
	K.b(0, 0, 0.05, w, 0.9, d, a)
	K.b(-0.03, 0.9, 0, w + 0.03, 0.97, d + 0.04, a.lightened(0.15))
	for q in int(w / 0.4):
		K.b(q * 0.4 + 0.05, 0.1, d, q * 0.4 + 0.36, 0.82, d + 0.012, a.lightened(0.07))
		K.b(q * 0.4 + 0.05, 0.1, 0.035, q * 0.4 + 0.36, 0.82, 0.05, a.lightened(0.07))
	var m := w * 0.55
	K.b(m, 0.97, 0.12, m + 0.45, 1.1, d - 0.1, Color("#4a4c4e"))
	K.b(m + 0.03, 1.1, d * 0.45, m + 0.42, 1.28, d - 0.12, Color("#5a5d5f"))
	P.cerceve(K.yon, K.x0, K.z0, K.x1, K.z1)
	P.b(m + 0.08, 1.16, d * 0.45 - 0.012, m + 0.36, 1.24, d * 0.45, Color("#3f7a4a"))
	for q in 4:
		K.b(m + 0.06 + q * 0.09, 1.1, 0.16, m + 0.12 + q * 0.09, 1.12, 0.24, Color("#cfcabb"))
	K.b(0.12, 0.97, 0.2, 0.3, 1.2, 0.38, Color("#c9d6d6"))
	for q in 4:
		K.b(0.14 + (q % 2) * 0.08, 1.0 + q * 0.045, 0.22, 0.2 + (q % 2) * 0.08, 1.05 + q * 0.045, 0.39, _r(MAL))
	K.b(0.4, 0.97, 0.25, 0.7, 0.99, 0.45, Color("#d8d2bd"))


## Asılı et parçası: çengel, but / kaburga
func _et(u: float, y: float, d: float, kal: float, t: int) -> void:
	var e := Color("#8f342c").lerp(Color("#6e2822"), rng.randf())
	var yg := Color("#d9c4ab")
	K.b(u - 0.012, y - 0.1, d, u + 0.012, y, d + 0.02, Color("#8a8e90"))
	if t == 0:      # but
		K.b(u - kal * 0.5, y - 0.3, d - 0.03, u + kal * 0.5, y - 0.1, d + 0.08, e)
		K.b(u - kal * 0.85, y - 0.72, d - 0.05, u + kal * 0.85, y - 0.3, d + 0.12, e.lightened(0.06))
		K.b(u - kal * 0.85, y - 0.72, d + 0.12, u - kal * 0.3, y - 0.36, d + 0.13, yg)
		K.b(u - kal * 0.4, y - 0.84, d - 0.02, u + kal * 0.4, y - 0.72, d + 0.09, e.darkened(0.1))
	elif t == 1:    # kaburga
		K.b(u - kal, y - 0.86, d - 0.03, u + kal, y - 0.1, d + 0.06, e)
		for q in 6:
			K.b(u - kal * 0.9, y - 0.8 + q * 0.115, d + 0.06, u + kal * 0.9, y - 0.755 + q * 0.115, d + 0.075, yg)
	else:           # sucuk dizisi
		for q in 5:
			K.b(u - 0.05, y - 0.24 - q * 0.13, d - 0.01, u + 0.05, y - 0.13 - q * 0.13, d + 0.07, Color("#7a2f24").lightened(0.05 * (q % 2)))


func _c_etaski(w: float, _d: float, _x) -> void:
	for y in [1.92]:
		K.b(0, y, 0.2, w, y + 0.05, 0.25, Color("#9aa0a2"))
		for u in [0.05, w * 0.5, w - 0.1]:
			K.b(u, y, 0, u + 0.05, y + 0.05, 0.22, Color("#7d8284"))
	K.b(0, 0.0, 0, w, 0.06, 0.42, Color("#8a8d8a"))     # damlalık oluğu
	K.b(0.05, 0.06, 0.05, w - 0.05, 0.07, 0.37, Color("#5b2520"))
	var u2 := 0.3
	var i := 0
	while u2 < w - 0.2:
		_et(u2, 1.92, 0.2, 0.13 + rng.randf() * 0.04, [0, 1, 2, 0, 1][i % 5])
		i += 1
		u2 += 0.46


func _c_etvitrin(w: float, d: float, _x) -> void:
	var bz := Color("#c9c6ba")
	K.b(0, 0, 0.04, w, 0.62, d - 0.04, bz)
	K.b(0, 0.06, d - 0.04, w, 0.5, d - 0.03, Color("#a03a30"))          # kırmızı kuşak
	K.b(0, 0.0, d - 0.04, w, 0.06, d, Color("#5a5c5b"))
	K.b(0, 0.62, 0, w, 0.68, d, Color("#dedcd2"))
	K.b(0.04, 0.68, 0.12, w - 0.04, 0.7, d - 0.06, Color("#aeb4b4"))
	var u := 0.1
	while u < w - 0.4:   # tepsiler
		K.b(u, 0.7, 0.18, u + 0.36, 0.73, d - 0.12, Color("#8d9494"))
		var t := rng.randi() % 4
		if rng.randf() < 0.8:
			for q in 5:
				var a := u + 0.04 + (q % 3) * 0.1
				var b2 := 0.22 + (q / 3) * 0.17
				var c: Color = [Color("#96382f"), Color("#7e2d27"), Color("#b2564a"), Color("#c9a08a")][t].darkened(rng.randf() * 0.2)
				K.b(a, 0.73, b2, a + 0.085, 0.79 + 0.02 * (q % 2), b2 + 0.13, c)
				if t < 2:
					K.b(a, 0.79 + 0.02 * (q % 2), b2, a + 0.02, 0.795 + 0.02 * (q % 2), b2 + 0.13, Color("#dcc8b0"))
		u += 0.42
	for k in [0.0, w - 0.04]:
		K.b(k, 0.68, 0.06, k + 0.04, 1.1, d, Color("#8a9092"))
	K.b(0, 1.08, 0.06, w, 1.12, d * 0.62, Color("#b9c4c4"))
	K.b(0, 0.7, d - 0.02, w, 0.74, d, Color("#8a9092"))
	# tartı ve kâğıt rulosu
	var m := w * 0.72
	K.b(m, 1.12, 0.12, m + 0.32, 1.2, 0.38, Color("#c4c0b2"))
	K.b(m + 0.03, 1.2, 0.14, m + 0.29, 1.225, 0.36, Color("#8f9698"))
	K.b(m + 0.1, 1.2, 0.36, m + 0.22, 1.42, 0.39, Color("#c4c0b2"))


func _c_dograma(w: float, d: float, _x) -> void:
	for q in [[0.05, 0.05], [w - 0.15, 0.05], [0.05, d - 0.15], [w - 0.15, d - 0.15]]:
		K.b(q[0], 0, q[1], q[0] + 0.1, 0.5, q[1] + 0.1, Color("#5f4330"))
	K.b(0, 0.5, 0, w, 0.82, d, Color("#9a7448"))
	for q in 5:
		K.b(q * w / 5.0, 0.5, d, q * w / 5.0 + 0.015, 0.82, d + 0.008, Color("#6f5232"))
	K.b(0.06, 0.82, 0.06, w - 0.06, 0.83, d - 0.06, Color("#86603c"))
	K.b(0.1, 0.83, 0.1, 0.34, 0.836, 0.4, Color("#5b1f1b"))
	K.b(0.12, 0.83, 0.14, 0.32, 0.92, 0.3, Color("#8f342c"))
	K.b(0.12, 0.92, 0.14, 0.17, 0.925, 0.3, Color("#dcc8b0"))
	K.b(w - 0.3, 0.83, 0.42, w - 0.14, 0.845, 0.46, Color("#5f4330"))   # bıçak
	K.b(w - 0.3, 0.83, 0.2, w - 0.22, 0.842, 0.42, Color("#b9c0c2"))


func _c_sebze(w: float, d: float, _x) -> void:
	var n := 3
	var g := w / n
	for q in n:
		var u := q * g
		K.b(u + 0.02, 0, 0.05, u + g - 0.02, 0.3, d, Color("#7a5a36"))
		K.b(u + 0.02, 0.3, 0.05, u + g - 0.02, 0.36, 0.1, Color("#94703f"))
		K.b(u + 0.02, 0.3, d - 0.05, u + g - 0.02, 0.36, d, Color("#94703f"))
		var c: Color = [Color("#a8432f"), Color("#c98a2f"), Color("#5f7a3a"), Color("#8a6a4a")][(q + rng.randi() % 2) % 4]
		for t in 12:
			var uu := u + 0.06 + rng.randf() * (g - 0.24)
			var dd := 0.12 + rng.randf() * (d - 0.3)
			var y := 0.3 + rng.randf() * 0.06
			K.b(uu, y, dd, uu + 0.1, y + 0.09, dd + 0.1, c.darkened(rng.randf() * 0.35))


func _c_ocak(w: float, d: float, x) -> void:
	var m := Color("#8f9496")
	K.b(0, 0, 0, w, 0.88, d - 0.03, Color("#6a5038"))
	K.b(0, 0.88, 0, w, 0.95, d, m)
	for q in int(w / 0.5):
		K.b(q * 0.5 + 0.04, 0.08, d - 0.03, q * 0.5 + 0.46, 0.82, d - 0.015, Color("#7f6044"))
	for q in int(w / 0.2):
		for t in 4:
			K.b(q * 0.2 + 0.01, 0.97 + t * 0.18, 0, q * 0.2 + 0.19, 1.13 + t * 0.18, 0.012, [Color("#c9d0cc"), Color("#7fa39a")][(q + t) % 2])
	if x is bool and x:   # lokanta: ızgara ve tencereler
		K.b(0.15, 0.95, 0.12, 1.0, 1.05, d - 0.1, Color("#2e2c2a"))
		for q in 6:
			K.b(0.2 + q * 0.13, 1.05, 0.15, 0.24 + q * 0.13, 1.07, d - 0.13, Color("#6a6a66"))
		for q in 3:
			K.b(1.15 + q * 0.4, 0.95, 0.15, 1.45 + q * 0.4, 1.2, 0.45, Color("#a9aeac"))
			K.b(1.13 + q * 0.4, 1.2, 0.13, 1.47 + q * 0.4, 1.23, 0.47, Color("#8a8f8f"))
	else:   # semaver ve bardaklar
		var sc := Color("#c2a24a") if rng.randf() < 0.5 else Color("#b4b8b8")
		K.b(0.3, 0.95, 0.14, 0.72, 1.0, 0.54, sc.darkened(0.2))
		K.b(0.34, 1.0, 0.18, 0.68, 1.42, 0.5, sc)
		K.b(0.3, 1.1, 0.14, 0.72, 1.3, 0.54, sc.lightened(0.08))
		K.b(0.4, 1.42, 0.24, 0.62, 1.56, 0.44, sc.darkened(0.08))
		K.b(0.45, 1.56, 0.28, 0.57, 1.7, 0.4, Color("#cfd2cc"))
		K.b(0.48, 1.06, 0.54, 0.54, 1.12, 0.64, sc)
		for q in 10:
			var u := 0.95 + (q % 5) * 0.12
			var dd := 0.2 + (q / 5) * 0.14
			K.b(u, 0.95, dd, u + 0.07, 1.06, dd + 0.07, Color("#8a3320") if rng.randf() < 0.6 else Color("#c9d6d6"))
		K.b(1.75, 0.95, 0.15, 2.15, 0.98, 0.5, Color("#b4b8b8"))
		for q in 4:
			K.b(1.8 + (q % 2) * 0.17, 0.98, 0.2 + (q / 2) * 0.14, 1.88 + (q % 2) * 0.17, 1.07, 0.28 + (q / 2) * 0.14, Color("#8a3320"))
	K.b(w - 0.35, 0.95, 0.12, w - 0.1, 1.25, 0.4, Color("#a07c4c"))


func _c_masatakim(w: float, d: float, x) -> void:
	var a := _r(AHS)
	K.b(w * 0.5 - 0.05, 0, d * 0.5 - 0.05, w * 0.5 + 0.05, 0.66, d * 0.5 + 0.05, Color("#3a3836"))
	K.b(w * 0.25, 0, d * 0.25, w * 0.75, 0.04, d * 0.75, Color("#3a3836"))
	K.b(0, 0.66, 0, w, 0.72, d, a)
	var lok: bool = x is bool and x
	if lok:
		for q in 6:
			for t in 6:
				if (q + t) % 2 == 0:
					K.b(q * w / 6.0, 0.72, t * d / 6.0, (q + 1) * w / 6.0, 0.725, (t + 1) * d / 6.0, Color("#a8432f"))
				else:
					K.b(q * w / 6.0, 0.72, t * d / 6.0, (q + 1) * w / 6.0, 0.724, (t + 1) * d / 6.0, Color("#d8d2c2"))
	elif rng.randf() < 0.6:   # tavla
		K.b(0.2, 0.72, 0.18, w - 0.2, 0.75, d - 0.18, Color("#5a3a20"))
		K.b(0.24, 0.75, 0.22, w - 0.24, 0.755, d - 0.22, Color("#b08a52"))
		for q in 6:
			K.b(0.26 + q * 0.065, 0.755, 0.24, 0.29 + q * 0.065, 0.76, 0.38, Color("#6a2f22") if q % 2 == 0 else Color("#2e2420"))
			K.b(0.26 + q * 0.065, 0.755, d - 0.38, 0.29 + q * 0.065, 0.76, d - 0.24, Color("#2e2420") if q % 2 == 0 else Color("#6a2f22"))
	K.b(0.08, 0.72, 0.08, 0.18, 0.735, 0.18, Color("#cfd6d4"))
	K.b(0.1, 0.735, 0.1, 0.16, 0.83, 0.16, Color("#8a3320"))
	K.b(w - 0.18, 0.72, d - 0.2, w - 0.08, 0.76, d - 0.1, Color("#6a6a66"))
	var s := a.lightened(0.08) if lok else _r([Color("#8a6440"), Color("#a8432f"), Color("#4f6b80")])
	if lok:
		_sandalye(w * 0.5 - 0.2, -0.42, 0, s)
		_sandalye(w * 0.5 - 0.2, d + 0.01, 1, s)
	else:   # tabureler
		for q in [[w * 0.5 - 0.16, -0.38], [w * 0.5 - 0.16, d + 0.06], [-0.4, d * 0.5 - 0.16], [w + 0.08, d * 0.5 - 0.16]]:
			if rng.randf() < 0.85:
				for t in [[0.02, 0.02], [0.25, 0.02], [0.02, 0.25], [0.25, 0.25]]:
					K.b(q[0] + t[0], 0, q[1] + t[1], q[0] + t[0] + 0.05, 0.38, q[1] + t[1] + 0.05, s.darkened(0.25))
				K.b(q[0], 0.38, q[1], q[0] + 0.32, 0.43, q[1] + 0.32, s)


func _c_tvduvar(w: float, _d: float, _x) -> void:
	K.b(0.1, 1.65, 0, w - 0.1, 1.7, 0.4, Color("#5a4028"))
	K.b(0.16, 1.7, 0.04, w - 0.16, 2.2, 0.36, Color("#2e2c2a"))
	K.b(0.2, 1.75, 0.36, w - 0.26, 2.15, 0.375, Color("#1d2c30"))


func _c_aynatezgah(w: float, d: float, _x) -> void:
	K.b(0, 0.1, 0, w, 0.78, d - 0.1, Color("#8a6440"))
	K.b(0, 0.78, 0, w, 0.84, d, Color("#cfccc0"))
	for q in 3:
		K.b(q * w / 3.0 + 0.03, 0.5, d - 0.1, (q + 1) * w / 3.0 - 0.03, 0.72, d - 0.085, Color("#a07a50"))
	K.b(0.08, 0.98, 0, w - 0.08, 2.05, 0.04, Color("#6a4a2c"))
	P.cerceve(K.yon, K.x0, K.z0, K.x1, K.z1)
	P.b(0.13, 1.03, 0.04, w - 0.13, 2.0, 0.05, Color("#8fa8ae") if not yan else Color("#2a3234"))
	P.b(0.25, 1.25, 0.05, 0.4, 1.9, 0.052, Color("#b8ccd0") if not yan else Color("#3a4244"))
	for q in 7:
		var u := 0.1 + q * (w - 0.3) / 6.0
		if rng.randf() < 0.75:
			var c := _r([Color("#4f8d9a"), Color("#c98a2f"), Color("#a8432f"), Color("#d8d4c8"), Color("#5f7a3a")])
			K.b(u, 0.84, 0.1, u + 0.07, 0.84 + rng.randf_range(0.12, 0.22), 0.17, c)
	K.b(w * 0.4, 0.84, 0.26, w * 0.4 + 0.22, 0.855, 0.36, Color("#d8d4c8"))
	K.b(w * 0.7, 0.84, 0.28, w * 0.7 + 0.2, 0.87, 0.31, Color("#2a2826"))


func _c_koltukb(w: float, d: float, _x) -> void:
	# berber koltuğu: duvara (aynaya) bakar
	var a := _r([Color("#8a2f28"), Color("#2f4a5e"), Color("#3a3432")])
	K.b(w * 0.5 - 0.22, 0, d * 0.5 - 0.22, w * 0.5 + 0.22, 0.06, d * 0.5 + 0.22, Color("#9a9c98"))
	K.b(w * 0.5 - 0.06, 0.06, d * 0.5 - 0.06, w * 0.5 + 0.06, 0.4, d * 0.5 + 0.06, Color("#b4b6b2"))
	K.b(0.08, 0.4, 0.1, w - 0.08, 0.54, d - 0.08, a)
	K.b(0.08, 0.54, d - 0.16, w - 0.08, 1.1, d - 0.04, a.lightened(0.05))
	K.b(w * 0.5 - 0.13, 1.1, d - 0.14, w * 0.5 + 0.13, 1.28, d - 0.06, a)
	for s in [0.02, w - 0.09]:
		K.b(s, 0.54, 0.16, s + 0.07, 0.72, 0.22, Color("#b4b6b2"))
		K.b(s, 0.72, 0.14, s + 0.07, 0.77, d - 0.1, a.darkened(0.2))
	K.b(0.14, 0.14, -0.16, w - 0.14, 0.18, 0.02, Color("#b4b6b2"))
	for q in 14:   # yerde saç
		var u := rng.randf_range(-0.3, w + 0.2)
		var v := rng.randf_range(-0.2, d + 0.3)
		K.b(u, 0.002, v, u + rng.randf_range(0.04, 0.12), 0.012, v + 0.03, _r([Color("#3a2a1c"), Color("#5a4028"), Color("#2a2420")]))


func _c_lavabo(w: float, d: float, _x) -> void:
	K.b(0, 0, 0, w, 0.8, d - 0.05, Color("#b9b6a8"))
	K.b(0, 0.8, 0, w, 0.88, d, Color("#d8d6cc"))
	for q in 2:
		var u := 0.15 + q * w * 0.5
		K.b(u, 0.85, 0.1, u + 0.45, 0.885, d - 0.06, Color("#6f8088"))
		K.b(u + 0.2, 0.88, 0.04, u + 0.25, 1.12, 0.09, Color("#a9aeac"))
		K.b(u + 0.2, 1.07, 0.04, u + 0.25, 1.12, 0.24, Color("#a9aeac"))
	K.b(w * 0.3, 1.3, 0, w * 0.7, 1.36, 0.2, Color("#8a6440"))
	for q in 4:
		K.b(w * 0.32 + q * 0.14, 1.36, 0.04, w * 0.32 + q * 0.14 + 0.09, 1.52, 0.14, _r([Color("#d8d4c8"), Color("#4f8d9a"), Color("#c98a2f")]))


## Demir parmaklık (nezarethane)
func _c_parmaklik(w: float, d: float, _x) -> void:
	var c := Color("#3a4146")
	K.b(0, 0.0, 0, w, 0.08, d, c)
	K.b(0, 1.72, 0, w, 1.82, d, c)
	K.b(0, 0.92, 0, w, 0.98, d, c)
	var u := 0.06
	while u < w - 0.04:
		K.b(u, 0.08, d * 0.3, u + 0.05, 1.72, d * 0.7, c.lightened(0.08 if int(u * 10.0) % 3 == 0 else 0.0))
		u += 0.2


## Silah dolabı: kapağı aralık çelik dolap, içinde askılık
func _c_silahdolap(w: float, d: float, _x) -> void:
	var c := Color("#46545a")
	K.b(0, 0, 0, w, 1.85, d, c)
	K.b(0.08, 0.12, d - 0.02, w * 0.5 - 0.02, 1.75, d + 0.02, Color("#14181a"))
	K.b(w * 0.5 + 0.02, 0.1, d, w - 0.06, 1.77, d + 0.04, c.lightened(0.1))
	K.b(w * 0.5 + 0.08, 0.85, d + 0.04, w * 0.5 + 0.14, 1.05, d + 0.07, Color("#c9a94a"))
	for i in 3:
		K.b(0.14 + i * 0.14, 0.4, d + 0.02, 0.18 + i * 0.14, 1.5, d + 0.05, Color("#6a4a2e") if i % 2 == 0 else Color("#2a2c30"))
	K.b(0.08, 1.2, d + 0.02, w * 0.5 - 0.02, 1.26, d + 0.06, Color("#6d7370"))


func _c_bank(w: float, d: float, _x) -> void:
	var a := _r([Color("#5f7484"), Color("#8a4a34"), Color("#8a6440")])
	for s in [0.1, w - 0.2]:
		K.b(s, 0, 0.08, s + 0.08, 0.4, d - 0.08, Color("#3a3a38"))
	var n := maxi(2, int(w / 0.55))
	var g := w / n
	for q in n:
		K.b(q * g + 0.02, 0.4, 0.06, (q + 1) * g - 0.02, 0.47, d - 0.02, a)
		K.b(q * g + 0.02, 0.5, 0.03, (q + 1) * g - 0.02, 0.9, 0.09, a.lightened(0.05))
	if rng.randf() < 0.6:
		K.b(0.3, 0.47, 0.15, 0.6, 0.485, 0.38, Color("#cfc9b8"))


func _c_masao(w: float, d: float, _x) -> void:
	var a := _r([Color("#8a7050"), Color("#7a6248"), Color("#a08a66"), Color("#6f6a62")])
	K.b(0, 0.7, 0, w, 0.76, d, a.lightened(0.08))
	K.b(0.03, 0, 0.05, 0.45, 0.7, d - 0.05, a)
	K.b(w - 0.09, 0, 0.05, w - 0.03, 0.7, d - 0.05, a)
	K.b(0.45, 0.25, 0.05, w - 0.09, 0.7, 0.09, a.darkened(0.1))
	for q in 3:
		K.b(0.06, 0.06 + q * 0.21, d - 0.05, 0.42, 0.24 + q * 0.21, d - 0.035, a.lightened(0.06))
		K.b(0.19, 0.14 + q * 0.21, d - 0.035, 0.29, 0.16 + q * 0.21, d - 0.015, Color("#8a8c88"))
	var m := w * 0.55
	K.b(m - 0.12, 0.76, 0.16, m + 0.12, 0.79, 0.34, Color("#5a5c5a"))
	K.b(m - 0.04, 0.79, 0.2, m + 0.04, 0.88, 0.26, Color("#5a5c5a"))
	K.b(m - 0.28, 0.86, 0.12, m + 0.28, 1.24, 0.3, Color("#c0bba8"))
	K.b(m - 0.23, 0.91, 0.3, m + 0.23, 1.19, 0.312, Color("#1f2c2a"))
	K.b(m - 0.2, 1.08, 0.312, m - 0.02, 1.15, 0.316, Color("#3a5a48"))
	K.b(m - 0.24, 0.76, 0.42, m + 0.22, 0.785, 0.58, Color("#a8a491"))
	for q in 4:
		K.b(w - 0.42, 0.76 + q * 0.012, 0.15 + q * 0.01, w - 0.14, 0.772 + q * 0.012, 0.5 + q * 0.01, _r([Color("#dcd7c6"), Color("#cfc9b4"), Color("#b9c4cc")]))
	K.b(0.14, 0.76, 0.2, 0.23, 0.87, 0.29, _r(MAL))
	K.b(0.28, 0.76, 0.14, 0.4, 0.92, 0.3, _r([Color("#8a3f34"), Color("#3f5a70")]))
	# sandalye (tekerlekli), masanın önünde
	var u := m - 0.22
	var dd := d + 0.04
	K.b(u + 0.02, 0.03, dd + 0.18, u + 0.42, 0.07, dd + 0.24, Color("#2a2a2a"))
	K.b(u + 0.19, 0.03, dd + 0.02, u + 0.25, 0.07, dd + 0.42, Color("#2a2a2a"))
	K.b(u + 0.19, 0.07, dd + 0.18, u + 0.25, 0.4, dd + 0.24, Color("#6a6c6a"))
	K.b(u, 0.4, dd, u + 0.44, 0.48, dd + 0.42, Color("#3f4a58"))
	K.b(u + 0.03, 0.55, dd + 0.36, u + 0.41, 1.0, dd + 0.42, Color("#465262"))


func _c_toplanti(w: float, d: float, _x) -> void:
	K.b(0, 0.68, 0, w, 0.75, d, Color("#8a6a48"))
	K.b(0.15, 0, d * 0.3, 0.3, 0.68, d * 0.7, Color("#5a5c5a"))
	K.b(w - 0.3, 0, d * 0.3, w - 0.15, 0.68, d * 0.7, Color("#5a5c5a"))
	for q in 5:
		var u := rng.randf_range(0.1, w - 0.35)
		var v := rng.randf_range(0.08, d - 0.35)
		K.b(u, 0.75, v, u + 0.2, 0.756 + q * 0.001, v + 0.28, _r([Color("#dcd7c6"), Color("#b9c4cc")]))
	for q in 2:
		_sandalye(0.2 + q * 0.75, -0.44, 0, Color("#465262"))
		_sandalye(0.2 + q * 0.75, d + 0.03, 1, Color("#465262"))


func _c_dosya(w: float, d: float, x) -> void:
	var m: Color = [Color("#7a8484"), Color("#6f7a70"), Color("#86806e")][int(x) % 3]
	K.b(0, 0, 0, w, 1.42, d - 0.03, m)
	for q in 4:
		var y := 0.05 + q * 0.34
		var ac := 0.24 if rng.randf() < 0.16 else 0.0
		K.b(0.04, y, d - 0.03, w - 0.04, y + 0.31, d - 0.01 + ac, m.lightened(0.09))
		K.b(w * 0.5 - 0.09, y + 0.2, d - 0.01 + ac, w * 0.5 + 0.09, y + 0.23, d + 0.015 + ac, Color("#3e4444"))
		K.b(w * 0.5 - 0.08, y + 0.08, d - 0.01 + ac, w * 0.5 + 0.08, y + 0.15, d - 0.004 + ac, Color("#d8d2bd"))
		if ac > 0.0:
			for t in 4:
				K.b(0.1 + t * 0.15, y + 0.31, d, 0.2 + t * 0.15, y + 0.36, d + 0.2, _r([Color("#c9a94a"), Color("#dcd7c6"), Color("#a8432f")]))
	K.b(0.08, 1.42, 0.08, 0.4, 1.62, 0.42, _r([Color("#a07c4c"), Color("#8f6d42")]))


func _c_otomat(w: float, d: float, _x) -> void:
	var a := _r([Color("#a8352c"), Color("#2f5a80"), Color("#3f7a5a")])
	K.b(0, 0, 0, w, 1.95, d - 0.04, a)
	K.b(0.07, 0.55, d - 0.04, w * 0.68, 1.8, d - 0.02, Color("#1f2c30"))
	for t in 4:
		var y := 0.62 + t * 0.29
		K.b(0.09, y - 0.02, d - 0.02, w * 0.66, y, d - 0.01, Color("#8a9090"))
		for q in 4:
			if rng.randf() < 0.55:
				K.b(0.11 + q * 0.13, y, d - 0.02, 0.2 + q * 0.13, y + 0.17, d - 0.005, _r(MAL))
	K.b(w * 0.74, 1.1, d - 0.04, w - 0.08, 1.6, d - 0.02, Color("#c9c6ba"))
	for q in 6:
		K.b(w * 0.76 + (q % 2) * 0.07, 1.15 + (q / 2) * 0.1, d - 0.02, w * 0.76 + 0.05 + (q % 2) * 0.07, 1.21 + (q / 2) * 0.1, d - 0.01, Color("#4a4c4e"))
	K.b(0.12, 0.18, d - 0.04, w * 0.62, 0.42, d - 0.02, Color("#1a1a1a"))
	K.b(0.1, 1.83, d - 0.04, w - 0.1, 1.91, d - 0.02, a.lightened(0.5))


func _c_ecza(w: float, _d: float, _x) -> void:
	K.b(0, 1.25, 0, w, 1.75, 0.2, Color("#dcdad0"))
	K.b(w * 0.5 - 0.05, 1.35, 0.2, w * 0.5 + 0.05, 1.65, 0.21, Color("#b8362c"))
	K.b(w * 0.5 - 0.15, 1.45, 0.2, w * 0.5 + 0.15, 1.55, 0.21, Color("#b8362c"))


func _c_sebil(w: float, d: float, _x) -> void:
	K.b(0.02, 0, 0.02, w - 0.02, 0.95, d - 0.02, Color("#d0cec4"))
	K.b(0.07, 0.95, 0.07, w - 0.07, 1.4, d - 0.07, Color("#7fa6b8"))
	K.b(0.1, 0.62, d - 0.02, 0.17, 0.7, d + 0.02, Color("#3f6da0"))
	K.b(w - 0.17, 0.62, d - 0.02, w - 0.1, 0.7, d + 0.02, Color("#a8432f"))


func _c_bitki(w: float, d: float, _x) -> void:
	K.b(0.1, 0, 0.1, w - 0.1, 0.35, d - 0.1, Color("#8a4a34"))
	K.b(0.07, 0.3, 0.07, w - 0.07, 0.36, d - 0.07, Color("#9c5840"))
	for q in 12:
		var a := q * TAU / 12.0
		var r := rng.randf_range(0.08, 0.3)
		var y := 0.4 + rng.randf() * 0.6
		var u := w * 0.5 + cos(a) * r
		var v := d * 0.5 + sin(a) * r
		K.b(u - 0.07, y, v - 0.05, u + 0.07, y + 0.07, v + 0.05, _r([Color("#6a7a3a"), Color("#8a7a3f"), Color("#566a32")]))
	K.b(w * 0.5 - 0.02, 0.3, d * 0.5 - 0.02, w * 0.5 + 0.02, 0.9, d * 0.5 + 0.02, Color("#6a5030"))


func _c_tahta(w: float, _d: float, _x) -> void:
	K.b(0, 0.95, 0, w, 2.15, 0.05, Color("#7a5534"))
	K.b(0.07, 1.02, 0.05, w - 0.07, 2.08, 0.06, Color("#2f4a3c"))
	for q in 3:
		var u := 0.25
		while u < w - 0.6:
			var l := rng.randf_range(0.12, 0.35)
			if rng.randf() < 0.75:
				K.b(u, 1.8 - q * 0.22, 0.06, u + l, 1.825 - q * 0.22, 0.064, Color("#c9cfc4"))
			u += l + 0.08
	K.b(0.1, 0.93, 0.05, w - 0.1, 0.97, 0.14, Color("#8a6440"))


func _c_sira(w: float, d: float, _x) -> void:
	var a := Color("#a8804e")
	K.b(0, 0.62, 0, w, 0.67, d * 0.45, a)
	K.b(0.03, 0.4, 0.03, w - 0.03, 0.62, 0.06, a.darkened(0.15))
	K.b(0, 0.36, d * 0.6, w, 0.41, d, a.lightened(0.05))
	for s in [0.05, w - 0.1]:
		K.b(s, 0, 0.05, s + 0.05, 0.62, 0.1, Color("#4a5a5a"))
		K.b(s, 0, d - 0.12, s + 0.05, 0.36, d - 0.07, Color("#4a5a5a"))
	K.b(0.2, 0.67, 0.06, 0.45, 0.69, 0.26, _r([Color("#3f5a70"), Color("#a8432f")]))
	K.b(w - 0.45, 0.67, 0.08, w - 0.2, 0.675, 0.28, Color("#dcd7c6"))


func _c_sandik(w: float, d: float, _x) -> void:
	_tahta_kasa(0, 0, 0, w, 0.7, d)


func _tahta_kasa(u0: float, y0: float, d0: float, u1: float, y1: float, d1: float) -> void:
	var a := _r([Color("#8a6238"), Color("#7a5430"), Color("#94703f")])
	K.b(u0 + 0.03, y0, d0 + 0.03, u1 - 0.03, y1 - 0.02, d1 - 0.03, a.darkened(0.15))
	var n := 4
	var g := (u1 - u0) / n
	for q in n:
		K.b(u0 + q * g + 0.012, y0 + 0.02, d1 - 0.03, u0 + (q + 1) * g - 0.012, y1 - 0.02, d1 - 0.01, a)
		K.b(u0 + q * g + 0.012, y1 - 0.02, d0, u0 + (q + 1) * g - 0.012, y1, d1, a.lightened(0.07))
	for y in [y0 + 0.04, y1 - 0.14]:
		K.b(u0, y, d1 - 0.01, u1, y + 0.09, d1 + 0.01, a.lightened(0.1))
	for s in [u0, u1 - 0.07]:
		K.b(s, y0, d1 - 0.01, s + 0.07, y1, d1 + 0.015, a.lightened(0.03))


func _c_kolistok(w: float, d: float, _x) -> void:
	_palet_taban(w, d)
	_tahta_kasa(0.02, 0.14, 0.02, w * 0.5, 0.75, d - 0.05)
	_tahta_kasa(w * 0.5 + 0.02, 0.14, 0.05, w - 0.02, 0.68, d - 0.03)
	if rng.randf() < 0.7:
		_koli(w * 0.12, 0.75, 0.15, w * 0.6, 1.15, d - 0.3)
	_koli(w * 0.58, 0.68, 0.3, w * 0.92, 0.95, d - 0.25)


func _palet_taban(w: float, d: float) -> void:
	for q in 3:
		K.b(0, 0, q * (d - 0.1) / 2.0, w, 0.09, q * (d - 0.1) / 2.0 + 0.1, Color("#6a4f33"))
	for q in 6:
		K.b(q * w / 6.0 + 0.01, 0.09, 0, (q + 1) * w / 6.0 - 0.02, 0.13, d, _r([Color("#94703f"), Color("#8a6238")]))


func _c_bavul(w: float, d: float, x) -> void:
	var y := 0.0
	for q in 3 + rng.randi() % 2:
		var c := _r([Color("#7a4a34"), Color("#3f5a70"), Color("#5f6f3f"), Color("#8a3f34"), Color("#a07c4c"), Color("#4a4644")])
		var h := rng.randf_range(0.22, 0.34)
		var e := q * 0.07
		var k := rng.randf_range(0.0, 0.12)
		K.b(e + k, y, e, w - 0.12 - e + k, y + h, d - 0.1 - e, c)
		K.b(e + k, y + h * 0.45, d - 0.1 - e, w - 0.12 - e + k, y + h * 0.55, d - 0.09 - e, c.darkened(0.3))
		for s in [0.2, 0.75]:
			K.b(w * s + k - 0.04, y, d - 0.1 - e, w * s + k + 0.03, y + h, d - 0.085 - e, Color("#c0a060"))
		y += h
	if int(x) == 1:
		K.b(w - 0.35, 0, d - 0.3, w - 0.02, 0.5, d, Color("#6a5a3a"))
		K.b(w - 0.3, 0.5, d - 0.25, w - 0.07, 0.6, d - 0.05, Color("#7a6a4a"))


func _c_balikkasa(w: float, d: float, _x) -> void:
	for q in 2:
		var y := 0.0
		for t in 2 + rng.randi() % 3:
			var c := _r([Color("#3f6da0"), Color("#4f8d9a"), Color("#c9a94a"), Color("#d2d0c6")])
			var u := q * w * 0.5
			var k := rng.randf_range(-0.03, 0.03)
			K.b(u + 0.03 + k, y, 0.05, u + w * 0.5 - 0.03 + k, y + 0.27, d - 0.05, c)
			K.b(u + 0.0 + k, y + 0.2, 0.02, u + w * 0.5 + k, y + 0.27, d - 0.02, c.lightened(0.12))
			for p in 4:
				K.b(u + 0.09 + p * 0.12 + k, y + 0.06, d - 0.05, u + 0.15 + p * 0.12 + k, y + 0.16, d - 0.045, c.darkened(0.45))
			y += 0.27
		for p in 5:   # üstte kurumuş balık ve ağ
			K.b(q * w * 0.5 + 0.08 + p * 0.09, y, 0.15 + rng.randf() * 0.4, q * w * 0.5 + 0.14 + p * 0.09, y + 0.04, 0.4 + rng.randf() * 0.5, _r([Color("#8fa0a4"), Color("#a9a48f"), Color("#5f7a5a")]))


func _c_depraf(w: float, d: float, _x) -> void:
	var m := Color("#3f5f7a")
	var tr := Color("#b8672f")
	for s in [0.0, w * 0.5 - 0.035, w - 0.07]:
		for q in [0.0, d - 0.07]:
			K.b(s, 0, q, s + 0.07, 2.2, q + 0.07, m)
	for t in 3:
		var y := 0.12 + t * 0.78
		K.b(0, y, 0, w, y + 0.03, d, Color("#8a7050"))
		K.b(0, y - 0.06, d - 0.05, w, y + 0.03, d, tr)
		var u := 0.12
		while u < w - 0.4:
			var g := rng.randf_range(0.3, 0.5)
			if rng.randf() < 0.75 and u + g < w - 0.08:
				if rng.randf() < 0.75:
					_koli(u, y + 0.03, 0.08, u + g, y + 0.03 + rng.randf_range(0.25, 0.5), d - 0.1)
				else:
					K.b(u, y + 0.03, 0.15, u + 0.26, y + 0.4, d - 0.2, _r([Color("#a8432f"), Color("#4f8d9a"), Color("#c9a94a")]))
			u += g + 0.05


func _c_gise(w: float, d: float, _x) -> void:
	K.b(0, 0, 0, w, 1.0, d, Color("#a8752f"))
	K.b(0, 0.35, d, w, 0.55, d + 0.012, Color("#d8cfb4"))
	K.b(-0.02, 1.0, 0, w + 0.02, 1.06, d + 0.08, Color("#8d8a82"))
	for s in [0.0, w * 0.5 - 0.03, w - 0.06]:
		K.b(s, 1.06, d - 0.08, s + 0.06, 2.1, d - 0.02, Color("#6a6c6a"))
	K.b(0, 2.0, d - 0.1, w, 2.35, d, Color("#a8752f"))
	K.b(0.2, 2.07, d, w - 0.2, 2.28, d + 0.01, Color("#e0d8bd"))
	for q in 7:
		K.b(0.35 + q * 0.28, 2.12, d + 0.01, 0.52 + q * 0.28, 2.23, d + 0.015, Color("#3a3632"))
	P.cerceve(K.yon, K.x0, K.z0, K.x1, K.z1)
	P.b(0.08, 1.25, d - 0.06, w * 0.5 - 0.05, 2.0, d - 0.05, Color("#6f8a90") if not yan else Color("#2a3234"))
	K.b(w * 0.6, 1.06, 0.2, w * 0.6 + 0.3, 1.3, 0.5, Color("#4a4c4e"))


func _c_pano(w: float, _d: float, _x) -> void:
	K.b(0, 1.0, 0, w, 2.1, 0.05, Color("#6a6c6a"))
	K.b(0.06, 1.06, 0.05, w - 0.06, 2.04, 0.06, Color("#d2ccb4"))
	var u := 0.2
	var y := 1.3
	for q in 7:   # hat şeması
		var y2 := clampf(y + rng.randf_range(-0.25, 0.3), 1.2, 1.9)
		var c := Color("#a8432f") if q < 4 else Color("#3f6da0")
		K.b(u, y, 0.06, u + 0.2, y + 0.035, 0.065, c)
		K.b(u + 0.18, minf(y, y2), 0.06, u + 0.215, maxf(y, y2) + 0.035, 0.065, c)
		K.b(u + 0.15, y2 - 0.02, 0.06, u + 0.24, y2 + 0.06, 0.07, Color("#2e2c2a"))
		u += 0.2
		y = y2
		if u > w - 0.35:
			break


func _c_tezgah(w: float, d: float, _x) -> void:
	for s in [0.03, w - 0.11]:
		for q in [0.04, d - 0.12]:
			K.b(s, 0, q, s + 0.08, 0.82, q + 0.08, Color("#5c4029"))
	K.b(0, 0.82, 0, w, 0.91, d, Color("#8a6440"))
	K.b(0.05, 0.2, 0.05, w - 0.05, 0.25, d - 0.08, Color("#6a4a2e"))
	_koli(0.12, 0.25, 0.1, 0.5, 0.55, d - 0.15)
	K.b(0, 1.05, 0, w, 1.95, 0.03, Color("#94703f"))
	for q in int(w / 0.18):   # duvarda aletler
		var u := 0.08 + q * 0.18
		if rng.randf() < 0.8:
			var h := rng.randf_range(0.25, 0.55)
			K.b(u + 0.03, 1.8 - h, 0.03, u + 0.07, 1.8, 0.06, Color("#6a4a2c"))
			K.b(u, 1.72, 0.03, u + 0.11, 1.84, 0.07, _r([Color("#8a8f90"), Color("#a8432f"), Color("#5a5c5a")]))
	K.b(w * 0.35, 0.91, 0.15, w * 0.35 + 0.42, 1.08, 0.4, Color("#a8352c"))
	K.b(w * 0.35 + 0.12, 1.08, 0.25, w * 0.35 + 0.3, 1.13, 0.3, Color("#2e2c2a"))
	K.b(w - 0.35, 0.91, d - 0.3, w - 0.12, 1.05, d - 0.1, Color("#5a6a72"))
	K.b(0.1, 0.91, 0.2, 0.3, 0.93, 0.5, Color("#8a8f90"))


func _c_variller(w: float, d: float, _x) -> void:
	for q in [[0.3, 0.32], [w - 0.3, 0.34], [w * 0.5, d - 0.32]]:
		var c := _r([Color("#3f6078"), Color("#8a4a2f"), Color("#5f6f3f")])
		var r := 0.27
		for t in [[r, r * 0.5], [r * 0.85, r * 0.85], [r * 0.5, r]]:
			K.b(q[0] - t[0], 0, q[1] - t[1], q[0] + t[0], 0.85, q[1] + t[1], c)
		for y in [0.02, 0.28, 0.56, 0.8]:
			K.b(q[0] - r - 0.01, y, q[1] - r * 0.55, q[0] + r + 0.01, y + 0.04, q[1] + r * 0.55, c.darkened(0.2))
			K.b(q[0] - r * 0.55, y, q[1] - r - 0.01, q[0] + r * 0.55, y + 0.04, q[1] + r + 0.01, c.darkened(0.2))
		K.b(q[0] + 0.06, 0.85, q[1] - 0.04, q[0] + 0.14, 0.88, q[1] + 0.04, Color("#3a3a38"))


func _c_palet(w: float, d: float, _x) -> void:
	_palet_taban(w, d)
	for q in 5:   # çuvallar
		var u := 0.05 + (q % 2) * w * 0.48
		var y := 0.13 + (q / 2) * 0.17
		K.b(u, y, 0.08, u + w * 0.45, y + 0.16, d - 0.1, _r([Color("#b09a6a"), Color("#a08a5c"), Color("#bba778")]))
		K.b(u + 0.1, y + 0.05, d - 0.1, u + w * 0.35, y + 0.12, d - 0.095, Color("#7a4a34"))


func _c_tekne(w: float, d: float, _x) -> void:
	# yan duvara paralel küçük sandal, sehpa üstünde
	var c := Color("#3f6da0")
	for s in [w * 0.2, w * 0.75]:
		K.b(s, 0, 0.15, s + 0.08, 0.35, d - 0.15, Color("#6a4a2e"))
	var n := 10
	for q in n:
		var u0 := q * w / n
		var u1 := (q + 1) * w / n
		var t := absf((q + 0.5) / n - 0.45) * 2.0
		var g := (1.0 - t * t) * d * 0.46 + 0.05
		var m := d * 0.5
		K.b(u0, 0.35, m - g * 0.6, u1, 0.45, m + g * 0.6, Color("#c9c3b0"))
		K.b(u0, 0.42, m - g, u1, 0.86, m - g + 0.06, c)
		K.b(u0, 0.42, m + g - 0.06, u1, 0.86, m + g, c)
		K.b(u0, 0.86, m - g - 0.02, u1, 0.92, m - g + 0.09, Color("#d8d2c2"))
		K.b(u0, 0.86, m + g - 0.09, u1, 0.92, m + g + 0.02, Color("#d8d2c2"))
		if q == 3 or q == 6:
			K.b(u0, 0.7, m - g + 0.06, u1, 0.75, m + g - 0.06, Color("#94703f"))
	K.b(w * 0.15, 0.93, d * 0.35, w * 0.9, 0.97, d * 0.4, Color("#a8804e"))
	K.b(w * 0.9, 0.92, d * 0.3, w * 1.0, 0.98, d * 0.45, Color("#a8804e"))


func _c_ag(w: float, _d: float, _x) -> void:
	for q in int(w / 0.16):
		K.b(q * 0.16, 0.7 + 0.12 * sin(q * 0.9), 0.02, q * 0.16 + 0.02, 2.15, 0.04, Color("#6f8a78"))
	for q in 8:
		K.b(0, 0.85 + q * 0.17, 0.02, w, 0.87 + q * 0.17, 0.045, Color("#6f8a78"))
	for q in 6:
		K.b(0.15 + q * 0.4, 2.05, 0.03, 0.3 + q * 0.4, 2.2, 0.14, Color("#c86a2f"))
	K.b(w * 0.4, 1.1, 0.05, w * 0.4 + 0.34, 1.44, 0.14, Color("#c86a2f"))
	K.b(w * 0.4 + 0.1, 1.2, 0.05, w * 0.4 + 0.24, 1.34, 0.15, Color("#d8d2c2"))
