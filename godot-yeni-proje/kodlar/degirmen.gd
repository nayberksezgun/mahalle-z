extends Node3D
## Değirmendere (yan bölge): su çarkını yeniden döndürmek. Çark dönerken un öğütür ama sesi zombi çeker; kol çarkı durdurur.
## _bayrak.deg: 0 Halime’yle tanış · 1 su kapağını aç · 2 üç çark kanadı · 3 kanatları tak · 4 üç çuval un öğüt · 5 Halime’ye haber · 6 bitti (değirmen üs olur)
## degK: bulunan kanatlar · degUn: öğütülen çuval · degSoz: 1 kocasını söyledin, 2 sakladın · degGun: ekmeğin son alındığı gün
const KARAKTER := preload("res://kodlar/karakter.gd")
const FIRLAT := preload("res://kodlar/firlat.gd")
const H := "DEĞİRMENCİ HALİME"
const CUVAL := 26.0          # bir çuvalın süresi (çark dönerken)
const CARK := Vector3(61.65, 2.2, 27.5)
const KISI_YER := Vector2(56.9, 33.0)
const SEDIR := Vector2(52.6, 31.6)
const SOZ := {1: ["Düdüğü boynumda. Bazen çalıyorum, sırf ses olsun diye.", "Çuvallar hazır. Denize inersen haber et.", "Sen gelince çarkın sesi başka çıkıyor."],
	2: ["Kapıyı kilitlemedim. İsmail gece gelirse zorlanmasın.", "Bugün iki tabak koydum yine. Alışkanlık.", "Karşı yakada ışık gördüm sandım. Suyun parıltısıymış."]}
var o: Node3D
var donuyor := false
var sikisti := false
var _un := 0.0                # süren çuval 0..1
var _hiz := 0.0
var _cark: MeshInstance3D
var _levha: MeshInstance3D
var _kanat: Array = []
var _bar: Control
var _hazir := false
var _sahne := false
var _oldu := false
var _dog := 0.0
var _gic := 0.0
var _sik := 0.0
var _ismail: Dictionary = {}


func b() -> int:
	return int(o._bayrak.get("deg", 0))


func _yer(k: String) -> Vector2:
	return Vector2(o.veri.adlar[k][0], o.veri.adlar[k][1])


func kur(oyun: Node3D) -> void:
	o = oyun
	var kp := _yer("kapak")
	_levha = o._tek("yaKapakK", Transform3D(Basis.IDENTITY, Vector3(kp.x, 0, kp.y)), Color.WHITE, 0.0, true)
	_cark_kur()
	_ix("kapak", kp + Vector2(-2.6, 0.4), 2.4, func() -> String: return "SU KAPAĞINI AÇ" if b() == 1 else "", _kapak_ac)
	for i in 3:
		var p := _yer("kanat%d" % i)
		_kanat.append(o._tek("yaKanat", Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(p.x, 0.05, p.y)), Color.WHITE, 0.0, true))
		_ix("kanat%d" % i, p, 2.3, func() -> String: return "ÇARK KANADINI AL" if b() == 2 and not _bulundu(i) else "", _kanat_al.bind(i))
	_ix("kol", _yer("kol") + Vector2(0.0, 0.8), 2.2, _kol_ad, _kol)
	_ix("ekmek", Vector2(55.9, 32.2), 1.6, func() -> String: return "BUGÜNKÜ EKMEĞİ AL" if b() == 6 and int(o._bayrak.get("degGun", -1)) != o.gun else "", _ekmek)
	_ix("sedir", SEDIR + Vector2(0, 1.0), 2.0, func() -> String: return "SEDİRDE UYU" if b() == 6 else "", func() -> void: o.insa_yon._uyu({"x": SEDIR.x, "z": SEDIR.y}))
	_bar = Control.new()
	_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.draw.connect(_bar_ciz)
	o.hud.kok.add_child(_bar)


