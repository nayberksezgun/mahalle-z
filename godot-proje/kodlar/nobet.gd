extends Node
## Nöbet: menüden açılan bitmeyen mod. Dalga dalga zombi gelir, her dalgadan sonra üç karttan biri seçilir. Ana oyunun kaydına dokunmaz.
## En iyi derece ayarlarda durur: ayar.nobet {d: dalga, z: zombi}
const EFEKT := preload("res://kodlar/efekt.gd")
const UI := preload("res://kodlar/ui.gd")
const ESYA := preload("res://kodlar/esya.gd")
const YERLER := {"korkuteli": [92.0, 118.0], "panematikos": [92.0, 118.0], "fabrika": [92.0, 118.0]}
const BOSS := ["sessiz_vadi", "korkuteli", "panematikos", "fabrika"]
const SAAT := [0.70, 0.74, 0.78, 0.82, 0.88, 0.94, 0.02, 0.08, 0.16, 0.22]      # gece ilerler, onuncu dalgada şafak söker
## [kimlik, ad, açıklama, ikon, en erken dalga, en çok kaç kez]
const KART := [
	["bandaj", "Sargı bezi", "4 bandaj.", "bandaj", 1, 99],
	["ilk", "İlk yardım", "Canın dolar, 1 ilk yardım çantası.", "ilkYardim", 2, 99],
	["mermi", "Mermi kutusu", "24 mermi. Tabancan yoksa o da içinde.", "mermi", 2, 99],
	["balta", "Demir balta", "Ağır vurur, hızlı yıpranmaz.", "demirBalta", 1, 2],
	["satir", "Kasap satırı", "Yaklaşanı biçer.", "satir", 3, 2],
	["yaba", "Yaba", "Uzaktan dürter, iki zombiyi birden deler.", "yaba", 1, 2],
	["tirpan", "Tırpan", "Geniş savurur, dördünü birden biçer.", "tirpan", 4, 2],
	["cekic", "Usta çekici", "Vurduğunu sersemletir.", "cekic", 3, 2],
	["arbalet", "Arbalet", "Bir üst arbalet ve 14 ok.", "arbalet2", 2, 3],
	["civi", "Çivi atan makine", "Dikiş makinesi ve 60 çivi.", "civiAtar", 4, 3],
	["alev", "Mangal körüğü", "Önündekileri yakar. 3 benzin.", "alevAtar", 5, 3],
	["un", "Un bombası", "Kalabalığa at. 4 tane.", "unBomba", 2, 99],
	["zirh", "Zırh", "Kask, ceket, pantolon, eldiven ve bot bir kademe artar.", "g_govde2", 2, 3],
	["can", "Kalın deri", "En çok canın 25 artar.", "etKuru", 1, 5],
	["guc", "Ağır el", "Her vuruşun yüzde 18 daha sert.", "beysbol", 1, 6],
	["hiz", "Hafif ayak", "Yüzde 8 daha hızlı yürür, koşarsın.", "g_bot2", 1, 3],
	["kan", "İnat", "İndirdiğin her zombi 2 can verir.", "corap", 3, 3],
	["haluk", "Damdaki nişancı", "Biri damdan seni kolluyor. Her seçişte daha sık sıkar.", "tabanca", 3, 4],
	["saglam", "Usta işi", "Silahların yarı yarıya yavaş yıpranır.", "disli", 2, 2],
]
var o: Node3D
var dalga := 0
var asama := "bekle"        # bekle, dalga, kart, bitti
var kalan := 0              # daha doğacak
var L: Array = []
var kac := {}               # kart: kaç kez alındı
var hasar := 1.2
var hiz := 1.0
var can_ek := 0.0
var _t := 5.0
var _dog := 0.0
var _ates := 3.0
var _ol0 := 0
var _boss := false
var _y := 0.0
var _ny := 0.5
var _kart_kat: CanvasLayer


