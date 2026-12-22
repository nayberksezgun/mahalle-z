extends Node
## Küçük iniş alanı (20x20): zombi dalgası, ilk balta, Sessiz Vadi'ye dönüşü olmayan patika.

const BALTALAR := ["tasBalta", "demirBalta", "yanginBalta"]
var o: Node3D
var _t := 0.0
var _cikti := false
var _uyari := 0.0
var _durum := -1


func kur(oyun: Node3D) -> void:
	o = oyun


func _balta() -> bool:
	return BALTALAR.any(func(id): return o._alet_var(id))


func gorev() -> Dictionary:
	if not o._bayrak.has("inisDalga"):
		return {"t": "Dalgayı durdur", "h": "Rotor sesine gelen zombileri temizle."}
	if not _balta():
		return {"t": "Taş Balta yap", "h": "Yerden 3 dal, 2 taş topla; çantadan üret."}
	return {"t": "Kuzeydeki patikaya yürü", "h": "Vadiye iniyorsun. Geri dönüş yok."}


func _dalga() -> void:
	_cikti = true
	for p in [Vector2(2, 2.5), Vector2(18, 2.5), Vector2(1.8, 9), Vector2(18.2, 8), Vector2(2, 18), Vector2(18, 18), Vector2(6, 2)]:
		var q: Dictionary = o.zombi_yon.yarat(p.x, p.y, 5.0)
		q["ch"] = true
	o.ipucu("Rotor sesi onları uyandırdı. Geliyorlar!")


func kare(dt: float) -> void:
	if o.bolge != "inis" or o.olu or o.get_tree().paused:
		return
	if not o._bayrak.has("inisDalga"):
		if o.can < o.can_max() * 0.28:
			o.can = o.can_max() * 0.28
		_t += dt
		if not _cikti and _t > 8.0:
			_dalga()
		elif _cikti and o.zombi_yon.liste.is_empty():
			o._bayrak["inisDalga"] = 1
			o.hud.duyur("Dalga bitti", "Şimdi kendine bir Taş Balta yap.", 3.6)
			o.kaydet()
	var d := (1 if o._bayrak.has("inisDalga") else 0) + (2 if _balta() else 0)
	if d != _durum:
		_durum = d
		o.dg_goster()
	_uyari -= dt
	if o.pz < 1.7 and absf(o.px - 10.0) < 1.8:
		if o._bayrak.has("inisDalga") and _balta():
			o._bayrak["inisBit"] = 1
			o.call_deferred("_bolgeye_git", "sessiz_vadi", 0.0, 0.0, 0.0, -1.0, true)
		else:
			o.pz = 1.7
			if _uyari <= 0.0:
				_uyari = 2.5
				o.ipucu("Önce zombileri temizle." if not o._bayrak.has("inisDalga") else "Önce Taş Balta yap.")
