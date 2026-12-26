extends Node3D
## Korkuteli: ışıkla sürüyü gütmek. Her mahallenin ışık panosu var; jeneratör aynı anda en çok iki mahalleyi, o da kısa süre besler.
## Sürü yanan mahalleye gider, sönünce yerine döner. Yol alanları: veri/korkuteli_yol.bin (kasaba_harita.py)
## _bayrak.kas: 0 Salih · 1 Garaj’ı yak · 2 Taş Han · 3 camideki üç kişi · 4 onları hana getir · 5 eczane · 6 Kara Bayrak ışığı açtı · 7 ilaç · 8 trafoya ulaş
##   9 Hasan’ın işleri (u2 … u2.3) · 10 ana şalter · 11 hali yak · 12 sürü hale dolsun, kepenk · 13 şafak, Atlas’ın kaydı · 14 bitti   (kasSon: 1 kilitli, 2 yandı)
const MAH := ["Çarşı", "Garaj", "Bağlar", "Yukarı Mahalle", "Lojmanlar"]
const SURE := 75.0          # sigorta atana kadar
const BEK := 14.0           # atan sigortanın soğuması
const HAL := 5              # yol alanı sırası
const EV := {"yol": 6, "tas": 7, "tahta": 8, "dogu": 9, "trafo": 10, "meydan": 11}
const YERLES := {1: ["yol", 13], 2: ["yol", 13], 3: ["tas", 6, "tahta", 4, "dogu", 4], 4: ["tas", 6, "tahta", 4, "dogu", 4], 5: ["tas", 6, "tahta", 4, "dogu", 4], 6: ["tas", 6, "tahta", 4, "dogu", 4], 7: ["tas", 6, "dogu", 5],
	8: ["trafo", 12], 10: ["meydan", 8, "tas", 6, "yol", 4], 11: ["meydan", 8, "tas", 6, "yol", 4], 12: ["meydan", 8, "tas", 6, "yol", 4]}
const HAL_IC := Rect2(71.4, 143.6, 9.2, 5.4)
const YON := [Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1)]
const KARAKTER := preload("res://kodlar/karakter.gd")
const KISI := [["serife", "ŞERİFE NİNE", "f", "npc_hatice", 78.6, 98.8, 0.3], ["efe", "EFE", "m", "npc_ali", 77.7, 99.5, 0.6], ["riza", "BAKKAL RIZA", "m", "cif", 79.8, 99.4, -0.3]]
const SOZ := {"serife": ["Feneri getiren sen misin? Gözün karanlık görmesin.", "İki aydır komşunun sesini duymamıştım.", "Bu atkı Salih’e. Geceleri kapıda üşüyor."],
	"efe": ["Camide saymayı öğrendim. Bine kadar.", "Ninem uyurken ben nöbet tuttum.", "Işıkları sen mi yaktın? Bir daha yak!"],
	"riza": ["Işık gelince dükkânı açasım geldi. Satacak bir şey yok ama olsun.", "Trafonun sesini duyunca ağladım, kimseye söyleme.", "Veresiye defteri duruyor. Merak etme, seninkini sildim."]}
var o: Node3D
var hed: Dictionary
var _alan: PackedByteArray
var _n := 176
var _kalan := [0.0, 0.0, 0.0, 0.0, 0.0]   # yanma süresi
var _bek := [0.0, 0.0, 0.0, 0.0, 0.0]
var _zorla := false          # Kara Bayrak Lojmanlar’ı açık tutuyor
var _hal := false
var _bar: Control
var _isikli: Array = []      # [düğüm, mahalle]
var _kepenk: MeshInstance3D
var _halL: MeshInstance3D
var _grup: Array = []        # yürüyen üç kişi
var _t := 0.0
var _uyar := 0.0
var _tik := 0.0
var _hazir := false
var _sahne := false
var _oldu := false


func b() -> int:
	return int(o._bayrak.get("kas", 0))


func _v(k: String) -> Vector2:
	return Vector2(hed[k][0], hed[k][1])


func _yer(k: String) -> Vector2:
	return Vector2(o.veri.adlar[k][0], o.veri.adlar[k][1])


func _mah(x: float, z: float) -> int:
	for i in MAH.size():
		var r: Array = o.veri.mah[MAH[i]]
		if x >= r[0] and x <= r[2] and z >= r[1] and z <= r[3]:
			return i
	return -1


