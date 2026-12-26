extends Node
## Haritaya kendiliğinden gelen şeyler: paraşütle inen yardım sandığı, gezgin eskici, define haritası.
## _bayrak: hvG (sandığın geleceği gün), hvS {b,x,z,d} (yerde duran), hvN (kaç sandık açıldı), esG (eskicinin geleceği gün), esY {b,x,z,d,n:[...]}, dfn {b,x,z}, dfnN
const EFEKT := preload("res://kodlar/efekt.gd")
const KARAKTER := preload("res://kodlar/karakter.gd")
const YOK := ["inis", "ogretici", "kurtbeli", "tesis", "sualti", "hapishane", "burgaz", "sarnic"]
const TAKAS := [   # eskici: [istediği, kaç, verdiği, kaç]
	["demir", 6, "mermi", 6], ["bakir", 4, "bandaj", 2], ["bosKonserve", 5, "konserve", 2], ["odun", 12, "civi", 12], ["kumas", 5, "bandaj", 3], ["deri", 3, "benzin", 1],
	["tas", 15, "demir", 3], ["pBalik", 1, "defineHaritasi", 1], ["celik", 2, "ilkYardim", 1], ["etPis", 2, "pil", 2], ["civi", 15, "disli", 1], ["kalas", 4, "zipkin", 6]]
const SOZ := ["Eskici! Bakır, demir, bozuk kalp alırım!", "Dünya bitti, ticaret bitmedi evladım.", "Bu arabayı üç zombi, bir de belediye zabıtası kovaladı. En inatçısı zabıtaydı.",
	"Televizyon ister misin? Çalışmıyor. Zaten yayın da yok.", "Şemsiyeyi beğendin mi? Satılık değil, o benim çatım.", "Pazarlık yapma, zaten zararına veriyorum."]
var o: Node3D
var _t := 0.0
var _hv := {}            # inen sandık: {n: Node3D, p: paraşüt, t, x, z}
var _golge: MeshInstance3D
var _gt := -1.0
var _duman: Node3D
var _es := {}            # eskicinin kişi kaydı
var _esN: Node3D         # arabası
var _df: Node3D
var _bas := 0.0


func b(k: String) -> int:
	return int(o._bayrak.get(k, 0))


func kur(oyun: Node3D) -> void:
	o = oyun
	_kurulum.call_deferred()


func _olur() -> bool:
	return Oturum.ek_hazir() and not (o.bolge in YOK or Oturum.kapali(o.bolge) or o.ic or o.olu or o.kilit) and (o.final_yon == null or o.final_yon.b() == 0)


func _kurulum() -> void:
	if o.bolge in YOK or Oturum.kapali(o.bolge):
		return
	var s: Dictionary = o._bayrak.get("hvS", {})
	if not s.is_empty() and str(s.b) == o.bolge:
		if int(s.d) + 1 < o.gun:
			o._bayrak.erase("hvS")
		else:
			_sandik(float(s.x), float(s.z), false)
	var e: Dictionary = o._bayrak.get("esY", {})
	if not e.is_empty() and str(e.b) == o.bolge and int(e.d) == o.gun and o.tod < 0.76:
		_eskici(float(e.x), float(e.z))
	var d: Dictionary = o._bayrak.get("dfn", {})
	if not d.is_empty() and str(d.b) == o.bolge:
		_define(float(d.x), float(d.z))


func _model(ad: String, ata: Node3D, y := 0.0) -> MeshInstance3D:
	if ResourceLoader.exists("res://varliklar/kismet.glb"):
		Modeller.glb_ekle("res://varliklar/kismet.glb")
	var m := MeshInstance3D.new()
	m.mesh = Modeller.mesh(ad)
	m.position.y = y
	ata.add_child(m)
	return m


