extends RefCounted
## Azra'nın kılığı: çocuk oranı (büyük baş), kemiklere takılan etek ve örgüler (uretim-araclari/ek_objeler.py elif_)

static func giydir(k: Node3D) -> void:
	if k._sk == null:
		return
	var sk: Skeleton3D = k._sk
	var S := Transform3D.IDENTITY
	var nd: Node = sk
	while nd != null and nd != k:
		S = (nd as Node3D).transform * S
		nd = nd.get_parent()
	S.origin.y -= k._yeni.position.y - k.YENI_BOY * 0.5
	var gt := {}
	for i in sk.get_bone_count():
		var pr := sk.get_bone_parent(i)
		gt[i] = (gt[pr] * sk.get_bone_rest(i)) if pr >= 0 else sk.get_bone_rest(i)
	var kalca: int = k._kidx["Hips"]
	var bas: int = k._kidx["Head"]
	var ky: float = (S * (gt[kalca] as Transform3D)).origin.y
	var b0: Vector3 = (S * (gt[bas] as Transform3D)).origin
	_tak(k, "elifEtek", kalca, S * (gt[kalca] as Transform3D), Vector3(0, ky + 0.16, 0))
	_tak(k, "elifOrgu", bas, S * (gt[bas] as Transform3D), Vector3(0, b0.y + 0.06, -0.02))
	sk.set_bone_pose_scale(bas, Vector3.ONE * 1.2)


static func _tak(k: Node3D, ad: String, kemik: int, kt: Transform3D, yer: Vector3) -> void:
	var ba := BoneAttachment3D.new()
	ba.bone_name = k._sk.get_bone_name(kemik)
	k._sk.add_child(ba)
	var mi := MeshInstance3D.new()
	mi.mesh = Modeller.mesh(ad)
	mi.transform = kt.affine_inverse() * Transform3D(Basis.IDENTITY, yer)
	ba.add_child(mi)
