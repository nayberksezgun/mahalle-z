extends Node
## Kamptan köprüye giden görevler (yalnız Sessiz Vadi) ve köprü yapılırken her bölümün nöbeti.
## _bayrak.kg: 0 yok, 1 emaneti al, 2 Mehmet'e dön, 3 köprüdeki üçler, 4 Talha köprüye geldi, 5 dürbünle bak, 6 Talha'ya anlat, (7 eski kayıt: 6 ile aynı), 8 köprünün ağzını tut, 9 Talha'yla konuş, 10 bitti
## 4'ten sonra Talha köprünün başında durur, kampa gidip gelmek gerekmez
## kgU: köprüdeki üçlerden indirilenler (bit) · knD: nöbeti bitmiş bölüm sayısı · knK: kıyıda bulunan kalas bağı (bit)

const EMANET_YER := Vector2(35.5, 121.5)
## meslek -> [kişi, kişi (-i hâli), alet, aletin adı (-i hâli), tanıma cümlesi, niye gitti, yanındakiler, açılan]
const EMANET := {
	"itf": ["HALİL", "Halil’i", "yanginBalta", "Baltasını", "Baltayı tutuşundan belli, itfaiyecisin sen. Bizde de bir itfaiyeci vardı, Halil.", "odun kesmeye", {"su": 2, "bandaj": 1}, "Yangın Baltası"],
	"dok": ["FERİDE", "Feride’yi", "nester", "Neşterini", "Yağız’ın bacağını öyle bir sarmışsın ki, belli, doktorsun sen. Bizde de bir doktor vardı, Feride Hanım.", "ilaç aramaya", {"ilkYardim": 2, "bandaj": 3}, "İlk Yardım Çantası tarifi"],
	"ins": ["RIZA", "Rıza’yı", "cekic", "Çekicini", "Barakanın duvarını anlattılar, ustasın sen. Bizde de bir kalfa vardı, Rıza.", "kazık kesmeye", {"civi": 15, "kalas": 6, "demir": 2}, "Güçlendirilmiş Barikat"],
	"ask": ["TUNCAY", "Tuncay’ı", "sungu", "Süngülü tüfeğini", "Duruşundan belli, askersin sen. Bizde de bir onbaşı vardı, Tuncay.", "devriyeye", {"mermi": 12, "bandaj": 1}, "Asker mesleği"],
	"cif": ["VELİ", "Veli’yi", "tirpan", "Tırpanını", "Toprağa bakışından belli, çiftçisin sen. Bizde de bir çiftçi vardı, Veli.", "ot biçmeye", {"tohum": 8, "sebze": 2}, "Tohum Ayıklama tarifi"],
	"isz": ["MEMO", "Memo’yu", "levye", "Levyesini", "Hurdaya bakışından belli, elinden her iş gelir senin. Bizde de öyle biri vardı, Memo.", "hurda toplamaya", {"sesBomba": 3, "konserve": 2}, "Dikkat Dağıtıcı tarifi"],
}
const UCLER := [["SELİM", "m", "itf", "Selim’in künyesi"], ["DURSUN", "m", "ins", "Dursun’un künyesi"], ["NAZLI", "f", "cif", "Nazlı’nın künyesi"]]
const NOBET := [
	["Karşıdan gelenler", "Çekiç sesi karşıdakileri topladı, kalabalıklar. Barikata dayananları bu yandan vur, usta rahat çalışsın."],
	["Suya kaçan kalaslar", "Halat koptu, üç bağ kalas akıntıya gitti. Nehir boyunca aşağı yürü, kıyıya vurmuştur. Hazırlıklı git, her bağı aldığında zombiler üstüne gelir."],
	["Son çivi", "Ses iki yakayı da uyandırdı. Önce arkadan gelenleri durdur, sonra köprünün ağzını tut. İçlerinde iri olanlar var."],
]
const KARSI := 12       # 1. nöbet: karşı barikattakiler
const ARKA := 8         # 3. nöbet: önce arkadan, sonra karşıdan
const SON := 12

var o: Node3D
var _hdf: Dictionary = {}       # emaneti taşıyan zombi
var _uc: Array = []             # köprüdeki üçler
var _karsi: Array = []          # karşı barikattaki ya da arkadan gelen zombiler
var _dal := {}                  # {top, dogan, olen, t, arka, bitti}
var _asama0 := -1
var _nobet_ac := -1             # duyurusu yapılan nöbet
var _cek_t := 0.0
var _remzi: Dictionary = {}
var _remzi0 := Vector3.INF
var film: CanvasLayer


