extends "res://kodlar/yan_bolum.gd"
## Yaban Tepe (gizli yer, Kurt Deresi’ndeki mağaradaki notla açılır): Avcı Nafiz ve Topal. İz sür, kayaya toslat.
## _bayrak.yab: 0 Nafiz’le tanış · 1 beş iz · 2 Topal’ın ini · 3 Nafiz’e dön · 4 bitti
## yabI: bakılan iz sayısı · yabSoz: 1 vurdu, 2 bıraktı. Ödül: yaban dişi (yakın dövüş, oyun.gd)
const A := "AVCI NAFİZ"
const KISI_YER := Vector2(63.0, 31.8)
const CAN := 26.0
const YONLER := ["güneye", "güneydoğuya", "doğuya", "kuzeydoğuya", "kuzeye", "kuzeybatıya", "batıya", "güneybatıya"]
var _t: Dictionary = {}       # Topal (vahsi.gd listesindeki kayıt)
var _st := "bekle"
var _s := 0.0
var _yon := Vector2.ZERO
var _bas := Vector2.ZERO
var _son := CAN
var _vurdu := false
var _sek := 0.0
var _cizgi: MeshInstance3D
var _yavru: Array = []
var _iz: Array = []
var _goster := 0.0


func _init() -> void:
	K = "yab"
	SON = 4


func _izy(i: int) -> Vector2:
	return _yer("iz%d" % i)


func _in() -> Vector2:
	return _yer("in") + Vector2(0, 7.0)


func _kur() -> void:
	for i in 5:
		_ix("iz%d" % i, _izy(i), 2.0, func() -> String: return "İZE BAK" if b() == 1 and int(bv("I")) == i else "", func() -> void:
			_isle(_izy(i), 1.4, "İZ OKUNUYOR", _okundu.bind(i)))


func _basla() -> void:
	_kisi("nafiz", A, KISI_YER, 0.3, "m", "npc_nafiz")
	for i in 5:
		var h := _izy(i + 1) if i < 4 else _in()
		var v := h - _izy(i)
		_iz.append(_model("yaIz", _izy(i), atan2(v.x, v.y), 0.02, 1.2))
	for i in 3:
		var H: Dictionary = Modeller.hayvan("domuz", Color(1.25, 1.05, 0.85))
		H.kok.scale = Vector3.ONE * 0.42
		H.kok.position = Vector3(_yer("in").x - 1.0 + i * 0.9, 0, _yer("in").y + 1.6 + (i % 2) * 0.5)
		H.kok.rotation.y = randf_range(-0.8, 0.8)
		o.add_child(H.kok)
		Modeller.golge_tak(H.kok)
		_yavru.append(H)
		H.kok.visible = b() < 3 or int(bv("Soz")) == 2
	if b() == 2:
		_topal_kur()


# ---------------- 1: iz ----------------
func _okundu(i: int) -> void:
	bs("I", i + 1)
	o.xp_ekle(50)
	Ses.cal("tik", 0.8)
	var h := _izy(i + 1) if i < 4 else _in()
	var v := h - _izy(i)
	var k := int(roundf(wrapf(atan2(v.x, v.y), 0.0, TAU) / (TAU / 8.0))) % 8
	o.ipucu(["Üç ayak derin, biri sığ basmış. Topal bu. %s gidiyor.", "Burada çamura yatmış. Çamur hâlâ ıslak. %s gitmiş.", "Kaya kazınmış, kıl yapışmış. İz %s dönüyor.", "Küçük izler de var. Yanında başkaları mı var? %s yürümüşler.", "Dallar kırık, toprak eşelenmiş. İn %s."][i] % (YONLER[k] if i in [2, 4] else YONLER[k].substr(0, 1).to_upper() + YONLER[k].substr(1)))
	_goster = 6.0
	o.dg_goster()
	if i == 4:
		_topal_kur()
		_ilerle(2, "Topal’ın ini", "Kurşun işlemez. Üstüne koşunca çekil, kayaya toslasın.", 120)
	else:
		o.kaydet()


# ---------------- 2: Topal ----------------
func _topal_kur() -> void:
	o.vahsi_yon._yarat("topal", _in().x, _in().y)
	_t = o.vahsi_yon.liste[o.vahsi_yon.liste.size() - 1]
	_t.hp = CAN
	_son = CAN
	_st = "bekle"
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for e in [[-0.5, 0.5, 0.4], [0.5, 0.5, 0.4], [0.5, 11.0, 0.0], [-0.5, 0.5, 0.4], [0.5, 11.0, 0.0], [-0.5, 11.0, 0.0]]:
		st.set_color(Color(1, 0.3, 0.15, e[2]))
		st.add_vertex(Vector3(e[0], 0, e[1]))
	_cizgi = MeshInstance3D.new()
	_cizgi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cizgi.material_override = m
	_cizgi.visible = false
	o.add_child(_cizgi)


