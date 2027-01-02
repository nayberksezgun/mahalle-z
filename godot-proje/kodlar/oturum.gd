extends Node
## Oyuncunun seçimleri ve ayarlar (autoload: Oturum). Ayarlar user://ayar.cfg dosyasında saklanır.

const YOL := "user://ayar.cfg"

# web: JOBS (chars.js) + JMIN (eksi yanlar)
const MESLEKLER := [
	{"id": "itf", "n": "İtfaiyeci", "ic": "#c23b2a", "ab": "Balta Ustası", "abd": "Ağaçlardan +1 odun. Balta ağaçta daha az yıpranır.",
		"eksi": "Ağır ekipman alışkanlığı", "eksid": "Koşarken enerji %15 daha çabuk biter.",
		"story": "Eskiden yanan binalardan insanları, ağaç tepesindeki yavru kedileri kurtarıyordun. Vakit artık değişti, kendini kurtarma vakti. Eski yoldaşın ise hâlâ elinin altında gibi."},
	{"id": "dok", "n": "Doktor", "ic": "#4a9ab0", "ab": "Şifacı", "abd": "Bandaj iki kat etkili. Enerjin %7 daha az harcanır.",
		"eksi": "Kavgadan anlamaz", "eksid": "Yakın dövüş hasarı %15 az.",
		"story": "Yoğun nöbetlerin etkisi hâlâ sürüyor. Eskiden kurtardığın canların bir çoğu karşına dikilmiş durumda. Artık sarabileceğin yaraları kalmamış."},
	{"id": "ins", "n": "İnşaat Ustası", "ic": "#e0a02a", "ab": "Usta Eller", "abd": "İnşaat ve üretim malzemeleri %25 daha ucuz.",
		"eksi": "Gürültücü", "eksid": "İnşa ve tamir 2 kat ses çıkarır.",
		"story": "Eskiden insanların yaşayabileceği alanlar inşa ediyordun. Artık onları uzak tutmak için kendi alanını inşa etmek zorundasın."},
	{"id": "ask", "n": "Asker", "ic": "#5a6a3c", "ab": "Savaşçı", "abd": "Silah hasarı %25, maksimum can +25 artar.",
		"eksi": "İştahlı", "eksid": "Açlık %15 daha hızlı düşer.",
		"story": "Savaşın ön saflarında yer aldın, ne kadar korkunç olabileceğini çok iyi biliyorsun. Disiplinin ve soğukkanlılığının seni buradan kurtaracağını biliyorsun."},
	{"id": "cif", "n": "Çiftçi", "ic": "#b0662c", "ab": "Yeşil Parmak", "abd": "Bostan 2 kat hızlı ürün verir. Açlık ve susuzluk %15 daha yavaş azalır.",
		"eksi": "Şehir yabancısı", "eksid": "Şehirdeki sandıklardan daha az eşya çıkar.",
		"story": "Sabrın neler kazandırabileceğini çok iyi biliyorsun, seni hayatta tutacak yegâne şeyin bu olduğunu biliyorsun. Toprağı, mevsimi ve havayı okumakta üstüne yoktur."},
	{"id": "isz", "n": "İşsiz", "ic": "#7a7e82", "ab": "Sokak Zekâsı", "abd": "XP kazancı %30 artar. Zombilerin seni fark etme mesafesi %15 azalır.",
		"eksi": "Zayıf", "eksid": "Maksimum can 15 eksik.",
		"story": "Ev genci."},
]
const CILTLER := ["#f1c9a5", "#d9a47a", "#a8714a", "#6e4630"]
const SACLAR := ["#2b211c", "#6b4a2b", "#c9a35c", "#8a8a8a", "#7a2e1f"]

var ad := "Hayatta Kalan"
var cins := "m"
var meslek_i := 0
var cilt_i := 1
var sac_i := 0

var ayar := {"mus": true, "mvol": 0.7, "sfx": true, "amb": true, "svol": 1.0, "avol": 1.0, "auto": true, "sol": false, "ses": 0.8, "dg": false, "dg_oto": false, "zor": false, "tit": true}

