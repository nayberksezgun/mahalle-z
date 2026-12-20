shader_type canvas_item;
// Ön plan: alttan yükselen sis + kenar kararması. Karakterin ayaklarını sahneye gömer.
void fragment() {
	float h = smoothstep(0.58, 1.0, UV.y);
	float n = 0.65 + 0.25 * sin(TIME * 0.5 + UV.x * 7.0) + 0.1 * sin(TIME * 0.9 + UV.x * 15.0);
	vec3 fog = vec3(0.30, 0.38, 0.38);
	float a = h * 0.5 * n;
	vec2 q = UV - 0.5;
	float vg = smoothstep(0.28, 0.75, length(q * vec2(1.0, 0.85)));
	COLOR = vec4(mix(fog, vec3(0.02, 0.02, 0.02), vg), clamp(a + vg * 0.55, 0.0, 0.85));
}
