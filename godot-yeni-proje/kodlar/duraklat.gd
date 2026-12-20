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
	var d := UI.dugme("", false, 36, 14)
	d.icon = load("res://varliklar/arayuz/menu_ik.png")
	d.expand_icon = true
	d.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.add_theme_constant_override("icon_max_width", 20)
	d.custom_minimum_size = Vector2(40, 36)
	d.anchor_left = 1.0
	d.anchor_right = 1.0
	d.offset_left = -50
	d.offset_right = -10
	d.offset_top = 38
	d.offset_bottom = 74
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
	var dev := UI.dugme("Devam et", true)
	dev.pressed.connect(kapat)
	v.add_child(dev)
	var sk := UI.dugme("Sıkıştım")
	sk.pressed.connect(func() -> void:
		if oyun.has_method("_serbest_yer"):
			oyun._serbest_yer()
		kapat())
	v.add_child(sk)
	var ak := UI.dugme("Atlas’ın kayıtları")
	ak.pressed.connect(_kayitlar)
	v.add_child(ak)
	var ay := UI.dugme("Ayarlar")
	ay.pressed.connect(func() -> void:
		ana.visible = false
		ayar_p.visible = true)
	v.add_child(ay)
	if not (OS.has_feature("android") or OS.has_feature("ios")):
		var tam := UI.dugme("Tam ekran")
		tam.pressed.connect(func() -> void:
			Oturum.tam_ekran(DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN))
		v.add_child(tam)
	var menu := UI.dugme("Menüye dön")
	menu.pressed.connect(func() -> void:
		get_tree().paused = false
		if get_parent().has_method("kaydet"):
			get_parent().kaydet()
		get_tree().change_scene_to_file("res://sahneler/menu.tscn"))
	v.add_child(menu)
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
	var vb: Node = p.get_child(p.get_child_count() - 1)
	vb.add_child(kb)
	vb.move_child(kb, max(0, vb.get_child_count() - 5))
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


func kapat() -> void:
	get_tree().paused = false
	kutu.visible = false


## Dinlenmiş Atlas kayıtlarını yeniden oynat
func _kayitlar() -> void:
	if kayit_p != null:
		kayit_p.queue_free()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.custom_minimum_size.x = 280
	var b := UI.etiket("Atlas kayıtları", 22, UI.KREM, 900)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	var var_ := 0
	for n in range(1, 10):
		if oyun._bayrak.has("rec%d" % n):
			var_ += 1
			var d := UI.dugme("%d. parsel kaydı" % n)
			d.pressed.connect(func() -> void:
				kayit_p.visible = false
				kutu.visible = false
				get_tree().paused = false
				oyun.rec_cal(n))
			v.add_child(d)
	if var_ == 0:
		var e := UI.etiket("Henüz kayıt dinlemedin.", 14, Color("#c9bfa6"), 700)
		e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(e)
	var geri := UI.dugme("Geri")
	geri.pressed.connect(func() -> void:
		kayit_p.visible = false
		ana.visible = true)
	v.add_child(geri)
	kayit_p = _ortala(v)
	ana.visible = false
