extends Node3D
## Bölüm sonu boss'ları: bölümün işi bitince kamyonetin yolunu kesen tek, büyük zombi. Her biri başka yöntemle yenilir.
## _bayrak.bs_<bölge>: yenildi · bsD_<bölge>: kaç kez ölündü (her ölümde canı azalır) · bsN: yenilen sayısı (en yüksek can +8)
## Yapay zekâ burada; zombi.gd yalnız kaydı tutar (q.boss). Modeller: uretim-araclari/boss_model.py
const GLB := "res://varliklar/boss.glb"
const EFEKT := preload("res://kodlar/efekt.gd")
## bölge: [tür, ad, alt yazı, kılık, alet, boy, can, hız]
const LISTE := {
	"sessiz_vadi": ["kasap", "KASAP", "Dümdüz koşar. Ağaca, kayaya, duvara çarpsın.", "kasap", "bsSatir", 1.62, 34.0, 1.15],
	"korkuteli": ["bekci", "GECE BEKÇİSİ", "Işığa dayanamaz, durup bakar. Projektörleri yak.", "polis", "bsFener", 1.55, 60.0, 1.4],
	"panematikos": ["hekim", "BAŞHEKİM", "Serumlar onu iyileştiriyor. Önce askıları devir.", "doktor", "", 1.5, 40.0, 0.95],
	"fabrika": ["kaynak", "KAYNAKÇI", "Saç kaplı. Buhar vanasının yanına çek, vanayı aç.", "kaynakci", "bsHamlac", 1.68, 46.0, 1.05],
}
const SOZ := {
	"kasap": ["Motorun sesine geldi.", "Önlüğünde hâlâ dükkânın adı var."], "bekci": ["Düdüğü hâlâ boynunda.", "Her gece bu sokağı dolaşırdı."],
	"hekim": ["Hastalarını hiç bırakmamış.", "Koluna kendi serumunu takmış."], "kaynak": ["Kendini kaynatmış. Saç, derisine yapışık.", "Vardiyası hiç bitmemiş."]}
var o: Node3D
var q = null              # zombi.gd kaydı
var L: Array = []         # LISTE satırı
var m := Vector2.ZERO     # dövüş yeri
var st := "yuru"
var t := 0.0
var bek := 2.0
var yon := Vector2.ZERO
var esya: Array = []      # [{x, z, n, l, t, var}]
var zirh: Array = []
var _bk := 0.0
var _bar: Control
var _cl: CanvasLayer
var _can := 1.0
var _ipler: MeshInstance3D
var _iz: MeshInstance3D
var _pus := 0.0
var _yaz_t := 0.0
var _adim := 0.0
var _dnm := false        # admin denemesi: kayda geçmez


func kur(oyun: Node3D) -> void:
	o = oyun


func aktif() -> bool:
	return q != null


## Kamyonet: boss ayaktayken binilmez
func engelli() -> bool:
	if Oturum.nobet:
		o.ipucu("Nöbet bitmeden buradan gidilmez.")
		return true
	if q == null:
		return false
	o.ipucu("%s yolu kesti. Önce ondan kurtul." % preload("res://kodlar/ui.gd").ad_duz(str(L[1])))
	return true


func _hazir_mi() -> bool:
	if not LISTE.has(o.bolge) or o._bayrak.has("bs_" + o.bolge) or o.arac_yon == null or not o.arac_yon.var_mi or not o.arac_yon.calisiyor() or o.ic or o.olu or o.kilit:
		return false
	if o.bolge == "sessiz_vadi" and not o._bayrak.has("rec1"):
		return false
	var g := str(o.ana_gorev().get("t", ""))
	return g.ends_with("bölgesine git") or g.ends_with(" tamam")


func kare(dt: float) -> void:
	if q == null:
		_bk -= dt
		if _bk <= 0.0:
			_bk = 0.6
			if _hazir_mi() and Vector2(o.arac_yon.x - o.px, o.arac_yon.z - o.pz).length() < 15.0:
				baslat()
		return
	_esya_kare(dt)
	_can = move_toward(_can, clampf(float(q.hp) / float(q.max), 0.0, 1.0), dt * 0.6)
	_yaz_t = maxf(0.0, _yaz_t - dt)
	_bar.queue_redraw()
	if Vector2(q.x - o.px, q.z - o.pz).length() > 46.0:      # bırakıp gitti: yerine döner
		_bitir(false)
		_bk = 4.0