func kur(oyun: Node3D) -> void:
	o = oyun
	_kisileri_kaldir()
	o.zombi_yon.basladi = true
	var p := _meydan()
	o.isinla(p.x, p.y)
	o.gun = 5
	o.lvl = 6
	o.tod = SAAT[0]
	o.can = o.can_max()
	o.aletler = [{"id": "el", "dur": 0}, {"id": "tasBalta", "dur": float(o.ALETLER["tasBalta"].max)}]
	o.alet_i = 1
	o.envanter = {"bandaj": 3, "tas": 8}
	_ol0 = o.oldurulen
	o.hud.duyur("Nöbet", "Şafak sökene kadar dayan. Her dalgadan sonra bir şey seçersin.", 4.2)
	o.dg_goster()


func _kisileri_kaldir() -> void:
	for n in o.npc_yon.liste:
		for k in ["node", "golge"]:
			if is_instance_valid(n.get(k)):
				n[k].visible = false
		n.x = -90.0      # silinmez: bölge betiği düğümünü arayabilir
		n.z = -90.0


## Meydan: verilen noktanın çevresinde en açık yer
func _meydan() -> Vector2:
	var Y: Array = YERLER.get(o.bolge, [o.px, o.pz])
	var en := Vector2(Y[0], Y[1])
	var ep := -1
	for i in range(-10, 11, 2):
		for j in range(-10, 11, 2):
			var p := Vector2(Y[0] + i, Y[1] + j)
			var s := 0
			for a in 12:
				for r in [1.5, 3.5, 6.0, 9.0]:
					if o.bos_mu(p.x + cos(a * TAU / 12.0) * r, p.y + sin(a * TAU / 12.0) * r, 0.3) and not o.suda_mi(p.x + cos(a * TAU / 12.0) * r, p.y + sin(a * TAU / 12.0) * r):
						s += 1
			if s > ep and o.bos_mu(p.x, p.y, 0.4):
				ep = s
				en = p
	return en


func gorev() -> Dictionary:
	if asama == "dalga":
		return {"t": (tr("%d. dalga · kalan %d") % [dalga, kalan + L.size()]) if kalan + L.size() > 0 else tr("%d. dalga") % dalga, "h": tr("En iyin: %d. dalga") % int(Oturum.ayar.get("nobet", {}).get("d", 0))}
	return {"t": tr("Nöbet"), "h": tr("%d. dalga geliyor") % (dalga + 1)}


func oldurulen() -> int:
	return int(o.oldurulen) - _ol0


func kare(dt: float) -> void:
	if asama == "bitti" or o.olu:
		return
	_ny -= dt
	if _ny <= 0.0:      # bölgenin kişileri sonradan da gelir: meydanda kimse kalmasın
		_ny = 1.0
		_kisileri_kaldir()
	o.aclik = 100.0
	o.su = 100.0
	o.tod = lerpf(o.tod, SAAT[mini(maxi(dalga - 1, 0), SAAT.size() - 1)], dt * 0.4) if absf(o.tod - SAAT[mini(maxi(dalga - 1, 0), SAAT.size() - 1)]) < 0.4 else SAAT[mini(maxi(dalga - 1, 0), SAAT.size() - 1)]
	_nisanci(dt)
	match asama:
		"bekle":
			o.zombi_yon._yol_iste = true
			_t -= dt
			if _t <= 0.0 and not o.kilit:
				_dalga_bas()
		"dalga":
			_dalga(dt)


func _dalga_bas() -> void:
	dalga += 1
	asama = "dalga"
	L = []
	_boss = false
	kalan = mini(3 + dalga * 2, 34)
	_dog = 0.0
	_y = 0.0
	if dalga % 5 == 0:
		var b: String = BOSS[(int(dalga / 5.0) - 1) % 4]
		if o.boss_yon.baslat(b):
			_boss = true
			var kt := 1.0 + 0.45 * int((dalga - 5) / 20.0) + (0.0 if dalga > 5 else -0.25)
			o.boss_yon.q.hp *= kt
			o.boss_yon.q.max *= kt
			kalan = 4 + int(dalga / 3.0)
	if not _boss:
		o.hud.duyur(tr("%d. dalga") % dalga, _haber(), 2.6)
	Ses.cal("can" if dalga % 5 == 0 else "ciglik", 0.7)
	o.dg_goster()


