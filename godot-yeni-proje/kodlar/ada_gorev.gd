extends Node3D
## Burgaz Adası görevleri (HIKAYE-parseller.md, 10. parsel): iskele > adayı tara > sıcak ızgaralar > Aya Yani > halat > çan > kurna.
## _bayrak.ada: 0 iskeleyi temizle · 1 üç yeri ara · 2 üç ızgara · 3 kiliseyi temizle · 4 halat · 5 çan · 6 çan çaldı, dayan · 7 kurna açık (Ana Merkez, tesis_gorev.gd) · 8 Atlas’la çıkıldı · 9 final (final.gd)
const EFEKT := preload("res://kodlar/efekt.gd")
const DAYAN := 40.0        # çan çaldıktan sonra kurnanın kayma süresi
var o: Node3D
var yer := {}
var _t := 0.0
var _gen := 0.0
var _bitis := 0.0


func b() -> int:
	return int(o._bayrak.get("ada", 0))


func _v(k: String) -> Vector2:
	return Vector2(yer[k][0], yer[k][1])


func acik() -> bool:
	return o._bayrak.has("su_bitti") or Oturum.hizli


func kur(oyun: Node3D) -> void:
	o = oyun
	yer = o.veri.adlar
	var ya: Vector2 = _v("adYani")
	yer["can"] = [ya.x - 3.1, ya.y + 1.0]
	yer["halat"] = [yer.adKulup[0] - 3.4, yer.adKulup[1] + 1.6]
	for q in [["pano", "PANO", 1.6], ["posta", "POSTA KUTUSU", 1.4], ["sadirvan", "ŞADIRVAN", 2.1]]:
		_olay(q[0], 1, q[1], q[2], _bak.bind(q[0]))
	for i in 3:
		_olay("izgara%d" % i, 2, "IZGARA", 1.9, _izgara.bind("izgara%d" % i))
		_buhar(_v("izgara%d" % i))
	_olay("halat", 4, "HALATI AL", 1.8, func() -> void:
		Ses.cal("pick", 0.9)
		_ilerle(5, "Halat alındı", "Aya Yani’nin çanına bağla."))
	_olay("can", 5, "ÇANI ÇAL", 1.8, _can)
	yer["kurna"] = [ya.x, ya.y + 1.9]
	_olay("kurna", 7, "SARNICA İN", 2.0, func() -> void: o._bolgeye_git("tesis", 0.0, 0.0, 0.0, -1.0, true))
	_olay("can", 4, "KESİK İP", 1.8, func() -> void: o.ipucu("Çanın ipi kesilmiş. Sağlam bir halat lazım."))


func _olay(k: String, asama: int, yazi: String, r: float, fn: Callable) -> void:
	var p := _v(k)
	var q := {"id": "ada_" + k, "x": p.x, "z": p.y, "r": 0.0, "fn": fn, "lab": func() -> String: return yazi if b() == asama and acik() and not o._bayrak.has("ada_" + k) else ""}
	q["r0"] = r
	o.ix_liste.append(q)


func _ilerle(n: int, baslik: String, alt := "") -> void:
	o._bayrak["ada"] = n
	o.hud.duyur(baslik, alt, 3.4)
	Ses.cal("gorevYeni", 0.8)
	o.kaydet()


func _konus(l: Array, son := Callable()) -> void:
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(l, func() -> void:
		o.get_tree().paused = false
		if son.is_valid():
			son.call())


func _kalan(on: String, l: Array) -> Array:
	return l.filter(func(k): return not o._bayrak.has(on + k))


