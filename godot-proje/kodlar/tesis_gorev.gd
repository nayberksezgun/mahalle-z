extends Node
## Ana Merkez görevleri. _bayrak.tes: 0 çelik kapının şifresi · 1 çalışan kıyafeti · 2 danışmadan kart · 3 izleme odası · 4 komutanın makamı
## · 5 arşiv · 6 jeneratör · 7 7. Koğuş · 8 Atlas · 9 yedek güç · 10 deniz içeri, asansöre · 11 asansör çalışıyor · 12 bitti
const UI := preload("res://kodlar/ui.gd")
const HUD := preload("res://kodlar/hud.gd")
const CEMIL := Vector2(106.0, 32.0)
const SIFRE := "4719"
const KOR := "TÜMGENERAL KORUR"
const TASFIYE := 60.0
const DAYAN := 22.0
const YUZ := {"TÜMGENERAL KORUR": "npc_korur_e", "YAVER": "npc_ilhan_e", "DANIŞMA": "npc_handan_k", "SEKRETER": "npc_handan_k", "TEKNİSYEN": "insaat_k", "GÜVENLİK": "npc_bekci_e"}
const KADIN := ["npc_sevgi_k", "npc_handan_k"]
## odalara göre çalışanların günlük lafları
const LAF := {
	"salon": ["Kartını yakana tak. Bekçiler bugün asabi.", "Yukarısı mı? Yukarıya çıkan yok ki.", "Vardiya değişimi altıda."],
	"yemek": ["Bugün yine kuru fasulye.", "Adadan taze balık gelirdi eskiden. Üç yıldır gelmiyor.", "Eve ne dediğimi sorma. Tapuda çalışıyorum sanıyorlar."],
	"cay": ["Çay tazedir. Komutanınkine dokunma.", "Üçüncü bardak bu. Gece vardiyasındayım.", "Koğuşların önünden geçerken sayı say. Ses duyulmuyor o zaman."],
	"izleme": ["Beş numara yine karlı. Kuş yuva yapmış olmalı.", "Ben yalnız izliyorum. Kararı başkası veriyor.", "Üç yıldır aynı kampa bakıyorum. Adlarını ezberledim."],
	"yatak": ["Işığı kapatma, uyuyamıyorum."],
	"lab": ["Numuneye dokunma.", "Dördüncü grup uyanmadı. Rapora ‘beklenen’ yazdık.", "Maskeni tak."],
	"arsiv": ["Dosyayı aldığın rafa koy.", "Kırmızı etiketlilerin sahibi artık yok."],
	"kor": ["Sola bakma. Alışırsın.", "Kapılar elektrikle kilitli. Rahat ol."],
	"kuzey": ["Yedinci koğuşa yalnız komutanın kartı girer."],
	"pompa": ["Yedi vana var, altısı bizde. Yedincisi dipte, kimse inip bakmaz."],
	"asansor": ["Yük iner, yük çıkar. İçinde ne var, sormam."],
}

var o: Node3D
var w: Node3D            # tesis.gd
var suphe := 0.0
var _cem: Node3D
var _hazir := false
var _bar: Control
var _perde: ColorRect
var _su_t := 0.0
var _gen := 0.0
var _bek := 0.0
var _siren := 0.0
var _kisi_ix := {}
var _yakin := {}
var _uyari := 0.0
var _yanlis := 0
var atlas: Dictionary = {}


func b() -> int:
	return int(o._bayrak.get("tes", 0))


func bv(k: String) -> bool:
	return o._bayrak.has("tes_" + k)


