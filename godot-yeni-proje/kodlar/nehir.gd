extends CanvasLayer
## Nehir (yalnız Sessiz Vadi): su, akıntı (boğulma), kırık köprü ve 5 bölümlük köprü inşaatı.
## Veri: veri/sessiz_vadi_nehir.json (örnek noktalar + köprü), sessiz_vadi_nehir.bin (kara/su/kıyı ızgarası)

const ESYA := preload("res://kodlar/esya.gd")
const UI := preload("res://kodlar/ui.gd")
const GBLOK := {"kalas": 100, "kontrplak": 60, "civi": 50, "tas": 100, "celik": 20}
const ASAMA := 5

var o: Node3D
var var_mi := false
var sam: Array = []          # [x, z, tx, tz, hw]
var B: Dictionary = {}
var rvg: PackedByteArray
var R2 := 0
var su_mi: MeshInstance3D
var kopru_mi: MeshInstance3D
var kopruler: Array = [null, null, null, null, null, null]
var goster_as := -1
var _bar: Array = []
var _kapsam_as := -1
var akin: Dictionary = {}
var foam: MultiMeshInstance3D
var foam_d: Array = []
var panel: PanelContainer
var icerik: VBoxContainer
var calisma := 0.0
var _t := 0.0
var _tmr := 0.0


func _init() -> void:
	layer = 34
	process_mode = Node.PROCESS_MODE_ALWAYS


# ------------------------------------------------------------ durum
func asama() -> int:
	return ASAMA if o._bayrak.has("brg") else int(o._bayrak.get("brgS", 0))


func yapiliyor() -> bool:
	return not o._bayrak.has("brg") and o._bayrak.has("brgB")


func gunsaat() -> float:
	return float(o.gun) + o.tod


func ihtiyac(k: String) -> int:
	return int(GBLOK[k]) / ASAMA


func bd() -> Dictionary:
	if not o._bayrak.has("brgD"):
		o._bayrak["brgD"] = {}
	return o._bayrak["brgD"]


func toplam() -> float:
	var s := 0
	for k in GBLOK:
		s += int(GBLOK[k])
	var cur := 0.0
	for k in GBLOK:
		cur += minf(ihtiyac(k), int(bd().get(k, 0)))
	var a := asama()
	return float(a) * s / ASAMA + (s / float(ASAMA) if yapiliyor() else cur)


func hepsi_tamam() -> bool:
	for k in GBLOK:
		if int(bd().get(k, 0)) < ihtiyac(k):
			return false
	return true


func etiket() -> String:
	return "KIRIK KÖPRÜ" if not o._bayrak.has("brgInfo") else ("İNŞAAT SÜRÜYOR" if yapiliyor() else "KÖPRÜ İNŞAATI")


# ------------------------------------------------------------ kurulum
func kur(oyun: Node3D) -> void:
	o = oyun
	if o.bolge != "sessiz_vadi":
		return
	var f := FileAccess.open("res://veri/sessiz_vadi_nehir.json", FileAccess.READ)
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if d.riv.is_empty():
		return
	sam = d.riv[0].sam
	B = d.B if d.B != null else {}
	rvg = FileAccess.get_file_as_bytes("res://veri/sessiz_vadi_nehir.bin")
	R2 = int(o.R2)
	var_mi = true
	_su_kur()
	_kopru_guncelle()
	_foam_kur()
	if not B.is_empty():
		var sx := sin(float(B.yaw))
		var cz := cos(float(B.yaw))
		var gE := float(B.gap) * (1.0 - float(asama()) / ASAMA)
		for u in [gE + 1.3, -(gE + 1.3)]:
			o.ix_liste.append({"id": "kopru", "x": float(B.x) + sx * u, "z": float(B.z) + cz * u, "r": 4.4,
				"fn": Callable(self, "_ix_kullan"), "lab": Callable(self, "_ix_etiket")})
	_panel_kur()


