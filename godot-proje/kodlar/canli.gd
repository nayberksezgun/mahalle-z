extends Node
## Yaşayan dünya: kan lekeleri, kargalar ve kuş sürüleri, uçuşan kâğıt/yaprak, yanık araç dumanı,
## ateş böcekleri, soğukta nefes, su sıçraması, uzaktan sesler, hasar kızarması.
const EFEKT := preload("res://kodlar/efekt.gd")
const ATMOS := preload("res://kodlar/atmosfer.gd")
const LEKE := 64

var o: Node3D
var _lk: MultiMesh
var _lk_i := 0
var _lk_y: Array = []       # yaş (sn), -1 boş
var _lk_d: Array = []       # özel veri
var _lk_t := 0.0
var _vig: TextureRect
var _ucus: CPUParticles3D
var _bocek: CPUParticles3D
var _duman: CPUParticles3D
var _duman_t := 0.0
var _nefes_t := 2.0
var _su_t := 0.0
var _ses_t := 40.0
var _damla_t := 0.0
var _suru_t := 14.0
var _karga_t := 5.0
var kargalar: Array = []
var suru: Array = []
var _acik := false
var _ucus_y := 0.65
var _kuru := true       # yağmurda durur (kül durmaz)


func kur(oyun: Node3D) -> void:
	o = oyun
	_acik = not Oturum.kapali(o.bolge)
	# lekeler
	var pm := PlaneMesh.new()
	pm.size = Vector2(1, 1)
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaderlar/leke.gdshader")
	m.render_priority = -1
	pm.material = m
	_lk = MultiMesh.new()
	_lk.transform_format = MultiMesh.TRANSFORM_3D
	_lk.use_custom_data = true
	_lk.mesh = pm
	_lk.instance_count = LEKE
	for i in LEKE:
		_lk.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(0, -50, 0)))
		_lk_y.append(-1.0)
		_lk_d.append(Color(0, 0, 0, 0))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _lk
	mi.custom_aabb = AABB(Vector3(-300, -2, -300), Vector3(900, 4, 900))
	o.add_child(mi)
	# hasar kızarması
	var gr := Gradient.new()
	gr.colors = PackedColorArray([Color(0.6, 0.02, 0.02, 0.0), Color(0.6, 0.02, 0.02, 0.0), Color(0.5, 0.01, 0.01, 1.0)])
	gr.offsets = PackedFloat32Array([0.0, 0.42, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.12, 0.5)
	gt.width = 96
	gt.height = 96
	_vig = TextureRect.new()
	_vig.texture = gt
	_vig.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vig.stretch_mode = TextureRect.STRETCH_SCALE
	_vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vig.modulate.a = 0.0
	o.hud.kok.add_child(_vig)
	o.hud.kok.move_child(_vig, 0)
	if not _acik:
		return
	var ps: Array = ATMOS.al(o.bolge).p
	var u: Array = ATMOS.UCUS[ps[0]]
	_ucus = _parcacik(int(ps[1]), u[2], u[0], u[1])
	_ucus.preprocess = 4.0
	_ucus.emission_box_extents = Vector3(8.5, u[9], 11)
	_ucus.direction = u[3]
	_ucus.spread = u[4]
	_ucus.initial_velocity_min = u[5]
	_ucus.initial_velocity_max = u[6]
	_ucus.gravity = Vector3(0, u[7], 0)
	_ucus.particle_flag_rotate_y = true
	_ucus.angle_max = 360.0
	_ucus_y = u[8]
	_kuru = ps[0] in ["kagit", "yaprak", "toz", "polen"]
	_bocek = _parcacik(10, 5.0, Vector3(0.05, 0.05, 0.05), Color(0.85, 1.0, 0.35), 1.0)
	_bocek.emission_box_extents = Vector3(9, 0.6, 9)
	_bocek.spread = 180.0
	_bocek.initial_velocity_min = 0.1
	_bocek.initial_velocity_max = 0.4
	_duman = _parcacik(12, 4.2, Vector3(0.24, 0.24, 0.24), Color(0.16, 0.155, 0.15), 0.0, 0.5)
	_duman.emission_box_extents = Vector3(0.35, 0.05, 0.35)
	_duman.direction = Vector3(0.28, 1, 0.05)
	_duman.spread = 9.0
	_duman.initial_velocity_min = 0.55
	_duman.initial_velocity_max = 0.95
	var cv := Curve.new()
	cv.max_value = 3.0
	cv.add_point(Vector2(0, 0.35))
	cv.add_point(Vector2(0.6, 1.7))
	cv.add_point(Vector2(1, 0.0))
	_duman.scale_amount_curve = cv


func _parcacik(adet: int, omur: float, boy: Vector3, renk: Color, emit := 0.0, saydam := 1.0) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = adet
	p.lifetime = omur
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.2
	var bm := BoxMesh.new()
	bm.size = boy
	if saydam < 1.0:
		var sm := StandardMaterial3D.new()
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.albedo_color = Color(renk.r, renk.g, renk.b, saydam)
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bm.material = sm
	else:
		bm.material = Modeller.mat(false, false, renk, emit)
	p.mesh = bm
	p.emitting = false
	o.add_child(p)
	return p


## Yere kan lekesi bırakır
func leke(x: float, z: float, r: float, insan := false) -> void:
	if o.suda_mi(x, z):
		return
	var i := _lk_i
	_lk_i = (_lk_i + 1) % (24 if Oturum.ayar.get("dg", false) else LEKE)
	_lk_y[i] = 0.0
	_lk_d[i] = Color(1.0 if insan else 0.0, r, randf(), 1.0)
	_lk.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(r * 2.1, 1, r * 2.1)), Vector3(x, 0.012 + 0.0001 * i, z)))
	_lk.set_instance_custom_data(i, _lk_d[i])


