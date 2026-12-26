extends CanvasLayer
## Mavi kamyonet: Sessiz Vadi'nin şehrinde bozuk durur; akü, lastik ve benzin bulunup tamir edilir,
## sonra haritadan bölge seçip gidilir. Tamir olunca hangi bölgeye gidersen git yanındadır.
## Durum _bayrak: arcG (bakıldı), arcA akü, arcL lastik, arcB benzin (söküldü), arc=1 çalışıyor, arcY depodaki yol sayısı

const UI := preload("res://kodlar/ui.gd")
const ESYA := preload("res://kodlar/esya.gd")
const HARITA := preload("res://kodlar/harita.gd")
const YOL := preload("res://kodlar/yol.gd")
const MOTOR := preload("res://kodlar/motor.gd")
const SAL := preload("res://kodlar/sal.gd")
const GIZLI := ["karanlik_koru", "yaban_tepe", "sarnic"]   # yolu bir notla bulunur; o zamana dek haritada "?"
const YAN_ACIK := {"yesilkoy": "Işığını geceleri ayakta tutan köy. Her gece bir öncekinden zor.", "degirmendere": "Yol üstü (isteğe bağlı): derenin aşağısında bir değirmenin bacası tütüyor.", "sarikaya": "Yol üstü (isteğe bağlı): bozkırda terk edilmiş bir köy. Ağıldan çıngırak sesi geliyor.", "belediye": "Yol üstü (isteğe bağlı): koca bir şehir, bol yağma, bol zombi. İtfaiye istasyonunda ışık var.", "camlibel": "Yol üstü (isteğe bağlı): denizden önceki son yayla. Muhtar Fikret kafileyi oraya çıkarıyor.",
	"karanlik_koru": "Gizli yer: birinin kameralarla gözetlediği kara orman.", "yaban_tepe": "Gizli yer: Avcı Nafiz’in av sahası.", "sarnic": "Gizli yer: su haritasındaki eski sarnıç."}
const GEREK := {"demir": 6, "disli": 1, "bakir": 1, "kumas": 2}
const DEPO := 5
const ILK_YAZI := {"panematikos": "Yola kaya düşmüş. Hasan Usta motorunu veriyor.", "degirmendere": "Yol çökmüş. Dereden salla inilir.", "sarikaya": "Yol taşlık. Hasan Usta’nın traktörüyle gidilir.", "belediye": "Sanatoryumun ambulansıyla gidilir.",
	"fabrika": "Köprü yok. Eski raydan drezinle gidilir.", "kurt_deresi": "Kamyonet geçmez. Bekçinin bisikletiyle gidilir.", "sisli_koru": "Sis çok yoğun. Yürüyerek gidilir.", "hapishane": "Dağdan eski teleferikle inilir.", "camlibel": "Cezaevi otobüsüyle gidilir.",
	"karanlik_koru": "Yolu yok. Yürüyerek gidilir.", "yaban_tepe": "Yolu yok. Yürüyerek gidilir.", "sarnic": "Patikadan bisikletle gidilir."}
const VADI := Vector2(10.6, 73.6)   # Ana Cadde’nin batı ucu
## parça: bayrak -> [ad, düğme yazısı, x, z, nerede]
const PARCA := {
	"arcA": ["Akü", "AKÜYÜ SÖK", 23.0, 47.4, "hastanenin sokağındaki hurda araba"],
	"arcL": ["Lastik", "LASTİĞİ SÖK", 52.4, 74.4, "meydanın önündeki tır"],
	"arcB": ["Benzin", "BENZİN ÇEK", 23.8, 72.8, "Ana Cadde’deki uzun tır"],
}
const MUREKKEP := Color("#4a2f17")

var o: Node3D
var var_mi := false
var x := 0.0
var z := 0.0
var model: Node3D
var panel: PanelContainer
var icerik: VBoxContainer
var harita: ColorRect
var izgara: Control
var bilgi: Label
var depo_l: Label
var doldur_b: Button
var git_b: Button
var perde: ColorRect
var perde_l: Label
var secili := -1
var mesgul := false
var gider_mi := false
var _ses: AudioStreamPlayer


func _init() -> void:
	layer = 35
	process_mode = Node.PROCESS_MODE_ALWAYS


func b(k: String) -> int:
	return int(o._bayrak.get(k, 0))


func calisiyor() -> bool:
	return b("arc") == 1


