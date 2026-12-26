extends "res://kodlar/olay.gd"
## Üsteki altı kişinin kendi işi. Her biri başka oynanır; biten kişinin eli açılır (us.gd beceri).
## us.gd verisi (_bayrak.us): gv {kimlik: 1 sürüyor, 2 söylenecek, 3 bitti}, gvA süren görevin sahibi, gvY yerler [[x,z]…], gvN sayaç
const KIM := ["us_kadir", "us_feride", "us_haluk", "us_sultan", "us_ismail", "us_defne"]
## kimlik: [görev adı, isteği, kabul düğmesi, bitince, beceri]
const G := {
	"us_kadir": ["Tohumluk", ["Köyden çıkarken herkes tohumunu kavanoza koyup gömdü. Üç kavanoz bu tarafta.", "Yerini tam bilmem. Yaklaşınca anlarsın, toprağı kabarıktır."], "Bulurum.",
		["Nohut Emine’nin. Buğday bizim muhtarın. Bu bamya… bu benim hanımın.", "Ekeceğim. Tutarsa köyün yarısı burada demektir."], "Kadir artık daha çok sebze yetiştiriyor."],
	"us_feride": ["Son paketler", ["Üç paket kaldı bende. Bir yıldır taşıyorum. Adresleri buraya yakın.", "İçleri cam. Dayak yersen kırılır, haberin olsun. Kapıya bırak, yeter."], "Ver, ben götüreyim.",
		["Üçü de mi? İmza almadın tabii. Alan yoktur zaten.", "Olsun. Çanta ilk kez boş. Ne garip his."], "Feride artık yaralanmıyor, daha çok şey getiriyor."],
	"us_haluk": ["Hattın sesi", ["Kaçtığım hat bu tarafta. Üç arkadaşım kaldı orada: Cengiz, Tayfun, Barış.", "Telsizi aç, ses versinler. Gelirler. Ben uzaktan kollarım seni. Bu sefer kaçmayacağım."], "Gidelim.",
		["Üç künye. Üçünü de tanıyorum. Tanımaz olur muyum.", "Bir gün o hattı ben kapatacağım. Şimdilik burayı tutarım."], "Haluk artık baskında iki nöbetçi yerine geçiyor."],
	"us_sultan": ["Düğün kazanı", ["Benim düğün kazanı hâlâ duruyor. Bir yemek yapayım, herkes bir kere doysun.", "Sekiz sebze, üç su, iki de konserve getir. Kazanı sen karıştıracaksın, benim bilek gitti."], "Getiririm.",
		["Kokuyu aldın mı? İşte düğün buydu.", "Üç yüz kişi değiliz ama olsun. Kaşıklar yetti."], "Sultan artık yemeği daha da az harcıyor."],
	"us_ismail": ["Dört direk", ["Şakülüm bir yıkıntının altında kaldı. Çatı dört direkte duruyor, dokunsan iner.", "Kuralı şudur: önce hiç yük taşımayanı al. En çok taşıyan en sona kalır. Önce bak, sonra sök."], "Sökerim.",
		["Şakülüm! Bak, yalan söylemez bu. Dünya eğri, o düz.", "Çatıyı üstüne indirmemişsin. Senden kalfa olur."], "İsmail Usta artık daha çok kalas ve çivi çıkarıyor."],
	"us_defne": ["Üçüncü kattaki", ["Bir kedi var, tekir. Üç gecedir sesini duyuyorum. Gidince kaçıyor.", "Sen eğilerek git. Koşma, dik durma. Yanında yiyecek olsun, kokusunu alsın."], "Getireyim.",
		["Tırmalamadı mı? Beni hep tırmalarlar.", "Adı Siren olsun. Bağırınca herkes duysun."], "Defne artık daha çok odun getiriyor. Siren üste kalıyor."],
}
const KAVANOZ := ["Etikette “Nohut. Emine.” yazıyor.", "Kavanozun içi buğday. Dibinde bir nazar boncuğu.", "Bamya. Kapağına bir yazma bağlanmış."]
const KAPI := ["“3. kat, Selma Hanım. Yoksa kapıcıya.” Kapıcı da yok.", "“Dikkat, kırılır. Kızımın doğum günü.”", "“İade kabul edilmez.” Edecek kimse de kalmadı."]
const KUNYE := ["CENGİZ", "TAYFUN", "BARIŞ"]
const DIREK := ["Dibi çürümüş. Üstünde boşluk var, hiçbir şey taşımıyor.", "Boydan boya çatlak. Çatının ucundan azıcık tutuyor.", "Eğilmiş ama dayanıyor. Çatının bir köşesi bunda.", "Üstündeki kiriş inliyor. Asıl yük bunda."]
var _cg := 0.0
var _kd := {}            # üste yaşayan kedi


func kur(oyun: Node3D) -> void:
	o = oyun


func D() -> Dictionary:
	return o.us_yon.d()


func gv(id: String) -> int:
	return int(D().get("gv", {}).get(id, 0)) if o.us_yon.var_mi() else 0


