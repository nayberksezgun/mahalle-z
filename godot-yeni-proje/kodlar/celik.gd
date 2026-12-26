extends Node3D
## Fabrika (demir çelik): makineleri sırayla çalıştırıp silah yapmak, haini bulmak, sürüye karşı makinelerle savunma.
## _bayrak.clk: 0 Bora · 1 yakıt (u1) · 2 kazan · 3 vinç · 4 yüksek fırın · 5 döküm · 6 sabotaj (clk_i0..2 ipuçları) · 7 pres · 8 depo (u1.1) ve gece · 9 savunma · 10 Bora’yla konuş (u1.2) · 11 Deniz (u0.2) · 12 bitti
##   clkSon: 1 Kasım kaldı, 2 kovuldu
const MAKINE := preload("res://kodlar/makine.gd")
const KARAKTER := preload("res://kodlar/karakter.gd")
const EFEKT := preload("res://kodlar/efekt.gd")
const BAK := {"kazan": Vector2(36, 48), "vinc": Vector2(123, 69), "firin": Vector2(78, 44), "dokum": Vector2(52, 65.4), "pres": Vector2(85.6, 72.2)}
const DALGA := [9, 12, 15]
const KISI := [
	["tahir", "NÖBETÇİ TAHİR", "asker_e", 70.6, 139.6, 0.5, ["Bütün kapıların anahtarı bende. Belimde şıngırdar durur.", "Üçüncü nöbet benim. Sabaha kadar kapıdayım.", "Tüfeği sağ omzuma dayarım. Babam da öyle yapardı."]],
	["rustem", "USTABAŞI RÜSTEM", "insaat_e", 79.6, 78.4, 0.0, ["Sağ elim üç yıl önce yandı. O gün bugündür her işi sol elle yaparım.", "Birinci nöbetteyim. Güneş batınca uyurum.", "Anahtar mı? Anahtar taşımam, kapıları tekmeyle açarım."]],
	["kasim", "DEPOCU KASIM", "ciftci_e", 119.4, 115.4, -0.3, ["Deponun, atölyenin, haddehanenin anahtarı bende. Kaybeden ben olurum.", "Gece herkes yatınca sayımı ben yaparım. Üçüncü nöbet dedikleri o işte.", "(Sigarasını sol eliyle yakıyor.) Kızımın resmi cebimde. Sorma."]],
	["nuri", "KAYNAKÇI NURİ", "insaat_e", 100.8, 74.6, 0.2, ["Ocak yanınca bu salon ısınır. Özlemişim.", "Balyoz senin elinde güzel duruyor.", "Bora iyi adam değil. Ama sözünü tutar."]],
]
var o: Node3D
var yer: Dictionary
var _isikli: Array = []       # [düğüm, model adı]
var _pano: Node
var _bas_n: MeshInstance3D    # presin inen başı
var _bas_t := -1.0
var _vinc := {}
var _kor: Array = []
var _bant_t := 0.0
var _duman: Array = []
var _bek := {"pres": 0.0, "dokum": 0.0, "bant": 0.0}
var _erg_t := 0.0
var _erg: MeshInstance3D
var _no := 0
var _ara := 0.0
var _takip := 0.0
var _adam: Array = []
var _hazir := false
var _oldu := false
var _bar: Control


func b() -> int:
	return int(o._bayrak.get("clk", 0))


func bv(k: String) -> bool:
	return o._bayrak.has("clk_" + k)


func _v(k: String) -> Vector2:
	return Vector2(yer[k][0], yer[k][1])


func _g(k: String) -> bool:
	return int(o.gorev.get("fabrika:" + k, 0)) == 2