func kur(oyun: Node3D) -> void:
	o = oyun


func _kg() -> int:
	return int(o._bayrak.get("kg", 0))


func _gec(s: int, t := "", h := "") -> void:
	o._bayrak["kg"] = s
	if t != "":
		o.hud.duyur(t, h, 5.0)
	o.dg_goster()
	o.kaydet()


func _e() -> Array:
	return EMANET.get(Oturum.meslek_id(), EMANET.isz)


## Görev zinciri açık mı (eski kayıtta köprü bilgisi alınmışsa yalnız emanet kalır)
func acik() -> bool:
	if o.bolge != "sessiz_vadi" or int(o._bayrak.get("cem", 0)) != 1 or not o.nehir_yon.var_mi:
		return false
	if o._bayrak.has("brgInfo") or o._bayrak.has("brg"):
		return not o._bayrak.has("jqDone") and _kg() in [1, 2]
	return _kg() < 10


func gorev() -> Dictionary:
	var e := _e()
	match _kg():
		0: return {"t": "Mehmet Amca’yla konuş", "h": "Seni bir işe yollayacak. Kampta."}
		1: return {"t": "%s bul" % e[1], "h": "Kampın batısındaki ağaçlıkta görülmüş, haritada sarı işaretli. %s al." % e[3]}
		2: return {"t": "Mehmet Amca’ya dön", "h": "Emaneti aldın. Kampta seni bekliyor."}
		3: return {"t": "Köprüdeki üçler (%d/3)" % _say_bit("kgU"), "h": "Selim, Dursun ve Nazlı kırık köprünün başında dolanıyor. İndir, künyelerini al."}
		4: return {"t": "Usta Talha ile konuş", "h": "Köprünün başına geldi, seni bekliyor."}
		5: return {"t": "Karşı kıyıya bak", "h": "Kırık köprünün başında BAK düğmesine bas."}
		6, 7: return {"t": "Usta Talha’ya anlat", "h": "Karşıda gördüklerini anlat. Köprünün başında bekliyor."}
		8: return {"t": "Köprünün ağzını tut (%d/8)" % int(_dal.get("olen", 0)), "h": "Kırık köprünün başına git. Karşı barikata dayanan zombileri bu yandan vur."}
		9: return {"t": "Usta Talha ile konuş", "h": "Kimse geçemedi. Şimdi sözünü tutsun. Köprünün başında."}
	return {}


func hedef() -> Vector2:
	match _kg():
		0, 2: return _yer("cemal")
		1: return EMANET_YER
		3, 5, 8: return o.nehir_yon.nokta(-8.6)
		4, 6, 7, 9: return _talha_yer()
	return Vector2.INF


## Talha'nın köprü başındaki yeri
func _talha_yer() -> Vector2:
	return o.nehir_yon.nokta(-(float(o.nehir_yon.B.Lh) + 1.3), 2.4)


## Köprü işi sürerken Talha kamptan ayrılıp köprünün başında durur
func _talha_burada() -> bool:
	return (acik() and _kg() >= 4 and not o._bayrak.has("brg")) or (o._bayrak.has("brgInfo") and not o._bayrak.has("brg"))


func _yer(id: String) -> Vector2:
	for n in o.npc_yon.liste:
		if n.id == id:
			return Vector2(n.x, n.z)
	return Vector2.INF


func _say_bit(k: String) -> int:
	var b := int(o._bayrak.get(k, 0))
	return (b & 1) + (b >> 1 & 1) + (b >> 2 & 1)


# ------------------------------------------------------------ konuşmalar
func cemal(ad: String, dlg, bitir: Callable) -> bool:
	var e := _e()
	var pn: String = str(Oturum.ad).to_upper()
	match _kg():
		0:
			if o._bayrak.has("jqDone"):   # eski kayıt: aletini zaten bulmuş
				if o._bayrak.has("brgInfo"):
					return false
				_uclere_yolla(ad, dlg, bitir, [])
				return true
			dlg.dizi([[ad, e[4]], [ad, "Geçen hafta %s çıktı, dönmedi. Ali dün onu kampın batısındaki ağaçlıkta görmüş. Yürüyormuş ama artık o değilmiş." % e[5]], [ad, "Huzura kavuştur onu evladım. %s da al, elinden hiç düşürmezdi. Paslanıp gitmesin, sende dursun." % e[3]]], func() -> void:
				_gec(1, "Görev: %s bul" % e[1], "Kampın batısındaki ağaçlıkta. Haritada sarı işaretli.")
				bitir.call())
			return true
		1:
			dlg.soyle(ad, "%s ağaçlıkta görmüşler, kampın batısında. Dikkat et, güçlü kuvvetliydi." % e[1], [], bitir)
			return true
		2:
			_uclere_yolla(ad, dlg, bitir, [[ad, "Demek buldun onu. Hiç değilse huzura kavuştu."], [ad, "Alet işini bilen birinin elinde olsun yeter. Artık senin."]])
			return true
		3:
			dlg.soyle(ad, "Selim, Dursun, Nazlı. Köprünün başındalar. Künyelerini getir, buraya gömelim.", [], bitir)
			return true
		4, 5, 6, 7, 8, 9:
			dlg.soyle(ad, "Selim, Dursun, Nazlı… Üçü de huzura kavuştu, sağ ol evladım. Künyelerini Talha getirir, buraya gömeriz. O köprünün başında, seni bekliyor.", [], bitir)
			return true
	return false


