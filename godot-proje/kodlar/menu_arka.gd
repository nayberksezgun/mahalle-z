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
	# arka plan: çizilmiş orman/bina resmi (cover), üstünde canlı 3D zombiler
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_DISABLED
	add_child(vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.62, 0.7, 0.78)
	vp.add_child(env)
	var cam := Camera3D.new()
	cam.fov = 70
	vp.add_child(cam)
	cam.look_at_from_position(Vector3(-1.6, 0.95, 1.0), Vector3(0.2, 0.95, -8))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	# zombiler
	for i in 8:
		var k: Node3D = KARAKTER.new()
		vp.add_child(k)
		k.ten = Color(0.5, 0.6, 0.4)
		k.sac = Color(0.1, 0.08, 0.06)
		k.kur("m" if rng.randf() < 0.5 else "f", "isz", true, true)
		k.yaw = 0.0
		var gm := MeshInstance3D.new()
		var gq := QuadMesh.new()
		gq.size = Vector2(1.1, 0.7)
		gm.mesh = gq
		gm.rotation.x = -PI / 2
		var gmat := StandardMaterial3D.new()
		gmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		gmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var gg := Gradient.new()
		gg.colors = PackedColorArray([Color(0, 0, 0, 0.6), Color(0, 0, 0, 0.0)])
		var gt := GradientTexture2D.new()
		gt.gradient = gg
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(1.0, 0.5)
		gmat.albedo_texture = gt
		gm.material_override = gmat
		vp.add_child(gm)
		var d := {"g": gm, "k": k, "spd": rng.randf_range(0.55, 0.95), "walk": rng.randf() * 6.0}
		_yerlestir(d, rng.randf_range(-13.0, -2.0))
		_zombiler.append(d)


func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func _yerlestir(d: Dictionary, z: float) -> void:
	var k: Node3D = d.k
	d["x"] = randf_range(-1.2, 1.4)
	d["z"] = z
	k.position = Vector3(d.x, 0, z)


func _process(dt: float) -> void:
	_t += dt
	for d in _zombiler:
		d.z += d.spd * dt
		d.walk += dt * 9.0 * d.spd
		var k: Node3D = d.k
		k.position = Vector3(d.x, absf(sin(d.walk)) * 0.04, d.z)
		(d.g as Node3D).position = Vector3(d.x, 0.01, d.z)
		k.move = 1.0
		k.walk = d.walk
		k.yaw = sin(_t * 0.4 + d.x) * 0.25
		k.poz()
		if d.z > -1.2:
			_yerlestir(d, -15.0)