func kur(oyun: Node3D) -> void:
	o = oyun
	hed = o.veri.hed
	_n = int(o.veri.N)
	_alan = FileAccess.get_file_as_bytes("res://veri/korkuteli_yol.bin")
	for m in MAH.size():
		var p: Array = o.veri.pano[MAH[m]]
		o.ix_liste.append({"id": "kas_p%d" % m, "x": p[0], "z": p[1] + 0.3, "r": 1.9, "fn": _pano.bind(m), "lab": _pano_ad.bind(m)})
	_olay("cami", _yer("ksCami") + Vector2(0, 1.6), 2.2, "İÇERİ SESLEN", 3, _cami)
	_olay("ilac", _yer("yb_eczane") + Vector2(3.4, 0.9), 2.0, "İLAÇLARI AL", 7, _ilac)
	_olay("salter", _yer("ksTrafo") + Vector2(3.0, 1.0), 2.0, "ANA ŞALTERİ İNDİR", 10, _ana_salter)
	_olay("hal", _yer("halPano") + Vector2(0, 0.6), 2.0, "HALİ YAK", 11, _hal_yak)
	o.ix_liste.append({"id": "kas_kep", "x": _yer("halPano").x, "z": _yer("halPano").y + 0.6, "r": 2.0, "fn": _kapat, "lab": func() -> String: return "KEPENKLERİ İNDİR" if b() == 12 and _icerde() >= _gerek() and not _sahne else ""})
	var kt := Transform3D(Basis.IDENTITY, Vector3(_yer("ksHal").x, 0, _yer("ksHal").y))
	_kepenk = o._tek("ksKepenk", kt, Color.WHITE, 0.0, true)
	_bar = Control.new()
	_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.draw.connect(_bar_ciz)
	o.hud.kok.add_child(_bar)


func _olay(k: String, p: Vector2, r: float, yazi: String, asama: int, fn: Callable) -> void:
	o.ix_liste.append({"id": "kas_" + k, "x": p.x, "z": p.y, "r": r, "fn": fn, "lab": func() -> String: return yazi if b() == asama and not _sahne else ""})


## Kayıt yüklendikten sonra bir kez
func _basla() -> void:
	var g: Dictionary = o.gorev
	if not o._bayrak.has("kas"):   # eski kayıt: kasabayı bitirmiş ya da trafoyu çalıştırmış olabilir
		if int(g.get("korkuteli:u2.4", 0)) == 2:
			o._bayrak["kas"] = 14
			o._bayrak["kasSon"] = 1
		elif int(g.get("korkuteli:u2.3", 0)) == 2:
			o._bayrak["kas"] = 9
	var don := {4: 3, 6: 5, 12: 11}
	if don.has(b()):   # yarıda kalan sahne baştan
		o._bayrak["kas"] = don[b()]
	for l in get_tree().get_nodes_in_group("kasL"):
		_isikli.append([l, _mah(l.position.x, l.position.z)])
		if absf(l.position.x - _yer("ksHal").x) < 0.3 and absf(l.position.z - _yer("ksHal").y) < 0.3:
			_halL = l
	if b() >= 5:
		for q in KISI:
			_kisi_koy(q)
	if b() >= 13:
		_bitti_goster()
	_isiklari_yaz()
	_yerlestir()


# ---------------- ışık ----------------
func gece() -> bool:
	return o._gece() > 0.55


func yanan() -> Array:
	return range(5).filter(func(m): return _kalan[m] > 0.0)


func _isiklari_yaz() -> void:
	var hep := b() >= 13
	for m in 5:
		o.lamba_yon.mahalle(m, hep or _kalan[m] > 0.0)
	o.lamba_yon.yenile()
	for q in _isikli:
		if is_instance_valid(q[0]):
			q[0].visible = hep or _hal and q[0] == _halL or q[1] >= 0 and _kalan[q[1]] > 0.0 or q[1] < 0 and b() >= 9


func _pano_ad(m: int) -> String:
	if b() >= 9 or _sahne:
		return ""
	if b() == 0:
		return "KİLİTLİ PANO"
	return "IŞIĞI KAPAT" if _kalan[m] > 0.0 else "%s: IŞIĞI YAK" % MAH[m].to_upper().replace("i", "İ")


func _pano(m: int) -> void:
	if b() == 0:
		Ses.cal("kilitli", 0.8)
		o.ipucu("Pano kilitli. Girişteki bekçi Salih’te anahtarı vardır.")
		return
	if _kalan[m] > 0.0:
		_sondur(m, false)
		if b() == 6 and m == 4:
			_zorla = false
			o.xp_ekle(150)
			_konus([["SEN", "Karanlık. Bu sefer benden yana."], ["SEN", "Eczanenin önündeki koliyi alıp buradan gitmeliyim."]], func() -> void: _ilerle(7, "Pano sende", "Eczanedeki ilaçları al."))
		return
	if not gece():
		o.ipucu("Gündüz ışığın faydası yok. Karanlığı beklemelisin.")
		return
	if _bek[m] > 0.0:
		Ses.cal("kilitli", 0.7)
		o.ipucu("Sigorta sıcak. %d saniye bekle." % ceili(_bek[m]))
		return
	if yanan().size() >= 2:
		Ses.cal("cizir", 0.8)
		o.ipucu("Jeneratör üçüncü mahalleyi kaldırmaz. Önce birini kapat.")
		return
	_yak(m, SURE)
	if b() == 1 and m == 1:
		_ilerle(2, "Garaj yandı", "Sürü buraya geliyor. Karanlıktan Taş Han’a geç!")


