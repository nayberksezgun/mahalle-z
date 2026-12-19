extends CanvasLayer
## Çanta ve üretim ekranı (web: openPack / openCraft). Sol üstteki çanta düğmesiyle açılır.

const UI := preload("res://kodlar/ui.gd")
const ESYA := preload("res://kodlar/esya.gd")
const HUD := preload("res://kodlar/hud.gd")
const KATLAR := [["hepsi", "Hepsi"], ["alet", "Alet"], ["giyim", "Giyim"], ["olta", "Olta"], ["saglik", "Sağlık"], ["malz", "Malz."]]
# kullanılınca etkisi olan eşyalar: [açlık, susuzluk, can, zehir sn, mesaj]
const YEMEK := {
	"konserve": [40, 0, 0, 0, ""], "sebze": [25, 8, 0, 0, ""], "mantar": [12, 0, 0, 0, ""],
	"zmantar": [0, 0, 0, 20, "Zehirliydi! Midem bulandı."], "su": [0, 45, 0, 0, ""], "termos": [0, 40, 0, 0, ""],
	"cay": [0, 18, 0, 0, "Çay uykunu açtı, enerji verdi."],
	"pirinc": [4, 0, 0, 0, "Çiğ çiğ… Ateşte suyla pişirsem çok daha doyururdu."],
	"makarna": [4, 0, 0, 0, "Çiğ çiğ… Ateşte suyla pişirsem çok daha doyururdu."],
	"yumurta": [6, 0, 0, 0, ""], "pYumurta": [22, 0, 0, 0, ""], "pPilav": [45, 0, 0, 0, ""], "pMakarna": [50, 0, 0, 0, ""],
	"curuk": [5, 0, 0, 20, "Çürümüştü! Midem bulandı."], "curukBalik": [5, 0, 0, 20, "Çürümüştü! Midem bulandı."],
	"etCig": [14, 0, 0, 16, "Çiğ et… midem bulandı. Pişirmek daha iyi."], "etPis": [50, 0, 0, 0, ""], "etKuru": [32, 0, 0, 0, ""],
	"bandaj": [0, 0, 35, 0, ""], "ilkYardim": [0, 0, 60, 0, ""],
}

var o: Node3D
var panel: PanelContainer
var icerik: VBoxContainer
var mesaj: Label
var sekme_d: Array = []
var sayi: Label
var sekme := 0   # 0 çanta, 1 üretim, 2 inşa, 3 masa, 4 yapılabilir
var ust: HBoxContainer
var adet := 1
var ara := ""
var _satirlar: Array = []
var qs: Array = [null, null, null]
var slot_d: Array = []
var secici: PanelContainer
var uret_rozet: Label
var cap_l: Label
var _bas_t := [0.0, 0.0, 0.0]
var _basili := [false, false, false]
var _uzun := [false, false, false]
var kat := "hepsi"
var sec := ""


func _init() -> void:
	layer = 32
	process_mode = Node.PROCESS_MODE_ALWAYS


func kur(oyun: Node3D) -> void:
	o = oyun
	var d := Button.new()
	d.focus_mode = Control.FOCUS_NONE
	d.anchor_left = 0.5
	d.anchor_right = 0.5
	d.anchor_top = 1.0
	d.anchor_bottom = 1.0
	d.offset_left = -50
	d.offset_right = -4
	d.offset_top = -92
	d.offset_bottom = -46
	var sb := UI.kutu(Color(0.16, 0.13, 0.09, 0.9), Color("#786c54"), 2)
	sb.set_corner_radius_all(23)
	for n in ["normal", "hover", "pressed", "focus"]:
		d.add_theme_stylebox_override(n, sb)
	d.icon = load("res://varliklar/arayuz/canta.png")
	d.expand_icon = true
	d.add_theme_constant_override("icon_max_width", 28)
	d.pressed.connect(func() -> void:
		sekme = 0
		ac())
	add_child(d)
	sayi = UI.etiket("", 10, Color.WHITE, 800)
	sayi.anchor_left = 0.5
	sayi.anchor_right = 0.5
	sayi.anchor_top = 1.0
	sayi.anchor_bottom = 1.0
	sayi.offset_left = -20
	sayi.offset_top = -96
	sayi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sayi)
	cap_l = UI.etiket("", 10, Color("#d8cfae"), 800)
	cap_l.anchor_left = 0.5
	cap_l.anchor_right = 0.5
	cap_l.anchor_top = 1.0
	cap_l.anchor_bottom = 1.0
	cap_l.offset_left = -50
	cap_l.offset_right = 50
	cap_l.offset_top = -108
	cap_l.offset_bottom = -94
	cap_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cap_l)
	var u := Button.new()
	u.focus_mode = Control.FOCUS_NONE
	u.anchor_left = 0.5
	u.anchor_right = 0.5
	u.anchor_top = 1.0
	u.anchor_bottom = 1.0
	u.offset_left = 4
	u.offset_right = 50
	u.offset_top = -92
	u.offset_bottom = -46
	for n in ["normal", "hover", "pressed", "focus"]:
		u.add_theme_stylebox_override(n, sb)
	u.icon = load("res://varliklar/arayuz/uretim.png")
	u.expand_icon = true
	u.add_theme_constant_override("icon_max_width", 30)
	u.pressed.connect(func() -> void:
		sekme = 1
		ac())
	add_child(u)
	uret_rozet = UI.etiket("", 10, Color.WHITE, 800)
	uret_rozet.anchor_left = 0.5
	uret_rozet.anchor_right = 0.5
	uret_rozet.anchor_top = 1.0
	uret_rozet.anchor_bottom = 1.0
	uret_rozet.offset_left = 36
	uret_rozet.offset_right = 58
	uret_rozet.offset_top = -98
	uret_rozet.offset_bottom = -80
	uret_rozet.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	uret_rozet.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var rs := UI.kutu(Color("#c0392b"), Color("#2a1008"), 1)
	rs.set_corner_radius_all(9)
	uret_rozet.add_theme_stylebox_override("normal", rs)
	uret_rozet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	uret_rozet.visible = false
	add_child(uret_rozet)
	_slotlar_kur()

	panel = UI.panel(Color(0.1, 0.09, 0.07, 0.97))
	panel.visible = false
	panel.anchor_right = 1.0
	panel.offset_left = 8
	panel.offset_right = -8
	panel.offset_top = 66
	panel.offset_bottom = 810
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	panel.add_child(v)
	ust = HBoxContainer.new()
	ust.add_theme_constant_override("separation", 6)
	v.add_child(ust)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	icerik = VBoxContainer.new()
	icerik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	icerik.add_theme_constant_override("separation", 6)
	sc.add_child(icerik)
	mesaj = UI.etiket("", 13, Color("#f0b04a"), 800)
	mesaj.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mesaj.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mesaj.custom_minimum_size.y = 20
	v.add_child(mesaj)


