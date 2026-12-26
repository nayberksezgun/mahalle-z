extends CanvasLayer
## Kasa, çöp konteyneri, tır, araç bagajı ve uçak enkazı: "ara" penceresi (web: openLoot / roll).
## Veri: veri/yagma.json (web dünyasından alınan 27 yer + eşya tabloları).

const UI := preload("res://kodlar/ui.gd")
const ESYA := preload("res://kodlar/esya.gd")
const KATLI := ["demir", "civi", "kumas", "odun"]

var o: Node3D
var liste: Array = []
var tablo: Dictionary = {}
var panel: PanelContainer
var baslik: Label
var icerik: VBoxContainer
var mesaj: Label
var aktif = null


func _init() -> void:
	layer = 34
	process_mode = Node.PROCESS_MODE_ALWAYS


## Görevle konan özel eşya (npc görevindeki "koy": {b, ad, it})
func gorev_esyasi() -> void:
	for dosya in ["hapis_b", "hapis_k", "hapishane"]:
		var y := "res://veri/yeni/%s_npc.json" % dosya
		if not FileAccess.file_exists(y):
			continue
		for d in JSON.parse_string(FileAccess.get_file_as_string(y)):
			var gl = d.get("gor")
			for i in (gl.size() if gl is Array else 0):
				var q: Dictionary = gl[i]
				if not q.has("koy") or str(q.koy.b) != o.bolge:
					continue
				var qid := "%s:%s" % [dosya, str(d.id) if i == 0 else "%s.%d" % [d.id, i]]
				if int(o.gorev.get(qid, 0)) != 1 or o._bayrak.has(qid + "_koy"):
					continue
				for l in liste:
					if str(l.name) == str(q.koy.ad):
						if not l.cont is Dictionary:
							l["cont"] = {}
						l.cont[str(q.koy.it)] = 1
						l.full = true
						o._bayrak[qid + "_koy"] = 1
						break


func kur(oyun: Node3D) -> void:
	o = oyun
	var f := FileAccess.open("res://veri/yagma.json" if o.bolge == "sessiz_vadi" else "res://veri/%s_yagma.json" % o.bolge, FileAccess.READ)
	var v = JSON.parse_string(f.get_as_text())
	tablo = v.loot
	for y in v.yerler:
		if o.bolge == "sessiz_vadi" and str(y.name) == "Belediye Telsiz Odası" and o.yeni_bina_yon != null:
			continue   # kayıt artık Eski Belediye binasının içinde
		var l: Dictionary = y.duplicate(true)
		l["full"] = bool(y.get("full", true))
		l["cnt"] = 0
		l["nz"] = false
		if l.cont is Dictionary:
			l["r"] = maxf(float(l.r), 1.7)   # görev eşyası olan kutu biraz uzaktan da açılsın
			l["cont"] = _tam(l.cont)
		else:
			l["cont"] = null
		l["cont0"] = (l.cont as Dictionary).duplicate() if l.cont != null else {}
		liste.append(l)
	panel = UI.tahta_panel()
	panel.visible = false
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -176
	panel.offset_right = 176
	Oturum.panel_sigdir(panel, -230, 200)
	add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	panel.add_child(vb)
	baslik = UI.etiket("", 21, UI.AH_YAZI, 900)
	baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(baslik)
	vb.add_child(UI.etiket("Almak istediğine dokun", 12, Color("#c9bfa6"), 700))
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	icerik = VBoxContainer.new()
	icerik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	icerik.add_theme_constant_override("separation", 6)
	sc.add_child(icerik)
	mesaj = UI.etiket("", 13, Color("#f0b04a"), 800)
	mesaj.custom_minimum_size.y = 18
	vb.add_child(mesaj)
	var alt := HBoxContainer.new()
	alt.add_theme_constant_override("separation", 8)
	var hepsi := UI.tahta_dugme("Hepsini al", true, 48, 16)
	hepsi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hepsi.pressed.connect(hepsini_al)
	alt.add_child(hepsi)
	var kp := UI.tahta_dugme("Kapat", false, 48, 16)
	kp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kp.pressed.connect(kapat)
	alt.add_child(kp)
	vb.add_child(alt)


static func _tam(d: Dictionary) -> Dictionary:
	var r := {}
	for k in d:
		r[k] = d[k] if d[k] is String else int(d[k])
	return r


