extends Node
## Köpekler (web: mkDog / dogUpdate / petUpdate / dogInteract). Sokak köpeği yemekle güven kazanır, 100 olunca sahiplenir.
## Sahip olunan köpek _bayrak["kopek"] içinde saklanır; takip eder, zombileri ısırır, 4 gün aç kalırsa gider.

const DOGB := [
	{"n": "Sokak köpeği", "b": "#bc8a44", "l": "#d8a860", "d": "#8a622c", "sz": 1.0},
	{"n": "Siyah-beyaz", "b": "#2c2c30", "l": "#e8e6e0", "d": "#1a1a1e", "sz": 1.0},
	{"n": "Kangal", "b": "#c9a870", "l": "#dcc490", "d": "#2e2a26", "sz": 1.2},
	{"n": "Kurt tipi", "b": "#7c7e82", "l": "#b4b6ba", "d": "#4a4c50", "sz": 1.12},
	{"n": "Tüylü ufaklık", "b": "#6a4528", "l": "#d8c098", "d": "#463018", "sz": 0.78},
]
const DNAMES := ["Pamuk", "Karabaş", "Boncuk", "Duman", "Paşa", "Fındık", "Çomar", "Zeytin", "Kömür", "Bulut"]
const DFOOD := {"pBalik": 0.6, "pHamsi": 0.6, "pIstavrit": 0.6, "pCipura": 0.6, "pPalamut": 0.6, "pLufer": 0.6, "konserve": 25.0,
	"balik": 0.4, "hamsi": 0.4, "istavrit": 0.4, "cipura": 0.4, "palamut": 0.4, "lufer": 0.4, "mantar": 10.0, "etPis": 0.6, "etCig": 0.4, "pYumurta": 0.6}
const FOOD_F := {"pBalik": 40, "pHamsi": 25, "pIstavrit": 30, "pCipura": 35, "pPalamut": 40, "pLufer": 45, "balik": 20, "hamsi": 12, "istavrit": 15, "cipura": 18, "palamut": 20, "lufer": 22, "etPis": 50, "etCig": 25, "pYumurta": 22}

var o: Node3D
var liste: Array = []     # sahipsiz köpekler
var pet: Dictionary = {}
var _cik_t := 0.0


func kur(oyun: Node3D) -> void:
	o = oyun
	if o.bolge in ["inis", "kurtbeli", "tesis"]:
		return
	var sv: Dictionary = o._bayrak.get("kopek", {})
	if not sv.is_empty():
		var p := _yarat(float(o.px) - 1.5, float(o.pz) + 1.5, int(sv.tip), int(sv.ton))
		p["pet"] = true
		p["ad"] = str(sv.ad)
		p["trust"] = 100.0
		p["fed"] = int(sv.get("fed", o.gun))
		p["st"] = "pet"
		pet = p
	elif not o.bolge.begins_with("hapis"):   # hapishane içinde başıboş köpek yok
		var n := 1 + (1 if randf() < 0.4 else 0)
		for i in n:
			for deneme in 20:
				var a := randf() * TAU
				var r := 9.0 + randf() * 13.0
				var x: float = o.px + cos(a) * r
				var z: float = o.pz + sin(a) * r
				if o.bos_mu(x, z, 0.4) and not o.suda_mi(x, z):
					liste.append(_yarat(x, z, _tip(), randi() % 3))
					break


func _tip() -> int:
	var r := randf() * 100.0
	return 0 if r < 35.0 else (1 if r < 58.0 else (4 if r < 76.0 else (2 if r < 92.0 else 3)))


func _yarat(x: float, z: float, tip: int, ton: int) -> Dictionary:
	var T: Dictionary = DOGB[tip]
	var tn: float = [0.88, 1.0, 1.12][ton]
	var H: Dictionary = Modeller.hayvan("kopek%d" % tip, Color(tn, tn, tn))
	var kok: Node3D = H.kok
	kok.scale = Vector3.ONE * float(T.sz)
	o.add_child(kok)
	Modeller.golge_tak(kok)
	var g := MeshInstance3D.new()
	g.mesh = Modeller._meshler_ham.get("shadow")
	g.material_override = o._golge_mat(0.35)
	g.scale = Vector3.ONE * 0.7 * float(T.sz)
	o.add_child(g)
	return {"x": x, "z": z, "fx": 0.0, "fz": 1.0, "tip": tip, "ton": ton, "trust": 0.0, "walk": randf() * 6.0, "mv": 0.0,
		"t": randf() * 9.0, "st": "idle", "tm": 1.0 + randf() * 3.0, "tx": x, "tz": z, "wag": 0.0,
		"kok": kok, "govde": H.g, "bas": H.b, "bas_y": H.by, "kuyruk": H.k, "bac": H.bac, "golge": g, "bite": 0.0, "ad": ""}


