extends Node
## Küçük el işleri: ateşte pişirme, su kaynatma, bandaj sarma, yeme içme.
## Malzeme ve etki iş bitince işlenir; pişirme ve kaynatma yürüyünce, hasar alınca ya da vurunca bırakılır.

const CUBUK := preload("res://kodlar/cubuk.gd")
const ESYA := preload("res://kodlar/esya.gd")
const EFEKT := preload("res://kodlar/efekt.gd")
const SIRALI := ["pisir", "kaynat"]   # malzeme bitene kadar kendiliğinden sıradakine geçer

var o: Node3D
var ne := ""          # pisir, kaynat, sar, ye, ic
var id := ""
var t := 0.0
var sure := 1.0
var _f: Callable
var _ates := Vector3.ZERO
var _yerde := true
var _kok: Node3D
var _kap: Node3D
var _cig: Sprite3D
var _pis: Sprite3D
var _bez: Array = []
var _bar: Control
var _hasar := 0
var _st := 0.0
var _dt_t := 0.0
var _alev: Node3D       # üstüne kap konan ateş kısılır
var _alev_s := Vector3.ONE


func kur(oyun: Node3D) -> void:
	o = oyun


func aktif() -> bool:
	return ne != ""


## Ateş başında diz çöker
func comel() -> bool:
	return ne in SIRALI


func _sprite(eid: String, boy: float) -> Sprite3D:
	var s := Sprite3D.new()
	s.texture = ESYA.ikon(eid)
	if s.texture != null:
		s.pixel_size = boy / maxf(1.0, s.texture.get_width())
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.rotation.x = -0.75
	return s


func _parca(ad: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = Modeller.mesh(ad)
	_kok.add_child(mi)
	return mi


## ates: [x, z] ya da null
func basla(is_: String, eid: String, sn: float, yazi: String, ates: Variant, bitince: Callable) -> void:
	var surer: bool = ne == is_ and is_ in SIRALI
	if not surer:
		birak()
	ne = is_
	id = eid
	sure = sn
	t = 0.0
	_st = 0.0
	_f = bitince
	_hasar = o.hasar_say
	if ates != null:
		_yerde = o.insa_yon.atesler().any(func(a): return Vector2(a[0] - ates[0], a[1] - ates[1]).length() < 0.1)
		var y := 0.0
		if not _yerde:
			y = 0.62
			for q in o.veri.fires:
				if Vector2(q[0] - ates[0], q[1] - ates[1]).length() < 0.1 and q.size() > 2:
					y = float(q[2])
			_yerde = y < 0.3
		_ates = Vector3(ates[0], 0.0 if _yerde else y + 0.12, ates[1])
		_sahne()
	elif is_ == "sar":
		_kok = Node3D.new()
		o.add_child(_kok)
		_bez = []
		for i in 9:
			var mi := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.10, 0.085, 0.05)
			mi.mesh = bm
			mi.material_override = Modeller.mat(false, false, Color("#efe8da") if i != 5 else Color("#c9564a"))
			mi.visible = false
			_kok.add_child(mi)
			_bez.append(mi)
	else:
		_kok = Node3D.new()
		o.add_child(_kok)
		_cig = _sprite(eid, 0.34)
		_kok.add_child(_cig)
	if yazi != "":
		if is_instance_valid(_bar):
			_bar.ad = yazi
		else:
			_bar = CUBUK.yeni(o, yazi)


func _sahne() -> void:
	if is_instance_valid(_kok):
		_kok.queue_free()
	_kok = Node3D.new()
	o.add_child(_kok)
	var d := Vector2(o.px - _ates.x, o.pz - _ates.z)
	_kok.position = _ates
	_kok.rotation.y = atan2(d.x, d.y)
	_kap = null
	_cig = null
	_pis = null
	if _alev == null:
		for a in o.get_tree().get_nodes_in_group("alev"):
			if Vector2(a.global_position.x - _ates.x, a.global_position.z - _ates.z).length() < 0.3:
				_alev = a
				_alev_s = a.scale
	var tencere := ne == "kaynat" or id in ["pirinc", "makarna"]
	if tencere:
		if _yerde:
			_parca("ucAyak")
		_kap = _parca("tencere")
		_kap.position.y = 0.42 if _yerde else 0.05
	elif id == "yumurta":
		_kap = _parca("tava")
		_kap.position.y = 0.42 if _yerde else 0.06
		_kap.rotation.y = -PI / 2.0
	elif _yerde:
		_parca("sisAyak")
	if is_instance_valid(_alev):
		_alev.scale = _alev_s * (Vector3(1.0, 0.72, 1.0) if _kap == null else Vector3(0.95, 0.42, 0.95))
	if ne == "pisir":
		var y := _ates.y + (0.80 if _yerde else 0.35)
		if tencere:
			y = _ates.y + (0.78 if _yerde else 0.42)
		elif id == "yumurta":
			y = _ates.y + (0.56 if _yerde else 0.2)
		var boy := 0.36 if tencere or id == "yumurta" else 0.62
		_cig = _sprite(id, boy)
		_pis = _sprite(o.pisen_ad(id), boy)
		for s in [_cig, _pis]:
			s.position = Vector3(_ates.x, y, _ates.z + 0.02)
			if id == "yumurta":
				s.rotation.x = -1.25
			o.add_child(s)
		_pis.visible = false