func kur(oyun: Node3D) -> void:
	o = oyun
	w = o.tesis_yon
	_arayuz()
	_ix("not", 78.8, 118.4, 1.5, func() -> String: return "NOT" if b() == 0 else "", func() -> void:
		Ses.cal("paper", 0.8)
		_konus([["ATLAS’IN NOTU", "“Şifre benim numaram değil, seninki. Dosyanı doldururken görmüştün. Ben önden iniyorum, kardeşim.”"]]))
	_ix("tus", 82.6, 117.2, 1.9, func() -> String: return "ŞİFRE GİR" if b() == 0 else "", _tus_takimi)
	_ix("dolap", 74.6, 112.2, 1.9, func() -> String: return "KIYAFETİ GİY" if b() == 1 else "", _giyin)
	_ix("sifre", 87.0, 111.4, 2.0, func() -> String: return "TELSİZ ŞİFRESİNİ VER" if b() in [2, 3, 4, 5, 6] and int(o.envanter.get("telsizSifre", 0)) > 0 else "", _sifre)
	_ix("cemil", CEMIL.x, CEMIL.y + 0.8, 1.9, func() -> String: return "ER CEMİL" if _cem != null and _cem.visible and not bv("cemil") else "", _cemil)
	if int(o._bayrak.get("brnAsker", 0)) == 1:
		_cem = load("res://kodlar/karakter.gd").new()
		o.add_child(_cem)
		_cem.kur("m", "siv")
		_cem._yeni_yol_tak("res://varliklar/karakterler/asker_e.glb")
		_cem.position = Vector3(CEMIL.x, 0, CEMIL.y)
		_cem.poz()
	_ix("danisma", 81.6, 92.8, 1.9, func() -> String: return "DANIŞMA" if b() == 2 else "", _danisma)
	_ix("sekreter", 96.8, 108.0, 2.0, func() -> String: return "SEKRETER" if b() == 4 and not bv("cayV") else "", _sekreter)
	_ix("cay", 62.6, 106.4, 1.8, func() -> String: return "ÇAY AL" if b() == 4 and bv("cayI") and not bv("cay") else "", func() -> void:
		o._bayrak["tes_cay"] = 1
		Ses.cal("icme", 0.7)
		o.ipucu("Komutanın çayı elinde. Koşma, dökülür."))
	_ix("masa", 115.0, 110.6, 1.9, func() -> String: return "MASAYA BAK" if b() == 4 and bv("cayV") else "", _masa)
	_ix("arsivK", 112.5, 35.2, 1.9, func() -> String: return "KARTI OKUT" if b() == 5 and not bv("arsiv") else "", func() -> void:
		o._bayrak["tes_arsiv"] = 1
		w.kapi_ac("arsiv")
		Ses.cal("kilitAc", 0.9))
	for i in 3:
		_ix("raf%d" % i, [105.7, 120.5, 109.0][i], [47.4, 54.6, 61.8][i], 1.7, func() -> String: return "DOSYALAR" if b() == 5 and bv("arsiv") and not bv("raf%d" % i) else "", _raf.bind(i))
	_ix("tekn", 108.6, 75.6, 1.9, func() -> String: return "TEKNİSYEN" if b() == 6 and not bv("tekn") else "", _teknisyen)
	_ix("salter", 114.6, 71.2, 1.8, func() -> String: return "ŞALTERİ İNDİR" if b() == 6 and bv("tekn") else ("ŞALTER" if b() == 6 else ""), _salter)
	_ix("k7", 46.5, 31.0, 1.9, func() -> String: return "7. KOĞUŞ" if b() == 7 else "", _kogus7)
	_ix("vana", 123.2, 87.0, 1.8, func() -> String: return "7. VANAYI KAPAT" if b() == 7 and bv("vanaI") and not o._bayrak.has("vana7") else "", _vana)
	_ix("yedek", 80.0, 10.4, 2.4, func() -> String: return "YEDEK GÜCÜ VER" if b() == 9 else "", _yedek)
	_ix("asansor", 116.6, 17.6, 2.6, func() -> String: return "ASANSÖRÜ ÇALIŞTIR" if b() == 10 else "", _asansor)
	_ix("cik", 64.6, 142.0, 1.9, func() -> String: return "YUKARI ÇIK" if b() < 10 else "", func() -> void:
		o._bolgeye_git("burgaz", 128.4, 93.4, 0.0, 1.0, false))
	_kisi_ix = _ix("kisi", -99, -99, 1.6, func() -> String: return "KONUŞ", _kisi_konus)


func _ix(k: String, x: float, z: float, r: float, lab: Callable, fn: Callable) -> Dictionary:
	var q := {"id": "tes_" + k, "x": x, "z": z, "r": 0.0, "r0": r, "lab": lab, "fn": fn}
	o.ix_liste.append(q)
	return q


func _konus(l: Array, son := Callable()) -> void:
	o.get_tree().paused = true
	o.npc_yon.dlg.dizi(l, func() -> void:
		o.get_tree().paused = false
		if son.is_valid():
			son.call())


func _sor(ad: String, t: String, sec: Array) -> void:
	o.get_tree().paused = true
	var l: Array = []
	for s in sec:
		l.append([s[0], func() -> void:
			o.get_tree().paused = false
			s[1].call()])
	o.npc_yon.dlg.soyle(ad, t, l, Callable())


func _ilerle(n: int, baslik := "", alt := "", xp := 120) -> void:
	o._bayrak["tes"] = n
	o.xp_ekle(xp)
	if baslik != "":
		o.hud.duyur(baslik, alt, 3.4)
	Ses.cal("gorevYeni", 0.8)
	o.kaydet()


func gorev() -> Dictionary:
	match b():
		0: return {"t": "Çelik kapı", "h": "Sarnıcın ucunda bir kapı var, dört haneli bir şifre istiyor.", "p": [82.2, 118.0]}
		1: return {"t": "Göze batma", "h": "İçeride insanlar çalışıyor. Soyunma dolabından birinin kıyafetini al.", "p": [74.6, 111.6]}
		2: return {"t": "Danışma", "h": "Kartın yok. Danışmaya git, yürüyerek.", "p": [81.6, 93.2]}
		3: return {"t": "Herkes nereye bakıyor?", "h": "Çay ocağının arkasındaki odadan sesler geliyor.", "p": [50.0, 111.0] if o.px < 57.0 else ([60.0, 110.5] if o.pz > 103.0 and o.px < 70.0 else [66.5, 101.0])}
		4:
			if not bv("cayI"): return {"t": "Komutanın makamı", "h": "Korur izleme odasında. Odası boş, ama önünde sekreteri oturuyor.", "p": [96.8, 108.4]}
			if not bv("cay"): return {"t": "Komutanın çayı", "h": "Çay ocağından çay al.", "p": [62.6, 107.0]}
			if not bv("cayV"): return {"t": "Komutanın çayı", "h": "Çayı sekretere götür. Koşma.", "p": [96.8, 108.4]}
			return {"t": "Komutanın makamı", "h": "Oda boş. Masasına bak.", "p": [115.0, 111.0]}
		5:
			if not bv("arsiv"): return {"t": "Arşiv", "h": "Korur’un kartı elinde. Arşiv kuzey koridorunun doğusunda.", "p": [112.5, 34.6]}
			var i := 0
			while i < 2 and bv("raf%d" % i): i += 1
			return {"t": "Atlas’ın dosyası (%d/3)" % _rafn(), "h": "Raflarda onun adını ara.", "p": [[105.7, 120.5, 109.0][i], [47.4, 54.6, 61.8][i]]}
		6: return {"t": "Kilidi kes", "h": "7. Koğuş’un kilidi elektrikli. Jeneratör dairesindeki şalteri indir." if bv("tekn") else "7. Koğuş’un kilidi elektrikli. Jeneratörün başında bir teknisyen var.", "p": [114.6, 72.0] if bv("tekn") else [108.0, 76.4]}
		7:
			if bv("vanaI") and not o._bayrak.has("vana7"): return {"t": "Yedinci vana", "h": "Kapının ardı basınçlı. Vana dairesinde 7 numarayı kapat.", "p": [123.2, 87.6]}
			return {"t": "7. Koğuş", "h": "Elektrik kesildi, bütün koğuşlar açıldı. Atlas’a ulaş.", "p": [46.5, 31.4]}
		8: return {"t": "Atlas", "h": "Kardeşin burada.", "p": [48.0, 20.0]}
		9: return {"t": "Yedek güç", "h": "Asansör ölü. Kontrol odasından yedek gücü ver.", "p": [80.0, 11.0]}
		10: return {"t": "Deniz içeri giriyor", "h": "Yük asansörüne koş! %d saniye." % ceili(maxf(0.0, TASFIYE - _su_t)), "p": [115.0, 17.0]}
		11: return {"t": "Dayan", "h": "Asansör iniyor. %d saniye." % ceili(_bek), "p": [114.0, 18.0]}
	return {"t": "Ana Merkez", "h": "Sular altında."}


