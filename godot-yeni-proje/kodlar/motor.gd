extends "res://kodlar/yol.gd"
## Motorsiklet bölümü: Korkuteli'den Panematikos'a. Hasan Usta'nın motoruyla gidilir; yol boyunca kaçılır, yandaki zombilere vurulur.
## Köprü yoktur: motor dereye uçar, yolun sonu yaya. Yalnız bu geçişte oynanır (_bayrak.mot). Yol kendi 3B dünyasında akar, motor z=0'da durur.

var BOY := 980.0
const TUNEL: Array = [430.0, 590.0]
var DURAK := [0.0, 300.0, 600.0]      # düşünce en son geçilenden devam
const CAN := 5
var YARI := 3.0
var yolu := 0.0
var hizi := 0.0
var mx := 0.0
var hx := 0.0
var can := CAN
var olen := 0
var ganimet := {}
var _nes: Array = []            # {s, t, x, n, ...}
var _dn: Dictionary = {}        # model önbelleği
var _asama := "gir"             # gir, sur, dus, son
var _at := 0.0
var _vs := 0.0                  # vuruş
var _vv := false
var _vyon := 1.0
var _sar := 0.0
var _saf := 0.0                 # çarptıktan sonra dokunulmazlık
var _hizlan := 0.0
var _par := -1                  # yönü tutan parmak
var _tekerler: Array = []
var _isikM: SpotLight3D
var _cevre: Environment
var _gunes: DirectionalLight3D
var _e0 := 0.0
var _g0 := 0.0
var _hud: Control
var _vb: TextureButton
var _bilgi: Label
var _cubuk: Control
var _ip: Label
var _sol := false
var _sag := false
var _zpool: Array = []
var _rng := RandomNumberGenerator.new()
var _y := 0.0                   # motorun yüksekliği (rampa)
var _yv := 0.0
var _tun: Node3D
var _kop: Node3D


func _tur() -> String:
	return "kamyonet"


func _sahne(ad: String) -> void:
	tas = _tur()
	super(ad)
	if tas == "kamyonet":
		_motor_kur()


func _motor_kur() -> void:
	_kamyonet.queue_free()
	_kamyonet = Node3D.new()
	_dunya.add_child(_kamyonet)
	for c in _dunya.get_children():
		if c is WorldEnvironment:
			_cevre = c.environment
		elif c is DirectionalLight3D:
			_gunes = c
		elif c is SpotLight3D or c is CPUParticles3D:
			c.queue_free()
	_e0 = _cevre.ambient_light_energy
	_g0 = _gunes.light_energy
	_tabela.visible = false
	var tg: Node = (load("res://varliklar/tasit.glb") as PackedScene).instantiate()
	var g := MeshInstance3D.new()
	g.mesh = (tg.get_node("motor") as MeshInstance3D).mesh
	g.material_override = _mat(Color(1.05, 1.05, 1.05))
	_kamyonet.add_child(g)
	for z in [-0.92, 0.72]:
		var t := MeshInstance3D.new()
		t.mesh = (tg.get_node("motorTeker") as MeshInstance3D).mesh
		t.material_override = _mat()
		t.position = Vector3(0, 0.33, z)
		_kamyonet.add_child(t)
		_tekerler.append(t)
	tg.free()
	_kisi = preload("res://kodlar/karakter.gd").new()
	_kamyonet.add_child(_kisi)
	_kisi.kur("f" if o.oyuncu.kadin else "m", Oturum.meslek_id(), false, true)
	_kisi.yaw = PI
	_kisi.position = Vector3(0, 0.12, 0.42)
	_kisi.binek = "motor"
	_kisi.tool_id = _silah()
	_boya(_kisi)
	_isikM = SpotLight3D.new()
	_isikM.light_color = Color("#ffe2a4")
	_isikM.light_energy = 7.0 * _nt
	_isikM.spot_range = 36.0
	_isikM.spot_angle = 30.0
	_isikM.position = Vector3(0, 1.1, -1.0)
	_isikM.rotation = Vector3(-0.07, 0, 0)
	_kamyonet.add_child(_isikM)
	var ar: Node = (load("res://varliklar/araclar.glb") as PackedScene).instantiate()
	for n in ["oto_sedan_hurda", "oto_minibus_yanik"]:
		_dn[n] = (ar.get_node(n) as MeshInstance3D).mesh
	for c in ar.get_children():
		if c is MeshInstance3D and str(c.name).begins_with("oto_"):
			_dn[str(c.name)] = c.mesh
	ar.free()
	_bolum_kur()
	_tunel_kur()


