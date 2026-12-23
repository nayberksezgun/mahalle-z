extends Node
## Kamp hikayesi (web: campTalk / elfTick / elifPlace / aliTalk / zeyTalk). Yalnız Sessiz Vadi.
## Durum _bayrak: elf (1 ara, 2 yanımda, 3 kampta), elfH, cmp (1 tanıyor, 2 tanımıyor), cem, mZip, mh, tst, zq, zqD, zsD

const KARAKTER := preload("res://kodlar/karakter.gd")
const ELFH := ["Elif uçak enkazının oralara gitmiştir. “Büyük adam geri gelecek” diye hep oraya bakar.", "Küçük ayak izlerini izle, Elif’inkiler. Büyük ve derin olanlar zombinin, onları takip etme!", "Elif enkazın gölgesinde saklanmayı çok sever. Yaklaşırken yüksek sesle bağırma, korkar."]
const MLN := ["Nöbet bende, rahat ol.", "Geceleri etraf çok sessiz oluyor. Sessizlik kötü.", "Zombi görünce önce ben bağırırım."]
const ZLN := ["Kolum hâlâ ağrıyor ama… yaşıyoruz, değil mi?", "Dün gece çok korktum. Çocuklar uyuyamadı.", "Biraz su var mı? Yok mu? Neyse…"]
const ALN := ["Ben büyüyünce asker olacağım!", "Kara Bayrak’ı gördüm, korkmadım. Biraz korktum.", "Bu ateş sönmesin, tamam mı?"]
const PFISH := ["pBalik", "pHamsi", "pIstavrit", "pCipura", "pPalamut", "pLufer"]
const FISH := ["balik", "hamsi", "istavrit", "cipura", "palamut", "lufer"]
const TRADE := [
	{"g": {"odun": 3}, "t": {"konserve": 1}}, {"g": {"tas": 4}, "t": {"su": 1}},
	{"g": {"fish": 2}, "t": {"bandaj": 1}}, {"g": {"sebze": 3}, "t": {"konserve": 2}},
	{"g": {"dal": 5}, "t": {"civi": 2}}, {"g": {"kumas": 3}, "t": {"bandaj": 1}},
	{"g": {"yumurta": 3}, "t": {"su": 2}}, {"g": {"odun": 4}, "t": {"kumas": 2}},
]
const ZQ := [
	{"n": "3 bandaj", "g": {"bandaj": 3}, "r": {"bakir": 1}, "r2": {"zipkin": 5}, "x": 40, "say": "Yaralılarımız çok, bandajımız bitti. 3 bandaj getirebilir misin?"},
	{"n": "4 pişmiş balık", "g": {"pfish": 4}, "r": {"zipkin": 6}, "r2": {"zipkin": 6}, "x": 40, "say": "Çocuklar günlerdir aç. Pişmiş 4 balık getirebilir misin?"},
	{"n": "6 demir", "g": {"demir": 6}, "r": {"disli": 1}, "r2": {"demir": 2, "civi": 4}, "x": 45, "say": "Kampın savunması zayıf, kapıyı sağlamlaştırmak istiyoruz. 6 demir lazım."},
	{"n": "5 sebze", "g": {"sebze": 5}, "r": {"ilkYardim": 1}, "r2": {"bandaj": 3}, "x": 40, "say": "Taze bir şey yemeyeli günler oldu. 5 sebze bulabilir misin?"},
	{"n": "6 kalas", "g": {"kalas": 6}, "r": {"celik": 1}, "r2": {"demir": 3}, "x": 45, "say": "Nöbet kulesi çürümüş, yenisini yapacağız. 6 kalas lazım."},
	{"n": "4 deri", "g": {"deri": 4}, "r": {"bakir": 1, "zipkin": 3}, "r2": {"mermi": 2, "zipkin": 4}, "x": 50, "say": "Cemal Amca’nın ayakkabısı parçalandı. 4 deri bulabilir misin?"},
]

var o: Node3D
var var_mi := false
var elif_n: Dictionary = {}
var elif_k: Node3D
var elif_g: MeshInstance3D
var elif_x := 0.0
var elif_z := 0.0
var iz_kok: Node3D
var zombi_cikti := false


