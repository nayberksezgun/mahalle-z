extends Node3D
## Yeni oyun açılışı: 3B voxel helikopter gelir, oyuncu halatla iner, helikopter kalkıp gider.
## Modeller varliklar/heli/heli_N.glb (govde, rotorN, kuyruk), sesler varliklar/ses/heli_N.wav
const TUR := 5          # hangi helikopter (1-5)
const SURE := 9.0
const OLCEK := 0.8
const INIS0 := 2.5      # halattan iniş başı
const INIS1 := 4.1      # ayak yere değer
const LOKMA := 0.09     # halat lokmasının boyu
const LOKMA_N := 60
const HALAT_Z := -0.30  # halat göğsün önünde
const HIZ := [[21.0, 34.0], [26.0, 40.0], [23.0, 38.0], [29.0, 44.0], [18.5, 30.0]]
var o: Node3D
var tur := TUR
var _t := 0.0
var _n: Node3D
var _rot: Array = []
var _disk: Array = []
var _kuyruk: Node3D
var _golge: MeshInstance3D
var _halat: MultiMeshInstance3D
var _isik: Array = []
var _toz: CPUParticles3D
var _ses: AudioStreamPlayer
var _hx := 0.0
var _hz := 0.0


func kur(oyun: Node3D) -> void:
	o = oyun
	process_mode = Node.PROCESS_MODE_PAUSABLE
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--heli="):
			tur = clampi(int(a.get_slice("=", 1)), 1, 5)
	_hx = o.px
	_hz = o.pz
	o.add_child(self)
	_n = (load("res://varliklar/heli/heli_%d.glb" % tur) as PackedScene).instantiate()
	add_child(_n)
	_n.scale = Vector3.ONE * OLCEK
	for c in _n.get_children():
		if not c is MeshInstance3D:
			continue
		Modeller.boya(c, false, Color(1.25, 1.2, 1.12), 0.3)   # gecede de seçilsin
		if c.name.begins_with("rotor"):
			_rot.append(c)
			var ab: AABB = c.mesh.get_aabb()
			_disk.append(_daire(maxf(ab.size.x, ab.size.z) * 0.5, 0.13, c.position + Vector3(0, 0.12, 0), _n))
		elif c.name == "kuyruk":
			_kuyruk = c
	_golge = _daire(1.7, 0.26, Vector3.ZERO, self)
	_halat = MultiMeshInstance3D.new()   # örgü halat: burulmuş kısa lokmalar
	var mm0 := MultiMesh.new()
	mm0.transform_format = MultiMesh.TRANSFORM_3D
	mm0.use_colors = true
	var b := BoxMesh.new()
	b.size = Vector3(0.10, LOKMA * 1.25, 0.075)
	mm0.mesh = b
	mm0.instance_count = LOKMA_N
	for i in LOKMA_N:
		mm0.set_instance_color(i, [Color("#d3b679"), Color("#a78850"), Color("#6f5836")][i % 3])
	_halat.multimesh = mm0
	_halat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var hm := StandardMaterial3D.new()
	hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hm.vertex_color_use_as_albedo = true
	_halat.material_override = hm
	o.fx = 0.0   # yüzü halata (kuzeye) dönük iner; halat gövdenin arkasında kalır
	o.fz = -1.0
	add_child(_halat)
	var meta = JSON.parse_string(FileAccess.get_file_as_string("res://varliklar/heli/heli.json"))
	for l in meta[tur - 1].isik:
		var im := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3.ONE * 0.16
		im.mesh = bm
		var mm := StandardMaterial3D.new()
		mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mm.albedo_color = {"k": Color(1, 0.16, 0.1), "y": Color(0.3, 1, 0.35), "b": Color(1, 0.97, 0.85), "s": Color(1, 0.75, 0.25)}[l[3]]
		im.material_override = mm
		im.position = Vector3(l[0], l[1], l[2])
		im.set_meta("tur", l[3])
		_n.add_child(im)
		_isik.append(im)
	_toz_kur()
	_arayuz(false)
	_ses = AudioStreamPlayer.new()
	var w: AudioStreamWAV = load("res://varliklar/ses/heli_%d.wav" % tur).duplicate()
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = int(w.get_length() * w.mix_rate)
	_ses.stream = w
	_ses.bus = "SFX"
	_ses.volume_db = -60.0
	add_child(_ses)
	_ses.play()
	_yerlestir(0.0)


