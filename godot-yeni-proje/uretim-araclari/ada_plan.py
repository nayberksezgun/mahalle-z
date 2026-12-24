#!/usr/bin/env python3
"""Burgazada'nın gerçek planı (© OpenStreetMap katılımcıları) -> 192x192 oyun haritası. Çarşı ve evler geniş, orman dar tutulur; şekil ve sokak düzeni gerçek."""
import json, math, random, numpy as np
from PIL import Image, ImageDraw
D = json.load(open(__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)), 'burgazada_osm.json'))); N = 192
XS, XD = [-819, -350, 250, 745, 881], [9, 41, 78, 165, 184]
YS, YD = [-750, -560, -200, 300, 690], [9, 24, 72, 152, 183]
W = lambda x, y: (float(np.interp(x, XS, XD)), float(np.interp(y, YS, YD)))
def yolla(L): return [W(L[i], L[i + 1]) for i in range(0, len(L), 2)]
def sik(p, a=.5):
    o = []
    for (x0, y0), (x1, y1) in zip(p, p[1:]):
        n = max(1, int(math.hypot(x1 - x0, y1 - y0) / a)); o += [(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n) for i in range(n)]
    return o + [p[-1]]
P = 4; S = N * P
kiyi = [a for a in D['alan'] if a[0] == 'coastline'][0][2]; KY = yolla(kiyi)
def maske(poly):
    im = Image.new('L', (S, S)); ImageDraw.Draw(im).polygon([(x * P, y * P) for x, y in poly], fill=1); return np.asarray(im).astype(bool)
ADA = maske(KY)
# --- yollar: önce ana caddeler; ara sokak ancak komşusuna 6 birimden uzaksa
ANA = ['Gezinti Caddesi', 'Çarşı Caddesi', 'Yalı Caddesi', 'Gönüllü Caddesi', 'Kalpazankaya Yolu', 'Cennet Yolu', 'Barbaros Hayrettin Caddesi', 'Mehtap Sokağı', 'Çınarlık Sokağı', 'Büyük Çamlık Yolu Sokağı', 'Mezarlık Sokağı', 'Takımağa Sokağı', 'Turgut Egemen Bahçesi Sokağı', 'Yenice Sokağı', 'Azizler Sokağı', 'Pınar Sokağı']
Y = [(ANA.index(n) if n in ANA else (30 if t != 'track' else 60), t, n, yolla(p)) for t, n, p in D['yol']]
uz = lambda p: sum(math.dist(a, b) for a, b in zip(p, p[1:])); Y.sort(key=lambda q: (q[0], -uz(q[3])))
sec = []; grid = {}
def yakin(x, y, r):
    b = 99
    for i in range(int((x - r) // 4), int((x + r) // 4) + 1):
        for j in range(int((y - r) // 4), int((y + r) // 4) + 1):
            for a, c in grid.get((i, j), ()): b = min(b, math.hypot(a - x, c - y))
    return b
for pr, t, n, p in Y:
    q = sik(p); L = uz(p)
    if L < 3: continue
    if pr >= 8:
        r = 6.5 if t != 'track' else 9; uzak = [yakin(x, y, r) > r - 1.2 for x, y in q]
        if sum(uzak) / len(q) < .34: continue
    if pr < 8 and sum(yakin(x, y, 4) < 3.2 for x, y in q) / len(q) > .7: continue
    sec.append((pr, t, n, p))
    for x, y in q: grid.setdefault((int(x // 4), int(y // 4)), []).append((x, y))
print('yol', len(Y), '->', len(sec), [s[2] for s in sec])
if __name__ == '__main__':
    im = Image.new('RGB', (S, S), '#2a7d9c'); d = ImageDraw.Draw(im); d.polygon([(x * P, y * P) for x, y in KY], fill='#5c7a3a')
    for pr, t, n, p in sec[::-1]: d.line([(x * P, y * P) for x, y in p], fill='#8a7a5c' if t == 'track' else '#d8d2c4', width=(3 if pr < 3 else 2) * P - 2 * (t == 'track'), joint='curve')
    for b in D['bina']:
        x, y = W(b[0], b[1]); s = 2.2 if len(b) > 5 and ('christian' in b[5] or 'mosque' in b[5] or 'commercial' in b[5]) else 1; d.rectangle(((x - s) * P, (y - s) * P, (x + s) * P, (y + s) * P), fill='#c0392b' if s > 1 else '#7a4a3a')
    im.save('/tmp/gz/x.png')
