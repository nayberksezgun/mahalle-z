extends CanvasLayer
## Fabrika makine panosu: kazan basıncı, mıknatıslı vinç, fırın vanaları, döküm, pres. İş bitince son.call() çağrılır.
## Resimler: varliklar/arayuz/hud/mk_*.png (uretim-araclari/makine_pano.py)
const HUD := preload("res://kodlar/hud.gd")
const UI := preload("res://kodlar/ui.gd")
const BAS := {"basinc": "KAZAN", "vinc": "MIKNATISLI VİNÇ", "vana": "YÜKSEK FIRIN", "dokum": "DÖKÜM", "pres": "DEV PRES"}
const NE := {"basinc": "Basılı tut, ibreyi yeşilde tut", "vinc": "Mıknatıs yığının üstündeyken bas", "vana": "Sırayı izle, aynısını çevir", "dokum": "Basılı tut, çizgiye gelince bırak", "pres": "İşaret yeşildeyken vur"}
const YESIL := Color("#5fae4a")
const TURUNCU := Color("#ff9a2c")
const KREM := Color("#ffe9b0")
var o: Node3D
var tur := ""
var son: Callable
var olay: Callable            # (ad, değer): 3 boyutlu makineyi oynatır (celik.gd)
var _c: Control
var _t := 0.0
var _bas := false
var _yazi := ""
var _yazi_t := 0.0
var _bitti := 0.0
var p := 0.0
var ilerleme := 0.0
var _tas := 0.0
var _yon := 1.0
var _in := -1.0
var hedef := [-0.62, 0.12, 0.72]
var _yuk := false
var sira: Array = []
var _goster := 0
var _gt := 0.0
var _gir := 0
var tur_no := 0
var kalip := [0.0, 0.0, 0.0]
var ki := 0
var vur := 0
var _bolge := 0.5
var _dn := -1
var _res := {}


func kur(oyun: Node3D, t: String, bitince: Callable, ol: Callable) -> void:
	o = oyun
	tur = t
	son = bitince
	olay = ol
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	_c = Control.new()
	_c.set_anchors_preset(Control.PRESET_FULL_RECT)
	_c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_c.gui_input.connect(_girdi)
	_c.draw.connect(_ciz)
	add_child(_c)
	var x := UI.carpi(func() -> void: _kapan(false))
	x.position = Vector2(_kose().x + 344 - x.custom_minimum_size.x - 4, _kose().y - x.custom_minimum_size.y - 6)
	add_child(x)
	if tur == "vana":
		_yeni_sira()
	_soyle(NE[tur], 3.0)


func _kose() -> Vector2:
	var s := _c.get_viewport_rect().size
	return Vector2(roundf(s.x / 2.0) - 172.0, s.y - 330.0)


func _kapan(tamam: bool) -> void:
	get_tree().paused = false
	olay.call("son", 1.0 if tamam else 0.0)
	queue_free()
	if tamam:
		son.call()


func _soyle(s: String, sure := 1.4) -> void:
	_yazi = s
	_yazi_t = sure


func _tamam() -> void:
	if _bitti > 0.0:
		return
	_bitti = 1.0
	_soyle("TAMAM", 2.0)
	Ses.cal("gorevTamam", 0.7)
	Oturum.titre(40, 0.5)


