extends Node
## Zombiler: web'deki spawnZombie + zombi yapay zekası + vuruş + yağma (game.js).
## Zombi: yürüyen, yavaş, gece hızlanan. Görünce/duyunca kovalar, yakına gelince vurur.

const EFEKT := preload("res://kodlar/efekt.gd")
const KARAKTER := preload("res://kodlar/karakter.gd")
const MESLEK := ["itf", "dok", "ins", "ask", "cif", "isz"]
# web: LOOT.zombie (ağırlıklı tablo)
const YAGMA := [["tohum", 2], ["bosKonserve", 1], ["kumas", 3], ["konserve", 1], ["civi", 2], ["bandaj", 1], ["su", 1], ["pil", 0.45], ["telefon", 0.35]]

const SILAH := preload("res://kodlar/silah.gd")
var o: Node3D               # oyun.gd
var yeni_dovus := true      # kuşatma, arkadan vuruş, silah özellikleri (denge denemesi için kapatılabilir)
var _kus_t := 0.0
var _bulut: Array = []      # zehirlinin bıraktığı bulutlar [x, z, süre, sonraki duman]
var liste: Array = []       # canlılar
var olenler: Array = []     # düşme animasyonundakiler
var basladi := false
var son_dogma := 0.0
var _gurultu_ipucu := false
var olu := {}   # kamp id -> ölen üyelerin sıra numaraları (kayıt)
var grup := {}   # kamp grubu -> {al, t0, uyeler, bayrak, ad}
const KAMP_SOZ := ["Burası bizim! Defol!", "Yanlış yere geldin, yabancı.", "Çantanı bırak, belki yaşarsın."]
# web: camps.js 'pusu' (Sessiz Vadi 112,96): dört haydut, ikisi silahlı
var KAMPLAR: Array = []   # veri/kamplar.json (harita editöründen üretilir)


func kur(oyun: Node3D) -> void:
	o = oyun
	var f := FileAccess.open("res://veri/kamplar.json" if o.bolge == "sessiz_vadi" else "res://veri/%s_kamplar.json" % o.bolge, FileAccess.READ)
	if f != null:
		KAMPLAR = JSON.parse_string(f.get_as_text())
		for k in KAMPLAR:
			k["bayrak"] = o.on_ek() + str(k.bayrak)


var _sira_no := 0


# ---------------- doğma ----------------
func _bos(x: float, z: float) -> bool:
	return o.bos_mu(x, z, 0.3) and not o.denizde(x, z)


## Bölge zorluğu: hikâyede ilerledikçe zombiler ve haydutlar sertleşir
const ZORLUK := {"degirmendere": 2, "korkuteli": 2, "sarikaya": 3, "panematikos": 3, "belediye": 3, "sarnic": 3, "fabrika": 4, "kurt_deresi": 4, "sisli_koru": 4,
	"karanlik_koru": 4, "yaban_tepe": 4, "camlibel": 5, "burgaz": 5, "yesilkoy": 5}
## Haydutun seviyesi de bölge zorluğudur (vadi 1, Korkuteli 2, sonrası 3)
## tür: [can çarpanı, hız çarpanı, vuruş, tecrübe]
const TUR := {"normal": [1.0, 1.0, 9.0, 10], "kosan": [0.7, 1.75, 7.0, 14], "zirhli": [2.4, 0.8, 13.0, 22], "zehir": [1.1, 0.95, 6.0, 16],
	"surunen": [0.6, 0.62, 8.0, 12], "ciglik": [0.8, 1.15, 5.0, 20], "kiran": [3.4, 0.72, 20.0, 45]}
const TUR_AGIR := {
	1: {"normal": 76, "kosan": 11, "zehir": 6, "surunen": 7},
	2: {"normal": 53, "kosan": 18, "zirhli": 8, "zehir": 9, "surunen": 8, "ciglik": 4},
	3: {"normal": 42, "kosan": 19, "zirhli": 12, "zehir": 11, "surunen": 8, "ciglik": 5, "kiran": 3},
	4: {"normal": 33, "kosan": 22, "zirhli": 15, "zehir": 13, "surunen": 7, "ciglik": 6, "kiran": 4},
	5: {"normal": 28, "kosan": 22, "zirhli": 18, "zehir": 14, "surunen": 7, "ciglik": 6, "kiran": 5},
}


## İkinci turda her yer bir basamak daha zor
var _ates_ara := 0.0      # iki haydut ateşi arasındaki en kısa süre


func zorluk() -> int:
	if o.nobet_yon != null:
		return clampi(1 + int(o.nobet_yon.dalga / 4.0), 1, 5)
	return mini(5, _zorluk() + 1) if o._bayrak.has("tur") and not o.bolge in ["inis", "ogretici"] else _zorluk()


func _zorluk() -> int:
	if o.bolge.begins_with("hapis"):
		return 5
	if o.bolge == "yesilkoy":   # geceler ilerledikçe
		return clampi(2 + int(o._bayrak.get("yesN", 0)) / 2, 2, 5)
	return int(ZORLUK.get(o.bolge, 1 if o.bolge in ["sessiz_vadi", "inis", "ogretici"] else 3))


func _tur_sec() -> String:
	if o.bolge in ["inis", "ogretici", "kurtbeli", "tesis"] or (o.bolge == "sessiz_vadi" and o.gun < 2 and not o._bayrak.has("tur")):
		return "normal"
	var ag: Dictionary = TUR_AGIR[zorluk()]
	var top := 0
	for k in ag:
		top += int(ag[k])
	var r := randi() % top
	for k in ag:
		r -= int(ag[k])
		if r < 0:
			return k
	return "normal"


var _no := 0


## Kimlikle bul (sözlükler birbirini tutmaz: karşılaştırma sonsuza girer)
func bul(no: int):
	for q in liste:
		if int(q.get("no", -1)) == no:
			return q
	return null


var kilik_ver := ""      # boss.gd: sıradaki zombinin kılığı


## Hazır gövdeler: model kurmak telefonda takılma yapıyor. Sakin anda teker teker hazırlanır, dalga gelince beklemeden çıkar.
const HAVUZ := 8
var _havuz: Array = []
var _hvz_t := 3.0


func _havuz_kare(dt: float) -> void:
	_hvz_t -= dt
	if _hvz_t > 0.0 or _havuz.size() >= HAVUZ or not basladi or kilik_ver != "" or Oturum.kapali(o.bolge):
		return
	_hvz_t = 0.4
	var k := _govde(_tur_sec())
	k.visible = false
	k.position = Vector3(o.px, -40.0, o.pz)
	_havuz.append(k)


func _govde(tur: String, cins := "", meslek := "") -> Node3D:
	var k := KARAKTER.new()
	k.zombi_tur = tur
	if kilik_ver != "":
		pass
	elif tur == "surunen":
		k.surun = true
		k.tint = Color(0.92, 0.86, 0.80)
	elif tur == "ciglik":
		k.tint = Color(1.45, 1.28, 1.25)   # solgun, neredeyse beyaz
	elif tur == "kiran":
		k.olcek = 1.38
		k.tint = Color(1.0, 0.66, 0.58)
	k.kilik = KARAKTER.GIYSI.sec(o.bolge) if kilik_ver == "" else kilik_ver
	o.add_child(k)
	k.kur(cins if cins != "" else ("m" if randf() < 0.5 else "f"), meslek if meslek != "" else MESLEK[randi() % MESLEK.size()], true, true)
	return k


func yarat(x: float, zz: float, hp := 3.0, cins := "", meslek := "", tur := "") -> Dictionary:
	var k: Node3D
	if tur == "" and cins == "" and meslek == "" and kilik_ver == "" and not _havuz.is_empty():
		k = _havuz.pop_back()
		k.visible = true
		tur = k.zombi_tur
	else:
		if tur == "":
			tur = _tur_sec()
		k = _govde(tur, cins, meslek)
	var tv: Array = TUR[tur]
	hp = snappedf(hp * float(tv[0]) * (1.0 + 0.22 * (zorluk() - 1)), 0.1)
	var g := MeshInstance3D.new()
	g.mesh = Modeller._meshler_ham.get("shadow")
	g.material_override = o._golge_mat(0.35)
	o.add_child(g)
	_no += 1
	var q := {
		"no": _no, "x": x, "z": zz, "fx": 0.0, "fz": 1.0, "hp": hp, "max": hp, "cd": 0.0, "hit": 0.0,
		"walk": randf() * 6.0, "spd": (0.8 + randf() * 0.35) * float(tv[1]), "tur": tur, "wander": randf() * TAU, "wt": 0.0,
		"turn": 1 if randf() < 0.5 else -1, "ch": false, "mv": 0.0, "side_t": 0.0, "side_a": 0.0,
		"snd": null, "node": k, "golge": g,
	}
	k.position = Vector3(x, 0, zz)
	liste.append(q)
	return q


## Vurulunca sendelemeyen, geri savrulmayan türler
func _agir(q: Dictionary) -> bool:
	return q.get("tur", "") in ["zirhli", "kiran"]


