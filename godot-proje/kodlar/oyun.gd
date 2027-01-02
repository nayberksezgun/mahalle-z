extends Node3D
## Mahalle Z - Godot. 1. adım: bölge, karakter, kamera, joystick, koş/eğil.
## 2. adım: vurma, yerden toplama, can/enerji/açlık/susuzluk, seviye, gün döngüsü, meşale ışığı.
## Hareket, hız ve kamera değerleri web sürümüyle (game.js / main.js) aynı.

const KARAKTER := preload("res://kodlar/karakter.gd")
const HUD := preload("res://kodlar/hud.gd")
const DURAKLAT := preload("res://kodlar/duraklat.gd")
const HARITA := preload("res://kodlar/harita.gd")
const HAPIS := preload("res://kodlar/hapis.gd")
const OGR_GOR := preload("res://kodlar/ogretici_gor.gd")
const GORUNUM := preload("res://kodlar/gorunum.gd")
const SUSLER := preload("res://kodlar/susler.gd")
const KARANLIK := preload("res://kodlar/karanlik.gd")
const ADMIN := preload("res://kodlar/admin.gd")
const ESYAVERI := preload("res://kodlar/esya.gd")
const CANTA := preload("res://kodlar/canta.gd")
const ZOMBI := preload("res://kodlar/zombi.gd")
const NPC := preload("res://kodlar/npc.gd")
const ATMOS := preload("res://kodlar/atmosfer.gd")
const SILAHB := preload("res://kodlar/silah.gd")
const EFEKT := preload("res://kodlar/efekt.gd")
const BASKIN := preload("res://kodlar/baskin.gd")
const BINA := preload("res://kodlar/bina.gd")
const PUSU := preload("res://kodlar/pusu.gd")
const KOPEK := preload("res://kodlar/kopek.gd")
const VAHSI := preload("res://kodlar/vahsi.gd")
const KAMP := preload("res://kodlar/kamp.gd")
const CIT := preload("res://kodlar/cit.gd")
const BALIK := preload("res://kodlar/balik.gd")
const HAVA := preload("res://kodlar/hava.gd")
const YAGMA := preload("res://kodlar/yagma.gd")
const INSA := preload("res://kodlar/insa.gd")
const NEHIR := preload("res://kodlar/nehir.gd")
const GOLGE := preload("res://shaderlar/golge.gdshader")

const YARICAP := 0.28
const HIZ_YURU := 2.9
const HIZ_KOS := 4.6
const HIZ_EGIL := 1.95
const HIZ_YUZ := 1.7
const CANTA_TABAN := 50

# web: TOOLS / ITEMS / tarifler (esya.gd game.js'ten üretildi)
const ALETLER := ESYAVERI.ALET
const ESYALAR := ESYAVERI.ESYA
const ESYA_ISIM := {"etCig": "Çiğ et", "deri": "Deri", "mizrak": "Mızrak", "dal": "Dal", "tas": "Taş", "bosKonserve": "Boş konserve", "mantar": "Mantar", "zmantar": "Mantar"}
const YIGIN := {"tohum": 10, "civi": 20, "mermi": 20, "bosKonserve": 5, "bandaj": 5}

var veri: Dictionary
var bolge := "sessiz_vadi"
var kafes: MeshInstance3D = null
var ix_liste: Array = []   # {x,z,r,id,lab}
var R2 := 0
var engel: PackedByteArray
var deniz: PackedByteArray

var oyuncu: Node3D
var golge: MeshInstance3D
var px := 0.0
var pz := 0.0
var py := 0.0
var fx := 0.0
var fz := 1.0
var walk := 0.0
var mv := 0.0
var kosuyor := false
var kacis := 0.0   # 0 duruyor, 1 koşuyor: hareket eden hedefi haydut zor vurur
var _toz_t := 0.0
var egiliyor := false
var gizli := false        # çalının içinde çömelmiş
var _gizli_t := 0.0

var cam: Camera3D
var cam_x := 0.0
var cam_z := 0.0
var tod := 0.12
var kamera_carpan := 1.0
var kamera_kay := Vector2.ZERO   # inşaatta kadraj yapıya kayar (insaat.gd)
var kamera_yak := 1.0    # tezgâhta çalışırken yaklaşır (uretim.gd)
var uretim_yon: Node
var basarim_yon: CanvasLayer # başarımlar (rozetler)
var uyku_yon: CanvasLayer # uyku sahnesi
var el_is: Node          # pişirme, kaynatma, bandaj, yeme içme hareketleri
var duraklat: CanvasLayer
var harita_yon: CanvasLayer
var karanlik_yon: CanvasLayer
var hava_yon: Node
var balik_yon: Node
var alarm := {}
var admin_n: CanvasLayer
var arayuz_kok: Control
var giris: Node
var heli_sahne: Node3D   # açılıştaki helikopter
var canta_ui: CanvasLayer
var zehir := 0.0
var zehir_vig: TextureRect
var _zehir_t := 0.0
var kirli_t := 0.0
var zombi_yon: Node
var npc_yon: Node
var boss_yon: Node3D       # boss.gd: bölüm sonu boss'ları
var us_yon: CanvasLayer      # us.gd: oyuncunun üssü, insanlar, ambar
var nobet_yon: Node    # bitmeyen mod, yoksa null
var ug_yon: Node       # üsteki kişilerin görevleri
var olay_yon: Node     # yolda karşına çıkanlar
var kis_yon: Node      # yardım sandığı, eskici, define
var gun_yon: Node      # insanların günlük hayatı
var sav_yon: Node      # insanlar ve zombiler: savunma
var kamp_yon: Node
const TANIS := preload("res://kodlar/tanis.gd")
const KAM_YAKIN := 0.9   # karakterler ekranda daha iri dursun
var cila_yon: Node3D   # görüntü cilası (cila.gd)
var ders_yon: Node      # kampta sapan, ağ, kapak dersi
var cit_yon: Node
var vahsi_yon: Node
var kg_yon: Node      # kopru_gor.gd: kamptan köprüye giden görevler
var kopek_yon: Node
var baskin_yon: Node
var kacis_yon: Node
var kacir_yon: Node
var pusu_yon: Node
var inis_yon: Node
var bina_yon: Node
var susler_yon: Node
var suru_yon: Node3D
var sonra_yon: Node3D   # finalden sonra Rasim (sonrasi.gd)
var final_yon: Node3D   # son bölüm (final.gd)
var tesis_yon: Node3D   # Ana Merkez (tesis.gd)
var ada_yon: Node3D          # Burgaz görevleri
var burun_yon: Node3D        # Hapishane burnu: ışıldaklar, köpekler, telsiz
var sanat_yon: Node3D        # Panematikos: uyuyanlar, gramofon, kaçış gecesi
var celik_yon: Node3D        # Fabrika: makineler, hain, gece savunması
var coban_yon: Node3D        # Sarıkaya: toz fırtınası, koyunlar, kiler (sürü indiyse Korkuteli’de de)
var toz := 0.0               # toz fırtınası 0..1 (Sisli Koru’da sis)
var toz_renk := Vector3(0.66, 0.50, 0.30)
var yan_yon: Node3D          # Belediye, Kurt Deresi, Sisli Koru, Çamlıbel ve gizli yerler (yan_bolum.gd)
var degir_yon: Node3D        # Değirmendere: su çarkı, Halime
var kasaba_yon: Node3D       # Korkuteli: ışık panoları ve sürü
var kilit := false           # ara sahne: oyuncu yürüyemez
var kam_hedef := Vector2.INF # ara sahne: kameranın baktığı yer
var buyume_yon: Node     # kampın büyümesi
var sehir_yon: Node      # Sessiz Vadi'nin büyüyen şehri
var yeni_bina_yon: Node  # karakol, eczane, okul, benzinlik
var lamba_yon: Node
var canli_yon: Node
var kanama := 0.0      # yalnız Gerçekçi zorlukta: bandaj sarana kadar can kaybı
var sarsinti := 0.0
var _sars_o := 0.0
var yagma_yon: CanvasLayer
var insa_yon: CanvasLayer
var gorev := {}
var gurultu_t := 0.0   # P.noiseT
var olu := false
var mag := 0
var hasar_say := 0
var ammo_l: Label
var oldurulen := 0
var hasar_t := 0.0
var _kayit_t := 0.0
var _ilk_esya := 0
var gun := 1

# oyuncu durumu (web: P)
var can := 100.0
var enerji := 100.0
var aclik := 95.0
var su := 92.0
var bekleme := 0.0      # P.cd
var vurus_t := 0.0      # P.atkT
var vurus_sure := 0.32
var _vb := {}           # iniş anını bekleyen vuruş: savurma başlar, hasar silah indiğinde
var _savur: MeshInstance3D
var _dur_t := 0.0       # isabette kısa donma
var vurus_stil := 0     # P.sty
var enerji_bekle := 0.0 # P.stD
var yorgun := false
var lvl := 1
var xp := 0
var envanter := {}
var aletler: Array = [{"id": "el", "dur": 0}]
var alet_i := 0
var dugumler: Array = []   # ağaç/kaya/hurda: {type,x,z,yaw,s,hp,alive,hit,mi,g,mesh}
var toplananlar: Array = [] # yerdekiler: {kind,x,z,alive,mi}
var hud
var btn_el: TextureButton
var el_yazi: Label
var btn_vur: TextureButton
var vur_ic: TextureRect
var vur_ad: Label
var vur_dur: Control
var _vur_son := ""
var vur_basili := false
var halka: MeshInstance3D
var halka_mat: StandardMaterial3D
var ortam: Environment

# joystick
var joy_on := false
var joy_id := -1
var joy_x0 := 0.0
var joy_y0 := 0.0
var joy_dx := 0.0
var joy_dy := 0.0
var stick: TextureRect
var knob: TextureRect
var btn_kos: TextureButton
var btn_egil: TextureButton

var _ekran_karesi := -1
var yakin_objeler: Array = []
var _son_gx := -999.0
var _son_gz := -999.0


func _ready() -> void:
	var a0 := OS.get_cmdline_user_args()
	if "--admin" in a0:
		Oturum.admin_acik = true
	if "--sol" in a0:
		Oturum.ayar.sol = true
	if "--kadin" in a0:
		Oturum.cins = "f"
		Oturum.meslek_i = 3
	if "--devam" in a0:
		Oturum.kayit_profil()
	if Oturum.bolge_ad != "":
		bolge = Oturum.bolge_ad
	for a in a0:
		if a.begins_with("--bolge=") and Oturum.bolge_ad == "":
			bolge = a.substr(8)
	if bolge == "sessiz_vadi" and (Oturum.giris or "--giris" in a0):
		bolge = "inis"   # yeni oyun küçük iniş alanında başlar
	Modeller.bolge_degisti(bolge)
	_veri_yukle()
	_ortam_kur()
	_dunya_kur()
	_objeler_kur()
	_diger_objeler()
	_oyuncu_kur()
	cila_yon = preload("res://kodlar/cila.gd").new()
	_dugum_ek_hepsi.call_deferred()   # kayıt yüklenip kişiler yerleşince
	_arayuz_kur()
	if Oturum.devam:   # kişiler ve görevler kurulurken kayıttaki durumu bilmeli (Azra, tenekeler, köpek)
		_bayrak = Oturum.kayit_oku().get("bayrak", {})
	elif Oturum.nobet:      # bölümler bitmiş say: meydanda görev, kilit, sahne olmasın
		_bayrak.merge({"kas": 14, "kasSon": 1, "inisBit": 1, "murF": 1, "cem": 1, "brg": 1, "rec1": 1, "mZip": 1})
	elif Oturum.tur_n > 1:      # ikinci tur (menu.gd)
		_bayrak["tur"] = Oturum.tur_n
		_bayrak["turE"] = Oturum.tur_esya
	zombi_yon = ZOMBI.new()
	add_child(zombi_yon)
	zombi_yon.kur(self)
	npc_yon = NPC.new()
	add_child(npc_yon)
	npc_yon.kur(self)
	sav_yon = preload("res://kodlar/savunma.gd").new()
	add_child(sav_yon)
	sav_yon.kur(self)
	boss_yon = preload("res://kodlar/boss.gd").new()
	add_child(boss_yon)
	boss_yon.kur(self)
	us_yon = preload("res://kodlar/us.gd").new()
	add_child(us_yon)
	us_yon.kur(self)
	kis_yon = preload("res://kodlar/kismet.gd").new()
	add_child(kis_yon)
	kis_yon.kur(self)
	olay_yon = preload("res://kodlar/olay.gd").new()
	add_child(olay_yon)
	olay_yon.kur(self)
	ug_yon = preload("res://kodlar/us_gorev.gd").new()
	add_child(ug_yon)
	ug_yon.kur(self)
	gun_yon = preload("res://kodlar/gunluk.gd").new()
	add_child(gun_yon)
	gun_yon.kur(self)
	kamp_yon = KAMP.new()
	add_child(kamp_yon)
	kamp_yon.kur(self)
	ders_yon = preload("res://kodlar/ders.gd").new()
	add_child(ders_yon)
	ders_yon.kur(self)
	kg_yon = preload("res://kodlar/kopru_gor.gd").new()
	add_child(kg_yon)
	kg_yon.kur(self)
	vahsi_yon = VAHSI.new()
	add_child(vahsi_yon)
	vahsi_yon.kur(self)
	kopek_yon = KOPEK.new()
	add_child(kopek_yon)
	kopek_yon.kur(self)
	baskin_yon = BASKIN.new()
	add_child(baskin_yon)
	baskin_yon.kur(self)
	kacis_yon = preload("res://kodlar/kacis.gd").new()
	add_child(kacis_yon)
	kacis_yon.kur(self)
	kacir_yon = preload("res://kodlar/kacirma.gd").new()
	kacir_yon.o = self
	add_child(kacir_yon)
	pusu_yon = PUSU.new()
	add_child(pusu_yon)
	pusu_yon.kur(self)
	inis_yon = preload("res://kodlar/inis.gd").new()
	add_child(inis_yon)
	inis_yon.kur(self)
	if "--gezgin" in OS.get_cmdline_user_args():
		var yb: Node = load("res://kodlar/bot_yuru.gd").new()
		add_child(yb)
		yb.kur(self)
	if Oturum.bot_izle:
		var ib: Node = load("res://kodlar/bot_izle.gd").new()
		add_child(ib)
		ib.kur(self)
	elif "--izle" in OS.get_cmdline_user_args():
		load("res://kodlar/izle.gd").baslat.call_deferred()
	if "--bot" in OS.get_cmdline_user_args():
		var bot: Node = load("res://kodlar/bot.gd").new()
		add_child(bot)
		bot.kur(self)
	if GORUNUM.yeni_mi():
		susler_yon = SUSLER.new()
		add_child(susler_yon)
		susler_yon.kur(self)
		sehir_yon = preload("res://kodlar/sehir.gd").new()
		add_child(sehir_yon)
		sehir_yon.kur(self)
	bina_yon = BINA.new()
	add_child(bina_yon)
	bina_yon.kur(self)
	if GORUNUM.yeni_mi():
		yeni_bina_yon = preload("res://kodlar/yeni_bina.gd").new()
		add_child(yeni_bina_yon)
		yeni_bina_yon.kur(self)
	yagma_yon = YAGMA.new()
	add_child(yagma_yon)
	yagma_yon.kur(self)
	if susler_yon != null:
		susler_yon.ganimet(yagma_yon)
		yeni_bina_yon.ganimet(yagma_yon)
		sehir_yon.ganimet(yagma_yon)
	insa_yon = INSA.new()
	add_child(insa_yon)
	insa_yon.kur(self)
	uretim_yon = preload("res://kodlar/uretim.gd").new()
	add_child(uretim_yon)
	uretim_yon.kur(self)
	basarim_yon = preload("res://kodlar/basarim.gd").new()
	add_child(basarim_yon)
	basarim_yon.kur(self)
	uyku_yon = preload("res://kodlar/uyku.gd").new()
	add_child(uyku_yon)
	uyku_yon.kur(self)
	el_is = preload("res://kodlar/el_is.gd").new()
	add_child(el_is)
	el_is.kur(self)
	canli_yon = preload("res://kodlar/canli.gd").new()
	add_child(canli_yon)
	canli_yon.kur(self)
	cit_yon = CIT.new()
	add_child(cit_yon)
	cit_yon.kur(self)
	if bolge == "hapishane" or bolge.begins_with("hapis_"):
		HAPIS.kur(self)
	if bolge == "hapishane":
		var hpa: Node3D = preload("res://kodlar/ada.gd").new()
		add_child(hpa)
		hpa.kur(self)
		burun_yon = preload("res://kodlar/burun.gd").new()
		add_child(burun_yon)
		burun_yon.kur(self)
	if bolge == "sessiz_vadi":
		var vda: Node3D = preload("res://kodlar/ada.gd").new()
		add_child(vda)
		vda.kur(self)
		var vdh: Node3D = preload("res://kodlar/vadi.gd").new()   # şelale, sabah pusu
		add_child(vdh)
		vdh.kur(self)
	if bolge in Oturum.YAN:
		var yna: Node3D = preload("res://kodlar/ada.gd").new()
		add_child(yna)
		yna.kur(self)
	if bolge in ["sarikaya", "korkuteli"]:
		coban_yon = preload("res://kodlar/coban.gd").new()
		add_child(coban_yon)
		coban_yon.kur(self)
	var ybl := str(preload("res://kodlar/yan_bolum.gd").BOLUM.get(bolge, ""))
	if ybl != "" and ResourceLoader.exists(ybl):
		yan_yon = load(ybl).new()
		add_child(yan_yon)
		yan_yon.kur(self)
	if bolge == "degirmendere":
		degir_yon = preload("res://kodlar/degirmen.gd").new()
		add_child(degir_yon)
		degir_yon.kur(self)
	if bolge == "burgaz":
		var ada: Node3D = preload("res://kodlar/ada.gd").new()
		add_child(ada)
		ada.kur(self)
		ada_yon = preload("res://kodlar/ada_gorev.gd").new()
		add_child(ada_yon)
		ada_yon.kur(self)
	if bolge == "panematikos":
		var pan: Node3D = preload("res://kodlar/ada.gd").new()
		add_child(pan)
		pan.kur(self)
		sanat_yon = preload("res://kodlar/sanat.gd").new()
		add_child(sanat_yon)
		sanat_yon.kur(self)
	if bolge == "fabrika":
		var cel: Node3D = preload("res://kodlar/ada.gd").new()
		add_child(cel)
		cel.kur(self)
		celik_yon = preload("res://kodlar/celik.gd").new()
		add_child(celik_yon)
		celik_yon.kur(self)
	if bolge == "korkuteli":
		var kas: Node3D = preload("res://kodlar/ada.gd").new()
		add_child(kas)
		kas.kur(self)
		kasaba_yon = preload("res://kodlar/kasaba.gd").new()
		add_child(kasaba_yon)
		kasaba_yon.kur(self)
	if bolge in ["burgaz", "sessiz_vadi"]:
		final_yon = preload("res://kodlar/final.gd").new()
		add_child(final_yon)
		final_yon.kur(self)
	if bolge == "burgaz":
		sonra_yon = preload("res://kodlar/sonrasi.gd").new()
		add_child(sonra_yon)
		sonra_yon.kur(self)
	if bolge == "tesis":
		tesis_yon = preload("res://kodlar/tesis.gd").new()
		add_child(tesis_yon)
		tesis_yon.kur(self)
		tesis_yon.g = preload("res://kodlar/tesis_gorev.gd").new()
		add_child(tesis_yon.g)
		tesis_yon.g.kur(self)
	if bolge == "kurtbeli":
		suru_yon = preload("res://kodlar/suru.gd").new()
		add_child(suru_yon)
		suru_yon.kur(self)
	lamba_yon = preload("res://kodlar/lamba.gd").new()
	add_child(lamba_yon)
	lamba_yon.kur(self)
	hava_yon = HAVA.new()
	add_child(hava_yon)
	balik_yon = BALIK.new()
	add_child(balik_yon)
	nehir_yon = NEHIR.new()
	add_child(nehir_yon)
	karanlik_yon = KARANLIK.new()
	add_child(karanlik_yon)
	karanlik_yon.kur(self)
	harita_yon = HARITA.new()
	add_child(harita_yon)
	harita_yon.kur(self)
	var args := OS.get_cmdline_user_args()
	_ilk_esya = toplananlar.size()
	if Oturum.devam:
		_kayit_uygula()
		if not bos_mu(px, pz, 0.3):
			_serbest_yer()
		_yoldaslari_topla()
	else:
		_baslangic_duzelt()
	hava_yon.kur(self)
	balik_yon.kur(self)
	_olum_kur()
	nehir_yon.kur(self)
	for l in [vahsi_yon.liste, kopek_yon.liste, insa_yon.tavuklar]:   # nehir sonradan kurulur: içinde doğan hayvan kıyıya
		for a in l:
			for k in 160:
				if not suda_mi(a.x, a.z) and (k == 0 or bos_mu(a.x, a.z, 0.4)):
					break
				var ac := k * 0.7
				a.x += cos(ac) * k * 0.08
				a.z += sin(ac) * k * 0.08
	if yeni_bina_yon != null:
		yeni_bina_yon.temizle()
		sehir_yon.temizle()
	if GORUNUM.yeni_mi():
		buyume_yon = preload("res://kodlar/kamp_buyume.gd").new()
		add_child(buyume_yon)
		buyume_yon.kur(self)
	arac_yon = ARAC.new()
	add_child(arac_yon)
	arac_yon.kur(self)
	if not Oturum.ek_hazir() and OS.has_feature("web"):      # menüde inmediyse oynarken insin
		get_tree().create_timer(6.0).timeout.connect(func() -> void: Oturum.ek_hazirla())
	_konum_duzelt()
	kacir_yon.kur(self)
	yagma_yon.gorev_esyasi()
	_dg_kur()
	if Oturum.nobet:
		nobet_yon = preload("res://kodlar/nobet.gd").new()
		add_child(nobet_yon)
		nobet_yon.kur(self)
	if bolge == "hapishane" or bolge.begins_with("hapis_"):
		HAPIS.sonra(self)
	if "--giris" in args:
		Oturum.giris = true
	if bolge != "ogretici":
		_bayrak["tutI"] = 99   # öğretici görevleri yalnız Öğretici alanında
	elif not _bayrak.has("tutI"):
		_bayrak["tutI"] = 0
	if bolge == "ogretici":
		_ogr_bx = px
		_ogr_bz = pz
		envanter["yumurta"] = 2
		envanter["bandaj"] = 1
		hud.duyur("Öğretici alanı", "Adım adım görevleri tamamla.", 3.0)
	if Oturum.giris:
		_hizli_basla()
	if "--shot" in args:
		_ekran_karesi = 40 if not "--gec" in args else 24
	for a in args:
		if a.begins_with("--git="):
			var q := a.substr(6).split(",")
			px = float(q[0])
			pz = float(q[1])
			cam_x = px
			cam_z = pz
			_gorunurluk(true)
	if "--ogrtest" in args:
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			print("OGR0 i=", _bayrak.get("tutI"), " ", tut_gorev().get("t"))
			px += 7.0
			_kos(true)
			_egil(true)
			envanter["dal"] = 6
			envanter["tas"] = 4
			canta_ui.ac())
		get_tree().create_timer(2.5).timeout.connect(func() -> void:
			canta_ui.kapat()
			for r in ESYAVERI.TARIF:
				if r.id == "tasBalta":
					canta_ui._yap(r, true)
			print("OGR1 i=", _bayrak.get("tutI"), " ", tut_gorev().get("t")))
		get_tree().create_timer(4.0).timeout.connect(func() -> void:
			envanter["odun"] = 12
			print("OGR2 i=", _bayrak.get("tutI"), " ", tut_gorev().get("t"))
			_ogr_asama(11)
			print("OGR zombi=", zombi_yon.liste.size())
			_ekran_kaydet())
	if "--qstest" in args:
		aletler.append({"id": "tasBalta", "dur": 20.0})
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			print("QS1 ", canta_ui.qs_kayit(), " ", canta_ui.qs_gordu.keys())
			kaydet())
	if "--qstest2" in args:
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			print("QS2 ", canta_ui.qs_kayit(), " ", aletler.size()))
	if "--mantest" in args:
		envanter["odun"] = 9
		envanter["tas"] = 9
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			insa_yon.basla("fire")
			print("MAN once px=", px, " pz=", pz, " g=", insa_yon.gx, ",", insa_yon.gz)
			insa_yon.dokun(Vector2(300, 300))
			print("MAN sonra g=", insa_yon.gx, ",", insa_yon.gz, " man=", insa_yon.manuel, " gecerli=", insa_yon.gecerli))
	if "--eltest" in args:
		aletler.append({"id": "tasBalta", "dur": 44.0})
		alet_i = aletler.size() - 1
	if "--canta" in args or "--uretim" in args or "--insaek" in args:
		for k in ["dal", "tas", "odun", "konserve", "su", "bosKonserve", "kumas", "mantar", "zmantar"]:
			envanter[k] = 7
		envanter["dal"] = 3
		envanter["tas"] = 2
		xp_ekle(200)
		aletler.append({"id": "tasBalta", "dur": 44.0})
		canta_ui.sekme = 2 if "--insaek" in args else (1 if "--uretim" in args else 0)
		canta_ui.sec = "konserve"
		_ekran_karesi = -1
		get_tree().create_timer(1.3).timeout.connect(_ekran_kaydet)
		canta_ui.ac()
		if "--ctest" in args:
			aclik = 40.0
			can = 50.0
			canta_ui.kullan("konserve")
			canta_ui.kullan("bandaj") if envanter.has("bandaj") else null
			for r in ESYAVERI.TARIF:
				if r.id == "tasBalta":
					canta_ui._yap(r, true)
			canta_ui.sec = "mantar"
			canta_ui._birak(3)
			print("TEST aclik=", aclik, " envanter=", envanter, " aletler=", aletler.size(), " alet_i=", alet_i, " xp=", xp, " yerde=", toplananlar.back().kind, toplananlar.back().adet)
	if "--duraklat" in args or "--panel" in args or "--harita" in args:
		_ekran_karesi = -1
		get_tree().create_timer(1.5).timeout.connect(_ekran_kaydet)
	if "--duraklat" in args:
		duraklat.ac()
		if "--ayarsh" in args:
			duraklat.ana.visible = false
			duraklat.ayar_p.visible = true
	if "--ptest" in args:
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			var chief = null
			for q in zombi_yon.liste:
				if q.has("drop") and q.drop.has("anahtar"):
					chief = q
			print("PTEST zombi=", zombi_yon.liste.size(), " amir=", chief != null)
			var c := float(veri.N) / 2.0
			var ci := floori((c - 22.0) * 2.0 + 1) * R2 + floori((c - 22.0) * 2.0)
			print("PTEST kilit engel (once)=", engel[floori((c - 19.0) * 2.0) * R2 + floori((c - 22.0) * 2.0)])
			zombi_yon._oldur(chief)
			var an := 0
			for p in toplananlar:
				if p.alive and p.kind == "anahtar":
					an += 1
			print("PTEST anahtar yerde=", an)
			var kn = null
			for n in npc_yon.liste:
				if n.id == "kemal":
					kn = n
			print("PTEST kemal=", kn != null)
			envanter["anahtar"] = 1
			npc_yon._tamamla(kn, kn.gor[0])
			print("PTEST kilit engel (sonra)=", engel[floori((c - 19.0) * 2.0) * R2 + floori((c - 22.0) * 2.0)], " kartGri=", envanter.get("kartGri", 0), " anahtar=", envanter.get("anahtar", 0)))
	if "--hgir" in args or "--hcik" in args:
		envanter["kartGri"] = 1
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			var y = en_yakin_etkilesim()
			print("HTEST ", bolge, " yakin=", y.get("kind") if y != null else null, " ", y.ix.id if y != null and y.has("ix") else "")
			etkilesim())
	if "--dtest" in args:
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			var hn = null
			for n in npc_yon.liste:
				if n.id == "u2":
					hn = n
			print("DTEST npc=", hn.ad, " gorlar=", hn.gorlar.size(), " ids=", hn.gorlar.map(func(g): return g.qid))
			gorev = {on_ek() + "u2": 2, on_ek() + "u2.1": 2, on_ek() + "u2.2": 2}
			var gq = npc_yon._gecerli(hn)
			print("DTEST gecerli=", gq.n, " durum=", npc_yon._durum(hn))
			gorev[on_ek() + "u2.3"] = 1
			npc_yon.dalga = {"n": hn, "q": gq, "no": 0, "bekle": 0.2}
			var t := Timer.new()
			t.wait_time = 0.3
			add_child(t)
			t.timeout.connect(func() -> void:
				var oldu := 0
				for z in zombi_yon.liste.duplicate():
					if z.has("dalgaz"):
						zombi_yon._oldur(z)
						oldu += 1
				print("DTEST oldurulen=", oldu, " dalga_no=", npc_yon.dalga.get("no", "bitti"), " bayrak=", _bayrak.has("u2.3_dalga")))
			t.start())
	if "--rtest" in args:
		get_tree().create_timer(0.6).timeout.connect(func() -> void:
			print("RTEST kapi px=", px, " bolge=", bolge, " _gecis=", _gecis)
			envanter["atlasKayit"] = 1)
		get_tree().create_timer(1.5).timeout.connect(func() -> void:
			print("RTEST rec1=", _bayrak.has("rec1"), " kayit_env=", envanter.get("atlasKayit", 0), " paused=", get_tree().paused))
	if "--admac" in args:
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			for b in admin_n.find_children("*", "Button", false, false):
				b.pressed.emit()
				break
			print("ADMAC panel=", admin_n.panel.visible))
	if "--admtest" in args:
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			var n0: int = zombi_yon.liste.filter(func(q): return q.has("insan")).size()
			admin_n.sekme = 3
			admin_n.acik_bolum["tgit"] = true
			admin_n._ciz()
			for b in admin_n.find_children("*", "Button", true, false):
				if b.text == "Haydutları sil":
					b.pressed.emit()
			print("ADMTEST insan ", n0, " -> ", zombi_yon.liste.filter(func(q): return q.has("insan")).size()))
	if "--hkay1" in args:
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			var ins: Array = zombi_yon.liste.filter(func(q): return q.has("insan"))
			var n0 := ins.size()
			zombi_yon._oldur(ins[0])
			kaydet()
			print("HKAY1 ", n0, " -> ", zombi_yon.liste.filter(func(q): return q.has("insan")).size(), " olu=", zombi_yon.olu))
	if "--hkay2" in args:
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			print("HKAY2 insan=", zombi_yon.liste.filter(func(q): return q.has("insan")).size(), " olu=", zombi_yon.olu))
	if "--rptest" in args:
		_bayrak["rec1"] = 1
		get_tree().create_timer(0.8).timeout.connect(func() -> void:
			duraklat.ac()
			duraklat._kayitlar()
			for b in duraklat.kayit_p.find_children("*", "Button", true, false):
				if b.text == "1. kayıt":
					b.pressed.emit()
			print("RPTEST paused=", get_tree().paused, " dlg=", npc_yon.dlg.visible if npc_yon.dlg is CanvasLayer or npc_yon.dlg is Control else "?"))
	if "--fishtest" in args:
		aletler.append({"id": "tasOlta", "dur": 60.0})
		alet_i = aletler.size() - 1
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			px = 62.5
			pz = 127.0
			vur()
			balik_yon.bos = false
			for i in 30:
				balik_yon.kare(0.1)
			print("FISH st=", balik_yon.st)
			balik_yon.t = 0.0
			balik_yon.kare(0.1)
			print("FISH st=", balik_yon.st, " k=", balik_yon.k)
			balik_yon.zw = 3.0
			vur_basili = true
			for i in 80:
				balik_yon.kare(0.1)
				if balik_yon.st != "bite":
					break
			print("FISH sonuc st=", balik_yon.st, " env=", envanter, " dur=", aletler[alet_i].dur, " sku=", _bayrak.get("sku"))
			vur_basili = false
			if "--shot" in args:
				balik_yon.on = true
				balik_yon.st = "bite"
				balik_yon.k = 0.6
				balik_yon.zc = 0.5
				balik_yon.pg = 0.5
				balik_yon.zw = 0.28
				balik_yon.cubuk.visible = true
				balik_yon.ilerleme_zem.visible = true
				balik_yon._cubuk_ciz()
				balik_yon._yazi_goster("BALIK VURDU! Basılı tut!")
				get_tree().create_timer(0.3).timeout.connect(_ekran_kaydet))
	if "--rvtest" in args:
		aletler.append({"id": "tasOlta", "dur": 60.0})
		alet_i = aletler.size() - 1
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			var bul := false
			for sm in nehir_yon.sam:
				if bul:
					break
				for dd in [3.0, 4.0, 5.0, 6.0, 7.0]:
					var qx: float = float(sm[0]) + float(sm[3]) * 0.0 - float(sm[3]) * (float(sm[4]) + dd * 0.0)
					for sg in [1.0, -1.0]:
						var nx: float = -float(sm[3]) * sg
						var nz: float = float(sm[2]) * sg
						var tx: float = float(sm[0]) + nx * (float(sm[4]) + 1.6)
						var tz: float = float(sm[1]) + nz * (float(sm[4]) + 1.6)
						if not nehir_yon.su_icinde(tx, tz) and not denizde(tx, tz) and not balik_yon.su_yakin().is_empty() == false:
							pass
						px = tx
						pz = tz
						if not nehir_yon.su_icinde(px, pz) and not balik_yon.su_yakin().is_empty():
							bul = true
							break
					if bul:
						break
			print("RVTEST bul=", bul, " pos=", px, ",", pz, " su=", balik_yon.su_yakin())
			vur()
			balik_yon.bos = false
			for i in 30:
				balik_yon.kare(0.1)
			balik_yon.t = 0.0
			balik_yon.kare(0.1)
			balik_yon.zw = 3.0
			vur_basili = true
			for i in 80:
				balik_yon.kare(0.1)
				if balik_yon.st != "bite":
					break
			print("RVTEST sonuc st=", balik_yon.st, " env=", envanter)
			vur_basili = false)
	if "--kamptest" in args:
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			px = 60.0
			pz = 106.5
			print("KTEST liste=", npc_yon.liste.map(func(n): return n.id), " elf=", _bayrak.get("elf"))
			var h: Dictionary = kamp_yon._npc("hatice")
			kamp_yon.konus(h)
			print("KTEST elfH=", _bayrak.get("elfH"), " paused=", get_tree().paused)
			get_tree().paused = false
			npc_yon.dlg.kutu.visible = false
			px = kamp_yon.elif_x + 2.0
			pz = kamp_yon.elif_z
			kamp_yon.kare(0.1)
			print("KTEST elif paused=", get_tree().paused, " zombi=", kamp_yon.ks)
			if "--shot" in args:
				get_tree().paused = false
				npc_yon.dlg.kutu.visible = false
				px = 60.0
				pz = 107.0
				get_tree().create_timer(0.8).timeout.connect(_ekran_kaydet))
	if "--radtest" in args:
		_bayrak["cmp"] = 1
		envanter["radyo"] = 1
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			radyo_cal(true)
			print("RAD1 atlas=", _bayrak.has("atlas"), " gun=", gun, " gunu=", radyo_gunu())
			gun = 2
			radyo_cal(true)
			print("RAD2 rn=", _bayrak.get("rn"), " msg=", _bayrak.get("rmsg"), " env=", envanter)
			gun = 4
			radyo_cal(true)
			print("RAD3 rn=", _bayrak.get("rn"), " msg=", _bayrak.get("rmsg")))
	if "--mztest" in args:
		aletler.append({"id": "mizrak", "dur": 55.0})
		alet_i = aletler.size() - 1
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			px = 45.0
			pz = 100.0
			fx = 0.0
			fz = 1.0
			var zz = zombi_yon.yarat(px, pz + 5.0, 3.0)
			print("MZ zombi hp=", zz.hp, " n=", zombi_yon.liste.size())
			vur()
			print("MZ pos zombi=", zz.x, ",", zz.z, " oyuncu=", px, ",", pz, " f=", fx, ",", fz, " mz=", mizraklar[0].x if mizraklar.size() > 0 else -1)
			print("MZ atildi mizrak=", mizraklar.size(), " aletler=", aletler.map(func(a): return a.id))
			for i in 40:
				_mizrak_kare(0.05)
			print("MZ yerde pos=", toplananlar.filter(func(q): return q.kind == "mizrak").map(func(q): return [q.x, q.z]), " bos(72,133)=", bos_mu(72.0, 133.0, 0.05), " bos(zombi)=", bos_mu(zz.x, zz.z, 0.05))
			print("MZ sonra hp=", zz.hp, " yerde=", toplananlar.filter(func(q): return q.kind == "mizrak" and q.alive).size())
			var yy = toplananlar.filter(func(q): return q.kind == "mizrak" and q.alive)
			if yy.size() > 0:
				px = yy[0].x
				pz = yy[0].z
				etkilesim()
			print("MZ geri aletler=", aletler.map(func(a): return a.id + ":" + str(a.dur)), " alet_i=", alet_i))
	if "--vahtest" in args:
		aletler.append({"id": "cop", "dur": 200.0})
		alet_i = aletler.size() - 1
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			px = 45.0
			pz = 100.0
			fx = 0.0
			fz = 1.0
			print("VAH n=", vahsi_yon.liste.size(), " turler=", vahsi_yon.liste.map(func(a): return a.sp))
			vahsi_yon._yarat("tavsan", 45.0, 101.0)
			vahsi_yon._yarat("geyik", 47.0, 102.0)
			vahsi_yon._yarat("domuz", 43.0, 103.0)
			for i in 8:
				vur()
				bekleme = 0.0
				vurus_t = 0.0
				enerji = 100.0
			print("VAH sonra n=", vahsi_yon.liste.size(), " yerde=", toplananlar.filter(func(q): return q.alive and (q.kind == "etCig" or q.kind == "deri")).map(func(q): return q.kind), " xp=", xp, " can=", can)
			if "--shot" in args:
				get_tree().create_timer(0.6).timeout.connect(_ekran_kaydet))
	if "--kopektest" in args:
		envanter["konserve"] = 6
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			print("KOP n=", kopek_yon.liste.size())
			var d: Dictionary = kopek_yon.liste[0] if kopek_yon.liste.size() > 0 else kopek_yon._yarat(px + 2.0, pz, 0, 1)
			if kopek_yon.liste.size() == 0:
				kopek_yon.liste.append(d)
			d.x = px + 1.0
			d.z = pz
			for i in 5:
				kopek_yon.etkilesim(d)
				d.st = "idle"
				print("KOP trust=", d.trust, " pet=", d.get("pet", false))
			print("KOP bayrak=", _bayrak.get("kopek"), " env=", envanter)
			if "--shot" in args:
				get_tree().create_timer(0.8).timeout.connect(_ekran_kaydet))
	if "--baskintest" in args:
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			px = 45.0
			pz = 100.0
			print("BSK basla=", baskin_yon.basla(), " n=", baskin_yon.grp.size())
			baskin_yon.grp[0].x = px + 7.0
			baskin_yon.grp[0].z = pz
			if "--shot" in args:
				get_tree().create_timer(1.5).timeout.connect(_ekran_kaydet))
		get_tree().create_timer(2.0).timeout.connect(func() -> void:
			print("BSK asama=", baskin_yon.asama, " grp=", baskin_yon.grp.size()))
		get_tree().create_timer(5.5).timeout.connect(func() -> void:
			print("BSK sonra asama=", baskin_yon.asama, " ai=", baskin_yon.grp[0].ai if baskin_yon.grp.size() > 0 else "-", " can=", can))
	if "--tuttest" in args:
		get_tree().create_timer(0.8).timeout.connect(func() -> void:
			_bayrak["tutI"] = 0
			print("TUT basla i=", _bayrak.get("tutI"), " g=", tut_gorev().get("t"))
			envanter["dal"] = 5
			envanter["tas"] = 3
			aletler.append({"id": "tasBalta", "dur": 30.0})
			envanter["odun"] = 5
			tut_say("auto")
			_egil(true)
			aletler.append({"id": "mizrak", "dur": 30.0})
			for k in 8:
				tut_tick()
			print("TUT sonra i=", _bayrak.get("tutI"), " g=", tut_gorev().get("t"))
			if "--shot" in args:
				get_tree().create_timer(1.0).timeout.connect(_ekran_kaydet))
	if "--murtest" in args:
		get_tree().create_timer(0.8).timeout.connect(func() -> void:
			pusu_yon.basla()
			pusu_yon._murat_kur()
			px = pusu_yon.mx - 1.3
			pz = pusu_yon.mz
			cam_x = px
			cam_z = pz)
		get_tree().create_timer(2.5).timeout.connect(_ekran_kaydet)
	if "--pusutest" in args:
		get_tree().create_timer(0.8).timeout.connect(func() -> void:
			px = 45.0
			pz = 100.0
			pusu_yon.basla()
			print("PUSU z=", zombi_yon.liste.size(), " ph=", pusu_yon.ph))
		get_tree().create_timer(3.0).timeout.connect(func() -> void:
			mag = 0
			envanter["sarjor"] = 0
			envanter["mermi"] = 0)
		get_tree().create_timer(6.0).timeout.connect(func() -> void:
			print("PUSU murat ph=", pusu_yon.ph, " z=", zombi_yon.liste.size())
			if "--shot" in args:
				_ekran_kaydet())
	if "--binatest" in args:
		get_tree().create_timer(0.6).timeout.connect(func() -> void:
			var b = bina_yon.liste[0]
			print("BINA n=", bina_yon.liste.size(), " b0 tur=", b.type, " W=", b.W, " D=", b.D, " loot=", b.loot.size(), " zs=", b.zs.size())
			px = float(b.dx)
			pz = float(b.dz) + 0.3
			print("BINA yakin=", bina_yon.en_yakin() != null)
			etkilesim()
			print("BINA ic=", ic, " aktif=", not bina_yon.aktif.is_empty(), " px=", snappedf(px, 0.1), " pz=", snappedf(pz, 0.1), " zl=", zombi_yon.liste.size()))
		get_tree().create_timer(1.6).timeout.connect(func() -> void:
			hareket(0.0, -1.5)
			hareket(1.0, 0.0)
			print("BINA hareket px=", snappedf(px, 0.1), " pz=", snappedf(pz, 0.1))
			if "--shot" in args:
				_ekran_kaydet())
		get_tree().create_timer(3.5).timeout.connect(func() -> void:
			px = bina_yon.IX + float(bina_yon.aktif.W) / 2.0
			pz = bina_yon.IZ + float(bina_yon.aktif.D) - 0.2
			)
		get_tree().create_timer(4.5).timeout.connect(func() -> void:
			print("BINA cikis ic=", ic, " px=", snappedf(px, 0.1), " pz=", snappedf(pz, 0.1)))
	if "--rqtest" in args:
		get_tree().create_timer(0.8).timeout.connect(func() -> void:
			_bayrak["cmp"] = 1
			rq_tick()
			print("RQ ", _bayrak.get("rq"), " ", _bayrak.get("rqB"))
			var rb: Dictionary = _bayrak.rqB
			for b in bina_yon.liste:
				if int(b.bi) == int(rb.bi):
					bina_yon.gir(b)
					break
			var l = null
			for e in yagma_yon.liste:
				if e.has("ic"):
					l = e
					break
			yagma_yon.ac(l)
			print("RQ cont=", l.cont, " rqPut=", _bayrak.get("rqPut"))
			get_tree().paused = false
			yagma_yon.kapat()
			envanter["radyo"] = 1
			rq_tick()
			print("RQ sonra rq=", _bayrak.get("rq")))
	if "--cooktest" in args:
		envanter["hamsi"] = 2
		envanter["etCig"] = 1
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			var f: Array = veri.fires[0]
			px = float(f[0])
			pz = float(f[1]) + 1.0
			var p = en_yakin_etkilesim()
			print("COOK yakin=", p.get("kind") if p != null else null)
			etkilesim()
			etkilesim()
			etkilesim()
			print("COOK env=", envanter, " sku=", _bayrak.get("sku")))
	if "--sutest" in args:
		envanter["bosKonserve"] = 1
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			px = 27.5
			pz = 107.5
			var p = en_yakin_etkilesim()
			print("SU kind=", p.get("kind") if p != null else null)
			etkilesim()
			print("SU env=", envanter)
			var f: Array = veri.fires[0]
			px = float(f[0])
			pz = float(f[1]) + 1.0
			p = en_yakin_etkilesim()
			print("SU kind2=", p.get("kind") if p != null else null)
			etkilesim()
			print("SU env2=", envanter)
			px = 27.5
			pz = 107.5
			etkilesim()
			print("SU su=", su, " kirli=", kirli_t))
	if "--gtest" in args:
		lvl = 8
		for k in ["kumas", "deri", "demir"]:
			envanter[k] = 30
		get_tree().create_timer(0.4).timeout.connect(func() -> void:
			var ES := preload("res://kodlar/esya.gd")
			for r in ES.TARIF:
				if r.tur == "gear":
					canta_ui._yap(r, true)
			print("GTEST giyim=", _bayrak.get("g"), " armor=", hava_yon.armor(), " boy=", canta_boyu())
			var c0 := can
			hasar_al(10.0)
			print("GTEST hasar 10 -> ", c0 - can, " dur=", _bayrak.g.govde.d)
			envanter["okulCanta"] = 1
			canta_ui.sec = "okulCanta"
			if not "--gtest2" in args:
				canta_ui.ac())
		get_tree().create_timer(1.2).timeout.connect(func() -> void:
			canta_ui.kapat() if canta_ui.has_method("kapat") else null
			cam_x = px
			_ekran_kaydet())
	if "--oltest" in args and not _bayrak.has("olum_n"):
		envanter["deri"] = 5
		envanter["kumas"] = 3
		hava_yon.gear_giy("kask", 2)
		aletler.append({"id": "demirBalta", "dur": 20})
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			can = 0.0)
		get_tree().create_timer(0.8).timeout.connect(func() -> void:
			_yeniden_dog())
	if "--oltest5" in args:
		_ekran_karesi = -1
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			_ol())
		get_tree().create_timer(3.0).timeout.connect(func() -> void:
			_ekran_kaydet())
	if "--oltest3" in args and not _bayrak.has("olum_n"):
		envanter["deri"] = 5
		_bayrak["ev"] = {"b": "sessiz_vadi", "x": 60.0, "z": 60.0, "s": 0}
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			_yeniden_dog())
	if "--nhtest" in args:
		px = 39.0
		pz = 97.0
		cam_x = px
		cam_z = pz
		_bayrak["brgS"] = int(_bayrak.get("brgS", 2))
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			nehir_yon.goster_as = -1
			nehir_yon._kopru_guncelle()
			print("NHTEST var=", nehir_yon.var_mi, " asama=", nehir_yon.asama(), " suicinde(60,57)=", nehir_yon.su_icinde(60.0, 93.0), " kopru=", nehir_yon.su_icinde(39.0, 92.5)))
	if "--nhtest3" in args:
		for k in ["kalas", "kontrplak", "civi", "tas", "celik"]:
			envanter[k] = 200
		_bayrak["brgInfo"] = 1
		get_tree().create_timer(0.4).timeout.connect(func() -> void:
			nehir_yon._ix_kullan()
			for k in nehir_yon.GBLOK:
				nehir_yon._birak(k, -1)
			print("NHTEST3 d=", nehir_yon.bd(), " env=", envanter.get("kalas"), " calisma=", nehir_yon.calisma))
		get_tree().create_timer(3.6).timeout.connect(func() -> void:
			print("NHTEST3 brgB=", _bayrak.get("brgB"), " yapiliyor=", nehir_yon.yapiliyor(), " paused=", get_tree().paused)
			tod = 0.12
			gun += 1
			print("NHTEST3 sonra asama=", nehir_yon.asama()))
		get_tree().create_timer(4.0).timeout.connect(func() -> void:
			print("NHTEST3 asama=", nehir_yon.asama(), " bar=", nehir_yon._bar.size(), " brgS=", _bayrak.get("brgS")))
	if "--dgtest" in args:
		get_tree().create_timer(0.4).timeout.connect(func() -> void:
			var d := dg_cur()
			var g: Dictionary = DGL[int(d.i)]
			print("DGTEST hedef=", g.t, " ", d)
			for i in int(g.n):
				dg_ekle(str(g.k), 1)
			print("DGTEST sonra=", dg_cur(), " konserve=", envanter.get("konserve"), " bandaj=", envanter.get("bandaj"), " xp=", xp))
	if "--vltest" in args:
		px = float(args[args.find("--vltest") + 1].split(",")[0]) if args.find("--vltest") + 1 < args.size() and args[args.find("--vltest") + 1].contains(",") else 128.0
		pz = float(args[args.find("--vltest") + 1].split(",")[1]) if args.find("--vltest") + 1 < args.size() and args[args.find("--vltest") + 1].contains(",") else 95.0
		cam_x = px
		cam_z = pz
	if "--nhtest2" in args:
		px = 70.0
		pz = 60.0
		get_tree().create_timer(0.4).timeout.connect(func() -> void:
			px = 70.0
			pz = 57.0
			print("NHTEST2 basla ", nehir_yon.su_icinde(70.0, 57.0), " paused=", get_tree().paused))
		get_tree().create_timer(2.6).timeout.connect(func() -> void:
			print("NHTEST2 can=", can, " akin=", nehir_yon.akin, " olu=", olu, " px=", px))
	if "--oltest4" in args:
		_bayrak["olum"] = {"b": bolge, "x": px + 8.0, "z": pz + 8.0, "ax": px + 8.0, "az": pz + 8.0, "cont": {"deri": 2}, "n": 6, "sp": 0}
		_olum_kur()
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			print("OLTEST4 zombi=", zombi_yon.liste.size(), " eski=", _eski_q != null, " yakin=", eski_sen_yakin(), " sp=", _bayrak.olum.sp)
			if _eski_q != null:
				_eski_q.x += 3.0
				print("OLTEST4 cantaX=", _olum_cant.x, " eskiX=", _eski_q.x))
	if "--oltest2" in args:
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			print("OLTEST olum=", _bayrak.get("olum"), " env=", envanter, " gear=", hava_yon.gear(), " can=", can, " aclik=", aclik, " dist=", Vector2(px - float(_bayrak.olum.x), pz - float(_bayrak.olum.z)).length())
			px = float(_bayrak.olum.x)
			pz = float(_bayrak.olum.z)
			yagma_yon.ac(_olum_cant)
			for k in _olum_cant.cont.keys():
				yagma_yon._al(k)
			print("OLTEST sonra env=", envanter, " gear=", hava_yon.gear(), " aletler=", aletler.size(), " olum=", _bayrak.get("olum")))
	if "--gtest3" in args:
		get_tree().create_timer(0.6).timeout.connect(func() -> void:
			hava_yon.gear_giy("kask", 1)
			gear_birak("kask", 3, 20.0)
			gear_birak("kask", 1, 5.0)
			px = toplananlar[-2].x
			pz = toplananlar[-2].z
			etkilesim()
			print("GTEST3 kask=", hava_yon.gear()["kask"])
			etkilesim()
			print("GTEST3 kask=", hava_yon.gear()["kask"]))
	if "--iktest" in args:
		for k in ["deri", "tas", "odun", "su", "bandaj", "hamsi", "pBalik", "kartMavi"]:
			envanter[k] = 2
		get_tree().create_timer(0.4).timeout.connect(func() -> void:
			for i in 6:
				yere_birak(["deri", "kumas", "konserve", "mermi", "bandaj", "hamsi"][i], 1, px - 1.5 + i * 0.6, pz - 1.2)
			pass)
		get_tree().create_timer(1.0).timeout.connect(_ekran_kaydet)
	if "--hvtest" in args:
		get_tree().create_timer(0.3).timeout.connect(func() -> void:
			hava_yon.t = 0.0
			hava_yon.kare(0.05)
			for i in 12:
				hava_yon.kare(5.0)
			hava_yon.uyku = 70.0
			hava_yon.kare(0.05)
			print("HVTEST yagmur=", hava_yon.yagmur, " islak=", snappedf(hava_yon.islak, 0.1), " usume=", snappedf(hava_yon.usume, 0.1), " chip=", hava_yon.chip.text, " enerji=", enerji)
			for i in 40:
				hava_yon.sk_kullan("odun")
			print("HVTEST odun lv=", hava_yon.sk_lv("odun"), " bayrak=", _bayrak.get("sku")))
		get_tree().create_timer(4.5).timeout.connect(_ekran_kaydet)
	if "--eftest" in args:
		get_tree().create_timer(0.3).timeout.connect(func() -> void:
			EFEKT.olum(self, px + 1.0, pz - 0.5, true)
			EFEKT.kan(self, px - 1.0, pz - 0.5, false))
		get_tree().create_timer(0.55).timeout.connect(_ekran_kaydet)
	if "--gdtest2" in args:
		envanter["kartKirmizi"] = 1
		get_tree().create_timer(0.8).timeout.connect(func() -> void:
			var c0 := float(veri.N) / 2.0
			px = c0 - 24.0
			pz = c0 - 19.5
			var qb: Dictionary = ix_liste.filter(func(q): return q.id == "bodrum")[0]
			print("GD2 once ", HAPIS.ix_etiket(self, qb), " engel=", engel[floori((c0 - 21.5) * 2.0) * R2 + floori((c0 - 24.0) * 2.0)])
			HAPIS.ix_kullan(self, qb)
			print("GD2 sonra ", HAPIS.ix_etiket(self, qb), " engel=", engel[floori((c0 - 21.5) * 2.0) * R2 + floori((c0 - 24.0) * 2.0)], " dolap=", get_node_or_null("GizliDolap") != null, " z=", qb.z))
	if "--gdtest" in args:
		get_tree().create_timer(0.8).timeout.connect(func() -> void:
			var c0 := float(veri.N) / 2.0
			for dz in [-22.5, -21.9, -21.5, -21.0, -20.6, -20.0]:
				var row := ""
				for dx in [-25.5, -24.5, -23.5, -22.5]:
					row += str(engel[floori((c0 + dz) * 2.0) * R2 + floori((c0 + dx) * 2.0)]) + " "
				print("GDTEST dz=", dz, " ", row))
	if "--jtest" in args:
		Oturum.meslek_i = 3
		_bayrak["sohbet"] = 1
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			print("JTEST kg=", _bayrak.get("kg"))
			yagma_yon.liste.back().full = false)
		get_tree().create_timer(1.2).timeout.connect(func() -> void:
			print("JTEST done=", _bayrak.has("jqDone"), " lv=", jlv())
			for i in 20:
				jadd("ask", 1)
			print("JTEST jxp=", _bayrak.get("jxp"), " lv=", jlv())
			for i in 40:
				jadd("ask", 1)
			print("JTEST jxp=", _bayrak.get("jxp"), " lv=", jlv()))
	if "--fener" in args:
		envanter["fener"] = 1
		envanter["pil"] = 2
	if "--alarm" in args:
		get_tree().create_timer(0.8).timeout.connect(alarm_baslat)
		get_tree().create_timer(1.6).timeout.connect(func() -> void:
			print("ATEST t=", alarm.get("t"), " zombi=", zombi_yon.liste.size()))
	if "--btest" in args:
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			insa_yon.yerlestir("barikat", px + 4.0, pz, 0.0, 0, false)
			insa_yon.yerlestir("barikat3", px - 4.0, pz, 0.0, 0, false)
			var y1: Dictionary = insa_yon.yapilar[insa_yon.yapilar.size() - 2]
			var y2: Dictionary = insa_yon.yapilar[insa_yon.yapilar.size() - 1]
			y1.dep["hp"] = 2.0
			y2.dep["hp"] = 100.0
			var zq: Dictionary = zombi_yon.yarat(px + 4.0, pz, 3.0)
			zq["ch"] = true
			zq["kilit"] = 20.0
			print("BTEST once n=", insa_yon.yapilar.size(), " engel=", engel[floori(pz * 2.0) * R2 + floori((px + 4.0) * 2.0)])
			envanter["tas"] = 3
			px = px - 3.0
			print("BTEST yakin=", en_yakin_etkilesim().get("yapi", {}).get("k", "yok"))
			etkilesim()
			print("BTEST tamir hp=", y2.dep.get("hp"), " tas=", envanter.get("tas", 0)))
		get_tree().create_timer(2.0).timeout.connect(func() -> void:
			print("BTEST sonra n=", insa_yon.yapilar.size()))
	if "--tekne" in args:
		lvl = 15
		envanter["odun"] = 8
		envanter["kumas"] = 4
		envanter["civi"] = 10
		px = 8.0
		pz = 52.1
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			print("TTEST yakin=", en_yakin_etkilesim())
			etkilesim()
			print("TTEST tamir bayrak=", _bayrak.has("tekne"), " env=", envanter)
			etkilesim())
	if "--harita" in args:
		get_tree().create_timer(1.0).timeout.connect(harita_yon.ac)
	if "--panel" in args:
		for c in get_children():
			if c.has_method("_ciz") and "acik_bolum" in c:
				c.panel.visible = true
				c.acik_bolum["esya"] = true
				if "--testsek" in args:
					c.sekme = 3
				c._ciz()
	if "--gece" in args:
		tod = 0.85
	if "--test2" in args:
		_ekran_karesi = 60
		get_tree().create_timer(0.3).timeout.connect(_test2)
	if "--zombi" in args:
		zombi_yon.basladi = true
		var kac := 0
		for k in 40:
			var an := k * 0.7
			var r := 3.5 + (k % 4)
			var tx := px + cos(an) * r
			var tz := pz + sin(an) * r
			if kac < 4 and zombi_yon._bos(tx, tz):
				zombi_yon.yarat(tx, tz)
				kac += 1
		_ekran_karesi = -1
		get_tree().create_timer(1.5).timeout.connect(func() -> void:
			print("TEST zombi can=", can, " canli=", zombi_yon.liste.size(), " mesafeler=", zombi_yon.liste.map(func(q): return snappedf(Vector2(q.x - px, q.z - pz).length(), 0.1)))
			_ekran_kaydet())
	if "--evtest" in args:
		zombi_yon.basladi = true
		_ekran_karesi = -1
		lvl = 8
		for id in ["odun", "tas", "demir", "dal", "kalas", "civi", "kumas"]:
			envanter[id] = 60
		fx = 0.0
		fz = 1.0
		insa_yon.yerlestir("home", px + 3.0, pz + 3.0, 0.0)
		insa_yon.gir()
		insa_yon.yerlestir("bed", -31.2, -31.0, 0.0, 5, true)
		insa_yon.yerlestir("chest", -28.6, -31.3, 0.0, 5, true)
		insa_yon.yerlestir("bench", -28.8, -28.6, PI / 2.0, 5, true)
		get_tree().create_timer(0.8).timeout.connect(_ekran_kaydet)
	if "--itest" in args:
		zombi_yon.basladi = true
		_ekran_karesi = -1
		_itest()
	if "--atest" in args:
		zombi_yon.basladi = true
		_ekran_karesi = -1
		_atest()
	if "--zvur" in args:
		zombi_yon.basladi = true
		_ekran_karesi = -1
		_zvur_test()
	for ag in args:
		if ag.begins_with("--git="):
			var xz := ag.substr(6).split(",")
			px = float(xz[0])
			pz = float(xz[1])
			cam_x = px
			cam_z = pz
			_gorunurluk(true)
	if "--kamp" in args:
		zombi_yon.basladi = true
		zombi_yon.kamp_kur()
	if "--htest" in args:
		_ekran_karesi = -1
		_htest("--hshot" in args)
	if "--ytest" in args:
		_ekran_karesi = -1
		_ytest("--yshot" in args)
	if "--ntest" in args:
		_ekran_karesi = -1
		_ntest("--nshot" in args)
	if "--ktest1" in args:
		giris = null
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			px += 5.0
			envanter["dal"] = 4
			xp_ekle(30)
			dugumler[3].alive = false
			dugumler[5].hp -= 1
			toplananlar[2].alive = false
			yere_birak("tas", 2)
			can = 77.0
			kaydet()
			print("KTEST1 px=", px, " xp=", xp, " env=", envanter)
			get_tree().quit())
	if "--ktest2" in args:
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			print("KTEST2 px=", px, " xp=", xp, " can=", can, " env=", envanter, " d3=", dugumler[3].alive, " d5hp=", dugumler[5].hp, "/", dugumler[5].max, " t2=", toplananlar[2].alive, " son=", toplananlar.back().kind, toplananlar.back().adet)
			get_tree().quit())
	if "--yuru" in args:
		_ekran_karesi = 120
		joy_dx = 0.6
		joy_dy = -0.8
		_kos(true)


