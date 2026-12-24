extends Node
## İnşaat: karakter yapının çevresinde çekiç sallar, malzeme yığından uçup yerine oturur, yapı parça parça yükselir.
## Joystick oynatınca, vurunca ya da uzaklaşınca durur; durup yanında bekleyince kendiliğinden sürer. İlerleme kayda girer.

const CUBUK := preload("res://kodlar/cubuk.gd")
const EFEKT := preload("res://kodlar/efekt.gd")
const RENK := {"odun": "#7a5636", "kalas": "#b98a52", "dal": "#6a4a2e", "kumas": "#b9ab8c", "tas": "#7f7d76", "demir": "#8d949a", "kontrplak": "#c9a468", "celik": "#a4acb2", "civi": "#8d949a", "deri": "#8a5a34", "bosKonserve": "#a9aeb0", "su": "#5f9fc0"}
const SES := {"odun": "bwood", "kalas": "bwood", "dal": "bwood", "kontrplak": "bwood", "demir": "bmetal", "celik": "bmetal", "civi": "bmetal", "bosKonserve": "bmetal", "tas": "place", "kumas": "cali", "deri": "cali", "su": "place"}

var o: Node3D
var insa: Node
var b: Dictionary = {}
var _kok: Node3D
var _mi: MeshInstance3D
var _mats: Array = []
var _golge: Node3D
var _bar: Control
var _iskele: Array = []
var _yigin: Array = []
var _malz: Array = []
var _yerler: Array = []
var _yi := 0
var _yol: Array[Vector2] = []
var _yol_t := 0.0
var _yolda := false   # yer uzaktan seçildi: önce oraya yürüyor
var _bek := 0.0       # oyuncu başka iş yapıyor
var _ct := 0.0        # çekiç saati
var _n := 0
var _p := 0.0         # görünen kısım
var _ph := 0.0
var _hasar := 0
var _hx := 1.0
var _hz := 1.0
var _H := 1.0
var _hucre: Array = []
static var _sh: Shader


func kur(oyun: Node3D, ins: Node) -> void:
	o = oyun
	insa = ins


func aktif() -> bool:
	return not b.is_empty()


func calisiyor() -> bool:
	return aktif() and _bek <= 0.0 and (_yakin() or _yolda)


func yakinlik() -> float:
	return 1.0 if not calisiyor() else (0.80 if maxf(_hx, _hz) > 1.0 else 0.60)


## Kamera oyuncuyla yapının arasına bakar
func kadraj() -> Vector2:
	if not calisiyor() or b.ic:
		return Vector2.ZERO
	return (Vector2(b.x, b.z) - Vector2(o.px, o.pz)) * 0.55


func _yakin() -> bool:
	return bool(b.ic) == bool(o.ic) and Vector2(o.px - float(b.x), o.pz - float(b.z)).length() < 5.0


static func _golgelendirici() -> Shader:
	if _sh == null:   # mz.gdshader'ın aynısı + yükseldikçe açılan parçalar
		_sh = Shader.new()
		var k: String = preload("res://shaderlar/mz.gdshader").code
		k = k.replace("varying vec3 wpos;", "varying vec3 wpos;\nvarying vec3 insl;\nuniform float ins_hay = 0.0;\nuniform float ins_p = 0.0;\nuniform float ins_h = 1.0;")
		k = k.replace("void vertex() {", "void vertex() {\n	insl = VERTEX;")
		k = k.replace("void fragment() {", "void fragment() {\n	vec3 ih = floor(insl * vec3(2.6, 6.6, 2.6) + 0.02);\n	float ie = clamp(ih.y / 6.6 / ins_h, 0.0, 1.0) * 0.84 + hsh(vec2(ih.x + ih.z * 7.0 + 40.0, ih.y * 3.0 + ih.z + 40.0)) * 0.15;\n	if (ie >= ins_p) discard;\n	if (ins_hay > 0.5 && mod(floor(FRAGCOORD.x) + floor(FRAGCOORD.y), 2.0) < 1.0) discard;")
		k = k.replace("	ALBEDO = col;", "	ALBEDO = col * (1.0 + 0.55 * (1.0 - smoothstep(0.0, 0.05, ins_p - ie)) * (1.0 - step(0.995, ins_p)));")
		_sh.code = k
	return _sh


