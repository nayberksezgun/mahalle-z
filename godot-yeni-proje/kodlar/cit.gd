extends Node
## Dost kampların çiti: kapı boşlukları, nöbetçi ve zombi giremez bölge.
## Oyuncu kapıdan girer çıkar; savunma görevlerindeki dalga zombileri ("dalgaz") yine içeri dalabilir.

const KARAKTER := preload("res://kodlar/karakter.gd")
const KAPI_EN := 3.2

## bölge -> [alan, çit modeli, kapılar ("k" kuzey, "g" güney: x · "b" batı, "d" doğu: z), nöbetçili mi]
const KAMPLAR := {
	"sessiz_vadi": [[Rect2(50, 107, 23, 21), "fence", {"g": 66.0, "k": 55.0, "b": 115.8, "d": 121.7}, true]],
}

var o: Node3D
var alanlar: Array = []     # {r: Rect2, kapi: [{p: Vector2, n: Vector2}]}
var bekciler: Array = []    # {k, golge, x, z, cd, yaw}


func kur(oyun: Node3D) -> void:
	o = oyun
	var no := 0
	for c in KAMPLAR.get(o.bolge, []):
		var r: Rect2 = c[0]
		var kapilar: Array = []
		for yon in c[2]:
			var x: float = c[2][yon]
			if yon in ["b", "d"]:
				kapilar.append({"p": Vector2(r.position.x if yon == "b" else r.end.x, x), "n": Vector2(-1 if yon == "b" else 1, 0)})
			else:
				kapilar.append({"p": Vector2(x, r.position.y if yon == "k" else r.end.y), "n": Vector2(0, -1 if yon == "k" else 1)})
		alanlar.append({"r": r, "kapi": kapilar})
		_cit_kur(r, str(c[1]), kapilar)
		for k in kapilar:
			_kapi_kur(k.p, k.n)
		if c[3]:
			_bekci_kur(kapilar[0], no)
		no += 1


func _cit_kur(r: Rect2, model: String, kapilar: Array) -> void:
	var Y: Array = o.INSA.YAPILAR[model]
	var mesh: Mesh = Modeller.mesh(str(Y[4]))
	var boy: float = float(Y[5]) * 2.0
	var koseler := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		var a: Vector2 = koseler[i]
		var b: Vector2 = koseler[(i + 1) % 4]
		var yon := (b - a).normalized()
		var n := int(ceil(a.distance_to(b) / boy))
		var adim := a.distance_to(b) / n
		for j in n:
			var p: Vector2 = a + yon * (j + 0.5) * adim
			if kapilar.any(func(k): return absf((p - k.p).dot(k.n)) < 0.1 and absf((p - k.p).dot((k.n as Vector2).orthogonal())) < KAPI_EN / 2.0 + adim / 2.0 - 0.15):
				continue
			if o.denizde(p.x, p.y):
				continue
			var mi := MeshInstance3D.new()   # her parça çizilir: çizilmeyen yer görünmez duvar oluyordu
			mi.mesh = mesh
			mi.transform = Transform3D(Basis(Vector3.UP, 0.0 if absf(yon.x) > 0.5 else PI / 2.0), Vector3(p.x, 0, p.y))
			o.add_child(mi)
			var t := -adim / 2.0
			while t <= adim / 2.0:
				_engel(p + yon * t)
				t += 0.25


func _engel(p: Vector2) -> void:
	var i := floori(p.x * 2.0)
	var j := floori(p.y * 2.0)
	if i >= 0 and j >= 0 and i < o.R2 and j < o.R2:
		o.engel[j * o.R2 + i] = 1


## Kapı: iki kısa kazık, içeri açılmış tahta kanatlar (uretim-araclari/ek_objeler.py)
func _kapi_kur(p: Vector2, n: Vector2) -> void:
	Modeller.golge_ek(o._tek("kampKapi", Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(p.x, 0, p.y)), Color.WHITE, 0.0, true), "kampKapi")
	o.bitki_temizle.call_deferred(p.x, p.y, atan2(n.x, n.y), KAPI_EN / 2.0 + 0.2, 1.6)