func _process(_dt: float) -> void:
	var _dt2 := _dt
	if o:
		var n: int = o.canta_dolu_goz()
		cap_l.text = "%d/%d" % [n, o.canta_boyu()]
		var ys := _yapilabilir_say()
		var tp: int = ys[0] + ys[1]
		uret_rozet.visible = tp > 0
		uret_rozet.text = str(tp)
		_slot_guncelle(_dt2)


func ac() -> void:
	o.tut_say("bag")
	get_tree().paused = true
	panel.visible = true
	_ciz()


func kapat() -> void:
	get_tree().paused = false
	panel.visible = false


func _msg(s: String) -> void:
	mesaj.text = s
	var t := s
	get_tree().create_timer(2.2).timeout.connect(func() -> void:
		if mesaj.text == t:
			mesaj.text = "")


func _ad(id: String) -> String:
	return ESYA.ESYA.get(id, [id, "#ccc"])[0]


func _yapilabilir_say() -> Array:
	var n := 0
	var INS = o.insa_yon
	for r in ESYA.TARIF:
		if r.job != "" and r.job != Oturum.meslek_id():
			continue
		if (not r.tezgah or INS.masa_yakin()) and o.lvl >= r.lvl and _var_mi(r.req):
			n += 1
	var m := 0
	for k in INS.SIRA:
		var Y: Array = INS.YAPILAR[k]
		if o.lvl >= int(Y[1]) and INS.say(k) < int(Y[8]) and INS.var_mi(Y[2]):
			m += 1
	return [n, m]


func _masa_var() -> bool:
	return o.insa_yon.say("bench") > 0


func _ust_ciz() -> void:
	for c in ust.get_children():
		c.queue_free()
	if sekme == 0:
		var h := UI.etiket("Çanta", 22, UI.KREM, 800)
		h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ust.add_child(h)
		ust.add_child(UI.etiket("%d/%d" % [o.canta_dolu_goz(), o.canta_boyu()], 13, Color("#c9bfa6"), 800))
	else:
		var ys := _yapilabilir_say()
		var adlar := [["Üretim", 1], ["İnşa", 2], ["Yapılabilir", 4]]
		if _masa_var():
			adlar.insert(1, ["Masa", 3])
		for t in adlar:
			var tn: String = t[0]
			var ti: int = t[1]
			var rz := ""
			if ti == 4 and ys[0] + ys[1] > 0:
				rz = "  %d" % (ys[0] + ys[1])
			var b := UI.dugme(tn + rz, false, 38, 12)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UI.stil(b, UI.TURUNCU if sekme == ti else UI.KAHVE, Color("#2a1a08") if sekme == ti else UI.KREM)
			b.pressed.connect(func() -> void:
				sekme = ti
				sec = ""
				_ciz())
			ust.add_child(b)
	var x := UI.dugme("×", false, 38, 18)
	x.custom_minimum_size.x = 44
	x.pressed.connect(kapat)
	ust.add_child(x)


func _ciz() -> void:
	_ust_ciz()
	for c in icerik.get_children():
		c.queue_free()
	_satirlar = []
	if sekme == 0:
		_canta_ciz()
	elif sekme == 1 or sekme == 3:
		_uretim_ciz()
	elif sekme == 2:
		_insa_ciz()
	else:
		_yapilabilir_ciz()


func _baslik(s: String) -> void:
	icerik.add_child(UI.etiket(s, 12, Color("#c9bfa6"), 800))


# ---------------- çanta ----------------
var secT := -1
var dq := 1


func _stat_kart(baslik: String, deger: String, renk: Color, bar := -1.0) -> Control:
	var p := UI.panel(Color(0.14, 0.12, 0.09, 1.0))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	p.add_child(v)
	v.add_child(UI.etiket(baslik, 9, Color("#a89d80"), 800))
	v.add_child(UI.etiket(deger, 22, renk, 800))
	if bar >= 0.0:
		var pb := ProgressBar.new()
		pb.show_percentage = false
		pb.custom_minimum_size.y = 6
		pb.value = bar * 100.0
		v.add_child(pb)
	return p


func _hucre(id: String, alt: String, sec_mi: bool, eq_mi: bool, kullanilir := false) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(58, 62)
	b.expand_icon = true
	b.icon = ESYA.ikon(id)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	b.add_theme_constant_override("icon_max_width", 34)
	b.text = alt
	b.add_theme_font_override("font", HUD.yazi_tipi(800))
	b.add_theme_font_size_override("font_size", 11)
	b.add_theme_color_override("font_color", UI.KREM)
	b.add_theme_color_override("font_hover_color", UI.KREM)
	b.add_theme_color_override("font_pressed_color", UI.KREM)
	var kenar := Color("#9cb84a") if sec_mi else (Color("#f0b04a") if eq_mi else (Color("#6a5a3a") if kullanilir else Color("#3a3226")))
	var zem := Color("#27301d") if sec_mi else Color("#1c1812")
	for nm in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(nm, UI.kutu(zem, kenar, 2))
	return b


