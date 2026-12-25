extends CanvasLayer
## Su altı bölümü (karşıdan görünüş): batan tekneden Ana Merkez'in su altı kapağına. Bitince "bitti" yayar.
## Harita: uretim-araclari/sualti_arazi.py + sualti_dizi.py · modeller: sualti_model.py, sualti2_model.py · elbise: dalgic.gd
## x sağa, y yukarı (0 = su yüzü), z kameraya; oyuncu z = 0 düzleminde yürür.
signal bitti

const HUD := preload("res://kodlar/hud.gd")
const KARAKTER := preload("res://kodlar/karakter.gd")
const DALGIC := preload("res://kodlar/dalgic.gd")
const BOY := Vector2(132, 86)
const HIZ := 2.7
const GOREV := ["Nefesliğe ulaş", "Kabloyu izle", "Kafesleri incele", "Kabloyu izle", "Kapağı aç"]
const HAVA_SN := 1.55          # saniyede giden hava
const ZHP := [3, 3, 6]

var o: Node3D
var J: Dictionary
var vp: SubViewport
var dunya: Node3D
var cam: Camera3D
var mat_env: ShaderMaterial
var mats := {}
var fon: ShaderMaterial
var maske: Image
var isikI: Image
var oy: Node3D
var _dg: RefCounted
var px := 14.6
var py := -12.0
var gy := -12.0          # görünen (yumuşatılmış) yükseklik
var vx := 0.0
var vy := 0.0
var yon := 1.0
var _yy := 1.0           # dönüş yumuşatması
var yerde := true
var itki := 0.0          # zıplarken kalan itiş
var dusus := 0.0
var can := 100.0
var hava := 100.0
var vur_t := -1.0
var vur_n := 0
var _vurdu := false
var bekle_v := false
var yara := 0.0
var olu := 0.0
var g := 0               # görev sırası
var np := -1             # son nefeslik
var kf := {}             # okunan kafesler
var sn := {}             # açılan sandıklar
var v7 := 0.0            # yedinci vana: 0..1
var tahta_ok := false
var carkA := 0.0
var kap := 0.0           # kapak çarkı: 0..1
var kap_ac := -1.0
var dalga := -1
var son := false
var son_t := 0.0
var T := 0.0
var zom: Array = []
var kab: Array = []
var kab_mm: MultiMesh
var bal: Array = []
var ana: Array = []
var vat: Array = []
var yen: Array = []
var _huz: Node3D
var _koni: Node3D
var _iz: MeshInstance3D
var _iz_t := 0.0
var _cark: Node3D
var _kapi: Node3D
var _kcark: Node3D
var _kisik: MeshInstance3D
var _kar: MultiMesh
var _karp: Array = []
var _kamx := 0.0
var _kamy := 0.0
var _sars := 0.0
var _soluk := 0.0
var _adim := 0.0
var R := RandomNumberGenerator.new()
# arayüz
var perde: ColorRect
var kirmizi: ColorRect
var l_gorev: Label
var l_alt: Label
var l_ad: Label
var l_yan: Label
var saat: Control
var ui: Control
var can_c: Control
var stick: TextureRect
var knob: TextureRect
var b_vur: TextureButton
var b_el: TextureButton
var l_el: Label
var kart: Control
var joy := Vector2.ZERO
var joy_id := -99
var joy0 := Vector2.ZERO
var el_basili := false
var soz: Array = []
var soz_t := 0.0
var bot := Callable()    # sınama: her karede çağrılır, tuşları kendisi basar
var _amb: AudioStreamPlayer
var _amb2: AudioStreamPlayer


func kur(oyun: Node3D, kayit := {}) -> void:
	o = oyun
	layer = 36
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 50
	o.add_child(self)
	o.get_viewport().disable_3d = true
	R.seed = 7
	for y in ["tekne", "sualti", "sualti_1"]:
		Modeller.glb_ekle("res://varliklar/%s.glb" % y)
	J = JSON.parse_string(FileAccess.get_file_as_string("res://veri/sualti.json"))
	maske = (load("res://veri/sualti_yer.png") as Texture2D).get_image()
	var it: Texture2D = load("res://veri/sualti_isik.png")
	isikI = it.get_image()
	for im in [maske, isikI]:
		if im.is_compressed():
			im.decompress()
	var kapl := SubViewportContainer.new()
	kapl.stretch = true
	kapl.set_anchors_preset(Control.PRESET_FULL_RECT)
	kapl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kapl)
	vp = SubViewport.new()
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.scaling_3d_scale = o.get_viewport().scaling_3d_scale
	kapl.add_child(vp)
	dunya = Node3D.new()
	vp.add_child(dunya)
	_dunya_kur(it)
	_canli_kur()
	_arayuz()
	_yukle(kayit)
	_ses_kur()
	_kare(0.0)


func _yukle(k: Dictionary) -> void:
	g = int(k.get("g", 0))
	np = int(k.get("np", -1))
	tahta_ok = bool(k.get("t", false))
	v7 = float(k.get("v7", 0.0))
	for q in k.get("kf", []):
		kf[int(q)] = 1
	for q in k.get("sn", []):
		sn[int(q)] = 1
	if np >= 0:
		px = J.nefes[np][0]
		py = J.nefes[np][1] + 0.1
	py = _zemin(px, py + 1.0)
	gy = py
	_kamx = px
	_kamy = py
	_gorev_yaz()


func kayit() -> Dictionary:
	return {"g": g, "np": np, "t": tahta_ok, "v7": v7, "kf": kf.keys(), "sn": sn.keys()}


# ------------------------------------------------------------ dünya
func _mat(emit := 0.0, sal := 0.0, arazi := false) -> ShaderMaterial:
	var k := "%s|%s|%s" % [emit, sal, arazi]
	if not mats.has(k):
		var m: ShaderMaterial = mat_env.duplicate()
		m.set_shader_parameter("emit", emit)
		m.set_shader_parameter("sal", sal)
		m.set_shader_parameter("arazi", arazi)
		mats[k] = m
	return mats[k]


func _koy(ad: String, ata: Node3D, tr: Transform3D, emit := 0.0, sal := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = Modeller._meshler_ham.get(ad)
	mi.material_override = _mat(emit, sal)
	mi.transform = tr
	ata.add_child(mi)
	return mi


static func _tr(x: float, y: float, z: float, yaw := 0.0, s := 1.0, don := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.BACK, don) * Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), Vector3(x, y, z))


