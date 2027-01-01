extends Node
## Yürüyen test botu: oyuncu gibi joystickle yürür, eşyayı yerden/ağaçtan/kasadan gerçekten toplar, üretir, kurar.
## Yalnız "-- --gezgin" ile açılır. Hile: canı bitmez, yaklaşan zombiyi hemen öldürür. Takıldığı yeri ve bulamadığını yazar.

var o: Node3D
var ag: AStarGrid2D
var sorun := 0
var sure := 0.0
var gun0 := 1
var _t0 := 0
var kopru_dahil := true
var zincir := false


func kur(oyun: Node3D) -> void:
	o = oyun
	process_mode = Node.PROCESS_MODE_ALWAYS
	if o.bolge == "hapishane" and int(o._bayrak.get("brn", 0)) < 3:   # ışıldak bölümünü hapb botu dener
		o._bayrak["brn"] = 3
		o._bayrak["brnAsker"] = 1
	if o.bolge == "korkuteli" and not o._bayrak.has("kas"):   # ana bölümü kasb botu dener; burası yan görevler
		o._bayrak["kas"] = 14
		o._bayrak["kasSon"] = 1
	hayat = "--hayat" in OS.get_cmdline_user_args()
	if "--zor" in OS.get_cmdline_user_args():
		Oturum.ayar.zor = true
	savas = "--savas" in OS.get_cmdline_user_args()
	zincir = "--zincir" in OS.get_cmdline_user_args()
	kopru_dahil = not "--kisa" in OS.get_cmdline_user_args()
	_oyna.call_deferred()


func _yaz(s: String) -> void:
	print("YURU %5.1fdk g%d (%.1f,%.1f) %s" % [sure / 60.0, o.gun, o.px, o.pz, s])


func _sorun(s: String) -> void:
	sorun += 1
	_yaz("SORUN " + s)


func _kare(n := 1) -> void:
	for i in n:
		await get_tree().process_frame
		sure += 1.0 / 30.0
		if not is_instance_valid(o):
			return
		_olcum()
		if not savas:
			o.can = o.can_max()
		if hayat:
			_ye_ic()
		else:
			o.aclik = maxf(o.aclik, 60.0)
			o.su = maxf(o.su, 60.0)
		if not savas:
			o.enerji = maxf(o.enerji, 50.0)
		if o.npc_yon != null and o.npc_yon.dlg.kutu.visible:
			_dugme_bas()
		if get_tree().paused:
			continue
		if savas:
			await _dovus()
			if not is_instance_valid(o):
				return
			continue
		for q in o.zombi_yon.liste.duplicate():
			if Vector2(q.x - o.px, q.z - o.pz).length() < (7.0 if q.has("insan") else 3.0):
				o.zombi_yon.hasar_ver(q, 999.0)


## --savas: hilesiz dövüş. En iyi yakın silahıyla vurur, canı azalınca bandaj sarar; bandaj yoksa "ölüm" sayılıp canı dolar.
var savas := false
var _sv := {"vurus": 0.0, "bandaj": 0, "ölüm": 0, "öldürme": 0, "sn": 0.0, "kırılan": 0}
var _sv_can := 100.0
var _sv_adim := ""
var _vuran := {}      # tür: [darbe, toplam]


## O bölgeye gelen sıradan oyuncunun takımı: [silahlar, {parça: seviye}]
const TAKIM := {
	"sessiz_vadi": [[], {}],
	"korkuteli": [["demirBalta"], {"govde": 2, "kask": 1, "eldiven": 1, "pantolon": 1, "bot": 1}],
	"panematikos": [["demirBalta"], {"govde": 2, "kask": 1, "eldiven": 2, "pantolon": 2, "bot": 1}],
	"fabrika": [["tirpan", "demirBalta"], {"govde": 2, "kask": 2, "eldiven": 2, "pantolon": 2, "bot": 2}],
	"hapishane": [["yanginBalta"], {"govde": 2, "kask": 2, "eldiven": 2, "pantolon": 2, "bot": 2}],
}


func _takim_ver() -> void:
	if not savas or not TAKIM.has(o.bolge):
		return
	o.lvl = maxi(o.lvl, int({"korkuteli": 10, "panematikos": 13, "fabrika": 16, "hapishane": 19}.get(o.bolge, 1)))
	o.can = o.can_max()
	o.envanter["bandaj"] = _var("bandaj") + (0 if o.bolge == "sessiz_vadi" else 3)
	for id in TAKIM[o.bolge][0]:
		o.aletler = o.aletler.filter(func(t): return t.id != id)
		o.aletler.append({"id": id, "dur": float(o.ALETLER[id].max)})
	for k in TAKIM[o.bolge][1]:
		o.hava_yon.gear()[k] = {"l": TAKIM[o.bolge][1][k], "d": 45.0}


func _can_bak() -> void:
	var k: float = _sv_can - o.can
	if k > 1.5:
		_sv.vurus += k
		var yk = null
		for q in o.zombi_yon.liste:
			if yk == null or Vector2(q.x - o.px, q.z - o.pz).length() < Vector2(yk.x - o.px, yk.z - o.pz).length():
				yk = q
		if yk != null:
			var ad := str(yk.get("tip", yk.get("tur", yk.get("tk", "?")))) + ("/insan" if yk.has("insan") else "")
			_vuran[ad] = [int(_vuran.get(ad, [0, 0])[0]) + 1, int(_vuran.get(ad, [0, 0])[1]) + int(k)]
	if o.can < 45.0:   # en ağır darbe (Kıran, Gerçekçi) 33: gerçekten ölmesin
		while _var("bandaj") < 1 and _var("kumas") >= 2:   # bezden bandaj
			o._al("kumas")
			o._al("kumas")
			o.envanter["bandaj"] = _var("bandaj") + 1
		if _var("ilkYardim") > 0 or _var("bandaj") > 0:
			var id := "bandaj" if _var("bandaj") > 0 else "ilkYardim"
			o._al(id)
			o.can = minf(o.can_max(), o.can + (60.0 if id == "ilkYardim" else 35.0))
			_sv.bandaj += 1
		else:
			_sv["ölüm"] += 1
			_yaz("ÖLÜRDÜ: %s, enerji %d, yakında %s" % [_sv_adim, o.enerji, o.zombi_yon.liste.filter(func(q): return Vector2(q.x - o.px, q.z - o.pz).length() < 6.0).map(func(q): return "%s %.1f,%.1f %d" % [q.get("tur", "insan"), q.x - o.px, q.z - o.pz, q.hp])])
			o.can = o.can_max()
	_sv_can = o.can


func _silah_sec() -> void:
	var en := 0
	var bd := -1.0
	for i in o.aletler.size():
		var T: Dictionary = o.ALETLER[o.aletler[i].id]
		if T.has("rng") or T.has("gun") or T.has("rod") or o.aletler[i].id == "mizrak":
			continue
		var g: float = float(T.dmg) / float(T.get("cd", 0.5))
		if g > bd:
			bd = g
			en = i
	o.alet_i = en


