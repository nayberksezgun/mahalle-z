extends Control
## Açılış logosu (web: #mainMenu h1 svg). MAHALLE yazısı + kıvılcımlar + kırmızı Z (nabız, titreme) + zombi/insan eli (15 sn döngü).

const KOYU := Color("#1f1a17")
var _z: Texture2D = load("res://varliklar/arayuz/z_animated.png")
var _el_z: Texture2D = load("res://varliklar/arayuz/mz-hand.png")
var _el_h: Texture2D = load("res://varliklar/arayuz/mz-hand-human.png")
var _glow: GradientTexture2D
var _t := 0.0
var _el: Control
var _zc: Control
var _fc: Control
var _yc: Control
const PS := 3

const KIV := [[104, 4, 112, 0, 111, 9], [150, -2, 158, 4, 149, 7], [96, 24, 101, 20, 103, 28], [160, 24, 166, 29, 158, 32], [140, -14, 144, -8, 137, -9], [112, -10, 116, -5, 109, -4], [168, 10, 171, 15, 165, 14]]
const PAR := [[100, 10], [154, 16], [120, -4], [170, -2], [92, 14]]


func _ready() -> void:
	custom_minimum_size = Vector2(300, 282)
	size = Vector2(300, 292)
	mouse_filter = Control.MOUSE_FILTER_PASS
	var g := Gradient.new()
	g.set_color(0, Color("#b3261b99"))
	g.set_color(1, Color("#b3261b00"))
	_glow = GradientTexture2D.new()
	_glow.gradient = g
	_glow.fill = GradientTexture2D.FILL_RADIAL
	_glow.fill_from = Vector2(0.5, 0.5)
	_glow.fill_to = Vector2(1.0, 0.5)
	_glow.width = 192
	_glow.height = 192
	_yazi_kur()
	_el = Control.new()
	_el.clip_contents = true
	_el.position = Vector2(0, 0)
	_el.size = Vector2(300, 140)
	_el.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_el.draw.connect(_el_ciz)
	add_child(_el)
	_zc = Control.new()
	_zc.size = Vector2(300, 292)
	_zc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zc.draw.connect(_z_ciz)
	add_child(_zc)
	_fc = Control.new()
	_fc.size = Vector2(300, 292)
	_fc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fc.draw.connect(_alevler)
	add_child(_fc)
	_t = float(OS.get_environment("LOGO_T")) if OS.has_environment("LOGO_T") else randf() * 6.0


func _process(dt: float) -> void:
	_t += dt
	queue_redraw()
	_el.queue_redraw()
	_zc.queue_redraw()
	_fc.queue_redraw()
	if _yc != null:
		_yc.queue_redraw()


func _kare(t: float, kf: Array, adim := 0) -> float:
	## kf: [[t, değer], ...] doğrusal; adim>0 ise basamaklı
	if t <= kf[0][0]:
		return kf[0][1]
	for i in range(1, kf.size()):
		if t <= kf[i][0]:
			var a: Array = kf[i - 1]
			var b: Array = kf[i]
			var u: float = (t - a[0]) / maxf(0.0001, b[0] - a[0])
			if adim > 0:
				u = floorf(u * adim) / float(adim)
			return lerpf(a[1], b[1], u)
	return kf[kf.size() - 1][1]


func _draw() -> void:
	# kıvılcımlar
	for i in KIV.size():
		var k: Array = KIV[i]
		var ph := fposmod(_t * 0.8 + i * 0.7, 3.0) / 3.0
		var a := (1.0 - absf(ph - 0.5) * 2.0) * (1.0 if i % 2 == 0 else 0.6) + 0.1
		var off := Vector2(sin(ph * TAU) * 3.0, -ph * 6.0)
		var pts := PackedVector2Array([Vector2(k[0], k[1]) + off, Vector2(k[2], k[3]) + off, Vector2(k[4], k[5]) + off])
		draw_colored_polygon(pts, Color(0.945, 0.898, 0.812, clampf(a, 0.0, 1.0)))
	for i in PAR.size():
		var p: Array = PAR[i]
		var ph := fposmod(_t / 1.8 + i * 0.31, 1.0)
		var s := lerpf(0.6, 1.8, 1.0 - absf(ph * 2.0 - 1.0))
		draw_circle(Vector2(p[0], p[1]), 1.5 * s, Color(0.945, 0.898, 0.812, 0.15 + 0.45 * (1.0 - absf(ph * 2.0 - 1.0))))
	# kırmızı parıltı (nabız)
	var n := fposmod(_t, 1.7) / 1.7
	var go := _kare(n, [[0.0, 0.1], [0.1, 0.5], [0.2, 0.16], [0.32, 0.42], [0.5, 0.1], [1.0, 0.1]])
	draw_texture_rect(_glow, Rect2(150 - 96, 175 - 96, 192, 192), false, Color(1, 1, 1, go))


