extends Node
## Açılış sonrası: rotor sesine akan zombi sürüsü, sonra Murat yetişir (web: ambStart / spawnMurat / ambTick / ambTalk).

const KARAKTER := preload("res://kodlar/karakter.gd")

var o: Node3D
var ph := -1          # -1 yok, 0 sürü, 1 Murat savaşıyor, 2 konuşuyor, 4 takip
var t := 0.0
var q := 0.0
var m: Dictionary = {}
var mk: Node3D
var mg: MeshInstance3D
var mx := 0.0
var mz := 0.0
var cd := 0.0
var yaw := 0.0


func kur(oyun: Node3D) -> void:
	o = oyun
	if o.bolge != "sessiz_vadi":
		return
	if int(o._bayrak.get("murF", 0)) == 0 and o._bayrak.has("pusuB"):
		basla(false)


func basla(yeni := true) -> void:
	if ph >= 0 or o.bolge != "sessiz_vadi":
		return
	o._bayrak["pusuB"] = 1
	ph = 0
	t = 0.0
	var n := 0
	var tr := 0
	if yeni:
		while n < 12 and tr < 80:
			tr += 1
			var a := randf() * TAU
			var r := 7.0 + randf() * 5.0
			var x: float = o.px + cos(a) * r
			var z: float = o.pz + sin(a) * r
			if not o.bos_mu(x, z, 0.3):
				continue
			var zq: Dictionary = o.zombi_yon.yarat(x, z, 5.0)
			zq["ch"] = true
			n += 1
		o.ipucu("Rotor sesi vadiyi uyandırdı. Hepsini vurmalıyım!")


func _zombi_yakin(r: float) -> bool:
	for z in o.zombi_yon.liste:
		if z.has("insan"):
			continue
		if Vector2(z.x - o.px, z.z - o.pz).length() < r:
			return true
	return false


func _murat_kur() -> void:
	var a0 := randf() * TAU
	mx = o.px + 15.0
	mz = o.pz
	for i in 40:
		var a := a0 + i * 0.31
		var xx: float = o.px + cos(a) * 15.0
		var zz: float = o.pz + sin(a) * 15.0
		if o.bos_mu(xx, zz, 0.4):
			mx = xx
			mz = zz
			break
	mk = KARAKTER.new()
	o.add_child(mk)
	mk.ten = Color("#c89878")
	mk.sac = Color("#2a2018")
	mk.kur("m", "murat", false, true)
	mk.tool_id = "zipkinAtici"
	mk.gun_a = 0.75
	mk.poz()
	mg = MeshInstance3D.new()
	mg.mesh = Modeller._meshler_ham.get("shadow")
	mg.material_override = o._golge_mat(0.35)
	o.add_child(mg)
	mk.position = Vector3(mx, 0, mz)
	mg.position = Vector3(mx, 0, mz)
	m = {"id": "murat_f", "ad": "MURAT", "x": mx, "z": mz, "yaw": 0.0, "node": mk, "golge": mg, "ln": [], "kamp": true, "gorlar": []}
	ph = 1
	t = 0.0
	o.hud.yukselen(mx, mz, "Dayan! Geliyorum!", Color("#ffe9b0"), 2.3)


func _git(hx: float, hz: float, sp: float, dt: float) -> void:
	var dx := hx - mx
	var dz := hz - mz
	var d := maxf(0.001, sqrt(dx * dx + dz * dz))
	var nx := mx + dx / d * sp * dt
	var nz := mz + dz / d * sp * dt
	if o.bos_mu(nx, nz, 0.25):
		mx = nx
		mz = nz
	elif o.bos_mu(nx, mz, 0.25):
		mx = nx
	elif o.bos_mu(mx, nz, 0.25):
		mz = nz
	else:
		mx += (dz / d) * sp * dt * 0.6
		mz += (-dx / d) * sp * dt * 0.6
	mk.move = 1.0
	mk.walk += dt * 6.0 * sp / 1.25
	yaw = lerp_angle(yaw, atan2(dx, dz), minf(1.0, dt * 8.0))


