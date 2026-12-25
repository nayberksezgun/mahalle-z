extends "res://kodlar/yan_bolum.gd"
## Belediye (yan bölge): kırk bin kişilik şehir. Hastanenin önündeki sürü vurarak bitmez, sesle çekilir.
## _bayrak.bel: 0 Yıldız’la tanış · 1 üç kollu sireni hazırla · 2 sürüyü uzaklaştır, hastaneye gir · 3 haberi Yıldız’a götür · 4 bitti
## belK: hazır sirenler · belSoz: 1 ekibini bulmaya sahile indi, 2 istasyonda kaldı · belGun: günlük erzak · belArsiv: Sarnıç’ın yeri bulundu
## Ödül: el sireni (firlat.gd): yere konur, sürüyü kendine çeker, geri alınır.
const Y := "İTFAİYECİ YILDIZ"
const KISI_YER := Vector2(125.6, 75.2)
const SEDIR := Vector2(134.4, 75.4)
const AD := ["Hal", "Otogar", "Kuzey çarşısı"]
const ADB := ["HAL", "OTOGAR", "KUZEY ÇARŞISI"]
const SURU := 15
const CALMA := 42.0
var _suru: Array = []
var _cal := -1            # çalan siren
var _cal_t := 0.0
var _ara := 0.0
var _dur_t := 0.0
var _dugme: Button
var _rotalar := {}


func _init() -> void:
	K = "bel"
	SON = 4


func _onu() -> Vector2:
	return _yer("hastane") + Vector2(0, 2.6)


func _hazir_mi(i: int) -> bool:
	return (bv("K", []) as Array).any(func(q): return int(q) == i)


func _kur() -> void:
	for i in 3:
		_ix("siren%d" % i, _yer("siren%d" % i) + Vector2(0, 1.2), 2.2, func() -> String: return "SİRENİN KOLUNU ÇEVİR" if b() == 1 and not _hazir_mi(i) else "", _cevir.bind(i))
	_ix("kapi", _onu() + Vector2(0, 0.2), 2.4, func() -> String: return "HASTANE KAPISINI ZORLA" if b() == 2 else "", _kapi)
	_ix("arsiv", _yer("belediye") + Vector2(-5.4, 1.8), 2.0, func() -> String: return "SU HARİTASINA BAK" if not bv("Arsiv") else "", _arsiv)
	_ix("sedir", SEDIR + Vector2(0, 1.5), 1.8, func() -> String: return "SEDİRDE UYU" if b() == 4 else "", func() -> void: o.insa_yon._uyu({"x": SEDIR.x, "z": SEDIR.y}))
	_ix("dolap", KISI_YER + Vector2(-1.7, 0.4), 1.7, func() -> String: return "BUGÜNKÜ ERZAĞI AL" if b() == 4 and int(bv("Gun", -1)) != o.gun else "", _erzak)
	_dugme = _dugme_kur("SİREN ÇALDIR", _siren_sec)


func _basla() -> void:
	if b() < 4 or int(bv("Soz")) == 2:
		_kisi("yildiz", Y, KISI_YER, 0.3, "f", "itf")
	if b() == 4:
		_sedir_koy()
	if b() == 2:
		_suru_kur()


func _sedir_koy() -> void:
	_model("yaSedir", SEDIR)
	_kapat(SEDIR, 1.0, 2.0)


# ---------------- 1: sirenler ----------------
func _cevir(i: int) -> void:
	var p := _yer("siren%d" % i) + Vector2(0, 1.2)
	_saldir(p, 2, 12.0, 16.0)
	_isle(p, 8.0, "KOL ÇEVRİLİYOR", func() -> void:
		var L: Array = bv("K", [])
		L.append(i)
		bs("K", L)
		Ses.cal("alarmZ", 0.9, 0.8)
		o.xp_ekle(60)
		if L.size() < 3:
			o.hud.duyur("%s sireni hazır (%d/3)" % [AD[i], L.size()], "Yıldız artık bunu istasyondan çalabilir.", 2.6)
			o.dg_goster()
			o.kaydet()
			return
		_konus([[Y, "Üçünün de ışığı yandı burada. Eline sağlık."], [Y, "Telsizin açık kalsın. Hangisini istersen söyle, çalayım. Sürü sese yürür."],
			[Y, "Ama dikkat et: yürürken önünde durma. Siren susunca da dönerler."]], func() -> void:
				_suru_kur()
				_ilerle(2, "Sürüyü çek", "Hastanenin önünü boşalt, kapıyı zorla.", 150)),
		func() -> void:
			Ses.cal("creak", 1.0, 1.4)
			o.zombi_yon.ses(o.px, o.pz, 17.0))


