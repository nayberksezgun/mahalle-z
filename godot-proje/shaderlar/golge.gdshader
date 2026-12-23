// Yerdeki yuvarlak gölge: yalnız bina içinde ve düşük grafikte; dışarıda golge_yer kullanılır.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

global uniform vec4 mz_golge;
uniform float alpha = 0.35;
uniform float sabit = 0.0;

void vertex() {
	if (mz_golge.w < 0.01 && sabit < 0.5) POSITION = vec4(2.0, 2.0, 2.0, 1.0);
	else POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
}

void fragment() {
	ALBEDO = vec3(0.0);
	ALPHA = alpha * max(mz_golge.w, sabit);
}
