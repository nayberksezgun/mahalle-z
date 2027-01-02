// Web sürümündeki ışık/sis hesabının birebir aynısı (engine.js FS).
shader_type spatial;
render_mode unshaded, cull_disabled;

global uniform vec3 mz_sun_dir;
global uniform vec3 mz_sun;
global uniform vec3 mz_amb;
global uniform vec3 mz_fog_color;
global uniform float mz_fog_near;
global uniform float mz_fog_far;
global uniform vec3 mz_player;
global uniform vec4 mz_l0;
global uniform vec4 mz_l1;
global uniform vec4 mz_l2;
global uniform vec4 mz_l3;
global uniform vec3 mz_c0;
global uniform vec3 mz_c1;
global uniform vec3 mz_c2;
global uniform vec3 mz_c3;
global uniform vec4 mz_hava;    // ıslaklık, yağış, rüzgâr, bulut
global uniform vec4 mz_fen;     // el feneri: x, z, yön
global uniform vec3 mz_fenc;
global uniform vec4 mz_lamb;    // sokak lambaları: sabit, titreyen A, titreyen B
global uniform vec4 mz_alrm;    // tesisteki alarm ışığının rengi (haritanın 4. kanalı)
global uniform float mz_lambN;  // bölge boyu
global uniform sampler2D mz_lambT : filter_linear, repeat_disable;
global uniform sampler2D mz_gur : filter_linear, repeat_enable;   // 256x256 rastgele değerler

uniform sampler2D atlas : filter_nearest, repeat_disable;
uniform bool use_tex = false;
uniform bool occ = false;
uniform vec3 tint = vec3(1.0);
uniform float emit = 0.0;
uniform float sal = 0.0;         // rüzgârda sallanma (ağaç, çalı, ot)

uniform float mz_pencere = 0.0;  // 1: yüksek bina, oyuncu arkasında kalınca görüş penceresi açılır
uniform float mz_zemin = 0.0;    // 1: bölge zemini (piksel çimen, asfalt, kaldırım) ve düz yüzeylere piksel doku
uniform sampler2D mz_sil : filter_nearest, hint_default_black;   // eski araç/yıkıntı modellerinin kesildiği yerler
uniform float mz_silN = 0.0;
uniform vec4 mz_yol[2];           // haritada çizilmemiş eski karayolu: x0, z0, x1, z1
uniform float mz_deniz = 0.0;    // deniz yüzeyi: kıyıdaki beyaz basamaklar yerine sığ su
uniform float mz_nokta = 0.0;    // eşyalara piksel doku miktarı
uniform int mz_desen = 0;        // bina içi: 1 parke 2 fayans 3 halı 4 beton 5 muşamba | 11 kâğıt+lambri 12 çini+sıva 13 iki renk boya 14 tuğla 15 sıva
uniform vec3 mz_r1 = vec3(0.5);
uniform vec3 mz_r2 = vec3(0.4);
uniform float mz_yik = 0.0;      // dökülme miktarı
uniform float mz_yan = 0.0;      // yanık/is miktarı
uniform vec3 mz_kok = vec3(0.0); // desenin başlangıç noktası
uniform vec2 mz_oda = vec2(8.0, 7.0);

#include "res://shaderlar/cila.gdshaderinc"
varying vec3 wpos;
varying vec3 wnrm;

float hsh(vec2 p) {   // hazır gürültü dokusundan: telefonda sin'den çok daha ucuz
	return texelFetch(mz_gur, ivec2(floor(p)) & ivec2(255), 0).r;
}

bool kutuda(vec2 p, vec4 r) {
	return p.x > r.x && p.y > r.y && p.x < r.z && p.y < r.w;
}

// Hapishane boyası: duvar alt yarısı yeşil yağlı boya, üstü kirli krem; zemin karo; avlu beton
float vno(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return textureLod(mz_gur, (i + f + 0.5) / 256.0, 0.0).r;   // tek okuma, aynı sonuç
}

float lum(vec3 c) {
	return dot(c, vec3(0.333));
}

// Yüzey koordinatı (yatayda xz, dikeyde duvar boyunca + yükseklik)
vec2 yuzey(vec3 w, vec3 n) {
	if (abs(n.y) > 0.6) return w.xz;
	return vec2(abs(n.x) > abs(n.z) ? w.z : w.x, w.y);
}

