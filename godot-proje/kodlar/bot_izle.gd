extends "res://kodlar/bot_yuru.gd"
## İzlenen bot (izle.gd): gerçek zamanda, hilesiz oynar. Canı 5'in altına inmez (oyun.gd). Hikâyeyi izler, aralarda çevreyi kurcalar.

var iz: Node
var _dlg_t := 0.0
var _dlg_m := ""
var _sav := false
var _kac := false
var _don_t := 0.0
var _bak_t := 0.0
var _gezilen := {}
var _kurc := false
var _dov_t := 0.0
var _getir := {}
const ELLEME := ["arac", "uyu", "cik", "feribot", "iskele", "gecit"]


func kur(oyun: Node3D) -> void:
	o = oyun
	iz = get_tree().root.get_node("Izle")
	process_mode = Node.PROCESS_MODE_ALWAYS
	hayat = true
	zincir = true
	sapma = 0.75
	tekrar = 3
	_oyna.call_deferred()


func _yaz(s: String) -> void:
	if s.begins_with("  "):      # takılmanın teknik ayrıntısı
		if iz.oto:
			print("IZLE   ", s)
		if not iz.notlar.is_empty():
			iz.notlar[-1]["ek"] = s.strip_edges().left(260)
		return
	if s.begins_with("köprü zinciri") or s.begins_with("nöbet "):
		s = "Görev: " + s.get_slice(": ", 1) if s.contains(": ") else s
	iz.adim(s.left(1).to_upper() + s.substr(1))


var _sus_s := 0      # >0: yeniden denenecek iş, hemen hata sayma

func _sorun(s: String) -> void:
	if _sus_s > 0:
		return
	if s.begins_with("bitmeyen:"):      # nedeni zaten yazıldı
		return
	sorun += 1
	iz.hata(s.left(1).to_upper() + s.substr(1))


func _bitti() -> void:
	iz.hata("Botun yapacak işi kalmadı ya da yola çıkamadı.", null, "son")


func _tol() -> float:
	return maxf(0.17, minf(get_process_delta_time(), 0.05) * 3.4)


## 1x izlenirken yürür (hep koşunca oyun hızlıymış gibi duruyordu); 2x ve 3x hızda ya da kaçarken koşar
func _kossun(ad: String) -> bool:
	return iz.hiz_i > 0 or ad in ["kamp yolu", "Yağız'ı takip"]


func _canli() -> bool:
	return is_instance_valid(o) and o.is_inside_tree()


func _kare(n := 1) -> void:
	var kalan := n / 30.0
	while kalan > 0.0001:
		await get_tree().process_frame
		if not _canli():
			await get_tree().create_timer(9999.0).timeout      # sahne kapandı: yeni sahnede yeni bot başlar
			return
		if iz.durdu or iz.manuel:
			continue
		var dt := minf(get_process_delta_time(), 0.05)
		sure += dt
		if o.npc_yon != null and o.npc_yon.dlg.kutu.visible:
			_don_t = 0.0
			_konusma_oku(dt)
			continue
		if get_tree().paused:
			_don_t += dt
			if _don_t > 14.0:
				_don_t = 0.0
				iz.hata("Oyun duraklamış kaldı, kendiliğinden devam etmiyor.")
				get_tree().paused = false
		else:
			_don_t = 0.0
			_bak_t -= dt
			if _bak_t <= 0.0 and not _sav:
				_bak_t = 0.5
				_kendine_bak()
			if o.kacir_yon != null and o.kacir_yon.aktif() and not _kac:
				_kac = true
				await _kacirma()
				_kac = false
			elif not _sav and not o.kilit and _dusman(7.0 if _tabanca() >= 0 else 3.4) != null:
				_sav = true
				await _dovus()
				_sav = false
		kalan -= dt


## Yazıyı okuyacak kadar bekler, sonra düğmeye basar
func _konusma_oku(dt: float) -> void:
	var d = o.npc_yon.dlg
	if d.metin_l.text != _dlg_m:
		_dlg_m = d.metin_l.text
		_dlg_t = 0.0
	_dlg_t += dt
	if _dlg_t > clampf(0.7 + _dlg_m.length() / 42.0, 1.0, 3.6):
		_dlg_t = 0.0
		_dugme_bas()


var _secim := {}

