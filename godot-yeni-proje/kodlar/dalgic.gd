extends RefCounted
## Dalgıç elbisesi: karakterin kemiklerine takılan sert parçalar (varliklar/tekne.glb, uretim-araclari/tekne_model.py)
## Parça parça giydirilebilir (batış sahnesi); hepsi takılınca karakterin kendi modeli gizlenir.
const GLB := "res://varliklar/tekne.glb"
const SIRA := ["ayak", "govde", "kol", "kask"]
## bölüm -> [[model, kemik, uç kemiği, modelin çizildiği boy]]
const PARCA := {
	"ayak": [["dgUyluk", "UpperLeg.%s", "LowerLeg.%s", 0.40], ["dgBaldir", "LowerLeg.%s", "Foot.%s", 0.42]],
	"kol": [["dgPazu", "UpperArm.%s", "LowerArm.%s", 0.30], ["dgOnkol", "LowerArm.%s", "Hand.%s", 0.27]],
}
var k: Node3D
var p := {}          # bölüm -> [MeshInstance3D]
var isik: ShaderMaterial


func _i(ad: String) -> int:
	return int(k._kidx.get(ad, k._kidx.get(ad.replace(".", "_"), -1)))


## Elbiseyi kurar (gizli); bolum_tak ile görünür
func kur(kar: Node3D) -> void:
	k = kar
	if k._sk == null:
		return
	Modeller.glb_ekle(GLB)
	var sk: Skeleton3D = k._sk
	var S := Transform3D.IDENTITY
	var nd: Node = sk
	while nd != null and nd != k:
		S = (nd as Node3D).transform * S
		nd = nd.get_parent()
	S.origin.y -= k._yeni.position.y - k.YENI_BOY * 0.5   # salınımsız duruş
	var gt := {}
	for i in sk.get_bone_count():
		var pr := sk.get_bone_parent(i)
		gt[i] = (gt[pr] * sk.get_bone_rest(i)) if pr >= 0 else sk.get_bone_rest(i)
	for b in ["ayak", "kol"]:
		p[b] = []
		for s in ["L", "R"]:
			for q in PARCA[b]:
				var a := _i(q[1] % s)
				var u := _i(q[2] % s)
				var p0: Vector3 = (S * (gt[a] as Transform3D)).origin
				var yon: Vector3 = (S * (gt[u] as Transform3D)).origin - p0
				var y := -yon.normalized()
				var x := y.cross(Vector3(0, 0, 1)).normalized()
				_tak(b, q[0], a, S * (gt[a] as Transform3D), Transform3D(Basis(x, y * (yon.length() / float(q[3])), x.cross(y)), p0))
	var om := _i("Spine")
	var by := _i("Neck")
	var ko: Vector3 = (S * (gt[_i("Hips")] as Transform3D)).origin
	var bo: Vector3 = (S * (gt[by] as Transform3D)).origin
	_tak("govde", "dgGovde", om, S * (gt[om] as Transform3D), Transform3D(Basis.from_scale(Vector3(1.0, (bo.y - ko.y + 0.06) / 0.68, 1.0)), Vector3(0, ko.y - 0.04, bo.z)))
	var bs := _i("Head")
	_tak("kask", "dgKask", bs, S * (gt[bs] as Transform3D), Transform3D(Basis.IDENTITY, Vector3(0, bo.y + 0.02, bo.z)))
	_tak("kask", "dgKaskL", bs, S * (gt[bs] as Transform3D), Transform3D(Basis.IDENTITY, Vector3(0, bo.y + 0.02, bo.z)), 0.35)


func _tak(bolum: String, ad: String, kemik: int, kt: Transform3D, hedef: Transform3D, emit := 0.0) -> void:
	var ba := BoneAttachment3D.new()
	ba.bone_name = k._sk.get_bone_name(kemik)
	k._sk.add_child(ba)
	var mi := MeshInstance3D.new()
	mi.mesh = Modeller.mesh(ad, false, Color.WHITE, emit)
	mi.transform = kt.affine_inverse() * hedef
	mi.visible = false
	ba.add_child(mi)
	mi.set_meta("t0", mi.transform)
	if not p.has(bolum):
		p[bolum] = []
	p[bolum].append(mi)


## u: 0..1 yerine oturma (büyükten küçülür)
func bolum_tak(b: String, u := 1.0) -> void:
	for mi in p.get(b, []):
		mi.visible = u > 0.0
		var t: Transform3D = mi.get_meta("t0")
		var s := 1.0 + 0.35 * (1.0 - u) * (1.0 - u)
		mi.transform = Transform3D(t.basis * Basis.from_scale(Vector3(s, 1.0, s)), t.origin)
	if b == "kask" and u >= 1.0:
		govdeyi_gizle(true)


func hepsi() -> void:
	for b in SIRA:
		bolum_tak(b)


func govdeyi_gizle(v: bool) -> void:
	for mi in k._sk.find_children("*", "MeshInstance3D", true, false):
		if not mi.has_meta("t0"):
			mi.visible = not v
