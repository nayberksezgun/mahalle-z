extends "res://kodlar/yan_bolum.gd"
## Yeşilköy (finalden sonra): meydandaki dinamonun ışığını geceler boyu ayakta tut. Her gece bir öncekinden zor, sonu yok.
## _bayrak.yes: 0 Nurcan'la konuş · 1 geceler. yesN: atlatılan gece · yesO: okçu sayısı · yesJ: dinamo gücü
const N_ := "MUHTAR NURCAN"
const V_ := "USTA VEYSEL"
const G_ := "GÜLLÜ"
const M := Vector2(61.5, 69.5)     # dinamonun yeri (caminin önü, ana yolun kıyısı)
const DALGA := 3
const SOZ := {
	1: [[V_, "Söndü sandım. Söndü sandım ama sönmedi."], [N_, "Kırk kişiydik. Bu gece uyuyan otuz kişi oldu. İlk defa."]],
	2: [[G_, "Ben saydım. Bir ara dokuz tanesi ışığa yapıştı."], [V_, "Sen onları sayacağına uyu kızım."]],
	3: [[V_, "Dinamoyu kardeşinin kaydından öğrendim. “Işık yanıyorsa biri bekliyordur.”"], ["SEN", "Bana da öyle derdi."]],
	4: [[N_, "Sırt köyden iki aile geldi. Işığı görmüşler."], [G_, "Birinin kedisi var. Kedi!"]],
	5: [["ATLAS", "“Yeşilköy, duyuyor musunuz? Haritaya sizi de yazdım. Artık boş bir yer değilsiniz.”"], [N_, "Yazmış… Duydunuz mu, bizi yazmış."], ["SEN", "Yeşilköy ayakta."]],
	7: [[V_, "Bir hafta. Bu dinamoyu üç günlük yapmıştım."], [N_, "Seksen kişi olduk. Okulu temizliyoruz."]],
	10: [["RASİM", "“Yukarıdan bakıyorum. Koca karanlıkta tek nokta sizsiniz.”"], [G_, "O nokta benim. Ben el sallıyorum."]],
	15: [[N_, "Artık gece olunca kimse kapısını kilitlemiyor. Bunu yazın bir yere."]],
}
var _ac := false            # gece sürüyor
var _can := 100.0
var _dalga := 0
var _ara := 0.0
var _sur := 0.0
var _kol: Node3D
var _isik: Node3D
var _okcu: Array = []
var _vur_t := 0.0


func _init() -> void:
	K = "yes"
	SON = 99


func _en() -> float:
	return 100.0 + 35.0 * int(bv("J"))


func _gece() -> int:
	return int(bv("N")) + 1


func _kur() -> void:
	_ix("dinamo", M + Vector2(0, 0.9), 1.9, func() -> String: return "IŞIĞI YAK" if b() == 1 and not _ac else "", _yak)
	_kisi("yesN_", N_, M + Vector2(-2.6, 0.2), 0.5, "f", "npc_sevgi")
	_kisi("yesV", V_, M + Vector2(1.7, -0.2), -0.7, "m", "ins")
	_kisi("yesG", G_, M + Vector2(-3.7, 0.7), 0.7, "f", "npc_elif")


func _basla() -> void:
	Modeller.glb_ekle("res://varliklar/verici.glb")
	_model("vpDinamo", M)
	_kapat(M, 0.9, 0.7)
	_kol = _model("vpKol", M + Vector2(0, 0.26), 0.0, 0.88)
	if o.lamba_yon != null:
		var L: Array = []
		for p in [M + Vector2(-4.4, 1.2), M + Vector2(4.4, 1.0), M + Vector2(0, 5.0)]:
			L.append({"x": p.x, "z": p.y, "m": 0, "i": 0, "uc": Vector3(p.x, 3.4, p.y), "t": Transform3D(Basis.IDENTITY, Vector3(p.x, 0, p.y)), "yes": 1})
		o.lamba_yon.ekle(L)
	_isiklar(false)
	_okcu_kur()
	_yer_ac()


func _isiklar(acik: bool) -> void:
	if o.lamba_yon == null:
		return
	for l in o.lamba_yon.liste:
		if l.has("yes"):
			l.i = 1 if acik else 0
	o.lamba_yon.yenile()


func _okcu_kur() -> void:
	while _okcu.size() < int(bv("O")):
		var i := _okcu.size()
		var p: Vector2 = M + [Vector2(-1.9, -0.9), Vector2(2.6, 1.2), Vector2(-2.2, 2.0)][i % 3]
		var n := _kisi("yesO%d" % i, "NÖBETÇİ", p, 0.0, ["m", "f", "m"][i % 3], ["cif", "isz", "itf"][i % 3], "", Color.WHITE, "zipkinAtici")
		n["ln"] = ["Sen dinamoya bak, ben uzağa bakarım.", "Elim titremiyor artık."]
		_okcu.append({"n": n, "t": 1.0 + i * 0.5})


