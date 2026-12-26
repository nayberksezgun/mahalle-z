extends Node
## Balık tutma (web: startFish / fishTap / fishUpdate / fishBite). Gölet, nehir ve deniz kıyısında olta ile.

var o: Node3D
var on := false
var st := ""        # cast, wait, reel, bite
var t := 0.0
var L := 1
var k := 0.5        # işaretçi (0-1)
var v := 0.0
var zc := 0.5       # bölge merkezi
var zw := 0.2       # bölge genişliği
var tz := 0.5
var tt := 0.6
var pg := 0.35
var bt := 0.0
var ct := 0.0
var bh_t := 0.0
var bait := false
var bos := false
var kat: CanvasLayer
var yazi: Label
var cubuk: Control
var ilerleme_zem: Control
var _zone: ColorRect
var _mark: ColorRect
var _pg: ColorRect
const BH := 240.0
var gor: Node3D             # olta_gor.gd: misina, şamandıra, sıçrayan balık
var pasa := false           # Mehmet Çam'ın anlattığı yayın balığı oltada
var tatli := true
const KILO := {"hamsi": [0.02, 0.05], "istavrit": [0.1, 0.35], "cipura": [0.4, 1.6], "palamut": [0.8, 3.2], "lufer": [0.6, 4.0], "balik": [0.3, 1.2], "alabalik": [0.3, 1.9], "sazan": [0.8, 6.5], "yayin": [3.0, 14.0]}


const GOREV := preload("res://kodlar/balik_gorev.gd")


func kur(oyun: Node3D) -> void:
	o = oyun
	gor = preload("res://kodlar/olta_gor.gd").new()
	o.add_child(gor)
	gor.kur(o, self)
	kat = CanvasLayer.new()
	kat.layer = 33
	o.add_child(kat)
	var w := 390.0
	yazi = Label.new()
	yazi.add_theme_font_size_override("font_size", 14)
	yazi.add_theme_color_override("font_color", Color("#f4ecd6"))
	yazi.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	yazi.add_theme_constant_override("shadow_offset_y", 2)
	yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	yazi.anchor_left = 0.5
	yazi.anchor_right = 0.5
	yazi.anchor_top = 1.0
	yazi.anchor_bottom = 1.0
	yazi.offset_left = -170
	yazi.offset_right = 170
	yazi.offset_top = -230
	yazi.offset_bottom = -200
	yazi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yazi.visible = false
	kat.add_child(yazi)
	cubuk = Control.new()
	cubuk.anchor_left = 1.0
	cubuk.anchor_right = 1.0
	cubuk.offset_left = -84
	cubuk.offset_right = -56
	cubuk.offset_top = 230
	cubuk.offset_bottom = 230 + BH
	cubuk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cubuk.visible = false
	kat.add_child(cubuk)
	var fr := _cerceve(Vector2(36, BH + 8))
	fr.position = Vector2(-4, -4)
	cubuk.add_child(fr)
	var ic := ColorRect.new()
	ic.color = Color("#1f3a4a")
	ic.position = Vector2(4, 4)
	ic.size = Vector2(20, BH - 8)
	cubuk.add_child(ic)
	_zone = ColorRect.new()
	_zone.color = Color("#6fbf6a")
	_zone.size = Vector2(20, 40)
	ic.add_child(_zone)
	var ust := ColorRect.new()   # bölgenin üst kenarı açık
	ust.color = Color("#b6e08a")
	ust.set_anchors_preset(Control.PRESET_TOP_WIDE)
	ust.offset_bottom = 3
	_zone.add_child(ust)
	_mark = ColorRect.new()
	_mark.color = Color("#f2d27a")
	_mark.size = Vector2(26, 8)
	_mark.position = Vector2(-3, 0)
	ic.add_child(_mark)
	var bl := TextureRect.new()   # ibre: balık
	bl.texture = preload("res://kodlar/esya.gd").ikon("balik")
	bl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bl.size = Vector2(34, 34)
	bl.position = Vector2(-36, -13)
	_mark.add_child(bl)
	ilerleme_zem = Control.new()
	ilerleme_zem.anchor_left = 1.0
	ilerleme_zem.anchor_right = 1.0
	ilerleme_zem.offset_left = -50
	ilerleme_zem.offset_right = -38
	ilerleme_zem.offset_top = 230
	ilerleme_zem.offset_bottom = 230 + BH
	ilerleme_zem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ilerleme_zem.visible = false
	kat.add_child(ilerleme_zem)
	var pz := _cerceve(Vector2(14, BH + 8))
	pz.position = Vector2(-1, -4)
	ilerleme_zem.add_child(pz)
	_pg = ColorRect.new()
	_pg.color = Color("#d8b24a")
	ilerleme_zem.add_child(_pg)


