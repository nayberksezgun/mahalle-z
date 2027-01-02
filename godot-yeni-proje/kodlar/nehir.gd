extends CanvasLayer
## Nehir (yalnız Sessiz Vadi): su, akıntı (boğulma), kırık köprü ve 3 bölümlük köprü inşaatı.
## Veri: veri/sessiz_vadi_nehir.json (örnek noktalar + köprü), sessiz_vadi_nehir.bin (kara/su/kıyı ızgarası)

const ESYA := preload("res://kodlar/esya.gd")
const UI := preload("res://kodlar/ui.gd")
const GBLOK := {"kalas": 42, "kontrplak": 24, "civi": 24, "tas": 42, "celik": 9}      # üç bölümün toplamı
const KAMP_PAYI := {"kalas": 4, "kontrplak": 2, "tas": 4, "civi": 3}   # kamptakilerin her sabah getirdiği
const ASAMA := 3
const MODEL := [0, 2, 4, 5]      # bölüm -> kopru_N modeli (model dosyasında beş basamak var)

var o: Node3D
var var_mi := false
var sam: Array = []          # [x, z, tx, tz, hw]
var B: Dictionary = {}
var rvg: PackedByteArray
var R2 := 0
var su_mi: MeshInstance3D
var kopru_mi: MeshInstance3D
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


## Görev yazısının altındaki liste: çantadaki / gereken
func malzeme() -> Dictionary:
	var m := {}
	if asama() + (1 if yapiliyor() else 0) >= ASAMA:
		return m
	for k in GBLOK:
		var e := ihtiyac(k) - (0 if yapiliyor() else int(bd().get(k, 0)))
		if e > 0:
			m[k] = e
	return m


func hepsi_tamam() -> bool:
	for k in GBLOK:
		if int(bd().get(k, 0)) < ihtiyac(k):
			return false
	return true


func etiket() -> String:
	return "KIRIK KÖPRÜ" if not o._bayrak.has("brgInfo") else ("İNŞAAT SÜRÜYOR" if yapiliyor() else "KÖPRÜ İNŞAATI")


## Köprü eskiden beş bölümdü: yarım kalmış inşaat üç bölümlük sayıma çevrilir
func _eski_kayit() -> void:
	if o._bayrak.has("kop3"):
		return
	o._bayrak["kop3"] = 1
	if o._bayrak.has("brg") or not o._bayrak.has("brgS"):
		return
	var e := int(o._bayrak.brgS)
	var y := mini(ASAMA - 1, roundi(e * 3.0 / 5.0))
	o._bayrak["brgS"] = y
	o._bayrak["knD"] = y + (1 if int(o._bayrak.get("knD", 0)) > e else 0)
	o._bayrak.erase("knK")


# ------------------------------------------------------------ kurulum
func kur(oyun: Node3D) -> void:
	o = oyun
	_eski_kayit()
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
	Modeller.glb_ekle("res://varliklar/kopru.glb")
	_su_kur()
	_kopru_guncelle()
	_foam_kur()
	if not B.is_empty():
		var sx := sin(float(B.yaw))
		var cz := cos(float(B.yaw))
		var gE: float = float(B.gap) * (1.0 - MODEL[mini(asama(), ASAMA)] / 5.0)
		for u in [gE + 1.3, -(gE + 1.3)]:
			o.ix_liste.append({"id": "kopru", "x": float(B.x) + sx * u, "z": float(B.z) + cz * u, "r": 4.4,
				"fn": Callable(self, "_ix_kullan"), "lab": Callable(self, "_ix_etiket")})
	_panel_kur()


func _ix_etiket() -> String:
	return "" if o._bayrak.has("brg") else etiket()


