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
		var az := oran <= 0.25
		var yan := az and fmod(Time.get_ticks_msec() / 1000.0, 0.9) < 0.45   # azalınca yanıp söner
		draw_rect(Rect2(0, 0, w, 10), Color("#ff5a3c") if yan else Color("#1f1a17"))
		draw_rect(Rect2(2, 2, w - 4, 6), Color("#3b281b"))
		var iw := 2.0 * ceilf((w - 4) * clampf(oran, 0, 1) / 2.0)
		if iw > 0:
			var r := Color("#ff5a3c") if az else renk
			draw_rect(Rect2(2, 2, iw, 6), r)
			draw_rect(Rect2(2, 2, iw, 2), r.lightened(0.25))
			draw_rect(Rect2(2, 6, iw, 2), r.darkened(0.3))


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
	ipucu.offset_top = -240 - 40   # joystick ve vuruş düğmesinin üstünde
	ipucu.offset_bottom = -240
	ipucu.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	ipucu.add_theme_constant_override("shadow_outline_size", 6)
	kok.add_child(ipucu)
	_duyuru_kur()


static func parca(ad: String) -> Texture2D:
	return load("res://varliklar/arayuz/hud/%s.png" % ad)


## Tahta HUD parçası: 2x çizilir
static func resim(ad: String, x := 0.0, y := 0.0) -> TextureRect:
	var t := TextureRect.new()
	t.texture = parca(ad)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.position = Vector2(x, y)
	t.size = t.texture.get_size() * 2.0
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


static var _te := {}


## Açık renk küçük tahta (isim etiketi, konuşma düğmesi)
static func tahta_etiket(koyu := false) -> StyleBoxTexture:
	if not _te.has(koyu):
		var s := StyleBoxTexture.new()
		s.texture = parca("etiket")
		s.set_texture_margin_all(4)
		s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		s.content_margin_left = 14
		s.content_margin_right = 14
		s.content_margin_top = 6
		s.content_margin_bottom = 7
		if koyu:
			s.modulate_color = Color(0.75, 0.72, 0.7)
		_te[koyu] = s
	return _te[koyu]


const UST := 10.0      # üst sıranın ekran kenarına uzaklığı
var _rakam := false    # şeride dokununca değerler sayıyla da yazılır
var _durum_k: Control
var _durum_l: Array = []
var _durum_y := ""
var _durum_t := 0.0


## Sol üst: tek tahta şeritte can, enerji, açlık, susuzluk
func _stat_seridi() -> void:
	var s := resim("serit", 8, UST)
	s.mouse_filter = Control.MOUSE_FILTER_STOP
	kok.add_child(s)
	var i := 0
	for q in [["can", "can", "#d8402f"], ["enerji", "enerji", "#e8b93a"], ["aclik", "aclik", "#cf8a45"], ["susuzluk", "su", "#3f9ad8"]]:
		var x := 4.0 + i * 52.0
		var ic := resim("ic_" + q[1], x, 3)
		s.add_child(ic)
		var b := BarCiz.new()
		b.renk = Color(q[2])
		b.position = Vector2(x + 20, 8)
		b.size = Vector2(30, 10)
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s.add_child(b)
		s.move_child(ic, -1)
		stat_bar[q[0]] = b
		var v := etiket(11, 900)
		v.position = Vector2(x + 8, 24)
		v.size = Vector2(42, 14)
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.visible = false
		s.add_child(v)
		stat_yazi[q[0]] = v
		i += 1
	s.gui_input.connect(func(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed and not Input.is_emulating_mouse_from_touch()):
			_rakam = not _rakam
			for l in stat_yazi.values():
				l.visible = _rakam)
	_durum_k = Control.new()
	_durum_k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(_durum_k)


## Durum simgeleri (kanama, soğuk, ıslak...). Yeni başlayanın adı birkaç saniye yanında yazar.
const DURUM := {"KANIYOR": "kan", "DONUYOR": "don", "SOĞUK": "soguk", "YAĞMUR": "yagmur", "ISLAK": "islak", "UYKUSUZ": "uyku", "ZEHİRLİ": "zehir"}