func konus(n: Dictionary) -> bool:
	match str(n.id):
		"yesN_":
			if b() == 0:
				_konus([[N_, "Işığı gördün de geldin, değil mi? Üç gecedir yakıyoruz."], ["SEN", "Üç kısa, bir uzun. Kim öğretti size?"], [N_, "Radyo. Bir çocuk konuşurdu geceleri. Kardeşine."],
					["SEN", "Buldu kardeşini."], [N_, "O zaman sıra bizde. Gidecek vapurumuz yok, kırk kişiyiz. Biz burada kalacağız."],
					[V_, "Dinamo dönerse ışık yanar. Işık yanarsa dağdakiler bizi bulur. Zombiler de bulur, orası ayrı."], [N_, "Gece onu ayakta tutarsan, sabah bu köy bir gün daha köydür."]], func() -> void:
						_ilerle(1, "Yeşilköy’ün geceleri", "Hazır olunca meydandaki dinamoyu çalıştır.", 200))
			elif _ac:
				_konus([[N_, "Dinamoya bak! Sönerse bizi karanlıkta bulurlar!"]])
			else:
				var g := _gece()
				_konus([[N_, "%d gece geçti. Köy hâlâ burada." % (g - 1) if g > 1 else "Hazır olunca dinamoyu çalıştır. Biz evlerdeyiz."],
					[N_, "Bu gece %d kadar bekliyoruz.%s" % [_kac(1) + _kac(2) + _kac(3), " Dağdan iri bir ses geldi, haberin olsun." if g % 5 == 0 else ""]]])
			return true
		"yesV":
			_konus([[V_, ["Kolu ben çeviriyorum. Yorulunca Güllü çeviriyor.", "Işığa yapışanı önce indir. Kasa sağlam ama o kadar da değil.", "Çit de kurabilirsin. Taş, odun, ne varsa."][randi() % 3]]])
			return true
		"yesG":
			_konus([[G_, ["Kaçıncı gece biliyor musun? Ben biliyorum. %d." % int(bv("N")), "Azra diye bir kız varmış radyoda. Saklambaçta bulunmuyormuş. Ben bulurdum.", "Işık yanınca gözlerimi kısıyorum, yıldız gibi oluyor."][randi() % 3]]])
			return true
	return false


func _kac(d: int) -> int:
	return mini(2 + _gece() + d, 15)


func _yak() -> void:
	_sor([], V_, "%d. gece. Kolu çevirince geri dönüş yok, sabaha kadar gelirler. Hazır mısın?" % _gece(), [["Çevir", _gece_bas], ["Daha değil", func() -> void: pass]])


func _gece_bas() -> void:
	_ac = true
	_can = _en()
	_dalga = 0
	_ara = 4.0
	o.tod = 0.79
	_isiklar(true)
	Ses.cal("agirKapi", 0.8, 1.3)
	o.hud.duyur("%d. gece" % _gece(), "Dinamonun ışığını sabaha kadar koru.", 3.4)
	o.dg_goster()


func _dalga_gonder() -> void:
	_dalga += 1
	_sur = 0.0
	var g := _gece()
	var hp := minf(3.0 + 0.35 * (g - 1), 11.0)
	var L := _saldir(M, _kac(_dalga), 13.0, 19.0, hp)
	for i in L.size():
		if i % 2 == 0:   # yarısı ışığa yürür, yarısı sana
			var a := TAU * i / maxf(1.0, L.size())
			L[i].ch = false
			L[i]["kus"] = M + Vector2.from_angle(a) * 1.05
		else:
			L[i]["dalgaz"] = 1
	if g % 5 == 0 and _dalga == DALGA:
		for q in _saldir(M, mini(3, g / 5), 14.0, 19.0, 4.0 + g * 0.3, "kiran"):
			q["dalgaz"] = 1
	o.hud.duyur("%d. dalga" % _dalga, "Son dalga!" if _dalga == DALGA else "Işığa geliyorlar.", 2.4)
	Ses.zombi_fark()


func _kalan() -> Array:
	return o.zombi_yon.liste.filter(func(q): return q.has("yb"))


