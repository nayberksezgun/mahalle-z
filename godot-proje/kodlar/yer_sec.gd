extends CanvasLayer
## Kurmadan önce yer seçme ekranı: oyun durur, yapı parmakla sürüklenir, altındaki kareler boşsa yeşil doluysa kırmızı yanar.
## Onaylanınca karakter oraya yürüyüp kurar (insaat.gd).

const HUD := preload("res://kodlar/hud.gd")
const UI := preload("res://kodlar/ui.gd")
const MENZIL := 11.0

var o: Node3D
var insa: Node
var acik := false
var _baslik: Label
var _alt: Label
var _tamam: TextureButton
var _ortala: Array = []
var _kare_mi: MeshInstance3D
var _kare_m: StandardMaterial3D
var _hay_m: Array = []
var _hay_k := ""
var _bas := Vector2.ZERO
var _bas_t := 0.0
var _suruk := false
var _tasindi := 0.0
var _cx := 0.0
var _cz := 0.0
var _yuk := 1.0
var _imza := ""


func kur(oyun: Node3D, ins: Node) -> void:
	o = oyun
	insa = ins
	layer = 33
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var alan := Control.new()
	alan.set_anchors_preset(Control.PRESET_FULL_RECT)
	alan.gui_input.connect(_dokun)
	add_child(alan)
	var ust := PanelContainer.new()
	ust.add_theme_stylebox_override("panel", UI.levha())
	ust.anchor_left = 0.5
	ust.anchor_right = 0.5
	ust.offset_left = -165
	ust.offset_right = 165
	ust.offset_top = 54
	ust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ust)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ust.add_child(v)
	_baslik = UI.etiket("", 16, UI.KREM, 800)
	_alt = UI.etiket("", 12, Color("#b8ae94"), 700)
	for l in [_baslik, _alt]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
	for d in [["yer_don", "DÖNDÜR", -104.0, 66.0, _dondur], ["yer_tamam", "KUR", 0.0, 94.0, _onay], ["yer_iptal", "VAZGEÇ", 104.0, 66.0, func() -> void: insa.iptal()]]:
		var b := TextureButton.new()
		b.texture_normal = HUD.parca(d[0])
		b.ignore_texture_size = true
		b.stretch_mode = TextureButton.STRETCH_SCALE
		b.focus_mode = Control.FOCUS_NONE
		b.anchor_left = 0.5
		b.anchor_right = 0.5
		b.anchor_top = 1.0
		b.anchor_bottom = 1.0
		b.offset_left = float(d[2]) - float(d[3]) / 2.0
		b.offset_right = float(d[2]) + float(d[3]) / 2.0
		b.offset_top = -96.0 - float(d[3]) / 2.0
		b.offset_bottom = -96.0 + float(d[3]) / 2.0
		b.pressed.connect(d[4])
		b.button_down.connect(func() -> void: b.modulate = Color(0.75, 0.75, 0.75))
		b.button_up.connect(func() -> void: b.modulate = Color.WHITE)
		add_child(b)
		if d[0] == "yer_tamam":
			_tamam = b
		var y := UI.etiket(d[1], 11, Color("#f4e6c8"), 800)
		y.add_theme_color_override("font_outline_color", Color("#1c120c"))
		y.add_theme_constant_override("outline_size", 5)
		y.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		y.anchor_left = 0.5
		y.anchor_right = 0.5
		y.anchor_top = 1.0
		y.anchor_bottom = 1.0
		y.offset_left = float(d[2]) - 50
		y.offset_right = float(d[2]) + 50
		y.offset_top = -46.0
		y.offset_bottom = -30.0
		y.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(y)


func _sakla(g: bool) -> void:
	for n in [o.hud, o.arayuz_kok, o.harita_yon, o.duraklat, o.canta_ui]:
		if n != null:
			n.visible = not g


func ac(k: String) -> void:
	acik = true
	visible = true
	o.get_tree().paused = true
	insa.basla(k)
	insa.bar.visible = false
	insa.manuel = true
	_ilk_yer(k)
	_baslik.text = "%s nereye kurulsun?" % str(insa.YAPILAR[k][0]).replace(" (parça)", "")
	_cx = o.px
	_cz = o.pz
	_yuk = o.kamera_yak
	_imza = ""
	_hay_k = ""
	if _kare_mi == null:
		_kare_mi = MeshInstance3D.new()
		_kare_m = StandardMaterial3D.new()
		_kare_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_kare_m.vertex_color_use_as_albedo = true
		_kare_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_kare_m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_kare_m.no_depth_test = true
		_kare_m.render_priority = 4
		o.add_child(_kare_mi)
	_kare_mi.visible = true
	_sakla(true)


