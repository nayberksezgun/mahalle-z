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
	"pBalik": [45, 0, 0, 0, ""], "pHamsi": [25, 0, 0, 0, ""], "pIstavrit": [35, 0, 0, 0, ""], "pCipura": [50, 0, 0, 0, ""], "pPalamut": [60, 0, 0, 0, ""], "pLufer": [75, 0, 0, 0, ""],
	"ekmek": [38, 0, 0, 0, ""], "peynir": [30, 0, 0, 0, ""], "ihlamur": [0, 30, 40, 0, "Boğazım açıldı. Ellerim ısındı."],
	"bandaj": [0, 0, 35, 0, ""], "ilkYardim": [0, 0, 60, 0, ""],
}

const FIRLAT := preload("res://kodlar/firlat.gd")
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
# web "bag6" yerleşimi (çanta sekmesi): üstte sahne, sağda kartlar, altta koyu levha
var ust6: Control
var alt6: BoxContainer
var det6: PanelContainer
var det_ic: VBoxContainer
var kart6: VBoxContainer
var sayi6: Label
var vit: Control      # vitrin.gd: karakterin yakından görünümü
var sc_p: ScrollContainer
var sc_b: ScrollContainer
var _acik := false
var bag_b: Button
var uret_b: Button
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
	kemer = HUD.resim("kemer")
	kemer.anchor_left = 0.5
	kemer.anchor_right = 0.5
	kemer.anchor_top = 1.0
	kemer.anchor_bottom = 1.0
	kemer.offset_left = -119
	kemer.offset_right = 119
	kemer.offset_top = -52
	kemer.offset_bottom = -6
	kemer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(kemer)
	var d := Button.new()
	d.focus_mode = Control.FOCUS_NONE
	d.anchor_left = 0.5
	d.anchor_right = 0.5
	d.anchor_top = 1.0
	d.anchor_bottom = 1.0
	d.offset_left = -113
	d.offset_right = -71
	d.offset_top = -48
	d.offset_bottom = -8
	var sb := _yuva("yuva")
	for n in ["normal", "hover", "pressed", "focus"]:
		d.add_theme_stylebox_override(n, sb)
	d.icon = load("res://varliklar/arayuz/canta.png")
	d.expand_icon = true
	d.add_theme_constant_override("icon_max_width", 28)
	d.pressed.connect(func() -> void:   # açıkken aynı düğme kapatır
		if _acik and sekme == 0:
			kapat()
			return
		sekme = 0
		ac())
	bag_b = d
	add_child(d)
	sayi = UI.etiket("", 10, Color.WHITE, 800)
	sayi.anchor_left = 0.5
	sayi.anchor_right = 0.5
	sayi.anchor_top = 1.0
	sayi.anchor_bottom = 1.0
	sayi.offset_left = -90
	sayi.offset_top = -52
	sayi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sayi)
	cap_l = UI.etiket("", 10, Color("#d8cfae"), 800)
	cap_l.anchor_left = 0.5
	cap_l.anchor_right = 0.5
	cap_l.anchor_top = 1.0
	cap_l.anchor_bottom = 1.0
	cap_l.offset_left = -119
	cap_l.offset_right = -65
	cap_l.offset_top = -23
	cap_l.offset_bottom = -9
	cap_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cap_l)
	var u := Button.new()
	u.focus_mode = Control.FOCUS_NONE
	u.anchor_left = 0.5
	u.anchor_right = 0.5
	u.anchor_top = 1.0
	u.anchor_bottom = 1.0
	u.offset_left = 71
	u.offset_right = 113
	u.offset_top = -48
	u.offset_bottom = -8
	for n in ["normal", "hover", "pressed", "focus"]:
		u.add_theme_stylebox_override(n, sb)
	u.icon = load("res://varliklar/arayuz/uretim.png")
	u.expand_icon = true
	u.add_theme_constant_override("icon_max_width", 30)
	u.pressed.connect(func() -> void:
		if _acik and sekme != 0:
			kapat()
			return
		sekme = 1
		ac())
	uret_b = u
	add_child(u)
	uret_rozet = UI.etiket("", 10, Color.WHITE, 800)
	uret_rozet.anchor_left = 0.5
	uret_rozet.anchor_right = 0.5
	uret_rozet.anchor_top = 1.0
	uret_rozet.anchor_bottom = 1.0
	uret_rozet.offset_left = 97
	uret_rozet.offset_right = 117
	uret_rozet.offset_top = -55
	uret_rozet.offset_bottom = -39
	uret_rozet.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	uret_rozet.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var rs := UI.kutu(Color("#c0392b"), Color("#2a1008"), 1)
	rs.set_corner_radius_all(3)
	rs.set_content_margin_all(1)
	uret_rozet.add_theme_stylebox_override("normal", rs)
	uret_rozet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	uret_rozet.visible = false
	add_child(uret_rozet)
	_slotlar_kur()

	panel = UI.panel(Color(0.11, 0.1, 0.09, 0.97))
	var lv := UI.levha()
	lv.content_margin_left = 14
	lv.content_margin_right = 14
	panel.add_theme_stylebox_override("panel", lv)
	panel.visible = false
	panel.anchor_right = 1.0
	panel.anchor_top = 0.4
	panel.anchor_bottom = 1.0
	panel.offset_left = 8
	panel.offset_right = -8
	panel.offset_top = 0
	panel.offset_bottom = -64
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
	sc_p = sc
	icerik = VBoxContainer.new()
	icerik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	icerik.add_theme_constant_override("separation", 6)
	sc.add_child(icerik)
	mesaj = UI.etiket("", 13, Color("#f0b04a"), 800)
	mesaj.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mesaj.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mesaj.custom_minimum_size.y = 20
	v.add_child(mesaj)
	_b6_kur()


## Yan ekran: solda eşyalar, sağda durum ya da seçilen eşya; üretim ve inşa tam boy
func _duzen() -> void:
	var y: bool = Oturum.yatay
	panel.anchor_top = 0.0 if y else 0.4
	panel.offset_top = 8 if y else 0
	panel.offset_bottom = -58 if y else -64
	alt6.vertical = not y
	alt6.anchor_top = 0.0 if y else 0.39
	alt6.offset_top = 58 if y else 0
	alt6.offset_bottom = -56 if y else 0
	alt6.offset_left = 10 if y else 0
	alt6.offset_right = -10 if y else 0
	alt6.get_child(0).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	alt6.get_child(0).size_flags_stretch_ratio = 1.25 if y else 1.0
	det6.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	(det6.get_theme_stylebox("panel") as StyleBoxFlat).content_margin_bottom = 10 if y else 76
	kart6.anchor_left = 0.57 if y else 0.52


