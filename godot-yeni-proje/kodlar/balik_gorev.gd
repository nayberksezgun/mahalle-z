extends RefCounted
## Mehmet Çam'ın balık görevi. _bayrak.blk: 0 yok, 1 üç balık tut, 2 pişmiş balık götür, 3 Paşa'yı bekle (gece, nehir), 4 Paşa tutuldu, 5 bitti (blkS 1 saldı, 2 götürdü)
const PASA_SAAT := 0.7


static func b(o) -> int:
	return int(o._bayrak.get("blk", 0))


static func pasa_mi(o) -> bool:
	return b(o) == 3 and o.bolge == "sessiz_vadi" and o._gece() > 0.4 and o.nehir_yon != null and not _golde(o)


static func _golde(o) -> bool:
	var g: Dictionary = o.veri.pond if o.veri.pond else {}
	return not g.is_empty() and Vector2(o.px - g.x, o.pz - g.z).length() < 6.0


static func gorev(o) -> Dictionary:
	match b(o):
		1: return {"n": "Üç balık tut", "h": "Oltayla suyun kenarına git. Nehir, gölet, dere hepsi olur.", "ek": "%d/3" % mini(3, int(o._bayrak.get("blkN", 0)))}
		2: return {"n": "Mehmet Çam’a pişmiş balık götür", "h": "Balığı ateşte pişir, kampa götür.", "ek": ""}
		3: return {"n": "Paşa’yı bekle", "h": "Hava kararınca Sessiz Vadi’deki nehre olta at. Büyük bıyıklı bir yayın.", "ek": "" if o._gece() > 0.4 else "gece"}
		4: return {"n": "Mehmet Çam’a Paşa’yı anlat", "h": "Kampta seni bekliyor.", "ek": ""}
	return {}


static func say(o, n: int) -> void:
	if b(o) != 1:
		return
	o._bayrak["blkN"] = int(o._bayrak.get("blkN", 0)) + n
	if int(o._bayrak.blkN) >= 3:
		o._bayrak["blk"] = 2
		o.hud.duyur("Üç balık tamam", "Birini ateşte pişir, Mehmet Çam’a götür.", 3.0)


static func tutuldu(o) -> void:
	o.get_tree().paused = true
	o._bayrak["blk"] = 4
	Ses.cal("level", 1.0)
	var dlg = o.npc_yon.dlg
	dlg.dizi([["SEN", "Bu… Bu balık değil, kütük."], ["SEN", "Bıyıkları kolum kadar. Sen Paşa’sın, değil mi?"]], func() -> void:
		dlg.soyle("SEN", "Bana bakıyor. Hiç çırpınmıyor.", [
			["Suya bırak", func() -> void:
				o._bayrak["blkS"] = 1
				o.npc_yon._son()
				Ses.cal("adimSu", 1.0)
				o.hud.duyur("Paşa gitti", "21,4 kilo. Kuyruğunu bir kere vurdu, kayboldu.", 3.4)
				o.kaydet()],
			["Çantaya koy", func() -> void:
				o._bayrak["blkS"] = 2
				o.npc_yon._son()
				o.ver("yayin", 6)
				o.hud.duyur("Paşa çantada", "21,4 kilo. Altı parça et çıktı.", 3.4)
				o.kaydet()]], Callable()))


## Mehmet Çam'la konuşma: sırada balık işi varsa true
static func konus(o, ad: String, dlg, bitir: Callable) -> bool:
	match b(o):
		0:
			if int(o._bayrak.get("elf", 0)) < 3:      # önce Azra dönsün
				return false
			dlg.dizi([[ad, "Bu bacakla nehre inemiyorum. En çok ona yanıyorum."], [ad, "Orada bir yayın var. Adını Paşa koydum. On bir yıldır oltamı koparır, on bir yıldır gülerim."],
				[ad, "Al bu oltayı. Önce küçüklerle elini alıştır, üç tane tut. Birini de pişir getir, canım çekti."]], func() -> void:
					if not o.aletler.any(func(t): return int(o.ALETLER[t.id].get("rod", 0)) > 0):
						o.aletler.append({"id": "tasOlta", "dur": float(o.ALETLER["tasOlta"].max)})
					o._bayrak["blk"] = 1
					o.hud.duyur("Yan görev: Üç balık tut", "Oltayı kuşan, suyun kenarında OLTA AT.", 4.0)
					Ses.cal("gorevYeni", 0.9)
					bitir.call())
			return true
		1:
			dlg.soyle(ad, "Balık sabır ister. Şamandıra batınca basılı tut, balığı yeşilin içinde gezdir. İpi hep gergin tutarsan koparır.", [], bitir)
			return true
		2:
			for k in ["pBalik", "pHamsi", "pIstavrit", "pCipura", "pPalamut", "pLufer"]:
				if int(o.envanter.get(k, 0)) > 0:
					o._al(k)
					dlg.dizi([[ad, "Ooh… Kılçığını bile yerim bunun."], [ad, "Şimdi asıl iş. Paşa gece çıkar. Hava kararınca nehre olta at. Çürük bir şey varsa yem yap, sever kerata."], [ad, "Al, bu benim eski kamışım. Ötekini iki dakikada kırar o."]], func() -> void:
						o.aletler.append({"id": "demirOlta", "dur": float(o.ALETLER["demirOlta"].max)})
						o._bayrak["blk"] = 3
						o.xp_ekle(60)
						o.hud.duyur("Yan görev: Paşa’yı bekle", "Gece, Sessiz Vadi’deki nehirde.", 4.0)
						Ses.cal("gorevYeni", 0.9)
						bitir.call())
					return true
			dlg.soyle(ad, "Çiğ yemem ben, kedi miyim? Ateşin başında pişir, öyle getir.", [], bitir)
			return true
		3:
			dlg.soyle(ad, "Gece olmadan çıkmaz. Ay suya vurunca at oltanı.", [], bitir)
			return true
		4:
			var L: Array = [[ad, "Yüzün ıslak. Gördün mü onu?"]]
			if int(o._bayrak.get("blkS", 1)) == 1:
				L += [["SEN", "Yirmi kilodan fazlaydı. Bıraktım."], [ad, "…On bir yıl oldu, tutsam ne yapardım diye hep düşündüm. Ben de bırakırdım."], [ad, "Bu en iyi oltam. Babamdan kaldı. Artık senin."]]
			else:
				L += [["SEN", "Tuttum. Kampa yeter de artar."], [ad, "Demek Paşa’yı yiyeceğiz… Çocuklar doysun, helal olsun."], [ad, "Nehir bundan sonra biraz sessiz olacak. Al, bu olta babamdan kalma. Artık senin."]]
			dlg.dizi(L, func() -> void:
				o.aletler.append({"id": "celikOlta", "dur": float(o.ALETLER["celikOlta"].max)})
				o._bayrak["blk"] = 5
				o.xp_ekle(200)
				o.hud.duyur("Çelik Olta aldın", "Mehmet Çam’ın babasından kalma.", 3.6)
				Ses.cal("gorevTamam", 0.9)
				o.kaydet()
				bitir.call())
			return true
	return false
