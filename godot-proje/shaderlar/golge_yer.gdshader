// Gerçek gölge: modelin kendisi güneş yönünde yere serilir. Şablon tamponu sayesinde üst üste binen
// parçalar iki kez koyulaşmaz.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;
stencil_mode read, write, compare_not_equal, 1;

global uniform vec4 mz_golge;      // x,z: metre başına kayma, z: koyuluk, w: yuvarlak gölge payı
global uniform vec4 mz_hava;       // ıslaklık, yağış, rüzgâr, bulut
global uniform float mz_fog_near;
global uniform float mz_fog_far;
uniform float sal = 0.0;

varying float ff;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 k = MODEL_MATRIX[3].xyz;
	float h = max(w.y, 0.0);
	if (sal > 0.0) {
		float f = k.x * 0.45 + k.z * 0.31;
		w.xz += vec2(sin(TIME * 1.25 + f) + 0.4 * sin(TIME * 2.9 + f * 2.0), 0.5 * cos(TIME * 1.05 + f)) * h * h * sal * mz_hava.z;
	}
	w.xz += mz_golge.xy * h;
	w.y = 0.022;
	ff = clamp((distance(w, CAMERA_POSITION_WORLD) - mz_fog_near) / (mz_fog_far - mz_fog_near), 0.0, 1.0);
	POSITION = mz_golge.z < 0.01 ? vec4(2.0, 2.0, 2.0, 1.0) : PROJECTION_MATRIX * (VIEW_MATRIX * vec4(w, 1.0));
}

void fragment() {
	ALBEDO = vec3(0.01, 0.015, 0.04);
	ALPHA = mz_golge.z * (1.0 - ff);
}
