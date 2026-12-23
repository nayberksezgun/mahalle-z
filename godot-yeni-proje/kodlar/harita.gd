extends CanvasLayer
## Mini harita (sağ üst) + tam harita ekranı (dokununca): bölge çizimi, keşfedilen alan,
## NPC / kamp / yağma noktaları ve 4x4 bölge ızgarası.

const UI := preload("res://kodlar/ui.gd")
const AD := ["Sisli Koru", "Kurt Deresi", "Fabrika", "Panematikos", "Karanlık Koru", "Burgaz Adası", "Sessiz Vadi", "Korkuteli",
	"Çamlıbel", "Hapishane", "Belediye", "Yaban Tepe", "Yeşilköy", "Değirmendere", "Sarıkaya", "Sarnıç"]
const MINI := 104.0
const MUREKKEP := Color("#4a2f17")
const YARI := 22.0   # mini haritanın gösterdiği yarıçap (birim)

var o: Node3D
var n_hucre := 0
var gez: PackedByteArray          # keşfedilen hücreler (R2 x R2)
var gezilen: Array = []           # ziyaret edilen bölge anahtarları
var resim: Image
var doku: ImageTexture
var kroki: ImageTexture        # bölgenin tamamı, mürekkeple soluk çizim (keşfedilmese de görünür)
var mini: Control
var mini_ic: Control
var tam: Control
var harita_c: Control
var izgara_l: Label
var _t := 0.0
var _kirli := false


func _init() -> void:
	layer = 29
	process_mode = Node.PROCESS_MODE_ALWAYS


