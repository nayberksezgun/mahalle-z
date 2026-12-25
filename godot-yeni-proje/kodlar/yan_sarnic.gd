extends "res://kodlar/yan_bolum.gd"
## Sarnıç (gizli yer, Belediye’deki su haritasıyla açılır): dört kanal vanası, taşlardaki dalga sayısına göre azdan çoğa.
## _bayrak.srn: 0 sarnıcın kitabesi · 1 vanalar · 2 suyu çekilen sarnıca in (kayıt 9) · 3 bitti
## srnV: sırayla açılan vana sayısı · srnG: okunan taşlar. Ödül: kamış nefeslik (sualti.gd)
const DALGA := ["bir dalga", "iki dalga", "üç dalga", "dört dalga"]
var _taban: MeshInstance3D
var _su := 1.0          # görünen su seviyesi 1..0
var _don := [0.0, 0.0, 0.0, 0.0]


func _init() -> void:
	K = "srn"
	SON = 3


func _v(i: int) -> Vector2:
	return _yer("vana%d" % i)


func _on() -> Vector2:
	return _yer("sarnic") + Vector2(0, 2.4)


func _kur() -> void:
	_ix("kitabe", _on(), 2.4, func() -> String: return ["KİTABEYİ OKU", "KİTABEYİ OKU", "SARNICA İN", ""][clampi(b(), 0, 3)], _kitabe)
	for i in 4:
		_ix("tas%d" % i, _v(i) + Vector2(-1.7, 1.1), 1.5, func() -> String: return "TAŞA BAK" if b() < 2 and not _okudu(i) else "", _tasa_bak.bind(i))
		_ix("vana%d" % i, _v(i) + Vector2(0, 1.0), 1.4, func() -> String: return "VANAYI ÇEVİR" if b() == 1 and i >= int(bv("V")) else "", _cevir.bind(i))


func _okudu(i: int) -> bool:
	return (bv("G", []) as Array).any(func(q): return int(q) == i)


func _basla() -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var im := Image.create(26, 20, false, Image.FORMAT_RGB8)   # dipteki mozaik
	for y in 20:
		for x in 26:
			var c := Color("#8f8468") if (x + y) % 2 else Color("#a3977a")
			if x in [2, 23] or y in [2, 17]:
				c = Color("#3f6a7a")
			if Vector2(x - 12.5, y - 9.5).length() < 5.0:
				c = Color("#a8482f") if Vector2(x - 12.5, y - 9.5).length() > 3.4 else Color("#d8c48a")
			im.set_pixel(x, y, c.darkened(randf() * 0.14))
	m.albedo_texture = ImageTexture.create_from_image(im)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_taban = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(12.0, 9.4)
	_taban.mesh = pm
	_taban.material_override = m
	_taban.position = Vector3(_yer("sarnic").x, 0.13, _yer("sarnic").y - 4.8)
	o.add_child(_taban)
	_su = 0.0 if b() >= 2 else 1.0 - int(bv("V")) * 0.25


func _kitabe() -> void:
	match b():
		0, 1:
			Ses.cal("paper", 0.6)
			_konus([["KİTABE", "“Dört kanal bir göze akar. Taşların dalgasını say.”"], ["KİTABE", "“Azı önce kes, çoğu sona bırak. Sırayı bozanı su affetmez.”"], ["SEN", "Dört taş, dört vana. Çevrede olmalı."]], func() -> void:
				if b() == 0:
					_ilerle(1, "Dört kanal", "Taşları bul, dalgaları say. Vanaları azdan çoğa kapat.", 80))
		2: _in()


func _tasa_bak(i: int) -> void:
	var L: Array = bv("G", [])
	L.append(i)
	bs("G", L)
	Ses.cal("tik", 0.7)
	o.ipucu("Taşın üstünde %s var." % DALGA[i])
	o.xp_ekle(30)
	o.dg_goster()
	o.kaydet()


