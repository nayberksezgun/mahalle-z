extends Node
## Kara Bayrak baskını (baskin.gd) dövüşle değil kaçırılmayla biter: konuşurlar, seni uçak enkazının güneyindeki kamplarına götürürler;
## ipi kesip çantanı alır, ister gizlice kaçar ister ikisiyle kapışırsın. Bir kez olur.
## _bayrak.kbz: 1 onların kampındasın, 2 bitti · kbA: 1 ip kesildi · kbC: 1 çantanı aldın · kbE: alınan eşyalar · kbK: kaçırılma yaşandı
## kbS2: 1 sandık açıldı · kbD: 1 kampa dönünce Azra koşacak

const KARSI := "KARA BAYRAK"
const NOBET := "NÖBETÇİ"
const DIREK := Vector2(11.6, 126.4)
const ATES := Vector2(15.4, 126.0)
const CADIR := Vector2(21.3, 125.0)
const UYKU := Vector2(16.7, 127.7)
const SANDIK := Vector2(18.0, 124.9)
const CANTA := Vector2(18.9, 125.3)
const BAYRAK := Vector2(13.4, 124.6)
const TUR := [Vector2(14.0, 124.9), Vector2(16.6, 124.6), Vector2(13.4, 126.9)]      # ilk durakta sırtı güneye dönük durur: geçiş aralığı
const KAMP := Vector2(60.0, 115.0)

var o: Node3D
var asama := 0          # 0 yok, 1 götürülüyor, 2 bağlı, 3 serbest
var ip := 0.0
var bas := false
var _m: Array = []      # iki adam: [nöbetçi, uyuyan]
var _tur_i := 0
var _bek := 2.0
var _bak := 0.0         # >0: sana bakıyor
var _bak_t := 3.0
var _tut := 0.0
var _alarm := false
var _perde: ColorRect
var _yazi: Label
var _cl: CanvasLayer
var _ip_ui: Control
var _dug: Button
var _canta_mi: MeshInstance3D
var _dus := false
var _huzur := 0.0      # ip kopunca ve düşüp kalkınca kısa süre fark edilmezsin
var _qs: Array = []


func kur(oyun: Node3D) -> void:
	o = oyun
	if o.bolge != "sessiz_vadi" or not o._bayrak.has("kbK"):
		return
	_kamp_kur()
	if b("kbz") == 1:      # kayıt onların kampındayken yapılmış
		_basla_kamp.call_deferred()


func b(k: String) -> int:
	return int(o._bayrak.get(k, 0))


func aktif() -> bool:
	return asama > 0


func bagli() -> bool:
	return asama == 1 or asama == 2


func _bekle(s: float) -> void:
	await get_tree().create_timer(s, false).timeout


func _konus(l: Array, son := Callable()) -> void:
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(l, func() -> void:
		o.get_tree().paused = false
		if son.is_valid():
			son.call())


func _konus_bekle(l: Array) -> void:
	var bitti := [false]
	_konus(l, func() -> void: bitti[0] = true)
	while not bitti[0]:
		await get_tree().process_frame


func _perde_kur() -> void:
	if _perde != null:
		return
	var cl := CanvasLayer.new()
	cl.layer = 30
	add_child(cl)
	_perde = ColorRect.new()
	_perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	_perde.color = Color(0, 0, 0, 0)
	_perde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_perde)
	_yazi = preload("res://kodlar/ui.gd").etiket("", 18, Color("#e8dcc0"), 800)
	_yazi.set_anchors_preset(Control.PRESET_FULL_RECT)
	_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_yazi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_perde.add_child(_yazi)


func _karart(a: float, s: float) -> void:
	_perde_kur()
	var tw := create_tween()
	tw.tween_property(_perde, "color:a", a, s)
	await tw.finished


