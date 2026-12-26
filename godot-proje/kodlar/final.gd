extends Node3D
## Final: "Son Vapur" (HIKAYE-final.md). Burgaz ile Sessiz Vadi arasında tek gece.
## _bayrak.fin: 1 Tarkan'a git · 2 üç parça, makine · 3 kampa geç · 4 Cansel · 5 kamera direği · 6 telsiz · 7 kafile
## · 8 rıhtımda toplanma · 9 üç dalga · 10 Korur · 11 kapanış · 12 bitti     _bayrak.fin_son: 1 belgeler verildi, 2 yayınlandı
const HUD := preload("res://kodlar/hud.gd")
const UI := preload("res://kodlar/ui.gd")
const VAPUR := Vector3(178.0, 0.0, 81.5)
const KIYI := Vector2(7.0, 102.4)           # Sessiz Vadi: Tarkan'ın teknesi
const KAMP := Vector2(60.5, 118.2)
const DIREK := Vector2(69.4, 121.2)
const TELSIZ := Vector2(63.2, 120.6)
const EFEKT := preload("res://kodlar/efekt.gd")
const DALGA := [8, 11, 14]
const TK := "TARKAN KAPTAN"
const KOR := "TÜMGENERAL KORUR"
const YUZ := {"TÜMGENERAL KORUR": "npc_korur_e", "GÜVENLİK": "npc_bekci_e", "YAVER": "npc_ilhan_e", "DENİZ": "npc_deniz_k", "REİS BORA": "npc_bora_e", "HASAN USTA": "npc_hasan_e", "DR. NEVİN": "npc_nevin_k", "MAHKUM KEMAL": "npc_kemal_e", "CANSEL HANIM": "npc_hatice_k",
	"MEHMET ÇAM": "npc_cemal_e", "GÜLAY": "npc_gulay_k", "PERİHAN": "npc_perihan_k", "ÇAYCI NİYAZİ": "npc_niyazi_e", "TARKAN KAPTAN": "npc_tarkan_e", "RASİM": "rasim_e", "ALİ": "npc_ali_e", "ZEYNEP": "npc_zeynep_k", "YUSUF": "npc_yusuf_e", "YAĞIZ": "murat_e", "AZRA": "npc_elif_k", "ATLAS": "npc_atlas_e"}

var o: Node3D
var _hazir := false
var _perde: ColorRect
var _bar: Control
var vapur: Node3D
var _isikli: MeshInstance3D
var _duman: CPUParticles3D
var _t := 0.0
var _gt := 0.0
var _no := 0             # kaçıncı dalga
var _bek := 0.0
var _isi := 0.0          # vapurun ısınması 0..1
var kafile: Array = []   # {k, x, z, m}
var ahali: Array = []
var _silahli: Array = []
var _sahne := false      # ara sahne: kamera ve sis final.gd'de
var _uzak := 1.0
var _gen := 0.0


func b() -> int:
	return int(o._bayrak.get("fin", 0))


func bv(k: String) -> bool:
	return o._bayrak.has("fin_" + k)


## Sakin gece: finalde hangi bölgede iş var
func aktif() -> bool:
	var a := b()
	if o.bolge == "sessiz_vadi":
		return a >= 3 and a <= 7
	return a >= 1


func _bitti(g: String) -> bool:
	return int(o.gorev.get(g, 0)) >= 2 or Oturum.hizli or bv("herkes")


func geldi(k: String) -> bool:
	match k:
		"gulay": return _bitti("korkuteli:u1")
		"hasan": return _bitti("korkuteli:u2")
		"nevin": return _bitti("panematikos:u1") and int(o._bayrak.get("pnNevin", 1)) != 2   # affedilmediyse köyde kalır
		"yusuf": return _bitti("panematikos:u0")
		"bora": return _bitti("fabrika:u1")
		"niyazi": return o._bayrak.has("krt_bitti") or Oturum.hizli or bv("herkes")
		"kemal": return _bitti("hapishane:kemal")
		"cemal": return bv("cemal")
	return true


## Kurtarılan toplam: kamp 16, koğuş 12, Tarkan, Atlas, Deniz + yardım edilenler (en çok 60)
func sayi() -> int:
	var n := 16 + 12 + 3
	for q in [["gulay", 8], ["hasan", 1], ["nevin", 5], ["yusuf", 4], ["bora", 7], ["niyazi", 2], ["kemal", 1], ["cemal", 1]]:
		if geldi(q[0]):
			n += q[1]
	return n


func kur(oyun: Node3D) -> void:
	o = oyun
	if not Modeller.var_mi("vpGovde") and (o.bolge == "burgaz" or Oturum.ek_hazir()):
		Modeller.glb_ekle("res://varliklar/vapur.glb")
	_arayuz()
	if o.bolge == "burgaz":
		_vapur_kur()
		var ha: Array = [o.veri.adlar.adKulup[0] - 3.4, o.veri.adlar.adKulup[1] + 1.6]
		_esya("yakit", "vpVaril", 150.6, 101.2, "YAKITI AL", "Yakıt bidonları alındı.")
		_esya("parca", "vpParca", ha[0], ha[1], "DİŞLİYİ AL", "Dişli tamam. Ağır ama taşınır.")
		_ix("anahtar", 154.2, 85.0, 1.7, func() -> String: return "GİŞEYE BAK" if b() == 2 and not bv("anahtar") else "", func() -> void: _al("anahtar", "Dümen anahtarı biletlerin altındaymış."))
		_ix("makine", 177.4, 86.0, 2.2, func() -> String: return ("MAKİNEYİ ÇALIŞTIR" if _parca_n() == 3 else "VAPUR") if b() == 2 else "", _makine)
		_ix("doktor", 169.8, 86.6, 2.2, func() -> String: return "DR. NEVİN: YARAYI SAR" if b() == 9 and geldi("nevin") and o._bayrak.has("pnNevin") and _dok_bek <= Time.get_ticks_msec() and o.can < o.can_max() * 0.8 else "", _doktor)
		_ix("yildiz", 150.4, 90.6, 2.2, func() -> String: return "YILDIZ: HORTUMU AÇ" if b() == 9 and _yld != null and _yld_n < _no else "", _hortum)
		_ix("avci", 165.6, 85.5, 1.8, func() -> String: return "FİKRET: MERMİ AL" if b() == 9 and _fik != null and _fik_n < _no else "", _mermi_al)
		_ix("halime", 158.4, 85.6, 2.2, func() -> String: return "HALİME: UN ÇUVALI AL" if b() == 9 and _hal != null and _hal_n < _no else "", _un_al)
		_ix("fisek", 160.9, 86.8, 2.4, func() -> String: return "İŞARET FİŞEĞİNİ ATEŞLE" if b() == 9 and int(o.envanter.get("fisek", 0)) > 0 else "", _fisek)
	else:
		_ix("tekne", KIYI.x + 0.6, KIYI.y, 2.4, func() -> String: return "TEKNEYLE ADAYA DÖN" if b() >= 3 and b() <= 6 else "", func() -> void: o._bolgeye_git("burgaz", 162.0, 86.0, 1.0, 0.0, false))
		_ix("direk", DIREK.x, DIREK.y, 1.9, func() -> String: return "KAMERAYI SÖK" if b() == 5 else "", _kamera)
		_ix("telsiz", TELSIZ.x, TELSIZ.y, 1.8, func() -> String: return "TELSİZ" if b() == 6 else "", _telsiz)


func _ix(k: String, x: float, z: float, r: float, lab: Callable, fn: Callable) -> void:
	o.ix_liste.append({"id": "fin_" + k, "x": x, "z": z, "r": 0.0, "r0": r, "lab": lab, "fn": fn})


var _es := {}
func _esya(k: String, model: String, x: float, z: float, yazi: String, soz: String) -> void:
	var m: MeshInstance3D = o._tek(model, Transform3D(Basis(Vector3.UP, 0.4), Vector3(x, 0, z)))
	m.visible = false
	_es[k] = m
	_ix(k, x, z, 1.8, func() -> String: return yazi if b() == 2 and not bv(k) else "", func() -> void: _al(k, soz))


func _parca_n() -> int:
	return ["yakit", "parca", "anahtar"].filter(func(k): return bv(k)).size()


func _al(k: String, soz: String) -> void:
	o._bayrak["fin_" + k] = 1
	Ses.cal("pick", 0.9)
	o.xp_ekle(120)
	o.ipucu(soz + (" Vapura götür." if _parca_n() == 3 else ""))
	o.kaydet()


func _konus(l: Array, son := Callable()) -> void:
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(l, func() -> void:
		o.get_tree().paused = false
		if son.is_valid():
			son.call())


func _sor(ad: String, t: String, sec: Array) -> void:
	o.get_tree().paused = true
	var l: Array = []
	for s in sec:
		l.append([s[0], func() -> void:
			o.get_tree().paused = false
			s[1].call()])
	o.npc_yon.dlg.soyle(ad, t, l, Callable())


