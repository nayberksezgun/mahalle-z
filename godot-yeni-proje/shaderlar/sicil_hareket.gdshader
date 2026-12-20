shader_type canvas_item;
// Sicil formu önizleme arka planı: akan sis, titreyen ateş, yanıp sönen kule ışığı, kıpırdayan bulutlar.
void fragment() {
	vec2 uv = UV;
	float sky = 1.0 - smoothstep(0.26, 0.36, uv.y);
	uv.x += sin(TIME * 0.35 + uv.y * 14.0) * 0.004 * sky;
	float fog = smoothstep(0.34, 0.42, UV.y) * (1.0 - smoothstep(0.50, 0.58, UV.y));
	fog += smoothstep(0.55, 0.62, UV.y) * (1.0 - smoothstep(0.70, 0.78, UV.y));
	uv.x += sin(TIME * 0.5 + UV.y * 22.0) * 0.006 * fog;
	uv.y += sin(TIME * 0.4 + UV.x * 9.0) * 0.002 * fog;
	vec4 c = texture(TEXTURE, uv);
	// ateş titremesi
	vec2 f = vec2(0.675, 0.835);
	float d = length((UV - f) * vec2(1.0, 0.56));
	float fl = 0.55 + 0.25 * sin(TIME * 13.0) + 0.12 * sin(TIME * 31.0 + 1.3) + 0.08 * sin(TIME * 7.0);
	c.rgb += vec3(1.0, 0.52, 0.12) * exp(-d * d * 900.0) * fl * 0.55;
	c.rgb += vec3(0.9, 0.4, 0.1) * exp(-d * d * 60.0) * fl * 0.10;
	// kule ışığı
	vec2 b = vec2(0.545, 0.098);
	float db = length((UV - b) * vec2(1.0, 0.56));
	float bl = step(fract(TIME * 0.7), 0.35);
	c.rgb += vec3(1.0, 0.1, 0.05) * exp(-db * db * 2500.0) * bl * 0.9;
	// bulut/duman parlaması
	float gl = 0.5 + 0.5 * sin(TIME * 0.6 + UV.x * 5.0);
	c.rgb += vec3(0.08, 0.03, 0.0) * sky * gl * 0.5;
	float fd = distance(UV, vec2(0.675, 0.835));
	COLOR = vec4(c.rgb * mix(0.55, 1.0, smoothstep(0.25, 0.0, fd)), c.a);
}
