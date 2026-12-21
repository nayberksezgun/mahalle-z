extends Control
## Ana menü: çizilmiş Burgazada görseli + hareket (yavaş yakınlaşma, ateş/lamba titremesi, kıvılcım, duman, dalga ışıltısı, yıldız)
const OR := Vector2(756, 1344)
var _kok: Control
var _t := 0.0
var _isiklar: Array = []   # [Sprite2D, taban_alfa, hız, faz]
var _dalga: Array = []
var _yildiz: Array = []
var _add: CanvasItemMaterial


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	_kok = Control.new()
	_kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kok.size = OR
	add_child(_kok)
	var img := TextureRect.new()
	img.texture = load("res://varliklar/menu_arka.png")
	img.modulate = Color(1.55, 1.5, 1.5)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.size = OR
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kok.add_child(img)
	_add = CanvasItemMaterial.new()
	_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	# dalga ışıltısı (denizin olduğu sağ-orta bölge)
	for i in 7:
		var d := _radyal(Color(0.7, 0.85, 1.0, 0.22), Color(0.7, 0.85, 1.0, 0.0))
		var s := Sprite2D.new()
		s.texture = d
		s.material = _add
		s.scale = Vector2(1.6, 0.12)
		s.position = Vector2(300 + i * 60, 600 + (i % 4) * 55)
		_kok.add_child(s)
		_dalga.append(s)
	# ateşler ve lamba: [x, y, boyut, renk]
	for a in [[685, 925, 1.5, Color(1.0, 0.55, 0.15)], [487, 548, 0.7, Color(1.0, 0.5, 0.12)], [605, 585, 0.7, Color(1.0, 0.5, 0.12)], [695, 548, 0.8, Color(1.0, 0.5, 0.12)], [572, 725, 1.1, Color(1.0, 0.8, 0.4)]]:
		var d := _radyal(Color(a[3].r, a[3].g, a[3].b, 0.65), Color(a[3].r, a[3].g, a[3].b, 0.0))
		var s := Sprite2D.new()
		s.texture = d
		s.material = _add
		s.position = Vector2(a[0], a[1])
		s.scale = Vector2(a[2], a[2]) * 1.3
		_kok.add_child(s)
		_isiklar.append([s, a[2] * 1.3, randf_range(7.0, 13.0), randf() * 6.0])
	# kıvılcımlar (varil + gemi)
	for k in [[Vector2(685, 905), 26, 1.0], [Vector2(605, 560), 10, 0.6], [Vector2(490, 380), 8, 0.5]]:
		_kivilcim(k[0], k[1], k[2])
	# duman (helikopter dumanı, gemi dumanı, varil)
	for k in [[Vector2(490, 380), 12, 22.0], [Vector2(725, 495), 10, 18.0], [Vector2(490, 520), 8, 14.0], [Vector2(685, 880), 8, 10.0]]:
		_duman(k[0], k[1], k[2])
	# yıldız parıltısı
	var yr := RandomNumberGenerator.new()
	yr.seed = 5
	for i in 26:
		var s := ColorRect.new()
		s.color = Color(1, 1, 0.95, 0.9)
		s.size = Vector2(2.5, 2.5)
		s.position = Vector2(yr.randf_range(20, 740), yr.randf_range(20, 420))
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_kok.add_child(s)
		_yildiz.append([s, yr.randf() * 6.0, yr.randf_range(0.8, 2.2)])
	get_viewport().size_changed.connect(_duzen)
	_duzen()


func _radyal(c0: Color, c1: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.colors = PackedColorArray([c0, c1])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 128
	t.height = 128
	return t


func _kivilcim(p: Vector2, adet: int, boy: float) -> void:
	var q := CPUParticles2D.new()
	q.position = p
	q.amount = adet
	q.lifetime = 2.4
	q.direction = Vector2(0.2, -1)
	q.spread = 28.0
	q.gravity = Vector2(8, -18)
	q.initial_velocity_min = 18.0
	q.initial_velocity_max = 55.0
	q.scale_amount_min = 1.2 * boy
	q.scale_amount_max = 2.6 * boy
	var cg := Gradient.new()
	cg.colors = PackedColorArray([Color(1, 0.8, 0.4, 1), Color(1, 0.3, 0.1, 0)])
	q.color_ramp = cg
	q.material = _add
	_kok.add_child(q)


func _duman(p: Vector2, adet: int, yay: float) -> void:
	var d := CPUParticles2D.new()
	d.position = p
	d.amount = adet
	d.lifetime = 6.0
	d.direction = Vector2(0.5, -1)
	d.spread = yay
	d.gravity = Vector2(14, -4)
	d.initial_velocity_min = 8.0
	d.initial_velocity_max = 20.0
	d.scale_amount_min = 10.0
	d.scale_amount_max = 26.0
	var dg := Gradient.new()
	dg.colors = PackedColorArray([Color(0.12, 0.12, 0.13, 0.0), Color(0.12, 0.12, 0.14, 0.32), Color(0.1, 0.1, 0.12, 0.0)])
	d.color_ramp = dg
	var tex := _radyal(Color(1, 1, 1, 1), Color(1, 1, 1, 0))
	d.texture = tex
	_kok.add_child(d)


func _duzen() -> void:
	var v := size
	if v.x < 2.0:
		v = get_viewport_rect().size
	var s := maxf(v.x / OR.x, v.y / OR.y) * (1.04 + 0.03 * (0.5 + 0.5 * sin(_t * 0.12)))
	_kok.scale = Vector2(s, s)
	_kok.position = (v - OR * s) * 0.5


func _process(dt: float) -> void:
	_t += dt
	_duzen()
	for i in _isiklar:
		var s: Sprite2D = i[0]
		var f := 0.78 + 0.14 * sin(_t * i[2] + i[3]) + 0.08 * sin(_t * i[2] * 2.7 + i[3])
		s.modulate.a = f
		s.scale = Vector2.ONE * float(i[1]) * (0.94 + 0.1 * f)
	for k in _dalga.size():
		var s: Sprite2D = _dalga[k]
		s.modulate.a = 0.35 + 0.65 * (0.5 + 0.5 * sin(_t * 0.9 + k * 1.7))
		s.position.x = 300.0 + fmod(k * 83.0 + _t * (9.0 + k), 440.0)
	for y in _yildiz:
		var r: ColorRect = y[0]
		r.modulate.a = 0.25 + 0.75 * (0.5 + 0.5 * sin(_t * float(y[2]) + float(y[1])))
