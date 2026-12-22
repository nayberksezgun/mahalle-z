extends CanvasLayer
## Ekran göstergeleri: alttaki can/enerji/açlık/susuzluk şeridi, üstteki seviye çubuğu,
## ipucu yazısı, büyük duyuru ve dünyada yükselen "+eşya" yazıları. Görünüş web'deki HUD v3 ile aynı.

const UI_KUTU := preload("res://kodlar/ui.gd")
const RUBIK := preload("res://varliklar/font/Rubik.ttf")
const MZPIX := preload("res://varliklar/font/MZPix.ttf")
const SIMGE := preload("res://varliklar/font/Simge.ttf")
const YAZI_RENK := Color("#f1e8d6")

var kok: Control
var stat_bar := {}     # ad -> BarCiz
var stat_yazi := {}    # ad -> Label
var xp_dolu: TextureRect
var xp_yazi: Label
var nz_k: Control
var nz_lv := 1
var ipucu: Label
var ipucu_t := 0.0
var duyuru: Label
var duyuru_alt: Label
var duyuru_kutu: PanelContainer
var duyuru_t := 0.0
var _yazilar: Array = []   # [Label, x, y, z, t]
var cam: Camera3D
var _isimler: Array = []   # yerdeki eşyaların küçük ad yazıları (web: pickLabels)


static func yazi_tipi(kalinlik: int) -> FontVariation:
	var f := FontVariation.new()
	f.base_font = RUBIK
	f.fallbacks = [SIMGE]
	f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): kalinlik}
	return f


static func piksel_tipi() -> FontVariation:
	var f := FontVariation.new()
	f.base_font = MZPIX
	f.fallbacks = [yazi_tipi(900), SIMGE]
	return f


func etiket(boy: int, kalinlik := 800, renk := YAZI_RENK, golge := true) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", yazi_tipi(kalinlik))
	l.add_theme_font_size_override("font_size", boy)
	l.add_theme_color_override("font_color", renk)
	if golge:
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
		l.add_theme_constant_override("shadow_offset_x", 0)
		l.add_theme_constant_override("shadow_offset_y", 1)
		l.add_theme_constant_override("shadow_outline_size", 3)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


class BarCiz extends Control:
	var oran := 1.0
	var renk := Color.WHITE
	func _draw() -> void:
		var w := size.x
		draw_rect(Rect2(0, 0, w, 8), Color("#14110d"))
		var iw := (w - 4) * clampf(oran, 0, 1)
		if iw > 0:
			draw_rect(Rect2(2, 2, iw, 4), renk)
			draw_rect(Rect2(2, 2, iw, 1), Color(1, 1, 1, 0.3))
		var x := 2.0 + 4.0
		while x < w - 2:
			draw_rect(Rect2(x, 2, 1, 4), Color(0.078, 0.067, 0.051, 0.8))
			x += 5.0


func _ready() -> void:
	kok = Control.new()
	kok.set_anchors_preset(Control.PRESET_FULL_RECT)
	kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kok)
	_stat_seridi()
	_xp_cubugu()
	ipucu = etiket(12, 600)
	ipucu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ipucu.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ipucu.anchor_left = 0.1
	ipucu.anchor_right = 0.9
	ipucu.anchor_top = 1
	ipucu.anchor_bottom = 1
	ipucu.offset_top = -262 - 40   # joystick ve vuruş düğmesinin üstünde
	ipucu.offset_bottom = -262
	ipucu.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	ipucu.add_theme_constant_override("shadow_outline_size", 6)
	kok.add_child(ipucu)
	_duyuru_kur()