func _ix_kullan() -> void:
	if o._bayrak.has("brg") or o.kg_yon.durbun():
		return
	if not o._bayrak.has("brgInfo"):
		o.ipucu("Köprü kırık. Nasıl onarılacağını bilen biri lazım: kamptakilere sor.")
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
		if (float(a[0]) < -26 or float(a[0]) > n + 3 or float(a[1]) < -3 or float(a[1]) > n + 3) and (float(b[0]) < -26 or float(b[0]) > n + 3 or float(b[1]) < -3 or float(b[1]) > n + 3):
			continue
		var ahw := float(a[4])
		var bhw := float(b[4])
		_kuad(st, _p(a, 0, 0.035), _p(b, 0, 0.035), _p(b, bhw, 0.035), _p(a, ahw, 0.035), wc, wc, ec, ec)
		_kuad(st, _p(a, 0, 0.035), _p(a, -ahw, 0.035), _p(b, -bhw, 0.035), _p(b, 0, 0.035), wc, ec, ec, wc)
		_kuad(st, _p(a, ahw, 0.012), _p(b, bhw, 0.012), _p(b, bhw + 0.6, 0.012), _p(a, ahw + 0.6, 0.012), mud, mud, mud2, mud2)
		_kuad(st, _p(a, -ahw, 0.012), _p(a, -ahw - 0.6, 0.012), _p(b, -bhw - 0.6, 0.012), _p(b, -bhw, 0.012), mud, mud2, mud2, mud)
	su_mi = MeshInstance3D.new()
	su_mi.mesh = st.commit()
	su_mi.material_override = Modeller.mat(false)
	o.add_child(su_mi)


func _kopru_guncelle() -> void:
	if B.is_empty():
		return
	var sv: int = MODEL[mini(asama(), ASAMA)]
	if sv != goster_as:
		goster_as = sv
		if kopru_mi == null:
			kopru_mi = MeshInstance3D.new()
			kopru_mi.position = Vector3(float(B.x), 0, float(B.z))
			kopru_mi.rotation.y = float(B.yaw)
			o.add_child(kopru_mi)
			var uc := MeshInstance3D.new()   # iki kıyıdaki değişmeyen bölüm
			uc.mesh = Modeller.mesh("kopru_uc")
			uc.transform = kopru_mi.transform
			o.add_child(uc)
			Modeller.golge_ek(uc, "kopru_uc")
		kopru_mi.mesh = Modeller.mesh("kopru_%d" % sv)   # uretim-araclari/ek_objeler.py
		var eg := kopru_mi.get_node_or_null("golge")
		if eg != null:
			eg.free()
		Modeller.golge_ek(kopru_mi, "kopru_%d" % sv)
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
	var gE: float = float(B.gap) * (1.0 - MODEL[mini(sv, ASAMA)] / 5.0)
	return ax <= float(B.bw) and az <= float(B.Lh) and (sv >= ASAMA or az >= gE)


## Kırık boşluk baştan başa kapalı, korkuluklar da geçilmez: köprüden suya düşülmez
func _bariyer() -> void:
	if B.is_empty():
		return
	for k in _bar:
		o.engel[k] = 0
	_bar.clear()
	var sv: int = MODEL[mini(asama(), ASAMA)]
	var gE: float = float(B.gap) * (1.0 - sv / 5.0)
	var y := float(B.yaw)
	var c := cos(y)
	var s := sin(y)
	var bw := float(B.bw)
	var r := float(B.Lh) + 2.0
	for j in range(floori((float(B.z) - r) * 2.0), ceili((float(B.z) + r) * 2.0)):
		for i in range(floori((float(B.x) - r) * 2.0), ceili((float(B.x) + r) * 2.0)):
			if i < 0 or j < 0 or i >= R2 or j >= R2:
				continue
			var px := (i + 0.5) / 2.0 - float(B.x)
			var pz := (j + 0.5) / 2.0 - float(B.z)
			var ax := absf(px * c - pz * s)
			var az := absf(px * s + pz * c)
			var k: int = j * R2 + i
			var bosluk: bool = sv < 5 and az <= gE + 0.35 and ax <= bw + 0.8
			var korkuluk: bool = ax > bw and ax <= bw + 0.8 and az <= float(B.Lh) and rvg[k] == 1
			if (bosluk or korkuluk) and o.engel[k] == 0:
				o.engel[k] = 1
				_bar.append(k)


## Köprü eksenindeki nokta: u > 0 karşı yaka, yan = eksene dik kayma
func nokta(u: float, yan := 0.0) -> Vector2:
	var y := float(B.yaw)
	return Vector2(float(B.x) + sin(y) * u + cos(y) * yan, float(B.z) + cos(y) * u - sin(y) * yan)