func _boya(k: Node3D) -> void:
	for m in k.find_children("*", "MeshInstance3D", true, false):
		for i in (m.mesh.get_surface_count() if m.mesh != null else 0):
			var sm = m.get_surface_override_material(i)
			if sm is ShaderMaterial and sm.get_shader_parameter("tex") != null and not k.zombi:
				var pm := _mat()
				pm.albedo_texture = sm.get_shader_parameter("tex")
				pm.vertex_color_use_as_albedo = false
				m.set_surface_override_material(i, pm)


## Elde savrulacak silah: çantadaki en güçlü yakın dövüş aleti, yoksa Hasan Usta'nın levyesi
func _silah() -> String:
	var en := "levye"
	var g := 0.0
	for t in o.aletler:
		var A: Dictionary = o.ALETLER[t.id]
		if t.id == "el" or A.has("gun") or A.has("rng") or A.has("rod") or A.has("kalkan") or A.has("dola") or A.has("kanca"):
			continue
		if float(A.dmg) > g:
			g = float(A.dmg)
			en = t.id
	return en


func _ekle(t: String, s: float, x: float, ek := {}) -> void:
	var e := {"t": t, "s": s, "x": x, "n": null}
	e.merge(ek)
	_nes.append(e)


func _bolum_kur() -> void:
	_rng.seed = 4242
	var oto: Array = _dn.keys().filter(func(k): return str(k).begins_with("oto_"))
	var s := 60.0
	while s < BOY - 90.0:
		var zor := s / BOY
		var r := _rng.randf()
		var tn: bool = s > TUNEL[0] and s < TUNEL[1]
		if r < 0.36:      # yolda dikilen zombiler
			for i in 1 + _rng.randi() % (2 + int(zor * 2.0)):
				_ekle("zombi", s + i * 2.2, _rng.randf_range(-YARI, YARI))
		elif r < 0.60:      # yandan koşup sarılan
			var yn := 1.0 if _rng.randf() < 0.5 else -1.0
			for i in 1 + int(_rng.randf() < 0.3 + zor * 0.4):
				_ekle("kosan", s + i * 7.0, yn * (YARI + 3.5) if not tn else yn * 3.2, {"yn": yn})
				yn = -yn
		elif r < 0.86:      # hurda araba ya da varil: bir şeridi kapatır
			var x := [-1.9, 1.9, 0.0][_rng.randi() % 3] as float
			_ekle("araba", s, x, {"m": oto[_rng.randi() % oto.size()], "d": _rng.randf_range(-0.5, 0.5)})
			if zor > 0.35 and _rng.randf() < 0.5:
				_ekle("zombi", s + 1.0, -signf(x) * _rng.randf_range(0.6, 2.4) if x != 0.0 else 2.4)
		else:
			_ekle("sandik", s, _rng.randf_range(-2.2, 2.2))
		s += lerpf(26.0, 15.0, zor)
	# sürü: tünelden hemen sonra yolu kesen sıra, tek boşluk
	var bos := _rng.randf_range(-1.6, 1.6)
	for i in 9:
		var x := -3.4 + i * 0.85
		if absf(x - bos) > 1.0:
			_ekle("zombi", 640.0 + absf(x - bos) * 0.6, x)
	_ekle("rampa", BOY - 7.0, 0.0)


