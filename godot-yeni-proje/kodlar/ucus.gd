extends CanvasLayer
## Açılış uçuşu: hurda helikopter gece ormanın üstünde; oyuncu ile pilot Rasim konuşur. Oyun durur, bitince iniş sahnesi başlar.

const HUD := preload("res://kodlar/hud.gd")
var o: Node3D
var bitince: Callable
var _t := 0.0
var _dunya: Node3D
var _heli: Node3D
var _rot: Array = []
var _isik: Array = []
var _agac: Array = []
var _cam: Camera3D
var _ses: AudioStreamPlayer
var _perde: ColorRect
var _bitti := false


func kur(oyun: Node3D, son: Callable) -> void:
	o = oyun
	bitince = son
	layer = 36   # HUD'un üstünde, konuşma kutusunun altında
	process_mode = Node.PROCESS_MODE_ALWAYS
	o.add_child(self)
	o.get_tree().paused = true
	o.get_viewport().disable_3d = true
	var kap := SubViewportContainer.new()
	kap.stretch = true
	kap.set_anchors_preset(Control.PRESET_FULL_RECT)
	kap.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(kap)
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	kap.add_child(vp)
	_dunya = Node3D.new()
	vp.add_child(_dunya)
	_sahne()
	_perde = ColorRect.new()
	_perde.color = Color.BLACK
	_perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	_perde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_perde)
	var g := Button.new()
	g.text = "GEÇ ›"
	g.focus_mode = Control.FOCUS_NONE
	g.anchor_left = 1.0
	g.anchor_right = 1.0
	g.offset_left = -96
	g.offset_right = -16
	g.offset_top = 20
	g.offset_bottom = 60
	g.add_theme_font_override("font", HUD.yazi_tipi(800))
	g.add_theme_font_size_override("font_size", 13)
	for r in ["font_color", "font_hover_color", "font_pressed_color"]:
		g.add_theme_color_override(r, Color("#2a1608"))
	for n in ["normal", "hover", "pressed", "focus"]:
		g.add_theme_stylebox_override(n, HUD.tahta_etiket(n == "pressed"))
	g.pressed.connect(_kapat)
	add_child(g)
	var tw := create_tween()
	tw.tween_property(_perde, "color:a", 0.0, 0.9)
	tw.tween_interval(0.5)
	tw.tween_callback(_konus)


func _mat(c := Color(1, 1, 1)) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = c
	m.roughness = 1.0
	m.metallic_specular = 0.0
	return m


func _sahne() -> void:
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#141c2e")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#5a6c96")
	e.ambient_light_energy = 0.75
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_light_color = Color("#1a2438")
	e.fog_depth_begin = 16.0
	e.fog_depth_end = 58.0
	e.fog_sky_affect = 0.0
	we.environment = e
	_dunya.add_child(we)
	var ay := DirectionalLight3D.new()
	ay.light_color = Color("#a9bfe8")
	ay.light_energy = 1.15
	ay.rotation = Vector3(-0.85, 0.9, 0)
	_dunya.add_child(ay)
	_cam = Camera3D.new()
	Oturum.kamera_oran(_cam, 46.0)
	_dunya.add_child(_cam)
	_heli = (load("res://varliklar/heli/heli_5.glb") as PackedScene).instantiate()
	_dunya.add_child(_heli)
	for c in _heli.get_children():
		if c is MeshInstance3D:
			c.material_override = _mat(Color(1.15, 1.1, 1.05))
			if c.name.begins_with("rotor"):
				_rot.append([c, true])
			elif c.name == "kuyruk":
				_rot.append([c, false])
	for l in [[Vector3(-4.3, 2.0, 0.0), Color(1, 0.16, 0.1), 0.5], [Vector3(2.0, 0.4, 0.0), Color(1, 0.75, 0.25), 0.0]]:
		var im := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3.ONE * 0.18
		im.mesh = bm
		var mm := StandardMaterial3D.new()
		mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mm.albedo_color = l[1]
		im.material_override = mm
		im.position = l[0]
		_heli.add_child(im)
		_isik.append([im, l[2]])
	# ay ve yıldızlar
	var gok := func(p: Vector3, b: float, c: Color) -> void:
		var mi := MeshInstance3D.new()
		var q := BoxMesh.new()
		q.size = Vector3(b, b, 0.1)
		mi.mesh = q
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.disable_fog = true
		m.albedo_color = c
		mi.material_override = m
		mi.position = p
		_dunya.add_child(mi)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 46:
		gok.call(Vector3(rng.randf_range(-34, 34), rng.randf_range(5, 58), -62), rng.randf_range(0.14, 0.34), Color(0.75, 0.82, 1.0) * rng.randf_range(0.45, 1.0))
	for q in [[0.0, 0.0, 5.0, 3.4], [0.0, 0.0, 3.4, 5.0]]:   # köşeleri kırpık ay
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(q[2], q[3], 0.1)
		mi.mesh = bm
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.disable_fog = true
		m.albedo_color = Color("#d9dcc8")
		mi.material_override = m
		mi.position = Vector3(-9.0, 25.0, -61.0 + q[2] * 0.01)
		_dunya.add_child(mi)
	# altta akan orman
	var zemin := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(160, 120)
	zemin.mesh = pm
	var zm := StandardMaterial3D.new()
	zm.albedo_color = Color("#1c2a1e")
	zm.roughness = 1.0
	zemin.material_override = zm
	zemin.position = Vector3(0, -9.0, -20)
	_dunya.add_child(zemin)
	var am := _mat(Color(0.85, 0.95, 0.88))
	for i in 3:
		var dg: bool = Oturum.ayar.get("dg", false)
		var mesh: Mesh = Modeller._meshler_ham.get("yeniAgac_%d" % i if dg else "agac_%d" % [0, 1, 5][i])
		if mesh == null:
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = 90 if dg else 60
		var yer: Array = []
		for k in mm.instance_count:
			yer.append([rng.randf_range(0, 80), rng.randf_range(-50, 6), rng.randf_range(0.9, 1.6), rng.randf() * TAU])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = am
		mi.custom_aabb = AABB(Vector3(-60, -12, -70), Vector3(120, 20, 90))
		_dunya.add_child(mi)
		_agac.append([mm, yer])
	_ses = AudioStreamPlayer.new()
	var w: AudioStreamWAV = load("res://varliklar/ses/heli_5.wav").duplicate()
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = int(w.get_length() * w.mix_rate)
	_ses.stream = w
	_ses.bus = "SFX"
	_ses.volume_db = -40.0
	add_child(_ses)
	_ses.play()
	_kare(0.0)