func _dovus() -> void:
	_can_bak()
	var t := 0.0
	var h_t := 0.0
	var bas := Vector2(o.px, o.pz)   # dövüş bitince yola kaldığı yerden
	var once_h = null
	var yol_l: Array = []
	while t < 60.0:
		var h = null
		var hd := 99.0
		for q in o.zombi_yon.liste:
			if q.get("ai", "") == "dost" or q.get("uyku", false):
				continue
			var d := Vector2(q.x - o.px, q.z - o.pz).length()
			if d < (9.0 if q.has("insan") else 4.5) and d < hd and (q.ch or q.has("insan") or d < 2.5):
				hd = d
				h = q
		if h == null:
			o.joy_dx = 0.0
			o.joy_dy = 0.0
			if t > 0.0:
				o.px = bas.x
				o.pz = bas.y
			break
		if t == 0.0:
			_silah_sec()
		if h != once_h:
			once_h = h
			h_t = 0.0
			yol_l = []
		h_t += 1.0 / 30.0
		h["_ht"] = float(h.get("_ht", 0.0)) + 1.0 / 30.0
		if h._ht > 18.0:   # siperdeki düşmana ulaşamadı: sayıp geç
			_sv["ulaşılmaz"] = int(_sv.get("ulaşılmaz", 0)) + 1
			o.zombi_yon.hasar_ver(h, 999.0)
			continue
		var y := Vector2(h.x - o.px, h.z - o.pz).normalized()
		o.fx = y.x
		o.fz = y.y
		var git := Vector2.ZERO
		if (h.has("insan") or h_t > 3.0) and hd > 1.15:
			if int(h_t * 30.0) % 20 == 1:
				yol_l = o.inis_yon._yol_bul(Vector2(o.px, o.pz), Vector2(h.x, h.z))
			while not yol_l.is_empty() and yol_l[0].distance_to(Vector2(o.px, o.pz)) < 0.4:
				yol_l.pop_front()
			git = (yol_l[0] - Vector2(o.px, o.pz)).normalized() if not yol_l.is_empty() else y
		o.joy_dx = git.x
		o.joy_dy = git.y
		if hd < 1.5 and o.bekleme <= 0.0 and o.enerji > 8.0:
			var a0: int = o.aletler.size()
			o.vur()
			if o.aletler.size() < a0:
				_sv["kırılan"] += 1
				_silah_sec()
		await get_tree().process_frame
		sure += 1.0 / 30.0
		t += 1.0 / 30.0
		_sv.sn += 1.0 / 30.0
		if not is_instance_valid(o) or not o.is_inside_tree():
			return
		if o.npc_yon.dlg.kutu.visible:
			_dugme_bas()
		_can_bak()


var _oz := 0


func _sv_rapor(ad: String) -> void:
	if savas:
		_sv["öldürme"] = o.oldurulen - _oz      # vuruş savuruşun ortasında iner: tek tek sayılamaz
		_oz = o.oldurulen
		print("SAVAS [%s] %s sv=%d vuruş=%d bandaj=%d ölüm=%d öldürme=%d dövüş_sn=%d kırılan=%d can_kaybı/öldürme=%.1f ulaşılmaz=%d" % [o.bolge, ad, o.lvl, _sv.vurus, _sv.bandaj, _sv["ölüm"], _sv["öldürme"], _sv.sn, _sv["kırılan"], _sv.vurus / maxf(1.0, _sv["öldürme"]), int(_sv.get("ulaşılmaz", 0))])
		if not _vuran.is_empty():
			print("   vuranlar ", _vuran)
		_vuran = {}
		for k in _sv:
			_sv[k] = 0


func _dugme_bas() -> void:
	var dlg = o.npc_yon.dlg
	var dg: Array = dlg.dugmeler.get_children().filter(func(c): return not c.is_queued_for_deletion())
	var sec: Button = null
	for ist in ["Kabul et", "Başla", "Dinle", "Doğru", "Devam"]:
		for b in dg:
			if sec == null and b.text.begins_with(ist):
				sec = b
	if sec == null and not dg.is_empty():
		sec = dg[dg.size() - 1]
	if sec != null:
		sec.pressed.emit()


# ------------------------------------------------------------ yürüme
## Çeyrek metrelik ağ: iki kare genişliğindeki kapıların ortasından geçebilsin
var _engel0 := PackedByteArray()
var _asama0 := -1


func _p(c: Vector2i) -> Vector2:
	return Vector2(c.x, c.y) * 0.25


func _ag_kur() -> void:
	if ag != null and _engel0 == o.engel and _asama0 == o.nehir_yon.asama():
		return
	_engel0 = o.engel.duplicate()
	_asama0 = o.nehir_yon.asama()
	ag = AStarGrid2D.new()
	ag.region = Rect2i(0, 0, o.R2 * 2, o.R2 * 2)
	ag.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	ag.update()
	_ag_tara(0, 0, o.R2 * 2, o.R2 * 2)


## Kesilen ağacın çevresini yenile (bütün ağı baştan kurmadan)
func _ag_yama(x: float, z: float) -> void:
	if ag == null:
		return
	var c := _h(x, z)
	for i in range(maxi(0, c.x - 8), mini(o.R2 * 2, c.x + 9)):
		for j in range(maxi(0, c.y - 8), mini(o.R2 * 2, c.y + 9)):
			ag.set_point_solid(Vector2i(i, j), false)
	_ag_tara(maxi(0, c.x - 8), maxi(0, c.y - 8), mini(o.R2 * 2, c.x + 9), mini(o.R2 * 2, c.y + 9))
	for i in range(maxi(0, c.x / 2 - 3), mini(o.R2, c.x / 2 + 4)):   # yalnız yamanan yer: başka yerde ağaç bitmişse ağ baştan kurulsun
		for j in range(maxi(0, c.y / 2 - 3), mini(o.R2, c.y / 2 + 4)):
			_engel0[j * o.R2 + i] = o.engel[j * o.R2 + i]


func _su(x: float, z: float) -> bool:
	var n = o.nehir_yon
	return n.var_mi and (n.su_icinde(x, z) or n.su_icinde(x + 0.35, z) or n.su_icinde(x - 0.35, z) or n.su_icinde(x, z + 0.35) or n.su_icinde(x, z - 0.35))


func _ag_tara(i0: int, j0: int, i1: int, j1: int) -> void:
	for j in range(j0, j1):
		for i in range(i0, i1):
			if o.engel[(j >> 1) * o.R2 + (i >> 1)] != 0 or not o.bos_mu(i * 0.25, j * 0.25, o.YARICAP + 0.005) or o.denizde(i * 0.25, j * 0.25) or _su(i * 0.25, j * 0.25):
				ag.set_point_solid(Vector2i(i, j), true)


func _h(x: float, z: float) -> Vector2i:
	return Vector2i(clampi(roundi(x * 4.0), 0, o.R2 * 2 - 1), clampi(roundi(z * 4.0), 0, o.R2 * 2 - 1))