func _tunel_kur() -> void:
	_tun = Node3D.new()
	_dunya.add_child(_tun)
	var L: float = TUNEL[1] - TUNEL[0]
	var t := _duz(Color("#4a4742"))
	for x in [-4.9, 4.9]:
		_kutu(Vector3(1.4, 6.0, L), Vector3(x, 3.0, -L / 2.0), t, _tun)
	_kutu(Vector3(11.2, 0.8, L), Vector3(0, 6.2, -L / 2.0), t, _tun)
	for z in [0.0, -L]:      # ağız: taş kemer ve dağ
		_kutu(Vector3(3.0, 8.4, 1.2), Vector3(-5.6, 4.2, z), _duz(Color("#7a756a")), _tun)
		_kutu(Vector3(3.0, 8.4, 1.2), Vector3(5.6, 4.2, z), _duz(Color("#7a756a")), _tun)
		_kutu(Vector3(14.0, 2.2, 1.2), Vector3(0, 7.3, z), _duz(Color("#6e695f")), _tun)
	for i in 12:
		var yn := -1.0 if i % 2 == 0 else 1.0
		_kutu(Vector3(10.0 + _rng.randf() * 8.0, 9.0 + _rng.randf() * 8.0, L / 6.0 + 4.0), Vector3(yn * (12.0 + _rng.randf() * 4.0), 3.0, -L * (int(i / 2.0) + 0.5) / 6.0), _duz(Color("#56613f")), _tun)
	for i in 8:      # titrek lambalar
		_kutu(Vector3(0.9, 0.08, 0.3), Vector3(0, 5.75, -12.0 - i * 20.0), _duz(Color("#ffd98a") if i % 3 != 1 else Color("#5a5348"), false), _tun)
	# sonda yıkık köprü: dere yatağı ve karşı ayak
	_kop = Node3D.new()
	_dunya.add_child(_kop)
	_kutu(Vector3(200, 0.3, 34), Vector3(0, 0.02, -17.0), _duz(Color("#3c4a42")), _kop)
	_kutu(Vector3(200, 0.1, 22), Vector3(0, 0.24, -17.0), _duz(Color("#3f7f8a")), _kop)
	for x in [-3.6, 3.6]:
		_kutu(Vector3(0.5, 1.3, 3.0), Vector3(x, 0.6, 1.0), _duz(Color("#7a756a")), _kop)
	_kutu(Vector3(8.0, 1.6, 1.2), Vector3(0, 0.5, -34.0), _duz(Color("#6e695f")), _kop)
	for i in 5:
		_kutu(Vector3(0.12, _rng.randf_range(0.5, 1.4), 0.12), Vector3(-2.6 + i * 1.3, 0.7, -0.4), _duz(Color("#733824")), _kop)


# ------------------------------------------------------------ kurulum
func kur(oyun: Node3D, ad: String) -> void:
	super(oyun, ad)
	for c in get_children():
		if c is SubViewportContainer:
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_g.offset_left = -76
	_g.text = "GEÇ ›"
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud)
	move_child(_hud, _perde.get_index())
	_vb = TextureButton.new()
	_vb.texture_normal = load("res://varliklar/arayuz/act.png")
	_vb.texture_pressed = load("res://varliklar/arayuz/act_dn.png")
	_vb.ignore_texture_size = true
	_vb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	_vb.anchor_left = 1.0
	_vb.anchor_right = 1.0
	_vb.anchor_top = 1.0
	_vb.anchor_bottom = 1.0
	_vb.offset_left = -132
	_vb.offset_right = -18
	_vb.offset_top = -190
	_vb.offset_bottom = -76
	_vb.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_vb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_vb.pressed.connect(_vurus)
	_hud.add_child(_vb)
	var ik := TextureRect.new()
	ik.texture = preload("res://kodlar/esya.gd").ikon(_silah())
	ik.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ik.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ik.set_anchors_preset(Control.PRESET_CENTER)
	ik.offset_left = -27
	ik.offset_right = 27
	ik.offset_top = -27
	ik.offset_bottom = 27
	ik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ik.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_vb.add_child(ik)
	_cubuk = Control.new()
	_cubuk.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_cubuk.offset_top = 14
	_cubuk.offset_bottom = 70
	_cubuk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cubuk.draw.connect(_cubuk_ciz)
	_hud.add_child(_cubuk)
	_bilgi = _etiket(26, 900)
	_bilgi.anchor_top = 0.2
	_bilgi.anchor_bottom = 0.3
	_bilgi.modulate.a = 0.0
	_ip = _etiket(14, 700)
	_ip.anchor_top = 0.86
	_ip.anchor_bottom = 0.9
	_ip.text = ""
	_yazi.anchor_top = 0.13
	_yazi.anchor_bottom = 0.25
	_ses.pitch_scale = 0.9