func gorev() -> Dictionary:
	var p := func(v: Vector2) -> Array: return [v.x, v.y]
	var en := func(l: Array) -> Array:
		var bd := INF
		var c := Vector2.ZERO
		for k in l:
			var d := _v(k).distance_to(Vector2(o.px, o.pz))
			if d < bd:
				bd = d
				c = _v(k)
		return p.call(c)
	if not acik():
		return {"t": "Burgaz Adası", "h": "Sessiz bir ada. Fazla sessiz."}
	match b():
		0: return {"t": "İskeleyi temizle", "h": "Rıhtımda dolaşanlar var. Kalan: %d" % _sag().size(), "p": [149.0, 88.0]}
		1:
			var l := _kalan("ada_", ["pano", "posta", "sadirvan"])
			return {"t": "Adayı tara (%d/3)" % (3 - l.size()), "h": "Muhtarlığın panosu, PTT’nin posta kutusu, caminin şadırvanı. Adalılar bir şey görmüş olmalı.", "p": en.call(l)}
		2:
			var l := _kalan("ada_", ["izgara0", "izgara1", "izgara2"])
			return {"t": "Sıcak ızgaralar (%d/3)" % (3 - l.size()), "h": "Bahçelerde, üstünden buhar çıkan demir ızgaraları bul.", "p": en.call(l)}
		3: return {"t": "Aya Yani Kilisesi", "h": "Bütün borular kilisenin altına gidiyor. Çevresini temizle. Kalan: %d" % _sag().size(), "p": p.call(_v("adYani") + Vector2(0, 2.4))}
		4: return {"t": "Çanın ipi", "h": "İp kesilmiş. Su Sporları Kulübü’nde yelken halatı olmalı.", "p": p.call(_v("halat"))}
		5: return {"t": "Çanı çal", "h": "Halatı kulenin dibinden bağla. Sesi bütün ada duyacak, hazır ol.", "p": p.call(_v("can"))}
		6: return {"t": "Dayan", "h": "Kurna kayıyor. %d saniye." % ceili(_bitis), "p": p.call(_v("adYani") + Vector2(0, 2.4))}
		7: return {"t": "Sarnıca in", "h": "Vaftiz kurnasının altı açıldı. Aşağıdan makine kokan bir hava geliyor.", "p": p.call(_v("adYani") + Vector2(0, 2.4))}
		8: return {"t": "Atlas", "h": "Kardeşin yanında. Onunla konuş.", "p": [atlas.get("x", o.px), atlas.get("z", o.pz)]}
	return {"t": "Son tekne", "h": "Tarkan Kaptan rıhtımda bekliyor.", "p": [164.2, 86.5]}


func _sag() -> Array:
	return o.zombi_yon.liste.filter(func(q): return q.has("adaG"))


func _dogur(m: Vector2, n: int, r0: float, r1: float, kos := false) -> void:
	for i in n:
		for d in 40:
			var a := randf() * TAU
			var u := randf_range(r0, r1)
			var x := m.x + cos(a) * u
			var z := m.y + sin(a) * u
			if x > 2.0 and z > 2.0 and x < 190.0 and z < 190.0 and o.bos_mu(x, z, 0.4) and not o.denizde(x, z) and o._acik_alan(x, z):
				var q: Dictionary = o.zombi_yon.yarat(x, z)
				q["adaG"] = 1
				q["kal"] = 1
				q["ch"] = kos
				break


func _bak(k: String) -> void:
	Ses.cal("paper", 0.8)
	var l: Array = {
		"pano": [["MUHTARIN NOTU", "“Gece yer titrerse pencere açmayın. Bizde elektrik üç yıldır yok, ama toprağın altında hep var.”"]],
		"posta": [["GİTMEMİŞ MEKTUP", "“Anne, bahçedeki demir ızgaradan sıcak hava geliyor. Kar yağınca adanın bütün kedileri orada yatıyor.”"]],
		"sadirvan": [["İMAMIN NOTU", "“Kilisenin çanı o geceden beri susuyor. Papaz efendi ipi kendi eliyle kesti, ‘Bir daha açılmasın’ dedi.”"]],
	}[k]
	_konus(l, func() -> void:
		o._bayrak["ada_" + k] = 1
		o.xp_ekle(60)
		if _kalan("ada_", ["pano", "posta", "sadirvan"]).is_empty():
			_konus([["SEN", "Sıcak hava… Aşağıda çalışan bir şey var. Izgaraları bulmalıyım."]], func() -> void: _ilerle(2, "Yeni görev", "Sıcak ızgaralar"))
		else:
			o.kaydet())


