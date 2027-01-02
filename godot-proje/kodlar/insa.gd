extends CanvasLayer
## Üs kurma (web: BUILDS + yerleştirme). Dışarıya konan yapılar: kamp ateşi, çit, barikat, tuzak, üretim masası.
## Yerleştirme: önünde hayalet görünür, Döndür / Kur / İptal düğmeleri.

const UI := preload("res://kodlar/ui.gd")

# k: [ad, seviye, gereken, açıklama, model, yarı_x, yarı_z, engel?, en çok, ızgara adımı]
const YAPILAR := {
	"home": ["Baraka", 1, {"odun": 10, "dal": 4, "kumas": 4, "tas": 3}, "Tahta, kumaş ve taştan derme çatma baraka. Kapısına gelip GİR. Yatak ve sandık evin içine kurulur.", "home_0", 1.45, 1.3, true, 1, 0.5],
	"fire": ["Kamp Ateşi", 1, {"odun": 5, "tas": 3}, "Gece ışık verir, yanında canın yenilenir.", "fire", 0.5, 0.5, false, 2, 0.5],
	"fence": ["Tahta Çit (parça)", 2, {"odun": 2, "dal": 1}, "Tek tek koyarsın, istediğin yöne çevirirsin.", "fenceSeg", 0.5, 0.25, true, 80, 0.5],
	"barikat": ["Tahta Barikat", 3, {"kalas": 2, "civi": 3}, "Sağlam engel, üstünde çiviler var.", "barikat", 0.62, 0.25, true, 30, 0.5],
	"tuzak": ["Çivili Tuzak", 3, {"kalas": 1, "civi": 6}, "Üstünden geçen zombi yaralanır. 5 kullanımda biter.", "tuzak", 0.45, 0.3, false, 20, 0.5],
	"barikat3": ["Taş Barikat", 5, {"tas": 8, "demir": 2}, "Taş ve demirle örülmüş duvar. Sağlam engel.", "barikat", 0.62, 0.25, true, 20, 0.5],
	"kapan": ["Ayı Kapanı", 4, {"demir": 3, "civi": 2}, "Basan zombiyi 5 saniye kilitler. Bir kez çalışır.", "kapan", 0.4, 0.4, false, 10, 0.5],
	"alarm": ["Teneke Alarm", 2, {"bosKonserve": 3, "civi": 1}, "Zombi geçince şangırdar ve seni uyarır.", "alarm", 0.5, 0.25, false, 10, 0.5],
	"bed": ["Yatak", 2, {"odun": 6, "kumas": 4}, "Yanına gel, UYU: geceyi geçirir, canını ve enerjini doldurur.", "bed", 0.45, 0.98, true, 1, 0.5],
	"chest": ["Sandık", 3, {"kalas": 6, "civi": 4}, "Eşya depola. Yanına gel, AÇ.", "chest", 0.48, 0.33, true, 1, 0.5],
	"garden": ["Bostan", 3, {"odun": 6, "su": 2}, "Tohum ek, zamanla sebze yetişir. Dokunarak ek ve topla.", "garden", 0.8, 0.6, true, 2, 0.5],
	"collector": ["Yağmur Toplayıcı", 2, {"odun": 4, "demir": 2, "kumas": 1}, "Zamanla temiz su biriktirir. Dokunarak su al.", "collector", 0.6, 0.6, true, 2, 0.5],
	"kumes": ["Kümes", 3, {"odun": 8, "dal": 4, "kumas": 2}, "Tavukların evi. Tavuk yakala, kümese koy, yem ver: her sabah yumurta verir.", "", 0.65, 0.5, true, 1, 0.5],
	"chest2": ["Geliştirilmiş Sandık", 4, {"kontrplak": 4, "civi": 6}, "Evin içine kur. 80 çeşit eşya alır.", "chest2", 0.5, 0.33, true, 1, 0.5],
	"istahta": ["İş Tahtası", 2, {"odun": 6, "civi": 4, "kumas": 1}, "Evinin yakınına kur. İnsanlar üssünü bulur, onlara iş verirsin.", "isTahta", 0.95, 0.25, true, 1, 0.5],
	"bench": ["Üretim Masası", 3, {"odun": 6, "tas": 4, "demir": 3}, "Yanında demir/çelik aletler ve buhar silahları yapılır.", "bench", 0.7, 0.35, true, 1, 0.5],
}
const IC_MOD := {"bed": 1, "chest": 1, "chest2": 1, "bench": 2}   # 1 = yalnız evin içi, 2 = içeri/dışarı
const ODA_M := Vector2(-30.0, -30.0)
const ODA_BS := [Vector2(4.4, 3.8), Vector2(5.4, 4.6), Vector2(6.4, 5.2)]
const EV_YARI := [Vector2(1.45, 1.3), Vector2(1.85, 1.65), Vector2(2.15, 1.9)]
const YUKSELT := {
	1: ["Kulübeye Yükselt", 4, {"odun": 20, "tas": 8}, "Barakayı kütük kulübeye çevirir, içi büyür."],
	2: ["Taş Eve Yükselt", 6, {"tas": 30, "demir": 10, "odun": 10}, "Sağlam taş ev. +20 maksimum can."],
}
var ODA_B: Vector2 = ODA_BS[0]
const SIRA := ["home", "istahta", "kumes", "fire", "bed", "chest", "chest2", "garden", "collector", "fence", "alarm", "barikat", "barikat3", "tuzak", "kapan", "bench"]

var o: Node3D
var yapilar: Array = []   # {k,x,z,r,node,kul}
var aktif := ""
var manuel := false
var man_x := 0.0
var man_z := 0.0
var rot := 0.0
var hayalet: MeshInstance3D
var gx := 0.0
var gz := 0.0
var gecerli := false
var _renk_ok := ""
var bar: HBoxContainer
var _isik_t := 0.0


func kur(oyun: Node3D) -> void:
	o = oyun
	layer = 28
	process_mode = Node.PROCESS_MODE_ALWAYS
	is_yon = preload("res://kodlar/insaat.gd").new()
	add_child(is_yon)
	is_yon.kur(o, self)
	yer_yon = preload("res://kodlar/yer_sec.gd").new()
	o.add_child(yer_yon)
	yer_yon.kur(o, self)
	_yarim_is.call_deferred()
	_sandik_kur()
	bar = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	bar.anchor_left = 0.0
	bar.anchor_right = 1.0
	bar.anchor_top = 1.0
	bar.anchor_bottom = 1.0
	bar.offset_left = 20
	bar.offset_right = -20
	bar.offset_top = -284
	bar.offset_bottom = -234
	for t in [["Döndür", "d"], ["Kur", "k"], ["İptal", "i"]]:
		var b := UI.tahta_dugme(t[0], t[1] == "k", 52, 17)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(_dugme.bind(t[1]))
		bar.add_child(b)
	bar.visible = false
	add_child(bar)
	call_deferred("tavuk_doldur")


func say(k: String) -> int:
	var n := 0
	for y in yapilar:
		if y.k == k and (IC_MOD.get(k, 0) != 2 or y.ic == o.ic):
			n += 1
	return n


func var_mi(req: Dictionary) -> bool:
	for id in req:
		if int(o.envanter.get(id, 0)) < int(req[id]):
			return false
	return true


func masa_yakin() -> bool:
	for y in yapilar:
		if y.k == "bench" and y.ic == o.ic and Vector2(y.x - o.px, y.z - o.pz).length() < (3.6 if o.ic else 7.0):
			return true
	return false


func basla(k: String) -> void:
	aktif = k
	manuel = false
	rot = atan2(o.fz, o.fx) + PI / 2.0
	rot = snappedf(rot, PI / 4.0)
	bar.visible = true
	if hayalet == null:
		hayalet = MeshInstance3D.new()
		o.add_child(hayalet)
	hayalet.visible = true
	_renk_ok = ""
	_guncelle()