## Oyuncudan r0..r1 uzakta, yürünerek gidilebilen açık yer
func _yer(r0: float, r1: float, pay := 0.9) -> Vector2:
	for i in 260:
		var a := randf() * TAU
		var r := randf_range(r0, r1)
		var p := Vector2(o.px + cos(a) * r, o.pz + sin(a) * r)
		if p.x < 6.0 or p.y < 6.0 or p.x > o.R2 * 0.5 - 6.0 or p.y > o.R2 * 0.5 - 6.0 or o.suda_mi(p.x, p.y) or o.suda_mi(p.x + 0.9, p.y) or o.suda_mi(p.x - 0.9, p.y):
			continue
		if o.bos_mu(p.x, p.y, pay) and o.bos_mu(p.x, p.y, pay * 0.5) and o.bos_mu(p.x, p.y + 1.3, 0.3) and o._acik_alan(p.x, p.y) and not o.dugumler.any(func(d): return d.type == "tree" and d.alive and absf(d.x - p.x) < 1.9 and d.z > p.y - 0.3 and d.z < p.y + 5.0):
			return p
	return Vector2.INF


# ------------------------------------------------------------ yardım sandığı
func sandik_cagir() -> bool:
	if not _hv.is_empty() or o._bayrak.has("hvS"):
		return false
	var p := _yer(20.0, 34.0)
	if p == Vector2.INF:
		return false
	o._bayrak["hvG"] = o.gun + 3
	_gt = 0.0
	_hv = {"x": p.x, "z": p.y, "t": -4.5, "n": null}
	var g := Node3D.new()
	o.add_child(g)
	_golge = _model("ucakGolge", g, 0.0)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0, 0, 0, 0.34)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.no_depth_test = false
	_golge.material_override = m
	_golge.scale = Vector3(1.0, 0.02, 1.0)
	Ses.cal("gok", 0.7, 1.5)
	o.ipucu("Uçak sesi! Alçaktan geçiyor.")
	return true


func _sandik(x: float, z: float, yeni: bool) -> void:
	var k := Node3D.new()
	o.add_child(k)
	k.position = Vector3(x, 0, z)
	_model("hvSandik", k)
	var by := _model("parasutYer", k)
	by.position = Vector3(-1.5, 0.02, -1.5)
	by.rotation.y = 0.5
	_hv = {"x": x, "z": z, "t": 99.0, "n": k, "yer": true}
	for q in o.ix_liste:
		if q.id == "hvS":
			o.ix_liste.erase(q)
			break
	o.ix_liste.append({"id": "hvS", "x": x, "z": z, "r": 1.9, "fn": _ac, "lab": func() -> String: return "YARDIM SANDIĞI" if not _hv.is_empty() and _hv.get("yer", false) else ""})
	_isaret_koy(x, z, "Yardım sandığı")
	var d := CPUParticles3D.new()      # işaret dumanı
	d.amount = 26
	d.lifetime = 3.2
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE * 0.22
	d.mesh = bm
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.vertex_color_use_as_albedo = true
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	d.material_override = mt
	d.direction = Vector3(0.25, 1, 0)
	d.spread = 12.0
	d.gravity = Vector3(0.5, 0.4, 0)
	d.initial_velocity_min = 1.2
	d.initial_velocity_max = 2.0
	var gr := Gradient.new()
	gr.set_color(0, Color(0.80, 0.24, 0.16, 0.85))
	gr.set_color(1, Color(0.62, 0.34, 0.28, 0.0))
	d.color_ramp = gr
	d.position = Vector3(0.75, 0.2, 0.5)
	k.add_child(d)
	if yeni:
		o._bayrak["hvS"] = {"b": o.bolge, "x": x, "z": z, "d": o.gun}
		o.sarsinti = maxf(o.sarsinti, 0.12)
		EFEKT.patla(o, x, z, Color(0.6, 0.5, 0.36, 0.8), 18, 0.3, 2.6, 0.2, 0.7, -0.4)
		Ses.cal("dusme", 1.0)
		o.hud.duyur("Yardım sandığı indi", "Haritada işaretli. Gürültüsü zombileri de çekti.", 3.6)
		for q in o.zombi_yon.liste:
			if not q.has("insan") and Vector2(q.x - x, q.z - z).length() < 30.0:
				q.snd = {"x": x + randf_range(-2, 2), "z": z + randf_range(-2, 2), "t": 14.0}
		for i in 4 + mini(3, int(o.lvl / 4.0)):
			var a := randf() * TAU
			var r := randf_range(2.5, 6.0)
			if o.bos_mu(x + cos(a) * r, z + sin(a) * r, 0.3):
				o.zombi_yon.yarat(x + cos(a) * r, z + sin(a) * r, 0.0)


