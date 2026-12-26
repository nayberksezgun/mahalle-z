extends Node
## Av hayvanları: tavşan, geyik, yaban domuzu (web: wildUpdate / wildHit / killWild).
## Hayvanlar bölgede günde bir yenilenir; yakın dövüşte vurulur, ölünce çiğ et / deri düşer.

const WSP := {
	"tavsan": {"n": "Tavşan", "hp": 2.0, "fl": 5.5, "run": 4.6, "xp": 6},
	"geyik": {"n": "Geyik", "hp": 7.0, "fl": 9.0, "run": 5.4, "xp": 16},
	"domuz": {"n": "Yaban Domuzu", "hp": 9.0, "fl": 0.0, "run": 4.8, "xp": 24, "dmg": 14.0, "ag": 4.2},
	"topal": {"n": "Topal", "hp": 26.0, "fl": 0.0, "run": 0.0, "xp": 0, "dmg": 0.0},   # Yaban Tepe: hareketi yan_yaban.gd'de
	"kurt": {"n": "Aç köpek", "hp": 7.0, "fl": 0.0, "run": 4.7, "xp": 12, "dmg": 9.0},   # Kurt Deresi: ateşten korkar, ölmez kaçar
}
const HEDEF := {
	"sessiz_vadi": {"tavsan": 3, "geyik": 1, "domuz": 0},
	"burgaz": {"tavsan": 1, "geyik": 0, "domuz": 0},
	"sisli_koru": {"tavsan": 1, "geyik": 0, "domuz": 0}, "kurt_deresi": {"tavsan": 1, "geyik": 0, "domuz": 0},
	"panematikos": {"tavsan": 1, "geyik": 0, "domuz": 0}, "belediye": {"tavsan": 1, "geyik": 0, "domuz": 0},
	"yesilkoy": {"tavsan": 1, "geyik": 0, "domuz": 0},
	"karanlik_koru": {"tavsan": 3, "geyik": 2, "domuz": 2}, "camlibel": {"tavsan": 3, "geyik": 2, "domuz": 2},
	"yaban_tepe": {"tavsan": 3, "geyik": 2, "domuz": 2}, "sarnic": {"tavsan": 3, "geyik": 2, "domuz": 2},
	"fabrika": {"tavsan": 3, "geyik": 1, "domuz": 1}, "korkuteli": {"tavsan": 3, "geyik": 1, "domuz": 1},
	"degirmendere": {"tavsan": 3, "geyik": 1, "domuz": 1}, "sarikaya": {"tavsan": 3, "geyik": 1, "domuz": 1},
}

var o: Node3D
var liste: Array = []
var lesler: Array = []      # zombinin devirdiği hayvan: başına çökerler {x, z, t, kok, golge, et}
var _no := 0


func kur(oyun: Node3D) -> void:
	o = oyun
	var h: Dictionary = HEDEF.get(o.bolge, {})
	if o.bolge in ["inis", "kurtbeli", "tesis"]:
		return
	for sp in h:
		var suru_k := -1      # geyik ve domuz sürüsü birlikte gezer
		for i in int(h[sp]) + (1 if sp == "geyik" and int(h[sp]) > 0 else 0):
			if suru_k >= 0 and sp != "tavsan":
				var L: Dictionary = liste[suru_k]
				var y: Vector2 = o.bosa(L.x + randf_range(-2.5, 2.5), L.z + randf_range(-2.5, 2.5), 0.4)
				if not _su(y.x, y.y):
					_yarat(sp, y.x, y.y)
					liste.back()["lid"] = L.no
				continue
			for deneme in 12:
				var x := randf_range(10.0, o.R2 / 2.0 - 10.0)
				var z := randf_range(10.0, o.R2 / 2.0 - 10.0)
				if Vector2(x - o.px, z - o.pz).length() < 14.0:
					continue
				if o.bos_mu(x, z, 0.5) and not _su(x, z):
					_yarat(sp, x, z)
					suru_k = liste.size() - 1
					break


func _node(sp: String) -> Dictionary:
	var H: Dictionary = Modeller.hayvan("domuz" if sp == "topal" else sp, Color(0.62, 0.52, 0.46) if sp == "topal" else Color.WHITE) if sp != "kurt" else Modeller.hayvan("kopek%d" % [0, 1, 3][randi() % 3], Color(0.62, 0.58, 0.56))
	return {"kok": H.kok, "govde": H.g, "bas": H.b, "bas_y": H.by, "bacaklar": H.bac}


