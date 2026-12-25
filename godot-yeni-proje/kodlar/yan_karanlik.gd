extends "res://kodlar/yan_bolum.gd"
## Karanlık Koru (gizli yer, Sisli Koru’daki ağaç ev haritasıyla açılır): dönen kameraların görüşünden kaç, arkalarından dolaşıp kapat.
## _bayrak.kko: 0 dört kamerayı kapat · 1 gözcü kulesi (nöbetçinin defteri, kayıt 7) · 2 bitti
## kkoK: kapanan kameralar · kkoSoz: 1 kameraya el kaldırdı, 2 kamerayı söktü. Ödül: asker yeleği (oyun.gd hasar_al)
const YON := [Vector2(0, 1), Vector2(1, 0), Vector2(-1, 0), Vector2(-1, 0)]
const MENZ := 9.5
const ACI := 0.36
var _kaf: Array = []
var _koni: Array = []
var _alarm := 0.0      # 0..1 fark edilme
var _bek := 0.0
var _mat: StandardMaterial3D


func _init() -> void:
	K = "kko"
	SON = 2


func _c(i: int) -> Vector2:
	return _yer("kamera%d" % i)


func _kapali(i: int) -> bool:
	return (bv("K", []) as Array).any(func(q): return int(q) == i)


func _kule() -> Vector2:
	return _yer("gozcu") + Vector2(0, 2.0)


func _kur() -> void:
	o.toz_renk = Vector3(0.050, 0.070, 0.075)
	for i in 4:
		_ix("kamera%d" % i, _c(i) - YON[i] * 1.1, 1.5, func() -> String: return "KAMERAYI KAPAT" if b() == 0 and not _kapali(i) else "", _kapat_kamera.bind(i))
	_ix("kule", _kule(), 2.2, func() -> String: return "GÖZCÜ KULESİNE ÇIK" if b() == 1 else "", _cik)


func _basla() -> void:
	_mat = StandardMaterial3D.new()
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.vertex_color_use_as_albedo = true
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in 4:
		_kaf.append(o._tek("yaKameraB", Transform3D(Basis.IDENTITY, Vector3(_c(i).x, 3.15, _c(i).y)), Color.WHITE, 0.0, true))
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for q in 10:
			var a := lerpf(-ACI, ACI, q / 10.0)
			var c := lerpf(-ACI, ACI, (q + 1) / 10.0)
			for e in [[0.0, 0.0, 0.42], [a, MENZ, 0.06], [c, MENZ, 0.06]]:
				st.set_color(Color(1.0, 0.16, 0.10, e[2]))
				st.add_vertex(Vector3(sin(e[0]) * e[1], 0.0, cos(e[0]) * e[1]))
		var m := MeshInstance3D.new()
		m.mesh = st.commit()
		m.material_override = _mat
		m.position = Vector3(_c(i).x, 0.09, _c(i).y)
		o.add_child(m)
		_koni.append(m)
		_goster(i)


func _goster(i: int) -> void:
	var ac := b() == 0 and not _kapali(i)
	_koni[i].visible = ac
	if not ac:
		_kaf[i].rotation = Vector3(0.75, atan2(YON[i].x, YON[i].y), 0)


func _aci(i: int) -> float:
	return atan2(YON[i].x, YON[i].y) + sin(Time.get_ticks_msec() * 0.00078 + i * 1.7) * 1.05


func _goruyor(i: int) -> bool:
	var v := Vector2(o.px, o.pz) - _c(i)
	var d := v.length()
	if d > MENZ or o.gizli or o.ic:
		return false
	if absf(wrapf(atan2(v.x, v.y) - _aci(i), -PI, PI)) > ACI:
		return false
	for s in range(2, int(d * 2.0) - 1):   # ağaç, kaya görüşü keser
		var p := _c(i) + v / d * s * 0.5
		if not o.bos_mu(p.x, p.y, 0.1):
			return false
	return true


func _kapat_kamera(i: int) -> void:
	_isle(_c(i) - YON[i] * 1.1, 2.2, "KABLO KESİLİYOR", func() -> void:
		var L: Array = bv("K", [])
		L.append(i)
		bs("K", L)
		Ses.cal("sapan", 0.8)
		Ses.cal("cizir", 0.5)
		_goster(i)
		o.xp_ekle(80)
		o.hud.yukselen(_c(i).x, _c(i).y, "KAMERA %d/4" % L.size(), Color("#8fd0b0"), 2.6)
		o.dg_goster()
		if L.size() >= 4:
			_ilerle(1, "Gözler kapandı", "Kabloların hepsi gözcü kulesine gidiyor.", 150)
		else:
			o.kaydet())


