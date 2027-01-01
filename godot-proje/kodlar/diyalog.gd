extends CanvasLayer
## Konuşma kutusu: tahta levha, konuşanın portresi, isim tahtası ve seçenek düğmeleri.

const HUD := preload("res://kodlar/hud.gd")
const UI := preload("res://kodlar/ui.gd")
const KARAKTER := preload("res://kodlar/karakter.gd")

var kutu: PanelContainer
var ad_l: Label
var metin_l: Label
var _sec_n := 1
var dugmeler: GridContainer
var yuz: Control
var _yt: Texture2D


func _init() -> void:
	layer = 40


func _ready() -> void:
	kutu = PanelContainer.new()
	kutu.anchor_left = 0.5
	kutu.anchor_right = 0.5
	kutu.anchor_top = 1.0
	kutu.anchor_bottom = 1.0
	kutu.offset_left = -190
	kutu.offset_right = 190
	kutu.grow_vertical = Control.GROW_DIRECTION_BEGIN
	kutu.offset_bottom = -244
	kutu.offset_top = -244
	kutu.visible = false
	add_child(kutu)
	Oturum.ekran_dondu.connect(_duzen)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	kutu.add_child(v)
	metin_l = Label.new()
	metin_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	metin_l.custom_minimum_size.x = 336
	metin_l.add_theme_font_override("font", HUD.yazi_tipi(600))
	metin_l.add_theme_font_size_override("font_size", 15)
	metin_l.add_theme_constant_override("line_spacing", 2)
	v.add_child(metin_l)
	dugmeler = GridContainer.new()
	dugmeler.add_theme_constant_override("h_separation", 8)
	dugmeler.add_theme_constant_override("v_separation", 6)
	v.add_child(dugmeler)
	# kutunun üst kenarına oturan portre ve isim tahtası
	yuz = Control.new()
	yuz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yuz.size = Vector2(100, 100)
	yuz.draw.connect(_yuz_ciz)
	yuz.visible = false
	add_child(yuz)
	ad_l = Label.new()
	ad_l.add_theme_font_override("font", HUD.yazi_tipi(900))
	ad_l.add_theme_font_size_override("font_size", 13)
	ad_l.add_theme_color_override("font_color", Color("#2a1608"))
	ad_l.add_theme_stylebox_override("normal", HUD.tahta_etiket())
	ad_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ad_l.visible = false
	add_child(ad_l)
	kutu.item_rect_changed.connect(_yerlestir)
	kutu.visibility_changed.connect(_yerlestir)
	_kagit(false)
	_duzen()


## Yan ekranda kutu alta oturur ve genişler
func _duzen() -> void:
	var y: bool = Oturum.yatay
	kutu.offset_left = -270 if y else -190
	kutu.offset_right = 270 if y else 190
	kutu.offset_bottom = -14 if y else -244
	kutu.offset_top = kutu.offset_bottom
	metin_l.custom_minimum_size.x = 490 if y else 336
	dugmeler.columns = 2 if y and _sec_n > 2 else 1


## Notlar, mektuplar ve kayıtlar kâğıtta; insanlar tahta kutuda konuşur
func _kagit(k: bool) -> void:
	if k:
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#e6d6ae")
		s.set_border_width_all(4)
		s.border_color = Color("#4a2f18")
		s.set_content_margin_all(16)
		s.content_margin_top = 22
		s.shadow_color = Color(0, 0, 0, 0.45)
		s.shadow_size = 3
		s.shadow_offset = Vector2(0, 4)
		kutu.add_theme_stylebox_override("panel", s)
	else:
		var s := UI.levha()
		s.content_margin_left = 20
		s.content_margin_right = 20
		s.content_margin_top = 24
		s.content_margin_bottom = 18
		kutu.add_theme_stylebox_override("panel", s)
	metin_l.add_theme_color_override("font_color", Color("#2a2418") if k else Color("#f4e6c8"))


