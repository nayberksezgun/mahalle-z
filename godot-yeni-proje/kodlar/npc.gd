extends Node
## Kamp NPC'leri: konuşma ve getirme görevleri (web: camps.js placeUNPC + görev kutusu).
## Veri: veri/npc.json (mapov.js bölge 6, u listesi).

const KARAKTER := preload("res://kodlar/karakter.gd")
const DIYALOG := preload("res://kodlar/diyalog.gd")
const HUD := preload("res://kodlar/hud.gd")
const UIK := preload("res://kodlar/ui.gd")
# görünüm: ad -> [cins, renk tonu]
const MESLEK := {"u4": "ask", "u1": "itf", "u0": "isz", "u2": "dok", "u3": "cif"}
const GORUNUM := {
	"cem": ["m", Color(0.82, 0.86, 0.72)], "ali": ["m", Color(1.0, 0.82, 0.68)],
	"hat": ["f", Color(0.95, 0.82, 0.9)], "zey": ["f", Color(0.78, 0.95, 0.95)],
	"mur": ["m", Color(0.72, 0.88, 0.72)],
}

var o: Node3D
var liste: Array = []
var dlg: CanvasLayer
var izleyici: Label


## "YARALI KAZIM" -> "kazim" (özel NPC model dosyası: npc_<slug>_e/k.glb)
static func _slug(ad: String) -> String:
	var t := ad.to_lower()
	for p in [["ı", "i"], ["İ", "i"], ["i̇", "i"], ["ş", "s"], ["ğ", "g"], ["ü", "u"], ["ö", "o"], ["ç", "c"], ["â", "a"]]:
		t = t.replace(p[0], p[1])
	for onek in ["yarali ", "hurdaci ", "usta ", " usta", "nobetci ", " kaptan", "sokak bekcisi ", "mahkum ", "reis ", "dr. ", "hanim", "amca"]:
		t = t.replace(onek, "")
	t = t.strip_edges().replace(" ", "_").replace(".", "")
	return {"cansel": "hatice", "mehmet_cam": "cemal", "talha": "remzi", "azra": "elif", "yagiz": "murat"}.get(t, t)   # adları değişti, model dosyaları aynı


func kur(oyun: Node3D) -> void:
	o = oyun
	dlg = DIYALOG.new()
	dlg.process_mode = Node.PROCESS_MODE_ALWAYS
	o.add_child(dlg)
	var v = []
	var yv := "res://veri/yeni/%s_npc.json" % o.bolge   # bölge paketindekinin yerine geçen güncel görevler
	var f := FileAccess.open(yv if FileAccess.file_exists(yv) else "res://veri/npc.json" if o.bolge == "sessiz_vadi" else "res://veri/%s_npc.json" % o.bolge, FileAccess.READ)
	if f != null:
		v = JSON.parse_string(f.get_as_text())
	for d in v:
		var g: Array = GORUNUM.get(d.gorunum, GORUNUM["cem"])
		var k := KARAKTER.new()
		o.add_child(k)
		var slug: String = str(d.model) if d.has("model") else _slug(str(d.get("ad", "")))
		var ck := "k" if g[0] == "f" else "e"
		var yz := ""   # konuşma kutusundaki portre
		if str(d.get("gorunum", "")) == "mur":
			yz = "murat_e"
			k.kur("m", "murat", false, true)
			k.tool_id = "zipkinAtici"
			k.gun_a = 0.75
		elif ResourceLoader.exists("res://varliklar/karakterler/npc_%s_%s.glb" % [slug, ck]):
			yz = "npc_%s_%s" % [slug, ck]
			k.kur(g[0], "npc_" + slug, false, true)
		elif d.has("model"):
			yz = "%s_%s" % [KARAKTER.meslek_dosya(str(d.model)), ck]
			k.kur(g[0], str(d.model), false, true)
		else:
			k.kur(g[0], MESLEK.get(d.id, "isz"), false, MESLEK.has(d.id))
		var gl := MeshInstance3D.new()
		gl.mesh = Modeller._meshler_ham.get("shadow")
		gl.material_override = o._golge_mat(0.35)
		o.add_child(gl)
		var n: Dictionary = d.duplicate()
		n["yaw"] = float(d.yaw)
		n["node"] = k
		n["golge"] = gl
		n["yuz"] = yz
		n["x"] = float(d.x)
		n["z"] = float(d.z)
		var q = d.get("gor")
		var gq: Array = []
		if q is Dictionary and q.has("n"):
			gq.append(q)
		elif q is Array:
			for e in q:
				if e is Dictionary and e.has("n"):
					gq.append(e)
		for gi in gq.size():
			gq[gi]["qid"] = o.on_ek() + (str(d.id) if gi == 0 else "%s.%d" % [d.id, gi])
		n["gorlar"] = gq
		liste.append(n)
		k.position = Vector3(n.x, 0, n.z)
		k.yaw = n.yaw
		k.poz()
		gl.position = Vector3(n.x, 0, n.z)
	izleyici = o.hud.etiket(11, 800)
	izleyici.position = Vector2(8, 90)
	izleyici.size = Vector2(200, 0)   # mini haritanın düğmelerine değmesin
	izleyici.add_theme_color_override("font_color", Color("#cfc09a"))
	izleyici.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	izleyici.visible = false
	o.hud.kok.add_child(izleyici)


