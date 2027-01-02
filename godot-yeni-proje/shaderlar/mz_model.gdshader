// Yeni düşük poligon karakter modelleri için: mz.gdshader ile aynı ışık/sis, albedo dokudan gelir.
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
global uniform vec4 mz_hava;    // ıslaklık, yağış, rüzgâr, bulut
global uniform vec4 mz_fen;     // el feneri: x, z, yön
global uniform vec3 mz_fenc;
global uniform vec4 mz_lamb;    // sokak lambaları: sabit, titreyen A, titreyen B
global uniform float mz_lambN;  // bölge boyu
global uniform sampler2D mz_lambT : filter_linear, repeat_disable;
global uniform sampler2D mz_gur : filter_linear, repeat_enable;   // 256x256 rastgele değerler

uniform sampler2D tex : filter_linear_mipmap, repeat_disable;
uniform bool occ = false;
uniform vec3 tint = vec3(1.0);
uniform float emit = 0.0;
uniform float kan = 0.0;   // üstüne sürülen kan

#include "res://shaderlar/cila.gdshaderinc"
varying vec3 wpos;
varying vec3 wnrm;

float hsh(vec2 p) {   // hazır gürültü dokusundan: telefonda sin'den çok daha ucuz
	return texelFetch(mz_gur, ivec2(floor(p)) & ivec2(255), 0).r;
}

float vno(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return textureLod(mz_gur, (i + f + 0.5) / 256.0, 0.0).r;   // tek okuma, aynı sonuç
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
	vec3 gun = mz_sun * max(dot(n, -mz_sun_dir), 0.0);
	if (mz_hava.w > 0.0) gun *= 1.0 - mz_hava.w * smoothstep(0.48, 0.70, vno(wpos.xz * 0.055 + TIME * vec2(0.035, 0.014)));   // geçen bulut
	vec3 lit = c_ortam(mz_amb, n) + gun * (mz_cila > 0.5 ? 1.18 : 1.0);
	vec4 L[4] = vec4[4](mz_l0, mz_l1, mz_l2, mz_l3);
	vec3 C[4] = vec3[4](mz_c0, mz_c1, mz_c2, mz_c3);
	for (int i = 0; i < 4; i++) {
		if (C[i].r <= 0.001) continue;
		vec3 lp = L[i].xyz - wpos;
		float d = length(lp);
		float a = max(0.0, 1.0 - d / max(L[i].w, 0.001));
		a *= a;
		lit += C[i] * a * (0.4 + 0.6 * max(dot(n, lp / max(d, 0.001)), 0.0));
	}
	if (mz_lamb.w > 0.01) {   // sokak lambaları
		vec3 lt = textureLod(mz_lambT, (wpos.xz + 8.0) / (mz_lambN + 16.0), 0.0).rgb;
		float ly = (0.60 + 0.40 * n.y) * clamp(1.0 - (wpos.y - 2.4) * 0.7, 0.12, 1.0);
		lit += (vec3(1.28, 0.86, 0.46) * lt.r * mz_lamb.x + vec3(0.94, 1.08, 0.94) * (lt.g * mz_lamb.y + lt.b * mz_lamb.z)) * ly;
	}
	if (mz_fenc.x > 0.01) {   // el feneri konisi
		vec2 fv = wpos.xz - mz_fen.xy;
		float fd = max(length(fv), 0.05);
		float fa = smoothstep(0.80, 0.95, dot(fv / fd, mz_fen.zw)) * clamp(1.0 - fd / 11.5, 0.0, 1.0) * (0.35 + 0.65 * smoothstep(0.4, 3.2, fd));
		lit += mz_fenc * fa * (0.45 + 0.55 * max(dot(n, normalize(vec3(-fv.x, 1.3, -fv.y))), 0.0));
	}
	vec3 base = texture(tex, UV).rgb * tint;
	if (kan > 0.0) {
		vec2 ku = floor(UV * 90.0);
		if (vno(ku * 0.16) * 0.75 + hsh(ku) * 0.25 < kan * 0.62) base = mix(base, vec3(0.27, 0.055, 0.045) * (0.75 + 0.5 * hsh(ku + 5.0)), 0.86);
	}
	vec3 col = mix(base * lit, base, emit);
	col = c_son(col + base * c_kenar(wpos, n, CAMERA_POSITION_WORLD, mz_sun, mz_amb, 2.2) * (1.0 - emit));
	float f = clamp((distance(wpos, CAMERA_POSITION_WORLD) - mz_fog_near) / (mz_fog_far - mz_fog_near), 0.0, 1.0);
	col = mix(col, mz_fog_color, f);
	ALBEDO = col;
}