# ---------------- kuşlar ----------------
func _kus(s: float) -> Dictionary:
	var k := Node3D.new()
	var kara := Modeller.mat(false, false, Color(0.13, 0.13, 0.16))
	var ek := func(ata: Node3D, b: Vector3, p: Vector3, mt: Material) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = b
		bm.material = mt
		mi.mesh = bm
		mi.position = p
		mi.material_overlay = Modeller.golge_mat()
		ata.add_child(mi)
	ek.call(k, Vector3(0.13, 0.12, 0.30), Vector3(0, 0.15, 0), kara)
	ek.call(k, Vector3(0.10, 0.10, 0.11), Vector3(0, 0.23, 0.17), kara)
	ek.call(k, Vector3(0.03, 0.03, 0.08), Vector3(0, 0.22, 0.26), Modeller.mat(false, false, Color(0.45, 0.40, 0.30)))
	ek.call(k, Vector3(0.09, 0.03, 0.14), Vector3(0, 0.14, -0.21), kara)
	var kan: Array = []
	for y in [-1, 1]:
		var n := Node3D.new()
		n.position = Vector3(0.06 * y, 0.19, 0.02)
		ek.call(n, Vector3(0.15, 0.03, 0.17), Vector3(0.075 * y, 0, 0.01), kara)
		ek.call(n, Vector3(0.13, 0.022, 0.12), Vector3(0.21 * y, 0, -0.03), kara)
		ek.call(n, Vector3(0.09, 0.018, 0.07), Vector3(0.31 * y, 0, -0.06), kara)
		k.add_child(n)
		kan.append(n)
	k.scale = Vector3.ONE * s
	o.add_child(k)
	return {"n": k, "kan": kan, "f": randf() * 6.0, "v": Vector3.ZERO, "uc": false, "t": randf() * 3.0}


func _kanat(b: Dictionary, a: float) -> void:
	b.kan[0].rotation.z = a
	b.kan[1].rotation.z = -a