func _bekci_kur(kapi: Dictionary, no: int) -> void:
	var p: Vector2 = kapi.p - kapi.n * 1.1 + Vector2(1.1, 0)
	var k := KARAKTER.new()
	o.add_child(k)
	k.kur("m" if no % 2 == 0 else "f", "ask", false, true)
	k.tool_id = "tabanca"
	k.gun_a = 0.75
	var g := MeshInstance3D.new()
	g.mesh = Modeller._meshler_ham.get("shadow")
	g.material_override = o._golge_mat(0.35)
	o.add_child(g)
	g.position = Vector3(p.x, 0, p.y)
	var yaw := atan2(kapi.n.x, kapi.n.y)
	k.position = Vector3(p.x, 0, p.y)
	k.yaw = yaw
	k.poz()
	bekciler.append({"k": k, "golge": g, "x": p.x, "z": p.y, "cd": 0.0, "yaw": yaw, "bak": yaw})


func icinde(x: float, z: float) -> bool:
	for a in alanlar:
		if (a.r as Rect2).has_point(Vector2(x, z)):
			return true
	return false


## Yürüyen dostlar için: hedef çitin öbür yanındaysa önce kapıdan geçecek ara nokta
func yol(ax: float, az: float, bx: float, bz: float) -> Vector2:
	var a := Vector2(ax, az)
	var b := Vector2(bx, bz)
	for al in alanlar:
		var r: Rect2 = al.r
		var ia := r.has_point(a)
		if ia == r.has_point(b):
			continue
		var en: Dictionary = al.kapi[0]
		for k in al.kapi:
			if a.distance_to(k.p) + b.distance_to(k.p) < a.distance_to(en.p) + b.distance_to(en.p):
				en = k
		var ic: Vector2 = en.p - en.n * 1.3
		var dis: Vector2 = en.p + en.n * 1.3
		var f: Vector2 = a - en.p
		if absf(f.dot((en.n as Vector2).orthogonal())) < 1.0 and absf(f.dot(en.n)) < 1.7:   # kapı ağzında: karşıya geç
			return dis if ia else ic
		return ic if ia else dis
	return b


func kare(dt: float) -> void:
	for a in alanlar:
		var r: Rect2 = a.r
		for q in o.zombi_yon.liste:
			if q.has("insan") or q.has("dalgaz") or not r.has_point(Vector2(q.x, q.z)):
				continue
			# içeride doğan zombiyi en yakın kenarın dışına al
			var d := [q.x - r.position.x, r.end.x - q.x, q.z - r.position.y, r.end.y - q.z]
			var m: float = d.min()
			if m == d[0]:
				q.x = r.position.x - 0.8
			elif m == d[1]:
				q.x = r.end.x + 0.8
			elif m == d[2]:
				q.z = r.position.y - 0.8
			else:
				q.z = r.end.y + 0.8
	for b in bekciler:
		b.cd -= dt
		var hedef: Dictionary = {}
		var bd := 10.0
		for q in o.zombi_yon.liste:
			if q.has("insan") or (q.has("ders") and int(o._bayrak.get("sil", 0)) == 4):
				continue
			var d2 := Vector2(q.x - b.x, q.z - b.z).length()
			if d2 < bd:
				bd = d2
				hedef = q
		var istek: float = b.yaw
		if not hedef.is_empty():
			istek = atan2(hedef.x - b.x, hedef.z - b.z)
			if b.cd <= 0.0:
				b.cd = 1.3
				if b.k.has_method("namlu"):
					o.zombi_yon.ates_izi(b.k, hedef.x, hedef.z)
				else:
					o.zombi_yon.iz(b.x, b.z, hedef.x, hedef.z)
				Ses.cal("shot", 0.2)
				o.zombi_yon.hasar_ver(hedef, 2.0, true)
		b.bak = lerp_angle(b.bak, istek, minf(1.0, dt * 6.0))
		b.k.yaw = b.bak
		b.k.poz()
