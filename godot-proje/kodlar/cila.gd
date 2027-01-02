extends Node3D
## Görüntü cilası: ateş haleleri, yerde süzülen pus, köşe kararması, kenar yumuşatma. Işık hesabı shaderlar/cila.gdshaderinc içinde.
## Düşük grafikte kapalıdır (mz_cila 0: eski görüntü).

var o: Node3D
var acik := false
var _hale: Array = []
var _pus: Array = []
var _kose: CanvasLayer
var _t := 0.0


func kur(oyun: Node3D) -> void:
	o = oyun
	o.add_child(self)
	for i in 4:
		_hale.append(_perde(5.2, _mat(_daire(0.97), true)))
	for i in 7:
		var m := _perde(1.0, _mat(_daire(0.98), false))
		m.mesh = m.mesh.duplicate()
		m.mesh.size = Vector2(9.0 + (i % 3) * 2.5, 3.4 + (i % 2) * 1.2)
		_pus.append([m, Vector2(randf_range(-9, 9), randf_range(-11, 7)), randf_range(0.12, 0.35), randf() * TAU])
	_kose = CanvasLayer.new()
	_kose.layer = 0
	add_child(_kose)
	var tr := TextureRect.new()
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color(0.01, 0.01, 0.03, 0.0))
	g.gradient.set_color(1, Color(0.01, 0.01, 0.03, 0.55))
	g.gradient.set_offset(0, 0.55)
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.48)
	g.fill_to = Vector2(1.08, 1.0)
	tr.texture = g
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kose.add_child(tr)
	ayarla()


func ayarla() -> void:
	acik = not Oturum.ayar.get("dg", false)
	RenderingServer.global_shader_parameter_set("mz_cila", 1.0 if acik else 0.0)
	_kose.visible = acik
	visible = acik
	yumusat()


## Kenar yumuşatma: cihaz zorlanıyorsa (çözünürlük düşmüşse) kapanır
func yumusat() -> void:
	var m := Viewport.MSAA_DISABLED
	if acik and o._cz >= 0.99 and o._yazilim != 1:
		m = Viewport.MSAA_4X if o._pc else Viewport.MSAA_2X
	if get_viewport().msaa_3d != m:
		get_viewport().msaa_3d = m


func _exit_tree() -> void:
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED


func _daire(uc: float) -> GradientTexture2D:
	var t := GradientTexture2D.new()
	t.gradient = Gradient.new()
	t.gradient.set_color(0, Color(1, 1, 1, 1))
	t.gradient.set_color(1, Color(1, 1, 1, 0))
	t.gradient.add_point(0.45, Color(1, 1, 1, 0.34))
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(uc, 0.5)
	t.width = 64
	t.height = 64
	return t


func _mat(t: Texture2D, ekle: bool) -> StandardMaterial3D:
	var s := StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if ekle:
		s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	s.albedo_texture = t
	s.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	s.no_depth_test = ekle
	s.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	return s


func _perde(boy: float, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE * boy
	mi.mesh = q
	mi.material_override = m
	mi.visible = false
	add_child(mi)
	return mi


func _process(dt: float) -> void:
	if not acik:
		return
	_t += dt
	var nt: float = o._gece()
	var ici: bool = o.ic or Oturum.kapali(o.bolge)
	var k := 0
	if not o.ic:
		for f in o.veri.fires + o.veri.get("kampAtes", []) + o.insa_yon.atesler():
			if k < 4 and absf(f[0] - o.px) < 9.0 and absf(f[1] - o.pz) < 14.0:
				var h: MeshInstance3D = _hale[k]
				h.visible = true
				h.position = Vector3(f[0], 0.95, f[1])
				h.material_override.albedo_color = Color(1.0, 0.45, 0.14, (0.08 + 0.26 * nt) * (0.92 + 0.08 * sin(_t * 9.0 + k)))
				k += 1
	for i in range(k, 4):
		_hale[i].visible = false
	# pus: gece, sabah ve yağışta; oyuncunun çevresinde dolanır
	var tod: float = o.tod
	var sabah := smoothstep(0.0, 0.02, tod) * (1.0 - smoothstep(0.08, 0.16, tod))
	var guc := 0.0 if ici else maxf(nt * 0.55, sabah) + 0.35 * float(o.hava_yon.yagis)
	for q in _pus:
		var m: MeshInstance3D = q[0]
		m.visible = guc > 0.03
		if not m.visible:
			continue
		q[1].x += q[2] * dt
		var x := fposmod(q[1].x - o.px + 11.0, 22.0) - 11.0
		var z := fposmod(q[1].y - o.pz + 14.0, 23.0) - 14.0
		var kn := smoothstep(11.0, 7.0, absf(x)) * smoothstep(-14.0, -9.0, z) * smoothstep(9.0, 5.0, z)
		m.position = Vector3(o.px + x, 0.75 + 0.15 * sin(_t * 0.4 + q[3]), o.pz + z)
		var rk := Color(0.42, 0.52, 0.70).lerp(Color(0.80, 0.82, 0.80), 1.0 - nt)
		rk.a = 0.15 * guc * kn * (0.75 + 0.25 * sin(_t * 0.3 + q[3] * 2.0))
		m.material_override.albedo_color = rk