func _stat_seridi() -> void:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(32 / 255.0, 28 / 255.0, 22 / 255.0, 0.7)
	sb.border_color = Color(120 / 255.0, 108 / 255.0, 84 / 255.0, 0.55)
	sb.set_border_width_all(2)
	sb.expand_margin_left = 2
	sb.expand_margin_right = 2
	sb.expand_margin_top = 2
	sb.expand_margin_bottom = 2
	sb.shadow_color = Color("#14110d")
	sb.shadow_size = 2
	sb.content_margin_left = 9
	sb.content_margin_right = 9
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	p.add_theme_stylebox_override("panel", sb)
	p.anchor_left = 0
	p.anchor_right = 1
	p.anchor_top = 1
	p.anchor_bottom = 1
	p.offset_left = 8
	p.offset_right = -8
	p.offset_top = -4 - 24
	p.offset_bottom = -4
	p.modulate.a = 0.85
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(p)
	var gx := Button.new()
	gx.text = "×"
	gx.focus_mode = Control.FOCUS_NONE
	gx.flat = true
	gx.add_theme_font_size_override("font_size", 14)
	gx.add_theme_color_override("font_color", Color("#f5dfae"))
	gx.anchor_left = 1.0
	gx.anchor_right = 1.0
	gx.anchor_top = 1.0
	gx.anchor_bottom = 1.0
	gx.offset_left = -34
	gx.offset_right = -8
	gx.offset_top = -48
	gx.offset_bottom = -26
	kok.add_child(gx)
	var kalp := Button.new()
	kalp.text = "♥"
	kalp.focus_mode = Control.FOCUS_NONE
	kalp.add_theme_font_size_override("font_size", 13)
	kalp.add_theme_color_override("font_color", Color("#e0483a"))
	var ks := UI_KUTU.kutu(Color(0.12, 0.1, 0.07, 0.85), Color("#786c54"), 2)
	for n in ["normal", "hover", "pressed", "focus"]:
		kalp.add_theme_stylebox_override(n, ks)
	kalp.anchor_top = 1.0
	kalp.anchor_bottom = 1.0
	kalp.offset_left = 8
	kalp.offset_right = 36
	kalp.offset_top = -32
	kalp.offset_bottom = -6
	kalp.visible = false
	kok.add_child(kalp)
	gx.pressed.connect(func() -> void:
		p.visible = false
		gx.visible = false
		kalp.visible = true)
	kalp.pressed.connect(func() -> void:
		p.visible = true
		gx.visible = true
		kalp.visible = false)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 9)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(h)
	for s in [["can", "#e0483a"], ["enerji", "#e8d34a"], ["aclik", "#d98a3a"], ["susuzluk", "#4c9ad8"]]:
		var st := HBoxContainer.new()
		st.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		st.add_theme_constant_override("separation", 4)
		st.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(st)
		var ic := TextureRect.new()
		ic.texture = load("res://varliklar/arayuz/st_%s.png" % s[0])
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.custom_minimum_size = Vector2(14, 14)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		st.add_child(ic)
		var b := BarCiz.new()
		b.renk = Color(s[1])
		b.custom_minimum_size = Vector2(10, 8)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		st.add_child(b)
		stat_bar[s[0]] = b
		var v := Label.new()
		v.add_theme_font_override("font", piksel_tipi())
		v.add_theme_font_size_override("font_size", 9)
		v.add_theme_color_override("font_color", YAZI_RENK)
		v.add_theme_color_override("font_shadow_color", Color("#14110d"))
		v.add_theme_constant_override("shadow_offset_y", 1)
		v.custom_minimum_size = Vector2(18, 0)
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		st.add_child(v)
		stat_yazi[s[0]] = v


func _xp_cubugu() -> void:
	var arka := ColorRect.new()
	arka.color = Color(10 / 255.0, 9 / 255.0, 8 / 255.0, 0.6)
	arka.anchor_right = 1
	arka.offset_bottom = 4
	arka.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(arka)
	var g := Gradient.new()
	g.set_color(0, Color("#d07a2c"))
	g.set_color(1, Color("#f0b04a"))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 64
	gt.height = 1
	xp_dolu = TextureRect.new()
	xp_dolu.texture = gt
	xp_dolu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	xp_dolu.stretch_mode = TextureRect.STRETCH_SCALE
	xp_dolu.size = Vector2(0, 4)
	xp_dolu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(xp_dolu)
	xp_yazi = Label.new()
	xp_yazi.add_theme_font_override("font", piksel_tipi())
	xp_yazi.add_theme_font_size_override("font_size", 11)
	xp_yazi.add_theme_color_override("font_color", Color("#f0b04a"))
	xp_yazi.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	xp_yazi.add_theme_constant_override("shadow_offset_y", 1)
	xp_yazi.position = Vector2(10, 8)
	xp_yazi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(xp_yazi)
	nz_k = Control.new()
	nz_k.position = Vector2(10, 28)
	nz_k.size = Vector2(32, 22)
	nz_k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nz_k.draw.connect(func() -> void:
		nz_k.draw_rect(Rect2(0, 0, 32, 22), Color(0.125, 0.11, 0.085, 0.75))
		var ren := [Color("#6e9a3a"), Color("#c8c83a"), Color("#d98a2b"), Color("#e0483a")]
		for i in 4:
			var h := 4.0 + i * 3.0
			nz_k.draw_rect(Rect2(4 + i * 6, 18 - h, 4, h), ren[i] if i < nz_lv else Color("#3a3328")))
	nz_k.visible = false
	kok.add_child(nz_k)


func gurultu(sn: float) -> void:
	var lv := 1 if sn < 4.0 else (2 if sn < 7.0 else (3 if sn < 11.0 else 4))
	if lv != nz_lv and nz_k != null:
		nz_lv = lv
		nz_k.queue_redraw()


func _duyuru_kur() -> void:
	duyuru_kutu = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#e6d6ae")
	sb.set_border_width_all(3)
	sb.border_color = Color("#4a2f18")
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	duyuru_kutu.add_theme_stylebox_override("panel", sb)
	duyuru_kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	duyuru_kutu.modulate.a = 0
	kok.add_child(duyuru_kutu)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	duyuru_kutu.add_child(v)
	var ink := Color("#2a221a")
	duyuru = etiket(12, 900, ink, false)
	duyuru.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(duyuru)
	duyuru_alt = etiket(10, 600, ink, false)
	duyuru_alt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	duyuru_alt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(duyuru_alt)


