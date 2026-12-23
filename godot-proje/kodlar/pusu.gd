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
	# eski kayıt: Murat’la tanışılmış ama Hatice’yle henüz konuşulmamış
	if int(o._bayrak.get("murF", 0)) == 1 and not o._bayrak.has("ms") and int(o._bayrak.get("elfH", 0)) == 0 and int(o._bayrak.get("elf", 1)) == 1:
		o._bayrak["ms"] = 2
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
	var w: Vector2 = o.cit_yon.yol(mx, mz, hx, hz)
	var dx := w.x - mx
	var dz := w.y - mz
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
	if o.bolge != "sessiz_vadi" or o.olu or o.get_tree().paused or o.ic:
		return
	if ph < 0 and o._bayrak.has("inisBit") and int(o._bayrak.get("murF", 0)) == 0:
		_murat_kur()   # iniş alanından gelince Murat karşılar
		return
	if ph < 0:
		_yoldas(dt)
		return
	_kamp_murat_goster(false)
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
		["MURAT", "Rotor sesini duyunca kurtarmaya geldiler sandım."],
		[pn, "Kimse gelmiyor. Bir pilota para verdim, yalvardım, beni bıraktı."],
		["MURAT", "Yaşıyorsun, o yeter. Rotor sesi kampa kadar geldi, bütün zombiler buraya aktı. Neden geldin ki buraya?"],
		[pn, "Kardeşim Atlas bu vadide kayboldu. Onu arıyorum."],
		["MURAT", "Atlas mı… Bilmiyorum. Annem kuzeydeki kampta, belki o bilir."],
	]
	if o._bayrak.has("izSoz"):   # iniş alanındaki izleri gördüyse
		L.append([pn, "Aşağıdaki açıklıkta ayak izi gördüm. Senin miydi?"])
		L.append(["MURAT", "Benim. Kardeşim Elif kayıp, üç gecedir onu arıyorum."])
	else:
		L.append(["MURAT", "Benim de kardeşim kayıp. Elif. Üç gecedir onu arıyorum, aşağıdaki açıklığa kadar indim."])
	L.append(["MURAT", "Birlikte gidelim, yalnız bırakmam seni. Al şu mızrağı, Elif’i ararken lazım olur."])
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(L, func() -> void:
		o._bayrak["murF"] = 1
		if not o._alet_var("mizrak"):
			o.aletler.append({"id": "mizrak", "dur": float(o.ALETLER["mizrak"].max)})
			o.ipucu("Murat sana bir mızrak verdi.")
		o.xp_ekle(40)
		ph = -1
		o._bayrak["ms"] = 1
		o.hud.duyur("Yeni görev: Elif", "Murat’ı takip et, seni kampa götürüyor. Kız kardeşi kayıp.", 4.6)
		o.dg_goster()
		o.npc_yon._son())


func _temizle() -> void:
	if mk != null:
		mk.queue_free()
		mg.queue_free()
	m = {}
	mk = null
	ph = -1
	o._bayrak["murF"] = 1


# ------------------------------------------------------------ yoldaşlık
## _bayrak.ms: 1 kampa götürüyor, 2 kampta, 3 Elif izine götürüyor, 4 yaralı (baraka lazım), 5 barakada yatıyor, 6 bitti
var _takil := 0.0
var _son_uzak := 0.0
var _seslen := 0.0


func _ms() -> int:
	return int(o._bayrak.get("ms", 0))


func _kamp_murat() -> Dictionary:
	for n in o.npc_yon.liste:
		if n.id == "murat":
			return n
	return _saklanan


var _saklanan: Dictionary = {}


## Yanımızda bir Murat varken kamptaki ikizini sakla
func _kamp_murat_goster(g: bool) -> void:
	var n := _kamp_murat()
	if n.is_empty():
		return
	if g and not _saklanan.is_empty():
		o.npc_yon.liste.append(n)
		_saklanan = {}
	elif not g and _saklanan.is_empty():
		_saklanan = n
		o.npc_yon.liste.erase(n)
	n.node.visible = g
	n.golge.visible = g


func _murat_koy(x: float, z: float) -> void:
	if m.is_empty():
		_murat_kur()
		ph = -1
	mx = x
	mz = z
	_ciz()


func _ciz() -> void:
	mk.position = Vector3(mx, 0, mz)
	mg.position = Vector3(mx, 0, mz)
	mk.yaw = yaw
	mk.poz()


func _yanima() -> void:
	for i in 16:
		var a := i * 0.4
		var x: float = o.px + cos(a) * 1.8
		var z: float = o.pz + sin(a) * 1.8
		if o.bos_mu(x, z, 0.3):
			_murat_koy(x, z)
			return
	_murat_koy(o.px, o.pz)


## Önden yürür; geride kalırsan durup seni bekler
func _onden(hx: float, hz: float, dt: float) -> void:
	var gd := Vector2(o.px - mx, o.pz - mz).length()
	var hd := Vector2(hx - mx, hz - mz).length()
	_seslen -= dt
	if gd > 7.0 and Vector2(o.px - hx, o.pz - hz).length() > hd:
		yaw = lerp_angle(yaw, atan2(o.px - mx, o.pz - mz), minf(1.0, dt * 8.0))
		if _seslen <= 0.0 and gd < 30.0:
			_seslen = 6.0
			o.hud.yukselen(mx, mz, "Bu taraftan, bekliyorum!", Color("#ffe9b0"), 2.0)
		return
	if hd < 0.5:
		return
	_git(hx, hz, 2.9, dt)
	_takil += dt
	if _takil > 2.0:
		# ağaca / kayaya takıldıysa hedefe doğru boş bir noktaya atla
		if _son_uzak - hd < 1.0 and _son_uzak > 0.0:
			var w: Vector2 = o.cit_yon.yol(mx, mz, hx, hz)
			var yon := Vector2(w.x - mx, w.y - mz).normalized()
			for k in range(3, 14):
				var p := Vector2(mx, mz) + yon * minf(k * 0.5, hd)
				if o.bos_mu(p.x, p.y, 0.3):
					mx = p.x
					mz = p.y
					break
		_takil = 0.0
		_son_uzak = hd


