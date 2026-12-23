extends Node
## Hayatta Kalanlar Kampı, Zeynep'in işleri bittikçe büyür: çadır, askı, siper, bostan, kule... (yalnız Sessiz Vadi)
## Bitmiş işler _bayrak["zk"] = [iş sırası]; Elif dönünce salıncak, altı iş bitince ışık dizisi. Modeller: uretim-araclari/kamp_model.py
const GLB := "res://varliklar/kamp_buyume.glb"
const INSAAT := preload("res://kodlar/insaat.gd")
const KARAKTER := preload("res://kodlar/karakter.gd")
const SURE := 5.0
## iş -> [model, x, z, dönüş, yarı en, yarı boy, katı mı, duyuru]
const YAPI := {
	0: ["kbRevir", 60.6, 107.6, 0.0, 1.45, 1.15, true, "Revir çadırı kuruldu"],
	1: ["kbAski", 57.6, 111.4, 0.0, 1.2, 0.35, true, "Balık askısı kuruldu"],
	2: ["kbSiper", 63.3, 126.1, 0.0, 1.35, 0.3, true, "Kapıya demir siper kondu"],
	3: ["kbBostan", 65.2, 121.2, 0.0, 1.55, 1.1, true, "Kampın bostanı ekildi"],
	4: ["kbKule", 67.6, 108.6, 0.0, 1.0, 0.95, true, "Nöbet kulesi yenilendi"],
	5: ["kbKundura", 60.6, 112.4, 0.0, 0.8, 0.35, true, "Kundura tezgâhı açıldı"],
	"elif": ["kbSalincak", 56.0, 117.6, 0.35, 1.05, 0.3, true, "Elif’e salıncak yapıldı"],
	"isik": ["kbIsik", 60.0, 114.2, 0.0, 0.0, 0.0, false, "Kampın ışıkları yandı"],
}
## Büyüyen kampa gelenler: iş -> [kimlik, ad, x, z, bakış, cinsiyet, meslek, sözler]
const GELEN := {
	0: ["selma", "HEMŞİRE SELMA", 60.7, 109.5, 0.0, "f", "dok", ["Üç gün yürüdüm. Uzaktan ateşinizi gördüm.", "Çadır küçük ama temiz. Yeter.", "Bandajları ben kaynatıyorum, merak etme."]],
	4: ["yunus", "BEKÇİ YUNUS", 66.3, 110.7, 0.0, "m", "ask", ["Kuleden köprüye kadar görünüyor.", "Bir şey gelirse çanı çalarım.", "Geceleri gözümü yoldan ayırmıyorum."]],
}
var o: Node3D
var _kurulu := {}
var _yukselen: Array = []      # [malzemeler, t]
var _sal: Node3D
var _isik_m: ShaderMaterial
var _t := 0.0
var _bek := 0.5


func kur(oyun: Node3D) -> void:
	o = oyun
	if o.bolge != "sessiz_vadi" or not ResourceLoader.exists(GLB):
		return
	Modeller.glb_ekle(GLB)
	for k in bitenler():
		_koy(k, false)


## Bitmiş işler. Eski kayıtta yalnız kaç iş yapıldığı yazılı
func bitenler() -> Array:
	var b: Dictionary = o._bayrak
	if not b.has("zk"):
		b["zk"] = range(mini(int(b.get("zq", 0)), 6))
	var L: Array = b.zk.map(func(q): return int(q))
	if int(b.get("elf", 0)) >= 3:
		L.append("elif")
	if L.filter(func(q): return q is int).size() >= 6:
		L.append("isik")
	return L


## Zeynep'in bir işi bitti (kamp.gd)
## Kampa zombi yaklaşınca Yunus çanı çalar ve yönü söyler
const KAMP := Vector2(61.5, 116.0)
var _can_t := 0.0


