extends Control
## Ana menü, "Yeni oyun" (gizli personel dosyası) ve ayarlar. Web'deki #mainMenu ve #create ekranlarının karşılığı.

const UI := preload("res://kodlar/ui.gd")
const KARAKTER := preload("res://kodlar/karakter.gd")
const HUD := preload("res://kodlar/hud.gd")
const MERKEZ := preload("res://kodlar/merkez.gd")
const LOGO := preload("res://kodlar/menu_logo.gd")

var ana: Control
var ayar_p: Control
var olustur: Control
var _logo_t := 0.0
var _logo_n := 0
var _bilgi: Label
var _hikaye: Label
var _yetenek: Label
var _eksi: Label
var _onizleme: Node3D
var _meslek_dugmeleri: Array = []
var _cilt_dugmeleri: Array = []
var _sac_dugmeleri: Array = []
var _cins_dugmeleri: Array = []
var _isim: LineEdit
var _donus := 0.0


func _ready() -> void:
	Ses.menu_muzik()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_zemin()
	_ana_kur()
	_ayar_kur()
	_olustur_kur()
	_goster(ana)
	var args := OS.get_cmdline_user_args()
	if "--merkez" in args:
		_merkez_ac()
	if "--yeni" in args:
		_goster(olustur)
	if "--ayarlar" in args:
		_goster(ayar_p)
	if "--shot" in args:
		var bk := 0.8
		for a in args:
			if a.begins_with("--bekle="):
				bk = float(a.substr(8))
		get_tree().create_timer(bk).timeout.connect(_ekran_kaydet)


func _zemin() -> void:
	var z := ColorRect.new()
	z.color = Color("#0a0907")
	z.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(z)
	var v := 1 + randi() % 3
	var bg := TextureRect.new()
	bg.texture = load("res://varliklar/arayuz/menu_bg%d.jpg" % v)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	# web: canlı sahne (zombiler yürür) -> webden alınan döngü video
	var vp := VideoStreamPlayer.new()
	vp.stream = load("res://varliklar/arayuz/menu_bg%d.ogv" % v)
	vp.loop = true
	vp.expand = true
	vp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vs := get_viewport_rect().size
	var sc := maxf(vs.x / 390.0, vs.y / 844.0)
	vp.size = Vector2(390.0, 844.0) * sc
	vp.position = (vs - vp.size) * 0.5
	add_child(vp)
	vp.play()
	# web: linear-gradient(.88 üst, .28 %24, 0 %46, .88 alt)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.24, 0.46, 1.0])
	g.colors = PackedColorArray([Color(0.024, 0.024, 0.02, 0.88), Color(0.024, 0.024, 0.02, 0.28), Color(0.04, 0.035, 0.03, 0.0), Color(0.04, 0.035, 0.03, 0.88)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 4
	gt.height = 256
	var t := TextureRect.new()
	t.texture = gt
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)


func _goster(p: Control) -> void:
	for c in [ana, ayar_p, olustur]:
		c.visible = (c == p)


func _merkez(icerik: Control, genislik := 300.0) -> CenterContainer:
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	icerik.custom_minimum_size.x = genislik
	c.add_child(icerik)
	add_child(c)
	return c


# ---------------- ana menü ----------------
func _golge(l: Label) -> void:
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_constant_override("shadow_outline_size", 5)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("outline_size", 3)


func _ana_kur() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var logo := _logo(64)
	v.add_child(logo)
	var bs := Control.new()
	bs.custom_minimum_size = Vector2(0, 18)
	v.add_child(bs)
	var slogan := UI.etiket("Hayatta kal.\nKardeşini bul.\nSırları çöz.", 14, Color("#f1e8d6"), 600)
	slogan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	slogan.modulate = Color(1, 1, 1, 0.92)
	_golge(slogan)
	v.add_child(slogan)
	var surum := UI.etiket("v0.2.116 · 2026-12-14", 11, Color("#f1e8d6"), 600)
	surum.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	surum.modulate = Color(1, 1, 1, 0.8)
	_golge(surum)
	v.add_child(surum)
	var bosluk := Control.new()
	bosluk.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(bosluk)
	if Oturum.kayit_var():
		var dv := UI.dugme("Devam et", true)
		dv.pressed.connect(func() -> void:
			if Oturum.kayit_profil():
				var b: String = str(Oturum.kayit_oku().get("bolge", "sessiz_vadi"))
				dv.disabled = true
				dv.text = "Bölge yükleniyor…"
				if not await Oturum.bolge_hazirla(b):
					dv.text = "Bölge indirilemedi"
					dv.disabled = false
					return
				Oturum.bolge_ad = b
				get_tree().change_scene_to_file("res://sahneler/oyun.tscn"))
		v.add_child(dv)
	var yeni := UI.dugme("Yeni oyun", not Oturum.kayit_var())
	yeni.pressed.connect(_merkez_ac)
	v.add_child(yeni)
	var og := UI.dugme("Öğretici")
	og.pressed.connect(func() -> void:
		Oturum.ogretici = true
		Oturum.devam = false
		Oturum.giris = false
		Oturum.bolge_ad = "ogretici"
		get_tree().change_scene_to_file("res://sahneler/oyun.tscn"))
	v.add_child(og)
	var ay := UI.dugme("Ayarlar")
	ay.pressed.connect(func() -> void: _goster(ayar_p))
	v.add_child(ay)
	if not (OS.has_feature("android") or OS.has_feature("ios") or OS.has_feature("web")):
		var tam := UI.dugme("Tam ekran")
		tam.pressed.connect(func() -> void:
			Oturum.tam_ekran(DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN))
		v.add_child(tam)
	_bilgi = UI.etiket("", 12, Color("#c9bfa6"))
	_bilgi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_bilgi)
	var mc := MarginContainer.new()
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	mc.add_theme_constant_override("margin_left", 48)
	mc.add_theme_constant_override("margin_right", 48)
	mc.add_theme_constant_override("margin_top", 105)
	mc.add_theme_constant_override("margin_bottom", 78)
	v.alignment = BoxContainer.ALIGNMENT_BEGIN
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mc.add_child(v)
	add_child(mc)
	ana = mc