func _ix_etiket() -> String:
	return "" if o._bayrak.has("brg") else etiket()


func _ix_kullan() -> void:
	if o._bayrak.has("brg"):
		return
	if not o._bayrak.has("brgInfo"):
		o.ipucu("Köprü kırık. Nasıl onarılacağını bilen biri lazım: Hayatta Kalanlar Kampı’nda Usta Remzi’ye sor.")
		return
	ac()


# ------------------------------------------------------------ geometri
func _p(a: Array, off: float, y: float) -> Vector3:
	return Vector3(float(a[0]) - float(a[3]) * off, y, float(a[1]) + float(a[2]) * off)


func _kuad(st: SurfaceTool, p1: Vector3, p2: Vector3, p3: Vector3, p4: Vector3, c1: Color, c2: Color, c3: Color, c4: Color) -> void:
	for v in [[p1, c1], [p2, c2], [p3, c3], [p1, c1], [p3, c3], [p4, c4]]:
		st.set_color(v[1])
		st.set_normal(Vector3.UP)
		st.add_vertex(v[0])


func _su_kur() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wc := Color("#3e6f7a")
	var ec := Color("#5f949a")
	var mud := Color("#4a3b28")
	var mud2 := Color("#5a4a30")
	var n := float(o.veri.N)
	for q in sam.size() - 1:
		var a: Array = sam[q]
		var b: Array = sam[q + 1]
		if (float(a[0]) < -3 or float(a[0]) > n + 3 or float(a[1]) < -3 or float(a[1]) > n + 3) and (float(b[0]) < -3 or float(b[0]) > n + 3 or float(b[1]) < -3 or float(b[1]) > n + 3):
			continue
		var ahw := float(a[4])
		var bhw := float(b[4])
		_kuad(st, _p(a, 0, 0.035), _p(b, 0, 0.035), _p(b, bhw, 0.035), _p(a, ahw, 0.035), wc, wc, ec, ec)
		_kuad(st, _p(a, 0, 0.035), _p(a, -ahw, 0.035), _p(b, -bhw, 0.035), _p(b, 0, 0.035), wc, ec, ec, wc)
		if minf(float(a[0]), float(b[0])) > 10.0:  # deniz agzinda kiyi cizgisi yok
			_kuad(st, _p(a, ahw, 0.012), _p(b, bhw, 0.012), _p(b, bhw + 0.6, 0.012), _p(a, ahw + 0.6, 0.012), mud, mud, mud2, mud2)
			_kuad(st, _p(a, -ahw, 0.012), _p(a, -ahw - 0.6, 0.012), _p(b, -bhw - 0.6, 0.012), _p(b, -bhw, 0.012), mud, mud2, mud2, mud)
	su_mi = MeshInstance3D.new()
	su_mi.mesh = st.commit()
	su_mi.material_override = Modeller.mat(false)
	o.add_child(su_mi)


func _kutu(st: SurfaceTool, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, c: Color) -> void:
	var yuz := [
		[Vector3.UP, 1.0, [Vector3(x0, y1, z0), Vector3(x0, y1, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0)]],
		[Vector3.DOWN, 0.45, [Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x0, y0, z1)]],
		[Vector3.RIGHT, 0.8, [Vector3(x1, y0, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(x1, y0, z1)]],
		[Vector3.LEFT, 0.7, [Vector3(x0, y0, z0), Vector3(x0, y0, z1), Vector3(x0, y1, z1), Vector3(x0, y1, z0)]],
		[Vector3.BACK, 0.85, [Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x0, y1, z1)]],
		[Vector3.FORWARD, 0.75, [Vector3(x0, y0, z0), Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(x1, y0, z0)]],
	]
	for f in yuz:
		var k: float = f[1]
		var col := Color(c.r * k, c.g * k, c.b * k)
		var p: Array = f[2]
		for i in [0, 1, 2, 0, 2, 3]:
			st.set_color(col)
			st.set_normal(f[0])
			st.add_vertex(p[i])