func _yak(m: int, sure: float) -> void:
	_kalan[m] = sure
	Ses.cal("bmetal", 0.9)
	Ses.cal("cizir", 0.6)
	_isiklari_yaz()
	var h := _v(MAH[m])
	for q in o.zombi_yon.liste:   # çevrede dolaşanlar da ışığa döner
		if not q.has("insan") and not q.has("kasS") and not q.ch and Vector2(q.x - h.x, q.z - h.y).length() < 45.0:
			q.snd = {"x": h.x + randf_range(-6.0, 6.0), "z": h.y + randf_range(-4.0, 4.0), "t": 30.0}


func _sondur(m: int, atti: bool) -> void:
	_kalan[m] = 0.0
	_bek[m] = BEK if atti else 4.0
	Ses.cal("cizir" if atti else "kapak", 0.8)
	_isiklari_yaz()
	if atti:
		o.hud.duyur("Sigorta attı", "%s karardı. Sürü geri dönüyor." % MAH[m], 2.6)


# ---------------- sürü ----------------
func suru() -> Array:
	return o.zombi_yon.liste.filter(func(q): return q.has("kasS"))


## Bu aşamanın sürüsü: eksik olanlar yerlerine doğar, fazlası olmaz
func _yerlestir() -> void:
	var y: Array = YERLES.get(b(), [])
	var L := suru()
	if y.is_empty():
		for q in L:
			q.erase("kasS")
			q.erase("kal")
		return
	var i := 0
	for k in range(0, y.size(), 2):
		var ev: int = EV[y[k]]
		for s in int(y[k + 1]):
			if i < L.size():
				L[i]["kasS"] = ev
			else:
				_dogur(ev, _v(y[k]))
			i += 1


func _dogur(ev: int, m: Vector2) -> void:
	for d in 60:
		var a := randf() * TAU
		var u := sqrt(randf()) * 6.5
		var x := m.x + cos(a) * u
		var z := m.y + sin(a) * u
		if o.zombi_yon._bos(x, z) and Vector2(x - o.px, z - o.pz).length() > 9.0:
			var q: Dictionary = o.zombi_yon.yarat(x, z, 3.0, "", "", "normal" if randf() < 0.75 else "")
			q["kasS"] = ev
			q["kal"] = 1
			q["kasR"] = randf_range(0.6, 4.6)
			return


## zombi.gd sorar: [yön, hız]
func yon(q: Dictionary) -> Array:
	var h: int = q.kasS
	var isik := false
	if _hal:
		h = HAL
		isik = true
	else:
		var en := INF
		for m in 5:
			if _kalan[m] > 0.0:
				var p := _v(MAH[m])
				var d := Vector2(q.x - p.x, q.z - p.y).length()
				if d < en:
					en = d
					h = m
					isik = true
	if isik and not q.has("kasG"):   # hepsi aynı anda dönmez
		q["kasG"] = randf_range(0.0, 3.5)
	elif not isik:
		q.erase("kasG")
	if isik and q.kasG > 0.0:
		q.kasG -= get_process_delta_time()
		return [Vector2.ZERO, 0.0]
	var i := clampi(floori(q.x), 0, _n - 1)
	var j := clampi(floori(q.z), 0, _n - 1)
	var y := _alan[h * _n * _n + j * _n + i]
	var ad: String = hed.keys()[h]
	var mrk := _v(ad)
	var kalan := Vector2(q.x - mrk.x, q.z - mrk.y).length()
	if y >= 8 or kalan < float(q.get("kasR", 2.0)):
		q["kasO"] = float(q.get("kasO", 0.0)) - get_process_delta_time()
		if q.kasO <= 0.0:
			q["kasO"] = randf_range(1.5, 4.0)
			q["kasD"] = Vector2.from_angle(randf() * TAU) if randf() < 0.6 else Vector2.ZERO
		return [q.get("kasD", Vector2.ZERO), 0.45]
	var c: Vector2i = YON[y]
	return [Vector2(i + c.x + 0.5 - q.x, j + c.y + 0.5 - q.z).normalized(), 2.5 * float(q.spd) if isik else 1.5 * float(q.spd)]


# ---------------- hikâye ----------------
func _ilerle(n: int, baslik: String, alt := "") -> void:
	o._bayrak["kas"] = n
	o.hud.duyur(baslik, alt, 3.4)
	Ses.cal("gorevYeni", 0.8)
	_yerlestir()
	o.kaydet()


func _konus(l: Array, son := Callable()) -> void:
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(l, func() -> void:
		o.get_tree().paused = false
		if son.is_valid():
			son.call())


