extends CanvasLayer
## Oyun içi duraklatma menüsü (web: #pauseM). Sağ üstteki düğmeyle açılır.

const UI := preload("res://kodlar/ui.gd")

var oyun: Node
var kutu: Control
var ana: Control
var ayar_p: Control
var kayit_p: Control


func _init() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS


func kur(o: Node) -> void:
	oyun = o
	var d := TextureButton.new()
	d.texture_normal = load("res://varliklar/arayuz/hud/menu.png")
	d.ignore_texture_size = true
	d.stretch_mode = TextureButton.STRETCH_SCALE
	d.focus_mode = Control.FOCUS_NONE
	d.anchor_left = 1.0
	d.anchor_right = 1.0
	d.offset_left = -146
	d.offset_right = -100
	d.offset_top = 4
	d.offset_bottom = 46
	d.pressed.connect(ac)
	add_child(d)

	UI.ahsap = true
	kutu = ColorRect.new()
	(kutu as ColorRect).color = Color(0.07, 0.047, 0.024, 0.8)
	kutu.set_anchors_preset(Control.PRESET_FULL_RECT)
	kutu.visible = false
	add_child(kutu)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.custom_minimum_size.x = 278
	var b := UI.etiket("Duraklatıldı", 24, UI.AH_YAZI, 900)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	var gk := GridContainer.new()      # yan ekranda iki sütun
	gk.add_theme_constant_override("h_separation", 10)
	gk.add_theme_constant_override("v_separation", 10)
	v.add_child(gk)
	var gkd := func() -> void: gk.columns = 2 if Oturum.yatay else 1
	Oturum.dondukce(gk, gkd)
	var dev := UI.dugme("Devam et", true)
	dev.pressed.connect(kapat)
	gk.add_child(dev)
	var sk := UI.dugme("Sıkıştım")
	sk.pressed.connect(func() -> void:
		if oyun.has_method("_serbest_yer"):
			oyun._serbest_yer()
		kapat())
	gk.add_child(sk)
	var gv := UI.dugme("Görevler")
	gv.pressed.connect(_gorevler)
	gk.add_child(gv)
	var ak := UI.dugme("Atlas’ın kayıtları")
	ak.pressed.connect(_kayitlar)
	gk.add_child(ak)
	var br := UI.dugme("Başarımlar")
	br.pressed.connect(func() -> void: _liste_paneli("Başarımlar", oyun.basarim_yon.liste_doldur))
	gk.add_child(br)
	var ay := UI.dugme("Ayarlar")
	ay.pressed.connect(func() -> void:
		ana.visible = false
		ayar_p.visible = true)
	gk.add_child(ay)
	# iPhone Safari tam ekranı desteklemiyor: orada düğme hiç çıkmasın
	if not (OS.has_feature("android") or OS.has_feature("ios")) and (not OS.has_feature("web") or bool(JavaScriptBridge.eval("!!(document.fullscreenEnabled || document.webkitFullscreenEnabled)", true))):
		var tam := UI.dugme("Tam ekran")
		tam.pressed.connect(func() -> void:
			Oturum.tam_ekran(DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN))
		gk.add_child(tam)
	var menu := UI.dugme("Menüye dön")
	menu.pressed.connect(func() -> void:
		get_tree().paused = false
		if get_parent().has_method("kaydet"):
			get_parent().kaydet()
		get_tree().change_scene_to_file("res://sahneler/menu.tscn"))
	gk.add_child(menu)
	for db in gk.get_children():
		db.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		db.custom_minimum_size.x = 278
	var ap := UI.panel()
	ap.add_child(v)
	ana = _ortala(ap)
	var p := UI.ayar_kutusu(func() -> void:
		ayar_p.visible = false
		ana.visible = true)
	p.custom_minimum_size.x = 320
	var kb := UI.dugme("Şimdi kaydet", true)
	kb.pressed.connect(func() -> void:
		if oyun.has_method("kaydet"):
			oyun.kaydet()
		kb.text = "Kaydedildi")
	var vb: Node = p.get_meta("v")
	vb.add_child(kb)
	vb.move_child(kb, max(0, vb.get_child_count() - 4))
	ayar_p = _ortala(p)
	ayar_p.visible = false
	UI.ahsap = false


func _ortala(c: Control) -> Control:
	var m := CenterContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_child(c)
	kutu.add_child(m)
	return m


func ac() -> void:
	if get_parent().has_method("kaydet"):
		get_parent().kaydet()
	get_tree().paused = true
	kutu.visible = true
	ana.visible = true
	ayar_p.visible = false


## Bilgisayarda Esc: açık paneli kapatır, hiçbiri yoksa menüyü açar
func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE):
		return
	if not kutu.visible:
		if not get_tree().paused:
			ac()
	elif ana.visible:
		kapat()
	else:
		ayar_p.visible = false
		if kayit_p != null and is_instance_valid(kayit_p):
			kayit_p.visible = false
		ana.visible = true
	get_viewport().set_input_as_handled()


