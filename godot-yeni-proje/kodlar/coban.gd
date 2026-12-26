extends Node3D
## Sarıkaya (yan bölge): toz fırtınası. Fırtınada göz gözü görmez; zombiler de seni zor görür. Koyunları o ara yürüt.
## _bayrak.sar: 0 Durmuş’la tanış · 1 beş koyunu ağıla getir · 2 kileri bul (yel çarkının kuyruğu fırtınada doğru taşı gösterir) · 3 mektubu Durmuş’a götür · 4 bitti
## sarK: ağıldaki koyunlar · sarT: doğru taş · sarY: bakılan yanlış taşlar · sarSoz: 1 sürü Korkuteli’ye indi, 2 burada kaldı · sarGun: peynirin son alındığı gün
## Ödül: keçe çarık (envanterde durdukça adımların daha az duyulur: zombi.gd, sanat.gd). Sürü Korkuteli’ye indiyse bu düğüm orada da kurulur.
const KARAKTER := preload("res://kodlar/karakter.gd")
const D := "ÇOBAN DURMUŞ"
const KISI_YER := Vector2(38.6, 64.4)
const AGIL := Vector2(34.0, 61.8)
const SEDIR := Vector2(41.4, 62.6)
const SAKIN := 50.0
const FIRTINA := 42.0
const TAS_AD := ["kuzeyi", "doğuyu", "güneyi", "batıyı"]
const SOZ := {1: ["Han’ın önü geniş. Koyunlar çarşıyı sevdi.", "Gülay sütü kaynatıyor, çocuklar kapıda bekliyor.", "Sarıkaya’nın tozu bile burnumda tütüyor."],
	2: ["Beşi de yerinde. Ben de.", "Fırtına çıkınca çıngırağı dinliyorum. Hepsi tamam mı diye.", "Kapı açık. Yorulursan sedir şurada."]}
var o: Node3D
var _suru: Array = []
var _bas: MeshInstance3D        # yel çarkının başı
var _tas: Array = []
var _t := 25.0                  # fırtınaya / dinmesine kalan
var _firt := false
var _toz: CPUParticles3D
var _bar: Control
var _hazir := false
var _sahne := false
var _ruz := 0.0
var _misafir := false


func b() -> int:
	return int(o._bayrak.get("sar", 0))


func _yer(k: String) -> Vector2:
	return Vector2(o.veri.adlar[k][0], o.veri.adlar[k][1])


func kur(oyun: Node3D) -> void:
	o = oyun
	Modeller.glb_ekle("res://varliklar/koyun.glb")
	_misafir = o.bolge == "korkuteli"
	if _misafir:
		return
	var y := _yer("yel")
	_bas = o._tek("yaRuzgarB", Transform3D(Basis.IDENTITY, Vector3(y.x, 4.7, y.y)), Color.WHITE, 0.0, true)
	_ix("yel", y + Vector2(-1.9, 1.6), 2.6, func() -> String: return "YEL ÇARKINA BAK" if b() == 2 else "", _yele_bak)
	for i in 4:
		_ix("tas%d" % i, _yer("tas%d" % i), 2.2, func() -> String: return "TAŞI KALDIR" if b() == 2 and not _bakildi(i) else "", _tas_kaldir.bind(i))
	_ix("peynir", KISI_YER + Vector2(1.6, -1.0), 1.7, func() -> String: return "BUGÜNKÜ PEYNİRİ AL" if b() == 4 and _soz() == 2 and int(o._bayrak.get("sarGun", -1)) != o.gun else "", _peynir)
	_ix("sedir", SEDIR + Vector2(0, 1.0), 2.0, func() -> String: return "SEDİRDE UYU" if b() == 4 and _soz() == 2 else "", func() -> void: o.insa_yon._uyu({"x": SEDIR.x, "z": SEDIR.y}))
	_toz = CPUParticles3D.new()
	_toz.amount = 150
	_toz.lifetime = 1.6
	_toz.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_toz.emission_box_extents = Vector3(9, 2.2, 10)
	_toz.direction = Vector3(1, 0.02, 0.15)
	_toz.spread = 5.0
	_toz.initial_velocity_min = 9.0
	_toz.initial_velocity_max = 15.0
	_toz.gravity = Vector3.ZERO
	_toz.scale_amount_min = 0.5
	_toz.scale_amount_max = 1.5
	var bm := BoxMesh.new()
	bm.size = Vector3(0.34, 0.025, 0.05)
	bm.material = preload("res://kodlar/efekt.gd")._mat(Color(0.86, 0.72, 0.48, 0.7))
	_toz.mesh = bm
	_toz.emitting = false
	add_child(_toz)
	_bar = Control.new()
	_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.draw.connect(_bar_ciz)
	o.hud.kok.add_child(_bar)