func _haber() -> String:
	return {1: "Ayak sesleri geliyor.", 2: "Biraz daha kalabalıklar.", 3: "Aralarında koşanlar var.", 4: "Yerde sürünenlere dikkat.", 6: "Zehirliler kokuyu aldı.", 7: "Zırhlılar geliyor.", 9: "Yer titriyor. Aralarında bir iri var.", 11: "Güneş doğdu ama bitmediler."}.get(dalga, "Durmuyorlar.")


func _tur_sec() -> String:
	var A := {"normal": 60, "kosan": 0 if dalga < 3 else 10 + dalga, "surunen": 0 if dalga < 4 else 8, "zehir": 0 if dalga < 6 else 10, "ciglik": 0 if dalga < 6 else 4, "zirhli": 0 if dalga < 7 else 6 + dalga, "kiran": 0 if dalga < 9 else 2 + int(dalga / 4.0)}
	var top := 0
	for k in A:
		top += int(A[k])
	var r := randi() % top
	for k in A:
		r -= int(A[k])
		if r < 0:
			return k
	return "normal"


func _dalga(dt: float) -> void:
	L = L.filter(func(q): return o.zombi_yon.liste.has(q))
	o.zombi_yon._yol_iste = true
	_dog -= dt
	if kalan > 0 and _dog <= 0.0 and L.size() < (8 if _boss else 14):
		_dog = maxf(0.3, 2.4 - dalga * 0.17)
		for i in 24:
			var y := Vector2(o.px, o.pz) + Vector2.from_angle(randf() * TAU) * randf_range(11.0, 17.0)
			if not o.zombi_yon._bos(y.x, y.y) or o.suda_mi(y.x, y.y) or (i < 20 and o.zombi_yon.yol(y.x, y.y) == Vector2.ZERO):
				continue
			var t := _tur_sec()
			var q: Dictionary = o.zombi_yon.yarat(y.x, y.y, 3.0) if t == "normal" and not o.zombi_yon._havuz.is_empty() else o.zombi_yon.yarat(y.x, y.y, 3.0, "", "", t)
			var kt := 0.75 + dalga * 0.03
			q.hp = snappedf(q.hp * kt, 0.1)
			if q.has("max"):
				q.max = q.hp
			q["dalgaz"] = 1
			q["kal"] = 1
			q.ch = true
			L.append(q)
			kalan -= 1
			o.dg_goster()
			break
	_y += dt
	if _y > 6.0:      # yolu kapananı yaklaştır
		_y = 0.0
		for q in L:
			if Vector2(q.x - o.px, q.z - o.pz).length() > 9.0 and o.zombi_yon.yol(q.x, q.z) == Vector2.ZERO:
				for i in 30:
					var y := Vector2(o.px, o.pz) + Vector2.from_angle(randf() * TAU) * randf_range(11.0, 15.0)
					if o.zombi_yon._bos(y.x, y.y) and o.zombi_yon.yol(y.x, y.y) != Vector2.ZERO:
						q.x = y.x
						q.z = y.y
						break
	if kalan <= 0 and L.is_empty() and o.boss_yon.q == null:
		asama = "kart"
		o.xp_ekle(30 + dalga * 10)
		o.can = minf(o.can_max(), o.can + o.can_max() * 0.3)      # nefes payı
		o.enerji = 100.0
		yaz()
		o.dg_goster()
		get_tree().create_timer(1.4, false).timeout.connect(func() -> void:
			if not o.olu:
				_kartlar())


## zombi.gd: oyuncunun indirdiği her zombi
func oldurdu() -> void:
	if int(kac.get("kan", 0)) > 0 and not o.olu:
		o.can = minf(o.can_max(), o.can + 2.0 * int(kac.kan))
	L = L.filter(func(q): return o.zombi_yon.liste.has(q))
	o.dg_goster()


