shader_type canvas_item;
// Karakteri sahneye uydurur: renk tonu, soğuk ortam, ateşten sıcak ışık, alt sis.
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float l = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	vec3 g = mix(vec3(l), c.rgb, 0.95);
	g *= vec3(1.05, 1.05, 1.05);
	float fl = 0.8 + 0.2 * sin(TIME * 13.0) * sin(TIME * 5.0 + 1.0);
	float warm = smoothstep(0.35, 1.0, UV.x) * smoothstep(0.45, 1.0, UV.y);
	g += vec3(0.32, 0.15, 0.04) * warm * fl * (0.4 + l);
	g += vec3(0.05, 0.10, 0.12) * (1.0 - UV.y) * 0.5;
	COLOR = vec4(g, c.a);
}