# ------------------------------------------------------------ geliş ve götürülme
## baskin.gd çağırır: iki adam yanına geldi (ya da ilk vuran sen oldun)
func geldi(l: Array, vurdu: bool) -> void:
	if asama > 0:
		return
	asama = 1
	o.kilit = true
	o.vur_basili = false
	for q in l:
		q.mv = 0.0
	var tasi := false
	if vurdu:
		await _konus_bekle([[KARSI, "Bak sen, dişi varmış."], [KARSI, "Bir de arkana baksaydın."]])
	else:
		await _konus_bekle([
			[KARSI, "Dur orada. Haraç iki katına çıktı."],
			["SEN", "Dün gece her şeyi aldınız. Kampta bir şey kalmadı."],
			[KARSI, "O zaman başka şey soralım. Telsizdeki adam, Atlas. Uçaktan sağ çıkmış. Nerede?"]])
		var sec := [-1]
		o.get_tree().paused = true
		o.npc_yon.dlg.soyle(KARSI, "Bilmiyorum deme. Adını duyunca gözün oynadı.", [
			["Derdiniz benimle, kampı bırakın", func() -> void: sec[0] = 0],
			["Defolun buradan", func() -> void: sec[0] = 1]], func() -> void: sec[0] = 1)
		while sec[0] < 0:
			await get_tree().process_frame
		o.get_tree().paused = false
		tasi = sec[0] == 0
		if tasi:
			await _konus_bekle([[KARSI, "Akıllı çıktın. Ellerini arkaya ver, yürü."], [KARSI, "Kampa dokunmayız. Bu gecelik."]])
		else:
			await _konus_bekle([[KARSI, "Dili de uzunmuş."]])
	if not is_instance_valid(o) or o.olu:
		_birak()
		return
	if not tasi:
		Ses.cal("dusme", 1.0)
		Ses.cal("hurtM", 0.9)
		o.sarsinti = 0.3
		Oturum.titre(200, 0.9)
	await _karart(1.0, 0.9 if tasi else 0.25)
	_yazi.text = "Ormana doğru yürütüyorlar…" if tasi else "…"
	for i in 4:
		if tasi:
			Ses.cal("adimCim", 0.7)
		await _bekle(0.6)
	for q in l:
		_kaldir(q)
	_al()
	o._bayrak["kbz"] = 1
	o._bayrak["kbK"] = 1
	for k in ["kbA", "kbC", "kbS2", "kbD"]:
		o._bayrak.erase(k)
	o.tod = clampf(o.tod + 0.06, 0.70, 0.74)
	o.can = maxf(o.can, o.can_max() * 0.6)
	_kamp_kur()
	_yazi.text = ""
	_basla_kamp()
	o.kaydet()


func _birak() -> void:
	asama = 0
	o.kilit = false


func _kaldir(q: Dictionary) -> void:
	o.zombi_yon.liste.erase(q)
	if is_instance_valid(q.node):
		q.node.queue_free()
	if is_instance_valid(q.golge):
		q.golge.queue_free()


## Eşyalar onların kampındaki çantaya gider; görev eşyaları ve tabanca (mermisiz) sende kalır
func _al() -> void:
	var E := {"env": {}, "alet": [], "mag": int(o.mag)}
	for k in o.envanter.keys():
		if int(o.envanter[k]) > 0 and not k in o.ESYAVERI.GOREV_ESYA:
			E.env[k] = int(o.envanter[k])
			o.envanter.erase(k)
	_qs = o.canta_ui.qs.duplicate()
	for t in o.aletler.duplicate():
		if t.id != "el" and t.id != "tabanca":
			E.alet.append(t)
			o.aletler.erase(t)
	o.alet_i = 0
	o.mag = 0
	o._bayrak["kbE"] = E


func _geri_ver() -> void:
	var E: Dictionary = o._bayrak.get("kbE", {})
	for k in E.get("env", {}):
		o.envanter[k] = int(o.envanter.get(k, 0)) + int(E.env[k])
	for t in E.get("alet", []):
		o.aletler.append(t)
	o.mag = maxi(int(o.mag), int(E.get("mag", 0)))
	if not _qs.is_empty():
		o.canta_ui.qs = _qs
	_qs = []
	o._bayrak.erase("kbE")


