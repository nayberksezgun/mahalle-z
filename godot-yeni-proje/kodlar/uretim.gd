extends Node
## Tezgâhta üretim: büyük aletler ve giysiler çekiçle dövülerek yapılır (kanta.gd _yap). Malzeme ancak iş bitince harcanır;
## yürürsen, vurursan ya da hasar alırsan iş yarım kalır, malzeme çantada durur.

const HUD := preload("res://kodlar/hud.gd")
const ESYA := preload("res://kodlar/esya.gd")
const EFEKT := preload("res://kodlar/efekt.gd")
const TUR := 0.58          # bir çekiç vuruşu
const VUR := 0.72          # turun neresinde iner
const METAL := ["demir", "celik", "disli", "boru", "civi", "bakir", "bosKonserve", "igne"]
const AHSAP := ["odun", "dal", "kalas", "kontrplak", "sap"]

var o: Node3D
var r: Dictionary = {}     # yapılan tarif
var son_f: Callable
var evre := 0              # 0 yok, 1 yürüyor, 2 çalışıyor, 3 bitti (alıyor)
var t := 0.0
var sure := 4.0
var yol: Array[Vector2] = []
var masa: Dictionary = {}
var yon := Vector2(0, 1)
var _vurus := 0
var _hasar := 0
var _kok: Node3D
var _golge_s: Sprite3D
var _urun: Sprite3D
var _parca: Array = []
var _bar: Control
var _ses_m: Array = []
var _metal := false        # dövülürken kor gibi parlar, soğudukça rengini bulur
var _kor := 0.0


static func buyuk(tarif: Dictionary) -> bool:
	return bool(tarif.tezgah) and str(tarif.tur) in ["alet", "gear"]


func kur(oyun: Node3D) -> void:
	o = oyun


func aktif() -> bool:
	return evre > 0


func basla(tarif: Dictionary, bitince: Callable) -> void:
	birak()
	masa = {}
	var bd := 99.0
	for y in o.insa_yon.yapilar:
		if y.k == "bench" and y.ic == o.ic:
			var d := Vector2(y.x - o.px, y.z - o.pz).length()
			if d < bd:
				bd = d
				masa = y
	if masa.is_empty():
		bitince.call()
		return
	r = tarif
	son_f = bitince
	_hasar = o.hasar_say
	_vurus = 0
	t = 0.0
	sure = TUR * roundf(clampf(2.6 + 0.32 * float(r.lvl), 3.4, 6.0) / TUR)
	# masanın iki uzun kenarından boş olanı; mümkünse arkası, tezgâh önde görünsün
	var a: float = (masa.node as Node3D).rotation.y
	var n := Vector2(sin(a), cos(a))
	var m := Vector2(masa.x, masa.z)
	var ad: Array = []
	for k in [n, -n, Vector2(n.y, -n.x), Vector2(-n.y, n.x)]:
		var p: Vector2 = m + k * (0.88 if absf(k.dot(n)) > 0.5 else 1.2)
		if o.bos_mu(p.x, p.y, 0.24):
			ad.append([p.y * 0.6 + p.distance_to(Vector2(o.px, o.pz)) * 0.25 + (0.0 if absf(k.dot(n)) > 0.5 else 1.5), p])
	ad.sort_custom(func(x, y): return x[0] < y[0])
	yol = []
	if not ad.is_empty():
		var h: Vector2 = ad[0][1]
		if not o.ic and Vector2(o.px, o.pz).distance_to(h) > 0.5:
			yol = o.inis_yon._yol_bul(Vector2(o.px, o.pz), h)
		yol.append(h)
	evre = 1
	_kur()


## Oyuncunun gideceği yön; joystick oynatılırsa iş bırakılır
func yuru(mx: float, mz: float) -> Vector2:
	if evre == 0:
		return Vector2(mx, mz)
	if Vector2(mx, mz).length() > 0.35 and (evre > 1 or t > 0.4):
		birak(true)
		return Vector2(mx, mz)
	if evre != 1:
		return Vector2.ZERO
	while yol.size() > 0 and yol[0].distance_to(Vector2(o.px, o.pz)) < (0.12 if yol.size() == 1 else 0.35):
		yol.pop_front()
	if yol.is_empty() or t > 6.0:
		evre = 2
		t = 0.0
		return Vector2.ZERO
	return (yol[0] - Vector2(o.px, o.pz)).normalized()


