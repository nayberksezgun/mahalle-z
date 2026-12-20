shader_type canvas_item;
// Sicil formu önizleme arka planı (orman + varil ateşi): sallanan ağaç tepeleri, akan sis, titreyen ateş, uçuşan kıvılcımlar.
void fragment() {
	vec2 uv = UV;
	float tepe = 1.0 - smoothstep(0.25, 0.8, uv.y);
	uv.x += sin(TIME * 0.9 + uv.y * 7.0) * 0.004 * tepe;
	uv.x += sin(TIME * 0.5 + uv.y * 19.0) * 0.003 * smoothstep(0.5, 0.75, UV.y) * (1.0 - smoothstep(0.75, 0.85, UV.y));
	vec4 c = texture(TEXTURE, uv);
	// akan sis
	float sis = smoothstep(0.52, 0.62, UV.y) * (1.0 - smoothstep(0.68, 0.8, UV.y));
	float n = 0.5 + 0.5 * sin(UV.x * 9.0 - TIME * 0.45) * sin(UV.x * 4.0 + TIME * 0.2 + UV.y * 8.0);
	c.rgb += vec3(0.55, 0.65, 0.62) * sis * n * 0.16;
	// ateş titremesi
	vec2 f = vec2(0.73, 0.78);
	float d = length((UV - f) * vec2(1.0, 0.72));
	float fl = 0.55 + 0.25 * sin(TIME * 13.0) + 0.12 * sin(TIME * 31.0 + 1.3) + 0.08 * sin(TIME * 7.0);
	c.rgb += vec3(1.0, 0.52, 0.12) * exp(-d * d * 260.0) * fl * 0.35;
	c.rgb += vec3(0.9, 0.4, 0.1) * exp(-d * d * 22.0) * fl * 0.16;
	// kıvılcımlar
	for (int i = 0; i < 7; i++) {
		float fi = float(i);
		float t = fract(TIME * (0.16 + 0.03 * fi) + fi * 0.37);
		vec2 p = vec2(f.x + sin(fi * 2.7 + TIME * 1.3 + t * 6.0) * 0.06 * t, f.y - 0.05 - t * 0.42);
		float k = step(abs(UV.x - p.x), 0.008) * step(abs(UV.y - p.y), 0.006) * (1.0 - t);
		c.rgb += vec3(1.0, 0.7, 0.25) * k;
	}
	COLOR = c;
}
