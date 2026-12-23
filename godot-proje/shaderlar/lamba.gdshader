// Sokak lambası ışığı: ampul (vertex rengi beyaz), hale ve ışık huzmesi. INSTANCE renk kanalı hangi lambanın yandığını seçer.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled;

global uniform vec4 mz_lamb;   // sabit, titreyen A, titreyen B, gece mi
global uniform float mz_fog_near;
global uniform float mz_fog_far;
varying vec3 renk;
varying float ff;

void vertex() {
	float s = dot(COLOR.rgb, mz_lamb.xyz);
	renk = mix(vec3(0.78, 0.92, 0.80), vec3(1.0, 0.70, 0.34), COLOR.r) * s;
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 w;
	if (UV2.x > 0.5) {   // hale: kameraya dönük
		w = o + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) + INV_VIEW_MATRIX[2].xyz * 0.25;
	} else w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	ff = 1.0 - clamp((distance(w, CAMERA_POSITION_WORLD) - mz_fog_near) / (mz_fog_far - mz_fog_near), 0.0, 1.0);
	POSITION = s < 0.02 ? vec4(2.0, 2.0, 2.0, 1.0) : PROJECTION_MATRIX * (VIEW_MATRIX * vec4(w, 1.0));
}

void fragment() {
	float a;
	if (UV2.x > 0.5) {
		vec2 q = (floor(UV * 18.0) + 0.5) / 18.0 - 0.5;   // piksel hale
		float r = length(q) * 2.0;
		a = pow(max(0.0, 1.0 - r), 2.2) * 0.75;
	} else if (UV2.y > 0.5) a = 0.95;      // ampul
	else a = pow(1.0 - UV.y, 1.6) * 0.13;   // huzme: aşağı doğru söner
	ALBEDO = renk * a * mix(0.4, 1.0, ff);
}
