extends Node
## Kamp hikayesi (web: campTalk / elfTick / elifPlace / aliTalk / zeyTalk). Yalnız Sessiz Vadi.
## Durum _bayrak: elf (1 ara, 2 yanımda, 3 kampta), elfH, cmp (1 tanıyor, 2 tanımıyor), cem, mZip, mh, tst, zq, zqD, zsD

const KARAKTER := preload("res://kodlar/karakter.gd")
const UCAK := preload("res://kodlar/susler.gd").UCAK
const ELFH := ["Azra uçak enkazının oralara gitmiştir. “Büyük adam geri gelecek” diye hep oraya bakar.", "Küçük ayak izlerini izle, Azra’nınkiler. Büyük ve derin olanlar zombinin, onları takip etme!", "Azra enkazın gölgesinde saklanmayı çok sever. Yaklaşırken yüksek sesle bağırma, korkar."]
const MLN := ["Nöbet bende, rahat ol.", "Geceleri etraf çok sessiz oluyor. Sessizlik kötü.", "Zombi görünce önce ben bağırırım."]
const ZLN := ["Kolum hâlâ ağrıyor ama… yaşıyoruz, değil mi?", "Dün gece çok korktum. Çocuklar uyuyamadı.", "Biraz su var mı? Yok mu? Neyse…"]
const ALN := ["Ben büyüyünce asker olacağım!", "Kara Bayrak’ı gördüm, korkmadım. Biraz korktum.", "Bu ateş sönmesin, tamam mı?"]
const PFISH := ["pBalik", "pHamsi", "pIstavrit", "pCipura", "pPalamut", "pLufer"]
const FISH := ["alabalik", "sazan", "yayin", "balik", "hamsi", "istavrit", "cipura", "palamut", "lufer"]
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
	{"n": "4 deri", "g": {"deri": 4}, "r": {"bakir": 1, "zipkin": 3}, "r2": {"mermi": 2, "zipkin": 4}, "x": 50, "say": "Mehmet Amca’nın ayakkabısı parçalandı. 4 deri bulabilir misin?"},
]

var o: Node3D
var var_mi := false
var elif_n: Dictionary = {}
var elif_k: Node3D
var elif_g: MeshInstance3D
var elif_x := 0.0
var elif_z := 0.0
var iz_kok: Node3D


func kur(oyun: Node3D) -> void:
	o = oyun
	if o.bolge != "sessiz_vadi":
		return
	var_mi = true
	if not o._bayrak.has("elf"):
		# Azra görevi hatayla atlanmış kayıt: köprüyü geçtiyse bulunmuş say, yoksa görev baştan gelsin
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


