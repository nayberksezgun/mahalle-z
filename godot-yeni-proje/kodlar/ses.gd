extends Node
## Ses sistemi (autoload "Ses"): efektler, müzik, ortam sesleri. Web'deki audio.js'in karşılığı.
## Ses dosyaları web oyunundaki SFXLIB / MUSLIB / AMBLIB / ZSND'den çıkarıldı (res://varliklar/ses/).

const YOL := "res://varliklar/ses/"
const SFX_V := {
	"chop": 1.0, "mine": 0.9, "hit": 1.0, "zhit": 0.9, "bones": 0.9, "hurtM": 1.0, "hurtF": 1.0,
	"deathM": 1.0, "deathF": 1.0, "notice": 0.8, "door": 1.0, "step": 0.7, "swing": 0.6, "level": 0.9,
	"lose": 0.9, "pick": 0.8, "craft": 0.8, "paper": 0.9, "birds": 0.7, "bush": 0.7, "unlock": 0.9,
	"sting": 0.7, "creak": 0.7, "bark": 1.0, "dogAtt": 0.8, "cluck": 0.8, "can": 0.9, "wood": 0.9, "burp": 0.7, "bwood": 0.8, "bmetal": 0.7, "bham": 0.8,
	# CC0 (atıf gerekmez): plinkfx, Red Eclipse ambience
	# mahalle silahları (uretim-araclari/silah_sesleri.py üretir)
	"sapan": 0.8, "tasSek": 0.6, "ag": 0.75, "kapak": 0.85, "teneke": 0.8, "corap": 0.9, "satir": 0.85, "dikis": 0.75, "koruk": 0.7, "cizir": 0.55, "fokur": 0.6, "sargi": 0.7,
	"shot": 0.95, "reload": 0.8, "bos": 0.7, "kovan": 0.45, "sek": 0.5, "yay": 0.9, "adimCim": 0.42, "adimTas": 0.5, "adimTahta": 0.5, "adimSu": 0.55,
	"agacDus": 0.8, "kayaKir": 0.8, "yemek": 0.8, "icme": 0.8, "sandik": 0.8, "agirKapi": 0.9, "kilitli": 0.8, "kilitAc": 0.9, "gorevYeni": 0.7,
	"yaba": 0.75, "nacak": 0.75, "bolaDon": 0.75, "bolaSar": 0.8, "kancaAt": 0.7, "kancaCek": 0.7, "duduk": 0.8, "buhar": 0.8, "yildirim": 1.0, "serumKir": 0.8, "levha": 0.9,
	"gorevTamam": 0.8, "kalp": 0.9, "tik": 0.35, "sapla": 0.9, "gok": 0.8, "urperti": 0.6, "yaniyor": 0.8, "cali": 0.6, "dusme": 0.6, "alarmZ": 0.8, "kuleCani": 0.9, "mee": 0.8, "cingirak": 0.6,
}
## kodda geçen eski ad -> yeni ses dosyası
const ES := {"eat": "yemek", "drink": "icme", "knock": "kilitli", "alarm": "alarmZ", "place": "bwood"}
const MUZIK_SEVIYE := {"menu": 0.9, "gunduz": 0.8, "gece": 0.85, "dalga": 0.9, "gunduz2": 0.8, "gece2": 0.85, "kamp": 0.8,
	"suru": 0.9, "su": 0.9, "tesis": 0.75, "final": 0.9, "kapanis": 0.95}
## bölge paketleriyle gelen parçalar (paket yoksa her zamanki müzik çalar)
const MUZIK_YOL := {"suru": "res://varliklar/kurtbeli_muzik.mp3", "su": "res://varliklar/sualti_muzik.mp3", "tesis": "res://varliklar/tesis_muzik.mp3",
	"final": "res://varliklar/burgaz_final.mp3", "kapanis": "res://varliklar/burgaz_kapanis.mp3"}
## uretim-araclari/muzik_uret.py çıktısı: asıl uzunluk (sn). Dosyanın başında 0.25, sonunda 0.40 sn pay var; döngü payın içinden döner.
const DONGU := {"gunduz2": 68.5714, "gece2": 68.5714, "kamp": 62.6087, "suru": 67.2, "su": 71.1111, "tesis": 65.4545, "final": 68.5714, "kapanis": 75.0}
const SIRA := {"gunduz": ["gunduz", "gunduz2"], "gece": ["gece2", "gece"]}   # sırayla çalar, araları sessiz
const CAL := 125.0
const SUS := 22.0