// Otların bastığı eski asfalt; kenarı düzensiz, çakıl banketli. a: yolun payı
vec3 eski_yol(vec2 q, float g, out float a) {
	a = 0.0;
	for (int i = 0; i < 2; i++) {
		vec4 r = mz_yol[i];
		if (r.z - r.x < 0.5) continue;
		vec2 u = min(q - r.xy, r.zw - q);
		bool yatay = r.z - r.x > r.w - r.y;
		float en = yatay ? u.y : u.x;
		float uc = yatay ? u.x : u.y;
		float k = min(en - 0.10, uc * 0.22 - 0.2) + (vno(q * 0.9 + 3.0) - 0.5) * 0.55 + (g - 0.5) * 0.18;
		a = max(a, k);
	}
	vec3 c = mix(vec3(0.225, 0.230, 0.228), vec3(0.268, 0.266, 0.252), vno(q * 0.45));
	if (vno(floor(q * 1.25) * 0.8 + 3.0) > 0.72) c *= 0.80;
	c *= 0.93 + 0.13 * g;
	float ct = abs(vno(q * 0.9 + 11.0) - 0.5);
	if (ct < 0.016 && vno(q * 0.35 + 7.0) > 0.34) c = vec3(0.12, 0.12, 0.115);
	if (vno(q * 0.8 + 31.0) > 0.70 && g > 0.42) c = mix(c, vec3(0.27, 0.31, 0.16), 0.85);
	if (a < 0.16) c = mix(vec3(0.36, 0.34, 0.29), vec3(0.29, 0.27, 0.23), g);   // banket
	return c;
}