func _daire(r: float, a: float, p: Vector3, ata: Node3D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = 0.004
	c.radial_segments = 24
	c.rings = 0
	m.mesh = c
	m.material_override = o._golge_mat(a)
	m.material_override.set_shader_parameter("sabit", 1.0)
	m.position = p
	ata.add_child(m)
	return m


func _toz_kur() -> void:
	_toz = CPUParticles3D.new()
	_toz.amount = 46
	_toz.lifetime = 1.1
	var b := BoxMesh.new()
	b.size = Vector3.ONE * 0.11
	_toz.mesh = b
	_toz.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	_toz.emission_ring_axis = Vector3.UP
	_toz.emission_ring_radius = 1.6
	_toz.emission_ring_inner_radius = 0.8
	_toz.emission_ring_height = 0.1
	_toz.direction = Vector3(0, 0.25, 0)
	_toz.spread = 180.0
	_toz.flatness = 0.8
	_toz.gravity = Vector3(0, 0.4, 0)
	_toz.radial_accel_min = 5.0
	_toz.radial_accel_max = 9.0
	_toz.initial_velocity_min = 0.4
	_toz.initial_velocity_max = 1.4
	_toz.scale_amount_min = 0.5
	_toz.scale_amount_max = 1.5
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	_toz.material_override = m
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.42, 0.36, 0.26, 0.5), Color(0.36, 0.31, 0.23, 0.0)])
	_toz.color_ramp = g
	_toz.emitting = false
	_toz.position = Vector3(_hx, 0.1, _hz)
	add_child(_toz)


## Uçuş yolu: kuzeybatıdan gelir, oyuncunun üstünde asılı kalır, kuzeydoğuya gider
func _poz(t: float) -> Vector3:
	var ust := Vector3(_hx, 3.7, _hz + 0.5)
	if t < 2.3:
		var u := 1.0 - pow(1.0 - t / 2.3, 2.6)
		return Vector3(_hx - 13.0, 8.5, _hz - 9.0).lerp(ust, u)
	if t < 4.9:
		var a := t - 2.3
		return ust + Vector3(sin(a * 1.6) * 0.12, sin(a * 2.4) * 0.09, sin(a * 1.1) * 0.1)
	var k := pow((t - 4.9) / (SURE - 4.9), 1.9)
	return _poz(4.89).lerp(Vector3(_hx + 15.0, 11.5, _hz - 12.0), k)


func _yerlestir(dt: float) -> void:
	var p := _poz(_t)
	var v := (_poz(_t + 0.08) - p) / 0.08
	_n.position = p
	var hiz := Vector2(v.x, v.z).length()
	var gel := 0.0 if _t < 2.3 else (clampf((_t - 4.9) / 1.2, 0.0, 1.0))
	var yaw := lerpf(-0.42, 0.55, smoothstep(0.0, 1.0, clampf((_t - 3.6) / 2.4, 0.0, 1.0)))
	var egim := -clampf(hiz * 0.03, 0.0, 0.3) if (_t > 4.9) else clampf((2.3 - _t) * 0.05, -0.02, 0.07)
	_n.basis = Basis.from_scale(Vector3.ONE * OLCEK) * Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, sin(_t * 1.9) * 0.03 + gel * 0.1) * Basis(Vector3.BACK, egim)
	for i in _rot.size():
		_rot[i].rotate_y(HIZ[tur - 1][0] * dt * (-1.0 if i == 1 else 1.0))
	if _kuyruk:
		_kuyruk.rotate_z(HIZ[tur - 1][1] * dt)
	for l in _isik:
		match str(l.get_meta("tur")):
			"b":
				l.visible = true
			"s":
				l.visible = fmod(_t, 1.0) < 0.75 or fmod(_t * 7.0, 1.0) < 0.5
			"y":
				l.visible = fmod(_t + 0.5, 1.0) < 0.5
			_:
				l.visible = fmod(_t, 1.0) < 0.35
	# yerdeki gölge: alçaldıkça küçülüp koyulaşır
	_golge.position = Vector3(p.x + 0.4, 0.02, p.z + 0.3)
	_golge.scale = Vector3.ONE * (0.75 + p.y * 0.06)
	_golge.visible = p.y < 9.0
	_toz.emitting = _t > 1.3 and _t < 5.6
	_halat_ciz(p)
	# ses: yaklaşınca yükselir, giderken kısılır ve pesleşir
	var d := p.distance_to(Vector3(_hx, 1.0, _hz))
	var g := clampf(1.25 - d / 15.0, 0.0, 1.0) * clampf(_t / 0.5, 0.0, 1.0) * clampf((SURE - _t) / 1.4, 0.0, 1.0)
	_ses.volume_db = linear_to_db(maxf(0.0005, g * g * 0.85))
	_ses.pitch_scale = 1.04 if _t < 2.3 else lerpf(1.0, 0.9, gel)


