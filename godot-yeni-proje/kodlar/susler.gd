extends Node
## Bölgelerdeki araçlar ve yıkık binalar: eski gömülü modeller gölgelendiricide kesilir,
## yerlerine ayrıntılı modeller konur. Yıkık binaların içine kapıdan girilebilir.
const KUTU := preload("res://kodlar/kutu.gd")
const PK := 6      # maske: piksel/metre
const FH := 1.5
const YENI := preload("res://kodlar/yeni_bina.gd")
const DUVAR := 0.3

## Şehir dışındaki araba sıralarının altındaki karayolu (eski haritada çizilmemişti)
const YOL := {"belediye": [[0, 106.6, 131, 110.4], [0, 123.6, 131, 127.4]], "yesilkoy": [[0, 79.6, 113, 83.4], [0, 96.6, 113, 100.4]], "sisli_koru": [[0, 92.6, 76, 96.4]], "degirmendere": [[47.6, 33, 51.4, 97]], "korkuteli": [[45.6, 0, 49.4, 60]], "sarikaya": [[87.6, 4, 91.4, 63]]}

var o: Node3D
var yikik: Array = []
var yanik: Array = []      # yanık araç yerleri (duman için)
var _kare := 0
var _flat: ShaderMaterial


func kur(oyun: Node3D) -> void:
	o = oyun
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://veri/susler.json"))
	if not (d is Dictionary) or not d.has(o.bolge):
		return
	d = d[o.bolge]
	if d.y.is_empty() and d.a.is_empty() and d.t.is_empty():
		return
	Modeller.glb_ekle("res://varliklar/araclar.glb")
	var n := int(o.veri.N)
	var im := Image.create(n * PK, n * PK, false, Image.FORMAT_R8)
	for b in d.y:
		im.fill_rect(Rect2i(int(b.x * PK) - 1, int(b.z * PK) - 1, int(b.w * PK) + 2, int(b.d * PK) + 2), Color.WHITE)
	for r in YENI.maskeler(o.bolge):   # yerine yeni model konan binalar
		im.fill_rect(Rect2i(int(r[0] * PK), int(r[1] * PK), int((r[2] - r[0]) * PK), int((r[3] - r[1]) * PK)), Color.WHITE)
	for a in d.a:
		_maske(im, a[0], a[1], a[2], -1.42, 1.42, 0.72)
		_araba(a)
		if int(a[3]) == 1:
			yanik.append(Vector2(a[0], a[1]))
	for a in d.t:
		_maske(im, a[0], a[1], a[2], -4.75, 4.05, 0.86)
		_tir(a)
	if o.bolge == "sessiz_vadi" and Modeller.var_mi("ucak"):   # Murat'ın düştüğü uçak: eski kutu enkazın yerine
		im.fill_rect(Rect2i(int(40.2 * PK), int(105.9 * PK), int(12.0 * PK), int(6.0 * PK)), Color.WHITE)
		_enkaz(Vector3(45.25, 0, 108.75))
	var tx := ImageTexture.create_from_image(im)
	for c in o.get_children():
		for q in ([c] if c is MeshInstance3D else c.get_children()):
			if q is MeshInstance3D and q.has_meta("zemin"):
				for i in q.mesh.get_surface_count():
					var m: ShaderMaterial = q.get_surface_override_material(i)
					m.set_shader_parameter("mz_sil", tx)
					m.set_shader_parameter("mz_silN", float(n))
					if YOL.has(o.bolge):
						var yl := [Vector4.ZERO, Vector4.ZERO]
						for yi in YOL[o.bolge].size():
							var r: Array = YOL[o.bolge][yi]
							yl[yi] = Vector4(r[0], r[1], r[2], r[3])
						m.set_shader_parameter("mz_yol", yl)
	_flat = KUTU.malzeme({"mz_nokta": 0.2}, true)
	for b in d.y:
		if YENI.yikik_mi(o.bolge, int(b.x), int(b.z)):
			continue
		b["x"] = int(b.x)
		b["z"] = int(b.z)
		b["w"] = int(b.w)
		b["d"] = int(b.d)
		b["kuruldu"] = false
		_yikik_engel(b)
		yikik.append(b)


