extends Node
## Küçük iniş alanı (20x20): zombi dalgası, ilk balta, Sessiz Vadi'ye dönüşü olmayan patika.

const GECE := 0.9      # iniş alanında hep gece
const SINIR := Vector2(10.0, 2.1)   # patikanın başı
const SAFAK := 0.04    # vadiye varınca gün ağarıyor
const BALTALAR := ["tasBalta", "demirBalta", "yanginBalta"]
var o: Node3D
var _t := 0.0
var _cikti := false
var _tb := 0.0
var _uyari := 0.0
var _mal_t := 0.0
var _durum := -1
var _sus := 3.0       # yazılar üst üste binmesin
var _izler: PackedVector2Array = []   # ayak izi yolu: yanına gelince fark edilir


func kur(oyun: Node3D) -> void:
	o = oyun
	if o.bolge == "inis":
		o.tod = GECE
		_iz_kur.call_deferred()


## İniş sahnesi başladı: dalga sayacı buradan işler
func baslat() -> void:
	_t = 0.0


func _say(k: String) -> int:
	return int(o.envanter.get(k, 0))


## Dal ve taş başka eşyaya harcandıysa balta yapılamaz, patika açılmaz: eksik kalanı yere koy
func _malzeme_tamam() -> void:
	for m in [["dal", 3], ["tas", 2]]:
		var n := _say(m[0])
		for p in o.toplananlar:
			if p.alive and p.kind == m[0]:
				n += int(p.get("adet", 1))
		for i in maxi(0, int(m[1]) - n):
			for _d in 40:
				var a := randf() * TAU
				var x: float = o.px + cos(a) * randf_range(1.6, 3.4)
				var z: float = o.pz + sin(a) * randf_range(1.6, 3.4)
				if x > 2.0 and x < 18.0 and z > 2.5 and z < 18.0 and o.bos_mu(x, z, 0.35):
					o.yere_birak(m[0], 1, x, z)
					break


func _balta() -> bool:
	return BALTALAR.any(func(id): return o._alet_var(id))


func gorev() -> Dictionary:
	if not o._bayrak.has("inisDalga"):
		if o.pusu_yon.mk != null:
			return {"t": "Yabancıyla omuz omuza", "h": "Biri yetişti, arbaletiyle yanında. Birlikte temizleyin."}
		return {"t": "Hayatta kal", "h": "Rotor sesine gelen zombileri temizle."}
	if _mur() == 0:
		return {"t": "Yabancıyla konuş", "h": "Kuzeyden biri yetişti. Yanına git."}
	if not _balta():
		return {"t": "Taş Balta yap", "h": "İlk görev: Yağız bir balta yapmanı istedi. Dal %d/3 · Taş %d/2. Yerden topla, sonra sağ alttaki tezgâh düğmesi." % [mini(3, _say("dal")), mini(2, _say("tas"))]}
	if _mur() == 1:
		return {"t": "Baltayı Yağız’a göster", "h": "Kuzeydeki patikanın başında bekliyor. Yanına git, yola çıkın."}
	return {"t": "Yağız’la kuzeye yürü", "h": "Patika yarıda bitiyor. Ormanın içinden kuzeye devam et. Geri dönüş yok."}


# ------------------------------------------------------------ Yağız (ilk görev: balta)
## _bayrak.inisMur: 0 tanışılmadı, 1 balta istedi, 2 balta tamam, vadiye götürüyor
var _ses_t := 0.0
var _yurur := 0.0


func _mur() -> int:
	return int(o._bayrak.get("inisMur", 0))


## İlk gelişte kuzey patikasından, kayıttan dönünce yanında belirir
func _murat_gel() -> void:
	var P: Node = o.pusu_yon
	P._murat_kur()
	var yer := Vector2(10.0, 2.2)
	var bas := Vector2(10.0, 1.6) if _mur() <= 1 else Vector2(o.px, o.pz - 1.8)
	if not o._bayrak.has("inisDalga"):   # dövüşe yetişiyor: ekranın hemen dışından girer
		bas.y = maxf(1.6, o.pz - 13.0)
	for i in 60:
		var a := i * 0.7
		var q := bas + Vector2(cos(a), sin(a)) * i * 0.06
		if q.y > 1.2 and o.bos_mu(q.x, q.y, 0.3):
			yer = q
			break
	P._murat_koy(yer.x, yer.y)
	P.m["x"] = yer.x
	P.m["z"] = yer.y
	o.npc_yon.liste.append(P.m)