## npc.gd sorar: hikâye konuşması varsa true
func konus(n: Dictionary) -> bool:
	const S := "SOKAK BEKÇİSİ SALİH"
	const H := "HASAN USTA"
	match str(n.id):
		"u0":
			if b() != 0:
				return false
			_konus([[S, "Dur. Işığını söndür, sesini kıs."], [S, "Kasabada iki şey kaldı: karanlık ve sürü. Sürü ışığa gider, hiç şaşmaz."], ["SEN", "Kardeşimi arıyorum. Adı Atlas."],
				[S, "Buradan geçeni trafodaki Hasan Usta bilir. Ama arada koca sürü bekliyor."], [S, "Her mahallenin bir ışık panosu var. Jeneratör aynı anda iki mahalleyi kaldırır, o da bir dakika. Sonra sigorta atar."],
				[S, "Anahtar sende dursun. Garaj’ı yak, sürü oraya kaysın. Sen karanlıktan Taş Han’a geç."]], func() -> void:
					o.tod = maxf(o.tod, 0.79) if o.tod > 0.06 else 0.79
					_ilerle(1, "Karanlık bastı", "Garaj’ın ışık panosunu bul."))
			return true
		"u1":
			if b() < 2:
				_konus([[n.ad, "Ses çıkarma. Panoların anahtarı girişte, Salih’te."]] if b() == 0 else [[n.ad, "Çabuk ol, sürü daha yolda. Garaj’ın ışığını yak."]])
				return true
			if b() == 2:
				_konus([[n.ad, "Işığı sen mi yaktın? Aylar sonra ilk defa pencereye çıktık."], [n.ad, "Ama üç kişi eksik. Şerife Nine, torunu Efe, Bakkal Rıza. Çayın karşısında, eski camide kaldılar."],
					[n.ad, "Köprüleri sürü tutuyor. Nine koşamaz. Onları karanlıktan yürütmen lazım."]], func() -> void:
						o.xp_ekle(120)
						_ilerle(3, "Camideki üç kişi", "Sürüyü ışıkla köprüden çek, camiye git."))
				return true
			if b() in [3, 4]:
				_konus([[n.ad, "Camide hâlâ ses yok mu? Işığı uzak bir mahallede yak, köprü boşalsın."]])
				return true
			if b() in [5, 6, 7]:
				_konus([[n.ad, "Eczane Lojmanlar’da. İlacı bana değil, trafodaki Hasan Usta’ya götür."]])
				return true
		"u2":
			if int(o._bayrak.get("mot", 0)) == 1 and not o._bayrak.has("motS"):
				var kac := int(o._bayrak.get("motN", 0))
				_konus([[H, "Motorum nerede?"], ["SEN", "Derede."], [H, "Kenarında mı?"], ["SEN", "Dibinde."], [H, "Kırk yıl çizdirmedim ben onu."],
					["SEN", ("Yolda %d zombi devirdi." % kac) if kac > 0 else "Beni karşıya geçirdi ama."], [H, "Öyleyse iyi gitmiş. Kamyoneti çizersen bu sefer sahiden küserim."]], func() -> void:
						o._bayrak["motS"] = 1
						o.xp_ekle(60))
				return true
			if b() < 8:
				_konus([[H, "Sen o sürünün içinden mi geldin? Deliymişsin."], [H, "Önce handakilere bak. Gülay ne yapacağını bilir."]])
				return true
			if b() == 8:
				_konus([[H, "O sürünün içinden mi geldin? Kablo yalan söylemez ama sen deliymişsin."], ["SEN", "Gülay ilaç yolladı. Dizin için."], [H, "Sağ olsun. Işıkları buradan izledim, jeneratörü iyi kullandın."],
					[H, "Ama jeneratör ölüyor. Kasabayı kurtaracaksak trafoyu ayağa kaldırmamız lazım."]], func() -> void:
						o.xp_ekle(200)
						_ilerle(9, "Trafoyu ayağa kaldır", "Hasan Usta’nın istediklerini getir."))
				return true
			if b() == 9 and int(o.gorev.get("korkuteli:u2.3", 0)) == 2:
				_konus([[H, "Trafo sağlam. Ama bütün kasabayı yakarsam bütün sürü buraya gelir."], ["SEN", "Tersini yapalım. Her yeri karart, tek bir yer yansın."], [H, "Elma Hali. Üç yanı kepenk. Sürü içeri dolunca indirirsin."],
					[H, "Ana şalter kapının yanında. İndir, hale koş. Gerisi sana kalmış."]], func() -> void:
						o.tod = 0.8
						_ilerle(10, "Son gece", "Trafonun ana şalterini indir."))
				return true
			if b() in [10, 11, 12]:
				_konus([[H, "Şalter orada. Hal güneyde, elma bahçelerinin yanında. Kasaba sana bakıyor."]])
				return true
	return false