func _dunya_kur(it: Texture2D) -> void:
	var we := WorldEnvironment.new()
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR
	en.background_color = Color(0.01, 0.035, 0.05)
	en.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	we.environment = en
	dunya.add_child(we)
	cam = Camera3D.new()
	cam.near = 4.0
	cam.far = 160.0
	dunya.add_child(cam)
	var gi := Image.create(256, 256, false, Image.FORMAT_L8)
	var rg := RandomNumberGenerator.new()
	rg.seed = 3
	for a in 256:
		for b in 256:
			gi.set_pixel(a, b, Color(rg.randf(), 0, 0))
	var gur := ImageTexture.create_from_image(gi)
	mat_env = ShaderMaterial.new()
	mat_env.shader = preload("res://shaderlar/sualti_yan.gdshader")
	mat_env.set_shader_parameter("isik", it)
	mat_env.set_shader_parameter("gur", gur)
	var ar: Node3D = (load("res://varliklar/sualti_arazi.scn") as PackedScene).instantiate()
	for c in ar.get_children():
		c.material_override = _mat(0.0, 0.0, true)
	dunya.add_child(ar)
	# arka plan
	fon = ShaderMaterial.new()
	fon.shader = preload("res://shaderlar/sualti_fon.gdshader")
	fon.set_shader_parameter("gur", gur)
	var f := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(220, 110)
	f.mesh = qm
	f.material_override = fon
	f.position = Vector3(66, -40, -16)
	f.custom_aabb = AABB(Vector3(-200, -100, -20), Vector3(400, 200, 40))
	dunya.add_child(f)
	# ışık huzmeleri: biri arkada biri önde
	_huz = Node3D.new()
	dunya.add_child(_huz)
	for q in [[-7.0, Vector3(0.17, 0.33, 0.30)], [1.6, Vector3(0.075, 0.14, 0.13)]]:
		var h := MeshInstance3D.new()
		var hm := QuadMesh.new()
		hm.size = Vector2(130, 42)
		h.mesh = hm
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaderlar/sualti_huzme.gdshader")
		m.set_shader_parameter("isik", it)
		m.set_shader_parameter("renk", q[1])
		h.material_override = m
		h.position = Vector3(65, -21, q[0])
		_huz.add_child(h)
	# dekor: aynı modeller 22 m'lik dilimlerde tek çizim
	var gr := {}
	for n in J.nesne:
		var a: String = n[0]
		var k := "%s|%d|%d" % [a, int(n[1] / 22.0), int(-n[2] / 24.0)]
		if not gr.has(k):
			gr[k] = []
		gr[k].append(_tr(n[1], n[2], n[3], n[4], n[5], n[6]))
	for k in gr:
		var a: String = k.split("|")[0]
		var sal := 0.10 if "Cayir" in a else (0.05 if "ysUzun" in a or "osun" in a else (0.03 if "elpaze" in a or "mercan" in a.to_lower() else 0.0))
		for ek in ["", "L"]:
			var ms: Mesh = Modeller._meshler_ham.get(a + ek)
			if ms == null:
				continue
			_cok(ms, gr[k], _mat(0.0 if ek == "" else 1.0, sal))
	# kablo
	var kt: Array = []
	var K: Array = J.kablo
	for i in K.size() - 1:
		var a := Vector2(K[i][0], K[i][1])
		var b := Vector2(K[i + 1][0], K[i + 1][1])
		var d := b - a
		var t := Transform3D(Basis(Vector3.BACK, d.angle()) * Basis(Vector3.UP, PI / 2.0), Vector3((a.x + b.x) / 2, (a.y + b.y) / 2 - 0.1, -0.75))
		t.basis = t.basis * Basis.from_scale(Vector3(0.85, 0.85, d.length() / 2.0 * 1.03))
		kt.append(t)
	for i in range(0, kt.size(), 24):
		_cok(Modeller._meshler_ham["saKablo"], kt.slice(i, i + 24), _mat())
	# yedinci vananın çarkı ve öteki çarklar
	for n in J.nesne:
		if str(n[0]).begins_with("brVana"):
			var c := _koy("brCark", dunya, _tr(n[1], n[2] + 1.68 * n[5], n[3] + 1.0 * n[5], 0, 1.25 * n[5]))
			if n[0] == "brVana7":
				_cark = c
	# kapak
	_kapi = Node3D.new()
	_kapi.position = Vector3(J.kapak[0], J.kapak[1] + 3.1, -2.2)
	dunya.add_child(_kapi)
	_koy("kpDaire", _kapi, Transform3D.IDENTITY)
	_kcark = Node3D.new()
	_kapi.add_child(_kcark)
	_koy("kpCark", _kcark, Transform3D.IDENTITY)
	_kisik = _isiklik(Vector3(J.kapak[0], J.kapak[1] + 3.1, -3.0), 5.0, Color(1.0, 0.86, 0.55))
	_kisik.visible = false
	# lamba haleleri
	for l in J.isik:
		var c := Color(l[3], l[4], l[5]) * 0.17
		if l[2] > 4.0:
			_isiklik(Vector3(l[0], -l[1], -1.0), l[2] * 0.62, c)
	# marine kar: suda asılı tozlar
	_kar = MultiMesh.new()
	_kar.transform_format = MultiMesh.TRANSFORM_3D
	_kar.mesh = _kup(0.045, Color(0.75, 0.9, 0.88, 0.5))
	_kar.instance_count = 90
	for i in 90:
		_karp.append([R.randf(), R.randf(), R.randf_range(-3.0, 2.2), R.randf() * TAU, R.randf_range(0.5, 1.4)])
	_mmi(_kar)
	# ölü dalgıç
	var od: Node3D = KARAKTER.new()
	dunya.add_child(od)
	od.kur("m", "itf", false, true)
	_parca_gizle(od)
	var d2 := DALGIC.new()
	d2.kur(od)
	d2.hepsi()
	od.set_meta("d", d2)
	od.yaw = -1.1
	od.otur = 1.0
	od.poz()
	od.position = Vector3(J.olu[0], J.olu[1] - 0.52, -0.95)
	if not tahta_ok:
		_koy("dgTahta", dunya, Transform3D(Basis(Vector3.RIGHT, -0.5).scaled(Vector3.ONE * 1.3), Vector3(J.olu[0] - 0.75, J.olu[1] + 0.12, -0.35)))


func _cok(ms: Mesh, tr: Array, m: Material) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = ms
	mm.instance_count = tr.size()
	for i in tr.size():
		mm.set_instance_transform(i, tr[i])
	_mmi(mm).material_override = m


func _mmi(mm: MultiMesh) -> MultiMeshInstance3D:
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	dunya.add_child(mi)
	return mi


func _duz(c: Color, ekle := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.disable_fog = true
	if c.a < 1.0 or ekle:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if ekle:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return m


func _kup(b: float, c: Color) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = Vector3.ONE * b
	m.material = _duz(c)
	return m


static var _hale: Texture2D

func _isiklik(p: Vector3, r: float, c: Color) -> MeshInstance3D:
	if _hale == null:
		var im := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		for a in 32:
			for b in 32:
				var u := clampf(1.0 - Vector2(a - 15.5, b - 15.5).length() / 15.5, 0, 1)
				im.set_pixel(a, b, Color(1, 1, 1, u * u))
		_hale = ImageTexture.create_from_image(im)
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE * r * 2.0
	mi.mesh = q
	var m := _duz(c, true)
	m.albedo_texture = _hale
	mi.material_override = m
	mi.position = p
	dunya.add_child(mi)
	return mi


func _parca_gizle(k: Node3D) -> void:
	for p in [k.leg_l, k.leg_r, k.torso, k.arm_l, k.arm_r, k.head]:
		if p:
			p.visible = k._yeni == null


# ------------------------------------------------------------ canlılar
func _canli_kur() -> void:
	oy = KARAKTER.new()
	dunya.add_child(oy)
	oy.kur(Oturum.cins, "itf", false, true)
	_parca_gizle(oy)
	_dg = DALGIC.new()
	_dg.kur(oy)
	_dg.hepsi()
	oy.tool_id = "zipkinSu"
	# fener ışığı: önündeki saydam koni
	_koni = Node3D.new()
	dunya.add_child(_koni)
	var km := MeshInstance3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in [[0, -.14, 0, 0], [6.6, -2.1, 1, 0], [6.6, 1.5, 1, 1], [0, -.14, 0, 0], [6.6, 1.5, 1, 1], [0, .14, 0, 1]]:
		st.set_uv(Vector2(v[2], v[3]))
		st.add_vertex(Vector3(v[0], v[1], 0))
	km.mesh = st.commit()
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaderlar/sualti_huzme.gdshader")
	m.set_shader_parameter("koni", true)
	m.set_shader_parameter("renk", Vector3(0.40, 0.32, 0.17))
	km.material_override = m
	_koni.add_child(km)
	_iz = MeshInstance3D.new()     # zıpkının suda bıraktığı iz
	var im := QuadMesh.new()
	im.size = Vector2(1.1, 0.05)
	_iz.mesh = im
	_iz.material_override = _duz(Color(0.7, 0.95, 1.0, 0.0), true)
	dunya.add_child(_iz)
	kab_mm = MultiMesh.new()
	kab_mm.transform_format = MultiMesh.TRANSFORM_3D
	kab_mm.mesh = _kup(1.0, Color(0.74, 0.94, 0.96, 0.62))
	kab_mm.instance_count = 170
	_mmi(kab_mm).custom_aabb = AABB(Vector3(-10, -100, -10), Vector3(160, 120, 20))
	for b in J.balik:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = Modeller._meshler_ham["dnBalik%d" % int(b[3])]
		mm.instance_count = int(b[4])
		var mi := _mmi(mm)
		mi.material_override = _mat()
		mi.custom_aabb = AABB(Vector3(b[0] - 9, b[1] - 5, b[2] - 6), Vector3(18, 10, 12))
		var l: Array = []
		var f0 := R.randf() * TAU
		for i in int(b[4]):
			l.append([R.randfn() * 1.5, R.randfn() * 0.7, R.randfn() * 0.8, f0 + R.randfn() * 0.25, R.randf_range(0.85, 1.35), Vector2.ZERO])
		bal.append([mm, Vector3(b[0], b[1], b[2]), l, R.randf_range(2.6, 4.2)])
	for a in J.ana:
		var n := _koy("dnAna", dunya, _tr(a[0], a[1], a[2], R.randf() * 6.0, 1.0), 0.72)
		ana.append([n, n.position, R.randf() * TAU, _isiklik(n.position, 2.2, Color(0.26, 0.20, 0.46)), 0.0])
	for v in J.vatoz:
		vat.append([_koy("dnVatoz", dunya, _tr(v[0], v[1], v[2], PI / 2, 2.4 * v[3])), v, R.randf() * TAU])
	for y in J.yengec:
		yen.append([_koy("dnYengec", dunya, _tr(y[0], y[1], y[2], 0, 1.5)), y[0], 1.0, R.randf() * 3.0, y[1]])
	for q in J.zombi:
		_zombi_ekle(q[0], q[1], int(q[2]))


func _zombi_ekle(x: float, y: float, tur: int) -> Dictionary:
	var z := {"x": x, "y": y, "x0": x, "tur": tur, "hp": ZHP[tur], "k": null, "w": R.randf() * 6.0, "yon": -1.0, "hal": "gomulu" if tur == 1 else "bekle", "t": 0.0, "g": 0.0, "vur": 0.0, "aday": R.randi() % 4, "m": 0.0, "sars": 0.0}
	zom.append(z)
	return z


# ------------------------------------------------------------ çarpışma
func dolu(x: float, y: float) -> bool:
	var i := int(floor(x * 4.0))
	var j := int(floor((2.0 - y) * 4.0))
	if i < 0 or i >= maske.get_width() or j >= maske.get_height():
		return true
	if j < 0:
		return false
	return maske.get_pixel(i, j).r < 0.5


## y'den aşağı ilk zemin (y yukarı)
func _yer1(x: float, y: float) -> float:
	var j := int(floor((2.0 - y) * 4.0))
	var i := clampi(int(floor(x * 4.0)), 0, maske.get_width() - 1)
	while j < maske.get_height() - 1 and (j < 0 or maske.get_pixel(i, j).r > 0.5):
		j += 1
	return 2.0 - j / 4.0


func _zemin(x: float, y: float) -> float:
	var t := 0.0
	var en := -999.0
	var l: Array = []
	for a in [0.0, -0.3, -0.15, 0.15, 0.3]:
		if a != 0.0 and dolu(x + a, y + 0.9):   # yandaki duvar zemin sayılmaz
			continue
		var v := _yer1(x + a, y + 0.9)
		l.append(v)
		en = maxf(en, v)
	var n := 0
	for v in l:
		if en - v < 0.8:
			t += v
			n += 1
	return t / n


func _duvar(x: float, y: float) -> bool:
	return dolu(x, y + 0.95) or dolu(x, y + 1.6)


# ------------------------------------------------------------ oyun
func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	T += dt
	if son:
		son_t += dt
		_kare(dt)
		return
	if bot.is_valid():
		bot.call(self, dt)
	if kart != null:
		_kare(dt)
		return
	_oyuncu(dt)
	_zombiler(dt)
	_olaylar(dt)
	_kare(dt)


func _tus() -> Vector2:
	var v := joy
	if not bot.is_valid():
		if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT): v.x = -1
		if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT): v.x = 1
		if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP): v.y = -1
	return v


