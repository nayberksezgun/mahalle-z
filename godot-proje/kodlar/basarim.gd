extends CanvasLayer
## Başarımlar: sayaçlar _bayrak["sy"], kazanılanlar _bayrak["bsr"] (ad -> gün). Rozet resimleri: uretim-araclari/rozet.py
## Kazanınca üstten küçük bir tahta levha iner; liste duraklatma menüsünde.

const UI := preload("res://kodlar/ui.gd")
const BOLGE4 := [7, 3, 2, 9]   # Korkuteli, Panematikos, Fabrika, Hapishane
## [kimlik, ad, açıklama, hedef, tecrübe]
const LISTE := [
	["ilkGece", "İlk Gece", "İlk geceyi atlat.", 1, 15],
	["hafta", "Bir Hafta", "7. güne ulaş.", 7, 40],
	["ay", "Otuz Gün", "30. güne ulaş.", 30, 120],
	["z1", "İlk Zombi", "Bir zombi indir.", 1, 10],
	["z50", "Mahalle Temizliği", "50 zombi indir.", 50, 50],
	["z250", "Zombi Avcısı", "250 zombi indir.", 250, 120],
	["balik1", "Rastgele", "İlk balığını tut.", 1, 15],
	["balik25", "Usta Balıkçı", "25 balık tut.", 25, 60],
	["odun", "Oduncu", "100 odun kes.", 100, 40],
	["yemek", "Ocak Başı", "20 yemek pişir.", 20, 40],
	["yagma", "Eli Uzun", "50 kasa ya da dolap ara.", 50, 50],
	["ev", "Başını Sokacak Yer", "Bir baraka kur.", 1, 20],
	["tasev", "Sağlam Duvarlar", "Taş Ev’e yükselt.", 1, 80],
	["usKisi", "Kalabalık Sofra", "Üssünde 6 kişi yaşasın.", 6, 120],
	["usBaskin", "Kapıyı Tuttuk", "Üssüne gelen 3 baskını püskürt.", 3, 90],
	["boss", "Yolu Açan", "Dört büyük zombiyi de yen.", 4, 250],
	["acik", "Yıldızların Altında", "Uyku tulumunda bir gece geçir.", 1, 25],
	["elif", "Azra Evinde", "Azra’yı kampa götür.", 1, 40],
	["kopru", "Köprü Ayakta", "Köprünün onarımını bitir.", 3, 60],
	["arac", "Yola Düştük", "Kamyoneti çalıştır.", 1, 50],
	["kayit1", "Kardeşin Sesi", "Atlas’ın ilk kaydını dinle.", 1, 40],
	["kayit4", "İz Sürücü", "Atlas’ın 4 kaydını dinle.", 4, 100],
	["kayit9", "Dokuz Kayıt", "Atlas’ın bütün kayıtlarını dinle.", 9, 250],
	["yolustu", "Yol Üstü Dostlar", "Değirmendere, Sarıkaya, Belediye ve Çamlıbel’de yardım et.", 4, 160],
	["gizli", "Haritada Olmayan", "Üç gizli yerin işini bitir.", 3, 200],
	["gezgin", "Dört Yol", "Korkuteli, Panematikos, Fabrika ve Hapishane’yi gör.", 4, 80],
	["kapilar", "Kapılar Açık", "Hapishanedeki işi bitir.", 1, 120],
	["sv10", "Eski Toprak", "10. seviyeye ulaş.", 10, 60],
]
var o: Node3D
var _t := 1.5
var _sira: Array = []
var _levha: Control


func _init() -> void:
	layer = 28


func kur(oyun: Node3D) -> void:
	o = oyun


static func rozet(ad: String) -> Texture2D:
	return load("res://varliklar/arayuz/rozet/%s.png" % ad)


## Oyundaki sayılan işler (oyun.dg_ekle'den gelir)
func say(k: String, n := 1) -> void:
	if o.bolge == "ogretici":
		return
	if not o._bayrak.has("sy"):
		o._bayrak["sy"] = {}
	o._bayrak.sy[k] = int(o._bayrak.sy.get(k, 0)) + n


func _s(k: String) -> int:
	return int((o._bayrak.get("sy", {}) as Dictionary).get(k, 0))


## Şu anki ilerleme
func durum(id: String) -> int:
	var b: Dictionary = o._bayrak
	match id:
		"ilkGece": return 1 if o.gun >= 2 else 0
		"hafta", "ay": return o.gun
		"z1", "z50", "z250": return o.oldurulen - int(b.get("inisOl", 0))   # iniş dövüşündekiler sayılmaz: vadiye geçer geçmez başarım çıkıyordu
		"balik1", "balik25": return _s("fish")
		"odun": return _s("odun")
		"yemek": return _s("cook")
		"yagma": return _s("loot")
		"ev": return 1 if b.has("ev") or _ev() >= 0 else 0
		"tasev": return 1 if _ev() >= 2 else 0
		"usKisi": return b.us.k.size() if b.has("us") else 0
		"usBaskin": return _s("usBaskin")
		"boss": return int(b.get("bsN", 0))
		"acik": return _s("tulum")
		"elif": return 1 if int(b.get("elf", 0)) >= 3 else 0
		"kopru": return 3 if b.has("brg") else mini(2, int(b.get("brgS", 0)))
		"arac": return int(b.get("arc", 0))
		"kayit1": return 1 if b.has("rec1") else 0
		"kayit4", "kayit9": return range(1, 10).filter(func(i): return b.has("rec%d" % i)).size()
		"yolustu": return [["deg", 6], ["sar", 4], ["bel", 4], ["cam", 4]].filter(func(q): return int(b.get(q[0], 0)) >= q[1]).size()
		"gizli": return [["kko", 2], ["yab", 4], ["srn", 3]].filter(func(q): return int(b.get(q[0], 0)) >= q[1]).size()
		"gezgin": return BOLGE4.filter(func(k): return o.harita_yon.gezilen.any(func(q): return int(q) == k)).size()
		"kapilar": return 1 if int(o.gorev.get("hapishane:kemal.7", 0)) >= 2 else 0
		"sv10": return o.lvl
	return 0


