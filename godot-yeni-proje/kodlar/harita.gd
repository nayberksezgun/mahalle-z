extends CanvasLayer
## Mini harita (sağ üst) + tam harita ekranı (dokununca): bölge çizimi, keşfedilen alan,
## NPC / kamp / yağma noktaları ve 4x4 bölge ızgarası.

const UI := preload("res://kodlar/ui.gd")
const AD := ["Sisli Koru", "Kurt Deresi", "Fabrika", "Panematikos", "Karanlık Koru", "Burgaz Adası", "Sessiz Vadi", "Korkuteli",
	"Çamlıbel", "Hapishane", "Belediye", "Yaban Tepe", "Yeşilköy", "Değirmendere", "Sarıkaya", "Sarnıç"]
const MINI := 82.0
const CERCEVE := 94.0       # tahta çerçevenin dışı
const MUREKKEP := Color("#4a2f17")
const YARILAR := [9.0, 18.0, 34.0]   # mini haritanın gösterdiği yarıçap (m): yakın, orta, uzak
var YARI := 18.0
var yk := 1.0               # büyük haritanın yakınlığı
var ykm := Vector2.ZERO     # sol üst köşedeki yer (m)
var _parmak := {}
var _sm := {}               # simgeler
var _cimdik := 0.0

var o: Node3D
var n_hucre := 0
var gez: PackedByteArray          # keşfedilen hücreler (R2 x R2)
var gezilen: Array = []           # ziyaret edilen bölge anahtarları
var resim: Image              # keşfedilen yerler (gerisi saydam)
var tamr: Image               # bölgenin tamamı
var krokili := false
var _tam_duzen: Callable
var isaret := {}              # oyuncunun koyduğu işaret: {x, z, ad}
var _bas := Vector2.INF       # haritaya parmak basılan yer (dokunma mı, sürükleme mi)
var _dok_t := -1000
var doku: ImageTexture
var kroki: ImageTexture        # bölgenin tamamı, mürekkeple soluk çizim (keşfedilmese de görünür)
var mini: Control
var mini_ic: Control
var tam: Control
var harita_c: Control
var izgara_l: Label
var _t := 0.0
var _kirli := false


## Bölgenin kuş bakışı (uretim-araclari/kroki_pisir.gd). Resmi olmayan yerde duvar ızgarasından çizilir.
func _kus_bakisi() -> Image:
	var yol := "res://varliklar/kroki/%s.png" % o.bolge
	if ResourceLoader.exists(yol):
		var im: Image = (load(yol) as Texture2D).get_image()
		if im.is_compressed():
			im.decompress()
		im.convert(Image.FORMAT_RGBA8)
		if im.get_width() != n_hucre:
			im.resize(n_hucre, n_hucre, Image.INTERPOLATE_NEAREST)
		krokili = true
		return im
	var r := Image.create(n_hucre, n_hucre, false, Image.FORMAT_RGBA8)
	for j in n_hucre:
		for i in n_hucre:
			var k := j * n_hucre + i
			r.set_pixel(i, j, Color(0.25, 0.42, 0.47) if o.deniz[k] != 0 else (Color(0.27, 0.19, 0.11) if o.engel[k] != 0 else Color(0.42, 0.46, 0.25)))
	return r


func _init() -> void:
	layer = 29
	process_mode = Node.PROCESS_MODE_ALWAYS