## Yeni bir zombi türüyle ilk kez yakından karşılaşınca kısa ipucu
func _tur_ipucu(tur: String) -> void:
	if tur != "normal" and not o._bayrak.has("zt_" + tur):
		o._bayrak["zt_" + tur] = 1
		o.ipucu({"kosan": "Bu zombi koşuyor! Uzaktan vur ya da kaçarken kapı arkasına geç.", "zirhli": "Zırhlı zombi: yavaş ama çok dayanıklı. Sessiz vuruş ya da ağır silah dene.", "zehir": "Zehirli zombi: dokunursa canın bir süre azalır. Bandaj iyi gelir.",
			"surunen": "Sürünen zombi! Yerde, zor görülür. Ayağına yapışmadan vur.", "ciglik": "Çığlıkçı! Bağırıp çevredekileri çağırır. Önce onu sustur.",
			"kiran": "Kıran! Kollarını kaldırınca geri çekil. Kapı ve barikatları çabuk kırar."}[tur])


func kamp_kur() -> void:
	for kmp in KAMPLAR:
		if o._bayrak.has(kmp.bayrak):
			continue
		var g := {"al": false, "t0": 0.0, "uyeler": [], "bayrak": kmp.bayrak, "ad": kmp.ad}
		grup[kmp.id] = g
		var yi := -1
		for y in kmp.yer:
			yi += 1
			if (olu.get(kmp.id, []) as Array).has(yi):
				continue
			var q := yarat_insan(float(y[0]), float(y[1]), int(y[2]) == 1 and not (o.bolge == "fabrika" and yi == 2), kmp.id, mini(zorluk(), 3))   # Fabrika deposunda tek tüfekli
			q["evx"] = q.x
			q["evz"] = q.z
			q["yi"] = yi
			g.uyeler.append(q)


func yarat_insan(x: float, zz: float, silahli: bool, gid: String, lv: int, mdl := "") -> Dictionary:
	if not _bos(x, zz):
		var bulundu := false
		for r in [0.4, 0.8, 1.2, 1.6, 2.2]:
			for k in 12:
				var tx: float = x + cos(k * TAU / 12.0) * r
				var tz: float = zz + sin(k * TAU / 12.0) * r
				if not bulundu and _bos(tx, tz):
					x = tx
					zz = tz
					bulundu = true
	var k := KARAKTER.new()
	k.tint = [Color(0.66, 0.56, 0.54), Color(0.55, 0.55, 0.6), Color(0.7, 0.62, 0.5)][randi() % 3]
	o.add_child(k)
	if mdl != "":      # Kara Bayrak: hep aynı iki adam, koyu giysi
		k.tint = Color(0.42, 0.40, 0.42)
	k.kur("m", mdl if mdl != "" else ["ask", "isz", "cif", "ins"][randi() % 4] if not silahli else ["ask", "isz"][randi() % 2], false, true)
	k.tool_id = "tabanca" if silahli else ["levye", "beysbol", "bicak"][randi() % 3]
	if mdl != "":
		k.tool_id = "levye" if mdl == "isz" else "beysbol"
	k.gun_a = 0.75 if silahli else 0.0
	var gl := MeshInstance3D.new()
	gl.mesh = Modeller._meshler_ham.get("shadow")
	gl.material_override = o._golge_mat(0.35)
	o.add_child(gl)
	var hp := float(8 + lv * 5 + (3 if silahli else 0))
	var q := {
		"x": x, "z": zz, "fx": 0.0, "fz": 1.0, "hp": hp, "max": hp, "cd": 0.0, "hit": 0.0,
		"walk": 0.0, "spd": 2.0, "wander": 0.0, "wt": 0.0, "turn": 1, "ch": false, "mv": 0.0,
		"side_t": 0.0, "side_a": 0.0, "snd": null, "node": k, "golge": gl,
		"insan": true, "gun": silahli, "ai": "guard", "grup": gid, "lv": lv, "gt": 1.1,
		"dmg": roundi(4 + lv * 2.0), "xp": roundi(20 + lv * 14), "ad": "HAYDUT",
	}
	k.position = Vector3(x, 0, zz)
	liste.append(q)
	return q


func dogur(her_yerde: bool) -> bool:
	if o.kacir_yon != null and o.kacir_yon.aktif():      # Kara Bayrak kampındayken
		return false
	var s: float = o.R2 / 2.0
	for t in 80:
		var x := 2.0 + randf() * (s - 4.0)
		var z := 2.0 + randf() * (s - 4.0)
		var d := Vector2(x - o.px, z - o.pz).length()
		if d < (16.0 if her_yerde else 13.0) or d > 30.0 or not _bos(x, z) or _kamp_yani(x, z):
			continue
		if o.burun_yon != null and z > 112.0 and o.burun_yon.b() < 3:   # ışıldakların altında zombi dolaşmaz
			continue
		if o.sanat_yon != null and z < 62.0:   # sanatoryumun bahçesinde yalnız uyuyanlar var
			continue
		if _bizim_yaka(x, z) and liste.any(func(u): return not u.has("insan") and _bizim_yaka(u.x, u.z)):
			continue   # köprünün bizim yakası: en fazla bir zombi
		yarat(x, z)
		return true
	return false


## Dost kampların (çit ve NPC) çevresinde zombi doğmaz
func _kamp_yani(x: float, z: float) -> bool:
	for c in o.CIT.KAMPLAR.get(o.bolge, []):
		if (c[0] as Rect2).grow(18.0).has_point(Vector2(x, z)):
			return true
	for n in o.npc_yon.liste:
		if Vector2(float(n.x) - x, float(n.z) - z).length() < (5.0 if n.has("sehir") else 16.0):
			return true
	return false


## Sessiz Vadi'de nehrin güneyi (başlangıç tarafı)
func _bizim_yaka(x: float, z: float) -> bool:
	return o.bolge == "sessiz_vadi" and o.nehir_yon.guneyde(x, z)


# ---------------- gürültü ----------------
## web: noiseAt(x, z, r): yakındaki uyuyan zombiler sese gider
func ses(x: float, z: float, r: float) -> void:
	if o.hava_yon != null and o.hava_yon.olay == "firtina":      # gök gürlerken silah sesi bile gitmez
		r *= 0.35
	var n := 0
	for q in liste:
		if not q.ch and not q.has("insan") and Vector2(q.x - x, q.z - z).length() < r:
			q.snd = {"x": x + (randf() - 0.5) * 3.0, "z": z + (randf() - 0.5) * 3.0, "t": 9.0}
			n += 1
	if n > 0 and not _gurultu_ipucu:
		_gurultu_ipucu = true
		o.ipucu("Gürültü zombileri çekiyor!")


# ---------------- vuruş ----------------
func en_yakin_mesafe() -> float:
	var bd := 99.0
	for q in liste:
		if q.has("insan"):
			continue
		bd = minf(bd, Vector2(q.x - o.px, q.z - o.pz).length())
	return bd


var _inilti_t := 3.0


func en_yakin(r: float):
	var best = null
	var bd := r
	for q in liste:
		var d := Vector2(q.x - o.px, q.z - o.pz).length()
		if d < bd:
			bd = d
			best = q
	return best


# ---------------- hedef seçimi ----------------
## Vuruş ve nişan tek hedefe kilitlenir: kalabalıkta biri yaklaşınca öbürüne atlamaz, saldırmayan yabancı araya girince ona dönmez.
var kilit = null        # son seçilen hedef
var kilit_ms := 0


func dusman(q: Dictionary) -> bool:
	return not q.has("insan") or q.get("ai", "") == "hostile"


func kilitli(q: Dictionary) -> bool:
	return is_same(kilit, q) and Time.get_ticks_msec() - kilit_ms < 1800


## yon: oyuncunun itmek istediği yön (duruyorsa baktığı) · koni: bu yönle en az uyum (-1: her yön)
## uzak: nişan; yakınlık yerine yöne uygunluk öne geçer · saldırmayan insan yalnız tam önündeyse ve başka düşman yoksa seçilir
func hedef(r: float, yon: Vector2, koni: float, uzak := false, yalniz_dusman := false, kilitle := true):
	var best = null
	var bp := INF
	for q in liste:
		if q.hp <= 0.0:
			continue
		var u := Vector2(q.x - o.px, q.z - o.pz)
		var d := u.length()
		if d > r:
			continue
		var uy := u.dot(yon) / d if d > 0.35 else 1.0
		var ds := dusman(q)
		if uy < (koni if ds else maxf(koni, 0.97 if uzak else 0.86)) or (yalniz_dusman and not ds):
			continue
		var p := (1.0 - uy) * 9.0 + d * 0.25 if uzak else d - 0.7 * uy
		if not ds:
			p += 20.0
		if kilitli(q):
			p -= 1.0 if uzak else 0.6
		if p < bp:
			bp = p
			best = q
	if kilitle and best != null:
		kilit = best
		kilit_ms = Time.get_ticks_msec()
	return best


func nisan(rng: float, cone: float):
	var best = hedef(rng, Vector2(o.fx, o.fz), cone, true)
	if best != null:
		var u := Vector2(best.x - o.px, best.z - o.pz)
		if u.length() > 0.3:
			o.fx = u.normalized().x
			o.fz = u.normalized().y
		o.vur_h = best
	return best


