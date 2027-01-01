extends CanvasLayer
## İzlenen bot: oyunu kendi oynar (bot_izle.gd), ekranda ne yaptığı yazar; hata bulunca durup yerini gösterir, hepsini nota geçirir.
## Kökte durur, bölge değişince silinmez. Kendi kayıt yerinde (YUVA) oynar; oyuncunun kayıtlarına ve ayarlarına dokunmaz.
## Denemek için: -- --izle (--izle-oto: hata kartında beklemez, yazıp geçer)

const UI := preload("res://kodlar/ui.gd")
const HUD := preload("res://kodlar/hud.gd")
const YUVA := 9
const YOL := "user://bot_rapor.json"
const HIZLAR := [1.0, 2.0, 3.0]

var durdu := false        # kullanıcı ya da hata kartı durdurdu
var manuel := false       # oyuncu oynuyor
var hiz_i := 0
var notlar: Array = []
var sure := 0.0
var can5 := 0             # kaç kez ölecekti
var adimlar: Array = []
var oto := false
var _once_p := false
var _sus := {}            # "hata değil" denilenler ve aynı yerdeki tekrarlar
var _kart: PanelContainer
var _kart_l: Label
var _kart_y: Label
var _rapor: Control
var _durum_l: Label
var _dd: Button
var _dh: Button
var _db: Button
var _cizer: Control
var _isaret = null        # Vector3: haritada gösterilecek yer
var _eski := {}
var _log: Logger
var _t1 := 0.0
var _fps_t := 0.0
var _fps_b := {}
var _dar := {}
var _yazi_t := {}
var _acilis := 0.0
var _sira: Array = []     # kart açıkken gelenler


class Dinle extends Logger:
	var m := Mutex.new()
	var l: Array = []
	func _log_error(fn: String, dosya: String, satir: int, kod: String, neden: String, _ed: bool, tur: int, _bt: Array[ScriptBacktrace]) -> void:
		if tur != 2 and not dosya.ends_with(".gd") and not dosya.contains("variant_utility"):
			return
		m.lock()
		if l.size() < 50:
			l.append("%s (%s:%d %s)" % [neden if neden != "" else kod, dosya.get_file(), satir, fn])
		m.unlock()
	func al() -> Array:
		m.lock()
		var r := l
		l = []
		m.unlock()
		return r


static func calisan() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node_or_null("Izle")


## Sıfırdan yeni oyun açıp botu oturtur
static func baslat() -> void:
	var kok := (Engine.get_main_loop() as SceneTree).root
	if kok.has_node("Izle"):
		return
	var n: CanvasLayer = load("res://kodlar/izle.gd").new()
	n.name = "Izle"
	kok.add_child(n)
	n._ac()


func _ac() -> void:
	for k in ["yuva", "ad", "cins", "meslek_i", "cilt_i", "sac_i", "god", "gorunmez", "hizli", "sinirsiz_enerji", "giris", "devam", "bolge_ad", "nobet", "ogretici", "tur_n"]:
		_eski[k] = Oturum.get(k)
	_eski["ayar"] = Oturum.ayar.duplicate(true)
	Oturum.bot_izle = true
	Oturum.yuva = YUVA
	Oturum.kayit_sil(YUVA)
	Oturum.ad = "Bot"
	Oturum.cins = ["m", "f"].pick_random()
	Oturum.meslek_i = randi() % Oturum.MESLEKLER.size()
	for k in ["god", "gorunmez", "hizli", "sinirsiz_enerji", "nobet", "ogretici", "devam"]:
		Oturum.set(k, false)
	Oturum.tur_n = 0
	Oturum.giris = true
	Oturum.bolge_ad = ""
	get_tree().paused = false
	adim("Yeni oyun: %s" % Oturum.meslek().n)
	get_tree().change_scene_to_file("res://sahneler/oyun.tscn")