func kur(oyun: Node3D) -> void:
	o = oyun
	yer = o.veri.adlar
	_is("kazan", 2, "KAZANI YAK", "basinc", _kazan_oldu)
	_is("vinc", 3, "VİNCİ ÇALIŞTIR", "vinc", func() -> void: _ilerle(4, "Pota doldu", "Yüksek fırını ateşle.", 150))
	_is("firin", 4, "FIRINI ATEŞLE", "vana", func() -> void:
		_konus([["USTABAŞI RÜSTEM", "Bak şu renge! Üç yıldır görmedim."], ["SEN", "Döküme geçelim."]], func() -> void: _ilerle(5, "Fırın yandı", "Holdeki kalıplara çeliği dök.", 150)))
	_is("dokum", 5, "ÇELİĞİ DÖK", "dokum", _sabotaj)
	_is("pres", 7, "PRESTE DÖV", "pres", _balyoz)
	_ix("i0", _v("k_pres") + Vector2(0, 0.7), 1.9, func() -> String: return "KESİK KABLOYA BAK" if b() == 6 and not bv("i0") else "", _ipucu.bind("i0"))
	_ix("i1", Vector2(31.6, 109.4), 1.9, func() -> String: return "YERDEKİ TELSİZ" if b() == 6 and not bv("i1") else "", _ipucu.bind("i1"))
	_ix("i2", Vector2(102.4, 115.0), 1.9, func() -> String: return "YARALI İŞÇİYLE KONUŞ" if b() == 6 and not bv("i2") else "", _ipucu.bind("i2"))
	_ix("t_pres", _v("k_pres") + Vector2(0, 0.7), 1.9, _tuzak_ad.bind("pres", "PRESİ İNDİR"), _t_pres)
	_ix("t_dokum", _v("k_dokum") + Vector2(0, 0.7), 1.9, _tuzak_ad.bind("dokum", "ÇELİĞİ DÖK"), _t_dokum)
	_ix("t_bant", _v("k_bant") + Vector2(0, 0.7), 1.9, _tuzak_ad.bind("bant", "BANDI ÇALIŞTIR"), _t_bant)
	_bas_n = _tek("clPresB", Vector3(_v("pres").x, 3.0, _v("pres").y))
	var a := _v("vincA")
	_vinc = {"a": _tek("clVincA", Vector3(a.x, 0, a.y)), "m": _tek("clVincM", Vector3(a.x, 3.6, a.y)), "h": _tek("clVincH", Vector3(a.x, 3.6, a.y)), "x": 0.0}
	_vinc.h.visible = false
	for i in 7:
		_kor.append([_tek("clKor", Vector3(58, 0.8, _v("pres").y)), o._tek("clKorL", Transform3D(Basis.IDENTITY, Vector3(58, 0.8, _v("pres").y)), Color.WHITE, 0.9, true), i * 3.4])
	_erg = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(9.0, 14.0)
	_erg.mesh = pm
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var im := Image.create(45, 70, false, Image.FORMAT_RGBA8)
	for y in 70:
		for x in 45:
			var u := Vector2((x - 22.0) / 22.0, (y - 35.0) / 35.0).length() + randf() * 0.22
			im.set_pixel(x, y, Color(0, 0, 0, 0) if u > 1.0 else ([Color("#ffd860"), Color("#ff9a2c"), Color("#ff6a1c")][randi() % 3] if u < 0.86 else Color("#a83a18")))
	mt.albedo_texture = ImageTexture.create_from_image(im)
	mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_erg.material_override = mt
	_erg.position = Vector3(52, 0.04, 69)
	_erg.visible = false
	o.add_child(_erg)
	_bar = Control.new()
	_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.draw.connect(_bar_ciz)
	o.hud.kok.add_child(_bar)


func _tek(ad: String, p: Vector3) -> MeshInstance3D:
	return o._tek(ad, Transform3D(Basis.IDENTITY, p), Color.WHITE, 0.0, true)


func _ix(k: String, p: Vector2, r: float, lab: Callable, fn: Callable) -> void:
	o.ix_liste.append({"id": "clk_" + k, "x": p.x, "z": p.y, "r": 0.0, "r0": r, "lab": lab, "fn": fn})


func _is(k: String, asama: int, yazi: String, tur: String, son: Callable) -> void:
	_ix(k, _v("k_" + k) + Vector2(0, 0.7), 2.0, func() -> String: return yazi if b() == asama else "", func() -> void:
		if o.kilit:
			return
		o.kilit = true
		o.kam_hedef = BAK[k] + Vector2(0, 5.0)   # makine panonun üstünde görünsün
		await get_tree().create_timer(0.9, false).timeout
		_pano = MAKINE.new()
		o.add_child(_pano)
		_pano.kur(o, tur, son, _makine))


## Panodaki işin 3 boyutlu karşılığı
func _makine(ad: String, v: float) -> void:
	match ad:
		"vinc":
			_vinc.x = v * 5.4
			_vinc_koy()
		"kanca":
			_vinc["in"] = v
			_vinc_koy()
		"yuk": _vinc.h.visible = v > 0.5
		"pres":
			_bas_t = 0.0
			var tw := _bas_n.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			tw.tween_property(_bas_n, "position:y", 1.15, 0.10)
			tw.tween_property(_bas_n, "position:y", 3.0, 0.35).set_delay(0.08)
		"son":
			o.kilit = false
			o.kam_hedef = Vector2.INF
			_vinc.h.visible = false
			_vinc["in"] = 0.0
			_vinc_koy()


func _vinc_koy() -> void:
	var a := _v("vincA")
	var y := 3.6 - 2.2 * float(_vinc.get("in", 0.0))
	_vinc.a.position = Vector3(a.x + _vinc.x, 0, a.y)
	_vinc.m.position = Vector3(a.x + _vinc.x, y, a.y)
	_vinc.h.position = _vinc.m.position


func _ilerle(n: int, baslik: String, alt := "", xp := 0) -> void:
	o._bayrak["clk"] = n
	if xp > 0:
		o.xp_ekle(xp)
	o.hud.duyur(baslik, alt, 3.4)
	Ses.cal("gorevYeni", 0.8)
	_durum()
	o.kaydet()