func kur(oyun: Node3D) -> void:
	o = oyun
	var gelis: bool = Oturum.arac_gelis
	Oturum.arac_gelis = false
	if o.bolge in ["inis", "ogretici", "burgaz", "kurtbeli"] or Oturum.kapali(o.bolge):
		return
	if o.bolge != "sessiz_vadi" and not calisiyor():
		return
	if o.bolge == "sessiz_vadi":
		x = VADI.x
		z = VADI.y
	elif not _yer():
		return
	var_mi = true
	for p in o.toplananlar:   # kamyonetin altında kalan eşya önüne çıksın
		if p.alive and absf(p.x - x) < 2.1 and absf(p.z - z) < 0.95:
			p.z = z + 1.35
			if is_instance_valid(p.mi):
				p.mi.position.z = p.z
	model = (load("res://varliklar/arac/kamyonet.glb") as PackedScene).instantiate()
	model.position = Vector3(x, 0, z)
	o.add_child(model)
	for c in model.get_children():
		if c is MeshInstance3D:
			Modeller.boya(c, false, Color(0.9, 0.92, 0.92))
	var g := MeshInstance3D.new()
	var q := BoxMesh.new()
	q.size = Vector3(4.1, 0.004, 2.0)
	g.mesh = q
	g.material_override = o._golge_mat(0.32)
	g.position = Vector3(0.1, 0.02, 0.12)
	model.add_child(g)
	_gorunum()
	for i in range(floori((x - 1.9) * 2.0), ceili((x + 1.9) * 2.0)):
		for j in range(floori((z - 0.75) * 2.0), ceili((z + 0.75) * 2.0)):
			if i >= 0 and j >= 0 and i < o.R2 and j < o.R2:
				o.engel[j * o.R2 + i] = 1
	o.ix_liste.append({"id": "arac", "x": x, "z": z, "r": 3.1, "fn": Callable(self, "_ix"), "lab": Callable(self, "_ix_ad")})
	if o.bolge == "sessiz_vadi" and not calisiyor():
		for k in PARCA:
			if b(k) == 0:
				var kk: String = k
				o.ix_liste.append({"id": k, "x": PARCA[k][2], "z": PARCA[k][3], "r": 1.9 if _aranir() else 0.0,
					"fn": func() -> void: _sok(kk), "lab": func() -> String: return PARCA[kk][1] if _aranir() else ""})
	if not gelis and not o.bos_mu(o.px, o.pz, 0.2):
		o._serbest_yer()
	_panel_kur()
	_harita_kur()
	_perde_kur()
	if gelis:
		_gelis()


## Parçalar kamyonete bakınca ya da Atlas'ın kaydı bulununca aranmaya başlar
func _aranir() -> bool:
	return b("arcG") == 1 or o._bayrak.has("rec1")


var _acildi := false


func _parca_ac() -> void:
	_acildi = true
	for q in o.ix_liste:
		if PARCA.has(q.id):
			q["r"] = 1.9


## Park yeri: bölge başına bir kez seçilir. Arkasında yol olan yer yeğlenir ki kamyonet sürerek gelebilsin.
func _yer() -> bool:
	var ak := "arcR_" + str(o.bolge)
	var ks = o._bayrak.get(ak)
	if ks is Array and ks.size() == 2:
		x = float(ks[0])
		z = float(ks[1])
		return true
	if not _yer_bul(4.0, true) and not _yer_bul(0.0, true) and not _yer_bul(0.0):
		return false
	o._bayrak[ak] = [x, z]
	return true


## Kamera güneyden bakar: önünde uzun ağaç varsa kamyonet de oyuncu da görünmez
func _onu_acik(xx: float, zz: float) -> bool:
	for d in o.dugumler:
		if d.type == "tree" and d.alive and absf(d.x - xx) < 3.0 and d.z > zz and d.z < zz + 7.5:
			return false
	for y in o.veri.get("yuk", []):
		if y is Array and str(y[0]).begins_with("tree") and absf(float(y[1]) - xx) < 3.0 and float(y[2]) > zz and float(y[2]) < zz + 7.5:
			return false
	return true


func _yer_bul(yol: float, acik := false) -> bool:
	var sx := float(o.veri.start.x)
	var sz := float(o.veri.start.z)
	for h in range(8, 60):
		for a in 24:
			var xx := sx + cos(a * TAU / 24.0) * h * 0.5
			var zz := sz + sin(a * TAU / 24.0) * h * 0.5
			var ok := true
			for i in range(-4, 5):
				for j in range(-2, 4):
					var p := Vector2(xx + i * 0.55, zz + j * 0.6)
					if not o.bos_mu(p.x, p.y, 0.2) or o.denizde(p.x, p.y):
						ok = false
						break
				if not ok:
					break
			if ok and (not acik or _onu_acik(xx, zz)) and o._acik_alan(xx, zz + 1.7):
				x = xx
				z = zz
				if yol <= 0.0 or _bos_yol() >= yol:
					return true
	return false


func _gorunum() -> void:
	var lastik := calisiyor() or b("arcT") == 1
	model.get_node("teker0").visible = lastik
	model.get_node("takoz").visible = not lastik
	model.get_node("kaput").rotation.z = 0.0 if calisiyor() else 1.0


# ------------------------------------------------------------ etkileşim
func _ix_ad() -> String:
	if gider_mi:
		return ""
	return "KAMYONET" if calisiyor() else "BOZUK KAMYONET"


func _ix() -> void:
	if mesgul or o.boss_yon.engelli():
		return
	if not calisiyor() and b("arcG") == 0:
		o._bayrak["arcG"] = 1
		_parca_ac()
		o.dg_goster()
	o.get_tree().paused = true
	if calisiyor():
		secili = -1
		var s := siradaki()
		if s != "":
			for k in Oturum.BOLGELER:
				if Oturum.BOLGELER[k][0] == s:
					secili = k
		harita.visible = true
		_harita_ciz()
	else:
		panel.visible = true
		_ciz()


