extends SceneTree
## Eski hapishane paketinden (kaynak glb'leri yok) iç odaları ayıklar -> varliklar/hapishane_1.scn, hapis_*_1.scn. Kullanım: --script … -- <eski.pck>
const ODA := [Rect2(54.6, 59.6, 14.8, 30.9), Rect2(71.6, 63.6, 18.8, 14.8), Rect2(71.6, 101.6, 8.8, 7.8), Rect2(91.6, 98.6, 14.8, 10.2)]
func _initialize():
	ProjectSettings.load_resource_pack(OS.get_cmdline_user_args()[0], false)
	var kok := Node3D.new()
	kok.name = "hapishane_1"
	for ad in ["hapishane_1", "hapishane_2"]:
		var d: Node3D = load("res://varliklar/%s.glb" % ad).instantiate()
		for c in d.get_children():
			if not c is MeshInstance3D or c.name in ["world_base", "sea"]: continue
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
					if not ODA.any(func(r): return r.has_point(Vector2(o.x, o.z))): continue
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
	print(ResourceSaver.save(p, "res://varliklar/hapishane_1.scn", ResourceSaver.FLAG_COMPRESS))
	for ad in ["hapis_k_1", "hapis_b_1", "hapis_m_1", "hapis_z_1"]:
		var d2: Node3D = load("res://varliklar/%s.glb" % ad).instantiate()
		var k2 := Node3D.new()
		k2.name = ad
		for c in d2.get_children():
			if c is MeshInstance3D:
				var m2 := MeshInstance3D.new()
				m2.name = c.name
				m2.mesh = c.mesh.duplicate(true)
				m2.transform = c.transform
				k2.add_child(m2)
				m2.owner = k2
		var p2 := PackedScene.new()
		p2.pack(k2)
		print(ad, " ", ResourceSaver.save(p2, "res://varliklar/%s.scn" % ad, ResourceSaver.FLAG_COMPRESS))
	quit()