var sfx := {}      # ad -> [stream]
var zs := {}       # g/n/h -> [stream]
var sentez := {}   # ad -> AudioStreamWAV
var ortam := {}    # ad -> ortam sesi var mı
var dongu := {}    # ad -> {yol, bus, g, sus, son, p}: müzik ve ortam döngüleri; yalnız duyulurken yüklü
var _web = null
var _sira_t := {"gunduz": 0.0, "gece": 0.0}
var _dene := ""
var _dene_t := 0.0
var m_hedef := {}
var o_hedef := {}
var modu := "menu"   # "menu" | "oyun"
var adim := 0.0
var kus_t := 5.0
var _ayar_t := 0.0
var _son_fark := -10.0
var _sen_t := 0.0
var gok_t := 8.0
var kalp_t := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for ad in ["Müzik", "SFX", "Ortam"]:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, ad)
		AudioServer.set_bus_send(i, "Master")
	for ad in SFX_V:
		var l: Array = []
		for i in 12:
			var yol := "%ssfx_%s_%d.mp3" % [YOL, ad, i]
			if ResourceLoader.exists(yol):
				l.append(load(yol))
		sfx[ad] = l
	for k in ["g", "n", "h"]:
		var l: Array = []
		for i in 12:
			var yol := "%sz_%s_%d.mp3" % [YOL, k, i]
			if ResourceLoader.exists(yol):
				l.append(load(yol))
		zs[k] = l
	for ad in MUZIK_SEVIYE:
		dongu[ad] = {"yol": MUZIK_YOL.get(ad, YOL + "mus_%s.mp3" % ad), "bus": "Müzik", "g": 0.0, "sus": 0.0, "son": -1.0, "p": null}
		m_hedef[ad] = 0.0
	for ad in ["forest", "night", "city", "sea", "rain", "flow", "ruzgar", "ates", "hapis", "damla", "savas", "urkunc"]:
		ortam[ad] = true
		dongu["amb_" + ad] = {"yol": YOL + "amb_%s.mp3" % ad, "bus": "Ortam", "g": 0.0, "sus": 0.0, "son": -1.0, "p": null}
		o_hedef[ad] = 0.0
	_sentez_kur()
	if OS.has_feature("web"):
		_web = preload("res://kodlar/ses_web.gd").new()
		if not _web.kur():
			_web = null
	ayar_uygula()
	get_tree().node_added.connect(_dugme_sesi)


## Döngüyü yükler ve çalar (web: tarayıcı çözer; öbürlerinde AudioStreamPlayer)
func _dongu_ac(ad: String, d: Dictionary) -> void:
	if not ResourceLoader.exists(d.yol):      # ek paketteyse inince çalar
		return
	d.p = false
	var s: AudioStreamMP3 = load(d.yol)
	var uz: float = DONGU.get(ad, 0.0)
	if _web != null:
		_web.ver(ad, s, 0.15 if uz > 0.0 else 0.0, uz)
		d.p = true
		return
	s = s.duplicate()
	s.loop = true
	s.loop_offset = 0.65 if uz > 0.0 else 0.0
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.bus = d.bus
	p.volume_db = -80.0
	add_child(p)
	p.play()
	d.p = p


func _dongu_kapat(ad: String, d: Dictionary) -> void:
	if d.p is AudioStreamPlayer:
		d.p.queue_free()
	elif d.p is bool and d.p and _web != null:
		_web.at(ad)
	d.p = null
	d.son = -1.0


func _dongu_kare(ad: String, hedef: float, hiz: float, dt: float) -> void:
	var d: Dictionary = dongu[ad]
	d.g += (hedef - d.g) * minf(1.0, dt * hiz)
	if hedef <= 0.0 and d.g < 0.002:
		d.g = 0.0
		d.sus += dt
		if d.p != null and d.sus > 25.0:
			_dongu_kapat(ad, d)
	else:
		d.sus = 0.0
		if d.p == null:
			_dongu_ac(ad, d)
	if d.p is AudioStreamPlayer:
		d.p.volume_db = linear_to_db(d.g) if d.g > 0.001 else -80.0
	elif d.p is bool and d.p:
		var v: float = d.g * _bus_ses(d.bus) * _bus_ses("Master")
		if absf(v - d.son) > 0.004 or (v == 0.0 and d.son != 0.0):
			d.son = v
			_web.ses(ad, v)


func _bus_ses(ad: String) -> float:
	var b := AudioServer.get_bus_index(ad)
	return 0.0 if AudioServer.is_bus_mute(b) else db_to_linear(AudioServer.get_bus_volume_db(b))