// Bölge zemini: vc = köşe rengi (gölge ve patika ondan gelir), b = eski dokulu renk
vec3 zemin_boya(vec3 b, vec3 vc, vec3 w) {
	vec2 q = floor(w.xz * 10.0) / 10.0;      // 10 piksel/metre
	float g = hsh(q * 10.0);
	float yes = vc.g - max(vc.r * 0.93, vc.b * 1.12);
	float gri = max(max(vc.r, vc.g), vc.b) - min(min(vc.r, vc.g), vc.b);
	float L = lum(vc);
	if (gri < 0.055 && vc.r < vc.g * 1.09) {
		if (L < 0.31) {   // asfalt: yama, taş kırığı, çatlak, toz
			float isik = clamp(L / 0.235, 0.80, 1.20);
			float ym = vno(floor(q * 1.25) * 0.8 + 3.0);
			vec3 c = mix(vec3(0.225, 0.230, 0.228), vec3(0.262, 0.262, 0.252), vno(q * 0.45));
			if (ym > 0.72) c *= 0.80;
			c *= 0.93 + 0.13 * g;
			if (g > 0.965) c = vec3(0.36, 0.355, 0.33);
			float ct = abs(vno(q * 0.9 + 11.0) - 0.5);
			if (ct < 0.012 && vno(q * 0.35 + 7.0) > 0.42) c = vec3(0.12, 0.12, 0.115);
			float ot = vno(q * 0.8 + 31.0);
			if (ot > 0.80 && g > 0.5) c = mix(c, vec3(0.27, 0.31, 0.16), 0.8);
			return c * isik * tint;
		}
		// kaldırım: taş taş ton farkı, derz otu
		vec3 c = b * (0.90 + 0.18 * hsh(floor(w.xz * 2.0))) * (0.94 + 0.12 * g);
		if (mz_cila > 0.5) {   // döşeme taşları: şaşırtmalı sıra, derz, kenar ışığı, çökmüş ve kırık taşlar
			vec2 px = floor(w.xz * 10.0);
			float sr = floor(px.y / 6.0);
			vec2 ic = vec2(mod(px.x + mod(sr, 2.0) * 4.0, 8.0), mod(px.y, 6.0));
			vec2 ts = vec2(floor((px.x + mod(sr, 2.0) * 4.0) / 8.0), sr);
			float h = hsh(ts + 3.0);
			c = b * (0.91 + 0.15 * h) * (0.96 + 0.07 * g) * (0.90 + 0.18 * vno(w.xz * 0.21 + 12.0));
			if (h > 0.93) c *= 0.84;
			bool derz = ic.x < 1.0 || ic.y < 1.0;
			if (derz) c *= 0.81;
			else if (ic.x < 2.0 || ic.y < 2.0) c *= 1.07;
			if (hsh(ts + 11.0) > 0.90 && abs(ic.x - ic.y * 1.2 - floor(hsh(px) * 2.0)) < 0.9) c *= 0.66;   // çatlak
			if (hsh(px + 31.0) > 0.9975) c = hsh(px) > 0.5 ? vec3(0.50, 0.34, 0.16) : vec3(0.40, 0.38, 0.20);   // kuru yaprak
			float ot = vno(q * 0.7 + 5.0);
			if (ot > 0.60 && derz && g > 0.30) c = mix(c, vec3(0.22, 0.29, 0.12), 0.75);      // ot önce derzden çıkar
			if (ot > 0.76 && g > 0.50) c = mix(c, vec3(0.25, 0.32, 0.14), 0.7);
			return c;
		}
		if (vno(q * 0.7 + 5.0) > 0.68 && g > 0.45) c = mix(c, vec3(0.27, 0.32, 0.16) * L * 2.4, 0.65);
		return c;
	}
	if (vc.r < 0.10 && vc.b > 0.28) {   // kasaba çayı: yosunlu, akan su
		vec3 c = mix(vec3(0.15, 0.31, 0.29), vec3(0.21, 0.40, 0.37), vno(q * vec2(0.35, 1.1) - vec2(TIME * 0.5, 0.0))) * (0.95 + 0.07 * g);
		float ak = vno(q * vec2(0.55, 3.0) + vec2(TIME * 1.1, 0.0));
		if (ak > 0.80 && g > 0.35) c = mix(c, vec3(0.52, 0.66, 0.62), 0.45);
		return c;
	}
	if (vc.g > vc.r * 1.09 && vc.b > vc.r * 0.90 && vc.b > 0.29) {   // koy: sığ deniz suyu
		vec3 c = mix(vec3(0.22, 0.50, 0.57), vec3(0.30, 0.60, 0.66), vno(q * 0.5 + TIME * 0.05)) * (0.96 + 0.06 * g);
		if (vno(q * vec2(0.9, 2.6) + vec2(TIME * 0.35, 0.0)) > 0.84 && g > 0.55) c *= 1.28;   // dalga ışıltısı
		return c;
	}
	if (vc.b > vc.r * 0.73 && L > 0.42) return vec3(0.56, 0.49, 0.35) * (0.92 + 0.14 * g);   // ıslak kum
	if (vc.r > vc.b * 1.32 && L > 0.46) {   // kum
		vec3 c = b * (0.93 + 0.13 * g);
		if (g > 0.975) c *= 0.78;
		return c;
	}
	if (mz_yol[0].z > 0.5) {
		float ya;
		vec3 yc = eski_yol(q, g, ya);
		if (ya > 0.0) return yc * tint;
	}
	// çimen, toprak, patika: ışığı köşe renginden al, dokuyu yeniden boya
	float isik = clamp(L / 0.262, 0.84, 1.06);   // eski boyalı gölgeler silindi, gölgeyi artık modeller düşürüyor
	float a = vno(q * 0.23) * 0.6 + vno(q * 0.71 + 9.0) * 0.4;
	float pat = clamp((vc.r - vc.g) * 9.0 + 0.1, 0.0, 1.0);   // patika/toprak payı
	float g0 = g;
	if (mz_cila > 0.5) {   // karıncalanma yerine öbek öbek çimen, geniş ışık-gölge geçişleri
		g = 0.5 + (vno(q * 2.1) - 0.5) * 0.80 + (g - 0.5) * 0.34;
		isik *= (0.84 + 0.30 * vno(w.xz * 0.17 + 40.0)) * (0.95 + 0.10 * g0);
		vec2 tt = floor(w.xz * 10.0);      // kısa ot çizgileri
		if (hsh(vec2(tt.x, floor(tt.y / 3.0)) + 5.0) > 0.90 && pat < 0.5) isik *= mod(tt.y, 3.0) < 1.0 ? 1.20 : 0.84;
	}
	float k = a + (g - 0.5) * 0.16;
	vec3 c;
	if (k > 0.40) c = mix(vec3(0.235, 0.300, 0.138), vec3(0.285, 0.345, 0.165), g);
	else c = mix(vec3(0.190, 0.255, 0.115), vec3(0.225, 0.290, 0.130), g);
	if (k > 0.60) c = mix(vec3(0.335, 0.345, 0.175), vec3(0.385, 0.375, 0.200), g);        // kuru ot
	float t2 = vno(q * 0.55 + 21.0) + (g - 0.5) * 0.22;
	if (t2 > 0.80) c = mix(vec3(0.315, 0.255, 0.165), vec3(0.365, 0.300, 0.200), g);        // çıplak toprak
	if (mz_cila > 0.5) { float ke = pat + (g - 0.5) * 0.5; if (ke > 0.50 && ke <= 0.62) c *= 0.80; }   // patikanın kenarı
	if (pat + (g - 0.5) * 0.5 > 0.62) c = mix(vec3(0.420, 0.340, 0.220), vec3(0.480, 0.395, 0.265), g);
	if (g > 0.9955 && k > 0.35) c = hsh(q * 7.0) > 0.5 ? vec3(0.60, 0.56, 0.36) : vec3(0.42, 0.42, 0.38);   // çiçek, çakıl
	return c * isik * tint;
}

