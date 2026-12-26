extends MeshInstance3D
## Yakın dövüşte silahın havada bıraktığı iz: silah ucunun geçtiği yerlerden ince, sönen şerit.
const OMUR := 0.13
var k: Node3D            # karakter.gd
var _n: Array = []       # [dip, uç, yaş]
var _im := ImmediateMesh.new()
var _son := -1.0


func _init() -> void:
	mesh = _im
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 8.0
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = m


func kare(dt: float) -> void:
	for i in range(_n.size() - 1, -1, -1):
		_n[i][2] += dt
		if _n[i][2] > OMUR:
			_n.remove_at(i)
	var u: float = k.vt
	if u >= 0.28 and u < 0.64 and k._tool_mi != null and k._tool_mi.mesh != null and k.vtip != "yumruk" and k.vtip != "dur":
		var ab: AABB = k._tool_mi.mesh.get_aabb()
		var t: Transform3D = k._tool_mi.global_transform
		var uc := t * Vector3(ab.get_center().x, ab.get_center().y, ab.end.z)
		var dip := t * Vector3(ab.get_center().x, ab.get_center().y, lerpf(ab.position.z, ab.end.z, 0.55))
		_n.append([dip, uc, 0.0])
	_im.clear_surfaces()
	if _n.size() < 2:
		return
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in _n.size():
		var a: float = (1.0 - float(_n[i][2]) / OMUR) * float(i + 1) / _n.size()
		_im.surface_set_color(Color(0.96, 0.93, 0.84, a * 0.05))
		_im.surface_add_vertex(_n[i][0])
		_im.surface_set_color(Color(0.98, 0.96, 0.90, a * 0.5))
		_im.surface_add_vertex(_n[i][1])
	_im.surface_end()