func _maske(im: Image, x: float, z: float, yaw: float, l0: float, l1: float, en: float) -> void:
	var s := sin(yaw)
	var k := cos(yaw)
	var r := maxf(absf(l0), l1) + 0.6
	for j in range(int((z - r) * PK), int((z + r) * PK)):
		for i in range(int((x - r) * PK), int((x + r) * PK)):
			if i < 0 or j < 0 or i >= im.get_width() or j >= im.get_height():
				continue
			var p := Vector2((i + 0.5) / PK - x, (j + 0.5) / PK - z)
			var lx := p.x * k - p.y * s
			var lz := p.x * s + p.y * k
			if absf(lx) < en and lz > l0 and lz < l1:
				im.set_pixel(i, j, Color.WHITE)


const RENK := [Color("#a8452f"), Color("#4d6f86"), Color("#b9ab80"), Color("#66784c"), Color("#cfccc2"), Color("#9a7138"), Color("#47645c"), Color("#6b3d38")]


func _araba(a: Array) -> void:
	var sd := int(a[4])
	var tur: String = ["sedan", "sedan", "hatch", "hatch", "minibus"][sd % 5]
	var hal: String = ["saglam", "yanik", "hurda"][int(a[3])]
	var tn: Color = Color.WHITE if hal == "yanik" else RENK[(sd / 7) % RENK.size()]
	var ad := "oto_%s_%s" % [tur, hal]
	Modeller.golge_ek(o._tek(ad, Transform3D(Basis(Vector3.UP, a[2]), Vector3(a[0], 0.0, a[1])), tn, 0.0, false), ad)


func _tir(a: Array) -> void:
	var sd := int(a[3])
	var t := Transform3D(Basis(Vector3.UP, a[2]), Vector3(a[0], 0.0, a[1]))
	Modeller.golge_ek(o._tek("tir_kabin", t, [Color("#a8452f"), Color("#4d6f86"), Color("#cfccc2")][sd % 3], 0.0, true), "tir_kabin")
	Modeller.golge_ek(o._tek("tir_dorse", t, [Color("#9c4a3a"), Color("#56788a"), Color("#c9c3b0"), Color("#66784c")][(sd / 3) % 4], 0.0, true), "tir_dorse")


func _enkaz(p: Vector3) -> void:
	Modeller.golge_ek(o._tek("ucak", Transform3D(Basis.IDENTITY, p), Color.WHITE, 0.0, true), "ucak")
	var q := PlaneMesh.new()   # yanık toprak
	q.size = Vector2(13.0, 8.5)
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaderlar/yanik.gdshader")
	q.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.position = p + Vector3(0.8, 0.014, 0.2)
	o.add_child(mi)
	yanik.append(Vector2(p.x + 2.6, p.z))   # hafif duman