## Ekrana dokunulan/sürüklenen yere hayaleti taşır (web: build.manual). Parmağın biraz üstüne koyar.
func dokun(pos: Vector2) -> void:
	var cam: Camera3D = o.cam
	if cam == null:
		return
	var p2 := pos - Vector2(0, 56)
	var ro := cam.project_ray_origin(p2)
	var rd := cam.project_ray_normal(p2)
	var h = Plane(Vector3.UP, 0.0).intersects_ray(ro, rd)
	if h == null:
		return
	var v: Vector3 = h
	if Vector2(v.x - o.px, v.z - o.pz).length() > 9.0:
		var d := Vector2(v.x - o.px, v.z - o.pz).normalized() * 9.0
		v.x = o.px + d.x
		v.z = o.pz + d.y
	manuel = true
	man_x = v.x
	man_z = v.z
	_guncelle()


func iptal() -> void:
	aktif = ""
	yer_yon.kapat()
	bar.visible = false
	if hayalet != null:
		hayalet.visible = false


func _dugme(t: String) -> void:
	if aktif == "":
		return
	if t == "d":
		rot = fposmod(rot + PI / 4.0, TAU)
		_guncelle()
	elif t == "i":
		iptal()
	elif t == "k":
		_onayla()


func _kapsam(k: String, x: float, z: float, r: float, sev := 0) -> Array:
	## yapının kapladığı ızgara hücreleri (0.5 m)
	var Y: Array = YAPILAR[k]
	var hx: float = Y[5]
	var hz: float = Y[6]
	if k == "home":
		hx = EV_YARI[sev].x
		hz = EV_YARI[sev].y
	elif k == "garden":
		hx = BOSTAN_YARI[sev].x
		hz = BOSTAN_YARI[sev].y
	var c := cos(r)
	var s := sin(r)
	var liste: Array = []
	var rad := maxf(hx, hz) + 0.3
	for j in range(floori((z - rad) * 2.0), ceili((z + rad) * 2.0)):
		for i in range(floori((x - rad) * 2.0), ceili((x + rad) * 2.0)):
			var dx := (i + 0.5) / 2.0 - x
			var dz := (j + 0.5) / 2.0 - z
			# yerel koordinat: model X ekseni uzun, Y-dönüşü Basis(UP, r)
			var lx := dx * c - dz * s
			var lz := dx * s + dz * c
			if absf(lx) <= hx and absf(lz) <= hz:
				liste.append(Vector2i(i, j))
	if liste.is_empty():
		liste.append(Vector2i(floori(x * 2.0), floori(z * 2.0)))
	return liste


func _ic_uygun(k: String, x: float, z: float, r: float) -> bool:
	var Y: Array = YAPILAR[k]
	var hx: float = Y[5]
	var hz: float = Y[6]
	var c := absf(cos(r))
	var s := absf(sin(r))
	var ex := hx * c + hz * s
	var ez := hx * s + hz * c
	if absf(x - ODA_M.x) + ex > ODA_B.x / 2.0 - 0.1 or absf(z - ODA_M.y) + ez > ODA_B.y / 2.0 - 0.1:
		return false
	if not yer_yon.acik and Vector2(x - o.px, z - o.pz).length() < 0.5:
		return false
	if Vector2(x - ODA_M.x, z - (ODA_M.y + ODA_B.y / 2.0)).length() < 1.3:
		return false
	for y in yapilar:
		if y.ic and Vector2(y.x - x, y.z - z).length() < maxf(hx, hz) + maxf(YAPILAR[y.k][5], YAPILAR[y.k][6]) - 0.15:
			return false
	return true


func ic_carp(x: float, z: float) -> bool:
	## oda içi: bölmeler yürümeyi engeller
	for y in yapilar:
		if not y.ic or not YAPILAR[y.k][7]:
			continue
		var Y: Array = YAPILAR[y.k]
		var dx: float = x - y.x
		var dz: float = z - y.z
		var c := cos(y.r)
		var s := sin(y.r)
		var lx := dx * c - dz * s
		var lz := dx * s + dz * c
		if absf(lx) < float(Y[5]) + 0.22 and absf(lz) < float(Y[6]) + 0.22:
			return true
	return false


func _uygun(k: String, x: float, z: float, r: float) -> bool:
	var mod: int = IC_MOD.get(k, 0)
	if o.ic:
		if mod == 0:
			return false
		return _ic_uygun(k, x, z, r)
	if mod == 1:
		return false
	var secim: bool = yer_yon.acik   # yer seçerken karakter engel değil: işe başlarken kenara çekilir
	if not secim and Vector2(x - o.px, z - o.pz).length() < 0.7:
		return false
	if k == "istahta" and (ev() == null or Vector2(ev().x - x, ev().z - z).length() > 9.0):
		return false
	for h in _kapsam(k, x, z, r):
		if h.x < 0 or h.y < 0 or h.x >= o.R2 or h.y >= o.R2:
			return false
		if hucre_dolu(h) or yapi_var(h):
			return false
		# oyuncunun durduğu yere sert yapı kurulmasın: duvarın içinde kalıyordu
		if not secim and YAPILAR[k][7] and absf((h.x + 0.5) / 2.0 - o.px) < 0.6 and absf((h.y + 0.5) / 2.0 - o.pz) < 0.6:
			return false
	for y in yapilar:
		if y.k == k and Vector2(y.x - x, y.z - z).length() < 0.4 and absf(angle_difference(y.r, r)) < 0.1:
			return false
	for q in o.zombi_yon.liste:
		if Vector2(q.x - x, q.z - z).length() < 0.8:
			return false
	return true


func _guncelle() -> void:
	if aktif == "":
		return
	var Y: Array = YAPILAR[aktif]
	var st: float = Y[9]
	var ileri := 1.2 if o.ic else (maxf(1.7, Vector2(Y[5], Y[6]).length() + 0.45) if Y[7] else 1.7)
	if o.ic:
		st = 0.25
	if manuel and Vector2(o.joy_dx, o.joy_dy).length() > 0.15:
		manuel = false
	if manuel:
		gx = snappedf(man_x, st)
		gz = snappedf(man_z, st)
	else:
		gx = snappedf(o.px + o.fx * ileri, st)
		gz = snappedf(o.pz + o.fz * ileri, st)
	gecerli = _uygun(aktif, gx, gz, rot) and var_mi(Y[2]) and say(aktif) < int(Y[8])
	var anahtar := "%s|%s" % [aktif, gecerli]
	if anahtar != _renk_ok and not yer_yon.acik:
		_renk_ok = anahtar
		hayalet.mesh = Modeller.mesh(Y[4] if Y[4] != "" else "bench", false, Color(0.6, 1.0, 0.6) if gecerli else Color(1.0, 0.45, 0.4), 0.35)
	hayalet.transform = Transform3D(Basis(Vector3.UP, rot), Vector3(gx, 0.02, gz))


func hucre_dolu(h: Vector2i) -> bool:
	return h.x < 0 or h.y < 0 or h.x >= o.R2 or h.y >= o.R2 or o.engel[h.y * o.R2 + h.x] != 0 or o.suda_mi((h.x + 0.5) / 2.0, (h.y + 0.5) / 2.0) or (o.nehir_yon != null and o.nehir_yon.var_mi and o.nehir_yon.su_icinde((h.x + 0.5) / 2.0, (h.y + 0.5) / 2.0))


## Üstünden yürünen yapılar (ateş, kapan, alarm…) engel haritasında yok; üstlerine bir şey kurulmasın.
func yapi_var(h: Vector2i) -> bool:
	var p := Vector2((h.x + 0.5) / 2.0, (h.y + 0.5) / 2.0)
	for y in yapilar:
		var Y: Array = YAPILAR[y.k]
		if y.ic or Y[7] or absf(y.x - p.x) > 1.5 or absf(y.z - p.y) > 1.5:
			continue
		var f := (p - Vector2(y.x, y.z)).rotated(float(y.r))
		if absf(f.x) <= Y[5] and absf(f.y) <= Y[6]:
			return true
	return false


