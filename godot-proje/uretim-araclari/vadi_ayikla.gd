extends SceneTree
## Eski Sessiz Vadi parçalarından güney yakasının eşyalarını (kamp barakaları, çitler, süsler) ayıklar -> varliklar/sessiz_vadi_1.scn
func _initialize():
	var kok := Node3D.new()
	kok.name = "sessiz_vadi_1"
	for ad in ["sessiz_vadi_1", "sessiz_vadi_2"]:
		var d: Node3D = load("res://varliklar/%s.glb" % ad).instantiate()
		for c in d.get_children():
			if not c is MeshInstance3D or c.name in ["world_base", "sea"] or c.name.begins_with("chunk_z"): continue
			var yeni := ArrayMesh.new()
			for s in c.mesh.get_surface_count():
				var a: Array = c.mesh.surface_get_arrays(s)
				var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				var n := 0
				for i in range(0, ix.size(), 3):
					var o := (v[ix[i]] + v[ix[i + 1]] + v[ix[i + 2]]) / 3.0
					if o.z < 101.0 or o.x < 15.0 or o.x > 121.0 or o.z > 135.0 or o.y < 0.02: continue
					n += 1
					for k in 3:
						var j := ix[i + k]
						if a[Mesh.ARRAY_NORMAL]: st.set_normal(a[Mesh.ARRAY_NORMAL][j])
						if a[Mesh.ARRAY_COLOR]: st.set_color(a[Mesh.ARRAY_COLOR][j])
						if a[Mesh.ARRAY_TEX_UV]: st.set_uv(a[Mesh.ARRAY_TEX_UV][j])
						st.add_vertex(v[j])
				if n > 0:
					st.index()
					st.set_material(c.mesh.surface_get_material(s))
					st.commit(yeni)
					print(c.name, " ", s, " ", n)
			if yeni.get_surface_count() > 0:
				var m := MeshInstance3D.new()
				m.name = c.name
				m.mesh = yeni
				kok.add_child(m)
				m.owner = kok
	var p := PackedScene.new()
	p.pack(kok)
	print(ResourceSaver.save(p, "res://varliklar/sessiz_vadi_1.scn", ResourceSaver.FLAG_COMPRESS))
	quit()