func _isaret_koy(x: float, z: float, ad: String) -> void:
	if o.harita_yon.isaret.is_empty():
		o.harita_yon.isaret = {"x": x, "z": z, "ad": ad}


func _ac() -> void:
	if _hv.is_empty() or not _hv.get("yer", false):
		return
	for q in o.zombi_yon.liste:
		if not q.has("insan") and Vector2(q.x - _hv.x, q.z - _hv.z).length() < 3.2:
			o.ipucu("Önce sandığın başındaki zombileri temizle.")
			return
	_hv.yer = false
	var k: Node3D = _hv.n
	for c in k.get_children():
		c.queue_free()
	_model("hvSandikA", k)
	Ses.cal("sandik", 1.0)
	EFEKT.patla(o, _hv.x, _hv.z, Color("#d8c9a0"), 12, 0.7, 2.0, 0.1, 0.5, 1.0)
	var n := b("hvN") + 1
	o._bayrak["hvN"] = n
	o._bayrak.erase("hvS")
	o.xp_ekle(80)
	var L := {"konserve": 3, "su": 2, "bandaj": 2, "mermi": 8, "pil": 1}
	var ek: Array = [{"ilkYardim": 1, "celik": 2}, {"benzin": 2, "bakir": 1}, {"celik": 3, "civi": 10}, {"defineHaritasi": 1, "ilkYardim": 1}][(n - 1) % 4].keys()
	for e in ek:
		L[e] = [{"ilkYardim": 1, "celik": 2}, {"benzin": 2, "bakir": 1}, {"celik": 3, "civi": 10}, {"defineHaritasi": 1, "ilkYardim": 1}][(n - 1) % 4][e]
	var i := 0
	for id in L:
		if o.ESYALAR.has(id):
			o.yere_birak(id, L[id], _hv.x + cos(i * 0.9) * 1.25, _hv.z + 0.4 + absf(sin(i * 0.9)) * 0.9, 600.0)
			i += 1
	var dlg = o.npc_yon.dlg
	if n <= 3:
		o.get_tree().paused = true
		var S := [["Kapağın içinde bir kâğıt: “ANA MERKEZ. SAHA PERSONELİ İÇİNDİR. HALKA DAĞITILMAZ.”", "Demek hâlâ uçakları var. Kimin için?"],
			["Yine aynı damga. Altında bir liste: “Bölge 4 denekleri: 212. Yaşayan: 9.”", "Denek… Bizi mi sayıyorlar?"],
			["Kâğıtta tek satır: “Işığı gören gelir. Gelenleri not edin.”", "Bu sandıklar yardım değil. Yem. Ama yemi yiyip gideceğim."]]
		dlg.dizi([["SEN", S[n - 1][0]], ["SEN", S[n - 1][1]]], func() -> void: o.get_tree().paused = false)
	var tw := create_tween()
	tw.tween_interval(40.0)
	tw.tween_callback(func() -> void:
		if is_instance_valid(k):
			k.queue_free()
		_hv = {})