func _kare(dt: float) -> void:
	_heli.position = Vector3(sin(_t * 0.5) * 0.35, sin(_t * 1.3) * 0.22, 0)
	_heli.rotation = Vector3(sin(_t * 0.9) * 0.04, -0.5 + sin(_t * 0.35) * 0.1, -0.09 + sin(_t * 1.7) * 0.025)
	for r in _rot:
		if r[1]:
			r[0].rotate_y(18.5 * dt)
		else:
			r[0].rotate_z(30.0 * dt)
	for l in _isik:
		l[0].visible = fmod(_t + l[1], 1.0) < 0.45
	_cam.position = Vector3(1.0 + sin(_t * 0.2) * 0.8, 2.6, 13.5 - minf(_t, 12.0) * 0.08)
	_cam.look_at(Vector3(0.2, -1.9, 0))   # helikopter ekranın üst yarısında kalsın
	for a in _agac:
		for k in a[1].size():
			var y: Array = a[1][k]
			var x := fposmod(float(y[0]) - _t * 7.0, 80.0) - 40.0
			a[0].set_instance_transform(k, Transform3D(Basis(Vector3.UP, y[3]).scaled(Vector3.ONE * float(y[2])), Vector3(x, -9.0, y[1])))
	if not _bitti:
		_ses.volume_db = lerpf(_ses.volume_db, -13.0, minf(1.0, dt * 1.5))


func _process(dt: float) -> void:
	_t += dt
	_kare(minf(dt, 0.1))


func _konus() -> void:
	if _bitti:
		return
	var P: String = str(Oturum.ad).to_upper()
	if P == "":
		P = "SEN"
	o.npc_yon.dlg.dizi([
		["RASİM", "Bak, bu helikopteri hurdalıktan topladım. Yarısı yama, yarısı dua."],
		[P, "Paranın yarısını kalkmadan aldın."],
		["RASİM", "Aldım. Ama para için kalkmadım. Benim de bir kardeşim vardı."],
		["RASİM", "İnemem, inersem bir daha kalkmaz. Halatla bırakırım. Bu gürültüyü vadide duymayan kalmaz."],
		["RASİM", "Koltuğun altında babamdan kalma bir tabanca var, iki de şarjör. Al, sende dursun."],
		[P, "Dönüşte seni nasıl bulurum?"],
		["RASİM", "Bulma. İkinci kez gelecek kadar cesur değilim."],
	], _kapat)


func _kapat() -> void:
	if _bitti:
		return
	_bitti = true
	o.npc_yon.dlg.kutu.visible = false
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_perde, "color:a", 1.0, 0.5)
	tw.tween_property(_ses, "volume_db", -45.0, 0.5)
	tw.chain().tween_callback(func() -> void:
		o.get_viewport().disable_3d = false
		o.get_tree().paused = false
		for c in get_children():
			if c != _perde:
				c.queue_free()
		set_process(false)
		bitince.call()
		var t2 := create_tween()
		t2.tween_interval(0.25)
		t2.tween_property(_perde, "color:a", 0.0, 0.6)
		t2.tween_callback(queue_free))