# ------------------------------------------------------------ onların kampı
func _kamp_kur() -> void:
	if _canta_mi != null:
		return
	o._tek("vdKazik1", Transform3D(Basis.IDENTITY, Vector3(DIREK.x - 0.45, 0, DIREK.y)))
	o._tek("vdCadir1", Transform3D(Basis(Vector3.UP, -0.5), Vector3(CADIR.x, 0, CADIR.y)))
	o._tek("usBayrak", Transform3D(Basis.IDENTITY, Vector3(BAYRAK.x, 0, BAYRAK.y)), Color(0.16, 0.15, 0.16))
	o._tek("vdKutuk", Transform3D(Basis(Vector3.UP, 0.4), Vector3(ATES.x - 0.6, 0, ATES.y + 1.6)))
	o._tek("chest", Transform3D(Basis(Vector3.UP, 0.1), Vector3(SANDIK.x, 0, SANDIK.y)))
	_canta_mi = o._tek("gC_2", Transform3D(Basis(Vector3.UP, 0.6).scaled(Vector3.ONE * 1.25), Vector3(CANTA.x, 0.05, CANTA.y)))
	_canta_mi.visible = o._bayrak.has("kbE")
	var a: Node3D = o._tek("fire", Transform3D(Basis.IDENTITY, Vector3(ATES.x, 0, ATES.y)))
	var fm := preload("res://kodlar/ates.gd").new()
	fm.position = Vector3(0, 0.15, 0)
	fm.add_to_group("alev")
	a.add_child(fm)
	for e in [[CADIR, 1.5, 1.3], [SANDIK, 0.4, 0.3]]:
		for i in range(floori((e[0].x - e[1]) * 2.0), ceili((e[0].x + e[1]) * 2.0)):
			for j in range(floori((e[0].y - e[2]) * 2.0), ceili((e[0].y + e[2]) * 2.0)):
				o.engel[j * o.R2 + i] = 1
	o.ix_liste.append({"id": "kb_canta", "x": CANTA.x, "z": CANTA.y, "r": 1.8, "fn": _canta_al, "lab": func() -> String: return "ÇANTANI AL" if o._bayrak.has("kbE") and not bagli() else ""})
	o.ix_liste.append({"id": "kb_sandik", "x": SANDIK.x, "z": SANDIK.y, "r": 1.7, "fn": _sandik_ac, "lab": func() -> String: return "SANDIĞI AÇ" if b("kbS2") == 0 and not o._bayrak.has("kbE") and not bagli() else ""})


func _adamlar() -> void:
	for q in _m:
		_kaldir(q)
	_m = []
	var gid := "kbkamp"
	var g := {"al": true, "t0": 1.0e12, "uyeler": [], "bayrak": "kb_kamp", "ad": "Kara Bayrak kampı"}
	o.zombi_yon.grup[gid] = g
	for e in [[TUR[0], NOBET, "ask"], [UYKU, KARSI, "isz"]]:
		var q: Dictionary = o.zombi_yon.yarat_insan(e[0].x, e[0].y, false, gid, 1, e[2])
		q.x = e[0].x
		q.z = e[0].y
		q.ad = e[1]
		q.hp = 13.0 + float(o.lvl)
		q.max = q.hp
		q.dmg = 5
		q.spd = 1.5
		q["sez"] = 0.0
		g.uyeler.append(q)
		_m.append(q)
	_m[1].fx = 0.35
	_m[1].fz = 0.9
	_tur_i = 0
	_bek = 2.0
	_alarm = false


func _zombi_uzak() -> void:
	for q in o.zombi_yon.liste.duplicate():
		if not q.has("insan") and Vector2(q.x - ATES.x, q.z - ATES.y).length() < 26.0:
			_kaldir(q)


