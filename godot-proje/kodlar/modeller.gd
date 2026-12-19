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


# --- Yapay zekâ ile üretilen gerçekçi karakterler (itf_parca.glb: parçalara ayrılmış) ---
const TRIPO := {"itf": {"yol": "res://varliklar/itf_parca.glb", "legx": 0.1528, "armx": 0.2921}}
var _tripo := {}


func tripo_var(meslek: String) -> bool:
	return "--tripo" in OS.get_cmdline_user_args() and TRIPO.has(meslek) and ResourceLoader.exists(TRIPO[meslek].yol)


func tripo(meslek: String) -> Dictionary:
	if _tripo.has(meslek):
		return _tripo[meslek]
	var t: Dictionary = TRIPO[meslek]
	var sahne: Node = (load(t.yol) as PackedScene).instantiate()
	var d := {"legx": t.legx, "armx": t.armx}
	for c in sahne.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		var ad := String(mi.name).replace("itf_p_", "")
		d[ad] = mi.mesh
		if not d.has("tex"):
			var sm := mi.mesh.surface_get_material(0) as BaseMaterial3D
			if sm:
				d["tex"] = sm.albedo_texture
	sahne.free()
	_tripo[meslek] = d
	return d