func _cubuk_ciz() -> void:
	var w := minf(_cubuk.size.x - 130.0, 420.0)
	var r := Rect2(16, 6, w, 14)
	_cubuk.draw_rect(r.grow(3), Color("#2a1a0c"))
	_cubuk.draw_rect(r.grow(2), Color("#7a5230"), false, 2.0)
	_cubuk.draw_rect(Rect2(r.position, Vector2(w * clampf(yolu / BOY, 0.0, 1.0), 14)), Color("#c79a32"))
	for d in DURAK:
		if d > 0.0:
			_cubuk.draw_rect(Rect2(16 + w * d / BOY - 1, 4, 2, 18), Color("#f1e4c3"))
	for i in CAN:      # motorun sağlamlığı
		_cubuk.draw_rect(Rect2(16 + i * 20, 32, 16, 10), Color("#2a1a0c"))
		_cubuk.draw_rect(Rect2(18 + i * 20, 34, 12, 6), Color("#c8342a") if i < can else Color("#4a3a2c"))
	_cubuk.draw_rect(Rect2(18 + CAN * 20, 30, 78, 18), Color(0.16, 0.10, 0.05, 0.75))
	_cubuk.draw_string(HUD.yazi_tipi(800), Vector2(24 + CAN * 20, 43), tr("%d zombi" % olen), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#f1e4c3"))


func _duyur(s: String, sure := 1.6) -> void:
	_bilgi.text = s
	var tw := create_tween()
	_bilgi.modulate.a = 1.0
	tw.tween_interval(sure)
	tw.tween_property(_bilgi, "modulate:a", 0.0, 0.4)


# ------------------------------------------------------------ kumanda
func _input(e: InputEvent) -> void:
	if _asama != "sur":
		return
	if e is InputEventKey:
		if e.keycode in [KEY_LEFT, KEY_A]:
			_sol = e.pressed
		elif e.keycode in [KEY_RIGHT, KEY_D]:
			_sag = e.pressed
		elif e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_J]:
			_vurus()
		return
	var en := minf(430.0, get_viewport().get_visible_rect().size.x)
	if e is InputEventScreenTouch:
		if e.pressed and _par < 0 and not _vb.get_global_rect().grow(10).has_point(e.position) and not _g.get_global_rect().has_point(e.position):
			_par = e.index
		elif not e.pressed and e.index == _par:
			_par = -1
	elif e is InputEventScreenDrag and e.index == _par:
		hx = clampf(hx + e.relative.x / en * 11.0, -YARI, YARI)
	elif e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT and _par < 0:
		hx = clampf(hx + e.relative.x / en * 11.0, -YARI, YARI)


func _vurus() -> void:
	if _asama != "sur" or _vs > 0.0:
		return
	_vs = 0.42
	_vv = false
	var en := 99.0      # en yakın zombinin olduğu yana vurur
	_vyon = -1.0 if mx > 0.0 else 1.0
	for q in _nes:
		if q.t in ["zombi", "kosan"] and q.n != null and not q.has("ol"):
			var z: float = -(q.s - yolu)
			if z > -5.0 and z < 1.6 and absf(q.x - mx) < 3.0:
				var u: float = absf(q.x - mx) + absf(z) * 0.5
				if u < en:
					en = u
					_vyon = 1.0 if q.x < mx else -1.0
	Ses.cal("swing", 0.7)


# ------------------------------------------------------------ akış
func _giris() -> Array:
	return ["Kaya düşmüş, yol kapalı. Kamyonet geçmez.", "Hasan Usta motorunu verdi. “Çizersen küserim,” dedi."]


func _basla_soz() -> String:
	return "SÜR!"


func _son_soz() -> Array:
	return ["Motor gitti. Hasan Usta küsecek.", "Karşı yakadayım. Gerisi yaya.", "%d zombi yolda kaldı." % olen if olen > 0 else "Sanatoryumun ışığı görünüyor."]


