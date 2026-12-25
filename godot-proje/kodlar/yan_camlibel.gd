extends "res://kodlar/yan_bolum.gd"
## Çamlıbel (yan bölge, Hapishane’den sonra): adadan önceki son üs. Fener zinciriyle kafileyi yukarı çıkar, dürbünle adayı gör.
## _bayrak.cam: 0 Fikret’le konuş · 1 altı feneri yak, kafile gelene kadar yanık tut · 2 dürbün (kayıt 8, yedinci bina) · 3 fenerler için karar · 4 bitti
## camSoz: 1 fenerler her gece yansın, 2 sönsün · camGun: ortak kazan
const F := "MUHTAR FİKRET"
const KISI := [["fikret", F, "m", "npc_fikret", Vector2(82.6, 81.6)], ["zehra", "ZEHRA", "f", "cif", Vector2(79.0, 81.4)], ["cevat", "CEVAT USTA", "m", "ins", Vector2(85.6, 83.6)], ["nalan", "NALAN ÖĞRETMEN", "f", "npc_sevgi", Vector2(109.4, 63.4)], ["omer", "ÖMER", "m", "isz", Vector2(76.4, 85.4)]]
const DURBUN := Vector2(111.4, 62.0)
const SEDIR := Vector2(87.4, 87.0)
const KAZAN := Vector2(80.0, 82.2)
const N := 6
const YOL := 46.0          # kafilenin yolu (sn)
var _yanik := [false, false, false, false, false, false]
var _md: Array = []
var _sonen := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _yol: PackedVector2Array
var _kaf: Array = []
var _u := 0.0
var _basladi := false
var _dt := 6.0
var _dur := false
var _gez: Control


func _init() -> void:
	K = "cam"
	SON = 4


func _f(i: int) -> Vector2:
	return _yer("fener%d" % i)


func _kur() -> void:
	for i in N:
		_ix("fener%d" % i, _f(i) + Vector2(0.3, 0.9), 1.9, func() -> String: return "FENERİ YAK" if b() == 1 and not _yanik[i] else "", func() -> void:
			_isle(_f(i) + Vector2(0.3, 0.9), 1.6, "FENER YAKILIYOR", _fener_yak.bind(i, true)))
	_ix("durbun", DURBUN + Vector2(0, 1.2), 2.0, func() -> String: return "DÜRBÜNE BAK" if b() >= 2 else "", _durbun)
	_ix("sedir", SEDIR + Vector2(0, 1.5), 1.8, func() -> String: return "SEDİRDE UYU" if b() == 4 else "", func() -> void: o.insa_yon._uyu({"x": SEDIR.x, "z": SEDIR.y}))
	_ix("kazan", KAZAN + Vector2(0, 1.2), 1.7, func() -> String: return "ORTAK KAZANDAN AL" if b() == 4 and int(bv("Gun", -1)) != o.gun else "", _kazan)


func _basla() -> void:
	for q in KISI:
		_kisi(q[0], q[1], q[4], randf_range(-0.4, 0.4), q[2], q[3])
	for i in N:
		_md.append(null)
		_fener_yak(i, false, b() >= 2 and int(bv("Soz", 1)) != 2)
	if b() >= 2:
		_ahali()
	if b() == 4:
		_model("yaSedir", SEDIR)
		_kapat(SEDIR, 1.0, 2.0)
	_model("yaDurbun", DURBUN, -0.9)


func _fener_yak(i: int, ses: bool, yan := true) -> void:
	_yanik[i] = yan
	_sonen[i] = 0.0
	if _md[i] != null:
		_md[i].queue_free()
	_md[i] = _model("yaFener1" if yan else "yaFener0", _f(i), 0.0 if i % 2 == 0 else PI)
	var L: Array = o.veri.kampAtes
	for q in L.duplicate():
		if q.size() > 3 and q[3] == i:
			L.erase(q)
	if yan:
		L.append([_f(i).x, _f(i).y, 1.6, i])
	if ses:
		Ses.cal("yaniyor", 0.7)
		var n := _yanik.count(true)
		o.hud.yukselen(_f(i).x, _f(i).y, "FENER %d/6" % n, Color("#ffcf70"), 2.4)
		o.dg_goster()
		if n == N and not _basladi:
			_basladi = true
			_dt = 5.0
			_kafile_kur()
			o.hud.duyur("Kafile yola çıktı", "Fenerleri söndürtme. Karanlıkta yürüyemezler.", 3.4)
			Ses.cal("can", 0.7)


