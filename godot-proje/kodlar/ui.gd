extends RefCounted
## Menülerin ortak parçaları: piksel görünümlü düğmeler, açma/kapama, kaydırıcı.

const HUD := preload("res://kodlar/hud.gd")
const KOYU := Color("#14110d")
const KAHVE := Color("#3a3328")
const TURUNCU := Color("#d9822b")
const YESIL := Color("#6e9a3a")
const KREM := Color("#f1e8d6")


static func kutu(zemin: Color, kenar := KOYU, kalin := 3) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = zemin
	s.set_border_width_all(kalin)
	s.border_color = kenar
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s


static func stil(b: Button, zemin: Color, yazi: Color) -> void:
	b.add_theme_stylebox_override("normal", kutu(zemin))
	b.add_theme_stylebox_override("hover", kutu(zemin.lightened(0.08)))
	b.add_theme_stylebox_override("pressed", kutu(zemin.darkened(0.2)))
	b.add_theme_stylebox_override("focus", kutu(zemin))
	b.add_theme_color_override("font_color", yazi)
	b.add_theme_color_override("font_hover_color", yazi)
	b.add_theme_color_override("font_pressed_color", yazi)
	b.add_theme_font_override("font", HUD.yazi_tipi(800))
	b.focus_mode = Control.FOCUS_NONE


static func dugme(yazi: String, birincil := false, boy := 52, punto := 16) -> Button:
	var b := Button.new()
	b.text = yazi
	b.custom_minimum_size = Vector2(0, boy)
	b.add_theme_font_size_override("font_size", punto)
	stil(b, TURUNCU if birincil else KAHVE, Color("#2a1a08") if birincil else KREM)
	return b


static func etiket(yazi: String, punto := 14, renk := KREM, kalin := 700) -> Label:
	var l := Label.new()
	l.text = yazi
	l.add_theme_font_override("font", HUD.yazi_tipi(kalin))
	l.add_theme_font_size_override("font_size", punto)
	l.add_theme_color_override("font_color", renk)
	l.add_theme_color_override("font_shadow_color", KOYU)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l


static func ac_kapa(acik: bool, degisti: Callable) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.custom_minimum_size = Vector2(78, 34)
	b.add_theme_font_size_override("font_size", 12)
	b.set_pressed_no_signal(acik)
	var guncel := func(v: bool) -> void:
		b.text = "Açık" if v else "Kapalı"
		stil(b, YESIL if v else Color("#4a4234"), Color.WHITE if v else KREM)
	guncel.call(acik)
	b.toggled.connect(func(v: bool) -> void:
		guncel.call(v)
		degisti.call(v))
	return b


static func kaydirici(deger: float, degisti: Callable) -> HSlider:
	var s := HSlider.new()
	s.min_value = 0
	s.max_value = 100
	s.step = 1
	s.value = deger * 100.0
	s.custom_minimum_size = Vector2(120, 26)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ray := kutu(KOYU, Color("#2a251c"), 2)
	ray.content_margin_top = 6
	ray.content_margin_bottom = 6
	s.add_theme_stylebox_override("slider", ray)
	var dolu := kutu(TURUNCU.darkened(0.25), KOYU, 2)
	dolu.content_margin_top = 6
	dolu.content_margin_bottom = 6
	s.add_theme_stylebox_override("grabber_area", dolu)
	s.add_theme_stylebox_override("grabber_area_highlight", dolu)
	var tut := GradientTexture2D.new()
	var g := Gradient.new()
	g.set_color(0, TURUNCU)
	g.set_color(1, TURUNCU)
	tut.gradient = g
	tut.width = 12
	tut.height = 22
	s.add_theme_icon_override("grabber", tut)
	s.add_theme_icon_override("grabber_highlight", tut)
	s.value_changed.connect(func(v: float) -> void: degisti.call(v / 100.0))
	return s


static func satir(ad: String, kontrol: Control) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var l := etiket(ad, 14)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	h.add_child(kontrol)
	return h


static func panel(zemin := Color(0.125, 0.11, 0.085, 0.94)) -> PanelContainer:
	var p := PanelContainer.new()
	var s := kutu(zemin, Color("#786c54"), 2)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 14
	s.content_margin_bottom = 14
	s.shadow_color = KOYU
	s.shadow_size = 3
	p.add_theme_stylebox_override("panel", s)
	return p


