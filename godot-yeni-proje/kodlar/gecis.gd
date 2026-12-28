extends CanvasLayer
## Bölge geçişi / kayıt yükleme perdesi: yanan Z, bölgenin adı, tahta yükleme çubuğu ve bir ipucu.
## Oturum'un altında durur, sahne değişirken ekranda kalır; oyun hazır olunca söner.
const HUD := preload("res://kodlar/hud.gd")
const UI := preload("res://kodlar/ui.gd")
const IPUCU := [
	"Çömelince zombiler seni daha geç fark eder.",
	"Çalının içinde çömelirsen neredeyse görünmezsin.",
	"Fark edilmeden arkadan vurursan üç kat hasar verirsin.",
	"Kirli suyu ateşte kaynat, sonra iç.",
	"Silah sesi uzaktaki zombileri çeker.",
	"Kurduğun ateşin yanında canın yavaşça dolar.",
	"Uykusuz kalırsan enerjin tam dolmaz. Yatakta uyu.",
	"Alttaki silaha bir daha dokununca yumruğa geçersin.",
	"Haritaya dokununca büyük harita açılır.",
	"Zehirlendiysen bandaj zehri keser.",
]
var _k: Control
var _z: TextureRect
var _at: AtlasTexture
var _bar: Control
var _bt: Texture2D = HUD.parca("yukleme")   # elde tutulmazsa çizilmeden silinir
var _t := 0.0
var _hazir := 0.0
var _oran := 0.0
var _kapan := false
var _ip: Label
var _ip0 := ""
var _bos := 0.0         # indirme yokken geçen süre


func _init() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS


func kur(ad: String) -> void:
	_k = ColorRect.new()
	(_k as ColorRect).color = Color("#141118")
	_k.set_anchors_preset(Control.PRESET_FULL_RECT)
	_k.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_k)
	_at = AtlasTexture.new()
	_at.atlas = load("res://varliklar/arayuz/z_animated.png")
	_at.region = Rect2(0, 0, 176, 195)
	_z = TextureRect.new()
	_z.texture = _at
	_z.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_yer(_z, -60, -190, 60, -57)
	_k.add_child(_z)
	var b := UI.etiket(ad, 24, Color("#f1e4c3"), 900)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_yer(b, -180, -30, 180, 4)
	_k.add_child(b)
	_bar = Control.new()
	_bar.draw.connect(_bar_ciz)
	_yer(_bar, -125, 30, 125, 64)
	_k.add_child(_bar)
	var i := UI.etiket(IPUCU[randi() % IPUCU.size()], 14, Color("#c9bfa6"), 600)
	i.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	i.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_yer(i, -140, 84, 140, 140)
	_k.add_child(i)
	_ip = i
	_ip0 = i.text
	_k.modulate.a = 0.0
	create_tween().tween_property(_k, "modulate:a", 1.0, 0.18)


func _yer(c: Control, x0: float, y0: float, x1: float, y1: float) -> void:
	c.anchor_left = 0.5
	c.anchor_right = 0.5
	c.anchor_top = 0.5
	c.anchor_bottom = 0.5
	c.offset_left = x0
	c.offset_top = y0
	c.offset_right = x1
	c.offset_bottom = y1
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE


## Yanan çubuk: dolan kısım kor, ucunda alev
func _bar_ciz() -> void:
	_bar.draw_texture_rect(_bt, Rect2(0, 0, 250, 34), false)
	var w := roundf(115.0 * _oran) * 2.0
	if w <= 0.0:
		return
	_bar.draw_rect(Rect2(10, 10, w, 14), Color("#a8441e"))
	_bar.draw_rect(Rect2(10, 12, w, 10), Color("#d9702a"))
	_bar.draw_rect(Rect2(10, 12, w, 4), Color("#f0a03c"))
	var s := int(_t * 10.0)
	for k in 5:
		var h := 4 + 2 * ((s * 7 + k * 5) % 5)
		var x := 10.0 + w - 2.0 * k - 2.0
		if x >= 10.0:
			_bar.draw_rect(Rect2(x, 24 - 10 - h, 2, h + 4), Color("#ffb347") if (s + k) % 2 == 0 else Color("#ff7a2a"))


func kapat() -> void:
	if _kapan:
		return
	_kapan = true
	var tw := create_tween()
	tw.tween_property(_k, "modulate:a", 0.0, 0.35)
	tw.tween_callback(queue_free)


func _process(dt: float) -> void:
	_t += dt
	_at.region.position.x = float(int(_t * 9.0) % 6) * 176.0
	var hedef := 0.92
	if Oturum.indirme_oran >= 0.0:
		hedef = maxf(0.05, 0.9 * Oturum.indirme_oran)
	elif Oturum.indirme != null:
		var top: int = Oturum.indirme.get_body_size()
		hedef = 0.85 * float(Oturum.indirme.get_downloaded_bytes()) / float(maxi(1, top)) if top > 0 else 0.05
	var s := get_tree().current_scene
	if s != null and s != get_meta("eski", null) and s.get("arac_yon") != null:
		_hazir += dt
		hedef = 1.0
	_oran = move_toward(_oran, hedef, minf(dt, 0.05) * (3.0 if hedef >= 1.0 else 1.1))
	_bar.queue_redraw()
	_bos = 0.0 if Oturum.iniyor > 0 else _bos + dt
	_ip.text = TranslationServer.translate("Bağlantı zayıf, yeniden deneniyor…") + ("  (%s)" % Oturum.indirme_hata if Oturum.indirme_hata != "" else "") if Oturum.iniyor > 0 and Oturum.indirme_deneme > 0 else _ip0
	if (_hazir > 0.3 and _t > 0.8 and _oran >= 1.0) or _bos > 90.0:
		kapat()
