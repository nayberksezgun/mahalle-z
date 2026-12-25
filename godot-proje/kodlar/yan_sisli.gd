extends "res://kodlar/yan_bolum.gd"
## Sisli Koru (zorunlu hikâye, Kurt Deresi’nden sonra): sisteki yoklama. Çanı çal, tenekelerin sesine yürü.
## _bayrak.sis: 0 Fikret’le tanış · 1 dört kayıp · 2 beşinci ses (ağaç ev, kayıt 6) · 3 akşam yoklaması · 4 ipler çalıyor (saldırı) · 5 bitti
## sisB: bulunanlar · sisSoz: 1 Selim’in adını okumaya devam, 2 artık okuma · karAcik: ağaç evdeki haritayla Karanlık Koru açılır
const F := "MUHTAR FİKRET"
const KISI := [["zehra", "ZEHRA", "f", "cif", "", Color(0.95, 0.92, 1.0)], ["cevat", "CEVAT USTA", "m", "ins", "", Color.WHITE], ["nalan", "NALAN ÖĞRETMEN", "f", "npc_sevgi", "", Color.WHITE], ["omer", "ÖMER", "m", "isz", "", Color(0.85, 1.0, 0.95)]]
const KAMP_YER := [Vector2(-3.4, 0.6), Vector2(-2.4, 2.2), Vector2(3.4, 1.0), Vector2(3.0, 2.6)]
const SOZ := [[["ZEHRA", "O çanı duyunca ağladım. Üç saattir aynı ağacın çevresinde dönüyorum."], ["ZEHRA", "Atlas mı? Ekmeğimi böldüm onunla. “Kardeşim gelirse ona da ver,” dedi. Al."]],
	[["CEVAT USTA", "Yavaş! İpe basma, tenekeler bütün ormanı çağırır."], ["CEVAT USTA", "İpleri ben gerdim. Sonra sisin içinde kendi ipimi kaybettim, iyi mi?"]],
	[["NALAN ÖĞRETMEN", "Yoklamada “burada” demek için kırk yıl bekledim."], ["NALAN ÖĞRETMEN", "Kardeşin çocuklara bir harita çizdirdi. Denizi hiç görmemişlerdi."]],
	[["ÖMER", "Sakın bağırma. Şurada üç tane var, ben ağaç taklidi yapıyorum."], ["ÖMER", "Fikret amca adımı okudu mu? Okuduysa yaşıyorum demektir."]]]
var _dugme: Button
var _soguma := 0.0
var _ses: Array = []       # [yer, kalan, yazı]
var _dal := 0
var _dt := 0.0
var _gelen: Array = []
var _ruz := 0.0


func _init() -> void:
	K = "sis"
	SON = 5


func _bul(i: int) -> bool:
	return (bv("B", []) as Array).any(func(q): return int(q) == i)


func _masa() -> Vector2:
	return _yer("masa")


func _kur() -> void:
	o.toz_renk = Vector3(0.62, 0.67, 0.69)
	_ix("agac", _yer("agacev") + Vector2(0, 1.9), 2.4, func() -> String: return "AĞAÇ EVE TIRMAN" if b() == 2 else ("DUVARDAKİ HARİTA" if b() > 2 and not o._bayrak.has("karAcik") else ""), _agac)
	_dugme = _dugme_kur("ÇANI ÇAL", _can)


## Hapishane’den sonra Fikret kafileyi Çamlıbel’e çıkarır, burada yalnız masa kalır
func _tasindi() -> bool:
	return b() >= 5 and (int(o._bayrak.get("cam", 0)) >= 1 or int(o.gorev.get("hapishane:kemal.7", 0)) >= 2)


func _basla() -> void:
	if _tasindi():
		_ix("not", _masa() + Vector2(0, 1.0), 1.8, func() -> String: return "MASADAKİ NOT", func() -> void:
			Ses.cal("paper", 0.8)
			_konus([["NOT", "“Yirmi yedi kişi yukarı çıktık. Çamlıbel’deyiz. Geç kalan bu kâğıdı okuyup patikayı izlesin. — F.”"]]))
		return
	_kisi("fikret", F, _masa() + Vector2(1.5, 0.5), 0.0, "m", "npc_fikret")
	_ates(_yer("ates"))
	for i in 4:
		_koy(i, _bul(i))
	if b() == 4:   # saldırının ortasında kaydolmuş
		o._bayrak[K] = 3