func _sandik_kare(dt: float) -> void:
	_hv.t += dt
	if _gt >= 0.0:      # uçağın gölgesi oyuncunun üstünden geçer
		_gt += dt
		var y := Vector2(_hv.x - o.px, _hv.z - o.pz).normalized()
		var c := Vector2(_hv.x, _hv.z)
		var p := c + y * (_gt - 4.2) * 17.0
		if is_instance_valid(_golge):
			_golge.get_parent().position = Vector3(p.x, 0.16, p.y)
			_golge.get_parent().rotation.y = atan2(-y.x, -y.y) + PI
		if _gt > 8.0:
			_golge.get_parent().queue_free()
			_gt = -1.0
	if _hv.t < 0.0 or _hv.get("yer", false) or _hv.t > 90.0:
		return
	if _hv.n == null:
		var k := Node3D.new()
		o.add_child(k)
		_model("hvSandik", k)
		_model("parasut", k)
		_hv.n = k
		var g := MeshInstance3D.new()
		g.mesh = Modeller._meshler_ham.get("shadow")
		g.material_override = o._golge_mat(0.4)
		o.add_child(g)
		_hv["g"] = g
	var u := clampf(_hv.t / 9.0, 0.0, 1.0)
	_hv.n.position = Vector3(_hv.x + sin(_hv.t * 1.1) * (1.0 - u) * 1.6, 19.0 * (1.0 - u), _hv.z)
	_hv.n.rotation.z = sin(_hv.t * 1.1 + 0.6) * 0.14 * (1.0 - u)
	_hv.g.position = Vector3(_hv.x, 0.03, _hv.z)
	_hv.g.scale = Vector3.ONE * (0.8 + u * 1.8)
	if u >= 1.0:
		_hv.n.queue_free()
		_hv.g.queue_free()
		_sandik(_hv.x, _hv.z, true)


# ------------------------------------------------------------ eskici
func eskici_cagir() -> bool:
	if not _es.is_empty():
		return false
	var p := _yer(9.0, 20.0, 1.1)
	if p == Vector2.INF:
		return false
	var n: Array = range(TAKAS.size()).filter(func(i): return o.ESYALAR.has(TAKAS[i][0]) and o.ESYALAR.has(TAKAS[i][2]))
	n.shuffle()
	n = n.slice(0, 4)
	if not 7 in n and b("dfnN") == 0:
		n[3] = 7
	o._bayrak["esG"] = o.gun + 3
	o._bayrak["esY"] = {"b": o.bolge, "x": p.x, "z": p.y, "d": o.gun, "n": n.map(func(i): return [i, 2 if i != 7 else 1])}
	_eskici(p.x, p.y)
	Ses.cal("can", 0.7)
	o.hud.duyur("Eskici geldi", "Bekir arabasını yakına çekti. Akşam olmadan gider.", 3.6)
	_isaret_koy(p.x, p.y, "Eskici Bekir")
	return true


func _eskici(x: float, z: float) -> void:
	_esN = Node3D.new()
	o.add_child(_esN)
	_esN.position = Vector3(x, 0, z - 0.75)
	_model("eskiAraba", _esN)
	for i in range(floori((x - 1.0) * 2.0), ceili((x + 1.0) * 2.0)):
		for j in range(floori((z - 1.25) * 2.0), ceili((z - 0.3) * 2.0)):
			if i >= 0 and j >= 0 and i < o.R2 and j < o.R2 and o.engel[j * o.R2 + i] == 0:
				o.engel[j * o.R2 + i] = 1
				_es_engel.append(j * o.R2 + i)
	var k := KARAKTER.new()
	o.add_child(k)
	k.kur("m", "ciftci", false, true)
	var gl := MeshInstance3D.new()
	gl.mesh = Modeller._meshler_ham.get("shadow")
	gl.material_override = o._golge_mat(0.35)
	o.add_child(gl)
	_es = {"id": "eskici", "ad": "ESKİCİ BEKİR", "x": x + 0.7, "z": z + 0.25, "yaw": 0.0, "node": k, "golge": gl, "yuz": "ciftci_e", "ln": [SOZ[0]], "gorlar": []}
	k.position = Vector3(_es.x, 0, _es.z)
	k.poz()
	gl.position = k.position
	o.npc_yon.liste.append(_es)