## Bir eşyanın içinde kaldıysa en yakın boş yere çıkar
func _cikar(d: Dictionary) -> void:
	if o.ic or o.bos_mu(d.x, d.z, 0.3):
		return
	for i in range(1, 160):
		var p := Vector2(d.x, d.z) + Vector2.from_angle(i * 0.8) * (0.25 + i * 0.03)
		if o.bos_mu(p.x, p.y, 0.32) and not o.suda_mi(p.x, p.y):
			d.x = p.x
			d.z = p.y
			return


## Hedefe yürür; önü kapalıysa bir süre yandan dolaşır
func _git(d: Dictionary, tx: float, tz: float, sp: float, dt: float) -> void:
	var x0: float = d.x
	var z0: float = d.z
	d["dolT"] = float(d.get("dolT", 0.0)) - dt
	if d.dolT > 0.0:
		var h := Vector2(tx - x0, tz - z0).rotated(float(d.dolA)).normalized() * 2.0
		_adim(d, x0 + h.x, z0 + h.y, sp, dt)
	else:
		_adim(d, tx, tz, sp, dt)
	if d.mv > 0.0 and Vector2(d.x - x0, d.z - z0).length() < sp * dt * 0.35:
		d["tak"] = float(d.get("tak", 0.0)) + dt
		if d.tak > 0.25:
			d["tak"] = 0.0
			d["dolT"] = 0.5 + randf() * 0.6
			d["dolA"] = (1.3 + randf() * 0.7) * (1.0 if randf() < 0.5 else -1.0)
	else:
		d["tak"] = 0.0


func _adim(d: Dictionary, tx: float, tz: float, sp: float, dt: float) -> void:
	var dx := tx - float(d.x)
	var dz := tz - float(d.z)
	var ln := maxf(0.001, sqrt(dx * dx + dz * dz))
	if ln < 0.08:
		d.mv = 0.0
		return
	var st := minf(ln, sp * dt)
	var nx: float = d.x + dx / ln * st
	var nz: float = d.z + dz / ln * st
	if o.bos_mu(nx, nz, 0.3) and not o.suda_mi(nx, nz):
		d.x = nx
		d.z = nz
	elif o.bos_mu(nx, d.z, 0.3) and not o.suda_mi(nx, d.z):
		d.x = nx
	elif o.bos_mu(d.x, nz, 0.3) and not o.suda_mi(d.x, nz):
		d.z = nz
	d.fx = dx / ln
	d.fz = dz / ln
	d.mv = 1.0
	d.walk = float(d.walk) + dt * 6.0 * sp / 1.25


func kare(dt: float) -> void:
	if o.olu:
		return
	_cik_t -= dt
	if _cik_t <= 0.0:
		_cik_t = 0.5
		for d in liste + ([] if pet.is_empty() else [pet]):
			_cikar(d)
	if not pet.is_empty():
		_pet_kare(pet, dt)
	for d in liste.duplicate():
		_vahsi_kare(d, dt)
	for d in liste:
		_ciz(d, dt)
	if not pet.is_empty():
		_ciz(pet, dt)