## Hasan’ın kaydı dinlendi: kroki
func _kroki() -> void:
	o._bayrak["kas"] = 14
	_konus([["HASAN USTA", "Bunu da al. Hapishanenin hattını gençliğimde ben çektim."], ["HASAN USTA", "Işıldakların hepsi tek koldan beslenir. Yeri bu krokide yazıyor."], ["SEN", "Hapishaneye gideceğimi nereden biliyorsun?"], ["HASAN USTA", "Kardeşin de böyle sormuştu."], ["HASAN USTA", "Kamyonetine bir bidon benzin koy. Yol uzun."]], func() -> void:
		if int(o.envanter.get("kroki", 0)) == 0 and o.ver("kroki", 1) < 1:
			o.yere_birak("kroki", 1)
		if o.ver("benzin", 1) < 1:   # yolda yakıtsız kalmasın
			o.yere_birak("benzin", 1)
		o.hud.duyur("Elektrik krokisi alındı", "Hapishanede işine yarayacak. + 1 Benzin", 3.6)
		o.kaydet())


func _cami() -> void:
	Ses.cal("door", 0.8)
	var L := [["ŞERİFE NİNE", "Kim o? İnsan mısın?"], ["SEN", "Gülay yolladı. Hana gidiyoruz."], ["BAKKAL RIZA", "Bu sürünün içinden mi?"], ["SEN", "Hayır. Karanlıktan. Ben neredeysem orada durun, sakın ses çıkarmayın."], ["EFE", "Nine, elimi tut."]]
	for i in KISI.size():
		var q: Array = KISI[i]
		_grup.append(_kisi(q, _yer("ksCami") + Vector2(-0.8 + i * 0.8, 1.9)))
	_konus(L, func() -> void:
		_ilerle(4, "Karanlıktan yürüyün", "Üçünü Taş Han’a getir. Sürüye yaklaşma."))


func _kisi(q: Array, p: Vector2) -> Dictionary:
	var k: Node3D = KARAKTER.new()
	o.add_child(k)
	if q[0] == "serife":
		k.tint = Color(0.86, 0.84, 1.02)
	k.kur(q[2], q[3], false, true)
	var gl := MeshInstance3D.new()
	gl.mesh = Modeller._meshler_ham.get("shadow")
	gl.material_override = o._golge_mat(0.35)
	o.add_child(gl)
	if q[0] == "efe":
		k.scale = Vector3.ONE * 0.62
		gl.scale = Vector3.ONE * 0.62
	k.position = Vector3(p.x, 0, p.y)
	gl.position = k.position
	var yz := (str(q[3]) if str(q[3]).begins_with("npc_") else KARAKTER.meslek_dosya(q[3])) + ("_k" if q[2] == "f" else "_e")
	return {"id": q[0], "ad": q[1], "x": p.x, "z": p.y, "yaw": 0.0, "node": k, "golge": gl, "yuz": yz}


## dıyalog portresi (diyalog.gd)
func yuz(ad: String) -> String:
	for q in KISI:
		if q[1] == ad:
			return (str(q[3]) if str(q[3]).begins_with("npc_") else KARAKTER.meslek_dosya(q[3])) + ("_k" if q[2] == "f" else "_e")
	return ""


func _kisi_koy(q: Array) -> void:
	var d := _kisi(q, Vector2(q[4], q[5]))
	d.merge({"yaw": q[6], "ln": [], "kamp": true, "gorlar": [], "soz": SOZ[q[0]]}, true)
	d.node.yaw = q[6]
	d.node.poz()
	o.npc_yon.liste.append(d)


func _grup_sil() -> void:
	for q in _grup:
		q.node.queue_free()
		q.golge.queue_free()
	_grup.clear()


func _grup_kare(dt: float) -> void:
	_uyar -= dt
	var once := Vector2(o.px, o.pz)
	for q in _grup:
		var d := once - Vector2(q.x, q.z)
		var k: Node3D = q.node
		k.move = 0.0
		if d.length() > 1.5:
			var uz := Vector2(o.px - q.x, o.pz - q.z).length()
			var y := d.normalized()
			if uz > 4.0:
				o.zombi_yon._yol_iste = true
				var y2: Vector2 = o.zombi_yon.yol(q.x, q.z)
				if y2 != Vector2.ZERO:
					y = y2
			var h: Vector2 = y * (4.6 if uz > 8.0 else (3.5 if uz > 4.0 else 2.6)) * dt
			var g := false
			if o.bos_mu(q.x + h.x, q.z, 0.18):
				q.x += h.x
				g = true
			if o.bos_mu(q.x, q.z + h.y, 0.18):
				q.z += h.y
				g = true
			if not g or uz > 26.0:   # takılan yanına gelir
				q["tak"] = float(q.get("tak", 0.0)) + dt
				if q.tak > 2.5 or uz > 26.0:
					q.tak = 0.0
					q.x = o.px
					q.z = o.pz
			k.walk += dt * 10.0
			k.move = 1.0
			k.yaw = lerp_angle(k.yaw, atan2(y.x, y.y), 1.0 - exp(-dt * 9.0))
		k.position = Vector3(q.x, 0, q.z)
		q.golge.position = k.position
		k.poz()
		once = Vector2(q.x, q.z)
		if _uyar <= 0.0:
			for z in o.zombi_yon.liste:
				if not z.has("insan") and Vector2(z.x - q.x, z.z - q.z).length() < 2.6:
					_uyar = 9.0
					Ses.zombi_fark()
					o.ipucu("%s korkup bağırdı! Sürü duydu." % str(q.ad).capitalize())
					for z2 in o.zombi_yon.liste:
						if not z2.has("insan") and Vector2(z2.x - q.x, z2.z - q.z).length() < 11.0:
							z2.ch = true
					break
	if Vector2(o.px, o.pz).distance_to(_v("han")) < 5.0 and _grup.all(func(q): return Vector2(q.x, q.z).distance_to(_v("han")) < 9.0):
		_vardi()