func _ix(k: String, p: Vector2, r: float, lab: Callable, fn: Callable) -> void:
	o.ix_liste.append({"id": "sar_" + k, "x": p.x, "z": p.y, "r": 0.0, "r0": r, "lab": lab, "fn": fn})


func _soz() -> int:
	return int(o._bayrak.get("sarSoz", 0))


func _agilda(i: int) -> bool:
	return (o._bayrak.get("sarK", []) as Array).any(func(q): return int(q) == i)


func _bakildi(i: int) -> bool:
	return (o._bayrak.get("sarY", []) as Array).any(func(q): return int(q) == i)


func _durmus(p: Vector2, yaw: float) -> void:
	var d := KARAKTER.new()
	o.add_child(d)
	d.tint = Color(0.92, 0.86, 0.74)
	d.kur("m", "isz", false, true)
	d.tool_id = "sopa"
	var gl := MeshInstance3D.new()
	gl.mesh = Modeller._meshler_ham.get("shadow")
	gl.material_override = o._golge_mat(0.35)
	o.add_child(gl)
	d.position = Vector3(p.x, 0, p.y)
	gl.position = d.position
	d.yaw = yaw
	d.poz()
	o.npc_yon.liste.append({"id": "durmus", "ad": D, "x": p.x, "z": p.y, "yaw": yaw, "node": d, "golge": gl, "yuz": "issiz_e", "ln": [], "gorlar": []})


## Kayıt yüklendikten sonra bir kez
func _basla() -> void:
	if _misafir:
		_misafir_kur()
		return
	if b() == 4 and _soz() == 1:   # sürü ve Durmuş Korkuteli’de
		return
	_durmus(KISI_YER, -0.4)
	for i in 5:
		var p := _agil_yer(i) if b() >= 2 or _agilda(i) else _yer("koyun%d" % i)
		_koyun(i, p, 2 if b() >= 2 or _agilda(i) else 0)
	if b() == 4:
		_sedir_koy()
	_taslar()


func _agil_yer(i: int) -> Vector2:
	return AGIL + [Vector2(-1.8, -2.4), Vector2(0.2, -3.0), Vector2(-0.6, -1.4), Vector2(1.6, -2.7), Vector2(-2.2, -3.6)][i]


func _koyun(i: int, p: Vector2, st: int) -> void:
	var H: Dictionary = Modeller.hayvan("koyun", [Color.WHITE, Color(0.88, 0.82, 0.74), Color(1.05, 1.02, 0.96), Color(0.62, 0.52, 0.46), Color.WHITE][i])
	o.add_child(H.kok)
	Modeller.golge_tak(H.kok)
	var g := MeshInstance3D.new()
	g.mesh = Modeller._meshler_ham.get("shadow")
	g.material_override = o._golge_mat(0.35)
	o.add_child(g)
	_suru.append({"i": i, "x": p.x, "z": p.y, "ev": p, "st": st, "yaw": randf() * TAU, "walk": 0.0, "mv": 0.0, "me": randf_range(2.0, 9.0), "tak": 0.0, "kac": 0.0, "nd": H, "golge": g})