func _kare(dt: float) -> void:
	for q in _okcu:
		_okcu_kare(q, dt)
	if not _ac:
		return
	if _kol != null:
		_kol.rotation.z -= dt * 5.0
	o.tod = clampf(o.tod, 0.79, 0.93)
	o.zombi_yon.son_dogma = 5.0      # bölgenin kendi zombileri araya karışmasın
	var L := _kalan()
	if _ara > 0.0:
		_ara -= dt
		if _ara <= 0.0:
			_dalga_gonder()
		return
	_sur += dt
	var yapisan := 0
	for q in L:
		if q.has("kus") and Vector2(q.x - M.x, q.z - M.y).length() < 1.7:
			yapisan += 1
		elif _sur > 50.0:            # bir yere takılan, oyuncunun üstüne gelsin
			q.erase("kus")
			q.ch = true
			q["dalgaz"] = 1
	if _sur > 80.0:                  # hâlâ gelemeyen, başka yönden gelsin
		_sur = 50.0
		for q in L:
			if Vector2(q.x - o.px, q.z - o.pz).length() > 9.0:
				for y in _saldir(M, 1, 11.0, 15.0, float(q.hp), str(q.get("tur", ""))):
					y["dalgaz"] = 1
				q.node.queue_free()
				q.golge.queue_free()
				o.zombi_yon.liste.erase(q)
	if yapisan > 0:
		_can -= dt * 1.1 * yapisan
		_vur_t -= dt
		if _vur_t <= 0.0:
			_vur_t = 0.7
			Ses.cal("bmetal", 0.5, 0.8)
			o.EFEKT.toz(o, M.x, M.y)
		if _can <= 0.0:
			_sondu()
			return
	if L.is_empty():
		if _dalga >= DALGA:
			_kazandi()
		else:
			_ara = 6.0
			o.hud.duyur("Bir nefes", "Sıradaki dalga geliyor.", 2.0)


func _okcu_kare(q: Dictionary, dt: float) -> void:
	q.t -= dt
	var en = null
	var ed := 10.5
	for z in o.zombi_yon.liste:
		var d := Vector2(z.x - q.n.x, z.z - q.n.z).length()
		if d < ed and not z.has("insan"):
			ed = d
			en = z
	if en == null:
		return
	q.n.node.yaw = lerp_angle(q.n.node.yaw, atan2(en.x - q.n.x, en.z - q.n.z), 1.0 - exp(-dt * 8.0))
	if q.t <= 0.0:
		q.t = randf_range(1.7, 2.4)
		o.zombi_yon.ates_izi(q.n.node, en.x, en.z, "zipkin")
		Ses.cal("yay", 0.45)
		o.zombi_yon.hasar_ver(en, 1.5 + 0.15 * int(bv("N")), true)


func _dagit() -> void:
	_ac = false
	for q in _kalan():
		q.erase("kus")
		q.erase("dalgaz")
		q.erase("kal")
		q.erase("yb")
		q.ch = false


func _sondu() -> void:
	_dagit()
	_isiklar(false)
	Ses.cal("agirKapi", 1.0, 0.6)
	o.sarsinti = 0.12
	o.hud.duyur("Işık söndü", "Köylüler evlere kapandı. Bu gece sayılmadı, yarın yeniden dene.", 4.2)
	o.dg_goster()
	o.kaydet()


func _oldu() -> void:
	if _ac:
		_dagit()
		_isiklar(false)


func _kazandi() -> void:
	_dagit()
	var g := _gece()
	bs("N", g)
	o.sabah_ol()
	_isiklar(false)
	o.xp_ekle(150 + 40 * g)
	Ses.cal("gorevTamam", 0.9)
	var sec: Array = []
	if int(bv("O")) < 3:
		sec.append(["Nöbetçi dursun", func() -> void: _odul("O")])
	if int(bv("J")) < 6:
		sec.append(["Dinamoyu sağlamlaştır", func() -> void: _odul("J")])
	sec.append(["Erzak al", func() -> void: _odul("E")])
	_sor(SOZ.get(g, [[N_, ["Sabah oldu. Çay var, gel.", "Bir gece daha. Sayıyoruz, bilesin.", "Işık yandı, kimse eksilmedi."][g % 3]]]), N_, "%d. gece bitti. Köy sana ne versin?" % g, sec)


func _odul(k: String) -> void:
	if k == "E":
		_ver([["bandaj", 3], ["zipkin", 8], ["mermi", 8], ["konserve", 3], ["su", 2]])
	else:
		bs(k, int(bv(k)) + 1)
		_okcu_kur()
	o.hud.duyur("%d. gece bitti" % int(bv("N")), {"O": "Bir köylü daha arbaletle nöbete durdu.", "J": "Veysel dinamoya sac kapladı, daha çok dayanır.", "E": "Erzak çantana kondu."}[k], 3.4)
	o.dg_goster()
	o.kaydet()


func gorev() -> Dictionary:
	if b() == 0:
		return {"t": "Yeşilköy’ün ışığı", "h": "Caminin önünde birileri var. Nurcan’la konuş.", "p": _p(M + Vector2(-2.6, 1.0))}
	if _ac:
		return {"t": "Dinamoyu koru (%d/%d)" % [maxi(1, _dalga), DALGA], "h": "Işığa yapışanları önce indir."}
	return {"t": "%d. gece" % _gece(), "h": "Hazırlan: barikat kur, bandaj yap. Sonra meydandaki dinamoyu çalıştır.", "p": _p(M + Vector2(0, 0.9))}


func _bar_ciz() -> void:
	super()
	if _ac and _is.is_empty():
		var u := _can / _en()
		_cubuk("DİNAMO · KALAN %d" % _kalan().size(), u, Color("#e8c04a") if u > 0.35 else Color("#e0583c"))
		if Vector2(o.px, o.pz).distance_to(M) > 9.0:
			_ok(M, "DİNAMO")
