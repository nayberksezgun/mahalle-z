extends Node3D
## Yeni Burgaz Adası, Korkuteli ve Fabrika: zemin planı, deniz, tepeler, binalar. Veri: uretim-araclari/ada_harita.py (gerçek plan © OpenStreetMap)
const MZ := preload("res://shaderlar/mz.gdshader")
const K := 24.0
var o: Node3D


static func zemin(o: Node3D) -> void:
	var n := float(o.veri.N)
	var m := ShaderMaterial.new()
	m.shader = MZ
	m.set_shader_parameter("atlas", load("res://varliklar/%s_zemin.png" % ({"korkuteli": "kasaba", "fabrika": "celik", "panematikos": "sanat", "hapishane": "hapis", "sessiz_vadi": "vadi", "burgaz": "ada"}.get(o.bolge, o.bolge))))
	m.set_shader_parameter("mz_zemin", 3.0)
	var pm := PlaneMesh.new()
	pm.size = Vector2(n + K * 2.0, n + K * 2.0)
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.material_override = m
	mi.position = Vector3(n / 2.0, 0, n / 2.0)
	o.add_child(mi)
	_tepeler(o, int(n))


## Ormandaki basamaklı yükselti: 16 birimlik parçalar, görünmeyen çizilmez
static func _tepeler(o: Node3D, n: int) -> void:
	var h := FileAccess.get_file_as_bytes("res://veri/%s_yukselti.bin" % o.bolge)
	var kd := int(o.veri.get("vadi", 0))   # vadi: yamaç haritanın dışında da sürer
	var en := n + kd * 2
	var al := func(i: int, j: int) -> float: return h[(j + kd) * en + i + kd] * 0.5 if i >= -kd and j >= -kd and i < n + kd and j < n + kd else 0.0
	var mt := ShaderMaterial.new()
	mt.shader = MZ
	mt.set_shader_parameter("mz_nokta", 0.24)
	mt.set_shader_parameter("mz_pencere", 2.0)      # dibinde kalan oyuncu tepenin arkasında kaybolmasın
	var otl := [Color(0.225, 0.292, 0.135), Color(0.205, 0.270, 0.125), Color(0.262, 0.312, 0.155), Color(0.320, 0.300, 0.175)]
	var r := RandomNumberGenerator.new()
	r.seed = 12
	var cr: Array = o.veri.get("curuf", [])   # fabrikanın cüruf tepesi: kül rengi, yer yer kor
	if o.veri.has("kaya"):   # hapishane burnu: çıplak kaya
		otl = [Color(0.330, 0.335, 0.330), Color(0.285, 0.290, 0.290), Color(0.375, 0.378, 0.365), Color(0.300, 0.315, 0.250)]
	if o.veri.has("sari"):   # bozkır: sarı toprak
		otl = [Color(0.460, 0.375, 0.215), Color(0.415, 0.335, 0.190), Color(0.505, 0.420, 0.250), Color(0.545, 0.455, 0.280)]
	var kaya: bool = o.veri.has("kaya")
	var kul := [Color(0.185, 0.175, 0.172), Color(0.150, 0.145, 0.148), Color(0.225, 0.205, 0.190), Color(0.265, 0.200, 0.160)]
	for bj in range(-kd, n + kd, 16):
		for bi in range(-kd, n + kd, 16):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var say := 0
			for j in range(bj, mini(n + kd, bj + 16)):
				for i in range(bi, mini(n + kd, bi + 16)):
					var y: float = al.call(i, j)
					if y <= 0.0:
						continue
					say += 1
					var cu: bool = not cr.is_empty() and i > cr[0] and j < cr[3]
					for a in 2:
						for b in 2:
							st.set_normal(Vector3.UP)
							st.set_color((kul if cu else otl)[clampi(int(1.5 + 1.6 * sin(i * 0.31 + j * 0.23) + r.randf_range(-0.8, 0.8)), 0, 3)] * r.randf_range(0.95, 1.05))
							for q in [Vector2(0, 0), Vector2(0, 1), Vector2(1, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
								st.add_vertex(Vector3(i + (a + q.x) * 0.5, y, j + (b + q.y) * 0.5))
					for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1)]:
						var k: float = al.call(i + d.x, j + d.y)
						var t := y
						while t > k + 0.01:
							var alt := maxf(t - 0.25, k)
							st.set_normal(Vector3(d.x, 0, d.y))
							st.set_color(((Color(1.0, 0.36, 0.08) if r.randf() < 0.035 else Color(0.120, 0.112, 0.115)) if t == y else Color(0.215, 0.185, 0.170)) * r.randf_range(0.85, 1.1) if cu else (Color(0.300, 0.305, 0.300).lerp(Color(0.200, 0.205, 0.215), 0.5 + 0.5 * sin(t * 4.0 + i * 0.7 + j * 0.5))) if kaya or (kd > 0 and t > 2.6 and t < y) else (Color(0.235, 0.225, 0.135) if t == y else Color(0.420, 0.345, 0.265).lerp(Color(0.315, 0.260, 0.205), 0.5 + 0.5 * sin(t * 5.0 + i * 0.5 + j * 0.4))) * r.randf_range(0.90, 1.08))
							var p0 := Vector3(i, 0, j + 1) if d.y == 1 else Vector3(i + (1 if d.x == 1 else 0), 0, j)
							var p1 := p0 + (Vector3(1, 0, 0) if d.y == 1 else Vector3(0, 0, 1))
							for q in [p0 + Vector3(0, alt, 0), p0 + Vector3(0, t, 0), p1 + Vector3(0, alt, 0), p1 + Vector3(0, alt, 0), p0 + Vector3(0, t, 0), p1 + Vector3(0, t, 0)]:
								st.add_vertex(q)
							t = alt
			if say > 0:
				var mi := MeshInstance3D.new()
				mi.mesh = st.commit()
				mi.material_override = mt
				o.add_child(mi)