## dost: vuran oyuncu değil (Yağız, nöbetçi, arkadaş). Son vuruş onunsa öldürme oyuncunun sayısına yazılmaz.
func hasar_ver(q: Dictionary, dmg: float, dost := false) -> void:
	q["dost"] = dost
	if q.has("boss"):
		dmg *= o.boss_yon.carpan(q)
	if o.nobet_yon != null and not dost:
		dmg *= o.nobet_yon.hasar
	q.hp -= dmg
	q.hit = 0.2
	q.ch = true
	Ses.vurus(q.has("insan"))
	EFEKT.kan(o, q.x, q.z, q.has("insan"))
	o.hud.yukselen(q.x, q.z, "-%s" % snappedf(dmg, 0.1), Color("#ffd24a"), 1.9)
	if q.hp <= 0 and liste.has(q):
		_oldur(q)


## alev atar: 3.5 m içindeki öndeki zombileri yakar
func alev(dmg: float) -> void:
	for q in liste.duplicate():
		var dx: float = q.x - o.px
		var dz: float = q.z - o.pz
		var d := Vector2(dx, dz).length()
		if d > 3.5 or d < 0.05:
			continue
		if (dx * o.fx + dz * o.fz) / d < 0.55:
			continue
		q["dost"] = false
		q.hp -= dmg
		q.hit = 0.1
		q.ch = true
		q["burn"] = 3.2
		if q.hp <= 0:
			_oldur(q)


func iz(x0: float, z0: float, x1: float, z1: float, renk := Color(1, 0.9, 0.5)) -> void:
	EFEKT.mermi(o, Vector3(x0, 1.0, z0), Vector3(x1, 1.0, z1), renk)


## Karakterin elindeki silahın ucundan ateş: alev, kovan, uçan mermi
func ates_izi(k: Node3D, x1: float, z1: float, tur := "mermi", y1 := 0.95) -> void:
	k.poz()
	var a: Vector3 = k.namlu()
	var b := Vector3(x1, y1, z1)
	var yon := Vector3(b.x - a.x, 0, b.z - a.z).normalized()
	if yon == Vector3.ZERO:
		return
	match tur:
		"zipkin":
			EFEKT.mermi(o, a, b, Color("#c9b48a"), 0.05, 0.75, 38.0)
		"tas":
			EFEKT.mermi(o, a, b, Color("#a8a49a"), 0.09, 0.16, 26.0)
		"civi":
			EFEKT.mermi(o, a, b, Color("#d8dce2"), 0.028, 0.3, 55.0)
			EFEKT.patla(o, a.x, a.z, Color(0.85, 0.86, 0.86, 0.5), 3, a.y, 0.7, 0.07, 0.35, -0.8)
		_:
			EFEKT.namlu(o, a, yon)
			EFEKT.kovan(o, a, yon)
			EFEKT.mermi(o, a, b)


## Bir özelliğin yazısı aynı zombide bir kez çıkar
func _oz_yaz(q: Dictionary, t: String, c := Color("#ffb45a")) -> void:
	if not q.has("ozy"):
		q["ozy"] = 1
		o.hud.yukselen(q.x, q.z, t, c, 2.5)


## Silahın özelliği (silah.gd). Hasar çarpanını döndürür; vuruştan önce çağrılır.
func _oz_once(oz: String, q: Dictionary, dmg: float) -> float:
	if q.has("boss"):
		return o.boss_yon.carpan(q)
	match oz:
		"del":
			if _agir(q):
				_oz_yaz(q, "ZIRH DELİNDİ")
				return 2.0
		"kir":
			if _agir(q):
				_oz_yaz(q, "ZIRH KIRILDI")
				return 1.35
		"nokta":
			if int(q.get("vs", 0)) % 4 == 3:
				o.hud.yukselen(q.x, q.z, "CAN ALICI!", Color("#ff7a6a"), 2.5)
				return 3.0
		"bitir":
			if q.hp - dmg > 0.0 and q.hp - dmg < float(q.max) / 3.0 and not q.has("old") and not q.has("boss"):
				o.hud.yukselen(q.x, q.z, "BİTTİ", Color("#ff7a6a"), 2.5)
				return maxf(1.0, q.hp / maxf(dmg, 0.01))
	return 1.0


func _sersem(q: Dictionary, s: float) -> void:
	q["sers"] = maxf(float(q.get("sers", 0.0)), s)


func _oz_sonra(oz: String, q: Dictionary, d: float) -> void:
	var ux: float = (q.x - o.px) / maxf(d, 0.05)
	var uz: float = (q.z - o.pz) / maxf(d, 0.05)
	match oz:
		"it":
			if not _agir(q):
				q["sav"] = Vector2(ux, uz) * 0.45
		"savur":
			if not _agir(q):
				for i in 4:
					q["sav"] = Vector2(ux, uz) * 0.28
				_sersem(q, 0.35)
				for p in liste:
					if p != q and Vector2(p.x - q.x, p.z - q.z).length() < 0.75 and not _agir(p):
						_sersem(p, 0.7)
		"dusur":
			if int(q.get("vs", 0)) % 3 == 0 and q.get("tur", "") != "kiran":
				_sersem(q, 1.6)
				q["yerde"] = 1.6
				o.hud.yukselen(q.x, q.z, "YERE SERİLDİ", Color("#ffb45a"), 2.4)
		"kanat":
			q["kan"] = 5.0
			_oz_yaz(q, "KANIYOR", Color("#ff7a6a"))
		"kir":
			if _agir(q):
				_sersem(q, 0.3)
		"sars":
			o.sarsinti = maxf(o.sarsinti, 0.12)
			for p in liste:
				if Vector2(p.x - o.px, p.z - o.pz).length() < 2.6:
					_sersem(p, 1.0)
		"durdur":
			_sersem(q, 0.45)
		"sasirt":
			if not _agir(q):
				_sersem(q, 0.4)
		"carp":
			_sersem(q, 0.4)
			var en = null
			var ed := 2.2
			for p in liste:
				var pd := Vector2(p.x - q.x, p.z - q.z).length()
				if p != q and pd < ed:
					ed = pd
					en = p
			if en != null:
				iz(q.x, q.z, en.x, en.z, Color(0.6, 0.85, 1.0))
				_sersem(en, 0.8)
				hasar_ver(en, 1.0)


func vur(T: Dictionary, dmg: float, rch: float) -> bool:
	var oz: String = SILAH.tip(str(o.alet().id)) if yeni_dovus else ""
	var vuruldu := false
	var ana := dmg
	var kac := 0
	var enfazla: int = int(T.genis) if T.has("genis") else 99 if zorluk() < 2 else (3 if T.has("chop") or T.has("reach") else 2)   # ileri bölgelerde bir savuruş herkesi biçmez
	if oz == "yar":
		enfazla += 1
	var sira := liste.duplicate()
	sira.sort_custom(func(a, b): return Vector2(a.x - o.px, a.z - o.pz).length_squared() < Vector2(b.x - o.px, b.z - o.pz).length_squared())
	for q in sira:
		if kac >= enfazla:
			break
		var dx: float = q.x - o.px
		var dz: float = q.z - o.pz
		var d := Vector2(dx, dz).length()
		if d > rch:
			continue
		if not dusman(q) and not kilitli(q):      # savuruş, hedef alınmayan yabancıya değmez
			continue
		if d > 0.35 and (dx * o.fx + dz * o.fz) / d < (0.0 if T.has("genis") else 0.55 if T.has("reach") else 0.2):
			continue
		vuruldu = true
		kac += 1
		dmg = ana
		var sinsi: bool = o.egiliyor and not q.ch and not (q.has("insan") and q.ai == "hostile")
		sinsi = sinsi and not q.has("boss")
		if sinsi:   # fark ettirmeden arkadan vuruş
			dmg *= 5.0 if oz == "sessiz" else 3.0
			o.hud.yukselen(q.x, q.z, "SESSİZ VURUŞ", Color("#9ad07a"), 2.4)
			Ses.cal("sapla", 1.0)
		dmg *= _oz_once(oz, q, dmg)
		q["vs"] = int(q.get("vs", 0)) + 1
		q["dost"] = false
		q.hp -= dmg
		q.hit = 0.2
		q.ch = true
		Ses.vurus(q.has("insan"))
		EFEKT.kan(o, q.x, q.z, q.has("insan"))
		EFEKT.darbe(o, q.x, q.z, Vector2(dx, dz) / maxf(d, 0.01), T.has("sers") or SILAH.hareket(str(o.alet().id), 0) == "agir", q.get("tur", "") == "zirhli")
		o.hud.yukselen(q.x, q.z, "-%s" % snappedf(dmg, 0.1), Color("#ffd24a"), 1.9)
		var k: float = (0.7 if T.has("reach") else 0.5) / maxf(d, 0.01)
		if _agir(q):   # zırhlı ve kıran geri savrulmaz
			k = 0.0
		elif not q.has("insan"):
			k *= [1.0, 1.0, 0.9, 0.75, 0.65, 0.55][zorluk()] * (0.75 if Oturum.gercekci() else 1.0)
		q["sav"] = Vector2(dx * k, dz * k) + (q.get("sav", Vector2.ZERO) as Vector2) * 0.3   # geri savrulma: ışınlanmaz, kayarak gider
		if T.has("sers") and not _agir(q):   # sersemleme: kısa süre yürüyemez, ısıramaz
			q["sers"] = maxf(float(q.get("sers", 0.0)), float(T.sers))
		if q.hp <= 0:
			_oldur(q)
		if liste.has(q) or oz in ["carp", "sars"]:
			_oz_sonra(oz, q, d)
		if yeni_dovus and q.get("tur", "") == "zirhli" and not T.has("genis") and not oz in ["del", "kir"]:   # zırhlı arkadakilere siper olur
			break
	return vuruldu