## vahsi.gd her karede çağırır
func topal_kare(a: Dictionary, d: float, dx: float, dz: float, dt: float) -> void:
	_s -= dt
	_sek -= dt
	if a.hp < _son:
		if _st == "sersem":
			_son = maxf(a.hp, _son - 5.0)
			a.hp = _son
		else:   # sert deri
			a.hp = _son
			a.hit = 0.0
			if _sek <= 0.0:
				_sek = 1.2
				o.hud.yukselen(a.x, a.z, "SEKTİ", Color("#bcc2c6"), 2.0)
				Ses.cal("tasSek", 0.8)
	if b() != 2 or o.ic or o.olu or _sahne:
		_cizgi.visible = false
		return
	if _son <= 8.0:
		_cizgi.visible = false
		_son_an()
		return
	match _st:
		"bekle":
			if d < 13.0:
				Ses.cal("corap", 0.9, 0.6)
				_st = "bak"
				_s = 1.0
		"bak":
			a.fx = lerpf(a.fx, dx / d, minf(1.0, dt * 7.0))
			a.fz = lerpf(a.fz, dz / d, minf(1.0, dt * 7.0))
			a.walk += dt * 9.0
			_cizgi.visible = true
			_cizgi.position = Vector3(a.x, 0.08, a.z)
			_cizgi.rotation.y = atan2(a.fx, a.fz)
			if d > 26.0:
				_st = "bekle"
				a.x = _in().x
				a.z = _in().y
				_cizgi.visible = false
			elif _s <= 0.0:
				_st = "kos"
				_s = 1.7
				_vurdu = false
				_yon = Vector2(a.fx, a.fz).normalized()
				_cizgi.visible = false
				Ses.cal("bush", 0.9)
		"kos":
			var h := _yon * 9.2 * dt
			a.mv = 1.0
			a.walk += dt * 26.0
			if o.bos_mu(a.x + h.x, a.z + h.y, 0.45):
				a.x += h.x
				a.z += h.y
			else:
				_st = "sersem"
				_s = 3.0
				_son = maxf(8.0, _son - 3.0)
				a.hp = _son
				o.sarsinti = 0.2
				Oturum.titre(160, 0.7)
				Ses.cal("kayaKir", 1.0)
				o.hud.yukselen(a.x, a.z, "SERSEMLEDİ! VUR", Color("#ffc24a"), 2.6)
				return
			if d < 1.35 and not _vurdu:
				_vurdu = true
				o.hasar_al(24.0)
				var it := _yon * 1.6
				if o.bos_mu(o.px + it.x, o.pz + it.y, 0.3):
					o.px += it.x
					o.pz += it.y
			if _s <= 0.0:
				_st = "bak"
				_s = 1.0
		"sersem":
			a.fx = cos(Time.get_ticks_msec() * 0.004) * 0.3 + _yon.x
			a.fz = sin(Time.get_ticks_msec() * 0.004) * 0.3 + _yon.y
			if _s <= 0.0:
				_st = "bak"
				_s = 0.9


func _son_an() -> void:
	_sahne = true
	_t.x = _yer("in").x + 0.4
	_t.z = _yer("in").y + 3.2
	_t.fx = 0.0
	_t.fz = 1.0
	_sor([["SEN", "Topal inin ağzına çekildi. Dişlerini gösteriyor ama gelmiyor."], ["SEN", "Arkasında üç yavru var. Titriyorlar."], ["SEN", "Sol arka bacağında eski bir kurşun yarası."]], "SEN", "Nafiz iki yıldır bu anı bekliyor.",
		[["Bitir", _karar.bind(1)], ["Silahını indir", _karar.bind(2)]])


func _karar(k: int) -> void:
	bs("Soz", k)
	_sahne = false
	if k == 1:
		Ses.cal("zhit", 1.0)
		o.yere_birak("etCig", 8, _t.x, _t.z + 1.2, 600.0)
		o.yere_birak("deri", 5, _t.x + 0.8, _t.z + 1.0, 600.0)
		for H in _yavru:
			H.kok.visible = false
	_t["git"] = 1
	_t = {}
	_konus([["SEN", "Yavrular çalıların arasına kaçtı. Bir tanesi dönüp baktı."]] if k == 1 else [["SEN", "Geri geri yürüdün. Topal yerinden kıpırdamadı."], ["SEN", "Sonra yavrularını burnuyla itip karanlığa soktu."]], func() -> void: _ilerle(3, "Nafiz’e dön", "Ateşin başında bekliyor.", 260))


