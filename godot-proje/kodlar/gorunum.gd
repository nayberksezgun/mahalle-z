extends RefCounted
## Yeni zemin görünümü: piksel çimen/asfalt/kaldırım, çimen tutamları, doğru adım sesi.
## Ekran görüntüsü onaylanmadan açılmaz (denemek için: -- --yenigor).
const ACIK := false
const OGR := preload("res://kodlar/ogretici_gor.gd")

static var _zm := {}


static func yeni_mi() -> bool:
	return ACIK or "--yenigor" in OS.get_cmdline_user_args()


## Bölge haritasının zemin türleri (0 çimen, 1 yol, 2 kaldırım, 3 toprak, 4 su, 5 kum)
static func tur(bolge: String, n: int, x: float, z: float) -> int:
	if _zm.get("ad", "") != bolge:
		_zm = {"ad": bolge, "t": PackedByteArray()}
		var d = JSON.parse_string(FileAccess.get_file_as_string("res://veri/zemin.json"))
		if d is Dictionary and d.has(bolge):
			_zm.t = Marshalls.base64_to_raw(d[bolge]).decompress(n * n, FileAccess.COMPRESSION_DEFLATE)
	var t: PackedByteArray = _zm.t
	var i := floori(x)
	var j := floori(z)
	if t.size() != n * n or i < 0 or j < 0 or i >= n or j >= n:
		return 0
	return t[j * n + i]


static func boya(c: MeshInstance3D) -> void:
	c.set_meta("zemin", true)
	for i in c.mesh.get_surface_count():
		var m: ShaderMaterial = c.get_surface_override_material(i)
		m.set_shader_parameter("mz_zemin", 1.0)


## Çimen tutamları: [ad, x, z, dönüş, ölçek]
static func tutamlar(o: Node3D) -> Array:
	var L: Array = []
	if Oturum.ayar.get("dg", false):   # düşük grafik: tutam yok
		return L
	var n := int(o.veri.N)
	for t in 3:
		Modeller._meshler_ham["cimTutam_%d" % t] = OGR.tutam(t)
	var gr := FastNoiseLite.new()
	gr.seed = 5
	gr.frequency = 0.06
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	for k in int(n * n * 0.16):
		var x := rng.randf() * n
		var z := rng.randf() * n
		if gr.get_noise_2d(x, z) + rng.randf_range(-0.35, 0.35) < 0.0 or tur(o.bolge, n, x, z) != 0:
			continue
		if o.engel[clampi(int(z * 2.0), 0, o.R2 - 1) * o.R2 + clampi(int(x * 2.0), 0, o.R2 - 1)] != 0:
			continue
		L.append(["cimTutam_%d" % (2 if rng.randf() < 0.1 else rng.randi() % 2), x, z, rng.randf() * TAU, rng.randf_range(0.7, 1.35)])
	return L