func kur(oyun: Node3D) -> void:
	o = oyun
	n_hucre = o.R2
	gez = PackedByteArray()
	gez.resize(n_hucre * n_hucre)
	resim = Image.create(n_hucre, n_hucre, false, Image.FORMAT_RGBA8)
	resim.fill(Color(0, 0, 0, 0))
	tamr = _kus_bakisi()
	var kr: Image = tamr.duplicate()
	kr.adjust_bcs(1.05, 0.75, 0.0)   # keşfedilmemiş yer: soluk, renksiz
	doku = ImageTexture.create_from_image(resim)
	kroki = ImageTexture.create_from_image(kr)
	var k0 := int(o.veri.key)
	if not gezilen.has(k0):
		gezilen.append(k0)
	for ad in ["kisi", "gorevli", "kasa", "kasa_k", "haydut", "hedef", "isaret", "kamyonet", "us", "mezar", "kopru"]:
		_sm[ad] = load("res://varliklar/arayuz/harita/%s.png" % ad)
	mini = Control.new()
	mini.anchor_left = 1.0
	mini.anchor_right = 1.0
	mini.offset_left = -MINI - 14
	mini.offset_right = -14
	mini.offset_top = 12
	mini.offset_bottom = 12 + MINI
	mini.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	mini.draw.connect(func() -> void: mini.draw_circle(Vector2(MINI, MINI) / 2.0, MINI / 2.0, Color(0.06, 0.05, 0.04, 0.9)))
	var mic := Control.new()
	mic.set_anchors_preset(Control.PRESET_FULL_RECT)
	mic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mic.draw.connect(_mini_ciz)
	mini.add_child(mic)
	mini_ic = mic
	mini.gui_input.connect(func(e: InputEvent) -> void:
		if (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed and e.button_index == MouseButton.MOUSE_BUTTON_LEFT):
			ac())
	add_child(mini)
	var cr := preload("res://kodlar/hud.gd").resim("harita")   # tahta çerçeve
	cr.anchor_left = 1.0
	cr.anchor_right = 1.0
	cr.offset_left = -8 - CERCEVE
	cr.offset_right = -8
	cr.offset_top = 6
	cr.offset_bottom = 6 + CERCEVE
	add_child(cr)
	YARI = YARILAR[clampi(int(Oturum.ayar.get("hyk", 1)), 0, 2)]
	for q in [["-", 1, -154], ["+", -1, -128]]:   # mini haritanın yanında küçük + ve −
		var mb := _yakin_dugme(q[0], 24)
		mb.anchor_left = 1.0
		mb.anchor_right = 1.0
		mb.offset_left = q[2]
		mb.offset_right = q[2] + 24
		mb.offset_top = 64
		mb.offset_bottom = 88
		mb.pressed.connect(func() -> void:
			var i := clampi(YARILAR.find(YARI) + int(q[1]), 0, 2)
			YARI = YARILAR[i]
			Oturum.ayar["hyk"] = i
			Oturum.kaydet()
			mini_ic.queue_redraw())
		add_child(mb)
	tam = ColorRect.new()
	(tam as ColorRect).color = Color(0.07, 0.05, 0.02, 0.94)
	tam.set_anchors_preset(Control.PRESET_FULL_RECT)
	tam.visible = false
	add_child(tam)
	(tam as ColorRect).color = Color(0.05, 0.035, 0.02, 0.9)
	var kagit := TextureRect.new()
	kagit.texture = load("res://varliklar/kagit.png")
	kagit.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	kagit.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	kagit.stretch_mode = TextureRect.STRETCH_SCALE
	kagit.anchor_left = 0.5
	kagit.anchor_right = 0.5
	kagit.anchor_top = 0.5
	kagit.anchor_bottom = 0.5
	kagit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tam.add_child(kagit)
	izgara_l = _murekkep("Öğretici Alanı" if o.bolge == "ogretici" else ("Kurtbeli Gişeleri" if o.bolge == "kurtbeli" else ("Ana Merkez" if o.bolge == "tesis" else AD[k0])), 25, 900)
	izgara_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kagit.add_child(izgara_l)
	harita_c = Control.new()
	harita_c.clip_contents = true
	harita_c.draw.connect(_tam_ciz)
	harita_c.gui_input.connect(_tam_giris)
	kagit.add_child(harita_c)
	var cerceve := Control.new()
	cerceve.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cerceve.draw.connect(func() -> void: _cerceve_ciz(cerceve))
	kagit.add_child(cerceve)
	var zbl: Array = []
	for q in [["+", 1.6, 0], ["-", 1.0 / 1.6, 1]]:   # büyüteç düğmeleri
		var zb := _yakin_dugme(q[0], 34)
		zbl.append(zb)
		zb.pressed.connect(func() -> void: _yakinlas(q[1], harita_c.size * 0.5))
		kagit.add_child(zb)
	var lej := Control.new()
	lej.draw.connect(func() -> void: _lejant_ciz(lej))
	kagit.add_child(lej)
	var bb := _murekkep("Bölgeler", 17, 900)
	kagit.add_child(bb)
	var iz := Control.new()
	iz.draw.connect(func() -> void: _izgara_ciz(iz))
	kagit.add_child(iz)
	var eski := UI.ahsap
	UI.ahsap = true
	var kp := UI.dugme("Kapat", true, 48)
	UI.ahsap = eski
	kp.anchor_left = 0.5
	kp.anchor_right = 0.5
	kp.anchor_top = 0.5
	kp.anchor_bottom = 0.5
	kp.pressed.connect(kapat)
	tam.add_child(kp)
	_tam_duzen = func() -> void:      # dikeyde alt alta, yan ekranda harita solda bölgeler sağda
		var y: bool = Oturum.yatay
		var krt := Rect2(-187, -374, 374, 716) if not y else Rect2(-392, -204, 784, 408)
		kagit.offset_left = krt.position.x
		kagit.offset_top = krt.position.y
		kagit.offset_right = krt.end.x
		kagit.offset_bottom = krt.end.y
		harita_c.position = Vector2(24, 62) if not y else Vector2(36, 28)
		harita_c.size = Vector2(326, 326) if not y else Vector2(352, 352)
		cerceve.position = harita_c.position
		cerceve.size = harita_c.size
		for i in 2:
			zbl[i].position = Vector2(harita_c.position.x + 8, harita_c.position.y + harita_c.size.y - 80 + i * 37)
		izgara_l.position = Vector2(20, 22) if not y else Vector2(408, 20)
		izgara_l.size = Vector2(334, 32) if not y else Vector2(326, 32)
		lej.position = Vector2(24, 392) if not y else Vector2(412, 58)
		lej.size = Vector2(326, 40)
		bb.position = Vector2(24, 436) if not y else Vector2(412, 98)
		iz.position = Vector2(24, 462) if not y else Vector2(412, 124)
		iz.size = Vector2(326, 228) if not y else Vector2(326, 204)
		kp.offset_left = -110 if not y else 84
		kp.offset_right = 110 if not y else 284
		kp.offset_top = 352 if not y else 134
		kp.offset_bottom = 402 if not y else 180
	_tam_duzen.call()
	Oturum.ekran_dondu.connect(_tam_duzen)


