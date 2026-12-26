extends Node3D
## Hapishane burnu: ışıldaklardan kaçmak. Dağıtım kutusu ışığı keser (Hasan Usta'nın krokisi doğru kolu gösterir), zincirli köpekleri Dr. Nevin'in ilacı uyutur,
## nizamiyedeki telsizle Ana Merkez'in adamları geri çekilir. _bayrak.brn: 0 ışıklar dönüyor · 1 karanlık (100 sn) · 3 bitti, kapılar açık
##   brn_k0..2 köpek uyudu · brnAsker 1 bırakıldı, 2 bağlandı
const KARAKTER := preload("res://kodlar/karakter.gd")
const YOL := [[[144, 133], [134, 137], [124, 133], [132, 129.6]], [[120, 134], [110, 137.4], [98, 134], [108, 130.6]], [[78, 134], [68, 138], [58, 134], [66, 130]], [[56, 134], [47, 137.4], [40, 130], [38, 125], [46, 130]]]
const RY := 3.2             # ışığın yerdeki yarıçapı
const KESINTI := 100.0
const AS := "ER CEMİL"
var o: Node3D
var hed: Dictionary
var _sip: PackedByteArray
var _isik: Array = []       # {x, z, i, bek, bas, basL, yer, huz}
var _kopek: Array = []
var gor := 0.0              # görülme çubuğu
var alarm := 0.0
var _gorunmez := 0.0
var _ates := 0.0
var _sure := 0.0
var _kol := 0
var _dis: Array = []
var _kan: Array = []
var _bot: MeshInstance3D
var _botL: MeshInstance3D
var _sandal: MeshInstance3D
var _asker := {}
var _bar: Control
var _hazir := false
var _sahne := false
var _oldu := false
var _t := 0.0


func b() -> int:
	return int(o._bayrak.get("brn", 0))


func _v(k: String) -> Vector2:
	return Vector2(hed[k][0], hed[k][1])


func kur(oyun: Node3D) -> void:
	o = oyun
	hed = o.veri.hed
	_sip = FileAccess.get_file_as_bytes("res://veri/hapishane_siper.bin")
	_kol = randi() % 3
	_ix("kutu", _v("kutu"), 2.0, func() -> String: return "DAĞITIM KUTUSU" if b() == 0 else "", _kutu)
	_ix("nizam", _v("nizam"), 2.0, func() -> String: return "NİZAMİYEYE GİR" if b() == 1 else ("NİZAMİYE" if b() == 0 else ""), _nizamiye)
	_ix("kapi", _v("kapi") + Vector2(0, 1.0), 2.2, func() -> String: return "KİLİTLİ KAPI" if b() < 3 else "", func() -> void:
		Ses.cal("kilitli", 0.8)
		o.ipucu("Kapı nizamiyeden açılıyor."))
	_ix("asker", Vector2(88.6, 130.0), 2.0, func() -> String: return "TESLİM OLAN ASKER" if b() >= 3 and not _asker.is_empty() and not _sahne else "", _asker_konus)
	for i in 3:
		_ix("kopek%d" % i, Vector2(hed.kopek[i][0], hed.kopek[i][1] + 1.2), 9.0, func() -> String: return "İLAÇLI ET AT" if b() < 3 and not o._bayrak.has("brn_k%d" % i) and int(o.envanter.get("uykuIlaci", 0)) > 0 else "", _et_at.bind(i))
	for i in 5:
		_dis.append(_tek("hpTel", Vector3(82 + i * 2, 0, 122)))
	for i in 2:
		var k := _tek("hpKanat", Vector3(81.9 if i == 0 else 90.1, 0, 112.6))
		k.rotation.y = 0.0 if i == 0 else PI
		_kan.append(k)
	_bar = Control.new()
	_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.draw.connect(_bar_ciz)
	o.hud.kok.add_child(_bar)


func _tek(ad: String, p: Vector3, isik := 0.0) -> MeshInstance3D:
	return o._tek(ad, Transform3D(Basis.IDENTITY, p), Color.WHITE, isik, true)


func _ix(k: String, p: Vector2, r: float, lab: Callable, fn: Callable) -> void:
	o.ix_liste.append({"id": "brn_" + k, "x": p.x, "z": p.y, "r": 0.0, "r0": r, "lab": lab, "fn": fn})