func _kopru_mesh(sv: int) -> Mesh:
	var bw := float(B.bw)
	var Lh := float(B.Lh)
	var hw := float(B.hw)
	var fixed := sv >= 5
	var gap := float(B.gap) * (1.0 - sv / 5.0)
	var wd := [Color("#8a6a42"), Color("#7a5c38"), Color("#6e5232")]
	var post := Color("#5a4128")
	var beam := Color("#6b4f30")
	var dark := Color("#3b2c1c")
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z := -Lh + 0.25
	var i := 0
	while z < Lh - 0.1:
		if fixed or absf(z) >= gap - 0.05:
			_kutu(st, -bw, 0.2, z - 0.19, bw, 0.29, z + 0.19, wd[i % 3])
		z += 0.46
		i += 1
	for sx in [-1.0, 1.0]:
		var x: float = sx * (bw - 0.22)
		if fixed:
			_kutu(st, x - 0.11, 0.08, -Lh, x + 0.11, 0.22, Lh, beam)
		else:
			_kutu(st, x - 0.11, 0.08, gap + 0.5, x + 0.11, 0.22, Lh, beam)
			_kutu(st, x - 0.11, 0.08, -Lh, x + 0.11, 0.22, -(gap + 0.5), beam)
		var zz := -(hw + 1.5)
		while zz <= hw + 1.5:
			if fixed or absf(zz) >= gap + 0.3:
				var px: float = sx * (bw + 0.12)
				_kutu(st, px - 0.06, 0.0, zz - 0.06, px + 0.06, 1.05, zz + 0.06, post)
			zz += 1.65
		var seg: Array = [[-(hw + 1.5), hw + 1.5]] if fixed else [[-(hw + 1.5), -(gap + 0.3)], [gap + 0.3, hw + 1.5]]
		for s in seg:
			var rx: float = sx * (bw + 0.12)
			_kutu(st, rx - 0.04, 0.92, s[0], rx + 0.04, 1.02, s[1], beam)
			_kutu(st, rx - 0.03, 0.55, s[0], rx + 0.03, 0.62, s[1], beam)
	for zp in [-(hw + 0.6), hw + 0.6]:
		for sx in [-1.0, 1.0]:
			var qx: float = sx * (bw - 0.25)
			_kutu(st, qx - 0.1, -0.7, zp - 0.1, qx + 0.1, 0.2, zp + 0.1, dark)
	if not fixed:
		for sz in [-1.0, 1.0]:
			var g: float = sz * gap
			_kutu(st, -bw - 0.1, 0.78, g - 0.03, bw + 0.1, 0.9, g + 0.03, Color("#c0392b"))
			_kutu(st, -bw * 0.5 - 0.05, 0.78, g - 0.035, -bw * 0.5 + 0.2, 0.9, g + 0.035, Color("#f2eee8"))
			_kutu(st, bw * 0.4, 0.78, g - 0.035, bw * 0.4 + 0.25, 0.9, g + 0.035, Color("#f2eee8"))
		for t in [[-0.8, -gap + 0.3, 0.6], [0.6, gap - 0.4, 0.5], [-0.2, gap - 0.2, 0.4]]:
			_kutu(st, t[0] - 0.1, 0.04, t[1] - t[2] / 2.0, t[0] + 0.1, 0.1, t[1] + t[2] / 2.0, wd[1])
	return st.commit()


func _kopru_guncelle() -> void:
	if B.is_empty():
		return
	var sv := mini(asama(), 5)
	if sv != goster_as:
		goster_as = sv
		if kopruler[sv] == null:
			kopruler[sv] = _kopru_mesh(sv)
		if kopru_mi == null:
			kopru_mi = MeshInstance3D.new()
			kopru_mi.material_override = Modeller.mat(false)
			kopru_mi.position = Vector3(float(B.x), 0, float(B.z))
			kopru_mi.rotation.y = float(B.yaw)
			o.add_child(kopru_mi)
		kopru_mi.mesh = kopruler[sv]
	_bariyer()


