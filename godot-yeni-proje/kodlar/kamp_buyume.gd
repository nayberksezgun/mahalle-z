extends Node
## Hayatta Kalanlar Kampı, Zeynep'in işleri bittikçe büyür: çadır, askı, siper, bostan, kule...
## Korkuteli, Panematikos ve Fabrika da görevler bittikçe değişir (BOLGE; modeller: uretim-araclari/bolge_model.py)
## Bitmiş işler _bayrak["zk"] = [iş sırası]; Elif dönünce salıncak, altı iş bitince ışık dizisi. Modeller: uretim-araclari/kamp_model.py
const GLB := "res://varliklar/kamp_buyume.glb"
const GLB2 := "res://varliklar/bolge_buyume.glb"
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
## bölge -> {görev (sonundaki harf aynı görevin öbür parçası): [model, x, z, dönüş, yarı en, yarı boy, katı mı, duyuru]}
const BOLGE := {
	"korkuteli": {
		"u0": ["kkBarikat", 12.6, 28.7, 1.5708, 1.25, 0.4, true, "Giriş barikatı onarıldı"],
		"u1.1": ["kkEczane", 16.4, 39.8, 0.0, 0.85, 0.4, true, "Gülay kapısının önüne tezgâh açtı"],
		"u1.2": ["kkBank", 16.6, 42.0, 0.0, 0.85, 0.3, true, "Alt mahalle yeniden sokağa çıkıyor"],
		"u2.3": ["kkCorba", 33.4, 20.6, 0.0, 1.0, 0.45, true, "Sokak lambaları yandı, meydanda kazan kaynıyor"],
		"u2.3a": ["kkLamba", 35.2, 22.6, 3.1416, 0.15, 0.15, true, ""], "u2.3b": ["kkLamba", 15.0, 41.2, 0.0, 0.15, 0.15, true, ""],
		"u2.3c": ["kkLamba", 9.8, 28.2, 0.0, 0.15, 0.15, true, ""],
	},
	"panematikos": {
		"u0": ["pnOyun", 54.4, 100.7, 0.0, 0.9, 0.9, false, "Çocuklar dışarı çıktı"],
		"u0.1": ["pnKuyu", 56.1, 93.9, 0.0, 0.7, 0.65, true, "Köyün kuyusu yeniden çalışıyor"],
		"u0.3": ["pnCamasir", 58.7, 101.6, 0.0, 1.3, 0.15, true, "Yeni battaniyeler ipte"],
		"u1.2": ["pnJen", 88.0, 73.9, 0.0, 0.75, 0.45, true, "Revire elektrik geldi"],
		"u1.2a": ["kkLamba", 93.8, 73.4, 0.0, 0.15, 0.15, true, ""], "u1.2b": ["kkLamba", 89.8, 75.4, 0.0, 0.15, 0.15, true, ""],
	},
	"fabrika": {
		"u0": ["fbAnten", 134.6, 44.4, 0.0, 0.5, 0.5, true, "Deniz’in anteni ayakta"],
		"u1": ["fbVaril", 113.2, 58.3, 0.0, 0.85, 0.5, true, "Yakıt varilleri doldu"],
		"u1.1": ["fbSandik", 122.4, 57.6, 0.0, 0.9, 0.55, true, "Depo malları geri geldi"],
		"u1.2": ["fbSiper", 116.4, 64.0, 0.0, 1.4, 0.35, true, "Avluya siper kuruldu"],
		"u1.3": ["fbAraba", 123.6, 59.7, 1.5708, 0.85, 0.45, true, "Yol arabası hazır"],
	},
}
const BASLIK := {"korkuteli": "Kasaba toparlanıyor", "panematikos": "Köy canlanıyor", "fabrika": "Fabrika güçleniyor"}
const BOLGE_GELEN := {
	"korkuteli": {
		"u1.2": ["serife", "ŞERİFE NİNE", 15.6, 42.7, 0.0, "f", "npc_hatice", ["Feneri getiren sen misin? Gözün karanlık görmesin.", "İki aydır komşunun sesini duymamıştım.", "Bu atkı Salih’e. Geceleri kapıda üşüyor."]],
		"u2.3": ["riza", "BAKKAL RIZA", 33.0, 21.6, 0.0, "m", "cif", ["Işık gelince dükkânı açasım geldi. Satacak bir şey yok ama olsun.", "Trafonun sesini duyunca ağladım, kimseye söyleme.", "Kaşığını kaybetme, yenisi yok."]],
	},
	"panematikos": {
		"u0": ["ela", "ELA", 53.5, 101.7, 0.6, "f", "npc_zeynep", ["Seksek biliyor musun? Taşı ben atarım.", "Yusuf amca senin için “iyi biri” dedi.", "Bu atın adı Rüzgâr. Isırmaz."]],
		"u0.3": ["can", "CAN", 56.4, 101.9, -0.5, "m", "npc_ali", ["Konservedeki mısırları ben yedim. Hepsini.", "Büyüyünce zil çalacağım, okulun zilini.", "Gece ses çıkarsa ona kadar sayıyoruz. Sonra geçiyor."]],
	},
	"fabrika": {
		"u1.2": ["nuri", "KAYNAKÇI NURİ", 115.0, 62.9, 0.0, "m", "ins", ["O gece kapıdaydım. Sen olmasan şimdi buralar sessizdi.", "Projektörü ben kaynattım. Yanıyor mu, yanıyor.", "Bora iyi adam değil. Ama sözünü tutar."]],
	},
}
const COCUK := ["ela", "can", "umut"]
## ışıklı ikiz model -> [ampulün yeri, hep yanar mı]
const ISIKLI := {"kkLamba": [Vector3(0, 2.3, 0.59), false], "fbSiper": [Vector3(0.05, 1.1, 0.9), false], "fbAnten": [Vector3.ZERO, true]}
var o: Node3D
var yapi: Dictionary = YAPI
var gelen: Dictionary = GELEN
var _kurulu := {}
var _yukselen: Array = []      # [malzemeler, t]
var _sal: Node3D
var _isiklar: Array = []        # [malzeme, hep yanar mı]
var _t := 0.0
var _bek := 0.5


