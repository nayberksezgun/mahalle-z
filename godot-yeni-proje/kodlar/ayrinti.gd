extends RefCounted
## Evlerin sokaktaki ayrıntıları: baca, anten, çanak, güneş enerjisi, klima, çamaşır, sarmaşık, afiş, duvar dibinde odun, çöp, koli, saksı, bidon.
## Yerler: veri/ayrinti.json (uretim-araclari/ayrinti_yer.py) · modeller: varliklar/ayrinti.glb (ayrinti_model.py)
## Her ev konumuna göre kendi takımını alır; 16 m'lik kareler tek ağda birleşir. Yalnız görüntüdür, yolu kapatmaz.

const KIR := ["sisli_koru", "kurt_deresi", "degirmendere", "sarikaya", "camlibel", "karanlik_koru", "yaban_tepe", "sarnic"]
const KARE := 16.0


static func kur(o: Node3D) -> void:
	if Oturum.ayar.get("dg", false) or not ResourceLoader.exists("res://varliklar/ayrinti.glb"):
		return
	var yer = JSON.parse_string(FileAccess.get_file_as_string("res://veri/ayrinti.json"))
	if not yer is Dictionary:
		return
	var kir: bool = o.bolge in KIR
	var ev: Array = o.veri.get("yer", []).filter(func(y): return yer.has(y[0]))
	if ev.is_empty():
		return
	Modeller.glb_ekle("res://varliklar/ayrinti.glb")
	var kapi: Array = []
	if o.bina_yon != null:
		kapi = o.bina_yon.liste.map(func(b): return Vector2(b.dx, b.dz))
	var g := {}
	for y in ev:
		var s: float = y[4] if y.size() > 4 else 1.0
		var t := Transform3D(Basis(Vector3.UP, y[3]).scaled(Vector3.ONE * s), Vector3(y[1], 0, y[2]))
		var q: Dictionary = yer[y[0]]
		var rng := RandomNumberGenerator.new()
		rng.seed = hash("%s%d%d" % [y[0], roundi(y[1] * 10), roundi(y[2] * 10)])
		var ek := func(ad: String, p: Vector3, yaw: float, bk := 1.0) -> void:
			var w: Transform3D = t * Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * bk), p)
			var k := Vector2i(floori(w.origin.x / KARE), floori(w.origin.z / KARE))
			if not g.has(k):
				g[k] = []
			g[k].append([ad, w])
		var fab: bool = str(y[0]).begins_with("cl")
		# çatı
		var c: Array = q.c.duplicate()
		var gn := c.filter(func(e): return int(e[3]) == 1)
		if not kir and not fab and not gn.is_empty() and rng.randf() < 0.34:
			var e: Array = gn[rng.randi() % gn.size()]
			ek.call("dtGunes", Vector3(e[0], e[1] + 0.1, e[2]), rng.randf_range(-0.12, 0.12), 0.72)
			c.erase(e)
		for d in [["dtBaca", 0.62 if not fab else 0.3], ["dtCanak", 0.16 if kir else 0.55], ["dtAnten", 0.25 if kir else 0.5], ["dtCanak", 0.0 if kir else 0.2]]:
			if c.is_empty():
				break
			if rng.randf() < float(d[1]):
				var e: Array = c.pop_at(rng.randi() % c.size())
				ek.call(d[0], Vector3(e[0], e[1], e[2]), (rng.randi() % 2) * PI * 0.5 if d[0] == "dtBaca" else rng.randf_range(-0.7, 0.7))
		# ön duvar
		var dv: Array = q.d.filter(func(e): return e[1] * s >= 2.4)   # kapı boyundan yukarısı
		for d in [["dtKlima", 0.0 if kir else 0.6], ["dtCamasir%d" % (rng.randi() % 2), 0.28 if not fab else 0.0], ["dtKlima", 0.0 if kir else 0.25]]:
			if dv.is_empty():
				break
			if rng.randf() < float(d[1]):
				var e: Array = dv.pop_at(rng.randi() % dv.size())
				ek.call(d[0], Vector3(e[0], e[1] + (0.45 if str(d[0]).begins_with("dtCam") else 0.0), e[2]), 0.0)
		var bos := func(x: float, z: float, r: float) -> bool:      # kapının önü açık kalsın
			var w: Vector3 = t * Vector3(x, 0, z)
			return not kapi.any(func(k): return k.distance_to(Vector2(w.x, w.z)) < r)
		for e in q.a:
			if not bos.call(e[0], e[1], 1.2):
				continue
			var r := rng.randf()
			if r < 0.30:
				ek.call("dtSarmasik%d" % (rng.randi() % 2), Vector3(e[0], 0, e[1]), 0.0, rng.randf_range(0.85, 1.2))
			elif r < 0.62 and not kir:
				ek.call("dtAfis%d" % (rng.randi() % 3), Vector3(e[0], rng.randf_range(0.85, 1.1), e[1] + 0.012), 0.0)
		var alt := ["dtOdun", "dtOdun", "dtSaksi", "dtBidon", "dtKoli"] if kir else ["dtCop", "dtCop", "dtKoli", "dtSaksi", "dtBidon", "dtOdun"]
		for e in q.y:
			if rng.randf() < 0.55 and bos.call(e[0], e[1], 1.5):
				ek.call(alt[rng.randi() % alt.size()], Vector3(e[0], 0, e[1] + 0.02), rng.randf_range(-0.12, 0.12))
	var mlz: ShaderMaterial = Modeller.mat(false, true, Color.WHITE, 0.0).duplicate()
	mlz.set_shader_parameter("mz_pencere", 1.0)   # oyuncu arkasındayken görüş penceresi
	for k in g:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var orta := Vector3((k.x + 0.5) * KARE, 0, (k.y + 0.5) * KARE)
		for e in g[k]:
			var w: Transform3D = e[1]
			w.origin -= orta
			st.append_from(Modeller._meshler_ham[e[0]], 0, w)
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.position = orta
		o.add_child(mi)
		mi.material_override = mlz
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
