extends SceneTree
## /tmp/sualti_arazi.bin (sualti_arazi.py) -> varliklar/sualti_arazi.res. Kullanım: godot --headless --path . -s res://uretim-araclari/sualti_arazi.gd
func _initialize():
	var f := FileAccess.open("/tmp/sualti_arazi.bin", FileAccess.READ)
	var kok := Node3D.new()
	for c in f.get_32():
		var cx := f.get_32(); var cy := f.get_32(); var n := f.get_32()
		var p := f.get_buffer(n * 48).to_vector3_array(); var nr := f.get_buffer(n * 48).to_vector3_array(); var ao := f.get_buffer(n * 16).to_float32_array()
		var col := PackedColorArray(); col.resize(n * 4)
		for i in n * 4: col[i] = Color(ao[i], 0, 0)
		var ix := PackedInt32Array(); ix.resize(n * 6)
		for i in n:   # AO'ya göre köşegen seçimi
			var t: Array = [0, 1, 2, 0, 2, 3] if ao[i * 4] + ao[i * 4 + 2] >= ao[i * 4 + 1] + ao[i * 4 + 3] else [1, 2, 3, 1, 3, 0]
			for k in 6: ix[i * 6 + k] = i * 4 + t[k]
		var a := []; a.resize(Mesh.ARRAY_MAX); a[0] = p; a[1] = nr; a[3] = col; a[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, 0)
		var mi := MeshInstance3D.new(); mi.name = "p%d_%d" % [cx, cy]; mi.mesh = m; kok.add_child(mi); mi.owner = kok
	var ps := PackedScene.new(); ps.pack(kok)
	print("arazi ", ResourceSaver.save(ps, "res://varliklar/sualti_arazi.scn", ResourceSaver.FLAG_COMPRESS)); quit()
