extends CanvasLayer
## Konuşma kutusu (web: cdSay / cdDlg). Krem renkli kutuda ad, metin ve seçenek düğmeleri.

const HUD := preload("res://kodlar/hud.gd")

var kutu: PanelContainer
var ad_l: Label
var metin_l: Label
var dugmeler: VBoxContainer


func _init() -> void:
	layer = 40


func _ready() -> void:
	kutu = PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color("#e6d6ae")
	s.set_border_width_all(4)
	s.border_color = Color("#4a2f18")
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 11
	s.content_margin_bottom = 12
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 3
	s.shadow_offset = Vector2(0, 4)
	kutu.add_theme_stylebox_override("panel", s)
	kutu.anchor_left = 0.5
	kutu.anchor_right = 0.5
	kutu.anchor_top = 1.0
	kutu.anchor_bottom = 1.0
	kutu.offset_left = -190
	kutu.offset_right = 190
	kutu.grow_vertical = Control.GROW_DIRECTION_BEGIN
	kutu.offset_bottom = -256
	kutu.offset_top = -256
	kutu.visible = false
	add_child(kutu)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	kutu.add_child(v)
	ad_l = Label.new()
	ad_l.add_theme_font_override("font", HUD.yazi_tipi(800))
	ad_l.add_theme_font_size_override("font_size", 12)
	ad_l.add_theme_color_override("font_color", Color("#8a5a2a"))
	v.add_child(ad_l)
	metin_l = Label.new()
	metin_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	metin_l.custom_minimum_size.x = 340
	metin_l.add_theme_font_override("font", HUD.yazi_tipi(600))
	metin_l.add_theme_font_size_override("font_size", 14)
	metin_l.add_theme_color_override("font_color", Color("#2a2418"))
	v.add_child(metin_l)
	dugmeler = VBoxContainer.new()
	dugmeler.add_theme_constant_override("separation", 8)
	v.add_child(dugmeler)


func soyle(ad: String, metin: String, secenekler: Array, devam: Callable) -> void:
	## secenekler: [[etiket, Callable], ...]; boşsa tek "Devam" düğmesi.
	kutu.visible = true
	var ata := get_parent()
	if ata != null and "vur_basili" in ata:
		ata.vur_basili = false
	if ata != null and "joy_on" in ata:
		ata.joy_on = false
		ata.joy_id = -1
		ata.joy_dx = 0.0
		ata.joy_dy = 0.0   # konuşma açılırken basılı kalan vuruş düğmesi takılı kalmasın
	ad_l.text = ad
	metin_l.text = metin
	for c in dugmeler.get_children():
		c.queue_free()
	var liste: Array = secenekler if secenekler.size() > 0 else [["Devam", devam]]
	for s in liste:
		var b := Button.new()
		b.text = s[0]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_override("font", HUD.yazi_tipi(700))
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_color_override("font_color", Color("#f4ecd6"))
		b.add_theme_color_override("font_hover_color", Color("#f4ecd6"))
		b.add_theme_color_override("font_pressed_color", Color("#f4ecd6"))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#6b4524")
		sb.set_border_width_all(2)
		sb.border_color = Color("#2a1808")
		sb.content_margin_left = 11
		sb.content_margin_right = 11
		sb.content_margin_top = 8
		sb.content_margin_bottom = 8
		for n in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(n, sb)
		var f: Callable = s[1]
		b.pressed.connect(func() -> void:
			kutu.visible = false
			f.call())
		dugmeler.add_child(b)


func dizi(satirlar: Array, son: Callable, i := 0) -> void:
	if i >= satirlar.size():
		var ata := get_parent()
		if ata != null and "joy_on" in ata:
			ata.joy_on = false
			ata.joy_id = -1
			ata.joy_dx = 0.0
			ata.joy_dy = 0.0
		if ata != null and "oyuncu" in ata and ata.oyuncu != null:
			ata.oyuncu.move = 0.0
		son.call()
		return
	var a: Array = satirlar[i]
	soyle(a[0], a[1], [], func() -> void: dizi(satirlar, son, i + 1))