func _basla_kamp() -> void:
	_zombi_uzak()
	_adamlar()
	o.isinla(DIREK.x, DIREK.y)
	o.fx = 1.0
	o.fz = 0.0
	if b("kbA") == 1:
		asama = 3
		_huzur = 4.0
		_m[0].x = TUR[1].x
		_m[0].z = TUR[1].y
		_tur_i = 2
		o.kilit = false
		return
	asama = 2
	ip = 0.0
	_bak = 0.0
	_bak_t = 3.0
	o.kilit = true
	o.kam_hedef = Vector2((DIREK.x + ATES.x) / 2.0 + 0.6, DIREK.y + 0.4)
	o.arayuz_kok.visible = false
	o.oyuncu.otur = 1.0
	_perde_kur()
	_perde.color.a = 1.0
	await _bekle(0.5)
	await _karart(0.0, 1.4)
	await _konus_bekle([
		[KARSI, "Uçakta bir şey yok. Herif telsizi bile söküp gitmiş."],
		[NOBET, "Bora Reis bunu duyunca hiç sevinmeyecek."],
		[KARSI, "Sevinir. Elimizde onu tanıyan biri var. Sabah Fabrika’ya götürürüz, reis kendi sorar."],
		[NOBET, "Sen yat. İlk nöbet bende."],
		["SEN", "(Kazığın kenarı keskin. O bakmazken ipi sürtersem keserim.)"]])
	_ip_kur()


# ------------------------------------------------------------ ipi kesme
func _ip_kur() -> void:
	if _cl != null:
		_cl.queue_free()
	_cl = CanvasLayer.new()
	_cl.layer = 6
	add_child(_cl)
	_ip_ui = Control.new()
	_ip_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ip_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ip_ui.draw.connect(_ip_ciz)
	_cl.add_child(_ip_ui)
	var UIK := preload("res://kodlar/ui.gd")
	UIK.ahsap = true
	_dug = UIK.dugme("İPİ KES (basılı tut)", true, 64, 18)
	UIK.ahsap = false
	_dug.anchor_left = 0.5
	_dug.anchor_right = 0.5
	_dug.anchor_top = 1.0
	_dug.anchor_bottom = 1.0
	_dug.offset_left = -130
	_dug.offset_right = 130
	_dug.offset_top = -150
	_dug.offset_bottom = -86
	_dug.button_down.connect(func() -> void: bas = true)
	_dug.button_up.connect(func() -> void: bas = false)
	_cl.add_child(_dug)


func _ip_ciz() -> void:
	var W: float = _ip_ui.size.x
	var y: float = _ip_ui.size.y - 192.0
	var f: Font = preload("res://kodlar/hud.gd").yazi_tipi(800)
	var bakiyor := _bak > 0.0
	var dondu := not bakiyor and _bak_t < 0.6
	var s := tr("Nöbetçi bakıyor, kıpırdama") if bakiyor else (tr("Dönüyor, bırak") if dondu else tr("Nöbetçi bakmıyor, sürt"))
	var c := Color("#ff6a52") if bakiyor else (Color("#ffc95a") if dondu else Color("#a6dc7a"))
	var g := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	_ip_ui.draw_string_outline(f, Vector2((W - g) / 2.0, y - 12.0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 6, Color(0, 0, 0, 0.8))
	_ip_ui.draw_string(f, Vector2((W - g) / 2.0, y - 12.0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, c)
	var r := Rect2(W / 2.0 - 110.0, y, 220.0, 16.0)
	_ip_ui.draw_rect(r.grow(3.0), Color("#1f1a17"))
	_ip_ui.draw_rect(r, Color("#4a3a2a"))
	_ip_ui.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(ip, 0.0, 1.0), r.size.y)), Color("#d8b070"))


