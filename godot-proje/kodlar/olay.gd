extends Node
## Yolda karşına çıkanlar: yardım isteyen, yanan kulübe, tuzak (ya da gerçekten yaralı), terk edilmiş kervan.
## _bayrak: olG (en erken yeni olay günü), olN {tür: kaç kez}, olB [{g, k}] (kurtarılanın geri ödeyeceği gün), olK [görülen kişiler]. Olayın kendisi kayda girmez: bölgeden çıkınca biter.
const KARAKTER := preload("res://kodlar/karakter.gd")
const EFEKT := preload("res://kodlar/efekt.gd")
const ATES := preload("res://kodlar/ates.gd")
const UI := preload("res://kodlar/ui.gd")
const GLB := "res://varliklar/olay.glb"
const YOK := ["inis", "ogretici", "kurtbeli", "tesis", "sualti", "hapishane", "burgaz", "sarnic"]
const TUR := ["yardim", "yangin", "tuzak", "kervan"]
# [ad, cins, model, kurtulunca, yemek verince, geri ödemesi (söz, eşya)]
const KISI := [
	["POSTACI HİKMET", "m", "isz", "Otuz yıl köpek kovaladı beni. Alışığım sanıyordum.", "Çantamda sahibine ulaşmamış üç mektup var. Onları götürmeden ölmem.", "Postacı Hikmet kapına bir paket bırakmış.", {"konserve": 3, "bandaj": 2}],
	["ÖĞRETMEN SEVİM", "f", "dok", "Ders zili çalmadan bitti, çok şükür.", "On iki öğrencim var, güneyde bir ambarda. Bu gece onlara seni anlatacağım.", "Öğretmen Sevim’in çocukları sana bir torba toplamış.", {"tohum": 4, "kumas": 5}],
	["TESİSATÇI RIZA", "m", "ins", "Anahtarımı kafasına geçirdim, dönüp teşekkür bile etmedi.", "Borcum borç. Su basan her yerde beni ararsın.", "Tesisatçı Rıza yolun kenarına malzeme bırakmış.", {"demir": 5, "bakir": 2}],
	["TERZİ NERMİN", "f", "cif", "Makası bırakmadım elimden. Bıraksam ölürdüm.", "Ölçünü aldım, merak etme. Omuzların çökmüş senin.", "Terzi Nermin sana bir bohça yollamış.", {"kumas": 7, "deri": 2}],
	["TAKSİCİ BURHAN", "m", "ask", "Taksimetre hâlâ açık ağabey. Üç yüz kırk gündür.", "Bir gün araba bulursam seni bedava gezdiririm.", "Taksici Burhan bir bidon benzin bırakmış.", {"benzin": 1, "pil": 2}],
	["HEMŞİRE GÜLÇİN", "f", "dok", "Nabzım yüz kırk. Seninki de öyledir.", "Yaraların pis duruyor. Al şunu, geri verme.", "Hemşire Gülçin adına bir kutu ayırmış.", {"ilkYardim": 1, "bandaj": 3}],
]
const GUNLUK := [
	["“Yedi aileyiz, bir araba. Çocuklar içeride yatıyor, biz yürüyoruz.”", "“Teker bu gece kırıldı. Dede ‘siz gidin’ dedi. Kimse gitmedi.”", {"konserve": 3, "su": 2, "kumas": 4}],
	["“Bugün düğün yaptık. Gelin duvağını perdeden diktik.”", "“Sesimizi duydular. Olsun. Bir gece de biz güldük.”", {"kumas": 6, "konserve": 2, "bandaj": 2}],
	["“Kara Bayrak haraç istedi. Yarısını verdik, yarısını tabana sakladık.”", "“Okuyan alsın. Onlara kalmasın da kime kalırsa kalsın.”", {"mermi": 8, "celik": 2, "benzin": 1}],
	["“Denize üç gün kaldı diyorlar. Oğlum hiç deniz görmedi.”", "Son sayfada bir çocuk resmi: mavi bir çizgi, üstünde bir güneş.", {"pil": 2, "konserve": 3, "tohum": 4}],
]
var o: Node3D
var _t := 0.0
var _bas := 0.0
var e := {}               # süren olay
var _dug: Array = []      # olaya ait düğümler
var _eng: Array = []      # kapattığı hücreler