# ---------------- yıkık binalar ----------------
func _yikik_engel(b: Dictionary) -> void:
	var R2: int = o.R2
	var gx0 := int(b.x) * 2
	var gz0 := int(b.z) * 2
	var gw := int(b.w) * 2
	var gd := int(b.d) * 2
	var rng := RandomNumberGenerator.new()
	rng.seed = int(b.s) + 71
	# kapının önü kapalıysa ön duvarda önü açık başka bir yer seç
	var kapi := (int(b.dr) - int(b.x)) * 2
	var disi := func(i: int) -> bool:
		for u in 2:
			for q in 2:
				var kk := (gz0 + gd + q) * R2 + gx0 + i + u
				if kk >= o.engel.size() or o.engel[kk] != 0:
					return false
		return true
	b["acik"] = disi.call(kapi)
	if not b.acik:
		for i in range(1, int(b.w) - 1):
			if disi.call(i * 2):
				kapi = i * 2
				b["dr"] = int(b.x) + i
				b["acik"] = true
				break
	# moloz yığını: kapıdan uzak arka köşe
	var sol := rng.randf() < 0.5
	var yig: Array = [Vector2i(1 if sol else gw - 2, 1)]
	if gw >= 8:
		yig.append(Vector2i(gw - 2 if sol else 1, 1))
	if gd >= 8:
		yig.append(Vector2i(1 if sol else gw - 2, 2))
	b["yig"] = yig
	b["kapi"] = kapi
	for j in gd:
		for i in gw:
			var k := (gz0 + j) * R2 + gx0 + i
			if k < 0 or k >= o.engel.size():
				continue
			var kenar := i == 0 or j == 0 or i == gw - 1 or j == gd - 1
			var acik := not kenar or (j == gd - 1 and (i == kapi or i == kapi + 1) and i > 0 and i < gw - 1)
			if acik and not Vector2i(i, j) in yig:
				o.engel[k] = 0


## Yıkık binaların bir kısmında molozun üstünde aranabilir sandık
func ganimet(y: Node) -> void:
	for b in yikik:
		if int(b.s) % 5 < 3 and b.acik:
			var g: Vector2i = b.yig[0]
			b["sandik"] = true
			y.liste.append({"kind": "crate", "x": b.x + (g.x + 0.5) * 0.5, "z": b.z + (g.y + 0.5) * 0.5, "r": 1.25, "name": "Yıkıntı Sandığı",
				"cont": null, "cont0": {}, "once": false, "start": false, "keep": false, "full": true, "cnt": 0, "nz": false, "dyn": true,
				"yk": "yk%d_%d" % [int(b.x), int(b.z)]})


func _process(_dt: float) -> void:
	_kare += 1
	if _kare % 12 != 0 or yikik.is_empty():
		return
	for b in yikik:
		if not b.kuruldu and absf(b.x + b.w * 0.5 - o.px) < 24.0 and absf(b.z + b.d * 0.5 - o.pz) < 32.0:
			b.kuruldu = true
			_yikik_kur(b)
			return


func hepsini_kur() -> void:
	for b in yikik:
		if not b.kuruldu:
			b.kuruldu = true
			_yikik_kur(b)


