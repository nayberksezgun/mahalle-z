extends Control
## "Hermes-1" şifreli hat konuşması (web: merkezIntro). Yeni oyunda dosya ekranından önce gelir.

const HUD := preload("res://kodlar/hud.gd")

const SATIRLAR := [
	["sys", "> Bağlantı kuruluyor…"], ["sys", "> Hat doğrulandı. Kayıt: KAPALI."], ["", ""],
	["m", "HERMES-1: Ben Albay Ramo. Bu hat kayıtta değil."],
	["s", "SEN: Kardeşim kırk bir gündür o vadide. Bir ekip gönderin."],
	["m", "HERMES-1: Vadi haritadan silindi. Üstünden devletin tek bir uçağı bile geçmez."],
	["s", "SEN: O zaman ben giderim."],
	["m", "HERMES-1: Gidersen seni tanımam. Aracını kendin bulursun, silah da götürmezsin."],
	["m", "HERMES-1: Atlas, Ana Merkez’deki belgelerin peşindeydi. Onları bana getir, kardeşini çıkarmana göz yumarım."],
	["m", "HERMES-1: Sicilin bu gece siliniyor. Orada kim olacağını sen yaz."],
	["", ""], ["sys", "> Sicilini doğrulamak için dosyanı tamamla."], ["sys", "> [HAT KAPANDI!]"],
]
const RENK := {"sys": "#7a8a6a", "m": "#f4e6b4", "s": "#a9d3ff", "": "#e8d9a8"}

signal bitti

var satir_kutu: VBoxContainer
var kaydir: ScrollContainer
var dolgu: Control      # genişliği büyüyen pencere; içindeki dolgu düğmenin yuvarlak köşesini izler
var gec: Button
var i := 0
var ch := 0
var bekle := 0.9
var cur: Label = null
var metin := ""
var tur := ""
var bas := 0.0
var basili := false
var bitis := false
var kapandi := false
var sinyal: Control
var sg_t := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var z := ColorRect.new()
	z.color = Color("#04070a")
	z.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(z)
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Courier New", "monospace"])
	font.font_weight = 600
	font.fallbacks = [HUD.yazi_tipi(600)]
	kaydir = ScrollContainer.new()
	kaydir.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kaydir.offset_left = 26
	kaydir.offset_right = -26
	kaydir.offset_top = 52
	kaydir.offset_bottom = -70
	kaydir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	kaydir.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(kaydir)
	satir_kutu = VBoxContainer.new()
	satir_kutu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	satir_kutu.add_theme_constant_override("separation", 9)
	satir_kutu.set_meta("font", font)
	kaydir.add_child(satir_kutu)
	# tarama çizgileri
	var cizgi := Control.new()
	cizgi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cizgi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cizgi.draw.connect(func() -> void:
		for y in range(0, int(cizgi.size.y), 4):
			cizgi.draw_rect(Rect2(0, y, cizgi.size.x, 2), Color(0, 0, 0, 0.28)))
	add_child(cizgi)
	var ust := HUD.yazi_tipi(700)
	var baslik := Label.new()
	baslik.text = "HERMES-1 · ŞİFRELİ HAT 7"
	baslik.position = Vector2(26, 20)
	baslik.add_theme_font_override("font", ust)
	baslik.add_theme_font_size_override("font_size", 11)
	baslik.add_theme_color_override("font_color", Color("#8a7a52"))
	add_child(baslik)
	sinyal = Control.new()   # çekim çubukları (yazı tipinde karşılığı yok, çiziliyor)
	sinyal.anchor_left = 1.0
	sinyal.anchor_right = 1.0
	sinyal.offset_left = -56
	sinyal.offset_right = -26
	sinyal.offset_top = 21
	sinyal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sinyal.draw.connect(func() -> void:
		var son: int = [12, 10, 9, 12][int(sg_t / 0.42) % 4]
		var b := [3, 6, 9 if int(sg_t / 0.42) % 4 != 2 else 7, son]
		for k in 4:
			sinyal.draw_rect(Rect2(k * 7, 12 - b[k], 5, b[k]), Color("#8a7a52")))
	add_child(sinyal)
	gec = Button.new()
	gec.text = "GEÇ › (basılı tut)"
	gec.focus_mode = Control.FOCUS_NONE
	gec.anchor_left = 1.0
	gec.anchor_right = 1.0
	gec.anchor_top = 1.0
	gec.anchor_bottom = 1.0
	gec.offset_left = -190
	gec.offset_right = -26
	gec.offset_top = -64
	gec.offset_bottom = -24
	gec.add_theme_font_override("font", ust)
	gec.add_theme_font_size_override("font_size", 12)
	gec.add_theme_color_override("font_color", Color("#a8985f"))
	gec.add_theme_color_override("font_hover_color", Color("#a8985f"))
	gec.add_theme_color_override("font_pressed_color", Color("#a8985f"))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.set_border_width_all(1)
	sb.border_color = Color("#5a4e30")
	sb.set_corner_radius_all(10)
	for n in ["normal", "hover", "pressed", "focus"]:
		gec.add_theme_stylebox_override(n, sb)
	gec.button_down.connect(func() -> void:
		if bitis:
			_kapat()
		else:
			basili = true
			bas = 0.0)
	gec.button_up.connect(func() -> void:
		basili = false
		dolgu.size.x = 0)
	dolgu = Control.new()
	dolgu.clip_contents = true
	dolgu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dolgu.position = Vector2(1, 1)
	dolgu.size = Vector2(0, 38)
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color(0.66, 0.6, 0.37, 0.4)
	ds.set_corner_radius_all(9)
	var dp := Panel.new()
	dp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dp.size = Vector2(162, 38)
	dp.add_theme_stylebox_override("panel", ds)
	dolgu.add_child(dp)
	gec.add_child(dolgu)
	add_child(gec)


func _process(dt: float) -> void:
	if kapandi:
		return
	sg_t += dt
	sinyal.queue_redraw()
	if basili:
		bas += dt
		dolgu.size.x = minf(bas / 0.9, 1.0) * (gec.size.x - 2)
		if bas >= 0.9:
			basili = false
			_kapat()
			return
	if bitis:
		return
	if cur == null:
		bekle -= dt
		if bekle > 0.0:
			return
		if i >= SATIRLAR.size():
			bitis = true
			gec.text = "DEVAM ›"
			gec.add_theme_color_override("font_color", Color("#f4e6b4"))
			return
		var s: Array = SATIRLAR[i]
		i += 1
		tur = s[0]
		metin = s[1]
		if metin == "":
			bekle = 0.3
			var bos := Control.new()
			bos.custom_minimum_size.y = 12
			satir_kutu.add_child(bos)
			return
		cur = Label.new()
		cur.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cur.add_theme_font_override("font", satir_kutu.get_meta("font"))
		cur.add_theme_font_size_override("font_size", 15)
		cur.add_theme_color_override("font_color", Color(RENK[tur]))
		cur.text = metin
		cur.visible_characters = 0
		satir_kutu.add_child(cur)
		ch = 0
		bekle = 0.0
		return
	bekle += dt
	var hiz := 0.03 if tur != "sys" else 0.018
	while bekle >= hiz and cur.visible_characters < tr(metin).length():
		bekle -= hiz
		cur.visible_characters += 1
	kaydir.scroll_vertical = 100000
	if cur.visible_characters >= tr(metin).length():
		cur = null
		bekle = 0.65 if tur != "sys" else 0.38


func _kapat() -> void:
	if kapandi:
		return
	kapandi = true
	bitti.emit()
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.5)
	tw.tween_callback(queue_free)
