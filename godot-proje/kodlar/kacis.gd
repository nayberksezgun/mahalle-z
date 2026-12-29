extends Node
## Kamptaki silahsızlar: baskın gelince ya da zombi yaklaşınca koşup bir şeyin arkasına saklanır, ortalık durulunca yerine döner.
## Mehmet Amca'nın bacağı kırık, olduğu yerde çömelir. Yağız ve nöbetçi yerinde kalır.
const DURAN := ["murat", "murat_f", "u4", "olK", "halil", "sukru", "tarkan"]
const YERINDE := ["cemal"]
const HIZ := 3.3
var o: Node3D
var _tar := 0.0
var _teh: Array = []      # tehlikeler: [yer, menzil]


func kur(oyun: Node3D) -> void:
	o = oyun


func kare(dt: float) -> void:
	if o.bolge != "sessiz_vadi" or o.ic or o.olu:
		return
	_tar -= dt
	if _tar <= 0.0:
		_tar = 0.25
		_teh = []
		for q in o.zombi_yon.liste:
			if q.hp <= 0.0:
				continue
			if q.has("insan"):
				if o.baskin_yon.grp.has(q):
					_teh.append([Vector2(q.x, q.z), 18.0])
			else:
				_teh.append([Vector2(q.x, q.z), 8.5 if q.ch else 3.6])
	for n in o.npc_yon.liste:
		if n.id in DURAN or n.x < 0.0 or not is_instance_valid(n.node) or not n.node.visible or n.has("sv") or n.node.sandalye:
			continue
		if n.id == "elif" and int(o._bayrak.get("elf", 0)) != 3:      # peşinden gelirken kendi betiği yürütür
			n.erase("kac")
			continue
		var y := Vector2(n.x, n.z)
		if y.distance_to(Vector2(o.px, o.pz)) > 32.0:      # ekranın çok dışında: yerine al, hesap yapma
			if n.has("kac"):
				n.node.crouch = 0
				n.node.move = 0.0
				n.yaw = n.kac.yaw
				_koy(n, n.kac.ev)
				n.erase("kac")
			continue
		var en := _en(y)
		if not n.has("kac"):
			if en == Vector2.INF:
				continue
			n["kac"] = {"ev": n.gl.ev if n.has("gl") and n.id != "elif" else y, "yaw": float(n.yaw), "h": y if n.id in YERINDE else _saklan(n, y), "sakin": 0.0, "don": false, "sik": 0.0, "tkr": 0.0}
			if n.has("gl") and n.gl.get("otur", false):
				n.gl["otur"] = false
				n.gl["ates"] = false
				n.gl.h = null
			n.node.otur = 0.0
			if n.id == "elif":
				o.hud.yukselen(n.x, n.z, "Yine geldiler!", Color("#ffe9b0"), 2.0)
				Ses.cal("urperti", 0.5)
		_kac(n, n.kac, y, en, dt)


func guvenli() -> bool:
	return _teh.is_empty() or _teh.all(func(t): return t[0].distance_to(Vector2(o.px, o.pz)) > 14.0)


func _en(y: Vector2) -> Vector2:
	var r := Vector2.INF
	var bd := 1.0e9
	for t in _teh:
		var u: float = y.distance_to(t[0])
		if u < t[1] and u < bd:
			bd = u
			r = t[0]
	return r