## (x,z) noktasına r mesafeye kadar yürü
func _git(x: float, z: float, r: float, ad: String, sessiz := false) -> bool:
	_ag_kur()
	var a := _h(o.px, o.pz)
	if ag.is_point_solid(a):   # duvar dibindeyiz: en yakın açık düğümden başla
		for k0 in range(1, 5):
			var bulundu := false
			for i0 in range(-k0, k0 + 1):
				for j0 in range(-k0, k0 + 1):
					var c0 := a + Vector2i(i0, j0)
					if not bulundu and ag.is_in_boundsv(c0) and not ag.is_point_solid(c0):
						a = c0
						bulundu = true
			if bulundu:
				break
	var yol: PackedVector2Array = []
	var en := INF
	var k := ceili(r * 4.0)
	var h := _h(x, z)
	var adaylar: Array = []
	for i in range(-k, k + 1):
		for j in range(-k, k + 1):
			var c := h + Vector2i(i, j)
			var p := _p(c)
			if ag.is_in_boundsv(c) and not ag.is_point_solid(c) and p.distance_to(Vector2(x, z)) < r:
				adaylar.append([p.distance_to(Vector2(o.px, o.pz)) + p.distance_to(Vector2(x, z)) * 3.0, c])
	adaylar.sort_custom(func(u, v): return u[0] < v[0])
	if adaylar.size() > 20:   # hep aynı (belki kapalı) tarafa bakmasın: araya serpiştir
		var az: Array = adaylar.slice(0, 6)
		for i0 in 14:
			az.append(adaylar[6 + int(i0 * (adaylar.size() - 7) / 13.0)])
		adaylar = az
	for c in adaylar:
		var y := ag.get_point_path(a, c[1])
		if y.size() > 0 and y.size() < en:
			en = y.size()
			yol = y
			break
	if yol.is_empty():
		if Vector2(o.px - x, o.pz - z).length() < r:
			return true
		if not sessiz:
			_sorun("yol yok: %s (%.1f,%.1f)" % [ad, x, z])
		return false
	var i := 0
	var dur := 0.0
	var son := Vector2(o.px, o.pz)
	var sinir := yol.size() * 0.35 / 2.0 + 25.0
	var gecen := 0.0
	while i < yol.size():
		var p := yol[i] * 0.25
		var d := p - Vector2(o.px, o.pz)
		if d.length() < _tol():
			i += 1
			continue
		if not get_tree().paused:
			o.joy_dx = d.normalized().x
			o.joy_dy = d.normalized().y
			o.kosuyor = o.enerji > 40.0 and _kossun(ad)
		await _kare()
		if p.distance_to(Vector2(o.px, o.pz)) > sapma and _derin < 12:      # dövüş ya da sahne yoldan çıkardı
			_derin += 1
			var sn: bool = await _git(x, z, r, ad, sessiz)
			_derin -= 1
			return sn
		gecen += 1.0 / 30.0
		dur += 1.0 / 30.0
		if dur > 1.5:
			dur = 0.0
			if son.distance_to(Vector2(o.px, o.pz)) < 0.25 and not get_tree().paused:
				_dur()
				if _engel0 != o.engel:   # yürürken yolda ağaç bitti: yolu baştan bul
					return await _git(x, z, r, ad, sessiz)
				if _takil < tekrar:
					_takil += 1
					o.joy_dx = [1.0, -1.0, 0.0, 0.0].pick_random()
					o.joy_dy = [1.0, -1.0].pick_random()
					await _kare(8)
					_dur()
					var tn: bool = await _git(x, z, r, ad, sessiz)
					_takil = maxi(0, _takil - 1)
					return tn
				_sorun("takıldı: %s yolunda (engel içinde: %s)" % [ad, not o.bos_mu(o.px, o.pz, 0.26)])
				_yaz("  hedef (%.2f,%.2f) i=%d/%d joy=(%.2f,%.2f) mv=%.2f uretim=%s el=%s insa=%s akin=%s enerji=%.0f bos=%s" % [p.x, p.y, i, yol.size(), o.joy_dx, o.joy_dy, o.mv, o.uretim_yon.aktif(), o.el_is.aktif(), o.insa_yon.is_yon.aktif(), o.nehir_yon.akin, o.enerji, [[0.1, 0], [-0.1, 0], [0, 0.1], [0, -0.1]].map(func(k): return o.bos_mu(o.px + k[0], o.pz + k[1], o.YARICAP))])
				return false
			son = Vector2(o.px, o.pz)
		if gecen > sinir:
			break
	_dur()
	return true


func _kossun(_ad: String) -> bool:
	return true


func _tol() -> float:
	return 0.17


func _bitti() -> void:
	get_tree().quit()


var _derin := 0
var sapma := 2.2
var _takil := 0
var tekrar := 0      # takılınca yolu baştan bulma hakkı (izlenen bot)


func _dur() -> void:
	o.joy_dx = 0.0
	o.joy_dy = 0.0
	o.kosuyor = false


## Düğmeye basmadan önce doğru hedef mi bak
func _bas(kosul: Callable, ad: String) -> bool:
	for i in 60:
		var y = o.en_yakin_etkilesim()
		if y != null and kosul.call(y):
			o.etkilesim()
			await _kare(3)
			return true
		if y != null and (y.has("cont0") or y.has("alive")) and i % 6 == 0:   # önce yanındaki eşyayı / kutuyu al
			o.etkilesim()
			await _kare(2)
			if y.has("cont0"):
				o.yagma_yon.hepsini_al()
				o.yagma_yon.kapat()
		await _kare()
	var y2 = o.en_yakin_etkilesim()
	_sorun("düğme %s yerine başka şeye bakıyor: %s" % [ad, "hiç" if y2 == null else str(y2.get("ad", y2.get("name", y2.get("kind", "?"))))])
	return false


func _konus(id: String) -> bool:
	var n: Dictionary = {}
	for q in o.npc_yon.liste:
		if q.id == id:
			n = q
	if n.is_empty():
		_sorun("kişi yok: " + id)
		return false
	for i in 5:      # insanlar dolaşıyor: varınca yerinden oynamışsa yeni yerine git
		if not await _git(n.x, n.z, 3.7 if id == "kemal" else 1.3, n.ad):
			return false
		if id == "kemal" or Vector2(n.x - o.px, n.z - o.pz).length() < 1.6:
			break
	if not await _bas(func(y): return y.get("id") == id, n.ad):
		return false
	await _kare(30)
	return true


# ------------------------------------------------------------ toplama
func _var(k: String) -> int:
	return int(o.envanter.get(k, 0))


func _yerden(k: String) -> bool:
	var best = null
	var bd := 1.0e9
	for p in o.toplananlar:
		if p.alive and p.kind == k and not p.has("_yok"):
			var d := Vector2(p.x - o.px, p.z - o.pz).length()
			if d < bd and (o._bayrak.has("brg") or o.bolge != "sessiz_vadi" or p.z > 100.0):
				bd = d
				best = p
	if best == null:
		return false
	if not await _git(best.x, best.z, 1.0, ESYA(k), true):
		best["_yok"] = 1
		return true
	for i in 6:
		if not best.alive:
			break
		if o.en_yakin_etkilesim() == null:
			break
		o.etkilesim()
		await _kare(4)
	if best.alive:
		best["_yok"] = 1
	return true


func ESYA(k: String) -> String:
	return str(o.ESYALAR.get(k, [k])[0])


func _kaynak(tur: Array) -> bool:
	var best = null
	var bd := 1.0e9
	for n in o.dugumler:
		if n.alive and n.type in tur and not n.has("_yok") and (o._bayrak.has("brg") or o.bolge != "sessiz_vadi" or n.z > 100.0):
			var d := Vector2(n.x - o.px, n.z - o.pz).length()
			if d < bd:
				bd = d
				best = n
	if best == null:
		return false
	if not await _git(best.x, best.z, 1.45, str(best.type), true):
		best["_yok"] = 1
		return true
	for i in 60:
		if not best.alive:
			break
		var dd := Vector2(best.x - o.px, best.z - o.pz)
		o.fx = dd.normalized().x
		o.fz = dd.normalized().y
		o.vur()
		await _kare(16)
	if best.alive:
		best["_yok"] = 1
	else:
		_ag_yama(best.x, best.z)
	return true


func _kasa(k := "") -> bool:
	var best = null
	var bd := 1.0e9
	for l in o.yagma_yon.liste:
		if l.full and not l.has("_yok") and (o._bayrak.has("brg") or o.bolge != "sessiz_vadi" or l.z > 100.0):
			if k != "" and not (l.cont is Dictionary and l.cont.has(k)) and not l.get("ek", {}).has(k):
				continue
			var d := Vector2(l.x - o.px, l.z - o.pz).length()
			if d < bd:
				bd = d
				best = l
	if best == null:
		return false
	best["_yok"] = 1
	if not await _git(best.x, best.z, float(best.r) - 0.1, str(best.name)):
		return true
	var secildi: bool = o.en_yakin_etkilesim() == best
	for d in [[1.2, 0], [-1.2, 0], [0, 1.2], [0, -1.2]]:   # yanında kişi varsa öbür tarafından yaklaş
		if not secildi and await _git(best.x + d[0], best.z + d[1], 0.35, "", true):
			secildi = o.en_yakin_etkilesim() == best
	if not secildi:
		if k != "":
			best.erase("_yok")   # dövüş yerinden oynattıysa yeniden dene
			_yaz("  %s seçilemedi, seçili: %s" % [best.name, str(o.en_yakin_etkilesim()).left(120)])
		return true
	if await _bas(func(y): return y == best, str(best.name)):
		if not best.full:
			return true
		o.yagma_yon.hepsini_al()
		await _kare(2)
		o.yagma_yon.kapat()
		await _kare(2)
	return true