# web: roll0
const KASAP := {"kasapRaf": [["deri", 4], ["ip", 2], ["kumas", 2], ["etKuru", 1], ["bandaj", 1]], "kasapBuz": [["etKuru", 3], ["curuk", 3], ["su", 3], ["konserve", 1]],
	"silahDolap": [["mermi", 4], ["sarjor", 1], ["zipkin", 2], ["bandaj", 1]], "kanit": [["konserve", 2], ["pil", 1], ["kumas", 2], ["mesale", 1], ["bakir", 1]],
	"eczaRaf": [["bandaj", 5], ["su", 1], ["kumas", 1], ["ilkYardim", 0.7]], "okulDolap": [["kumas", 3], ["ip", 2], ["pil", 1], ["konserve", 1], ["petSise", 1], ["okulCanta", 0.4]],
	"pompa": [["benzin", 3], ["yakit", 2], ["petSise", 1]]}


## Bolluk ayarı: kutudan çıkan her parçanın kalma ihtimali (listede olmayan hep kalır). Görevlerin istediği
## ip, pil, bakır, boru, dişli, yakıt kısılmaz; yemek ve su en çok kısılır, balık, av ve tarla işe yarasın.
const KAL := {"konserve": 0.32, "su": 0.40, "makarna": 0.45, "pirinc": 0.5, "sebze": 0.6, "etKuru": 0.6, "cay": 0.4, "termos": 0.6, "bandaj": 0.45, "kumas": 0.6, "civi": 0.6, "demir": 0.75, "odun": 0.6, "tohum": 0.7}


func _kis(got: Dictionary) -> void:
	var gk := gorev_eksigi()
	var giden := ""
	for k in got.keys():
		if not KAL.has(k) or k == gk:
			continue
		var kalan := 0
		for i in int(got[k]):
			if randf() < float(KAL[k]) * (0.8 if Oturum.gercekci() else 1.0):
				kalan += 1
		if kalan == 0:
			giden = k
			got.erase(k)
		else:
			got[k] = kalan
	if got.is_empty() and giden != "" and randf() < 0.5:      # kutuların çoğu bomboş çıkmasın: yarısında ufak bir şey kalır
		got["civi" if giden in ["konserve", "su", "makarna", "pirinc", "sebze", "etKuru", "cay", "termos"] and randf() < 0.5 else ("bosKonserve" if giden == "konserve" else ("petSise" if giden == "su" else giden))] = 1


func zar(kind: String) -> Dictionary:
	if o._bayrak.has("tur") and not KASAP.has(kind) and kind != "truck" and randf() < 0.55:      # ikinci tur: eşyalar başka yerlerde
		kind = tablo.keys().filter(func(k): return k != "truck").pick_random()
	var tb: Array = KASAP[kind] if KASAP.has(kind) else tablo.get(kind, tablo.crate)
	var top := 0.0
	for a in tb:
		top += a[1]
	var n := (4 + randi() % 3) if kind == "truck" else (1 + (1 if randf() < 0.5 else 0))
	var got := {}
	for i in n:
		var r := randf() * top
		for a in tb:
			r -= a[1]
			if r < 0.0:
				var c := (1 + randi() % 2) if a[0] in KATLI else 1
				got[a[0]] = int(got.get(a[0], 0)) + c
				break
	_kis(got)
	if kind == "kasapRaf" and not o._bayrak.has("satirB"):   # ilk açılan kasap tezgâhında satır kesin var
		o._bayrak["satirB"] = 1
		got["__tool"] = "satir"
	if kind == "fridge" and randf() < 0.04 and not o._alet_var("satir"):
		got["__tool"] = "satir"
	if Oturum.gercekci():   # mermi kıt
		for k in ["mermi", "sarjor"]:
			if got.has(k) and randf() < 0.5:
				got.erase(k)
	return got