func _var_mi(ad: String) -> bool:
	return ResourceLoader.exists(dongu[ad].yol)


## Tek parça çalsın, öbürleri sussun (sahneler: su altı, kapanış)
func yalniz(ad: String) -> void:
	for h in [m_hedef, o_hedef]:
		for k in h:
			h[k] = 0.0
	if _var_mi(ad):
		m_hedef[ad] = MUZIK_SEVIYE[ad]


## Yönetici paneli: parçayı 45 sn dinlet
func dene(ad: String) -> void:
	_dene = ad
	_dene_t = 45.0


func ayar_uygula() -> void:
	var a: Dictionary = Oturum.ayar
	var lin := func(i: String, v: float) -> void:
		var b := AudioServer.get_bus_index(i)
		AudioServer.set_bus_volume_db(b, linear_to_db(maxf(v, 0.0001)))
		AudioServer.set_bus_mute(b, v <= 0.0001)
	lin.call("Master", float(a.get("ses", 0.85)))
	lin.call("Müzik", (0.5 * float(a.get("mvol", 0.7)) / 0.7) if a.get("mus", true) else 0.0)
	lin.call("SFX", 0.9 * float(a.get("svol", 1.0)) if a.get("sfx", true) else 0.0)
	lin.call("Ortam", 0.7 * float(a.get("avol", 1.0)) if a.get("amb", true) else 0.0)


## Menü ve panel düğmelerine hafif tık
func _dugme_sesi(n: Node) -> void:
	if n is Button and not n.has_meta("sessiz") and not n.has_meta("tik"):
		n.set_meta("tik", 1)      # yeniden eklenen düğme ikinci kez bağlanmasın
		n.pressed.connect(cal.bind("tik"))


# ---------------- efekt ----------------
func cal(ad: String, vol := 1.0, hiz := 1.0) -> void:
	if ES.has(ad) and not (sfx.get(ES[ad], []) as Array).is_empty():
		ad = ES[ad]
	var l: Array = sfx.get(ad, [])
	if l.is_empty():
		if sentez.has(ad):
			_oyna(sentez[ad], vol, hiz)
		return
	_oyna(l[randi() % l.size()], vol * float(SFX_V.get(ad, 1.0)), hiz * (0.92 + randf() * 0.16))


func zombi_ses(k: String, vol := 0.6, hiz := 1.0) -> void:
	var l: Array = zs.get(k, [])
	if not l.is_empty():
		_oyna(l[randi() % l.size()], vol, hiz * (0.9 + randf() * 0.2), "Ortam" if k == "g" else "SFX")


func _oyna(s: AudioStream, vol: float, hiz: float, bus := "SFX") -> void:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = linear_to_db(maxf(vol, 0.0001))
	p.pitch_scale = hiz
	p.bus = bus
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


## vuruş: zombi/insan (web: zhit 30% kemik)
func vurus(insan: bool) -> void:
	cal("hit" if insan else "zhit", 0.9)
	if not insan and randf() < 0.3:
		cal("bones", 0.7)


func zombi_fark() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	if t - _son_fark > 2.5:
		_son_fark = t
		zombi_ses("n", 0.7)