func _canta_ciz() -> void:
	var HV = o.hava_yon
	var zr: int = HV.armor()
	var sg := 100 - roundi(HV.usume)
	var kr := HBoxContainer.new()
	kr.add_theme_constant_override("separation", 6)
	kr.add_child(_stat_kart("ZIRH", str(zr), Color("#9ad05a"), minf(1.0, zr / 35.0)))
	kr.add_child(_stat_kart("SOĞUĞA DAYANIM", "%%%d" % sg, Color("#6cb4e8")))
	kr.add_child(_stat_kart("TAŞIMA", "%d/%d" % [o.canta_dolu_goz(), o.canta_boyu()], UI.KREM))
	icerik.add_child(kr)
	var mj: Dictionary = Oturum.meslek()
	var jt := "%s · Meslek görevini bitir, seviye açılsın" % mj.get("n", "")
	if o.has_method("jlv") and bool(o._bayrak.get("jqDone", false)):
		jt = "%s · Meslek Sv %d" % [mj.get("n", ""), o.jlv()]
	icerik.add_child(UI.etiket(jt, 11, Color("#d9a84a"), 800))
	var gr := HBoxContainer.new()
	gr.add_theme_constant_override("separation", 5)
	var adlar := {"kask": "Kafa", "govde": "Gövde", "eldiven": "Eller", "pantolon": "Bacak", "bot": "Ayak", "canta": "Sırt"}
	for k in ["kask", "govde", "eldiven", "pantolon", "bot", "canta"]:
		var gl: int = HV.glv(k)
		var cell := PanelContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_stylebox_override("panel", UI.kutu(Color("#2a2418") if gl > 0 else Color("#1a160f"), Color("#786c54") if gl > 0 else Color("#2e281c"), 2))
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 0)
		cell.add_child(cv)
		var ct := TextureRect.new()
		ct.texture = ESYA.ikon(("g_%s%d" % [k, gl]) if gl > 0 else "g_bos_" + k)
		ct.custom_minimum_size = Vector2(0, 34)
		ct.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ct.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cv.add_child(ct)
		var ad_g: String = adlar[k]
		if gl > 0:
			ad_g += (" +%d" % ESYA.BPB[gl]) if k == "canta" else (" %d/%d" % [ceili(float(HV.gear()[k].d)), ESYA.GEARD[gl - 1]])
		var gl_et := UI.etiket(ad_g, 8, UI.KREM if gl > 0 else Color("#7a6f58"), 700)
		gl_et.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(gl_et)
		gr.add_child(cell)
	icerik.add_child(gr)
	_baslik("Aletler")
	var tg := GridContainer.new()
	tg.columns = 5
	tg.add_theme_constant_override("h_separation", 6)
	tg.add_theme_constant_override("v_separation", 6)
	for i in o.aletler.size():
		var t: Dictionary = o.aletler[i]
		var d: Dictionary = ESYA.ALET[t.id]
		var h := _hucre(str(t.id), "%d" % ceili(t.dur) if d.max > 0 else "", i == secT, i == o.alet_i)
		h.pressed.connect(func() -> void:
			secT = -1 if secT == i else i
			sec = ""
			_ciz())
		tg.add_child(h)
	icerik.add_child(tg)
	_baslik("Eşyalar")
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	var var_mi := false
	for id in o.envanter:
		var n: int = o.envanter[id]
		if n <= 0:
			continue
		var_mi = true
		var h2 := _hucre(str(id), str(n), id == sec, false, YEMEK.has(id) or id in ["okulCanta", "radyo", "mesale"])
		h2.pressed.connect(func() -> void:
			sec = "" if sec == id else id
			secT = -1
			dq = 1
			_ciz())
		g.add_child(h2)
	if not var_mi:
		icerik.add_child(UI.etiket("Çantan boş. Dal ve taş toplayarak başla.", 13, Color("#a89d80"), 600))
	else:
		icerik.add_child(g)
	if secT >= 0 and secT < o.aletler.size():
		_alet_detay()
	elif sec != "" and o.envanter.get(sec, 0) > 0:
		_detay()
	else:
		icerik.add_child(UI.etiket("Bir eşyaya dokun: kullan, kuşan ya da bırak.", 11, Color("#8a7f66"), 600))


func _alet_detay() -> void:
	var t: Dictionary = o.aletler[secT]
	var d: Dictionary = ESYA.ALET[t.id]
	var p := UI.panel(Color(0.16, 0.13, 0.09, 1.0))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	v.add_child(UI.etiket(str(d.n), 15, UI.KREM, 800))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var kb := UI.dugme("Kuşan", true, 38, 13)
	kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kb.pressed.connect(func() -> void:
		o.alet_i = secT
		_ciz())
	h.add_child(kb)
	if t.id != "el":
		var sb := UI.dugme("Hızlı slota ata", false, 38, 12)
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.pressed.connect(func() -> void:
			var bos := qs.find(null)
			var hedef: int = bos if bos >= 0 else 0
			qs[hedef] = t
			_msg("Slot %d'e atandı." % (hedef + 1)))
		h.add_child(sb)
		var ab := UI.dugme("At", false, 38, 12)
		ab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ab.pressed.connect(func() -> void:
			if o.aletler.size() <= 1:
				return
			o.yere_birak("__alet_" + str(t.id), 1)
			o.aletler.remove_at(secT)
			o.alet_i = clampi(o.alet_i - (1 if o.alet_i >= secT else 0), 0, o.aletler.size() - 1)
			secT = -1
			_ciz())
		ab.visible = false
		h.add_child(ab)
	v.add_child(h)
	icerik.add_child(p)