func _z_ciz() -> void:
	var n := fposmod(_t, 1.7) / 1.7
	# Z: nabız parlaklığı + titreme
	var br := _kare(n, [[0.0, 1.0], [0.1, 1.4], [0.2, 0.92], [0.32, 1.28], [0.5, 1.0], [1.0, 1.0]])
	var fl := fposmod(_t, 7.0) / 7.0
	var op := 1.0
	if fl >= 0.965 and fl < 0.975:
		op = 0.15
	elif fl >= 0.94 and fl < 0.965:
		op = 1.0
	elif fl >= 0.93 and fl < 0.94:
		op = 0.4
	elif fl >= 0.91 and fl < 0.93:
		op = 1.0
	elif fl >= 0.90 and fl < 0.91:
		op = 0.25
	_zc.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_zc.draw_texture_rect_region(_z, Rect2(60, 86, 180.0, 199.4), Rect2(float(int(_t * 9.0) % 6) * 176.0, 0, 176, 195), Color(1.0 + (br - 1.0) * 0.4, 1.0 + (br - 1.0) * 0.3, 1.0, op))


func _el_ciz() -> void:
	var t := fposmod(_t, 15.0) / 15.0
	var dy := 48.0
	var dx := 0.0
	if t < 0.46:
		dy = 48.0
	elif t < 0.54:
		dy = _kare(t, [[0.46, 48.0], [0.54, 0.0]], 8)
	elif t < 0.72:
		dy = 0.0
		if t >= 0.57 and t < 0.60:
			dx = 1.0
		elif t >= 0.60 and t < 0.63:
			dx = -1.0
	elif t < 0.77:
		dy = _kare(t, [[0.72, 0.0], [0.77, -14.0]], 8)
	elif t < 0.87:
		dy = -14.0
		if t >= 0.80 and t < 0.83:
			dx = 1.0
		elif t >= 0.83 and t < 0.86:
			dx = -1.0
	elif t < 0.96:
		dy = _kare(t, [[0.87, -14.0], [0.96, 48.0]], 8)
	var zombi := t < 0.65 or (t >= 0.66 and t < 0.67) or (t >= 0.68 and t < 0.69)
	if dy >= 47.0:
		return
	var o := Vector2(dx + 4.0, dy + 22.0)
	var kol_a := Color("#767d6c") if zombi else Color("#dfe3e8")
	var kol_b := Color("#9aa08f") if zombi else Color("#f4f6f8")
	var kol_c := Color("#4a4f45") if zombi else Color("#a3aab3")
	_el.draw_rect(Rect2(Vector2(141, 104) + o, Vector2(33, 60)), KOYU)
	_el.draw_rect(Rect2(Vector2(144, 104) + o, Vector2(27, 60)), kol_a)
	_el.draw_rect(Rect2(Vector2(144, 104) + o, Vector2(6, 60)), kol_b)
	_el.draw_rect(Rect2(Vector2(165, 104) + o, Vector2(6, 60)), kol_c)
	if zombi:
		for p in [[153, 112], [159, 120], [150, 128]]:
			_el.draw_rect(Rect2(Vector2(p[0], p[1]) + o, Vector2(3, 3)), Color("#68191b"))
	_el.draw_texture_rect(_el_z if zombi else _el_h, Rect2(Vector2(126, 62) + o, Vector2(57, 48)), false)


## MAHALLE: taş harfler (piksel sprite). 4. harf (A) elin çekmesiyle aşağı iner.
var _tit: Texture2D = load("res://varliklar/arayuz/mz_title2.png")
var _tita: Texture2D = load("res://varliklar/arayuz/mz_title2_a.png")


