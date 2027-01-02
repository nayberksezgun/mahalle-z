extends Node
## Eve ya da binaya girince odanın çevresi siyah kalmasın: kapının önündeki manzara bir kez çekilir, bulanık ve puslu olarak odanın arkasında durur.

var o: Node3D
var vp: SubViewport
var kam: Camera3D
var perde: MeshInstance3D
var mat: ShaderMaterial
var _ic := false
var _say := 0
var _yer := Vector2.INF
var _t := 0.0


func kur(oyun: Node3D) -> void:
	o = oyun
	mat = ShaderMaterial.new()
	mat.shader = preload("res://shaderlar/ic_arka.gdshader")
	mat.set_shader_parameter("parlak", 0.0)


func _kur() -> void:
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	vp.msaa_3d = Viewport.MSAA_DISABLED
	add_child(vp)
	kam = Camera3D.new()
	vp.add_child(kam)
	kam.current = true
	perde = MeshInstance3D.new()
	var q := QuadMesh.new()
	perde.mesh = q
	perde.material_override = mat
	perde.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	perde.position = Vector3(0, 0, -70)
	o.cam.add_child(perde)


func _process(dt: float) -> void:
	var ic: bool = o.ic and not Oturum.kapali(o.bolge) and not o.olu
	if ic != _ic or (ic and o.ic_orig != _yer):
		_ic = ic
		if perde != null:
			perde.visible = false
			mat.set_shader_parameter("parlak", 0.0)
		if not ic:
			return
		if vp == null:
			_kur()
		_yer = o.ic_orig
		_say = 3
		_t = 0.0
		return
	if not ic:
		return
	if _say > 0:
		_say -= 1
		if _say == 1:      # ağaçların görünürlüğü oturduktan sonra bir kare çek
			var b: Vector2 = o.get_viewport().get_visible_rect().size
			vp.size = Vector2i(maxi(96, int(b.x * 0.4)), maxi(96, int(b.y * 0.4)))
			kam.fov = o.cam.fov
			kam.keep_aspect = o.cam.keep_aspect
			kam.near = 0.3
			kam.far = 60.0
			var kc: float = o.kamera_carpan * 1.15
			kam.look_at_from_position(Vector3(_yer.x, 12.5 * kc, _yer.y + 10.5 * kc), Vector3(_yer.x, 0, _yer.y))
			vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		elif _say == 0:
			mat.set_shader_parameter("dis", vp.get_texture())
			perde.visible = true
			_t = 0.0
	_t -= dt
	if _t <= 0.0 and _say == 0:
		_t = 0.5
		var b: Vector2 = o.get_viewport().get_visible_rect().size
		var oran := b.x / maxf(1.0, b.y)
		var h: float = 2.0 * 70.0 * tan(deg_to_rad(o.cam.fov) * 0.5) * 1.04
		(perde.mesh as QuadMesh).size = Vector2(h * oran, h) if o.cam.keep_aspect == Camera3D.KEEP_HEIGHT else Vector2(h, h / oran)
		mat.set_shader_parameter("en_boy", oran)
		var g: float = clampf(o._gece(), 0.0, 1.0)
		mat.set_shader_parameter("pus", Color(0.52, 0.57, 0.58).lerp(Color(0.16, 0.22, 0.34), g))
		mat.set_shader_parameter("parlak", lerpf(0.92, 0.50, g))
