extends Node
## Test botu: bölgedeki görevleri baştan sona oynar, takılanı yazar. Yalnız "-- --bot" ile açılır.
## Eşyaları kendisi ekler (toplanabilirliği denemez), görev verene ışınlanır (yolda yürümez).

var o: Node3D
var sorun := 0
var gecen := 0
var erisim := {}


func kur(oyun: Node3D) -> void:
	o = oyun
	process_mode = Node.PROCESS_MODE_ALWAYS
	_oyna()


func _kare(n := 1) -> void:
	for i in n:
		await get_tree().process_frame
		o.can = o.can_max()


func _sorun(s: String) -> void:
	sorun += 1
	print("BOT SORUN [%s] %s" % [o.bolge, s])


## Açık konuşmayı sonuna kadar götür; görülen satırları döndür
func _konusma() -> Array:
	var dlg = o.npc_yon.dlg
	var gorulen: Array = []
	var bos := 0
	for adim in 200:
		await _kare(2)
		if not dlg.kutu.visible:
			bos += 1
			if bos > 4:
				break
			continue
		bos = 0
		gorulen.append(dlg.metin_l.text)
		var dg: Array = dlg.dugmeler.get_children().filter(func(c): return not c.is_queued_for_deletion())
		if dg.is_empty():
			break
		var sec: Button = null
		for ist in ["Kabul et", "Başla", "Dinle", "Al, getirdim", "O benim", "Devam"]:
			for b in dg:
				if sec == null and b.text.begins_with(ist):
					sec = b
		if sec == null:
			sec = dg[dg.size() - 1]   # Bitti / Sonra
		sec.pressed.emit()
	if dlg.kutu.visible:
		_sorun("konuşma kapanmıyor: " + dlg.metin_l.text)
		dlg.kutu.visible = false
	get_tree().paused = false
	return gorulen


func _isinlan(x: float, z: float) -> void:
	o.px = x
	o.pz = z
	o.cam_x = x
	o.cam_z = z


## Kişinin yanında boş bir yere geçip konuş
func _konus(n: Dictionary) -> bool:
	for r in [1.0, 1.4, 1.7]:
		for i in 16:
			var x: float = n.x + cos(i * PI / 8.0) * r
			var z: float = n.z + sin(i * PI / 8.0) * r
			if not o.bos_mu(x, z, 0.22):
				continue
			_isinlan(x, z)
			var yakin = o.npc_yon.en_yakin(1.9)
			if yakin == null or yakin.id != n.id:
				continue
			o.npc_yon.konus(n)
			await _konusma()
			return true
	_sorun("%s yanına gidilemiyor / konuşulamıyor" % n.ad)
	return false


func _npc(id: String) -> Dictionary:
	for n in o.npc_yon.liste:
		if n.id == id:
			return n
	return {}


func _temizle_kamp(cid: int) -> void:
	var say := 0
	for kmp in o.zombi_yon.KAMPLAR:
		if o._bayrak.has(kmp.bayrak) or not str(kmp.bayrak).ends_with("%d_temiz" % cid):
			continue
		_isinlan(float(kmp.yer[0][0]), float(kmp.yer[0][1]) + 6.0)
		await _kare(20)
		for q in o.zombi_yon.liste.duplicate():
			if q.has("insan") and q.get("grup", "") == kmp.id:
				say += 1
				o.zombi_yon.hasar_ver(q, 999.0)
		await _kare(5)
		if not o._bayrak.has(kmp.bayrak):
			_sorun("%s temizlenmiş sayılmıyor (vurulan %d/%d)" % [kmp.ad, say, kmp.yer.size()])


func _dalga() -> void:
	for i in 1500:
		if o.npc_yon.dalga.is_empty():
			return
		for q in o.zombi_yon.liste.duplicate():
			if q.has("dalgaz"):
				o.zombi_yon.hasar_ver(q, 999.0)
		await _kare()
	_sorun("dalga bitmiyor")
	o.npc_yon.dalga = {}


