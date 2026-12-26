extends RefCounted
## Zombi kıyafetleri: tek gövde, 54 ayrı kılık. [üst, ikinci renk, alt, ayakkabı, saç rengi, desen, başlık, çanta, saç modeli, en]
## Desenler shaderlar/mz_zombi.gdshader giydir() içinde; bölgelerin yeri varliklar/karakterler/zmaske_*.png.
const L := {
	"oduncu": [Color("#a8372c"), Color("#2b2420"), Color("#3f4a5c"), Color("#4a3524"), Color("#3a2a1c"), 2, "", "", "sac_insaat_e", 1.08],
	"koylu": [Color("#c9b48a"), Color("#7a5a34"), Color("#5b4a38"), Color("#3d2e20"), Color("#6b5a48"), 4, "sapka_ciftci_e", "", "", 1.00],
	"coban": [Color("#8a7a5c"), Color("#d8cdb0"), Color("#4e4436"), Color("#40301f"), Color("#a89c88"), 4, "sapka_ciftci_e", "canta_1", "", 1.00],
	"avci": [Color("#5a6238"), Color("#3f4527"), Color("#4b4a30"), Color("#2e261c"), Color("#3a2a1c"), 9, "", "canta_2", "sac_asker_e", 1.05],
	"ciftciKadin": [Color("#b86a74"), Color("#f0d9c0"), Color("#5a5f78"), Color("#3a2c22"), Color("#4a2e1c"), 10, "sapka_ciftci_k", "", "", 0.95],
	"nine": [Color("#5b4a6a"), Color("#c9b8d0"), Color("#4a3c56"), Color("#2b2622"), Color("#b8b2a8"), 14, "", "", "sac_ciftci_k", 0.98],
	"isAdami": [Color("#2f3440"), Color("#8a2f2c"), Color("#2b2f3a"), Color("#1c1a1a"), Color("#2b2018"), 13, "", "", "sac_doktor_e", 1.00],
	"memur": [Color("#b9bfc6"), Color("#31526e"), Color("#4a4438"), Color("#2a211a"), Color("#5a4a38"), 8, "", "", "sac_doktor_e", 1.02],
	"garson": [Color("#ddd8cc"), Color("#2a2a2e"), Color("#24242a"), Color("#1a1a1c"), Color("#2a1c14"), 7, "", "", "sac_issiz_e", 0.95],
	"asci": [Color("#e6e2d6"), Color("#e6e2d6"), Color("#56606a"), Color("#2a2a2c"), Color("#3a2a20"), 7, "", "", "sac_insaat_e", 1.12],
	"kasap": [Color("#8f959a"), Color("#c9b9b4"), Color("#3b3f4a"), Color("#2c2420"), Color("#2b2018"), 7, "", "", "sac_insaat_e", 1.18],
	"berber": [Color("#6fa3b8"), Color("#e8e4d8"), Color("#33363e"), Color("#241f1c"), Color("#20160f"), 8, "", "", "sac_issiz_e", 0.98],
	"ogrenci": [Color("#3a5a86"), Color("#e8c04a"), Color("#51565e"), Color("#c8c4ba"), Color("#2a1c12"), 5, "", "canta_4", "sac_issiz_e", 0.92],
	"ogrenciKiz": [Color("#7a3a4c"), Color("#e6e0d4"), Color("#6b3040"), Color("#2a2422"), Color("#3c2416"), 14, "", "canta_4", "sac_issiz_k", 0.90],
	"postaci": [Color("#2f5c8c"), Color("#e0b83c"), Color("#26364c"), Color("#241e1a"), Color("#4a3826"), 4, "", "canta_1", "sac_asker_e", 1.00],
	"hemsire": [Color("#9fc4c4"), Color("#e8efee"), Color("#8fb4b6"), Color("#d8d8d4"), Color("#5a3420"), 11, "", "", "sac_doktor_k", 0.93],
	"doktor": [Color("#e2e4e0"), Color("#4f7f8c"), Color("#49525c"), Color("#2c2824"), Color("#3a2a1c"), 13, "", "", "sac_doktor_e", 1.00],
	"hasta": [Color("#a9c0c4"), Color("#7f9aa2"), Color("#a9c0c4"), Color("#8a7a66"), Color("#6a5644"), 11, "", "", "", 0.92],
	"hastaCizgili": [Color("#b8c2cc"), Color("#6f86a4"), Color("#b8c2cc"), Color("#8a7a66"), Color("#4a3a2c"), 1, "", "", "", 0.92],
	"turist": [Color("#d88a3c"), Color("#f2e2b0"), Color("#b9a884"), Color("#8a6a44"), Color("#a8783c"), 10, "", "canta_2", "sac_issiz_e", 1.10],
	"denizci": [Color("#e4e2d8"), Color("#27406a"), Color("#2a3a56"), Color("#201c1a"), Color("#2a1e14"), 1, "", "", "sac_asker_e", 1.02],
	"balikci": [Color("#c98a2c"), Color("#c98a2c"), Color("#6a6a4a"), Color("#4c4a30"), Color("#6a5a48"), 0, "", "", "sac_insaat_e", 1.08],
	"kaptan": [Color("#26324a"), Color("#c9a23c"), Color("#26324a"), Color("#1c1a1a"), Color("#9a948a"), 13, "", "", "sac_insaat_e", 1.06],
	"iscii": [Color("#d8742c"), Color("#4a5866"), Color("#46505c"), Color("#3c2e20"), Color("#2a1e14"), 6, "sapka_insaat_e", "", "", 1.06],
	"isciSari": [Color("#c9b43a"), Color("#5b4a38"), Color("#3f4a5c"), Color("#3c2e20"), Color("#2a1e14"), 6, "sapka_insaat_e", "", "", 1.00],
	"isciKadin": [Color("#d8742c"), Color("#6a5a4a"), Color("#4a5058"), Color("#3c2e20"), Color("#2a1e14"), 6, "sapka_insaat_k", "", "", 0.94],
	"kaynakci": [Color("#5a5248"), Color("#8a6a44"), Color("#4b453c"), Color("#2a2420"), Color("#2a1e14"), 7, "kask_1", "", "", 1.10],
	"tamirci": [Color("#8a9298"), Color("#33507a"), Color("#33507a"), Color("#2a2420"), Color("#2a1e14"), 12, "", "", "sac_insaat_e", 1.05],
	"madenci": [Color("#4a4640"), Color("#c9a23c"), Color("#3b3834"), Color("#2a2420"), Color("#2a1e14"), 12, "kask_2", "", "", 1.05],
	"itfaiyeci": [Color("#8a2c22"), Color("#d8c84a"), Color("#3a3632"), Color("#201c1a"), Color("#2a1e14"), 6, "sapka_itfaiyeci_e", "", "", 1.10],
	"polis": [Color("#26364f"), Color("#c9ccd0"), Color("#232c3c"), Color("#1a1a1c"), Color("#2a1e14"), 4, "", "", "sac_asker_e", 1.06],
	"guvenlik": [Color("#2b2b2f"), Color("#c9a23c"), Color("#2b2b2f"), Color("#1a1a1c"), Color("#2a1e14"), 5, "", "", "sac_asker_e", 1.08],
	"asker": [Color("#59613a"), Color("#3c4428"), Color("#4d5434"), Color("#2a2418"), Color("#2a1e14"), 9, "kask_3", "canta_3", "", 1.05],
	"mahkum": [Color("#c9682c"), Color("#e8e0d0"), Color("#c9682c"), Color("#4a4a4c"), Color("#2a1e14"), 5, "", "", "", 1.00],
	"mahkumCizgili": [Color("#d0cec4"), Color("#3a3c42"), Color("#d0cec4"), Color("#4a4a4c"), Color("#2a1e14"), 1, "", "", "", 0.98],
	"gardiyan": [Color("#4a5a4c"), Color("#c9b46a"), Color("#333c36"), Color("#1c1a18"), Color("#4a3a2c"), 8, "", "", "sac_asker_e", 1.10],
	"gelin": [Color("#ece6dc"), Color("#f6f2ea"), Color("#ece6dc"), Color("#d8d2c8"), Color("#5a3420"), 14, "", "", "sac_issiz_k", 0.92],
	"damat": [Color("#1f1f25"), Color("#d8d4ca"), Color("#1f1f25"), Color("#151517"), Color("#1f1610"), 13, "", "", "sac_doktor_e", 0.98],
	"futbolcuSari": [Color("#d8b42c"), Color("#27406a"), Color("#27406a"), Color("#d8d4ca"), Color("#2a1e14"), 3, "", "", "sac_issiz_e", 1.00],
	"futbolcuKirmizi": [Color("#b8302c"), Color("#e8e4d8"), Color("#e8e4d8"), Color("#2a2a2c"), Color("#2a1e14"), 3, "", "", "sac_issiz_e", 1.00],
	"kosucu": [Color("#3f9c8a"), Color("#e8e4d8"), Color("#2a2f36"), Color("#d86a3c"), Color("#3a2416"), 5, "", "", "sac_doktor_k", 0.90],
	"pijama": [Color("#8a78b4"), Color("#c9bce0"), Color("#8a78b4"), Color("#c0a48c"), Color("#5a4632"), 3, "", "", "", 1.00],
	"rocker": [Color("#1f1f22"), Color("#8a2f2c"), Color("#2f3a50"), Color("#1a1a1a"), Color("#14100c"), 5, "", "", "sac_ciftci_k", 0.95],
	"dede": [Color("#7a6a54"), Color("#b8ab90"), Color("#5c564c"), Color("#352a20"), Color("#c9c4ba"), 4, "", "", "sac_doktor_e", 0.94],
	"kuafor": [Color("#c86a94"), Color("#f0d0dc"), Color("#3a3a44"), Color("#2a2422"), Color("#c8963c"), 0, "", "", "sac_issiz_k", 0.92],
	"plajci": [Color("#d8c49a"), Color("#3f8aa8"), Color("#3f8aa8"), Color("#c49a6c"), Color("#a8783c"), 10, "", "", "sac_issiz_e", 1.12],
	"manav": [Color("#5f8a4a"), Color("#e0d4b4"), Color("#4e4436"), Color("#3a2c20"), Color("#5a4a38"), 7, "", "", "sac_insaat_e", 1.12],
	"terzi": [Color("#6a5a7a"), Color("#e0c88a"), Color("#38343e"), Color("#2a2422"), Color("#6a5a4a"), 4, "", "", "sac_doktor_k", 0.93],
	"sirtcanta": [Color("#b0563a"), Color("#3a3a3e"), Color("#59543f"), Color("#4a3524"), Color("#6a4a2c"), 2, "", "canta_3", "sac_issiz_e", 1.00],
	"evsiz": [Color("#6a6252"), Color("#4a4438"), Color("#4c463c"), Color("#352c24"), Color("#7a6e5e"), 2, "", "canta_2", "sac_ciftci_e", 1.05],
	"imam": [Color("#d8d2c2"), Color("#4a4a48"), Color("#4a4a48"), Color("#2a2420"), Color("#e6e2d8"), 14, "", "", "", 1.00],
	"pazarci": [Color("#b89a3c"), Color("#6a3a2c"), Color("#4a4a52"), Color("#32281e"), Color("#3a2a1c"), 4, "sapka_ciftci_e", "", "", 1.14],
	"labaratuvar": [Color("#dfe3e2"), Color("#8a2f2c"), Color("#3c424a"), Color("#201c1a"), Color("#5a4632"), 13, "", "", "sac_doktor_k", 0.93],
	"bahcivan": [Color("#6f8a4a"), Color("#c9b48a"), Color("#59503c"), Color("#4c5a34"), Color("#6a5a48"), 12, "sapka_ciftci_k", "", "", 1.00]
}
## Bölge -> orada görülen kılıklar (koru: doğa, ada: kıyı...). Yarısı buradan, gerisi herkesten seçilir.
const YER := {
	"sessiz_vadi": ["oduncu", "koylu", "ogrenci", "ogrenciKiz", "memur", "berber", "kasap", "garson", "postaci", "dede", "nine", "terzi", "sirtcanta", "manav"],
	"degirmendere": ["koylu", "ciftciKadin", "oduncu", "coban", "nine", "dede", "bahcivan", "evsiz"],
	"korkuteli": ["isAdami", "memur", "garson", "asci", "berber", "ogrenci", "ogrenciKiz", "kuafor", "postaci", "polis", "gelin", "damat", "manav", "imam", "futbolcuSari", "futbolcuKirmizi"],
	"sarikaya": ["coban", "koylu", "ciftciKadin", "dede", "nine", "evsiz", "sirtcanta"],
	"panematikos": ["hasta", "hastaCizgili", "hemsire", "doktor", "pijama", "nine", "dede", "labaratuvar"],
	"belediye": ["polis", "itfaiyeci", "memur", "isAdami", "guvenlik", "ogrenci", "kosucu", "gelin", "damat", "kuafor", "rocker", "futbolcuSari", "terzi", "pazarci"],
	"fabrika": ["iscii", "isciSari", "isciKadin", "kaynakci", "tamirci", "madenci", "guvenlik", "itfaiyeci"],
	"kurt_deresi": ["avci", "oduncu", "coban", "sirtcanta", "evsiz", "koylu"],
	"sisli_koru": ["avci", "oduncu", "sirtcanta", "ogrenci", "gelin", "evsiz", "bahcivan"],
	"kurtbeli": ["turist", "isAdami", "sirtcanta", "ogrenci", "memur", "kosucu", "asker"],
	"hapishane": ["mahkum", "mahkumCizgili", "gardiyan", "mahkum", "mahkumCizgili"],
	"camlibel": ["sirtcanta", "avci", "oduncu", "turist", "coban", "asker"],
	"burgaz": ["balikci", "denizci", "kaptan", "turist", "plajci", "garson", "asci", "imam", "gelin", "manav"],
	"tesis": ["labaratuvar", "guvenlik", "asker", "doktor"],
	"yesilkoy": ["bahcivan", "koylu", "ciftciKadin", "dede", "manav", "pazarci", "ogrenci"],
	"karanlik_koru": ["asker", "avci", "sirtcanta", "guvenlik"], "yaban_tepe": ["avci", "coban", "sirtcanta", "oduncu"], "sarnic": ["turist", "ogrenci", "madenci", "labaratuvar"],
	"inis": ["avci", "oduncu", "sirtcanta", "coban", "turist"], "ogretici": ["koylu", "oduncu", "coban"],
}
const TURLU := {      # özel türler kendi gövdesinde: rengi değişir, tanınması bozulmaz
	"kosan": [["3a4250", "8a2f2c"], ["5a2c2c", "2a2a2e"], ["2f5a48", "d8d4ca"], ["6a5a2c", "2a2a2e"], ["4a3a5e", "c9bce0"], ["2a2a2e", "c9682c"]],
	"zirhli": [["26282e", "26282e"], ["2c3a52", "20262f"], ["4d5434", "3c4428"], ["4a3a2c", "3a3028"]],
	"zehir": [["c9a22c", "c9a22c"], ["c9682c", "4a4a4c"], ["d8dad4", "8fb4b6"], ["6a7a3c", "4a4a36"]],
}
const TEMEL := {"normal": "normal", "surunen": "normal", "ciglik": "normal"}
static var _sira := {}     # aynı kılık arka arkaya gelmesin
static var _son: Array = []


static func sec(bolge: String) -> String:
	var b := "hapishane" if bolge.begins_with("hapis") else bolge
	var K: Array = YER.get(b, [])
	var ad := ""
	for i in 6:
		ad = str(K[randi() % K.size()]) if not K.is_empty() and randf() < (0.92 if b in ["hapishane", "panematikos", "fabrika", "tesis"] else 0.6) else str(L.keys()[randi() % L.size()])
		if not _son.has(ad):
			break
	_son.append(ad)
	if _son.size() > 5:
		_son.pop_front()
	return ad