## Çantada yer aç: görevde geçmeyen ıvır zıvırı at
func _bosalt(k: String) -> void:
	for e in ["tohum", "bosKonserve", "petSise", "mantar", "zmantar", "kirliSu", "deri", "makarna", "pirinc", "cay", "termos", "sebze", "boru", "disli", "tavuk", "yumurta", "civi", "dal", "tas", "odun"]:
		if e != k and o.canta_yer(k) <= 2:
			o.envanter.erase(e)


func _alet(ids: Array) -> bool:
	for id in ids:
		for i in o.aletler.size():
			if o.aletler[i].id == id:
				o.alet_i = i
				return true
	return false


func _uret(sonuc: String) -> bool:
	for r in o.ESYAVERI.TARIF:
		if r.sonuc == sonuc:
			if o.lvl < int(r.lvl):
				return false
			for k in r.req:
				if _var(k) < int(r.req[k]) and not await _topla(k, int(r.req[k])):
					return false
			o.canta_ui.adet = 1
			o.canta_ui._yap(r, true)
			await _kare(3)
			return true
	return false


func _balta() -> bool:
	return _alet(["demirBalta", "yanginBalta", "tasBalta"]) or (await _uret("tasBalta") and _alet(["tasBalta"]))


func _kazma() -> bool:
	return _alet(["demirKazma", "tasKazma"]) or (await _uret("tasKazma") and _alet(["tasKazma"]))


## En fazla `gunluk` oyun günü uğraşıp eşyayı topla
func _topla(k: String, n: int, gunluk := 6) -> bool:
	var g0: int = o.gun
	var once := _var(k)
	while _var(k) < n:
		if o.canta_yer(k) <= 0:
			_bosalt(k)
		if o.canta_yer(k) <= 0:
			_sorun("çanta dolu, %s %d/%d" % [ESYA(k), _var(k), n])
			return false
		if o.gun - g0 > gunluk:
			_sorun("%s %d günde bulunamadı: %d/%d" % [ESYA(k), gunluk, _var(k), n])
			for l in o.yagma_yon.liste:
				if l.cont0.has(k) or (l.cont is Dictionary and l.cont.has(k)):
					_yaz("  kaynak %s (%.1f,%.1f) dolu=%s içi=%s yer=%d" % [l.name, l.x, l.z, l.full, l.cont, o.canta_yer(k)])
			return false
		var oldu := false
		if o.toplananlar.any(func(p): return p.alive and p.kind == k and not p.has("_yok") and Vector2(p.x - o.px, p.z - o.pz).length() < 40.0):
			oldu = await _yerden(k)
		if not oldu:
			match k:
				"kalas", "kontrplak", "celik":
					if o.insa_yon.say("bench") == 0:
						await _kur("bench")
					oldu = await _malzeme(k, n)
				"odun":
					oldu = await _balta() and await _kaynak(["tree", "dead"])
				"tas":
					oldu = await _yerden("tas") or (await _kazma() and await _kaynak(["rock"]))
				"demir", "disli", "boru":
					oldu = await _kazma() and await _kaynak(["scrap"])
				"dal":
					oldu = await _yerden("dal") or (await _balta() and await _kaynak(["tree", "dead"]))
				_:
					if k == "kumas" and o.bolge == "sessiz_vadi" and not o._bayrak.has("brg") and o._bayrak.has("cmp"):
						oldu = await _ali_takas()
					if not oldu:
						oldu = await _kasa(k)
					if not oldu and o.ESYAVERI.TARIF.any(func(r): return r.sonuc == k and not r.tezgah and o.lvl >= int(r.lvl)):
						oldu = await _uret(k)
					if not oldu:
						oldu = await _kasa()
					if not oldu:
						oldu = await _zombi_avi()
		if not oldu:
			# bugün kalmadı: ertesi günü bekle
			for p in o.toplananlar:
				p.erase("_yok")
			for d in o.dugumler:
				d.erase("_yok")
			for l in o.yagma_yon.liste:
				l.erase("_yok")
			o.tod = 0.9999
			await _kare(30)
	if n - once > 0:
		_yaz("topladı: %s %d (%d gün)" % [ESYA(k), n, o.gun - g0])
	return true


## Ali'den odunla kumaş al (günde 3 kez)
func _ali_takas() -> bool:
	var kt = o.kamp_yon
	var idx := -1
	for i in kt.TRADE.size():
		if kt.TRADE[i].t.has("kumas"):
			idx = i
	var st: Dictionary = kt._stok()
	if idx < 0 or int(st.n[idx]) <= 0:
		return false
	if _var("odun") < 4 and not await _topla("odun", 4):
		return false
	if not await _git(63.8, 117.8, 1.6, "Ali"):
		return false
	while int(st.n[idx]) > 0 and _var("odun") >= 4:
		st.n[idx] = int(st.n[idx]) - 1
		o.envanter["odun"] -= 4
		o.ver("kumas", 2)
	return true


func _zombi_avi() -> bool:
	var best = null
	var bd := 45.0
	for q in o.zombi_yon.liste:
		if q.has("insan") or (o.bolge == "sessiz_vadi" and not o._bayrak.has("brg") and q.z < 100.0) or q.has("_yok"):
			continue
		var d := Vector2(q.x - o.px, q.z - o.pz).length()
		if d < bd:
			bd = d
			best = q
	if best == null:
		return false
	best["_yok"] = 1
	var oz: int = o.oldurulen
	if not await _git(best.x, best.z, 2.4, "zombi", true):
		return true
	await _kare(4)
	if o.oldurulen > oz:
		oldur += o.oldurulen - oz
		for i in 4:
			var y = o.en_yakin_etkilesim()
			if y == null or not y.has("alive"):
				break
			o.etkilesim()
			await _kare(3)
	return true


var oldur := 0


# ------------------------------------------------------------ senaryo
func _oyna() -> void:
	gun0 = o.gun
	await _kare(20)
	_takim_ver()
	match o.bolge:
		"inis":
			await _inis()
			var bk := Time.get_ticks_msec()      # vadi paketi iniyor olabilir
			while is_instance_valid(o) and o.is_inside_tree() and o._gecis and Time.get_ticks_msec() - bk < 60000:
				await get_tree().process_frame
		"sessiz_vadi":
			if not o._bayrak.has("rec1") or not o.arac_yon.calisiyor():   # --zincir dönüşünde yeniden oynama
				await _vadi()
		"hapishane", "hapis_k", "hapis_b", "hapis_m", "hapis_z":
			await _hapis()
			return
		_:
			await _bolge()
	if is_instance_valid(o) and o.is_inside_tree() and o.bolge == "sessiz_vadi" and o._bayrak.has("rec1"):   # şehrin görevleri
		await _bolge()
	if is_instance_valid(o) and o.is_inside_tree():
		_sv_rapor("kalan")
		_yaz("OZET [%s] sorun=%d ana=%s" % [o.bolge, sorun, o.ana_gorev().get("t", "-")])
		if zincir and o.bolge != "inis":
			await _yola()
			return
		_bitti()