func _b6_kur() -> void:
	ust6 = Control.new()
	ust6.set_anchors_preset(Control.PRESET_FULL_RECT)
	ust6.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ust6.visible = false
	add_child(ust6)
	vit = preload("res://kodlar/vitrin.gd").new()
	ust6.add_child(vit)
	vit.kur(o)
	var h := HBoxContainer.new()
	h.anchor_right = 1.0
	h.offset_left = 14
	h.offset_right = -14
	h.offset_top = 10
	h.offset_bottom = 54
	h.add_theme_constant_override("separation", 8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ust6.add_child(h)
	var bs := UI.etiket("Çanta", 18, Color("#f1e5cf"), 800)
	bs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bs.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bs.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	bs.add_theme_constant_override("shadow_offset_y", 1)
	h.add_child(bs)
	var pill := PanelContainer.new()
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.165, 0.1, 0.045, 0.93)
	ps.set_border_width_all(2)
	ps.border_color = Color("#8a5e30")
	ps.content_margin_left = 9
	ps.content_margin_right = 9
	ps.content_margin_top = 4
	ps.content_margin_bottom = 4
	pill.add_theme_stylebox_override("panel", ps)
	sayi6 = UI.etiket("", 12, Color("#d8cfbb"), 700)
	pill.add_child(sayi6)
	h.add_child(pill)
	var x := Button.new()
	x.focus_mode = Control.FOCUS_NONE
	x.text = "×"
	x.custom_minimum_size = Vector2(40, 40)
	x.add_theme_font_size_override("font_size", 22)
	x.add_theme_color_override("font_color", Color("#e8dcc0"))
	var xs := StyleBoxFlat.new()
	xs.bg_color = Color("#8c2f1d")
	xs.set_border_width_all(2)
	xs.border_color = Color("#1c1006")
	for n in ["normal", "hover", "pressed", "focus"]:
		x.add_theme_stylebox_override(n, xs)
	x.pressed.connect(kapat)
	h.add_child(x)
	kart6 = VBoxContainer.new()
	kart6.anchor_left = 0.52
	kart6.anchor_right = 1.0
	kart6.offset_right = -14
	kart6.offset_top = 62
	kart6.add_theme_constant_override("separation", 8)
	kart6.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ust6.add_child(kart6)
	alt6 = BoxContainer.new()
	alt6.vertical = true
	alt6.anchor_top = 0.39
	alt6.anchor_right = 1.0
	alt6.anchor_bottom = 1.0
	alt6.visible = false
	alt6.add_theme_constant_override("separation", 0)
	add_child(alt6)
	var low := PanelContainer.new()
	low.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var ls := UI.levha()
	ls.content_margin_left = 13
	ls.content_margin_right = 13
	ls.content_margin_top = 15
	ls.content_margin_bottom = 14
	low.add_theme_stylebox_override("panel", ls)
	alt6.add_child(low)
	sc_b = ScrollContainer.new()
	sc_b.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	low.add_child(sc_b)
	det6 = PanelContainer.new()
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color("#241509")
	ds.border_width_top = 3
	ds.border_color = Color("#8a5e30")
	ds.content_margin_left = 14
	ds.content_margin_right = 14
	ds.content_margin_top = 10
	ds.content_margin_bottom = 76
	det6.add_theme_stylebox_override("panel", ds)
	det_ic = VBoxContainer.new()
	det_ic.add_theme_constant_override("separation", 4)
	det6.add_child(det_ic)
	alt6.add_child(det6)
	move_child(alt6, 0)
	move_child(ust6, 0)
	_duzen()
	Oturum.ekran_dondu.connect(func() -> void:
		_duzen()
		if _acik:
			_ciz())


## web üretim/inşa penceresi: çerçevesiz, yuvarlak köşeli koyu kartlar
func _yumusat_kutu(pc: PanelContainer, r: int) -> void:
	var st := pc.get_theme_stylebox("panel") as StyleBoxFlat
	if st == null:
		return
	st = st.duplicate()
	st.set_corner_radius_all(r)
	st.set_border_width_all(0)
	st.shadow_size = 0
	pc.add_theme_stylebox_override("panel", st)


func _yumusat(k: Node) -> void:
	for c in k.get_children():
		if c is PanelContainer:
			var st := (c as PanelContainer).get_theme_stylebox("panel") as StyleBoxFlat
			if st:
				st = st.duplicate()
				st.set_corner_radius_all(0)
				st.set_border_width_all(2)
				st.border_color = Color("#7a5228")
				st.shadow_size = 0
				st.content_margin_left = 10
				st.content_margin_right = 10
				st.content_margin_top = 10
				st.content_margin_bottom = 10
				st.bg_color = Color("#2e1b0c") if st.bg_color.r > 0.13 else Color("#23170d")
				(c as PanelContainer).add_theme_stylebox_override("panel", st)
		elif c is Button:
			var b := c as Button
			var st2 := b.get_theme_stylebox("normal") as StyleBoxFlat
			if st2:
				for nm in ["normal", "hover", "pressed", "focus"]:
					var sx := (b.get_theme_stylebox(nm) as StyleBoxFlat).duplicate() as StyleBoxFlat
					sx.set_corner_radius_all(0)
					sx.set_border_width_all(2)
					sx.border_color = Color("#1c1006")
					sx.content_margin_left = 5
					sx.content_margin_right = 5
					b.add_theme_stylebox_override(nm, sx)
		_yumusat(c)


func _goster() -> void:
	var b6 := sekme == 0
	var ac_b6: bool = _acik and b6
	if o.hud:
		o.hud.visible = not ac_b6
	o.arayuz_kok.visible = not ac_b6
	o.harita_yon.visible = not ac_b6
	o.duraklat.visible = not ac_b6
	cap_l.visible = not ac_b6
	for b in slot_d:
		b.visible = not ac_b6
	kemer.visible = not ac_b6
	panel.visible = _acik and not b6
	ust6.visible = _acik and b6
	alt6.visible = _acik and b6
	kart6.visible = not Oturum.yatay or sec == ""
	det6.self_modulate.a = 0.0 if Oturum.yatay and sec == "" else 1.0
	det_ic.visible = not Oturum.yatay or sec != ""
	vit.goster(ac_b6)


var _gun_t := 1.0