func kur(oyun: Node3D) -> void:
	o = oyun
	n_hucre = o.R2
	gez = PackedByteArray()
	gez.resize(n_hucre * n_hucre)
	resim = Image.create(n_hucre, n_hucre, false, Image.FORMAT_RGBA8)
	var kr := Image.create(n_hucre, n_hucre, false, Image.FORMAT_RGBA8)
	for j in n_hucre:
		for i in n_hucre:
			var k := j * n_hucre + i
			var c := Color(0.42, 0.46, 0.25)
			var m := Color(0.36, 0.25, 0.13, 0.0)
			if o.deniz[k] != 0:
				c = Color(0.25, 0.42, 0.47)
				m = Color(0.27, 0.42, 0.46, 0.75)
			elif o.engel[k] != 0:
				c = Color(0.27, 0.19, 0.11)
				m = Color(0.36, 0.25, 0.13, 0.6)
			kr.set_pixel(i, j, m)
			resim.set_pixel(i, j, Color(c.r, c.g, c.b, 0.0))
	doku = ImageTexture.create_from_image(resim)
	kroki = ImageTexture.create_from_image(kr)
	var k0 := int(o.veri.key)
	if not gezilen.has(k0):
		gezilen.append(k0)
	mini = Control.new()
	mini.anchor_left = 1.0
	mini.anchor_right = 1.0
	mini.offset_left = -MINI - 10
	mini.offset_right = -10
	mini.offset_top = 82
	mini.offset_bottom = 82 + MINI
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
	var yon_l: Array = []
	for yy in [["K", 0.5, 0.0], ["G", 0.5, 1.0], ["B", 0.0, 0.5], ["D", 1.0, 0.5]]:
		var l := UI.etiket(yy[0], 11, Color(0.93, 0.86, 0.68), 800)
		l.anchor_left = 1.0
		l.anchor_right = 1.0
		var cx := -MINI - 10 + MINI * float(yy[1])
		var cy := 82.0 + MINI * float(yy[2])
		var ix := 9.0 if yy[1] == 0.0 else (-9.0 if yy[1] == 1.0 else 0.0)
		var iy := 9.0 if yy[2] == 0.0 else (-9.0 if yy[2] == 1.0 else 0.0)
		l.offset_left = cx + ix - 8
		l.offset_right = cx + ix + 8
		l.offset_top = cy + iy - 9
		l.offset_bottom = cy + iy + 9
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(l)
		yon_l.append(l)
	var mx := UI.dugme("x", false, 24, 12)
	mx.anchor_left = 1.0
	mx.anchor_right = 1.0
	mx.offset_left = -MINI - 38
	mx.offset_right = -MINI - 12
	mx.offset_top = 80
	mx.offset_bottom = 104
	mx.custom_minimum_size = Vector2(24, 24)
	add_child(mx)
	var pill := UI.dugme("Harita", false, 30, 11)
	pill.anchor_left = 1.0
	pill.anchor_right = 1.0
	pill.offset_left = -80
	pill.offset_right = -10
	pill.offset_top = 82
	pill.offset_bottom = 112
	pill.visible = false
	add_child(pill)
	var gizle := func(g: bool) -> void:
		mini.visible = not g
		for yl in yon_l:
			yl.visible = not g
		mx.visible = not g
		pill.visible = g
		if o.dg_chip != null:
			o.dg_chip.offset_top = 120 if g else 192
	mx.pressed.connect(func() -> void: gizle.call(true))
	pill.pressed.connect(func() -> void: gizle.call(false))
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
	kagit.offset_left = -187
	kagit.offset_right = 187
	kagit.offset_top = -374
	kagit.offset_bottom = 342
	kagit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tam.add_child(kagit)
	izgara_l = _murekkep("Öğretici Alanı" if o.bolge == "ogretici" else AD[k0], 25, 900)
	izgara_l.position = Vector2(20, 22)
	izgara_l.size = Vector2(334, 32)
	izgara_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kagit.add_child(izgara_l)
	harita_c = Control.new()
	harita_c.position = Vector2(24, 62)
	harita_c.size = Vector2(326, 326)
	harita_c.clip_contents = true
	harita_c.draw.connect(_tam_ciz)
	kagit.add_child(harita_c)
	var cerceve := Control.new()
	cerceve.position = harita_c.position
	cerceve.size = harita_c.size
	cerceve.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cerceve.draw.connect(func() -> void: _cerceve_ciz(cerceve))
	kagit.add_child(cerceve)
	var lej := Control.new()
	lej.position = Vector2(24, 396)
	lej.size = Vector2(326, 22)
	lej.draw.connect(func() -> void: _lejant_ciz(lej))
	kagit.add_child(lej)
	var bb := _murekkep("Bölgeler", 17, 900)
	bb.position = Vector2(24, 426)
	kagit.add_child(bb)
	var iz := Control.new()
	iz.position = Vector2(24, 454)
	iz.size = Vector2(326, 236)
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
	kp.offset_left = -110
	kp.offset_right = 110
	kp.offset_top = 352
	kp.offset_bottom = 402
	kp.pressed.connect(kapat)
	tam.add_child(kp)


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
	var px: float = o.px
	var pz: float = o.pz
	var yar := 7.0
	var i0 := maxi(0, floori((px - yar) * 2.0))
	var i1 := mini(n_hucre - 1, ceili((px + yar) * 2.0))
	var j0 := maxi(0, floori((pz - yar) * 2.0))
	var j1 := mini(n_hucre - 1, ceili((pz + yar) * 2.0))
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var k := j * n_hucre + i
			if gez[k] == 0 and Vector2((i + 0.5) / 2.0 - px, (j + 0.5) / 2.0 - pz).length() < yar:
				gez[k] = 1
				var c := resim.get_pixel(i, j)
				resim.set_pixel(i, j, Color(c.r, c.g, c.b, 1.0))
				_kirli = true
	if _kirli:
		doku.update(resim)
		_kirli = false
	mini_ic.queue_redraw()


func _nokta(c: Control, x: float, z: float, merkez: Vector2, olcek: float, renk: Color, r: float) -> void:
	var ci := clampi(floori(x * 2.0), 0, n_hucre - 1)
	var cj := clampi(floori(z * 2.0), 0, n_hucre - 1)
	if gez[cj * n_hucre + ci] == 0:
		return
	var p := merkez + Vector2(x, z) * olcek
	if p.x < 2 or p.y < 2 or p.x > c.size.x - 2 or p.y > c.size.y - 2:
		return
	c.draw_circle(p, r, renk)