func _logo(_punto: int) -> Control:
	## Animasyonlu MAHALLE Z. Üstüne 5 kez hızlıca basınca geliştirici paneli açılır (web ile aynı).
	var k: Control = LOGO.new()
	k.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	k.gui_input.connect(_logo_dokun)
	return k


func _logo_dokun(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed:
		var t := Time.get_ticks_msec() / 1000.0
		_logo_n = _logo_n + 1 if t - _logo_t < 3.0 else 1
		_logo_t = t
		if _logo_n >= 5:
			_logo_n = 0
			Oturum.admin_acik = true
			Oturum.kaydet()
			_bilgi.text = "Geliştirici paneli açıldı\n(oyunda sol üstteki ⚙)"


func _merkez_ac() -> void:
	var m := MERKEZ.new()
	add_child(m)
	m.bitti.connect(func() -> void: _goster(olustur))
	_goster(ana)
	ana.visible = false


# ---------------- ayarlar ----------------
func _ayar_kur() -> void:
	var p := UI.ayar_kutusu(func() -> void: _goster(ana))
	ayar_p = _merkez(p, 320)


# ---------------- yeni oyun: gizli personel dosyası ----------------
func _olustur_kur() -> void:
	var kok := Control.new()
	kok.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(kok)
	olustur = kok
	var sc := ScrollContainer.new()
	sc.set_anchors_preset(Control.PRESET_FULL_RECT)
	sc.offset_top = 56
	sc.offset_bottom = -84
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	kok.add_child(sc)
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 18)
	m.add_theme_constant_override("margin_right", 18)
	m.add_theme_constant_override("margin_bottom", 24)
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)

	var geri := UI.dugme("← Geri", false, 38, 13)
	geri.position = Vector2(12, 12)
	geri.custom_minimum_size.x = 84
	geri.size = Vector2(84, 38)
	geri.pressed.connect(func() -> void: _goster(ana))
	kok.add_child(geri)

	var l := UI.etiket("Gizli personel dosyası. Adını, görünüşünü ve kılıf mesleğini kayda geç.", 14, Color("#d8cfb8"), 600)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)

	v.add_child(_onizleme_kur())

	_isim = LineEdit.new()
	_isim.text = Oturum.ad
	_isim.max_length = 16
	_isim.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_isim.custom_minimum_size = Vector2(0, 44)
	_isim.add_theme_font_override("font", HUD.yazi_tipi(800))
	_isim.add_theme_font_size_override("font_size", 16)
	_isim.add_theme_color_override("font_color", UI.KREM)
	_isim.add_theme_stylebox_override("normal", UI.kutu(Color("#1f1b15"), Color("#786c54"), 2))
	_isim.add_theme_stylebox_override("focus", UI.kutu(Color("#1f1b15"), UI.TURUNCU, 2))
	_isim.text_changed.connect(func(t: String) -> void: Oturum.ad = t)
	v.add_child(_isim)

	var cs := HBoxContainer.new()
	cs.add_theme_constant_override("separation", 6)
	for c in [["m", "Erkek"], ["f", "Kadın"]]:
		var b := UI.dugme(c[1], false, 40, 14)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			Oturum.cins = c[0]
			_yenile())
		cs.add_child(b)
		_cins_dugmeleri.append([c[0], b])
	v.add_child(cs)

	v.add_child(_renk_satiri("Ten", Oturum.CILTLER, _cilt_dugmeleri, func(i: int) -> void:
		Oturum.cilt_i = i
		_yenile()))
	v.add_child(_renk_satiri("Saç", Oturum.SACLAR, _sac_dugmeleri, func(i: int) -> void:
		Oturum.sac_i = i
		_yenile()))

	var izgara := GridContainer.new()
	izgara.columns = 3
	izgara.add_theme_constant_override("h_separation", 6)
	izgara.add_theme_constant_override("v_separation", 6)
	for i in Oturum.MESLEKLER.size():
		var j: Dictionary = Oturum.MESLEKLER[i]
		var b := UI.dugme(j.n, false, 46, 12)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			Oturum.meslek_i = i
			_yenile())
		izgara.add_child(b)
		_meslek_dugmeleri.append(b)
	v.add_child(izgara)

	var hp := UI.panel(Color(0.1, 0.09, 0.07, 0.9))
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 8)
	hp.add_child(hv)
	_hikaye = UI.etiket("", 13, Color("#d8cfb8"), 500)
	_hikaye.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hv.add_child(_hikaye)
	_yetenek = UI.etiket("", 13, Color("#9ad05a"), 700)
	_yetenek.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hv.add_child(_yetenek)
	_eksi = UI.etiket("", 13, Color("#e0786a"), 700)
	_eksi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hv.add_child(_eksi)
	v.add_child(hp)

	var alt := ColorRect.new()
	alt.color = Color(0.04, 0.04, 0.03, 0.92)
	alt.anchor_top = 1.0
	alt.anchor_bottom = 1.0
	alt.anchor_right = 1.0
	alt.offset_top = -84
	kok.add_child(alt)
	var basla := UI.dugme("Dosyayı onayla", true, 56, 17)
	basla.anchor_top = 1.0
	basla.anchor_bottom = 1.0
	basla.anchor_right = 1.0
	basla.offset_left = 18
	basla.offset_right = -18
	basla.offset_top = -70
	basla.offset_bottom = -14
	basla.pressed.connect(_basla)
	kok.add_child(basla)
	_yenile()


