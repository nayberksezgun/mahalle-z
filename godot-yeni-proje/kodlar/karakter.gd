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
var zombi_tur := ""      # normal / kosan / zirhli / zehir (boşsa rastgele görünüm)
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


var _yeni: Node3D = null   # yeni düşük poligon model (varliklar/karakterler/*.glb)
const YENI_BOY := 1.8      # eski karakterin yerel yüksekliği, yeni model buna ölçeklenir


func kur(cinsiyet: String, meslek: String, is_zombi := false, yeni_model := false) -> void:
	kadin = cinsiyet == "f"
	zombi = is_zombi
	var on := ("z_" + meslek) if zombi else (cinsiyet + "_" + meslek)
	if not Modeller.var_mi(on + "_leg"):
		on = ("z_" if zombi else (cinsiyet + "_")) + "siv"   # özel kişiler (Murat, Elif) için yedek görünüm
	leg_l = _parca(on + "_leg")
	leg_r = _parca(on + "_leg")
	torso = _parca(on + "_torso")
	arm_l = _parca(on + "_arm")
	arm_r = _parca(on + "_arm")
	head = _parca(on + "_head")
	if yeni_model and not zombi:
		_yeni_model_tak(cinsiyet, meslek)
	elif zombi and yeni_model:
		_zombi_model_tak()
	if _yeni == null:
		for p in [leg_l, leg_r, torso, arm_l, arm_r, head]:
			p.material_overlay = Modeller.golge_mat()


## Zombi için yeni voxel modellerinden birini seçer (ağırlıklı rastgele)
const ZOMBI_MODELLER := [["zombi_normal", 50], ["zombi_kosan", 20], ["zombi_zirhli", 15], ["zombi_zehir", 15]]


## Yeni türler var olan modelleri kullanır; tonu, boyu ve duruşu değişir
const TUR_MODEL := {"surunen": "normal", "ciglik": "kosan", "kiran": "zirhli"}
var olcek := 1.0
var surun := false     # yerde sürünür: kollar ileri uzanır
var tirman := 0.0      # 0..1: halata tutunmuş (iki el yukarıda, dizler kırık)
var otur := 0.0        # 0..1: yerde bağdaşa yakın oturuş
var giyim_kapali := false   # kılık: zırh ve çanta görünmez
var sandalye := false   # sandalyede oturuş
var kol_yuk := 0.0     # 0..1: iki kolu yukarı kaldırma (kıranın vuruş hazırlığı)


func _zombi_model_tak() -> void:
	if TUR_MODEL.has(zombi_tur):
		_yeni_yol_tak("res://varliklar/karakterler/zombi_%s.glb" % TUR_MODEL[zombi_tur])
		return
	if zombi_tur != "" and ResourceLoader.exists("res://varliklar/karakterler/zombi_%s.glb" % zombi_tur):
		_yeni_yol_tak("res://varliklar/karakterler/zombi_%s.glb" % zombi_tur)
		return
	var top := 0
	for z in ZOMBI_MODELLER:
		if ResourceLoader.exists("res://varliklar/karakterler/%s.glb" % z[0]):
			top += int(z[1])
	if top == 0:
		return
	var r := randi() % top
	var ad := ""
	for z in ZOMBI_MODELLER:
		if not ResourceLoader.exists("res://varliklar/karakterler/%s.glb" % z[0]):
			continue
		r -= int(z[1])
		if r < 0:
			ad = str(z[0])
			break
	_yeni_yol_tak("res://varliklar/karakterler/%s.glb" % ad)


## Oyuncu için yeni modeli takar; eski parçalar gizlenir (poz() onları kullanmaya devam eder)
func _yeni_model_tak(cinsiyet: String, meslek: String) -> void:
	var yol := "res://varliklar/karakterler/%s_%s.glb" % [meslek_dosya(meslek), "k" if cinsiyet == "f" else "e"]
	if not ResourceLoader.exists(yol):
		yol = "res://varliklar/karakterler/%s_e.glb" % meslek_dosya(meslek)
	_yeni_yol_tak(yol)


