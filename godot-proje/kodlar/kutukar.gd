extends RefCounted
## Çizili karakterden kutu modeli: web'deki gövde/kafa/kol/bacak ölçüleri aynı, yüzeylere
## varliklar/arayuz/kar içindeki önden/yandan/arkadan çizimler kaplanır.

static var _onbellek := {}


## Dönen: {"tex", "head", "torso", "arm", "leg"}
static func al(cins: String, meslek: String) -> Dictionary:
	var k := cins + "_" + meslek
	if _onbellek.has(k):
		return _onbellek[k]
	var atlas := Image.create(660, 380, false, Image.FORMAT_RGBA8)
	var kutu := []   # her görünüm için figür sınırı
	for v in 3:
		var im: Image = (load("res://varliklar/arayuz/kar/%s_%s_%d.png" % [cins, meslek, v]) as Texture2D).get_image()
		im.convert(Image.FORMAT_RGBA8)
		var dolu: Image = (load("res://varliklar/kartex/%s_%s_%d.png" % [cins, meslek, v]) as Texture2D).get_image()
		dolu.convert(Image.FORMAT_RGBA8)
		atlas.blit_rect(dolu, Rect2i(0, 0, 220, 372), Vector2i(v * 220, 0))
		var x0 := 999
		var x1 := 0
		var y0 := 999
		var y1 := 0
		for y in 372:
			for x in 220:
				if im.get_pixel(x, y).a > 0.5:
					x0 = mini(x0, x)
					x1 = maxi(x1, x)
					y0 = mini(y0, y)
					y1 = maxi(y1, y)
		kutu.append(Rect2(x0 + v * 220, y0, x1 - x0, (y1 - y0) - 10))   # alt 10px: gölge
	var r := {}
	# bölge oranları: [x0, x1, y0, y1] figür kutusuna göre
	var on := {
		"head": [0.25, 0.75, 0.0, 0.21], "torso": [0.20, 0.80, 0.21, 0.535],
		"arm": [0.0, 0.2, 0.24, 0.65], "leg": [0.22, 0.50, 0.535, 1.0],
	}
	var yan := {
		"head": [0.2, 0.8, 0.0, 0.21], "torso": [0.2, 0.8, 0.21, 0.535],
		"arm": [0.3, 0.7, 0.24, 0.65], "leg": [0.2, 0.8, 0.535, 1.0],
	}
	var boy := {
		"head": Vector3(0.34, 0.39, 0.34), "torso": Vector3(0.54, 0.62, 0.33),
		"arm": Vector3(0.19, 0.78, 0.19), "leg": Vector3(0.21, 0.88, 0.24),
	}
	var orijin := {   # kutunun alt-orta noktası (parça yerel koordinatı)
		"head": Vector3(0, 0.0, 0), "torso": Vector3(0, 0.86, 0),
		"arm": Vector3(0, -0.78, 0), "leg": Vector3(0, -0.88, 0),
	}
	var sira := ["head", "torso", "arm", "leg"]
	# üst/alt yüz rengi: figürün kendi renginden küçük bir yama (kenar çizgisinden uzak)
	var yama := [[0.40, 0.60, 0.015, 0.045], [0.28, 0.40, 0.27, 0.31], [0.04, 0.14, 0.28, 0.32], [0.28, 0.40, 0.60, 0.64]]
	for i in 4:
		var f: Array = yama[i]
		var kb0: Rect2 = kutu[0]
		var rc := Rect2(kb0.position.x + kb0.size.x * f[0], kb0.position.y + kb0.size.y * f[2],
			kb0.size.x * (f[1] - f[0]), kb0.size.y * (f[3] - f[2]))
		var tp := 0.0
		var ort := Color(0, 0, 0, 0)
		for yy in range(int(rc.position.y), int(rc.end.y) + 1):
			for xx in range(int(rc.position.x), int(rc.end.x) + 1):
				ort += atlas.get_pixel(xx, yy)
				tp += 1.0
		ort = ort / maxf(tp, 1.0)
		ort = Color(ort.r * 0.6, ort.g * 0.6, ort.b * 0.6, 1.0)   # üst yüz güneşte parlıyor, koyulaştır
		for yy in 8:
			for xx in 8:
				atlas.set_pixel(i * 8 + xx, 373 + yy % 7, ort)
	r["tex"] = ImageTexture.create_from_image(atlas)
	for i in 4:
		r[sira[i]] = _kutu(boy[sira[i]], orijin[sira[i]], kutu, on[sira[i]], yan[sira[i]], i)
	_onbellek[k] = r
	return r


static func _rect(kb: Rect2, o: Array) -> Rect2:
	return Rect2(kb.position.x + kb.size.x * o[0], kb.position.y + kb.size.y * o[2],
		kb.size.x * (o[1] - o[0]), kb.size.y * (o[3] - o[2]))


static func _kutu(boy: Vector3, alt: Vector3, kb: Array, on: Array, yan: Array, blok := 0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hx := boy.x * 0.5
	var hz := boy.z * 0.5
	var y0 := alt.y
	var y1 := alt.y + boy.y
	var rf := _rect(kb[0], on)   # önden
	var rb := _rect(kb[2], on)   # arkadan
	var rs := _rect(kb[1], yan)  # yandan
	var ust := Rect2(blok * 8 + 2, 374, 3, 3)
	var alta := ust
	# yüzler: [normal, 4 köşe (sol-alt, sağ-alt, sağ-üst, sol-üst), uv rect, ayna]
	var yuzler := [
		[Vector3(0, 0, 1), [Vector3(-hx, y0, hz), Vector3(hx, y0, hz), Vector3(hx, y1, hz), Vector3(-hx, y1, hz)], rf, false],
		[Vector3(0, 0, -1), [Vector3(hx, y0, -hz), Vector3(-hx, y0, -hz), Vector3(-hx, y1, -hz), Vector3(hx, y1, -hz)], rb, true],
		[Vector3(1, 0, 0), [Vector3(hx, y0, hz), Vector3(hx, y0, -hz), Vector3(hx, y1, -hz), Vector3(hx, y1, hz)], rs, false],
		[Vector3(-1, 0, 0), [Vector3(-hx, y0, -hz), Vector3(-hx, y0, hz), Vector3(-hx, y1, hz), Vector3(-hx, y1, -hz)], rs, true],
		[Vector3(0, 1, 0), [Vector3(-hx, y1, hz), Vector3(hx, y1, hz), Vector3(hx, y1, -hz), Vector3(-hx, y1, -hz)], ust, false],
		[Vector3(0, -1, 0), [Vector3(-hx, y0, -hz), Vector3(hx, y0, -hz), Vector3(hx, y0, hz), Vector3(-hx, y0, hz)], alta, false],
	]
	var S := Vector2(660, 380)
	for y in yuzler:
		var rc: Rect2 = y[2]
		var u0 := rc.position.x / S.x
		var u1 := rc.end.x / S.x
		var v0 := rc.position.y / S.y
		var v1 := rc.end.y / S.y
		if y[3]:
			var t := u0
			u0 = u1
			u1 = t
		var uv := [Vector2(u0, v1), Vector2(u1, v1), Vector2(u1, v0), Vector2(u0, v0)]
		var c: Array = y[1]
		for i in [0, 1, 2, 0, 2, 3]:
			st.set_color(Color(1, 1, 1, 1))
			st.set_normal(y[0])
			st.set_uv(uv[i])
			st.add_vertex(c[i])
	return st.commit()
