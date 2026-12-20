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

varying vec3 wpos;
varying vec3 wnrm;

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
	vec3 col = mix(base * lit, base, emit);
	float f = clamp((distance(wpos, CAMERA_POSITION_WORLD) - mz_fog_near) / (mz_fog_far - mz_fog_near), 0.0, 1.0);
	col = mix(col, mz_fog_color, f);
	ALBEDO = col;
}
