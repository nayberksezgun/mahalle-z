#!/usr/bin/env python3
"""Sentez sesler: koyun melemesi (sfx_mee_0..2) ve çıngırak (sfx_cingirak_0..1) -> varliklar/ses"""
import numpy as np, subprocess, os
S = 32000; Y = os.path.dirname(os.path.abspath(__file__)) + '/../varliklar/ses/'
def yaz(ad, x):
    x = x / np.abs(x).max() * .7; f = int(.03 * S); x[-f:] *= np.linspace(1, 0, f); x[:200] *= np.linspace(0, 1, 200)
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 's16le', '-ar', str(S), '-ac', '1', '-i', '-', '-b:a', '48k', Y + ad + '.mp3'], input=(x * 32767).astype('<i2').tobytes(), check=True)
r = np.random.default_rng(4)
for i, (f0, L, tr) in enumerate(((430, .85, 9.5), (370, 1.05, 8.2), (500, .65, 11))):
    t = np.arange(int(L * S)) / S; f = f0 * (1 + .06 * np.sin(2 * np.pi * tr * t) - .16 * (t / L) ** 2 + .05 * np.minimum(t / .08, 1)); ph = 2 * np.pi * np.cumsum(f) / S; x = np.zeros_like(t)
    for h in range(1, 26):      # genizden: 900 ve 2200 Hz çevresi güçlü
        fh = f0 * h; g = np.exp(-((fh - 950) / 420) ** 2) + .55 * np.exp(-((fh - 2300) / 520) ** 2) + .12 / h; x += g * np.sin(h * ph + r.random() * 6)
    x *= (.62 + .38 * np.sin(2 * np.pi * tr * t)) * np.minimum(t / .06, 1) * np.minimum((L - t) / .22, 1); x += .05 * r.standard_normal(len(t)) * np.abs(x); yaz('sfx_mee_%d' % i, x)
for i, f0 in enumerate((1240, 1460)):
    t = np.arange(int(.9 * S)) / S; x = np.zeros_like(t)
    for d in (0, .17 + .04 * i, .31):
        u = np.maximum(t - d, 0); x += (t >= d) * sum(a * np.sin(2 * np.pi * f0 * m * u) * np.exp(-u * k) for m, a, k in ((1, 1, 9), (1.51, .6, 12), (2.33, .5, 16), (3.1, .25, 24)))
    yaz('sfx_cingirak_%d' % i, x)