# ---------------- veri ----------------
func _veri_yukle() -> void:
	veri = JSON.parse_string(FileAccess.get_file_as_string("res://veri/" + bolge + ".json"))
	R2 = int(veri.R2)
	engel = FileAccess.get_file_as_bytes("res://veri/" + bolge + "_engel.bin")
	deniz = FileAccess.get_file_as_bytes("res://veri/" + bolge + "_deniz.bin")


func bos_mu(x: float, z: float, r: float) -> bool:
	if x < -100.0 and bina_yon != null:
		return bina_yon.bos(x, z, r)
	for o in [Vector2(0, 0), Vector2(-r, -r), Vector2(r, -r), Vector2(-r, r), Vector2(r, r)]:
		var i := floori((x + o.x) * 2.0)
		var j := floori((z + o.y) * 2.0)
		if i < 0 or j < 0 or i >= R2 or j >= R2:
			return false
		if engel[j * R2 + i] != 0:
			return false
	return true


## (x, z) kapalıysa en yakın boş yer (yoksa kendisi)
func bosa(x: float, z: float, r: float, uzak := 5.0) -> Vector2:
	if bos_mu(x, z, r):
		return Vector2(x, z)
	for i in range(1, int(uzak / 0.02)):
		var p := Vector2(x, z) + Vector2.from_angle(i * 0.7) * (0.1 + i * 0.02)
		if bos_mu(p.x, p.y, r) and not suda_mi(p.x, p.y):
			return p
	return Vector2(x, z)


func denizde(x: float, z: float) -> bool:
	var i := floori(x * 2.0)
	var j := floori(z * 2.0)
	if i < 0 or j < 0 or i >= R2 or j >= R2:
		return false
	return deniz[j * R2 + i] != 0


## Deniz ya da nehir: hayvanlar girmez
func suda_mi(x: float, z: float) -> bool:
	return denizde(x, z) or (nehir_yon != null and nehir_yon.var_mi and nehir_yon.su_icinde(x, z))


func hareket(dx: float, dz: float) -> bool:
	var m := false
	if ic and not bina_yon.aktif.is_empty():
		if dx != 0.0 and bina_yon.bos(px + dx, pz, 0.22):
			px += dx
			m = true
		if dz != 0.0 and bina_yon.bos(px, pz + dz, 0.22):
			pz += dz
			m = true
		return m
	if ic:
		var h: Vector2 = insa_yon.ODA_B / 2.0 - Vector2(0.3, 0.3)
		var c: Vector2 = insa_yon.ODA_M
		if dx != 0.0 and absf(px + dx - c.x) < h.x and not insa_yon.ic_carp(px + dx, pz):
			px += dx
			m = true
		if dz != 0.0 and absf(pz + dz - c.y) < h.y and not insa_yon.ic_carp(px, pz + dz):
			pz += dz
			m = true
		return m
	var ana_x := absf(dx) >= absf(dz)
	var ana_ok := bos_mu(px + dx, pz, YARICAP) if ana_x else bos_mu(px, pz + dz, YARICAP)
	if not ana_ok and _kose_kay(dx, dz, ana_x):
		return true
	# önce asıl gidilen yön; köşeden kaydıysa birkaç adım geri çekilmesin (yerinde sayıyordu)
	if _kay_n > 0:
		_kay_n -= 1
		if ana_x == _kay_x and (dz if ana_x else dx) * _kay_y < 0.0:
			if ana_x:
				dz = 0.0
			else:
				dx = 0.0
	for x_mi in ([true, false] if ana_x else [false, true]):
		if x_mi and dx != 0.0 and bos_mu(px + dx, pz, YARICAP):
			px += dx
			m = true
		elif not x_mi and dz != 0.0 and bos_mu(px, pz + dz, YARICAP):
			pz += dz
			m = true
	if not m:
		for x_mi in ([true, false] if ana_x else [false, true]):
			if _dar_gec(dx if x_mi else dz, x_mi):
				return true
	return m


## Yarım metrelik aralık (bankla direk, çitle kaya arası): gözle geçilir görünüyor, gövde ortaya hizalanıp sığar
const DAR := 0.24


func _dar_gec(d: float, x_mi: bool) -> bool:
	if absf(d) < 0.0001 or bolge.begins_with("hapis"):      # hapishanede dar aralıklar bilerek kapalı
		return false
	var yan := pz if x_mi else px
	var ileri := (px if x_mi else pz) + d
	var en := INF
	for h in [floorf(yan * 2.0) * 0.5 + 0.25, floorf((yan - 0.25) * 2.0) * 0.5 + 0.25, floorf((yan + 0.25) * 2.0) * 0.5 + 0.25]:
		if absf(h - yan) < absf(en - yan) and (bos_mu(ileri, h, DAR) if x_mi else bos_mu(h, ileri, DAR)) and (bos_mu(px, h, DAR) if x_mi else bos_mu(h, pz, DAR)):
			en = h
	if en == INF:
		return false
	var k := move_toward(yan, en, absf(d))
	if x_mi:
		pz = k
	else:
		px = k
	if absf(k - en) < 0.008:
		if x_mi:
			pz = en
			px = ileri
		else:
			px = en
			pz = ileri
	return true


## Kesilen / kırılan ağaç, kaya, hurdanın yeri açılır
func _dugum_ac(n: Dictionary) -> void:
	for j in range(floori((n.z - 0.35) * 2), ceili((n.z + 0.35) * 2)):
		for i in range(floori((n.x - 0.35) * 2), ceili((n.x + 0.35) * 2)):
			engel[j * R2 + i] = 0
	_dugum_ek_ac(n)


func _dugum_ek_ac(n: Dictionary) -> void:
	for h in n.get("ek", []):
		engel[h] = 0
	n.erase("ek")


func _dugum_ek_hepsi() -> void:
	cila_yon.kur(self)
	preload("res://kodlar/ayrinti.gd").kur(self)
	ic_arka = preload("res://kodlar/ic_arka.gd").new()
	add_child(ic_arka)
	ic_arka.kur(self)
	for n in dugumler:
		_dugum_ek(n)


## Kayanın, hurdanın görünen gövdesi 70 cm'lik engelinden taşıyordu: içine girilebiliyordu. Gövdenin örttüğü kareler de kapanır.
func _dugum_ek(n: Dictionary) -> void:
	if not n.alive or not n.type in ["rock", "scrap"] or n.mi.mesh == null:
		return
	if bolge == "hapishane" and Vector2(n.x - 28.6, n.z - 58.4).length() < 0.6:   # dar geçit: kapanırsa arkasına geçilemiyor
		return
	_dugum_ek_ac(n)
	var ab: AABB = n.mi.mesh.get_aabb()
	var ters: Transform3D = n.t.affine_inverse()
	var l: Array = []
	for j in range(floori((n.z - 1.6) * 2), ceili((n.z + 1.6) * 2)):
		for i in range(floori((n.x - 1.6) * 2), ceili((n.x + 1.6) * 2)):
			if i < 0 or j < 0 or i >= R2 or j >= R2 or engel[j * R2 + i] != 0:
				continue
			var m := Vector2(i * 0.5 + 0.25, j * 0.5 + 0.25)
			var q: Vector3 = ters * Vector3(m.x, 0, m.y)
			if q.x < ab.position.x + 0.03 or q.x > ab.end.x - 0.03 or q.z < ab.position.z + 0.03 or q.z > ab.end.z - 0.03:
				continue
			if m.distance_to(Vector2(px, pz)) < 0.7 or (npc_yon != null and npc_yon.liste.any(func(k): return m.distance_to(Vector2(k.x, k.z)) < 0.7)):
				continue
			engel[j * R2 + i] = 1
			l.append(j * R2 + i)
	n["ek"] = l


var _kay_n := 0      # köşeden kaydıktan sonraki adımlar
var _kay_x := false
var _kay_y := 0.0


## Köşeye takılınca: yarım metre içinde geçit varsa karakter kendiliğinden ona doğru kayar
func _kose_kay(dx: float, dz: float, ana_x: bool) -> bool:
	var ana := dx if ana_x else dz
	var yan := dz if ana_x else dx
	if ana == 0.0 or absf(yan) > absf(ana) * 0.75:   # çapraz iten zaten duvar boyunca kayıyor
		return false
	var il := signf(ana) * maxf(absf(ana), 0.12)
	var hiz := Vector2(dx, dz).length() * 0.85
	var yonler: Array = [1.0, -1.0] if yan >= 0.0 else [-1.0, 1.0]
	var suren := _kay_n > 0 and ana_x == _kay_x   # kaymaya başladığı yönü bırakmasın
	for k in (10 if suren else 5):
		var s := 0.1 * (k % 5 + 1)
		for y in ([_kay_y if k < 5 else -_kay_y] if suren else yonler):
			var ox := 0.0 if ana_x else float(y)
			var oz := float(y) if ana_x else 0.0
			if not bos_mu(px + ox * s + (il if ana_x else 0.0), pz + oz * s + (0.0 if ana_x else il), YARICAP):
				continue
			var ad := minf(hiz, s)
			if bos_mu(px + ox * ad, pz + oz * ad, YARICAP):
				px += ox * ad
				pz += oz * ad
				_kay_n = 6
				_kay_x = ana_x
				_kay_y = y
				return true
	return false


# ---------------- sahne ----------------
func _ortam_kur() -> void:
	ortam = Environment.new()
	ortam.background_mode = Environment.BG_COLOR
	ortam.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	ortam.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = ortam
	add_child(we)
	cam = Camera3D.new()
	cam.fov = rad_to_deg(0.95)
	cam.near = 0.3
	cam.far = 140.0
	add_child(cam)
	var sd: Array = veri.sun
	RenderingServer.global_shader_parameter_set("mz_sun_dir", Vector3(sd[0], sd[1], sd[2]))


