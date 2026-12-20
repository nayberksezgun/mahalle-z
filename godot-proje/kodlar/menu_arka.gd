extends SubViewportContainer
## Ana menü arka planı: sisli ormanda yeni voxel zombiler yavaşça kameraya doğru yürür (canlı 3D, video yok)
const KARAKTER := preload("res://kodlar/karakter.gd")

var _zombiler: Array = []
var _t := 0.0


func _ready() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	RenderingServer.global_shader_parameter_set("mz_player", Vector3(0, 0, 0))
	RenderingServer.global_shader_parameter_set("mz_fog_color", Vector3(0.20, 0.22, 0.19))
	RenderingServer.global_shader_parameter_set("mz_fog_near", 7.0)
	RenderingServer.global_shader_parameter_set("mz_fog_far", 24.0)
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_DISABLED
	add_child(vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.20, 0.22, 0.19)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.9, 0.92, 0.9)
	env.environment.fog_enabled = true
	env.environment.fog_light_color = Color(0.20, 0.22, 0.19)
	env.environment.fog_density = 0.035
	vp.add_child(env)
	var cam := Camera3D.new()
	cam.fov = 70
	vp.add_child(cam)
	cam.look_at_from_position(Vector3(0, 0.95, 1.0), Vector3(0, 1.0, -8))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	# zemin
	var yer := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(80, 80)
	yer.mesh = pm
	yer.position = Vector3(0, 0, -20)
	yer.material_override = _mat(Color(0.16, 0.21, 0.10))
	vp.add_child(yer)
	# ağaçlar (kutu gövde + kutu taç)
	for i in 22:
		var x := rng.randf_range(3.0, 11.0) * (1.0 if i % 2 == 0 else -1.0)
		var z := -rng.randf_range(3.0, 30.0)
		var g := Node3D.new()
		g.position = Vector3(x, 0, z)
		var tm := MeshInstance3D.new()
		var tb := BoxMesh.new()
		tb.size = Vector3(0.55, 2.4, 0.55)
		tm.mesh = tb
		tm.position.y = 1.2
		tm.material_override = _mat(Color(0.20, 0.13, 0.08))
		g.add_child(tm)
		var cm := MeshInstance3D.new()
		var cb := BoxMesh.new()
		var s := rng.randf_range(2.2, 3.2)
		cb.size = Vector3(s, rng.randf_range(1.6, 2.4), s)
		cm.mesh = cb
		cm.position.y = 3.0
		cm.material_override = _mat(Color(0.12, rng.randf_range(0.2, 0.3), 0.09))
		g.add_child(cm)
		vp.add_child(g)
	# zombiler
	for i in 8:
		var k: Node3D = KARAKTER.new()
		vp.add_child(k)
		k.ten = Color(0.5, 0.6, 0.4)
		k.sac = Color(0.1, 0.08, 0.06)
		k.kur("m" if rng.randf() < 0.5 else "f", "isz", true, true)
		k.yaw = 0.0
		var d := {"k": k, "spd": rng.randf_range(0.55, 0.95), "walk": rng.randf() * 6.0}
		_yerlestir(d, rng.randf_range(-13.0, -2.0))
		_zombiler.append(d)


func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func _yerlestir(d: Dictionary, z: float) -> void:
	var k: Node3D = d.k
	d["x"] = randf_range(-1.9, 1.9)
	d["z"] = z
	k.position = Vector3(d.x, 0, z)


func _process(dt: float) -> void:
	_t += dt
	for d in _zombiler:
		d.z += d.spd * dt
		d.walk += dt * 5.0 * d.spd
		var k: Node3D = d.k
		k.position = Vector3(d.x + sin(_t * 0.6 + d.walk) * 0.12, 0, d.z)
		k.move = 1.0
		k.walk = d.walk
		k.yaw = sin(_t * 0.4 + d.x) * 0.25
		k.poz()
		if d.z > -1.2:
			_yerlestir(d, -15.0)
