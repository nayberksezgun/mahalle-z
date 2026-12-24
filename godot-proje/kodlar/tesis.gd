extends Node3D
## Ana Merkez: Aya Yani'nin altındaki sarnıç ve tesis. Veri: uretim-araclari/tesis_harita.py, modeller tesis_model.py
const MZ := preload("res://shaderlar/mz.gdshader")
const DUVAR := 2.3
const DERIN := -0.55    # sarnıç suyunun yüzü
## oda -> duvar deseni, boya 1, boya 2, dökülme (shader ic_desen)
const BOYA := {
	"sarnic": [14, Color("#8d8370"), Color("#6b6350"), 0.00], "arinma": [12, Color("#a9b5ac"), Color("#6f9490"), 0.11], "yemek": [13, Color("#b5ae92"), Color("#7a8a6a"), 0.09],
	"yatak": [13, Color("#a9ab98"), Color("#5f7670"), 0.09], "arsiv": [13, Color("#b0a184"), Color("#6e5238"), 0.07], "k7": [13, Color("#c2b48e"), Color("#7a6a4a"), 0.03],
	"lab": [12, Color("#b4c0b8"), Color("#7fa09a"), 0.07], "pompa": [13, Color("#8d9490"), Color("#4a5a5e"), 0.12], "jen": [13, Color("#8d9490"), Color("#5a4a3a"), 0.12], "asansor": [13, Color("#8d9490"), Color("#4f5a5e"), 0.07],
	"": [13, Color("#a4ada6"), Color("#4f6d68"), 0.09]}
var o: Node3D