func bitti(id: String) -> bool:
	return gv(id) == 3


func _yaz_gv(id: String, v: int) -> void:
	if not D().has("gv"):
		D()["gv"] = {}
	D().gv[id] = v
	o.dg_goster()


## Bu kişi şimdi bir şey isteyecek mi?
func ister(id: String) -> bool:
	if not id in KIM or not o.us_yon.burada() or not ResourceLoader.exists(GLB):
		return false
	var v = D().k.get(id)
	return v != null and gv(id) == 0 and str(D().get("gvA", "")) == "" and o.gun > int(v.get("g", 0)) and not v.has("yr")


## Barın altındaki takip satırı
func satir() -> String:
	if not o.us_yon.var_mi() or str(D().get("gvA", "")) == "" or not o.us_yon.burada():
		return ""
	var id: String = D().gvA
	var n := int(D().get("gvN", 0))
	if gv(id) == 2:
		return "%s: %s" % [tr(G[id][0]), tr("%s ile konuş") % UI.ad_duz(o.us_yon.KISI[id][0])]
	match id:
		"us_kadir": return tr("Tohumluk: kavanoz %d/3") % n
		"us_feride": return tr("Son paketler: %d/3 · sağlamlık %d") % [n, int(e.get("can", 3))]
		"us_haluk": return tr("Hattın sesi: künye %d/3") % n
		"us_sultan":
			if n > 0:
				return tr("Düğün kazanı: kazanı karıştır")
			return tr("Düğün kazanı: sebze %d/8, su %d/3, konserve %d/2") % [mini(8, _say("sebze")), mini(3, _say("su")), mini(2, _say("konserve"))]
		"us_ismail": return tr("Dört direk: %d/4") % n
		"us_defne": return tr("Üçüncü kattaki: eğilerek yaklaş")
	return ""


func _say(k: String) -> int:
	return int(o.envanter.get(k, 0))


# ------------------------------------------------------------ konuşma (us.gd konus çağırır)
func konus(n: Dictionary) -> bool:
	var id := str(n.id)
	if not id in KIM:
		return false
	var K: Array = o.us_yon.KISI[id]
	var dlg = o.npc_yon.dlg
	if gv(id) == 2:
		var L: Array = G[id][3].map(func(t): return [K[0], t])
		dlg.dizi(L, func() -> void:
			_kapa()
			_yaz_gv(id, 3)
			D()["gvA"] = ""
			o.xp_ekle(150)
			Ses.cal("gorevTamam", 0.9)
			o.us_yon.yaz(tr("%s işini bitirdi.") % UI.ad_duz(K[0]))
			o.hud.duyur(G[id][0], G[id][4], 4.6)
			_temizle()
			o.kaydet())
		return true
	if gv(id) == 1:
		if id == "us_sultan" and int(D().get("gvN", 0)) == 0 and _say("sebze") >= 8 and _say("su") >= 3 and _say("konserve") >= 2:
			for q in [["sebze", 8], ["su", 3], ["konserve", 2]]:
				for i in q[1]:
					o._al(q[0])
			D()["gvN"] = 1
			dlg.dizi([[K[0], "Tamamdır. Ateşi yaktım. Geç kazanın başına, ben söylerim ne zaman çevireceğini."]], func() -> void:
				_kapa()
				_kur_gorev())
			return true
		dlg.dizi([[K[0], G[id][1][1]]], _kapa)
		return true
	if not ister(id):
		return false
	var L2: Array = [[K[0], G[id][1][0]]]
	dlg.dizi(L2, func() -> void:
		dlg.soyle(K[0], G[id][1][1], [[G[id][2], func() -> void:
			_kapa()
			_basla(id)], ["Şimdi değil.", _kapa]], _kapa))
	return true


func _basla(id: String) -> void:
	var Y: Array = []
	var kac: int = {"us_kadir": 3, "us_feride": 3, "us_haluk": 1, "us_ismail": 1, "us_defne": 1, "us_sultan": 1}[id]
	for i in kac:
		for dn in 60:
			var p: Vector2 = o.kis_yon._yer(3.0, 9.0, 1.0) if id == "us_sultan" else o.kis_yon._yer(24.0 - dn * 0.2, 50.0, 1.5 if id in ["us_ismail", "us_haluk"] else 0.9)
			if p != Vector2.INF and not Y.any(func(q): return Vector2(q[0], q[1]).distance_to(p) < 14.0):
				Y.append([p.x, p.y])
				break
	if Y.size() < kac:
		o.ipucu("Buradan olmuyor. Üssün açık bir yanında yeniden konuş.")
		return
	D()["gvA"] = id
	D()["gvY"] = Y
	D()["gvN"] = 0
	_yaz_gv(id, 1)
	Ses.cal("gorevYeni", 0.9)
	o.hud.duyur("Görev: %s" % tr(G[id][0]), {"us_kadir": "Haritadaki işaretin çevresini ara. Yaklaştıkça ısınır.", "us_feride": "Üç kapı haritada sırayla çıkar. Darbe alma.", "us_haluk": "Hatta git, telsizi aç. Hazırlıklı ol.",
		"us_sultan": "8 sebze, 3 su, 2 konserve topla, Sultan’a getir.", "us_ismail": "Yıkıntıya git. Direklere bak, sırayla sök.", "us_defne": "Kediyi bul. Eğilerek yaklaş, yanında konserve ya da balık olsun."}[id], 5.0)
	_kur_gorev()
	o.kaydet()