func _kac(n: Dictionary, s: Dictionary, y: Vector2, en: Vector2, dt: float) -> void:
	var k: Node3D = n.node
	if s.has("kos"):      # saklanmıyor, oyuncuya koşuyor (kacirma.gd)
		s.h = Vector2(o.px, o.pz)
		s.kt = float(s.kt) + dt
		if y.distance_to(s.h) < 1.5 or s.kt > 7.0:
			if o.kilit or o.get_tree().paused:
				return
			var f: Callable = s.kos
			s.erase("kos")
			s.h = y
			k.move = 0.0
			k.kos = 0.0
			f.call()
			return
	elif en != Vector2.INF:
		s.sakin = 0.0
		s.tkr = float(s.tkr) - dt
		if s.don:
			s.don = false
			s.h = y if n.id in YERINDE else _saklan(n, y)
		elif y.distance_to(s.h) < 0.4 and y.distance_to(en) < 3.6 and s.tkr <= 0.0 and not n.id in YERINDE:      # saklandığı yer bulundu
			s.h = _saklan(n, y)
			s.tkr = 1.5
	else:
		s.sakin = float(s.sakin) + dt
		if s.sakin > 4.0 and not s.don:
			s.don = true
			s.h = s.ev
	if y.distance_to(s.h) < 0.3:
		k.move = 0.0
		k.kos = 0.0
		if s.don:
			k.crouch = 0
			n.yaw = s.yaw
			n.erase("kac")
			_koy(n, s.ev)
			return
		k.crouch = 2      # büzülür
		if en != Vector2.INF:
			n.yaw = lerp_angle(float(n.yaw), atan2(y.x - en.x, y.y - en.y), minf(1.0, dt * 5.0))
		_koy(n, y)
		return
	k.crouch = 0
	var hiz := 1.4 if s.don else HIZ * (0.85 if n.id == "elif" else 1.0)
	var ara: Vector2 = o.cit_yon.yol(y.x, y.y, s.h.x, s.h.y)
	if not _acik(y, s.h):      # arada bank, çadır, çit var: çevresinden dolaş
		if not s.has("yol") or Vector2(s.yh).distance_to(s.h) > 1.5:
			s["yol"] = o.inis_yon._yol_bul(y, s.h)
			s["yh"] = s.h
		while s.yol.size() > 0 and y.distance_to(s.yol[0]) < 0.45:
			s.yol.pop_front()
		if s.yol.size() > 0:
			ara = s.yol[0]
	else:
		s.erase("yol")
	var yon := (ara - y).normalized()
	var git := y
	for a in [0.0, 0.6, -0.6, 1.2, -1.2, 1.9, -1.9]:
		var p := y + yon.rotated(a) * hiz * dt
		if o.bos_mu(p.x, p.y, 0.22):
			git = p
			break
	if git == y:
		s.sik = float(s.sik) + dt
	elif git.distance_to(s.h) > y.distance_to(s.h) - 0.2 * hiz * dt:
		s.sik = float(s.sik) + dt * 0.5
	if s.sik > 2.5:      # sıkıştı: dönüyorsa yerine al, kaçıyorsa olduğu yerde büzülsün
		s.sik = 0.0
		if s.don:
			git = s.ev
		else:
			s.h = git
	var d := git - y
	if d.length() > 0.0001:
		n.yaw = lerp_angle(float(n.yaw), atan2(d.x, d.y), 1.0 - exp(-dt * 10.0))
	k.move = 1.0
	k.kos = 0.0 if s.don else 1.0
	k.walk += hiz * dt * 4.0
	_koy(n, git)


func _koy(n: Dictionary, p: Vector2) -> void:
	n.x = p.x
	n.z = p.y
	n.node.position = Vector3(p.x, n.node.position.y, p.y)
	n.golge.position = Vector3(p.x, 0, p.y)
	if n.has("gl"):      # günlük hayat betiği yuvasını buraya taşımasın
		n.gl.son = p
		n.gl.h = null
		n.gl.bek = 1.0
	if n.id == "elif":
		o.kamp_yon.elif_x = p.x
		o.kamp_yon.elif_z = p.y


## Tehlikeden uzak, araya duvar/çadır giren, yürünebilen en iyi yer
func _saklan(n: Dictionary, y: Vector2) -> Vector2:
	var iyi := y
	var puan := -1.0e9
	var yakin: Array = _teh.map(func(t): return t[0]).filter(func(p): return p.distance_to(y) < 24.0)
	yakin.sort_custom(func(a, b): return a.distance_squared_to(y) < b.distance_squared_to(y))
	yakin = yakin.slice(0, 3)
	for i in 60:
		var p := y + Vector2.from_angle(randf() * TAU) * randf_range(5.0, 14.0)
		if not o.bos_mu(p.x, p.y, 0.35) or o.denizde(p.x, p.y):
			continue
		var s := -0.2 * y.distance_to(p)
		var yak := 30.0
		for t in yakin:
			yak = minf(yak, p.distance_to(t))
			if not _acik(p, t):
				s += 7.0 / yakin.size()
		s += minf(yak, 20.0)
		if not _acik(y, p):
			s -= 3.0
		if p.distance_to(Vector2(o.px, o.pz)) < 2.5:      # oyuncunun ayağına dolanmasın
			s -= 8.0
		for q in o.npc_yon.liste:
			if q.id != n.id and (Vector2(q.x, q.z).distance_to(p) < 0.9 or q.has("kac") and p.distance_to(q.kac.h) < 0.9):
				s -= 8.0
		if s > puan:
			puan = s
			iyi = p
	return iyi


func _acik(a: Vector2, b: Vector2) -> bool:
	var u := a.distance_to(b)
	var t := 0.6
	while t < u - 0.4:
		var p := a.lerp(b, t / u)
		if not o.bos_mu(p.x, p.y, 0.15):
			return false
		t += 0.6
	return true