# ------------------------------------------------------------ başlangıç
func _bos(p: Vector2, r := 0.45) -> bool:
	return o.bos_mu(p.x, p.y, r) and not o.suda_mi(p.x, p.y) and p.x > 3.0 and p.y > 3.0 and p.x < o.R2 * 0.5 - 3.0 and p.y < o.R2 * 0.5 - 3.0


## Oyuncudan yürünerek varılan noktalar: [nokta, adım]
func _alan() -> Array:
	var zy: Node = o.zombi_yon
	var s := Vector2i(floori(o.px * 2.0), floori(o.pz * 2.0))
	var uz := {s: 0}
	var sira: Array = [s]
	var r: Array = []
	var i := 0
	while i < sira.size() and sira.size() < 5000:
		var c: Vector2i = sira[i]
		i += 1
		if uz[c] > 30:
			break
		r.append([Vector2((c.x + 0.5) / 2.0, (c.y + 0.5) / 2.0), uz[c]])
		for k in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var h: Vector2i = c + k
			if not uz.has(h) and zy._bos((h.x + 0.5) / 2.0, (h.y + 0.5) / 2.0):
				uz[h] = uz[c] + 1
				sira.append(h)
	return r


## b: admin denemesinde hangi boss (boşsa bölgenin kendi boss'u)
func baslat(b := "") -> bool:
	_dnm = b != ""
	b = o.bolge if b == "" else b
	if q != null or not LISTE.has(b):
		return false
	L = LISTE[b]
	Modeller.glb_ekle(GLB)
	var A := _alan()
	var yer := Vector2.INF
	A.shuffle()
	for e in A:
		if e[1] >= 14 and e[1] <= 26 and (e[0] as Vector2).distance_to(Vector2(o.px, o.pz)) > 6.0 and _bos(e[0], 0.8):
			yer = e[0]
			break
	if yer == Vector2.INF:
		return false
	m = (yer + Vector2(o.px, o.pz)) * 0.5
	for z in o.zombi_yon.liste.duplicate():      # meydan boşalsın
		if not z.has("insan") and Vector2(z.x - m.x, z.z - m.y).length() < 16.0:
			z.node.queue_free()
			z.golge.queue_free()
			o.zombi_yon.liste.erase(z)
	var olum := int(o._bayrak.get("bsD_" + o.bolge, 0))
	var can: float = (float(L[6]) + o.lvl * 1.6) * pow(0.75, mini(olum, 4)) * (1.25 if Oturum.gercekci() else 1.0) * (1.35 if o._bayrak.has("tur") else 1.0)
	o.zombi_yon.kilik_ver = L[3]
	q = o.zombi_yon.yarat(yer.x, yer.y, 5.0, "m", "", "normal")
	o.zombi_yon.kilik_ver = ""
	q.hp = can
	q.max = can
	q.tur = "kiran"
	q["boss"] = 1
	q["kal"] = 1
	q.ch = true
	q.node.olcek = L[5]
	q.node.elinde = true
	q.node.tool_id = L[4]
	q.golge.scale = Vector3.ONE * 1.6
	_can = 1.0
	st = "yuru"
	bek = 3.0
	t = 0.0
	esya = []
	zirh = []
	match L[0]:
		"bekci": _esyalar(A, "bsLamba", "IŞIĞI YAK", _lamba)
		"hekim": _esyalar(A, "bsSerum", "ASKIYI DEVİR", _serum)
		"kaynak":
			_esyalar(A, "bsVana", "VANAYI AÇ", _vana)
			for i in 3:
				var z := MeshInstance3D.new()
				z.mesh = Modeller.mesh("bsZirh%d" % i, false, Color.WHITE, 0.0)
				q.node.add_child(z)
				zirh.append(z)
	_iz = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(1, 1)
	_iz.mesh = pm
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.albedo_color = Color(0.85, 0.16, 0.1, 0.32)
	_iz.material_override = mt
	_iz.visible = false
	o.add_child(_iz)
	_bar_kur()
	_giris()
	return true