## Neden kurulamıyor? Boşsa kurulur.
func neden() -> String:
	if aktif == "" or gecerli:
		return ""
	var Y: Array = YAPILAR[aktif]
	var mod: int = IC_MOD.get(aktif, 0)
	if mod == 1 and not o.ic:
		return "Bunu evin içine kurmalısın"
	if o.ic and mod == 0:
		return "Bunu dışarıya kurmalısın"
	if say(aktif) >= int(Y[8]):
		return "En fazla %d tane kurulabilir" % int(Y[8])
	if not var_mi(Y[2]):
		return "Malzeme yetmiyor"
	if aktif == "istahta" and (ev() == null or Vector2(ev().x - gx, ev().z - gz).length() > 9.0):
		return "Evinin yanına kurmalısın"
	if o.ic:
		return "Oda dar: duvardan, kapıdan ve eşyadan uzak tut"
	for h in _kapsam(aktif, gx, gz, rot):
		if hucre_dolu(h) or yapi_var(h):
			return "Kırmızı karelerde bir şey var, kaydır"
	for q in o.zombi_yon.liste:
		if Vector2(q.x - gx, q.z - gz).length() < 0.8:
			return "Orada zombi var"
	return "Burada zaten bir yapı var"


## Uzakta (ya da başka bölgede) unutulan yarım iş yeni kurmayı engellemesin: sökülür, malzemesi geri gelir
func _uzak_isi_sok() -> bool:
	var q: Dictionary = o._bayrak.get("ins", insaat)
	if q.has("sv") or (str(q.get("b", o.bolge)) == o.bolge and bool(q.get("ic", false)) == bool(o.ic) and Vector2(float(q.x) - o.px, float(q.z) - o.pz).length() < 20.0):
		return false
	var Y: Array = YAPILAR[str(q.k)]
	for id in Y[2]:
		o.envanter[id] = int(o.envanter.get(id, 0)) + int(Y[2][id])
	is_yon.temizle()
	insaat = {}
	o._bayrak.erase("ins")
	o.ipucu("Yarım kalan %s söküldü, malzemesi geri geldi." % str(Y[0]))
	return true


func _onayla() -> void:
	if not gecerli:
		var Y: Array = YAPILAR[aktif]
		if IC_MOD.get(aktif, 0) == 1 and not o.ic:
			o.ipucu("Bunu evin içine kurmalısın.")
		elif o.ic and IC_MOD.get(aktif, 0) == 0:
			o.ipucu("Bunu dışarıya kurmalısın.")
		elif say(aktif) >= int(Y[8]):
			o.ipucu("En fazla %d tane kurulabilir." % int(Y[8]))
		elif not var_mi(Y[2]):
			o.ipucu("Malzeme yetmiyor.")
		else:
			o.ipucu("Buraya kurulamaz.")
		return
	if (not insaat.is_empty() or o._bayrak.has("ins")) and not _uzak_isi_sok():
		o.ipucu("Önce yarım kalan işi bitir: %s." % str(YAPILAR[str(o._bayrak.get("ins", insaat).k)][0]))
		return
	var k := aktif
	var Y2: Array = YAPILAR[k]
	for id in Y2[2]:
		o.envanter[id] -= int(Y2[2][id])
		if o.envanter[id] <= 0:
			o.envanter.erase(id)
	insaat = {"k": k, "x": gx, "z": gz, "r": rot, "t": 0.0, "s": INSAAT_SURE.get(k, 8.0), "ic": o.ic, "b": o.bolge}
	o._bayrak["ins"] = insaat
	iptal()
	is_yon.basla(insaat)


## Kayıtta yarım kalmış inşaat varsa sürdür
func _yarim_is() -> void:
	var y = o._bayrak.get("ins")
	if y is Dictionary and YAPILAR.has(str(y.get("k", ""))) and str(y.get("b", "")) == o.bolge:
		insaat = y
		is_yon.basla(y)


func model_ad(k: String, sev := 0) -> String:
	return "yeniKumes" if k == "kumes" else ("home_%d" % sev if k == "home" else (BOSTAN_MESH[bostan_sev] if k == "garden" else str(YAPILAR[k][4])))


## Yeni yapı oyuncuyu çit ya da kaya ile arasındaki dar köşeye kapattıysa açık tarafa al
func _kapali_kaldi() -> void:
	if o.ic:
		return
	var cep := _bolge_say(Vector2i(floori(o.px * 2.0), floori(o.pz * 2.0)))
	if cep.size() >= 600:
		return
	for i in range(1, 500):
		var p := Vector2(o.px, o.pz) + Vector2.from_angle(i * 0.7) * (0.3 + i * 0.03)
		var h := Vector2i(floori(p.x * 2.0), floori(p.y * 2.0))
		if not cep.has(h) and o.bos_mu(p.x, p.y, 0.28) and not o.suda_mi(p.x, p.y) and _bolge_say(h).size() >= 600:
			o.isinla(p.x, p.y)
			return


## h'den yürünerek varılan hücreler (600'de durur)
func _bolge_say(h: Vector2i) -> Dictionary:
	var g := {h: 1}
	var sira: Array = [h]
	while not sira.is_empty() and g.size() < 600:
		var c: Vector2i = sira.pop_front()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if not g.has(n) and o.bos_mu(n.x * 0.5 + 0.25, n.y * 0.5 + 0.25, 0.24):
				g[n] = 1
				sira.append(n)
	return g


func _insaat_bitir(b: Dictionary) -> void:
	var k: String = b.k
	if b.has("sv"):
		if k == "garden":
			_bostan_buyut(int(b.sv))
		else:
			_ev_buyut(int(b.sv))
		if not o.ic and not o.bos_mu(o.px, o.pz, 0.28):
			o._serbest_yer()
		_kapali_kaldi()
		return
	yerlestir(k, b.x, b.z, b.r, 0 if (k == "home" or k == "kumes") else 5, b.ic)
	if not o.ic and not o.bos_mu(o.px, o.pz, 0.28):
		o._serbest_yer()   # inşaat sürerken içine yürüdüyse dışarı al
	_kapali_kaldi()
	if k == "bed":
		for hy in yapilar:
			if hy.k == "home":
				o._bayrak["ev"] = {"b": o.bolge, "x": float(hy.x), "z": float(hy.z), "s": int(hy.kul)}
				break
	if k == "home":
		o.us_yon.ev_kuruldu()
		if not o._bayrak.has("usIp"):
			o._bayrak["usIp"] = 1
			o.ipucu("Evin yanına İş Tahtası kurarsan insanlar seni bulabilir.")
	o.xp_ekle(4)
	Ses.cal("place", 0.9)
	_guncelle()
	var Y2: Array = YAPILAR[k]
	if not var_mi(Y2[2]) or say(k) >= int(Y2[8]):
		iptal()


func yerlestir(k: String, x: float, z: float, r: float, kul := 5, ic := false) -> void:
	var Y: Array = YAPILAR[k]
	var mi := MeshInstance3D.new()
	var emit := 0.0
	if k == "kumes":
		mi.mesh = null
	var sev := clampi(int(kul), 0, 2) if k == "home" else 0
	mi.mesh = Modeller.mesh("yeniKumes", false, Color(1, 1, 1), 0.0) if k == "kumes" else Modeller.mesh("home_%d" % sev if k == "home" else (BOSTAN_MESH[bostan_sev] if k == "garden" else Y[4]), false, Color(0.75, 0.78, 0.85) if k == "barikat3" else Color(1, 1, 1), emit)
	mi.transform = Transform3D(Basis(Vector3.UP, r), Vector3(x, 0.0, z))
	o.add_child(mi)
	if not ic:
		Modeller.golge_ek(mi, "yeniKumes" if k == "kumes" else ("home_%d" % sev if k == "home" else (BOSTAN_MESH[bostan_sev] if k == "garden" else str(Y[4]))))
	var y := {"k": k, "x": x, "z": z, "r": r, "node": mi, "kul": float(kul), "cd": 0.0, "dep": {}, "ic": ic}
	if k == "collector":
		y.kul = 0.0
	if k == "fire":
		var fm := preload("res://kodlar/ates.gd").new()
		fm.position = Vector3(0, 0.15, 0)
		fm.add_to_group("alev")
		mi.add_child(fm)
	if Y[7] and not ic:
		_bitki(k, sev, x, z, r)
		for h in _kapsam(k, x, z, r, bostan_sev if k == "garden" else sev):
			if h.x >= 0 and h.y >= 0 and h.x < o.R2 and h.y < o.R2:
				o.engel[h.y * o.R2 + h.x] = 1
	if k == "home":
		y.kul = float(sev)
		ODA_B = ODA_BS[sev]
	yapilar.append(y)


