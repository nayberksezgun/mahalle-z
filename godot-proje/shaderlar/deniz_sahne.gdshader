// Tekne sahnesinin gece denizi: piksel piksel dalga, ay yolu, köpük; alttan bakınca ay ışığı süzülür
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 koyu = vec3(0.060, 0.125, 0.185);
uniform vec3 acik = vec3(0.150, 0.265, 0.335);
uniform vec3 sis = vec3(0.10, 0.15, 0.22);
uniform vec3 ay = vec3(0.86, 0.88, 0.74);
uniform float sisy = 95.0;
uniform float zaman = 0.0;
uniform float ay_x = -9.0;
uniform vec4 tekne = vec4(0.0, 0.0, 0.0, 1.0);   // x, z, yön, görünürlük
uniform vec4 halka = vec4(0.0);                   // sıçrama: x, z, yarıçap, güç
uniform float alttan = 0.0;
uniform float kuru = 0.0;                         // 1: teknenin içinde deniz görünmez
varying vec3 w;
float hs(vec2 p) { return fract(sin(dot(floor(p), vec2(127.1, 311.7))) * 43758.5453); }
float dalga(vec2 p, float t) {
	return 0.10 * sin(p.x * 0.55 + t * 1.1) + 0.12 * sin(p.y * 0.42 - t * 0.9 + p.x * 0.15) + 0.05 * sin(p.x * 1.3 - p.y * 0.9 + t * 1.7);
}
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += dalga(w.xz, zaman);
	w.y += dalga(w.xz, zaman);
}
void fragment() {
	vec2 q = floor(w.xz * 9.0) / 9.0;
	float h = dalga(q, zaman) + 0.05 * sin(q.x * 3.1 + zaman * 2.1 + sin(q.y * 2.3)) + 0.04 * sin(q.y * 4.3 - zaman * 1.6);
	float b = floor(clamp(h * 2.4 + 0.45, 0.0, 1.0) * 5.0) / 5.0;
	vec3 c = mix(koyu, acik, b);
	float d = distance(w, CAMERA_POSITION_WORLD);
	if (alttan < 0.5) {
		float yol = abs(q.x - mix(CAMERA_POSITION_WORLD.x, ay_x, clamp((CAMERA_POSITION_WORLD.z - q.y) / 110.0, 0.0, 1.0)));   // ay yolu
		float g = smoothstep(7.0, 0.0, yol);
		if (hs(q * 9.0 + 0.5 + floor(zaman * 5.0) * 17.0) < g * 0.42 && h > 0.0) c = mix(c, ay, 0.75);
		vec2 u = q - tekne.xy;
		float cs = cos(tekne.z), sn = sin(tekne.z);
		u = vec2(u.x * cs - u.y * sn, u.x * sn + u.y * cs);
		float e = length(u * vec2(1.0 / 1.55, 1.0 / 3.5));
		if (kuru > 0.5 && length(vec2(u.x / 1.18, max(abs(u.y + 0.2) - 1.6, 0.0) / 1.5)) < 0.98) discard;
		if (tekne.w > 0.02 && e > 0.8 && e < 1.0 + 0.24 * tekne.w && hs(q * 9.0 + 0.5 + floor(zaman * 3.0)) < 0.62 * tekne.w) c = vec3(0.62, 0.72, 0.74);
		float iz = u.y - 3.0;                                                     // dümen suyu
		if (tekne.w > 0.6 && iz > 0.0 && iz < 14.0 && abs(abs(u.x) - 0.5 - iz * 0.13) < 0.22 && hs(q * 9.0 + 0.5 + floor(zaman * 4.0) * 3.0) < 0.55 - iz * 0.03) c = vec3(0.50, 0.62, 0.66);
		float r = abs(length(q - halka.xy) - halka.z);
		if (halka.w > 0.02 && r < 0.35 && hs(q * 9.0 + 0.5) < halka.w) c = vec3(0.74, 0.82, 0.82);
		c = mix(c, sis, clamp((d - 14.0) / (sisy - 14.0), 0.0, 1.0));
	} else {
		float r = length(q - vec2(ay_x, 0.0));
		c = mix(vec3(0.05, 0.17, 0.22), vec3(0.45, 0.72, 0.70), smoothstep(13.0, 0.5, r + h * 9.0));
		if (h > 0.12 && r < 15.0) c += 0.12 * smoothstep(15.0, 2.0, r);
		c = mix(c, vec3(0.018, 0.070, 0.098), clamp((d - 5.0) / 24.0, 0.0, 1.0));
	}
	ALBEDO = pow(c, vec3(1.45));
}