func _oyuncu(dt: float) -> void:
	yara = maxf(0.0, yara - dt)
	if olu > 0.0:
		olu += dt
		vx *= 0.92
		py = maxf(_zemin(px, py), py - dt * 0.6)
		if olu > 2.6:
			_dirilt()
		return
	var v := _tus()
	var mes: bool = el_basili and bool(_cevre().get("tut", false))
	var hx := 0.0
	if absf(v.x) > 0.22 and not mes:
		hx = clampf(v.x * 1.25, -1, 1)
	if vur_t >= 0.0:
		hx *= 0.25
	if hx != 0.0 and vur_t < 0.0:
		yon = signf(hx)
	var ivme := 7.0 if yerde else 3.2
	vx = move_toward(vx, hx * HIZ * (1.0 if yerde else 0.85), ivme * dt)
	var nx := px + vx * dt
	var onu := nx + signf(vx) * 0.32
	if absf(vx) > 0.01 and (_duvar(onu, py) or _yer1(onu, py + 0.9) - py > 0.72):
		vx = 0.0
	else:
		px = nx
	px = clampf(px, 2.0, 130.0)
	var ze := _zemin(px, py)
	if yerde:
		if ze < py - 0.6:
			yerde = false
			vy = 0.0
		else:
			py = move_toward(py, ze, dt * 5.0)
			if v.y < -0.55 and not mes:
				yerde = false
				vy = 2.9
				itki = 0.75
				Ses.cal("fokur", 0.35, 0.9)
				_toz(px, py, 5)
	else:
		itki = maxf(0.0, itki - dt)
		vy += (1.6 if v.y < -0.4 and itki > 0.0 else -4.2) * dt
		vy = clampf(vy, -3.1, 3.2)
		py += vy * dt
		dusus += dt if vy < 0.0 else 0.0
		if vy > 0.0 and (dolu(px, py + 1.95)):
			vy = 0.0
		if py <= ze and vy <= 0.0:
			if dusus > 0.5:
				_toz(px, ze, 14)
				Ses.cal("dusme", minf(0.3 + dusus * 0.25, 0.9), 0.55)
				_sars = minf(0.16, dusus * 0.06)
			py = ze
			yerde = true
			vy = 0.0
			dusus = 0.0
	# adım
	if yerde and absf(vx) > 0.4:
		_adim += absf(vx) * dt
		if _adim > 1.05:
			_adim = 0.0
			Ses.cal("adimTas", 0.28, 0.6)
			_toz(px - yon * 0.15, py, 2)
	# hava
	hava = maxf(0.0, hava - HAVA_SN * (0.72 if o != null and o.envanter.has("kamisNefes") else 1.0) * dt)
	for b in J.baca:
		if absf(px - b[0]) < 0.8 and py - b[1] < 3.0 and py - b[1] > -0.6:
			hava = minf(100.0, hava + 15.0 * dt)
	for i in 2:
		var n: Array = J.nefes[i]
		if absf(px - n[0]) < 1.35 and absf(py - n[1]) < 1.6:
			hava = minf(100.0, hava + 45.0 * dt)
			can = minf(100.0, can + 9.0 * dt)
			if np != i:
				np = i
				Ses.cal("koruk", 0.8, 0.8)
				yan("Kayıt noktası")
				if i == 0 and g == 0:
					_gorev(1)
					soyle("", "Babamlar buna nefeslik derdi. Hava hâlâ taze.") if false else soyle("", "İçinde hava var. Nefeslik diyorlardı buna.")
				elif i == 1:
					soyle("", "Bir nefeslik daha. Bu, onların yaptığı.")
				_kaydet()
	if hava <= 0.0:
		can -= 11.0 * dt
		if fmod(T, 1.2) < dt:
			Ses.cal("hurtM" if Oturum.cins == "m" else "hurtF", 0.5, 0.7)
	elif hava < 25.0 and fmod(T, 1.6) < dt:
		Ses.cal("kalp", 0.8, 1.0)
	if can <= 0.0:
		olu = 0.01
		vur_t = -1.0
		Ses.cal("deathM" if Oturum.cins == "m" else "deathF", 0.6, 0.6)
	# zıpkın
	if bekle_v and vur_t < 0.0:
		vur_t = 0.0
		vur_n = 1 - vur_n
		_vurdu = false
		var hz = _hedef(2.9)
		if hz != null:
			yon = 1.0 if hz.x > px else -1.0
	bekle_v = false
	if vur_t >= 0.0:
		var on := vur_t
		vur_t += dt / 0.52
		if on < 0.36 and vur_t >= 0.36:
			Ses.cal("swing", 0.6, 0.6)
			_iz_t = 1.0
			if yerde:
				vx += yon * 1.5
		if not _vurdu and vur_t >= 0.42:
			_vurdu = true
			_sapla()
		if vur_t >= 1.0:
			vur_t = -1.0


func _hedef(r: float) -> Variant:
	var en = null
	for z in zom:
		if z.k != null and z.hp > 0 and z.hal != "gomulu" and not (z.hal == "cik" and z.t < 1.0) and absf(z.y - py) < 1.7 and absf(z.x - px) < r and (en == null or absf(z.x - px) < absf(en.x - px)):
			en = z
	return en