## Tahta çerçeve
func _cerceve(b: Vector2) -> Panel:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#22140a")
	sb.border_color = Color("#8a5a2c")
	sb.set_border_width_all(3)
	sb.shadow_color = Color("#1c1006")
	sb.shadow_size = 2
	p.add_theme_stylebox_override("panel", sb)
	p.size = b
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


func _yazi_goster(s: String) -> void:
	yazi.text = s
	yazi.visible = s != ""


func _cubuk_ciz() -> void:
	var ih := BH - 8.0
	_zone.size = Vector2(20, zw * ih)
	_zone.position = Vector2(0, (1.0 - zc - zw / 2.0) * ih)
	_mark.position = Vector2(-3, (1.0 - k) * (ih - 8.0))
	var sh := maxf(0.0, (0.3 - pg) / 0.3)
	if sh > 0.0:
		_mark.position += Vector2((randf() - 0.5) * 2.0 * (1.0 + sh * 4.0), 0)
	var ph := clampf(pg, 0.0, 1.0) * (BH - 8.0)
	_pg.position = Vector2(4, BH - 4.0 - ph)
	_pg.size = Vector2(4, ph)


# ------------------------------------------------------------ su bulma
func su_yakin() -> Dictionary:
	if o.ic:
		return {}
	var p: Dictionary = o.veri.pond
	if p and not p.is_empty():
		var dx: float = o.px - float(p.x)
		var dz: float = o.pz - float(p.z)
		var rx: float = float(p.rx)
		var rz: float = float(p.rz)
		if Vector2(dx / (rx + 1.7), dz / (rz + 1.7)).length() < 1.0:
			var a := atan2(dz / rz, dx / rx)
			return {"kind": "pond", "start": o.bolge == "sessiz_vadi",
				"x": float(p.x) + cos(a) * rx * 0.75, "z": float(p.z) + sin(a) * rz * 0.75}
	var nh = o.nehir_yon
	if nh != null and nh.var_mi and not nh.su_icinde(o.px, o.pz):
		var d := 1.2
		while d <= 2.4:
			for i in 12:
				var a2 := float(i) / 12.0 * TAU
				var x: float = o.px + cos(a2) * d
				var z: float = o.pz + sin(a2) * d
				if nh.su_icinde(x, z):
					return {"kind": "pond", "start": false, "x": x, "z": z}
			d += 0.6
	if not o.denizde(o.px, o.pz):
		var d2 := 1.5
		while d2 <= 2.7:
			for i2 in 12:
				var a3 := float(i2) / 12.0 * TAU
				var x2: float = o.px + cos(a3) * d2
				var z2: float = o.pz + sin(a3) * d2
				if o.denizde(x2, z2):
					return {"kind": "pond" if o.veri.has("tatli") else "sea", "start": false, "x": x2, "z": z2}
			d2 += 0.6
	return {}


func _rot_al() -> bool:
	for kk in ["curuk", "curukBalik"]:
		if int(o.envanter.get(kk, 0)) > 0:
			o._al(kk)
			return true
	return false


func _rot_var() -> bool:
	return int(o.envanter.get("curuk", 0)) > 0 or int(o.envanter.get("curukBalik", 0)) > 0


# ------------------------------------------------------------ akış
var _kilit := false      # balığı çıkarınca parmak kalkmadan yeniden atılmasın


func vur(lv: int) -> void:
	if _kilit and o.vur_basili:
		return
	if on:
		if st == "wait":
			st = "reel"
			ct = 0.0
			_yazi_goster("Olta toplanıyor…")
			Ses.cal("swing", 0.6)
		elif st == "bite":
			bh_t = 0.3
		return
	var w: Dictionary = su_yakin()
	if w.is_empty():
		o.ipucu("Suyun kenarına git.")
		return
	_basla(w, lv)