func _bitki(k: String, sev: int, x: float, z: float, r: float) -> void:
	var b: Vector2 = EV_YARI[sev] if k == "home" else (BOSTAN_YARI[bostan_sev] if k == "garden" else Vector2(YAPILAR[k][5], YAPILAR[k][6]))
	o.bitki_temizle.call_deferred(x, z, r, b.x, b.y)


func atesler() -> Array:
	var l: Array = []
	for y in yapilar:
		if y.k == "fire":
			l.append([y.x, y.z])
	return l


func en_yakin():
	var best = null
	var bd := 2.2
	var hb := 1.3
	for h in tavuklar:
		var dh := Vector2(h.x - o.px, h.z - o.pz).length()
		if dh < hb and not o.ic:
			hb = dh
			best = {"k": "tavuk", "h": h, "x": h.x, "z": h.z}
	if best != null:
		return best
	for y in yapilar:
		if BHP.has(y.k) and float(y.dep.get("hp", float(BHP[y.k]) * _hp_kat())) < float(BHP[y.k]) * _hp_kat() - 0.5 and not y.ic:
			var dt2 := Vector2(y.x - o.px, y.z - o.pz).length()
			if dt2 < 1.6 and dt2 < bd:
				bd = dt2
				best = y
			continue
		if not (y.k in ["bed", "chest", "chest2", "garden", "collector", "home", "kumes", "istahta"]):
			continue
		if y.ic != o.ic:
			continue
		var d := Vector2(y.x - o.px, y.z - o.pz).length()
		if y.k == str(insaat.get("k", "")) and insaat.has("sv"):
			continue       # büyütülürken içeri girilmez
		if y.k == "home":
			d -= EV_YARI[clampi(int(y.kul), 0, 2)].y - 0.6
		if d < bd:
			bd = d
			best = y
	if o.ic:
		var kx := ODA_M.x
		var kz := ODA_M.y + ODA_B.y / 2.0 - 0.3
		if Vector2(kx - o.px, kz - o.pz).length() < 1.7:
			return {"k": "kapi", "x": kx, "z": kz}
	return best


func kullan(y: Dictionary) -> void:
	if y.k == "tavuk":
		_tavuk_yakala(y.h)
	elif y.k == "kumes":
		_kumes_kullan(y)
	elif y.k == "home":
		gir()
	elif y.k == "kapi":
		cik()
	elif BHP.has(y.k):
		var nd: String = RTAMIR[y.k]
		var bedava: bool = Oturum.meslek_id() == "ins" and o.jlv() >= 3
		if not bedava and int(o.envanter.get(nd, 0)) <= 0:
			o.ipucu("Tamir için 1 %s lazım." % str(o.ESYALAR.get(nd, [nd])[0]).to_lower())
			return
		if not bedava:
			o.envanter[nd] = int(o.envanter[nd]) - 1
			if o.envanter[nd] <= 0:
				o.envanter.erase(nd)
		o.jadd("ins", 1)
		y.dep["hp"] = BHP[y.k] * _hp_kat()
		y.node.scale.y = 1.0
		Ses.cal("craft", 0.8)
		o.ipucu("%s tamir edildi." % YAD[y.k])
	elif y.k == "istahta":
		o.us_yon.ac()
	elif y.k == "bed":
		_uyu(y)
	elif y.k == "garden":
		_bostan(y)
	elif y.k == "collector":
		var n := int(y.kul)
		if n <= 0:
			o.ipucu("Henüz su birikmedi.")
		else:
			var got: int = o.ver("su", n, o.px, o.pz)
			y.kul -= got
			o.ipucu("+%d su" % got)
	else:
		_sandik_ac(y)


const OLGUN := 150.0
const BHP := {"fence": 35.0, "barikat": 130.0, "barikat3": 650.0}
func _hp_kat() -> float:
	return 1.5 if (Oturum.meslek_id() == "ins" and o.jlv() >= 2) else 1.0


const RTAMIR := {"fence": "odun", "barikat": "kalas", "barikat3": "tas"}
const YAD := {"fence": "Çit", "barikat": "Barikat", "barikat3": "Taş barikat"}


const BOSTAN_SLOT := [1, 4, 10]
const BOSTAN_HIZ := [1.0, 1.5, 2.0]
const BOSTAN_YARI := [Vector2(0.8, 0.6), Vector2(0.91, 0.71), Vector2(0.95, 0.75)]
const BOSTAN_MESH := ["garden", "garden2", "garden3"]
const BOSTAN_UP := {
	1: ["Bostan · 2. Seviye", 4, {"odun": 8, "civi": 4, "su": 3}, "Çitle çevrili bostan. 4 tohum yeri, daha hızlı büyür."],
	2: ["Bostan · 3. Seviye", 5, {"kalas": 6, "demir": 3, "su": 5}, "Sulama variliyle bostan. 10 tohum yeri, en hızlı büyüme."],
}
var bostan_sev := 0


func _slotlar(y: Dictionary) -> Array:
	var sl: Array = y.dep.get("sl", [])
	while sl.size() < BOSTAN_SLOT[bostan_sev]:
		sl.append(-1.0)
	y.dep["sl"] = sl
	return sl


func _bostan(y: Dictionary) -> void:
	var sl := _slotlar(y)
	var topla := 0
	var ekilen := 0
	for i in sl.size():
		if float(sl[i]) >= OLGUN:
			topla += 1
			sl[i] = -1.0
	if topla > 0:
		var n := topla * (3 if Oturum.meslek_id() == "cif" else 2) + (1 if (Oturum.meslek_id() == "cif" and o.jlv() >= 3) else 0)
		o.ver("sebze", n, o.px, o.pz)
		o.jadd("cif", topla)
		o.xp_ekle(3 * topla)
		Ses.cal("pick", 0.8)
	for i in sl.size():
		if float(sl[i]) < 0.0 and int(o.envanter.get("tohum", 0)) > 0:
			o.envanter["tohum"] -= 1
			if o.envanter["tohum"] <= 0:
				o.envanter.erase("tohum")
			sl[i] = 0.0
			ekilen += 1
	if topla > 0 or ekilen > 0:
		o.ipucu("%s%s" % ["+%d sebze. " % (topla * (3 if Oturum.meslek_id() == "cif" else 2)) if topla > 0 else "", "%d tohum ekildi." % ekilen if ekilen > 0 else ""])
	elif int(o.envanter.get("tohum", 0)) <= 0 and sl.all(func(v): return float(v) < 0.0):
		o.ipucu("Tohum lazım. Sebzeden tohum ayıkla (Üretim).")
	else:
		var en := 0.0
		for v in sl:
			en = maxf(en, float(v))
		o.ipucu("Henüz olgunlaşmadı (%%%d)." % int(en / OLGUN * 100.0))


## Bostanı büyüt: yanındaki bostan parça parça genişler (insaat.gd). hemen=true: test
func bostan_yukselt(sev: int, hemen := false) -> void:
	if bostan_sev != sev - 1 or not BOSTAN_UP.has(sev):
		return
	var U: Array = BOSTAN_UP[sev]
	var vm := false
	var yer = null
	for y in yapilar:
		if y.k == "garden":
			vm = true
			if yer == null or Vector2(y.x - o.px, y.z - o.pz).length() < Vector2(yer.x - o.px, yer.z - o.pz).length():
				yer = y
	if not hemen and vm:
		if (not insaat.is_empty() or o._bayrak.has("ins")) and not _uzak_isi_sok():
			o.ipucu("Önce yarım kalan işi bitir.")
			return
		if o.ic or Vector2(yer.x - o.px, yer.z - o.pz).length() > 12.0:
			o.ipucu("Bostanın yanına git, orada büyütülür.")
			return
	if not vm or o.lvl < int(U[1]) or not var_mi(U[2]):
		o.ipucu("Malzeme ya da seviye yetmiyor.")
		return
	for id in U[2]:
		o.envanter[id] -= int(U[2][id])
		if o.envanter[id] <= 0:
			o.envanter.erase(id)
	if not hemen:
		insaat = {"k": "garden", "sv": sev, "x": float(yer.x), "z": float(yer.z), "r": float(yer.r), "t": 0.0, "s": 8.0 if sev == 1 else 11.0, "ic": false, "b": o.bolge}
		o._bayrak["ins"] = insaat
		is_yon.basla(insaat)
		return
	_bostan_buyut(sev)