func _init() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	oto = "--izle-oto" in OS.get_cmdline_user_args()
	_log = Dinle.new()
	OS.add_logger(_log)
	_cizer = Control.new()
	_cizer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cizer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cizer.draw.connect(_ciz)
	add_child(_cizer)
	var v := VBoxContainer.new()
	v.position = Vector2(6, 236)
	v.add_theme_constant_override("separation", 5)
	add_child(v)
	_dd = _kucuk(v, "DUR", func() -> void: _devam() if durdu else _dur_())
	_dh = _kucuk(v, "1x", func() -> void:
		hiz_i = (hiz_i + 1) % HIZLAR.size()
		_hiz())
	_db = _kucuk(v, "BEN", func() -> void: _manuel(not manuel))
	_kucuk(v, "NOT", _not_al)
	_kucuk(v, "RAPOR", rapor_ac)
	_durum_l = UI.etiket("", 12, Color("#ffe9b0"), 800)
	_durum_l.add_theme_constant_override("outline_size", 5)
	_durum_l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_durum_l.position = Vector2(8, 212)
	_durum_l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	add_child(_durum_l)
	_kart_kur()


func _kucuk(kap: Control, yazi: String, f: Callable) -> Button:
	var b := UI.dugme(yazi, false, 36, 11)
	b.custom_minimum_size = Vector2(56, 36)
	b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	b.pressed.connect(f)
	kap.add_child(b)
	return b


func oyun() -> Node:
	var s := get_tree().current_scene
	return s if s != null and s.get("zombi_yon") != null and s.get("inis_yon") != null else null


# ------------------------------------------------------------ durdurma, hız, elle oynama
func _dur_() -> void:
	if durdu:
		return
	durdu = true
	_once_p = get_tree().paused
	get_tree().paused = true
	_dd.text = "DEVAM"


func _devam() -> void:
	if not durdu:
		return
	durdu = false
	_isaret = null
	_kart.visible = false
	get_tree().paused = _once_p
	_dd.text = "DUR"
	if not _sira.is_empty():
		var s: Array = _sira.pop_front()
		_goster(s[0], s[1])


func _hiz() -> void:
	Engine.time_scale = 1.0 if manuel else HIZLAR[hiz_i]
	_dh.text = "%dx" % int(HIZLAR[hiz_i])


func _manuel(ac: bool) -> void:
	manuel = ac
	_db.text = "BOT" if manuel else "BEN"
	_hiz()
	_sira = []
	_devam()
	var o := oyun()
	if o != null:
		o.joy_dx = 0.0
		o.joy_dy = 0.0
		o.kosuyor = false
	adim("Sen oynuyorsun, bitince BOT'a bas" if manuel else "Bot devraldı")


# ------------------------------------------------------------ notlar
func adim(s: String) -> void:
	_durum_l.text = s.left(54)
	if adimlar.is_empty() or adimlar[-1] != s:
		adimlar.append(s)
		if adimlar.size() > 8:
			adimlar.pop_front()
		if oto:
			print("IZLE %s %s" % [_saat(sure), s])


func _saat(s: float) -> String:
	return "%02d:%02d" % [int(s) / 60, int(s) % 60]


func _kayit(kim: String, yazi: String, yer = null) -> Dictionary:
	var o := oyun()
	var n := {"kim": kim, "yazi": yazi, "sure": _saat(sure), "bolge": "?", "x": 0.0, "z": 0.0, "gorev": "-", "gun": 0, "adim": adimlar.slice(-5)}
	if o != null:
		n.bolge = o.bolge + (" (bina içi)" if o.ic else "")
		n.x = snappedf(o.px, 0.1)
		n.z = snappedf(o.pz, 0.1)
		n.gun = o.gun
		n.gorev = str(o.ana_gorev().get("t", "-"))
		n["can"] = int(o.can)
		n["saat"] = snappedf(o.tod, 0.01)
		n["alet"] = str(o.alet().id)
	if yer is Vector3:
		n["hedef"] = [snappedf(yer.x, 0.1), snappedf(yer.z, 0.1)]
	notlar.append(n)
	_sakla()
	return n


