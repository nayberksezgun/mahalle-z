extends RefCounted
## Küçük parçacık efektleri (CPUParticles3D, tek seferlik). Kan/toz/kıvılcım.

static var _mat_cache := {}


static func _mat(renk: Color) -> StandardMaterial3D:
	var k := renk.to_html()
	if _mat_cache.has(k):
		return _mat_cache[k]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = renk
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_cache[k] = m
	return m


static func patla(o: Node3D, x: float, z: float, renk: Color, adet := 8, y := 0.9, hiz := 2.2, boyut := 0.07, omur := 0.45, yer := 6.0) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = true
	p.amount = adet
	p.lifetime = omur
	p.explosiveness = 1.0
	p.direction = Vector3(0, 1, 0)
	p.spread = 80.0
	p.initial_velocity_min = hiz * 0.4
	p.initial_velocity_max = hiz
	p.gravity = Vector3(0, -yer, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	var bm := BoxMesh.new()
	bm.size = Vector3(boyut, boyut, boyut)
	bm.material = _mat(renk)
	p.mesh = bm
	p.position = Vector3(x, y, z)
	o.add_child(p)
	o.get_tree().create_timer(omur + 0.3).timeout.connect(p.queue_free)


## Namlu alevi: birkaç karelik parlak küp yıldız, kıvılcım ve duman
static func namlu(o: Node3D, p: Vector3, yon: Vector3, boy := 1.0) -> void:
	var n := Node3D.new()
	o.add_child(n)
	n.position = p + yon * 0.05
	n.look_at_from_position(n.position, n.position + yon, Vector3.UP)
	n.rotate_object_local(Vector3.BACK, randf() * PI)
	for e in [[Vector3(0.05, 0.05, 0.34), Color(1.0, 0.95, 0.72), 0.14], [Vector3(0.22, 0.045, 0.1), Color(1.0, 0.74, 0.22), 0.05], [Vector3(0.045, 0.22, 0.1), Color(1.0, 0.62, 0.16), 0.05]]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = e[0] * boy
		bm.material = _mat(e[1])
		mi.mesh = bm
		mi.position.z = -e[2] * boy
		n.add_child(mi)
	o.get_tree().create_timer(0.055).timeout.connect(n.queue_free)
	patla(o, p.x + yon.x * 0.12, p.z + yon.z * 0.12, Color(0.75, 0.74, 0.7, 0.45), 4, p.y, 0.5, 0.07, 0.5, -0.7)


## Boş kovan sağa sekip düşer
static func kovan(o: Node3D, p: Vector3, yon: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.035, 0.035, 0.075)
	bm.material = _mat(Color("#d8a83a"))
	mi.mesh = bm
	o.add_child(mi)
	var yan := Vector3(-yon.z, 0, yon.x) * (0.45 + randf() * 0.3)
	var a := p - yon * 0.22
	var tw := mi.create_tween()
	tw.tween_method(func(u: float) -> void:
		mi.position = a + yan * u + Vector3(0, 0.55 * u - (a.y + 0.53) * u * u, 0)
		mi.rotation = Vector3(u * 9.0, u * 14.0, 0), 0.0, 1.0, 0.42)
	tw.tween_interval(1.2)
	tw.tween_callback(mi.queue_free)


## Uçan mermi izi: namludan hedefe hızla giden kısa parlak çizgi
static func mermi(o: Node3D, a: Vector3, b: Vector3, renk := Color(1.0, 0.9, 0.55), kalin := 0.035, uzun := 1.5, hiz := 85.0) -> void:
	var yol := a.distance_to(b)
	if yol < 0.05:
		return
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(kalin, kalin, 1.0)
	bm.material = _mat(renk)
	mi.mesh = bm
	o.add_child(mi)
	var yon := (b - a) / yol
	var ciz := func(bas: float) -> void:
		var son := maxf(0.0, bas - uzun)
		bas = minf(bas, yol)
		son = minf(son, yol)
		var l := maxf(0.02, bas - son)
		var orta := a + yon * (bas + son) * 0.5
		mi.look_at_from_position(orta, orta + yon, Vector3.UP if absf(yon.y) < 0.98 else Vector3.RIGHT)
		mi.scale = Vector3(1, 1, l)
	ciz.call(minf(uzun * 0.6, yol))
	var tw := mi.create_tween()
	tw.tween_method(ciz, minf(uzun * 0.6, yol), yol + uzun, (yol + uzun) / hiz)
	tw.tween_callback(mi.queue_free)


static func kan(o: Node3D, x: float, z: float, insan := false) -> void:
	patla(o, x, z, Color("#b02a22") if insan else Color("#6a2a1c"), 9, 1.0, 2.6, 0.065, 0.45, 9.0)
	if o.get("canli_yon") != null and randf() < 0.7:
		o.canli_yon.leke(x + randf_range(-0.45, 0.45), z + randf_range(-0.45, 0.45), 0.16 + randf() * 0.16, insan)


static func toz(o: Node3D, x: float, z: float) -> void:
	patla(o, x, z, Color(0.78, 0.72, 0.6, 0.7), 3, 0.08, 0.9, 0.09, 0.5, -0.6)


static func olum(o: Node3D, x: float, z: float, insan := false) -> void:
	patla(o, x, z, Color("#b02a22") if insan else Color("#5a2418"), 16, 0.8, 3.2, 0.09, 0.6, 8.0)
	patla(o, x, z, Color(0.6, 0.6, 0.58, 0.7), 5, 0.3, 1.2, 0.14, 0.7, -0.8)


static var _yay: ArrayMesh


## Savuruşun havada bıraktığı iz: öne doğru ince hilal. yon: +1 sağdan sola, -1 soldan sağa
static func savur(o: Node3D, p: Vector3, yaw: float, boy: float, yon: float, renk := Color(0.95, 0.96, 1.0), dik := false) -> void:
	if Oturum.ayar.get("dg", false):
		return
	if _yay == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n := 16
		for i in n:
			for e in [[i, 0], [i + 1, 0], [i + 1, 1], [i, 0], [i + 1, 1], [i, 1]]:
				var u := float(e[0]) / n
				var a := lerpf(-1.15, 1.15, u)
				var r := 1.0 if e[1] == 0 else lerpf(0.97, 0.60, sin(u * PI))
				st.set_color(Color(1, 1, 1, u * u * (1.0 if e[1] == 0 else 0.05)))
				st.add_vertex(Vector3(sin(a) * r, 0, cos(a) * r))
		_yay = st.commit()
	var mi := MeshInstance3D.new()
	mi.mesh = _yay
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(renk.r, renk.g, renk.b, 0.0)
	mi.material_override = m
	o.add_child(mi)
	mi.position = p
	var b := Basis(Vector3.UP, yaw)
	if dik:
		b = b * Basis(Vector3.BACK, PI * 0.5)
	mi.basis = b * Basis.from_scale(Vector3(boy * yon, boy, boy))
	var tw := mi.create_tween()
	tw.tween_property(m, "albedo_color:a", 0.62, 0.04)
	tw.tween_property(m, "albedo_color:a", 0.0, 0.13)
	tw.tween_callback(mi.queue_free)


## Darbe: isabet anında parlak çatal, vuruş yönüne saçılan kıvılcım
static func darbe(o: Node3D, x: float, z: float, yon: Vector2, agir := false, metal := false) -> void:
	if Oturum.ayar.get("dg", false):
		return
	var n := Node3D.new()
	o.add_child(n)
	n.position = Vector3(x - yon.x * 0.22, 1.02, z - yon.y * 0.22)
	n.rotation = Vector3(-0.85, 0, randf() * PI)
	var s := 1.35 if agir else 1.0
	for e in [[0.0, 0.46], [PI * 0.5, 0.30], [PI * 0.27, 0.18]]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(e[1] * s, 0.034 * s, 0.034)
		bm.material = _mat(Color(1.0, 0.90, 0.62))
		mi.mesh = bm
		mi.rotation.z = e[0]
		n.add_child(mi)
	var tw := n.create_tween()
	tw.tween_property(n, "scale", Vector3.ONE * 1.35, 0.035)
	tw.tween_property(n, "scale", Vector3.ONE * 0.05, 0.075)
	tw.tween_callback(n.queue_free)
	if metal or agir:
		patla(o, x, z, Color(1.0, 0.80, 0.38), 6, 1.0, 3.4, 0.04, 0.28, 7.0)


## Kesilen ağaçtan dökülen yaprak ve yonga
static func yaprak(o: Node3D, x: float, z: float, yere := false) -> void:
	for q in [[Color("#5d7a3c"), 9, 2.3], [Color("#8a9a52"), 5, 1.8]]:
		patla(o, x, z, q[0], int(q[1]) * (3 if yere else 1), q[2] if not yere else 0.9, 1.5 if not yere else 3.0, 0.085, 1.25, 1.9)
	patla(o, x, z, Color("#c9a064"), 6, 0.75, 2.4, 0.055, 0.5, 8.0)