func en_yakin(r: float):
	var best = null
	var bd := r
	var hd: Vector2 = o.ana_hedef()
	for n in liste:
		var d := Vector2(n.x - o.px, n.z - o.pz).length()
		if n.id == "kemal":
			d -= 1.9   # parmaklığın arkasında: dışarıdan konuşulabilsin
		elif d < r and hd != Vector2.INF and Vector2(n.x, n.z).distance_to(hd) < 0.1:
			d -= 0.5   # görevin istediği kişi, yanındakinin gerisinde kalmasın
		if d < bd:
			bd = d
			best = n
	return best


var dalga := {}
const DALGA_BOY := {1: [5, 7, 9], 2: [5, 7, 9], 3: [6, 9, 12], 4: [8, 11, 14], 5: [9, 12, 16]}


func _dalga_kare(dt: float) -> void:
	if dalga.is_empty():
		return
	var zy: Node = o.zombi_yon
	var canli := 0
	for z in zy.liste:
		if z.has("dalgaz"):
			canli += 1
	if canli > 0:
		# uzakta takılıp kalan olursa yanına al: dalga hiç bitmiyordu
		dalga["sure"] = float(dalga.get("sure", 0.0)) + dt
		if float(dalga.sure) > 30.0:
			dalga["sure"] = 12.0
			var yr: Array = _dalga_yerleri(dalga.n)
			for z in zy.liste:
				if z.has("dalgaz") and not yr.is_empty() and Vector2(z.x - o.px, z.z - o.pz).length() > 7.0:
					var p2: Vector2 = yr[randi() % yr.size()]
					z.x = p2.x
					z.z = p2.y
					z.ch = true
		return
	dalga["sure"] = 0.0
	dalga.bekle = float(dalga.bekle) - dt
	if dalga.bekle > 0.0:
		return
	var no: int = int(dalga.no)
	var boy: Array = DALGA_BOY[zy.zorluk()]
	if no >= boy.size():
		o._bayrak[str(dalga.q.qid) + "_dalga"] = 1
		o.hud.duyur("Dayandın!", "Konuş.", 3.0)
		dalga = {}
		return
	var n: Dictionary = dalga.n
	var sayi: int = boy[no]
	var yer := _dalga_yerleri(n)
	var y := 0
	for t in 120:
		if y >= sayi:
			break
		var a := randf() * TAU
		var r := 12.0 + randf() * 6.0
		var x: float = n.x + cos(a) * r
		var zz: float = n.z + sin(a) * r
		if not yer.is_empty():
			var yp: Vector2 = yer[randi() % yer.size()]
			x = yp.x
			zz = yp.y
		if not zy._bos(x, zz):
			continue
		var q: Dictionary = zy.yarat(x, zz)
		q["dalgaz"] = 1
		q["kal"] = 1
		q["ch"] = true
		y += 1
	dalga.no = no + 1
	dalga.bekle = 3.0
	o.hud.duyur("%d. dalga" % (no + 1), "", 2.0)


