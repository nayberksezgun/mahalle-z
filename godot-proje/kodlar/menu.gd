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
var _isim_son: int = -9999
var _kar: Node3D          # önizlemedeki karakter
var _kar_t := 0.0
var _mes_ad: Label
var _yetenek_b: Label
var _eksi_b: Label
var _meslek_yuz: Array = []


func _ready() -> void:
	Oturum.kayit_kilit = false
	Oturum.nobet = false
	if not Oturum.kayit_var():   # son oynanan yer silinmişse dolu olana geç
		for y in range(1, Oturum.YUVA + 1):
			if Oturum.kayit_var(y):
				Oturum.yuva = y
				break
	Ses.menu_muzik()
	get_tree().create_timer(1.5).timeout.connect(func() -> void: Oturum.ek_hazirla())
	if OS.has_feature("web"):
		# menü çizildi: yükleme ekranı artık yakınlaşıp açılabilir
		get_tree().create_timer(0.25).timeout.connect(func() -> void: JavaScriptBridge.eval("window.mzHazir && window.mzHazir()", true))
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_zemin()
	_ana_kur()
	_ayar_kur()
	_olustur_kur()
	_goster(ana)
	var args := OS.get_cmdline_user_args()
	if "--merkez" in args:
		_merkez_ac()
	for a in args:
		if a.begins_with("--meslek="):
			Oturum.meslek_i = int(a.substr(9))
		if a.begins_with("--cins="):
			Oturum.cins = a.substr(7)
	if "--yeni" in args:
		_goster(olustur)
	if "--onayla" in args:
		get_tree().create_timer(0.3).timeout.connect(_onayla)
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
	add_child(preload("res://kodlar/menu_sahne.gd").new())
	# web: linear-gradient(.88 üst, .28 %24, 0 %46, .88 alt)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.22, 0.42, 0.55, 1.0])
	g.colors = PackedColorArray([Color(0.024, 0.024, 0.02, 0.3), Color(0.024, 0.024, 0.02, 0.02), Color(0.03, 0.025, 0.02, 0.02), Color(0.03, 0.025, 0.02, 0.15), Color(0.03, 0.025, 0.02, 0.35)])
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
	UI.ahsap = true
	_ana_kur2()
	UI.ahsap = false