# ---------------- 0: şifre ----------------
func _tus_takimi() -> void:
	o.get_tree().paused = true
	var cl := CanvasLayer.new()
	cl.layer = 41
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(cl)
	var z := ColorRect.new()
	z.color = Color(0, 0, 0, 0.55)
	z.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(z)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	z.add_child(cc)
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#3a4448")
	sb.border_color = Color("#1a2024")
	sb.set_border_width_all(5)
	sb.set_content_margin_all(18)
	pc.add_theme_stylebox_override("panel", sb)
	cc.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	pc.add_child(v)
	var ek := UI.etiket("– – – –", 30, Color("#7af0a0"), 900)
	ek.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var es := StyleBoxFlat.new()
	es.bg_color = Color("#0e1614")
	es.set_content_margin_all(8)
	ek.add_theme_stylebox_override("normal", es)
	v.add_child(ek)
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	var gir := [""]
	var kapat := func() -> void:
		cl.queue_free()
		o.get_tree().paused = false
	var yaz := func() -> void:
		var t := ""
		for i in 4:
			t += (gir[0][i] if i < gir[0].length() else "–") + (" " if i < 3 else "")
		ek.text = t
	for r in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "SİL", "0", "ÇIK"]:
		var d := Button.new()
		d.text = r
		d.name = "t" + r
		d.focus_mode = Control.FOCUS_NONE
		d.custom_minimum_size = Vector2(68, 56)
		d.add_theme_font_override("font", HUD.yazi_tipi(800))
		d.add_theme_font_size_override("font_size", 22 if r.length() == 1 else 15)
		for n in ["normal", "hover", "pressed"]:
			var s2 := StyleBoxFlat.new()
			s2.bg_color = Color("#aeb6b4") if n != "pressed" else Color("#8a9290")
			s2.border_color = Color("#5d6668")
			s2.border_width_bottom = 5 if n != "pressed" else 1
			s2.border_width_right = 2
			d.add_theme_stylebox_override(n, s2)
		for n in ["font_color", "font_hover_color", "font_pressed_color"]:
			d.add_theme_color_override(n, Color("#1f2629"))
		d.pressed.connect(func() -> void:
			Ses.cal("tik", 0.9)
			if r == "ÇIK":
				kapat.call()
				return
			gir[0] = gir[0].left(-1) if r == "SİL" else gir[0] + r
			yaz.call()
			if gir[0].length() < 4:
				return
			if gir[0] == SIFRE:
				kapat.call()
				w.kapi_ac("celik")
				Ses.cal("kilitAc", 1.0)
				o.sarsinti = 0.06
				_konus([["SEN", "Kendi numaram açtı. Demek beni hep bekliyorlardı."], ["SEN", "İçerisi aydınlık. Sesler var… İnsan sesleri."]], func() -> void: _ilerle(1, "Kapı açıldı", "Göze batmadan ilerle.", 200))
			else:
				_yanlis += 1
				gir[0] = ""
				Ses.cal("kilitli", 0.9)
				ek.text = "YANLIŞ"
				if _yanlis >= 3:
					kapat.call()
					o.ipucu("Personel dosyamın köşesinde bir numara vardı: HR-4719."))
		g.add_child(d)
	_tus = pc


var _tus: PanelContainer


# ---------------- 1: kılık ----------------
func _giyin() -> void:
	o.kilit = true
	await _karart(1.0, 0.35)
	Ses.cal("dikis", 0.8)
	_kilik()
	await _karart(0.0, 0.5)
	o.kilit = false
	_konus([["SEN", "Üstünde kart var ama resmi silinmiş. Yenisini danışmadan alırım."], ["SEN", "Yürü. Koşan memur olmaz."]], func() -> void: _ilerle(2, "Yeni görev", "Danışma"))


func _kilik() -> void:
	var y: Node3D = o.oyuncu
	var k: Node3D = load("res://kodlar/karakter.gd").new()
	o.add_child(k)
	k.kur(Oturum.cins, "siv")
	k._yeni_yol_tak("res://varliklar/karakterler/%s.glb" % ("npc_sevgi_k" if Oturum.cins == "f" else "npc_tuncay_e"))
	k.giyim_kapali = true
	k.yaw = y.yaw
	k.position = y.position
	o.oyuncu = k
	y.queue_free()