## Öğretici alanı: glb yok, zemini koddan çiz (web'deki toprak/çim tonları)
func _ogretici_zemin() -> void:
	var n := int(veri.N)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for j in n:
		for i in n:
			var cx := i + 0.5
			var cz := j + 0.5
			var d := Vector2(cx - 24.0, cz - 38.0).length()
			var ot := clampf((d - 6.0) / 14.0, 0.0, 1.0)
			var yama := 0.5 + 0.5 * sin(cx * 0.55 + sin(cz * 0.37) * 2.0) * sin(cz * 0.61 + cx * 0.21)
			var toprak := Color(0.37, 0.31, 0.23)
			var cim := Color(0.27, 0.34, 0.18)
			var c := toprak.lerp(cim, clampf(ot * 0.7 + yama * 0.35, 0.0, 1.0))
			# patika: başlangıçtan kuzeye
			var yol := [Vector2(24, 42), Vector2(24, 30), Vector2(22, 22), Vector2(24, 14), Vector2(24, 6)]
			var pd := 99.0
			for k in yol.size() - 1:
				var a: Vector2 = yol[k]
				var b: Vector2 = yol[k + 1]
				var t := clampf(((Vector2(cx, cz) - a).dot(b - a)) / (b - a).length_squared(), 0.0, 1.0)
				pd = minf(pd, (Vector2(cx, cz) - (a + (b - a) * t)).length())
			if pd < 1.7:
				c = c.lerp(Color(0.50, 0.43, 0.31), 0.8 * (1.0 - pd / 1.7))
			var v := rng.randf_range(0.97, 1.03)
			c = Color(c.r * v, c.g * v, c.b * v)
			st.set_normal(Vector3.UP)
			st.set_color(c)
			for q in [Vector2(0, 0), Vector2(0, 1), Vector2(1, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
				st.add_vertex(Vector3(i + q.x, 0, j + q.y))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = Modeller.mat(false)
	add_child(mi)


func _inis_zemin() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 911
	for j in range(-14, 34):
		for i in range(-14, 34):
			var cx := i + 0.5
			var cz := j + 0.5
			var d := Vector2(cx - 10.0, cz - 12.0).length()
			var yama := 0.5 + 0.5 * sin(cx * 0.55 + sin(cz * 0.37) * 2.0) * sin(cz * 0.61 + cx * 0.21)
			var c := Color(0.37, 0.31, 0.23).lerp(Color(0.27, 0.34, 0.18), clampf((d - 3.0) / 7.0 * 0.7 + yama * 0.35, 0.0, 1.0))
			var pd := absf(cx - 10.0 - sin(cz * 0.5) * 0.5)
			if pd < 1.6 and cz < 12.0:
				c = c.lerp(Color(0.50, 0.43, 0.31), 0.85 * (1.0 - pd / 1.6))
			var v := rng.randf_range(0.97, 1.03)
			st.set_normal(Vector3.UP)
			st.set_color(Color(c.r * v, c.g * v, c.b * v))
			for q in [Vector2(0, 0), Vector2(0, 1), Vector2(1, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
				st.add_vertex(Vector3(i + q.x, 0, j + q.y))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = Modeller.mat(false)
	add_child(mi)


func _dunya_kur() -> void:
	if bolge == "inis" and not ResourceLoader.exists("res://varliklar/inis_1.glb"):
		_inis_zemin()
		return
	if bolge == "kurtbeli":
		preload("res://kodlar/suru.gd").zemin(self)
		return
	if bolge == "tesis":
		preload("res://kodlar/tesis.gd").zemin(self)
		return
	if bolge in ["burgaz", "korkuteli", "fabrika", "panematikos"] or bolge in Oturum.YAN:
		preload("res://kodlar/ada.gd").zemin(self)
		return
	if bolge in ["hapishane", "sessiz_vadi"]:
		preload("res://kodlar/ada.gd").zemin(self)
	if bolge.begins_with("hapis"):
		HAPIS.ic_gor(self)
		return
	if bolge == "sessiz_vadi":
		return
	if bolge == "ogretici":
		if OGR_GOR.yeni_mi():
			OGR_GOR.zemin(self)
		else:
			_ogretici_zemin()
		return
	for yol in ["res://varliklar/" + bolge + "_1.glb", "res://varliklar/" + bolge + "_2.glb", "res://varliklar/" + bolge + "_3.glb"]:
		if not ResourceLoader.exists(yol):
			yol = yol.replace(".glb", ".scn")
		if not ResourceLoader.exists(yol):
			continue
		var d: Node3D = (load(yol) as PackedScene).instantiate()
		add_child(d)
		for c in d.get_children():
			if c is MeshInstance3D:
				if c.name == "sea":
					Modeller.boya(c, false, Color(0.92, 0.97, 1.02))
					for si in c.mesh.get_surface_count():
						(c.get_surface_override_material(si) as ShaderMaterial).set_shader_parameter("mz_deniz", 1.0)
				else:
					Modeller.boya(c, false, Color(1.07, 0.98, 0.86))
					if GORUNUM.yeni_mi():
						GORUNUM.boya(c)


static func _tr(x: float, y: float, z: float, yaw := 0.0, s := 1.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s, s)), Vector3(x, y, z))


func _objeler_kur() -> void:
	# ağaçlar, kayalar, hurdalar ve yerdeki toplanabilirler. Web'deki gibi yalnız oyuncunun
	# çevresindekiler çizilir (kameraya çok yakın ağaçlar görüşü kapatmasın diye).
	for n in veri.nodes:
		var agac: bool = n[0] == "tree"
		var t := _tr(n[2], 0, n[3], n[4], n[5])
		var ad: String = n[1]
		if n[0] == "rock":   # dört ayrı kaya, yerine göre
			ad = "rock_%d" % (absi(int(n[2] * 7.3) * 31 + int(n[3] * 5.1) * 17) % 4)
		var mi := _tek(ad, t, ATMOS.agac_tonu(bolge, n[2], n[3]) if agac else Color(1, 1, 1), 0.0, agac)
		var g := MeshInstance3D.new()
		g.mesh = Modeller.golge_mesh(ad)
		g.transform = t
		add_child(g)
		var kutuk: MeshInstance3D = null
		if n[0] == "tree" or n[0] == "dead":
			kutuk = _tek("stump", t)
			kutuk.visible = false
		dugumler.append({"type": n[0], "x": float(n[2]), "z": float(n[3]), "hp": int(n[6]), "max": int(n[6]),
			"alive": true, "hit": 0.0, "mi": mi, "g": g, "kutuk": kutuk, "t": t})
	for p in veri.pickups:
		var mi := _tek(p[1], _tr(p[2], 0, p[3], p[4], p[5]))
		toplananlar.append({"kind": p[0], "x": float(p[2]), "z": float(p[3]), "alive": true, "mi": mi})
	_gorunurluk(true)


func _gorunurluk(zorla := false) -> void:
	if not zorla and Vector2(px - _son_gx, pz - _son_gz).length() < 0.6:
		return
	_son_gx = px
	_son_gz = pz
	var bx := ic_orig.x if ic and ic_orig is Vector2 else px       # içerideyken kapının önü çizilir (ic_arka.gd)
	var bz := ic_orig.y if ic and ic_orig is Vector2 else pz
	for n in dugumler:
		var x: float = n.x
		var z: float = n.z
		var gor := absf(x - bx) < 13.6 and z - bz < 12.6 and bz - z < 22.6
		n.mi.visible = gor and n.alive
		if n.kutuk:
			n.kutuk.visible = gor and not n.alive
		n.g.visible = n.alive and absf(x - bx) < 13.0 and absf(z - bz + 4.0) < 16.0
	for p in toplananlar:
		p.mi.visible = p.alive and absf(p.x - px) < 13.6 and p.z - pz < 12.6 and pz - p.z < 22.6


func _diger_objeler() -> void:
	var gruplar := {}   # süs ağaçları/çalılar: 16 m'lik karelerde tek çizimle
	for dd in (OGR_GOR.susler(self) if bolge == "ogretici" and OGR_GOR.yeni_mi() else veri.get("deco", [])):
		_gruba(gruplar, dd[0], _tr(dd[1], 0, dd[2], dd[3], dd[4]), Color.WHITE)
	if GORUNUM.yeni_mi() and not bolge in ["ogretici", "inis", "tesis"] and not bolge.begins_with("hapis"):
		for dd in GORUNUM.tutamlar(self):
			_gruba(gruplar, dd[0], _tr(dd[1], 0, dd[2], dd[3], dd[4]), Color.WHITE)
	if GORUNUM.yeni_mi():
		for dd in GORUNUM.otlar(self):
			_gruba(gruplar, dd[0], _tr(dd[1], 0, dd[2], dd[3], dd[4]), dd[5])
	var cy := "res://veri/%s_cali.json" % bolge
	var kap := 1.0
	if not FileAccess.file_exists(cy):   # diğer bölgeler: eski kutu çalıyı örten yeni çalı
		cy = "res://veri/cali/%s.json" % bolge
		kap = 1.12
	if FileAccess.file_exists(cy) and Modeller.var_mi("cali_0"):
		cali_yer = JSON.parse_string(FileAccess.get_file_as_string(cy))
		var gp: Dictionary = veri.pond if veri.pond else {}
		if not gp.is_empty():   # göletin içinde çalı bitmesin
			cali_yer = cali_yer.filter(func(c): return pow((c[0] - gp.x) / (gp.rx + 0.45), 2) + pow((c[1] - gp.z) / (gp.rz + 0.45), 2) > 1.0)
		for c in cali_yer:
			_gruba(gruplar, "cali_%d" % int(c[5]), _tr(c[0], 0, c[1], c[2], c[3] * kap), Color(c[4], c[4], c[4]))
	_gruplari_kur(gruplar)
	# tabelalar
	for s in veri.signs:
		Modeller.golge_tak(_tek(s[0], _tr(s[1], 0, s[2], 0, s[3])))
	# gölet
	var pd: Dictionary = veri.pond
	if pd:
		var gl := _tek("pond", _tr(pd.x, 0, pd.z), Color(0.92, 0.95, 1))
		_tek("kamis", _tr(pd.x, 0, pd.z))
		for si in (gl.mesh.get_surface_count() if gl != null else 0):
			(gl.mesh.surface_get_material(si) as ShaderMaterial).set_shader_parameter("mz_deniz", 2.0)
	# ateş varilleri
	for f in veri.fires + veri.get("kampAtes", []):
		var al := preload("res://kodlar/ates.gd").new()
		al.position = Vector3(f[0], f[2] if f.size() > 2 else 0.62, f[1])
		al.olcek = 1.15 if al.position.y < 0.3 else 0.9
		al.add_to_group("alev")
		add_child(al)
	# tekneler
	for b in veri.boats:
		if b.start and bolge == "sessiz_vadi":
			continue  # nehirdeki tekne kaldirildi; adaya gecis yolu degisecek
		var ad := "boatG" if b.dock else ("yachtB" if b.start else "boatB")
		var y := -0.1 if (b.dock or b.sea) else 0.0
		_tek(ad, _tr(b.x, y, b.z, 1.5708))


## Bölümün kendi müziği (ses.gd MUZIK_YOL); boşsa gündüz/gece
func _bolum_muzigi() -> String:
	if final_yon != null and final_yon.aktif() and final_yon.b() < 12:
		return "final"
	if bolge == "kurtbeli" and not _bayrak.has("krt_bitti"):
		return "suru"
	return "tesis" if bolge == "tesis" else ""


func _gruba(g: Dictionary, ad: String, t: Transform3D, renk: Color) -> void:
	var b := 16.0
	var gp: Dictionary = veri.pond if veri.pond else {}
	if not gp.is_empty() and (ad.begins_with("cimTutam") or ad.begins_with("ot_") or ad.begins_with("cali_")):   # göletin içinde ot, çalı bitmesin
		var pay := 0.75 if ad.begins_with("cali_") else 0.1
		if pow((t.origin.x - gp.x) / (gp.rx + pay), 2) + pow((t.origin.z - gp.z) / (gp.rz + pay), 2) < 1.0:
			return
	if ad.begins_with("tree_"):   # aynı modelli olanlar tek çizim, küçük kare ekran dışını çizdirmez
		ad = Modeller.agac_ad(ad)
		b = 7.0
	var k := "%s|%d|%d" % [ad, floori(t.origin.x / b), floori(t.origin.z / b)]
	if not g.has(k):
		g[k] = []
	g[k].append([t, renk])


func _gruplari_kur(g: Dictionary) -> void:
	for k in g:
		var m := Modeller.mesh(str(k).get_slice("|", 0))
		if m == null:
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = m
		mm.instance_count = g[k].size()
		var orta: Vector3 = g[k][0][0].origin
		for i in g[k].size():
			var t: Transform3D = g[k][i][0]
			t.origin -= orta
			mm.set_instance_transform(i, t)
			mm.set_instance_color(i, g[k][i][1])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.position = orta
		add_child(mi)
		var gad := str(k).get_slice("|", 0)
		var bitki: Dictionary = {}
		if gad.begins_with("cimTutam") or gad.begins_with("ot_") or gad.begins_with("cali_") or gad == "sprout":
			bitki = {"mm": mm, "gm": null, "o": orta, "cali": gad.begins_with("cali_")}
			_bitkiler.append(bitki)
		if not gad.begins_with("cimTutam") and not gad.begins_with("ot_") and gad != "sprout":
			var gm := MultiMesh.new()
			gm.transform_format = MultiMesh.TRANSFORM_3D
			gm.mesh = Modeller.golge_mesh(gad)
			gm.instance_count = mm.instance_count
			var gi := MultiMeshInstance3D.new()
			gi.multimesh = gm
			gi.position = orta
			for i in mm.instance_count:
				var tt0: Transform3D = g[k][i][0]
				tt0.origin -= orta
				gm.set_instance_transform(i, tt0)
			add_child(gi)
			if not bitki.is_empty():
				bitki.gm = gm


var _bitkiler: Array = []   # çalı ve ot kümeleri: yapı kurulunca altındakiler temizlenir


## Yapının altında kalan çalı ve otları kaldırır (hx, hz: yarı boylar, r: dönüş)
func bitki_temizle(x: float, z: float, r: float, hx: float, hz: float) -> void:
	var c := cos(r)
	var s := sin(r)
	var ic_mi := func(px_: float, pz_: float, pay: float) -> bool:
		var dx := px_ - x
		var dz := pz_ - z
		return absf(dx * c - dz * s) < hx + pay and absf(dx * s + dz * c) < hz + pay
	for b in _bitkiler:
		if absf(b.o.x - x) > 24.0 or absf(b.o.z - z) > 24.0:
			continue
		var mm: MultiMesh = b.mm
		for i in mm.instance_count:
			var t := mm.get_instance_transform(i)
			if t.basis.get_scale().x > 0.001 and ic_mi.call(b.o.x + t.origin.x, b.o.z + t.origin.z, 0.5 if b.cali else 0.08):
				t.basis = Basis.from_scale(Vector3.ONE * 0.0001)
				t.origin.y = -5.0
				mm.set_instance_transform(i, t)
				if b.gm != null:
					b.gm.set_instance_transform(i, t)
	cali_yer = cali_yer.filter(func(q): return not ic_mi.call(float(q[0]), float(q[1]), 0.5))


func _tek(ad: String, t: Transform3D, tint := Color(1, 1, 1), emit := 0.0, occ := false) -> MeshInstance3D:
	var m := Modeller.mesh(ad, occ, tint, emit)
	if m == null:
		return null
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.transform = t
	add_child(mi)
	return mi


func _golge_mat(a: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = GOLGE
	m.set_shader_parameter("alpha", a)
	return m


## Yeni oyun: uçuş konuşması, halatla iniş, sonra oyun
func _hizli_basla() -> void:
	Oturum.giris = false
	_bayrak["tanV"] = 1   # adını bilmediğimiz kişi tanışana kadar adsız görünür
	fx = 0.0
	fz = 1.0
	aletler.append({"id": "tabanca", "dur": 0.0})
	alet_i = aletler.size() - 1
	envanter["sarjor"] = 1
	mag = 8   # tabanca dolu gelsin
	if DisplayServer.get_name() == "headless" and not "--ucus" in OS.get_cmdline_user_args():   # testler konuşmayı beklemesin
		_inis_basla()
	else:
		preload("res://kodlar/ucus.gd").new().kur(self, _inis_basla)


func _inis_basla() -> void:
	if ResourceLoader.exists("res://varliklar/heli/heli_5.glb"):
		heli_sahne = preload("res://kodlar/heli_giris.gd").new()
		heli_sahne.kur(self)
	pusu_yon.basla()
	inis_yon.baslat()
	var j: Dictionary = Oturum.meslek()
	var son := func(sn: float, f: Callable) -> void:   # oyun duraklarsa beklesin
		get_tree().create_timer(sn, false).timeout.connect(f)
	son.call(5.6, func() -> void: ipucu("Rasim gitti. Sesini duyan ne varsa buraya geliyor."))
	son.call(16.0, func() -> void: hud.duyur("%s · %s" % [j.n, j.ab], j.abd, 3.2))


func _oyuncu_kur() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--meslek="):
			Oturum.meslek_i = int(a.substr(9))
	px = veri.start.x
	pz = veri.start.z
	cam_x = px
	cam_z = pz
	oyuncu = KARAKTER.new()
	add_child(oyuncu)
	oyuncu.ten = Color(Oturum.CILTLER[Oturum.cilt_i])
	oyuncu.sac = Color(Oturum.SACLAR[Oturum.sac_i])
	oyuncu.kur(Oturum.cins, Oturum.meslek_id(), false, true)
	oyuncu.katman_kur(Oturum.cins, Oturum.meslek_id())
	golge = MeshInstance3D.new()
	golge.mesh = Modeller._meshler_ham.get("shadow")
	golge.material_override = _golge_mat(0.35)
	add_child(golge)
	# alınabilecek eşyanın etrafındaki ince halka (web: meshes.ring)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 12:
		var a := k / 12.0 * TAU
		var b := (k + 1) / 12.0 * TAU
		var p1 := Vector3(cos(a) * 0.66, 0.03, sin(a) * 0.66)
		var p2 := Vector3(cos(a) * 0.7, 0.03, sin(a) * 0.7)
		var p3 := Vector3(cos(b) * 0.7, 0.03, sin(b) * 0.7)
		var p4 := Vector3(cos(b) * 0.66, 0.03, sin(b) * 0.66)
		for v in [p1, p2, p3, p1, p3, p4]:
			st.add_vertex(v)
	halka_mat = StandardMaterial3D.new()
	halka_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halka_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halka_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	halka_mat.no_depth_test = false
	halka_mat.albedo_color = Color(1, 0.2, 0.16, 0.31)
	halka = MeshInstance3D.new()
	halka.mesh = st.commit()
	halka.material_override = halka_mat
	halka.visible = false
	add_child(halka)


# ---------------- arayüz ----------------
func _doku(ad: String) -> Texture2D:
	return load("res://varliklar/arayuz/" + ad + ".png")


func _arayuz_kur() -> void:
	hud = HUD.new()
	add_child(hud)
	hud.cam = cam
	var cl := CanvasLayer.new()
	add_child(cl)
	var kok := Control.new()
	kok.set_anchors_preset(Control.PRESET_FULL_RECT)
	kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(kok)
	arayuz_kok = kok
	var gr := Gradient.new()
	gr.set_color(0, Color(0.35, 0.63, 0.16, 0.0))
	gr.set_color(1, Color(0.27, 0.55, 0.12, 0.95))
	gr.set_offset(0, 0.45)
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.8)
	gt.width = 128
	gt.height = 128
	zehir_vig = TextureRect.new()
	zehir_vig.texture = gt
	zehir_vig.set_anchors_preset(Control.PRESET_FULL_RECT)
	zehir_vig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	zehir_vig.stretch_mode = TextureRect.STRETCH_SCALE
	zehir_vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zehir_vig.modulate.a = 0.0
	kok.add_child(zehir_vig)
	stick = TextureRect.new()
	stick.texture = _doku("hud/cubuk")
	stick.size = Vector2(118, 118)
	stick.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(stick)
	knob = TextureRect.new()
	knob.texture = _doku("hud/topuz")
	knob.size = Vector2(54, 56)
	knob.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(knob)
	btn_kos = _dugme(kok, "hud/kos", "hud/kos_on", 11, 169, 54)
	btn_kos.toggled.connect(func(v: bool) -> void: _kos(v))
	btn_egil = _dugme(kok, "hud/egil", "hud/egil_on", 65, 169, 54)
	btn_egil.toggled.connect(func(v: bool) -> void: _egil(v))
	for b in [btn_kos, btn_egil]:   # basılıyken konuşma açılırsa parmağın kalktığını duysun
		b.process_mode = Node.PROCESS_MODE_ALWAYS
	# AL / ARA düğmesi (yakında alınacak bir şey varken yanar)
	btn_el = _dugme(kok, "hud/el", "hud/el_on", 86, 113, 66)
	btn_el.toggle_mode = false
	# Konuşma basınca açılıp oyunu durduruyor; düğme parmağın kalktığını yine duymalı, yoksa sonraki basışı yutuyor
	btn_el.process_mode = Node.PROCESS_MODE_ALWAYS
	btn_el.button_down.connect(func() -> void:
		if not get_tree().paused:
			etkilesim())
	el_yazi = hud.etiket(10, 800)
	el_yazi.text = "AL"
	el_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	el_yazi.anchor_left = 1
	el_yazi.anchor_right = 1
	el_yazi.anchor_top = 1
	el_yazi.anchor_bottom = 1
	el_yazi.offset_left = -119 - 50
	el_yazi.offset_right = -119 + 50
	el_yazi.offset_top = -120
	el_yazi.offset_bottom = -106
	kok.add_child(el_yazi)
	# büyük vuruş düğmesi
	btn_vur = _dugme(kok, "hud/vur", "hud/vur_dn", 6, 69, 94)
	btn_vur.toggle_mode = false
	btn_vur.process_mode = Node.PROCESS_MODE_ALWAYS
	btn_vur.button_down.connect(func() -> void:
		if get_tree().paused:
			return
		vur_basili = true
		vur())
	btn_vur.button_up.connect(func() -> void: vur_basili = false)
	var ic := TextureRect.new()
	vur_ic = ic
	ic.texture = _doku("el")
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.set_anchors_preset(Control.PRESET_CENTER)
	ic.offset_left = -26
	ic.offset_right = 26
	ic.offset_top = -26
	ic.offset_bottom = 26
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn_vur.add_child(ic)
	vur_ad = hud.etiket(9, 800)
	vur_ad.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	vur_ad.anchor_left = 0.0
	vur_ad.anchor_right = 1.0
	vur_ad.offset_left = 0
	vur_ad.offset_right = 0
	vur_ad.visible = false
	vur_ad.offset_top = -26
	vur_ad.offset_bottom = -12
	vur_ad.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vur_ad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn_vur.add_child(vur_ad)
	ammo_l = hud.etiket(12, 900)
	ammo_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ammo_l.anchor_right = 1.0
	ammo_l.anchor_top = 0.5
	ammo_l.anchor_bottom = 0.5
	ammo_l.offset_top = 11
	ammo_l.offset_bottom = 27
	ammo_l.visible = false
	btn_vur.add_child(ammo_l)
	vur_dur = Control.new()
	vur_dur.set_anchors_preset(Control.PRESET_FULL_RECT)
	vur_dur.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vur_dur.draw.connect(func() -> void:
		var t: Dictionary = alet()
		var mx: float = ESYAVERI.ALET[t.id].max
		if mx <= 0:
			return
		var f: float = clampf(float(t.dur) / mx, 0.0, 1.0)
		var c := vur_dur.size / 2.0
		var r: float = 37.0
		vur_dur.draw_arc(c, r, -PI / 2, -PI / 2 + f * TAU, 48, Color("#9cb84a") if f > 0.3 else Color("#e0483a"), 3.0))
	btn_vur.add_child(vur_dur)
	if Oturum.ayar.sol:
		for c in [btn_kos, btn_egil, btn_el, btn_vur, el_yazi]:
			var sol: float = -c.offset_right
			var sag: float = -c.offset_left
			c.anchor_left = 0.0
			c.anchor_right = 0.0
			c.offset_left = sol
			c.offset_right = sag
	duraklat = DURAKLAT.new()
	add_child(duraklat)
	duraklat.kur(self)
	canta_ui = CANTA.new()
	add_child(canta_ui)
	canta_ui.kur(self)
	if Oturum.admin_acik:
		admin_n = ADMIN.new()
		add_child(admin_n)
		admin_n.kur(self)
	get_viewport().size_changed.connect(_joy_eve)
	_joy_eve()


func _dugme(kok: Control, normal: String, basili: String, sag: float, alt: float, boy: float) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = _doku(normal)
	b.texture_pressed = _doku(basili)
	b.toggle_mode = true
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.anchor_left = 1.0
	b.anchor_right = 1.0
	b.anchor_top = 1.0
	b.anchor_bottom = 1.0
	b.offset_left = -sag - boy
	b.offset_right = -sag
	b.offset_top = -alt - boy
	b.offset_bottom = -alt
	b.focus_mode = Control.FOCUS_NONE
	kok.add_child(b)
	return b


func _kos(v: bool) -> void:
	if v and yorgun:
		ipucu("Nefesin kesildi.")
		btn_kos.set_pressed_no_signal(false)
		return
	kosuyor = v
	if v:
		tut_say("run")
	if v and egiliyor:
		egiliyor = false
		btn_egil.set_pressed_no_signal(false)
	btn_kos.set_pressed_no_signal(v)


func _egil(v: bool) -> void:
	egiliyor = v
	if v:
		tut_say("crouch")
	if v and kosuyor:
		kosuyor = false
		btn_kos.set_pressed_no_signal(false)
	btn_egil.set_pressed_no_signal(v)


func _ekran() -> Vector2:
	return get_viewport().get_visible_rect().size


func _joy_eve() -> void:
	var e := _ekran()
	joy_x0 = (e.x - 63) if Oturum.ayar.sol else 63.0
	joy_y0 = e.y - 126
	_joy_ciz(0, 0)


func _joy_ciz(dx: float, dy: float) -> void:
	stick.position = Vector2(joy_x0 - 59, joy_y0 - 59)
	knob.position = Vector2(joy_x0 - 27 + dx, joy_y0 - 27 + dy)


var _joy_bos := 0.0


## iPhone Safari bazen parmağın kalkışını bildirmiyor: tarayıcıdaki gerçek dokunuşlarla karşılaştır
func _joy_denetle(dt: float) -> void:
	if not OS.has_feature("web"):
		return
	# dinleyici ilk kareden kurulur ki ilk dokunuş da sayılsın
	JavaScriptBridge.eval("""if (!window.__mzIzle) { window.__mzIzle = 1; window.__mzSol = -1; window.__mzSag = -1; var D = {};
		var g = function (e) { var i, t, n = {}, a = 0, b = 0;
			if (e.type === 'touchstart') { for (i = 0; i < e.changedTouches.length; i++) { t = e.changedTouches[i]; D[t.identifier] = t.clientX / window.innerWidth; } }
			for (i = 0; i < e.touches.length; i++) { t = e.touches[i]; if (t.identifier in D) { n[t.identifier] = D[t.identifier]; if (D[t.identifier] < 0.45) a++; if (D[t.identifier] > 0.55) b++; } }
			D = n; window.__mzSol = a; window.__mzSag = b; };
		['touchstart', 'touchend', 'touchcancel', 'touchmove'].forEach(function (k) { window.addEventListener(k, g, { capture: true, passive: true }); });
		window.addEventListener('blur', function () { D = {}; window.__mzSol = 0; window.__mzSag = 0; }); }""", true)
	if not joy_on:
		_joy_bos = 0.0
		return
	var n = JavaScriptBridge.eval("window.__mzSag" if Oturum.ayar.sol else "window.__mzSol", true)
	_joy_bos = _joy_bos + dt if n != null and int(n) == 0 else 0.0
	if _joy_bos > 0.2:
		joy_on = false
		joy_id = -1
		joy_dx = 0
		joy_dy = 0
		_joy_eve()


## Konuşma kutusu gibi arayüz parmağın kalkışını yutarsa joystik basılı kalmasın
func _input(ev: InputEvent) -> void:
	if joy_on and ev is InputEventScreenTouch and not ev.pressed and ev.index == joy_id:
		joy_on = false
		joy_id = -1
		joy_dx = 0
		joy_dy = 0
		_joy_eve()


func _unhandled_input(ev: InputEvent) -> void:
	if insa_yon != null and insa_yon.aktif != "":
		var pos := Vector2(-1, -1)
		if ev is InputEventScreenTouch and ev.pressed:
			pos = ev.position
		elif ev is InputEventScreenDrag:
			pos = ev.position
		elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			pos = ev.position
		elif ev is InputEventMouseMotion and (ev.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			pos = ev.position
		if pos.x >= 0:
			var e0 := _ekran()
			var joyda: bool = (pos.x > e0.x * 0.58 if Oturum.ayar.sol else pos.x < e0.x * 0.42) and pos.y > e0.y * 0.3
			if not joyda:
				insa_yon.dokun(pos)
				get_viewport().set_input_as_handled()
				return
	if ev is InputEventScreenTouch:
		var e := _ekran()
		if ev.pressed and (not joy_on or ev.index != joy_id):   # takılı kalan parmağın yerine yeni dokunuş geçer
			if (ev.position.x > e.x * 0.58 if Oturum.ayar.sol else ev.position.x < e.x * 0.42) and ev.position.y > e.y * 0.3:
				joy_on = true
				joy_id = ev.index
				joy_x0 = ev.position.x
				joy_y0 = ev.position.y
				joy_dx = 0
				joy_dy = 0
				_joy_ciz(0, 0)
		elif not ev.pressed and ev.index == joy_id:
			joy_on = false
			joy_id = -1
			joy_dx = 0
			joy_dy = 0
			_joy_eve()
	elif ev is InputEventScreenDrag and joy_on and ev.index == joy_id:
		var d: Vector2 = ev.position - Vector2(joy_x0, joy_y0)
		var mx := 52.0
		if d.length() > mx:
			d = d * (mx / d.length())
		joy_dx = d.x / mx
		joy_dy = d.y / mx
		_joy_ciz(d.x, d.y)
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.physical_keycode == KEY_SHIFT:
			_kos(not kosuyor)
		elif ev.physical_keycode == KEY_C:
			_egil(not egiliyor)
		elif ev.physical_keycode == KEY_SPACE:
			vur()
		elif ev.physical_keycode == KEY_E:
			etkilesim()



# ---------------- oyun kuralları (web: act / interact / give / addXP) ----------------
func ipucu(s: String) -> void:
	hud.ipucu_goster(s)


func alet() -> Dictionary:
	if alet_i < 0 or alet_i >= aletler.size():   # liste kısaldıysa ele dön
		alet_i = 0
	return aletler[alet_i]


static func gereken_xp(l: int) -> int:
	return roundi(30.0 * pow(l, 1.45))


static func yigin(k: String) -> int:
	return YIGIN.get(k, 20)


var nehir_yon
var arac_yon
const ARAC := preload("res://kodlar/arac.gd")
const DGL := [
	{"k": "odun", "n": 8, "t": "Odun topla", "h": "8 odun kes. Ağaç ve balta lazım."},
	{"k": "kill", "n": 5, "t": "Zombi avla", "h": "5 zombiyi alt et."},
	{"k": "loot", "n": 3, "t": "Bir yer ara", "h": "3 dolap, raf ya da kasa ara."},
	{"k": "fish", "n": 2, "t": "Balık tut", "h": "Gölde 2 balık tut."},
	{"k": "tas", "n": 6, "t": "Taş topla", "h": "6 taş kır. Kaya ve kazma lazım."},
	{"k": "cook", "n": 1, "t": "Yemek pişir", "h": "Ateşte 1 balık pişir."},
]
var dg_chip: Label


## Günlük hedef (web: dgCur / dgAdd). Gün değişince yenisi gelir.
# ---------------- öğretici (web: TUT) ----------------
func tut_say(k: String, n := 1) -> void:
	var t: Dictionary = _bayrak.get("tut", {})
	t[k] = int(t.get(k, 0)) + n
	_bayrak["tut"] = t


func tut_g(k: String) -> int:
	return int(_bayrak.get("tut", {}).get(k, 0))


func _alet_var(id: String) -> bool:
	for a in aletler:
		if a.id == id:
			return true
	return false


var _ogr_bx := 0.0
var _ogr_bz := 0.0
var _ogr_zombi := false
var _ogr_bitti := false


func _ogr_liste() -> Array:
	var e := func(k: String) -> int: return int(envanter.get(k, 0))
	return [
		{"t": "Yürü: joystick'i sürükle", "h": "Sol alttaki joystick ile en az 6 metre yürü.", "chk": func() -> bool: return Vector2(px - _ogr_bx, pz - _ogr_bz).length() > 6.0, "pr": func() -> String: return ""},
		{"t": "Koş: koşma düğmesine bas", "h": "Sağdaki koşucu düğmesi. Koşmak enerji harcar.", "chk": func() -> bool: return tut_g("run") > 0, "pr": func() -> String: return ""},
		{"t": "Eğil: eğil düğmesine bas", "h": "Eğilince zombiler seni uzaktan duymaz.", "chk": func() -> bool: return tut_g("crouch") > 0 and egiliyor, "pr": func() -> String: return ""},
		{"t": "Yerden 5 dal ve 3 taş topla", "h": "Yere yaklaş, AL'a bas.", "chk": func() -> bool: return e.call("dal") >= 5 and e.call("tas") >= 3, "pr": func() -> String: return "Dal %d/5 · Taş %d/3" % [mini(5, e.call("dal")), mini(3, e.call("tas"))]},
		{"t": "Çantanı aç", "h": "Alttaki çanta düğmesine bas, sonra kapat.", "chk": func() -> bool: return tut_g("bag") > 0 and not get_tree().paused, "pr": func() -> String: return ""},
		{"t": "Taş Balta yap", "h": "Üretim düğmesi > Taş Balta (3 dal + 2 taş).", "chk": func() -> bool: return _alet_var("tasBalta"), "pr": func() -> String: return "Dal %d/3 · Taş %d/2" % [e.call("dal"), e.call("tas")]},
		{"t": "Baltayla ağaç kes: 10 odun topla", "h": "Baltayı seç, ağaca yaklaş, vur.", "chk": func() -> bool: return e.call("odun") >= 10, "pr": func() -> String: return "Odun %d/10" % mini(10, e.call("odun"))},
		{"t": "Kamp ateşi kur", "h": "İnşa > Kamp Ateşi (5 odun + 3 taş).", "chk": func() -> bool: return insa_yon.say("fire") > 0, "pr": func() -> String: return "Odun %d/5 · Taş %d/3" % [mini(5, e.call("odun")), mini(3, e.call("tas"))]},
		{"t": "Yumurtayı ateşte pişir", "h": "Ateşe yaklaş, PİŞİR'e bas.", "chk": func() -> bool: return tut_g("cooked") > 0, "pr": func() -> String: return ""},
		{"t": "Baraka yerleştir", "h": "Tezgâh düğmesi > İnşa > Baraka. Ekrana sürükleyerek yerini seç.", "chk": func() -> bool: return insa_yon.say("home") > 0, "pr": func() -> String: return "Odun %d/10 · Dal %d/4 · Taş %d/3 · Kumaş %d/4" % [mini(10, e.call("odun")), mini(4, e.call("dal")), mini(3, e.call("tas")), mini(4, e.call("kumas"))]},
		{"t": "Barakanın kapısına yürü, içeri gir", "h": "Kapıya yaklaş, GİR'e bas.", "chk": func() -> bool: return ic, "pr": func() -> String: return ""},
		{"t": "Zombiyi yürüyerek vur", "h": "Kuzeyde zombiler var. Yaklaşınca otomatik vurur.", "chk": func() -> bool: return tut_g("auto") > 0, "pr": func() -> String: return ""},
		{"t": "Tabancayla ateş et", "h": "Tabanca çantana eklendi. Alet seç, büyük düğmeye bas.", "chk": func() -> bool: return tut_g("shot") > 0, "pr": func() -> String: return ""},
		{"t": "Bir zombiyi öldür", "h": "Yakın dövüş ya da tabancayla.", "chk": func() -> bool: return oldurulen >= 1, "pr": func() -> String: return ""},
	]


func tut_liste() -> Array:
	if bolge == "ogretici":
		return _ogr_liste()
	var e := func(k: String) -> int: return int(envanter.get(k, 0))
	return [
		{"t": "Yerden 5 dal ve 3 taş topla", "h": "Yere yaklaş, AL’a bas.", "chk": func() -> bool: return e.call("dal") >= 5 and e.call("tas") >= 3, "pr": func() -> String: return "Dal %d/5 · Taş %d/3" % [mini(5, e.call("dal")), mini(3, e.call("tas"))]},
		{"t": "Menüyü aç, Taş Balta yap", "h": "Menü > Üretim > Taş Balta.", "chk": func() -> bool: return _alet_var("tasBalta"), "pr": func() -> String: return "Dal %d/3 · Taş %d/2" % [e.call("dal"), e.call("tas")]},
		{"t": "Baltayla ağaç kes: 5 odun topla", "h": "Baltayı seç, ağaca yaklaş, vur.", "chk": func() -> bool: return e.call("odun") >= 5, "pr": func() -> String: return "Odun %d/5" % mini(5, e.call("odun"))},
		{"t": "Zombiyi yürüyerek vur", "h": "Zombiye yaklaşınca otomatik vurur.", "chk": func() -> bool: return tut_g("auto") > 0, "pr": func() -> String: return ""},
		{"t": "Gürültüne dikkat et: eğil", "h": "Eğil düğmesine bas. Eğilince zombiler seni uzaktan duymaz.", "chk": func() -> bool: return tut_g("crouch") > 0 and egiliyor, "pr": func() -> String: return ""},
		{"t": "Mızrak yap: menzili uzun silah", "h": "Üretim: Sap Yap (3 dal + 2 odun), sonra Mızrak (1 sap + 1 taş).", "chk": func() -> bool: return _alet_var("mizrak"), "pr": func() -> String: return "Dal %d · Odun %d · Sap %d/1 · Taş %d/1" % [e.call("dal"), e.call("odun"), e.call("sap"), e.call("tas")]},
		{"t": "Taş Kazma yap ve kayayı kır", "h": "3 dal + 3 taş. Kaya taş ve demir verir.", "chk": func() -> bool: return _alet_var("tasKazma") and tut_g("rock") >= 2, "pr": func() -> String: return ("Kaya %d/2" % mini(2, tut_g("rock"))) if _alet_var("tasKazma") else ("Dal %d/3 · Taş %d/3" % [e.call("dal"), e.call("tas")])},
		{"t": "Boş konserve kutusunu bul", "h": "Yerde gri bir kutu var.", "chk": func() -> bool: return e.call("bosKonserve") > 0 or e.call("kirliSu") > 0 or tut_g("filled") > 0, "pr": func() -> String: return ""},
		{"t": "Gölete git, kutuya su doldur", "h": "Gölete yaklaş, KUTUYA DOLDUR’a bas.", "chk": func() -> bool: return tut_g("filled") > 0 or e.call("kirliSu") > 0, "pr": func() -> String: return ""},
		{"t": "Kamp ateşi kur", "h": "Menü > İnşa > Kamp Ateşi.", "chk": func() -> bool: return insa_yon.say("fire") > 0, "pr": func() -> String: return "Odun %d/5 · Taş %d/3" % [mini(5, e.call("odun")), mini(3, e.call("tas"))]},
		{"t": "Suyu ateşte kaynat", "h": "Ateşe yaklaş, KAYNAT’a bas.", "chk": func() -> bool: return tut_g("boiled") > 0, "pr": func() -> String: return ""},
		{"t": "Bir tavuk yakala", "h": "Tavuklar ürkek. Eğilip yavaşça yaklaş, YAKALA’ya bas.", "chk": func() -> bool: return e.call("tavuk") > 0 or tut_g("hen") > 0, "pr": func() -> String: return ""},
		{"t": "Haritayı aç", "h": "Sağ üstteki haritaya dokun, sonra kapat.", "chk": func() -> bool: return tut_g("map") > 0 and not get_tree().paused, "pr": func() -> String: return ""},
		{"t": "Baraka yerleştir", "h": "Menü > İnşa > Baraka. 10 odun + 4 dal.", "chk": func() -> bool: return insa_yon.say("home") > 0, "pr": func() -> String: return "Odun %d/10 · Dal %d/4" % [mini(10, e.call("odun")), mini(4, e.call("dal"))]},
		{"t": "Barakanın kapısına yürü, içeri gir", "h": "Kapıya yaklaş, GİR’e bas.", "chk": func() -> bool: return ic, "pr": func() -> String: return ""},
		{"t": "Şehre git ve bir binaya gir", "h": "Kapıya yaklaş, GİR’e bas. Nehrin köprüsü kırık: Usta Talha’ya sor, malzemeyi köprüye bırak.", "chk": func() -> bool: return not bina_yon.aktif.is_empty(), "pr": func() -> String: return ""},
		{"t": "Dolap, raf ve kasaları ara", "h": "Kasaya yaklaş, ARA’ya bas.", "chk": func() -> bool: return tut_g("looted") >= 2, "pr": func() -> String: return "Aranan %d/2" % mini(2, tut_g("looted"))},
		{"t": "Kuzeydeki kampı bul", "h": "Vadinin kuzeyinde duman izle. Cansel Hanım’la konuş.", "chk": func() -> bool: return int(_bayrak.get("cmp", 0)) > 0, "pr": func() -> String: return ""},
	]


var _tut_l: Array = []


func tut_aktif() -> bool:
	if _tut_l.is_empty():
		_tut_l = tut_liste()
	return int(_bayrak.get("tutI", _tut_l.size())) < _tut_l.size()


func tut_gorev() -> Dictionary:
	if not tut_aktif():
		return {}
	var i := int(_bayrak.get("tutI", 0))
	var st: Dictionary = _tut_l[i]
	var pr: String = st.pr.call()
	return {"t": "ÖĞRETİCİ %d/%d · %s" % [i + 1, _tut_l.size(), st.t], "h": str(st.h) + ("\n" + pr if pr != "" else ""), "pr": pr}


## Öğretici: dövüş bölümü başlayınca zombileri doğur, tabancayı ver
func _ogr_asama(i: int) -> void:
	if i == 9 and int(envanter.get("kumas", 0)) < 4:   # öğretici alanında kumaş yok
		ver("kumas", 4 - int(envanter.get("kumas", 0)))
		ipucu("Baraka için 4 kumaş çantana eklendi.")
	if i == 11 and not _ogr_zombi:
		_ogr_zombi = true
		for q in [[20.0, 10.0], [26.0, 9.0], [30.0, 12.0]]:
			zombi_yon.yarat(q[0], q[1], 3.0)
		aletler.append({"id": "tabanca", "dur": 0.0})
		envanter["sarjor"] = 1
		envanter["mermi"] = 12
		ipucu("Kuzeyden zombi sesleri geliyor!")


func _ogr_bitir() -> void:
	if _ogr_bitti:
		return
	_ogr_bitti = true
	var UIK := preload("res://kodlar/ui.gd")
	var cl := CanvasLayer.new()
	cl.layer = 40
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	var z := ColorRect.new()
	z.color = Color(0, 0, 0, 0.55)
	z.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(z)
	var m := CenterContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	z.add_child(m)
	var pc := PanelContainer.new()
	pc.custom_minimum_size.x = 290
	var lv := UIK.levha()
	lv.set_content_margin_all(24)
	pc.add_theme_stylebox_override("panel", lv)
	m.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	pc.add_child(v)
	var b := UIK.etiket("Öğretici bitti!", 26, UIK.KREM, 900)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	var t := UIK.etiket("Artık hazırsın. Ana oyuna geçebilir ya da burada denemeye devam edebilirsin.", 14, UIK.KREM, 600)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(t)
	UIK.ahsap = true
	var d := UIK.dugme("Ana menüye dön", true)
	d.pressed.connect(func() -> void:
		get_tree().paused = false
		Oturum.ogretici = false
		Oturum.bolge_ad = ""
		get_tree().change_scene_to_file("res://sahneler/menu.tscn"))
	v.add_child(d)
	var k := UIK.dugme("Burada kal")
	k.pressed.connect(cl.queue_free)
	v.add_child(k)
	UIK.ahsap = false
	add_child(cl)


func tut_tick() -> void:
	if olu or not tut_aktif() or (giris != null and giris.aktif):
		return
	var i := int(_bayrak.get("tutI", 0))
	if bolge == "ogretici" and i >= 11 and not ic and zombi_yon.liste.is_empty():   # hepsi öldüyse ya da kaybolduysa dövüş adımları takılmasın
		for k in 20:
			var p := Vector2(px, pz) + Vector2.from_angle(-PI * 0.5 + randf_range(-1.2, 1.2)) * 9.0
			if bos_mu(p.x, p.y, 0.4) and zombi_yon.liste.size() < 2:
				zombi_yon.yarat(p.x, p.y, 3.0)
	if _tut_l[i].chk.call():
		_bayrak["tutI"] = i + 1
		xp_ekle(15)
		Ses.cal("level", 0.7)
		if bolge == "ogretici":
			_ogr_asama(i + 1)
		if i + 1 >= _tut_l.size():
			if bolge == "ogretici":
				_ogr_bitir()
			else:
				hud.duyur("Öğretici bitti", "Artık özgürsün. Dikkatli ol.", 3.0)
		else:
			hud.duyur("Görev tamam", "+15 tecrübe", 1.6)
		dg_goster()


## Radyo yan görevi (web: rq): Cansel'den sonra en yakın binaya işaret konur, radyo orada çıkar.
const BTN := {"ev": "Ev", "market": "Market", "ofis": "Ofis", "depo": "Depo"}


func rq_ad() -> String:
	var rb: Dictionary = _bayrak.get("rqB", {})
	if rb.is_empty():
		return "bina"
	return str(rb.get("ad", "bina"))


func rq_tick() -> void:
	if olu or _gecis or get_tree().paused or hud == null or (giris != null and giris.aktif):
		return
	if int(_bayrak.get("cmp", 0)) <= 0 or _bayrak.has("atlas"):
		return
	if bolge == "sessiz_vadi" and not _bayrak.has("brg"):
		return   # binaların hepsi nehrin karşısında: önce köprü
	var rq := int(_bayrak.get("rq", 0))
	if rq == 2 and int(envanter.get("radyo", 0)) == 0 and not (_bayrak.get("olum", {}) as Dictionary).get("cont", {}).has("radyo"):
		rq = 0   # radyo kayboldu: yenisi çıksın
		_bayrak["rq"] = 0
		_bayrak.erase("rqPut")
	if rq == 0 and int(envanter.get("radyo", 0)) == 0 and not ic:
		var best = null
		var bd := 1.0e9
		for b in bina_yon.liste:
			if int(b.st) == 2:
				continue
			var d := Vector2(float(b.dx) - px, float(b.dz) - pz).length()
			var sc := d + 40.0 if d < 10.0 else d
			if sc < bd:
				bd = sc
				best = b
		if best == null:
			return
		var ad: String = str(best.nm) if best.nm != null else str(BTN.get(str(best.type), "bina"))
		_bayrak["rq"] = 1
		_bayrak["rqB"] = {"k": bolge, "bi": int(best.bi), "x": float(best.dx), "z": float(best.dz), "ad": ad}
		ipucu("Cansel Hanım telsizden söz etti… Atlas’ın sesini yakalamak için bir radyo bulmalıyım.")
		get_tree().create_timer(3.6).timeout.connect(func() -> void:
			hud.duyur("Yan görev: " + ad, "İçindeki dolapları ara. Yeri haritada işaretli.", 4.6)
			dg_goster())
	elif rq == 1:
		if int(envanter.get("radyo", 0)) > 0:
			_bayrak["rq"] = 2
			hud.duyur("Radyo bulundu!", "Aç bakalım, biri yayın yapıyor mu…", 3.2)
			xp_ekle(15)
			dg_goster()


func dg_cur() -> Dictionary:
	var d: Dictionary = _bayrak.get("dg", {})
	if d.is_empty() or int(d.d) != gun:
		d = {"d": gun, "i": (gun * 5 + (gun >> 1)) % DGL.size(), "p": 0, "ok": 0}
		_bayrak["dg"] = d
	return d


func dg_ekle(k: String, n: int) -> void:
	if basarim_yon != null:
		basarim_yon.say(k, n)
	var d := dg_cur()
	var g: Dictionary = DGL[int(d.i)]
	if int(d.ok) == 1 or g.k != k:
		return
	d["p"] = int(d.p) + n
	if int(d.p) >= int(g.n):
		d["p"] = int(g.n)
		d["ok"] = 1
		xp_ekle(20)
		var odul := "konserve" if gun % 2 == 1 else "bandaj"
		ver(odul, 1)
		hud.duyur("Günün hedefi tamam!", "+20 tecrübe, +1 " + str(ESYALAR.get(odul, [odul])[0]).to_lower(), 2.2)
	dg_goster()


func dg_goster() -> void:
	if dg_chip == null:
		return
	var d := dg_cur()
	var g: Dictionary = DGL[int(d.i)]
	var gt := "GÜNLÜK · %s %s" % [g.t, "✓" if int(d.ok) == 1 else "%d/%d" % [int(d.p), int(g.n)]]
	var mq := tut_gorev()
	if bolge == "ogretici":
		_dg_zemin(true)
		dg_chip.text = (str(mq.t).replace("ÖĞRETİCİ ", "") + "\n" + str(mq.h)) if not mq.is_empty() else "Serbest deneme"
		dg_chip.add_theme_color_override("font_color", Color("#f0d9a0"))
		return
	if mq.is_empty():
		mq = ana_gorev()
	var gunluk := "Günlük hedef: %s %s" % [g.t, "✓" if int(d.ok) == 1 else "%d/%d" % [int(d.p), int(g.n)]]
	if mq.is_empty():
		dg_chip.text = gunluk
	else:
		var ad := str(mq.t).replace("ÖĞRETİCİ ", "")
		TANIS.duydu(self, ad + " " + str(mq.h))
		var uz := ""
		var hd: Vector2 = ana_hedef() if not ic else Vector2.INF
		if hd != Vector2.INF:
			uz = " · %d m" % roundi(Vector2(hd.x - px, hd.y - pz).length())
		dg_chip.text = ad + uz + _malzeme_yazi(mq.get("m", {})) + (("\n" + str(mq.h) + "\n" + gunluk) if dg_acik else "")
	_dg_zemin(dg_acik)
	dg_chip.size.y = 0.0
	dg_chip.add_theme_color_override("font_color", Color("#9ad07a") if int(d.ok) == 1 and mq.is_empty() else KREM_Y)


## Görevin istediği malzeme: "Kalas 4/10", tamam olanın yanında tik
func _malzeme_yazi(m: Dictionary) -> String:
	var l: Array = []
	for k in m:
		var v := int(envanter.get(k, 0))
		l.append("%s %s" % [tr(str(preload("res://kodlar/esya.gd").ESYA[k][0])), "✓" if v >= int(m[k]) else "%d/%d" % [v, int(m[k])]])
	var s := ""
	for i in l.size():
		s += ("\n" if i % 2 == 0 else " · ") + str(l[i])
	return s


var dg_acik := false
var _dg_t := 0.0
const KREM_Y := Color("#f1e8d6")


## Kapalıyken yalnız yazı, dokununca koyu kutuda ayrıntı
func _dg_zemin(acik: bool) -> void:
	if dg_chip.has_meta("zm") and dg_chip.get_meta("zm") == acik:
		return
	dg_chip.set_meta("zm", acik)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.125, 0.11, 0.086, 0.82 if acik else 0.0)
	sb.border_color = Color("#8d6b47", 1.0 if acik else 0.0)
	sb.set_border_width_all(2)
	sb.set_content_margin_all(6)
	dg_chip.add_theme_stylebox_override("normal", sb)


func _dg_kur() -> void:
	dg_chip = hud.etiket(11, 800)
	hud.engel_kutu = dg_chip
	dg_chip.anchor_left = 1.0      # mini haritanın altında, sağa yaslı; yan görevler can çubuğunun altında (npc.gd)
	dg_chip.anchor_right = 1.0
	dg_chip.offset_left = -8 - 170
	dg_chip.offset_right = -8
	dg_chip.offset_top = 6 + preload("res://kodlar/harita.gd").CERCEVE + 1
	dg_chip.offset_bottom = dg_chip.offset_top
	dg_chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	dg_chip.add_theme_constant_override("line_spacing", 0)
	dg_chip.mouse_filter = Control.MOUSE_FILTER_STOP
	dg_chip.gui_input.connect(func(e: InputEvent) -> void:
		if (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed):
			dg_acik = not dg_acik
			dg_goster())
	dg_chip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dg_chip.add_theme_font_size_override("font_size", 11)
	hud.kok.add_child(dg_chip)
	dg_goster()
	var tm := Timer.new()
	tm.wait_time = 2.0
	tm.autostart = true
	tm.timeout.connect(dg_goster)
	var tt := Timer.new()
	tt.wait_time = 0.5
	tt.autostart = true
	tt.timeout.connect(tut_tick)
	tt.timeout.connect(rq_tick)
	add_child(tt)
	add_child(tm)


## Ana görev çipi (web: mainQ). Yalnız Godot'a taşınmış hikâye parçaları.
func ana_gorev() -> Dictionary:
	if nobet_yon != null:
		return nobet_yon.gorev()
	if sonra_yon != null and sonra_yon.acik():
		return sonra_yon.gorev()
	if final_yon != null and final_yon.aktif():
		return final_yon.gorev()
	var kk := func(x: String) -> bool: return int(gorev.get(on_ek() + x, 0)) >= 2
	match bolge:
		"inis":
			return inis_yon.gorev()
		"hapishane", "hapis_k", "hapis_b", "hapis_m", "hapis_z":
			return hapis_gorev()
		"kurtbeli":
			return suru_yon.gorev() if suru_yon != null else {}
		"tesis":
			return tesis_yon.gorev() if tesis_yon != null else {}
		"burgaz":
			return ada_yon.gorev() if ada_yon != null else {}
		"fabrika":
			if celik_yon != null and celik_yon.b() < 12:
				return celik_yon.gorev()
			return _yol_gorevi({"t": "Fabrika tamam", "h": "Atlas’ın son yayını Kurt Deresi’ndeki kuleden gelmiş."})
		"panematikos":
			if sanat_yon != null and not kk.call("u1.5"):
				return sanat_yon.gorev()
			return _yol_gorevi({"t": "Panematikos tamam", "h": "Hastalar Burgaz’a götürülmüş: B-7. Kara Bayrak da bu kodu arıyor, izleri Fabrika’ya çıkıyor."})
		"belediye", "kurt_deresi", "sisli_koru", "camlibel", "karanlik_koru", "yaban_tepe", "sarnic", "yesilkoy":
			if yan_yon == null:
				return {}
			return yan_yon.gorev() if yan_yon.b() < yan_yon.SON else _yol_gorevi(yan_yon.tamam())
		"degirmendere":
			if degir_yon != null and degir_yon.b() < 6:
				return degir_yon.gorev()
			return _yol_gorevi({"t": "Değirmendere tamam", "h": "Değirmen artık üssün. Sedirde uyu, her gün ekmek al."})
		"sarikaya":
			if coban_yon != null and coban_yon.b() < 4:
				return coban_yon.gorev()
			return _yol_gorevi({"t": "Sarıkaya tamam", "h": "Muhtarın mektubu kuzeydeki sanatoryumu gösteriyor."})
		"korkuteli":
			if kasaba_yon != null and kasaba_yon.b() < 14:
				return kasaba_yon.gorev()
			return _yol_gorevi({"t": "Korkuteli tamam", "h": "Hat kuzeye, Panematikos’a gidiyor."})
		"sessiz_vadi":
			var kbg: Dictionary = kacir_yon.gorev() if kacir_yon != null else {}
			if not kbg.is_empty():
				return kbg
			var ef := int(_bayrak.get("elf", 0))
			var ms := int(_bayrak.get("ms", 0))
			if ms == 1 and ef == 1:
				return {"t": "Yağız’ı takip et", "h": "Seni Cansel Hanım’ın kampına götürüyor. Geride kalırsan bekler."}
			if ms == 3 and ef == 1:
				return {"t": "Yağız’ı takip et", "h": "Azra’nın izlerine götürüyor."}
			if ef == 1 and int(_bayrak.get("elfH", 0)) == 0:
				return {"t": "Kampa git", "h": "Cansel Hanım’la konuş, kızı Azra kayıp. Yeri haritada sarı işaretli."}
			if ef == 1 and _bayrak.has("elfK") and kamp_yon != null and kamp_yon.ks == 1:
				return {"t": "Azra’yı kurtar", "h": "Azra uçağın tepesinde. Etrafındaki zombileri temizle. Kalan: %d" % kamp_yon.kalan()}
			if ef == 1:
				return {"t": "Azra’yı bul", "h": "Kamptan çıkan küçük ayak izlerini takip et, uçak enkazına çıkıyor. Büyük izlere kanma."}
			if ef == 2:
				return {"t": "Azra’yı kampa götür", "h": "Azra seni takip ediyor. Cansel Hanım’a götür. Zombilerden uzak dur."}
			if int(_bayrak.get("cmp", 0)) == 0:
				return {"t": "Cansel Hanım’la konuş", "h": "Atlas hakkında bir şey biliyor. Kampta, haritada sarı işaretli."}
			if int(_bayrak.get("cem", 0)) == 0 and _bayrak.has("evG") and insa_yon.say("home") == 0:
				return {"t": "Baraka kur", "h": "Kampa yakın bir yere. 10 odun, 4 dal, 4 kumaş, 3 taş; tezgâh düğmesi > İnşa. Sonra Mehmet Amca’yla konuş.", "m": INSA.YAPILAR["home"][2]}
			if int(_bayrak.get("cem", 0)) == 0:
				return {"t": "Mehmet Amca ile konuş", "h": "Atlas’ın nereye gittiğini biliyor. Kampta."}
			var ders: Dictionary = ders_yon.gorev()
			if not ders.is_empty() and (int(_bayrak.get("sil", 0)) > 0 or (int(_bayrak.get("kg", 0)) == 0 and not _bayrak.has("brg"))):
				return ders
			if kg_yon.acik():
				return kg_yon.gorev()
			if not _bayrak.has("brg"):
				if not _bayrak.has("brgInfo"):
					return {"t": "Usta Talha’yı bul", "h": "Köprüyü o onarır. Doğudaki Hayatta Kalanlar Kampı’nda, haritada sarı işaretli."}
				var nas: int = nehir_yon.asama()
				if nehir_yon.yapiliyor() and not kg_yon.nobet_gorev().is_empty():
					return kg_yon.nobet_gorev()
				if nehir_yon.yapiliyor():
					return {"t": "Köprü yapılıyor (%d/3)" % nas, "h": "Bir gün sürer. Uyuyabilir ya da sıradaki malzemeyi toplayabilirsin.", "m": nehir_yon.malzeme()}
				return {"t": "Köprüyü onar (%d/3)" % nas, "h": "Malzemeyi köprünün başına bırak. Orhan, Sabri, Kazım ve Nuray işlerini yaparsan kalas, çivi, taş ve çelik verir.", "m": nehir_yon.malzeme()}
			if not _bayrak.has("atlas"):
				return {"t": "Radyoyu aç" if int(envanter.get("radyo", 0)) > 0 else "Bir radyo bul", "h": ("Radyoyu çantadan aç: Atlas yayın yapıyor olabilir." if int(envanter.get("radyo", 0)) > 0 else ("%s: içindeki dolapları ara. Yeri haritada işaretli." % rq_ad() if int(_bayrak.get("rq", 0)) == 1 else "Binalardaki dolap ve raflara bak."))}
			if not _bayrak.has("rec1"):
				return {"t": "Belediye telsiz odası", "h": "Köprüden düz git, kahve ile bakkalın arasındaki sokaktan meydana çık. Çatısında kırmızı ışıklı telsiz direği olan bina. Telsiz masasını ara."}
			return arac_yon.gorev()
	return {}
## Duvarın / çadırın içinde kalan kişileri yanına al, çevresi kapalı kasaların erişimini uzat
func _konum_duzelt() -> void:
	if bolge.begins_with("hapis"):
		return
	for n in npc_yon.liste:
		if bos_mu(n.x, n.z, 0.2):
			continue
		var bul := false
		for h in range(1, 13):
			for a in 16:
				var xx: float = n.x + cos(a * TAU / 16.0) * h * 0.25
				var zz: float = n.z + sin(a * TAU / 16.0) * h * 0.25
				if bos_mu(xx, zz, 0.3) and _acik_alan(xx, zz):
					n["x"] = xx
					n["z"] = zz
					n.node.position = Vector3(xx, n.node.position.y, zz)
					n.golge.position = Vector3(xx, n.golge.position.y, zz)
					bul = true
					break
			if bul:
				break
	for l in yagma_yon.liste:
		if l.get("dyn", false):
			continue
		var h2 := 0.0
		while h2 < 2.8:
			var var_ := false
			for a in 16:
				if bos_mu(l.x + cos(a * TAU / 16.0) * h2, l.z + sin(a * TAU / 16.0) * h2, YARICAP):
					var_ = true
					break
			if var_:
				break
			h2 += 0.1
		if h2 + 0.25 > float(l.r) and h2 < 2.8:
			l["r"] = h2 + 0.35


## Etkileşim düğmesinin yazısı ve simgesi (hud/el_<simge>.png, uretim-araclari/hud_el_simge.py); "" = el
func _el_adi(y) -> String:
	return _el_bilgi(y)[0]


func _el_bilgi(y) -> Array:
	if y == null:
		return ["AL", ""]
	if y.has("su"):
		return ["DOLDUR", "sise"] if int(envanter.get("bosKonserve", 0)) > 0 else ["İÇ", "su"]
	if y.has("bina"):
		return ["GİR", "gir"]
	if y.has("tekne"):
		return ["BİN", "bin"]
	if y.has("pisir"):
		return ["PİŞİR", "ates"]
	if y.has("kaynat"):
		return ["KAYNAT", "tencere"]
	if y.has("kopek"):
		var kt: String = kopek_yon.etiket(y.kopek)
		return [kt, "kalp" if kt == "OKŞA" else "yem"]
	if y.has("ix"):
		return _ix_bilgi(y.ix)
	if y.has("yapi"):
		match str(y.yapi.get("k", "")):
			"home":
				return ["GİR", "gir"]
			"kapi":
				return ["ÇIK", "cik"]
			"tavuk":
				return ["YAKALA", ""]
			"bed":
				return ["UYU", "yatak"]
			"chest", "chest2":
				return ["AÇ", "sandik"]
			"bench":
				return ["ÜRET", "cekic"]
			"istahta":
				return ["İŞ TAHTASI", "goz"]
			"garden":
				return ["BOSTAN", "filiz"]
			"collector":
				return ["SU", "su"]
			"fire":
				return ["OCAK", "ates"]
			"kumes":
				return ["KÜMES", "yem"]
		return ["TAMİR", "cekic"] if insa_yon.BHP.has(y.yapi.k) else ["KULLAN", ""]
	if y.has("ln"):
		return ["KONUŞ", "konus"]
	if y.has("cont0"):
		return ["ARA", "ara"]
	return ["AL", ""]


func _ix_bilgi(q: Dictionary) -> Array:
	var id := str(q.id)
	if id == "arac":
		return ["BİN", "bin"] if arac_yon.calisiyor() else ["BAK", "goz"]
	if arac_yon.PARCA.has(id):
		return ["SÖK", "sok"]
	if id == "kopru":
		return ["ONAR", "cekic"] if _bayrak.has("brgInfo") else ["BAK", "goz"]
	if q.has("fn"):
		return ["BAK", "goz"]
	var e: String = HAPIS.ix_etiket(self, q)
	match id:
		"jen":
			return ["DÖK", "bidon"] if e == "YAKIT DÖK" else ["BAK", "goz"]
		"bodrum":
			return ["İN", "in"] if e == "BODRUMA İN" else ["İT", "it"]
		"cik":
			return ["ÇIK", "cik"]
		"panel":
			return ["BAK", "goz"] if e == "ALARM KAPALI" else ["KAPAT", "alarm"]
		"hucre7":
			return ["AÇ", "gir"] if e.ends_with("AÇ") else ["BAK", "goz"] if _bayrak.has("mavi") else ["KİLİTLİ", "kilit"]
		"kapi_k", "kapi_b", "kapi_m":
			return ["GİR", "gir"] if e.ends_with("GİR") else ["KİLİTLİ", "kilit"]
		"tunel":
			return ["BAK", "kilit"]
		"kb_canta":
			return ["AL", ""]
		"kb_sandik":
			return ["AÇ", "gir"]
	return ["BAK", "goz"]


## Hapishane: kapı zincirinin neresindeyiz
func hapis_gorev() -> Dictionary:
	var d: bool = bolge == "hapishane"
	if burun_yon != null and burun_yon.b() < 3:
		return burun_yon.gorev()
	if not _bayrak.has("kemal"):
		return {"t": "Kemal’i kurtar", "h": "A Blok’taki gardiyan amirini indir, hücre anahtarını Kemal’e ver.", "p": [66.5, 66.6]}
	if not _bayrak.has("pwr"):
		if int(envanter.get("yakit", 0)) == 0:
			return {"t": "Yakıt bul", "h": "Gri kartla Mutfak/Revir binasına gir. Yakıt bidonu revirde." if d else "Yakıt bidonu revirde, sağ tarafta.", "p": [113.0, 79.0]}
		return {"t": "Jeneratörü çalıştır", "h": "Yakıtı avludaki jeneratöre dök.", "p": [104.0, 77.1]}
	if not _bayrak.has("mavi"):
		return {"t": "7. hücreyi aç", "h": "B Blok’taki üç gardiyandan birer Hücre Anahtarı al (%d/3)." % mini(3, int(envanter.get("hKey", 0))), "p": [100.0, 76.0]}
	if not _bayrak.has("bossK"):
		return {"t": "Müdürü indir", "h": "Mavi kartla Müdür Katı’na çık. Kırmızı kart onda." if int(envanter.get("kartMavi", 0)) > 0 else "Mavi kart B Blok’ta, 7. hücrenin zimmet kasasında.", "p": [108.0, 92.0] if int(envanter.get("kartMavi", 0)) > 0 else [100.0, 76.0]}
	if int(envanter.get("dnot", 0)) == 0 and not _bayrak.has("dnotV"):
		return {"t": "Bodruma in", "h": "A Blok’un kuzey ucundaki dolabı it. Aşağısı karanlık, fener al.", "p": [62.0, 65.4]}
	if int(gorev.get("hapishane:kemal.7", 0)) < 2:
		return {"t": "Kemal’le konuş", "h": "Kemal kapıları açmak istiyor.", "p": [66.5, 66.6]}
	if not _bayrak.has("su_bitti"):
		var tg: Dictionary = preload("res://kodlar/tarkan.gd").gorev(self)
		if not d:
			tg.erase("p")
		return tg
	return {"t": "Adaya dön", "h": "Tarkan Kaptan iskelede bekliyor.", "p": [87.0, 157.6]} if d else {"t": "Adaya dön", "h": "Tarkan Kaptan iskelede bekliyor."}


## Bölgenin işi bittiyse kamyonetle sıradaki bölge
func _yol_gorevi(son: Dictionary) -> Dictionary:
	var g: Dictionary = arac_yon.gorev() if arac_yon != null and arac_yon.var_mi else {}
	return son if g.is_empty() else {"t": g.t, "h": str(son.h) + " " + str(g.h)}


## Atlas radyosu (web: radioDay / radioPlay / atlasScene)
func radyo_gunu() -> bool:
	return not _bayrak.has("atlas") or gun % 2 == 0


func atlas_sahne() -> void:
	_bayrak["atlas"] = 1
	Ses.cal("notice", 0.9)
	var L := ["“…kşşt… adım Atlas… sağ kalan varsa beni dinlesin… kşşşt…”", "“…yoldayım. Geçtiğim her yere bir iz bırakıyorum…”", "“…telsizinizi açık tutun. İki günde bir yayındayım. Kşşt…”"]
	for i in L.size():
		get_tree().create_timer(i * 4.5).timeout.connect(func() -> void: hud.duyur("Radyo", L[i], 4.3))
	get_tree().create_timer(L.size() * 4.5).timeout.connect(func() -> void:
		ipucu("Bu ses… Atlas?! Kardeşim… yaşıyor! İzini bulmalıyım.")
		xp_ekle(30)
		hud.duyur("Yeni hedef: Atlas’ın izi", "Kasabadaki eski belediyenin telsiz odasını ara.", 4.2)
		dg_goster())


func radyo_cal(manual: bool) -> void:
	if not _bayrak.has("atlas"):
		atlas_sahne()
		_bayrak["rd"] = gun
		return
	if int(_bayrak.get("rd", -1)) == gun and _bayrak.has("rmsg"):
		hud.duyur("Atlas", str(_bayrak.rmsg), 4.2)
		return
	_bayrak["rd"] = gun
	var n: int = int(_bayrak.get("rn", 0)) + 1
	_bayrak["rn"] = n
	var ty: String = ["ikmal", "tehlike", "ikmal", "kamp"][(n - 1) % 4]
	var msg := ""
	if ty == "tehlike":
		_bayrak["waveD"] = gun
		msg = "“Dikkat! Bu gece büyük bir sürü geçiyor. Barikatlarınızı kontrol edin, ateşi yakmayın.”"
	elif ty == "kamp":
		msg = "“Sessiz Vadi’de hayatta kalanlar kamp kurmuş. Cansel Hanım’ın kampı. Takas yapıyorlar, yardıma ihtiyaçları var.”"
	else:
		msg = "“İkmal bıraktık. Bu paket sana: konserve ve bandaj. Dikkatli kullan.”"
		ver("konserve", 1)
		ver("bandaj", 1)
	_bayrak["rmsg"] = msg
	Ses.cal("notice", 0.9)
	hud.duyur("Atlas", msg, 5.2)
	if manual:
		zombi_yon.ses(px, pz, 22.0)


## Mızrak fırlatma (web: throwSpear / spearTick / spearLand)
var mizraklar: Array = []


## Fırlatılan yakın dövüş silahları: mızrak, yaba, nacak, taşlı ip (esya.gd "at": fırlatınca hasar katı)
func _mizrak_at() -> void:
	if enerji < 8:
		ipucu("Çok yorgunsun.")
		return
	var t: Dictionary = alet()
	var id: String = t.id
	var A: Dictionary = ALETLER[id]
	zombi_yon.nisan(10.0, 0.8)
	_harca(8)
	bekleme = 0.5
	vurus_t = 0.3
	vurus_sure = 0.3
	oyuncu.vyon = 1.0
	t.dur -= 2.0
	var dur: float = t.dur
	aletler.remove_at(alet_i)
	alet_i = 0
	var mi := MeshInstance3D.new()
	mi.mesh = Modeller.mesh("tool_" + id)
	add_child(mi)
	var sx := px + fx * 0.6
	var sz := pz + fz * 0.6
	mi.position = Vector3(sx, 1.1, sz)
	mi.rotation.y = atan2(fx, fz)
	mizraklar.append({"id": id, "mi": mi, "x": sx, "z": sz, "fx": fx, "fz": fz, "d": 0.0, "dur": dur, "kalan": int(A.get("delgec", 1)), "vurulan": []})
	Ses.cal({"yaba": "yaba", "nacak": "nacak", "bola": "bolaDon"}.get(id, "swing"), 0.9, 1.0 if id != "mizrak" else 0.8)


## Kancalı ip: en öndeki zombiyi oyuncunun dibine çeker
func _kanca_at() -> void:
	if enerji < 8:
		ipucu("Çok yorgunsun.")
		return
	var hz = zombi_yon.nisan(8.0, 0.6)
	_harca(8)
	bekleme = float(ALETLER["kanca"].cd)
	vurus_t = 0.4
	vurus_sure = 0.4
	Ses.cal("kancaAt", 0.9)
	var son := Vector2(px + fx * 7.0, pz + fz * 7.0)
	if hz != null:
		son = Vector2(hz.x, hz.z)
	var ip := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.035, 0.035, 1.0)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color("#a08458")
	bm.material = m
	ip.mesh = bm
	add_child(ip)
	var ger := func(u: float) -> void:     # ipi elden uca gerer
		var a := Vector3(px, 1.1, pz)
		var uc := son
		if hz != null and u >= 1.0:
			uc = Vector2(hz.x, hz.z)
		var b := a.lerp(Vector3(uc.x, 1.0, uc.y), minf(1.0, u))
		if a.distance_to(b) > 0.05:
			ip.look_at_from_position((a + b) / 2.0, b, Vector3.UP)
			ip.scale.z = a.distance_to(b)
	ger.call(0.02)
	var tw := ip.create_tween()
	tw.tween_method(ger, 0.05, 0.99, 0.12)
	tw.tween_callback(func() -> void:
		if hz == null or not zombi_yon.liste.has(hz):
			return
		zombi_yon.hasar_ver(hz, float(ALETLER["kanca"].dmg))
		Ses.cal("sapla", 0.8)
		Ses.cal("kancaCek", 0.9)
		_asinma()
		var f := Vector2(px - hz.x, pz - hz.z)
		if zombi_yon._agir(hz):
			hud.yukselen(hz.x, hz.z, "ÇOK AĞIR", Color("#c9bfa6"), 2.4)
		else:
			hz["sav"] = f.normalized() * maxf(0.0, f.length() - 1.15)
			hz["sers"] = maxf(float(hz.get("sers", 0.0)), 1.3))
	tw.tween_method(ger, 1.0, 1.01, 0.28)
	tw.tween_callback(ip.queue_free)


## Fırlatılmış mızrağın yanından geçince kendiliğinden alınır
func _mizrak_topla() -> void:
	if olu:
		return
	for p in toplananlar:
		if ALETLER.has(p.kind) and p.alive and p.has("dur") and not p.has("emanet") and Vector2(p.x - px, p.z - pz).length() < 0.95:
			_mizrak_al(p)
			return


func _mizrak_al(p: Dictionary) -> void:
	p.alive = false
	p.mi.visible = false
	Ses.cal("pick", 0.8)
	var el_mi: bool = alet().id == "el"
	var mid: String = str(p.get("kind", "mizrak"))
	aletler.append({"id": mid, "dur": float(p.dur)})
	if el_mi:
		alet_i = aletler.size() - 1
	hud.yukselen(px, pz, str(ALETLER[mid].n) + " alındı", Color("#ffe9b0"), 1.9)


func _mizrak_kare(dt: float) -> void:
	_mizrak_topla()
	for i in range(mizraklar.size() - 1, -1, -1):
		var s: Dictionary = mizraklar[i]
		var st := 28.0 * dt
		var bitti := false
		while st > 0.0 and not bitti:
			var k := minf(0.35, st)
			st -= k
			var nx: float = s.x + s.fx * k
			var nz: float = s.z + s.fz * k
			var hz = null
			for q in zombi_yon.liste:
				if Vector2(q.x - nx, q.z - nz).length() < 0.75 and not s.vurulan.has(int(q.get_or_add("no", randi()))):
					hz = q
					break
			if hz != null:
				var mkat := (1.25 if Oturum.meslek_id() == "ask" else 1.0)
				var A: Dictionary = ALETLER[s.id]
				zombi_yon.hasar_ver(hz, float(A.dmg) * float(A.at) * mkat)
				sarsinti = maxf(sarsinti, 0.02)
				if A.has("dola") and zombi_yon.liste.has(hz):     # taşlı ip: bacağa dolanır
					Ses.cal("bolaSar", 1.0)
					hz["sers"] = maxf(float(hz.get("sers", 0.0)), float(A.dola) * (0.4 if zombi_yon._agir(hz) else 1.0))
					if not zombi_yon._agir(hz):
						hz["yerde"] = float(A.dola)
					hud.yukselen(hz.x, hz.z, "DOLANDI", Color("#ffe9b0"), 2.2)
				elif zombi_yon.liste.has(hz) and not zombi_yon._agir(hz):
					hz["sav"] = Vector2(s.fx, s.fz) * 0.7
				s.vurulan.append(hz.no)
				s.kalan = int(s.kalan) - 1
				if int(s.kalan) <= 0:
					_mizrak_in(hz.x, hz.z, float(s.dur), s.id)
					bitti = true
					break
			if (not bos_mu(nx, nz, 0.05) and not nehir_yon.bosta(nx, nz)) or float(s.d) + k > 9.0:
				_mizrak_in(s.x, s.z, float(s.dur), s.id)
				bitti = true
				break
			s.x = nx
			s.z = nz
			s.d = float(s.d) + k
		if bitti:
			s.mi.queue_free()
			mizraklar.remove_at(i)
		else:
			s.mi.position = Vector3(s.x, 1.1, s.z)
			if ALETLER[s.id].has("don"):   # döne döne uçar
				s.mi.basis = Basis(Vector3.UP, atan2(s.fx, s.fz)) * (Basis(Vector3.UP, float(s.d) * 4.0) if s.id == "bola" else Basis(Vector3.RIGHT, float(s.d) * 5.0))


func _mizrak_in(x: float, z: float, dur: float, id := "mizrak") -> void:
	if dur <= 0.0:
		ipucu(str(ALETLER[id].n) + " kırıldı.")
		return
	if nehir_yon.var_mi and not _bayrak.has("brg") and (suda_mi(x, z) or nehir_yon.bosta(x, z) or (nehir_yon._guverte(x, z, 0) and Vector2(x - px, z - pz).length() > nehir_yon.bosluk() + 0.3 and (z < float(nehir_yon.B.z)) != (pz < float(nehir_yon.B.z)))):
		get_tree().create_timer(0.7, false).timeout.connect(func() -> void:   # suya ya da karşı yakaya giden mızrak ipinden çekilir
			var bos := Node3D.new()
			_mizrak_al({"kind": id, "alive": true, "mi": bos, "dur": dur})
			bos.free())
		return
	yere_birak(id, 1, x, z)
	toplananlar[toplananlar.size() - 1]["dur"] = dur


var gear_ek := {}


## Giyim parçasını yere bırak (slot, seviye, dayanıklılık)
func gear_birak(slot: String, l: int, d: float) -> void:
	gear_ek = {"gslot": slot, "glv": l, "gd": d}
	yere_birak("g_%s%d" % [slot, l], 1, px + fx * 0.8, pz + fz * 0.8, 900.0)
	gear_ek = {}


## Zombiden düşen: yakında aynısı varsa ona eklenir, yerde en fazla 14 geçici yığın durur (telefon kasmasın)
func zombi_dusur(id: String, n: int, x: float, z: float) -> void:
	var gec: Array = toplananlar.filter(func(p): return p.alive and p.get("zd", false))
	for p in gec:
		if p.kind == id and Vector2(p.x - x, p.z - z).length() < 2.5:
			p.adet = int(p.adet) + n
			p["omur"] = 120.0
			return
	for i in gec.size() - 13:
		gec[i].alive = false
		gec[i].mi.visible = false
	yere_birak(id, n, x, z, 120.0)
	toplananlar[-1]["zd"] = true


func yere_birak(id: String, n: int, x0 := INF, z0 := INF, omur := 0.0) -> void:
	var e: Array = ESYALAR.get(id, [id, "#cccccc"])
	var mi: Node3D
	var ik := ESYAVERI.ikon(id)
	var x := px + fx * 1.0 if x0 == INF else x0
	var z := pz + fz * 1.0 if z0 == INF else z0
	if ik != null:
		var sp := Sprite3D.new()
		sp.texture = ik
		sp.pixel_size = 0.0058
		sp.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		sp.shaded = false
		sp.double_sided = true
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		sp.position = Vector3(x, 0.3, z)
		mi = sp
	else:
		var bmi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.3, 0.2, 0.3)
		if ALETLER.has(id):
			bm.size = Vector3(0.08, 0.08, 1.1)
			bmi.rotation.y = randf() * TAU
		bmi.mesh = bm
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(e[1])
		bmi.material_override = m
		bmi.position = Vector3(x, 0.1, z)
		mi = bmi
	add_child(mi)
	var kayit := {"kind": id, "x": x, "z": z, "alive": true, "mi": mi, "adet": n}
	if id.begins_with("g_") and gear_ek.has("gslot"):
		kayit.merge(gear_ek, true)
	if omur > 0.0:
		kayit["omur"] = omur
	toplananlar.append(kayit)


