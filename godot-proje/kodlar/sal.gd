extends "res://kodlar/motor.gd"
## Dere inişi: Korkuteli'den Değirmendere'ye salla. Akıntı salı savurur, kayalar ve devrik ağaçlar kütük koparır,
## suda bekleyen zombiler salı tutar (sırıkla itilir). Sonunda küçük bir şelale. motor.gd'nin kumandası ve sayaçları kullanılır.

var _vx := 0.0
var _akin := 0.0
var _su: Array = []


func _silah() -> String:
	return "mizrak"


func _init() -> void:
	BOY = 520.0
	DURAK = [0.0, 170.0, 340.0]
	YARI = 4.1


func _tur() -> String:
	return "sal"


func _sahne(ad: String) -> void:
	super(ad)
	_tabela.visible = false
	for c in _dunya.get_children():
		if c is WorldEnvironment:
			_cevre = c.environment
	_kisi.position = Vector3(0, 0.4, 0.35)
	for i in 2:
		var ka: Mesh = Modeller._meshler_ham.get("yeniKaya_%d" % i)
		if ka != null:
			_dn["kaya%d" % i] = ka
	Modeller.glb_ekle("res://varliklar/kismet.glb")
	_bolum_kur()
	_ses.stream = load("res://varliklar/ses/amb_flow.mp3").duplicate()
	(_ses.stream as AudioStreamMP3).loop = true
	_ses.pitch_scale = 1.0
	_ses.play()
	# sondaki şelale: köpük çizgisi, altta daha alçak bir göl
	_kop = Node3D.new()
	_dunya.add_child(_kop)
	for i in 26:
		_kutu(Vector3(0.5, 0.16 + 0.12 * (i % 3), 0.5), Vector3(-5.4 + i * 0.43, 0.02, 0.2 + 0.25 * (i % 2)), _duz(Color("#dfeef0"), false), _kop)
	_kutu(Vector3(200, 0.4, 60), Vector3(0, 0.06, -31.0), _duz(Color("#4f8b94")), _kop)
	for i in 40:
		_kutu(Vector3(1.6, 0.05, 0.14), Vector3(_rng.randf_range(-22, 22), 0.29, -_rng.randf_range(2, 50)), _duz(Color("#a9d2d6"), false), _kop)
	for x in [-7.2, 7.2]:
		_kutu(Vector3(3.2, 1.6, 2.4), Vector3(x, 0.5, 0.4), _duz(Color("#77736a")), _kop)


func _bolum_kur() -> void:
	_rng.seed = 911
	_nes.clear()
	var s := 34.0
	while s < BOY - 24.0:
		var zor := s / BOY
		var r := _rng.randf()
		if r < 0.46:
			for i in 1 + int(_rng.randf() < 0.25 + zor * 0.5):
				_ekle("kaya", s + i * 1.4, _rng.randf_range(-4.2, 4.2), {"m": "kaya%d" % (_rng.randi() % 2), "b": _rng.randf_range(0.9, 1.35)})
		elif r < 0.58:      # devrik ağaç: bir yanı kapalı
			_ekle("kutuk", s, -2.7 if _rng.randf() < 0.5 else 2.7)
		elif r < 0.86:
			for i in 1 + _rng.randi() % (3 + int(zor * 2.0)):
				_ekle("zombi", s + i * 2.6, _rng.randf_range(-3.6, 3.6))
		else:
			_ekle("sandik", s, _rng.randf_range(-3.0, 3.0))
		s += lerpf(15.0, 9.5, zor)


func kur(oyun: Node3D, ad: String) -> void:
	super(oyun, ad)
	_ses.pitch_scale = 1.0
	_yazi.anchor_top = 0.13


func _giris() -> Array:
	return ["Yol çökmüş, kamyonet geçmez. Ama dere zaten oraya akıyor.", "Beş kütük, biraz ip… Tutar mı bilmem."]


func _basla_soz() -> String:
	return "TUTUN!"


func _son_soz() -> Array:
	return ["Sal dağıldı ama ben sağlamım." if can < 3 else "Salın yarısı hâlâ duruyor. Fena değil.", "Bacası tütüyor. Orada biri un öğütüyor."]


func _bitti_yaz() -> void:
	o._bayrak["salO"] = 1