## Görevi kabul eder; aynı soru yeniden gelirse sıradaki cevabı dener (bütün yolları görsün)
func _dugme_bas() -> void:
	var dlg = o.npc_yon.dlg
	var dg: Array = dlg.dugmeler.get_children().filter(func(c): return not c.is_queued_for_deletion() and c is Button and not c.disabled)
	if dg.is_empty():
		return
	var i := 0
	if dg.size() > 1:
		var k: String = dlg.ad_l.text + dlg.metin_l.text
		i = int(_secim.get(k, 0)) % dg.size()
		_secim[k] = int(_secim.get(k, 0)) + 1
		for j in dg.size():
			if ["Kabul et", "Başla", "Göster", "Dinle"].any(func(a): return dg[j].text.begins_with(a)):
				i = j
		iz.adim("Cevap: " + dg[i].text)
	dg[i].pressed.emit()


# ------------------------------------------------------------ dövüş ve bakım
func _dusman(r: float):
	var h = null
	var hd := 99.0
	for q in o.zombi_yon.liste:
		if q.hp <= 0.0 or q.get("uyku", false) or float(q.get("_atla", 0.0)) > sure:
			continue
		if q.has("insan") and q.get("ai", "") != "hostile":
			continue
		var d := Vector2(q.x - o.px, q.z - o.pz).length()
		if d < (r + 3.0 if q.has("insan") else r) and d < hd and (q.ch or q.has("insan") or d < 2.0):
			hd = d
			h = q
	return h


func _kendine_bak() -> void:
	if o.el_is.aktif() or o.uretim_yon.aktif():
		return
	if o.can < o.can_max() * 0.55:
		if _var("bandaj") < 1 and _var("kumas") >= 2:
			for r in o.ESYAVERI.TARIF:
				if r.sonuc == "bandaj" and o.lvl >= int(r.lvl) and not r.get("tezgah", false) and r.req.keys().all(func(k): return _var(k) >= int(r.req[k])):
					o.canta_ui.adet = 1
					o.canta_ui._yap(r, true)
					break
		for id in ["bandaj", "ilkYardim"]:
			if _var(id) > 0:
				o.canta_ui.kullan(id)
				iz.adim("Yarasını sarıyor")
				return
	_ye_t = 0.0
	_ye_ic()


## Tabancayı ne zaman kullanır: iniş alanında hep, sonra yalnız kalabalıkta, silahlı insana karşı ya da canı azken. -1: kullanmaz
func _tabanca() -> int:
	if o.mag <= 0 and _var("sarjor") <= 0 and _var("mermi") <= 0:
		return -1
	var i: int = o.aletler.find_custom(func(t): return t.id == "tabanca")
	if i < 0 or o.bolge == "inis":
		return i
	var n := 0
	for q in o.zombi_yon.liste:
		if q.hp > 0.0 and not q.get("uyku", false) and Vector2(q.x - o.px, q.z - o.pz).length() < 5.5:
			if q.has("insan") and q.get("ai", "") == "hostile":
				return i
			n += 1 if q.ch else 0
	return i if n >= 4 or (n >= 1 and o.can < 35.0) else -1


func _silah_sec() -> void:
	var i := _tabanca()
	if i >= 0:
		if o.alet_i != i:
			iz.adim("Tabancayı eline aldı")
		o.alet_i = i
		return
	super()


