extends CanvasLayer
## Oyuncunun üssü: iş tahtası kurulunca insanlar gelir, yer varsa kalır, iş verilir. Her sabah ambara bir şey koyar, ambardan yerler.
## _bayrak.us = {b: bölge, sv: 1..4, g0: ilk gün, gs: son gelişin günü, bg: sonraki baskın günü, k: {kimlik: {is, ac, yr}}, bek: kapıda bekleyen, dep: ambar, log: [satır], yer: {yapı: [x,z,r]}}
## Modeller: uretim-araclari/us_model.py + kamp_model.py. Admin > Dünya > Üs
const UI := preload("res://kodlar/ui.gd")
const ESYA := preload("res://kodlar/esya.gd")
const KARAKTER := preload("res://kodlar/karakter.gd")
const GLB := ["res://varliklar/us.glb", "res://varliklar/kamp_buyume.glb"]
## seviye: [ad, gereken, kişi sınırı, ne getirir]
const SEV := {
	1: ["Barınak", {}, 2, ""],
	2: ["Sığınak", {"odun": 24, "kumas": 8, "civi": 10}, 3, "Çadır ve ambar kurulur. 3 kişi kalır, ambar büyür."],
	3: ["Nöbet Yeri", {"kalas": 12, "civi": 20, "demir": 8}, 4, "Nöbet kulesi dikilir. 4 kişi kalır, baskınlar erken görülür."],
	4: ["Köy", {"tas": 30, "demir": 14, "kontrplak": 6}, 6, "Tezgâh, ışıklar ve bayrak. 6 kişi kalır, herkes daha çok üretir."],
}
## yapı: [seviye, model, yarı en, yarı boy, duyuru]
const YAPI := {
	"ambar": [2, "usAmbar", 1.2, 0.75], "cadir1": [2, "usCadir", 1.3, 1.1], "kule": [3, "kbKule", 1.0, 0.95], "cadir2": [3, "usCadir", 1.3, 1.1],
	"tezgah": [4, "kbKundura", 0.8, 0.35], "bayrak": [4, "usBayrak", 0.35, 0.3], "cadir3": [4, "usCadir", 1.3, 1.1],
}
## iş: [ad, ikon, ne yapar, elindeki]
const IS := {
	"tarla": ["Çiftçi", "sebze", "Sebze ve tohum. Bostanın varsa daha çok.", "tasKazma"],
	"odun": ["Oduncu", "odun", "Odun ve dal.", "demirBalta"],
	"av": ["Avcı", "etCig", "Et ve deri. Gündüz avda olur.", "zipkinAtici"],
	"topla": ["Toplayıcı", "civi", "Şehirden ne bulursa. Bazen yaralı döner.", "levye"],
	"usta": ["Usta", "kalas", "Kalas ve çivi yapar, çitleri onarır.", "cekic"],
	"asci": ["Aşçı", "pPilav", "Yemek yarı yarıya yeter. Sana da sıcak yemek verir.", ""],
	"nobet": ["Nöbetçi", "mermi", "Baskında ambarı korur, geceyi tutar.", "tabanca"],
	"dinlen": ["Dinlenir", "cay", "Bir şey yapmaz, yarısı iyileşir.", ""],
}
const SIRA := ["tarla", "odun", "av", "topla", "usta", "asci", "nobet", "dinlen"]
## kimlik: [ad, cinsiyet, model, iyi olduğu iş, gelme şartı: [tahtadan sonraki gün, üs seviyesi], geliş konuşması, sözler]
const KISI := {
	"us_kadir": ["KADİR", "m", "cif", "tarla", [0, 1], ["Tahtanı uzaktan gördüm. Üstünde kâğıt olan bir yer, dedim, orada düzen vardır.", "Sarıkaya’da on dönüm tarlam vardı. Yaktılar. Toprağı bilirim, yer istemem, bir köşe yeter."],
		["Toprak küsmez. İnsan küser, toprak küsmez.", "Bu yıl kış geç gelecek. Karıncalardan belli.", "Domatesin kokusunu unutmuştum. Bu sabah hatırladım."]],
	"us_feride": ["FERİDE", "f", "isz", "topla", [2, 1], ["Üç gündür seni izliyorum. Kötü biri olsan çoktan anlardım.", "Hızlıyımdır, sessizimdir, kilit de açarım. Eskiden kargo dağıtırdım. Hâlâ dağıtıyorum sayılır."],
		["Dün bir apartmanda hâlâ çalan bir saat buldum. Kurmuşlar, gitmişler.", "Kapı çalmayı bıraktım. Yanlış şeyler açıyor.", "Bir çift bot buldum. İkisi de sol."]],
	"us_haluk": ["HALUK", "m", "ask", "nobet", [5, 2], ["Dur, ateş etme! Silahım omzumda, elim boş.", "Karantina hattındaydım. Emir gelince kaçanlardanım. Kimseyi vurmadım. Burada bir işe yarayayım."],
		["Gece ikiyle dört arası en kötüsü. O zaman ben uyanığım.", "Hattaki telsiz sustuğunda anladım. Kimse dönmeyecekti.", "Kapıyı arkandan kapat. Alışkanlık olsun."]],
	"us_sultan": ["SULTAN", "f", "cif", "asci", [8, 2], ["Dumanınızı takip ettim. İçinde yanık pilav kokusu vardı. İçim elvermedi.", "Düğünlerde üç yüz kişiye yemek yaptım ben. Size de yaparım."],
		["Tuz var mı? Tuz varsa her şey olur.", "Aç adam kavga eder. Doyur, sussun.", "Rahmetli, çorbamı üfleyerek içerdi. Hep sıcak severdi."]],
	"us_ismail": ["İSMAİL USTA", "m", "ins", "usta", [11, 3], ["Bu kuleyi kim çaktıysa çivileri ters vurmuş. Devrilmeden geleyim dedim.", "Kırk yıl kalıpçılık yaptım. Çekicim duruyor, evim durmuyor."],
		["Çivi çakmak iki vuruştur. Üçüncüsü sinirdendir.", "Bana düz bir tahta ver, sana ev vereyim.", "Bu köy olur. Temeli sağlam."]],
	"us_defne": ["DEFNE", "f", "itf", "odun", [14, 3], ["Belediyede Yıldız’la çalışıyordum. “Işık yakan birileri var,” dedi, sizi gösterdi.", "Baltam yanımda. Kapı kırarım, ağaç keserim, ikisi de aynı iş."],
		["Alarm çalmayınca uyuyamıyorum. Garip, değil mi?", "Üçüncü kattan bir kedi indirmiştim. Beni tırmaladı. Yine indiririm.", "Yangın bir kere geçtiği yerden bir daha geçmez. Zombi geçiyor."]],
}
const YENIR := ["sebze", "mantar", "pHamsi", "hamsi", "istavrit", "pBalik", "balik", "etCig", "etPis", "etKuru", "yumurta", "ekmek", "peynir", "pirinc", "makarna", "konserve", "pMakarna", "pPilav"]
var o: Node3D
var p: PanelContainer
var ic: VBoxContainer
var _hazir := false
var _kis := {}          # kimlik -> npc kaydı
var _kurulu := {}       # yapı -> düğüm
var _isik: ShaderMaterial
var _t := 0.0
var _sec := ""          # işi seçilen kişi
var _bs := {}           # süren baskın {dalga, bekle, n}
var _ses_t := 0.0


