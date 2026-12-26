extends Control
## Çamlıbel dürbünü: adanın kıyısı. Sürükleyerek gez, binaya dokun, "BU BİNA" de. İskeleden soldan yedinci bina aranır.
signal bitti(ok: bool)
const UI := preload("res://kodlar/ui.gd")
const G := 74.0
const DOGRU := 6
## [en, boy, çatı: 0 düz 1 üçgen, kule: 0 yok 1 çan kulesi 2 fener 3 saat, duvar, çatı rengi]
const BINA := [[52, 40, 1, 0, "#d8c8a4", "#a8482f"], [44, 58, 0, 0, "#c9b48c", "#6f6258"], [58, 36, 1, 0, "#e2d6b4", "#8a3a2a"], [40, 50, 1, 3, "#c4a886", "#7a4a34"], [54, 44, 1, 1, "#d6c6a6", "#a8482f"],
	[48, 62, 0, 0, "#bfae92", "#6f6258"], [56, 46, 1, 1, "#e6dcc2", "#5a7a80"], [44, 38, 1, 0, "#cdb890", "#a8482f"], [60, 34, 0, 0, "#b8a888", "#6f6258"], [36, 44, 1, 2, "#e8e2d2", "#a8482f"]]
var f: Font
var _x := -60.0
var _sec := -1
var _tut := false
var _bas := Vector2.ZERO
var _tasi := 0.0
var _t := 0.0
var _msj := "Sürükle, say, binaya dokun."
var _dg: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	UI.ahsap = true
	_dg = UI.dugme("BU BİNA", true, 46, 15)
	var k := UI.dugme("ÇEKİL", false, 46, 15)
	UI.ahsap = false
	for q in [[_dg, -150], [k, 10]]:
		q[0].set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		q[0].position = Vector2(q[1], -120)
		q[0].custom_minimum_size = Vector2(140, 46)
		add_child(q[0])
	_dg.visible = false
	_dg.pressed.connect(func() -> void:
		if _sec == DOGRU:
			bitti.emit(true)
		else:
			_msj = ["İskelenin dibindeki. Yedi değil.", "Baştan say. İskeleden sola değil, soldan sağa."][randi() % 2] if _sec != 4 else "Çan kulesi var, ama beşinci bina bu."
			Ses.cal("kilitli", 0.7)
			_sec = -1
			_dg.visible = false)
	k.pressed.connect(func() -> void: bitti.emit(false))


func _r() -> float:
	return minf(size.x, size.y) * 0.46


func _bx(i: int) -> float:
	return size.x / 2.0 - _x + i * G


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_tut = e.pressed
		if e.pressed:
			_bas = e.position
			_tasi = 0.0
		elif _tasi < 10.0 and e.position.distance_to(Vector2(size.x / 2.0, size.y * 0.42)) < _r():
			for i in BINA.size():
				if absf(e.position.x - _bx(i)) < G / 2.0:
					_sec = i
					_dg.visible = true
					Ses.cal("tik", 0.6)
	elif e is InputEventMouseMotion and _tut:
		_x = clampf(_x - e.relative.x, -110.0, G * 9.0 + 70.0)
		_tasi += absf(e.relative.x)


func _process(dt: float) -> void:
	_t += dt
	queue_redraw()