func _basla(w: Dictionary, lv: int) -> void:
	L = clampi(lv, 1, 4)
	var dx: float = float(w.x) - o.px
	var dz: float = float(w.z) - o.pz
	var ln := maxf(0.001, sqrt(dx * dx + dz * dz))
	o.fx = dx / ln
	o.fz = dz / ln
	bos = false      # ilk göldeki "balık yok" şakası kalktı: her suda balık var
	tatli = str(w.get("kind", "")) != "sea"
	pasa = GOREV.pasa_mi(o)
	gor.hedefle(float(w.x), float(w.z))
	bait = _rot_var() and not bos
	if bait:
		_rot_al()
		o.ipucu("Çürük yiyeceği yem yaptın. Balık daha çabuk gelir, daha iyi balık çıkabilir.")
	var base := [3.5, 2.6, 2.0, 1.5][L - 1] as float
	var rnd := [3.0, 2.4, 2.0, 1.5][L - 1] as float
	t = base + randf() * rnd
	if bos:
		t = 4.0 + randf() * 2.0
	if bait:
		t *= 0.5
	on = true
	st = "cast"
	ct = 0.0
	zw = [0.2, 0.28, 0.36, 0.44][L - 1]
	zc = 0.5
	k = 0.0
	v = 0.0
	bh_t = 0.0
	Ses.cal("swing", 0.6)
	_yazi_goster("Olta atılıyor…")


func bitir() -> void:
	on = false
	st = ""
	cubuk.visible = false
	ilerleme_zem.visible = false
	yazi.visible = false


func _balik_sec(lv: int) -> String:
	if tatli:
		var gece: bool = o._gece() > 0.4
		var wt: Array = [["alabalik", 45], ["sazan", 35], ["balik", 20]]
		if lv >= 2:
			wt.append(["yayin", 22 if gece else 5])
		return _sec(wt)
	var ws: Array = [["hamsi", 50], ["istavrit", 50]]
	if lv >= 2:
		ws.append(["cipura", 30])
	if lv >= 3:
		ws.append(["palamut", 22])
	if lv >= 4:
		ws.append(["lufer", 14])
	return _sec(ws)


func _sec(ws: Array) -> String:
	var tot := 0.0
	for w in ws:
		tot += float(w[1])
	var r := randf() * tot
	for w in ws:
		r -= float(w[1])
		if r <= 0.0:
			return w[0]
	return str(ws[0][0])


func _cozum(ok: bool) -> void:
	_kilit = true
	if ok:
		o.hava_yon.sk_kullan("balik")
		o.dg_ekle("fish", 1)
		var n := 1
		if o.hava_yon.sk_lv("balik") >= 2 and randf() < 0.2:
			n += 1
		if L >= 3 and randf() < (0.5 if L >= 4 else 0.35):
			n += 1
		if randf() < 0.14 and not pasa:
			var J: Array = [["bosKonserve", "Boş konserve"], ["kumas", "Eski kumaş"], ["civi", "Paslı çivi"], ["dal", "Çürük dal"]]
			var j: Array = J[randi() % 4]
			o.ver(str(j[0]), 1)
			gor.cikar(str(j[0]))
			o.hud.duyur(str(j[1]), "Balık değil ama işe yarar.", 1.4)
		else:
			var fk := "yayin" if pasa else _balik_sec(mini(4, L + (1 if bait else 0)))
			var kg: float = 21.4 if pasa else snappedf(lerpf(KILO[fk][0], KILO[fk][1], pow(randf(), 2.2 - 0.25 * L)), 0.01)
			gor.cikar(fk, n)
			o.xp_ekle(4 + L * 2)
			var ad: String = str(o.ESYALAR.get(fk, [fk])[0])
			var df: Dictionary = o._bayrak.get_or_add("bdef", {})
			var yeni := not df.has(fk)
			var rekor := not yeni and kg > float(df[fk])
			if yeni or rekor:
				df[fk] = kg
			if pasa:
				GOREV.tutuldu(o)
				bitir()
				return
			o.ver(fk, n)
			GOREV.say(o, n)
			var yk := ("%d gram" % roundi(kg * 1000.0)) if kg < 1.0 else ("%.1f kilo" % kg).replace(".", ",")
			o.hud.duyur(("İki " + ad.to_lower() + "!") if n > 1 else (ad + ", " + yk), "Yeni tür! Deftere yazdın (%d/9)." % df.size() if yeni else ("Rekorun bu!" if rekor else ""), 1.8)
			if yeni:
				o.xp_ekle(20)
				Ses.cal("level", 0.7)
		Ses.cal("craft", 0.8)
		if randf() < 0.1 + L * 0.03:
			if randf() < 0.6:
				o.ver("civi", 2)
			else:
				o.ver("demir", 1)
	else:
		var s := ["Tüh, balığı kaçırdık", "Hay aksi, misinayı fazla serbest bıraktım", "Eyvah, balık mantarı kopardı", "Hay..."]
		o.ipucu(s[randi() % 4])
	o._asinma()
	if ok and on:
		st = "wait"
		t = ([3.5, 2.6, 2.0, 1.5][L - 1] as float) + randf() * ([3.0, 2.4, 2.0, 1.5][L - 1] as float)
		k = 0.0
		cubuk.visible = false
		ilerleme_zem.visible = false
		_yazi_goster("Balık bekleniyor…")
	else:
		bitir()