func _sapla() -> void:
	var n := 0
	for z in zom:
		var d: float = (z.x - px) * yon
		if z.k == null or z.hp <= 0 or z.hal == "gomulu" or (z.hal == "cik" and z.t < 1.0) or absf(z.y - py) > 1.7 or d < -0.3 or d > 2.35 or n > 1:
			continue
		n += 1
		z.hp -= 1
		z.vur = 0.22
		z.sars = 0.38 if z.tur != 2 else 0.15
		z.g = yon * (1.8 if z.tur != 2 else 0.7)
		z.hal = "kos"
		Ses.cal("sapla", 0.9, 0.8)
		Oturum.titre(18)
		_sars = 0.09
		for i in 9:
			_kabar(z.x + R.randf_range(-.2, .2), z.y + 1.25 + R.randf_range(-.25, .3), R.randf_range(-.2, .5), R.randf_range(.04, .10), 0.8)
		if z.hp <= 0:
			z.hal = "olu"
			z.t = 0.0
			Ses.zombi_ses("h", 0.5, 0.7)


func _hasar(m: float, kx: float) -> void:
	if yara > 0.0 or olu > 0.0:
		return
	can -= m
	yara = 0.8
	vx = kx * 3.2
	_sars = 0.2
	Oturum.titre(60)
	Ses.cal("hurtM" if Oturum.cins == "m" else "hurtF", 0.6, 0.75)
	hava = maxf(0.0, hava - 4.0)
	for i in 10:
		_kabar(px + yon * .2, gy + 1.6, 0.3, R.randf_range(.05, .13), 1.2)


func _dirilt() -> void:
	olu = 0.0
	can = 100.0
	hava = 100.0
	if np >= 0:
		px = J.nefes[np][0]
		py = J.nefes[np][1] + 0.2
	else:
		px = 14.6
		py = -12.0
	py = _zemin(px, py + 0.5)
	gy = py
	_kamx = px
	_kamy = py
	vx = 0.0
	yerde = true
	for z in zom:
		if z.hp > 0 and absf(z.x - px) < 6.0 and absf(z.y - py) < 3.0:
			z.x = z.x0
			z.hal = "bekle"
	perde.color.a = 1.0
	soyle("", "Bir daha dene. Havana bak.")


func _zombiler(dt: float) -> void:
	for z in zom:
		var dx: float = px - z.x
		var ad := absf(dx)
		var yak: bool = ad < 15.0 and absf(py - z.y) < 17.0
		if z.k == null:
			if yak and not (z.hal == "olu" and z.t > 5.0):
				var k: Node3D = KARAKTER.new()
				dunya.add_child(k)
				k.zombi_tur = ["normal", "normal", "zirhli"][z.tur]
				k.kur("m", ["isz", "ins", "ask", "itf"][z.aday], true, true)
				_parca_gizle(k)
				k.olcek = 1.16 if z.tur == 2 else 1.0
				z.k = k
			continue
		if not yak and ad > 19.0:
			z.k.queue_free()
			z.k = null
			if z.hal == "olu":
				z.t = 9.0
			continue
		z.t += dt
		z.vur = maxf(0.0, z.vur - dt)
		z.sars = maxf(0.0, z.sars - dt)
		if absf(z.g) > 0.02:
			var nx: float = z.x + z.g * dt
			if not _duvar(nx, z.y) and _zemin(nx, z.y) > z.y - 0.7:
				z.x = nx
			z.g *= exp(-dt * 5.0)
		z.m = move_toward(z.m, 0.0, dt * 2.0)
		var on: bool = ad < 7.6 and absf(py - z.y) < 2.6 and olu == 0.0
		match str(z.hal):
			"gomulu":
				if ad < 3.4 and absf(py - z.y) < 2.0:
					z.hal = "cik"
					z.t = 0.0
					Ses.zombi_ses("n", 0.6, 0.6)
			"cik":
				if fmod(z.t, 0.12) < dt:
					_toz(z.x + R.randf_range(-.4, .4), z.y, 2)
				if z.t > 1.3:
					z.hal = "kos"
			"bekle":
				if on:
					z.hal = "kos"
					Ses.zombi_ses("n", 0.45, 0.6)
			"kos":
				if not on and z.t > 1.0 and ad > 9.0:
					z.hal = "bekle"
				elif z.sars <= 0.0 and z.vur <= 0.0:
					z.yon = signf(dx) if ad > 0.1 else z.yon
					if ad < 1.2 and absf(py - z.y) < 1.4:
						z.hal = "saldir"
						z.t = 0.0
					elif absf(py - z.y) < 2.6:
						var h: float = [1.15, 1.25, 0.8][z.tur]
						var nx: float = z.x + z.yon * h * dt
						var bos := true
						for q in zom:
							if q != z and q.k != null and q.hp > 0 and absf(q.x - nx) < 0.75 and absf(q.x - px) < ad and absf(q.y - z.y) < 1.0:
								bos = false
						if bos and not _duvar(nx + z.yon * .3, z.y) and _zemin(nx, z.y) > z.y - 0.8:
							z.x = nx
							z.w += dt * h * 3.4
							z.m = 0.9
			"saldir":
				if z.sars > 0.0:
					z.hal = "kos"
				elif z.t > 0.55 and z.t - dt <= 0.55:
					if ad < 1.45 and absf(py - z.y) < 1.4:
						_hasar([9.0, 9.0, 16.0][z.tur], z.yon)
				elif z.t > 1.15:
					z.hal = "kos"
					z.t = 0.0
		if z.hal != "olu":
			z.y = lerpf(z.y, _zemin(z.x, z.y), minf(1.0, dt * 9.0))
		var k: Node3D = z.k
		var gom := 0.0
		var don := 0.0
		if z.hal == "gomulu":
			gom = 2.0
		elif z.hal == "cik":
			gom = 1.9 * (1.0 - smoothstep(0.1, 1.2, z.t)) + 0.0
		var ats: float = clampf(z.t / 0.55, 0, 1) - clampf((z.t - 0.6) / 0.4, 0, 1) if z.hal == "saldir" else 0.0
		k.yaw = lerp_angle(k.yaw, z.yon * 1.22, minf(1.0, dt * 7.0))
		k.walk = z.w + (T * 1.1 if z.m < 0.1 else 0.0)
		k.move = maxf(z.m, 0.12)
		k.lunge = ats
		k.kol_yuk = clampf(ats * 1.4, 0, 1) if z.t < 0.55 else 0.0
		k.flash_ayarla(z.vur * 3.2)
		k.poz()
		var yuk := 0.0
		if z.hal == "olu":
			var e := smoothstep(0.0, 1.5, z.t)
			don = -z.yon * e * 1.45
			yuk = 0.55 * sin(minf(z.t / 1.7, 1.0) * PI) + 0.14 * e - maxf(0.0, z.t - 6.0) * 0.12
			if z.t > 13.0:
				k.queue_free()
				z.k = null
				continue
		else:
			don = -z.yon * (0.10 * z.m + 0.24 * ats) + (z.yon * 0.35 * z.sars / 0.45)
		k.basis = Basis(Vector3.BACK, don) * k.basis
		k.position = Vector3(z.x, z.y - gom + yuk - 0.03, 0.12 * sin(z.x0 * 7.0))


# ------------------------------------------------------------ etkileşim ve görevler
func _cevre() -> Dictionary:
	if olu > 0.0:
		return {}
	var l: Array = []
	if not tahta_ok:
		l.append({"x": J.olu[0] - 0.7, "y": J.olu[1], "ad": "OKU", "f": _tahta})
	var kn := 0
	for n in J.nesne:
		if str(n[0]).begins_with("suKafes"):
			if g >= 2 and not kf.has(kn):
				l.append({"x": n[1], "y": n[2], "ad": "BAK", "f": _kafes.bind(kn)})
			kn += 1
	l.append({"x": J.panel[0], "y": J.panel[1], "ad": "BAK", "f": func() -> void: soyle("PANEL", "TASFİYE HAZIR. DENİZİ İÇERİ AL: ONAY BEKLENİYOR.")})
	for i in J.sandik.size():
		if not sn.has(i):
			l.append({"x": J.sandik[i][0], "y": J.sandik[i][1], "ad": "AÇ", "f": _sandik.bind(i)})
	if v7 < 1.0:
		l.append({"x": J.vana[0], "y": J.vana[1], "ad": "ÇEVİR" if tahta_ok else "BAK", "tut": tahta_ok, "vana": 1, "f": func() -> void:
			if not tahta_ok: soyle("", "Yedi numaralı vana. Sonuna kadar açık.")})
	if kap < 1.0:
		l.append({"x": J.kapak[0], "y": J.kapak[1], "ad": "ÇEVİR", "tut": true, "kapak": 1, "f": func() -> void: pass})
	elif kap_ac > 2.6:
		l.append({"x": J.kapak[0], "y": J.kapak[1], "ad": "GİR", "f": _bitir})
	var en := {}
	var ed := 1.5
	for q in l:
		var d := absf(px - q.x)
		if d < ed and absf(py - q.y) < 1.8:
			ed = d
			en = q
	return en