// Açık deniz: kıyıda turkuaz, uzakta lacivert; dalga ışıltısı ve kıyı köpüğü. d: 0 kıyı, 1 açık
vec3 acik_deniz(float d, vec2 w) {
	vec2 q = floor(w * 10.0) / 10.0;
	float g = hsh(q * 10.0);
	float k = clamp(d + (vno(q * 0.35 + TIME * 0.04) - 0.5) * 0.16, 0.0, 1.0);
	k = floor(k * 9.0 + (g - 0.5) * 0.5) / 9.0;
	vec3 c = mix(vec3(0.26, 0.58, 0.60), vec3(0.075, 0.27, 0.40), smoothstep(0.0, 0.85, k));
	if (vno(q * vec2(0.8, 2.6) + vec2(TIME * 0.30, 0.0)) > 0.80 && g > 0.5) c *= 1.30;
	float f = 0.055 + 0.035 * sin(TIME * 0.9 + vno(q * 0.25) * 9.0);
	if (mz_cila > 0.5) {   // köpük: serpme kareler yerine kıyıya vuran ince, kıvrımlı şeritler
		float se = vno(q * vec2(0.55, 1.5) + vec2(TIME * 0.10, sin(TIME * 0.35) * 0.4));
		float ser = 1.0 - smoothstep(0.02, 0.055, abs(se - 0.52));
		float yk = 1.0 - smoothstep(f * 0.5, f + 0.10, d);
		c = mix(c, vec3(0.56, 0.74, 0.74), ser * yk * 0.55);
		return c * (0.97 + 0.04 * g);
	}
	if (d < f && g > 0.22) c = vec3(0.84, 0.92, 0.90);
	else if (d < f + 0.05 && g > 0.62) c = vec3(0.62, 0.82, 0.82);
	return c * (0.96 + 0.06 * g);
}