# geliştirici paneli
var giris := false   # yeni oyun açılışı (helikopter) oynasın mı
var admin_acik := false
const ADMIN_OZET := "a1023c61b363ad3c85aa5e99c6b9778d4c2c41cf9eb93e468572316fb4b1f516"   # panel şifresinin özeti (şifrenin kendisi depoda yok)
var god := false
var bot_izle := false      # izle.gd: bot oynuyor; can 5'in altına inmez, ayarlar yazılmaz
var sinirsiz_enerji := false
var gorunmez := false
var hizli := false


# ------------------------------------------------------------ titreşim
var _tit_var := -1
var _tit_son := 0


## Cihaz titreyebiliyor mu? (iPhone tarayıcısı desteklemiyor)
func titrer_mi() -> bool:
	if _tit_var < 0:
		_tit_var = 1 if OS.has_feature("android") or OS.has_feature("ios") else 0
		if OS.has_feature("web"):
			_tit_var = 1 if bool(JavaScriptBridge.eval("!!navigator.vibrate && matchMedia('(pointer: coarse)').matches", true)) else 0
	return _tit_var == 1


## ms kadar titret; guc 0..1 (yalnız Android uygulaması şiddeti ayarlayabilir). Üst üste binenlerde uzun olan kalır.
var tit_say := 0      # test
var _tit_bit := 0
func titre(ms: int, guc := 0.6) -> void:
	if not bool(ayar.get("tit", true)):
		return
	var t := Time.get_ticks_msec()
	if t + ms <= _tit_bit or t - _tit_son < 45:
		return
	_tit_son = t
	_tit_bit = t + ms
	tit_say += 1
	if titrer_mi():
		Input.vibrate_handheld(ms, guc)


var _dilci: Translation


## Ayar "dil": 0 Türkçe, 1 İngilizce (dil.gd)
func dil_uygula() -> void:
	if int(ayar.get("dil", 0)) == 1:
		if _dilci == null:
			var d = load("res://kodlar/dil.gd").new()
			if not d.yukle():
				return
			_dilci = d
			TranslationServer.add_translation(_dilci)
		TranslationServer.set_locale("en")
	else:
		if _dilci != null:      # kalırsa motor yedek dil diye onu gösterir
			TranslationServer.remove_translation(_dilci)
			_dilci = null
		TranslationServer.set_locale("tr")


func _ready() -> void:
	ThemeDB.fallback_font = load("res://kodlar/hud.gd").yazi_tipi(700)   # yazı tipi verilmeyen yazı da oyunun yazısıyla çıksın
	yukle()
	dil_uygula()
	get_tree().node_added.connect(_kaydir_gecir)
	get_tree().root.size_changed.connect(_pencere_oran)
	_pencere_oran()


## Listeler parmak nereye basarsa bassın kaysın: kaydırma kutusunun içindeki kart ve düğmeler dokunuşu kutuya da geçirir
func _kaydir_gecir(n: Node) -> void:
	if not n is Control:
		return
	if n is ScrollContainer:
		n.scroll_deadzone = 10   # ufak titreme dokunuşu kaydırmaya çevirmesin
		return
	if n is Range or n is LineEdit or n is TextEdit or (n as Control).mouse_filter != Control.MOUSE_FILTER_STOP:
		return
	var u := n.get_parent()
	while u is Control:
		if u is ScrollContainer:
			(n as Control).mouse_filter = Control.MOUSE_FILTER_PASS
			return
		u = u.get_parent()


var yatay := false
signal ekran_dondu
var _dokunmatik := -1


## Yol, uçuş, tekne sahnelerinin kamerası dikey ekrana göre kuruldu: yan ekranda yüksekliği esas al, biraz genişlet
func kamera_oran(c: Camera3D, fov: float) -> void:
	c.keep_aspect = Camera3D.KEEP_HEIGHT if yatay else Camera3D.KEEP_WIDTH
	c.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(fov) * 0.5) * 1.42)) if yatay else fov


## Ortadan bağlı uzun panel yan ekrana sığsın: üst ve alt kenarı ekrana çeker
func panel_sigdir(p: Control, ust: float, alt: float) -> void:
	var f := func() -> void:
		if is_instance_valid(p):
			p.offset_top = ust if not yatay else -200.0
			p.offset_bottom = alt if not yatay else 200.0
	dondukce(p, f)


