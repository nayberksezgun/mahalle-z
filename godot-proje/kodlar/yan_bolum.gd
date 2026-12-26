extends Node3D
## Yan bölgelerin ortak temeli (Belediye, Kurt Deresi, Sisli Koru, Çamlıbel, Karanlık Koru, Yaban Tepe, Sarnıç).
## Alt sınıf: K bayrak öneki, SON bitiş basamağı; _kur() (kayıttan önce), _basla() (kayıttan sonra bir kez), _kare(dt), konus(n), gorev(), tamam()
const KARAKTER := preload("res://kodlar/karakter.gd")
const UI := preload("res://kodlar/ui.gd")
const ATES := preload("res://kodlar/ates.gd")
const BOLUM := {"belediye": "res://kodlar/yan_belediye.gd", "kurt_deresi": "res://kodlar/yan_kurt.gd", "sisli_koru": "res://kodlar/yan_sisli.gd", "camlibel": "res://kodlar/yan_camlibel.gd",
	"karanlik_koru": "res://kodlar/yan_karanlik.gd", "yaban_tepe": "res://kodlar/yan_yaban.gd", "sarnic": "res://kodlar/yan_sarnic.gd", "yesilkoy": "res://kodlar/yan_yesil.gd"}
var o: Node3D
var K := ""
var SON := 1
var _bar: Control
var _hazir := false
var _sahne := false
var _is := {}          # süren iş: {"p": yer, "t": geçen, "s": süre, "y": yazı, "f": bitince, "k": her saniye}
var _tuval: AStarGrid2D


func b() -> int:
	return int(o._bayrak.get(K, 0))


func bv(k: String, y = 0):
	return o._bayrak.get(K + k, y)


func bs(k: String, v) -> void:
	o._bayrak[K + k] = v


func _yer(k: String) -> Vector2:
	return Vector2(o.veri.adlar[k][0], o.veri.adlar[k][1])


func kur(oyun: Node3D) -> void:
	o = oyun
	_kur()
	_bar = Control.new()
	_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.draw.connect(func() -> void:
		if not o.ic and not _sahne:
			_bar_ciz())
	o.hud.kok.add_child(_bar)


func _kur() -> void: pass
func _basla() -> void: pass
func _kare(_dt: float) -> void: pass
func _oldu() -> void: pass          # oyuncu öldü
func konus(_n: Dictionary) -> bool: return false
func gorev() -> Dictionary: return {}
func tamam() -> Dictionary: return {}


func _process(dt: float) -> void:
	if o == null or o.npc_yon == null or o.lamba_yon == null or get_tree().paused:
		return
	if not _hazir:
		_hazir = true
		_basla()
	for q in o.ix_liste:
		if str(q.id).begins_with(K + "_"):
			q["r"] = q.r0 if not _sahne and _is.is_empty() and str(q.lab.call()) != "" else 0.0
	if o.olu:
		_is = {}
		_oldu()
		return
	_is_kare(dt)
	_kare(dt)
	_bar.queue_redraw()


func _ix(k: String, p: Vector2, r: float, lab: Callable, fn: Callable) -> void:
	o.ix_liste.append({"id": K + "_" + k, "x": p.x, "z": p.y, "r": 0.0, "r0": r, "lab": lab, "fn": fn})


## Başında durulması gereken iş: uzaklaşınca bırakılır
func _isle(p: Vector2, sure: float, yazi: String, bitti: Callable, her := Callable()) -> void:
	_is = {"p": p, "t": 0.0, "s": sure, "y": yazi, "f": bitti, "k": her, "n": 0}


func _is_kare(dt: float) -> void:
	if _is.is_empty():
		return
	if Vector2(o.px, o.pz).distance_to(_is.p) > 3.4 or o.ic:
		_is = {}
		o.ipucu("Yarım kaldı.")
		return
	_is.t += dt
	if int(_is.t) > _is.n:
		_is.n = int(_is.t)
		if _is.k.is_valid():
			_is.k.call()
	if _is.t >= _is.s:
		var f: Callable = _is.f
		_is = {}
		f.call()


