extends Node
## Yağmur, uykusuzluk (web: WX, P.wet, P.cold, P.slp) ve beceri seviyeleri (skLv / skUse).

const SKN := {"odun": "Ağaç kesme", "maden": "Madencilik", "balik": "Balıkçılık", "dovus": "Dövüş", "yemek": "Yemek pişirme"}
const SKD := {"odun": "3. seviye: her vuruşta +1 odun.", "maden": "3. seviye: her vuruşta +1 taş/demir.", "balik": "2. seviye: bazen çift balık.", "dovus": "Her seviye: +4 en fazla can.", "yemek": "2. seviye: pişirirken bazen +1 balık."}
const SKT := [3, 10, 25, 50, 90]

var o: Node3D
var yagmur := false
var t := 140.0 + randf() * 120.0
var yagis := 0.0          # 0..1, yumuşak geçişli yağış (ışık ve sis buna göre)
var zemin_islak := 0.0    # yerdeki ıslaklık; yağmur bitince yavaş kurur
var simsek := 0.0
var _sim_l: Array = []
var _gok0 := 0.0
var islak := 0.0
var usume := 0.0
var uyku := 0.0
var _ipucu_t := 0.0
var _u6 := false
var chip: Label
## Hava olayı: "firtina" (yağmurla gelir: zombiler neredeyse duymaz, yıldırım düşer) ya da "sis" (sabah: iki taraf da görmez)
var olay := ""
var olay_t := 0.0
var _yil := 6.0
var _toz_var := false
var yag: CPUParticles3D


func kur(oyun: Node3D) -> void:
	o = oyun
	var b: Dictionary = o._bayrak
	yagmur = bool(b.get("hv_y", false))
	t = float(b.get("hv_t", t))
	islak = float(b.get("hv_i", 0.0))
	yagis = 1.0 if yagmur else 0.0
	olay = str(b.get("hv_o", ""))
	olay_t = float(b.get("hv_ot", 0.0))
	zemin_islak = yagis
	usume = float(b.get("hv_u", 0.0))
	uyku = float(b.get("hv_s", 0.0))
	o.kanama = float(b.get("hv_k", 0.0))
	chip = o.hud.etiket(11, 800)
	chip.position = Vector2(66, 138)
	chip.size = Vector2(205, 40)
	chip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	chip.visible = false   # yerini HUD simgeleri aldı
	o.hud.kok.add_child(chip)
	yag = CPUParticles3D.new()
	yag.amount = 480
	yag.lifetime = 0.8
	yag.preprocess = 0.8
	yag.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	yag.emission_box_extents = Vector3(11, 0.1, 11)
	yag.direction = Vector3(0.22, -1, 0.05)
	yag.spread = 2.0
	yag.initial_velocity_min = 20.0
	yag.initial_velocity_max = 24.0
	yag.gravity = Vector3.ZERO
	var bm := BoxMesh.new()
	bm.size = Vector3(0.018, 0.5, 0.018)
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.albedo_color = Color(0.75, 0.85, 1.0, 0.55)
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.material = mt
	yag.mesh = bm
	yag.emitting = false
	o.add_child(yag)


func durum_yaz() -> void:
	var b: Dictionary = o._bayrak
	b["hv_y"] = yagmur
	b["hv_t"] = t
	b["hv_i"] = islak
	b["hv_u"] = usume
	b["hv_s"] = uyku
	b["hv_k"] = o.kanama
	b["hv_o"] = olay
	b["hv_ot"] = olay_t


# ---- beceriler ----
func sku() -> Dictionary:
	if not o._bayrak.has("sku"):
		o._bayrak["sku"] = {}
	return o._bayrak["sku"]


func sk_lv(k: String) -> int:
	var u := int(sku().get(k, 0))
	var l := 0
	for e in SKT:
		if u >= e:
			l += 1
	return l


func sk_kullan(k: String) -> void:
	var u := sku()
	var b := sk_lv(k)
	u[k] = int(u.get(k, 0)) + 1
	var a := sk_lv(k)
	if a > b:
		Ses.cal("level", 0.9)
		o.hud.duyur("%s %d. seviye" % [SKN[k], a], SKD.get(k, ""), 2.4)


# ---- hava ----
func _sicak_mi() -> bool:
	if o.ic or Oturum.kapali(o.bolge):
		return false
	for a in o.atesler():
		if Vector2(a[0] - o.px, a[1] - o.pz).length() < 5.5:
			return true
	return false