func kur(oyun: Node3D) -> void:
	o = oyun
	if o.bolge != "sessiz_vadi":
		return
	var_mi = true
	if not o._bayrak.has("elf"):
		# Elif görevi hatayla atlanmış kayıt: köprüyü geçtiyse bulunmuş say, yoksa görev baştan gelsin
		var ileri: bool = ["brg", "atlas", "rec1"].any(func(k): return o._bayrak.has(k))
		o._bayrak["elf"] = 3 if ileri else 1
		if ileri:
			o._bayrak["elfH"] = 1
			o._bayrak["ms"] = 6
	_elif_kur()


func _b(k: String, v := 0) -> int:
	return int(o._bayrak.get(k, v))


func _npc(id: String) -> Dictionary:
	for n in o.npc_yon.liste:
		if n.id == id:
			return n
	return {}


# ------------------------------------------------------------ Elif
func _elif_kur() -> void:
	var e := _b("elf")
	var cx := 60.0
	var cz := 115.0
	var hx := 47.2
	var hz := 107.2
	for c in [[1.2, -3.9], [-1.6, -3.9], [3.2, -2.4], [-5.0, -2.4], [-3.0, 3.6], [3.0, 3.2]]:
		if o.bos_mu(45.98 + c[0], 111.12 + c[1], 0.3):
			hx = 45.98 + c[0]
			hz = 111.12 + c[1]
			break
	if e == 3:
		elif_x = cx - 0.3
		elif_z = cz + 2.4
	elif e == 2:
		elif_x = o.px - 1.5
		elif_z = o.pz + 1.5
	else:
		elif_x = hx
		elif_z = hz
	elif_k = KARAKTER.new()
	o.add_child(elif_k)
	elif_k.kur("f", "zey")
	elif_k.scale = Vector3.ONE * 0.62
	elif_g = MeshInstance3D.new()
	elif_g.mesh = Modeller._meshler_ham.get("shadow")
	elif_g.material_override = o._golge_mat(0.35)
	o.add_child(elif_g)
	elif_k.position = Vector3(elif_x, 0, elif_z)
	elif_g.position = Vector3(elif_x, 0, elif_z)
	elif_g.scale = Vector3.ONE * 0.62
	elif_n = {"id": "elif", "ad": "ELİF", "x": elif_x, "z": elif_z, "yaw": 0.0, "node": elif_k, "golge": elif_g, "ln": [], "kamp": true, "gorlar": []}
	elif_k.visible = e != 1
	elif_g.visible = e != 1
	if e >= 2:
		o.npc_yon.liste.append(elif_n)
	_iz_ciz()


func _iz_ciz() -> void:
	if iz_kok != null:
		iz_kok.queue_free()
		iz_kok = null
	if not (_b("elf") == 1 and _b("elfH") == 1):
		return
	iz_kok = Node3D.new()
	o.add_child(iz_kok)
	var m1 := StandardMaterial3D.new()
	m1.albedo_color = Color("#2a2218")
	m1.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var m2 := StandardMaterial3D.new()
	m2.albedo_color = Color("#3a1a14")
	m2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var s0 := Vector2(50.0, 109.0)
	var e1 := Vector2(elif_x, elif_z)
	var e2 := Vector2(36.0, 129.0)
	for tr in [[e1, 0.5, m1, 0.0], [e2, 0.5, m2, 1.0]]:
		var ex: Vector2 = tr[0]
		var L := s0.distance_to(ex)
		var n := int(L / 0.85)
		var dir := (ex - s0).normalized()
		var nor := Vector2(-dir.y, dir.x)
		for i in range(int(n * (0.3 if tr[3] > 0.0 else 0.0)), n):
			var t := float(i) / n
			var sw := sin(t * 9.0) * 1.6 * minf(1.0, t * 5.0)
			var p := s0 + (ex - s0) * t + nor * sw + nor * (0.2 if i % 2 == 0 else -0.2)
			if not o.bos_mu(p.x, p.y, 0.2):
				continue
			var mi := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.12, 0.02, 0.26) if tr[3] == 0.0 else Vector3(0.2, 0.02, 0.4)
			mi.mesh = bm
			mi.material_override = tr[2]
			mi.position = Vector3(p.x, 0.04, p.y)
			mi.rotation.y = -atan2(dir.y, dir.x) + PI / 2.0 + sin(t * 9.0) * 0.25
			iz_kok.add_child(mi)