func birak(haber := false) -> void:
	if ne == "":
		return
	var eski := ne
	ne = ""
	for n in [_kok, _cig, _pis]:
		if is_instance_valid(n):
			n.queue_free()
	if is_instance_valid(_bar):
		_bar.kapat()
	_bar = null
	_bez = []
	if is_instance_valid(_alev):
		_alev.scale = _alev_s
	_alev = null
	o.oyuncu.atk_var = false
	o.oyuncu.iki_el = false
	if haber:
		o.ipucu({"pisir": "Pişirmeyi bıraktın.", "kaynat": "Su kaynamadı.", "sar": "Bandaj yarım kaldı, çantanda duruyor."}.get(eski, ""))


## Bandaj sararken ağır yürünür, ateş başında yürümek işi bırakır, yerken serbest
func yuru(mx: float, mz: float) -> Vector2:
	var v := Vector2(mx, mz)
	if ne in SIRALI and v.length() > 0.35:
		birak(t > 0.4)
	elif ne in SIRALI:
		return Vector2.ZERO
	elif ne == "sar":
		return v.limit_length(1.0) * 0.55
	return v


func poz() -> bool:
	if ne == "":
		return false
	var k: Node3D = o.oyuncu
	k.atk_var = true
	k.atk_z = 0.0
	match ne:
		"pisir", "kaynat":
			k.tool_id = ""
			k.iki_el = false
			var kar := _kap != null
			k.atk = -1.25 + (0.10 * sin(t * 5.0) if kar else 0.05 * sin(t * 2.5))
			k.atk_y = 0.28 * cos(t * 5.0) if kar else -0.15
		"sar":
			k.tool_id = ""
			k.iki_el = true
			k.atk = -1.25 + 0.22 * sin(t * 11.0)
			k.atk_y = -0.45 + 0.30 * cos(t * 11.0)
		"ye", "ic":
			k.tool_id = ""
			k.iki_el = false
			var u := clampf(t / sure, 0.0, 1.0)
			var g := smoothstep(0.0, 0.2, u) * (1.0 - smoothstep(0.85, 1.0, u))
			k.atk = lerpf(-0.5, -2.15 if ne == "ye" else -2.4, g) + (0.12 * sin(t * 20.0) if ne == "ye" else 0.0) * g
			k.atk_y = -0.35 * g
	return true


func kare(dt: float) -> void:
	if ne == "":
		return
	if o.olu or o.uretim_yon.aktif() or (ne in SIRALI and (o.hasar_say != _hasar or Vector2(o.px - _ates.x, o.pz - _ates.z).length() > 2.6)):
		birak(not o.olu)
		return
	t += dt
	var u := clampf(t / sure, 0.0, 1.0)
	if _bar != null:
		_bar.visible = true
		_bar.u = u
		_bar.yer(o.cam, Vector3(o.px, 2.5, minf(o.pz, _ates.z) if ne in SIRALI else o.pz))
	_st -= dt
	match ne:
		"pisir", "kaynat":
			var d := Vector2(_ates.x - o.px, _ates.z - o.pz)
			if d.length() > 0.05:
				o.fx = d.normalized().x
				o.fz = d.normalized().y
			_pisir_kare(u, dt)
		"sar":
			_sar_kare(u)
		_:
			_ye_kare(u)
	if t >= sure:
		_bitir()


