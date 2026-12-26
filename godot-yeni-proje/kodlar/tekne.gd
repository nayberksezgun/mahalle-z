extends CanvasLayer
## Adaya geçiş sahnesi: Tarkan'ın teknesi gece yola çıkar, Ana Merkez'in kablosuna takılıp batar.
## Oyuncu sandıktaki eski dalgıç elbisesini giyer, suya iner; deniz dibinde kabloyu bulur. Bitince "bitti" yayar.
## Modeller: uretim-araclari/tekne_model.py · deniz: shaderlar/deniz_sahne.gdshader · elbise: dalgic.gd
signal bitti

const HUD := preload("res://kodlar/hud.gd")
const KARAKTER := preload("res://kodlar/karakter.gd")
const DALGIC := preload("res://kodlar/dalgic.gd")
const GLB := "res://varliklar/tekne.glb"
## [başlangıç, bitiş, konuşan, söz]
const SOZ := [
	[1.2, 4.2, "TARKAN", "Işığı söndür. Buradan sonrası onların suyu."],
	[4.6, 7.4, "", "Kilisenin penceresi yanıyor."],
	[7.7, 9.9, "TARKAN", "O adada kimse kalmadı ki…"],
	[11.4, 13.7, "TARKAN", "Tutun! Altımızda bir şey var!"],
	[14.2, 17.0, "", "Kablo bu. Gövdeyi yarmış."],
	[17.6, 20.6, "TARKAN", "Babamın elbisesi. Kırk yıldır bu sandıkta."],
	[21.0, 24.0, "TARKAN", "Havanı kolla. Kablo seni adaya çıkarır."],
	[25.6, 27.2, "", "Ya sen?"],
	[27.4, 30.6, "TARKAN", "Ben yüzerim. Yedek tekneyi onarır gelirim. Hadi!"],
	[42.6, 45.0, "", "Kablo burada. Adaya gidiyor."],
	[47.0, 49.6, "", "Yalnız değilim."],
]
const SON := 50.4
## [an, ses, şiddet, hız]
const SESLER := [[10.6, "kayaKir", 1.0, 0.7], [10.65, "agirKapi", 1.0, 0.6], [11.5, "creak", 1.0, 0.7], [13.2, "creak", 0.9, 0.6], [15.0, "fokur", 0.8, 0.8], [18.0, "sandik", 1.0, 0.9],
	[20.0, "corap", 1.0, 0.8], [21.2, "corap", 1.0, 0.7], [22.4, "corap", 1.0, 0.8], [24.6, "bmetal", 1.0, 0.6], [25.0, "kilitAc", 1.0, 0.8], [26.4, "creak", 1.0, 0.55], [29.0, "creak", 1.0, 0.5],
	[32.2, "adimTahta", 1.0, 0.8], [33.35, "dusme", 1.0, 0.8], [33.4, "adimSu", 1.0, 0.6], [34.9, "adimSu", 1.0, 0.7], [36.3, "agacDus", 0.7, 0.5], [37.5, "fokur", 1.0, 0.7], [39.4, "fokur", 0.8, 0.6],
	[41.2, "dusme", 0.7, 0.5], [41.9, "kapak", 0.8, 0.8], [46.2, "urperti", 1.0, 0.8]]

var o: Node3D
var _t := 0.0
var _son := false
var _dunya: Node3D
var _cam: Camera3D
var _env: Environment
var _deniz: ShaderMaterial
var _gok: Node3D
var _ada: Node3D
var _tk: Node3D            # tekne
var _oy: Node3D
var _tr: Node3D
var _dg: RefCounted
var _kapak: Node3D
var _sandik: Node3D
var _kaskEl: Node3D        # Tarkan'ın elindeki kask
var _su: MeshInstance3D    # güvertedeki su
var _dip: Node3D
var _zom: Array = []
var _kab: Array = []       # hava kabarcıkları
var _serp: CPUParticles3D
var _sicrama: CPUParticles3D
var _toz: CPUParticles3D
var _fener: Node3D
var _halka := Vector4.ZERO
var _si := 0
var _perde: ColorRect
var _yazi: Label
var _ad: Label
var _g: Button
var _amb: AudioStreamPlayer
var _mot: AudioStreamPlayer
var _alt_bus := false


func kur(oyun: Node3D) -> void:
	o = oyun
	layer = 36
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 50   # oyunun ışık değerlerinden sonra yazılsın
	o.add_child(self)
	o.get_viewport().disable_3d = true
	Modeller.glb_ekle(GLB)
	var kap := SubViewportContainer.new()
	kap.stretch = true
	kap.set_anchors_preset(Control.PRESET_FULL_RECT)
	kap.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(kap)
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	kap.add_child(vp)
	_dunya = Node3D.new()
	vp.add_child(_dunya)
	_ust_dunya()
	_dip_dunya()
	_arayuz()
	_kare(0.0)