func _dovus() -> void:
	var t := 0.0
	var h_t := 0.0
	var once_h = null
	var hp0 := 0.0
	var yol_l: Array = []
	_silah_sec()
	while t < 40.0 and _canli():
		if iz.durdu or iz.manuel or get_tree().paused:
			if iz.manuel or o.npc_yon.dlg.kutu.visible:
				break
			await get_tree().process_frame
			continue
		if o.kilit or (o.kacir_yon != null and o.kacir_yon.bagli()):
			break
		if o.bekleme <= 0.0 and not o.el_is.aktif():
			_silah_sec()
		var tb: bool = o.alet().id == "tabanca"
		var h = _dusman(7.0 if tb else 4.6)
		if h == null:
			break
		var hd := Vector2(h.x - o.px, h.z - o.pz).length()
		if h != once_h:
			once_h = h
			h_t = 0.0
			hp0 = float(h.hp)
			yol_l = []
			var ds := "Dövüşüyor: " + (str(h.get("ad", "düşman")) if h.has("insan") else "zombi")
			if sure > _dov_t:
				iz.adim(ds)
			_dov_t = sure + 6.0
		var dt := minf(get_process_delta_time(), 0.05)
		h_t += dt
		if float(h.hp) < hp0:
			hp0 = float(h.hp)
			h_t = minf(h_t, 2.0)
		if h_t > 16.0:      # ulaşamıyor: bir süre görmezden gel
			h["_atla"] = sure + 25.0
			continue
		var y := Vector2(h.x - o.px, h.z - o.pz).normalized()
		var git := Vector2.ZERO
		if o.can < 30.0 and (_var("bandaj") > 0) and not o.el_is.aktif() and hd > 1.6:
			o.canta_ui.kullan("bandaj")
		if tb:      # ateş ederken dibine girene doğru değil, geriye çekilir
			if hd < 1.3 and o.bos_mu(o.px - y.x * 0.5, o.pz - y.y * 0.5, 0.3):
				git = -y
		elif hd > 1.15 and not o.el_is.aktif():
			git = y
			if h_t > 1.5:
				if yol_l.is_empty() or int(h_t * 2.0) != int((h_t - dt) * 2.0):
					yol_l = o.inis_yon._yol_bul(Vector2(o.px, o.pz), Vector2(h.x, h.z))
				while not yol_l.is_empty() and yol_l[0].distance_to(Vector2(o.px, o.pz)) < 0.45:
					yol_l.pop_front()
				if not yol_l.is_empty():
					git = (yol_l[0] - Vector2(o.px, o.pz)).normalized()
		o.joy_dx = git.x
		o.joy_dy = git.y
		if hd < (7.0 if tb else 1.6):
			o.fx = y.x
			o.fz = y.y
			if o.bekleme <= 0.0 and o.enerji > 8.0 and not o.el_is.aktif():
				var a0: int = o.aletler.size()
				o.vur()
				if o.aletler.size() < a0:
					_silah_sec()
		await get_tree().process_frame
		if not _canli():
			return
		sure += dt
		t += dt
	if _canli():
		_dur()


# ------------------------------------------------------------ kaçırılma sahnesi
func _kacirma() -> void:
	var K = o.kacir_yon
	var t := 0.0
	iz.adim("Kara Bayrak kaçırıyor")
	while _canli() and K.aktif() and t < 240.0:
		if K.asama < 3:
			K.bas = K._cl != null and K._bak <= 0.0 and K._bak_t > 0.5
			await _kare(1)
			t += 1.0 / 30.0
			if t > 150.0:
				_sorun("ipi kesip kurtulamadı")
				return
			continue
		K.bas = false
		if o._bayrak.has("kbE"):
			iz.adim("Çantasını geri almaya gidiyor")
			await _git(K.CANTA.x, K.CANTA.y + 0.9, 0.7, "çantası", true)
			await _yumusak_bas(func(y): return y.has("ix") and y.ix.id == "kb_canta")
		elif int(o._bayrak.get("kbS2", 0)) == 0 and t < 90.0:
			await _git(K.SANDIK.x, K.SANDIK.y + 1.1, 0.7, "sandık", true)
			if not await _yumusak_bas(func(y): return y.has("ix") and y.ix.id == "kb_sandik"):
				t += 40.0
		else:
			iz.adim("Kampa kaçıyor")
			await _git(44.0, 121.0, 2.0, "kamp yolu", true)
		await _kare(6)
		t += 1.0
	if _canli() and K.aktif():
		_sorun("kaçırılma sahnesi bitmedi")


## Hedef en yakındaysa basar, değilse sessizce vazgeçer
func _yumusak_bas(kosul: Callable) -> bool:
	for i in 12:
		var y = o.en_yakin_etkilesim()
		if y != null and kosul.call(y):
			await _kare(6)
			y = o.en_yakin_etkilesim()
			if y != null and kosul.call(y):
				o.etkilesim()
				await _kare(10)
				return true
		await _kare(2)
	return false


# ------------------------------------------------------------ kurcalama
func _olur_mu(x: float, z: float) -> bool:
	return o.bolge != "sessiz_vadi" or o._bayrak.has("brg") or z > 103.0


