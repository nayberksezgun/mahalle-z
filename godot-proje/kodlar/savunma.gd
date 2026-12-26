extends Node
## Oyundaki insanlar ve zombiler: zombi yanındaki insana da saldırır, insan kendini savunur.
## Kimse ölmez (görevler onlara bağlı); saldırıya uğrayan silahını çeker, seslenir, zombiyi düşürür.

const SILAH := {"u4": "tabanca", "u6": "yanginBalta", "u1": "levye", "u3": "cekic", "u5": "cekic", "u7": "levye", "u0": "tabanca", "u2": "satir",
	"murat": "zipkinAtici", "murat_f": "zipkinAtici", "tarkan": "zipkin", "elif": "bicak", "eskici": "satir"}
const ATESLI := ["tabanca", "zipkinAtici", "civiAtar"]
const SES := ["Geri dur!", "Üstüme geliyorlar!", "Yardım et!", "Buradalar!"]
const SILAHB := preload("res://kodlar/silah.gd")
const SAL := 0.45        # bir savuruş
const EN_COK := 3         # bir insana aynı anda saldıran zombi
const UZAK := 26.0        # oyuncudan bu kadar uzakta kavga işlenmez

var o: Node3D
var _say := {}            # insan -> üstündeki zombi sayısı
var _acik := {}           # şu an saldırılabilir insanlar: kimlik -> kişi


func kur(oyun: Node3D) -> void:
	o = oyun


func _yer(n: Dictionary) -> Vector2:
	if not is_instance_valid(n.get("node")):      # o arada gitmiş (eskici, sahnesi biten)
		return Vector2.INF
	var p: Vector3 = (n.node as Node3D).position
	return Vector2(p.x, p.z)


func _uygun(n: Dictionary) -> bool:
	var k = n.get("node")
	if not is_instance_valid(k) or not k.visible or k.otur > 0.0 or k.sandalye:
		return false
	return _yer(n).distance_to(Vector2(o.px, o.pz)) < UZAK


## Arada duvar, parmaklık, araba var mı
func _acik_mi(a: Vector2, b: Vector2) -> bool:
	var u := a.distance_to(b)
	var t := 0.35
	while t < u - 0.7:
		var p := a.lerp(b, t / u)
		if not o.bos_mu(p.x, p.y, 0.12):
			return false
		t += 0.35
	return true


## Zombinin saldıracağı insan (yoksa null). d: zombinin oyuncuya uzaklığı
func hedef(q: Dictionary, d: float, dt: float):
	if _acik.is_empty() or q.has("kop") or q.has("ders") or d > UZAK + 6.0:
		q.erase("hn")
		return null
	q["hnT"] = float(q.get("hnT", randf() * 0.3)) - dt
	var h: String = q.get("hn", "")   # sözlük değil kimlik: birbirini gösteren sözlükler karşılaştırılamaz
	if h != "" and not _acik.has(h):
		h = ""
	if float(q.hnT) <= 0.0:
		q.hnT = 0.3
		var eski := h
		h = ""
		var ozel: bool = q.has("kus") or q.has("kasS") or q.has("hst") or q.has("uyu") or q.get("uyku", false) or (q.get("snd") != null and q.snd.has("yol"))
		if q.ch or not ozel:
			var z := Vector2(q.x, q.z)
			var en: float = minf(6.0, d + (1.0 if eski != "" else -0.3))
			for id in _acik:
				var y := _yer(_acik[id])
				var u := z.distance_to(y)
				if u >= en or (id != eski and int(_say.get(id, 0)) >= EN_COK):
					continue
				if o.cit_yon != null and not q.has("dalgaz") and o.cit_yon.icinde(y.x, y.y):
					continue
				if _acik_mi(z, y):
					en = u
					h = id
		if h != "" and h != eski:
			_say[h] = int(_say.get(h, 0)) + 1
	if h == "":
		q.erase("hn")
		return null
	q["hn"] = h
	return _acik[h]


## Zombi insana vurdu
func vur(n: Dictionary) -> void:
	n["svV"] = 0.22
	Ses.cal("hit", 0.22)