## Yarım bırak ya da temizle
func birak(haber := false) -> void:
	if evre == 0:
		return
	var yarim := evre < 3
	var f := son_f
	evre = 0
	r = {}
	if is_instance_valid(_kok):
		_kok.queue_free()
	if is_instance_valid(_bar):
		_bar.get_parent().queue_free()
	_parca.clear()
	o.oyuncu.atk_var = false
	if haber and yarim:
		o.ipucu("İş yarım kaldı. Malzemen çantanda duruyor.")
	elif haber:   # iş bitmişti, eşyayı almadan yürüdü: yine de çantaya girer
		f.call()


func _sprite(id: String, boy: float) -> Sprite3D:
	var s := Sprite3D.new()
	var tx: Texture2D = ESYA.ikon(id)
	s.texture = tx
	if tx != null:
		s.pixel_size = boy / maxf(1.0, tx.get_width())
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.shaded = false
	return s


func ikon_id() -> String:
	return str(r.sonuc) if r.tur != "gear" else "g_%s%d" % [r.sonuc, int(r.adet)]


func _kur() -> void:
	_kok = Node3D.new()
	o.add_child(_kok)
	_kok.position = Vector3(masa.x, 1.0, masa.z)
	# malzemeler masaya dizilir, vurdukça ortadaki ürüne karışır
	var i := 0
	var n: int = r.req.size()
	for k in r.req:
		var s := _sprite(str(k), 0.42)
		s.rotation.x = -PI / 2.0
		s.rotation.y = randf_range(-0.5, 0.5)
		var a: float = lerpf(-0.52, 0.52, (i + 0.5) / float(n))
		s.position = Vector3(a, 0.05 + i * 0.004, 0.16 if i % 2 == 0 else -0.14).rotated(Vector3.UP, (masa.node as Node3D).rotation.y)
		s.visible = false
		_kok.add_child(s)
		_parca.append(s)
		i += 1
	_golge_s = _sprite(ikon_id(), 0.66)
	_golge_s.modulate = Color(0.30, 0.22, 0.16)
	_golge_s.rotation.x = -0.87
	_golge_s.position = Vector3(0, 0.30, 0.02)
	_golge_s.visible = false
	_kok.add_child(_golge_s)
	_urun = _sprite(ikon_id(), 0.66)
	_urun.rotation.x = -0.87
	_urun.position = Vector3(0, 0.31, 0.035)
	_urun.region_enabled = true
	_urun.visible = false
	_kok.add_child(_urun)
	_ses_m = []
	for k in r.req:
		_ses_m.append("bmetal" if str(k) in METAL else ("bwood" if str(k) in AHSAP else "cali"))
	_metal = "bmetal" in _ses_m
	_kor = 0.0
	# üstte dolan tahta çubuk
	var cl := CanvasLayer.new()
	cl.layer = 12
	o.add_child(cl)
	_bar = Control.new()
	_bar.size = Vector2(150, 46)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.visible = false
	cl.add_child(_bar)
	var ctx := HUD.parca("yukleme")
	var f := HUD.yazi_tipi(800)
	var ad: String = r.ad
	_bar.draw.connect(func() -> void:
		var g := f.get_string_size(ad, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		_bar.draw_string_outline(f, Vector2(75 - g / 2.0, 14), ad, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 5, Color("#1c120c"))
		_bar.draw_string(f, Vector2(75 - g / 2.0, 14), ad, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#f4e6c8"))
		_bar.draw_texture(ctx, Vector2(12, 22))
		var u := clampf(t / sure, 0.0, 1.0) if evre == 2 else 1.0
		var w := roundf(115.0 * u)
		_bar.draw_rect(Rect2(17, 27, w, 7), Color("#e8963a"))
		_bar.draw_rect(Rect2(17, 27, w, 2), Color("#ffc878"))
		_bar.draw_rect(Rect2(17, 33, w, 1), Color("#a55f20")))


func _dilim(u: float) -> void:   # ürün aşağıdan yukarı belirir
	var tx := _urun.texture
	if tx == null:
		return
	var H := tx.get_height()
	var h := clampi(roundi(H * u), 0, H)
	_urun.visible = h > 0
	_urun.region_rect = Rect2(0, H - h, tx.get_width(), h)
	_urun.offset = Vector2(0, -(H - h) / 2.0)


## Her kare; true dönerse kol duruşunu bu dosya veriyor
func poz() -> bool:
	if evre < 2:
		return false
	o.oyuncu.iki_el = false
	o.oyuncu.atk_var = true
	o.oyuncu.atk_y = -0.12
	o.oyuncu.atk_z = 0.0
	if evre == 3:   # çekici bırakır, eşyayı masadan alır
		o.oyuncu.tool_id = ""
		o.oyuncu.atk = lerpf(-0.78, -1.15, sin(clampf(t / 0.9, 0.0, 1.0) * PI))
		return true
	o.oyuncu.tool_id = "cekic"
	o.oyuncu.gun_a = 0.35
	var u := fposmod(t, TUR) / TUR
	if u < VUR - 0.16:
		o.oyuncu.atk = lerpf(-0.95, -2.35, smoothstep(0.0, VUR - 0.16, u))
	elif u < VUR:
		o.oyuncu.atk = lerpf(-2.35, -0.78, pow((u - VUR + 0.16) / 0.16, 2.0))
	else:
		o.oyuncu.atk = lerpf(-0.78, -0.95, (u - VUR) / (1.0 - VUR))
	return true


func kare(dt: float) -> void:
	o.kamera_yak = lerpf(o.kamera_yak, 0.56 if evre >= 2 else 1.0, 1.0 - exp(-dt * 4.0))
	if evre == 0:
		return
	if o.olu or not is_instance_valid(masa.get("node")) or masa.ic != o.ic:
		birak()
		return
	if o.hasar_say != _hasar and evre < 3:
		birak(true)
		return
	var once := t
	t += dt
	if evre == 1:
		return
	var d := Vector2(masa.x - o.px, masa.z - o.pz)
	if d.length() > 0.05:
		o.fx = d.normalized().x
		o.fz = d.normalized().y
	_bar.visible = evre == 2
	var e: Vector2 = o.cam.unproject_position(Vector3(o.px, 2.55, o.pz))
	_bar.position = (e - Vector2(75, 44)).round()
	_bar.queue_redraw()
	if evre == 2:
		for i in _parca.size():
			if not _parca[i].visible and t > 0.10 * i:
				_parca[i].visible = true
				_parca[i].scale = Vector3.ONE * 1.5
				Ses.cal("place", 0.35)
			_parca[i].scale = _parca[i].scale.move_toward(Vector3.ONE * (1.0 - 0.9 * smoothstep(0.45, 0.95, t / sure)), dt * 4.0)
			if t > sure * 0.93:
				_parca[i].visible = false
		_golge_s.visible = t > 0.35
		_kor = maxf(0.0, _kor - dt * 2.2)
		if _metal:
			var sog := smoothstep(0.55, 1.0, t / sure)
			_urun.modulate = Color(1.0, 0.62, 0.36).lerp(Color.WHITE, sog) * (1.0 + _kor * 0.9 * (1.0 - sog))
		if int((once + TUR * (1.0 - VUR)) / TUR) != int((t + TUR * (1.0 - VUR)) / TUR):
			_vur()
		if t >= sure:
			_bitir()
	else:
		# sessiz bitiş: eşya masada bir an durur, sonra karakter alır
		var u := smoothstep(0.45, 0.9, t)
		var el := Vector3(o.px + o.fx * 0.25, 1.15, o.pz + o.fz * 0.25) - _kok.position
		_urun.position = Vector3(0, 0.31, 0.035).lerp(el, u)
		_urun.scale = Vector3.ONE * maxf(0.01, 1.0 - 0.95 * u)
		if t > 0.95:
			var f := son_f
			birak()
			f.call()


func _vur() -> void:
	_vurus += 1
	_kor = 1.0
	_dilim(clampf(t / sure, 0.0, 1.0))
	var s: String = _ses_m[_vurus % _ses_m.size()]
	Ses.cal("bmetal" if s == "bmetal" else s, 0.75)
	var p := Vector3(masa.x, 1.18, masa.z)
	if s == "bmetal":
		EFEKT.patla(o, p.x, p.z, Color("#ffd070"), 11, p.y, 3.4, 0.045, 0.42, 9.0)
		EFEKT.patla(o, p.x, p.z, Color("#ff8a2a"), 6, p.y, 2.4, 0.05, 0.35, 8.0)
	elif s == "bwood":
		EFEKT.patla(o, p.x, p.z, Color("#d8ac6c"), 9, p.y, 2.3, 0.07, 0.55, 7.0)
	else:
		EFEKT.patla(o, p.x, p.z, Color("#cbb998"), 7, p.y, 1.5, 0.06, 0.55, 4.0)
	o.sarsinti = maxf(o.sarsinti, 0.035)
	_golge_s.position.y = 0.24
	_urun.position.y = 0.25
	var tw := _kok.create_tween()
	tw.set_parallel(true)
	tw.tween_property(_golge_s, "position:y", 0.30, 0.16)
	tw.tween_property(_urun, "position:y", 0.31, 0.16)
	o.zombi_yon.ses(o.px, o.pz, 7.0)


func _bitir() -> void:
	evre = 3
	t = 0.0
	_dilim(1.0)
	_urun.modulate = Color.WHITE
	_golge_s.visible = false
	for p in _parca:
		p.visible = false
