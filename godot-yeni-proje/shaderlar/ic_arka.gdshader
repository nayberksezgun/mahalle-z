shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Evin içindeyken odanın çevresi: dışarının bulanık, puslu görüntüsü (kodlar/ic_arka.gd)
uniform sampler2D dis : source_color, filter_linear, repeat_disable;
uniform float en_boy = 0.5;
uniform vec3 pus : source_color = vec3(0.42, 0.47, 0.50);
uniform float parlak = 1.0;

void fragment() {
	vec3 c = vec3(0.0);
	for (int i = 0; i < 20; i++) {
		float r = sqrt((float(i) + 0.5) / 20.0) * 0.016;
		float a = float(i) * 2.39996;
		c += texture(dis, clamp(SCREEN_UV + vec2(cos(a) * r, sin(a) * r * en_boy), vec2(0.002), vec2(0.998))).rgb;
	}
	c /= 20.0;
	float l = dot(c, vec3(0.30, 0.59, 0.11));
	c = mix(c, vec3(l), 0.30);
	vec2 q = SCREEN_UV * vec2(1.0, 1.0 / en_boy);
	float s = 0.5 + 0.5 * sin(q.x * 5.0 + TIME * 0.13 + 1.6 * sin(q.y * 3.1 - TIME * 0.09)) * sin(q.y * 4.2 + TIME * 0.07);
	c = mix(c, pus, 0.24 + 0.22 * s);
	ALBEDO = c * parlak;
}