func ac(l: Dictionary) -> void:
	if l.get("olum", false) and o.eski_sen_yakin():
		o.ipucu("Eski sen eşyalarını taşıyor. Önce onu alt et!")
		return
	Ses.cal("door" if str(l.kind) in ["car", "truck", "carwreck"] else "sandik", 0.7)
	if l.get("trap", 0):
		o.alarm_baslat()
	if l.cont == null:
		l.cont = zar(l.kind)
		if str(l.kind) in ["car", "truck", "carwreck"] and int(o._bayrak.get("arc", 0)) == 1:
			var bos_depo: bool = int(o._bayrak.get("arcY", 0)) == 0 and int(o.envanter.get("benzin", 0)) == 0
			if bos_depo or randf() < 0.35:
				l.cont["benzin"] = 1
		for k in l.get("ek", {}):   # görev eşyası: ilk açılışta kesin çıkar
			l.cont[k] = int(l.cont.get(k, 0)) + int(l.ek[k])
	l.cont.erase("cakmak")
	_not_koy(l)
	_gorev_yardimi(l)
	var rb: Dictionary = o._bayrak.get("rqB", {})
	if int(o._bayrak.get("rq", 0)) == 1 and not rb.is_empty() and str(rb.k) == o.bolge and o.ic and int(o.bina_yon.aktif.get("bi", -1)) == int(rb.bi) \
			and not o._bayrak.has("atlas") and not (o._bayrak.has("rqPut") and int(o._bayrak.rqPut) == o.gun) and int(o.envanter.get("radyo", 0)) == 0 and not l.get("olum", false):
		l.cont["radyo"] = 1
		o._bayrak["rqPut"] = o.gun
	if not l.nz:
		l.nz = true
		if not o.egiliyor and Oturum.meslek_id() != "isz":
			o.zombi_yon.ses(o.px, o.pz, 6.0)
	if l.cont.is_empty():
		_bitir(l)
		o.ipucu("Boş. Biri senden önce bakmış.")
		return
	aktif = l
	baslik.text = l.name if l.name != null else "Kutu"
	mesaj.text = ""
	o.get_tree().paused = true
	panel.visible = true
	_ciz()


const YARDIM := ["bakir", "ip", "demir", "pil", "fener", "kumas", "konserve", "su", "bandaj", "telefon", "civi", "makarna", "ilkYardim", "disli", "boru", "jenParca", "yakit"]


## Getir görevinde eksik kalan sıradan malzeme, ilk kez açılan kutulardan daha sık çıksın (günlerce arama olmasın)
func _gorev_yardimi(l: Dictionary) -> void:
	# köprü bitene kadar kumaş (kontrplak için) kutularda daha sık çıksın
	if not l.get("olum", false) and o.bolge == "sessiz_vadi" and o._bayrak.has("brgInfo") and not o._bayrak.has("brg") and randf() < 0.4:
		l.cont["kumas"] = int(l.cont.get("kumas", 0)) + 2
	if l.get("olum", false) or l.get("trap", 0):
		return
	var k := gorev_eksigi()
	if k != "" and randf() < (0.15 if l.nz else 0.45):
		l.cont[k] = int(l.cont.get(k, 0)) + 1


## Alınmış getir görevlerinde eksik olan ilk sıradan malzeme ("" yoksa)
func gorev_eksigi() -> String:
	var ek: Array = []
	for n in o.npc_yon.liste:
		for q in n.gorlar:
			if str(q.get("t", "")) != "bring" or int(o.gorev.get(q.qid, 0)) != 1:
				continue
			for k in q.it:
				if k in YARDIM and int(o.envanter.get(k, 0)) < int(q.it[k]):
					ek.append(k)
	return "" if ek.is_empty() else str(ek[randi() % ek.size()])


func kapat() -> void:
	aktif = null
	panel.visible = false
	o.get_tree().paused = false


func _ad(k: String, c: Dictionary) -> String:
	if k.begins_with("__tool"):
		return ESYA.ALET[c[k]].n
	if k.begins_with("__gear_"):
		return str(ESYA.GEARN[k.substr(7)][int(c[k].l) - 1])
	return "%s  ×%d" % [ESYA.ESYA.get(k, [k])[0], c[k]]


func _ciz() -> void:
	for ch in icerik.get_children():
		ch.queue_free()
	var c: Dictionary = aktif.cont
	for k in c.keys():
		var ikid: String = str(c[k]) if k.begins_with("__tool") else k
		if k.begins_with("__gear_"):
			ikid = "g_%s%d" % [k.substr(7), int(c[k].l)]
		var st := UI.esya_satiri(ESYA.ikon(ikid), _ad(k, c), 15)
		var h: HBoxContainer = st[1]
		var b := UI.kucuk("Al", 38, 14, true)
		b.custom_minimum_size.x = 66
		var kk: String = k
		b.pressed.connect(func() -> void:
			_al(kk)
			_sonra())
		h.add_child(b)
		icerik.add_child(st[0])


## Vadi'nin iki yazısı: bakkalın veresiye defteri, kapıcı dairesinde muhtarın son anonsu
func _not_koy(l: Dictionary) -> void:
	if o.bolge != "sessiz_vadi" or not o.ic or l.get("olum", false):
		return
	var k: String = {"Bakkal": "notVer", "Kapıcı Dairesi": "notMuh"}.get(str(o.bina_yon.aktif.get("nm", "")), "")
	if k != "" and not o._bayrak.has(k) and int(o.envanter.get(k, 0)) == 0:
		l.cont[k] = 1
	elif k != "" and o._bayrak.has(k):
		l.cont.erase(k)