func _process(_dt: float) -> void:
	_gun_t += _dt
	if o:
		if _gun_t < 0.12 and not _acik and not (_basili[0] or _basili[1] or _basili[2]):   # kapalıyken saniyede 8 kez yeter
			return
		var _dt2 := _gun_t
		_gun_t = 0.0
		# duraklat / harita açıkken çanta düğmeleri onların altında kalsın
		var ustte: bool = (o.duraklat != null and o.duraklat.kutu.visible) or (o.harita_yon != null and o.harita_yon.tam != null and o.harita_yon.tam.visible)
		layer = 27 if ustte else 32
		var n: int = o.canta_dolu_goz()
		cap_l.text = "%d/%d" % [n + o.emanet(), o.canta_boyu() + o.emanet()]
		var ys := _yapilabilir_say()
		var tp: int = ys[0] + ys[1]
		uret_rozet.visible = tp > 0
		uret_rozet.text = str(tp)
		_slot_guncelle(_dt2)


func ac() -> void:
	o.tut_say("bag")
	get_tree().paused = true
	_acik = true
	_ciz()


func kapat() -> void:
	get_tree().paused = false
	_acik = false
	_goster()
	_kamera(false)


## web: çanta açılınca kamera oyuncuyu sol üst köşeye alır (cam.x +1.1, cam.z +2.7)
func _kamera(kay: bool) -> void:
	if o.ic:
		return
	o.cam_x = o.px + (1.1 if kay else 0.0)
	o.cam_z = o.pz + (2.7 if kay else 0.0)
	var kc: float = o.kamera_carpan * (1.0 if o.ic or Oturum.kapali(o.bolge) else o.KAM_YAKIN)
	o.cam.position = Vector3(o.cam_x, 12.5 * kc, o.cam_z + 10.5 * kc)
	o.cam.look_at(Vector3(o.cam_x, 0, o.cam_z), Vector3.UP)


func _msg(s: String) -> void:
	if not _acik:   # çanta kapalıyken oyun yazısı olarak çıksın
		o.ipucu(s)
		return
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
		if (not r.tezgah or INS.masa_yakin()) and o.lvl >= r.lvl and _ogrendi(r) and _var_mi(r.req):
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
		sayi6.text = "%d/%d" % [o.canta_dolu_goz() + o.emanet(), o.canta_boyu() + o.emanet()]
		return
	if false:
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
				rz = " %d" % (ys[0] + ys[1])
			var b := UI.dugme(tn + rz, false, 42, 12)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.size_flags_stretch_ratio = 1.35 if ti == 4 else 1.0
			b.clip_text = true
			UI.stil(b, Color("#d9942f") if sekme == ti else Color("#4a2f17"), Color("#2a1604") if sekme == ti else UI.AH_YAZI)
			for nm in ["normal", "hover", "pressed", "focus"]:
				var sx := b.get_theme_stylebox(nm) as StyleBoxFlat
				sx.set_border_width_all(2)
				sx.border_color = Color("#1c1006")
				sx.content_margin_left = 4
				sx.content_margin_right = 4
			b.pressed.connect(func() -> void:
				sekme = ti
				sec = ""
				_ciz())
			ust.add_child(b)
	var x := UI.dugme("×", false, 42, 18)
	x.custom_minimum_size.x = 40
	UI.stil(x, Color("#8c2f1d"), UI.KREM)
	for nm in ["normal", "hover", "pressed", "focus"]:
		var sx2 := x.get_theme_stylebox(nm) as StyleBoxFlat
		sx2.set_border_width_all(2)
		sx2.border_color = Color("#1c1006")
		sx2.content_margin_left = 4
		sx2.content_margin_right = 4
	x.pressed.connect(kapat)
	ust.add_child(x)


var _son_sekme: Array = []


func _ciz() -> void:
	_goster()
	if sekme == 0:
		vit.yenile(str(o.aletler[secT if secT >= 0 and secT < o.aletler.size() else o.alet_i].id))
	_kamera(sekme == 0)
	var hedef: ScrollContainer = sc_b if sekme == 0 else sc_p
	if icerik.get_parent() != hedef:
		icerik.reparent(hedef)
	if [sekme, kat] != _son_sekme:   # başka bölüme geçince liste baştan başlasın
		_son_sekme = [sekme, kat]
		hedef.scroll_vertical = 0
	_ust_ciz()
	for c in icerik.get_children():
		c.queue_free()
	for c in det_ic.get_children():
		c.queue_free()
	for c in kart6.get_children():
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
	if sekme != 0:
		_yumusat(icerik)
		if "--genis" in OS.get_cmdline_user_args():
			_genis_yaz(icerik, 0)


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


func _kart6(baslik: String, deger: String, renk: Color, boy: int, bar := -1.0) -> Control:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.165, 0.1, 0.045, 0.93)
	sb.set_border_width_all(2)
	sb.border_color = Color("#8a5e30")
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 9
	sb.content_margin_bottom = 9
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(v)
	v.add_child(UI.etiket(baslik, 10, Color("#c4ab7f"), 700))
	v.add_child(UI.etiket(deger, boy, renk, 900))
	if bar >= 0.0:
		var bg := Panel.new()
		bg.custom_minimum_size.y = 6
		var bs := StyleBoxFlat.new()
		bs.bg_color = Color("#2c2823")
		bs.set_corner_radius_all(3)
		bg.add_theme_stylebox_override("panel", bs)
		var dolu := ColorRect.new()
		dolu.color = Color("#9cb84a")
		dolu.anchor_bottom = 1.0
		dolu.anchor_right = clampf(bar, 0.0, 1.0)
		bg.add_child(dolu)
		var sp := Control.new()
		sp.custom_minimum_size.y = 4
		v.add_child(sp)
		v.add_child(bg)
	return p


## web .it hücresi: koyu yuvarlak kare, ikon ortada, adet sağ altta
func _hucre6(id: String, alt: String, sec_mi: bool, eq_mi: bool, rozet := 0) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(51, 54)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.expand_icon = true
	b.icon = ESYA.ikon(id)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	b.add_theme_constant_override("icon_max_width", 34)
	var kenar := Color("#9cb84a") if sec_mi else (Color("#f0b04a") if eq_mi else Color("#7a5228"))
	var zem := Color("#333d1c") if sec_mi else Color("#24150a")
	var st := UI.kutu(zem, kenar, 2)
	for nm in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(nm, st)
	if alt != "":
		var l := UI.etiket(alt, 11, Color("#efe6d3"), 700)
		l.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		l.offset_left = -40
		l.offset_right = -4
		l.offset_top = -17
		l.offset_bottom = -2
		l.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l.add_theme_color_override("font_shadow_color", Color.BLACK)
		l.add_theme_constant_override("shadow_offset_y", 1)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(l)
	if rozet > 0:
		var q := UI.etiket(str(rozet), 9, Color("#1a120a"), 800)
		q.position = Vector2(4, 3)
		var qs2 := StyleBoxFlat.new()
		qs2.bg_color = Color("#f0b04a")
		qs2.set_corner_radius_all(6)
		qs2.content_margin_left = 4
		qs2.content_margin_right = 4
		q.add_theme_stylebox_override("normal", qs2)
		q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(q)
	return b


