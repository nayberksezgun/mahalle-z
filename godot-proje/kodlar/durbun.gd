extends CanvasLayer
## Dürbünle karşı kıyıya bakış: üç durak, yuvarlak görüş, altta karakterin düşüncesi. Dokununca sıradakine geçer.
const UI := preload("res://kodlar/ui.gd")
const DURAK := [   # [x, z, yakınlık, yazı]
	[39.2, 86.0, 0.75, "Köprünün öbür başında sekiz on kişi. Barikata yükleniyorlar ama geçemiyorlar."],
	[54.0, 65.5, 1.0, "Meydan kalabalık. Saat kulesi hâlâ ayakta."],
	[56.4, 53.0, 1.2, "Belediyenin çatısında kırmızı bir ışık yanıp sönüyor. Orada elektrik var."],
]
var o: Node3D
var _bitti: Callable
var _i := -1
var _t := 0.0
var _px0 := Vector2.ZERO
var _z: Array = []
var _yuz: Control
var _yazi: Label
var _kap := 1.0      # perde


func kur(oyun: Node3D, bitti: Callable) -> void:
	o = oyun
	_bitti = bitti
	layer = 38
	process_mode = Node.PROCESS_MODE_ALWAYS
	_px0 = Vector2(o.px, o.pz)
	if DisplayServer.get_name() == "headless":
		_bitti.call()
		return
	o.add_child(self)
	o.get_tree().paused = true
	_yuz = Control.new()
	_yuz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_yuz.mouse_filter = Control.MOUSE_FILTER_STOP
	_yuz.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and _t > 0.7:
			_t = maxf(_t, SURE - 0.35))
	_yuz.draw.connect(_ciz)
	add_child(_yuz)
	_yazi = UI.etiket("", 15, UI.KREM, 700)
	_yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_yazi.anchor_left = 0.08
	_yazi.anchor_right = 0.92
	_yazi.anchor_top = 0.76
	_yazi.anchor_bottom = 0.9
	add_child(_yazi)
	o.hud.visible = false
	o.basarim_yon.visible = false
	o.yeni_bina_yon.process_mode = Node.PROCESS_MODE_ALWAYS   # telsiz direğinin lambası yanıp sönsün
	if o.harita_yon:
		o.harita_yon.visible = false
	_gec()


const SURE := 4.6


func _gec() -> void:
	for q in _z:
		o.zombi_yon.liste.erase(q)
		q.node.queue_free()
		q.golge.queue_free()
	_z.clear()
	_i += 1
	_t = 0.0
	if _i >= DURAK.size():
		_kapat()
		return
	var d: Array = DURAK[_i]
	o.px = d[0]
	o.pz = d[1]
	o._gorunurluk(true)
	RenderingServer.global_shader_parameter_set("mz_player", Vector3(d[0], -99.0, d[1] - 60.0))
	_yazi.text = d[3]
	Ses.cal("pick", 0.3)
	var n: int = [9, 16, 4][_i]
	for i in n * 6:
		if _z.size() >= n:
			break
		var x: float = d[0] + (randf_range(-1.0, 1.0) if _i == 0 else randf_range(-4.5, 4.5))
		var z: float = d[1] + (randf_range(-3.5, 2.6) if _i == 0 else randf_range(-3.0, 5.0))
		if _i > 0 and not o.bos_mu(x, z, 0.3):
			continue
		var q: Dictionary = o.zombi_yon.yarat(x, z, 3.0, "", "", "normal")
		q.node.yaw = randf_range(-0.6, 0.6) if _i == 0 else randf() * TAU
		_z.append(q)


func _process(dt: float) -> void:
	if _i < 0 or _i >= DURAK.size():
		return
	_t += dt
	_kap = maxf(1.0 - _t / 0.35, clampf((_t - SURE + 0.35) / 0.35, 0.0, 1.0))
	var d: Array = DURAK[_i]
	var kc: float = o.kamera_carpan * float(d[2])
	var kx := sin(_t * 0.9) * 0.35 + (_t / SURE - 0.5) * 1.6
	var kz := sin(_t * 1.3) * 0.2
	o.cam.position = Vector3(d[0] + kx, 12.5 * kc, d[1] + kz + 10.5 * kc)
	o.cam.look_at(Vector3(d[0] + kx, 0.0, d[1] + kz), Vector3.UP)
	for q in _z:
		var k: Node3D = q.node
		k.visible = true
		k.walk += dt * 5.0
		k.move = 0.35
		k.poz()
		k.position = Vector3(q.x, 0.29 if _i == 0 and o.nehir_yon._guverte(q.x, q.z, 0) else 0.0, q.z)
		q.golge.position = k.position
	_yazi.modulate.a = 1.0 - _kap
	_yuz.queue_redraw()
	if _t >= SURE:
		_gec()


func _kapat() -> void:
	o.px = _px0.x
	o.pz = _px0.y
	o.cam_x = o.px
	o.cam_z = o.pz
	o._gorunurluk(true)
	o.hud.visible = true
	o.basarim_yon.visible = true
	o.yeni_bina_yon.process_mode = Node.PROCESS_MODE_INHERIT
	if o.harita_yon:
		o.harita_yon.visible = true
	o.get_tree().paused = false
	_bitti.call()
	queue_free()


## Dürbün görüşü: piksel kenarlı daire, ince artı çizgisi, gerisi siyah
func _ciz() -> void:
	var w := _yuz.size
	var p := 6.0
	var m := Vector2(w.x * 0.5, w.y * 0.42)
	var r := minf(w.x * 0.47, w.y * 0.36)
	var kara := Color(0.02, 0.02, 0.025)
	_yuz.draw_rect(Rect2(0, 0, w.x, m.y - r), kara)
	_yuz.draw_rect(Rect2(0, m.y + r, w.x, w.y - m.y - r), kara)
	var y := -r
	while y < r:
		var e: float = floorf(sqrt(maxf(0.0, r * r - (y + p * 0.5) * (y + p * 0.5))) / p) * p
		_yuz.draw_rect(Rect2(0, m.y + y, m.x - e, p + 0.6), kara)
		_yuz.draw_rect(Rect2(m.x + e, m.y + y, w.x - m.x - e, p + 0.6), kara)
		_yuz.draw_rect(Rect2(m.x - e, m.y + y, p * 1.6, p + 0.6), Color(0, 0, 0, 0.45))
		_yuz.draw_rect(Rect2(m.x + e - p * 1.6, m.y + y, p * 1.6, p + 0.6), Color(0, 0, 0, 0.45))
		y += p
	var c := Color(0.95, 0.9, 0.75, 0.35)
	_yuz.draw_rect(Rect2(m.x - 0.75, m.y - 16, 1.5, 32), c)
	_yuz.draw_rect(Rect2(m.x - 16, m.y - 0.75, 32, 1.5), c)
	for k in [-3, -2, 2, 3]:
		_yuz.draw_rect(Rect2(m.x + k * r / 4.0 - 0.75, m.y - 4, 1.5, 8), c)
	if _kap > 0.0:
		_yuz.draw_rect(Rect2(Vector2.ZERO, w), Color(0.02, 0.02, 0.025, _kap))