func _kisi(id: String, ad: String, p: Vector2, yaw: float, cins: String, model: String, yuz := "", tint := Color.WHITE, alet := "") -> Dictionary:
	var d := KARAKTER.new()
	o.add_child(d)
	d.tint = tint
	d.kur(cins, model, false, true)
	if alet != "":
		d.tool_id = alet
	var gl := MeshInstance3D.new()
	gl.mesh = Modeller._meshler_ham.get("shadow")
	gl.material_override = o._golge_mat(0.35)
	o.add_child(gl)
	d.position = Vector3(p.x, 0, p.y)
	gl.position = d.position
	d.yaw = yaw
	d.poz()
	var n := {"id": id, "ad": ad, "x": p.x, "z": p.y, "yaw": yaw, "node": d, "golge": gl, "yuz": yuz if yuz != "" else "%s_%s" % [KARAKTER.meslek_dosya(model), "k" if cins == "f" else "e"], "ln": [], "gorlar": []}
	o.npc_yon.liste.append(n)
	return n


func _kaldir(id: String) -> void:
	for n in o.npc_yon.liste.duplicate():
		if n.id == id:
			n.node.queue_free()
			n.golge.queue_free()
			o.npc_yon.liste.erase(n)


func _ilerle(n: int, baslik := "", alt := "", xp := 0, son := false) -> void:
	o._bayrak[K] = n
	if xp > 0:
		o.xp_ekle(xp)
	if baslik != "":
		o.hud.duyur(baslik, alt, 3.4)
	Ses.cal("gorevTamam" if son else "gorevYeni", 0.8)
	o.dg_goster()
	o.kaydet()


func _konus(l: Array, son := Callable()) -> void:
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(l, func() -> void:
		o.get_tree().paused = false
		if son.is_valid():
			son.call())


## Konuşma, ardından seçim. sec: [[yazı, Callable], ...]
func _sor(l: Array, ad: String, metin: String, sec: Array) -> void:
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(l, func() -> void:
		o.get_tree().paused = true
		o.npc_yon.dlg.soyle(ad, metin, sec.map(func(q): return [q[0], func() -> void:
			o.get_tree().paused = false
			q[1].call()]), func() -> void: o.get_tree().paused = false))


func _ver(L: Array) -> void:
	for q in L:
		var v: int = o.ver(q[0], q[1])
		if v < q[1]:
			o.yere_birak(q[0], q[1] - v)


func _model(ad: String, p: Vector2, yaw := 0.0, y := 0.0, s := 1.0) -> MeshInstance3D:
	return o._tek(ad, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), Vector3(p.x, y, p.y)), Color.WHITE, 0.0, true)


func _kapat(p: Vector2, w: float, d: float) -> void:
	for j in range(int((p.y - d / 2.0) * 2.0), int(ceilf((p.y + d / 2.0) * 2.0))):
		for i in range(int((p.x - w / 2.0) * 2.0), int(ceilf((p.x + w / 2.0) * 2.0))):
			o.engel[j * o.R2 + i] = 1


## Oyuncu yeni konan eşyanın içinde kaldıysa kenara
func _yer_ac() -> void:
	if not o.bos_mu(o.px, o.pz, 0.25):
		o._serbest_yer()


func _ates(p: Vector2, y := 0.12) -> Node3D:
	var a: Node3D = ATES.new()
	a.position = Vector3(p.x, y, p.y)
	a.olcek = 1.15
	a.add_to_group("alev")
	o.add_child(a)
	if not o.veri.has("kampAtes"):
		o.veri["kampAtes"] = []
	o.veri.kampAtes.append([p.x, p.y, y])
	return a


## m çevresinde n saldırgan (ekran dışından)
func _saldir(m: Vector2, n: int, r0 := 11.0, r1 := 17.0, hp := 3.0, tur := "") -> Array:
	var L: Array = []
	for i in n:
		for d in 60:
			var a := randf() * TAU
			var p := m + Vector2.from_angle(a) * randf_range(r0, r1)
			if o.zombi_yon._bos(p.x, p.y) and o._acik_alan(p.x, p.y) and p.distance_to(Vector2(o.px, o.pz)) > minf(r0, 8.0):
				var q: Dictionary = o.zombi_yon.yarat(p.x, p.y, hp, "", "", tur)
				q.ch = true
				q["kal"] = 1
				q["yb"] = 1
				L.append(q)
				break
	return L


