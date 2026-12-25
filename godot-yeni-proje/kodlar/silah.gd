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
	"mizrak": ["", "Fırlatılır: uzaktan vurur, yerden geri alırsın."],
	"tabanca": ["", "Gürültülü: uzaktan indirir ama herkesi çağırır."],
	"sapan": ["", "Sessiz: boşa atılan taş zombileri oraya çeker."],
	"ag": ["", "Bağlar: düştüğü yerdeki herkesi tutar."],
	"zipkinAtici": ["", "Sessiz: sesini kimse duymaz."],
	"arbalet2": ["delgec", "Deler geçer: ok arkadaki zombiye de saplanır."],
	"arbalet3": ["delgec", "Deler geçer: ok arka arkaya üç zombiye saplanır."],
	"civiAtar": ["civile", "Çiviler: vurulan zombi yavaşlar."],
	"alevAtar": ["", "Yakar: öndekiler tutuşur, bir süre yanar."],
}


static func tip(id: String) -> String:
	return OZ[id][0] if OZ.has(id) else ""


static func yazi(id: String) -> String:
	return OZ[id][1] if OZ.has(id) else ""
