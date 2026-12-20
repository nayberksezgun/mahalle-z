extends Control
## Açılıştaki piksel helikopter kesiti (web: cutDraw, 90x160 piksellik tuval).

const W := 90.0
const H := 160.0
var T := 0.0
var kareler: Array = []


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for i in 3:
		kareler.append(load("res://varliklar/giris/hr%d.png" % i))


func _process(_dt: float) -> void:
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(size.x / W, size.y / H))
	var n := T / 5.0
	# gökyüzü
	var a := Color("#27374d")
	var b := Color("#8a6d5a")
	var c := Color("#d9a46a")
	for y in int(H):
		var f := (y + 0.5) / H
		var col := a.lerp(b, f / 0.55) if f < 0.55 else b.lerp(c, (f - 0.55) / 0.45)
		draw_rect(Rect2(0, y, W, 1.0), col)
	# bulutlar
	for i in 5:
		var cx := fposmod(fposmod(i * 37 - T * (6 + i * 2), 130.0) + 130.0, 130.0) - 20.0
		var cy := 18.0 + i * 13.0
		draw_rect(Rect2(cx, cy, 24 + i * 4, 3), Color(1, 1, 1, 0.133))
		draw_rect(Rect2(cx + 5, cy - 2, 12, 2), Color(1, 1, 1, 0.133))
	# dağ katmanları
	var katmanlar := [["#6b5a52", 0.55, 78.0, 14.0], ["#4a4a44", 0.8, 92.0, 20.0], ["#2e3a2c", 1.2, 108.0, 26.0], ["#1b2a1c", 1.8, 126.0, 34.0]]
	for L in katmanlar:
		var sp: float = L[1]
		var col2 := Color(L[0])
		for i in int(W):
			var wx := i + T * sp * 7.0
			var y: float = L[2] - L[3] * (0.5 + 0.5 * sin(wx * 0.07 + sp * 3.0)) - 6.0 * sin(wx * 0.19 + sp)
			var fy := floorf(y)
			draw_rect(Rect2(i, fy, 1, H - fy), col2)
	# ağaç sırası
	var kol := Color("#10190f")
	for i in range(0, int(W), 3):
		var wx2 := i + T * 50.0
		var y2 := 148.0 - 6.0 * sin(wx2 * 0.4) - float((i * 7) % 5)
		var fy2 := floorf(y2)
		draw_rect(Rect2(i, fy2, 2, H - fy2), kol)
	# helikopter
	var sc := 1.0 - n * 0.25
	var hx := 45.0 + sin(T * 1.3) * 1.5
	var hy := 64.0 + sin(T * 2.1) * 1.2 - n * 10.0
	var pts := PackedVector2Array()
	for i in 18:
		var ang := TAU * i / 18.0
		pts.append(Vector2(hx + cos(ang) * 12.0 * sc, hy + 34.0 + sin(ang) * 2.0))
	draw_colored_polygon(pts, Color(0, 0, 0, 0.25))
	var w := 64.0 * sc * 0.9
	var h := 40.0 * sc * 0.9
	draw_texture_rect(kareler[int(T * 14.0) % 3], Rect2(hx - w / 2.0, hy - h / 2.0, w, h), false)
