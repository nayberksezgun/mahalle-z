extends Node
## Sessiz Vadi'nin büyüyen şehri: yeni yollar, meydan, çarşı, pazar, hastane, itfaiye, otogar, karantina noktası.
## Plan: uretim-araclari/vadi_harita.py -> veri/sehir.json · modeller: uretim-araclari/sehir_model.py -> varliklar/sehir.glb
## İçine girilen binalar yeni_bina.gd listesinde.
const GLB := "res://varliklar/sehir.glb"
## model -> [yarı en, arka, ön] (kökten) ya da birden çok kutu; dönük konanlar için köşeler döndürülür
const TABAN := {"sh_saat": [1.5, 1.5, 1.5], "sh_havuz": [1.85, 1.85, 1.85], "sh_cami": [4.1, 6.5, 0.0], "sh_ev1": [2.2, 3.5, 0.1], "sh_ev2": [2.5, 3.5, 0.1], "sh_apart3": [2.5, 4.0, 0.6],
	"sh_manav": [2.0, 3.5, 0.1], "sh_terzi": [2.0, 3.5, 0.1], "sh_kirtasiye": [2.5, 3.5, 0.1], "sh_itfArac": [0.95, 2.6, 2.5], "sh_otobus": [1.15, 4.0, 4.0], "sh_tezgah0": [1.2, 0.7, 0.7],
	"sh_tezgah1": [1.2, 0.7, 0.7], "sh_cadir": [1.6, 3.0, 0.1], "sh_bariyer": [1.5, 0.3, 0.3], "sh_nobet": [0.8, 1.6, 0.0], "sh_duvar": [1.0, 0.15, 0.15]}
const EK_TABAN := {"sh_cami": [4.2, -1.5, 5.4, -0.3], "sh_nobet": [1.0, -0.3, 1.4, 0.2]}
const TAS_RENK := [Color(0.50, 0.495, 0.455), Color(0.44, 0.43, 0.40), Color(0.52, 0.44, 0.37), Color(0.27, 0.275, 0.27)]

var o: Node3D
var d := {}
var bina: Array = []      # [model adı, x, z, dönüş, [düğümler], [engel hücreleri]]
var isiklar: Array = []
var _araba_h: Array = []   # arabaların kapattığı hücreler
var _t := 0.0


static func var_mi(bolge: String) -> bool:
	return bolge == "sessiz_vadi" and FileAccess.file_exists("res://veri/sehir.json") and ResourceLoader.exists(GLB)


func kur(oyun: Node3D) -> void:
	o = oyun
	if not var_mi(o.bolge):
		set_process(false)
		return
	d = JSON.parse_string(FileAccess.get_file_as_string("res://veri/sehir.json"))
	Modeller.glb_ekle(GLB)
	if not d.yol.is_empty():
		_zemin()
	for b in d.bina:
		_bina(b)
	var gr := {}
	for q in d.dokuntu:   # moloz, çöp, lastik, kâğıt: yürümeyi engellemez
		o._gruba(gr, q[0], Transform3D(Basis(Vector3.UP, q[3]).scaled(Vector3.ONE * float(q[4])), Vector3(q[1], 0.0, q[2])), Color.WHITE)
	o._gruplari_kur(gr)
	for a in d.araba:
		o.susler_yon._araba([a[0], a[1], a[2], a[3], a[4]])
		if int(a[3]) == 1:
			o.susler_yon.yanik.append(Vector2(a[0], a[1]))
		_araba_h += _hucreler(a[0], a[1], a[2], 0.8, 1.5, 1.5)