## --zincir: bölge bitince kamyonetle hikâyede sıradaki bölgeye gider, benzini kendisi arar
func _yola() -> void:
	var a = o.arac_yon
	var s: String = a.siradaki()
	if s == "hapishane" and int(o.gorev.get("hapishane:kemal.7", 0)) >= 2:   # adaya geçiş ayrı sınanıyor
		s = ""
	if s == "" or s == o.bolge:   # hikâye bitti: yarım yan görevi olan bölgeye dön
		s = ""
		for b in ["korkuteli", "panematikos", "fabrika"]:
			if b != o.bolge and not o._bayrak.has("zn_" + b):
				s = b
				break
		if s == "":
			_yaz("ZINCIR BITTI gün=%d seviye=%d" % [o.gun, o.lvl])
			_bitti()
			return
		o._bayrak["zn_" + s] = 1
	var gun_1: int = o.gun
	if int(o._bayrak.get("arcY", 0)) < a.ucret(s) and _var("benzin") < 1:
		if not await _topla("benzin", 1):
			_sorun("benzin bulunamadı (%s)" % o.bolge)
			o.envanter["benzin"] = 1
		_yaz("benzin bulundu (%d gün)" % (o.gun - gun_1))
	for deneme in 3:
		await _git(a.x, a.z + 1.6, 1.6, "kamyonet", true)
		if await _bas(func(y): return y.has("ix") and y.ix.id == "arac", "kamyonet"):
			break
	if not a.harita.visible:
		_sorun("kamyonet haritası açılmadı")
		_bitti()
		return
	a._doldur()
	for k in Oturum.BOLGELER:
		if Oturum.BOLGELER[k][0] == s:
			a.secili = k
	a._harita_ciz()
	_yaz("yola çıkıyor: %s · %s" % [s, a.bilgi.text])
	if a.git_b.disabled:
		_sorun("gidilemiyor: " + a.bilgi.text)
		_bitti()
		return
	a.git_b.pressed.emit()


func _inis() -> void:
	if not await _bekle_bayrak("inisDalga", 1, 150.0):
		_sorun("iniş dalgası bitmedi")
	if not await _bekle_bayrak("inisMur", 1, 40.0, true):
		_sorun("Yağız iniş alanına gelip konuşmadı")
	if not await _balta():
		_sorun("iniş haritasında balta yapılamıyor: dal %d taş %d" % [_var("dal"), _var("tas")])
	_yaz("iniş: balta tamam")
	if not await _bekle_bayrak("inisMur", 2, 40.0, true):
		_sorun("Yağız baltayı görmedi")
	await _git(10.0, 1.9, 0.9, "kuzey çıkışı")
	Oturum.devam = true
	for i in 200:
		o.joy_dy = -1.0
		await get_tree().process_frame
		if not is_instance_valid(o) or not o.is_inside_tree() or o.bolge != "inis" or o._gecis:
			print("YURU iniş çıkışı tamam")
			return
	_sorun("vadiye geçilemedi")


func _bekle_bayrak(k: String, v: int, sn: float, takip := false) -> bool:
	var t := 0.0
	while int(o._bayrak.get(k, 0)) < v and t < sn:
		if takip and o.pusu_yon.mk != null and Vector2(o.pusu_yon.mx - o.px, o.pusu_yon.mz - o.pz).length() > 3.5:
			var ok := await _git(o.pusu_yon.mx, o.pusu_yon.mz, 2.6, "Yağız'ı takip", true)
			if not ok:
				await _kare(30)
				t += 1.0
		await _kare(6)
		t += 0.2
	return int(o._bayrak.get(k, 0)) >= v


func _vadi() -> void:
	if not o._bayrak.has("murF"):
		o._bayrak["inisBit"] = 1
		if not await _bekle_bayrak("murF", 1, 90.0):
			_sorun("Yağız gelip konuşmadı")
	_yaz("Yağız ile konuşuldu, görev: " + str(o.ana_gorev().t))
	if not await _bekle_bayrak("ms", 2, 240.0, true):
		_sorun("Yağız kampa varamadı: murat (%.1f,%.1f)" % [o.pusu_yon.mx, o.pusu_yon.mz])
	_yaz("Yağız kampa vardı")
	await _konus("hatice")
	if int(o._bayrak.get("elfH", 0)) != 1:
		_sorun("Cansel Azra görevini vermedi")
	if not await _bekle_bayrak("ms", 4, 240.0, true):
		_sorun("Yağız Azra'nın izine götürmedi: murat (%.1f,%.1f)" % [o.pusu_yon.mx, o.pusu_yon.mz])
	_yaz("Yağız yaralandı, görev: " + str(o.ana_gorev().t))
	await _git(o.kamp_yon.elif_x, o.kamp_yon.elif_z + 6.0, 3.0, "Azra", true)
	for i in 120:
		if o.kamp_yon.ks >= 2:
			break
		var hz = null
		for z in o.kamp_yon.kus:
			if z in o.zombi_yon.liste and (hz == null or Vector2(z.x - o.px, z.z - o.pz).length() < Vector2(hz.x - o.px, hz.z - o.pz).length()):
				hz = z
		if hz != null:
			await _git(hz.x, hz.z, 1.6, "Azra'yı saran zombi", true)
			if Vector2(hz.x - o.px, hz.z - o.pz).length() < 3.0:
				hz.ch = true
		await _kare(15)
	if o.kamp_yon.ks < 2:
		_sorun("Azra kuşatması bitmedi: kalan %d" % o.kamp_yon.kalan())
	_sv_rapor("Azra kuşatması")
	await _git(o.kamp_yon.elif_x, o.kamp_yon.elif_z, 2.6, "Azra")
	if not await _bekle_bayrak("elf", 2, 20.0):
		_sorun("Azra bulunamadı")
	await _konus("hatice")
	await _kare(60)
	if int(o._bayrak.get("elf", 0)) != 3:
		_sorun("Azra teslim edilemedi")
	if int(o._bayrak.get("cmp", 0)) == 0:
		await _konus("hatice")
	if o._bayrak.has("evG"):
		for tur in 2:
			for e in [["odun", 10], ["dal", 4], ["tas", 3], ["kumas", 4]]:
				await _topla(e[0], e[1])
		await _kur("home")
		if o.insa_yon.say("home") == 0:
			_sorun("baraka kurulamadı")
		_yaz("baraka tamam, görev: " + str(o.ana_gorev().t))
	await _konus("cemal")
	await _konus("murat")
	_yaz("kamp bitti, görev: " + str(o.ana_gorev().t))
	await _zincir_kg()
	for id in ["u4", "u1", "u0", "u2"]:
		await _yan(id)
	if kopru_dahil:
		await _kopru()
	else:
		o._bayrak["brg"] = 1
		o.nehir_yon._kopru_guncelle()
	await _sehir()


func _yan(id: String) -> void:
	for n in o.npc_yon.liste:
		if n.id == id:
			for q in n.gorlar:
				if not await _gorev(n, q):
					return


func _gorev(n: Dictionary, q: Dictionary) -> bool:
	_sv_adim = str(q.n)
	await _konus(n.id)
	if int(o.gorev.get(q.qid, 0)) == 2:      # istediği zaten yapılmıştı: konuşunca bitti
		return true
	if str(q.t) != "rec" and int(o.gorev.get(q.qid, 0)) != 1:
		_sorun("%s · %s alınamadı" % [n.ad, q.n])
		return false
	if q.t == "bring":
		for i in 2:
			for k in q.it:
				if _var(k) < int(q.it[k]):
					await _topla(k, int(q.it[k]))
	elif q.t == "oldur":
		for i in 90:
			if o.npc_yon._sart(q):
				break
			if not await _zombi_avi():
				for z in o.zombi_yon.liste:
					z.erase("_yok")
				await _git(n.x + randf_range(-25, 25), n.z + randf_range(-25, 25), 3.0, "av", true)
				await _kare(60)
	elif q.t == "clear":
		for kmp in o.zombi_yon.KAMPLAR:
			if str(kmp.bayrak).ends_with("%d_temiz" % int(q.get("cid", 0))):
				for y in kmp.yer:
					await _git(float(y[0]), float(y[1]), 3.0, str(kmp.ad))
					await _kare(10)
	if q.t != "rec" or int(o.gorev.get(q.qid, 0)) != 2:
		await _konus(n.id)
	if q.t == "wave":
		var t := 0.0
		while not o.npc_yon.dalga.is_empty() and t < 400.0:
			await _kare(15)
			t += 0.5
		if t >= 400.0:
			_sorun("dalga bitmedi: %s, kalan zombi %d" % [q.n, o.zombi_yon.liste.filter(func(z): return z.has("dalgaz")).size()])
			for z in o.zombi_yon.liste:
				if z.has("dalgaz"):
					_yaz("  kalan (%.1f,%.1f)" % [z.x, z.z])
		await _konus(n.id)
	await _kare(60)
	if int(o.gorev.get(q.qid, 0)) == 2:
		_yaz("görev tamam: %s · %s" % [n.ad, q.n])
		_sv_rapor(str(q.n))
		return true
	_sorun("bitmedi: %s · %s" % [n.ad, q.n])
	return false