func _vahsi_kare(d: Dictionary, dt: float) -> void:
	d.t = float(d.t) + dt
	var dx: float = o.px - d.x
	var dz: float = o.pz - d.z
	var dist := maxf(0.001, sqrt(dx * dx + dz * dz))
	var shy: bool = d.trust < 35.0
	var hareket: bool = o.mv > 0.2
	var still: bool = o.egiliyor and not hareket
	d.mv = 0.0
	d.wag = 0.0
	if d.st == "eat":
		d.tm = float(d.tm) - dt
		d.wag = 9.0
		if d.tm <= 0.0:
			d.st = "idle"
		return
	var spook := false
	if shy:
		if o.egiliyor:
			spook = dist < 1.3 or (dist < 2.6 and o.mv > 0.5 and randf() < dt * 0.5)
		else:
			spook = dist < 3.2 or (dist < 7.0 and o.mv > 0.5 and not still)
	else:
		spook = dist < 1.4 and o.mv > 0.8
	if spook and d.st != "flee":
		d.st = "flee"
		d.tm = 2.5 + randf() * 2.0
	if d.st == "flee":
		_git(d, d.x - dx / dist * 5.0, d.z - dz / dist * 5.0, 3.8, dt)
		d.tm = float(d.tm) - dt
		if d.tm <= 0.0 and dist > 9.0:
			d.st = "idle"
			d.tm = 2.0
		return
	if not shy and dist < 7.0 and dist > 1.7:
		_git(d, o.px, o.pz, 1.6 + (1.2 if dist > 4.0 else 0.0), dt)
		d.wag = 6.0 if dist < 3.0 else 0.0
		return
	if not shy and dist <= 1.7:
		d.wag = 7.0
		d.fx = lerpf(d.fx, dx / dist, minf(1.0, dt * 4.0))
		d.fz = lerpf(d.fz, dz / dist, minf(1.0, dt * 4.0))
		return
	d.tm = float(d.tm) - dt
	if d.st == "idle":
		if d.tm <= 0.0:
			var a := randf() * TAU
			var r := 2.0 + randf() * 5.0
			d.tx = d.x + cos(a) * r
			d.tz = d.z + sin(a) * r
			d.st = "walk"
			d.tm = 3.0 + randf() * 3.0
	else:
		_git(d, d.tx, d.tz, 1.15, dt)
		if d.tm <= 0.0 or Vector2(d.tx - d.x, d.tz - d.z).length() < 0.3:
			d.st = "idle"
			d.tm = 1.5 + randf() * 4.0
			d.mv = 0.0


func _pet_kare(d: Dictionary, dt: float) -> void:
	var hd: int = o.gun - int(d.fed)
	if hd >= 4:
		o.hud.duyur("%s küsüp gitti" % d.ad, "4 gündür aç. Yeniden beslersen döner.", 3.2)
		d.trust = 40.0
		d.st = "idle"
		d.tm = 2.0
		d.pet = false
		o._bayrak.erase("kopek")
		liste.append(d)
		pet = {}
		return
	if hd >= 3 and int(d.get("hgW", -1)) != o.gun:
		d.hgW = o.gun
		o.hud.duyur("%s acıktı" % d.ad, "3 gündür yemek yemedi. Beslemezsen yarın gidecek.", 3.2)
	d.t = float(d.t) + dt
	d.bite = maxf(0.0, float(d.bite) - dt)
	var dx: float = o.px - d.x
	var dz: float = o.pz - d.z
	var dist := maxf(0.001, sqrt(dx * dx + dz * dz))
	d.mv = 0.0
	d.wag = 0.0
	# en yakın zombi
	var zn = null
	var zd := 99.0
	for z in o.zombi_yon.liste:
		if z.get("insan", false) and z.get("konus", false):
			continue
		var q := Vector2(z.x - d.x, z.z - d.z).length()
		if q < zd:
			zd = q
			zn = z
	var tehdit: bool = zn != null and zd < 7.0 and (Vector2(zn.x - o.px, zn.z - o.pz).length() < 5.0 or zn.get("ch", false))
	if tehdit and dist < 12.0:
		if zd > 0.75:
			_git(d, zn.x, zn.z, 4.2, dt)
		else:
			d.fx = (zn.x - d.x) / zd
			d.fz = (zn.z - d.z) / zd
			if d.bite <= 0.0:
				d.bite = 1.25
				o.zombi_yon.hasar_ver(zn, 1.0)
				if randf() < 0.5:
					Ses.cal("growl", 0.6)
		return
	if dist > 28.0:
		d.x = o.px - o.fx * 2.0
		d.z = o.pz - o.fz * 2.0
	elif dist > 2.2:
		_git(d, o.px, o.pz, 3.4 if dist > 4.0 else 1.9, dt)
		d.wag = 4.0 if dist < 5.0 else 0.0
	else:
		d.wag = 6.0
		d.fx = lerpf(d.fx, dx / dist, minf(1.0, dt * 4.0))
		d.fz = lerpf(d.fz, dz / dist, minf(1.0, dt * 4.0))


