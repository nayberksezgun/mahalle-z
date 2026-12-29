extends Node
## İnsanların günlük hayatı: gündüz evinin çevresinde dolaşır, çömelip bir işle uğraşır; gece yakındaki ateşin başına oturur.
## Oyuncu yaklaşınca durur, konuşulabilir. Başka bir betik kişinin yerini değiştirirse orası yeni yuvası olur.

const HARIC := ["kemal", "murat_f", "murat", "elif", "u3", "halil", "sukru", "tarkan", "u0", "niyazi", "perihan", "eskici", "olK"]   # sahnesi olanlar
const COCUK := ["zeynep", "ali", "umut", "efe"]
const NOBETCI := {"u4": 3.4}
const GENIS := {"hatice": 3.0, "cemal": 2.4, "zeynep": 4.5, "ali": 4.5}
var o: Node3D
var _t := 0.0


func kur(oyun: Node3D) -> void:
	o = oyun


func _acik() -> bool:
	return not (o.olu or o.ic or o.kilit) and not Oturum.kapali(o.bolge) and not o.bolge in ["inis", "kurtbeli", "tesis", "ogretici"] and (o.final_yon == null or not o.final_yon.aktif())


func kare(dt: float) -> void:
	if not _acik():
		return
	var gece: float = o._gece()
	for n in o.npc_yon.liste:
		if n.id in HARIC or n.x < 0.0 or n.has("kac") or n.has("sv") or not is_instance_valid(n.node) or not n.node.visible or n.node.sandalye:
			continue
		var u := Vector2(n.x - o.px, n.z - o.pz).length()
		if u > 30.0:
			continue
		_kisi(n, dt, u, gece)


func _kisi(n: Dictionary, dt: float, u: float, gece: float) -> void:
	var k: Node3D = n.node
	var y := Vector2(n.x, n.z)
	if not n.has("gl"):
		if k.otur > 0.0:      # yaralı, oturan: kendi sahnesi var
			return
		n["gl"] = {"ev": y, "son": y, "h": null, "t": randf_range(1.0, 7.0), "is": 0.0, "bek": 0.0, "yaw": float(n.yaw), "yol": []}
	var g: Dictionary = n.gl
	if y.distance_to(g.son) > 0.02:      # başka betik taşıdı
		if g.get("otur", false):
			_kalk(n, g)
		g.ev = y
		g.son = y
		g.h = null
		g.bek = 3.0
	g.bek = maxf(0.0, float(g.bek) - dt)
	if g.bek > 0.0:
		return
	k.move = 0.0
	var ates = _ates(g.ev) if gece > 0.45 and not NOBETCI.has(n.id) else null
	if g.get("otur", false):
		if ates == null or _tehlike(y):
			_kalk(n, g)
		else:
			n.yaw = lerp_angle(float(n.yaw), atan2(o.px - n.x, o.pz - n.z) if u < 2.6 else atan2(ates.x - n.x, ates.y - n.z), minf(1.0, dt * 3.0))
			_otur(n, g)
		return
	if u < 2.8 and g.h == null or u < 1.7:      # oyuncu dibinde: durur, ona bakar (npc.gd döndürür)
		k.crouch = 0
		g.is = 0.0
		if u < 1.7:
			g.h = null
		return
	if u < 11.0 and _bekler(n, g, dt):      # görevin istediği ya da işi olan kişi, gelen oyuncuyu yerinde bekler
		k.crouch = 0
		g.is = 0.0
		if y.distance_to(g.ev) > 0.3:
			g.h = g.ev
		if g.h == null:
			n.yaw = lerp_angle(float(n.yaw), atan2(o.px - n.x, o.pz - n.z), minf(1.0, dt * 2.0))
			return
	if g.h != null:
		_yuru(n, g, dt)
		return
	if g.is > 0.0:      # yere çömelmiş, bir şeyle uğraşıyor
		g.is = float(g.is) - dt
		k.crouch = 2 if g.is > 0.0 else 0
		k.yaw = float(n.yaw)
		k.poz()
		return
	g.t = float(g.t) - dt
	if g.t > 0.0:
		return
	if ates != null:
		var sira: int = o.npc_yon.liste.find_custom(func(q): return q.id == n.id)
		for i in 10:
			var a := (sira * 1.05 + i * 0.63)
			var p: Vector2 = ates + Vector2.from_angle(a) * 1.55
			if o.bos_mu(p.x, p.y, 0.25) and _bosyer(n, p, 0.8):
				if p.distance_to(y) < 0.25:
					g["otur"] = true
					return
				g.h = p
				g["ates"] = true
				return
		g.t = 4.0
		return
	g["ates"] = false
	if randf() < 0.38 and not NOBETCI.has(n.id) and n.id not in COCUK:
		g.is = randf_range(3.0, 7.0)
		g.t = randf_range(1.0, 3.0)
		n.yaw = float(n.yaw) + randf_range(-0.8, 0.8)
		return
	var r: float = NOBETCI.get(n.id, GENIS.get(n.id, 1.8))
	for i in 8:
		var p: Vector2 = g.ev + Vector2.from_angle(randf() * TAU) * r * sqrt(randf_range(0.15, 1.0))
		if o.bos_mu(p.x, p.y, 0.3) and _bosyer(n, p, 0.7) and _yol(y, p) and not o.suda_mi(p.x, p.y):
			g.h = p
			break
	g.t = randf_range(2.0, 7.0) * (0.4 if n.id in COCUK else 1.0)


