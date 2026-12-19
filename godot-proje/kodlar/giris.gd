extends Node
## Yeni oyun açılışı (web: startGame / introVerify / oyun içi "intro" durumu).
## Önce helikopter kesiti üstünde Kurt-1 ile konuşma, sonra kesit + telsiz altyazıları, sonra halatla iniş.

const HUD := preload("res://kodlar/hud.gd")
const DIYALOG := preload("res://kodlar/diyalog.gd")
const KESIT := preload("res://kodlar/kesit.gd")
const HELI_H := 5.0

var o: Node3D
var aktif := true
var k := 0.0            # web: introK (0..1), T = k * 12 sn
var donuk := true       # web: window.IVH (konuşma sürerken zaman durur)
var dondur_test := false
var T := 0.0
var heli_t := 0.0
var heli_x := 0.0
var heli_z := 0.0
var th := 0.0
var heli_var := true

var cl: CanvasLayer
var kes_kok: ColorRect
var kesit: Control
var portre: Control
var cap_kutu: VBoxContainer
var cap_b: Label
var cap_s: Label
var cap_sg := "-"
var cap_a := 1.0
var cap_hedef := 1.0
var kes_a := 1.0
var diyalog: CanvasLayer
var heli_spr: Sprite3D
var halat: MeshInstance3D
var kareler: Array = []


func kur(oyun: Node3D) -> void:
	o = oyun
	Oturum.giris = false
	heli_x = o.px
	heli_z = o.pz
	o.py = HELI_H
	o.arayuz_kok.visible = false
	o.hud.kok.visible = false
	o.duraklat.visible = false
	o.canta_ui.visible = false
	if o.admin_n:
		o.admin_n.visible = false
	_arayuz()
	_heli_kur()
	diyalog = DIYALOG.new()
	add_child(diyalog)
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--gt="):
			k = float(a.substr(5)) / 12.0
			donuk = false
			dondur_test = "--gfreeze" in args
	if k <= 0.0 and not ("--gt=0" in args):
		get_tree().create_timer(0.5).timeout.connect(_konusma)
	if "--gshot" in args:
		get_tree().create_timer(1.2).timeout.connect(o._ekran_kaydet)


func _arayuz() -> void:
	cl = CanvasLayer.new()
	cl.layer = 12
	add_child(cl)
	kes_kok = ColorRect.new()
	kes_kok.color = Color.BLACK
	kes_kok.set_anchors_preset(Control.PRESET_FULL_RECT)
	kes_kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(kes_kok)
	kesit = KESIT.new()
	kesit.set_anchors_preset(Control.PRESET_FULL_RECT)
	kes_kok.add_child(kesit)
	# pilot portresi (web: #hpt)
	var pk := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#2a3a30")
	sb.set_border_width_all(2)
	sb.border_color = Color(0, 0, 0, 0.53)
	pk.add_theme_stylebox_override("panel", sb)
	pk.position = Vector2(24, 0)
	pk.anchor_top = 0.62
	pk.anchor_bottom = 0.62
	pk.offset_top = -72
	pk.offset_left = 24
	pk.custom_minimum_size = Vector2(64, 64)
	var tr := TextureRect.new()
	var at := AtlasTexture.new()
	at.atlas = load("res://varliklar/giris/pilot.png")
	at.region = Rect2(2, 0, 16, 16)
	tr.texture = at
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.custom_minimum_size = Vector2(64, 64)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pk.add_child(tr)
	pk.visible = false
	cl.add_child(pk)
	portre = pk
	# altyazı
	cap_kutu = VBoxContainer.new()
	cap_kutu.anchor_left = 0.0
	cap_kutu.anchor_right = 1.0
	cap_kutu.anchor_top = 0.62
	cap_kutu.anchor_bottom = 0.62
	cap_kutu.offset_left = 20
	cap_kutu.offset_right = -20
	cap_kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap_b = _cap_yazi(17, 900, Color("#f4ecd6"))
	cap_s = _cap_yazi(13, 600, Color("#d8cfb8"))
	cap_b.text = "1. Gün"
	cap_s.text = "Sessiz Vadi"
	cap_kutu.add_child(cap_b)
	cap_kutu.add_child(cap_s)
	cl.add_child(cap_kutu)