func _ana_kur2() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var logo := _logo(64)
	var sl := VBoxContainer.new()      # başlık ve telsiz; yan ekranda solda durur
	sl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.add_child(logo)
	var bosluk := Control.new()
	bosluk.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bosluk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# slogan: Z ile ilk tahta düğmenin tam ortasında telsiz satırı
	var tl := preload("res://kodlar/telsiz.gd").new()
	tl.set_anchors_preset(Control.PRESET_FULL_RECT)
	bosluk.add_child(tl)
	sl.add_child(bosluk)
	if Oturum.kayit_var():
		var dv := UI.dugme("Devam et", true)
		dv.pressed.connect(func() -> void:
			await _devam(dv))
		# kaldığın yer: gün, seviye, bölge
		var kd := Oturum.kayit_oku()
		dv.custom_minimum_size.y = 60
		for st in ["normal", "hover", "pressed", "focus"]:
			var sb: StyleBox = dv.get_theme_stylebox(st).duplicate()
			sb.content_margin_bottom = 24
			dv.add_theme_stylebox_override(st, sb)
		var al := UI.etiket("%d. gün · Sv %d · %s" % [int(kd.get("gun", 1)), int(kd.get("lvl", 1)), Oturum.bolge_baslik(str(kd.get("bolge", "sessiz_vadi")))], 12, Color("#ffe9b8"), 800)
		al.add_theme_color_override("font_outline_color", Color("#2a1608"))
		al.add_theme_constant_override("outline_size", 5)
		al.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		al.offset_top = -27
		al.offset_bottom = -11
		al.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		al.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dv.add_child(al)
		v.add_child(dv)
	var yeni := UI.dugme("Yeni oyun", not Oturum.kayit_var())
	yeni.pressed.connect(_yeni_oyun)
	v.add_child(yeni)
	var ky := UI.dugme("Kayıtlar")
	ky.pressed.connect(func() -> void: _kayitlar_ac())
	v.add_child(ky)
	var nb := UI.dugme("Nöbet")
	var nr: Dictionary = Oturum.ayar.get("nobet", {})
	if int(nr.get("d", 0)) > 0:
		nb.text = tr("Nöbet · en iyi %d. dalga") % int(nr.d)
	nb.pressed.connect(func() -> void: _nobet(nb))
	v.add_child(nb)
	var og := UI.dugme("Öğretici")
	og.pressed.connect(func() -> void:
		Oturum.ogretici = true
		Oturum.devam = false
		Oturum.giris = false
		Oturum.bolge_ad = "ogretici"
		await Oturum.perde_ac("Öğretici")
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
	var surum := UI.etiket("v0.2.260 · 2026-12-28", 11, Color("#f1e8d6"), 600)
	surum.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	surum.modulate = Color(1, 1, 1, 0.8)
	_golge(surum)
	Engine.set_meta("surum", surum.text)
	surum.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	surum.offset_top = -26
	surum.offset_bottom = -8
	surum.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(surum)
	var db := Button.new()      # dil: sağ altta
	db.text = "English" if int(Oturum.ayar.get("dil", 0)) == 0 else "Türkçe"
	db.focus_mode = Control.FOCUS_NONE
	db.add_theme_font_override("font", UI.HUD.yazi_tipi(800))
	db.add_theme_font_size_override("font_size", 12)
	for r in ["font_color", "font_hover_color", "font_pressed_color"]:
		db.add_theme_color_override(r, Color("#2a1608"))
	for n in ["normal", "hover", "pressed", "focus"]:
		db.add_theme_stylebox_override(n, UI.HUD.tahta_etiket(n == "pressed"))
	db.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	db.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	db.offset_left = -80
	db.offset_right = -8
	db.offset_top = -38
	db.offset_bottom = -8
	db.pressed.connect(func() -> void:
		Oturum.ayar["dil"] = 1 - int(Oturum.ayar.get("dil", 0))
		Oturum.kaydet()
		Oturum.dil_uygula()
		get_tree().reload_current_scene())
	db.set_meta("dil", true)
	var mc := MarginContainer.new()
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	var yan := BoxContainer.new()
	yan.add_theme_constant_override("separation", 10)
	yan.add_child(sl)
	yan.add_child(v)
	mc.add_child(yan)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dz := func() -> void:
		var y: bool = Oturum.yatay
		yan.vertical = not y
		mc.add_theme_constant_override("margin_left", 48)
		mc.add_theme_constant_override("margin_right", 48)
		mc.add_theme_constant_override("margin_top", 105 if not y else 26)
		mc.add_theme_constant_override("margin_bottom", 34)
		v.custom_minimum_size.x = 0.0 if not y else 320.0
		v.alignment = BoxContainer.ALIGNMENT_CENTER if y else BoxContainer.ALIGNMENT_BEGIN
	Oturum.dondukce(mc, dz)
	add_child(mc)
	mc.visibility_changed.connect(func() -> void: db.visible = mc.visible)
	add_child(db)
	ana = mc
	# açılışta tahtalar sırayla belirir
	var si := 0
	for c in v.get_children():
		if c is Button:
			c.modulate.a = 0.0
			var tw := c.create_tween()
			tw.tween_interval(0.35 + si * 0.12)
			tw.tween_property(c, "modulate:a", 1.0, 0.3)
			si += 1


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
			_admin_sor()


func _admin_sor() -> void:
	var sonuc := func(t: String) -> void:
		_bilgi.text = "Geliştirici paneli açıldı\n(oyunda sol üstteki ⚙)" if Oturum.admin_dene(t) else "Şifre yanlış"
	if Oturum.admin_acik:
		_bilgi.text = "Geliştirici paneli zaten açık\n(oyunda sol üstteki ⚙)"
	elif OS.has_feature("web"):
		var r = JavaScriptBridge.eval("window.prompt('Geliştirici şifresi')")
		if r != null:
			sonuc.call(str(r))
	else:
		var p := ConfirmationDialog.new()
		var e := LineEdit.new()
		e.secret = true
		p.title = "Geliştirici şifresi"
		p.add_child(e)
		p.confirmed.connect(func() -> void: sonuc.call(e.text))
		add_child(p)
		p.popup_centered(Vector2i(280, 110))


# ---------------- kayıt yerleri ----------------
var _yeni_yuva := 0


## Oyunu bitirmiş oyuncuya: baştan ya da ikinci tur (zor zombiler, başka yerlerde eşya, yanında bir eşya)
func _tur_sor() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 30
	add_child(cl)
	var ko := ColorRect.new()
	ko.color = Color(0, 0, 0, 0.66)
	ko.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(ko)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(c)
	var p := UI.tahta_panel()
	p.custom_minimum_size.x = 340
	c.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	var n := int(Oturum.ayar.get("bittiN", 1)) + 1
	var b := UI.etiket(tr("%d. Tur") % n, 22, UI.AH_YAZI, 900)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	var a := UI.etiket("Zombiler daha sert, eşyalar başka yerlerde. Eski hayatından bir şey yanında:", 13, Color("#c9bfa6"), 600)
	a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(a)
	for k in Oturum.TUR_ESYA:
		var kk: String = k
		var d := UI.dugme(str(Oturum.TUR_ESYA[k][0]), true, 44, 15)
		d.pressed.connect(func() -> void:
			Oturum.tur_n = n
			Oturum.tur_esya = kk
			cl.queue_free()
			_yeni_sec())
		v.add_child(d)
		var e := UI.etiket(str(Oturum.TUR_ESYA[k][1]), 11, Color("#b8ae94"), 600)
		e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(e)
	var no := UI.dugme("Normal yeni oyun", false, 42, 14)
	no.pressed.connect(func() -> void:
		cl.queue_free()
		_yeni_sec())
	v.add_child(no)
	var g := UI.dugme("Geri", false, 36, 13)
	g.pressed.connect(cl.queue_free)
	v.add_child(g)


func _yeni_oyun() -> void:
	Oturum.tur_n = 0
	Oturum.tur_esya = ""
	if int(Oturum.ayar.get("bittiN", 0)) > 0:
		_tur_sor()
	else:
		_yeni_sec()


func _yeni_sec() -> void:
	_yeni_yuva = Oturum.bos_yuva()
	if _yeni_yuva > 0:
		_merkez_ac()
		return
	var k := _kayitlar_ac("yeni")
	k.secildi.connect(func(y: int) -> void:
		_yeni_yuva = y
		_merkez_ac())


func _kayitlar_ac(kip := "") -> CanvasLayer:
	var k := preload("res://kodlar/kayitlar.gd").new()
	k.kip = kip
	k.oyna.connect(func(y: int) -> void:
		Oturum.yuva = y
		Oturum.kaydet()
		_devam(null))
	k.kapandi.connect(func() -> void:
		if kip == "":
			get_tree().change_scene_to_file("res://sahneler/menu.tscn"))   # silinen/yüklenen kayıtlar menüde görünsün
	add_child(k)
	return k


## Bitmeyen mod: meydan her seferinde değişir
func _nobet(d: Button) -> void:
	d.disabled = true
	var b: String = ["korkuteli", "panematikos", "fabrika"].pick_random()
	await Oturum.perde_ac("Nöbet")
	if not await Oturum.bolge_hazirla(b):
		Oturum.perde_kapat()
		d.disabled = false
		_bilgi.text = "Bölüm indirilemedi, internetini kontrol et."
		return
	Oturum.nobet = true
	Oturum.devam = false
	Oturum.giris = false
	Oturum.ogretici = false
	Oturum.tur_n = 0
	Oturum.bolge_ad = b
	get_tree().change_scene_to_file("res://sahneler/oyun.tscn")


func _devam(dv: Button) -> void:
	if not Oturum.kayit_profil():
		return
	var b: String = str(Oturum.kayit_oku().get("bolge", "sessiz_vadi"))
	if dv != null:
		dv.disabled = true
	await Oturum.perde_ac(Oturum.bolge_baslik(b))
	if not await Oturum.bolge_hazirla(b):      # ek paketi gerekiyorsa kendisi indirir
		Oturum.perde_kapat()
		if dv != null:
			dv.text = "İnternet koptu, tekrar dene"
			dv.disabled = false
		else:
			_bilgi.text = "İnternet koptu, tekrar dene"
		return
	Oturum.bolge_ad = b
	get_tree().change_scene_to_file("res://sahneler/oyun.tscn")


func _merkez_ac() -> void:
	var m := MERKEZ.new()
	add_child(m)
	m.bitti.connect(func() -> void: _goster(olustur))
	_goster(ana)
	ana.visible = false


# ---------------- ayarlar ----------------
func _ayar_kur() -> void:
	UI.ahsap = true
	_ayar_kur2()
	UI.ahsap = false


func _ayar_kur2() -> void:
	var p := UI.ayar_kutusu(func() -> void: _goster(ana))
	ayar_p = _merkez(p, 320)


# ---------------- yeni oyun: gizli personel dosyası (tam ekran sicil formu) ----------------
const KAGIT := Color("#d8ccb0")
const MUREKKEP := Color("#2a221a")
const KAGIT_KOYU := Color("#c4b794")
var _damga: Control
var _basildi := false


func _olustur_kur() -> void:
	var kok := Control.new()
	kok.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(kok)
	olustur = kok
	# tahta pano, üstüne iğnelenmiş kâğıt form
	var pano := Panel.new()
	pano.set_anchors_preset(Control.PRESET_FULL_RECT)
	pano.add_theme_stylebox_override("panel", UI.levha())
	kok.add_child(pano)
	var kg := Panel.new()
	kg.set_anchors_preset(Control.PRESET_FULL_RECT)
	kg.offset_left = 20
	kg.offset_right = -20
	kg.offset_top = 66
	kg.offset_bottom = -88
	kg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var kgs := UI.kutu(KAGIT, Color("#8f8160"), 2)
	kgs.shadow_color = Color(0, 0, 0, 0.45)
	kgs.shadow_size = 4
	kgs.shadow_offset = Vector2(2, 5)
	kg.add_theme_stylebox_override("panel", kgs)
	kg.draw.connect(func() -> void:   # köşelerde paslı raptiyeler
		for q in [Vector2(12, 12), Vector2(kg.size.x - 12, 12)]:
			kg.draw_circle(q + Vector2(1, 2), 5.0, Color(0, 0, 0, 0.3))
			kg.draw_circle(q, 5.0, Color("#7a2a1c"))
			kg.draw_circle(q - Vector2(1.5, 1.5), 1.8, Color("#c9705a")))
	kok.add_child(kg)

	var sc := ScrollContainer.new()
	sc.set_anchors_preset(Control.PRESET_FULL_RECT)
	sc.offset_left = 22
	sc.offset_right = -22
	sc.offset_top = 70
	sc.offset_bottom = -92
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	kok.add_child(sc)
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 16)
	m.add_theme_constant_override("margin_right", 16)
	m.add_theme_constant_override("margin_top", 14)
	m.add_theme_constant_override("margin_bottom", 24)
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)

	var geri := UI.dugme("← Geri", false, 38, 13)
	_tahta_dugme(geri, false)
	geri.position = Vector2(20, 18)
	geri.custom_minimum_size.x = 92
	geri.size = Vector2(92, 40)
	geri.pressed.connect(func() -> void: _goster(ana))
	kok.add_child(geri)

	# başlık: birim, form adı, dosya no, GİZLİ damgası
	var bh := Control.new()
	bh.custom_minimum_size = Vector2(0, 50)
	v.add_child(bh)
	var bs1 := _murekkep("HERMES BİRİMİ  ·  DOSYA NO: HR-4719", 10, 800)
	bs1.modulate.a = 0.72
	bh.add_child(bs1)
	var bas := _murekkep("PERSONEL SİCİL FORMU", 19, 900)
	bas.position.y = 15
	bh.add_child(bas)
	var giz := _murekkep("GİZLİ", 14, 900)
	giz.add_theme_color_override("font_color", Color("#a8301f"))
	giz.anchor_left = 1.0
	giz.anchor_right = 1.0
	giz.offset_left = -64
	giz.offset_top = 8
	giz.offset_bottom = 32
	giz.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	giz.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	giz.rotation = 0.10
	giz.modulate.a = 0.85
	var gs := UI.kutu(Color(0, 0, 0, 0), Color("#a8301f"), 2)
	giz.add_theme_stylebox_override("normal", gs)
	bh.add_child(giz)
	var cizgi := ColorRect.new()
	cizgi.color = MUREKKEP
	cizgi.anchor_right = 1.0
	cizgi.anchor_top = 1.0
	cizgi.anchor_bottom = 1.0
	cizgi.offset_top = -2
	bh.add_child(cizgi)

	# ataçlı fotoğraf (canlı 3B karakter) + form satırları
	var ust := HBoxContainer.new()
	ust.add_theme_constant_override("separation", 12)
	var ft := _onizleme_kur()
	ust.add_child(ft)
	var atac := Control.new()
	atac.mouse_filter = Control.MOUSE_FILTER_IGNORE
	atac.draw.connect(func() -> void:
		for q in [[Rect2(8, -10, 3, 30), "#6d7478"], [Rect2(8, -10, 15, 3), "#8b9296"], [Rect2(20, -10, 3, 36), "#6d7478"], [Rect2(12, 23, 11, 3), "#565c60"], [Rect2(12, -3, 3, 29), "#9aa1a5"]]:
			atac.draw_rect(q[0], Color(q[1])))
	ft.add_child(atac)
	var bil := VBoxContainer.new()
	bil.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bil.add_theme_constant_override("separation", 3)
	ust.add_child(bil)
	v.add_child(ust)

	bil.add_child(_form_ad("ADI"))
	_isim = LineEdit.new()
	_isim.text = ""
	_isim.placeholder_text = "Adını yaz"
	_isim.max_length = 16
	_isim.custom_minimum_size = Vector2(0, 40)
	_isim.add_theme_font_override("font", HUD.yazi_tipi(800))
	_isim.add_theme_font_size_override("font_size", 18)
	_isim.add_theme_color_override("font_color", MUREKKEP)
	_isim.add_theme_color_override("caret_color", MUREKKEP)
	_isim.add_theme_color_override("font_placeholder_color", Color(0.16, 0.13, 0.1, 0.45))
	var cs_n := StyleBoxFlat.new()
	cs_n.bg_color = Color(0.165, 0.133, 0.1, 0.07)
	cs_n.border_width_bottom = 2
	cs_n.border_color = MUREKKEP
	cs_n.content_margin_left = 6
	cs_n.content_margin_right = 4
	_isim.add_theme_stylebox_override("normal", cs_n)
	_isim.add_theme_stylebox_override("focus", cs_n)
	_isim.text_changed.connect(func(t: String) -> void: Oturum.ad = t)
	_isim.gui_input.connect(_isim_dokun)
	bil.add_child(_isim)
	bil.add_child(_form_ad("CİNSİYET", 6))
	var cs := HBoxContainer.new()
	cs.add_theme_constant_override("separation", 6)
	for c in [["m", "Erkek"], ["f", "Kadın"]]:
		var b := UI.dugme(c[1], false, 38, 13)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			if Oturum.cins != c[0]:
				Oturum.cins = c[0]
				_yenile())
		cs.add_child(b)
		_cins_dugmeleri.append([c[0], b])
	bil.add_child(cs)
	bil.add_child(_form_ad("KILIF MESLEK", 6))
	_mes_ad = _murekkep("", 17, 900)
	bil.add_child(_mes_ad)

	# meslek kartları: vesikalık + ad
	var izgara := GridContainer.new()
	izgara.columns = 3
	izgara.add_theme_constant_override("h_separation", 6)
	izgara.add_theme_constant_override("v_separation", 6)
	for i in Oturum.MESLEKLER.size():
		var j: Dictionary = Oturum.MESLEKLER[i]
		var b := UI.dugme("", false, 74, 11)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			if Oturum.meslek_i != i:
				Oturum.meslek_i = i
				_yenile())
		var yz := TextureRect.new()
		yz.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		yz.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		yz.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		yz.mouse_filter = Control.MOUSE_FILTER_IGNORE
		yz.set_anchors_preset(Control.PRESET_FULL_RECT)
		yz.offset_top = 3
		yz.offset_bottom = -21
		b.add_child(yz)
		var ad := UI.etiket(j.n, 11, MUREKKEP, 800)
		ad.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
		ad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ad.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ad.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		ad.offset_top = -20
		ad.offset_bottom = -4
		b.add_child(ad)
		izgara.add_child(b)
		_meslek_dugmeleri.append(b)
		_meslek_yuz.append([yz, ad])
	v.add_child(izgara)

	_hikaye = _murekkep("", 13, 600)
	_hikaye.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_hikaye)
	# artı ve eksi: yan yana iki kart
	var ik := HBoxContainer.new()
	ik.add_theme_constant_override("separation", 8)
	var ka := _yetenek_karti(true)
	_yetenek_b = ka[1]
	_yetenek = ka[2]
	ik.add_child(ka[0])
	var ke := _yetenek_karti(false)
	_eksi_b = ke[1]
	_eksi = ke[2]
	ik.add_child(ke[0])
	v.add_child(ik)

	UI.ahsap = true
	var basla := UI.dugme("Dosyayı onayla", true, 56, 17)
	UI.ahsap = false
	basla.anchor_top = 1.0
	basla.anchor_bottom = 1.0
	basla.anchor_right = 1.0
	basla.offset_left = 20
	basla.offset_right = -20
	basla.offset_top = -78
	basla.offset_bottom = -20
	basla.pressed.connect(_onayla)
	kok.add_child(basla)

	# ONAYLANDI mührü (çapraz, formun üstüne vurur)
	_damga = PanelContainer.new()
	_damga.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color(0.91, 0.86, 0.75, 0.12)
	ds.set_border_width_all(5)
	ds.border_color = Color("#c23b2a")
	ds.set_corner_radius_all(6)
	ds.content_margin_left = 16
	ds.content_margin_right = 16
	ds.content_margin_top = 8
	ds.content_margin_bottom = 8
	_damga.add_theme_stylebox_override("panel", ds)
	var dl := UI.etiket("ONAYLANDI", 42, Color("#c23b2a"), 900)
	dl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	_damga.add_child(dl)
	_damga.visible = false
	kok.add_child(_damga)
	_yenile()


