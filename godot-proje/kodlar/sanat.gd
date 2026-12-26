extends Node3D
## Panematikos: ayakta uyuyan hastaları uyandırmamak. Ses çubuğu, gramofonla sesi gizlemek, yanık koğuş itirafı, kaçış gecesi (çan ya da savaş), uyku ilacı.
## Köy ve sanatoryum işleri npc görevleriyle yürür (u0…, u1…). Bu dosyanın bayrakları:
##   pn: 0 kaçıştan önce · 1 çan gecesi · 2 köy savunması · 3 bitti, Nevin’le konuş · 4 kediotu · 5 ilaç alındı, Atlas’ın kaydı
##   pn_deg 0–3 değirmen · pnPusu kuyudaki haydutlar · pn_p0..2 plak alındı · pn_g0..2 plak gramofonda · pnNevin 1 affedildi, 2 affedilmedi · pnSon 1 şapel, 2 savaş
const KARAKTER := preload("res://kodlar/karakter.gd")
const YON := [Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1)]
const BAHCE := Rect2(13, 26, 99, 31)
const GR := 12.0            # gramofonun gizlediği yarıçap
const CALMA := 45.0
const N_ := "DR. NEVİN"
const GEREK := 12
const KOY_CAN := 5
var o: Node3D
var hed: Dictionary
var ses := 0.0              # ses çubuğu 0..1
var _alan: PackedByteArray
var _n := 128
var _uyku: Array = []       # uyuyanların kayıtları (zombi.gd listesindeki sözlükler)
var _gr := [0.0, 0.0, 0.0]  # çalma süresi
var _halka: Array = []
var _plak: Array = []
var _muz: AudioStreamPlayer
var _kanat: MeshInstance3D
var _kh := 0.0
var _su: CPUParticles3D
var _kapali: MeshInstance3D
var _kalas: MeshInstance3D
var _bar: Control
var _hazir := false
var _oldu := false
var _gonce := 0.0
var _zz := 0.0
var _can := 0.0             # çan sesi sürüyor
var _canb := 0.0
var _giren := 0
var _koy := KOY_CAN
var _olen := 0
var _dalga := 0
var _ara := 0.0
var _nob := {}
var _sahne := false
var _tik := 3.0
var _ot: Array = []


func b() -> int:
	return int(o._bayrak.get("pn", 0))


func bv(k: String) -> bool:
	return o._bayrak.has("pn_" + k)


func _g(k: String) -> int:
	return int(o.gorev.get("panematikos:" + k, 0))


func _v(k: String) -> Vector2:
	return Vector2(hed[k][0], hed[k][1])


func _w(k: String, i: int) -> Vector2:
	return Vector2(hed[k][i][0], hed[k][i][1])


func kur(oyun: Node3D) -> void:
	o = oyun
	hed = o.veri.hed
	_n = int(o.veri.N)
	_alan = FileAccess.get_file_as_bytes("res://veri/panematikos_yol.bin")
	_ix("deg", _v("deg"), 2.2, func() -> String: return ["SARMAŞIĞI KES", "SARMAŞIĞI KES", "FRENİ BOŞALT"][int(o._bayrak.get("pn_deg", 0))] if int(o._bayrak.get("pn_deg", 0)) < 3 and (_g("u0.1") > 0) else "", _degirmen)
	for i in 3:
		_ix("p%d" % i, _w("plak", i), 1.9, func() -> String: return "PLAĞI AL" if not bv("p%d" % i) and _g("u0.1") == 2 else "", _plak_al.bind(i))
		_ix("g%d" % i, _w("gram", i), 2.0, _gram_ad.bind(i), _gramofon.bind(i))
	for i in 5:
		_ix("d%d" % i, _w("dosya", i), 1.5, func() -> String: return "DOSYAYI AL" if _g("u1.3") == 1 and not bv("d%d" % i) else "", _dosya.bind(i))
	_ix("kapi", _v("kapi") + Vector2(0, 1.0), 2.2, func() -> String: return "KİLİTLİ KAPI" if _kapali.visible else "", func() -> void:
		Ses.cal("kilitli", 0.8)
		o.ipucu("Zincirli. Anahtarı köyde birinde olmalı."))
	_ix("kogus", _v("kogus"), 2.2, func() -> String: return "İSİMLERİ OKU" if _g("u1.1") == 1 and not o._bayrak.has("panematikos:c1_temiz") else "", _kogus)
	_ix("can", _v("ip"), 1.9, func() -> String: return "ÇANI ÇAL" if b() == 1 and _canb <= 0.0 and not _sahne else "", _can_cal)
	_ix("sapel", _v("sapel") + Vector2(-1.6, 0.6), 1.9, func() -> String: return "KAPIYI KAPAT" if b() == 1 and _giren >= GEREK and not _sahne else "", _sapel_kapat)
	_ix("ot", _v("ot"), 1.9, func() -> String: return "KEDİOTU TOPLA" if b() == 4 and not bv("ot") else "", _ot_al)
	_kapali = _tek("pmKapiK", _v("kapi"))
	_kalas = _tek("pmKalas", _v("sapel") + Vector2(0, -0.6))
	_kalas.visible = false
	for i in 3:
		_plak.append(_tek("pmPlak", _w("plak", i) + Vector2(0, -0.35)))
		var h := MeshInstance3D.new()   # plağın sesi nereye kadar gizler
		var tm := TorusMesh.new()
		tm.inner_radius = GR - 0.10
		tm.outer_radius = GR
		tm.rings = 48
		tm.ring_segments = 4
		h.mesh = tm
		var mt := StandardMaterial3D.new()
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mt.albedo_color = Color(1.0, 0.80, 0.42, 0.55)
		h.material_override = mt
		h.scale = Vector3(1, 0.15, 1)
		h.position = Vector3(_w("gram", i).x, 0.06, _w("gram", i).y - 0.9)
		h.visible = false
		o.add_child(h)
		_halka.append(h)
	_muz = AudioStreamPlayer.new()
	if ResourceLoader.exists("res://varliklar/ses/gramofon.mp3"):
		var st: AudioStreamMP3 = load("res://varliklar/ses/gramofon.mp3")
		st.loop = true
		_muz.stream = st
	_muz.volume_db = -60.0
	add_child(_muz)
	_su = CPUParticles3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE * 0.09
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.albedo_color = Color("#7fc4d6")
	bm.material = sm
	_su.mesh = bm
	_su.amount = 18
	_su.lifetime = 0.7
	_su.direction = Vector3(0, 1, 0)
	_su.spread = 22.0
	_su.initial_velocity_min = 1.6
	_su.initial_velocity_max = 2.4
	_su.position = Vector3(o.veri.adlar.kuyu[0], 0.7, o.veri.adlar.kuyu[1])
	_su.emitting = false
	o.add_child(_su)
	_bar = Control.new()
	_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.draw.connect(_bar_ciz)
	o.hud.kok.add_child(_bar)