func kare(dt: float) -> void:
	if ph < 0 or o.olu or o.get_tree().paused or o.ic:
		return
	t += dt
	var hp_min: float = o.can_max() * 0.28
	if o.can < hp_min:
		o.can = hp_min
	if ph == 0:
		var top: int = int(o.mag) + int(o.envanter.get("sarjor", 0)) * 8 + int(o.envanter.get("mermi", 0))
		if top <= 5:
			q += dt
		if q > 0.3 or t > 75.0:
			_murat_kur()
		return
	if m.is_empty():
		return
	mk.move = 0.0
	# en yakın zombiyi vur (sapan, 0.85 sn)
	cd -= dt
	var best: Dictionary = {}
	var bd := 1.0e9
	for z in o.zombi_yon.liste:
		if z.has("insan"):
			continue
		var d := Vector2(z.x - mx, z.z - mz).length()
		if d < bd:
			bd = d
			best = z
	if not best.is_empty() and bd < 14.0 and cd <= 0.0:
		cd = 0.85
		o.zombi_yon.hasar_ver(best, 9.0)
		yaw = atan2(best.x - mx, best.z - mz)
	var gx: float = o.px - mx
	var gz: float = o.pz - mz
	var gd := maxf(0.001, sqrt(gx * gx + gz * gz))
	var near := _zombi_yakin(12.0)
	var want := 6.0 if near else 2.3
	if ph == 4:
		want = 3.2
		if Vector2(60.0 - mx, 102.0 - mz).length() < 18.0 or Vector2(60.0 - o.px, 102.0 - o.pz).length() < 24.0:
			_temizle()
			return
	if gd > 40.0:
		mx = o.px - o.fx * 2.0
		mz = o.pz - o.fz * 2.0
	elif gd > want:
		_git(o.px, o.pz, 3.4, dt)
	if ph == 1 and ((not near and gd <= 3.0) or (t > 90.0 and gd <= 3.0)):
		ph = 2
		_konus()
	if m.has("node"):
		mk.position = Vector3(mx, 0, mz)
		mg.position = Vector3(mx, 0, mz)
		mk.yaw = yaw
		mk.poz()
		m["x"] = mx
		m["z"] = mz
		m["yaw"] = yaw


func _konus() -> void:
	var pn: String = str(Oturum.ad).to_upper()
	var L := [
		["MURAT", "Helikopter sesini duyunca bizi kurtarmaya geldiler sandım! Bu vadiye sıkışıp kaldık, kimse gelmiyordu."],
		["MURAT", "Ama sen tek başınasınmış. Yaşıyorsun, o yeter. Rotor sesi kampa kadar geldi, bütün zombiler buraya aktı."],
		[pn, "Tabancam vardı… ama mermim bitti. Hepsi üstüme geldi."],
		["MURAT", "Kimsin sen? Nereden geldin?"],
		[pn, "Kardeşim Atlas bu vadide kayboldu. Bir pilota yalvardım, beni helikopterle buraya bıraktı. Onu arıyorum."],
		["MURAT", "Atlas mı… Bilmiyorum. Ama kız kardeşim Elif de kayıp. Annem kuzeydeki kampta."],
		["MURAT", "Birlikte gidelim, yalnız bırakmam seni. Al şu mızrağı, Elif’i ararken lazım olur."],
	]
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(L, func() -> void:
		o._bayrak["murF"] = 1
		if not o._alet_var("mizrak"):
			o.aletler.append({"id": "mizrak", "dur": float(o.ALETLER["mizrak"].max)})
			o.ipucu("Murat sana bir mızrak verdi.")
		o.xp_ekle(40)
		ph = 4
		t = 0.0
		o.hud.duyur("Yeni görev: Elif", "Kuzeydeki kampa git. Murat’ın kız kardeşi kayıp.", 4.6)
		o.dg_goster()
		o.npc_yon._son())


func _temizle() -> void:
	if mk != null:
		mk.queue_free()
		mg.queue_free()
	m = {}
	ph = -1
	o._bayrak["murF"] = 1