func _giris() -> void:
	o.kilit = true
	o.kam_hedef = Vector2(q.x, q.z)
	Ses.cal("urperti", 1.0)
	Ses.zombi_ses("n", 1.0, 0.45)
	o.sarsinti = maxf(o.sarsinti, 0.2)
	o.hud.duyur(str(L[1]), str(SOZ[L[0]][0]), 3.0)
	await get_tree().create_timer(2.4, false).timeout
	o.kam_hedef = Vector2.INF
	o.kilit = false
	if q != null:
		o.ipucu(str(L[2]))
		Ses.zombi_ses("n", 1.0, 0.5)


## Dövüş yerine üç eşya: birbirinden uzak, yürünerek varılan yerler
func _esyalar(A: Array, model: String, yazi: String, f: Callable) -> void:
	var sec: Array = []
	for enaz in [5.0, 3.4, 2.4]:
		for e in A:
			var p: Vector2 = e[0]
			var u := p.distance_to(m)
			if sec.size() >= 3:
				break
			if u < 3.0 or u > 9.5 or p.distance_to(Vector2(q.x, q.z)) < 2.5 or not _bos(p, 0.75) or sec.any(func(v): return v.distance_to(p) < enaz) or (o.arac_yon != null and o.arac_yon.var_mi and Vector2(o.arac_yon.x, o.arac_yon.z).distance_to(p) < 3.2):
				continue
			sec.append(p)
	for i in sec.size():
		var p: Vector2 = sec[i]
		var n: MeshInstance3D = o._tek(model, Transform3D(Basis(Vector3.UP, atan2(m.x - p.x, m.y - p.y)), Vector3(p.x, 0, p.y)), Color.WHITE, 0.0, true)
		Modeller.golge_ek(n, model)
		o.bitki_temizle(p.x, p.y, 0.0, 0.6, 0.6)
		var e := {"id": "bs%d" % i, "x": p.x, "z": p.y, "n": n, "t": 0.0, "bk": 0.0, "var": true, "yon": (m - p).normalized()}
		esya.append(e)
		o.ix_liste.append({"id": e.id, "x": p.x, "z": p.y, "r": 1.7, "lab": func() -> String: return yazi if e.var and e.bk <= 0.0 and q != null else "", "fn": f.bind(e)})


func _bitir(yenildi: bool) -> void:
	for e in esya:
		for x in o.ix_liste.duplicate():
			if x.id == e.id:
				o.ix_liste.erase(x)
		if is_instance_valid(e.n):
			if yenildi:
				var tw := create_tween()
				tw.tween_interval(6.0)
				tw.tween_property(e.n, "position:y", -2.6, 1.6)
				tw.tween_callback(e.n.queue_free)
			else:
				e.n.queue_free()
		if e.has("l") and is_instance_valid(e.l):
			e.l.queue_free()
	esya = []
	for n in [_ipler, _iz, _cl]:
		if is_instance_valid(n):
			n.queue_free()
	_ipler = null
	if not yenildi and q != null and o.zombi_yon.liste.has(q):
		q.node.queue_free()
		q.golge.queue_free()
		o.zombi_yon.liste.erase(q)
	q = null


## Oyuncu öldü (oyun.gd _ol)
func oyuncu_oldu() -> void:
	if q != null and not _dnm:
		o._bayrak["bsD_" + o.bolge] = int(o._bayrak.get("bsD_" + o.bolge, 0)) + 1