func _temizle() -> void:
	for n in _dug:
		if is_instance_valid(n):
			n.queue_free()
	_dug = []
	for i in _eng:
		o.engel[i] = 0
	_eng = []
	for i in range(o.ix_liste.size() - 1, -1, -1):
		if str(o.ix_liste[i].id).begins_with("ug_"):
			o.ix_liste.remove_at(i)
	if str(o.harita_yon.isaret.get("ol", "")) == "ug":
		o.harita_yon.isaret = {}
	e = {}


func _ix(id: String, x: float, z: float, r: float, lab: Callable, fn: Callable) -> void:
	o.ix_liste.append({"id": "ug_" + id, "x": x, "z": z, "r": r, "fn": fn, "lab": lab})


func _hedef(x: float, z: float, ad: String) -> void:
	o.harita_yon.isaret = {"x": x, "z": z, "ad": ad, "ol": "ug"}


func _hazir(id: String) -> void:       # iş bitti, sahibine dön
	_yaz_gv(id, 2)
	var n = o.us_yon._kis.get(id)
	var m: Vector2 = o.us_yon.merkez() if n == null or n.x < 0.0 else Vector2(n.x, n.z)
	_hedef(m.x, m.y, UI.ad_duz(o.us_yon.KISI[id][0]))
	o.kaydet()


# ------------------------------------------------------------ döngü
func kare(dt: float) -> void:
	if o.ic or o.olu:
		return
	_t += dt
	if _t >= 1.0:
		_t = 0.0
		_yokla()
	if not e.is_empty():
		call("_k_" + str(e.k).substr(3), dt)
	if not _kd.is_empty():
		_kedi_yasa(dt)


func _yokla() -> void:
	if not o.us_yon.var_mi():
		return
	if not o.us_yon.burada():
		if not e.is_empty() or not _dug.is_empty():
			_temizle()
		return
	if not ResourceLoader.exists(GLB):
		return
	if bitti("us_defne") and _kd.is_empty():
		_kedi_koy()
	var id := str(D().get("gvA", ""))
	if id != "" and gv(id) == 1 and e.is_empty() and not o.get_tree().paused and not (id == "us_sultan" and int(D().get("gvN", 0)) == 0):
		_kur_gorev()
	if id == "" and Time.get_ticks_msec() / 1000.0 > _cg:      # konuşmak isteyen seslenir
		for k in o.us_yon._kis:
			var n: Dictionary = o.us_yon._kis[k]
			if ister(k) and n.node.visible and Vector2(n.x - o.px, n.z - o.pz).length() < 7.0:
				o.hud.yukselen(n.x, n.z, "Bir dakikan var mı?", Color("#ffe9b0"), 2.2)
				_cg = Time.get_ticks_msec() / 1000.0 + 14.0
				break


func _kur_gorev() -> void:
	_temizle()
	Modeller.glb_ekle(GLB)
	var id: String = D().gvA
	var Y: Array = D().gvY
	e = {"k": id, "x": float(Y[0][0]), "z": float(Y[0][1]), "bt": 0.0}
	call("_s_" + id.substr(3), Y)


func _n_art() -> int:
	D()["gvN"] = int(D().get("gvN", 0)) + 1
	return int(D().gvN)


# ---------------- Kadir: sıcak soğuk
func _s_kadir(_Y: Array) -> void:
	_kadir_yer()


func _kadir_yer() -> void:
	var n := int(D().get("gvN", 0))
	var Y: Array = D().gvY[n]
	e.x = float(Y[0])
	e.z = float(Y[1])
	var a := fmod(e.x * 7.3, TAU)      # işaret tam yeri göstermez
	_hedef(clampf(e.x + cos(a) * 7.0, 4.0, o.R2 / 2.0 - 4.0), clampf(e.z + sin(a) * 7.0, 4.0, o.R2 / 2.0 - 4.0), "Kavanoz buralarda")
	for i in range(o.ix_liste.size() - 1, -1, -1):
		if o.ix_liste[i].id == "ug_kaz":
			o.ix_liste.remove_at(i)
	_ix("kaz", e.x, e.z, 1.5, func() -> String: return "KAZ" if e.get("k", "") == "us_kadir" and not e.get("is", false) else "", _kadir_kaz)


