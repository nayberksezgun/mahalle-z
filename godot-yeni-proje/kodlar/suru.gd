extends Node3D
## Sürü bölümü: Kurtbeli Gişeleri. Zemin, bölüm modelleri ve kalabalık.
## Kalabalık iskeletle değil, hazır pişmiş yürüyüş kareleriyle (MultiMesh) çizilir: telefon yüzlerce zombiyi kaldırsın diye.
const MZ := preload("res://shaderlar/mz.gdshader")
const SHD := preload("res://shaderlar/suru.gdshader")
const TIP := ["normal", "kosan", "zirhli", "zehir"]
const TON := [Color(1, 1, 1), Color(1.12, 1.02, 0.90), Color(0.82, 0.86, 0.92), Color(1.16, 0.86, 0.78), Color(0.92, 0.98, 0.80), Color(0.80, 0.76, 0.74), Color(1.05, 1.08, 1.12)]
const KARE := 8            # ağır yürüyüş; 8-11 koşu, 12-13 yatan
const YER := 26            # grup başına en çok görünen
const NIYAZI := Vector2(73.6, 133.1)
const POMPA := Vector2(88.6, 137.4)
const JEN := Vector2(78.4, 131.1)
const OTOBUS := Vector2(85.4, 142.4)
const GISE := Vector2(77.4, 72.0)
const KULE := Vector2(86.6, 17.5)
const KAPI_G := 115.6
const KAPI_K := 24.2
const KAMYON := Vector2(80.0, 147.4)
const GEDIK := Vector2(92.0, 62.0)
## sığınak: merkez, yarıçaplar, dönülecek yer
const SIGINAK := [[Vector2(80.0, 118.2), Vector2(9, 2.4), "kapı"], [Vector2(83.8, 89.6), Vector2(1.7, 1.8), "Kırmızı tır"], [Vector2(75.4, 57.2), Vector2(1.8, 1.5), "Mavi tır"], [Vector2(86.5, 38.6), Vector2(1.5, 1.4), "Ambulans"]]
const HIZ_SINIR := 2.0     # bundan hızlısı dikkat çeker
const KOKU_SURE := 62.0

var o: Node3D
var kilit := false              # ara sahnede oyuncu yürüyemez
var kam := Vector2.INF          # kameranın baktığı yer (ara sahne)
var koku := 0.0                 # 0..100
var suphe := 0.0
var _x := PackedFloat32Array()
var _z := PackedFloat32Array()
var _yaw := PackedFloat32Array()
var _ix := PackedFloat32Array()  # oyuncuya yol verirken kayma
var _iz := PackedFloat32Array()
var _f := PackedFloat32Array()
var _grup := PackedInt32Array()
var _sira := PackedInt32Array()  # grubundaki yer, -1 görünmüyor
var _var := PackedByteArray()
var _pis: Array = []             # grup -> kareler
var _mm: Array = []
var _gol: MultiMesh
var _yakin := PackedInt32Array()
var _oz := 1.0e9
var _ox := 1.0e9
var _kt := 0.0                   # sürünün kendi saati: durunca ilerlemez
var _ks := 0
var _dur := 0.0                  # >0: sürü duruyor
var _dur_s := 14.0               # sıradaki duruşa
var _kos := 0.0                  # >0: üstüne geliyorlar
var _gidis := false              # siren: taş ocağına
var _px0 := Vector2.ZERO
var _hiz := 0.0
var _ses_t := 0.0
var _kapi := {}                  # z -> düğüm
var _ceset_ix := {}
var _barlar: Control
var _perde: ColorRect
var _bek := 0.0
var _su_t := 0.0
var _dog_t := 4.0
var _hazir := false


static func _kutu(st: SurfaceTool, x0: float, z0: float, x1: float, z1: float, y: float, c: Color) -> void:
	st.set_normal(Vector3.UP)
	st.set_color(c)
	for q in [Vector2(x0, z0), Vector2(x0, z1), Vector2(x1, z0), Vector2(x1, z0), Vector2(x0, z1), Vector2(x1, z1)]:
		st.add_vertex(Vector3(q.x, y, q.y))


static func _ekle(o: Node3D, st: SurfaceTool, tur: float) -> void:
	var m := ShaderMaterial.new()
	m.shader = MZ
	m.set_shader_parameter("mz_zemin", tur)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	o.add_child(mi)