## zombi.gd _oldur
func oldu(z: Dictionary) -> void:
	if q == null or z.no != q.no:
		return
	var b: String = o.bolge
	var ad_ := preload("res://kodlar/ui.gd").ad_duz(str(L[1]))
	var tur: String = L[0]
	_bitir(true)
	if not _dnm:
		o._bayrak["bs_" + b] = 1
		o._bayrak["bsN"] = int(o._bayrak.get("bsN", 0)) + 1
	o.can = minf(o.can_max(), o.can + 40.0)
	o.xp_ekle(80)
	o.sarsinti = maxf(o.sarsinti, 0.35)
	Ses.cal("gorevTamam", 1.0)
	Oturum.titre(120, 0.8)
	var od: Dictionary = {"kasap": {"demir": 8, "civi": 20, "etKuru": 4}, "bekci": {"pil": 5, "fisek": 2, "mermi": 6}, "hekim": {"ilkYardim": 2, "bandaj": 6, "uykuIlaci": 1}, "kaynak": {"demir": 14, "kontrplak": 4, "bakir": 3}}[tur]
	var i := 0
	for k in od:
		if o.ESYALAR.has(k):
			var a := i * TAU / od.size()
			o.yere_birak(k, od[k], z.x + cos(a) * 0.8, z.z + sin(a) * 0.8, 900.0)
			i += 1
	o.hud.duyur("%s düştü" % ad_, "Yol açık. En yüksek canın +8 arttı.", 4.0)
	o.dg_goster()
	o.kaydet.call_deferred()


# ------------------------------------------------------------ hasar
## Boss'a inen hasarın çarpanı
func carpan(_z: Dictionary) -> float:
	var c := 1.0
	match L[0]:
		"kasap": c = 1.6 if st == "sersem" else 0.22
		"bekci": c = 1.6 if st == "dalgin" else 0.22
		"kaynak": c = 1.0 if zirh.is_empty() else (0.6 if st == "sersem" else 0.12)
	if L[0] == "bekci" and st == "duduk":
		st = "sersem"
		t = 1.4
		o.hud.yukselen(q.x, q.z, "DÜDÜĞÜ KESİLDİ", Color("#9ad05a"), 2.9)
	if c < 0.5 and _yaz_t <= 0.0:
		_yaz_t = 1.6
		o.hud.yukselen(q.x, q.z, "ETKİSİZ", Color("#c9bfa6"), 3.1)
		Ses.cal("bmetal", 0.5)
	return c


func _vurdu(h: float, savur := 0.0) -> void:
	if o.olu or Oturum.gorunmez:
		return
	o.hasar_al(h * (1.3 if Oturum.gercekci() else 1.0))
	var y := (Vector2(o.px - q.x, o.pz - q.z)).normalized()
	for i in roundi(savur * 5.0):
		o.hareket(y.x * 0.2, y.y * 0.2)


# ------------------------------------------------------------ yapay zekâ
func _dur(s: String, sn: float) -> void:
	st = s
	t = sn


func _yuru(dt: float, h: Vector2, hiz: float) -> bool:
	var y := h - Vector2(q.x, q.z)
	var u := y.length()
	if u < 0.05:
		q.mv = 0.0
		return true
	y /= u
	var zy = o.zombi_yon
	var s := minf(u, hiz * dt)
	var gitti := false
	for a in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6]:
		var v := y.rotated(a * float(q.turn))
		if zy._bos(q.x + v.x * 0.45, q.z + v.y * 0.45) and zy._git(q, v.x * s, v.y * s):
			q.fx = lerpf(q.fx, v.x, minf(1.0, dt * 8.0))
			q.fz = lerpf(q.fz, v.y, minf(1.0, dt * 8.0))
			gitti = true
			break
	q.walk += dt * 5.2 * hiz / 1.2
	q.mv = 0.75 if hiz < 2.0 else 1.0
	_adim -= dt * hiz
	if _adim <= 0.0:
		_adim = 1.0
		Ses.cal("dusme", 0.3, 0.6)
		o.sarsinti = maxf(o.sarsinti, 0.03)
	return gitti


func _oyuncuya(dt: float, hiz: float) -> void:
	if Vector2(q.x - o.px, q.z - o.pz).length() < 1.15:      # içine girmesin: kaçacak yer kalsın
		_bak(dt, Vector2(o.px, o.pz))
		return
	var y: Vector2 = o.zombi_yon.yol(q.x, q.z)
	o.zombi_yon._yol_iste = true
	var p := Vector2(o.px, o.pz)
	_yuru(dt, p if y == Vector2.ZERO or p.distance_to(Vector2(q.x, q.z)) < 3.0 else Vector2(q.x, q.z) + y * 1.5, hiz)


func _bak(dt: float, h: Vector2, hiz := 6.0) -> void:
	var y := (h - Vector2(q.x, q.z)).normalized()
	q.fx = lerpf(q.fx, y.x, minf(1.0, dt * hiz))
	q.fz = lerpf(q.fz, y.y, minf(1.0, dt * hiz))


