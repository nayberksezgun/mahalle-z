extends Node
## Web sürümünden dışa aktarılan modelleri (objeler.glb, karakter.glb) yükler
## ve her yüzeye oyunun kendi ışık shader'ını takar.

const SHADER := preload("res://shaderlar/mz.gdshader")
const ATLAS := preload("res://varliklar/atlas.png")

var _mats := {}
var _yuklu := {}
var _meshler := {}       # ad -> Mesh (shader takılı)
var _meshler_ham := {}   # ad -> içe aktarılmış ham Mesh


func _ready() -> void:
	for yol in ["res://varliklar/objeler.glb", "res://varliklar/karakter.glb", "res://varliklar/yeni_objeler.glb", "res://varliklar/cali.glb", "res://varliklar/agac.glb", "res://varliklar/ek_objeler.glb", "res://varliklar/ot.glb", "res://varliklar/hayvanlar.glb", "res://varliklar/bostan.glb", "res://varliklar/golet.glb"]:
		glb_ekle(yol)
	_meshler_ham["tool_tabanca"] = _tabanca_mesh()
	_aletleri_kur()
	_yeni_dogayi_bagla()
	_temel = true


## Bir GLB'deki modelleri adlarıyla ekler (bir kez)
func glb_ekle(yol: String) -> void:
	if _yuklu.has(yol):
		return
	_yuklu[yol] = 1
	var sahne: Node = (load(yol) as PackedScene).instantiate()
	var es := {}
	for c in sahne.get_children():
		if c is MeshInstance3D and c.mesh:
			if _temel:
				es[String(c.name)] = _meshler_ham.get(String(c.name))
			_meshler_ham[String(c.name)] = c.mesh
	sahne.free()
	if _temel:
		_ek_dosya.append([yol, es])


var _temel := false      # açılıştaki ortak dosyalar yüklendi
var _ek_dosya: Array = []   # sonradan gelen bölge dosyaları: [yol, {ad: önceki model}]
var _son_bolge := ""


## Başka bölgeye geçince eski bölgenin modelleri bellekten atılır (uzun oturumda telefon şişmesin)
func bolge_degisti(b: String) -> void:
	if b == _son_bolge:
		return
	_son_bolge = b
	var git := {}
	for i in range(_ek_dosya.size() - 1, -1, -1):
		_yuklu.erase(_ek_dosya[i][0])
		var es: Dictionary = _ek_dosya[i][1]
		for ad in es:
			git[ad] = true
			if es[ad] == null:
				_meshler_ham.erase(ad)
			else:
				_meshler_ham[ad] = es[ad]
	_ek_dosya.clear()
	for k in _meshler.keys():
		if git.has(str(k).get_slice("|", 0)):
			_meshler.erase(k)
	for k in _gmesh.keys():
		if git.has(str(k)):
			_gmesh.erase(k)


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


const ALET_ES := {
	"tabanca": "tabanca", "zipkinAtici": "zipkinAtici", "tasBalta": "tasBalta", "tasKazma": "tasKazma",
	"civili": "civili", "sopa": "sopa", "yanginBalta": "yanginBalta", "balyoz": "balyoz", "ocakBalyoz": "ocakBalyoz", "cop": "cop", "civiAtar": "civiAtar", "alevAtar": "alevAtar", "arbalet2": "arbalet2", "arbalet3": "arbalet3", "sapan": "sapan", "ag": "ag", "corap": "corap", "topuz": "topuz", "kiymik": "kiymik", "tirpan": "tirpan", "kalkan": "kalkan", "satir": "satir", "nester": "nester", "sungu": "sungu", "tahtaOlta": "tahtaOlta", "tasOlta": "tasOlta", "demirOlta": "demirOlta", "celikOlta": "celikOlta",
	"cekic": "cekic", "zipkinSu": "zipkin", "bicak": "bicak", "mizrak": "mizrak", "yaba": "yaba", "nacak": "nacak", "bola": "bola", "kanca": "kanca", "levye": "levye", "beysbol": "beysbol",
	"demirBalta": "demirBalta", "demirKazma": "demirKazma",
}


