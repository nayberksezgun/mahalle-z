extends CanvasLayer
## Yol sahnesi: bir bölgeye kamyonetle ilk gidişte. Ufukta o bölge görünür, karakter içinden konuşur; bu sırada bölge iner.
## Kendi 3B dünyasında çalışır, bitince "bitti" yayar. Ufuk modelleri: uretim-araclari/yol_sahne.py
signal bitti

const HUD := preload("res://kodlar/hud.gd")
## Karakterin iç sesi. Her satır bir önceki kayda / göreve bağlıdır (veri/rec.json).
const SOZ := {
	"korkuteli": ["Koca kasaba. Çıt çıkmıyor.", "Yolun ortasında ateş yanıyor. Demek biri nöbet tutuyor.", "Atlas buradan geçti. Gören biri kalmıştır."],
	"panematikos": ["Korkuteli arkamda kaldı. Yol gittikçe ıssızlaşıyor.", "Tepede eski bir sanatoryum var. Tek penceresi yanıyor.", "Işık yanıyorsa biri bekliyordur."],
	"fabrika": ["Kolu indir, kaldır. Raylar hâlâ sağlam, vagon değil ama gidiyor.", "Bacalar tütmüyor ama avluda ateş var.", "O bayrağı tanıyorum. Kara Bayrak benden önce gelmiş.", "Yüksek yerde telsiz çeker. Atlas’ı duyan biri varsa oradadır."],
	"degirmendere": ["Yol çökmüş, kamyonet geçmez. Ama dere zaten oraya akıyor.", "Üç kütük, biraz ip… Tutar mı bilmem.", "Bacası tütüyor. Orada biri un öğütüyor."],
	"sarikaya": ["Hasan Usta’nın traktörü. Saatte yirmi, ama her yere çıkıyor.", "Buralarda ot bile bitmez sanırdım. Koyun sesi geliyor.", "Rüzgâr dönüyor. Ufuk sarardı."],
	"belediye": ["Sanatoryumun ambulansı çalışıyormuş. Sireni sakın elleme.", "Şehir. Üç yıldır ışığı yanmıyor derlerdi.", "Şu kulenin tepesinde kırmızı bir ışık var."],
	"kurt_deresi": ["Bora’nın adamları köprüyü atmış, araba geçmiyor. Bekçinin bisikleti yeter.", "Vadi daraldı. Arkamda pati sesleri var.", "Tepede bir kule. Atlas oradan seslenmiş."],
	"sisli_koru": ["Bu siste farı bile yutar. Yürüyeceğim.", "Bir çan çalıyor. Kim çalar bu saatte?", "Ağaçların arasında ayak izi var. Taze."],
	"camlibel": ["Cezaevi otobüsü. Bu sefer kapısı açık.", "Yayla havası… Atlas’la çocukken gelirdik.", "Tepede altı fener asılı. Hepsi sönük."],
	"karanlik_koru": ["Ayşe Nine’nin haritası buraya kadar. Gerisi karanlık.", "Ağaçta bir şey parladı. Mercek.", "Beni izliyorlar. O zaman ben de sessiz yürürüm."],
	"yaban_tepe": ["Nafiz’in izi buradan geçiyor.", "Toprakta derin bir toynak var. Biri topal.", "Rüzgârı karşına al, derdi babam."],
	"sarnic": ["Su haritasında yol yok, yalnız bir çizgi var.", "Sütunlar… Bin yıllık. Hâlâ su taşıyor.", "Aşağıdan damla sesi geliyor."],
	"kurtbeli": ["Kurtbeli Gişeleri’nden geçmeden hapishaneye yol yok.", "Radyoda cızırtı… Sonra hiçbir şey.", "Yolda bu kadar boş araba… İnsanları nerede?"],
	"hapishane": ["Teleferik hâlâ çalışıyor. Sisin üstüne çıktım.", "“Geri dön” demişti. Lütfen demişti.", "Dönmüyorum, Atlas.", "Sen bu duvarlardan geçtiysen ben de geçerim."],
}
## İlk gidişte neye binilir (yoksa kamyonet): her bölgeye ayrı yol
## aracın döngüsü: varliklar/ses/arac_<ad>.wav (uretim-araclari/yol_sesleri.py); listede olmayan kamyonet motoru
const SES := {"motor": "moto", "traktor": "traktor", "drezin": "ray", "bisiklet": "bisiklet", "teleferik": "teleferik"}
const TASIT := {"degirmendere": "sal", "sarikaya": "traktor", "belediye": "ambulans", "fabrika": "drezin", "kurt_deresi": "bisiklet", "sisli_koru": "yaya", "hapishane": "teleferik",
	"camlibel": "otobus", "karanlik_koru": "yaya", "yaban_tepe": "yaya", "sarnic": "bisiklet"}