## Köprünün kapalı boşluğu ya da korkuluğu mu (mızrak üstünden geçer)
func bosta(x: float, z: float) -> bool:
	return var_mi and (floori(z * 2.0) * R2 + floori(x * 2.0)) in _bar


func bosluk() -> float:
	return float(B.gap) * (1.0 - MODEL[mini(asama(), ASAMA)] / 5.0)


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


## Nehrin güneyi (başlangıç yakası) mı; doğuda nehir kuzeye kıvrılır
func guneyde(x: float, z: float) -> bool:
	if not var_mi:
		return false
	var a: Array = sam[0]
	var m := 1e9
	for q in sam:
		var d := (float(q[0]) - x) * (float(q[0]) - x) + (float(q[1]) - z) * (float(q[1]) - z)
		if d < m:
			m = d
			a = q
	return (x - float(a[0])) * -float(a[3]) + (z - float(a[1])) * float(a[2]) < 0.0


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
	var se := clampf(1.0 - Vector2(o.px - 120.0, o.pz - 15.0).length() / 30.0, 0.0, 1.0)   # şelalenin gürültüsü
	return clampf(1.0 - m / 22.0, 0.0, 1.0) + se * se * 1.1


## Kamptakiler her sabah köprüye malzeme bırakır
func yeni_gun() -> void:
	if not var_mi or not o._bayrak.has("brgInfo") or o._bayrak.has("brg") or yapiliyor():
		return
	var L: Array = []
	for k in KAMP_PAYI:
		var n := mini(int(KAMP_PAYI[k]), ihtiyac(k) - int(bd().get(k, 0)))
		if n > 0:
			bd()[k] = int(bd().get(k, 0)) + n
			L.append("%d %s" % [n, str(ESYA.ESYA[k][0]).to_lower()])
	if not L.is_empty():
		get_tree().create_timer(4.2).timeout.connect(func() -> void: o.hud.duyur("Kamptakiler köprüye malzeme bıraktı", ", ".join(L), 4.2))


func _tick() -> void:
	# malzeme kamptan tamamlandıysa (ya da eski kayıtta zaten yetiyorsa) inşaat kendiliğinden başlar
	if var_mi and o._bayrak.has("brgInfo") and not o._bayrak.has("brg") and not yapiliyor() and calisma == 0.0 and not panel.visible and not o.get_tree().paused and hepsi_tamam():
		_insaat_basla()
	if not yapiliyor() or gunsaat() - float(o._bayrak.brgB) < 1.0:
		return
	var s := asama() + 1
	o._bayrak["brgS"] = s
	o._bayrak.erase("brgB")
	o._bayrak["brgD"] = {}
	var son := s >= ASAMA
	if son:
		o._bayrak["brg"] = 1
		o._bayrak["rmzV"] = 1   # Talha köprünün başında bekler, vedalaşıp kampa döner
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
	panel = UI.tahta_panel()
	panel.visible = false
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -180
	panel.offset_right = 180
	Oturum.panel_sigdir(panel, -280, 270)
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
	var bas := UI.etiket("Köprü inşaatı · %d/%d" % [mini(ASAMA, st + 1), ASAMA], 21, UI.AH_YAZI, 900)
	bas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icerik.add_child(bas)
	var ds := UI.etiket("Köprü %d bölümde yapılır. Malzeme tamamlanınca inşaat başlar: o bölümün nöbetini tutarsan hemen, tutmazsan 1 oyun gününde biter. Bırakılan malzeme geri alınmaz. Toplam %%%d" % [ASAMA, yuzde], 12, Color("#e6d2ae"), 600)
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	icerik.add_child(ds)
	if yapiliyor():
		var el := clampf(gunsaat() - float(o._bayrak.brgB), 0.0, 1.0)
		icerik.add_child(UI.etiket("%d. bölüm inşa ediliyor…" % (st + 1), 14, Color("#f0d9a0"), 700))
		var pb := UI.cubuk(el, 1.0, 16)
		icerik.add_child(pb)
		var sa := maxi(1, ceili((1.0 - el) * 24.0))
		var t := UI.etiket("Yaklaşık %d oyun saati kaldı. Köprü nöbetini tutarsan hemen biter." % sa, 12, Color("#e6d2ae"), 600)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		icerik.add_child(t)
	else:
		for k in GBLOK:
			var n := ihtiyac(k)
			var g := mini(n, int(bd().get(k, 0)))
			var has := int(o.envanter.get(k, 0))
			var left := n - g
			var kt := UI.esya_satiri(ESYA.ikon(k), "%s  %d / %d  ·  çantada %d" % [ESYA.ESYA[k][0], g, n, has], 13)
			icerik.add_child(kt[0])
			var ic: HBoxContainer = kt[1]
			var yz: Control = ic.get_child(1)
			ic.remove_child(yz)
			var dk := VBoxContainer.new()
			dk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			dk.add_theme_constant_override("separation", 5)
			dk.add_child(yz)
			dk.add_child(UI.cubuk(float(g), float(n), 10))
			ic.add_child(dk)
			var bt := HBoxContainer.new()
			bt.add_theme_constant_override("separation", 6)
			var kk: String = k
			for e in [["+1", 1], ["+10", 10], ["Hepsini bırak", -1]]:
				var b := UI.kucuk(e[0], 34, 12, int(e[1]) < 0)
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				b.disabled = left <= 0 or has <= 0 or calisma > 0.0
				var a: int = e[1]
				b.pressed.connect(func() -> void: _birak(kk, a))
				bt.add_child(b)
			dk.add_child(bt)
		if calisma > 0.0:
			icerik.add_child(UI.etiket("Malzeme tamam, inşaat başlıyor…", 13, Color("#f0d9a0"), 700))
	var kp := UI.tahta_dugme("Kapat")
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
	o.hud.duyur("%d. bölümün inşaatı başladı" % (asama() + 1), "Usta Talha çakmaya başladı. Köprünün başından ayrılma.", 4.2)
	o.kaydet()