func _yarat(sp: String, x: float, z: float) -> void:
	var nd := _node(sp)
	o.add_child(nd.kok)
	Modeller.golge_tak(nd.kok)
	var g := MeshInstance3D.new()
	g.mesh = Modeller._meshler_ham.get("shadow")
	g.material_override = o._golge_mat(0.35)
	o.add_child(g)
	g.scale = Vector3.ONE * (0.6 if sp == "tavsan" else 1.1)
	_no += 1
	liste.append({"no": _no, "sp": sp, "x": x, "z": z, "fx": 0.0, "fz": 1.0, "hp": WSP[sp].hp, "walk": randf() * 6.0,
		"mv": 0.0, "st": "idle", "tm": randf() * 3.0, "tx": x, "tz": z, "cd": 0.0, "hit": 0.0, "peck": 0.0, "ag": false,
		"nd": nd, "golge": g})


## Su ve kıyısı: hayvan suya yarım metreden fazla yaklaşmaz
func _su(x: float, z: float) -> bool:
	for d in [Vector2.ZERO, Vector2(0.5, 0), Vector2(-0.5, 0), Vector2(0, 0.5), Vector2(0, -0.5)]:
		if o.suda_mi(x + d.x, z + d.y):
			return true
	return false


func _git(a: Dictionary, tx: float, tz: float, sp: float, dt: float) -> void:
	var dx := tx - float(a.x)
	var dz := tz - float(a.z)
	var d := maxf(0.001, sqrt(dx * dx + dz * dz))
	if d < 0.1:
		a.mv = 0.0
		return
	var st := minf(d, sp * dt)
	var nx: float = a.x + dx / d * st
	var nz: float = a.z + dz / d * st
	if o.bos_mu(nx, nz, 0.3) and not _su(nx, nz):
		a.x = nx
		a.z = nz
	elif o.bos_mu(nx, a.z, 0.3) and not _su(nx, a.z):
		a.x = nx
	elif o.bos_mu(a.x, nz, 0.3) and not _su(a.x, nz):
		a.z = nz
	a.fx = dx / d
	a.fz = dz / d
	a.mv = 1.0
	a.walk += dt * 6.0 * sp / 1.25


var _cik_t := 0.0


