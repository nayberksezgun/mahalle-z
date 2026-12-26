extends Node
## Kamp dersi: Ali sapanı, Yağız ağ ile kapağı öğretir. Yalnız Sessiz Vadi.
## _bayrak.sil: 0 yok, 1 sapan yap, 2 tenekeleri vur, 3 Yağız'la konuş, 4 ağ + kapak, 5 bitti. silT vurulan tenekeler (bit), silA/silK ağ ve kapak denendi, silS "şimdi olmaz"

var o: Node3D
var hedefler: Array = []   # {x, z, d (teneke düğümü), i}
var _zt := 0.0
var _canli: Array = []


func kur(oyun: Node3D) -> void:
	o = oyun
	if o.bolge == "sessiz_vadi" and _s() == 2:
		_diz()


func _s() -> int:
	return int(o._bayrak.get("sil", 0))


func _acik() -> bool:
	return o.bolge == "sessiz_vadi" and int(o._bayrak.get("cem", 0)) == 1


func gorev() -> Dictionary:
	if not _acik():
		return {}
	match _s():
		0:
			return {} if o._bayrak.has("silS") else {"t": "Ali’yle konuş", "h": "Sana mermisiz dövüşmeyi göstermek istiyor. Kampta."}
		1:
			return {"t": "Sapan yap", "h": "Malzemesi çantanda. Çantayı aç, Üret bölümünden Sapan’ı yap."}
		2:
			return {"t": "Tenekeleri vur (%d/3)" % _vurulan(), "h": "Ali kampın güneyine üç teneke dizdi. Sapanı eline al, tenekeye dön, vur. Taş yerden toplanır."}
		3:
			return {"t": "Yağız’la konuş", "h": "Kampta. Sana iki şey daha gösterecek."}
		4:
			var k: Array = []
			if not o._bayrak.has("silA"):
				k.append("Serpme Ağ’ı bir zombinin üstüne at")
			if not o._bayrak.has("silK"):
				k.append("Tencere Kapağı elindeyken zombiye dönük dur, darbeyi karşıla")
			return {"t": "Ağı ve kapağı dene (%d/2)" % (2 - k.size()), "h": "Güney kapısının önünde. " + ". ".join(k) + "."}
	return {}


func _gec(s: int, t: String, h: String) -> void:
	o._bayrak["sil"] = s
	o.hud.duyur(t, h, 4.6)
	o.dg_goster()
	o.kaydet()


## Ali'nin konuşması; ders sırası değilse false döner ve takas menüsü açılır
func ali(dlg, bitir: Callable) -> bool:
	if not _acik():
		return false
	if _s() == 0:
		dlg.soyle("ALİ", "Dur, gitme! Tabancanın sesini bütün vadi duyuyor. Sana sessiz olanı göstereyim mi?", [
			["Göster bakalım.", func() -> void:
				var var_mi: bool = o._alet_var("sapan")
				if not var_mi:
					for m in [["dal", 2], ["deri", 1], ["ip", 1]]:
						o.ver(m[0], m[1], o.px, o.pz)
				o.ver("tas", 12, o.px, o.pz)
				dlg.dizi([["ALİ", "Abim öğretti: iki dal, bir parça deri, biraz ip. Bunlar bende vardı, al. Taşı da ben topladım."], ["ALİ", "Sen yap, ben tenekeleri dizeyim. Üçünü de vurursan ustasın."]], func() -> void:
					_gec(1, "Görev: Sapan yap", "Malzemesi çantanda. Çantayı aç, Üret bölümünden yap.")
					bitir.call())],
			["Şimdi olmaz.", func() -> void:
				o._bayrak["silS"] = 1
				dlg.soyle("ALİ", "Peki… Fikrini değiştirirsen buradayım.", [], func() -> void:
					o.dg_goster()
					bitir.call())],
			["Takas yap", func() -> void: o.kamp_yon._takas()],
		], bitir)
		return true
	return false


func murat(ad: String, dlg, bitir: Callable) -> bool:
	if not _acik():
		return false
	if _s() == 3:
		dlg.dizi([[ad, "Tenekelerin sesi buraya kadar geldi. Ali seni usta ilan etti bile."], [ad, "Al bakalım: kapak Zeynep’in kazanından, ağ da nehirdeki balıkçılardan kalma."], [ad, "Kapak elindeyken yüzün zombiye dönük olsun, darbe kapağa iner. Ağı üstlerine at; çırpınırken ya vur ya kaç."], [ad, "Güney kapısının önünde dolaşanlar var. Orada dene, nöbetçi arkanda."]], func() -> void:
			_ver_eksik()
			_gec(4, "Görev: Ağı ve kapağı dene", "Güney kapısının önündeki zombilerde ikisini de kullan.")
			bitir.call())
		return true
	if _s() == 4 and _ver_eksik():
		dlg.soyle(ad, "Elindeki bitmiş, al yenisini. Acele etme, önce ağı at.", [], bitir)
		return true
	return false


func _ver_eksik() -> bool:
	var v := false
	for a in [["ag", "silA"], ["kalkan", "silK"]]:
		if not o._bayrak.has(a[1]) and not o._alet_var(a[0]):
			o.aletler.append({"id": a[0], "dur": float(o.ALETLER[a[0]].max)})
			v = true
	return v


# ------------------------------------------------------------ tenekeler
func _vurulan() -> int:
	var b := int(o._bayrak.get("silT", 0))
	return (b & 1) + (b >> 1 & 1) + (b >> 2 & 1)