# ------------------------------------------------------------ Usta Talha
func remzi_konus(n: Dictionary, dlg: Node, son: Callable) -> void:
	var ad: String = n.ad
	if int(o._bayrak.get("rmzV", 0)) == 1:
		o.kg_yon.veda(dlg, son)
		return
	if o._bayrak.has("brg"):
		dlg.soyle(ad, "Köprü sapasağlam. İyi iş çıkardık evladım.", [], son)
		return
	var bilgi := func() -> void: _remzi_bilgi(ad, dlg, son)
	if o.kg_yon.remzi(ad, dlg, son, bilgi):
		return
	if not o._bayrak.has("brgInfo"):
		bilgi.call()
		return
	_remzi_durum(ad, dlg, son)


func _remzi_bilgi(ad: String, dlg: Node, son: Callable) -> void:
	var ln := [
		"Üç bölümde bitiririz. Her birine 14 kalas, 8 kontrplak, 8 çivi, 14 taş, 3 çelik. Ne bulursan köprünün başına bırak, kamptakiler de her sabah bir şeyler getirir.",
		"Kalas odundan, kontrplak kalasla kumaştan, çelik demirden çıkar; tezgâhta yaparsın. Kumaş biterse Ali odunla takas ediyor.",
		"Çekicin sesi uzağa gider, her bölümde kalabalık gelirler. Sen onları hallet, ben o günün bölümünü bitireyim.",
	]
	var s: Array = []
	for t in ln:
		s.append([ad, t])
	dlg.dizi(s, func() -> void:
		o._bayrak["brgInfo"] = 1
		o.hud.duyur("Köprü: 3 bölüm", "Her bölüm: 14 kalas · 8 kontrplak · 8 çivi · 14 taş · 3 çelik. Köprü başından bırak.", 6.0)
		son.call())


func _remzi_durum(ad: String, dlg: Node, son: Callable) -> void:
	var st := asama()
	if yapiliyor():
		dlg.soyle(ad, "%d. bölüm yapılıyor, kalaslar oturmadan üstüne basılmaz. Sen köprünün ağzını tut, ben çakayım." % (st + 1), [], son)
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