func kapat() -> void:
	if not acik:
		return
	acik = false
	visible = false
	_suruk = false
	if _kare_mi != null:
		_kare_mi.visible = false
	_sakla(false)
	o.get_tree().paused = false


## İlk öneri: baktığın yöne en yakın boş yer
func _ilk_yer(k: String) -> void:
	var a0 := atan2(o.fx, o.fz)
	var Y: Array = insa.YAPILAR[k]
	var r0 := 0.9 if o.ic else maxf(1.7, Vector2(Y[5], Y[6]).length() + 0.6)
	insa.rot = 0.0 if k in ["home", "kumes", "bench", "bed", "chest", "chest2"] else insa.rot
	for r in [0.0, 0.5, 1.0, 1.75, 2.5, 3.5, 5.0, 6.5]:
		for i in 17:
			var a: float = a0 + (i + 1) / 2 * (1 if i % 2 else -1) * TAU / 16.0
			insa.man_x = o.px + sin(a) * (r0 + r)
			insa.man_z = o.pz + cos(a) * (r0 + r)
			insa._guncelle()
			if insa.gecerli:
				return
	insa.man_x = o.px + o.fx * r0
	insa.man_z = o.pz + o.fz * r0


func _yer(p: Vector2) -> Vector2:
	var ro: Vector3 = o.cam.project_ray_origin(p)
	var rd: Vector3 = o.cam.project_ray_normal(p)
	var h = Plane(Vector3.UP, 0.0).intersects_ray(ro, rd)
	return Vector2(insa.man_x, insa.man_z) if h == null else Vector2(h.x, h.z)


func _tasi(v: Vector2) -> void:
	var p := Vector2(o.px, o.pz)
	if v.distance_to(p) > MENZIL:
		v = p + (v - p).normalized() * MENZIL
	if o.ic:
		v.x = clampf(v.x, insa.ODA_M.x - insa.ODA_B.x / 2.0, insa.ODA_M.x + insa.ODA_B.x / 2.0)
		v.y = clampf(v.y, insa.ODA_M.y - insa.ODA_B.y / 2.0, insa.ODA_M.y + insa.ODA_B.y / 2.0)
	insa.man_x = v.x
	insa.man_z = v.y


func _dokun(ev: InputEvent) -> void:
	if not acik:
		return
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			_bas = ev.position
			_tasindi = 0.0
			_suruk = true
		else:
			_suruk = false
			if _tasindi < 12.0:   # kısa dokunuş: yapı oraya atlar
				_tasi(_yer(ev.position))
	elif ev is InputEventMouseMotion and _suruk:
		_tasindi += ev.relative.length()
		if _tasindi >= 12.0:
			_tasi(Vector2(insa.man_x, insa.man_z) + _yer(ev.position) - _yer(ev.position - ev.relative))


func _dondur() -> void:
	insa.rot = fposmod(insa.rot + PI / 4.0, TAU)
	Ses.cal("tik", 0.5)


func _onay() -> void:
	insa._guncelle()
	var n: String = insa.neden()
	if n == "" and not o.ic and not _yol_var():
		n = "Oraya yürüyerek varılmıyor"
	if n != "":
		_alt.text = n
		_alt.add_theme_color_override("font_color", Color("#ff8a72"))
		var tw := create_tween()
		for x in [5.0, -5.0, 3.0, 0.0]:
			tw.tween_property(_alt, "position:x", x, 0.05)
		return
	insa._onayla()


func _yol_var() -> bool:
	var g := Vector2(insa.gx, insa.gz)
	var p := Vector2(o.px, o.pz)
	if g.distance_to(p) < 3.2:
		return true
	var Y: Array = insa.YAPILAR[insa.aktif]
	var y: Array = o.inis_yon._yol_bul(p, g + (p - g).normalized() * (Vector2(Y[5], Y[6]).length() + 0.6))
	return y.size() > 1