func _yuz_ciz() -> void:
	yuz.draw_rect(Rect2(0, 0, 100, 100), Color("#1f1a17"))
	yuz.draw_rect(Rect2(2, 2, 96, 96), Color("#8d6b47"))
	yuz.draw_rect(Rect2(2, 2, 96, 2), Color("#b79468"))
	yuz.draw_rect(Rect2(4, 96, 94, 2), Color("#64462e"))
	yuz.draw_rect(Rect2(6, 6, 88, 88), Color("#1f1a17"))
	yuz.draw_rect(Rect2(8, 8, 84, 84), Color("#39464a"))
	yuz.draw_rect(Rect2(8, 50, 84, 42), Color("#2c3436"))
	if _yt != null:
		yuz.draw_texture_rect_region(_yt, Rect2(8, 8, 84, 84), Rect2(6, 6, 42, 42))


## Konuşanın portresi: bölgedeki kişilerden ya da oyuncunun kendisi
func _portre(ad: String) -> Texture2D:
	var f := ""
	var ata := get_parent()
	if ad in ["SEN", "Sen"] or ad == Oturum.ad.to_upper():
		f = "%s_%s" % [KARAKTER.meslek_dosya(Oturum.meslek_id()), "k" if Oturum.cins == "f" else "e"]
	elif ata != null and ata.get("npc_yon") != null:
		for n in ata.npc_yon.liste:
			if str(n.ad) == ad:
				f = str(n.get("yuz", ""))
	if f == "" and ata != null and ata.get("tesis_yon") != null:
		f = ata.tesis_yon.yuz(ad)
	if f == "" and ata != null and ata.get("kasaba_yon") != null:
		f = ata.kasaba_yon.yuz(ad)
	if f == "" and ata != null and ata.get("celik_yon") != null:
		f = ata.celik_yon.yuz(ad)
	if f == "" and ata != null and ata.get("final_yon") != null:
		f = ata.final_yon.yuz(ad)
	if f == "" and ad == "ATLAS":
		f = "npc_atlas_e"
	if f == "" and ad == "YAĞIZ":
		f = "murat_e"
	elif ad == "AZRA":
		f = "npc_elif_k"
	elif ad == "RASİM":
		f = "rasim_e"
	var yol := "res://varliklar/arayuz/yuz/%s.png" % f
	return load(yol) if f != "" and ResourceLoader.exists(yol) else null


func _yerlestir() -> void:
	yuz.visible = kutu.visible and _yt != null
	ad_l.visible = kutu.visible and ad_l.text != ""
	yuz.position = kutu.position + Vector2(14, -86)
	ad_l.reset_size()
	ad_l.position = kutu.position + Vector2(122 if _yt != null else 16, -17)


const TANIS := preload("res://kodlar/tanis.gd")
var _sonra := ""   # dizinin kalan satırları: kişi adını birazdan söyleyecek mi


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
	var tn: Array = TANIS.satir(ata, ad, metin, _sonra)
	_sonra = ""
	ad_l.text = tn[0]
	metin_l.text = tn[1]
	_yt = _portre(ad)
	_kagit(_yt == null and ("NOT" in ad or "MEKTUP" in ad or "KAYI" in ad or "GÜNLÜ" in ad))
	yuz.queue_redraw()
	for c in dugmeler.get_children():
		c.queue_free()
	var liste: Array = secenekler if secenekler.size() > 0 else [["Devam", devam]]
	_sec_n = liste.size()
	for s in liste:
		var b := Button.new()
		b.text = s[0]
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size.y = 40
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_override("font", HUD.yazi_tipi(800))
		b.add_theme_font_size_override("font_size", 14)
		for r in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(r, Color("#2a1608"))
		for n in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(n, HUD.tahta_etiket(n == "pressed"))
		var f: Callable = s[1]
		b.pressed.connect(func() -> void:
			if b.is_queued_for_deletion():      # eski konuşmanın düğmesi
				return
			kutu.visible = false
			_yerlestir()
			f.call())
		dugmeler.add_child(b)
	_duzen()
	_yerlestir.call_deferred()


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
	_sonra = " | ".join(PackedStringArray(satirlar.slice(i + 1).map(func(q): return str(q[1]))))
	soyle(a[0], a[1], [], func() -> void: dizi(satirlar, son, i + 1))
