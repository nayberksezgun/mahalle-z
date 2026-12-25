extends Node3D
## Fırlatılan eşyalar: un bombası (unlu çuval ateşi görünce patlar) ve dikkat dağıtıcı (taş dolu teneke, zombiler sese gider).
## El sireni (Belediye ödülü) atılmaz, harcanmaz: ayağının dibine kurulur, 12 sn öter, 45 sn sonra yeniden kurulur.
## Çantadan "Fırlat" ya da hızlı slottan. En yakın öndeki zombiye, yoksa baktığın yöne atılır.
const EFEKT := preload("res://kodlar/efekt.gd")
const ESYA := preload("res://kodlar/esya.gd")
const ATILAN := {"unBomba": "UN BOMBASI", "sesBomba": "DİKKAT DAĞITICI", "elSireni": "EL SİRENİ"}
const MENZIL := 8.5
const YARICAP := 3.6
static var _bekle := 0
static var _siren := 0
var o: Node3D
var id := ""
var bas: Vector3
var son: Vector3
var t := 0.0
var _yandi := false
var _say := -1.0


static func at(oyun: Node3D, ne: String) -> bool:
	if int(oyun.envanter.get(ne, 0)) <= 0 or Time.get_ticks_msec() < _bekle:
		return false
	if (oyun.ic and ne == "elSireni") or oyun.olu:
		oyun.ipucu("Burada fırlatılmaz.")
		return false
	if ne == "elSireni" and Time.get_ticks_msec() < _siren:
		oyun.ipucu("El sireni soğuyor: %d sn." % ceili((_siren - Time.get_ticks_msec()) / 1000.0))
		return false
	_bekle = Time.get_ticks_msec() + 700
	if ne == "elSireni":
		_siren = Time.get_ticks_msec() + 45000
		var s: Node3D = (load("res://kodlar/firlat.gd") as GDScript).new()
		s.o = oyun
		s.id = ne
		s.bas = Vector3(oyun.px + oyun.fx * 0.7, 0.35, oyun.pz + oyun.fz * 0.7)
		s.son = s.bas
		oyun.add_child(s)
		oyun.ipucu("Siren kuruldu. Uzaklaş, sürü ona gelsin.")
		return true
	oyun.envanter[ne] = int(oyun.envanter[ne]) - 1
	if int(oyun.envanter[ne]) <= 0:
		oyun.envanter.erase(ne)
	var f: Node3D = (load("res://kodlar/firlat.gd") as GDScript).new()
	f.o = oyun
	f.id = ne
	f.bas = Vector3(oyun.px, 1.2, oyun.pz)
	f.son = f._hedef()
	oyun.add_child(f)
	Ses.cal("swing", 0.9)
	return true


func _hedef() -> Vector3:
	var y := Vector2(o.fx, o.fz)
	if y.length() < 0.1:
		y = Vector2(0, 1)
	y = y.normalized()
	var en := MENZIL
	var p := Vector2(o.px, o.pz) + y * 5.5
	for q in o.zombi_yon.liste:
		var d := Vector2(q.x - o.px, q.z - o.pz)
		if d.length() > 2.2 and d.length() < en and d.normalized().dot(y) > 0.35:
			en = d.length()
			p = Vector2(q.x, q.z)
	return Vector3(p.x, 0.15, p.y)


func _ready() -> void:
	var s := Sprite3D.new()
	s.texture = ESYA.ikon(id)
	s.pixel_size = 0.0062
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	add_child(s)
	position = bas


func _process(dt: float) -> void:
	t += dt
	if id == "elSireni":
		_siren_kare()
		return
	if t < 0.55:
		var u := t / 0.55
		position = bas.lerp(son, u) + Vector3(0, sin(u * PI) * 1.9, 0)
		if id == "unBomba" and int(t * 30.0) % 2 == 0:
			EFEKT.patla(o, position.x, position.z, Color("#ffb84a"), 1, position.y, 0.5, 0.05, 0.3, 1.0)
		return
	if id == "sesBomba":
		_teneke()
		queue_free()
	elif not _yandi:
		_yandi = true
		position = son
		Ses.cal("bush", 0.9)
		EFEKT.patla(o, son.x, son.z, Color(0.93, 0.90, 0.80, 0.75), 26, 0.5, 3.4, 0.24, 0.8, -0.6)
	elif t > 0.95:
		_patla()
		queue_free()


func _siren_kare() -> void:
	position.y = 0.35 + absf(sin(t * 14.0)) * 0.05
	if int(t / 1.3) != int(_say):
		_say = t / 1.3
		Ses.cal("alarmZ", clampf(1.0 - Vector2(o.px - son.x, o.pz - son.z).length() / 45.0, 0.15, 0.8), 1.25)
		for q in o.zombi_yon.liste:
			var d := Vector2(q.x - son.x, q.z - son.z).length()
			if q.has("insan") or d > 24.0 or Vector2(q.x - o.px, q.z - o.pz).length() < 1.8:
				continue
			q.ch = false
			q.snd = {"x": son.x + randf_range(-1.0, 1.0), "z": son.z + randf_range(-1.0, 1.0), "t": 4.0}
			if d < 2.6:
				q["dur"] = 1.0
	if t > 12.0:
		queue_free()


func _teneke() -> void:
	Ses.cal("teneke", 1.0)
	Ses.cal("can", 0.8)
	EFEKT.patla(o, son.x, son.z, Color("#c9ccc4"), 8, 0.4, 2.4, 0.06, 0.5, 8.0)
	for q in o.zombi_yon.liste:
		if q.has("insan") or Vector2(q.x - son.x, q.z - son.z).length() > 15.0 or Vector2(q.x - o.px, q.z - o.pz).length() < 2.2:
			continue
		q.ch = false
		q.snd = {"x": son.x + randf_range(-1.2, 1.2), "z": son.z + randf_range(-1.2, 1.2), "t": 9.0}


func _patla() -> void:
	Ses.cal("shot", 1.0, 0.45)
	Ses.cal("yaniyor", 0.9)
	Oturum.titre(220, 0.7)
	o.sarsinti = maxf(o.sarsinti, 0.14)
	EFEKT.patla(o, son.x, son.z, Color("#fff0b8"), 18, 0.8, 5.4, 0.22, 0.35, 2.0)
	EFEKT.patla(o, son.x, son.z, Color("#ff9a34"), 34, 0.6, 5.8, 0.18, 0.6, 3.0)
	EFEKT.patla(o, son.x, son.z, Color(0.34, 0.30, 0.27, 0.7), 20, 1.0, 2.2, 0.3, 1.3, -1.4)
	for q in o.zombi_yon.liste.duplicate():
		var d := Vector2(q.x - son.x, q.z - son.z).length()
		if d < YARICAP:
			o.zombi_yon.hasar_ver(q, 14.0 if d < 2.0 else 8.0)
			q["burn"] = 2.0
	var u := Vector2(o.px - son.x, o.pz - son.z).length()
	if u < 1.8:
		o.can -= 12.0
		o.hud.yukselen(o.px, o.pz, "Çok yakın!", Color("#ff8a5a"), 2.2)
	o.zombi_yon.ses(son.x, son.z, 20.0)