## Serpme ağ: (x, z) çevresindeki herkesi yere bağlar. Kaç kişi tutuldu döner.
func ag_at(x: float, z: float, r: float) -> int:
	var n := 0
	for q in liste:
		if Vector2(q.x - x, q.z - z).length() < r:
			q["sers"] = 1.8 if _agir(q) else (3.0 if q.has("insan") else 4.5)
			q["ag"] = q.sers
			q.ch = true
			n += 1
	var sp := Sprite3D.new()
	sp.texture = load("res://varliklar/aletler/ag_yer.png")
	sp.pixel_size = r * 2.0 / 64.0
	sp.axis = Vector3.AXIS_Y
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.position = Vector3(o.px, 1.2, o.pz)
	sp.scale = Vector3.ONE * 0.2
	sp.rotation.y = randf() * TAU
	o.add_child(sp)
	var tw := sp.create_tween()
	tw.set_parallel(true)
	tw.tween_property(sp, "position", Vector3(x, 0.55 if n > 0 else 0.05, z), 0.22)
	tw.tween_property(sp, "scale", Vector3.ONE, 0.22)
	tw.chain().tween_interval(4.2 if n > 0 else 1.5)
	tw.chain().tween_callback(sp.queue_free)
	return n


## Tencere kapağı: öndeki saldırganı iter. Darbe önden geldiyse true.
func kalkan() -> bool:
	var q = null
	var bd := 12.0
	for u in liste:
		var d := Vector2(u.x - o.px, u.z - o.pz).length()
		if d < bd and (d < 1.9 or (u.has("insan") and u.gun)) and ((u.x - o.px) * o.fx + (u.z - o.pz) * o.fz) / maxf(d, 0.01) > 0.1:
			bd = d
			q = u
	if q == null:
		return false
	if bd < 1.9 and not _agir(q):
		q["sav"] = Vector2((q.x - o.px) / maxf(bd, 0.05) * 0.5, (q.z - o.pz) / maxf(bd, 0.05) * 0.5)
		q["sers"] = 0.6
	return true


## Sürünen zombi yüzükoyun yatar, gövdesi hafif kalkık
func _yat(k: Node3D, kalk: float) -> Transform3D:
	var b: Basis = k.transform.basis * Basis(Vector3.RIGHT, 1.40)
	var ileri := Vector3(sin(k.yaw), 0, cos(k.yaw))
	return Transform3D(b, k.position - ileri * 0.65 + Vector3(0, 0.13 + 0.05 * kalk * absf(sin(k.walk * 1.1)), 0))


## Çığlıkçı: oyuncuyu fark edince durup bağırır, çevredekiler üstüne gelir
func _ciglik(q: Dictionary, dt: float, d: float) -> void:
	q["cg"] = float(q.get("cg", 0.0)) - dt
	if q.cg > 0.0 or d > 11.0 or q.hit > 0.0 or o.olu:
		return
	q["cg"] = 13.0
	q["dur"] = 1.2
	Ses.cal("urperti", 0.9, 1.5)
	Ses.zombi_ses("n", 1.0, 1.55)   # tiz, iki katlı çığlık
	Ses.zombi_ses("n", 0.7, 1.25)
	o.hud.yukselen(q.x, q.z, "ÇIĞLIK!", Color("#ff8a7a"), 2.2)
	o.sarsinti = maxf(o.sarsinti, 0.05)
	var n := 0
	for p in liste:
		if p != q and not p.has("insan") and not p.has("uyku") and Vector2(p.x - q.x, p.z - q.z).length() < 20.0 and n < 6:
			p.ch = true
			p.snd = null
			if yeni_dovus:   # çığlık kızıştırır: 6 sn daha hızlı
				p["kiz"] = 6.0
			n += 1


## Kıran: kollarını kaldırıp yarım saniye sonra vurur; o sırada geri çekilen kurtulur
func _kiran(q: Dictionary, dt: float, d: float) -> void:
	var ku := float(q.get("kur", 0.0))
	if ku > 0.0:
		ku -= dt
		q["kur"] = ku
		q["dur"] = 0.1
		if ku <= 0.0:
			o.sarsinti = maxf(o.sarsinti, 0.16)
			Ses.cal("dusme", 1.0, 0.7)
			o.EFEKT.toz(o, q.x + q.fx * 0.9, q.z + q.fz * 0.9)
			if d < 1.75 and not o.olu:
				o.hasar_al((float(TUR.kiran[2]) + (zorluk() - 1) * 2.6) * (1.35 if Oturum.gercekci() else 1.0))
				var m := maxf(d, 0.05)
				for i in 6:   # geri savur
					o.hareket((o.px - q.x) / m * 0.2, (o.pz - q.z) / m * 0.2)
			q.cd = 1.5
	elif q.ch and d < 1.25 and q.cd <= 0.0 and not Oturum.gorunmez:
		q["kur"] = 0.62
		Ses.zombi_ses("n", 0.95, 0.55)   # kalın homurtu: kaçma işareti
	elif q.ch and q.mv > 0.0 and d < 9.0:   # ağır adım
		q["ad"] = float(q.get("ad", 0.0)) - dt
		if q.ad <= 0.0:
			q["ad"] = 0.75
			Ses.cal("dusme", 0.35 * (1.0 - d / 10.0), 0.6)
			o.sarsinti = maxf(o.sarsinti, 0.02)
	q.node.kol_yuk = clampf(1.0 - ku / 0.35, 0.0, 1.0) if ku > 0.0 else move_toward(q.node.kol_yuk, 0.0, dt * 7.0)


## Kuşatma: peşindekiler vuramayacağın uzaklıkta çevreni sarar (koşanlar arkana dolanır), sonra hep birlikte dalar
const HALKA := 2.15
var _dal_t := 0.0        # süren dalış
var _dal_bek := 0.0      # iki dalış arası
var _halka_t := 0.0      # halkada bekleme


func _kusat_kur() -> void:
	var L := []
	var yakin := 0
	var n := 0
	for q in liste:
		if q.ch and not q.has("insan") and not q.has("kop") and not q.get("tur", "") in ["zirhli", "kiran", "surunen"]:
			var d := Vector2(q.x - o.px, q.z - o.pz).length()
			if d < 5.5:
				n += 1
				if d > 1.15:
					L.append([d, q])
				else:
					yakin += 1
		q.erase("kya")
	if n < 3 or _dal_t > 0.0 or yakin >= 2 or L.size() < 2:   # tek tük gelen beklemez
		_halka_t = 0.0
		return
	L.sort_custom(func(a, b): return a[0] < b[0])
	var bos := [0, 1, 2, 3, 4, 5]
	var bak := atan2(o.fz, o.fx)
	var yerinde := 0
	var sira := 0
	for e in L:
		if bos.is_empty():
			break
		var q: Dictionary = e[1]
		var a0 := atan2(q.z - o.pz, q.x - o.px)
		var ist: float = bak + PI if q.get("tur", "") == "kosan" or sira % 3 == 2 else a0
		sira += 1
		var en := 0
		var ea := 99.0
		for i in bos:
			var f := absf(wrapf(bak + i * TAU / 6.0 - ist, -PI, PI))
			if f < ea:
				ea = f
				en = i
		bos.erase(en)
		q["kya"] = bak + en * TAU / 6.0
		if e[0] < HALKA + 0.7:
			yerinde += 1
	if yerinde > 0:
		_halka_t += 0.3
	if _dal_bek <= 0.0 and (yerinde >= mini(4, L.size()) and _halka_t > 0.5 or _halka_t > 1.7):
		_dal_t = 1.5
		_dal_bek = 3.2
		_halka_t = 0.0
		for e in L:
			e[1].erase("kya")
			e[1]["dalan"] = 1.5
		Ses.zombi_ses("n", 0.9, 0.8)


## Halkada yürüyüş: [yön, hız çarpanı]; doğrudan gelecekse boş
func _kusat_yon(q: Dictionary, d: float) -> Array:
	if not q.has("kya") or d < 1.5 or d > 5.0:   # üstüne gidersen beklemez, vurur
		return []
	var a0 := atan2(q.z - o.pz, q.x - o.px)
	var da := wrapf(float(q.kya) - a0, -PI, PI)
	var dis := Vector2(cos(a0), sin(a0))
	var ic_ := clampf((d - HALKA) / 0.6, 0.0, 1.0)
	if absf(da) < 0.3 and ic_ < 0.35:
		return [-dis, 0.0]
	return [(Vector2(-sin(a0), cos(a0)) * clampf(da * 2.0, -1.0, 1.0) - dis * ic_).normalized(), 1.25]


