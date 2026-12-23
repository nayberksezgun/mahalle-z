extends RefCounted
## Öğretici alanının yeni görünümü: piksel dokulu zemin, gerçek çimen, çalılar, küçük kamp.
## 2026-12-23 onaylandı.
const ACIK := true
const ZEMIN := "res://varliklar/ogretici_zemin.res"   # hazır pişmiş zemin (telefonda baştan üretmek yavaş)
const YOL := [Vector2(24, 48), Vector2(24, 30), Vector2(22, 22), Vector2(24, 14), Vector2(24, 0)]


static func yeni_mi() -> bool:
	return ACIK or "--yeniogretici" in OS.get_cmdline_user_args()


static func _yol_uz(p: Vector2) -> float:
	var pd := 99.0
	for k in YOL.size() - 1:
		var a: Vector2 = YOL[k]
		var b: Vector2 = YOL[k + 1]
		var t := clampf((p - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
		pd = minf(pd, p.distance_to(a + (b - a) * t))
	return pd


const K := 14   # kenarlardan taşan zemin


static func doku(n: int) -> Texture2D:
	if ResourceLoader.exists(ZEMIN):
		return load(ZEMIN)
	var pk := 8
	var W := (n + K * 2) * pk
	var im := Image.create(W, W, false, Image.FORMAT_RGBA8)
	var gr := FastNoiseLite.new()
	gr.seed = 77
	gr.frequency = 0.11
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var toprak := [Color("#54452f"), Color("#4b3e2b"), Color("#5f4f37")]
	var cim := [Color("#3f5128"), Color("#374823"), Color("#4a5c2e")]
	var yol := [Color("#7d6b4c"), Color("#736244"), Color("#887557")]
	for j in W:
		for i in W:
			var p := Vector2(float(i) / pk - K, float(j) / pk - K)
			var g := gr.get_noise_2d(p.x, p.y) + rng.randf_range(-0.13, 0.13)
			var pd := _yol_uz(p) + g * 1.1
			var dz := Vector2(p.x - 20.5, p.y - 42.0).length() + g * 2.0
			var L: Array = yol if pd < 1.15 else (toprak if pd < 1.7 or dz < 3.4 or g < -0.2 else cim)
			var r := rng.randf()
			var c: Color = L[0 if r < 0.6 else (1 if r < 0.85 else 2)]
			c.a = 0.0
			im.set_pixel(i, j, c)
	return ImageTexture.create_from_image(im)


static func zemin(o: Node3D) -> void:
	var n := int(o.veri.N)
	var mt := ShaderMaterial.new()
	mt.shader = preload("res://shaderlar/mz.gdshader")
	mt.set_shader_parameter("atlas", doku(n))
	mt.set_shader_parameter("use_tex", true)
	var pm := PlaneMesh.new()
	pm.size = Vector2(n + K * 2, n + K * 2)
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.material_override = mt
	mi.position = Vector3(n / 2.0, 0, n / 2.0)
	o.add_child(mi)


## Çimen tutamı: ince, farklı boyda yapraklar
static func tutam(tur: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 90 + tur
	for i in 9 + tur * 3:
		var a := rng.randf() * TAU
		var r := rng.randf() * 0.2
		var x := cos(a) * r
		var z := sin(a) * r
		var h := rng.randf_range(0.14, 0.34)
		var e := 0.032
		var ex := cos(a) * h * 0.35
		var ez := sin(a) * h * 0.35
		var alt := Color("#33451f")
		var ust := Color("#6f8c3c") if rng.randf() < 0.7 else Color("#93a050")
		for y in [Vector2(cos(a + 1.57), sin(a + 1.57)), Vector2(cos(a), sin(a))]:
			var d := Vector3(y.x * e, 0, y.y * e)
			var A := Vector3(x, 0, z) - d
			var B := Vector3(x, 0, z) + d
			var C := Vector3(x + ex, h, z + ez) + d * 0.5
			var D := Vector3(x + ex, h, z + ez) - d * 0.5
			for q in [[A, alt], [B, alt], [C, ust], [A, alt], [C, ust], [D, ust]]:
				st.set_normal(Vector3.UP)
				st.set_color(q[1])
				st.add_vertex(q[0])
	if tur == 2:   # çiçekli
		for i in 3:
			var c := Vector3(rng.randf_range(-0.2, 0.2), rng.randf_range(0.2, 0.3), rng.randf_range(-0.2, 0.2))
			for f in [[Vector3(1, 0, 0), Vector3(0, 0, 1)], [Vector3(1, 0, 0), Vector3(0, 1, 0)]]:
				var u: Vector3 = f[0] * 0.045
				var v: Vector3 = f[1] * 0.045
				for q in [c - u - v, c + u - v, c + u + v, c - u - v, c + u + v, c - u + v]:
					st.set_normal(Vector3.UP)
					st.set_color(Color("#e8d9a0") if i < 2 else Color("#c9583e"))
					st.add_vertex(q)
	return st.commit()


## Süsler: [ad, x, z, dönüş, ölçek]
static func susler(o: Node3D) -> Array:
	for t in 3:
		Modeller._meshler_ham["cimTutam_%d" % t] = tutam(t)
	var L: Array = []
	for d in o.veri.deco:
		if d[0] != "sprout":
			L.append(d)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5151
	for i in 620:
		var p := Vector2(rng.randf_range(-2, 50), rng.randf_range(-2, 50))
		var pd := _yol_uz(p)
		if pd < 1.6 or p.distance_to(Vector2(20.5, 42.0)) < 3.0 or p.distance_to(Vector2(40, 42)) < 2.8:
			continue
		var s := rng.randf_range(0.8, 1.5)
		L.append(["cimTutam_%d" % (2 if rng.randf() < 0.12 else rng.randi() % 2), p.x, p.y, rng.randf() * TAU, s])
	for i in 70:   # kenarlarda çalı kuşağı
		var a := rng.randf() * TAU
		var r := rng.randf_range(20.0, 26.0)
		var p := Vector2(24 + cos(a) * r, 24 + sin(a) * r)
		if _yol_uz(p) > 3.0:
			L.append(["cali_%d" % (rng.randi() % 3), p.x, p.y, rng.randf() * TAU, rng.randf_range(0.8, 1.25)])
	# başlangıçta küçük kamp: ateş, sandık, uyku yeri
	L.append(["fire", 22.2, 43.6, 0.3, 1.0])
	L.append(["chest", 18.6, 43.4, 0.2, 1.0])
	L.append(["bed", 18.4, 41.0, 1.57, 1.0])
	return L