func _ilerle(n: int, baslik := "", alt := "", xp := 150) -> void:
	o._bayrak["fin"] = n
	if xp > 0:
		o.xp_ekle(xp)
	if baslik != "":
		o.hud.duyur(baslik, alt, 3.4)
		Ses.cal("gorevYeni", 0.8)
	o.kaydet()


func yuz(ad: String) -> String:
	return YUZ.get(ad, "")


func gorev() -> Dictionary:
	if o.bolge == "sessiz_vadi":
		match b():
			3, 4: return {"t": "Kampa haber ver", "h": "Cansel Hanım’la konuş. Az vakit var.", "p": _npc_yer("hatice", KAMP)}
			5: return {"t": "Bizi izleyen göz", "h": "KAM 01 kampın içinde, direğin tepesinde. Sök.", "p": [DIREK.x, DIREK.y]}
			6: return {"t": "Herkesi çağır", "h": "Telsizin başına geç." + ("" if bv("cemal") else " Mehmet Amca gelmek istemiyor, onunla konuş."), "p": [TELSIZ.x, TELSIZ.y]}
			7: return {"t": "Kafile", "h": "Herkesi batıdaki kıyıya götür. Geride kalanı bekle.", "p": [KIYI.x, KIYI.y]}
		return {}
	match b():
		1: return {"t": "Son vapur", "h": "Tarkan Kaptan’la konuş.", "p": [164.2, 86.5]}
		2:
			if _parca_n() == 3: return {"t": "Umut vapuru", "h": "Üç parça da sende. Vapurun makinesini çalıştır.", "p": [177.4, 86.2]}
			var y := [["yakit", "rıhtımdaki lokantaların önünde yakıt", 150.6, 102.4], ["parca", "Su Sporları Kulübü’nde dişli", o.veri.adlar.adKulup[0] - 3.4, o.veri.adlar.adKulup[1] + 2.4], ["anahtar", "iskelenin gişesinde dümen anahtarı", 154.2, 85.4]].filter(func(q): return not bv(q[0]))
			return {"t": "Vapuru uyandır (%d/3)" % _parca_n(), "h": "Kalan: " + ", ".join(y.map(func(q): return q[1])) + ".", "p": [y[0][2], y[0][3]]}
		3, 4, 5, 6, 7: return {"t": "Kampa geç", "h": "Tarkan Kaptan’la konuş, seni kampa götürsün.", "p": [164.2, 86.5]}
		8: return {"t": "Rıhtım", "h": "Herkes burada. Hazır olunca Tarkan Kaptan’a söyle.", "p": [164.2, 86.5]}
		9: return {"t": "Vapur ısınana kadar dayan", "h": "Zombiler ışığa geliyor. Dalga %d/3, makine %d%%.%s" % [mini(_no, 3), roundi(_isi * 100.0), " İşaret fişeğin var: iskelede ateşle." if int(o.envanter.get("fisek", 0)) > 0 else ""], "p": [159.0, 85.5]}
		10: return {"t": "Korur", "h": "İskelenin ucunda.", "p": [174.0, 86.2]}
	return {"t": "Mahalle Z", "h": "Hikâye bitti. Dünya hâlâ açık."}


func _npc_yer(id: String, yedek: Vector2) -> Array:
	for n in o.npc_yon.liste:
		if n.id == id:
			return [n.x, n.z]
	return [yedek.x, yedek.y]


# ---------------- vapur ----------------
func _vapur_kur() -> void:
	vapur = Node3D.new()
	o.add_child(vapur)
	vapur.position = VAPUR
	for ad in ["vpGovde", "vpInce"]:
		_ek(vapur, ad)
	_isikli = _ek(vapur, "vpInceL", 0.0, Color(0.22, 0.26, 0.30))
	var kp := _ek(vapur, "vpKopru")
	kp.transform = Transform3D(Basis(Vector3.RIGHT, 0.52), Vector3(-0.6, 1.72, 3.05))
	kp.name = "Kopru"
	_duman = _buhar(Vector3(-0.4, 10.0, 0.0), Color(0.30, 0.31, 0.33, 0.5))
	vapur.add_child(_duman)
	_duman.emitting = false


