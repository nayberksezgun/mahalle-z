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


func kur(oyun: Node3D) -> void:
	o = oyun
	t = 50.0 + randf() * 50.0


func _tut(x: float, z: float) -> bool:
	return o.bos_mu(x, z, 0.3) and not o.denizde(x, z) and x > 2.0 and z > 2.0 and x < o.R2 / 2.0 - 2.0 and z < o.R2 / 2.0 - 2.0


func basla() -> bool:
	var lv: int = o.lvl
	var n := 1 + (1 if lv >= 8 else 0) + (1 if lv >= 16 else 0)
	sayac += 1
	var gid := "raid%d" % sayac
	var g := {"al": true, "t0": 1.0e12, "uyeler": [], "bayrak": "raid_ok", "ad": "Yabancılar"}
	o.zombi_yon.grup[gid] = g
	var k := 0
	var tr := 0
	while k < n and tr < 120:
		tr += 1
		var a := randf() * TAU
		var x: float = o.px + cos(a) * (16.0 + k)
		var z: float = o.pz + sin(a) * (16.0 + k)
		if not _tut(x, z):
			continue
		var q: Dictionary = o.zombi_yon.yarat_insan(x, z, false, gid, 1)
		var hp := float(roundi(8.0 + lv * 1.6))
		q.hp = hp
		q.max = hp
		q.dmg = roundi(8.0 + lv * 0.7)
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


func kare(dt: float) -> void:
	if o.olu or o.get_tree().paused:
		return
	var canli: Array = grp.filter(func(q): return o.zombi_yon.liste.has(q))
	if grp.size() > 0 and canli.is_empty():
		grp = []
		asama = 0
	elif asama == 0 and not o.ic and not canli.is_empty():
		for q in canli:
			var dx: float = o.px - q.x
			var dz: float = o.pz - q.z
			var d := maxf(0.001, sqrt(dx * dx + dz * dz))
			if d > 6.0:
				var nx: float = q.x + dx / d * 1.5 * dt
				var nz: float = q.z + dz / d * 1.5 * dt
				if _tut(nx, nz):
					q.x = nx
					q.z = nz
			q.fx = dx / d
			q.fz = dz / d
			q.mv = 1.0
			q.walk = float(q.walk) + dt * 6.0 * 1.5 / 1.25
		var l: Dictionary = canli[0]
		if Vector2(l.x - o.px, l.z - o.pz).length() < 8.0:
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
			o.hud.duyur("Saldırıyorlar!", "", 1.2)
	# yeni baskın zamanlayıcısı
	if not grp.is_empty() or o.ic or o.bolge.begins_with("hapis_") or o.bolge == "hapishane" or o.bolge in ["inis", "kurtbeli"]:
		return
	if o.bolge == "sessiz_vadi" and Vector2(60.0 - o.px, 115.0 - o.pz).length() < 38.0:
		t = maxf(t, 30.0)
		return
	t -= dt
	if t <= 0.0:
		t = (110.0 + randf() * 130.0) if basla() else 15.0