func _detay() -> void:
	var p := UI.panel(Color(0.16, 0.13, 0.09, 1.0))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	v.add_child(UI.etiket("%s  ×%d" % [_ad(sec), o.envanter[sec]], 15, UI.KREM, 800))
	var ds := UI.etiket(ESYA.ACIKLAMA.get(sec, ""), 12, Color("#c9bfa6"), 500)
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(ds)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	if YEMEK.has(sec):
		var k := UI.dugme("Kullan", true, 38, 13)
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		k.pressed.connect(func() -> void: kullan(sec))
		h.add_child(k)
	if sec == "okulCanta":
		var oc := UI.dugme("Sırtına tak", true, 38, 13)
		oc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		oc.pressed.connect(func() -> void:
			var cl: int = o.hava_yon.glv("canta")
			if cl > 0 and ESYA.CRK[cl] >= ESYA.CRK[4]:
				_msg("Bundan daha iyi bir çantan var.")
				return
			if cl > 0:
				o.gear_birak("canta", cl, float(o.hava_yon.gear()["canta"].d))
				_msg("Eski çantan yere düştü.")
			o.hava_yon.gear_giy("canta", 4)
			o.envanter["okulCanta"] -= 1
			if o.envanter["okulCanta"] <= 0:
				o.envanter.erase("okulCanta")
				sec = ""
			_msg("Okul çantası takıldı. +15 slot.")
			_ciz())
		h.add_child(oc)
	if sec == "radyo":
		var rb := UI.dugme("Dinle", true, 38, 13)
		rb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rb.pressed.connect(func() -> void:
			if o.radyo_gunu() or int(o._bayrak.get("rd", -1)) == o.gun:
				o.radyo_cal(true)
				_msg("Radyo çalışıyor.")
			else:
				_msg("Sadece parazit… Atlas iki günde bir yayın yapıyor.")
			_ciz())
		h.add_child(rb)
	if sec == "mesale":
		var my := UI.dugme("Yak", true, 38, 13)
		my.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		my.pressed.connect(func() -> void:
			var m: String = o.karanlik_yon.mesale_yak()
			if m.begins_with("Meşale yandı"):
				o.envanter["mesale"] -= 1
				if o.envanter["mesale"] <= 0:
					o.envanter.erase("mesale")
					sec = ""
			_msg(m)
			_ciz())
		h.add_child(my)
	var have: int = o.envanter[sec]
	dq = clampi(dq, 1, have)
	if have > 1:
		var dm := UI.dugme("−", false, 38, 14)
		dm.custom_minimum_size.x = 40
		dm.pressed.connect(func() -> void:
			dq = maxi(1, dq - 1)
			_ciz())
		h.add_child(dm)
		var dn := UI.etiket(str(dq), 14, UI.KREM, 800)
		dn.custom_minimum_size.x = 26
		dn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		h.add_child(dn)
		var dp := UI.dugme("+", false, 38, 14)
		dp.custom_minimum_size.x = 40
		dp.pressed.connect(func() -> void:
			dq = mini(have, dq + 1)
			_ciz())
		h.add_child(dp)
	var b1 := UI.dugme("At ×%d" % dq if have > 1 else "At", false, 38, 13)
	b1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b1.pressed.connect(func() -> void:
		_birak(dq)
		dq = 1)
	h.add_child(b1)
	if have > 1:
		var b2 := UI.dugme("Hepsi", false, 38, 13)
		b2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b2.pressed.connect(func() -> void: _birak(o.envanter[sec]))
		h.add_child(b2)
	v.add_child(h)
	icerik.add_child(p)


func kullan(id: String) -> void:
	var e: Array = YEMEK[id]
	if e[0] > 0 and e[1] == 0 and e[2] == 0 and e[3] == 0 and o.aclik > 97:
		_msg("Karnın tok.")
		return
	if e[1] > 0 and e[0] == 0 and o.su > 97:
		_msg("Susuz değilsin.")
		return
	if e[2] > 0 and o.can >= o.can_max():
		_msg("Canın tam.")
		return
	var can_ek: float = e[2]
	if id == "bandaj" and Oturum.meslek_id() == "dok":
		can_ek = 95.0 if o.jlv() >= 2 else 70.0
	if id == "bandaj":
		o.jadd("dok", 1)
	o.aclik = minf(100.0, o.aclik + e[0])
	o.su = minf(100.0, o.su + e[1])
	o.can = minf(o.can_max(), o.can + can_ek)
	if id == "cay":
		o.enerji = minf(100.0, o.enerji + 40.0)
	if e[3] > 0:
		o.zehir = maxf(o.zehir, float(e[3]))
	Ses.cal("drink" if (e[1] > 0 and e[0] == 0) else "eat", 0.9)
	o.envanter[id] -= 1
	if o.envanter[id] <= 0:
		o.envanter.erase(id)
		sec = ""
	if id == "konserve":
		o.ver("bosKonserve", 1)
	_msg(e[4] if e[4] != "" else "Tamam.")
	_ciz()


func _birak(n: int) -> void:
	var say: int = mini(n, o.envanter[sec])
	o.yere_birak(sec, say)
	o.envanter[sec] -= say
	if o.envanter[sec] <= 0:
		o.envanter.erase(sec)
		sec = ""
	_msg("Yere bırakıldı.")
	_ciz()


# ---------------- üretim ----------------
func _var_mi(req: Dictionary) -> bool:
	for k in req:
		if o.envanter.get(k, 0) < req[k]:
			return false
	return true


func _chip_dugme(yazi: String, aktif: bool, w := 44) -> Button:
	var b := UI.dugme(yazi, false, 28, 12)
	b.custom_minimum_size.x = w
	UI.stil(b, UI.TURUNCU if aktif else Color("#3a2610"), Color("#2a1604") if aktif else Color("#f5dfae"))
	return b