## Dalganın doğacağı yerler: oyuncuya yürüyerek ulaşabilen, 9-17 m yol uzaklığındaki noktalar
func _dalga_yerleri(_n: Dictionary) -> Array:
	var zy: Node = o.zombi_yon
	var s := Vector2i(floori(o.px * 2.0), floori(o.pz * 2.0))
	var uz := {s: 0}
	var sira: Array = [s]
	var r: Array = []
	var i := 0
	while i < sira.size() and sira.size() < 5000:
		var c: Vector2i = sira[i]
		i += 1
		var u: int = uz[c]
		if u >= 18:
			r.append(Vector2((c.x + 0.5) / 2.0, (c.y + 0.5) / 2.0))
		if u >= 34:
			continue
		for k in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q: Vector2i = c + k
			if not uz.has(q) and zy._bos((q.x + 0.5) / 2.0, (q.y + 0.5) / 2.0):
				uz[q] = u + 1
				sira.append(q)
	return r


## Zombi öldü: "şu kadar zombi öldür" görevlerini say
func oldurme() -> void:
	for n in liste:
		for q in n.gorlar:
			if str(q.get("t", "")) == "oldur" and int(o.gorev.get(q.qid, 0)) == 1:
				var k: String = str(q.qid) + "_n"
				o._bayrak[k] = int(o._bayrak.get(k, 0)) + 1
				if int(o._bayrak[k]) == int(q.n2):
					o.hud.duyur("%s tamam" % q.n, "%s seni bekliyor." % UIK.ad_duz(str(n.ad)), 3.2)


## Şartı biten görev mi (bayrak / öldürme / temizlik / eşyayı bulma)
func _sart(q: Dictionary) -> bool:
	match str(q.get("t", "")):
		"bayrak":
			return o._bayrak.has(str(q.b))
		"oldur":
			return int(o._bayrak.get(str(q.qid) + "_n", 0)) >= int(q.n2)
		"temiz":
			return not o.zombi_yon.liste.any(func(z): return not z.has("insan"))
		"gorev":
			return int(o.gorev.get(str(q.g), 0)) == 2
		"var":
			return int(o.envanter.get(str(q.it2), 0)) > 0 or o._bayrak.has(str(q.get("b", "-")))
	return false


## Koşul: "u1" aynı bölgede, "korkuteli:u2.4" başka bölgede bitmiş görev
func _kosul(q: Dictionary) -> bool:
	if not q.has("req"):
		return true
	var r := str(q.req)
	return int(o.gorev.get(r if ":" in r else o.on_ek() + r, 0)) == 2


var kare_n := 0


func kare(dt: float) -> void:
	_dalga_kare(dt)
	kare_n += 1
	for n in liste:
		var dx: float = o.px - n.x
		var dz: float = o.pz - n.z
		if dx * dx + dz * dz > 420.0 and n.has("yrK") and (kare_n + int(n.x)) % 20 != 0:   # ekranın çok dışında: poz hesaplama
			continue
		if dx * dx + dz * dz < 25.0 and not n.has("sv") and not n.has("kac"):   # dövüşürken zombiye bakar
			var a := atan2(dx, dz)
			n.yaw = lerp_angle(n.yaw, a, minf(1.0, dt * 4.0))
		var k: Node3D = n.node
		var ky := Vector2(n.x, n.z)
		if ky.distance_to(n.get("yrK", ky)) > 0.02:   # yürüyen (peşinden gelen) kişi
			n["yrT"] = 4.0
		n["yrK"] = ky
		n["yrT"] = maxf(0.0, float(n.get("yrT", 0.0)) - dt)
		k.yaw = n.yaw
		k.poz()
	if kare_n % 10 == 0:
		_izle()


# ---------------- görev takibi ----------------
## Geçerli görev: ilk bitmemiş; hepsi bittiyse sonuncusu. Yoksa null.
func _gecerli(n: Dictionary):
	var gl: Array = n.gorlar
	if gl.is_empty():
		return null
	for q in gl:
		if int(o.gorev.get(q.qid, 0)) != 2:
			return q
	return gl[gl.size() - 1]