func kapat() -> void:
	if mesgul:
		return
	panel.visible = false
	harita.visible = false
	o.get_tree().paused = false


func _sok(k: String) -> void:
	if not _aranir():
		return
	o._bayrak[k] = 1
	for i in range(o.ix_liste.size() - 1, -1, -1):
		if o.ix_liste[i].id == k:
			o.ix_liste.remove_at(i)
	Ses.cal("bmetal", 1.0)
	o.zombi_yon.ses(o.px, o.pz, 9.0)
	var kalan := kalan_parca()
	o.hud.duyur("%s alındı" % PARCA[k][0], "Parçalar tamam. Kamyonete dön." if kalan.is_empty() else "Kalan: " + ", ".join(kalan), 3.4)
	o.xp_ekle(20)
	o.dg_goster()
	o.kaydet()


func kalan_parca() -> Array:
	var r: Array = []
	for k in PARCA:
		if b(k) == 0:
			r.append(str(PARCA[k][0]).to_lower())
	return r


# ------------------------------------------------------------ görev
func gorev() -> Dictionary:
	if not calisiyor():
		var kalan := kalan_parca()
		if not kalan.is_empty():
			return {"t": "Kamyoneti tamir et", "h": "Şehrin güney yolundaki mavi kamyonet. Aranan: %s. Yerleri haritada sarı işaretli." % ", ".join(kalan)}
		return {"t": "Kamyoneti tamir et", "h": "Parçalar tamam. Kamyonete dön; 6 demir, 1 dişli, 1 bakır tel ve 2 kumaş da lazım."}
	var s := siradaki()
	if s == "" or s == o.bolge:
		return {}
	return {"t": "%s bölgesine git" % ad(s), "h": "Kamyonete bin, haritadan %s bölgesini seç. Kamyonet haritada sarı işaretli." % ad(s)}


func hedef() -> Vector2:
	if not var_mi:
		return Vector2.INF
	if not calisiyor():
		var en := Vector2.INF
		var bd := 1.0e9
		for k in PARCA:
			if b(k) == 0:
				var p := Vector2(PARCA[k][2], PARCA[k][3])
				var d := p.distance_to(Vector2(o.px, o.pz))
				if d < bd:
					bd = d
					en = p
		if en != Vector2.INF:
			return en
	return Vector2(x, z)


func ad(bolge: String) -> String:
	for k in Oturum.BOLGELER:
		if Oturum.BOLGELER[k][0] == bolge:
			return HARITA.AD[k]
	return bolge


## Hikâyede sıradaki bölge
func siradaki() -> String:
	var g: Dictionary = o.gorev
	if not o._bayrak.has("rec1"):
		return ""
	if int(g.get("korkuteli:u2.4", 0)) < 2:
		return "korkuteli"
	if int(g.get("panematikos:u1.5", 0)) < 2:
		return "panematikos"
	if int(g.get("fabrika:u0.2", 0)) < 2 or int(g.get("fabrika:u1.2", 0)) < 2:
		return "fabrika"
	if not _hapis_basladi():
		if int(o._bayrak.get("krd", 0)) < 5:
			return "kurt_deresi"
		if int(o._bayrak.get("sis", 0)) < 5:
			return "sisli_koru"
	if int(g.get("hapishane:kemal.7", 0)) < 2 or not o._bayrak.has("su_bitti"):
		return "hapishane"
	return ""


## Kurt Deresi ve Sisli Koru eklenmeden önce Hapishane’ye varmış kayıtlar geri döndürülmez
func _hapis_basladi() -> bool:
	return o.bolge.begins_with("hapis") or o._bayrak.has("su_bitti") or o.gorev.keys().any(func(k): return str(k).begins_with("hapishane:"))


## Bu bölgeye ilk gidiş kendi taşıtıyla mı (yakıt gitmez)
func baska_yol(bolge: String) -> bool:
	if bolge == "hapishane" and not o._bayrak.has("krt_bitti") and int(o.gorev.get("hapishane:kemal", 0)) == 0 and not o._bayrak.has("kemal"):
		return false      # önce kamyonetle Kurtbeli Gişeleri
	return b("yol_" + bolge) == 0 and (bolge == "panematikos" or YOL.TASIT.has(bolge)) and not _gidildi(bolge)


## Bu özellikten önceki kayıtlarda gidilmiş bölge
func _gidildi(bolge: String) -> bool:
	for k in Oturum.BOLGELER:
		if Oturum.BOLGELER[k][0] == bolge and (o.harita_yon.gezilen.has(k) or o.harita_yon.gezilen.has(str(k)) or o.harita_yon.gezilen.has(float(k))):
			return true
	return bolge == o.bolge or o.gorev.keys().any(func(k): return str(k).begins_with(bolge + ":"))


