extends "res://kodlar/yan_bolum.gd"
## Kurt Deresi (zorunlu hikâye, Fabrika’dan sonra): aç köpekler ışıktan korkar. Ateşten ateşe yürü, röle kulesini çalıştır.
## _bayrak.krd: 0 Ayşe Nine’yle tanış · 1 ateşleri yakarak kuleye var · 2 aküyü bul, kuleyi çalıştır · 3 yayını gönder · 4 Ayşe Nine’ye dön · 5 bitti
## krdA: yanan ateş sayısı (ilki evin önünde) · krdAku: akü · krdRamo: 1 doğruyu söyledi (mühimmat, uzun yayın), 2 yalan (kısa yayın) · krdGun: ıhlamur
const AY := "AYŞE NİNE"
const R := "ALBAY RAMO"
const CIRA := 16.0
const ISIK := 6.4
var _alev: Array = []
var _cira := 0.0
var _el: Node3D
var _elk: Array = []         # veri.kampAtes içindeki ışık kaydı
var _uyari := false
var _yay := 0.0              # yayın 0..1
var _yt := 0.0
var _dalga := 0


func _init() -> void:
	K = "krd"
	SON = 5


func _c(i: int) -> Vector2:
	return _yer("cukur%d" % i)


func _yanan() -> int:
	return int(bv("A"))


func _kule() -> Vector2:
	return _yer("role") + Vector2(1.1, 2.3)


func _kur() -> void:
	for i in 5:
		_ix("ates%d" % i, _c(i) + Vector2(0, 1.1), 2.1, func() -> String:
			if b() < 1 or b() > 3: return ""
			if i < _yanan(): return "ÇIRAYI TUTUŞTUR" if _cira < CIRA * 0.8 else ""
			return ("ATEŞİ YAK" if _cira > 0.0 else "SÖNÜK ATEŞ (ÇIRAN YANMIYOR)") if i == _yanan() else "", _atese.bind(i))
	_ix("aku", _yer("hurda") + Vector2(0, 1.6), 2.2, func() -> String: return "AKÜYÜ SÖK" if b() == 2 and not bv("Aku") else "", func() -> void:
		_isle(_yer("hurda") + Vector2(0, 1.6), 6.0, "AKÜ SÖKÜLÜYOR", func() -> void:
			bs("Aku", 1)
			Ses.cal("pick", 1.0)
			o.hud.duyur("Akü sende", "Kulenin dolabına bağla.", 2.6)
			o.dg_goster()
			o.kaydet(), func() -> void:
				Ses.cal("bmetal", 0.7)
				o.zombi_yon.ses(o.px, o.pz, 12.0)))
	_ix("kule", _kule(), 2.4, func() -> String: return ("AKÜYÜ BAĞLA" if bv("Aku") else "RÖLE DOLABI (AKÜ YOK)") if b() == 2 else ("YAYINI GÖNDER" if b() == 3 and _yay <= 0.0 else ""), _dolap)
	_ix("magara", _yer("in") + Vector2(2.2, 0), 2.2, func() -> String: return "DUVARDAKİ NOT" if not o._bayrak.has("yabAcik") else "", _magara)
	_ix("ihlamur", _yer("cay") + Vector2(0, 1.0), 1.6, func() -> String: return "ÇAY İÇ" if b() == 5 and int(bv("Gun", -1)) != o.gun else "", _cay_ic)


func _basla() -> void:
	_kisi("ayse", AY, _yer("cay") + Vector2(-1.0, 0.7), 0.35, "f", "npc_ayse")
	for i in 5:
		_alev.append(null)
	_yak(0)
	for i in range(1, _yanan()):
		_yak(i)
	if b() >= 1 and b() <= 3:
		_kopekler(4)


func _yak(i: int) -> void:
	if _alev[i] == null:
		_alev[i] = _ates(_c(i))


func _kopekler(n: int) -> void:
	for i in n:
		for d in 60:
			var p := Vector2(o.px, o.pz) + Vector2.from_angle(randf() * TAU) * randf_range(13.0, 20.0)
			if o.bos_mu(p.x, p.y, 0.5) and o._acik_alan(p.x, p.y):
				o.vahsi_yon._yarat("kurt", p.x, p.y)
				break


func _surude() -> int:
	return o.vahsi_yon.liste.filter(func(a): return a.sp == "kurt").size()


## Işıkta mı: çıra yanıyor ya da yanan bir ateşin yakınında (vahsi.gd sorar)
func korunakli() -> bool:
	if b() < 1 or b() > 3 or _cira > 0.0:
		return true
	for i in _alev.size():
		if _alev[i] != null and _c(i).distance_to(Vector2(o.px, o.pz)) < ISIK:
			return true
	return b() == 3 and _kule().distance_to(Vector2(o.px, o.pz)) < 9.0