func _m(ad: String, ata: Node3D, p := Vector3.ZERO, yaw := 0.0, s := 1.0, emit := 0.0, tint := Color.WHITE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = Modeller.mesh(ad, false, tint, emit)
	mi.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), p)
	ata.add_child(mi)
	return mi


func _duz(c: Color, saydam := false, ekle := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.disable_fog = true
	if saydam or ekle:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if ekle:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _kutu(boy: Vector3, p: Vector3, m: Material, ata: Node3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = boy
	mi.mesh = bm
	mi.material_override = m
	mi.position = p
	ata.add_child(mi)
	return mi


func _parcacik(adet: int, omur: float, boy: float, renk: Color, hiz: Vector2, yercek: float, yay: float) -> CPUParticles3D:
	var c := CPUParticles3D.new()
	c.amount = adet
	c.lifetime = omur
	c.emitting = false
	c.one_shot = false
	var b := BoxMesh.new()
	b.size = Vector3.ONE * boy
	c.mesh = b
	c.material_override = _duz(renk, renk.a < 1.0)
	c.direction = Vector3.UP
	c.spread = yay
	c.initial_velocity_min = hiz.x
	c.initial_velocity_max = hiz.y
	c.gravity = Vector3(0, yercek, 0)
	c.scale_amount_min = 0.5
	c.scale_amount_max = 1.4
	_dunya.add_child(c)
	return c


# ------------------------------------------------------------ dünya
func _ust_dunya() -> void:
	var we := WorldEnvironment.new()
	_env = Environment.new()
	_env.background_mode = Environment.BG_COLOR
	_env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	we.environment = _env
	_dunya.add_child(we)
	_cam = Camera3D.new()
	_cam.keep_aspect = Camera3D.KEEP_WIDTH
	_cam.near = 0.08
	_cam.far = 220.0
	_dunya.add_child(_cam)
	var de := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(170, 170)
	pm.subdivide_width = 84
	pm.subdivide_depth = 84
	de.mesh = pm
	de.custom_aabb = AABB(Vector3(-90, -3, -90), Vector3(180, 6, 180))
	_deniz = ShaderMaterial.new()
	_deniz.shader = preload("res://shaderlar/deniz_sahne.gdshader")
	de.material_override = _deniz
	de.position = Vector3(0, 0, -50)
	_dunya.add_child(de)
	# gök, ay, yıldız, ada
	_gok = Node3D.new()
	_dunya.add_child(_gok)
	var im := Image.create(1, 16, false, Image.FORMAT_RGB8)
	for i in 16:
		im.set_pixel(0, i, Color("#26364e").lerp(Color("#070b16"), pow(1.0 - i / 15.0, 0.7)))
	var gm := _duz(Color.WHITE)
	gm.albedo_texture = ImageTexture.create_from_image(im)
	gm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var g := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(560, 100)
	g.mesh = qm
	g.material_override = gm
	g.position = Vector3(0, 49, -132)
	_gok.add_child(g)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 90:
		_kutu(Vector3.ONE * rng.randf_range(0.2, 0.5), Vector3(rng.randf_range(-60, 60), rng.randf_range(16, 92), -131), _duz(Color(0.8, 0.86, 1.0) * rng.randf_range(0.3, 0.95)), _gok)
	for q in [[8.4, 5.6], [5.6, 8.4]]:
		_kutu(Vector3(q[0], q[1], 0.2), Vector3(-15, 44, -130.0 + q[0] * 0.02), _duz(Color("#e6e4cc")), _gok)
	_kutu(Vector3(1.4, 1.4, 0.2), Vector3(-16.6, 45, -129.6), _duz(Color("#c8c8b4")), _gok)
	_kutu(Vector3(1.0, 0.8, 0.2), Vector3(-13.4, 42.6, -129.6), _duz(Color("#c8c8b4")), _gok)
	_ada = Node3D.new()
	_dunya.add_child(_ada)
	_m("tkAda", _ada, Vector3(9, -0.4, -112), 0.0, 1.25)
	_m("tkAdaL", _ada, Vector3(9, -0.4, -112), 0.0, 1.25, 1.0)
	# tekne
	_tk = Node3D.new()
	_dunya.add_child(_tk)
	_m("tkTekne", _tk)
	_m("tkTekneL", _tk, Vector3.ZERO, 0.0, 1.0, 1.0)
	_sandik = Node3D.new()
	_sandik.position = Vector3(-0.42, 0.3, -1.75)
	_sandik.rotation.y = 0.5
	_tk.add_child(_sandik)
	_m("tkSandik", _sandik)
	_kapak = Node3D.new()
	_kapak.position = Vector3(0, 0.4, -0.32)
	_sandik.add_child(_kapak)
	_m("tkSandikK", _kapak)
	_su = _kutu(Vector3(2.1, 0.02, 4.4), Vector3(0, 0.2, -0.6), _duz(Color(0.16, 0.33, 0.40, 0.72), true), _tk)
	_oy = KARAKTER.new()
	_tk.add_child(_oy)
	_oy.ten = Color(Oturum.CILTLER[Oturum.cilt_i])
	_oy.sac = Color(Oturum.SACLAR[Oturum.sac_i])
	_oy.kur(Oturum.cins, Oturum.meslek_id(), false, true)
	_oy.katman_kur(Oturum.cins, Oturum.meslek_id())
	_dg = DALGIC.new()
	_dg.kur(_oy)
	_tr = KARAKTER.new()
	_tk.add_child(_tr)
	_tr.kur("m", "npc_tarkan", false, true)
	_kaskEl = Node3D.new()
	_dunya.add_child(_kaskEl)
	_m("dgKask", _kaskEl, Vector3.ZERO, 0.0, 0.72)
	_m("dgKaskL", _kaskEl, Vector3.ZERO, 0.0, 0.72, 0.35)
	for c in _tk.find_children("*", "MeshInstance3D", true, false):   # eski gölge parçaları burada gerekmiyor
		if c.get_parent() in [_oy, _tr]:
			c.visible = false
	_serp = _parcacik(60, 0.8, 0.09, Color(0.70, 0.82, 0.84), Vector2(2.0, 4.6), -9.0, 40.0)
	_sicrama = _parcacik(90, 0.95, 0.12, Color(0.76, 0.86, 0.88), Vector2(2.4, 6.0), -10.0, 34.0)
	_sicrama.explosiveness = 0.9
	_sicrama.one_shot = true


const DIP := Vector3(0, -14.0, 0)     # deniz dibi

func _dip_dunya() -> void:
	_dip = Node3D.new()
	_dip.position = DIP
	_dunya.add_child(_dip)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	# kum: alçak tümsekli karolar
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var yk := func(x: float, z: float) -> float: return 0.14 * sin(x * 0.7 + z * 0.35) + 0.09 * sin(z * 1.1 - x * 0.4)
	st.set_normal(Vector3.UP)
	for i in range(-28, 28):
		for j in range(-44, 14):
			var x := i * 0.6
			var z := j * 0.6
			var t := 0.82 + 0.22 * rng.randf()
			var c := Color("#8f8a6c") * t if rng.randf() < 0.94 else Color("#6a7a66") * t
			st.set_color(c)
			for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var xx: float = x + q[0] * 0.6
				var zz: float = z + q[1] * 0.6
				st.add_vertex(Vector3(xx, yk.call(xx, zz), zz))
	var km := MeshInstance3D.new()
	km.mesh = st.commit()
	km.material_override = Modeller.mat(false)
	_dip.add_child(km)
	for i in 34:
		var x := rng.randf_range(-13, 13)
		var z := rng.randf_range(-23, 3)
		if absf(x - _kx(z)) < 1.1 or (absf(x) < 1.6 and z > -4.0):
			continue
		_m(["saYosun0", "saYosun1", "saKaya0", "saKaya1"][rng.randi() % 4], _dip, Vector3(x, yk.call(x, z) - 0.05, z), rng.randf() * TAU, rng.randf_range(0.8, 1.7))
	for i in 15:   # adaya giden kablo
		var z := 3.0 - i * 1.94
		_m("saKablo", _dip, Vector3(_kx(z), yk.call(_kx(z), z) - 0.02, z), atan2(_kx(z - 1.0) - _kx(z + 1.0), -2.0) + PI)
	_fener = Node3D.new()
	_dunya.add_child(_fener)
	_m("dgFener", _fener)
	_m("dgFenerL", _fener, Vector3.ZERO, 0.0, 1.0, 1.0)
	for q in [[-1.7, -5.6, 0.3, "normal"], [2.7, -6.4, -0.4, "zirhli"], [0.2, -8.0, 0.0, "normal"], [-3.2, -7.8, 0.4, "kosan"]]:
		var z := KARAKTER.new()
		_dip.add_child(z)
		z.zombi_tur = q[3]
		z.kur("m", "isz", true, true)
		z.position = Vector3(q[0], yk.call(q[0], q[1]) - 0.06, q[1])
		z.yaw = q[2]
		for p in [z.leg_l, z.leg_r, z.torso, z.arm_l, z.arm_r, z.head]:
			p.visible = z._yeni == null
		_zom.append(z)
	for i in 5:   # ay ışığı huzmeleri
		var hs := MeshInstance3D.new()
		var sh := SurfaceTool.new()
		sh.begin(Mesh.PRIMITIVE_TRIANGLES)
		var en := rng.randf_range(0.5, 1.2)
		for v in [[-en, 15.0, 0.0], [0.0, 15.0, 0.22], [0.0, 0.0, 0.0], [-en, 15.0, 0.0], [0.0, 0.0, 0.0], [-en * 2.4, 0.0, 0.0], [0.0, 15.0, 0.22], [en, 15.0, 0.0], [en * 2.4, 0.0, 0.0], [0.0, 15.0, 0.22], [en * 2.4, 0.0, 0.0], [0.0, 0.0, 0.0]]:
			sh.set_color(Color(1, 1, 1, v[2]))
			sh.add_vertex(Vector3(v[0], v[1], 0))
		hs.mesh = sh.commit()
		var hm := _duz(Color(0.45, 0.80, 0.80), true, true)
		hm.vertex_color_use_as_albedo = true
		hs.material_override = hm
		hs.position = Vector3(-6.0 + i * 2.9, 0, -6.0 - (i % 3) * 2.0)
		hs.rotation.z = -0.22
		_dip.add_child(hs)
	var bm := _duz(Color(0.72, 0.90, 0.92, 0.75), true)
	for i in 46:
		var b := _kutu(Vector3.ONE * rng.randf_range(0.04, 0.12), Vector3.ZERO, bm, _dunya)
		b.visible = false
		_kab.append([b, rng.randf(), rng.randf_range(-0.3, 0.3), rng.randf_range(-0.3, 0.3), rng.randf_range(1.3, 2.3)])
	_toz = _parcacik(40, 1.8, 0.10, Color(0.45, 0.50, 0.42, 0.55), Vector2(0.5, 1.6), -0.3, 80.0)
	_toz.explosiveness = 0.95
	_toz.one_shot = true


func _kx(z: float) -> float:
	return 1.15 + 0.55 * sin(z * 0.32)


# ------------------------------------------------------------ arayüz
func _etiket(punto: int, kalin: int) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", HUD.yazi_tipi(kalin))
	l.add_theme_font_size_override("font_size", punto)
	l.add_theme_color_override("font_color", Color("#f1e4c3"))
	l.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.05, 0.92))
	l.add_theme_constant_override("outline_size", 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.anchor_right = 1.0
	l.offset_left = 26
	l.offset_right = -26
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _arayuz() -> void:
	var golge := TextureRect.new()
	var gt := GradientTexture2D.new()
	gt.gradient = Gradient.new()
	gt.gradient.set_color(0, Color(0.01, 0.02, 0.03, 0.0))
	gt.gradient.set_color(1, Color(0.01, 0.02, 0.03, 0.72))
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 4
	gt.height = 64
	golge.texture = gt
	golge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	golge.set_anchors_preset(Control.PRESET_FULL_RECT)
	golge.anchor_top = 0.72
	golge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(golge)
	_ad = _etiket(13, 900)
	_ad.anchor_top = 0.815
	_ad.anchor_bottom = 0.84
	_ad.add_theme_color_override("font_color", Color("#e9b45a"))
	_yazi = _etiket(18, 700)
	_yazi.anchor_top = 0.845
	_yazi.anchor_bottom = 0.95
	_perde = ColorRect.new()
	_perde.color = Color.BLACK
	_perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	_perde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_perde)
	_g = Button.new()
	_g.text = "GEÇ ›"
	_g.focus_mode = Control.FOCUS_NONE
	_g.anchor_left = 1.0
	_g.anchor_right = 1.0
	_g.offset_left = -96
	_g.offset_right = -16
	_g.offset_top = 20
	_g.offset_bottom = 60
	_g.add_theme_font_override("font", HUD.yazi_tipi(800))
	_g.add_theme_font_size_override("font_size", 13)
	for r in ["font_color", "font_hover_color", "font_pressed_color"]:
		_g.add_theme_color_override(r, Color("#2a1608"))
	for n in ["normal", "hover", "pressed", "focus"]:
		_g.add_theme_stylebox_override(n, HUD.tahta_etiket(n == "pressed"))
	_g.pressed.connect(_kapat)
	add_child(_g)
	_amb = AudioStreamPlayer.new()
	_amb.stream = load("res://varliklar/ses/amb_sea.mp3").duplicate()
	(_amb.stream as AudioStreamMP3).loop = true
	_amb.bus = "SFX"
	_amb.volume_db = -8.0
	add_child(_amb)
	_amb.play()
	_mot = AudioStreamPlayer.new()
	var w: AudioStreamWAV = load("res://varliklar/ses/arac_motor.wav").duplicate()
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = int(w.get_length() * w.mix_rate)
	_mot.stream = w
	_mot.bus = "SFX"
	_mot.pitch_scale = 0.62
	_mot.volume_db = -14.0
	add_child(_mot)
	_mot.play()