## Zehirlinin öldüğü yerde kalan bulut: içine giren zehirlenir
func _bulut_kare(dt: float) -> void:
	for b in _bulut.duplicate():
		b[2] -= dt
		b[3] -= dt
		if b[2] <= 0.0:
			_bulut.erase(b)
			continue
		if b[3] <= 0.0:
			b[3] = 0.28
			EFEKT.patla(o, b[0] + randf_range(-0.5, 0.5), b[1] + randf_range(-0.5, 0.5), Color(0.55, 0.78, 0.25, 0.55), 5, 0.3, 0.7, 0.13, 0.9, -0.4)
		if Vector2(b[0] - o.px, b[1] - o.pz).length() < 1.15 and not Oturum.god and not o.ic:
			if o.zehir <= 0.0:
				o.ipucu("Zehirli duman! Uzaklaş.")
			o.zehir = maxf(o.zehir, 3.0)


func _oldur(q: Dictionary) -> void:
	EFEKT.olum(o, q.x, q.z, q.has("insan"))
	if yeni_dovus and q.get("tur", "") == "zehir" and zorluk() >= 2 and not q.has("insan"):
		_bulut.append([q.x, q.z, 4.5, 0.0])
	Ses.cal("dusme", 0.6)
	liste.erase(q)
	if q.has("boss"):
		o.boss_yon.oldu(q)
	if not q.get("dost", false):
		o.oldurulen += 1
		if o.nobet_yon != null:
			o.nobet_yon.oldurdu()
	if not q.has("npcV") or not q.get("dost", false):   # insanların öldürdüğünden tecrübe gelmez
		o.xp_ekle(int(q.xp) if q.has("insan") else (60 if q.has("old") else int(TUR[q.get("tur", "normal")][3])))
	if not q.has("insan"):
		o.npc_yon.oldurme()
	o.jadd("ask", 1)
	o.hava_yon.sk_kullan("dovus")
	if not q.get("dost", false):
		o.dg_ekle("kill", 1)
	q["dt"] = 0.0
	olenler.append(q)
	if q.has("insan"):
		var dh := {"konserve": 2, "su": 1, "bandaj": 1 + (1 if q.lv > 2 else 0), "kumas": 2}
		if q.gun:
			dh["mermi"] = 1
			dh["zipkin"] = 1 + int(q.lv)
		var jj := 0
		for id in dh:
			var aa := jj * 1.9
			o.yere_birak(id, dh[id], q.x + cos(aa) * 0.4, q.z + sin(aa) * 0.4, 240.0)
			jj += 1
		var g: Dictionary = grup[q.grup]
		if not olu.has(q.grup):
			olu[q.grup] = []
		(olu[q.grup] as Array).append(int(q.get("yi", -1)))
		if g.uyeler.all(func(u): return not liste.has(u)):
			o._bayrak[g.bayrak] = 1
			o.hud.duyur("%s temizlendi!" % g.ad, "Haberi götür.", 3.0)
		return
	if q.has("bayrak"):
		o._bayrak[str(q.bayrak)] = 1
	if q.has("drop"):
		var jd := 0
		for id in q.drop:
			if id in o.ESYAVERI.GOREV_ESYA:   # görev eşyası yerde kaybolmasın, doğrudan çantaya
				o.ver(id, int(q.drop[id]), q.x, q.z)
				o.hud.duyur(str(o.ESYALAR[id][0]) + " alındı", "", 2.6)
				Ses.cal("notice", 0.8)
				continue
			var ad2 := jd * 2.1
			o.yere_birak(id, int(q.drop[id]), q.x + cos(ad2) * 0.4, q.z + sin(ad2) * 0.4, 600.0)
			jd += 1
		return
	if o.bolge == "inis":   # ilk harita: yalnız baltanın malzemesi, o da azsa
		var b0 := "dal" if randf() < 0.6 else "tas"
		if randf() < 0.3 and not o.inis_yon._balta():
			o.zombi_dusur(b0, 1, q.x, q.z)
		return
	# yağma: yarısının cebi boş, bazısında 2 eşya; %18 deri
	var n := 0 if randf() < 0.5 else (2 if randf() < 0.25 else 1)
	var top := 0.0
	for a in YAGMA:
		top += a[1]
	var dusen := {}
	for i in n:
		var r := randf() * top
		for a in YAGMA:
			r -= a[1]
			if r <= 0:
				dusen[a[0]] = dusen.get(a[0], 0) + 1
				break
	var gk: String = o.yagma_yon.gorev_eksigi()
	if gk != "" and randf() < 0.18:   # görevde eksik kalan sıradan malzeme zombiden de çıkabilir
		dusen[gk] = dusen.get(gk, 0) + 1
	if randf() < 0.006 and not o._bayrak.has("dfn") and int(o.envanter.get("defineHaritasi", 0)) == 0:
		dusen["defineHaritasi"] = 1
	if randf() < 0.18:
		dusen["deri"] = dusen.get("deri", 0) + 1
	var j := 0
	for id in dusen:
		var a := j * 2.4
		o.zombi_dusur(id, dusen[id], q.x + cos(a) * 0.35, q.z + sin(a) * 0.35)
		j += 1


# ---------------- düşman insanlar ----------------
func _uyeler(g: Dictionary) -> Array:
	return g.uyeler.filter(func(u): return liste.has(u))


func _alarm(g: Dictionary, q: Dictionary, simdi: bool) -> void:
	if not g.al:
		g.al = true
		g.t0 = Time.get_ticks_msec() / 1000.0 + (0.0 if simdi else 1.5)
		o.hud.yukselen(q.x, q.z, "Saldırın!" if simdi else KAMP_SOZ[randi() % KAMP_SOZ.size()], Color("#ffe9b0"), 2.3)
	elif simdi:
		g.t0 = 0.0


func _insan(q: Dictionary, dt: float, d: float, dx: float, dz: float) -> Array:
	var g: Dictionary = grup[q.grup]
	if Oturum.gorunmez and q.ai == "hostile":
		q.ai = "guard"
	if q.ai == "guard":
		if q.hp < q.max or q.hit > 0.0:
			_alarm(g, q, true)
		elif d < (3.0 if o.gizli else (6.0 if o.egiliyor else 11.0)) and not Oturum.gorunmez:
			_alarm(g, q, false)
		if g.al and Time.get_ticks_msec() / 1000.0 >= g.t0:
			for u in _uyeler(g):
				if u.ai == "guard":
					u.ai = "hostile"
					u.cd = 0.7
			o.hud.duyur("Kamp saldırıya geçti!", "", 1.4)
		return [0.0, 0.0, 0.0]
	if d > 34.0:
		for u in _uyeler(g):
			u.ai = "guard"
			# kampı olan haydut peşini bırakınca kampına döner (yoksa haritanın bir köşesinde kalıp görevi kilitliyordu)
			if u.has("evx") and Vector2(u.x - o.px, u.z - o.pz).length() > 24.0:
				u.x = u.evx
				u.z = u.evz
				u.hp = u.max
				u.hit = 0.0
		g.al = false
		return [0.0, 0.0, 0.0]
	if q.gun and d < 11.0:
		q.fx = dx / d
		q.fz = dz / d
		q.gt -= dt
		if q.gt <= 0.0 and _ates_ara > 0.0:   # hepsi aynı anda sıkmasın
			q.gt = _ates_ara + randf() * 0.25
		elif q.gt <= 0.0 and o.bos_mu((q.x + o.px) / 2.0, (q.z + o.pz) / 2.0, 0.05):
			_ates_ara = 0.6
			q.gt = 1.5 + randf() * 0.7 + maxf(0.0, 3.0 - zorluk()) * 0.35   # ilk bölgelerde daha yavaş ateş eder
			ates_izi(q.node, o.px, o.pz)
			Ses.cal("shot", 0.35)
			ses(q.x, q.z, 26.0)
			if randf() < maxf(0.35, 0.78 - d * 0.04) * (1.0 - 0.6 * o.kacis) * (0.75 if o.egiliyor else 1.0):
				o.hasar_al(float(q.dmg))
			elif o.kacis > 0.3 and not o._bayrak.has("isk"):
				o._bayrak["isk"] = 1
				o.ipucu("Iskaladı! Hareket ederken seni vurmaları zor. Durma, siper al.")
	if d > 1.3 and not (q.gun and d < 6.5):   # duvarın, çitin çevresinden dolaşır
		_yol_iste = true
		var yl := yol(q.x, q.z)
		if yl != Vector2.ZERO:
			q.side_t = 0.0
			return [yl.x, yl.y, 2.0]
	return [dx / d, dz / d, 0.0 if (q.gun and d < 6.5) else 2.0]


# ---------------- hareket ----------------
func _kamp_dis(q: Dictionary, x: float, z: float) -> bool:
	return o.cit_yon == null or q.has("insan") or q.has("dalgaz") or not o.cit_yon.icinde(x, z)


func _git(q: Dictionary, mx: float, mz: float) -> bool:
	var m := false
	if mx != 0.0 and _bos(q.x + mx, q.z) and _kamp_dis(q, q.x + mx, q.z):
		q.x += mx
		m = true
	if mz != 0.0 and _bos(q.x, q.z + mz) and _kamp_dis(q, q.x, q.z + mz):
		q.z += mz
		m = true
	return m


