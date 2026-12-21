extends Node
## Web sürümünden dışa aktarılan modelleri (objeler.glb, karakter.glb) yükler
## ve her yüzeye oyunun kendi ışık shader'ını takar.

const SHADER := preload("res://shaderlar/mz.gdshader")
const ATLAS := preload("res://varliklar/atlas.png")

var _mats := {}
var _meshler := {}       # ad -> Mesh (shader takılı)
var _meshler_ham := {}   # ad -> içe aktarılmış ham Mesh


func _ready() -> void:
	for yol in ["res://varliklar/objeler.glb", "res://varliklar/karakter.glb"]:
		var sahne: Node = (load(yol) as PackedScene).instantiate()
		for c in sahne.get_children():
			if c is MeshInstance3D and c.mesh:
				_meshler_ham[String(c.name)] = c.mesh
		sahne.free()
	_meshler_ham["tool_tabanca"] = _tabanca_mesh()


## Tabanca: yeni, daha ince ve ayrıntılı model (namlu, sürgü, kabza, tetik koruması, nişangah)
static func _tabanca_mesh() -> ArrayMesh:
	var kutular := [
		[-.028, -.03, -.02, .028, .036, .27, "#6b707a"],     # sürgü
		[-.017, -.014, .27, .017, .022, .315, "#1d1e22"],   # namlu ucu
		[-.026, -.062, -.02, .026, -.03, .17, "#2a2c30"],   # gövde
		[-.026, -.098, -.036, .026, -.062, .025, "#5a3a22"], # kabza üst
		[-.026, -.145, -.05, .026, -.098, .008, "#4a2e1a"],  # kabza alt (eğik)
		[-.02, -.078, .05, .02, -.062, .09, "#2a2c30"],     # tetik koruması
		[-.007, -.072, .055, .007, -.05, .066, "#9aa0aa"],   # tetik
		[-.006, .036, .245, .006, .052, .265, "#d8dce2"],    # arpacık
		[-.014, .036, -.005, .014, .05, .018, "#d8dce2"],    # arka nişangah
	]
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var idx := PackedInt32Array()
	for b in kutular:
		var a := Vector3(b[0], b[1], b[2])
		var z := Vector3(b[3], b[4], b[5])
		var col := Color(b[6])
		var yuz := [
			[Vector3(1, 0, 0), [Vector3(z.x, a.y, a.z), Vector3(z.x, z.y, a.z), Vector3(z.x, z.y, z.z), Vector3(z.x, a.y, z.z)]],
			[Vector3(-1, 0, 0), [Vector3(a.x, a.y, z.z), Vector3(a.x, z.y, z.z), Vector3(a.x, z.y, a.z), Vector3(a.x, a.y, a.z)]],
			[Vector3(0, 1, 0), [Vector3(a.x, z.y, a.z), Vector3(a.x, z.y, z.z), Vector3(z.x, z.y, z.z), Vector3(z.x, z.y, a.z)]],
			[Vector3(0, -1, 0), [Vector3(a.x, a.y, z.z), Vector3(a.x, a.y, a.z), Vector3(z.x, a.y, a.z), Vector3(z.x, a.y, z.z)]],
			[Vector3(0, 0, 1), [Vector3(z.x, a.y, z.z), Vector3(z.x, z.y, z.z), Vector3(a.x, z.y, z.z), Vector3(a.x, a.y, z.z)]],
			[Vector3(0, 0, -1), [Vector3(a.x, a.y, a.z), Vector3(a.x, z.y, a.z), Vector3(z.x, z.y, a.z), Vector3(z.x, a.y, a.z)]],
		]
		for f in yuz:
			var t := v.size()
			for p in f[1]:
				v.append(p)
				n.append(f[0])
				c.append(col)
			idx.append_array([t, t + 1, t + 2, t, t + 2, t + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


## Malzeme: dokulu mu, ağaç gibi oyuncunun önündeyse seyrelsin mi, renk tonu, parlama
func mat(dokulu: bool, occ := false, tint := Color(1, 1, 1), emit := 0.0) -> ShaderMaterial:
	var k := "%s|%s|%s|%s" % [dokulu, occ, tint, emit]
	if _mats.has(k):
		return _mats[k]
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("atlas", ATLAS)
	m.set_shader_parameter("use_tex", dokulu)
	m.set_shader_parameter("occ", occ)
	m.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	m.set_shader_parameter("emit", emit)
	_mats[k] = m
	return m


static func dokulu_mu(mesh: Mesh, i: int) -> bool:
	return (mesh.surface_get_format(i) & Mesh.ARRAY_FORMAT_TEX_UV) != 0


## Shader'ı takılmış mesh (MultiMesh için de kullanılır)
func mesh(ad: String, occ := false, tint := Color(1, 1, 1), emit := 0.0) -> Mesh:
	var k := "%s|%s|%s|%s" % [ad, occ, tint, emit]
	if _meshler.has(k):
		return _meshler[k]
	var ham: Mesh = _meshler_ham.get(ad)
	if ham == null:
		push_warning("Model yok: " + ad)
		return null
	var m: Mesh = ham.duplicate()
	for i in m.get_surface_count():
		m.surface_set_material(i, mat(dokulu_mu(m, i), occ, tint, emit))
	_meshler[k] = m
	return m


func var_mi(ad: String) -> bool:
	return _meshler_ham.has(ad)


## Büyük sahnedeki (dünya) MeshInstance3D'lere shader takar, kopyalamadan
func boya(mi: MeshInstance3D, occ := false, tint := Color(1, 1, 1), emit := 0.0) -> void:
	for i in mi.mesh.get_surface_count():
		mi.set_surface_override_material(i, mat(dokulu_mu(mi.mesh, i), occ, tint, emit))