func _kuslar(dt: float, tt: float) -> void:
	var gunduz: bool = o._gece() < 0.3
	# sürü: yüksekten geçer, gölgesi yerde kayar
	_suru_t -= dt
	if _suru_t <= 0.0:
		_suru_t = 35.0 + randf() * 50.0
		if gunduz and suru.is_empty() and not o.ic and o.hava_yon.yagis < 0.5:
			var y := 1.0 if randf() < 0.5 else -1.0
			for i in 5 + randi() % 3:
				var b := _kus(1.05)
				var sira := float((i + 1) / 2)
				b.v = Vector3(y * 5.6, 0, -1.1)
				b.n.position = Vector3(o.px - y * (15.0 + sira * 1.0), 6.0 + randf() * 0.4, o.pz - 1.0 + (sira if i % 2 == 0 else -sira) * 0.85)
				b.n.rotation.y = atan2(b.v.x, b.v.z)
				suru.append(b)
			Ses.cal("birds", 0.6)
	for b in suru.duplicate():
		b.n.position += b.v * dt
		_kanat(b, 0.15 + 0.6 * sin(tt * 9.0 + b.f) if sin(tt * 0.9 + b.f * 0.3) > -0.4 else 0.12)
		if absf(b.n.position.x - o.px) > 22.0:
			b.n.queue_free()
			suru.erase(b)
	# kargalar: yerde yem arar, yaklaşınca havalanır
	_karga_t -= dt
	if _karga_t <= 0.0:
		_karga_t = 18.0 + randf() * 22.0
		if gunduz and kargalar.is_empty() and not o.ic and o.bolge != "tesis" and o.hava_yon.yagis < 0.5:
			for dene in 10:
				var a := randf() * TAU
				var x: float = o.px + cos(a) * 14.5
				var z: float = o.pz + sin(a) * 15.5
				if o.bos_mu(x, z, 1.2) and not o.suda_mi(x, z):
					for i in 2 + randi() % 3:
						var b := _kus(0.95)
						b.n.position = Vector3(x + randf_range(-1, 1), 0, z + randf_range(-1, 1))
						b.n.rotation.y = randf() * TAU
						kargalar.append(b)
					break
	var korku := 7.0 if o.gurultu_t > 0.0 else (5.2 if o.kosuyor else (2.2 if o.egiliyor else 3.8))
	for b in kargalar.duplicate():
		var p: Vector3 = b.n.position
		var d := Vector2(p.x - o.px, p.z - o.pz).length()
		if not b.uc:
			b.t -= dt
			b.n.rotation.x = maxf(0.0, sin(tt * 5.0 + b.f)) * 0.7 if fmod(tt + b.f, 4.0) < 1.6 else 0.0   # gagalama
			_kanat(b, -1.35)
			if b.t <= 0.0:   # küçük sıçrama
				b.t = 1.5 + randf() * 3.0
				b.n.rotation.y += randf_range(-0.9, 0.9)
				b.n.position += Vector3(sin(b.n.rotation.y), 0, cos(b.n.rotation.y)) * 0.18
			if d < korku:
				for c in kargalar:   # biri kalkınca hepsi kalkar
					if not c.uc:
						c.uc = true
						var y := Vector2(c.n.position.x - o.px, c.n.position.z - o.pz).normalized().rotated(randf_range(-0.7, 0.7))
						c.v = Vector3(y.x * 4.2, 2.6 + randf() * 1.2, y.y * 4.2)
						c.n.rotation = Vector3(-0.25, atan2(y.x, y.y), 0)
				Ses.cal("birds", 0.8, 0.72)
		else:
			b.n.position += b.v * dt
			_kanat(b, 0.9 * sin(tt * 26.0 + b.f))
		if d > 24.0 or b.n.position.y > 11.0:
			b.n.queue_free()
			kargalar.erase(b)


