extends CanvasLayer
## Karanlık bölgeler (hapishane) + alarm kırmızı yanıp sönmesi. Web: prisonUpdate / overlay.

const SHADER := """
shader_type canvas_item;
uniform vec2 merkez = vec2(0.5, 0.5);
uniform float yaricap = 80.0;
uniform float koyuluk = 0.0;
uniform float alarm = 0.0;
uniform vec2 boyut = vec2(390.0, 844.0);
uniform float isik = 0.0;
void fragment() {
	vec2 p = UV * boyut;
	float d = distance(p, merkez);
	float tit = 1.0 + isik * (0.025 * sin(TIME * 9.0) + 0.015 * sin(TIME * 23.0 + 1.3));
	float yc = yaricap * tit;
	float a = koyuluk * 0.95 * smoothstep(yc * 0.4, yc, d);
	vec3 c = mix(vec3(0.0), vec3(0.01, 0.02, 0.05), koyuluk);
	float al = a;
	float glow = (1.0 - smoothstep(0.0, yc * 0.85, d)) * isik * koyuluk;
	c = mix(c, vec3(1.0, 0.72, 0.32), clamp(glow * 1.6 * (1.0 - a), 0.0, 1.0));
	al = max(al, glow * 0.16);
	if (alarm > 0.0) {
		float v = smoothstep(0.35, 0.85, distance(UV, vec2(0.5)) * 1.4);
		c = mix(c, vec3(0.9, 0.0, 0.0), clamp(v * alarm, 0.0, 1.0));
		al = max(al, v * alarm * 0.55);
	}
	COLOR = vec4(c, al);
}
"""

var o: Node3D
var rect: ColorRect
var mat: ShaderMaterial
var dk := 0.0
var bat := 0.0      # el feneri pili (sn)
var mes := 0.0      # meşale (sn)
var _ipucu_verildi := false
var _lit := false
var bolgeler: Array = []   # [x0,z0,x1,z1] dünya koordinatı


func _init() -> void:
	layer = 0
	process_mode = Node.PROCESS_MODE_PAUSABLE


func kur(oyun: Node3D) -> void:
	o = oyun
	rect = ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mat = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = SHADER
	mat.shader = sh
	rect.material = mat
	add_child(rect)
	if o.bolge == "hapishane":
		var c := float(o.veri.N) / 2.0
		for r in [[-31, -22, -17, 4], [-14, -22, 4, -8], [-14, 16, -6, 23], [-26.4, -25.6, -21.6, -21.6]]:
			bolgeler.append([c + r[0], c + r[1], c + r[2], c + r[3]])


func mesale_yak() -> String:
	if mes > 0.0:
		return "Meşale zaten yanıyor."
	mes = 240.0
	return "Meşale yandı. 4 dakika ışık verir."


func _icinde() -> bool:
	if o.bolge == "hapis_z":
		return true
	for r in bolgeler:
		if o.px > r[0] and o.px < r[2] and o.pz > r[1] and o.pz < r[3]:
			return true
	return false


func _process(dt: float) -> void:
	if o == null or rect == null:
		return
	var inn := _icinde()
	var isik := false
	if mes > 0.0:
		mes = maxf(0.0, mes - dt)
		if mes <= 0.0:
			o.ipucu("Meşale söndü.")
		if inn:
			isik = true
	if inn and int(o.envanter.get("fener", 0)) > 0:
		if bat <= 0.0 and int(o.envanter.get("pil", 0)) > 0:
			o.envanter["pil"] = int(o.envanter["pil"]) - 1
			if o.envanter["pil"] <= 0:
				o.envanter.erase("pil")
			bat = 300.0
			o.ipucu("Pil takıldı.")
		if bat > 0.0:
			bat -= dt
			isik = true
	# elektrik gelince hapishane bloklarında lambalar yanar (bodrum hariç)
	var kr := 0.0 if not inn else (0.34 if o.bolge == "hapishane" and o._bayrak.has("pwr") else 0.93)
	dk += (kr - dk) * minf(1.0, dt * 3.0)
	if inn and not isik and not _ipucu_verildi and dk > 0.5:
		_ipucu_verildi = true
		o.ipucu("Burası zifiri karanlık. Bir el feneri ya da meşale lazım.")
	if inn and isik and not _lit:
		o.ipucu("Işık yandı. Pilin bitmeden iş bitir.")
	_lit = isik
	var cam := get_viewport().get_camera_3d()
	var vp := get_viewport().get_visible_rect().size
	var ps := vp / 2.0
	if cam != null:
		ps = cam.unproject_position(Vector3(o.px, 1.0, o.pz))
	var olcek := vp.y / 844.0
	mat.set_shader_parameter("boyut", vp)
	mat.set_shader_parameter("merkez", ps)
	mat.set_shader_parameter("yaricap", (270.0 if isik else 125.0) * olcek)
	mat.set_shader_parameter("koyuluk", dk)
	mat.set_shader_parameter("isik", 1.0 if isik else 0.0)
	var al := 0.0
	if o.alarm.get("t", 0.0) > 0.0:
		al = 0.95 if sin(Time.get_ticks_msec() / 160.0) > 0.0 else 0.35
	mat.set_shader_parameter("alarm", al)