# ---------------- Nafiz ----------------
func konus(n: Dictionary) -> bool:
	if str(n.id) != "nafiz":
		return false
	match b():
		0:
			_konus([[A, "Otur. Ayakta duran avı kaçırır."], [A, "Bu tepede bir yaban domuzu var. Topal derler. Köpeğimi öldürdü."], [A, "Ben de bacağını vurdum. O da benim dizimi kırdı. İki yıldır birbirimizi topallatıyoruz."],
				["SEN", "Kurşun yetmedi mi?"], [A, "Çamura yatar, kurutur, bir daha yatar. Derisi taş oldu, kurşun sekiyor. Ama kafası da taş: kayaya tosladı mı yıldız sayar. İşte o zaman vur."],
				[A, "İzi kamptan çıkınca başlar. Üç ayak derin, bir ayak sığ."]], func() -> void: _ilerle(1, "Topal’ın izi", "Yerdeki izi bul, ne yana gittiğine bak.", 60))
		1: _konus([[A, "İz yalan söylemez. Yalnız bakmayı bileceksin."]])
		2: _konus([[A, "Arkanda kaya olsun. Son anda çekil."]])
		3:
			var L: Array = [["SEN", "Bitti."], [A, "Demek bitti."], [A, "İki yıl bunu bekledim. Neden sevinemiyorum?"], ["SEN", "Üç yavrusu vardı."], [A, "…Dişini sen al. Bende durursa uyuyamam."]] if int(bv("Soz")) == 1 else \
				[["SEN", "Vurmadım. Üç yavrusu vardı."], [A, "Yavru mu?"], [A, "Demek köpeğim ine girmiş. Demek o da yavrusunu korumuş."], [A, "İki yıl boşuna kin tutmuşum. Al şunu, babamın uğuru. Artık bana av değil, yol lazım."], [A, "Denize ineceksen haber et. Tüfeğim hâlâ iyi atar."]]
			_konus(L, func() -> void:
				_ver([["yabanDisi", 1], ["etKuru", 4], ["fisek", 6], ["benzin", 1]])
				_ilerle(4, "Yaban dişi", "Çantanda durdukça yakın dövüşte daha sert vurursun.", 420, true))
		_:
			var S := ["Tepe sessiz. Fazla sessiz.", "Yavruları gördüm. Yalnızlar. Onlara elma bırakıyorum."] if int(bv("Soz")) == 1 else ["Topal dün uzaktan baktı bana. Ben de ona. Yürüdük gittik.", "Yavruların adını koydum: Bir, İki, Üç. Avcıdan bu kadar olur."]
			bs("L", int(bv("L")) + 1)
			_konus([[A, S[(int(bv("L")) - 1) % 2]]])
	return true


func gorev() -> Dictionary:
	match b():
		0: return {"t": "Tepedeki ateş", "h": "Kampta biri oturuyor. Bir bacağı sarılı.", "p": _p(KISI_YER + Vector2(0, 1.4))}
		1:
			var i := int(bv("I"))
			if i == 0:
				return {"t": "Topal’ın izi (0/5)", "h": "Kampın doğusunda yerde iz var.", "p": _p(_izy(0))}
			return {"t": "Topal’ın izi (%d/5)" % i, "h": "Son izin gösterdiği yöne yürü, yere bak."}
		2: return {"t": "Topal", "h": "Arkanı kayaya ver, koşunca çekil. Sersemleyince vur.", "p": _p(_in())}
		3: return {"t": "Nafiz’e dön", "h": "Ateşin başında bekliyor.", "p": _p(KISI_YER + Vector2(0, 1.4))}
	return {}


func tamam() -> Dictionary:
	return {"t": "Yaban Tepe tamam", "h": "Tepe artık av yeri değil."}


func _oldu() -> void:
	if not _t.is_empty():
		_t.hp = CAN
		_son = CAN
		_st = "bekle"
		_t.x = _in().x
		_t.z = _in().y
		_cizgi.visible = false


func _kare(dt: float) -> void:
	_goster = maxf(0.0, _goster - dt)


func _bar_ciz() -> void:
	super()
	if b() == 1 and _goster > 0.0:
		_ok(_izy(int(bv("I"))) if int(bv("I")) < 5 else _in(), "İZ", minf(1.0, _goster))
	if b() == 2 and _st != "bekle" and _is.is_empty():
		_cubuk("TOPAL" if _st != "sersem" else "TOPAL SERSEMLEDİ", (_son - 8.0) / (CAN - 8.0), Color("#c9542e"), Color("#ffc24a") if _st == "sersem" else Color("#ffe9b0"))