## Tahta zeminli küçük + / − düğmesi (çizgiyle çizilir)
func _yakin_dugme(t: String, boy: int) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(boy, boy)
	b.size = Vector2(boy, boy)
	for n in ["normal", "hover", "pressed", "focus"]:
		var sb := UI.kutu(Color("#5a3818") if n != "pressed" else Color("#3a220e"), Color("#1c1006"), 2)
		sb.set_content_margin_all(0)
		b.add_theme_stylebox_override(n, sb)
	b.draw.connect(func() -> void:
		var c := (b.size * 0.5).floor()
		var u := floorf(b.size.x * 0.26)
		b.draw_rect(Rect2(c.x - u, c.y - 1.5, u * 2.0, 3), Color("#ffe9c4"))
		if t == "+":
			b.draw_rect(Rect2(c.x - 1.5, c.y - u, 3, u * 2.0), Color("#ffe9c4")))
	return b


func _tam_olcek() -> float:
	return harita_c.size.x / float(o.veri.N) * yk


## Büyük haritayı p noktasının (ekranda) altındaki yeri sabit tutarak yakınlaştır
func _yakinlas(k: float, p: Vector2) -> void:
	var yer := ykm + p / _tam_olcek()
	yk = clampf(yk * k, 1.0, 6.0)
	ykm = yer - p / _tam_olcek()
	_tam_sinir()


func _tam_sinir() -> void:
	var ust: float = float(o.veri.N) - harita_c.size.x / _tam_olcek()
	ykm = Vector2(clampf(ykm.x, 0.0, maxf(0.0, ust)), clampf(ykm.y, 0.0, maxf(0.0, ust)))
	harita_c.queue_redraw()