func _sakla() -> void:
	var f := FileAccess.open(YOL, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"surum": str(Engine.get_meta("surum", "?")), "sure": sure, "can5": can5, "notlar": notlar}))
		f.close()


## Bot ya da denetim bir sorun buldu. tur: aynı türden susturmak için anahtar
func hata(yazi: String, yer = null, tur := "") -> void:
	var o := oyun()
	var k := tur if tur != "" else yazi
	var ky := k + "@" + (str(o.bolge) if o != null else "")
	if _sus.has(k) or _sus.has(ky):
		return
	_sus[ky] = 1      # aynı hata aynı bölgede bir kez durdursun
	var n := _kayit("BOT", yazi, yer)
	n["tur"] = k
	if oto:
		print("IZLE HATA %s [%s %.1f,%.1f] %s %s" % [n.sure, n.bolge, n.x, n.z, yazi, str(n.get("hedef", ""))])
		return
	if durdu or manuel:
		if not manuel:
			_sira.append([n, yer])
		return
	_goster(n, yer)


func _goster(n: Dictionary, yer) -> void:
	_dur_()
	_isaret = yer
	var o := oyun()
	if yer == null and o != null:
		_isaret = Vector3(o.px, 0.9, o.pz)
	_kart.set_meta("n", n)
	_kart_l.text = n.yazi
	_kart_y.text = "%s · %s (%.0f, %.0f) · %s" % [n.sure, _bolge_ad(n.bolge), n.x, n.z, n.gorev]
	_kart.visible = true


func _bolge_ad(b: String) -> String:
	if b.begins_with("inis"):
		return "İniş alanı"
	return Oturum.bolge_baslik(b.get_slice(" ", 0))


func _kart_kur() -> void:
	_kart = UI.panel(Color(0.1, 0.08, 0.06, 0.97))
	_kart.anchor_right = 1.0
	_kart.anchor_top = 1.0
	_kart.anchor_bottom = 1.0
	_kart.offset_left = 10
	_kart.offset_right = -10
	_kart.offset_top = -232
	_kart.offset_bottom = -14
	_kart.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_kart.visible = false
	add_child(_kart)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	_kart.add_child(v)
	v.add_child(UI.etiket("Bot bir hata buldu", 15, Color("#ff8a5c"), 900))
	_kart_l = UI.etiket("", 14, UI.KREM, 700)
	_kart_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_kart_l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	v.add_child(_kart_l)
	_kart_y = UI.etiket("", 11, Color("#b7a888"), 700)
	_kart_y.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_kart_y.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	v.add_child(_kart_y)
	for satir in [[["Devam et", true, _devam], ["Hata değil", false, _degil]], [["Yanına not yaz", false, _kart_not], ["Ben oynayayım", false, func() -> void: _manuel(true)]]]:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 7)
		for d in satir:
			var b := UI.dugme(d[0], d[1], 42, 13)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.pressed.connect(d[2])
			h.add_child(b)
		v.add_child(h)


func _degil() -> void:
	var n: Dictionary = _kart.get_meta("n")
	_sus[str(n.get("tur", n.yazi))] = 1
	notlar.erase(n)
	_sakla()
	_devam()


func _kart_not() -> void:
	_sor("Bu hata için notun", func(t: String) -> void:
		var n: Dictionary = _kart.get_meta("n")
		n["not"] = t
		_sakla()
		_kart_y.text += "\nNotun: " + t)


func _not_al() -> void:
	var acikti := durdu
	_dur_()
	_sor("Ne gördün?", func(t: String) -> void:
		_kayit("SEN", t)
		_durum_l.text = "Notun yazıldı (%d)" % notlar.size()
		if not acikti:
			_devam(), func() -> void:
		if not acikti:
			_devam())