# ---------------- müzik / ortam / adım ----------------
## o: {dt, tod, zd, mv, kos, egil, sea, ic}
func kare(o: Dictionary) -> void:
	var dt: float = o.dt
	var h := fposmod(float(o.tod) * 24.0 + 6.0, 24.0)
	var gece := 1.0 if (h >= 20.5 or h < 4.6) else ((h - 19.0) / 1.5 if h >= 19.0 else ((5.6 - h) if h < 5.6 else 0.0))
	gece = clampf(gece, 0.0, 1.0)
	var gun := 1.0 - gece
	var ic: float = 0.25 if o.get("ic", false) else 1.0
	var zd: float = o.zd
	var cur := "gece" if (h >= 20.5 or h < 4.6) else "gunduz"
	if zd >= 0.0 and zd < 9.0 and not o.get("ic", false):
		cur = "gerilim"   # web: gerilimde müzik susar
	if cur == "gece" or (cur == "gunduz" and h >= 18.0):   # akşam ateş başında
		if float(o.get("ates", 99.0)) < 7.0:
			cur = "kamp"
	if o.get("dalga", false):
		cur = "dalga"
	var ozel: String = o.get("muzik", "")
	if ozel != "" and _var_mi(ozel):
		cur = ozel
	for y in SIRA:   # gündüz ve gecede iki parça sırayla, aralarında sessizlik
		if cur == y:
			_sira_t[y] = fmod(_sira_t[y] + dt, (CAL + SUS) * 2.0)
			cur = SIRA[y][int(_sira_t[y] / (CAL + SUS))] if fmod(_sira_t[y], CAL + SUS) < CAL else ""
			break
	for ad in MUZIK_SEVIYE:
		m_hedef[ad] = MUZIK_SEVIYE[ad] * (0.6 if o.get("ic", false) else 1.0) if ad == cur else 0.0
	o_hedef["forest"] = 0.7 * gun * ic
	o_hedef["night"] = 0.75 * gece * ic
	o_hedef["sea"] = float(o.sea) * 0.8 * ic
	o_hedef["city"] = 0.0
	var bl: String = str(o.get("bolge", ""))
	var hapis := bl.begins_with("hapis") or bl == "tesis"
	if hapis:
		o_hedef["forest"] = 0.0
		o_hedef["night"] *= 0.4
	o_hedef["rain"] = (0.8 if o.get("yagmur", false) else 0.0) * ic
	o_hedef["ates"] = clampf(1.0 - float(o.get("ates", 99.0)) / 9.0, 0.0, 1.0) * 0.8
	o_hedef["hapis"] = (0.4 if bl == "hapis_z" else 0.55) if hapis else 0.0
	o_hedef["damla"] = 0.8 if bl == "hapis_z" else (0.25 if hapis and bl != "hapishane" else 0.0)
	o_hedef["savas"] = 0.4 * ic if bl == "fabrika" else 0.0
	o_hedef["urkunc"] = 0.32 * gece * ic if not hapis else 0.0
	o_hedef["ruzgar"] = (0.5 if bl == "inis" else 0.22 + 0.15 * gece) * ic if not hapis else 0.0
	# yağmurda uzak gök gürültüsü
	if o.get("yagmur", false):
		gok_t -= dt
		if gok_t <= 0.0:
			gok_t = 16.0 + randf() * 26.0
	# can azalınca kalp atışı
	if float(o.get("can", 1.0)) < 0.28 and float(o.get("can", 1.0)) > 0.0:
		kalp_t -= dt
		if kalp_t <= 0.0:
			kalp_t = 0.62 + float(o.can) * 1.6
			cal("kalp", 0.8)
			Oturum.titre(16, 0.35)
	o_hedef["flow"] = float(o.get("rv", 0.0)) * 0.9 * ic
	# adım sesi
	if float(o.mv) > 0.15:
		adim -= dt * (3.4 if o.kos else (1.3 if o.egil else 2.1))
		if adim <= 0.0:
			adim = 1.0
			if not o.egil or randf() < 0.5:
				var zt: String = str(o.get("zemin", "adimCim"))
				cal(zt, 0.6 if o.egil else 1.0)
				if zt == "adimCim":
					cal("step", 0.35)
	# kuşlar
	kus_t -= dt
	if kus_t <= 0.0:
		var sabah := h >= 4.2 and h < 6.9
		var gunduz := h >= 7.0 and h < 18.0
		kus_t = (0.7 + randf() * 1.6) if sabah else ((7.0 + randf() * 12.0) if gunduz else 20.0)
		if sabah or (gunduz and randf() < 0.5):
			cal("birds", 0.5 if gunduz else 0.8)


func menu_muzik() -> void:
	modu = "menu"
	for ad in MUZIK_SEVIYE:
		m_hedef[ad] = MUZIK_SEVIYE[ad] if ad == "menu" else 0.0
	for ad in o_hedef:
		o_hedef[ad] = 0.5 if ad == "forest" else 0.0


func oyun_modu() -> void:
	modu = "oyun"


func _process(dt: float) -> void:
	_ayar_t -= dt
	if _ayar_t <= 0.0:
		_ayar_t = 0.4
		ayar_uygula()
	_dene_t = maxf(0.0, _dene_t - dt)
	for ad in MUZIK_SEVIYE:
		var hd: float = m_hedef[ad]
		if _dene_t > 0.0:
			hd = MUZIK_SEVIYE[ad] if ad == _dene else 0.0
		_dongu_kare(ad, hd, 2.4 if (ad == "menu" or m_hedef["menu"] > 0.0 or _dene_t > 0.0) else 0.9, dt)
	for ad in o_hedef:
		_dongu_kare("amb_" + ad, o_hedef[ad], 0.9, dt)