func _bostan_buyut(sev: int) -> void:
	bostan_sev = sev
	for y in yapilar:
		if y.k == "garden":
			for h in _kapsam("garden", y.x, y.z, y.r, sev - 1):
				if h.x >= 0 and h.y >= 0 and h.x < o.R2 and h.y < o.R2:
					o.engel[h.y * o.R2 + h.x] = 0
			y.node.mesh = Modeller.mesh(BOSTAN_MESH[sev], false, Color(1, 1, 1), 0.0)
			for h in _kapsam("garden", y.x, y.z, y.r, sev):
				if h.x >= 0 and h.y >= 0 and h.x < o.R2 and h.y < o.R2:
					o.engel[h.y * o.R2 + h.x] = 1
			_slotlar(y)
			if y.has("spn"):
				for n in y.spn:
					n.queue_free()
				y.erase("spn")
	o.xp_ekle(8)
	Ses.cal("place", 1.0)
	o.hud.duyur("Bostan", "Bostanın büyüdü.", 2.5)


var oda: Node3D


func _kutu(p: Vector3, b: Vector3, renk: Color) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = b
	mi.mesh = bm
	mi.material_override = Modeller.mat(false, false, renk)   # gece karanlıkta parlamasın
	mi.position = p
	oda.add_child(mi)


## Oyuncunun evi, yeni görünüm: tahta duvar, parke, pencere, raf, kilim (süsler duvarda ya da yerde düz; yapıları engellemez)
var cam_m: ShaderMaterial     # pencere camı: dışarıdaki saate göre


## Pencereden görünen gökyüzü: gece lacivert, şafakta turuncu, gündüz açık
func cam_isigi() -> void:
	if cam_m == null:
		return
	var n: float = o._gece()
	var t: float = o.tod
	var dk := sin((t - 0.56) / 0.24 * PI) if t > 0.56 and t < 0.8 else (sin(t / 0.12 * PI) if t < 0.12 else 0.0)
	var c := Color(1, 1, 1).lerp(Color(0.16, 0.24, 0.42), n).lerp(Color(1.15, 0.78, 0.5), dk * 0.7)
	cam_m.set_shader_parameter("tint", Vector3(c.r, c.g, c.b))
	cam_m.set_shader_parameter("emit", lerpf(0.4, 0.16, n))


func _oda_yeni() -> void:
	var KT := preload("res://kodlar/kutu.gd")
	var w := ODA_B.x
	var d := ODA_B.y
	var kok := Vector3(ODA_M.x - w / 2.0, 0, ODA_M.y - d / 2.0)
	var z = KT.new()
	z.kutu(Vector3(0, -0.1, 0), Vector3(w, 0, d + 0.2), Color.WHITE)
	z.ekle(oda, KT.malzeme({"mz_desen": 1, "mz_r1": Color("#94683f"), "mz_r2": Color("#7a5534"), "mz_yik": 0.2, "mz_kok": kok, "mz_oda": Vector2(w, d)}), kok)
	var kr2 = KT.new()   # evin çevresi: dışarının puslu görüntüsü (harita dışı yeşil düzlük görünmesin)
	kr2.kutu(Vector3(-22, -0.035, -22), Vector3(w + 22, -0.03, d + 22), Color(0.05, 0.046, 0.044))
	kr2.ekle(oda, o.ic_arka.mat, kok)
	var k = KT.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var th := [Color("#8a6440"), Color("#7d5938"), Color("#956e48"), Color("#815f3d")]
	var h := 2.2
	for s in ["a", "s", "r"]:
		k.cerceve(s, -0.2 if s != "r" else w, -0.2 if s == "a" else 0.0, w + 0.2 if s == "a" else (0.0 if s == "s" else w + 0.2), 0.0 if s == "a" else d)
		var uz: float = k.en()
		k.b(0, 0, 0, uz, h, 0.165, Color("#4a3322"))
		var y := 0.0
		var i := 0
		while y < h:   # yatay kalaslar
			var bol := uz * rng.randf_range(0.3, 0.7)
			k.b(0, y, 0, bol - 0.01, y + 0.235, 0.2 - (i % 2) * 0.012, th[rng.randi() % 4])
			k.b(bol, y, 0, uz, y + 0.235, 0.2 - (i % 2) * 0.012, th[rng.randi() % 4])
			k.b(0, y + 0.235, 0, uz, y + 0.25, 0.186, Color("#4a3322"))
			y += 0.25
			i += 1
		for u in [0.0, uz - 0.14]:
			k.b(u, 0, 0.12, u + 0.14, h + 0.08, 0.24, Color("#6a4a2e"))
	var kr := Color("#6a4a2e")
	k.kutu(Vector3(-0.2, 0, d), Vector3(w / 2.0 - 0.6, 0.3, d + 0.2), kr)
	k.kutu(Vector3(w / 2.0 + 0.6, 0, d), Vector3(w + 0.2, 0.3, d + 0.2), kr)
	k.kutu(Vector3(w / 2.0 - 0.5, 0, d - 0.55), Vector3(w / 2.0 + 0.5, 0.015, d - 0.05), Color("#7a6a4a"))
	k.cerceve("a", 0, 0, w, d)
	var m := w * 0.5
	for q in [[m - 0.57, 0.93, m + 0.57, 1.0], [m - 0.57, 1.8, m + 0.57, 1.87], [m - 0.57, 0.93, m - 0.5, 1.87], [m + 0.5, 0.93, m + 0.57, 1.87], [m - 0.03, 0.95, m + 0.03, 1.85], [m - 0.55, 1.38, m + 0.55, 1.42]]:
		k.b(q[0], q[1], 0, q[2], q[3], 0.07, Color("#c0a07a"))
	for q in [[m - 0.8, m - 0.5], [m + 0.5, m + 0.8]]:
		for p in 3:
			k.b(q[0] + p * 0.1, 0.85, 0.05 + (p % 2) * 0.02, q[0] + p * 0.1 + 0.1, 1.95, 0.09 + (p % 2) * 0.02, Color("#a8564a").darkened(0.08 * (p % 2)))
	k.b(m - 0.85, 1.95, 0.04, m + 0.85, 2.0, 0.1, Color("#4a3322"))
	# duvarda asılı fener ve balta
	k.b(m - 1.35, 1.25, 0, m - 1.3, 1.7, 0.05, Color("#8a6440"))
	k.b(m - 1.42, 1.58, 0, m - 1.23, 1.74, 0.06, Color("#9aa0a0"))
	k.b(m + 1.15, 1.2, 0.02, m + 1.33, 1.5, 0.18, Color("#c9a94a"))
	k.b(m + 1.18, 1.5, 0.05, m + 1.3, 1.62, 0.15, Color("#4a4644"))
	# kilim
	var a := Color("#7f3f36")
	k.kutu(Vector3(m - 0.95, 0, d * 0.42), Vector3(m + 0.95, 0.012, d * 0.42 + 1.2), a.darkened(0.25))
	k.kutu(Vector3(m - 0.85, 0.012, d * 0.42 + 0.1), Vector3(m + 0.85, 0.016, d * 0.42 + 1.1), a)
	for q in 5:
		k.kutu(Vector3(m - 0.7 + q * 0.3, 0.016, d * 0.42 + 0.45), Vector3(m - 0.5 + q * 0.3, 0.02, d * 0.42 + 0.75), Color("#c9b07a"))
	k.ekle(oda, KT.malzeme({"mz_nokta": 0.16}), kok)
	var p2 = KT.new()
	p2.cerceve("a", 0, 0, w, d)
	p2.b(m - 0.5, 1.0, 0, m + 0.5, 1.8, 0.02, Color("#b9cdd2"))
	cam_m = KT.malzeme({}, false, Color.WHITE, 0.4)
	p2.ekle(oda, cam_m, kok)


