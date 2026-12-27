extends Node
## Bina içleri (web: interior.js makeInterior / enterB). İçler dışarıda dışa aktarılıp GLB'ye konur (veri/<bolge>_ic.json + varliklar/<bolge>_ic_N.glb);
## oyuncu haritanın dışında (IX, IZ) bir yere ışınlanır, çıkış kapısından geri döner.

const IC := preload("res://kodlar/ic_yeni.gd")
const GORUNUM := preload("res://kodlar/gorunum.gd")
const YENI := preload("res://kodlar/yeni_bina.gd")
const IX := -400.0
const IZ := -400.0
const TABELA_Z := 0.1

var o: Node3D
var liste: Array = []
var aktif: Dictionary = {}
var kok: Node3D
var _glb: Dictionary = {}     # bi -> {"i": MeshInstance3D, "w": MeshInstance3D}
var _glb_dosya: Array = []
var _zn: Array = []           # içerideki zombiler


func kur(oyun: Node3D) -> void:
	o = oyun
	var yol := "res://veri/%s_ic.json" % o.bolge
	if not FileAccess.file_exists(yol):
		return
	var v = JSON.parse_string(FileAccess.open(yol, FileAccess.READ).get_as_text())
	var yeni_gor: bool = GORUNUM.yeni_mi()
	for b in v:
		b["sgb"] = Marshalls.base64_to_raw(b.sg)
		liste.append(b)
		# dükkânın ne olduğu dışarıdan okunsun
		var tb: String = {"Kasap": "tabelaKasap", "Bakkal": "tabelaBakkal", "Berber": "tabelaBerber", "Çay Ocağı": "tabelaCay"}.get(str(b.nm), "")
		if tb != "" and o.bolge != "sessiz_vadi" and Modeller.var_mi(tb) and not (yeni_gor and YENI.yerinde(o.bolge, float(b.dx), float(b.dz))):
			o._tek(tb, Transform3D(Basis.IDENTITY, Vector3(float(b.dx), 1.8, float(b.dz) + TABELA_Z)), Color(0.42, 0.40, 0.38) if int(b.st) == 2 else Color.WHITE, 0.0, true)


func _anahtar(b: Dictionary) -> String:
	return "%s:%d" % [o.bolge, int(b.bi)]


func en_yakin():
	if aktif.size() > 0 or o.ic:
		return null
	var best = null
	var bd := 1.5
	for b in liste:
		var d := Vector2(float(b.dx) - o.px, float(b.dz) - o.pz).length()
		if d < bd:
			bd = d
			best = b
	return best


func _yukle() -> void:
	if not _glb_dosya.is_empty():
		return
	for n in [1, 2]:
		var yol := "res://varliklar/%s_ic_%d.glb" % [o.bolge, n]
		if ResourceLoader.exists(yol):
			var d: Node3D = (load(yol) as PackedScene).instantiate()
			_glb_dosya.append(d)
			for c in d.get_children():
				if c is MeshInstance3D:
					_glb[str(c.name)] = c


func gir(b: Dictionary) -> void:
	var yeni := GORUNUM.yeni_mi()
	var mi: MeshInstance3D = null
	if yeni:
		if not b.has("yeni"):
			IC.new().hazirla(b, o.bolge)
	else:
		_yukle()
		mi = _glb.get("i%d" % int(b.bi))
		if mi == null:
			o.ipucu("Kapı kilitli.")
			return
	Ses.cal("door", 0.9)
	kok = Node3D.new()
	kok.position = Vector3(IX, 0.0, IZ)
	o.add_child(kok)
	if yeni:
		b.yeni.ciz(kok)
	else:
		var m1 := MeshInstance3D.new()
		m1.mesh = mi.mesh
		Modeller.boya(m1, true, Color(1, 1, 1) if int(b.st) != 2 else Color(0.6, 0.6, 0.6))
		kok.add_child(m1)
	var wi: MeshInstance3D = _glb.get("w%d" % int(b.bi)) if not yeni else null
	if wi != null:
		var m2 := MeshInstance3D.new()
		m2.mesh = wi.mesh
		Modeller.boya(m2, false, Color(1, 1, 1), 0.5)
		kok.add_child(m2)
	aktif = b
	o.ic = true
	o.ic_orig = Vector2(float(b.ex), float(b.ez))
	# içerideki eşyalar
	var anahtar := _anahtar(b)
	var kayit: Dictionary = o._bayrak.get("binaL", {})
	var ks: Array = kayit.get(anahtar, [])
	if not b.has("yl"):
		b["yl"] = []
		var k := 0
		for l in b.loot:
			var e: Dictionary = {"kind": l.kind, "x": IX + float(l.x), "z": IZ + float(l.z), "r": float(l.r), "name": _raf_adi(str(l.name), str(b.get("nm", ""))),
				"cont": (l.cont as Dictionary).duplicate() if l.get("cont") is Dictionary else null, "cont0": (l.cont as Dictionary).duplicate() if l.get("cont") is Dictionary else {}, "once": l.get("cont") is Dictionary, "start": false, "keep": l.get("cont") is Dictionary, "full": bool(l.full), "cnt": 0, "nz": false, "dyn": true, "ic": true}
			if k < ks.size() and ks[k] is Array:
				var q: Array = ks[k]
				e["full"] = bool(q[0])
				e["cnt"] = int(q[2])
				if q[1] is Dictionary:
					e["cont"] = o.yagma_yon._tam(q[1])
			b.yl.append(e)
			o.yagma_yon.liste.append(e)
			k += 1
	# zombiler
	var zk: Dictionary = o._bayrak.get("binaZ", {})
	var kalan: int = int(zk.get(anahtar, b.zs.size()))
	for i in mini(kalan, b.zs.size()):
		var z: Dictionary = b.zs[i]
		var q: Dictionary = o.zombi_yon.yarat(IX + float(z.x), IZ + float(z.z), float(z.hp), str(z.get("g", "m")) if z.get("g") != null else "")
		q["bina"] = int(b.bi)
		_zn.append(q)
	o.isinla(IX + float(b.W) / 2.0, IZ + float(b.D) - 1.0)
	_yagma_ulas(b)
	o.fx = 0.0
	o.fz = -1.0
	o.hud.duyur("Bina", "", 1.0)