func kapat() -> void:
	get_tree().paused = false
	kutu.visible = false


## Ahşap zeminli liste paneli: başlık + kaydırılan içerik + Geri
func _liste_paneli(baslik: String, doldur: Callable) -> void:
	if kayit_p != null:
		kayit_p.queue_free()
	UI.ahsap = true
	var p := UI.panel()
	p.custom_minimum_size.x = 344
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	var b := UI.etiket(baslik, 22, UI.AH_YAZI, 900)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var ic := VBoxContainer.new()
	ic.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ic.add_theme_constant_override("separation", 7)
	sc.add_child(ic)
	doldur.call(ic)
	var geri := UI.dugme("Geri")
	geri.pressed.connect(func() -> void:
		kayit_p.visible = false
		ana.visible = true)
	v.add_child(geri)
	UI.ahsap = false
	kayit_p = _ortala(p)
	ana.visible = false
	sc.custom_minimum_size.y = 60
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if is_instance_valid(sc):
		sc.custom_minimum_size.y = minf(470.0 if not Oturum.yatay else get_viewport().get_visible_rect().size.y - 150.0, ic.get_combined_minimum_size().y)


func _yazi(ata: Control, t: String, punto := 13, renk := UI.KREM, kalin := 600) -> void:
	var l := UI.etiket(t, punto, renk, kalin)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 280
	ata.add_child(l)


## Bütün bölgelerdeki açık görevler + bitenlerin sayısı
func _gorevler() -> void:
	_liste_paneli("Görevler", func(v: Control) -> void:
		var ana_g: Dictionary = oyun.ana_gorev()
		if not ana_g.is_empty():
			_yazi(v, "ANA GÖREV", 11, Color("#ffd94d"), 900)
			_yazi(v, str(ana_g.t), 15, UI.AH_YAZI, 800)
			_yazi(v, str(ana_g.h), 12)
		var bg: Dictionary = preload("res://kodlar/balik_gorev.gd").gorev(oyun)
		if not bg.is_empty():
			_yazi(v, "YAN GÖREV", 11, Color("#cfc09a"), 900)
			_yazi(v, str(bg.n) + ("  " + str(bg.ek) if str(bg.ek) != "" else ""), 15, UI.AH_YAZI, 800)
			_yazi(v, str(bg.h), 12)
		var ug: String = oyun.ug_yon.satir()
		if ug != "":
			_yazi(v, "ÜSTEN BİRİ", 11, Color("#cfc09a"), 900)
			_yazi(v, ug, 15, UI.AH_YAZI, 800)
		var biten := 0
		var acik := false
		for k in Oturum.BOLGELER:
			var bl: String = Oturum.BOLGELER[k][0]
			for dosya in ([bl, "hapis_k", "hapis_b"] if bl == "hapishane" else [bl]):
				var y := "res://veri/yeni/%s_npc.json" % dosya
				if dosya == "sessiz_vadi":
					y = "res://veri/npc.json"
				if not FileAccess.file_exists(y):
					continue
				for n in JSON.parse_string(FileAccess.get_file_as_string(y)):
					var gl = n.get("gor")
					if gl is Dictionary:
						gl = [gl]
					if not gl is Array:
						continue
					for i in gl.size():
						if not gl[i].has("n"):
							continue
						var qid: String = ("" if dosya == "sessiz_vadi" else dosya + ":") + str(n.id) + ("" if i == 0 else ".%d" % i)
						var d := int(oyun.gorev.get(qid, 0))
						if d == 2:
							biten += 1
						elif d == 1:
							if not acik:
								acik = true
								_yazi(v, "YAN GÖREVLER", 11, Color("#ffd94d"), 900)
							_yazi(v, "%s · %s" % [UI.ad_duz(str(n.ad)), gl[i].n], 14, UI.AH_YAZI, 800)
							_yazi(v, str(gl[i].h), 12)
		if not acik:
			_yazi(v, "Açık yan görev yok. Kamplardaki insanlarla konuş.", 12, Color("#c9bfa6"))
		_yazi(v, "Biten yan görev: %d" % biten, 12, Color("#a8d070"), 800))


## Dinlenmiş Atlas kayıtlarını yeniden oynat
func _kayitlar() -> void:
	_liste_paneli("Atlas’ın kayıtları", func(v: Control) -> void:
		var var_ := 0
		for n in range(1, 10):
			if oyun._bayrak.has("rec%d" % n):
				var_ += 1
				var d := UI.dugme("%d. kayıt" % n)
				d.pressed.connect(func() -> void:
					kayit_p.visible = false
					kutu.visible = false
					get_tree().paused = false
					oyun.rec_cal(n))
				v.add_child(d)
		if var_ == 0:
			_yazi(v, "Henüz kayıt dinlemedin.", 14, Color("#c9bfa6"), 700))
