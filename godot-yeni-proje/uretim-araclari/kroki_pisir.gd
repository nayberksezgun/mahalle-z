extends SceneTree
## Haritalar için bölgeleri tam üstten çeker (4 px/m) -> /tmp/kroki/<bolge>.png ; sonra kroki_boya.py. Bölge haritası değişince yeniden çalıştır.
## BL="belediye,burgaz" godot --path . --rendering-driver opengl3 -s res://kodlar/_tmp_kroki.gd   (kodlar/ altına kopyalanır)
var L: PackedStringArray
var n := -1
var bas := false


func _git() -> void:
	var og = root.get_node("Oturum")
	og.giris = false
	og.gorunmez = true
	og.god = true
	og.devam = false
	for b in L:
		og.bolge_ad = b
		await og.bolge_hazirla(b)
		change_scene_to_file("res://sahneler/oyun.tscn")
		await process_frame
		await process_frame
		while current_scene == null or current_scene.get("arac_yon") == null or current_scene.get("lamba_yon") == null:
			await process_frame
		var o = current_scene
		for i in 25:
			await process_frame
		paused = true
		o.tod = 0.5
		for x in o.dugumler:
			x.mi.visible = x.alive
			x.g.visible = x.alive
		for x in o.zombi_yon.liste:
			x.node.visible = false
			x.golge.visible = false
		for x in o.npc_yon.liste:
			x.node.visible = false
		var N := float(o.veri.N)
		var sv := SubViewport.new()
		sv.size = Vector2i(int(N) * 4, int(N) * 4)
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		sv.world_3d = o.get_world_3d()
		root.add_child(sv)
		var k := Camera3D.new()
		sv.add_child(k)
		k.projection = Camera3D.PROJECTION_ORTHOGONAL
		k.size = N
		k.far = 200.0
		k.look_at_from_position(Vector3(N / 2, 90, N / 2), Vector3(N / 2, 0, N / 2), Vector3(0, 0, -1))
		k.current = true
		for i in 8:
			RenderingServer.global_shader_parameter_set("mz_fog_near", 900.0)
			RenderingServer.global_shader_parameter_set("mz_fog_far", 1000.0)
			await process_frame
		sv.get_texture().get_image().save_png("/tmp/kroki/%s.png" % b)
		print("KROKI ", b, " ", N)
		sv.queue_free()
		paused = false
	quit()


func _process(_d: float) -> bool:
	if not bas and Engine.get_process_frames() > 2:
		bas = true
		L = OS.get_environment("BL").split(",")
		_git()
	return false