func _yikik_kur(b: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(b.s) + 5
	var kok := Node3D.new()
	kok.position = Vector3(b.x, 0, b.z)
	o.add_child(kok)
	var W := float(b.w)
	var D := float(b.d)
	var renk := Color(b.c[0], b.c[1], b.c[2])
	var dv := KUTU.new()     # duvarlar
	var es := KUTU.new()     # iç yüzler, eşya, moloz
	var ic := [Color("#7d98a0"), Color("#b98f7a"), Color("#a9a77c"), Color("#c2b48e"), Color("#8f9f86"), Color("#b7a7b0")]
	var beton := Color("#8b8579")
	# --- duvarlar: 25 cm'lik dilimler, pencere boşlukları, kırık üst kenar ---
	for kn in [["a", int(b.w)], ["s", int(b.d)], ["r", int(b.d)], ["o", int(b.w)]]:
		var hucre: int = kn[1]
		var sonraki: Array = []
		for hc in hucre:
			var ii: int = hc if kn[0] in ["a", "o"] else (0 if kn[0] == "s" else int(b.w) - 1)
			var jj: int = hc if kn[0] in ["s", "r"] else (0 if kn[0] == "a" else int(b.d) - 1)
			var h: float = b.h[jj * int(b.w) + ii]
			if h < 0.5:
				h = 0.5
			var pen: Array = []
			for f in int(b.k):
				pen.append(rng.randf() < 0.62)
			for q in 4:
				var hq := maxf(0.25, h - floorf(rng.randf() * (3.0 if h > 1.4 else 2.0)) * 0.25)
				var ar: Array = []
				var y := 0.0
				if kn[0] == "o" and ii == int(b.dr) - int(b.x):
					hq = 0.0
				for f in int(b.k):
					var p0 := f * FH + 0.55
					if pen[f] and (q == 1 or q == 2) and hq > p0 + 0.2:
						ar.append([y, p0])
						y = p0 + 0.65
				if hq > y:
					ar.append([y, hq])
				sonraki.append(ar)
		# yan yana aynı dilimleri birleştir
		var i0 := 0
		while i0 < sonraki.size():
			var i1 := i0 + 1
			while i1 < sonraki.size() and sonraki[i1] == sonraki[i0]:
				i1 += 1
			for a in sonraki[i0]:
				_dilim(dv, es, kn[0], W, D, i0 * 0.25, i1 * 0.25, a[0], a[1], int(b.s), ic)
			i0 = i1
	# --- kat döşemesi kalıntıları ve demirleri ---
	var yan := "s" if b.h[int(b.w) * (int(b.d) / 2)] > b.h[int(b.w) * (int(b.d) / 2) + int(b.w) - 1] else "r"
	for f in range(1, int(b.k) + 1):
		var y := f * FH - 0.08
		for kn in ["a", yan]:
			var uz := W if kn == "a" else D
			es.cerceve(kn, 0, 0, W, D)
			var u := DUVAR
			while u < uz - 0.35:
				var hcu: int = clampi(int(u), 0, int(uz) - 1)
				var hh: float = b.h[hcu] if kn == "a" else b.h[(int(b.d) - 1 - hcu if kn == "s" else hcu) * int(b.w) + (0 if kn == "s" else int(b.w) - 1)]
				var dd := rng.randf_range(0.15, 0.75) * (1.25 if f < int(b.k) else 0.8)
				if hh > y and rng.randf() < 0.85:
					es.b(u, y - 0.14, DUVAR, u + 0.5, y, DUVAR + dd, beton.lightened(rng.randf() * 0.12))
					es.b(u, y, DUVAR, u + 0.5, y + 0.03, DUVAR + dd * 0.8, [Color("#7a5434"), Color("#747d7a"), Color("#6f4337")][(int(b.s) + f) % 3])
					for t in 2:
						if rng.randf() < 0.55:
							var du := u + 0.12 + t * 0.24
							var uu := rng.randf_range(0.12, 0.42)
							es.b(du, y - 0.08, DUVAR + dd, du + 0.03, y - 0.05, DUVAR + dd + uu, Color("#7a4526"))
					if dd > 0.6 and rng.randf() < 0.45:
						_asili(es, u, y + 0.03, DUVAR, rng)
				u += 0.5
	# --- zemin ---
	var zm := KUTU.new()
	zm.kutu(Vector3(0.02, -0.1, 0.02), Vector3(W - 0.02, 0.035, D - 0.02), Color.WHITE)
	var fc: Array = [[Color("#8a8577"), Color("#69736f")], [Color("#7c5c3b"), Color("#684c31")], [Color("#8f866f"), Color("#7a5040")]][int(b.s) % 3]
	zm.ekle(kok, KUTU.malzeme({"mz_desen": 1 if int(b.s) % 3 == 1 else 2, "mz_r1": fc[0], "mz_r2": fc[1], "mz_yik": 1.0, "mz_kok": kok.position, "mz_oda": Vector2(W, D)}))
	# --- moloz yığınları ---
	for g in b.yig:
		_yigin(es, Vector3((g.x + 0.5) * 0.5, 0, (g.y + 0.5) * 0.5), 0.42, 0.55, 15, renk, rng)
	if b.get("sandik", false):
		var gg: Vector2i = b.yig[0]
		var sm := Vector3((gg.x + 0.5) * 0.5, 0.52, (gg.y + 0.5) * 0.5 + 0.08)
		var sb := Basis(Vector3.UP, 0.35) * Basis(Vector3.RIGHT, 0.12)
		es.donuk(sm, Vector3(0.24, 0.16, 0.17), sb, Color("#7a5430"))
		es.donuk(sm + Vector3(0, 0.16, 0), Vector3(0.26, 0.03, 0.19), sb, Color("#94703f"))
		for q in [-0.16, 0.16]:
			es.donuk(sm + sb * Vector3(q, 0, 0), Vector3(0.025, 0.175, 0.182), sb, Color("#5a4028"))
		es.donuk(sm + sb * Vector3(0, 0.04, 0.18), Vector3(0.04, 0.05, 0.012), sb, Color("#c0a060"))
	for k in int(W * D * 0.8):   # yere saçılmış ufak parçalar
		var p := Vector3(rng.randf_range(0.4, W - 0.4), 0.03, rng.randf_range(0.4, D - 0.4))
		var s := rng.randf_range(0.03, 0.09)
		es.donuk(p + Vector3(0, s * 0.6, 0), Vector3(s * 1.4, s * 0.7, s), Basis(Vector3.UP, rng.randf() * TAU), [Color("#8a4a35"), beton, renk.darkened(0.1), Color("#5a5148")][rng.randi() % 4])
	# --- devrilmiş kiriş ---
	var g0: Vector2i = b.yig[0]
	var sx := 0.55 if g0.x < int(b.w) else W - 0.55
	var kr := Vector3(sx, 0.75, 0.75)
	es.donuk(kr, Vector3(0.07, 0.95, 0.07), Basis(Vector3.RIGHT, 0.75) * Basis(Vector3.UP, 0.3), Color("#5e4430"))
	es.donuk(kr + Vector3(0.18 if sx < 1.0 else -0.18, -0.1, 0.25), Vector3(0.05, 0.8, 0.08), Basis(Vector3.RIGHT, 1.0) * Basis(Vector3.FORWARD, 0.35), Color("#6f523a"))
	# --- sarmaşık ve ot ---
	for s in 3:
		var kn: String = ["a", yan, "o"][s]
		var uz := W if kn != yan else D
		es.cerceve(kn, 0, 0, W, D)
		var u0 := rng.randf_range(0.4, uz - 0.9)
		for k in 16:
			var y := rng.randf() * rng.randf() * (0.4 if kn == "o" else 1.9)
			var uu := u0 + rng.randf_range(-0.35, 0.35) * (1.0 + y * 0.3)
			es.b(uu, y, DUVAR, uu + rng.randf_range(0.08, 0.16), y + rng.randf_range(0.07, 0.16), DUVAR + rng.randf_range(0.03, 0.08), [Color("#4d6a2c"), Color("#3c5624"), Color("#6b7f35")][rng.randi() % 3])
	for k in 7:
		var p := Vector3(rng.randf_range(0.45, W - 0.45), 0.03, rng.randf_range(0.45, D - 0.45))
		es.donuk(p + Vector3(0, 0.1, 0), Vector3(0.015, 0.12, 0.03), Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, 0.25), Color("#5f7a35"))
	dv.ekle(kok, KUTU.malzeme({"mz_desen": 15, "mz_r1": renk.lightened(0.06), "mz_r2": renk.darkened(0.2), "mz_yik": 0.95, "mz_kok": kok.position, "mz_yan": 0.35}, true))
	es.ekle(kok, _flat)