func _kutu(boy: Vector3, renk: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = boy
	mi.mesh = bm
	mi.material_override = Modeller.mat(false, false, Color(renk))
	return mi


func basla(is_: Dictionary) -> void:
	temizle()
	b = is_
	var k: String = b.k
	var Y: Array = insa.YAPILAR[k]
	var sv := int(b.get("sv", 0))      # ev büyütme: yeni seviye
	var gerek: Dictionary = Y[2]
	if sv > 0:
		gerek = insa.BOSTAN_UP[sv][2] if k == "garden" else insa.YUKSELT[sv][2]
	_hx = insa.EV_YARI[sv].x if k == "home" else float(Y[5])
	_hz = insa.EV_YARI[sv].y if k == "home" else float(Y[6])
	if k == "garden":
		var by: Vector2 = insa.BOSTAN_YARI[sv if sv > 0 else insa.bostan_sev]
		_hx = by.x
		_hz = by.y
	_hasar = o.hasar_say
	_ct = 0.0
	_n = 0
	_ph = clampf(float(b.t) / float(b.s), 0.0, 1.0)
	_p = _ph
	_kok = Node3D.new()
	_kok.transform = Transform3D(Basis(Vector3.UP, float(b.r)), Vector3(b.x, 0, b.z))
	o.add_child(_kok)
	# yapının kendisi, parça parça açılan malzemeyle
	var ad: String = insa.BOSTAN_MESH[sv] if k == "garden" and sv > 0 else insa.model_ad(k, sv)
	var ham: Mesh = Modeller.mesh(ad, false, Color(0.75, 0.78, 0.85) if k == "barikat3" else Color(1, 1, 1))
	_mi = MeshInstance3D.new()
	_mi.mesh = ham
	_H = maxf(0.3, ham.get_aabb().end.y)
	_mats = []
	for i in ham.get_surface_count():
		var m: ShaderMaterial = (ham.surface_get_material(i) as ShaderMaterial).duplicate()
		m.shader = _golgelendirici()
		m.set_shader_parameter("ins_h", _H)
		m.set_shader_parameter("ins_p", _p)
		_mi.set_surface_override_material(i, m)
		_mats.append(m)
	_kok.add_child(_mi)
	if not b.ic:
		var gk := Node3D.new()
		_kok.add_child(gk)
		Modeller.golge_ek(gk, ad)
		_golge = gk
	# kireçle çizilmiş yer; büyük yapıda köşe direkleri ve kuşak
	for s in [-1.0, 1.0]:
		for q in [[Vector3(_hx * 2 + 0.1, 0.012, 0.05), Vector3(0, 0.012, s * (_hz + 0.05))], [Vector3(0.05, 0.012, _hz * 2 + 0.1), Vector3(s * (_hx + 0.05), 0.012, 0)]]:
			var c := _kutu(q[0], "#d8d2be")
			c.position = q[1]
			_kok.add_child(c)
			_iskele.append(c)
		if _H > 1.3 and not b.ic:
			for s2 in [-1.0, 1.0]:
				var d := _kutu(Vector3(0.09, _H + 0.25, 0.09), "#8a6a42")
				d.position = Vector3(s * (_hx + 0.16), (_H + 0.25) / 2.0, s2 * (_hz + 0.16))
				d.rotation = Vector3(0.02 * s2, 0, 0.025 * s)
				_kok.add_child(d)
				_iskele.append(d)
			var g := _kutu(Vector3(_hx * 2 + 0.6, 0.07, 0.07), "#9c7a4c")
			g.position = Vector3(0, _H * 0.62, s * (_hz + 0.2))
			_kok.add_child(g)
			_iskele.append(g)
			var g2 := _kutu(Vector3(0.07, 0.07, _hz * 2 + 0.6), "#9c7a4c")
			g2.position = Vector3(s * (_hx + 0.2), _H * 0.68, 0)
			_kok.add_child(g2)
			_iskele.append(g2)
	# içine yürünmesin: yer şimdiden dolu
	_hucre = []
	if Y[7] and not b.ic:
		insa._bitki(k, sv, b.x, b.z, b.r)
		for h in insa._kapsam(k, b.x, b.z, b.r, sv):
			if h.x >= 0 and h.y >= 0 and h.x < o.R2 and h.y < o.R2 and o.engel[h.y * o.R2 + h.x] == 0:
				o.engel[h.y * o.R2 + h.x] = 1
				_hucre.append(h.y * o.R2 + h.x)
		if not o.bos_mu(o.px, o.pz, 0.28):
			o._serbest_yer()
	_yer_sec()
	_yigin_kur(gerek)
	_bar = CUBUK.yeni(o, str(Y[0]) if sv == 0 or k == "garden" else ["", "Kütük Kulübe", "Taş Ev"][sv])
	_yi = 0
	_bek = 0.0
	_git()
	_yolda = float(b.t) <= 0.0 and not _yol.is_empty()


## Karakterin duracağı noktalar: büyük yapıda önünde ve yanlarında dolaşır, küçükte arkasına geçer (yapı önde görünsün)
func _yer_sec() -> void:
	_yerler = []
	var buyuk := maxf(_hx, _hz) > 1.0
	var ad: Array = []
	var bz := Basis(Vector3.UP, float(b.r))
	for q in [Vector2(-1, 0.0), Vector2(-1, 0.75), Vector2(-0.55, 1), Vector2(0.15, 1), Vector2(0.75, 1), Vector2(1, 0.55), Vector2(1, -0.2), Vector2(0.5, -1), Vector2(-0.4, -1)]:
		var v := bz * Vector3(q.x * (_hx + (0.48 if absf(q.x) == 1.0 else 0.0)), 0, q.y * (_hz + (0.48 if absf(q.y) == 1.0 else 0.0)))
		var p := Vector2(float(b.x) + v.x, float(b.z) + v.z)
		if (_ic_bos(p) if b.ic else o.bos_mu(p.x, p.y, 0.26)):
			ad.append([p, v.z])
	if ad.is_empty():
		return
	if buyuk:
		var on := ad.filter(func(e): return e[1] > -0.45)
		_yerler = (on if on.size() > 0 else ad).map(func(e): return e[0])
		var ilk := 0   # en yakından başla
		for i in _yerler.size():
			if Vector2(o.px, o.pz).distance_to(_yerler[i]) < Vector2(o.px, o.pz).distance_to(_yerler[ilk]):
				ilk = i
		_yerler = _yerler.slice(ilk) + _yerler.slice(0, ilk)
	else:
		# alçaksa arkasında, boyu varsa yanında dursun: ikisi de görünsün
		var puan := func(e): return (absf(e[1] - 0.15) if _H > 0.8 else e[1]) + Vector2(o.px, o.pz).distance_to(e[0]) * 0.25
		ad.sort_custom(func(x, y): return puan.call(x) < puan.call(y))
		_yerler = [ad[0][0]]


func _ic_bos(p: Vector2) -> bool:
	return absf(p.x - insa.ODA_M.x) < insa.ODA_B.x / 2.0 - 0.3 and absf(p.y - insa.ODA_M.y) < insa.ODA_B.y / 2.0 - 0.3 and not insa.ic_carp(p.x, p.y)


func _yigin_kur(req: Dictionary) -> void:
	_malz = []
	for k in req:
		for i in clampi(ceili(int(req[k]) / 3.0), 1, 4):
			_malz.append(str(k))
	_malz.shuffle()
	if b.ic:
		return
	var p := Vector3.INF
	for q in [Vector3(-_hx - 1.15, 0, _hz + 0.35), Vector3(_hx + 1.15, 0, _hz + 0.35), Vector3(-_hx - 1.2, 0, -_hz * 0.4), Vector3(_hx + 1.2, 0, -_hz * 0.4)]:
		var w := _kok.transform * (q as Vector3)
		if o.bos_mu(w.x, w.z, 0.4):
			p = q
			break
	if p == Vector3.INF:
		return
	var sira := _malz.duplicate()
	sira.sort()
	for i in sira.size():
		var k: String = sira[i]
		var boy := Vector3(0.24, 0.2, 0.24) if k == "tas" else (Vector3(0.42, 0.09, 0.32) if k in ["kumas", "deri"] else (Vector3(0.62, 0.06, 0.14) if k in ["kalas", "kontrplak"] else (Vector3(0.34, 0.08, 0.12) if k in ["demir", "celik", "civi"] else Vector3(0.7, 0.12, 0.12))))
		var c := _kutu(boy, RENK.get(k, "#8a6a42"))
		c.position = p + Vector3((i % 2) * 0.05 - 0.02, 0.07 + (i / 3) * 0.13, (i % 3) * 0.17 - 0.17)
		c.rotation.y = randf_range(-0.12, 0.12)
		_kok.add_child(c)
		_yigin.append(c)


func _git() -> void:
	_yol = []
	_yol_t = 0.0
	if _yerler.is_empty():
		return
	var ben := Vector2(o.px, o.pz)
	for _d in _yerler.size():
		var h: Vector2 = _yerler[_yi % _yerler.size()]
		if ben.distance_to(h) <= 0.35:
			return
		var y: Array = []
		if not b.ic:
			y = o.inis_yon._yol_bul(ben, h)
		if _yol_uygun(y, ben.distance_to(h)):
			_yol = y
			_yol.append(h)
			return
		_yi += 1   # duvarın, çitin öbür yanı: sıradaki noktaya bak
	_yolda = false   # hiçbirine kısa yol yok: olduğu yerden çalışır


## Duvar arkasındaki noktaya mahalleyi dolaşarak gitmesin, işin başından ayrılmasın
func _yol_uygun(y: Array, duz: float) -> bool:
	if y.is_empty():
		return b.ic or duz < 5.0
	var boy := 0.0
	var m := Vector2(float(b.x), float(b.z))
	for i in range(1, y.size()):
		boy += (y[i] as Vector2).distance_to(y[i - 1])
	if boy > duz * 2.5 + 6.0:
		return false
	return _yolda or not y.any(func(q): return q.distance_to(m) > 4.9)


## Joystick oyuncudaysa ona bırakır; boştaysa karakter sıradaki noktaya kendi yürür
func yuru(mx: float, mz: float) -> Vector2:
	if not aktif():
		return Vector2(mx, mz)
	if Vector2(mx, mz).length() > 0.2:
		if _bek <= 0.0:
			_yol = []
		_bek = 0.7
		_yolda = false
		return Vector2(mx, mz)
	if not calisiyor() or _yol.is_empty():
		return Vector2.ZERO
	while _yol.size() > 0 and _yol[0].distance_to(Vector2(o.px, o.pz)) < (0.14 if _yol.size() == 1 else 0.35):
		_yol.pop_front()
	if _yol.is_empty() or _yol_t > (14.0 if _yolda else 5.0):
		_yol = []
		return Vector2.ZERO
	return (_yol[0] - Vector2(o.px, o.pz)).normalized() * 0.85


func poz() -> bool:
	if not calisiyor():
		return false
	if not _yol.is_empty():
		o.oyuncu.tool_id = "cekic"
		o.oyuncu.gun_a = 0.35
		o.oyuncu.atk_var = false
		return true
	o.uretim_yon.cekic_poz(_ct)
	return true


func kare(dt: float) -> void:
	if not aktif():
		return
	var yk := _yakin()
	if o.vurus_t > 0.0 or o.hasar_say != _hasar or o.uretim_yon.aktif():
		_hasar = o.hasar_say
		_bek = 1.4
		_yol = []
	var durdu := _bek > 0.0
	_bek = maxf(0.0, _bek - dt)
	if durdu and _bek <= 0.0 and yk:
		_git()   # yine boş kaldı: işin başına dön
	var iste := calisiyor()
	_bar.u = _ph if not iste else float(b.t) / float(b.s)
	_bar.alt = "" if iste else ("Durunca sürer" if yk else "Yarım kaldı, yanına dön")
	_bar.visible = bool(b.ic) == bool(o.ic)
	var kucuk := maxf(_hx, _hz) <= 1.0 and iste
	_bar.yer(o.cam, Vector3(b.x, maxf(_H + 0.55, 2.5 if kucuk else 0.0), minf(b.z, o.pz) if kucuk else float(b.z)))
	if iste and _yolda:
		_yol_t += dt
		_yolda = not _yol.is_empty()
	elif iste:
		b.t = float(b.t) + dt
		if not _yol.is_empty():
			_yol_t += dt
		else:
			var d := Vector2(float(b.x) - o.px, float(b.z) - o.pz)
			if d.length() > 0.05:
				o.fx = d.normalized().x
				o.fz = d.normalized().y
			var T: float = o.uretim_yon.TUR
			var V: float = o.uretim_yon.VUR
			var once := _ct
			_ct += dt
			if int((once + T * (1.42 - V)) / T) != int((_ct + T * (1.42 - V)) / T):
				_firlat()
			if int((once + T * (1.0 - V)) / T) != int((_ct + T * (1.0 - V)) / T):
				_vur()
	if _p < _ph:
		_p = minf(_ph, _p + maxf(0.02, (_ph - _p) * 9.0) * dt * 1.6)
		for m in _mats:
			m.set_shader_parameter("ins_p", _p)
	if _golge != null:
		_golge.scale = Vector3.ONE * (0.25 + 0.75 * _p)
	if float(b.t) >= float(b.s):
		_bitir()


## Yığından bir parça havalanıp yerine uçar, çekiçle aynı anda oturur
func _firlat() -> void:
	if _malz.is_empty():
		return
	var k: String = _malz[_n % _malz.size()]
	var c := _kutu(Vector3(0.2, 0.18, 0.2) if k == "tas" else Vector3(0.5, 0.07, 0.13), RENK.get(k, "#8a6a42"))
	var a := Vector3(0, 0.9, 0)
	if not _yigin.is_empty():
		var ust: Node3D = _yigin.back()
		a = ust.position
		if _yigin.size() > 1 and float(_yigin.size()) / maxf(1.0, _malz.size()) > 1.0 - float(b.t) / float(b.s):
			_yigin.pop_back()
			ust.queue_free()
	else:
		a = _kok.transform.affine_inverse() * Vector3(o.px, 1.0, o.pz)
	# hedef: karaktere bakan yüzde, o an yükselen sıra
	var y := _kok.transform.affine_inverse() * Vector3(o.px, 0, o.pz)
	var h := Vector3(clampf(y.x, -_hx, _hx), clampf(_ph * _H * 0.95 + 0.12, 0.1, _H), clampf(y.z, -_hz, _hz)) * Vector3(0.85, 1, 0.85)
	c.position = a
	_kok.add_child(c)
	var don := randf_range(-2.5, 2.5)
	var tw := c.create_tween()
	tw.tween_method(func(u: float) -> void:
		c.position = a.lerp(h, u) + Vector3(0, sin(u * PI) * 0.75, 0)
		c.rotation = Vector3(don * (1.0 - u), don * 0.6 * (1.0 - u), 0.0), 0.0, 1.0, o.uretim_yon.TUR * 0.42)
	tw.tween_callback(c.queue_free)


func _vur() -> void:
	var k: String = _malz[_n % _malz.size()] if not _malz.is_empty() else "odun"
	_n += 1
	_ph = clampf(float(b.t) / float(b.s), 0.0, 1.0)
	Ses.cal(SES.get(k, "bwood"), 0.62)
	var p := Vector3(o.px + o.fx * 0.55, clampf(_ph * _H, 0.5, 1.5), o.pz + o.fz * 0.55)
	if SES.get(k, "") == "bmetal":
		EFEKT.patla(o, p.x, p.z, Color("#ffd070"), 8, p.y, 3.0, 0.045, 0.4, 9.0)
	else:
		EFEKT.patla(o, p.x, p.z, Color(RENK.get(k, "#d8ac6c")).lightened(0.25), 7, p.y, 2.0, 0.065, 0.5, 7.0)
	o.sarsinti = maxf(o.sarsinti, 0.02)
	if _n % 5 == 0 and _yerler.size() > 1:   # birkaç vuruşta bir yer değiştir
		_yi += 1
		_git()


func _bitir() -> void:
	var is_ := b
	var g := Vector2(_hx, _hz)
	var r: float = is_.r
	temizle()
	o.oyuncu.tool_id = ""
	o.oyuncu.atk_var = false
	insa.insaat = {}
	o._bayrak.erase("ins")
	insa._insaat_bitir(is_)
	if is_.ic and insa.ic_carp(o.px, o.pz) and not _yerler.is_empty():   # eşyanın içinde kalmasın
		o.px = _yerler[0].x
		o.pz = _yerler[0].y
	if not is_.ic:   # dipten hafif toz
		for i in 8:
			var a := i * TAU / 8.0
			var v := Basis(Vector3.UP, r) * Vector3(cos(a) * (g.x + 0.1), 0, sin(a) * (g.y + 0.1))
			EFEKT.patla(o, float(is_.x) + v.x, float(is_.z) + v.z, Color("#a08e6c"), 4, 0.15, 1.1, 0.09, 0.6, 2.0)


func temizle() -> void:
	for h in _hucre:
		o.engel[h] = 0
	_hucre = []
	if is_instance_valid(_kok):
		_kok.queue_free()
	if is_instance_valid(_bar):
		_bar.kapat()
	_kok = null
	_bar = null
	_golge = null
	_iskele = []
	_yigin = []
	_mats = []
	_yol = []
	b = {}
