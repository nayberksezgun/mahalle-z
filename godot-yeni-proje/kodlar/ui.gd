extends RefCounted
## Menülerin ortak parçaları: piksel görünümlü düğmeler, açma/kapama, kaydırıcı.

const HUD := preload("res://kodlar/hud.gd")
const KOYU := Color("#14110d")
const KAHVE := Color("#3a3328")
const TURUNCU := Color("#d9822b")
const YESIL := Color("#6e9a3a")
const KREM := Color("#f1e8d6")
const AH_YAZI := Color("#f5dfae")
static var ahsap := false   # true iken kurulan menüler web'deki ahşap temayı kullanır


static func _nokta_ekle(b: Control) -> void:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		var y := c.size.y / 2.0
		c.draw_circle(Vector2(10, y), 2.5, Color("#1c1006"))
		c.draw_circle(Vector2(c.size.x - 10, y), 2.5, Color("#1c1006")))
	b.add_child(c)


## Çivili ahşap levha (çanta, üretim, ayarlar)
static func levha() -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load("res://varliklar/tahta_panel.png")
	sb.set_texture_margin_all(16)
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	sb.set_content_margin_all(18)
	return sb


static func ahsap_kutu(zemin: Color, parlak: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = zemin
	s.set_border_width_all(3)
	s.border_color = Color("#1c1006")
	s.border_blend = false
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	s.shadow_color = parlak
	s.shadow_size = 0
	return s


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


static func _tahta_kutu(ton: Color) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load("res://varliklar/tahta_dugme.png")
	sb.texture_margin_left = 22
	sb.texture_margin_right = 22
	sb.texture_margin_top = 16
	sb.texture_margin_bottom = 16
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 6
	sb.content_margin_bottom = 8
	sb.modulate_color = ton
	return sb


static func _ahsap_dugme(b: Button, birincil: bool) -> void:
	if ResourceLoader.exists("res://varliklar/tahta_dugme.png"):
		var t := Color(1.25, 1.0, 0.7) if birincil else Color(1, 1, 1)
		b.add_theme_stylebox_override("normal", _tahta_kutu(t))
		b.add_theme_stylebox_override("hover", _tahta_kutu(t.lightened(0.12)))
		b.add_theme_stylebox_override("pressed", _tahta_kutu(t.darkened(0.25)))
		b.add_theme_stylebox_override("focus", _tahta_kutu(t))
		# oyma yazı: koyu çukur renk + alt kenarda ince açık vurgu
		b.add_theme_stylebox_override("disabled", _tahta_kutu(Color(0.42, 0.38, 0.34, 0.85)))
		b.add_theme_color_override("font_disabled_color", Color("#1c120a"))
		for k in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(k, Color("#2a1608"))
		b.add_theme_color_override("font_color", Color("#170a03"))
		b.add_theme_color_override("font_hover_color", Color("#170a03"))
		b.add_theme_color_override("font_pressed_color", Color("#170a03"))
		b.add_theme_color_override("font_outline_color", Color(1.0, 0.88, 0.62, 0.75))
		b.add_theme_constant_override("outline_size", 4)
		b.add_theme_font_size_override("font_size", 20)
		b.add_theme_font_override("font", HUD.yazi_tipi(900))
		b.focus_mode = Control.FOCUS_NONE
		return
	var z := Color("#c8892c") if birincil else Color("#8a5e30")
	var y := Color("#2a1604") if birincil else Color("#fff1d0")
	b.add_theme_stylebox_override("normal", ahsap_kutu(z, z))
	b.add_theme_stylebox_override("hover", ahsap_kutu(z.lightened(0.08), z))
	b.add_theme_stylebox_override("pressed", ahsap_kutu(z.darkened(0.15), z))
	b.add_theme_stylebox_override("focus", ahsap_kutu(z, z))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(k, y)
	b.add_theme_color_override("font_shadow_color", Color("#1c1006") if not birincil else Color(1, 0.88, 0.63, 0.5))
	b.add_theme_constant_override("shadow_offset_y", 2)
	b.add_theme_font_override("font", HUD.yazi_tipi(800))
	b.focus_mode = Control.FOCUS_NONE
	_nokta_ekle(b)


static func dugme(yazi: String, birincil := false, boy := 52, punto := 16) -> Button:
	var b := Button.new()
	b.text = yazi
	b.custom_minimum_size = Vector2(0, boy)
	b.add_theme_font_size_override("font_size", punto)
	if ahsap:
		_ahsap_dugme(b, birincil)
		return b
	stil(b, TURUNCU if birincil else KAHVE, Color("#2a1a08") if birincil else KREM)
	return b


## Çivili tahta pano (panel) ve oyma yazılı tahta düğme: ahsap bayrağını açıp kapatmaya gerek kalmadan
static func tahta_panel() -> PanelContainer:
	var eski := ahsap
	ahsap = true
	var p := panel()
	ahsap = eski
	return p


static func tahta_dugme(yazi: String, birincil := false, boy := 50, punto := 18) -> Button:
	var eski := ahsap
	ahsap = true
	var b := dugme(yazi, birincil, boy)
	ahsap = eski
	b.add_theme_font_size_override("font_size", punto)
	return b


## Satır içindeki küçük düğme (Al, Koy, +1…)
static func kucuk(yazi: String, boy := 38, punto := 13, birincil := false) -> Button:
	var b := Button.new()
	b.text = yazi
	b.custom_minimum_size = Vector2(0, boy)
	b.add_theme_font_size_override("font_size", punto)
	var z := Color("#c9812c") if birincil else Color("#6b431e")
	stil(b, z, Color("#231204") if birincil else Color("#ffe6b8"))
	for q in [["normal", z], ["hover", z.lightened(0.08)], ["pressed", z.darkened(0.25)], ["focus", z], ["disabled", Color("#2f1e10")]]:
		var sb := kutu(q[1], Color("#1c1006"), 2)
		sb.border_width_bottom = 4 if q[0] != "pressed" else 2
		b.add_theme_stylebox_override(q[0], sb)
	b.add_theme_color_override("font_disabled_color", Color("#7a6248"))
	return b


## Koyu tahta satır: solda resim, ortada yazı; düğme çağıranca eklenir
static func esya_satiri(ikon: Texture2D, yazi: String, punto := 14) -> Array:
	var kt := PanelContainer.new()
	var sb := kutu(Color("#22140a"), Color("#7a4d22"), 2)
	sb.set_content_margin_all(5)
	kt.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	kt.add_child(h)
	var tr := TextureRect.new()
	tr.texture = ikon
	tr.custom_minimum_size = Vector2(36, 36)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	h.add_child(tr)
	var e := etiket(yazi, punto, KREM, 700)
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	e.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(e)
	return [kt, h]


static func cubuk(deger: float, en_cok: float, boy := 12) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.max_value = en_cok
	pb.value = deger
	pb.show_percentage = false
	pb.custom_minimum_size.y = boy
	var a := kutu(Color("#160c05"), Color("#1c1006"), 2)
	var d := kutu(Color("#d9822b"), Color("#1c1006"), 2)
	for s in [a, d]:
		s.set_content_margin_all(0)
	pb.add_theme_stylebox_override("background", a)
	pb.add_theme_stylebox_override("fill", d)
	return pb


static func etiket(yazi: String, punto := 14, renk := KREM, kalin := 700) -> Label:
	var l := Label.new()
	l.text = yazi
	l.add_theme_font_override("font", HUD.yazi_tipi(kalin))
	l.add_theme_font_size_override("font_size", punto)
	l.add_theme_color_override("font_color", renk)
	l.add_theme_color_override("font_shadow_color", KOYU)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l


static func ac_kapa(acik: bool, degisti: Callable, adlar := ["Kapalı", "Açık"]) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.custom_minimum_size = Vector2(78, 34)
	b.add_theme_font_size_override("font_size", 12)
	b.set_pressed_no_signal(acik)
	b.add_theme_font_override("font", HUD.yazi_tipi(800))
	var ah := ahsap
	var guncel := func(v: bool) -> void:
		b.text = adlar[1] if v else adlar[0]
		if ah:
			var z := YESIL if v else Color("#3a2610")
			var y := Color.WHITE if v else AH_YAZI
			b.add_theme_stylebox_override("normal", ahsap_kutu(z, z))
			b.add_theme_stylebox_override("hover", ahsap_kutu(z, z))
			b.add_theme_stylebox_override("pressed", ahsap_kutu(z.darkened(0.15), z))
			b.add_theme_stylebox_override("focus", ahsap_kutu(z, z))
			for k in ["font_color", "font_hover_color", "font_pressed_color"]:
				b.add_theme_color_override(k, y)
			return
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
	var ray := kutu(Color("#2a1a0a") if ahsap else KOYU, Color("#1c1006") if ahsap else Color("#2a251c"), 2)
	ray.content_margin_top = 7
	ray.content_margin_bottom = 7
	s.add_theme_stylebox_override("slider", ray)
	var dolu := kutu(TURUNCU.darkened(0.25), KOYU, 2)
	dolu.content_margin_top = 7
	dolu.content_margin_bottom = 7
	s.add_theme_stylebox_override("grabber_area", dolu)
	s.add_theme_stylebox_override("grabber_area_highlight", dolu)
	var tut := GradientTexture2D.new()
	var g := Gradient.new()
	g.set_color(0, TURUNCU)
	g.set_color(1, TURUNCU)
	if ahsap:
		g.set_color(0, Color("#c8892c"))
		g.set_color(1, Color("#c8892c"))
	tut.gradient = g
	tut.width = 12
	tut.height = 24
	s.add_theme_icon_override("grabber", tut)
	s.add_theme_icon_override("grabber_highlight", tut)
	s.value_changed.connect(func(v: float) -> void: degisti.call(v / 100.0))
	return s


## Kaydırıcı + yüzde yazısı
static func _seviye(deger: float, degisti: Callable) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.custom_minimum_size.y = 34
	var y := etiket("%%%d" % roundi(deger * 100.0), 13, AH_YAZI if ahsap else KREM, 800)
	y.custom_minimum_size.x = 44
	y.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var s := kaydirici(deger, func(x: float) -> void:
		y.text = "%%%d" % roundi(x * 100.0)
		degisti.call(x))
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	y.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(s)
	h.add_child(y)
	return h


## "YAŞLI HALİL" -> "Yaşlı Halil" (Türkçe küçük harf: I -> ı, İ -> i)
static func ad_duz(t: String) -> String:
	var r: PackedStringArray = []
	for k in t.split(" "):
		r.append(k.left(1) + k.substr(1).replace("I", "ı").replace("İ", "i").to_lower())
	return " ".join(r)


static func satir(ad: String, kontrol: Control) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	if ahsap:
		h.custom_minimum_size.y = 40
	var l := etiket(ad, 14, AH_YAZI if ahsap else KREM)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	h.add_child(kontrol)
	kontrol.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return h


static func panel(zemin := Color(0.125, 0.11, 0.085, 0.94)) -> PanelContainer:
	var p := PanelContainer.new()
	if ahsap:
		var w := levha()
		w.set_content_margin_all(21)
		p.add_theme_stylebox_override("panel", w)
		return p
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
	v.add_theme_constant_override("separation", 6 if ahsap else 8)
	# kısa ekranlarda (eski iPhone) taşmasın: içerik kaydırılabilir
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var dis := VBoxContainer.new()   # başlık, ✕ ve Geri hep görünür; yalnız ayarlar kayar
	dis.add_theme_constant_override("separation", 8)
	p.add_child(dis)
	var ub := HBoxContainer.new()
	var bosl := Control.new()
	bosl.custom_minimum_size.x = 42
	ub.add_child(bosl)
	var bs := etiket("Ayarlar", 24, AH_YAZI if ahsap else KREM, 900)
	bs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ub.add_child(bs)
	ub.add_child(carpi(kapat))
	dis.add_child(ub)
	dis.add_child(sc)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var vs := VBoxContainer.new()
	vs.add_theme_constant_override("separation", 6 if ahsap else 8)
	vs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vs.visible = false
	var v0 := VBoxContainer.new()
	v0.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v0.add_child(v)
	v0.add_child(vs)
	sc.add_child(v0)
	var sek := HBoxContainer.new()
	sek.add_theme_constant_override("separation", 8)
	var sb: Array = []
	for t in ["Oyun", "Ses"]:
		var b := Button.new()
		b.text = t
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size.y = 40
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sek.add_child(b)
		sb.append(b)
	var sec := func(k: int) -> void:
		v.visible = k == 0
		vs.visible = k == 1
		sc.scroll_vertical = 0
		for i in 2:
			stil(sb[i], TURUNCU if i == k else Color("#4a2f17"), Color("#2a1604") if i == k else AH_YAZI)
	for i in 2:
		sb[i].pressed.connect(func() -> void: sec.call(i))
	sec.call(0)
	dis.add_child(sek)
	dis.move_child(sek, 1)
	p.set_meta("v", v)
	var boyla := func() -> void:
		if sc.is_inside_tree():
			sc.custom_minimum_size = Vector2(maxf(v.get_combined_minimum_size().x, 250.0), minf(v0.get_combined_minimum_size().y, sc.get_viewport_rect().size.y - (254.0 if not Oturum.yatay else 218.0)))
	v0.minimum_size_changed.connect(boyla)
	sc.tree_entered.connect(boyla.call_deferred)
	var a: Dictionary = Oturum.ayar
	var ses := func(anahtar: String) -> Callable:
		return func(x: Variant) -> void:
			Oturum.ayar[anahtar] = x
			Oturum.kaydet()
	# ses ayrı sekmede: her sesin düğmesi ve kendi seviyesi
	for q in [["Müzik", "mus", "mvol", 0.7], ["Efektler", "sfx", "svol", 1.0], ["Ortam (rüzgâr, yağmur)", "amb", "avol", 1.0]]:
		vs.add_child(satir(q[0], ac_kapa(a.get(q[1], true), ses.call(q[1]))))
		vs.add_child(_seviye(float(a.get(q[2], q[3])), ses.call(q[2])))
	vs.add_child(etiket("Genel ses", 14, AH_YAZI if ahsap else KREM))
	vs.add_child(_seviye(float(a.ses), ses.call("ses")))
	v.add_child(satir("Dil", ac_kapa(int(a.get("dil", 0)) == 1, func(x: Variant) -> void:
		Oturum.ayar["dil"] = 1 if x else 0
		Oturum.kaydet()
		Oturum.dil_uygula(), ["Türkçe", "English"])))
	v.add_child(satir("Zorluk", ac_kapa(a.zor, ses.call("zor"), ["Normal", "Gerçekçi"])))
	var za := etiket("Gerçekçi: yaralar kanar, yük yavaşlatır, mermi azdır, açlık sertleşir.", 11, AH_YAZI if ahsap else KREM, 700)
	za.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	za.custom_minimum_size.x = 220
	v.add_child(za)
	v.add_child(satir("Yan çevirince", ac_kapa(int(a.get("ekran", 0)) != 1, func(x: Variant) -> void:
		Oturum.ayar["ekran"] = (0 if DisplayServer.is_touchscreen_available() else 2) if x else 1
		Oturum.kaydet()
		Oturum._pencere_oran(), ["Dikey kal", "Yatay oyna"])))
	v.add_child(satir("Otomatik vuruş", ac_kapa(a.auto, ses.call("auto"))))
	if Oturum.titrer_mi() or OS.has_feature("editor"):
		v.add_child(satir("Titreşim", ac_kapa(a.get("tit", true), func(x: Variant) -> void:
			Oturum.ayar["tit"] = x
			Oturum.kaydet()
			Oturum.titre(50))))
	v.add_child(satir("Sol el modu", ac_kapa(a.sol, ses.call("sol"))))
	v.add_child(satir("Düşük grafik (akıcı)", ac_kapa(a.dg, ses.call("dg"))))
	var em := dugme("Emeği Geçenler")
	em.pressed.connect(func() -> void: emegi_gecenler(p))
	v.add_child(em)
	var dx := dugme("Kaydı yedekle")
	dx.pressed.connect(func() -> void:
		var sn := p.get_tree().current_scene
		if sn != null and sn.has_method("kaydet"):   # oyundayken son hâli yedeklensin
			sn.kaydet()
		load("res://kodlar/kayitlar.gd").yedekle(dx, Oturum.yuva))
	v.add_child(dx)
	var hb := dugme("Hata bildir")
	hb.pressed.connect(func() -> void: hata_bildir(hb))
	v.add_child(hb)
	var geri := dugme("Geri", true)
	geri.pressed.connect(kapat)
	dis.add_child(geri)
	return p


## Panel köşesindeki kapatma düğmesi (✕ çizilir, yazı tipine bağlı değil)
static func carpi(f: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(42, 42)
	b.add_theme_stylebox_override("normal", kutu(Color("#7a2f1e"), Color("#2a1608"), 3))
	b.add_theme_stylebox_override("hover", kutu(Color("#8c3a26"), Color("#2a1608"), 3))
	b.add_theme_stylebox_override("pressed", kutu(Color("#57200f"), Color("#2a1608"), 3))
	b.draw.connect(func() -> void:
		var c := b.size * 0.5
		for i in range(-4, 5):
			for y in [i, -i]:
				b.draw_rect(Rect2(c + Vector2(i * 2.0 - 2.0, y * 2.0 - 2.0), Vector2(4, 4)), Color("#ffe9c4")))
	b.pressed.connect(f)
	return b


## Sürüm ve cihaz bilgisini kopyalanabilir metin olarak verir
static func hata_bildir(d: Button) -> void:
	var t := "Mahalle Z hata bildirimi\nSürüm: %s\nBölge: %s\n" % [str(Engine.get_meta("surum", "?")), str(Oturum.bolge_ad)]
	if OS.has_feature("web"):
		t += str(JavaScriptBridge.eval("'Cihaz: ' + navigator.userAgent + '\\nEkran: ' + screen.width + 'x' + screen.height + ' @' + devicePixelRatio + '\\nWebGL kaybi: ' + (localStorage.getItem('mz_ctx') || 0)", true))
		JavaScriptBridge.eval("window.prompt(%s, %s)" % [JSON.stringify(d.tr("Bu metni kopyalayıp bize gönderin, ne yaparken olduğunu da yazın:")), JSON.stringify(t.replace("\n", " | "))], true)
	else:
		DisplayServer.clipboard_set(t)
		d.text = "Kopyalandı"


static func emegi_gecenler(kaynak: Node) -> void:
	var cl := CanvasLayer.new()
	cl.layer = 100
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	var zemin := ColorRect.new()
	zemin.color = Color(0.04, 0.04, 0.04, 0.95)
	zemin.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(zemin)
	zemin.color = Color(0.07, 0.047, 0.024, 0.8)
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	for q in ["left", "right"]:
		m.add_theme_constant_override("margin_" + q, 14)
	for q in ["top", "bottom"]:
		m.add_theme_constant_override("margin_" + q, 40)
	cl.add_child(m)
	var pn := tahta_panel()
	pn.custom_minimum_size.x = 344
	pn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	m.add_child(pn)
	var dis := VBoxContainer.new()
	dis.add_theme_constant_override("separation", 10)
	pn.add_child(dis)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dis.add_child(sc)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 4)
	sc.add_child(vb)
	var satirlar := [["Emeği Geçenler", 22, 1], ["MAHALLE Z", 20, 1], ["", 6, 0], ["GELİŞTİRİCİ", 11, 2], ["Sezgun Creative", 14, 1], ["", 6, 0],
		["TASARIM", 11, 2], ["Yiğit Derdiyok", 14, 1], ["", 6, 0], ["KOD / YAZILIM", 11, 2], ["Claude (Anthropic) ile geliştirilmiştir", 14, 1], ["", 6, 0],
		["GAME TESTER", 11, 2], ["Tuba Sezgün\nSamet Duman\nMehmet Çam\nRüzgar Boyar\nYağız Alabaş", 14, 1], ["", 6, 0],
		["TEŞEKKÜRLER", 11, 2], ["Umut Efkan\nBilal Mermer\nTunahan & Furkan Aktı", 14, 1], ["", 6, 0],
		["ATIF", 11, 2], ["Oculus Audio Pack (Oculus VR, CC BY 4.0)\nKenney.nl (CC0)\nBurgaz adası haritası: © OpenStreetMap katkıcıları (ODbL)", 12, 1]]
	for r in satirlar:
		var l := etiket(str(r[0]), int(r[1]), (AH_YAZI if int(r[1]) >= 20 else KREM) if int(r[2]) != 2 else Color("#d9a55c"), 800 if int(r[2]) == 1 else 600)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(l)
	var kp := tahta_dugme("Kapat", true)
	kp.pressed.connect(cl.queue_free)
	dis.add_child(kp)
	kaynak.get_tree().root.add_child(cl)