func _tek(ad: String, p: Vector2, y := 0.0) -> MeshInstance3D:
	return o._tek(ad, Transform3D(Basis.IDENTITY, Vector3(p.x, y, p.y)), Color.WHITE, 0.0, true)


func _ix(k: String, p: Vector2, r: float, lab: Callable, fn: Callable) -> void:
	o.ix_liste.append({"id": "pan_" + k, "x": p.x, "z": p.y, "r": 0.0, "r0": r, "lab": lab, "fn": fn})


func _konus(l: Array, son := Callable()) -> void:
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(l, func() -> void:
		o.get_tree().paused = false
		if son.is_valid():
			son.call())


func _duyur(baslik: String, alt := "", xp := 0) -> void:
	if xp > 0:
		o.xp_ekle(xp)
	o.hud.duyur(baslik, alt, 3.4)
	Ses.cal("gorevYeni", 0.8)
	o.kaydet()


## Kayıt yüklendikten sonra bir kez
func _basla() -> void:
	if not o._bayrak.has("pn"):   # eski kayıtlar
		if _g("u1.5") == 2 or _g("u1.4") == 2:
			o._bayrak["pn"] = 5
			o._bayrak["pnSon"] = 1
			o._bayrak["pnNevin"] = 1
			if int(o.envanter.get("uykuIlaci", 0)) == 0:
				o.ver("uykuIlaci", 3)
		if _g("u0.1") == 2:
			o._bayrak["pn_deg"] = 3
			o._bayrak["pnPusu"] = 1
			o._bayrak["panematikos:pnPusu"] = 1
		if _g("u1.1") == 2:
			o._bayrak["pnNevin"] = int(o._bayrak.get("pnNevin", 1))
	if b() in [1, 2]:   # yarıda kalan gece baştan
		o._bayrak["pn"] = 0
	if _g("u1.4") == 1 and not bv("gece"):
		o.gorev["panematikos:u1.4"] = 0
	for m in o.get_children():
		if m is MeshInstance3D and m.get_meta("ad", "") == "pmKanat":
			_kanat = m
		elif m is MeshInstance3D and m.get_meta("ad", "") == "pmOt":
			_ot.append(m)
	_kapi_yaz()
	if b() == 0:
		_uyut()
	if b() >= 3 and int(o._bayrak.get("pnSon", 1)) == 1:
		_kalas.visible = true
	_su.emitting = int(o._bayrak.get("pn_deg", 0)) >= 3


## Bahçe kapısı: anahtar Yusuf’a verilince açılır
func _kapi_yaz() -> void:
	var kapali := _g("u0.2") != 2 and _g("u1") == 0
	_kapali.visible = kapali
	for j in range(114, 116):
		for i in range(116, 124):
			o.engel[j * int(o.R2) + i] = 1 if kapali else 0


# ---------------- uyuyanlar ----------------
func _uyut() -> void:
	for i in hed.uyu.size():
		if bv("u%d" % i):
			continue
		var p := _w("uyu", i)
		_uyku.append(_hasta(p, i, true))


func _hasta(p: Vector2, i: int, uyur: bool) -> Dictionary:
	var q: Dictionary = o.zombi_yon.yarat(p.x, p.y, 2.6, "m" if i % 2 else "f", "", "normal")
	q.node.tint = Color(1.55, 1.70, 1.78)   # solgun hasta önlüğü
	if q.node._yeni != null:
		q.node._yeni_boya(q.node._yeni)
	q["kal"] = 1
	q["hst"] = i
	q["ev"] = p
	q["evy"] = fmod(i * 2.4, TAU)
	q["uyu"] = uyur
	q["zt"] = randf() * 5.0
	return q


## zombi.gd sorar: uyuyan hasta yerinde sallanır. true: bu kare işi bitti
func uyur(q: Dictionary, dt: float, d: float) -> bool:
	if not q.uyu:
		return false
	if q.hit > 0.0 or float(q.get("burn", 0.0)) > 0.0:   # vurulan uyanır, sesi yanındakini de uyandırır
		_uyandir(Vector2(q.x, q.z), 3)
		q.uyu = false
		q.ch = true
		return false
	var k: Node3D = q.node
	k.visible = d < 23.0 and not o.ic
	q.golge.visible = k.visible
	if not k.visible:
		return true
	q["zt"] = float(q.zt) + dt
	k.position = Vector3(q.x, 0, q.z)
	q.golge.position = k.position
	k.yaw = float(q.evy)
	k.walk = 0.0
	k.move = 0.0
	k.lunge = 0.0
	k.flash_ayarla(0.0)
	k.zombi = false   # uykuda kolları iner
	k.uykuda = true
	k.poz()
	k.uykuda = false
	k.zombi = true
	var s := sin(float(q.zt) * 0.9) * 0.055
	k.transform = Transform3D(k.transform.basis * Basis(Vector3.RIGHT, 0.10 + s * 0.6) * Basis(Vector3.FORWARD, s), k.transform.origin)
	return true


