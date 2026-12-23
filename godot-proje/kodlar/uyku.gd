extends CanvasLayer
## Uyku sahnesi: karakter yatağa (ya da tuluma) uzanır, kamera yaklaşır, üstteki şeritte ay batar, güneş doğar.
## Oyun durur; bitince "son" çağrılır ve saat orada ayarlanır. Başsız testlerde sahne atlanır.

const HUD := preload("res://kodlar/hud.gd")
const GECE := 5.2       # gece uykusu süresi
const KISA := 3.0       # gündüz kestirmesi
var o: Node3D
var aktif := false
var _t := 0.0
var _sure := GECE
var _gece := true
var _yatar := true
var _poz := Vector3.ZERO
var _t0 := 0.0
var _son: Callable
var _perde: ColorRect
var _renk: ColorRect       # ekranı gece mavisine çeker (çarpma)
var _serit: Control
var _zz: Control
var _yazi: Label
var _yorgan: Node3D
var _tulum := false
var _evre := 0             # 0 kararıyor, 1 uyuyor, 2 uyanıyor
var _kus := false
var _alet := ""


func kur(oyun: Node3D) -> void:
	o = oyun
	layer = 37
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_renk = ColorRect.new()
	_renk.set_anchors_preset(Control.PRESET_FULL_RECT)
	var cm := CanvasItemMaterial.new()
	cm.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	_renk.material = cm
	_renk.gui_input.connect(func(e: InputEvent) -> void:   # dokununca uyan
		if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed and _evre == 1 and _t > 0.8:
			_t = maxf(_t, _sure - 0.9))
	add_child(_renk)
	_zz = Control.new()
	_zz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_zz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zz.draw.connect(_zz_ciz)
	add_child(_zz)
	_serit = Control.new()
	_serit.anchor_left = 0.5
	_serit.anchor_right = 0.5
	_serit.offset_left = -141
	_serit.offset_right = 141
	_serit.offset_top = 96
	_serit.offset_bottom = 180
	_serit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_serit.draw.connect(_serit_ciz)
	add_child(_serit)
	_yazi = Label.new()
	_yazi.add_theme_font_override("font", HUD.yazi_tipi(700))
	_yazi.add_theme_font_size_override("font_size", 14)
	_yazi.add_theme_color_override("font_color", Color("#e6dcc2"))
	_yazi.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.05, 0.9))
	_yazi.add_theme_constant_override("outline_size", 5)
	_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_yazi.anchor_right = 1.0
	_yazi.offset_top = 188
	_yazi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_yazi)
	_perde = ColorRect.new()
	_perde.color = Color(0, 0, 0, 0)
	_perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	_perde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_perde)


## poz: yattığı yerin ortası (y = yatak üstü); yatar=false ise yalnız gece geçer (nöbet)
func basla(poz: Vector3, gece: bool, son: Callable, yatar := true, tulum := false) -> void:
	if aktif:
		return
	if DisplayServer.get_name() == "headless":
		son.call()
		return
	aktif = true
	_son = son
	_poz = poz
	_gece = gece
	_yatar = yatar
	_tulum = tulum
	_sure = GECE if gece else KISA
	_t = 0.0
	_t0 = o.tod
	_evre = 0
	_kus = false
	visible = true
	_serit.visible = false
	_yazi.text = ""
	_renk.color = Color.WHITE
	_renk.mouse_filter = Control.MOUSE_FILTER_STOP
	o.get_tree().paused = true


func _yatir() -> void:
	var p: Node3D = o.oyuncu
	p.move = 0.0
	p.crouch = 0
	p.atk_var = false
	_alet = p.tool_id
	p.tool_id = ""
	p.yaw = 0.0
	p.poz()
	o.golge.visible = false
	o.halka.visible = false
	if not _yatar:
		p.crouch = 1
		p.position = _poz
		p.poz()
		return
	var s := p.transform.basis.get_scale().x
	# sırtüstü: baş kuzeyde (yastıkta), yüz yukarı
	p.transform = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5).scaled(Vector3.ONE * s), _poz + Vector3(0, 0.13, 0.60))
	_yorgan_kur()