func _konus(l: Array, son := Callable()) -> void:
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(l, func() -> void:
		o.get_tree().paused = false
		if son.is_valid():
			son.call())


## Hangi ışık, kor ve duman bu aşamada var
func _durum() -> void:
	var n := b()
	for q in _isikli:
		if not is_instance_valid(q[0]):
			continue
		var gerek: int = {"clFirin": 5, "clPotaVagon": 6, "clKalip": 6, "clPres": 7}.get(q[1], 3)
		if q[1] == "clPota":
			gerek = 5
		q[0].visible = n >= gerek and not (n == 6 and q[1] in ["clPres", "clSarkit"])
	for l in o.lamba_yon.liste:
		if not l.has("i0"):
			l["i0"] = int(l.i)
		l.i = int(l.i0) if n >= 3 or float(l.z) > 100.0 else 0
	o.lamba_yon.yenile()
	for q in _duman:
		q.emitting = n >= 3
	for q in o.npc_yon.liste:
		if q.id == "kasim" and int(o._bayrak.get("clkSon", 0)) == 2:
			q.node.visible = false
			q.golge.visible = false
			q.x = -50.0
	if n >= 5 and not has_meta("isi"):   # fırının önü aydınlık
		set_meta("isi", 1)
		var p := _v("clFirin")
		for d in [[0.0, 2.0], [-26.0, 16.0], [-26.0, 24.0]]:
			var t := Transform3D(Basis.IDENTITY, Vector3(p.x + d[0], 0, p.y + d[1]))
			o.lamba_yon.liste.append({"x": p.x + d[0], "z": p.y + d[1], "m": 4, "i": 1, "i0": 1, "mh": -1, "uc": t.origin + Vector3(0, 0.6, 0), "t": t})
		o.lamba_yon.yenile()


func _dumanla(p: Vector3, b2: float, renk: Color) -> void:
	var c := CPUParticles3D.new()
	var m := BoxMesh.new()
	m.size = Vector3.ONE * 0.5 * b2
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.vertex_color_use_as_albedo = true
	m.material = mt
	c.mesh = m
	c.amount = 16
	c.lifetime = 5.0
	c.preprocess = 5.0
	c.direction = Vector3(0.5, 1, 0.1)
	c.spread = 10.0
	c.gravity = Vector3(0.25, 0, 0)
	c.initial_velocity_min = 0.7 * b2
	c.initial_velocity_max = 1.1 * b2
	c.scale_amount_min = 0.7
	c.scale_amount_max = 2.2
	var g := Gradient.new()
	g.colors = PackedColorArray([renk, Color(renk.r, renk.g, renk.b, 0.0)])
	c.color_ramp = g
	c.position = p
	o.add_child(c)
	_duman.append(c)


# ---------------- hikâye ----------------
func _kazan_oldu() -> void:
	Ses.cal("koruk", 1.0)
	o.sarsinti = 0.05
	_konus([["USTABAŞI RÜSTEM", "Buhar geldi! Lambalara bak, hepsi yanıyor."], ["USTABAŞI RÜSTEM", "Şimdi hurda lazım. Doğudaki mıknatıslı vinci çalıştır, üç yük yeter."]], func() -> void: _ilerle(3, "Fabrika uyandı", "Hurda sahasındaki vince git.", 150))


func _sabotaj() -> void:
	Ses.cal("alarmZ", 0.8)
	o.sarsinti = 0.12
	_ilerle(6, "Sabotaj!", "Pres durdu, bir işçi yaralandı.", 150)
	_konus([["USTABAŞI RÜSTEM", "Bant ters döndü! Şaban altında kaldı!"], ["REİS BORA", "(telsiz) Pres de sustu. Biri kabloyu kesmiş. Bu kaza değil."], ["REİS BORA", "(telsiz) Adamlarımdan biri bizi satıyor. Sen dışarıdansın, sana güvenirler. Bul onu."],
		["REİS BORA", "(telsiz) Şaban revirde. Prese ve haddehanenin önüne de bak. Sonra yanıma gel."]])


func _ipucu(k: String) -> void:
	Ses.cal("paper", 0.8)
	var l: Array = {
		"i0": [["SEN", "Kablo tek hamlede kesilmiş. Kesik sağdan sola iniyor."], ["SEN", "Bunu yapan solak. Bunu aklımda tutmalıyım."]],
		"i1": [["TELSİZ", "“…Korkuteli’de ışığı verdiniz, iyi iş. Üçüncü nöbette yine ara. Presi de sustur.”"], ["SEN", "Korkuteli’de sürüyü üstüme salanlar… Emri buradan alıyormuş. Üçüncü nöbette çalışan biri."]],
		"i2": [["İŞÇİ ŞABAN", "Yüzünü görmedim. Işık gitti, biri koşarak geçti."], ["İŞÇİ ŞABAN", "Koşarken şıngırdıyordu. Belinde koca bir anahtarlık vardı."]],
	}[k]
	_konus(l, func() -> void:
		o._bayrak["clk_" + k] = 1
		o.xp_ekle(90)
		var n := _ipuc_say()
		o.hud.duyur("İpucu %d/3" % n, "Üçü de tamam. Adamlarla konuş, sonra Bora’ya git." if n == 3 else "", 2.8)
		o.kaydet())