func _kur(k: String) -> bool:
	var y: Dictionary = o.insa_yon.YAPILAR[k][2]
	for id in y:
		if _var(id) < int(y[id]):
			await _topla(id, int(y[id]))
	o.insa_yon.basla(k)
	for i in 16:
		o.fx = cos(i * TAU / 16.0)
		o.fz = sin(i * TAU / 16.0)
		o.insa_yon._guncelle()
		if o.insa_yon.gecerli:
			break
	for d in 8:
		if o.insa_yon.gecerli:
			break
		await _git(o.px + randf_range(-6, 6), o.pz + randf_range(-6, 6), 1.5, "kurulum yeri", true)
		for i in 16:
			o.fx = cos(i * TAU / 16.0)
			o.fz = sin(i * TAU / 16.0)
			o.insa_yon._guncelle()
			if o.insa_yon.gecerli:
				break
	if not o.insa_yon.gecerli:
		_sorun("%s kurulacak yer bulunamadı" % o.insa_yon.YAPILAR[k][0])
		o.insa_yon.iptal()
		return false
	var once: int = o.insa_yon.say(k)
	o.insa_yon._onayla()
	for i in 30 * 45:
		await _kare()
		if o.insa_yon.say(k) > once:
			return true
		if i % 60 == 59 and o.zombi_yon.liste.any(func(z): return not z.has("insan") and Vector2(z.x - o.px, z.z - o.pz).length() < 3.0):   # inşaatı bölen zombi
			for z in o.zombi_yon.liste:
				z.erase("_yok")
			await _zombi_avi()
			await _git(o.insa_yon.insaat.get("x", o.px), o.insa_yon.insaat.get("z", o.pz), 2.5, "inşaat", true)
	_sorun("%s inşaatı bitmedi" % o.insa_yon.YAPILAR[k][0])
	return false


## Mehmet'in emaneti, köprüdeki üçler, dürbün, Cansel, Talha (kopru_gor.gd)
func _zincir_kg() -> void:
	var K = o.kg_yon
	for i in 90:
		var s := int(o._bayrak.get("kg", 0))
		if s >= 10 or o._bayrak.has("brgInfo"):
			break
		_sv_adim = "köprü zinciri %d" % s
		if s != int(_sv.get("_kg", -1)):
			_sv["_kg"] = s
			_sv["_kgi"] = i
			_yaz("köprü zinciri %d: %s" % [s, str(o.ana_gorev().t)])
		elif i - int(_sv["_kgi"]) > 25:
			_sorun("köprü zinciri %d adımında takıldı: %s" % [s, str(o.ana_gorev())])
			return
		match s:
			0, 2, 4: await _konus("cemal")
			6: await _konus("hatice")
			7, 9: await _konus("u3")
			1:
				var h: Vector2 = K.EMANET_YER
				await _git(h.x, h.y, 2.5, "emanet", true)
				await _kare(20)
				if not K._hdf.is_empty():
					K._hdf.ch = true
					await _git(K._hdf.x, K._hdf.z, 1.6, "emanetçi", true)
				for p in o.toplananlar:
					if p.alive and p.has("emanet"):
						await _yerden(p.kind)
			3:
				var m: Vector2 = o.nehir_yon.nokta(-10.5)
				await _git(m.x, m.y, 2.0, "köprü başı", true)
				for q in K._uc:
					if q in o.zombi_yon.liste:
						q.ch = true
						await _git(q.x, q.z, 1.6, "üçler", true)
				await _kare(30)
			5:
				var n: Vector2 = o.nehir_yon.nokta(-6.0)
				await _git(n.x, n.y, 1.4, "dürbün yeri")
				if not await _bas(func(y): return y.has("ix") and y.ix.id == "kopru", "dürbün"):
					return
				await _kare(20)
			8: await _uzaktan_vur()
	if not o._bayrak.has("brgInfo"):
		_sorun("köprü zinciri bitmedi: " + str(o.ana_gorev()))
	for id in ["hatice", "cemal"]:
		await _konus(id)


## Karşı barikattaki zombileri bu yandan gerçek silahla vurur
func _uzaktan_vur() -> void:
	var N = o.nehir_yon
	var y: Vector2 = N.nokta(-(N.bosluk() + 1.3))
	await _git(y.x, y.y, 1.0, "köprü ağzı", true)
	for t in 240:
		var hz = null
		for q in o.zombi_yon.liste:
			if q.has("kop") and (hz == null or Vector2(q.x - o.px, q.z - o.pz).length() < Vector2(hz.x - o.px, hz.z - o.pz).length()):
				hz = q
		if hz == null or Vector2(hz.x - o.px, hz.z - o.pz).length() > 9.0:
			await _kare(10)
			if hz == null and t > 12:
				return
			continue
		var en := -1
		for i in o.aletler.size():
			var id: String = o.aletler[i].id
			var T: Dictionary = o.ALETLER[id]
			if (id == "tabanca" and (o.mag > 0 or _var("mermi") > 0 or _var("sarjor") > 0)) or (T.has("zip") and _var("zipkin") > 0) or (id == "sapan" and _var("tas") > 0):
				en = i
		if en < 0:
			_sv["cephane"] = int(_sv.get("cephane", 0)) + 1
			o.envanter["tas"] = _var("tas") + 10
			if not o._alet_var("sapan"):
				o.aletler.append({"id": "sapan", "dur": 60.0})
			continue
		o.alet_i = en
		o.fx = (hz.x - o.px) / 1.0
		o.fz = (hz.z - o.pz) / 1.0
		var l := Vector2(o.fx, o.fz).length()
		o.fx /= l
		o.fz /= l
		if o.bekleme <= 0.0:
			o.vur()
		await _kare(4)


func _nobet_tut() -> void:
	var K = o.kg_yon
	var n: int = K._nobet()
	_sv_adim = "köprü nöbeti %d" % n
	if n < 0:
		await _kare(20)
		return
	_yaz("nöbet %d: %s" % [n + 1, str(o.ana_gorev().t)])
	var g0: int = o.gun
	var h: Vector2 = K.nobet_hedef()
	match n:
		0, 4: await _uzaktan_vur()
		1:
			for i in 3:
				await _kare(10)
				for p in o.toplananlar:
					if p.alive and p.has("kn"):
						await _git(p.x, p.z, 0.9, "kalas bağı")
						for j in 5:
							if p.alive:
								o.etkilesim()
								await _kare(5)
						break
		2:
			o.envanter["konserve"] = maxi(2, _var("konserve"))
			o.envanter["su"] = maxi(1, _var("su"))
			await _kare(30)
			await _konus("u3")
		3:
			await _git(h.x, h.y, 1.5, "köprü başı", true)
			for i in 200:
				if K._nobet() != 3:
					break
				await _kare(15)
	await _kare(40)
	if K._nobet() == n and o.nehir_yon.yapiliyor():
		_sv["nobet_tekrar"] = int(_sv.get("nobet_tekrar", 0)) + 1
		if int(_sv["nobet_tekrar"]) > 12:
			_sorun("nöbet %d bitmiyor: %s" % [n + 1, str(o.ana_gorev())])
			o.tod = 0.9999
	else:
		_sv["nobet_tekrar"] = 0
		_yaz("nöbet %d bitti (gün %d→%d)" % [n + 1, g0, o.gun])
		_sv_rapor("köprü nöbeti %d" % (n + 1))