func kare(dt: float) -> void:
	_cik_t -= dt
	if _cik_t <= 0.0:   # ağacın, kayanın içinde kalan çıksın
		_cik_t = 1.0
		for a in liste:
			var p: Vector2 = o.bosa(a.x, a.z, 0.3)
			a.x = p.x
			a.z = p.y
	_les_kare(dt)
	for a in liste.duplicate():
		var S: Dictionary = WSP[a.sp]
		a.tm -= dt
		a.cd -= dt
		if a.hit > 0.0:
			a.hit -= dt
		if a.peck > 0.0:
			a.peck -= dt
		var dx: float = o.px - a.x
		var dz: float = o.pz - a.z
		var d := maxf(0.001, sqrt(dx * dx + dz * dz))
		var hareket: bool = o.mv > (0.6 if o.egiliyor else 0.2)
		a.mv = 0.0
		var devam := true
		if a.sp == "topal":
			devam = false
			if o.yan_yon != null and o.yan_yon.has_method("topal_kare"):
				o.yan_yon.topal_kare(a, d, dx, dz, dt)
		elif a.sp == "kurt":
			devam = false
			_kurt(a, S, d, dx, dz, dt)
		elif a.sp == "domuz" and _domuz_zombi(a, dt):
			devam = false
		elif a.sp == "domuz":
			if a.st != "charge" and (a.ag or d < float(S.ag) * (0.5 if o.egiliyor else (1.0 if hareket else 0.6))):
				a.st = "charge"
				a.tm = 8.0
			if a.st == "charge":
				if d > 20.0 or a.tm <= 0.0:
					a.st = "idle"
					a.ag = false
					a.tm = 2.0
				else:
					if d > 1.05:
						_git(a, o.px, o.pz, S.run, dt)
					else:
						a.fx = dx / d
						a.fz = dz / d
					if d < 1.2 and a.cd <= 0.0 and not o.olu:
						a.cd = 1.4
						var dm: float = S.dmg
						o.hasar_al(dm)
					devam = false
		else:
			var ty := Vector2(o.px, o.pz)       # en yakın tehlike: oyuncu ya da zombi
			var td := d
			var tehl: bool = a.ag or d < float(S.fl) * (0.32 if o.egiliyor else (1.0 if hareket else 0.5)) or (o.gurultu_t > 3.0 and d < 20.0)
			var zn = _zombi_yakin(a, dt)
			if zn != null:
				var zd := Vector2(zn.x - a.x, zn.z - a.z).length()
				if zd < (4.5 if a.sp == "geyik" else 3.2):
					tehl = true
				if zd < td:
					td = maxf(0.001, zd)
					ty = Vector2(zn.x, zn.z)
			if tehl and a.st != "flee":
				a.st = "flee"
				a.tm = 2.5 + randf() * 1.5
				for b in liste:      # biri ürkerse sürü de kaçar
					if b.no != a.no and b.sp == a.sp and b.st != "flee" and Vector2(b.x - a.x, b.z - a.z).length() < 8.0:
						b.st = "flee"
						b.tm = 2.2 + randf()
			if a.st == "flee":
				var kac := (Vector2(a.x, a.z) - ty) / td
				if a.sp == "tavsan":       # zikzak
					kac = kac.rotated(sin(float(a.walk) * 0.35) * 0.75)
				_git(a, a.x + kac.x * 6.0, a.z + kac.y * 6.0, S.run, dt)
				if a.tm <= 0.0 and td > float(S.fl) * 0.9:
					a.st = "idle"
					a.ag = false
					a.tm = 1.0 + randf() * 2.0
				devam = false
			elif a.sp == "geyik" and d < 13.0 and hareket and not o.egiliyor:      # başını kaldırır, seni izler
				a.peck = 0.0
				a.fx = lerpf(a.fx, dx / d, minf(1.0, dt * 6.0))
				a.fz = lerpf(a.fz, dz / d, minf(1.0, dt * 6.0))
				devam = false
		if devam:
			if a.st == "idle" or a.st == "charge":
				if a.tm <= 0.0:
					if randf() < 0.45:
						a.peck = 1.2
						a.tm = 1.5 + randf() * 2.0
					else:
						var an := randf() * TAU
						a.tx = a.x + cos(an) * 3.0
						a.tz = a.z + sin(an) * 3.0
						if a.has("lid"):      # sürüden kopmaz
							for b in liste:
								if b.no == a.lid and Vector2(b.x - a.x, b.z - a.z).length() > 4.0:
									a.tx = b.x + cos(an) * 1.8
									a.tz = b.z + sin(an) * 1.8
						a.st = "walk"
						a.tm = 3.0
			else:
				_git(a, a.tx, a.tz, 0.9, dt)
				if a.tm <= 0.0 or Vector2(a.tx - a.x, a.tz - a.z).length() < 0.15:
					a.st = "idle"
					a.tm = 1.0 + randf() * 3.0
		if a.has("git"):
			a.nd.kok.queue_free()
			a.golge.queue_free()
			liste.erase(a)
			continue
		# çizim
		var nd: Dictionary = a.nd
		var kok: Node3D = nd.kok
		kok.position = Vector3(a.x, 0, a.z)
		kok.rotation.y = atan2(a.fx, a.fz)
		var kosar: bool = a.mv > 0.0 and a.st in ["flee", "charge"]
		var bob: float = absf(sin(a.walk)) * 0.03 if a.mv > 0.0 else 0.0
		var one := 0.0
		if kosar:      # dörtnala: ön ve arka ayaklar çift çift, gövde yaylanır
			bob = maxf(0.0, sin(a.walk * 0.9)) * (0.20 if a.sp == "tavsan" else 0.11)
			one = cos(a.walk * 0.9) * 0.16
		kok.position.y = bob if kosar else 0.0
		kok.rotation.x = one
		nd.govde.position.y = 0.0 if kosar else bob
		var pk: float = (sin(a.peck * 12.0) * 0.3 + 0.3) if a.peck > 0.0 else 0.0
		nd.bas.position.y = float(nd.bas_y) + (0.0 if kosar else bob)
		var bak := sin(Time.get_ticks_msec() * 0.0009 + float(a.no) * 2.0) * 0.45 if a.mv <= 0.0 and a.peck <= 0.0 else 0.0
		nd.bas.rotation = Vector3(pk * (1.9 if a.sp == "geyik" else 1.0) + (sin(a.walk * 2.0) * 0.07 if a.mv > 0.0 and not kosar else 0.0), bak, 0)   # otlarken başını indirir, dururken etrafa bakar
		for i in nd.bacaklar.size():
			var b: Array = nd.bacaklar[i]
			if kosar:
				b[0].rotation.x = sin(a.walk * 0.9 + (0.0 if i < 2 else 2.4) + (0.35 if i % 2 == 1 else 0.0)) * 0.95
			else:
				b[0].rotation.x = (sin(a.walk) * 0.5 if a.mv > 0.0 else 0.0) * float(b[1])
		a.golge.position = Vector3(a.x, 0, a.z)
		var tint := Color(1, 0.5, 0.5) if a.hit > 0.0 else Color(1, 1, 1)
		kok.scale = Vector3.ONE * (1.06 if a.hit > 0.0 else 1.0) * (1.75 if a.sp == "topal" else 1.0)
		var _t := tint