func _diz() -> void:
	if not hedefler.is_empty():
		return
	var yer: Array = []
	for z in [124.5, 123.5, 125.5, 122.5]:   # kampın güneyinde yan yana üç boş yer
		yer.clear()
		var x := 54.0
		while x < 64.0 and yer.size() < 3:
			if o.bos_mu(x, z, 0.35) and o.bos_mu(x, z - 1.2, 0.3) and o.bos_mu(x, z - 2.4, 0.3):
				yer.append(Vector2(x, z))
				x += 1.0
			x += 0.4
		if yer.size() == 3:
			break
	for i in yer.size():
		var kok := Node3D.new()
		kok.position = Vector3(yer[i].x, 0, yer[i].y)
		o.add_child(kok)
		var a := MeshInstance3D.new()
		a.mesh = Modeller.mesh("hedefKutuk")
		kok.add_child(a)
		Modeller.golge_ek(a, "hedefKutuk")
		var t := MeshInstance3D.new()
		t.mesh = Modeller.mesh("hedefTeneke")
		t.position.y = 0.6
		kok.add_child(t)
		var vurulmus := int(o._bayrak.get("silT", 0)) >> i & 1 == 1
		t.visible = not vurulmus
		hedefler.append({"x": yer[i].x, "z": yer[i].y, "d": t, "kok": kok, "v": vurulmus, "i": i})


## Sapanın önündeki en yakın teneke; yoksa null
func hedef(rng: float, koni: float):
	var best = null
	var bd := rng
	for h in hedefler:
		if h.v:
			continue
		var v := Vector2(h.x - o.px, h.z - o.pz)
		var d := v.length()
		if d < 0.3 or d > bd or (v.x * o.fx + v.y * o.fz) / d < koni:
			continue
		best = h
		bd = d
	if best != null:
		o.fx = (best.x - o.px) / bd
		o.fz = (best.z - o.pz) / bd
	return best


func vuruldu(h: Dictionary) -> void:
	if h.v:
		return
	h.v = true
	o._bayrak["silT"] = int(o._bayrak.get("silT", 0)) | (1 << int(h.i))
	var yon := Vector3(o.fx, 0, o.fz)
	var t: Node3D = h.d
	get_tree().create_timer(0.2).timeout.connect(func() -> void:
		if not is_instance_valid(t):
			return
		Ses.cal("teneke", 0.9)
		var tw := t.create_tween()
		tw.set_parallel(true)
		tw.tween_property(t, "position", yon * 0.9 + Vector3(0, 1.1, 0), 0.2)
		tw.tween_property(t, "rotation:x", 5.0, 0.42)
		tw.chain().tween_property(t, "position", yon * 1.5 + Vector3(0, 0.08, 0), 0.22))
	o.hud.yukselen(h.x, h.z, "TENEKE %d/3" % _vurulan(), Color("#ffd24a"), 2.0)
	o.dg_goster()
	if _vurulan() >= 3:
		o.xp_ekle(30)
		_gec(3, "Üçü de devrildi", "Yağız’la konuş, sana iki şey daha gösterecek.")


# ------------------------------------------------------------ ağ ve kapak
func denendi(ne: String) -> void:
	if _s() != 4 or o._bayrak.has(ne):
		return
	o._bayrak[ne] = 1
	if o._bayrak.has("silA") and o._bayrak.has("silK"):
		o.xp_ekle(60)
		o.ver("ip", 3, o.px, o.pz)
		Ses.cal("level", 0.9)
		_gec(5, "Mermisiz de olur", "Sapan, ağ, kapak. Bitince çantadan yenisini yapabilirsin.")
	else:
		o.ipucu("Ağ tuttu. Şimdi Tencere Kapağı’nı eline al, darbeyi karşıla." if ne == "silA" else "Kapak darbeyi kesti. Şimdi Serpme Ağ’ı at.")
		o.dg_goster()


func kare(dt: float) -> void:
	if o.bolge != "sessiz_vadi" or o.olu:
		return
	var s := _s()
	if s == 1:
		if o._alet_var("sapan"):
			_diz()
			_gec(2, "Görev: Tenekeleri vur", "Kampın güneyinde üç teneke var. Sapanı eline al, tenekeye dön ve vur.")
	elif s == 4 and not o.ic:
		_zt -= dt
		if _zt <= 0.0:
			_zt = 5.0
			_canli = _canli.filter(func(q): return o.zombi_yon.liste.has(q))
			if _canli.is_empty() and Vector2(o.px - 66.0, o.pz - 130.0).length() < 16.0:   # nöbetçi indirirse yenisi gelir
				for i in 2:
					for k in 60:
						var a := randf_range(0.15, PI - 0.15)
						var r := randf_range(6.5, 12.0)
						var x := 66.0 + cos(a) * r
						var z := 128.5 + sin(a) * r
						if o.bos_mu(x, z, 0.35) and o._acik_alan(x, z) and Vector2(x - o.px, z - o.pz).length() > 4.5:
							var q: Dictionary = o.zombi_yon.yarat(x, z, 4.0)
							q["ch"] = true
							q["ders"] = 1   # nöbetçi bunları bize bırakır
							_canli.append(q)
							break
	elif s >= 5 and not hedefler.is_empty() and Vector2(o.px - 60.0, o.pz - 124.0).length() > 30.0:
		for h in hedefler:
			h.kok.queue_free()
		hedefler.clear()