func _durum(n: Dictionary) -> int:
	var q = _gecerli(n)
	if q == null:
		return 0
	return int(o.gorev.get(q.qid, 0))


func _eksik(q: Dictionary) -> String:
	var s := []
	for k in q.it:
		var var_: int = int(o.envanter.get(k, 0))
		var ad: String = o.ESYALAR.get(k, [k])[0]
		s.append("%s %d/%d" % [ad, mini(var_, int(q.it[k])), int(q.it[k])])
	return ", ".join(s)


const YAN_COK := 3      # can çubuğunun altında en çok bu kadar yan görev; gerisi Görevler listesinde


func _izle() -> void:
	var l := PackedStringArray()
	for n in liste:
		var gq = _gecerli(n)
		if gq != null and _durum(n) == 1:
			var q: Dictionary = gq
			var ek: String = _eksik(q) if q.get("t", "") == "bring" else ""   # uzun açıklama Görevler listesinde
			if q.get("t", "") == "oldur":
				ek = "Zombi %d/%d" % [mini(int(q.n2), int(o._bayrak.get(str(q.qid) + "_n", 0))), int(q.n2)]
			if _sart(q):
				ek = "Tamam. %s ile konuş." % UIK.ad_duz(str(n.ad))
			l.append("• " + tr(str(q.n) + (": " + ek if ek != "" else "")))
	var bg: Dictionary = preload("res://kodlar/balik_gorev.gd").gorev(o)      # Mehmet Çam'ın balık işi
	if not bg.is_empty():
		l.append("• " + tr(str(bg.n) + (": " + str(bg.ek) if str(bg.ek) != "" else "")))
	var ug: String = o.ug_yon.satir() if o.ug_yon != null else ""      # üstekilerin işi
	if ug != "":
		l.insert(0, "• " + ug)
	izleyici.visible = not l.is_empty() and o.bolge != "ogretici"
	if o.dg_chip != null:
		izleyici.modulate.a = o.dg_chip.modulate.a
	izleyici.position = Vector2(12, o.hud.gorev_ust() + 4.0)
	var y := "\n".join(l.slice(0, YAN_COK))
	if y != izleyici.text:
		izleyici.text = y
		izleyici.size = Vector2(200, 0)


# ---------------- konuşma ----------------
func _son() -> void:
	o.get_tree().paused = false


func konus(n: Dictionary) -> void:
	o._bayrak["sohbet"] = 1
	o.get_tree().paused = true
	var ad: String = n.ad
	if n.id == "murat_f" and o.bolge == "inis":
		o.inis_yon.murat_konus()
		return
	if o.us_yon.konus(n) or o.kis_yon.konus(n) or o.olay_yon.konus(n):
		return
	if o.final_yon != null and o.final_yon.konus(n):
		return
	if o.kasaba_yon != null and o.kasaba_yon.konus(n):
		return
	if o.celik_yon != null and o.celik_yon.konus(n):
		return
	if o.coban_yon != null and o.coban_yon.konus(n):
		return
	if o.yan_yon != null and o.yan_yon.konus(n):
		return
	if o.degir_yon != null and o.degir_yon.konus(n):
		return
	if o.sanat_yon != null and o.sanat_yon.konus(n):
		return
	if o.suru_yon != null:
		o.suru_yon.konus(n, dlg, _son)
		return
	if n.id == "tarkan":
		preload("res://kodlar/tarkan.gd").konus(o, dlg, _son)
		return
	if n.get("kamp", false):
		o.kamp_yon.konus(n)
		return
	var satirlar: Array = []
	for t in n.ln:
		satirlar.append([ad, t])
	if n.get("gor") is Dictionary and n.gor.has("brg") and o.nehir_yon.var_mi:
		o.nehir_yon.remzi_konus(n, dlg, _son)
		return
	var q = _gecerli(n)
	var d := _durum(n)
	if q == null:
		dlg.dizi(satirlar, _son)
		return
	if d == 2:
		dlg.soyle(ad, q.get("done", "Yolun açık olsun."), [], _son)
		return
	if d == 1:
		_aktif(n, q)
		return
	# henüz alınmadı
	var kilit := false
	if not _kosul(q):
		kilit = true
	dlg.dizi(satirlar, func() -> void:
		if kilit:
			dlg.soyle(ad, q.get("lock", "Sonra konuşuruz."), [], _son)
		elif q.get("t", "") == "rec":   # kayıt dinleme: ayrıca kabul etmeye gerek yok
			o.gorev[q.qid] = 1
			_aktif(n, q)
		else:
			dlg.soyle(ad, q.a, [
				["Kabul et", func() -> void:
					o.gorev[q.qid] = 1
					for vk in q.get("ver", {}):
						o.ver(vk, int(q.ver[vk]))
					o.hud.duyur("Yeni görev", q.n)
					Ses.cal("gorevYeni", 0.9)
					_son()],
				["Şimdi değil", _son],
			], _son))