func _koy(i: int, kampta: bool) -> void:
	var q: Array = KISI[i]
	_kaldir(q[0])
	_kisi(q[0], q[1], _masa() + KAMP_YER[i] if kampta else _yer("kayip%d" % i), 0.2 if kampta else randf() * TAU, q[2], q[3], q[4], q[5])


# ---------------- çan ve cevaplar ----------------
func _can() -> void:
	if _soguma > 0.0 or o.ic:
		return
	_soguma = 5.0
	Ses.cal("can", 1.0)
	Ses.cal("cingirak", 0.8)
	o.zombi_yon.ses(o.px, o.pz, 13.0)
	var ben := Vector2(o.px, o.pz)
	var k := 0
	for h in _aranan():
		var g: float = h.distance_to(ben) / 60.0
		get_tree().create_timer(0.8 + g * 1.4 + k * 0.45, false).timeout.connect(func() -> void:
			var d: float = h.distance_to(Vector2(o.px, o.pz))
			Ses.cal("teneke", clampf(1.0 - d / 80.0, 0.12, 0.9))
			_ses.append([h, 3.2, "ÇOK YAKIN" if d < 12.0 else ("YAKIN" if d < 28.0 else ("UZAK" if d < 55.0 else "ÇOK UZAK"))]))
		k += 1


func _aranan() -> Array:
	if b() == 2:
		return [_yer("agacev") + Vector2(0, 1.9)]
	var L: Array = []
	for i in 4:
		if not _bul(i):
			L.append(_yer("kayip%d" % i))
	L.sort_custom(func(a, c): return a.distance_to(Vector2(o.px, o.pz)) < c.distance_to(Vector2(o.px, o.pz)))
	return L


func _bulundu(i: int) -> void:
	_konus(SOZ[i] + [["SEN", "İpi izle, muhtara git. Adını okuyacak."]], func() -> void:
		var L: Array = bv("B", [])
		L.append(i)
		bs("B", L)
		_ver([[["ekmek", 2], ["bakir", 3], ["pil", 2], ["mermi", 8]][i]])
		o.xp_ekle(90)
		if L.size() < 4:
			o.hud.duyur("%s bulundu (%d/4)" % [KISI[i][1], L.size()], "Çanı yeniden çal.", 2.6)
			o.dg_goster()
			o.kaydet()
		else:
			o._bayrak[K] = 2
			o.xp_ekle(120)
			o.dg_goster()
			o.kaydet()
			get_tree().create_timer(3.0, false).timeout.connect(func() -> void:
				Ses.cal("teneke", 0.35)
				_ses.append([_yer("agacev") + Vector2(0, 1.9), 4.0, "BİR TANE DAHA"])
				o.hud.duyur("Beşinci bir ses", "Dördü de bulundu. Ama biri daha cevap veriyor.", 4.0)))


# ---------------- 2: ağaç ev ----------------
func _agac() -> void:
	if b() > 2:
		_harita()
		return
	Ses.cal("wood", 0.9)
	_konus([["SEN", "Kimse yok. Rüzgârda sallanan bir teneke kutu, içinde bir çakıl taşı."], ["SEN", "Kutunun üstünde bıçakla kazınmış bir yazı: “Bunu izleyen kardeşimdir.”"], ["SEN", "Dibinde bir kaset var."]], func() -> void:
		o.rec_cal(6, func() -> void:
			_ilerle(3, "Akşam yoklaması", "Fikret listeyi okuyacak. Herkes orada.", 200)
			o.ipucu("Duvarda bir harita daha asılı.")))


func _harita() -> void:
	Ses.cal("paper", 0.8)
	_konus([["HARİTA", "Çocuk eliyle çizilmiş bir orman. Ortasında üç kırmızı göz var, her birinin altında bir direk."], ["HARİTA", "Kenarında Atlas’ın yazısı: “Kara orman. Burayı biri gözetliyordu. Kameraya el salladım.”"]], func() -> void:
		o._bayrak["karAcik"] = 1
		o.xp_ekle(80)
		o.hud.duyur("Gizli yer: Karanlık Koru", "Haritada açıldı.", 3.4)
		Ses.cal("gorevYeni", 0.9)
		o.kaydet())