## Yeşilden kırmızıya kalan dayanıklılık
static func dayan_renk(u: float) -> Color:
	return Color("#c8402c").lerp(Color("#d9a02f"), u * 2.0) if u < 0.5 else Color("#d9a02f").lerp(Color("#6fae3c"), u * 2.0 - 1.0)


## Hücrenin altına dayanıklılık çubuğu
func _dayan_ekle(b: Control, u: float, kenar := 4.0) -> void:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	c.offset_left = kenar
	c.offset_right = -kenar
	c.offset_top = -9
	c.offset_bottom = -4
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		c.draw_rect(Rect2(0, 0, c.size.x, 5), Color("#120a04"))
		c.draw_rect(Rect2(1, 1, maxf(2.0, (c.size.x - 2.0) * clampf(u, 0.0, 1.0)), 3), dayan_renk(clampf(u, 0.0, 1.0))))
	b.add_child(c)


## Can, enerji, açlık, susuzluk: çanta açıkken de görünsün
func _durum_karti() -> Control:
	var p := _kart6("DURUM", "", Color.WHITE, 1)
	var v: VBoxContainer = p.get_child(0)
	v.get_child(1).queue_free()
	v.add_theme_constant_override("separation", 5)
	for q in [["st_can", o.can / maxf(1.0, o.can_max()), "#c9402e"], ["st_enerji", o.enerji / 100.0, "#d9b02f"], ["st_aclik", o.aclik / 100.0, "#c8813a"], ["st_susuzluk", o.su / 100.0, "#4a9ad4"]]:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 7)
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var i := TextureRect.new()
		i.texture = load("res://varliklar/arayuz/%s.png" % q[0])
		i.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		i.custom_minimum_size = Vector2(18, 18)
		i.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(i)
		var u := clampf(float(q[1]), 0.0, 1.0)
		var renk := Color(q[2])
		var c := Control.new()
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.draw.connect(func() -> void:
			c.draw_rect(Rect2(0, 3, c.size.x, 12), Color("#120a04"))
			c.draw_rect(Rect2(2, 5, (c.size.x - 4.0) * u, 8), renk)
			c.draw_rect(Rect2(2, 5, (c.size.x - 4.0) * u, 2), renk.lightened(0.3)))
		h.add_child(c)
		var y := UI.etiket(str(roundi(u * 100.0)), 11, Color("#f1e5cf") if u > 0.25 else Color("#ff7a5c"), 800)
		y.custom_minimum_size.x = 24
		y.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		h.add_child(y)
		v.add_child(h)
	return p


func _canta_ciz() -> void:
	var HV = o.hava_yon
	var zr: int = HV.armor()
	var sg := 100 - roundi(HV.uyku)
	kart6.add_child(_durum_karti())
	var iki := HBoxContainer.new()
	iki.add_theme_constant_override("separation", 6)
	iki.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for q in [["ZIRH", str(zr), Color("#9cb84a"), minf(1.0, zr / 35.0)], ["DİNÇLİK", "%%%d" % sg, Color("#6fb2e0"), sg / 100.0]]:
		var kq := _kart6(q[0], q[1], q[2], 19, q[3])
		kq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		iki.add_child(kq)
	kart6.add_child(iki)
	var mj: Dictionary = Oturum.meslek()
	var jr := HBoxContainer.new()
	jr.add_theme_constant_override("separation", 4)
	jr.add_child(UI.etiket(str(mj.get("n", "")), 11, Color("#f0b04a"), 800))
	var jt := " · Meslek görevini bitir, seviye açılsın"
	if o.has_method("jlv") and bool(o._bayrak.get("jqDone", false)):
		jt = " · Meslek Sv %d" % o.jlv()
	jr.add_child(UI.etiket(jt.strip_edges(false, true), 11, Color("#c4ab7f"), 600))
	icerik.add_child(jr)
	var sat := HBoxContainer.new()
	sat.alignment = BoxContainer.ALIGNMENT_CENTER
	sat.add_theme_constant_override("separation", 7)
	var adlar := {"kask": "Kafa", "govde": "Gövde", "eldiven": "Eller", "pantolon": "Bacak", "bot": "Ayak", "canta": "Sırt"}
	for k in ["kask", "govde", "eldiven", "pantolon", "bot", "canta"]:
		var gl: int = HV.glv(k)
		var kol := VBoxContainer.new()
		kol.add_theme_constant_override("separation", 3)
		var cell := PanelContainer.new()
		cell.custom_minimum_size = Vector2(50, 50)
		var cs := StyleBoxFlat.new()
		cs.bg_color = Color("#333d1c") if gl > 0 else Color("#24150a")
		cs.border_color = Color("#9cb84a") if gl > 0 else Color("#7a5228")
		cs.set_border_width_all(2)
		cs.content_margin_left = 8
		cs.content_margin_right = 8
		cs.content_margin_top = 8
		cs.content_margin_bottom = 8
		cell.add_theme_stylebox_override("panel", cs)
		var ct := TextureRect.new()
		ct.texture = ESYA.ikon(("g_%s%d" % [k, gl]) if gl > 0 else "g_bos_" + k)
		ct.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ct.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if gl <= 0:
			ct.modulate = Color(1, 1, 1, 0.28)
		cell.add_child(ct)
		kol.add_child(cell)
		var ad_g: String = adlar[k]
		if gl > 0:
			ad_g += (" +%d" % ESYA.BPB[gl]) if k == "canta" else ""
			if k != "canta":
				var tut := Control.new()   # PanelContainer içeriği yayar; çubuk için serbest katman
				tut.mouse_filter = Control.MOUSE_FILTER_IGNORE
				cell.add_child(tut)
				_dayan_ekle(tut, float(HV.gear()[k].d) / float(ESYA.GEARD[gl - 1]), -4.0)
		var gl_et := UI.etiket(ad_g, 9, Color("#c4ab7f"), 700)
		gl_et.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		kol.add_child(gl_et)
		sat.add_child(kol)
	icerik.add_child(sat)
	var bosluk := Control.new()
	bosluk.custom_minimum_size.y = 8
	icerik.add_child(bosluk)
	_baslik("Aletler")
	var tg := GridContainer.new()
	tg.columns = 6
	tg.add_theme_constant_override("h_separation", 7)
	tg.add_theme_constant_override("v_separation", 7)
	if o.emanet() == 1:   # 51. göz: Rasim'in tabancası
		var ei: int = o.aletler.find_custom(func(t): return t.id == "tabanca")
		var eg := HBoxContainer.new()
		eg.add_theme_constant_override("separation", 8)
		var eh := _hucre6("tabanca", "", ei == secT, ei == o.alet_i, qs.find(o.aletler[ei]) + 1)
		eh.pressed.connect(func() -> void:
			secT = -1 if secT == ei else ei
			sec = ""
			_ciz())
		eh.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		eg.add_child(eh)
		var ey := UI.etiket("Rasim’in emaneti\nKendi gözü var, çantada yer tutmaz", 11, Color("#f0d48a"), 700)
		ey.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ey.size_flags_vertical = Control.SIZE_EXPAND_FILL
		eg.add_child(ey)
		icerik.add_child(eg)
		icerik.move_child(eg, icerik.get_child_count() - 2)
	for i in o.aletler.size():
		if o.aletler[i].id == "tabanca":
			continue
		var t: Dictionary = o.aletler[i]
		var d: Dictionary = ESYA.ALET[t.id]
		var h := _hucre6(str(t.id), "", i == secT, i == o.alet_i, qs.find(t) + 1)
		if d.max > 0:
			_dayan_ekle(h, float(t.dur) / float(d.max))
		h.pressed.connect(func() -> void:
			secT = -1 if secT == i else i
			sec = ""
			_ciz())
		tg.add_child(h)
	icerik.add_child(tg)
	_baslik("Eşyalar")
	var g := GridContainer.new()
	g.columns = 6
	g.add_theme_constant_override("h_separation", 7)
	g.add_theme_constant_override("v_separation", 7)
	var var_mi := false
	for id in o.envanter:
		var n: int = o.envanter[id]
		if n <= 0:
			continue
		var_mi = true
		var h2 := _hucre6(str(id), str(n), id == sec, false)
		h2.pressed.connect(func() -> void:
			sec = "" if sec == id else id
			secT = -1
			dq = 1
			_ciz())
		g.add_child(h2)
	if not var_mi:
		icerik.add_child(UI.etiket("Çantan boş. Dal ve taş toplayarak başla.", 12, Color("#c4ab7f"), 600))
	else:
		icerik.add_child(g)
	if secT >= 0 and secT < o.aletler.size():
		_alet_detay()
	elif sec != "" and o.envanter.get(sec, 0) > 0:
		_detay()
	else:
		det_ic.add_child(UI.etiket("Bir eşyaya dokun: kullan, kuşan ya da bırak.", 11, Color("#c4ab7f"), 600))