# ---------------- sentezlenen sesler (web'de de kodla üretiliyordu) ----------------
func _wav(n: PackedFloat32Array, hz := 22050) -> AudioStreamWAV:
	var b := PackedByteArray()
	b.resize(n.size() * 2)
	for i in n.size():
		b.encode_s16(i * 2, int(clampf(n[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = hz
	w.stereo = false
	w.data = b
	return w


func _tonlar(sure: float, parcalar: Array) -> PackedFloat32Array:
	# parça: [baslangic, uzunluk, tur("n"/"s"), genlik, f0, f1, hiz]
	var hz := 22050
	var n := PackedFloat32Array()
	n.resize(int(sure * hz))
	var onceki := 0.0
	for p in parcalar:
		var i0 := int(float(p[0]) * hz)
		var len_ := int(float(p[1]) * hz)
		var faz := 0.0
		var lp := 0.0
		for i in len_:
			if i0 + i >= n.size():
				break
			var t := float(i) / hz
			var u := float(i) / len_
			var env := exp(-t * float(p[6]))
			var v := 0.0
			if p[2] == "n":
				var r := randf() * 2.0 - 1.0
				if p[4] < 0:   # yüksek geçiren
					v = (r - onceki)
					onceki = r
				else:          # alçak geçiren
					lp += (r - lp) * clampf(float(p[4]) / float(hz) * 6.0, 0.02, 1.0)
					v = lp
			else:
				faz += TAU * lerpf(float(p[4]), float(p[5]), u) / hz
				v = sin(faz)
			n[i0 + i] += v * env * float(p[3])
	return n


## Telsiz paraziti: dalgalanan hışırtı, araya çıtırtı ve kısa ıslık
func _parazit() -> AudioStreamWAV:
	var hz := 22050
	var n := PackedFloat32Array()
	n.resize(int(hz * 0.62))
	var r := RandomNumberGenerator.new()
	r.seed = 77
	var y := 0.0
	var y2 := 0.0
	var cit := 0.0
	for i in n.size():
		var u := float(i) / n.size()
		var g := r.randf_range(-1.0, 1.0)
		y += (g - y) * 0.42      # tizi kırp
		y2 += (y - y2) * 0.06    # pesi al
		if r.randf() < 0.0016:
			cit = r.randf_range(0.5, 1.0)
		cit *= 0.93
		var kap := (0.35 + 0.65 * absf(sin(u * 19.0) * sin(u * 7.3 + 0.6))) * minf(1.0, u * 14.0) * minf(1.0, (1.0 - u) * 6.0)
		var isl := sin(TAU * (900.0 + 700.0 * u) * i / hz) * 0.10 * clampf(1.0 - absf(u - 0.3) * 6.0, 0.0, 1.0)
		n[i] = (y - y2) * 0.55 * kap + isl + cit * g * 0.5
	return _wav(n)


func _sentez_kur() -> void:
	sentez["parazit"] = _parazit()
	sentez["shot"] = _wav(_tonlar(0.32, [[0.0, 0.16, "n", 0.55, -1, 0, 20.0], [0.0, 0.3, "n", 0.45, 1100, 0, 12.0], [0.0, 0.24, "s", 0.7, 92, 38, 9.0]]))
	sentez["shotS"] = _wav(_tonlar(0.12, [[0.0, 0.07, "n", 0.3, 1500, 0, 40.0], [0.0, 0.09, "s", 0.28, 150, 70, 30.0]]))
	sentez["alarm"] = _wav(_tonlar(1.3, [[0.0, 0.65, "s", 0.32, 620, 900, 0.0], [0.65, 0.65, "s", 0.32, 900, 620, 0.0]]))
	sentez["place"] = _wav(_tonlar(0.22, [[0.0, 0.18, "s", 0.5, 95, 55, 14.0], [0.0, 0.12, "n", 0.3, 800, 0, 20.0]]))
	sentez["eat"] = _wav(_tonlar(0.5, [[0.0, 0.07, "n", 0.6, 1400, 0, 25.0], [0.11, 0.07, "n", 0.6, 1400, 0, 25.0], [0.22, 0.07, "n", 0.6, 1400, 0, 25.0]]))
	sentez["drink"] = _wav(_tonlar(0.5, [[0.0, 0.1, "s", 0.3, 420, 260, 12.0], [0.13, 0.1, "s", 0.3, 420, 260, 12.0], [0.26, 0.1, "s", 0.3, 420, 260, 12.0]]))
	sentez["hurt"] = _wav(_tonlar(0.3, [[0.0, 0.28, "s", 0.3, 210, 85, 6.0], [0.0, 0.1, "n", 0.3, 700, 0, 20.0]]))