func _qty_satiri() -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.add_child(UI.etiket("Adet", 12, UI.KREM, 800))
	var m := _chip_dugme("−", false)
	m.pressed.connect(func() -> void:
		adet = maxi(1, (adet if adet > 0 else 1) - 1)
		_ciz())
	h.add_child(m)
	var n := UI.etiket("Maks" if adet == 0 else str(adet), 14, UI.KREM, 800)
	n.custom_minimum_size.x = 40
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_child(n)
	var pl := _chip_dugme("+", false)
	pl.pressed.connect(func() -> void:
		adet = mini(99, (adet if adet > 0 else 1) + 1)
		_ciz())
	h.add_child(pl)
	var mk := _chip_dugme("Maks", adet == 0, 50)
	mk.pressed.connect(func() -> void:
		adet = 1 if adet == 0 else 0
		_ciz())
	h.add_child(mk)
	var le := LineEdit.new()
	le.placeholder_text = "Ara…"
	le.text = ara
	le.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	le.custom_minimum_size.y = 28
	le.add_theme_font_override("font", HUD.yazi_tipi(700))
	le.add_theme_font_size_override("font_size", 12)
	le.text_changed.connect(func(t: String) -> void:
		ara = t
		_filtre())
	h.add_child(le)
	return h


func _filtre() -> void:
	var q := ara.to_lower().strip_edges()
	for e in _satirlar:
		var ok_k: bool = kat == "hepsi" or e.kat == kat or e.kat == "ins"
		e.n.visible = (e.ad.contains(q) if q != "" else ok_k)


func _kat_rayi(liste: Array) -> VBoxContainer:
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 6)
	rv.custom_minimum_size.x = 64
	for c in KATLAR:
		if c[0] != "hepsi" and not liste.any(func(r: Dictionary) -> bool: return r.kat == c[0]):
			continue
		var b := UI.dugme(c[1], false, 40, 11)
		UI.stil(b, UI.TURUNCU if kat == c[0] else UI.KAHVE, Color("#2a1a08") if kat == c[0] else UI.KREM)
		b.pressed.connect(func() -> void:
			kat = c[0]
			_ciz())
		rv.add_child(b)
	return rv


func _uretim_ciz() -> void:
	var masa_sekme: bool = sekme == 3
	var liste: Array = []
	for r in ESYA.TARIF:
		if r.job != "" and r.job != Oturum.meslek_id():
			continue
		if bool(r.tezgah) != masa_sekme:
			continue
		liste.append(r)
	if masa_sekme:
		var yakin: bool = o.insa_yon.masa_yakin()
		var nt := UI.etiket("Masanın yanındasın. Üretebilirsin." if yakin else "Üretmek için Üretim Masasının yanına git.", 12, Color("#9ad05a") if yakin else Color("#e0a468"), 800)
		icerik.add_child(nt)
	icerik.add_child(_qty_satiri())
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	icerik.add_child(hb)
	hb.add_child(_kat_rayi(liste))
	var sv := VBoxContainer.new()
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.add_theme_constant_override("separation", 6)
	hb.add_child(sv)
	for r in liste:
		var n := _tarif_satiri(r, sv)
		_satirlar.append({"n": n, "ad": str(r.ad).to_lower(), "kat": r.kat})
	_filtre()


func _yapilabilir_ciz() -> void:
	var INS = o.insa_yon
	icerik.add_child(_qty_satiri())
	var sv := VBoxContainer.new()
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.add_theme_constant_override("separation", 6)
	icerik.add_child(sv)
	var say_ := 0
	for r in ESYA.TARIF:
		if r.job != "" and r.job != Oturum.meslek_id():
			continue
		if (not r.tezgah or INS.masa_yakin()) and o.lvl >= r.lvl and _var_mi(r.req):
			_tarif_satiri(r, sv)
			say_ += 1
	var ins_say := 0
	for k in INS.SIRA:
		var Y: Array = INS.YAPILAR[k]
		if o.lvl >= int(Y[1]) and INS.say(k) < int(Y[8]) and INS.var_mi(Y[2]):
			if ins_say == 0:
				sv.add_child(UI.etiket("İnşa · üstündekilerle kurabileceklerin", 12, Color("#9ad05a"), 800))
			ins_say += 1
			_insa_satiri(k, sv)
	if say_ + ins_say == 0:
		sv.add_child(UI.etiket("Üzerindekilerle şu an üretebileceğin ya da kurabileceğin bir şey yok. Malzeme topla.", 12, Color("#b8ae94"), 500))


const IB := {"home": "baraka", "kumes": "kumes", "fire": "kamp", "bed": "yatak", "chest": "sandik", "chest2": "sandik2", "garden": "bostan", "collector": "toplayici", "fence": "cit", "alarm": "alarm", "barikat": "barikat", "barikat3": "barikat3", "tuzak": "tuzak", "kapan": "kapan", "bench": "masa"}


func _ikon_kutu(id: String, boy := 40) -> Control:
	var tr := TextureRect.new()
	tr.custom_minimum_size = Vector2(boy, boy)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture = ESYA.ikon(id)
	return tr


func _insa_satiri(k: String, ata: Control) -> void:
	var INS = o.insa_yon
	var Y: Array = INS.YAPILAR[k]
	var p := UI.panel(Color(0.16, 0.13, 0.09, 1.0))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	h.add_child(_ikon_kutu("ib_" + str(IB.get(k, "baraka")), 34))
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(UI.etiket(Y[0], 15, UI.KREM, 800))
	var ds := UI.etiket(Y[3], 11, Color("#b8ae94"), 500)
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(ds)
	var b := UI.dugme("Yerleştir", true, 34, 12)
	b.custom_minimum_size.x = 84
	b.pressed.connect(func() -> void:
		kapat()
		INS.basla(k))
	h.add_child(b)
	ata.add_child(p)