# ------------------------------------------------------------ Azra
func _elif_kur() -> void:
	var e := _b("elf")
	var cx := 60.0
	var cz := 115.0
	var hx := UCAK.x + 2.15   # uçağın önü: kuşatma bitince buraya iner
	var hz := UCAK.y + 2.65
	for c in [[0.0, 0.0], [-2.6, 0.0], [0.0, 0.8], [-3.4, 0.6], [1.4, 1.2]]:
		if o.bos_mu(hx + c[0], hz + c[1], 0.3):
			hx += c[0]
			hz += c[1]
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
	elif_k.kur("f", "npc_elif", false, true)
	preload("res://kodlar/elif.gd").giydir(elif_k)
	elif_k.scale = Vector3.ONE * 0.62
	elif_g = MeshInstance3D.new()
	elif_g.mesh = Modeller._meshler_ham.get("shadow")
	elif_g.material_override = o._golge_mat(0.35)
	o.add_child(elif_g)
	elif_k.position = Vector3(elif_x, 0, elif_z)
	elif_g.position = Vector3(elif_x, 0, elif_z)
	elif_g.scale = Vector3.ONE * 0.62
	elif_n = {"id": "elif", "ad": "AZRA", "x": elif_x, "z": elif_z, "yaw": 0.0, "node": elif_k, "golge": elif_g, "ln": [], "kamp": true, "gorlar": [], "yuz": "npc_elif_k"}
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
	var s0 := Vector2(55.0, 119.5)   # kampın batı ağzı
	for tr in [[Vector2(elif_x, elif_z), m1, 0.0], [Vector2(42.0, 105.5), m2, 0.35]]:   # büyük izler: zombininki, boşa çıkar
		var yol: Array = o.inis_yon._yol_bul(s0, tr[0])
		if yol.size() < 2:
			continue
		var kalan_ := 0.0
		var n := 0
		var top := 0.0
		for i in range(1, yol.size()):
			var a: Vector2 = yol[i - 1]
			var b: Vector2 = yol[i]
			var boy := a.distance_to(b)
			if boy < 0.001:
				continue
			var dir := (b - a) / boy
			while kalan_ < boy:
				n += 1
				var p := a + dir * kalan_ + Vector2(-dir.y, dir.x) * (0.18 if n % 2 == 0 else -0.18)
				kalan_ += 0.85
				if top + kalan_ < 6.0 * float(tr[2]):
					continue
				var mi := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = Vector3(0.12, 0.02, 0.26) if tr[2] == 0.0 else Vector3(0.2, 0.02, 0.4)
				mi.mesh = bm
				mi.material_override = tr[1]
				mi.position = Vector3(p.x, 0.04, p.y)
				mi.rotation.y = -atan2(dir.y, dir.x) + PI / 2.0
				iz_kok.add_child(mi)
			kalan_ -= boy
			top += boy


func kare(dt: float) -> void:
	if not var_mi or o.olu:
		return
	var e := _b("elf")
	if e == 1 and _b("elfH") == 1 and not (_b("ms") >= 2 and _b("ms") <= 3):
		_kusatma(dt)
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


# Azra enkazın tepesinde, zombiler çevresinde. Hepsi ölünce iner. (ks: 0 yok, 1 kuşatma, 2 iniyor, 3 yerde)
const DAM := Vector3(UCAK.x + 1.05, 1.74, UCAK.y + 0.3)
const YUVA := [[-1.95, 1.95], [-0.65, 1.9], [0.95, 2.95], [2.55, 1.95], [3.95, 1.45]]   # uçağa göre
var ks := 0
var kus: Array = []
var _ks_t := 0.0
var _ks_ek := false
var _ks_ses := 0.0
const FERYAT := ["Yardım edin!", "Gidin! Gidin buradan!", "Tırmanıyorlar!", "Abi!.."]


func kalan() -> int:
	return kus.filter(func(q): return q in o.zombi_yon.liste).size()


func _kus_ekle(x: float, z: float, yuva := Vector2.ZERO) -> void:
	for i in 24:
		var a := i * 0.7
		var p := Vector2(x + cos(a) * i * 0.12, z + sin(a) * i * 0.12)
		if o.bos_mu(p.x, p.y, 0.3):
			var q: Dictionary = o.zombi_yon.yarat(p.x, p.y, 2.4, "", "", "normal")
			q["kal"] = true
			if yuva != Vector2.ZERO:
				q["kus"] = yuva
			else:
				q["ch"] = true
				q["dalgaz"] = true
			kus.append(q)
			return