// Bina içi desenleri
vec3 ic_desen(vec3 w0, vec3 n) {
	vec3 w = w0 - mz_kok;
	vec2 u = yuzey(w, n);
	vec2 q = floor(u * 16.0) / 16.0;
	float g = hsh(q * 16.0 + 0.5);
	vec3 c = mz_r1;
	if (mz_desen > 10 && n.y > 0.6) return mix(vec3(0.43, 0.40, 0.35), vec3(0.42, 0.27, 0.21), step(0.74, hsh(floor(q * 5.0)))) * (0.88 + 0.2 * g);
	if (mz_desen == 1) {   // parke
		float sr = floor(q.y * 4.0);
		float bas = floor((q.x + hsh(vec2(sr, 3.0)) * 3.0) / 1.5);
		float t = hsh(vec2(sr, bas));
		c = mix(mz_r1, mz_r2, t) * (0.93 + 0.12 * hsh(vec2(floor(q.x * 5.0), q.y * 16.0)));
		if (fract(q.y * 4.0) < 0.2 || fract((q.x + hsh(vec2(sr, 3.0)) * 3.0) / 1.5) < 0.04) c *= 0.66;
	} else if (mz_desen == 2 || mz_desen == 5) {   // fayans / muşamba
		float b2 = mz_desen == 2 ? 2.0 : 1.0;
		vec2 k = floor(q * b2);
		vec2 f = fract(q * b2);
		c = mod(k.x + k.y, 2.0) < 1.0 ? mz_r1 : mz_r2;
		c *= 0.93 + 0.1 * hsh(k + 4.0);
		if (mz_desen == 2) {
			if (f.x < 0.1 || f.y < 0.1) c *= 0.7;
			if (hsh(k + 17.0) < mz_yik * 0.35 && hsh(floor(q * 6.0)) > 0.45) c = vec3(0.32, 0.29, 0.25);
		} else if (abs(f.x - 0.5) + abs(f.y - 0.5) < 0.18) c = mix(c, mz_r2 * 0.7, 0.8);
	} else if (mz_desen == 3) {   // halı kare
		vec2 k = floor(q);
		c = mix(mz_r1, mz_r2, mod(k.x + k.y, 2.0)) * (0.88 + 0.22 * g);
		if (fract(q.x) < 0.06 || fract(q.y) < 0.06) c *= 0.88;
	} else if (mz_desen == 4) {   // beton
		c = mix(mz_r1, mz_r2, vno(q * 0.8)) * (0.93 + 0.12 * g);
		if (fract(q.x / 2.5) < 0.025 || fract(q.y / 2.5) < 0.025) c *= 0.72;
		if (abs(vno(q * 1.1 + 5.0) - 0.5) < 0.014) c *= 0.6;
	} else {   // duvarlar
		float y = q.y;
		if (mz_desen == 11) {
			float sr = floor(q.x * 4.0);
			c = mod(sr, 2.0) < 1.0 ? mz_r1 : mz_r1 * 0.91;
			vec2 m = vec2(fract(q.x * 2.0) - 0.5, fract(y * 2.0 + mod(floor(q.x * 2.0), 2.0) * 0.5) - 0.5);
			if (abs(m.x) + abs(m.y) < 0.16) c = mix(c, mz_r2, 0.75);
			if (y < 0.82) { c = mz_r2 * (0.92 + 0.1 * hsh(vec2(floor(q.x * 4.0), 2.0))); if (fract(q.x * 4.0) < 0.25) c *= 0.75; }
			if (y >= 0.82 && y < 0.92) c = mz_r2 * 1.25;
		} else if (mz_desen == 12) {
			if (y < 1.35) {
				vec2 k = vec2(floor(q.x * 4.0), floor(y * 4.0));
				c = mix(mz_r2, mz_r2 * 1.1, hsh(k));
				if (fract(q.x * 4.0) < 0.25 || fract(y * 4.0) < 0.25) c *= 0.80;
				if (hsh(k + 2.0) < mz_yik * 0.25) c = vec3(0.45, 0.41, 0.35);
			} else if (y < 1.44) c = mz_r2 * 0.6;
			else c = mz_r1 * (0.95 + 0.08 * g);
		} else if (mz_desen == 13) {
			c = y < 1.1 ? mz_r2 : (y < 1.17 ? mz_r2 * 0.6 : mz_r1);
			c *= 0.95 + 0.08 * g;
		} else if (mz_desen == 14) {
			float sr = floor(y * 5.33);
			float xx = q.x * 2.0 + mod(sr, 2.0) * 0.5;
			c = mix(mz_r1, mz_r2, hsh(vec2(floor(xx), sr))) * (0.92 + 0.14 * g);
			if (fract(y * 5.33) < 0.33 || fract(xx) < 0.12) c = vec3(0.42, 0.40, 0.36);
		} else c = mz_r1 * (0.94 + 0.1 * g);
		// sıva dökülmüş yerler: altından tuğla
		if (mz_desen != 14 && vno(q * 0.75 + 41.0) + (g - 0.5) * 0.06 < mz_yik * 0.42) {
			float sr = floor(y * 5.33);
			float xx = q.x * 2.0 + mod(sr, 2.0) * 0.5;
			c = mix(vec3(0.46, 0.27, 0.20), vec3(0.38, 0.23, 0.18), hsh(vec2(floor(xx), sr)));
			if (fract(y * 5.33) < 0.33 || fract(xx) < 0.12) c = vec3(0.44, 0.41, 0.37);
		}
		if (y < 0.13) c = mz_desen == 11 ? mz_r2 * 0.55 : vec3(0.20, 0.19, 0.18);
		c *= 0.90 + 0.10 * clamp(y * 1.4, 0.0, 1.0);
		c *= 0.93 + 0.09 * vno(q * 1.7 + 3.0);
		if (mz_yan > 0.0) {   // is: yukarı doğru koyulaşır
			float is = clamp(y * 0.42 + vno(q * 0.9 + 13.0) * 1.1 - 0.62, 0.0, 1.0) * mz_yan;
			c = mix(c, vec3(0.085, 0.078, 0.072), clamp(is * 1.35, 0.0, 0.93));
		}
	}
	if (n.y > 0.6) {
		float kir = vno(q * 0.6 + 8.0);
		c *= 0.86 + 0.16 * kir;
		if (mz_yik > 0.6) c = mix(c, vec3(0.36, 0.33, 0.28) * (0.9 + 0.2 * g), clamp((vno(q * 1.3 + 4.0) - 0.28) * 1.9, 0.0, 0.85));   // toz, moloz tozu
		if (mz_yan > 0.0) c = mix(c, vec3(0.10, 0.092, 0.085) * (0.85 + 0.4 * g), clamp(vno(q * 0.55 + 2.0) * 1.7 - 0.35, 0.0, 0.88) * mz_yan);
		// duvar dibi gölgesi ve pencereden vuran ışık
		float ke = min(min(w.x, mz_oda.x - w.x), w.z);
		c *= 0.74 + 0.26 * clamp(ke * 1.5, 0.0, 1.0);
		if (mz_desen != 4 && w.z > 0.25 && w.z < 2.5) {
			float xx = w.x - w.z * 0.28 - 1.1;
			float kk = xx - 3.2 * floor(xx / 3.2);
			if (kk < 1.3 && xx < mz_oda.x - 2.9 && abs(kk - 0.65) > 0.05 && xx > 0.0) c *= 1.0 + 0.34 * lum(mz_sun);
		}
	}
	return c;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	if (sal > 0.0) {
		float f = MODEL_MATRIX[3].x * 0.45 + MODEL_MATRIX[3].z * 0.31;
		wpos.xz += vec2(sin(TIME * 1.25 + f) + 0.4 * sin(TIME * 2.9 + f * 2.0), 0.5 * cos(TIME * 1.05 + f)) * wpos.y * wpos.y * sal * mz_hava.z;
		POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wpos, 1.0));
	} else POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
}