func _insa_ciz() -> void:
	var INS = o.insa_yon
	for k in INS.SIRA:
		var Y: Array = INS.YAPILAR[k]
		var kilit: bool = o.lvl < int(Y[1])
		var dolu: bool = INS.say(k) >= int(Y[8])
		var sebep := ""
		var imod: int = INS.IC_MOD.get(k, 0)
		if kilit:
			sebep = "Seviye %d gerekli (şu an %d)" % [int(Y[1]), o.lvl]
		elif dolu:
			sebep = "Yapıldı"
		elif k in ["bed", "chest", "chest2"] and INS.ev() == null:
			sebep = "Önce ev gerekli"
		elif imod == 1 and not o.ic:
			sebep = "Evin içine girip kur"
		elif imod == 0 and o.ic:
			sebep = "Dışarıda kur"
		var yapilir: bool = sebep == "" and INS.var_mi(Y[2])
		var p := UI.panel(Color(0.16, 0.13, 0.09, 1.0) if not kilit else Color(0.12, 0.11, 0.1, 1.0))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 4)
		p.add_child(v)
		var ust := HBoxContainer.new()
		ust.add_theme_constant_override("separation", 8)
		ust.add_child(_ikon_kutu("ib_" + str(IB.get(k, "baraka")), 34))
		var ad := UI.etiket("%s (%d/%d)" % [Y[0], INS.say(k), int(Y[8])], 15, Color("#9ad05a") if yapilir else (Color("#807868") if kilit else UI.KREM), 800)
		ad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ust.add_child(ad)
		var b := UI.dugme("Seviye %d" % int(Y[1]) if kilit else ("✓" if dolu else "Kur"), yapilir, 34, 12)
		b.custom_minimum_size.x = 84
		b.disabled = not yapilir
		b.pressed.connect(func() -> void:
			kapat()
			INS.basla(k))
		ust.add_child(b)
		v.add_child(ust)
		var ds := UI.etiket(sebep if sebep != "" and not yapilir else Y[3], 11, Color("#e0a468") if sebep != "" else Color("#b8ae94"), 500)
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(ds)
		var rt := RichTextLabel.new()
		rt.bbcode_enabled = true
		rt.fit_content = true
		rt.scroll_active = false
		rt.add_theme_font_override("normal_font", HUD.yazi_tipi(700))
		rt.add_theme_font_size_override("normal_font_size", 12)
		var s := ""
		for id in Y[2]:
			var var_: int = o.envanter.get(id, 0)
			var renk := "#9ad05a" if var_ >= Y[2][id] else "#e0786a"
			s += "[color=%s]%s %d/%d[/color]   " % [renk, _ad(id), var_, Y[2][id]]
		rt.text = s
		v.add_child(rt)
		icerik.add_child(p)
	if INS.ev() != null:
		for sev in [1, 2]:
			if INS.ev_seviye() >= sev:
				continue
			var U: Array = INS.YUKSELT[sev]
			var kilit2: bool = o.lvl < int(U[1])
			var sirada: bool = INS.ev_seviye() == sev - 1
			var yap2: bool = (not kilit2) and sirada and INS.var_mi(U[2])
			var p2 := UI.panel(Color(0.16, 0.13, 0.09, 1.0) if not kilit2 else Color(0.12, 0.11, 0.1, 1.0))
			var v2 := VBoxContainer.new()
			v2.add_theme_constant_override("separation", 4)
			p2.add_child(v2)
			var u2 := HBoxContainer.new()
			var ad2 := UI.etiket(U[0], 15, Color("#9ad05a") if yap2 else (Color("#807868") if kilit2 else UI.KREM), 800)
			ad2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			u2.add_child(ad2)
			var b2 := UI.dugme("Seviye %d" % int(U[1]) if kilit2 else "Yükselt", yap2, 34, 12)
			b2.custom_minimum_size.x = 84
			b2.disabled = not yap2
			b2.pressed.connect(func() -> void:
				INS.yukselt(sev)
				_ciz())
			u2.add_child(b2)
			v2.add_child(u2)
			var ds2 := UI.etiket(U[3], 11, Color("#b8ae94"), 500)
			ds2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v2.add_child(ds2)
			var s2 := ""
			for id in U[2]:
				var var2: int = o.envanter.get(id, 0)
				s2 += "%s %d/%d   " % [_ad(id), var2, U[2][id]]
			v2.add_child(UI.etiket(s2, 12, Color("#c9bfa6"), 700))
			icerik.add_child(p2)
	var bv := false
	for yy in INS.yapilar:
		if yy.k == "garden":
			bv = true
	if bv:
		for sev in [1, 2]:
			if INS.bostan_sev >= sev:
				continue
			var U3: Array = INS.BOSTAN_UP[sev]
			var kl3: bool = o.lvl < int(U3[1])
			var sr3: bool = INS.bostan_sev == sev - 1
			var y3: bool = (not kl3) and sr3 and INS.var_mi(U3[2])
			var p3 := UI.panel(Color(0.16, 0.13, 0.09, 1.0) if not kl3 else Color(0.12, 0.11, 0.1, 1.0))
			var v3 := VBoxContainer.new()
			v3.add_theme_constant_override("separation", 4)
			p3.add_child(v3)
			var u3 := HBoxContainer.new()
			var ad3 := UI.etiket(U3[0], 15, Color("#9ad05a") if y3 else (Color("#807868") if kl3 else UI.KREM), 800)
			ad3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			u3.add_child(ad3)
			var b3 := UI.dugme("Seviye %d" % int(U3[1]) if kl3 else "Yükselt", y3, 34, 12)
			b3.custom_minimum_size.x = 84
			b3.disabled = not y3
			b3.pressed.connect(func() -> void:
				INS.bostan_yukselt(sev)
				_ciz())
			u3.add_child(b3)
			v3.add_child(u3)
			var d3 := UI.etiket(U3[3], 11, Color("#b8ae94"), 500)
			d3.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v3.add_child(d3)
			var s3 := ""
			for id in U3[2]:
				s3 += "%s %d/%d   " % [_ad(id), int(o.envanter.get(id, 0)), U3[2][id]]
			v3.add_child(UI.etiket(s3, 12, Color("#c9bfa6"), 700))
			icerik.add_child(p3)
	if INS.ev() != null and not o.ic:
		var yk := Vector2(INS.ev().x - o.px, INS.ev().z - o.pz).length() < 10.0
		var p4 := UI.panel(Color(0.16, 0.13, 0.09, 1.0) if yk else Color(0.12, 0.11, 0.1, 1.0))
		var h4 := HBoxContainer.new()
		p4.add_child(h4)
		var v4 := VBoxContainer.new()
		v4.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h4.add_child(v4)
		v4.add_child(UI.etiket("Evi Yık", 15, UI.KREM if yk else Color("#807868"), 800))
		var d4 := UI.etiket("Balyozu kuşan. Evi yıkar, malzemenin yarısını geri alırsın. Sandıklar boş olmalı." if yk else "Yıkmak için evin yanına git.", 11, Color("#b8ae94"), 500)
		d4.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v4.add_child(d4)
		var b4 := UI.dugme("Yık", false, 34, 12)
		b4.custom_minimum_size.x = 64
		b4.disabled = not yk
		b4.pressed.connect(func() -> void:
			INS.ev_yik()
			kapat())
		h4.add_child(b4)
		icerik.add_child(p4)
	icerik.add_child(UI.etiket("Kur'a basınca önünde hayalet çıkar: Döndür, Kur, İptal.", 11, Color("#9a9078"), 500))