func _ipuc_say() -> int:
	return ["i0", "i1", "i2"].filter(func(k): return bv(k)).size()


func _sucla(ad: String) -> void:
	var B := "REİS BORA"
	var dlg: Node = o.npc_yon.dlg
	if ad != "kasim":
		var neden: String = {"tahir": "Tahir sağ elini kullanır. O kabloyu solak biri kesti.", "rustem": "Rüstem birinci nöbette. O saatte horluyordu, ben duydum."}[ad]
		_konus([[B, neden], [B, "İpuçlarını bir daha düşün. Yanlış adamı kapıya koymam."]])
		return
	_konus([[B, "Kasım… Solak. Üçüncü nöbet. Anahtarlar. Ben nasıl görmedim?"], ["DEPOCU KASIM", "Kızım onlarda. Ana Merkez’de. Dediklerini yapmazsam bir daha sesini duyamam."], ["DEPOCU KASIM", "Şaban’ın canının yanmasını istemedim. Yemin ederim."], [B, "Kararı sen ver. Onu sen buldun."]], func() -> void:
		o.get_tree().paused = true
		dlg.soyle("SEN", "Kasım yere bakıyor. Bora bekliyor.", [
			["Kalsın, borcunu ödesin", _karar.bind(1)],
			["Kapı dışarı", _karar.bind(2)]], func() -> void: pass))


func _karar(k: int) -> void:
	o.get_tree().paused = false
	o._bayrak["clkSon"] = k
	var l := [["DEPOCU KASIM", "Bu gece en önde ben duracağım. Söz."], ["REİS BORA", "Gözüm üstünde. Kabloyu da sen bağla."]] if k == 1 else [["DEPOCU KASIM", "Hakkınız var. Kızımı bulursan… ona yaşadığımı söyle."], ["REİS BORA", "Kapıyı arkasından kapatın. Rüstem kabloyu bağlasın."]]
	_konus(l, func() -> void: _ilerle(7, "Kablo bağlandı", "Preste kendi silahını döv.", 250))


func _balyoz() -> void:
	if not o.aletler.any(func(a): return a.id == "ocakBalyoz"):
		o.aletler.append({"id": "ocakBalyoz", "dur": float(o.ALETLER["ocakBalyoz"].max)})
	_konus([["SEN", "Hâlâ sıcak. Ağır. Ama dengeli."], ["USTABAŞI RÜSTEM", "Ocak Balyozu. Bir savur, üçü birden yıkılsın. Kalanından adamlara uç dökerim."]], func() -> void:
		o.hud.duyur("+ Ocak Balyozu!", "", 2.4)
		_ilerle(8, "Silahlar hazır", "Reis Bora’yla konuş." if _g("u1.1") else "Bora’nın deposunu da geri al, sonra onunla konuş.", 300))