func _konus(l: Array, son := Callable()) -> void:
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(l, func() -> void:
		o.get_tree().paused = false
		if son.is_valid():
			son.call())


func _sor(ad: String, t: String, sec: Array) -> void:
	o.get_tree().paused = true
	var l: Array = []
	for s in sec:
		l.append([s[0], func() -> void:
			o.get_tree().paused = false
			s[1].call()])
	o.npc_yon.dlg.soyle(ad, t, l, Callable())


## Kayıt yüklendikten sonra bir kez
func _basla() -> void:
	if not o._bayrak.has("brn") and (o._bayrak.has("kemal") or int(o.gorev.get("hapishane:kemal", 0)) > 0 or o._bayrak.has("pwr") or o._bayrak.has("tar") or o._bayrak.has("su_bitti")):
		o._bayrak["brn"] = 3   # eski kayıt: hapishaneye çoktan girilmiş
		o._bayrak["brnAsker"] = 1
	if b() in [1, 2]:
		o._bayrak["brn"] = 0
	for m in o.get_children():
		if m is MeshInstance3D and m.has_meta("ad"):
			match str(m.get_meta("ad")):
				"hpBot": _bot = m
				"hpBotL": _botL = m
				"adSandal0": _sandal = m
	_kapi_yaz(false)
	if b() < 3:
		_isik_kur()
	if b() < 3 or not o._bayrak.has("brnKop"):
		for i in 3:
			var d: Dictionary = o.kopek_yon._yarat(hed.kopek[i][0], hed.kopek[i][1] + 1.3, 3, i)
			d["ev"] = Vector2(d.x, d.z)
			d["bk"] = 0.0
			_kopek.append(d)
	if b() >= 3 and not o._bayrak.has("brnAsker"):
		_asker_koy()
	if b() == 0 and not o._bayrak.has("brn_ilk"):
		o._bayrak["brn_ilk"] = 1
		o.tod = 0.79
		_konus([["SEN", "Gündüz bu köprüden geçilmez. Karanlığı bekledim."], ["SEN", "Dört kule, dört ışıldak. Kim bu adamlar? Hapishane üç yıldır kapalı."], ["SEN", "Taşların, konteynerlerin arkası gölge. Işık geçince yürürüm."]] + ([["SEN", "Hasan Usta’nın krokisi: hepsi tek koldan besleniyor. Kutu batı ucunda."]] if int(o.envanter.get("kroki", 0)) > 0 else [["SEN", "Bu kadar ışığın bir kablosu, bir kutusu olmalı."]]))


func _kapi_yaz(yavas: bool) -> void:
	var ac := b() >= 3
	for m in _dis:
		m.visible = not ac
	for i in 2:
		var a: float = (1.9 if ac else 0.0) if i == 0 else PI - (1.9 if ac else 0.0)
		if yavas:
			create_tween().tween_property(_kan[i], "rotation:y", a, 2.2)
		else:
			_kan[i].rotation.y = a
	for q in [[243, 245, 162, 184], [224, 226, 164, 180]]:
		for j in range(q[0], q[1]):
			for i in range(q[2], q[3]):
				o.engel[j * int(o.R2) + i] = 0 if ac else 1


# ---------------- ışıldaklar ----------------
func _isik_kur() -> void:
	var im := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	for y in 48:
		for x in 48:
			var u := Vector2((x - 23.5) / 23.5, (y - 23.5) / 23.5).length()
			im.set_pixel(x, y, Color(1.0, 0.94, 0.72, 0.0 if u > 1.0 else (0.24 if u > 0.86 else 0.44)))
	var tx := ImageTexture.create_from_image(im)
	for i in 4:
		var p := Vector3(hed.kule[i][0], 9.3, hed.kule[i][1])
		var yer := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2.ONE * RY * 2.0
		yer.mesh = pm
		var mt := StandardMaterial3D.new()
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mt.albedo_texture = tx
		mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mt.disable_fog = true
		yer.material_override = mt
		yer.visible = false
		o.add_child(yer)
		var huz := MeshInstance3D.new()
		huz.mesh = ImmediateMesh.new()
		var m2 := StandardMaterial3D.new()
		m2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m2.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m2.cull_mode = BaseMaterial3D.CULL_DISABLED
		m2.albedo_color = Color(1.0, 0.94, 0.72, 0.055)
		m2.disable_fog = true
		huz.material_override = m2
		o.add_child(huz)
		_isik.append({"p": p, "x": float(YOL[i][0][0]), "z": float(YOL[i][0][1]), "i": 0, "bek": i * 0.6, "bas": _tek("hpIsik", p), "basL": _tek("hpIsikL", p, 0.95), "yer": yer, "huz": huz})