## Eşyanın ekranda yazan adı (kod adı asla görünmesin)
func esya_isim(k: String) -> String:
	if ESYA_ISIM.has(k):
		return ESYA_ISIM[k]
	if ESYALAR.has(k):
		return str(ESYALAR[k][0])
	return str(ESYAVERI.ALET[k].n) if ESYAVERI.ALET.has(k) else k


func canta_boyu() -> int:
	return CANTA_TABAN + (hava_yon.canta_bonus() if hava_yon != null and hava_yon.chip != null else 0)


## Rasim'in tabancası: çantada kendi yeri var (51. göz), atılmaz, ölünce kaybolmaz, finalde geri verilir
func emanet() -> int:
	return 1 if _alet_var("tabanca") else 0


func canta_dolu_goz() -> int:
	var s := 0
	for k in envanter:
		if k in ESYAVERI.GOREV_ESYA:
			continue
		s += ceili(maxf(0, envanter[k]) / float(yigin(k)))
	return s


func canta_yer(id: String) -> int:
	if id in ESYAVERI.GOREV_ESYA:
		return 99
	var c: int = maxi(0, envanter.get(id, 0))
	var st := yigin(id)
	return (ceili(c / float(st)) * st - c) + maxi(0, canta_boyu() - canta_dolu_goz()) * st