## Uyanıp avını kaybeden hasta yatağına döner: [yön, hız]
func yon(q: Dictionary) -> Array:
	if b() == 1 and _can > 0.0:   # çana yürür
		var y0 := _akis(q, 0)
		return [y0, 1.9 * float(q.spd) if y0 != Vector2.ZERO else 0.0]
	if b() == 2:
		var y1 := _akis(q, 1)
		return [y1, 1.7 * float(q.spd) if y1 != Vector2.ZERO else 0.0]
	if b() == 1:   # çan sustu: oyalanır
		q["oy"] = float(q.get("oy", 0.0)) - get_process_delta_time()
		if q.oy <= 0.0:
			q["oy"] = randf_range(1.5, 3.5)
			q["oyd"] = Vector2.from_angle(randf() * TAU) if randf() < 0.7 else Vector2.ZERO
		return [q.get("oyd", Vector2.ZERO), 0.5]
	var h: Vector2 = q.ev - Vector2(q.x, q.z)
	if h.length() < 0.5:
		q.uyu = true
		return [Vector2.ZERO, 0.0]
	return [h.normalized(), 1.1 * float(q.spd)]


func _akis(q: Dictionary, a: int) -> Vector2:
	var dt := get_process_delta_time()
	if q.has("kay"):   # sıkışan, yolun açık yerine doğru kayar
		var v: Vector2 = q.kay - Vector2(q.x, q.z)
		if v.length() < 0.15 or v.length() > 4.0:
			q.erase("kay")
		else:
			v = v.normalized() * minf(v.length(), 1.6 * dt)
			q.x += v.x
			q.z += v.y
			q.fx = v.x / maxf(v.length(), 0.001)
			q.fz = v.y / maxf(v.length(), 0.001)
			q.walk += dt * 5.0
		return Vector2.ZERO
	q["skt"] = float(q.get("skt", 1.4)) - dt
	if q.skt <= 0.0:
		q.skt = 1.4
		var ye := Vector2(q.x, q.z)
		if ye.distance_to(q.get("sky", Vector2.INF)) < 0.45 and float(q.get("gec", 0.0)) <= 0.0:
			var u := Vector2i(clampi(floori(q.x), 0, _n - 1), clampi(floori(q.z), 0, _n - 1))
			for k in 2:
				var y2 := _alan[a * _n * _n + u.y * _n + u.x]
				if y2 < 8:
					u += YON[y2]
			q["kay"] = Vector2(u) + Vector2(0.5, 0.5)
		q["sky"] = ye
	var i := clampi(floori(q.x), 0, _n - 1)
	var j := clampi(floori(q.z), 0, _n - 1)
	var y := _alan[a * _n * _n + j * _n + i]
	if y >= 8:
		return Vector2.ZERO
	var c: Vector2i = YON[y]
	return Vector2(i + c.x + 0.5 - q.x, j + c.y + 0.5 - q.z).normalized()


func _uyandir(p: Vector2, en_cok: int) -> int:
	var L := _uyku.filter(func(q): return q.uyu and q.hp > 0.0 and Vector2(q.x, q.z).distance_to(p) < 15.0)
	L.sort_custom(func(a, c): return Vector2(a.x, a.z).distance_to(p) < Vector2(c.x, c.z).distance_to(p))
	var n := mini(en_cok, L.size())
	for i in n:
		L[i].uyu = false
		L[i].ch = true
		L[i]["dolan"] = 6.0
		L[i].cd = 0.6
		o.hud.yukselen(L[i].x, L[i].z, "!", Color("#ff6a4a"), 2.1)
	if n > 0:
		Ses.zombi_fark()
	return n


func gizli() -> bool:   # çalan gramofonun içinde mi
	for i in 3:
		if _gr[i] > 0.0 and _w("gram", i).distance_to(Vector2(o.px, o.pz)) < GR:
			return true
	return false


func bahcede() -> bool:
	return b() == 0 and not o.ic and BAHCE.has_point(Vector2(o.px, o.pz)) and _uyku.any(func(q): return q.uyu and q.hp > 0.0)


func _ustunde(L: Array) -> bool:
	return L.any(func(c): return absf(c[0] - o.px) < 1.3 and absf(c[1] - o.pz) < 0.9)


func _ses_kare(dt: float) -> void:
	var p := Vector2(o.px, o.pz)
	if not bahcede():
		ses = maxf(0.0, ses - dt * 0.4)
		_gonce = o.gurultu_t
		return
	if not bv("ders"):
		o._bayrak["pn_ders"] = 1
		_konus([["SEN", "Ayakta uyuyorlar. Hepsi yatağının başında."], ["SEN", "Çömelirsem duymazlar. Cama ve kuru yaprağa basmamalıyım."]] + ([["SEN", "Sarıkaya’nın muhtarı da bunların arasında olmalı."]] if int(o._bayrak.get("sar", 0)) >= 3 else []))
		return
	var art := 0.0
	var yuru: bool = o.mv > 0.0
	if yuru:
		art = (0.50 if o.kosuyor else (0.012 if o.egiliyor else 0.09)) * (0.5 if o.envanter.has("keceCarik") else 1.0)
		var en := 99.0
		for q in _uyku:
			if q.uyu:
				en = minf(en, Vector2(q.x, q.z).distance_to(p))
		art *= 1.3 if en < 4.0 else (1.0 if en < 10.0 else 0.6)
		var eski := _tik
		_tik -= dt
		if _ustunde(o.veri.cam):
			art += 0.22 if o.egiliyor else 0.85
			if _tik <= 0.0:
				_tik = 0.3
				Ses.cal("can", 0.5, 1.7)
		elif _ustunde(o.veri.yaprak):
			art += 0.10 if o.egiliyor else 0.40
			if _tik <= 0.0:
				_tik = 0.35
				Ses.cal("cali", 0.6, 1.3)
		elif eski < 0.0:
			_tik = 0.0
	if o.gurultu_t > _gonce + 0.3:   # vuruş, kırma, yağma
		ses += 0.30 if o.gurultu_t < 3.0 else 0.8
	_gonce = o.gurultu_t
	if gizli():
		ses = maxf(0.0, ses - dt * 0.5)
		return
	ses = clampf(ses + (art * dt if art > 0.02 else -0.20 * dt), 0.0, 1.0)
	if ses >= 1.0:
		ses = 0.25
		if _uyandir(p, 4) > 0:
			o.hud.duyur("Uyandılar!", "Kaç, izini kaybettir. Seni göremeyince yeniden uyurlar.", 2.6)