# ---------------- yol alanı: oyuncunun çevresinde adım uzaklığı (karelere bölünerek kurulur) ----------------
const YOL_YARI := 44          # hücre (22 m)
var _yol_iste := false
var _yol := PackedInt32Array()
var _yol_o := Vector2i(-9999, 0)
var _yy := PackedInt32Array()
var _yy_o := Vector2i.ZERO
var _yy_s := PackedInt32Array()
var _yy_i := -1
var _yol_t := 0.0


func _yol_kare(dt: float) -> void:
	_yol_t -= dt
	var G := YOL_YARI * 2 + 1
	if _yy_i < 0:
		if not _yol_iste or _yol_t > 0.0:
			return
		_yol_iste = false
		_yy_o = Vector2i(floori(o.px * 2.0) - YOL_YARI, floori(o.pz * 2.0) - YOL_YARI)
		_yy.resize(G * G)
		_yy.fill(-1)
		_yy[YOL_YARI * G + YOL_YARI] = 0
		_yy_s = PackedInt32Array([YOL_YARI * G + YOL_YARI])
		_yy_i = 0
	var son := _yy_i + 260
	while _yy_i < _yy_s.size() and _yy_i < son:
		var c := _yy_s[_yy_i]
		_yy_i += 1
		var cx := c % G
		var cz := c / G
		for k in 4:
			var nx := cx + (1 if k == 0 else (-1 if k == 1 else 0))
			var nz := cz + (1 if k == 2 else (-1 if k == 3 else 0))
			if nx < 0 or nz < 0 or nx >= G or nz >= G or _yy[nz * G + nx] >= 0:
				continue
			if not _bos((nx + _yy_o.x + 0.5) / 2.0, (nz + _yy_o.y + 0.5) / 2.0):
				continue
			if _yy[c] > 1 and not _bos(((nx + cx) * 0.5 + _yy_o.x + 0.5) / 2.0, ((nz + cz) * 0.5 + _yy_o.y + 0.5) / 2.0):   # iki kare arasındaki ince duvar
				continue
			_yy[nz * G + nx] = _yy[c] + 1
			_yy_s.append(nz * G + nx)
	if _yy_i >= _yy_s.size():
		_yol = _yy.duplicate()
		_yol_o = _yy_o
		_yy_i = -1
		_yol_t = 0.45


## Bu noktadan oyuncuya doğru sonraki adımın yönü (bilinmiyorsa sıfır)
func yol(x: float, z: float) -> Vector2:
	var G := YOL_YARI * 2 + 1
	var cx := floori(x * 2.0) - _yol_o.x
	var cz := floori(z * 2.0) - _yol_o.y
	if _yol.is_empty() or cx < 1 or cz < 1 or cx >= G - 1 or cz >= G - 1:
		return Vector2.ZERO
	var en := _yol[cz * G + cx]
	if en < 0:
		en = 99999
	var h := Vector2i(cx, cz)
	for k in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
		var v := _yol[(cz + k[1]) * G + cx + k[0]]
		if v >= 0 and v < en:
			en = v
			h = Vector2i(cx + k[0], cz + k[1])
	if h == Vector2i(cx, cz):
		return Vector2.ZERO
	return Vector2((h.x + _yol_o.x + 0.5) / 2.0 - x, (h.y + _yol_o.y + 0.5) / 2.0 - z).normalized()