func _dilim(dv, es, kn: String, W: float, D: float, u0: float, u1: float, y0: float, y1: float, sd: int, ic: Array) -> void:
	# s duvarında yerel u ters akar; hücre sırası öne doğru olduğundan dünya kutusunu elle kur
	var a := Vector3.ZERO
	var c := Vector3.ZERO
	match kn:
		"a":
			a = Vector3(u0, y0, 0); c = Vector3(u1, y1, DUVAR)
		"o":
			a = Vector3(u0, y0, D - DUVAR); c = Vector3(u1, y1, D)
		"s":
			a = Vector3(0, y0, u0); c = Vector3(DUVAR, y1, u1)
		"r":
			a = Vector3(W - DUVAR, y0, u0); c = Vector3(W, y1, u1)
	dv.kutu(a, c, Color.WHITE, y0 > 0.3)
	# iç yüz: kat kat farklı oda boyası
	var y := y0
	while y < y1 - 0.01:
		var f := int((y + 0.001) / FH)
		var y2 := minf(y1, (f + 1) * FH)
		var ren: Color = ic[(sd / 3 + f * 2 + (0 if kn == "a" else 1)) % ic.size()]
		var bol := minf(y2, f * FH + 0.62)
		for pr in [[y, bol, ren.darkened(0.3)], [maxf(y, bol), y2, ren]]:
			if pr[1] - pr[0] < 0.01:
				continue
			var e := 0.018
			match kn:
				"a": es.kutu(Vector3(maxf(u0, DUVAR), pr[0], DUVAR), Vector3(minf(u1, W - DUVAR), pr[1], DUVAR + e), pr[2])
				"o": es.kutu(Vector3(u0, pr[0], D - DUVAR - e), Vector3(u1, pr[1], D - DUVAR), pr[2])
				"s": es.kutu(Vector3(DUVAR, pr[0], maxf(u0, DUVAR)), Vector3(DUVAR + e, pr[1], u1), pr[2])
				"r": es.kutu(Vector3(W - DUVAR - e, pr[0], maxf(u0, DUVAR)), Vector3(W - DUVAR, pr[1], u1), pr[2])
		y = y2