func kur(oyun: Node3D) -> void:
	o = oyun
	if BOLGE.has(o.bolge):
		yapi = BOLGE[o.bolge]
		gelen = BOLGE_GELEN[o.bolge]
		Modeller.glb_ekle(GLB2)
	elif o.bolge == "sessiz_vadi":
		Modeller.glb_ekle(GLB)
	else:
		return
	for k in bitenler():
		_koy(k, false)


## Bitmiş işler. Eski kayıtta yalnız kaç iş yapıldığı yazılı
func bitenler() -> Array:
	var b: Dictionary = o._bayrak
	if o.bolge != "sessiz_vadi":
		return yapi.keys().filter(func(k): return int(o.gorev.get(o.on_ek() + str(k).rstrip("abc"), 0)) == 2)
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
	if o == null or not (o.bolge == "sessiz_vadi" or BOLGE.has(o.bolge)):
		return
	_t += dt
	if o.bolge == "sessiz_vadi":
		_can_bak(dt)
	_bek -= dt
	if _bek <= 0.0 and not o.get_tree().paused and not o.ic and not o.olu:
		_bek = 1.0
		for k in bitenler():
			if _kurulu.has(k):
				continue
			if str(yapi[k][7]) == "" or _yukselen.is_empty():     # sokak lambaları hep birlikte
				_koy(k, true)
				if str(yapi[k][7]) != "":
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
	for q in _isiklar:
		var g: float = o._gece()
		q[0].set_shader_parameter("emit", (1.0 if fmod(_t, 1.6) < 0.8 else 0.1) if q[1] else (0.15 + 0.85 * g) * (0.93 + 0.07 * sin(_t * 5.0) * sin(_t * 3.1)))


func _koy(k: Variant, yavas: bool) -> void:
	if _kurulu.has(k) or not yapi.has(k):
		return
	var Y: Array = yapi[k]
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
		_isiklar.append([l.mesh.surface_get_material(0), false])
	if ISIKLI.has(Y[0]) and Modeller.var_mi(Y[0] + "L"):
		var l2: MeshInstance3D = o._tek(Y[0] + "L", t, Color.WHITE, 0.95, true)
		if l2 != null:
			_isiklar.append([l2.mesh.surface_get_material(0), ISIKLI[Y[0]][1]])
		if not ISIKLI[Y[0]][1]:
			o.lamba_yon.ekle([{"x": Y[1], "z": Y[2], "m": 2, "i": 1, "uc": t * (ISIKLI[Y[0]][0] as Vector3), "t": t}])
	if o.bolge == "korkuteli" and str(k) == "u2.3":
		o.lamba_yon.elektrik()
	if gelen.has(k):
		_gelen(gelen[k])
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
		if str(Y[7]) != "":
			o.hud.duyur(BASLIK.get(o.bolge, "Kamp büyüyor"), str(Y[7]) + (". %s geldi." % str(gelen[k][1]).capitalize() if gelen.has(k) else "."), 3.6)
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
	if g[0] == "serife":
		k.tint = Color(0.86, 0.84, 1.02)
	k.kur(g[5], g[6], false, true)
	var gl := MeshInstance3D.new()
	gl.mesh = Modeller._meshler_ham.get("shadow")
	gl.material_override = o._golge_mat(0.35)
	o.add_child(gl)
	k.position = Vector3(g[2], 0, g[3])
	k.yaw = g[4]
	k.poz()
	gl.position = k.position
	if g[0] in COCUK:
		k.scale = Vector3.ONE * 0.62
		gl.scale = Vector3.ONE * 0.62
	o.npc_yon.liste.append({"id": g[0], "ad": g[1], "x": g[2], "z": g[3], "yaw": g[4], "node": k, "golge": gl, "ln": [], "kamp": true, "gorlar": [], "soz": g[7],
		"yuz": ("%s" if str(g[6]).begins_with("npc_") else KARAKTER.meslek_dosya(g[6])).replace("%s", str(g[6])) + ("_k" if g[5] == "f" else "_e")})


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
	if n.id == "riza" and o.aclik < 75.0 and int(o._bayrak.get("rizaG", -1)) != o.gun:
		dlg.soyle(n.ad, "Rengin solmuş. Bir kâse al, sıcak sıcak.", [["Eline sağlık", func() -> void:
			o._bayrak["rizaG"] = o.gun
			o.aclik = minf(100.0, o.aclik + 45.0)
			o.su = minf(100.0, o.su + 20.0)
			Ses.cal("eat", 0.8)
			o.hud.yukselen(o.px, o.pz, "TOK", Color("#8fe06a"), 2.3)
			son.call()], ["Sağ ol, tokum", son]], son)
		return
	dlg.soyle(n.ad, str(n.soz[i % n.soz.size()]), [], son)
