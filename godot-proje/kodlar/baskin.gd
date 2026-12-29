extends Node
## Yabancı baskını (web: startRaid / raidUpdate): zaman zaman 1-3 yabancı yürüyerek gelir, konuşur, sonra saldırır.

const RLINES := ["Dur! Çantanı bırak, yoksa kötü olur.", "Bu bölge artık bizim. Defol ya da eşyaları bırak.", "Seni gördüm. Ne varsa ver, canını bağışlarım.", "Hey sen! Yalnız başına ne arıyorsun burada?", "Zombilerden beter olan biziz dostum.", "Çok aç kaldık. Üzgünüm, sıra sende."]
const ARAC := ["sopa", "bicak", "levye", "civili", "mizrak", "beysbol", "demirBalta"]

var o: Node3D
var t := -1.0
var grp: Array = []
var asama := 0      # 0 yaklaşıyor, 1 konuşuyor, 2 saldırıyor
var konus_t := 0.0
var sayac := 0
var yak_t := 0.0
var kb := false      # gelenler Kara Bayrak


func kur(oyun: Node3D) -> void:
	o = oyun
	t = 50.0 + randf() * 50.0


func _tut(x: float, z: float) -> bool:
	return o.bos_mu(x, z, 0.3) and not o.denizde(x, z) and x > 2.0 and z > 2.0 and x < o.R2 / 2.0 - 2.0 and z < o.R2 / 2.0 - 2.0


func basla(kac := 0, uzak := 16.0, mdl := []) -> bool:
	var lv: int = o.lvl
	var n := kac if kac > 0 else 1 + (1 if lv >= 8 else 0) + (1 if lv >= 16 else 0)
	sayac += 1
	var gid := "raid%d" % sayac
	var g := {"al": true, "t0": 1.0e12, "uyeler": [], "bayrak": "raid_ok", "ad": "Yabancılar"}
	o.zombi_yon.grup[gid] = g
	var k := 0
	var tr := 0
	while k < n and tr < 120:
		tr += 1
		var a := randf() * TAU
		var x: float = o.px + cos(a) * (uzak + k)
		var z: float = o.pz + sin(a) * (uzak + k)
		if not _tut(x, z) or (tr < 90 and o.zombi_yon.yol(x, z) == Vector2.ZERO):   # yolu olan bir yerden gelsin
			continue
		var q: Dictionary = o.zombi_yon.yarat_insan(x, z, false, gid, 1, mdl[k] if k < mdl.size() else "")
		var hp := float(roundi(8.0 + lv * 1.6))
		q.hp = hp
		q.max = hp
		q.dmg = roundi(6.0 + lv * 0.4)
		q.spd = 1.5
		q.ad = "YABANCI"
		q["raid"] = true
		g.uyeler.append(q)
		grp.append(q)
		k += 1
	if grp.is_empty():
		return false
	Ses.cal("urperti", 0.9)
	o.hud.duyur("Yabancılar yaklaşıyor" if grp.size() > 1 else "Bir yabancı yaklaşıyor", "", 1.6)
	asama = 0
	return true


## Dün gece kampı soyan Kara Bayrak’tan iki kişi haraca gelir, seni götürür. _bayrak.kbz: kacirma.gd
## Baraka bittikten en az bir gün sonra, öğleden sonra, oyuncu bir süredir kamptayken. Köprü onarıldıysa artık gelmezler.
var _kb_t := 0.0


func _kb_uygun() -> bool:
	var B: Dictionary = o._bayrak
	if B.has("kbz") or o.bolge != "sessiz_vadi" or not B.has("evG") or B.has("brg") or o.insa_yon.say("home") == 0:
		return false
	if not B.has("kbG"):
		B["kbG"] = o.gun
	var gecen: int = o.gun - int(B.kbG)
	if int(B.get("cem", 0)) == 0 or gecen < 1 or (o.lvl < 4 and gecen < 3) or o.tod < 0.45 or o.tod > 0.72:
		return false
	return not (o.ic or o.kilit) and grp.is_empty() and o.npc_yon.dalga.is_empty() and o.can > o.can_max() * 0.5


func _kara_bayrak(dt: float) -> void:
	if not _kb_uygun():
		return
	if Vector2(60.0 - o.px, 115.0 - o.pz).length() > 24.0:
		_kb_t = 0.0
		return
	_kb_t += dt
	if _kb_t > 20.0:
		o.zombi_yon._yol_iste = true
	if _kb_t < 25.0:
		return
	for q in o.zombi_yon.liste:      # zaten dövüşüyorsa beklesinler
		if q.ch and Vector2(q.x - o.px, q.z - o.pz).length() < 14.0:
			return
	if not kb_getir():
		_kb_t = 15.0


