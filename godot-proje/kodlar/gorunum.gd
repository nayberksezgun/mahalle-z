extends RefCounted
## Yeni zemin görünümü: piksel çimen/asfalt/kaldırım, çimen tutamları, doğru adım sesi.
## 2026-12-23 onaylandı.
const ACIK := true
const OGR := preload("res://kodlar/ogretici_gor.gd")

const OT_BOY := [0.372, 0.609, 0.517]   # örnek tutamların ortalama yaprak boyu (ot_model.py yazar)
const OT_L := 0.80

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


## Haritanın kendi otları: yerleri veri/ot/<bölge>.bin (uretim-araclari/bolge_paket.py), modeli tek (varliklar/ot.glb)
static func otlar(o: Node3D) -> Array:
	var L: Array = []
	var b := FileAccess.get_file_as_bytes("res://veri/ot/%s.bin" % o.bolge)
	if b.is_empty() or not Modeller.var_mi("ot_0"):
		return L
	var adim := 16 if Oturum.ayar.get("dg", false) else 8   # düşük grafik: yarısı
	for i in range(0, b.size() - 7, adim):
		var x := b.decode_u16(i) * 0.01
		var z := b.decode_u16(i + 2) * 0.01
		var t := mini(b[i + 6], 2)
		var c := b[i + 5] / 160.0 * OT_L * (0.82 + 0.06 * float((i / 8) % 6))
		L.append(["ot_%d" % t, x, z, float((i * 37) % 628) * 0.01, b[i + 4] / 200.0 / OT_BOY[t] * 1.05, Color(c, c, c)])
	return L
