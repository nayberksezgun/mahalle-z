extends RefCounted
## Hapishane bölgesi: mahkumlar (zombi), gardiyanlar ve gardiyan amiri (hücre anahtarı düşer).
## Web: game.js spawnPrison. İç mekânlar (mutfak/revir, B Blok, müdür katı, bodrum) henüz yok.


## Yeni hapishane görünümü (boyalı duvar, karo zemin, demir kapılar). 2026-12-23 onaylandı.
const YENI_GORUNUM := true


static func yeni_mi() -> bool:
	return YENI_GORUNUM or "--yenihapis" in OS.get_cmdline_user_args()


## Yeni iç odalar: duvarlar, zemin ve eşyalar (uretim-araclari/hapis_ic_model.py -> hapis_ic.glb + veri/hapis_ic.json)
static func ic_gor(o: Node3D) -> void:
	if not Modeller.var_mi("icMasa0"):
		Modeller.glb_ekle("res://varliklar/hapis_ic.glb")
	var v: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://veri/hapis_ic.json"))
	for y in v.get(o.bolge, []):
		var mi: MeshInstance3D = o._tek(y[0], Transform3D(Basis(Vector3.UP, y[3]), Vector3(y[1], 0.0, y[2])), Color.WHITE, 0.0, true)
		if mi == null:
			push_warning("model yok " + y[0])
			continue
		if Modeller.var_mi(y[0] + "L"):
			o._tek(y[0] + "L", Transform3D(Basis(Vector3.UP, y[3]), Vector3(y[1], 0.0, y[2])), Color.WHITE, 0.85, true)
		if y[0] == "icKafes":
			o.kafes = mi
		if (y[0] == "icKlozet" and o.bolge == "hapis_b") or (y[0] in ["icDolap", "icRaf"] and o.bolge == "hapishane"):   # eski haritada olmayan eşya
			var w := 0.4 if y[0] == "icKlozet" else 1.4
			for j in range(floori(y[2] * 2.0 - 0.6), ceili(y[2] * 2.0 + 0.6)):
				for i in range(floori(y[1] * 2.0 - w), ceili(y[1] * 2.0 + w)):
					o.engel[j * o.R2 + i] = 1


## Kaydırılıp açılmış parmaklıklar, tuvaletler (yalnızca görüntü, yürümeyi engellemez)
static func _yeni_esya(o: Node3D) -> void:
	var dm := Color("#4a5058")
	for ara in [[70.5, 72.5], [75.5, 77.5], [81.0, 82.5], [86.0, 88.0], [65.5, 67.0]]:
		var g: float = ara[1] - ara[0]
		for sol in [true, false]:
			if not sol and ara[0] < 66.0:
				continue
			var x := 60.32 if sol else 63.68
			var z0: float = ara[0] - g + 0.15
			for y in [0.12, 1.1, 2.1]:
				_kutu(o, "park", x, y, z0 + g / 2.0, 0.06, 0.08, g, dm)
			var n := int(g / 0.22)
			for i in n + 1:
				_kutu(o, "park", x, 1.1, z0 + g * i / n, 0.045, 2.0, 0.045, Color("#6a7078"))
			_kutu(o, "kilit", x + (0.05 if sol else -0.05), 1.05, z0 + 0.12, 0.08, 0.22, 0.16, Color("#8a7a3a"))