## f'yi şimdi ve ekran her döndüğünde çağırır; k sahneden çıkınca bırakır
func dondukce(k: Node, f: Callable) -> void:
	f.call()
	ekran_dondu.connect(f)
	k.tree_exiting.connect(func() -> void: ekran_dondu.disconnect(f), CONNECT_ONE_SHOT)


## Yan ekranda yatay düzen: ayar "ekran" 0 kendiliğinden (yalnız telefon ve tablet), 1 hep dikey, 2 bilgisayarda da yatay
func yatay_olur() -> bool:
	var e := int(ayar.get("ekran", 0))
	if e == 1:
		return false
	if e == 2 or OS.has_environment("MZ_YATAY"):
		return true
	if _dokunmatik < 0:
		_dokunmatik = 1 if OS.has_feature("mobile") or (OS.has_feature("web") and bool(JavaScriptBridge.eval("matchMedia('(pointer: coarse)').matches && !matchMedia('(pointer: fine)').matches", true))) else 0
	return _dokunmatik == 1


## Geniş ekranda (PC) telefon sütunu gibi ortada dar göster (web ile aynı); telefonda tam ekran.
func _pencere_oran() -> void:
	var once := yatay
	_oran_uygula()
	if once != yatay:
		ekran_dondu.emit()


func _oran_uygula() -> void:
	var w := get_tree().root
	var s := Vector2(w.size)
	if s.y <= 0.0:
		return
	yatay = s.x / s.y > 1.15 and yatay_olur()
	if yatay:      # telefon yan çevrilince: solda çubuk, sağda düğmeler
		w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		w.content_scale_size = Vector2i(844, 420)
	elif s.x / s.y > 0.62:
		w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
		w.content_scale_size = Vector2i(430, 844)
	else:
		w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		w.content_scale_size = Vector2i(390, 844)


## Ayarlardaki zorluk "Gerçekçi" mi
func gercekci() -> bool:
	return bool(ayar.get("zor", false))


func meslek() -> Dictionary:
	return MESLEKLER[meslek_i]


func meslek_id() -> String:
	return MESLEKLER[meslek_i].id


func admin_dene(sifre: String) -> bool:
	if ("mahalle-z:" + sifre.strip_edges().to_lower()).sha256_text() != ADMIN_OZET:
		return false
	admin_acik = true
	kaydet()
	return true


func yukle() -> void:
	var c := ConfigFile.new()
	if c.load(YOL) != OK:
		return
	for k in ayar.keys():
		ayar[k] = c.get_value("ayar", k, ayar[k])
	for k in (c.get_section_keys("ayar") if c.has_section("ayar") else PackedStringArray()):      # sonradan eklenen ayarlar (dil, ekran)
		ayar[k] = c.get_value("ayar", k)
	admin_acik = str(c.get_value("admin", "anahtar", "")) == ADMIN_OZET
	yuva = clampi(int(c.get_value("kayit", "yuva", 1)), 1, YUVA)


func kaydet() -> void:
	if bot_izle:
		return
	var c := ConfigFile.new()
	for k in ayar.keys():
		c.set_value("ayar", k, ayar[k])
	c.set_value("admin", "anahtar", ADMIN_OZET if admin_acik else "")
	c.set_value("kayit", "yuva", yuva)
	c.save(YOL)


# ---- kayıt (oyun ilerlemesi) ----
const YUVA := 3          # kayıt yeri sayısı
var yuva := 1            # şu an oynanan kayıt yeri
var kayit_kilit := false # yedek yüklendi: çalışan oyun üstüne yazmasın (menü açar)
var nobet := false      # bitmeyen mod (nobet.gd): kayıt yazılmaz
var ogretici := false   # öğretici alanı (kayıt yazılmaz)
var tur_n := 0             # ikinci oyun: kaçıncı tur (menüden), 0 = normal yeni oyun
var tur_esya := ""         # yanında getirdiği eşya (TUR_ESYA)
const TUR_ESYA := {"satir": ["Kasabın satırı", "Canı azalan zombiyi tek vuruşta indirir."], "canta": ["Büyük sırt çantası", "35 göz fazladan yer."], "yelek": ["Deri ceket ve ilk yardım", "Daha az hasar, iki ilk yardım çantası."]}
var devam := false   # menüden "Devam et" ile açıldı


