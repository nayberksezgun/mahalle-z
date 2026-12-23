// Yerdeki kan lekesi: altındaki zemini koyultur, ışığı ve sisi zeminden alır.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mul;

varying vec3 wp;
varying vec2 orta;
varying vec4 oz;   // x: insan mı, y: yarıçap, z: tohum, w: görünürlük

float hsh(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	orta = MODEL_MATRIX[3].xz;
	oz = INSTANCE_CUSTOM;
}

void fragment() {
	vec2 q = floor(wp.xz * 12.0) / 12.0 - orta;
	float r = max(oz.y, 0.01);
	float a = atan(q.y, q.x);
	float kol = 0.62 + 0.20 * sin(a * 3.0 + oz.z * 9.0) + 0.16 * sin(a * 7.0 + oz.z * 31.0);   // düzensiz kenar
	float d = length(q) / r;
	float g = hsh(q * 12.0 + oz.z * 17.0);
	float v = step(d, kol) + step(0.93, g) * step(d, 1.0);   // ana leke + sıçrayan damlalar
	vec3 c = mix(vec3(0.60, 0.25, 0.19), vec3(0.72, 0.19, 0.16), oz.x) * (0.85 + 0.3 * g);
	if (d < kol * 0.55) c *= 0.84;
	ALBEDO = mix(vec3(1.0), c, clamp(v, 0.0, 1.0) * oz.w);
}
