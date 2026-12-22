// Yukleme ekrani: duz koyu zemin uzerinde sadece yanan Z
(function () {
	var c = document.getElementById('status-splash');
	if (!c || !c.getContext) return;
	var x = c.getContext('2d'), W = 756, H = 1344, t0 = performance.now();
	var zi = new Image();
	zi.src = 'mz-yk-z.png';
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
		x.globalCompositeOperation = 'source-over'; x.fillStyle = '#141118'; x.fillRect(0, 0, W, H);
		zCiz((simdi - t0) / 1000);
		requestAnimationFrame(kare);
	}
	requestAnimationFrame(kare);
})();