## Elle çizilmiş alet resimlerinden (varliklar/aletler/*.png) piksel-kalınlaştırılmış alet modeli üretir.
## Resmin üstü aletin ucu, altı sapı; z ekseni boyunca uzanır, y sağ-sol, x kalınlık.
static func _alet_mesh(resim: Image, uz: float, z0: float, gx: float) -> ArrayMesh:
	var w := resim.get_width()
	var h := resim.get_height()
	var s: float = uz / float(h)
	var sx: float = minf(s, 0.02)
	var kat := 3
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var idx := PackedInt32Array()
	var ek := func(p: Array, nm: Vector3, col: Color) -> void:
		var t := v.size()
		for q in p:
			v.append(q)
			n.append(nm)
			c.append(col)
		idx.append_array([t, t + 1, t + 2, t, t + 2, t + 3])
	var dolu := func(px: int, py: int) -> bool:
		return px >= 0 and py >= 0 and px < w and py < h and resim.get_pixel(px, py).a > 0.5
	var x0: float = -0.5 * kat * sx
	var x1: float = 0.5 * kat * sx
	for py in h:
		for px in w:
			if not dolu.call(px, py):
				continue
			var col := resim.get_pixel(px, py)
			col.a = 1.0
			var yb: float = -(float(px) - gx * w) * s - s * 0.5
			var ya: float = yb + s
			var zt: float = (float(h - py)) * s - z0
			var zb: float = zt - s
			var yl := Vector3(0, 1, 0)
			# ön ve arka yüzler
			ek.call([Vector3(x1, yb, zb), Vector3(x1, ya, zb), Vector3(x1, ya, zt), Vector3(x1, yb, zt)], Vector3(1, 0, 0), col)
			ek.call([Vector3(x0, yb, zt), Vector3(x0, ya, zt), Vector3(x0, ya, zb), Vector3(x0, yb, zb)], Vector3(-1, 0, 0), col)
			var yan := col.darkened(0.25)
			if not dolu.call(px, py - 1):   # üst
				ek.call([Vector3(x0, yb, zt), Vector3(x1, yb, zt), Vector3(x1, ya, zt), Vector3(x0, ya, zt)], Vector3(0, 0, 1), yan)
			if not dolu.call(px, py + 1):   # alt
				ek.call([Vector3(x0, ya, zb), Vector3(x1, ya, zb), Vector3(x1, yb, zb), Vector3(x0, yb, zb)], Vector3(0, 0, -1), yan)
			if not dolu.call(px - 1, py):   # +y yan (resimde sol)
				ek.call([Vector3(x1, ya, zb), Vector3(x0, ya, zb), Vector3(x0, ya, zt), Vector3(x1, ya, zt)], Vector3(0, 1, 0), yan)
			if not dolu.call(px + 1, py):   # -y yan (resimde sağ)
				ek.call([Vector3(x0, yb, zb), Vector3(x1, yb, zb), Vector3(x1, yb, zt), Vector3(x0, yb, zt)], Vector3(0, -1, 0), yan)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


func _aletleri_kur() -> void:
	var f := FileAccess.open("res://varliklar/aletler/spec.json", FileAccess.READ)
	if f == null:
		return
	var spec: Dictionary = JSON.parse_string(f.get_as_text())
	for id in ALET_ES:
		var k: String = ALET_ES[id]
		if not spec.has(k):
			continue
		var tx: Texture2D = load("res://varliklar/aletler/%s.png" % k)
		if tx == null:
			continue
		var sp: Dictionary = spec[k]
		var am := _alet_mesh(tx.get_image(), float(sp.len), float(sp.z0), float(sp.gx))
		if sp.has("yay"):   # arbalet: yay ayrı resim, gövdeye çapraz (yatay) durur
			var yb := _alet_mesh((load("res://varliklar/aletler/%s_yay.png" % k) as Texture2D).get_image(), float(sp.len), float(sp.z0), float(sp.yay))
			var st := SurfaceTool.new()
			st.append_from(am, 0, Transform3D.IDENTITY)
			st.append_from(yb, 0, Transform3D(Basis(Vector3(0, 0, 1), PI / 2.0), Vector3.ZERO))
			am = st.commit()
		if sp.has("yat"):   # körük, sapan: yatay tutulur
			var sy := SurfaceTool.new()
			sy.append_from(am, 0, Transform3D(Basis(Vector3(0, 0, 1), PI / 2.0), Vector3.ZERO))
			am = sy.commit()
		if sp.has("don"):   # kalkan: resim öne bakar
			var sk := SurfaceTool.new()
			sk.append_from(am, 0, Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(0, 0, float(sp.don))))
			am = sk.commit()
		_meshler_ham["tool_" + id] = am