## Yazı iste: tarayıcıda kendi kutusuyla (telefonda klavye ancak öyle açılıyor)
func _sor(baslik: String, tamam: Callable, vazgec := Callable()) -> void:
	if OS.has_feature("web"):
		var r = JavaScriptBridge.eval("window.prompt(%s)" % JSON.stringify(baslik), true)
		if r != null and str(r).strip_edges() != "":
			tamam.call(str(r).strip_edges())
		elif vazgec.is_valid():
			vazgec.call()
		return
	var p := ConfirmationDialog.new()
	p.title = baslik
	var e := LineEdit.new()
	e.custom_minimum_size.x = 300
	p.add_child(e)
	p.confirmed.connect(func() -> void:
		if e.text.strip_edges() != "":
			tamam.call(e.text.strip_edges())
		elif vazgec.is_valid():
			vazgec.call()
		p.queue_free())
	p.canceled.connect(func() -> void:
		if vazgec.is_valid():
			vazgec.call()
		p.queue_free())
	add_child(p)
	p.popup_centered()


# ------------------------------------------------------------ rapor
static func rapor_metni(d: Dictionary) -> String:
	var s := "MAHALLE Z BOT RAPORU\nSürüm %s · oynanan süre %d dk · bot %d kez ölecekti\n" % [d.get("surum", "?"), int(float(d.get("sure", 0.0)) / 60.0), int(d.get("can5", 0))]
	if OS.has_feature("web"):
		s += "Cihaz: " + str(JavaScriptBridge.eval("navigator.userAgent + ' ' + innerWidth + 'x' + innerHeight", true)) + "\n"
	var i := 0
	for n in d.get("notlar", []):
		i += 1
		s += "\n%d) [%s] %s\n   %s · %s (%s, %s)%s · gün %d saat %s · can %s · elde %s\n   görev: %s\n" % [i, n.kim, n.yazi, n.sure, n.bolge, n.x, n.z, (" hedef " + str(n.hedef)) if n.has("hedef") else "", int(n.gun), n.get("saat", "-"), n.get("can", "-"), n.get("alet", "-"), n.gorev]
		if n.has("not"):
			s += "   not: %s\n" % n["not"]
		if n.has("ek"):
			s += "   ayrıntı: %s\n" % n.ek
		if not n.adim.is_empty():
			s += "   önce: %s\n" % " > ".join(PackedStringArray(n.adim))
	if i == 0:
		s += "\nHenüz not yok.\n"
	return s


func rapor_ac() -> void:
	if is_instance_valid(_rapor):
		return
	var acikti := durdu
	_dur_()
	_sakla()
	_rapor = rapor_ekrani(self, {"surum": str(Engine.get_meta("surum", "?")), "sure": sure, "can5": can5, "notlar": notlar}, func() -> void:
		if not acikti:
			_devam(), bitir)


## Son raporu gösteren ekran (bot kapalıyken admin panelinden de açılır)
static func rapor_ekrani(kap: Node, d: Dictionary, kapandi: Callable, bitir_f := Callable()) -> Control:
	var z := ColorRect.new()
	z.color = Color(0.05, 0.04, 0.03, 0.96)
	z.set_anchors_preset(Control.PRESET_FULL_RECT)
	z.process_mode = Node.PROCESS_MODE_ALWAYS
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	for q in [["left", 14], ["right", 14], ["top", 44], ["bottom", 20]]:
		m.add_theme_constant_override("margin_" + q[0], q[1])
	z.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	m.add_child(v)
	v.add_child(UI.etiket("Bot raporu: %d not" % d.get("notlar", []).size(), 20, UI.KREM, 900))
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var l := UI.etiket(rapor_metni(d), 12, Color("#e0d4b8"), 600)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	sc.add_child(l)
	v.add_child(sc)
	var k := UI.dugme("Kopyala", true, 50, 16)
	k.pressed.connect(func() -> void: kopyala(rapor_metni(d), k))
	v.add_child(k)
	var g := UI.dugme("Geri dön", false, 46, 15)
	g.pressed.connect(func() -> void:
		z.queue_free()
		kapandi.call())
	v.add_child(g)
	if bitir_f.is_valid():
		var b := UI.dugme("Botu kapat, menüye dön", false, 46, 15)
		b.pressed.connect(bitir_f)
		v.add_child(b)
	kap.add_child(z)
	return z


