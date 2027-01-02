extends Control
## Çantanın üstündeki karakter görünümü: oyuncunun üstündeki kıyafet ve elindeki alet, yakından.
## Sürükleyince döner. Çantada bir alet seçilince kuşanmadan elinde gösterir.

const KARAKTER := preload("res://kodlar/karakter.gd")
const UI := preload("res://kodlar/ui.gd")
const KESKIN := 2.0       # iki kat çözünürlükte çizilip küçülür

var o: Node3D
var k: Node3D
var tut: Control
var kap: SubViewportContainer
var vp: SubViewport
var cam: Camera3D
var ad: Label
var _imza := ""
var _don := 0.30         # oyuncunun çevirdiği açı
var _sur := false
var _bekle := 0.0
var _acik := false


func kur(oyun: Node3D) -> void:
	o = oyun
	anchor_right = 1.0
	anchor_bottom = 0.40
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(_surukle)
	var arka := TextureRect.new()
	arka.set_anchors_preset(Control.PRESET_FULL_RECT)
	var kes := AtlasTexture.new()      # resmin kenarındaki film delikleri görünmesin
	kes.atlas = load("res://varliklar/arayuz/sicil_orman.jpg")
	kes.region = Rect2(46, 150, 324, 330)
	arka.texture = kes
	arka.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arka.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	arka.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arka.modulate = Color(0.80, 0.80, 0.82)
	add_child(arka)
	tut = Control.new()
	tut.anchor_right = 0.46
	tut.anchor_bottom = 1.0
	tut.offset_top = 34
	tut.offset_bottom = -4
	tut.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tut)
	kap = SubViewportContainer.new()
	kap.stretch = true
	kap.scale = Vector2.ONE / KESKIN
	kap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tut.add_child(kap)
	vp = SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_2X
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	kap.add_child(vp)
	cam = Camera3D.new()
	cam.fov = 30
	vp.add_child(cam)
	cam.look_at_from_position(Vector3(0, 1.35, 3.95), Vector3(0, 0.90, 0))
	# yerdeki yumuşak gölge
	var gm := MeshInstance3D.new()
	var gq := QuadMesh.new()
	gq.size = Vector2(1.7, 1.1)
	gm.mesh = gq
	gm.rotation.x = -PI / 2
	gm.position.y = 0.01
	var gmat := StandardMaterial3D.new()
	gmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var gt := GradientTexture2D.new()
	gt.gradient = Gradient.new()
	gt.gradient.colors = PackedColorArray([Color(0, 0, 0, 0.62), Color(0, 0, 0, 0.0)])
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gmat.albedo_texture = gt
	gm.material_override = gmat
	vp.add_child(gm)
	ad = UI.etiket("", 12, Color("#f1e5cf"), 800)
	ad.anchor_right = 0.46
	ad.anchor_top = 1.0
	ad.anchor_bottom = 1.0
	ad.offset_top = -24
	ad.offset_bottom = -6
	ad.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ad.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.04))
	ad.add_theme_constant_override("outline_size", 6)
	ad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ad)


## Çanta açılınca/kapanınca. Açıkken arkadaki harita çizilmez (zaten örtülü)
func goster(acik: bool) -> void:
	acik = acik and not Oturum.yatay
	visible = acik
	if acik == _acik:
		return
	_acik = acik
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if acik else SubViewport.UPDATE_DISABLED
	o.get_viewport().disable_3d = acik
	if not acik:
		o._isik()


## Elindeki ya da çantada seçilen aleti tutar
func yenile(alet_id: String) -> void:
	if not _acik:
		return
	var im := "%s|%s|%s|%s" % [Oturum.cins, Oturum.meslek_id(), Oturum.cilt_i, Oturum.sac_i]
	if im != _imza or not is_instance_valid(k):
		_imza = im
		if is_instance_valid(k):
			k.queue_free()
		k = KARAKTER.new()
		vp.add_child(k)
		k.ten = Color(Oturum.CILTLER[Oturum.cilt_i])
		k.sac = Color(Oturum.SACLAR[Oturum.sac_i])
		k.kur(Oturum.cins, Oturum.meslek_id(), false, true)
		k.katman_kur(Oturum.cins, Oturum.meslek_id())
	var g := {}
	for y in ["kask", "eldiven", "pantolon", "bot", "govde", "canta"]:
		g[y] = o.hava_yon.glv(y)
	k.giyim_ayarla(g)
	var T: Dictionary = o.ALETLER.get(alet_id, {})
	k.tool_id = "" if alet_id == "el" else alet_id
	k.gun_a = 0.75 if T.has("gun") or T.has("rng") else 0.0
	ad.text = str(T.get("n", "")) if alet_id != "el" else ""


func _surukle(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		_sur = e.pressed
	elif e is InputEventMouseMotion and _sur:
		_don += e.relative.x * 0.014
		_bekle = 3.0


func _process(dt: float) -> void:
	if not _acik or not is_instance_valid(k):
		return
	if kap.size != tut.size * KESKIN:
		kap.size = tut.size * KESKIN
	# ışık: gece bile seçilecek kadar aydınlık (kapanınca oyunun ışığı geri gelir)
	RenderingServer.global_shader_parameter_set("mz_sun", Vector3(1.55, 1.42, 1.22))
	RenderingServer.global_shader_parameter_set("mz_amb", Vector3(0.78, 0.84, 0.92))
	RenderingServer.global_shader_parameter_set("mz_sun_dir", Vector3(0.25, 0.55, 0.80))
	RenderingServer.global_shader_parameter_set("mz_fog_near", 30.0)
	RenderingServer.global_shader_parameter_set("mz_fog_far", 60.0)
	_bekle = maxf(0.0, _bekle - dt)
	if _bekle <= 0.0 and not _sur:
		_don = lerp_angle(_don, 0.30, 1.0 - exp(-dt * 2.0))
	k.yaw = _don + 0.16 * sin(Time.get_ticks_msec() * 0.0007)
	k.poz()