func _murat_kare(dt: float) -> void:
	var P: Node = o.pusu_yon
	if P.mk == null:
		if _cikti and _bas_t < 0.0 and (o.zombi_yon.liste.any(func(z): return Vector2(z.x - o.px, z.z - o.pz).length() < 4.5) or _t > 11.0):
			_bas_t = 0.0   # ilk zombi yaklaştı
		if _bas_t >= 0.0:
			_bas_t += dt
		if o._bayrak.has("inisDalga") or _bas_t > 0.4:
			_murat_gel()
			o.dg_goster()
			if not o._bayrak.has("inisDalga"):
				_ikinci_t = 2.5
		return
	_ses_t -= dt
	P.mk.move = 0.0
	# yakındaki zombiye arbaletle yardım
	P.cd -= dt
	var best: Dictionary = {}
	var bd := 1.0e9
	for z in o.zombi_yon.liste:
		var d := Vector2(z.x - P.mx, z.z - P.mz).length()
		if d < bd:
			bd = d
			best = z
	var gd := Vector2(o.px - P.mx, o.pz - P.mz).length()
	if o._bayrak.has("inisDalga") and bd > 8.0 and not o.zombi_yon.liste.any(func(z): return Vector2(z.x - o.px, z.z - o.pz).length() < 7.0):
		best = {}      # dalga bitti: uzakta kalmış tek zombi yüzünden konuşma beklemesin
	if not best.is_empty():
		if bd < 9.0 and P.cd <= 0.0:   # iki okta bir zombi: işin yarısı oyuncuda
			P.cd = 1.3
			o.zombi_yon.ates_izi(P.mk, best.x, best.z, "zipkin")
			o.zombi_yon.hasar_ver(best, float(best.max) * 0.5 + 0.05, true)
		P.yaw = atan2(best.x - P.mx, best.z - P.mz)
	if _mur() == 1:   # balta için dal, taş toplanırken ayak altında dolaşmaz: patikanın başında, sınırda bekler
		if Vector2(P.mx, P.mz).distance_to(SINIR) > 0.4:
			_murat_yuru(SINIR, 2.9, dt)
		elif best.is_empty():
			P.yaw = lerp_angle(P.yaw, atan2(o.px - P.mx, o.pz - P.mz), minf(1.0, dt * 8.0))
	elif _mur() == 2 and best.is_empty():
		if gd < 5.0:
			_murat_yuru(SINIR, 2.9, dt)
		elif _ses_t <= 0.0:
			_ses_t = 6.0
			o.hud.yukselen(P.mx, P.mz, "Bu taraftan, bekliyorum!", Color("#ffe9b0"), 2.0)
	elif gd > (3.6 if not best.is_empty() else 2.0):
		_murat_yuru(Vector2(o.px, o.pz), 5.0 if not o._bayrak.has("inisDalga") and gd > 6.0 else 3.4, dt)
	elif best.is_empty():
		P.yaw = lerp_angle(P.yaw, atan2(o.px - P.mx, o.pz - P.mz), minf(1.0, dt * 8.0))
	P._ciz()
	P.m["x"] = P.mx
	P.m["z"] = P.mz
	P.m["yaw"] = P.yaw
	if best.is_empty() and gd < 2.8 and o._bayrak.has("inisDalga") and (_mur() == 0 or (_mur() == 1 and _balta())):
		murat_konus()