func _vardi() -> void:
	o.xp_ekle(260)
	_grup_sil()
	for q in KISI:
		_kisi_koy(q)
	o._bayrak["kas"] = 5
	_konus([["ŞERİFE NİNE", "Dizlerim titriyor ama gözüm açık. Geldik mi?"], ["EFE", "Yolda on dört tane saydım. Hiçbiri bizi görmedi."], ["GÜLAY", "Geldiniz. Geldiniz ya."],
		["GÜLAY", "Bir şey daha isteyeceğim. Hasan Usta trafoda yalnız, dizi iltihaplı. İlaç benim eczanede, Lojmanlar’da."]], func() -> void: _ilerle(5, "Lojmanlar’daki eczane", "İlaçları al, trafoya götür."))


func _pusu() -> void:
	_ilerle(6, "Işığı açtılar!", "Lojmanlar’ın panosunu kapat.")
	_zorla = true
	for m in 4:   # öbür panoların kolunu indirdiler
		_kalan[m] = 0.0
	_yak(4, 999.0)
	_konus([["KARA BAYRAK", "Işığı verin! Misafirimiz var, sürü karşılasın."], ["SEN", "Lojmanlar yandı. Bütün sürüyü üstüme çekiyorlar. Panoyu kapatmalıyım!"]])


func _ilac() -> void:
	Ses.cal("sandik", 0.9)
	o.xp_ekle(100)
	_konus([["SEN", "Antibiyotik, sargı, ağrı kesici. Gülay hepsini etiketlemiş."], ["SEN", "Trafo kuzeyde. Önünü yine sürü tutmuş olmalı."]], func() -> void: _ilerle(8, "Trafoya ulaş", "Yolu ışıkla boşalt, Hasan Usta’yı bul."))


func _ana_salter() -> void:
	Ses.cal("agirKapi", 0.8)
	for m in 5:
		_kalan[m] = 0.0
	o.sarsinti = 0.06
	_ilerle(11, "Kasaba karardı", "Elma Hali’ne git, tek ışığı orada yak.")
	_isiklari_yaz()


func _hal_yak() -> void:
	Ses.cal("bmetal", 1.0)
	_hal = true
	var L: Array = []
	for p in [[73.2, 146.0], [76.0, 146.6], [78.8, 146.0]]:
		L.append({"x": p[0], "z": p[1], "m": 4, "i": 1, "mh": 9, "uc": Vector3(p[0], 2.4, p[1]), "t": Transform3D(Basis.IDENTITY, Vector3(p[0], 0, p[1]))})
	o.lamba_yon.liste.append_array(L)
	_ilerle(12, "Hal yandı", "Uzaklaş, çömel ve bekle. Sürü içeri dolsun.")
	_isiklari_yaz()


func _icerde() -> int:
	return suru().filter(func(q): return HAL_IC.has_point(Vector2(q.x, q.z))).size()


func _gerek() -> int:
	return maxi(3, ceili(suru().size() * 0.7))


func _kapat() -> void:
	_sahne = true
	_kepenk.visible = true
	Ses.cal("agirKapi", 1.0)
	o.sarsinti = 0.12
	for q in suru():   # içeridekiler kapandı, dışarıda kalan kaçar
		q.node.queue_free()
		q.golge.queue_free()
		o.zombi_yon.liste.erase(q)
	o.get_tree().paused = true
	o.npc_yon.dlg.soyle("SEN", "İçerideler. Kepenkler dayanıyor. Bu karar benim.", [
		["Kilitli kalsınlar", _son.bind(1)],
		["Hali yak", _son.bind(2)]], func() -> void: pass)