func _cap_yazi(boy: int, kalin: int, renk: Color) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font", HUD.yazi_tipi(kalin))
	l.add_theme_font_size_override("font_size", boy)
	l.add_theme_color_override("font_color", renk)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l


func _heli_kur() -> void:
	for i in 3:
		kareler.append(load("res://varliklar/giris/heli%d.png" % i))
	heli_spr = Sprite3D.new()
	heli_spr.texture = kareler[0]
	heli_spr.pixel_size = 6.0 / 96.0
	heli_spr.offset = Vector2(-8, 1)
	heli_spr.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	heli_spr.shaded = false
	heli_spr.double_sided = true
	heli_spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	heli_spr.visible = false
	o.add_child(heli_spr)
	halat = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.03, 1.0, 0.03)
	halat.mesh = bm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color.WHITE
	halat.material_override = m
	halat.visible = false
	o.add_child(halat)


func _konusma() -> void:
	## web: introVerify (Kurt-1 ile kimlik doğrulama)
	var K := "KURT-1 · PİLOT"
	var P := Oturum.ad.to_upper()
	var j: Dictionary = Oturum.meslek()
	var kilif: String = "Hiçbir meslek yazmamışsın… Gerçi dikkat çekmemenin en sade yolu bu." if j.id == "isz" else (j.n + "… Kılıfın sağlam görünüyor. Yine de gerçek ajan kimliğini asla yanında taşıma.")
	var L := [
		[K, "Hermes-1 hattı kapandı. İniş noktasının üzerindeyiz, halatı hazırladım. Ekrana düşen yeni dosyana baktım… Demek içeride artık " + Oturum.ad + " olarak bilineceksin?"],
		[P, "Evet, sahte kaydım tamam."],
		[K, kilif],
		[P, "Atlas’ın son sinyali tam olarak nereden gelmiş?"],
		[K, "Vadinin içinden, ama tam koordinat yok. Yalnız alçalırken kuzey tarafında duman gördüm. Orada sağ kalanlar olabilir, önce onlara sor."],
		[K, "Ben burada asılı kalamam, rotor sesi bütün sürüleri buraya çeker. Yere inince bölgedeki karıştırıcılar yüzünden telsiz de kesilecek. Artık tek başınasın."],
	]
	diyalog.dizi(L, func() -> void:
		diyalog.soyle(K, "Kardeşini bul ve sağ salim dön. Hazırsan halatı sallıyorum.", [["Hazırım, indir beni.", func() -> void: donuk = false]], Callable()), 0)


func kare(dt: float) -> void:
	if not donuk and not dondur_test:
		k += dt / 12.0 / (2.4 if k * 12.0 < 5.0 else 1.0)
	T = k * 12.0
	var t2 := maxf(0.0, T - 5.0)
	if donuk:
		kesit.T = fposmod(Time.get_ticks_msec() / 1000.0, 1.5)
		kes_a = 1.0
		kes_kok.visible = true
		heli_t = 0.0
	else:
		kesit.T = T
		heli_t = t2
		var hedef := 1.0 if T < 4.6 else 0.0
		kes_a = move_toward(kes_a, hedef, dt / 0.7)
		kes_kok.modulate.a = kes_a
		kes_kok.visible = T < 5.2 or kes_a > 0.01
		if T > 6.0:
			kes_kok.visible = false
		portre.visible = T >= 1.7 and T < 5.0
	if donuk:
		kes_kok.modulate.a = 1.0
	# halatla iniş
	var kk := clampf((t2 - 0.6) / 4.2, 0.0, 1.0)
	o.py = HELI_H * (1.0 - kk * kk * (3.0 - 2.0 * kk))
	if heli_var and t2 > 0.0 and o.py > 0.02:
		var hy_: float = HELI_H + 1.8 + sin(t2 * 2.0) * 0.08
		var ln: float = hy_ - (o.py + 1.95)
		th = sin(t2 * 1.7) * 0.09 * (1.0 - kk * 0.6)
		o.px = heli_x + ln * sin(th)
		o.walk = t2 * 3.2
		o.fx = 0.0
		o.fz = -1.0
	else:
		th = 0.0
		o.px = heli_x
	o.mv = 0.0
	_altyazi()
	_heli_goster()
	if not donuk and k >= 1.0:
		bitir()