# ---------------- 1: kafile ----------------
func _kafile_kur() -> void:
	_yol = _rota(_f(0) + Vector2(-1.4, 2.4), KAZAN + Vector2(0, 5.0))
	_u = 0.0
	for i in 6:
		var d := KARAKTER.new()
		o.add_child(d)
		d.kur(["f", "m", "f", "m", "f", "m"][i], ["cif", "isz", "npc_handan", "ins", "isz", "cif"][i], false, true)
		d.tint = [Color.WHITE, Color(0.9, 0.95, 1), Color.WHITE, Color(1, 0.94, 0.88), Color(0.95, 0.88, 0.85), Color.WHITE][i]
		_kaf.append(d)


func _kafile_kare(dt: float) -> void:
	if not _basladi or _yol.is_empty():
		return
	var hz := _yanik.count(false) == 0
	if hz != not _dur:
		_dur = not hz
		if _dur:
			o.ipucu("Fener söndü! Kafile karanlıkta durdu.")
	if hz:
		_u = minf(1.0, _u + dt / YOL)
	for i in _kaf.size():
		var s: float = maxf(0.0, _u * 1.12 - i * 0.022) * (_yol.size() - 1)
		var k := clampi(int(s), 0, _yol.size() - 2)
		var p: Vector2 = _yol[k].lerp(_yol[k + 1], clampf(s - k, 0.0, 1.0)) + Vector2(0.5 if i % 2 else -0.5, 0)
		var y: Vector2 = _yol[mini(k + 2, _yol.size() - 1)] - _yol[k]
		var d: Node3D = _kaf[i]
		if hz and _u < 1.0:
			d.walk += dt * 6.5
			d.move = 0.8
			if y.length() > 0.1:
				d.yaw = lerp_angle(d.yaw, atan2(y.x, y.y), 0.1)
		else:
			d.move = 0.0
		d.position = Vector3(p.x, 0, p.y)
		d.poz()
	if _u >= 1.0:
		_basladi = false
		for q in o.zombi_yon.liste:
			q.erase("kal")
		_sahne = true
		_konus([[F, "On sekiz, on dokuz, yirmi. Yirmi bir. Yirmi iki."], [F, "Hepsi burada. Fazlası var. İki çocuk yolda katılmış."], ["NALAN ÖĞRETMEN", "Çocuklar denizi soruyor. Sırtta eski bir dürbün var, sabah olunca oradan ada görünür."]], func() -> void:
			_sahne = false
			o.tod = 0.27
			_ilerle(2, "Yayladan deniz", "Sırttaki dürbüne git.", 260))


func _saldiran_kare(dt: float) -> void:
	if not _basladi:
		return
	_dt -= dt
	if _dt <= 0.0:
		_dt = 10.0
		var L: Array = range(N).filter(func(i): return _yanik[i])
		if not L.is_empty():
			var i: int = L[randi() % L.size()]
			for q in _saldir(_f(i), 2 + (1 if _u > 0.5 else 0), 9.0, 14.0):
				q.ch = false
				q["fn"] = i
				q.snd = {"yol": _rota(Vector2(q.x, q.z), _f(i) + Vector2(0, 0.9)), "i": 0, "t": 1.0, "hiz": 1.7}
	for i in N:
		if not _yanik[i]:
			continue
		if _yakin(_f(i), 1.7) > 0:
			_sonen[i] += dt
			if _sonen[i] > 3.0:
				Ses.cal("bmetal", 0.9)
				_fener_yak(i, false, false)
				o.dg_goster()
		else:
			_sonen[i] = maxf(0.0, _sonen[i] - dt)