## Görev yazılarının başladığı yer: durum simgelerinin altı
func gorev_ust() -> float:
	return UST + (68 if _rakam else 55)


func durumlar(l: Array) -> void:
	_durum_k.position = Vector2(10, UST + (42 if _rakam else 29))
	if l == _durum_l and (_durum_t > 0.0 or _durum_y == ""):
		return
	if l != _durum_l:
		for k in l:
			if not _durum_l.has(k) and k != "YAĞMUR":
				_durum_y = k
				_durum_t = 4.0
	if _durum_t <= 0.0 or not l.has(_durum_y):
		_durum_y = ""
	_durum_l = l.duplicate()
	for c in _durum_k.get_children():
		c.queue_free()
	var x := 0.0
	for k in l:
		_durum_k.add_child(resim("d_" + str(DURUM.get(k, "kan")), x, 0))
		x += 26.0
	if _durum_y != "":
		var y := etiket(11, 800, Color("#ffb08a") if _durum_y in ["KANIYOR", "DONUYOR", "ZEHİRLİ"] else YAZI_RENK)
		y.text = _durum_y
		y.position = Vector2(x + 2, 3)
		_durum_k.add_child(y)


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
	xp_yazi = etiket(11, 900, Color("#f0c86a"))
	xp_yazi.anchor_left = 1.0
	xp_yazi.anchor_right = 1.0
	xp_yazi.offset_left = -153
	xp_yazi.offset_right = -93
	xp_yazi.offset_top = UST + 27
	xp_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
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
	duyuru_kutu.z_index = 5   # kişi adları duyurunun üstüne binmesin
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
		if l.text != str(liste[i][0]):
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
var _st_son := Vector4i(-1, 0, 0, 0)
var _st_max := 0.0


func statlar(can: float, can_max: float, enerji: float, aclik: float, su: float) -> void:
	var anah := Vector4i(ceili(can * 2.0), ceili(enerji * 2.0), ceili(aclik * 2.0), ceili(su * 2.0))
	if anah == _st_son and is_equal_approx(can_max, _st_max):   # değişmediyse yeniden çizme
		return
	_st_son = anah
	_st_max = can_max
	stat_bar.can.oran = can / can_max
	stat_bar.enerji.oran = enerji / 100.0
	stat_bar.aclik.oran = aclik / 100.0
	stat_bar.susuzluk.oran = su / 100.0
	for b in stat_bar.values():
		b.queue_redraw()
	stat_yazi.can.text = str(ceili(can))
	stat_yazi.enerji.text = str(ceili(enerji))
	stat_yazi.aclik.text = str(ceili(aclik))
	stat_yazi.susuzluk.text = str(ceili(su))
	for k in ["aclik", "susuzluk"]:
		var v: float = aclik if k == "aclik" else su
		stat_yazi[k].add_theme_color_override("font_color", Color("#ff6a52") if v <= 25 else (Color("#f5cd46") if v <= 50 else YAZI_RENK))


func seviye(lvl: int, xp: int, gereken: int) -> void:
	var w := get_viewport().get_visible_rect().size.x
	xp_dolu.size = Vector2(w * float(xp) / gereken, 4)
	xp_yazi.text = "SV %d" % lvl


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
		engel_kutu.modulate.a = move_toward(engel_kutu.modulate.a, 0.0 if duyuru_t > 0.0 else 1.0, dt * 5.0)
	_durum_t = maxf(0.0, _durum_t - dt)
	if ipucu_t > 0:
		ipucu_t -= dt
		if ipucu_t <= 0:
			ipucu.text = ""
	if duyuru_t > 0:
		duyuru_t -= dt
		var w := get_viewport().get_visible_rect().size.x
		duyuru_alt.custom_minimum_size.x = minf(w * 0.64 - 20, maxf(140, duyuru_alt.text.length() * 4.6))
		duyuru_kutu.reset_size()
		duyuru_kutu.position = Vector2((w - duyuru_kutu.size.x) / 2, 150)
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
