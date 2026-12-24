extends RefCounted
## Tarkan Kaptan: hapishanenin dış kapısında bekler, teknesini onartır, oyuncuyu gece adaya çıkarır.
## _bayrak.tar: 0 tanışılmadı, 1 malzeme bekliyor, 2 tekne hazır · su: su altı kaydı · su_bitti: adaya varıldı
const GEREK := {"odun": 8, "kumas": 4, "civi": 10}
const AD := "TARKAN KAPTAN"
const YER := Vector2(89.5, 122.6)       # hapishane kapısı
const ADA := Vector2(160.9, 86.4)       # Burgaz rıhtımı


static func _acik(o: Node3D) -> bool:
	return int(o.gorev.get("hapishane:kemal.7", 0)) >= 2 or Oturum.hizli


static func gorev(o: Node3D) -> Dictionary:
	var p := [YER.x, YER.y]
	match int(o._bayrak.get("tar", 0)):
		0:
			return {"t": "Kaptanı bul", "h": "Kemal, mahkûmları adaya taşıyan kaptandan söz etti. Hapishanenin dış kapısında bekliyor.", "p": p}
		1:
			var e := eksik(o)
			return {"t": "Tarkan’ın teknesi", "h": "Tekne su alıyor. Eksik: %s." % e if e != "" else "Malzeme tamam. Tarkan Kaptan’a götür.", "p": p}
	return {"t": "Adaya geç", "h": "Tekne hazır. Tarkan Kaptan’la konuş, gece yola çıkın." if not o._bayrak.has("su") else "Kablo hâlâ aşağıda. Tarkan Kaptan’la konuş, kaldığın yerden dal.", "p": p}


static func eksik(o: Node3D) -> String:
	var l: Array = []
	for k in GEREK:
		var n: int = int(GEREK[k]) - int(o.envanter.get(k, 0))
		if n > 0:
			l.append("%d %s" % [n, o.esya_isim(k)])
	return ", ".join(l)


static func konus(o: Node3D, dlg, son: Callable) -> void:
	if o.bolge == "burgaz":
		var ilk: bool = not o._bayrak.has("tar_ada")
		o._bayrak["tar_ada"] = 1
		var l: Array = [[AD, "Yaşıyorsun demek. Sabaha kadar suya baktım."], [AD, "Yedek tekneyi yamadım. Ses çıkarıyor ama yüzüyor."]] if ilk else [[AD, "Tekne burada. Ben de."]]
		dlg.dizi(l, func() -> void:
			dlg.soyle(AD, "Karşıya geçmek istersen götürürüm. Bu sefer dönüşü de var.", [["Hapishaneye dön", func() -> void:
				son.call()
				o._bolgeye_git("hapishane", YER.x - 1.4, YER.y + 0.6, 1.0, 0.0, false)], ["Kalıyorum", son]], son))
		return
	if not _acik(o):
		dlg.dizi([[AD, "Kimseyi beklemiyorum. Kimse de beni beklemesin."], [AD, "İçerideki kapılar açılmadan konuşacak bir şey yok."]], son)
		return
	if o._bayrak.has("su_bitti"):
		dlg.soyle(AD, "Ada yerinde duruyor. Geçelim mi?", [["Adaya geç", func() -> void:
			son.call()
			o._bolgeye_git("burgaz", ADA.x, ADA.y, 1.0, 0.0, false)], ["Sonra", son]], son)
		return
	match int(o._bayrak.get("tar", 0)):
		0:
			dlg.dizi([[AD, "Kemal seni gönderdi. Yüzünden belli, o gence benziyorsun."],
				[AD, "Her gece on kişi götürdüm o adaya. Bir tanesini geri getirmedim."],
				["SEN", "Kardeşim orada."],
				[AD, "Bilirim. Onu ben götürmedim. Yüzerek gitti."]], func() -> void:
				dlg.soyle(AD, "Bir kez olsun birini geri getirmek isterim. Ama tekne su alıyor: 8 odun, 4 kumaş, 10 çivi.", [["Getiririm", func() -> void:
					o._bayrak["tar"] = 1
					o.hud.duyur("Yeni görev", "Tarkan’ın teknesi")
					Ses.cal("gorevYeni", 0.9)
					son.call()], ["Şimdi değil", son]], son))
		1:
			if eksik(o) != "":
				dlg.soyle(AD, "Yamamadan denize çıkmam.\n(Eksik: %s)" % eksik(o), [], son)
				return
			dlg.soyle(AD, "Bu tekne bir sefer daha dayanır. Belki.", [], func() -> void:
				for k in GEREK:
					o.envanter[k] = int(o.envanter[k]) - int(GEREK[k])
					if int(o.envanter[k]) <= 0:
						o.envanter.erase(k)
				o._bayrak["tar"] = 2
				o.xp_ekle(320)
				o.hud.duyur("Görev tamamlandı", "Tarkan’ın teknesi")
				Ses.cal("gorevTamam", 0.9)
				son.call())
		_:
			if o._bayrak.has("su"):
				dlg.soyle(AD, "Tekne dipte, kablo da. Elbise kurudu. Yine inecek misin?", [["Dal", func() -> void:
					son.call()
					o.adaya_gec()], ["Sonra", son]], son)
			else:
				dlg.soyle(AD, "Gece çıkarız, ışık yakmayız. Adada ışığı sönmeyen bir kilise var, ona bakarak gideceğim. Hazır mısın?", [["Yola çık", func() -> void:
					son.call()
					o.adaya_gec()], ["Sonra", son]], son)