void fragment() {
	if (mz_silN > 0.5 && wpos.y > 0.0115 && texture(mz_sil, wpos.xz / mz_silN).r > 0.5) discard;
	if (sal > 0.0 && sal < 0.02) {   // kameraya çok yaklaşan ağaç seyrelip kaybolur
		float yk = distance(wpos, CAMERA_POSITION_WORLD);
		if (yk < 9.0) {
			int bx0 = int(FRAGCOORD.x) & 3;
			int by0 = int(FRAGCOORD.y) & 3;
			int bx = bx0 ^ by0;
			float es = float(((bx & 1) << 3) | ((by0 & 1) << 2) | (bx & 2) | ((by0 & 2) >> 1)) / 16.0;
			if (es > (yk - 5.5) / 3.5) discard;
		}
		// oyuncunun önüne giren ağaçta görüş penceresi
		vec3 oya = mz_player + vec3(0.0, 0.8, 0.0);
		vec3 kda = normalize(CAMERA_POSITION_WORLD - oya);
		vec3 fva = wpos - oya;
		float ila = dot(fva, kda);
		if (ila > 0.5) {
			float ra = length(fva - kda * ila) / max(1.0 - ila / distance(CAMERA_POSITION_WORLD, oya), 0.05);
			vec2 p2 = mod(floor(FRAGCOORD.xy), 2.0);
			if (ra < 1.25 && p2.x + p2.y > 0.5) discard;
			if (ra < 1.9 && mod(p2.x + p2.y, 2.0) < 1.0) discard;
		}
	}
	if (occ) {
		vec2 dd = (wpos.xz - mz_player.xz) * vec2(1.0, 0.7);
		if (mz_cila < 0.5 && !(sal > 0.0 && sal < 0.02) && wpos.z > mz_player.z + 0.5 && wpos.y > 1.1 && length(dd) < 3.4) {
			if (mod(floor(FRAGCOORD.x) + floor(FRAGCOORD.y), 2.0) < 1.0) discard;
		}
	}
	if ((mz_zemin > 0.5 || mz_pencere > 0.5) && wpos.y > (mz_pencere > 1.5 ? 0.3 : 1.3)) {   // oyuncu binanın arkasındaysa görüş penceresi
		vec3 oy = mz_player + vec3(0.0, 0.85, 0.0);
		vec3 kd = normalize(CAMERA_POSITION_WORLD - oy);
		vec3 fv3 = wpos - oy;
		float ileri = dot(fv3, kd);
		if (ileri > 0.7) {
			float r = length(fv3 - kd * ileri) / max(1.0 - ileri / distance(CAMERA_POSITION_WORLD, oy), 0.05);   // ekranda sabit boy
			vec2 px2 = mod(floor(FRAGCOORD.xy), 2.0);
			if (r < 1.35 && px2.x + px2.y > 0.5) discard;                    // ortada dörtte bir
			if (r < 1.75 && mod(px2.x + px2.y, 2.0) < 1.0) discard;           // kenarda yarı yarıya
		}
	}
	vec3 n = normalize(wnrm);
	vec3 gun = mz_sun * max(dot(n, -mz_sun_dir), 0.0);
	if (mz_hava.w > 0.0) gun *= 1.0 - mz_hava.w * smoothstep(0.48, 0.70, vno(wpos.xz * 0.055 + TIME * vec2(0.035, 0.014)));   // geçen bulut
	vec3 lit = c_ortam(mz_amb, n) + gun * (mz_cila > 0.5 ? 1.18 : 1.0);
	vec4 L[4] = vec4[4](mz_l0, mz_l1, mz_l2, mz_l3);
	vec3 C[4] = vec3[4](mz_c0, mz_c1, mz_c2, mz_c3);
	for (int i = 0; i < 4; i++) {
		if (C[i].r <= 0.001) continue;
		vec3 lp = L[i].xyz - wpos;
		float d = length(lp);
		float a = max(0.0, 1.0 - d / max(L[i].w, 0.001));
		a *= a;
		lit += C[i] * a * (0.4 + 0.6 * max(dot(n, lp / max(d, 0.001)), 0.0));
	}
	if (mz_lamb.w > 0.01) {   // sokak lambaları
		vec4 lt = textureLod(mz_lambT, (wpos.xz + 8.0) / (mz_lambN + 16.0), 0.0);
		float ly = (0.60 + 0.40 * n.y) * clamp(1.0 - (wpos.y - 2.4) * 0.7, 0.12, 1.0);
		lit += (vec3(1.28, 0.86, 0.46) * lt.r * mz_lamb.x + vec3(0.94, 1.08, 0.94) * (lt.g * mz_lamb.y + lt.b * mz_lamb.z) + mz_alrm.rgb * lt.a) * ly;
	}
	if (mz_fenc.x > 0.01) {   // el feneri konisi
		vec2 fv = wpos.xz - mz_fen.xy;
		float fd = max(length(fv), 0.05);
		float fa = smoothstep(0.80, 0.95, dot(fv / fd, mz_fen.zw)) * clamp(1.0 - fd / 11.5, 0.0, 1.0) * (0.35 + 0.65 * smoothstep(0.4, 3.2, fd));
		lit += mz_fenc * fa * (0.45 + 0.55 * max(dot(n, normalize(vec3(-fv.x, 1.3, -fv.y))), 0.0));
	}
	vec3 vc = COLOR.rgb;
	if (mz_zemin > 2.5) vc = texture(atlas, UV).rgb;   // ada: köşe rengi yerine zemin planı
	vec3 base = vc * tint;
	if (sal > 0.0) base = vc.g > vc.r * 1.1 ? clamp(vec3(vc.r + vc.g * (tint.r - 1.0), vc.g * tint.g, vc.b + vc.g * (tint.b - 1.0) * 0.5), vec3(0.01), vec3(1.0)) : vc;
	if (mz_cila > 0.5 && sal > 0.0) { float yl = dot(base, vec3(0.30, 0.59, 0.11)); base = mix(vec3(yl) * vec3(1.06, 1.0, 0.86), base, 0.72); }   // yaprak çiğ durmasın   // bölgenin yaprak tonu, gövde değişmez
	float su = 0.0;
	if (use_tex) {
		vec4 tx = texture(atlas, UV);
		float lm = clamp(dot(vc, vec3(0.333)) * 1.5, 0.35, 1.0);
		base = mix(tx.rgb * lm * tint, vc * tint * tx.rgb * 1.12, tx.a);
	}
	if (mz_zemin > 0.5) {
		if (n.y > 0.9 && (use_tex ? wpos.y < 0.004 : (mz_zemin > 1.5 && wpos.y < 0.011))) {
			if (mz_zemin > 2.5 && vc.b > 0.9) base = acik_deniz(vc.g, wpos.xz);
			else base = zemin_boya(base, vc, wpos);
			if (mz_hava.x > 0.01) {   // ıslak zemin ve su birikintisi
				vec2 q = floor(wpos.xz * 10.0) / 10.0;
				float sert = smoothstep(0.09, 0.03, max(max(vc.r, vc.g), vc.b) - min(min(vc.r, vc.g), vc.b));   // asfalt ve taş
				base *= 1.0 - mz_hava.x * mix(0.20, 0.34, sert);
				float p = vno(q * 0.55 + 50.0) * 0.55 + vno(q * vec2(1.1, 1.7) + 17.0) * 0.33 + vno(q * 3.1) * 0.12;
				float es = mix(0.735, 0.60, sert) + (1.0 - mz_hava.x) * 0.3;
				if (p > es) {
					su = p > es + 0.03 ? 0.58 : 0.28;
					if (mz_hava.y > 0.0) {   // damla halkaları
						vec2 h = floor(wpos.xz * 2.2);
						float z = TIME * 1.7 + hsh(h) * 7.0;
						vec2 m = fract(wpos.xz * 2.2) - 0.5 - (vec2(hsh(h + floor(z)), hsh(h - floor(z))) - 0.5) * 0.5;
						if (abs(length(m) - fract(z) * 0.32) < 0.045) su = 1.0 - fract(z) * 0.3;
					}
				}
			}
		}
		else if (wpos.y > 0.03) {
			base *= 0.92 + 0.15 * hsh(floor(yuzey(wpos, n) * 10.0) + 0.5);
			if (mz_cila > 0.5) {
				if (abs(n.y) < 0.5) {   // duvar: yukarıdan akan kir, dipte nem ve yosun
					vec2 dq = floor(yuzey(wpos, n) * 10.0) / 10.0;
					float ak = vno(vec2(dq.x * 2.6, dq.y * 0.28 + 7.0));
					base *= 1.0 - 0.30 * smoothstep(0.58, 0.85, ak);
					float nem = smoothstep(1.15, 0.0, wpos.y + (vno(dq * 1.7 + 19.0) - 0.5) * 1.3);
					base = mix(base, vec3(0.085, 0.105, 0.055) * (0.8 + 0.5 * hsh(dq * 10.0)), nem * 0.55);
				} else if (n.y > 0.5 && wpos.y > 1.2) {   // çatı: solmuş ve yosun tutmuş yerler
					vec2 cq = floor(wpos.xz * 8.0) / 8.0;
					base *= 0.66 + 0.32 * vno(cq * 0.55 + 3.0);
					base = mix(vec3(dot(base, vec3(0.30, 0.59, 0.11))) * vec3(1.10, 0.98, 0.88), base, 0.74);   // kiremit güneşte solmuş
					base = mix(base, vec3(0.10, 0.125, 0.05), 0.60 * smoothstep(0.70, 0.86, vno(cq * 0.9 + 60.0)));
				}
			}
		}
	}
	if (mz_deniz > 1.5 && vc.b > vc.r * 1.2) {   // gölet: durgun, yosunlu su
		vec2 q = floor(wpos.xz * 10.0) / 10.0;
		float gv = hsh(q * 10.0);
		float der = vno(q * 0.45 + TIME * 0.03);
		base = mix(vec3(0.13, 0.29, 0.29), vec3(0.20, 0.40, 0.40), der) * (0.95 + 0.08 * gv);
		if (vno(q * 0.8 + 40.0) > 0.70 && gv > 0.25) base = mix(vec3(0.24, 0.36, 0.17), vec3(0.32, 0.43, 0.20), gv);   // yosun, nilüfer
		else if (vno(q * vec2(0.8, 2.4) + vec2(TIME * 0.22, 0.0)) > 0.85 && gv > 0.5) base *= 1.35;
	} else if (mz_deniz > 0.5 && mz_deniz < 1.5) {
		vec2 q = floor(wpos.xz * 10.0) / 10.0;
		vec3 sig = mix(vec3(0.22, 0.50, 0.57), vec3(0.30, 0.60, 0.66), vno(q * 0.5 + TIME * 0.05));
		base = mix(base, sig, smoothstep(0.24, 0.42, vc.r)) * (0.96 + 0.06 * hsh(q * 10.0));
		if (vno(q * vec2(0.9, 2.6) + vec2(TIME * 0.35, 0.0)) > 0.84 && hsh(q * 10.0) > 0.55) base *= 1.22;
	}
	if (mz_cila > 0.5 && ((mz_deniz > 0.5 && vc.b > vc.r * 1.1) || (mz_zemin > 0.5 && n.y > 0.9 && wpos.y < 0.02 && base.b > base.r * 1.35 && base.b > 0.22))) {   // su: derin renk, gezinen ışık çizgileri
		vec2 sq = floor(wpos.xz * 10.0) / 10.0;
		float dl = vno(sq * vec2(0.34, 0.95) + vec2(TIME * 0.22, TIME * 0.05)) * 0.6 + vno(sq * vec2(0.9, 2.3) - vec2(TIME * 0.31, 0.0)) * 0.4;
		base = min(base, vec3(0.26, 0.50, 0.56));
		float yl = dot(base, vec3(0.333));
		base = mix(base, vec3(yl * 0.55, yl * 0.95, yl * 1.05), 0.55) * (0.52 + 0.42 * dl);
		float pr = smoothstep(0.70, 0.80, dl) * step(0.35, hsh(sq * 10.0));
		base += vec3(0.10, 0.13, 0.14) * pr;
	}
	if (mz_desen > 0) base = ic_desen(wpos + n * 0.002, n);
	if (mz_nokta > 0.0) base *= 1.0 + mz_nokta * (hsh(floor(yuzey(wpos, n) * 16.0 + 0.01) + 0.5) - 0.5);
	base *= mz_desen > 0 ? 1.0 : c_dip(wpos.y, n, sal > 0.0 ? 1.0 : 0.0);
	vec3 col = mix(base * lit, base, emit);
	if (su > 0.0) col = mix(col, (mz_amb * vec3(0.50, 0.60, 0.72) + mz_sun * 0.12) + max(lit - mz_amb - gun, vec3(0.0)) * 0.30, su * mz_hava.x);
	col = c_son(col + base * c_kenar(wpos, n, CAMERA_POSITION_WORLD, mz_sun, mz_amb, 0.77) * (1.0 - emit));
	float f = clamp((distance(wpos, CAMERA_POSITION_WORLD) - mz_fog_near) / (mz_fog_far - mz_fog_near), 0.0, 1.0);
	col = mix(col, mz_fog_color, f);
	ALBEDO = col;
}