func kilikli() -> bool:
	return b() >= 2


# ---------------- 2: danışma ----------------
func _danisma() -> void:
	_konus([["DANIŞMA", "Kartınız çalışmıyor beyefendi." if Oturum.cins != "f" else "Kartınız çalışmıyor hanımefendi."], ["DANIŞMA", "Sicil numaranızı alayım."]], func() -> void:
		var yanlis := func() -> void:
			suphe = minf(80.0, suphe + 30.0)
			_konus([["DANIŞMA", "Öyle biri yok. Bir daha düşünün."]])
		_sor("DANIŞMA", "Numara?", [["HR-4791", yanlis], ["HR-4719", func() -> void:
			_konus([["DANIŞMA", "4719… Kaydınız bu bahar silinmiş. Ama kapılar sizi tanıyor, tuhaf."], ["DANIŞMA", "Geçici kart veriyorum. Komutan izleme odasında, sessiz olun."]], func() -> void: _ilerle(3, "Geçici kart alındı", "İzleme odasını bul."))], ["HR-7419", yanlis]]))


# ---------------- 3: izleme odası ----------------
func _izleme() -> void:
	o.kilit = true
	o.kam_hedef = Vector2(43.0, 110.6)
	await _bekle(1.7)
	var cl := CanvasLayer.new()
	cl.layer = 29
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(cl)
	var z := ColorRect.new()
	z.color = Color(0.02, 0.03, 0.03)
	z.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(z)
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.anchor_right = 1.0
	tr.anchor_top = 0.12
	tr.anchor_bottom = 0.46
	z.add_child(tr)
	var kam := func(i: int) -> void:
		Ses.cal("cizir", 0.6)
		var a := AtlasTexture.new()
		a.atlas = load("res://varliklar/tesis_kamera.png")
		a.region = Rect2(i % 6 * 256, i / 6 * 144, 256, 144)
		tr.texture = a
	kam.call(0)
	_konus([[KOR, "Bir numarayı büyüt."], ["YAVER", "Sessiz Vadi kampı, komutanım. Köprüyü de onarmışlar."], [KOR, "Bırakın onarsınlar. Umudu olan daha uzun dayanıyor."]], func() -> void:
		kam.call(2)
		_konus([["YAVER", "Korkuteli’nde ışıklar yanmış. Elektriği biz vermedik."], [KOR, "Not edin. Kırk gün sonra zaten hepsini kapatıyoruz."]], func() -> void:
			Ses.cal("cizir", 0.8)
			tr.texture = await _sifir_kamera()
			_konus([["YAVER", "Komutanım, sıfır numarada biri var. Kıyafeti bizden."], [KOR, "Yeni memurdur. Kartına bakın."]], func() -> void:
				cl.queue_free()
				o.kam_hedef = Vector2.INF
				o.kilit = false
				_konus([["SEN", "Kampı, Azra’yı, Cansel’i… En başından beri izlemişler."], ["SEN", "Atlas’ın yeri onun odasında yazılıdır. Kendisi buradayken oda boş."]], func() -> void: _ilerle(4, "Yeni görev", "Komutanın makamı", 260)))))


## 00 numaralı kamera: oyuncunun o andaki kendi görüntüsü
func _sifir_kamera() -> Texture2D:
	var sv := SubViewport.new()
	sv.size = Vector2i(256, 144)
	sv.world_3d = o.get_world_3d()
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(sv)
	var k := Camera3D.new()
	k.fov = 46.0
	sv.add_child(k)
	k.look_at_from_position(Vector3(o.px + 2.6, 4.2, o.pz - 5.2), Vector3(o.px, 0.8, o.pz))
	k.current = true
	for i in 3:
		await RenderingServer.frame_post_draw if DisplayServer.get_name() != "headless" else await get_tree().process_frame
	var im := sv.get_texture().get_image() if DisplayServer.get_name() != "headless" else Image.create(256, 144, false, Image.FORMAT_RGB8)
	sv.queue_free()
	if im.is_empty():
		im = Image.create(256, 144, false, Image.FORMAT_RGB8)
	im.convert(Image.FORMAT_RGB8)
	for y in range(0, 144, 3):
		for x in 256:
			im.set_pixel(x, y, im.get_pixel(x, y).darkened(0.2))
	return ImageTexture.create_from_image(im)


# ---------------- 4: makam ----------------
func _sekreter() -> void:
	if not bv("cayI"):
		_konus([["SEKRETER", "Komutan yerinde yok. Odaya kimseyi alamam."], ["SEKRETER", "Çayını da götüren olmadı, birazdan bana bağırır."], ["SEN", "Ben getiririm."]], func() -> void:
			o._bayrak["tes_cayI"] = 1
			o.kaydet())
		return
	if not bv("cay"):
		_konus([["SEKRETER", "Çay ocağı salonun öbür yanında. Açık olsun, şekersiz."]])
		return
	_konus([["SEKRETER", "Hay yaşa. Ben götürürüm, senin elinden almaz."], ["SEKRETER", "Kapıya göz kulak ol, olur mu?"]], func() -> void:
		o._bayrak["tes_cayV"] = 1
		o.xp_ekle(120)
		var s: Dictionary = w.kisi("sekreter")
		if not s.is_empty():
			_git_kisi(s, [Vector2(93.5, 107.0), Vector2(93.5, 99.0), Vector2(84.0, 95.0)])
		w.kapi_ac("makam")
		o.kaydet())