# ---------------- 2: sürü ----------------
func _suru_kur() -> void:
	var m := _onu()
	for i in SURU:
		for d in 40:
			var p := m + Vector2(randf_range(-7.5, 7.5), randf_range(-0.6, 5.0))
			if o.zombi_yon._bos(p.x, p.y):
				var q: Dictionary = o.zombi_yon.yarat(p.x, p.y, 4.0, "", "", "normal" if i > 1 else "zirhli")
				q["kal"] = 1
				q["dyz"] = 0.8
				_suru.append(q)
				break


func _yolla(i: int, geri: bool) -> void:
	for q in _suru:
		if is_instance_valid(q.node) and not q.ch:
			_gonder(q, i, geri)


func _gonder(q: Dictionary, i: int, geri: bool) -> void:
	if not _rotalar.has(i):
		_rotalar[i] = _rota(_onu() + Vector2(0, 1.0), _yer("siren%d" % i) + Vector2(0, 1.6))
	var L: PackedVector2Array = _rotalar[i].duplicate()
	if geri:
		L.reverse()
	var k := 0
	var kd := INF
	for j in L.size():
		var d := L[j].distance_to(Vector2(q.x, q.z))
		if d < kd:
			kd = d
			k = j
	if kd > 9.0:   # yoldan uzak düşen, yolunu kendi bulur
		L = _rota(Vector2(q.x, q.z), L[L.size() - 1])
		k = 0
	var kay := PackedVector2Array()   # herkes aynı çizgide yürümesin
	var s := Vector2(randf_range(-1.1, 1.1), randf_range(-0.9, 0.9))
	for n in L:
		kay.append(n + s if o.bos_mu(n.x + s.x, n.y + s.y, 0.4) else n)
	q["dur"] = randf_range(0.0, 2.5)
	q.snd = {"yol": kay, "i": k, "t": 1.0, "hiz": randf_range(1.9, 2.5) if not geri else randf_range(1.2, 1.6)}


func _siren_sec() -> void:
	if _cal >= 0 or b() != 2 or o.ic:
		return
	var S: Array = []
	for i in 3:
		S.append(["%s sireni" % AD[i], func() -> void:
			_cal = i
			_cal_t = CALMA
			_ara = 0.0
			o.hud.duyur("%s sireni çalıyor" % AD[i], "Sürü oraya yürüyor. Yoldan çekil.", 2.6)
			_yolla(i, false)])
	S.append(["Bekle", func() -> void: pass])
	_sor([], Y, "Hangisini çalayım?", S)


func _suru_kare(dt: float) -> void:
	_suru = _suru.filter(func(q): return q.hp > 0.0 and is_instance_valid(q.node))
	if _cal >= 0:
		_cal_t -= dt
		_ara -= dt
		var s := _yer("siren%d" % _cal)
		if _ara <= 0.0:
			_ara = 1.35
			Ses.cal("alarmZ", clampf(1.0 - Vector2(o.px, o.pz).distance_to(s) / 90.0, 0.16, 0.9), 0.85)
			for q in _suru:   # kovalamayı bırakan yeniden sese döner
				if not q.ch and q.snd == null and Vector2(q.x, q.z).distance_to(s) > 9.0:
					_gonder(q, _cal, false)
		if _cal_t <= 0.0:
			_yolla(_cal, true)
			_cal = -1
			o.ipucu("Siren sustu. Sürü hastaneye dönüyor!")
	else:
		_dur_t -= dt
		if _dur_t <= 0.0:
			_dur_t = 2.0
			for q in _suru:   # hastanenin telsizi onları kapıda tutar
				if not q.ch and q.snd == null and Vector2(q.x, q.z).distance_to(_onu()) > 6.5:
					var L := _rota(Vector2(q.x, q.z), _onu() + Vector2(randf_range(-5, 5), randf_range(0.4, 3.0)))
					q.snd = {"yol": L, "i": 0, "t": 1.0, "hiz": 1.3}