# ---------------- 1: ateşten ateşe ----------------
func _atese(i: int) -> void:
	if i < _yanan():
		_cira = CIRA
		Ses.cal("yaniyor", 0.9)
		o.ipucu("Çıra yandı. Sönmeden sıradaki ateşe yetiş.")
		return
	if _cira <= 0.0:
		o.ipucu("Çıran sönmüş. Yanan ateşe dön, yeniden tutuştur.")
		return
	_yak(i)
	bs("A", i + 1)
	_cira = CIRA
	Ses.cal("yaniyor", 1.0)
	Ses.cal("wood", 0.8)
	o.hud.yukselen(_c(i).x, _c(i).y, "ATEŞ %d/4" % i, Color("#ffc24a"), 2.6)
	o.xp_ekle(70)
	o.dg_goster()
	if i == 4:
		_ilerle(2, "Kuleye vardın", "Dolap boş. Yakındaki askerî kamyonun aküsü iş görür.", 120)
	else:
		o.kaydet()


func _cira_kare(dt: float) -> void:
	if _cira > 0.0:
		_cira = maxf(0.0, _cira - dt * (1.5 if o.kosuyor else 1.0))
		if _el == null:
			_el = ATES.new()
			_el.olcek = 0.42
			o.add_child(_el)
			_elk = [o.px, o.pz, 1.3]
			o.veri.kampAtes.append(_elk)
		_el.position = Vector3(o.px + o.fx * 0.25 - o.fz * 0.42, 1.5, o.pz + o.fz * 0.25 + o.fx * 0.42)
		_elk[0] = o.px
		_elk[1] = o.pz
		if _cira <= 0.0:
			o.ipucu("Çıra söndü! Köpekler yaklaşıyor, ateşe koş.")
			Ses.cal("urperti", 0.8)
	if _cira <= 0.0 and _el != null:
		_el.queue_free()
		_el = null
		o.veri.kampAtes.erase(_elk)


# ---------------- 2: kule ----------------
func _dolap() -> void:
	if b() == 3:
		_yay = 0.001
		_dalga = 0
		_yt = 3.0
		Ses.cal("notice", 0.9)
		o.hud.duyur("Yayın başladı", "Kulenin dibinde kal. Dolaba kimse yaklaşmasın.", 3.2)
		return
	if not bv("Aku"):
		o.ipucu("Kablolar sağlam, akü yok. Yakında bir askerî hurda gördün.")
		return
	_isle(_kule(), 5.0, "AKÜ BAĞLANIYOR", func() -> void:
		Ses.cal("bmetal", 1.0)
		o.rec_cal(5, _ramo), func() -> void: Ses.cal("tik", 1.0))


func _ramo() -> void:
	_sor([["TELSİZ", "Kayıt bitiyor. Hat susmuyor."], [R, "Evlat. Seni duyuyorum."], [R, "O kule kırk gündür kapalıydı. Kim açtı diye bakıyordum, sensin. Sevindim."], [R, "Kardeşinin belgeleri orada mı?"]],
		"SEN", "Az önce adını duydun. Atlas’ın sesinden.", [["Yalnız bir kayıt var", _cevap.bind(1)], ["Hiçbir şey bulamadım", _cevap.bind(2)]])


func _cevap(k: int) -> void:
	bs("Ramo", k)
	var L: Array = [[R, "Dürüstlüğün hoşuma gidiyor. O kaydı kimseye dinletme. Dolabın alt gözünde sana mühimmat var, şifresi 4719."], [R, "Kuleyi kapat, yoluna devam et. Hat sende açık kalsın."], ["SEN", "4719. Bu benim sicil numaram."]] if k == 1 else \
		[[R, "Yazık. Demek boşuna tırmandın."], [R, "Kuleyi kapat o zaman. Işığı yanan yer, ölüsü çok yer."], ["SEN", "Bilerek açık bıraktığını söylemedim."]]
	L.append(["SEN", "Atlas herkesi denize çağırmış. Yayın hiç gönderilmemiş. Düğme hâlâ burada."])
	_konus(L, func() -> void:
		if k == 1:
			_ver([["mermi", 20], ["sarjor", 1], ["fisek", 4]])
		else:
			_ver([["bandaj", 2]])
		_ilerle(3, "Atlas’ın yayını", "Dolaptaki düğmeye bas, yayını sen gönder.", 160))