func kayit_yolu(y := 0) -> String:
	y = yuva if y <= 0 else y
	return "user://kayit.json" if y == 1 else "user://kayit_%d.json" % y


func kayit_var(y := 0) -> bool:
	return FileAccess.file_exists(kayit_yolu(y)) or FileAccess.file_exists(kayit_yolu(y) + ".yedek")


func _json_oku(yol: String) -> Dictionary:
	if not FileAccess.file_exists(yol):
		return {}
	var j := JSON.new()
	return j.data if j.parse(FileAccess.get_file_as_string(yol)) == OK and j.data is Dictionary else {}


## Kayıt bozuksa bir önceki oyun gününün yedeği okunur
func kayit_oku(y := 0) -> Dictionary:
	var d := _json_oku(kayit_yolu(y))
	return d if not d.is_empty() else _json_oku(kayit_yolu(y) + ".yedek")


func kayit_yaz(d: Dictionary, y := 0) -> bool:
	var yol := kayit_yolu(y)
	var eski := _json_oku(yol)
	if not eski.is_empty() and int(eski.get("gun", 0)) != int(d.get("gun", 0)):   # her oyun günü bir yedek
		var g := FileAccess.open(yol + ".yedek", FileAccess.WRITE)
		if g:
			g.store_string(JSON.stringify(eski))
			g.close()
	var f := FileAccess.open(yol, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(d))
	f.close()
	return true


func kayit_sil(y := 0) -> void:
	for yol in [kayit_yolu(y), kayit_yolu(y) + ".yedek"]:
		if FileAccess.file_exists(yol):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(yol))


## İlk boş kayıt yeri; hepsi doluysa 0
func bos_yuva() -> int:
	for y in range(1, YUVA + 1):
		if not kayit_var(y):
			return y
	return 0


## Devam et: karakter bilgilerini kayıttan yükle
func kayit_profil() -> bool:
	var d := kayit_oku()
	if d.is_empty():
		return false
	ad = d.get("ad", ad)
	cins = d.get("cins", cins)
	meslek_i = int(d.get("meslek_i", meslek_i))
	cilt_i = int(d.get("cilt_i", cilt_i))
	sac_i = int(d.get("sac_i", sac_i))
	devam = true
	giris = false
	return true


func tam_ekran(ac: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if ac else DisplayServer.WINDOW_MODE_WINDOWED)


# ---- bölgeler (haritadaki 4x4 ızgara; her bölge ayrı pakette, gerektiğinde indirilir) ----
const BOLGELER := {5: ["burgaz", 192], 9: ["hapishane", 172], 0: ["sisli_koru", 174], 1: ["kurt_deresi", 180], 2: ["fabrika", 148], 3: ["panematikos", 128], 10: ["belediye", 160], 12: ["yesilkoy", 136], 4: ["karanlik_koru", 182], 6: ["sessiz_vadi", 136], 7: ["korkuteli", 176], 8: ["camlibel", 144], 11: ["yaban_tepe", 156], 13: ["degirmendere", 172], 14: ["sarikaya", 146], 15: ["sarnic", 164]}
const YAN := ["sisli_koru", "kurt_deresi", "belediye", "yesilkoy", "karanlik_koru", "camlibel", "yaban_tepe", "degirmendere", "sarikaya", "sarnic"]   # hikâyede geçmeyen bölgeler (uretim-araclari/yan_harita.py)
const PCK_SURUM := "29"
var bolge_ad := ""          # devam ederken / geçişte açılacak bölge ("" = Sessiz Vadi)
var _pck_yuklu := {}
var arac_gelis := false      # kamyonetle yeni gelindi
var indirme: HTTPRequest    # süren bölge indirmesi (yüzde göstermek için)


## Üstü kapalı bölgeler: gece gündüz, yağmur, yaban hayvanı yok
func kapali(ad: String) -> bool:
	return ad.begins_with("hapis_") or ad == "tesis"