func _can_bak(dt: float) -> void:
	_can_t -= dt
	if _can_t > 0.0:
		return
	_can_t = 0.5
	if not _kurulu.has(4) or o.ic or o.olu or o.get_tree().paused:
		return
	var u := KAMP.distance_to(Vector2(o.px, o.pz))
	if u > 60.0:
		return
	for z in o.zombi_yon.liste:
		var v := Vector2(z.x, z.z) - KAMP
		if z.has("insan") or v.length() > 17.0:
			continue
		_can_t = 45.0
		Ses.cal("kuleCani", clampf(1.1 - u / 60.0, 0.12, 0.9))
		var yon: String = ("Doğudan" if v.x > 0.0 else "Batıdan") if absf(v.x) > absf(v.y) else ("Güneyden" if v.y > 0.0 else "Kuzeyden")
		if u < 24.0:
			o.hud.yukselen(GELEN[4][2], GELEN[4][3], yon + " geliyorlar!", Color("#ffe9b0"), 2.6)
		o.ipucu("Kampın çanı çalıyor. %s zombi geliyor!" % yon)
		return


func is_bitti(i: int) -> void:
	bitenler()
	var L: Array = o._bayrak.zk
	if not L.any(func(q): return int(q) == i):
		L.append(i)


func _process(dt: float) -> void:
	if o == null or o.bolge != "sessiz_vadi":
		return
	_t += dt
	_can_bak(dt)
	_bek -= dt
	if _bek <= 0.0 and not o.get_tree().paused and not o.ic and not o.olu:
		_bek = 1.0
		for k in bitenler():
			if not _kurulu.has(k) and _yukselen.is_empty():
				_koy(k, true)
				break
	for i in range(_yukselen.size() - 1, -1, -1):
		var q: Array = _yukselen[i]
		q[1] += dt
		var u := clampf(q[1] / SURE, 0.0, 1.0)
		for m in q[0]:
			m.set_shader_parameter("ins_p", u)
		if int(q[1] / 0.45) != int((q[1] - dt) / 0.45) and Vector2(o.px - 60.0, o.pz - 114.0).length() < 14.0:
			Ses.cal("chop" if int(q[1] / 0.45) % 3 else "place", 0.35)
		if u >= 1.0:
			var mi: MeshInstance3D = q[2]
			for s in mi.mesh.get_surface_count():
				mi.set_surface_override_material(s, null)
			_yukselen.remove_at(i)
	if _sal != null:
		var y: float = 0.32 if Vector2(o.px - YAPI["elif"][1], o.pz - YAPI["elif"][2]).length() < 12.0 else 0.0
		_sal.rotation.x = sin(_t * 1.9) * y * (0.7 + 0.3 * sin(_t * 0.23))
	if _isik_m != null:
		var g: float = o._gece()
		_isik_m.set_shader_parameter("emit", (0.15 + 0.85 * g) * (0.93 + 0.07 * sin(_t * 5.0) * sin(_t * 3.1)))