func _gorev(n: Dictionary, q: Dictionary) -> void:
	var qid: String = q.qid
	var t: String = q.get("t", "")
	if not await _konus(n):
		return
	if t != "rec" and int(o.gorev.get(qid, 0)) != 1:
		_sorun("%s · %s alınamadı" % [n.ad, q.n])
		return
	if t == "bring":
		for k in q.it:
			# bu bölgede sabit bir kutuda duruyorsa gerçekten topla; değilse ekle
			if _haritada(k) and not o.yagma_yon.tablo.values().any(func(t): return t.any(func(a): return a[0] == k)):
				o.envanter.erase(k)
				if not await _topla(k, int(q.it[k])):
					_sorun("%s haritadan toplanamıyor (%d/%d)" % [k, int(o.envanter.get(k, 0)), int(q.it[k])])
			o.envanter[k] = int(q.it[k])
	elif t == "clear":
		await _temizle_kamp(int(q.get("cid", 0)))
	await _konus(n)
	if t == "wave" and not o.npc_yon.dalga.is_empty():
		await _dalga()
		await _konus(n)
	await _kare(10)
	await _konusma()
	if int(o.gorev.get(qid, 0)) == 2:
		gecen += 1
		print("BOT ok [%s] %s · %s" % [o.bolge, n.ad, q.n])
	else:
		_sorun("%s · %s tamamlanmıyor" % [n.ad, q.n])


func _vadi() -> void:
	var k = o.kamp_yon
	await _konus(_npc("hatice"))
	if int(o._bayrak.get("elfH", 0)) != 1:
		_sorun("Cansel Azra görevini vermiyor")
	_isinlan(k.elif_x + 1.5, k.elif_z)
	for i in 60:
		await _kare(10)
		for q in k.kus:
			if q in o.zombi_yon.liste:
				o.zombi_yon.hasar_ver(q, 999.0)
		if k.ks == 3:
			break
	await _kare(5)
	await _konusma()
	if int(o._bayrak.get("elf", 0)) != 2:
		_sorun("Azra bulunamıyor")
	await _konus(_npc("hatice"))
	await _konus(_npc("hatice"))
	if int(o._bayrak.get("elf", 0)) != 3 or int(o._bayrak.get("cmp", 0)) == 0:
		_sorun("Azra teslimi / Atlas sorusu ilerlemiyor")
	await _konus(_npc("cemal"))
	if int(o._bayrak.get("cem", 0)) != 1:
		_sorun("Mehmet Amca ipucu vermiyor")
	await _konus(_npc("murat"))
	if int(o._bayrak.get("mZip", 0)) != 1:
		_sorun("Yağız arbalet vermiyor")
	for id in ["ali", "elif"]:
		await _konus(_npc(id))
	for i in k.ZQ.size():
		o.gun += 1
		var z: Dictionary = k.ZQ[int(o._bayrak.get("zq", 0)) % k.ZQ.size()]
		for it in z.g:
			o.envanter[it] = int(z.g[it])
		var once := int(o._bayrak.get("zq", 0))
		await _konus(_npc("zeynep"))
		if int(o._bayrak.get("zq", 0)) == once:
			_sorun("Zeynep işi teslim alınmıyor: " + str(z.n))
		else:
			gecen += 1


## Başlangıçtan yürüyerek ulaşılabilen hücreler (yarım metre)
func _tara(x0: float, z0: float) -> void:
	erisim = {}
	var R: int = o.R2
	var kuy := [Vector2i(floori(x0 * 2), floori(z0 * 2))]
	erisim[kuy[0]] = true
	var i := 0
	while i < kuy.size():
		var c: Vector2i = kuy[i]
		i += 1
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q: Vector2i = c + d
			if q.x < 0 or q.y < 0 or q.x >= R or q.y >= R or erisim.has(q) or not o.bos_mu((q.x + 0.5) / 2.0, (q.y + 0.5) / 2.0, 0.22):
				continue
			erisim[q] = true
			kuy.append(q)