func _draw() -> void:
	if size.x < 60.0:
		return
	var c := Vector2(size.x / 2.0, size.y * 0.42)
	var r := _r()
	var uf := c.y + r * 0.22
	for q in 12:   # sabah göğü
		draw_rect(Rect2(c.x - r, c.y - r + q * r * 0.105, r * 2, r * 0.11), Color("#8fb4c4").lerp(Color("#f0d0a4"), q / 11.0))
	draw_circle(Vector2(c.x + 60 - _x * 0.06, uf - r * 0.5), 15, Color("#ffe9b0"))
	var tp := PackedVector2Array([Vector2(c.x - r, uf)])   # adanın sırtı
	for q in 41:
		var x := c.x - r + q * r / 20.0
		var w := x + _x * 0.6
		tp.append(Vector2(x, uf - maxf(8.0, 44.0 + 26.0 * sin(w * 0.007 + 0.6) + 8.0 * sin(w * 0.031))))
	tp.append(Vector2(c.x + r, uf))
	draw_colored_polygon(tp, Color("#6a8a6a"))
	draw_rect(Rect2(c.x - r, uf, r * 2, r), Color("#3f7486"))
	for q in 26:
		var wx := fposmod(q * 47.0 - _x * 1.1 + sin(_t + q) * 6.0, r * 2)
		draw_rect(Rect2(c.x - r + wx, uf + 10 + (q * 23 % int(r * 0.7)), 16, 2), Color(0.8, 0.92, 0.92, 0.35))
	draw_rect(Rect2(size.x / 2.0 - _x - 128, uf - 5, 84, 6), Color("#6b4a30"))   # iskele
	for q in 5:
		draw_rect(Rect2(size.x / 2.0 - _x - 124 + q * 18, uf, 4, 14), Color("#4f3626"))
	draw_rect(Rect2(size.x / 2.0 - _x - 44, uf - 3, G * 10 + 30, 6), Color("#a39a86"))   # rıhtım
	for i in BINA.size():
		_bina(i, _bx(i), uf - 3)
	draw_arc(c, r + 400.0, 0, TAU, 96, Color("#0d0b0a"), 800.0)
	draw_arc(c, r + 3.0, 0, TAU, 96, Color("#8a6a34"), 7.0)
	draw_arc(c, r - 3.0, 0, TAU, 96, Color(0, 0, 0, 0.35), 8.0)
	_yazi("ADA KIYISI", Vector2(c.x, c.y - r - 26), 18, Color("#ffe9b0"))
	_yazi("“İskeleden soldan say: yedinci bina.”", Vector2(c.x, c.y + r + 34), 13, Color("#d8c8a4"))
	_yazi(_msj, Vector2(c.x, c.y + r + 58), 13, Color("#ffc24a"))


func _yazi(s: String, p: Vector2, b: int, renk: Color) -> void:
	s = tr(s)
	draw_string(f, p - Vector2(f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, b).x / 2.0, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, b, renk)


func _bina(i: int, x: float, y: float) -> void:
	var B: Array = BINA[i]
	var w: float = B[0]
	var h: float = B[1]
	var d := Color(B[4])
	var ct := Color(B[5])
	draw_rect(Rect2(x - w / 2, y - h, w, h), d)
	draw_rect(Rect2(x + w / 2 - 7, y - h, 7, h), d.darkened(0.2))
	if B[2] == 1:
		draw_colored_polygon(PackedVector2Array([Vector2(x - w / 2 - 3, y - h), Vector2(x, y - h - 16), Vector2(x + w / 2 + 3, y - h)]), ct)
	else:
		draw_rect(Rect2(x - w / 2 - 2, y - h - 4, w + 4, 5), ct)
	for q in range(int(w / 14.0)):
		for s in range(maxi(1, int(h / 20.0))):
			draw_rect(Rect2(x - w / 2 + 6 + q * 13, y - h + 7 + s * 17, 6, 8), Color("#3a4a50"))
	draw_rect(Rect2(x - 4, y - 12, 8, 12), Color("#5a3f2a"))
	match int(B[3]):
		1:   # çan kulesi
			draw_rect(Rect2(x - w / 2 - 4, y - h - 34, 15, h + 34), d.lightened(0.08))
			draw_rect(Rect2(x - w / 2 - 1, y - h - 27, 9, 11), Color("#2a2420"))
			draw_circle(Vector2(x - w / 2 + 3.5, y - h - 21), 3.0, Color("#c9a24a"))
			draw_colored_polygon(PackedVector2Array([Vector2(x - w / 2 - 6, y - h - 34), Vector2(x - w / 2 + 3.5, y - h - 47), Vector2(x - w / 2 + 13, y - h - 34)]), ct)
		2:
			draw_rect(Rect2(x + 4, y - h - 40, 10, 40), Color("#e8e2d2"))
			draw_rect(Rect2(x + 4, y - h - 28, 10, 6), Color("#a8482f"))
			draw_rect(Rect2(x + 2, y - h - 48, 14, 9), Color("#ffe08a"))
		3:
			draw_rect(Rect2(x - 7, y - h - 32, 14, 32), d.darkened(0.08))
			draw_circle(Vector2(x, y - h - 22), 5.0, Color("#f0ead8"))
	if _sec == i:
		draw_rect(Rect2(x - G / 2 + 3, y - h - 54, G - 6, h + 58), Color("#ffc24a"), false, 2.0)