## Malzeme: dokulu mu, ağaç gibi oyuncunun önündeyse seyrelsin mi, renk tonu, parlama
func mat(dokulu: bool, occ := false, tint := Color(1, 1, 1), emit := 0.0, sal := 0.0) -> ShaderMaterial:
	var k := "%s|%s|%s|%s|%s" % [dokulu, occ, tint, emit, sal]
	if _mats.has(k):
		return _mats[k]
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("atlas", ATLAS)
	m.set_shader_parameter("use_tex", dokulu)
	m.set_shader_parameter("occ", occ)
	m.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	m.set_shader_parameter("emit", emit)
	m.set_shader_parameter("sal", sal)
	_mats[k] = m
	return m


## Rüzgârda ne kadar sallanır (tepedeki kayma = sal * yükseklik²)
## Haritadaki ağaç adı -> model: gür çam, ladin, kızılçam, meşe, huş, genç çam. Düşük grafikte eski, hafif üç model.
const AGACLAR := [3, 2, 5, 3, 4, 4, 5, 2, 0, 1]


static func agac_ad(ad: String) -> String:
	var i := int(ad.substr(5))
	return "yeniAgac_%d" % (i % 3) if Oturum.ayar.get("dg", false) else "agac_%d" % AGACLAR[i % 10]


static func salinim(ad: String) -> float:
	if ad.begins_with("tree_") or ad.begins_with("agac_") or ad.begins_with("yeniAgac"):
		return 0.0075
	if ad.begins_with("cali_"):
		return 0.05
	if ad.begins_with("cimTutam") or ad.begins_with("ot_"):
		return 0.45
	return 0.0


# ---------------- gerçek gölgeler ----------------
const GOLGE_YER := preload("res://shaderlar/golge_yer.gdshader")
var _gm := {}
var _gmesh := {}
var _gveri := {}


func golge_mat(sal := 0.0) -> ShaderMaterial:
	if not _gm.has(sal):
		var m := ShaderMaterial.new()
		m.shader = GOLGE_YER
		m.set_shader_parameter("sal", sal)
		_gm[sal] = m
	return _gm[sal]


## Bir modelin gölgesini düşüren az üçgenli kutu hali (veri/golge.json; uretim-araclari/golge_uret.py)
func golge_mesh(ad: String) -> Mesh:
	if _gmesh.has(ad):
		return _gmesh[ad]
	if _gveri.is_empty():
		_gveri = JSON.parse_string(FileAccess.get_file_as_string("res://veri/golge.json"))
	var kay := ad
	if ad.begins_with("tree_"):
		kay = agac_ad(ad)
	elif ad.begins_with("rock_"):
		kay = "yeniKaya_%d" % int(ad.substr(5))
	var m: Mesh = null
	if _gveri.has(kay):
		var g: Array = _gveri[kay]
		var s: float = g[0]
		var o := Vector3(g[1], g[2], g[3])
		var b: Array = g[4]
		var v := PackedVector3Array()
		var idx := PackedInt32Array()
		for q in range(0, b.size(), 6):
			var t := v.size()
			for e in 8:
				v.append(o + Vector3(b[q + (3 if e & 1 else 0)], b[q + 1 + (3 if e & 2 else 0)], b[q + 2 + (3 if e & 4 else 0)]) * s)
			for e in [2, 3, 7, 2, 7, 6, 0, 1, 3, 0, 3, 2, 4, 5, 7, 4, 7, 6, 0, 2, 6, 0, 6, 4, 1, 3, 7, 1, 7, 5]:   # alt yüz gereksiz
				idx.append(t + e)
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_INDEX] = idx
		m = ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	elif _meshler_ham.has(ad):
		m = (_meshler_ham[ad] as Mesh).duplicate()
	if m != null:
		for i in m.get_surface_count():
			m.surface_set_material(i, golge_mat(salinim(ad)))
		m.custom_aabb = m.get_aabb().grow(3.0)
	_gmesh[ad] = m
	return m