func _murat_yuru(h: Vector2, hiz: float, dt: float) -> void:
	var P: Node = o.pusu_yon
	if h.distance_to(Vector2(P.mx, P.mz)) < 0.3:
		return
	if h == Vector2(o.px, o.pz):   # ağaçların, kütüklerin çevresinden dolaş
		var y := yol(P.mx, P.mz)
		if y != Vector2.ZERO:
			h = Vector2(P.mx, P.mz) + y
	var once := Vector2(P.mx, P.mz)
	P._git(h.x, h.y, hiz, dt)
	_yurur = _yurur + dt if once.distance_to(Vector2(P.mx, P.mz)) < hiz * dt * 0.3 else 0.0
	if _yurur > 1.5:   # takıldıysa hedefe doğru boş yere geç
		_yurur = 0.0
		for k in range(2, 12):
			var p := once.move_toward(h, k * 0.4)
			if o.bos_mu(p.x, p.y, 0.3):
				P.mx = p.x
				P.mz = p.y
				break


## Kendiliğinden ya da KONUŞ düğmesiyle açılır
func murat_konus() -> void:
	if not o._bayrak.has("inisDalga"):   # dövüş sürerken konuşulmaz
		o.hud.yukselen(o.pusu_yon.mx, o.pusu_yon.mz, "Önce şunları indirelim!", Color("#ffe9b0"), 2.0)
		return
	var pn: String = str(Oturum.ad).to_upper()
	var L: Array = []
	var yeni := _mur()
	if yeni == 0:
		L = [
			["YAĞIZ", "Rotor sesini duyunca kurtarmaya geldiler sandım."],
			[pn, "Kimse gelmiyor. Bir pilota para verdim, yalvardım, beni bıraktı."],
			["YAĞIZ", "Yaşıyorsun, o yeter. Ben Yağız. Neden geldin ki buraya?"],
			[pn, "Kardeşim Atlas bu vadide kayboldu. Onu arıyorum."],
			["YAĞIZ", "Atlas mı… Bilmiyorum. Annem kuzeydeki kampta, belki o bilir."],
			["YAĞIZ", "Benim de kardeşim kayıp. Azra. Üç gecedir onu arıyorum, yerdeki izler hep benim."],
		]
		yeni = 1
		if not _balta():
			L.append(["YAĞIZ", "Seni kampa götürürüm. Ama önce kendine bi balta yap, lazım olur. Vadide baltasız odun yok, odunsuz ateş yok."])
			L.append(["YAĞIZ", "Yerden üç dal, iki taş topla yeter. Ben patikanın başında bekliyorum, yapınca gel."])
	if yeni == 1 and _balta():
		L.append(["YAĞIZ", "Hah, sağlam balta. İşini görür."])
		L.append(["YAĞIZ", "Al şu mızrağı da, Azra’yı ararken lazım olur. Hadi, kuzeye. Peşimden ayrılma."])
		yeni = 2
	elif L.is_empty():
		L = [["YAĞIZ", "Baltasız olmaz. Üç dal, iki taş; tezgâh düğmesinden yaparsın."]] if yeni == 1 else [["YAĞIZ", "Hadi, kuzeye. Kamp uzak değil."]]
	var eski := _mur()
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(L, func() -> void:
		o._bayrak["inisMur"] = yeni
		if eski < 1 and yeni == 1:
			o.hud.duyur("İlk görev: Taş Balta yap", "Yerden 3 dal, 2 taş topla. Sonra tezgâh düğmesi.", 4.6)
		if yeni == 2 and eski < 2:
			o._bayrak["murF"] = 1
			o._bayrak["ms"] = 1
			if not o._alet_var("mizrak"):
				o.aletler.append({"id": "mizrak", "dur": float(o.ALETLER["mizrak"].max)})
			o.xp_ekle(40)
			o.hud.duyur("Yağız’ı takip et", "Mızrak aldın. Kuzeye, vadiye iniyorsunuz.", 4.0)
		o.dg_goster()
		o.kaydet()
		o.npc_yon._son())


var _bas_t := -1.0      # ilk zombi dibine gireli geçen süre
var _ikinci_t := -1.0   # ikinci grubun gelmesine kalan


## İkinci grup: Yağız yetişince, oyuncudan uzak girişlerden
func _ikinci() -> void:
	var n := 0
	for d in 60:
		if n >= 5:
			break
		var p: Array = o.veri.dalga[randi() % o.veri.dalga.size()]
		var x := float(p[0]) + randf_range(-1.4, 1.4)
		var z := float(p[1]) + randf_range(-1.4, 1.4)
		if Vector2(x - o.px, z - o.pz).length() < 6.5 or not o.bos_mu(x, z, 0.3) or yol(x, z) == Vector2.ZERO:
			continue
		o.zombi_yon.yarat(x, z, 5.0)["ch"] = true
		n += 1
	o.ipucu("Devamı geliyor! Yabancıdan ayrılma.")