func _nisanci(dt: float) -> void:
	var n := int(kac.get("haluk", 0))
	if n == 0 or L.is_empty():
		return
	_ates -= dt
	if _ates > 0.0:
		return
	var h = null
	for q in L:
		var u := Vector2(q.x - o.px, q.z - o.pz).length()
		if u < 8.0 and (h == null or u < Vector2(h.x - o.px, h.z - o.pz).length()):
			h = q
	if h == null:
		return
	_ates = 4.4 - n * 0.8
	EFEKT.mermi(o, Vector3(h.x - 9.0, 6.0, h.z - 8.0), Vector3(h.x, 0.9, h.z), Color("#ffe08a"), 0.05, 0.9, 60.0)
	Ses.cal("shot", 0.4)
	o.zombi_yon.hasar_ver(h, 3.5 + dalga * 0.25, true)


# ------------------------------------------------------------ kartlar
func _kartlar() -> void:
	var H := KART.filter(func(k): return dalga >= k[4] and int(kac.get(k[0], 0)) < k[5])
	H.shuffle()
	var S := H.slice(0, 3)
	if o.can < o.can_max() * 0.4 and not S.any(func(k): return k[0] in ["ilk", "bandaj"]):      # yaralıya her zaman bir çare çıksın
		S[2] = KART[1]
	asama = "kart"
	o.get_tree().paused = true
	_kart_kat = CanvasLayer.new()
	_kart_kat.layer = 45
	_kart_kat.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_kart_kat)
	var z := ColorRect.new()
	z.color = Color(0.03, 0.02, 0.02, 0.72)
	z.set_anchors_preset(Control.PRESET_FULL_RECT)
	_kart_kat.add_child(z)
	var m := CenterContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	z.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)
	var b := UI.etiket(tr("%d. dalga bitti") % dalga, 26, UI.AH_YAZI, 900)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	var a := UI.etiket("Birini seç", 14, UI.KREM, 700)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(a)
	var ic: BoxContainer = BoxContainer.new()
	ic.vertical = not Oturum.yatay
	ic.add_theme_constant_override("separation", 10)
	v.add_child(ic)
	for k in S:
		ic.add_child(_kart(k))


func _kart(k: Array) -> Button:
	UI.ahsap = true
	var d := UI.dugme("", false, 92)
	UI.ahsap = false
	d.custom_minimum_size = Vector2(318, 92) if not Oturum.yatay else Vector2(214, 150)
	var h: BoxContainer = BoxContainer.new()
	h.vertical = Oturum.yatay
	h.alignment = BoxContainer.ALIGNMENT_CENTER if Oturum.yatay else BoxContainer.ALIGNMENT_BEGIN
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	h.add_theme_constant_override("separation", 12)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r := TextureRect.new()
	r.texture = ESYA.ikon(k[3])
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(56, 56)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(r)
	var y := VBoxContainer.new()
	y.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	y.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	y.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var n := int(kac.get(k[0], 0))
	for q in [[tr(k[1]) + (" %d" % (n + 1) if n > 0 and k[5] < 99 else ""), 17, 900, Color("#fff1cf")], [k[2], 13, 700, Color("#f0dcae")]]:
		var e := UI.etiket(q[0], q[1], q[3], q[2])
		e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		e.mouse_filter = Control.MOUSE_FILTER_IGNORE
		e.add_theme_color_override("font_outline_color", Color("#2a1608"))
		e.add_theme_constant_override("outline_size", 5)
		if Oturum.yatay:
			e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		y.add_child(e)
	h.add_child(y)
	d.add_child(h)
	d.pressed.connect(func() -> void: _al(k[0]))
	return d


func _alet(id: String) -> void:
	var mx := float(o.ALETLER[id].max)
	for t in o.aletler:
		if t.id == id:
			t.dur = mx
			return
	o.aletler.append({"id": id, "dur": mx})
	o.alet_i = o.aletler.size() - 1