func _tarif_satiri(r: Dictionary, ata: Control) -> Control:
	var kilit: bool = o.lvl < r.lvl
	var masasiz: bool = r.tezgah and not o.insa_yon.masa_yakin()
	var yapilir: bool = (not kilit) and (not masasiz) and _var_mi(r.req)
	var p := UI.panel(Color(0.16, 0.13, 0.09, 1.0) if not kilit else Color(0.12, 0.11, 0.1, 1.0))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	h.add_child(_ikon_kutu(str(r.sonuc) if r.tur != "gear" else "el"))
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 3)
	h.add_child(v)
	var ad := UI.etiket(r.ad, 14, Color("#9ad05a") if yapilir else (Color("#807868") if kilit else UI.KREM), 800)
	v.add_child(ad)
	var ds := UI.etiket(("Seviye %d gerekli" % r.lvl) if kilit else r.ds, 11, Color("#b8ae94"), 500)
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(ds)
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.add_theme_font_override("normal_font", HUD.yazi_tipi(700))
	rt.add_theme_font_size_override("normal_font_size", 11)
	var s := ""
	for k in r.req:
		var var_: int = o.envanter.get(k, 0)
		var renk := "#9ad05a" if var_ >= r.req[k] else "#e0786a"
		s += "[color=%s]%s %d/%d[/color]   " % [renk, _ad(k), var_, r.req[k]]
	rt.text = s
	v.add_child(rt)
	if yapilir:
		var b := UI.dugme("Üret", true, 34, 12)
		b.custom_minimum_size.x = 64
		b.pressed.connect(func() -> void: _yap(r))
		h.add_child(b)
	elif kilit:
		h.add_child(UI.etiket("Sv.%d" % r.lvl, 11, Color("#807868"), 800))
	else:
		var dot := ColorRect.new()
		dot.color = Color("#c0392b") if masasiz or not _var_mi(r.req) else Color("#9ad05a")
		dot.custom_minimum_size = Vector2(10, 10)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(dot)
	ata.add_child(p)
	return p


func _yap(r: Dictionary) -> void:
	if not _var_mi(r.req) or o.lvl < r.lvl or (r.tezgah and not o.insa_yon.masa_yakin()):
		return
	if r.tur == "gear":
		var k0 := str(r.sonuc)
		var l0 := int(r.adet)
		var daha: bool = (ESYA.CRK[o.hava_yon.glv(k0)] >= ESYA.CRK[l0]) if k0 == "canta" else (o.hava_yon.glv(k0) >= l0)
		if daha:
			_msg("Zaten bu parçanın aynısını ya da daha iyisini giyiyorsun.")
			return
	if r.tur == "esya" and o.canta_yer(r.sonuc) < int(r.adet):
		_msg("Çanta dolu! Yer aç.")
		return
	var hedef := 1
	if r.tur == "esya":
		hedef = adet if adet > 0 else 99
	var n := 0
	while n < hedef and _var_mi(r.req):
		if r.tur == "esya" and o.canta_yer(r.sonuc) < int(r.adet):
			break
		for k in r.req:
			o.envanter[k] -= int(r.req[k])
			if o.envanter[k] <= 0:
				o.envanter.erase(k)
		if r.tur == "gear":
			o.hava_yon.gear_giy(str(r.sonuc), int(r.adet))
		elif r.tur == "alet":
			o.aletler.append({"id": r.sonuc, "dur": float(ESYA.ALET[r.sonuc].max)})
			o.alet_i = o.aletler.size() - 1
		else:
			o.ver(r.sonuc, int(r.adet))
		n += 1
	if n == 0:
		_msg("Çanta dolu! Yer aç.")
		return
	o.xp_ekle(6 * n)
	Ses.cal("craft", 0.8)
	_msg("Üretildi: " + r.ad + (" ×%d" % n if n > 1 else ""))
	_ciz()