func _cevir(i: int) -> void:
	_isle(_v(i) + Vector2(0, 1.0), 3.2, "VANA DÖNÜYOR", func() -> void:
		if i != int(bv("V")):
			bs("V", 0)
			Ses.cal("agirKapi", 1.0, 0.8)
			Ses.cal("adimSu", 1.0, 0.6)
			o.sarsinti = 0.12
			o.hud.duyur("Su geri yükseldi!", "Sıra bozuldu. Suyla birlikte gelenler var.", 3.0)
			_saldir(Vector2(o.px, o.pz), 4, 9.0, 14.0, 3.0, "surunen")
			o.dg_goster()
			o.kaydet()
			return
		bs("V", i + 1)
		Ses.cal("agirKapi", 0.9)
		Ses.cal("adimSu", 0.8)
		o.xp_ekle(80)
		o.zombi_yon.ses(o.px, o.pz, 20.0)
		o.hud.yukselen(_v(i).x, _v(i).y, "KANAL %d/4 KAPANDI" % (i + 1), Color("#8fd0d8"), 2.8)
		if i == 3:
			_ilerle(2, "Su çekiliyor", "Sarnıca dön, dibi göründü.", 200)
		else:
			_saldir(Vector2(o.px, o.pz), 2 + i, 11.0, 16.0)
			o.dg_goster()
			o.kaydet(), func() -> void: Ses.cal("creak", 0.8, 0.8))


func _in() -> void:
	_sahne = true
	Ses.cal("adimSu", 0.9)
	_konus([["SEN", "Basamaklar kaygan. Dipte mozaik var, on beş asırlık."], ["SEN", "Ortasında bir kapak. Kapağın üstünde yepyeni bir ip."], ["SEN", "İpin ucunda naylona sarılı bir kaset."]], func() -> void: o.rec_cal(9, func() -> void:
		_konus([["SEN", "Kapağın altından denizin sesi geliyor. Bu yol adaya kadar iniyor olmalı."], ["SEN", "Duvarda ağzı ziftli kamış borular asılı. Eskiler suyun altında bunlarla nefes alırmış."]], func() -> void:
			_sahne = false
			_ver([["kamisNefes", 1], ["fisek", 4], ["celik", 2], ["ilkYardim", 1]])
			_ilerle(3, "Kamış nefeslik", "Çantanda durdukça su altında nefesin daha uzun yeter.", 420, true))))


func gorev() -> Dictionary:
	match b():
		0: return {"t": "Eski sarnıç", "h": "Sütunlu yolun sonunda. Kapısında bir kitabe var.", "p": _p(_on())}
		1:
			var g := (bv("G", []) as Array).size()
			if g < 4:
				var en := -1
				var ed := INF
				for i in 4:
					var d := _v(i).distance_to(Vector2(o.px, o.pz))
					if not _okudu(i) and d < ed:
						ed = d
						en = i
				return {"t": "Dalgalı taşlar (%d/4)" % g, "h": "Taşlardaki dalgaları say. Vanaları azdan çoğa kapatacaksın.", "p": _p(_v(en) + Vector2(-1.7, 1.1))}
			return {"t": "Kanallar (%d/4)" % int(bv("V")), "h": "Sıradaki: %s olan taşın vanası." % DALGA[clampi(int(bv("V")), 0, 3)]}
		2: return {"t": "Sarnıca in", "h": "Su çekildi, dibi göründü.", "p": _p(_on())}
	return {}


func tamam() -> Dictionary:
	return {"t": "Sarnıç tamam", "h": "Altından denizin sesi geliyor."}


func _kare(dt: float) -> void:
	var h := 0.0 if b() >= 2 else 1.0 - int(bv("V")) * 0.25
	_su = move_toward(_su, h, dt * 0.2)
	var g := lerpf(0.82, 0.26, o._gece())
	(_taban.material_override as StandardMaterial3D).albedo_color = Color(g, g * 1.02, g * 1.04, 1.0 - _su)
	_taban.visible = _su < 0.99


func _bar_ciz() -> void:
	super()
	if _is.is_empty() and b() == 1 and Vector2(o.px, o.pz).distance_to(_yer("sarnic")) < 50.0:
		_cubuk("SU SEVİYESİ", _su, Color("#5fa8b8"))