func kur(oyun: Node3D) -> void:
	o = oyun


func b(k: String) -> int:
	return int(o._bayrak.get(k, 0))


func _olur() -> bool:
	return ResourceLoader.exists(GLB) and not (o.bolge in YOK or Oturum.kapali(o.bolge) or o.ic or o.olu or o.kilit) and (o.final_yon == null or o.final_yon.b() == 0)


func kare(dt: float) -> void:
	if not e.is_empty() and not o.ic:
		_kare(dt)
	_t += dt
	if _t < 1.0:
		return
	_t = 0.0
	_bas += 1.0
	_odeme()
	if not e.is_empty() or _bas < 50.0 or not _olur() or o.gun < maxi(2, b("olG")) or o.tod < 0.25 or o.tod > 0.72:
		return
	if o.bolge == "sessiz_vadi" and b("cem") == 0 or not o.npc_yon.dalga.is_empty() or not o.kis_yon._hv.is_empty() or o.boss_yon.q != null or not o.baskin_yon.grp.is_empty():
		return
	for q in o.zombi_yon.liste:
		if q.ch and Vector2(q.x - o.px, q.z - o.pz).length() < 14.0:
			return
	if randf() < 0.03:
		cagir()


## Bir olay başlatır. tur boşsa en az görüleni seçer.
func cagir(tur := "") -> bool:
	if not e.is_empty():
		return false
	var N: Dictionary = o._bayrak.get("olN", {})
	if tur == "":
		var L := TUR.duplicate()
		L.shuffle()
		L.sort_custom(func(x, y): return int(N.get(x, 0)) < int(N.get(y, 0)))
		tur = L[0]
	var p: Vector2 = o.kis_yon._yer(17.0, 28.0, 1.5 if tur in ["yangin", "kervan"] else 0.9)
	if p == Vector2.INF or p.distance_to(Vector2(o.px, o.pz)) < 14.0:
		return false
	Modeller.glb_ekle(GLB)
	e = {"k": tur, "x": p.x, "z": p.y, "t": 0.0, "a": 0, "n": int(N.get(tur, 0)), "yak": false}
	N[tur] = e.n + 1
	o._bayrak["olN"] = N
	o._bayrak["olG"] = o.gun + 1
	call("_" + tur + "_kur")
	return true


func _bitir(sure := 0.0) -> void:
	var D := _dug
	var G := _eng
	_dug = []
	_eng = []
	e = {}
	for i in range(o.ix_liste.size() - 1, -1, -1):
		if str(o.ix_liste[i].id).begins_with("ol_"):
			o.ix_liste.remove_at(i)
	if str(o.harita_yon.isaret.get("ol", "")) != "":
		o.harita_yon.isaret = {}
	var sil := func() -> void:
		for n in D:
			if is_instance_valid(n):
				n.queue_free()
		for i in G:
			o.engel[i] = 0
	if sure <= 0.0:
		sil.call()
	else:
		get_tree().create_timer(sure, false).timeout.connect(sil)