## Detay panelleri web'deki gibi levhanın altındaki sabit şeritte durur
func _det_ekle(p: Control) -> void:
	det_ic.add_child(p)
	for b in p.find_children("*", "Button", true, false):
		var bt := b as Button
		if bt.has_meta("yuva"):      # hızlı yuva kendi çerçevesiyle kalsın
			continue
		UI.stil(bt, Color("#d07a2c"), Color("#1a120a"))
		for nm in ["normal", "hover", "pressed", "focus"]:
			var sx := bt.get_theme_stylebox(nm) as StyleBoxFlat
			sx.content_margin_left = 5
			sx.content_margin_right = 5


func _alet_detay() -> void:
	var t: Dictionary = o.aletler[secT]
	var d: Dictionary = ESYA.ALET[t.id]
	var p := VBoxContainer.new()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	v.add_child(UI.etiket(str(d.n), 14, UI.KREM, 800))
	if d.max > 0:
		var dc := Control.new()
		dc.custom_minimum_size.y = 10
		_dayan_ekle(dc, float(t.dur) / float(d.max), 0.0)
		v.add_child(dc)
	if t.id == "tabanca":
		var em := UI.etiket("Rasim’in emaneti. Babasından kalma. Kendi gözü var, yer kaplamaz, atılmaz. İşin bitince geri verirsin.", 11, Color("#e8d9b0"), 700)
		em.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(em)
	var oz := preload("res://kodlar/silah.gd").yazi(str(t.id))
	if oz != "":
		var ol := UI.etiket(oz, 11, Color("#ffcf7a"), 700)
		ol.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(ol)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var kb := UI.dugme("Kuşan", true, 38, 13)
	kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kb.pressed.connect(func() -> void:
		o.alet_i = secT
		_ciz())
	h.add_child(kb)
	if t.id != "el":
		_slot_satir(v, t)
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
	_det_ekle(p)


const NOT := {
	"notVer": [["VERESİYE DEFTERİ", "“Kapıcı Hamdi: 3 ekmek, 2 çay. Ödeyecek, yarın.”"], ["VERESİYE DEFTERİ", "“Berber Nuri: borcu yok. Saçımı bedava kesti.”"], ["VERESİYE DEFTERİ", "“Uzun boylu yabancı: bir pil. Adını sordum, ‘Atlas’ dedi. Para vermedi, kapımın kilidini onardı.”"],
		["VERESİYE DEFTERİ", "Son sayfa: “Herkesin borcu silindi. Kapıyı kilitlemeyin, ihtiyacı olan girsin.”"], ["SEN", "Demek burada pil almış. Kilidi de onarmış, tam ona göre."]],
	"notMuh": [["MUHTARIN ANONSU", "“Sevgili hemşehrilerim, mahalleyi boşaltıyoruz.”"], ["MUHTARIN ANONSU", "“Otobüs otogardan kalkacak. Gelemeyen çay ocağında beklesin.”"], ["MUHTARIN ANONSU", "“Allah hepimizi korusun. — Muhtar”"],
		["SEN", "Kâğıdın arkasına kurşun kalemle bir şey yazılmış."], ["MUHTARIN ANONSU", "“Otobüsün nereye gideceğini sordum. ‘Siz anonsu okuyun,’ dediler.”"]],
}


func _not_oku(k: String) -> void:
	kapat()
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(NOT[k], func() -> void:
		o.get_tree().paused = false
		if not o._bayrak.has(k + "O"):
			o._bayrak[k + "O"] = 1
			o.xp_ekle(80))