func _uclere_yolla(ad: String, dlg, bitir: Callable, once: Array) -> void:
	dlg.dizi(once + [[ad, "Köprünün başında üç kişimiz kaldı: Selim, Dursun, Nazlı. Yolu tutarken ısırıldılar, hâlâ orada dolanıyorlar."], [ad, "Onları öyle bırakamam. İndir, künyelerini getir. Sana karşıya nasıl geçeceğini anlatayım."]], func() -> void:
		if o._bayrak.has("brgInfo"):
			_gec(10)
		else:
			_gec(3, "Görev: Köprüdeki üçler", "Kırık köprünün başında, haritada işaretli. Üç künyeyi topla.")
		bitir.call())


func hatice(ad: String, dlg, bitir: Callable) -> bool:
	if not _kg() in range(4, 10) or o._bayrak.has("brgInfo"):
		return false
	dlg.soyle(ad, "Talha’ya ben izin verdim. Kocam ilaç aramaya o köprüden geçmişti, kestiğimizde karşıdaydı… Yapın evladım. Ama sürü bu yakaya geçmeyecek.", [], bitir)
	return true


## Talha'nın zincirdeki konuşmaları; true: karşılandı. bilgi: malzeme listesini anlatan eski konuşma
func remzi(ad: String, dlg, bitir: Callable, bilgi: Callable) -> bool:
	if o._bayrak.has("brgInfo"):
		return false
	var pn: String = str(Oturum.ad).to_upper()
	var s := _kg()
	var mermi_ver := func() -> void:
		o.ver("mermi", 10, o.px, o.pz)
		o.ver("zipkin", 6, o.px, o.pz)
		if not ["tabanca", "zipkinAtici", "arbalet2", "arbalet3", "sapan"].any(func(k): return o._alet_var(k)):
			o.aletler.append({"id": "zipkinAtici", "dur": float(o.ALETLER["zipkinAtici"].max)})
		_gec(8, "Görev: Köprünün ağzını tut", "Karşı barikattaki 8 zombiyi bu yandan vur.")
		bitir.call()
	if s < 4:
		dlg.soyle(ad, "Köprü mü? O defteri kapattım ben. Cansel izin vermeden de açmam.", [], bitir)
	elif s == 4:
		dlg.dizi([[ad, "Silah sesini duydum, geldim. Selim, Dursun, Nazlı… Sen indirdin demek. Künyelerini ver, Mehmet’e ben götürürüm."],
			[ad, "Bu köprüyü kırk yıl önce ben yaptım. Geçen ay da ben kestim. Sürü geliyordu; bu üçü, ben kesene kadar yolu tuttu."],
			[pn, "Peki yeniden yapar mısın?"], [ad, "Cansel izin verdi. Ama önce karşıda ne var, bileyim. Al şu dürbünü, buradan bak, gördüğünü bana anlat."]], func() -> void:
			_gec(5, "Görev: Karşı kıyıya bak", "Dürbün sende. Köprünün başında BAK düğmesine bas.")
			bitir.call())
	elif s == 5:
		dlg.soyle(ad, "Dürbünle karşıya bak. Yalnız kıyıya fazla yaklaşma, akıntı götürür.", [], bitir)
	elif s == 6 or s == 7:
		dlg.dizi([[pn, "Karşıda kalabalık var ama barikatı geçemiyorlar. Belediyenin çatısında da bir ışık yanıp sönüyor."],
			[ad, "Işık mı yanıyor? Demek telsiz hâlâ çalışıyor. Atlas’ın sesi oradan geliyor."],
			[ad, "Yaparım. Ama ben çakarken karşıdakiler geçerse günahı boynuma."], [pn, "Geçemezler. Köprünün ağzını ben tutarım."],
			[ad, "Lafla olmaz. Şimdi barikata yüklenecekler, bu yandan vur. Hepsini durdurursan başlarım."], [ad, "Al, bunlar sende kalsın. Yakına gitmene gerek yok, uzaktan vur."]], mermi_ver)
	elif s == 8:
		dlg.soyle(ad, "Önce karşıdakileri durdur. Sonra konuşuruz.", [], bitir)
	else:
		dlg.dizi([[ad, "Gözümle gördüm. Bir tanesi bile geçemedi."], [ad, "Peki. Ben keser ölçerim, malzemeyi sen getirirsin. Ben çakarken de köprünün ağzını tutarsın."]], func() -> void:
			o._bayrak["kg"] = 10
			bilgi.call())
	return true