## Sürükle: gez · iki parmak ya da tekerlek: yakınlaş
func _tam_giris(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			_parmak[e.index] = e.position
			_bas = e.position if _parmak.size() == 1 else Vector2.INF
		else:
			_parmak.erase(e.index)
			if _bas != Vector2.INF and _bas.distance_to(e.position) < 9.0 and Time.get_ticks_msec() - _dok_t > 200:
				_dok_t = Time.get_ticks_msec()
				_dokun(e.position)
			_bas = Vector2.INF
		_cimdik = 0.0
	elif e is InputEventScreenDrag:
		_parmak[e.index] = e.position
		if _parmak.size() >= 2:
			var a: Array = _parmak.values()
			var m: float = (a[0] as Vector2).distance_to(a[1])
			if _cimdik > 0.0 and m > 1.0:
				_yakinlas(m / _cimdik, ((a[0] as Vector2) + a[1]) * 0.5)
			_cimdik = m
		else:
			ykm -= e.relative / _tam_olcek()
			_tam_sinir()
	elif e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT and _parmak.is_empty():
		ykm -= e.relative / _tam_olcek()
		_tam_sinir()
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_yakinlas(1.2 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.2, e.position)
	elif e is InputEventMagnifyGesture:
		_yakinlas(e.factor, e.position)


func _murekkep(yazi: String, punto: int, kalin: int) -> Label:
	var l := UI.etiket(yazi, punto, MUREKKEP, kalin)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	return l


func ac() -> void:
	if get_tree().paused:
		return
	if o.bolge == "inis":
		o.ipucu("Burada harita çekmiyor.")
		return
	get_tree().paused = true
	o.tut_say("map")
	tam.visible = true
	_parmak.clear()
	if yk > 1.0:   # yakınken açılınca oyuncunun olduğu yer ortada
		ykm = Vector2(o.px, o.pz) - harita_c.size * 0.5 / _tam_olcek()
		_tam_sinir()
	o.duraklat.visible = false
	harita_c.queue_redraw()
	for c in tam.get_child(0).get_children():
		c.queue_redraw()


func kapat() -> void:
	get_tree().paused = false
	tam.visible = false
	o.duraklat.visible = true


func _process(dt: float) -> void:
	if o == null or tam == null:
		return
	_t += dt
	if _t < 0.2:
		return
	_t = 0.0
	if not isaret.is_empty() and not o.ic and Vector2(isaret.x - o.px, isaret.z - o.pz).length() < 2.2 and not tam.visible:
		o.ipucu("İşaretlediğin yere geldin." if str(isaret.ad) == "" else "Buradasın: " + str(isaret.ad))
		isaret = {}
	mini_ic.queue_redraw()
	if o.ic:
		return
	var px: float = o.px
	var pz: float = o.pz
	var yar := 9.0
	var i0 := maxi(0, floori((px - yar) * 2.0))
	var i1 := mini(n_hucre - 1, ceili((px + yar) * 2.0))
	var j0 := maxi(0, floori((pz - yar) * 2.0))
	var j1 := mini(n_hucre - 1, ceili((pz + yar) * 2.0))
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var k := j * n_hucre + i
			if gez[k] == 0 and Vector2((i + 0.5) / 2.0 - px, (j + 0.5) / 2.0 - pz).length() < yar:
				gez[k] = 1
				resim.set_pixel(i, j, tamr.get_pixel(i, j))
				_kirli = true
	if _kirli:
		doku.update(resim)
		_kirli = false


## Oyuncunun haritadaki yeri (bina içindeyken kapının önü)
func _yer() -> Vector2:
	if o.ic and o.bina_yon != null and o.bina_yon.aktif.has("dx"):
		return Vector2(float(o.bina_yon.aktif.dx), float(o.bina_yon.aktif.dz))
	return Vector2(o.px, o.pz)


func _acik(x: float, z: float) -> bool:
	return gez[clampi(floori(z * 2.0), 0, n_hucre - 1) * n_hucre + clampi(floori(x * 2.0), 0, n_hucre - 1)] != 0


func _simge(c: Control, ad: String, p: Vector2, k := 1.0) -> void:
	var t: Texture2D = _sm[ad]
	var b := t.get_size() * k
	c.draw_texture_rect(t, Rect2((p - b * 0.5).round(), b), false)


## Bu kişide alınacak ya da teslim edilecek iş var mı
func _isi_var(n: Dictionary) -> bool:
	var q = o.npc_yon._gecerli(n)
	if q == null or not o.npc_yon._kosul(q):
		return false
	var d := int(o.gorev.get(q.qid, 0))
	if d == 0:
		return true
	if d != 1:
		return false
	if str(q.get("t", "")) == "bring":
		return q.it.keys().all(func(k): return int(o.envanter.get(k, 0)) >= int(q.it[k]))
	return o.npc_yon._sart(q)


## Haritada adı olan şeyler: işaret koyunca buraya yapışır
func _adlilar() -> Array:
	var L := []
	for n in o.npc_yon.liste:
		if _acik(n.x, n.z):
			L.append({"x": float(n.x), "z": float(n.z), "ad": UI.ad_duz(o.TANIS.gorunen(o, n))})
	if o.arac_yon != null and o.arac_yon.var_mi:
		L.append({"x": float(o.arac_yon.x), "z": float(o.arac_yon.z), "ad": "Kamyonet"})
	for b in o.bina_yon.liste:
		if b.get("nm") != null and str(b.nm) != "" and _acik(float(b.dx), float(b.dz)):
			L.append({"x": float(b.dx), "z": float(b.dz), "ad": str(b.nm), "bina": true})
	for l in o.yagma_yon.liste:
		if l.full and _acik(l.x, l.z):
			L.append({"x": float(l.x), "z": float(l.z), "ad": str(l.name)})
	return L


## Büyük haritaya dokunma: işaret koy, işaretin üstüne dokununca kaldır
func _dokun(p: Vector2) -> void:
	var ol := _tam_olcek()
	var m := ykm + p / ol
	if not isaret.is_empty() and Vector2(isaret.x, isaret.z).distance_to(m) * ol < 16.0:
		isaret = {}
		Ses.cal("tik", 0.5)
	else:
		isaret = {"x": m.x, "z": m.y, "ad": ""}
		var bd := 13.0
		for q in _adlilar():
			var d := Vector2(q.x, q.z).distance_to(m) * ol
			if d < bd:
				bd = d
				isaret = {"x": q.x, "z": q.z, "ad": q.ad}
		Ses.cal("tik", 0.8)
	harita_c.queue_redraw()


func _isaretler(c: Control, org: Vector2, olcek: float, mi: bool) -> void:
	var kutu := Rect2(Vector2.ZERO, c.size).grow(6.0)
	var yakin := mi or yk >= 2.0
	var bk := 1.0 if mi or yk < 3.4 else 1.5
	var nh = o.nehir_yon
	if nh != null and nh.var_mi:
		if not krokili:
			var pts := PackedVector2Array()
			for q in range(0, nh.sam.size(), 2):
				pts.append(org + Vector2(float(nh.sam[q][0]), float(nh.sam[q][1])) * olcek)
			if pts.size() > 1:
				c.draw_polyline(pts, Color("#3f7a96"), maxf(2.0, float(nh.sam[0][4]) * olcek), true)
		if not nh.B.is_empty() and nh.asama() < nh.ASAMA:
			_simge(c, "kopru", org + Vector2(float(nh.B.x), float(nh.B.z)) * olcek, bk)
	for y in o.insa_yon.yapilar:   # kendi yaptıkların
		if y.ic:
			continue
		var p := org + Vector2(float(y.x), float(y.z)) * olcek
		if kutu.has_point(p) and str(y.k) != "home":
			c.draw_rect(Rect2(p - Vector2.ONE * maxf(1.0, olcek * 0.5), Vector2.ONE * maxf(2.0, olcek)), Color("#e0b36a"))
	for l in o.yagma_yon.liste:
		var p := org + Vector2(float(l.x), float(l.z)) * olcek
		if l.full and kutu.has_point(p) and _acik(l.x, l.z):
			_simge(c, "kasa" if yakin else "kasa_k", p, bk)
	for y in o.insa_yon.yapilar:
		if not y.ic and str(y.k) in ["home", "bed"]:
			_simge(c, "us", org + Vector2(float(y.x), float(y.z)) * olcek, bk)
	if o.arac_yon != null and o.arac_yon.var_mi:
		var p := org + Vector2(float(o.arac_yon.x), float(o.arac_yon.z)) * olcek
		if kutu.has_point(p):
			_simge(c, "kamyonet", p, bk)
	for k in o.zombi_yon.KAMPLAR:
		var y: Array = k.yer[0]
		if not o._bayrak.get(k.bayrak, 0) and _acik(float(y[0]), float(y[1])):
			_simge(c, "haydut", org + Vector2(float(y[0]), float(y[1])) * olcek, bk)
	for n in o.npc_yon.liste:
		var p := org + Vector2(n.x, n.z) * olcek
		if kutu.has_point(p) and _acik(n.x, n.z):
			_simge(c, "kisi", p, bk)
			if _isi_var(n):
				_simge(c, "gorevli", p - Vector2(0, 10) * bk, bk)
	if mi and not o.ic:   # peşindeki zombiler
		for q in o.zombi_yon.liste:
			if q.ch or (q.has("insan") and str(q.get("ai", "")) == "hostile"):
				var p := org + Vector2(q.x, q.z) * olcek
				c.draw_circle(p, 2.6, Color(0.1, 0.03, 0.02, 0.8))
				c.draw_circle(p, 1.7, Color("#ff4a34"))
	var od: Dictionary = o._bayrak.get("olum", {})
	if not od.is_empty() and str(od.b) == o.bolge:
		var op := org + Vector2(float(od.get("ax", od.x)), float(od.get("az", od.z))) * olcek
		c.draw_arc(op, 22.0 * olcek, 0.0, TAU, 28, Color(0.88, 0.28, 0.23, 0.9), 2.0)
		_simge(c, "mezar", op, bk)
	if not mi and yk >= 2.2:
		_adlar_ciz(c, org, olcek)
	var rb: Dictionary = o._bayrak.get("rqB", {})
	if int(o._bayrak.get("rq", 0)) == 1 and not rb.is_empty() and str(rb.k) == o.bolge and not o.ic:
		_hedef_ciz(c, org + Vector2(float(rb.x), float(rb.z)) * olcek, "hedef", Color("#ffd23f"), mi, bk)
	var ah: Vector2 = o.ana_hedef() if not o.ic else Vector2.INF
	if ah != Vector2.INF:
		_hedef_ciz(c, org + ah * olcek, "hedef", Color("#ffd23f"), mi, bk)
	if not isaret.is_empty():
		_hedef_ciz(c, org + Vector2(isaret.x, isaret.z) * olcek, "isaret", Color("#35d09a"), mi, bk)
	var pp := org + _yer() * olcek
	var yon := Vector2(o.fx, o.fz).normalized()
	if mi:
		_ok(c, pp, yon if yon.length() > 0.1 else Vector2.DOWN)
	else:
		_avatar(c, pp, maxf(12.0, 8.4 * lerpf(1.0, 1.5, (yk - 1.0) / 5.0)), yon)
		if not isaret.is_empty():
			var m := roundi(_yer().distance_to(Vector2(isaret.x, isaret.z)))
			_etiket(c, org + Vector2(isaret.x, isaret.z) * olcek - Vector2(0, 15), ("%s · %d m" % [isaret.ad, m]) if str(isaret.ad) != "" else "%d m" % m, 12, Color("#eafff5"), Color("#14533f"))


## Görev yeri ya da işaret. Mini haritanın dışında kalıyorsa kenarda, yönünü gösteren okla durur.
func _hedef_ciz(c: Control, p: Vector2, ad: String, renk: Color, mi: bool, bk: float) -> void:
	var m := c.size * 0.5
	var d := p - m
	if mi and d.length() > MINI * 0.5 - 9.0:
		var n := d.normalized()
		var t := Vector2(-n.y, n.x)
		var y := MINI * 0.5
		for w in [[-0.6, 6.0, 13.6, 9.0, Color("#1f1a17")], [2.8, 3.9, 11.8, 8.4, renk]]:   # uç, yarı en, kuyruk, çentik
			for sg in [-1.0, 1.0]:
				c.draw_colored_polygon(PackedVector2Array([m + n * (y - w[0]), m + n * (y - w[2]) + t * w[1] * sg, m + n * (y - w[3])]), w[4])
		_simge(c, ad, m + n * (y - 18.0))
		return
	var f := fmod(Time.get_ticks_msec() / 1100.0, 1.0)
	c.draw_arc(p, 6.0 + f * 8.0, 0.0, TAU, 24, Color(renk, 1.0 - f), 2.0)
	_simge(c, ad, p if ad != "isaret" else p + Vector2(2, -4) * bk, bk)


## Oyuncu: baktığı yöne dönen ok
func _ok(c: Control, p: Vector2, d: Vector2) -> void:
	var n := Vector2(-d.y, d.x)
	for w in [[8.0, Color("#1f1a17")], [5.6, Color("#fff6e0")]]:
		var b: float = w[0]
		c.draw_colored_polygon(PackedVector2Array([p + d * b * 1.05, p + n * b * 0.78 - d * b * 0.8, p - d * b * 0.32]), w[1])
		c.draw_colored_polygon(PackedVector2Array([p + d * b * 1.05, p - d * b * 0.32, p - n * b * 0.78 - d * b * 0.8]), w[1])


func _etiket(c: Control, p: Vector2, yazi: String, punto: int, renk: Color, zemin: Color) -> void:
	yazi = tr(yazi)
	var f := UI.HUD.yazi_tipi(800)
	var g := f.get_string_size(yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, punto).x
	var x := clampf(p.x - g * 0.5, 6.0, maxf(6.0, c.size.x - g - 6.0))
	var y := p.y if p.y > 18.0 else p.y + 34.0
	c.draw_rect(Rect2(x - 4, y - punto, g + 8, punto + 5), zemin)
	c.draw_string(f, Vector2(x, y), yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, punto, renk)


## Yakınlaşınca keşfedilen dükkân ve kurumların adı (üst üste binen yazılmaz)
func _adlar_ciz(c: Control, org: Vector2, olcek: float) -> void:
	var f := UI.HUD.yazi_tipi(800)
	var dolu: Array = []
	for b in o.bina_yon.liste:
		if b.get("nm") == null or str(b.nm) == "" or not _acik(float(b.dx), float(b.dz)):
			continue
		var g := f.get_string_size(tr(str(b.nm)), HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		var p := (org + Vector2(float(b.dx), float(b.dz)) * olcek - Vector2(g * 0.5, 9)).round()
		var r := Rect2(p - Vector2(2, 11), Vector2(g + 4, 15))
		if not Rect2(Vector2.ZERO, c.size).encloses(r) or dolu.any(func(q): return q.intersects(r)):
			continue
		dolu.append(r)
		c.draw_string_outline(f, p, tr(str(b.nm)), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 5, Color("#2a1a0c"))
		c.draw_string(f, p, tr(str(b.nm)), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#fff0cf"))


## web mapAvatar: koyu daire + beyaz halka, yüz, saç, mesleğe göre ceket/şapka, bakış yönünü gösteren ok
func _avatar(c: Control, pp: Vector2, fs: float, yon: Vector2) -> void:
	var r := fs / 2.0
	var mes: Dictionary = Oturum.MESLEKLER[Oturum.meslek_i]
	var ceket := Color(str(mes.ic))
	var ten := Color(Oturum.CILTLER[Oturum.cilt_i])
	var sac := Color(Oturum.SACLAR[Oturum.sac_i])
	c.draw_circle(pp, r * 1.15, Color(0.08, 0.085, 0.07, 0.85))
	c.draw_arc(pp, r * 1.15, 0.0, TAU, 28, Color.WHITE, 2.0)
	c.draw_rect(Rect2(pp + Vector2(-r * 0.78, r * 0.5), Vector2(r * 1.56, r * 0.58)), ceket)
	c.draw_circle(pp + Vector2(0, -r * 0.1), r * 0.5, ten)
	c.draw_arc(pp + Vector2(0, -r * 0.2), r * 0.52, PI, TAU, 14, sac, r * 0.34)
	if Oturum.meslek_id() != "isz":
		c.draw_arc(pp + Vector2(0, -r * 0.22), r * 0.56, PI, TAU, 14, ceket, r * 0.2)
		c.draw_rect(Rect2(pp + Vector2(-r * 0.7, -r * 0.26), Vector2(r * 1.4, r * 0.12)), ceket)
	c.draw_rect(Rect2(pp + Vector2(-r * 0.22, -r * 0.08), Vector2(r * 0.1, r * 0.1)), Color("#111111"))
	c.draw_rect(Rect2(pp + Vector2(r * 0.12, -r * 0.08), Vector2(r * 0.1, r * 0.1)), Color("#111111"))
	var d := yon if yon.length() > 0.01 else Vector2.DOWN
	var n := Vector2(-d.y, d.x)
	c.draw_colored_polygon(PackedVector2Array([pp + d * r * 1.55, pp + d * r * 1.15 + n * r * 0.28, pp + d * r * 1.15 - n * r * 0.28]), Color.WHITE)


func _mini_ciz() -> void:
	var c := mini_ic
	var r := Rect2(Vector2.ZERO, Vector2(MINI, MINI))
	c.draw_rect(r, Color("#8f7a52"))
	var olcek := MINI / (YARI * 2.0)
	var y := _yer()
	var org := r.size / 2.0 - y * olcek
	var kaynak := Rect2((y.x - YARI) * 2.0, (y.y - YARI) * 2.0, YARI * 4.0, YARI * 4.0)
	# haritanın dışı: kenar pikseli uzayıp çizgi çizgi görünmesin, koyu orman
	var ici := kaynak.intersection(Rect2(Vector2.ZERO, doku.get_size()))
	var orn := MINI / (YARI * 4.0)
	var hr := Rect2((ici.position - kaynak.position) * orn, ici.size * orn)
	if ici != kaynak:
		c.draw_rect(r, Color("#26301f"))
	if ici.has_area():
		c.draw_texture_rect_region(kroki, hr, Rect2(ici.position / doku.get_size() * kroki.get_size(), ici.size / doku.get_size() * kroki.get_size()), Color(0.95, 0.82, 0.6, 0.55))
		c.draw_texture_rect_region(doku, hr, ici)
	_isaretler(c, org, olcek, true)
	if not isaret.is_empty():   # işarete kalan yol
		var f := UI.HUD.yazi_tipi(900)
		var t := "%d m" % roundi(y.distance_to(Vector2(isaret.x, isaret.z)))
		var h: Vector2 = o.ana_hedef() if not o.ic else Vector2.INF   # yazı okların üstüne binmesin: güneyde ok varsa üste
		var gun := func(v: Vector2) -> bool: return v != Vector2.INF and (v - y).normalized().y > 0.6
		var p := Vector2((MINI - f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x) * 0.5, 17.0 if gun.call(h) or gun.call(Vector2(isaret.x, isaret.z)) else MINI - 7.0)
		c.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 5, Color("#1f1a17"))
		c.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#7ff0c4"))


func _tam_ciz() -> void:
	var c := harita_c
	var olcek := _tam_olcek()
	var en := float(o.veri.N) * olcek
	var org := -ykm * olcek
	var r := Rect2(org, Vector2(en, en))
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0.55, 0.45, 0.25, 0.16))
	# ince kareleme
	for k in range(1, 8):
		var q := en * k / 8.0
		c.draw_line(org + Vector2(q, 0), org + Vector2(q, en), Color(0.35, 0.23, 0.1, 0.13), 1.0)
		c.draw_line(org + Vector2(0, q), org + Vector2(en, q), Color(0.35, 0.23, 0.1, 0.13), 1.0)
	c.draw_texture_rect(kroki, r, false, Color(0.95, 0.82, 0.6, 0.5))
	c.draw_texture_rect(doku, r, false, Color(1.0, 0.97, 0.9, 0.95))
	_pusula(c, Vector2(c.size.x - 30, 46), 17.0)
	_isaretler(c, org, olcek, false)