func etkiles() -> void:
	var c := _cevre()
	if c.is_empty():
		return
	Ses.cal("tik", 0.5)
	c.f.call()


func _olaylar(dt: float) -> void:
	var c := _cevre()
	if el_basili and not c.is_empty() and c.get("tut", false) and yara <= 0.0:
		vx = 0.0
		if c.has("vana"):
			v7 = minf(1.0, v7 + dt / 4.2)
			carkA += dt * 3.0
			_carkSes(dt)
			if v7 >= 1.0:
				_vana_kapandi()
		elif c.has("kapak"):
			if dalga < 0:
				dalga = 0
				for q in [[J.kapak[0] - 7.5, 0], [J.kapak[0] + 6.4, 0], [J.kapak[0] - 4.5, 1], [J.kapak[0] + 3.6, 1]]:
					var z := _zombi_ekle(q[0], _zemin(q[0], J.kapak[1] + 0.8), q[1])
					z.hal = "kos" if q[1] == 0 else "gomulu"
				Ses.zombi_ses("n", 0.8, 0.5)
				soyle("", "Çarkın sesi onları uyandırdı.")
			kap = minf(1.0, kap + dt / 7.5)
			_carkSes(dt)
			if kap >= 0.5 and dalga == 0:
				dalga = 1
				_zombi_ekle(J.kapak[0] - 8.0, _zemin(J.kapak[0] - 8.0, J.kapak[1] + 0.8), 2).hal = "kos"
			if kap >= 1.0:
				kap_ac = 0.0
				Ses.cal("kilitAc", 1.0, 0.6)
				Ses.cal("agirKapi", 1.0, 0.7)
				_sars = 0.35
				if g < 4:
					_gorev(4, false)
				l_gorev.text = "İçeri gir"
				soyle("", "Açıldı.")
	if kap_ac >= 0.0:
		kap_ac += dt
		if kap_ac < 2.6:
			_sars = maxf(_sars, 0.05)
			for i in 2:
				var a := R.randf() * TAU
				_kabar(J.kapak[0] + cos(a) * 2.3, J.kapak[1] + 3.1 + sin(a) * 2.3, -1.6, R.randf_range(.07, .2), 1.4)
	if g == 3 and px > 85.0 and py < -66.0:
		_gorev(4)
	# açık vana suyu çeker
	if v7 < 1.0 and absf(px - J.vana[0]) < 9.0 and absf(py - J.vana[1]) < 4.0 and R.randf() < dt * 14.0:
		var a := R.randf_range(-3.2, 3.2)
		kab.append({"p": Vector3(J.vana[0] + a, J.vana[1] + R.randf_range(1.0, 4.4), -1.0), "s": R.randf_range(.03, .07), "h": 0.0, "f": 0.0, "t": 0.0, "em": Vector3(J.vana[0], J.vana[1] + 1.9, -1.2)})


var _cs := 0.0
func _carkSes(dt: float) -> void:
	_cs -= dt
	if _cs <= 0.0:
		_cs = 0.55
		Ses.cal("creak", 0.8, R.randf_range(0.6, 0.75))
		Oturum.titre(14)


func _tahta() -> void:
	tahta_ok = true
	Ses.cal("sandik", 0.7, 0.7)
	_kart_ac("tahta", func() -> void:
		if g < 2:
			_gorev(2)
		soyle("", "Yedi numara nerede? Neden önemliydi?")
		_kaydet())


func _kafes(i: int) -> void:
	kf[i] = 1
	var s: String = ["Etiket: B-7 / 31. Kapısı hâlâ kilitli.", "Etiket: B-7 / 33. Kafes boş, zincir kopuk.", "Kapı içeriden kırılmış.", "Etiket: B-7 / 36. Üstünde hapishane numarası var.", "Bu da içeriden açılmış. Demiri bükmüşler.", "Etiketin tarihi dün. Hâlâ indiriyorlar."][i % 6]
	soyle("", s)
	if g == 2:
		if kf.size() >= 3:
			_gorev(3)
		else:
			_gorev_yaz()
	_kaydet()


func _sandik(i: int) -> void:
	sn[i] = 1
	Ses.cal("sandik", 0.9, 0.8)
	var ad: Array = []
	for e in J.sandik[i][2]:
		o.envanter[e[0]] = int(o.envanter.get(e[0], 0)) + int(e[1])
		ad.append("%d %s" % [int(e[1]), o.esya_isim(str(e[0]))])
	yan("+ " + ", ".join(ad))
	_kaydet()


func _vana_kapandi() -> void:
	Ses.cal("bmetal", 1.0, 0.5)
	_sars = 0.12
	o.envanter["kunye7"] = 1
	o._bayrak["vana7"] = 1
	_kart_ac("kunye", func() -> void:
		soyle("", "Kapandı. Hiçbir şey olmadı.")
		var y := get_tree().create_timer(4.4, true)
		y.timeout.connect(func() -> void:
			if is_inside_tree() and not son: soyle("", "“Kuru kalsın.” Ne kuru kalsın?"))
		_gorev_yaz()
		_kaydet())


func _gorev(n: int, ses := true) -> void:
	g = n
	if ses:
		Ses.cal("gorevTamam", 0.8)
	_gorev_yaz()
	var tw := create_tween()
	l_gorev.modulate = Color(1.6, 1.5, 0.7)
	tw.tween_property(l_gorev, "modulate", Color.WHITE, 1.4)


func _gorev_yaz() -> void:
	var s: String = GOREV[clampi(g, 0, 4)]
	if g == 2:
		s += "  %d/3" % mini(kf.size(), 3)
	if tahta_ok and v7 < 1.0:
		s += "\n7 numaralı vanayı kapat"
	l_gorev.text = s


func _kaydet() -> void:
	o._bayrak["su"] = kayit()
	if o.has_method("kaydet") and not bot.is_valid():
		o.kaydet()


# ------------------------------------------------------------ görüntü
func _toz(x: float, y: float, n: int) -> void:
	for i in n:
		kab.append({"p": Vector3(x + R.randf_range(-.35, .35), y + R.randf_range(0.02, 0.2), R.randf_range(-.3, .7)), "s": R.randf_range(.05, .13), "h": 0.16, "f": R.randf_range(-1, 1), "t": 1.6, "toz": 1})


func _kabar(x: float, y: float, z: float, s: float, h := 1.0) -> void:
	if kab.size() < 165:
		kab.append({"p": Vector3(x, y, z), "s": s, "h": h, "f": R.randf() * TAU, "t": 0.0})


func _gs(ad: String, v) -> void:
	RenderingServer.global_shader_parameter_set(ad, v)


func _isik_al(x: float, y: float) -> Color:
	return isikI.get_pixel(clampi(int(x * 4), 0, isikI.get_width() - 1), clampi(int((2.0 - y) * 4), 0, isikI.get_height() - 1))