func _bitti_yaz() -> void:
	o._bayrak["mot"] = 1
	o._bayrak["motN"] = olen


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_t += dt
	_at += dt
	if _son:
		return
	match _asama:
		"gir":
			_kare(dt)
			hizi = lerpf(hizi, 9.0, dt)
			yolu += hizi * dt * 0.6
			var S: Array = _giris()
			var i := int(_t / 2.6)
			if i < S.size():
				_yazi.text = S[i]
				_yazi.modulate.a = clampf(minf(fmod(_t, 2.6) / 0.3, (2.6 - fmod(_t, 2.6)) / 0.3), 0.0, 1.0)
			else:
				_yazi.modulate.a = 0.0
				_asama = "sur"
				_ip.text = "Parmağını kaydır: yön      Düğme: vur"
				_duyur(_basla_soz(), 1.0)
		"sur":
			_sur_kare(dt)
			_kare(dt)
			if yolu > 90.0 and _ip.text != "":
				_ip.text = ""
		"dus":
			hizi = lerpf(hizi, 0.0, dt * 4.0)
			_kare(dt)
			if _at > 1.5:
				_bastan()
		"son":
			_son_kare(dt)
	if _gec and _asama != "son":
		_gec = false
		_asama = "son"
		_at = 3.2
	_cubuk.queue_redraw()


func _sur_kare(dt: float) -> void:
	_hizlan = maxf(0.0, _hizlan - dt)
	_saf = maxf(0.0, _saf - dt)
	var tam := lerpf(15.0, 20.5, clampf(yolu / BOY, 0.0, 1.0)) + (5.0 if _hizlan > 0.0 else 0.0)
	hizi = move_toward(hizi, tam, dt * 7.0)
	yolu += hizi * dt
	if _sol or _sag:
		hx = clampf(hx + (float(_sag) - float(_sol)) * dt * 6.5, -YARI, YARI)
	if _vs > 0.0:
		_vs -= dt
		if not _vv and _vs < 0.25:
			_vv = true
			_isabet()
	if yolu > BOY - 95.0 and not has_meta("uy"):
		set_meta("uy", 1)
		_duyur("KÖPRÜ YOK!", 2.0)
		Ses.cal("alarmZ", 0.8)
	for q in _nes:
		if q.has("ol") or q.n == null:
			continue
		var z: float = -(q.s - yolu)
		var dx: float = q.x - mx
		match str(q.t):
			"zombi":
				if z > -16.0 and z < -1.0:      # üstüne yürür
					q.x += signf(-dx) * minf(absf(dx), 0.9 * dt)
				if z > -0.9 and z < 0.8 and absf(dx) < 0.62:
					_devir(q, signf(dx) if dx != 0.0 else 1.0, 0.7)
					_carp(1)
			"kosan":
				if z > -13.0:      # yandan yetişip yapışır
					q.s += hizi * dt * (0.985 if z < -0.4 else 1.0) if z > -1.6 else hizi * dt * 0.25
					q["ya"] = float(q.get("ya", 0.0)) + dt
					var hed: float = mx + float(q.yn) * 1.15
					q.x = move_toward(q.x, hed, dt * 3.4)
					if absf(q.x - hed) < 0.15 and z > -2.2:
						q["tut"] = float(q.get("tut", 0.0)) + dt
						if q.tut > 1.7:      # vurulmazsa çeker
							q.tut = 0.0
							_carp(1)
							_devir(q, q.yn, 0.4)
					if q.ya > 6.0:
						q["ol"] = 0.0
			"araba":
				if z > -2.3 and z < 2.0 and absf(dx) < 1.42 and _saf <= 0.0:
					_carp(2)
					hx = clampf(q.x + (2.0 if dx < 0.0 else -2.0), -YARI, YARI)
					mx = lerpf(mx, hx, 0.5)
			"sandik":
				if z > -1.2 and z < 1.0 and absf(dx) < 0.95:
					q["ol"] = 9.0
					q.n.visible = false
					var g: Array = [["konserve", 2], ["bandaj", 1], ["benzin", 1], ["civi", 6], ["demir", 3], ["mermi", 4]][_rng.randi() % 6]
					ganimet[g[0]] = int(ganimet.get(g[0], 0)) + int(g[1])
					_patla(Vector3(q.x, 0.5, z), Color("#8b6844"), 10)
					_duyur("+%d %s" % [g[1], str(o.ESYALAR[g[0]][0])], 0.8)
					Ses.cal("sandik", 0.8)
					if g[0] == "benzin":
						_hizlan = 3.0
			"rampa":
				if z > -0.5:
					_asama = "son"
					_at = 0.0
					_yv = 6.4
					Ses.cal("bmetal", 0.9)