func kare(dt: float, tt: float) -> void:
	_yol_kare(dt)
	for q in liste.duplicate():
		if q.get("burn", 0.0) > 0.0:
			q["burn"] -= dt
			q.hp -= dt * 1.1
			if q.hp <= 0.0:
				_oldur(q)
	_inilti_t -= dt
	if _inilti_t <= 0.0:
		_inilti_t = 4.0 + randf() * 6.0
		for q in liste:
			if not q.has("insan") and q.ch and Vector2(q.x - o.px, q.z - o.pz).length() < 14.0:
				var zt: String = q.get("tur", "")
				Ses.zombi_ses("g", 0.42 if zt == "surunen" else 0.5, {"kiran": 0.62, "surunen": 1.35, "ciglik": 1.2}.get(zt, 1.0))
				if zt == "surunen":
					Ses.cal("cali", 0.3, 0.7)   # yerde sürtünme
				break
	# düşenler
	var fazla := olenler.size() - (3 if Oturum.ayar.get("dg", false) else (5 if OS.has_feature("web") else 7))
	for q in olenler.duplicate():
		fazla -= 1
		q.dt += dt
		var u: float = minf(1.0, q.dt / 0.45)
		var k: Node3D = q.node
		if q.dt - dt < 0.5:   # düşüş bitince ceset kıpırdamaz
			var yon: float = q.get_or_add("dus", (1.0 if randf() < 0.3 else -1.0) * (1.42 + randf() * 0.12))   # sırtüstü ya da yüzüstü
			k.position = Vector3(q.x, 0, q.z)      # _yat yeri kaydırır; her kare baştan (yoksa sürünen ölünce arkaya kayıyordu)
			k.poz()
			if k.surun or q.get("yerde", 0.0) > 0.25:
				k.transform = _yat(k, 1.0 - 0.5 * u)
			else:
				k.transform = Transform3D(k.transform.basis * Basis(Vector3.RIGHT, u * u * yon) * Basis(Vector3.UP, u * float(q.get_or_add("don", randf_range(-0.5, 0.5)))), Vector3(q.x, u * 0.10, q.z))
			q.golge.position = Vector3(q.x, 0, q.z)
			if u >= 1.0 and not q.has("lk"):
				q["lk"] = 1
				o.canli_yon.leke(q.x, q.z, 0.52 + randf() * 0.2, q.has("insan"))
		var son: float = q.get_or_add("son", 45.0)
		if fazla >= 0 and u >= 1.0 and son > q.dt:   # çok birikirse eskiler hep birlikte gider
			son = q.dt
			q.son = son
		if q.dt > son:
			k.position.y -= dt * 0.45
		if q.dt > son + 1.0 or Vector2(q.x - o.px, q.z - o.pz).length() > 30.0:
			k.queue_free()
			q.golge.queue_free()
			olenler.erase(q)
	if o.olu:
		return
	if not basladi:
		basladi = true
		if not Oturum.kapali(o.bolge) and not o.bolge in ["ogretici", "inis", "kurtbeli", "tesis"]:
			for i in 8:
				dogur(true)
		kamp_kur()
	var nt: float = o._gece()
	var hedef := 2 + mini(4, zorluk()) + (1 if o.gun > 4 else 0) + (1 if nt > 0.5 else 0) + (3 if o.bolge == "belediye" else 0)   # Belediye: büyük şehir, kalabalık
	son_dogma -= dt
	_ates_ara = maxf(0.0, _ates_ara - dt)
	_havuz_kare(dt)
	var zsay := liste.filter(func(u): return not u.has("insan")).size()
	if o.nobet_yon == null and zsay < hedef and son_dogma <= 0.0 and not Oturum.kapali(o.bolge) and not o.bolge in ["ogretici", "inis", "kurtbeli", "tesis"]:
		dogur(false)
		son_dogma = 1.5 if nt > 0.5 else 4.0
		if _bizim_yaka(o.px, o.pz):
			son_dogma = 25.0
	# duyma menzili (web: sense)
	var gur := (0.4 if o.mv > 0.0 else 0.28) if o.egiliyor else (1.0 if o.mv > 0.0 else 0.8)
	var sense := (lerpf(6.5, 10.0, nt) * gur + (3.0 if o.kosuyor else 0.0) + (4.0 if o.gurultu_t > 0.0 else 0.0))
	if o.envanter.has("keceCarik"):   # keçe çarık: adımlar daha az duyulur
		sense *= 0.78
	if o.hava_yon.yagmur:   # yağmurun sesi adımları örter
		sense *= 0.82
	if o.hava_yon.olay == "firtina":
		sense *= 0.75
	if o.toz > 0.0:   # Sarıkaya’nın toz fırtınası
		sense *= lerpf(1.0, 0.38, o.toz)
	o.hud.gurultu(sense)
	if Oturum.meslek_id() == "isz":
		sense *= 0.85
	if o.gizli:
		sense = minf(sense, 1.3)   # çalıda çömelmiş: dibine gelmeden göremez
	if Oturum.gorunmez:
		sense = 0.0
	var dt0 := dt
	var tt_yum := Time.get_ticks_msec() * 0.006
	_sira_no += 1
	var kusat: bool = yeni_dovus and zorluk() >= 2 and not o.bolge in ["kurtbeli", "tesis", "ogretici", "inis"]
	_kus_t -= dt
	if kusat and _kus_t <= 0.0:
		_kus_t = 0.3
		_kusat_kur()
	_dal_t = maxf(0.0, _dal_t - dt)
	_dal_bek = maxf(0.0, _dal_bek - dt)
	_bulut_kare(dt)
	var zi := 0
	for q in liste.duplicate():
		var dx: float = o.px - q.x
		var dz: float = o.pz - q.z
		var d := maxf(Vector2(dx, dz).length(), 0.001)
		dt = dt0
		zi += 1
		if d > 24.0 and not q.has("insan"):   # ekrandan uzaktakiler dört karede bir, birikmiş süreyle
			q["bdt"] = float(q.get("bdt", 0.0)) + dt0
			if (_sira_no + zi) % 4 != 0:
				continue
			dt = q.bdt
			q["bdt"] = 0.0
		q.hit = maxf(0.0, q.hit - dt)
		if q.has("sav"):
			var sv0: Vector2 = q.sav
			var gi := sv0 * (1.0 - exp(-dt * 15.0))
			_git(q, gi.x, gi.y)
			q.sav = sv0 - gi
			if (q.sav as Vector2).length_squared() < 0.0004:
				q.erase("sav")
		q.cd = maxf(0.0, q.cd - dt)
		if d > 60.0 and not q.ch and not q.has("insan") and not q.has("kal"):
			q.node.queue_free()
			q.golge.queue_free()
			liste.erase(q)
			continue
		if q.get("kan", 0.0) > 0.0:   # kanama (çivili sopa, sac kıymığı)
			var k0 := int(q.kan)
			q["kan"] = float(q.kan) - dt
			if int(q.kan) != k0:
				q["dost"] = false
				q.hp -= 0.45
				EFEKT.kan(o, q.x, q.z, q.has("insan"))
				if q.hp <= 0.0:
					_oldur(q)
					continue
		if q.has("boss"):
			o.boss_yon.yapay(q, dt, d)
			continue
		if q.has("uyu") and o.sanat_yon != null and o.sanat_yon.uyur(q, dt, d):   # Panematikos: ayakta uyuyan hasta
			continue
		if q.has("uyku") and q.uyku:
			if d < 3.4 or q.hit > 0.0 or o.gurultu_t > 0.0 and d < 7.0:
				q.uyku = false
				q.ch = true
			else:
				continue
		q["hnY"] = maxf(0.0, float(q.get("hnY", 0.0)) - dt)
		var hn = null if q.has("insan") or q.hnY > 0.0 else o.sav_yon.hedef(q, d, dt)   # yanındaki insan (oyuncudan yakınsa ona saldırır)
		var hv = null if q.has("insan") or hn != null or q.ch else o.vahsi_yon.av(q, dt)   # hayvan, leş, çiğ et
		if q.has("insan"):
			pass
		elif d < (sense * 0.55 if float(q.get("ye", 0.0)) > 0.0 else sense) * (0.6 if q.has("kus") and not q.ch else float(q.get("dyz", 1.0))):   # kuşatmadaki zombi avına bakar, seni geç fark eder
			if not q.ch:
				Ses.zombi_fark()
			q.ch = true
			q.snd = null
			if d < 8.0:
				_tur_ipucu(q.get("tur", "normal"))
		elif q.ch and d > sense * 1.8 + 3.0 and not q.has("dalgaz"):
			q.ch = false
		var vx := 0.0
		var vz := 0.0
		var sp := 0.0
		if q.has("insan"):
			var r := _insan(q, dt, d, dx, dz)
			vx = r[0]
			vz = r[1]
			sp = r[2]
			q.ch = q.ai == "hostile"
		elif hn != null:
			var hf: Vector2 = o.sav_yon._yer(hn) - Vector2(q.x, q.z)
			var hu := maxf(hf.length(), 0.001)
			if hu > 0.98:
				vx = hf.x / hu
				vz = hf.y / hu
				sp = q.spd * lerpf(1.0, 1.4, nt)
				q["tkT"] = float(q.get("tkT", 0.0)) + dt
				if q.tkT > 2.0:      # araya duvar girdi: vazgeçip oyuncunun yoluna döner
					if Vector2(q.x, q.z).distance_to(q.get("tkP", Vector2.ZERO)) < 0.4:
						q.hnY = 8.0
					q["tkP"] = Vector2(q.x, q.z)
					q.tkT = 0.0
			else:
				q.fx = lerpf(q.fx, hf.x / hu, 0.3)
				q.fz = lerpf(q.fz, hf.y / hu, 0.3)
				if q.cd <= 0.0 and q.hit <= 0.0:
					q.cd = 1.1
					o.sav_yon.vur(hn)
		elif hv != null:
			var hf2: Vector2 = hv - Vector2(q.x, q.z)
			var hu2 := maxf(hf2.length(), 0.001)
			if hu2 > 0.8 and float(q.get("ye", 0.0)) <= 0.0:
				vx = hf2.x / hu2
				vz = hf2.y / hu2
				sp = q.spd * 1.25
		elif q.has("kop"):   # köprünün öbür başı: barikata dayanır, karşıya geçemez
			var ox: float = q.kop.x - q.x
			var oz: float = q.kop.y - q.z
			var od := maxf(sqrt(ox * ox + oz * oz), 0.001)
			if od > 0.25:
				vx = ox / od
				vz = oz / od
				sp = q.spd * 1.25
			else:
				q.fx = lerpf(q.fx, dx / d, 0.2)
				q.fz = lerpf(q.fz, dz / d, 0.2)
		elif q.ch:
			vx = dx / d
			vz = dz / d
			sp = q.spd * lerpf(1.0, 1.4, nt) * (1.07 if Oturum.gercekci() else 1.0)
			if d > 1.2 and (o.bolge == "inis" or q.has("dalgaz") or q.get("dolan", 0.0) > 0.0):   # engelin etrafından dolaş
				q["dolan"] = float(q.get("dolan", 0.0)) - dt
				_yol_iste = true
				var yl: Vector2 = o.inis_yon.yol(q.x, q.z) if o.bolge == "inis" else yol(q.x, q.z)
				if yl != Vector2.ZERO:
					vx = yl.x
					vz = yl.y
					q.side_t = 0.0
					q["tkT"] = float(q.get("tkT", 0.0)) + dt      # 3 sn yerinde saydıysa köşeyi sıyırıp geçer
					if q.tkT > 1.5:
						q["tkS"] = Vector2(q.x, q.z).distance_to(q.get("tkP", Vector2.ZERO)) < 0.35
						q["tkP"] = Vector2(q.x, q.z)
						q.tkT = 0.0
					if q.get("tkS", false):
						q.x += vx * sp * dt
						q.z += vz * sp * dt
			if kusat:
				var ky2 := _kusat_yon(q, d)
				if not ky2.is_empty():
					vx = ky2[0].x
					vz = ky2[0].y
					sp *= ky2[1]
				elif q.get("dalan", 0.0) > 0.0:
					q["dalan"] = float(q.dalan) - dt
					sp *= 1.5
			if q.get("kiz", 0.0) > 0.0:
				q["kiz"] = float(q.kiz) - dt
				sp *= 1.3
			if q.get("yavas", 0.0) > 0.0:
				q["yavas"] = float(q.yavas) - dt
				sp *= 0.5
		elif q.has("kasS") and o.kasaba_yon != null:   # Korkuteli sürüsü: ışığa ya da yerine yürür
			var ky: Array = o.kasaba_yon.yon(q)
			vx = ky[0].x
			vz = ky[0].y
			sp = ky[1]
			if sp > 1.0:
				q.side_t = 0.0
		elif q.has("hst") and o.sanat_yon != null:   # uyanan hasta: çana, köye ya da yatağına
			var hy: Array = o.sanat_yon.yon(q)
			vx = hy[0].x
			vz = hy[0].y
			sp = hy[1]
			if sp > 1.4:
				q.side_t = 0.0
		elif q.has("kus") and (q.snd == null or q.snd.t <= 0.0):   # yerini alır, enkazı yumruklar
			var kx: float = q.kus.x - q.x
			var kz: float = q.kus.y - q.z
			var kd := maxf(sqrt(kx * kx + kz * kz), 0.001)
			if kd > 0.35:
				vx = kx / kd
				vz = kz / kd
				sp = q.spd * 0.8
			else:
				q.fx = lerpf(q.fx, 0.0, 0.2)
				q.fz = lerpf(q.fz, -1.0, 0.2)
		elif q.snd != null and q.snd.has("yol"):   # belli bir yolu izler (Belediye sürüsü)
			var yl: PackedVector2Array = q.snd.yol
			var yi: int = q.snd.i
			while yi < yl.size() and Vector2(q.x, q.z).distance_to(yl[yi]) < 1.6:
				yi += 1
			q.snd.i = yi
			if yi >= yl.size():
				q.snd = null
				q["dur"] = randf_range(6.0, 14.0)
			else:
				var yv := (yl[yi] - Vector2(q.x, q.z)).normalized()
				vx = yv.x
				vz = yv.y
				sp = float(q.snd.hiz)
		elif q.snd != null and q.snd.t > 0.0:
			q.snd.t -= dt
			var sx: float = q.snd.x - q.x
			var sz: float = q.snd.z - q.z
			var sd := maxf(Vector2(sx, sz).length(), 0.001)
			if sd < 1.6:
				if q.snd.has("alan"):   # çana gelen meydanda oyalanır
					q["dur"] = randf_range(8.0, 22.0)
				q.snd = null
			else:
				vx = sx / sd
				vz = sz / sd
				if q.snd.has("alan"):   # binaların çevresinden dolaş
					var ay: Vector2 = o.sehir_yon.can_yolu(q.x, q.z)
					if ay != Vector2.ZERO:
						vx = ay.x
						vz = ay.y
						q.side_t = 0.0
				sp = q.spd * (1.35 if q.snd.has("alan") else 0.85)
		else:
			q.wt -= dt
			if q.wt <= 0.0:
				q.wander += (randf() - 0.5) * 2.4
				q.wt = 1.0 + randf() * 2.5
			vx = cos(q.wander)
			vz = sin(q.wander)
			sp = q.spd * 0.35
		if q.get("kilit", 0.0) > 0.0:
			q["kilit"] -= dt
			sp = 0.0
		var sersem: bool = q.get("sers", 0.0) > 0.0
		if sersem:
			q["sers"] -= dt
			sp = 0.0
			q.cd = maxf(q.cd, 0.25)
		var bx := vx        # niyet edilen yön: yüz buna döner, itişme döndürmez
		var bz := vz
		# birbirini itme
		if d < 24.0:
			var itx := 0.0
			var itz := 0.0
			for p in liste:
				var ex: float = q.x - p.x
				if ex > 0.6 or ex < -0.6:
					continue
				var ez: float = q.z - p.z
				var e := ex * ex + ez * ez
				if e < 0.36 and e > 0.0:
					var el := sqrt(e)
					itx += ex / el * (0.6 - el) * 2.4
					itz += ez / el * (0.6 - el) * 2.4
			if itx != 0.0 or itz != 0.0:
				var iv := Vector2(itx, itz).limit_length(0.85)
				iv = (Vector2(vx, vz) + iv).limit_length(1.0)
				q["ix"] = lerpf(float(q.get("ix", vx)), iv.x, minf(1.0, dt * 8.0))
				q["iz"] = lerpf(float(q.get("iz", vz)), iv.y, minf(1.0, dt * 8.0))
				vx = q.ix
				vz = q.iz
			elif q.has("ix"):
				q.erase("ix")
				q.erase("iz")
		if q.side_t > 0.0 and (q.ch or hn != null or hv != null) and not q.has("kop"):
			q.side_t -= dt
			vx = cos(q.side_a)
			vz = sin(q.side_a)
			bx = vx
			bz = vz
		if hn == null and q.ch and not sersem and q.get("tur", "") == "ciglik":
			_ciglik(q, dt, d)
		if hn == null and q.get("tur", "") == "kiran" and not sersem and not q.has("kop"):
			_kiran(q, dt, d)
		if (q.hit > 0.0 and q.get("tur", "") != "kiran") or d < 0.6 or q.get("dur", 0.0) > 0.0:
			sp = 0.0
		q["dur"] = maxf(0.0, float(q.get("dur", 0.0)) - dt)
		# kalkış ve duruş ani olmaz
		q["hz"] = move_toward(float(q.get("hz", 0.0)), sp, dt * (4.5 if sp > float(q.get("hz", 0.0)) else 9.0)) if q.hit <= 0.0 else 0.0
		var st: float = float(q.hz) * dt
		var yurudu := false
		if st > 0.0:
			if _git(q, vx * st, vz * st):
				yurudu = true
			else:
				if q.ch:
					q["dolan"] = 5.0
				var b0 := atan2(vz, vx)
				var bitti := false
				for sg in [q.turn, -q.turn]:
					for k in range(1, 7):
						var a: float = b0 + sg * k * 0.5
						if _bos(q.x + cos(a) * 0.55, q.z + sin(a) * 0.55):
							_git(q, cos(a) * st, sin(a) * st)
							q.side_a = a
							q.side_t = 0.45 + randf() * 0.4
							q.turn = sg
							q.wander = a
							bx = cos(a)
							bz = sin(a)
							bitti = true
							yurudu = true
							break
					if bitti:
						break
				if not bitti:
					q.turn = -q.turn
			var l := maxf(Vector2(bx, bz).length(), 0.001)
			var yn := 1.0 - exp(-dt * 9.0)
			q.walk += st * 6.0
			q.fx = lerpf(q.fx, bx / l, yn)
			q.fz = lerpf(q.fz, bz / l, yn)
		q.mv = 0.6 if yurudu else 0.0
		# saldırı
		if q.has("insan"):
			if q.has("sal"):   # savurdu: 0,3 sn sonra iner; o arada çekilen ya da vuran kurtulur
				q.sal -= dt
				if q.hit > 0.0:
					q.erase("sal")
				elif q.sal <= 0.0:
					q.erase("sal")
					if d < 1.15:
						o.hasar_al(float(q.dmg))
			elif q.ai == "hostile" and not q.gun and d < 1.0 and q.cd <= 0.0 and q.hit <= 0.0 and not Oturum.gorunmez:
				q.cd = 1.2
				q["sal"] = 0.3
		elif hn == null and d < 0.8 and q.cd <= 0.0 and q.get("tur", "") != "kiran" and (q.hit <= 0.0 or _agir(q)) and not Oturum.gorunmez:
			q.cd = 1.1
			var ark: bool = kusat and (-dx * o.fx - dz * o.fz) / d < -0.3   # arkadan gelen daha çok vurur
			o.hasar_al((float(TUR[q.get("tur", "normal")][2]) + (zorluk() - 1) * 2.6) * (1.35 if Oturum.gercekci() else 1.0) * (1.4 if ark else 1.0))
			if ark:
				o.hud.yukselen(o.px, o.pz, "ARKADAN!", Color("#ff8a6a"), 2.5)
			if q.get("tur", "") == "zehir" and not Oturum.god:
				o.zehir = maxf(o.zehir, 6.0)
			Ses.cal("hit", 0.5)
		# görünüm
		var k: Node3D = q.node
		if d > 23.0:   # ekranın çok dışında: çizme, poz hesaplama
			k.visible = false
			continue
		k.visible = true
		k.position = Vector3(q.x, 0, q.z)
		k.yaw = atan2(q.fx, q.fz)
		k.walk = q.walk
		k.move = q.mv
		k.crouch = 2 if float(q.get("ye", 0.0)) > 0.0 and not q.ch else 0
		if k.crouch == 2:   # yerken başı iner kalkar
			k.walk = Time.get_ticks_msec() * 0.006
		k.swim = false
		if q.has("insan"):   # silahlı nişan alır, silahsız sallar
			var sv: bool = q.ai == "hostile"
			k.atk_var = false
			k.vt = -1.0
			if q.gun:
				var nisan_: bool = sv and d < 11.5
				k.iki_el = nisan_
				k.gun_a = 0.75
				if nisan_:
					var gr := maxf(0.0, float(q.gt) - 1.35) * 2.0   # ateşten hemen sonra geri tepme
					k.atk_var = true
					k.atk = -1.5 + minf(0.5, gr)
					k.gun_a = 1.5 - minf(0.6, gr)
					k.atk_y = 0.0
					k.atk_z = 0.0
			elif q.cd > 0.7 and sv and d < 1.6:
				k.vt = clampf((1.2 - float(q.cd)) / 0.5, 0.0, 1.0)
				k.vtip = SILAH.hareket(k.tool_id, int(q.x * 3.0) % 4)
		k.flash_ayarla(0.7 if q.hit > 0.0 else 0.0)
		k.lunge = sin(PI * pow(clampf((1.1 - q.cd) / 0.45, 0.0, 1.0), 0.6)) if q.cd > 0.65 and q.cd <= 1.1 and not q.has("insan") else 0.0
		if q.has("kop"):
			k.kol_yuk = move_toward(k.kol_yuk, 0.0 if q.mv > 0.0 else 0.25 + 0.3 * sin(tt_yum + q.x * 5.0), dt * 6.0)
		if q.has("kus"):
			k.kol_yuk = move_toward(k.kol_yuk, 0.0 if q.ch or q.mv > 0.0 else 0.55 + 0.45 * sin(tt_yum + q.x * 3.0), dt * 6.0)
		if k.lunge > 0.0 and not q.has("insan"):
			k.position += Vector3(q.fx, 0, q.fz).normalized() * 0.22 * k.lunge
		k.hirs = move_toward(k.hirs, 1.0 if q.ch or q.has("insan") or d < 4.0 else 0.0, dt * 2.4)
		k.poz()
		if q.get("yerde", 0.0) > 0.0:   # levyeyle yere serilen
			q["yerde"] = float(q.yerde) - dt
		if k.surun or q.get("yerde", 0.0) > 0.25:
			k.transform = _yat(k, 1.0)
		elif q.hit > 0.0 and not _agir(q):   # darbe: gövde geriye savrulur
			var sv2 := sin(clampf(q.hit / 0.2, 0.0, 1.0) * PI)
			k.transform = Transform3D(Basis(Vector3(-q.fz, 0, q.fx).normalized(), 0.34 * sv2) * k.transform.basis, k.transform.origin + Vector3(-q.fx, 0, -q.fz) * 0.06 * sv2)
		q.golge.position = Vector3(q.x, 0, q.z)
	dt = dt0
	# eski yağmaları temizle
	for p in o.toplananlar.duplicate():
		if p.has("omur"):
			p.omur -= dt
			if p.omur <= 0.0 or not p.alive:
				if p.mi:
					p.mi.queue_free()
				o.toplananlar.erase(p)