# ------------------------------------------------------------ kare
func kare(dt: float) -> void:
	if o.bolge != "sessiz_vadi" or o.olu or o.ic or not o.nehir_yon.var_mi or o.get_tree().paused:
		return
	if acik():
		match _kg():
			1: _emanet_kare()
			3: _ucler_kare()
			8: _dalga_kare(dt, 8, false)
	_kopru_kare(dt)


func _zombi(x: float, z: float, hp: float, cins: String, meslek: String, tur := "normal") -> Dictionary:
	for i in 40:
		var a := i * 0.9
		var p := Vector2(x + cos(a) * i * 0.1, z + sin(a) * i * 0.1)
		if o.bos_mu(p.x, p.y, 0.3) and not o.suda_mi(p.x, p.y):
			var q: Dictionary = o.zombi_yon.yarat(p.x, p.y, hp, cins, meslek, tur)
			q["kal"] = true
			return q
	return {}


func _emanet_kare() -> void:
	var d := EMANET_YER.distance_to(Vector2(o.px, o.pz))
	var e := _e()
	if o.toplananlar.any(func(p): return p.alive and p.has("emanet")):
		return
	if _hdf.is_empty():
		if d < 24.0:
			_hdf = _zombi(EMANET_YER.x, EMANET_YER.y, 9.0, "f" if e[0] == "FERİDE" else "m", Oturum.meslek_id())
			if not _hdf.is_empty():
				_hdf["ad"] = e[0]
				(_hdf.node as Node3D).tool_id = e[2]
		return
	if not _hdf in o.zombi_yon.liste:
		o.yere_birak(e[2], 1, float(_hdf.x), float(_hdf.z))
		var p: Dictionary = o.toplananlar[o.toplananlar.size() - 1]
		p["emanet"] = 1
		p["dur"] = float(o.ALETLER[e[2]].max)
		o.ipucu("%s yere düştü. Al." % str(o.ALETLER[e[2]].n))
		_hdf = {}


## Emanet yerden alındı (oyun.gd)
func emanet_al(p: Dictionary) -> void:
	var e := _e()
	o.aletler.append({"id": e[2], "dur": float(p.dur)})
	o.alet_i = o.aletler.size() - 1
	for k in e[6]:
		o.ver(k, int(e[6][k]), o.px, o.pz)
	o._bayrak["jqDone"] = 1
	o.xp_ekle(40)
	Ses.cal("level", 0.9)
	_gec(2, "%s artık senin" % str(o.ALETLER[e[2]].n), "Açıldı: %s. Mesleğin artık seviye atlıyor (%s)." % [e[7], o.JOBX[Oturum.meslek_id()].xp])


func _ucler_kare() -> void:
	var m: Vector2 = o.nehir_yon.nokta(-9.5)
	if _uc.is_empty():
		if m.distance_to(Vector2(o.px, o.pz)) > 24.0:
			return
		for i in 3:
			if int(o._bayrak.get("kgU", 0)) >> i & 1:
				_uc.append({})
				continue
			var q := _zombi(m.x + [-3.0, 0.4, 3.2][i], m.y + [1.4, 0.2, 2.2][i], 5.0, UCLER[i][1], UCLER[i][2])
			q["ad"] = UCLER[i][0]
			_uc.append(q)
		return
	for i in 3:
		if int(o._bayrak.get("kgU", 0)) >> i & 1 or _uc[i].is_empty() or _uc[i] in o.zombi_yon.liste:
			continue
		o._bayrak["kgU"] = int(o._bayrak.get("kgU", 0)) | (1 << i)
		o.hud.yukselen(_uc[i].x, _uc[i].z, UCLER[i][3], Color("#ffe9b0"), 2.4)
		Ses.cal("pick", 0.8)
		if _say_bit("kgU") == 3:
			o.xp_ekle(60)
			_gec(4, "Üç künye tamam", "Usta Talha köprüye geliyor, onunla konuş.")
		else:
			o.dg_goster()