func _pisir_kare(u: float, dt: float) -> void:
	var su := ne == "kaynat" or id in ["pirinc", "makarna"]
	if _st <= 0.0:
		_st = 0.72
		Ses.cal("fokur" if su else "cizir", (0.35 + 0.45 * u) if su else 0.5)
	_dt_t -= dt
	if _dt_t <= 0.0:   # buhar ya da duman tütmesi
		_dt_t = 0.16 if su else 0.24
		if u > (0.35 if su else 0.15):
			EFEKT.patla(o, _ates.x + randf_range(-0.12, 0.12), _ates.z + randf_range(-0.08, 0.08), Color(0.92, 0.95, 0.96, 0.55) if su else Color(0.62, 0.58, 0.54, 0.5), 2, _ates.y + (1.05 if _yerde else 0.55), 0.5, 0.10, 0.9, -1.6)
		if not su:
			EFEKT.patla(o, _ates.x, _ates.z, Color("#ffd070"), 1, _ates.y + 0.6, 1.4, 0.03, 0.35, 5.0)
	if _kap != null and su:
		_kap.rotation.z = 0.03 * sin(t * 9.0) * u
	if _cig == null:
		return
	if _kap == null:   # şişte çevrilir
		var c := cos(t * 3.4)
		for s in [_cig, _pis]:
			s.scale.x = signf(c) * maxf(0.18, absf(c))
	elif su:   # tencerede batıp çıkar
		for s in [_cig, _pis]:
			s.position.y = _ates.y + (0.74 if _yerde else 0.38) + 0.03 * sin(t * 7.0)
	_cig.modulate = Color.WHITE.lerp(Color(0.72, 0.5, 0.34), smoothstep(0.1, 0.75, u))
	if u > 0.75 and not _pis.visible:
		_pis.visible = true
		_cig.visible = false


func _sar_kare(u: float) -> void:
	if _st <= 0.0:
		_st = 0.42
		Ses.cal("sargi", 0.8)
	# sol kolun çevresinde dolanan şerit; sarıldıkça uzar
	var yan := Vector2(o.fz, -o.fx)
	var m := Vector3(o.px + o.fx * 0.36 + yan.x * 0.10, o.py + 1.18, o.pz + o.fz * 0.36 + yan.y * 0.10)
	for i in _bez.size():
		var b: MeshInstance3D = _bez[i]
		b.visible = u > float(i) / _bez.size() * 0.8
		var a := t * 9.0 + i * 0.62
		var r := 0.15
		b.position = m + Vector3(yan.x * cos(a) * r, sin(a) * r, yan.y * cos(a) * r) + Vector3(o.fx, 0, o.fz) * (float(i) / _bez.size() - 0.5) * 0.26
		b.rotation = Vector3(0, atan2(o.fx, o.fz), a)


func _ye_kare(u: float) -> void:
	if _cig == null:
		return
	var yan := Vector2(-o.fz, o.fx)
	var y := lerpf(1.05, 1.62, smoothstep(0.0, 0.2, u))
	_cig.position = Vector3(o.px + o.fx * 0.34 + yan.x * 0.05, o.py + y, o.pz + o.fz * 0.34 + yan.y * 0.05 + 0.04)
	if ne == "ic":
		_cig.rotation.z = lerpf(0.0, 1.1, smoothstep(0.15, 0.4, u))
	else:   # üç ısırıkta küçülür
		var isirik := floori(clampf((u - 0.2) / 0.22, 0.0, 3.0))
		if isirik > int(_cig.get_meta("n", 0)):
			_cig.set_meta("n", isirik)
			EFEKT.patla(o, _cig.position.x, _cig.position.z, Color("#d8b078"), 5, _cig.position.y, 1.3, 0.04, 0.4, 7.0)
		_cig.scale = Vector3.ONE * (1.0 - 0.27 * isirik)
	_cig.visible = u < 0.88


func _bitir() -> void:
	var f := _f
	var is_ := ne
	if is_ == "pisir":
		EFEKT.patla(o, _ates.x, _ates.z, Color(0.95, 0.93, 0.88, 0.7), 6, _ates.y + 0.9, 0.9, 0.09, 0.8, -1.0)
	if not is_ in SIRALI:
		birak()
		f.call()
		return
	f.call()
	for n in [_cig, _pis]:
		if is_instance_valid(n):
			n.queue_free()
	if not (o.pisir_basla() if is_ == "pisir" else o.kaynat_basla()):   # sırada malzeme yoksa kalk
		birak()