## Boşsa gidilebilir, doluysa neden gidilemediği
func engel(bolge: String) -> String:
	var g: Dictionary = o.gorev
	if bolge == "sessiz_vadi" or Oturum.hizli:
		return ""
	match bolge:
		"korkuteli":
			return "" if o._bayrak.has("rec1") else "Önce kasabadaki telsiz odasında Atlas’ın kaydını bul."
		"hapishane":
			if int(g.get("fabrika:u0.2", 0)) < 2 or int(g.get("fabrika:u1.2", 0)) < 2:
				return "Hapishane yolunu Kara Bayrak tutuyor. Önce Fabrika’daki işini bitir."
			return "" if int(o._bayrak.get("sis", 0)) >= 5 or _hapis_basladi() else "Hapishanenin yerini bilen biri lazım. Önce Atlas’ın izini sür: Kurt Deresi, Sisli Koru."
		"kurt_deresi":
			return "" if int(g.get("fabrika:u0.2", 0)) >= 2 and int(g.get("fabrika:u1.2", 0)) >= 2 else "Yolu Kara Bayrak tutuyor. Önce Fabrika’daki işini bitir."
		"sisli_koru":
			return "" if int(o._bayrak.get("krd", 0)) >= 5 else "Sisin içinde yol bulunmaz. Önce Kurt Deresi’ndeki izi takip et."
		"panematikos":
			return "" if int(g.get("korkuteli:u2.4", 0)) >= 2 else "Önce Korkuteli’de trafoyu çalıştır, kaydı dinle."
		"camlibel":
			return "" if int(g.get("hapishane:kemal.7", 0)) >= 2 or o._bayrak.has("su_bitti") else "Yayla yolu Hapishane’den geçiyor. Önce oradaki işini bitir."
		"karanlik_koru":
			return "" if o._bayrak.has("karAcik") else "Haritada boş bir orman. Belki biri bir şey biliyordur."
		"yaban_tepe":
			return "" if o._bayrak.has("yabAcik") else "Haritada çıplak bir tepe. Belki biri bir şey biliyordur."
		"sarnic":
			return "" if o._bayrak.has("belArsiv") else "Haritada işaretsiz bir yer. Belki biri bir şey biliyordur."
		"belediye":
			return "" if int(g.get("panematikos:u1.5", 0)) >= 2 else "Şehrin yolu Panematikos’tan geçiyor. Önce oradaki işini bitir."
		"sarikaya":
			return "" if int(g.get("korkuteli:u2.4", 0)) >= 2 else "Yolu Korkuteli’den geçiyor. Önce oradaki işini bitir."
		"degirmendere":
			return "" if o._bayrak.has("rec1") else "Önce kasabadaki telsiz odasında Atlas’ın kaydını bul."
		"yesilkoy":
			return "" if o._bayrak.has("bitti") else "Oradan henüz ses gelmedi. Belki her şey bitince."
		"fabrika":
			return "" if int(g.get("panematikos:u1.5", 0)) >= 2 else "Önce Panematikos’ta Dr. Nevin’in kaydını dinle."
	return "Bu bölgenin yolu şimdilik kapalı."


# ------------------------------------------------------------ tamir paneli
func _panel_kur() -> void:
	UI.ahsap = true
	panel = UI.panel()
	UI.ahsap = false
	panel.visible = false
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.custom_minimum_size.x = 344
	add_child(panel)
	icerik = VBoxContainer.new()
	icerik.add_theme_constant_override("separation", 7)
	panel.add_child(icerik)


func _satir(id: String, yazi: String, tamam: bool) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var tr := TextureRect.new()
	tr.texture = ESYA.ikon(id)
	tr.custom_minimum_size = Vector2(32, 32)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.modulate = Color.WHITE if tamam else Color(1, 1, 1, 0.55)
	h.add_child(tr)
	var l := UI.etiket(yazi, 13, UI.KREM if tamam else Color("#d8b98a"), 700)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(l)
	var t := UI.etiket("✓" if tamam else "✗", 17, Color("#a8d070") if tamam else Color("#e0683c"), 900)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(t)
	icerik.add_child(h)


func hazir() -> bool:
	if not kalan_parca().is_empty():
		return false
	for k in GEREK:
		if int(o.envanter.get(k, 0)) < int(GEREK[k]):
			return false
	return true


func _ciz() -> void:
	for c in icerik.get_children():
		icerik.remove_child(c)
		c.queue_free()
	var bs := UI.etiket("Bozuk Kamyonet", 22, UI.AH_YAZI, 900)
	bs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icerik.add_child(bs)
	var a := UI.etiket("Kaputu açık bırakılmış. Tamir edersen vadinin dışına çıkabilirsin.", 12, UI.KREM, 600)
	a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icerik.add_child(a)
	for e in [["arcA", "aku"], ["arcL", "lastik"], ["arcB", "benzin"]]:
		var p: Array = PARCA[e[0]]
		var var_ := b(e[0]) == 1
		_satir(e[1], "%s%s" % [p[0], "" if var_ else " · " + p[4]], var_)
	for k in GEREK:
		var v := int(o.envanter.get(k, 0))
		_satir(k, "%s %d/%d" % [ESYA.ESYA[k][0], mini(v, GEREK[k]), GEREK[k]], v >= int(GEREK[k]))
	UI.ahsap = true
	var t := UI.dugme("Tamir ediliyor…" if mesgul else "Tamir et", true)
	t.disabled = mesgul or not hazir()
	t.modulate = Color.WHITE if hazir() else Color(0.6, 0.6, 0.6)
	t.pressed.connect(_tamir)
	icerik.add_child(t)
	var kp := UI.dugme("Kapat")
	kp.disabled = mesgul
	kp.pressed.connect(kapat)
	icerik.add_child(kp)
	UI.ahsap = false