func _koy(k: Variant, yavas: bool) -> void:
	if _kurulu.has(k) or not YAPI.has(k):
		return
	var Y: Array = YAPI[k]
	var t := Transform3D(Basis(Vector3.UP, Y[3]), Vector3(Y[1], 0.0, Y[2]))
	var mi: MeshInstance3D = o._tek(Y[0], t, Color(0.95, 0.94, 0.9), 0.0, true)
	_kurulu[k] = mi
	if mi == null:
		return
	Modeller.golge_ek(mi, Y[0])
	if Y[4] > 0.0:
		o.bitki_temizle(Y[1], Y[2], Y[3], Y[4], Y[5])
		for n in o.dugumler:   # yerindeki ağaç, kaya, hurda kalkar
			if absf(n.x - Y[1]) < Y[4] + 0.6 and absf(n.z - Y[2]) < Y[5] + 0.6 and not n.has("yok"):
				if n.alive:
					_engel(n.x, n.z, 0.35, 0.35, 0.0, 0)
				n.alive = false
				n["yok"] = true
		for p in o.toplananlar:
			if p.alive and absf(p.x - Y[1]) < Y[4] and absf(p.z - Y[2]) < Y[5]:
				p.alive = false
				p["yok"] = true
	if Y[6]:
		_engel(Y[1], Y[2], Y[4], Y[5], Y[3], 1)
		if not o.bos_mu(o.px, o.pz, 0.25) and not o.ic:
			o._serbest_yer()
	if str(k) == "elif":
		_sal = o._tek("kbSalincakT", Transform3D(Basis(Vector3.UP, Y[3]), Vector3(Y[1], 1.86, Y[2])), Color(0.95, 0.94, 0.9), 0.0, true)
	if str(k) == "isik":
		var l: MeshInstance3D = o._tek("kbIsikL", t, Color.WHITE, 0.95, true)
		_isik_m = l.mesh.surface_get_material(0)
	if GELEN.has(k):
		_gelen(GELEN[k])
	o._gorunurluk(true)
	if yavas:
		var L: Array = []
		var H: float = maxf(0.3, mi.mesh.get_aabb().end.y)
		for s in mi.mesh.get_surface_count():
			var m: ShaderMaterial = (mi.mesh.surface_get_material(s) as ShaderMaterial).duplicate()
			m.shader = INSAAT._golgelendirici()
			m.set_shader_parameter("ins_h", H)
			m.set_shader_parameter("ins_p", 0.0)
			mi.set_surface_override_material(s, m)
			L.append(m)
		_yukselen.append([L, 0.0, mi])
		o.hud.duyur("Kamp büyüyor", str(Y[7]) + (". %s geldi." % str(GELEN[k][1]).capitalize() if GELEN.has(k) else "."), 3.6)
		Oturum.titre(30, 0.4)


func _engel(x: float, z: float, hx: float, hz: float, r: float, v: int) -> void:
	var c := cos(r)
	var s := sin(r)
	var rad := maxf(hx, hz) + 0.3
	for j in range(floori((z - rad) * 2.0), ceili((z + rad) * 2.0)):
		for i in range(floori((x - rad) * 2.0), ceili((x + rad) * 2.0)):
			var dx := (i + 0.5) / 2.0 - x
			var dz := (j + 0.5) / 2.0 - z
			if absf(dx * c - dz * s) <= hx + 0.05 and absf(dx * s + dz * c) <= hz + 0.1 and i >= 0 and j >= 0 and i < o.R2 and j < o.R2:
				o.engel[j * o.R2 + i] = v


func _gelen(g: Array) -> void:
	var k := KARAKTER.new()
	o.add_child(k)
	k.kur(g[5], g[6], false, true)
	var gl := MeshInstance3D.new()
	gl.mesh = Modeller._meshler_ham.get("shadow")
	gl.material_override = o._golge_mat(0.35)
	o.add_child(gl)
	k.position = Vector3(g[2], 0, g[3])
	k.yaw = g[4]
	k.poz()
	gl.position = k.position
	o.npc_yon.liste.append({"id": g[0], "ad": g[1], "x": g[2], "z": g[3], "yaw": g[4], "node": k, "golge": gl, "ln": [], "kamp": true, "gorlar": [], "soz": g[7]})


## Selma ve Yunus'la konuşma (kamp.gd konus). Selma günde bir kez yarayı sarar
func konus(n: Dictionary, dlg, son: Callable) -> void:
	var i := int(o._bayrak.get("ks_" + n.id, 0))
	o._bayrak["ks_" + n.id] = i + 1
	if n.id == "selma" and o.can < o.can_max() * 0.85 and int(o._bayrak.get("selmaG", -1)) != o.gun:
		dlg.soyle(n.ad, "Dur, kolunu göreyim. Bunu sarmadan bırakmam.", [["Sağ ol", func() -> void:
			o._bayrak["selmaG"] = o.gun
			o.can = o.can_max()
			o.kanama = 0.0
			o.zehir = 0.0
			Ses.cal("sargi", 0.8)
			o.hud.yukselen(o.px, o.pz, "CAN DOLDU", Color("#8fe06a"), 2.3)
			son.call()], ["Gerek yok", son]], son)
		return
	dlg.soyle(n.ad, str(n.soz[i % n.soz.size()]), [], son)