func _taslar() -> void:
	for m in _tas:
		if m != null:
			m.queue_free()
	_tas.clear()
	if b() >= 3:
		var p := _yer("tas%d" % int(o._bayrak.get("sarT", 1)))
		_tas.append(o._tek("yaKiler1", Transform3D(Basis.IDENTITY, Vector3(p.x, 0.02, p.y)), Color.WHITE, 0.0, true))


func _sedir_koy() -> void:
	o._tek("yaSedir", Transform3D(Basis.IDENTITY, Vector3(SEDIR.x, 0, SEDIR.y)), Color.WHITE, 0.0, true)
	for j in range(int((SEDIR.y - 1.0) * 2.0), int((SEDIR.y + 1.0) * 2.0)):
		for i in range(int((SEDIR.x - 0.5) * 2.0), int((SEDIR.x + 0.5) * 2.0)):
			o.engel[j * o.R2 + i] = 1


func _ilerle(n: int, baslik: String, alt := "", xp := 0) -> void:
	o._bayrak["sar"] = n
	if xp > 0:
		o.xp_ekle(xp)
	o.hud.duyur(baslik, alt, 3.4)
	Ses.cal("gorevYeni", 0.8)
	o.dg_goster()
	o.kaydet()


func _konus(l: Array, son := Callable()) -> void:
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(l, func() -> void:
		o.get_tree().paused = false
		if son.is_valid():
			son.call())


# ---------------- fırtına ----------------
func _firtina_kare(dt: float) -> void:
	if b() >= 1:
		_t -= dt
	if _t <= 0.0:
		_firt = not _firt
		_t = FIRTINA if _firt else SAKIN
		if _firt:
			o.hud.duyur("Toz fırtınası!", "Zombiler seni zor görür. Şimdi yürü.", 2.8)
			Ses.cal("gok", 0.6, 0.7)
		else:
			o.ipucu("Toz duruldu. Açıkta kalma.")
	var h := 1.0 if _firt and not o.ic else 0.0
	o.toz = move_toward(o.toz, h, dt / 3.5)
	_toz.emitting = o.toz > 0.15
	_toz.position = Vector3(o.px - 5.0, 1.6, o.pz)
	_ruz = move_toward(_ruz, o.toz, dt * 0.6)
	if Ses.ortam.has("ruzgar") and not o.ic:
		Ses.o_hedef["ruzgar"] = maxf(float(Ses.o_hedef.get("ruzgar", 0.0)), o.toz * 0.9)
	if _bas != null:   # sakinken ağır ağır salınır, fırtınada kuyruğu kileri gösterir
		var hedef := 0.6 + sin(Time.get_ticks_msec() * 0.0004) * 0.5
		if b() == 2 and o.toz > 0.3:
			var v := _yer("tas%d" % int(o._bayrak.get("sarT", 1))) - _yer("yel")
			hedef = atan2(-v.x, -v.y) + sin(Time.get_ticks_msec() * 0.006) * 0.05
		_bas.rotation.y = lerp_angle(_bas.rotation.y, hedef, 1.0 - exp(-dt * 1.6))


# ---------------- 1: koyunlar ----------------
func _pesinde() -> Array:
	return _suru.filter(func(q): return q.st == 1)