func kare(dt: float) -> void:
	if not var_mi or o.olu:
		return
	var e := _b("elf")
	if e == 1 and _b("elfH") == 1 and not (_b("ms") >= 2 and _b("ms") <= 4):
		var d := Vector2(elif_x - o.px, elif_z - o.pz).length()
		if d < 26.0 and not zombi_cikti:
			zombi_cikti = true
			for i in 2:
				var a := randf() * TAU
				var zx := elif_x + cos(a) * 7.0
				var zz := elif_z + sin(a) * 7.0
				if o.bos_mu(zx, zz, 0.3):
					o.zombi_yon.yarat(zx, zz, 3.0)
		if d < 3.4 and not o.get_tree().paused:
			_elif_bulundu()
	elif e == 2:
		var dx: float = o.px - elif_x
		var dz: float = o.pz - elif_z
		var dd := maxf(0.001, sqrt(dx * dx + dz * dz))
		if dd > 28.0:
			elif_x = o.px - o.fx * 1.6
			elif_z = o.pz - o.fz * 1.6
		elif dd > 2.2:
			var sp := minf(3.2, 1.6 + dd * 0.35) * dt
			var w: Vector2 = o.cit_yon.yol(elif_x, elif_z, o.px, o.pz)
			dx = w.x - elif_x
			dz = w.y - elif_z
			dd = maxf(0.001, sqrt(dx * dx + dz * dz))
			var nx := elif_x + dx / dd * sp
			var nz := elif_z + dz / dd * sp
			if o.bos_mu(nx, nz, 0.25):
				elif_x = nx
				elif_z = nz
			elif o.bos_mu(nx, elif_z, 0.25):
				elif_x = nx
			elif o.bos_mu(elif_x, nz, 0.25):
				elif_z = nz
			else:
				elif_x += (dz / dd) * sp * 0.6
				elif_z += (-dx / dd) * sp * 0.6
			elif_k.move = 1.0
			elif_k.walk += dt * 6.0 * 2.0 / 1.25
			elif_n["yaw"] = lerp_angle(float(elif_n.yaw), atan2(dx, dz), minf(1.0, dt * 8.0))
		else:
			elif_k.move = 0.0
		elif_n["x"] = elif_x
		elif_n["z"] = elif_z
		elif_k.position = Vector3(elif_x, 0, elif_z)
		elif_g.position = Vector3(elif_x, 0, elif_z)
	if elif_k != null and e != 2:
		elif_k.move = 0.0


func _elif_bulundu() -> void:
	elif_k.visible = true
	elif_g.visible = true
	var pn: String = str(Oturum.ad).to_upper()
	var sat := [["ELİF", "Şşş… Sessiz ol! Dışarıda yürüyenler var."], [pn, "Elif? Murat seni arıyor. Annen de."], ["ELİF", "Abim… Abim nerede?"], [pn, "Kampta seni bekliyor. Aç mısın? Al."]]
	o.get_tree().paused = true
	o._bayrak["sohbet"] = 1
	o.npc_yon.dlg.dizi(sat, func() -> void:
		if int(o.envanter.get("konserve", 0)) > 0:
			o._al("konserve")
		elif int(o.envanter.get("su", 0)) > 0:
			o._al("su")
		o.npc_yon.dlg.soyle("ELİF", "Peki… yanından ayrılmam.", [], func() -> void:
			o._bayrak["elf"] = 2
			o.xp_ekle(60)
			o.npc_yon.liste.append(elif_n)
			_iz_ciz()
			o.hud.duyur("Elif bulundu", "Onu güvenle kampa götür.", 3.8)
			o.dg_goster()
			_bitir()))


func _bitir() -> void:
	o.npc_yon._son()