# ------------------------------------------------------------ ortak parçalar
func _model(ad: String, x: float, z: float, yaw := 0.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Modeller.mesh(ad)
	m.position = Vector3(x, 0, z)
	m.rotation.y = yaw
	o.add_child(m)
	_dug.append(m)
	return m


func _kapat(hx: float, hz: float, x: float = e.x, z: float = e.z) -> void:
	for i in range(floori((x - hx) * 2.0), ceili((x + hx) * 2.0)):
		for j in range(floori((z - hz) * 2.0), ceili((z + hz) * 2.0)):
			if i >= 0 and j >= 0 and i < o.R2 and j < o.R2 and o.engel[j * o.R2 + i] == 0:
				o.engel[j * o.R2 + i] = 1
				_eng.append(j * o.R2 + i)


func _ix(id: String, x: float, z: float, r: float, lab: Callable, fn: Callable) -> void:
	o.ix_liste.append({"id": "ol_" + id, "x": x, "z": z, "r": r, "fn": fn, "lab": lab})


func _isaret(ad: String) -> void:
	if o.harita_yon.isaret.is_empty():
		o.harita_yon.isaret = {"x": e.x, "z": e.z, "ad": ad, "ol": "1"}


func _kisi(ad: String, cins: String, model: String, x: float, z: float) -> Dictionary:
	var k := KARAKTER.new()
	o.add_child(k)
	k.kur(cins, model, false, true)
	var gl := MeshInstance3D.new()
	gl.mesh = Modeller._meshler_ham.get("shadow")
	gl.material_override = o._golge_mat(0.35)
	o.add_child(gl)
	var yz: String = {"ask": "asker", "isz": "issiz", "cif": "ciftci", "ins": "insaat", "dok": "doktor"}[model] + ("_k" if cins == "f" else "_e")
	var n := {"id": "olK", "ad": ad, "x": x, "z": z, "yaw": 0.0, "node": k, "golge": gl, "yuz": yz, "ln": ["…"], "gorlar": []}
	k.position = Vector3(x, 0, z)
	gl.position = k.position
	k.poz()
	o.npc_yon.liste.append(n)
	_dug.append(k)
	_dug.append(gl)
	return n


func _kisi_sil(n: Dictionary) -> void:
	o.npc_yon.liste.erase(n)
	for k in ["node", "golge"]:
		if is_instance_valid(n[k]):
			_dug.erase(n[k])
			n[k].queue_free()


## Kişi yürüyüp gider, ekrandan çıkınca silinir
func _ugurla(n: Dictionary) -> void:
	n["gider"] = true
	o.npc_yon.liste.erase(n)
	var k: Node3D = n.node
	var gl: Node3D = n.golge
	_dug.erase(k)
	_dug.erase(gl)
	k.otur = 0.0
	k.kol_yuk = 0.0
	var y := Vector2(n.x - o.px, n.z - o.pz).normalized()
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		if not is_instance_valid(k):
			return
		var h := y * 2.0 / 30.0
		for a in [0.0, 0.6, -0.6, 1.3, -1.3]:
			var u := h.rotated(a)
			if o.bos_mu(n.x + u.x * 4.0, n.z + u.y * 4.0, 0.25):
				n.x += u.x
				n.z += u.y
				k.yaw = atan2(u.x, u.y)
				break
		k.position = Vector3(n.x, 0, n.z)
		gl.position = k.position
		k.move = 0.8
		k.walk = t * 8.0
		k.poz(), 0.0, 9.0, 9.0)
	tw.tween_callback(func() -> void:
		if is_instance_valid(k):
			k.queue_free()
		if is_instance_valid(gl):
			gl.queue_free())


func _sac(L: Dictionary, x: float, z: float) -> void:
	var i := 0
	for id in L:
		if o.ESYALAR.has(id):
			o.yere_birak(id, int(L[id]), x + cos(i * 1.3 + 0.4) * 0.9, z + 0.5 + absf(sin(i * 1.3)) * 0.7, 600.0)
			i += 1


func _kapa() -> void:
	o.get_tree().paused = false


func _d() -> float:
	return Vector2(e.x - o.px, e.z - o.pz).length()


## Kim? Daha önce çıkmayanlardan
func _sec() -> int:
	var g: Array = o._bayrak.get("olK", [])
	var L: Array = range(KISI.size()).filter(func(i): return not g.any(func(q): return int(q) == i))
	if L.is_empty():
		g = []
		L = range(KISI.size())
	var i: int = L.pick_random()
	g.append(i)
	o._bayrak["olK"] = g
	return i


