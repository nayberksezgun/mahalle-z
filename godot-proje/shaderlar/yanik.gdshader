// Yanık toprak: altındaki zemini koyultur, kenarı düzensiz ve pikselli.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mul;

global uniform sampler2D mz_gur : filter_linear, repeat_enable;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 q = floor(wp.xz * 10.0) / 10.0;
	float g = texelFetch(mz_gur, ivec2(floor(wp.xz * 10.0)) & ivec2(255), 0).r;
	float n = textureLod(mz_gur, q * 0.7 / 256.0 * 1.3, 0.0).r;
	float d = length((UV - 0.5) * 2.0) + (n - 0.5) * 0.55 + (g - 0.5) * 0.22;
	float a = d < 0.62 ? 0.62 : (d < 0.86 ? 0.36 : 0.0);
	ALBEDO = mix(vec3(1.0), vec3(0.30, 0.26, 0.23) * (0.85 + 0.3 * g), a);
}