func _suru_kare(dt: float) -> void:
	var once := Vector2(o.px, o.pz)
	for q in _suru:
		var p := Vector2(q.x, q.z)
		q.mv = 0.0
		match int(q.st):
			0:
				if b() == 1 and p.distance_to(Vector2(o.px, o.pz)) < 2.6 and not o.ic and q.kac <= 0.0:
					q.st = 1
					Ses.cal("mee", 0.9)
					Ses.cal("cingirak", 0.7)
					o.hud.yukselen(q.x, q.z, "Peşinde", Color("#ffe9b0"), 1.6)
			1:
				var d := once - p
				if d.length() > 1.35:
					var uz := p.distance_to(Vector2(o.px, o.pz))
					var y := d.normalized()
					if uz > 3.5:
						o.zombi_yon._yol_iste = true
						var y2: Vector2 = o.zombi_yon.yol(q.x, q.z)
						if y2 != Vector2.ZERO:
							y = y2
					_yuru(q, y, 5.2 if uz > 8.0 else (3.8 if uz > 4.0 else 2.6), dt, true)
				once = Vector2(q.x, q.z)
				q.me -= dt
				if q.me <= 0.0:   # meler: sakinken uzaktan duyulur
					q.me = randf_range(6.0, 12.0)
					Ses.cal(["mee", "cingirak"][randi() % 2], 0.7)
					o.zombi_yon.ses(q.x, q.z, 5.0 if o.toz > 0.5 else 12.0)
				for z in o.zombi_yon.liste:
					if not z.has("insan") and Vector2(z.x - q.x, z.z - q.z).length() < 1.5:
						q.st = 3
						q.kac = 3.0
						q["yon"] = (Vector2(q.x, q.z) - Vector2(z.x, z.z)).normalized()
						Ses.cal("mee", 1.0, 1.15)
						o.ipucu("Koyun ürktü, eski yerine kaçtı!")
						break
			2:
				q.me -= dt
				if q.me <= 0.0:
					q.me = randf_range(8.0, 22.0)
					if p.distance_to(Vector2(o.px, o.pz)) < 16.0:
						Ses.cal("mee", 0.35)
			3:
				q.kac -= dt
				_yuru(q, q.yon, 6.0, dt, false)
				if q.kac <= 0.0:
					q.x = q.ev.x
					q.z = q.ev.y
					q.st = 0
			4:   # ağıla girer
				var h: Vector2 = _agil_yer(q.i) - p
				if h.length() < 0.25:
					q.st = 2
				else:
					q.yaw = lerp_angle(q.yaw, atan2(h.x, h.y), 1.0 - exp(-dt * 8.0))
					q.x += h.normalized().x * 2.4 * dt
					q.z += h.normalized().y * 2.4 * dt
					q.mv = 1.0
					q.walk += dt * 9.0
		_ciz(q)
	if b() == 1 and Vector2(o.px, o.pz).distance_to(AGIL + Vector2(0, 1.6)) < 4.6:
		for q in _pesinde():
			if Vector2(q.x, q.z).distance_to(AGIL + Vector2(0, 1.6)) < 5.0:
				q.st = 4
				var L: Array = o._bayrak.get("sarK", [])
				L.append(q.i)
				o._bayrak["sarK"] = L
				Ses.cal("cingirak", 0.9)
				o.xp_ekle(40)
				o.hud.yukselen(q.x, q.z, "Koyun %d/5" % L.size(), Color("#ffe9b0"), 2.0)
				o.dg_goster()
				if L.size() >= 5:
					_tamam()
				else:
					o.kaydet()


func _yuru(q: Dictionary, y: Vector2, hiz: float, dt: float, isinlan: bool) -> void:
	var h := y * hiz * dt
	var g := false
	if o.bos_mu(q.x + h.x, q.z, 0.16):
		q.x += h.x
		g = true
	if o.bos_mu(q.x, q.z + h.y, 0.16):
		q.z += h.y
		g = true
	if isinlan and (not g or Vector2(q.x - o.px, q.z - o.pz).length() > 24.0):   # takılan yanına gelir
		q.tak += dt
		if q.tak > 2.2:
			q.tak = 0.0
			q.x = o.px
			q.z = o.pz
	else:
		q.tak = 0.0
	q.walk += dt * hiz * 3.0
	q.mv = 1.0
	q.yaw = lerp_angle(q.yaw, atan2(y.x, y.y), 1.0 - exp(-dt * 9.0))