func _asili(es, u: float, y: float, d: float, rng: RandomNumberGenerator) -> void:
	match rng.randi() % 4:
		0:   # küvet
			es.b(u + 0.02, y, d, u + 0.48, y + 0.28, d + 0.55, Color("#d6d4cb"))
			es.b(u + 0.08, y + 0.28, d + 0.06, u + 0.42, y + 0.285, d + 0.49, Color("#8d9694"))
		1:   # sandalye
			for q in [[0.08, 0.1], [0.34, 0.1], [0.08, 0.36], [0.34, 0.36]]:
				es.b(u + q[0], y, d + q[1], u + q[0] + 0.05, y + 0.26, d + q[1] + 0.05, Color("#6d4a2c"))
			es.b(u + 0.06, y + 0.26, d + 0.08, u + 0.41, y + 0.31, d + 0.43, Color("#8a5f38"))
			es.b(u + 0.06, y + 0.31, d + 0.08, u + 0.41, y + 0.62, d + 0.12, Color("#8a5f38"))
		2:   # dolap
			es.b(u + 0.04, y, d, u + 0.46, y + 0.85, d + 0.3, Color("#7a5534"))
			es.b(u + 0.24, y + 0.08, d + 0.3, u + 0.26, y + 0.78, d + 0.31, Color("#3a2818"))
		3:   # yatak ucu
			es.b(u, y, d, u + 0.5, y + 0.2, d + 0.6, Color("#5e4630"))
			es.b(u + 0.02, y + 0.2, d + 0.02, u + 0.48, y + 0.32, d + 0.58, Color("#b9a98a"))


func _yigin(es, m: Vector3, r: float, h: float, adet: int, renk: Color, rng: RandomNumberGenerator) -> void:
	for k in adet:
		var a := rng.randf() * TAU
		var q := sqrt(rng.randf()) * r
		var y := (1.0 - q / r) * h * rng.randf()
		var s := rng.randf_range(0.09, 0.24) * (1.15 - q / r * 0.5)
		var bz := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.6, 0.6))
		es.donuk(m + Vector3(cos(a) * q, y + s * 0.3, sin(a) * q), Vector3(s, s * 0.55, s * 0.8), bz, [Color("#8b8579"), renk.darkened(0.12), Color("#8a4a35"), Color("#6b655a"), renk][rng.randi() % 5])