func _renk_satiri(ad: String, renkler: Array, liste: Array, sec: Callable) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var l := UI.etiket(ad, 14)
	l.custom_minimum_size.x = 46
	h.add_child(l)
	for i in renkler.size():
		var b := Button.new()
		b.custom_minimum_size = Vector2(38, 34)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void: sec.call(i))
		h.add_child(b)
		liste.append([Color(renkler[i]), b])
	return h


func _onizleme_kur() -> Control:
	var kap := SubViewportContainer.new()
	kap.custom_minimum_size = Vector2(0, 270)
	kap.stretch = true
	kap.mouse_filter = Control.MOUSE_FILTER_STOP
	kap.gui_input.connect(_don_giris)
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_2X
	kap.add_child(vp)
	var cam := Camera3D.new()
	cam.fov = 38
	cam.position = Vector3(0, 1.0, 3.6)
	vp.add_child(cam)
	cam.look_at_from_position(Vector3(0, 0.95, 3.2), Vector3(0, 0.8, 0))
	_onizleme = Node3D.new()
	vp.add_child(_onizleme)
	return kap


func _onizleme_ciz() -> void:
	for c in _onizleme.get_children():
		c.queue_free()
	var k := KARAKTER.new()
	_onizleme.add_child(k)
	k.ten = Color(Oturum.CILTLER[Oturum.cilt_i])
	k.sac = Color(Oturum.SACLAR[Oturum.sac_i])
	k.yaw = _donus
	k.kur(Oturum.cins, Oturum.meslek_id())
	k.poz()
	k.name = "k"