## Dövüşte düştün: çanta düşmez, baştan başlanmaz. Olduğun yerde ayağa kalkıp devam.
func dus() -> void:
	var tw := o.create_tween()
	tw.tween_property(o.oyuncu, "otur", 1.0, 0.35)
	tw.tween_interval(1.0)
	tw.tween_callback(kalk)
	tw.tween_property(o.oyuncu, "otur", 0.0, 0.35)


func kalk() -> void:
	o.can = o.can_max()
	o.enerji = 100.0
	o.aclik = maxf(o.aclik, 60.0)
	o.su = maxf(o.su, 60.0)
	o.olu = false
	if int(o.mag) + int(o.envanter.get("sarjor", 0)) * 8 + int(o.envanter.get("mermi", 0)) <= 0:
		o.envanter["sarjor"] = 1
	for q in o.zombi_yon.liste:   # dibindekiler geri savrulsun, nefes alacak kadar
		var v := Vector2(q.x - o.px, q.z - o.pz)
		if v.length() > 3.0:
			continue
		var n := v.normalized() if v.length() > 0.05 else Vector2.RIGHT.rotated(randf() * TAU)
		for k in 9:
			if not o.bos_mu(q.x + n.x * 0.25, q.z + n.y * 0.25, 0.25):
				break
			q.x += n.x * 0.25
			q.z += n.y * 0.25
		q.hit = 0.2
		q["yavas"] = 2.5
		q["cd"] = maxf(float(q.get("cd", 0.0)), 1.2)
	o.hud.duyur("Ayağa kalktın", "Daha bitmedi. Kaldığın yerden devam.", 2.6)
	if o.pusu_yon.mk != null:
		o.hud.yukselen(o.pusu_yon.mx, o.pusu_yon.mz, "Kalk! Yanındayım!", Color("#ffe9b0"), 2.3)


func _dalga() -> void:
	_cikti = true
	for p in o.veri.get("dalga", []):
		var q: Dictionary = o.zombi_yon.yarat(float(p[0]), float(p[1]), 5.0)
		q["ch"] = true
	o.ipucu("Geliyorlar!")
	get_tree().create_timer(2.6, false).timeout.connect(func() -> void:
		if o._alet_var("tabanca"):
			o.ipucu("Tabanca dolu, bir de yedek şarjör var. Ateş et!"))


# ------------------------------------------------------------ Atlas'ın eski izleri (Sessiz Vadi)
## Azra bulunduktan sonra: enkazdan köprüye giden, kurumuş çamurda kalmış silik izler
const ENKAZ := preload("res://kodlar/susler.gd").UCAK + Vector2(-2.5, 2.8)
const KOPRU := Vector2(39.0, 101.6)
var _atlas_t := 0.0
var _atlas_var := false


func _atlas_kare(dt: float) -> void:
	_atlas_t -= dt
	if _atlas_t > 0.0 or o.ic:
		return
	_atlas_t = 0.5
	if int(o._bayrak.get("elf", 0)) < 3:
		return
	if not _atlas_var:
		if absf(o.px - ENKAZ.x) + absf(o.pz - ENKAZ.y) > 60.0:
			return
		_atlas_var = true
		var y := _yol_bul(ENKAZ, KOPRU)
		if y.size() < 4:
			return
		iz_boy = 1.45   # iri bir adam
		var rng := RandomNumberGenerator.new()
		rng.seed = 4718
		_izler = y
		_iz_bastir(y, rng, 0.22, 1.3)
	elif not o._bayrak.has("atlasIz") and _izler_yakin():
		o._bayrak["atlasIz"] = 1
		o.ipucu("Kurumuş çamurda eski bir iz. Enkazdan köprüye gidiyor. Atlas mı?")