## Yol asfalt, banket kaldırım, çevresi çimen; çizgiler ve kan izleri ince parçalar
static func zemin(o: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var asf := Color(0.232, 0.238, 0.236)
	var kal := Color(0.42, 0.42, 0.40)
	var cim := Color(0.225, 0.300, 0.140)
	for j in range(-20, 180):
		for i in range(40, 120):
			var x := i + 0.5
			var zz := j + 0.5
			var c := cim
			if zz < 116.0 and zz > 24.0:
				if absf(x - 80.0) < 11.0:
					c = kal if absf(x - 80.0) > 9.0 else asf
			elif zz >= 116.0 and zz < 153.0 and absf(x - 80.0) < 20.0:
				c = asf if (absf(x - 80.0) < 7.0 or (zz > 134.0 and zz < 148.0) or (x > 87.0 and zz > 122.0)) else (kal if zz > 124.0 and zz < 134.0 and x < 77.0 else Color(0.345, 0.285, 0.190))
			elif absf(x - 80.0) < 7.0:
				c = asf
			elif zz <= 24.0 and zz > 4.0 and absf(x - 80.0) < 14.0:
				c = Color(0.345, 0.285, 0.190)
			if x > 91.0 and zz > 59.0 and zz < 65.0:
				c = Color(0.345, 0.285, 0.190)
			_kutu(st, i, j, i + 1, j + 1, 0.0, c)
	_ekle(o, st, 2.0)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var ak := Color(0.62, 0.61, 0.55)
	for k in range(-6, 60):   # şerit çizgileri: aşınmış
		for x in [73.2, 76.6, 83.4, 86.8]:
			var zk := k * 3.0
			if (zk > 114.0 or zk < 25.0) and absf(x - 80.0) > 5.0:
				continue
			for p in 6:
				if r.randf() < 0.72:
					_kutu(st, x - 0.08, zk + p * 0.25, x + 0.08, zk + p * 0.25 + 0.25, 0.016, ak * r.randf_range(0.75, 1.05))
	for x in [79.8, 80.12]:
		for p in range(-40, 460):
			if r.randf() < 0.8:
				_kutu(st, x - 0.06, p * 0.4, x + 0.06, p * 0.4 + 0.4, 0.016, Color(0.66, 0.53, 0.20) * r.randf_range(0.75, 1.05))
	for k in 190:   # kan ve yağ lekeleri: pikselli
		var kx := r.randf_range(70.0, 90.0)
		var kz := r.randf_range(26.0, 118.0)
		var kc := Color(0.23, 0.055, 0.04) if r.randf() < 0.7 else Color(0.10, 0.10, 0.10)
		var b := r.randf_range(0.2, 0.9)
		for p in int(b * 34.0):
			var a := r.randf() * TAU
			var u := sqrt(r.randf()) * b
			var px := snappedf(kx + cos(a) * u, 0.12)
			var pz := snappedf(kz + sin(a) * u * 0.8, 0.12)
			_kutu(st, px, pz, px + 0.12, pz + 0.12, 0.018, kc * r.randf_range(0.8, 1.2))
	for su in o.veri.get("su", []):   # patlak borudan yayılan su
		var R: float = su[2]
		var n := int(R / 0.125) + 2
		for a in range(-n, n):
			for b in range(-n, n):
				var u := Vector2(a, b * 1.25) * 0.125
				var k := R * (0.72 + 0.16 * sin(u.angle() * 3.0 + R) + 0.10 * sin(u.angle() * 5.0 + 1.0))
				if u.length() > k:
					continue
				var c := Color(0.15, 0.235, 0.27) if u.length() < k - 0.2 else Color(0.125, 0.135, 0.14)
				if c.b > 0.2 and sin(a * 0.35 + b * 0.9) > 0.88:
					c = Color(0.36, 0.47, 0.50)
				var q := Vector2(su[0] + a * 0.125, su[1] + b * 0.125)
				_kutu(st, q.x, q.y, q.x + 0.125, q.y + 0.125, 0.02, c * r.randf_range(0.95, 1.05))
	_ekle(o, st, 0.0)
	yamac(o)


## Yolun iki yanındaki basamaklı yamaç (0 = düz)
static func yukseklik(x: float, zz: float) -> float:
	if x > 91.0 and zz > 59.5 and zz < 64.5:   # taş ocağı yolu
		return 0.0
	var u := absf(x - 80.0) - 11.4
	if zz < 24.0:
		u -= 3.0 + 0.10 * (24.0 - zz)
	if zz > 116.0:
		u -= 12.0 + (zz - 116.0) * 0.9
	if u < 0.0:
		return 0.0
	var h := 2.0 + u * 0.55 + sin(zz * 0.21 + x * 0.17) * 0.9 + sin(zz * 0.47 - x * 0.33) * 0.55
	return clampf(snappedf(h, 0.75), 0.75, 7.5)


static func yamac(o: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := RandomNumberGenerator.new()
	r.seed = 31
	var otl := [Color(0.225, 0.292, 0.135), Color(0.205, 0.270, 0.125), Color(0.262, 0.312, 0.155), Color(0.335, 0.315, 0.180)]
	for j in range(-20, 136):
		for i in range(44, 116):
			var h := yukseklik(i + 0.5, j + 0.5)
			if h <= 0.0:
				continue
			for a in 2:
				for b in 2:
					var c: Color = otl[clampi(int(1.6 + 1.7 * sin(i * 0.31 + j * 0.23) + r.randf_range(-0.8, 0.8)), 0, 3)]
					_kutu(st, i + a * 0.5, j + b * 0.5, i + a * 0.5 + 0.5, j + b * 0.5 + 0.5, h, c * r.randf_range(0.95, 1.05))
			for y in [[1, 0], [-1, 0], [0, 1]]:   # kuzeye bakan yüz görünmez
				var k := yukseklik(i + 0.5 + y[0], j + 0.5 + y[1])
				var t := h
				while t > k + 0.01:
					var alt := maxf(t - 0.375, k)
					var kc := (Color(0.245, 0.235, 0.140) if t == h else Color(0.330, 0.300, 0.250).lerp(Color(0.270, 0.245, 0.210), 0.5 + 0.5 * sin(t * 4.0 + i * 0.5 + j * 0.4))) * r.randf_range(0.90, 1.08)
					st.set_normal(Vector3(y[0], 0, y[1]))
					st.set_color(kc)
					var p0: Vector3
					var p1: Vector3
					if y[1] == 1:
						p0 = Vector3(i, 0, j + 1)
						p1 = Vector3(i + 1, 0, j + 1)
					else:
						p0 = Vector3(i + (1 if y[0] == 1 else 0), 0, j)
						p1 = p0 + Vector3(0, 0, 1)
					var u1 := Vector3(0, t, 0)
					var u0 := Vector3(0, alt, 0)
					for q in [p0 + u0, p0 + u1, p1 + u0, p1 + u0, p0 + u1, p1 + u1]:
						st.add_vertex(q)
					t = alt
	var m := ShaderMaterial.new()
	m.shader = MZ
	m.set_shader_parameter("mz_nokta", 0.22)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	o.add_child(mi)
	r.seed = 9
	for n in 330:   # yamaçtaki çam ve çalı
		var x := 80.0 + (12.6 + r.randf() * 13.0) * (1.0 if r.randf() < 0.5 else -1.0)
		var zz := r.randf_range(-16.0, 134.0)
		var h := yukseklik(x, zz)
		if h < 0.7:
			continue
		var ad: String = ["tree_8", "tree_9", "tree_1", "tree_5", "rock_0", "rock_1"][r.randi() % 6]
		o._tek(ad, Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.8, 1.25)), Vector3(x, h - 0.02, zz)), Color.WHITE, 0.0, true)