# ------------------------------------------------------------ akış
func _ss(a: float, b: float) -> float:
	return smoothstep(a, b, _t)


func _dalga(x: float, z: float) -> float:
	return 0.10 * sin(x * 0.55 + _t * 1.1) + 0.12 * sin(z * 0.42 - _t * 0.9 + x * 0.15) + 0.05 * sin(x * 1.3 - z * 0.9 + _t * 1.7)


func _gset(ad: String, v: Variant) -> void:
	RenderingServer.global_shader_parameter_set(ad, v)


func _bak(p: Vector3, h: Vector3, f: float) -> void:
	Oturum.kamera_oran(_cam, f)
	_cam.position = p
	_cam.look_at(h)


func _kisi(k: Node3D, p: Vector3, yaw: float, yuru := 0.0) -> void:
	k.position = p
	k.yaw = yaw
	k.move = yuru
	if yuru > 0.0:
		k.walk = _t * 9.0
	k.poz()


func _kare(_dt: float) -> void:
	var alt := _t >= 37.2
	var c1 := 10.6                             # çarpma
	var yat := _ss(c1 + 0.2, 17.0) * 0.16 + _ss(24.0, 33.0) * 0.12      # yana yatma
	var bat := _ss(12.0, 24.0) * 0.28 + _ss(24.0, 33.0) * 0.42 + _ss(33.0, 38.0) * 3.4
	var kic := _ss(17.0, 27.0) * 0.10 + _ss(26.0, 33.0) * 0.30 + _ss(33.0, 37.0) * 0.75      # kıçtan batar, burun kalkar
	var sars := exp(-maxf(0.0, _t - c1) * 3.2) * (1.0 if _t > c1 else 0.0)
	var gz := 14.0 - _t * 1.9 if _t < c1 else 14.0 - c1 * 1.9 - (1.0 - exp(-(_t - c1) * 2.0)) * 0.7
	var ty := _dalga(0.0, gz) * 0.8 - bat + absf(sin(_t * 41.0)) * sars * 0.16
	_tk.position = Vector3(sin(_t * 44.0) * sars * 0.09, ty, gz)
	_tk.rotation = Vector3(sin(_t * 0.9) * 0.03 + kic - sars * 0.12, 0.04 * sin(_t * 0.4), sin(_t * 0.7 + 1.0) * 0.035 * (1.0 - _ss(15.0, 30.0)) - yat + sin(_t * 37.0) * sars * 0.05)
	_ada.position.z = gz * 0.8
	_ada.visible = _t < 10.2
	_tk.visible = _t < 46.0
	_su.visible = _t > 13.0
	_su.position.y = lerpf(0.24, 0.42, _ss(13.0, 26.0)) + sin(_t * 2.0) * 0.01
	_kapak.rotation.x = -1.9 * _ss(17.7, 18.5)
	# kişiler
	var gv := 0.3
	if _t < 13.8:   # köşkün önünde / küpeştede
		_kisi(_tr, Vector3(0.28, gv, 0.32), PI + 0.15 * sin(_t * 0.6))
		_kisi(_oy, Vector3(-0.42, gv, -0.5) + Vector3(sin(_t * 40.0) * sars * 0.1, 0, 0), PI + 0.2)
	elif _t < 17.4:
		_kisi(_tr, Vector3(0.42, gv, -0.35), PI + 0.9)
		_kisi(_oy, Vector3(0.1, gv, -1.1), PI - 1.1)
	elif _t < 31.0:
		_tr.crouch = 2 if _t < 19.2 else 0
		_kisi(_tr, Vector3(-0.35, gv, -1.05).lerp(Vector3(0.62, gv, -0.72), _ss(19.2, 20.0)), lerpf(PI + 0.1, PI * 1.5 - 0.35, _ss(19.0, 20.0)), 1.0 if _t > 19.2 and _t < 20.0 else 0.0)
		_kisi(_oy, Vector3(-0.05, gv, -0.75).lerp(Vector3(-0.1, gv, -1.0), _ss(19.0, 20.0)), lerpf(PI + 0.4, 2.8, _ss(19.0, 19.8)))
	_dg.bolum_tak("ayak", _ss(20.0, 20.35))
	_dg.bolum_tak("govde", _ss(21.2, 21.55))
	_dg.bolum_tak("kol", _ss(22.4, 22.75))
	_dg.bolum_tak("kask", 1.0 if _t > 24.6 else 0.0)
	# Tarkan kaskı sandıktan alıp başına geçirir
	var kt := _tk.global_transform
	_kaskEl.visible = _t > 18.3 and _t < 24.6
	if _kaskEl.visible:
		var a := kt * Vector3(-0.42, 0.62, -1.75)
		var b := kt * Vector3(0.36, 1.10, -0.95)
		var c := kt * Vector3(-0.1, 1.52, -1.0)
		var d := kt * Vector3(-0.1, 1.18, -1.0)
		_kaskEl.global_position = a.lerp(b, _ss(19.4, 20.4)).lerp(c, _ss(23.4, 24.1)).lerp(d, _ss(24.15, 24.6))
		_kaskEl.global_rotation = Vector3(0, lerpf(0.9, 2.8, _ss(19.4, 20.4)), 0)
	_tr.atk_var = _t > 19.6 and _t < 25.0
	_tr.atk = lerpf(-0.9, -2.0, _ss(23.4, 24.1))
	# atlayış
	if _t >= 31.0 and _t < 37.2:
		var u := _ss(31.0, 32.2)
		_kisi(_oy, Vector3(-0.1, gv, -1.0).lerp(Vector3(-0.72, gv + 0.42, -1.3), u), lerpf(2.8, PI * 1.5, u), 1.0 if u < 1.0 else 0.0)
		if _t > 32.6:
			var v := (_t - 32.6) / 0.75
			_oy.position = Vector3(-0.72 - v * 1.3, gv + 0.42 + v * 1.3 - v * v * 2.4, -1.3)
			_oy.visible = v < 1.05
		_kisi(_tr, Vector3(0.62, gv, -0.72), PI * 1.5 - 0.35) if _t < 34.0 else _kisi(_tr, Vector3(0.62 + (_t - 34.0) * 2.1, gv + (_t - 34.0) * 1.6 - pow(_t - 34.0, 2.0) * 3.0, -0.72), PI * 0.5)
		_tr.visible = _t < 34.95
	# sıçramalar
	_serp.emitting = (_t > c1 and _t < c1 + 0.8) or (_t > 13.4 and _t < 33.0)
	_serp.global_position = kt * (Vector3(-0.9, 0.0, -2.4) if _t < 13.0 else Vector3(-0.62, 0.3, -2.05))
	_serp.initial_velocity_max = 5.5 if _t < 13.0 else 2.6
	_serp.spread = 50.0 if _t < 13.0 else 22.0
	_serp.scale_amount_max = 1.4 if _t < 13.0 else 0.6
	_serp.scale_amount_min = 0.5 if _t < 13.0 else 0.25
	if _t > 33.3 and _t < 36.2:
		var sn := 0 if _t < 34.8 else 1
		if int(_sicrama.get_meta("n", -1)) != sn:
			_sicrama.set_meta("n", sn)
			_sicrama.global_position = _tk.position * Vector3(1, 0, 1) + (Vector3(-2.1, 0.1, -1.4) if sn == 0 else Vector3(2.4, 0.1, -1.6))
			_sicrama.restart()
			_sicrama.emitting = true
			_halka = Vector4(_sicrama.global_position.x, _sicrama.global_position.z, 0.3, 1.0)
	_halka.z += _dt * 1.6
	_halka.w = maxf(0.0, _halka.w - _dt * 0.55)
	# deniz
	_deniz.set_shader_parameter("zaman", _t)
	_deniz.set_shader_parameter("tekne", Vector4(_tk.position.x, _tk.position.z, _tk.rotation.y, (1.0 if _t < c1 else 0.5 * (1.0 - _ss(34.0, 37.0)))))
	_deniz.set_shader_parameter("halka", _halka)
	_deniz.set_shader_parameter("kuru", 1.0 if _t < 32.5 else 0.0)
	_deniz.set_shader_parameter("alttan", 1.0 if alt else 0.0)
	_dip.visible = alt
	_gok.visible = not alt
	_fener.visible = alt and _t > 41.9
	if alt:
		_altta(_dt)
	else:
		_ustte(gz, sars)
	if not alt:   # gök her açıda arkada kalsın
		var yn := -_cam.global_basis.z
		_gok.position = Vector3(_cam.position.x, 0, _cam.position.z)
		_gok.rotation.y = atan2(-yn.x, -yn.z) + (0.0 if _t < 10.2 else 0.12)
	for k in ["mz_fenc", "mz_c2", "mz_c3"]:
		_gset(k, Vector3.ZERO)
	_gset("mz_hava", Vector4.ZERO)
	_gset("mz_lamb", Vector4.ZERO)
	_gset("mz_golge", Vector4.ZERO)
	_gset("mz_player", Vector3(0, -500, 0))