func _murekkep(t: String, punto: int, kalin: int) -> Label:
	var l := UI.etiket(t, punto, MUREKKEP, kalin)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _form_ad(t: String, ust := 0) -> Control:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_top", ust)
	var l := _murekkep(t, 10, 800)
	l.modulate.a = 0.66
	m.add_child(l)
	return m


## Yeşil artı / kızıl eksi kartı: [kart, başlık, açıklama]
func _yetenek_karti(arti: bool) -> Array:
	var renk := Color("#4d6a1c") if arti else Color("#96301f")
	var kp := PanelContainer.new()
	kp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kp.custom_minimum_size = Vector2(10, 0)
	var sb := UI.kutu(Color(renk, 0.13), renk, 2)
	sb.content_margin_left = 0
	sb.content_margin_right = 0
	sb.content_margin_top = 0
	sb.content_margin_bottom = 9
	kp.add_theme_stylebox_override("panel", sb)
	var kv := VBoxContainer.new()
	kv.add_theme_constant_override("separation", 7)
	kp.add_child(kv)
	var bant := Control.new()
	bant.custom_minimum_size = Vector2(0, 26)
	bant.draw.connect(func() -> void:
		bant.draw_rect(Rect2(0, 0, bant.size.x, 26), renk)
		var ac := Color("#f3e7c8")
		bant.draw_rect(Rect2(8, 11, 12, 4), ac)
		if arti:
			bant.draw_rect(Rect2(12, 7, 4, 12), ac))
	var bl := UI.etiket("ARTISI" if arti else "EKSİSİ", 12, Color("#f3e7c8"), 900)
	bl.position = Vector2(27, 4)
	bant.add_child(bl)
	kv.add_child(bant)
	var mk := MarginContainer.new()
	mk.add_theme_constant_override("margin_left", 9)
	mk.add_theme_constant_override("margin_right", 7)
	kv.add_child(mk)
	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 3)
	mk.add_child(iv)
	var t := _murekkep("", 14, 900)
	t.add_theme_color_override("font_color", renk.darkened(0.22))
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	iv.add_child(t)
	var ac := _murekkep("", 12, 700)
	ac.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	iv.add_child(ac)
	return [kp, t, ac]