# ---------------- yer ----------------
func _zemin() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var yatay := func(r: Array, y: float, c: Color) -> void:
		st.set_normal(Vector3.UP)
		st.set_color(c)
		for p in [[0, 1], [2, 1], [2, 3], [0, 1], [2, 3], [0, 3]]:
			st.add_vertex(Vector3(r[p[0]], y, r[p[1]]))
	for r in d.tas:
		yatay.call(r, 0.004, TAS_RENK[int(r[4])])
	for r in d.yol:
		yatay.call(r, 0.008, Color(0.23, 0.24, 0.232))
	for r in d.cizgi:
		yatay.call(r, 0.013, Color(0.56, 0.54, 0.45))
	for r in d.kal:
		yatay.call(r, 0.09, Color(0.46, 0.45, 0.42))
		st.set_normal(Vector3(0, 0, 1))   # güneye bakan yüz
		st.set_color(Color(0.36, 0.35, 0.32))
		for p in [[0, 0.0], [0, 0.09], [2, 0.09], [0, 0.0], [2, 0.09], [2, 0.0]]:
			st.add_vertex(Vector3(r[p[0]], p[1], r[3]))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.mesh.surface_set_material(0, Modeller.mat(false))
	o.add_child(mi)
	Modeller.boya(mi, false, Color(1.07, 0.98, 0.86))
	preload("res://kodlar/gorunum.gd").boya(mi)
	(mi.get_surface_override_material(0) as ShaderMaterial).set_shader_parameter("mz_zemin", 2.0)


# ---------------- binalar ----------------
func _bina(b: Array) -> void:
	var t := Transform3D(Basis(Vector3.UP, b[3]), Vector3(b[1], 0.0, b[2]))
	var renk: Color = Color(str(b[4])) if b.size() > 4 else Color(0.96, 0.94, 0.9)
	var dg: Array = [o._tek(b[0], t, renk, 0.0, true)]
	Modeller.golge_ek(dg[0], b[0])
	pencere(dg[0])
	if Modeller.var_mi(b[0] + "_isik"):
		dg.append(o._tek(b[0] + "_isik", t, Color.WHITE, 0.9, true))
		isiklar.append([dg[1], b[0]])
	var tb: Array = TABAN[b[0]]
	var h := _hucreler(b[1], b[2], b[3], tb[0], tb[1], tb[2])
	if EK_TABAN.has(b[0]):
		var e: Array = EK_TABAN[b[0]]
		h += _hucreler(b[1] + (e[0] + e[2]) * 0.5, b[2] + e[3], 0.0, (e[2] - e[0]) * 0.5, e[3] - e[1], 0.0)
	bina.append([b[0], float(b[1]), float(b[2]), float(b[3]), dg, h])


## Yüksek bina oyuncuyu örtünce görüş penceresi açılsın
static func pencere(mi: MeshInstance3D) -> void:
	for i in mi.mesh.get_surface_count():
		(mi.mesh.surface_get_material(i) as ShaderMaterial).set_shader_parameter("mz_pencere", 1.0)


## Dönük dikdörtgenin altındaki hücreleri kapatır, yeni kapananları döndürür
func _hucreler(x: float, z: float, yaw: float, w: float, arka: float, on: float) -> Array:
	var L: Array = []
	var s := sin(yaw)
	var k := cos(yaw)
	var r := maxf(w, maxf(arka, on)) + 0.6
	for j in range(maxi(0, floori((z - r) * 2.0)), mini(o.R2, ceili((z + r) * 2.0))):
		for i in range(maxi(0, floori((x - r) * 2.0)), mini(o.R2, ceili((x + r) * 2.0))):
			var p := Vector2(i * 0.5 + 0.25 - x, j * 0.5 + 0.25 - z)
			var lx := p.x * k - p.y * s
			var lz := p.x * s + p.y * k
			if absf(lx) < w + 0.1 and lz > -arka - 0.1 and lz < on + 0.1 and o.engel[j * o.R2 + i] == 0:
				o.engel[j * o.R2 + i] = 1
				L.append(j * o.R2 + i)
	return L


