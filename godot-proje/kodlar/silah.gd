extends RefCounted
## Her silahın tek bir özelliği: alet -> [özellik, açıklama]. Etkisi zombi.gd vur() ve oyun.gd _menzilli() içinde.
const OZ := {
	"sopa": ["it", "İter: vurduğun zombi geri savrulur."],
	"beysbol": ["savur", "Savurur: zombi uzağa uçar, çarptığı da sendeler."],
	"levye": ["dusur", "Yere serer: aynı zombiye her 3. vuruş onu yere yıkar."],
	"civili": ["kanat", "Kanatır: açtığı yara 5 saniye can götürür."],
	"kiymik": ["kanat", "Kanatır: açtığı yara 5 saniye can götürür."],
	"tasBalta": ["yar", "Yarar: bir savuruşta bir zombi fazla vurur."],
	"demirBalta": ["yar", "Yarar: bir savuruşta bir zombi fazla vurur."],
	"yanginBalta": ["kir", "Kırar: zırhlıya daha sert vurur, onu da sendeletir."],
	"tasKazma": ["del", "Deler: zırhlıya ve kırana iki kat vurur."],
	"demirKazma": ["del", "Deler: zırhlıya ve kırana iki kat vurur."],
	"balyoz": ["sars", "Sarsar: çevrendeki herkes sendeler."],
	"bicak": ["sessiz", "Sessiz: sesi az duyulur. Fark edilmeden vurursan 5 kat."],
	"nester": ["nokta", "Can alıcı: aynı zombiye her 4. vuruş üç kat."],
	"satir": ["bitir", "Bitirir: canı üçte birin altına düşeni tek vuruşta indirir."],
	"sungu": ["durdur", "Durdurur: dürtülen zombi bir an ilerleyemez."],
	"cekic": ["sersem", "Sersemletir: vurulan kısa süre ısıramaz."],
	"topuz": ["sersem", "Sersemletir: vurulan kısa süre ısıramaz."],
	"corap": ["sasirt", "Şaşırtır: vurulan zombi seni bir an kaybeder."],
	"cop": ["carp", "Çarpar: elektrik yanındaki zombiye de atlar."],
	"ocakBalyoz": ["", "Çevresindeki beş zombiyi birden sersemletir."],
	"tirpan": ["", "Biçer: önündeki dört zombiye birden vurur."],
	"kalkan": ["", "Korur: önden gelen darbenin çoğunu keser."],
	"mizrak": ["", "Yakındakini dürter, uzaktakine fırlatılır. Yerden geri alırsın."],
	"yaba": ["", "Yakındakini dürter, uzağa fırlatılır: iki zombiyi birden deler."],
	"nacak": ["", "Yakında balta gibi iner, uzağa döne döne uçar. Yerden geri alırsın."],
	"bola": ["", "Fırlat: bacağına dolanır, zombi yere serilir ve 4,5 saniye kalkamaz."],
	"kanca": ["", "Uzaktaki zombiyi dibine çeker. İpi sende kalır."],
	"tabanca": ["", "Gürültülü: uzaktan indirir ama herkesi çağırır."],
	"sapan": ["", "Sessiz: boşa atılan taş zombileri oraya çeker."],
	"ag": ["", "Bağlar: düştüğü yerdeki herkesi tutar."],
	"zipkinAtici": ["", "Sessiz: sesini kimse duymaz."],
	"arbalet2": ["delgec", "Deler geçer: ok arkadaki zombiye de saplanır."],
	"arbalet3": ["delgec", "Deler geçer: ok arka arkaya üç zombiye saplanır."],
	"civiAtar": ["civile", "Çiviler: vurulan zombi yavaşlar."],
	"alevAtar": ["", "Yakar: öndekiler tutuşur, bir süre yanar."],
}


## Vuruş hareketi: alet -> [sırayla yapılan hareketler, süre, silahın indiği an (0..1)]  (hareketler karakter.gd VUR)
const HAR := {
	"el": [["yumruk"], 0.32, 0.40], "sopa": [["yan", "yan", "ust", "yan"], 0.42, 0.45], "beysbol": [["yan"], 0.44, 0.45], "civili": [["yan", "yan", "ust", "yan"], 0.42, 0.45],
	"levye": [["ust", "yan"], 0.40, 0.44], "cop": [["yan", "yan", "dur", "yan"], 0.36, 0.44], "bicak": [["dur", "yan", "dur", "yan"], 0.30, 0.42], "nester": [["dur", "yan"], 0.28, 0.42],
	"kiymik": [["yan", "yan", "dur"], 0.30, 0.42], "satir": [["ust", "ust", "yan", "ust"], 0.42, 0.44], "corap": [["yan"], 0.36, 0.44], "topuz": [["ust", "yan"], 0.42, 0.44], "cekic": [["ust"], 0.42, 0.44],
	"tirpan": [["yan"], 0.62, 0.46], "sungu": [["dur"], 0.42, 0.43], "mizrak": [["dur"], 0.42, 0.43],
	"tasBalta": [["ust", "yan"], 0.46, 0.45], "demirBalta": [["ust", "yan"], 0.44, 0.45], "yanginBalta": [["ust", "yan"], 0.46, 0.45], "tasKazma": [["ust"], 0.48, 0.45], "demirKazma": [["ust"], 0.46, 0.45],
	"yaba": [["dur"], 0.44, 0.43], "nacak": [["ust", "yan"], 0.38, 0.44], "bola": [["yan"], 0.36, 0.42], "kanca": [["ust"], 0.40, 0.44],
	"balyoz": [["agir"], 0.70, 0.52], "ocakBalyoz": [["agir"], 0.74, 0.52],
}


static func hareket(id: String, sira: int) -> String:
	var h: Array = HAR.get(id, [["yan"], 0.4, 0.45])[0]
	return h[sira % h.size()]


static func sure(id: String) -> float:
	return HAR.get(id, [0, 0.36, 0])[1]


static func inis(id: String) -> float:
	return HAR.get(id, [0, 0, 0.44])[2]


static func tip(id: String) -> String:
	return OZ[id][0] if OZ.has(id) else ""


static func yazi(id: String) -> String:
	return OZ[id][1] if OZ.has(id) else ""