func _k_kadir(dt: float) -> void:
	var d := _d()
	e.bt -= dt
	if e.bt > 0.0 or d > 17.0 or e.get("is", false):
		return
	var s: Array = ["Soğuk", "#8ec8e8"] if d > 11.0 else (["Ilık", "#e8dca0"] if d > 6.5 else (["Sıcak", "#ffb25a"] if d > 3.0 else ["Yanıyorsun!", "#ff6a3a"]))
	e.bt = 1.6 if d > 6.5 else 1.0
	o.hud.yukselen(o.px, o.pz, s[0], Color(s[1]), 2.3)
	Ses.cal("tik", clampf(1.0 - d / 18.0, 0.2, 0.9))


func _kadir_kaz() -> void:
	if e.get("is", false):
		return
	e["is"] = true
	if not await _calis(4, "mine", "#6b5136"):
		e["is"] = false
		return
	var n := _n_art()
	_model("ugKavanoz", e.x, e.z)
	Ses.cal("kilitAc", 0.8)
	o.xp_ekle(25)
	o.ver("tohum", 2)
	o.hud.duyur("Kavanoz %d/3" % n, KAVANOZ[n - 1], 3.6)
	e["is"] = false
	if n >= 3:
		o.ix_liste = o.ix_liste.filter(func(q): return q.id != "ug_kaz")
		e = {}
		_hazir("us_kadir")
	else:
		_kadir_yer()
	if n >= 2:
		o.zombi_yon.yarat(o.px + 5.0, o.pz + 3.0) if o.bos_mu(o.px + 5.0, o.pz + 3.0, 0.3) else {}


## Yerinde n kez vurur; yürürse yarım kalır
func _calis(n: int, ses: String, renk: String) -> bool:
	var bx: float = o.px
	var bz: float = o.pz
	var x: float = e.x
	var z: float = e.z
	for i in n:
		o.oyuncu.vtip = "ust"
		o.oyuncu.vt = 0.0
		var tw := create_tween()
		tw.tween_property(o.oyuncu, "vt", 1.0, 0.45)
		await tw.finished
		if not is_inside_tree() or o.olu or e.is_empty():
			return false
		o.oyuncu.vt = -1.0
		if Vector2(o.px - bx, o.pz - bz).length() > 0.5:
			o.ipucu("Yarım bıraktın.")
			return false
		EFEKT.patla(o, x, z, Color(renk), 8, 0.2, 2.2, 0.11, 0.5, 1.0)
		Ses.cal(ses, 0.6, 0.85)
		await get_tree().create_timer(0.14, false).timeout
	return true


# ---------------- Feride: kırılacak paketler
func _s_feride(Y: Array) -> void:
	e["can"] = 3
	e["hs"] = o.hasar_say
	for i in 3:
		_model("ugPosta", float(Y[i][0]), float(Y[i][1]))
		_kapat(0.75, 0.25, float(Y[i][0]), float(Y[i][1]) - 0.1)
	_feride_yer()


func _feride_yer() -> void:
	var n := int(D().get("gvN", 0))
	var Y: Array = D().gvY[n]
	e.x = float(Y[0])
	e.z = float(Y[1])
	e["cik"] = false
	_hedef(e.x, e.z + 1.2, "Teslimat")
	o.ix_liste = o.ix_liste.filter(func(q): return q.id != "ug_kapi")
	_ix("kapi", e.x, e.z + 0.9, 1.6, func() -> String: return "PAKETİ BIRAK" if e.get("k", "") == "us_feride" else "", _feride_birak)


func _k_feride(_dt: float) -> void:
	if not e.cik and _d() < 15.0:      # kapının önü boş değil
		e.cik = true
		for i in 2 + int(D().get("gvN", 0)) + mini(2, int(o.lvl / 8.0)):
			var a := randf() * TAU
			var p := Vector2(e.x + cos(a) * 3.5, e.z + 1.5 + absf(sin(a)) * 3.0)
			if o.bos_mu(p.x, p.y, 0.3):
				o.zombi_yon.yarat(p.x, p.y)
	if o.hasar_say > e.hs:
		e.hs = o.hasar_say
		e.can -= 1
		if e.can <= 0:
			o.hud.duyur("Paketler kırıldı", "Feride’de yedekleri var. Üsse dön, yeniden al.", 3.6)
			Ses.cal("kayaKir", 0.8)
			_yaz_gv("us_feride", 0)
			D()["gvA"] = ""
			_temizle()
		else:
			o.hud.yukselen(o.px, o.pz, "Çatırt! Bir darbe daha kaldı." if e.can == 1 else "Paketten çatırtı geldi!", Color("#ffb070"), 2.5)


func _feride_birak() -> void:
	var n := _n_art()
	var b_ := _model("olBavul", e.x - 0.1, e.z + 0.45)
	b_.scale = Vector3.ONE * 0.55
	Ses.cal("place", 0.9)
	o.xp_ekle(30)
	o.hud.duyur("Teslim edildi %d/3" % n, KAPI[n - 1], 4.0)
	if n >= 3:
		o.ix_liste = o.ix_liste.filter(func(q): return q.id != "ug_kapi")
		e = {}
		_hazir("us_feride")
	else:
		_feride_yer()