## Soluk aldıkça kabaran yorgan (tulumda haki, yatakta yamalı)
func _yorgan_kur() -> void:
	_yorgan = Node3D.new()
	_yorgan.position = _poz + Vector3(0, -0.02, 0)
	o.add_child(_yorgan)
	var R := ["#8fb98a", "#d9a05a", "#7fa8bd", "#d8cda6", "#a9c46e", "#c98f6a"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var en := 5 if not _tulum else 4
	var n := 8
	var h := 0.15
	var y := func(i: int, k: int) -> float:   # gövdenin üstünde tümsek, ayak ucunda alçalır
		if i < 0 or i >= en or k < 0 or k >= n:
			return 0.0
		var u := absf((i + 0.5) / en - 0.5) * 2.0
		return snappedf(0.17 + 0.16 * (1.0 - u * u) * (1.0 - 0.45 * float(k) / n) + (0.12 if k >= n - 4 and k <= n - 2 and u < 0.7 else 0.0), 0.03)   # ayak uçları kabarık
	for i in en:
		for k in n:
			var a := Vector3((i - en * 0.5) * h, 0, -0.26 + k * h)
			var c := Color(R[(i * 2 + k * 3 + i * k) % 6]) if not _tulum else Color("#66754a").darkened(0.12 * ((i + k) % 2))
			if _tulum and k == 0:
				c = Color("#d8cba6")
			var q: float = y.call(i, k)
			_yuz(st, [a + Vector3(0, q, 0), a + Vector3(h, q, 0), a + Vector3(h, q, h), a + Vector3(0, q, h)], Vector3.UP, c)
			for s in [[-1, 0, a, a + Vector3(0, 0, h), Vector3.LEFT], [1, 0, a + Vector3(h, 0, h), a + Vector3(h, 0, 0), Vector3.RIGHT], [0, 1, a + Vector3(0, 0, h), a + Vector3(h, 0, h), Vector3.BACK], [0, -1, a + Vector3(h, 0, 0), a, Vector3.FORWARD]]:
				var q2: float = y.call(i + s[0], k + s[1])
				if q2 < q:
					_yuz(st, [s[2] + Vector3(0, q, 0), s[3] + Vector3(0, q, 0), s[3] + Vector3(0, q2, 0), s[2] + Vector3(0, q2, 0)], s[4], c.darkened(0.12))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	Modeller.boya(mi, false)
	_yorgan.add_child(mi)
	if _tulum:
		var ya := MeshInstance3D.new()   # rulo yastık
		var bm := SurfaceTool.new()
		bm.begin(Mesh.PRIMITIVE_TRIANGLES)
		var a := Vector3(-0.26, 0, -0.66)
		var b := Vector3(0.26, 0.09, -0.36)
		_yuz(bm, [Vector3(a.x, b.y, a.z), Vector3(b.x, b.y, a.z), b, Vector3(a.x, b.y, b.z)], Vector3.UP, Color("#8a8f6a"))
		_yuz(bm, [Vector3(a.x, b.y, b.z), b, Vector3(b.x, 0, b.z), Vector3(a.x, 0, b.z)], Vector3.BACK, Color("#747a58"))
		ya.mesh = bm.commit()
		Modeller.boya(ya, false)
		_yorgan.add_child(ya)


func _yuz(st: SurfaceTool, p: Array, n: Vector3, c: Color) -> void:
	for i in [0, 1, 2, 0, 2, 3]:
		st.set_normal(n)
		st.set_color(c)
		st.set_uv(Vector2.ZERO)
		st.add_vertex(p[i])


func _process(dt: float) -> void:
	if not aktif:
		return
	dt = minf(dt, 0.1)
	_t += dt
	if _evre == 0:   # göz kararır
		_perde.color.a = minf(1.0, _t / 0.4)
		if _t >= 0.45:
			_yatir()
			o.insa_yon.yer_yon._sakla(true)
			Ses.cal("sargi", 0.5)
			_serit.visible = _gece
			_yazi.text = "" if _yatar else "Sabaha kadar nöbettesin"
			_evre = 1
			_t = 0.0
		return
	var u := clampf(_t / _sure, 0.0, 1.0)
	if _evre == 1:
		_perde.color.a = maxf(0.0, 1.0 - _t / 0.6)
		var g := smoothstep(0.0, 0.92, u)
		if _gece:
			o.tod = lerpf(_t0, 1.06, g)
			if o.tod >= 1.0:
				o.tod -= 1.0
			o._isik()
			o.insa_yon.cam_isigi()
			var saf := smoothstep(0.62, 1.0, u)   # şafak
			_renk.color = (Color(0.46, 0.55, 0.86) if o.ic else Color(0.72, 0.8, 1.0)).lerp(Color(0.88, 0.8, 0.72), saf)
			if saf > 0.45 and not _kus:
				_kus = true
				Ses.cal("birds", 0.8)
		else:
			_renk.color = Color(0.72, 0.72, 0.8)
		var kc: float = o.kamera_carpan * lerpf(0.52, 0.46, u)
		o.cam.position = Vector3(_poz.x, _poz.y + 12.5 * kc, _poz.z + 0.1 + 10.5 * kc)
		o.cam.look_at(Vector3(_poz.x, _poz.y, _poz.z + 0.1), Vector3.UP)
		if _yorgan != null:
			_yorgan.scale.y = 1.0 + 0.09 * sin(_t * 1.9)
		_serit.queue_redraw()
		_zz.queue_redraw()
		if u >= 1.0:
			_evre = 2
			_t = 0.0
		return
	_perde.color.a = minf(1.0, _t / 0.35)
	if _t >= 0.4:
		_bitir()


func _bitir() -> void:
	aktif = false
	if _yorgan != null:
		_yorgan.queue_free()
		_yorgan = null
	o.oyuncu.tool_id = _alet
	o.oyuncu.crouch = 0
	o.tod = _t0
	_renk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_renk.color = Color.WHITE
	_serit.visible = false
	_yazi.text = ""
	_zz.queue_redraw()
	o.insa_yon.yer_yon._sakla(false)
	o.get_tree().paused = false
	_son.call()
	var tw := create_tween()
	tw.tween_property(_perde, "color:a", 0.0, 0.5)
	tw.tween_callback(func() -> void: visible = aktif)


# ------------------------------------------------------------ çizimler
const HARF := ["#####", "...#.", "..#..", ".#...", "#####"]


## Başın üstünden yükselen piksel Z'ler
func _zz_ciz() -> void:
	if not aktif or _evre != 1 or not _yatar:
		return
	var bas: Vector2 = o.cam.unproject_position(_poz + Vector3(0.1, 0.35, -0.62))
	for i in 3:
		var f := fposmod(_t * 0.42 + i / 3.0, 1.0)
		if _t < 0.6 + i * 0.7:
			continue
		var b := 2.0 + roundf(f * 2.0)
		var p := (bas + Vector2(10 + f * 34 + sin(f * 7.0) * 5.0, -12 - f * 74)).round()
		var a := minf(f * 5.0, (1.0 - f) * 2.2)
		for y in 5:
			for x in 5:
				if HARF[y][x] == "#":
					_zz.draw_rect(Rect2(p + Vector2(x + 0.6, y + 0.6) * b, Vector2(b, b)), Color(0.05, 0.05, 0.1, a * 0.6))
		for y in 5:
			for x in 5:
				if HARF[y][x] == "#":
					_zz.draw_rect(Rect2(p + Vector2(x, y) * b, Vector2(b, b)), Color(0.93, 0.93, 0.86, a))


## Gökyüzü şeridi: 3 piksellik karelerle ay batar, güneş doğar
func _serit_ciz() -> void:
	var W := 270.0
	var H := 72.0
	var u := clampf(_t / _sure, 0.0, 1.0)
	var saf := smoothstep(0.55, 0.95, u)
	_serit.draw_rect(Rect2(0, 0, W + 12, H + 12), Color("#2a1a0e"))
	_serit.draw_rect(Rect2(2, 2, W + 8, H + 8), Color("#6b4526"))
	_serit.draw_rect(Rect2(4, 4, W + 4, H + 4), Color("#3a2413"))
	var o0 := Vector2(6, 6)
	for i in 12:   # gök
		var k := i / 11.0
		var ge := Color("#0b1226").lerp(Color("#2b3b60"), k)
		var sb := Color("#5f86a8").lerp(Color("#f0b070"), k)
		_serit.draw_rect(Rect2(o0 + Vector2(0, i * 6), Vector2(W, 6)), ge.lerp(sb, saf))
	for i in 34:   # yıldızlar
		var x := float((i * 73) % 88) * 3.0
		var y := float((i * 37) % 15) * 3.0
		var par := (0.45 + 0.4 * sin(_t * 3.0 + i * 1.7)) * (1.0 - saf)
		_serit.draw_rect(Rect2(o0 + Vector2(x, y), Vector2(3, 3) if i % 5 == 0 else Vector2(2, 2)), Color(0.85, 0.9, 1.0, par))
	var ay := Vector2(lerpf(30.0, 262.0, u / 0.8), 58.0 - sin(clampf(u / 0.8, 0.0, 1.0) * PI) * 48.0 + maxf(0.0, u - 0.7) * 120.0)
	_daire(o0, ay, 3, Color("#e6e4cf"), W, H)
	_daire(o0, ay + Vector2(-4, -2), 2, Color("#c4c6ba"), W, H)
	if u > 0.6:
		_daire(o0, Vector2(52.0 + u * 14.0, lerpf(94.0, 34.0, (u - 0.6) / 0.4)), 4, Color("#ffd27a"), W, H)
	for i in 45:   # ağaç ve dam silueti
		var h := 9.0 + 3.0 * float((i * 5 + i * i) % 4) + (6.0 if i % 11 in [3, 4, 5] else 0.0)
		_serit.draw_rect(Rect2(o0 + Vector2(i * 6, H - h), Vector2(6, h)), Color("#0a0d14").lerp(Color("#3a3428"), saf))


func _daire(o0: Vector2, m: Vector2, r: int, c: Color, W: float, H: float) -> void:
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			if x * x + y * y <= r * r + 1:
				var p := (m + Vector2(x, y) * 3.0).snapped(Vector2(3, 3))
				if p.x >= 0 and p.x <= W - 3 and p.y >= 0 and p.y <= H - 3:
					_serit.draw_rect(Rect2(o0 + p, Vector2(3, 3)), c)