static func son_rapor() -> Dictionary:
	if not FileAccess.file_exists(YOL):
		return {"notlar": []}
	var j := JSON.new()
	return j.data if j.parse(FileAccess.get_file_as_string(YOL)) == OK and j.data is Dictionary else {"notlar": []}


## Tarayıcıda kopyalama ancak sayfanın kendi düğmesine dokununca çalışıyor (iPhone): üstte küçük bir kutu açılır
static func kopyala(t: String, d: Button) -> void:
	if not OS.has_feature("web"):
		DisplayServer.clipboard_set(t)
		d.text = "Kopyalandı"
		return
	JavaScriptBridge.eval("""(function(t){
var k=document.createElement('div');k.id='mz_kop';k.style.cssText='position:fixed;inset:0;z-index:99999;background:#120d08;padding:16px;display:flex;flex-direction:column;gap:10px;font-family:sans-serif;touch-action:auto';
var a=document.createElement('textarea');a.value=t;a.readOnly=true;a.style.cssText='flex:1;background:#241a10;color:#f1e6cc;border:1px solid #6b4a24;padding:10px;font-size:13px;user-select:text;-webkit-user-select:text';
function d(y,f,r){var b=document.createElement('button');b.textContent=y;b.style.cssText='padding:14px;font-size:17px;font-weight:700;border:0;border-radius:6px;color:#1a120a;background:'+r;b.onclick=f;return b;}
var ko=d('Kopyala',function(){var bit=function(){ko.textContent='Kopyalandı, sohbete yapıştır';};
var el=function(){a.focus();a.setSelectionRange(0,t.length);try{document.execCommand('copy');bit();}catch(e){ko.textContent='Yazıya uzun basıp kopyala';}};
if(navigator.clipboard&&navigator.clipboard.writeText){navigator.clipboard.writeText(t).then(bit,el);}else{el();}},'#e08a35');
k.appendChild(a);k.appendChild(ko);k.appendChild(d('Kapat',function(){k.remove();},'#b7a888'));
['touchstart','touchmove','touchend','mousedown','mouseup','pointerdown','pointerup','wheel','keydown'].forEach(function(e){k.addEventListener(e,function(v){v.stopPropagation();},false);});
document.body.appendChild(k);})(%s)""" % JSON.stringify(t), true)


func bitir() -> void:
	_sakla()
	OS.remove_logger(_log)
	Engine.time_scale = 1.0
	Oturum.bot_izle = false
	Oturum.kayit_sil(YUVA)
	for k in _eski:
		Oturum.set(k, _eski[k])
	get_tree().paused = false
	get_tree().change_scene_to_file("res://sahneler/menu.tscn")
	queue_free()


# ------------------------------------------------------------ gösterme
func _ciz() -> void:
	if not _isaret is Vector3:
		return
	var c := get_viewport().get_camera_3d()
	if c == null or c.is_position_behind(_isaret):
		return
	var p: Vector2 = c.unproject_position(_isaret)
	var ek := _cizer.size
	var q := Vector2(clampf(p.x, 26.0, ek.x - 26.0), clampf(p.y, 40.0, ek.y - 260.0))
	var r := 22.0 + 4.0 * sin(Time.get_ticks_msec() / 160.0)
	_cizer.draw_arc(q, r, 0.0, TAU, 32, Color(0, 0, 0, 0.7), 7.0)
	_cizer.draw_arc(q, r, 0.0, TAU, 32, Color("#ff5a3c"), 3.5)