## Evin seviyesi (-1 yok)
func _ev() -> int:
	var en := -1
	for y in o.insa_yon.yapilar:
		if y.k == "home":
			en = maxi(en, int(y.kul))
	return en


func kazanilan() -> Dictionary:
	return o._bayrak.get("bsr", {})


func _process(dt: float) -> void:
	if o == null or o.bolge == "ogretici" or o.bolge == "inis" or o.get_tree().paused or o.olu:
		return
	_t -= dt
	if _t <= 0.0:
		_t = 1.0
		_bak()
	if _levha == null and not _sira.is_empty() and o.hud.duyuru_t <= 0.0:
		_goster(_sira.pop_front())


func _bak() -> void:
	var ilk: bool = not o._bayrak.has("bsr")
	if ilk:
		o._bayrak["bsr"] = {}
	var k: Dictionary = o._bayrak.bsr
	var yeni: Array = []
	for q in LISTE:
		if not k.has(q[0]) and durum(q[0]) >= int(q[3]):
			k[q[0]] = o.gun
			yeni.append(q)
	if yeni.is_empty():
		return
	if ilk and yeni.size() > 2:   # eski kayıt: hepsini tek tek gösterme
		_sira.append(["", "%d başarım açıldı" % yeni.size(), "Duraklat > Başarımlar", 0, 0, yeni[-1][0]])
		return
	for q in yeni:
		o.xp_ekle(int(q[4]))
		_sira.append(q)


## Üstten inen levha: rozet + ad
func _goster(q: Array) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.levha())
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.anchor_left = 0.5
	p.anchor_right = 0.5
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(h)
	h.add_child(resim(str(q[5]) if q[0] == "" else str(q[0]), true))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(v)
	v.add_child(UI.etiket("BAŞARIM", 10, Color("#f0c86a"), 900))
	v.add_child(UI.etiket(str(q[1]), 16, UI.AH_YAZI, 900))
	v.add_child(UI.etiket(str(q[2]) if q[0] == "" else "+%d tecrübe" % int(q[4]), 11, Color("#c9bfa6"), 700))
	add_child(p)
	_levha = p
	p.offset_top = -90.0
	Ses.cal("paper", 0.7)
	Oturum.titre(30, 0.4)
	var tw := create_tween()
	tw.tween_property(p, "offset_top", 104.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(2.8)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(func() -> void:
		p.queue_free()
		_levha = null)


static func resim(id: String, acik: bool, kat := 2.0) -> TextureRect:
	var t := TextureRect.new()
	t.texture = rozet(id)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.custom_minimum_size = Vector2(31, 38) * kat
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not acik:
		t.modulate = Color(0.2, 0.17, 0.15, 0.85)
	return t


## Duraklatma menüsündeki liste
func liste_doldur(v: Control) -> void:
	var k := kazanilan()
	var ust := UI.etiket("%d / %d" % [k.size(), LISTE.size()], 13, Color("#f0c86a"), 900)
	ust.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(ust)
	var L := LISTE.filter(func(q): return k.has(q[0])) + LISTE.filter(func(q): return not k.has(q[0]))
	for q in L:
		var var_: bool = k.has(q[0])
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		h.add_child(resim(q[0], var_, 1.5))
		var y := VBoxContainer.new()
		y.add_theme_constant_override("separation", 1)
		y.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		y.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_child(y)
		y.add_child(UI.etiket(q[1], 14, UI.AH_YAZI if var_ else Color("#a89a80"), 800))
		var a := UI.etiket(q[2], 11, Color("#c9bfa6") if var_ else Color("#8f836c"), 600)
		a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		a.custom_minimum_size.x = 210
		y.add_child(a)
		if var_:
			y.add_child(UI.etiket("%d. gün" % int(k[q[0]]), 10, Color("#a8d070"), 800))
		elif int(q[3]) > 1:
			y.add_child(_cubuk(mini(durum(q[0]), int(q[3])), int(q[3])))
		v.add_child(h)


func _cubuk(n: int, m: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(210, 13)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		c.draw_rect(Rect2(0, 3, 150, 7), Color("#1e130a"))
		c.draw_rect(Rect2(1, 4, 148, 5), Color("#3a2614"))
		c.draw_rect(Rect2(1, 4, roundf(148.0 * n / m), 5), Color("#d9902c")))
	var l := UI.etiket("%d/%d" % [n, m], 10, Color("#c9bfa6"), 800)
	l.position = Vector2(156, -1)
	c.add_child(l)
	return c
