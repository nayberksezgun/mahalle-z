extends Node
## Sokak lambaları: yerleri veri/lambalar.json (uretim-araclari/lamba_yerlestir.py), modeller ek_objeler.glb.
## Işıkları tek bir haritaya çizilir (R sabit, G/B titreyen), gölgelendirici tek okumayla hepsini aydınlatır:
## lamba sayısı artsa da telefona yük binmez.
const PX := 4            # ışık haritası: piksel/metre
const PAY := 8           # haritanın dışına taşan pay (gölgelendiricideki 8.0 ve 16.0 ile aynı)
const YAR := 5.4         # ışık yarıçapı
const UC := [Vector3(0, 3.12, 0.80), Vector3.ZERO, Vector3(0, 2.27, 0.55), Vector3.ZERO, Vector3(0, 3.28, 0.0)]   # ampulün yeri (modele göre)

var o: Node3D
var liste: Array = []    # {x, z, m, i, uc}
var _s := [1.0, 1.0]     # iki titreme ritminin parlaklığı
var _hedef := [1.0, 1.0]
var _t := [0.6, 1.9]
var _is := [0, 0]
var _rng := RandomNumberGenerator.new()
var _tx: ImageTexture
var _par: Array = []     # ampul ve hale çizimleri


func kur(oyun: Node3D) -> void:
	o = oyun
	RenderingServer.global_shader_parameter_set("mz_lamb", Vector4.ZERO)
	RenderingServer.global_shader_parameter_set("mz_lambN", 0.0)
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://veri/lambalar.json"))
	if not (d is Dictionary) or not d.has(o.bolge) or not Modeller.var_mi("lamba_0"):
		return
	_rng.randomize()
	var gr := {}
	for l in d[o.bolge]:
		if not o.bos_mu(l[0], l[1], 0.45):   # oyuncunun yapısı ya da çit gelmiş: lamba koyma
			continue
		var t := Transform3D(Basis(Vector3.UP, l[2]), Vector3(l[0], 0, l[1]))
		o._gruba(gr, "adLamba" if int(l[3]) == 4 else "lamba_%d" % int(l[3]), t, Color.WHITE)
		o.engel[floori(l[1] * 2.0) * o.R2 + floori(l[0] * 2.0)] = 1
		liste.append({"x": float(l[0]), "z": float(l[1]), "m": int(l[3]), "i": int(l[4]), "mh": int(l[5]) if l.size() > 5 else -1, "uc": t * (UC[int(l[3])] as Vector3), "t": t})
	if o.bolge == "sessiz_vadi":   # köprünün iki ucundaki asılı fenerler
		var B: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://veri/sessiz_vadi_nehir.json")).B
		var kt := Transform3D(Basis(Vector3.UP, float(B.yaw)), Vector3(float(B.x), 0, float(B.z)))
		for p in [Vector3(2.05, 1.45, -6.75), Vector3(-2.05, 1.45, 6.85)]:
			liste.append({"x": (kt * p).x, "z": (kt * p).z, "m": 2, "i": 1, "uc": kt * p, "t": Transform3D(kt.basis, kt * p)})
	o._gruplari_kur(gr)
	_isik_haritasi()
	_parilti()


## Oyun sırasında gelen lambalar (kamp_buyume.gd): ışık haritası yenilenir
func ekle(L: Array) -> void:
	var eski := liste
	liste = L
	_parilti()
	liste = eski + L
	_isik_haritasi()


## Korkuteli panoları: bir mahallenin lambaları (yenile() ile çizilir)
func mahalle(m: int, acik: bool) -> void:
	for l in liste:
		if int(l.get("mh", -1)) == m:
			l.i = 1 if acik else 0


func yenile() -> void:
	for n in _par:
		if is_instance_valid(n):
			n.queue_free()
	_par.clear()
	_isik_haritasi()
	_parilti()


## Trafo çalıştı: sönük ve titreyen bütün lambalar yanar
func elektrik() -> void:
	var sonuk := liste.filter(func(l): return l.i != 1)
	if sonuk.is_empty():
		return
	var tum := liste
	for l in sonuk:
		l.i = 1
	liste = sonuk
	_parilti()
	liste = tum
	_isik_haritasi()