func _ciz(q: Dictionary) -> void:
	var k: Node3D = q.nd.kok
	var gor: bool = Vector2(q.x - o.px, q.z - o.pz).length() < 26.0 and not o.ic
	k.visible = gor
	q.golge.visible = gor
	if not gor:
		return
	k.position = Vector3(q.x, 0, q.z)
	k.rotation.y = q.yaw
	q.golge.position = k.position
	var bob: float = absf(sin(q.walk)) * 0.035 if q.mv > 0.0 else 0.0
	q.nd.g.position.y = bob
	var ot := 0.0 if q.mv > 0.0 or int(q.st) == 1 else maxf(0.0, sin(Time.get_ticks_msec() * 0.0004 + q.i * 1.7))      # otlar
	q.nd.b.position.y = float(q.nd.by) + bob - ot * 0.22
	q.nd.b.rotation.x = ot * 0.7
	var sn: float = sin(q.walk) * 0.6 if q.mv > 0.0 else 0.0
	for bc in q.nd.bac:
		bc[0].rotation.x = sn * float(bc[1])


func _tamam() -> void:
	o._bayrak["sarT"] = randi() % 4
	_konus([[D, "Beşi de burada. Çıngırağın sesini duyunca saydım."], [D, "Sözüm söz. Köylü giderken eli değen ne varsa kilere sakladı. Yerini bana da söylemediler."],
		[D, "Ama dedem derdi ki: “Kileri yel çarkı bilir.” Fırtına çıkınca kuyruğu hep aynı taşı gösterir."]], func() -> void: _ilerle(2, "Köyün kileri", "Fırtınada yel çarkının kuyruğuna bak.", 150))


# ---------------- 2: kiler ----------------
func _yele_bak() -> void:
	if o.toz < 0.6:
		o.ipucu("Çark boşa dönüyor, kuyruğu bir o yana bir bu yana. Fırtınayı beklemelisin.")
		return
	Ses.cal("creak", 0.9)
	o.ipucu("Çark kilitlendi. Kuyruğu %s gösteriyor." % TAS_AD[int(o._bayrak.get("sarT", 1))])


func _tas_kaldir(i: int) -> void:
	Ses.cal("agirKapi", 0.8, 1.2)
	if i != int(o._bayrak.get("sarT", 1)):
		var L: Array = o._bayrak.get("sarY", [])
		L.append(i)
		o._bayrak["sarY"] = L
		o.sarsinti = 0.06
		o.ipucu("Altı toprak. Gürültüye gelen var!")
		o.zombi_yon.ses(o.px, o.pz, 22.0)
		for k in 2:
			for d in 40:
				var a := randf() * TAU
				var x: float = o.px + cos(a) * 9.0
				var z: float = o.pz + sin(a) * 9.0
				if o.zombi_yon._bos(x, z):
					var q: Dictionary = o.zombi_yon.yarat(x, z, 3.0)
					q.ch = true
					break
		return
	Ses.cal("sandik", 0.9)
	_konus([["SEN", "Boşluk var. Merdiven iniyor."], ["SEN", "Un, konserve, ilaç… Bir de duvara iliştirilmiş mektup."],
		["MEKTUP", "“Durmuş abi, kamyonlar geldi. Doktor varmış, hepimizi kuzeydeki sanatoryuma götürüyorlar. Üç güne döneriz. Sürüye iyi bak. Muhtar.”"],
		["SEN", "Sanatoryum. Panematikos’ta."]], func() -> void:
			_ver([["konserve", 3], ["bandaj", 3], ["ilkYardim", 1], ["mermi", 5], ["celik", 1]])
			_ilerle(3, "Muhtarın mektubu", "Durmuş’a götür.", 180)
			_taslar())


func _ver(L: Array) -> void:
	for q in L:
		var v: int = o.ver(q[0], q[1])
		if v < q[1]:
			o.yere_birak(q[0], q[1] - v)