func _yenile() -> void:
	var j: Dictionary = Oturum.meslek()
	for i in _meslek_dugmeleri.size():
		var b: Button = _meslek_dugmeleri[i]
		var sec := i == Oturum.meslek_i
		UI.stil(b, Color(Oturum.MESLEKLER[i].ic) if sec else UI.KAHVE, Color.WHITE if sec else UI.KREM)
	for c in _cins_dugmeleri:
		var sec: bool = c[0] == Oturum.cins
		UI.stil(c[1], UI.TURUNCU if sec else UI.KAHVE, Color("#2a1a08") if sec else UI.KREM)
	for pair in [[_cilt_dugmeleri, Oturum.cilt_i], [_sac_dugmeleri, Oturum.sac_i]]:
		for i in pair[0].size():
			var d: Array = pair[0][i]
			var b: Button = d[1]
			var sb := UI.kutu(d[0], Color.WHITE if i == pair[1] else UI.KOYU, 3)
			for n in ["normal", "hover", "pressed", "focus"]:
				b.add_theme_stylebox_override(n, sb)
	_hikaye.text = j.story
	_yetenek.text = "%s\n%s" % [j.ab, j.abd]
	_eksi.text = "− %s\n%s" % [j.eksi, j.eksid]
	_onizleme_ciz()


func _basla() -> void:
	Oturum.ad = _isim.text.strip_edges() if _isim.text.strip_edges() != "" else "Hayatta Kalan"
	Oturum.giris = true
	Oturum.devam = false
	Oturum.ogretici = false
	Oturum.bolge_ad = ""
	Oturum.kayit_sil()
	Oturum.kaydet()
	get_tree().change_scene_to_file("res://sahneler/oyun.tscn")


## Önizleme: parmakla sürükleyince karakter döner (kendiliğinden dönmez)
func _don_giris(e: InputEvent) -> void:
	if e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		_donus += e.relative.x * 0.012
		if _onizleme and _onizleme.has_node("k"):
			var k: Node3D = _onizleme.get_node("k")
			k.yaw = _donus
			k.poz()
		get_viewport().set_input_as_handled()
	elif e is InputEventScreenDrag:
		get_viewport().set_input_as_handled()


func _process(_dt: float) -> void:
	if _onizleme and olustur.visible and _onizleme.has_node("k"):
		_onizleme.get_node("k").poz()  # nefes animasyonu


func _ekran_kaydet() -> void:
	var img := get_viewport().get_texture().get_image()
	var yol := "/tmp/menu.png"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("/") or a.contains(":"):
			yol = a
	img.save_png(yol)
	print("ekran kaydedildi: ", yol)
	get_tree().quit()