func _ahali() -> void:
	if not _kaf.is_empty():
		return
	for i in 6:
		var p: Vector2 = [Vector2(72.4, 88.6), Vector2(74.2, 89.4), Vector2(84.0, 88.4), Vector2(89.6, 80.6), Vector2(71.0, 84.8), Vector2(91.0, 82.0)][i]
		if not o.bos_mu(p.x, p.y, 0.3):
			continue
		_kisi("kafile%d" % i, ["GÜLSÜM", "HAYRİ", "SEHER", "TURAN", "ASLI", "MURTAZA"][i], p, randf() * TAU, ["f", "m", "f", "m", "f", "m"][i], ["cif", "isz", "npc_handan", "ins", "isz", "cif"][i])


# ---------------- 2: dürbün ----------------
func _durbun() -> void:
	if not o._bayrak.has("rec8"):
		_konus([["SEN", "Dürbünün ayağına bir kaset bantlanmış."]], func() -> void: o.rec_cal(8, _bak))
	else:
		_bak()


func _bak() -> void:
	if _gez != null:
		return
	get_tree().paused = true
	_gez = preload("res://kodlar/ada_durbun.gd").new()
	_gez.f = o.hud.yazi_tipi(800)
	_gez.bitti.connect(func(ok: bool) -> void:
		_gez.get_parent().queue_free()
		_gez = null
		get_tree().paused = false
		if ok and b() == 2:
			_konus([["SEN", "Yedi. Çan kulesi var, ama çanı susmuş."], ["SEN", "Aya Yani. Kırk gündür aradığım kapı orada."], ["NALAN ÖĞRETMEN", "Çocuklar da saydı. Onlar da yedi dedi."]], func() -> void: _ilerle(3, "B-7", "Fikret bir şey soracak.", 220)))
	var kat := CanvasLayer.new()   # düğmelerin üstünde
	kat.layer = 30
	kat.process_mode = Node.PROCESS_MODE_ALWAYS
	o.add_child(kat)
	kat.add_child(_gez)


# ---------------- konuşmalar ----------------
func konus(n: Dictionary) -> bool:
	if str(n.id).begins_with("kafile"):
		_konus([[n.ad, ["Fenerleri görünce ağladım. Birinin bizi beklediği hiç aklıma gelmemişti.", "Yolda saydım, altı tane. Altısını da yaktın.", "Çocuk uyudu. Kırk gündür ilk kez üstü örtülü.", "Denizi göreceğimi söyleseler güler geçerdim."][hash(n.id) % 4]]])
		return true
	if str(n.id) in ["zehra", "cevat", "nalan", "omer"]:
		_konus([[n.ad, {"zehra": "Kazan burada, tuz burada. Gerisi kolay.", "cevat": "Fenerleri ben astım. Yakması senden.", "nalan": "Çocuklara saymayı öğrettim. Denizden önce sayı gerekiyor.", "omer": "Ağaç taklidini bıraktım. Artık nöbetçiyim."}[n.id]]])
		return true
	if str(n.id) != "fikret":
		return false
	match b():
		0:
			_konus([[F, "Hapishaneden sağ çıkan ilk sensin. Yazdım."], [F, "Burası son durak. Bundan sonrası deniz."], [F, "Vadiden yirmi iki kişi daha geliyor. Yayını duymuşlar. Güney patikasında bekliyorlar, karanlıkta yolu bulamazlar."],
				["CEVAT USTA", "Patikaya altı fener astım. Hepsi birden yanarsa yol görünür."], [F, "Işık zombiyi de çağırır. Söndürürlerse kafile durur. Söneni yeniden yakarsın."]], func() -> void:
					o.tod = 0.79
					_ilerle(1, "Fener zinciri", "Altı feneri yak, kafile gelene kadar yanık tut.", 60))
		1: _konus([[F, "Yirmi iki kişi. Saymadan uyumam."]])
		2: _konus([[F, "Dürbün doğudaki sırtta. Ben bakamam, gözüm listeden başka şey seçmiyor."]])
		3:
			_sor([[F, "Yedi mi? Yazdım."], [F, "Bir şey soracağım. Cevat fenerleri her gece yakmak istiyor. Yolda kalan görsün diye."], [F, "Ama ışığı gören yalnız insan değil. Burada çocuk var."]],
				"SEN", "Altı fener rüzgârda sallanıyor.", [["Her gece yansın", _karar.bind(1)], ["Sönsün, çocuklar uyusun", _karar.bind(2)]])
		_:
			var L := ["Dün gece iki avcı ışığı görüp geldi. Tüfekleri var. Listeye yazdım.", "Selim’in adını yaylada da okudum. Rüzgâr cevap verdi, saymadım.", "Adadan dönerken yukarı bak. Fener yanıyorsa buradayız."] if int(bv("Soz")) == 1 else ["Gece karanlık, çocuklar uyuyor. İyi karar.", "Selim’in adını yaylada da okudum. Rüzgâr cevap verdi, saymadım.", "Adadan dönersen patikayı biliyorsun. Işık yok, ama biz varız."]
			bs("L", int(bv("L")) + 1)
			_konus([[F, L[(int(bv("L")) - 1) % 3]]])
	return true