# ---------------- Haluk: hat, uzaktan destek
func _s_haluk(_Y: Array) -> void:
	_model("ugHat", e.x, e.z)
	_kapat(1.25, 0.25)
	D()["gvN"] = 0
	e["a"] = 0
	_hedef(e.x, e.z + 1.0, "Karantina hattı")
	_ix("telsiz", e.x - 0.05, e.z + 0.5, 1.7, func() -> String: return "TELSİZİ AÇ" if e.get("k", "") == "us_haluk" and e.a == 0 else "", _haluk_ac)


func _haluk_ac() -> void:
	e.a = 1
	e["zl"] = []
	e["dn"] = 0
	e["bk"] = 2.0
	e["at"] = 2.0
	Ses.cal("parazit", 0.8)
	o.zombi_yon.ses(e.x, e.z, 34.0)
	o.hud.duyur("Telsiz cızırdıyor", "Haluk: “Duydular. Geliyorlar. Ben seni görüyorum.”", 3.4)


func _k_haluk(dt: float) -> void:
	if e.a != 1:
		return
	e.zl = e.zl.filter(func(q):
		if o.zombi_yon.liste.has(q):
			return true
		if q.has("kny"):
			var n := _n_art()
			o.hud.duyur("Künye: %s" % KUNYE[q.kny], "%d/3" % n, 2.4)
			Ses.cal("pick", 0.9)
		return false)
	if _d() > 32.0:
		o.hud.duyur("Hattan uzaklaştın", "Telsiz sustu. Dönüp yeniden aç.", 3.0)
		for q in e.zl:
			q["omur"] = 0.0
			q.ch = false
		_kur_gorev()
		return
	e.at -= dt
	if e.at <= 0.0:      # Haluk uzaktan en yakındakini vurur
		var h = null
		for q in e.zl:
			var u := Vector2(q.x - o.px, q.z - o.pz).length()
			if u < 6.0 and (h == null or u < Vector2(h.x - o.px, h.z - o.pz).length()):
				h = q
		e.at = 2.4 if h != null else 0.3
		if h != null:
			var y: Vector2 = (Vector2(h.x, h.z) - o.us_yon.merkez()).normalized()
			EFEKT.mermi(o, Vector3(h.x - y.x * 14.0, 4.5, h.z - y.y * 14.0), Vector3(h.x, 0.9, h.z), Color("#ffe08a"), 0.05, 0.9, 60.0)
			Ses.cal("shot", 0.45)
			o.zombi_yon.hasar_ver(h, 4.0)
	if not e.zl.is_empty():
		return
	e.bk -= dt
	if e.bk > 0.0:
		return
	if e.dn >= 3:
		D()["gvN"] = 3
		e = {}
		o.hud.duyur("Hat sustu", "Üç künye de sende. Haluk’a dön.", 3.4)
		o.ix_liste = o.ix_liste.filter(func(q): return q.id != "ug_telsiz")
		_hazir("us_haluk")
		return
	e.bk = 2.0
	var kac := 3 + int(e.dn) + mini(4, int(o.lvl / 5.0))
	for i in kac + 1:
		for dn in 30:
			var a := randf() * TAU
			var p := Vector2(e.x + cos(a) * randf_range(9.0, 14.0), e.z + sin(a) * randf_range(9.0, 14.0))
			if not o.bos_mu(p.x, p.y, 0.3) or o.suda_mi(p.x, p.y) or p.distance_to(Vector2(o.px, o.pz)) < 6.0:
				continue
			var q: Dictionary = o.zombi_yon.yarat(p.x, p.y, 3.0, "m", "", "zirhli") if i == 0 else o.zombi_yon.yarat(p.x, p.y)
			if i == 0:
				q["kny"] = int(e.dn)
			q["dalgaz"] = 1
			q["kal"] = 1
			q.ch = true
			e.zl.append(q)
			break
	e.dn = int(e.dn) + 1


# ---------------- Sultan: kazan
func _s_sultan(_Y: Array) -> void:
	_model("ugKazan", e.x, e.z)
	_kapat(0.5, 0.5)
	var al := ATES.new()
	al.position = Vector3(e.x, 0.1, e.z)
	al.olcek = 0.6
	al.add_to_group("alev")
	o.add_child(al)
	_dug.append(al)
	_hedef(e.x, e.z, "Kazan")
	_ix("kazan", e.x, e.z, 1.8, func() -> String: return "KAZANI KARIŞTIR" if e.get("k", "") == "us_sultan" else "", _kazan_ac)


func _k_sultan(_dt: float) -> void:
	pass