## İki nokta arası boş hücrelerden yol (0,5 m ızgara), köşeleri yumuşatılmış
## pay: aranan alanın iki noktadan ne kadar taşacağı (dolanan yollar için büyüt)
func _yol_bul(a: Vector2, b: Vector2, pay := 8.0) -> Array[Vector2]:
	var r := Rect2(a, Vector2.ZERO).expand(b).grow(pay)
	var ag := AStarGrid2D.new()
	ag.region = Rect2i(floori(r.position.x * 2.0), floori(r.position.y * 2.0), ceili(r.size.x * 2.0), ceili(r.size.y * 2.0))
	ag.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	ag.update()
	var en := {}
	for p in [a, b]:
		en[p] = Vector2i.ZERO
	var ea := 99.0
	var eb := 99.0
	for x in range(ag.region.position.x, ag.region.end.x):
		for z in range(ag.region.position.y, ag.region.end.y):
			var m := Vector2(x * 0.5 + 0.25, z * 0.5 + 0.25)
			if not o.bos_mu(m.x, m.y, 0.35) or o.denizde(m.x, m.y):
				ag.set_point_solid(Vector2i(x, z))
				continue
			if m.distance_to(a) < ea:
				ea = m.distance_to(a)
				en[a] = Vector2i(x, z)
			if m.distance_to(b) < eb:
				eb = m.distance_to(b)
				en[b] = Vector2i(x, z)
	var l: Array[Vector2] = []
	if ea > 4.0 or eb > 4.0:
		return l
	for c in ag.get_id_path(en[a], en[b]):
		l.append(Vector2(c.x * 0.5 + 0.25, c.y * 0.5 + 0.25))
	for _k in 6:
		for q in range(1, l.size() - 1):
			l[q] = l[q] * 0.5 + (l[q - 1] + l[q + 1]) * 0.25
	return l


func kare(dt: float) -> void:
	if o.bolge == "sessiz_vadi" and not o.olu:
		_atlas_kare(dt)
	if o.bolge != "inis" or o.olu or o.get_tree().paused:
		return
	o.tod = GECE
	if o._bayrak.has("turE") and not o.kilit:      # ikinci tur: eski hayattan gelen eşya
		_tb += dt
		if _tb > 2.5:
			var te := str(o._bayrak.turE)
			o._bayrak.erase("turE")
			match te:
				"satir": o.aletler.append({"id": "satir", "dur": float(o.ALETLER.satir.get("max", 60))})
				"canta": o.hava_yon.gear_giy("canta", 3)
				"yelek":
					o.hava_yon.gear_giy("govde", 2)
					o.ver("ilkYardim", 2)
			o.hud.duyur(tr("%d. Tur") % int(o._bayrak.get("tur", 2)), tr("Yanında: %s") % tr(str(Oturum.TUR_ESYA.get(te, ["?"])[0])), 3.4)
	if not o._bayrak.has("inisDalga"):
		_t += dt
		if _ikinci_t > 0.0:
			_ikinci_t -= dt
			if _ikinci_t <= 0.0:
				_ikinci()
		if not _cikti and _t > 8.0:
			_dalga()
		elif _cikti and o.zombi_yon.liste.is_empty() and _ikinci_t <= 0.0 and o.pusu_yon.mk != null:
			o._bayrak["inisDalga"] = 1
			o.hud.duyur("Dalga bitti", "", 2.4)
			o.kaydet()
			_sus = 4.0
	elif _sus > 0.0:
		_sus -= dt
	elif not o._bayrak.has("izSoz") and _mur() == 0 and _izler_yakin():
		o._bayrak["izSoz"] = 1
		_sus = 4.0
		o.ipucu("Tek kişinin izi. Ormandan çıkmış, bir şey aramış.")
	elif not o._bayrak.has("dumanSoz") and _balta() and o.pz < 6.0:
		o._bayrak["dumanSoz"] = 1
		o.ipucu("Kuzeyde duman var. Yağız’ın kampı orası olmalı." if _mur() > 0 else "Kuzeyde duman var. Orada biri yaşıyor.")
	_murat_kare(dt)
	_mal_t -= dt
	if _mal_t <= 0.0:
		_mal_t = 2.0
		if o._bayrak.has("inisDalga") and not _balta():
			_malzeme_tamam()
	var d := _mur() * 100 + (1 if o._bayrak.has("inisDalga") else 0) + (2 if _balta() else 0) + mini(3, _say("dal")) * 4 + mini(2, _say("tas")) * 16
	if d != _durum:
		_durum = d
		o.dg_goster()
	_uyari -= dt
	if o.pz < 1.7 and absf(o.px - 10.0) < 1.8:
		if o._bayrak.has("inisDalga") and _balta() and _mur() == 2:
			o._bayrak["inisBit"] = 1
			o._bayrak["inisOl"] = o.oldurulen
			o.tod = SAFAK
			o.call_deferred("_bolgeye_git", "sessiz_vadi", 0.0, 0.0, 0.0, -1.0, true)
		else:
			o.pz = 1.7
			if _uyari <= 0.0:
				_uyari = 2.5
				if not o._bayrak.has("inisDalga"):
					o.ipucu("Önce zombileri temizle.")
				elif _mur() == 0 or _balta():
					o.ipucu("Önce şu yabancıyla konuşayım.")
				elif _say("dal") >= 3 and _say("tas") >= 2:
					o.ipucu("Yağız: Malzemen tamam, tezgâh düğmesinden baltanı yap da gidelim.")
				else:
					o.ipucu("Yağız: Baltasız olmaz! Dal %d/3, taş %d/2. Yerden topla." % [mini(3, _say("dal")), mini(2, _say("tas"))])