# ---------------- 4: ipler ----------------
func _baslat() -> void:
	_dal = 0
	_dt = 2.0
	_gelen = []
	_ilerle(4, "İpler çalıyor!", "Teneke hangi yönden çalarsa oradan geliyorlar.")


func _saldiri_kare(dt: float) -> void:
	_gelen = _gelen.filter(func(q): return q.hp > 0.0 and is_instance_valid(q.node))
	_dt -= dt
	if _dt > 0.0 or (not _gelen.is_empty() and _dal > 0 and _dt > -16.0):
		return
	if _dal >= 4:
		if _gelen.is_empty():
			for i in 4:
				_kaldir(KISI[i][0])
				_koy(i, true)
			_konus([[F, "Durdu. Say bakayım."], ["CEVAT USTA", "Burada."], ["ZEHRA", "Burada."], ["NALAN ÖĞRETMEN", "Burada."], ["ÖMER", "Burada, muhtarım."],
				[F, "Defterin arkasına bir satır daha yazdım. “Misafir, bir gece.” Senin satırın."], [F, "Şu kaptanı ararsan hapishaneye git. Adaya mahkûmu hep o taşırdı."],
				[F, "Biz yukarı çıkacağız. Çamlıbel’e. Sis oraya varmaz."]], func() -> void:
					_ver([["ilkYardim", 1], ["fisek", 4], ["benzin", 1], ["konserve", 3]])
					_ilerle(5, "Liste tamam", "Yol açıldı: Hapishane.", 460, true))
		return
	_dal += 1
	_dt = 9.0
	var a := randf() * TAU
	for d in 24:   # açık bir yön bul
		var p := _masa() + Vector2.from_angle(a) * 17.0
		if o.zombi_yon._bos(p.x, p.y) and o._acik_alan(p.x, p.y):
			break
		a += TAU / 24.0
	var m := _masa() + Vector2.from_angle(a) * 17.0
	Ses.cal("teneke", 1.0)
	Ses.cal("can", 0.6)
	_ses.append([m, 4.5, "İP ÇALDI"])
	for k in 2 + _dal:
		for d in 30:
			var p := m + Vector2(randf_range(-3, 3), randf_range(-3, 3))
			if o.zombi_yon._bos(p.x, p.y):
				var q: Dictionary = o.zombi_yon.yarat(p.x, p.y, 3.0, "", "", "kosan" if k == 0 and _dal > 1 else "")
				q["dalgaz"] = 1
				q["kal"] = 1
				q.ch = true
				_gelen.append(q)
				break


# ---------------- konuşmalar ----------------
func konus(n: Dictionary) -> bool:
	for i in 4:
		if str(n.id) == KISI[i][0]:
			if b() == 1 and not _bul(i):
				_bulundu(i)
			else:
				_konus([[KISI[i][1], ["Ekmek bitti ama lafım bitmedi. Otur.", "İpler sağlam. Bu sefer kendiminkini de bağladım.", "Yarın çocuklara denizi anlatacağım. Bu sefer görmüş gibi.", "Muhtar beni iki kere saydı. Emin olmak istemiş."][i]]])
			return true
	if str(n.id) != "fikret":
		return false
	match b():
		0:
			_konus([[F, "Dur orada. Adın listede yok."], ["SEN", "Kardeşim buradan geçti. Atlas."], [F, "Sayfa on dört. “Misafir, bir gece.” Sabah saydım, yoktu."], [F, "Her şeyin bir listesi olmalı. Listede olmayan kurtulmaz."],
				[F, "Bu akşam dördü eksik. Sis bastı, iplerini kaybettiler. Bağıramazlar, zombiler duyar."], [F, "Her birinde bir teneke var. Bu çanı çal, tenekeyle cevap verirler. Sesin geldiği yere yürü."],
				[F, "Çanı durmadan çalma. Sisin içinde yalnız onlar yok."]], func() -> void: _ilerle(1, "Sisteki yoklama", "Çanı çal, cevabın geldiği yöne yürü.", 60))
		1, 2: _konus([[F, "%d kişi eksik. Çanı çal, dinle, yürü." % (4 - (bv("B", []) as Array).size())]] if b() == 1 else [[F, "Dördü de tamam. Kalan ses kimin, onu bilmiyorum. Listede yok."]])
		3:
			_sor([[F, "Yoklama. Zehra."], ["ZEHRA", "Burada."], [F, "Cevat. Nalan. Ömer."], ["ÖMER", "Buradayız muhtarım."], [F, "Selim."], ["SEN", "Kimse cevap vermiyor."],
				["NALAN ÖĞRETMEN", "Selim onun oğlu. İlk gece sise girdi. Kırk gündür her akşam okur."], [F, "Selim. Yok."]],
				"SEN", "Fikret kalemini listenin üstünde tutuyor.", [["Okumaya devam et, belki duyar", _karar.bind(1)], ["Bırak artık, muhtar", _karar.bind(2)]])
		4: _konus([[F, "Sonra konuşuruz! İp çaldı!"]])
		_:
			var L := ["Selim’i okudum. Cevap yok. Yarın yine okurum.", "Yayla için liste yapıyorum. Kim ne taşıyacak, kim önden gidecek.", "Adın sayfa on beşte. Silinmez kalemle."] if int(bv("Soz")) == 1 else ["Dün akşam Selim’in adını okumadım. Gece uyudum. İlk kez.", "Yayla için liste yapıyorum. Kim ne taşıyacak, kim önden gidecek.", "Adın sayfa on beşte. Silinmez kalemle."]
			bs("L", int(bv("L")) + 1)
			_konus([[F, L[(int(bv("L")) - 1) % 3]]])
	return true


