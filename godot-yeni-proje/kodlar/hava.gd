extends Node
## Yağmur, ıslaklık, üşüme, uykusuzluk (web: WX, P.wet, P.cold, P.slp) ve beceri seviyeleri (skLv / skUse).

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
var yag: CPUParticles3D


func kur(oyun: Node3D) -> void:
	o = oyun
	var b: Dictionary = o._bayrak
	yagmur = bool(b.get("hv_y", false))
	t = float(b.get("hv_t", t))
	islak = float(b.get("hv_i", 0.0))
	yagis = 1.0 if yagmur else 0.0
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
	if o.ic or o.bolge.begins_with("hapis_"):
		return false
	for a in o.atesler():
		if Vector2(a[0] - o.px, a[1] - o.pz).length() < 5.5:
			return true
	return false


func kare(dt: float) -> void:
	var ic: bool = o.ic or o.bolge.begins_with("hapis_")
	if o.bolge == "kurtbeli":   # burada yağmur yağmaz: sürü bölümünün ipucu yağmur
		yagmur = false
		t = 60.0
	t -= dt
	if t <= 0.0:
		yagmur = not yagmur
		t = (60.0 + randf() * 80.0) if yagmur else (180.0 + randf() * 220.0)
		if yagmur and not ic:
			o.hud.duyur("Yağmur başladı", "Dışarıda üşürsün. Ateşin yanına git.", 2.4)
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
	var gece: float = o._gece()
	var oran: float = 0.0 if (ic or o.bolge == "inis") else ((0.7 if gece > 0.5 else 0.0) + (1.2 if yagmur else 0.0))
	var sicak := _sicak_mi()
	islak = clampf(islak + (5.0 if (yagmur and not ic) else (-6.0 if sicak else (-3.0 if ic else -1.2))) * dt, 0.0, 100.0)
	uyku = minf(100.0, uyku + dt / 15.0)
	var cap := 60.0 if uyku > 85.0 else (80.0 if uyku > 60.0 else 100.0)
	if o.enerji > cap:
		o.enerji = cap
	if uyku > 60.0 and not _u6:
		_u6 = true
		o.ipucu("Uykusuzsun. Enerji barın artık tam dolmaz. Bir yatakta uyu.")
	if uyku < 30.0:
		_u6 = false
	var dc: float = (-4.0 if sicak else (-2.5 if ic else (oran if oran > 0.0 else -1.5)))
	dc *= 1.6 if (islak > 40.0 and oran > 0.0) else 1.0
	if oran > 0.0 and Oturum.meslek_id() == "itf" and o.jlv() >= 2:
		dc *= 0.6
	if Oturum.gercekci() and dc > 0.0:
		dc *= 1.5
	usume = clampf(usume + dc * dt, 0.0, 100.0)
	_ipucu_t -= dt
	if usume > 70.0 and _ipucu_t <= 0.0:
		o.ipucu("Üşüyorsun! Ateşin yanına git ya da içeri gir.")
		_ipucu_t = 25.0
	if usume >= 100.0:
		o.can = maxf(1.0, o.can - dt * 0.9)
	var s: Array = []
	if o.kanama > 0.0:
		s.append("KANIYOR")
	if usume >= 100.0:
		s.append("DONUYOR")
	elif usume > 50.0:
		s.append("SOĞUK")
	if yagmur and not ic:
		s.append("YAĞMUR")
	if islak > 40.0:
		s.append("ISLAK")
	if uyku > 60.0:
		s.append("UYKUSUZ")
	if o.zehir > 0.0:
		s.insert(0, "ZEHİRLİ")
	chip.text = " · ".join(s)
	o.hud.durumlar(s)
	durum_yaz()


## Yatakta uyuyunca (web: uyku)
func uyudu(gece: bool) -> void:
	uyku = 0.0
	_u6 = false
	usume = minf(100.0, usume + (12.0 if not gece else 12.0))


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