func _ix(k: String, p: Vector2, r: float, lab: Callable, fn: Callable) -> void:
	o.ix_liste.append({"id": "deg_" + k, "x": p.x, "z": p.y, "r": 0.0, "r0": r, "lab": lab, "fn": fn})


func _cark_kur() -> void:
	var aci := 0.0
	if _cark != null:
		aci = _cark.rotation.x
		_cark.queue_free()
	_cark = o._tek("yaCark%d" % (1 if b() >= 4 else 0), Transform3D(Basis.IDENTITY, CARK), Color.WHITE, 0.0, true)
	if _cark != null:
		_cark.rotation.x = aci


func _bulundu(i: int) -> bool:
	return (o._bayrak.get("degK", []) as Array).any(func(q): return int(q) == i)


## Kayıt yüklendikten sonra bir kez
func _basla() -> void:
	_cark_kur()
	var d := KARAKTER.new()
	o.add_child(d)
	d.kur("f", "cif", false, true)
	d.tool_id = "tirpan" if b() < 6 else ""
	var gl := MeshInstance3D.new()
	gl.mesh = Modeller._meshler_ham.get("shadow")
	gl.material_override = o._golge_mat(0.35)
	o.add_child(gl)
	d.position = Vector3(KISI_YER.x, 0, KISI_YER.y)
	gl.position = d.position
	d.yaw = 0.3
	d.poz()
	o.npc_yon.liste.append({"id": "halime", "ad": H, "x": KISI_YER.x, "z": KISI_YER.y, "yaw": 0.3, "node": d, "golge": gl, "yuz": "ciftci_k", "ln": [], "gorlar": []})
	if b() == 1:
		_ismail_koy()
	if b() >= 6:
		donuyor = true
		_sedir_koy()
	_goster()


func _sedir_koy() -> void:
	o._tek("yaSedir", Transform3D(Basis.IDENTITY, Vector3(SEDIR.x, 0, SEDIR.y)), Color.WHITE, 0.0, true)
	o.bitki_temizle(SEDIR.x, SEDIR.y, 0.0, 1.0, 1.4)
	for j in range(int((SEDIR.y - 1.0) * 2.0), int((SEDIR.y + 1.0) * 2.0)):
		for i in range(int((SEDIR.x - 0.5) * 2.0), int((SEDIR.x + 0.5) * 2.0)):
			o.engel[j * o.R2 + i] = 1


func _goster() -> void:
	_levha.position.y = 0.0 if b() < 2 else 1.25
	for i in 3:
		if _kanat[i] != null:
			_kanat[i].visible = b() == 2 and not _bulundu(i)


func _ilerle(n: int, baslik: String, alt := "", xp := 0) -> void:
	o._bayrak["deg"] = n
	if xp > 0:
		o.xp_ekle(xp)
	o.hud.duyur(baslik, alt, 3.4)
	Ses.cal("gorevYeni", 0.8)
	_goster()
	o.dg_goster()
	o.kaydet()


func _konus(l: Array, son := Callable()) -> void:
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(l, func() -> void:
		o.get_tree().paused = false
		if son.is_valid():
			son.call())


func _bekle(s: float) -> void:
	await get_tree().create_timer(s, false).timeout


# ---------------- 1: su kapağı ----------------
## Kapağın başında İsmail bekliyor: yerinden ayrılmaz, yaklaşınca saldırır
func _ismail_koy() -> void:
	var kp := _yer("kapak") + Vector2(-3.4, 1.2)
	_ismail = o.zombi_yon.yarat(kp.x, kp.y, 7.0, "m", "cif", "normal")
	_ismail["kal"] = 1


func _ismail_var() -> bool:
	return not _ismail.is_empty() and o.zombi_yon.liste.has(_ismail)