## Küçük açık tahta düğme; seçiliyken kızıla boyanır
static var _tk := {}


func _tahta_dugme(b: Button, secili: bool) -> void:
	for n in ["normal", "hover", "pressed", "focus"]:
		var k := 2 if secili else (1 if n == "pressed" else 0)
		if not _tk.has(k):
			var sb: StyleBoxTexture = HUD.tahta_etiket().duplicate()
			sb.content_margin_left = 5
			sb.content_margin_right = 5
			sb.modulate_color = [Color.WHITE, Color(0.75, 0.72, 0.7), Color(0.70, 0.34, 0.21)][k]
			_tk[k] = sb
		b.add_theme_stylebox_override(n, _tk[k])
	for n in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(n, Color("#fff1d0") if secili else Color("#2a1608"))
	b.focus_mode = Control.FOCUS_NONE


func _onayla() -> void:
	if _basildi:
		return
	if _isim.text.strip_edges() == "" and not _ad_iste():      # mühür adsız dosyaya vurulmaz
		return
	_basildi = true
	_damga.visible = true
	_damga.modulate.a = 0.0
	await get_tree().process_frame
	_damga.pivot_offset = _damga.size * 0.5
	_damga.rotation = deg_to_rad(-48.0)
	_damga.position = (olustur.size - _damga.size) * 0.5 + Vector2(10, -30)
	_damga.scale = Vector2(2.6, 2.6)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_damga, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_damga, "modulate:a", 0.95, 0.2)
	Oturum.titre(40)
	await get_tree().create_timer(1.15).timeout
	_basildi = false
	_basla()