func _kopru() -> void:
	var nh = o.nehir_yon
	var g0: int = o.gun
	var m0 := sure
	while not o._bayrak.has("brg") and o.gun - g0 < 60:
		if nh.yapiliyor():
			await _nobet_tut()
			continue
		if o.lvl < 5 or not o.insa_yon.masa_yakin():
			if o.insa_yon.say("bench") == 0:
				await _kur("bench")
		var eksik := {}
		for k in nh.GBLOK:
			var d: int = nh.ihtiyac(k) - int(nh.bd().get(k, 0))
			if d > 0:
				eksik[k] = d
		var asama0: int = nh.asama()
		for k in eksik:
			var kalan: int = eksik[k]
			while kalan > 0:
				var al := mini(kalan, {"kalas": 10, "kontrplak": 5, "tas": 15, "civi": 10, "celik": 4}[k])
				if not await _malzeme(k, al):
					_sorun("köprü malzemesi bulunamıyor: %s" % ESYA(k))
					return
				await _git(39.0, 101.0, 2.6, "köprü başı")
				var bir: int = mini(_var(k), kalan)
				nh._birak(k, bir)
				_yaz("köprüye bırakıldı: %s %d (gün %d, seviye %d)" % [ESYA(k), bir, o.gun, o.lvl])
				kalan -= bir
				await _kare(100)
				get_tree().paused = false
				if nh.yapiliyor():
					break
		_yaz("köprü bölümü %d malzemesi bitti (zombi %d)" % [asama0 + 1, oldur])
	if o._bayrak.has("brg"):
		_yaz("KÖPRÜ BİTTİ: %d gün, %.0f dakika oyun, %d zombi" % [o.gun - g0, (sure - m0) / 60.0, oldur])
	else:
		_sorun("köprü 60 günde bitmedi")


## Hammaddeyi topla, tezgâhta işle
func _malzeme(k: String, n: int) -> bool:
	if _var(k) >= n:
		return true
	var tarif := {"kalas": {"odun": 2}, "kontrplak": {"kalas": 2, "kumas": 1}, "celik": {"demir": 3}}
	if not tarif.has(k):
		return await _topla(k, n, 12)
	var lz := {"kalas": 3, "kontrplak": 4, "celik": 5}
	if o.lvl < lz[k]:
		_yaz("%s için seviye %d lazım (şu an %d), zombi avlıyor" % [ESYA(k), lz[k], o.lvl])
		while o.lvl < lz[k]:
			if not await _zombi_avi():
				o.tod = 0.9999
				await _kare(60)
	var ek := n - _var(k)
	for h in tarif[k]:
		if not await _malzeme(h, ek * int(tarif[k][h])):
			return false
	for y in o.insa_yon.yapilar:
		if y.k == "bench":
			await _git(y.x, y.z, 1.8, "tezgâh")
			break
	for r in o.ESYAVERI.TARIF:
		if r.sonuc == k:
			o.canta_ui.adet = ek
			o.canta_ui._yap(r, true)
			await _kare(3)
	return _var(k) >= n


func _sehir() -> void:
	if not await _git(30.0, 60.0, 2.0, "köprüden karşıya"):
		return
	_yaz("karşıya geçti, görev: " + str(o.ana_gorev().t))
	await _kare(200)
	var rb: Dictionary = o._bayrak.get("rqB", {})
	if rb.is_empty():
		_sorun("radyo görevi başlamadı")
	else:
		await _git(float(rb.x), float(rb.z), 1.2, "radyo binası")
		if await _bas(func(y): return y.has("bina"), "bina kapısı"):
			await _kare(20)
			for l in o.yagma_yon.liste.duplicate():
				if l.get("ic", false) and l.full and _var("radyo") == 0:
					o.px = l.x   # bina içinde yol ağı yok: rafın önüne geç
					o.pz = l.z + 0.9
					o.yagma_yon.ac(l)
					await _kare(2)
					o.yagma_yon.hepsini_al()
					o.yagma_yon.kapat()
					await _kare(2)
			if _var("radyo") == 0:
				_sorun("radyo binada çıkmadı")
			o.bina_yon.cik() if o.bina_yon.has_method("cik") else null
			await _kare(30)
			if o.ic:
				_sorun("binadan çıkılamadı")
	o.radyo_cal(true)
	await _kare(30 * 16)
	_yaz("radyo dinlendi, görev: " + str(o.ana_gorev().t))
	await _git(o.veri.kapi.belediye[2], o.veri.kapi.belediye[3], 0.8, "belediye")
	if await _bas(func(y): return y.has("bina"), "belediye kapısı"):
		await _kare(20)
		for l in o.yagma_yon.liste.duplicate():
			if l.get("ic", false) and l.full and l.cont is Dictionary and l.cont.has("atlasKayit"):
				o.px = l.x
				o.pz = l.z + 0.5
				await _kare(5)
				await _bas(func(y): return y.get("name") == "Belediye Telsiz Odası", "telsiz odası")
				o.yagma_yon.hepsini_al()
				o.yagma_yon.kapat()
				await _kare(4)
		o.bina_yon.cik()
		await _kare(10)
	await _kare(200)
	if not o._bayrak.has("rec1"):
		_sorun("Atlas kaydı alınamadı")
	_yaz("kayıt tamam, görev: " + str(o.ana_gorev().t))
	var a = o.arac_yon
	for k in ["arcB", "arcL", "arcA"]:
		var p: Array = a.PARCA[k]
		await _git(p[2], p[3], 1.7, str(p[0]))
		await _bas(func(y): return y.has("ix") and y.ix.id == k, str(p[0]))
	for k in a.GEREK:
		await _topla(k, int(a.GEREK[k]))
	for k in a.GEREK:
		await _topla(k, int(a.GEREK[k]))
	await _git(a.x, a.z, 2.6, "kamyonet")
	if await _bas(func(y): return y.has("ix") and y.ix.id == "arac", "kamyonet"):
		if not a.hazir():
			_sorun("kamyonet malzemesi tamam değil: " + str(o.envanter))
		await a._tamir()
	_yaz("kamyonet: %s, görev: %s" % [str(a.calisiyor()), o.ana_gorev().get("t", "-")])


# ------------------------------------------------------------ hapishane (binadan binaya geçer; sahne değişince bot yeniden başlar)
func _g(i: int) -> int:
	return int(o.gorev.get("hapishane:kemal" + ("" if i == 0 else ".%d" % i), 0))


func _ix(id: String) -> bool:
	for q in o.ix_liste:
		if q.id == id:
			if not await _git(q.x, q.z, q.r - 0.2, id):
				return false
			return await _bas(func(y): return y.has("ix") and y.ix.id == id, id)
	_sorun("etkileşim yok: " + id)
	return false


func _dusen(k: String) -> void:   # o eşyayı taşıyan zombileri bul, öldür, düşeni al
	for z in o.zombi_yon.liste.duplicate():
		if z.has("drop") and z.drop.has(k):
			await _git(z.x, z.z, 2.6, k + " taşıyan")
			await _kare(10)
			for i in 5:
				var y = o.en_yakin_etkilesim()
				if y != null and y.has("alive"):
					o.etkilesim()
					await _kare(4)
	for i in 6:
		if not o.toplananlar.any(func(p): return p.alive and p.kind == k):
			break
		await _yerden(k)


func _kasalar() -> void:
	for l in o.yagma_yon.liste:
		l.erase("_yok")
	for i in 30:
		if not await _kasa():
			break


func _cik() -> void:
	await _ix("cik")
	await _kare(300)