## Kaşık gidip gelir; yeşil yerdeyken basınca doğru karışır. Dört doğru yeter, üç yanlışta dibi tutar.
func _kazan_ac() -> void:
	o.get_tree().paused = true
	var kat := CanvasLayer.new()
	kat.layer = 60
	kat.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(kat)
	var pn := UI.tahta_panel()
	pn.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	pn.grow_horizontal = Control.GROW_DIRECTION_BOTH
	pn.grow_vertical = Control.GROW_DIRECTION_BOTH
	kat.add_child(pn)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(280, 0)
	v.add_theme_constant_override("separation", 12)
	pn.add_child(v)
	var bas := UI.etiket("Kaşık yeşile gelince çevir", 15)
	bas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(bas)
	var yol := ColorRect.new()
	yol.color = Color("#2a1c12")
	yol.custom_minimum_size = Vector2(280, 34)
	v.add_child(yol)
	var yes := ColorRect.new()
	yes.color = Color("#6fae4a")
	yol.add_child(yes)
	var kas := ColorRect.new()
	kas.color = Color("#f0d9a0")
	kas.size = Vector2(8, 42)
	kas.position.y = -4
	yol.add_child(kas)
	var say := UI.etiket("Doğru 0/4   Yanık 0/3", 14)
	say.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(say)
	var dg := UI.dugme("ÇEVİR", true, 56, 18)
	v.add_child(dg)
	var s := {"t": 0.0, "h": 1.5, "x": 0.3, "g": 0.24, "ok": 0, "y": 0, "bit": false, "son": Time.get_ticks_msec()}
	var yer := func() -> void:
		s.g = 0.24 - 0.03 * s.ok
		s.x = randf_range(0.08, 0.92 - s.g)
		yes.position = Vector2(280.0 * s.x, 0)
		yes.size = Vector2(280.0 * s.g, 34)
	yer.call()
	dg.process_mode = Node.PROCESS_MODE_ALWAYS
	var ilerle := func() -> void:
		if s.bit:
			return
		var sm := Time.get_ticks_msec()
		s.t += minf(0.1, (sm - s.son) / 1000.0) * s.h
		s.son = sm
		kas.position.x = 280.0 * (0.5 - 0.5 * cos(s.t)) - 4.0
	var tik := Timer.new()      # katmanla birlikte silinir
	tik.wait_time = 0.016
	tik.autostart = true
	tik.process_mode = Node.PROCESS_MODE_ALWAYS
	tik.timeout.connect(ilerle)
	kat.add_child(tik)
	var kapat := func() -> void:
		s.bit = true
		kat.queue_free()
		_kapa()
	dg.pressed.connect(func() -> void:
		var u := 0.5 - 0.5 * cos(s.t)
		if u >= s.x - 0.015 and u <= s.x + s.g + 0.015:
			s.ok += 1
			s.h += 0.45
			Ses.cal("yemek", 0.7)
		else:
			s.y += 1
			Ses.cal("lose", 0.5)
		say.text = tr("Doğru %d/4   Yanık %d/3") % [s.ok, s.y]
		if s.ok >= 4:
			kapat.call()
			_ziyafet()
		elif s.y >= 3:
			kapat.call()
			o.ipucu("Dibi tuttu. Sultan üstünü kurtardı, yeniden dene.")
		else:
			yer.call())


func _ziyafet() -> void:
	o.aclik = 100.0
	o.su = 100.0
	o.can = o.can_max()
	Ses.cal("level", 0.9)
	D().dep["pPilav"] = int(D().dep.get("pPilav", 0)) + 6
	o.hud.duyur("Yemek hazır", "Herkes bir tabak aldı. Ambara da altı tabak ayrıldı.", 4.0)
	o.us_yon.yaz(tr("Bugün kazan kaynadı. Herkes doydu."))
	var kx: float = e.x
	var kz: float = e.z
	var i := 0
	for k in o.us_yon._kis:      # kazanın başına toplanırlar
		var n: Dictionary = o.us_yon._kis[k]
		if n.node.visible and not n.has("sv"):
			var a := 0.6 + i * 1.05
			var p := Vector2(kx + cos(a) * 1.7, kz + sin(a) * 1.7)
			if o.bos_mu(p.x, p.y, 0.25):
				n.x = p.x
				n.z = p.y
				n.yaw = atan2(kx - p.x, kz - p.y)
				n.node.position = Vector3(p.x, 0, p.y)
				n.golge.position = n.node.position
				n.erase("gl")
		i += 1
	o.ix_liste = o.ix_liste.filter(func(q): return q.id != "ug_kazan")
	e = {}
	_hazir("us_sultan")


# ---------------- İsmail: dört direk
const DY := [[-1.05, -0.7], [1.05, -0.7], [-1.05, 0.7], [1.05, 0.7]]


func _s_ismail(_Y: Array) -> void:
	D()["gvN"] = 0
	e["c"] = _model("ugCati", e.x, e.z)
	e.c.position.y = 1.7
	var sr := [0, 1, 2, 3]
	sr.shuffle()
	e["sr"] = sr      # direk i -> taşıdığı yük (0 en az)
	e["dr"] = []
	e["bak"] = [false, false, false, false]
	for i in 4:
		var x: float = e.x + DY[i][0]
		var z: float = e.z + DY[i][1]
		var m := _model("ugDirek", x, z)
		m.rotation.z = [0.0, 0.05, 0.13, 0.03][sr[i]] * (1 if i % 2 else -1)
		e.dr.append(m)
		_ix("direk%d" % i, x, z, 1.05, func() -> String:
			if e.get("k", "") != "us_ismail" or e.dr[i] == null:
				return ""
			return "DİREĞİ SÖK" if e.bak[i] else "DİREĞE BAK", _direk.bind(i))
	_kapat(0.2, 0.2, e.x, e.z)
	_hedef(e.x, e.z + 1.6, "Yıkıntı")