func yapay(z: Dictionary, dt: float, d: float) -> void:
	if q == null or z.no != q.no:
		return
	z.mv = 0.0
	bek -= dt
	t -= dt
	var p := Vector2(o.px, o.pz)
	var b := Vector2(z.x, z.z)
	var g := (p - b).normalized()
	var kol := 0.0
	_iz.visible = false
	if o.kilit:
		_bak(dt, p)
	else:
		match st:
			"yuru":
				if d < 1.45 and bek <= 0.0 and not Oturum.gorunmez:
					_dur("kalk", 0.74)
					Ses.zombi_ses("n", 0.95, 0.5)
				else:
					call("_" + str(L[0]), dt, d, p, b, g)
			"kalk":      # ağır vuruş: kolunu kaldırır, kaçılabilir
				kol = 1.0
				_bak(dt, p, 3.0)
				if t <= 0.0:
					_dur("in", 0.45)
					bek = maxf(bek, 1.4)
					o.sarsinti = maxf(o.sarsinti, 0.16)
					Ses.cal("dusme", 1.0, 0.7)
					EFEKT.toz(o, z.x + z.fx * 1.1, z.z + z.fz * 1.1)
					if d < 1.85 and (g.x * z.fx + g.y * z.fz) > 0.2:
						_vurdu(18.0, 1.0)
			"in":
				if t <= 0.0:
					st = "yuru"
			"nisan":      # Kasap: koşacağı yolu gösterir
				kol = 0.5 + 0.5 * sin(t * 26.0)
				if t > 0.28:
					yon = g
					_bak(dt, p, 9.0)
				var uz := 0.0
				while uz < 13.0 and o.zombi_yon._bos(b.x + yon.x * uz, b.y + yon.y * uz):
					uz += 0.4
				_iz.visible = true
				_iz.position = Vector3(b.x + yon.x * uz * 0.5, 0.04, b.y + yon.y * uz * 0.5)
				_iz.basis = Basis(Vector3.UP, atan2(yon.x, yon.y)).scaled_local(Vector3(1.1, 1.0, maxf(0.6, uz)))
				if t <= 0.0:
					_dur("kos", 1.9)
					Ses.cal("swing", 1.0, 0.6)
			"kos":
				z.fx = yon.x
				z.fz = yon.y
				z.walk += dt * 17.0
				z.mv = 1.0
				kol = 0.3
				var s := 7.6 * dt
				if not o.zombi_yon._bos(z.x + yon.x * 0.55, z.z + yon.y * 0.55) or not o.zombi_yon._git(z, yon.x * s, yon.y * s):
					_dur("sersem", 3.6)
					o.sarsinti = maxf(o.sarsinti, 0.34)
					Ses.cal("kayaKir", 1.0)
					EFEKT.patla(o, z.x + yon.x * 0.6, z.z + yon.y * 0.6, Color(0.5, 0.38, 0.26), 16, 0.8, 3.0, 0.12)
					o.hud.yukselen(z.x, z.z, "SERSEMLEDİ!", Color("#9ad05a"), 3.0)
				elif d < 1.15 and not z.has("cr"):
					z["cr"] = 1
					_vurdu(24.0, 2.0)
				if t <= 0.0:
					_dur("in", 0.9)
				if st != "kos":
					z.erase("cr")
					bek = 2.2
			"sersem":
				kol = 0.0
				if t <= 0.0:
					st = "yuru"
					bek = maxf(bek, 0.8)
			"duduk":
				kol = 0.7
				_bak(dt, p)
				if t <= 0.0:
					st = "yuru"
					Ses.cal("duduk", 1.0)
					o.hud.yukselen(z.x, z.z, "DÜÜÜT!", Color("#ff8a6a"), 3.0)
					_cagir(3)
			"dalgin":      # Bekçi ışığa dalmış
				if yon != Vector2.ZERO and b.distance_to(yon) > 1.5:
					_yuru(dt, yon, 0.9)
				else:
					_bak(dt, yon)
				if not esya.any(func(e): return e.t > 0.0 and Vector2(e.x, e.z) == yon):
					st = "yuru"
			"alev":      # Kaynakçı: önüne alev
				_bak(dt, p, 1.3)
				z["avT"] = float(z.get("avT", 0.0)) - dt
				if t < 1.5 and z.avT <= 0.0:
					z.avT = 0.13
					var u0 := randf_range(0.7, 3.0)
					EFEKT.patla(o, b.x + z.fx * u0, b.y + z.fz * u0, [Color(1.0, 0.6, 0.15), Color(1.0, 0.85, 0.4), Color(0.5, 0.75, 1.0)].pick_random(), 6, 0.9, 1.2, 0.1, 0.35, -1.0)
					Ses.cal("koruk", 0.35)
					if d < 3.2 and (g.x * z.fx + g.y * z.fz) > 0.86 and not z.has("yk"):
						z["yk"] = 0.45
						_vurdu(9.0)
				if z.has("yk"):
					z.yk = float(z.yk) - dt
					if z.yk <= 0.0:
						z.erase("yk")
				if t <= 0.0:
					st = "yuru"
					bek = 1.6
	# görünüm
	var k: Node3D = z.node
	k.visible = true
	k.position = Vector3(z.x, 0, z.z)
	k.yaw = atan2(z.fx, z.fz)
	k.walk = z.walk
	k.move = z.mv
	k.kol_yuk = move_toward(k.kol_yuk, kol, dt * 6.0)
	k.uykuda = st in ["sersem", "dalgin"]
	k.flash_ayarla(0.7 if z.hit > 0.0 else 0.0)
	k.poz()
	if st == "sersem":
		k.transform = Transform3D(Basis(Vector3(0, 0, 1), 0.10 * sin(t * 9.0)) * k.transform.basis, k.transform.origin)
	z.golge.position = Vector3(z.x, 0, z.z)