func _isabet() -> void:
	var n := 0
	for q in _nes:
		if q.t in ["zombi", "kosan"] and q.n != null and not q.has("ol"):
			var z: float = -(q.s - yolu)
			var dx: float = q.x - mx
			if z > -3.1 and z < 1.5 and absf(dx) < 2.3 and (dx < 0.35 if _vyon > 0.0 else dx > -0.35):
				_devir(q, signf(dx) if absf(dx) > 0.05 else -_vyon, 1.0)
				olen += 1
				n += 1
				if n >= 2:
					break
	if n > 0:
		Ses.vurus(false)
		_sar = maxf(_sar, 0.12)
		Oturum.titre(25, 0.6)
		if n > 1:
			_duyur("İKİSİ BİRDEN!", 0.7)


func _devir(q: Dictionary, yn: float, guc: float) -> void:
	q["ol"] = 0.0
	q["vx"] = yn * (4.5 + 2.0 * _rng.randf()) * guc
	q["vy"] = 3.6 * guc
	q["y"] = 0.0
	_patla(Vector3(q.x, 1.1, -(q.s - yolu)), Color("#5a1613"), 12)


func _carp(n: int) -> void:
	if _saf > 0.0:
		return
	can -= n
	_saf = 1.1
	_sar = 0.35
	hizi *= 0.55
	Ses.cal("bmetal", 1.0)
	Oturum.titre(120, 1.0)
	_patla(Vector3(mx, 0.6, -0.8), Color("#ffb04a"), 12)
	if can <= 0:
		_asama = "dus"
		_at = 0.0
		_duyur("DÜŞTÜN", 1.2)
		Ses.cal("dusme", 0.9)


func _bastan() -> void:
	var d := 0.0
	for k in DURAK:
		if yolu > k + 5.0:
			d = k
	yolu = d
	hizi = 6.0
	can = CAN
	mx = 0.0
	hx = 0.0
	_saf = 2.0
	for q in _nes:
		if q.n != null:
			_birak(q)
		if q.s > d:
			q.erase("ol")
			q.erase("tut")
			q.erase("ya")
			if q.has("x0"):
				q.x = q.x0
				q.s = q.s0
	_kisi.rotation = Vector3.ZERO
	_asama = "sur"
	_duyur("BİR DAHA", 1.0)


## Rampa, uçuş, motorun dereye düşüşü
func _son_kare(dt: float) -> void:
	if _at < 2.3:
		var y := 0.35 if _at < 0.9 else 1.0      # ağır çekim
		_y += _yv * dt * y
		_yv -= 9.8 * dt * y
		yolu += hizi * dt * y * (1.0 if _y > -0.3 else 0.15)
		if _at > 0.55:      # sürücü motordan ayrılır
			_kisi.position += Vector3(0, 1.7 * dt * y, -3.4 * dt * y)
			_kisi.rotation.x -= 1.1 * dt * y
			_kisi.binek = ""
		_kamyonet.rotation.x = move_toward(_kamyonet.rotation.x, -0.75, dt * 0.55 * y)
		if _y < -0.4 and not has_meta("su"):
			set_meta("su", 1)
			_patla(Vector3(mx, 0.3, 0), Color("#cfe6ea"), 40)
			Ses.cal("adimSu", 1.0, 0.7)
			_ses.stop()
		_kare(dt)
		return
	if not has_meta("bit"):
		set_meta("bit", 1)
		_g.visible = false
		_hud.visible = false
		_bitti_yaz()
		var tw := create_tween()
		tw.tween_property(_perde, "color:a", 1.0, 0.7)
		move_child(_yazi, -1)
	if _ses.playing:
		_ses.stop()
	var S: Array = _son_soz()
	var tt := _at - 3.2
	var i := int(tt / 2.3)
	if tt < 0.0:
		return
	if i < S.size() and not _gec:
		_yazi.text = S[i]
		_yazi.modulate.a = clampf(minf(fmod(tt, 2.3) / 0.3, (2.3 - fmod(tt, 2.3)) / 0.3), 0.0, 1.0)
	else:
		_yazi.modulate.a = 0.0
		if hazir:
			_son = true
			for k in ganimet:
				o.ver(k, int(ganimet[k]))
			o.xp_ekle(60 + olen * 6)
			o.get_viewport().disable_3d = false
			bitti.emit()


