extends Node3D
## Karakter: web'deki drawChar() fonksiyonunun Godot karşılığı.
## Bacak, gövde, kol ve kafa ayrı parçalar; yürüme/eğilme/yüzme pozları aynı formüllerle.

const SC := 0.72
# eğilme pozları (web: CR dizisi)
const CR := [
	null,
	{"dy": -0.46, "lean": 0.22, "ls": 0.55, "lg": -1.05, "arm": -0.85},
	{"dy": -0.13, "lean": 0.62, "ls": 0.9, "lg": -0.3, "arm": -0.55},
	{"dy": -0.34, "lean": 1.2, "ls": 0.66, "lg": -0.55, "arm": -1.45},
]

var kadin := false
var tint := Color(1, 1, 1)
var ten := Color(0, 0, 0, 0)   # a=0 -> varsayılan
var sac := Color(0, 0, 0, 0)
const TEN0 := Color(0.851, 0.6431, 0.4784)
const SAC0 := Color(0.102, 0.0784, 0.0627)
var zombi := false
var leg_l: MeshInstance3D
var leg_r: MeshInstance3D
var torso: MeshInstance3D
var arm_l: MeshInstance3D
var arm_r: MeshInstance3D
var head: MeshInstance3D

# her karede dışarıdan verilen durum
var walk := 0.0
var move := 0.0
var crouch := 0    # 0 = ayakta, 2 = oyuncunun eğilmesi
var swim := false
var yaw := 0.0
var tool_id := ""
var gun_a := 0.0
var _tool_mi: MeshInstance3D
var _tool_ad := ""
var atk_var := false  # vuruş kolu açısı verildi mi
var atk := 0.0
var atk_y := 0.0
var atk_z := 0.0


## Çizili (sprite) mod: oyuncu için 2D çizim kareleri kullanılır (web'deki 3D parçalar çizilmez)
var sprite_mod := false
var tripo := false
var _bacak_x := 0.13
var _kol_x := 0.0
var kutu_mod := false
const KUTUKAR := preload("res://kodlar/kutukar.gd")


func _kutu_kur(cinsiyet: String, meslek: String) -> void:
	var d: Dictionary = KUTUKAR.al(cinsiyet, meslek)
	var m := Modeller.mat(true, false, tint).duplicate() as ShaderMaterial
	m.set_shader_parameter("atlas", d.tex)
	for ad in ["leg_l", "leg_r", "torso", "arm_l", "arm_r", "head"]:
		var mi := MeshInstance3D.new()
		var tur: String = ad.substr(0, 3) if ad.begins_with("leg") or ad.begins_with("arm") else ad
		mi.mesh = d[tur]
		mi.material_override = m
		add_child(mi)
		set(ad, mi)
	_kutu_mat = m
var _spr: Sprite3D
var _kutu_mat: ShaderMaterial
var _spr_on := ""
static var _tex_onbellek := {}
const SPR_YUKSEK := 340.0   # karedeki karakterin piksel boyu
const SPR_BOY := 1.85       # modelin yerel boyu


static func _spr_tex(ad: String) -> Texture2D:
	if not _tex_onbellek.has(ad):
		_tex_onbellek[ad] = load("res://varliklar/oyuncu/%s.png" % ad)
	return _tex_onbellek[ad]


func _spr_kur(cinsiyet: String, meslek: String) -> void:
	_spr_on = "%s_%s" % [cinsiyet, meslek]
	_spr = Sprite3D.new()
	_spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_spr.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_spr.pixel_size = SPR_BOY / SPR_YUKSEK
	_spr.centered = true
	_spr.position = Vector3(0, 364.0 * _spr.pixel_size * 0.5, 0)
	_spr.shaded = false
	_spr.double_sided = true
	_spr.texture = _spr_tex(_spr_on + "_f0")
	add_child(_spr)


func _spr_guncelle() -> void:
	var f := Vector2(sin(yaw), cos(yaw))   # karakterin baktığı yön (x, z); kamera +z tarafında
	var yon := "f"
	var ayna := false
	if absf(f.y) >= absf(f.x):
		yon = "f" if f.y > 0.0 else "b"
	else:
		yon = "s"
		ayna = f.x < 0.0
	var n := 3 if yon == "s" else 4
	var k := 0
	if move > 0.05:
		var ph := int(fposmod(walk, TAU) / TAU * 4.0) % 4   # 0..3
		if yon == "s":
			k = [0, 1, 2, 1][ph]
		else:
			var kare := 3 if yon == "f" else 2
			k = [0, kare, 0, kare][ph]
			ayna = ph == 3
	var ad := "%s_%s%d" % [_spr_on, yon, k]
	var t := _spr_tex(ad)
	if t == null:
		t = _spr_tex(_spr_on + "_f0")
	_spr.texture = t
	_spr.flip_h = ayna
	_spr.scale = Vector3(1, 0.72 if crouch > 0 else 1.0, 1)
	_spr.rotation_degrees.z = 0.0
	_spr.visible = true