func _kapak_ac() -> void:
	if _ismail_var():
		o.ipucu("Kapağın başında biri var. Önce ondan kurtul.")
		return
	_sahne = true
	o.kilit = true
	for i in 3:
		Ses.cal("creak", 1.0)
		o.sarsinti = 0.03
		var tw := create_tween()
		tw.tween_property(_levha, "position:y", 0.42 * (i + 1), 0.6)
		await _bekle(0.8)
	Ses.cal("adimSu", 1.0)
	o.kilit = false
	_sahne = false
	_ismail = {}
	o.zombi_yon.ses(o.px, o.pz, 24.0)
	_surule(4, Vector2(o.px, o.pz))
	_konus([["SEN", "Su yürüdü. Ama akıntı çarkın üç kanadını koparıp götürdü."], ["SEN", "Bir de bu var. Pirinç bir düdük, üstüne “İsmail” kazınmış."], ["SEN", "Kocasıydı demek."]],
		func() -> void: _ilerle(2, "Üç çark kanadı", "Dere boyunca aşağıya bak.", 80))


# ---------------- 2-3: kanatlar ----------------
func _kanat_al(i: int) -> void:
	var L: Array = o._bayrak.get("degK", [])
	L.append(i)
	o._bayrak["degK"] = L
	Ses.cal("bwood", 0.9)
	_goster()
	if L.size() < 3:
		o.hud.yukselen(o.px, o.pz, "Kanat %d/3" % L.size(), Color("#ffe9b0"), 2.0)
		o.ipucu(["Kanat taşların arasına sıkışmış. İki tane daha var.", "Bu da kıyıya vurmuş. Bir tane daha var."][L.size() - 1])
		o.xp_ekle(30)
		o.dg_goster()
		o.kaydet()
	else:
		_ilerle(3, "Üç kanat tamam", "Değirmene dön, çarka tak.", 40)


func _tak() -> void:
	_sahne = true
	o.kilit = true
	for i in 3:
		Ses.cal("bwood", 1.0)
		Ses.cal("chop", 0.7)
		await _bekle(0.55)
	o.kilit = false
	_sahne = false
	o._bayrak["deg"] = 4
	_cark_kur()
	_konus([[H, "Oturdu yerine. Ellerin iş görüyor."], [H, "Bana üç çuval un lazım. Ama çarkın sesi bütün dereden duyulur."], [H, "Kalabalıklaşırlarsa kolu indir, çark sussun. Biraz bekle, yine kaldır."],
		["SEN", "Ya çarka yaklaşırlarsa?"], [H, "Sıkıştırırlar. Temizleyip kolu bir daha çekersin. Hava karardı, beklemeyelim."]], func() -> void:
			o.tod = 0.79
			_ilerle(4, "Öğütme gecesi", "Kolu kaldır, çarkı döndür. Üç çuval un.", 60))


# ---------------- 4: öğütme ----------------
func _kol_ad() -> String:
	if _sahne:
		return ""
	match b():
		3: return "KANATLARI TAK"
		4: return "SIKIŞAN ÇARKI KURTAR" if sikisti else ("ÇARKI DURDUR" if donuyor else "ÇARKI DÖNDÜR")
	return ""


func _kol() -> void:
	if b() == 3:
		_tak()
		return
	Ses.cal("agirKapi", 0.7)
	if sikisti:
		if _carkta(3.4) > 0:
			o.ipucu("Çarkın dibinde zombi var. Önce onları temizle.")
			return
		sikisti = false
		donuyor = true
	else:
		donuyor = not donuyor
	if donuyor:
		_dog = 2.5
		_gic = 0.0
	else:
		o.ipucu("Çark sustu. Zombiler izini kaybediyor.")
		for q in o.zombi_yon.liste:
			if q.has("degG") and not q.ch:
				q.snd = null


func _carkta(r: float) -> int:
	return o.zombi_yon.liste.filter(func(q): return not q.has("insan") and Vector2(q.x - CARK.x, q.z - CARK.z).length() < r).size()


func _suru() -> Array:
	return o.zombi_yon.liste.filter(func(q): return q.has("degG"))