# ------------------------------------------------------------ çizim
func _nesne(q: Dictionary) -> void:
	if not q.has("x0"):
		q["x0"] = q.x
		q["s0"] = q.s
	match str(q.t):
		"zombi", "kosan":
			var k: Node3D = _zpool.pop_back() if not _zpool.is_empty() else null
			if k == null:
				k = preload("res://kodlar/karakter.gd").new()
				k.zombi_tur = "normal"
				k.kilik = k.GIYSI.sec("korkuteli" if _rng.randf() < 0.5 else "sarikaya")
				_dunya.add_child(k)
				k.kur("m", "isz", true, true)
			k.visible = true
			k.rotation = Vector3.ZERO
			q.n = k
		"araba":
			var m := MeshInstance3D.new()
			m.mesh = _dn[q.m]
			m.material_override = _mat()
			m.rotation.y = PI * 0.5 + float(q.d)
			_dunya.add_child(m)
			q.n = m
		"sandik":
			var m := MeshInstance3D.new()
			m.mesh = Modeller._meshler_ham.get("chest")
			m.material_override = _mat()
			_dunya.add_child(m)
			q.n = m
		"rampa":
			var n := Node3D.new()
			_dunya.add_child(n)
			var k2 := _kutu(Vector3(3.6, 0.16, 5.4), Vector3(0, 0.42, 0), _duz(Color("#8b6844")), n)
			k2.rotation.x = 0.17
			for x in [-1.6, 0.0, 1.6]:
				_kutu(Vector3(0.16, 0.9, 0.16), Vector3(x, 0.4, -2.3), _duz(Color("#5a4029")), n)
			q.n = n


func _birak(q: Dictionary) -> void:
	if q.t in ["zombi", "kosan"]:
		q.n.visible = false
		_zpool.append(q.n)
	else:
		q.n.queue_free()
	q.n = null