func _hapis() -> void:
	Oturum.bolge_ad = o.bolge
	o.envanter["mermi"] = maxi(20, _var("mermi"))
	match o.bolge:
		"hapis_k":
			await _konus("sukru")
			await _kasalar()
			await _konus("sukru")
			await _kare(20)
			await _konus("sukru")
			for i in 14:
				if not await _zombi_avi():
					break
			for z in o.zombi_yon.liste.duplicate():
				await _git(z.x, z.z, 2.0, "uyuyan zombi")
				await _kare(6)
			await _konus("sukru")
			_yaz("mutfak: yakıt %d, Şükrü %s/%s" % [_var("yakit"), o.gorev.get("hapis_k:sukru", 0), o.gorev.get("hapis_k:sukru.1", 0)])
			await _cik()
		"hapis_b":
			await _konus("halil")
			await _kare(20)
			await _konus("halil")
			if not o._bayrak.has("mavi"):
				await _dusen("hKey")
				await _ix("hucre7")
				await _kare(20)
				await _kasa("kartMavi")
			_yaz("B Blok: hKey %d mavi kart %d, Halil %s/%s" % [_var("hKey"), _var("kartMavi"), o.gorev.get("hapis_b:halil", 0), o.gorev.get("hapis_b:halil.1", 0)])
			await _cik()
		"hapis_m":
			await _dusen("kartKirmizi")
			await _kasalar()
			_yaz("müdür: boss %s kırmızı %d saat %d" % [o._bayrak.has("bossK"), _var("kartKirmizi"), _var("saat")])
			await _cik()
		"hapis_z":
			await _kasalar()
			await _kare(100)
			_yaz("bodrum: not %d %s" % [_var("dnot"), o._bayrak.has("dnotV")])
			await _cik()
		"hapishane":
			for adim in 40:
				_yaz("hapis görevi: " + str(o.ana_gorev().get("t")))
				if _g(0) < 2:
					await _konus("kemal")
					await _dusen("anahtar")
					await _konus("kemal")
					await _konus("kemal")
				elif _g(1) < 2:
					await _konus("kemal")
					if _g(1) < 2:
						await _ix("kapi_k")
						await _kare(300)
						return
					await _konus("kemal")
				elif _g(2) < 2:
					if _g(2) == 0:
						await _konus("kemal")
					if not o._bayrak.has("pwr"):
						if _var("yakit") == 0:   # ilaç çantası baştan vardı: mutfağa hiç uğramadı
							await _ix("kapi_k")
							await _kare(300)
							return
						await _ix("jen")
					await _konus("kemal")
				elif _g(3) < 2:
					if _g(3) == 0:
						await _konus("kemal")
					for i in 60:
						if int(o._bayrak.get("hapishane:kemal.3_n", 0)) >= 14:
							break
						if not await _zombi_avi():
							for z in o.zombi_yon.liste:
								z.erase("_yok")
							await _git(86.0 + randf_range(-12, 12), 90.0 + randf_range(-6, 10), 3.0, "avlu", true)
							await _kare(60)
					_yaz("avlu %s/14" % o._bayrak.get("hapishane:kemal.3_n", 0))
					await _konus("kemal")
				elif _g(4) < 2:
					if _g(4) == 0:
						await _konus("kemal")
					if not o._bayrak.has("mavi"):
						await _ix("kapi_b")
						await _kare(300)
						return
					await _konus("kemal")
				elif _g(5) < 2:
					if _g(5) == 0:
						await _konus("kemal")
					if not o._bayrak.has("bossK"):
						await _ix("kapi_m")
						await _kare(300)
						return
					await _konus("kemal")
				elif int(o.gorev.get("hapis_b:halil", 0)) == 1 and _var("saat") > 0:
					await _ix("kapi_b")
					await _kare(300)
					return
				elif _g(6) < 2:
					if _g(6) == 0:
						await _konus("kemal")
					if not o._bayrak.has("dnotV"):
						await _ix("bodrum")
						await _kare(30)
						await _ix("bodrum")
						await _kare(300)
						return
					await _konus("kemal")
				elif _g(7) < 2:
					for n in o.npc_yon.liste:
						if n.gorlar.size() > 7:
							await _gorev(n, n.gorlar[7])
				else:
					_sv_rapor("hapishane")
					_yaz("OZET hapishane sorun=%d saat=%s mektup=%d" % [sorun, o.gorev.get("hapis_b:halil", 0), _var("mektup")])
					if zincir:
						await _yola()
						return
					_bitti()
					return
			_sorun("hapishane adımları bitmedi")
			_bitti()


## Diğer bölgeler: görevleri sırayla yürüyerek bitir
func _bolge() -> void:
	var takilan := {}
	var ilerledi := true
	while ilerledi:
		ilerledi = false
		for n in o.npc_yon.liste.duplicate():
			for q in n.gorlar:
				if int(o.gorev.get(q.qid, 0)) == 2:
					continue
				if takilan.has(q.qid) or not o.npc_yon._kosul(q):
					break
				if await _gorev(n, q):
					ilerledi = true
				else:
					takilan[q.qid] = 1
					break
	for n in o.npc_yon.liste:
		for q in n.gorlar:
			if int(o.gorev.get(q.qid, 0)) != 2:
				_sorun("bitmeyen: %s · %s" % [n.ad, q.n])


## --hayat: açlık ve su gerçekten düşer, bot çantasındakini yiyip içer (yiyecek aramaya ayrıca çıkmaz)
var hayat := false
var _ye_t := 0.0

func _ye_ic() -> void:
	_ye_t -= 1.0 / 30.0
	if _ye_t > 0.0:
		return
	_ye_t = 2.0
	var Y: Dictionary = o.canta_ui.YEMEK
	for q in [["aclik", 0], ["su", 1]]:
		if float(o.get(q[0])) > 45.0:
			continue
		var en := ""
		for id in Y:
			if int(o.envanter.get(id, 0)) > 0 and float(Y[id][q[1]]) > 0.0 and float(Y[id][3]) <= 0.0 and (en == "" or Y[id][q[1]] > Y[en][q[1]]):
				en = id
		if en != "":
			o.canta_ui.kullan(en)
			_ol["yenen"] = int(_ol.get("yenen", 0)) + 1
	if q_bos("aclik") or q_bos("su"):
		_ol["bitik"] = float(_ol.get("bitik", 0.0)) + 2.0

func q_bos(k: String) -> bool:
	return float(o.get(k)) <= 0.0


# ------------------------------------------------------------ ölçüm: zombi dışındaki can kaybı ve en düşük açlık/su (--olcum)
var _ol := {"aclik": 100.0, "su": 100.0, "isi": 100.0, "kayip": 0.0, "dovus": 0.0, "gun": 0}

var _ned := {}

func _olcum() -> void:
	if not "--olcum" in OS.get_cmdline_user_args():
		return
	_ol.aclik = minf(_ol.aclik, o.aclik)
	_ol.su = minf(_ol.su, o.su)
	var fark: float = o.can_max() - o.can
	if fark > 0.0 and fark <= 1.0:   # neden: kanama / zehir / üşüme / açlık
		var nd := "kan" if o.kanama > 0.0 else ("zehir" if o.zehir > 0.0 else ("üşüme" if o.hava_yon.usume >= 100.0 else ("açlık" if q_bos("aclik") or q_bos("su") else "başka")))
		_ned[nd] = float(_ned.get(nd, 0.0)) + fark
	if fark > 0.0:
		_ol["dovus" if fark > 1.0 else "kayip"] += fark
	if o.gun != _ol.gun:
		if not _ned.is_empty():
			print("OLCUM neden ", _ned)
		_ned = {}
		print("OLCUM gun %d açlık_min %.0f su_min %.0f yavaş_kayıp %.1f vuruş %.1f konserve %d su %d yenen %d aç_susuz_sn %.0f" % [o.gun, _ol.aclik, _ol.su, _ol.kayip, _ol.dovus, _var("konserve"), _var("su"), int(_ol.get("yenen", 0)), float(_ol.get("bitik", 0.0))])
		_ol = {"aclik": 100.0, "su": 100.0, "isi": 100.0, "kayip": 0.0, "dovus": 0.0, "gun": o.gun}