func _tripo_kur(meslek: String) -> void:
	tripo = true
	var d: Dictionary = Modeller.tripo(meslek)
	_bacak_x = d.legx
	_kol_x = d.armx
	var m := Modeller.mat(true, false, tint).duplicate() as ShaderMaterial
	m.set_shader_parameter("atlas", d.tex)
	_kutu_mat = m
	var al := {"leg_l": d.leg, "leg_r": d.leg, "torso": d.torso, "arm_l": d.arm_b, "arm_r": d.arm_a, "head": d.head}
	for ad in al:
		var mi := MeshInstance3D.new()
		mi.mesh = al[ad]
		mi.material_override = m
		add_child(mi)
		set(ad, mi)


func kur(cinsiyet: String, meslek: String, is_zombi := false) -> void:
	kadin = cinsiyet == "f"
	zombi = is_zombi
	if kutu_mod and not zombi:
		_kutu_kur(cinsiyet, meslek)
		return
	if sprite_mod and not zombi:
		leg_l = MeshInstance3D.new()
		leg_r = MeshInstance3D.new()
		torso = MeshInstance3D.new()
		arm_l = MeshInstance3D.new()
		arm_r = MeshInstance3D.new()
		head = MeshInstance3D.new()
		for m in [leg_l, leg_r, torso, arm_l, arm_r, head]:
			add_child(m)
		_spr_kur(cinsiyet, meslek)
		return
	if not zombi and cinsiyet == "m" and Modeller.tripo_var(meslek):
		_tripo_kur(meslek)
		return
	var on := ("z_" + meslek) if zombi else (cinsiyet + "_" + meslek)
	if not Modeller.var_mi(on + "_leg"):
		on = ("z_" if zombi else (cinsiyet + "_")) + "siv"   # özel kişiler (Murat, Elif) için yedek görünüm
	leg_l = _parca(on + "_leg")
	leg_r = _parca(on + "_leg")
	torso = _parca(on + "_torso")
	arm_l = _parca(on + "_arm")
	arm_r = _parca(on + "_arm")
	head = _parca(on + "_head")


var _adlar := {}
var _flash := 0.0
var lunge := 0.0   # zombi saldırı atılımı 0..1


## Vuruş parlaması (web: flash). 0 = normal
func flash_ayarla(v: float) -> void:
	if is_equal_approx(v, _flash):
		return
	_flash = v
	if _kutu_mat:
		_kutu_mat.set_shader_parameter("emit", v)
		return
	if _spr:
		_spr.modulate = Color(1, 0.55, 0.55) if v > 0.0 else Color(1, 1, 1)
		return
	for mi in _adlar:
		mi.mesh = _mesh_ver(_adlar[mi], v)


func _mesh_ver(ad: String, emit: float) -> Mesh:
	var m0: Mesh = Modeller.mesh(ad, false, tint, emit)
	if ad.ends_with("_head") and not zombi and (ten.a > 0.0 or sac.a > 0.0):
		var m: Mesh = m0.duplicate()
		for i in m.get_surface_count():
			var d := Modeller.dokulu_mu(m, i)
			var t := tint
			if i == 0 and sac.a > 0.0 and not d:
				t = Color(sac.r / SAC0.r, sac.g / SAC0.g, sac.b / SAC0.b)
			elif i == 1 and ten.a > 0.0:
				t = Color(ten.r / TEN0.r, ten.g / TEN0.g, ten.b / TEN0.b)
			m.surface_set_material(i, Modeller.mat(d, false, t, emit))
		return m
	return m0


func _parca(ad: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = Modeller.mesh(ad, false, tint)
	_adlar[mi] = ad
	if ad.ends_with("_head") and not zombi and (ten.a > 0.0 or sac.a > 0.0):
		var m: Mesh = mi.mesh.duplicate()
		for i in m.get_surface_count():
			var d := Modeller.dokulu_mu(m, i)
			var t := tint
			if i == 0 and sac.a > 0.0 and not d:
				t = Color(sac.r / SAC0.r, sac.g / SAC0.g, sac.b / SAC0.b)
			elif i == 1 and ten.a > 0.0:
				t = Color(ten.r / TEN0.r, ten.g / TEN0.g, ten.b / TEN0.b)
			m.surface_set_material(i, Modeller.mat(d, false, t))
		mi.mesh = m
	add_child(mi)
	return mi


static func T(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))

static func RX(a: float) -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, a), Vector3.ZERO)

static func RY(a: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, a), Vector3.ZERO)

static func RZ(a: float) -> Transform3D:
	return Transform3D(Basis(Vector3.BACK, a), Vector3.ZERO)

static func S(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis.from_scale(Vector3(x, y, z)), Vector3.ZERO)


