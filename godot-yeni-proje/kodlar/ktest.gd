extends Node3D
## Geliştirme testi: karakteri büyük, düz ışıkla gösterir ve ekran görüntüsü alır
func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var yol := "/tmp/kt.png"
	var meslek := "itf"
	var zombi := false
	for i in args.size():
		if args[i] == "--shot":
			yol = args[i + 1]
		if args[i].begins_with("--m="):
			meslek = args[i].substr(4)
		if args[i] == "--z":
			zombi = true
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.6, 0.62)
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	if args.has("--seffaf"):
		get_viewport().transparent_bg = true
		env.environment.background_mode = Environment.BG_CLEAR_COLOR
	add_child(env)
	var k = preload("res://kodlar/karakter.gd").new()
	add_child(k)
	k.ten = Color(0.851, 0.6431, 0.4784)
	k.sac = Color(0.102, 0.0784, 0.0627)
	k.kur("f" if args.has("--kadin") else "m", meslek, zombi, args.has("--yeni"))
	k.yaw = 0.5
	for a in args:
		if a.begins_with("--walk="):
			k.move = 1.0
			k.walk = float(a.substr(7))
		if a.begins_with("--tool="):
			k.tool_id = a.substr(7)
		if a == "--nisan":
			k.atk_var = true
			k.atk = -1.5
			k.gun_a = 0.75
		if a.begins_with("--yaw="):
			k.yaw = float(a.substr(6))
	k.poz()
	var cam := Camera3D.new()
	add_child(cam)
	cam.position = Vector3(0, 1.0, 2.0)
	cam.look_at(Vector3(0, 0.95, 0))
	if args.has("--seffaf"):
		cam.fov = 30
		cam.position = Vector3(0, 0.95, 4.2)
		cam.look_at(Vector3(0, 0.95, 0))
	if args.has("--ust"):
		cam.position = Vector3(0, 3.2, 2.2)
		cam.look_at(Vector3(0, 0.8, 0))
	await get_tree().create_timer(0.8).timeout
	get_viewport().get_texture().get_image().save_png(yol)
	get_tree().quit()