func _cagir(n: int) -> void:
	var c := 0
	for i in 60:
		if c >= n or o.zombi_yon.liste.filter(func(z): return z.has("bsC")).size() >= 6:
			break
		var a := randf() * TAU
		var r := randf_range(8.0, 12.0)
		if not _bos(m + Vector2(cos(a), sin(a)) * r):
			continue
		var z: Dictionary = o.zombi_yon.yarat(m.x + cos(a) * r, m.y + sin(a) * r, 2.0, "", "", "normal")
		z.ch = true
		z["bsC"] = 1
		c += 1


func _kasap(dt: float, d: float, _p: Vector2, _b: Vector2, _g: Vector2) -> void:
	_oyuncuya(dt, float(L[7]))
	if bek <= 0.0 and d > 2.4 and d < 10.0 and not Oturum.gorunmez:
		_dur("nisan", 1.05)
		Ses.zombi_ses("n", 1.0, 0.7)


func _bekci(dt: float, d: float, _p: Vector2, b: Vector2, _g: Vector2) -> void:
	for e in esya:
		if e.t > 0.0 and b.distance_to(Vector2(e.x, e.z)) < 6.0:
			yon = Vector2(e.x, e.z)
			st = "dalgin"
			o.hud.yukselen(q.x, q.z, "IŞIĞA DALDI", Color("#ffe08a"), 3.0)
			return
	_oyuncuya(dt, float(L[7]))
	q["dd"] = float(q.get("dd", 7.0)) - dt
	if q.dd <= 0.0 and d > 2.5:
		q.dd = 15.0
		_dur("duduk", 1.7)
		o.hud.yukselen(q.x, q.z, "DÜDÜĞE UZANIYOR", Color("#ff8a6a"), 3.0)


func _hekim(dt: float, d: float, p: Vector2, _b: Vector2, _g: Vector2) -> void:
	var n := esya.filter(func(e): return e.var).size()
	_oyuncuya(dt, float(L[7]) if n > 0 else 1.5)
	q["gz"] = float(q.get("gz", 4.0)) - dt
	if q.gz <= 0.0 and d < 11.0 and not Oturum.gorunmez:
		q.gz = 6.5 if n > 0 else 5.5
		var h := p + Vector2(o.fx, o.fz) * 0.6
		EFEKT.patla(o, q.x + q.fx * 0.8, q.z + q.fz * 0.8, Color(0.55, 0.78, 0.25), 10, 1.4, 2.4, 0.1)
		Ses.cal("sapan", 0.8)
		get_tree().create_timer(0.55, false).timeout.connect(func() -> void:
			if q != null:
				o.zombi_yon._bulut.append([h.x, h.y, 5.0, 0.0])
				Ses.cal("cizir", 0.7))