func _girdi(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_dokun(e.pressed, e.position)


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.keycode == KEY_SPACE and not e.echo:
		_dokun(e.pressed, Vector2.INF)


func _dokun(basildi: bool, yer: Vector2) -> void:
	if _bitti > 0.0:
		return
	_bas = basildi
	if tur == "vana":
		if basildi and _goster < 0 and yer != Vector2.INF:
			for i in 4:
				if _vana_yeri(i).grow(6).has_point(yer):
					_cevir(i)
		elif not basildi:
			_dn = -1
		return
	if not basildi:
		if tur == "dokum":
			_birak()
		return
	match tur:
		"vinc":
			if _in < 0.0:
				_in = 0.0
				Ses.cal("agirKapi", 0.35, 1.4)
		"pres":
			_vurus()


func _process(dt: float) -> void:
	_t += dt
	_yazi_t -= dt
	if _bitti > 0.0:
		_bitti -= dt
		if _bitti <= 0.0:
			_kapan(true)
			return
	else:
		match tur:
			"basinc": _basinc(dt)
			"vinc": _vinc(dt)
			"vana": _vana(dt)
			"dokum": _dokum(dt)
			"pres": p = pingpong(_t * (0.75 + 0.16 * vur), 1.0)
	_c.queue_redraw()


# ---------------- işler ----------------
func _bant() -> float:
	return 0.62 + 0.13 * sin(_t * 0.8)


func _basinc(dt: float) -> void:
	p = clampf(p + ((0.46 if _bas else -0.34) + 0.05 * sin(_t * 5.0)) * dt, 0.0, 1.0)
	if absf(p - _bant()) < 0.11:
		ilerleme += dt / 5.0
	else:
		ilerleme = maxf(0.0, ilerleme - dt * 0.05)
	_tas = _tas + dt if p >= 0.985 else 0.0
	if _tas > 0.45:
		p = 0.0
		_tas = 0.0
		ilerleme *= 0.4
		_soyle("Emniyet vanası attı! Yavaş doldur.")
		Ses.cal("koruk", 1.0, 0.7)
	olay.call("basinc", p)
	if ilerleme >= 1.0:
		_tamam()


func _vinc(dt: float) -> void:
	if _in < 0.0:
		p += _yon * dt * (0.95 + 0.22 * (3 - hedef.size()))
		if absf(p) > 1.0:
			p = signf(p)
			_yon = -_yon
			_yuk = false
	else:
		var once := _in
		_in += dt
		if once < 0.45 and _in >= 0.45:
			var b := -1
			for i in hedef.size():
				if absf(hedef[i] - p) < 0.13:
					b = i
			if b >= 0:
				hedef.remove_at(b)
				_yuk = true
				ilerleme += 0.34
				_soyle("Aldın! Potaya gidiyor.")
				Ses.cal("bmetal", 1.0)
			else:
				_soyle("Boş kaldı, yeniden dene.")
				Ses.cal("teneke", 0.7)
		if _in > 1.0:
			_in = -1.0
			if hedef.is_empty():
				_tamam()
	olay.call("vinc", p)
	olay.call("kanca", sin(clampf(_in, 0.0, 1.0) * PI))
	olay.call("yuk", 1.0 if _yuk else 0.0)


func _yeni_sira() -> void:
	sira = []
	for i in 3 + tur_no:
		var y := randi() % 4
		while not sira.is_empty() and sira[-1] == y:
			y = randi() % 4
		sira.append(y)
	_goster = 0
	_gt = -0.7
	_gir = 0


func _vana(dt: float) -> void:
	if _goster < 0:
		return
	_gt += dt
	if _gt > 0.62:
		_gt = 0.0
		_goster += 1
		if _goster >= sira.size():
			_goster = -1
			_soyle("Sıra sende")


func _yanan() -> int:
	return sira[_goster] if _goster >= 0 and _gt > 0.0 and _gt < 0.45 else -1


func _cevir(i: int) -> void:
	_dn = i
	Ses.cal("kilitAc", 0.8, 0.8 + 0.12 * i)
	if sira[_gir] != i:
		_soyle("Yanlış vana. Sırayı bir daha izle.")
		Ses.cal("koruk", 0.8)
		_goster = 0
		_gt = -0.8
		_gir = 0
		return
	_gir += 1
	if _gir >= sira.size():
		tur_no += 1
		ilerleme = tur_no / 2.0
		if tur_no >= 2:
			_tamam()
		else:
			_soyle("Tutuştu! Bir kez daha.")
			_yeni_sira()


func _dokum(dt: float) -> void:
	if not _bas:
		return
	kalip[ki] += dt * (0.42 + 0.12 * ki)
	if kalip[ki] > 1.0:
		kalip[ki] = 0.0
		_bas = false
		_soyle("Taştı! Kalıbı temizleyip yeniden dök.")
		Ses.cal("cizir", 1.0)


func _birak() -> void:
	if kalip[ki] >= 0.80:
		Ses.cal("cizir", 0.6)
		ki += 1
		ilerleme = ki / 3.0
		if ki >= 3:
			ki = 2
			_tamam()
		else:
			_soyle("Sıradaki kalıp")
	elif kalip[ki] > 0.05:
		_soyle("Biraz daha")


func _vurus() -> void:
	olay.call("pres", 1.0)
	if absf(p - _bolge) < 0.12:
		vur += 1
		ilerleme = vur / 5.0
		Ses.cal("bmetal", 1.0, 0.75)
		Oturum.titre(30, 0.6)
		if vur >= 5:
			_tamam()
			return
		_soyle(["Kor sıçradı!", "Güzel vuruş.", "Şekil alıyor.", "Az kaldı!"][vur - 1], 1.0)
	else:
		vur = maxi(0, vur - 1)
		ilerleme = vur / 5.0
		_soyle("Yanlış an. Çelik eğildi.", 1.0)
		Ses.cal("teneke", 0.8, 0.7)
	_bolge = randf_range(0.2, 0.8)


# ---------------- çizim ----------------
func _vana_yeri(i: int) -> Rect2:
	var k := _kose()
	return Rect2(k.x + 28.0 + i * 74.0, k.y + 172.0, 64, 64)


func _resim(ad: String, x: float, y: float, renk := Color.WHITE) -> void:
	if not _res.has(ad):
		_res[ad] = HUD.parca(ad)   # doku elde tutulmazsa silinir, beyaz çizilir
	var t: Texture2D = _res[ad]
	_c.draw_texture_rect(t, Rect2(Vector2(x, y).round(), t.get_size() * 2.0), false, renk)


func _yaz(s: String, x: float, y: float, boy: int, renk: Color, orta := true) -> void:
	s = tr(s)
	var f: Font = o.hud.yazi_tipi(800)
	var g := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
	if orta:
		x -= g / 2.0
	_c.draw_string_outline(f, Vector2(x, y).round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, 5, Color("#0f0b08"))
	_c.draw_string(f, Vector2(x, y).round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, renk)


func _cubuk(x: float, y: float, w: float, v: float, renk: Color) -> void:
	_c.draw_rect(Rect2(x, y, w, 12), Color("#0f0b08"))
	_c.draw_rect(Rect2(x + 2, y + 2, w - 4, 8), Color("#2c3a38"))
	_c.draw_rect(Rect2(x + 2, y + 2, roundf((w - 4) * clampf(v, 0.0, 1.0)), 8), renk)


func _ciz() -> void:
	var k := _kose()
	_c.draw_rect(Rect2(Vector2.ZERO, _c.size), Color(0, 0, 0, 0.28))
	_resim("mk_pano", k.x, k.y)
	_yaz(BAS[tur], k.x + 172, k.y + 30, 16, KREM)
	var ek := Vector2(k.x + 26, k.y + 40)   # 292 x 120
	match tur:
		"basinc":
			var m := Vector2(k.x + 100, k.y + 112)
			_resim("mk_kadran", m.x - 72, m.y - 72)
			var b := _bant()
			for i in 23:
				var a := deg_to_rad(135.0 + 270.0 * (b - 0.11 + 0.01 * i))
				_c.draw_line(m + Vector2.from_angle(a) * 40.0, m + Vector2.from_angle(a) * 52.0, YESIL, 4.0)
			var ka := deg_to_rad(135.0 + 270.0 * 0.985)
			_c.draw_line(m + Vector2.from_angle(ka) * 38.0, m + Vector2.from_angle(ka) * 54.0, Color("#c0392b"), 5.0)
			var ia := deg_to_rad(135.0 + 270.0 * p)
			_c.draw_line(m - Vector2.from_angle(ia) * 10.0, m + Vector2.from_angle(ia) * 46.0, Color("#241a14"), 4.0)
			_c.draw_circle(m, 6.0, Color("#241a14"))
			_yaz("BUHAR", ek.x + 218, ek.y + 40, 13, KREM)
			_cubuk(ek.x + 160, ek.y + 50, 116, ilerleme, YESIL)
		"vinc":
			_c.draw_rect(Rect2(ek.x + 4, ek.y + 16, 284, 6), Color("#c79a32"))
			_c.draw_rect(Rect2(ek.x + 4, ek.y + 22, 284, 2), Color("#6a4f18"))
			var inis := sin(clampf(_in, 0.0, 1.0) * PI) * 34.0
			var mx := ek.x + 146 + p * 112.0
			for h in hedef:
				_resim("mk_hurda", ek.x + 146 + h * 112.0 - 36, ek.y + 78)
			_c.draw_rect(Rect2(roundf(mx) - 1, ek.y + 22, 2, 8 + inis), Color("#8d9296"))
			_resim("mk_miknatis", mx - 30, ek.y + 26 + inis)
			if _yuk:
				_resim("mk_hurda", mx - 36, ek.y + 62 + inis)
			for i in 3:
				_c.draw_circle(Vector2(ek.x + 252 + i * 14, ek.y + 8), 4.0, YESIL if i < 3 - hedef.size() else Color("#2c3a38"))
		"vana":
			var y := _yanan()
			var r := [Color("#d8553f"), Color("#5f9ac0"), Color("#edcb62"), Color("#83b357")]
			for i in 4:
				_c.draw_circle(Vector2(ek.x + 34 + i * 74, ek.y + 46), 24.0, Color("#0f0b08"))
				_c.draw_circle(Vector2(ek.x + 34 + i * 74, ek.y + 46), 21.0, r[i] if y == i else r[i].darkened(0.72))
				var q := _vana_yeri(i)
				_resim("mk_vana%d" % i, q.position.x, q.position.y + (3 if _dn == i else 0), Color(1.25, 1.25, 1.25) if _dn == i else Color.WHITE)
			_yaz("%d. TUR" % mini(2, tur_no + 1), ek.x + 146, ek.y + 92, 13, KREM)
		"dokum":
			for i in 3:
				var x := ek.x + 40 + i * 74
				_resim("mk_kalip", x, ek.y + 26)
				var h := roundf(74.0 * clampf(kalip[i], 0.0, 1.0))
				_c.draw_rect(Rect2(x + 10, ek.y + 26 + 76 - h, 48, h), TURUNCU if i >= ki and _bitti <= 0.0 else Color("#8d5a3c"))
				if h > 4.0:
					_c.draw_rect(Rect2(x + 10, ek.y + 26 + 76 - h, 48, 3), Color("#ffe08a"))
				_c.draw_rect(Rect2(x + 4, ek.y + 26 + 76 - 60, 60, 2), YESIL)
			if _bas and _bitti <= 0.0:
				_c.draw_rect(Rect2(ek.x + 40 + ki * 74 + 31, ek.y + 2, 6, 98 - 74.0 * kalip[ki]), Color("#ffc24a"))
		"pres":
			_resim("mk_ors", ek.x + 90, ek.y + 62)
			_c.draw_rect(Rect2(ek.x + 118, ek.y + 54, 56, 10), TURUNCU.lerp(Color("#ffe08a"), 0.5 + 0.5 * sin(_t * 6.0)))
			var bx := ek.x + 16
			_c.draw_rect(Rect2(bx - 2, ek.y + 16, 264, 20), Color("#0f0b08"))
			_c.draw_rect(Rect2(bx, ek.y + 18, 260, 16), Color("#7a2f24"))
			_c.draw_rect(Rect2(bx + 260.0 * (_bolge - 0.11), ek.y + 18, 260.0 * 0.22, 16), YESIL)
			_c.draw_rect(Rect2(roundf(bx + 260.0 * p) - 3, ek.y + 10, 6, 32), Color("#0f0b08"))
			_c.draw_rect(Rect2(roundf(bx + 260.0 * p) - 1, ek.y + 12, 2, 28), KREM)
			for i in 5:
				_c.draw_rect(Rect2(ek.x + 14 + i * 14, ek.y + 92, 10, 10), YESIL if i < vur else Color("#2c3a38"))
	if tur != "vana":
		_resim("mk_dugme_dn" if _bas else "mk_dugme", k.x + 124, k.y + 164)
	if _yazi_t > 0.0:
		_yaz(_yazi, k.x + 150, k.y - 14, 15, Color("#9fe08a") if _bitti > 0.0 else KREM)