## npc.gd sorar: hikâye konuşması varsa true
func konus(n: Dictionary) -> bool:
	var B := "REİS BORA"
	var dlg: Node = o.npc_yon.dlg
	if str(n.id) in ["tahir", "rustem", "kasim", "nuri", "saban"]:
		if n.id == "tahir" and b() == 0:
			_konus([["NÖBETÇİ TAHİR", "Dur! Kara Bayrak’ın kapısı burası."], ["SEN", "Atlas’ı arıyorum. Bir adam."], ["NÖBETÇİ TAHİR", "Burada herkes birini arıyor. Reis Bora idare binasında. Yavaş yürü, ellerin görünsün."]])
			return true
		if n.id == "rustem" and b() in [2, 3, 4, 5, 7]:
			_konus([["USTABAŞI RÜSTEM", {2: "Önce buhar. Kazan dairesi kuzeybatıda. İbreyi yeşilde tut, zorlama.", 3: "Vinç doğuda. Mıknatısı yığının tam üstünde indir.", 4: "Fırının vanaları sıraya bakar. Yanlış açarsan soğur.", 5: "Kalıp taşarsa çelik ziyan olur. Çizgiyi gözle.", 7: "Prese demiri kor hâlindeyken vuracaksın. Beklersen soğur."}[b()]]])
			return true
		o._bayrak["ks_" + n.id] = int(o._bayrak.get("ks_" + n.id, 0)) + 1
		o.get_tree().paused = true
		dlg.soyle(n.ad, str(n.soz[(int(o._bayrak["ks_" + n.id]) - 1) % n.soz.size()]), [], o.npc_yon._son)
		return true
	if n.id != "u1":
		return false
	match b():
		0:
			_konus([[B, "Sen buraya nasıl girdin?"], ["SEN", "Kapıdan. Kardeşimi arıyorum. Adı Atlas."], [B, "Bacadaki kız her gece onu dinliyor. Ama önce iş."], [B, "Üç gecedir sürü duvarın dibinde. Silahımız bitti, fırın üç yıldır soğuk."],
				[B, "Ocağı yak, bize çelik dök. Kendi silahını da kendin döversin. O zaman istediğin kapı açılır."]], func() -> void: _ilerle(1, "Ocağı yak", "Bora’nın istediği yakıtı topla."))
			return true
		2, 3, 4, 5, 7:
			if _g("u1.1") or int(o.gorev.get("fabrika:u1.1", 0)) == 1:
				if int(o.gorev.get("fabrika:u1.1", 0)) == 1 and o._bayrak.has("fabrika:c0_temiz"):
					return false
				_konus([[B, "Rüstem holde. Makinelerin dilinden o anlar."]])
				return true
			return false
		6:
			if _ipuc_say() < 3:
				_konus([[B, "Elinde ne var? %d ipucu. Yetmez, üçünü de bul." % _ipuc_say()]])
				return true
			o.get_tree().paused = true
			dlg.soyle(B, "Üç iz var: solak, üçüncü nöbet, belinde anahtarlık. Kim?", [
				["Nöbetçi Tahir", _sucla.bind("tahir")], ["Ustabaşı Rüstem", _sucla.bind("rustem")], ["Depocu Kasım", _sucla.bind("kasim")], ["Biraz daha bakayım", o.npc_yon._son]], o.npc_yon._son)
			return true
		8:
			if not _g("u1.1"):
				return false
			o.get_tree().paused = true
			dlg.soyle(B, "Silahlar hazır. Gece sürü üretim holüne girecek. Pres, bant, ergimiş çelik: hepsini onlara karşı kullan. Başlayalım mı?", [
				["Başlayalım", func() -> void:
					o.get_tree().paused = false
					o.gorev["fabrika:u1.2"] = 1
					o.tod = 0.8
					_savun()],
				["Hazırlanayım", o.npc_yon._son]], o.npc_yon._son)
			return true
		9:
			_konus([[B, "Sonra konuşuruz! Holü tut!"]])
			return true
	return false


func yuz(ad: String) -> String:
	for q in KISI:
		if q[1] == ad:
			return q[2]
	return "issiz_e" if ad == "İŞÇİ ŞABAN" else ""


func _kisi_koy(q: Array) -> void:
	var k: Node3D = KARAKTER.new()
	o.add_child(k)
	k.kur("m", "siv")
	k._yeni_yol_tak("res://varliklar/karakterler/%s.glb" % q[2])
	var gl := MeshInstance3D.new()
	gl.mesh = Modeller._meshler_ham.get("shadow")
	gl.material_override = o._golge_mat(0.35)
	o.add_child(gl)
	k.position = Vector3(q[3], 0, q[4])
	k.yaw = q[5]
	k.poz()
	gl.position = k.position
	o.npc_yon.liste.append({"id": q[0], "ad": q[1], "x": q[3], "z": q[4], "yaw": q[5], "node": k, "golge": gl, "ln": [], "kamp": true, "gorlar": [], "soz": q[6], "yuz": q[2]})


func _fisek() -> void:
	o._bayrak["clk"] = 11
	_konus([["REİS BORA", "Al bunu. İşaret fişeği. Başın sıkışırsa göğe sık."], ["REİS BORA", "Nerede olursan ol, gören Kara Bayraklı gelir. Bir kere."], ["SEN", "Bir kere yeter."]] + ([["DEPOCU KASIM", "Ben de gelirim. Sözüm söz."]] if int(o._bayrak.get("clkSon", 0)) == 1 else []) + [["REİS BORA", "Şimdi Deniz’e git. Kardeşinin sesi o bacada. Depodan bir bidon benzin de al."]], func() -> void:
		if int(o.envanter.get("fisek", 0)) == 0 and o.ver("fisek", 1) < 1:
			o.yere_birak("fisek", 1)
		if o.ver("benzin", 1) < 1:   # yolda yakıtsız kalmasın
			o.yere_birak("benzin", 1)
		o.hud.duyur("İşaret fişeği alındı", "Son savunmada işine yarayacak. + 1 Benzin", 3.4)
		o.kaydet())


# ---------------- gece savunması ----------------
func _gz() -> Array:
	return o.zombi_yon.liste.filter(func(q): return q.has("clkG"))


func _savun() -> void:
	_no = 0
	_ara = 5.0
	_takip = 0.0
	_ilerle(9, "Üretim holünü savun", "Makinelerin panolarını kullan. İlk dalga geliyor.")
	_adam_kur()