func _yazi_kur() -> void:
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.texture = _tit
	tr.position = Vector2(0, 0)
	tr.size = Vector2(300, 83.53510895883777)
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tr)
	_yc = Control.new()
	_yc.size = Vector2(300, 83.53510895883777)
	_yc.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_yc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_yc.draw.connect(_yazi_ciz)
	add_child(_yc)


func _a_durum() -> Dictionary:
	var t := fposmod(_t, 15.0) / 15.0
	var op := 1.0
	var dy := 0.0
	var rot := 0.0
	var sy := 1.0
	if t < 0.095:
		if t < 0.025:
			op = 0.35
		elif t < 0.04:
			op = 0.0
		elif t < 0.055:
			op = 0.5
		elif t < 0.07:
			op = 0.0
		elif t < 0.085:
			op = 0.7
		else:
			op = 0.0
	elif t >= 0.87 and t < 0.915:
		var u := floorf((t - 0.87) / 0.045 * 4.0) / 4.0
		dy = lerpf(0.0, 31.0, u)
		rot = lerpf(0.0, -8.0, u)
		sy = lerpf(1.0, 0.8, u)
	elif t >= 0.915 and t < 0.96:
		var u := floorf((t - 0.915) / 0.045 * 4.0) / 4.0
		dy = lerpf(31.0, 62.0, u)
		rot = lerpf(-8.0, -16.0, u)
		sy = lerpf(0.8, 0.12, u)
	elif t >= 0.96:
		op = 0.25 if (t >= 0.98 and t < 0.995) else 0.0
	return {"op": op, "dy": dy, "rot": rot, "sy": sy}


func _yazi_ciz() -> void:
	var ad := _a_durum()
	var piv := Vector2(459.5 / 826.0 * 300.0, 83.5)
	_yc.draw_set_transform(piv + Vector2(0, roundf(float(ad.dy))), deg_to_rad(float(ad.rot)), Vector2(1, float(ad.sy)))
	_yc.draw_texture_rect(_tita, Rect2(-piv, Vector2(300, 83.53510895883777)), false, Color(1, 1, 1, float(ad.op)))
	_yc.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Z'nin alev bölgeleri (Z görselinde 0..1): [x, y, yarıçap, tohum]
const ALEV := [[0.42, 0.17, 0.16, 1], [0.58, 0.21, 0.14, 2], [0.73, 0.55, 0.15, 3], [0.22, 0.74, 0.15, 4], [0.41, 0.80, 0.13, 5], [0.70, 0.77, 0.2, 6]]
var _add: CanvasItemMaterial


func _alevler() -> void:
	var op := 1.0
	if _add == null:
		_add = CanvasItemMaterial.new()
		_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var zr := Rect2(60, 86, 180.0, 199.6)
	_fc.material = _add
	for a in ALEV:
		var sd: float = float(a[3])
		var k := 0.5 + 0.5 * sin(_t * 9.0 + sd * 2.3) * cos(_t * 5.3 + sd)
		var c := zr.position + Vector2((float(a[0]) - 0.074) * zr.size.x, float(a[1]) * zr.size.y)
		var r: float = float(a[2]) * zr.size.x * (0.85 + 0.3 * k)
		var g := r * 1.7   # yumuşak kenarlı parıltı
		_fc.draw_texture_rect(_hale(), Rect2(c + Vector2(-g, -g - r * 0.35), Vector2(g, g) * 2.0), false, Color(1.0, 0.52, 0.16, (0.16 + 0.26 * k) * op))


var _hl: GradientTexture2D


func _hale() -> GradientTexture2D:
	if _hl == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.25, 0.55, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 0.75), Color(1, 1, 1, 0.38), Color(1, 1, 1, 0.09), Color(1, 1, 1, 0.0)])
		_hl = GradientTexture2D.new()
		_hl.gradient = g
		_hl.fill = GradientTexture2D.FILL_RADIAL
		_hl.fill_from = Vector2(0.5, 0.5)
		_hl.fill_to = Vector2(1.0, 0.5)
		_hl.width = 96
		_hl.height = 96
	return _hl