# ---------------- hızlı slotlar (web: q0..q2) ----------------
func _slotlar_kur() -> void:
	for i in 3:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.anchor_left = 1.0
		b.anchor_right = 1.0
		b.anchor_top = 1.0
		b.anchor_bottom = 1.0
		b.offset_left = -4 - (3 - i) * 40 - 0
		b.offset_right = b.offset_left + 36
		b.offset_top = -86
		b.offset_bottom = -48
		var sb := UI.kutu(Color(0.12, 0.1, 0.07, 0.88), Color("#786c54"), 2)
		for n in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(n, sb)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.add_theme_constant_override("icon_max_width", 22)
		b.add_theme_font_override("font", HUD.yazi_tipi(800))
		b.add_theme_font_size_override("font_size", 9)
		b.add_theme_color_override("font_color", Color("#d8cfae"))
		b.button_down.connect(func() -> void:
			_basili[i] = true
			_bas_t[i] = 0.0
			_uzun[i] = false)
		b.button_up.connect(func() -> void:
			if _basili[i] and not _uzun[i]:
				_slot_dokun(i)
			_basili[i] = false)
		add_child(b)
		slot_d.append(b)


func _alet_idx(t: Dictionary) -> int:
	return o.aletler.find(t)


func _slot_dokun(i: int) -> void:
	if secici != null and secici.visible:
		secici.visible = false
		return
	var t = qs[i]
	if t == null:
		_secici_ac(i)
		return
	if t.has("c"):
		if o.envanter.get(t.c, 0) > 0:
			kullan(str(t.c))
		else:
			o.ipucu("%s kalmadı." % _ad(str(t.c)))
		return
	var k := _alet_idx(t)
	if k >= 0:
		o.alet_i = k
	else:
		_secici_ac(i)


var qs_gordu := {}


## Yeni alet / bandaj gelince boş hızlı slota otomatik koy (bir kez)
func _slot_otomatik() -> void:
	for t in o.aletler:
		if t.id == "el":
			continue
		var k := "t:" + str(t.id)
		if not qs_gordu.has(k):
			qs_gordu[k] = true
			var bi := qs.find(null)
			if bi >= 0 and qs.find(t) < 0:
				qs[bi] = t
	if int(o.envanter.get("bandaj", 0)) > 0 and not qs_gordu.has("c:bandaj"):
		qs_gordu["c:bandaj"] = true
		var bi2 := qs.find(null)
		if bi2 >= 0:
			qs[bi2] = {"c": "bandaj"}


func qs_kayit() -> Array:
	var a: Array = []
	for t in qs:
		if t == null:
			a.append("")
		elif t.has("c"):
			a.append("c:" + str(t.c))
		else:
			a.append("t:" + str(t.id))
	return a


func qs_yukle(a: Array, g: Array) -> void:
	qs_gordu = {}
	for k in g:
		qs_gordu[str(k)] = true
	for i in mini(3, a.size()):
		var sx := str(a[i])
		qs[i] = null
		if sx.begins_with("c:"):
			qs[i] = {"c": sx.substr(2)}
		elif sx.begins_with("t:"):
			for t in o.aletler:
				if str(t.id) == sx.substr(2) and qs.find(t) < 0:
					qs[i] = t
					break


func _slot_guncelle(dt: float) -> void:
	_slot_otomatik()
	for i in 3:
		if _basili[i] and not _uzun[i]:
			_bas_t[i] += dt
			if _bas_t[i] >= 0.45:
				_uzun[i] = true
				_secici_ac(i)
		var b: Button = slot_d[i]
		var t = qs[i]
		if t != null and not t.has("c") and _alet_idx(t) < 0:
			qs_gordu.erase("t:" + str(t.id))
			qs[i] = null
			t = null
		if t == null:
			b.icon = null
			b.text = str(i + 1)
			b.modulate = Color(1, 1, 1, 0.8)
			continue
		if t.has("c"):
			b.icon = ESYA.ikon(str(t.c))
			b.text = str(o.envanter.get(t.c, 0))
			b.modulate = Color(1, 1, 1, 1.0 if o.envanter.get(t.c, 0) > 0 else 0.45)
		else:
			b.icon = ESYA.ikon(str(t.id))
			var d: Dictionary = ESYA.ALET[t.id]
			b.text = "%d" % ceili(t.dur) if d.max > 0 else str(d.n).left(6)
			b.modulate = Color(1, 1, 1, 1)
			var sec_b: bool = o.aletler[o.alet_i] == t
			b.add_theme_stylebox_override("normal", UI.kutu(Color(0.2, 0.16, 0.08, 0.9) if sec_b else Color(0.12, 0.1, 0.07, 0.88), Color("#f0b04a") if sec_b else Color("#786c54"), 2))
			continue
		b.add_theme_stylebox_override("normal", UI.kutu(Color(0.12, 0.1, 0.07, 0.88), Color("#786c54"), 2))


func _secici_ac(i: int) -> void:
	if secici != null:
		secici.queue_free()
	secici = UI.panel(Color(0.1, 0.09, 0.07, 0.97))
	secici.anchor_left = 1.0
	secici.anchor_right = 1.0
	secici.anchor_top = 1.0
	secici.anchor_bottom = 1.0
	secici.offset_left = -230
	secici.offset_right = -4
	secici.offset_top = -270
	secici.offset_bottom = -96
	add_child(secici)
	var v := VBoxContainer.new()
	secici.add_child(v)
	v.add_child(UI.etiket("Slot %d için seç" % (i + 1), 12, UI.KREM, 800))
	var g := GridContainer.new()
	g.columns = 4
	v.add_child(g)
	var secenek: Array = []
	for t in o.aletler:
		if t.id != "el":
			secenek.append(t)
	for c in ["bandaj", "su"]:
		secenek.append({"c": c})
	for t in secenek:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(48, 48)
		b.expand_icon = true
		b.icon = ESYA.ikon(str(t.c if t.has("c") else t.id))
		b.add_theme_constant_override("icon_max_width", 28)
		UI.stil(b, UI.KAHVE, UI.KREM)
		b.pressed.connect(func() -> void:
			for j in 3:
				if qs[j] != null and (qs[j] == t or (t.has("c") and qs[j].has("c") and qs[j].c == t.c)):
					qs[j] = null
			qs[i] = t
			if not t.has("c"):
				o.alet_i = _alet_idx(t)
			secici.visible = false)
		g.add_child(b)