## Yemek verilen kişi üç gün sonra borcunu öder: üs varsa ambara, yoksa çantaya
func _odeme() -> void:
	var L: Array = o._bayrak.get("olB", [])
	if L.is_empty() or o.ic or o.olu or o.get_tree().paused or int(L[0].g) > o.gun or o.tod < 0.25:
		return
	var K: Array = KISI[int(L[0].k)]
	L.pop_front()
	o._bayrak["olB"] = L
	for id in K[6]:
		o.ver(id, int(K[6][id]))
	o.hud.duyur("İyilik geri döndü", K[5], 4.2)
	Ses.cal("level", 0.7)


func _kare(dt: float) -> void:
	e.t += dt
	var d := _d()
	if d > 60.0 or (o.tod > 0.86 and not e.yak):      # uzaklaştın ya da gece oldu: iz kaybolur
		if e.has("kisi") and not e.kisi.is_empty():
			o.npc_yon.liste.erase(e.kisi)
		_bitir()
		return
	call("_" + str(e.k) + "_kare", dt, d)


# ------------------------------------------------------------ 1) yardım isteyen
func _yardim_kur() -> void:
	e["ki"] = _sec()
	var K: Array = KISI[e.ki]
	e["kisi"] = _kisi(K[0], K[1], K[2], e.x, e.z)
	e.kisi.node.kol_yuk = 1.0
	e["can"] = 100.0
	e["z"] = float(e.z)
	e["zl"] = []
	for i in 3 + mini(2, int(o.lvl / 6.0)):
		for dn in 20:
			var a := randf() * TAU
			var r := randf_range(2.6, 4.6)
			if o.bos_mu(e.x + cos(a) * r, e.z + sin(a) * r, 0.3):
				e.zl.append(o.zombi_yon.yarat(e.x + cos(a) * r, e.z + sin(a) * r))
				break
	_isaret("Yardım isteyen")
	Ses.cal("urperti", 0.6)
	o.hud.duyur("Biri bağırıyor", "“İmdat! Kimse yok mu!” Haritada işaretli.", 3.6)


func _yardim_kare(dt: float, d: float) -> void:
	var n: Dictionary = e.kisi
	if e.a > 0:
		return
	var k: Node3D = n.node
	k.kol_yuk = 0.6 + 0.4 * sin(e.t * 7.0)
	n.yaw = atan2(o.px - n.x, o.pz - n.z)
	e.zl = e.zl.filter(func(q): return o.zombi_yon.liste.has(q))
	if d < 20.0:
		e.yak = true
	e["bt"] = float(e.get("bt", 0.0)) - dt
	if e.bt <= 0.0:
		e.bt = 2.6
		if d < 26.0:
			o.hud.yukselen(n.x, n.z, ["İmdat!", "Buradayım!", "Çabuk ol!"][randi() % 3], Color("#ffe9b0"), 2.3)
		for q in e.zl:
			if not q.ch:
				q.snd = {"x": n.x, "z": n.z, "t": 5.0}
	if e.yak:
		for q in e.zl:
			if not q.ch and Vector2(q.x - n.x, q.z - n.z).length() < 1.9:
				e.can -= dt * 1.3
	n.ad = "%s %%%d" % [KISI[e.ki][0], maxi(1, int(e.can))]
	if e.can <= 0.0:
		var x: float = n.x
		var z: float = n.z
		_kisi_sil(n)
		o.zombi_yon.yarat(x, z)
		EFEKT.kan(o, x, z, true)
		o.hud.duyur("Yetişemedin", "Sesi kesildi.", 3.0)
		_bitir()
	elif e.zl.is_empty():
		e.a = 1
		n.ad = KISI[e.ki][0]
		k.kol_yuk = 0.0
		o.xp_ekle(40)
		o.hud.duyur("Kurtardın", "Yanına git, konuş.", 2.6)