func _tamir() -> void:
	if mesgul or not hazir():
		return
	mesgul = true
	for k in GEREK:
		o.envanter[k] = int(o.envanter[k]) - int(GEREK[k])
		if int(o.envanter[k]) <= 0:
			o.envanter.erase(k)
	_ciz()
	for i in 3:
		Ses.cal("bmetal", 1.0)
		await _bekle(0.55)
	o._bayrak["arcT"] = 1
	_gorunum()
	_cal("arac_mars")
	Oturum.titre(300, 0.35)
	await _bekle(2.2)
	o._bayrak["arc"] = 1
	o._bayrak["arcY"] = 2
	_gorunum()
	await _bekle(1.2)
	mesgul = false
	kapat()
	o.xp_ekle(150)
	Ses.cal("level", 0.9)
	o.hud.duyur("Kamyonet çalıştı!", "Motor sesi zombileri çekti. Kamyonete bin, haritadan yer seç.", 4.6)
	_zombi_cek()
	o.dg_goster()
	o.kaydet()


func _zombi_cek() -> void:
	o.zombi_yon.ses(o.px, o.pz, 26.0)
	var n := 0
	for i in 60:
		if n >= 4:
			break
		var a := randf() * TAU
		var xx: float = o.px + cos(a) * 12.0
		var zz: float = o.pz + sin(a) * 12.0
		if o.bos_mu(xx, zz, 0.4) and o._acik_alan(xx, zz):
			var q: Dictionary = o.zombi_yon.yarat(xx, zz, 4.0)
			q["ch"] = true
			n += 1


func _bekle(s: float) -> void:
	await get_tree().create_timer(s, true).timeout


func _ses_kur() -> void:
	if _ses == null:
		_ses = AudioStreamPlayer.new()
		_ses.bus = "SFX"
		_ses.volume_db = -5.0
		add_child(_ses)


func _cal(dosya: String, dongu := false) -> void:
	_ses_kur()
	var w: AudioStreamWAV = load("res://varliklar/ses/%s.wav" % dosya).duplicate()
	if dongu:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(w.get_length() * w.mix_rate)
	_ses.stream = w
	_ses.pitch_scale = 1.0
	_ses.play()


# ------------------------------------------------------------ yol haritası
func _murekkep(yazi: String, punto: int, kalin: int) -> Label:
	var l := UI.etiket(yazi, punto, MUREKKEP, kalin)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _harita_kur() -> void:
	harita = ColorRect.new()
	harita.color = Color(0.05, 0.035, 0.02, 0.9)
	harita.set_anchors_preset(Control.PRESET_FULL_RECT)
	harita.visible = false
	add_child(harita)
	var k := TextureRect.new()
	k.texture = load("res://varliklar/kagit.png")
	k.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	k.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	k.stretch_mode = TextureRect.STRETCH_SCALE
	for s in ["left", "right", "top", "bottom"]:
		k.set("anchor_" + s, 0.5)
	k.offset_left = -187
	k.offset_right = 187
	k.offset_top = -300
	k.offset_bottom = 172
	harita.add_child(k)
	var kagit := k
	var bs := _murekkep("Nereye gidiyoruz?", 24, 900)
	bs.position = Vector2(20, 24)
	bs.size = Vector2(334, 32)
	k.add_child(bs)
	izgara = Control.new()
	izgara.position = Vector2(26, 68)
	izgara.size = Vector2(322, 300)
	izgara.draw.connect(_izgara_ciz)
	izgara.gui_input.connect(func(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed):
			secili = clampi(int(e.position.x / (izgara.size.x / 4.0)), 0, 3) + 4 * clampi(int(e.position.y / (izgara.size.y / 4.0)), 0, 3)
			_harita_ciz())
	k.add_child(izgara)
	depo_l = _murekkep("", 14, 800)
	depo_l.position = Vector2(20, 376)
	depo_l.size = Vector2(334, 22)
	k.add_child(depo_l)
	bilgi = _murekkep("", 13, 600)
	bilgi.position = Vector2(30, 400)
	bilgi.size = Vector2(314, 60)
	bilgi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	k.add_child(bilgi)
	var v := VBoxContainer.new()
	for s in ["left", "right", "top", "bottom"]:
		v.set("anchor_" + s, 0.5)
	v.offset_left = -130
	v.offset_right = 130
	v.offset_top = 178
	v.offset_bottom = 342
	v.add_theme_constant_override("separation", 6)
	harita.add_child(v)
	UI.ahsap = true
	git_b = UI.dugme("Yola çık", true, 50)
	git_b.pressed.connect(func() -> void: _yola_cik())
	v.add_child(git_b)
	doldur_b = UI.dugme("Benzin doldur", false, 46)
	doldur_b.pressed.connect(_doldur)
	v.add_child(doldur_b)
	var kp := UI.dugme("Kapat", false, 46)
	kp.pressed.connect(kapat)
	v.add_child(kp)
	UI.ahsap = false
	var dz := func() -> void:      # yan ekranda bölgeler solda, düğmeler sağda
		var y: bool = Oturum.yatay
		kagit.offset_left = -187 if not y else -380
		kagit.offset_right = 187 if not y else 380
		kagit.offset_top = -300 if not y else -200
		kagit.offset_bottom = 172 if not y else 200
		izgara.position = Vector2(26, 68) if not y else Vector2(38, 34)
		izgara.size = Vector2(322, 300) if not y else Vector2(380, 332)
		bs.position = Vector2(20, 24) if not y else Vector2(424, 24)
		bs.size = Vector2(334, 32) if not y else Vector2(306, 32)
		depo_l.position = Vector2(20, 376) if not y else Vector2(424, 68)
		depo_l.size = Vector2(334, 22) if not y else Vector2(306, 22)
		bilgi.position = Vector2(30, 400) if not y else Vector2(434, 94)
		bilgi.size = Vector2(314, 60) if not y else Vector2(290, 80)
		v.offset_left = -130 if not y else 70
		v.offset_right = 130 if not y else 330
		v.offset_top = 178 if not y else 8
		v.offset_bottom = 342 if not y else 172
	Oturum.dondukce(kagit, dz)