func _tool_guncelle() -> void:
	if tool_id == _tool_ad:
		if _tool_mi:
			_tool_mi.rotation.x = gun_a
		return
	_tool_ad = tool_id
	if _tool_mi:
		_tool_mi.queue_free()
		_tool_mi = null
	if tool_id == "" or zombi:
		return
	var m: Mesh = Modeller.mesh("tool_" + tool_id)
	if m == null:
		return
	_tool_mi = MeshInstance3D.new()
	_tool_mi.mesh = m
	_tool_mi.position = Vector3(0, -0.76, 0)
	_tool_mi.rotation.x = gun_a
	_tool_mi.scale = Vector3.ONE / SC
	arm_r.add_child(_tool_mi)


func poz() -> void:
	_tool_guncelle()
	var s := SC * (0.95 if kadin else 1.0)
	transform.basis = Basis(Vector3.UP, yaw).scaled(Vector3(s, s, s))
	var cr: int = crouch
	var c: Dictionary = CR[cr] if cr > 0 else {"dy": 0.0, "lean": 0.0, "ls": 1.0, "lg": 0.0, "arm": 0.0}
	var mv := move
	var sw := sin(walk) * 0.65 * mv * (0.95 if cr else 1.0)
	var bob := absf(cos(walk)) * 0.04 * mv
	var br := 0.0
	if not zombi and not swim and cr == 0 and mv < 0.05:
		br = sin(Time.get_ticks_msec() * 0.0019 + get_instance_id() % 7)
		bob += br * 0.012
	var sm := swim and not zombi
	var bb := Transform3D.IDENTITY
	if sm:
		bb = T(0, 0.9, 0) * RX(1.1) * T(0, -0.9, 0)
	elif cr:
		bb = T(0, 0.88 + c.dy, 0) * RX(c.lean) * T(0, -0.88, 0)
	if _spr:
		_spr_guncelle()
	var zk := 0.7 if zombi else 1.0
	for sx in [-1, 1]:
		var lg: Transform3D = (bb if sm else Transform3D.IDENTITY) * T(sx * _bacak_x, 0.88 + (c.dy * 0.45 if cr else 0.0), 0)
		if cr:
			lg = lg * RX(c.lg + sx * sw * zk) * S(1, c.ls, 1)
		else:
			lg = lg * RX(sx * sw * zk)
		(leg_l if sx < 0 else leg_r).transform = lg
	torso.transform = bb * T(0, bob, 0)
	var la: float
	var ra: float
	if sm:
		var k := walk * 0.8
		la = -2.5 + sin(k) * 1.1
		ra = -2.5 - sin(k) * 1.1
	elif zombi:
		la = -1.45 + sin(walk * 0.7) * 0.12 - 0.55 * lunge
		ra = -1.35 - sin(walk * 0.7) * 0.12 - 0.55 * lunge
	elif cr:
		la = c.arm - sw * 0.4
		ra = atk if atk_var else c.arm + sw * 0.4
	else:
		la = -sw * 0.8 + br * 0.03
		ra = atk if atk_var else sw * 0.8 - br * 0.03
	var ox := _kol_x if _kol_x > 0.0 else (0.29 if kadin else 0.32)
	arm_l.transform = bb * T(-ox, 1.44 + bob, 0) * RX(la) * RZ(-0.1)
	var ay := atk_y if atk_var else 0.0
	var az := (0.05 + atk_z) if atk_var else 0.1
	arm_r.transform = bb * T(ox, 1.44 + bob, 0) * RY(ay) * RX(ra) * RZ(az)
	var hx: float = (0.35 + 0.3 * lunge) if zombi else (-0.9 if sm else (-c.lean * 0.55 if cr else 0.0))
	head.transform = bb * T(0, 1.5 + bob, 0) * RX(hx)


# --- giyim (kask, eldiven, pantolon, bot, gövde, çanta) ---
var _giy_imza := ""
var _giy_mi: Array = []


## lv: {kask, eldiven, pantolon, bot, govde, canta} -> seviye (0 = yok)
func giyim_ayarla(lv: Dictionary) -> void:
	var imza := str(lv)
	if imza == _giy_imza:
		return
	_giy_imza = imza
	if _spr:
		return
	for m in _giy_mi:
		if is_instance_valid(m):
			m.queue_free()
	_giy_mi.clear()
	if zombi:
		return
	var tablo := [
		["kask", "gK_", [head]], ["eldiven", "gE_", [arm_l, arm_r]],
		["pantolon", "gP_", [leg_l, leg_r]], ["bot", "gB_", [leg_l, leg_r]],
		["govde", "gT_", [torso]], ["canta", "gC_", [torso]],
	]
	for t in tablo:
		var l: int = int(lv.get(t[0], 0))
		if l <= 0:
			continue
		var m: Mesh = Modeller.mesh("%s%d" % [t[1], l], false, tint)
		if m == null:
			continue
		for ebeveyn in t[2]:
			var mi := MeshInstance3D.new()
			mi.mesh = m
			ebeveyn.add_child(mi)
			_giy_mi.append(mi)