# ---------------- köy ----------------
func _degirmen() -> void:
	var n := int(o._bayrak.get("pn_deg", 0)) + 1
	o._bayrak["pn_deg"] = n
	o.zombi_yon.ses(o.px, o.pz, 24.0)
	if n < 3:
		Ses.cal("chop", 0.9)
		Ses.cal("cali", 0.8)
		o.sarsinti = 0.05
		o.ipucu("Gürültü duyuldu. Bir dal daha var." if n == 1 else "Kanat serbest. Şimdi freni boşalt.")
		return
	Ses.cal("agirKapi", 0.8)
	o.sarsinti = 0.08
	_su.emitting = true
	_duyur("Değirmen dönüyor", "Kuyuya su geldi. Yusuf’a haber ver." if o._bayrak.has("panematikos:pnPusu") else "Su geldi ama kuyunun başında hâlâ haydutlar var.", 90)


func _plak_al(i: int) -> void:
	o._bayrak["pn_p%d" % i] = 1
	_plak[i].visible = false
	Ses.cal("pick", 0.9)
	var n := [0, 1, 2].filter(func(k): return bv("p%d" % k)).size()
	_duyur("Gramofon plağı %d/3" % n, ["“Tepede Vals”. Kabı çay kokuyor.", "“Uyku Ninnisi”. Üstünde un izi var.", "“Bahar Tangosu”. Arkasında çocuk resmi."][i], 50)


func _bos_plak() -> int:
	var n := 0
	for i in 3:
		n += (1 if bv("p%d" % i) else 0) - (1 if bv("g%d" % i) else 0)
	return n


func _gram_ad(i: int) -> String:
	if b() != 0:
		return ""
	if not bv("g%d" % i):
		return "PLAĞI TAK, KUR" if _bos_plak() > 0 else "GRAMOFON (PLAK YOK)"
	return "GRAMOFONU KUR" if _gr[i] <= 0.0 else ""


func _gramofon(i: int) -> void:
	if not bv("g%d" % i):
		if _bos_plak() < 1:
			o.ipucu("Plaksız çalmaz. Dr. Nevin plakları köydeki kahveye, fırına ve okula dağıtmış.")
			return
		o._bayrak["pn_g%d" % i] = 1
		o.kaydet()
	Ses.cal("koruk", 0.4, 1.4)
	_gr[i] = CALMA
	if not bv("gders"):
		o._bayrak["pn_gders"] = 1
		o.ipucu("Halkanın içinde sesin duyulmaz. Plak %d saniye çalar." % int(CALMA))


func _dosya(i: int) -> void:
	if o.ver("hastaDosya", 1) < 1:
		o.yere_birak("hastaDosya", 1)
	o._bayrak["pn_d%d" % i] = 1
	Ses.cal("paper", 0.8)
	o.hud.yukselen(o.px, o.pz, ["Yatak 4: Selim, 41", "Yatak 9: Nermin, 33", "Yatak 12: Osman, 58", "Yatak 15: Aysel, 27", "Yatak 21: Cevat, 19"][i], Color("#ffe9b0"), 2.2)
	o.kaydet()


# ---------------- yanık koğuş ve itiraf ----------------
func _kogus() -> void:
	Ses.cal("creak", 0.8)
	_konus([["SEN", "Kapıya isimler kazınmış. İçeriden. Yirmi üç tane."], ["SEN", "Sürgü dışarıda. Kilit de dışarıda. Bu kapıyı biri kilitlemiş."], ["SEN", "En altta bir çocuk yazısı var: “Doktor abla anahtarı bulunca gelecek.”"]], func() -> void:
		o._bayrak["panematikos:c1_temiz"] = 1
		_duyur("Yirmi üç isim", "Dr. Nevin’e dön.", 120))


func _itiraf() -> void:
	_konus([[N_, "Yirmi üç isim. Hepsini ezbere bilirim."], [N_, "O gece telefon çaldı. “Enfeksiyon var, koğuşu mühürleyin,” dediler. Sesi tanıyordum. Ana Merkez."], [N_, "Yangını onlar çıkardı. Ama kapıyı ben kilitledim. Emir geldi, ben de kilitledim."],
		["SEN", "Bağırdıklarını duydun mu?"], [N_, "Her gece."]], func() -> void:
		o.get_tree().paused = true
		o.npc_yon.dlg.soyle("SEN", "Dr. Nevin gözünü senden kaçırmıyor. Bir şey söylemeni bekliyor.", [
			["Artık onları yaşatıyorsun. Affediyorum.", _affet.bind(1)],
			["Bunu ben affedemem.", _affet.bind(2)]], func() -> void: pass))


func _affet(k: int) -> void:
	o.get_tree().paused = false
	o._bayrak["pnNevin"] = k
	_konus([[N_, "Bunu hak etmedim. Ama boşa da harcamam."], [N_, "Bir gün başın sıkışırsa yanında bir doktor olacak. Söz."]] if k == 1 else [[N_, "Doğru. Senin affedebileceğin bir şey değil bu."], [N_, "Ben burada kalacağım. Uyuyanların başında. Ömrüm yettiği kadar."]], func() -> void:
		_duyur("Kararını verdin", "Şimdi arşive elektrik lazım. Dr. Nevin’le konuş."))