func _cik() -> void:
	_sahne = true
	Ses.cal("wood", 0.8)
	_konus([["SEN", "Kulübede bir asker oturuyor. Uzun zamandır. Önünde dört ekran, elinde bir defter."], ["DEFTER", "“1. gün. Er Davut Kaya, nöbeti devraldım. Değişim akşama gelecek.”"], ["DEFTER", "“12. gün. Değişim gelmedi. Belki yarın.”"],
		["DEFTER", "“31. gün. Bugün ormandan biri geçti. Üçüncü kameranın önünde durdu, el kaldırdı. Ben de ona el kaldırdım. Göremez tabii.”"], ["DEFTER", "“Kırk günde bana selam veren tek kişi. Raporuma yazmadım.”"],
		["SEN", "Ekranda kayıt duruyor. Atlas, elini kaldırmış, kameraya bakıyor."]], func() -> void: o.rec_cal(7, func() -> void:
			_sor([["SEN", "Üçüncü ekran cızırdadı, yeniden açıldı. Bu sefer kamera sana bakıyor."]], "SEN", "Hattın öbür ucunda hâlâ biri olabilir.", [["Sen de elini kaldır", _karar.bind(1)], ["Kamerayı sök, kabloları al", _karar.bind(2)]])))


func _karar(k: int) -> void:
	bs("Soz", k)
	_konus([["SEN", "Elini kaldırdın. Işık iki kere yanıp söndü."], ["SEN", "Belki arızaydı. Belki değildi."]] if k == 1 else [["SEN", "Kimse bir daha bu ormanı seyretmeyecek."]], func() -> void:
		_konus([["SEN", "Davut’un yeleğini aldın. Defterini cebinde bıraktın, kapıyı kapattın."], ["SEN", "Son satırı sen yazdın: “41. gün. Nöbet devralındı.”"]], func() -> void:
			_sahne = false
			_ver([["askerYelek", 1], ["mermi", 16], ["sarjor", 1]] + ([["ilkYardim", 1]] if k == 1 else [["bakir", 6], ["pil", 4], ["celik", 2]]))
			_ilerle(2, "Nöbet değişimi", "Asker yeleği: çantanda durdukça darbeler hafifler.", 420, true)))


func gorev() -> Dictionary:
	if b() == 0:
		var en := 0
		var ed := INF
		for i in 4:
			var d := _c(i).distance_to(Vector2(o.px, o.pz))
			if not _kapali(i) and d < ed:
				ed = d
				en = i
		return {"t": "Kameralar (%d/4)" % (bv("K", []) as Array).size(), "h": "Kırmızı ışığa girme. Arkasından dolaş, kablosunu kes. Çalıya çömelirsen görmez.", "p": _p(_c(en) - YON[en] * 1.1)}
	return {"t": "Gözcü kulesi", "h": "Kablolar kuleye gidiyor. Kapısı aralık.", "p": _p(_kule())}


func tamam() -> Dictionary:
	return {"t": "Karanlık Koru tamam", "h": "Ormanı artık kimse gözetlemiyor."}


func _kare(dt: float) -> void:
	o.toz = move_toward(o.toz, 0.0 if o.ic else 0.62, dt * 0.4)
	if b() != 0 or _koni.is_empty():
		return
	_bek = maxf(0.0, _bek - dt)
	var gor := false
	for i in 4:
		if _kapali(i):
			continue
		var a := _aci(i)
		_kaf[i].rotation = Vector3(0.35, a, 0)
		_koni[i].rotation.y = a
		if _bek <= 0.0 and _goruyor(i):
			gor = true
	_alarm = clampf(_alarm + (dt / (1.5 if o.egiliyor else 0.85) if gor else -dt * 0.7), 0.0, 1.0)
	if _alarm >= 1.0:
		_alarm = 0.0
		_bek = 9.0
		Ses.cal("alarmZ", 1.0, 1.1)
		o.sarsinti = 0.1
		o.hud.duyur("Kamera seni gördü!", "Siren çaldı, geliyorlar.", 2.6)
		_saldir(Vector2(o.px, o.pz), 4, 11.0, 16.0, 3.0, "kosan")


func _bar_ciz() -> void:
	super()
	if _is.is_empty() and _alarm > 0.02:
		_cubuk("KAMERA FARK EDİYOR", _alarm, Color("#ff4a34"), Color("#ff9a7a"))