func _oda_kur() -> void:
	if oda != null:
		return
	oda = Node3D.new()
	o.add_child(oda)
	if preload("res://kodlar/gorunum.gd").yeni_mi():
		_oda_yeni()
		return
	var w := ODA_B.x
	var d := ODA_B.y
	var cx := ODA_M.x
	var cz := ODA_M.y
	_kutu(Vector3(cx, -0.05, cz), Vector3(w + 0.6, 0.1, d + 0.6), Color("#6b4a2b"))
	var dv := Color("#9a7448")
	_kutu(Vector3(cx, 0.5, cz - d / 2.0 - 0.1), Vector3(w + 0.6, 1.0, 0.2), dv)
	_kutu(Vector3(cx - w / 2.0 - 0.1, 0.5, cz), Vector3(0.2, 1.0, d + 0.6), dv)
	_kutu(Vector3(cx + w / 2.0 + 0.1, 0.5, cz), Vector3(0.2, 1.0, d + 0.6), dv)
	_kutu(Vector3(cx, 0.08, cz + d / 2.0 + 0.1), Vector3(w + 0.6, 0.16, 0.2), dv)
	_kutu(Vector3(cx, 0.01, cz + d / 2.0 - 0.3), Vector3(1.1, 0.04, 0.5), Color("#c9a35c"))


# ---------------- tavuk ve kümes ----------------
var tavuklar: Array = []
var yakalanan := 0
const YEM := {"curuk": 2, "curukBalik": 2, "tohum": 2, "sebze": 3}
const YEM_SINIR := 30


func _tavuk_node() -> Node3D:
	var n := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.mesh = Modeller.mesh("yeniTavuk", false, Color(1, 1, 1), 0.0)
	Modeller.golge_ek(mi, "yeniTavuk")
	mi.scale = Vector3(1.15, 1.15, 1.15)
	n.add_child(mi)
	return n


func tavuk_doldur() -> void:
	if o.bolge.begins_with("hapis"):
		return
	if o.bolge in ["inis", "kurtbeli", "tesis"]:
		return
	var hedef := 3 - yakalanan
	var st: Dictionary = o.veri.start
	var deneme := 0
	while tavuklar.size() < hedef and deneme < 60:
		deneme += 1
		var a := randf() * TAU
		var r := 6.0 + randf() * 10.0
		var x: float = st.x + cos(a) * r
		var z: float = st.z + sin(a) * r
		if o.bos_mu(x, z, 0.4) and not o.suda_mi(x, z):
			var n := _tavuk_node()
			o.add_child(n)
			n.position = Vector3(x, 0, z)
			tavuklar.append({"node": n, "x": x, "z": z, "fx": 0.0, "fz": 1.0, "t": randf() * 3.0, "kos": 0.0, "dx": 0.0, "dz": 0.0})


## Dibine gelen zombiden kaçar
func _zombi_dibinde(h: Dictionary) -> bool:
	for q in o.zombi_yon.liste:
		var f := Vector2(h.x - q.x, h.z - q.z)
		if not q.has("insan") and f.length() < 2.6:
			f = f.normalized().rotated(randf_range(-0.5, 0.5))
			h.dx = f.x
			h.dz = f.y
			Ses.cal("cluck", 0.4)
			return true
	return false


func _tavuk_kare(dt: float) -> void:
	var gizli: bool = o.egiliyor
	for h in tavuklar:
		h.t -= dt
		var d := Vector2(h.x - o.px, h.z - o.pz).length()
		var sp := 0.0
		if h.kos > 0.0:
			h.kos -= dt
			sp = 2.6
		elif randf() < dt * 4.0 and _zombi_dibinde(h):
			h.kos = 1.2
		elif d < 3.0 and not gizli:
			h.dx = (h.x - o.px) / maxf(d, 0.1)
			h.dz = (h.z - o.pz) / maxf(d, 0.1)
			h.kos = 1.0
		elif h.t <= 0.0:
			h.t = 1.0 + randf() * 3.0
			var a := randf() * TAU
			h.dx = cos(a)
			h.dz = sin(a)
			h.kos = 0.0
			sp = 0.0 if randf() < 0.5 else 0.5
			h["yur"] = sp
		if h.kos <= 0.0:
			sp = float(h.get("yur", 0.0)) if h.t > 0.0 else 0.0
		if sp > 0.0:
			var nx: float = h.x + h.dx * sp * dt
			var nz: float = h.z + h.dz * sp * dt
			if o.bos_mu(nx, nz, 0.3) and not o.suda_mi(nx, nz):
				h.x = nx
				h.z = nz
				h.fx = h.dx
				h.fz = h.dz
			else:
				h.dx = -h.dx
				h.dz = -h.dz
		h.node.position = Vector3(h.x, 0, h.z)
		h.node.rotation.y = atan2(h.fx, h.fz)


func _tavuk_yakala(h: Dictionary) -> void:
	var kolay: bool = o.egiliyor or h.kos <= 0.0 and randf() < 0.85
	if not kolay and randf() < 0.55:
		h.kos = 1.6
		h.dx = (h.x - o.px)
		h.dz = (h.z - o.pz)
		var l := maxf(Vector2(h.dx, h.dz).length(), 0.1)
		h.dx /= l
		h.dz /= l
		Ses.cal("swing", 0.6)
		o.ipucu("Kaçtı! Eğilip yavaşça yaklaş.")
		return
	if o.ver("tavuk", 1, h.x, h.z) <= 0:
		return
	o.tut_say("hen")
	h.node.queue_free()
	tavuklar.erase(h)
	yakalanan += 1
	Ses.cal("cluck", 0.9)
	o.xp_ekle(5)
	o.ipucu("Tavuğu yakaladın! Kümese götür.")


func _kumes_kullan(y: Dictionary) -> void:
	var d: Dictionary = y.dep
	var hens := int(y.kul)
	var yumurta := int(d.get("eggs", 0))
	if yumurta > 0:
		var got: int = o.ver("yumurta", yumurta, o.px, o.pz)
		d["eggs"] = yumurta - got
		Ses.cal("pick", 0.8)
		o.ipucu("+%d yumurta" % got)
		return
	if int(o.envanter.get("tavuk", 0)) > 0 and hens < 4:
		o.envanter["tavuk"] -= 1
		if o.envanter["tavuk"] <= 0:
			o.envanter.erase("tavuk")
		y.kul = float(hens + 1)
		Ses.cal("cluck", 0.9)
		o.ipucu("Tavuk kümese girdi (%d/4). Yem ver." % (hens + 1))
		return
	for k in ["curuk", "curukBalik", "tohum", "sebze"]:
		if int(o.envanter.get(k, 0)) > 0 and float(d.get("feed", 0.0)) < YEM_SINIR:
			o.envanter[k] -= 1
			if o.envanter[k] <= 0:
				o.envanter.erase(k)
			d["feed"] = minf(YEM_SINIR, float(d.get("feed", 0.0)) + YEM[k])
			Ses.cal("pick", 0.8)
			Ses.cal("cluck", 0.7)
			o.ipucu("Yem koydun. Kapta %d birim yem var." % int(d["feed"]))
			return
	o.ipucu("Kümeste %d tavuk, %d yem. Tavuk getir, tohum/sebze ile besle." % [hens, int(d.get("feed", 0.0))])


func gunluk() -> void:
	## yeni gün: tavuklar yumurtlar (web: henDaily)
	for y in yapilar:
		if y.k != "kumes":
			continue
		var hn := int(y.kul)
		if hn <= 0:
			continue
		var d: Dictionary = y.dep
		var per := 0.5 if Oturum.meslek_id() == "cif" else 1.0
		var need := hn * per
		var f := float(d.get("feed", 0.0))
		if f >= need:
			d["feed"] = f - need
			d["eggs"] = mini(12, int(d.get("eggs", 0)) + hn)
			d["hd"] = 0
		else:
			var fed := int(floorf(f / per))
			d["feed"] = 0.0
			d["eggs"] = mini(12, int(d.get("eggs", 0)) + fed)
			d["hd"] = int(d.get("hd", 0)) + 1
			if d["hd"] >= 3:
				y.kul = float(hn - 1)
				d["hd"] = 0
				yakalanan = maxi(0, yakalanan - 1)
				tavuk_doldur()
				o.hud.duyur("Bir tavuk kaçtı!", "3 gündür aç kaldılar. Kümese yem koy.", 3.0)
			else:
				o.hud.duyur("Tavuklar aç!", "Kümese yem koy: tohum ya da sebze.", 2.8)


func ev():
	for y in yapilar:
		if y.k == "home":
			return y
	return null