func _yardim_konus() -> void:
	var dlg = o.npc_yon.dlg
	var K: Array = KISI[e.ki]
	var n: Dictionary = e.kisi
	if e.a == 0:
		o.hud.yukselen(n.x, n.z, "Önce şunları indir!", Color("#ffe9b0"), 2.3)
		_kapa()
		return
	var git := func(yemek: bool) -> void:
		_kapa()
		_ugurla(n)
		if yemek:
			var L: Array = o._bayrak.get("olB", [])
			L.append({"g": o.gun + 3, "k": e.ki})
			o._bayrak["olB"] = L
		_bitir()
	dlg.dizi([[K[0], K[3]]], func() -> void:
		var S: Array = []
		if int(o.envanter.get("konserve", 0)) > 0:
			S.append(["Al, yolda yersin. (1 konserve)", func() -> void:
				o._al("konserve")
				o.xp_ekle(60)
				dlg.dizi([[K[0], K[4]]], func() -> void: git.call(true))])
		S.append(["Kendine dikkat et.", func() -> void:
			o.xp_ekle(20)
			o.ver("bandaj", 1)
			dlg.dizi([[K[0], "Sen de. Şunu al, bende fazla var."]], func() -> void: git.call(false))])
		dlg.soyle(K[0], "Üç gündür bir lokma yemedim. Yine de yola çıkarım, burada durulmaz.", S, func() -> void: git.call(false)))


# ------------------------------------------------------------ 2) yanan kulübe
func _yangin_kur() -> void:
	e["m"] = _model("olKulube", e.x, e.z)
	_kapat(1.4, 1.2)
	e["al"] = []
	for p in [[-0.85, 1.0, 1.15], [0.85, 1.05, 1.15], [0.1, 2.25, 0.2], [-0.95, 1.95, 0.55], [0.95, 2.0, 0.4]]:
		var a := ATES.new()
		a.position = Vector3(e.x + p[0], p[1], e.z + p[2])
		a.olcek = 0.9
		a.add_to_group("alev")
		o.add_child(a)
		a.scale = Vector3.ONE * 1.2
		_dug.append(a)
		e.al.append(a)
	_ix("yangin", e.x, e.z + 1.75, 1.7, func() -> String: return "KAPI" if e.get("a", 9) == 0 and str(e.get("k")) == "yangin" else "", _yangin_kapi)
	_isaret("Duman")
	Ses.cal("yaniyor", 0.8)
	o.hud.duyur("Bir yer yanıyor", "Dumanı buradan görünüyor. İçeriden ses geliyor.", 3.6)


func _yangin_kare(dt: float, d: float) -> void:
	if e.a != 0:
		return
	if d < 14.0:
		e.yak = true
	if not e.yak:
		return
	e["kt"] = float(e.get("kt", 0.0)) + dt
	for a in e.al:
		a.scale = Vector3.ONE * (1.2 + 1.2 * clampf(e.kt / 55.0, 0.0, 1.0))
	e["bt"] = float(e.get("bt", 0.0)) - dt
	if e.bt <= 0.0:
		e.bt = 4.0
		o.hud.yukselen(e.x, e.z + 1.2, ["Kapı tutuştu!", "Biri var mı!", "Nefes alamıyorum!"][randi() % 3], Color("#ffb070"), 2.4)
	if e.kt > 55.0:
		_yangin_cok()
		o.hud.duyur("Çatı çöktü", "İçeriden artık ses gelmiyor.", 3.4)


func _yangin_cok() -> void:
	e.a = 2
	e.m.mesh = Modeller.mesh("olKul")
	EFEKT.patla(o, e.x, e.z, Color("#3a3430"), 26, 0.8, 3.2, 0.22, 0.9, 0.6)
	EFEKT.patla(o, e.x, e.z, Color("#ff9a3a"), 18, 1.0, 3.6, 0.12, 0.8, 1.2)
	Ses.cal("dusme", 1.0)
	o.sarsinti = maxf(o.sarsinti, 0.1)
	for i in e.al.size():
		if i < 3:
			e.al[i].queue_free()
			_dug.erase(e.al[i])
		else:
			e.al[i].scale = Vector3.ONE * 0.8
			e.al[i].position.y = 0.4
	_bitir(90.0)