func _noktalar(c: Control, org: Vector2, olcek: float, r: float) -> void:
	var nh = o.nehir_yon
	if nh != null and nh.var_mi:
		var pts := PackedVector2Array()
		var q := 0
		while q < nh.sam.size():
			var a: Array = nh.sam[q]
			var ci := clampi(floori(float(a[0]) * 2.0), 0, n_hucre - 1)
			var cj := clampi(floori(float(a[1]) * 2.0), 0, n_hucre - 1)
			if float(a[0]) >= 0.0 and float(a[1]) >= 0.0 and gez[cj * n_hucre + ci] != 0:
				pts.append(org + Vector2(float(a[0]), float(a[1])) * olcek)
			else:
				if pts.size() > 1:
					c.draw_polyline(pts, Color("#3f7a96"), maxf(2.0, float(nh.sam[0][4]) * olcek), true)
				pts = PackedVector2Array()
			q += 2
		if pts.size() > 1:
			c.draw_polyline(pts, Color("#3f7a96"), maxf(2.0, float(nh.sam[0][4]) * olcek), true)
		if not nh.B.is_empty():
			var bp: Vector2 = org + Vector2(float(nh.B.x), float(nh.B.z)) * olcek
			if nh.asama() >= 5:
				c.draw_circle(bp, r * 1.2, Color("#c9a050"))
			else:   # kırık köprü: çarpı (kırmızı nokta haydut sanılıyordu)
				for sg in [-1.0, 1.0]:
					c.draw_line(bp - Vector2(r, r * sg) * 1.3, bp + Vector2(r, r * sg) * 1.3, Color("#7a1f12"), maxf(2.0, r * 0.6), true)
	for l in o.yagma_yon.liste:
		if l.full:
			_nokta(c, l.x, l.z, org, olcek, Color("#c98a1c"), r)
	for k in o.zombi_yon.KAMPLAR:
		if not o._bayrak.get(k.bayrak, 0):
			var y: Array = k.yer[0]
			_nokta(c, float(y[0]), float(y[1]), org, olcek, Color("#d9402b"), r * 1.5)
	for n in o.npc_yon.liste:
		_nokta(c, n.x, n.z, org, olcek, Color("#1f7fa8"), r * 1.4)
	var od: Dictionary = o._bayrak.get("olum", {})
	if not od.is_empty() and str(od.b) == o.bolge:
		var op := org + Vector2(float(od.get("ax", od.x)), float(od.get("az", od.z))) * olcek
		c.draw_arc(op, 22.0 * olcek, 0.0, TAU, 28, Color(0.88, 0.28, 0.23, 0.9), 2.0)
		c.draw_circle(op, maxf(2.0, r), Color(0.88, 0.28, 0.23, 0.35))
	var rb: Dictionary = o._bayrak.get("rqB", {})
	if int(o._bayrak.get("rq", 0)) == 1 and not rb.is_empty() and str(rb.k) == o.bolge and not o.ic:
		var rp := org + Vector2(float(rb.x), float(rb.z)) * olcek
		var ph := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 250.0)
		c.draw_arc(rp, (7.0 + ph * 5.0) * maxf(1.0, r / 2.0), 0.0, TAU, 24, Color(1.0, 0.85, 0.3, 0.95), 2.0)
		c.draw_circle(rp, r * 1.4, Color(1.0, 0.85, 0.3))
	var ah: Vector2 = o.ana_hedef() if not o.ic else Vector2.INF
	if ah != Vector2.INF:
		var hp := org + ah * olcek
		var h2 := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 250.0)
		c.draw_arc(hp, (7.0 + h2 * 5.0) * maxf(1.0, r / 2.0), 0.0, TAU, 24, Color(1.0, 0.85, 0.3, 0.95), 2.0)
		c.draw_circle(hp, r * 1.4, Color(1.0, 0.85, 0.3))
	var pp := org + Vector2(o.px, o.pz) * olcek
	_avatar(c, pp, maxf(10.0, r * 2.6), Vector2(o.fx, o.fz).normalized())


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
	c.draw_rect(Rect2(Vector2.ZERO, Vector2(MINI, MINI)), Color("#a08a5e"))
	var olcek := MINI / (YARI * 2.0)
	var org := Vector2(MINI, MINI) / 2.0 - Vector2(o.px, o.pz) * olcek
	var kaynak := Rect2((o.px - YARI) * 2.0, (o.pz - YARI) * 2.0, YARI * 4.0, YARI * 4.0)
	c.draw_texture_rect_region(kroki, Rect2(Vector2.ZERO, Vector2(MINI, MINI)), kaynak, Color(1, 1, 1, 0.6))
	c.draw_texture_rect_region(doku, Rect2(Vector2.ZERO, Vector2(MINI, MINI)), kaynak)
	_noktalar(c, org, olcek, 2.0)
	c.draw_arc(Vector2(MINI, MINI) / 2.0, MINI / 2.0 - 3.0, 0, TAU, 48, Color("#2a1b0d"), 7.0)
	c.draw_arc(Vector2(MINI, MINI) / 2.0, MINI / 2.0 - 2.5, 0, TAU, 48, Color("#8a5e30"), 2.0)