func _bagli_kare(dt: float) -> void:
	o.oyuncu.otur = 1.0
	o.fx = lerpf(o.fx, 1.0, 0.1)
	o.fz = lerpf(o.fz, 0.2, 0.1)
	var q: Dictionary = _m[0]
	if _cl == null:
		_yuru(q, dt)
		return
	if _bak > 0.0:
		_bak -= dt
		_don(q, Vector2(o.px, o.pz), dt)
		if bas:
			_tut += dt
			if _tut > 0.35:
				_tut = -0.8
				ip = maxf(0.0, ip - 0.22)
				Ses.cal("notice", 0.8)
				Oturum.titre(80, 0.6)
				o.hud.yukselen(q.x, q.z, "Rahat dur!", Color("#ffe9b0"), 2.2)
		else:
			_tut = 0.0
		if _bak <= 0.0:
			_bak_t = randf_range(2.6, 3.8)
	else:
		_tut = 0.0
		_bak_t -= dt
		if _bak_t > 0.6:
			_yuru(q, dt)
		else:
			_don(q, Vector2(o.px, o.pz), dt * 0.5)
		if _bak_t <= 0.0:
			_bak = randf_range(1.4, 2.0)
		if bas:
			var e := ip
			ip += dt * 0.15
			o.oyuncu.position.x += sin(ip * 160.0) * 0.012
			if floori(e * 9.0) != floori(ip * 9.0):
				Ses.cal("sargi", 0.6)
	_ip_ui.queue_redraw()
	if ip >= 1.0:
		_kurtul()


func _kurtul() -> void:
	_cl.queue_free()
	_cl = null
	bas = false
	asama = 3
	o._bayrak["kbA"] = 1
	o.kam_hedef = Vector2.INF
	o.arayuz_kok.visible = true
	o.oyuncu.otur = 0.0
	o.kilit = false
	_bak = 0.0
	_bek = 0.0
	_tur_i = 1
	_huzur = 2.5
	Ses.cal("shot", 0.0)
	Ses.cal("kilitAc", 0.6)
	if not o.egiliyor:
		o._egil(true)
	o.hud.duyur("İp koptu", "Çantan ateşin arkasında. Eğilerek git, nöbetçi görmesin.", 3.8)
	o.kaydet()


# ------------------------------------------------------------ nöbetçi
func _don(q: Dictionary, h: Vector2, dt: float) -> void:
	var v := (h - Vector2(q.x, q.z)).normalized()
	var u := 1.0 - exp(-dt * 6.0)
	q.fx = lerpf(q.fx, v.x, u)
	q.fz = lerpf(q.fz, v.y, u)
	q.mv = 0.0


func _yuru(q: Dictionary, dt: float) -> void:
	if _bek > 0.0:
		_bek -= dt
		return
	var h: Vector2 = TUR[_tur_i]
	var y := Vector2(q.x, q.z)
	if y.distance_to(h) < 0.25:
		_tur_i = (_tur_i + 1) % TUR.size()
		_bek = randf_range(3.6, 4.6) if y.distance_to(TUR[0]) < 0.3 else randf_range(0.9, 1.6)
		return
	var v := (h - y).normalized()
	for a in [0.0, 0.7, -0.7, 1.4, -1.4]:
		var m := v.rotated(a) * 1.05 * dt
		if o.bos_mu(q.x + m.x, q.z + m.y, 0.2):
			q.x += m.x
			q.z += m.y
			break
	var u := 1.0 - exp(-dt * 7.0)
	q.fx = lerpf(q.fx, v.x, u)
	q.fz = lerpf(q.fz, v.y, u)
	q.mv = 0.6