## (x,z) noktasına r mesafede yürünebilen bir yer; yoksa Vector2.INF
func _nokta(x: float, z: float, r: float) -> Vector2:
	var best := Vector2.INF
	var k := int(ceil(r * 2))
	for a in range(-k, k + 1):
		for b in range(-k, k + 1):
			var c := Vector2i(floori(x * 2) + a, floori(z * 2) + b)
			var p := Vector2((c.x + 0.5) / 2.0, (c.y + 0.5) / 2.0)
			if erisim.has(c) and p.distance_to(Vector2(x, z)) < r and (best == Vector2.INF or p.distance_to(Vector2(x, z)) < best.distance_to(Vector2(x, z))):
				best = p
	return best


func _yurunur(ad: String, x: float, z: float, r: float) -> bool:
	if _nokta(x, z, r) == Vector2.INF:
		_sorun("yürüyerek ulaşılamıyor: %s (%d, %d)" % [ad, x, z])
		return false
	return true


## Kutuları yürünen taraftan açıp istenen eşyayı gerçekten topla
func _topla(k: String, n: int) -> bool:
	for l in o.yagma_yon.liste:
		if int(o.envanter.get(k, 0)) >= n:
			break
		var icinde: bool = (l.cont is Dictionary and l.cont.has(k)) or l.get("ek", {}).has(k)
		if not l.full or not icinde:
			continue
		var p := _nokta(l.x, l.z, float(l.r))
		if p == Vector2.INF:
			continue
		_isinlan(p.x, p.y)
		o.yagma_yon.ac(l)
		await _kare(2)
		o.yagma_yon.hepsini_al()
		o.yagma_yon.kapat()
		await _kare(2)
	return int(o.envanter.get(k, 0)) >= n


func _haritada(k: String) -> bool:
	return o.yagma_yon.liste.any(func(l): return (l.cont is Dictionary and l.cont.has(k)) or l.get("ek", {}).has(k))


func _yollar() -> void:
	for n in o.npc_yon.liste:
		_yurunur(n.ad, n.x, n.z, 3.1 if n.id == "kemal" else 1.9)
	for kmp in o.zombi_yon.KAMPLAR:
		for y in kmp.yer:
			_yurunur(kmp.ad, float(y[0]), float(y[1]), 3.0)
	var N := float(o.veri.N)
	var kenar := {"bati": false, "dogu": false, "kuzey": false, "guney": false}
	for c in erisim:
		if c.x <= 1: kenar.bati = true
		if c.x >= o.R2 - 2: kenar.dogu = true
		if c.y <= 1: kenar.kuzey = true
		if c.y >= o.R2 - 2: kenar.guney = true
	print("BOT yol [%s] kenarlar=%s" % [o.bolge, kenar])
	var mx := 0
	var mn := 9999
	for c in erisim:
		mx = maxi(mx, c.x)
		mn = mini(mn, c.y)


func _kopru() -> void:
	var nh = o.nehir_yon
	var remzi: Dictionary = {}
	for n in o.npc_yon.liste:
		if n.get("gor") is Dictionary and n.gor.has("brg"):
			remzi = n
	if remzi.is_empty():
		_sorun("Usta Talha yok")
		return
	await _konus(remzi)
	var ix: Array = o.ix_liste.filter(func(q): return q.id == "kopru")
	if not ix.any(func(q): return _nokta(q.x, q.z, q.r) != Vector2.INF):
		_sorun("köprü başına yürünemiyor")
		return
	for s in nh.ASAMA:
		o.envanter = {}
		for k in nh.GBLOK:
			o.envanter[k] = nh.ihtiyac(k)
		nh._ix_kullan()
		for k in nh.GBLOK:
			nh._birak(k, -1)
		await _kare(100)
		get_tree().paused = false
		o.gun += 1
		await _kare(40)
		await _konusma()
		if nh.asama() != s + 1:
			_sorun("köprünün %d. bölümü bitmiyor" % (s + 1))
			return
	print("BOT ok köprü 5/5")
	_tara(o.px, o.pz)
	for l in o.yagma_yon.liste:
		if l.cont is Dictionary and l.cont.has("atlasKayit"):
			if not _yurunur("Belediye Telsiz Odası", l.x, l.z, float(l.r)):
				return
	await _topla("atlasKayit", 1)
	await _kare(20)
	await _konusma()
	if not o._bayrak.has("rec1"):
		_sorun("telsiz odası kaydı alınamıyor")
	else:
		print("BOT ok telsiz odası kaydı")