## Bir çalışanı sırayla noktalara yürüt, sonra ortadan kaldır
func _git_kisi(q: Dictionary, yol: Array) -> void:
	q.ot = 0
	q.k.sandalye = false
	q["serbest"] = 1
	q["hiz"] = 2.1
	q["gidiyor"] = 1
	for p in yol:
		q.hx = p.x
		q.hz = p.y
		var t := 0.0
		while is_instance_valid(q.k) and Vector2(q.x - p.x, q.z - p.y).length() > 0.3 and t < 9.0:
			q.x0 = q.x
			q.z0 = q.z
			if not q.k.visible:   # uzaktakiler yürütülmez: hemen varsın
				q.x = p.x
				q.z = p.y
			t += get_process_delta_time()
			await get_tree().process_frame
	if is_instance_valid(q.k):
		q.k.queue_free()
		w.insanlar.erase(q)


func _masa() -> void:
	Ses.cal("paper", 0.9)
	_konus([["TASFİYE NOTU", "“Alarm hâlinde deniz içeri alınır. Koğuşlar boşaltılmaz. — Tümg. H. Korur”"], ["NAKİL NOTU", "“Atlas konuşmuyor. 7. Koğuş’ta tutulacak. Dosyası arşivde kalsın.”"], ["SEN", "Yaşıyor. Çekmecede de arşivin kartı var."]], func() -> void: _ilerle(5, "Arşiv kartı alındı", "Atlas’ın dosyasını bul.", 220))


# ---------------- 5: arşiv ----------------
func _rafn() -> int:
	return range(3).filter(func(i): return bv("raf%d" % i)).size()


func _raf(i: int) -> void:
	Ses.cal("paper", 0.8)
	o._bayrak["tes_raf%d" % i] = 1
	var n := _rafn()
	o.xp_ekle(80)
	var l: Array = [[["SEVK KAYDI", "“Hapishaneden 212 kişi. Gerekçe: hastane kontrolü. Dönüş: —”"]],
		[["BÖLGE NOTU", "“Sessiz Vadi, Korkuteli, Panematikos… Sızıntı kaza değildir. Rüzgâr yönü seçilmiştir.”"]],
		[["VANA NOTU", "“Yedinci koğuşun suyu ayrı hattadır. Dipteki vana kapanırsa koğuş kuru kalır. Kimseye söylenmesin.”"]]][n - 1]
	_konus(l, func() -> void:
		if n < 3:
			o.kaydet()
			return
		_konus([["ATLAS’IN DOSYASI", "“Durum: 7. Koğuş, sağ. Kilit: elektrikli, yedeği yok.”"], ["SEN", "Hepsini alıyorum. Kilit elektrikliyse, elektriği keserim."]], func() -> void: _ilerle(6, "Belgeler sende", "Jeneratör dairesine git.", 260)))


# ---------------- 6: jeneratör ----------------
func _teknisyen() -> void:
	_konus([["TEKNİSYEN", "Buraya yalnız teknik girer."]], func() -> void:
		_sor("TEKNİSYEN", "Ne istiyorsun?", [["Yemekhanede seni soruyorlar", func() -> void:
			_konus([["TEKNİSYEN", "Yine mi buzdolabı? Şaltere dokunma, koğuşların kilidi de ona bağlı."]], func() -> void:
				o._bayrak["tes_tekn"] = 1
				var s: Dictionary = w.kisi("teknisyen")
				if not s.is_empty():
					_git_kisi(s, [Vector2(112.5, 80.0), Vector2(112.5, 90.0), Vector2(104.0, 93.5)])
				o.kaydet())], ["Şalteri kontrole geldim", func() -> void:
			suphe = minf(85.0, suphe + 35.0)
			_konus([["TEKNİSYEN", "Kontrol mü? Kim gönderdi seni?"], ["SEN", "Yanlış kapı. Özür dilerim."]])]]))


func _salter() -> void:
	if not bv("tekn"):
		o.ipucu("Teknisyen bakıyor. Önce onu buradan uzaklaştır.")
		return
	_sor("SEN", "Bu şalter inerse bütün koğuşlar açılır. Hepsi.", [["İndir", _kesinti], ["Daha değil", func() -> void: pass]])


func _kesinti() -> void:
	o.kilit = true
	Ses.cal("bmetal", 1.0)
	o.sarsinti = 0.08
	await _karart(1.0, 0.08)
	w.karanlik = true
	w.calisanlari_gonder()
	for k in ["k1", "k2", "k3", "k4", "k5", "k6", "kontrol", "asansor"]:
		w.kapi_ac(k, true)
	suphe = 0.0
	_uyandir()
	await _bekle(1.3)
	Ses.cal("alarmZ", 1.0)
	await _karart(0.0, 0.7)
	o.kilit = false
	_konus([["HOPARLÖR", "“Personel üst kata. Koğuş kilitleri açıldı. Tekrar ediyorum: personel üst kata.”"], ["SEN", "Atlas. Kuzeybatıda, yedi numara."]], func() -> void: _ilerle(7, "Elektrik kesildi", "Koğuşlar açıldı. 7. Koğuş’a ulaş.", 200))


func _denekler(uyur: bool) -> void:
	for k in ["k1", "k2", "k3", "k4", "k5", "k6"]:
		var q: Array = o.veri.oda[k]
		for i in (3 if k in ["k1", "k2"] else 4):
			for d in 30:
				var x := randf_range(q[0] + 1.0, q[2] - 1.0)
				var z := randf_range(q[1] + 1.0, q[3] - 1.0)
				if o.bos_mu(x, z, 0.4):
					var zz: Dictionary = o.zombi_yon.yarat(x, z, 3.0)
					zz["kal"] = 1
					zz["denek"] = 1
					if uyur:
						zz["uyku"] = true
					break


