extends Node3D
## Finalden sonra ("Dünyada kal"): Rasim telsizden seslenir, iskeleye gelir, oyuncuyu Yeşilköy'e götürür. Yalnız Burgaz'da, _bayrak.bitti varken.
const YER := Vector2(163.4, 85.6)
var o: Node3D
var _heli: Node3D
var _t := 0.0
var _cagri := false
var _bos := false


func kur(oyun: Node3D) -> void:
	o = oyun
	o.ix_liste.append({"id": "son_heli", "x": YER.x, "z": YER.y, "r": 0.0, "lab": func() -> String: return "HALATA TUTUN" if _var() else "", "fn": _bin})


func acik() -> bool:
	return o._bayrak.has("bitti") and int(o._bayrak.get("fin", 0)) >= 12


func _var() -> bool:
	return _heli != null and _heli.hazir()


func gorev() -> Dictionary:
	return {"t": "Rasim’in helikopteri", "h": "İskelede bekliyor. Yeşilköy’de ışık yakan birileri var.", "p": [YER.x, YER.y]}


func _process(dt: float) -> void:
	if o == null or o.npc_yon == null or not acik() or o.kilit or o.ic:
		return
	_t += dt
	for q in o.ix_liste:
		if q.id == "son_heli":
			q["r"] = 2.6 if _var() else 0.0
	if not _bos:   # herkes vapurla gitti
		_bos = true
		for n in o.npc_yon.liste.duplicate():
			n.node.queue_free()
			if is_instance_valid(n.get("golge")):
				n.golge.queue_free()
			o.npc_yon.liste.erase(n)
	if _heli == null and _t > 1.2:
		_heli = preload("res://kodlar/final_heli.gd").new()
		_heli.baslat(o, YER.x, YER.y, 0.36)
	if not _cagri and _t > 3.0 and not o.olu:
		_cagri = true
		if o._bayrak.has("sonCag"):
			return
		o._bayrak["sonCag"] = 1
		o.get_tree().paused = true
		o.npc_yon.dlg.dizi([["RASİM", "“İskeledeki, sensin değil mi? Herkes Yalıçam’da, sen hâlâ buradasın.”"], ["SEN", "Birinin ışıkları söndürmesi lazımdı."],
			["RASİM", "“Söndürme. Yeşilköy’de biri üç gecedir ışık yakıp söndürüyor. Üç kısa, bir uzun.”"], ["SEN", "Atlas’ın işareti."],
			["ATLAS", "“Ben öğretmedim onlara. Demek yayınları dinlemişler. Gider misin, kardeşim?”"], ["RASİM", "“Halat aşağıda. Kamyonetini de köye çektirdim.”"]] + ([["RASİM", "“Koltuğun altına da bak. Yine sende dursun. Getirirsin nasılsa.”"]] if o._bayrak.has("emV") else []), func() -> void:
				if o._bayrak.has("emV") and o.emanet() == 0:
					o.aletler.append({"id": "tabanca", "dur": 0.0})
				o.get_tree().paused = false
				o.dg_goster()
				o.kaydet())


func _bin() -> void:
	Ses.cal("creak", 0.8)
	o._bolgeye_git("yesilkoy", 95.0, 108.6, 0.0, -1.0, false)