func _kapi() -> void:
	if _yakin(_onu(), 7.0) > 4:
		o.ipucu("Kapının önü kalabalık. Önce sireni çaldır.")
		return
	_isle(_onu() + Vector2(0, 0.2), 9.0, "KAPI ZORLANIYOR", _icerde, func() -> void:
		Ses.cal(["bmetal", "creak"][randi() % 2], 0.8))


func _icerde() -> void:
	Ses.cal("door", 1.0)
	_sahne = true
	_konus([["SEN", "Koridor boş. Sedyeler duvara dizilmiş, kapılar açık bırakılmış."], ["TELSİZ", "“…hastanedeyiz. On bir kişiyiz. Kapı dayanmaz. Lütfen gelin…”"],
		["SEN", "Ses hemşire odasından geliyor. Bant başa sarıp duruyor."], ["NOT", "“İtfaiye geldi. On bir kişi, iki merdiven, arka pencere. Telsizi susturacak vakit olmadı. Bizi duyan olursa: kurtulduk. Hemşire Suna.”"],
		["NOT", "Altında dört imza daha var. Yanlarına küçük birer baret çizilmiş."], ["SEN", "Kırk gündür yardım istemiyor. Haber veriyor."]], func() -> void:
			_sahne = false
			Ses.cal("tik", 1.0)
			_ver([["ilkYardim", 2], ["bandaj", 4], ["pil", 3], ["mermi", 12]])
			o.ipucu("Telsizi kapattın. Sokak ilk kez sessiz.")
			for q in _suru:
				q.erase("kal")
				q.snd = null
			_suru.clear()
			_cal = -1
			_ilerle(3, "Cevap verilmiş çağrı", "Notu Yıldız’a götür.", 260))


# ---------------- 3-4: Yıldız ----------------
func konus(n: Dictionary) -> bool:
	if str(n.id) != "yildiz":
		return false
	match b():
		0:
			_konus([[Y, "Alçak sesle konuş. Şehir duyar."], [Y, "Burada kırk bin kişi vardı. Çoğu hâlâ burada. Ayakta."], ["SEN", "Kardeşimi arıyorum. Atlas."],
				[Y, "Geçti. Gündüz saklandı, gece yürüdü. Akıllı adam."], [Y, "Şunu dinle."], ["TELSİZ", "“…hastanedeyiz. On bir kişiyiz. Kapı dayanmaz. Lütfen gelin…”"],
				[Y, "Kırk gündür çalıyor. Ekibim o çağrıya gitti, nöbetçi bendim. Dönmediler."], [Y, "Kapının önünde koca bir sürü var. Vurarak bitmez. Ama sesi severler."],
				[Y, "Şehirde üç kollu siren var. Kollarını çevir, hazır olsunlar. Gerisini buradan ben çalarım."]], func() -> void: _ilerle(1, "Üç siren", "Hal, otogar ve kuzey çarşısı.", 50))
		1: _konus([[Y, "%d siren hazır. Kolu çevirirken ses çıkar, arkanı kolla." % (bv("K", []) as Array).size()]])
		2: _konus([[Y, "Otogar en yakını, çabuk gider çabuk döner. Hal uzak, sana vakit bırakır."], [Y, "Telsizden söyle, çalayım."]])
		3:
			_sor([["SEN", "Hemşire odasında bu vardı."], [Y, "Bu… Kaan’ın imzası. Bareti hep yamuk çizerdi."], [Y, "Dördü de sağ. On bir kişiyi de almışlar."], [Y, "Kırk gün kendime kızdım. Meğer çağrı çoktan cevaplanmış."],
				[Y, "Al, bu el sireni benim. Yere koy, uzaklaş. Sürü ona gider."], [Y, "Peki ben? Kamyon çalışıyor. Sahile indilerse yetişirim. Ama gidersem burada sireni çalacak kimse kalmaz."]],
				"SEN", "Yola çıkan mı olsun, yol gösteren mi?", [["Git, ekibini bul", _karar.bind(1)], ["Kal, şehir seni duysun", _karar.bind(2)]])
		_:
			var L := ["Bugün iki kişi geçti. Sireni duyup gelmişler. Çorba verdim, yola koydum.", "Telsiz susunca uykum geldi. Kırk gündür ilk kez.", "Hastaneye bir daha bakma. Orada artık kimse beklemiyor."]
			bs("L", int(bv("L")) + 1)
			_konus([[Y, L[(int(bv("L")) - 1) % 3]]])
	return true