func _ev() -> Dictionary:
	for y in o.insa_yon.yapilar:
		if y.k == "home" and not y.ic:
			return y
	return {}


func _sohbet(L: Array, son: Callable) -> void:
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(L, func() -> void:
		son.call()
		o.dg_goster()
		o.kaydet()
		o.npc_yon._son())


func _yaralan() -> void:
	var pn: String = str(Oturum.ad).to_upper()
	o.tod = 0.8
	mk.move = 0.0
	_sohbet([["MURAT", "Hava karardı… Bu karanlıkta iz seçilmiyor."], ["MURAT", "Ah! Bacağım! Keskin bir sac… Yürüyemiyorum doğru dürüst."], [pn, "Geri dönemeyiz. Elif dışarıda."], ["MURAT", "Bu halde seni de yavaşlatırım. Bir baraka kur, sabaha kadar yatayım. Al, çantamda bez var."]], func() -> void:
		o._bayrak["ms"] = 4
		o.ver("kumas", 4)
		o.hud.duyur("Yeni görev: Baraka kur", "10 odun, 4 dal, 4 kumaş, 3 taş. Odun için Taş Balta yap.", 5.0))


func _yatir(ev: Dictionary) -> void:
	var kenar := float(o.INSA.EV_YARI[clampi(int(ev.kul), 0, 2)].y) + 0.7
	mx = float(ev.x) + 0.9
	mz = float(ev.z) + kenar
	mk.move = 0.0
	_ciz()
	mk.rotation.x = -PI / 2.0
	mk.position.y = 0.2


func _yoldas(dt: float) -> void:
	var s := _ms()
	if s == 0 or s == 6 or o.kamp_yon == null:
		return
	var elf := int(o._bayrak.get("elf", 0))
	if elf >= 2:
		# Elif bulundu: Murat kampa döndü
		if elf == 3:
			_temizle()
			_kamp_murat_goster(true)
			o._bayrak["ms"] = 6
		return
	var km := _kamp_murat()
	if s == 2:
		if int(o._bayrak.get("elfH", 0)) == 1 and not km.is_empty():
			_kamp_murat_goster(false)
			_murat_koy(float(km.x), float(km.z))
			o._bayrak["ms"] = 3
			o.hud.duyur("Murat yol gösteriyor", "Onu takip et. Geride kalırsan bekler.", 3.8)
		return
	_kamp_murat_goster(false)
	if m.is_empty():
		_yanima()
	mk.move = 0.0
	if s == 1:
		if km.is_empty():
			return
		if o._bayrak.has("inisMur") and not o._bayrak.has("vadiSoz"):
			o._bayrak["vadiSoz"] = 1
			o.hud.duyur("Murat’ı takip et", "Seni kampa götürüyor. Kız kardeşi Elif kayıp.", 4.6)
		_onden(float(km.x), float(km.z), dt)
		if Vector2(float(km.x) - mx, float(km.z) - mz).length() < 1.6:
			_temizle()
			_kamp_murat_goster(true)
			o._bayrak["ms"] = 2
			o.dg_goster()
			return
	elif s == 3:
		var hx: float = o.kamp_yon.elif_x
		var hz: float = o.kamp_yon.elif_z
		_onden(hx, hz, dt)
		if Vector2(hx - mx, hz - mz).length() < 15.0 and Vector2(o.px - mx, o.pz - mz).length() < 7.0:
			_ciz()
			_yaralan()
			return
	elif s == 4:
		# topallayarak seni izler
		var gd := Vector2(o.px - mx, o.pz - mz).length()
		if gd > 30.0:
			_yanima()
		elif gd > 2.5:
			_git(o.px, o.pz, 2.1, dt)
		var ev := _ev()
		if not ev.is_empty() and Vector2(o.px - float(ev.x), o.pz - float(ev.z)).length() < 7.0:
			_yatir(ev)
			_sohbet([["MURAT", "Elin hızlıymış. Sağ ol… Şuraya uzanayım."], ["MURAT", "Sabah oldu mu sen devam et. Küçük izler uçak enkazına gidiyor. Ben burada beklerim."]], func() -> void:
				o._bayrak["ms"] = 5
				if o._gece() > 0.3:   # Murat'ın başında sabahı bekle
					o.uyku_yon.basla(Vector3(mx + 0.9, 0.0, mz + 0.1), true, func() -> void:
						o.sabah_ol()
						o.hud.duyur("Görev: Elif’i bul", "Sabah oldu. Küçük ayak izlerini izle.", 4.2), false)
				else:
					o.hud.duyur("Görev: Elif’i bul", "Sabah oldu. Küçük ayak izlerini izle.", 4.2))
			return
	elif s == 5:
		var e2 := _ev()
		if not e2.is_empty():
			_yatir(e2)
		return
	_ciz()