## Kapıdan sarkan halat: açılırken uzar, yere değen ucu kangal olur, sonra yukarı çekilir
func _halat_ciz(p: Vector3) -> void:
	_halat.visible = _t > 1.7 and _t < 5.4
	if not _halat.visible:
		return
	var mm := _halat.multimesh
	var ust := Vector3(lerpf(_hx, p.x, 0.9), p.y - 0.05, _hz + HALAT_Z + 0.12)
	var acik := smoothstep(1.7, INIS0, _t) * (1.0 - smoothstep(4.4, 5.35, _t))   # 0 sarılı, 1 yerde
	var boy := lerpf(0.0, ust.y - 0.04, acik)
	var n := mini(LOKMA_N, ceili(boy / LOKMA))
	var yuk := 1.0 if _t > INIS0 and _t < INIS1 else 0.35   # üstünde insan varken gergin
	for i in LOKMA_N:
		var t := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.001), ust)
		if i < n:
			var s := i * LOKMA
			var u := s / maxf(0.1, ust.y)
			var sal := sin(_t * 2.6 - s * 1.1) * (0.02 if yuk == 1.0 else 0.09) * u
			t = Transform3D(Basis(Vector3.UP, i * 0.75) * Basis(Vector3.BACK, 0.22), Vector3(lerpf(ust.x, _hx, minf(1.0, u * 1.6)) + sal, ust.y - s, lerpf(ust.z, _hz + HALAT_Z, minf(1.0, u * 2.0)) + sal * 0.5))
		elif acik > 0.97 and i < n + 16:   # yerdeki kangal
			var a := (i - n) * 0.52
			var r := 0.13 + (i - n) * 0.009
			t = Transform3D(Basis(Vector3.UP, -a) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(_hx + cos(a) * r, 0.05 + (i - n) * 0.002, _hz + HALAT_Z - 0.05 + sin(a) * r))
		mm.set_instance_transform(i, t)


## Halata tutunma pozu 0..1
func tirman() -> float:
	return 1.0 - smoothstep(INIS1 - 0.25, INIS1 + 0.15, _t)


## Sahne boyunca mini harita ve görev kutusu gizli
func _arayuz(acik: bool) -> void:
	if o.harita_yon:
		o.harita_yon.visible = acik
	if o.dg_chip:
		o.dg_chip.visible = acik


## İnerken joystick kilitli
func kilitli() -> bool:
	return _t < INIS1


func oyuncu_y() -> float:
	if _t < INIS0:
		return 60.0   # henüz helikopterin içinde
	var u := clampf((_t - INIS0) / (INIS1 - INIS0), 0.0, 1.0)
	return 2.7 * (1.0 - u * u * (3.0 - 2.0 * u))


func _process(dt: float) -> void:
	_t += dt
	if _t >= SURE:
		o.heli_sahne = null
		_arayuz(true)
		queue_free()
		return
	_yerlestir(dt)