func kare(dt: float) -> void:
	var ic: bool = o.ic or Oturum.kapali(o.bolge)
	if o.bolge == "kurtbeli":   # burada yağmur yağmaz: sürü bölümünün ipucu yağmur
		yagmur = false
		t = 60.0
	t -= dt
	if t <= 0.0:
		yagmur = not yagmur
		t = (60.0 + randf() * 80.0) if yagmur else (180.0 + randf() * 220.0)
		if yagmur and _olur() and olay == "" and o.gun >= 3 and randf() < 0.35:
			olay_baslat("firtina")
		elif yagmur and not ic:
			o.hud.duyur("Yağmur başladı", "Zombiler seni daha zor duyar.", 2.4)
	_olay_kare(dt, ic)
	yag.emitting = yagmur and not ic
	yagis = move_toward(yagis, 1.0 if yagmur else 0.0, dt / 7.0)
	zemin_islak = move_toward(zemin_islak, 1.0 if yagmur else 0.0, dt / (14.0 if yagmur else 70.0))
	# şimşek: gök gürültüsünden hemen önce iki kısa çakış
	if yagmur and Ses.gok_t > _gok0 + 5.0:
		_sim_l = [0.0, 0.14]
		o.get_tree().create_timer(0.75).timeout.connect(func() -> void:
			Ses.cal("gok", 0.8)
			Oturum.titre(110, 0.3))
	_gok0 = Ses.gok_t
	simsek = maxf(0.0, simsek - dt * 7.0)
	for i in range(_sim_l.size() - 1, -1, -1):
		_sim_l[i] -= dt
		if _sim_l[i] <= 0.0:
			simsek = 1.0 if i == 1 else 0.6
			_sim_l.remove_at(i)
	yag.global_position = Vector3(o.px, 9.0, o.pz + 2.0)
	uyku = minf(100.0, uyku + dt / 24.0)
	var cap := 60.0 if uyku > 85.0 else (80.0 if uyku > 60.0 else 100.0)
	if o.enerji > cap:
		o.enerji = cap
	if uyku > 60.0 and not _u6:
		_u6 = true
		o.ipucu("Uykusuzsun. Enerji barın artık tam dolmaz. Bir yatakta uyu.")
	if uyku < 30.0:
		_u6 = false
	var s: Array = []
	if o.kanama > 0.0:
		s.append("KANIYOR")
	if yagmur and not ic:
		s.append("YAĞMUR")
	if uyku > 60.0:
		s.append("UYKUSUZ")
	if o.zehir > 0.0:
		s.insert(0, "ZEHİRLİ")
	chip.text = " · ".join(s)
	o.hud.durumlar(s)
	durum_yaz()


## Kendi havası olan ya da havasız bölgelerde olay olmaz
func _olur() -> bool:
	return not Oturum.kapali(o.bolge) and not o.bolge in ["inis", "ogretici", "kurtbeli", "tesis", "sarikaya", "karanlik_koru", "sisli_koru"] and (o.final_yon == null or not o.final_yon.aktif())


func olay_baslat(k: String) -> bool:
	if not _olur():
		return false
	olay = k
	_yil = 5.0
	if k == "firtina":
		olay_t = randf_range(75.0, 115.0)
		yagmur = true
		t = maxf(t, olay_t + 12.0)
	else:
		olay_t = randf_range(95.0, 130.0)
	if not o.ic:
		if k == "firtina":
			Ses.cal("gok", 1.0)
			o.hud.duyur("Fırtına geliyor", "Zombiler seni duymaz, silah sesi de gitmez. Yıldırıma dikkat.", 3.6)
		else:
			o.hud.duyur("Sis çöktü", "Zombiler seni zor görür. Sen de onları. Yavaş yürü.", 3.6)
	return true


## Yeni günün sabahı sisli olabilir
func sabah() -> void:
	if olay == "" and not yagmur and o.gun >= 3 and randf() < 0.24:
		olay_baslat("sis")


func _olay_kare(dt: float, ic: bool) -> void:
	if not _olur():
		if _toz_var:
			_toz_var = false
		olay = ""
		return
	if olay != "":
		olay_t -= dt
		if olay_t <= 0.0:
			if olay == "sis" and not ic:
				o.ipucu("Sis dağılıyor.")
			olay = ""
	if olay != "" or _toz_var:
		_toz_var = true
		if olay != "":
			o.toz_renk = Vector3(0.30, 0.35, 0.40) if olay == "firtina" else Vector3(0.62, 0.67, 0.69)
		o.toz = move_toward(o.toz, 0.0 if ic or olay == "" else (0.5 if olay == "firtina" else 0.78), dt * 0.22)
		if o.toz <= 0.0 and olay == "":
			_toz_var = false
	var fr: bool = olay == "firtina"
	yag.direction = Vector3(0.75 if fr else 0.22, -1, 0.05)
	yag.speed_scale = 1.35 if fr else 1.0
	if not fr:
		return
	Ses.o_hedef["ruzgar"] = maxf(float(Ses.o_hedef.get("ruzgar", 0.0)), 0.0 if ic else 0.85)
	for y in o.insa_yon.yapilar:
		if y.k == "collector":
			y.kul = minf(6.0, float(y.kul) + dt / 18.0)
	if ic or o.kilit:
		return
	_yil -= dt
	if _yil <= 0.0:
		_yil = randf_range(9.0, 16.0)
		yildirim()


