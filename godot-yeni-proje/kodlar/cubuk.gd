extends Control
## Karakterin ya da yapının üstünde dolan tahta çubuk (uretim.gd, insaat.gd)

const HUD := preload("res://kodlar/hud.gd")
var ad := ""
var alt := ""
var u := 0.0
var _cerceve: Texture2D = HUD.parca("yukleme")   # elde tutulmazsa çizilmeden silinir


static func yeni(o: Node, isim: String) -> Control:
	var cl := CanvasLayer.new()
	cl.layer = 12
	o.add_child(cl)
	var c = load("res://kodlar/cubuk.gd").new()
	c.ad = isim
	c.size = Vector2(150, 46)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.visible = false
	cl.add_child(c)
	return c


func kapat() -> void:
	get_parent().queue_free()


## Çubuğun altını dünyadaki noktaya oturtur, ekranın dışına taşırmaz
func yer(cam: Camera3D, p: Vector3) -> void:
	var e := cam.unproject_position(p) - Vector2(75, 44)
	var b := get_viewport_rect().size
	position = Vector2(clampf(e.x, 8, b.x - 158), clampf(e.y, 96, b.y - 330)).round()
	queue_redraw()


func _yaz(s: String, y: float, boy: int, renk: Color) -> void:
	s = tr(s)
	var f := HUD.yazi_tipi(800)
	var g := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
	draw_string_outline(f, Vector2(75 - g / 2.0, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, 5, Color("#1c120c"))
	draw_string(f, Vector2(75 - g / 2.0, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, renk)


func _draw() -> void:
	_yaz(ad, 14, 13, Color("#f4e6c8"))
	draw_texture(_cerceve, Vector2(12, 22))
	var w := roundf(115.0 * clampf(u, 0.0, 1.0))
	draw_rect(Rect2(17, 27, w, 7), Color("#e8963a"))
	draw_rect(Rect2(17, 27, w, 2), Color("#ffc878"))
	draw_rect(Rect2(17, 33, w, 1), Color("#a55f20"))
	if alt != "":
		_yaz(alt, 52, 11, Color("#ffd9a0"))