func _kare(dt: float) -> void:
	# --- oyuncu duruşu
	gy = lerpf(gy, py, minf(1.0, dt * (16.0 if yerde else 60.0))) if dt > 0.0 else py
	_yy = move_toward(_yy, yon, dt * 7.0)
	oy.yaw = _yy * 1.18 if absf(_yy) > 0.02 else 0.0
	var ak := clampf(absf(vx) / HIZ, 0, 1)
	oy.crouch = 0
	oy.kol_yuk = 0.0
	oy.atk_y = 0.0
	oy.atk_z = 0.0
	var egim := -yon * 0.13 * ak
	var itx := 0.0
	oy.atk_var = false
	if yerde:
		oy.walk += absf(vx) * dt * 2.75
		oy.move = ak
	else:                       # süzülme: bacaklar ağır makas, kollar açık
		oy.walk += dt * 2.6
		oy.move = 0.5
		oy.atk_var = true
		oy.atk = -0.75 + 0.12 * sin(T * 2.2)
		egim = -yon * (0.10 + clampf(-vy * 0.05, -0.1, 0.12))
	if vur_t >= 0.0:              # geri çek, sapla, geri al
		oy.atk_var = true
		var u := vur_t
		var ge := smoothstep(0.0, 0.32, u) * (1.0 - smoothstep(0.32, 0.46, u))
		var sa := smoothstep(0.32, 0.46, u) * (1.0 - smoothstep(0.62, 1.0, u))
		var ust := 0.0 if vur_n == 0 else -0.24     # bir alttan bir üstten; uç hep öne bakar
		oy.atk = lerpf(lerpf(-0.45, -0.24 + ust, ge), -0.06 + ust, sa)
		oy.atk_y = 0.0
		itx = yon * (0.55 * sa - 0.26 * ge)
		egim = -yon * (0.24 * sa - 0.10 * ge)
		oy.yaw = yon * lerpf(1.18, 1.42, sa)
		if yerde and ak < 0.3:
			oy.move = 0.75 * maxf(sa, ge * 0.4)
			oy.walk = PI / 2 * 1.0
	elif el_basili and (_cevre().get("tut", false)) and yara <= 0.0:   # çark çevirme
		oy.atk_var = true
		oy.atk = -1.35 + 0.35 * sin(T * 5.0)
		oy.yaw = PI - 0.25
	oy.tool_id = "" if el_basili and _cevre().get("tut", false) else "zipkinSu"
	if olu > 0.0:
		var e := smoothstep(0.0, 1.4, olu)
		egim = yon * 1.4 * e
	oy.flash_ayarla(maxf(0.0, yara - 0.6) * 4.0)
	oy.poz()
	oy.basis = Basis(Vector3.BACK, egim) * oy.basis
	oy.position = Vector3(px + itx, gy + (0.02 if yerde else 0.0) + (0.2 * minf(olu, 1.0)), 0.0)
	if son_t > 0.0:              # kapaktan içeri, bacadan yukarı
		var su := smoothstep(0.0, 1.3, son_t)
		oy.yaw = PI
		oy.move = 0.6
		oy.walk += dt * 5.0
		oy.poz()
		oy.position = Vector3(lerpf(px, J.kapak[0], su), gy + 0.75 * su + maxf(0.0, son_t - 1.3) * 1.1, -2.9 * su)
	# zıpkın izi
	_iz_t = maxf(0.0, _iz_t - dt * 5.0)
	(_iz.material_override as StandardMaterial3D).albedo_color.a = _iz_t * 0.45
	_iz.position = Vector3(px + itx + yon * 0.95, gy + 0.80, 0.4)
	# --- ışık
	var L := _isik_al(px, gy + 1.1)
	var der := smoothstep(6.0, 34.0, -gy)
	var lm := Vector3(L.r * L.r, L.g * L.g, L.b * L.b) * 2.4
	var fg := lerpf(0.55, 1.35, smoothstep(12.0, 40.0, -gy)) * (0.96 + 0.04 * sin(T * 17.0) * sin(T * 7.0))
	if hava < 12.0:
		fg *= 0.8 + 0.2 * sin(T * 9.0)
	var fp := Vector3(px + yon * 1.0, gy + 1.45, 1.3)
	_gs("mz_l0", Vector4(fp.x, fp.y, fp.z, 6.2))
	_gs("mz_c0", Vector3(1.5, 1.16, 0.62) * fg)
	for q in ["mz_c1", "mz_c2", "mz_c3"]:
		_gs(q, Vector3.ZERO)
	_gs("mz_sun_dir", Vector3(0.25, 0.75, 0.6).normalized())
	var gk := Vector3(0.30, 0.66, 0.66).lerp(Vector3(0.24, 0.56, 0.66), der) * L.a
	_gs("mz_sun", gk * 0.75 + lm * 0.35)
	_gs("mz_amb", gk * 0.85 + lm * 0.62 + Vector3(0.16, 0.21, 0.24))
	_gs("mz_fog_near", 500.0)
	_gs("mz_fog_far", 900.0)
	_gs("mz_fenc", Vector3.ZERO)
	for q in ["mz_hava", "mz_lamb"]:
		_gs(q, Vector4.ZERO)
	_koni.position = Vector3(px + yon * 0.36, gy + 1.5, 0.2)
	_koni.scale = Vector3(yon, 1, 1)
	_koni.rotation.z = -yon * 0.10 + egim * 0.5
	_koni.visible = olu == 0.0 and not el_basili
	((_koni.get_child(0) as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("renk", Vector3(0.40, 0.32, 0.18) * fg * lerpf(0.55, 1.0, der))
	# --- çarklar, kapak
	if _cark:
		_cark.rotation.z = -carkA
	_kcark.rotation.z = -kap * 14.0
	if kap_ac >= 0.0:
		var u := smoothstep(0.5, 2.6, kap_ac)
		_kapi.position.x = J.kapak[0] + u * 4.7
		_kapi.position.z = -2.2 - smoothstep(0.0, 0.5, kap_ac) * 0.55
		_kapi.rotation.z = -u * 2.0
		_kisik.visible = true
		(_kisik.material_override as StandardMaterial3D).albedo_color = Color(1.0, 0.86, 0.55) * u * 0.9
	# --- kabarcıklar
	for b in J.baca:
		if absf(b[0] - px) < 11.0 and absf(b[1] - gy) < 16.0 and R.randf() < dt * 8.0:
			_kabar(b[0] + R.randf_range(-.13, .13), b[1] + .5, -.5 + R.randf_range(-.1, .1), R.randf_range(.05, .16))
	_soluk += dt
	if _soluk > 2.7:
		_soluk = 0.0
		Ses.cal("fokur", 0.22, 1.25)
	if _soluk < 0.7 and R.randf() < dt * 13.0 and dt > 0.0:
		_kabar(px + yon * 0.12, gy + 1.85, 0.25, R.randf_range(.04, .10))
	var i := 0
	var kal: Array = []
	for q in kab:
		q.t += dt
		var s: float = q.s
		if q.has("em"):
			var d: Vector3 = q.em - q.p
			q.p += d.normalized() * dt * (1.0 + q.t * 4.0)
			if d.length() < 0.25:
				continue
		elif q.has("toz"):
			q.p += Vector3(q.f * 0.35, q.h, 0) * dt
			q.t += dt * 0.6
			s *= 1.0 + (q.t - 1.6) * 0.9
			s *= clampf((3.6 - q.t) / 1.2, 0, 1)
			if q.t > 3.6:
				continue
		else:
			q.p.y += dt * 1.55 * q.h * (0.8 + q.s * 2.5)
			q.p.x += sin(q.t * 4.0 + q.f) * dt * 0.3
			if q.t > 6.0 or (q.t > 0.5 and dolu(q.p.x, q.p.y + 0.2)) or q.p.y > -0.3:
				continue
			s *= clampf(q.t * 6.0, 0.2, 1.0)
		if i < 170:
			kab_mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * s), q.p))
			i += 1
			kal.append(q)
	kab = kal
	kab_mm.visible_instance_count = i
	# --- balıklar
	for b in bal:
		var m: Vector3 = b[1]
		if absf(m.x - _kamx) > 15.0 or absf(m.y - _kamy) > 18.0:
			continue
		var l: Array = b[2]
		for n in l.size():
			var q: Array = l[n]
			var a: float = q[3] + T * 0.42
			var p := m + Vector3(cos(a) * b[3] + q[0], q[1] + 0.15 * sin(T * 1.7 + q[3] * 9.0), sin(a) * 1.3 + q[2])
			var kc := Vector2(p.x - px, p.y - gy - 1.0)
			var u := clampf(1.0 - kc.length() / 3.0, 0, 1)
			q[5] = (q[5] as Vector2).lerp(kc.normalized() * u * 2.4, minf(1.0, dt * 5.0))
			p += Vector3(q[5].x, q[5].y, 0)
			var yw := atan2(-sin(a) * b[3], cos(a) * 1.3) + 0.18 * sin(T * 9.0 + n)
			(b[0] as MultiMesh).set_instance_transform(n, Transform3D(Basis(Vector3.UP, yw).scaled(Vector3.ONE * q[4]), p))
	for a in ana:
		var p: Vector3 = a[1] + Vector3(sin(T * 0.4 + a[2]) * 0.5, sin(T * 0.8 + a[2]) * 0.45, 0)
		a[0].position = p
		var s := 1.0 + 0.13 * sin(T * 2.6 + a[2])
		a[0].scale = Vector3(s, 2.0 - s, s) * 1.1
		a[3].position = p + Vector3(0, 1.4, -0.5)
	for v in vat:
		var x: float = v[1][0] + 22.0 * sin(T * 0.07 + v[2])
		v[0].position = Vector3(x, v[1][1] + sin(T * 0.5) * 0.6, v[1][2])
		v[0].rotation = Vector3(0.5, PI / 2 if cos(T * 0.07 + v[2]) > 0.0 else -PI / 2, 0.16 * sin(T * 2.2))
	for y in yen:
		y[3] -= dt
		if y[3] < 0.0:
			y[2] = [0.0, 1.0, -1.0][R.randi() % 3]
			y[3] = R.randf_range(0.6, 2.4)
		var kac := absf(px - y[0].position.x) < 1.6 and absf(gy - y[4]) < 2.0
		if kac:
			y[2] = signf(y[0].position.x - px) * 2.6
		y[0].position.x = clampf(y[0].position.x + y[2] * dt * 0.5, y[1] - 2.0, y[1] + 2.0)
		y[0].position.y = _yer1(y[0].position.x, y[4] + 1.2) + absf(sin(T * 14.0)) * 0.04 * absf(y[2])
	# --- kamera
	var e := vp.size
	var dik: bool = e.y >= e.x
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	var gh := 16.4 if dik else 12.0
	cam.fov = 26.0
	var uz := gh / 2.0 / tan(deg_to_rad(13.0))
	var ey: float = gy + gh * (0.17 if dik else 0.18)
	_kamx = lerpf(_kamx, px + yon * (0.9 if dik else 2.0), minf(1.0, dt * 2.6)) if dt > 0.0 else px
	_kamy = lerpf(_kamy, ey, minf(1.0, dt * (4.0 if yerde else 6.5))) if dt > 0.0 else ey
	_sars = maxf(0.0, _sars - dt * 0.35)
	var sr := Vector3(sin(T * 61.0), sin(T * 53.0), 0) * _sars
	var yar := gh * float(e.x) / maxf(e.y, 1.0) * 0.5
	var cx := clampf(_kamx, yar, 132.0 - yar)
	var hedef := Vector3(cx, _kamy, 0) + sr
	cam.position = hedef + Vector3(0, 3.6, uz)
	cam.look_at(hedef)
	fon.set_shader_parameter("kam", Vector3(cx, _kamy, 0))
	_huz.visible = _kamy > -44.0
	# --- toz kar
	for n in 90:
		var q: Array = _karp[n]
		var w := yar * 2.0 + 4.0
		var x := cx + (fposmod(q[0] * w - cx * 1.0 + T * 0.12 * q[4], w) - w / 2.0)
		var y := _kamy + (fposmod(q[1] * (gh + 4.0) - _kamy - T * 0.16 * q[4], gh + 4.0) - (gh + 4.0) / 2.0)
		_kar.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * q[4] * (0.0 if y > -0.3 else 1.0)), Vector3(x + 0.2 * sin(T * 0.6 + q[3]), y, q[2])))
	_arayuz_kare(dt)