func _kusatma(dt: float) -> void:
	var d := Vector2(elif_x - o.px, elif_z - o.pz).length()
	if ks == 0:
		if d > 27.0:
			return
		ks = 1
		elif_k.visible = true
		elif_g.visible = false
		elif_k.position = DAM
		elif_k.otur = 1.0
		elif_k.position.y = DAM.y + 0.12 - (elif_k._bacak.x + elif_k._bacak.y) * 0.5
		elif_k.yaw = 0.25
		elif_k.poz()
		for y in YUVA:
			_kus_ekle(UCAK.x + y[0], UCAK.y + y[1], UCAK + Vector2(y[0], y[1]))
	if ks == 1:
		_ks_t += dt
		_ks_ses -= dt
		if d < 14.0 and not o._bayrak.has("elfK"):
			o._bayrak["elfK"] = 1
			o.hud.duyur("Azra uçağın tepesinde", "Zombiler etrafını sarmış. Arkadan sessizce yaklaş, teker teker hallet.", 5.0)
			o.dg_goster()
		if _ks_ses <= 0.0 and d < 20.0:
			_ks_ses = 5.5 + randf() * 3.0
			o.hud.yukselen(DAM.x, DAM.z - 1.0, FERYAT[randi() % FERYAT.size()], Color("#ffd9e0"), 2.2)
			Ses.cal("cali", 0.5)
		elif_k.poz()
		var n := kalan()
		if n != _ks_n:
			_ks_n = n
			o.dg_goster()
		if n <= 2 and not _ks_ek:   # gürültü ormandakileri de çeker
			_ks_ek = true
			for p in [[9.0, -4.5], [-4.0, -7.0]]:
				_kus_ekle(UCAK.x + p[0], UCAK.y + p[1])
			o.ipucu("Gürültüye ormandan da geliyorlar!")
			_ks_n = -1
			return
		if n == 0:
			ks = 2
			_ks_t = 0.0
			o.xp_ekle(40)
			o.hud.yukselen(DAM.x, DAM.z - 1.0, "Gittiler mi?", Color("#ffd9e0"), 2.4)
	elif ks == 2:   # kanada kayıp yere atlar
		_ks_t += dt
		var u := clampf((_ks_t - 0.8) / 1.1, 0.0, 1.0)
		elif_k.otur = 1.0 - minf(1.0, u * 3.0)
		var y0: float = DAM.y - (0.0 if u > 0.0 else (elif_k._bacak.x + elif_k._bacak.y) * 0.5 - 0.12)
		elif_k.position = Vector3(lerpf(DAM.x, elif_x, u), maxf(0.0, lerpf(y0, 0.0, u * u) + sin(u * PI) * 0.35), lerpf(DAM.z, elif_z, u))
		elif_k.poz()
		if u >= 1.0:
			ks = 3
			elif_g.visible = true
			elif_g.position = Vector3(elif_x, 0, elif_z)
			Ses.cal("adim", 0.6)
	elif ks == 3:
		elif_k.yaw = lerp_angle(elif_k.yaw, atan2(o.px - elif_x, o.pz - elif_z), minf(1.0, dt * 6.0))
		elif_k.poz()
		if d < 3.4 and not o.get_tree().paused:
			_elif_bulundu()


var _ks_n := -1


var _bulundu := false