func _ustte(gz: float, sars: float) -> void:
	var T := _tk.global_transform
	_env.background_color = Color("#070b16")
	_gset("mz_sun_dir", Vector3(0.45, -0.75, 0.55).normalized())
	_gset("mz_sun", Vector3(0.42, 0.52, 0.74))
	_gset("mz_amb", Vector3(0.30, 0.37, 0.54))
	_gset("mz_fog_color", Vector3(0.115, 0.165, 0.245))
	_gset("mz_fog_near", 26.0)
	_gset("mz_fog_far", 190.0)
	var ti := 1.0 - 0.6 * _ss(11.0, 13.0) * (0.5 + 0.5 * sin(_t * 23.0) * sin(_t * 9.0))
	if _t > 29.0:
		ti *= 1.0 - _ss(32.0, 34.0)
	var l := T * Vector3(0, 3.3, 1.2)
	_gset("mz_l0", Vector4(l.x, l.y, l.z, 6.5))
	_gset("mz_c0", Vector3(1.25, 0.85, 0.42) * ti)
	var l2 := T * Vector3(0.1, 1.7, -0.1)
	_gset("mz_l1", Vector4(l2.x, l2.y, l2.z, 3.6))
	_gset("mz_c1", Vector3(0.75, 0.52, 0.28) * ti)
	var s := Vector3(sin(_t * 47.0), cos(_t * 39.0), 0) * sars * 0.10
	if _t < 10.2:      # arkadan, ufka doğru
		var u := _ss(0.0, 10.0)
		_bak(Vector3(lerpf(2.7, 2.1, u), lerpf(3.4, 2.8, u), gz + lerpf(9.6, 7.2, u)), Vector3(-1.4, 1.7, gz - 9.0), 46.0)
	elif _t < 13.8:    # yandan, su hizasından: çarpma
		var u := _ss(10.2, 13.8)
		_bak(Vector3(-5.6 + u * 0.5, 0.85, gz - 4.6) + s, Vector3(0.0, 0.95, gz - 0.5) + s * 0.5, 50.0)
	elif _t < 17.4:    # güverte: su doluyor
		_bak(T * Vector3(0.75, 2.35, -3.1) + s, T * Vector3(-0.05, 0.75, -0.7), 50.0)
	elif _t < 19.6:    # sandık
		var u := _ss(17.4, 19.6)
		_bak(T * Vector3(0.62 - u * 0.12, 1.75, -2.95), T * Vector3(-0.30, 0.55, -1.35), 48.0)
	elif _t < 25.4:    # giyinme: ayaktan başa çıkar
		var u := _ss(19.8, 24.4)
		_bak(T * Vector3(0.42, lerpf(0.85, 1.42, u), lerpf(-2.75, -2.55, u)), T * Vector3(0.06, lerpf(0.72, 1.12, u), -1.0), lerpf(46.0, 42.0, u))
	elif _t < 31.0:    # yüz yüze
		var u := _ss(25.4, 31.0)
		_bak(T * Vector3(0.55 + u * 0.1, 1.5, -2.7 - u * 0.25), T * Vector3(0.22, 1.02, -1.15), 48.0)
	else:              # uzaktan: atlayış, tekne batıyor
		var u := _ss(31.0, 37.2)
		_bak(Vector3(-4.9 - u * 0.6, 2.0 + u * 0.5, gz - 6.2 - u * 0.8), Vector3(-0.2, 0.7 - u * 0.3, gz - 0.7), 50.0)