func _yeni_yol_tak(yol: String) -> void:
	if not ResourceLoader.exists(yol):
		return
	var ps: PackedScene = load(yol)
	if ps == null:
		return
	_yeni = ps.instantiate()
	add_child(_yeni)
	_yeni.scale = Vector3.ONE * YENI_BOY
	_yeni.position = Vector3(0, YENI_BOY * 0.5, 0)
	for p in [leg_l, leg_r, torso, arm_l, arm_r, head]:
		p.material_override = Modeller.golge_mat()   # kendisi çizilmez, yalnız gölgesini düşürür
	_yeni_boya(_yeni)
	_iskelet_hazirla()


# --- yeni modelin iskeleti: poz() açılarını kemiklere uygular ---
var _sk: Skeleton3D = null
var _kidx := {}
var _krest := {}   # kemik -> global dinlenme basis'i
var _kol_isaret := 1.0
var _bacak := Vector2.ZERO
var _cw := 0.0            # çömelme 0..1 (yumuşak geçiş)
var _cw_t := 0
var iki_el := false       # tabanca iki elle tutulsun
var _kol_b := Basis.IDENTITY
var _kol_acik := 0.0   # A-poz kollarını gövdeye yaklaştırma (rad); modelden ölçülür


func _iskelet_hazirla() -> void:
	_sk = null
	_kidx.clear()
	_krest.clear()
	if _yeni == null:
		return
	var l := _yeni.find_children("*", "Skeleton3D", true, false)
	if l.is_empty():
		return
	_sk = l[0]
	for i in _sk.get_bone_count():
		_kidx[_sk.get_bone_name(i)] = i
	for i in _sk.get_bone_count():
		var pr := _sk.get_bone_parent(i)
		var rb: Basis = _sk.get_bone_rest(i).basis
		_krest[i] = (_krest[pr] * rb) if pr >= 0 else rb
	# kolun dikeyden açısı (dinlenme pozunda) -> bu kadarını kapat
	var gt := {}
	for i in _sk.get_bone_count():
		var pr2 := _sk.get_bone_parent(i)
		var rt: Transform3D = _sk.get_bone_rest(i)
		gt[i] = (gt[pr2] * rt) if pr2 >= 0 else rt
	# bacak boyları: çömelince kalça ne kadar inecek
	var ul: int = _kidx.get("UpperLeg.L", _kidx.get("UpperLeg_L", -1))
	var ll: int = _kidx.get("LowerLeg.L", _kidx.get("LowerLeg_L", -1))
	var ft: int = _kidx.get("Foot.L", _kidx.get("Foot_L", -1))
	_bacak = Vector2.ZERO
	if ul >= 0 and ll >= 0 and ft >= 0:
		var tr := Transform3D.IDENTITY
		var nd: Node = _sk
		while nd != null and nd != _yeni:
			tr = (nd as Node3D).transform * tr
			nd = nd.get_parent()
		var ek := tr.basis.get_scale().y * _yeni.scale.y
		_bacak = Vector2(((gt[ll] as Transform3D).origin - (gt[ul] as Transform3D).origin).length(), ((gt[ft] as Transform3D).origin - (gt[ll] as Transform3D).origin).length()) * ek
	var ua: int = _kidx.get("UpperArm.L", _kidx.get("UpperArm_L", -1))
	var hd: int = _kidx.get("Hand.L", _kidx.get("Hand_L", -1))
	_kol_acik = 0.0
	if ua >= 0 and hd >= 0:
		var v: Vector3 = (gt[hd] as Transform3D).origin - (gt[ua] as Transform3D).origin
		_kol_acik = clampf(atan2(absf(v.x), absf(v.y)) * 0.45, 0.0, 0.8)
		# +x kolu için hangi yön el x'ini küçültüyor
		var a1: Vector3 = Basis(Vector3.FORWARD, -_kol_acik) * v
		var a2: Vector3 = Basis(Vector3.FORWARD, _kol_acik) * v
		_kol_isaret = 1.0 if absf(a1.x) <= absf(a2.x) else -1.0