var _es_engel: Array = []


func _eskici_git() -> void:
	o.npc_yon.liste.erase(_es)
	_es.node.queue_free()
	_es.golge.queue_free()
	_es = {}
	_esN.queue_free()
	for i in _es_engel:
		o.engel[i] = 0
	_es_engel.clear()
	o._bayrak.erase("esY")


## npc.gd sorar
func konus(n: Dictionary) -> bool:
	if str(n.id) != "eskici":
		return false
	var s := 0 if not o._bayrak.has("esT") else randi() % SOZ.size()
	o._bayrak["esT"] = 1
	_takas(SOZ[s])
	return true


func _takas(soz: String) -> void:
	var dlg = o.npc_yon.dlg
	var kapa := func() -> void: o.get_tree().paused = false
	var sec: Array = []
	var st: Array = o._bayrak.get("esY", {}).get("n", [])
	for e in st:
		var T: Array = TAKAS[int(e[0])]
		var var_: int = o.kamp_yon._say(T[0]) if o.kamp_yon != null else int(o.envanter.get(T[0], 0))
		var ok: bool = var_ >= int(T[1]) and int(e[1]) > 0
		sec.append(["%s%d %s ➜ %d %s  (%d)" % ["" if ok else "✗ ", T[1], o.ESYALAR[T[0]][0], T[3], o.ESYALAR[T[2]][0], int(e[1])], func() -> void:
			if int(o.envanter.get(T[0], 0)) < int(T[1]) or int(e[1]) <= 0:
				_takas("Olmaz evladım. Önce malı görelim." if int(e[1]) > 0 else "Ondan kalmadı.")
				return
			for i in int(T[1]):
				o._al(T[0])
			o.ver(T[2], int(T[3]))
			e[1] = int(e[1]) - 1
			Ses.cal("pick", 0.8)
			_takas("Hayrını gör. İadesi yok, haberin olsun.")])
	sec.append(["Hadi eyvallah", kapa])
	dlg.soyle("ESKİCİ BEKİR", soz, sec, kapa)


# ------------------------------------------------------------ define
## Çantadan "Haritaya bak": işaretli yer bu bölgede belirir
func define_ac() -> String:
	if o._bayrak.has("dfn"):
		var d: Dictionary = o._bayrak.dfn
		if str(d.b) == o.bolge:
			o.harita_yon.isaret = {"x": d.x, "z": d.z, "ad": "Define"}
			return "Yer zaten haritada işaretli."
		return "Elindeki işaret %s için. Önce orayı kaz." % Oturum.bolge_baslik(str(d.b))
	if not _olur():
		return "Harita buraya uymuyor. Açık bir yerde bak."
	var p := _yer(24.0, 46.0, 0.8)
	if p == Vector2.INF:
		p = _yer(12.0, 40.0, 0.7)
	if p == Vector2.INF:
		return "Çizgiler buraya uymuyor. Başka yerde bir daha bak."
	o._al("defineHaritasi")
	o._bayrak["dfn"] = {"b": o.bolge, "x": p.x, "z": p.y}
	_define(p.x, p.y)
	o.harita_yon.isaret = {"x": p.x, "z": p.y, "ad": "Define"}
	Ses.cal("paper", 0.9)
	return ""


func _define(x: float, z: float) -> void:
	_df = Node3D.new()
	o.add_child(_df)
	_df.position = Vector3(x, 0, z)
	_model("define", _df)
	o.ix_liste.append({"id": "dfn", "x": x, "z": z, "r": 1.7, "fn": _kaz, "lab": func() -> String: return "KAZ" if o._bayrak.has("dfn") and not _kaziyor else ""})