func _uyandir() -> void:
	for q in o.zombi_yon.liste:
		if q.has("denek"):
			q["uyku"] = false
			q["ch"] = Vector2(q.x - o.px, q.z - o.pz).length() < 30.0


# ---------------- 7-8: 7. Koğuş, Atlas ----------------
func _kogus7() -> void:
	if not o._bayrak.has("vana7"):
		Ses.cal("kilitli", 1.0)
		if not bv("vanaI"):
			o._bayrak["tes_vanaI"] = 1
			_konus([["SEN", "Kilit boşta ama kapı kıpırdamıyor. Altından su sızıyor."], ["SEN", "“Yedinci koğuşun suyu ayrı hattadır.” Vana dairesinde yedi numarayı kapatmalıyım."]], func() -> void: o.kaydet())
		else:
			o.ipucu("Su basıncı kapıyı tutuyor. Vana dairesinde 7 numarayı kapat.")
		return
	var l: Array = [["SEN", "Kapının ortasında boş bir yuva var. Künyenin boyunda."], ["KÜNYE", "“7 · KURU KALSIN”"]] if int(o.envanter.get("kunye7", 0)) > 0 else [["SEN", "Su kesildi. Kapı artık açılıyor."]]
	_konus(l, func() -> void:
		w.kapi_ac("k7")
		o.envanter.erase("kunye7")
		_atlas_koy(48.0, 18.6)
		_ilerle(8, "7. Koğuş açıldı", "Kupkuru.", 300))


func _vana() -> void:
	o.kilit = true
	for i in 4:
		Ses.cal("creak", 1.0)
		o.sarsinti = 0.03
		await _bekle(0.7)
	o.kilit = false
	o._bayrak["vana7"] = 1
	_konus([["SEN", "Yedinci vana kapandı. Kapının basıncı düşmüş olmalı."]], func() -> void:
		o.xp_ekle(200)
		o.kaydet())


func _atlas_koy(x: float, z: float) -> void:
	var k: Node3D = load("res://kodlar/karakter.gd").new()
	o.add_child(k)
	k.kur("m", "siv")
	k._yeni_yol_tak("res://varliklar/karakterler/npc_atlas_e.glb")
	k.position = Vector3(x, 0, z)
	atlas = {"k": k, "x": x, "z": z}


func _bulusma() -> void:
	const A := "ATLAS"
	o._bayrak["tes_bul"] = 1
	_konus([[A, "Geç kaldın, kardeşim. Tam zamanında."], ["SEN", "Yüzüne ne oldu?"], [A, "Aynaya sen de bak. Vadi ikimizi de değiştirmiş."], [A, "Yanımdakiler uyutuluyor. Yürüyemezler. Ama burası kuru kalır, onlara döneriz."],
		["SEN", "Belgeler bende. Korur kırk gün sonra her yeri kapatacak."], [A, "O zaman kırk günümüz yok. Asansör yedek güçle çalışır, kontrol odasından. Yürü."]], func() -> void: _ilerle(9, "Atlas yanında", "Kontrol odasından yedek gücü ver.", 400))


func _atlas_kare(dt: float) -> void:
	if atlas.is_empty():
		return
	var k: Node3D = atlas.k
	var d := Vector2(o.px - atlas.x, o.pz - atlas.z)
	k.move = 0.0
	if b() >= 9 and d.length() > 2.0:
		o.zombi_yon._yol_iste = true
		var y: Vector2 = d.normalized() if w.gorur(atlas.x, atlas.z, o.px, o.pz) else o.zombi_yon.yol(atlas.x, atlas.z)
		if y == Vector2.ZERO:
			y = d.normalized()
		var h: Vector2 = y * (4.4 if d.length() > 5.0 else 2.8) * dt
		if o.bos_mu(atlas.x + h.x, atlas.z, 0.2):
			atlas.x += h.x
		if o.bos_mu(atlas.x, atlas.z + h.y, 0.2):
			atlas.z += h.y
		k.walk += dt * 11.0
		k.move = 1.0
		k.yaw = lerp_angle(k.yaw, atan2(y.x, y.y), 1.0 - exp(-dt * 10.0))
		if d.length() > 20.0:
			atlas.x = o.px
			atlas.z = o.pz
	else:
		k.yaw = lerp_angle(k.yaw, atan2(d.x, d.y), 1.0 - exp(-dt * 8.0))
	k.position = Vector3(atlas.x, 0, atlas.z)
	k.poz()


# ---------------- 9-11: tasfiye ----------------
func _yedek() -> void:
	Ses.cal("craft", 0.9)
	_konus([["ATLAS", "Işık geldi. Asansör iniyor… Dur. Bu ses ne?"], ["HOPARLÖR", "“Tasfiye onaylandı. Deniz içeri alınıyor.”"], [KOR, "“Dosyan önümde, 4719. Kardeşini aldın, güzel. Bakalım yüzebiliyor musunuz.”"], ["ATLAS", "Asansöre! Koş!"]], func() -> void:
		_su_t = 0.0
		w.su_baslat()
		o.sarsinti = 0.16
		_ilerle(10, "Deniz içeri giriyor", "Yük asansörüne koş!", 150))