static func isim_tipi() -> FontVariation:
	var mono := SystemFont.new()
	mono.font_names = PackedStringArray(["monospace"])
	mono.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	var f := FontVariation.new()
	f.base_font = MZPIX
	f.fallbacks = [mono, SIMGE]
	return f


## yakındaki en fazla 4 eşyanın adını yerde gösterir: [[ad, Vector3], ...]
var engel_kutu: Control


func isimler(liste: Array) -> void:
	while _isimler.size() < liste.size():
		var l := Label.new()
		l.add_theme_font_override("font", isim_tipi())
		l.add_theme_font_override("font", yazi_tipi(700))
		l.add_theme_font_size_override("font_size", 11)
		l.add_theme_color_override("font_color", Color("#f4ead0"))
		l.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.04, 0.9))
		l.add_theme_constant_override("outline_size", 4)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kok.add_child(l)
		_isimler.append(l)
	for i in _isimler.size():
		var l: Label = _isimler[i]
		if i >= liste.size() or cam == null:
			l.visible = false
			continue
		l.visible = true
		l.text = liste[i][0]
		l.reset_size()
		var sp := cam.unproject_position(liste[i][1])
		l.position = sp - Vector2(l.size.x / 2, l.size.y)
		for j in i:   # adlar üst üste binmesin
			var e: Label = _isimler[j]
			if e.visible and Rect2(e.position, e.size).intersects(Rect2(l.position, l.size)):
				l.position.y = e.position.y - l.size.y + 2.0
		if engel_kutu != null and engel_kutu.is_visible_in_tree() and engel_kutu.get_global_rect().grow(2.0).intersects(Rect2(l.position, l.size)):
			l.visible = false   # görev kutusunun altına girmesin


# ---------- dışarıdan çağrılanlar ----------
func statlar(can: float, can_max: float, enerji: float, aclik: float, su: float) -> void:
	stat_bar.can.oran = can / can_max
	stat_bar.enerji.oran = enerji / 100.0
	stat_bar.aclik.oran = aclik / 100.0
	stat_bar.susuzluk.oran = su / 100.0
	for b in stat_bar.values():
		b.queue_redraw()
	stat_yazi.can.text = str(ceili(can))
	stat_yazi.enerji.text = ""
	stat_yazi.aclik.text = str(ceili(aclik))
	stat_yazi.susuzluk.text = str(ceili(su))
	for k in ["aclik", "susuzluk"]:
		var v: float = aclik if k == "aclik" else su
		stat_yazi[k].add_theme_color_override("font_color", Color("#ff6a52") if v <= 25 else (Color("#f5cd46") if v <= 50 else YAZI_RENK))


func seviye(lvl: int, xp: int, gereken: int) -> void:
	var w := get_viewport().get_visible_rect().size.x
	xp_dolu.size = Vector2(w * float(xp) / gereken, 4)
	xp_yazi.text = "SV %d · %d/%d XP" % [lvl, xp, gereken]


func ipucu_goster(s: String) -> void:
	ipucu.text = s
	ipucu_t = 3.5


func duyur(baslik: String, alt := "", sure := 2.8) -> void:
	duyuru.text = baslik
	duyuru_alt.text = alt
	duyuru_alt.visible = alt != ""
	duyuru_t = sure


func yukselen(x: float, z: float, yazi: String, renk: Color, y := 1.6) -> void:
	var l := etiket(15, 800, renk, false)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.text = yazi
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kok.add_child(l)
	_yazilar.append([l, x, y, z, 0.0])


func _process(dt: float) -> void:
	if engel_kutu != null:   # duyuru açıkken görev kutusu altına karışmasın
		engel_kutu.modulate.a = move_toward(engel_kutu.modulate.a, 0.0 if duyuru_t > 0.0 else 0.85, dt * 5.0)
	if ipucu_t > 0:
		ipucu_t -= dt
		if ipucu_t <= 0:
			ipucu.text = ""
	if duyuru_t > 0:
		duyuru_t -= dt
		var w := get_viewport().get_visible_rect().size.x
		duyuru_alt.custom_minimum_size.x = minf(w * 0.64 - 20, maxf(140, duyuru_alt.text.length() * 4.6))
		duyuru_kutu.reset_size()
		duyuru_kutu.position = Vector2((w - duyuru_kutu.size.x) / 2, 192)
		duyuru_kutu.modulate.a = 0.92 * minf(1.0, duyuru_t / 0.35)
	else:
		duyuru_kutu.modulate.a = 0
	for i in range(_yazilar.size() - 1, -1, -1):
		var f: Array = _yazilar[i]
		f[4] += dt
		var l: Label = f[0]
		if f[4] >= 1.3 or cam == null:
			l.queue_free()
			_yazilar.remove_at(i)
			continue
		var p := Vector3(f[1], f[2] + f[4] * 0.9, f[3])
		var sp := cam.unproject_position(p)
		l.reset_size()
		l.position = sp - Vector2(l.size.x / 2, l.size.y * 0.8)
		l.modulate.a = 1.0 - f[4] / 1.3