func bolge_hazir(ad: String) -> bool:
	if ad == "sessiz_vadi":      # ilk indirme küçülsün diye ayrı pakette; menüde arka planda iner
		return ResourceLoader.exists("res://varliklar/vadi.glb")
	return ad == "inis" or ((ad in YAN or ad in ["kurtbeli", "burgaz", "tesis", "korkuteli", "fabrika", "panematikos", "hapishane"]) and FileAccess.file_exists("res://veri/%s.json" % ad)) or (ad.begins_with("hapis_") and FileAccess.file_exists("res://veri/%s.json" % ad)) or _pck_yuklu.has(ad)


## Bölge paketini indirip yükler. Başarılıysa true.
## Yükleme perdesini açar (ekrana gelmesi için iki kare bekler). Bot ve testlerde açılmaz.
var perde: CanvasLayer


func perde_ac(baslik: String) -> void:
	if DisplayServer.get_name() == "headless" or is_instance_valid(perde):
		return
	perde = load("res://kodlar/gecis.gd").new()
	perde.set_meta("eski", get_tree().current_scene)
	add_child(perde)
	perde.kur(baslik)
	await get_tree().create_timer(0.22, true).timeout


func perde_kapat() -> void:
	if is_instance_valid(perde):
		perde.kapat()


## Bölgenin ekranda yazan adı
func bolge_baslik(ad0: String) -> String:
	if ad0 == "ogretici":
		return "Öğretici"
	if ad0.begins_with("hapis"):
		return "Hapishane"
	for k in BOLGELER:
		if BOLGELER[k][0] == ad0:
			return load("res://kodlar/harita.gd").AD[int(k)]
	if ad0 == "tesis":
		return "Ana Merkez"
	if ad0 == "kurtbeli":
		return "Kurtbeli Gişeleri"
	return ad0.capitalize()


## Önceki sürümlerden kalan bölge paketleri telefonda boş yere yer tutmasın
func _eski_paketleri_sil() -> void:
	for f in DirAccess.get_files_at("user://"):
		if f.begins_with("bolge_") and f.ends_with(".pck") and not f.ends_with("_%s.pck" % PCK_SURUM):
			DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + f))


## Ek paket: ilk açılışta gerekmeyen ortak dosyalar (taşıtlar, başka bölgelerin insanları, ikinci müzikler). Menüde arka planda iner.
signal _ek_indi
var _ek_iniyor := false


func ek_hazir() -> bool:
	return ResourceLoader.exists("res://varliklar/tasit.glb")


func ek_hazirla() -> bool:
	if ek_hazir():
		return true
	if _ek_iniyor:
		await _ek_indi
		return ek_hazir()
	_ek_iniyor = true
	var ok := await _vadi_hazirla() and await _paket_al("ek")
	_ek_iniyor = false
	_ek_indi.emit()
	return ok


signal _vadi_indi
var _vadi_iniyor := false


## Sessiz Vadi paketi (şehir ve köprü modellerini başka bölgeler de kullanır)
func _vadi_hazirla() -> bool:
	if bolge_hazir("sessiz_vadi"):
		return true
	if _vadi_iniyor:
		await _vadi_indi
		return bolge_hazir("sessiz_vadi")
	_vadi_iniyor = true
	var ok := await _paket_al("sessiz_vadi") and bolge_hazir("sessiz_vadi")
	_vadi_iniyor = false
	_vadi_indi.emit()
	return ok


func bolge_hazirla(ad0: String) -> bool:
	if ad0 == "sessiz_vadi":
		return await _vadi_hazirla()
	if not ad0 in ["sessiz_vadi", "inis", "ogretici"] and not await ek_hazirla():
		return false
	if bolge_hazir(ad0):
		return true
	return await _paket_al(ad0)


const DENEME := 5
var iniyor := 0             # süren paket işi sayısı (yükleme perdesi bu sırada kapanmaz)
var indirme_deneme := 0     # kaçıncı kez yeniden deneniyor (0 = ilk)
var _alinan := {}           # aynı paketi iki yer birden istemesin
signal _paket_bitti(ad: String)