func _detay() -> void:
	var p := VBoxContainer.new()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	v.add_child(UI.etiket("%s ×%d" % [_ad(sec), o.envanter[sec]], 14, UI.KREM, 800))
	var ds := UI.etiket(ESYA.ACIKLAMA.get(sec, ""), 11, Color("#c4ab7f"), 600)
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(ds)
	if _slota_olur(sec):
		_slot_satir(v, {"c": sec})
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	if YEMEK.has(sec):
		var k := UI.dugme("Kullan", true, 38, 13)
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		k.pressed.connect(func() -> void: kullan(sec))
		h.add_child(k)
	if NOT.has(sec):
		var nb := UI.dugme("Oku", true, 38, 13)
		nb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var kk := sec
		nb.pressed.connect(func() -> void: _not_oku(kk))
		h.add_child(nb)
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
	if sec == "tulum":
		var tu := UI.dugme("Uyu", true, 38, 13)
		tu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tu.pressed.connect(func() -> void:
			kapat()
			var ne: String = o.insa_yon.tulumda_uyu()
			if ne != "":
				ac()
				_msg(ne))
		h.add_child(tu)
	if FIRLAT.ATILAN.has(sec):
		var fr := UI.dugme("Kur" if sec == "elSireni" else "Fırlat", true, 38, 13)
		fr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fr.pressed.connect(func() -> void:
			var ne := sec
			kapat()
			FIRLAT.at(o, ne))
		h.add_child(fr)
	if sec == "defineHaritasi":
		var dh := UI.dugme("Haritaya bak", true, 38, 13)
		dh.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dh.pressed.connect(func() -> void:
			var s0: String = o.kis_yon.define_ac()
			if s0 != "":
				_msg(s0)
				return
			kapat()
			o.hud.duyur("Yer işaretlendi", "Haritadaki işarete git, kaz.", 3.4))
		h.add_child(dh)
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
	var b1 := UI.dugme(("Bırak" if FIRLAT.ATILAN.has(sec) else "At") + (" ×%d" % dq if have > 1 else ""), false, 38, 13)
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
	_det_ekle(p)


## hemen: hareket bitti (ya da çanta açıkken yeniyor), etkisi işlensin
func kullan(id: String, hemen := false) -> void:
	var e: Array = YEMEK[id]
	if e[0] > 0 and e[1] == 0 and e[2] == 0 and e[3] == 0 and o.aclik > 97:
		_msg("Karnın tok.")
		return
	if e[1] > 0 and e[0] == 0 and o.su > 97:
		_msg("Susuz değilsin.")
		return
	if e[2] > 0 and o.can >= o.can_max() and o.zehir <= 0.0 and o.kanama <= 0.0:
		_msg("Canın tam.")
		return
	if not hemen and o.el_is != null and not o.uretim_yon.aktif():
		if id == "bandaj" or id == "ilkYardim":
			if _acik:
				kapat()
			if o.el_is.ne != "sar":
				o.el_is.basla("sar", id, 1.5 if id == "bandaj" else 2.2, "Yaranı sarıyorsun", null, func() -> void: kullan(id, true))
			return
		if not _acik:   # hızlı slottan: yerken yürüyebilir, etkisi hemen işler
			o.el_is.basla("ic" if (e[1] > 0 and e[0] == 0) or id == "cay" else "ye", id, 1.0, "", null, func() -> void: pass)
	if int(o.envanter.get(id, 0)) <= 0:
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
	if e[2] > 0 and o.zehir > 0.0:   # bandaj ve ilk yardım zehri de keser
		o.zehir = 0.0
	if id == "bandaj" or id == "ilkYardim":
		o.kanama = 0.0
	if e[3] > 0:
		o.zehir = maxf(o.zehir, float(e[3]))
	if id != "bandaj" and id != "ilkYardim":
		Ses.cal("drink" if (e[1] > 0 and e[0] == 0) else "eat", 0.9)
	o.envanter[id] -= 1
	if o.envanter[id] <= 0:
		o.envanter.erase(id)
		sec = ""
	if id == "konserve":
		o.ver("bosKonserve", 1)
	if id == "bandaj" or id == "ilkYardim":
		o.hud.yukselen(o.px, o.pz, "+%d CAN" % roundi(can_ek), Color("#8fe06a"), 2.3)
	if not _acik:
		return
	_msg(e[4] if e[4] != "" else "Tamam.")
	_ciz()


func _birak(n: int) -> void:
	if sec in ESYA.GOREV_ESYA:
		_msg("Bu bir görev eşyası, atamazsın.")
		return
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
	n.custom_minimum_size.x = 30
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
	le.custom_minimum_size = Vector2(30, 28)
	le.add_theme_font_override("font", HUD.yazi_tipi(700))
	le.add_theme_font_size_override("font_size", 12)
	for nm in ["normal", "focus"]:
		le.add_theme_stylebox_override(nm, UI.kutu(Color("#1c1006"), Color("#7a5228"), 2))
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
	rv.custom_minimum_size.x = 58
	for c in KATLAR:
		if c[0] != "hepsi" and not liste.any(func(r: Dictionary) -> bool: return r.kat == c[0]):
			continue
		var b := UI.dugme(c[1], false, 40, 11)
		UI.stil(b, UI.TURUNCU if kat == c[0] else Color("#4a2f17"), Color("#2a1a08") if kat == c[0] else UI.KREM)
		b.pressed.connect(func() -> void:
			kat = c[0]
			_ciz())
		rv.add_child(b)
	return rv


const ILK := "tasBalta"      # oyunda ilk yapılan şey: listede hep en üstte


## Üretim sırası: önce Taş Balta, sonra seviyesi yetenler, en altta kilitliler (açılacağı seviyeye göre)
func _tarif_sira() -> Array:
	var gr := {}
	for r in ESYA.TARIF:
		var k := 0 if r.id == ILK else (1 if o.lvl >= int(r.lvl) else 1 + int(r.lvl))
		if not gr.has(k):
			gr[k] = []
		gr[k].append(r)
	var an := gr.keys()
	an.sort()
	var l := []
	for k in an:
		l.append_array(gr[k])
	return l


func _uretim_ciz() -> void:
	var masa_sekme: bool = sekme == 3
	var liste: Array = []
	for r in _tarif_sira():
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
	for r in _tarif_sira():
		if r.job != "" and r.job != Oturum.meslek_id():
			continue
		if (not r.tezgah or INS.masa_yakin()) and o.lvl >= r.lvl and _ogrendi(r) and _var_mi(r.req):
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
		var yk := UI.etiket("Üzerindekilerle şu an üretebileceğin ya da kurabileceğin bir şey yok. Malzeme topla.", 12, Color("#b8ae94"), 500)
		yk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sv.add_child(yk)


