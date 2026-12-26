extends Control
## Menü sloganı: parazitli telsiz yayını gibi değişen tek ince satır. Kutusunun tam ortasına çizilir.
const UI := preload("res://kodlar/ui.gd")
const HUD := preload("res://kodlar/hud.gd")
const SOZ := ["Hayatta kal…", "Sırları çöz…", "Kardeşini bul…"]
const SURE := 3.8
const YESIL := Color("#b4dc9b")
const PARAZIT := "#/%_~|"
const BOY := 16

var _t := 0.0
var _f: Font = HUD.yazi_tipi(700)
var _golge: GradientTexture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var g := Gradient.new()   # yazının arkasında kenarsız, yumuşak karartı
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	g.colors = PackedColorArray([Color(0.03, 0.025, 0.025, 0.62), Color(0.03, 0.025, 0.025, 0.34), Color(0.03, 0.025, 0.025, 0.0)])
	_golge = GradientTexture2D.new()
	_golge.gradient = g
	_golge.fill = GradientTexture2D.FILL_RADIAL
	_golge.fill_from = Vector2(0.5, 0.5)
	_golge.fill_to = Vector2(1.0, 0.5)
	_golge.width = 128
	_golge.height = 128


func _process(dt: float) -> void:
	var u0 := fmod(_t, SURE)
	_t += dt
	if u0 < SURE - 0.3 and fmod(_t, SURE) >= SURE - 0.3 and is_visible_in_tree():   # söz değişirken telsiz hışırdar
		Ses.cal("parazit", 0.3)
	queue_redraw()


func _draw() -> void:
	var i := int(_t / SURE) % SOZ.size()
	var u := fmod(_t, SURE)
	var cizirti := u < 0.45 or u > SURE - 0.25
	var m := (size / 2.0).round()
	draw_texture_rect(_golge, Rect2(m - Vector2(175, 26), Vector2(350, 52)), false)
	var r := RandomNumberGenerator.new()
	r.seed = int(_t * 14.0) + 11
	var s: String = tr(SOZ[i])
	if cizirti:
		var q := ""
		for c in s:
			q += c if r.randf() > 0.55 else PARAZIT[r.randi() % PARAZIT.length()]
		s = q
	# ortalama gerçek söze göre: parazitte satır zıplamaz
	var w := _f.get_string_size(tr(SOZ[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, BOY).x
	draw_string_outline(_f, m + Vector2(-w / 2.0, 6), s, HORIZONTAL_ALIGNMENT_LEFT, w + 30.0, BOY, 5, Color(0.04, 0.05, 0.03, 0.85))
	draw_string(_f, m + Vector2(-w / 2.0, 6), s, HORIZONTAL_ALIGNMENT_LEFT, w + 30.0, BOY, Color(YESIL, 0.7 if cizirti else 1.0))
	# solda yayın ışığı, sağda ses çubukları; ikisi de ortadan eşit uzaklıkta
	var a := m + Vector2(-92, 0)
	draw_circle(a, 3.0, Color("#e0483a") if int(_t * 2.0) % 2 == 0 else Color("#6e2822"))
	for k in [7.0, 12.0]:
		draw_arc(a, k, -0.7, 0.7, 8, Color(YESIL, 0.8), 2.0)
		draw_arc(a, k, PI - 0.7, PI + 0.7, 8, Color(YESIL, 0.8), 2.0)
	for k in 6:
		var h := 2.0 + r.randf() * (9.0 if u < 2.4 else 2.5)
		draw_rect(Rect2(m + Vector2(79 + k * 5, -h), Vector2(2, h * 2.0)), Color(YESIL, 0.75))