func _izgara(k: String) -> void:
	Ses.cal("bmetal", 0.7)
	o._bayrak["ada_" + k] = 1
	o.xp_ekle(80)
	var y := _v("adYani") - _v(k)
	var yon := ("doğuya" if y.x > 0.0 else "batıya") if absf(y.x) > absf(y.y) else ("güneye" if y.y > 0.0 else "kuzeye")
	var kalan := _kalan("ada_", ["izgara0", "izgara1", "izgara2"])
	_konus([["SEN", "Boru %s dönüyor. Aşağıdan uğultu geliyor." % yon]] + ([["SEN", "Üçü de aynı yere bakıyor: gri kubbeye. Aya Yani’ye."]] if kalan.is_empty() else []), func() -> void:
		if kalan.is_empty():
			_ilerle(3, "Yeni görev", "Aya Yani Kilisesi")
			_dogur(_v("adYani") + Vector2(0, 4), 8, 1.5, 9.0)
		else:
			o.kaydet())


func _can() -> void:
	o._bayrak["ada"] = 6
	_bitis = DAYAN
	_gen = 1.5
	o.kilit = true
	o.kam_hedef = _v("adYani") + Vector2(-2.0, -1.0)
	for i in 3:
		Ses.cal("kuleCani", 1.0)
		o.sarsinti = 0.06
		await get_tree().create_timer(1.5, false).timeout
	o.kam_hedef = Vector2.INF
	o.kilit = false
	for q in o.zombi_yon.liste:   # bütün ada kiliseye döner
		if not q.has("insan"):
			q["ch"] = true
	o.gurultu_t = 6.0
	o.hud.duyur("Çan çaldı", "Bütün ada duydu. Kurna kayana kadar dayan.", 3.6)


func _buhar(p: Vector2) -> void:
	var c := CPUParticles3D.new()
	var m := QuadMesh.new()
	m.size = Vector2(0.34, 0.34)
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.albedo_color = Color(0.86, 0.90, 0.92, 0.30)
	mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.material = mt
	c.mesh = m
	c.amount = 14
	c.lifetime = 2.6
	c.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	c.emission_box_extents = Vector3(0.45, 0.02, 0.45)
	c.direction = Vector3(0.15, 1, 0)
	c.spread = 12.0
	c.gravity = Vector3.ZERO
	c.initial_velocity_min = 0.5
	c.initial_velocity_max = 0.9
	c.scale_amount_min = 0.6
	c.scale_amount_max = 1.5
	c.position = Vector3(p.x, 0.45, p.y)
	o.add_child(c)


## Ana Merkez'den çıkan Atlas: adada oyuncuyu izler
var atlas := {}


func _atlas_kur() -> void:
	if o._bayrak.has("bitti"):   # finalden sonra adada değil
		return
	var k: Node3D = load("res://kodlar/karakter.gd").new()
	o.add_child(k)
	k.kur("m", "siv")
	k._yeni_yol_tak("res://varliklar/karakterler/npc_atlas_e.glb")
	atlas = {"k": k, "x": o.px + 1.2, "z": o.pz + 0.4}
	var q := {"id": "ada_atlas", "x": 0.0, "z": 0.0, "r": 0.0, "r0": 1.9, "lab": func() -> String: return "ATLAS" if b() == 8 else "", "fn": func() -> void:
		_konus([["ATLAS", "Üç yıldır ilk kez rüzgâr değdi yüzüme."], ["ATLAS", "Belgeler sende. Korur bizi bırakmaz, kampı da bırakmaz."], ["SEN", "O zaman hepsini alıp gideceğiz. Tarkan’ın teknesiyle."], ["ATLAS", "Kaç kişi sığar?"], ["SEN", "Sığdırırız."]], func() -> void: _ilerle(9, "Rıhtıma in", "Tarkan Kaptan bekliyor."))}
	o.ix_liste.append(q)
	atlas["q"] = q