func kare(dt: float) -> void:
	_acik.clear()
	_say.clear()
	for n in o.npc_yon.liste:
		if _uygun(n):
			_acik[str(n.id)] = n
		elif n.has("sv"):
			_birak(n)
	if _acik.is_empty():
		return
	var gelen := {}
	for q in o.zombi_yon.liste:
		var h: String = q.get("hn", "")
		if h != "":
			_say[h] = int(_say.get(h, 0)) + 1
		if q.has("insan") or q.has("ders") or q.has("kop") or q.get("uyku", false) or q.has("uyu"):
			continue
		for id in _acik:
			var u := _yer(_acik[id]).distance_to(Vector2(q.x, q.z))
			if u < (7.0 if h == id else 2.2) and (not gelen.has(id) or u < gelen[id][1]):
				gelen[id] = [q, u]
	for id in _acik:
		_insan(_acik[id], gelen.get(id, []), dt)


func _insan(n: Dictionary, g: Array, dt: float) -> void:
	var k: Node3D = n.node
	if n.get("svV", 0.0) > 0.0:
		n.svV = maxf(0.0, float(n.svV) - dt)
		k.flash_ayarla(0.6 if n.svV > 0.0 else 0.0)
	if n.id == "murat_f":   # Yağız kendi atışını kendi yapar
		return
	if g.is_empty():
		if n.has("sv"):
			n.sv.b = float(n.sv.b) - dt
			if n.sv.b <= 0.0:
				_birak(n)
			else:
				_poz(n, dt)
		return
	if not n.has("sv"):
		n["sv"] = {"b": 1.5, "cd": 0.5, "sal": 0.0, "q": null, "tool": k.tool_id, "ga": k.gun_a}
		if k.tool_id == "":
			k.tool_id = str(SILAH.get(n.id, "sopa"))
		if Time.get_ticks_msec() > int(n.get("svS", 0)):
			n["svS"] = Time.get_ticks_msec() + 15000
			o.hud.yukselen(_yer(n).x, _yer(n).y, SES[randi() % SES.size()], Color("#ffe6a8"), 2.4)
	var s: Dictionary = n.sv
	var q: Dictionary = g[0]
	var p := _yer(n)
	s.b = 1.5
	s.cd = float(s.cd) - dt
	n.yaw = lerp_angle(float(n.yaw), atan2(q.x - p.x, q.z - p.y), 1.0 - exp(-dt * 9.0))
	var ates: bool = k.tool_id in ATESLI
	if s.cd <= 0.0 and s.sal <= 0.0:
		if ates and _acik_mi(p, Vector2(q.x, q.z)):
			s.cd = randf_range(1.4, 1.9)
			_poz(n, 0.0)
			o.zombi_yon.ates_izi(k, q.x, q.z, "zipkin" if k.tool_id == "zipkinAtici" else "mermi")
			Ses.cal("shot", 0.3)
			_hasar(q, 1.5)
		elif not ates and g[1] < 1.6:
			s.cd = randf_range(1.0, 1.3)
			s.sal = SAL
			s["no"] = int(s.get("no", 0)) + 1
			k.vyon = -k.vyon
			s.q = q
	_poz(n, dt)


func _hasar(q: Dictionary, h: float) -> void:
	if not o.zombi_yon.liste.has(q):
		return
	var ch: bool = q.ch
	q["npcV"] = 1
	o.zombi_yon.hasar_ver(q, h, true)
	q.ch = ch   # insandan yenen darbe oyuncuyu ele vermez


func _poz(n: Dictionary, dt: float) -> void:
	var k: Node3D = n.node
	var s: Dictionary = n.sv
	k.yaw = float(n.yaw)
	k.atk_var = k.tool_id in ATESLI
	k.atk_y = 0.0
	k.atk_z = 0.0
	k.vt = -1.0
	if k.tool_id in ATESLI:
		k.iki_el = true
		k.atk = -1.5
		k.gun_a = 1.5
	else:
		if s.sal > 0.0:
			s.sal = maxf(0.0, float(s.sal) - dt)
			var u := 1.0 - float(s.sal) / SAL
			k.vt = u
			k.vtip = SILAHB.hareket(k.tool_id, int(s.get("no", 0)))
			if u > 0.45 and s.q != null:
				_hasar(s.q, 1.3)
				s.q = null
	k.poz()


func _birak(n: Dictionary) -> void:
	var k = n.get("node")
	if is_instance_valid(k):
		k.tool_id = n.sv.tool
		k.gun_a = n.sv.ga
		k.atk_var = false
		k.vt = -1.0
		k.iki_el = false
		k.flash_ayarla(0.0)
		k.poz()
	n.erase("sv")