## Aleti yeni modelin alet elindeki (+x, ".L") kemiğe taşır
func _tool_el() -> void:
	if _sk == null or _tool_mi == null or _yeni == null:
		return
	var h: int = _kidx.get("Hand.L", _kidx.get("Hand_L", -1))
	var la_i: int = _kidx.get("LowerArm.L", _kidx.get("LowerArm_L", -1))
	if h < 0 or la_i < 0:
		return
	var inv := global_transform.affine_inverse() * _sk.global_transform
	var ph := _sk.get_bone_global_pose(h).origin
	var pl := _sk.get_bone_global_pose(la_i).origin
	var dir := (ph - pl).normalized()
	var pos: Vector3 = inv * (ph + dir * 0.07)
	_tool_mi.transform = Transform3D((arm_r.transform.basis if swim else _kol_b) * Basis(Vector3.RIGHT, gun_a) * Basis.from_scale(Vector3.ONE / SC), pos)


## Eldeki silahın namlu ucu (dünya konumu)
func namlu() -> Vector3:
	if _tool_mi == null or _tool_mi.mesh == null:
		return global_position + Vector3(sin(yaw), 1.05, cos(yaw)) * Vector3(0.5, 1.0, 0.5)
	var ab := _tool_mi.mesh.get_aabb()
	return _tool_mi.global_transform * Vector3(ab.get_center().x, 0.01 if _tool_ad == "tabanca" else ab.get_center().y, ab.end.z)


func _kemik_ad(ad: String) -> String:
	if _kidx.has(ad):
		return ad
	return ad.replace(".", "_")


## sw: yürüme salınımı, a_x/a_y: eski sistemdeki "+x" ve "-x" kol açıları (RX), hx: baş eğimi, lean: gövde eğimi
func _iskelet_poz(sw: float, kol_p: float, kol_n: float, hx: float, lean: float) -> void:
	if _sk == null:
		return
	var d := {}
	# model +X tarafı (".L" kemikleri) eski sistemde +x tarafı (sağ kol / alet kolu)
	d["UpperLeg.L"] = Basis(Vector3.RIGHT, sw)
	d["UpperLeg.R"] = Basis(Vector3.RIGHT, -sw)
	d["UpperArm.L"] = Basis(Vector3.RIGHT, kol_p) * Basis(Vector3.FORWARD, -_kol_acik * _kol_isaret)
	d["UpperArm.R"] = Basis(Vector3.RIGHT, kol_n) * Basis(Vector3.FORWARD, _kol_acik * _kol_isaret)
	if iki_el:   # öteki el silahın altına uzanır
		d["UpperArm.R"] = Basis(Vector3.UP, 0.62) * Basis(Vector3.RIGHT, kol_p * 0.86)
	if _cw > 0.0 and _bacak.x > 0.0:
		# çömelme: bir diz önde, öteki geride; yürürken yer değiştirirler
		var p := 0.5 + 0.5 * sin(walk) * move + 0.5 * (1.0 - move)
		for e in [["L", p, sw], ["R", 1.0 - p, -sw]]:
			var ust := lerpf(lerpf(-0.66, -1.34, e[1]), 0.0, 0.0)
			var alt := lerpf(1.28, 0.55, e[1])
			d["UpperLeg." + e[0]] = Basis(Vector3.RIGHT, lerpf(e[2], ust, _cw))
			d["LowerLeg." + e[0]] = Basis(Vector3.RIGHT, lerpf(e[2], alt, _cw))
			d["Foot." + e[0]] = Basis(Vector3.RIGHT, lerpf(e[2], 0.45 * (1.0 - e[1]), _cw))
	if tirman > 0.0:
		var kay := sin(Time.get_ticks_msec() * 0.009) * 0.16   # eller sırayla kayar
		d["UpperArm.L"] = Basis.IDENTITY.slerp(Basis(Vector3.BACK, 0.92) * Basis(Vector3.RIGHT, -2.2 + kay), tirman)
		d["UpperArm.R"] = Basis.IDENTITY.slerp(Basis(Vector3.BACK, -0.92) * Basis(Vector3.RIGHT, -2.5 - kay), tirman)
		for e in [["L", -0.75], ["R", -0.55]]:
			d["UpperLeg." + e[0]] = Basis(Vector3.RIGHT, e[1] * tirman)
			d["LowerLeg." + e[0]] = Basis(Vector3.RIGHT, 0.75 * tirman)
			d["Foot." + e[0]] = Basis(Vector3.RIGHT, 0.5 * tirman)
		hx = -0.3 * tirman
	elif sandalye:
		for e in ["L", "R"]:
			d["UpperLeg." + e] = Basis(Vector3.RIGHT, -1.5)
			d["LowerLeg." + e] = Basis(Vector3.RIGHT, 0.05)
			d["Foot." + e] = Basis.IDENTITY
		d["UpperArm.L"] = Basis(Vector3.RIGHT, -0.75) * Basis(Vector3.FORWARD, -_kol_acik * _kol_isaret)
		d["UpperArm.R"] = Basis(Vector3.RIGHT, -0.75) * Basis(Vector3.FORWARD, _kol_acik * _kol_isaret)
	elif otur > 0.0:
		for e in [["L", -0.22], ["R", 0.22]]:   # bacaklar öne uzanmış, biri kırık
			d["UpperLeg." + e[0]] = Basis(Vector3.UP, -float(e[1])) * Basis(Vector3.RIGHT, (-1.45 if e[0] == "L" else -1.95) * otur)
			d["LowerLeg." + e[0]] = Basis(Vector3.UP, -float(e[1])) * Basis(Vector3.RIGHT, (-1.35 if e[0] == "L" else 0.35) * otur)
			d["Foot." + e[0]] = Basis(Vector3.RIGHT, (-1.0 if e[0] == "L" else 0.1) * otur)
		d["UpperArm.L"] = Basis(Vector3.RIGHT, 0.35 * otur) * Basis(Vector3.FORWARD, -_kol_acik * _kol_isaret)
		d["UpperArm.R"] = Basis(Vector3.RIGHT, 0.35 * otur) * Basis(Vector3.FORWARD, _kol_acik * _kol_isaret)
	d["Head"] = Basis(Vector3.RIGHT, hx)
	d["Spine"] = Basis(Vector3.RIGHT, lean)
	var gcur := {}
	for i in _sk.get_bone_count():
		var pr := _sk.get_bone_parent(i)
		var pb: Basis = gcur[pr] if pr >= 0 else Basis.IDENTITY
		var ad := _sk.get_bone_name(i).replace("_", ".")
		var lb: Basis = _sk.get_bone_rest(i).basis
		if d.has(ad):
			lb = pb.inverse() * (d[ad] as Basis) * (_krest[i] as Basis)
			_sk.set_bone_pose_rotation(i, lb.get_rotation_quaternion())
		else:
			_sk.set_bone_pose_rotation(i, lb.get_rotation_quaternion())
		gcur[i] = pb * lb


