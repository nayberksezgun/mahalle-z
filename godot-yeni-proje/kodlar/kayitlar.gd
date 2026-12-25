extends CanvasLayer
## Üç kayıt yeri: oyna, sil, yedekle, yedekten yükle. kip "yeni": yeni oyun için silinecek yeri seçtirir.
const UI := preload("res://kodlar/ui.gd")
signal secildi(yuva: int)   # kip "yeni"
signal oyna(yuva: int)
signal kapandi

var kip := ""
var _v: VBoxContainer
static var _cb   # tarayıcı geri çağrısı yaşasın diye tutulur


func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	var z := ColorRect.new()
	z.color = Color(0.03, 0.03, 0.04, 0.72)
	z.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(z)
	_ciz()


func _ciz() -> void:
	if _v != null:
		_v.get_meta("kok").queue_free()
	UI.ahsap = true
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(c)
	var p := UI.panel()
	p.custom_minimum_size.x = 334
	c.add_child(p)
	_v = VBoxContainer.new()
	_v.add_theme_constant_override("separation", 7)
	_v.set_meta("kok", c)
	p.add_child(_v)
	_yazi("Hangi kayıt silinsin?" if kip == "yeni" else "Kayıtlar", 22, 900)
	if kip == "yeni":
		_yazi("Üç kayıt yeri de dolu. Yeni oyun seçtiğin kaydın yerine açılır.", 12)
	for y in range(1, Oturum.YUVA + 1):
		_satir(y)
	if kip != "yeni":
		_yazi("Kayıtlar yalnız bu cihazda durur. Tarayıcı verisi silinirse gider; ara sıra yedek al.", 11)
	var kp := UI.dugme("Geri", true, 46)
	kp.pressed.connect(func() -> void:
		kapandi.emit()
		queue_free())
	_v.add_child(kp)
	UI.ahsap = false


func _yazi(t: String, punto: int, kalin := 700, renk := UI.AH_YAZI) -> void:
	var l := UI.etiket(t, punto, renk, kalin)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 290
	_v.add_child(l)


func _satir(y: int) -> void:
	var d := Oturum.kayit_oku(y)
	if d.is_empty():
		_yazi("%d · Boş" % y, 14, 800)
	else:
		_yazi("%d · %s%s" % [y, str(d.get("ad", "")), "  (son oynanan)" if y == Oturum.yuva else ""], 15, 900)
		_yazi("%d. gün · Sv %d · %s" % [int(d.get("gun", 1)), int(d.get("lvl", 1)), Oturum.bolge_baslik(str(d.get("bolge", "sessiz_vadi")))], 12, 700, Color("#ffe9b8"))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	_v.add_child(h)
	if kip == "yeni":
		_ek(h, "Bunun yerine başla", func(b: Button) -> void:
			if _emin(b):
				secildi.emit(y)
				queue_free())
		return
	if d.is_empty():
		_ek(h, "Yedekten yükle", func(_b: Button) -> void: yukle_sor(y, func() -> void: _ciz()))
		return
	_ek(h, "Oyna", func(_b: Button) -> void:
		oyna.emit(y)
		queue_free(), true)
	_ek(h, "Yedekle", func(b: Button) -> void: yedekle(b, y))
	_ek(h, "Sil", func(b: Button) -> void:
		if _emin(b):
			Oturum.kayit_sil(y)
			_ciz())


func _ek(h: HBoxContainer, t: String, f: Callable, bir := false) -> void:
	var b := UI.dugme(t, bir, 40, 13)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(func() -> void: f.call(b))
	h.add_child(b)


## İlk basış sorar, ikinci basış onaylar
func _emin(b: Button) -> bool:
	if b.has_meta("sor"):
		return true
	b.set_meta("sor", true)
	b.text = "Emin misin?"
	return false


## Kaydı dosya olarak indirir (web) ve panoya kopyalar
static func yedekle(d: Button, y: int) -> void:
	var k: Dictionary = Oturum.kayit_oku(y)
	if k.is_empty():
		d.text = "Kayıt yok"
		return
	var t := JSON.stringify(k)
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(t.to_utf8_buffer(), "mahalle-z-kayit-%d-gun%d.json" % [y, int(k.get("gun", 1))], "application/json")
		d.text = "İndirildi"
	else:
		DisplayServer.clipboard_set(t)
		d.text = "Kopyalandı"


## Metin geçerli bir kayıtsa y yerine yazar
static func metin_yukle(t: String, y: int) -> bool:
	var d = JSON.parse_string(t.strip_edges())
	if not (d is Dictionary) or not (d.get("bayrak") is Dictionary) or not (d.get("envanter") is Dictionary) or not (d.get("aletler") is Array) or not d.has("px") or not d.has("gun"):
		return false
	return Oturum.kayit_yaz(d, y)


## Yedek dosyasını seçtirir. Web'de tarayıcının kendi kutusu açılır (telefonda klavye ve dosya seçici çalışsın).
static func yukle_sor(y: int, bitti: Callable) -> void:
	if not OS.has_feature("web"):
		if metin_yukle(DisplayServer.clipboard_get(), y):
			bitti.call()
		return
	_cb = JavaScriptBridge.create_callback(func(a: Array) -> void:
		var tamam := metin_yukle(str(a[0]), y)
		JavaScriptBridge.eval("window.mzYedekSonuc(%s)" % ("true" if tamam else "false"), true)
		if tamam:
			bitti.call())
	JavaScriptBridge.get_interface("window").mzYedekAl = _cb
	JavaScriptBridge.eval("""(function(){
var e=document.getElementById('mzYedek');if(e)e.remove();
e=document.createElement('div');e.id='mzYedek';
e.style.cssText='position:fixed;inset:0;z-index:99999;background:rgba(10,9,8,.93);display:flex;align-items:center;justify-content:center;font:600 16px system-ui,sans-serif;color:#f1e8d6';
e.innerHTML='<div style="width:min(330px,88vw);text-align:center"><div style="font-size:21px;font-weight:800;margin-bottom:10px">Yedekten yükle</div><div style="font-size:14px;line-height:1.45;margin-bottom:16px">Daha önce indirdiğin <b>mahalle-z-kayit</b> dosyasını seç.</div><label style="display:block;background:#8a5a2c;border:3px solid #2a1608;border-radius:8px;padding:15px;font-weight:800">Dosyayı seç<input type="file" accept=".json,application/json,text/plain" style="position:absolute;width:1px;height:1px;opacity:0"></label><div id="mzYedekHata" style="min-height:22px;margin:12px 0;color:#ff9d7a;font-size:14px"></div><button style="width:100%;background:#4a2f17;color:#f1e8d6;border:3px solid #2a1608;border-radius:8px;padding:12px;font:700 16px system-ui">Vazgeç</button></div>';
['pointerdown','pointerup','mousedown','mouseup','touchstart','touchend','click','keydown'].forEach(function(n){e.addEventListener(n,function(o){o.stopPropagation()})});
document.body.appendChild(e);
e.querySelector('button').onclick=function(){e.remove()};
window.mzYedekSonuc=function(ok){if(ok)e.remove();else document.getElementById('mzYedekHata').textContent='Bu dosya bir Mahalle Z kaydı değil.'};
e.querySelector('input').onchange=function(){var f=this.files[0];if(!f)return;var r=new FileReader();r.onload=function(){window.mzYedekAl(String(r.result))};r.readAsText(f);this.value=''};
})()""", true)