func _son(k: int) -> void:
	o.get_tree().paused = false
	o._bayrak["kasSon"] = k
	o._bayrak["kas"] = 13
	_hal = false
	o.lamba_yon.liste = o.lamba_yon.liste.filter(func(l): return l.get("mh", -1) != 9)
	o.kilit = true
	o.kam_hedef = _yer("ksHal") + Vector2(0, -1.0)
	if k == 2:
		_yangin(true)
	for i in 4:
		Ses.cal("yaniyor" if k == 2 else "bmetal", 0.9)
		Ses.zombi_ses("g", 0.7, 0.9)
		o.sarsinti = 0.05
		await get_tree().create_timer(1.1, false).timeout
	o.xp_ekle(600)
	o.tod = 0.03
	_bitti_goster()
	_isiklari_yaz()
	await get_tree().create_timer(1.2, false).timeout
	o.kam_hedef = Vector2.INF
	o.kilit = false
	_sahne = false
	o.kaydet()
	Ses.cal("gorevTamam", 0.9)
	o.hud.duyur("Korkuteli kurtuldu", "Bütün mahallelerin ışığı yandı. Hasan Usta’yla konuş.", 4.6)


func _bitti_goster() -> void:
	_kepenk.visible = true
	if int(o._bayrak.get("kasSon", 1)) == 2:
		_yangin(false)


## Yanan hal: önce alev, sonra kararmış iskelet ve tüten duman
func _yangin(yeni: bool) -> void:
	for a in get_tree().get_nodes_in_group("kasYangin"):
		a.queue_free()
	var c := _yer("ksHal")
	for ad in ["ksKepenk", "ksHal"]:
		for m in o.get_children():
			if m is MeshInstance3D and m.position.distance_to(Vector3(c.x, 0, c.y)) < 0.05 and m.mesh != null and not m.is_in_group("kasL"):
				Modeller.boya(m, false, Color(0.30, 0.26, 0.24))
	for p in ([[-4.4, 0.6], [-2.2, -2.0], [0.2, 0.7], [2.4, -1.6], [4.4, 0.5], [0.0, -4.0]] if yeni else [[-3.4, 0.7], [3.0, 0.6]]):
		var a: Node3D = preload("res://kodlar/ates.gd").new()
		a.olcek = 2.4 if yeni else 0.8
		a.position = Vector3(c.x + p[0], 0.2 if p[1] > 0.0 else 3.0, c.y + p[1])
		a.scale = Vector3.ONE * (2.4 if yeni else 0.8)
		a.add_to_group("kasYangin")
		o.add_child(a)


func gorev() -> Dictionary:
	var p := func(v: Vector2) -> Array: return [v.x, v.y]
	var npc := func(id: String) -> Array:
		for n in o.npc_yon.liste:
			if n.id == id:
				return [n.x, n.z]
		return [o.px, o.pz]
	var pano := func(m: int) -> Array: return [o.veri.pano[MAH[m]][0], o.veri.pano[MAH[m]][1] + 0.3]
	match b():
		0: return {"t": "Korkuteli: girişteki nöbetçi", "h": "Barikatın arkasında biri var. Salih’le konuş.", "p": npc.call("u0")}
		1: return {"t": "Garaj’ın ışığını yak", "h": "Sürü Çarşı yolunu tutuyor. Garaj’daki ışık panosunu bul, sürüyü oraya çek.", "p": pano.call(1)}
		2: return {"t": "Taş Han’a geç", "h": "Sürü ışığa gidiyor. Karanlık taraftan Çarşı’ya, Taş Han’a git.", "p": npc.call("u1")}
		3: return {"t": "Camideki üç kişi", "h": "Köprüleri sürü tutuyor. Uzak bir mahalleyi yak, köprü boşalınca camiye geç.", "p": p.call(_yer("ksCami") + Vector2(0, 1.6))}
		4: return {"t": "Üçünü Taş Han’a getir", "h": "Nine koşamaz. Işıkla sürüyü çek, karanlıktan yürüyün.", "p": p.call(_v("han"))}
		5: return {"t": "Lojmanlar’daki eczane", "h": "Hasan Usta’nın ilacı eczanede. Çayı geç, Lojmanlar’a git.", "p": p.call(_yer("yb_eczane") + Vector2(0, 1.2))}
		6: return {"t": "Panoyu kapat", "h": "Kara Bayrak ışığı açtı, sürü üstüne geliyor. Lojmanlar’ın panosunu kapat.", "p": pano.call(4)}
		7: return {"t": "İlaçları al", "h": "Eczanenin önündeki koliyi al.", "p": p.call(_yer("yb_eczane") + Vector2(3.4, 0.9))}
		8: return {"t": "Trafoya ulaş", "h": "Trafonun yolunu sürü tutuyor. Işıkla boşalt, Hasan Usta’yı bul.", "p": npc.call("u2")}
		9:
			if int(o.gorev.get("korkuteli:u2.3", 0)) == 2:
				return {"t": "Son gecenin planı", "h": "Trafo çalıştı. Hasan Usta’yla konuş.", "p": npc.call("u2")}
			return {"t": "Trafoyu ayağa kaldır", "h": "Hasan Usta sigorta, yakıt ve kablo istiyor. Bakır arabalardan, yakıt tırlardan çıkar.", "p": npc.call("u2")}
		10: return {"t": "Son gece: karart", "h": "Trafonun ana şalterini indir. Kasabada tek ışık kalmasın.", "p": p.call(_yer("ksTrafo") + Vector2(3.0, 1.0))}
		11: return {"t": "Son gece: Elma Hali", "h": "Karanlıkta hale ulaş, panosunu aç. Sürü sokaklarda dolaşıyor.", "p": p.call(_yer("halPano"))}
		12: return {"t": "Sürü hale dolsun (%d/%d)" % [mini(_icerde(), _gerek()), _gerek()], "h": "Uzakta çömel, seni görmesinler. Yeterince dolunca kepenkleri indir.", "p": p.call(_yer("halPano"))}
		13: return {"t": "Atlas’ın kaydı", "h": "Kasaba aydınlandı. Hasan Usta trafoda seni bekliyor.", "p": npc.call("u2")}
	return {}


