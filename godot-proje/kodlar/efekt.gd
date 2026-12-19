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


static func kan(o: Node3D, x: float, z: float, insan := false) -> void:
	patla(o, x, z, Color("#b02a22") if insan else Color("#6f8a3a"), 7, 1.0, 2.4, 0.07, 0.4, 9.0)


static func toz(o: Node3D, x: float, z: float) -> void:
	patla(o, x, z, Color(0.78, 0.72, 0.6, 0.7), 3, 0.08, 0.9, 0.09, 0.5, -0.6)


static func olum(o: Node3D, x: float, z: float, insan := false) -> void:
	patla(o, x, z, Color("#b02a22") if insan else Color("#587a30"), 16, 0.8, 3.2, 0.09, 0.6, 8.0)
	patla(o, x, z, Color(0.6, 0.6, 0.58, 0.7), 5, 0.3, 1.2, 0.14, 0.7, -0.8)