func _yakin_kule() -> int:
	var en := 0
	for k in _isik.size():
		if Vector2(_isik[k].p.x - o.px, _isik[k].p.z - o.pz).length() < Vector2(_isik[en].p.x - o.px, _isik[en].p.z - o.pz).length():
			en = k
	return en


func _isik_kare(dt: float) -> void:
	var yan := b() == 0 and not _sahne
	for k in _isik.size():
		var q: Dictionary = _isik[k]
		q.yer.visible = yan and not o.ic
		q.huz.visible = q.yer.visible
		q.basL.visible = q.yer.visible
		if not yan:
			continue
		var h := Vector2(YOL[k][q.i][0], YOL[k][q.i][1])
		var hiz := 3.3
		if alarm > 0.0 and k == _yakin_kule():   # sirende en yakın kule oyuncuyu arar
			h = Vector2(o.px, o.pz) + Vector2(sin(_t * 1.3 + k * 2.0), cos(_t * 1.1 + k)) * 1.5
			hiz = 5.2
			q.bek = 0.0
		if q.bek > 0.0:
			q.bek -= dt
		else:
			var d := h - Vector2(q.x, q.z)
			var u := hiz * dt
			if d.length() <= u:
				q.x = h.x
				q.z = h.y
				if alarm <= 0.0:
					q.i = (q.i + 1) % YOL[k].size()
					q.bek = 1.1
			else:
				q.x += d.normalized().x * u
				q.z += d.normalized().y * u
		var hd := Vector3(q.x, 0.06, q.z)
		q.yer.position = hd
		for m in [q.bas, q.basL]:
			m.look_at(2.0 * m.position - hd, Vector3.UP)
		var im: ImmediateMesh = q.huz.mesh
		im.clear_surfaces()
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for a in 12:
			for v in [q.p, hd + Vector3(cos(a * TAU / 12.0), 0, sin(a * TAU / 12.0)) * RY, hd + Vector3(cos((a + 1) * TAU / 12.0), 0, sin((a + 1) * TAU / 12.0)) * RY]:
				im.surface_add_vertex(v)
		im.surface_end()


## Işığın geldiği yönde, dibinde bir siper var mı
func siperde(kule: Vector3) -> bool:
	if o.gizli:
		return true
	var y := (Vector2(kule.x, kule.z) - Vector2(o.px, o.pz)).normalized()
	for c in [0.0, 0.45, -0.45, 0.9, -0.9]:   # tam arkasında olmak şart değil, dibinde olmak yeter
		var v := y.rotated(c)
		var a := 0.3
		while a < (3.2 if c == 0.0 else 2.6):
			var i := floori((o.px + v.x * a) * 2.0)
			var j := floori((o.pz + v.y * a) * 2.0)
			if i >= 0 and j >= 0 and i < o.R2 and j < o.R2 and _sip[j * int(o.R2) + i] > 0:
				return true
			a += 0.25
	return false


func isikta() -> bool:
	for q in _isik:
		if Vector2(q.x - o.px, q.z - o.pz).length() < RY - 0.25 and not siperde(q.p):
			return true
	return false


func _gor_kare(dt: float) -> void:
	if b() != 0 or o.ic:
		gor = 0.0
		alarm = 0.0
		return
	var lit := isikta() and not Oturum.gorunmez
	if alarm > 0.0:
		_gorunmez = 0.0 if lit else _gorunmez + dt
		alarm = 12.0 if lit else alarm - dt
		_ates -= dt
		if lit and _ates <= 0.0:
			_ates = randf_range(1.1, 1.6)
			var en: Dictionary = _isik[_yakin_kule()]
			o.zombi_yon.iz(en.p.x, en.p.z + 1.6, o.px, o.pz)
			Ses.cal("shot", 0.8)
			if randf() < (0.55 if o.kosuyor else 0.8):
				o.hasar_al(8.0)
		if _gorunmez > 5.0 or alarm <= 0.0:
			alarm = 0.0
			gor = 0.0
			o.hud.duyur("Seni kaybettiler", "Işıklar yeniden dönüyor.", 2.4)
		return
	gor = clampf(gor + (dt / (1.9 if o.egiliyor else 1.0) if lit else -dt * 0.5), 0.0, 1.0)
	if gor >= 1.0:
		_alarm_ver()