func _al(k: String) -> void:
	if asama != "kart" or _kart_kat == null:
		return
	kac[k] = int(kac.get(k, 0)) + 1
	match k:
		"bandaj": o.ver("bandaj", 4)
		"ilk":
			o.can = o.can_max()
			o.ver("ilkYardim", 1)
		"mermi":
			if not o.aletler.any(func(t): return t.id == "tabanca"):
				o.aletler.append({"id": "tabanca", "dur": 0.0})
				o.alet_i = o.aletler.size() - 1
				o.mag = 8
			o.ver("mermi", 24)
		"balta": _alet("demirBalta")
		"satir", "yaba", "tirpan", "cekic": _alet(k)
		"arbalet":
			_alet(["zipkinAtici", "arbalet2", "arbalet3"][mini(kac[k], 3) - 1])
			o.ver("zipkin", 14)
		"civi":
			_alet("civiAtar")
			o.ver("civi", 60)
		"alev":
			_alet("alevAtar")
			o.ver("benzin", 3)
		"un": o.ver("unBomba", 4)
		"zirh":
			var g: Dictionary = o.hava_yon.gear()
			for s in ESYA.GEARS:
				var l := mini(3, int(g.get(s, {"l": 0}).l) + 1)
				g[s] = {"l": l, "d": float(ESYA.GEARD[l - 1])}
		"can":
			can_ek += 25.0
			o.can += 25.0
		"guc": hasar *= 1.18
		"hiz": hiz += 0.08
	_kart_kat.queue_free()
	_kart_kat = null
	Ses.cal("level", 0.7)
	o.get_tree().paused = false
	asama = "bekle"
	_t = 3.5
	o.dg_goster()


# ------------------------------------------------------------ bitiş
## En iyi dereceyi yazar; yeni rekorsa true
func yaz() -> bool:
	var r: Dictionary = Oturum.ayar.get("nobet", {})
	var bd := dalga if asama != "dalga" else dalga - 1      # yarım kalan dalga sayılmaz
	var z := oldurulen()
	if bd > int(r.get("d", 0)) or (bd == int(r.get("d", 0)) and z > int(r.get("z", 0))):
		Oturum.ayar["nobet"] = {"d": bd, "z": z}
		Oturum.kaydet()
		return true
	return false


## oyun.gd _ol çağırır
func bitti() -> void:
	var bd := dalga - 1
	yaz()
	var r: Dictionary = Oturum.ayar.get("nobet", {})
	var rekor := int(r.get("d", 0)) == bd and int(r.get("z", 0)) == oldurulen() and bd > 0
	asama = "bitti"
	var cl := CanvasLayer.new()
	cl.layer = 45
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	var z := ColorRect.new()
	z.color = Color(0.12, 0, 0, 0.62)
	z.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(z)
	var m := CenterContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	z.add_child(m)
	var pn := UI.tahta_panel()
	m.add_child(pn)
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 268
	v.add_theme_constant_override("separation", 10)
	pn.add_child(v)
	for q in [["Nöbet bitti", 28, 900, UI.AH_YAZI], [tr("%d dalga dayandın, %d zombi indirdin.") % [bd, oldurulen()], 15, 700, UI.KREM],
			["Bu senin en iyin!" if rekor else tr("En iyin: %d dalga, %d zombi") % [int(r.get("d", 0)), int(r.get("z", 0))], 14, 800, Color("#ffd94d")]]:
		var e := UI.etiket(q[0], q[1], q[3], q[2])
		e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(e)
	UI.ahsap = true
	var tk := UI.dugme("Tekrar", true)
	tk.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().reload_current_scene())
	v.add_child(tk)
	var mn := UI.dugme("Menüye dön")
	mn.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file("res://sahneler/menu.tscn"))
	v.add_child(mn)
	UI.ahsap = false
	add_child(cl)