static func kur(o: Node3D) -> void:
	if yeni_mi() and o.bolge == "hapishane":
		_yeni_esya(o)
	if o.bolge.begins_with("hapis_"):
		_ic_kur(o)
		return
	_dis_ix(o)
	_dolap_kur(o)
	# A Blok koridorundaki masanın iki yanı: oyuncu sığamıyordu, geçit açılsın
	for j in range(166, 173):
		for i in [122, 125]:
			o.engel[j * o.R2 + i] = 0
	var cx := float(o.veri.N) / 2.0
	var cz := cx
	var zy: Node = o.zombi_yon
	var pr := func(dx: float, dz: float) -> void:
		var x := cx + dx
		var z := cz + dz
		if not zy._bos(x, z):
			return
		var q: Dictionary = zy.yarat(x, z, 3.0)
		q["kal"] = 1
		var r := randf()
		if r < 0.1:
			q["drop"] = {"pil": 1}
		elif r < 0.25:
			q["drop"] = {"konserve": 1}
	var gd := func(dx: float, dz: float, hp := 7.0, drop := {}) -> Dictionary:
		var x := cx + dx
		var z := cz + dz
		if not zy._bos(x, z):
			return {}
		var q: Dictionary = zy.yarat(x, z, hp)
		q["kal"] = 1
		q["spd"] = 1.05
		if drop.is_empty():
			var r := randf()
			drop = {"mermi": 1} if r < 0.15 else {"zipkin": 2} if r < 0.35 else ({"pil": 1} if r < 0.55 else {"konserve": 1, "su": 1})
		q["drop"] = drop
		return q
	# dış avlu (iki çit arası)
	var hx := 40.0
	var hz := 31.0
	var per := 2.0 * (2.0 * hx + 2.0 * hz)
	var cnt := 30
	for i in cnt:
		var t := (i + randf() * 0.6) / cnt * per
		var x := 0.0
		var z := 0.0
		if t < 2.0 * hx:
			x = -hx + t
			z = hz
		else:
			t -= 2.0 * hx
			if t < 2.0 * hz:
				x = hx
				z = hz - t
			else:
				t -= 2.0 * hz
				if t < 2.0 * hx:
					x = hx - t
					z = -hz
				else:
					t -= 2.0 * hx
					x = -hx
					z = -hz + t
		pr.call(x + (randf() - 0.5) * 2.0, z + (randf() - 0.5) * 2.0)
	# iç avlu ve binalar
	for p in [[-8, 2], [4, 6], [14, 4], [-2, -4], [10, -4], [0, 12], [-18, 14], [24, 20], [-10, -16], [-6, -11], [0, -12], [-10, 19], [14, 17]]:
		pr.call(p[0], p[1])
	for p in [[-30, 2], [28, -2], [-28, -20], [-8, -19], [-7, 19]]:
		gd.call(p[0], p[1])
	for p in [[-24, -14], [-24, -6], [-24, 0], [-28.5, -3.8], [-19.5, -3.8], [-28.5, -15], [-19.5, -12]]:
		pr.call(p[0], p[1])
	gd.call(-24, -10, 14.0, {"anahtar": 1, "mermi": 1, "pil": 1})


# ---------------- dış avlu etkileşim noktaları ----------------
static func _dis_ix(o: Node3D) -> void:
	var c := float(o.veri.N) / 2.0
	o.ix_liste = [
		{"id": "kapi_k", "x": c + 27.0, "z": c - 7.0, "r": 1.9, "don": [c + 27.0, c - 6.9]},
		{"id": "kapi_b", "x": c + 14.0, "z": c - 10.0, "r": 1.9, "don": [c + 14.0, c - 9.9]},
		{"id": "kapi_m", "x": c + 22.0, "z": c + 6.0, "r": 1.9, "don": [c + 21.9, c + 6.0]},
		{"id": "jen", "x": c + 18.0, "z": c - 8.9, "r": 1.8},
		{"id": "bodrum", "x": c - 24.0, "z": c - 20.6, "r": 2.2, "don": [c - 24.0, c - 20.0]},
	]