const TAS_HIZ := {"sal": 4.5, "traktor": 6.0, "ambulans": 15.0, "drezin": 8.0, "bisiklet": 5.5, "yaya": 1.55, "teleferik": 5.0, "otobus": 11.0, "kamyonet": 13.0}
## Kamyonet nasıl geldi: varınca duyurulur
const GETIREN := {"degirmendere": "Kamyoneti dere yolundan Ali’nin amcası getirdi.", "sarikaya": "Hasan Usta kamyoneti arkadan yolladı.", "panematikos": "Hasan Usta kamyoneti dağ yolundan dolaştırdı.", "belediye": "Yusuf kamyoneti şehrin girişine bıraktı.",
	"fabrika": "Bora’nın adamları kamyoneti kapıya çekti.", "kurt_deresi": "Köprü onarılınca kamyonet de geldi.", "sisli_koru": "Kamyonet yolun başında bekliyor.", "hapishane": "Remzi kamyoneti gişelerden dolaştırıp getirdi.", "camlibel": "Kemal kamyoneti yaylaya çıkardı."}
const SURE := 2.9      # bir satırın ekranda kaldığı süre
const HIZ := 13.0
var o: Node3D
var bolge := ""
var hazir := false     # bölge indi mi (arac.gd yazar)
var _t := 0.0
var _st := 0.0
var _si := -1
var _son := false
var _gec := false
var _nt := 0.0
var _dunya: Node3D
var _cam: Camera3D
var _kamyonet: Node3D
var tas := "kamyonet"
var _kisi: Node3D
var _tek: Array = []        # [tekerlek, yarıçap]
var _kol: Node3D
var _tg: Node
var _ufuk: Node3D
var _isik: MeshInstance3D
var _huzme: MeshInstance3D
var _tabela: Node3D
var _seritler: Array = []     # [MultiMesh, [[x, z0, boy, dönüş]], aralık]
var _perde: ColorRect
var _yazi: Label
var _yuzde: Label
var _ses: AudioStreamPlayer
var _g: Button


static func var_mi(ad: String) -> bool:
	return SOZ.has(ad)


func kur(oyun: Node3D, ad: String) -> void:
	o = oyun
	bolge = ad
	tas = TASIT.get(ad, "kamyonet")
	layer = 36
	process_mode = Node.PROCESS_MODE_ALWAYS
	o.add_child(self)
	o.get_viewport().disable_3d = true
	var kap := SubViewportContainer.new()
	kap.stretch = true
	kap.set_anchors_preset(Control.PRESET_FULL_RECT)
	kap.mouse_filter = Control.MOUSE_FILTER_STOP
	kap.gui_input.connect(func(e: InputEvent) -> void:   # dokununca sıradaki satır
		if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed and _st > 0.6:
			_st = SURE)
	add_child(kap)
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	kap.add_child(vp)
	_dunya = Node3D.new()
	vp.add_child(_dunya)
	_sahne(ad)
	var golge := TextureRect.new()   # yazının altındaki karartı
	var gt := GradientTexture2D.new()
	gt.gradient = Gradient.new()
	gt.gradient.set_color(0, Color(0.02, 0.02, 0.03, 0.0))
	gt.gradient.set_color(1, Color(0.02, 0.02, 0.03, 0.78))
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 4
	gt.height = 64
	golge.texture = gt
	golge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	golge.set_anchors_preset(Control.PRESET_FULL_RECT)
	golge.anchor_top = 0.68
	golge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(golge)
	_yazi = _etiket(18, 700)
	_yazi.anchor_top = 0.8
	_yazi.anchor_bottom = 0.94
	_yazi.modulate.a = 0.0
	_yuzde = _etiket(13, 700)
	_yuzde.anchor_top = 0.945
	_yuzde.anchor_bottom = 0.98
	_yuzde.add_theme_color_override("font_color", Color("#c9bfa6"))
	_perde = ColorRect.new()
	_perde.color = Color.BLACK
	_perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	_perde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_perde)
	_g = Button.new()
	_g.text = "GEÇ ›"
	_g.focus_mode = Control.FOCUS_NONE
	_g.anchor_left = 1.0
	_g.anchor_right = 1.0
	_g.offset_left = -96
	_g.offset_right = -16
	_g.offset_top = 20
	_g.offset_bottom = 60
	_g.add_theme_font_override("font", HUD.yazi_tipi(800))
	_g.add_theme_font_size_override("font_size", 13)
	for r in ["font_color", "font_hover_color", "font_pressed_color"]:
		_g.add_theme_color_override(r, Color("#2a1608"))
	for n in ["normal", "hover", "pressed", "focus"]:
		_g.add_theme_stylebox_override(n, HUD.tahta_etiket(n == "pressed"))
	_g.pressed.connect(func() -> void:
		_gec = true
		_g.visible = false)
	add_child(_g)
	create_tween().tween_property(_perde, "color:a", 0.0, 0.8)