func _asansor() -> void:
	o._bayrak["tes"] = 11
	_bek = DAYAN
	_gen = 0.6
	Ses.cal("agirKapi", 1.0)
	o.hud.duyur("Asansör iniyor", "%d saniye dayan." % int(DAYAN), 3.0)


func _son() -> void:
	o.kilit = true
	o._bayrak["tes"] = 12
	o._bayrak["ada"] = 8
	Ses.cal("agirKapi", 1.0)
	o.sarsinti = 0.12
	await _karart(1.0, 1.2)
	o.xp_ekle(900)
	o.envanter.erase("kunye7")
	_konus([["ATLAS", "Yukarıda hava kokuyor. Unutmuşum."], ["SEN", "Tarkan iskelede bekliyor."], ["ATLAS", "Korur da bekliyor olacak. Kırk günü yok artık, bizim de yok."]], func() -> void:
		o._bolgeye_git("burgaz", 128.4, 95.0, 0.0, 1.0, false))


# ---------------- çalışanlarla laf, şüphe ----------------
func _oda(x: float, z: float) -> String:
	for k in o.veri.oda:
		var q: Array = o.veri.oda[k]
		if x > q[0] and x < q[2] and z > q[1] and z < q[3]:
			return k
	return ""


func _kisi_konus() -> void:
	if _yakin.is_empty():
		return
	var q := _yakin
	q.bak = 3.0
	if q.ad in ["korur", "yaver"]:
		suphe = minf(90.0, suphe + 30.0)
		_konus([["YAVER", "Komutan meşgul. Yerine dön."]])
		return
	var ad := "GÜVENLİK" if q.m == "npc_bekci_e" else ("DOKTOR" if str(q.m).begins_with("doktor") else ("TEKNİSYEN" if str(q.m).begins_with("insaat") else "MEMUR"))
	var l: Array = LAF.get(_oda(q.x, q.z), ["Kolay gelsin."])
	if ad == "GÜVENLİK":
		l = ["Kart görünür yerde dursun.", "Koridorda koşma.", "Gece sayımı tam. Tam olmasa bilirdik."]
	q["li"] = int(q.get("li", randi() % l.size())) + 1
	_konus([[ad, l[q.li % l.size()]]])


## Hapishaneden alınan telsiz şifresi: iki dakika kamera başındakiler kör
var _kor_t := 0.0


func _sifre() -> void:
	o.envanter.erase("telsizSifre")
	_kor_t = 120.0
	suphe = 0.0
	Ses.cal("cizir", 0.9)
	_konus([["SEN", "“Merkez, burası kule yedi. Kod: Dümen. Hat bakımı.”"], ["HOPARLÖR", "“Dikkat. Kameralar iki dakika bakıma alınmıştır. Personel yerinde kalsın.”"], ["SEN", "Kimse ekrana bakmıyor. Şimdi rahat yürürüm."]], func() -> void: o.kaydet())


## Hapishanede bırakılan Er Cemil arşiv koridorunda
func _cemil() -> void:
	o._bayrak["tes_cemil"] = 1
	suphe = 0.0
	_kor_t = maxf(_kor_t, 60.0)
	_konus([["ER CEMİL", "Sen… İskeledeki. Botu kaçırdığımı kimseye söylemedim."], ["ER CEMİL", "Bir dakika arkamı dönüyorum. Al, bunu da revirden almıştım."]], func() -> void:
		if o.ver("ilkYardim", 1) < 1:
			o.yere_birak("ilkYardim", 1)
		o.xp_ekle(120)
		o.kaydet())


func _suphe_kare(dt: float) -> void:
	_kor_t = maxf(0.0, _kor_t - dt)
	if _cem != null:
		_cem.visible = b() <= 6
	var art := 0.0
	var neden := ""
	for q in w.insanlar:
		if not q.k.visible or q.has("gidiyor"):
			continue
		var d := Vector2(q.x - o.px, q.z - o.pz).length()
		if d > 7.5 or not w.gorur(q.x, q.z, o.px, o.pz):
			continue
		var c := 1.5 if q.m == "npc_bekci_e" else 1.0
		var a := 0.0
		if not kilikli():
			a = 55.0
			neden = "Bu kıyafetle hemen göze batıyorsun."
		elif o.vurus_t > 0.0:
			a = 160.0
		elif o.kosuyor and o.mv > 0.1:
			a = 34.0
			neden = "Koşunca dönüp bakıyorlar."
		elif o.egiliyor:
			a = 16.0
			neden = "Çömelerek yürüyen memur olmaz."
		if a > 0.0:
			q.bak = 1.2
		art = maxf(art, a * c)
	if art > 0.0:
		suphe += art * dt * (0.25 if _kor_t > 0.0 else 1.0)
		_uyari -= dt
		if _uyari <= 0.0 and neden != "" and suphe > 20.0:
			_uyari = 14.0
			o.ipucu(neden)
	else:
		suphe = maxf(0.0, suphe - dt * 11.0)
	if suphe >= 100.0:
		_yakalan()


func _yakalan() -> void:
	suphe = 0.0
	o.kilit = true
	Ses.cal("notice", 1.0)
	Oturum.titre(200, 0.8)
	o.hud.duyur("Yakalandın", "“Sen bizden değilsin.”", 2.4)
	await _karart(1.0, 0.9)
	o.isinla(80.0, 121.0)
	if bv("cay") and not bv("cayV"):
		o._bayrak.erase("tes_cay")
	await _bekle(0.8)
	await _karart(0.0, 0.8)
	o.kilit = false
	o.ipucu("Seni sarnıca attılar. Kapı hâlâ açık, bu sefer acele etme.")
	o.kaydet()


