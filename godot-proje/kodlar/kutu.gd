extends RefCounted
## Renkli kutulardan tek mesh kuran küçük yardımcı (bina içi eşyaları, yıkıntılar).

var v := PackedVector3Array()
var n := PackedVector3Array()
var c := PackedColorArray()
var idx := PackedInt32Array()
var renk := Callable()        # verilirse her rengi dönüştürür (yanık eşya gibi)
# yerel çerçeve: eşya duvara göre çizilir. u: genişlik, y: yükseklik, d: duvardan uzaklık
var yon := "a"                # a: arka duvar (öne bakar)  s: sol duvar  r: sağ duvar  o: öndeki duvar
var x0 := 0.0
var z0 := 0.0
var x1 := 0.0
var z1 := 0.0

const YUZ := [
	[Vector3(1, 0, 0), [Vector3(1, 0, 1), Vector3(1, 1, 1), Vector3(1, 1, 0), Vector3(1, 0, 0)]],
	[Vector3(-1, 0, 0), [Vector3(0, 0, 0), Vector3(0, 1, 0), Vector3(0, 1, 1), Vector3(0, 0, 1)]],
	[Vector3(0, 1, 0), [Vector3(0, 1, 1), Vector3(0, 1, 0), Vector3(1, 1, 0), Vector3(1, 1, 1)]],
	[Vector3(0, 0, 1), [Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(1, 1, 1), Vector3(1, 0, 1)]],
	[Vector3(0, 0, -1), [Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(0, 1, 0), Vector3(0, 0, 0)]],
]


func kutu(a: Vector3, b: Vector3, r: Color, alt := false) -> void:
	if renk.is_valid():
		r = renk.call(r)
	var bo := b - a
	for f in YUZ:
		var t := v.size()
		for q in f[1]:
			v.append(a + q * bo)
			n.append(f[0])
			c.append(r if q.y > 0.5 else r.darkened(0.16))
		idx.append_array([t, t + 1, t + 2, t, t + 2, t + 3])
	if alt:
		var t2 := v.size()
		for q in [Vector3(a.x, a.y, a.z), Vector3(b.x, a.y, a.z), Vector3(b.x, a.y, b.z), Vector3(a.x, a.y, b.z)]:
			v.append(q)
			n.append(Vector3.DOWN)
			c.append(r.darkened(0.35))
		idx.append_array([t2, t2 + 1, t2 + 2, t2, t2 + 2, t2 + 3])


## Dönük kutu: m merkez, h yarı boyut
func donuk(m: Vector3, h: Vector3, bz: Basis, r: Color) -> void:
	if renk.is_valid():
		r = renk.call(r)
	for f in YUZ + [[Vector3(0, -1, 0), [Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(1, 0, 1), Vector3(1, 0, 0)]]]:
		var t := v.size()
		var nn: Vector3 = bz * f[0]
		for q in f[1]:
			v.append(m + bz * ((q * 2.0 - Vector3.ONE) * h))
			n.append(nn)
			c.append(r if q.y > 0.5 else r.darkened(0.14))
		idx.append_array([t, t + 1, t + 2, t, t + 2, t + 3])


## Çerçeve aç: eşyanın kapladığı alan ve baktığı yön
func cerceve(yn: String, ax: float, az: float, bx: float, bz: float) -> void:
	yon = yn
	x0 = ax
	z0 = az
	x1 = bx
	z1 = bz


func en() -> float:
	return x1 - x0 if yon in ["a", "o"] else z1 - z0


func der() -> float:
	return z1 - z0 if yon in ["a", "o"] else x1 - x0


func _nokta(u: float, y: float, d: float) -> Vector3:
	match yon:
		"s": return Vector3(x0 + d, y, z1 - u)
		"r": return Vector3(x1 - d, y, z0 + u)
		"o": return Vector3(x1 - u, y, z1 - d)
	return Vector3(x0 + u, y, z0 + d)


## Yerel çerçevede kutu (u0..u1, y0..y1, d0..d1)
func b(u0: float, y0: float, d0: float, u1: float, y1: float, d1: float, r: Color) -> void:
	var p := _nokta(u0, y0, d0)
	var q := _nokta(u1, y1, d1)
	kutu(Vector3(minf(p.x, q.x), y0, minf(p.z, q.z)), Vector3(maxf(p.x, q.x), y1, maxf(p.z, q.z)), r, y0 > 0.3)


func mesh() -> ArrayMesh:
	var m := ArrayMesh.new()
	if v.is_empty():
		return m
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_INDEX] = idx
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


func ekle(ata: Node3D, mt: Material, yer := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh()
	mi.material_override = mt
	mi.position = yer
	ata.add_child(mi)
	return mi


## Desenli/dokulu malzeme (mz.gdshader ek ayarlarıyla)
static func malzeme(ayar: Dictionary, occ := false, tint := Color.WHITE, emit := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaderlar/mz.gdshader")
	m.set_shader_parameter("use_tex", false)
	m.set_shader_parameter("occ", occ)
	m.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	m.set_shader_parameter("emit", emit)
	for k in ayar:
		var q = ayar[k]
		m.set_shader_parameter(k, Vector3(q.r, q.g, q.b) if q is Color else q)
	return m