## Yolların, taş döşemenin ve binaların yerindeki ağaç, kaya ve yerdeki eşyalar kalkar.
## Oyuncunun eskiden kurduğu bir yapı buraya denk geliyorsa o parça konmaz (kayıt yüklendikten sonra çağrılır).
func temizle() -> void:
	if d.is_empty():
		return
	for b in bina:
		var tb: Array = TABAN[b[0]]
		if o.insa_yon.yapilar.any(func(y): return absf(y.x - b[1]) < tb[0] + 1.5 and y.z > b[2] - tb[1] - 1.5 and y.z < b[2] + tb[2] + 1.5):
			for q in b[4]:
				q.visible = false
			for h in b[5]:
				o.engel[h] = 0
			b[0] = ""
	for y in o.insa_yon.yapilar:   # kaldırılan parçanın altında oyuncunun duvarı varsa yine kapalı
		if o.insa_yon.YAPILAR[y.k][7]:
			for h in o.insa_yon._kapsam(y.k, y.x, y.z, y.r, o.insa_yon.bostan_sev if y.k == "garden" else int(y.kul) if y.k == "home" else 0):
				o.engel[h.y * o.R2 + h.x] = 1
	var al: Array = d.yol.map(func(r): return Rect2(r[0], r[1], r[2] - r[0], r[3] - r[1]).grow(0.4)) + d.tas.map(func(r): return Rect2(r[0], r[1], r[2] - r[0], r[3] - r[1]))
	for b in bina:
		if b[0] != "":
			var tb: Array = TABAN[b[0]]
			al.append(Rect2(b[1] - tb[0] - 0.6, b[2] - tb[1] - 0.4, tb[0] * 2.0 + 1.2, tb[1] + tb[2] + 1.4))
	var kapali := {}
	for h in _araba_h:
		kapali[h] = 1
	for b in bina:
		for h in b[5]:
			kapali[h] = 1
	for l in o.lamba_yon.liste:
		kapali[floori(l.z * 2.0) * int(o.R2) + floori(l.x * 2.0)] = 1
	for n in o.dugumler:
		if n.z > 66.0 or not al.any(func(r): return r.has_point(Vector2(n.x, n.z))):
			continue
		if n.alive:
			for j in range(floori((n.z - 0.35) * 2), ceili((n.z + 0.35) * 2)):
				for i in range(floori((n.x - 0.35) * 2), ceili((n.x + 0.35) * 2)):
					if not kapali.has(j * int(o.R2) + i):
						o.engel[j * o.R2 + i] = 0
			o._dugum_ek_ac(n)
		n.alive = false
		n["yok"] = true
		if n.kutuk:
			n.kutuk.queue_free()
			n.kutuk = null
	for p in o.toplananlar:
		if p.alive and p.z < 66.0 and not o.bos_mu(p.x, p.z, 0.05):
			p.alive = false
			p["yok"] = true
	if not o.ic and not o.bos_mu(o.px, o.pz, 0.2):   # kayıt yeni bir binanın içinde kalmış
		o._serbest_yer()
	o._gorunurluk(true)


## Aranabilen yerler: pazar tezgâhları, otobüs bagajları, karantina çadırları, arabalar
func ganimet(y: Node) -> void:
	for a in d.get("ara", []):
		y.liste.append({"kind": a[0], "x": float(a[1]), "z": float(a[2]), "r": float(a[3]), "name": a[4], "cont": null, "cont0": {}, "once": false, "start": false, "keep": false,
			"full": true, "cnt": 0, "nz": false, "dyn": true, "yk": "shr%d_%d" % [int(a[1] * 10), int(a[2] * 10)]})


const GELEN := [["elvan", "ELVAN", 64.6, 87.0, 0.2, "f", "npc_nuray", ["Perdeyi açtım, ışık girdi. Ne kadar özlemişim.", "Kadir ağabey üç gün kapının önünde uyudu.", "Umut seninle konuştu mu? Aylardır konuşmuyordu."]],
	["umut", "UMUT", 65.6, 87.4, -0.3, "m", "npc_ali", ["Ben korkmadım. Annem korktu.", "Şoför amca kornaya basmama izin verecek.", "Konservenin kapağını sakladım. Madalya."]]]
var _bek := 0.0
var _geldi := false
var _can_ix := false


## Görevler bittikçe: otobüstekiler dışarı çıkar, saat kulesinin çanı çalınabilir olur, kadran ışır
func _gorev_bak() -> void:
	if not _geldi and int(o.gorev.get("u7", 0)) == 2 and o.buyume_yon != null:
		_geldi = true
		for g in GELEN:
			o.buyume_yon._gelen(g)
			o.npc_yon.liste.back()["sehir"] = 1
	if not _can_ix and int(o.gorev.get("u5.2", 0)) == 2:
		_can_ix = true
		o.ix_liste.append({"id": "saatCan", "x": 49.4, "z": 64.8, "r": 1.8, "fn": _can_cal, "lab": func() -> String: return "ÇANI ÇAL" if int(o._bayrak.get("scG", -1)) != o.gun else ""})