func _renk_satiri(ad: String, renkler: Array, liste: Array, sec: Callable) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var l := UI.etiket(ad, 14, MUREKKEP, 800)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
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


## Telefonda (web) ekran klavyesi açılmıyor: dokununca tarayıcının kendi isim kutusunu aç
func _isim_dokun(e: InputEvent) -> void:
	if not OS.has_feature("web"):
		return
	var dokundu: bool = (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)
	if not dokundu:
		return
	get_viewport().set_input_as_handled()
	_isim.release_focus()
	var simdi := Time.get_ticks_msec()
	if simdi - _isim_son < 1500:
		return   # dokunma + taklit fare olayı iki kez gelir
	_isim_son = simdi
	_isim_sor()


func _isim_sor() -> void:
	var js := "window.prompt(%s, %s)" % [JSON.stringify(tr("Adın nedir?")), JSON.stringify(_isim.text)]
	var r = JavaScriptBridge.eval(js)
	_isim_son = Time.get_ticks_msec()
	if r == null:
		return
	var t := str(r).strip_edges().substr(0, 16)
	_isim.text = t
	Oturum.ad = t


func _onizleme_kur() -> Control:
	var kap := SubViewportContainer.new()
	kap.custom_minimum_size = Vector2(116, 158)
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
	cam.look_at_from_position(Vector3(0, 1.06, 1.16), Vector3(0, 0.99, 0))   # vesikalık: gövdeden yukarısı
	_onizleme = Node3D.new()
	vp.add_child(_onizleme)
	if "--kpng" in OS.get_cmdline_user_args():
		kap.stretch = false
		vp.size = Vector2i(600, 900)
		cam.look_at_from_position(Vector3(0, 0.95, 4.0), Vector3(0, 0.9, 0))
		get_tree().create_timer(2.0).timeout.connect(func() -> void:
			vp.get_texture().get_image().save_png("/tmp/karakter.png")
			get_tree().quit())
	var cerc := PanelContainer.new()
	cerc.add_theme_stylebox_override("panel", UI.kutu(Color("#6a5a3a"), MUREKKEP, 2))
	cerc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var arka := TextureRect.new()
	arka.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arka.texture = load("res://varliklar/arayuz/sicil_orman.jpg")
	arka.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	arka.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arka.modulate = Color(1.0, 1.0, 1.0)
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaderlar/sicil_hareket.gdshader")
	arka.material = sm
	cerc.add_child(arka)
	var km := ShaderMaterial.new()
	km.shader = load("res://shaderlar/sicil_karakter.gdshader")
	kap.material = km
	# telefon ekranı yoğun: 3 kat çözünürlükte çizip küçült, yoksa karakter bulanık görünür
	const KESKIN := 3.0
	var tutucu := Control.new()
	tutucu.custom_minimum_size = kap.custom_minimum_size
	tutucu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if kap.stretch:
		kap.custom_minimum_size = Vector2.ZERO
		kap.scale = Vector2.ONE / KESKIN
		tutucu.resized.connect(func() -> void:
			kap.size = tutucu.size * KESKIN)
	tutucu.add_child(kap)
	cerc.add_child(tutucu)
	var sis := ColorRect.new()
	sis.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sm2 := ShaderMaterial.new()
	sm2.shader = load("res://shaderlar/sicil_sis.gdshader")
	sis.material = sm2
	cerc.add_child(sis)
	return cerc


