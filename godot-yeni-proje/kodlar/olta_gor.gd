extends Node3D
## Oltanın görüntüsü: atış, misina, suda sallanan şamandıra, halkalar, balık vurunca bükülen kamış ve sudan çıkan balık.
const EFEKT := preload("res://kodlar/efekt.gd")
var o: Node3D
var b: Node                 # balik.gd
var _ip := ImmediateMesh.new()
var _ipm: MeshInstance3D
var _sam: Node3D            # şamandıra
var _hedef := Vector3.ZERO
var _uc := Vector3.ZERO
var _halka: Array = []      # [x, z, yaş]
var _hm := ImmediateMesh.new()
var _t := 0.0
var _ht := 0.0
var _zip := 0.0             # suda zıplayan balık (kıyıda gezerken)


func kur(oyun: Node3D, balik: Node) -> void:
	o = oyun
	b = balik
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	for q in [_ip, _hm]:
		var mi := MeshInstance3D.new()
		mi.mesh = q
		mi.material_override = m
		mi.top_level = true
		mi.extra_cull_margin = 12.0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		if q == _ip:
			_ipm = mi
	_sam = Node3D.new()
	for q in [[Vector3(0.11, 0.07, 0.11), 0.05, "#c8342a"], [Vector3(0.11, 0.05, 0.11), -0.01, "#ece4d0"], [Vector3(0.03, 0.09, 0.03), 0.12, "#2b2622"]]:
		var mk := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = q[0]
		var mt := StandardMaterial3D.new()
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mt.albedo_color = Color(q[2])
		bm.material = mt
		mk.mesh = bm
		mk.position.y = q[1]
		_sam.add_child(mk)
	_sam.visible = false
	add_child(_sam)


## Su tarafında, kıyıdan biraz açıkta bir nokta
func hedefle(x: float, z: float) -> void:
	var y := Vector2(x - o.px, z - o.pz)
	var u := y.normalized()
	var p := Vector2(x, z)
	for e in [1.6, 1.1, 0.6]:
		var q: Vector2 = Vector2(x, z) + u * float(e)
		if o.suda_mi(q.x, q.y) or _golette(q):
			p = q
			break
	_hedef = Vector3(p.x, 0.05, p.y)


func _golette(q: Vector2) -> bool:
	var g: Dictionary = o.veri.pond if o.veri.pond else {}
	return not g.is_empty() and Vector2((q.x - g.x) / g.rx, (q.y - g.z) / g.rz).length() < 0.8


func halka(x: float, z: float) -> void:
	_halka.append([x, z, 0.0])


## Tutulan balık sudan sıçrayıp oyuncuya gelir
func cikar(kind: String, n := 1) -> void:
	halka(_hedef.x, _hedef.z)
	EFEKT.patla(o, _hedef.x, _hedef.z, Color("#cfe6ea"), 12, 0.15, 2.6, 0.06)
	for i in n:
		var sp := Sprite3D.new()
		sp.texture = preload("res://kodlar/esya.gd").ikon(kind)
		if sp.texture == null:
			sp.queue_free()
			return
		sp.pixel_size = 0.0075
		sp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sp.shaded = false
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		o.add_child(sp)
		var a := _hedef
		var tw := sp.create_tween()
		tw.tween_interval(i * 0.12)
		tw.tween_method(func(u: float) -> void:
			var s := Vector3(o.px, 1.0, o.pz)
			sp.position = a.lerp(s, u) + Vector3(0, sin(u * PI) * 1.5, 0)
			sp.flip_h = fmod(u * 6.0, 2.0) < 1.0, 0.0, 1.0, 0.55)
		tw.tween_callback(sp.queue_free)