## Her lambanın yerdeki ışığı: ampulün altında parlak, dışa doğru yumuşakça söner
func _isik_haritasi() -> void:
	var n := (int(o.veri.N) + PAY * 2) * PX
	var b := PackedByteArray()
	b.resize(n * n * 3)
	for l in liste:
		if l.i == 0:
			continue
		var k: int = [0, 0, 1, 2][l.i]
		var c := Vector2(l.uc.x + PAY, l.uc.z + PAY) * PX
		var r := int(YAR * PX)
		for j in range(maxi(0, int(c.y) - r), mini(n, int(c.y) + r + 1)):
			for i in range(maxi(0, int(c.x) - r), mini(n, int(c.x) + r + 1)):
				var u := Vector2(i + 0.5 - c.x, j + 0.5 - c.y).length() / r
				if u >= 1.0:
					continue
				var a := (1.0 - u * u)
				a = a * a * (0.62 + 0.38 * (1.0 - u))
				var q := (j * n + i) * 3 + k
				b[q] = mini(255, b[q] + int(a * 235.0))
	var tx := ImageTexture.create_from_image(Image.create_from_data(n, n, false, Image.FORMAT_RGB8, b))
	_tx = tx   # doku bırakılırsa ışık kaybolur
	RenderingServer.global_shader_parameter_set("mz_lambT", tx)
	RenderingServer.global_shader_parameter_set("mz_lambN", float(o.veri.N))


## Ampul, hale ve ışık huzmesi: hepsi tek çizim
func _parilti() -> void:
	var yanan := liste.filter(func(l): return l.i > 0)
	if yanan.is_empty():
		return
	for tip in 2:   # 0 ampul + huzme (modelle döner), 1 hale (kameraya bakar)
		var v := PackedVector3Array()
		var u := PackedVector2Array()
		var u2 := PackedVector2Array()
		var ix := PackedInt32Array()
		if tip == 1:
			for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				v.append(Vector3(q.x, q.y, 0) * 0.95)
				u.append(q * 0.5 + Vector2(0.5, 0.5))
				u2.append(Vector2(1, 0))
			ix.append_array([0, 1, 2, 0, 2, 3])
		else:
			for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				v.append(Vector3(q.x * 0.10, 0.0, q.y * 0.17))
				u.append(Vector2.ZERO)
				u2.append(Vector2(0, 1))
			ix.append_array([0, 1, 2, 0, 2, 3])
			var ALT := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
			for k in 4:
				var a: Vector2 = ALT[k]
				var c: Vector2 = ALT[(k + 1) % 4]
				var t := v.size()
				v.append_array([Vector3(a.x * 0.11, 0, a.y * 0.18), Vector3(c.x * 0.11, 0, c.y * 0.18), Vector3(c.x * 0.95, -2.2, c.y * 1.0), Vector3(a.x * 0.95, -2.2, a.y * 1.0)])
				u.append_array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
				for e in 4:
					u2.append(Vector2.ZERO)
				ix.append_array([t, t + 1, t + 2, t, t + 2, t + 3])
		var ar := []
		ar.resize(Mesh.ARRAY_MAX)
		ar[Mesh.ARRAY_VERTEX] = v
		ar[Mesh.ARRAY_TEX_UV] = u
		ar[Mesh.ARRAY_TEX_UV2] = u2
		ar[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
		var mt := ShaderMaterial.new()
		mt.shader = preload("res://shaderlar/lamba.gdshader")
		mt.render_priority = 3
		m.surface_set_material(0, mt)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = m
		mm.instance_count = yanan.size()
		for k in yanan.size():
			var l: Dictionary = yanan[k]
			mm.set_instance_transform(k, Transform3D(l.t.basis if tip == 0 else Basis.IDENTITY, l.uc))
			mm.set_instance_color(k, [Color.BLACK, Color(1, 0, 0), Color(0, 1, 0), Color(0, 0, 1)][l.i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		o.add_child(mi)
		_par.append(mi)


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("mz_lamb", Vector4.ZERO)


func _process(dt: float) -> void:
	if liste.is_empty():
		return
	var g := smoothstep(0.12, 0.45, o._gece())
	if o.ic or g <= 0.0:
		RenderingServer.global_shader_parameter_set("mz_lamb", Vector4.ZERO)
		return
	for k in 2:
		_t[k] -= dt
		if _t[k] <= 0.0:
			_ritim(k)
		_s[k] = lerpf(_s[k], _hedef[k], 1.0 - exp(-dt * 26.0))
	RenderingServer.global_shader_parameter_set("mz_lamb", Vector4(g, g * _s[0], g * _s[1], g))


## Bozuk ampul: uzun süre yanar, birkaç kez kırpışır, bazen bir süre söner
func _ritim(k: int) -> void:
	if _is[k] > 0:
		_is[k] -= 1
		var yan: bool = _is[k] % 2 == 0
		_hedef[k] = 1.0 if yan else _rng.randf_range(0.10, 0.38)
		_t[k] = _rng.randf_range(0.20, 0.44) if yan else _rng.randf_range(0.13, 0.24)   # saniyede 3'ten az: göz yormasın
		if _is[k] == 0:
			_t[k] = _rng.randf_range(1.2, 4.6)
			if _rng.randf() < 0.28:   # bir süre sönük kalsın, sonra yine kırpışarak yansın
				_hedef[k] = 0.05
				_t[k] = _rng.randf_range(0.7, 1.8)
	else:
		_is[k] = [2, 4, 4, 6][_rng.randi() % 4]
