// Su yüzünden inen ışık huzmeleri (öndeki saydam katman) ve fener konisi
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform sampler2D isik : filter_linear, repeat_disable;
uniform vec2 boy = vec2(132.0, 86.0);
uniform bool koni = false;
uniform vec3 renk = vec3(0.20, 0.36, 0.33);
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (koni) {
		float u = UV.x, v = abs(UV.y - 0.5) * 2.0;
		float g = pow(1.0 - u, 1.6) * smoothstep(1.0, 0.25, v) * smoothstep(0.0, 0.06, u);
		ALBEDO = renk * floor(g * 12.0) / 12.0;
	} else {
		float d = -w.y;
		float x = w.x - d * 0.34;
		float a = 0.0;
		a += max(0.0, sin(x * 0.55 + 0.5 * sin(TIME * 0.21)) - 0.45) * (0.8 + 0.2 * sin(TIME * 0.7 + x));
		a += max(0.0, sin(x * 1.37 + 1.7 + 0.6 * sin(TIME * 0.17)) - 0.62) * 0.9;
		a += max(0.0, sin(x * 0.23 + 0.4) - 0.5) * 0.8;
		float g = texture(isik, vec2(w.x / boy.x, (d + 2.0) / boy.y)).a;
		ALBEDO = renk * floor(a * 14.0) / 14.0 * exp(-max(d, 0.0) / 17.0) * smoothstep(0.02, 0.35, g) * step(0.0, d) * 1.5;
	}
}