func _cerceve_ciz(c: Control) -> void:
	var r := Rect2(Vector2.ZERO, c.size)
	c.draw_rect(r, MUREKKEP, false, 3.0)
	c.draw_rect(r.grow(-5.0), Color(MUREKKEP, 0.55), false, 1.0)
	for k in 16:   # kenarda siyah-beyaz ölçek çizgisi
		if k % 2 == 0:
			var g := c.size.x / 16.0
			c.draw_rect(Rect2(k * g, 0, g, 5), Color(MUREKKEP, 0.75))
			c.draw_rect(Rect2(k * g, c.size.y - 5, g, 5), Color(MUREKKEP, 0.75))


func _pusula(c: Control, m: Vector2, r: float) -> void:
	c.draw_circle(m, r + 3.0, Color(0.82, 0.72, 0.52, 0.85))
	c.draw_arc(m, r + 2.0, 0.0, TAU, 28, MUREKKEP, 1.5)
	for k in 4:
		var d := Vector2.UP.rotated(k * PI / 2.0)
		var n := Vector2(-d.y, d.x) * r * 0.24
		c.draw_colored_polygon(PackedVector2Array([m + d * r, m + n, m]), Color("#a3341f") if k == 0 else MUREKKEP)
		c.draw_colored_polygon(PackedVector2Array([m + d * r, m, m - n]), Color("#e8d5a6"))
	c.draw_string(UI.HUD.yazi_tipi(900), m + Vector2(-4, -r - 5), "K", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, MUREKKEP)