func _izgara_ciz() -> void:
	var gx := izgara.size.x / 4.0
	var gy := izgara.size.y / 4.0
	var f := UI.HUD.yazi_tipi(800)
	for k in 16:
		var r := Rect2((k % 4) * gx + 2, (k >> 2) * gy + 2, gx - 4, gy - 4)
		var ad0: String = Oturum.BOLGELER[k][0]
		var burada: bool = ad0 == o.bolge
		var acik := engel(ad0) == ""
		izgara.draw_rect(r, Color(0.47, 0.52, 0.27, 0.75) if burada else ((Color(0.36, 0.56, 0.5, 0.6) if YAN_ACIK.has(ad0) else Color(0.83, 0.6, 0.26, 0.55)) if acik else Color(0.35, 0.23, 0.1, 0.12)))
		if not acik:
			var q := 6.0
			while q < r.size.x + r.size.y:
				izgara.draw_line(r.position + Vector2(minf(q, r.size.x), maxf(0.0, q - r.size.x)), r.position + Vector2(maxf(0.0, q - r.size.y), minf(q, r.size.y)), Color(0.35, 0.23, 0.1, 0.14), 1.0)
				q += 7.0
		izgara.draw_rect(r, Color(MUREKKEP, 0.9 if acik else 0.45), false, 2.0 if acik else 1.0)
		var sat: PackedStringArray = tr(HARITA.AD[k]).split(" ") if acik or not ad0 in GIZLI else PackedStringArray(["?"])
		var y0 := r.get_center().y - (sat.size() - 1) * 7.0 + 4.0
		for s in sat.size():
			izgara.draw_string(f, Vector2(r.position.x, y0 + s * 14.0), sat[s], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 9 if sat[s].length() > 10 else 11, Color("#fff3d2") if burada else Color(MUREKKEP, 1.0 if acik else 0.55))
		if k == secili:
			izgara.draw_arc(r.get_center(), minf(r.size.x, r.size.y) * 0.56, 0.2, TAU + 0.05, 30, Color("#b32c1b"), 3.0, true)


func ucret(bolge: String) -> int:
	return 0 if bolge == "sessiz_vadi" or baska_yol(bolge) else 1


func _harita_ciz() -> void:
	izgara.queue_redraw()
	var y := b("arcY")
	var can := int(o.envanter.get("benzin", 0))
	depo_l.text = "Depo: %d/%d yol  ·  Çantada %d bidon" % [y, DEPO, can]
	doldur_b.visible = can > 0 and y < DEPO
	var gider := false
	if secili < 0:
		bilgi.text = "Haritadan bir bölgeye dokun."
	else:
		var ad0: String = Oturum.BOLGELER[secili][0]
		var n: String = HARITA.AD[secili]
		if ad0 in GIZLI and engel(ad0) != "" and ad0 != o.bolge:
			n = "Bilinmeyen yer"
		var e := engel(ad0)
		if ad0 == o.bolge:
			bilgi.text = "%s: şu an buradasın." % n
		elif e != "":
			bilgi.text = "%s: %s" % [n, e]
		elif y < ucret(ad0):
			bilgi.text = "%s için benzin yok. Araba ve kamyonları ara, bidon çıkar. Vadiye benzinsiz de dönebilirsin." % n
		else:
			bilgi.text = "%s · %s" % [n, ILK_YAZI.get(ad0, "")] if baska_yol(ad0) else "%s · %s" % [n, "1 yol benzin harcar." if ucret(ad0) > 0 else "Dönüş için benzin gerekmez."]
			if YAN_ACIK.has(ad0):
				bilgi.text += "\n" + YAN_ACIK[ad0]
			gider = true
	git_b.disabled = not gider
	git_b.modulate = Color.WHITE if gider else Color(0.6, 0.6, 0.6)