const IB := {"home": "baraka", "istahta": "istahta", "kumes": "kumes", "fire": "kamp", "bed": "yatak", "chest": "sandik", "chest2": "sandik2", "garden": "bostan", "collector": "toplayici", "fence": "cit", "alarm": "alarm", "barikat": "barikat", "barikat3": "barikat3", "tuzak": "tuzak", "kapan": "kapan", "bench": "masa"}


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
		INS.yer_yon.ac(k))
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
		elif k in ["bed", "chest", "chest2", "istahta"] and INS.ev() == null:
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
			INS.yer_yon.ac(k))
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
				kapat()
				INS.yukselt(sev))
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
				kapat()
				INS.bostan_yukselt(sev))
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


## Bazı tarifler birinden öğrenilir (r.ogr = bayrak)
func _ogrendi(r: Dictionary) -> bool:
	return not r.has("ogr") or o._bayrak.has(str(r.ogr)) or int(o.gorev.get("u1", 0)) == 2


func _tarif_satiri(r: Dictionary, ata: Control) -> Control:
	var kilit: bool = o.lvl < r.lvl
	var masasiz: bool = r.tezgah and not o.insa_yon.masa_yakin()
	var ogren: bool = not _ogrendi(r)
	var yapilir: bool = (not kilit) and (not masasiz) and (not ogren) and _var_mi(r.req)
	var p := UI.panel(Color(0.16, 0.13, 0.09, 1.0) if not kilit else Color(0.12, 0.11, 0.1, 1.0))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	h.add_child(_ikon_kutu(str(r.sonuc) if r.tur != "gear" else "g_%s%d" % [r.sonuc, int(r.adet)]))
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 3)
	h.add_child(v)
	var ad := UI.etiket(r.ad, 14, Color("#9ad05a") if yapilir else (Color("#807868") if kilit else UI.KREM), 800)
	ad.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(ad)
	var ds := UI.etiket(("Seviye %d gerekli" % r.lvl) if kilit else ("Hurdacı Sabri’nin işini bitir, yapmayı o öğretsin." if ogren else r.ds), 11, Color("#b8ae94"), 500)
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(ds)
	var oz := preload("res://kodlar/silah.gd").yazi(str(r.sonuc)) if r.tur == "alet" and not kilit else ""
	if oz != "":
		var ol := UI.etiket(oz, 11, Color("#ffcf7a"), 700)
		ol.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(ol)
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
		var dot := UI.etiket("Öğren" if ogren else "Masa\nlazım" if masasiz else "Eksik", 11, Color("#e0a468") if masasiz else Color("#c98a7a"), 700)
		dot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(dot)
	ata.add_child(p)
	return p


## hemen: tezgâh animasyonu bitince (ya da testte) eşya doğrudan çıkar
func _yap(r: Dictionary, hemen := false) -> void:
	if not _var_mi(r.req) or not _ogrendi(r) or o.lvl < r.lvl or (r.tezgah and not o.insa_yon.masa_yakin()):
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
	if not hemen and o.uretim_yon.buyuk(r):
		kapat()
		o.uretim_yon.basla(r, func() -> void: _yap(r, true))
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
	if not _acik:   # tezgâhtan geldi: sessizce çantaya girer
		o.ipucu("%s hazır." % r.ad)
		return
	Ses.cal("craft", 0.8)
	_msg("Üretildi: " + r.ad + (" ×%d" % n if n > 1 else ""))
	_ciz()


# ---------------- hızlı slotlar (web: q0..q2) ----------------
var kemer: TextureRect
var slot_l: Array = []
static var _yv := {}


static func _yuva(ad: String) -> StyleBoxTexture:
	if not _yv.has(ad):
		var sb := StyleBoxTexture.new()
		sb.texture = HUD.parca(ad)
		sb.set_content_margin_all(5)
		_yv[ad] = sb
	return _yv[ad]


func _slotlar_kur() -> void:
	for i in 3:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.anchor_left = 0.5
		b.anchor_right = 0.5
		b.anchor_top = 1.0
		b.anchor_bottom = 1.0
		b.offset_left = -67 + i * 46
		b.offset_right = b.offset_left + 42
		b.offset_top = -48
		b.offset_bottom = -8
		var sb := _yuva("yuva")
		for n in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(n, sb)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_constant_override("icon_max_width", 30)
		b.clip_text = true   # uzun ad kutuyu büyütüp yandakinin üstüne binmesin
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
		var sl := UI.etiket("", 11, Color("#ece4d0"), 900)   # adet / dayanıklılık: sağ alt köşe
		sl.set_anchors_preset(Control.PRESET_FULL_RECT)
		sl.offset_right = -4
		sl.offset_bottom = -1
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		sl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sl.add_theme_color_override("font_outline_color", Color("#1f1a17"))
		sl.add_theme_constant_override("outline_size", 4)
		b.add_child(sl)
		slot_l.append(sl)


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
		if FIRLAT.ATILAN.has(t.c) and o.envanter.get(t.c, 0) > 0:
			FIRLAT.at(o, str(t.c))
		elif o.envanter.get(t.c, 0) > 0:
			kullan(str(t.c))
		else:
			o.ipucu("%s kalmadı." % _ad(str(t.c)))
		return
	var k := _alet_idx(t)
	if k >= 0 and o.alet_i == k:   # eldeki alete yeniden dokununca yumruk
		o.alet_i = 0
		o.ipucu("Yumruk. Alete dönmek için yeniden dokun.")
	elif k >= 0:
		o.alet_i = k
	else:
		_secici_ac(i)


var qs_gordu := {}


func _slota_olur(c: String) -> bool:
	return FIRLAT.ATILAN.has(c) or (YEMEK.has(c) and float(YEMEK[c][3]) <= 0.0 and not c in ["pirinc", "makarna", "yumurta"])


func _slot_ayni(a, b) -> bool:
	if a == null or b == null or a.has("c") != b.has("c"):
		return false
	return str(a.c) == str(b.c) if a.has("c") else is_same(a, b)


## t'yi i. yuvaya koyar (başka yuvadaysa oradan alır); zaten oradaysa yuvayı boşaltır
func slota_koy(i: int, t: Dictionary) -> void:
	var vardi := _slot_ayni(qs[i], t)
	for j in 3:
		if _slot_ayni(qs[j], t):
			qs[j] = null
	_biten[i] = ""
	qs_gordu[("c:" + str(t.c)) if t.has("c") else ("t:" + str(t.id))] = true      # çıkarılınca kendiliğinden geri dönmesin
	if vardi:
		_msg("Hızlı slottan çıkarıldı.")
	else:
		qs[i] = t
		_msg("Slot %d'e atandı." % (i + 1))


