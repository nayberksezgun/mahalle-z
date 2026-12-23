extends RefCounted
## Bölgelerin kendi havası. g: güneş çarpanı, a: ortam ışığı çarpanı, s: sis rengi (gündüz), k: sis renginin payı,
## y: sis yoğunluğu (0 = eskisi gibi), p: havada uçuşan [tür, adet]
const B := {
	"sisli_koru": {"g": Vector3(0.74, 0.80, 0.86), "a": Vector3(1.02, 1.08, 1.12), "s": Vector3(0.50, 0.55, 0.57), "k": 0.85, "y": 1.35, "p": ["yaprak", 6]},
	"karanlik_koru": {"g": Vector3(0.62, 0.72, 0.66), "a": Vector3(0.78, 0.90, 0.84), "s": Vector3(0.12, 0.17, 0.15), "k": 0.75, "y": 0.75, "p": ["polen", 10]},
	"kurt_deresi": {"g": Vector3(0.86, 0.94, 1.06), "a": Vector3(0.94, 1.02, 1.14), "s": Vector3(0.40, 0.47, 0.55), "k": 0.6, "y": 0.45, "p": ["yaprak", 8]},
	"fabrika": {"g": Vector3(0.94, 0.80, 0.68), "a": Vector3(0.98, 0.92, 0.88), "s": Vector3(0.34, 0.28, 0.24), "k": 0.75, "y": 0.55, "p": ["kul", 120]},
	"panematikos": {"g": Vector3(0.92, 0.96, 0.78), "a": Vector3(0.98, 1.05, 0.90), "s": Vector3(0.40, 0.44, 0.32), "k": 0.65, "y": 0.50, "p": ["kagit", 7]},
	"burgaz": {"g": Vector3(1.04, 1.04, 1.02), "a": Vector3(0.98, 1.04, 1.12), "s": Vector3(0.50, 0.58, 0.64), "k": 0.7, "y": 0.50, "p": ["kagit", 5]},
	"korkuteli": {"g": Vector3(1.05, 0.96, 0.84), "a": Vector3(1.02, 0.98, 0.92), "s": Vector3(0.44, 0.38, 0.30), "k": 0.6, "y": 0.30, "p": ["toz", 34]},
	"belediye": {"g": Vector3(0.96, 0.96, 0.98), "a": Vector3(1.0, 1.0, 1.04), "s": Vector3(0.36, 0.37, 0.39), "k": 0.5, "y": 0.25, "p": ["kagit", 9]},
	"hapishane": {"g": Vector3(0.84, 0.90, 0.98), "a": Vector3(0.92, 0.98, 1.06), "s": Vector3(0.33, 0.37, 0.41), "k": 0.65, "y": 0.45, "p": ["kagit", 5]},
	"camlibel": {"g": Vector3(0.98, 1.02, 0.94), "a": Vector3(0.96, 1.05, 1.0), "s": Vector3(0.36, 0.43, 0.40), "k": 0.55, "y": 0.25, "p": ["polen", 12]},
	"yaban_tepe": {"g": Vector3(1.12, 0.98, 0.76), "a": Vector3(1.03, 0.98, 0.90), "s": Vector3(0.50, 0.42, 0.29), "k": 0.6, "y": 0.20, "p": ["polen", 12]},
	"yesilkoy": {"g": Vector3(1.05, 1.05, 0.92), "a": Vector3(1.02, 1.06, 0.98), "s": Vector3(0.44, 0.49, 0.42), "k": 0.5, "y": 0.10, "p": ["polen", 14]},
	"degirmendere": {"g": Vector3(0.90, 1.0, 0.92), "a": Vector3(0.96, 1.07, 1.02), "s": Vector3(0.42, 0.50, 0.46), "k": 0.65, "y": 0.70, "p": ["yaprak", 8]},
	"sarikaya": {"g": Vector3(1.14, 0.95, 0.68), "a": Vector3(1.05, 0.97, 0.84), "s": Vector3(0.55, 0.43, 0.26), "k": 0.75, "y": 0.50, "p": ["toz", 70]},
	"sarnic": {"g": Vector3(0.82, 0.96, 0.96), "a": Vector3(0.92, 1.06, 1.08), "s": Vector3(0.33, 0.44, 0.45), "k": 0.7, "y": 0.60, "p": ["kagit", 4]},
	"sessiz_vadi": {"g": Vector3(1, 1, 1), "a": Vector3(1, 1, 1), "s": Vector3(0.33, 0.34, 0.31), "k": 0.0, "y": 0.0, "p": ["yaprak", 7]},
}
## bölgenin ağaç tonları: her ağaç yerine göre birini alır (aynı model, başka renk)
const AGAC := {
	"sisli_koru": [Color(1.05, 1.05, 1.25), Color(1.10, 1.0, 1.10), Color(1.0, 0.92, 1.20)],
	"karanlik_koru": [Color(1.0, 0.72, 1.15), Color(1.05, 0.80, 1.0), Color(1.0, 0.62, 1.10)],
	"kurt_deresi": [Color(1.0, 1.05, 1.55), Color(1.05, 1.10, 1.35), Color(1.10, 1.05, 1.05)],
	"fabrika": [Color(1.75, 0.82, 1.05), Color(1.50, 0.85, 1.05), Color(1.25, 0.88, 1.10)],
	"panematikos": [Color(1.55, 1.05, 0.90), Color(1.25, 1.02, 0.92), Color(1.05, 1.0, 1.0)],
	"korkuteli": [Color(1.70, 1.02, 0.92), Color(1.30, 1.05, 0.95), Color(1.08, 1.0, 1.0)],
	"hapishane": [Color(1.15, 0.90, 1.20), Color(1.35, 0.90, 1.05), Color(1.02, 0.85, 1.15)],
	"camlibel": [Color(1.0, 1.15, 1.10), Color(1.0, 1.0, 1.0), Color(1.05, 1.08, 1.0)],
	"yaban_tepe": [Color(1.85, 1.15, 0.85), Color(1.60, 1.12, 0.90), Color(1.25, 1.10, 0.95)],
	"yesilkoy": [Color(1.55, 1.25, 0.95), Color(1.25, 1.22, 1.0), Color(1.10, 1.10, 1.0)],
	"degirmendere": [Color(1.20, 1.30, 1.0), Color(1.02, 1.15, 1.15), Color(1.45, 1.22, 0.95)],
	"sarikaya": [Color(2.25, 1.25, 0.85), Color(2.45, 1.02, 0.85), Color(1.75, 1.15, 0.90)],
	"burgaz": [Color(1.25, 1.12, 1.05), Color(1.0, 1.08, 1.20), Color(1.05, 1.0, 1.0)],
	"belediye": [Color(1.45, 1.05, 0.95), Color(1.05, 1.0, 1.0), Color(1.20, 1.08, 1.0)],
	"sarnic": [Color(1.0, 1.12, 1.40), Color(1.05, 1.08, 1.20), Color(1.0, 1.0, 1.30)],
	"sessiz_vadi": [Color(1, 1, 1), Color(1.20, 1.06, 0.98), Color(1.0, 1.04, 1.10)],
}