func _atlas_kare(dt: float) -> void:
	if atlas.is_empty() or o.ic:
		return
	var k: Node3D = atlas.k
	var d := Vector2(o.px - atlas.x, o.pz - atlas.z)
	k.move = 0.0
	if d.length() > 2.3:
		o.zombi_yon._yol_iste = true
		var y: Vector2 = o.zombi_yon.yol(atlas.x, atlas.z)
		if y == Vector2.ZERO:
			y = d.normalized()
		var h: Vector2 = y * (4.4 if d.length() > 5.0 else 2.8) * dt
		if o.bos_mu(atlas.x + h.x, atlas.z, 0.2):
			atlas.x += h.x
		if o.bos_mu(atlas.x, atlas.z + h.y, 0.2):
			atlas.z += h.y
		k.walk += dt * 11.0
		k.move = 1.0
		k.yaw = lerp_angle(k.yaw, atan2(y.x, y.y), 1.0 - exp(-dt * 10.0))
		if d.length() > 24.0:
			atlas.x = o.px + 1.0
			atlas.z = o.pz
	else:
		k.yaw = lerp_angle(k.yaw, atan2(d.x, d.y), 1.0 - exp(-dt * 8.0))
	atlas.q.x = atlas.x
	atlas.q.z = atlas.z
	k.position = Vector3(atlas.x, 0, atlas.z)
	k.poz()


var _hazir := false


func _process(dt: float) -> void:
	if o == null or o.npc_yon == null or get_tree().paused or o.olu:
		return
	if not _hazir:
		_hazir = true
		if acik():
			if b() == 6:   # kayıt dayanma sırasında kalmış: çan yeniden çalınır
				o._bayrak["ada"] = 5
			elif b() == 0:
				_dogur(Vector2(148, 89), 6, 2.0, 9.0)
			elif b() == 3:
				_dogur(_v("adYani") + Vector2(0, 4), 8, 1.5, 9.0)
			elif b() >= 8:
				_atlas_kur()
	_atlas_kare(dt)
	for q in o.ix_liste:
		if str(q.id).begins_with("ada_"):
			q["r"] = q.r0 if str(q.lab.call()) != "" else 0.0
	if not acik() or o.ic:
		return
	_t += dt
	match b():
		0:
			if _t > 1.0 and _sag().is_empty():
				o.xp_ekle(120)
				_ilerle(1, "Yeni görev", "Adayı tara")
		3:
			if _t > 1.0 and _sag().is_empty():
				o.xp_ekle(160)
				_konus([["SEN", "Kapı açık, içerisi boş. Çanın ipi kesilmiş. Papaz efendinin işi."]], func() -> void: _ilerle(4, "Yeni görev", "Çanın ipi"))
		6:
			if o.kilit:
				return
			_bitis -= dt
			_gen -= dt
			if _gen <= 0.0 and _bitis > 6.0 and _sag().size() < 9:
				_gen = 4.2
				_dogur(Vector2(o.px, o.pz), 2, 11.0, 16.0, true)
			if _bitis <= 0.0:
				for q in _sag():
					q.erase("adaG")
					q.erase("kal")
				Ses.cal("agirKapi", 1.0)
				o.sarsinti = 0.12
				o.xp_ekle(400)
				_konus([["SEN", "Taş taşa sürtündü. Vaftiz kurnası kaydı."], ["SEN", "Aşağıdan serin bir hava geliyor. Makine kokuyor."]], func() -> void: _ilerle(7, "Kurna açıldı", "Kilisenin altında bir merdiven var."))