func _karar(k: int) -> void:
	bs("Soz", k)
	_konus([[Y, "O zaman son nöbetim bu akşam. Yarın kamyonla sahile iniyorum."], [Y, "İstasyon sende. Sedir de, dolap da."], [Y, "Denizde sıkışırsan siren çal. İtfaiye gelir."]] if k == 1 else
		[[Y, "Kalırım. Birinin cevap vermesi lazım."], [Y, "Sedir senin. Dolapta her gün bir şey bulunur."]], func() -> void:
			_ver([["elSireni", 1], ["benzin", 1]])
			bs("Gun", o.gun)
			_sedir_koy()
			_yer_ac()
			_ilerle(4, "El sireni alındı", "Çantadan ya da hızlı slottan yere koy.", 420, true))


func _erzak() -> void:
	bs("Gun", o.gun)
	Ses.cal("pick", 0.9)
	_ver([["konserve", 1], ["su", 1], ["bandaj", 1]])
	o.kaydet()


func _arsiv() -> void:
	Ses.cal("paper", 0.8)
	_konus([["SU HARİTASI", "Belediyenin girişinde eski bir pano. Şehrin bütün su boruları tek bir noktada toplanıyor."], ["SU HARİTASI", "“Sarnıç, M.S. 5. yy. Hâlâ dolu. Kapakları kapalı tutunuz.”"],
		["SEN", "Biri kurşun kalemle bir ok çizmiş. Yanında üç harf: ATL."]], func() -> void:
			bs("Arsiv", 1)
			o.xp_ekle(80)
			o.hud.duyur("Gizli yer: Sarnıç", "Haritada açıldı.", 3.4)
			Ses.cal("gorevYeni", 0.9)
			o.kaydet())


func gorev() -> Dictionary:
	match b():
		0: return {"t": "İtfaiye istasyonu", "h": "Şehrin doğusunda ışığı yanan tek bina. İçeride biri var.", "p": _p(KISI_YER)}
		1:
			var en := -1
			var ed := INF
			for i in 3:
				var d := _yer("siren%d" % i).distance_to(Vector2(o.px, o.pz))
				if not _hazir_mi(i) and d < ed:
					ed = d
					en = i
			return {"t": "Sirenler (%d/3)" % (bv("K", []) as Array).size(), "h": "%s sireninin kolunu çevir. Ses çıkarır, arkanı kolla." % AD[maxi(en, 0)], "p": _p(_yer("siren%d" % maxi(en, 0)) + Vector2(0, 1.2))}
		2: return {"t": "Hastaneye gir", "h": "Siren çaldır, sürü uzaklaşınca kapıyı zorla.", "p": _p(_onu())}
		3: return {"t": "Notu Yıldız’a götür", "h": "İstasyonda bekliyor.", "p": _p(KISI_YER)}
	return {}


func tamam() -> Dictionary:
	return {"t": "Belediye tamam", "h": "İstasyon artık üssün. Dolapta her gün erzak var."}


func _kare(dt: float) -> void:
	_dugme.visible = b() == 2 and _cal < 0 and not o.ic and not _sahne and _is.is_empty()
	if b() == 2 or not _suru.is_empty():
		_suru_kare(dt)


func _bar_ciz() -> void:
	if not _is.is_empty():
		super()
	elif _cal >= 0:
		_cubuk("%s SİRENİ · KAPIDA %d" % [ADB[_cal], _yakin(_onu(), 7.0)], _cal_t / CALMA, Color("#d8643c"))