func _al(k: String) -> void:
	var l: Dictionary = aktif
	var c: Dictionary = l.cont
	if not c.has(k):
		return
	if k.begins_with("__gear_"):
		var gs := k.substr(7)
		var gl: int = int(c[k].l)
		var mev: int = o.hava_yon.glv(gs)
		var daha: bool = (ESYA.CRK[mev] >= ESYA.CRK[gl]) if gs == "canta" else (mev >= gl)
		if daha:
			mesaj.text = "Zaten bu parçanın aynısını ya da daha iyisini giyiyorsun."
			return
		o.hava_yon.gear()[gs] = {"l": gl, "d": float(c[k].d)}
		o.hud.duyur("+ " + str(ESYA.GEARN[gs][gl - 1]) + "!", "", 2.0)
		c.erase(k)
	elif k.begins_with("__tool"):
		var tid: String = c[k]
		o.aletler.append({"id": tid, "dur": float(l.get("yip", {}).get(k, ESYA.ALET[tid].max))})
		if tid == "tabanca" and o.mag <= 0:
			o.mag = int(l.get("mag", 8))
		o.hud.duyur("+ " + ESYA.ALET[tid].n + "!", "", 2.0)
		c.erase(k)
	else:
		var al: int = o.ver(k, c[k], o.px, o.pz)
		if al < c[k]:
			mesaj.text = "Çanta dolu!"
		c[k] -= al
		if c[k] <= 0:
			c.erase(k)
		if al == 0:
			return
		if k in ["notVer", "notMuh"]:
			o._bayrak[k] = 1
			o.hud.duyur(str(ESYA.ESYA[k][0]), "Çantandan açıp okuyabilirsin.", 3.0)
	if l.cnt == 0:
		l.cnt = 1
		o.xp_ekle(15 if l.kind == "truck" else 6)


func hepsini_al() -> void:
	if aktif == null:
		return
	for k in aktif.cont.keys():
		_al(k)
	_sonra()


func _sonra() -> void:
	if aktif == null:
		return
	if aktif.cont.is_empty():
		_bitir(aktif)
	else:
		_ciz()


func _bitir(l: Dictionary) -> void:
	l.full = false
	l.cont = null
	l.cnt = 0
	if l.kind == "truck":
		o.hud.duyur("Tır yağmalandı!")
	if l.get("olum", false):
		o.olum_bitti()
	else:
		o.dg_ekle("loot", 1)
		o.tut_say("looted")
	kapat()


func yeni_gun() -> void:
	# köprü bitene kadar nehrin güneyindeki tek seferlik kasalar da yeniden dolar (yoksa kumaş biter, köprü tıkanır)
	var guney: bool = o.bolge == "sessiz_vadi" and not o._bayrak.has("brg")
	for l in liste:
		if guney and not l.full and float(l.z) > 97.0 and (l.get("once", false) or l.get("start", false)) and not l.get("olum", false) and randf() < 0.55:
			l.full = true
			l.cont = null
			continue
		if not l.full and l.kind != "truck" and not l.get("start", false) and not l.get("once", false) and (not l.get("dyn", false) or l.has("yk")) and randf() < 0.15:
			l.full = true


func en_yakin():
	var best = null
	var bd := 99.0
	for l in liste:
		if not l.full:
			continue
		var d := Vector2(l.x - o.px, l.z - o.pz).length()
		if d < float(l.r) and d < bd:
			bd = d
			best = l
	return best


# ---- kayıt ----
func durum() -> Array:
	var r: Array = []
	for i in liste.size():
		var l: Dictionary = liste[i]
		if l.has("yk"):   # yıkık bina ganimeti: sırayla değil adıyla kaydedilir
			if not l.full or l.cont != null or l.cnt > 0:
				r.append([l.yk, 1 if l.full else 0, l.cont, l.cnt])
			continue
		if l.get("dyn", false):
			continue
		if not l.full or l.cont != null or l.cnt > 0:
			r.append([i, 1 if l.full else 0, l.cont, l.cnt])
	return r


func yukle(d: Array) -> void:
	for e in d:
		var l: Dictionary = {}
		if e[0] is String:
			for q in liste:
				if q.get("yk", "") == e[0]:
					l = q
			if l.is_empty():
				continue
		else:
			l = liste[int(e[0])]
		l.full = int(e[1]) == 1
		l.cont = _tam(e[2]) if e[2] is Dictionary else null
		l.cnt = int(e[3])