# ------------------------------------------------------------ köprü ağzındaki zombiler
## top zombi: karşı barikata dayanır (arka=false) ya da bu yakada arkadan gelir (arka=true)
func _dalga_kare(dt: float, top: int, arka: bool, iri := false) -> void:
	var N = o.nehir_yon
	var bas: Vector2 = N.nokta(-8.0)
	if _dal.is_empty():
		_dal = {"top": top, "dogan": 0, "olen": 0, "t": 1.0}
		_karsi.clear()
	for q in _karsi.duplicate():
		if not q in o.zombi_yon.liste:
			_karsi.erase(q)
			_dal.olen += 1
			o.dg_goster()
	if bas.distance_to(Vector2(o.px, o.pz)) > 17.0 or _dal.olen >= top:
		return
	_dal.t -= dt
	if _dal.dogan < top and _karsi.size() < (6 if arka else (8 if top > 8 else 6)) and _dal.t <= 0.0:
		_dal.t = 1.4 if arka else (0.9 if top > 8 else 1.1)
		var q: Dictionary
		if arka:
			var a := PI * 0.5 + randf_range(-1.1, 1.1)
			q = _zombi(bas.x + cos(a) * 13.0, bas.y + sin(a) * 13.0, 3.0, "", "")
			q["ch"] = true
			q["dalgaz"] = true
		else:
			var g: Vector2 = N.nokta(9.5 + randf() * 2.0, randf_range(-0.8, 0.8))
			var tur := "kiran" if iri and _dal.dogan in [int(top / 2.0), top - 1] else ("kosan" if randf() < 0.15 and o.zombi_yon.TUR.has("kosan") else "normal")
			q = _zombi(g.x, g.y, 3.0, "", "", tur)
			var dolu := _karsi.map(func(w): return w.get("yuva", -1))
			var y := 0
			while y in dolu:
				y += 1
			q["yuva"] = y
			q["kop"] = Vector2([0.0, -0.75, 0.75][y % 3], N.bosluk() + 0.85 + int(y / 3) * 0.75)
		if q.has("x"):
			_dal.dogan += 1
			_karsi.append(q)
	if arka:   # bir yere takılıp gelemeyen, yakına alınır
		for q in _karsi:
			q["yas"] = float(q.get("yas", 0.0)) + dt
			if q.yas > 22.0 and Vector2(q.x - o.px, q.z - o.pz).length() > 7.0:
				q["yas"] = 0.0
				for i in 30:
					var a := PI * 0.5 + randf_range(-1.2, 1.2)
					var p := bas + Vector2(cos(a), sin(a)) * randf_range(6.5, 9.0)
					if o.bos_mu(p.x, p.y, 0.4) and not o.suda_mi(p.x, p.y):
						q.x = p.x
						q.z = p.y
						break
	# yuvalar köprü uzadıkça kayar
	if not arka:
		for q in _karsi:
			if q.has("yuva"):
				q["kop"] = N.nokta(N.bosluk() + 0.85 + int(int(q.yuva) / 3) * 0.75, [0.0, -0.75, 0.75][int(q.yuva) % 3])


func _dalga_temizle() -> void:
	for q in _karsi:   # köprü bitince ya da bölüm geçince kalanlar serbest
		q.erase("kop")
	_karsi.clear()
	_dal = {}


# ------------------------------------------------------------ köprü yapılırken: her bölümün nöbeti
## Süren nöbet 0..4, yoksa -1
func _nobet() -> int:
	if o._bayrak.has("brg") or not o.nehir_yon.yapiliyor():
		return -1
	var a: int = o.nehir_yon.asama()
	return a if int(o._bayrak.get("knD", 0)) <= a and a < NOBET.size() else -1


func nobet_gorev() -> Dictionary:
	var n := _nobet()
	if n < 0:
		return {}
	var h: String = NOBET[n][1]
	var t: String = NOBET[n][0]
	if n == 0:
		t += " (%d/%d)" % [int(_dal.get("olen", 0)), KARSI]
	elif n == 2:
		t += " · %s (%d/%d)" % ["karşıdan" if o._bayrak.has("knF") else "arkadan", int(_dal.get("olen", 0)), SON if o._bayrak.has("knF") else ARKA]
	elif n == 1:
		t += " (%d/3)" % _say_bit("knK")
	return {"t": t, "h": h + " Bitince bölüm de tamamlanır."}