# ------------------------------------------------------------ konuşma
func konus(n: Dictionary) -> void:
	var dlg = o.npc_yon.dlg
	var ad: String = n.ad
	var id: String = n.id
	var cmp := _b("cmp")
	if id == "elif":
		var L: Array = ["Büyük bir adam vardı. Uçaktan düşen.", "Abim aradı, sen buldun.", "Artık enkaza gitmiyorum. Ama hâlâ bakıyorum."] if _b("elf") == 3 else ["Hmm.", "Abim nerede?", "Yürüyelim."]
		o._bayrak["eti"] = (_b("eti") + 1) % L.size()
		dlg.soyle("ELİF", L[_b("eti")], [], _bitir)
		return
	if n.has("soz"):
		o.buyume_yon.konus(n, dlg, _bitir)
		return
	var e := _b("elf")
	if id == "hatice":
		if e == 1 and _b("elfH") == 0:
			o._bayrak["elfH"] = 1
			dlg.dizi([[ad, "Murat’ı gördün mü? Elif’i anlatmıştır… O benim son kızım. Sekiz yaşında."], [ad, "Uçağın düştüğü yere gidip dururdu, büyük adam geri gelecek diye. En son oraya baktığını gördük. Biz her yeri aradık, ama o çok küçük, çok iyi saklanır."], [ad, "Yerde küçük ayak izleri ara evladım. Bulursan sağ salim getir. Sonra Atlas için ne biliyorsam anlatırım."]], func() -> void:
				_iz_ciz()
				o.hud.duyur("Görev: Elif’i bul", "Kamptan çıkan ayak izlerini izle. Uçak enkazına doğru.", 4.6)
				o.dg_goster()
				_bitir())
			return
		if e == 1:
			dlg.soyle(ad, "Önce Elif’i bul evladım. Küçük izleri uçak enkazına doğru gidiyor.", [], _bitir)
			return
		if e == 2:
			o._bayrak["elf"] = 3
			o.xp_ekle(150)
			o.ver("konserve", 2)
			o.ver("bandaj", 2)
			elif_x = 59.7      # Hatice'nin yanı; Cemal'in dibinde durunca KONUŞ hep Elif'i seçiyordu
			elif_z = 117.4
			elif_n["x"] = elif_x
			elif_n["z"] = elif_z
			elif_k.position = Vector3(elif_x, 0, elif_z)
			elif_g.position = Vector3(elif_x, 0, elif_z)
			dlg.dizi([[ad, "Elif! Kızım!.. Allah’ım, sağ salim…"], [ad, "Sen onu getirdin. Bunun borcunu ömrümce ödeyemem evladım."], [ad, "Bu kamp artık senin de evin. Şimdi otur, anlatayım: Atlas hakkında bildiklerimi."]], func() -> void:
				o.hud.duyur("Elif eve döndü", "Kamp artık sana güveniyor.", 3.8)
				o.dg_goster()
				konus(n))
			return
		if cmp == 0:
			var pre := "" if e == 3 else "Sen… onlardan değilsin, değil mi? "
			dlg.dizi([[ad, pre + "Kara Bayrak dün gece geldi. Elimizde ne varsa aldılar."], [ad, "Telsizi dinliyor musun? Bir genç her iki günde bir yayın yapıyor. Adı Atlas. Devlet göndermiş, öyle diyor."]], func() -> void:
				dlg.soyle(ad, "Murat’a kardeşin demişsin. Doğru mu?", [
					["Doğru, o benim kardeşim.", func() -> void:
						o._bayrak["cmp"] = 1
						o.xp_ekle(20)
						o.ver("bandaj", 2)
						o.ver("konserve", 1)
						o.hud.duyur("Harita parçası alındı", "Atlas’ın izi şehirden geçiyor.", 3.2)
						dlg.dizi([[ad, "Allah kavuştursun evladım… Al, bu harita parçası sende dursun."], [ad, "Yayını sen de dinlemek istersen şehirdeki binalarda bir radyo bul. Dolap ve raflara bak."], [ad, "Atlas’ın yayını şehirden geliyormuş derler. Bandajla biraz yiyecek de al, yolun uzun. Ali’yle takas yapabilir, Zeynep’e de yardım edebilirsin."]], _bitir)],
					["Bunu konuşmayalım.", func() -> void:
						o._bayrak["cmp"] = 2
						o.xp_ekle(20)
						dlg.dizi([[ad, "Anlıyorum… Kimse kimseye güvenmiyor artık."], [ad, "(fısıldar) Kara Bayrak da o yayını dinliyor. Eski fabrikayı üs yapmışlar. Atlas’a ulaşmadan onlara yakalanma."], [ad, "Yayını duymak istersen şehirdeki binalarda bir radyo bul. Dolap ve raflara bak."]], _bitir)],
				], _bitir))
		else:
			dlg.soyle(ad, "Dikkat et evladım. Şehre geçmeden önce hazırlığını yap. Ali’yle takas yapabilirsin, Zeynep’in de işleri var." if cmp == 1 else "Fikrini değiştirirsen buradayım. Ali’yle takas yapabilir, Zeynep’e yardım edebilirsin.", [], _bitir)
		return
	if cmp == 0:
		dlg.soyle(ad, "Önce Hatice Hanım’la konuş. O bizim sözcümüz.", [], _bitir)
		return
	if id == "cemal":
		if _b("cem") == 0:
			o._bayrak["cem"] = 1
			o.xp_ekle(30)
			dlg.dizi([[ad, "Hatice anlattı mı? İyi kadındır. Ama çok umut besler…"], [ad, "Dinle. Atlas vadiden çıktı. Yol nehrin karşısındaki şehirden geçiyor, oradan da Korkuteli’ye."], [ad, "Önce köprüyü onar, şehirde telsiz odasına bak. Umut iyidir, ama gerçeklerden kaçma."]], func() -> void:
				o.hud.duyur("Önemli ipucu", "Köprüyü onar, şehirdeki telsiz odasına git.", 3.2)
				_bitir())
		else:
			var cs := "Ayağım kırık olmasa seninle gelirdim. Önce köprü, sonra şehir. Dikkat et."
			if o._bayrak.has("rec1"):
				cs = "Demek sesini buldun. Yaşıyor olması bile yeter. Korkuteli yürüyerek gidilmez; şehrin güney yolunda mavi bir kamyonet kalmıştı, tamir olursa seni götürür."
			elif o._bayrak.has("brg"):
				cs = "Köprü tamammış, duydum. Telsiz odası şehrin kuzeyinde, belediyede. Yolda bir radyo da ara."
			dlg.soyle(ad, cs, [], _bitir)
		return
	if id == "ali":
		if o.ders_yon.ali(dlg, _bitir):
			return
		var al: Array = ["Takas mı? Ben iyi pazarlık yaparım, abim öğretti!"] + ALN
		var ai := _b("ali_i") % al.size()
		o._bayrak["ali_i"] = ai + 1
		dlg.soyle(ad, al[ai], [["Takas yap", func() -> void: _takas()], ["Sonra", _bitir]], _bitir)
		return
	if id == "zeynep":
		_zey(n)
		return
	if id == "murat":
		if e == 3 and _b("mZip") == 0:
			o._bayrak["mZip"] = 1
			o.aletler.append({"id": "zipkinAtici", "dur": float(o.ALETLER["zipkinAtici"].max)})
			o.ver("zipkin", 15)
			dlg.soyle(ad, "Elif’i sen buldun, borcum büyük. Al, bu benim arbaletin eşi: daldan yaptım ama iş görür. On beş de ok koydum. Sessizdir, sana emanet.", [], func() -> void:
				o.hud.duyur("Dal Arbalet aldın", "Murat borcunu ödedi.", 3.2)
				Ses.cal("level", 0.9)
				_bitir())
			return
		if e == 1:
			dlg.soyle(ad, ELFH[_b("mh") % 3], [], func() -> void:
				o._bayrak["mh"] = (_b("mh") + 1) % 3
				_bitir())
			return
		if o.ders_yon.murat(ad, dlg, _bitir):
			return
		var ml: Array = ["Elif’i sen buldun. Bunu unutmam.", "Kampı bundan sonra gözümü kırpmadan koruyacağım.", "Arbalet sende. Babamdan kaldı, iyi bak."] if e == 3 else MLN
		o._bayrak["ml_i"] = (_b("ml_i") + 1) % ml.size()
		dlg.soyle(ad, ml[_b("ml_i")], [], _bitir)
		return
	var A: Array = ZLN if id == "zeynep" else ALN
	dlg.soyle(ad, A[randi() % A.size()], [], _bitir)