func kare(dt: float, _x = null) -> void:
	if gor != null and o.oyuncu != null:
		gor.kare(dt)
	if not o.vur_basili:
		_kilit = false
	if not on:
		return
	var sw: Dictionary = su_yakin()
	if o.alet().id == "el" or int(o.ALETLER[o.alet().id].get("rod", 0)) < 1 or o.ic or o.mv > 0.2 or sw.is_empty():
		bitir()
		return
	if st == "cast":
		ct += dt
		if ct >= 1.3:
			st = "wait"
			_yazi_goster("Balık bekleniyor…")
		return
	if st == "reel":
		ct += dt
		if ct >= 0.9:
			bitir()
		return
	if st == "wait":
		t -= dt
		if t <= 0.0 and bos:
			bitir()
			o.ipucu("Bu gölette balık yok… Başka bir yer bulmalıyım.")
			return
		if t <= 0.0:
			st = "bite"
			k = 0.5
			v = 0.0
			bt = 0.0
			pg = 0.35
			tt = 0.6
			zc = 0.25 + randf() * 0.5
			tz = zc
			bh_t = 0.0
			Ses.cal("notice", 0.8)
			Oturum.titre(80, 0.8)
			cubuk.visible = true
			ilerleme_zem.visible = true
			_yazi_goster("BALIK VURDU! Basılı tut, balığı yeşilde tut" if not pasa else "PAŞA! Sıkı tut!")
			if pasa:
				zw = maxf(0.17, zw * 0.62)
			_cubuk_ciz()
		return
	if st == "bite":
		_isir(dt)


func _isir(dt: float) -> void:
	bh_t = maxf(0.0, bh_t - dt)
	var hold: bool = o.vur_basili or bh_t > 0.0
	v += (3.4 if hold else -2.8) * dt
	v = clampf(v, -0.95, 0.95)
	k += v * dt
	if k > 1.0:
		k = 1.0
		v = -v * 0.2
	if k < 0.0:
		k = 0.0
		v = 0.0
	tt -= dt
	if tt <= 0.0:
		tz = zw / 2.0 + randf() * (1.0 - zw)
		tt = 0.5 + randf() * 1.1
	var dz := tz - zc
	var sp := 0.26 + 0.07 * L + (0.22 if pasa else 0.0)
	zc += signf(dz) * minf(absf(dz), sp * dt)
	var inz := absf(k - zc) < zw / 2.0
	pg += dt / (5.0 if not pasa else 9.0) if inz else -dt / 8.0
	bt += dt
	_cubuk_ciz()
	if pg >= 1.0:
		pg = 1.0
		_cozum(true)
	elif pg <= 0.0 or bt > 30.0:
		_cozum(false)