# ---------------- kaçış gecesi ----------------
func _gece_sor() -> void:
	_konus([[N_, "Dosyaları yerine koydum. Jeneratör çok ısındı, sesini duyuyor musun?"], [N_, "Patlarsa hepsi birden uyanır. Bu gece olur, yarın gece olur. Kaçarı yok."], [N_, "Şapelin çanı var. Eskiden hastaları ayine çanla toplardık. Hâlâ yürürler o sese."],
		[N_, "Ya onları şapele topla, kapıyı kapat. Ya da köyün merdivenlerinde dur, tek tek indir. Yusuf tüfeğini aldı, orada bekliyor."]], func() -> void:
		o.get_tree().paused = true
		o.npc_yon.dlg.soyle(N_, "Ne yapacaksın?", [
			["Çanı çalacağım", _gece_basla.bind(1)],
			["Köyü savunacağım", _gece_basla.bind(2)],
			["Hazırlanayım", o.npc_yon._son]], o.npc_yon._son))


func _gece_basla(k: int) -> void:
	o.get_tree().paused = false
	o.gorev["panematikos:u1.4"] = 1
	o.tod = 0.8
	_sahne = true
	o.kilit = true
	o.kam_hedef = _v("gen")
	for i in 3:
		_gr[i] = 0.0
	await get_tree().create_timer(1.3, false).timeout
	Ses.cal("yaniyor", 1.0)
	Ses.cal("agirKapi", 1.0, 0.6)
	o.sarsinti = 0.22
	_alev(true)
	await get_tree().create_timer(1.5, false).timeout
	Ses.cal("alarmZ", 0.7)
	o.kam_hedef = Vector2.INF
	o.kilit = false
	_sahne = false
	_giren = 0
	_koy = KOY_CAN
	_olen = 0
	_dalga = 0
	_can = 0.0
	_canb = 0.0
	o._bayrak["pn"] = k
	_uyku = _uyku.filter(func(q): return q.hp > 0.0 and is_instance_valid(q.node))
	for i in hed.uyu.size():   # eksilenlerin yerine içeridekiler çıkar
		if _uyku.size() >= 18:
			break
		if not _uyku.any(func(q): return int(q.hst) == i):
			_uyku.append(_hasta(_w("uyu", i), i, true))
	for q in _uyku:
		q.uyu = false
		q.ch = false
		q["gec"] = randf_range(0.0, 4.0)
	_nevin_gizle()
	if k == 1:
		_duyur("Hepsi uyandı!", "Batıdaki şapele koş, çanı çal. Çömel, seni görmesinler.")
	else:
		_ara = 26.0
		_nob_kur()
		_duyur("Hepsi uyandı!", "Merdivenlere koş. Köye %d hasta girerse köy düşer." % KOY_CAN)


func _alev(yeni: bool) -> void:
	for a in get_tree().get_nodes_in_group("panAlev"):
		a.queue_free()
	var a2: Node3D = preload("res://kodlar/ates.gd").new()
	a2.olcek = 2.2 if yeni else 0.8
	a2.position = Vector3(_v("gen").x, 0.3, _v("gen").y)
	a2.scale = Vector3.ONE * (2.2 if yeni else 0.8)
	a2.add_to_group("panAlev")
	o.add_child(a2)


func _nevin_gizle() -> void:
	for n in o.npc_yon.liste:
		if n.id == "u1":
			var g: bool = b() in [1, 2]
			n.node.visible = not g and not o.ic
			n.golge.visible = n.node.visible
			if not n.has("x0"):
				n["x0"] = n.x
			n.x = -60.0 if g else n.x0


func _can_cal() -> void:
	_canb = 5.0
	_can = 15.0
	Ses.cal("kuleCani", 1.0)
	o.sarsinti = 0.03
	for q in _uyku:
		if Vector2(q.x - o.px, q.z - o.pz).length() > 4.0:
			q.ch = false
	if not bv("cders"):
		o._bayrak["pn_cders"] = 1
		o.ipucu("Çana yürüyorlar. Çanın arkasında çömel, ses kesilince yeniden çal.")


func _can_kare(dt: float) -> void:
	_can = maxf(0.0, _can - dt)
	_canb = maxf(0.0, _canb - dt)
	var s := _v("sapel")
	for q in _uyku.duplicate():
		if q.hp <= 0.0 or not is_instance_valid(q.node):
			_uyku.erase(q)
			_olen += 1
			continue
		q["dyz"] = 0.32 if _can > 0.0 else 0.7
		if not q.ch and Vector2(q.x, q.z).distance_to(s) < 1.5 and _can > 0.0:   # içeri girdi
			q.node.queue_free()
			q.golge.queue_free()
			o.zombi_yon.liste.erase(q)
			_uyku.erase(q)
			_giren += 1
			Ses.cal("creak", 0.35)
			if _giren == GEREK:
				o.hud.duyur("Şapel doldu", "Kapıyı kapat!", 2.6)
				Ses.cal("gorevYeni", 0.8)
	if _giren < GEREK and _uyku.size() + _giren < GEREK + 1:   # çoğunu vurduysa yenisi gelir
		var i: int = randi() % int(hed.uyu.size())
		if _w("uyu", i).distance_to(Vector2(o.px, o.pz)) > 12.0:
			_uyku.append(_hasta(_w("uyu", i), i, false))


func _sapel_kapat() -> void:
	_sahne = true
	_kalas.visible = true
	Ses.cal("agirKapi", 1.0)
	Ses.cal("bwood", 0.9)
	o.sarsinti = 0.10
	_dagit()
	_konus([["SEN", "Bu kapıyı da dışarıdan kapattım."], ["SEN", "Ama bu sefer içeride yangın yok. Uyuyacaklar. Sabaha Nevin gelir."]], _gece_bitti.bind(1))