func _sur_kare(dt: float) -> void:
	_saf = maxf(0.0, _saf - dt)
	var tam := lerpf(7.5, 11.5, clampf(yolu / BOY, 0.0, 1.0))
	hizi = move_toward(hizi, tam, dt * 3.0)
	yolu += hizi * dt
	if _sol or _sag:
		hx = clampf(hx + (float(_sag) - float(_sol)) * dt * 5.5, -YARI, YARI)
	_akin = sin(yolu * 0.045) * 1.1 + sin(yolu * 0.11 + 2.0) * 0.5      # akıntı yana çeker
	hx = clampf(hx + _akin * dt * 0.55, -YARI, YARI)
	if _vs > 0.0:
		_vs -= dt
		if not _vv and _vs < 0.25:
			_vv = true
			_isabet()
	if yolu > BOY - 45.0 and not has_meta("uy"):
		set_meta("uy", 1)
		_duyur("ŞELALE!", 2.0)
	for q in _nes:
		if q.has("ol") or q.n == null:
			continue
		var z: float = -(q.s - yolu)
		var dx: float = q.x - mx
		match str(q.t):
			"kaya":
				if z > -1.9 and z < 1.6 and absf(dx) < 0.75 + 0.62 * float(q.b) and _saf <= 0.0:
					_vurdu(1, signf(dx))
			"kutuk":
				if z > -1.7 and z < 1.5 and (dx > -2.9 and dx < 2.9) and _saf <= 0.0:
					_vurdu(1, signf(q.x))
			"zombi":
				if z > -10.0 and z < 0.0:
					q.x += signf(-dx) * minf(absf(dx), 0.55 * dt)
				if z > -1.9 and z < 1.6 and absf(dx) < 1.5:      # salın kenarına tutunur, sırıkla itilmezse çeker
					q.s = yolu + z * -1.0
					q["tut"] = float(q.get("tut", 0.0)) + dt
					hizi = maxf(4.5, hizi - dt * 9.0)
					if q.tut > 1.5:
						_vurdu(1, 0.0)
						_devir(q, signf(dx) if dx != 0.0 else 1.0, 0.4)
			"sandik":
				if z > -1.7 and z < 1.4 and absf(dx) < 1.35:
					q["ol"] = 9.0
					q.n.visible = false
					var g: Array = [["konserve", 2], ["bandaj", 1], ["odun", 6], ["civi", 6], ["demir", 3], ["ip", 2]][_rng.randi() % 6]
					ganimet[g[0]] = int(ganimet.get(g[0], 0)) + int(g[1])
					_duyur("+%d %s" % [g[1], str(o.ESYALAR[g[0]][0])], 0.8)
					Ses.cal("sandik", 0.8)
	if yolu > BOY:
		_asama = "son"
		_at = 0.0
		_yv = 1.2
		Ses.cal("adimSu", 1.0, 0.7)


func _vurdu(n: int, yn: float) -> void:
	_carp(n)
	hx = clampf(mx - yn * 1.7, -YARI, YARI)
	Ses.cal("bwood", 1.0)
	_patla(Vector3(mx, 0.3, -1.4), Color("#cfe6ea"), 16)


func _son_kare(dt: float) -> void:
	if _at < 2.3:
		_y += _yv * dt
		_yv += (-5.0 if not has_meta("su") else (0.24 - _y) * 26.0 - _yv * 4.0) * dt
		if _y < -0.42 and _yv < 0.0:
			_yv = 0.0
			if not has_meta("su"):
				set_meta("su", 1)
				_patla(Vector3(mx, -0.4, -1.0), Color("#dfeef0"), 46)
				Ses.cal("adimSu", 1.0, 0.6)
				_sar = 0.25
		yolu += hizi * dt * (0.8 if not has_meta("su") else 0.35)
		_kare(dt)
		return
	super(dt)


func _nesne(q: Dictionary) -> void:
	if q.t in ["zombi", "sandik"]:
		super(q)
		if q.t == "sandik":
			q.n.scale = Vector3.ONE * 0.9
		return
	if not q.has("x0"):
		q["x0"] = q.x
		q["s0"] = q.s
	var n := Node3D.new()
	_dunya.add_child(n)
	if q.t == "kaya":
		var m := MeshInstance3D.new()
		m.mesh = _dn[q.m]
		m.material_override = _mat(Color(0.72, 0.78, 0.8))
		m.scale = Vector3.ONE * float(q.b) * 1.15
		m.position.y = -0.12
		n.add_child(m)
		for i in 7:      # köpük
			var a := i * TAU / 7.0
			_kutu(Vector3(0.45, 0.05, 0.22), Vector3(cos(a) * float(q.b) * 1.05, 0.02, sin(a) * float(q.b) * 0.95), _duz(Color("#dfeef0"), false), n).rotation.y = -a
	else:
		var y := signf(q.x)
		for i in 4:      # köke doğru kalınlaşan gövde, ucunda dallar
			_kutu(Vector3(1.55, 0.46 + 0.07 * i, 0.46 + 0.07 * i), Vector3(y * (i - 1.4) * 1.5, 0.12, 0), _duz(Color("#6a4b30") if i % 2 == 0 else Color("#60432a")), n)
		for i in 5:
			_kutu(Vector3(0.7, 0.10, 0.10), Vector3(-y * (1.7 + 0.12 * i), 0.3 + 0.1 * (i % 3), -0.4 + 0.2 * i), _duz(Color("#7a5a39")), n).rotation = Vector3(0, 0.9 - 0.45 * i, 0.4)
		_kutu(Vector3(4.6, 0.05, 0.3), Vector3(0, 0.02, 0.5), _duz(Color("#dfeef0"), false), n)
	q.n = n