static func ayar_kutusu(kapat: Callable) -> PanelContainer:
	## Ana menü ve duraklatma menüsünün ortak "Ayarlar" paneli.
	var p := panel()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	var a: Dictionary = Oturum.ayar
	var ses := func(anahtar: String) -> Callable:
		return func(x: Variant) -> void:
			Oturum.ayar[anahtar] = x
			Oturum.kaydet()
	v.add_child(satir("Müzik", ac_kapa(a.mus, ses.call("mus"))))
	v.add_child(satir("Müzik seviyesi", kaydirici(a.mvol, ses.call("mvol"))))
	v.add_child(satir("Efekt sesleri", ac_kapa(a.sfx, ses.call("sfx"))))
	v.add_child(satir("Ortam sesleri", ac_kapa(a.amb, ses.call("amb"))))
	v.add_child(satir("Ses seviyesi", kaydirici(a.ses, ses.call("ses"))))
	v.add_child(satir("Otomatik vuruş", ac_kapa(a.auto, ses.call("auto"))))
	v.add_child(satir("Sol el modu", ac_kapa(a.sol, ses.call("sol"))))
	var em := dugme("Emeği Geçenler")
	em.pressed.connect(func() -> void: emegi_gecenler(p))
	v.add_child(em)
	var dx := dugme("Kaydı dışa aktar")
	dx.pressed.connect(func() -> void: kayit_disa(dx))
	v.add_child(dx)
	var di := dugme("Kaydı içe aktar")
	di.pressed.connect(func() -> void: kayit_ice(p))
	v.add_child(di)
	var geri := dugme("Geri")
	geri.pressed.connect(kapat)
	v.add_child(geri)
	return p


## Kaydı panoya kopyala (+ web'de dosya olarak indir)
static func kayit_disa(d: Button) -> void:
	var f := FileAccess.open("user://kayit.json", FileAccess.READ)
	if f == null:
		d.text = "Kayıt yok"
		return
	var t := f.get_as_text()
	DisplayServer.clipboard_set(t)
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(t.to_utf8_buffer(), "mahalle-z-kayit.json", "application/json")
	d.text = "Kopyalandı / indirildi"


## Kayıt metnini yapıştırıp yükle
static func kayit_ice(kaynak: Node) -> void:
	var cl := CanvasLayer.new()
	cl.layer = 100
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	var zemin := ColorRect.new()
	zemin.color = Color(0.04, 0.04, 0.04, 0.95)
	zemin.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(zemin)
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 20
	vb.offset_right = -20
	vb.offset_top = 60
	vb.offset_bottom = -40
	vb.add_theme_constant_override("separation", 10)
	var b := etiket("Kaydı içe aktar", 20, KREM, 900)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(b)
	var h := etiket("Dışa aktardığın kayıt metnini aşağıya yapıştır.", 12, Color("#9a9078"), 600)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(h)
	var te := TextEdit.new()
	te.size_flags_vertical = Control.SIZE_EXPAND_FILL
	te.placeholder_text = "{ ... }"
	te.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	vb.add_child(te)
	var ok := dugme("Yükle", true)
	var kp := dugme("Vazgeç")
	vb.add_child(ok)
	vb.add_child(kp)
	cl.add_child(vb)
	kp.pressed.connect(cl.queue_free)
	ok.pressed.connect(func() -> void:
		var d = JSON.parse_string(te.text.strip_edges())
		if not (d is Dictionary) or d.is_empty():
			ok.text = "Geçersiz kayıt"
			return
		var f := FileAccess.open("user://kayit.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(d))
		f.close()
		var tr := kaynak.get_tree()
		tr.paused = false
		tr.change_scene_to_file("res://sahneler/menu.tscn"))
	kaynak.get_tree().root.add_child(cl)


static func emegi_gecenler(kaynak: Node) -> void:
	var cl := CanvasLayer.new()
	cl.layer = 100
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	var zemin := ColorRect.new()
	zemin.color = Color(0.04, 0.04, 0.04, 0.95)
	zemin.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(zemin)
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_CENTER)
	vb.custom_minimum_size = Vector2(320, 0)
	vb.grow_horizontal = Control.GROW_DIRECTION_BOTH
	vb.grow_vertical = Control.GROW_DIRECTION_BOTH
	vb.add_theme_constant_override("separation", 4)
	var satirlar := [["Emeği Geçenler", 22, 1], ["MAHALLE Z", 20, 1], ["", 6, 0], ["GELİŞTİRİCİ", 11, 2], ["Sezgun Creative", 14, 1], ["", 6, 0],
		["TASARIM", 11, 2], ["Yiğit Derdiyok", 14, 1], ["", 6, 0], ["KOD / YAZILIM", 11, 2], ["Claude (Anthropic) ile geliştirilmiştir", 14, 1], ["", 6, 0],
		["GAME TESTER", 11, 2], ["Tuba Sezgün\nSamet Duman\nMehmet Çam\nRüzgar Boyar\nYağız Alabaş", 14, 1], ["", 6, 0],
		["TEŞEKKÜRLER", 11, 2], ["Umut Efkan\nBilal Mermer\nTunahan & Furkan Aktı", 14, 1], ["", 6, 0],
		["ATIF", 11, 2], ["Oculus VR · Kenney.nl\nBurgaz adası haritası: © OpenStreetMap katkıcıları (ODbL)", 12, 1]]
	for r in satirlar:
		var l := etiket(str(r[0]), int(r[1]), KREM if int(r[2]) != 2 else Color("#9a9078"), 800 if int(r[2]) == 1 else 600)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(l)
	var kp := dugme("Kapat", true)
	kp.pressed.connect(cl.queue_free)
	vb.add_child(kp)
	cl.add_child(vb)
	kaynak.get_tree().root.add_child(cl)