func nobet_hedef() -> Vector2:
	if _nobet() == 1:
		for p in o.toplananlar:
			if p.alive and p.has("kn"):
				return Vector2(p.x, p.z)
	return o.nehir_yon.nokta(-8.6)


func _nobet_bitti() -> void:
	var n := _nobet()
	if n < 0:
		return
	o._bayrak["knD"] = n + 1
	o._bayrak.erase("knK")
	_dalga_temizle()
	o.xp_ekle(50)
	o._bayrak["brgB"] = o.nehir_yon.gunsaat() - 1.0   # nöbet tutulunca usta o gün bitirir


func _kopru_kare(dt: float) -> void:
	_remzi_kare(dt)
	var a: int = o.nehir_yon.asama()
	if a != _asama0:   # bölüm kendiliğinden bittiyse nöbet kapanır
		if _asama0 >= 0 and _kg() != 8:
			_dalga_temizle()
			o._bayrak["knD"] = maxi(int(o._bayrak.get("knD", 0)), a)
			for p in o.toplananlar:
				if p.has("kn") and p.alive:
					p.alive = false
					p.mi.visible = false
		_asama0 = a
	if _kg() == 8 and int(_dal.get("olen", 0)) >= 8:
		_dalga_temizle()
		o.xp_ekle(80)
		_gec(9, "Kimse geçemedi", "Usta Talha ile konuş, sözünü tutsun.")
		return
	var n := _nobet()
	if n < 0:
		return
	if _nobet_ac != n:
		_nobet_ac = n
		get_tree().create_timer(4.6, false).timeout.connect(func() -> void:
			if _nobet() == n:
				o.hud.duyur("Köprü nöbeti %d/3: %s" % [n + 1, NOBET[n][0]], NOBET[n][1], 6.0)
				o.dg_goster())
	if n in [0, 2] and int(o._bayrak.get("knM", -1)) < n and Vector2(o.px, o.pz).distance_to(_talha_yer()) < 9.0:      # usta cephane verir
		o._bayrak["knM"] = n
		o.ver("mermi", 12, o.px, o.pz)
		o.ver("zipkin", 8, o.px, o.pz)
		o.ipucu("Usta Talha cephane verdi: 12 mermi, 8 ok.")
	var olen := int(_dal.get("olen", 0))
	match n:
		0:
			_dalga_kare(dt, KARSI, false)
			if olen >= KARSI:
				_nobet_bitti()
		1: _kalas_kare()
		2:
			if not o._bayrak.has("knF"):
				_dalga_kare(dt, ARKA, true)
				if olen >= ARKA:
					_dalga_temizle()
					o._bayrak["knF"] = 1
					o.hud.duyur("Arkası temiz", "Şimdi karşıdan yükleniyorlar. Köprünün ağzını tut!", 4.0)
					o.dg_goster()
			else:
				_dalga_kare(dt, SON, false, true)
				if olen >= SON:
					o._bayrak.erase("knF")
					_nobet_bitti()


## Akıntının götürdüğü üç bağ kalas: bizim kıyıda, aşağı doğru
func _kalas_kare() -> void:
	if _say_bit("knK") == 3:
		_nobet_bitti()
		return
	if o.toplananlar.any(func(p): return p.alive and p.has("kn")):
		return
	var N = o.nehir_yon
	var bi := 0
	for i in N.sam.size():
		if Vector2(N.sam[i][0], N.sam[i][1]).distance_to(Vector2(N.B.x, N.B.z)) < Vector2(N.sam[bi][0], N.sam[bi][1]).distance_to(Vector2(N.B.x, N.B.z)):
			bi = i
	var hedefler := [9.0, 17.0, 26.0]
	var yol := 0.0
	var i := bi
	var k := 0
	while k < 3 and i < N.sam.size() - 1:
		yol += Vector2(N.sam[i][0], N.sam[i][1]).distance_to(Vector2(N.sam[i + 1][0], N.sam[i + 1][1]))
		i += 1
		if yol < hedefler[k]:
			continue
		var s: Array = N.sam[i]
		var yon := Vector2(-float(s[3]), float(s[2]))
		if yon.y < 0.0:   # bizim yaka güneyde
			yon = -yon
		for ek in 14:
			var p := Vector2(s[0], s[1]) + yon * (float(s[4]) + 0.9 + ek * 0.3)
			if o.bos_mu(p.x, p.y, 0.3) and not o.suda_mi(p.x, p.y):
				if not (int(o._bayrak.get("knK", 0)) >> k & 1):
					o.yere_birak("kalas", 1, p.x, p.y)
					var t: Dictionary = o.toplananlar[o.toplananlar.size() - 1]
					t["kn"] = k
					t.erase("omur")
				break
		k += 1