func _yangin_kapi() -> void:
	if e.a != 0:
		return
	var su_id := "kirliSu" if int(o.envanter.get("kirliSu", 0)) >= 2 else "su"
	var S: Array = []
	if int(o.envanter.get(su_id, 0)) >= 2:
		S.append(["Kapıyı ıslat, öyle gir. (2 %s)" % str(o.ESYALAR[su_id][0]).to_lower(), func() -> void:
			o._al(su_id)
			o._al(su_id)
			_yangin_gir(6.0)])
	S.append(["Omuz atıp içeri dal.", func() -> void: _yangin_gir(26.0)])
	S.append(["Geri çekil.", _kapa])
	o.get_tree().paused = true
	o.npc_yon.dlg.soyle("SEN", "Kapının kolu elimi yakıyor. İçeride biri öksürüyor.", S, _kapa)


func _yangin_gir(yanik: float) -> void:
	_kapa()
	if o.can <= yanik + 4.0:
		o.ipucu("Bu canla o kapıdan sağ çıkamazsın. Önce yaranı sar.")
		return
	o.hasar_al(yanik)
	Ses.cal("agirKapi", 1.0)
	o.xp_ekle(70)
	var x: float = e.x
	var z: float = e.z + 2.2
	var tur: int = e.n % 3
	_yangin_cok()
	o.get_tree().paused = true
	var dlg = o.npc_yon.dlg
	if tur == 1:      # içeride insan yok
		dlg.dizi([["SEN", "Masada pilli bir teyp. Aynı kaydı döndürüp duruyor: “Biri var mı… Biri var mı…”"], ["SEN", "Kaseti kim koyduysa birinin geleceğini biliyormuş. Çantayı da onun için bırakmış."]], func() -> void:
			_kapa()
			_sac({"pil": 2, "ilkYardim": 1, "mermi": 6, "defineHaritasi": 1}, x, z))
		return
	var n := _kisi("NACİYE NİNE" if tur == 0 else "ÇIRAK EMRE", "f" if tur == 0 else "m", "cif" if tur == 0 else "ins", x, z)
	var soz: Array = [["NACİYE NİNE", "Kocamın kulübesiydi. Yandı gitti, ben kaldım. Hep böyle oluyor."], ["NACİYE NİNE", "Al şu tohumları evladım. O ekemedi, bari sen ek."]] if tur == 0 else [["ÇIRAK EMRE", "Kaynak yapıyordum. Kıvılcım sıçradı… Ustam görse kulağımı çekerdi."], ["ÇIRAK EMRE", "Bunları kurtarabildim. Sende dursun, benim elim titriyor."]]
	dlg.dizi(soz, func() -> void:
		_kapa()
		_ugurla(n)
		_sac({"tohum": 6, "sebze": 3, "kumas": 2} if tur == 0 else {"demir": 5, "celik": 2, "civi": 10}, x, z))


# ------------------------------------------------------------ 3) tuzak
func _tuzak_kur() -> void:
	e["sahte"] = e.n % 3 != 1      # üçte biri gerçekten yaralı
	_model("olAraba", e.x - 1.3, e.z - 0.3, 0.5)
	e["kisi"] = _kisi("YARALI ADAM", "m", "isz", e.x, e.z)
	e.kisi.node.otur = 1.0
	_isaret("Yaralı biri")
	o.hud.duyur("Yol kenarında biri var", "Yerde oturuyor, sana el ediyor.", 3.2)


