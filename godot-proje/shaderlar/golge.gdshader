// Yerdeki yuvarlak gölge (web: siyah, yarı saydam).
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform float alpha = 0.35;

void fragment() {
	ALBEDO = vec3(0.0);
	ALPHA = alpha;
}