## Hapishane: her katta bir sonraki anahtarın gerçekten alınabildiğini dene
func _vur(k: String) -> int:
	var say := 0
	for q in o.zombi_yon.liste.duplicate():
		if q.has("drop") and q.drop.has(k):
			if _nokta(q.x, q.z, 3.0) == Vector2.INF:
				_sorun("%s taşıyan zombiye yürünemiyor (%d, %d)" % [k, q.x, q.z])
			say += int(q.drop[k])
			o.zombi_yon.hasar_ver(q, 999.0)
	await _kare(5)
	return say


func _ix(id: String) -> Dictionary:
	for q in o.ix_liste:
		if q.id == id:
			return q
	return {}


func _ix_yurunur(id: String) -> bool:
	var q := _ix(id)
	if q.is_empty():
		_sorun("etkileşim noktası yok: " + id)
		return false
	return _yurunur(id, q.x, q.z, float(q.r))


func _hapis() -> void:
	var H = load("res://kodlar/hapis.gd")
	match o.bolge:
		"hapishane":
			if await _vur("anahtar") < 1:
				_sorun("hücre anahtarını düşüren gardiyan amiri yok")
			_tara(o.px, o.pz)
			for id in ["jen", "kapi_k", "kapi_b", "kapi_m"]:
				_ix_yurunur(id)
			o.envanter["yakit"] = 1
			H.ix_kullan(o, _ix("jen"))
			if not o._bayrak.has("pwr"):
				_sorun("jeneratör çalışmıyor")
			o.envanter["kartKirmizi"] = 1
			H.ix_kullan(o, _ix("bodrum"))
			_tara(o.px, o.pz)
			if not o._bayrak.has("sec"):
				_sorun("gizli dolap itilemiyor")
			else:
				_ix_yurunur("bodrum")
		"hapis_k":
			if not await _topla("yakit", 1):
				_sorun("revirde yakıt alınamıyor")
		"hapis_b":
			var n := await _vur("hKey")
			if n < 3:
				_sorun("hücre 7 anahtarı yetersiz: %d/3" % n)
			o.envanter["hKey"] = 3
			_ix_yurunur("hucre7")
			H.ix_kullan(o, _ix("hucre7"))
			_tara(float(o.veri.exit.x), float(o.veri.exit.z) - 1.0)
			if not await _topla("kartMavi", 1):
				_sorun("mavi kart alınamıyor")
		"hapis_m":
			if await _vur("kartKirmizi") < 1:
				_sorun("kırmızı kartı düşüren yok")
		"hapis_z":
			_ix_yurunur("tunel")
	print("BOT ok hapishane katı denendi: " + o.bolge)


func _oyna() -> void:
	await _kare(20)
	await _konusma()
	if o.bolge.begins_with("hapis_"):
		_tara(float(o.veri.exit.x), float(o.veri.exit.z) - 1.0)
	else:
		_tara(o.px, o.pz)
	_yollar()
	if o.bolge.begins_with("hapis"):
		await _hapis()
	var ilerledi := true
	while ilerledi:
		ilerledi = false
		for n in o.npc_yon.liste.duplicate():
			for q in n.gorlar:
				if int(o.gorev.get(q.qid, 0)) == 2:
					continue
				if q.has("req") and int(o.gorev.get(o.on_ek() + str(q.req), 0)) != 2:
					break
				await _gorev(n, q)
				if int(o.gorev.get(q.qid, 0)) != 2:
					break
				ilerledi = true
	for n in o.npc_yon.liste:
		for q in n.gorlar:
			if int(o.gorev.get(q.qid, 0)) != 2:
				_sorun("bitmeyen: %s · %s" % [n.ad, q.n])
	if o.bolge == "sessiz_vadi":
		await _vadi()
		await _kopru()
	print("BOT OZET [%s] gecen=%d sorun=%d ana=%s" % [o.bolge, gecen, sorun, o.ana_gorev().get("t", "-")])
	get_tree().quit()