func _kaynak(dt: float, d: float, _p: Vector2, _b: Vector2, _g: Vector2) -> void:
	_oyuncuya(dt, float(L[7]) if not zirh.is_empty() else 1.8)
	if bek <= 0.0 and d < 3.0 and not Oturum.gorunmez:
		_dur("alev", 2.1)
		q["avT"] = 0.0
		Ses.zombi_ses("n", 0.9, 0.6)


# ------------------------------------------------------------ dövüş eşyaları
func _lamba(e: Dictionary) -> void:
	e.t = 6.0
	e.bk = 13.0
	Ses.cal("tik", 1.0)
	if not e.has("l"):
		e["l"] = o._tek("bsLambaL", (e.n as Node3D).transform, Color.WHITE, 0.95, true)
		var i := OmniLight3D.new()
		i.light_color = Color("#fff0c0")
		i.light_energy = 3.0
		i.omni_range = 6.5
		i.position = Vector3(0, 2.0, 1.2)
		e.l.add_child(i)
	e.l.visible = true
	if Vector2(q.x - e.x, q.z - e.z).length() > 6.0:
		o.ipucu("Işık yandı. Onu yaklaştır, altı saniyen var.")


func _serum(e: Dictionary) -> void:
	e.var = false
	Ses.cal("serumKir", 1.0)
	EFEKT.patla(o, e.x, e.z, Color(0.56, 0.78, 0.3), 14, 0.7, 2.6, 0.09)
	(e.n as MeshInstance3D).mesh = Modeller.mesh("bsSerumK", false, Color.WHITE, 0.0)
	var n := esya.filter(func(x): return x.var).size()
	o.ipucu("Bütün askılar devrildi. Artık iyileşemez, ama kızdı." if n == 0 else "%d askı kaldı." % n)


func _vana(e: Dictionary) -> void:
	e.t = 2.6
	e.bk = 9.0
	Ses.cal("buhar", 1.0)


func _esya_kare(dt: float) -> void:
	for e in esya:
		var once: float = e.t
		e.t = maxf(0.0, e.t - dt)
		e.bk = maxf(0.0, e.bk - dt)
		if L[0] == "bekci" and once > 0.0:
			if e.t <= 0.0:
				e.l.visible = false
				Ses.cal("tik", 0.7)
			elif e.t < 1.2:
				e.l.visible = fmod(e.t, 0.24) > 0.1
		if L[0] == "kaynak" and e.t > 0.0:
			_pus -= dt
			var y: Vector2 = e.yon
			if _pus <= 0.0:
				_pus = 0.05
				var u := randf_range(0.5, 3.6)
				EFEKT.patla(o, e.x + y.x * u, e.z + y.y * u, Color(0.93, 0.94, 0.95, 0.6), 4, 0.6, 1.6, 0.16, 0.6, -1.2)
			var f := Vector2(q.x - e.x, q.z - e.z)
			var on := f.dot(y)
			if not e.has("vr") and (f.length() < 2.8 or (on > 0.0 and on < 5.0 and absf(f.dot(Vector2(-y.y, y.x))) < 1.6)):
				e["vr"] = 1
				_levha()
			var f2 := Vector2(o.px - e.x, o.pz - e.z)
			if f2.dot(y) > 0.4 and f2.dot(y) < 3.8 and absf(f2.dot(Vector2(-y.y, y.x))) < 0.7 and not e.has("yo"):
				e["yo"] = 1
				_vurdu(8.0)
				o.ipucu("Buhar yakıyor! Önünde durma.")
			if e.t <= 0.0:
				e.erase("vr")
				e.erase("yo")
	if L[0] == "hekim":
		var n := 0
		for e in esya:
			if e.var:
				n += 1
		if n > 0 and not o.kilit:
			q.hp = minf(float(q.max), float(q.hp) + dt * 1.1 * n)
		_ip_ciz()