# ---------------- 3-4: Durmuş ----------------
func konus(n: Dictionary) -> bool:
	if str(n.id) != "durmus":
		return false
	if _misafir or b() >= 4:
		var L: Array = SOZ[clampi(_soz(), 1, 2)]
		var i := int(o._bayrak.get("sarL", 0))
		o._bayrak["sarL"] = i + 1
		_konus([[D, L[i % L.size()]]])
		return true
	match b():
		0:
			_konus([[D, "Eğil! Fırtına geliyor, açıkta durma."], ["SEN", "Kardeşimi arıyorum. Adı Atlas."], [D, "Geçti buradan. Matarasını doldurdu, Panematikos’un yolunu sordu. Az konuştu, çok baktı."],
				[D, "Bu toz günde kaç kere kalkar. İçindeyken göz gözü görmez. Onlar da görmez."], [D, "Beş koyunum kayaların arasına dağıldı. Dizim tutmuyor, gidemiyorum."],
				[D, "Yanlarına var, peşine takılırlar. Ama fırtınada yürüt. Hava durunca bütün köy melemeyi duyar."]], func() -> void:
					_t = 6.0
					_firt = false
					_ilerle(1, "Beş koyun", "Fırtınada bul, ağıla getir.", 40))
		1:
			_konus([[D, "%d tanesi ağılda. Ötekiler kayaların dibindedir, ot orada." % (o._bayrak.get("sarK", []) as Array).size()], [D, "Biri ürkerse kaldığı yere döner. Baştan alırsın."]])
		2:
			_konus([[D, "Yel çarkı köyün ortasında. Fırtına çıkınca dibine var, kuyruğuna bak."]])
		3:
			o.get_tree().paused = true
			o.npc_yon.dlg.dizi([["SEN", "Kilerde bu vardı."], [D, "Muhtarın yazısı… “Üç güne döneriz.”"], [D, "Kırk gün oldu."], ["SEN", "Oraya gidiyorum. Panematikos’a."],
				[D, "O zaman ayağına bunu geçir. Keçe çarık. Sürüye yaklaşırken giyerim, toprak bile duymaz."], [D, "Ben ne yapayım? Beklesem mi, yoksa sürüyü insan olan bir yere mi indirsem?"]], func() -> void:
					o.npc_yon.dlg.soyle("SEN", "Korkuteli’de Taş Han dolu. Aç çocuklar var.", [["Sürüyü Korkuteli’ye indir", _karar.bind(1)], ["Burada kal, bekle", _karar.bind(2)]], func() -> void: pass))
	return true


func _karar(k: int) -> void:
	o._bayrak["sarSoz"] = k
	_konus([[D, "Doğru dersin. Yarın şafakla yola çıkarım. Han’a uğrarsan peynirin hazır."], [D, "Muhtarı görürsen söyle: sürü tamam."]] if k == 1 else [[D, "Beklerim. Birinin ışığı yakması lazım."], [D, "Sedir senin. Peynir de her gün çıkar."]], func() -> void:
		_ver([["keceCarik", 1], ["peynir", 3], ["benzin", 1]])
		o._bayrak["sarGun"] = o.gun
		if k == 2:
			_sedir_koy()
			if not o.bos_mu(o.px, o.pz, 0.25):
				o._serbest_yer()
		_ilerle(4, "Keçe çarık alındı", "Çantanda durdukça adımların daha az duyulur.", 350)
		Ses.cal("gorevTamam", 0.9))


func _peynir() -> void:
	o._bayrak["sarGun"] = o.gun
	Ses.cal("pick", 0.9)
	_ver([["peynir", 2]])
	o.ipucu("Durmuş peyniri beze sardı. Yarın yenisi çıkar.")
	o.kaydet()


## Korkuteli: Durmuş ve üç koyun Taş Han’ın önünde
func _misafir_kur() -> void:
	if b() < 4 or _soz() != 1:
		return
	var m := Vector2(o.veri.hed["han"][0], o.veri.hed["han"][1])
	var L: Array = []
	for r in range(6, 20):
		for a in 20:
			var p := m + Vector2.from_angle(a * TAU / 20.0) * r * 0.5
			if L.size() < 4 and o.bos_mu(p.x, p.y, 0.7) and L.all(func(q): return q.distance_to(p) > 1.5) and o.npc_yon.liste.all(func(n): return Vector2(n.x, n.z).distance_to(p) > 1.8) and o.ix_liste.all(func(q): return Vector2(q.x, q.z).distance_to(p) > 1.4):
				L.append(p)
	if L.size() < 4:
		return
	_durmus(L[0], 0.4)
	for i in 3:
		_koyun(i, L[i + 1], 2)
	_ix("peynir", L[0] + Vector2(0.9, 0.5), 1.6, func() -> String: return "BUGÜNKÜ PEYNİRİ AL" if int(o._bayrak.get("sarGun", -1)) != o.gun else "", _peynir)