func _surule(n: int, m: Vector2) -> void:
	for i in n:
		for d in 50:
			var a := randf() * TAU
			var u := randf_range(15.0, 23.0)
			var x := m.x + cos(a) * u
			var z := m.y + sin(a) * u
			if x > 4.0 and z > 4.0 and o.zombi_yon._bos(x, z) and Vector2(x - o.px, z - o.pz).length() > 11.0 and o._acik_alan(x, z):
				var q: Dictionary = o.zombi_yon.yarat(x, z, 3.0)
				q["degG"] = 1
				q.snd = {"x": m.x, "z": m.y, "t": 20.0}
				break


func _ogut(dt: float) -> void:
	var n := int(o._bayrak.get("degUn", 0))
	for q in _suru():      # dönen çarka yürürler
		if donuyor and not q.ch:
			q.snd = {"x": CARK.x - 2.2, "z": CARK.z + 4.0, "t": 5.0}
	if not donuyor:
		return
	_un += dt / CUVAL
	_dog -= dt
	if _dog <= 0.0:
		_dog = maxf(3.0, 6.0 - n * 1.1) * (0.8 if Oturum.ayar.get("zor", false) else 1.0)
		if _suru().size() < 6 + n * 2:
			_surule(1 + (1 if n >= 2 and randf() < 0.5 else 0), Vector2(CARK.x, CARK.z + 3.0))
	_sik = _sik + dt if _carkta(4.6) >= 2 else maxf(0.0, _sik - dt)
	if _sik > 3.5:
		_sik = 0.0
		donuyor = false
		sikisti = true
		Ses.cal("bmetal", 1.0)
		o.sarsinti = 0.08
		o.hud.duyur("Çark sıkıştı!", "Dibini temizle, kolu yeniden çek.", 2.8)
	if _un >= 1.0:
		_un = 0.0
		n += 1
		o._bayrak["degUn"] = n
		Ses.cal("place", 1.0)
		if n >= 3:
			donuyor = false
			for q in _suru():
				q.snd = null
				q.erase("degG")
			_ilerle(5, "Üç çuval tamam", "Çark sustu. Halime’yle konuş.", 200)
		else:
			o.hud.duyur("%d. çuval doldu" % n, "Sesi duyanlar artıyor." if n == 2 else "İki çuval daha.", 2.6)
			o.kaydet()


# ---------------- 5-6: Halime ----------------
func konus(n: Dictionary) -> bool:
	if str(n.id) != "halime":
		return false
	match b():
		0:
			_konus([[H, "Dur orada. Bu tırpan göründüğü kadar kör değil."], ["SEN", "Kardeşimi arıyorum. Adı Atlas."], [H, "Uzun boylu, az konuşan biri mi? Bir gece kaldı. Çatının akan yerini onardı, ekmek parası bırakmaya kalktı."],
				["SEN", "O, evet."], [H, "Şimdi verecek ekmek de yok. Çark durdu. Kocam İsmail kuzeydeki su kapağını açmaya gitti, üç gün oldu."], [H, "Kapağı aç, su gelsin. Çark dönerse un olur, un olursa bu kış çıkar."]], func() -> void:
					_ismail_koy()
					_ilerle(1, "Su kapağı", "Derenin yukarısındaki kapağı aç.", 40))
		1:
			_konus([[H, "Kapak kuzeyde, su yolunun başında. Kırmızı bir el çarkı var."], [H, "İsmail’i görürsen söyle, çorba soğudu."]])
		2:
			_konus([[H, "Suyu duydum! Ama çark dönmüyor, kanatları gitmiş."], [H, "Akıntı güneye taşır. Köprülerin oralara, dere kıyısına bak."]])
		3:
			_konus([[H, "Üçü de sende. Kapının yanındaki kola gel, takalım."]])
		4:
			_konus([[H, "Kol kapının sağında. Kalabalık olursa indir, çark sussun."]])
		5:
			o.get_tree().paused = true
			o.npc_yon.dlg.dizi([[H, "Üç çuval. Ellerim yine un içinde."], [H, "Sana bir şey soracağım. Kapağın orada… kimseyi gördün mü?"]], func() -> void:
				o.npc_yon.dlg.soyle("SEN", "Düdük cebimde. Ne diyeceğim?", [["Kocanı buldum", _soz.bind(1)], ["Kimse yoktu", _soz.bind(2)]], func() -> void: pass))
		_:
			var L: Array = SOZ[clampi(int(o._bayrak.get("degSoz", 1)), 1, 2)]
			var i := int(o._bayrak.get("degL", 0))
			o._bayrak["degL"] = i + 1
			_konus([[H, L[i % L.size()]]])
	return true