func ver(id: String, n: int, x := INF, z := INF, gecikme := 0.0) -> int:
	var yer := canta_yer(id)
	if yer < n:
		if yer <= 0:
			ipucu("Çanta dolu! Sırt çantası yap ya da eşya bırak.")
			return 0
		n = yer
		ipucu("Çanta doldu!")
	envanter[id] = envanter.get(id, 0) + n
	var top: int = envanter[id]
	var e: Array = ESYALAR.get(id, [id, "#f0b04a"])
	var yx := px if x == INF else x
	var yz := pz if z == INF else z
	if gecikme > 0:
		get_tree().create_timer(gecikme).timeout.connect(func() -> void: hud.yukselen(yx, yz, "%d %s" % [top, e[0]], Color(e[1])))
	else:
		hud.yukselen(yx, yz, "%d %s" % [top, e[0]], Color(e[1]))
	return n


func can_max() -> float:
	var m := 100.0 + 8.0 * float(_bayrak.get("bsN", 0))      # her boss +8
	if Oturum.meslek_id() == "ask":
		m += 25.0
	elif Oturum.meslek_id() == "isz":
		m -= 15.0
	if insa_yon != null and insa_yon.ev_seviye() >= 2:
		m += 20.0
	if nobet_yon != null:
		m += nobet_yon.can_ek
	if hava_yon != null and hava_yon.chip != null:
		m += 4.0 * hava_yon.sk_lv("dovus")
	return m


func xp_ekle(n: int) -> void:
	if Oturum.meslek_id() == "isz":
		n = roundi(n * 1.3)
	xp += n
	while xp >= gereken_xp(lvl):
		xp -= gereken_xp(lvl)
		lvl += 1
		Ses.cal("level", 0.9)
		Oturum.titre(60, 0.5)
		hud.duyur("SEVİYE %d!" % lvl, "Daha güçlüsün.")
		can = minf(can_max(), can + 20)


# ---------------- kayıt ----------------
## Yerdeki eşyanın kayda giren ek bilgileri: mızrağın dayanıklılığı, kıyafet parçası, kalan süre
const YER_EK := ["dur", "gslot", "glv", "gd", "omur"]


func kaydet() -> void:
	_kayit_t = 0.0
	if bolge == "ogretici" or Oturum.nobet or olu or Oturum.kayit_kilit or (giris != null and giris.aktif):
		return
	var dg: Array = []
	for i in dugumler.size():
		var n: Dictionary = dugumler[i]
		if not n.alive or n.hp != n.max:
			dg.append([i, n.hp, n.alive])
	var es0: Array = []
	var yeni: Array = []
	for i in toplananlar.size():
		var p: Dictionary = toplananlar[i]
		if i < _ilk_esya:
			if not p.alive:
				es0.append(i)
		elif p.alive:
			var ek := {}
			for k in YER_EK:
				if p.has(k):
					ek[k] = p[k]
			yeni.append([p.kind, p.x, p.z, p.get("adet", 1), ek])
	yeni = yeni.slice(-120)   # çok uzun oyunda kayıt şişmesin
	var d := {
		"ad": Oturum.ad, "cins": Oturum.cins, "meslek_i": Oturum.meslek_i, "cilt_i": Oturum.cilt_i, "sac_i": Oturum.sac_i,
		"px": ic_orig.x if ic else px, "pz": ic_orig.y if ic else pz, "fx": fx, "fz": fz, "can": can, "enerji": enerji, "aclik": aclik, "su": su,
		"tod": tod, "gun": gun, "lvl": lvl, "xp": xp, "envanter": envanter, "aletler": aletler, "alet_i": alet_i,
		"oldurulen": oldurulen, "bayrak": _bayrak, "gorev": gorev, "mag": mag, "bolge": bolge,
		"drm": {"zehir": zehir, "kanama": kanama, "bat": karanlik_yon.bat, "mes": karanlik_yon.mes},
		"qs": canta_ui.qs_kayit(), "qsg": canta_ui.qs_gordu.keys(),
	}
	var bs: Dictionary = Oturum.kayit_oku().get("b", {})
	bs[bolge] = {"dugum": dg, "alinan": es0, "birakilan": yeni, "yagma": yagma_yon.durum(), "insa": insa_yon.durum(), "harita": harita_yon.durum(), "olu": zombi_yon.olu, "y2": 1, "ada2": 1, "kas2": 1, "clk2": 1, "pan2": 1, "hps2": 1, "yan2": 1, "vd4": 1}
	d["b"] = bs
	d["gezilen"] = harita_yon.gezilen
	Oturum.kayit_yaz(d)


## Nehir aşağı alınmadan önceki kayıtlar: konumları yeni yerleşime taşı.
func _nehir_goc(eski: Dictionary, burada: bool) -> Dictionary:
	var rb := eski.duplicate(true)
	rb.erase("dugum")
	rb.erase("alinan")
	var yz := func(z: float) -> float:
		if z < 45.0:
			return z
		return z + 36.0 if z <= 69.0 else 105.0 + (z - 69.0) * 29.0 / 65.0
	for b in rb.get("birakilan", []):
		b[2] = yz.call(float(b[2]))
	for y in rb.get("insa", []):
		if str(y[0]) != "_tavuk" and not (y.size() > 6 and bool(y[6])):
			y[2] = yz.call(float(y[2]))
	var ev = _bayrak.get("ev")
	if ev is Dictionary and str(ev.get("b", "")) == "sessiz_vadi":
		ev["z"] = yz.call(float(ev.z))
	if burada:
		px = float(veri.start.x)
		pz = float(veri.start.z)
		cam_x = px
		cam_z = pz
	return rb


func _kayit_uygula() -> void:
	var d := Oturum.kayit_oku()
	if d.is_empty():
		return
	px = float(d.px)
	pz = float(d.pz)
	fx = float(d.fx)
	fz = float(d.fz)
	cam_x = px
	cam_z = pz
	can = float(d.can)
	enerji = float(d.enerji)
	aclik = float(d.aclik)
	su = float(d.su)
	tod = float(d.tod)
	gun = int(d.gun)
	lvl = int(d.lvl)
	xp = int(d.xp)
	oldurulen = int(d.oldurulen)
	envanter = {}
	for k in d.envanter:
		envanter[k] = int(d.envanter[k])
	aletler = []
	for a in d.aletler:
		aletler.append({"id": a.id, "dur": float(a.dur)})
	alet_i = int(d.alet_i)
	canta_ui.qs_yukle(d.get("qs", []), d.get("qsg", []))
	mag = int(d.get("mag", 0))
	var drm: Dictionary = d.get("drm", {})
	zehir = float(drm.get("zehir", 0.0))
	kanama = float(drm.get("kanama", 0.0))
	karanlik_yon.bat = float(drm.get("bat", 0.0))
	karanlik_yon.mes = float(drm.get("mes", 0.0))
	var rb: Dictionary = d.get("b", {}).get(bolge, {})
	if rb.is_empty() and bolge == "sessiz_vadi" and d.has("dugum"):
		rb = d   # eski kayıt biçimi
	if bolge == "sessiz_vadi" and not rb.is_empty() and not rb.has("y2"):
		rb = _nehir_goc(rb, str(d.get("bolge", "sessiz_vadi")) == "sessiz_vadi")
	if bolge == "sessiz_vadi" and not rb.is_empty() and not rb.has("vd4"):   # vadi yeniden çizildi
		rb = preload("res://kodlar/vadi.gd").goc(self, rb, str(d.get("bolge", "sessiz_vadi")) == "sessiz_vadi")
	if (bolge == "burgaz" and not rb.has("ada2")) or (bolge == "korkuteli" and not rb.has("kas2")) or (bolge == "fabrika" and not rb.has("clk2")) or (bolge == "panematikos" and not rb.has("pan2")) or (bolge == "hapishane" and not rb.has("hps2")) or (bolge in Oturum.YAN and not rb.has("yan2")):   # ada ve kasaba yeniden çizildi: eski haritanın kesilen ağaçları, yapıları geçersiz
		if not rb.is_empty() and (bolge in ["korkuteli", "fabrika", "panematikos"] and str(d.get("bolge", "")) == bolge or bolge == "hapishane" and not _bayrak.has("kemal") and not _bayrak.has("tar") or not bos_mu(px, pz, 0.3) or denizde(px, pz)):
			px = float(veri.start.x)
			pz = float(veri.start.z)
			cam_x = px
			cam_z = pz
		rb = {"ada2": 1, "kas2": 1, "clk2": 1, "pan2": 1, "hps2": 1, "yan2": 1}
		if _bayrak.get("ev") is Dictionary and str(_bayrak.ev.get("b", "")) == bolge:
			_bayrak.erase("ev")
		var od2 = _bayrak.get("olum")
		if od2 is Dictionary and str(od2.get("b", "")) == bolge:
			for q in [["x", "ax"], ["z", "az"]]:
				od2[q[0]] = float(veri.start[q[0]])
				od2[q[1]] = float(veri.start[q[0]])
	zombi_yon.olu = {}
	var oluk: Dictionary = rb.get("olu", {})
	for kk in oluk:
		var ar: Array = []
		for v in oluk[kk]:
			ar.append(int(v))
		zombi_yon.olu[kk] = ar
	yagma_yon.yukle(rb.get("yagma", []))
	insa_yon.yukle(rb.get("insa", []))
	var hd: Dictionary = rb.get("harita", {})
	hd["gezilen"] = d.get("gezilen", [])
	harita_yon.yukle(hd)
	gorev = {}
	for k in d.get("gorev", {}):
		gorev[k] = int(d.gorev[k])
	for e in rb.get("dugum", []):
		var n: Dictionary = dugumler[int(e[0])]
		n.hp = int(e[1])
		n.alive = bool(e[2])
		if not n.alive:
			_dugum_ac(n)
	for i in rb.get("alinan", []):
		toplananlar[int(i)].alive = false
	for b in rb.get("birakilan", []):
		var f0 := fx
		var f1 := fz
		var ek: Dictionary = b[4] if b.size() > 4 and b[4] is Dictionary else {}
		yere_birak(b[0], int(b[3]), float(b[1]), float(b[2]), float(ek.get("omur", 0.0)))
		for k in ek:
			toplananlar[-1][k] = ek[k]
		fx = f0
		fz = f1
	_gorunurluk(true)


## Kayıttan dönünce yanındaki Azra ve köpek kaldığı yerde değil, yanında olsun
func _yoldaslari_topla() -> void:
	var yer: Array[Vector2] = []
	for i in 16:
		var q := Vector2(px, pz) + Vector2.from_angle(i * 0.9) * (1.2 + i * 0.05)
		if bos_mu(q.x, q.y, 0.3):
			yer.append(q)
	if yer.is_empty():
		yer.append(Vector2(px, pz))
	if int(_bayrak.get("elf", 0)) == 2 and kamp_yon.var_mi:
		kamp_yon.elif_x = yer[0].x
		kamp_yon.elif_z = yer[0].y
	if not kopek_yon.pet.is_empty():
		kopek_yon.pet["x"] = yer[-1].x
		kopek_yon.pet["z"] = yer[-1].y


func _notification(what: int) -> void:
	# Oyun durunca (çanta, harita, konuşma) parmağın kalktığı duyulmuyor: joystick ve vuruş basılı kalmasın
	if what == NOTIFICATION_PAUSED and stick != null:
		vur_basili = false
		joy_on = false
		joy_id = -1
		joy_dx = 0.0
		joy_dy = 0.0
		_joy_eve()
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if zombi_yon != null:
			kaydet()


func isinla(x: float, z: float) -> void:
	px = x
	pz = z
	cam_x = x
	cam_z = z
	_gorunurluk(true)


func hasar_al(d: float) -> void:
	hasar_say += 1
	if Oturum.god or (kacir_yon != null and kacir_yon.bagli()):
		return
	if ALETLER[alet().id].has("kalkan") and zombi_yon.kalkan():   # önden gelen darbe kapağa çarpar
		d *= 0.25
		Ses.cal("kapak", 1.0)
		hud.yukselen(px, pz, "KALKAN", Color("#bcc2c6"), 2.4)
		ders_yon.denendi("silK")
		if hasar_say % 2 == 0:   # kapak iki darbede bir aşınır
			_asinma()
	if envanter.has("askerYelek"):   # Karanlık Koru
		d *= 0.85
	d = hava_yon.hasar_azalt(d)
	can = maxf(0.0, can - d)
	hasar_t = 0.3
	sarsinti = maxf(sarsinti, 0.13)
	if canli_yon != null and not ic:
		canli_yon.leke(px + randf_range(-0.3, 0.3), pz + randf_range(-0.3, 0.3), 0.22, true)
	if Oturum.gercekci() and d >= 2.0 and kanama <= 0.0 and randf() < 0.3 and bolge != "ogretici":
		kanama = 90.0
		ipucu("Yaran kanıyor! Bandaj sar.")
	Ses.cal("hurtM", 0.9)
	hud.yukselen(px, pz, "-%d" % roundi(d), Color("#ff5a4a"), 1.9)


func _ol() -> void:
	kanama = 0.0
	olu = true
	boss_yon.oyuncu_oldu()
	Ses.cal("deathM", 1.0)
	Oturum.titre(280, 1.0)
	if kacir_yon != null and kacir_yon.aktif():
		kacir_yon.dus()
		return
	if bolge == "inis":   # ilk harita: kart yok, olduğu yerde ayağa kalkar
		inis_yon.dus()
		return
	get_tree().create_timer(1.6).timeout.connect(func() -> void:
		if "--zombi" in OS.get_cmdline_user_args() or "--zvur" in OS.get_cmdline_user_args():
			return
		if nobet_yon != null:
			nobet_yon.bitti()
			return
		_olum_karti())


## Web'deki "Öldün" kartı: isim, gün, seviye, zombi sayısı + "Yeniden doğ"
func _olum_karti() -> void:
	if olu_dogus or not olu:
		return
	var UIK := preload("res://kodlar/ui.gd")
	var cl := CanvasLayer.new()
	cl.layer = 40
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	var z := ColorRect.new()
	z.color = Color(0.12, 0, 0, 0.6)
	z.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(z)
	var m := CenterContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	z.add_child(m)
	var pc := PanelContainer.new()
	pc.custom_minimum_size.x = 290
	var lv := UIK.levha()
	lv.set_content_margin_all(24)
	pc.add_theme_stylebox_override("panel", lv)
	m.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	pc.add_child(v)
	var b := UIK.etiket("Öldün", 34, UIK.AH_YAZI, 900)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	var t := UIK.etiket("%s %d. günde düştü.\nSeviye %d · %d zombi" % [Oturum.ad, gun, lvl, oldurulen], 14, UIK.KREM, 600)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(t)
	UIK.ahsap = true
	var d := UIK.dugme("Tekrar dene" if bolge == "ogretici" else "Yeniden doğ", true)
	d.pressed.connect(func() -> void:
		cl.queue_free()
		if bolge == "ogretici":
			get_tree().paused = false
			get_tree().reload_current_scene()
		else:
			_yeniden_dog())
	v.add_child(d)
	UIK.ahsap = false
	add_child(cl)


## Eşyalar öldüğün yere çanta olarak düşer, ilerleme (seviye, yapılar) korunur
func _yeniden_dog() -> void:
	if olu_dogus:
		return
	olu_dogus = true
	get_tree().paused = false
	var ox := ic_orig.x if ic else px
	var oz := ic_orig.y if ic else pz
	var c := {}
	var kalan := {}   # görev eşyaları üstünde kalır
	for k in envanter:
		if int(envanter[k]) > 0:
			if k in ESYAVERI.GOREV_ESYA or (k == "yakit" and bolge.begins_with("hapis")):
				kalan[k] = int(envanter[k])
			else:
				c[k] = int(envanter[k])
	var ti := 0
	var yip := {}   # aletler çantada tamir olmasın: dayanıklılıkları
	for t in aletler:
		if t.id != "el" and t.id != "tabanca":
			c["__tool" + (str(ti) if ti > 0 else "")] = t.id
			yip["__tool" + (str(ti) if ti > 0 else "")] = float(t.dur)
			ti += 1
	var g: Dictionary = hava_yon.gear()
	for gk in g:
		if int(g[gk].l) > 0:
			c["__gear_" + gk] = {"l": int(g[gk].l), "d": float(g[gk].d)}
	# önceki çanta alınmadıysa içindekiler yenisine eklenir (eskiden ikinci ölümde siliniyordu)
	var eski: Dictionary = _bayrak.get("olum", {})
	if not eski.is_empty() and not c.is_empty():
		var ey: Dictionary = eski.get("yip", {})
		for k in eski.cont:
			if k.begins_with("__tool"):
				var yk := "__tool" + (str(ti) if ti > 0 else "")
				c[yk] = str(eski.cont[k])
				yip[yk] = float(ey.get(k, ESYAVERI.ALET[str(eski.cont[k])].max))
				ti += 1
			elif k.begins_with("__gear_"):
				if not c.has(k) or int(c[k].l) < int(eski.cont[k].l):
					c[k] = eski.cont[k]
			else:
				c[k] = int(c.get(k, 0)) + int(eski.cont[k])
		if mag <= 0:
			mag = int(eski.get("mag", 0))
	var n := int(_bayrak.get("olum_n", 0)) + 1
	_bayrak["olum_n"] = n
	if not c.is_empty():
		var ao := randf() * TAU
		var ad2 := randf() * 12.0
		_bayrak["olum"] = {"b": bolge, "x": ox, "z": oz, "ax": ox + cos(ao) * ad2, "az": oz + sin(ao) * ad2, "cont": c, "yip": yip, "mag": 0 if emanet() == 1 else mag, "n": 5 + randi() % 6 + mini(8, 2 * (n - 1)), "sp": 0}
	var karsi := bolge == "sessiz_vadi" and not _bayrak.has("brg")   # köprü yoksa şehir yakasında doğma
	envanter = kalan
	aletler = aletler.filter(func(t): return t.id == "tabanca")   # emanet üstünde kalır
	aletler.push_front({"id": "el", "dur": 0})
	alet_i = 0
	if emanet() == 0:
		mag = 0
	g.clear()
	var pen := minf(40.0, 10.0 * (n - 1))
	can = maxf(10.0, can_max() - roundf(pen / 2.0))
	aclik = 70.0 - pen
	su = 70.0 - pen
	enerji = 100.0
	for kk in ["hv_y", "hv_i", "hv_u", "hv_s"]:
		_bayrak.erase(kk)
	_bayrak["dogdu"] = n
	var ev: Dictionary = _bayrak.get("ev", {})
	if not ev.is_empty() and Oturum.BOLGELER.values().any(func(b): return b[0] == str(ev.b)):
		# yatağı olan evde uyan
		_bayrak["dogdu_ev"] = 1
		var sev := clampi(int(ev.s), 0, 2)
		var ez: float = float(ev.z) + float(INSA.EV_YARI[sev].y) + 0.9
		bina_yon.sifirla()
		ic = false
		olu = false
		kaydet()
		if str(ev.b) != bolge:
			if not await Oturum.bolge_hazirla(str(ev.b)):
				olu = false
		_bolge_yukle(str(ev.b), float(ev.x), ez, 0.0, 1.0)
		return
	# yeni doğuş yeri: bölgede rastgele boş bir nokta
	var nn := float(veri.N)
	var ok := false
	if not (bolge in ["hapishane", "kurtbeli"] or Oturum.kapali(bolge)):
		for i in 400:
			var mg := 26.0 if i < 300 else 8.0
			var xx := mg + randf() * (nn - 2.0 * mg)
			var zz := mg + randf() * (nn - 2.0 * mg)
			if karsi:
				zz = 106.0 + randf() * (nn - 114.0)
			if bos_mu(xx, zz, 0.4) and _acik_alan(xx, zz) and not _su_yani(xx, zz) and (not _bayrak.has("olum") or Vector2(xx - ox, zz - oz).length() > 14.0):
				px = xx
				pz = zz
				ok = true
				break
	if not ok:
		px = veri.start.x
		pz = veri.start.z
	bina_yon.sifirla()
	ic = false
	olu = false
	fx = 0.0
	fz = 1.0
	kaydet()
	Oturum.devam = true
	Oturum.giris = false
	get_tree().reload_current_scene()


var olu_dogus := false
var _olum_cant: Dictionary = {}
var _olum_mi: Node3D


## Ölüm çantasını bölgeye koy (kayıttan ya da yeni ölümden sonra)
func _olum_kur() -> void:
	if _bayrak.has("dogdu"):
		var dn := int(_bayrak["dogdu"])
		_bayrak.erase("dogdu")
		var evde := _bayrak.has("dogdu_ev")
		_bayrak.erase("dogdu_ev")
		var yor := (str(dn) + ". ölüm! Yorgun başladın. ") if dn > 1 else ""
		if evde:
			var od0: Dictionary = _bayrak.get("olum", {})
			var yer := ("Eşyaların " + str(od0.b).replace("_", " ") + " bölgesinde kaldı.") if not od0.is_empty() else "Her şeyin gitti."
			hud.duyur("Evde uyandın", yor + "Yatağında kendine geldin. " + yer, 4.2)
		else:
			hud.duyur("Yeniden doğdun", yor + "Eşyaların öldüğün yerde, çantada kaldı. Haritada kabaca bir alan işaretli.", 4.2)
	var od: Dictionary = _bayrak.get("olum", {})
	if od.is_empty() or str(od.b) != bolge:
		return
	var c: Dictionary = {}
	for k in od.cont:
		var v = od.cont[k]
		if k.begins_with("__tool"):
			c[k] = str(v)
		elif k.begins_with("__gear_"):
			c[k] = {"l": int(v.l), "d": float(v.d)}
		else:
			c[k] = int(v)
	od["cont"] = c
	_olum_cant = {"x": float(od.x), "z": float(od.z), "r": 1.6, "full": true, "cnt": 1, "nz": true, "kind": "crate", "name": "ÖLEN ÇANTASI", "cont": c, "cont0": c.duplicate(), "dyn": true, "olum": true, "yip": od.get("yip", {}), "mag": int(od.get("mag", 8))}
	yagma_yon.liste.append(_olum_cant)
	var sp := Sprite3D.new()
	sp.texture = ESYAVERI.ikon("g_canta1")
	sp.pixel_size = 0.012
	sp.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sp.shaded = false
	sp.double_sided = true
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sp.position = Vector3(float(od.x), 0.6, float(od.z))
	add_child(sp)
	_olum_mi = sp


var _eski_q = null


func eski_sen_yakin() -> bool:
	return _eski_q != null and zombi_yon.liste.has(_eski_q) and Vector2(_eski_q.x - px, _eski_q.z - pz).length() < 16.0


## Ölüm yerine yaklaşınca zombi sürüsü + "eski sen" (eşyaları o taşır)
func _olum_kare() -> void:
	var od: Dictionary = _bayrak.get("olum", {})
	if od.is_empty() or str(od.b) != bolge or _olum_cant.is_empty():
		return
	if _eski_q != null:
		if zombi_yon.liste.has(_eski_q):
			var ex: float = _eski_q.x
			var ez: float = _eski_q.z
			od["x"] = ex
			od["z"] = ez
			od["ax"] = ex
			od["az"] = ez
			_olum_cant["x"] = ex
			_olum_cant["z"] = ez
			if _olum_mi != null:
				_olum_mi.position = Vector3(ex, 0.6, ez)
		else:
			_eski_q = null
			_olum_bek = 0.0
			hud.duyur("Eski sen yere düştü", "Çantan yanında. Üstüne yürü, hepsi geri gelsin.", 3.4)
	_olum_bek -= get_process_delta_time()
	if int(od.get("sp", 0)) == 1 and _eski_q == null and not ic and not olu and _olum_bek <= 0.0 and Vector2(float(od.x) - px, float(od.z) - pz).length() < 1.8:
		_olum_al()
		return
	if int(od.get("sp", 0)) == 1 or ic or Vector2(float(od.x) - px, float(od.z) - pz).length() > 26.0:
		return
	od["sp"] = 1
	var k := 0
	var d0 := Vector2(float(od.x), float(od.z))
	for t in 200:
		if k >= int(od.get("n", 6)):
			break
		var a := randf() * TAU
		var r := 3.5 + randf() * 6.0
		var xx := d0.x + cos(a) * r
		var zz := d0.y + sin(a) * r
		if not bos_mu(xx, zz, 0.3) or denizde(xx, zz):
			continue
		var q: Dictionary = zombi_yon.yarat(xx, zz)
		q["ch"] = true
		k += 1
	for t in 200:
		var a2 := randf() * TAU
		var r2 := 2.5 + randf() * (2.5 if t < 120 else 9.0)
		var x2 := d0.x + cos(a2) * r2
		var z2 := d0.y + sin(a2) * r2
		if not bos_mu(x2, z2, 0.3) or denizde(x2, z2):
			continue
		var oq: Dictionary = zombi_yon.yarat(x2, z2, 8.0, Oturum.cins, Oturum.meslek_id())
		oq["old"] = true
		oq["ch"] = true
		oq["spd"] = 1.0
		_eski_q = oq
		break
	if k > 0:
		hud.duyur("Eşyalarının etrafı zombi dolu!", "Eski sen de orada. Eşyaları o taşıyor.", 3.0)


var _olum_bek := 0.0


## Çantanın yanına gelince içindekiler kendiliğinden geri gelir (yanındaki kasa ya da araba düğmeyi kapıyordu)
func _olum_al() -> void:
	_olum_bek = 5.0
	var c: Dictionary = _olum_cant.cont
	var yip: Dictionary = _olum_cant.get("yip", {})
	for k in c.keys():   # önce giyim: sırt çantası yer açar
		if k.begins_with("__gear_"):
			var gs: String = k.substr(7)
			var gl := int(c[k].l)
			if ESYAVERI.CRK[hava_yon.glv(gs)] < ESYAVERI.CRK[gl] if gs == "canta" else hava_yon.glv(gs) < gl:
				hava_yon.gear()[gs] = {"l": gl, "d": float(c[k].d)}
			else:
				gear_birak(gs, gl, float(c[k].d))
			c.erase(k)
	for k in c.keys():
		if k.begins_with("__tool"):
			var tid: String = c[k]
			if tid == "tabanca" and emanet() == 1:
				c.erase(k)
				continue
			aletler.append({"id": tid, "dur": float(yip.get(k, ALETLER[tid].max))})
			if tid == "tabanca" and mag <= 0:
				mag = int(_olum_cant.get("mag", 0))
			if alet().id == "el":
				alet_i = aletler.size() - 1
			c.erase(k)
	for k in c.keys():
		var yer := canta_yer(k)
		if yer <= 0:
			continue
		c[k] = int(c[k]) - ver(k, mini(int(c[k]), yer), px, pz)
		if int(c[k]) <= 0:
			c.erase(k)
	Ses.cal("sandik", 0.8)
	if c.is_empty():
		yagma_yon.liste.erase(_olum_cant)
		olum_bitti()
		hud.duyur("Çantanı geri aldın", "", 2.6)
	else:
		ipucu("Çantan doldu, kalanı yerde bekliyor. Yer açıp yeniden gel.")
	kaydet()


func olum_bitti() -> void:
	_bayrak.erase("olum")
	if _olum_mi != null:
		_olum_mi.queue_free()
		_olum_mi = null
	_olum_cant = {}


var _au := 99.0
var _au_t := 0.0


## Bölgedeki bütün ateşler: varil, kamp ateşi, oyuncunun kurduğu [[x, z], ...]
func atesler() -> Array:
	return veri.fires + veri.get("kampAtes", []) + insa_yon.atesler()


## En yakın ateşin uzaklığı (çıtırtı sesi için)
func _ates_uzak(dt: float) -> float:
	_au_t -= dt
	if _au_t <= 0.0:
		_au_t = 0.35
		_au = 99.0
		if not ic:
			for a in get_tree().get_nodes_in_group("alev"):
				_au = minf(_au, Vector2(a.global_position.x - px, a.global_position.z - pz).length())
			for y in insa_yon.atesler():
				_au = minf(_au, Vector2(y[0] - px, y[1] - pz).length())
	return _au


## Bastığı yere göre adım sesi
func _zemin_sesi(yuzuyor: bool) -> String:
	if yuzuyor or (nehir_yon.var_mi and nehir_yon.su_icinde(px, pz)):
		return "adimSu"
	if ic or (nehir_yon.var_mi and nehir_yon._guverte(px, pz, nehir_yon.asama())):
		return "adimTahta"
	if Oturum.kapali(bolge):
		return "adimTas"
	if bolge == "hapishane" and px > 53.0 and px < 119.0 and pz > 60.0 and pz < 112.0:
		return "adimTas"
	if bolge == "sessiz_vadi" and GORUNUM.tur(bolge, int(veri.N), px, pz) in [1, 2]:
		return "adimTas"
	return "adimCim"


func _ates(dmg: float) -> void:
	if mag <= 0:
		if int(envanter.get("sarjor", 0)) > 0:
			envanter["sarjor"] -= 1
			if envanter["sarjor"] <= 0:
				envanter.erase("sarjor")
			mag = 8
			ipucu("Şarjör değişti.")
			Ses.cal("reload", 1.0)
			bekleme = 0.8
			return
		var m := int(envanter.get("mermi", 0))
		if m > 0:
			var q := mini(8, m)
			envanter["mermi"] = m - q
			if envanter["mermi"] <= 0:
				envanter.erase("mermi")
			mag = q
			ipucu("Mermi dolduruldu.")
			Ses.cal("reload", 1.0)
			bekleme = 0.8
			return
		Ses.cal("bos", 1.0)
		bekleme = 0.35
		_yakina_gec("Mermi bitti.")
		return
	mag -= 1
	sarsinti = maxf(sarsinti, 0.045)
	tut_say("shot")
	# susturucu kendiliğinden takılır, 10 atışta patlar
	var sus := int(_bayrak.get("susD", 0))
	if sus <= 0 and int(envanter.get("susturucu", 0)) > 0:
		envanter["susturucu"] -= 1
		if envanter["susturucu"] <= 0:
			envanter.erase("susturucu")
		sus = 10
		ipucu("Susturucu takıldı.")
	if sus > 0:
		_bayrak["susD"] = sus - 1
		if sus == 1:
			ipucu("Susturucu patladı.")
	Ses.cal("shotS" if sus > 0 else "shot", 0.8)
	get_tree().create_timer(0.42).timeout.connect(func() -> void: Ses.cal("kovan", 0.8))
	bekleme = 0.45
	vurus_t = 0.2
	gurultu_t = 1.0 if sus > 0 else 4.5
	zombi_yon.ses(px, pz, 8.0 if sus > 0 else 30.0)
	var hz = zombi_yon.nisan(10.0, 0.5)
	var bd := 9.0
	if hz != null:
		bd = Vector2(hz.x - px, hz.z - pz).length()
	elif ic:   # mermi duvarda kalır
		bd = 0.6
		while bd < 9.0 and bos_mu(px + fx * bd, pz + fz * bd, 0.05):
			bd += 0.3
	_vurus_pozu()
	oyuncu.yaw = atan2(fx, fz)
	zombi_yon.ates_izi(oyuncu, px + fx * bd, pz + fz * bd)
	if hz != null:
		zombi_yon.hasar_ver(hz, dmg)


var ic := false
var ic_orig := Vector2.ZERO
var ic_arka: Node      # odanın çevresindeki puslu manzara
var yakit := 0
var basinc := 100.0
var _koruk_t := 0