## Modelin altına gölge düğümü ekler (modelle birlikte gizlenir, taşınır)
func golge_ek(mi: Node3D, ad: String) -> void:
	var m := golge_mesh(ad)
	if m == null or mi == null:
		return
	var g := MeshInstance3D.new()
	g.name = "golge"
	g.mesh = m
	mi.add_child(g)


## Kutulardan kurulu küçük modeller (hayvan, tabela): kendi geometrisi gölge düşürür
func golge_tak(n: Node) -> void:
	if n is MeshInstance3D:
		n.material_overlay = golge_mat()
	for c in n.get_children():
		golge_tak(c)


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
		m.surface_set_material(i, mat(dokulu_mu(m, i), occ, tint, emit, salinim(ad)))
	_meshler[k] = m
	return m


## Hayvan: gövde, baş, kuyruk ve dört bacak ayrı düğüm (uretim-araclari/hayvanlar.py). Eklem yerleri veri/hayvanlar.json
static var _hayvan_yer := {}

func hayvan(ad: String, tint := Color(1, 1, 1)) -> Dictionary:
	if _hayvan_yer.is_empty():
		_hayvan_yer = JSON.parse_string(FileAccess.get_file_as_string("res://veri/hayvanlar.json"))
	var J: Dictionary = _hayvan_yer[ad]
	var kok := Node3D.new()
	var s := {"kok": kok, "bac": []}
	for q in ["g", "b", "k"]:
		if not J.has(q):
			continue
		var n := Node3D.new()
		n.position = Vector3(J[q][0], J[q][1], J[q][2])
		var mi := MeshInstance3D.new()
		mi.mesh = mesh("%s_%s" % [ad, q], false, tint)
		n.add_child(mi)
		kok.add_child(n)
		s[q] = n
		s[q + "y"] = n.position.y
	for l in [["o", -1.0, 1.0], ["o", 1.0, -1.0], ["a", -1.0, -1.0], ["a", 1.0, 1.0]]:
		var b := Node3D.new()
		b.position = Vector3(float(J.bx[0 if l[0] == "o" else 1]) * l[1], J[l[0]][1], J[l[0]][2])
		var mi := MeshInstance3D.new()
		mi.mesh = mesh("%s_%s" % [ad, l[0]], false, tint)
		b.add_child(mi)
		kok.add_child(b)
		(s.bac as Array).append([b, l[2]])
	return s


func var_mi(ad: String) -> bool:
	return _meshler_ham.has(ad)


## Büyük sahnedeki (dünya) MeshInstance3D'lere shader takar, kopyalamadan
func boya(mi: MeshInstance3D, occ := false, tint := Color(1, 1, 1), emit := 0.0) -> void:
	for i in mi.mesh.get_surface_count():
		mi.set_surface_override_material(i, mat(dokulu_mu(mi.mesh, i), occ, tint, emit))



## Yeni voxel ağaç/kaya modelleri, eski tree_N / rock_N adlarının yerine geçer (dünya düğümleri bu adlarla yerleştirilir)
func _yeni_dogayi_bagla() -> void:
	for i in 10:
		var k := agac_ad("tree_%d" % i)
		if _meshler_ham.has(k):
			_meshler_ham["tree_%d" % i] = _meshler_ham[k]
	for i in 4:
		var k2 := "yeniKaya_%d" % i
		if _meshler_ham.has(k2):
			_meshler_ham["rock_%d" % i] = _meshler_ham[k2]