func _soz(k: int) -> void:
	o._bayrak["degSoz"] = k
	var L: Array = [["SEN", "Kapağın başındaydı. Artık o değildi. Uzun sürmedi."], ["SEN", "Bu onundu."], [H, "Kırk yıl bu düdükle yemeğe çağırdı beni."], [H, "Söylediğin için sağ ol. Beklemek daha ağırdı."],
		[H, "Bir gün denize inersen haber et. Çuvalları kendim taşırım."]] if k == 1 else [["SEN", "Kimse yoktu."], [H, "Demek karşı yakaya geçti. Hep gecikir o."], [H, "Ben beklerim. Kapıyı da kilitlemem."], ["SEN", "…"]]
	L += [[H, "Traktörde bir bidon benzin kalmıştı, onu da al. Yoldan alıkoydum seni."], [H, "Un tozu ateşi görünce barut gibi patlar. Üç çuvalcığın ağzına fitil koydum, al."], [H, "Burası artık senin de evin. Sedir boş, ekmek her gün çıkar."]]
	_konus(L, func() -> void:
		for q in [["unBomba", 3], ["ekmek", 4], ["benzin", 1]]:   # benzin: yan yola sapmak ana yolu aksatmasın
			var v: int = o.ver(q[0], q[1])
			if v < q[1]:
				o.yere_birak(q[0], q[1] - v)
		o._bayrak["degGun"] = o.gun
		donuyor = true
		for q in o.npc_yon.liste:
			if q.id == "halime":
				q.node.tool_id = ""
		_sedir_koy()
		if not o.bos_mu(o.px, o.pz, 0.25):
			o._serbest_yer()
		_ilerle(6, "Değirmen artık üssün", "Sedirde uyu, her gün ekmek al. Un bombasını çantandan fırlat.", 350)
		Ses.cal("gorevTamam", 0.9))


func _ekmek() -> void:
	o._bayrak["degGun"] = o.gun
	Ses.cal("pick", 0.9)
	var L := [["ekmek", 2]]
	if int(o.envanter.get("unBomba", 0)) < 4:
		L.append(["unBomba", 1])
	for q in L:
		var v: int = o.ver(q[0], q[1])
		if v < q[1]:
			o.yere_birak(q[0], q[1] - v)
	o.ipucu("Halime’nin ekmeği daha sıcak. Yarın yenisi çıkar.")
	o.kaydet()


func gorev() -> Dictionary:
	var p := func(v: Vector2) -> Array: return [v.x, v.y]
	match b():
		0: return {"t": "Değirmendeki kadın", "h": "Derenin batısındaki değirmenden duman çıkıyor. Köprüden geç, bak.", "p": p.call(KISI_YER)}
		1: return {"t": "Su kapağını aç", "h": "Değirmenin kuzeyinde, su yolunun başındaki kırmızı çarklı kapak.", "p": p.call(_yer("kapak") + Vector2(-2.6, 0.4))}
		2:
			var en := Vector2.INF
			var ed := INF
			for i in 3:
				var d := Vector2(o.px, o.pz).distance_to(_yer("kanat%d" % i))
				if not _bulundu(i) and d < ed:
					ed = d
					en = _yer("kanat%d" % i)
			return {"t": "Çark kanatları (%d/3)" % (o._bayrak.get("degK", []) as Array).size(), "h": "Akıntı üç kanadı güneye götürdü. Dere boyunca ara.", "p": p.call(en if en != Vector2.INF else KISI_YER)}
		3: return {"t": "Kanatları tak", "h": "Değirmenin kapısının yanındaki kola git.", "p": p.call(_yer("kol") + Vector2(0, 0.8))}
		4: return {"t": "Un öğüt (%d/3 çuval)" % int(o._bayrak.get("degUn", 0)), "h": "Çark dönerken zombi gelir. Kalabalıklaşınca kolla durdur, sakinleşince yine döndür.", "p": p.call(_yer("kol") + Vector2(0, 0.8))}
		5: return {"t": "Halime’yle konuş", "h": "Üç çuval un hazır.", "p": p.call(KISI_YER)}
	return {}