## Yıldırım: yakındaki bir zombinin tepesine, yoksa boş bir yere düşer; ses geç gelir
func yildirim() -> void:
	var p := Vector2.INF
	var L: Array = o.zombi_yon.liste.filter(func(q): return not q.has("insan") and not q.has("boss") and Vector2(q.x - o.px, q.z - o.pz).length() > 5.0 and Vector2(q.x - o.px, q.z - o.pz).length() < 17.0)
	if not L.is_empty() and randf() < 0.6:
		var z: Dictionary = L.pick_random()
		p = Vector2(z.x, z.z)
	else:
		p = Vector2(o.px, o.pz) + Vector2.from_angle(randf() * TAU) * randf_range(8.0, 15.0)
	simsek = 1.0
	_sim_l = [0.12]
	Ses.cal("yildirim", 1.0)
	Oturum.titre(90, 0.5)
	o.sarsinti = maxf(o.sarsinti, 0.18)
	var n := MeshInstance3D.new()
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector3(p.x, 0.0, p.y)
	for i in 9:
		var b := Vector3(p.x + randf_range(-0.7, 0.7) * (i + 1) * 0.35, (i + 1) * 1.5, p.y - (i + 1) * 0.35)
		var w := Vector3(0.09, 0, 0)
		for v in [a - w, b - w, b + w, a - w, b + w, a + w]:
			im.surface_add_vertex(v)
		a = b
	im.surface_end()
	n.mesh = im
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.86, 0.93, 1.0)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	n.material_override = m
	o.add_child(n)
	var tw := create_tween()
	tw.tween_property(m, "albedo_color:a", 0.0, 0.34)
	tw.tween_callback(n.queue_free)
	var EF := preload("res://kodlar/efekt.gd")
	EF.patla(o, p.x, p.y, Color(0.9, 0.95, 1.0), 14, 0.2, 3.4, 0.09)
	EF.patla(o, p.x, p.y, Color(0.25, 0.22, 0.2, 0.7), 10, 0.3, 1.2, 0.18, 1.2, -0.6)
	for q in o.zombi_yon.liste.duplicate():
		if not q.has("insan") and not q.has("boss") and Vector2(q.x - p.x, q.z - p.y).length() < 2.2:
			o.zombi_yon.hasar_ver(q, 40.0, true)
	if Vector2(o.px, o.pz).distance_to(p) < 1.6:
		o.hasar_al(12.0)


## Yatakta uyuyunca (web: uyku)
func uyudu(gece: bool) -> void:
	uyku = 0.0
	_u6 = false


# ---- giyim / zırh (web: P.g, GEARN, armorVal) ----
func gear() -> Dictionary:
	if not o._bayrak.has("g"):
		o._bayrak["g"] = {}
	return o._bayrak["g"]


func glv(k: String) -> int:
	var g: Dictionary = gear()
	return int(g[k].l) if g.has(k) else 0


func gear_giy(k: String, l: int) -> bool:
	var g: Dictionary = gear()
	var ESYA := preload("res://kodlar/esya.gd")
	if k == "canta":
		if ESYA.CRK[glv(k)] >= ESYA.CRK[l]:
			return false
	elif glv(k) >= l:
		return false
	g[k] = {"l": l, "d": float(ESYA.GEARD[maxi(0, l - 1)]) if k != "canta" else 0.0}
	return true


func armor() -> int:
	var ESYA := preload("res://kodlar/esya.gd")
	var a := 0
	for k in ESYA.GEARS:
		var l := glv(k)
		if l > 0:
			a += int(ESYA.GEARA[k][l - 1])
	return a


## Hasar azaltır, parçaları aşındırır; yeni hasarı döndürür
func hasar_azalt(d: float) -> float:
	var ESYA := preload("res://kodlar/esya.gd")
	var av := armor()
	if av <= 0:
		return d
	d = maxf(1.0, ceilf(d * (1.0 - minf(0.8, float(av) / 45.0))))
	var g: Dictionary = gear()
	for k in ESYA.GEARS:
		if g.has(k):
			g[k].d = float(g[k].d) - 1.0
			if float(g[k].d) <= 0.0:
				o.ipucu("%s yırtıldı." % ESYA.GEARN[k][int(g[k].l) - 1])
				g.erase(k)
	return d


func canta_bonus() -> int:
	var ESYA := preload("res://kodlar/esya.gd")
	return int(ESYA.BPB[mini(4, glv("canta"))])