const YENI_SHADER := preload("res://shaderlar/mz_model.gdshader")

## Yeni modelin malzemesini oyunun ışık/sis shader'ına çevirir (dokuyu korur)
func _yeni_boya(n: Node) -> void:
	if n is MeshInstance3D and n.mesh:
		for i in n.mesh.get_surface_count():
			var m0 = n.mesh.surface_get_material(i)
			if m0 is BaseMaterial3D and m0.albedo_texture:
				var sm := ShaderMaterial.new()
				sm.shader = YENI_SHADER
				sm.set_shader_parameter("tex", m0.albedo_texture)
				sm.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
				sm.set_shader_parameter("emit", 0.0)
				n.set_surface_override_material(i, sm)
	for c in n.get_children():
		_yeni_boya(c)


static func meslek_dosya(meslek: String) -> String:
	return {"itf": "itfaiyeci", "dok": "doktor", "ins": "insaat", "ask": "asker", "cif": "ciftci", "isz": "issiz"}.get(meslek, meslek)


var _adlar := {}
var _flash := 0.0
var uykuda := false   # ayakta uyur: başı öne düşük (Panematikos)
var lunge := 0.0   # zombi saldırı atılımı 0..1


## Vuruş parlaması (web: flash). 0 = normal
var _kan := 0.0


## Üstüne sürülen zombi kanı (sürü bölümü)
func kan_ayarla(v: float) -> void:
	if absf(v - _kan) < 0.01 and not (v == 0.0 and _kan > 0.0):
		return
	_kan = v
	for n in find_children("*", "MeshInstance3D", true, false):
		for i in n.get_surface_override_material_count():
			var m = n.get_surface_override_material(i)
			if m is ShaderMaterial and m.shader == YENI_SHADER:
				m.set_shader_parameter("kan", v)


