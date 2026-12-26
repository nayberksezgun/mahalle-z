extends RefCounted
## Dükkânın ne olduğu yazısız anlaşılsın: karalanmış tabelanın yanında asılı piksel resim (kahvede fincan, kasapta et...).
## Modeller: uretim-araclari/simge_model.py (pano 0,96 m, merkezi 0,0; önü +z)
const GLB := "res://varliklar/simge.glb"
## bina modeli: [simge, x, y, z, ölçek] (binanın kendi eksenlerinde)
const YER := {
	"vdKahve": ["Kahve", 1.85, 2.85, 1.85, 1.35], "vdCay": ["Cay", 2.0, 2.85, 1.85, 1.35], "vdKasap": ["Et", 1.85, 2.85, 1.85, 1.35], "vdBakkal": ["Bakkal", 2.05, 2.85, 1.85, 1.35],
	"vdBerber": ["Berber", 2.05, 2.85, 1.85, 1.35], "vdFirin": ["Ekmek", 1.85, 2.85, 1.85, 1.35], "vdElektrik": ["Elektrik", 2.4, 2.85, 1.85, 1.35], "vdManav": ["Manav", 1.85, 2.85, 1.85, 1.35],
	"vdTerzi": ["Terzi", 1.85, 2.85, 1.85, 1.35], "vdKirtasiye": ["Kitap", 2.55, 2.85, 1.85, 1.35],
	"vdHastane": ["Arti", 2.35, 5.75, 1.25, 1.5], "vdItfaiye": ["Alev", 2.35, 5.15, 1.25, 1.5], "vdOtogar": ["Otobus", 2.15, 4.15, 1.25, 1.5],
	"ksDukkan0": ["Berber", 1.15, 2.75, 1.05, 1.25], "ksDukkan1": ["Bakkal", 1.15, 2.75, 1.05, 1.25], "ksDukkan2": ["Nalbur", 1.15, 2.75, 1.05, 1.25], "ksDukkan3": ["Et", 1.15, 2.75, 1.05, 1.25],
	"ksDukkan4": ["Saat", 1.15, 2.75, 1.05, 1.25], "ksDukkan5": ["Seker", 1.15, 2.75, 1.05, 1.25], "ksHal": ["Manav", 3.1, 3.45, 1.2, 1.4], "ksTrafo": ["Elektrik", 1.8, 2.75, 0.45, 1.3],
	"pmKahve": ["Kahve", 2.75, 3.1, 1.95, 1.45], "pmFirin": ["Ekmek", 2.75, 3.1, 1.95, 1.45],
	"adLokanta0": ["Balik", 1.75, 2.7, 1.2, 1.3], "adLokanta1": ["Balik", 1.75, 2.7, 1.2, 1.3], "adLokanta2": ["Balik", 1.75, 2.7, 1.2, 1.3],
	"eczane": ["Arti", 2.3, 2.95, 0.7, 1.3], "karakol": ["Yildiz", 2.55, 2.95, 0.6, 1.3], "okul": ["Kitap", 2.35, 5.05, 0.6, 1.35]}

const EGIK := 0.62      # kamera yukarıdan bakıyor: pano geriye yatık durursa resim basık görünmez


static func kur(o: Node3D) -> void:
	var l: Array = o.veri.get("yer", []).filter(func(y): return YER.has(y[0])).map(func(y): return [y[0], y[1], y[2], y[3], y[4] if y.size() > 4 else 1.0])
	for b in preload("res://kodlar/yeni_bina.gd").liste(o.bolge):
		if b.has("x") and YER.has(b.id):
			l.append([b.id, b.x, b.z, 0.0, 1.0])
	if l.is_empty() or not ResourceLoader.exists(GLB):
		return
	Modeller.glb_ekle(GLB)
	for y in l:
		var s: Array = YER[y[0]]
		var t := Transform3D(Basis(Vector3.UP, float(y[3])).scaled(Vector3.ONE * float(y[4])), Vector3(y[1], 0, y[2]))
		var egri := 0.09 if hash("%s%d" % [y[0], int(y[1])]) % 2 else -0.07      # zinciri gevşemiş, hafif yamuk
		var mi: MeshInstance3D = o._tek("sm" + str(s[0]), t * Transform3D(Basis(Vector3.RIGHT, -EGIK) * Basis(Vector3.BACK, egri).scaled(Vector3.ONE * float(s[4])), Vector3(s[1], s[2], s[3])), Color.WHITE, 0.0, true)
		if mi != null:
			preload("res://kodlar/sehir.gd").pencere(mi)      # arkasında kalınca görüş penceresi açılır