func kur(oyun: Node3D) -> void:
	o = oyun
	var gl := {"kasaba": "ksHan", "sehir": "sh_cami"} if o.bolge == "korkuteli" else {"ada": "adHavuz", "sehir": "sh_cami"}
	if o.bolge == "fabrika":
		gl = {"celik": "clFirin", "sehir": "sh_cami"}
	if o.bolge == "panematikos":
		gl = {"sanat": "pmSan", "sehir": "sh_cami"}
	if o.bolge == "sessiz_vadi":
		gl = {"vadi": "vdBelediye", "sehir": "sh_cami"}
	if o.bolge == "hapishane":
		gl = {"hapis": "hpKule", "sehir": "sh_cami"}
	if o.bolge in Oturum.YAN:
		gl = {o.bolge + "_yan": "", "sehir": "sh_cami"}
	for g in gl:
		if gl[g] == "" or not Modeller.var_mi(gl[g]):
			Modeller.glb_ekle("res://varliklar/%s.glb" % g)
	for y in o.veri.yer:
		var s: float = y[4]
		var t := Transform3D(Basis(Vector3.UP, y[3]).scaled(Vector3(s, s, s)), Vector3(y[1], 0, y[2]))
		var ad: String = y[0]
		if ad in ["adSandal0", "adSandal1", "adSandal2", "adYelkenli"]:
			t.origin.y = -0.12
		if ad == "pmKanat":   # değirmenin kanadı (sanat.gd döndürür)
			t.origin.y = 4.85
		if ad == "vdVagon":   # viyadüğün üstünde kalmış
			t.origin.y = 10.45
		var tn := Color(y[5][0], y[5][1], y[5][2]) if y.size() > 5 else Color.WHITE
		var mi: MeshInstance3D = o._tek(ad, t, tn, 0.0, true)
		if mi == null:
			push_warning("model yok " + ad)
			continue
		preload("res://kodlar/sehir.gd").pencere(mi)   # arkasında kalınca görüş penceresi açılır
		Modeller.golge_ek(mi, ad)
		if ad in ["pmKanat", "pmOt", "hpBot", "adSandal0"]:
			mi.set_meta("ad", ad)
		if Modeller.var_mi(ad + "L"):
			var li: MeshInstance3D = o._tek(ad + "L", t, Color.WHITE, 0.85, true)
			if ad == "hpBot":
				li.set_meta("ad", "hpBotL")
			if o.bolge == "korkuteli" and ad != "ksPano":   # mahallenin ışığına bağlı (kasaba.gd)
				li.add_to_group("kasL")
			elif o.bolge == "fabrika":   # makineler çalışınca yanar (celik.gd)
				li.set_meta("ad", ad)
				li.add_to_group("celL")
	preload("res://kodlar/simge.gd").kur(o)      # dükkân simgeleri
	var g2 := {}
	for a in o.veri.yuk:   # tepelerdeki ağaçlar
		o._gruba(g2, a[0], Transform3D(Basis(Vector3.UP, a[3]).scaled(Vector3.ONE * a[4]), Vector3(a[1], a[5] - 0.03, a[2])), Color.WHITE)
	o._gruplari_kur(g2)