func _k_ismail(_dt: float) -> void:
	pass


func _direk(i: int) -> void:
	if e.get("is", false) or e.dr[i] == null:
		return
	if not e.bak[i]:
		e.bak[i] = true
		o.hud.duyur("Direk", DIREK[e.sr[i]], 3.6)
		Ses.cal("tik", 0.6)
		return
	e["is"] = true
	var ox: float = e.x
	var oz: float = e.z
	e.x += DY[i][0]
	e.z += DY[i][1]
	var ok := await _calis(3, "chop", "#8a6a44")
	if e.is_empty():
		return
	e.x = ox
	e.z = oz
	e["is"] = false
	if not ok:
		return
	var n := int(D().get("gvN", 0))
	if int(e.sr[i]) != n:      # yanlış sıra: çatı kayar
		o.sarsinti = maxf(o.sarsinti, 0.14)
		Ses.cal("dusme", 1.0)
		EFEKT.patla(o, e.x, e.z, Color("#8a7a68"), 20, 1.4, 2.6, 0.16, 0.8, 0.4)
		if o.can > 24.0:
			o.hasar_al(18.0)
		o.hud.duyur("Çatı kaydı!", "Direkler oynadı. Yükü yeniden dağıldı, baştan bak.", 3.8)
		_kur_gorev()
		return
	e.dr[i].queue_free()
	_dug.erase(e.dr[i])
	e.dr[i] = null
	n = _n_art()
	o.xp_ekle(20)
	if n < 4:
		e.c.rotation.z += 0.05 * (1 if DY[i][0] > 0 else -1)
		o.hud.yukselen(e.x, e.z, "Gıcırdadı ama durdu.", Color("#ffe9b0"), 2.4)
		return
	var c: Node3D = e.c
	var tw := create_tween()
	tw.tween_property(c, "position:y", 0.05, 0.35).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(c, "rotation:z", 0.0, 0.35)
	tw.tween_callback(func() -> void:
		Ses.cal("dusme", 1.0)
		o.sarsinti = maxf(o.sarsinti, 0.12)
		EFEKT.patla(o, ox, oz, Color("#b0a090"), 26, 0.3, 3.4, 0.2, 0.9, 0.4))
	o.ver("demir", 4)
	o.ver("civi", 8)
	e = {}
	o.ix_liste = o.ix_liste.filter(func(q): return not str(q.id).begins_with("ug_direk"))
	o.hud.duyur("Çatı düz indi", "Şakül, ucunda ipiyle duruyor. İsmail Usta’ya götür.", 4.0)
	_hazir("us_ismail")


# ---------------- Defne: kedi
func _s_defne(_Y: Array) -> void:
	e["m"] = _model("ugKedi", e.x, e.z)
	e.m.scale = Vector3.ONE * 1.35
	e["kac"] = 0.0
	_hedef(e.x, e.z, "Miyavlama")
	_ix("kedi", e.x, e.z, 1.5, func() -> String: return "KUCAKLA" if e.get("k", "") == "us_defne" and e.kac <= 0.0 else "", _kedi_al)


func _kedi_yem() -> String:
	for k in ["balik", "pBalik", "hamsi", "istavrit", "pHamsi", "konserve"]:
		if _say(k) > 0:
			return k
	return ""


func _k_defne(dt: float) -> void:
	var d := _d()
	e.bt -= dt
	if e.bt <= 0.0 and d < 20.0:
		e.bt = 5.0
		o.hud.yukselen(e.x, e.z, "Miyav", Color("#ffe9b0"), 1.0)
	if e.kac > 0.0:      # kaçıyor
		e.kac -= dt
		var y: Vector2 = e.ky
		for a in [0.0, 0.5, -0.5, 1.1, -1.1, 1.8, -1.8]:
			var u := y.rotated(a) * 4.2 * dt
			if o.bos_mu(e.x + u.x * 5.0, e.z + u.y * 5.0, 0.2) and not o.suda_mi(e.x + u.x * 8.0, e.z + u.y * 8.0) and e.x + u.x > 5.0 and e.z + u.y > 5.0 and e.x + u.x < o.R2 / 2.0 - 5.0 and e.z + u.y < o.R2 / 2.0 - 5.0:
				e.x += u.x
				e.z += u.y
				e.m.rotation.y = atan2(u.x, u.y)
				break
		e.m.position = Vector3(e.x, absf(sin(e.kac * 16.0)) * 0.12, e.z)
		if e.kac <= 0.0:
			e.m.mesh = Modeller.mesh("ugKedi")
			e.m.position.y = 0.0
			D().gvY[0] = [e.x, e.z]
			_hedef(e.x, e.z, "Miyavlama")
			for q in o.ix_liste:
				if q.id == "ug_kedi":
					q.x = e.x
					q.z = e.z
		return
	if d < 7.0:
		e.m.rotation.y = lerp_angle(e.m.rotation.y, atan2(o.px - e.x, o.pz - e.z), dt * 5.0)
	var urk: float = 2.0 if o.egiliyor and o.mv < 0.7 else (6.0 if not o.kosuyor else 8.0)
	if o.mv < 0.05 and d > 1.2:
		urk = 1.0
	if (not o.egiliyor and d < urk) or o.gurultu_t > 3.0 and d < 10.0:
		e.kac = 1.5
		e["ky"] = (Vector2(e.x, e.z) - Vector2(o.px, o.pz)).normalized()
		e.m.mesh = Modeller.mesh("ugKediY")
		o.hud.yukselen(e.x, e.z, "Pıst! Ürktü.", Color("#ffb070"), 1.1)
		Ses.cal("bush", 0.7)
		if randf() < 0.5:
			o.ipucu("Eğil, yavaş yaklaş. Dik yürürsen kaçar.")