# ------------------------------------------------------------ takas
func _stok() -> Dictionary:
	var st: Dictionary = o._bayrak.get("tst", {})
	if st.is_empty() or int(st.d) != o.gun or st.n.size() != TRADE.size():
		var arr: Array = []
		for i in TRADE.size():
			arr.append(3)
		st = {"d": o.gun, "n": arr}
		o._bayrak["tst"] = st
	return st


func _say(k: String) -> int:
	if k == "fish" or k == "pfish":
		var t := 0
		for f in (FISH if k == "fish" else PFISH):
			t += int(o.envanter.get(f, 0))
		return t
	return int(o.envanter.get(k, 0))


func _var_mi(g: Dictionary) -> bool:
	for k in g:
		if _say(k) < int(g[k]):
			return false
	return true


func _ode(g: Dictionary) -> void:
	for k in g:
		if k == "fish" or k == "pfish":   # balığın cinsi fark etmez
			var n: int = int(g[k])
			for f in (FISH if k == "fish" else PFISH):
				while n > 0 and int(o.envanter.get(f, 0)) > 0:
					o._al(f)
					n -= 1
		else:
			for i in int(g[k]):
				o._al(k)


func _ad(k: String) -> String:
	return "Çiğ balık" if k == "fish" else "Pişmiş balık" if k == "pfish" else str(o.ESYALAR.get(k, [k])[0])