func _alarm_ver() -> void:
	if alarm > 0.0:
		return
	alarm = 12.0
	gor = 1.0
	_gorunmez = 0.0
	_ates = 0.9
	Ses.cal("alarmZ", 0.8)
	o.hud.duyur("Görüldün!", "Bir taşın arkasına geç, kıpırdama.", 2.6)


# ---------------- köpekler ----------------
func _kopek_kare(dt: float) -> void:
	for i in _kopek.size():
		var d: Dictionary = _kopek[i]
		d.kok.visible = not o.ic
		d.golge.visible = d.kok.visible
		d.t += dt
		d.bk = maxf(0.0, d.bk - dt)
		d.mv = 0.0
		var u := Vector2(o.px, o.pz) - Vector2(d.ev)   # kulübesinden ölçülür: zincir onu tutar
		if o._bayrak.has("brn_k%d" % i) or b() >= 3:   # uyuyor: yana yatar
			o.kopek_yon._ciz(d, dt)
			d.kok.rotation.z = 1.45
			d.kok.position.y = 0.16
			continue
		var r := 3.7 if o.egiliyor else 5.8
		if Oturum.gorunmez:
			r = 0.0
		if u.length() < r and d.bk <= 0.0:
			d.bk = 2.2
			Ses.cal("bark", 1.0)
			o.hud.yukselen(d.x, d.z, "HAV!", Color("#ffcf6a"), 1.4)
			if b() == 0:
				_alarm_ver()
		if u.length() < r + 2.5:
			d.fx = u.normalized().x
			d.fz = u.normalized().y
			var h := Vector2(o.px, o.pz) - Vector2(d.ev)   # zincirin boyu 1,8
			var hd: Vector2 = d.ev + h.limit_length(1.8)
			var k := hd - Vector2(d.x, d.z)
			if u.length() < r and k.length() > 0.1:
				d.x += k.normalized().x * minf(k.length(), 5.0 * dt)
				d.z += k.normalized().y * minf(k.length(), 5.0 * dt)
				d.mv = 1.0
				d.walk += dt * 12.0
			d.bite = maxf(0.0, float(d.bite) - dt)
			if Vector2(o.px - d.x, o.pz - d.z).length() < 1.0 and d.bite <= 0.0 and not Oturum.gorunmez:
				d.bite = 1.2
				o.hasar_al(7.0)
				Ses.cal("dogAtt", 0.8)
		elif Vector2(d.x, d.z).distance_to(d.ev) > 0.15:   # yerine döner
			var g: Vector2 = Vector2(d.ev) - Vector2(d.x, d.z)
			d.x += g.normalized().x * 1.6 * dt
			d.z += g.normalized().y * 1.6 * dt
			d.fx = g.normalized().x
			d.fz = g.normalized().y
			d.mv = 1.0
			d.walk += dt * 7.0
		o.kopek_yon._ciz(d, dt)


func _et_at(i: int) -> void:
	o.envanter["uykuIlaci"] = int(o.envanter["uykuIlaci"]) - 1
	if int(o.envanter["uykuIlaci"]) <= 0:
		o.envanter.erase("uykuIlaci")
	Ses.cal("swing", 0.7)
	var d: Dictionary = _kopek[i]
	d.bk = 9.0
	o.hud.yukselen(d.x, d.z, "…", Color("#ffe9b0"), 1.4)
	await get_tree().create_timer(1.6, false).timeout
	o._bayrak["brn_k%d" % i] = 1
	o.xp_ekle(60)
	o.hud.yukselen(d.x, d.z, "z z z", Color("#cfe0ff"), 1.4)
	o.ipucu("Köpek uyudu. Dr. Nevin haklıymış.")
	o.kaydet()


