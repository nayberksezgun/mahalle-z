extends Node
## Kahve ile bakkalın arasındaki sokak: köprüden gelen yol buradan belediye meydanına çıkar. İlk geçişte içinde birkaç zombi bekler.
## Zemin: varliklar/vadi_zemin.png · engel: veri/sessiz_vadi_engel.bin (çöp konteyneri 39.5–40.5, 63–64.5)

const ORTA := Vector2(41.2, 62.5)
const ZOMBI := [[41.6, 66.2, ""], [41.3, 62.4, "surunen"], [41.8, 60.0, ""], [43.6, 60.3, ""]]
const ESYA := [["adKonteyner", 40.05, 63.75, PI * 0.5, 0.9], ["dtCop", 39.75, 65.4, PI * 0.5, 1.0], ["dtKoli", 42.25, 63.6, -PI * 0.5, 0.9], ["dtCop", 42.3, 61.9, -PI * 0.5, 0.9]]

var o: Node3D
var _t := 0.0


func kur(oyun: Node3D) -> void:
	o = oyun
	_esya.call_deferred()


func _esya() -> void:
	for e in ESYA:
		if Modeller._meshler_ham.has(e[0]):
			o._tek(e[0], Transform3D(Basis(Vector3.UP, e[3]).scaled(Vector3.ONE * float(e[4])), Vector3(e[1], 0.0, e[2])), Color.WHITE, 0.0, true)


func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0 or o == null:
		return
	_t = 0.4
	if o._bayrak.has("araS") or not o._bayrak.has("brg") or o.ic or Vector2(o.px, o.pz).distance_to(ORTA) > 17.0:
		return
	o._bayrak["araS"] = 1
	for z in ZOMBI:
		var p: Vector2 = o.bosa(z[0], z[1], 0.3, 3.0)
		o.zombi_yon.yarat(p.x, p.y, 3.0, "", "", z[2])