func kur(oyun: Node3D) -> void:
	o = oyun
	for g in ["gecit", "sehir", "yeni_binalar", "araclar"]:
		if not Modeller.var_mi({"gecit": "gcKapi", "sehir": "sh_otobus", "yeni_binalar": "yb_benzinlik", "araclar": "tir_kabin"}[g]):
			Modeller.glb_ekle("res://varliklar/%s.glb" % g)
	for y in o.veri.yer:
		var t := Transform3D(Basis(Vector3.UP, y[3]), Vector3(y[1], 0, y[2]))
		var mi: MeshInstance3D = o._tek(y[0], t, Color.WHITE, 0.0, true)
		if mi == null:
			push_warning("model yok " + str(y[0]))
			continue
		if y[0] == "gcKapi":
			_kapi[int(y[2])] = mi
		if not y[0] in ["sh_kagit", "gcKanopi"]:
			Modeller.golge_ek(mi, y[0])
		if Modeller.var_mi(y[0] + "L"):
			o._tek(y[0] + "L", t, Color.WHITE, 0.85, true)
	for a in o.veri.araba:
		o.susler_yon._araba(a)
	_kalabalik_kur()
	_olaylar_kur()


# ------------------------------------------------------------ kalabalık
func _kalabalik_kur() -> void:
	var s: Node = (load("res://varliklar/suru_kare.scn") as PackedScene).instantiate()
	for ti in TIP.size():
		var g: Node = (load("res://varliklar/karakterler/zombi_%s.glb" % TIP[ti]) as PackedScene).instantiate()
		var mt := ShaderMaterial.new()
		mt.shader = SHD
		mt.set_shader_parameter("tex", ((g.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture)
		g.free()
		var l := []
		for i in 14:
			var m: ArrayMesh = s.get_node("%d_%d" % [ti, i]).mesh
			m.surface_set_material(0, mt)
			l.append(m)
		for c in o.veri.ceset:   # yerde yatanlar
			if int(c[3]) == ti:
				var mi := MeshInstance3D.new()
				mi.mesh = l[int(c[4])]
				mi.position = Vector3(c[0], 0.0, c[1])
				mi.rotation.y = c[2]
				o.add_child(mi)
		for f in KARE:
			_pis.append(l)
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.mesh = l[f]
			mm.instance_count = YER
			mm.visible_instance_count = 0
			mm.custom_aabb = AABB(Vector3(40, 0, 0), Vector3(80, 3, 160))
			var mi2 := MultiMeshInstance3D.new()
			mi2.multimesh = mm
			add_child(mi2)
			_mm.append(mm)
	s.free()
	_gol = MultiMesh.new()
	_gol.transform_format = MultiMesh.TRANSFORM_3D
	_gol.mesh = Modeller._meshler_ham.get("shadow")
	_gol.instance_count = YER * TIP.size() * KARE
	_gol.visible_instance_count = 0
	_gol.custom_aabb = AABB(Vector3(40, 0, 0), Vector3(80, 1, 160))
	var gi := MultiMeshInstance3D.new()
	gi.multimesh = _gol
	gi.material_override = o._golge_mat(0.45)
	add_child(gi)
	for q in o.veri.suru:
		_x.append(q[0])
		_z.append(q[1])
		_yaw.append(q[2])
		_f.append(fposmod(float(q[0]) * 7.31 + float(q[1]) * 3.17, TAU))
		_grup.append(int(q[3]) * KARE + int(q[4]))
		_sira.append(-1)
		_ix.append(0.0)
		_iz.append(0.0)
		_var.append(1)


## Kameranın gördüğü zombiler gruplarına yerleşir
func _sec(cx: float, cz: float) -> void:
	_ox = cx
	_oz = cz
	_yakin.clear()
	var say := PackedInt32Array()
	say.resize(_mm.size())
	for i in _x.size():
		_sira[i] = -1
		if _var[i] == 0 or _z[i] > cz + 8.5 or _z[i] < cz - 19.0 or absf(_x[i] - cx) > 9.5 + (cz + 8.5 - _z[i]) * 0.12:
			continue
		var g := _grup[i]
		if say[g] >= YER:
			continue
		_sira[i] = say[g]
		say[g] += 1
		_yakin.append(i)
		var tn: Color = TON[int(fposmod(_f[i] * 13.7, 1.0) * TON.size())]
		(_mm[g] as MultiMesh).set_instance_color(_sira[i], tn)
	for g in _mm.size():
		(_mm[g] as MultiMesh).visible_instance_count = say[g]
	_gol.visible_instance_count = _yakin.size()
	for k in _yakin.size():
		_ciz(k, 0.0)


## Tek zombi: yerinde ağır ağır salınır, oyuncuya yol verir, şüphelenince döner
func _ciz(k: int, dt: float) -> void:
	var i := _yakin[k]
	var f := _f[i]
	var w := _kt * 0.55 + f
	var x := _x[i] + sin(w) * 0.30
	var z := _z[i] + cos(w * 0.83 + f * 2.0) * 0.30
	var y := _yaw[i] + sin(w * 0.5 + f) * 0.6
	var dx: float = x + _ix[i] - o.px
	var dz: float = z + _iz[i] - o.pz
	var d := maxf(sqrt(dx * dx + dz * dz), 0.01)
	if _gidis:
		var h := GEDIK if _x[i] < 90.0 else Vector2(112.0, 62.0)
		var v := Vector2(h.x - _x[i], h.y + sin(f * 5.0) * 1.8 - _z[i]).normalized()
		var sp := (2.6 + fposmod(f, 1.0) * 1.4) * dt
		_x[i] += v.x * sp
		_z[i] += v.y * sp
		_yaw[i] = atan2(v.x, v.y)
		y = _yaw[i]
		if _x[i] > 98.0:
			_var[i] = 0
			y = 0.0
			x = 400.0
	elif _kos > 0.0 and d < 9.0:
		var ys := minf(1.0, dt * 3.4 / d)
		if d > 0.8:
			_ix[i] -= dx * ys
			_iz[i] -= dz * ys
		y = atan2(-dx, -dz)
	else:
		if d < 0.82:
			var it := (0.82 - d) * minf(1.0, dt * 9.0) / d
			_ix[i] += dx * it
			_iz[i] += dz * it
		elif d > 1.3:
			_ix[i] *= 1.0 - minf(1.0, dt * 0.7)
			_iz[i] *= 1.0 - minf(1.0, dt * 0.7)
		if suphe > 12.0 and d < 1.6 + suphe * 0.075:
			y = lerp_angle(y, atan2(-dx, -dz), clampf(suphe / 45.0, 0.0, 1.0))
	var s := 0.94 + 0.12 * fposmod(f * 7.3, 1.0)
	x += _ix[i]
	z += _iz[i]
	(_mm[_grup[i]] as MultiMesh).set_instance_transform(_sira[i], Transform3D(Basis(Vector3.UP, y).scaled(Vector3(s, s, s)), Vector3(x, 0.0, z)))
	_gol.set_instance_transform(k, Transform3D(Basis.IDENTITY, Vector3(x, 0.02, z)))


func _kalabalik_kare(dt: float) -> void:
	if asama() >= 7 and not _gidis:
		if _gol.visible_instance_count > 0:
			_sec(o.cam_x, o.cam_z)
		return
	if absf(o.cam_z - _oz) > 1.2 or absf(o.cam_x - _ox) > 1.2:
		_sec(o.cam_x, o.cam_z)
	if _dur <= 0.0 or _kos > 0.0 or _gidis:
		_kt += dt
	_ks += 1
	for k in range(_ks % 2, _yakin.size(), 2):
		_ciz(k, dt * 2.0)
	var kos := _kos > 0.0 or _gidis
	var a := int(_kt * (9.0 if kos else 5.0))
	for g in _mm.size():
		(_mm[g] as MultiMesh).mesh = _pis[g][8 + (g + a) % 4 if kos else (g % KARE + a) % KARE]


# ------------------------------------------------------------ bölümün gidişi
## _bayrak.krt: 0 Niyazi'yle tanış · 1 benzin · 2 jeneratör · 3 otobüsteki ilaç · 4 ilacı Niyazi'ye göster · 5 gişeye götür · 6 siren · 7 dağıldılar · 8 bitti
func asama() -> int:
	return int(o._bayrak.get("krt", 0))


func _ilerle(n: int, baslik := "", alt := "") -> void:
	o._bayrak["krt"] = n
	if baslik != "":
		o.hud.duyur(baslik, alt, 3.2)
	Ses.cal("gorevYeni", 0.8)
	o.kaydet()


func gorev() -> Dictionary:
	var p := func(v: Vector2) -> Array: return [v.x, v.y]
	match asama():
		0: return {"t": "Yol kapalı", "h": "Dinlenme tesisinde biri var. Konuş.", "p": p.call(NIYAZI)}
		1: return {"t": "Benzin bul", "h": "Karşıdaki benzinliğin pompasına bak.", "p": p.call(POMPA)}
		2: return {"t": "Jeneratörü çalıştır", "h": "Tesisin yanında duruyor. Benzini dök.", "p": p.call(JEN)}
		3: return {"t": "Perihan’ın ilacı", "h": "İlaç torbası otobüste kalmış.", "p": p.call(OTOBUS)}
		4: return {"t": "Niyazi’ye dön", "h": "İlaç sende. Tel kapının anahtarı onda.", "p": p.call(NIYAZI)}
		5: return {"t": "İlacı gişeye götür", "h": "Perihan ortadaki kulübede. Arada yüzlercesi var.", "p": p.call(GISE)}
		6: return {"t": "Sireni çal", "h": "Kule kuzeyde, ikinci tel kapının arkasında.", "p": p.call(KULE)}
		7: return {"t": "Niyazi’ye dön", "h": "Yol boş. Perihan tesise geçti.", "p": p.call(NIYAZI)}
	return {"t": "Yola devam et", "h": "Yol açıldı. Kamyonetin yanındaki teleferiğe bin.", "p": p.call(KAMYON)}


func _engel(x0: float, z0: float, x1: float, z1: float, v: int) -> void:
	for j in range(floori(z0 * 2.0), ceili(z1 * 2.0)):
		for i in range(floori(x0 * 2.0), ceili(x1 * 2.0)):
			o.engel[j * o.R2 + i] = v


func _olay(id: String, p: Vector2, r: float, yazi: Callable, fn: Callable) -> Dictionary:
	var q := {"id": id, "x": p.x, "z": p.y, "r": r, "r0": r, "lab": yazi, "fn": func() -> void:
		if not kilit and not o.olu:
			fn.call()}
	o.ix_liste.append(q)
	return q


func _olaylar_kur() -> void:
	_olay("krtPompa", POMPA, 1.9, func() -> String: return "BENZİN ÇEK" if asama() == 1 else "", _pompa)
	_olay("krtJen", JEN, 1.9, func() -> String: return "BENZİNİ DÖK" if asama() == 2 else ("JENERATÖR" if asama() < 2 else ""), _jen)
	_olay("krtOto", OTOBUS, 1.9, func() -> String: return "TORBAYI AL" if asama() == 3 else "", _otobus)
	_olay("krtKapi", Vector2(80.0, KAPI_G + 0.9), 2.2, func() -> String: return "KİLİTLİ" if asama() < 5 else "", func() -> void:
		Ses.cal("kilitli", 0.9)
		o.ipucu("Kilitli. Arkası zombi kaynıyor."))
	_olay("krtGise", GISE, 1.6, func() -> String: return "CAMA VUR" if asama() == 5 else ("PERİHAN" if asama() == 6 else ""), _gise)
	_olay("krtKapiK", Vector2(80.0, KAPI_K + 0.9), 2.2, func() -> String: return "KAPIYI AÇ" if asama() == 6 and not o._bayrak.has("krtK") else "", func() -> void:
		o._bayrak["krtK"] = 1
		_kapi_ac(KAPI_K, false))
	_olay("krtSiren", KULE, 1.9, func() -> String: return "SİRENİ ÇAL" if asama() == 6 else "", _siren)
	_olay("krtNot", Vector2(83.2, 118.0), 1.5, func() -> String: return "ASKERİN NOTU", _asker_notu)
	_olay("krtArac", KAMYON + Vector2(-1.2, -1.2), 2.4, func() -> String: return "KAMYONET", _kamyonet)
	_ceset_ix = _olay("krtCeset", Vector2(-99, -99), 1.35, func() -> String: return "CESET", _ceset_dokun)
	_kamyonet_koy()
	_arayuz_kur()


## Kayıt yüklendikten sonra, ilk karede: kapılar, Perihan, oyuncunun yeri
func _kayittan() -> void:
	var a := asama()
	if a >= 5:
		_kapi_ac(KAPI_G, true)
	if o._bayrak.has("krtK") or a >= 7:
		_kapi_ac(KAPI_K, true)
	if a >= 7:
		_var.fill(0)
	koku = float(o._bayrak.get("krtKoku", 0.0))
	_perihan_yer()
	if a >= 5 and a < 7 and _suruda(o.px, o.pz) and _siginakta(o.px, o.pz) < 1:   # kayıt sürünün ortasında kalmış
		_noktaya()
	_px0 = Vector2(o.px, o.pz)


func _kamyonet_koy() -> void:
	var m: Node3D = (load("res://varliklar/arac/kamyonet.glb") as PackedScene).instantiate()
	m.position = Vector3(KAMYON.x, 0, KAMYON.y)
	m.rotation.y = PI / 2.0   # burnu kuzeye
	o.add_child(m)
	for c in m.get_children():
		if c is MeshInstance3D:
			Modeller.boya(c, false, Color(0.9, 0.92, 0.92))
	var g := MeshInstance3D.new()
	var q := BoxMesh.new()
	q.size = Vector3(4.1, 0.004, 2.0)
	g.mesh = q
	g.material_override = o._golge_mat(0.32)
	g.position = Vector3(0.1, 0.02, 0.12)
	m.add_child(g)
	_engel(KAMYON.x - 0.8, KAMYON.y - 1.9, KAMYON.x + 0.8, KAMYON.y + 1.9, 1)


func _kapi_ac(z: float, hemen: bool) -> void:
	_engel(77.4, z - 0.6, 82.6, z + 0.6, 0)
	_engel(77.0, z - 0.6, 77.7, z + 0.6, 1)
	_engel(82.3, z - 0.6, 83.0, z + 0.6, 1)
	var k: Node3D = _kapi.get(int(z))
	if k == null:
		return
	if hemen:
		k.position = Vector3(75.2, 0, z - 0.45)
		return
	Ses.cal("agirKapi", 1.0)
	k.position.z = z - 0.45
	create_tween().tween_property(k, "position:x", 75.2, 1.6).set_trans(Tween.TRANS_SINE)


func _konus(l: Array, son := Callable()) -> void:
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(l, func() -> void:
		o.get_tree().paused = false
		if son.is_valid():
			son.call())


func konus(n: Dictionary, dlg: Node, son: Callable) -> void:
	const N := "ÇAYCI NİYAZİ"
	const P := "PERİHAN"
	if n.id == "perihan":
		if asama() == 7:
			_kavusma(dlg, son)
		else:
			dlg.dizi([[P, "Kırk iki gün aynı camdan baktım. Yolu unutmuşum."]], son)
		return
	match asama():
		0:
			dlg.dizi([[N, "Yol kapalı evlat. Hapishaneye giden herkes burada kalıyor."], [N, "Karım Perihan gişede memur. Kırk iki gündür o kulübede, ortalarında."],
				[N, "Telsizi var ama bizde elektrik yok. Benzinlikten benzin getirirsen jeneratör döner."]], func() -> void:
				son.call()
				_ilerle(1, "Yeni görev", "Benzin bul"))
		1: dlg.soyle(N, "Pompa karşıda. Depoda biraz kalmış olmalı.", [], son)
		2: dlg.soyle(N, "Jeneratör tesisin yanında. Dök, gerisini o bilir.", [], son)
		3: dlg.soyle(N, "Torba otobüste kaldı. Mavi kutulu ilaç, şeker ilacı.", [], son)
		4:
			dlg.dizi([[N, "Bu işte. İki gündür ilaçsız."], ["SEN", "Karşıya nasıl geçeceğim?"], [N, "Bilmem ki. Dün Rıfat geçti karşıya. Adam kasap, korkmaz tabii."],
				[N, "Al, tel kapının anahtarı. Allah yardımcın olsun."]], func() -> void:
				son.call()
				_ilerle(5, "Yeni görev", "İlacı gişeye götür")
				_kapi_ac(KAPI_G, false))
		5: dlg.soyle(N, "Dün Rıfat geçti karşıya. Adam kasap, korkmaz tabii.", [], son)
		6: dlg.soyle(N, "Telsizden söyledi, ilacı almış. Sağ ol evlat.", [], son)
		7: _kavusma(dlg, son)
		_: dlg.soyle(N, "Yol açık. Dönüşte uğra, çay hazır.", [], son)


func _kavusma(dlg: Node, son: Callable) -> void:
	const N := "ÇAYCI NİYAZİ"
	const P := "PERİHAN"
	dlg.dizi([[P, "Çayı demledin mi bari?"], [N, "Kırk iki gündür demliyorum hanım."], [P, "Hapishanede bir Kemal var. Telsizde hep onun sesini duyardım, kapılar açılmıyor diyordu."],
		[N, "Al bunları. Bizde duracağına sende dursun."]], func() -> void:
		son.call()
		for k in {"bandaj": 4, "mermi": 12, "konserve": 3}:
			o.ver(k, {"bandaj": 4, "mermi": 12, "konserve": 3}[k])
		o.xp_ekle(420)
		o._bayrak["krt"] = 8
		o._bayrak["krt_bitti"] = 1
		o.hud.duyur("Kurtbeli Gişeleri tamamlandı", "Yolun ilerisi heyelan. Kamyonetin yanından teleferiğe bin.", 4.2)
		Ses.cal("gorevTamam", 0.9)
		o.kaydet())


func _pompa() -> void:
	if asama() != 1:
		o.ipucu("Pompanın camı kırık, hortum boş." if asama() < 1 else "Depoda bir şey kalmadı.")
		return
	Ses.cal("fokur", 0.9)
	_ilerle(2, "Benzin alındı", "Jeneratöre dök.")


func _jen() -> void:
	if asama() < 2:
		o.ipucu("Jeneratörün deposu kuru.")
		return
	if asama() > 2:
		o.ipucu("Çalışıyor.")
		return
	Ses.cal("fokur", 0.8)
	Ses.cal("unlock", 0.9)
	const N := "ÇAYCI NİYAZİ"
	const P := "PERİHAN"
	_konus([[P, "Niyazi? Telsiz çalışıyor! Niyazi, sen misin?"], [N, "Benim hanım. Bir gelen oldu, jeneratörü o çalıştırdı."], [P, "İlacım bitti. Aldığın torba otobüste kaldı, değil mi?"],
		[P, "Sakın koşa koşa gelmeyin. Koşan olunca hepsi dönüyor."], [P, "Bir de arada hepsi birden duruyor. Neyi dinliyorlar bilmiyorum."]], func() -> void: _ilerle(3, "Yeni görev", "Perihan’ın ilacı"))


func _otobus() -> void:
	if asama() != 3:
		o.ipucu("Koltuklarda eski bavullar var.")
		return
	Ses.cal("pick", 0.9)
	_ilerle(4, "İlaç torbası alındı", "Niyazi’ye dön.")


func _asker_notu() -> void:
	Ses.cal("paper", 0.8)
	_konus([["ASKERİN NOTU", "“İkinci gün. On iki kişi aralarına girdik, dönüp bakmadılar.”"], ["ASKERİN NOTU", "“Sonra yağmur başladı. Yağmur başlayınca fark ettiler bizi.”"]])


func _gise() -> void:
	const P := "PERİHAN"
	if asama() == 5:
		_konus([[P, "Sen… içlerinden mi geçtin? Rıfat da böyle gelmişti."], [P, "İlacı ver, camın altından. Allah senden razı olsun."], [P, "Kuzeyde siren kulesi var. Hoparlörü taş ocağında."], [P, "Çalarsan hepsi oraya gider. Al, kuzey kapısının anahtarı."]], func() -> void: _ilerle(6, "Yeni görev", "Sireni çal"))
	elif asama() == 6:
		_konus([[P, "Kule kuzeyde. Acele etme, onlar da etmiyor."]])


## Siren: kamera sürüye döner, hepsi doğudaki gedikten taş ocağına akar
func _siren() -> void:
	if asama() != 6:
		return
	kilit = true
	koku = 0.0
	suphe = 0.0
	Ses.cal("unlock", 0.9)
	o.hud.duyur("Siren", "", 1.6)
	Ses.cal("alarmZ", 1.0)
	await _bekle(1.6)
	kam = Vector2(85.6, 58.6)
	_gidis = true
	for i in 4:
		Ses.cal("alarmZ", 0.75)
		Ses.zombi_ses("g", 0.7)
		await _bekle(2.1)
	for i in _var.size():
		_var[i] = 0
	_gidis = false
	o._bayrak["krtK"] = 1
	_ilerle(7, "Sürü dağıldı", "Yol boş. Niyazi’ye dön.")
	_sec(o.cam_x, o.cam_z)
	kam = Vector2.INF
	_perihan_yer()
	kilit = false


func _bekle(s: float) -> void:
	await get_tree().create_timer(s, false).timeout


func _perihan_yer() -> void:
	for n in o.npc_yon.liste:
		if n.id == "perihan":
			var gor := asama() >= 7
			n.x = 74.9 if gor else -90.0
			n.node.position.x = n.x
			n.golge.position.x = n.x


func _kamyonet() -> void:
	var dlg: Node = o.npc_yon.dlg
	o.get_tree().paused = true
	var kapa := func() -> void: o.get_tree().paused = false
	var sec: Array = []
	if o._bayrak.has("krt_bitti"):
		sec.append([("Hapishaneye devam et" if o._bayrak.has("yol_hapishane") else "Teleferikle hapishaneye in"), func() -> void:
			kapa.call()
			_git("hapishane")])
	sec.append(["Fabrika’ya dön", func() -> void:
		kapa.call()
		_git("fabrika")])
	sec.append(["Kalıyorum", kapa])
	dlg.soyle("KAMYONET", ("Yol açık, depo dolu." if o._bayrak.has("yol_hapishane") else "Yolun ilerisi heyelan, kamyonet geçmez. Yandaki teleferik hâlâ çalışıyor.") if o._bayrak.has("krt_bitti") else "Önümüz kapalı. Arabayla bu kalabalıktan geçilmez.", sec, kapa)


var _gidiyor := false
func _git(ad: String) -> void:
	Oturum.arac_gelis = true
	if ad == "hapishane" and not o._bayrak.has("yol_hapishane"):      # köprü çökük: dağdan teleferikle
		if _gidiyor:
			return
		_gidiyor = true
		if DisplayServer.get_name() != "headless":
			var y := preload("res://kodlar/yol.gd").new()
			y.kur(o, ad)
			var ok := [false]
			(func() -> void:
				ok[0] = await Oturum.bolge_hazirla(ad)
				y.hazir = true).call()
			await y.bitti
			if not ok[0]:
				y.queue_free()
				_gidiyor = false
				o.ipucu("Bölge indirilemedi.")
				return
		o._bayrak["yol_hapishane"] = 1
		o._bayrak["tasG"] = ad
		o.kaydet()
		var j = JSON.parse_string(FileAccess.get_file_as_string("res://veri/hapishane.json"))
		get_tree().paused = false
		o._bolge_yukle(ad, float(j.start.x), float(j.start.z), 0.0, 1.0)
		return
	o._bolgeye_git(ad, 0.0, 0.0, 0.0, 1.0, true)


# ------------------------------------------------------------ koku ve şüphe
func _suruda(x: float, z: float) -> bool:
	return z < KAPI_G - 0.8 and z > KAPI_K + 0.2


func _siginakta(x: float, z: float) -> int:
	for i in SIGINAK.size():
		if absf(x - SIGINAK[i][0].x) < SIGINAK[i][1].x and absf(z - SIGINAK[i][0].y) < SIGINAK[i][1].y:
			return i
	return -1


## En yakındaki ölü: hem yerde yatanlar hem az önce indirilenler
func _ceset_bul() -> void:
	var bd := 2.2
	var yer := Vector2(-99, -99)
	for c in o.veri.ceset:
		var d := Vector2(c[0] - o.px, c[1] - o.pz).length()
		if d < bd and not (int(c[3]) == 2 and c[1] == 118.0):   # askerin kendisi: notu okunur
			bd = d
			yer = Vector2(c[0], c[1])
	for q in o.zombi_yon.olenler:
		q["son"] = maxf(float(q.get("son", 45.0)), 240.0)
		var d := Vector2(q.x - o.px, q.z - o.pz).length()
		if d < bd and q.dt > 0.5:
			bd = d
			yer = Vector2(q.x, q.z)
	_ceset_ix.x = yer.x
	_ceset_ix.z = yer.y


func _ceset_dokun() -> void:
	if _bek > 0.0:
		return
	var ilk: bool = not o._bayrak.has("krtDok")
	o._bayrak["krtDok"] = 1
	_bek = 1.0
	koku = 100.0
	Ses.cal("sapla", 0.5, 0.7)
	Ses.cal("urperti", 0.35)
	preload("res://kodlar/efekt.gd").kan(o, o.px, o.pz)
	o.hud.yukselen(o.px, o.pz, "Üstün başın kan oldu", Color("#d98a7a"), 2.0)
	if ilk:
		_konus([["SEN", "Öğk… Leş gibi. Kokusu üstüme sindi."]])


func _arayuz_kur() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 3
	add_child(cl)
	_barlar = Control.new()
	_barlar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_barlar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barlar.draw.connect(_bar_ciz)
	cl.add_child(_barlar)
	var cp := CanvasLayer.new()
	cp.layer = 30
	add_child(cp)
	_perde = ColorRect.new()
	_perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	_perde.color = Color(0.09, 0.0, 0.0, 0.0)
	_perde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cp.add_child(_perde)


## Piksel iki çubuk: koku (yeşil) ve şüphe (sarıdan kırmızıya)
func _bar_ciz() -> void:
	var f: Font = o.hud.yazi_tipi(800)
	var x := roundf(_barlar.size.x / 2.0) - 56.0
	var y := _barlar.size.y - 176.0
	var l := [["KOKU", koku, Color("#8fae4a")]]
	if suphe > 1.0:
		l.append(["ŞÜPHE", suphe, Color("#d9b24a").lerp(Color("#d6402c"), clampf(suphe / 80.0, 0.0, 1.0))])
	for q in l:
		_barlar.draw_string_outline(f, Vector2(x + 1, y - 3), tr(q[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color("#1d120a"))
		_barlar.draw_string(f, Vector2(x + 1, y - 3), tr(q[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ffe9b0"))
		_barlar.draw_rect(Rect2(x, y, 112, 12), Color("#1d120a"))
		_barlar.draw_rect(Rect2(x + 2, y + 2, 108, 8), Color("#4a3220"))
		var n := roundi(float(q[1]) / 100.0 * 26.0)
		for i in n:   # dörder piksellik parçalar
			_barlar.draw_rect(Rect2(x + 4 + i * 4, y + 4, 3, 4), q[2])
			_barlar.draw_rect(Rect2(x + 4 + i * 4, y + 4, 3, 1), (q[2] as Color).lightened(0.25))
		y += 30.0


func _noktaya() -> void:
	var k := clampi(int(o._bayrak.get("krtN", 0)), 0, SIGINAK.size() - 1)
	var p: Vector2 = SIGINAK[k][0]
	o.px = p.x
	o.pz = p.y
	o.cam_x = p.x
	o.cam_z = p.y
	_px0 = p


## Fark ettiler: yakındakiler üstüne çullanır, son sığınakta kendine gelirsin
func _yakala() -> void:
	kilit = true
	_kos = 1.0
	Ses.zombi_fark()
	Ses.zombi_ses("h", 1.0)
	Oturum.titre(220, 0.9)
	var tw := create_tween()
	tw.tween_property(_perde, "color:a", 0.35, 0.7)
	tw.tween_property(_perde, "color:a", 1.0, 0.9)
	for i in 4:
		await _bekle(0.36)
		Ses.zombi_ses("h", 0.9)
		o.sarsinti = 0.12
	Ses.cal("hurtM", 0.9)
	await _bekle(0.35)
	if not Oturum.god:
		o.can = maxf(minf(o.can, 12.0), o.can - 16.0)
	_kos = 0.0
	suphe = 0.0
	koku = 0.0
	_ix.fill(0.0)
	_iz.fill(0.0)
	_noktaya()
	_sec(o.cam_x, o.cam_z)
	var n := int(o._bayrak.get("krtD", 0)) + 1
	o._bayrak["krtD"] = n
	o.hud.duyur("Fark ettiler", ["Kapıya kadar kovaladılar.", "Sürünerek kurtuldun."][0 if int(o._bayrak.get("krtN", 0)) == 0 else 1], 3.0)
	if n in [2, 5, 9]:
		get_tree().create_timer(3.4).timeout.connect(func() -> void: o.ipucu(["Rıfat nasıl geçti acaba?", "Kasap Rıfat’ın üstü başı hep kan içindeydi.", "Yerdeki cesede daha yakından bak."][[2, 5, 9].find(n)]))
	var t2 := create_tween()
	t2.tween_property(_perde, "color:a", 0.0, 0.8)
	o.kaydet()
	kilit = false


func _process(dt: float) -> void:
	if o == null or o.npc_yon == null or get_tree().paused:
		return
	dt = minf(dt, 0.05)
	if not _hazir:
		_hazir = true
		_kayittan()
	_bek -= dt
	_kalabalik_kare(dt)
	if o.olu:
		return
	_ceset_bul()
	for q in o.ix_liste:   # işi biten yerde boşuna düğme çıkmasın
		if str(q.id).begins_with("krt") and q.has("r0") and q.id != "krtCeset":
			q["r"] = q.r0 if str(q.lab.call()) != "" else 0.0
	var p := Vector2(o.px, o.pz)
	_hiz = lerpf(_hiz, (p - _px0).length() / maxf(dt, 0.001) if (p - _px0).length() < 1.0 else 0.0, minf(1.0, dt * 8.0))
	_px0 = p
	var ic := asama() < 7 and _suruda(o.px, o.pz) and not kilit
	var sg := _siginakta(o.px, o.pz) if asama() >= 5 and asama() < 7 else -1
	if sg >= 0 and int(o._bayrak.get("krtN", 0)) != sg and (sg > 0 or int(o._bayrak.get("krtN", 0)) == 0):
		o._bayrak["krtN"] = sg
		o.hud.duyur(str(SIGINAK[sg][2]), "Burada soluklan. İçeriyi görmüyorlar.", 2.4)
		o.kaydet()
	var guvende := sg > 0 or not ic
	if ic and not guvende:
		koku = maxf(0.0, koku - dt * 100.0 / KOKU_SURE)
	for su in o.veri.su:   # su kokuyu alır
		if koku > 0.0 and p.distance_to(Vector2(su[0], su[1])) < float(su[2]) * 0.82:
			koku = maxf(0.0, koku - dt * 48.0)
			_su_t -= dt
			if _su_t <= 0.0:
				_su_t = 0.5
				Ses.cal("adimSu", 0.7)
				o.hud.yukselen(o.px, o.pz, "Kan akıp gidiyor", Color("#8fc4d6"), 1.9)
	# sürü arada hep birlikte durur, dinler
	_dur_s -= dt
	if _dur > 0.0:
		_dur -= dt
	elif _dur_s <= 0.0:
		_dur = 3.0
		_dur_s = randf_range(15.0, 24.0)
		if ic:
			o.hud.yukselen(o.px, o.pz - 1.6, "…", Color("#ffe9b0"), 2.6)
	if ic and not guvende:
		var art := -20.0
		if koku <= 0.0:
			art = 78.0
		elif _hiz > HIZ_SINIR:
			art = 10.0 + (_hiz - HIZ_SINIR) * 38.0
		if _dur > 0.0 and _dur < 2.1 and _hiz > 0.35:
			art = maxf(art, 48.0)
		if o.vur_basili:
			art = maxf(art, 130.0)
		suphe = clampf(suphe + art * dt, 0.0, 100.0)
		if suphe >= 100.0 and not Oturum.gorunmez:
			_yakala()
	else:
		suphe = maxf(0.0, suphe - dt * 60.0)
	# görünüş: kana bulanmış, sürünün içinde onlar gibi yürür
	o._bayrak["krtKoku"] = snappedf(koku, 1.0)
	o.oyuncu.zombi = ic and not guvende and koku > 0.0 and _hiz <= HIZ_SINIR + 0.15 and suphe < 60.0
	o.oyuncu.kan_ayarla(0.0 if koku <= 0.0 else 0.35 + koku * 0.0065)
	_barlar.visible = koku > 0.0 or suphe > 1.0
	_barlar.queue_redraw()
	if ic and _dur <= 0.0:
		_ses_t -= dt
		if _ses_t <= 0.0:
			_ses_t = randf_range(0.7, 1.7)
			Ses.zombi_ses("n" if randf() < 0.6 else "g", randf_range(0.16, 0.34), randf_range(0.8, 1.1))
	# tesisin çevresinde tek tük zombi: ceset her zaman bulunabilsin
	_dog_t -= dt
	if _dog_t <= 0.0:
		_dog_t = 14.0
		if asama() < 7 and o.pz > 116.0 and o.zombi_yon.liste.size() < 2:
			for d in 30:
				var x := randf_range(62.0, 98.0)
				var z := randf_range(118.0, 150.0)
				if o.bos_mu(x, z, 0.4) and Vector2(x - o.px, z - o.pz).length() > 12.0:
					o.zombi_yon.yarat(x, z, 3.0, "", "", "normal")
					break