func kare(dt: float) -> void:
	var tt := Time.get_ticks_msec() / 1000.0
	# lekeler solar; yağmur daha çabuk yıkar
	_lk_t += dt
	if _lk_t > 1.0:
		var gec := _lk_t * (3.5 if o.hava_yon.yagis > 0.5 and not o.ic else 1.0)
		_lk_t = 0.0
		for i in LEKE:
			if _lk_y[i] < 0.0:
				continue
			_lk_y[i] += gec
			var k := clampf((150.0 - _lk_y[i]) / 40.0, 0.0, 1.0)
			_lk_d[i].a = k
			_lk.set_instance_custom_data(i, _lk_d[i])
			if k <= 0.0:
				_lk_y[i] = -1.0
	# ekran kenarı
	var oran: float = o.can / o.can_max()
	var kz := clampf(o.hasar_t / 0.3, 0.0, 1.0) * 0.75
	if oran < 0.3 and not o.olu:
		kz = maxf(kz, (0.3 - oran) / 0.3 * (0.75 + 0.2 * sin(tt * 5.0)))
	if o.kanama > 0.0:
		kz = maxf(kz, 0.20 + 0.10 * sin(tt * 3.0))
	_vig.modulate.a = move_toward(_vig.modulate.a, kz, dt * (6.0 if kz > _vig.modulate.a else 1.8))
	_vig.visible = _vig.modulate.a > 0.01
	# yaralıyken yere damlayan kan
	_damla_t -= dt
	if _damla_t <= 0.0 and (o.kanama > 0.0 or oran < 0.25) and not o.olu:
		_damla_t = 0.55 if o.mv > 0.1 else 1.8
		leke(o.px + randf_range(-0.15, 0.15), o.pz + randf_range(-0.15, 0.15), 0.12 + randf() * 0.08, true)
	if not _acik:
		return
	var dis: bool = not o.ic
	var dusuk: bool = Oturum.ayar.get("dg", false)
	var gece: float = o._gece()
	var yag: float = o.hava_yon.yagis
	_ucus.emitting = dis and not dusuk and (yag < 0.3 or not _kuru)
	_ucus.position = Vector3(o.px - 4.0, _ucus_y, o.pz - 1.0)
	_bocek.emitting = dis and not dusuk and gece > 0.6 and yag < 0.3 and o.veri.fires.size() <= 12
	_bocek.position = Vector3(o.px, 0.9, o.pz - 1.0)
	# yanık araçtan tüten duman
	_duman_t -= dt
	if _duman_t <= 0.0:
		_duman_t = 0.7
		var en := 15.0
		var yer = null
		if o.susler_yon != null and dis:
			for a in o.susler_yon.yanik:
				var d := Vector2(a.x - o.px, a.y - o.pz).length()
				if d < en:
					en = d
					yer = a
		_duman.emitting = yer != null and not dusuk
		if yer != null:
			_duman.position = Vector3(yer.x, 1.05, yer.y)
	# soğukta nefes
	_nefes_t -= dt
	if _nefes_t <= 0.0:
		_nefes_t = 1.5 if o.kosuyor else 2.7
		if dis and (gece > 0.5 or yag > 0.5) and not o.olu and o.heli_sahne == null:
			EFEKT.patla(o, o.px + o.fx * 0.32, o.pz + o.fz * 0.32, Color(0.85, 0.9, 0.95, 0.22), 3, 1.25, 0.35, 0.07, 0.9, -0.25)
	# ıslak zeminde ayak sıçraması
	_su_t -= dt
	if _su_t <= 0.0 and dis and o.hava_yon.zemin_islak > 0.5 and o.mv > 0.2 and not o.egiliyor:
		_su_t = 0.2 if o.kosuyor else 0.34
		EFEKT.patla(o, o.px, o.pz, Color(0.72, 0.80, 0.88, 0.55), 4 if o.kosuyor else 2, 0.05, 1.3, 0.04, 0.28, 9.0)
	# uzaktan gelen sesler
	_ses_t -= dt
	if _ses_t <= 0.0 and dis:
		_ses_t = 45.0 + randf() * 60.0
		if gece > 0.5:
			match randi() % 4:
				0: Ses.cal("bark", 0.10, 0.9)
				1: Ses.cal("shot", 0.07, 0.8)
				2: Ses.zombi_ses("n", 0.10)
				3: Ses.zombi_ses("g", 0.12)
		else:
			Ses.cal(["creak", "bmetal", "shot"][randi() % 3], 0.07, 0.85)
	_kuslar(dt, tt)
