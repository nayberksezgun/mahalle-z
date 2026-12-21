extends Control
## Ana menü: çizilmiş hikâye görseli + hareket (yavaş yakınlaşma, sis, ateş titremesi, kıvılcım, rüzgâr)
const OR := Vector2(756, 1344)
var _img: TextureRect
var _kok: Control
var _t := 0.0
var _isik: Sprite2D
var _sis: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	_kok = Control.new()
	_kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kok.size = OR
	add_child(_kok)
	_img = TextureRect.new()
	_img.texture = load("res://varliklar/menu_arka.png")
	_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_img.size = OR
	_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kok.add_child(_img)
	# sis katmanları (yatay kayan yumuşak beyaz bantlar)
	for i in 3:
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(0.75, 0.85, 0.85, 0.0), Color(0.75, 0.85, 0.85, 0.10), Color(0.75, 0.85, 0.85, 0.0)])
		var gt := GradientTexture2D.new()
		gt.gradient = g
		gt.fill_from = Vector2(0.5, 0.0)
		gt.fill_to = Vector2(0.5, 1.0)
		gt.width = 8
		gt.height = 128
		var tr := TextureRect.new()
		tr.texture = gt
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.size = Vector2(OR.x * 1.6, 150)
		tr.position = Vector2(-OR.x * 0.3, 430 + i * 140)
		tr.modulate.a = 0.0
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_kok.add_child(tr)
		_sis.append(tr)
	# ateş ışığı
	var rg := Gradient.new()
	rg.colors = PackedColorArray([Color(1.0, 0.6, 0.2, 0.55), Color(1.0, 0.4, 0.1, 0.0)])
	var rt := GradientTexture2D.new()
	rt.gradient = rg
	rt.fill = GradientTexture2D.FILL_RADIAL
	rt.fill_from = Vector2(0.5, 0.5)
	rt.fill_to = Vector2(1.0, 0.5)
	rt.width = 256
	rt.height = 256
	_isik = Sprite2D.new()
	_isik.texture = rt
	_isik.position = Vector2(240, 880)
	_isik.scale = Vector2(2.4, 2.0)
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_isik.material = m
	_kok.add_child(_isik)
	# kıvılcımlar
	var p := CPUParticles2D.new()
	p.position = Vector2(240, 870)
	p.amount = 24
	p.lifetime = 2.6
	p.direction = Vector2(0.15, -1)
	p.spread = 25.0
	p.gravity = Vector2(6, -20)
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 55.0
	p.scale_amount_min = 1.2
	p.scale_amount_max = 2.6
	p.color = Color(1.0, 0.65, 0.25, 0.9)
	var cg := Gradient.new()
	cg.colors = PackedColorArray([Color(1, 0.8, 0.4, 1), Color(1, 0.3, 0.1, 0)])
	p.color_ramp = cg
	p.material = m
	_kok.add_child(p)
	# duman
	var d := CPUParticles2D.new()
	d.position = Vector2(255, 830)
	d.amount = 14
	d.lifetime = 5.0
	d.direction = Vector2(0.3, -1)
	d.spread = 15.0
	d.gravity = Vector2(10, -6)
	d.initial_velocity_min = 8.0
	d.initial_velocity_max = 18.0
	d.scale_amount_min = 6.0
	d.scale_amount_max = 14.0
	var dg := Gradient.new()
	dg.colors = PackedColorArray([Color(0.7, 0.7, 0.7, 0.0), Color(0.7, 0.72, 0.72, 0.18), Color(0.7, 0.7, 0.7, 0.0)])
	d.color_ramp = dg
	_kok.add_child(d)
	get_viewport().size_changed.connect(_duzen)
	_duzen()


func _duzen() -> void:
	var v := size
	if v.x < 2.0:
		v = get_viewport_rect().size
	var s := maxf(v.x / OR.x, v.y / OR.y) * (1.05 + 0.025 * sin(_t * 0.15))
	_kok.scale = Vector2(s, s)
	_kok.position = (v - OR * s) * 0.5 + Vector2(sin(_t * 0.2) * 6.0, 0)


func _process(dt: float) -> void:
	_t += dt
	_duzen()
	var f := 0.82 + 0.12 * sin(_t * 9.0) + 0.06 * sin(_t * 23.0 + 1.0)
	_isik.modulate.a = f
	_isik.scale = Vector2(2.4, 2.0) * (0.96 + 0.06 * f)
	for i in _sis.size():
		var tr: TextureRect = _sis[i]
		tr.position.x = -OR.x * 0.3 + fmod(_t * (6.0 + i * 4.0) + i * 200.0, OR.x * 0.6) - OR.x * 0.3 * (1 if i % 2 == 0 else 0)
		tr.modulate.a = 0.7 + 0.3 * sin(_t * 0.4 + i)