## Paket dosyası baştan sona sağlam mı? Yarım inen dosyayı motor hata vermeden "yükledi" sayıyor, o yüzden dizinini kendimiz okuyoruz.
static func paket_tam(yol: String) -> bool:
	var f := FileAccess.open(yol, FileAccess.READ)
	if f == null:
		return false
	var boy := f.get_length()
	if boy < 128 or f.get_buffer(4).get_string_from_ascii() != "GDPC":
		return false
	f.seek(24)
	var taban := f.get_64()
	var dizin := f.get_64()
	if dizin <= 0 or dizin + 4 > boy:
		return false
	f.seek(dizin)
	var n := f.get_32()
	if n <= 0 or n > 100000:
		return false
	for i in n:
		var u := f.get_32()
		if u > 4096 or f.get_position() + u + 36 > boy:
			return false
		f.seek(f.get_position() + u)
		var bas := f.get_64()
		var uz := f.get_64()
		if taban + bas + uz > boy:
			return false
		f.seek(f.get_position() + 20)
	return true


func _paket_al(ad0: String) -> bool:
	var ad := "hapishane" if ad0.begins_with("hapis_") else ad0   # iç katlar hapishane paketinde
	if _pck_yuklu.has(ad):
		return true
	if _alinan.has(ad):
		while _alinan.has(ad):
			await _paket_bitti
		return _pck_yuklu.has(ad)
	_alinan[ad] = true
	iniyor += 1
	var ok := await _paket_al2(ad)
	iniyor -= 1
	indirme_deneme = 0
	_alinan.erase(ad)
	_paket_bitti.emit(ad)
	return ok


func _paket_al2(ad: String) -> bool:
	var yerel := "user://bolge_%s_%s.pck" % [ad, PCK_SURUM]
	_eski_paketleri_sil()
	for i in DENEME:
		if FileAccess.file_exists(yerel):
			if paket_tam(yerel) and ProjectSettings.load_resource_pack(yerel, false):
				_pck_yuklu[ad] = true
				return true
			DirAccess.remove_absolute(ProjectSettings.globalize_path(yerel))      # yarım kalmış: sil, baştan indir
		indirme_deneme = i
		if i > 0:
			await get_tree().create_timer([0.0, 0.8, 1.5, 3.0, 5.0][mini(i, 4)], true, false, true).timeout
		if not await _indir(ad, yerel, i):
			if _taban() == "":
				return false
	if FileAccess.file_exists(yerel) and paket_tam(yerel) and ProjectSettings.load_resource_pack(yerel, false):
		_pck_yuklu[ad] = true
		return true
	return false


func _taban() -> String:
	if OS.has_feature("web"):
		return str(JavaScriptBridge.eval("new URL('.', window.location.href).href"))
	return OS.get_environment("MZ_BOLGE_URL")


## Tarayıcıda indirme: GitHub paketleri gzip'li yolluyor, HTTPRequest web'de bunu açamayıp donuyor. O yüzden tarayıcının kendi indiricisi kullanılır.
const JS_INDIR := "window.mzIndir=function(u){var o=window.mzI={n:0,s:0,e:'',b:null};try{var x=o.x=new XMLHttpRequest();x.open('GET',u,true);x.responseType='arraybuffer';x.onprogress=function(e){o.n=e.loaded};x.onload=function(){if(x.status===200&&x.response&&x.response.byteLength){o.b=x.response;o.n=o.b.byteLength;o.s=1}else{o.e='http '+x.status;o.s=2}};x.onerror=function(){o.e='net';o.s=2};x.onabort=function(){o.e='iptal';o.s=2};x.send()}catch(h){o.e=String(h).slice(0,40);o.s=2}};true"
const PAKET_BOY := {"belediye": 5549736, "burgaz": 5112000, "camlibel": 1532248, "degirmendere": 3091408, "ek": 7674852, "fabrika": 4626416, "hapishane": 4831724, "karanlik_koru": 1728748, "korkuteli": 4853392, "kurt_deresi": 3050404, "kurtbeli": 6267276, "panematikos": 4136064, "sarikaya": 2180632, "sarnic": 1358044, "sessiz_vadi": 6419636, "sisli_koru": 2626004, "sualti": 5361896, "tesis": 10487584, "yaban_tepe": 1778692, "yesilkoy": 2991144}   # yalnız yükleme çubuğu için, yaklaşık olabilir
var indirme_oran := -1.0    # tarayıcı indirmesinin ilerlemesi 0..1 (-1 = inmiyor)
var indirme_hata := ""