func _altyazi() -> void:
	var sg := "a"
	if donuk:
		sg = "g"
	elif T >= 9.0:
		sg = "e"
	elif T >= 5.0:
		sg = "d"
	elif T >= 3.4:
		sg = "c"
	elif T >= 1.7:
		sg = "b"
	if sg != cap_sg:
		cap_sg = sg
		match sg:
			"g":
				cap_b.text = "1. Gün"
				cap_s.text = "Sessiz Vadi"
				cap_hedef = 1.0
			"a":
				cap_b.text = "Kurt-1 · telsiz"
				cap_s.text = "Vadiye yaklaşıyoruz. Bırakma noktasına on saniye."
				cap_hedef = 1.0
			"b":
				cap_b.text = "Kurt-1 · telsiz"
				cap_s.text = "Karıştırıcı açık. Yere inince cevap veremezsin."
				cap_hedef = 1.0
			"e":
				cap_b.text = "Elinde hiçbir şey yok"
				cap_s.text = "Yerdeki dal ve taşlarla başla."
				cap_hedef = 1.0
			_:
				cap_hedef = 0.0
	cap_a = move_toward(cap_a, cap_hedef, get_process_delta_time() * 3.0)
	cap_kutu.modulate.a = cap_a


func _heli_goster() -> void:
	if heli_spr == null:
		return
	var goster := heli_var and not (aktif and heli_t <= 0.0)
	heli_spr.visible = goster
	var rope := goster and heli_t < 5.7
	halat.visible = rope
	if not goster:
		return
	var t := heli_t
	var oo := maxf(0.0, t - 5.6)
	var hy := HELI_H + 1.8 + oo * 2.6 + sin(t * 2.0) * 0.08
	var hx := heli_x + oo * oo * 1.4
	var hz := heli_z - oo * 0.8
	heli_spr.position = Vector3(hx, hy, hz)
	heli_spr.texture = kareler[int(t * 14.0) % 3]
	heli_spr.modulate.a = maxf(0.0, 10.0 - t) if t > 9.0 else 1.0
	if rope:
		var ln: float = maxf(0.1, hy - (o.py + 1.95))
		halat.transform = Transform3D(Basis(Vector3.BACK, th), Vector3(hx, hy, hz)) * Transform3D(Basis.from_scale(Vector3(1, ln, 1)), Vector3(0, -ln / 2.0, 0))


func bitir() -> void:
	aktif = false
	kes_kok.visible = false
	portre.visible = false
	cap_hedef = 0.0
	cap_kutu.visible = false
	o.arayuz_kok.visible = true
	o.hud.kok.visible = true
	o.duraklat.visible = true
	o.canta_ui.visible = true
	if o.admin_n:
		o.admin_n.visible = true
	o.py = 0.0
	o.golge.visible = true
	o.px = heli_x
	o.fx = 0.0
	o.fz = 1.0
	if heli_t < 5.6:
		heli_t = 5.6
	var j: Dictionary = Oturum.meslek()
	o.aletler.append({"id": "tabanca", "dur": 0.0})
	o.pusu_yon.basla()
	o.envanter["sarjor"] = 2
	get_tree().create_timer(2.6).timeout.connect(func() -> void: o.ipucu("Tabanca: 2 şarjör. Zombilere ateş et!"))
	get_tree().create_timer(0.7).timeout.connect(func() -> void: o.ipucu("Vadi… Telsiz sustu. Önce hayatta kalmalıyım."))
	get_tree().create_timer(4.5).timeout.connect(func() -> void: o.hud.duyur("%s · %s" % [j.n, j.ab], j.abd, 3.2))


func _process(dt: float) -> void:
	if aktif:
		return
	heli_t += dt
	if heli_t > 10.0:
		heli_var = false
		heli_spr.visible = false
		halat.visible = false
		set_process(false)
		return
	_heli_goster()