## Çan: 45 m içindeki zombiler meydana yürür (günde bir kez)
func _can_cal() -> void:
	if int(o._bayrak.get("scG", -1)) == o.gun:
		o.ipucu("Çan bugün çaldı. Fazlası çanı yorar.")
		return
	o._bayrak["scG"] = o.gun
	for i in 3:
		get_tree().create_timer(i * 1.5).timeout.connect(func() -> void: Ses.cal("kuleCani", 1.0))
	_alan_kur()
	for q in o.zombi_yon.liste:
		if not q.has("insan") and Vector2(q.x - 53.0, q.z - 65.0).length() < 45.0:
			q.ch = false
			q.snd = {"x": 53.5 + randf_range(-4.0, 4.0), "z": 65.6 + randf_range(-2.0, 2.0), "t": 90.0, "alan": 1}
	o.hud.duyur("Çan çalıyor", "Çevredeki zombiler meydana geliyor. Uzaklaş.", 3.6)


const ALAN_N := 216      # hücre (0,5 m): şehrin tamamı
var _alan := PackedInt32Array()
var _sira := PackedInt32Array()
var _si := -1


func _alan_kur() -> void:
	_alan.resize(ALAN_N * ALAN_N)
	_alan.fill(-1)
	_sira = PackedInt32Array([131 * ALAN_N + 107])
	_alan[_sira[0]] = 0
	_si = 0


## Uzaklık alanı karelere bölünerek yayılır (telefonda takılmasın)
func _alan_kare() -> void:
	var son := mini(_si + 1600, _sira.size() + 1600)
	while _si < _sira.size() and _si < son:
		var c := _sira[_si]
		_si += 1
		var x := c % ALAN_N
		var z := c / ALAN_N
		for k in 4:
			var nx := x + (1 if k == 0 else (-1 if k == 1 else 0))
			var nz := z + (1 if k == 2 else (-1 if k == 3 else 0))
			if nx < 1 or nz < 1 or nx >= ALAN_N - 1 or nz >= ALAN_N - 1 or _alan[nz * ALAN_N + nx] >= 0 or not o.zombi_yon._bos((nx + 0.5) / 2.0, (nz + 0.5) / 2.0):
				continue
			_alan[nz * ALAN_N + nx] = _alan[c] + 1
			_sira.append(nz * ALAN_N + nx)
	if _si >= _sira.size():
		_si = -1


func can_yolu(x: float, z: float) -> Vector2:
	var cx := floori(x * 2.0)
	var cz := floori(z * 2.0)
	if _alan.is_empty() or cx < 1 or cz < 1 or cx >= ALAN_N - 1 or cz >= ALAN_N - 1:
		return Vector2.ZERO
	var en := _alan[cz * ALAN_N + cx]
	if en < 0:
		en = 99999
	if en < 8:
		return Vector2.ZERO
	var h := Vector2i(cx, cz)
	for k in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var v := _alan[(cz + k.y) * ALAN_N + cx + k.x]
		if v >= 0 and v < en:
			en = v
			h = Vector2i(cx, cz) + k
	return Vector2.ZERO if h == Vector2i(cx, cz) else Vector2((h.x + 0.5) / 2.0 - x, (h.y + 0.5) / 2.0 - z).normalized()


func _process(dt: float) -> void:
	if _si >= 0:
		_alan_kare()
	_t += dt
	_bek -= dt
	if _bek <= 0.0 and o.gorev != null and not o.get_tree().paused:
		_bek = 1.0
		_gorev_bak()
	if fmod(_t, 0.4) > dt:
		return
	var g: bool = o.tod < 0.27 or o.tod > 0.76
	for m in isiklar:
		m[0].visible = g and (m[1] != "sh_saat" or int(o.gorev.get("u5.1", 0)) == 2)