func _process(dt: float) -> void:
	if o == null or o.npc_yon == null or o.lamba_yon == null or get_tree().paused:
		return
	if not _hazir:
		_hazir = true
		_kepenk.visible = false
		_basla()
	_t += dt
	if o.olu:   # yürürken ölürsen üçü camiye döner; hal sahnesi baştan
		if not _oldu:
			_oldu = true
			if b() == 4:
				_grup_sil()
				o._bayrak["kas"] = 3
			elif b() == 12:
				_hal = false
				o.lamba_yon.liste = o.lamba_yon.liste.filter(func(l): return l.get("mh", -1) != 9)
				o._bayrak["kas"] = 11
				_isiklari_yaz()
			elif b() == 6:
				_zorla = false
				_kalan[4] = 0.0
				o._bayrak["kas"] = 5
				_isiklari_yaz()
		return
	_oldu = false
	_bar.queue_redraw()
	for q in o.ix_liste:   # yazısı olmayan iş, yanındakini örtmesin
		if str(q.id).begins_with("kas_"):
			if not q.has("r0"):
				q["r0"] = q.r
			q["r"] = q.r0 if str(q.lab.call()) != "" else 0.0
	if b() >= 1 and b() <= 8 or b() >= 10 and b() <= 12:   # ışık işi bitene kadar gece sürer
		if o.tod > 0.9:
			o.tod = 0.9
		elif o.tod < 0.76 and not _sahne:
			o.tod = 0.78
	for m in 5:
		_bek[m] = maxf(0.0, _bek[m] - dt)
		if _kalan[m] > 0.0 and not (_zorla and m == 4):
			_kalan[m] -= dt
			if _kalan[m] < 6.0 and int(_kalan[m] * 2.0) != int((_kalan[m] + dt) * 2.0):
				Ses.cal("cizir", 0.35)
			if _kalan[m] <= 0.0:
				_sondur(m, true)
	if b() >= 13:
		_tik -= dt
		if int(o._bayrak.get("kasSon", 1)) == 1 and _tik <= 0.0 and Vector2(o.px, o.pz).distance_to(_yer("ksHal")) < 15.0:   # içeriden vuruyorlar
			_tik = randf_range(2.5, 6.0)
			Ses.cal("bmetal", 0.45, 0.8)
			Ses.zombi_ses("g", 0.3, 0.9)
		if b() == 13 and int(o.gorev.get("korkuteli:u2.4", 0)) == 2 and not _sahne:
			_kroki()
	if o.ic or _sahne:
		return
	if b() == 4:
		_grup_kare(dt)
	elif b() == 5 and Vector2(o.px, o.pz).distance_to(_yer("yb_eczane")) < 15.0:
		_pusu()


func _bar_ciz() -> void:
	if o == null or o.ic or _sahne:
		return
	var L: Array = []
	for m in yanan():
		L.append([MAH[m].to_upper().replace("i", "İ") + (" YANIYOR" if _zorla and m == 4 else ""), 1.0 if _zorla and m == 4 else _kalan[m] / SURE, Color("#ffc24a") if _kalan[m] > 12.0 else Color("#e0583a")])
	if b() == 12:
		L.append(["HALDEKİ SÜRÜ", clampf(float(_icerde()) / _gerek(), 0.0, 1.0), Color("#8fe06a") if _icerde() >= _gerek() else Color("#ffc24a")])
	var f: Font = o.hud.yazi_tipi(800)
	var x := roundf(_bar.size.x / 2.0) - 70.0
	var y := _bar.size.y - 172.0
	for q in L:
		_bar.draw_string_outline(f, Vector2(x + 1, y - 3), tr(q[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color("#1d120a"))
		_bar.draw_string(f, Vector2(x + 1, y - 3), tr(q[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ffe9b0"))
		_bar.draw_rect(Rect2(x, y, 116, 10), Color("#1d120a"))
		_bar.draw_rect(Rect2(x + 2, y + 2, 112, 6), Color("#4a3220"))
		_bar.draw_rect(Rect2(x + 2, y + 2, roundf(112.0 * clampf(q[1], 0.0, 1.0)), 6), q[2])
		y -= 28.0
