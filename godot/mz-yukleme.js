// Yukleme ekrani: menu sahnesinin hareketleri
(function () {
	var c = document.getElementById('status-splash');
	if (!c || !c.getContext) return;
	var x = c.getContext('2d'), W = 756, H = 1344, t0 = performance.now(), son = t0;
	var bg = new Image(), zi = new Image();
	bg.src = 'mz-yk-arka.jpg'; zi.src = 'mz-yk-z.png';
	function R(a, b) { return a + Math.random() * (b - a); }
	var isik = [[685, 925, 1.5, '255,140,38'], [487, 548, 0.7, '255,128,30'], [605, 585, 0.7, '255,128,30'], [695, 548, 0.8, '255,128,30'], [572, 725, 1.1, '255,204,102']]
		.map(function (a) { return { x: a[0], y: a[1], s: a[2] * 1.3, r: a[3], h: R(7, 13), f: R(0, 6) }; });
	var yildiz = []; for (var i = 0; i < 26; i++) yildiz.push([R(20, 740), R(20, 420), R(0, 6), R(0.8, 2.2)]);
	var kiv = [], dum = [];
	function kivilcim(o) { var a = -1.37 + R(-0.49, 0.49), v = R(18, 55); o.t = 0; o.x = o.px; o.y = o.py; o.vx = Math.cos(a) * v; o.vy = Math.sin(a) * v; return o; }
	function duman(o) { var a = -1.1 + R(-o.yay, o.yay), v = R(8, 20); o.t = 0; o.x = o.px; o.y = o.py; o.vx = Math.cos(a) * v; o.vy = Math.sin(a) * v; o.r = R(5, 11) * 6; return o; }
	[[685, 905, 26, 1], [605, 560, 10, 0.6], [490, 380, 8, 0.5]].forEach(function (k) {
		for (var i = 0; i < k[2]; i++) { var o = kivilcim({ px: k[0], py: k[1], b: R(1.2, 2.6) * k[3] }); o.t = R(0, 2.4); o.x += o.vx * o.t; o.y += o.vy * o.t; kiv.push(o); }
	});
	[[490, 380, 12, 0.38], [725, 495, 10, 0.31], [490, 520, 8, 0.24], [685, 880, 8, 0.17]].forEach(function (k) {
		for (var i = 0; i < k[2]; i++) { var o = duman({ px: k[0], py: k[1], yay: k[3] }); o.t = R(0, 6); o.x += o.vx * o.t; o.y += o.vy * o.t; dum.push(o); }
	});
	function hale(px, py, r, renk, a) {
		var g = x.createRadialGradient(px, py, 0, px, py, r);
		g.addColorStop(0, 'rgba(' + renk + ',' + a + ')'); g.addColorStop(1, 'rgba(' + renk + ',0)');
		x.fillStyle = g; x.fillRect(px - r, py - r, r * 2, r * 2);
	}
	var ALEV = [[0.42, 0.17, 0.16, 1], [0.58, 0.21, 0.14, 2], [0.73, 0.55, 0.15, 3], [0.22, 0.74, 0.15, 4], [0.41, 0.80, 0.13, 5], [0.70, 0.77, 0.2, 6]];
	// menudeki Z ile ayni yer ve boyut (godot: 390x844, genisleyen en-boy)
	function zCiz(T) {
		var cw = c.clientWidth || window.innerWidth, ch = c.clientHeight || window.innerHeight;
		var S = Math.max(cw / W, ch / H), k = Math.min(cw / 390, ch / 844);
		var zx = cw / 2 + 3 * k, zy = 290.7 * k;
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
			hale(sx + a[0] * zw, sy + a[1] * zh - r * 0.4, r * 1.3, '255,130,30', 0.12 + 0.2 * f);
		});
		x.globalCompositeOperation = 'source-over';
	}
	function kare(simdi) {
		if (!document.body.contains(c)) return;
		var T = (simdi - t0) / 1000, dt = Math.min(0.05, Math.max(0, (simdi - son) / 1000)); son = simdi;
		var s = 1.04 + 0.03 * (0.5 + 0.5 * Math.sin(T * 0.12));
		x.setTransform(1, 0, 0, 1, 0, 0); x.globalCompositeOperation = 'source-over'; x.fillStyle = '#141118'; x.fillRect(0, 0, W, H);
		x.setTransform(s, 0, 0, s, (W - W * s) / 2, (H - H * s) / 2);
		if (bg.complete && bg.naturalWidth) x.drawImage(bg, 0, 0, W, H);
		x.globalCompositeOperation = 'lighter';
		for (var i = 0; i < 7; i++) {
			var a = 0.22 * (0.35 + 0.65 * (0.5 + 0.5 * Math.sin(T * 0.9 + i * 1.7)));
			x.save(); x.translate(300 + (i * 83 + T * (9 + i)) % 440, 600 + (i % 4) * 55); x.scale(1, 0.075); hale(0, 0, 100, '178,216,255', a); x.restore();
		}
		isik.forEach(function (o) {
			var f = 0.78 + 0.14 * Math.sin(T * o.h + o.f) + 0.08 * Math.sin(T * o.h * 2.7 + o.f);
			hale(o.x, o.y, 64 * o.s * (0.94 + 0.1 * f), o.r, 0.65 * f);
		});
		kiv.forEach(function (o) {
			o.t += dt; if (o.t > 2.4) kivilcim(o);
			o.vx += 8 * dt; o.vy -= 18 * dt; o.x += o.vx * dt; o.y += o.vy * dt;
			var k = o.t / 2.4; x.fillStyle = 'rgba(255,' + Math.round(204 - 128 * k) + ',' + Math.round(102 - 77 * k) + ',' + (1 - k) + ')';
			x.fillRect(o.x, o.y, o.b, o.b);
		});
		x.globalCompositeOperation = 'source-over';
		yildiz.forEach(function (y) { x.fillStyle = 'rgba(255,255,242,' + 0.9 * (0.25 + 0.75 * (0.5 + 0.5 * Math.sin(T * y[3] + y[2]))) + ')'; x.fillRect(y[0], y[1], 2.5, 2.5); });
		dum.forEach(function (o) {
			o.t += dt; if (o.t > 6) duman(o);
			o.vx += 14 * dt; o.vy -= 4 * dt; o.x += o.vx * dt; o.y += o.vy * dt;
			hale(o.x, o.y, o.r, '31,31,36', 0.17 * Math.sin(Math.PI * Math.min(1, o.t / 6)));
		});
		x.setTransform(1, 0, 0, 1, 0, 0);
		var alt = x.createLinearGradient(0, 1000, 0, H); alt.addColorStop(0, 'rgba(12,10,16,0)'); alt.addColorStop(1, 'rgba(12,10,16,0.75)'); x.fillStyle = alt; x.fillRect(0, 1000, W, H - 1000);
		zCiz(T);
		requestAnimationFrame(kare);
	}
	requestAnimationFrame(kare);
})();