## Cephane bitince eldeki en güçlü yakın dövüş aletine, yoksa yumruğa geçer
func _yakina_gec(neden: String) -> void:
	var en := 0
	for i in aletler.size():
		var A: Dictionary = ALETLER[aletler[i].id]
		if A.has("gun") or A.has("rng") or A.has("rod") or A.has("at"):   # mızrak fırlatılır
			continue
		if float(A.dmg) > float(ALETLER[aletler[en].id].dmg):
			en = i
	alet_i = en
	ipucu("%s %s" % [neden, "Yumruğa geçtin." if aletler[en].id == "el" else "%s eline alındı." % str(ALETLER[aletler[en].id].n)])


func _menzilli(T: Dictionary, tid: String) -> void:
	if enerji < 4:
		ipucu("Çok yorgunsun.")
		return
	var mkat := (1.25 * (1.15 if jlv() >= 3 else 1.0)) if Oturum.meslek_id() == "ask" else 1.0
	if tid == "el":
		mkat *= 1.0 + 0.3 * hava_yon.glv("eldiven")
	var dmg: float = float(T.dmg) * mkat
	if T.has("zip"):
		if int(envanter.get("zipkin", 0)) <= 0:
			bekleme = 0.35
			_yakina_gec("Ok bitti.")
			return
		envanter["zipkin"] -= 1
		if envanter["zipkin"] <= 0:
			envanter.erase("zipkin")
		bekleme = float(T.get("cd", 1.0))
		vurus_t = 0.3
		_harca(6)
		var hz = zombi_yon.nisan(float(T.get("uz", 16.0)), 0.9)
		var bd := float(T.get("uz", 16.0)) - 2.0
		if hz != null:
			bd = Vector2(hz.x - px, hz.z - pz).length()
		_vurus_pozu()
		oyuncu.yaw = atan2(fx, fz)
		zombi_yon.ates_izi(oyuncu, px + fx * bd, pz + fz * bd, "zipkin")
		Ses.cal("yay", 1.0)
		if hz != null:
			if tid != "zipkinAtici":   # ok deler geçer: çizgideki arkadakiler
				var kl := 1 if tid == "arbalet2" else 2
				for q in zombi_yon.liste.duplicate():
					var u := Vector2(q.x - px, q.z - pz)
					var il := u.dot(Vector2(fx, fz))
					if kl > 0 and q != hz and il > bd and il < bd + 4.0 and absf(u.x * fz - u.y * fx) < 0.5:
						kl -= 1
						zombi_yon.hasar_ver(q, dmg * 0.6)
			zombi_yon.hasar_ver(hz, dmg)
		_asinma()
	elif T.has("sap"):
		if int(envanter.get("tas", 0)) <= 0:
			bekleme = 0.35
			_yakina_gec("Taş bitti.")
			return
		envanter["tas"] -= 1
		if envanter["tas"] <= 0:
			envanter.erase("tas")
		bekleme = 0.75
		vurus_t = 0.24
		_harca(3)
		zombi_yon.ses(px, pz, 3.0)
		var hs = zombi_yon.nisan(9.5, 0.86)
		var bs := 9.0
		if hs != null:
			bs = Vector2(hs.x - px, hs.z - pz).length()
		var tnk = ders_yon.hedef(9.5, 0.86) if hs == null else null
		if tnk != null:
			bs = Vector2(tnk.x - px, tnk.z - pz).length()
		_vurus_pozu()
		oyuncu.yaw = atan2(fx, fz)
		zombi_yon.ates_izi(oyuncu, px + fx * bs, pz + fz * bs, "tas", 0.95 if hs != null else (0.7 if tnk != null else 0.1))
		Ses.cal("sapan", 0.9)
		if hs != null:
			zombi_yon.hasar_ver(hs, dmg)
		elif tnk != null:
			ders_yon.vuruldu(tnk)
		else:   # boşa giden taş: zombiler düştüğü yere gider
			var tx := px + fx * bs
			var tz := pz + fz * bs
			get_tree().create_timer(0.35).timeout.connect(func() -> void:
				Ses.cal("tasSek", 0.7)
				zombi_yon.ses(tx, tz, 9.0))
		_asinma()
	elif T.has("ag"):
		bekleme = 1.3
		vurus_t = 0.32
		_harca(8)
		zombi_yon.ses(px, pz, 4.0)
		var ha = zombi_yon.nisan(6.0, 0.5)
		var ba := 3.5
		if ha != null:
			ba = Vector2(ha.x - px, ha.z - pz).length()
		_vurus_pozu()
		oyuncu.yaw = atan2(fx, fz)
		Ses.cal("ag", 1.0)
		var tut: int = zombi_yon.ag_at(px + fx * ba, pz + fz * ba, 1.9)
		if tut > 0:
			ders_yon.denendi("silA")
			hud.yukselen(px + fx * ba, pz + fz * ba, "%d ZOMBİ AĞDA" % tut if tut > 1 else "AĞDA", Color("#d6b985"), 2.2)
		_asinma()
	elif T.has("nail"):
		if int(envanter.get("civi", 0)) <= 0:
			bekleme = 0.35
			_yakina_gec("Çivi bitti.")
			return
		if basinc < 7.0:
			ipucu("Kol boşaldı. Biraz bekle, yeniden kuruluyor.")
			bekleme = 0.5
			return
		envanter["civi"] -= 1
		if envanter["civi"] <= 0:
			envanter.erase("civi")
		basinc -= 7.0
		bekleme = 0.28
		vurus_t = 0.16
		_harca(1.5)
		gurultu_t = maxf(gurultu_t, 0.8)
		zombi_yon.ses(px, pz, 7.0)
		var hz2 = zombi_yon.nisan(8.0, 0.93)
		var bd2 := 7.0
		if hz2 != null:
			bd2 = Vector2(hz2.x - px, hz2.z - pz).length()
		_vurus_pozu()
		oyuncu.yaw = atan2(fx, fz)
		zombi_yon.ates_izi(oyuncu, px + fx * bd2, pz + fz * bd2, "civi")
		Ses.cal("dikis", 0.9)
		if hz2 != null:
			if not zombi_yon._agir(hz2):   # bacağa çivi: yavaşlar
				hz2["yavas"] = 3.0
			zombi_yon.hasar_ver(hz2, dmg)
		if randf() < 0.4:
			_asinma()
	elif T.has("flame"):
		if yakit <= 0:
			if int(envanter.get("odun", 0)) > 0:
				envanter["odun"] -= 1
				if envanter["odun"] <= 0:
					envanter.erase("odun")
				yakit = 24
				ipucu("Köz dolduruldu (1 odun).")
			else:
				_yakina_gec("Köz bitti, odun lazım.")
			bekleme = 0.5
			return
		yakit -= 1
		bekleme = 0.14
		vurus_t = 0.2
		_harca(0.5)
		gurultu_t = maxf(gurultu_t, 0.8)
		zombi_yon.ses(px, pz, 9.0)
		for k in 3:
			var r := 0.7 + k * 0.9 + randf() * 0.4
			var a := (randf() - 0.5) * 0.5
			var c := cos(a)
			var s := sin(a)
			var ex := px + (fx * c - fz * s) * r
			var ez := pz + (fx * s + fz * c) * r
			zombi_yon.iz(ex - fx * 0.3, ez - fz * 0.3, ex + fx * 0.3, ez + fz * 0.3, Color(1.0, 0.55 + randf() * 0.3, 0.1))
		_koruk_t = maxi(0, _koruk_t - 1)
		if _koruk_t == 0:   # her püskürtmede değil, iki üflemede bir
			_koruk_t = 2
			Ses.cal("koruk", 0.9)
		zombi_yon.alev(dmg)
		if randf() < 0.3:
			_asinma()


func _ammo_guncelle() -> void:
	var t: Dictionary = alet()
	if ALETLER[t.id].has("rng"):
		var T2: Dictionary = ALETLER[t.id]
		if T2.has("zip"):
			ammo_l.text = "×%d" % int(envanter.get("zipkin", 0))
		elif T2.has("sap"):
			ammo_l.text = "%d taş" % int(envanter.get("tas", 0))
		elif T2.has("ag"):
			ammo_l.text = "×%d" % ceili(float(t.dur))
		elif T2.has("nail"):
			ammo_l.text = "%d · %%%d" % [int(envanter.get("civi", 0)), roundi(basinc)]
		else:
			ammo_l.text = "%d · %d odun" % [yakit, int(envanter.get("odun", 0))]
		ammo_l.visible = true
		return
	if ALETLER[t.id].has("gun"):
		ammo_l.text = "%d/%d" % [mag, int(envanter.get("sarjor", 0)) * 8 + int(envanter.get("mermi", 0))]
		ammo_l.visible = true
	else:
		ammo_l.visible = false


func _harca(c: float) -> void:
	enerji = maxf(0, enerji - c * 0.3 * (0.7 if Oturum.meslek_id() == "itf" and jlv() >= 2 else 1.0))
	enerji_bekle = 1.0


## Otomatik vuruş: elinde yakın dövüş aleti varken menzile giren düşmana kendiliğinden vurur.
## Tabanca ve yay kendiliğinden ateş etmez (mermi gitmesin); eğilerek gizlenirken de karışmaz.
func _oto_hedef() -> bool:
	if egiliyor or oyuncu.swim or kilit or ic or olu or enerji < 10.0 or uretim_yon.aktif() or el_is.aktif() or balik_yon.on:
		return false
	var T: Dictionary = ALETLER[alet().id]
	if T.has("rod") or T.has("rng") or T.has("gun") or T.has("zip") or T.has("dola") or alet().id == "kanca":
		return false
	var r: float = minf(float(T.get("reach", 1.35)), 1.6) + 0.05
	return zombi_yon.hedef(r, _istek_yon(), -0.3 if mv > 0.0 else -1.0, false, true, false) != null


## Vuruşun hedefi: savuruş bitene kadar yüz ona dönük kalır, yürüme yönü vuruşu kaçırtmaz
var vur_h = null
var _halka_h: MeshInstance3D      # hedefin ayağındaki kırmızı halka


func _istek_yon() -> Vector2:
	return Vector2(fx, fz)


func _hedefe_don() -> bool:
	if vur_h == null or (vurus_t <= 0.0 and bekleme <= 0.0) or vur_h.hp <= 0.0:
		return false
	var u := Vector2(vur_h.x - px, vur_h.z - pz)
	if u.length() < 0.3 or u.length() > 16.0:
		return false
	fx = u.normalized().x
	fz = u.normalized().y
	return true


func _hedef_halka() -> void:
	if _halka_h == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in 20:
			if k % 5 == 4:      # dört parçalı halka
				continue
			var a := Vector2.from_angle(k * TAU / 20.0)
			var b := Vector2.from_angle((k + 1) * TAU / 20.0)
			for q in [a * 0.40, a * 0.50, b * 0.50, a * 0.40, b * 0.50, b * 0.40]:
				st.add_vertex(Vector3(q.x, 0.0, q.y))
		_halka_h = MeshInstance3D.new()
		_halka_h.mesh = st.commit()
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1.0, 0.27, 0.18, 0.85)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_halka_h.material_override = m
		_halka_h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_halka_h)
	var T: Dictionary = ALETLER[alet().id]
	var q = null
	if not olu and not kilit and not T.has("rod"):
		if T.has("gun") or T.has("rng"):
			q = zombi_yon.hedef(10.0 if T.has("gun") else minf(float(T.get("uz", 9.5)), 12.0), _istek_yon(), 0.5 if T.has("gun") else 0.88, true, false, false)
		else:
			q = zombi_yon.hedef(float(T.get("reach", 1.35)) + 0.7, _istek_yon(), -0.3 if mv > 0.0 else -1.0, false, false, false)
	_halka_h.visible = q != null
	if q != null:
		_halka_h.position = Vector3(q.x, (q.node.position.y if q.get("node") != null else 0.0) + 0.035, q.z)
		_halka_h.rotation.y += get_process_delta_time() * 1.2


var _izl5 := 0.0


func vur() -> void:
	if kacir_yon != null and kacir_yon.bagli():
		return
	if uretim_yon != null and uretim_yon.aktif():
		uretim_yon.birak(true)
	if el_is != null and el_is.aktif():
		el_is.birak(el_is.ne != "ye" and el_is.ne != "ic")
	if balik_yon != null and balik_yon.on:
		balik_yon.vur(1)
		return
	if bekleme > 0:
		return
	if enerji < 5:
		ipucu("Çok yorgunsun.")
		return
	var tid: String = alet().id
	var T: Dictionary = ALETLER[tid]
	if T.has("rod"):
		balik_yon.vur(int(T.rod))
		return
	if T.has("rng"):
		_menzilli(T, tid)
		return
	if tid == "kanca":
		_kanca_at()
		return
	if T.has("at") and (T.has("dola") or zombi_yon.en_yakin(1.7) == null):   # yakındakini dürter, uzaktakine fırlatır
		_mizrak_at()
		return
	var guc_alet := T.has("chop") or T.has("mine")
	bekleme = float(T.get("cd", 0.6 if T.has("reach") else 0.5))
	vurus_t = 0.32
	vurus_sure = 0.32
	vurus_stil = (vurus_stil + 1) % 4
	if not T.has("gun"):
		vurus_sure = minf(bekleme * 0.96, SILAHB.sure(tid))
		vurus_t = vurus_sure
	if not T.has("gun"):   # boşa sallamak az ses çıkarır (eskiden tabanca kadar gürültülüydü)
		gurultu_t = maxf(gurultu_t, 0.6)
		zombi_yon.ses(px, pz, 5.0)
	var mkat := 1.0
	if Oturum.meslek_id() == "ask":
		mkat = 1.25 * (1.15 if jlv() >= 3 else 1.0)
	elif Oturum.meslek_id() == "dok" and not T.has("gun"):
		mkat = 0.85
	if T.has("gun"):
		_ates(float(T.dmg) * mkat)
		return
	var rch: float = T.get("reach", 1.35)
	var zh = zombi_yon.hedef(rch + 0.2, _istek_yon(), -0.3 if mv > 0.0 else -1.0)
	vur_h = zh
	if zh != null:
		var zd := Vector2(zh.x - px, zh.z - pz).length()
		if zd > 0.35:
			fx = (zh.x - px) / zd
			fz = (zh.z - pz) / zd
	else:   # Kurt Deresi köpekleri ve Topal: onlara da döner
		for a in vahsi_yon.liste:
			var ad := Vector2(a.x - px, a.z - pz)
			if a.sp in ["kurt", "topal"] and ad.length() < rch + 0.35 and ad.length() > 0.35:
				fx = ad.x / ad.length()
				fz = ad.y / ad.length()
	if zh == null:
		_kaynaga_don()
	_vb = {"t": vurus_sure * SILAHB.inis(tid), "T": T, "tid": tid, "mkat": mkat, "rch": rch}
	var agir: bool = SILAHB.hareket(tid, 0) == "agir"
	if tid != "el":
		var hr: String = SILAHB.hareket(tid, vurus_stil)
		if hr != "dur":
			get_tree().create_timer(vurus_sure * 0.34, false).timeout.connect(func() -> void:
				if not olu:
					EFEKT.savur(self, Vector3(px, 0.95, pz), atan2(fx, fz), rch * 0.92, -1.0 if hr == "ters" else 1.0, Color(0.95, 0.96, 1.0), hr in ["ust", "agir"]))
	get_tree().create_timer(vurus_sure * 0.24).timeout.connect(func() -> void: Ses.cal("swing", 0.7 if agir else 0.55, 0.78 if agir else (1.25 if vurus_sure < 0.33 else 1.0)))


## Yakında zombi yoksa en yakın ağaç, kaya ya da hurdaya döner
func _kaynaga_don() -> void:
	var hedef = null
	var hd := 1.7
	for n in dugumler:
		if not n.alive:
			continue
		var d := Vector2(n.x - px, n.z - pz).length()
		if d < hd:
			hd = d
			hedef = n
	if hedef and hd > 0.35:
		fx = (hedef.x - px) / hd
		fz = (hedef.z - pz) / hd


## Silah indi: isabet, hasar, kaynak
func _vur_indir() -> void:
	var T: Dictionary = _vb.T
	var tid: String = _vb.tid
	var mkat: float = _vb.mkat
	var rch: float = _vb.rch
	_vb = {}
	if olu or alet().id != tid:
		return
	_hedefe_don()
	var agir: bool = SILAHB.hareket(tid, 0) == "agir"
	if envanter.has("yabanDisi"):
		mkat *= 1.2
	var once: int = oldurulen
	if vahsi_yon.vur(T, float(T.dmg) * mkat, rch) or zombi_yon.vur(T, float(T.dmg) * mkat, rch):
		tut_say("auto")
		if T.has("ses"):
			Ses.cal(str(T.ses), 0.9)
		var sessiz: bool = zombi_yon.SILAH.tip(tid) == "sessiz"
		gurultu_t = maxf(gurultu_t, 0.6 if sessiz else 1.8)
		zombi_yon.ses(px, pz, 4.0 if tid == "el" or sessiz else 9.0)
		var son: bool = oldurulen > once
		_dur_t = 0.085 if agir else (0.065 if son else 0.045)
		sarsinti = maxf(sarsinti, 0.055 if agir else (0.035 if son else 0.018))
		_harca(9 if T.has("reach") or "Balta" in tid or "Kazma" in tid else 8)
		_asinma()
		return
	_kaynaga_don()
	# öndeki kaynak
	var best = null
	var bd := 1.6
	for n in dugumler:
		if not n.alive:
			continue
		var dx: float = n.x - px
		var dz: float = n.z - pz
		var d := Vector2(dx, dz).length()
		if d > bd:
			continue
		if d > 0.5 and (dx * fx + dz * fz) / d < 0.1:
			continue
		best = n
		bd = d
	if best == null:
		_harca(7)
		return
	var odun_mu: bool = best.type == "tree" or best.type == "dead"
	if T.get("chop", 0) > 0 or T.get("mine", 0) > 0:
		Ses.cal("chop" if odun_mu else "mine", 0.9)
		Oturum.titre(18, 0.45)
		_dur_t = 0.05
	var pw: int = T.get("chop", 0) if odun_mu else T.get("mine", 0)
	if pw == 0:
		ipucu("Ağaç kesmek için balta lazım. Üretim menüsünden Taş Balta yap." if odun_mu else "Bunu kırmak için kazma lazım. Üretim menüsünden Taş Kazma yap.")
		best.hit = 0.12
		_dug_t = 0.4
		return
	_harca((5 if "Balta" in tid else 8) if odun_mu else (7 if "Kazma" in tid else 8))
	best.hit = 0.18
	_dug_t = 0.4
	if odun_mu:
		EFEKT.yaprak(self, best.x, best.z)
	else:
		EFEKT.darbe(self, best.x, best.z, Vector2(fx, fz), false, true)
	best.hp -= 2 if (odun_mu and Oturum.meslek_id() == "itf" and jlv() >= 3) else 1
	if odun_mu:
		jadd("itf", 1)
	var id := "odun" if odun_mu else ("tas" if best.type == "rock" else "demir")
	var sk := "odun" if odun_mu else "maden"
	hava_yon.sk_kullan(sk)
	var verim: int = pw + (1 if hava_yon.sk_lv(sk) >= 3 else 0) + (1 if id == "demir" else 0)      # hurdadan vuruş başına bir demir fazla
	ver(id, verim, best.x, best.z)
	dg_ekle("odun" if odun_mu else id, verim)
	if best.type == "rock" and "Kazma" in tid:
		tut_say("rock")
	xp_ekle(1)
	if odun_mu and randf() < 0.7:
		ver("dal", 1, best.x, best.z, 0.25)
	if best.type == "scrap":
		if randf() < 0.35:
			ver("civi", 1, best.x, best.z, 0.25)
		var r := randf()
		if r < 0.18:
			ver("boru", 1, best.x, best.z, 0.25)
		elif r < 0.32:
			ver("disli", 1, best.x, best.z, 0.25)
		elif r < 0.42:
			ver("bakir", 1, best.x, best.z, 0.25)
	_asinma()
	if best.hp <= 0:
		best.alive = false
		if odun_mu:
			EFEKT.yaprak(self, best.x, best.z, true)
		Ses.cal("agacDus" if odun_mu else "kayaKir", 0.8)
		Oturum.titre(70, 0.7)
		_dugum_ac(best)
		_gorunurluk(true)


func _asinma() -> void:
	var t: Dictionary = alet()
	if ALETLER[t.id].max == 0:
		return
	t.dur -= (0.5 if (Oturum.meslek_id() == "itf" and ALETLER[t.id].has("chop")) else 1.0) * (1.0 if nobet_yon == null else pow(0.5, float(nobet_yon.kac.get("saglam", 0))))
	if t.dur <= 0:
		hud.duyur("%s kırıldı!" % ALETLER[t.id].n)
		aletler.remove_at(alet_i)
		alet_i = 0


## Çantadaki en iyi olta
func _olta_i() -> int:
	var en := -1
	for i in aletler.size():
		var rv := int(ALETLER[aletler[i].id].get("rod", 0))
		if rv > 0 and (en < 0 or rv > int(ALETLER[aletler[en].id].rod)):
			en = i
	return en


## En yakındaki etkileşim kazanır (eskiden kişi, kapı ve su her şeyin önüne geçiyordu, yanındaki kasa açılamıyordu)
func en_yakin_etkilesim():
	var ad: Array = []   # [uzaklık - öncelik payı, hedef]
	var uz := func(x, z) -> float: return Vector2(float(x) - px, float(z) - pz).length()
	if not olu:
		var nn = npc_yon.en_yakin(1.9) if npc_yon != null else null
		if nn != null:
			# parmaklığın arkasındaki Kemal, koridordaki dolabın gerisinde kalmasın
			var pesde: bool = float(nn.get("yrT", 0.0)) > 0.0   # peşinden gelen: yanındaki her şeyin gerisinde kalır, eşya toplamaya engel olmaz
			ad.append([uz.call(nn.x, nn.z) + (3.0 if pesde else (-1.8 if bolge == "hapishane" else -0.6)), nn])
		var kd = kopek_yon.yakin() if kopek_yon != null else null
		if kd != null and not ic:
			ad.append([uz.call(kd.x, kd.z) + 2.5, {"kopek": kd, "x": kd.x, "z": kd.z}])
		var ys = insa_yon.en_yakin() if insa_yon != null else null
		if ys != null:
			ad.append([uz.call(ys.x, ys.z) - 0.8, {"yapi": ys, "x": ys.x, "z": ys.z}])
		if not ic and _ham_say() > 0:
			var ap = _pisirme_yeri()
			if ap != null:
				ad.append([uz.call(ap[0], ap[1]) - 0.8, {"pisir": ap, "x": ap[0], "z": ap[1], "kind": "pisir"}])
		if not ic and int(envanter.get("kirliSu", 0)) > 0:
			var kp = _pisirme_yeri()
			if kp != null:
				ad.append([uz.call(kp[0], kp[1]) - 0.7, {"kaynat": kp, "x": kp[0], "z": kp[1], "kind": "kaynat"}])
		if not ic and not balik_yon.on and not Oturum.kapali(bolge):
			var rod_var: bool = int(ALETLER[alet().id].get("rod", 0)) > 0
			var oi := _olta_i()
			if oi >= 0 and not rod_var:      # çantada olta varsa suyun kenarında tek dokunuş
				var sw3: Dictionary = balik_yon.su_yakin()
				if not sw3.is_empty():
					ad.append([minf(0.8, uz.call(sw3.x, sw3.z)) + (0.0 if su >= 45.0 else 0.5), {"olta": oi, "x": float(sw3.x), "z": float(sw3.z), "kind": "olta"}])
			if not rod_var or int(envanter.get("bosKonserve", 0)) > 0:
				var sw: Dictionary = balik_yon.su_yakin()
				if not sw.is_empty() and (str(sw.get("kind", "")) != "sea" or veri.has("tatli")):   # deniz suyu içilmez
					ad.append([minf(1.0, uz.call(sw.x, sw.z)), {"su": sw, "x": float(sw.x), "z": float(sw.z), "kind": "su"}])
		for q in ix_liste:
			var dq: float = uz.call(q.x, q.z)
			if dq < q.r and not (q.id == "kopru" and _bayrak.has("brg")):   # biten köprüde yapacak iş yok
				ad.append([dq * minf(1.0, 1.5 / maxf(0.1, q.r)) - 0.4, {"ix": q, "x": q.x, "z": q.z, "kind": "ix"}])
		for tb in veri.boats:
			if (tb.dock or tb.start) and not (tb.start and bolge == "sessiz_vadi") and uz.call(tb.x, tb.z) < 3.2:
				ad.append([uz.call(tb.x, tb.z) - 1.5, {"tekne": tb, "x": float(tb.x), "z": float(tb.z), "kind": "tekne"}])
		var bn = bina_yon.en_yakin() if bina_yon != null else null
		if bn != null:
			ad.append([uz.call(bn.dx, bn.dz) + 1.2, {"bina": bn, "x": float(bn.dx), "z": float(bn.dz), "kind": "bina"}])
	var yl = yagma_yon.en_yakin() if yagma_yon != null else null
	if yl != null:
		ad.append([uz.call(yl.x, yl.z), yl])
	for p in toplananlar:
		if p.alive:
			var d: float = uz.call(p.x, p.z)
			if d < 0.95:
				ad.append([d, p])
	var best = null
	var bd := INF
	for a in ad:
		if a[0] < bd:
			bd = a[0]
			best = a[1]
	return best


func etkilesim() -> void:
	var p = en_yakin_etkilesim()
	if p == null:
		return
	if p.has("ln"):
		npc_yon.konus(p)
		return
	if p.has("kopek"):
		kopek_yon.etkilesim(p.kopek)
		return
	if p.has("yapi"):
		insa_yon.kullan(p.yapi)
		return
	if p.has("bina"):
		bina_yon.gir(p.bina)
		return
	if p.has("tekne"):
		_tekne_kullan(p.tekne)
		return
	if p.has("pisir"):
		if not el_is.aktif():
			pisir_basla()
		return
	if p.has("kaynat"):
		if not el_is.aktif():
			kaynat_basla()
		return
	if p.has("olta"):
		alet_i = _olta_i()
		vur()
		return
	if p.has("su"):
		_gol_su()
		return
	if p.has("ix"):
		if p.ix.has("fn"):
			p.ix.fn.call()
		else:
			HAPIS.ix_kullan(self, p.ix)
		return
	if p.has("cont0"):
		yagma_yon.ac(p)
		return
	if p.has("gslot"):
		var gs: String = p.gslot
		var gl: int = int(p.glv)
		var gmev: int = hava_yon.glv(gs)
		var gdaha: bool = (ESYAVERI.CRK[gmev] >= ESYAVERI.CRK[gl]) if gs == "canta" else (gmev >= gl)
		if gdaha:
			ipucu("Zaten bu parçanın aynısını ya da daha iyisini giyiyorsun.")
			return
		p.alive = false
		p.mi.visible = false
		Ses.cal("pick", 0.8)
		hava_yon.gear()[gs] = {"l": gl, "d": float(p.gd)}
		hud.duyur("+ " + str(ESYAVERI.GEARN[gs][gl - 1]) + "!", "", 2.0)
		return
	if p.has("emanet") or p.has("kn"):
		p.alive = false
		p.mi.visible = false
		Ses.cal("pick", 0.8)
		if p.has("emanet"):
			kg_yon.emanet_al(p)
		else:
			kg_yon.kalas_al(p)
		return
	if ALETLER.has(p.kind) and p.has("dur"):
		_mizrak_al(p)
		return
	if canta_yer(p.kind) <= 0:
		ipucu("Çanta dolu! Sırt çantası yap ya da eşya bırak.")
		return
	p.alive = false
	p.mi.visible = false
	Ses.cal("pick", 0.8)
	var adet: int = p.adet if p.has("adet") else ((1 + (1 if randf() < 0.4 else 0)) if p.kind == "tas" else 1)
	ver(p.kind, adet, p.x, p.z)
	xp_ekle(1)
	if p.kind == "bosKonserve" and not _bayrak.has("kutu"):
		_bayrak["kutu"] = 1
		ipucu("Kutuya gölette su doldur, kaynat.")
	if p.kind == "mantar" and not _bayrak.has("mantar"):
		_bayrak["mantar"] = 1
		ipucu("Kırmızı benekli mantar zehirli!")


var _bayrak := {}


func _gece() -> float:
	return (1.0 - tod / 0.06) if tod < 0.06 else (0.0 if tod < 0.64 else ((tod - 0.64) / 0.12 if tod < 0.76 else 1.0))


## Uyuyunca: gece atlanır, gün ağarmış olur
func sabah_ol() -> void:
	tod = 0.055
	_yeni_gun()


func _yeni_gun() -> void:
	dg_goster()
	gun += 1
	insa_yon.gunluk()
	us_yon.gunluk()
	hava_yon.sabah()
	Ses.cal("birds", 0.8)
	yagma_yon.yeni_gun()
	nehir_yon.yeni_gun()
	hud.duyur("%d. Gün" % gun, "Sabah oldu.")
	for i in _ilk_esya:   # yalnız haritanın kendi eşyası; oyuncunun bırakıp geri aldığı yeniden çıkmasın
		var p: Dictionary = toplananlar[i]
		if not p.alive and not p.has("yok") and randf() < 0.5:
			p.alive = true
	for n in dugumler:
		if not n.alive and not n.has("yok") and randf() < 0.35:
			n.alive = true
			n.hp = n.max
			for j in range(floori((n.z - 0.35) * 2), ceili((n.z + 0.35) * 2)):
				for i in range(floori((n.x - 0.35) * 2), ceili((n.x + 0.35) * 2)):
					if Vector2((i + 0.5) / 2.0 - px, (j + 0.5) / 2.0 - pz).length() > 0.8:
						engel[j * R2 + i] = 1
			_dugum_ek(n)
	_gorunurluk(true)


func _statlar(dt: float, hareketli: bool) -> void:
	if zehir > 0.0:
		zehir -= dt
		can = maxf(1.0, can - dt * 1.0)
		_zehir_t += dt
		if zehir_vig != null:
			zehir_vig.modulate.a = (0.35 + 0.15 * sin(_zehir_t * 5.0)) * minf(1.0, zehir / 2.0 + 0.2)
	elif zehir_vig != null and zehir_vig.modulate.a > 0.0:
		zehir_vig.modulate.a = 0.0
		_zehir_t = 0.0
	if kanama > 0.0:
		kanama = 0.0 if Oturum.god or not Oturum.gercekci() else maxf(0.0, kanama - dt)
		can = maxf(1.0, can - dt * 0.45)
	# enerji
	if not (kosuyor and hareketli):
		if enerji_bekle > 0:
			enerji_bekle -= dt
		else:
			enerji = minf(100, enerji + dt * (20.0 if (egiliyor or not hareketli) else 11.0))
	if yorgun and enerji > 25:
		yorgun = false
	# açlık / susuzluk / can
	var mid := Oturum.meslek_id()
	var dr := (0.85 if mid == "cif" else 1.0) * (1.35 if Oturum.gercekci() else 1.0)
	if kirli_t > 0.0:
		dr *= 2.6
		kirli_t = maxf(0.0, kirli_t - dt)
	aclik = maxf(0, aclik - dt * 0.045 * dr * (1.15 if mid == "ask" else 1.0))
	su = maxf(0, su - dt * 0.06 * dr)
	if aclik <= 0 or su <= 0:
		can = maxf(0, can - dt * 1.2)
	else:
		var rg := 0.25 if (aclik > 60 and su > 60) else 0.0
		if can > 0.0:   # sıfırlanan can, ölüm denetiminden önce geri dolmasın
			can = minf(can_max(), can + rg * dt)
	if Oturum.god:
		can = can_max()
	if Oturum.sinirsiz_enerji:
		enerji = 100.0
	bekleme = maxf(0, bekleme - dt)
	if _dur_t > 0.0:
		_dur_t -= dt
	else:
		vurus_t = maxf(0, vurus_t - dt)
	if not _vb.is_empty():
		_vb.t = float(_vb.t) - dt
		if _vb.t <= 0.0:
			_vur_indir()
	# gün döngüsü (web: 300 sn = 1 gün)
	tod += dt / 300.0
	if tod >= 1:
		tod -= 1
		_yeni_gun()


var _vt_onceki := 0.0
var _ates_son := 0.0
var _nisan_bit := 0.0


func _vurus_pozu() -> void:
	# web: armA / armY / armZ
	oyuncu.atk_var = vurus_t > 0
	if insa_yon != null and insa_yon.is_yon.poz():
		return
	if uretim_yon != null and uretim_yon.poz():
		return
	if el_is != null and el_is.poz():
		return
	oyuncu.tool_id = "" if alet().id == "el" else str(alet().id)
	# web: tabanca / menzilli aletler vuruşta sallanmaz, kol öne kalkar ve nişan alır
	var ad: Dictionary = ALETLER.get(str(alet().id), {})
	var nisanli: bool = ad.has("gun") or ad.has("rng")
	var simdi := Time.get_ticks_msec()
	if nisanli and vurus_t > _vt_onceki + 0.001:
		_ates_son = simdi
	_vt_onceki = vurus_t
	if nisanli and vurus_t > 0:
		_nisan_bit = simdi + 900.0
	oyuncu.gun_a = 0.75 if nisanli else 0.0
	oyuncu.iki_el = nisanli and _nisan_bit > simdi
	if nisanli and _nisan_bit > simdi:
		var rc := maxf(0.0, 1.0 - (simdi - _ates_son) / 140.0)
		oyuncu.atk_var = true
		oyuncu.atk = -1.5 + rc * 0.55
		oyuncu.gun_a = 1.5 - rc * 0.85
		oyuncu.atk_y = 0
		oyuncu.atk_z = 0
		return
	if ad.has("kalkan") and not oyuncu.swim:   # kapak göğüs hizasında, öne dönük
		var it := sin(clampf(vurus_t / 0.32, 0.0, 1.0) * PI)
		oyuncu.atk_var = true
		oyuncu.atk = -1.15 - 0.35 * it
		oyuncu.gun_a = 1.0 + 0.35 * it
		oyuncu.atk_y = -0.35
		oyuncu.atk_z = 0
		return
	oyuncu.vt = -1.0
	if vurus_t <= 0 and oyuncu._sk != null:
		oyuncu.atk_var = false
	if vurus_t <= 0:
		return
	if oyuncu._sk != null and not oyuncu.swim:   # yeni gövde: bütün vücut vurur (karakter.gd VUR)
		oyuncu.atk_var = false
		oyuncu.vt = 1.0 - vurus_t / vurus_sure
		oyuncu.vtip = SILAHB.hareket(str(alet().id), vurus_stil)
		oyuncu.vyon = -1.0 if (vurus_stil & 1) else 1.0
		return
	var u := 1.0 - vurus_t / vurus_sure
	var e := u / 0.3 if u < 0.3 else 1.0
	var e2 := 0.0 if u < 0.3 else (u - 0.3) / 0.7
	var d := 1.0 if (vurus_stil & 1) else -1.0
	var ease := func(x: float) -> float: return x * x * (3 - 2 * x)
	if str(alet().id) == "mizrak" and vurus_stil < 2:
		var ue: float = u / 0.35 if u < 0.35 else 1.0 - (u - 0.35) / 0.65 * 0.6
		oyuncu.atk = lerpf(-0.5, -1.55, ease.call(ue))
		oyuncu.atk_y = sin(u * PI) * 0.15 * d
		oyuncu.atk_z = 0
	elif vurus_stil < 2:
		oyuncu.atk = lerpf(-0.45, -3.0, ease.call(e)) if u < 0.3 else lerpf(-3.0, -0.5, ease.call(minf(1, e2 * 1.6)))
		oyuncu.atk_y = 0
		oyuncu.atk_z = 0
	else:
		oyuncu.atk = -1.45
		var ya: float = lerpf(0, -1.25 * d, ease.call(u / 0.25)) if u < 0.25 else lerpf(-1.25 * d, 1.35 * d, ease.call(minf(1, (u - 0.25) / 0.55)))
		oyuncu.atk_y = lerpf(1.35 * d, 0, (u - 0.8) / 0.2) if u > 0.8 else ya
		oyuncu.atk_z = -0.25 * d * sin(u * PI)


