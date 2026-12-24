extends SceneTree
## Sürü zombilerinin hazır kareleri -> varliklar/suru_kare.scn. Düğümler: "<tip>_<kare>"; 0-7 ağır yürüyüş, 8-11 koşu, 12-13 yatan ceset.
## Kullanım: xvfb-run godot --path . --rendering-driver opengl3 -s res://uretim-araclari/suru_pisir.gd
const TIP := ["normal", "kosan", "zirhli", "zehir"]
const ARA := "/tmp/suru/"
var n := 0


func _process(_d: float) -> bool:
	n += 1
	DirAccess.make_dir_recursive_absolute(ARA)
	if n < 3:
		return false
	var kok := Node3D.new()
	kok.name = "suru"
	for ti in TIP.size():
		var k: Node3D = load("res://kodlar/karakter.gd").new()
		k.zombi_tur = TIP[ti]
		root.add_child(k)
		k.kur("m", "siv", true, true)
		var kay: MeshInstance3D = k._yeni.find_children("*", "MeshInstance3D", true, false)[0]
		for i in 14:
			k.move = 0.55
			if i < 8:
				var f := TAU * i / 8.0
				k.walk = f
				k.poz()
				k._iskelet_poz(sin(f) * 0.30, -0.35 + sin(f) * 0.12, -0.18 - sin(f) * 0.12, 0.38 + sin(f + 0.8) * 0.06, 0.16 + sin(f * 2.0) * 0.03)
			elif i < 12:
				var f := TAU * (i - 8) / 4.0
				k.walk = f
				k.poz()
				k._iskelet_poz(sin(f) * 0.72, -1.45 + sin(f) * 0.15, -1.30 - sin(f) * 0.15, 0.10, 0.30)
			else:
				k.walk = 0.0
				k.poz()
				k._iskelet_poz(0.12, -2.5 if i == 12 else 0.25, 0.3 if i == 12 else -0.5, 0.0, 0.0)
			k._sk.force_update_all_bone_transforms()
			var a := _derile(kay, k._sk)
			var tr: Transform3D = Transform3D(Basis.from_scale(k.transform.basis.get_scale()), Vector3.ZERO) * (k.transform.affine_inverse() * k._sk.global_transform)
			if i >= 12:
				tr = Transform3D(Basis(Vector3.RIGHT, 1.47 if i == 12 else -1.47), Vector3(0, 0.12, 0)) * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0)) * tr
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var nr: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
			for q in v.size():
				v[q] = tr * v[q]
				nr[q] = (tr.basis * nr[q]).normalized()
			if i == 0:
				_yaz("%d_uv" % ti, uv.to_byte_array())
				_yaz("%d_idx" % ti, (a[Mesh.ARRAY_INDEX] as PackedInt32Array).to_byte_array())
			_yaz("%d_%d_v" % [ti, i], v.to_byte_array())
			_yaz("%d_%d_n" % [ti, i], nr.to_byte_array())
		k.queue_free()
	kok.free()
	print(OS.execute("python3", [ProjectSettings.globalize_path("res://uretim-araclari/suru_azalt.py"), ARA]))
	kok = Node3D.new()
	kok.name = "suru"
	for ti in TIP.size():
		for i in 14:
			var b := []
			b.resize(Mesh.ARRAY_MAX)
			b[Mesh.ARRAY_VERTEX] = _oku("a_%d_%d_v" % [ti, i]).to_vector3_array()
			b[Mesh.ARRAY_NORMAL] = _oku("a_%d_%d_n" % [ti, i]).to_vector3_array()
			b[Mesh.ARRAY_TEX_UV] = _oku("a_%d_uv" % ti).to_vector2_array()
			var y := ArrayMesh.new()
			y.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b)
			var mi := MeshInstance3D.new()
			mi.name = "%d_%d" % [ti, i]
			mi.mesh = y
			kok.add_child(mi)
			mi.owner = kok
	var ps := PackedScene.new()
	ps.pack(kok)
	print(ResourceSaver.save(ps, "res://varliklar/suru_kare.scn", ResourceSaver.FLAG_COMPRESS))
	return true


## İskeleti o anki duruşa göre elle uygular (hazır pişirme bir kare geriden geliyor)
func _derile(mi: MeshInstance3D, sk: Skeleton3D) -> Array:
	var a := (mi.mesh as ArrayMesh).surface_get_arrays(0)
	var sn := mi.skin
	var T := []
	for i in sn.get_bind_count():
		var b := sn.get_bind_bone(i)
		if b < 0:
			b = sk.find_bone(sn.get_bind_name(i))
		T.append(sk.get_bone_global_pose(b) * sn.get_bind_pose(i))
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var nr: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var B = a[Mesh.ARRAY_BONES]
	var W = a[Mesh.ARRAY_WEIGHTS]
	var kc: int = B.size() / v.size()
	for q in v.size():
		var p := Vector3.ZERO
		var n2 := Vector3.ZERO
		for e in kc:
			var w: float = W[q * kc + e]
			if w > 0.0:
				var t: Transform3D = T[B[q * kc + e]]
				p += t * v[q] * w
				n2 += t.basis * nr[q] * w
		v[q] = p
		nr[q] = n2.normalized()
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = nr
	return a


func _yaz(ad: String, b: PackedByteArray) -> void:
	FileAccess.open(ARA + ad, FileAccess.WRITE).store_buffer(b)


func _oku(ad: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes(ARA + ad)