## Kıyıdaki kalas bağı alındı (oyun.gd)
func kalas_al(p: Dictionary) -> void:
	o._bayrak["knK"] = int(o._bayrak.get("knK", 0)) | (1 << int(p.kn))
	o.hud.yukselen(p.x, p.z, "Kalas bağı %d/3" % _say_bit("knK"), Color("#ffe9b0"), 2.2)
	for i in 3:   # sesi duyan gelir
		var a := randf() * TAU
		var q := _zombi(p.x + cos(a) * 8.0, p.z + absf(sin(a)) * 8.0 + 2.0, 3.0, "", "", "kosan" if i == 2 else "normal")
		if q.has("x"):
			q["ch"] = true
			q.erase("kal")
	o.dg_goster()


# ------------------------------------------------------------ Usta Talha köprünün başında
func _remzi_kare(dt: float) -> void:
	if _remzi.is_empty():
		for n in o.npc_yon.liste:
			if n.id == "u3":
				_remzi = n
				_remzi0 = Vector3(n.x, 0.0, n.z)
		if _remzi.is_empty():
			return
	var N = o.nehir_yon
	var basta := _talha_burada()
	if o._bayrak.has("rmzV"):
		_veda_kare(dt)
		return
	if basta and _kg() == 4 and _gelis_kare(dt):
		return
	var y := 0.0
	var h := Vector2(_remzi0.x, _remzi0.z)
	if basta:
		var ca: bool = N.yapiliyor()
		h = N.nokta(-(N.bosluk() + 1.0) if ca else -(float(N.B.Lh) + 1.3), -0.8 if ca else 2.4)
		y = 0.29 if N._guverte(h.x, h.y, N.asama()) else 0.0
	if Vector2(_remzi.x, _remzi.z).distance_to(h) > 0.05 and (Vector2(o.px, o.pz).distance_to(Vector2(_remzi.x, _remzi.z)) > 16.0 or Vector2(o.px, o.pz).distance_to(h) > 16.0 or basta):
		_remzi["x"] = h.x
		_remzi["z"] = h.y
	var k: Node3D = _remzi.node
	k.position = Vector3(_remzi.x, y, _remzi.z)
	_remzi.golge.position = Vector3(_remzi.x, y, _remzi.z)
	var calis: bool = basta and N.yapiliyor()
	k.tool_id = "cekic" if calis else ""
	k.atk_var = calis
	if calis:   # diz çöküp çakıyor
		k.crouch = 2
		_remzi["yaw"] = lerp_angle(float(_remzi.yaw), 0.6, 0.2)
		_cek_t += dt
		var u := fmod(_cek_t, 0.9) / 0.9
		k.atk = -1.9 + 1.5 * (1.0 - absf(u * 2.0 - 1.0)) if u > 0.5 else -0.4 - 1.5 * (u * 2.0)
		if fmod(_cek_t, 0.9) < dt and Vector2(o.px, o.pz).distance_to(h) < 15.0:
			Ses.cal("bwood", 0.35)
	else:
		k.crouch = 0


## Üçler indirilince Talha kamp yolundan yürüyerek gelir. true: hâlâ yolda
var _gelis: Array = []
var _gelis_bitti := false


func _gelis_kare(dt: float) -> bool:
	if _gelis_bitti:
		return false
	var h := _talha_yer()
	if _gelis.is_empty():
		var l: Array = o.inis_yon._yol_bul(DONUS, h) if Vector2(o.px, o.pz).distance_to(h) < 30.0 else []
		var u := 0.0
		for i in range(l.size() - 1, 0, -1):
			_gelis.push_front(l[i])
			u += (l[i] as Vector2).distance_to(l[i - 1])
			if u > 13.0:
				break
		if _gelis.size() < 4:
			_gelis_bitti = true
			return false
		_remzi["x"] = _gelis[0].x
		_remzi["z"] = _gelis[0].y
	var p := Vector2(_remzi.x, _remzi.z)
	while not _gelis.is_empty() and p.distance_to(_gelis[0]) < 0.3:
		_gelis.pop_front()
	var k: Node3D = _remzi.node
	if _gelis.is_empty():
		_gelis_bitti = true
		k.move = 0.0
		return false
	var d: Vector2 = (_gelis[0] as Vector2) - p
	var a := p + d.normalized() * minf(d.length(), 2.1 * dt)
	_remzi["x"] = a.x
	_remzi["z"] = a.y
	_remzi["yaw"] = lerp_angle(float(k.yaw), atan2(d.x, d.y), minf(1.0, dt * 7.0))
	k.yaw = _remzi.yaw
	k.crouch = 0
	k.atk_var = false
	k.move = 1.0
	k.walk += dt * 6.0 * 2.1 / 1.25
	k.position = Vector3(a.x, 0.0, a.y)
	_remzi.golge.position = k.position
	k.poz()
	return true


