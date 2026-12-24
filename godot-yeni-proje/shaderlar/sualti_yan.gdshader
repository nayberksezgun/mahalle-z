// Su altı bölümü (yandan görünüş): kaya kesiti, dekor ve modeller. Işık haritası rgb: lambalar, a: su yüzünden süzülen ışık
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D isik : filter_linear, repeat_disable;
uniform sampler2D gur : filter_nearest, repeat_enable;
uniform vec2 boy = vec2(132.0, 86.0);
uniform bool arazi = false;
uniform float emit = 0.0;
uniform float sal = 0.0;
uniform float canak = 1.0;                       // lamba gücü (titreme, kapak alarmı)
global uniform vec4 mz_l0;                       // dalgıcın feneri: konum, yarıçap
global uniform vec3 mz_c0;
varying vec3 w;
varying vec3 wn;
float hs(vec2 p) { return texelFetch(gur, ivec2(floor(p)) & ivec2(255), 0).r; }
float ag(vec2 p, float t) {
	vec2 q = p + 0.55 * vec2(sin(p.y * 1.1 + t * 0.9), sin(p.x * 0.9 - t * 0.7));
	float a = abs(sin(q.x * 1.25 + t * 0.5) + sin(q.y * 1.45 - t * 0.6 + q.x * 0.5));
	float b = abs(sin(q.x * 0.9 - q.y * 1.1 + t * 0.4) + sin(q.y * 0.8 + q.x * 0.7 - t * 0.45));
	return smoothstep(0.0, 0.34, 0.34 - min(a, b));
}
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	if (sal > 0.0) {
		float f = MODEL_MATRIX[3].x * 0.7 + MODEL_MATRIX[3].z, h = max(0.0, w.y - MODEL_MATRIX[3].y);
		w.x += (sin(TIME * 0.85 + f + h * 0.9) + 0.35 * sin(TIME * 1.9 + f * 2.0 + h * 1.7)) * min(h * h, h * 2.2) * sal;
		w.y -= abs(sin(TIME * 0.85 + f)) * h * sal * 0.3;
	}
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(w, 1.0));
}
void fragment() {
	vec3 n = normalize(wn);
	float d = -w.y;
	vec3 c = COLOR.rgb;
	float ao = 1.0;
	vec3 lit_ek = vec3(0.0);
	vec4 L = texture(isik, vec2(w.x / boy.x, (d + 2.0) / boy.y));
	vec3 lm = L.rgb * L.rgb * 2.4 * canak;
	float derin = smoothstep(30.0, 38.0, d);      // mağaralar
	if (arazi) {
		ao = COLOR.r;
		vec2 q = n.y > 0.5 ? vec2(w.x, w.z) : (abs(n.x) > 0.5 ? vec2(w.z, w.y) : vec2(w.x, w.y));
		q = floor(q * 20.0 + n.xy * 0.02 + 0.001);
		float r1 = hs(q), r2 = hs(q / 3.0 + 40.0), r3 = hs(q / 8.0 + 90.0), r4 = hs(q / 22.0 + 17.0);
		if (n.y > 0.5) {                            // zemin
			float dal = sin((w.z * 1.4 + w.x * 0.25 + 0.3 * sin(w.x * 1.3)) * 7.0);
			c = mix(vec3(0.70, 0.63, 0.46), vec3(0.60, 0.55, 0.42), step(0.5, r3)) * (0.86 + 0.08 * floor(r1 * 3.0) + 0.06 * step(0.4, dal) - 0.08 * step(dal, -0.6));
			vec3 cak = mix(vec3(0.42, 0.47, 0.46), vec3(0.34, 0.39, 0.40), step(0.5, r3)) * (0.74 + 0.16 * floor(r1 * 3.0) + 0.14 * r2);
			c = mix(c, cak, step(0.45, derin + (r2 - 0.5) * 0.5));
			if (r1 > 0.985) c *= 1.35; else if (r1 < 0.015) c *= 0.6;
			if (r4 + r2 * 0.35 > (d < 30.0 ? 0.62 : 0.94)) c = mix(vec3(0.26, 0.40, 0.24), vec3(0.38, 0.52, 0.26), floor(r1 * 3.0) / 2.0);
		} else {                                    // kaya yüzü: katmanlar, çatlaklar, yosun
			float kat = floor(w.y * 4.0 + 1.2 * r4 + 0.6 * sin(w.x * 0.35)) ;
			float ks = fract(sin(kat * 12.9898) * 43.5);
			c = mix(vec3(0.44, 0.48, 0.46), vec3(0.34, 0.39, 0.40), ks) * (0.80 + 0.12 * floor(r1 * 3.0) + 0.12 * r2);
			c = mix(c, vec3(0.40, 0.36, 0.30) * (0.8 + 0.3 * r1), step(0.80, r4) * 0.7);
			if (r3 > 0.80 && r2 > 0.35) c *= 0.72;
			if (r2 > 0.93) c *= 1.22;
			float yo = hs(floor(vec2(w.x * 5.0, 7.0)));
			if (r3 * 0.6 + r2 * 0.5 > (d < 34.0 ? 0.74 : 0.92)) c = mix(vec3(0.22, 0.38, 0.26), vec3(0.34, 0.50, 0.28), r1);
			c *= mix(1.0, 0.92, yo);
		}
		if (w.z > 0.99 && n.z > 0.5) {              // kesit yüzü: içeri doğru kararan kaya
						c *= 0.80;
			lit_ek = vec3(0.075, 0.098, 0.104);
		}
	}
	vec3 gk = mix(vec3(0.42, 0.80, 0.78), vec3(0.24, 0.56, 0.66), smoothstep(6.0, 34.0, d)) * L.a;
	vec3 lit = gk * (0.62 + 0.55 * max(n.y, 0.0) + 0.16 * n.z) + mix(vec3(0.060, 0.100, 0.115), vec3(0.075, 0.118, 0.132), derin);
	lit += vec3(0.55, 0.85, 0.72) * ag(floor((w.xz * vec2(1.0, 1.3) + vec2(0.0, w.y * 0.8)) * 10.0) / 10.0, TIME) * L.a * (0.25 + 0.75 * max(n.y, 0.0)) * smoothstep(34.0, 6.0, d) * 0.9;
	lit += lit_ek + lm * (0.72 + 0.28 * n.y + 0.12 * n.z) * exp(min(0.0, w.z + 1.5) * 0.16);
	vec3 F = mz_l0.xyz - w; float fl = length(F);
	float fa = clamp(1.0 - fl / mz_l0.w, 0.0, 1.0);
	lit += mz_c0 * fa * fa * (0.30 + 0.70 * max(dot(n, F / max(fl, 0.01)), 0.0));
	c = c * lit * ao;
	c = mix(c, COLOR.rgb * (0.65 + 0.75 * canak), emit);
	// suyun pusu: arkaya gittikçe
	vec3 su = mix(mix(vec3(0.10, 0.42, 0.46), vec3(0.022, 0.135, 0.185), smoothstep(4.0, 34.0, d)), vec3(0.018, 0.062, 0.080), derin) + lm * 0.15;
	float pus = 1.0 - exp(min(0.0, w.z + 0.8) * mix(0.115, 0.075, derin));
	c = mix(c, su, pus * (1.0 - 0.8 * emit));
	ALBEDO = max(c, vec3(0.0));
}