func _onizleme_ciz() -> void:
	if is_instance_valid(_kar):
		_kar.queue_free()
	var k := KARAKTER.new()
	_kar = k
	_onizleme.add_child(k)
	k.ten = Color(Oturum.CILTLER[Oturum.cilt_i])
	k.sac = Color(Oturum.SACLAR[Oturum.sac_i])
	k.kur(Oturum.cins, Oturum.meslek_id(), false, true)
	_kar_t = 0.0
	_kar_poz()


## Seçilince bir tur dönüp öne gelir, sonra hafif hafif sağa sola bakar
func _kar_poz() -> void:
	var u := clampf(_kar_t / 0.85, 0.0, 1.0)
	var d := 1.0 - pow(1.0 - u, 3.0)
	_kar.yaw = (d - 1.0) * TAU + sin(_kar_t * 0.9) * 0.5 * smoothstep(0.7, 2.0, _kar_t)
	_kar.poz()


func _yenile() -> void:
	var j: Dictionary = Oturum.meslek()
	for i in _meslek_dugmeleri.size():
		var b: Button = _meslek_dugmeleri[i]
		var sec := i == Oturum.meslek_i
		_tahta_dugme(b, sec)
	for c in _cins_dugmeleri:
		var sec: bool = c[0] == Oturum.cins
		_tahta_dugme(c[1], sec)
	for pair in [[_cilt_dugmeleri, Oturum.cilt_i], [_sac_dugmeleri, Oturum.sac_i]]:
		for i in pair[0].size():
			var d: Array = pair[0][i]
			var b: Button = d[1]
			var sb := UI.kutu(d[0], MUREKKEP if i == pair[1] else Color(0.165, 0.133, 0.1, 0.35), 4 if i == pair[1] else 2)
			for n in ["normal", "hover", "pressed", "focus"]:
				b.add_theme_stylebox_override(n, sb)
	_hikaye.text = j.story
	_yetenek_b.text = j.ab
	_yetenek.text = j.abd
	_eksi_b.text = j.eksi
	_eksi.text = j.eksid
	_mes_ad.text = str(j.n).replace("i", "İ").to_upper()
	for i in _meslek_yuz.size():
		_meslek_yuz[i][0].texture = load("res://varliklar/arayuz/yuz/%s_%s.png" % [KARAKTER.meslek_dosya(Oturum.MESLEKLER[i].id), "k" if Oturum.cins == "f" else "e"])
		_meslek_yuz[i][1].add_theme_color_override("font_color", Color("#fff1d0") if i == Oturum.meslek_i else Color("#2a1608"))
	_onizleme_ciz()


