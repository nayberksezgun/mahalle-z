extends Node
## Kamp NPC'leri: konuşma ve getirme görevleri (web: camps.js placeUNPC + görev kutusu).
## Veri: veri/npc.json (mapov.js bölge 6, u listesi).

const KARAKTER := preload("res://kodlar/karakter.gd")
const DIYALOG := preload("res://kodlar/diyalog.gd")
const HUD := preload("res://kodlar/hud.gd")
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
	for onek in ["yarali ", "hurdaci ", "usta ", " usta", "nobetci ", "sokak bekcisi ", "mahkum ", "reis ", "dr. ", "hanim", "amca"]:
		t = t.replace(onek, "")
	return t.strip_edges().replace(" ", "_").replace(".", "")


func kur(oyun: Node3D) -> void:
	o = oyun
	dlg = DIYALOG.new()
	dlg.process_mode = Node.PROCESS_MODE_ALWAYS
	o.add_child(dlg)
	var v = []
	var f := FileAccess.open("res://veri/npc.json" if o.bolge == "sessiz_vadi" else "res://veri/%s_npc.json" % o.bolge, FileAccess.READ)
	if f != null:
		v = JSON.parse_string(f.get_as_text())
	for d in v:
		var g: Array = GORUNUM.get(d.gorunum, GORUNUM["cem"])
		var k := KARAKTER.new()
		o.add_child(k)
		var slug := _slug(str(d.get("ad", "")))
		var ck := "k" if g[0] == "f" else "e"
		if str(d.get("gorunum", "")) == "mur":
			k.kur("m", "murat", false, true)
			k.tool_id = "zipkinAtici"
			k.gun_a = 0.75
		elif ResourceLoader.exists("res://varliklar/karakterler/npc_%s_%s.glb" % [slug, ck]):
			k.kur(g[0], "npc_" + slug, false, true)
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
	izleyici = o.hud.etiket(12, 800)
	izleyici.position = Vector2(66, 70)
	izleyici.size = Vector2(300, 60)
	izleyici.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	izleyici.visible = false
	o.hud.kok.add_child(izleyici)


func en_yakin(r: float):
	var best = null
	var bd := r
	for n in liste:
		var d := Vector2(n.x - o.px, n.z - o.pz).length()
		if n.id == "kemal":
			d -= 1.2   # parmaklığın arkasında: dışarıdan konuşulabilsin
		if d < bd:
			bd = d
			best = n
	return best


var dalga := {}
const DALGA_BOY := [5, 7, 9]


func _dalga_kare(dt: float) -> void:
	if dalga.is_empty():
		return
	var zy: Node = o.zombi_yon
	var canli := 0
	for z in zy.liste:
		if z.has("dalgaz"):
			canli += 1
	if canli > 0:
		return
	dalga.bekle = float(dalga.bekle) - dt
	if dalga.bekle > 0.0:
		return
	var no: int = int(dalga.no)
	if no >= DALGA_BOY.size():
		o._bayrak[str(dalga.q.qid) + "_dalga"] = 1
		o.hud.duyur("Dayandın!", "Konuş.", 3.0)
		dalga = {}
		return
	var n: Dictionary = dalga.n
	var sayi: int = DALGA_BOY[no]
	var y := 0
	for t in 120:
		if y >= sayi:
			break
		var a := randf() * TAU
		var r := 12.0 + randf() * 6.0
		var x: float = n.x + cos(a) * r
		var zz: float = n.z + sin(a) * r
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


func kare(dt: float) -> void:
	_dalga_kare(dt)
	for n in liste:
		var dx: float = o.px - n.x
		var dz: float = o.pz - n.z
		if dx * dx + dz * dz < 25.0:
			var a := atan2(dx, dz)
			n.yaw = lerp_angle(n.yaw, a, minf(1.0, dt * 4.0))
		var k: Node3D = n.node
		k.yaw = n.yaw
		k.poz()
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


func _izle() -> void:
	var yazi := ""
	for n in liste:
		var gq = _gecerli(n)
		if gq != null and _durum(n) == 1:
			var q: Dictionary = gq
			yazi = "GÖREV · %s\n%s" % [q.n, (_eksik(q) if q.get("t", "") == "bring" else q.h)]
			break
	izleyici.visible = yazi != ""
	izleyici.text = yazi


# ---------------- konuşma ----------------
func _son() -> void:
	o.get_tree().paused = false


func konus(n: Dictionary) -> void:
	o._bayrak["sohbet"] = 1
	o.get_tree().paused = true
	var ad: String = n.ad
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
		dlg.soyle(ad, q.done, [], _son)
		return
	if d == 1:
		_aktif(n, q)
		return
	# henüz alınmadı
	var kilit := false
	if q.has("req") and int(o.gorev.get(o.on_ek() + str(q.req), 0)) != 2:
		kilit = true
	dlg.dizi(satirlar, func() -> void:
		if kilit:
			dlg.soyle(ad, q.lock, [], _son)
		else:
			dlg.soyle(ad, q.a, [
				["Kabul et", func() -> void:
					o.gorev[q.qid] = 1
					o.hud.duyur("Yeni görev", q.n)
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
	o.hud.duyur("Görev tamamlandı", q.n)
