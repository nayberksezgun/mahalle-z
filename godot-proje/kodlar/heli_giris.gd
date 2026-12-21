extends CanvasLayer
## Yeni oyun açılışı: helikopter vadiye alçalır, kapıdan iner, kalkıp gider. Pervaneler dönen, rüzgâr tozu.
const GOVDE := preload("res://varliklar/heli_govde.png")
var _t := 0.0
var _c: Control
var _toz: CPUParticles2D
const SURE := 7.0
const MAST := Vector2(208, 46)   # ana rotor merkezi (gövde resminde)
const KUYRUK := Vector2(470, 28)


func _init() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_c = Control.new()
	_c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_c.draw.connect(_ciz)
	add_child(_c)
	_toz = CPUParticles2D.new()
	_toz.amount = 40
	_toz.lifetime = 1.2
	_toz.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_toz.emission_sphere_radius = 70.0
	_toz.direction = Vector2(0, 0)
	_toz.spread = 180.0
	_toz.initial_velocity_min = 80.0
	_toz.initial_velocity_max = 180.0
	_toz.scale_amount_min = 3.0
	_toz.scale_amount_max = 8.0
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.7, 0.65, 0.5, 0.35), Color(0.7, 0.65, 0.5, 0.0)])
	_toz.color_ramp = g
	_toz.emitting = false
	_c.add_child(_toz)


func _poz(t: float) -> Vector2:
	var v := _c.size
	var gir := Vector2(-v.x * 0.5, v.y * 0.12)
	var dur := Vector2(v.x * 0.5, v.y * 0.36)
	var cik := Vector2(v.x * 1.4, -v.y * 0.15)
	if t < 2.4:
		var u := 1.0 - pow(1.0 - t / 2.4, 3.0)
		return gir.lerp(dur, u)
	if t < 4.6:
		return dur + Vector2(sin(t * 1.7) * 6.0, sin(t * 2.3) * 5.0)
	var u2 := pow((t - 4.6) / (SURE - 4.6), 2.0)
	return dur.lerp(cik, clampf(u2, 0.0, 1.0))


func _process(dt: float) -> void:
	_t += dt
	if _t >= SURE:
		queue_free()
		return
	_toz.position = _poz(_t) + Vector2(0, 110)
	_toz.emitting = _t > 1.2 and _t < 5.6
	_c.queue_redraw()


func _ciz() -> void:
	var s := minf(_c.size.x / 520.0, 1.0)
	var p := _poz(_t)
	var o := p - GOVDE.get_size() * s * 0.5
	var al := clampf(minf(_t / 0.6, (SURE - _t) / 0.8), 0.0, 1.0)
	# gölge
	_c.draw_set_transform(p + Vector2(40, 170) * s, 0.0, Vector2(1.0, 0.28))
	_c.draw_circle(Vector2.ZERO, 120.0 * s, Color(0, 0, 0, 0.28 * al))
	_c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_c.draw_texture_rect(GOVDE, Rect2(o, GOVDE.get_size() * s), false, Color(1, 1, 1, al))
	# ana rotor: dönen kanatlar, elips (üstten bakış perspektifi) + hareket bulanıklığı
	var m := o + MAST * s
	var spd := 22.0
	var a0 := _t * spd
	_c.draw_set_transform(m, 0.0, Vector2(1.0, 0.36))
	_c.draw_circle(Vector2.ZERO, 215.0 * s, Color(0.15, 0.17, 0.15, 0.16 * al))
	for k in 4:
		var a := a0 + k * PI / 2.0
		for tr in 4:
			var aa := a - tr * 0.16
			_c.draw_line(Vector2.ZERO, Vector2(cos(aa), sin(aa)) * 215.0 * s, Color(0.12, 0.13, 0.12, (0.85 - tr * 0.22) * al), 7.0 * s)
	_c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# kuyruk rotoru
	var kp := o + KUYRUK * s
	_c.draw_set_transform(kp, 0.0, Vector2(0.4, 1.0))
	for k in 2:
		var a := _t * 30.0 + k * PI / 2.0
		_c.draw_line(Vector2.ZERO, Vector2(cos(a), sin(a)) * 34.0 * s, Color(0.12, 0.13, 0.12, 0.8 * al), 4.0 * s)
	_c.draw_circle(Vector2.ZERO, 30.0 * s, Color(0.15, 0.17, 0.15, 0.15 * al))
	_c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