func gorev() -> Dictionary:
	var p := func(v: Vector2) -> Array: return [v.x, v.y]
	match b():
		0: return {"t": "Ağıldaki çoban", "h": "Batıdaki taş ağılda biri var. Yanına git.", "p": p.call(KISI_YER)}
		1:
			var n := (o._bayrak.get("sarK", []) as Array).size()
			if not _pesinde().is_empty() and _pesinde().size() + n >= 5:
				return {"t": "Koyunları ağıla götür", "h": "Beşi de tamam. Fırtınada yürü, ürkütme.", "p": p.call(AGIL + Vector2(0, 1.6))}
			var en := Vector2.INF
			var ed := INF
			for q in _suru:
				var d := Vector2(o.px - q.x, o.pz - q.z).length()
				if q.st == 0 and d < ed:
					ed = d
					en = Vector2(q.x, q.z)
			return {"t": "Koyunlar (%d/5)%s" % [n, " · %d peşinde" % _pesinde().size() if not _pesinde().is_empty() else ""], "h": "Kayaların dibinde otluyorlar. Yaklaşınca peşine takılır, ağıla getir.", "p": p.call(en if en != Vector2.INF else AGIL + Vector2(0, 1.6))}
		2: return {"t": "Köyün kileri", "h": "Fırtına çıkınca yel çarkının kuyruğu doğru taşı gösterir. Dört taştan birinin altında.", "p": p.call(_yer("yel") + Vector2(-1.9, 1.6))}
		3: return {"t": "Mektubu götür", "h": "Durmuş ağılda bekliyor.", "p": p.call(KISI_YER)}
	return {}


func _process(dt: float) -> void:
	if o == null or o.npc_yon == null or o.lamba_yon == null or get_tree().paused:
		return
	if not _hazir:
		_hazir = true
		_basla()
	for q in o.ix_liste:
		if str(q.id).begins_with("sar_"):
			q["r"] = q.r0 if str(q.lab.call()) != "" and not _sahne else 0.0
	if _misafir:
		_suru_kare(dt)
		return
	_firtina_kare(dt)
	if o.olu:
		for q in _pesinde():
			q.x = q.ev.x
			q.z = q.ev.y
			q.st = 0
		return
	_suru_kare(dt)
	_bar.queue_redraw()


func _bar_ciz() -> void:
	if o == null or o.ic or b() < 1 or b() > 2:
		return
	var f: Font = o.hud.yazi_tipi(800)
	var x := roundf(_bar.size.x / 2.0) - 70.0
	var y := _bar.size.y - 172.0
	var yazi := "TOZ FIRTINASI: YÜRÜ" if _firt else "HAVA SAKİN: DİKKAT"
	_bar.draw_string_outline(f, Vector2(x + 1, y - 3), tr(yazi), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color("#1d120a"))
	_bar.draw_string(f, Vector2(x + 1, y - 3), tr(yazi), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ffd28a") if _firt else Color("#ffe9b0"))
	_bar.draw_rect(Rect2(x, y, 116, 10), Color("#1d120a"))
	_bar.draw_rect(Rect2(x + 2, y + 2, 112, 6), Color("#4a3220"))
	_bar.draw_rect(Rect2(x + 2, y + 2, roundf(112.0 * clampf(_t / (FIRTINA if _firt else SAKIN), 0.0, 1.0)), 6), Color("#d9a64e") if _firt else Color("#8fb05a"))