func _yakin(p: Vector2, r: float) -> int:
	return o.zombi_yon.liste.filter(func(q): return not q.has("insan") and Vector2(q.x, q.z).distance_to(p) < r).size()


## a'dan b'ye binaların çevresinden dolaşan yol
func _rota(a: Vector2, c: Vector2) -> PackedVector2Array:
	if _tuval == null:
		_tuval = AStarGrid2D.new()
		var n := int(o.R2) / 2
		_tuval.region = Rect2i(0, 0, n, n)
		_tuval.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		_tuval.update()
		for j in n:
			for i in n:
				if not o.bos_mu(i + 0.5, j + 0.5, 0.4):
					_tuval.set_point_solid(Vector2i(i, j))
	var L := PackedVector2Array()
	for q in _tuval.get_id_path(Vector2i(a), Vector2i(c), true):
		L.append(Vector2(q) + Vector2(0.5, 0.5))
	return L


## Alt çubuğun üstünde görev düğmesi (siren, çan, vana)
func _dugme_kur(yazi: String, fn: Callable) -> Button:
	UI.ahsap = true
	var d := UI.dugme(yazi, false, 40, 13)
	UI.ahsap = false
	d.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	d.position = Vector2(-70, -238)
	d.custom_minimum_size = Vector2(140, 40)
	d.grow_horizontal = Control.GROW_DIRECTION_BOTH
	d.visible = false
	d.pressed.connect(fn)
	o.hud.kok.add_child(d)
	return d


## Ekranın kıyısında yön oku (ses oradan geliyor)
func _ok(h: Vector2, yazi: String, a := 1.0, renk := Color("#ffe9b0")) -> void:
	var v := h - Vector2(o.px, o.pz)
	if v.length() < 0.5:
		return
	var y := Vector2(v.x, v.y * 0.8).normalized()
	var m := _bar.size / 2.0 + Vector2(0, -40) + y * minf(150.0, _bar.size.x * 0.38)
	var d := Vector2(-y.y, y.x)
	var f: Font = o.hud.yazi_tipi(800)
	_bar.draw_colored_polygon(PackedVector2Array([m + y * 21.0, m - y * 11.0 + d * 15.0, m - y * 4.0, m - y * 11.0 - d * 15.0]), Color("#1d120a", a))
	_bar.draw_colored_polygon(PackedVector2Array([m + y * 16.0, m - y * 7.0 + d * 10.0, m - y * 2.0, m - y * 7.0 - d * 10.0]), Color(renk, a))
	var w := f.get_string_size(tr(yazi), HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	_bar.draw_string_outline(f, m + Vector2(-w / 2.0, 34), tr(yazi), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color("#1d120a", a))
	_bar.draw_string(f, m + Vector2(-w / 2.0, 34), tr(yazi), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(renk, a))


# ---------------- alt çubuk ----------------
func _bar_ciz() -> void:
	if not _is.is_empty():
		_cubuk(_is.y, _is.t / _is.s, Color("#e8dcb8"))


func _cubuk(yazi: String, u: float, renk: Color, yrenk := Color("#ffe9b0")) -> void:
	var f: Font = o.hud.yazi_tipi(800)
	var x := roundf(_bar.size.x / 2.0) - 70.0
	var y := _bar.size.y - 172.0
	_bar.draw_string_outline(f, Vector2(x + 1, y - 3), tr(yazi), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color("#1d120a"))
	_bar.draw_string(f, Vector2(x + 1, y - 3), tr(yazi), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, yrenk)
	_bar.draw_rect(Rect2(x, y, 116, 10), Color("#1d120a"))
	_bar.draw_rect(Rect2(x + 2, y + 2, 112, 6), Color("#4a3220"))
	_bar.draw_rect(Rect2(x + 2, y + 2, roundf(112.0 * clampf(u, 0.0, 1.0)), 6), renk)


func _p(v: Vector2) -> Array:
	return [v.x, v.y]