func _adaylar(r: float) -> Array:
	var l: Array = []
	var ekle := func(k: String, tur: String, q, x: float, z: float, ad: String) -> void:
		var d := Vector2(x - o.px, z - o.pz).length()
		if d < r and not _gezilen.has(k) and _olur_mu(x, z):
			l.append([d, k, tur, q, x, z, ad])
	for q in o.ix_liste:
		var lab = q.lab.call() if q.has("lab") and q.lab is Callable else q.get("lab", "")
		if str(lab) != "" and not ELLEME.any(func(e): return str(q.id).begins_with(e)):
			ekle.call("ix:" + str(q.id), "ix", q, float(q.x), float(q.z), str(lab).to_lower())
	for q in o.yagma_yon.liste:
		if q.full and not q.get("ic", false):
			ekle.call("yg:%.1f,%.1f" % [q.x, q.z], "kutu", q, float(q.x), float(q.z), str(q.name))
	for q in o.bina_yon.liste:
		if q.has("dx"):
			ekle.call("bn:%.1f,%.1f" % [q.dx, q.dz], "bina", q, float(q.dx), float(q.dz), str(q.get("ad", "bina")))
	for q in o.npc_yon.liste:
		if q.x > 0.0 and not q.has("kac") and q.id != "murat":
			ekle.call("np:" + str(q.id), "kisi", q, float(q.x), float(q.z), str(q.ad))
	l.sort_custom(func(a, b): return a[0] < b[0])
	return l


## Yakındaki dokunulmamış şeylere gider, hepsini dener
func _kurcala(n: int, r: float) -> int:
	if _kurc or _kac or o.ic or o.kilit:
		return 0
	_kurc = true
	var yapilan := 0
	for i in n:
		if not _canli() or o.ic or not o.npc_yon.dalga.is_empty() or (o.kacir_yon != null and o.kacir_yon.aktif()):
			break
		var l := _adaylar(r)
		if l.is_empty():
			break
		var a: Array = l[0]
		_gezilen[a[1]] = 1
		iz.adim("Kurcalıyor: " + a[6])
		var ok := await _git(a[4], a[5], maxf(0.9, minf(1.5, float(a[3].get("r", 1.4)) - 0.15)) if a[2] != "bina" else 1.1, a[6], true)
		if not ok:
			if a[2] == "bina" and not _gezilen.has("yol:" + a[1]):
				_gezilen["yol:" + a[1]] = 1
				iz.hata("Kapısına gidilemiyor: %s" % a[6], Vector3(a[4], 0.9, a[5]), "yol:" + a[1])
			continue
		yapilan += 1
		match a[2]:
			"ix": await _yumusak_bas(func(y): return y.has("ix") and y.ix == a[3])
			"kisi": await _yumusak_bas(func(y): return y.get("id", "") == a[3].id)
			"kutu":
				if await _yumusak_bas(func(y): return y.has("cont0") and y == a[3]):
					await _kutu_bosalt()
			"bina":
				if await _yumusak_bas(func(y): return y.has("bina") and y.bina == a[3]):
					await _kare(25)
					if o.ic:
						await _ic_gez(a[6])
		await _kare(8)
	_kurc = false
	return yapilan


func _kutu_bosalt() -> void:
	if o.yagma_yon.aktif == null:
		return
	await _kare(20)
	o.yagma_yon.hepsini_al()
	await _kare(12)
	o.yagma_yon.kapat()
	await _kare(4)


## Bina içinde yol ağı yok: düz yürür, varamazsa önüne geçer
func _ic_git(x: float, z: float) -> void:
	var t := 0.0
	while t < 4.0 and _canli():
		var d := Vector2(x - o.px, z - o.pz)
		if d.length() < 0.25:
			break
		o.joy_dx = d.normalized().x
		o.joy_dy = d.normalized().y
		await _kare(1)
		t += 1.0 / 30.0
	_dur()
	if Vector2(x - o.px, z - o.pz).length() > 1.0:
		o.px = x
		o.pz = z


func _ic_gez(ad: String) -> void:
	iz.adim("İçeride: " + ad)
	for l in o.yagma_yon.liste.duplicate():
		if not _canli() or not o.ic:
			return
		if l.get("ic", false) and l.full:
			await _ic_git(l.x, l.z + 0.8)
			if await _yumusak_bas(func(y): return y.has("cont0") and y == l):
				await _kutu_bosalt()
	await _kare(20)
	o.bina_yon.cik()
	await _kare(30)
	if _canli() and o.ic:
		_sorun("binadan çıkılamadı: " + ad)