func _izler_yakin() -> bool:
	for p in _izler:
		if Vector2(p.x - o.px, p.y - o.pz).length_squared() < 2.0:
			return true
	return false


## Zombiler için yol alanı: her hücrenin oyuncuya adım uzaklığı
var _alan := PackedInt32Array()
var _alan_h := -1


func _alan_kur(h: int) -> void:
	_alan_h = h
	var R: int = o.R2
	_alan.resize(R * R)
	_alan.fill(-1)
	_alan[h] = 0
	var sira := PackedInt32Array([h])
	var i := 0
	while i < sira.size():
		var c := sira[i]
		i += 1
		var x := c % R
		var z := c / R
		for k in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
			var nx: int = x + k[0]
			var nz: int = z + k[1]
			if nx < 0 or nz < 0 or nx >= R or nz >= R or _alan[nz * R + nx] >= 0:
				continue
			if not o.zombi_yon._bos((nx + 0.5) / 2.0, (nz + 0.5) / 2.0):
				continue
			_alan[nz * R + nx] = _alan[c] + 1
			sira.append(nz * R + nx)


func yol(x: float, z: float) -> Vector2:
	var R: int = o.R2
	var h := clampi(int(o.pz * 2.0), 0, R - 1) * R + clampi(int(o.px * 2.0), 0, R - 1)
	if h != _alan_h:
		_alan_kur(h)
	var cx := clampi(int(x * 2.0), 0, R - 1)
	var cz := clampi(int(z * 2.0), 0, R - 1)
	var en := _alan[cz * R + cx]
	if en < 0:
		en = 99999
	var hx := cx
	var hz := cz
	for k in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
		var nx: int = cx + k[0]
		var nz: int = cz + k[1]
		if nx < 0 or nz < 0 or nx >= R or nz >= R:
			continue
		var v := _alan[nz * R + nx]
		if v >= 0 and v < en:
			en = v
			hx = nx
			hz = nz
	if hx == cx and hz == cz:
		return Vector2.ZERO
	var y := Vector2((hx + 0.5) / 2.0 - x, (hz + 0.5) / 2.0 - z)
	# dar geçitte önce hizalan, sonra ilerle
	if hz == cz and absf(y.y) > 0.02 and not o.zombi_yon._bos(x + signf(y.x) * 0.12, z):
		y.x = 0.0
	elif hx == cx and absf(y.x) > 0.02 and not o.zombi_yon._bos(x, z + signf(y.y) * 0.12):
		y.y = 0.0
	return y.normalized()