func flash_ayarla(v: float) -> void:
	if is_equal_approx(v, _flash):
		return
	_flash = v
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
		if _tool_mi and _yeni == null:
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
	if _yeni != null:
		arm_r.remove_child(_tool_mi)
		add_child(_tool_mi)   # yeni modelde alet elin kemiğini izler (_tool_el)


## eski sistemde leg_r (sx=+1) RX(+sw) kullanır
func sx_leg(v: float) -> float:
	return v


func poz() -> void:
	_tool_guncelle()
	if _tool_mi != null:
		_tool_mi.visible = tirman < 0.3   # halattayken eller dolu
	var s := SC * (0.95 if kadin else 1.0) * olcek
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
	if tool_id != "" and not zombi:
		bob *= 0.25   # elde alet varken gövde az sekir, alet sallanmaz
	var sm := swim and not zombi
	var bb := Transform3D.IDENTITY
	if sm:
		bb = T(0, 0.9, 0) * RX(1.1) * T(0, -0.9, 0)
	elif cr:
		bb = T(0, 0.88 + c.dy, 0) * RX(c.lean) * T(0, -0.88, 0)
	var zk := 0.7 if zombi else 1.0
	for sx in [-1, 1]:
		var lg: Transform3D = (bb if sm else Transform3D.IDENTITY) * T(sx * 0.13, 0.88 + (c.dy * 0.45 if cr else 0.0), 0)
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
		if surun:   # sırayla uzanıp kendini çeker
			la = -2.75 + sin(walk * 1.1) * 0.45
			ra = -2.75 - sin(walk * 1.1) * 0.45
		elif kol_yuk > 0.0:
			la = lerpf(la, -3.0, kol_yuk)
			ra = lerpf(ra, -3.0, kol_yuk)
	elif cr:
		la = c.arm - sw * 0.4
		ra = atk if atk_var else (c.arm if tool_id != "" else c.arm + sw * 0.4)
	else:
		la = -sw * 0.8 + br * 0.03
		ra = atk if atk_var else (-0.45 if tool_id != "" else sw * 0.8 - br * 0.03)
	var ox := 0.29 if kadin else 0.32
	arm_l.transform = bb * T(-ox, 1.44 + bob, 0) * RX(la) * RZ(-0.1)
	var ay := atk_y if atk_var else 0.0
	var az := (0.05 + atk_z) if atk_var else 0.1
	arm_r.transform = bb * T(ox, 1.44 + bob, 0) * RY(ay) * RX(ra) * RZ(az)
	var hx: float = 0.62 if uykuda else (-1.5 if surun else 0.35 + 0.3 * lunge) if zombi else (-0.9 if sm else (-c.lean * 0.55 if cr else 0.0))
	head.transform = bb * T(0, 1.5 + bob, 0) * RX(hx)
	if _yeni != null:
		var su := Time.get_ticks_msec()
		_cw = move_toward(_cw, 1.0 if cr == 2 and not sm else 0.0, minf(0.1, (su - _cw_t) / 1000.0) * 6.0)
		_cw_t = su
		var inis := 0.0
		if _cw > 0.0:
			var pp := 0.5 + 0.5 * sin(walk) * mv + 0.5 * (1.0 - mv)
			var a1 := lerpf(-0.66, -1.34, pp) * _cw
			var a2 := lerpf(1.28, 0.55, pp) * _cw
			var b1 := lerpf(-0.66, -1.34, 1.0 - pp) * _cw
			var b2 := lerpf(1.28, 0.55, 1.0 - pp) * _cw
			inis = minf(_bacak.x * (1.0 - cos(a1)) + _bacak.y * (1.0 - cos(a2)), _bacak.x * (1.0 - cos(b1)) + _bacak.y * (1.0 - cos(b2)))
		_yeni.position = Vector3(0, YENI_BOY * 0.5 + bob - inis, 0)
		_yeni.rotation.x = 1.1 if sm else 0.0   # yüzerken yatar
		var lean: float = c.lean * 0.75 if cr else 0.0
		_kol_b = Basis(Vector3.UP, ay) * Basis(Vector3.RIGHT, ra) * Basis(Vector3.BACK, az)
		_iskelet_poz(sx_leg(sw * zk), ra, la, hx * 0.5, lean * 0.6)
		_tool_el()