func _aktif(n: Dictionary, q: Dictionary) -> void:
	var ad: String = n.ad
	if q.get("t", "") == "bring":
		var tamam := true
		for k in q.it:
			if int(o.envanter.get(k, 0)) < int(q.it[k]):
				tamam = false
		if tamam:
			dlg.soyle(ad, q.ok, [], func() -> void:
				_tamamla(n, q)
				_son())
		else:
			dlg.soyle(ad, q.r + "\n(%s)" % _eksik(q), [], _son)
	elif q.get("t", "") == "rec":
		dlg.soyle(ad, q.a, [["Dinle", func() -> void:
			_son()
			o.rec_cal(int(q.get("rec", 0)), func() -> void:
				_tamamla(n, q))
			], ["Sonra", _son]], _son)
	elif str(q.get("t", "")) in ["bayrak", "oldur", "temiz", "var", "gorev"]:
		if _sart(q):
			dlg.soyle(ad, q.ok, [], func() -> void:
				_tamamla(n, q)
				_son())
		else:
			dlg.soyle(ad, q.r, [], _son)
	elif q.get("t", "") == "wave":
		if o._bayrak.has(str(q.qid) + "_dalga"):
			dlg.soyle(ad, q.ok, [], func() -> void:
				_tamamla(n, q)
				_son())
		elif dalga.is_empty():
			dlg.soyle(ad, q.get("b", "Hazır mısın?"), [["Başla", func() -> void:
				dalga = {"n": n, "q": q, "no": 0, "bekle": 2.0}
				o.hud.duyur("Dalga geliyor!", "Dayan.", 2.5)
				_son()], ["Sonra", _son]], _son)
		else:
			dlg.soyle(ad, q.r, [], _son)
	else:
		# haydut pususu / kamp temizleme
		var bay: String = o.on_ek() + ("c%d_temiz" % int(q.get("cid", 0)))
		if o._bayrak.has(bay) or o._bayrak.has(o.on_ek() + n.id + "_temiz"):
			dlg.soyle(ad, q.ok, [], func() -> void:
				_tamamla(n, q)
				_son())
		else:
			dlg.soyle(ad, q.r, [], _son)


func _tamamla(n: Dictionary, q: Dictionary) -> void:
	if q.has("it"):
		for k in q.it:
			o.envanter[k] = int(o.envanter.get(k, 0)) - int(q.it[k])
			if o.envanter[k] <= 0:
				o.envanter.erase(k)
	for k in q.get("rw", {}):
		var s: int = int(q.rw[k])
		var al: int = o.ver(k, s)
		if al < s:
			o.yere_birak(k, s - al)
	o.xp_ekle(int(q.get("xp", 0)))
	if q.has("fin"):
		o.olay(str(q.fin))
	o.gorev[q.qid] = 2
	o.hud.duyur("Görev tamamlandı", str(q.n) + (" · Yeni tarif: Dikiş Makinesi Çivi Atar" if str(q.qid) == "u1" else ""))
	Ses.cal("gorevTamam", 0.9)