func _tuzak_kare(dt: float, d: float) -> void:
	if e.a == 2:      # dövüş sürüyor
		if not e.hl.any(func(q): return o.zombi_yon.liste.has(q)):
			e.a = 3
			o.xp_ekle(80)
			o.hud.duyur("Tuzak bozuldu", "Soydukları herkesin eşyası bu arabada.", 3.4)
			_sac({"mermi": 4, "celik": 1, "pil": 2}, e.x - 0.4, e.z)
			_bitir(120.0)
		return
	if e.a != 0:
		return
	e.kisi.node.otur = 1.0
	e["bt"] = float(e.get("bt", 0.0)) - dt
	if d < 12.0 and e.bt <= 0.0:
		e.bt = 5.0
		o.hud.yukselen(e.x, e.z, ["Bacağım…", "Ne olur yaklaş.", "Bir bandajın var mı?"][randi() % 3], Color("#ffe9b0"), 1.9)


func _tuzak_konus() -> void:
	if e.a != 0:
		_kapa()
		return
	_tuzak_sor(false)


func _tuzak_sor(bakti: bool) -> void:
	var dlg = o.npc_yon.dlg
	var S: Array = []
	if not bakti:
		S.append(["Etrafa göz at.", func() -> void:
			dlg.dizi([["SEN", "Çalının dibinde üç taze izmarit. Üçü de başka marka." if e.sahte else "Arkasında uzun bir kan izi var. Buraya kadar sürünmüş."]], func() -> void: _tuzak_sor(true))])
	if int(o.envanter.get("bandaj", 0)) > 0:
		S.append(["Yarasını sar. (1 bandaj)", _tuzak_sar])
	S.append(["Ellerini göster!", _tuzak_tehdit])
	S.append(["Yoluna devam et.", _kapa])
	dlg.soyle("YARALI ADAM", "Üç gündür buradayım. Bacağımı oynatamıyorum. Bir bandaj… Yaklaş, ne olur.", S, _kapa)


func _tuzak_sar() -> void:
	var dlg = o.npc_yon.dlg
	if e.sahte:
		dlg.dizi([["YARALI ADAM", "İyi yürekliymişsin. Yazık."]], func() -> void:
			_kapa()
			_tuzak_bas(2.6, 3.6))
		return
	o._al("bandaj")
	o.xp_ekle(90)
	dlg.dizi([["YARALI ADAM", "Senden önce dört kişi geçti. Biri ayakkabımı aldı."], ["YARALI ADAM", "Adım Yunus. Bunları bir kulübeden toplamıştım, sen benden iyi kullanırsın."]], func() -> void:
		_kapa()
		_sac({"celik": 2, "mermi": 6, "benzin": 1}, e.x, e.z)
		_ugurla(e.kisi)
		_bitir(60.0))


func _tuzak_tehdit() -> void:
	var dlg = o.npc_yon.dlg
	if e.sahte:
		dlg.dizi([["YARALI ADAM", "Hah. Gözün açıkmış. Çıkın lan!"]], func() -> void:
			_kapa()
			_tuzak_bas(6.5, 8.5))
	else:
		dlg.dizi([["YARALI ADAM", "Boş, bak boş! Vurma… Zaten vuracak bir şeyim kalmadı."]], func() -> void: _tuzak_sor(true))


## Haydutlar çıkar. Yaklaşıp sardıysan dibinde, seslendiysen uzakta
func _tuzak_bas(r0: float, r1: float) -> void:
	var x: float = e.kisi.x
	var z: float = e.kisi.z
	_kisi_sil(e.kisi)
	e.kisi = {}
	e.a = 2
	e.yak = true
	var gid := "olay%d" % (Time.get_ticks_msec() % 100000)
	var g := {"al": true, "t0": 1.0e12, "uyeler": [], "bayrak": "raid_ok", "ad": "Tuzakçılar"}
	o.zombi_yon.grup[gid] = g
	e["hl"] = []
	var lv: int = clampi(o.zombi_yon.zorluk(), 1, 3)
	var ekle := func(hx: float, hz: float, silah: bool) -> void:
		var q: Dictionary = o.zombi_yon.yarat_insan(hx, hz, silah, gid, lv)
		q.ad = "TUZAKÇI"
		q.ai = "hostile"
		q.cd = 0.8
		g.uyeler.append(q)
		e.hl.append(q)
	ekle.call(x, z, false)
	for i in 2:
		for dn in 40:
			var a := randf() * TAU
			var r := randf_range(r0, r1)
			var h := Vector2(o.px + cos(a) * r, o.pz + sin(a) * r)
			if o.bos_mu(h.x, h.y, 0.3) and not o.suda_mi(h.x, h.y):
				ekle.call(h.x, h.y, i == 1 and lv > 1)
				break
	Ses.cal("urperti", 0.9)
	o.hud.duyur("Tuzak!", "Üç kişiler.", 2.0)