## Çantada eşya seçiliyken: üç yuva, dokununca oraya atar, seçili olana dokununca çıkarır
func _slot_satir(v: Control, t: Dictionary) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var e := UI.etiket("Hızlı slot", 12, UI.KREM, 800)
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	e.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(e)
	for i in 3:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(46, 42)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_constant_override("icon_max_width", 28)
		b.add_theme_font_override("font", HUD.yazi_tipi(800))
		b.add_theme_font_size_override("font_size", 13)
		b.add_theme_color_override("font_color", Color("#d8cfae"))
		var q = qs[i]
		if q == null:
			b.text = str(i + 1)
		else:
			b.icon = ESYA.ikon(str(q.c if q.has("c") else q.id))
		var sb := _yuva("yuva_sec" if _slot_ayni(q, t) else "yuva")
		for n in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(n, sb)
		b.set_meta("yuva", i)
		b.pressed.connect(func() -> void:
			slota_koy(i, t)
			_ciz())
		h.add_child(b)
	v.add_child(h)


var _biten := ["", "", ""]      # tükenip yuvası boşalan: yeniden bulununca yuva hâlâ boşsa geri gelir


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


## Hızlı yuvadaki aletin dayanıklılık çubuğu (u < 0: yok)
func _slot_cubuk(b: Button, u: float) -> void:
	if not b.has_meta("cb"):
		var c := Control.new()
		c.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		c.offset_left = 5
		c.offset_right = -5
		c.offset_top = -9
		c.offset_bottom = -4
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.draw.connect(func() -> void:
			var v: float = b.get_meta("cu", -1.0)
			if v >= 0.0:
				c.draw_rect(Rect2(0, 0, c.size.x, 5), Color("#120a04"))
				c.draw_rect(Rect2(1, 1, maxf(2.0, (c.size.x - 2.0) * clampf(v, 0.0, 1.0)), 3), dayan_renk(clampf(v, 0.0, 1.0))))
		b.add_child(c)
		b.set_meta("cb", c)
	if absf(float(b.get_meta("cu", -2.0)) - u) > 0.004:
		b.set_meta("cu", u)
		(b.get_meta("cb") as Control).queue_redraw()


func _slot_guncelle(dt: float) -> void:
	_slot_otomatik()
	for i in 3:
		if _basili[i] and not _uzun[i]:
			_bas_t[i] += dt
			if _bas_t[i] >= 0.45:
				_uzun[i] = true
				_secici_ac(i)
		var b: Button = slot_d[i]
		if qs[i] != null and qs[i].has("c") and int(o.envanter.get(qs[i].c, 0)) <= 0:      # bitti: yuva boşa dursun
			_biten[i] = str(qs[i].c)
			qs[i] = null
		elif qs[i] != null:
			_biten[i] = ""
		elif _biten[i] != "" and int(o.envanter.get(_biten[i], 0)) > 0:
			var c := {"c": _biten[i]}
			if not qs.any(func(z): return _slot_ayni(z, c)):
				qs[i] = c
			_biten[i] = ""
		var t = qs[i]
		if t == null or t.has("c"):
			_slot_cubuk(b, -1.0)
		if t != null and not t.has("c") and _alet_idx(t) < 0:
			qs_gordu.erase("t:" + str(t.id))
			qs[i] = null
			t = null
		if t == null:
			b.icon = null
			b.text = str(i + 1)
			slot_l[i].text = ""
			b.add_theme_stylebox_override("normal", _yuva("yuva"))
			b.modulate = Color(1, 1, 1, 0.8)
			continue
		if t.has("c"):
			b.icon = ESYA.ikon(str(t.c))
			b.text = ""
			slot_l[i].text = str(o.envanter.get(t.c, 0))
			b.modulate = Color(1, 1, 1, 1.0 if o.envanter.get(t.c, 0) > 0 else 0.45)
		else:
			b.icon = ESYA.ikon(str(t.id))
			var d: Dictionary = ESYA.ALET[t.id]
			b.text = ""
			slot_l[i].text = ""
			_slot_cubuk(b, float(t.dur) / float(d.max) if d.max > 0 else -1.0)
			b.modulate = Color(1, 1, 1, 1)
			var sec_b: bool = o.aletler[o.alet_i] == t
			b.add_theme_stylebox_override("normal", _yuva("yuva_sec" if sec_b else "yuva"))
			continue
		b.add_theme_stylebox_override("normal", _yuva("yuva"))


func _secici_ac(i: int) -> void:
	if secici != null:
		secici.queue_free()
	secici = UI.panel(Color(0.1, 0.09, 0.07, 0.97))
	secici.add_theme_stylebox_override("panel", UI.levha())
	secici.grow_vertical = Control.GROW_DIRECTION_BEGIN
	secici.anchor_left = 1.0
	secici.anchor_right = 1.0
	secici.anchor_top = 1.0
	secici.anchor_bottom = 1.0
	secici.offset_left = -236
	secici.offset_right = -10
	secici.offset_top = -60
	secici.offset_bottom = -60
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
		if int(o.envanter.get(c, 0)) > 0:
			secenek.append({"c": c})
	for c in FIRLAT.ATILAN:
		if int(o.envanter.get(c, 0)) > 0:
			secenek.append({"c": c})
	for c in YEMEK:   # çantadaki doyurucu yemekler: yürürken yenebilir
		if not c in ["bandaj", "su"] and int(o.envanter.get(c, 0)) > 0 and float(YEMEK[c][3]) <= 0.0 and not c in ["pirinc", "makarna", "yumurta"]:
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
			if not _slot_ayni(qs[i], t):
				slota_koy(i, t)
			if not t.has("c"):
				o.alet_i = _alet_idx(t)
			secici.visible = false)
		g.add_child(b)
	if qs[i] != null:
		var bo := UI.dugme("Slotu boşalt", false, 36, 13)
		bo.pressed.connect(func() -> void:
			if qs[i] != null:
				slota_koy(i, qs[i])
			secici.visible = false)
		v.add_child(bo)
	elif secenek.is_empty():
		v.add_child(UI.etiket("Çantanda slota konacak bir şey yok.", 12, UI.KREM, 700))


func _genis_yaz(n: Node, d: int) -> void:
	if d > 6:
		return
	for c in n.get_children():
		if c is Control and (c as Control).get_combined_minimum_size().x > 300:
			print("GENIS ", d, " ", c.get_class(), " ", c.name, " ", (c as Control).get_combined_minimum_size())
		_genis_yaz(c, d + 1)