# savaş
func _nob_kur() -> void:
	if not _nob.is_empty():
		return
	var k: Node3D = KARAKTER.new()
	o.add_child(k)
	k.kur("m", "siv")
	k._yeni_yol_tak("res://varliklar/karakterler/npc_yusuf_e.glb")
	k.tool_id = "tabanca"
	k.gun_a = 0.75
	var p := _v("merdiven")
	k.position = Vector3(p.x + 1.6, 0, p.y + 1.6)
	k.yaw = PI
	k.poz()
	_nob = {"k": k, "x": p.x + 1.6, "z": p.y + 1.6, "t": 1.0}


func _savas_kare(dt: float) -> void:
	var m := _v("meydan")
	for q in _uyku.duplicate():
		if q.hp <= 0.0 or not is_instance_valid(q.node):
			_uyku.erase(q)
			_olen += 1
			continue
		if Vector2(q.x, q.z).distance_to(m) < 3.5 and not q.ch:
			q.node.queue_free()
			q.golge.queue_free()
			o.zombi_yon.liste.erase(q)
			_uyku.erase(q)
			_koy -= 1
			Ses.cal("door", 1.0)
			o.sarsinti = 0.10
			o.hud.duyur("Köye biri girdi!", "Evlere %d kişi daha girerse köy düşer." % _koy if _koy > 0 else "", 2.2)
			if _koy <= 0:
				_dagit()
				o._bayrak["pn"] = 0
				o.gorev["panematikos:u1.4"] = 0
				_sahne = true
				_konus([["YUSUF", "Evlere girdiler! Çocukları yukarı çıkardık. Böyle olmaz, yeniden toplanalım."]], func() -> void:
					_sahne = false
					_nob_sil()
					_uyut()
					_nevin_gizle()
					o.hud.duyur("Köy dayanamadı", "Dr. Nevin’le konuş, yeniden dene.", 3.4)
					o.kaydet())
				return
	_ara -= dt
	if _dalga < 1 and (_ara <= 0.0 or _uyku.size() < 4):
		_dalga = 1
		o.hud.duyur("Koğuştan yenileri çıkıyor", "Son grup. Merdiveni tut!", 2.6)
		Ses.zombi_fark()
		for i in 8:
			var p := Vector2(60.0 + randf_range(-3.0, 3.0), 44.0 + randf_range(-2.0, 2.0))
			if o.zombi_yon._bos(p.x, p.y):
				var q := _hasta(p, i, false)
				q["gec"] = randf_range(0.0, 3.0)
				_uyku.append(q)
	if not _nob.is_empty():
		_nob.t -= dt
		var en = null
		var ed := 9.0
		for z in _uyku:
			var d := Vector2(z.x - _nob.x, z.z - _nob.z).length()
			if d < ed:
				ed = d
				en = z
		if en != null:
			_nob.k.yaw = lerp_angle(_nob.k.yaw, atan2(en.x - _nob.x, en.z - _nob.z), 1.0 - exp(-dt * 8.0))
			_nob.k.poz()
			if _nob.t <= 0.0:
				_nob.t = randf_range(2.4, 3.4)
				o.zombi_yon.ates_izi(_nob.k, en.x, en.z)
				Ses.cal("shot", 0.45)
				o.zombi_yon.hasar_ver(en, 1.2, true)
	if _dalga >= 1 and _uyku.is_empty() and not _sahne:
		_sahne = true
		_konus([["YUSUF", "Durdu. Merdiven boş."], ["YUSUF", "Hepsinin adını Nevin bilir. Sabah gömeriz. Sen bizi kurtardın."]], _gece_bitti.bind(2))


func _nob_sil() -> void:
	if not _nob.is_empty():
		_nob.k.queue_free()
		_nob = {}


func _dagit() -> void:
	for q in _uyku:
		if is_instance_valid(q.node):
			q.node.queue_free()
			q.golge.queue_free()
			o.zombi_yon.liste.erase(q)
	_uyku.clear()


func _gece_bitti(k: int) -> void:
	_sahne = false
	_nob_sil()
	o._bayrak["pnSon"] = k
	o._bayrak["pn"] = 3
	o._bayrak["pn_gece"] = 1
	o.tod = 0.03
	_alev(false)
	_nevin_gizle()
	_duyur("Gece bitti", "Dr. Nevin’le konuş.", 350)


func _ot_al() -> void:
	o._bayrak["pn_ot"] = 1
	Ses.cal("cali", 0.8)
	for m in _ot:
		m.visible = false
	_duyur("Kediotu toplandı", "Dr. Nevin’e götür.", 60)


## npc.gd sorar: hikâye konuşması varsa true
func konus(n: Dictionary) -> bool:
	match str(n.id):
		"u0":
			if b() in [1, 2]:
				_konus([["YUSUF", "Sonra! Yukarı bak!"]])
				return true
		"u1":
			if _g("u1.1") == 2 and not o._bayrak.has("pnNevin"):
				_itiraf()
				return true
			if b() == 0 and _g("u1.3") == 2 and _g("u1.4") != 2:
				_gece_sor()
				return true
			if b() == 3 and _g("u1.4") == 2:
				_konus([[N_, "Hapishaneye gideceksin, biliyorum. Atlas’ı oraya götürdüler."], [N_, "Kapısında köpekler var. Aç bırakıyorlar, uyumuyorlar. Seradaki kediotunu getir, sana uyku ilacı yapayım."]], func() -> void:
					o._bayrak["pn"] = 4
					_duyur("Uyku ilacı", "Seradan kediotu topla."))
				return true
			if b() == 4:
				if not bv("ot"):
					_konus([[N_, "Sera doğuda, camlı bina. Mor çiçekli olan kediotu."]])
					return true
				var s := 4 if int(o._bayrak.get("pnSon", 1)) == 1 else 3
				_konus([[N_, "Ete bir damla yeter. Köpek yarım gün uyur, canı yanmaz."], ["SEN", "Hastalara verdiğin bu muydu?"], [N_, "Evet. Hâlâ rüya gördüklerini umuyorum."], [N_, "Köyün traktöründen bir bidon benzin de çıktı. Yolun uzun, al."]], func() -> void:
					o._bayrak["pn"] = 5
					var al: int = o.ver("uykuIlaci", s)
					if al < s:
						o.yere_birak("uykuIlaci", s - al)
					if o.ver("benzin", 1) < 1:   # yolda yakıtsız kalmasın
						o.yere_birak("benzin", 1)
					_duyur("+ %d Uyku İlacı" % s, "Hapishanenin nöbetçi köpeklerine. + 1 Benzin. Şimdi Atlas’ın kaydını dinle.", 120))
				return true
	return false