func _adam_kur() -> void:
	if not _adam.is_empty():
		return
	for q in [["asker_e", 64.0, 63.6], ["asker_e", 92.6, 63.2], ["asker_e", 76.0, 79.6]] + ([["ciftci_e", 73.0, 63.6]] if int(o._bayrak.get("clkSon", 0)) == 1 else []):
		var k: Node3D = KARAKTER.new()
		o.add_child(k)
		k.kur("m", "siv")
		k._yeni_yol_tak("res://varliklar/karakterler/%s.glb" % q[0])
		k.tool_id = "tabanca"
		k.gun_a = 0.75
		k.position = Vector3(q[1], 0, q[2])
		k.poz()
		_adam.append({"k": k, "x": q[1], "z": q[2], "t": 1.0})


func _dogur(n: int) -> void:
	var kapi := [Vector2(76, 49.8), Vector2(74, 88.0), Vector2(41.0, 72.0), Vector2(109.0, 70.4)]
	for i in n:
		var m: Vector2 = kapi[(i + _no) % kapi.size()]
		for d in 40:
			var x := m.x + randf_range(-3.5, 3.5)
			var z := m.y + randf_range(-2.5, 2.5)
			if o.zombi_yon._bos(x, z):
				var q: Dictionary = o.zombi_yon.yarat(x, z)
				q["clkG"] = 1
				q["dalgaz"] = 1
				q["kal"] = 1
				q["ch"] = true
				break


func _tuzak_ad(k: String, yazi: String) -> String:
	if b() != 9:
		return ""
	return yazi if _bek[k] <= 0.0 else "HAZIRLANIYOR (%d)" % ceili(_bek[k])


func _ezilen(r: Rect2) -> int:
	var n := 0
	for q in o.zombi_yon.liste.duplicate():
		if not q.has("insan") and r.has_point(Vector2(q.x, q.z)):
			o.zombi_yon.hasar_ver(q, 999.0)
			n += 1
	return n


func _t_pres() -> void:
	if _bek.pres > 0.0:
		return
	_bek.pres = 7.0
	_bas_t = 0.0
	Ses.cal("bmetal", 1.0, 0.7)
	o.sarsinti = 0.14
	var p := _v("pres")
	var n := _ezilen(Rect2(p.x - 3.4, p.y - 3.4, 6.8, 6.8))
	if n > 0:
		o.hud.yukselen(p.x, p.y, "%d EZİLDİ" % n, Color("#ffc24a"), 3.0)


func _t_dokum() -> void:
	if _bek.dokum > 0.0:
		return
	_bek.dokum = 20.0
	_erg_t = 6.0
	Ses.cal("cizir", 1.0)
	Ses.cal("yaniyor", 0.9)
	o.sarsinti = 0.06


func _t_bant() -> void:
	if _bek.bant > 0.0:
		return
	_bek.bant = 18.0
	_bant_t = 9.0
	Ses.cal("agirKapi", 0.8, 1.3)


func _savas_kare(dt: float) -> void:
	for k in _bek:
		_bek[k] = maxf(0.0, _bek[k] - dt)
	if _erg_t > 0.0:   # yerdeki ergimiş çelik
		_erg_t -= dt
		var r := Rect2(47.8, 62.4, 8.4, 13.2)
		for q in o.zombi_yon.liste.duplicate():
			if not q.has("insan") and r.has_point(Vector2(q.x, q.z)):
				q["yanK"] = float(q.get("yanK", 0.0)) - dt
				q["burn"] = maxf(float(q.get("burn", 0.0)), 2.0)
				if q.yanK <= 0.0:
					q["yanK"] = 0.5
					o.zombi_yon.hasar_ver(q, 2.2)
	if _bant_t > 0.0:   # banda değen prese sürüklenir
		var p := _v("pres")
		for q in o.zombi_yon.liste.duplicate():
			if not q.has("insan") and absf(q.z - p.y) < 1.9 and q.x > 57.0 and q.x < p.x:
				q.x += 3.6 * dt
				q["sers"] = 0.3
				if q.x > p.x - 2.6:
					_bas_t = 0.0
					o.zombi_yon.hasar_ver(q, 999.0)
					Ses.cal("bmetal", 0.8, 0.8)
	for q in _adam:
		q.t -= dt
		var en = null
		var ed := 9.5
		for z in o.zombi_yon.liste:
			var d := Vector2(z.x - q.x, z.z - q.z).length()
			if d < ed and not z.has("insan"):
				ed = d
				en = z
		if en == null:
			continue
		q.k.yaw = lerp_angle(q.k.yaw, atan2(en.x - q.x, en.z - q.z), 1.0 - exp(-dt * 8.0))
		q.k.poz()
		if q.t <= 0.0:
			q.t = randf_range(2.2, 3.2)
			o.zombi_yon.ates_izi(q.k, en.x, en.z)
			Ses.cal("shot", 0.45)
			o.zombi_yon.hasar_ver(en, 1.3, true)
	var kalan := _gz()
	if _no > 0 and not kalan.is_empty():
		_takip += dt
		if _takip > 26.0:   # takılan yanına gelsin
			_takip = 14.0
			for q in kalan:
				if Vector2(q.x - o.px, q.z - o.pz).length() > 9.0:
					q.x = 74.0 + randf_range(-2.0, 2.0)
					q.z = 87.5
					q.ch = true
		return
	_ara -= dt
	if _ara > 0.0:
		return
	if _no >= DALGA.size():
		_bitti()
		return
	_dogur(DALGA[_no])
	_no += 1
	_takip = 0.0
	_ara = 6.0
	o.hud.duyur("%d. dalga" % _no, ["Kapılardan giriyorlar!", "Bandı ve presi boş bırakma.", "Son dalga. Çeliği dök!"][_no - 1], 2.6)
	Ses.zombi_fark()