func _lejant_ciz(c: Control) -> void:
	var f := UI.HUD.yazi_tipi(700)
	var x := 2.0
	for l in [["hedef", "Görev"], ["gorevli", "İşi var"], ["kisi", "Kişi"], ["kasa", "Eşya"], ["haydut", "Haydut"], ["us", "Üs"]]:
		_simge(c, l[0], Vector2(x + 5, 10))
		c.draw_string(f, Vector2(x + 13, 14), tr(l[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, MUREKKEP)
		x += 13 + f.get_string_size(tr(l[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 9
	_simge(c, "isaret", Vector2(7, 29))
	c.draw_string(f, Vector2(17, 33), tr("Haritaya dokun, işaret koy. Üstüne dokun, kalksın."), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, MUREKKEP)


func _izgara_ciz(c: Control) -> void:
	var gx := c.size.x / 4.0
	var gy := c.size.y / 4.0
	var f := UI.HUD.yazi_tipi(800)
	var k0 := int(o.veri.key)
	for k in 16:
		var r := Rect2((k % 4) * gx + 2, (k >> 2) * gy + 2, gx - 4, gy - 4)
		var mevcut := k == k0
		var gor := gezilen.has(k) or mevcut
		if gor:
			c.draw_rect(r, Color(0.47, 0.52, 0.27, 0.75) if mevcut else Color(0.6, 0.48, 0.27, 0.55))
		else:
			c.draw_rect(r, Color(0.35, 0.23, 0.1, 0.1))
			var q := 6.0   # keşfedilmemiş: çapraz tarama
			while q < r.size.x + r.size.y:
				var a := Vector2(minf(q, r.size.x), maxf(0.0, q - r.size.x))
				var b := Vector2(maxf(0.0, q - r.size.y), minf(q, r.size.y))
				c.draw_line(r.position + a, r.position + b, Color(0.35, 0.23, 0.1, 0.16), 1.0)
				q += 7.0
		c.draw_rect(r, Color(MUREKKEP, 0.9 if gor else 0.45), false, 2.0 if gor else 1.0)
		var ad: String = tr(AD[k]) if gor else "?"
		var od2: Dictionary = o._bayrak.get("olum", {})
		if not od2.is_empty() and Oturum.BOLGELER.has(k) and Oturum.BOLGELER[k][0] == str(od2.b):
			c.draw_rect(r, Color(0.88, 0.28, 0.23, 0.3))
			ad += " ✖"
		var sat := ad.split(" ") if gor else PackedStringArray([ad])
		var punto := 12 if gor else 20
		var y0 := r.position.y + r.size.y / 2.0 - (sat.size() - 1) * 7.0 + punto * 0.36
		for s in sat.size():
			c.draw_string(f, Vector2(r.position.x, y0 + s * 14.0), sat[s], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 9 if sat[s].length() > 10 else punto, Color("#fff3d2") if mevcut else Color(MUREKKEP, 1.0 if gor else 0.5))
		if mevcut:   # kırmızı kalemle işaretli
			c.draw_arc(r.get_center(), r.size.x * 0.52, 0.2, TAU + 0.05, 30, Color("#b32c1b"), 2.5, true)


func durum() -> Dictionary:
	return {"gezilen": gezilen, "gez": Marshalls.raw_to_base64(gez.compress(FileAccess.COMPRESSION_DEFLATE)), "n": gez.size(), "isaret": isaret}


func yukle(d: Dictionary) -> void:
	gezilen = []   # JSON sayıları ondalıklı döner; tekrarları da at
	for g0 in d.get("gezilen", []):
		if not gezilen.has(int(g0)):
			gezilen.append(int(g0))
	isaret = d.get("isaret", {})
	var k0 := int(o.veri.key)
	if not gezilen.has(k0):
		gezilen.append(k0)
	var s: String = str(d.get("gez", ""))
	if s != "" and int(d.get("n", 0)) == gez.size():
		var g := Marshalls.base64_to_raw(s).decompress(gez.size(), FileAccess.COMPRESSION_DEFLATE)
		if g.size() == gez.size():
			gez = g
			for j in n_hucre:
				for i in n_hucre:
					if gez[j * n_hucre + i] != 0:
						resim.set_pixel(i, j, tamr.get_pixel(i, j))
			doku.update(resim)