# köprü üstünde mi (hücre merkezine göre, web: RVB)
func _guverte(cx: float, cz: float, sv: int) -> bool:
	if B.is_empty():
		return false
	var dx := cx - float(B.x)
	var dz := cz - float(B.z)
	var y := float(B.yaw)
	var c := cos(y)
	var s := sin(y)
	var ax := absf(dx * c - dz * s)
	var az := absf(dx * s + dz * c)
	var gE := float(B.gap) * (1.0 - sv / 5.0)
	return ax <= float(B.bw) and az <= float(B.Lh) and (sv >= 5 or az >= gE)


## kırık boşluğun kenarına geçilmez bant (web: SG=1)
func _bariyer() -> void:
	if B.is_empty():
		return
	for k in _bar:
		o.engel[k] = 0
	_bar.clear()
	var sv := mini(asama(), 5)
	if sv >= 5:
		return
	var gE := float(B.gap) * (1.0 - sv / 5.0)
	var y := float(B.yaw)
	var c := cos(y)
	var s := sin(y)
	var r := float(B.Lh) + 2.0
	for j in range(floori((float(B.z) - r) * 2.0), ceili((float(B.z) + r) * 2.0)):
		for i in range(floori((float(B.x) - r) * 2.0), ceili((float(B.x) + r) * 2.0)):
			if i < 0 or j < 0 or i >= R2 or j >= R2:
				continue
			var px := (i + 0.5) / 2.0 - float(B.x)
			var pz := (j + 0.5) / 2.0 - float(B.z)
			var ax := absf(px * c - pz * s)
			var az := absf(px * s + pz * c)
			if az >= gE and az <= gE + 0.35 and ax <= float(B.bw) + 0.3:
				var k: int = j * R2 + i
				if o.engel[k] == 0:
					o.engel[k] = 1
					_bar.append(k)


func su_icinde(x: float, z: float) -> bool:
	var i := floori(x * 2.0)
	var j := floori(z * 2.0)
	if i < 0 or j < 0 or i >= R2 or j >= R2:
		return false
	if rvg[j * R2 + i] != 1:
		return false
	return not _guverte((i + 0.5) / 2.0, (j + 0.5) / 2.0, asama())


func akis(x: float, z: float) -> Vector2:
	var best := 1e9
	var bi := 0
	for q in sam.size():
		var a: Array = sam[q]
		var d := (float(a[0]) - x) * (float(a[0]) - x) + (float(a[1]) - z) * (float(a[1]) - z)
		if d < best:
			best = d
			bi = q
	return Vector2(float(sam[bi][2]), float(sam[bi][3]))


# ------------------------------------------------------------ köpük
func _foam_kur() -> void:
	var bm := BoxMesh.new()
	bm.size = Vector3(0.07, 0.012, 1.6)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.9, 0.97, 1.0, 0.55)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var toplam_u := 0.0
	for q in range(1, sam.size()):
		toplam_u += Vector2(float(sam[q][0]) - float(sam[q - 1][0]), float(sam[q][1]) - float(sam[q - 1][1])).length()
	var n := int(toplam_u / 1.9)
	mm.mesh = bm
	mm.instance_count = n
	for i in n:
		foam_d.append({"off": randf_range(-0.85, 0.85), "ph": randf() * toplam_u, "spd": 2.4 + randf() * 1.3})
	foam_d.append({"L": toplam_u})
	foam = MultiMeshInstance3D.new()
	foam.multimesh = mm
	foam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.add_child(foam)