func kur(oyun: Node3D) -> void:
	o = oyun
	layer = 12
	process_mode = Node.PROCESS_MODE_ALWAYS
	Modeller.glb_ekle(GLB[0])      # iş tahtası kayıttaki yapılardan önce hazır olmalı


func d() -> Dictionary:
	return o._bayrak.get("us", {})


func var_mi() -> bool:
	return not d().is_empty()


func burada() -> bool:
	return var_mi() and str(d().b) == o.bolge and o.insa_yon.ev() != null


func sinir() -> int:
	return int(SEV[int(d().sv)][2])


func merkez() -> Vector2:
	var e = o.insa_yon.ev()
	return Vector2(e.x, e.z) if e != null else Vector2.INF


func yaz(s: String) -> void:
	var l: Array = d().log
	l.push_front([o.gun, s])
	while l.size() > 7:
		l.pop_back()


# ------------------------------------------------------------ dünya
func kare(dt: float) -> void:
	if o.bolge in ["ogretici", "inis"] or not var_mi():
		return
	if not _hazir:
		_hazir = true
		if burada():
			_dunya(false)
	if not burada() or _kis.is_empty() and _kurulu.is_empty() and d().get("bek", "") == "":
		return
	_t += dt
	var m := merkez()
	if o.ic or m.distance_to(Vector2(o.px, o.pz)) > 45.0:
		return
	if fmod(_t, 0.5) < dt:
		_gunduz()
	_calis(dt)
	_baskin_kare(dt, m)
	if _isik != null:
		_isik.set_shader_parameter("emit", (0.15 + 0.85 * o._gece()) * (0.93 + 0.07 * sin(_t * 5.0)))


## Üssün yapılarını ve insanlarını yerleştirir
func _dunya(yavas: bool) -> void:
	for g in GLB:
		if ResourceLoader.exists(g):
			Modeller.glb_ekle(g)
	for k in YAPI:
		if int(d().sv) >= int(YAPI[k][0]) and not _kurulu.has(k):
			_yapi(k, yavas)
	for id in d().k:
		_kisi_koy(id)
	if str(d().get("bek", "")) != "":
		_kisi_koy(d().bek)


## Evin çevresinde boş yer: kapının önünü ve yolu kapatmaz
func _bos_yer(hx: float, hz: float, r0 := 3.2, r1 := 11.0) -> Vector2:
	var e = o.insa_yon.ev()
	var on := Vector2(sin(e.r), cos(e.r))
	var m := Vector2(e.x, e.z)
	var r := r0
	while r < r1:
		var n := int(r * 5.0)
		var a0 := randf() * TAU
		for i in n:
			var y := m + Vector2.from_angle(a0 + TAU * i / n) * r
			var ileri := (y - m).dot(on)
			if ileri > 0.0 and absf((y - m).dot(Vector2(on.y, -on.x))) < 1.4 + hx and ileri < 7.0:
				continue
			if y.distance_to(Vector2(o.px, o.pz)) < maxf(hx, hz) + 0.8 or o.suda_mi(y.x, y.y):
				continue
			var ok := true
			for j in range(floori((y.y - hz) * 2.0), ceili((y.y + hz) * 2.0)):
				for q in range(floori((y.x - hx) * 2.0), ceili((y.x + hx) * 2.0)):
					var h := Vector2i(q, j)
					if q < 4 or j < 4 or q >= o.R2 - 4 or j >= o.R2 - 4 or o.insa_yon.hucre_dolu(h) or o.insa_yon.yapi_var(h) or o.suda_mi((q + 0.5) / 2.0, (j + 0.5) / 2.0):
						ok = false
						break
				if not ok:
					break
			if ok:
				return y
		r += 0.7
	return Vector2.INF


