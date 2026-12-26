// Yukleme ekrani: duz koyu zemin uzerinde yanan Z, altta yanan tahta cubuk ve ipucu
(function () {
	var c = document.getElementById('status-splash');
	if (!c || !c.getContext) return;
	var x = c.getContext('2d'), W = 756, H = 1344, t0 = performance.now();
	var zi = new Image();
	zi.src = 'mz-yk-z.png?v=6';
	function hale(px, py, r, renk, a) {
		var g = x.createRadialGradient(px, py, 0, px, py, r);
		g.addColorStop(0, 'rgba(' + renk + ',' + a + ')'); g.addColorStop(0.3, 'rgba(' + renk + ',' + a * 0.45 + ')');
		g.addColorStop(0.6, 'rgba(' + renk + ',' + a * 0.12 + ')'); g.addColorStop(1, 'rgba(' + renk + ',0)');
		x.fillStyle = g; x.fillRect(px - r, py - r, r * 2, r * 2);
	}
	var ALEV = [[0.346, 0.17, 0.16, 1], [0.506, 0.21, 0.14, 2], [0.656, 0.55, 0.15, 3], [0.146, 0.74, 0.15, 4], [0.336, 0.80, 0.13, 5], [0.626, 0.77, 0.2, 6]];
	// menudeki Z ile ayni yer ve boyut (godot: 390x844, genisleyen en-boy)
	function zCiz(T) {
		var cw = c.clientWidth || window.innerWidth, ch = c.clientHeight || window.innerHeight;
		var S = Math.max(cw / W, ch / H), k = Math.min(cw / 390, ch / 844);
		var zx = cw / 2, zy = 290.7 * k;
		window.mzZ = zx + 'px ' + zy + 'px';
		var zw = 180 * k / S, zh = 199.4 * k / S;
		var sx = (zx - (cw - W * S) / 2) / S - zw / 2, sy = (zy - (ch - H * S) / 2) / S - zh / 2;
		x.globalCompositeOperation = 'source-over';
		hale(sx + zw / 2, sy + zh * 0.45, zw * 0.75, '179,38,27', 0.22 + 0.2 * Math.max(0, Math.sin(T * 3.7)));
		if (!zi.complete || !zi.naturalWidth) return;
		x.imageSmoothingEnabled = false;
		x.drawImage(zi, (Math.floor(T * 9) % 6) * 176, 0, 176, 195, sx, sy, zw, zh);
		x.imageSmoothingEnabled = true;
		x.globalCompositeOperation = 'lighter';
		ALEV.forEach(function (a) {
			var f = 0.5 + 0.5 * Math.sin(T * 9 + a[3] * 2.3) * Math.cos(T * 5.3 + a[3]);
			var r = a[2] * zw * (0.85 + 0.3 * f);
			hale(sx + a[0] * zw, sy + a[1] * zh - r * 0.35, r * 1.7, '255,130,40', 0.14 + 0.2 * f);
		});
		// Z'den yukselen kivilcimlar
		for (var i = 0; i < 26; i++) {
			var o = 2.6 + (i * 0.37) % 2.2, u = ((T / o) + i * 0.618) % 1, b = 3 + (i % 3);
			var kx = sx + zw * (0.12 + 0.76 * ((i * 0.381) % 1)) + Math.sin(T * 1.6 + i) * 14 + u * 22, ky = sy + zh * 0.9 - u * zh * 1.55;
			x.fillStyle = 'rgba(255,' + (i % 2 ? 150 : 100) + ',40,' + (Math.sin(u * Math.PI) * 0.75).toFixed(3) + ')';
			x.fillRect(Math.round(kx / 3) * 3, Math.round(ky / 3) * 3, b, b);
		}
		x.globalCompositeOperation = 'source-over';
	}
	function kare(simdi) {
		if (!document.body.contains(c)) return;
		x.globalCompositeOperation = 'source-over'; x.fillStyle = '#141118'; x.fillRect(0, 0, W, H);
		zCiz((simdi - t0) / 1000);
		requestAnimationFrame(kare);
	}
	requestAnimationFrame(kare);
})();

// Tahta yukleme cubugu: dolan kisim kor, ucunda alev
(function () {
	var c = document.getElementById('mz-bar'), p = document.getElementById('status-progress'), y = document.getElementById('mz-yazi'), ip = document.getElementById('mz-ipucu');
	if (!c || !p) return;
	var x = c.getContext('2d'), im = new Image(), o = 0, t0 = performance.now(), son = -1;
	im.src = 'mz-yk-tahta.png';
	var IP = ['Çömelince zombiler seni daha geç fark eder.', 'Çalının içinde çömelirsen neredeyse görünmezsin.', 'Fark edilmeden arkadan vurursan üç kat hasar verirsin.', 'Kirli suyu ateşte kaynat, sonra iç.', 'Silah sesi uzaktaki zombileri çeker.', 'Yağmurda ıslanınca üşürsün. Ateşin yanı ısıtır.', 'Alttaki silaha bir daha dokununca yumruğa geçersin.', 'Zehirlendiysen bandaj zehri keser.'];
	var bas = Math.floor(Math.random() * IP.length);
	function kare(simdi) {
		if (!document.body.contains(c)) return;
		var T = (simdi - t0) / 1000, h = p.max > 1 && p.value > 0 ? p.value / p.max : 0;
		o += (h - o) * 0.12;
		x.clearRect(0, 0, 125, 25);
		if (im.complete && im.naturalWidth) x.drawImage(im, 0, 8);
		var w = Math.round(115 * o);
		if (w > 0) {
			x.fillStyle = '#a8441e'; x.fillRect(5, 13, w, 7);
			x.fillStyle = '#d9702a'; x.fillRect(5, 14, w, 5);
			x.fillStyle = '#f0a03c'; x.fillRect(5, 14, w, 2);
			var s = Math.floor(T * 10);
			for (var k = 0; k < 7; k++) {
				var a = 2 + ((s * 7 + k * 5) % 5) + (k < 3 ? 2 : 0), q = 4 + w - k;
				if (q < 5) break;
				x.fillStyle = (s + k) % 3 ? '#ff8a2a' : '#ffd070'; x.fillRect(q, 14 - a, 1, a + 2);
			}
		}
		if (y) y.textContent = h >= 0.999 ? 'Hazırlanıyor…' : 'Yükleniyor… %' + Math.floor(h * 100);
		if (ip) {
			var n = Math.floor(T / 5), u = T / 5 - n;
			if (n !== son) { son = n; ip.textContent = IP[(bas + n) % IP.length]; }
			ip.style.opacity = Math.min(1, u * 8, (1 - u) * 8);
		}
		requestAnimationFrame(kare);
	}
	requestAnimationFrame(kare);
})();