func _etiket(punto: int, kalin: int) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", HUD.yazi_tipi(kalin))
	l.add_theme_font_size_override("font_size", punto)
	l.add_theme_color_override("font_color", Color("#f1e4c3"))
	l.add_theme_color_override("font_outline_color", Color(0.04, 0.03, 0.02, 0.9))
	l.add_theme_constant_override("outline_size", 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.anchor_right = 1.0
	l.offset_left = 26
	l.offset_right = -26
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


# ------------------------------------------------------------ dünya
func _mat(c := Color(1, 1, 1), sis := true, isikli := true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = c
	m.roughness = 1.0
	m.metallic_specular = 0.0
	m.disable_fog = not sis
	if not isikli:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func _duz(c: Color, isikli := true) -> StandardMaterial3D:
	var m := _mat(c, true, isikli)
	m.vertex_color_use_as_albedo = false
	return m


func _kutu(boy: Vector3, p: Vector3, m: Material, ata: Node3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = boy
	mi.mesh = bm
	mi.material_override = m
	mi.position = p
	ata.add_child(mi)
	return mi


func _renk(gun: Color, aksam: Color, gece: Color, dk: float) -> Color:
	return gun.lerp(gece, _nt).lerp(aksam, dk)


func _sahne(ad: String) -> void:
	# günün saati oyundakiyle aynı
	var t: float = o.tod
	_nt = (1.0 - t / 0.06) if t < 0.06 else (0.0 if t < 0.64 else ((t - 0.64) / 0.12 if t < 0.76 else 1.0))
	var dk := 0.0
	if t > 0.56 and t < 0.8:
		dk = sin((t - 0.56) / 0.24 * PI) * 0.8
	elif t < 0.12:
		dk = sin(t / 0.12 * PI) * 0.6
	var ust := _renk(Color("#6f8794"), Color("#4a4a68"), Color("#0c1220"), dk)
	var alt := _renk(Color("#c3c2ae"), Color("#d98a55"), Color("#2a3a56"), dk)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = ust
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = _renk(Color("#b9bdb8"), Color("#a08490"), Color("#4c5c86"), dk)
	e.ambient_light_energy = 0.8
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_light_color = alt.darkened(0.18)
	e.fog_depth_begin = 24.0
	e.fog_depth_end = 92.0
	e.fog_sky_affect = 0.0
	we.environment = e
	_dunya.add_child(we)
	var gunes := DirectionalLight3D.new()
	gunes.light_color = _renk(Color("#fff0d4"), Color("#ffb27a"), Color("#a2b8e6"), dk)
	gunes.light_energy = lerpf(1.25, 0.8, _nt)
	gunes.rotation = Vector3(-0.8, 0.75, 0)
	_dunya.add_child(gunes)
	_cam = Camera3D.new()
	_cam.fov = 44.0
	_cam.keep_aspect = Camera3D.KEEP_WIDTH
	_cam.far = 160.0
	_dunya.add_child(_cam)
	# gök: bantlı renk geçişi
	var im := Image.create(1, 14, false, Image.FORMAT_RGB8)
	for i in 14:
		im.set_pixel(0, i, alt.lerp(ust, pow(1.0 - i / 13.0, 0.75)))
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.disable_fog = true
	gm.albedo_texture = ImageTexture.create_from_image(im)
	gm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var gok := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(520, 74)
	gok.mesh = qm
	gok.material_override = gm
	gok.position = Vector3(0, 36, -128)
	_dunya.add_child(gok)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(ad)
	if _nt > 0.4:
		for i in 60:
			var ym := _duz(ust.lerp(Color(0.8, 0.86, 1.0), rng.randf_range(0.35, 1.0) * _nt), false)
			ym.disable_fog = true
			_kutu(Vector3.ONE * rng.randf_range(0.25, 0.55), Vector3(rng.randf_range(-46, 46), rng.randf_range(30, 110), -126), ym, _dunya)
	var ay := _duz(_renk(Color("#f4ecd0"), Color("#ffd9a0"), Color("#d9dcc8"), dk), false)
	ay.disable_fog = true
	for q in [[8.4, 5.6], [5.6, 8.4]]:
		_kutu(Vector3(q[0], q[1], 0.2), Vector3(-19, 62, -124.0 + q[0] * 0.02), ay, _dunya)
	# ufuk
	var s: Node = (load("res://varliklar/yol_sahne.glb") as PackedScene).instantiate()
	_ufuk = Node3D.new()
	_dunya.add_child(_ufuk)
	_tg = (load("res://varliklar/tasit.glb") as PackedScene).instantiate()
	var bul := func(n: String) -> Mesh: return ((s if s.has_node(n) else _tg).get_node(n) as MeshInstance3D).mesh
	var ub := MeshInstance3D.new()
	ub.mesh = bul.call("ufuk_" + ("hapishane" if ad == "kurtbeli" else ad))
	var um := _mat(Color(1, 1, 1).lerp(alt, 0.25), false)   # uzaktaki pus elle: sis kapalı
	um.emission_enabled = true
	um.emission = alt
	um.emission_energy_multiplier = lerpf(0.26, 0.2, _nt)
	ub.material_override = um
	_ufuk.add_child(ub)
	_isik = MeshInstance3D.new()
	_isik.mesh = bul.call("ufuk_%s_isik" % ("hapishane" if ad == "kurtbeli" else ad))
	_isik.material_override = _mat(Color(1, 1, 1), false, false)
	_ufuk.add_child(_isik)
	if ad == "hapishane":   # gezen projektör
		_huzme = MeshInstance3D.new()
		var st := SurfaceTool.new()   # uca doğru sönen ışık üçgeni
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for q in [[Vector3.ZERO, 1.0], [Vector3(-3.2, 40, 0), 0.0], [Vector3(3.2, 40, 0), 0.0]]:
			st.set_color(Color(1, 1, 1, q[1]))
			st.add_vertex(q[0])
		_huzme.mesh = st.commit()
		var hm := _mat(Color(1.0, 0.95, 0.75, 0.42 * _nt), false, false)
		hm.cull_mode = BaseMaterial3D.CULL_DISABLED
		hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		hm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_huzme.material_override = hm
		_ufuk.add_child(_huzme)
	# zemin ve yol
	_kutu(Vector3(520, 0.1, 150), Vector3(0, -0.12, -58), _duz(_renk(Color("#6d7550") if ad != "sarikaya" else Color("#a8864e"), Color("#6a6248"), Color("#3a4a38"), 0.0)), _dunya)
	match tas:
		"sal":      # dere
			_kutu(Vector3(13.5, 0.1, 150), Vector3(0, -0.09, -58), _duz(Color("#5b4a36")), _dunya)
			_kutu(Vector3(11.0, 0.1, 150), Vector3(0, -0.05, -58), _duz(_renk(Color("#3f7f8a"), Color("#6a6a78"), Color("#24405a"), dk)), _dunya)
			var db := BoxMesh.new()
			db.size = Vector3(1.5, 0.012, 0.12)
			_serit(db, _duz(_renk(Color("#8fc0c4"), Color("#d8a88a"), Color("#6a88a4"), dk), false), 46, 2.3, func(_i: int) -> Array: return [rng.randf_range(-5.0, 5.0), rng.randf_range(0.4, 1.3), 0.0])
		"drezin":      # ray
			_kutu(Vector3(4.4, 0.1, 150), Vector3(0, -0.05, -58), _duz(Color("#6a655c")), _dunya)
			var tr := BoxMesh.new()
			tr.size = Vector3(2.8, 0.08, 0.34)
			_serit(tr, _duz(Color("#4e3a28")), 76, 1.35, func(_i: int) -> Array: return [0.0, 1.0, 0.0])
			for x in [-0.95, 0.95]:
				_kutu(Vector3(0.09, 0.14, 150), Vector3(x, 0.08, -58), _duz(Color("#8a8f92")), _dunya)
		"yaya", "bisiklet":      # patika
			_kutu(Vector3(3.4, 0.1, 150), Vector3(0, -0.06, -58), _duz(_renk(Color("#8a7450"), Color("#8a6a50"), Color("#4a4a44"), 0.0)), _dunya)
			var pb := BoxMesh.new()
			pb.size = Vector3(0.7, 0.012, 0.9)
			_serit(pb, _duz(Color("#6f5c40")), 40, 2.4, func(_i: int) -> Array: return [rng.randf_range(-1.5, 1.5), rng.randf_range(0.4, 1.2), 0.0])
		"teleferik":
			pass
		_:
			_kutu(Vector3(8.4, 0.1, 150), Vector3(0, -0.08, -58), _duz(Color("#6f634c")), _dunya)
			_kutu(Vector3(6.6, 0.1, 150), Vector3(0, -0.05, -58), _duz(Color("#4b4a49")), _dunya)
			var kb := BoxMesh.new()
			kb.size = Vector3(0.2, 0.02, 1.8)
			_serit(kb, _duz(Color("#b9b08e")), 18, 6.0, func(i: int) -> Array: return [0.0, 1.0, 0.0])
			var yb := BoxMesh.new()   # asfalt yamaları, çatlaklar
			yb.size = Vector3(1.0, 0.012, 1.3)
			_serit(yb, _duz(Color("#3b3a3a")), 26, 4.1, func(i: int) -> Array: return [rng.randf_range(-3.0, 3.0), rng.randf_range(0.3, 1.2), float(rng.randi() % 2) * PI * 0.5])
	var om := _mat(Color(0.9, 0.95, 0.85))
	for i in 3:
		var ot: Mesh = Modeller._meshler_ham.get("ot_%d" % i)
		if ot != null:
			_serit(ot, om, 60, 1.75, func(_i: int) -> Array: return [(4.4 + absf(rng.randfn(0.0, 5.0))) * (1.0 if rng.randf() < 0.5 else -1.0), rng.randf_range(0.9, 1.7), rng.randf() * TAU])
	var sik: bool = ad in ["panematikos", "kurt_deresi", "sisli_koru", "karanlik_koru", "hapishane"]
	for i in 3 if ad != "sarikaya" else 0:
		var ag: Mesh = Modeller._meshler_ham.get("yeniAgac_%d" % i)
		if ag != null:
			_serit(ag, om, 24 if sik else 13, 4.4 if sik else 8.0, func(_i: int) -> Array: return [((9.0 if tas != "teleferik" else 1.0) + rng.randf() * 22.0) * (1.0 if rng.randf() < 0.5 else -1.0), rng.randf_range(0.8, 1.35), rng.randf() * TAU])
	for i in 2:
		var ka: Mesh = Modeller._meshler_ham.get("yeniKaya_%d" % i)
		if ka != null:
			_serit(ka, om, 8, 13.0, func(_i: int) -> Array: return [rng.randf_range(5.5, 11.0) * (1.0 if rng.randf() < 0.5 else -1.0), rng.randf_range(0.7, 1.2), rng.randf() * TAU])
	if not tas in ["sal", "yaya", "teleferik"]:
		_serit(bul.call("yolDirek"), om, 7, 16.0, func(i: int) -> Array: return [-5.6, 1.0, 0.0])
	if ad in ["korkuteli", "fabrika", "kurtbeli"]:   # yol kenarında bırakılmış arabalar
		var ar: Node = (load("res://varliklar/araclar.glb") as PackedScene).instantiate()
		for q in [["oto_sedan_hurda", 5.4, 58.0], ["oto_minibus_yanik", 5.8, 104.0]]:
			var am := (ar.get_node(q[0]) as MeshInstance3D).mesh
			var x0: float = q[1]
			_serit(am, _mat(), 1, 120.0, func(_i: int) -> Array: return [x0, 1.0, 1.25 + rng.randf() * 0.5], q[2])
		ar.free()
	# tabela
	_tabela = Node3D.new()
	_dunya.add_child(_tabela)
	var tb := MeshInstance3D.new()
	tb.mesh = bul.call("yolTabela")
	tb.material_override = _mat()
	_tabela.add_child(tb)
	var tl := Label3D.new()
	tl.text = ""      # okunur tabela yok
	tl.font = HUD.yazi_tipi(900)
	tl.font_size = 64
	tl.pixel_size = 0.0084 if tl.text.length() < 10 else 0.0072
	tl.outline_size = 0
	tl.modulate = Color("#e6e2d2") * lerpf(1.0, 0.75, _nt)
	tl.modulate.a = 1.0
	tl.position = Vector3(0, 2.64, 0.13)
	_tabela.add_child(tl)
	_tabela.scale = Vector3.ONE * 1.25
	s.free()
	if tas != "kamyonet":
		_tasit_kur(func(n: String) -> Mesh: return (_tg.get_node(n) as MeshInstance3D).mesh)
	else:
		_kamyonet = (load("res://varliklar/arac/kamyonet.glb") as PackedScene).instantiate()
		_dunya.add_child(_kamyonet)
		_kamyonet.rotation.y = PI * 0.5   # burnu ufka
		for c in _kamyonet.get_children():
			if c is MeshInstance3D:
				c.material_override = _mat(Color(1.05, 1.05, 1.05))
		_kamyonet.get_node("takoz").visible = false
		_kamyonet.get_node("kaput").rotation.z = 0.0
		for z in [-0.72, 0.72]:   # stop lambaları
			_kutu(Vector3(0.06, 0.16, 0.22), Vector3(-1.98, 0.82, z), _duz(Color("#ff3a22") if _nt > 0.3 else Color("#8f2c22"), false), _kamyonet)
		var gq := _kutu(Vector3(4.1, 0.02, 2.1), Vector3(0, 0.02, 0), _duz(Color(0, 0, 0, 0.35), false), _kamyonet)
		(gq.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		if _nt > 0.2:   # farlar
			var sp := SpotLight3D.new()
			sp.light_color = Color("#ffe2a4")
			sp.light_energy = 9.0 * _nt
			sp.spot_range = 34.0
			sp.spot_angle = 30.0
			sp.spot_attenuation = 0.7
			sp.position = Vector3(0, 1.5, -1.6)
			sp.rotation = Vector3(-0.09, 0, 0)
			_dunya.add_child(sp)
	var toz := CPUParticles3D.new()
	toz.amount = 14
	toz.lifetime = 0.9
	var tm := BoxMesh.new()
	tm.size = Vector3.ONE * 0.16
	toz.mesh = tm
	var tmm := _duz(Color(0.55, 0.49, 0.38, 0.45))
	tmm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	toz.material_override = tmm
	toz.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	toz.emission_box_extents = Vector3(0.8, 0.05, 0.1)
	toz.position = Vector3(0, 0.12, 1.7)
	toz.emitting = motorlu_mu()
	toz.direction = Vector3(0, 0.35, 1)
	toz.spread = 16.0
	toz.initial_velocity_min = 3.0
	toz.initial_velocity_max = 6.0
	toz.gravity = Vector3(0, 0.6, 0)
	toz.scale_amount_min = 0.5
	toz.scale_amount_max = 1.5
	_dunya.add_child(toz)
	_ses = AudioStreamPlayer.new()
	var w: AudioStreamWAV = load("res://varliklar/ses/arac_%s.wav" % SES.get(tas, "motor")).duplicate()
	var motorlu: bool = tas in ["kamyonet", "traktor", "ambulans", "otobus"] or SES.has(tas)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = int(w.get_length() * w.mix_rate)
	_ses.stream = w
	_ses.bus = "SFX"
	_ses.volume_db = -30.0
	_ses.pitch_scale = 1.25 if not SES.has(tas) else 1.0
	if not motorlu:
		_ses.pitch_scale = 0.5
	add_child(_ses)
	if motorlu:
		_ses.play()
	_kare(0.0)
	_tg.free()


func motorlu_mu() -> bool:
	return tas in ["kamyonet", "traktor", "ambulans", "otobus"] or SES.has(tas)


## Kamyonet dışındaki taşıtlar (varliklar/tasit.glb, önü -z) ve üstündeki kişi
func _tasit_kur(bul: Callable) -> void:
	_kamyonet = Node3D.new()
	_dunya.add_child(_kamyonet)
	if tas != "yaya":
		var g := MeshInstance3D.new()
		g.mesh = bul.call(tas)
		g.material_override = _mat(Color(1.05, 1.05, 1.05))
		_kamyonet.add_child(g)
	var TK := {"traktor": [["traktorArka", 0.8, 0.95, 0.8], ["traktorArka", 0.8, -0.95, 0.8], ["traktorOn", 0.4, 0.55, -1.4], ["traktorOn", 0.4, -0.55, -1.4]],
		"ambulans": [["ambulansTeker", 0.42, 0.95, -1.7], ["ambulansTeker", 0.42, -0.95, -1.7], ["ambulansTeker", 0.42, 0.95, 1.5], ["ambulansTeker", 0.42, -0.95, 1.5]],
		"otobus": [["otobusTeker", 0.5, 1.05, -2.4], ["otobusTeker", 0.5, -1.05, -2.4], ["otobusTeker", 0.5, 1.05, 2.2], ["otobusTeker", 0.5, -1.05, 2.2]],
		"bisiklet": [["bisikletTeker", 0.34, 0.0, -0.55], ["bisikletTeker", 0.34, 0.0, 0.55]],
		"drezin": [["drezinTeker", 0.35, 0.95, -0.9], ["drezinTeker", 0.35, -0.95, -0.9], ["drezinTeker", 0.35, 0.95, 0.9], ["drezinTeker", 0.35, -0.95, 0.9]]}
	for q in TK.get(tas, []):
		var t := MeshInstance3D.new()
		t.mesh = bul.call(q[0])
		t.material_override = _mat()
		t.position = Vector3(q[2], q[1], q[3])
		_kamyonet.add_child(t)
		_tek.append([t, q[1]])
	if tas == "drezin":
		_kol = MeshInstance3D.new()
		_kol.mesh = bul.call("drezinKol")
		_kol.material_override = _mat()
		_kol.position = Vector3(0, 1.4, 0)
		_kamyonet.add_child(_kol)
	if tas == "teleferik":      # halat ve direkler
		_kutu(Vector3(0.07, 0.07, 150), Vector3(0, 4.42, -58), _duz(Color("#2a2c2e")), _kamyonet)
		var dm := BoxMesh.new()
		dm.size = Vector3(0.5, 9.0, 0.5)
		_serit(dm, _duz(Color("#6a5f58")), 3, 44.0, func(_i: int) -> Array: return [2.2, 1.0, 0.0], 20.0)
	if tas in ["bisiklet", "yaya", "drezin", "sal", "traktor", "teleferik"]:
		_kisi = preload("res://kodlar/karakter.gd").new()
		_kamyonet.add_child(_kisi)
		_kisi.kur("f" if o.oyuncu.kadin else "m", Oturum.meslek_id(), false, true)
		_kisi.yaw = PI
		_kisi.position = {"bisiklet": Vector3(0, 0.02, 0.32), "yaya": Vector3.ZERO, "drezin": Vector3(0, 0.6, 0.95 + 0.35), "sal": Vector3(0.2, 0.4, 0.5), "traktor": Vector3(0, 1.02, 0.5), "teleferik": Vector3(0, 0.15, 0.2)}[tas]
		if tas == "bisiklet":
			_kisi.binek = "pedal"
		elif tas == "traktor":
			_kisi.binek = "motor"
		elif tas == "drezin":
			_kisi.binek = "kol"
		elif tas == "sal":
			_kisi.binek = "sirik"
			_kutu(Vector3(0.06, 3.0, 0.06), Vector3(0.62, 1.0, -0.1), _duz(Color("#8b6844")), _kamyonet).rotation = Vector3(0.35, 0, -0.1)
		for m in _kisi.find_children("*", "MeshInstance3D", true, false):      # gövde bu sahnenin ışığıyla boyanır
			for i in (m.mesh.get_surface_count() if m.mesh != null else 0):
				var sm = m.get_surface_override_material(i)
				if sm is ShaderMaterial and sm.get_shader_parameter("tex") != null:
					var pm := _mat()
					pm.albedo_texture = sm.get_shader_parameter("tex")
					pm.vertex_color_use_as_albedo = false
					m.set_surface_override_material(i, pm)
	var sp := SpotLight3D.new()
	if _nt > 0.2 and tas in ["traktor", "ambulans", "otobus", "bisiklet"]:
		sp.light_color = Color("#ffe2a4")
		sp.light_energy = 8.0 * _nt
		sp.spot_range = 32.0
		sp.spot_angle = 28.0
		sp.position = Vector3(0, 1.4, -2.0)
		sp.rotation = Vector3(-0.09, 0, 0)
		_dunya.add_child(sp)
	elif _nt > 0.2:      # fener ışığı
		var ol := OmniLight3D.new()
		ol.light_color = Color("#ffcf8a")
		ol.light_energy = 2.4 * _nt
		ol.omni_range = 11.0
		ol.position = Vector3(0.8, 1.9, -0.8)
		_kamyonet.add_child(ol)


## Yol boyunca akan nesneler; hepsi tek çizim
func _serit(mesh: Mesh, m: Material, adet: int, aralik: float, f: Callable, bas := 0.0) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = adet
	var yer: Array = []
	for i in adet:
		var a: Array = f.call(i)
		yer.append([a[0], bas + i * aralik, a[1], a[2]])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.custom_aabb = AABB(Vector3(-60, -2, -130), Vector3(120, 30, 150))
	_dunya.add_child(mi)
	_seritler.append([mm, yer, adet * aralik])


func _kare(dt: float) -> void:
	Oturum.kamera_oran(_cam, 44.0)
	var yol := _t * float(TAS_HIZ.get(tas, HIZ))
	for q in _seritler:
		for k in q[1].size():
			var y: Array = q[1][k]
			var z := 12.0 - fposmod(float(y[1]) - yol, q[2])
			q[0].set_instance_transform(k, Transform3D(Basis(Vector3.UP, y[3]).scaled(Vector3.ONE * float(y[2])), Vector3(y[0], 0, z)))
	_tabela.position = Vector3(5.2, 0, -58.0 + yol)
	_tabela.visible = _tabela.position.z < 10.0
	_ufuk.position = Vector3(sin(_t * 0.12) * 1.5, -0.1, -104.0 + minf(_t, 16.0) * 1.1)
	if tas == "kamyonet":
		var u := absf(sin(_t * 9.0)) * 0.018 + absf(sin(_t * 23.0)) * 0.01
		_kamyonet.position = Vector3(0.75 + sin(_t * 0.7) * 0.12, u, 0)
		_kamyonet.rotation = Vector3(sin(_t * 7.0) * 0.006, PI * 0.5 + sin(_t * 0.7 + 1.2) * 0.02, sin(_t * 5.0) * 0.005)
		for i in 4:
			_kamyonet.get_node("teker%d" % i).rotation.z = -yol / 0.375
		_cam.position = Vector3(-0.9 + sin(_t * 0.25) * 0.35, 4.1 + u * 0.6, 9.4 - minf(_t, 10.0) * 0.07)
		_cam.look_at(Vector3(0.2, 3.4, -12.0))
	else:
		_tasit_kare(yol)
	if _huzme != null:
		var a := sin(_t * 0.55) * 0.9
		_huzme.rotation.z = a
		_huzme.position = Vector3(-9, 14, 4)
	elif bolge == "korkuteli" or bolge == "fabrika":   # ateş titrer
		var p := 0.8 + 0.2 * sin(_t * 11.0) * sin(_t * 6.3)
		(_isik.material_override as StandardMaterial3D).albedo_color = Color(p, p, p)
	if not _son and motorlu_mu():
		_ses.volume_db = lerpf(_ses.volume_db, -11.0, minf(1.0, dt * 2.0))


func _tasit_kare(yol: float) -> void:
	var sal := sin(_t * 1.1)
	var y0 := 0.0
	var don := Vector3(0, sin(_t * 0.7 + 1.2) * 0.02, 0)
	var kam := Vector3(-0.9 + sin(_t * 0.25) * 0.35, 4.1, 9.4 - minf(_t, 10.0) * 0.07)
	var bak := Vector3(0.2, 3.4, -12.0)
	match tas:
		"sal":
			y0 = -0.02 + sal * 0.05
			don = Vector3(sin(_t * 1.4) * 0.02, sal * 0.06, sin(_t * 1.7) * 0.025)
		"teleferik":
			y0 = 5.2 + sin(_t * 0.6) * 0.12
			don = Vector3(sin(_t * 0.9) * 0.02, 0, sin(_t * 0.8) * 0.045)
			kam = Vector3(-3.6 + sin(_t * 0.2) * 0.4, 9.2, 10.6)
			bak = Vector3(0.6, 6.4, -12.0)
		"yaya", "bisiklet":
			kam = Vector3(-1.3 + sin(_t * 0.25) * 0.3, 3.0, 6.4)
			bak = Vector3(0.3, 2.6, -12.0)
			if tas == "bisiklet":
				don.z = sin(_t * 5.0) * 0.03
		"drezin":
			y0 = 0.14 + absf(sin(_t * 9.0)) * 0.012
			don = Vector3.ZERO
			kam = Vector3(-2.2 + sin(_t * 0.25) * 0.3, 3.7, 7.6)
		_:
			y0 = absf(sin(_t * 9.0)) * 0.018
			if tas == "otobus" or tas == "ambulans":
				kam += Vector3(-1.6, 0.5, 2.6)
	_kamyonet.position = Vector3(0.0 if tas == "drezin" else 0.35 + sin(_t * 0.7) * 0.12, y0, 0)
	_kamyonet.rotation = don
	for q in _tek:
		q[0].rotation.x = -yol / float(q[1])
	if _kisi != null:
		match tas:
			"yaya":
				_kisi.walk = yol * 3.4
				_kisi.move = 0.62
			"bisiklet":
				_kisi.walk = yol * 1.3
			"drezin":
				_kisi.walk = _t * 4.4
				_kol.rotation.x = -sin(_t * 4.4) * 0.30
			"sal":
				_kisi.walk = _t * 1.5
		_kisi.poz()
		if tas == "bisiklet" or tas == "traktor":
			_kisi.position.y = 0.02 if tas == "bisiklet" else 1.02
	_cam.position = kam + Vector3(0, y0 * (0.0 if tas == "teleferik" else 0.6), 0)
	_cam.look_at(bak)


func _process(dt: float) -> void:
	_t += dt
	_kare(minf(dt, 0.1))
	if _son:
		return
	var S: Array = SOZ[bolge]
	if _t > 1.0 and _si < S.size() and not _gec:
		_st += dt
		if _si < 0 or _st >= SURE:
			_si += 1
			_st = 0.0
			if _si < S.size():
				_yazi.text = S[_si]
		_yazi.modulate.a = clampf(minf(_st / 0.3, (SURE - _st) / 0.3), 0.0, 1.0) if _si < S.size() else 0.0
	var tamam: bool = _gec or _si >= S.size()
	if tamam:
		_yazi.modulate.a = move_toward(_yazi.modulate.a, 0.0, dt * 4.0)
		if not hazir and Oturum.indirme != null and Oturum.indirme.get_body_size() > 0:
			_yuzde.text = "%s yolunda… %%%d" % [o.arac_yon.ad(bolge), int(Oturum.indirme.get_downloaded_bytes() * 100.0 / Oturum.indirme.get_body_size())]
		elif not hazir:
			_yuzde.text = "%s yolunda…" % o.arac_yon.ad(bolge)
		if hazir:
			_kapat()


func _kapat() -> void:
	_son = true
	_g.visible = false
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_perde, "color:a", 1.0, 0.6)
	tw.tween_property(_ses, "volume_db", -45.0, 0.6)
	tw.chain().tween_callback(func() -> void:
		o.get_viewport().disable_3d = false
		bitti.emit())
