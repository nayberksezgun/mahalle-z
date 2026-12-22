extends Node3D
## Küplerden kamp ateşi: titreyen alev, kıvılcım ve duman. Uzaktakiler çizilmez.
static var _kup: BoxMesh
static var _isik_mat: StandardMaterial3D
static var _duman_mat: StandardMaterial3D
var olcek := 1.0


static func _hazirla() -> void:
	if _kup != null:
		return
	_kup = BoxMesh.new()
	_kup.size = Vector3.ONE * 0.15
	_isik_mat = StandardMaterial3D.new()
	_isik_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_isik_mat.vertex_color_use_as_albedo = true
	_duman_mat = _isik_mat.duplicate()
	_duman_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA


func _parca(adet: int, omur: float, mat: Material, renk: Array, yer: Array) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = adet
	p.lifetime = omur
	p.preprocess = omur
	p.mesh = _kup
	p.material_override = mat
	p.local_coords = true
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.direction = Vector3.UP
	p.gravity = Vector3.ZERO
	var g := Gradient.new()
	g.colors = PackedColorArray(renk)
	g.offsets = PackedFloat32Array(yer)
	p.color_ramp = g
	add_child(p)
	return p


static func _egri(noktalar: Array) -> Curve:
	var c := Curve.new()
	for n in noktalar:
		c.add_point(Vector2(n[0], n[1]))
	return c


func _ready() -> void:
	_hazirla()
	scale = Vector3.ONE * olcek
	var a := _parca(18, 0.75, _isik_mat, [Color("#fff0a0"), Color("#ffc23a"), Color("#f2741a"), Color("#a52a0c")], [0.0, 0.25, 0.65, 1.0])
	a.emission_sphere_radius = 0.13
	a.spread = 9.0
	a.initial_velocity_min = 0.6
	a.initial_velocity_max = 1.25
	a.scale_amount_min = 0.8
	a.scale_amount_max = 1.5
	a.scale_amount_curve = _egri([[0.0, 0.9], [0.25, 1.0], [1.0, 0.12]])
	a.angle_max = 90.0
	var k := _parca(5, 1.5, _isik_mat, [Color("#ffd76a"), Color("#ff8a2a")], [0.0, 1.0])
	k.emission_sphere_radius = 0.16
	k.spread = 26.0
	k.initial_velocity_min = 0.9
	k.initial_velocity_max = 1.7
	k.scale_amount_min = 0.18
	k.scale_amount_max = 0.3
	k.scale_amount_curve = _egri([[0.0, 1.0], [0.8, 0.8], [1.0, 0.0]])
	var d := _parca(6, 2.6, _duman_mat, [Color(0.3, 0.29, 0.28, 0.0), Color(0.34, 0.33, 0.32, 0.3), Color(0.4, 0.4, 0.4, 0.0)], [0.0, 0.3, 1.0])
	d.position.y = 0.55
	d.emission_sphere_radius = 0.08
	d.spread = 8.0
	d.initial_velocity_min = 0.45
	d.initial_velocity_max = 0.7
	d.scale_amount_min = 1.0
	d.scale_amount_max = 1.7
	d.scale_amount_curve = _egri([[0.0, 0.5], [1.0, 1.5]])


## Oyuncudan uzaksa durdur
func yakin(px: float, pz: float) -> void:
	var g := absf(global_position.x - px) < 14.0 and global_position.z - pz < 11.0 and pz - global_position.z < 24.0
	if g != visible:
		visible = g
		for c in get_children():
			c.emitting = g