# ---------------- dağıtım kutusu ----------------
func _kutu() -> void:
	if int(o.envanter.get("kroki", 0)) > 0:
		_konus([["SEN", "Üç kol var, üçü de etiketsiz. Krokiye bakıyorum…"], ["SEN", "“Işıldaklar ortak hat, soldan %s kol.” Sağ ol Hasan Usta." % ["birinci", "ikinci", "üçüncü"][_kol]]], _kes)
		return
	_sor("SEN", "Üç kol var, hiçbirinde yazı yok. Yanlışı siren çaldırır.", [["Birinci kol", _dene.bind(0)], ["İkinci kol", _dene.bind(1)], ["Üçüncü kol", _dene.bind(2)], ["Dokunma", func() -> void: pass]])


func _dene(k: int) -> void:
	if k == _kol:
		_kes()
		return
	Ses.cal("cizir", 1.0)
	_alarm_ver()


func _kes() -> void:
	o._bayrak["brn"] = 1
	_sure = KESINTI
	alarm = 0.0
	gor = 0.0
	Ses.cal("agirKapi", 0.8)
	Ses.cal("cizir", 1.0)
	o.sarsinti = 0.06
	o.xp_ekle(200)
	_konus([["KULE 3", "Işık gitti! Hepsi gitti!"], ["KULE 1", "Yedek jeneratörü çalıştırın! Nizamiyedekiler, yukarı çıkın!"], ["SEN", "Nizamiye boşaldı. Telsiz orada."]], func() -> void:
		o.hud.duyur("Karanlık bastı", "Jeneratör çalışmadan nizamiyeye git!", 3.0)
		Ses.cal("gorevYeni", 0.8))


# ---------------- nizamiye, telsiz ----------------
func _nizamiye() -> void:
	if b() == 0:
		Ses.cal("kilitli", 0.7)
		o.ipucu("İçeride nöbetçiler var. Önce ışığı kesip onları dışarı çekmeliyim.")
		return
	Ses.cal("door", 0.8)
	_sahne = true
	if o._bayrak.has("brn_emir"):
		_parola()
		return
	o._bayrak["brn_emir"] = 1
	_konus([["EMİR", "“Mahkum Kemal’e dokunulmayacak. Asansörü bir tek o bilir. İçeriye girilmeyecek, dışarıya çıkılmayacak.”"], ["EMİR", "“İmza: Ana Merkez.”"], ["SEN", "Onu içeride zombilerle tutup duvarın üstünden bekliyorlar."],
		["NÖBET ÇİZELGESİ", "“Parola sırası: Fener, Çapa, Martı, Dümen. Dün geceki parola: Çapa.”"]], _parola)


func _parola() -> void:
	_sor("ANA MERKEZ", "“Kule, burası Merkez. Işığınız neden söndü? Parola?”", [["Fener", _cevap.bind(false)], ["Çapa", _cevap.bind(false)], ["Martı", _cevap.bind(true)], ["Dümen", _cevap.bind(false)]])


func _cevap(dogru: bool) -> void:
	if not dogru:
		Ses.cal("cizir", 0.8)
		_konus([["ANA MERKEZ", "“Yanlış parola. Kimsin sen?”"], ["SEN", "Kapattım. Çizelgeye bir daha bakmalıyım: sıra Fener, Çapa, Martı, Dümen."]], func() -> void:
			_sahne = false
			_sure = maxf(6.0, _sure - 20.0))
		return
	_konus([["ANA MERKEZ", "“Parola doğru. Durum?”"], ["SEN", "Cezaevi düştü. Kuleler tutulamaz. Bütün adamlar bota."], ["ANA MERKEZ", "“Anlaşıldı. Kod defteri sende mi?”"], ["SEN", "Bende."], ["ANA MERKEZ", "“İyi. Onu denize düşürme. Bot adaya dönsün.”"]], _cekil)