## Köprü bitti (rmzV): 1 köprünün başında bekliyor, yanına gelince konuşur · 2 kampa yürüyor, gözden kaybolunca yerine geçer
const DONUS := Vector2(55.0, 109.0)
var _veda_t := 0.0
var _veda_yol: Array = []


func _veda_kare(dt: float) -> void:
	var N = o.nehir_yon
	var k: Node3D = _remzi.node
	var ben := Vector2(o.px, o.pz)
	k.crouch = 0
	k.atk_var = false
	k.tool_id = ""
	k.move = 0.0
	if int(o._bayrak.rmzV) == 1:
		var p: Vector2 = N.nokta(-(float(N.B.Lh) + 1.3), 2.4)
		_remzi["x"] = p.x
		_remzi["z"] = p.y
		_veda_t += dt
		if _veda_t > 2.6 and ben.distance_to(p) < 9.0 and o.hud.duyuru_t <= 0.0:
			veda(o.npc_yon.dlg, o.npc_yon._son)
	else:
		var p := Vector2(_remzi.x, _remzi.z)
		if _veda_yol.is_empty() and p.distance_to(DONUS) > 1.0:
			_veda_yol = o.inis_yon._yol_bul(p, DONUS)
		while not _veda_yol.is_empty() and p.distance_to(_veda_yol[0]) < 0.3:
			_veda_yol.pop_front()
		if ben.distance_to(p) > 15.0:
			o._bayrak.erase("rmzV")
			_remzi["x"] = _remzi0.x
			_remzi["z"] = _remzi0.z
			o.kaydet()
		elif not _veda_yol.is_empty():
			var d: Vector2 = (_veda_yol[0] as Vector2) - p
			var a := p + d.normalized() * minf(d.length(), 1.7 * dt)
			_remzi["x"] = a.x
			_remzi["z"] = a.y
			_remzi["yaw"] = lerp_angle(float(k.yaw), atan2(d.x, d.y), minf(1.0, dt * 7.0))
			k.yaw = _remzi.yaw
			k.move = 1.0
			k.walk += dt * 6.0 * 1.7 / 1.25
	k.position = Vector3(_remzi.x, 0.0, _remzi.z)
	_remzi.golge.position = k.position
	k.poz()


func veda(dlg, bitir: Callable) -> void:
	var pn: String = str(Oturum.ad).to_upper()
	var ad: String = _remzi.ad
	o._bayrak["sohbet"] = 1
	o.get_tree().paused = true
	var L := [[ad, "Son çivi bu. Kırk yıl önce de sonuncuyu ben çakmıştım, o gün de elim titremişti."], [pn, "Sağlam mı usta?"], [ad, "Üstünden kamyon geçer. Kesmesi bir gece sürmüştü, yapması üç bölüm."]]
	if int(o._bayrak.get("kgU", 0)) == 7:
		L.append([ad, "Selim, Dursun, Nazlı o gece ben keseyim diye tuttular bu yolu. Bu sefer sen tuttun, ben yaptım. İçim biraz rahatladı."])
	L.append_array([[ad, "Ben kampa dönüyorum, karşısı gençlerin işi. Belediyedeki telsiz odasını unutma."], [ad, "Kardeşini bulursan bu köprüden yürüyerek getir. Göreyim, yeter bana."]])
	dlg.dizi(L, func() -> void:
		o._bayrak["rmzV"] = 2
		_veda_yol = []
		o.kaydet()
		bitir.call())


# ------------------------------------------------------------ dürbün
## BAK düğmesi köprü başında (nehir.gd). true: dürbün açıldı
func durbun() -> bool:
	if _kg() != 5 or not acik():
		return false
	film = preload("res://kodlar/durbun.gd").new()
	film.kur(o, func() -> void:
		film = null
		_gec(6, "Görev: Usta Talha’ya anlat", "Karşıda gördüklerini anlat. Yanında bekliyor."))
	return true
