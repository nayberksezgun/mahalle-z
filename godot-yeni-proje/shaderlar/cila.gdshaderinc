// Görüntü cilası: hacimli ışık, dipte kararma, kenar ışığı, film eğrisi. mz_cila 0: eski görüntü
global uniform float mz_cila;

// Ortam ışığı: gökten soğuk, yerden sıcak yansıma
vec3 c_ortam(vec3 amb, vec3 n) {
	if (mz_cila < 0.5) return amb * (0.72 + 0.28 * n.y);
	float u = n.y * 0.5 + 0.5;
	return amb * mix(vec3(0.62, 0.56, 0.52), vec3(1.06, 1.10, 1.18), u) * (1.0 - 0.10 * abs(n.x));
}

// Yere yakın yerler ve nesnelerin dibi kararır, tepeler ışık alır
float c_dip(float y, vec3 n, float ust) {
	if (mz_cila < 0.5 || y < 0.03) return 1.0;
	float d = mix(0.58, 1.0, smoothstep(0.0, 0.85, y));
	d *= mix(0.86, 1.22, smoothstep(0.3, 4.2, y)) * mix(1.0, n.y > 0.5 ? 1.55 : 0.88, ust);
	return d;
}

// Ay / güneş arkadan vurunca silueti ayıran ince ışık
vec3 c_kenar(vec3 w, vec3 n, vec3 kam, vec3 gunes, vec3 amb, float guc) {
	if (mz_cila < 0.5) return vec3(0.0);
	vec3 v = normalize(kam - w);
	float r = pow(1.0 - max(dot(n, v), 0.0), 2.6);
	return (gunes * 0.85 + amb * 0.9) * r * guc * (0.35 + 0.65 * max(n.y + 0.35, 0.0));
}

vec3 c_son(vec3 c) {
	if (mz_cila < 0.5) return c;
	c = clamp(c * 1.02, vec3(0.0), vec3(1.0));
	c = mix(c, c * c * (3.0 - 2.0 * c), 0.42);   // koyular derin, aydınlık yerler canlı
	float l = dot(c, vec3(0.30, 0.59, 0.11));
	c *= 1.0 - 0.17 * smoothstep(0.48, 0.95, l);      // güneşli yerler patlamasın
	c += mix(vec3(-0.006, 0.001, 0.016), vec3(0.012, 0.005, -0.006), smoothstep(0.05, 0.50, l));   // koyular mavi, aydınlık sıcak
	return clamp(c, vec3(0.0), vec3(1.0));
}