func kare(dt: float) -> void:
	_t += dt
	_halkalar(dt)
	_ip.clear_surfaces()
	if not b.on:
		_sam.visible = false
		o.oyuncu.olta = move_toward(o.oyuncu.olta, 0.0, dt * 6.0)
		_kiyida(dt)
		return
	var k: Node3D = o.oyuncu
	k.olta = move_toward(k.olta, 1.0, dt * 7.0)
	var aci := -0.75
	match str(b.st):
		"cast":      # geriye alır, ileri savurur
			var u := clampf(b.ct / 0.9, 0.0, 1.0)
			aci = lerpf(-0.75, -2.5, smoothstep(0.0, 0.42, u)) if u < 0.45 else lerpf(-2.5, -0.35, smoothstep(0.45, 0.62, u))
			if u > 0.62:
				aci = lerpf(-0.35, -0.75, (u - 0.62) / 0.38)
		"bite":
			var ger: float = 0.35 + 0.65 * clampf(b.pg, 0.0, 1.0) + (0.25 if o.vur_basili else 0.0)
			aci = -0.75 - 0.75 * ger + sin(_t * 31.0) * 0.05
		"reel":
			aci = lerpf(-0.75, -1.5, sin(clampf(b.ct / 0.9, 0.0, 1.0) * PI))
		_:
			aci += sin(_t * 1.3) * 0.03
	k.olta_a = aci
	k.poz()
	if k._tool_mi == null or k._tool_mi.mesh == null:
		return
	var ab: AABB = k._tool_mi.mesh.get_aabb()
	_uc = k._tool_mi.global_transform * Vector3(ab.get_center().x, ab.get_center().y, ab.end.z)
	var s := _hedef
	match str(b.st):
		"cast":
			var u := clampf((b.ct - 0.5) / 0.55, 0.0, 1.0)
			if b.ct < 0.5:
				s = _uc + Vector3(0, -0.35, 0)
			else:
				s = _uc.lerp(_hedef, u) + Vector3(0, sin(u * PI) * 1.3, 0)
				if u >= 1.0 and not has_meta("dustu"):
					set_meta("dustu", 1)
					halka(_hedef.x, _hedef.z)
					EFEKT.patla(o, _hedef.x, _hedef.z, Color("#cfe6ea"), 5, 0.1, 1.4, 0.045)
					Ses.cal("adimSu", 0.7)
		"wait":
			s.y = 0.05 + sin(_t * 2.1) * 0.015
			_ht -= dt
			if _ht <= 0.0:      # balık yaklaştıkça şamandıra titrer
				_ht = 0.35 if b.t < 1.0 else randf_range(1.4, 2.6)
				halka(s.x, s.z)
			if b.t < 1.0:
				s.y -= 0.05 * absf(sin(_t * 14.0))
		"bite":
			s += Vector3(sin(_t * 3.1) * 0.35, -0.05 - 0.04 * absf(sin(_t * 9.0)), cos(_t * 2.3) * 0.25)
			_ht -= dt
			if _ht <= 0.0:
				_ht = 0.28
				halka(s.x, s.z)
				if randf() < 0.45:
					EFEKT.patla(o, s.x, s.z, Color("#cfe6ea"), 4, 0.1, 1.8, 0.045)
		"reel":
			s = _hedef.lerp(_uc, smoothstep(0.1, 0.9, b.ct / 0.9))
	if b.st != "cast":
		remove_meta("dustu") if has_meta("dustu") else null
	_sam.visible = true
	_sam.position = s
	_sam.rotation.z = sin(_t * 2.4) * 0.12
	var sark := 0.05 if b.st == "bite" else (0.45 if b.st == "wait" else 0.2)
	_misina(_uc, s + Vector3(0, 0.15, 0), sark)


func _misina(a: Vector3, c: Vector3, sark: float) -> void:
	var yan := Vector3(0.008, 0, 0)
	_ip.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 13:
		var u := i / 12.0
		var p := a.lerp(c, u) - Vector3(0, sin(u * PI) * sark, 0)
		_ip.surface_set_color(Color(0.95, 0.95, 0.9, 0.75))
		_ip.surface_add_vertex(p - yan)
		_ip.surface_set_color(Color(0.95, 0.95, 0.9, 0.75))
		_ip.surface_add_vertex(p + yan)
	_ip.surface_end()


func _halkalar(dt: float) -> void:
	_hm.clear_surfaces()
	for i in range(_halka.size() - 1, -1, -1):
		_halka[i][2] += dt
		if _halka[i][2] > 1.1:
			_halka.remove_at(i)
	if _halka.is_empty():
		return
	_hm.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for h in _halka:
		var u: float = h[2] / 1.1
		var r0 := 0.10 + 0.55 * u
		var r1 := r0 + 0.05 * (1.0 - u) + 0.015
		var c := Color(0.85, 0.95, 0.97, 0.55 * (1.0 - u))
		for i in 14:
			var a0 := i / 14.0 * TAU
			var a1 := (i + 1) / 14.0 * TAU
			var P := []
			for q in [[a0, r0], [a0, r1], [a1, r1], [a0, r0], [a1, r1], [a1, r0]]:
				P.append(Vector3(h[0] + cos(q[0]) * q[1], 0.045, h[1] + sin(q[0]) * q[1] * 0.8))
			for p in P:
				_hm.surface_set_color(c)
				_hm.surface_add_vertex(p)
	_hm.surface_end()


## Kıyıda gezerken arada bir balık sıçrar: burada balık olduğu görülsün
func _kiyida(dt: float) -> void:
	_zip -= dt
	if _zip > 0.0 or o.ic or o.olu or Oturum.kapali(o.bolge):
		return
	_zip = randf_range(3.5, 8.0)
	for i in 14:
		var p := Vector2(o.px, o.pz) + Vector2.from_angle(randf() * TAU) * randf_range(3.0, 8.5)
		if (o.suda_mi(p.x, p.y) and o.suda_mi(p.x + 0.7, p.y) and o.suda_mi(p.x - 0.7, p.y)) or (_golette(p) and o.bolge != "ogretici"):
			halka(p.x, p.y)
			if randf() < 0.55:
				var ey: Vector3 = _hedef
				var sp := Sprite3D.new()
				sp.texture = preload("res://kodlar/esya.gd").ikon("balik")
				sp.pixel_size = 0.0045
				sp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				sp.shaded = false
				sp.modulate = Color(0.75, 0.82, 0.88)
				sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
				sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
				o.add_child(sp)
				var yn := 1.0 if randf() < 0.5 else -1.0
				sp.flip_h = yn < 0.0
				var tw := sp.create_tween()
				tw.tween_method(func(u: float) -> void:
					sp.position = Vector3(p.x + yn * (u - 0.5) * 0.9, sin(u * PI) * 0.55, p.y)
					sp.rotation.z = -yn * (u - 0.5) * 1.6, 0.0, 1.0, 0.5)
				tw.tween_callback(func() -> void:
					halka(p.x + yn * 0.45, p.y)
					sp.queue_free())
				_hedef = ey
				if Vector2(o.px, o.pz).distance_to(p) < 6.0:
					Ses.cal("adimSu", 0.25, 1.3)
			return