func _takas() -> void:
	var dlg = o.npc_yon.dlg
	var st := _stok()
	var sec: Array = []
	for i in TRADE.size():
		var r: Dictionary = TRADE[i]
		var gk: String = r.g.keys()[0]
		var tk: String = r.t.keys()[0]
		var ok := _var_mi(r.g) and int(st.n[i]) > 0
		var idx := i
		sec.append(["%s%d %s ➜ %d %s  (%d/3)" % ["" if ok else "✗ ", r.g[gk], _ad(gk), r.t[tk], _ad(tk), int(st.n[i])], func() -> void:
			var rr: Dictionary = TRADE[idx]
			var s2 := _stok()
			if not _var_mi(rr.g) or int(s2.n[idx]) <= 0:
				o.ipucu("Bu takas şu an yapılamaz.")
				_takas()
				return
			_ode(rr.g)
			var tk2: String = rr.t.keys()[0]
			o.ver(tk2, int(rr.t[tk2]))
			s2.n[idx] = int(s2.n[idx]) - 1
			Ses.cal("pick", 0.8)
			_takas()])
	sec.append(["Bitti", _bitir])
	dlg.soyle("ALİ", "Her takas günde 3 kez. Stok her sabah yenilenir.", sec, _bitir)


# ------------------------------------------------------------ Zeynep
func _zey(n: Dictionary) -> void:
	var dlg = o.npc_yon.dlg
	var ad: String = n.ad
	var i := _b("zq") % ZQ.size()
	var Z0: Dictionary = ZQ[i]
	var Z: Dictionary = Z0.duplicate()
	if _b("zq") >= ZQ.size() and Z0.has("r2"):
		Z["r"] = Z0.r2
	if _b("zqD") == o.gun:
		dlg.soyle(ad, "Bugün çok yardım ettin, sağ ol. Yarın yine gel, olur mu?", [], _bitir)
		return
	var ok := _var_mi(Z.g)
	var sec: Array = []
	if ok:
		sec.append(["Al, getirdim (%s)" % Z.n, func() -> void:
			_ode(Z.g)
			var parca: Array = []
			for k in Z.r:
				o.ver(k, int(Z.r[k]))
				parca.append("+%d %s" % [int(Z.r[k]), _ad(k)])
			o.xp_ekle(int(Z.x))
			if o.buyume_yon != null:
				o.buyume_yon.is_bitti(i)
			o._bayrak["zq"] = _b("zq") + 1
			o._bayrak["zqD"] = o.gun
			Ses.cal("level", 0.9)
			o.hud.duyur("Zeynep’in işi tamam", "+%d tecrübe, %s" % [int(Z.x), ", ".join(parca)], 3.0)
			dlg.soyle(ad, "Çok teşekkürler! Bunları al, işine yarar.", [], _bitir)])
	if _b("zsD") != o.gun:
		sec.append(["Bunu yapamam, başka iş var mı?", func() -> void:
			if o.buyume_yon != null:
				o.buyume_yon.bitenler()   # atlanan iş yapılmış sayılmasın
			o._bayrak["zsD"] = o.gun
			o._bayrak["zq"] = _b("zq") + 1
			_zey(n)])
	sec.append(["Sonra", _bitir])
	dlg.soyle(ad, str(Z.say) + ("" if ok else " (Gerekli: %s)" % Z.n), sec, _bitir)
