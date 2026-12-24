// Su altı bölümünün arka planı: su yüzü, ışık huzmeleri, üç kat uzak kaya
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D gur : filter_nearest, repeat_enable;
uniform vec3 kam;
varying vec3 w;
float hs(vec2 p) { return texelFetch(gur, ivec2(floor(p)) & ivec2(255), 0).r; }
float sirt(float x, float s) {
	float i = floor(x), f = x - i; f = f * f * (3.0 - 2.0 * f);
	return mix(hs(vec2(i, s)), hs(vec2(i + 1.0, s)), f);
}
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = floor((w.xy) * 8.0) / 8.0;
	float d = -p.y;
	vec3 c = mix(vec3(0.17, 0.60, 0.62), vec3(0.030, 0.175, 0.230), pow(clamp(d / 36.0, 0.0, 1.0), 0.62));
	c += vec3(0.20, 0.34, 0.28) * exp(-d * 0.22) * (0.6 + 0.4 * sin(p.x * 0.35 + TIME * 0.4));
	for (int k = 0; k < 3; k++) {
		float fk = float(k);
		float x = p.x + kam.x * (0.55 - 0.18 * fk);          // yakın sıra daha hızlı kayar
		float h = mix(16.0, 25.0, fk / 2.0) + (sirt(x / (9.0 - fk * 2.0), 3.0 + fk * 9.0) - 0.5) * (15.0 - fk * 3.0) + (hs(vec2(floor(x * 1.0), 50.0 + fk)) - 0.5) * 1.6;
		h += kam.y * (0.18 - 0.05 * fk);
		if (d > h) {
			vec3 r = mix(vec3(0.045, 0.235, 0.285), vec3(0.020, 0.135, 0.180), fk / 2.0);
			c = mix(c, r * (0.92 + 0.16 * hs(vec2(floor(x * 2.0), floor(d * 2.0)))), 0.80);
			if (d < h + 0.35) c *= 1.18;
		}
	}
	c = mix(c, vec3(0.010, 0.034, 0.046), smoothstep(33.0, 40.0, d));
	float yz = 0.25 * sin(p.x * 0.8 + TIME * 1.1) + 0.2 * sin(p.x * 0.33 - TIME * 0.7);
	if (d < -0.1 + yz) c = vec3(0.10, 0.15, 0.22); else if (d < 0.12 + yz) c = vec3(0.66, 0.90, 0.90);
	ALBEDO = c;
}