func _isiklar(t: float) -> void:
	# web: meşale (gece oyuncunun önünde) + ateş varilleri, en yakın 4 ışık
	var nt: float = _gece() if tesis_yon == null else tesis_yon.gece()
	var L: Array = []
	var fen: bool = nt > 0.05 and not ic and not Oturum.kapali(bolge) and int(envanter.get("fener", 0)) > 0
	if nt > 0.05:
		if fen:   # el feneri varsa ışık öne toplanır, çevrede az ışık kalır
			L.append([Vector3(px + fx * 0.6, 1.6, pz + fz * 0.6), 6.8, Vector3(0.95, 0.85, 0.68) * nt, true])
		else:
			L.append([Vector3(px + fx * 1.2, 1.6, pz + fz * 1.2), 8.0, Vector3(1.25, 1.05, 0.75) * nt, true])
	_fen_a = lerp_angle(_fen_a, atan2(fx, fz), 0.22)
	RenderingServer.global_shader_parameter_set("mz_fen", Vector4(px, pz, sin(_fen_a), cos(_fen_a)))
	RenderingServer.global_shader_parameter_set("mz_fenc", Vector3(2.3, 2.15, 1.75) * (nt if fen else 0.0))
	if ic:
		L.append([Vector3(insa_yon.ODA_M.x, 2.2, insa_yon.ODA_M.y), 9.0, Vector3(1.1, 0.9, 0.6), true])
	var vl: Array = []
	for f in veri.fires + veri.get("kampAtes", []):
		vl.append([Vector3(f[0], 0.9, f[1]), 6.0, Vector3(1, 0.5, 0.2), false])
	vl.sort_custom(func(a, b): return Vector2(a[0].x - px, a[0].z - pz).length() < Vector2(b[0].x - px, b[0].z - pz).length())
	for a in insa_yon.atesler():
		vl.append([Vector3(a[0], 0.9, a[1]), 6.0, Vector3(1, 0.5, 0.2), false])
	vl.sort_custom(func(a, b): return Vector2(a[0].x - px, a[0].z - pz).length() < Vector2(b[0].x - px, b[0].z - pz).length())
	L.append_array(vl)
	for k in 4:
		if k < L.size() and Vector2(L[k][0].x - cam_x, L[k][0].z - cam_z).length() < 26.0:   # ekrana ulaşmayan ışık hesaplanmasın
			var l: Array = L[k]
			var c: Vector3 = l[2]
			if not l[3]:
				c = c * (0.35 + nt * 1.1) * (0.9 + sin(t * 9 + k) * 0.1)
			RenderingServer.global_shader_parameter_set("mz_l%d" % k, Vector4(l[0].x, l[0].y, l[0].z, l[1]))
			RenderingServer.global_shader_parameter_set("mz_c%d" % k, c)
		else:
			RenderingServer.global_shader_parameter_set("mz_c%d" % k, Vector3.ZERO)


# ---------------- ışık (web: lightState) ----------------
static func _karis(a: Vector3, b: Vector3, t: float) -> Vector3:
	return a + (b - a) * t


func _isik() -> void:
	var t := tod
	var nt: float = (1.0 - t / 0.06) if t < 0.06 else (0.0 if t < 0.64 else ((t - 0.64) / 0.12 if t < 0.76 else 1.0))
	var dk := 0.0
	if t > 0.56 and t < 0.8:
		dk = sin((t - 0.56) / 0.24 * PI)
	elif t < 0.12:
		dk = sin(t / 0.12 * PI) * 0.5
	var sun := _karis(Vector3(1, 0.93, 0.82), Vector3(0.3, 0.37, 0.56), nt)   # gece: ay ışığı
	var amb := _karis(Vector3(0.5, 0.52, 0.56), Vector3(0.15, 0.18, 0.27), nt)
	var fog := _karis(Vector3(0.33, 0.34, 0.31), Vector3(0.04, 0.055, 0.095), nt)
	if dk > 0:
		sun = _karis(sun, Vector3(1, 0.55, 0.3), dk * 0.6)
		amb = _karis(amb, Vector3(0.45, 0.36, 0.4), dk * 0.35)
		fog = _karis(fog, Vector3(0.35, 0.25, 0.22), dk * 0.45)
	if bolge == "inis":   # ay ışığı: gece ama seçilebilir
		sun = Vector3(0.34, 0.42, 0.62)
		amb = Vector3(0.17, 0.2, 0.3)
		fog = Vector3(0.045, 0.06, 0.1)
	if ic and GORUNUM.yeni_mi():   # bina içi: duvarların dışı karanlık
		fog = Vector3(0.05, 0.046, 0.044)
	var hv: Dictionary = ATMOS.al(bolge)   # bölgenin kendi havası
	var disari: bool = not ic and not Oturum.kapali(bolge) and bolge != "inis"
	if disari:
		sun *= Vector3.ONE.lerp(hv.g, 1.0 - nt * 0.6)
		amb *= Vector3.ONE.lerp(hv.a, 1.0 - nt * 0.4)
		fog = fog.lerp((hv.s as Vector3) * lerpf(1.0, 0.16, nt), float(hv.k) * (1.0 - dk * 0.4))
	# gölge: sabah batıya uzun, öğlen kısa, akşam doğuya uzun; gece soluk ay gölgesi
	var yag: float = hava_yon.yagis if hava_yon != null else 0.0
	var gu := clampf(t / 0.70, 0.0, 1.0)
	var sd: Array = veri.sun
	var y0 := Vector2(sd[0], sd[2]).normalized()
	var gd := y0.rotated((lerpf(-1.25, 0.0, gu / 0.45) if gu < 0.45 else lerpf(0.0, 0.8, (gu - 0.45) / 0.55)) * (1.0 - nt))
	var boy := lerpf(0.62 + 1.4 * pow(absf(gu - 0.45) / 0.55, 2.4), 0.8, nt)
	var koyu := lerpf(0.42 * smoothstep(0.0, 0.03, t) * (1.0 - smoothstep(0.62, 0.70, t)), 0.20, smoothstep(0.75, 0.82, t) if t > 0.5 else 0.0)
	koyu *= 1.0 - 0.72 * yag
	var ici: bool = ic or Oturum.kapali(bolge)
	var yuv := 1.0 if ici else 0.0
	RenderingServer.global_shader_parameter_set("mz_golge", Vector4(gd.x * boy, gd.y * boy, 0.0 if ici else koyu, yuv))
	RenderingServer.global_shader_parameter_set("mz_sun_dir", Vector3(gd.x * Vector2(sd[0], sd[2]).length(), sd[1], gd.y * Vector2(sd[0], sd[2]).length()))
	# yağış: güneş kapanır, hava kurşuni olur
	if yag > 0.0 and not ici:
		sun = sun.lerp(Vector3(0.52, 0.56, 0.62) * (1.0 - nt) + sun * 0.7 * nt, yag * 0.75)
		amb = amb.lerp(amb * Vector3(0.86, 0.93, 1.04), yag)
		fog = fog.lerp(Vector3(0.27, 0.30, 0.33) * (1.0 - nt) + fog * nt, yag * 0.8)
	var sis := 0.0
	if not ici:
		var vp: float = preload("res://kodlar/vadi.gd").pus(t) if bolge == "sessiz_vadi" else 0.0
		sis = maxf(smoothstep(0.0, 0.01, t) * (1.0 - smoothstep(0.05, 0.13, t)), yag * 0.55)   # sabah sisi
		fog = fog.lerp(Vector3(0.44, 0.47, 0.48), (1.0 - nt) * sis * 0.55)
		if vp > 0.0:   # vadinin sabah sisi
			fog = fog.lerp(Vector3(0.62, 0.66, 0.67), vp * 0.6)
			sis = maxf(sis, vp * 1.9)
		if disari:
			sis = maxf(sis, float(hv.y) * (1.0 - nt * 0.35)) + 0.25 * minf(sis, float(hv.y))
	if toz > 0.0 and not ici:   # toz fırtınası: ortalık sarı, uzak görünmez
		fog = fog.lerp(toz_renk * (1.0 - nt * 0.72), toz)
		sun = sun.lerp(sun * (Vector3(0.70, 0.56, 0.40) if toz_renk.x > toz_renk.z else Vector3(0.55, 0.58, 0.60)), toz)
		amb = amb.lerp(amb * (Vector3(1.05, 0.90, 0.68) if toz_renk.x > toz_renk.z else Vector3(0.96, 1.02, 1.04)), toz)
	var sim: float = hava_yon.simsek if hava_yon != null else 0.0
	if sim > 0.0 and not ici:
		amb += Vector3(0.75, 0.82, 1.0) * sim
		fog += Vector3(0.25, 0.28, 0.36) * sim
	RenderingServer.global_shader_parameter_set("mz_hava", Vector4(0.0 if ici else (hava_yon.zemin_islak if hava_yon != null else 0.0), 0.0 if ici else yag,
		(0.45 + 0.25 * sin(isik_t * 0.21) + 0.12 * sin(isik_t * 0.57 + 1.0)) * (1.0 + yag * 1.1), 0.0 if ici or Oturum.ayar.get("dg", false) else 0.42 * (1.0 - nt) * (1.0 - yag)))
	RenderingServer.global_shader_parameter_set("mz_sun", sun)
	RenderingServer.global_shader_parameter_set("mz_amb", amb)
	RenderingServer.global_shader_parameter_set("mz_fog_color", fog)
	RenderingServer.global_shader_parameter_set("mz_fog_near", lerpf(16.0 - 3.5 * sis, 11.5, 0.0 if ici else toz))
	RenderingServer.global_shader_parameter_set("mz_fog_far", lerpf(34.0 - 5.0 * sis, 21.0, 0.0 if ici else toz))
	ortam.background_color = Color(fog.x, fog.y, fog.z)
	if tesis_yon != null:
		tesis_yon.isik(get_process_delta_time())


# ---------------- oyun döngüsü ----------------
## Hikaye olayları (npc "fin" alanı)
func olay(ad: String) -> void:
	if ad == "kemal":
		_bayrak["kemal"] = 1
	if ad == "korkuFin":
		hud.duyur("Trafo çalıştı", "Son gecenin planı için Hasan Usta’yla konuş.", 4.0)
	elif ad == "saatFin":
		hud.duyur("Meydanın çanı senin", "Kulenin dibindeki ipi çek: zombiler meydana gelir.", 4.6)
	elif ad == "sirenFin":
		Ses.cal("alarmZ", 0.5)
	elif ad == "panFin":
		hud.duyur("Yirmi üç isim", "Dr. Nevin’in anlatacakları var.", 4.0)
	elif ad == "hapisFin":
		hud.duyur("Hapishane tamamlandı", "Kapılar açık. Kemal serbest.", 4.6)
	HAPIS.olay(self, ad)


## Bölgeye özel anahtar öneki (Sessiz Vadi önekli değil: eski kayıtlarla uyumlu)
func on_ek() -> String:
	return "" if bolge == "sessiz_vadi" else bolge + ":"


var _rec_veri := {}


## Atlas'ın kaydı (web: playRec)
func rec_cal(n: int, bitince := Callable()) -> void:
	if _rec_veri.is_empty():
		_rec_veri = JSON.parse_string(FileAccess.get_file_as_string("res://veri/rec.json"))
	var r = _rec_veri.get(str(n))
	if r == null:
		if bitince.is_valid():
			bitince.call()
		return
	_bayrak["rec%d" % n] = 1
	var kac := 0
	for k in _bayrak:
		if str(k).begins_with("rec"):
			kac += 1
	hud.duyur("Atlas’ın kaydı · %d" % n, "Kayıtlar: %d/9" % kac, 3.5)
	var sat: Array = []
	for t in r.t:
		sat.append(["ATLAS · KAYIT", t])
	for t in r.h:
		sat.append(["HATIRA", t])
	if r.has("k"):
		sat.append(["KAYITLAR", r.k])
	get_tree().paused = true
	npc_yon.dlg.dizi(sat, func() -> void:
		get_tree().paused = false
		if bitince.is_valid():
			bitince.call())


## Hapishane alarmı (web: piAlarm / piTick)
func alarm_baslat() -> void:
	if not bolge.begins_with("hapis_") or alarm.get("t", 0.0) > 0.0 or _bayrak.has("noalarm_" + bolge):
		return
	alarm = {"t": 26.0, "s": 0.0, "r": 3.0, "n": 0}
	for q in zombi_yon.liste:
		if q.has("uyku") and q.uyku:
			q.uyku = false
			q.ch = true
	Oturum.titre(350, 0.8)
	hud.duyur("ALARM!", "Uyuyan herkes uyanıyor. Sirenin sesi yayılıyor!", 3.2)


func alarm_kare(dt: float) -> void:
	if alarm.is_empty() or alarm.t <= 0.0:
		return
	alarm.t -= dt
	alarm.s -= dt
	if alarm.s <= 0.0:
		alarm.s = 1.3
		Ses.cal("alarm", 0.6)
		zombi_yon.ses(px, pz, 30.0)
	alarm.r -= dt
	if alarm.r <= 0.0 and alarm.n < 4:
		alarm.r = 6.5
		alarm.n += 1
		var v: Array = veri.get("vent", [veri.N / 2.0, veri.N / 2.0])
		var q: Dictionary = zombi_yon.yarat(float(v[0]) + (randf() - 0.5) * 1.5, float(v[1]) + (randf() - 0.5) * 1.5, 2.0)
		q["spd"] = 1.7
		q["ch"] = true
		q["kal"] = 1
		ipucu("Havalandırmadan koşucular geliyor!")
	if alarm.t <= 0.0:
		hud.duyur("Alarm sustu", "", 1.6)


# ---------------- meslek seviyesi (web: JOBX / jLv / jAdd) ----------------
const JOBX := {
	"itf": {"xp": "ağaç kes", "perk": ["Güçlü kollar: vuruşlar %30 daha az yorar", "Hızlı oduncu: ağaçlar 2 kat hızlı kesilir"]},
	"dok": {"xp": "yara sar", "perk": ["Usta sargı: bandaj daha çok iyileştirir", "Mucize eller: ilk yardım çantası canı tam doldurur"]},
	"ins": {"xp": "inşa et, tamir et", "perk": ["Sağlam yapı: barikat ve çit %50 daha dayanıklı", "Pratik usta: tamir malzeme istemez"]},
	"ask": {"xp": "zombi öldür", "perk": ["Cephane avcısı: sandıklardan 2 kat mermi", "Keskin nişancı: +%15 hasar"]},
	"cif": {"xp": "ek, hasat et", "perk": ["Tavuk dostu: tavuklar kolay yakalanır", "Bereket: hasatta +1 sebze"]},
	"isz": {"xp": "sandık ara", "perk": ["Sessiz el: sandık açmak ses çıkarmaz", "Gölge: koşarken çok daha az gürültü"]},
}


func jlv() -> int:
	var x := int(_bayrak.get("jxp", 0))
	return 3 if x >= 60 else (2 if x >= 20 else 1)


func jadd(id: String, n: int) -> void:
	if Oturum.meslek_id() != id or not _bayrak.has("jqDone"):
		return
	var b := jlv()
	_bayrak["jxp"] = int(_bayrak.get("jxp", 0)) + n
	var a := jlv()
	if a > b:
		Ses.cal("level", 0.9)
		hud.duyur("Meslek seviyesi %d" % a, JOBX[id].perk[a - 2], 4.2)


## Nokta ya da yakın çevresi su mu (deniz, nehir, gölet)
func _su_yani(x: float, z: float) -> bool:
	var p: Dictionary = veri.pond
	if p and not p.is_empty() and Vector2((x - float(p.x)) / (float(p.rx) + 3.0), (z - float(p.z)) / (float(p.rz) + 3.0)).length() < 1.0:
		return true
	for d in [0.0, 1.5, 3.0]:
		for i in 8:
			var a := float(i) / 8.0 * TAU
			var xx: float = x + cos(a) * d
			var zz: float = z + sin(a) * d
			if denizde(xx, zz) or (nehir_yon != null and nehir_yon.var_mi and nehir_yon.su_icinde(xx, zz)):
				return true
	return false


## Bu noktadan çıkış var mı (kaya/ağaç arasında kapalı cep değil)
func _acik_alan(x: float, z: float) -> bool:
	var s := Vector2i(floori(x * 2.0), floori(z * 2.0))
	var gor := {s: true}
	var sira: Array = [s]
	var i := 0
	while i < sira.size() and sira.size() < 700:
		var c: Vector2i = sira[i]
		i += 1
		for k in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q: Vector2i = c + k
			if not gor.has(q) and bos_mu((q.x + 0.5) / 2.0, (q.y + 0.5) / 2.0, 0.22):
				gor[q] = true
				sira.append(q)
	return sira.size() >= 700


var cali_yer: Array = []


func _calida(x: float, z: float) -> bool:
	for c in cali_yer:
		if absf(float(c[0]) - x) < 1.1 and absf(float(c[1]) - z) < 1.1:
			return true
	return false


## Yeni oyunda / haritaya ilk girişte: kayanın içinde ya da zombinin dibinde başlama
func _baslangic_duzelt() -> void:
	if bolge == "inis" or Oturum.kapali(bolge):
		return
	if not (bos_mu(px, pz, 0.45) and not _calida(px, pz) and _acik_alan(px, pz)):
		for i in range(1, 25):
			var bul := false
			for a in 16:
				var xx := px + cos(a * TAU / 16.0) * i * 0.75
				var zz := pz + sin(a * TAU / 16.0) * i * 0.75
				if bos_mu(xx, zz, 0.45) and not denizde(xx, zz) and not _calida(xx, zz) and _acik_alan(xx, zz):
					px = xx
					pz = zz
					cam_x = xx
					cam_z = zz
					veri.start.x = xx
					veri.start.z = zz
					bul = true
					break
			if bul:
				break
	for q in zombi_yon.liste.duplicate():
		if not q.has("insan") and not q.has("drop") and Vector2(q.x - px, q.z - pz).length() < 7.0:
			q.node.queue_free()
			q.golge.queue_free()
			zombi_yon.liste.erase(q)


## Ana görevin haritadaki yeri (yoksa INF)
func ana_hedef() -> Vector2:
	if nobet_yon != null:
		return Vector2.INF
	if final_yon != null and final_yon.aktif():
		var fg: Dictionary = final_yon.gorev()
		return Vector2(fg.p[0], fg.p[1]) if fg.has("p") else Vector2.INF
	if bolge != "sessiz_vadi":
		var yg := ana_gorev()
		if yg.has("p"):
			return Vector2(yg.p[0], yg.p[1])
		return arac_yon.hedef() if arac_yon != null and arac_yon.var_mi and str(yg.get("t", "")).ends_with("bölgesine git") else Vector2.INF
	if int(_bayrak.get("murF", 0)) == 0:
		return Vector2.INF
	if kacir_yon != null and not kacir_yon.gorev().is_empty():
		return kacir_yon.hedef()
	var npc := func(id: String) -> Vector2:
		for n in npc_yon.liste:
			if n.id == id:
				return Vector2(n.x, n.z)
		return Vector2.INF
	var ef := int(_bayrak.get("elf", 0))
	if ef == 1:
		return npc.call("hatice") if int(_bayrak.get("elfH", 0)) == 0 else SUSLER.UCAK + Vector2(0.75, 2.25)
	if ef == 2 or int(_bayrak.get("cmp", 0)) == 0:
		return npc.call("hatice")
	if int(_bayrak.get("cem", 0)) == 0:
		return npc.call("cemal") if not _bayrak.has("evG") or insa_yon.say("home") > 0 else Vector2.INF
	if not ders_yon.gorev().is_empty() and (int(_bayrak.get("sil", 0)) > 0 or (int(_bayrak.get("kg", 0)) == 0 and not _bayrak.has("brg"))):
		match int(_bayrak.get("sil", 0)):
			0: return npc.call("ali")
			1: return Vector2.INF
			2: return Vector2(59.0, 123.0)
			3: return npc.call("murat")
			4: return Vector2(66.0, 133.0)
	if kg_yon.acik():
		return kg_yon.hedef()
	if not _bayrak.has("brg") and nehir_yon.yapiliyor():
		return kg_yon.nobet_hedef()
	if not _bayrak.has("brg"):
		return npc.call("u3") if not _bayrak.has("brgInfo") else Vector2(39.0, 101.0)
	if _bayrak.has("atlas") and not _bayrak.has("rec1"):
		return Vector2(40.5, 11.0)
	if _bayrak.has("rec1") and arac_yon != null and not arac_yon.gorev().is_empty():
		return arac_yon.hedef()
	return Vector2.INF


func _serbest_yer() -> void:
	var r := 0.5
	while r < 24.0:   # yamaçlı kenarlarda en yakın düzlük uzak olabilir
		for a in 16:
			var xx := px + cos(a * 0.39) * r
			var zz := pz + sin(a * 0.39) * r
			if bos_mu(xx, zz, 0.3) and (r < 3.0 or _acik_alan(xx, zz)):
				px = xx
				pz = zz
				cam_x = xx
				cam_z = zz
				return
		r += 0.5


var _gecis := false


## Bölge kenarına varınca komşu bölgeye geç (web: enterRegion)
func _kenar() -> void:
	var n := float(veri.N)
	var k := int(veri.key)
	var nk := -1
	var yan := ""
	var ps := 0.0
	if px < 0.55 and k % 4 > 0:
		nk = k - 1
		yan = "e"
		ps = pz
	elif px > n - 0.55 and k % 4 < 3:
		nk = k + 1
		yan = "w"
		ps = pz
	elif pz < 0.55 and (k >> 2) > 0:
		nk = k - 4
		yan = "s"
		ps = px
	elif pz > n - 0.55 and (k >> 2) < 3:
		nk = k + 4
		yan = "n"
		ps = px
	if nk < 0:
		return
	if not Oturum.BOLGELER.has(nk):
		px = clampf(px, 0.9, n - 0.9)
		pz = clampf(pz, 0.9, n - 0.9)
		ipucu("Bu yol henüz açık değil.")
		return
	var kapali := ""
	var gk: Dictionary = gorev
	if k == 6 and nk == 7 and not _bayrak.has("rec1"):
		kapali = "Doğu yolu şimdilik kapalı. Önce kasabadaki belediye telsiz odasını bul."
	elif k == 7 and nk == 3 and int(gk.get("korkuteli:u2.4", 0)) < 2:
		kapali = "Kuzey yolu şimdilik kapalı. Önce Hasan Usta’yla trafoyu çalıştır, kaydı dinle."
	elif k == 3 and nk == 2 and int(gk.get("panematikos:u1.5", 0)) < 2:
		kapali = "Batı yolu şimdilik kapalı. Önce Dr. Nevin’in arşivdeki kaydını dinle."
	if kapali != "" and not Oturum.hizli:
		px = clampf(px, 1.2, n - 1.2)
		pz = clampf(pz, 1.2, n - 1.2)
		ipucu(kapali)
		return
	_gecis = true
	var ad: String = Oturum.BOLGELER[nk][0]
	var nn: float = float(Oturum.BOLGELER[nk][1])
	px = clampf(px, 0.9, n - 0.9)
	pz = clampf(pz, 0.9, n - 0.9)
	kaydet()
	await Oturum.perde_ac(Oturum.bolge_baslik(ad))
	if not await Oturum.bolge_hazirla(ad):
		Oturum.perde_kapat()
		ipucu("Bölge indirilemedi, internetini kontrol et.")
		await get_tree().create_timer(2.0).timeout
		_gecis = false
		return
	var m := 2.8
	var p := clampf(ps, 3.0, nn - 3.0)
	var nx := m if yan == "w" else (nn - m if yan == "e" else p)
	var nz := m if yan == "n" else (nn - m if yan == "s" else p)
	_bolge_yukle(ad, nx, nz, 1.0 if yan == "w" else (-1.0 if yan == "e" else 0.0), 1.0 if yan == "n" else (-1.0 if yan == "s" else 0.0))


## Bölgeye (paket gerekirse indirerek) geç. ic=true: bölgenin başlangıç noktasına
func _bolgeye_git(ad: String, nx: float, nz: float, nfx: float, nfz: float, ic: bool) -> void:
	if _gecis:
		return
	_gecis = true
	kaydet()
	await Oturum.perde_ac(Oturum.bolge_baslik(ad))
	if not await Oturum.bolge_hazirla(ad):
		Oturum.perde_kapat()
		ipucu("İnternet koptu. Birazdan yeniden denenecek.")
		await get_tree().create_timer(5.0).timeout
		_gecis = false
		return
	if ic:
		var j = JSON.parse_string(FileAccess.get_file_as_string("res://veri/" + ad + ".json"))
		nx = float(j.start.x)
		nz = float(j.start.z)
	_bolge_yukle(ad, nx, nz, nfx, nfz)


func _bolge_yukle(ad: String, nx: float, nz: float, nfx: float, nfz: float) -> void:
	var d := Oturum.kayit_oku()
	d["bolge"] = ad
	d["px"] = nx
	d["pz"] = nz
	d["fx"] = nfx
	d["fz"] = nfz
	Oturum.kayit_yaz(d)
	Oturum.devam = true
	Oturum.giris = false
	Oturum.bolge_ad = ad
	await Oturum.perde_ac(Oturum.bolge_baslik(ad))
	get_tree().reload_current_scene()


## Tekneyle ada <-> Sessiz Vadi (web: n.kind === "boat")
const PISEN := {"alabalik": "pBalik", "sazan": "pBalik", "yayin": "pBalik", "pirinc": "pPilav", "makarna": "pMakarna", "yumurta": "pYumurta", "etCig": "etPis"}
const BALIKLAR := ["balik", "hamsi", "istavrit", "cipura", "palamut", "lufer", "alabalik", "sazan", "yayin"]


func _ham_say() -> int:
	var n := 0
	for k in BALIKLAR:
		n += int(envanter.get(k, 0))
	n += int(envanter.get("yumurta", 0)) + int(envanter.get("etCig", 0))
	if int(envanter.get("su", 0)) > 0:
		n += int(envanter.get("pirinc", 0)) + int(envanter.get("makarna", 0))
	return n


func _pisirme_yeri() -> Variant:
	for a in atesler():
		if Vector2(a[0] - px, a[1] - pz).length() < 1.9:
			return [float(a[0]), float(a[1])]
	return null


func _al(k: String) -> void:
	envanter[k] = int(envanter.get(k, 0)) - 1
	if int(envanter[k]) <= 0:
		envanter.erase(k)


func _gol_su() -> void:
	if int(envanter.get("bosKonserve", 0)) > 0:
		_al("bosKonserve")
		ver("kirliSu", 1)
		tut_say("filled")
		Ses.cal("drink", 0.7)
		ipucu("Kirli su doldu. Ateşte kaynat.")
		return
	if su > 96.0:
		ipucu("Susamadın.")
		return
	su = minf(100.0, su + 14.0)
	kirli_t = minf(150.0, kirli_t + 35.0)
	Ses.cal("drink", 0.7)
	if not _bayrak.has("kirliipucu"):
		_bayrak["kirliipucu"] = 1
		ipucu("Kirli su: karnın bulandı.")


## Pişecek ilk çiğ malzeme ("" yoksa)
func _ham_sec() -> String:
	for k in BALIKLAR + ["etCig", "yumurta"]:
		if int(envanter.get(k, 0)) > 0:
			return k
	if int(envanter.get("su", 0)) > 0:
		for k in ["pirinc", "makarna"]:
			if int(envanter.get(k, 0)) > 0:
				return k
	return ""


func pisen_ad(ham: String) -> String:
	return PISEN.get(ham, "pBalik" if ham == "balik" else "p" + ham.substr(0, 1).to_upper() + ham.substr(1))


func pisir_basla() -> bool:
	var ham := _ham_sec()
	var a = _pisirme_yeri()
	if ham == "" or a == null:
		return false
	el_is.basla("pisir", ham, 3.0 if ham in ["pirinc", "makarna"] else 2.4, "%s pişiyor" % esya_isim(ham), a, func() -> void: _pisir(ham))
	return true


func kaynat_basla() -> bool:
	var a = _pisirme_yeri()
	if int(envanter.get("kirliSu", 0)) <= 0 or a == null:
		return false
	el_is.basla("kaynat", "kirliSu", 2.8, "Su kaynıyor", a, _kaynat)
	return true


func _kaynat() -> void:
	if int(envanter.get("kirliSu", 0)) <= 0:
		return
	_al("kirliSu")
	ver("su", 1)
	tut_say("boiled")
	xp_ekle(3)
	ipucu("Su kaynadı, artık içilebilir.")


func _pisir(ham: String) -> void:
	if int(envanter.get(ham, 0)) <= 0:
		return
	if ham in ["pirinc", "makarna"]:
		if int(envanter.get("su", 0)) <= 0:
			return
		_al("su")
	_al(ham)
	var pk := pisen_ad(ham)
	ver(pk, 1)
	if hava_yon.sk_lv("yemek") >= 2 and randf() < 0.4:
		ver(pk, 1)
	hava_yon.sk_kullan("yemek")
	tut_say("cooked")
	dg_ekle("cook", 1)
	xp_ekle(3)
	ipucu("%s hazır." % str(ESYALAR.get(pk, [pk])[0]))


## Tarkan'la adaya: batış sahnesi + su altı bölümü. ÇIK denirse kalınan yerden sürer.
func adaya_gec() -> void:
	if _gecis:
		return
	_gecis = true
	kaydet()
	await Oturum.perde_ac("Burgaz Adası")
	if not await Oturum.bolge_hazirla("sualti"):
		Oturum.perde_kapat()
		ipucu("Bölüm indirilemedi, internetini kontrol et.")
		_gecis = false
		return
	get_tree().paused = true
	if not _bayrak.has("su"):
		var tk = load("res://kodlar/tekne.gd").new()
		tk.kur(self)
		Oturum.perde_kapat()
		await tk.bitti
		tk.queue_free()
		_bayrak["su"] = {}
		kaydet()
	var su_b = load("res://kodlar/sualti.gd").new()
	su_b.kur(self, _bayrak.su)
	Oturum.perde_kapat()
	await su_b.bitti
	su_b.queue_free()
	get_tree().paused = false
	_gecis = false
	if _bayrak.has("su_bitti"):
		sabah_ol()
		xp_ekle(600)
		_bolgeye_git("burgaz", 160.9, 86.4, 1.0, 0.0, false)
	else:
		ipucu("Tarkan Kaptan kapıda bekliyor. Hazır olunca kaldığın yerden dal.")


func _tekne_kullan(b: Dictionary) -> void:
	if _gecis:
		return
	if bolge == "burgaz":
		get_tree().paused = true
		preload("res://kodlar/tarkan.gd").konus(self, npc_yon.dlg, func() -> void: get_tree().paused = false)
		return
	if lvl < 15 and not Oturum.hizli:
		ipucu("Tekneyi kullanmak için 15. seviye olmalısın.")
		return
	if not b.dock and not _bayrak.has("tekne"):
		var need := {"odun": 8, "kumas": 4, "civi": 10}
		var eksik: Array = []
		for k in need:
			if int(envanter.get(k, 0)) < int(need[k]):
				eksik.append("%d %s" % [int(need[k]) - int(envanter.get(k, 0)), esya_isim(str(k))])
		if not eksik.is_empty():
			ipucu("Tamir: 8 odun, 4 kumaş, 10 çivi. Eksik: " + ", ".join(eksik))
			return
		for k in need:
			envanter[k] = int(envanter[k]) - int(need[k])
			if envanter[k] <= 0:
				envanter.erase(k)
		_bayrak["tekne"] = 1
		xp_ekle(40)
		ipucu("Tekne tamir edildi. Artık adaya geçebilirsin.")
		return
	var hedef := "burgaz" if bolge == "sessiz_vadi" else "sessiz_vadi"
	_gecis = true
	kaydet()
	await Oturum.perde_ac(Oturum.bolge_baslik(hedef))
	if not await Oturum.bolge_hazirla(hedef):
		Oturum.perde_kapat()
		ipucu("Bölge indirilemedi, internetini kontrol et.")
		await get_tree().create_timer(2.0).timeout
		_gecis = false
		return
	var bx := 160.9
	var bz := 86.0
	if hedef == "sessiz_vadi":
		var vj = JSON.parse_string(FileAccess.get_file_as_string("res://veri/sessiz_vadi.json"))
		for q in vj.boats:
			if q.start:
				bx = float(q.x)
				bz = float(q.z)
	_bolge_yukle(hedef, bx, bz, -1.0, 0.0)


func _vur_ikon() -> void:
	if vur_ic == null:
		return
	var t: Dictionary = alet()
	var imza := "%s|%d" % [t.id, ceili(float(t.dur))]
	if imza == _vur_son:
		return
	_vur_son = imza
	var ik: Texture2D = ESYAVERI.ikon(str(t.id))
	vur_ic.texture = ik if ik != null and t.id != "el" else _doku("el")
	var ib := 21.0 if t.id == "el" else 25.0   # silahta altta mermi yazısına yer kalsın
	var iy := -7.0 if ALETLER[t.id].has("rng") or ALETLER[t.id].has("gun") else 0.0
	vur_ic.offset_left = -ib
	vur_ic.offset_right = ib
	vur_ic.offset_top = -ib + iy
	vur_ic.offset_bottom = ib + iy
	vur_ad.text = "" if t.id == "el" else str(ESYAVERI.ALET[t.id].n)
	vur_dur.queue_redraw()


## Düşük grafik: 3B çözünürlük düşer, uzak süsler gizlenir. Kare hızı uzun süre düşükse kendiliğinden açılır.
var _dg := -1
var isik_t := 0.0
var _fen_a := 0.0
var _fps_t := 0.0
var _fps_dus := 0.0


## 3B görüntü telefonun tam çözünürlüğünde çizilmez (yazı ve düğmeler çizilir). Kare hızı düşerse
## çözünürlük kendiliğinden biraz iner, rahatlayınca geri çıkar.
const PIKSEL := 1150000.0
const PIKSEL_PC := 2100000.0   # bilgisayarda sütun dar: iki kat çözünürlükte çizilip küçültülür, kenarlar yumuşar
var _pc := false
var _fare := -1
var _cz := 1.0          # 1 = tavan, 0.4'e kadar iner
var _cz_t := 0.0
var _cz_l: Array[float] = []
var _hz := 0.0          # ekranın yenileme hızı
var _cz_sure := 7.5     # yeniden yükseltmeden önce beklenen rahat süre
var _cz_once := 0.0     # son düşürmeden önceki kare hızı
var _cz_kilit := 0.0
var _cz_iyi := 0.0


var _ortu: CanvasLayer
var _ortu_n := 0


func _olcek_uygula() -> void:
	var w := Vector2(get_window().size)
	if get_window().content_scale_aspect == Window.CONTENT_SCALE_ASPECT_KEEP:   # bilgisayarda yalnız ortadaki sütun çizilir
		var cs := Vector2(get_window().content_scale_size)
		w = cs * minf(w.x / cs.x, w.y / cs.y)
		if _fare < 0:   # tablet de geniş ekranlı: yalnız fareyle oynanan cihaz bilgisayar sayılır
			_fare = 1 if not OS.has_feature("web") or bool(JavaScriptBridge.eval("matchMedia('(pointer: fine)').matches", true)) else 0
		_pc = _fare == 1 and not OS.has_feature("mobile")
	else:
		_pc = false
	var hedef: float = (PIKSEL_PC if _pc else PIKSEL) * _cz * (0.45 if _dg == 1 else 1.0) * (0.4 if _yazilim == 1 else 1.0)
	var y := clampf(sqrt(hedef / maxf(1.0, w.x * w.y)), 0.3, 2.0 if _pc else 1.0)
	if absf(y - get_viewport().scaling_3d_scale) < 0.001:
		return
	# çözünürlük değişince bir kare simsiyah çiziliyordu: o an son görüntü üstte tutulur
	if _fps_t >= 8.0 and DisplayServer.get_name() != "headless":
		var im := get_viewport().get_texture().get_image()
		if im != null and not im.is_empty():
			var cl := CanvasLayer.new()
			cl.layer = 126
			var tr := TextureRect.new()
			tr.texture = ImageTexture.create_from_image(im)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.set_anchors_preset(Control.PRESET_FULL_RECT)
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cl.add_child(tr)
			add_child(cl)
			_ortu = cl
			_ortu_n = 3
	get_viewport().scaling_3d_scale = y
	if cila_yon != null and cila_yon.is_inside_tree():
		cila_yon.yumusat()


var _yazilim := -1      # 1: tarayıcı ekran kartını kullanmıyor (her şeyi işlemci çiziyor)


func _ekran_karti() -> void:
	_yazilim = 0
	if not OS.has_feature("web"):
		return
	var ad := str(JavaScriptBridge.eval("(function(){try{var c=document.createElement('canvas').getContext('webgl2');var e=c.getExtension('WEBGL_debug_renderer_info');return String(c.getParameter(e?e.UNMASKED_RENDERER_WEBGL:c.RENDERER))}catch(x){return ''}})()", true)).to_lower()
	for k in ["swiftshader", "llvmpipe", "software", "basic render", "softpipe"]:
		if ad.contains(k):
			_yazilim = 1
	# ekranın gerçek yenileme hızı (oyunun kare hızından bağımsız)
	JavaScriptBridge.eval("window.mzHz=0;(function(){var L=[],s=0;function f(t){if(s)L.push(t-s);s=t;if(L.length<240)requestAnimationFrame(f);else{L.sort(function(a,b){return a-b});window.mzHz=1000/L[48];}}requestAnimationFrame(f);})()", true)
	if _yazilim == 0 and Oturum.ayar.get("dg_oto", false) and not Oturum.ayar.has("dg_v2"):   # eskiden kısa bir takılma bile kalıcı düşük grafiğe geçiriyordu
		Oturum.ayar["dg"] = false
		Oturum.ayar["dg_oto"] = false
	Oturum.ayar["dg_v2"] = true
	if _yazilim == 1:
		_cz = 0.42
		if not Oturum.ayar.get("dg_oto", false):
			Oturum.ayar["dg"] = true
			Oturum.ayar["dg_oto"] = true
			Oturum.kaydet()
		get_tree().create_timer(14.0, false).timeout.connect(func() -> void:
			hud.duyur("Tarayıcın ekran kartını kullanmıyor", "Oyun bu yüzden ağır. Tarayıcı Ayarları > Sistem > “Donanım hızlandırma”yı aç, tarayıcıyı yeniden başlat.", 9.0))