func _karar(k: int) -> void:
	bs("Soz", k)
	_konus([[F, "Duyar. Duysun diye çanı büyük aldım."]] if k == 1 else [[F, "Kapatırsam öldüğünü ben yazmış olurum."], [F, "Peki. Bu akşamlık yalnız sayfayı çeviriyorum."]] , func() -> void:
		_sahne = false
		Ses.cal("teneke", 0.8)
		_konus([["CEVAT USTA", "Muhtar! İp çaldı!"]], _baslat))


func gorev() -> Dictionary:
	match b():
		0: return {"t": "Sisin içindeki çan", "h": "Bir çan çalıyor. Kereste atölyesinin batısında biri var.", "p": _p(_masa() + Vector2(1.0, 1.4))}
		1: return {"t": "Kayıplar (%d/4)" % (bv("B", []) as Array).size(), "h": "Çanı çal, tenekelerin cevap verdiği yöne yürü."}
		2: return {"t": "Beşinci ses", "h": "Listede olmayan biri cevap veriyor. Çanı çal, sesi izle."}
		3: return {"t": "Akşam yoklaması", "h": "Fikret listeyi okuyacak.", "p": _p(_masa() + Vector2(1.0, 1.4))}
		4: return {"t": "İpler çalıyor", "h": "Tenekenin çaldığı yönden gelirler. Kampı koru.", "p": _p(_masa() + Vector2(0, 2.0))}
	return {}


func tamam() -> Dictionary:
	if _tasindi():
		return {"t": "Boş kamp", "h": "Fikret kafileyi Çamlıbel’e çıkarmış."}
	return {"t": "Sisli Koru tamam", "h": "Adaya tekne süren kaptan hapishanede."}


func _oldu() -> void:
	if b() == 4:
		o._bayrak[K] = 3
		for q in _gelen:
			q.erase("dalgaz")


func _kare(dt: float) -> void:
	o.toz = move_toward(o.toz, 0.0 if o.ic else ([0.72, 0.9, 0.9, 0.78, 0.82, 0.45][clampi(b(), 0, 5)]), dt * 0.3)
	_soguma = maxf(0.0, _soguma - dt)
	_dugme.visible = b() in [1, 2] and not o.ic and _is.is_empty()
	_dugme.modulate.a = 0.5 if _soguma > 0.0 else 1.0
	for q in _ses.duplicate():
		q[1] -= dt
		if q[1] <= 0.0:
			_ses.erase(q)
	for i in 4:   # bulunan kişi, gözden uzaklaşınca kampa döner
		if _bul(i):
			for n in o.npc_yon.liste:
				if n.id == KISI[i][0] and Vector2(n.x, n.z).distance_to(_masa()) > 12.0 and Vector2(n.x, n.z).distance_to(Vector2(o.px, o.pz)) > 15.0:
					_koy(i, true)
					break
	if b() == 4:
		_saldiri_kare(dt)


func _bar_ciz() -> void:
	super()
	for q in _ses:
		_ok(q[0], q[2], minf(1.0, q[1]))
