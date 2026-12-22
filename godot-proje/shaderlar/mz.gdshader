// Web sürümündeki ışık/sis hesabının birebir aynısı (engine.js FS).
shader_type spatial;
render_mode unshaded, cull_disabled;

global uniform vec3 mz_sun_dir;
global uniform vec3 mz_sun;
global uniform vec3 mz_amb;
global uniform vec3 mz_fog_color;
global uniform float mz_fog_near;
global uniform float mz_fog_far;
global uniform vec3 mz_player;
global uniform vec4 mz_l0;
global uniform vec4 mz_l1;
global uniform vec4 mz_l2;
global uniform vec4 mz_l3;
global uniform vec3 mz_c0;
global uniform vec3 mz_c1;
global uniform vec3 mz_c2;
global uniform vec3 mz_c3;

uniform sampler2D atlas : filter_nearest, repeat_disable;
uniform bool use_tex = false;
uniform bool occ = false;
uniform vec3 tint = vec3(1.0);
uniform float emit = 0.0;
uniform float mz_hapis = 0.0;   // 0 kapalı, 1 avlu, 2 mutfak/bodrum, 3 B Blok, 4 müdür katı (yeni hapishane görünümü)

varying vec3 wpos;
varying vec3 wnrm;

float hsh(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

bool kutuda(vec2 p, vec4 r) {
	return p.x > r.x && p.y > r.y && p.x < r.z && p.y < r.w;
}

// Hapishane boyası: duvar alt yarısı yeşil yağlı boya, üstü kirli krem; zemin karo; avlu beton
vec3 hapis_boya(vec3 b, vec3 w, vec3 n) {
	vec2 q = w.xz;
	bool ic = mz_hapis > 1.5;
	if (!ic) {
		if (!kutuda(q, vec4(51.6, 59.6, 120.4, 112.4))) return b;
		ic = kutuda(q, vec4(54.8, 60.2, 69.2, 90.2)) || kutuda(q, vec4(71.8, 63.8, 90.2, 78.2)) || kutuda(q, vec4(71.8, 101.8, 80.2, 109.2)) || kutuda(q, vec4(91.8, 98.8, 106.2, 108.2));
	}
	bool yatakli = mz_hapis > 2.5 && mz_hapis < 3.5;
	if (mz_hapis < 1.5) yatakli = kutuda(q, vec4(54.8, 60.2, 69.2, 90.2)) && !kutuda(q, vec4(60.2, 60.2, 63.8, 90.2));
	bool celik = !yatakli && mz_hapis < 2.5;
	bool ahsap = b.r > b.b * 1.75 && b.r > 0.2;
	if (abs(n.y) < 0.4) {
		if (!ic) return b;
		vec2 u = vec2(abs(n.x) > 0.5 ? w.z : w.x, w.y);
		float g = hsh(floor(u * 10.0));
		float g2 = hsh(floor(u * vec2(1.6, 2.2)) + 7.0);
		if (ahsap && w.y < 0.95 && (yatakli || celik)) return vec3(0.25, 0.27, 0.29) * (0.85 + 0.3 * g);
		if (ahsap) return b;
		vec3 c;
		if (w.y < 0.14) c = vec3(0.13, 0.13, 0.12);
		else if (w.y < 1.15) c = mix(vec3(0.25, 0.37, 0.31), vec3(0.20, 0.30, 0.26), g2);
		else if (w.y < 1.24) c = vec3(0.14, 0.20, 0.17);
		else c = mix(vec3(0.60, 0.58, 0.49), vec3(0.50, 0.48, 0.40), g2);
		if (g2 > 0.86 && g > 0.45) c = vec3(0.40, 0.38, 0.34);   // dökülmüş boya
		return c * (0.9 + 0.16 * g);
	}
	if (n.y > 0.4) {
		float g = hsh(floor(q * 10.0));
		if (w.y > 1.6 || (w.y > 0.95 && !ahsap)) return ic ? vec3(0.44, 0.43, 0.38) * (0.92 + 0.14 * g) : b;
		if (w.y > 0.12) {
			if (ic && ahsap && celik) return vec3(0.46, 0.49, 0.50) * (0.9 + 0.14 * g);   // paslanmaz tezgâh
			if (ic && ahsap && yatakli && w.y < 0.95) {   // ranza: battaniye
				float s = mod(floor(q.y * 5.0), 6.0);
				return (s < 1.0 ? vec3(0.62, 0.60, 0.54) : vec3(0.23, 0.29, 0.37)) * (0.9 + 0.16 * g);
			}
			return b;
		}
		if (ic) {
			vec2 k = floor(q);
			vec2 f = fract(q);
			float cek = mod(k.x + k.y, 2.0);
			vec3 c = mix(vec3(0.40, 0.41, 0.37), vec3(0.30, 0.32, 0.30), cek);
			if (f.x < 0.07 || f.y < 0.07) c *= 0.66;
			float kir = hsh(floor(q * 0.5) + 3.0);
			if (hsh(k + 11.0) > 0.93 && hsh(floor(q * 5.0)) > 0.72) c = vec3(0.24, 0.23, 0.20);   // kırık karo
			return c * (0.86 + 0.14 * g) * (0.88 + 0.16 * kir);
		}
		// avlu betonu: 4 metrelik dökme plakalar, derz ve sarı çizgi
		vec2 f = mod(q, 4.0);
		vec3 c = vec3(0.41, 0.40, 0.37) * (0.92 + 0.12 * hsh(floor(q / 4.0)));
		if (f.x < 0.1 || f.y < 0.1) c *= 0.7;
		if (hsh(floor(q * 5.0)) > 0.965) c *= 0.8;
		return c * (0.92 + 0.12 * g);
	}
	return b;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	if (occ) {
		vec2 dd = (wpos.xz - mz_player.xz) * vec2(1.0, 0.7);
		if (wpos.z > mz_player.z + 0.5 && wpos.y > 1.1 && length(dd) < 3.4) {
			if (mod(floor(FRAGCOORD.x) + floor(FRAGCOORD.y), 2.0) < 1.0) discard;
		}
	}
	vec3 n = normalize(wnrm);
	vec3 lit = mz_amb * (0.72 + 0.28 * n.y) + mz_sun * max(dot(n, -mz_sun_dir), 0.0);
	vec4 L[4] = vec4[4](mz_l0, mz_l1, mz_l2, mz_l3);
	vec3 C[4] = vec3[4](mz_c0, mz_c1, mz_c2, mz_c3);
	for (int i = 0; i < 4; i++) {
		vec3 lp = L[i].xyz - wpos;
		float d = length(lp);
		float a = max(0.0, 1.0 - d / max(L[i].w, 0.001));
		a *= a;
		lit += C[i] * a * (0.4 + 0.6 * max(dot(n, lp / max(d, 0.001)), 0.0));
	}
	vec3 vc = COLOR.rgb;
	vec3 base = vc * tint;
	if (use_tex) {
		vec4 tx = texture(atlas, UV);
		float lm = clamp(dot(vc, vec3(0.333)) * 1.5, 0.35, 1.0);
		base = mix(tx.rgb * lm * tint, vc * tint * tx.rgb * 1.12, tx.a);
	}
	if (mz_hapis > 0.5 && use_tex) base = hapis_boya(base, wpos, n);
	vec3 col = mix(base * lit, base, emit);
	float f = clamp((distance(wpos, CAMERA_POSITION_WORLD) - mz_fog_near) / (mz_fog_far - mz_fog_near), 0.0, 1.0);
	col = mix(col, mz_fog_color, f);
	ALBEDO = col;
}
