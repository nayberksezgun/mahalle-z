extends SceneTree
# Konuşma kutusu portreleri: karakter modellerinin yüzünü çeker -> varliklar/arayuz/yuz/*.png (54x54)
# calistir: godot --path . --rendering-driver opengl3 -s res://uretim-araclari/yuz_uret.gd
var L: Array = []
var i := -1
var bek := 0
var vp: SubViewport
var kr: Node3D
var cam: Camera3D
func _initialize():
	for f in DirAccess.get_files_at("res://varliklar/karakterler"):
		if "--elif" in OS.get_cmdline_user_args() and not "elif" in f: continue
		if "--tarkan" in OS.get_cmdline_user_args() and not "tarkan" in f: continue
		if "--kurtbeli" in OS.get_cmdline_user_args() and not ("niyazi" in f or "perihan" in f): continue
		if "--tesis" in OS.get_cmdline_user_args() and not ("tuncay" in f or "ilhan" in f or "sevgi" in f or "handan" in f or "bekci" in f or "korur" in f or "atlas" in f): continue
		if f.ends_with(".glb") and not f.begins_with("zombi"): L.append(f.get_basename())
	vp = SubViewport.new(); vp.size = Vector2i(432, 432); vp.transparent_bg = true; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
	cam = Camera3D.new(); cam.fov = 15.5; vp.add_child(cam); cam.look_at_from_position(Vector3(0.30, 0.93, 1.55), Vector3(0.0, 0.865, 0.0))
func _process(_d):
	if i < 0 and bek == 0:
		var R := RenderingServer
		R.global_shader_parameter_set("mz_sun_dir", Vector3(-0.35, -0.55, -0.75).normalized()); R.global_shader_parameter_set("mz_sun", Vector3(0.95, 0.86, 0.72)); R.global_shader_parameter_set("mz_amb", Vector3(0.52, 0.53, 0.60))
		R.global_shader_parameter_set("mz_fog_near", 900.0); R.global_shader_parameter_set("mz_fog_far", 1000.0); R.global_shader_parameter_set("mz_golge", Vector4(0, 0, 0, 0)); R.global_shader_parameter_set("mz_hava", Vector4(0, 0, 0, 0))
		for k in 4: R.global_shader_parameter_set("mz_c%d" % k, Vector3.ZERO)
	bek += 1
	if bek < 6: return false
	if i >= 0:
		var im := vp.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); im.resize(54, 54, Image.INTERPOLATE_BILINEAR if false else Image.INTERPOLATE_LANCZOS)
		for y in 54:
			for x in 54:
				var c := im.get_pixel(x, y); c.a = 1.0 if c.a > 0.5 else 0.0; im.set_pixel(x, y, c)
		im.save_png("res://varliklar/arayuz/yuz/%s.png" % L[i])
	i += 1; bek = 1
	if kr: kr.queue_free()
	if i >= L.size(): return true
	if "elif" in L[i]:   # örgüleri ve kurdelesiyle
		kr = load("res://kodlar/karakter.gd").new(); vp.add_child(kr); kr.kur("f", "npc_elif", false, true); load("res://kodlar/elif.gd").giydir(kr); kr.poz(); kr.scale *= 1.03 / (kr.YENI_BOY * kr.scale.y); kr.position.y = -0.075
		return false
	kr = load("res://varliklar/karakterler/%s.glb" % L[i]).instantiate(); vp.add_child(kr); kr.position.y = 0.5
	boya(kr)
	return false
func boya(n):
	if n is MeshInstance3D and n.mesh:
		var m0 = n.mesh.surface_get_material(0); var sm := ShaderMaterial.new(); sm.shader = load("res://shaderlar/mz_model.gdshader"); sm.set_shader_parameter("tex", m0.albedo_texture); n.set_surface_override_material(0, sm)
	for c in n.get_children(): boya(c)