## Süren indirmenin yüzdesi (bilinmiyorsa -1)
func yuzde() -> int:
	if indirme_oran >= 0.0:
		return int(indirme_oran * 100.0)
	if indirme != null and indirme.get_body_size() > 0:
		return int(indirme.get_downloaded_bytes() * 100.0 / indirme.get_body_size())
	return -1


func _indir_web(ad: String, yerel: String, adres: String) -> bool:
	JavaScriptBridge.eval(JS_INDIR, true)
	JavaScriptBridge.get_interface("window").mzIndir(adres)
	var o: JavaScriptObject = JavaScriptBridge.get_interface("mzI")
	if o == null:
		indirme_hata = "js"
		return false
	indirme_oran = 0.0
	var n := -1
	var hareket := Time.get_ticks_msec()
	while int(o.s) == 0:
		await get_tree().create_timer(0.1, true, false, true).timeout
		if int(o.n) != n:
			n = int(o.n)
			hareket = Time.get_ticks_msec()
		indirme_oran = clampf(float(n) / float(PAKET_BOY.get(ad, 5000000)), 0.0, 1.0)
		if Time.get_ticks_msec() - hareket > 20000:
			o.x.abort()
			break
	indirme_oran = -1.0
	if int(o.s) != 1:
		indirme_hata = str(o.e) if str(o.e) != "" else "zaman"
		return false
	var b: PackedByteArray = JavaScriptBridge.js_buffer_to_packed_byte_array(o.b)
	o.b = null
	if b.size() > 2 and b[0] == 0x1f and b[1] == 0x8b:      # bazı tarayıcılar gzip'i açmadan veriyor
		b = b.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	var gec := yerel + ".iniyor"
	var f := FileAccess.open(gec, FileAccess.WRITE)
	if f == null:
		indirme_hata = "yazma %d" % FileAccess.get_open_error()
		return false
	f.store_buffer(b)
	f.close()
	if not paket_tam(gec):
		indirme_hata = "eksik %d" % b.size()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(gec))
		return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(gec), ProjectSettings.globalize_path(yerel)) == OK


## Tek indirme denemesi. Önce geçici ada iner; tam ve sağlamsa asıl adını alır.
func _indir(ad: String, yerel: String, deneme: int) -> bool:
	var taban := _taban()
	if taban == "":
		return false
	var gec := yerel + ".iniyor"
	if FileAccess.file_exists(gec):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(gec))
	var adres := taban + ad + ".pck?v=" + PCK_SURUM
	if deneme > 0:      # tarayıcı bozuk cevabı hatırlamış olabilir
		adres += "&d=%d%d" % [deneme, Time.get_ticks_msec()]
	if OS.has_feature("web"):
		return await _indir_web(ad, yerel, adres)
	var h := HTTPRequest.new()
	h.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(h)
	h.download_file = gec
	var son := []
	h.request_completed.connect(func(r: int, kod: int, _b, _g) -> void: son.append_array([r, kod]))
	if h.request(adres) != OK:
		h.queue_free()
		return false
	indirme = h
	var bayt := -1
	var hareket := Time.get_ticks_msec()
	while son.is_empty():
		await get_tree().create_timer(0.1, true, false, true).timeout
		var b := h.get_downloaded_bytes()
		if b != bayt:
			bayt = b
			hareket = Time.get_ticks_msec()
		if Time.get_ticks_msec() - hareket > 12000:      # bağlantı donmuş (telefon uykuya geçti, tünel...)
			h.cancel_request()
			break
	if indirme == h:
		indirme = null
	h.queue_free()
	if son.is_empty() or int(son[0]) != HTTPRequest.RESULT_SUCCESS or int(son[1]) != 200 or not paket_tam(gec):
		if FileAccess.file_exists(gec):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(gec))
		return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(gec), ProjectSettings.globalize_path(yerel)) == OK