func _tam_ciz() -> void:
	var c := harita_c
	var en := c.size.x
	var olcek := en / float(o.veri.N)
	var r := Rect2(Vector2.ZERO, c.size)
	c.draw_rect(r, Color(0.55, 0.45, 0.25, 0.16))
	# ince kareleme
	for k in range(1, 8):
		var q := en * k / 8.0
		c.draw_line(Vector2(q, 0), Vector2(q, en), Color(0.35, 0.23, 0.1, 0.13), 1.0)
		c.draw_line(Vector2(0, q), Vector2(en, q), Color(0.35, 0.23, 0.1, 0.13), 1.0)
	var nh = o.nehir_yon
	if nh != null and nh.var_mi:
		var pts := PackedVector2Array()
		var q := 0
		while q < nh.sam.size():
			pts.append(Vector2(float(nh.sam[q][0]), float(nh.sam[q][1])) * olcek)
			q += 2
		if pts.size() > 1:
			c.draw_polyline(pts, Color(0.27, 0.42, 0.46, 0.5), maxf(2.0, float(nh.sam[0][4]) * 2.0 * olcek), true)
	c.draw_texture_rect(kroki, r, false, Color(1, 1, 1, 0.55))
	c.draw_texture_rect(doku, r, false, Color(1.0, 0.95, 0.85, 0.72))
	_noktalar(c, Vector2.ZERO, olcek, 3.2)
	_pusula(c, Vector2(en - 32, 48), 19.0)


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
	for l in [[Color("#1f7fa8"), "Kişi"], [Color("#c98a1c"), "Eşya"], [Color("#c23320"), "Haydut"], [Color("#ffd94d"), "Görev"], [MUREKKEP, "Bina, ağaç"]]:
		c.draw_circle(Vector2(x + 5, 11), 4.0, l[0])
		c.draw_string(f, Vector2(x + 13, 15), l[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, MUREKKEP)
		x += 13 + f.get_string_size(l[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 14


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
		var ad: String = AD[k] if gor else "?"
		var od2: Dictionary = o._bayrak.get("olum", {})
		if not od2.is_empty() and Oturum.BOLGELER.has(k) and Oturum.BOLGELER[k][0] == str(od2.b):
			c.draw_rect(r, Color(0.88, 0.28, 0.23, 0.3))
			ad += " ✖"
		var sat := ad.split(" ") if gor else PackedStringArray([ad])
		var punto := 12 if gor else 20
		var y0 := r.position.y + r.size.y / 2.0 - (sat.size() - 1) * 7.0 + punto * 0.36
		for s in sat.size():
			c.draw_string(f, Vector2(r.position.x, y0 + s * 14.0), sat[s], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, punto, Color("#fff3d2") if mevcut else Color(MUREKKEP, 1.0 if gor else 0.5))
		if mevcut:   # kırmızı kalemle işaretli
			c.draw_arc(r.get_center(), r.size.x * 0.52, 0.2, TAU + 0.05, 30, Color("#b32c1b"), 2.5, true)


func durum() -> Dictionary:
	return {"gezilen": gezilen, "gez": Marshalls.raw_to_base64(gez.compress(FileAccess.COMPRESSION_DEFLATE)), "n": gez.size()}


func yukle(d: Dictionary) -> void:
	gezilen = d.get("gezilen", gezilen)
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
						var c := resim.get_pixel(i, j)
						resim.set_pixel(i, j, Color(c.r, c.g, c.b, 1.0))
			doku.update(resim)