func _kedi_al() -> void:
	if e.kac > 0.0:
		return
	var y := _kedi_yem()
	if y == "":
		o.ipucu("Bir konserve ya da balık olsa kokusuna gelir.")
		return
	o._al(y)
	Ses.cal("yemek", 0.7)
	o.xp_ekle(40)
	_dug.erase(e.m)
	e.m.queue_free()
	e = {}
	o.ix_liste = o.ix_liste.filter(func(q): return q.id != "ug_kedi")
	o.hud.duyur("Kediyi aldın", "Önce kokladı, sonra koynuna girdi. Defne’ye götür.", 3.6)
	_hazir("us_defne")


## Görev bitince kedi üste yaşar: gezer, oturur, sevilir
func _kedi_koy() -> void:
	Modeller.glb_ekle(GLB)
	var m: Vector2 = o.us_yon.merkez()
	for i in 40:
		var p := m + Vector2.from_angle(randf() * TAU) * randf_range(2.5, 5.0)
		if o.bos_mu(p.x, p.y, 0.25) and not o.suda_mi(p.x, p.y):
			var n := MeshInstance3D.new()
			n.mesh = Modeller.mesh("ugKedi")
			n.scale = Vector3.ONE * 1.35
			n.position = Vector3(p.x, 0, p.y)
			o.add_child(n)
			_kd = {"n": n, "x": p.x, "z": p.y, "t": 3.0, "h": null, "sev": 0.0}
			var ix := {"id": "kd_siren", "x": p.x, "z": p.y, "r": 1.3, "fn": _kedi_sev, "lab": func() -> String: return "SİREN’İ SEV" if not _kd.is_empty() and _kd.sev <= 0.0 else ""}
			_kd["ix"] = ix
			o.ix_liste.append(ix)
			return


func _kedi_yasa(dt: float) -> void:
	if not o.us_yon.burada():
		return
	_kd.t -= dt
	_kd.sev = maxf(0.0, _kd.sev - dt)
	if _kd.h == null:
		if _kd.t <= 0.0:
			var m: Vector2 = o.us_yon.merkez()
			var p := m + Vector2.from_angle(randf() * TAU) * randf_range(2.0, 6.0)
			_kd.t = randf_range(4.0, 11.0)
			if o.bos_mu(p.x, p.y, 0.25) and o.bos_mu((p.x + _kd.x) / 2.0, (p.y + _kd.z) / 2.0, 0.25):
				_kd.h = p
				_kd.n.mesh = Modeller.mesh("ugKediY")
		return
	var y: Vector2 = _kd.h - Vector2(_kd.x, _kd.z)
	if y.length() < 0.15 or _kd.t < -6.0 or not o.bos_mu(_kd.x + y.normalized().x * 0.25, _kd.z + y.normalized().y * 0.25, 0.15):
		_kd.h = null
		_kd.t = randf_range(5.0, 14.0)
		_kd.n.mesh = Modeller.mesh("ugKedi")
		return
	y = y.normalized()
	_kd.x += y.x * 1.1 * dt
	_kd.z += y.y * 1.1 * dt
	_kd.n.position = Vector3(_kd.x, absf(sin(Time.get_ticks_msec() * 0.012)) * 0.03, _kd.z)
	_kd.n.rotation.y = atan2(y.x, y.y)
	_kd.ix.x = _kd.x
	_kd.ix.z = _kd.z


func _kedi_sev() -> void:
	_kd.sev = 20.0
	_kd.h = null
	_kd.t = 6.0
	_kd.n.mesh = Modeller.mesh("ugKedi")
	_kd.n.rotation.y = atan2(o.px - _kd.x, o.pz - _kd.z)
	o.enerji = 100.0
	o.hud.yukselen(_kd.x, _kd.z, "Mırrr", Color("#ffe9b0"), 1.0)
	Ses.cal("pick", 0.4)