func _gor(q: Dictionary, uyuyor: bool, dt: float) -> bool:
	var v := Vector2(o.px - q.x, o.pz - q.z)
	var d := v.length()
	var r := 0.0
	if uyuyor:
		r = 0.0 if o.egiliyor else (4.0 if o.kosuyor and o.mv > 0.1 else (1.6 if o.mv > 0.1 else 0.0))
	else:
		var on: bool = v.normalized().dot(Vector2(q.fx, q.fz).normalized()) > 0.35
		r = (3.6 if on else 0.9) if o.egiliyor else ((9.0 if on else 5.5) if o.kosuyor and o.mv > 0.1 else (7.0 if on else 2.6))
		if o.gizli:
			r *= 0.4
	if d < r and _huzur <= 0.0 and not Oturum.gorunmez:
		if q.sez <= 0.0:
			o.hud.yukselen(q.x, q.z, "?", Color("#ffc95a"), 2.3)
		q.sez = float(q.sez) + dt * (0.8 + 1.4 * (1.0 - d / r))
	else:
		q.sez = maxf(0.0, float(q.sez) - dt * 0.6)
	return q.sez >= 1.0


func _serbest_kare(dt: float) -> void:
	_huzur -= dt
	var canli: Array = _m.filter(func(q): return o.zombi_yon.liste.has(q))
	if canli.is_empty():
		_bitir(true)
		return
	var g: Dictionary = o.zombi_yon.grup["kbkamp"]
	for q in canli:
		if q.ai == "hostile":
			if not _alarm:
				_alarm = true
				Ses.cal("alarmZ", 0.7)
				o.hud.duyur("Fark ettiler!", "Dövüş ya da kaç.", 1.8)
			q["yerde"] = 0.0
			continue
		if _alarm:      # öteki uyanıyor
			q.sez = float(q.sez) + dt * 0.8
			if q.sez >= 1.0:
				q["yerde"] = 0.0
				q.ai = "hostile"
				q.cd = 0.8
			continue
		g.al = true
		g.t0 = 1.0e12
		var uyuyor: bool = q == _m[1]
		if uyuyor:
			q["yerde"] = 9.0
		else:
			_yuru(q, dt)
		if _gor(q, uyuyor, dt):
			q["yerde"] = 0.0
			q.ai = "hostile"
			q.cd = 0.7
			o.hud.yukselen(q.x, q.z, "Kaçıyor! Kalk!", Color("#ffe9b0"), 2.3)
	if not o._bayrak.has("kbE") and Vector2(o.px - ATES.x, o.pz - ATES.y).length() > 25.0:
		_bitir(false)


func _canta_al() -> void:
	_geri_ver()
	_canta_mi.visible = false
	o._bayrak["kbC"] = 1
	Ses.cal("sandik", 0.8)
	if b("kbz") == 2:
		o.hud.duyur("Eşyaların geri geldi", "", 2.2)
	else:
		o.hud.duyur("Eşyaların geri geldi", "Kaç ya da ikisiyle kapış. Sandıkta da bir şey var.", 3.2)
	o.kaydet()


func _sandik_ac() -> void:
	if b("kbS2") == 1:
		return
	o._bayrak["kbS2"] = 1
	Ses.cal("sandik", 1.0)
	for e in [["mermi", 6], ["bandaj", 2], ["konserve", 2], ["demir", 3]]:
		var n: int = o.ver(e[0], e[1])
		if n < e[1]:
			o.yere_birak(e[0], e[1] - n, o.px, o.pz)
	o.xp_ekle(20)
	_konus([["KARA BAYRAK NOTU", "“Uçağı bırakın, adamı bulun. Telsizi bilen tek kişi o. Sağ istiyorum. Bora”"]], func() -> void: o.kaydet())


func _bitir(kapisti: bool) -> void:
	asama = 0
	for q in _m:
		if o.zombi_yon.liste.has(q):
			_kaldir(q)
	_m = []
	o._bayrak["kbz"] = 2
	o._bayrak["kbD"] = 1
	o.xp_ekle(60)
	if o._bayrak.has("kbE"):
		o.hud.duyur("Kurtuldun", "Çantanı ateşin yanından al, sonra kampa dön.", 3.4)
	else:
		o.hud.duyur("Kurtuldun", ("Kampta seni merak ediyorlar." if b("kbS2") == 1 else "Sandıklarına bak, sonra kampa dön.") if kapisti else "İzini kaybettiler. Kampa dön.", 3.4)
	o.kaydet()


