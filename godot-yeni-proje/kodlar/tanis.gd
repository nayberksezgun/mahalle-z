extends RefCounted
## Tanışmadığımız kişinin adı yazmaz: kendisi söyleyene ya da başkası anana kadar "YABANCI", "YAŞLI ADAM" görünür.
## _bayrak.tanV: yeni oyunda açılır (eski kayıtlarda herkes tanıdıktır). _bayrak["tan_<ad>"]: adı biliniyor.

const UNVAN := {"YARALI": "YARALI ADAM", "HURDACI": "HURDACI", "NÖBETÇİ": "NÖBETÇİ", "SAATÇİ": "SAATÇİ", "İTFAİYECİ": "İTFAİYECİ", "ŞOFÖR": "ŞOFÖR",
	"ESKİCİ": "ESKİCİ", "MAHKUM": "MAHKUM", "BEKÇİSİ": "BEKÇİ", "ÇAYCI": "ÇAYCI", "AŞÇI": "AŞÇI", "AVCI": "AVCI", "ÇOBAN": "ÇOBAN", "DEĞİRMENCİ": "DEĞİRMENCİ",
	"MUHTAR": "YAŞLI ADAM", "DR.": "DOKTOR", "KAPTAN": "KAPTAN", "NİNE": "YAŞLI KADIN", "YAŞLI": "YAŞLI ADAM", "REİS": "YABANCI", "ER": "ASKER",
	"SOKAK": "", "USTA": "", "HANIM": "", "AMCA": "", "ÖĞRETMEN": "", "USTABAŞI": "", "TAKSİCİ": "TAKSİCİ", "POSTACI": "POSTACI", "TERZİ": "TERZİ", "TESİSATÇI": "TESİSATÇI", "DEPOCU": "", "İŞÇİ": "", "ÇIRAK": "GENÇ"}
const TARIF := {"yağız": "YABANCI", "mehmet": "YAŞLI ADAM", "cansel": "YAŞLI KADIN", "azra": "KÜÇÜK KIZ", "ali": "GENÇ ADAM", "zeynep": "GENÇ KADIN", "deniz": "GENÇ KADIN", "yusuf": "GENÇ ADAM"}
## Başka yerde adı geçebilecek kişiler (bölgedekilere ek)
const ANILAN := ["yağız", "azra", "cansel", "mehmet", "ali", "zeynep", "talha", "kazım", "sabri", "nuray", "orhan", "nazmi", "sema", "kadir", "salih", "gülay", "hasan", "yusuf", "nevin", "deniz", "bora",
	"kemal", "niyazi", "perihan", "tarkan", "halime", "durmuş", "yıldız", "nafiz", "fikret", "halil", "şükrü"]


static func _kucuk(t: String) -> String:
	return t.replace("I", "ı").replace("İ", "i").to_lower()


static func _oz(ad: String) -> PackedStringArray:      # unvansız ad
	var r: PackedStringArray = []
	for k in ad.split(" ", false):
		if not UNVAN.has(k):
			r.append(k)
	return r


static func anahtar(ad: String) -> String:
	var r := _oz(ad)
	return _kucuk(r[0]) if r.size() > 0 and not "%" in ad else ""


static func bilinir(o: Node, ad: String) -> bool:
	var b = o.get("_bayrak") if o != null else null
	if b == null or not b.has("tanV"):
		return true
	var k := anahtar(ad)
	return k == "" or b.has("tan_" + k)


static func ogren(o: Node, k: String) -> void:
	if k != "":
		o._bayrak["tan_" + k] = 1


## Haritadaki kişi için yazılacak ad
static func gorunen(o: Node, n: Dictionary) -> String:
	var ad := str(n.ad)
	return ad if bilinir(o, ad) else tarif(n)


static func tarif(n: Dictionary) -> String:
	var ad := str(n.ad)
	var k := anahtar(ad)
	if TARIF.has(k):
		return TARIF[k]
	for u in ad.split(" ", false):
		if str(UNVAN.get(u, "")) != "":
			return UNVAN[u]
	return "KADIN" if str(n.get("yuz", "")).ends_with("_k") else "YABANCI"


## Yazıda adı geçen (büyük harfle başlayan tam kelime) kişiler artık biliniyor
static func duydu(o: Node, yazi: String) -> void:
	var b = o.get("_bayrak") if o != null else null
	if b == null or not b.has("tanV") or yazi == "":
		return
	var L: Array = ANILAN.duplicate()
	if o.get("npc_yon") != null and o.npc_yon != null:
		for n in o.npc_yon.liste:
			L.append(anahtar(str(n.ad)))
	for k in L:
		if k != "" and not b.has("tan_" + k) and gecer(yazi, k):
			ogren(o, k)


static func gecer(yazi: String, k: String) -> bool:
	var a: String = ("İ" if k[0] == "i" else ("I" if k[0] == "ı" else k[0].to_upper())) + k.substr(1)
	var i := yazi.find(a)
	while i >= 0:
		var s := yazi.substr(i + a.length(), 1)
		var p := yazi.substr(i - 1, 1) if i > 0 else ""
		if (s == "" or s.to_lower() == s.to_upper()) and (p == "" or p.to_lower() == p.to_upper()):
			return true
		i = yazi.find(a, i + 1)
	return false


static func kisi(o: Node, ad: String) -> Dictionary:
	if o != null and o.get("npc_yon") != null:
		for n in o.npc_yon.liste:
			if str(n.ad) == ad:
				return n
	return {}


## Konuşma satırı açılırken: [kutuda yazacak ad, yazı]. sonra: aynı konuşmanın kalan satırları (adını birazdan söyleyecekse beklenir)
static func satir(o: Node, ad: String, yazi: String, sonra := "") -> Array:
	duydu(o, yazi)
	var n := kisi(o, ad)
	if n.is_empty() or bilinir(o, ad):
		return [ad, yazi]
	var k := anahtar(ad)
	if gecer(sonra, k):
		return [tarif(n), yazi]
	ogren(o, k)
	var oz: PackedStringArray = []
	for q in _oz(ad):
		oz.append(q.left(1) + _kucuk(q.substr(1)))
	return [ad, TranslationServer.translate("Ben %s.") % " ".join(oz) + " " + str(TranslationServer.translate(yazi))]