func _bitti() -> void:
	o._bayrak["clk_gece"] = 1
	for q in _adam:
		q.k.tool_id = ""
	_konus([["USTABAŞI RÜSTEM", "Durdu… Hepsi durdu!"], ["SEN", "Presi kapatın. Bitti."]], func() -> void: _ilerle(10, "Fabrika ayakta", "Reis Bora’yla konuş.", 500))


# ---------------- görev, kare ----------------
func gorev() -> Dictionary:
	var npc := func(id: String) -> Array:
		for n in o.npc_yon.liste:
			if n.id == id:
				return [n.x, n.z]
		return [o.px, o.pz]
	var p := func(k: String) -> Array: return [_v(k).x, _v(k).y + 0.7]
	match b():
		0: return {"t": "Fabrika: Reis Bora", "h": "Kara Bayrak’ın reisi idare binasında. Onunla konuş.", "p": npc.call("u1")}
		1: return {"t": "Ocağı yak: yakıt", "h": "Kazan dört bidon yakıt istiyor. Tırlarda bul, Bora’ya getir.", "p": npc.call("u1")}
		2: return {"t": "Kazan dairesi", "h": "Kazanı yak, buharı yeşilde tut.", "p": p.call("k_kazan")}
		3: return {"t": "Mıknatıslı vinç", "h": "Hurda sahasındaki vinçle üç yük hurda al.", "p": p.call("k_vinc")}
		4: return {"t": "Yüksek fırın", "h": "Vanaları doğru sırayla aç, fırını ateşle.", "p": p.call("k_firin")}
		5: return {"t": "Döküm", "h": "Üretim holündeki kalıpları taşırmadan doldur.", "p": p.call("k_dokum")}
		6:
			if _ipuc_say() < 3:
				var en := [p.call("k_pres"), [31.6, 109.4], [102.4, 115.0]]
				var iyi: Array = en[0]
				var bd := INF
				for i in 3:
					var d := Vector2(en[i][0] - o.px, en[i][1] - o.pz).length()
					if not bv("i%d" % i) and d < bd:
						bd = d
						iyi = en[i]
				return {"t": "Hain kim? (%d/3)" % _ipuc_say(), "h": "Prese, haddehanenin önüne ve revire bak. Tahir, Rüstem ve Kasım’la da konuş.", "p": iyi}
			return {"t": "Haini söyle", "h": "Solak, üçüncü nöbet, anahtarlık. Emin değilsen adamlarla konuş, sonra Bora’ya git.", "p": npc.call("u1")}
		7: return {"t": "Dev pres", "h": "Kor hâlindeki çeliği doğru anda döv.", "p": p.call("k_pres")}
		8:
			if not _g("u1.1"):
				return {"t": "Bora’nın deposu", "h": "Güneydoğudaki Depo 2’yi haydutlardan temizle, Bora’ya haber ver.", "p": npc.call("u1") if int(o.gorev.get("fabrika:u1.1", 0)) == 0 or o._bayrak.has("fabrika:c0_temiz") else [119.4, 140.0]}
			return {"t": "Gece saldırısı", "h": "Hazır olunca Bora’ya söyle.", "p": npc.call("u1")}
		9: return {"t": "Holü savun (%d/3)" % _no, "h": "Zombileri prese, banda ve kalıpların önüne çek; panolara bas.", "p": p.call("k_pres")}
		10: return {"t": "Fabrika ayakta", "h": "Reis Bora’yla konuş.", "p": npc.call("u1")}
		11: return {"t": "Deniz’in bacası", "h": "Deniz’in antenini onar, pil getir, Atlas’ın bandını dinle.", "p": npc.call("u0")}
	return {}