func _foam_kare() -> void:
	if foam == null:
		return
	var L: float = foam_d[foam_d.size() - 1].L
	var mm := foam.multimesh
	var n := mm.instance_count
	for i in n:
		var f: Dictionary = foam_d[i]
		var u := fposmod(float(f.ph) + _t * float(f.spd), L)
		var q := mini(sam.size() - 1, int(u / L * (sam.size() - 1)))
		var a: Array = sam[q]
		var hw := float(a[4])
		var off: float = float(f.off) * hw * 0.9
		var p := Vector3(float(a[0]) - float(a[3]) * off, 0.04, float(a[1]) + float(a[2]) * off)
		if absf(p.x - o.px) > 24.0 or absf(p.z - o.pz) > 26.0:
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), p))
			continue
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, atan2(float(a[2]), float(a[3]))), p))


# ------------------------------------------------------------ her kare
func kare(dt: float) -> void:
	if not var_mi:
		return
	_t += dt
	_tmr += dt
	if _tmr > 0.06:
		_tmr = 0.0
		_foam_kare()
	_tick()
	_akinti(dt)
	_zombiler(dt)


## Nehre yakınlık 0..1 (web: RV_SND)
func ses_v() -> float:
	if not var_mi:
		return 0.0
	var m := 99.0
	var i := 0
	while i < sam.size():
		var a: Array = sam[i]
		var d := Vector2(float(a[0]) - o.px, float(a[1]) - o.pz).length() - float(a[4])
		if d < m:
			m = d
		i += 3
	return clampf(1.0 - m / 22.0, 0.0, 1.0)


func _tick() -> void:
	if not yapiliyor() or gunsaat() - float(o._bayrak.brgB) < 1.0:
		return
	var s := asama() + 1
	o._bayrak["brgS"] = s
	o._bayrak.erase("brgB")
	o._bayrak["brgD"] = {}
	var son := s >= ASAMA
	if son:
		o._bayrak["brg"] = 1
	_kopru_guncelle()
	Ses.cal("level", 0.9)
	o.xp_ekle(300 if son else 80)
	if son:
		o.hud.duyur("Köprü onarıldı!", "Artık nehrin karşısına geçebilirsin.", 3.6)
	else:
		o.hud.duyur("Köprünün %d. bölümü bitti" % s, "Sıradaki bölüm için malzeme bırak. (%d/%d)" % [s, ASAMA], 3.8)
	if panel.visible:
		_ciz()


func _akinti(dt: float) -> void:
	if o.ic or o.olu or Oturum.god or o.get_tree().paused:
		akin = {}
		return
	if akin.is_empty():
		if not su_icinde(o.px, o.pz):
			return
		akin = {"t": 0.0, "x": o.px, "z": o.pz}
		Ses.cal("hurtM", 0.9)
		o.hud.yukselen(o.px, o.pz, "Akıntı!", Color("#7ad0ff"), 1.9)
		o.hud.duyur("Akıntıya kapıldın!", "Nehir seni götürüyor…", 1.8)
	var f := akis(float(akin.x), float(akin.z))
	akin.t += dt
	akin.x += f.x * 3.4 * dt
	akin.z += f.y * 3.4 * dt
	o.px = akin.x
	o.pz = akin.z
	o.fx = f.x
	o.fz = f.y
	if akin.t > 1.4 and o.can > 0.0:
		o.can = 0.0
		akin = {}
		o.hud.duyur("Boğuldun", "Nehrin akıntısına kapılıp boğuldun.", 3.0)


func _zombiler(dt: float) -> void:
	for q in o.zombi_yon.liste.duplicate():
		if q.has("insan"):
			continue
		if not q.has("sw"):
			if not su_icinde(q.x, q.z):
				continue
			q["sw"] = 0.0
		q.sw += dt
		var f := akis(q.x, q.z)
		q.x += f.x * 3.0 * dt
		q.z += f.y * 3.0 * dt
		q.mv = 0.0
		q.fx = f.x
		q.fz = f.y
		if q.sw > 1.8:
			o.zombi_yon.liste.erase(q)
			if is_instance_valid(q.node):
				q.node.queue_free()
			if is_instance_valid(q.golge):
				q.golge.queue_free()