func _zombi_yakin(a: Dictionary, dt: float):
	a["zt"] = float(a.get("zt", randf() * 0.25)) - dt
	if a.zt <= 0.0:
		a.zt = 0.25
		a["zn"] = -1
		var bd := 6.0
		for q in o.zombi_yon.liste:
			if q.has("insan"):
				continue
			var u := Vector2(q.x - a.x, q.z - a.z).length()
			if u < bd:
				bd = u
				a.zn = int(q.get("no", -1))
	return o.zombi_yon.bul(int(a.zn)) if int(a.get("zn", -1)) >= 0 else null


## Yaban domuzu kaçmaz: dibine gelen zombiye saldırır, devirip geçer
func _domuz_zombi(a: Dictionary, dt: float) -> bool:
	var z = _zombi_yakin(a, dt)
	if z == null or a.ag:
		return false
	var f := Vector2(z.x - a.x, z.z - a.z)
	var u := maxf(0.001, f.length())
	if u > 4.5:
		return false
	if u > 0.9:
		_git(a, z.x, z.z, 4.4, dt)
	else:
		a.fx = f.x / u
		a.fz = f.y / u
		if a.cd <= 0.0:
			a.cd = 1.2
			z["npcV"] = 1
			var ch: bool = z.ch
			o.zombi_yon.hasar_ver(z, 2.5, true)
			z.ch = ch
			if not o.zombi_yon._agir(z):
				z["sav"] = f / u * 1.2
				z["sers"] = 1.0
	return true


## Oyuncuyu fark etmemiş zombi: yakındaki hayvanı kovalar, leşin ya da yerdeki çiğ etin başına çöker.
## Döner: gideceği yer (Vector2) ya da null; q.ye > 0 iken yer.
func av(q: Dictionary, dt: float):
	if float(q.get("ye", 0.0)) > 0.0:
		q.ye = float(q.ye) - dt
		return Vector2(q.x, q.z)
	for k in ["kop", "kus", "kasS", "hst", "uyu", "ders", "dalgaz"]:
		if q.has(k):
			return null
	if q.get("uyku", false) or q.get("snd") != null:
		return null
	q["avT"] = float(q.get("avT", randf() * 0.5)) - dt
	if q.avT <= 0.0:
		q.avT = 0.5
		q.erase("avY")
		var z := Vector2(q.x, q.z)
		var bd := 5.5
		for l in lesler:
			var u := z.distance_to(Vector2(l.x, l.z))
			if u < bd:
				bd = u
				q["avY"] = ["les", l.no]
		for p in o.toplananlar:
			if p.kind == "etCig" and p.alive:
				var u2 := z.distance_to(Vector2(p.x, p.z))
				if u2 < bd:
					bd = u2
					q["avY"] = ["et", p]
		if not q.has("avY"):
			for a in liste:
				if a.sp in ["topal", "kurt"]:
					continue
				var u3 := z.distance_to(Vector2(a.x, a.z))
				if u3 < bd:
					bd = u3
					q["avY"] = ["hay", a.no]
	if not q.has("avY"):
		return null
	var h = null
	if q.avY[0] == "et":
		h = q.avY[1]
	else:
		for e in (lesler if q.avY[0] == "les" else liste):
			if int(e.no) == int(q.avY[1]):
				h = e
				break
	if h == null:
		q.erase("avY")
		return null
	var y := Vector2(h.x, h.z)
	var d := y.distance_to(Vector2(q.x, q.z))
	match str(q.avY[0]):
		"hay":
			if d < 0.9 and q.cd <= 0.0:
				q.cd = 1.1
				h.hp -= 1.4
				h.hit = 0.2
				h.ag = h.sp != "domuz"
				Ses.cal("hit", 0.2)
				if h.hp <= 0.0:
					_les(h)
		"les", "et":
			if q.avY[0] == "et" and not h.alive:
				q.erase("avY")
				return null
			if d < 0.95:
				q["ye"] = randf_range(5.0, 8.0)
				if q.avY[0] == "et":      # yem: yerdeki çiğ eti yer, bitirir
					h.alive = false
					if h.mi:
						h.mi.visible = false
				else:
					h.t = minf(float(h.t), 14.0)
				Ses.cal("yemek", 0.25, 0.7)
	return y