func _bekler(n: Dictionary, g: Dictionary, dt: float) -> bool:
	g["bkT"] = float(g.get("bkT", 0.0)) - dt
	if g.bkT <= 0.0:
		g.bkT = 0.8
		var h: Vector2 = o.ana_hedef()
		g["bk"] = o.harita_yon._isi_var(n) or (h != Vector2.INF and h.distance_to(g.ev) < 1.2)
	return g.get("bk", false)


func _yuru(n: Dictionary, g: Dictionary, dt: float) -> void:
	var k: Node3D = n.node
	var y := Vector2(n.x, n.z)
	var f: Vector2 = (g.h as Vector2) - y
	var d := f.length()
	var hiz := (2.3 if n.id in COCUK and not g.get("ates", false) else 1.15)
	k.crouch = 0
	if d < 0.12:
		g.h = null
		g["tak"] = 0.0
		if g.get("ates", false):
			g["otur"] = true
		return
	var st := minf(d, hiz * dt)
	var p := y + f / d * st
	if o.bos_mu(p.x, p.y, 0.2):
		n.x = p.x
		n.z = p.y
	elif o.bos_mu(p.x, y.y, 0.2):
		n.x = p.x
	elif o.bos_mu(y.x, p.y, 0.2):
		n.z = p.y
	var git := y.distance_to(Vector2(n.x, n.z))
	g["tak"] = float(g.get("tak", 0.0)) + dt if git < st * 0.4 else 0.0
	if g.tak > 0.6:
		g.h = null
		g.t = 1.5
		g["tak"] = 0.0
	n.yaw = lerp_angle(float(n.yaw), atan2(f.x, f.y), minf(1.0, dt * 8.0))
	k.walk += dt * (9.0 if hiz > 2.0 else 6.4)
	k.move = 0.85 if hiz > 2.0 else 0.62
	_koy(n, g, 0.0)


func _koy(n: Dictionary, g: Dictionary, h: float) -> void:
	g.son = Vector2(n.x, n.z)
	n["yrK"] = g.son       # npc.gd: peşinden gelen sayılmasın
	n.node.position = Vector3(n.x, h, n.z)
	n.node.yaw = float(n.yaw)
	n.node.poz()
	if is_instance_valid(n.get("golge")):
		n.golge.position = Vector3(n.x, 0, n.z)


func _otur(n: Dictionary, g: Dictionary) -> void:
	var k: Node3D = n.node
	k.otur = 1.0
	k.move = 0.0
	_koy(n, g, (0.12 - (k._bacak.x + k._bacak.y) * 0.5) * k.scale.y)


func _kalk(n: Dictionary, g: Dictionary) -> void:
	g["otur"] = false
	g["ates"] = false
	g.h = null
	g.t = randf_range(0.2, 2.0)
	n.node.otur = 0.0
	_koy(n, g, 0.0)


func _ates(ev: Vector2):
	var en = null
	var bd := 9.0
	for f in o.veri.fires + o.veri.get("kampAtes", []) + o.insa_yon.atesler():
		var u := ev.distance_to(Vector2(f[0], f[1]))
		if u < bd:
			bd = u
			en = Vector2(f[0], f[1])
	return en


func _tehlike(y: Vector2) -> bool:
	for q in o.zombi_yon.liste:
		if not q.has("insan") and Vector2(q.x, q.z).distance_to(y) < 4.5:
			return true
	return false


func _bosyer(n: Dictionary, p: Vector2, r: float) -> bool:
	for q in o.npc_yon.liste:
		if q.id != n.id and Vector2(q.x, q.z).distance_to(p) < r:
			return false
	return true


func _yol(a: Vector2, b: Vector2) -> bool:
	var u := a.distance_to(b)
	var t := 0.25
	while t < u:
		var p := a.lerp(b, t / u)
		if not o.bos_mu(p.x, p.y, 0.25):
			return false
		t += 0.3
	return true