func _altta(_dt: float) -> void:
	_env.background_color = Color(0.018, 0.070, 0.098)
	_gset("mz_sun_dir", Vector3(0.25, -0.95, 0.15).normalized())
	_gset("mz_sun", Vector3(0.16, 0.40, 0.42))
	_gset("mz_amb", Vector3(0.11, 0.24, 0.29))
	_gset("mz_fog_color", Vector3(0.018, 0.070, 0.098))
	_gset("mz_fog_near", 3.0)
	_gset("mz_fog_far", 21.0)
	_deniz.set_shader_parameter("ay_x", -2.0)
	# tekne arkada ağır ağır dibe iner
	var bu := _t - 37.2
	_tk.position = Vector3(3.8, -3.2 - bu * 1.15, -7.5)
	_tk.rotation = Vector3(0.55 - bu * 0.05, 0.9, -0.35 + bu * 0.03)
	# dalgıç
	var iu := _ss(37.2, 41.3)
	var y := lerpf(-1.6, DIP.y + 0.02, 1.0 - pow(1.0 - clampf(bu / 4.0, 0.0, 1.0), 1.35))
	if _oy.get_parent() != _dip:
		_oy.reparent(_dip, false)
		_oy.visible = true
		_oy.crouch = 0
		_dg.hepsi()
	var yr := _t > 43.4 and _t < 45.6
	var px := lerpf(-0.6, 0.15, _ss(43.4, 45.6))
	var pz := lerpf(0.0, -1.5, _ss(43.4, 45.6))
	_kisi(_oy, Vector3(px + sin(_t * 1.3) * 0.12 * (1.0 - iu), y - DIP.y, pz), lerpf(0.55, PI + 0.35, _ss(42.2, 43.4)), 0.6 if yr else 0.0)
	_oy.walk = _t * 3.4
	_oy.crouch = 2 if _t > 41.0 and _t < 41.5 else 0
	_oy.atk_var = true
	_oy.atk = lerpf(-2.3 + sin(_t * 3.0) * 0.25, -1.15, iu)
	_oy.poz()
	var el: Vector3 = _oy.global_transform * Vector3(0.32, 1.02, 0.62)
	_fener.global_position = el
	_fener.scale = Vector3.ONE * 0.9
	var fu := _ss(41.9, 42.4) * (0.94 + 0.06 * sin(_t * 13.0))
	_gset("mz_l0", Vector4(el.x, el.y + 0.2, el.z, lerpf(6.5, 12.5, _ss(45.4, 47.0))))
	_gset("mz_c0", Vector3(1.7, 1.35, 0.75) * fu if _t > 41.9 else Vector3(0.22, 0.42, 0.42))
	if _t <= 41.9:
		_gset("mz_l0", Vector4(el.x - 1.0, el.y + 0.6, el.z + 1.0, 4.5))
	_gset("mz_l1", Vector4(0.4, el.y + 1.2, el.z - 3.6, 7.0))
	_gset("mz_c1", Vector3(0.62, 0.95, 0.72) * _ss(45.8, 47.6))
	if _t > 41.15 and not _toz.has_meta("n"):
		_toz.set_meta("n", 1)
		_toz.global_position = Vector3(px, DIP.y + 0.1, pz)
		_toz.restart()
		_toz.emitting = true
	for b in _kab:   # kasktan ve inerken gövdeden kabarcık
		var bt := fposmod(_t * 0.42 + b[1], 1.0)
		var bol: bool = _t < 41.0 or b[1] < 0.35
		b[0].visible = bol and bt < 0.96
		var bas: Vector3 = _oy.global_position + Vector3(0, 1.25, 0)
		b[0].position = bas + Vector3(b[2] * (1.0 + bt * 2.0) + sin(_t * 5.0 + b[1] * 40.0) * 0.06, bt * b[4] * 2.6, b[3] * (1.0 + bt))
		b[0].scale = Vector3.ONE * (0.6 + bt * 0.9)
	for i in _zom.size():   # karanlıkta kıpırdamadan durur, ışığa döner
		var z: Node3D = _zom[i]
		var ad := _ss(47.4 + i * 0.3, 50.4)
		z.walk = _t * 2.0 + i
		z.move = 0.35 * ad
		z.position.z += _dt * 0.35 * ad
		z.poz()
	if _t < 41.6:
		var u := _ss(37.2, 41.6)
		_bak(Vector3(lerpf(-1.2, -1.5, u), lerpf(-6.2, DIP.y + 0.75, u), lerpf(4.6, 4.2, u)), Vector3(lerpf(0.4, -0.3, u), lerpf(-3.2, DIP.y + 0.85, u), 0.0), 52.0)
	else:
		var u := _ss(41.6, 46.8)
		_bak(Vector3(lerpf(-1.9, -0.9, u), DIP.y + lerpf(1.0, 1.7, u), lerpf(3.4, 2.3, u)), Vector3(lerpf(0.0, 0.35, u), DIP.y + lerpf(0.8, 0.72, u), lerpf(-1.0, -5.5, u)), 48.0)