func _grafik(dt: float) -> void:
	if _yazilim < 0:
		_ekran_karti()
	var ist := 1 if bool(Oturum.ayar.get("dg", false)) else 0
	if ist != _dg:
		_dg = ist
		_olcek_uygula()
		if not get_window().size_changed.is_connected(_olcek_uygula):
			get_window().size_changed.connect(_olcek_uygula)
	if get_tree().paused or DisplayServer.get_name() == "headless":
		_fps_dus = 0.0
		return
	_fps_t += dt
	if _fps_t < 8.0:   # yüklenme anını sayma
		return
	_cz_kilit = maxf(0.0, _cz_kilit - dt)
	_cz_t += dt
	_cz_l.append(dt)
	if _cz_t >= 2.5:
		_cz_l.sort()   # ortanca: yükleme ya da kayıt anındaki tek tük takılma çözünürlüğü düşürmesin
		var f: float = 1.0 / maxf(0.001, _cz_l[_cz_l.size() / 2])
		var yavas: float = _cz_l[int(_cz_l.size() * 0.92)]
		_cz_l.clear()
		_cz_t = 0.0
		if OS.has_feature("web") and _hz <= 0.0:
			_hz = float(JavaScriptBridge.eval("window.mzHz||0", true))
		if _hz > 100.0 and Engine.max_fps == 0 and yavas > 1.35 / _hz:   # 120-240 Hz ekran yetişmiyorsa düzenli aralıkla çiz (her 2 ya da 3 karede bir)
			Engine.max_fps = roundi(_hz / ceilf(_hz / 85.0)) + 1
		if f < 20.0 and _cz > 0.45 and _cz_kilit <= 0.0 and _cz_once <= 0.0:   # çok ağır: basamak basamak bekleme
			_cz_once = f
			_cz = 0.56
			_olcek_uygula()
		elif _cz_once > 0.0:   # düşürmek işe yaramadıysa (30 kare sınırı, işlemci) geri al ve bekle
			if f < _cz_once * 1.08:
				_cz = minf(1.0, _cz / 0.75)
				_olcek_uygula()
				_cz_kilit = 45.0
			_cz_once = 0.0
		elif f < 42.0 and _cz > 0.42 and _cz_kilit <= 0.0:
			_cz_once = f
			_cz_sure = minf(120.0, _cz_sure * 2.0)
			_cz *= 0.75
			_olcek_uygula()
		_cz_iyi = _cz_iyi + 2.5 if f > minf(56.0, (Engine.max_fps if Engine.max_fps > 0 else 60) * 0.9) else 0.0
		if _cz_iyi >= _cz_sure and _cz < 1.0:
			_cz_iyi = 0.0
			_cz = minf(1.0, _cz / 0.75)
			_olcek_uygula()
	if ist == 1:
		_fps_dus = 0.0
		return
	_fps_dus = _fps_dus + dt if Engine.get_frames_per_second() < 22.0 else maxf(0.0, _fps_dus - dt * 2.0)
	if _fps_dus > 14.0 and not Oturum.ayar.get("dg_oto", false):
		Oturum.ayar["dg"] = true
		Oturum.ayar["dg_oto"] = true
		Oturum.kaydet()
		ipucu("Oyun ağır çalışıyordu, düşük grafiğe geçildi. Ayarlardan kapatabilirsin.")


func _process(delta: float) -> void:
	_vur_ikon()
	if _ortu_n > 0:
		_ortu_n -= 1
		if _ortu_n == 0 and is_instance_valid(_ortu):
			_ortu.queue_free()
	_grafik(delta)
	var dt := minf(delta, 0.05)
	alarm_kare(dt)
	_olum_kare()
	if int(envanter.get("dnot", 0)) > 0 and not _bayrak.has("dnotV") and not get_tree().paused and npc_yon != null and not olu:
		_bayrak["dnotV"] = 1
		get_tree().paused = true
		npc_yon.dlg.dizi([["ATLAS’IN NOTU", "“Burada bekleyemedim, kardeşim. Telsizi açık tut.”"], ["ATLAS’IN NOTU", "“Geceleri birkaç mahkûmu tekneye bindirip adaya götürüyorlar. Dönen yok. Peşlerinden gidiyorum.”"], ["ATLAS’IN NOTU", "“Çantamı sana bıraktım, işine yarar. Uyuyanı uyandırma. — Atlas”"]], func() -> void:
			get_tree().paused = false
			xp_ekle(40)
			hud.duyur("Atlas yaşıyor!", "İzi adaya gidiyor. Kemal’e haber ver.", 4.0)
			dg_goster())
	if int(envanter.get("atlasKayit", 0)) > 0 and not get_tree().paused and zombi_yon != null and not olu:
		envanter.erase("atlasKayit")
		rec_cal(1)
	# Bölgeler arası yürüyerek geçiş yok: geçiş ileride araçla yapılacak (_kenar çağrılmıyor)
	if giris != null and giris.aktif:
		giris.kare(dt)
		oyuncu.position = Vector3(px, py, pz)
		oyuncu.yaw = atan2(fx, fz)
		oyuncu.walk = walk
		oyuncu.move = 0.0
		oyuncu.crouch = 0
		oyuncu.swim = false
		oyuncu.poz()
		golge.position = Vector3(px, 0, pz)
		golge.visible = py < 0.3
		cam_x = px
		cam_z = pz
		_gorunurluk()
		_kare_son(dt, Time.get_ticks_msec() / 1000.0)
		return
	if olu:
		oyuncu.move = 0.0
		oyuncu.poz()
		_kare_son(dt, Time.get_ticks_msec() / 1000.0)
		zombi_yon.kare(dt, 0.0)
		return
	if joy_on and get_tree().paused:
		joy_on = false
		joy_id = -1
		joy_dx = 0
		joy_dy = 0
		_joy_eve()
	_joy_denetle(dt)
	var mx := joy_dx
	var mz := joy_dy
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		mx -= 1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		mx += 1
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		mz -= 1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		mz += 1
	if heli_sahne != null and heli_sahne.kilitli():
		mx = 0.0
		mz = 0.0
	if kilit or (suru_yon != null and suru_yon.kilit):
		mx = 0.0
		mz = 0.0
	if uretim_yon.aktif():
		var uy: Vector2 = uretim_yon.yuru(mx, mz)
		mx = uy.x
		mz = uy.y
	elif el_is.aktif():
		var ey: Vector2 = el_is.yuru(mx, mz)
		mx = ey.x
		mz = ey.y
	elif insa_yon.is_yon.aktif():
		var iy: Vector2 = insa_yon.is_yon.yuru(mx, mz)
		mx = iy.x
		mz = iy.y
	var m := Vector2(mx, mz).length()
	mv = 0.0
	var yuzuyor := denizde(px, pz)
	if m > 0.12:
		if m > 1:
			mx /= m
			mz /= m
			m = 1
		if kosuyor and enerji <= 0:
			_kos(false)
			yorgun = true
		var hiz := HIZ_YUZ if yuzuyor else (HIZ_KOS if kosuyor else (HIZ_EGIL if egiliyor else HIZ_YURU))
		if Oturum.gercekci() and not yuzuyor:   # yük ve yara yavaşlatır
			hiz *= 1.0 - 0.14 * clampf((canta_dolu_goz() / float(maxi(1, canta_boyu())) - 0.6) / 0.4, 0.0, 1.0)
			if can < can_max() * 0.25:
				hiz *= 0.86
		if tesis_yon != null:
			hiz *= tesis_yon.hiz_carpani()
		if nobet_yon != null:
			hiz *= nobet_yon.hiz
		if Oturum.hizli:
			hiz *= 2.0
		var sp := hiz * m * dt
		fx = mx / m
		fz = mz / m
		if hareket(fx * sp, fz * sp):
			walk += dt * (13.0 if kosuyor else (6.0 if egiliyor else 9.0)) * m
			mv = m
		elif not ic and not bos_mu(px, pz, DAR - 0.01):   # bir şeyin içinde kalmış: en yakın boşluğa çıkar
			_serbest_yer()
		if kosuyor:
			_toz_t -= dt
			if _toz_t <= 0.0 and not yuzuyor and not ic:
				_toz_t = 0.22
				EFEKT.toz(self, px - fx * 0.3, pz - fz * 0.3)
			var kd := 0.93 if Oturum.meslek_id() == "dok" else (1.15 if Oturum.meslek_id() == "itf" else 1.0)
			var kf := 0.85 if Oturum.meslek_id() == "cif" else 1.0
			enerji = maxf(0, enerji - dt * 9 * kd)
			aclik -= dt * 0.03 * kf
			su -= dt * 0.04 * kf
	_statlar(dt, m > 0.12)
	hava_yon.kare(dt)
	nehir_yon.kare(dt)
	if oyuncu:
		oyuncu.giyim_ayarla({"kask": hava_yon.glv("kask"), "eldiven": hava_yon.glv("eldiven"), "pantolon": hava_yon.glv("pantolon"), "bot": hava_yon.glv("bot"), "govde": hava_yon.glv("govde"), "canta": hava_yon.glv("canta")})
	balik_yon.kare(dt)
	gurultu_t = maxf(0.0, gurultu_t - dt)
	_kayit_t += dt
	if _kayit_t > 20.0:
		kaydet()
	hasar_t = maxf(0.0, hasar_t - dt)
	_gizli_t -= dt
	if _gizli_t <= 0.0:
		_gizli_t = 0.2
		var g0 := gizli
		gizli = egiliyor and not ic and _calida(px, pz)
		if gizli and not g0:
			hud.yukselen(px, pz, "Gizlendin", Color("#9ad07a"), 1.9)
			Ses.cal("cali", 0.9)
	basinc = minf(100.0, basinc + dt * 6.0)
	zombi_yon.kare(dt, 0.0)
	npc_yon.kare(dt)
	kamp_yon.kare(dt)
	ders_yon.kare(dt)
	kg_yon.kare(dt)
	uretim_yon.kare(dt)
	el_is.kare(dt)
	vahsi_yon.kare(dt)
	if nobet_yon != null:
		nobet_yon.kare(dt)
	elif bolge != "ogretici":
		kopek_yon.kare(dt)
		if not kacir_yon.aktif():
			baskin_yon.kare(dt)
		kacir_yon.kare(dt)
		pusu_yon.kare(dt)
		inis_yon.kare(dt)
		cit_yon.kare(dt)
	if nobet_yon == null:
		kacis_yon.kare(dt)
		gun_yon.kare(dt)
		if not kacir_yon.aktif():
			kis_yon.kare(dt)
			olay_yon.kare(dt)
		ug_yon.kare(dt)
		us_yon.kare(dt)
	boss_yon.kare(dt)
	sav_yon.kare(dt)
	canli_yon.kare(dt)
	bina_yon.kare(dt)
	_mizrak_kare(dt)
	insa_yon.kare(dt)
	kacis = lerpf(kacis, 0.0 if mv <= 0.01 else (1.0 if kosuyor else 0.6), minf(1.0, dt * 5.0))
	Ses.kare({"dt": dt, "tod": tod, "zd": zombi_yon.en_yakin_mesafe(), "mv": mv, "kos": kosuyor, "egil": egiliyor, "sea": 1.0 if yuzuyor else 0.0, "ic": false, "rv": nehir_yon.ses_v() if nehir_yon != null and not ic else 0.0,
		"bolge": bolge, "yagmur": hava_yon.yagmur, "can": can / can_max(), "dalga": not npc_yon.dalga.is_empty(), "muzik": _bolum_muzigi(), "ates": _ates_uzak(dt), "zemin": _zemin_sesi(yuzuyor)})
	if Oturum.bot_izle and can < 5.0 and not olu:
		can = 5.0
		var izl := get_tree().root.get_node_or_null("Izle")
		if izl != null and _izl5 <= 0.0:
			izl.can5 += 1
		_izl5 = 20.0
	_izl5 -= dt
	if can <= 0.0 and not olu:
		_ol()
	if vur_basili or Input.is_physical_key_pressed(KEY_SPACE):
		if bekleme <= 0:
			vur()
	elif bekleme <= 0.0 and Oturum.ayar.get("auto", true) and _oto_hedef():
		vur()
	_hedefe_don()
	_hedef_halka()
	_vurus_pozu()
	var hedef_y := -0.62 if yuzuyor else 0.0
	if not yuzuyor and nehir_yon != null and nehir_yon.var_mi and nehir_yon._guverte(px, pz, nehir_yon.asama()):
		hedef_y = 0.29
	py += (hedef_y - py) * minf(1.0, dt * 7)
	# karakter
	oyuncu.position = Vector3(px, py + (heli_sahne.oyuncu_y() if heli_sahne != null else 0.0), pz)
	oyuncu.yaw = atan2(fx, fz)
	oyuncu.walk = walk
	oyuncu.flash_ayarla(0.6 if hasar_t > 0.0 else 0.0)
	oyuncu.move = mv
	oyuncu.kos = move_toward(oyuncu.kos, 1.0 if kosuyor and mv > 0.2 else 0.0, dt * 5.0)
	oyuncu.crouch = 2 if egiliyor or el_is.comel() else 0
	oyuncu.swim = yuzuyor
	oyuncu.tirman = heli_sahne.tirman() if heli_sahne != null else 0.0
	oyuncu.poz()
	if _savur == null:
		_savur = preload("res://kodlar/savur.gd").new()
		_savur.k = oyuncu
		add_child(_savur)
	_savur.kare(dt)
	golge.position = Vector3(px, 0, pz)
	var yolda: bool = arac_yon != null and arac_yon.gider_mi   # kamyonetin içinde
	golge.visible = (heli_sahne == null or not heli_sahne.kilitli()) and not yolda
	_gorunurluk()
	# vurulan ağaç/kaya sallanır
	var tt := Time.get_ticks_msec() / 1000.0
	_dug_t -= dt
	for n in (dugumler if _dug_t > 0.0 else []):
		if n.hit > 0:
			n.hit -= dt
			n.mi.transform = n.t * Transform3D(Basis(Vector3.BACK, sin(tt * 60) * 0.06 if n.hit > 0 else 0.0), Vector3.ZERO)
	# arayüz
	_ary_n -= 1
	if _ary_n <= 0:      # yakındakileri aramak pahalı: üç karede bir
		_ary_n = 3
		_arayuz_kare(yolda, tt)
	elif halka.visible:
		halka.transform.basis = Basis(Vector3.UP, tt).scaled(Vector3(0.6, 1, 0.6))
	hud.isimler(_isim_l)
	_kare_son(dt, tt)
	if _ekran_karesi > 0:
		_ekran_karesi -= 1
		if _ekran_karesi == 0:
			_ekran_kaydet()


var _ary_n := 0
var _dug_t := 0.0      # vurulan ağaç sallanırken
var _isim_l: Array = []


func _arayuz_kare(yolda: bool, tt: float) -> void:
	var yakin = null if yolda else en_yakin_etkilesim()
	halka.visible = yakin != null
	var elb := _el_bilgi(yakin)
	el_yazi.text = elb[0]
	if yakin:
		halka.transform = Transform3D(Basis(Vector3.UP, tt).scaled(Vector3(0.6, 1, 0.6)), Vector3(yakin.x, 0, yakin.z))
		halka_mat.albedo_color.a = 0.31 + sin(tt * 5) * 0.05
	var adlar: Array = []
	for p in toplananlar:
		if p.alive:
			var d := Vector2(p.x - px, p.z - pz).length()
			if d < 3.2:
				adlar.append([d, p])
	adlar.sort_custom(func(a, b): return a[0] < b[0])
	var liste: Array = []
	for q in adlar.slice(0, 4):
		liste.append([(str(ESYAVERI.GEARN[q[1].gslot][int(q[1].glv) - 1]) if q[1].has("gslot") else esya_isim(str(q[1].kind))), Vector3(q[1].x, 0.12, q[1].z)])
	for nn2 in npc_yon.liste:
		if Vector2(nn2.x - px, nn2.z - pz).length() < 7.0:
			liste.append([TANIS.gorunen(self, nn2), Vector3(nn2.x, 2.0, nn2.z)])
	for zq in zombi_yon.liste:
		if zq.has("insan") and Vector2(zq.x - px, zq.z - pz).length() < 9.0:
			liste.append([zq.ad, Vector3(zq.x, 2.0, zq.z)])
	for q3 in ix_liste:
		if Vector2(q3.x - px, q3.z - pz).length() < q3.r + 3.0:
			var lb: String = q3.lab.call() if q3.has("lab") else HAPIS.ix_etiket(self, q3)
			if lb != "":
				liste.append([lb, Vector3(q3.x, 1.6, q3.z)])
	if not ic and not olu and not el_is.aktif() and _ham_say() > 0:
		var ap2 = _pisirme_yeri()
		if ap2 != null:
			liste.append(["PİŞİR", Vector3(ap2[0], 1.0, ap2[1])])
	if not ic and not olu:
		var kd2 = kopek_yon.yakin()
		if kd2 != null:
			liste.append([kopek_yon.etiket(kd2), Vector3(kd2.x, 0.9, kd2.z)])
	if not ic and not olu and not el_is.aktif() and int(envanter.get("kirliSu", 0)) > 0:
		var kp2 = _pisirme_yeri()
		if kp2 != null:
			liste.append(["KAYNAT", Vector3(kp2[0], 1.0, kp2[1] + 0.4)])
	if yolda:
		liste.clear()
	if not ic and not olu and not balik_yon.on and not Oturum.kapali(bolge) and _olta_i() >= 0 and (su >= 45.0 or int(ALETLER[alet().id].get("rod", 0)) > 0):
		var sw4: Dictionary = balik_yon.su_yakin()
		if not sw4.is_empty():
			liste.append(["OLTA AT", Vector3(float(sw4.x), 0.5, float(sw4.z))])
	elif not ic and not olu and not balik_yon.on and not Oturum.kapali(bolge) and (int(ALETLER[alet().id].get("rod", 0)) <= 0 or int(envanter.get("bosKonserve", 0)) > 0):
		var sw2: Dictionary = balik_yon.su_yakin()
		if not sw2.is_empty() and str(sw2.get("kind", "")) != "sea":
			liste.append(["KUTUYA DOLDUR" if int(envanter.get("bosKonserve", 0)) > 0 else "KİRLİ SU İÇ", Vector3(float(sw2.x), 0.5, float(sw2.z))])
	if not ic and not olu and bina_yon != null:
		var bn2 = bina_yon.en_yakin()
		if bn2 != null:
			liste.append(["GİR", Vector3(float(bn2.dx), 1.3, float(bn2.dz))])
	for yl2 in yagma_yon.liste:
		if yl2.full and Vector2(yl2.x - px, yl2.z - pz).length() < 4.5:
			liste.append([yl2.name if yl2.name != null else "Kutu", Vector3(yl2.x, 0.9, yl2.z)])
	_ammo_guncelle()
	_isim_l = liste
	var els: String = "hud/el" if yakin == null else ("hud/el_on" if elb[1] == "" else "hud/el_" + elb[1])
	btn_el.texture_normal = _doku(els)
	btn_el.texture_pressed = _doku("hud/el_on" if yakin == null else els)
	el_yazi.visible = yakin != null
	hud.statlar(can, can_max(), enerji, aclik, su)
	hud.seviye(lvl, xp, gereken_xp(lvl))


func _kare_son(dt: float, tt: float) -> void:
	isik_t = tt
	_isiklar(tt)
	# kamera (web: cam takibi ve yükseklik)
	var k := 1.0 - pow(0.002, dt)
	kamera_kay = kamera_kay.lerp(insa_yon.is_yon.kadraj() if insa_yon != null else Vector2.ZERO, 1.0 - exp(-dt * 3.0))
	var kh := Vector2(px, pz) + kamera_kay
	if kam_hedef != Vector2.INF:
		kh = kam_hedef
		k *= 0.35
	if suru_yon != null and suru_yon.kam != Vector2.INF:
		kh = suru_yon.kam
		k *= 0.35
	cam_x = lerpf(cam_x, kh.x, k)
	cam_z = lerpf(cam_z, kh.y, k)
	var kc := kamera_carpan * kamera_yak * (1.0 if ic or Oturum.kapali(bolge) else KAM_YAKIN)   # odalar ekrana tam sığsın
	cam.position = Vector3(cam_x, 12.5 * kc, cam_z + 10.5 * kc)
	cam.look_at(Vector3(cam_x, 0.9 * (1.0 - kamera_yak), cam_z), Vector3.UP)
	if sarsinti > _sars_o + 0.004:   # ekranı sarsan her şey telefonu da titretir
		Oturum.titre(int(10.0 + sarsinti * 420.0), clampf(0.25 + sarsinti * 4.5, 0.25, 1.0))
	_sars_o = sarsinti
	if sarsinti > 0.0:
		cam.position += Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * sarsinti
		sarsinti = maxf(0.0, sarsinti - dt * 0.55)
	RenderingServer.global_shader_parameter_set("mz_player", Vector3(px, 0, pz))
	_isik()
	# alevler
	for a in get_tree().get_nodes_in_group("alev"):
		a.yakin(px, pz)


func _test2() -> void:
	# yakındaki bir eşyayı al, bir ağaca vur (el ile kesemez), sonra baltayla kes
	var p = null
	for q in toplananlar:
		if p == null or Vector2(q.x - px, q.z - pz).length() < Vector2(p.x - px, p.z - pz).length():
			p = q
	px = p.x
	pz = p.z
	etkilesim()
	print("envanter: ", envanter, " xp ", xp)
	var a = null
	for n in dugumler:
		if n.type == "tree" and (a == null or Vector2(n.x - px, n.z - pz).length() < Vector2(a.x - px, a.z - pz).length()):
			a = n
	var bulundu := false
	for r in [0.8, 1.0, 1.2, 1.4]:
		for k in 16:
			var d: Vector2 = Vector2(cos(k * TAU / 16), sin(k * TAU / 16)) * r
			if not bulundu and bos_mu(a.x + d.x, a.z + d.y, YARICAP):
				px = a.x + d.x
				pz = a.z + d.y
				bulundu = true
	bekleme = 0
	print("agaca uzaklik: ", Vector2(a.x - px, a.z - pz).length(), " hp ", a.hp)
	vur()
	print("ipucu: ", hud.ipucu.text, " fx,fz ", fx, ",", fz)
	aletler.append({"id": "tasBalta", "dur": 60})
	alet_i = 1
	for i in 8:
		bekleme = 0
		enerji = 100
		vur()
	print("envanter: ", envanter, " agac canli: ", a.alive, " xp ", xp, " sv ", lvl)


func _bas(dlg: Node) -> bool:
	if dlg.dugmeler.get_child_count() == 0 or not dlg.kutu.visible:
		return false
	var d: Button = dlg.dugmeler.get_child(0)
	d.pressed.emit()
	return true


func _htest(shot: bool) -> void:
	zombi_yon.basladi = true
	zombi_yon.kamp_kur()
	aletler.append({"id": "tabanca", "dur": 0.0})
	alet_i = aletler.size() - 1
	envanter["sarjor"] = 2
	envanter["mermi"] = 40
	Oturum.god = true
	px = 104.0
	pz = 88.0
	cam_x = px
	cam_z = pz
	_gorunurluk(true)
	var t := 0.0
	var cekil := false
	while t < 60.0:
		await get_tree().create_timer(0.25).timeout
		t += 0.25
		# kampa doğru yürü (11 m'ye girince dur)
		var en := Vector2(112 - px, 96 - pz)
		if en.length() > 12.0:
			fx = en.normalized().x
			fz = en.normalized().y
			hareket(fx * 1.2, fz * 1.2)
		bekleme = 0.0
		var hz = zombi_yon.nisan(10.0, 0.0)
		if hz != null:
			vur()
		if shot and t > 6.0 and not cekil:
			cekil = true
			get_viewport().get_texture().get_image().save_png("/tmp/h1.png")
		var kalan: int = zombi_yon.liste.filter(func(u): return u.has("insan")).size()
		if kalan == 0:
			break
	var ai: Array = zombi_yon.liste.filter(func(u): return u.has("insan")).map(func(u): return u.ai)
	for u in zombi_yon.liste:
		if u.has("insan"):
			print("HTEST kalan konum ", u.x, ",", u.z, " d=", Vector2(u.x - px, u.z - pz).length(), " hp=", u.hp, " gun=", u.gun, " pl=", px, ",", pz)
	print("HTEST t=", t, " kalan=", ai, " bayrak=", _bayrak, " hasar_say=", hasar_say, " xp=", xp, " env=", envanter)
	get_tree().quit()


func _ytest(shot: bool) -> void:
	zombi_yon.basladi = true
	var enkaz: Dictionary = yagma_yon.liste.filter(func(l): return l.kind == "wreck")[0]
	px = enkaz.x
	pz = enkaz.z + 0.6
	cam_x = px
	cam_z = pz
	_gorunurluk(true)
	await get_tree().create_timer(0.4).timeout
	print("YTEST yakin=", en_yakin_etkilesim().kind)
	etkilesim()
	await get_tree().create_timer(0.2).timeout
	if shot:
		get_viewport().get_texture().get_image().save_png("/tmp/y1.png")
	yagma_yon.hepsini_al()
	print("YTEST enkaz env=", envanter, " aletler=", aletler.size(), " full=", enkaz.full, " paused=", get_tree().paused)
	var sk: Dictionary = yagma_yon.liste.filter(func(l): return l.name == "Yağmacı Kasası" and l.cont.has("__tool"))[0]
	px = sk.x
	pz = sk.z + 0.5
	etkilesim()
	yagma_yon.hepsini_al()
	print("YTEST alev aletler=", aletler.map(func(a): return a.id), " env=", envanter)
	var kasa: Dictionary = yagma_yon.liste.filter(func(l): return l.kind == "crate" and l.name == "Kasa")[0]
	px = kasa.x
	pz = kasa.z + 0.5
	etkilesim()
	print("YTEST kasa icerik=", kasa.cont)
	yagma_yon.hepsini_al()
	print("YTEST kasa sonra full=", kasa.full, " env=", envanter, " xp=", xp)
	var d: Array = yagma_yon.durum()
	print("YTEST durum=", d.size())
	get_tree().quit()


func _ntest(shot: bool) -> void:
	zombi_yon.basladi = true
	var orhan: Dictionary = npc_yon.liste.filter(func(n): return n.id == "u4")[0]
	var sabri: Dictionary = npc_yon.liste.filter(func(n): return n.id == "u1")[0]
	px = orhan.x + 1.2
	pz = orhan.z + 0.8
	cam_x = px
	cam_z = pz
	_gorunurluk(true)
	await get_tree().create_timer(0.5).timeout
	npc_yon.konus(sabri)   # kilitli
	for i in 6:
		await get_tree().create_timer(0.05).timeout
		_bas(npc_yon.dlg)
	print("NTEST sabri kilitli gorev=", gorev)
	npc_yon.konus(orhan)
	for i in 5:
		await get_tree().create_timer(0.05).timeout
		if shot and i == 3:
			get_viewport().get_texture().get_image().save_png("/tmp/n1.png")
		_bas(npc_yon.dlg)
	print("NTEST orhan kabul gorev=", gorev, " paused=", get_tree().paused)
	await get_tree().create_timer(0.2).timeout
	npc_yon.konus(orhan)
	await get_tree().create_timer(0.1).timeout
	_bas(npc_yon.dlg)
	print("NTEST eksik: ", npc_yon.izleyici.text)
	envanter["pil"] = 3
	envanter["konserve"] = 5
	npc_yon.konus(orhan)
	for i in 3:
		await get_tree().create_timer(0.05).timeout
		_bas(npc_yon.dlg)
	print("NTEST bitti gorev=", gorev, " env=", envanter, " xp=", xp, " paused=", get_tree().paused)
	npc_yon.konus(sabri)   # artık açık
	for i in 5:
		await get_tree().create_timer(0.05).timeout
		_bas(npc_yon.dlg)
	print("NTEST sabri acik gorev=", gorev)
	get_tree().quit()


func _itest() -> void:
	lvl = 8
	for id in ["odun", "tas", "demir", "dal", "kalas", "civi", "kumas", "bosKonserve"]:
		envanter[id] = 40
	envanter["tohum"] = 2
	envanter["su"] = 5
	fx = 0.0
	fz = 1.0
	zombi_yon.liste.clear()
	for k in ["home", "kumes", "bench", "fire", "fence", "tuzak", "barikat", "barikat3", "kapan", "alarm", "garden", "collector", "bed"]:
		insa_yon.basla(k)
		await get_tree().create_timer(0.1).timeout
		print("ITEST ", k, " gecerli=", insa_yon.gecerli)
		insa_yon._dugme("k")
		insa_yon._dugme("i")
		if not insa_yon.insaat.is_empty():
			insa_yon.insaat.t = 999.0
			insa_yon.is_yon._bek = 0.0
			insa_yon.is_yon._bitir()
		px += 4.0
		await get_tree().create_timer(0.1).timer if false else await get_tree().create_timer(0.1).timeout
	print("ITEST dis yapi=", insa_yon.yapilar.size())
	print("ITEST tavuklar=", insa_yon.tavuklar.size())
	if not insa_yon.yapilar.any(func(y): return y.k == "kumes"):
		insa_yon.yerlestir("kumes", px, pz + 3.0, 0.0, 0, false)
	var km: Dictionary = insa_yon.yapilar.filter(func(y): return y.k == "kumes")[0]
	var th: Dictionary = insa_yon.tavuklar[0]
	px = th.x
	pz = th.z
	egiliyor = true
	insa_yon.kullan(insa_yon.en_yakin())
	egiliyor = false
	print("ITEST tavuk cantada=", envanter.get("tavuk", 0), " kalan=", insa_yon.tavuklar.size())
	insa_yon.kullan(km)
	insa_yon.kullan(km)
	print("ITEST kumes hens=", km.kul, " feed=", km.dep.get("feed", 0))
	envanter["sebze"] = 5
	insa_yon.kullan(km)
	insa_yon.gunluk()
	print("ITEST yumurta kumeste=", km.dep.get("eggs", 0), " feed=", km.dep.get("feed", 0))
	insa_yon.kullan(km)
	print("ITEST yumurta cantada=", envanter.get("yumurta", 0))
	for y in insa_yon.yapilar:
		if y.k == "garden":
			envanter["tohum"] = 3
			insa_yon._bostan(y)
			y.dep["sl"][0] = 150.0
			insa_yon._bostan(y)
			print("ITEST bostan sebze=", envanter.get("sebze", 0), " tohum=", envanter.get("tohum", 0))
			envanter["su"] = 10
			envanter["odun"] = 30
			envanter["civi"] = 10
			envanter["kalas"] = 10
			envanter["demir"] = 10
			insa_yon.bostan_yukselt(1, true)
			insa_yon.bostan_yukselt(2, true)
			insa_yon._bostan(y)
			print("ITEST bostan sev=", insa_yon.bostan_sev, " slot=", y.dep["sl"].size(), " ekili=", y.dep["sl"].filter(func(v): return v >= 0.0).size())
	var ev: Dictionary = insa_yon.yapilar.filter(func(y): return y.k == "home")[0]
	px = ev.x
	pz = ev.z + 2.4
	print("ITEST ev yakin=", insa_yon.en_yakin() != null and insa_yon.en_yakin().k == "home")
	envanter["tas"] = 60
	envanter["demir"] = 20
	envanter["odun"] = 60
	insa_yon.yukselt(1, true)
	insa_yon.yukselt(2, true)
	print("ITEST ev sev=", insa_yon.ev_seviye(), " oda=", insa_yon.ODA_B, " canmax=", can_max())
	pz = ev.z + 3.0
	insa_yon.kullan(ev)
	await get_tree().create_timer(0.2).timeout
	print("ITEST ic=", ic, " konum=", snappedf(px, 0.1), ",", snappedf(pz, 0.1))
	for k in ["bed", "chest", "bench"]:
		fx = 1.0 if k != "bed" else 0.0
		fz = 0.0 if k != "bed" else -1.0
		insa_yon.basla(k)
		await get_tree().create_timer(0.1).timeout
		print("ITEST ic ", k, " gecerli=", insa_yon.gecerli)
		insa_yon._dugme("k")
		insa_yon._dugme("i")
		px = insa_yon.ODA_M.x
		pz = insa_yon.ODA_M.y + 0.8
		await get_tree().create_timer(0.1).timeout
	var p0 := Vector2(px, pz)
	for i in 30:
		hareket(0.1, 0.0)
	print("ITEST yuruyus dx=", snappedf(px - p0.x, 0.1))
	for y in insa_yon.yapilar:
		if y.k == "chest" and y.ic:
			insa_yon._sandik_ac(y)
			insa_yon._tasi("odun", false)
			insa_yon._tasi("odun", true)
			print("ITEST sandik odun=", envanter.get("odun", 0))
			insa_yon._sandik_kapat()
		if y.k == "bed" and y.ic:
			enerji = 20.0
			can = 10.0
			px = y.x
			pz = y.z + 1.4
			insa_yon._uyu()
			print("ITEST uyku can=", can, " enerji=", enerji)
	print("ITEST masa_yakin(ic)=", insa_yon.masa_yakin())
	var d: Array = insa_yon.durum()
	print("ITEST durum=", d.size(), " ic_say=", d.filter(func(e): return e.size() > 6 and e[6]).size())
	px = insa_yon.ODA_M.x
	pz = insa_yon.ODA_M.y + insa_yon.ODA_B.y / 2.0 - 0.6
	var ky = insa_yon.en_yakin()
	print("ITEST kapi=", ky != null and ky.k == "kapi")
	insa_yon.kullan(ky)
	print("ITEST cikis ic=", ic, " konum=", snappedf(px, 0.1), ",", snappedf(pz, 0.1))
	get_tree().quit()


func _atest() -> void:
	for t in ["alevAtar", "civiAtar", "zipkinAtici"]:
		aletler.append({"id": t, "dur": float(ALETLER[t].max)})
	envanter["odun"] = 3
	envanter["civi"] = 10
	envanter["zipkin"] = 5
	fx = 0.0
	fz = 1.0
	for ti in 3:
		alet_i = aletler.size() - 3 + ti
		zombi_yon.yarat(px + 0.3, pz + 2.0, 20.0)
		zombi_yon.yarat(px - 0.3, pz + 2.5, 20.0)
		await get_tree().create_timer(0.2).timeout
		for i in 40:
			bekleme = 0
			enerji = 100
			vur()
			await get_tree().create_timer(0.16).timeout
			if zombi_yon.liste.is_empty():
				break
		print("ATEST ", aletler[alet_i].id, " kalan=", zombi_yon.liste.size(), " oldurulen=", oldurulen, " yakit=", yakit, " basinc=", snappedf(basinc, 1), " civi=", envanter.get("civi", 0), " zipkin=", envanter.get("zipkin", 0))
		for q in zombi_yon.liste.duplicate():
			zombi_yon.liste.erase(q)
	get_tree().quit()


func _zvur_test() -> void:
	# 2 zombi tam önüne; çıplak elle vur, sonra baltayla
	fx = 0.0
	fz = 1.0
	zombi_yon.yarat(px, pz + 1.0)
	zombi_yon.yarat(px + 0.4, pz + 1.1)
	await get_tree().create_timer(0.2).timeout
	for i in 14:
		bekleme = 0
		enerji = 100
		vur()
		await get_tree().create_timer(0.55).timeout
		if zombi_yon.liste.is_empty():
			break
	var yerde := toplananlar.filter(func(p): return p.has("omur")).map(func(p): return p.kind + "x" + str(p.adet))
	print("TEST vur: kalan=", zombi_yon.liste.size(), " oldurulen=", oldurulen, " xp=", xp, " can=", can, " yerde=", yerde)
	_ekran_kaydet()


func _ekran_kaydet() -> void:
	var args := OS.get_cmdline_user_args()
	var yol := "user://ekran.png"
	var i := args.find("--shot")
	if i >= 0 and i + 1 < args.size():
		yol = args[i + 1]
	get_viewport().get_texture().get_image().save_png(yol)
	print("ekran kaydedildi: ", yol)
	get_tree().quit()