func _ciz(d: Dictionary, dt: float) -> void:
	var kok: Node3D = d.kok
	kok.position = Vector3(d.x, 0, d.z)
	kok.rotation.y = atan2(d.fx, d.fz)
	d.golge.position = Vector3(d.x, 0, d.z)
	var bob: float = absf(sin(d.walk)) * 0.03 if d.mv > 0.0 else 0.0
	d.govde.position.y = bob
	d.bas.position.y = float(d.bas_y) + bob
	var bk := 0.0   # başını çevirir: beklerken etrafı koklar, ısırırken öne atılır
	if d.mv <= 0.0:
		bk = sin(float(d.t) * 0.7) * 0.35
	d.bas.rotation = Vector3(-0.5 if d.bite > 1.0 else (sin(d.walk * 2.0) * 0.06 if d.mv > 0.0 else 0.08 * sin(float(d.t) * 1.3)), bk, 0)
	var sn: float = sin(d.walk) * 0.8 if d.mv > 0.0 else 0.0
	for b in d.bac:
		b[0].rotation.x = sn * float(b[1])
	d.kuyruk.rotation.y = sin(float(d.t) * (14.0 if d.wag > 0.0 else 2.0)) * (0.7 if d.wag > 0.0 else 0.15)


# ------------------------------------------------------------ etkileşim
func yemek_id() -> String:
	for k in DFOOD:
		if int(o.envanter.get(k, 0)) > 0:
			return k
	return ""


func yakin():
	var best = null
	var bd := 1.9
	var hepsi: Array = liste.duplicate()
	if not pet.is_empty():
		hepsi.append(pet)
	for d in hepsi:
		var dd := Vector2(d.x - o.px, d.z - o.pz).length()
		if dd < bd:
			bd = dd
			best = d
	return best


func etiket(d: Dictionary) -> String:
	if d.get("pet", false):
		return "BESLE" if yemek_id() != "" and o.gun - int(d.fed) >= 1 else "OKŞA"
	return "YEM VER"


func etkilesim(d: Dictionary) -> void:
	if d.get("pet", false):
		var f := yemek_id()
		if f != "" and o.gun - int(d.fed) >= 1:
			o._al(f)
			d.fed = o.gun
			o._bayrak["kopek"]["fed"] = o.gun
			o.hud.yukselen(d.x, d.z, "♥ doydu", Color("#ff7a8a"), 1.3)
			o.ipucu("%s karnını doyurdu." % d.ad)
		else:
			o.hud.yukselen(d.x, d.z, "♥", Color("#ff7a8a"), 1.2)
		return
	var f2 := yemek_id()
	if f2 == "":
		o.ipucu("Köpeğe verecek yemeğin yok.")
		return
	o._al(f2)
	var gk: float = float(DFOOD[f2])
	var g: float = gk if gk > 1.0 else float(FOOD_F.get(f2, 20)) * gk
	d.trust = minf(100.0, float(d.trust) + g)
	d.st = "eat"
	d.tm = 2.0
	d.mv = 0.0
	Ses.cal("pick", 0.7)
	o.hud.yukselen(d.x, d.z, "♥ %d/100" % roundi(d.trust), Color("#ff7a8a"), 1.3)
	if d.trust >= 100.0:
		liste.erase(d)
		d.pet = true
		d.st = "pet"
		d.fed = o.gun
		d.ad = DNAMES[randi() % DNAMES.size()]
		o._bayrak["kopek"] = {"tip": d.tip, "ton": d.ton, "ad": d.ad, "fed": o.gun}
		pet = d
		o.hud.duyur("%s artık senin!" % d.ad, "", 3.0)
		o.ipucu("%s seni sahiplendi." % DOGB[int(d.tip)].n)
	else:
		o.ipucu("Güveni artıyor: %%%d" % roundi(d.trust))