func _process(dt: float) -> void:
	if o == null or o.npc_yon == null or o.lamba_yon == null or get_tree().paused:
		return
	if not _hazir:
		_hazir = true
		_basla()
	if o.olu:   # ölünce yarım çuval boşa gider, çark durur
		if not _oldu:
			_oldu = true
			_un = 0.0
			sikisti = false
			donuyor = b() >= 6
			for q in _suru():
				q.erase("degG")
		return
	_oldu = false
	for q in o.ix_liste:
		if str(q.id).begins_with("deg_"):
			q["r"] = q.r0 if str(q.lab.call()) != "" and not _sahne else 0.0
	_hiz = move_toward(_hiz, 1.0 if donuyor else 0.0, dt * 0.7)
	if _cark != null:
		_cark.rotation.x = fmod(_cark.rotation.x + _hiz * dt * 0.9, TAU)
	var u := Vector2(o.px - CARK.x, o.pz - CARK.z).length()
	_gic -= dt * _hiz
	if _hiz > 0.4 and _gic <= 0.0 and u < 32.0 and not o.ic:
		_gic = 1.7
		Ses.cal("creak", clampf(0.55 - u / 60.0, 0.05, 0.5), 0.8)
		Ses.cal("adimSu", clampf(0.4 - u / 80.0, 0.04, 0.35), 0.7)
	if b() == 4 and not o.ic:
		if o.tod > 0.9:   # öğütme bitene kadar gece sürer
			o.tod = 0.9
		elif o.tod < 0.76 and o.tod > 0.05 and _un > 0.0:
			o.tod = 0.79
		_ogut(dt)
	if b() == 1 and _ismail_var() and not o._bayrak.has("degIs") and Vector2(o.px - _ismail.x, o.pz - _ismail.z).length() < 9.0:
		o._bayrak["degIs"] = 1
		o.ipucu("Kapağın başında biri duruyor. Üstünde değirmenci önlüğü var.")
	_bar.queue_redraw()


func _bar_ciz() -> void:
	if o == null or o.ic or _sahne or b() != 4:
		return
	var f: Font = o.hud.yazi_tipi(800)
	var x := roundf(_bar.size.x / 2.0) - 70.0
	var y := _bar.size.y - 172.0
	var yazi := "%d. ÇUVAL%s" % [int(o._bayrak.get("degUn", 0)) + 1, " · ÇARK SIKIŞTI" if sikisti else ("" if donuyor else " · ÇARK DURUYOR")]
	_bar.draw_string_outline(f, Vector2(x + 1, y - 3), tr(yazi), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color("#1d120a"))
	_bar.draw_string(f, Vector2(x + 1, y - 3), tr(yazi), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ff9a7a") if sikisti else Color("#ffe9b0"))
	_bar.draw_rect(Rect2(x, y, 116, 10), Color("#1d120a"))
	_bar.draw_rect(Rect2(x + 2, y + 2, 112, 6), Color("#4a3220"))
	_bar.draw_rect(Rect2(x + 2, y + 2, roundf(112.0 * clampf(_un, 0.0, 1.0)), 6), Color("#e8dcb8") if donuyor else Color("#a08a5a"))