# ------------------------------------------------------------ arayüz
func _et(boy: int, kal := 800, renk := Color("#f4e6c8")) -> Label:
	var l: Label = o.hud.etiket(boy, kal, renk)
	add_child(l)
	return l


func _dg_(ad: String, on: String, sag: float, alt: float, boy: float) -> TextureButton:
	var b: TextureButton = o._dugme(ui, ad, on, sag, alt, boy)
	b.toggle_mode = false
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	return b


func _arayuz() -> void:
	kirmizi = ColorRect.new()
	kirmizi.color = Color(0.5, 0.05, 0.03, 0.0)
	kirmizi.set_anchors_preset(Control.PRESET_FULL_RECT)
	kirmizi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kirmizi)
	ui = Control.new()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui)
	# hava saati
	saat = Control.new()
	saat.position = Vector2(12, 12)
	saat.size = Vector2(104, 104)
	saat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	saat.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var st: Texture2D = HUD.parca("manometre")
	saat.draw.connect(func() -> void:
		saat.draw_texture_rect(st, Rect2(0, 0, 104, 104), false)
		var a := deg_to_rad(135.0 + 270.0 * clampf(hava / 100.0, 0, 1) + (sin(T * 31.0) * 2.0 if hava < 25.0 else sin(T * 3.0) * 0.6))
		var c := Vector2(51, 51)
		var d := Vector2(cos(a), sin(a))
		saat.draw_line(c - d * 8.0, c + d * 27.0, Color("#1a120a"), 5.0)
		saat.draw_line(c - d * 7.0, c + d * 26.0, Color("#b8402e"), 2.0)
		saat.draw_circle(c, 5.0, Color("#1a120a"))
		saat.draw_circle(c, 3.0, Color("#d8aa44"))
		var f := HUD.yazi_tipi(800)
		var s := "%d m" % roundi(maxf(0.0, -gy))
		saat.draw_string(f, Vector2(51 - f.get_string_size(s, 0, -1, 11).x / 2.0, 80), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#3a2810")))
	add_child(saat)
	can_c = Control.new()
	can_c.position = Vector2(20, 120)
	can_c.size = Vector2(96, 22)
	can_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	can_c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var ki: Texture2D = HUD.parca("ic_can")
	can_c.draw.connect(func() -> void:
		can_c.draw_texture_rect(ki, Rect2(0, 0, 22, 20), false)
		can_c.draw_rect(Rect2(26, 5, 66, 10), Color("#1f1a17"))
		can_c.draw_rect(Rect2(28, 7, 62, 6), Color("#3b281b"))
		var w := 2.0 * ceilf(31.0 * clampf(can / 100.0, 0, 1))
		can_c.draw_rect(Rect2(28, 7, w, 6), Color("#c8402e"))
		can_c.draw_rect(Rect2(28, 7, w, 2), Color("#e8705a")))
	add_child(can_c)
	l_gorev = _et(16, 800)
	l_gorev.position = Vector2(126, 22)
	l_gorev.size = Vector2(240, 60)
	l_yan = _et(14, 800, Color("#ffd98a"))
	l_yan.position = Vector2(126, 74)
	l_yan.modulate.a = 0.0
	# alt yazı
	l_ad = _et(12, 900, Color("#ffc26a"))
	l_alt = _et(17, 700)
	for q in [[l_ad, -276.0, -258.0], [l_alt, -258.0, -200.0]]:
		var l: Label = q[0]
		l.anchor_left = 0.0
		l.anchor_right = 1.0
		l.anchor_top = 1.0
		l.anchor_bottom = 1.0
		l.offset_left = 28
		l.offset_right = -28
		l.offset_top = q[1]
		l.offset_bottom = q[2]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.modulate.a = 0.0
	stick = TextureRect.new()
	stick.texture = HUD.parca("cubuk")
	stick.size = Vector2(118, 118)
	knob = TextureRect.new()
	knob.texture = HUD.parca("topuz")
	knob.size = Vector2(54, 56)
	for t in [stick, knob]:
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(t)
	b_vur = _dg_("hud/vur", "hud/vur_dn", 10, 62, 94)
	b_vur.button_down.connect(func() -> void: bekle_v = true)
	var ic := TextureRect.new()
	ic.texture = load("res://varliklar/esya/zipkinSu.png")
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.set_anchors_preset(Control.PRESET_FULL_RECT)
	ic.offset_left = 20
	ic.offset_right = -20
	ic.offset_top = 18
	ic.offset_bottom = -22
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b_vur.add_child(ic)
	b_el = _dg_("hud/el", "hud/el_on", 92, 128, 66)
	b_el.button_down.connect(func() -> void:
		el_basili = true
		if kart == null:
			etkiles())
	b_el.button_up.connect(func() -> void: el_basili = false)
	l_el = _et(11, 900)
	l_el.anchor_left = 1.0
	l_el.anchor_right = 1.0
	l_el.anchor_top = 1.0
	l_el.anchor_bottom = 1.0
	l_el.offset_left = -175
	l_el.offset_right = -75
	l_el.offset_top = -132
	l_el.offset_bottom = -114
	l_el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var bm: TextureButton = o._dugme(ui, "hud/menu", "hud/menu", 12, 0, 46)
	bm.toggle_mode = false
	bm.process_mode = Node.PROCESS_MODE_ALWAYS
	bm.anchor_top = 0.0
	bm.anchor_bottom = 0.0
	bm.offset_top = 14
	bm.offset_bottom = 60
	bm.pressed.connect(duraklat)
	perde = ColorRect.new()
	perde.color = Color(0.004, 0.02, 0.03, 1.0)
	perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	perde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(perde)


func yan(s: String) -> void:
	l_yan.text = s
	l_yan.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(2.2)
	tw.tween_property(l_yan, "modulate:a", 0.0, 0.5)


func soyle(kim: String, s: String) -> void:
	soz = [kim if kim != "" else str(Oturum.ad).to_upper(), s]
	soz_t = 1.6 + s.length() * 0.055


func _arayuz_kare(dt: float) -> void:
	saat.queue_redraw()
	can_c.queue_redraw()
	perde.color.a = move_toward(perde.color.a, 1.0 if son_t > 2.4 or olu > 1.7 else 0.0, dt * 1.4)
	kirmizi.color.a = maxf(maxf(0.0, yara - 0.4) * 0.5, (0.16 + 0.10 * sin(T * 6.0)) * (1.0 - hava / 14.0) if hava < 14.0 else 0.0)
	soz_t -= dt
	var a := clampf(soz_t * 3.0, 0, 1)
	if not soz.is_empty():
		l_ad.text = soz[0]
		l_alt.text = soz[1]
	l_ad.modulate.a = a
	l_alt.modulate.a = a
	var c := _cevre()
	l_el.text = c.get("ad", "")
	b_el.texture_normal = o._doku("hud/el_on" if not c.is_empty() else "hud/el")
	b_el.modulate.a = 1.0 if not c.is_empty() else 0.55
	if not c.is_empty():
		var s := 1.0 + 0.05 * sin(T * 6.0)
		b_el.pivot_offset = b_el.size / 2.0
		b_el.scale = Vector2.ONE * s
	else:
		b_el.scale = Vector2.ONE
	var e := get_viewport().get_visible_rect().size
	var m := joy0 if joy_id != -99 else Vector2(96, e.y - 124)
	stick.position = m - stick.size / 2.0
	knob.position = m + joy * 40.0 - knob.size / 2.0


func _unhandled_input(ev: InputEvent) -> void:
	_girdi(ev)


func _input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and not ev.pressed and ev.index == joy_id:
		joy_id = -99
		joy = Vector2.ZERO


func _girdi(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch or ev is InputEventScreenDrag or ev is InputEventKey:
		get_viewport().set_input_as_handled()
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode in [KEY_ESCAPE, KEY_P]:
		duraklat()
		return
	if kart != null:
		return
	if ev is InputEventScreenTouch and ev.pressed:
		var e := get_viewport().get_visible_rect().size
		if ev.position.x < e.x * 0.5 and ev.position.y > e.y * 0.3:
			joy_id = ev.index
			joy0 = ev.position
			joy = Vector2.ZERO
	elif ev is InputEventScreenDrag and ev.index == joy_id:
		joy = ((ev.position - joy0) / 48.0).limit_length(1.0)
	elif ev is InputEventKey and not ev.echo:
		if ev.pressed and ev.physical_keycode in [KEY_SPACE, KEY_J]:
			bekle_v = true
		elif ev.physical_keycode == KEY_E:
			el_basili = ev.pressed
			if ev.pressed:
				etkiles()


func _tahta_dugme(yazi: String, y: float, ata: Control, f: Callable) -> Button:
	var b := Button.new()
	b.text = yazi
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", HUD.yazi_tipi(900))
	b.add_theme_font_size_override("font_size", 16)
	for n in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(n, Color("#3a2614"))
	for n in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(n, HUD.tahta_etiket(n == "pressed"))
	b.size = Vector2(200, 46)
	b.position = Vector2(-100, y)
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.pressed.connect(func() -> void:
		Ses.cal("tik", 0.6)
		f.call())
	ata.add_child(b)
	return b


func _kart_kapat() -> void:
	if kart != null:
		kart.queue_free()
		kart = null


func duraklat() -> void:
	if son or olu > 0.0:
		return
	if kart != null:
		if kart.has_meta("dur"):
			_kart_kapat()
		return
	var orta := _kart_zemin()
	kart.set_meta("dur", 1)
	_tahta_dugme("DEVAM", -60, orta, _kart_kapat)
	_tahta_dugme("ÇIK", 4, orta, func() -> void:   # son nefeslikten devam edilir
		_kaydet()
		son = true
		_kart_kapat()
		kapat())


func _kart_zemin() -> Control:
	el_basili = false
	joy = Vector2.ZERO
	joy_id = -99
	kart = Control.new()
	kart.set_anchors_preset(Control.PRESET_FULL_RECT)
	var z := ColorRect.new()
	z.color = Color(0.0, 0.02, 0.03, 0.72)
	z.set_anchors_preset(Control.PRESET_FULL_RECT)
	kart.add_child(z)
	add_child(kart)
	var orta := Control.new()
	orta.set_anchors_preset(Control.PRESET_CENTER)
	kart.add_child(orta)
	return orta


## Okunan şeyler: dalgıcın yazı tahtası, pirinç künye
func _kart_ac(tur: String, sonra: Callable) -> void:
	var orta := _kart_zemin()
	if tur == "tahta":
		var c := Control.new()
		c.draw.connect(func() -> void:
			c.draw_rect(Rect2(-150, -110, 300, 210), Color("#2a1c10"))
			c.draw_rect(Rect2(-146, -106, 292, 202), Color("#7a5636"))
			c.draw_rect(Rect2(-134, -94, 268, 178), Color("#2a1c10"))
			c.draw_rect(Rect2(-131, -91, 262, 172), Color("#e6e1cb"))
			for i in 26:
				c.draw_rect(Rect2(-131 + (i * 53) % 250, -91 + (i * 37) % 160, 8 + i % 9, 2), Color("#cfc9b0"))
			for q in [[-140, -100], [134, -100], [-140, 88], [134, 88]]:
				c.draw_rect(Rect2(q[0], q[1], 6, 6), Color("#c79a32")))
		orta.add_child(c)
		for q in [["7’yi kapat.", 30, -70, 900], ["Sebebini yazacak\nhavam yok.", 21, -14, 700]]:
			var l := Label.new()
			l.text = q[0]
			l.add_theme_font_override("font", HUD.yazi_tipi(q[3]))
			l.add_theme_font_size_override("font_size", q[1])
			l.add_theme_color_override("font_color", Color("#2c3338"))
			l.position = Vector2(-112, q[2])
			l.rotation = -0.035
			orta.add_child(l)
	else:
		var r := TextureRect.new()
		r.texture = load("res://varliklar/esya/kunye7.png")
		r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.size = Vector2(192, 192)
		r.position = Vector2(-96, -190)
		orta.add_child(r)
		for q in [["Pirinç künye", 22, 14, "#ffd98a"], ["Çarkın altından söktün.\nArkasında tırnakla kazınmış iki kelime:", 15, 50, "#e8dcc0"], ["KURU KALSIN", 26, 100, "#f4e6c8"]]:
			var l := Label.new()
			l.text = q[0]
			l.add_theme_font_override("font", HUD.yazi_tipi(800))
			l.add_theme_font_size_override("font_size", q[1])
			l.add_theme_color_override("font_color", Color(q[3]))
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.position = Vector2(-170, q[2])
			l.size = Vector2(340, 30)
			orta.add_child(l)
	_tahta_dugme("DEVAM", 170, orta, func() -> void:
		if kart != null:
			_kart_kapat()
			sonra.call()).name = "Devam"
	orta.scale = Vector2.ONE * 0.86
	var tw := create_tween()
	tw.tween_property(orta, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Ses.cal("paper" if tur == "tahta" else "pick", 0.8, 0.8)


# ------------------------------------------------------------ ses ve bitiş
func _ses_kur() -> void:
	for h in [Ses.m_hedef, Ses.o_hedef]:   # üstteki müzik ve orman sesi sussun; oyun dönünce kendi açar
		for k in h:
			h[k] = 0.0
	_amb = AudioStreamPlayer.new()
	_amb2 = AudioStreamPlayer.new()
	for q in [[_amb, "amb_flow", 0.42, -9.0], [_amb2, "amb_urkunc", 0.7, -40.0]]:
		var s = load("res://varliklar/ses/%s.mp3" % q[1]).duplicate()
		(s as AudioStreamMP3).loop = true
		q[0].stream = s
		q[0].pitch_scale = q[2]
		q[0].volume_db = q[3]
		add_child(q[0])
		q[0].play()


func _bitir() -> void:
	if son:
		return
	son = true
	o._bayrak["su_bitti"] = 1
	_kaydet()
	Ses.cal("agirKapi", 0.8, 0.5)
	soyle("", "Bir baca. Yukarı çıkıyor… adaya.")
	get_tree().create_timer(4.2, true).timeout.connect(kapat)


func kapat() -> void:
	o.get_viewport().disable_3d = false
	bitti.emit()