# ------------------------------------------------ ayak izleri
## Tek kişinin izi: binaların ötesindeki orman geçidinde ağaçların arasından çıkar, kuzeye gider.
## Yer ve çıkış şekli her yeni oyunda değişir (tohum kayıtta). Arada bir adımın teki eksiktir.
const IZ_GOLGE := "shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D iz : filter_nearest_mipmap, repeat_disable;
void fragment() {
	float a = texture(iz, UV).r * COLOR.a;
	ALBEDO = mix(vec3(1.0), COLOR.rgb, a);
}"
var iz_boy := 1.0
var iz_tur := 0   # 0: kaybolmaya yüz tutmuş, 1: zemine karışmış


## Bot tabanı: 4 farklı aşınmış hali yan yana (her biri 10x22 piksel)
func _iz_doku(rng: RandomNumberGenerator, net := false) -> ImageTexture:
	const TABAN := ["...####...", "..######..", ".########.", ".########.", "##.####.##", "##########", "###.##.###", "##########", "##.####.##", "##########", ".###..###.", ".########.", ".########.", "..######..", "..######..", "..........", "..######..", ".########.", ".##.##.##.", ".########.", ".########.", "..######.."]
	var im := Image.create(48, 24, false, Image.FORMAT_RGB8)
	im.fill(Color.BLACK)
	for v in 4:
		var yon := rng.randf() * TAU   # aşınma bir kenardan başlar
		for y in 22:
			for x in 10:
				if TABAN[y][x] != "#":
					continue
				var kenar := (cos(yon) * (x - 4.5) / 5.0 + sin(yon) * (y - 10.5) / 11.0) * 0.5 + 0.5
				var g := 1.0
				if net:      # taze iz: yalnız kenarından biraz dökülmüş
					g = 0.0 if rng.randf() < 0.18 * kenar * kenar else rng.randf_range(0.8, 1.0)
				elif iz_tur == 0:
					g = 0.0 if rng.randf() < 0.12 + 0.62 * kenar * kenar else rng.randf_range(0.65, 1.0)
				else:
					g = rng.randf_range(0.35, 1.0) * (1.0 - 0.35 * kenar)
				im.set_pixel(v * 12 + 1 + x, 1 + y, Color(g, g, g))
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


## Ormandan çıkış şekilleri. y: hangi yandan (1 doğu, -1 batı)
func _iz_yol(rng: RandomNumberGenerator, y: float) -> Array[Vector2]:
	var z0 := rng.randf_range(5.0, 8.3)   # binalar z 9.5'te bitiyor
	var n: Array = []
	match rng.randi() % 5:
		0:   # yandan dik çıkıp kuzeye döner
			n = [[6.0, 0.6], [4.4, 0.4], [2.8, 0.2], [1.5, -0.3], [0.7, -1.3], [0.2, -2.6]]
		1:   # uzun çapraz
			n = [[5.6, 1.2], [4.2, 0.0], [2.9, -1.3], [1.7, -2.6], [0.8, -4.0], [0.2, -5.4]]
		2:   # geçidi çapraz keser, karşı kenardan kuzeye gider
			n = [[5.6, 1.4], [3.8, 0.3], [2.0, -0.8], [0.3, -2.0], [-0.9, -3.3], [-1.4, -4.8]]
		3:   # önce güneye sokulur, sonra kıvrılıp kuzeye döner
			n = [[5.6, -1.6], [4.0, -1.0], [2.5, -0.3], [1.2, -0.2], [0.2, -1.1], [-0.3, -2.6]]
		4:   # kenar boyunca, ağaçlara yakın dik çapraz
			n = [[4.6, 1.6], [3.4, 0.2], [2.4, -1.2], [1.8, -2.7], [1.5, -4.2], [1.3, -5.6]]
	var l: Array[Vector2] = []
	for q in n:
		l.append(Vector2(10.0 + y * q[0], z0 + q[1]) + Vector2(rng.randf_range(-0.18, 0.18), rng.randf_range(-0.18, 0.18)))
	var x := l[-1].x
	var z := l[-1].y - 1.3
	while z > -9.0:
		x = clampf(x + rng.randf_range(-0.4, 0.4), 8.5, 11.5)
		l.append(Vector2(x, z))
		z -= 1.3
	for _k in 2:   # köşeleri yumuşat
		for q in range(1, l.size() - 1):
			l[q] = l[q] * 0.5 + (l[q - 1] + l[q + 1]) * 0.25
	return l