var _kaziyor := false
func _kaz() -> void:
	if _kaziyor or not o._bayrak.has("dfn"):
		return
	_kaziyor = true
	var bx: float = o.px
	var bz: float = o.pz
	for i in 5:
		o.oyuncu.vt = 0.0
		o.oyuncu.vtip = "ust"
		var tw := create_tween()
		tw.tween_property(o.oyuncu, "vt", 1.0, 0.5)
		await tw.finished
		if not is_inside_tree() or o.olu:
			return
		o.oyuncu.vt = -1.0
		if Vector2(o.px - bx, o.pz - bz).length() > 0.5:
			_kaziyor = false
			o.ipucu("Kazmayı bıraktın.")
			return
		EFEKT.patla(o, _df.position.x, _df.position.z, Color("#6b5136"), 8, 0.2, 2.2, 0.11, 0.5, 1.0)
		Ses.cal("mine", 0.6, 0.8)
		await get_tree().create_timer(0.16, false).timeout
	var x: float = _df.position.x
	var z: float = _df.position.z
	for c in _df.get_children():
		c.queue_free()
	_model("defineC", _df)
	o._bayrak.erase("dfn")
	var n := b("dfnN") + 1
	o._bayrak["dfnN"] = n
	_kaziyor = false
	Ses.cal("kilitAc", 0.9)
	Ses.cal("level", 0.8)
	o.xp_ekle(100)
	var S := [["Kırmızı bir teneke kutu. Üstünde “OĞLUMA” yazıyor.", {"mermi": 10, "celik": 3, "ilkYardim": 1}],
		["Yağlı beze sarılmış aletler. Biri dönüp alacaktı.", {"demir": 8, "civi": 20, "bakir": 2, "benzin": 1}],
		["Kavanoz kavanoz konserve. En üstte bir not: “Bulan yesin, bir dua etsin.”", {"konserve": 5, "peynir": 1, "su": 3}],
		["Eski bir çeyiz sandığı. Kumaşlar hâlâ sabun kokuyor.", {"kumas": 10, "bandaj": 3, "deri": 3}]]
	var L: Array = S[(n - 1) % S.size()]
	var i := 0
	for id in L[1]:
		if o.ESYALAR.has(id):
			o.yere_birak(id, L[1][id], x + cos(i * 1.4) * 1.1, z + 0.35 + absf(sin(i * 1.4)) * 0.8, 600.0)
			i += 1
	o.hud.duyur("Define", L[0], 4.6)
	if n % 2 == 0:      # her ikincisinde toprağın altında biri daha var
		for q in 3:
			var a := randf() * TAU
			if o.bos_mu(x + cos(a) * 3.0, z + sin(a) * 3.0, 0.3):
				o.zombi_yon.yarat(x + cos(a) * 3.0, z + sin(a) * 3.0, 0.0)
	var kk := _df
	get_tree().create_timer(60.0, false).timeout.connect(func() -> void:
		if is_instance_valid(kk):
			kk.queue_free())


# ------------------------------------------------------------
func kare(dt: float) -> void:
	if not _hv.is_empty() and not o.ic:
		_sandik_kare(dt)
	_t += dt
	if _t < 1.0:
		return
	_t = 0.0
	_bas += 1.0
	if not _es.is_empty():
		var u := Vector2(_es.x - o.px, _es.z - o.pz).length()
		if (o.tod > 0.76 or o.tod < 0.2) and u > 14.0:
			_eskici_git()
		elif u < 5.0 and not o.get_tree().paused:
			_es.node.yaw = atan2(o.px - _es.x, o.pz - _es.z)
	if not _olur() or _bas < 45.0 or o.gun < 3 or b("murF") == 0:
		return
	for q in o.zombi_yon.liste:      # kavga sırasında gelmez
		if q.ch and Vector2(q.x - o.px, q.z - o.pz).length() < 12.0:
			return
	if o.tod > 0.30 and o.tod < 0.66 and o.gun >= maxi(4, b("hvG")) and randf() < 0.02:
		sandik_cagir()
	elif o.tod > 0.26 and o.tod < 0.5 and o.gun >= maxi(3, b("esG")) and randf() < 0.025:
		eskici_cagir()
