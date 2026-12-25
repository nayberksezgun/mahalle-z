extends "res://kodlar/heli_giris.gd"
## Final, "belgeleri yayınla": Rasim iskeleye döner, Atlas halata tutunur, helikopter vapurun arkasından gider.
const VARIS := 3.4       # iskelenin üstünde asılı kalma başı
const YUK := 4.4         # asılı kaldığı yükseklik
var git_t := -1.0        # gidiş başlayalı geçen süre (-1: bekliyor)
var tut := 0.0           # Atlas'ın halata tutunması 0..1
var adam: Node3D
var _y0 := 0.0


func baslat(oyun: Node3D, x: float, z: float, yer: float) -> void:
	kur(oyun)
	_hx = x
	_hz = z
	_t = 0.0
	position.y = yer
	_toz.position = Vector3(_hx, 0.1, _hz)
	_yerlestir(0.0)


func hazir() -> bool:
	return _t > VARIS + 1.0


func _poz(t: float) -> Vector3:
	var ust := Vector3(_hx, YUK, _hz + 0.5)
	if t < VARIS:
		return Vector3(_hx - 15.0, 9.5, _hz - 8.0).lerp(ust, 1.0 - pow(1.0 - t / VARIS, 2.6))
	var a := t - VARIS
	var p := ust + Vector3(sin(a * 1.6) * 0.12, sin(a * 2.4) * 0.09, sin(a * 1.1) * 0.1) * minf(1.0, a)
	if git_t >= 0.0:
		var g := maxf(0.0, git_t + t - _t)
		p += Vector3(0.34 * g * g, minf(3.4, 0.55 * g + 0.08 * g * g), -0.10 * g * g)
	return p


func _yerlestir(dt: float) -> void:
	var p := _poz(_t)
	var v := (_poz(_t + 0.08) - p) / 0.08
	_n.position = p
	var gel := 0.0 if git_t < 0.0 else smoothstep(0.0, 1.6, git_t)
	var egim := clampf((VARIS - _t) * 0.05, 0.0, 0.07) - clampf(Vector2(v.x, v.z).length() * 0.03, 0.0, 0.24) * gel
	_n.basis = Basis.from_scale(Vector3.ONE * OLCEK) * Basis(Vector3.UP, lerpf(-0.42, 0.18, gel)) * Basis(Vector3.RIGHT, sin(_t * 1.9) * 0.03) * Basis(Vector3.BACK, egim)
	for i in _rot.size():
		_rot[i].rotate_y(HIZ[tur - 1][0] * dt * (-1.0 if i == 1 else 1.0))
	if _kuyruk:
		_kuyruk.rotate_z(HIZ[tur - 1][1] * dt)
	for l in _isik:
		l.visible = str(l.get_meta("tur")) == "b" or fmod(_t, 1.0) < 0.5
	_golge.position = Vector3(p.x + 0.4, 0.02, p.z + 0.3)
	_golge.scale = Vector3.ONE * (0.75 + p.y * 0.06)
	_golge.visible = p.x < 183.0 and p.y < 9.0
	_toz.emitting = _t > VARIS - 1.0 and git_t < 1.2
	_halat_ciz(p)
	var g := clampf(_t / 2.6, 0.0, 1.0) * (1.0 - smoothstep(1.5, 7.5, git_t))
	_ses.volume_db = linear_to_db(maxf(0.0005, g * g * 0.6))


## Halatın üst ucundan s metre aşağıdaki nokta; giderken geriye savrulur
func _halat_yeri(p: Vector3, s: float) -> Vector3:
	var u := s / YUK
	var geri := smoothstep(0.3, 2.6, git_t) * 1.5
	var sal := sin(_t * 2.6 - s * 1.1) * lerpf(0.10, 0.03, tut) * u
	return Vector3(p.x + sal - geri * u * u, p.y - 0.05 - s * (1.0 - 0.10 * geri * u), p.z - 0.5 + HALAT_Z + 0.12)


func _halat_ciz(p: Vector3) -> void:
	var acik := smoothstep(VARIS - 0.4, VARIS + 0.8, _t)
	_halat.visible = acik > 0.0
	var n := mini(LOKMA_N, ceili((YUK - 0.1) * acik / LOKMA))
	for i in LOKMA_N:
		var t := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.001), p)
		if i < n:
			t = Transform3D(Basis(Vector3.UP, i * 0.75) * Basis(Vector3.BACK, 0.22), _halat_yeri(p, i * LOKMA))
		_halat.multimesh.set_instance_transform(i, t)
	if adam != null and tut > 0.0:   # tırmanırken kapıya yaklaşır
		var s := lerpf(YUK - 1.75, 2.1, smoothstep(0.0, 4.5, git_t))
		var h := _halat_yeri(p, s)
		adam.position = Vector3(_hx, _y0, _hz).lerp(Vector3(h.x, h.y - 1.45 + position.y, h.z - HALAT_Z - 0.06), tut)
		adam.yaw = PI
		adam.tirman = tut
		adam.poz()


func tutun(k: Node3D) -> void:
	adam = k
	_y0 = k.position.y
	create_tween().tween_property(self, "tut", 1.0, 0.7).set_trans(Tween.TRANS_SINE)


func _arayuz(_acik: bool) -> void:
	pass


func _process(dt: float) -> void:
	_t += dt
	if git_t >= 0.0:
		git_t += dt
	_yerlestir(dt)