func _doldur() -> void:
	var n := mini(int(o.envanter.get("benzin", 0)), DEPO - b("arcY"))
	if n <= 0:
		return
	o.envanter["benzin"] = int(o.envanter["benzin"]) - n
	if int(o.envanter["benzin"]) <= 0:
		o.envanter.erase("benzin")
	o._bayrak["arcY"] = b("arcY") + n
	Ses.cal("drink", 0.9)
	_harita_ciz()


# ------------------------------------------------------------ yolculuk
func _perde_kur() -> void:
	perde = ColorRect.new()
	perde.color = Color(0.03, 0.025, 0.02, 0.0)
	perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	perde.visible = false
	add_child(perde)
	perde_l = UI.etiket("", 18, UI.AH_YAZI, 800)
	perde_l.set_anchors_preset(Control.PRESET_FULL_RECT)
	perde_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	perde_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	perde.add_child(perde_l)


func _yola_cik() -> void:
	if mesgul or secili < 0:
		return
	var ad0: String = Oturum.BOLGELER[secili][0]
	var ilk: bool = baska_yol(ad0)      # ilk gidiş kamyonetle değil: sal, traktör, motor…
	if ad0 == o.bolge or engel(ad0) != "" or b("arcY") < ucret(ad0):
		return
	mesgul = true
	harita.visible = false
	perde.visible = true
	perde.mouse_filter = Control.MOUSE_FILTER_STOP
	o.oyuncu.visible = false
	o.golge.visible = false
	gider_mi = true
	if ilk:
		_ses_kur()
		var ti := create_tween()
		ti.tween_property(perde, "color:a", 1.0, 0.7)
		await ti.finished
	else:
		_cal("arac_mars")
		await _bekle(1.9)
		_cal("arac_motor", true)
		var tw := create_tween()
		tw.tween_method(_sur, 0.0, 1.0, 2.0)
		tw.parallel().tween_property(perde, "color:a", 1.0, 0.9).set_delay(1.1)
		tw.parallel().tween_property(_ses, "pitch_scale", 1.7, 2.0)
		await tw.finished
	o.kaydet()   # konum eski bölgede kalsın: indirme başarısızsa bir şey kaybolmaz
	var gercek := ad0
	if ad0 == "hapishane" and not o._bayrak.has("krt_bitti") and int(o.gorev.get("hapishane:kemal", 0)) == 0 and not o._bayrak.has("kemal"):
		ilk = false
		gercek = "kurtbeli"   # yolun ortasında Kurtbeli Gişeleri: sürü
	var ok := false
	if YOL.var_mi(gercek) and b("yol_" + gercek) == 0 and DisplayServer.get_name() != "headless":
		ok = await _yol_sahnesi(gercek, gercek)
	else:
		perde_l.text = "%s yolunda…" % HARITA.AD[secili]
		ok = await Oturum.bolge_hazirla(gercek)
	if not ok:
		perde_l.text = "Bölge indirilemedi.\nİnternetini kontrol et."
		_ses.stop()
		await _bekle(2.6)
		perde_l.text = ""
		perde.visible = false
		perde.color.a = 0.0
		_sur(0.0)
		o.oyuncu.visible = true
		o.golge.visible = true
		mesgul = false
		gider_mi = false
		kapat()
		return
	if not ilk:
		o._bayrak["arcY"] = b("arcY") - ucret(ad0)
	o.kaydet()
	var tw2 := create_tween()
	tw2.tween_property(_ses, "volume_db", -40.0, 0.5)
	await tw2.finished
	var j = JSON.parse_string(FileAccess.get_file_as_string("res://veri/" + gercek + ".json"))
	ad0 = gercek
	Oturum.arac_gelis = true
	if ilk:
		o._bayrak["yol_" + ad0] = 1
		o._bayrak["tasG"] = ad0
		o.kaydet()
	get_tree().paused = false
	o._bolge_yukle(ad0, float(j.start.x), float(j.start.z), 0.0, 1.0)


## İlk gidişte yol sahnesi; bölge o oynarken iner
func _yol_sahnesi(ad0: String, inecek: String) -> bool:
	if not await Oturum.ek_hazirla():
		perde_l.text = "Bölge indirilemedi.\nİnternetini kontrol et."
		return false
	_ses.stop()
	perde_l.text = ""
	var y = MOTOR.new() if ad0 == "panematikos" else (SAL.new() if ad0 == "degirmendere" else YOL.new())
	y.kur(o, ad0)
	var son := [false]
	var indir := func() -> void:
		son[0] = await Oturum.bolge_hazirla(inecek)
		y.hazir = true
	indir.call()
	await y.bitti
	y.queue_free()
	if son[0]:
		o._bayrak["yol_" + ad0] = 1
		perde_l.text = ""
	else:
		perde_l.text = "Bölge indirilemedi.\nİnternetini kontrol et."
	return son[0]