func _cekil() -> void:
	if o.ver("telsizSifre", 1) < 1:
		o.yere_birak("telsizSifre", 1)
	o.kilit = true
	o.kam_hedef = Vector2(86, 144)
	Ses.cal("alarmZ", 0.5)
	var L: Array = []
	for i in 5:
		var k: Node3D = KARAKTER.new()
		o.add_child(k)
		k.kur("m", "siv")
		k._yeni_yol_tak("res://varliklar/karakterler/asker_%s.glb" % ("k" if i == 2 else "e"))
		k.position = Vector3(85.0 + (i % 2) * 1.8, 0, 131.0 - i * 1.9)
		L.append(k)
	var t := 0.0
	while t < 6.6:
		var dt := get_process_delta_time()
		t += dt
		for i in L.size():
			var k: Node3D = L[i]
			var h := 153.0 - i * 0.2
			if k.position.z < h:
				k.position.z += 4.6 * dt
				k.walk += dt * 13.0
				k.move = 1.0
			elif k.position.x > 82.2:
				k.position.x -= 3.0 * dt
			else:
				k.visible = false
			k.yaw = 0.0
			k.poz()
		o.kam_hedef = Vector2(85, minf(152.0, 140.0 + t * 2.2))
		await get_tree().process_frame
		if not is_inside_tree():
			return
	for k in L:
		k.queue_free()
	Ses.cal("koruk", 0.8, 0.7)
	if _bot != null:
		var tw := create_tween().set_parallel()
		for m in [_bot, _botL]:
			if m != null:
				tw.tween_property(m, "position:z", m.position.z + 22.0, 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		create_tween().tween_property(o, "kam_hedef", Vector2(83.5, 164.0), 2.2)
		await tw.finished
	if not is_inside_tree():
		return
	o._bayrak["brn"] = 3
	o.xp_ekle(400)
	_kapi_yaz(true)
	Ses.cal("agirKapi", 1.0)
	o.kam_hedef = Vector2(86, 116)
	await get_tree().create_timer(2.6, false).timeout
	o.kam_hedef = Vector2.INF
	o.kilit = false
	_sahne = false
	_asker_koy()
	o.hud.duyur("+ Telsiz Şifresi", "Ana Merkez’de kameraları kör eder. Cezaevinin kapısı açıldı.", 4.4)
	Ses.cal("gorevTamam", 0.9)
	o.kaydet()


# ---------------- geride kalan asker ----------------
func _asker_koy() -> void:
	var k: Node3D = KARAKTER.new()
	o.add_child(k)
	k.kur("m", "siv")
	k._yeni_yol_tak("res://varliklar/karakterler/asker_e.glb")
	k.position = Vector3(88.6, 0, 129.2)
	k.kol_yuk = 1.0
	k.yaw = 0.0
	k.poz()
	_asker = {"k": k}


func _asker_konus() -> void:
	_konus([[AS, "Ateş etme! Botu kaçırdım. Silahım yerde, bak."], [AS, "Altı aylık askerim. Bize burada mahkum var dediler, kimse zombi demedi."], ["SEN", "İçeridekilere üç yıldır yemek attınız mı?"], [AS, "Yalnız birine. Kemal’e. Duvardan sarkıtıyorduk."]], func() -> void:
		_sor("SEN", "Titriyor. Daha çocuk.", [["Bırak gitsin", _asker_son.bind(1)], ["Bağla, silahını al", _asker_son.bind(2)]]))


func _asker_son(k: int) -> void:
	o._bayrak["brnAsker"] = k
	var n: Node3D = _asker.k
	if k == 1:
		_konus([[AS, "Sabah botla dönerim, seni görmedim derim."], [AS, "Merkeze inersen… arşiv koridorunda nöbetim var. Başımı çeviririm."]], func() -> void:
			_asker = {}
			n.kol_yuk = 0.0
			n.move = 1.0
			o.kaydet()
			var t := 0.0
			while t < 5.0 and is_instance_valid(n):
				var dt := get_process_delta_time()
				t += dt
				n.position.z += 3.6 * dt if n.position.z < 146.0 else 0.0
				n.position.x = move_toward(n.position.x, 86.0, dt * 1.5)
				n.yaw = 0.0
				n.walk += dt * 11.0
				n.poz()
				await get_tree().process_frame
			if is_instance_valid(n):
				n.queue_free())
		return
	if not o.aletler.any(func(a): return a.id == "tabanca"):
		o.aletler.append({"id": "tabanca", "dur": 0.0})
	var al: int = o.ver("mermi", 24)
	if al < 24:
		o.yere_birak("mermi", 24 - al)
	_konus([[AS, "Sıkma o kadar… Tamam, tamam."], ["SEN", "Sabah biri gelir. Gelmezse çözülmesini bilirsin."]], func() -> void:
		_asker = {}
		n.kol_yuk = 0.0
		n.otur = 1.0
		n.position = Vector3(93.4, 0, 129.4)
		n.poz()
		o.hud.duyur("Askerin silahı sende", "Tabanca ve 24 mermi.", 3.0)
		o.kaydet())


# ---------------- görev, kare ----------------
func gorev() -> Dictionary:
	if b() == 0:
		var kr := int(o.envanter.get("kroki", 0)) > 0
		return {"t": "Işıldakları söndür", "h": "Gölgeden gölgeye geç. Dağıtım kutusu burnun batı ucunda." + (" Doğru kol krokide yazıyor." if kr else ""), "p": hed.kutu}
	return {"t": "Nizamiyedeki telsiz (%d sn)" % ceili(_sure), "h": "Jeneratör çalışmadan nizamiyeye gir.", "p": hed.nizam}


func _process(dt: float) -> void:
	if o == null or o.npc_yon == null or o.lamba_yon == null or get_tree().paused:
		return
	if not _hazir:
		_hazir = true
		_basla()
		return
	_t += dt
	for q in o.ix_liste:
		if str(q.id).begins_with("brn_"):
			q["r"] = q.r0 if str(q.lab.call()) != "" else 0.0
		elif q.id == "bodrum" and not o._bayrak.has("sec"):   # kart yokken dolap, parmaklığın ardındaki Kemal'i örtmesin
			q["r"] = 2.2 if int(o.envanter.get("kartKirmizi", 0)) > 0 else 1.1
	_bar.queue_redraw()
	var tr := b() >= 3
	for n in o.npc_yon.liste:   # Tarkan, adamlar gidince yanaşır
		if n.id == "tarkan":
			n.node.visible = tr and not o.ic
			n.golge.visible = n.node.visible
			n.x = hed.tarkan[0] if tr else -60.0
	if _sandal != null:
		_sandal.visible = tr and not o.ic
	for m in [_bot, _botL]:
		if m != null and tr and not _sahne:
			m.visible = false
	_kopek_kare(dt)
	_isik_kare(dt)
	if o.olu:
		if not _oldu:
			_oldu = true
			alarm = 0.0
			gor = 0.0
			if b() == 1:
				o._bayrak["brn"] = 0
				_sahne = false
		return
	_oldu = false
	if b() >= 3 or o.ic:
		return
	if o.tod > 0.9 or o.tod < 0.7:   # iş bitene kadar gece
		o.tod = 0.9 if o.tod > 0.9 else 0.79
	_gor_kare(dt)
	if b() == 1 and not _sahne:
		_sure -= dt
		if _sure <= 0.0:
			o._bayrak["brn"] = 0
			_kol = randi() % 3
			Ses.cal("bmetal", 0.9)
			o.hud.duyur("Jeneratör çalıştı", "Işıldaklar geri geldi. Kutuya dön.", 3.0)


func _bar_ciz() -> void:
	if o == null or o.ic or o.olu or b() >= 3 or _sahne:
		return
	var L: Array = []
	if b() == 1:
		L.append(["KARANLIK %d sn" % ceili(_sure), _sure / KESINTI, Color("#7fb4d8") if _sure > 25.0 else Color("#e0583a")])
	elif alarm > 0.0:
		L.append(["SİREN: SAKLAN", 1.0 - _gorunmez / 5.0, Color("#e0583a")])
	else:
		L.append(["IŞIKTASIN" if isikta() else ("SİPERDESİN" if not _isik.is_empty() and siperde(_isik[_yakin_kule()].p) else "AÇIKTASIN"), gor, Color("#ffc24a") if gor < 0.6 else Color("#e0583a")])
	var f: Font = o.hud.yazi_tipi(800)
	var x := roundf(_bar.size.x / 2.0) - 70.0
	var y := _bar.size.y - 172.0
	for q in L:
		_bar.draw_string_outline(f, Vector2(x + 1, y - 3), tr(q[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color("#1d120a"))
		_bar.draw_string(f, Vector2(x + 1, y - 3), tr(q[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ffe9b0"))
		_bar.draw_rect(Rect2(x, y, 116, 10), Color("#1d120a"))
		_bar.draw_rect(Rect2(x + 2, y + 2, 112, 6), Color("#4a3220"))
		_bar.draw_rect(Rect2(x + 2, y + 2, roundf(112.0 * clampf(q[1], 0.0, 1.0)), 6), q[2])
