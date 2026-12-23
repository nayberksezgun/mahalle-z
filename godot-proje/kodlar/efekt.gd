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