# ------------------------------------------------------------ köprü paneli
func _panel_kur() -> void:
	panel = UI.panel(Color(0.09, 0.08, 0.06, 0.98))
	panel.visible = false
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -180
	panel.offset_right = 180
	panel.offset_top = -280
	panel.offset_bottom = 270
	add_child(panel)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(sc)
	icerik = VBoxContainer.new()
	icerik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	icerik.add_theme_constant_override("separation", 6)
	sc.add_child(icerik)


func ac() -> void:
	panel.visible = true
	o.get_tree().paused = true
	calisma = 0.0
	_ciz()


func kapat() -> void:
	if calisma > 0.0:
		return
	panel.visible = false
	o.get_tree().paused = false


func _ciz() -> void:
	for c in icerik.get_children():
		c.queue_free()
	var st := asama()
	var yuzde := roundi(toplam() / float(_toplam_sayi()) * 100.0)
	icerik.add_child(UI.etiket("KÖPRÜ İNŞAATI · %d/%d. bölüm" % [mini(ASAMA, st + 1), ASAMA], 17, Color("#f0d9a0"), 800))
	var ds := UI.etiket("Köprü %d bölümde yapılır. Bir bölümün malzemesi tamamlanınca inşaat başlar ve 1 oyun günü sürer. Bırakılan malzeme geri alınmaz. Toplam %%%d" % [ASAMA, yuzde], 12, Color("#9a927e"), 500)
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	icerik.add_child(ds)
	if yapiliyor():
		var el := clampf(gunsaat() - float(o._bayrak.brgB), 0.0, 1.0)
		icerik.add_child(UI.etiket("%d. bölüm inşa ediliyor…" % (st + 1), 14, Color("#f0d9a0"), 700))
		var pb := ProgressBar.new()
		pb.max_value = 1.0
		pb.value = el
		pb.show_percentage = false
		pb.custom_minimum_size.y = 14
		icerik.add_child(pb)
		var sa := maxi(1, ceili((1.0 - el) * 24.0))
		var t := UI.etiket("Yaklaşık %d oyun saati kaldı. Uyuyarak ya da başka işlerle zamanı geçirebilirsin." % sa, 12, Color("#9a927e"), 500)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		icerik.add_child(t)
	else:
		for k in GBLOK:
			var n := ihtiyac(k)
			var g := mini(n, int(bd().get(k, 0)))
			var has := int(o.envanter.get(k, 0))
			var left := n - g
			var satir := HBoxContainer.new()
			satir.add_theme_constant_override("separation", 6)
			var ik := ESYA.ikon(k)
			if ik != null:
				var tr := TextureRect.new()
				tr.texture = ik
				tr.custom_minimum_size = Vector2(30, 30)
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				satir.add_child(tr)
			var ad := UI.etiket("%s  %d / %d  ·  çantada %d" % [ESYA.ESYA[k][0], g, n, has], 13, UI.KREM, 700)
			ad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			satir.add_child(ad)
			icerik.add_child(satir)
			var pb2 := ProgressBar.new()
			pb2.max_value = float(n)
			pb2.value = float(g)
			pb2.show_percentage = false
			pb2.custom_minimum_size.y = 8
			icerik.add_child(pb2)
			var bt := HBoxContainer.new()
			bt.add_theme_constant_override("separation", 6)
			var kk: String = k
			for e in [["+1", 1], ["+10", 10], ["Hepsini bırak", -1]]:
				var b := UI.dugme(e[0], false, 34, 12)
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				b.disabled = left <= 0 or has <= 0 or calisma > 0.0
				var a: int = e[1]
				b.pressed.connect(func() -> void: _birak(kk, a))
				bt.add_child(b)
			icerik.add_child(bt)
		if calisma > 0.0:
			icerik.add_child(UI.etiket("Malzeme tamam, inşaat başlıyor…", 13, Color("#f0d9a0"), 700))
	var kp := UI.dugme("Kapat", false, 44, 14)
	kp.disabled = calisma > 0.0
	kp.pressed.connect(kapat)
	icerik.add_child(kp)