func _yola() -> void:
	for i in 12:      # büyük zombi buradayken kamyonete binilmez
		if not _canli() or not o.boss_yon.engelli():
			break
		var b = null
		for q in o.zombi_yon.liste:
			if b == null or float(q.max) > float(b.max):
				b = q
		iz.adim("Büyük zombiyle uğraşıyor")
		if b != null:
			await _git(b.x, b.z, 2.5, "büyük zombi", true)
		await _kare(60)
	await super._yola()


## Kurarken zombi basarsa iş yarım kalıyor: üç kez dener
func _kur(k: String) -> bool:
	iz.adim("Kuruyor: " + str(o.insa_yon.YAPILAR[k][0]))
	for i in 3:
		if o.insa_yon.say(k) > 0 and i > 0:
			return true
		_sus_s = 0 if i == 2 else 1
		var ok: bool = await super._kur(k)
		_sus_s = 0
		if ok:
			return true
		var once: int = o.insa_yon.say(k)
		for j in 12:      # yarım kalan işin başına dönünce kaldığı yerden sürer
			var y: Dictionary = o._bayrak.get("ins", o.insa_yon.insaat)
			if y.is_empty() or o.insa_yon.say(k) > once:
				break
			await _git(float(y.x), float(y.z), 2.2, "inşaat", true)
			await _kare(150)
		if o.insa_yon.say(k) > once:
			return true
	return false


func _sehir() -> void:
	if o._bayrak.has("brg"):
		await super._sehir()


## İlk konuşma tanışma olabiliyor: görev gelene kadar birkaç kez konuş
func _gorev(n: Dictionary, q: Dictionary) -> bool:
	iz.adim("Görev: %s · %s" % [n.ad, q.n])
	for i in 3:
		if str(q.t) == "rec" or int(o.gorev.get(q.qid, 0)) != 0:
			break
		if not await _konus(n.id):
			return false
		await _kare(20)
	return int(o.gorev.get(q.qid, 0)) == 2 or await super._gorev(n, q)


## Çanta, üretim, harita, duraklat: açılıp kapanıyor mu, yazılar sığıyor mu
func _ekranlar() -> void:
	iz.adim("Ekranları açıp kapatıyor")
	for e in [["Çanta", o.canta_ui], ["Harita", o.harita_yon], ["Duraklat", o.duraklat]]:
		e[1].ac()
		await _bekle_gercek(3.6)
		e[1].kapat()
		await _bekle_gercek(0.4)
		if get_tree().paused and not o.npc_yon.dlg.kutu.visible:
			iz.hata("%s kapandı ama oyun duraklamış kaldı." % e[0])
			get_tree().paused = false


func _bekle_gercek(s: float) -> void:
	var t := 0.0
	while t < s and _canli():
		await get_tree().process_frame
		if not iz.durdu:
			t += minf(get_process_delta_time(), 0.05)


func _konus(id: String) -> bool:
	_gezilen["np:" + id] = 1
	var r := false
	for i in 3:      # konuşmaya varmışken saldırıya uğradıysa dövüşten sonra yeniden dener
		var dv := _dov_t
		_sus_s += 1 if i < 2 else 0
		r = await super._konus(id)
		_sus_s -= 1 if i < 2 else 0
		if r or not _canli():
			break
		if dv == _dov_t and i == 0:
			await _kare(40)
	if _canli() and randf() < 0.5:
		await _kurcala(2, 12.0)
	return r


## Köprü zincirinden önce Ali'nin dövüş dersi: sapan, tenekeler, ağ ve kapak
func _zincir_kg() -> void:
	for i in 14:
		if not _canli() or o.ders_yon.gorev().is_empty():
			break
		iz.adim("Görev: " + str(o.ana_gorev().get("t", "")))
		match int(o._bayrak.get("sil", 0)):
			0: await _konus("ali")
			1: await _uret("sapan")
			2: await _tenekeler()
			3: await _konus("murat")
			4: await _ag_kapak()
		await _kare(30)
	if _canli() and not o.ders_yon.gorev().is_empty():
		iz.adim("Ali’nin dersini geçiyor")      # kalkanla karşılamayı bot beceremeyebiliyor
		o._bayrak["silS"] = 1
		if int(o._bayrak.get("sil", 0)) > 0:
			o._bayrak["sil"] = 5
	await super._zincir_kg()