func _basla() -> void:
	if not o._bayrak.has("clk"):   # eski kayıtlar
		if _g("u1.2"):
			o._bayrak["clk"] = 11
			if int(o.envanter.get("fisek", 0)) == 0:
				o.ver("fisek", 1)
		elif _g("u1"):
			o._bayrak["clk"] = 2
	if b() == 9:
		o._bayrak["clk"] = 8
		o.gorev["fabrika:u1.2"] = 0
	for l in get_tree().get_nodes_in_group("celL"):
		_isikli.append([l, str(l.get_meta("ad"))])
	for q in KISI:
		if q[0] == "kasim" and int(o._bayrak.get("clkSon", 0)) == 2:
			continue
		_kisi_koy(q)
	_kisi_koy(["saban", "İŞÇİ ŞABAN", "issiz_e", 102.4, 114.6, 0.2, ["Kolum duruyor. Çok şükür.", "Rüstem usta beni bandın altından çekti."]])
	for k in ["clBaca0", "clBaca1"]:
		_dumanla(Vector3(_v(k).x, 17.0 if k == "clBaca0" else 14.0, _v(k).y), 1.6, Color(0.30, 0.28, 0.27, 0.55))
	_dumanla(Vector3(_v("sogutma").x, 11.5, _v("sogutma").y), 3.0, Color(0.85, 0.86, 0.86, 0.30))
	_durum()


func _process(dt: float) -> void:
	if o == null or o.npc_yon == null or o.lamba_yon == null or get_tree().paused:
		return
	if not _hazir:
		_hazir = true
		_basla()
	for q in o.npc_yon.liste:   # yaralı işçi yalnız sabotajdan sonra
		if q.id == "saban":
			q.node.visible = b() >= 6 and not o.ic
			q.golge.visible = q.node.visible
			q.x = 102.4 if b() >= 7 else -40.0
			if b() == 6:
				q.node.position.x = 102.4
	for q in o.ix_liste:
		if str(q.id).begins_with("clk_"):
			q["r"] = q.r0 if str(q.lab.call()) != "" else 0.0
	_bar.queue_redraw()
	if o.olu:
		if not _oldu and b() == 9:   # ölünce savunma baştan
			for q in _gz():
				q.node.queue_free()
				q.golge.queue_free()
				o.zombi_yon.liste.erase(q)
			o._bayrak["clk"] = 8
			o.gorev["fabrika:u1.2"] = 0
		_oldu = true
		return
	_oldu = false
	if _bas_t >= 0.0:   # pres başı iner, kalkar
		_bas_t += dt
		var u := _bas_t / 0.12 if _bas_t < 0.12 else maxf(0.0, 1.0 - (_bas_t - 0.25) / 0.7) if _bas_t > 0.25 else 1.0
		_bas_n.position.y = 3.0 - 1.85 * u
		if _bas_t > 1.0:
			_bas_t = -1.0
			_bas_n.position.y = 3.0
	_bant_t = maxf(0.0, _bant_t - dt)
	var akis := 3.6 if _bant_t > 0.0 else (0.9 if b() >= 7 and b() != 9 else 0.0)
	for q in _kor:
		q[2] = fmod(q[2] + akis * dt, 24.0)
		var gor: bool = b() >= 7 and not o.ic
		for i in 2:
			q[i].visible = gor
			q[i].position.x = 58.4 + q[2]
	_erg.visible = _erg_t > 0.0 and not o.ic
	if b() == 1 and _g("u1"):
		_konus([["REİS BORA", "Bu yakıt kazana gider. Kazan dairesi kuzeybatıda, Rüstem holde bekliyor."]], func() -> void: _ilerle(2, "Kazan dairesi", "Kazanı yak."))
	elif b() == 10 and _g("u1.2"):
		_fisek()
	elif b() == 11 and _g("u0.2"):
		o._bayrak["clk"] = 12
		o.kaydet()
	if o.ic:
		return
	if b() == 9:
		if o.tod > 0.9 or o.tod < 0.7:
			o.tod = 0.8 if o.tod < 0.7 else 0.9
		_savas_kare(dt)


func _bar_ciz() -> void:
	if o == null or o.ic or b() != 9:
		return
	var f: Font = o.hud.yazi_tipi(800)
	var x := roundf(_bar.size.x / 2.0) - 78.0
	var y := _bar.size.y - 172.0
	for q in [["pres", "PRES", 7.0], ["bant", "BANT", 18.0], ["dokum", "ÇELİK", 20.0]]:
		_bar.draw_string_outline(f, Vector2(x, y - 3), tr(q[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color("#1d120a"))
		_bar.draw_string(f, Vector2(x, y - 3), tr(q[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ffe9b0"))
		_bar.draw_rect(Rect2(x, y, 42, 9), Color("#1d120a"))
		var u: float = 1.0 - _bek[q[0]] / q[2]
		_bar.draw_rect(Rect2(x + 2, y + 2, roundf(38.0 * u), 5), Color("#8fe06a") if u >= 1.0 else Color("#e08a30"))
		x += 50.0