# ------------------------------------------------------------ 4) terk edilmiş kervan
func _kervan_kur() -> void:
	_model("olKervan", e.x, e.z)
	_kapat(1.15, 0.7)
	e["bv"] = [0, 0, 0]
	e["g"] = GUNLUK[e.n % GUNLUK.size()]
	var Y := [[-1.5, 1.9], [1.3, 1.5], [2.4, -0.2]]
	e["bm"] = []
	for i in 3:
		var bx: float = e.x + Y[i][0]
		var bz: float = e.z + Y[i][1]
		e.bm.append(_model("olBavul", bx, bz, [0.4, -0.3, 1.2][i]))
		_ix("bavul%d" % i, bx, bz, 1.4, func() -> String: return "BAVULU AÇ" if e.has("bv") and e.bv[i] == 0 else "", _bavul.bind(i))
	_ix("gunluk", e.x - 0.3, e.z + 1.1, 1.3, func() -> String: return "DEFTERİ OKU" if e.has("bv") and e.a == 0 else "", _defter)
	for i in 3 + mini(3, int(o.lvl / 5.0)):
		for dn in 20:
			var a := randf() * TAU
			var r := randf_range(2.6, 5.0)
			if o.bos_mu(e.x + cos(a) * r, e.z + sin(a) * r, 0.3):
				o.zombi_yon.yarat(e.x + cos(a) * r, e.z + sin(a) * r)["dur"] = 40.0
				break
	_isaret("Terk edilmiş araba")
	o.hud.duyur("Yolda bir kervan var", "Kıpırdamıyor. Başında zombiler dolanıyor.", 3.4)


func _kervan_kare(_dt: float, d: float) -> void:
	if d < 6.0:
		e.yak = true


func _temiz_mi() -> bool:
	for q in o.zombi_yon.liste:
		if not q.has("insan") and Vector2(q.x - e.x, q.z - e.z).length() < 5.0 and q.ch:
			o.ipucu("Önce etrafındaki zombileri temizle.")
			return false
	return true


func _defter() -> void:
	if e.a != 0 or not _temiz_mi():
		return
	e.a = 1
	Ses.cal("paper", 0.9)
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi([["DEFTER", e.g[0]], ["DEFTER", e.g[1]]], func() -> void:
		_kapa()
		o.xp_ekle(30)
		_kervan_bak())


func _bavul(i: int) -> void:
	if not e.has("bv") or e.bv[i] != 0 or not _temiz_mi():
		return
	e.bv[i] = 1
	e.bm[i].mesh = Modeller.mesh("olBavulA")
	Ses.cal("sandik", 0.9)
	o.xp_ekle(15)
	var id: String = e.g[2].keys()[i]
	_sac({id: e.g[2][id]}, e.bm[i].position.x, e.bm[i].position.z)
	_kervan_bak()


func _kervan_bak() -> void:
	if e.a == 1 and not 0 in e.bv:
		_bitir(120.0)


# ------------------------------------------------------------
## npc.gd sorar
func konus(n: Dictionary) -> bool:
	if str(n.id) != "olK" or e.is_empty():
		return false
	o.get_tree().paused = true
	call("_" + str(e.k) + "_konus")
	return true


func _yangin_konus() -> void:
	_kapa()


func _kervan_konus() -> void:
	_kapa()