func _yapi(k: String, yavas: bool) -> void:
	var Y: Array = YAPI[k]
	if not d().yer.has(k):
		var y := _bos_yer(Y[2], Y[3])
		if y == Vector2.INF:
			return
		d().yer[k] = [y.x, y.y]
	var v: Array = d().yer[k]
	var t := Transform3D(Basis(), Vector3(v[0], 0.0, v[1]))
	var mi: MeshInstance3D = o._tek(Y[1], t, Color(0.95, 0.94, 0.9), 0.0, true)
	if mi == null:
		return
	_kurulu[k] = mi
	Modeller.golge_ek(mi, Y[1])
	o.bitki_temizle(v[0], v[1], 0.0, Y[2], Y[3])
	_engel(v[0], v[1], Y[2] - 0.1, Y[3] - 0.1, 1)
	if yavas:
		var h: float = mi.mesh.get_aabb().end.y
		mi.position.y = -h
		var tw := create_tween()
		tw.tween_interval(0.25 * _kurulu.size())
		tw.tween_property(mi, "position:y", 0.0, 1.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _engel(x: float, z: float, hx: float, hz: float, v: int) -> void:
	for j in range(floori((z - hz) * 2.0), ceili((z + hz) * 2.0)):
		for i in range(floori((x - hx) * 2.0), ceili((x + hx) * 2.0)):
			if i >= 0 and j >= 0 and i < o.R2 and j < o.R2:
				o.engel[j * o.R2 + i] = v


func _kisi_koy(id: String) -> void:
	if _kis.has(id) or not KISI.has(id):
		return
	var K: Array = KISI[id]
	var e = o.insa_yon.ev()
	var yer := Vector2.INF
	for i in 80:
		var a := randf() * TAU
		var q := Vector2(e.x, e.z) + Vector2.from_angle(a) * randf_range(3.0, 7.0 if i < 50 else 11.0)
		if o.bos_mu(q.x, q.y, 0.35) and not o.suda_mi(q.x, q.y) and not o.npc_yon.liste.any(func(n): return Vector2(n.x, n.z).distance_to(q) < 1.2):
			yer = q
			break
	if yer == Vector2.INF:
		yer = Vector2(e.x + sin(e.r) * 3.0, e.z + cos(e.r) * 3.0)
	var k := KARAKTER.new()
	o.add_child(k)
	k.kur(K[1], K[2], false, true)
	var gl := MeshInstance3D.new()
	gl.mesh = Modeller._meshler_ham.get("shadow")
	gl.material_override = o._golge_mat(0.35)
	o.add_child(gl)
	k.position = Vector3(yer.x, 0, yer.y)
	k.yaw = atan2(e.x - yer.x, e.z - yer.y) + PI
	k.poz()
	gl.position = k.position
	var n := {"id": id, "ad": K[0], "x": yer.x, "z": yer.y, "yaw": k.yaw, "node": k, "golge": gl, "ln": [], "gorlar": [], "soz": K[6], "us": true,
		"yuz": KARAKTER.meslek_dosya(K[2]) + ("_k" if K[1] == "f" else "_e")}
	o.npc_yon.liste.append(n)
	_kis[id] = n
	_eli(id)


func _kisi_al(id: String) -> void:
	var n = _kis.get(id)
	if n == null:
		return
	o.npc_yon.liste.erase(n)
	n.node.queue_free()
	n.golge.queue_free()
	_kis.erase(id)


func _isi(id: String) -> String:
	return str(d().k[id]["is"]) if d().k.has(id) else ""


func _eli(id: String) -> void:
	if _kis.has(id) and not _kis[id].has("sv"):
		var i := _isi(id)
		_kis[id].node.tool_id = str(IS[i][3]) if IS.has(i) else ""


## Avcı ve toplayıcı gündüz dışarıda
func _gunduz() -> void:
	var gz: bool = o.tod > 0.1 and o.tod < 0.58
	for id in _kis:
		var n: Dictionary = _kis[id]
		var git: bool = gz and _isi(id) in ["av", "topla"] and not d().k[id].has("yr")
		if git and n.node.visible and Vector2(n.x - o.px, n.z - o.pz).length() > 3.0:
			n["evy"] = Vector2(n.x, n.z)
			n.node.visible = false
			n.golge.visible = false
			n.x = -60.0
		elif not git and not n.node.visible:
			var y: Vector2 = n.get("evy", merkez() + Vector2(0, 4))
			n.x = y.x
			n.z = y.y
			n.node.position = Vector3(y.x, 0, y.y)
			n.golge.position = n.node.position
			n.node.visible = true
			n.golge.visible = true
			n.erase("gl")


## Oduncu ve usta boş durduğunda elindekiyle çalışır
func _calis(dt: float) -> void:
	_ses_t -= dt
	if o._gece() > 0.45:
		return
	for id in _kis:
		var n: Dictionary = _kis[id]
		if not _isi(id) in ["odun", "usta", "tarla"] or not n.node.visible or n.has("sv") or d().k[id].has("yr"):
			continue
		var g: Dictionary = n.get("gl", {})
		var bos: bool = not g.is_empty() and g.h == null and float(g.is) <= 0.0 and not g.get("otur", false) and Vector2(n.x - o.px, n.z - o.pz).length() > 2.8
		if not bos:
			if n.has("vu"):
				n.erase("vu")
				n.node.vt = -1.0
			continue
		var once := float(n.get("vu", 0.0))
		var u := once + dt / 1.25
		if once < 0.42 and u >= 0.42 and _ses_t <= 0.0:
			_ses_t = 0.4
			Ses.cal("chop" if _isi(id) == "odun" else "place", 0.16 * clampf(1.2 - Vector2(n.x - o.px, n.z - o.pz).length() / 14.0, 0.0, 1.0))
		n["vu"] = fmod(u, 1.0)
		n.node.vt = clampf(float(n.vu) / 0.7, 0.0, 1.0) if n.vu < 0.7 else -1.0
		n.node.vtip = "ust"
		n.node.yaw = float(n.yaw)
		n.node.poz()


# ------------------------------------------------------------ iş tahtası
func ac() -> void:
	if o.insa_yon.ev() == null:
		o.ipucu("Önce yanına bir baraka kur. Tahta eve bağlanır.")
		return
	if not var_mi():
		o._bayrak["us"] = {"b": o.bolge, "sv": 1, "g0": o.gun, "gs": -9, "bg": o.gun + 5, "k": {}, "bek": "", "dep": {}, "log": [], "yer": {}}
		_hazir = true
		yaz("İş tahtası asıldı. Burası artık bir üs.")
		_gelen_bak()
	elif str(d().b) != o.bolge:
		o.get_tree().paused = true
		o.npc_yon.dlg.soyle("İŞ TAHTASI", "Üssün başka bir yerde. Buraya taşınsın mı? Herkes ve ambar buraya gelir.", [["Taşı", func() -> void:
			d().b = o.bolge
			d().yer = {}
			yaz("Üs buraya taşındı.")
			_hazir = true
			_dunya(true)
			o.get_tree().paused = false
			o.kaydet()], ["Kalsın", func() -> void: o.get_tree().paused = false]], func() -> void: o.get_tree().paused = false)
		return
	_panel()
	o.get_tree().paused = true
	p.visible = true
	Ses.cal("paper", 0.8)
	_ciz()


func kapat() -> void:
	p.visible = false
	_sec = ""
	o.get_tree().paused = false
	o.kaydet()


func _panel() -> void:
	if p != null:
		return
	p = UI.tahta_panel()
	var f := func() -> void:
		p.anchor_left = 0.5 if Oturum.yatay else 0.0
		p.anchor_right = 0.5 if Oturum.yatay else 1.0
		p.offset_left = 8 if not Oturum.yatay else -250
		p.offset_right = -8 if not Oturum.yatay else 250
		p.offset_top = 84 if not Oturum.yatay else 8
		p.offset_bottom = 800 if not Oturum.yatay else 380
	Oturum.dondukce(p, f)
	p.visible = false
	add_child(p)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	p.add_child(vb)
	var b := UI.etiket("Üssün", 22, UI.AH_YAZI, 900)
	b.name = "bas"
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(b)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	ic = VBoxContainer.new()
	ic.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ic.add_theme_constant_override("separation", 6)
	sc.add_child(ic)
	var kp := UI.tahta_dugme("Kapat", true)
	kp.pressed.connect(kapat)
	vb.add_child(kp)


func _baslik(t: String) -> void:
	ic.add_child(UI.etiket(t, 14, Color("#f0b04a"), 800))


func _aciklama(t: String, renk := Color("#c9bfa6")) -> void:
	var e := UI.etiket(t, 12, renk, 600)
	e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ic.add_child(e)


func erzak() -> int:
	var n := 0
	for k in d().dep:
		if k in YENIR:
			n += int(d().dep[k])
	return n


func _gunluk_yemek() -> int:
	var n: int = d().k.size()
	return ceili(n * (0.34 if o.ug_yon.bitti("us_sultan") and _isi("us_sultan") == "asci" else 0.5)) if d().k.keys().any(func(id): return _isi(id) == "asci") else n


func dolu() -> int:
	var n := 0
	for k in d().dep:
		n += int(d().dep[k])
	return n


func kap() -> int:
	return 40 if int(d().sv) < 2 else 60 + 40 * (int(d().sv) - 1)


func _ciz() -> void:
	for c in ic.get_children():
		ic.remove_child(c)
		c.queue_free()
	var D := d()
	var sv := int(D.sv)
	(p.find_child("bas", true, false) as Label).text = tr(str(SEV[sv][0])) + " · " + tr("%d/%d kişi") % [D.k.size(), sinir()]
	if str(D.get("bek", "")) != "":
		_aciklama("%s dışarıda bekliyor. Yanına git, konuş." % UI.ad_duz(KISI[D.bek][0]), Color("#9ad05a"))
	_baslik("İnsanlar")
	if D.k.is_empty():
		_aciklama("Henüz kimse yok. Ateş yak, üssü büyüt. Görenler gelir.")
	for id in D.k:
		_kisi_satiri(id)
	# ambar
	_baslik("Ambar (%d/%d)" % [dolu(), kap()])
	var y := _gunluk_yemek()
	if y > 0:
		var g := erzak() / y
		_aciklama("Günde %d yemek gidiyor. Ambardaki %d gün yeter." % [y, g], Color("#e08a5a") if g < 2 else Color("#c9bfa6"))
	for k in D.dep.keys():
		var kk: String = k
		var st := UI.esya_satiri(ESYA.ikon(kk), "%s  ×%d" % [str(ESYA.ESYA.get(kk, [kk])[0]), D.dep[kk]], 14)
		var b := UI.kucuk("Al", 34, 13, true)
		b.custom_minimum_size.x = 60
		b.pressed.connect(func() -> void: _al(kk))
		st[1].add_child(b)
		ic.add_child(st[0])
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	ic.add_child(h)
	var b1 := UI.kucuk("Yiyecek dışında hepsini al", 40, 13)
	b1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b1.disabled = not D.dep.keys().any(func(q): return not q in YENIR)
	b1.pressed.connect(func() -> void:
		for k in D.dep.keys():
			if not k in YENIR:
				_al(k, false)
		_ciz())
	h.add_child(b1)
	var b2 := UI.kucuk("Yiyecek bırak", 40, 13, true)
	b2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b2.disabled = not o.envanter.keys().any(func(q): return q in YENIR)
	b2.pressed.connect(_yemek_birak)
	h.add_child(b2)
	# büyütme
	if SEV.has(sv + 1):
		var S: Array = SEV[sv + 1]
		_baslik("Büyüt: %s" % str(S[0]))
		_aciklama(S[3])
		var hs := HFlowContainer.new()
		hs.add_theme_constant_override("h_separation", 10)
		for k in S[1]:
			var kt := HBoxContainer.new()
			var tr_ := TextureRect.new()
			tr_.texture = ESYA.ikon(k)
			tr_.custom_minimum_size = Vector2(26, 26)
			tr_.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr_.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			kt.add_child(tr_)
			var elde := int(o.envanter.get(k, 0))
			kt.add_child(UI.etiket("%s %d/%d" % [tr(str(ESYA.ESYA[k][0])), elde, S[1][k]], 12, Color("#9ad05a") if elde >= int(S[1][k]) else Color("#e08a5a"), 800))
			hs.add_child(kt)
		ic.add_child(hs)
		var bb := UI.dugme("Büyüt", true, 42, 15)
		bb.disabled = not o.insa_yon.var_mi(S[1])
		bb.pressed.connect(buyut)
		ic.add_child(bb)
	# defter
	if not D.log.is_empty():
		_baslik("Defter")
		for l in D.log:
			_aciklama(tr("%d. gün:") % int(l[0]) + " " + tr(str(l[1])))


func _kisi_satiri(id: String) -> void:
	var K: Array = KISI[id]
	var v: Dictionary = d().k[id]
	var yaz_ := UI.ad_duz(K[0]) + "\n" + (tr("Yaralı") if v.has("yr") else (tr("Aç") if int(v.ac) > 0 else tr("İyi olduğu iş: %s") % tr(str(IS[K[3]][0]))))
	var st := UI.esya_satiri(ESYA.ikon(str(IS[_isi(id)][1])), yaz_, 13)
	var b := UI.kucuk(tr(str(IS[_isi(id)][0])) + (" ▴" if _sec == id else " ▾"), 38, 13, true)
	b.custom_minimum_size.x = 112
	b.pressed.connect(func() -> void:
		_sec = "" if _sec == id else id
		_ciz())
	st[1].add_child(b)
	ic.add_child(st[0])
	if o.ug_yon.ister(id):
		_aciklama("Seninle konuşmak istiyor.", Color("#ffd94d"))
	if v.has("yr") and int(o.envanter.get("bandaj", 0)) > 0:
		var bn := UI.kucuk("Yarasını sar (1 bandaj)", 36, 13, true)
		bn.pressed.connect(func() -> void:
			o.envanter.bandaj = int(o.envanter.bandaj) - 1
			if o.envanter.bandaj <= 0:
				o.envanter.erase("bandaj")
			v.erase("yr")
			Ses.cal("sargi", 0.8)
			_ciz())
		ic.add_child(bn)
	if _sec != id:
		return
	var g := GridContainer.new()
	g.columns = 2 if not Oturum.yatay else 4
	g.add_theme_constant_override("h_separation", 5)
	g.add_theme_constant_override("v_separation", 5)
	for i in SIRA:
		var ii: String = i
		var c := UI.kucuk(tr(str(IS[i][0])) + (" ★" if i == K[3] else ""), 38, 13, i == _isi(id))
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.icon = ESYA.ikon(str(IS[i][1]))
		c.expand_icon = true
		c.pressed.connect(func() -> void:
			v["is"] = ii
			_eli(id)
			_sec = ""
			Ses.cal("tik", 0.5)
			_ciz())
		g.add_child(c)
	ic.add_child(g)
	_aciklama(str(IS[_isi(id)][2]))


func _al(k: String, ciz := true) -> void:
	var n := int(d().dep.get(k, 0))
	var a: int = o.ver(k, n, o.px, o.pz)
	if n - a <= 0:
		d().dep.erase(k)
	else:
		d().dep[k] = n - a
	if ciz:
		_ciz()


func _yemek_birak() -> void:
	## Çantada kendine 3 yiyecek kalsın
	var kalan := 3
	var L: Array = o.envanter.keys().filter(func(q): return q in YENIR)
	L.sort_custom(func(a, b): return YENIR.find(a) > YENIR.find(b))
	for k in L:
		var n := int(o.envanter[k])
		var tut := mini(kalan, n)
		kalan -= tut
		var ver_: int = mini(n - tut, kap() - dolu())
		if ver_ <= 0:
			continue
		d().dep[k] = int(d().dep.get(k, 0)) + ver_
		o.envanter[k] = n - ver_
		if o.envanter[k] <= 0:
			o.envanter.erase(k)
	Ses.cal("place", 0.7)
	_ciz()


func buyut(bedava := false) -> void:
	var sv := int(d().sv) + 1
	if not SEV.has(sv):
		return
	var S: Array = SEV[sv]
	if not bedava:
		if not o.insa_yon.var_mi(S[1]):
			return
		for k in S[1]:
			o.envanter[k] = int(o.envanter[k]) - int(S[1][k])
			if o.envanter[k] <= 0:
				o.envanter.erase(k)
	d().sv = sv
	yaz("Üs büyüdü: %s." % S[0])
	if p != null and p.visible:
		kapat()
	_dunya(true)
	Ses.cal("gorevTamam", 0.9)
	o.xp_ekle(20)
	o.hud.duyur(str(S[0]), "Üssün büyüdü. Artık %d kişi kalabilir." % int(S[2]), 3.4)
	Oturum.titre(30, 0.4)


## Admin: oyuncunun yanına hazır üs
func hazir_kur() -> String:
	if burada():
		return "Üs zaten burada."
	var I = o.insa_yon
	if I.ev() == null:
		var y := _ara("home", Vector2(o.px, o.pz), 3.0, 14.0)
		if y == Vector2.INF:
			return "Burada yer yok, açık bir alana git."
		I.yerlestir("home", y.x, y.y, 0.0, 0)
	var e = I.ev()
	if not I.yapilar.any(func(q): return q.k == "istahta"):
		var t := _ara("istahta", Vector2(e.x, e.z), 2.6, 8.5)
		if t == Vector2.INF:
			return "Tahtaya yer yok."
		I.yerlestir("istahta", t.x, t.y, 0.0)
	if not var_mi():
		o._bayrak["us"] = {"b": o.bolge, "sv": 1, "g0": o.gun, "gs": -9, "bg": o.gun + 5, "k": {}, "bek": "", "dep": {}, "log": [], "yer": {}}
	_hazir = true
	_gelen_bak()
	return "Üs hazır. Tahtaya git."


func _ara(k: String, m: Vector2, r0: float, r1: float) -> Vector2:
	var r := r0
	while r < r1:
		for i in 24:
			var q := m + Vector2.from_angle(TAU * i / 24.0) * r
			if o.insa_yon._uygun(k, q.x, q.y, 0.0):
				return q
		r += 0.8
	return Vector2.INF


## Ev yıkıldı: çevresindekiler sökülür, insanlar yeni evi bekler
func ev_yikildi() -> void:
	if not var_mi() or str(d().b) != o.bolge:
		return
	for k in _kurulu:
		var v: Array = d().yer[k]
		_engel(v[0], v[1], YAPI[k][2] - 0.1, YAPI[k][3] - 0.1, 0)
		_kurulu[k].queue_free()
	_kurulu = {}
	d().yer = {}
	for id in _kis.keys():
		_kisi_al(id)
	_hazir = false


func ev_kuruldu() -> void:
	if burada():
		_hazir = true
		_dunya(true)


# ------------------------------------------------------------ insanlar
func _gelen_bak() -> void:
	var D := d()
	if str(D.get("bek", "")) != "" or o.gun - int(D.gs) < 1:
		return
	for id in KISI:
		if D.k.has(id) or D.get("ret", {}).get(id, -9) > o.gun - 3:
			continue
		var s: Array = KISI[id][4]
		if o.gun - int(D.g0) >= int(s[0]) and int(D.sv) >= int(s[1]):
			D["bek"] = id
			D.gs = o.gun
			if burada():
				_kisi_koy(id)
				if not o.ic:
					o.hud.duyur("Üssüne biri geldi", "Dışarıda bekliyor. Yanına git, konuş.", 3.2)
			return


func konus(n: Dictionary) -> bool:
	if not n.get("us", false):
		return false
	var K: Array = KISI[n.id]
	var dlg = o.npc_yon.dlg
	var son := func() -> void: o.get_tree().paused = false
	if str(d().get("bek", "")) == n.id:
		var L: Array = []
		for t in K[5].slice(0, -1):
			L.append([K[0], t])
		dlg.dizi(L, func() -> void:
			if d().k.size() >= sinir():
				dlg.soyle(K[0], str(K[5][-1]), [["Yer yok, üssü büyütünce seslenirim", func() -> void:
					son.call()
					o.ipucu("İş tahtasından üssü büyüt, yer açılsın.")]], son)
				return
			dlg.soyle(K[0], str(K[5][-1]), [["Kal. Hoş geldin.", func() -> void:
				son.call()
				kabul(n.id)], ["Burada yer yok", func() -> void:
				son.call()
				d()["bek"] = ""
				if not d().has("ret"):
					d()["ret"] = {}
				d().ret[n.id] = o.gun
				_kisi_al(n.id)]], son))
		return true
	if o.ug_yon.konus(n):
		return true
	var v: Dictionary = d().k.get(n.id, {})
	var sec: Array = [["İşini değiştir", func() -> void:
		son.call()
		_sec = n.id
		ac()], ["Kolay gelsin", son]]
	if _isi(n.id) == "asci" and o.aclik < 80.0 and int(o._bayrak.get("usAs", -1)) != o.gun and erzak() > 0:
		dlg.soyle(K[0], "Otur, bir tabak koyayım. Soğutma.", [["Eline sağlık", func() -> void:
			o._bayrak["usAs"] = o.gun
			o.aclik = minf(100.0, o.aclik + 50.0)
			o.su = minf(100.0, o.su + 20.0)
			Ses.cal("eat", 0.8)
			o.hud.yukselen(o.px, o.pz, "TOK", Color("#8fe06a"), 2.3)
			son.call()], ["Sağ ol, tokum", son]], son)
		return true
	var s: String = K[6][randi() % K[6].size()]
	if v.has("yr"):
		s = "Kolum açık, tutamıyorum bir şey. Bir bandaj olsa yarına toparlarım."
	elif int(v.get("ac", 0)) > 0:
		s = "Ambar boş. Aç karnına iş yürümüyor."
	dlg.soyle(K[0], s, sec, son)
	return true


func kabul(id: String) -> void:
	d()["bek"] = ""
	d().k[id] = {"is": KISI[id][3], "ac": 0, "g": o.gun}
	_eli(id)
	yaz("%s geldi." % UI.ad_duz(KISI[id][0]))
	o.xp_ekle(10)
	Ses.cal("gorevYeni", 0.9)
	o.hud.duyur("%s kaldı" % UI.ad_duz(KISI[id][0]), "İşi: %s. İş tahtasından değiştirebilirsin." % IS[KISI[id][3]][0], 3.4)
	o.kaydet()


# ------------------------------------------------------------ gün
func _koy(k: String, n: int, g: Dictionary) -> void:
	n = mini(n, kap() - dolu())
	if n <= 0:
		return
	d().dep[k] = int(d().dep.get(k, 0)) + n
	g[k] = int(g.get(k, 0)) + n


func gunluk() -> void:
	if not var_mi():
		return
	var D := d()
	var L: Array = D.k.keys()
	var g := {}
	# yemek
	var y := _gunluk_yemek()
	var yenen := 0
	for k in YENIR:
		while yenen < y and int(D.dep.get(k, 0)) > 0:
			yenen += 1
			D.dep[k] = int(D.dep[k]) - 1
			if D.dep[k] <= 0:
				D.dep.erase(k)
	var tok: bool = yenen >= y
	for id in L:
		var v: Dictionary = D.k[id]
		v.ac = 0 if tok else mini(3, int(v.ac) + 1)
	if not tok and not L.is_empty():
		yaz("Ambarda yemek yetmedi, yarım gün çalışıldı.")
	# iş
	for id in L:
		var v: Dictionary = D.k[id]
		var i: String = v["is"]
		if v.has("yr"):
			v.yr = int(v.yr) - (2 if i == "dinlen" else 1)
			if v.yr <= 0:
				v.erase("yr")
				yaz("%s iyileşti." % UI.ad_duz(KISI[id][0]))
			continue
		var kat := (1.5 if i == KISI[id][3] else 1.0) * (1.4 if o.ug_yon.bitti(id) else 1.0) * (1.25 if int(D.sv) >= 4 else 1.0) * (1.0 if tok else (0.5 if int(v.ac) < 3 else 0.25))
		var u := func(a: float, b: float) -> int: return roundi(randf_range(a, b) * kat)
		match i:
			"tarla":
				var bst: bool = str(D.b) == o.bolge and o.insa_yon.yapilar.any(func(q): return q.k == "garden")
				_koy("sebze", u.call(1.6, 2.6) + (1 if bst else 0), g)
				if randf() < 0.4:
					_koy("tohum", 1, g)
			"odun":
				_koy("odun", u.call(3.0, 5.0), g)
				_koy("dal", u.call(1.0, 2.0), g)
			"av":
				_koy("etCig", u.call(0.8, 2.0), g)
				if randf() < 0.5:
					_koy("deri", 1, g)
			"topla":
				for q in maxi(1, u.call(1.6, 2.6)):
					var k: String = ["civi", "civi", "kumas", "demir", "bosKonserve", "bandaj", "pil", "tas", "konserve", "ip"].pick_random()
					_koy(k, randi_range(2, 4) if k == "civi" else 1, g)
				if randf() < 0.08 and not (id == "us_feride" and o.ug_yon.bitti(id)):
					v["yr"] = 2
					yaz("%s yaralı döndü." % UI.ad_duz(KISI[id][0]))
			"usta":
				_koy("kalas", u.call(0.8, 1.6), g)
				_koy("civi", u.call(1.0, 3.0), g)
				_onar()
	if not g.is_empty():
		var s := []
		for k in g:
			s.append("%d %s" % [g[k], tr(str(ESYA.ESYA.get(k, [k])[0])).to_lower()])
		yaz(tr("Ambara girdi:") + " " + ", ".join(s) + ".")
	# baskın olmadıysa uzakta olur biter
	if _bs.is_empty() and int(D.sv) >= 2 and o.gun > int(D.bg) and not L.is_empty():
		_uzak_baskin()
	_gelen_bak()


func _onar() -> void:
	if str(d().b) != o.bolge:
		return
	for y in o.insa_yon.yapilar:
		if y.dep.has("hp"):
			y.dep.erase("hp")
			y.node.scale.y = 1.0


func _nobetci() -> int:
	return d().k.keys().filter(func(id): return _isi(id) == "nobet" and not d().k[id].has("yr")).size() + (1 if o.ug_yon.bitti("us_haluk") and _isi("us_haluk") == "nobet" else 0)


func _uzak_baskin() -> void:
	var D := d()
	D.bg = o.gun + randi_range(3, 5)
	var guc: float = _nobetci() * 3.0 + int(D.sv) + D.k.size() * 0.5
	if randf_range(1.0, 5.0 + o.gun / 8.0) <= guc:
		yaz("Gece zombiler geldi. Kimseye bir şey olmadı.")
		return
	for k in D.dep.keys():
		D.dep[k] = int(ceilf(int(D.dep[k]) * 0.7))
	var id: String = D.k.keys().pick_random()
	D.k[id]["yr"] = 2
	yaz("Gece baskın oldu. Ambarın bir kısmı dağıldı, %s yaralandı." % UI.ad_duz(KISI[id][0]))
	o.ipucu("Üssün gece saldırıya uğramış. İş tahtasına bak.")


# ------------------------------------------------------------ oyuncu üsteyken baskın
func baskin(zorla := false) -> bool:
	if not burada() or not _bs.is_empty() or (not zorla and (int(d().sv) < 2 or o.gun < int(d().bg) or d().k.is_empty())):
		return false
	d().bg = o.gun + randi_range(3, 5)
	_bs = {"dalga": 0, "bekle": 4.0 if int(d().sv) < 3 else 9.0, "a": randf() * TAU, "l": []}
	var a := Vector2.from_angle(_bs.a)
	var yon: String = ("Doğudan" if a.x > 0.0 else "Batıdan") if absf(a.x) > absf(a.y) else ("Güneyden" if a.y > 0.0 else "Kuzeyden")
	Ses.cal("kuleCani" if int(d().sv) >= 3 else "urperti", 0.9)
	o.hud.duyur("Üsse geliyorlar", tr(yon) + tr(" bir kalabalık. Kule erken gördü." if int(d().sv) >= 3 else " sesler var, hazırlan."), 3.4)
	return true


func _baskin_kare(dt: float, m: Vector2) -> void:
	if _bs.is_empty():
		if o._gece() > 0.8 and not o.kilit and m.distance_to(Vector2(o.px, o.pz)) < 24.0 and fmod(_t, 2.0) < dt:
			baskin()
		return
	_bs.l = _bs.l.filter(func(q): return o.zombi_yon.liste.has(q))
	_bs["sure"] = float(_bs.get("sure", 0.0)) + dt
	if fmod(_bs.sure, 6.0) < dt:      # yolu kapananı ulaşabileceği bir yere al
		o.zombi_yon._yol_iste = true
		for q in _bs.l:
			if Vector2(q.x - o.px, q.z - o.pz).length() > 10.0 and o.zombi_yon.yol(q.x, q.z) == Vector2.ZERO and _bs.sure > 5.0:
				for i in 30:
					var y := m + Vector2.from_angle(randf() * TAU) * randf_range(13.0, 18.0)
					if y.distance_to(Vector2(o.px, o.pz)) > 11.0 and o.zombi_yon._bos(y.x, y.y) and o.zombi_yon.yol(y.x, y.y) != Vector2.ZERO:
						q.x = y.x
						q.z = y.y
						break
	if not _bs.l.is_empty() and _bs.sure < 45.0:
		return
	_bs.bekle = float(_bs.bekle) - dt
	o.zombi_yon._yol_iste = true      # yol haritası hazır olsun: ulaşamayacağı yerde doğmasınlar
	if _bs.bekle > 0.0:
		return
	if int(_bs.dalga) >= 2:
		_bs = {}
		yaz("Baskını birlikte püskürttük.")
		o.xp_ekle(25)
		o.hud.duyur("Üs ayakta", "Baskın püskürtüldü.", 3.0)
		o.basarim_yon.say("usBaskin")
		return
	_bs.dalga = int(_bs.dalga) + 1
	_bs.bekle = 3.0
	_bs.sure = 0.0
	var n := 4 + int(d().sv) + mini(5, int(o.lvl / 3.0)) + (2 if _bs.dalga == 2 else 0)
	for i in n * 14:
		if _bs.l.size() >= n:
			break
		var q := m + Vector2.from_angle(float(_bs.a) + randf_range(-0.7, 0.7) * (1.0 if i < n * 5 else 4.0)) * randf_range(13.0, 19.0)
		if q.distance_to(Vector2(o.px, o.pz)) < 7.0 or not o.zombi_yon._bos(q.x, q.y) or o.suda_mi(q.x, q.y) or (i < n * 12 and o.zombi_yon.yol(q.x, q.y) == Vector2.ZERO):
			continue
		var z: Dictionary = o.zombi_yon.yarat(q.x, q.y)
		z["dalgaz"] = 1
		z["kal"] = 1
		z["ch"] = true
		_bs.l.append(z)