# ---------------- 3: yayın ----------------
func _yayin_kare(dt: float) -> void:
	if _yay <= 0.0:
		return
	var p := _kule()
	if Vector2(o.px, o.pz).distance_to(p) > 22.0:
		_yay = 0.0
		o.ipucu("Kuleden uzaklaştın, yayın kesildi.")
		return
	var eng := _yakin(p, 2.3)
	if eng == 0:
		_yay = minf(1.0, _yay + dt / (72.0 if int(bv("Ramo")) == 1 else 52.0))
	_yt -= dt
	if _yt <= 0.0:
		_yt = 11.0
		_dalga += 1
		for q in _saldir(p, mini(mini(2 + _dalga, 5), 10 - _yakin(p, 26.0)), 13.0, 19.0, 3.0, "kosan" if _dalga % 3 == 0 else ""):
			q["dalgaz"] = 1
	if _yay >= 1.0:
		_yay = 0.0
		for q in o.zombi_yon.liste:
			q.erase("dalgaz")
		Ses.cal("gorevTamam", 0.9)
		_konus([["ATLAS · YAYIN", "“Bunu duyan herkes denize doğru gelsin.”"], ["TELSİZ", "Cızırtı. Sonra bir kadın sesi: “Duyduk.” Bir çocuk: “Biz de duyduk.” Uzaktan bir köpek havlıyor."],
			["SEN", "Demirde bir çizik var. Bıçakla kazınmış: “Kardeşim, sisin içine. Çanı dinle.”"]], func() -> void: _ilerle(4, "Yayın gitti", "Ayşe Nine’ye haber ver.", 260))


# ---------------- Ayşe Nine ----------------
func konus(n: Dictionary) -> bool:
	if str(n.id) != "ayse":
		return false
	match b():
		0:
			_konus([[AY, "Ateşe yaklaş evladım. Işığın içinde dur."], [AY, "Köyün köpekleri bunlar. Sahipleri gitti, aç kaldılar. Ateşten korkarlar, başka şeyden korkmazlar."], ["SEN", "Kardeşimi arıyorum. Adı Atlas."],
				[AY, "Şu taburede oturdu. Çayını içti, ağladı. Sonra kalktı gitti."], [AY, "Bardağını kaldırmadım. Dönerse soğuk içmesin diye her akşam tazeliyorum."],
				[AY, "Derenin karşısındaki kuleye çıkacağım dedi. Seslenmek istediği biri varmış."], [AY, "Yolda dört ateş yeri var, eskiden bekçiler yakardı. Al bu çırayı. Ateşten ateşe git, karanlıkta durma."]], func() -> void:
					o.tod = 0.79
					bs("A", 1)
					_cira = 0.0
					_kopekler(4)
					_ilerle(1, "Hava karardı", "Çıranı ateşte tutuştur, sıradaki ateşe yetiş.", 60))
		1, 2, 3: _konus([[AY, "Çıra kısa yanar. Koşarsan daha çabuk biter."], [AY, "Köpeklere vurursan kaçarlar. Ama doymadan bırakmazlar."]])
		4:
			_konus([[AY, "Radyoyu açık bırakmıştım. Onun sesiydi, değil mi?"], ["SEN", "Oydu. Ama düğmeye ben bastım."], [AY, "Otur o zaman. Şu tabureye."], [AY, "Kırk gündür o bardağı ona dolduruyorum. Bu akşam sen iç."],
				[AY, "Köpekler de sustu. Belki insan sesi duymak istiyorlardı."], [AY, "Kardeşin sisli koruya girdi. Orada bir çan çalar, gece gündüz. Sesin geldiği yere yürü."]], func() -> void:
					_ver([["ihlamur", 3], ["benzin", 1], ["konserve", 2]])
					bs("Gun", o.gun)
					o.can = minf(o.can_max(), o.can + 60.0)
					_ilerle(5, "Boş bardak", "Yol açıldı: Sisli Koru.", 420, true))
		_:
			var L := ["Bugün iki kişi geçti, denize gidiyoruz dediler. Kardeşinin sesini duymuşlar.", "Köpeklerden biri artık kapıda yatıyor. Adını Bekçi koydum.", "Bardaklar iki tane kalsın. Biri senin, biri onun."]
			bs("L", int(bv("L")) + 1)
			_konus([[AY, L[(int(bv("L")) - 1) % 3]]])
	return true


func _magara() -> void:
	Ses.cal("paper", 0.8)
	_konus([["NOT", "Mağaranın ağzında kurumuş kan, yerde dört ayak izi. Üçü derin, biri sığ."], ["NOT", "“Topal’ı buraya kadar kovaladım. Tepeye döndü. Ben de dönüyorum. — Avcı Nafiz”"], ["SEN", "Altında kömürle çizilmiş bir tepe ve bir ateş işareti var."]], func() -> void:
		o._bayrak["yabAcik"] = 1
		o.xp_ekle(80)
		o.hud.duyur("Gizli yer: Yaban Tepe", "Haritada açıldı.", 3.4)
		Ses.cal("gorevYeni", 0.9)
		o.kaydet())