func _iz_kur() -> void:
	if not o._bayrak.has("inisIz"):
		o._bayrak["inisIz"] = randi() % 100000
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--iz="):
			iz_tur = int(a.get_slice("=", 1).get_slice(",", 0))
			if "," in a:
				o._bayrak["inisIz"] = int(a.get_slice(",", 1))
	var rng := RandomNumberGenerator.new()
	rng.seed = int(o._bayrak["inisIz"]) * 7919 + 1
	var yol_n := _iz_yol(rng, 1.0 if rng.randf() < 0.5 else -1.0)
	_izler = yol_n
	_iz_bastir(yol_n, rng, 0.24, 1.0)


## Yol boyunca bot izlerini tek ağ olarak döşer. ek: adim, ara (iki ayak arası), boy, renk, surt (sol ayak sürünür), bas (baştan atlanan metre). bos: kaybolan teklerin payı, kuvvet: ne kadar belirgin
func _iz_bastir(yol_n: Array[Vector2], rng: RandomNumberGenerator, bos: float, kuvvet: float, ek := {}) -> MeshInstance3D:
	var adim: float = ek.get("adim", 0.54)
	var ara: float = ek.get("ara", 0.14)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var kalan := 0.0
	var sag := 1.0
	var eksik := 2
	var faz := rng.randf() * TAU
	var top := 0.0
	for q in range(1, yol_n.size()):
		var a: Vector2 = yol_n[q - 1]
		var b: Vector2 = yol_n[q]
		var boy := a.distance_to(b)
		if boy < 0.001:
			continue
		var ileri := (b - a) / boy
		while kalan < boy:
			if top < float(ek.get("bas", 0.0)):
				pass
			elif eksik <= 0 and rng.randf() < bos:
				eksik = 2   # bu teki yok
			else:
				var guc := kuvvet * (1.0 if ek.get("net", false) else rng.randf_range(0.7, 1.0)) * (0.78 + 0.22 * sin(top * 0.9 + faz))   # yer yer daha silik
				_iz_bas(st, a + ileri * kalan + Vector2(-ileri.y, ileri.x) * ara * sag, ileri.rotated(rng.randf_range(-0.12, 0.12) + 0.08 * sag), guc, rng.randi() % 4, sag, ek)
				eksik -= 1
			sag = -sag
			kalan += adim
			top += adim
		kalan -= boy
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = IZ_GOLGE
	m.set_shader_parameter("iz", _iz_doku(rng, ek.get("net", false)))
	var mi := MeshInstance3D.new()
	mi.name = "AyakIzi"
	mi.mesh = st.commit()
	mi.material_override = m
	(ek.get("ata", o) as Node).add_child(mi)
	return mi


func _iz_bas(st: SurfaceTool, p: Vector2, ileri: Vector2, guc: float, v: int, sag: float, ek := {}) -> void:
	var yan := Vector2(-ileri.y, ileri.x) * sag
	var c: Color = ek.get("renk", IZ_RENK[iz_tur])
	var by: float = ek.get("boy", iz_boy)
	var uz: float = ek.get("surt", 1.0) if sag < 0.0 else 1.0   # sürüyen ayak geriye doğru uzar
	st.set_color(Color(c.r, c.g, c.b, guc))
	st.set_normal(Vector3.UP)
	var k: Array = []
	for q in [[0.2, -1.0, 0.0, 0.0], [-0.2, -1.0, 0.0, 1.0], [-0.2, 1.0, 1.0, 1.0], [0.2, 1.0, 1.0, 0.0]]:
		var w: Vector2 = p + (ileri * (q[0] if q[0] > 0.0 else q[0] * uz) + yan * q[1] * 0.1) * by
		k.append([Vector3(w.x, 0.014, w.y), Vector2((v + q[2]) / 4.0, q[3])])
	for n in [0, 1, 2, 0, 2, 3]:
		st.set_uv(k[n][1])
		st.add_vertex(k[n][0])


const IZ_RENK := [Color(0.42, 0.38, 0.36), Color(0.62, 0.58, 0.54)]