func _kare(dt: float) -> void:
	if _kop == null or _kisi == null:
		return
	for q in _seritler:
		for k in q[1].size():
			var y: Array = q[1][k]
			var z := 12.0 - fposmod(float(y[1]) - yolu, q[2])
			var gz: bool = yolu - z > BOY + 1.0 and absf(y[0]) < 24.0
			q[0].set_instance_transform(k, Transform3D(Basis(Vector3.UP, y[3]).scaled(Vector3.ONE * float(y[2])), Vector3(y[0], -30.0 if gz else 0.0, z)))
	_ufuk.position = Vector3(sin(_t * 0.12) * 1.5 - mx * 0.4, -0.1, -104.0 + yolu / BOY * 30.0)
	for q in _nes:
		var z: float = -(float(q.s) - yolu)
		if z < -95.0 or z > 9.0 or (q.has("ol") and float(q.ol) >= 2.0):
			if q.n != null:
				_birak(q)
			continue
		if q.n == null:
			_nesne(q)
		var n: Node3D = q.n
		if q.t == "zombi":
			if q.has("ol"):      # sırıkla itilen suya gömülür
				q.ol += dt
				q.x += float(q.vx) * dt * maxf(0.0, 1.0 - q.ol)
				n.poz()
				n.transform = Transform3D(Basis(Vector3.RIGHT, -minf(1.2, q.ol * 3.0)) * n.transform.basis, Vector3(q.x, -0.85 - q.ol * 0.9, z))
				continue
			n.yaw = atan2(mx - q.x, -z)
			n.walk += dt * 4.0
			n.move = 0.4
			n.lunge = 1.0 if z > -4.0 and absf(q.x - mx) < 2.4 else 0.0
			n.poz()
			n.position = Vector3(q.x, -0.80 + sin(_t * 2.0 + q.s0) * 0.05, z)
		elif q.t == "sandik":
			n.position = Vector3(q.x + sin(_t + q.s0) * 0.15, -0.10 + sin(_t * 2.2 + q.s0) * 0.06, z)
			n.rotation = Vector3(0.12, _t * 0.4, 0.1)
		else:
			n.position = Vector3(q.x, 0, z)
	_kop.position.z = -(BOY - yolu)
	_kop.visible = _kop.position.z > -110.0
	# sal: ağır, geç döner
	_vx = lerpf(_vx, (hx - mx) * 3.2, 1.0 - exp(-dt * 4.0))
	mx += _vx * dt
	var dl := sin(_t * 1.7) * 0.5 + sin(_t * 2.9) * 0.5
	_kamyonet.position = Vector3(mx, _y - 0.02 + dl * 0.06, 0)
	if _asama == "dus":
		_kamyonet.rotation = Vector3(0.1, minf(_at * 1.6, 1.2), minf(_at * 0.8, 0.5))
		_kamyonet.position.y -= minf(_at * 0.6, 0.5)
	else:
		_kamyonet.rotation = Vector3(sin(_t * 1.4) * 0.03 - (0.35 if _asama == "son" and not has_meta("su") and _yv < 0.0 else 0.0), lerpf(_kamyonet.rotation.y, -_vx * 0.11, minf(1.0, dt * 5.0)), sin(_t * 1.7) * 0.03 - _vx * 0.02)
	_kamyonet.visible = _saf <= 0.0 or _asama != "sur" or fmod(_t, 0.16) < 0.1
	_kisi.walk = _t * (1.6 + absf(_vx) * 0.5)
	_kisi.binek = "" if _vs > 0.0 else "sirik"
	_kisi.vt = 1.0 - _vs / 0.42 if _vs > 0.0 else -1.0
	_kisi.vtip = "yan"
	_kisi.vyon = _vyon
	var kp: Vector3 = _kisi.position
	_kisi.poz()
	_kisi.position = kp
	_sar = maxf(0.0, _sar - dt)
	var sr := Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), 0) * _sar * 0.35
	_cam.position = Vector3(mx * 0.55 - 0.3, 4.4 + _y * 0.7, 7.4) + sr
	_cam.look_at(Vector3(mx * 0.7, 1.4 + _y * 0.7, -8.0))
	_cam.rotation.z += sin(_t * 1.7) * 0.008
	Oturum.kamera_oran(_cam, 50.0)
	if _ses.playing:
		_ses.volume_db = lerpf(_ses.volume_db, -4.0, minf(1.0, dt * 2.0))