static func agac_tonu(bolge: String, x: float, z: float) -> Color:
	var L: Array = AGAC.get(bolge, [])
	if L.is_empty():
		return Color.WHITE
	return L[absi(int(x * 3.7) * 13 + int(z * 4.3) * 29) % L.size()]


## uçuşan şeyler: [boy, renk, ömür, yön, saçılma, en az hız, en çok hız, yerçekimi, yükseklik, yayılma]
const UCUS := {
	"kagit": [Vector3(0.17, 0.006, 0.22), Color(0.80, 0.78, 0.70), 7.0, Vector3(1, 0.06, 0.25), 14.0, 0.7, 2.3, -0.05, 0.65, 0.5],
	"yaprak": [Vector3(0.09, 0.006, 0.13), Color(0.52, 0.34, 0.14), 7.0, Vector3(1, 0.0, 0.25), 18.0, 0.5, 1.8, -0.12, 1.4, 1.1],
	"kul": [Vector3(0.10, 0.02, 0.10), Color(0.80, 0.78, 0.76), 7.0, Vector3(0.5, -1, 0.15), 22.0, 0.35, 0.8, 0.0, 4.2, 1.2],
	"toz": [Vector3(0.07, 0.03, 0.07), Color(0.78, 0.64, 0.42), 4.5, Vector3(1, 0.03, 0.2), 8.0, 2.4, 4.6, 0.0, 0.9, 0.8],
	"polen": [Vector3(0.035, 0.035, 0.035), Color(0.92, 0.90, 0.66), 8.0, Vector3(0.6, 0.15, 0.2), 80.0, 0.08, 0.35, 0.0, 1.3, 1.0],
}


static func al(bolge: String) -> Dictionary:
	return B.get("hapishane" if bolge.begins_with("hapis") else bolge, B.sessiz_vadi)