func _cay_ic() -> void:
	bs("Gun", o.gun)
	Ses.cal("drink", 1.0)
	o.can = minf(o.can_max(), o.can + 45.0)
	_ver([["ihlamur", 1]])
	o.ipucu("Çay sıcak. Ayşe Nine yanına bir bardak daha koydu.")
	o.kaydet()


func gorev() -> Dictionary:
	match b():
		0: return {"t": "Dere kıyısındaki ışık", "h": "Yol çökmüş. Taş köprünün bu yanında bir ateş yanıyor, biri oturuyor.", "p": _p(_yer("cay") + Vector2(0, 1.4))}
		1:
			var i := clampi(_yanan(), 1, 4)
			if _cira <= 0.0:
				return {"t": "Çırayı tutuştur", "h": "Yanan ateşe dön, çırayı yak. Karanlıkta köpekler saldırır.", "p": _p(_c(i - 1) + Vector2(0, 1.1))}
			return {"t": "Sıradaki ateş (%d/4)" % (i - 1), "h": "Çıra sönmeden yetiş. Koşarsan daha çabuk biter.", "p": _p(_c(i) + Vector2(0, 1.1))}
		2: return {"t": "Kuleyi çalıştır", "h": "Aküyü kulenin dolabına bağla.", "p": _p(_kule())} if bv("Aku") else {"t": "Bir akü bul", "h": "Kulenin batısındaki hurda kamyonda sağlam bir akü var. Çıran yanık olsun.", "p": _p(_yer("hurda") + Vector2(0, 1.6))}
		3: return {"t": "Yayını gönder", "h": "Dolaptaki düğmeye bas, yayın bitene kadar kuleyi koru.", "p": _p(_kule())}
		4: return {"t": "Ayşe Nine’ye dön", "h": "Yayını duydu. Dere kıyısında bekliyor.", "p": _p(_yer("cay") + Vector2(0, 1.4))}
	return {}


func tamam() -> Dictionary:
	return {"t": "Kurt Deresi tamam", "h": "Atlas sisin içine yürümüş. Çan sesini izle: Sisli Koru."}


func _oldu() -> void:
	_cira = 0.0
	_yay = 0.0


func _kare(dt: float) -> void:
	_cira_kare(dt)
	if b() < 1 or b() > 3:
		if b() == 4 and _surude() > 0:
			for a in o.vahsi_yon.liste:
				if a.sp == "kurt" and not a.has("kac"):
					a["kac"] = 5.0
		return
	if o.tod > 0.9:      # yayın gidene kadar gece
		o.tod = 0.9
	elif o.tod < 0.76 and o.tod > 0.05:
		o.tod = 0.79
	_yt2 -= dt
	if _yt2 <= 0.0 and not o.ic:
		_yt2 = 3.0
		for a in o.vahsi_yon.liste:   # geride kalan köpek yetişir
			if a.sp == "kurt" and Vector2(a.x - o.px, a.z - o.pz).length() > 30.0:
				a["git"] = 1
		_eksik = 0.0 if _surude() >= 4 else _eksik + 3.0
		if _eksik >= 24.0 or _surude() == 0:   # kaçanların yerine yenisi gelir
			_eksik = 0.0
			_kopekler(4 - _surude())
	if not korunakli():
		if not _uyari:
			_uyari = true
			o.ipucu("Işıktan çıktın! Köpekler geliyor.")
	else:
		_uyari = false
	_yayin_kare(dt)


var _yt2 := 3.0
var _eksik := 0.0


func _bar_ciz() -> void:
	if not _is.is_empty():
		super()
	elif _yay > 0.0:
		var eng := _yakin(_kule(), 2.3) > 0
		_cubuk("DOLABA YAKLAŞTILAR!" if eng else "YAYIN GİDİYOR", _yay, Color("#6fa8b8"), Color("#ff9a7a") if eng else Color("#ffe9b0"))
	elif _cira > 0.0:
		_cubuk("ÇIRA", _cira / CIRA, Color("#ff9a34"), Color("#ff9a7a") if _cira < 6.0 else Color("#ffe9b0"))
	elif b() >= 1 and b() <= 3 and not korunakli():
		_cubuk("KARANLIKTASIN", 0.0, Color("#ff9a34"), Color("#ff9a7a"))
