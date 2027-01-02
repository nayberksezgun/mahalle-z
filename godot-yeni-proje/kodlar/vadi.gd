extends Node3D
## Sessiz Vadi: şelalenin köpüğü, nehrin üstündeki sabah pusu; eski kayıttaki yapıların yeni haritaya taşınması.
const SEL := Vector2(120.0, 14.6)
var o: Node3D
var _kopuk: Array = []
var _pus: Array = []
var _pm: StandardMaterial3D
var _t := 0.0


func kur(oyun: Node3D) -> void:
	o = oyun
	var ara := preload("res://kodlar/ara_sokak.gd").new()
	add_child(ara)
	ara.kur(o)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var kup := BoxMesh.new()
	kup.size = Vector3.ONE * 0.22
	var dg: bool = Oturum.ayar.get("dg", false)
	# dökülen su
	var a := _parca(26 if dg else 60, 1.15, kup, mat, [Color(0.90, 0.97, 1.0, 0.95), Color(0.80, 0.93, 0.97, 0.9)], [0.0, 1.0])
	a.position = Vector3(SEL.x, 7.3, SEL.y - 0.1)
	a.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	a.emission_box_extents = Vector3(2.6, 0.1, 0.12)
	a.direction = Vector3(0, -1, 0.12)
	a.spread = 4.0
	a.initial_velocity_min = 1.4
	a.initial_velocity_max = 2.4
	a.gravity = Vector3(0, -8.0, 0)
	# dipte sıçrayan köpük
	var b := _parca(16 if dg else 44, 0.9, kup, mat, [Color(1, 1, 1, 0.95), Color(0.85, 0.95, 0.98, 0.0)], [0.0, 1.0])
	b.position = Vector3(SEL.x, 0.2, SEL.y + 0.9)
	b.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	b.emission_box_extents = Vector3(3.0, 0.1, 0.7)
	b.direction = Vector3(0, 1, 0.5)
	b.spread = 38.0
	b.initial_velocity_min = 1.6
	b.initial_velocity_max = 3.4
	b.gravity = Vector3(0, -6.0, 0)
	_kopuk = [a, b]
	# pus: nehir boyunca alçakta süzülen ince örtüler
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 0.75), Color(1, 1, 1, 0.38), Color(1, 1, 1, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 32
	gt.height = 32
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	_pm = StandardMaterial3D.new()
	_pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_pm.albedo_texture = gt
	_pm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_pm.albedo_color = Color(0.80, 0.85, 0.86, 0.0)
	_pm.disable_fog = true
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://veri/sessiz_vadi_nehir.json"))
	var sam: Array = d.riv[0].sam
	var adim := 14 if dg else 8
	for i in range(4, sam.size(), adim):
		var q: Array = sam[i]
		if q[0] < -4.0:
			break
		for k in (1 if dg else 2):
			var pl := PlaneMesh.new()
			pl.size = Vector2(17.0 + (i * 7) % 6, 10.0 + (i * 5) % 4)
			pl.material = _pm
			var mi := MeshInstance3D.new()
			mi.mesh = pl
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.position = Vector3(q[0] + (k * 2 - 1) * 4.5, 1.2 + k * 0.7 + (i % 3) * 0.2, q[1] + (k * 2 - 1) * 4.0)
			mi.set_meta("x0", mi.position.x)
			add_child(mi)
			_pus.append(mi)


func _parca(adet: int, omur: float, kup: Mesh, mat: Material, renk: Array, yer: Array) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = adet
	p.lifetime = omur
	p.preprocess = omur
	p.mesh = kup
	p.material_override = mat
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var g := Gradient.new()
	g.colors = PackedColorArray(renk)
	g.offsets = PackedFloat32Array(yer)
	p.color_ramp = g
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.5
	add_child(p)
	return p


## Sabah pusunun gücü: gün doğarken iner, güneş yükselince dağılır
static func pus(t: float) -> float:
	return smoothstep(0.0, 0.02, t) * (1.0 - smoothstep(0.10, 0.19, t))


func _process(dt: float) -> void:
	if o == null:
		return
	_t += dt
	var yakin: bool = Vector2(o.px - SEL.x, o.pz - SEL.y).length() < 32.0
	for k in _kopuk:
		k.visible = yakin
		k.emitting = yakin
	var p := pus(o.tod)
	_pm.albedo_color.a = 0.34 * p
	for m in _pus:
		var gor: bool = p > 0.01 and absf(m.position.x - o.px) < 24.0 and absf(m.position.z - o.pz) < 28.0
		m.visible = gor
		if gor:
			m.position.x = float(m.get_meta("x0")) + sin(_t * 0.12 + m.position.z) * 3.0


# ---------------- eski kayıt ----------------
## Harita yeniden çizildi: yapılar yerinde durabiliyorsa kalır, durmuyorsa öbek hâlinde en yakın boş yere taşınır.
static func goc(o: Node3D, eski: Dictionary, burada: bool) -> Dictionary:
	var rb := eski.duplicate(true)
	rb.erase("dugum")
	rb.erase("alinan")
	var n: int = o.R2
	var rv := FileAccess.get_file_as_bytes("res://veri/sessiz_vadi_nehir.bin")
	var sert := PackedByteArray(o.engel)   # ağaçsız engel
	for d in o.dugumler:
		for j in range(maxi(0, floori((d.z - 0.35) * 2)), mini(n, ceili((d.z + 0.35) * 2))):
			for i in range(maxi(0, floori((d.x - 0.35) * 2)), mini(n, ceili((d.x + 0.35) * 2))):
				sert[j * n + i] = 0
	var bos := func(i: int, j: int) -> bool:
		return i > 5 and j > 5 and i < n - 5 and j < n - 5 and sert[j * n + i] == 0 and rv[j * n + i] == 0
	var nokta := func(x: float, z: float) -> Vector2:
		for h in 90:
			for a in (1 if h == 0 else 24):
				var p := Vector2(x, z) + Vector2.from_angle(a * TAU / 24.0) * h * 0.5
				if bos.call(floori(p.x * 2.0), floori(p.y * 2.0)) and o.bos_mu(p.x, p.y, 0.3) and o._acik_alan(p.x, p.y):
					return p
		return Vector2(o.veri.start.x, o.veri.start.z)
	var L: Array = rb.get("insa", []).filter(func(y): return str(y[0]) != "_tavuk" and not (y.size() > 6 and bool(y[6])))
	var ob: Array = []   # öbekler
	for y in L:
		var ait: Array = ob.filter(func(q): return q.any(func(w): return Vector2(float(w[1]) - float(y[1]), float(w[2]) - float(y[2])).length() < 6.0))
		var yeni := [y]
		for q in ait:
			yeni += q
			ob.erase(q)
		ob.append(yeni)
	var ev = o._bayrak.get("ev")
	for k in o.veri.kapi.values() + o.bina_yon.liste.map(func(b): return [0, 0, b.ex, b.ez]) + o.npc_yon.liste.map(func(b): return [0, 0, b.x, b.z]) + o.yagma_yon.liste.map(func(b): return [0, 0, b.x, b.z]):
		for j in range(floori((float(k[3]) - 1.3) * 2), ceili((float(k[3]) + 1.8) * 2)):   # kapı, kişi ve sandık önleri açık kalsın
			for i in range(floori((float(k[2]) - 1.4) * 2), ceili((float(k[2]) + 1.4) * 2)):
				if i >= 0 and j >= 0 and i < n and j < n:
					sert[j * n + i] = 1
	for q in ob:
		var H := {}
		var bh := 0
		for t in rb.insa:
			if str(t[0]) == "_tavuk" and t.size() > 2:
				bh = int(t[2])
		for y in q:
			if o.insa_yon.YAPILAR.has(y[0]):
				for c in o.insa_yon._kapsam(y[0], float(y[1]), float(y[2]), float(y[3]), bh if y[0] == "garden" else (clampi(int(y[4]), 0, 2) if y[0] == "home" else 0)):
					H[c] = 1
		var kay := Vector2i.ZERO
		var bul := false
		for h in range(0, 90):
			for a in (1 if h == 0 else 32):
				var v := Vector2i((Vector2.from_angle(a * TAU / 32.0) * h).round())
				if H.keys().all(func(c): return bos.call(c.x + v.x, c.y + v.y)):
					var m := Vector2(float(q[0][1]) + v.x * 0.5, float(q[0][2]) + v.y * 0.5)
					if h == 0 or (H.keys().all(func(c): return GORUNUM_.tur("sessiz_vadi", n / 2, (c.x + v.x) * 0.5, (c.y + v.y) * 0.5) in [0, 3]) and (m.y > 88.0) == (float(q[0][2]) > 93.0) and o._acik_alan(m.x, m.y)):
						kay = v
						bul = true
						break
			if bul:
				break
		if kay != Vector2i.ZERO:
			for y in q:
				if str(y[0]) == "home" and ev is Dictionary and str(ev.get("b", "")) == "sessiz_vadi" and Vector2(float(ev.x) - float(y[1]), float(ev.z) - float(y[2])).length() < 1.5:
					ev["x"] = float(ev.x) + kay.x * 0.5
					ev["z"] = float(ev.z) + kay.y * 0.5
				y[1] = float(y[1]) + kay.x * 0.5
				y[2] = float(y[2]) + kay.y * 0.5
	for b in rb.get("birakilan", []):
		var p: Vector2 = nokta.call(float(b[1]), float(b[2]))
		b[1] = p.x
		b[2] = p.y
	var ol = o._bayrak.get("olum")
	if ol is Dictionary and str(ol.get("b", "")) == "sessiz_vadi":
		var p2: Vector2 = nokta.call(float(ol.x), float(ol.z))
		ol["x"] = p2.x
		ol["z"] = p2.y
		ol["ax"] = p2.x
		ol["az"] = p2.y
	if burada and not o.ic:
		var suda: bool = rv[clampi(floori(o.pz * 2.0), 0, n - 1) * n + clampi(floori(o.px * 2.0), 0, n - 1)] == 1 and absf(o.px - 39.0) > 1.5
		if suda or not o.bos_mu(o.px, o.pz, 0.3) or not o._acik_alan(o.px, o.pz):
			var kuzey: bool = o._bayrak.has("brg") and o.pz < 92.0
			var p3: Vector2 = nokta.call(38.6, 77.0) if kuzey else (Vector2(o.veri.start.x, o.veri.start.z) if o.pz < 97.0 or o.pz > 133.0 else nokta.call(o.px, maxf(o.pz, 101.5)))
			o.px = p3.x
			o.pz = p3.y
			o.cam_x = o.px
			o.cam_z = o.pz
	return rb


const GORUNUM_ := preload("res://kodlar/gorunum.gd")