func _karar(k: int) -> void:
	bs("Soz", k)
	_konus([[F, "O zaman nöbeti de yazıyorum. Her fenere bir isim."]] if k == 1 else [[F, "Söndürürüz. Yolu bilen gelir, bilmeyene Allah yardım etsin."], [F, "Fener yağı sana kalsın. İşine yarar."]], func() -> void:
		_ver([["ilkYardim", 2], ["fisek", 6], ["benzin", 1], ["mermi", 12]] + ([] if k == 1 else [["yakit", 2], ["mesale", 2], ["konserve", 4]]))
		bs("Gun", o.gun)
		_model("yaSedir", SEDIR)
		_kapat(SEDIR, 1.0, 2.0)
		_yer_ac()
		if k == 2:
			for i in N:
				_fener_yak(i, false, false)
		_ilerle(4, "Son üs", "Çamlıbel senin de evin: sedir, ortak kazan.", 480, true))


func _kazan() -> void:
	bs("Gun", o.gun)
	Ses.cal("pick", 0.9)
	_ver([["pPilav", 2], ["su", 1]])
	o.kaydet()


func gorev() -> Dictionary:
	match b():
		0: return {"t": "Yayladaki duman", "h": "Muhtar Fikret kafileyi buraya çıkarmış. Onunla konuş.", "p": _p(KISI[0][4] + Vector2(0, 1.4))}
		1:
			var en := -1
			var ed := INF
			for i in N:
				var d := _f(i).distance_to(Vector2(o.px, o.pz))
				if not _yanik[i] and d < ed:
					ed = d
					en = i
			if en < 0:
				return {"t": "Kafileyi koru", "h": "Fenerlerin sönmesine izin verme."}
			return {"t": "Fenerler (%d/6)" % _yanik.count(true), "h": "Güney patikasındaki sönük feneri yak.", "p": _p(_f(en) + Vector2(0.3, 0.9))}
		2: return {"t": "Sırttaki dürbün", "h": "Doğudaki sırttan ada görünüyor. Dürbüne bak.", "p": _p(DURBUN + Vector2(0, 1.2))}
		3: return {"t": "Fikret’le konuş", "h": "Fenerler için karar vereceksin.", "p": _p(KISI[0][4] + Vector2(0, 1.4))}
	return {}


func tamam() -> Dictionary:
	return {"t": "Çamlıbel tamam", "h": "Son üssün burası. Bundan sonrası deniz."}


func _oldu() -> void:
	if b() == 1:
		_basladi = false
		for d in _kaf:
			d.queue_free()
		_kaf.clear()
		for i in N:
			if _yanik[i]:
				_fener_yak(i, false, false)


func _kare(dt: float) -> void:
	if b() == 1:
		if o.tod > 0.9:
			o.tod = 0.9
		elif o.tod < 0.76 and o.tod > 0.05:
			o.tod = 0.79
		_saldiran_kare(dt)
		_kafile_kare(dt)


func _bar_ciz() -> void:
	super()
	if _is.is_empty() and _basladi:
		_cubuk("KAFİLE DURDU" if _dur else "KAFİLE YÜRÜYOR", _u, Color("#ffcf70"), Color("#ff9a7a") if _dur else Color("#ffe9b0"))
		for i in N:
			if not _yanik[i]:
				_ok(_f(i), "SÖNDÜ", 1.0, Color("#ff9a7a"))
			elif _sonen[i] > 0.4:
				_ok(_f(i), "FENERE VURUYORLAR", 1.0, Color("#ffcf70"))