func _ek(ata: Node3D, ad: String, emit := 0.0, ton := Color.WHITE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = Modeller.mesh(ad, false, ton, emit)
	ata.add_child(mi)
	return mi


func _isiklari_yak() -> void:
	_isikli.mesh = Modeller.mesh("vpInceL", false, Color.WHITE, 0.95)
	_duman.emitting = true
	if o.lamba_yon != null and o.lamba_yon.liste.size() > 0:
		var L: Array = []
		for q in [[171.0, 86.0], [183.0, 85.8]]:
			var t := Transform3D(Basis.IDENTITY, Vector3(q[0], 0, q[1]))
			L.append({"x": q[0], "z": q[1], "m": 0, "i": 1, "uc": Vector3(q[0], 3.4, q[1] - 0.9), "t": t})
		o.lamba_yon.ekle(L)


func _buhar(p: Vector3, c: Color) -> CPUParticles3D:
	var q := CPUParticles3D.new()
	var m := QuadMesh.new()
	m.size = Vector2(0.9, 0.9)
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.albedo_color = c
	mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.material = mt
	q.mesh = m
	q.amount = 22
	q.lifetime = 4.0
	q.direction = Vector3(-0.5, 1, 0.1)
	q.spread = 10.0
	q.gravity = Vector3.ZERO
	q.initial_velocity_min = 0.9
	q.initial_velocity_max = 1.6
	q.scale_amount_min = 0.7
	q.scale_amount_max = 2.0
	q.position = p
	return q


func _makine() -> void:
	if _parca_n() < 3:
		_konus([["SEN", "Pervanesi paslı, ışıkları ölü. Ama gövdesi sağlam."], ["SEN", "Yakıt, dişli ve dümen anahtarı lazım."]])
		return
	o.kilit = true
	_konus([["HASAN USTA", "Telsizden dinliyorum. Önce dişli, sonra yakıt. Sakın ters takma."] if geldi("hasan") else ["ATLAS", "Dişliyi ben tutarım, sen yakıtı ver."]], func() -> void:
		_sahne = true
		o.kam_hedef = Vector2(VAPUR.x, VAPUR.z + 2.0)
		_uzak = 1.45
		await _bekle(1.2)
		for i in 3:
			Ses.cal("koruk", 1.0)
			o.sarsinti = 0.05
			await _bekle(0.8)
		_isiklari_yak()
		Ses.cal("agirKapi", 0.9)
		o.sarsinti = 0.12
		await _bekle(1.0)
		Ses.cal("kuleCani", 0.7)
		await _bekle(2.2)
		_sahne = false
		_uzak = 1.0
		o.kam_hedef = Vector2.INF
		o.kilit = false
		_konus([[TK, "Yandı! Üç yıldır karanlıktı bu iskele."], [TK, "Kazan soğuk, ısınması saatler sürer. Sen o sırada kampı getir."]], func() -> void: _ilerle(3, "Vapur uyandı", "Tarkan Kaptan seni kampa götürecek.", 300)))


# ---------------- 0-1: anons ----------------
func _anons() -> void:
	o._bayrak["fin"] = 1
	Ses.cal("cizir", 1.0)
	o.sarsinti = 0.05
	_konus([["HOPARLÖR", "“Kırk günlük program iptal edildi. Bütün bölgeler şafakta kapatılacak.”"], ["ATLAS", "Korur’un sesi. Kapatmak dediği, geride kimseyi bırakmamak."], ["SEN", "Kamp. Korkuteli. Hepsi."], ["ATLAS", "Tek gecemiz var. Tarkan’a sor, kaç kişi taşır?"]], func() -> void: _ilerle(1, "Son vapur", "Tarkan Kaptan’la konuş.", 0))


## npc.gd konuşmadan önce sorar. true: konuşma burada
func konus(n: Dictionary) -> bool:
	if not aktif():
		return false
	var a := b()
	if n.id == "tarkan" and o.bolge == "burgaz":
		if a == 1:
			_konus([[TK, "Benim tekne on iki kişi alır. Sen bana altmış kişi diyorsun."], [TK, "Şurada bir vapur yatıyor. Adı Umut. Üç yıldır kimse çalıştırmadı."], [TK, "Yakıt ister, dişli ister, bir de dümen anahtarı. Bulursan ben kaldırırım."]], func() -> void: _ilerle(2, "Yeni görev", "Vapuru uyandır"))
		elif a == 2:
			_konus([[TK, "Eskiden adaya her gün gelirdi. Düdüğünü duyan çocuklar iskeleye koşardı."]])
		elif a >= 3 and a <= 7:
			_sor(TK, "Kıyıya yakın bırakırım, orada beklerim.", [["Kampa git", func() -> void: o._bolgeye_git("sessiz_vadi", KIYI.x + 1.6, KIYI.y + 0.2, 1.0, 0.0, false)], ["Daha değil", func() -> void: pass]])
		elif a == 8:
			_sor(TK, "Işığı yaktık, bütün ada gördü. Kazan tam ısınana kadar buraya akacaklar. Hazır mısınız?", [["Hazırız", _dalga_basla], ["Biraz daha", func() -> void: pass]])
		else:
			return false
		return true
	if o.bolge != "sessiz_vadi":
		return false
	match str(n.id):
		"hatice":
			if a <= 4:
				_konus([["CANSEL HANIM", "Bu yüz… Atlas mı bu?"], ["ATLAS", "Benim, Cansel abla."], ["CANSEL HANIM", "Sana ekmek ayırmıştım. Kırk gün oldu, taş gibidir şimdi."], ["SEN", "Bu gece gidiyoruz. Hepimiz. Şafakta burası kalmayacak."],
					["CANSEL HANIM", "Peki. Kimseyi korkutmadan toplarım. Sen şu direğe bak, Ali kaç gündür ‘orada bir göz var’ diyor."]], func() -> void: _ilerle(5, "Yeni görev", "Bizi izleyen göz"))
			elif a == 5:
				_konus([["CANSEL HANIM", "Çocuklar uyumasın diye saklambaç dedim. Sen direğe bak."]])
			elif a == 6:
				_konus([["CANSEL HANIM", "Telsiz masanın yanında. Kime söz verdiysen şimdi çağır."]])
			else:
				return false
			return true
		"cemal":
			if a >= 5 and a <= 6 and not bv("cemal"):
				_konus([["MEHMET ÇAM", "Ben kalayım evlat. Evi bekleyecek biri lazım."]], func() -> void:
					_sor("MEHMET ÇAM", "Bu yaştan sonra nereye gideyim?", [["Atlas’a yolu sen gösterdin. Bir de bana göster.", func() -> void:
						o._bayrak["fin_cemal"] = 1
						_konus([["MEHMET ÇAM", "Hay Allah… Peki. Ama önde ben yürürüm, yolu ben bilirim."]], func() -> void: o.kaydet())], ["Nasıl istersen.", func() -> void: _konus([["MEHMET ÇAM", "Sağ ol. Giderken lambayı açık bırakın."]])]]))
				return true
		"elif":
			_konus([["AZRA", "Gidersek ağacım burada mı kalacak?"], ["SEN", "Ağaç beklemeyi bilir."], ["AZRA", "Ben saklambaçta hep kazanırım. Bu gece de kimse bulamaz beni."]])
			return true
	return false


# ---------------- 5-7: kamp ----------------
func _kamera() -> void:
	o.kilit = true
	for i in 3:
		Ses.cal("bmetal", 0.9)
		await _bekle(0.45)
	if _es.has("direk"):
		var tw := create_tween()
		tw.tween_property(_es.direk, "rotation:z", 1.45, 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	Ses.cal("cizir", 0.9)
	await _bekle(1.0)
	o.kilit = false
	_konus([["ALİ", "Söylemiştim! Kırmızı ışığı vardı, geceleri yanıyordu."], ["SEN", "Üç yıl boyunca izlediler. Bu geceden sonrasını göremeyecekler."]], func() -> void: _ilerle(6, "KAM 01 karardı", "Telsizden herkesi çağır."))


func _telsiz() -> void:
	Ses.cal("cizir", 0.8)
	var l: Array = [["DENİZ", "Bütün kanallardayım. Söyle, ben yayarım."], ["SEN", "Burası Sessiz Vadi. Bu gece adadan bir vapur kalkıyor. Yeri olmayan kimse kalmasın."]]
	if geldi("gulay"): l.append(["GÜLAY", "Korkuteli duydu. İlaçları da getiriyorum."])
	if geldi("hasan"): l.append(["HASAN USTA", "Trafoyu açık bırakıyorum. Yolumuz aydınlık olsun."])
	if geldi("nevin"): l.append(["DR. NEVİN", "Panematikos’tan geliyoruz. Yaralılarla."])
	if geldi("bora"): l.append(["REİS BORA", "Borcum vardı. Kara Bayrak iskeleyi tutar."])
	if geldi("niyazi"): l.append(["PERİHAN", "Niyazi kamyoneti çalıştırdı. Çayını da almış."])
	if geldi("kemal"): l.append(["MAHKUM KEMAL", "Koğuştakileri ben çıkarırım. O asansörü ben kurdum."])
	l.append(["DENİZ", "Duydunuz. Umut vapuru, Burgaz iskelesi, şafaktan önce."])
	_konus(l, func() -> void:
		_sor("CANSEL HANIM", "Hazırız. Kıyıya kadar nasıl gidelim?", [["Meşaleler yansın, hızlı gidelim", func() -> void:
			o._bayrak["fin_mesale"] = 1
			_kafile_basla()], ["Işık yok, sessiz gidelim", func() -> void:
			o._bayrak.erase("fin_mesale")
			_kafile_basla()]]))


func _kisi(m: String) -> Node3D:
	var k: Node3D = load("res://kodlar/karakter.gd").new()
	add_child(k)
	if m == "murat":
		k.kur("m", "murat", false, true)
	elif m == "elif":
		k.kur("f", "npc_elif", false, true)
		load("res://kodlar/elif.gd").giydir(k)
		k.olcek = 0.86
	else:
		k.kur("f" if m.ends_with("_k") else "m", "siv")
		k._yeni_yol_tak("res://varliklar/karakterler/%s.glb" % m)
	return k


func _kafile_basla() -> void:
	_ilerle(7, "Kafile yola çıktı", "Batıdaki kıyıya. Kimseyi geride bırakma.")
	_kafile_kur(KAMP)


func _kafile_kur(m: Vector2) -> void:
	for n in o.npc_yon.liste:
		if n.id in ["hatice", "cemal", "zeynep", "ali", "murat", "elif"] and (n.id != "cemal" or bv("cemal")):
			n.node.visible = false
			if n.get("golge") != null:
				n.golge.visible = false
			n.x = -500.0
	var L := ["npc_hatice_k", "elif", "npc_zeynep_k", "npc_ali_e", "murat", "npc_atlas_e"] + (["npc_cemal_e"] if bv("cemal") else [])
	for i in L.size():
		var a := i * TAU / L.size()
		var k := _kisi(L[i])
		var q := {"k": k, "m": L[i], "x": m.x + cos(a) * 1.8, "z": m.y + sin(a) * 1.5, "sira": 1.6 + i * 0.75, "ates": randf() * 2.0}
		if L[i] in ["murat"]:
			k.tool_id = "zipkinAtici"
			k.gun_a = 0.75
			_silahli.append(q)
		kafile.append(q)


func _kafile_kare(dt: float) -> void:
	var hizli := bv("mesale")
	var yanda := 0
	for q in kafile:
		var d := Vector2(o.px - q.x, o.pz - q.z)
		var k: Node3D = q.k
		k.move = 0.0
		if d.length() < 9.0:
			yanda += 1
		if d.length() > float(q.sira):
			o.zombi_yon._yol_iste = true
			var y: Vector2 = o.zombi_yon.yol(q.x, q.z)
			if y == Vector2.ZERO:
				y = d.normalized()
			for z in kafile:   # birbirinin içinden geçmesinler
				var u := Vector2(q.x - z.x, q.z - z.z)
				if z != q and u.length() < 0.7:
					y += u.normalized() * 0.8 if u.length() > 0.01 else Vector2(0.3, 0.1)
			var h: Vector2 = y.normalized() * (4.3 if d.length() > 6.0 or hizli else 3.0) * dt
			if o.bos_mu(q.x + h.x, q.z, 0.18):
				q.x += h.x
			if o.bos_mu(q.x, q.z + h.y, 0.18):
				q.z += h.y
			k.walk += dt * 10.0
			k.move = 1.0
			k.yaw = lerp_angle(k.yaw, atan2(y.x, y.y), 1.0 - exp(-dt * 9.0))
			if d.length() > 26.0:
				q.x = o.px + randf_range(-1.0, 1.0)
				q.z = o.pz + randf_range(-1.0, 1.0)
		k.position = Vector3(q.x, 0, q.z)
		k.poz()
	_gen -= dt
	if _gen <= 0.0 and o.zombi_yon.liste.size() < 26:
		_gen = 5.0 if hizli else 9.0
		_dogur(Vector2(o.px, o.pz), 2 if hizli else 1, 11.0, 16.0)
	if Vector2(o.px - KIYI.x, o.pz - KIYI.y).length() < 3.2:
		if yanda >= kafile.size():
			_kiyi()
		elif _gt <= 0.0:
			_gt = 6.0
			o.ipucu("Geride kalanlar var. Onları bekle.")
	_gt -= dt


func _kiyi() -> void:
	o._bayrak["fin"] = 8
	o.kilit = true
	await _karart(1.0, 1.0)
	_konus([[TK, "İki seferde taşırım. Çocuklar öne."], ["CANSEL HANIM", "Üç yıl oldu bu kıyıya inmeyeli."], ["YAĞIZ", "Arkama bakmıyorum. Bakarsam kalırım."]], func() -> void:
		o.xp_ekle(400)
		o._bolgeye_git("burgaz", 162.0, 86.0, 1.0, 0.0, false))


func _dogur(m: Vector2, n: int, r0: float, r1: float) -> int:
	var y := 0
	for i in n:
		for d in 40:
			var a := randf() * TAU
			var u := randf_range(r0, r1)
			var x := m.x + cos(a) * u
			var z := m.y + sin(a) * u
			if o.bos_mu(x, z, 0.4) and not o.suda_mi(x, z) and o._acik_alan(x, z):
				var q: Dictionary = o.zombi_yon.yarat(x, z)
				q["kal"] = 1
				q["ch"] = true
				q["finG"] = 1
				y += 1
				break
	return y


# ---------------- 8-9: iskele ----------------
func _ahali_kur() -> void:
	await Oturum.bolge_hazirla("tesis")
	if geldi("niyazi"):
		await Oturum.bolge_hazirla("kurtbeli")
	if not is_inside_tree():
		return
	var L := [["npc_hatice_k", 172.0, 85.8, 2.6], ["elif", 172.8, 86.2, 0.4], ["npc_zeynep_k", 173.8, 85.7, -2.4], ["npc_ali_e", 174.6, 86.3, 3.0], ["npc_deniz_k", 168.6, 85.7, -1.2]]
	if geldi("cemal"): L.append(["npc_cemal_e", 171.0, 86.3, 1.6])
	if geldi("gulay"): L.append(["npc_gulay_k", 175.6, 85.8, 1.0])
	if geldi("hasan"): L.append(["npc_hasan_e", 178.8, 86.3, -2.8])
	if geldi("nevin"): L.append(["npc_nevin_k", 169.8, 86.3, -1.5])
	if geldi("yusuf"): L.append(["npc_yusuf_e", 180.2, 85.8, -1.6])
	if geldi("niyazi"): L.append_array([["npc_niyazi_e", 181.4, 86.2, 1.9], ["npc_perihan_k", 181.4, 85.6, -1.4]])
	if geldi("kemal"): L.append(["npc_kemal_e", 176.6, 86.4, 3.1])
	for q in L:
		var k := _kisi(q[0])
		ahali.append({"k": k, "m": q[0], "x": q[1], "z": q[2], "yaw": q[3]})
	for q in ([["npc_bora_e", 160.6, 84.6, "tabanca"]] if geldi("bora") else []) + [["murat", 162.0, 86.4, "zipkinAtici"]] + ([["npc_nafiz_e", 158.2, 84.5, "tabanca"]] if _yan("yab", 4) == 2 else []):
		var k := _kisi(q[0])
		k.tool_id = q[3]
		k.gun_a = 0.75
		var s := {"k": k, "m": q[0], "x": q[1], "z": q[2], "yaw": -1.6, "ates": 1.0}
		ahali.append(s)
		_silahli.append(s)
	for q in ahali:
		q.k.position = Vector3(q.x, 0.36 if q.x > 170.5 else 0.0, q.z)
		q.k.yaw = q.yaw


func _dalga_basla() -> void:
	_no = 0
	_bek = 2.0
	_isi = 0.0
	_ilerle(9, "Vapuru koru", "Kazan ısınana kadar üç dalga.", 0)
	_halime()
	_yan_yardim()


## Yan bölgelerde yardım edilenler (yan_bolum.gd): Yıldız hortumla, Fikret’in avcıları mermiyle gelir; kalanlar uzaktan destek verir
var _yld: Node3D = null
var _yld_n := 0
var _fik: Node3D = null
var _fik_n := 0


func _yan(k: String, son: int) -> int:
	return int(o._bayrak.get(k + "Soz", 0)) if int(o._bayrak.get(k, 0)) >= son else 0


func _gelen(m: String, x: float, z: float) -> Node3D:
	var k := _kisi(m)
	k.position = Vector3(x, 0, z)
	k.yaw = PI if m != "itfaiyeci_k" else 0.0
	k.poz()
	return k


func _yan_yardim() -> void:
	if _yld != null or _fik != null:
		return
	var L: Array = []
	if _yan("bel", 4) == 1:
		_yld = _gelen("itfaiyeci_k", 150.4, 89.6)
		L.append("YILDIZ: “İtfaiye geldi! Hortum bende, her dalgada bir kez basarım.”")
	elif _yan("bel", 4) == 2:
		L.append("TELSİZ: “Ben Yıldız. Şehrin bütün sirenleri çalıyor. Sürünün bir kısmı geri döndü.”")
	if _yan("cam", 4) == 1:
		_fik = _gelen("npc_fikret_e", 165.6, 86.5)
		L.append("FİKRET: “Fenerleri görüp gelen iki avcı mermi yolladı. Listeye yazdım, gel al.”")
	elif _yan("cam", 4) == 2:
		for q in [["ilkYardim", 2], ["bandaj", 4]]:
			var v: int = o.ver(q[0], q[1])
			if v < q[1]:
				o.yere_birak(q[0], q[1] - v)
		L.append("Fikret’ten bir paket gelmiş. Not: “Yaylada herkes tamam. Seni de sayıyoruz.”")
	for i in L.size():
		get_tree().create_timer(5.0 + i * 5.0, false).timeout.connect(func() -> void: o.ipucu(L[i]))


func _hortum() -> void:
	_yld_n = _no
	Ses.cal("adimSu", 1.0, 0.7)
	Ses.cal("cizir", 0.8, 0.6)
	o.sarsinti = 0.1
	for i in 5:
		EFEKT.patla(o, 149.6 - i * 1.5, 88.6 - i * 0.5, Color(0.72, 0.88, 0.95, 0.75), 16, 0.9, 4.2, 0.2, 0.7, 5.0)
	for q in o.zombi_yon.liste.duplicate():
		if not q.has("insan") and Vector2(q.x - 147.0, q.z - 88.0).length() < 13.0:
			q["kilit"] = 4.0
			o.zombi_yon.hasar_ver(q, 3.0)
	o.ipucu("YILDIZ: “Basınç bitti! Şimdi sizde!”")


func _mermi_al() -> void:
	_fik_n = _no
	var v: int = o.ver("mermi", 14)
	if v < 14:
		o.yere_birak("mermi", 14 - v)
	o.ver("fisek", 3)
	Ses.cal("pick", 0.9)
	o.ipucu("FİKRET: “On dört mermi, üç fişek. İmza atmana gerek yok.”")


## Değirmendere bittiyse: kocasını söylediysen Halime çuvallarıyla gelir, sakladıysan yalnız çuvalları yollar
var _hal: Node3D = null
var _hal_n := 0


func _halime() -> void:
	if int(o._bayrak.get("deg", 0)) < 6 or _hal != null:
		return
	if int(o._bayrak.get("degSoz", 1)) == 1:
		_hal = _kisi("ciftci_k")
		_hal.position = Vector3(158.4, 0, 86.6)
		_hal.yaw = PI
		_hal.poz()
		_hal_n = 0
		o.ipucu("HALİME: “Haber ettin, geldim. Çuvallar burada, her dalgada gel al.”")
	else:
		_un_ver(2)
		o.ipucu("Halime iki un bombası yollamış. Not: “İsmail dönerse diye yerimdeyim.”")


func _un_ver(n: int) -> void:
	var v: int = o.ver("unBomba", n)
	if v < n:
		o.yere_birak("unBomba", n - v)
	Ses.cal("pick", 0.9)


func _un_al() -> void:
	_hal_n = _no
	_un_ver(2)
	o.ipucu("HALİME: “Fitili yanık, elinde tutma. Kalabalığa at!”")


var _dok_bek := 0


## Panematikos'ta affedilen Dr. Nevin savunma sırasında iyileştirir
func _doktor() -> void:
	_dok_bek = Time.get_ticks_msec() + 35000
	o.can = minf(o.can_max(), o.can + 45.0)
	o.kanama = 0.0
	o.zehir = 0.0
	Ses.cal("craft", 0.8)
	o.hud.yukselen(o.px, o.pz, "+45 CAN", Color("#8fe06a"), 2.2)


## Fabrika'da Bora'nın verdiği işaret fişeği: Kara Bayrak yardıma gelir (bir kez)
func _fisek() -> void:
	o.envanter.erase("fisek")
	o._bayrak["fin_fisek"] = 1
	Ses.cal("shot", 0.9, 0.7)
	for i in 5:
		load("res://kodlar/efekt.gd").patla(o, 161.4, 87.4, Color("#ff5a3a"), 14, 2.0 + i * 1.6, 2.6, 0.12, 0.9, 40.0)
	o.hud.duyur("Fişek göğe yükseldi", "Kara Bayrak seni gördü.", 3.2)
	await get_tree().create_timer(3.0, false).timeout
	if not is_inside_tree() or b() != 9:
		return
	var L := [["asker_e", 157.4, 88.6], ["asker_e", 158.0, 83.2], ["asker_e", 163.4, 88.8]]
	if int(o._bayrak.get("clkSon", 0)) == 1:
		L.append(["ciftci_e", 156.4, 86.0])
	for q in L:
		var k := _kisi(q[0])
		k.tool_id = "tabanca"
		k.gun_a = 0.75
		k.position = Vector3(q[1], 0, q[2])
		var s := {"k": k, "m": q[0], "x": q[1], "z": q[2], "yaw": -1.6, "ates": 0.8}
		ahali.append(s)
		_silahli.append(s)
	Ses.cal("gorevYeni", 0.8)
	o.hud.duyur("Kara Bayrak geldi", "DEPOCU KASIM: “Sözüm sözdü.”" if L.size() > 3 else "Bora’nın adamları iskelede.", 3.4)


func _finz() -> Array:
	return o.zombi_yon.liste.filter(func(q): return q.has("finG"))


func _dalga_kare(dt: float) -> void:
	_isi = minf(1.0, _isi + dt / 95.0)
	var kalan := _finz()
	if _no > 0 and not kalan.is_empty():
		_t += dt
		if _t > 28.0:   # takılıp kalan olursa yanına al
			_t = 14.0
			for q in kalan:
				if Vector2(q.x - o.px, q.z - o.pz).length() > 9.0:
					q.x = 148.0 + randf() * 3.0
					q.z = 84.0 + randf() * 5.0
					q.ch = true
		return
	_bek -= dt
	if _bek > 0.0:
		return
	if _no >= 3:
		_isi = 1.0
		_ilerle(10, "Kazan ısındı", "Denizden motor sesi geliyor.", 500)
		_korur()
		return
	var n: int = DALGA[_no] - (3 if _yan("bel", 4) == 2 else 0)
	_no += 1
	_t = 0.0
	_bek = 7.0
	for i in n:
		_dogur(Vector2(143.0, 88.0 + randf_range(-3.0, 8.0)), 1, 0.0, 7.0)
	o.hud.duyur("%d. dalga" % _no, ["Işığa geliyorlar.", "Bu sefer daha kalabalık.", "Son dalga. Kazan neredeyse hazır."][_no - 1], 2.6)
	Ses.zombi_fark()
	if _no == 2 and geldi("kemal"):
		o.ipucu("KEMAL (telsiz): “Koğuş kupkuru. On ikisi de asansörde, yukarı geliyoruz.”")


func _silah_kare(dt: float) -> void:
	for q in _silahli:
		var en = null
		var ed := 10.5
		for z in o.zombi_yon.liste:
			var d := Vector2(z.x - q.x, z.z - q.z).length()
			if d < ed and not z.has("insan"):
				ed = d
				en = z
		if en == null:
			continue
		var y := atan2(en.x - q.x, en.z - q.z)
		q.k.yaw = lerp_angle(q.k.yaw, y, 1.0 - exp(-dt * 8.0))
		q.ates -= dt
		if q.ates <= 0.0:
			q.ates = randf_range(1.6, 2.3)
			var ok: bool = q.m == "murat"
			o.zombi_yon.ates_izi(q.k, en.x, en.z, "zipkin" if ok else "mermi")
			Ses.cal("yay" if ok else "shot", 0.55)
			o.zombi_yon.hasar_ver(en, 1.6, true)


# ---------------- 10: Korur ----------------
var _bot: Node3D
var _kr: Array = []


func _temizle() -> void:
	for q in o.zombi_yon.liste.duplicate():
		q.node.queue_free()
		q.golge.queue_free()
		o.zombi_yon.liste.erase(q)


## Kapanış sahnelerinde düğmeler ve göstergeler gizlenir
func _sinema() -> void:
	for c in o.get_children():
		if c is CanvasLayer and c != o.npc_yon.dlg:
			c.visible = false


func _korur() -> void:
	_temizle()
	await Oturum.bolge_hazirla("tesis")
	o.kilit = true
	o.isinla(169.4, 86.1)
	o.fx = 1.0
	o.fz = 0.0
	_sahne = true
	_sinema()   # Korur sahnesinde can çubukları ve düğmeler görünmesin
	_uzak = 1.15
	o.kam_hedef = Vector2(176.0, 87.5)
	_bot = Node3D.new()
	o.add_child(_bot)
	_ek(_bot, "vpBot")
	_ek(_bot, "vpBotL", 0.9)
	_bot.rotation.y = PI
	_bot.position = Vector3(214.0, 0, 89.4)
	Ses.cal("cizir", 0.7)
	var tw := create_tween()
	tw.tween_property(_bot, "position:x", 177.5, 4.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tw.finished
	for q in [["npc_korur_e", 172.2, 86.2], ["npc_bekci_e", 173.6, 85.5], ["npc_bekci_e", 173.8, 86.7]]:
		var k := _kisi(q[0])
		k.position = Vector3(q[1], 0.36, q[2])
		k.yaw = -PI / 2.0
		if q[0] == "npc_bekci_e":
			k.tool_id = "tabanca"
			k.gun_a = 0.75
		k.poz()
		_kr.append(k)
	for q in ahali:   # iskelenin ortasını boşaltırlar: herkes vapura biner
		if q.x > 169.5:
			q.k.visible = false
	o.kam_hedef = Vector2(171.0, 86.6)
	_uzak = 0.85
	await _bekle(1.2)
	_konus([[KOR, "%d kişi. Tek tek saydım." % sayi()], [KOR, "Hiçbirinin adı hiçbir kayıtta yok. Ama o kâğıtlarda benimki var."], [KOR, "Ver onları. Vapur kalksın, kimse arkanızdan bakmaz."],
		["ATLAS", "Verirsek yaşarız. Ama başka bir vadide yine başlarlar."], ["DENİZ", "Belgeleri vapurdan ben okurum. Ama telsizim karşı kıyıya yetmez, sesi iskeledeki büyük verici taşıyacak."],
		["DENİZ", "Onun elektriği vapurdan geliyor. Biz kalkınca biri kolu elle çevirmeli, yoksa yayın susar."]], _secim)


func _secim() -> void:
	_sor("SEN", "Belgeler elimde. Bu kararın dönüşü yok.", [["Belgeleri ver", func() -> void: _emin(1)], ["Belgeleri yayınla", func() -> void: _emin(2)]])


func _emin(n: int) -> void:
	_sor("SEN", "Herkes kurtulacak. Kimse bilmeyecek." if n == 1 else "Herkes bilecek. Ama birimiz iskelede kalıp kolu çevirecek.", [["Kararım bu", func() -> void:
		o._bayrak["fin_son"] = n
		_ilerle(11, "", "", 0)
		if n == 1: _son1()
		else: _son2()], ["Dur, düşüneyim", _secim]])


func _son1() -> void:
	Ses.cal("paper", 1.0)
	_konus([[KOR, "Atlas’tan akıllı çıktın."], [KOR, "Beni bir daha görmeyeceksiniz. Ben sizi görebilirim, o ayrı."], ["ATLAS", "Gel. Vapur bekliyor."]], func() -> void:
		await _yelken(true)
		await _konus_bekle([["AZRA", "Bitti mi şimdi?"], ["ATLAS", "Bizim için bitti."], ["SEN", "Saydım. %d kişiyiz." % sayi()]])
		await _karart(1.0, 1.6)
		await _kam13()
		_kapanis())


func _son2() -> void:
	_konus([["DENİZ", "“Burası Burgaz. Adım Deniz. Şimdi okuyacaklarımın hepsi gerçek.”"], ["GÜVENLİK", "Komutanım… Korkuteli diyor. Benim ablam Korkuteli’ndeydi."], [KOR, "O vericiyi kapatın."], ["GÜVENLİK", "Hayır komutanım."]], func() -> void:
		for i in [1, 2]:
			_kr[i].tool_id = ""
			_kr[i].gun_a = 0.0
			_kr[i].yaw = atan2(_kr[0].position.x - _kr[i].position.x, _kr[0].position.z - _kr[i].position.z)
			_kr[i].poz()
		Ses.cal("teneke", 0.9)
		await _bekle(1.4)
		await _konus_bekle([[KOR, "Ne yaptığınızı bilmiyorsunuz."], ["ATLAS", "Herkes dinlerken vapura dokunamaz. Yayın susarsa açık denize varmadan sizi geri çevirir."],
			["ATLAS", "Kolu ben çeviririm."], ["SEN", "Hayır. Ben kalırım."], ["ATLAS", "Beni bulmaya geldin, buldun. Şimdi onları götür, kardeşim."]])
		await _yelken(false)
		await _konus_bekle([["AZRA", "Atlas abi neden gelmiyor?"], ["SEN", "Kolu çeviriyor. Yayın susmasın diye."], ["DENİZ", "“…yayın sürüyor. Bizi duyan varsa, kayda alsın.”"], [TK, "Açık denizdeyiz. Artık bize yetişemezler."]])
		await _karart(1.0, 1.4)
		await _rasim()
		_kapanis())


func _konus_bekle(l: Array) -> void:
	var bitti := [false]
	o.npc_yon.dlg.dizi(l, func() -> void: bitti[0] = true)   # sahne akarken: oyun durmaz
	while not bitti[0]:
		await get_tree().process_frame


## Vapur haritanın kenarını geçerken görünen boşluk: açık deniz devam eder
func _acik_deniz() -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaderlar/mz.gdshader")
	m.set_shader_parameter("atlas", load("res://varliklar/ada_zemin.png"))
	m.set_shader_parameter("mz_zemin", 3.0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	st.set_uv(Vector2(0.99, 0.458))
	for q in [Vector2(0, 0), Vector2(0, 1), Vector2(1, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		st.add_vertex(Vector3(216.0 + q.x * 90.0, 0.0, 20.0 + q.y * 130.0))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	o.add_child(mi)


## Vapur kalkar: güvertede oyuncu ve ötekiler, kamera vapurla gider
func _yelken(atlas: bool) -> void:
	await _karart(1.0, 0.9)
	_sinema()
	_temizle()
	_acik_deniz()
	for k in _kr:
		k.visible = false
	_bot.visible = false
	for q in ahali:
		q.k.visible = false
	for n in o.npc_yon.liste:   # Tarkan dümende
		if n.id == "tarkan":
			n.node.visible = false
			n.golge.visible = false
	o.oyuncu.visible = false
	o.golge.visible = false
	if o.ada_yon != null and not o.ada_yon.atlas.is_empty():
		o.ada_yon.atlas.k.visible = false
	vapur.get_node("Kopru").visible = false
	o.tod = 0.02
	_safak = true
	var G := [["npc_hatice_k", 8.6, 0.5, 0.9], ["elif", 9.3, 0.9, 1.2], ["murat", 8.4, -0.9, 1.0], ["npc_zeynep_k", 9.6, -0.5, 1.8], ["npc_ali_e", 10.2, 0.1, 1.5], ["npc_deniz_k", 7.8, 1.5, 0.4]]
	if atlas: G.append(["npc_atlas_e", 9.0, 1.7, 0.6])
	if geldi("bora"): G.append(["npc_bora_e", -10.6, 0.9, -1.6])
	if geldi("gulay"): G.append(["npc_gulay_k", -10.2, -0.7, -1.4])
	if geldi("nevin"): G.append(["npc_nevin_k", -9.6, 1.6, 0.3])
	if geldi("cemal"): G.append(["npc_cemal_e", 8.0, -1.9, 1.4])
	for q in G:
		var k := _kisi(q[0])
		k.reparent(vapur)
		k.position = Vector3(q[1], 1.8, q[2])
		k.yaw = q[3]
		k.poz()
	var tk := _kisi("npc_tarkan_e")   # köşkün yanında, dümen başında
	tk.reparent(vapur)
	tk.position = Vector3(5.2, 6.4, 2.15)
	tk.yaw = 1.3
	tk.poz()
	var ben: Node3D = o.oyuncu   # oyuncunun kendisi burunda
	ben.reparent(vapur)
	ben.visible = true
	_ben = ben
	if not atlas:   # iskelede kalan
		Modeller.glb_ekle("res://varliklar/verici.glb")
		_atlas = _kisi("npc_atlas_e")
		_atlas.position = Vector3(KOL.x - 0.62, 0.36, KOL.y + 0.05)
		_atlas.yaw = PI / 2.0
		for q in [["vpTelsiz", 0.0, KOL + Vector2(0.75, -0.55)], ["vpTelsizL", 0.95, KOL + Vector2(0.75, -0.55)], ["vpDinamo", 0.0, KOL], ["vpDinamoL", 0.95, KOL]]:
			_ek(o, q[0], q[1]).position = Vector3(q[2].x, 0.36, q[2].y)
		_kol = _ek(o, "vpKol")
		_kol.position = Vector3(KOL.x, 0.36 + 0.88, KOL.y + 0.26)
		_ceviriyor = true
	_sahne = true
	_uzak = 1.25
	o.kam_hedef = Vector2(174.5, 84.6)
	await _bekle(0.4)
	await _karart(0.0, 1.2)
	await _konus_bekle([[TK, "Halatları çözün! Umut kalkıyor."]])
	Ses.cal("kuleCani", 0.8)
	var tw := create_tween()
	tw.tween_property(vapur, "position:x", VAPUR.x + 34.0, 13.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await _bekle(5.5)
	_izle_vapur = true
	_uzak = 1.4
	await _bekle(4.0)


var _izle_vapur := false
var _safak := false
var _ben: Node3D


func _kam13() -> void:
	var tr := _ekran("res://varliklar/arayuz/kam13.png")
	Ses.cal("cizir", 0.8)
	await _karart(0.0, 0.5)
	await _konus_bekle([["YAVER", "“Yeni bölge hazır, komutanım.”"], [KOR, "“Kayda başla.”"]])
	await _karart(1.0, 0.8)
	tr.queue_free()


## Kolu çevirir: kol döner, sağ eli onu izler
const KOL := Vector2(172.6, 86.0)
var _atlas: Node3D
var _kol: Node3D
var _ceviriyor := false
var _heli: Node3D
var _kol_a := 0.0


func _kol_kare(dt: float) -> void:
	_kol_a += dt * 5.2
	_kol.rotation.z = -_kol_a
	_atlas.atk_var = true
	_atlas.atk = -1.12 - cos(_kol_a) * 0.26
	_atlas.atk_y = 0.0
	_atlas.atk_z = 0.0
	_atlas.crouch = 0
	_atlas.poz()


## Vapur açılınca Rasim gelir, Atlas halata tutunur
func _rasim() -> void:
	_izle_vapur = false
	_uzak = 0.9
	o.kamera_carpan = 0.9
	if o.lamba_yon != null:   # iskele elektriğini vapurdan alıyordu
		for l in o.lamba_yon.liste:
			if l.x > 166.0:
				l.i = 0
		o.lamba_yon.yenile()
	o.kam_hedef = Vector2(172.4, 85.4)
	o.cam_x = 172.4
	o.cam_z = 85.4
	await _karart(0.0, 1.0)
	await _bekle(1.2)
	await _konus_bekle([["DENİZ", "“Atlas, açık denizdeyiz. Kolu bırakabilirsin.”"]])
	_ceviriyor = false
	_atlas.atk_var = false
	_atlas.poz()
	await _bekle(0.7)
	var h = preload("res://kodlar/final_heli.gd").new()
	h.baslat(o, _atlas.position.x, _atlas.position.z + 0.15, 0.36)
	while not h.hazir():
		_atlas.yaw = lerp_angle(_atlas.yaw, PI, 0.06)
		_atlas.poz()
		await get_tree().process_frame
	await _konus_bekle([["RASİM", "“İkinci kez gelecek kadar cesur değilim demiştim.”"], ["RASİM", "“Yalan söylemişim. Tutun!”"]])
	h.tutun(_atlas)
	await _bekle(0.9)
	h.git_t = 0.0
	await _bekle(1.4)
	_heli = h   # kamera helikopterle gider
	_uzak = 1.3
	await _bekle(2.2)
	if o.emanet() == 1:   # babadan kalma tabanca sahibine döner
		await _konus_bekle([["SEN", "Rasim. Koltuğun altından aldığım şey… Babanın tabancası."], ["RASİM", "“Sende dursun demiştim.”"], ["SEN", "Durdu. Bir kere bile elimden bırakmadım."],
			["RASİM", "“…Kabzasını silmişsin.”"], ["SEN", "Her gece."], ["RASİM", "“Babam da her gece silerdi. Kardeşim kızardı, yemek soğuyor diye.”"], ["RASİM", "“Sağ ol. Bugün eve iki kişi götürüyorum. O görse çok sevinirdi.”"]])
		o.aletler = o.aletler.filter(func(t): return t.id != "tabanca")
		o.alet_i = 0
		o._bayrak["emV"] = 1
	await _konus_bekle([["ATLAS", "“Vapura yetişir miyiz?”"], ["RASİM", "“Kahveye bile yetişiriz.”"]])
	await _karart(1.0, 1.4)
	_heli = null
	h.queue_free()
	_atlas.visible = false


func _ekran(yol: String) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = load(yol)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.anchor_bottom = 0.6
	var z := ColorRect.new()
	z.color = Color(0.02, 0.03, 0.03)
	z.set_anchors_preset(Control.PRESET_FULL_RECT)
	_perde.get_parent().add_child(z)
	_perde.get_parent().move_child(z, 0)
	z.add_child(tr)
	tr.tree_exited.connect(z.queue_free)
	return tr


# ---------------- 11-12: kapanış ----------------
func kartlar() -> Array:
	var s2 := int(o._bayrak.get("fin_son", 1)) == 2
	var L: Array = [["npc_atlas_e", "ATLAS", "Yalıçam’da bir balkonda oturuyor. Telsizi hâlâ açık, ama artık kimseye seslenmiyor." if not s2 else "Vapur Yalıçam’a yanaştığında rıhtımda bekliyordu. Kolu çevirdiği eli bir hafta ağrıdı."],
		["murat_e", "YAĞIZ", "Bir balıkçı teknesinde çalışıyor. Arbaletini hâlâ yatağının altında tutuyor."],
		["npc_elif_k", "AZRA", "Okula başladı. Saklambaçta onu hâlâ kimse bulamıyor."],
		["npc_hatice_k", "CANSEL HANIM", "Yalıçam’da yeni bir kamp kurdu. Bu sefer kapısında kilit yok."]]
	L.append(["npc_cemal_e", "MEHMET ÇAM", "Vapurda en öndeydi. “Yolu ben bilirim,” dedi durdu." if geldi("cemal") else "Evi bekledi. Vapurdan görünen son ışık onun lambasıydı."])
	if geldi("gulay"): L.append(["npc_gulay_k", "GÜLAY", "Korkuteli’nden gelenlerle aynı sokakta oturuyor. Vitrini yine çirkin."])
	if geldi("hasan"): L.append(["npc_hasan_e", "HASAN USTA", "Yalıçam’ın elektriğini tek başına düzeltti. Kimseye teşekkür ettirmiyor."])
	if geldi("nevin"): L.append(["npc_nevin_k", "DR. NEVİN", "Belgelerle birlikte mahkemeye çıktı. Hiçbir şeyi inkâr etmedi." if s2 else "İlaç çalışmasını gizlice sürdürüyor. İlk deneği kendisi."])
	elif int(o._bayrak.get("pnNevin", 0)) == 2: L.append(["npc_nevin_k", "DR. NEVİN", "Panematikos’ta kaldı. Yirmi üç ismi her sabah yüksek sesle okuyor."])
	if geldi("bora"): L.append(["npc_bora_e", "REİS BORA", "İskelenin son nöbetini tuttu. “Borçlu kalmam,” dedi ve vapurdan ilk inen o oldu."])
	if geldi("niyazi"): L.append(["npc_perihan_k", "NİYAZİ İLE PERİHAN", "Çay ocağı açtılar. Camı yok, yalnız masaları var."])
	if geldi("kemal"): L.append(["npc_kemal_e", "KEMAL", "On iki kişiyi asansörle çıkardı. Hepsinin adını ezbere biliyor."])
	if int(o._bayrak.get("deg", 0)) >= 6: L.append(["ciftci_k", "HALİME", "Yalıçam’da bir fırın açtı. Kapısında iki isim yazıyor." if int(o._bayrak.get("degSoz", 1)) == 1 else "Değirmen hâlâ dönüyor. Penceresinde her gece bir lamba yanıyor."])
	if int(o._bayrak.get("sar", 0)) >= 4: L.append(["issiz_e", "ÇOBAN DURMUŞ", "Sürüsü Korkuteli’nin çayırında. Çıngırakları sayarak uyuyor." if int(o._bayrak.get("sarSoz", 1)) == 1 else "Sarıkaya’da bekliyor. Yel çarkının altına yeni bir taş koymuş."])
	if _yan("bel", 4) > 0: L.append(["itfaiyeci_k", "YILDIZ", "Ekibini Yalıçam’da buldu. Kaan bareti bu sefer düzgün çizmiş." if _yan("bel", 4) == 1 else "Şehrin sirenini her öğlen bir kez çalıyor. Artık cevap verenler var."])
	if int(o._bayrak.get("krd", 0)) >= 5: L.append(["npc_ayse_k", "AYŞE NİNE", "Masasında artık üç bardak var. Üçüncüsü yoldan geçenin."])
	if _yan("sis", 5) > 0: L.append(["npc_fikret_e", "MUHTAR FİKRET", "Listesini kapattı. Son satırda Selim’in adı var, karşısı boş." if _yan("sis", 5) == 1 else "Listesini kapattı. Selim’in sayfasını yanında taşıyor, kimseye göstermiyor."])
	if _yan("yab", 4) > 0: L.append(["npc_nafiz_e", "AVCI NAFİZ", "Tüfeğini sattı. Üç domuz yavrusuna bakıyor, kimseye anlatmıyor." if _yan("yab", 4) == 1 else "Tepeye döndü. Topal’la her akşam birbirlerine uzaktan bakıyorlar."])
	L.append(["npc_deniz_k", "DENİZ", "Sesi artık her radyoda tanınıyor." if s2 else "Atlas’ın kayıtlarını saklıyor. Hiçbirini yayınlamadı. Henüz."])
	L.append(["npc_tarkan_e", "TARKAN KAPTAN", "Umut’un dümenini kimseye bırakmadı. Üç yıl sonra ilk tarifesini kapısına astı."])
	L.append(["npc_korur_e", "HAŞMET KORUR", "Üç gün sonra Hermes hakkında soruşturma açıldı. İlk ifadeyi kendi adamları verdi." if s2 else "Hâlâ görevde. Kamera sayısı on üçe çıktı."])
	return L


func _kapanis() -> void:
	o._bayrak["fin"] = 12
	if not o._bayrak.has("bitti"):      # ikinci tur açılır
		Oturum.ayar["bittiN"] = int(Oturum.ayar.get("bittiN", 0)) + 1
		Oturum.kaydet()
	o._bayrak["bitti"] = int(o._bayrak.get("fin_son", 1))
	_izle_vapur = false
	if _ben != null:
		_ben.reparent(o)
	o.px = 160.9
	o.pz = 86.0
	o.kaydet()
	o.get_tree().paused = true
	Ses.yalniz("kapanis")
	var cl := CanvasLayer.new()
	cl.layer = 60
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(cl)
	var z := ColorRect.new()
	z.color = Color("#0b0c0d")
	z.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(z)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	z.add_child(cc)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(300, 0)
	v.add_theme_constant_override("separation", 16)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.add_child(v)
	var alt := UI.etiket("Devam etmek için dokun", 11, Color("#6d6656"), 600)
	alt.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	alt.offset_top = -56
	alt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	z.add_child(alt)
	_dokun = false
	z.gui_input.connect(func(e: InputEvent) -> void:
		if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed:
			_dokun = true)
	var L := kartlar()
	for q in L:
		for c in v.get_children():
			c.queue_free()
		v.modulate.a = 0.0
		var yol := "res://varliklar/arayuz/yuz/%s.png" % q[0]
		if ResourceLoader.exists(yol):
			var tr := TextureRect.new()
			tr.texture = load(yol)
			tr.custom_minimum_size = Vector2(162, 162)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.add_child(tr)
		v.add_child(_ort(q[1], 17, Color("#ffe2a0"), 900))
		v.add_child(_ort(q[2], 16, Color("#e8dcc0"), 600))
		await _solma(v, 1.0)
		await _dokunus(7.0)
		await _solma(v, 0.0)
	for c in v.get_children():
		c.queue_free()
	v.add_child(_ort(str(sayi()), 84, Color("#ffd24a"), 900))
	v.add_child(_ort("kişi o gece adadan ayrıldı." if sayi() >= 60 else "kişi o gece adadan ayrıldı. %d kişinin yeri boş kaldı." % (60 - sayi()), 16, Color("#e8dcc0"), 600))
	await _solma(v, 1.0)
	await _dokunus(9.0)
	await _solma(v, 0.0)
	for c in v.get_children():
		c.queue_free()
	alt.visible = false
	v.add_child(_ort("MAHALLE Z", 34, Color("#ffe2a0"), 900))
	v.add_child(_ort("Son: %s" % ("Gerçek" if int(o._bayrak.fin_son) == 2 else "Sessiz kurtuluş"), 15, Color("#b8ab8c"), 700))
	for q in [["Emeği geçenler", func() -> void: UI.emegi_gecenler(o)], ["Öteki sonu gör", func() -> void: _oteki()], ["Dünyada kal", func() -> void:
			o.get_tree().paused = false
			Oturum.devam = true
			Oturum.giris = false
			o.get_tree().reload_current_scene()], ["Ana menü", func() -> void:
			o.get_tree().paused = false
			o.get_tree().change_scene_to_file("res://sahneler/menu.tscn")]]:
		var d := UI.tahta_dugme(q[0], q[0] == "Dünyada kal", 50, 17)
		d.pressed.connect(q[1])
		v.add_child(d)
	await _solma(v, 1.0)


## Korur'un karşısına geri dön
func _oteki() -> void:
	o._bayrak["fin"] = 10
	o._bayrak.erase("bitti")
	o.olu = false
	o.kaydet()
	o.get_tree().paused = false
	Oturum.devam = true
	Oturum.giris = false
	o.get_tree().reload_current_scene()


var _dokun := false


func _ort(t: String, p: int, c: Color, k: int) -> Label:
	var l := UI.etiket(t, p, c, k)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 300
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _solma(n: Control, a: float) -> void:
	var tw := n.create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(n, "modulate:a", a, 0.45)
	await tw.finished


func _dokunus(s: float) -> void:
	_dokun = false
	var t := 0.0
	while not _dokun and t < s:
		t += get_process_delta_time()
		await get_tree().process_frame
	_dokun = false


# ---------------- kare ----------------
func _kayittan() -> void:
	var a := b()
	if o.bolge == "burgaz":
		if a == 9:
			a = 8
			o._bayrak["fin"] = 8
		if a == 11:
			a = 10
			o._bayrak["fin"] = 10
		if a >= 3 and a < 12:
			_isiklari_yak()
		if a >= 12:
			vapur.visible = false
		if a == 8 or a == 10:
			await _ahali_kur()
		if a == 10:
			_isi = 1.0
			_korur()
		return
	if a == 3:
		o._bayrak["fin"] = 4
		a = 4
	if a >= 4 and a <= 7:
		var t: MeshInstance3D = o._tek("vpTekne", Transform3D(Basis(Vector3.UP, 0.9), Vector3(KIYI.x - 1.4, -0.1, KIYI.y - 3.6)))
		t.name = "FinTekne"
		var d := Node3D.new()
		o.add_child(d)
		d.position = Vector3(DIREK.x, 0, DIREK.y - 0.6)
		_ek(d, "vpKamera")
		if a <= 5:
			_ek(d, "vpKameraL", 0.95)
		else:
			d.rotation.z = 1.45
		_es["direk"] = d
		var q := Node3D.new()
		o.add_child(q)
		q.position = Vector3(TELSIZ.x, 0, TELSIZ.y - 0.7)
		_ek(q, "vpTelsiz")
		_ek(q, "vpTelsizL", 0.9)
		if a == 7:   # kafile yolda kalmış: oyuncunun yanından sürer
			_kafile_kur(Vector2(o.px, o.pz))
		else:
			var k := _kisi("npc_atlas_e")
			kafile.append({"k": k, "m": "npc_atlas_e", "x": o.px + 1.0, "z": o.pz + 0.4, "sira": 2.2, "ates": 0.0})


func _process(dt: float) -> void:
	if o == null or o.npc_yon == null:
		return
	if not _hazir:
		_hazir = true
		_kayittan()
	for q in o.ix_liste:
		if str(q.id).begins_with("fin_"):
			q["r"] = q.r0 if str(q.lab.call()) != "" else 0.0
	var a := b()
	for k in ["yakit", "parca"]:
		if _es.has(k):
			_es[k].visible = a == 2 and not bv(k)
	if _safak:
		o.tod = 0.035
	elif aktif() and a >= 1 and a <= 10 and (o.tod < 0.80 or o.tod > 0.97):
		o.tod = 0.83
	if _sahne:
		o.kamera_carpan = lerpf(o.kamera_carpan, _uzak, 1.0 - exp(-dt * 1.6))
		if _izle_vapur:
			o.kam_hedef = Vector2(vapur.position.x + 9.0, vapur.position.z + 1.2)
			o.cam_x = lerpf(o.cam_x, o.kam_hedef.x, 1.0 - exp(-dt * 3.0))
		RenderingServer.global_shader_parameter_set("mz_fog_near", 34.0)
		RenderingServer.global_shader_parameter_set("mz_fog_far", 78.0)
	elif _uzak_ayar:
		o.kamera_carpan = lerpf(o.kamera_carpan, 1.0, 1.0 - exp(-dt * 3.0))
		if absf(o.kamera_carpan - 1.0) < 0.01:
			o.kamera_carpan = 1.0
			_uzak_ayar = false
	if _sahne:
		_uzak_ayar = true
	if _ceviriyor:
		_kol_kare(dt)
	if _heli != null and is_instance_valid(_heli):
		var hp: Vector3 = _heli._n.position
		o.kam_hedef = Vector2(hp.x + 0.4, hp.z - (hp.y - 2.0) * 0.55 + 0.6)
		o.cam_x = lerpf(o.cam_x, o.kam_hedef.x, 1.0 - exp(-dt * 2.2))
		o.cam_z = lerpf(o.cam_z, o.kam_hedef.y, 1.0 - exp(-dt * 2.2))
	if _ben != null:
		_ben.position = Vector3(9.9, 1.8, 1.0)
		_ben.yaw = 1.2
		_ben.move = 0.0
		_ben.poz()
	_bar.queue_redraw()
	if get_tree().paused or o.olu or o.ic:
		return
	if o.bolge == "burgaz":
		if a == 0 and int(o._bayrak.get("ada", 0)) >= 9 and not o.kilit:
			_gt += dt
			if _gt > 3.0:
				_anons()
		if a == 9:
			_dalga_kare(dt)
		if a == 8 or a == 9:
			_silah_kare(dt)
			for q in ahali:
				q.k.poz()
	elif a >= 4 and a <= 7:
		_kafile_kare_hepsi(dt, a)


var _uzak_ayar := false


func _kafile_kare_hepsi(dt: float, a: int) -> void:
	if a == 7:
		if not o.kilit:
			_kafile_kare(dt)
			_silah_kare_kafile(dt)
		return
	for q in kafile:   # Atlas
		var d := Vector2(o.px - q.x, o.pz - q.z)
		q.k.move = 0.0
		if d.length() > 2.2:
			o.zombi_yon._yol_iste = true
			var y: Vector2 = o.zombi_yon.yol(q.x, q.z)
			if y == Vector2.ZERO:
				y = d.normalized()
			var h: Vector2 = y * (4.4 if d.length() > 5.0 else 2.8) * dt
			if o.bos_mu(q.x + h.x, q.z, 0.2): q.x += h.x
			if o.bos_mu(q.x, q.z + h.y, 0.2): q.z += h.y
			q.k.walk += dt * 11.0
			q.k.move = 1.0
			q.k.yaw = lerp_angle(q.k.yaw, atan2(y.x, y.y), 1.0 - exp(-dt * 10.0))
			if d.length() > 24.0:
				q.x = o.px + 1.0
				q.z = o.pz
		q.k.position = Vector3(q.x, 0, q.z)
		q.k.poz()


func _silah_kare_kafile(dt: float) -> void:
	_silah_kare(dt)


func _bekle(s: float) -> void:
	await get_tree().create_timer(s, true).timeout


func _karart(a: float, s: float) -> void:
	var tw := create_tween()
	tw.tween_property(_perde, "color:a", a, s)
	await tw.finished


func _arayuz() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 3
	add_child(cl)
	_bar = Control.new()
	_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.draw.connect(_bar_ciz)
	cl.add_child(_bar)
	var cp := CanvasLayer.new()
	cp.layer = 30
	add_child(cp)
	_perde = ColorRect.new()
	_perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	_perde.color = Color(0.0, 0.0, 0.0, 0.0)
	_perde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cp.add_child(_perde)


func _bar_ciz() -> void:
	if b() != 9 or o.bolge != "burgaz":
		return
	var f: Font = o.hud.yazi_tipi(800)
	var x := roundf(_bar.size.x / 2.0) - 56.0
	var y := _bar.size.y - 176.0
	_bar.draw_string_outline(f, Vector2(x + 1, y - 3), tr("KAZAN"), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color("#1d120a"))
	_bar.draw_string(f, Vector2(x + 1, y - 3), tr("KAZAN"), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ffe9b0"))
	_bar.draw_rect(Rect2(x, y, 112, 12), Color("#1d120a"))
	_bar.draw_rect(Rect2(x + 2, y + 2, 108, 8), Color("#4a3220"))
	for i in roundi(_isi * 26.0):
		_bar.draw_rect(Rect2(x + 4 + i * 4, y + 4, 3, 4), Color("#e08a30"))
		_bar.draw_rect(Rect2(x + 4 + i * 4, y + 4, 3, 1), Color("#ffc070"))