# ------------------------------------------------------------ sürekli denetim
func _process(dt: float) -> void:
	_cizer.queue_redraw()
	for e in _log.al():
		hata("Oyun kodu hata verdi: " + e, null, "kod:" + e)
	var o := oyun()
	if o == null or durdu:
		_acilis = 0.0
		return
	var g := minf(dt, 0.05)
	_acilis += g
	sure += g
	if _acilis < 5.0 or get_tree().paused:
		return
	# kasma: gerçek kare hızı
	var ger := dt / maxf(0.1, Engine.time_scale)
	if ger > 0.07 and ger < 0.6:
		_fps_t += ger
		if _fps_t > 8.0 and not _fps_b.has(o.bolge) and OS.has_feature("web"):
			_fps_b[o.bolge] = 1
			hata("Oyun kasıyor: saniyede %d kare. Çevrede %d zombi, %d ceset, %d yer eşyası var." % [Engine.get_frames_per_second(), o.zombi_yon.liste.size(), o.zombi_yon.olenler.size(), o.toplananlar.filter(func(p): return p.alive).size()], null, "kasma")
	else:
		_fps_t = maxf(0.0, _fps_t - ger * 0.5)
	_t1 += g
	if _t1 < 1.0:
		return
	_t1 = 0.0
	_duvar(o)
	_yazi_tara()


## Duvarın, taşın içinde duran insan ve zombi
func _duvar(o: Node) -> void:
	if o.ic or o.kilit:
		return
	var l: Array = []
	for q in o.zombi_yon.liste:
		if q.hp > 0.0:
			l.append(["Zombi" if not q.has("insan") else "Düşman", q.x, q.z, q])
	for n in o.npc_yon.liste:
		if n.x > 0.0 and is_instance_valid(n.node) and n.node.visible and not n.node.sandalye and n.node.otur <= 0.05 and not (n.has("gl") and n.gl.get("otur", false)):      # bankta, kütükte oturan sayılmaz
			l.append([str(n.ad), n.x, n.z, n])
	var simdi := {}
	for e in l:
		if Vector2(e[1] - o.px, e[2] - o.pz).length() > 8.0 or o.bos_mu(e[1], e[2], 0.06):
			continue
		var a := "%s_%d_%d" % [e[0], int(e[1] * 2.0), int(e[2] * 2.0)]
		simdi[a] = int(_dar.get(a, 0)) + 1
		if simdi[a] == 5:
			hata("%s bir engelin içinde duruyor." % e[0], Vector3(e[1], 0.9, e[2]), "duvar:%s:%d:%d" % [e[0], int(e[1]), int(e[2])])
	_dar = simdi


## Ekranın yanından taşan yazı ve düğmeler
func _yazi_tara() -> void:
	var W := get_viewport().get_visible_rect().size.x
	var simdi := {}
	for c in get_tree().root.find_children("*", "Control", true, false):
		if not (c is Label or c is Button) or c.text.strip_edges() == "" or not c.is_visible_in_tree() or is_ancestor_of(c):
			continue
		var r: Rect2 = c.get_global_rect()
		if r.size.x < 4.0 or r.end.x <= 4.0 or r.position.x >= W - 4.0 or (r.position.x > -3.0 and r.end.x < W + 3.0):
			continue
		if c is Label and c.get_minimum_size().x <= 1.0 and c.autowrap_mode == TextServer.AUTOWRAP_OFF and c.clip_text:
			continue
		var p: Node = c.get_parent()
		var kay := not c is Button      # dünyadaki ad yazıları sayılmaz: yalnız düğmeler ve panel içleri
		var q0: Node = p
		while kay and q0 != null:
			if q0 is PanelContainer or q0 is Button:
				kay = false
			q0 = q0.get_parent()
		while p != null:
			if p is ScrollContainer or (p is Control and p.clip_contents):
				kay = true
				break
			p = p.get_parent()
		if kay:
			continue
		var a: String = c.text.left(40)
		simdi[a] = int(_yazi_t.get(a, 0)) + 1
		if simdi[a] == 3:
			hata("Yazı ekrandan taşıyor: “%s”" % a, null, "yazi:" + a)
	_yazi_t = simdi