# ---------------- görev ----------------
func gorev() -> Dictionary:
	var npc := func(id: String) -> Array:
		for n in o.npc_yon.liste:
			if n.id == id:
				return [n.x, n.z]
		return [o.px, o.pz]
	var p := func(v: Vector2) -> Array: return [v.x, v.y]
	if b() == 1:
		if _giren >= GEREK:
			return {"t": "Şapelin kapısını kapat", "h": "Çoğu içeride. Kapıyı kapat, kalası vur.", "p": p.call(_v("sapel") + Vector2(-1.6, 0.6))}
		return {"t": "Çanla topla (%d/%d)" % [_giren, GEREK], "h": "Şapelin solundaki bahçe çanını çal, çömel, susunca yeniden çal.", "p": p.call(_v("ip"))}
	if b() == 2:
		return {"t": "Köyü savun (köy %d/%d)" % [_koy, KOY_CAN], "h": "Hastalar merdivenlerden iniyor. Meydana ulaştırma.", "p": p.call(_v("merdiven"))}
	if _g("u0") != 2:
		return {"t": "Panematikos: Yusuf", "h": "Köy boş görünüyor ama batıdaki evde biri var. Yusuf’la konuş.", "p": npc.call("u0")}
	if _g("u0.1") != 2:
		if _g("u0.1") == 1 and not o._bayrak.has("panematikos:pnPusu"):
			return {"t": "Köy kuyusu", "h": "Meydandaki kuyuyu haydutlar tutuyor.", "p": [62.6, 100.2]}
		if _g("u0.1") == 1 and int(o._bayrak.get("pn_deg", 0)) < 3:
			return {"t": "Yel değirmeni (%d/3)" % int(o._bayrak.get("pn_deg", 0)), "h": "Kanada dolanan sarmaşığı kes, freni boşalt. Gürültü zombi çeker.", "p": p.call(_v("deg"))}
		return {"t": "Yusuf’a haber ver" if _g("u0.1") == 1 else "Yusuf’la konuş", "h": "Kuyudan su geliyor. Yusuf’a söyle." if _g("u0.1") == 1 else "Çocukların suyu bitmiş. Yusuf’u dinle.", "p": npc.call("u0")}
	if _g("u0.2") != 2:
		return {"t": "Bahçe kapısının anahtarı", "h": "Köyün güneydoğusundaki bekçi evinde bir sandık var. Anahtarı Yusuf’a getir.", "p": npc.call("u0") if _g("u0.2") == 0 or int(o.envanter.get("sanKey", 0)) > 0 else [91.0, 117.4]}
	var np := [0, 1, 2].filter(func(k): return bv("p%d" % k)).size()
	if np < 3 and _g("u1") == 0:
		var en := 0
		var bd := INF
		for i in 3:
			var d := _w("plak", i).distance_to(Vector2(o.px, o.pz))
			if not bv("p%d" % i) and d < bd:
				bd = d
				en = i
		return {"t": "Gramofon plakları (%d/3)" % np, "h": "Kahvenin, fırının ve okulun önüne bak. Plakla sesini gizlersin. Plaksız da çıkabilirsin.", "p": p.call(_w("plak", en))}
	if _g("u1") == 0:
		return {"t": "Dr. Nevin’e ulaş", "h": "Bahçe kapısından gir. Çömel, uyuyanları uyandırma. Gramofonları kur.", "p": npc.call("u1")}
	if _g("u1") == 1:
		var c := int(o.envanter.get("ilacKutu", 0))
		return {"t": "İlaç kutuları (%d/3)" % mini(c, 3), "h": "Köydeki üç ilaç dolabını bul: kahvenin yanı, batı evleri, doğu evleri.", "p": npc.call("u1") if c >= 3 else _dolap()}
	if _g("u1.1") == 1 and not o._bayrak.has("panematikos:c1_temiz"):
		return {"t": "Yanık 3. Koğuş", "h": "Terasın doğusundaki yanık binanın kapısına git.", "p": p.call(_v("kogus"))}
	if _g("u1.2") == 1 and (int(o.envanter.get("yakit", 0)) < 2 or int(o.envanter.get("jenParca", 0)) < 1):
		return {"t": "Jeneratöre yakıt", "h": "İki yakıt lazım, köydeki tırlarda var. Parçayı Korkuteli’de Hasan Usta verdi.", "p": [57.4, 116.5]}
	if _g("u1.3") == 1 and int(o.envanter.get("hastaDosya", 0)) < 5:
		var en2 := 0
		var bd2 := INF
		for i in 5:
			var d := _w("dosya", i).distance_to(Vector2(o.px, o.pz))
			if not bv("d%d" % i) and d < bd2:
				bd2 = d
				en2 = i
		return {"t": "Hasta dosyaları (%d/5)" % int(o.envanter.get("hastaDosya", 0)), "h": "Kür terasındaki yatakların ucunda. Uyuyanların arasından çömelerek geç.", "p": p.call(_w("dosya", en2))}
	if b() == 4 and not bv("ot"):
		return {"t": "Kediotu", "h": "Bahçenin doğusundaki seradan mor çiçekli otu topla.", "p": p.call(_v("ot"))}
	return {"t": "Dr. Nevin’le konuş", "h": "Sanatoryumun kapısında seni bekliyor." if b() < 5 else "Atlas’ın kaydı onda. Dinle.", "p": npc.call("u1")}