## Ad boşsa kutuyu işaretler, adı sorar; ad yazıldıysa true
func _ad_iste() -> bool:
	_isim.placeholder_text = "Önce adını yaz!"
	_isim.add_theme_color_override("font_placeholder_color", Color("#b3261e"))
	var tw := create_tween()
	for i in 3:
		tw.tween_property(_isim, "modulate", Color(1, 0.45, 0.4), 0.12)
		tw.tween_property(_isim, "modulate", Color.WHITE, 0.12)
	if OS.has_feature("web"):
		_isim_sor()
	else:
		_isim.grab_focus()
	return _isim.text.strip_edges() != ""


func _basla() -> void:
	if _isim.text.strip_edges() == "" and not _ad_iste():
		return
	Oturum.ad = _isim.text.strip_edges()
	Oturum.giris = true
	Oturum.devam = false
	Oturum.ogretici = false
	Oturum.bolge_ad = ""
	if _yeni_yuva <= 0:
		_yeni_yuva = maxi(1, Oturum.bos_yuva())
	Oturum.yuva = _yeni_yuva
	Oturum.kayit_sil()
	Oturum.kaydet()
	get_tree().change_scene_to_file("res://sahneler/oyun.tscn")


## Önizleme: sürükleme kapalı; karakter kendiliğinden hafifçe sağa sola döner (arkası görünmesin)
func _don_giris(e: InputEvent) -> void:
	if e is InputEventMouseMotion or e is InputEventScreenDrag:
		get_viewport().set_input_as_handled()


func _process(dt: float) -> void:
	if olustur.visible and is_instance_valid(_kar):
		_kar_t += minf(dt, 0.05)
		_kar_poz()


func _ekran_kaydet() -> void:
	var img := get_viewport().get_texture().get_image()
	var yol := "/tmp/menu.png"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("/") or a.contains(":"):
			yol = a
	img.save_png(yol)
	print("ekran kaydedildi: ", yol)
	get_tree().quit()