func _toplam_sayi() -> int:
	var s := 0
	for k in GBLOK:
		s += int(GBLOK[k])
	return s


func _birak(k: String, a: int) -> void:
	var left := ihtiyac(k) - int(bd().get(k, 0))
	var has := int(o.envanter.get(k, 0))
	var n := left if a < 0 else a
	n = mini(n, mini(left, has))
	if n <= 0:
		return
	o.envanter[k] = has - n
	if int(o.envanter[k]) <= 0:
		o.envanter.erase(k)
	bd()[k] = int(bd().get(k, 0)) + n
	Ses.cal("bmetal" if (k == "celik" or k == "civi") else "bwood", 0.9)
	if hepsi_tamam():
		calisma = 0.001
		_ciz()
		var tw := create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_interval(2.5)
		tw.tween_callback(_insaat_basla)
	else:
		_ciz()


func _insaat_basla() -> void:
	calisma = 0.0
	o._bayrak["brgB"] = gunsaat()
	panel.visible = false
	o.get_tree().paused = false
	Ses.cal("level", 0.9)
	o.hud.duyur("%d. bölümün inşaatı başladı" % (asama() + 1), "1 oyun günü sürecek. Beklerken uyuyabilir, başka işlere bakabilirsin.", 4.2)
	o.kaydet()


# ------------------------------------------------------------ Usta Remzi
func remzi_konus(n: Dictionary, dlg: Node, son: Callable) -> void:
	var ad: String = n.ad
	if o._bayrak.has("brg"):
		dlg.soyle(ad, "Köprü sapasağlam. İyi iş çıkardık evladım.", [], son)
		return
	if not o._bayrak.has("brgInfo"):
		var ln := [
			"Köprüyü mü soruyorsun? Elbette yaparım, o köprüyü ben de yürüdüm eskiden.",
			"Ama yarım iş olmaz. Toplam 100 kalas, 60 kontrplak, 50 çivi, 100 taş ve 20 çelik. Bunlardan az gelirse nehir ilk selde alır götürür.",
			"Hepsini tek seferde yapmayız, beş bölüme böleriz. Her bölümün malzemesi köprünün başına gelince inşaat başlar, bir gün sürer. Kalasların oturması zaman ister.",
			"Her bölüm için 20 kalas, 12 kontrplak, 10 çivi, 20 taş, 4 çelik. Ne bulursan köprünün başına bırak, çantanı boşalt.",
			"Kalas odundan, kontrplak kalas ve kumaştan, çelik demirden çıkar; hepsini tezgâhta yaparsın. Kumaş biterse Hatice’nin kampındaki Ali odunla takas ediyor.",
		]
		var s: Array = []
		for t in ln:
			s.append([ad, t])
		dlg.dizi(s, func() -> void:
			o._bayrak["brgInfo"] = 1
			o.hud.duyur("Köprü: 5 bölüm", "Her bölüm: 20 kalas · 12 kontrplak · 10 çivi · 20 taş · 4 çelik. Köprü başından bırak, 1 gün sürer.", 6.0)
			son.call())
		return
	var st := asama()
	if yapiliyor():
		dlg.soyle(ad, "%d. bölüm yapılıyor, biraz sabret. Kalaslar oturmadan üstüne basılmaz. Bir günde biter." % (st + 1), [], son)
		return
	var eksik: Array = []
	for k in GBLOK:
		var e := ihtiyac(k) - int(bd().get(k, 0))
		if e > 0:
			eksik.append("%d %s" % [e, str(ESYA.ESYA[k][0]).to_lower()])
	if not eksik.is_empty():
		dlg.soyle(ad, "%d. bölüm için daha eksiğimiz var: %s. Köprünün başında bırak, çantan boşalsın." % [st + 1, ", ".join(eksik)], [], son)
	else:
		dlg.soyle(ad, "Bu bölümün malzemesi tamam, köprünün başına git.", [], son)
