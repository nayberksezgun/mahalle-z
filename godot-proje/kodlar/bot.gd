extends Node
## Test botu: bölgedeki görevleri baştan sona oynar, takılanı yazar. Yalnız "-- --bot" ile açılır.
## Eşyaları kendisi ekler (toplanabilirliği denemez), görev verene ışınlanır (yolda yürümez).

var o: Node3D
var sorun := 0
var gecen := 0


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
		_sorun("Hatice Elif görevini vermiyor")
	_isinlan(k.elif_x + 1.5, k.elif_z)
	await _kare(5)
	await _konusma()
	if int(o._bayrak.get("elf", 0)) != 2:
		_sorun("Elif bulunamıyor")
	await _konus(_npc("hatice"))
	await _konus(_npc("hatice"))
	if int(o._bayrak.get("elf", 0)) != 3 or int(o._bayrak.get("cmp", 0)) == 0:
		_sorun("Elif teslimi / Atlas sorusu ilerlemiyor")
	await _konus(_npc("cemal"))
	if int(o._bayrak.get("cem", 0)) != 1:
		_sorun("Cemal Amca ipucu vermiyor")
	await _konus(_npc("murat"))
	if int(o._bayrak.get("mZip", 0)) != 1:
		_sorun("Murat zıpkın vermiyor")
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


func _oyna() -> void:
	await _kare(20)
	await _konusma()
	o.zombi_yon.liste.filter(func(q): return not q.has("insan")).map(func(q): q["hp"] = 0.0)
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
	print("BOT OZET [%s] gecen=%d sorun=%d ana=%s" % [o.bolge, gecen, sorun, o.ana_gorev().get("t", "-")])
	get_tree().quit()