func _kare(dt: float) -> void:
	if _kop == null or _kisi == null:      # sahne daha kurulmadı
		return
	for q in _seritler:
		for k in q[1].size():
			var y: Array = q[1][k]
			var z := 12.0 - fposmod(float(y[1]) - yolu, q[2])
			q[0].set_instance_transform(k, Transform3D(Basis(Vector3.UP, y[3]).scaled(Vector3.ONE * float(y[2])), Vector3(y[0], 0 if absf(y[0]) < 4.3 or not _tunelde(yolu - z) else -30, z)))
	_ufuk.position = Vector3(sin(_t * 0.12) * 1.5 - mx * 0.4, -0.1, -104.0 + yolu / BOY * 30.0)
	for q in _nes:
		var z: float = -(float(q.s) - yolu)
		if z < -95.0 or z > 9.0:
			if q.n != null:
				_birak(q)
			continue
		if q.has("ol") and float(q.ol) >= 2.0:
			if q.n != null:
				_birak(q)
			continue
		if q.n == null:
			if q.t == "kosan" and z < -40.0:
				continue
			_nesne(q)
		var n: Node3D = q.n
		if q.t in ["zombi", "kosan"]:
			if q.has("ol"):
				q.ol += dt
				q.x += float(q.vx) * dt
				q.vy -= 11.0 * dt
				q.y = maxf(0.1, float(q.y) + float(q.vy) * dt)
				q.s += hizi * 0.25 * dt
				n.kol_yuk = 0.6
				n.poz()
				n.transform = Transform3D(Basis(Vector3.UP, q.ol * 3.0) * Basis(Vector3.RIGHT, -minf(1.5, q.ol * 4.0)) * n.transform.basis, Vector3(q.x, q.y, z))
				continue
			n.position = Vector3(q.x, 0, z)
			var kos: bool = q.t == "kosan"
			n.yaw = atan2(mx - q.x, -z) if not kos or z < -1.5 else PI - float(q.yn) * 0.7
			n.walk += dt * (13.0 if kos else 5.0)
			n.move = 1.0 if kos else 0.5
			n.lunge = 1.0 if (z > -3.5 and absf(q.x - mx) < 1.6) else 0.0
			n.poz()
			n.position = Vector3(q.x, 0, z)
		else:
			n.position = Vector3(q.x, 0, z)
	_tun.position.z = -(TUNEL[0] - yolu)
	_tun.visible = _tun.position.z > -140.0 and _tun.position.z < 170.0 + 12.0
	_kop.position.z = -(BOY - yolu)
	_kop.visible = _kop.position.z > -110.0
	# ışık: tünelde far
	var ic := clampf(minf(yolu - TUNEL[0], TUNEL[1] - yolu) / 10.0, 0.0, 1.0)
	_cevre.ambient_light_energy = lerpf(_e0, 0.16, ic)
	_gunes.light_energy = lerpf(_g0, 0.0, ic)
	_isikM.light_energy = maxf(7.0 * _nt, 9.0 * ic)
	# motor
	var onceki := mx
	mx = lerpf(mx, hx, 1.0 - exp(-dt * 7.0))
	var yat := clampf((mx - onceki) / maxf(dt, 0.001) * 0.05, -0.42, 0.42)
	_kamyonet.position = Vector3(mx, _y + absf(sin(_t * 21.0)) * 0.012 * minf(1.0, hizi / 10.0), 0)
	if _asama == "dus":
		_kamyonet.rotation = Vector3(0, minf(_at * 2.0, 1.3), -minf(_at * 3.0, 1.35))
	else:
		_kamyonet.rotation.z = lerpf(_kamyonet.rotation.z, -yat, minf(1.0, dt * 9.0))
		_kamyonet.rotation.y = lerpf(_kamyonet.rotation.y, -yat * 0.6, minf(1.0, dt * 9.0))
	_kamyonet.visible = _saf <= 0.0 or _asama != "sur" or fmod(_t, 0.16) < 0.1
	for t in _tekerler:
		t.rotation.x = -yolu / 0.33
	_kisi.yatis = _kamyonet.rotation.z
	_kisi.vt = 1.0 - _vs / 0.42 if _vs > 0.0 else -1.0
	_kisi.vtip = "yan"
	_kisi.vyon = _vyon
	var kr: Vector3 = _kisi.rotation
	var kp: Vector3 = _kisi.position
	_kisi.poz()
	_kisi.position = kp
	if _asama == "son":
		_kisi.transform.basis = Basis(Vector3.RIGHT, kr.x) * _kisi.transform.basis
	_sar = maxf(0.0, _sar - dt)
	var s := Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), 0) * _sar * 0.35
	var hz := clampf((hizi - 12.0) / 12.0, 0.0, 1.0)
	_cam.position = Vector3(mx * 0.55 - 0.3, 3.1 + _y * 0.35, 5.6 + hz * 0.5) + s
	_cam.look_at(Vector3(mx * 0.7, 1.9 + _y * 0.2, -9.0))
	_cam.rotation.z += -_kamyonet.rotation.z * 0.10 if _asama == "sur" else 0.0
	Oturum.kamera_oran(_cam, 48.0 + hz * 9.0)
	if _ses.playing:
		_ses.volume_db = lerpf(_ses.volume_db, -12.0, minf(1.0, dt * 2.0))
		_ses.pitch_scale = lerpf(_ses.pitch_scale, 0.95 + hizi * 0.05 + sin(_t * 3.0) * 0.02, minf(1.0, dt * 3.0))


func _tunelde(s: float) -> bool:
	return s > TUNEL[0] - 6.0 and s < TUNEL[1] + 6.0 or s > BOY - 2.0


func _patla(p: Vector3, c: Color, n: int) -> void:
	var e := CPUParticles3D.new()
	e.one_shot = true
	e.amount = n
	e.lifetime = 0.7
	e.explosiveness = 1.0
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE * 0.1
	e.mesh = bm
	e.material_override = _duz(c, false)
	e.direction = Vector3(0, 0.8, 0.6)
	e.spread = 60.0
	e.initial_velocity_min = 2.0
	e.initial_velocity_max = 5.5
	e.position = p
	_dunya.add_child(e)
	e.emitting = true
	get_tree().create_timer(1.2).timeout.connect(e.queue_free)