## Zombinin devirdiği hayvan yan yatar, bir süre kalır
func _les(a: Dictionary) -> void:
	var kok: Node3D = a.nd.kok
	kok.position.y = 0.16
	kok.rotation.z = PI * 0.5
	kok.scale = Vector3.ONE
	o.canli_yon.leke(a.x, a.z, 0.7, true)
	_no += 1
	lesler.append({"no": _no, "x": a.x, "z": a.z, "t": 45.0, "kok": kok, "golge": a.golge})
	liste.erase(a)


func _les_kare(dt: float) -> void:
	for l in lesler.duplicate():
		l.t = float(l.t) - dt
		if l.t <= 0.0:
			l.kok.queue_free()
			l.golge.queue_free()
			lesler.erase(l)


## Aç köpekler: ışığın kıyısında döner, karanlıkta kalana saldırır. Canı azalan kaçar gider.
func _kurt(a: Dictionary, S: Dictionary, d: float, dx: float, dz: float, dt: float) -> void:
	if a.has("kac"):
		a.kac -= dt
		_git(a, a.x - dx / d * 6.0, a.z - dz / d * 6.0, 5.4, dt)
		if a.kac <= 0.0 or d > 30.0:
			a["git"] = 1
		return
	if a.hit > 0.0 and a.hp <= 2.5:
		a["kac"] = 5.0
		o.xp_ekle(int(S.xp))
		Ses.cal("bark", 0.6, 1.5)
		return
	a["hav"] = float(a.get("hav", randf_range(1.0, 5.0))) - dt
	if a.hav <= 0.0:
		a.hav = randf_range(3.0, 8.0)
		if d < 22.0:
			Ses.cal("bark", clampf(0.7 - d / 40.0, 0.1, 0.6), 0.8)
	if o.ic or o.olu or (o.yan_yon != null and o.yan_yon.has_method("korunakli") and o.yan_yon.korunakli()):
		if d < 6.0:
			_git(a, a.x - dx / d * 5.0, a.z - dz / d * 5.0, 3.8, dt)
		elif d > 9.5:
			_git(a, o.px, o.pz, 3.2, dt)
		else:
			var y: float = a.get_or_add("yon", 1.0 if randf() < 0.5 else -1.0)
			_git(a, a.x - dz / d * y * 4.0, a.z + dx / d * y * 4.0, 1.7, dt)
		return
	if d > 1.05:
		_git(a, o.px, o.pz, S.run, dt)
	else:
		a.fx = dx / d
		a.fz = dz / d
	if d < 1.2 and a.cd <= 0.0:
		a.cd = 1.3
		Ses.cal("bark", 0.8)
		o.hasar_al(S.dmg)


## Yakın dövüş (zombi vur ile aynı kural). true: bir hayvana vuruldu.
func vur(T: Dictionary, dmg: float, rch: float) -> bool:
	var any := false
	for a in liste.duplicate():
		var dx: float = a.x - o.px
		var dz: float = a.z - o.pz
		var d := sqrt(dx * dx + dz * dz)
		if d > rch + 0.15:
			continue
		if d > 0.35 and (dx * o.fx + dz * o.fz) / d < (0.0 if T.has("genis") else 0.55 if T.has("reach") else 0.2):
			continue
		any = true
		Ses.cal("zhit", 0.8)
		a.hp -= dmg
		a.hit = 0.2
		a.ag = true
		var k := 0.45 / maxf(d, 0.05)
		if a.sp != "topal" and o.bos_mu(a.x + dx * k, a.z + dz * k, 0.3) and not _su(a.x + dx * k, a.z + dz * k):
			a.x += dx * k
			a.z += dz * k
		if a.hp <= 0.0 and not a.sp in ["kurt", "topal"]:
			_oldur(a)
	return any


func _oldur(a: Dictionary) -> void:
	var S: Dictionary = WSP[a.sp]
	var et := 1
	var deri := 0
	if a.sp == "tavsan":
		et = 1 + (1 if randf() < 0.4 else 0)
	elif a.sp == "geyik":
		et = 3 + (1 if randf() < 0.5 else 0)
		deri = 1 + (1 if randf() < 0.5 else 0)
	else:
		et = 3
		deri = 1
	o.yere_birak("etCig", et, a.x, a.z, 300.0)
	if deri > 0:
		o.yere_birak("deri", deri, a.x + 0.5, a.z + 0.3, 300.0)
	o.xp_ekle(int(S.xp))
	o.hud.yukselen(a.x, a.z, "+%d XP" % int(S.xp), Color("#f0b04a"), 1.9)
	o.ipucu("%s avlandı. Çiğ et düştü: ateşte pişir." % S.n)
	o._bayrak["hunted"] = int(o._bayrak.get("hunted", 0)) + 1
	a.nd.kok.queue_free()
	a.golge.queue_free()
	liste.erase(a)