func ev_yik() -> void:
	var e = ev()
	if e == null or o.ic:
		return
	if str(insaat.get("k", "")) == "home" or (o._bayrak.has("ins") and str(o._bayrak.ins.k) == "home"):
		o.ipucu("Ev büyütülüyor, önce iş bitsin.")
		return
	if o.alet().id != "balyoz":
		o.ipucu("Evi yıkmak için balyoz kuşan.")
		return
	for y in yapilar:
		if (y.k == "chest" or y.k == "chest2") and y.ic and y.dep.size() > 0:
			o.ipucu("Önce sandıkları boşalt.")
			return
	var lv := int(e.kul)
	for h in _kapsam("home", e.x, e.z, e.r, lv):
		if h.x >= 0 and h.y >= 0 and h.x < o.R2 and h.y < o.R2:
			o.engel[h.y * o.R2 + h.x] = 0
	for y in yapilar.duplicate():
		if y == e or y.ic:
			if y.node != null:
				y.node.queue_free()
			yapilar.erase(y)
	if oda != null:
		oda.queue_free()
		oda = null
	o.ver("odun", 6 + lv * 6)
	o.ver("kalas", 3 + lv * 2)
	if lv >= 1:
		o.ver("tas", 4 + (lv - 1) * 10)
	if lv >= 2:
		o.ver("demir", 5)
	o.us_yon.ev_yikildi()
	o.aletler.remove_at(o.alet_i)
	o.alet_i = 0
	Ses.cal("chop", 1.0)
	o.hud.duyur("Ev yıkıldı", "Balyoz parçalandı. Malzemenin yarısı çantana girdi.", 3.2)


func ev_seviye() -> int:
	var e = ev()
	return int(e.kul) if e != null else -1


## Evi büyüt: yeni duvarlar eskisinin çevresinde parça parça yükselir (insaat.gd). hemen=true: test
func yukselt(sev: int, hemen := false) -> void:
	var e = ev()
	if e == null or ev_seviye() != sev - 1:
		return
	if not hemen:
		if not insaat.is_empty() or o._bayrak.has("ins"):
			o.ipucu("Önce yarım kalan işi bitir: %s." % str(YAPILAR[str(o._bayrak.get("ins", insaat).k)][0]))
			return
		if o.ic or Vector2(e.x - o.px, e.z - o.pz).length() > 12.0:
			o.ipucu("Evin yanına git, dışarıdan büyütülür.")
			return
	var U: Array = YUKSELT[sev]
	if o.lvl < int(U[1]) or not var_mi(U[2]):
		o.ipucu("Malzeme ya da seviye yetmiyor.")
		return
	for id in U[2]:
		o.envanter[id] -= int(U[2][id])
		if o.envanter[id] <= 0:
			o.envanter.erase(id)
	if not hemen:
		insaat = {"k": "home", "sv": sev, "x": float(e.x), "z": float(e.z), "r": float(e.r), "t": 0.0, "s": 14.0 if sev == 1 else 18.0, "ic": false, "b": o.bolge}
		o._bayrak["ins"] = insaat
		is_yon.basla(insaat)
		return
	_ev_buyut(sev)


func _ev_buyut(sev: int) -> void:
	var e = ev()
	if e == null:
		return
	for h in _kapsam("home", e.x, e.z, e.r, sev - 1):
		if h.x >= 0 and h.y >= 0 and h.x < o.R2 and h.y < o.R2:
			o.engel[h.y * o.R2 + h.x] = 0
	e.kul = float(sev)
	e.node.mesh = Modeller.mesh("home_%d" % sev, false, Color(1, 1, 1), 0.0)
	_bitki("home", sev, e.x, e.z, e.r)
	if e.node.has_node("golge"):
		e.node.get_node("golge").mesh = Modeller.golge_mesh("home_%d" % sev)
	for h in _kapsam("home", e.x, e.z, e.r, sev):
		if h.x >= 0 and h.y >= 0 and h.x < o.R2 and h.y < o.R2:
			o.engel[h.y * o.R2 + h.x] = 1
	ODA_B = ODA_BS[sev]
	if oda != null:
		oda.queue_free()
		oda = null
	o.xp_ekle(10)
	Ses.cal("place", 1.0)
	o.hud.duyur(["", "Kütük Kulübe", "Taş Ev"][sev], "Evin büyüdü.", 2.5)


func gir() -> void:
	_oda_kur()
	Ses.cal("door", 0.9)
	o.ic = true
	o.ic_orig = Vector2(o.px, o.pz)
	o.isinla(ODA_M.x, ODA_M.y + ODA_B.y / 2.0 - 1.4)
	o.fx = 0.0
	o.fz = -1.0
	o.hud.duyur(["Baraka", "Kütük Kulübe", "Taş Ev"][clampi(ev_seviye(), 0, 2)], "", 1.2)


func cik() -> void:
	Ses.cal("door", 0.9)
	o.ic = false
	o.isinla(o.ic_orig.x, o.ic_orig.y)


func _uyu(yatak = null) -> void:
	var gece: bool = o._gece() > 0.3
	if not gece and o.enerji > 60.0:
		o.ipucu("Uykun yok. Gece ya da yorgunken uyuyabilirsin.")
		return
	for q in o.zombi_yon.liste:
		if not q.has("insan") and Vector2(q.x - o.px, q.z - o.pz).length() < 14.0:
			o.ipucu("Yakında zombi var, uyuyamazsın.")
			return
	var yer := Vector3(yatak.x, 0.44, yatak.z) if yatak != null else Vector3(o.px, 0.02, o.pz)
	o.uyku_yon.basla(yer, gece, func() -> void:
		o.can = o.can_max()
		o.enerji = 100.0
		o.hava_yon.uyudu(gece)
		o.aclik = maxf(5.0, o.aclik - 12.0)
		o.su = maxf(5.0, o.su - 12.0)
		if gece:
			o.sabah_ol()
		o.hud.duyur("%d. Gün" % o.gun if gece else "İyi uyudun", "İyi uyudun. Can ve enerji doldu." if gece else "Can ve enerji doldu.", 3.0))


## Uyku tulumu: her yerde uyutur ama yataktan az dinlendirir
func tulumda_uyu() -> String:
	var gece: bool = o._gece() > 0.3
	if o.bolge == "inis" or o.bolge == "ogretici":
		return "Burada uyunmaz."
	if not gece and o.enerji > 60.0:
		return "Uykun yok. Gece ya da yorgunken uyuyabilirsin."
	if o.oyuncu.swim:
		return "Suda uyunmaz."
	for q in o.zombi_yon.liste:
		if not q.has("insan") and Vector2(q.x - o.px, q.z - o.pz).length() < 22.0:
			return "Yakında zombi var, uyuyamazsın."
	var acikta: bool = not o.ic
	o.uyku_yon.basla(Vector3(o.px, 0.02, o.pz), gece, func() -> void:
		o.can = maxf(o.can, o.can_max() * 0.75)
		if gece:
			o.basarim_yon.say("tulum")
		o.enerji = maxf(o.enerji, 80.0)
		o.hava_yon.uyudu(gece)
		o.aclik = maxf(15.0, o.aclik - 14.0)
		o.su = maxf(15.0, o.su - 14.0)
		if gece:
			o.sabah_ol()
		o.hud.duyur("%d. Gün" % o.gun if gece else "Tulumda uyudun", "Biraz dinlendin.", 3.0), true, true)
	return ""


# ---- sandık paneli ----
var sp: PanelContainer
var s_icerik: VBoxContainer
var s_aktif = null


func _sandik_kur() -> void:
	sp = UI.tahta_panel()
	var sd := func() -> void:
		sp.anchor_left = 0.5 if Oturum.yatay else 0.0
		sp.anchor_right = 0.5 if Oturum.yatay else 1.0
		sp.offset_left = 8 if not Oturum.yatay else -240
		sp.offset_right = -8 if not Oturum.yatay else 240
		sp.offset_top = 112 if not Oturum.yatay else 8
		sp.offset_bottom = 784 if not Oturum.yatay else 356
	Oturum.dondukce(sp, sd)
	sp.visible = false
	add_child(sp)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	sp.add_child(vb)
	var bs := UI.etiket("Sandık", 22, UI.AH_YAZI, 900)
	bs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(bs)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	s_icerik = VBoxContainer.new()
	s_icerik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_icerik.add_theme_constant_override("separation", 6)
	sc.add_child(s_icerik)
	var kp := UI.tahta_dugme("Kapat", true)
	kp.pressed.connect(_sandik_kapat)
	vb.add_child(kp)