func _levha() -> void:
	if zirh.is_empty():
		_dur("sersem", 1.6)
		return
	var z: MeshInstance3D = zirh.pop_back()
	var g := z.global_transform
	q.node.remove_child(z)
	o.add_child(z)
	z.global_transform = g
	var tw := create_tween()
	tw.tween_property(z, "position", Vector3(q.x + randf_range(-1, 1), -1.0, q.z + 0.9), 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_interval(4.0)
	tw.tween_callback(z.queue_free)
	_dur("sersem", 3.0)
	bek = 3.6
	Ses.cal("levha", 1.0)
	o.sarsinti = maxf(o.sarsinti, 0.2)
	EFEKT.patla(o, q.x, q.z, Color(1.0, 0.7, 0.25), 16, 1.6, 3.2, 0.08)
	o.hud.yukselen(q.x, q.z, "LEVHA DÜŞTÜ!" if not zirh.is_empty() else "ZIRHI BİTTİ!", Color("#9ad05a"), 3.1)


## Başhekim'e giden serum hortumları
func _ip_ciz() -> void:
	if _ipler == null:
		_ipler = MeshInstance3D.new()
		_ipler.mesh = ImmediateMesh.new()
		var mt := StandardMaterial3D.new()
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mt.albedo_color = Color(0.62, 0.86, 0.34)
		_ipler.material_override = mt
		o.add_child(_ipler)
	var im: ImmediateMesh = _ipler.mesh
	im.clear_surfaces()
	var L2 := esya.filter(func(e): return e.var)
	if L2.is_empty():
		return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for e in L2:
		var a := Vector3(e.x, 1.4, e.z)
		var b := Vector3(q.x, 1.7, q.z)
		var once := a
		for i in range(1, 11):
			var u := i / 10.0
			var c := a.lerp(b, u) - Vector3(0, sin(u * PI) * 0.9, 0)
			for w in [Vector3(0, 0.035, 0), Vector3(0.035, 0, 0.035)]:
				for v in [once - w, c - w, c + w, once - w, c + w, once + w]:
					im.surface_add_vertex(v)
			once = c
	im.surface_end()


# ------------------------------------------------------------ can çubuğu
func _bar_kur() -> void:
	_cl = CanvasLayer.new()
	_cl.layer = 4
	add_child(_cl)
	_bar = Control.new()
	_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cl.add_child(_bar)
	_bar.draw.connect(_bar_ciz)


func _bar_ciz() -> void:
	if q == null or o.kilit:
		return
	var f: Font = o.hud.yazi_tipi(900)
	var g := 236.0
	var x := roundf((_bar.size.x - g) / 2.0)
	var y := 172.0 if not Oturum.yatay else 34.0
	var ad_ := tr(str(L[1]))
	var w := f.get_string_size(ad_, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	_bar.draw_string_outline(f, Vector2(x + (g - w) / 2.0, y - 6), ad_, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 6, Color("#1d120a"))
	_bar.draw_string(f, Vector2(x + (g - w) / 2.0, y - 6), ad_, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#ffd9a0"))
	_bar.draw_rect(Rect2(x - 3, y - 1, g + 6, 16), Color("#1d120a"))
	_bar.draw_rect(Rect2(x - 1, y + 1, g + 2, 12), Color("#6a4a2c"))
	_bar.draw_rect(Rect2(x + 1, y + 3, g - 2, 8), Color("#2a1810"))
	_bar.draw_rect(Rect2(x + 1, y + 3, roundf((g - 2) * _can), 8), Color("#e0b070"))
	_bar.draw_rect(Rect2(x + 1, y + 3, roundf((g - 2) * clampf(float(q.hp) / float(q.max), 0.0, 1.0)), 8), Color("#b8322a") if carpan_acik() else Color("#7d5650"))
	_bar.draw_rect(Rect2(x + 1, y + 3, roundf((g - 2) * clampf(float(q.hp) / float(q.max), 0.0, 1.0)), 2), Color(1, 1, 1, 0.22))


## Şu an hasar işliyor mu (çubuk parlak kırmızı)
func carpan_acik() -> bool:
	match L[0]:
		"kasap": return st == "sersem"
		"bekci": return st == "dalgin"
		"kaynak": return zirh.is_empty() or st == "sersem"
	return true