func kb_getir() -> bool:
	if not grp.is_empty() or not basla(2, 24.0, ["isz", "ask"]):
		return false
	kb = true
	for q in grp:
		q.ad = "KARA BAYRAK"
		q.hp = 99.0      # yolda düşmesinler: sonu kacirma.gd'de
		q.max = 99.0
		q.dmg = 4
		q.erase("raid")
	o.hud.duyur("Kara Bayrak geri geldi", "İki kişi kampa yürüyor. Kamptakiler saklanıyor.", 3.6)
	return true


func _kb_devret(l: Array, vurdu: bool) -> void:
	grp = []
	asama = 0
	kb = false
	o.kacir_yon.geldi(l, vurdu)


func kare(dt: float) -> void:
	if o.olu or o.get_tree().paused:
		return
	var canli: Array = grp.filter(func(q): return o.zombi_yon.liste.has(q))
	if grp.size() > 0 and canli.is_empty():
		grp = []
		asama = 0
		kb = false
	elif kb and not canli.is_empty() and canli.any(func(q): return q.hp < q.max or q.ai == "hostile"):      # ilk vuran oyuncu oldu
		_kb_devret(canli, true)
	elif asama == 0 and not o.ic and not canli.is_empty():
		for q in canli:
			var dx: float = o.px - q.x
			var dz: float = o.pz - q.z
			var d := maxf(0.001, sqrt(dx * dx + dz * dz))
			var y := Vector2(dx / d, dz / d)
			if d > (2.6 if kb else 6.0):
				o.zombi_yon._yol_iste = true
				var yl: Vector2 = o.zombi_yon.yol(q.x, q.z)      # çitin, evin çevresinden dolaşır
				if yl != Vector2.ZERO:
					y = yl
				for a in [0.0, 0.7, -0.7, 1.4, -1.4]:
					var u := y.rotated(a) * 2.1 * dt
					if o.zombi_yon._git(q, u.x, u.y):
						break
			q.fx = lerpf(q.fx, y.x, 0.2)
			q.fz = lerpf(q.fz, y.y, 0.2)
			q.mv = 1.0
			q.walk = float(q.walk) + dt * 6.0 * 1.5 / 1.25
		var l: Dictionary = canli[0]
		for q in canli:
			if Vector2(q.x - o.px, q.z - o.pz).length() < Vector2(l.x - o.px, l.z - o.pz).length():
				l = q
		yak_t += dt
		if Vector2(l.x - o.px, l.z - o.pz).length() < (3.4 if kb else 8.0) or yak_t > 40.0:   # yolu kapandıysa da takılı kalmasın
			yak_t = 0.0
			if kb:
				_kb_devret(canli, false)
				return
			asama = 1
			konus_t = 2.8
			for q in canli:
				q.mv = 0.0
			o.hud.yukselen(l.x, l.z, RLINES[randi() % RLINES.size()], Color("#ffe9b0"), 2.3)
			o.ipucu("“%s”" % "Dur!")
	elif asama == 1 and not canli.is_empty():
		konus_t -= dt
		if konus_t <= 0.0:
			for q in canli:
				q.ai = "hostile"
				q.cd = 0.7
			asama = 2
			yak_t = 0.0
			o.hud.duyur("Saldırıyorlar!", "", 1.2)
	elif asama == 2:
		yak_t += dt
		if yak_t > 15.0:      # bir yere sıkışan varsa yolu olan bir yere al
			yak_t = 0.0
			for q in canli:
				if Vector2(q.x - o.px, q.z - o.pz).length() > 7.0 and o.zombi_yon.yol(q.x, q.z) == Vector2.ZERO:
					for i in 40:
						var y := Vector2(o.px, o.pz) + Vector2.from_angle(randf() * TAU) * randf_range(12.0, 16.0)
						if _tut(y.x, y.y) and o.zombi_yon.yol(y.x, y.y) != Vector2.ZERO:
							q.x = y.x
							q.z = y.y
							break
	_kara_bayrak(dt)
	# yeni baskın zamanlayıcısı
	if not grp.is_empty() or o.ic or Oturum.kapali(o.bolge) or o.bolge == "hapishane" or o.bolge in ["inis", "kurtbeli"]:
		return
	if o.bolge == "sessiz_vadi" and Vector2(60.0 - o.px, 115.0 - o.pz).length() < 38.0:
		t = maxf(t, 30.0)
		return
	t -= dt
	if t < 3.0:
		o.zombi_yon._yol_iste = true
	if t <= 0.0:
		t = (110.0 + randf() * 130.0) if basla() else 15.0
