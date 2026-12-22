extends CanvasLayer
## Mini harita (sağ üst) + tam harita ekranı (dokununca): bölge çizimi, keşfedilen alan,
## NPC / kamp / yağma noktaları ve 4x4 bölge ızgarası.

const UI := preload("res://kodlar/ui.gd")
const AD := ["Sisli Koru", "Kurt Deresi", "Fabrika", "Panematikos", "Karanlık Koru", "Burgaz Adası", "Sessiz Vadi", "Korkuteli",
	"Çamlıbel", "Hapishane", "Belediye", "Yaban Tepe", "Yeşilköy", "Değirmendere", "Sarıkaya", "Sarnıç"]
const MINI := 104.0
const YARI := 22.0   # mini haritanın gösterdiği yarıçap (birim)

var o: Node3D
var n_hucre := 0
var gez: PackedByteArray          # keşfedilen hücreler (R2 x R2)
var gezilen: Array = []           # ziyaret edilen bölge anahtarları
var resim: Image
var doku: ImageTexture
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
	for j in n_hucre:
		for i in n_hucre:
			var k := j * n_hucre + i
			var c := Color(0.30, 0.37, 0.22)
			if o.deniz[k] != 0:
				c = Color(0.2, 0.36, 0.52)
			elif o.engel[k] != 0:
				c = Color(0.16, 0.14, 0.11)
			resim.set_pixel(i, j, Color(c.r, c.g, c.b, 0.0))
	doku = ImageTexture.create_from_image(resim)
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
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 14
	v.offset_right = -14
	v.offset_top = 40
	v.offset_bottom = -20
	v.add_theme_constant_override("separation", 8)
	tam.add_child(v)
	var b := UI.etiket("Öğretici Alanı" if o.bolge == "ogretici" else AD[k0], 22, UI.KREM, 900)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	izgara_l = b
	v.add_child(b)
	harita_c = Control.new()
	harita_c.custom_minimum_size = Vector2(360, 360)
	harita_c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	harita_c.draw.connect(_tam_ciz)
	v.add_child(harita_c)
	var iz := Control.new()
	iz.custom_minimum_size = Vector2(360, 128)
	iz.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	iz.draw.connect(func() -> void: _izgara_ciz(iz))
	v.add_child(iz)
	var kp := UI.dugme("Kapat", true)
	kp.pressed.connect(kapat)
	v.add_child(kp)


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
			c.draw_circle(bp, r * 1.2, Color("#c9a050") if nh.asama() >= 5 else Color("#d9402b"))
	for l in o.yagma_yon.liste:
		if l.full:
			_nokta(c, l.x, l.z, org, olcek, Color("#d8c070"), r)
	for k in o.zombi_yon.KAMPLAR:
		if not o._bayrak.get(k.bayrak, 0):
			var y: Array = k.yer[0]
			_nokta(c, float(y[0]), float(y[1]), org, olcek, Color("#d9402b"), r * 1.5)
	for n in o.npc_yon.liste:
		_nokta(c, n.x, n.z, org, olcek, Color("#4fc3f7"), r * 1.4)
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
	c.draw_rect(Rect2(Vector2.ZERO, Vector2(MINI, MINI)), Color(0.06, 0.05, 0.04, 0.78))
	var olcek := MINI / (YARI * 2.0)
	var org := Vector2(MINI, MINI) / 2.0 - Vector2(o.px, o.pz) * olcek
	var kaynak := Rect2((o.px - YARI) * 2.0, (o.pz - YARI) * 2.0, YARI * 4.0, YARI * 4.0)
	c.draw_texture_rect_region(doku, Rect2(Vector2.ZERO, Vector2(MINI, MINI)), kaynak)
	_noktalar(c, org, olcek, 2.0)
	c.draw_arc(Vector2(MINI, MINI) / 2.0, MINI / 2.0 - 2.0, 0, TAU, 48, Color("#14110d"), 4.0)


func _tam_ciz() -> void:
	var c := harita_c
	var n := float(o.veri.N)
	var olcek := 360.0 / n
	c.draw_rect(Rect2(Vector2.ZERO, Vector2(360, 360)), Color(0.06, 0.05, 0.04))
	c.draw_texture_rect(doku, Rect2(Vector2.ZERO, Vector2(360, 360)), false)
	_noktalar(c, Vector2.ZERO, olcek, 3.0)
	c.draw_rect(Rect2(Vector2.ZERO, Vector2(360, 360)), Color("#14110d"), false, 3.0)


func _izgara_ciz(c: Control) -> void:
	var kare := 90.0
	var f := ThemeDB.fallback_font
	var k0 := int(o.veri.key)
	for k in 16:
		var x := (k % 4) * kare
		var y := (k >> 2) * 32.0
		var r := Rect2(x + 1, y + 1, kare - 2, 30)
		var mevcut := k == k0
		var gor := gezilen.has(k)
		var col := Color("#6e9a3a") if mevcut else (Color("#3a3328") if gor else Color(0.12, 0.1, 0.08))
		c.draw_rect(r, col)
		c.draw_rect(r, Color("#14110d"), false, 2.0)
		var ad: String = AD[k] if (gor or mevcut) else "?"
		var od2: Dictionary = o._bayrak.get("olum", {})
		if not od2.is_empty() and Oturum.BOLGELER.has(k) and Oturum.BOLGELER[k][0] == str(od2.b):
			c.draw_rect(r, Color(0.88, 0.28, 0.23, 0.35))
			ad += " ✖"
		c.draw_string(f, Vector2(x + 4, y + 20), ad, HORIZONTAL_ALIGNMENT_LEFT, kare - 8, 11, Color("#f1e8d6"))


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