func _sandik_ac(y: Dictionary) -> void:
	s_aktif = y
	o.get_tree().paused = true
	sp.visible = true
	Ses.cal("door", 0.7)
	_sandik_ciz()


func _sandik_kapat() -> void:
	s_aktif = null
	sp.visible = false
	o.get_tree().paused = false


func _ad(k: String) -> String:
	return str(preload("res://kodlar/esya.gd").ESYA.get(k, [k])[0])


func _sandik_ciz() -> void:
	for c in s_icerik.get_children():
		c.queue_free()
	var dep: Dictionary = s_aktif.dep
	s_icerik.add_child(UI.etiket("Sandıkta (%d çeşit)" % dep.size(), 14, Color("#f0b04a"), 800))
	if dep.is_empty():
		s_icerik.add_child(UI.etiket("Boş.", 13, Color("#c9bfa6"), 600))
	for k in dep.keys():
		var kk: String = k
		_satir(kk, "%s  ×%d" % [_ad(kk), dep[kk]], "Al", func() -> void: _tasi(kk, true))
	s_icerik.add_child(UI.etiket("Çantanda", 14, Color("#f0b04a"), 800))
	for k in o.envanter.keys():
		var kk2: String = k
		_satir(kk2, "%s  ×%d" % [_ad(kk2), o.envanter[kk2]], "Koy", func() -> void: _tasi(kk2, false))


func _satir(k: String, yazi: String, dug: String, f: Callable) -> void:
	var st := UI.esya_satiri(preload("res://kodlar/esya.gd").ikon(k), yazi, 15)
	var b := UI.kucuk(dug, 38, 14, dug == "Al")
	b.custom_minimum_size.x = 66
	b.pressed.connect(f)
	st[1].add_child(b)
	s_icerik.add_child(st[0])


func _tasi(k: String, al: bool) -> void:
	var dep: Dictionary = s_aktif.dep
	if al:
		var n: int = dep.get(k, 0)
		var got: int = o.ver(k, n, o.px, o.pz)
		dep[k] = n - got
		if dep[k] <= 0:
			dep.erase(k)
	else:
		var n2: int = o.envanter.get(k, 0)
		if not dep.has(k) and dep.size() >= (80 if s_aktif.k == "chest2" else 40):
			o.ipucu("Sandık dolu.")
			return
		dep[k] = int(dep.get(k, 0)) + n2
		o.envanter.erase(k)
	_sandik_ciz()


var insaat: Dictionary = {}
var yer_yon: CanvasLayer   # yer_sec.gd: kurmadan önce yer seçme ekranı
var is_yon: Node   # insaat.gd: çekiç, uçan parçalar, yükselen yapı
const INSAAT_SURE := {"home": 20.0, "istahta": 8.0, "bed": 6.0, "chest": 5.0, "chest2": 7.0, "bench": 10.0, "fence": 15.0, "kumes": 12.0, "fire": 4.0, "garden": 10.0, "barikat": 15.0, "barikat3": 30.0}


func kare(dt: float) -> void:
	is_yon.kare(dt)
	if o.ic:
		cam_isigi()
	if aktif != "":
		_guncelle()
	_isik_t += dt
	_tavuk_kare(dt)
	for y in yapilar:
		if y.k == "garden":
			var sl := _slotlar(y)
			if not y.has("spn"):
				y["spn"] = []
				var n := sl.size()
				var kol := 1 if n == 1 else (2 if n == 4 else 5)
				var sat := int(ceil(float(n) / kol))
				for i in n:
					var sm := MeshInstance3D.new()
					sm.mesh = Modeller.mesh("sprout", false, Color(1, 1, 1))
					var sc := 1.0 if n == 1 else (0.5 if n == 4 else 0.3)
					var ad_x := 0.6 if n == 4 else 0.34
					var cx: float = 0.0 if kol == 1 else ((i % kol) - (kol - 1) / 2.0) * ad_x
					var cz: float = 0.0 if sat == 1 else (floorf(float(i) / kol) - (sat - 1) / 2.0) * 0.5
					sm.position = Vector3(cx, 0.2, cz)   # toprağın üstü
					sm.scale = Vector3(sc, 1, sc)
					y.node.add_child(sm)
					y.spn.append(sm)
			for i in sl.size():
				var v: float = sl[i]
				if v >= 0.0:
					v = minf(OLGUN, v + dt * BOSTAN_HIZ[bostan_sev])
					sl[i] = v
				var nd: MeshInstance3D = y.spn[i]
				nd.visible = v >= 0.0
				nd.scale.y = 0.25 + 0.75 * maxf(v, 0.0) / OLGUN
		elif y.k == "collector":
			y.kul = minf(5.0, y.kul + dt / 45.0)
	for y in yapilar.duplicate():
		if y.k == "fire":
			if Vector2(y.x - o.px, y.z - o.pz).length() < 3.0 and o.can < o.can_max():
				o.can = minf(o.can_max(), o.can + dt * 0.8)
		elif y.k == "alarm":
			y.cd = maxf(0.0, y.cd - dt)
			if y.cd <= 0.0:
				for q in o.zombi_yon.liste:
					if not q.has("insan") and Vector2(q.x - y.x, q.z - y.z).length() < 1.6:
						y.cd = 6.0
						Ses.cal("can", 0.9)
						o.ipucu("Teneke alarm çaldı!")
						q["ch"] = true
						break
		elif BHP.has(y.k):
			var mx: float = float(BHP[y.k]) * _hp_kat()
			var hp: float = float(y.dep.get("hp", mx))
			var nz := 0
			for q in o.zombi_yon.liste:
				if q.get("ch", false) and not q.has("insan") and Vector2(q.x - y.x, q.z - y.z).length() < 1.25:
					nz += 4 if q.get("tur", "") == "kiran" else 1
			if nz > 0:
				hp -= dt * 3.0 * nz
				y.dep["hp"] = hp
				y.node.scale.y = 0.55 + 0.45 * clampf(hp / mx, 0.0, 1.0)
				if hp <= 0.0:
					for h in _kapsam(y.k, y.x, y.z, y.r):
						if h.x >= 0 and h.y >= 0 and h.x < o.R2 and h.y < o.R2:
							o.engel[h.y * o.R2 + h.x] = 0
					y.node.queue_free()
					yapilar.erase(y)
					Ses.cal("hit", 0.8)
					o.ipucu("%s yıkıldı!" % YAD[y.k])
		elif y.k == "kapan":
			for q in o.zombi_yon.liste:
				if Vector2(q.x - y.x, q.z - y.z).length() < 0.6:
					q["kilit"] = 5.0
					q.x = y.x
					q.z = y.z
					Ses.cal("hit", 0.7)
					y.node.queue_free()
					yapilar.erase(y)
					break
		elif y.k == "tuzak":
			y.cd = maxf(0.0, y.cd - dt)
			if y.cd > 0.0:
				continue
			for q in o.zombi_yon.liste:
				if Vector2(q.x - y.x, q.z - y.z).length() < 0.6:
					y.cd = 1.0
					y.kul -= 1
					o.zombi_yon.hasar_ver(q, 4.0)
					Ses.cal("hit", 0.6)
					if y.kul <= 0:
						y.node.queue_free()
						yapilar.erase(y)
					break


func durum() -> Array:
	var l: Array = [["_tavuk", yakalanan, bostan_sev]]
	for y in yapilar:
		l.append([y.k, y.x, y.z, y.r, y.kul, y.dep, y.ic])
	return l


func yukle(l: Array) -> void:
	for y in l:
		if y[0] == "_tavuk":
			yakalanan = int(y[1])
			if y.size() > 2:
				bostan_sev = int(y[2])
			continue
		if YAPILAR.has(y[0]):
			yerlestir(y[0], float(y[1]), float(y[2]), float(y[3]), int(y[4]), y.size() > 6 and bool(y[6]))
			yapilar[-1].kul = float(y[4])
			if y.size() > 5 and y[5] is Dictionary:
				for k in y[5]:
					yapilar[-1].dep[k] = y[5][k] if y[5][k] is Array else int(y[5][k])