## A Blok kuzey ucundaki gizli oda: dolap (2×2.6×0.8) önünde durur, Kırmızı Kart ile itilince bodrum kapağı görünür.
static func _kutu(o: Node3D, ad: String, x: float, y: float, z: float, bx: float, by: float, bz: float, renk: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(bx, by, bz)
	m.mesh = bm
	m.material_override = Modeller.mat(false, false, renk)
	m.name = ad
	m.position = Vector3(x, y, z)
	o.add_child(m)
	return m


static func _dolap_kur(o: Node3D) -> void:
	var c := float(o.veri.N) / 2.0
	var d := Node3D.new()
	d.name = "GizliDolap"
	o.add_child(d)
	d.position = Vector3(c - 24.0, 0.0, c - 21.6)
	var m: MeshInstance3D = o._tek("icGizli", d.transform, Color.WHITE, 0.0, true)
	if m != null:
		m.reparent(d)


static func _dolap_it(o: Node3D, sessiz := false) -> void:
	var c := float(o.veri.N) / 2.0
	var d: Node = o.get_node_or_null("GizliDolap")
	if d != null:
		d.queue_free()
	# engeli kaldır (web: secRect)
	for j in range(floori((c - 22.0) * 2.0), ceili((c - 21.2) * 2.0)):
		for i in range(floori((c - 25.0) * 2.0), ceili((c - 23.0) * 2.0)):
			o.engel[j * o.R2 + i] = 0
	if o.get_node_or_null("GizliKapak") == null:
		var kp := _kutu(o, "GizliKapak", c - 24.0, 0.03, c - 23.5, 1.3, 0.06, 1.3, Color("#2c2a28"))
		var ch := _kutu(o, "GizliKapakCerceve", c - 24.0, 0.05, c - 23.5, 1.5, 0.04, 1.5, Color("#6a5a3a"))
		ch.position.y = 0.01
		var tut := _kutu(o, "GizliKapakTut", c - 24.0, 0.09, c - 23.5, 0.4, 0.05, 0.08, Color("#c8b060"))
		kp.name = "GizliKapak"
		tut.name = "GizliKapakTut"
	for q in o.ix_liste:
		if q.id == "bodrum":
			q.z = c - 23.5
			q.r = 1.7
	if not sessiz:
		Ses.cal("place", 0.9)
		o.hud.duyur("Gizli oda açıldı!", "Odanın zemininde bodrum kapağı var.", 2.6)


static func _ic_kur(o: Node3D) -> void:
	var ad: String = o.bolge
	var ex: Dictionary = o.veri.exit
	o.ix_liste = [{"id": "cik", "x": float(ex.x), "z": float(ex.z) - 0.2, "r": 1.8}]
	var pn := {"hapis_k": [9.6, 7.2], "hapis_b": [14.5, 7.6], "hapis_m": [3.2, 8.0]}
	if pn.has(ad):
		o.ix_liste.append({"id": "panel", "x": float(pn[ad][0]), "z": float(pn[ad][1]), "r": 1.8})
	if ad == "hapis_b":
		o.ix_liste.append({"id": "hucre7", "x": 12.0, "z": 5.0, "r": 1.9})
	elif ad == "hapis_z":
		o.ix_liste.append({"id": "tunel", "x": 24.6, "z": 2.4, "r": 2.0})
	var zy: Node = o.zombi_yon
	zy.basladi = true
	for z in o.veri.zs:
		if z.boss and o._bayrak.has("bossK"):
			continue
		var q: Dictionary = zy.yarat(float(z.x), float(z.z), float(z.hp))
		q["kal"] = 1
		q["spd"] = float(z.spd)
		if int(z.sl) == 1:
			q["uyku"] = true
		if z.boss:
			q["bayrak"] = "bossK"
		if z.drop != null:
			var dr := {}
			for k in z.drop:
				if not str(k).begins_with("__"):
					dr[k] = z.drop[k]
			q["drop"] = dr


static func ix_etiket(o: Node3D, q: Dictionary) -> String:
	var e: Dictionary = o.envanter
	var b: Dictionary = o._bayrak
	match str(q.id):
		"kapi_k":
			return "MUTFAK / REVİR’E GİR" if int(e.get("kartGri", 0)) > 0 else "KİLİTLİ KAPI"
		"kapi_b":
			if int(e.get("kartGri", 0)) <= 0:
				return "KİLİTLİ KAPI"
			return "B BLOK’A GİR" if b.has("pwr") else "KAPI: ELEKTRİK YOK"
		"kapi_m":
			return "MÜDÜR KATI’NA GİR" if int(e.get("kartMavi", 0)) > 0 else "KİLİTLİ KAPI"
		"jen":
			if b.has("pwr"):
				return "JENERATÖR ÇALIŞIYOR"
			return "YAKIT DÖK" if int(e.get("yakit", 0)) > 0 else "JENERATÖR: YAKIT YOK"
		"bodrum":
			return "BODRUMA İN" if b.has("sec") else "DOLABI İT"
		"cik":
			return "ÇIK"
		"hucre7":
			if b.has("mavi"):
				return "HÜCRE 7 AÇIK"
			var n := int(e.get("hKey", 0))
			return "HÜCRE 7’Yİ AÇ" if n >= 3 else "HÜCRE 7 (anahtar %d/3)" % n
		"tunel":
			return "DEMİR KAPI"
		"panel":
			if b.has("noalarm_" + o.bolge):
				return "ALARM KAPALI"
			return "ALARMI SUSTUR" if o.alarm.get("t", 0.0) > 0.0 else "ALARM PANOSUNU KAPAT"
	return "?"


static func _gir(o: Node3D, hedef: String, q: Dictionary) -> void:
	Ses.cal("agirKapi", 0.9)
	var don: Array = q.get("don", [0.0, 0.0])
	o._bayrak["hdon_x"] = float(don[0])
	o._bayrak["hdon_z"] = float(don[1])
	o._bolgeye_git(hedef, 0.0, 0.0, 0.0, 1.0, true)


static func ix_kullan(o: Node3D, q: Dictionary) -> void:
	var e: Dictionary = o.envanter
	var b: Dictionary = o._bayrak
	match str(q.id):
		"kapi_k":
			if int(e.get("kartGri", 0)) <= 0:
				Ses.cal("kilitli", 0.9)
				o.ipucu("Kilitli. Gri kart gerekiyor. Kemal’de olmalı.")
				return
			_gir(o, "hapis_k", q)
		"kapi_b":
			if int(e.get("kartGri", 0)) <= 0:
				Ses.cal("kilitli", 0.9)
				o.ipucu("Kilitli. Gri kart gerekiyor.")
				return
			if not b.has("pwr"):
				o.ipucu("Kapıda elektrik yok. Yandaki jeneratöre yakıt dök. Yakıt revirde.")
				return
			_gir(o, "hapis_b", q)
		"kapi_m":
			if int(e.get("kartMavi", 0)) <= 0:
				Ses.cal("kilitli", 0.9)
				o.ipucu("Kilitli. Mavi kart gerekiyor: B Blok’un 7. hücresinde.")
				return
			_gir(o, "hapis_m", q)
		"jen":
			if b.has("pwr"):
				o.ipucu("Jeneratör çalışıyor.")
				return
			if int(e.get("yakit", 0)) <= 0:
				o.ipucu("Jeneratörde yakıt yok. Revirde bir yakıt bidonu olmalı.")
				return
			e["yakit"] = int(e["yakit"]) - 1
			if e["yakit"] <= 0:
				e.erase("yakit")
			b["pwr"] = 1
			o.xp_ekle(40)
			Ses.cal("craft", 0.8)
			o.hud.duyur("Elektrik geldi", "B Blok kapısı açıldı.", 2.6)
		"bodrum":
			if not b.has("sec"):
				if int(e.get("kartKirmizi", 0)) <= 0:
					o.ipucu("Dolabın arkasında kilitli bir bodrum kapağı var. Kırmızı kart gerekiyor: Müdür’de.")
					Ses.cal("knock", 0.8)
					return
				b["sec"] = 1
				_dolap_it(o)
				return
			_gir(o, "hapis_z", q)
		"cik":
			o._bolgeye_git("hapishane", float(b.get("hdon_x", 86.0)), float(b.get("hdon_z", 86.0)), 0.0, 1.0, false)
		"hucre7":
			if b.has("mavi"):
				o.ipucu("Hücre zaten açık.")
				return
			if int(e.get("hKey", 0)) < 3:
				o.ipucu("Üç gardiyandan birer Hücre Anahtarı gerekiyor (%d/3)." % int(e.get("hKey", 0)))
				return
			e["hKey"] = int(e["hKey"]) - 3
			if e["hKey"] <= 0:
				e.erase("hKey")
			b["mavi"] = 1
			Ses.cal("kilitAc", 1.0)
			olay(o, "hucre7")
			o.xp_ekle(50)
			o.hud.duyur("7. hücre açıldı", "Zimmet kasasında Mavi Kart var.", 3.0)
		"tunel":
			o.ipucu("Zincirli kalın bir demir kapı. Arkasından deniz sesi geliyor. Şimdilik açılmıyor.")
		"panel":
			if b.has("noalarm_" + o.bolge):
				o.ipucu("Alarm zaten devre dışı.")
				return
			b["noalarm_" + o.bolge] = 1
			o.alarm = {}
			Ses.cal("craft", 0.8)
			o.hud.duyur("Alarm devre dışı", "Tuzaklı dolaplar artık ses çıkarmaz.", 2.4)
			o.xp_ekle(10)


## Olay sonuçlarını dünyaya uygula (kapı kilidi, kafes, kasa)
static func olay(o: Node3D, ad: String) -> void:
	if ad == "kemal":
		var c := float(o.veri.N) / 2.0
		for j in range(floori((c - 22.0) * 2.0), ceili((c - 16.8) * 2.0)):
			for i in range(floori((c - 22.12) * 2.0), ceili((c - 21.88) * 2.0)):
				o.engel[j * o.R2 + i] = 0
	elif ad == "hucre7":
		for j in range(floori(3.8 * 2.0), ceili(4.1 * 2.0)):
			for i in range(floori(8.5 * 2.0), ceili(15.5 * 2.0)):
				o.engel[j * o.R2 + i] = 0
		if o.kafes != null:
			o.kafes.visible = false
		for l in o.yagma_yon.liste:
			if l.name == "Zimmet Kasası":
				l.full = true


## Kayıt yüklendikten sonra kalıcı durumları geri uygula
static func sonra(o: Node3D) -> void:
	if o.bolge == "hapishane" and o._bayrak.has("sec"):
		_dolap_it(o, true)
	if o.bolge == "hapishane" and o._bayrak.has("kemal"):
		olay(o, "kemal")
	if o.bolge == "hapis_b" and o._bayrak.has("mavi"):
		olay(o, "hucre7")