# --- giyim (kask, eldiven, pantolon, bot, gövde, çanta) ---
var _giy_imza := ""
var _giy_mi: Array = []


# --- oyuncunun kıyafeti: baş, saç/şapka, gövde, el, pantolon, ayak ayrı parçalar (varliklar/kiyafet, uretim-araclari/kiyafet).
# Yeni giysi eskisinin üstüne binmez, yerine geçer.
const KIYAFET := "res://varliklar/kiyafet/%s.glb"
const MESLEK_SAPKA := ["itfaiyeci", "insaat", "ciftci"]
const MESLEK_UST := ["doktor", "asker", "issiz"]
var _kat := ""            # meslek_cinsiyet; boşsa parça sistemi kapalı
var _kat_p := {}          # bölge -> [ad, düğüm]


func katman_kur(cinsiyet: String, meslek: String) -> void:
	var ad := "%s_%s" % [meslek_dosya(meslek), "k" if cinsiyet == "f" else "e"]
	if not ResourceLoader.exists(KIYAFET % ("bas_" + ad)):
		return
	if _yeni:
		remove_child(_yeni)
		_yeni.queue_free()
		_yeni = null
	_kat_p.clear()
	_kat = ad
	_yeni_yol_tak(KIYAFET % ("bas_" + ad))
	_giy_imza = ""
	giyim_ayarla({})


## Bölgeye parça takar; aynısı takılıysa dokunmaz, ad boşsa çıkarır
func _kat_tak(bolge: String, ad: String) -> void:
	var e: Array = _kat_p.get(bolge, ["", null])
	if e[0] == ad:
		return
	if e[1] != null and is_instance_valid(e[1]):
		e[1].queue_free()
	_kat_p[bolge] = [ad, null]
	if ad == "" or _sk == null or not ResourceLoader.exists(KIYAFET % ad):
		return
	var s: Node = (load(KIYAFET % ad) as PackedScene).instantiate()
	var l := s.find_children("*", "MeshInstance3D", true, false)
	if not l.is_empty():
		var mi: MeshInstance3D = l[0]
		mi.owner = null
		mi.get_parent().remove_child(mi)
		_sk.add_child(mi)
		mi.skeleton = NodePath("..")
		_yeni_boya(mi)
		_kat_p[bolge] = [ad, mi]
	s.free()


func _katman_giy(lv: Dictionary) -> void:
	var m := _kat.get_slice("_", 0)
	var k: int = int(lv.get("kask", 0))
	var g: int = int(lv.get("govde", 0))
	var p: int = int(lv.get("pantolon", 0))
	var sap := "kask_%d" % k if k > 0 else ("sapka_" + _kat if m in MESLEK_SAPKA else "")
	_kat_tak("sapka", sap)
	_kat_tak("sac", "sac_" + _kat if sap == "" else "")
	var ust := "ust_%d" % g if g > 0 else "ust_temel"
	if g < 2 and m in MESLEK_UST:   # yırtık tişört mesleki üstün içine giyilir
		ust = "ust_" + m
	_kat_tak("ust", ust)
	_kat_tak("pan_a", "" if ust == "ust_doktor" else "pan_%d_a" % p)   # önlük üst bacağı örter
	_kat_tak("pan_b", "pan_%d_b" % p)
	_kat_tak("el", "el_%d" % int(lv.get("eldiven", 0)))
	_kat_tak("ayak", "ayak_%d" % int(lv.get("bot", 0)))
	var c := int(lv.get("canta", 0))
	_kat_tak("canta", "canta_%d" % c if c > 0 else "")


## lv: {kask, eldiven, pantolon, bot, govde, canta} -> seviye (0 = yok)
func giyim_ayarla(lv: Dictionary) -> void:
	var imza := str(lv)
	if imza == _giy_imza:
		return
	_giy_imza = imza
	if giyim_kapali:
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
	if _kat != "":   # oyuncu: her bölge kendi parçasıyla değişir
		_katman_giy(lv)
		return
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