func _sur(u: float) -> void:
	model.position.x = x + u * u * 9.0
	model.position.y = absf(sin(u * 26.0)) * 0.03 * minf(1.0, u * 4.0)
	for i in 4:
		model.get_node("teker%d" % i).rotation.z = -u * u * 9.0 / 0.375


func _process(_dt: float) -> void:
	if var_mi and not _acildi and _aranir():
		_parca_ac()
	if mesgul and perde != null and perde.color.a > 0.95 and Oturum.indirme != null:
		var t: int = Oturum.indirme.get_body_size()
		var y: int = Oturum.indirme.get_downloaded_bytes()
		if t > 0:
			perde_l.text = "%s yolunda…\n%%%d" % [HARITA.AD[secili], int(y * 100.0 / t)]


func _gelis() -> void:
	o._baslangic_duzelt()
	for dz in [1.6, 2.1, -1.6, -2.1]:
		if o.bos_mu(x - 0.3, z + dz, 0.3):
			o.px = x - 0.3
			o.pz = z + dz
			break
	o.cam_x = o.px
	o.cam_z = o.pz
	o._gorunurluk(true)
	perde.visible = true
	perde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	perde.color.a = 1.0
	if o._bayrak.has("tasG"):      # başka taşıtla geldi; kamyoneti biri getirmiş
		o._bayrak.erase("tasG")
		var tg := create_tween()
		tg.tween_interval(0.3)
		tg.tween_property(perde, "color:a", 0.0, 1.1)
		tg.tween_callback(func() -> void: perde.visible = false)
		o.hud.duyur(ad(o.bolge), str(YOL.GETIREN.get(o.bolge, "Kamyonet burada seni bekliyor.")), 4.6)
		return
	var boy := _bos_yol()
	if DisplayServer.get_name() == "headless" or boy < 2.5:
		var tw := create_tween()
		tw.tween_interval(0.3)
		tw.tween_property(perde, "color:a", 0.0, 1.1)
		tw.tween_callback(func() -> void: perde.visible = false)
		o.hud.duyur(ad(o.bolge), "Kamyonet burada seni bekliyor.", 3.6)
		return
	# kamyonet yoldan gelip durur, sonra oyuncu iner
	mesgul = true
	gider_mi = true
	perde.mouse_filter = Control.MOUSE_FILTER_STOP
	var gz: bool = Oturum.gorunmez
	Oturum.gorunmez = true
	o.oyuncu.visible = false
	o.golge.visible = false
	_yanas(0.0, boy)
	_cal("arac_motor", true)
	_ses.pitch_scale = 1.35
	var tw := create_tween()
	tw.tween_interval(0.35)
	tw.tween_property(perde, "color:a", 0.0, 0.7)
	tw.parallel().tween_method(_yanas.bind(boy), 0.0, 1.0, 1.0 + boy * 0.16)
	tw.parallel().tween_property(_ses, "pitch_scale", 0.85, 1.0 + boy * 0.16)
	await tw.finished
	var ts := create_tween()
	ts.tween_property(_ses, "volume_db", -40.0, 0.5)
	await _bekle(0.45)
	Ses.cal("agirKapi", 0.6)
	await _bekle(0.25)
	o.oyuncu.visible = true
	o.golge.visible = true
	Oturum.gorunmez = gz
	perde.visible = false
	mesgul = false
	gider_mi = false
	o.hud.duyur(ad(o.bolge), "Kamyonet burada seni bekliyor.", 3.6)
	await ts.finished
	_ses.stop()
	_ses.volume_db = -5.0


## Kamyonetin arkasında ne kadar boş yol var (en çok 8 birim)
func _bos_yol() -> float:
	var d := 0.0
	while d < 8.0:
		for k in [-0.8, -0.3, 0.3, 0.8]:
			var i := floori((x - 2.5 - d) * 2.0)
			var j := floori((z + k) * 2.0)
			if i < 0 or j < 0 or i >= o.R2 or j >= o.R2 or o.engel[j * o.R2 + i] != 0 or o.denizde(x - 2.5 - d, z + k):
				return d
		d += 0.5
	return d


## Yavaşlayarak park yerine yanaşır; dururken burnu hafifçe öne yatar
func _yanas(u: float, boy: float) -> void:
	var kalan := (1.0 - u) * (1.0 - u) * boy
	model.position.x = x - kalan
	model.position.y = absf(sin(kalan * 5.0)) * 0.03 * minf(1.0, kalan)
	model.rotation.z = -0.035 * smoothstep(0.55, 0.85, u) * (1.0 - smoothstep(0.88, 1.0, u))
	for i in 4:
		model.get_node("teker%d" % i).rotation.z = kalan / 0.375