# ---------------- kare ----------------
func _kayittan() -> void:
	var a := b()
	if a == 10 or a == 11:   # kayıt tasfiyenin ortasında kalmış: güç yeniden verilir
		a = 9
		o._bayrak["tes"] = 9
	if a >= 1:
		w.kapi_ac("celik", true)
	if a >= 2:
		_kilik()
	if a >= 5 or bv("cayV"):
		w.kapi_ac("makam", true)
	if bv("arsiv") or a >= 6:
		w.kapi_ac("arsiv", true)
	if a < 7:
		w.calisanlari_kur()
		_denekler(true)
		for k in [["sekreter", bv("cayV")], ["teknisyen", bv("tekn")]]:
			var q: Dictionary = w.kisi(k[0])
			if k[1] and not q.is_empty():
				q.k.queue_free()
				w.insanlar.erase(q)
	else:
		w.karanlik = true
		for k in ["k1", "k2", "k3", "k4", "k5", "k6", "kontrol", "asansor"]:
			w.kapi_ac(k, true)
		_denekler(false)
	if a >= 8:
		w.kapi_ac("k7", true)
		if a == 8:
			_atlas_koy(48.0, 18.6)
		else:
			_atlas_koy(o.px + 0.6, o.pz)
	if not o.bos_mu(o.px, o.pz, 0.25):
		o.isinla(o.veri.start.x, o.veri.start.z)


func _process(dt: float) -> void:
	if o == null or o.npc_yon == null:
		return
	if not _hazir:
		_hazir = true
		_kayittan()
	_bar.queue_redraw()
	if get_tree().paused or o.olu:
		return
	w.calisan_kare(dt)
	for q in o.ix_liste:
		if str(q.id).begins_with("tes_") and q.id != "tes_kisi":
			q["r"] = q.r0 if str(q.lab.call()) != "" else 0.0
	_atlas_kare(dt)
	var a := b()
	if a < 7:
		_yakin = {}
		var en := 1.7
		if kilikli():
			for q in w.insanlar:
				if q.k.visible and not q.ad in ["danisma", "sekreter", "teknisyen"] and not q.has("gidiyor"):
					var d := Vector2(q.x - o.px, q.z - o.pz).length()
					if d < en:
						en = d
						_yakin = q
		_kisi_ix.r = 1.7 if not _yakin.is_empty() else 0.0
		if not _yakin.is_empty():
			_kisi_ix.x = _yakin.x
			_kisi_ix.z = _yakin.z
		if not o.kilit:
			_suphe_kare(dt)
		if a == 3 and not o.kilit and o.px < 54.0 and o.px > 30.0 and o.pz > 104.0 and o.pz < 128.0:
			_izleme()
	else:
		_kisi_ix.r = 0.0
		_siren -= dt
		if _siren <= 0.0:
			_siren = 5.0
			Ses.cal("alarmZ", 0.45)
	if a == 8 and not bv("bul") and Vector2(o.px - 48.0, o.pz - 18.6).length() < 3.4:
		_bulusma()
	if a == 10 or a == 11:
		_su_t += dt
		w.su_kare(_su_t / TASFIYE * 150.0)
		if _su_t > TASFIYE and w.suda(o.px, o.pz) and not Oturum.god:
			o.can = maxf(0.0, o.can - dt * 5.0)
			o.hasar_t = 0.2
	if a == 11:
		_bek -= dt
		_gen -= dt
		if _gen <= 0.0 and _bek > 4.0:
			_gen = 3.6
			for i in 2:
				var z: Dictionary = o.zombi_yon.yarat(randf_range(111.8, 116.2), randf_range(30.5, 33.5), 3.0)
				z["kal"] = 1
				z["ch"] = true
		if _bek <= 0.0:
			_son()


func _bekle(s: float) -> void:
	await get_tree().create_timer(s, true).timeout


func _karart(a: float, s: float) -> void:
	var tw := create_tween()
	tw.tween_property(_perde, "color:a", a, s)
	await tw.finished


func _arayuz() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 3
	add_child(cl)
	_bar = Control.new()
	_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.draw.connect(_bar_ciz)
	cl.add_child(_bar)
	var cp := CanvasLayer.new()
	cp.layer = 30
	add_child(cp)
	_perde = ColorRect.new()
	_perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	_perde.color = Color(0.0, 0.0, 0.0, 0.0)
	_perde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cp.add_child(_perde)


func _bar_ciz() -> void:
	if suphe < 1.0 or b() >= 7:
		return
	var f: Font = o.hud.yazi_tipi(800)
	var x := roundf(_bar.size.x / 2.0) - 56.0
	var y := _bar.size.y - 176.0
	_bar.draw_string_outline(f, Vector2(x + 1, y - 3), tr("ŞÜPHE"), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color("#1d120a"))
	_bar.draw_string(f, Vector2(x + 1, y - 3), tr("ŞÜPHE"), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ffe9b0"))
	_bar.draw_rect(Rect2(x, y, 112, 12), Color("#1d120a"))
	_bar.draw_rect(Rect2(x + 2, y + 2, 108, 8), Color("#4a3220"))
	var c := Color("#d9b24a").lerp(Color("#d6402c"), clampf(suphe / 80.0, 0.0, 1.0))
	for i in mini(26, roundi(suphe / 100.0 * 26.0)):
		_bar.draw_rect(Rect2(x + 4 + i * 4, y + 4, 3, 4), c)
		_bar.draw_rect(Rect2(x + 4 + i * 4, y + 4, 3, 1), c.lightened(0.25))