func _elif_bulundu() -> void:
	if _bulundu:
		return
	_bulundu = true
	elif_k.visible = true
	elif_g.visible = true
	var pn: String = str(Oturum.ad).to_upper()
	var sat := [["AZRA", "Hepsi gitti mi? Gerçekten hepsi mi?"], [pn, "Hepsi. Korkma, Azra. Yağız’la annen seni arıyor."], ["AZRA", "Büyük adamı bekliyordum. Sonra onlar geldi… Ben de yukarı tırmandım."], ["AZRA", "Abim… Abim nerede?"], [pn, "Seni ararken bacağını incitti ama iyi. Kampta buluşacağız. Aç mısın? Al."]]
	o.get_tree().paused = true
	o._bayrak["sohbet"] = 1
	o.npc_yon.dlg.dizi(sat, func() -> void:
		if int(o.envanter.get("konserve", 0)) > 0:
			o._al("konserve")
		elif int(o.envanter.get("su", 0)) > 0:
			o._al("su")
		o.npc_yon.dlg.soyle("AZRA", "Peki… yanından ayrılmam.", [], func() -> void:
			o._bayrak["elf"] = 2
			o.xp_ekle(60)
			o.npc_yon.liste.append(elif_n)
			_iz_ciz()
			o.hud.duyur("Azra bulundu", "Onu güvenle kampa götür.", 3.8)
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
		dlg.soyle("AZRA", L[_b("eti")], [], _bitir)
		return
	if n.has("soz"):
		o.buyume_yon.konus(n, dlg, _bitir)
		return
	var e := _b("elf")
	if id == "hatice":
		if e == 1 and _b("elfH") == 0:
			o._bayrak["elfH"] = 1
			dlg.dizi([[ad, "Yağız’ı gördün mü? Azra’yı anlatmıştır… O benim son kızım. Sekiz yaşında."], [ad, "Uçağın düştüğü yere gidip dururdu, büyük adam geri gelecek diye. En son oraya baktığını gördük. Biz her yeri aradık, ama o çok küçük, çok iyi saklanır."], [ad, "Yerde küçük ayak izleri ara evladım. Bulursan sağ salim getir. Sonra Atlas için ne biliyorsam anlatırım."]], func() -> void:
				_iz_ciz()
				o.hud.duyur("Görev: Azra’yı bul", "Kamptan çıkan ayak izlerini izle. Uçak enkazına doğru.", 4.6)
				o.dg_goster()
				_bitir())
			return
		if e == 1:
			dlg.soyle(ad, "Önce Azra’yı bul evladım. Küçük izleri uçak enkazına doğru gidiyor.", [], _bitir)
			return
		if e == 2:
			o._bayrak["elf"] = 3
			o.xp_ekle(150)
			o.ver("konserve", 2)
			o.ver("bandaj", 2)
			elif_x = 59.7      # Cansel'in yanı; Mehmet'in dibinde durunca KONUŞ hep Azra'yı seçiyordu
			elif_z = 117.4
			elif_n["x"] = elif_x
			elif_n["z"] = elif_z
			elif_k.position = Vector3(elif_x, 0, elif_z)
			elif_g.position = Vector3(elif_x, 0, elif_z)
			dlg.dizi([[ad, "Azra! Kızım!.. Allah’ım, sağ salim…"], [ad, "Sen onu getirdin. Bunun borcunu ömrümce ödeyemem evladım."], [ad, "Bu kamp artık senin de evin. Şimdi otur, anlatayım: Atlas hakkında bildiklerimi."]], func() -> void:
				o.hud.duyur("Azra eve döndü", "Kamp artık sana güveniyor.", 3.8)
				o.dg_goster()
				konus(n))
			return
		if cmp == 0:
			var pre := "" if e == 3 else "Sen… onlardan değilsin, değil mi? "
			dlg.dizi([[ad, pre + "Kara Bayrak dün gece geldi. Elimizde ne varsa aldılar."], [ad, "Telsizi dinliyor musun? Bir genç her iki günde bir yayın yapıyor. Adı Atlas. Devlet göndermiş, öyle diyor."]], func() -> void:
				dlg.soyle(ad, "Yağız’a kardeşin demişsin. Doğru mu?", [
					["Doğru, o benim kardeşim.", func() -> void:
						o._bayrak["cmp"] = 1
						o.xp_ekle(20)
						o.ver("bandaj", 2)
						o.ver("konserve", 1)
						o.hud.duyur("Harita parçası alındı", "Atlas’ın izi kasabadan geçiyor.", 3.2)
						dlg.dizi([[ad, "Allah kavuştursun evladım… Al, bu harita parçası sende dursun."], [ad, "Yayını sen de dinlemek istersen kasabadaki binalarda bir radyo bul. Dolap ve raflara bak."], [ad, "Atlas’ın yayını şehirden geliyormuş derler. Bandajla biraz yiyecek de al, yolun uzun. Ali’yle takas yapabilir, Zeynep’e de yardım edebilirsin."]] + _ev_soz(ad), _ev_ver)],
					["Bunu konuşmayalım.", func() -> void:
						o._bayrak["cmp"] = 2
						o.xp_ekle(20)
						dlg.dizi([[ad, "Anlıyorum… Kimse kimseye güvenmiyor artık."], [ad, "(fısıldar) Kara Bayrak da o yayını dinliyor. Eski fabrikayı üs yapmışlar. Atlas’a ulaşmadan onlara yakalanma."], [ad, "Yayını duymak istersen kasabadaki binalarda bir radyo bul. Dolap ve raflara bak."]] + _ev_soz(ad), _ev_ver)],
				], _bitir))
		elif o.kg_yon.hatice(ad, dlg, _bitir):
			return
		else:
			dlg.soyle(ad, "Dikkat et evladım. Şehre geçmeden önce hazırlığını yap. Ali’yle takas yapabilirsin, Zeynep’in de işleri var." if cmp == 1 else "Fikrini değiştirirsen buradayım. Ali’yle takas yapabilir, Zeynep’e yardım edebilirsin.", [], _bitir)
		return
	if cmp == 0:
		dlg.soyle(ad, "Önce Cansel Hanım’la konuş. O bizim sözcümüz.", [], _bitir)
		return
	if id == "cemal" and _b("cem") == 1 and o.kg_yon.cemal(ad, dlg, _bitir):
		return
	if id == "cemal":
		if _b("cem") == 0:
			o._bayrak["cem"] = 1
			o.xp_ekle(30)
			dlg.dizi([[ad, "Cansel anlattı mı? İyi kadındır. Ama çok umut besler…"], [ad, "Dinle. Atlas vadiden çıktı. Yol nehrin karşısındaki kasabadan geçiyor, oradan da Korkuteli’ye."], [ad, "Önce köprü, sonra şehirdeki telsiz odası. Umut iyidir, ama gerçeklerden kaçma."]], func() -> void:
				o.hud.duyur("Önemli ipucu", "Şehre geçmek için köprü lazım. Mehmet Amca’nın sana bir işi var.", 3.6)
				_bitir())
		elif preload("res://kodlar/balik_gorev.gd").konus(o, ad, dlg, _bitir):
			return
		else:
			var cs := "Ayağım kırık olmasa seninle gelirdim. Önce köprü, sonra kasaba. Dikkat et."
			if o._bayrak.has("rec1"):
				cs = "Demek sesini buldun. Yaşıyor olması bile yeter. Korkuteli yürüyerek gidilmez; şehrin güney yolunda mavi bir kamyonet kalmıştı, tamir olursa seni götürür."
			elif o._bayrak.has("brg"):
				cs = "Köprü tamammış, duydum. Telsiz odası kasaba meydanında, belediyede. Yolda bir radyo da ara."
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
			dlg.soyle(ad, "Azra’yı sen buldun, borcum büyük. Al, bu benim arbaletin eşi: daldan yaptım ama iş görür. On beş de ok koydum. Sessizdir, sana emanet.", [], func() -> void:
				o.hud.duyur("Dal Arbalet aldın", "Yağız borcunu ödedi.", 3.2)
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
		var ml: Array = ["Azra’yı sen buldun. Bunu unutmam.", "Kampı bundan sonra gözümü kırpmadan koruyacağım.", "Arbalet sende. Babamdan kaldı, iyi bak."] if e == 3 else MLN
		o._bayrak["ml_i"] = (_b("ml_i") + 1) % ml.size()
		dlg.soyle(ad, ml[_b("ml_i")], [], _bitir)
		return
	var A: Array = ZLN if id == "zeynep" else ALN
	dlg.soyle(ad, A[randi() % A.size()], [], _bitir)


## Kendi barakanı kurma işi: Azra döndükten sonra Cansel verir (kampta yatak yok, dönecek bir yerin olsun)
func _ev_soz(ad: String) -> Array:
	if o.insa_yon.say("home") > 0:
		return []
	return [[ad, "Bir de şu var: Kampta boş yatak kalmadı. Buraya yakın bir yere kendine baraka kur. Atlas’ı ararken dönüp uyuyacağın bir yer olsun."], [ad, "Bezle odunun bir kısmı bizden. Azra’yı getirene az bile."]]


func _ev_ver() -> void:
	if o.insa_yon.say("home") == 0 and not o._bayrak.has("evG"):
		o._bayrak["evG"] = 1
		o.ver("kumas", 4)
		o.ver("odun", 5)
		o.hud.duyur("Yeni görev: Baraka kur", "10 odun, 4 dal, 4 kumaş, 3 taş. Tezgâh düğmesi > İnşa.", 5.0)
	o.dg_goster()
	_bitir()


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