## Düşersen baştan başlanmaz: ipi kestiğin yerdesin, aldıysan çantan sende
func dus() -> void:
	if _dus:
		return
	_dus = true
	var tw := create_tween()
	tw.tween_property(o.oyuncu, "otur", 1.0, 0.35)
	await _karart(1.0, 1.2)
	await _bekle(0.5)
	o.oyuncu.otur = 0.0
	o.can = o.can_max() * 0.8
	o.enerji = 100.0
	o.aclik = maxf(o.aclik, 40.0)
	o.su = maxf(o.su, 40.0)
	o.zehir = 0.0
	o.olu = false
	_basla_kamp()
	if not o.egiliyor:
		o._egil(true)
	await _karart(0.0, 0.9)
	_dus = false
	o.hud.duyur("Seni geri sürüklediler", "İp gevşek kalmış. Bir daha dene.", 3.0)


# ------------------------------------------------------------ kampa dönüş
func _donus_kare() -> void:
	var y := Vector2(o.px, o.pz)
	if y.distance_to(KAMP) > 13.0 or o.ic or o.kilit or not o.npc_yon.dalga.is_empty():
		return
	for n in o.npc_yon.liste:
		if n.id == "elif" and not n.has("kac") and o.kacis_yon.guvenli():
			o._bayrak["kbD"] = 2
			n["kac"] = {"ev": Vector2(n.x, n.z), "yaw": float(n.yaw), "h": y, "sakin": 0.0, "don": false, "sik": 0.0, "tkr": 0.0, "kos": _kavus, "kt": 0.0}
			o.hud.yukselen(n.x, n.z, "Döndün!", Color("#ffe9b0"), 2.0)
			return


func _kavus() -> void:
	o._bayrak.erase("kbD")
	_konus([
		["AZRA", "Döndün! Çadırın arkasından gördüm, seni götürdüler."],
		["SEN", "Sen saklandın mı?"],
		["AZRA", "Hiç kimse bulamadı beni. Saklambaçta hep kazanırım."],
		["CANSEL HANIM", "Bizim yüzümüzden gittin. Bu ateşin başında yerin hep var, bunu bil."]], func() -> void:
			o.xp_ekle(40)
			o.hud.duyur("Kampa döndün", "Mehmet Amca’ya da uğra.", 3.0)
			o.kaydet())


func gorev() -> Dictionary:
	if asama == 2:
		return {"t": "İpi kes", "h": "Nöbetçi bakmazken düğmeyi basılı tut, dönünce bırak."}
	if o._bayrak.has("kbE") and (asama == 3 or b("kbz") == 2):
		return {"t": "Çantanı geri al", "h": "Ateşin arkasında. Eğilerek yürü, nöbetçinin önünden geçme." if asama == 3 else "Kara Bayrak’ın kampında kaldı, uçak enkazının güneyinde."}
	if asama == 3:
		return {"t": "Kurtul", "h": "Kuzeydoğuya, kampa kaç ya da ikisiyle de kapış."}
	if b("kbD") > 0:
		return {"t": "Kampa dön", "h": "Seni merak ediyorlar. Haritada sarı işaretli."}
	return {}


func hedef() -> Vector2:
	return CANTA if o._bayrak.has("kbE") else KAMP + Vector2(-0.5, 2.0)


func kare(dt: float) -> void:
	if o.bolge != "sessiz_vadi":
		return
	if asama == 2 and _m.size() == 2:
		_m[1]["yerde"] = 9.0
		for q in _m:
			q.ai = "guard"
		o.zombi_yon.grup["kbkamp"].t0 = 1.0e12
		_bagli_kare(dt)
	elif asama == 3:
		_serbest_kare(dt)
	elif asama == 0 and b("kbD") > 0:
		if b("kbD") == 2 and not o.npc_yon.liste.any(func(n): return n.has("kac") and n.kac.has("kos")):      # yarıda kaldıysa yeniden
			o._bayrak["kbD"] = 1
		_donus_kare()