func _dolap() -> Array:
	var en := [48.6, 95.0]
	var bd := INF
	for y in o.yagma_yon.liste if o.yagma_yon.get("liste") != null else []:
		if str(y.get("name", "")) == "İlaç Dolabı" and y.get("full", true):
			var d := Vector2(y.x - o.px, y.z - o.pz).length()
			if d < bd:
				bd = d
				en = [y.x, y.z]
	return en


func _process(dt: float) -> void:
	if o == null or o.npc_yon == null or o.lamba_yon == null:
		return
	if not _hazir:
		if get_tree().paused:
			return
		_hazir = true
		_basla()
	# müzik: en yakın çalan gramofona göre kısılır
	var yk := 99.0
	for i in 3:
		if _gr[i] > 0.0:
			yk = minf(yk, _w("gram", i).distance_to(Vector2(o.px, o.pz)))
	var hv := -60.0 if yk > 30.0 or o.ic else lerpf(-9.0, -34.0, clampf(yk / 26.0, 0.0, 1.0))
	if hv > -59.0 and not _muz.playing and _muz.stream != null:
		_muz.play()
	_muz.volume_db = move_toward(_muz.volume_db, hv, dt * 60.0)
	if _muz.playing and _muz.volume_db < -58.0:
		_muz.stop()
	if get_tree().paused:
		return
	for q in o.ix_liste:   # yazısı olmayan iş, yanındakini örtmesin
		if str(q.id).begins_with("pan_"):
			q["r"] = q.r0 if str(q.lab.call()) != "" else 0.0
	_bar.queue_redraw()
	var dg := int(o._bayrak.get("pn_deg", 0))
	_kh = move_toward(_kh, 0.9 if dg >= 3 else (0.05 if dg == 2 else 0.0), dt * 0.35)
	if _kanat != null:
		_kanat.rotate_object_local(Vector3.BACK, _kh * dt)
	if dg >= 3 and o._bayrak.has("panematikos:pnPusu") and not o._bayrak.has("panematikos:c0_temiz"):
		o._bayrak["panematikos:c0_temiz"] = 1
	if _kapali.visible and _g("u0.2") == 2:
		_kapi_yaz()
		Ses.cal("agirKapi", 0.6)
	for i in 3:
		_plak[i].visible = not bv("p%d" % i) and _g("u0.1") == 2 and not o.ic
		_gr[i] = maxf(0.0, _gr[i] - dt)
		_halka[i].visible = _gr[i] > 0.0 and not o.ic
		if _halka[i].visible:
			(_halka[i].material_override as StandardMaterial3D).albedo_color.a = 0.55 if _gr[i] > 8.0 else 0.25 + 0.3 * absf(sin(_gr[i] * 4.0))
	for m in _ot:
		m.visible = not bv("ot") and not o.ic
	if o.olu:
		if not _oldu and b() in [1, 2]:   # ölünce gece baştan
			_dagit()
			_nob_sil()
			o._bayrak["pn"] = 0
			o.gorev["panematikos:u1.4"] = 0
			_uyut()
			_nevin_gizle()
		_oldu = true
		ses = 0.0
		return
	_oldu = false
	_uyku = _uyku.filter(func(q): return b() in [1, 2] or q.hp > 0.0 and is_instance_valid(q.node))
	_ses_kare(dt)
	if o.ic or _sahne:
		return
	_zz -= dt
	if _zz <= 0.0 and b() == 0:   # uykudaki nefes
		_zz = randf_range(0.5, 1.1)
		var L := _uyku.filter(func(q): return q.uyu and Vector2(q.x - o.px, q.z - o.pz).length() < 9.0)
		if not L.is_empty():
			var q: Dictionary = L[randi() % L.size()]
			o.hud.yukselen(q.x, q.z, "z", Color("#cfe0ff"), 1.9)
	if b() in [1, 2]:
		if o.tod > 0.9 or o.tod < 0.7:
			o.tod = 0.8 if o.tod < 0.7 else 0.9
		for q in _uyku:   # hepsi aynı anda yürümez
			if float(q.get("gec", 0.0)) > 0.0:
				q.gec -= dt
				q["dur"] = 0.1
	if b() == 1:
		_can_kare(dt)
	elif b() == 2:
		_savas_kare(dt)


func _bar_ciz() -> void:
	if o == null or o.ic or o.olu:
		return
	var L: Array = []
	if bahcede():
		if gizli():
			var k := 0.0
			for i in 3:
				if _w("gram", i).distance_to(Vector2(o.px, o.pz)) < GR:
					k = maxf(k, _gr[i])
			L.append(["SESİN DUYULMUYOR", k / CALMA, Color("#ffcf6a")])
		else:
			L.append(["SES", ses, Color("#8fe06a") if ses < 0.45 else (Color("#ffc24a") if ses < 0.75 else Color("#e0583a"))])
	elif b() == 1:
		L.append(["ŞAPELDEKİLER %d/%d" % [mini(_giren, GEREK), GEREK], minf(1.0, float(_giren) / GEREK), Color("#8fe06a")])
		L.append(["ÇAN", _can / 15.0, Color("#ffcf6a")])
	elif b() == 2:
		L.append(["KÖY", float(_koy) / KOY_CAN, Color("#8fe06a") if _koy > 2 else Color("#e0583a")])
	var f: Font = o.hud.yazi_tipi(800)
	var x := roundf(_bar.size.x / 2.0) - 70.0
	var y := _bar.size.y - 172.0
	for q in L:
		_bar.draw_string_outline(f, Vector2(x + 1, y - 3), tr(q[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color("#1d120a"))
		_bar.draw_string(f, Vector2(x + 1, y - 3), tr(q[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ffe9b0"))
		_bar.draw_rect(Rect2(x, y, 116, 10), Color("#1d120a"))
		_bar.draw_rect(Rect2(x + 2, y + 2, 112, 6), Color("#4a3220"))
		_bar.draw_rect(Rect2(x + 2, y + 2, roundf(112.0 * clampf(q[1], 0.0, 1.0)), 6), q[2])
		y -= 28.0