func _process(dt: float) -> void:
	dt = minf(dt, 0.1)
	if _son:
		_kare(0.0)
		return
	_t += dt
	_kare(dt)
	_perde.color.a = maxf(maxf(1.0 - _t / 1.2, _ss(36.7, 37.15) * (1.0 - _ss(37.25, 37.9))), _ss(SON - 0.8, SON))
	while _si < SESLER.size() and _t >= SESLER[_si][0]:
		Ses.cal(SESLER[_si][1], SESLER[_si][2], SESLER[_si][3])
		_si += 1
	_mot.volume_db = lerpf(-14.0, -60.0, _ss(10.6, 13.4))
	_mot.pitch_scale = 0.62 - 0.3 * _ss(10.6, 13.0)
	if _t > 37.2 and not _alt_bus:   # su altı uğultusu
		_alt_bus = true
		_amb.stream = load("res://varliklar/ses/amb_flow.mp3").duplicate()
		(_amb.stream as AudioStreamMP3).loop = true
		_amb.pitch_scale = 0.45
		_amb.volume_db = -5.0
		_amb.play()
	var v := 0.0
	for s in SOZ:
		if _t >= s[0] and _t < s[1]:
			_yazi.text = s[3]
			_ad.text = s[2] if s[2] != "" else str(Oturum.ad).to_upper()
			v = clampf(minf((_t - s[0]) / 0.25, (s[1] - _t) / 0.25), 0.0, 1.0)
	_yazi.modulate.a = v
	_ad.modulate.a = v
	if _t >= SON:
		_kapat()


func _kapat() -> void:
	if _son:
		return
	_son = true
	_g.visible = false
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_perde, "color:a", 1.0, 0.4)
	tw.tween_property(_amb, "volume_db", -45.0, 0.5)
	tw.tween_property(_mot, "volume_db", -60.0, 0.3)
	tw.chain().tween_callback(func() -> void:
		o.get_viewport().disable_3d = false
		bitti.emit())
