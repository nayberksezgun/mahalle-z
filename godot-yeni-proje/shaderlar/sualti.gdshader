// Su altı bölgesi: yukarıdan süzülen ışık, dipte gezinen ışık ağı, derinliğe göre koyulaşan su, lamba haritası
shader_type spatial;
render_mode unshaded, cull_disabled;
global uniform vec3 mz_player;
uniform sampler2D isik : filter_linear, repeat_disable;    // renkli lamba haritası (kök alınmış)
uniform sampler2D yer : filter_nearest, repeat_disable;    // G: çayır, B: patika/çamur
uniform vec2 boy = vec2(48.0, 114.0);
uniform float zemin = 0.0;
uniform float emit = 0.0;
uniform float sal = 0.0;
uniform float sis0 = 13.0;
uniform float sis1 = 30.0;
uniform vec2 odak = vec2(0.0);
uniform vec4 fener = vec4(0.0);   // dalgıcın feneri: x, z, yarıçap, güç
uniform float genel = 0.0;       // 1: kuş bakışı resim (sis yok)
uniform sampler2D mz_gur2 : filter_nearest, repeat_enable;
varying vec3 w;
varying vec3 wn;
float hs(vec2 p) { return texelFetch(mz_gur2, ivec2(floor(p)) & ivec2(255), 0).r; }
float ag(vec2 p, float t) {     // ışık ağı: iki dalganın kesiştiği ince parlak çizgiler
	vec2 q = p + 0.55 * vec2(sin(p.y * 1.1 + t * 0.9), sin(p.x * 0.9 - t * 0.7));
	float a = abs(sin(q.x * 1.25 + t * 0.5) + sin(q.y * 1.45 - t * 0.6 + q.x * 0.5));
	float b = abs(sin(q.x * 0.9 - q.y * 1.1 + t * 0.4) + sin(q.y * 0.8 + q.x * 0.7 - t * 0.45));
	return smoothstep(0.34, 0.0, min(a, b));
}
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	if (sal > 0.0) {
		float f = MODEL_MATRIX[3].x * 0.5 + MODEL_MATRIX[3].z * 0.35, h = max(0.0, w.y - MODEL_MATRIX[3].y);
		w.xz += vec2(sin(TIME * 0.9 + f + h * 1.5), 0.6 * cos(TIME * 0.7 + f + h * 1.2)) * h * h * sal;
	}
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(w, 1.0));
}
void fragment() {
	vec3 n = normalize(wn);
	vec2 q = floor(w.xz * 10.0 + 0.001);
	vec3 c = COLOR.rgb;
	if (zemin > 0.5 && n.y > 0.9) {
		vec4 y = texture(yer, w.xz / boy);
		float r1 = hs(q), r2 = hs(q / 3.0 + 40.0), r3 = hs(q / 9.0 + 90.0);
		if (zemin > 1.5) {      // kaya üstü: yosun ve kum tozu
			c = mix(vec3(0.30, 0.36, 0.34), vec3(0.24, 0.37, 0.28), step(0.52, r3 * 0.6 + r2 * 0.45)) * (0.80 + 0.16 * floor(r1 * 3.0) + 0.14 * r2);
		} else {
			float dal = sin((w.z + 0.5 * sin(w.x * 0.8) + 0.25 * sin(w.x * 2.1)) * 5.2);      // kum dalgaları
			c = mix(vec3(0.52, 0.49, 0.36), vec3(0.45, 0.43, 0.33), step(0.5, r3)) * (0.88 + 0.07 * floor(r1 * 3.0) + 0.05 * step(0.35, dal) - 0.07 * step(dal, -0.55));
			if (r1 > 0.985) c = vec3(0.66, 0.63, 0.52);
			else if (r1 < 0.012) c = vec3(0.24, 0.26, 0.25);
			if (y.g > 0.5 && r2 + r1 * 0.5 > 0.45) c = mix(vec3(0.22, 0.33, 0.20), vec3(0.30, 0.42, 0.22), r1);
			c = mix(c, vec3(0.31, 0.32, 0.28) * (0.85 + 0.25 * r1), step(0.62, y.b + r2 * 0.28) * 0.75 + step(0.86, y.b + r2 * 0.2) * 0.15);
		}
	} else if (zemin > 1.5) {  // kaya yüzü: yatay katmanlar
		vec2 p = vec2(floor((abs(n.x) > 0.5 ? w.z : w.x) * 10.0), floor(w.y * 10.0));
		c = mix(vec3(0.27, 0.31, 0.30), vec3(0.21, 0.25, 0.25), step(0.5, hs(vec2(p.x / 6.0, p.y / 3.0) + 20.0))) * (0.78 + 0.16 * floor(hs(p) * 3.0));
		if (hs(vec2(p.x / 2.0, p.y / 2.0) + 60.0) > 0.88) c = vec3(0.20, 0.34, 0.24);
	}
	float der = clamp((boy.y - w.z) / boy.y, 0.0, 1.0);                       // güneyde sığ, adaya doğru derin
	vec3 su = mix(vec3(0.040, 0.215, 0.265), vec3(0.012, 0.070, 0.105), der);
	vec3 lit = mix(vec3(0.24, 0.47, 0.50), vec3(0.115, 0.235, 0.30), der) * (0.70 + 0.30 * n.y);
	lit += mix(vec3(0.42, 0.62, 0.56), vec3(0.10, 0.20, 0.22), sqrt(der)) * max(dot(n, vec3(0.18, 0.95, 0.24)), 0.0) * 0.75;
	vec2 kq = floor(w.xz * 8.0 + n.xz * w.y * 4.0) / 8.0;
	lit += vec3(0.46, 0.72, 0.62) * ag(kq, TIME) * (0.30 + 0.70 * max(n.y, 0.0)) * mix(0.95, 0.10, smoothstep(0.0, 0.85, der));
	vec3 lm = texture(isik, w.xz / boy).rgb;
	lit += lm * lm * 2.2 * (0.55 + 0.45 * n.y) * clamp(1.0 - (w.y - 2.6) * 0.5, 0.15, 1.0);
	float fu = clamp(1.0 - length(w.xz - fener.xy) / max(fener.z, 0.01), 0.0, 1.0);
	lit += vec3(1.15, 0.86, 0.46) * fu * fu * fener.w * (0.5 + 0.5 * n.y);
	c = c * lit + COLOR.rgb * emit;
	float d = genel > 0.5 ? 0.0 : length((w.xz - odak) * vec2(1.0, 0.85));
	c = mix(c, su, max(clamp((d - sis0) / (sis1 - sis0), 0.0, 1.0) * (1.0 - 0.75 * clamp(emit, 0.0, 1.0)), genel * 0.10));
	c = mix(c, su * 1.25, clamp((w.y - 1.2) * 0.045, 0.0, 0.3) * (1.0 - step(0.5, emit)));
	ALBEDO = max(c, vec3(0.0));
}