static func _mat(desen: int, r1: Color, r2: Color, yik: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = MZ
	if desen > 0:
		m.set_shader_parameter("mz_desen", desen)
		m.set_shader_parameter("mz_r1", Vector3(r1.r, r1.g, r1.b))
		m.set_shader_parameter("mz_r2", Vector3(r2.r, r2.g, r2.b))
		m.set_shader_parameter("mz_yik", yik)
		m.set_shader_parameter("mz_pencere", 1.0)
	return m


static func _yuz(st: SurfaceTool, a: Vector3, u: Vector3, v: Vector3, n: Vector3, uv := false) -> void:
	st.set_normal(n)
	for q in [Vector2(0, 0), Vector2(0, 1), Vector2(1, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var p: Vector3 = a + u * q.x + v * q.y
		if uv:
			st.set_uv(Vector2(p.x, p.z) / 160.0)
		st.add_vertex(p)


static func _koy(o: Node3D, st: SurfaceTool, m: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	o.add_child(mi)


## Zemin, su, duvarlar ve kayanın üstü. 16 metrelik parçalar: ekranda olmayan çizilmez.
static func zemin(o: Node3D) -> void:
	var n: int = o.veri.R2
	var A := FileAccess.get_file_as_bytes("res://veri/tesis_alan.bin")
	var al := func(i: int, j: int) -> int: return A[j * n + i] if i >= 0 and j >= 0 and i < n and j < n else 0
	var zm := _mat(0, Color.WHITE, Color.WHITE, 0.0)
	zm.set_shader_parameter("use_tex", true)
	zm.set_shader_parameter("atlas", load("res://varliklar/tesis_zemin.png"))
	var sm := _mat(0, Color.WHITE, Color.WHITE, 0.0)
	sm.set_shader_parameter("mz_deniz", 2.0)
	var km := _mat(0, Color.WHITE, Color.WHITE, 0.0)
	km.set_shader_parameter("mz_nokta", 0.35)
	km.set_shader_parameter("mz_pencere", 1.0)
	var tm := _mat(14, Color("#5f5848"), Color("#484234"), 0.0)
	var mt := {}
	for k in BOYA:
		mt[k] = _mat(BOYA[k][0], BOYA[k][1], BOYA[k][2], BOYA[k][3])
	var oda := func(x: float, z: float) -> String:
		for k in o.veri.oda:
			var q: Array = o.veri.oda[k]
			if x > q[0] and x < q[2] and z > q[1] and z < q[3]:
				return k if BOYA.has(k) else ""
		return ""
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for bj in range(0, n, 32):
		for bi in range(0, n, 32):
			var S := {}
			var al_st := func(k: String) -> SurfaceTool:
				if not S.has(k):
					S[k] = SurfaceTool.new()
					S[k].begin(Mesh.PRIMITIVE_TRIANGLES)
					S[k].set_color(Color(0.13, 0.30, 0.30) if k == "su" else Color.WHITE)
				return S[k]
			for j in range(bj, bj + 32):
				for i in range(bi, bi + 32):
					var h: int = al.call(i, j)
					var p := Vector3(i * 0.5, 0, j * 0.5)
					if h == 0:   # kaya: yalnız odaların çevresi
						var yak := 99
						for dj in range(-8, 9, 2):
							for di in range(-8, 9, 2):
								if al.call(i + di, j + dj) > 0:
									yak = mini(yak, maxi(absi(di), absi(dj)))
						if yak > 8:
							continue
						var st: SurfaceTool = al_st.call("kaya")
						var kn: bool = al.call(i + 1, j) + al.call(i - 1, j) + al.call(i, j + 1) + al.call(i, j - 1) > 0
						st.set_color((Color(0.36, 0.38, 0.37) if kn else Color(0.135, 0.130, 0.120).lerp(Color(0.05, 0.05, 0.05), clampf((yak - 2) / 6.0, 0, 1))) * r.randf_range(0.88, 1.1))
						_yuz(st, p + Vector3(0, DUVAR, 0), Vector3(0.5, 0, 0), Vector3(0, 0, 0.5), Vector3.UP)
						continue
					if h >= 2:
						_yuz(al_st.call("su"), p + Vector3(0, DERIN, 0), Vector3(0.5, 0, 0), Vector3(0, 0, 0.5), Vector3.UP)
					else:
						_yuz(al_st.call("zemin"), p, Vector3(0.5, 0, 0), Vector3(0, 0, 0.5), Vector3.UP, true)
					var alt := DERIN if h >= 2 else 0.0
					var od: String = oda.call(p.x + 0.25, p.z + 0.25)
					for d in [[0, -1, Vector3(0, 0, 0), Vector3(0.5, 0, 0), Vector3(0, 0, 1)], [-1, 0, Vector3(0, 0, 0), Vector3(0, 0, 0.5), Vector3(1, 0, 0)], [1, 0, Vector3(0.5, 0, 0), Vector3(0, 0, 0.5), Vector3(-1, 0, 0)], [0, 1, Vector3(0, 0, 0.5), Vector3(0.5, 0, 0), Vector3(0, 0, -1)]]:
						var k: int = al.call(i + d[0], j + d[1])
						if k == 0:
							_yuz(al_st.call("d_" + od), p + d[2], d[3], Vector3(0, DUVAR, 0), d[4])
						if h >= 2 and k < 2:
							_yuz(al_st.call("tas"), p + d[2] + Vector3(0, alt, 0), d[3], Vector3(0, -alt, 0), d[4])
			for k in S:
				_koy(o, S[k], {"su": sm, "zemin": zm, "kaya": km, "tas": tm}.get(k) if not k.begins_with("d_") else mt[k.substr(2)])


func kur(oyun: Node3D) -> void:
	o = oyun
	if not Modeller.var_mi("tsKapi"):
		Modeller.glb_ekle("res://varliklar/tesis.glb")
	var gr := {}
	for y in o.veri.yer:
		if y[0] == "tsKapi":
			continue
		var t := Transform3D(Basis(Vector3.UP, y[3]), Vector3(y[1], DERIN - 0.12 if y[0] == "tsSandal" else 0.0, y[2]))
		o._gruba(gr, y[0], t, Color.WHITE)
		if Modeller.var_mi(y[0] + "L"):
			var m: MeshInstance3D = o._tek(y[0] + "L", t, Color.WHITE, 0.85)
			m.set_meta("isikli", true)
	o._gruplari_kur(gr)
	_itx = load("res://varliklar/tesis_isik.png")
	_ekranlar()
	_kapilar()
	_su_kur()


# ---------------- kapılar ----------------
## ad -> [x, z, en, dikey mi]; açılınca yana kayar
const KAPI := {"k1": [76.0, 75.0, 2, true], "k2": [84.0, 75.0, 2, true], "k3": [76.0, 59.0, 2, true], "k4": [84.0, 59.0, 2, true], "k5": [76.0, 44.0, 2, true], "k6": [84.0, 44.0, 2, true],
	"k7": [46.5, 29.0, 3, false], "makam": [103.0, 109.5, 3, true], "kontrol": [80.0, 29.0, 6, false], "arsiv": [112.5, 37.0, 3, false], "asansor": [114.0, 29.0, 6, false]}
var _kd := {}


func _kapilar() -> void:
	for k in KAPI:
		var q: Array = KAPI[k]
		var m: MeshInstance3D = o._tek("tsIc%d" % q[2], Transform3D(Basis(Vector3.UP, PI / 2.0 if q[3] else 0.0), Vector3(q[0], 0, q[1])))
		_kd[k] = m
		_kapi_engel(k, 1)
	_kd["celik"] = o._tek("tsKapi", Transform3D(Basis.IDENTITY, Vector3(80, 0, 116)), Color.WHITE, 0.0, true)
	_engel(76.5, 114.0, 83.5, 116.5, 1)


func _engel(x0: float, z0: float, x1: float, z1: float, v: int) -> void:
	for j in range(floori(z0 * 2.0), ceili(z1 * 2.0)):
		for i in range(floori(x0 * 2.0), ceili(x1 * 2.0)):
			o.engel[j * o.R2 + i] = v


func _kapi_engel(k: String, v: int) -> void:
	var q: Array = KAPI[k]
	var w: float = q[2] / 2.0
	if q[3]:
		_engel(q[0] - 1.0, q[1] - w, q[0] + 1.0, q[1] + w, v)
	else:
		_engel(q[0] - w, q[1] - 1.0, q[0] + w, q[1] + 1.0, v)


func kapi_ac(k: String, hemen := false) -> void:
	if k == "celik":
		_kd[k].queue_free()
		_kd[k] = o._tek("tsKapiA", Transform3D(Basis.IDENTITY, Vector3(80, 0, 116)), Color.WHITE, 0.0, true)
		_engel(77.0, 114.0, 83.0, 116.5, 0)
	else:
		var q: Array = KAPI[k]
		_kapi_engel(k, 0)
		var y := Vector3(0, 0, -q[2] * 0.94) if q[3] else Vector3(-q[2] * 0.94, 0, 0)
		if hemen:
			_kd[k].position += y
		else:
			create_tween().tween_property(_kd[k], "position", _kd[k].position + y, 0.9).set_trans(Tween.TRANS_SINE)
	if not hemen:
		Ses.cal("agirKapi", 1.0)


# ---------------- çalışanlar ----------------
var insanlar: Array = []


func calisanlari_kur() -> void:
	for q in o.veri.insan:
		var k: Node3D = preload("res://kodlar/karakter.gd").new()
		o.add_child(k)
		k.kur("f" if str(q[0]).ends_with("_k") else "m", "siv")
		k._yeni_yol_tak("res://varliklar/karakterler/%s.glb" % q[0])
		k.sandalye = int(q[4]) == 1
		k.yaw = q[3]
		k.position = Vector3(q[1], [0.0, 0.04][int(q[4])], q[2])
		k.poz()
		k.visible = false
		insanlar.append({"k": k, "m": q[0], "x": q[1], "z": q[2], "x0": q[1], "z0": q[2], "yaw": q[3], "ot": int(q[4]), "gez": float(q[5]), "ad": q[6], "hx": q[1], "hz": q[2], "bek": randf() * 4.0, "bak": 0.0})


func kisi(ad: String) -> Dictionary:
	for q in insanlar:
		if q.ad == ad:
			return q
	return {}


func calisanlari_gonder() -> void:
	for q in insanlar:
		q.k.queue_free()
	insanlar.clear()


func _kursu(x: float, z: float) -> float:
	return 0.36 if absf(x - 43.0) < 3.4 and absf(z - 121.4) < 1.8 else 0.0


## Gezenler yakınındaki boş noktalara yürür; yaklaşan oyuncuya dönüp bakarlar. Uzaktakiler çizilmez.
func calisan_kare(dt: float) -> void:
	for q in insanlar:
		var k: Node3D = q.k
		var d := Vector2(q.x - o.px, q.z - o.pz).length()
		var g := d < 17.0
		if k.visible != g:
			k.visible = g
		if not g:
			continue
		k.move = 0.0
		var hy: float = q.yaw
		var u := Vector2(q.hx - q.x, q.hz - q.z)
		if q.ot == 0 and u.length() > 0.15 and q.bak <= 0.0:
			var h := u.normalized() * float(q.get("hiz", 1.15)) * dt
			if o.bos_mu(q.x + h.x, q.z + h.y, 0.25) or q.has("serbest"):
				q.x += h.x
				q.z += h.y
				k.walk += dt * 6.5
				k.move = 0.7
				hy = atan2(u.x, u.y)
				q["yaw1"] = hy
			else:
				q.hx = q.x
				q.hz = q.z
		elif q.gez > 0.0:
			hy = q.get("yaw1", q.yaw)
			q.bek -= dt
			if q.bek <= 0.0:
				q.bek = randf_range(2.0, 6.0)
				for i in 8:
					var x: float = q.x0 + randf_range(-q.gez, q.gez)
					var z: float = q.z0 + randf_range(-q.gez, q.gez)
					if o.bos_mu(x, z, 0.35) and gorur(q.x, q.z, x, z):
						q.hx = x
						q.hz = z
						break
		q.bak = maxf(0.0, q.bak - dt)
		if q.ot == 0 and (q.bak > 0.0 or d < 1.7):
			hy = atan2(o.px - q.x, o.pz - q.z)
		k.yaw = lerp_angle(k.yaw, hy, 1.0 - exp(-dt * 7.0))
		k.position = Vector3(q.x, [0.0, 0.04][q.ot] + _kursu(q.x, q.z), q.z)
		k.poz()


## İki nokta arasında duvar ya da kapalı kapı yok mu
func gorur(x0: float, z0: float, x1: float, z1: float) -> bool:
	var n := ceili(Vector2(x1 - x0, z1 - z0).length() * 2.0)
	for i in range(1, n):
		var t := float(i) / n
		var ix := floori(lerpf(x0, x1, t) * 2.0)
		var iz := floori(lerpf(z0, z1, t) * 2.0)
		if _alan[iz * o.R2 + ix] == 0:
			return false
		for k in KAPI:
			var q: Array = KAPI[k]
			if absf(ix * 0.5 - q[0]) < (1.0 if q[3] else q[2] / 2.0) and absf(iz * 0.5 - q[1]) < (q[2] / 2.0 if q[3] else 1.0) and o.engel[iz * o.R2 + ix] != 0:
				return false
	return true


# ---------------- tasfiye: deniz içeri ----------------
var _alan: PackedByteArray
var _suy: PackedByteArray
var _halka: Array = []   # [uzaklık, düğüm]
var su_r := -1.0         # suyun ulaştığı uzaklık (metre)


func _su_kur() -> void:
	_alan = FileAccess.get_file_as_bytes("res://veri/tesis_alan.bin")
	_suy = FileAccess.get_file_as_bytes("res://veri/tesis_su.bin")


func su_baslat() -> void:
	if not _halka.is_empty():
		return
	su_r = 0.0
	var n: int = o.R2
	var S := {}
	for j in n:
		for i in n:
			var u: int = _suy[j * n + i]
			if u == 255:
				continue
			var k := Vector3i(u / 2, i / 48, j / 48)
			if not S.has(k):
				S[k] = SurfaceTool.new()
				S[k].begin(Mesh.PRIMITIVE_TRIANGLES)
				S[k].set_color(Color(0.10, 0.27, 0.33))
			_yuz(S[k], Vector3(i * 0.5, 0.13, j * 0.5), Vector3(0.5, 0, 0), Vector3(0, 0, 0.5), Vector3.UP)
	var m := _mat(0, Color.WHITE, Color.WHITE, 0.0)
	m.set_shader_parameter("mz_deniz", 1.0)
	for k in S:
		var mi := MeshInstance3D.new()
		mi.mesh = S[k].commit()
		mi.material_override = m
		mi.visible = false
		o.add_child(mi)
		_halka.append([k.x * 4.0, mi])


func su_kare(r: float) -> void:
	su_r = r
	for h in _halka:
		if not h[1].visible and h[0] < r:
			h[1].visible = true


func suda(x: float, z: float) -> bool:
	if su_r < 0.0:
		return false
	var u: int = _suy[clampi(floori(z * 2.0), 0, o.R2 - 1) * o.R2 + clampi(floori(x * 2.0), 0, o.R2 - 1)]
	return u != 255 and u * 2.0 < su_r


## İzleme odasının eğik ekran duvarı: oyunun bütün bölgeleri (varliklar/tesis_kamera.png, 6x2)
func _ekranlar() -> void:
	var x0: float = o.veri.ekran[0]
	var x1: float = o.veri.ekran[2]
	var alt := Vector3(0, 0.75, o.veri.ekran[1])
	var egim := Vector3(0, 2.55, -2.75)
	var n := Vector3(0, 2.75, 2.55).normalized()
	var g := (x1 - x0) / 6.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(Color.WHITE)
	for i in 12:
		var a := alt + egim * (0.52 if i < 6 else 0.02) + Vector3(x0 + g * (i % 6) + 0.08, 0, 0) + n * 0.03
		var u := Vector3(g - 0.16, 0, 0)
		var v := egim * 0.46
		st.set_normal(n)
		for q in [Vector2(0, 0), Vector2(0, 1), Vector2(1, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
			st.set_uv(Vector2((i % 6 + q.x) / 6.0, (float(i / 6) + 1.0 - q.y) / 2.0))
			st.add_vertex(a + u * q.x + v * q.y)
	var m := _mat(0, Color.WHITE, Color.WHITE, 0.0)
	m.set_shader_parameter("use_tex", true)
	m.set_shader_parameter("atlas", load("res://varliklar/tesis_kamera.png"))
	m.set_shader_parameter("emit", 0.92)
	_koy(o, st, m)
	var ks := SurfaceTool.new()
	ks.begin(Mesh.PRIMITIVE_TRIANGLES)
	ks.set_color(Color("#23292d"))
	var bx := Vector3(x0 - 0.2, 0, 0)
	var en := Vector3(x1 - x0 + 0.4, 0, 0)
	_yuz(ks, bx + alt, en, egim, n)
	_yuz(ks, bx + Vector3(0, 0, alt.z), en, Vector3(0, alt.y, 0), Vector3(0, 0, 1))
	for x in [bx, bx + en]:
		for j in 6:
			var y0 := alt.y + egim.y * j / 6.0
			_yuz(ks, x + Vector3(0, 0, alt.z + egim.z * (j + 1) / 6.0), Vector3(0, 0, -egim.z / 6.0), Vector3(0, y0, 0), Vector3(-1 if x == bx else 1, 0, 0))
	var km := _mat(0, Color.WHITE, Color.WHITE, 0.0)
	km.set_shader_parameter("mz_nokta", 0.2)
	_koy(o, ks, km)


var _itx: Texture2D
var _itx2: Texture2D
var karanlik := false    # elektrik kesildi: alarm lambaları ve gaz fenerleri
var _t := 0.0


func isik(dt: float) -> void:
	_t += dt
	if karanlik and _itx2 == null:
		_itx2 = load("res://varliklar/tesis_isik2.png")
	RenderingServer.global_shader_parameter_set("mz_lambT", _itx2 if karanlik else _itx)
	RenderingServer.global_shader_parameter_set("mz_lambN", float(o.veri.N))
	RenderingServer.global_shader_parameter_set("mz_lamb", Vector4(1.0 + 0.06 * sin(_t * 9.0), 1.0, 1.0, 1.0))
	var a := (0.35 + 0.65 * maxf(0.0, sin(_t * 4.2))) if karanlik else 0.45
	RenderingServer.global_shader_parameter_set("mz_alrm", Vector4(1.35, 0.16, 0.10, 1.0) * a)
	RenderingServer.global_shader_parameter_set("mz_sun", Vector3(0.10, 0.12, 0.13) * (0.5 if karanlik else 1.0))
	RenderingServer.global_shader_parameter_set("mz_amb", Vector3(0.20, 0.20, 0.25) if karanlik else Vector3(0.36, 0.40, 0.42))
	RenderingServer.global_shader_parameter_set("mz_hava", Vector4.ZERO)
	RenderingServer.global_shader_parameter_set("mz_golge", Vector4(0, 0, 0, 1))
	RenderingServer.global_shader_parameter_set("mz_fog_near", 26.0)
	RenderingServer.global_shader_parameter_set("mz_fog_far", 48.0)
	RenderingServer.global_shader_parameter_set("mz_fog_color", Vector3(0.02, 0.024, 0.028))
	o.ortam.background_color = Color(0.02, 0.024, 0.028)


## Görevlere açılan uçlar (tesis_gorev.gd)
var g: Node


func gorev() -> Dictionary: return g.gorev() if g != null else {}
func gece() -> float: return 0.8 if karanlik else 0.0
func hiz_carpani() -> float: return 0.72 if suda(o.px, o.pz) else 1.0
func yuz(ad: String) -> String: return g.YUZ.get(ad, "") if g != null else ""


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("mz_alrm", Vector4.ZERO)
	RenderingServer.global_shader_parameter_set("mz_lamb", Vector4.ZERO)