## Çay ocağı kalıbından yapılan dükkânlarda raf ve kasa dükkânın kendi adını taşır
func _raf_adi(ad: String, dukkan: String) -> String:
	return ad.replace("Çay Ocağı", dukkan) if dukkan in ["Bakkal", "Berber", "Helvacı"] else ad


## Eşyanın arkasında kalan dolap da açılabilsin: yarıçapı, gidilebilen en yakın yere kadar büyür
func _yagma_ulas(b: Dictionary) -> void:
	var q := {}
	var sira := [Vector2i(roundi((o.px - IX) * 4.0), roundi((o.pz - IZ) * 4.0))]
	q[sira[0]] = 1
	while not sira.is_empty():
		var c: Vector2i = sira.pop_back()
		for k in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + k
			if not q.has(n) and bos(IX + n.x * 0.25, IZ + n.y * 0.25, 0.22):
				q[n] = 1
				sira.append(n)
	for l in b.yl:
		var en := 99.0
		for n in q:
			en = minf(en, Vector2(IX + n.x * 0.25 - l.x, IZ + n.y * 0.25 - l.z).length())
		if en < 4.0:
			l["r"] = maxf(float(l.r), en + 0.2)


func cik() -> void:
	if aktif.is_empty():
		return
	var b := aktif
	var anahtar := _anahtar(b)
	var ks: Array = []
	for e in b.yl:
		ks.append([1 if e.full else 0, e.cont if e.cont is Dictionary else 0, int(e.cnt)])
	var kayit: Dictionary = o._bayrak.get("binaL", {})
	kayit[anahtar] = ks
	o._bayrak["binaL"] = kayit
	var kalan := 0
	for q in _zn:
		if o.zombi_yon.liste.has(q):
			kalan += 1
			o.zombi_yon.liste.erase(q)
			q.node.queue_free()
			q.golge.queue_free()
	_zn = []
	var zk: Dictionary = o._bayrak.get("binaZ", {})
	zk[anahtar] = kalan
	o._bayrak["binaZ"] = zk
	for e in b.yl:
		o.yagma_yon.liste.erase(e)
	b.erase("yl")
	for p in o.toplananlar:   # içeride atılıp alınmayan mızrak kaybolmasın
		if p.alive and o.ALETLER.has(p.kind) and p.has("dur") and float(p.x) < -100.0:
			o._mizrak_al(p)
	Ses.cal("door", 0.9)
	aktif = {}
	o.ic = false
	if kok != null:
		kok.queue_free()
		kok = null
	var cik_: Vector2 = o.bosa(float(b.ex), float(b.ez), o.YARICAP)   # kapının önü kapalıysa (park etmiş araba) yanına
	o.isinla(cik_.x, cik_.y)
	o.fx = 0.0
	o.fz = 1.0


## Bina içi çarpışma: sınır + eşya ızgarası (S=8 hücre/birim). x,z dünya koordinatı.
func bos(x: float, z: float, r: float) -> bool:
	if aktif.is_empty():
		return false
	var W: float = float(aktif.W)
	var D: float = float(aktif.D)
	var S: int = int(aktif.S)
	var gw: int = int(aktif.GW)
	var gd: int = int(aktif.GD)
	var sg: PackedByteArray = aktif.sgb
	for q in [Vector2(0, 0), Vector2(-r, -r), Vector2(r, -r), Vector2(-r, r), Vector2(r, r)]:
		var lx: float = x - IX + q.x
		var lz: float = z - IZ + q.y
		if lx < 0.2 or lx > W - 0.2 or lz < 0.2 or lz > D + 0.25:
			return false
		if lz >= D - 0.05 and absf(lx - W / 2.0) > 0.9:
			return false
		var i := int(floorf(lx * S))
		var j := int(floorf(lz * S))
		if i >= 0 and j >= 0 and i < gw and j < gd and sg[j * gw + i] != 0:
			return false
	return true


func kare(_dt: float) -> void:
	if aktif.is_empty() or o.olu or o.get_tree().paused:
		return
	var lx: float = o.px - IX
	var lz: float = o.pz - IZ
	if lz > float(aktif.D) - 0.35 and absf(lx - float(aktif.W) / 2.0) < 0.9:
		cik()


func sifirla() -> void:
	if aktif.is_empty():
		return
	for q in _zn:
		if o.zombi_yon.liste.has(q):
			o.zombi_yon.liste.erase(q)
			q.node.queue_free()
			q.golge.queue_free()
	_zn = []
	for e in aktif.get("yl", []):
		o.yagma_yon.liste.erase(e)
	aktif.erase("yl")
	aktif = {}
	if kok != null:
		kok.queue_free()
		kok = null