func _process(dt: float) -> void:
	if not acik:
		return
	insa._guncelle()
	var im := "%s|%s|%s|%s" % [insa.gx, insa.gz, insa.rot, insa.gecerli]
	if im != _imza:
		_imza = im
		_kareler()
		var n: String = insa.neden()
		_alt.text = "Parmağınla sürükle, uygunsa KUR’a bas" if n == "" else n
		_alt.add_theme_color_override("font_color", Color("#a9d878") if n == "" else Color("#ff8a72"))
		_tamam.texture_normal = HUD.parca("yer_tamam" if n == "" else "yer_yok")
	_hayalet()
	# kamera: yapı ekranın ortasında kalır; sürüklerken ancak kenara gelince kayar
	var h := Vector2(insa.gx, insa.gz + (0.9 if not o.ic else 0.0))
	var hedef := h
	if _suruk:
		var e: Vector2 = o.cam.unproject_position(Vector3(insa.gx, 0.5, insa.gz))
		var b := get_viewport().get_visible_rect().size
		if e.x > b.x * 0.2 and e.x < b.x * 0.8 and e.y > b.y * 0.24 and e.y < b.y * 0.66:
			hedef = Vector2(_cx, _cz)
	var k := 1.0 - exp(-dt * (2.2 if _suruk else 4.5))
	_cx = lerpf(_cx, hedef.x, k)
	_cz = lerpf(_cz, hedef.y, k)
	_yuk = lerpf(_yuk, (1.0 if insa.aktif == "home" else 0.82) * o.kamera_carpan, 1.0 - exp(-dt * 5.0))
	o.cam_x = _cx
	o.cam_z = _cz
	o.kamera_yak = _yuk / o.kamera_carpan
	o.cam.position = Vector3(_cx, 12.5 * _yuk, _cz + 10.5 * _yuk)
	o.cam.look_at(Vector3(_cx, 0, _cz), Vector3.UP)


## Yarı saydam yapı: uygunsa yeşilimsi, değilse kırmızımsı
func _hayalet() -> void:
	var hm: MeshInstance3D = insa.hayalet
	if _hay_k != insa.aktif:
		_hay_k = insa.aktif
		_hay_m = []
		var ham: Mesh = Modeller.mesh(insa.model_ad(insa.aktif))
		hm.mesh = ham
		for i in ham.get_surface_count():
			var m: ShaderMaterial = (ham.surface_get_material(i) as ShaderMaterial).duplicate()
			m.shader = insa.is_yon._golgelendirici()
			m.set_shader_parameter("ins_p", 2.0)
			m.set_shader_parameter("ins_hay", 1.0)
			hm.set_surface_override_material(i, m)
			_hay_m.append(m)
	for m in _hay_m:
		m.set_shader_parameter("tint", Vector3(0.85, 1.25, 0.8) if insa.gecerli else Vector3(1.5, 0.55, 0.5))
	hm.position.y = 0.02 + 0.05 * absf(sin(Time.get_ticks_msec() * 0.003))


## Yapının altındaki kareler (0,5 m) ve çevresinde ince ızgara
func _kareler() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ka := func(x0: float, z0: float, x1: float, z1: float, y: float, c: Color) -> void:
		st.set_color(c)
		for p in [Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)]:
			st.add_vertex(p)
	if o.ic:
		var Y: Array = insa.YAPILAR[insa.aktif]
		var c := absf(cos(insa.rot))
		var s := absf(sin(insa.rot))
		var ex: float = Y[5] * c + Y[6] * s
		var ez: float = Y[5] * s + Y[6] * c
		ka.call(insa.gx - ex, insa.gz - ez, insa.gx + ex, insa.gz + ez, 0.03, Color(0.45, 0.95, 0.35, 0.42) if insa.gecerli else Color(1.0, 0.25, 0.18, 0.5))
	else:
		var H: Array = insa._kapsam(insa.aktif, insa.gx, insa.gz, insa.rot)
		for h in H:
			var dolu: bool = insa.hucre_dolu(h) or insa.yapi_var(h)
			var a := 0.5
			ka.call(h.x * a + 0.03, h.y * a + 0.03, (h.x + 1) * a - 0.03, (h.y + 1) * a - 0.03, 0.03, Color(1.0, 0.25, 0.18, 0.6) if dolu else (Color(0.45, 0.95, 0.35, 0.42) if insa.gecerli else Color(1.0, 0.72, 0.25, 0.4)))
		var m := Vector2i(floori(insa.gx * 2.0), floori(insa.gz * 2.0))   # ince ızgara
		var n := 6
		for i in range(-n, n + 1):
			for q in 2:
				var x0 := (m.x + i) * 0.5
				var z0 := (m.y + i) * 0.5
				var gc := Color(1, 1, 1, 0.10 * (1.0 - absf(i) / float(n + 1)) + 0.02)
				if q == 0:
					ka.call(x0 - 0.01, (m.y - n) * 0.5, x0 + 0.01, (m.y + n) * 0.5, 0.025, gc)
				else:
					ka.call((m.x - n) * 0.5, z0 - 0.01, (m.x + n) * 0.5, z0 + 0.01, 0.025, gc)
	_kare_mi.mesh = st.commit()
	_kare_mi.material_override = _kare_m