func _tenekeler() -> void:
	if not _alet(["sapan"]):
		if not await _uret("sapan"):
			return
		_alet(["sapan"])
	for h in o.ders_yon.hedefler.duplicate():
		var x := float(h.x) if h is Dictionary else float(h.position.x)
		var z := float(h.z) if h is Dictionary else float(h.position.z)
		await _git(x, z - 3.0, 1.2, "tenekeler", true)
		for i in 5:
			_alet(["sapan"])
			var y := Vector2(x - o.px, z - o.pz).normalized()
			o.fx = y.x
			o.fz = y.y
			o.vur()
			await _kare(28)


func _ag_kapak() -> void:
	await _git(66.0, 133.0, 2.0, "güney kapısı", true)
	for id in ["ag", "kalkan"]:
		for i in 40:
			if o._bayrak.has("silA" if id == "ag" else "silK") or not _alet([id]):
				break
			_sav = true      # aleti dövüş değiştirmesin
			var h = _dusman(7.0)
			if h != null:
				o.fx = (h.x - o.px) / maxf(0.1, Vector2(h.x - o.px, h.z - o.pz).length())
				o.fz = (h.z - o.pz) / maxf(0.1, Vector2(h.x - o.px, h.z - o.pz).length())
				if id == "ag":
					o.vur()
			await _kare(15)
			_sav = false


# ------------------------------------------------------------ sıra
func _oyna() -> void:
	gun0 = o.gun
	await _kare(20)
	match o.bolge:
		"inis":
			while o.giris != null and o.giris.aktif:
				await _kare(5)
			iz.adim("Helikopterden indi")
			await _inis()
			return
		"sessiz_vadi":
			for i in 20:      # ana görev yarım kaldıysa baştan bakar, bittiği yerden sürer
				if not _canli() or (o._bayrak.has("rec1") and o.arac_yon.calisiyor()):
					break
				if i > 0:
					await _kurcala(3, 30.0)
				if i > 0 and i % 3 == 0:
					iz.hata("Bot ana görevi bitiremiyor: “%s”. İstersen “Ben oynayayım”a basıp burayı geç, sonra BOT'a bas." % o.ana_gorev().get("t", ""), null, "vadi%d" % i)
				await _vadi()
		_:
			iz.adim("Yeni yer: " + Oturum.bolge_baslik(o.bolge))
			await _kurcala(3, 15.0)
			await _ana_takip()
	await _ekranlar()
	await _bolge()
	iz.adim("Haritayı geziyor")
	while await _kurcala(6, 400.0) > 0:
		pass
	await _yola()


## Görev kartındaki yere gider, önündeki düğmeye basar. İlerleyemezse oyuncuya sorar.
func _ana_takip() -> void:
	var once := ""
	var n := 0
	while _canli():
		var g: Dictionary = o.ana_gorev()
		var p: Vector2 = o.ana_hedef()
		var imza := str(g.get("t", "")) + str(g.get("h", ""))
		if g.is_empty() or str(g.get("t", "")).ends_with("bölgesine git"):
			return
		if imza != once:
			once = imza
			n = 0
			iz.adim("Görev: " + str(g.t))
		n += 1
		for k in o.npc_yon.liste:      # üstlenilmiş "getir, temizle, avla" görevi varsa malzemesini topla
			for q in k.gorlar:
				if int(o.gorev.get(q.qid, 0)) == 1 and int(_getir.get(q.qid, 0)) < 2:
					_getir[q.qid] = int(_getir.get(q.qid, 0)) + 1
					await super._gorev(k, q)
					n = 1
		if p != Vector2.INF:
			if not await _git(p.x, p.y, 1.2, str(g.t), true):
				if not await _git(p.x, p.y, 3.0, str(g.t), true):
					await _git(p.x, p.y, 7.0, str(g.t), true)
		var y = o.en_yakin_etkilesim()
		if y != null and (y.has("ix") or y.has("ln") or y.has("bina") or y.has("alive") or y.has("cont0")):
			o.etkilesim()
			await _kare(20)
			if o.yagma_yon.aktif != null:
				await _kutu_bosalt()
			if o.ic and y.has("bina"):
				await _ic_gez(str(g.t))
		await _kare(45)
		if n % 4 == 3:
			await _kurcala(2, 14.0)
		if n > 14:
			n = 0
			iz.hata("Bot bu görevde ilerleyemedi: “%s” (%s). Hata değilse “Ben oynayayım”a basıp burayı geç, sonra BOT'a bas." % [g.get("t", ""), g.get("h", "")], Vector3(p.x, 0.9, p.y) if p != Vector2.INF else null, "ilerleme:" + imza)
			await _kare(30 * 20)
