#!/usr/bin/env python3
"""Final: "Umut" vapuru ve askeri bot -> varliklar/vapur.glb. Kök: su yüzü, ortası; burun +x. Kullanım: python3 vapur_model.py <ham.glb>; sonra nesne_hafiflet.py 14"""
import sys, math
from tesis_model import Voxel, hs, hexc, PAS, CEL, KB, KOYU, V, sil, lek, yaz_glb
from sehir_model import HARF
from bina_model import yazi
import bina_model; bina_model.HARF.update(HARF)
M = {}
def en(x, L=12.0, W=3.1):      # gövdenin yarı eni
    if x > 6.5: t = (x - 6.5) / (L - 6.5); return max(.2, W * (1 - t ** 2.1))
    if x < -9: t = (-9 - x) / (L - 9); return W * math.sqrt(max(.12, 1 - .75 * t * t))
    return W
BY = lambda s=0: (lambda i, j, k: hexc('#e9e6da') * (.90 + .08 * hs(i // 4, j // 3, k // 4, s)) * (.80 if hs(i // 2, 1, k // 2, s) > .9 and j % 9 < 5 else 1) if hs(i // 5, j // 3, k // 5, s) > .035 else hexc('#a86a44'))
GV = PAS('#23303a', 3, .10); KR = PAS('#7a2a24', 5, .1); AH = lambda s=0: (lambda i, j, k: hexc('#8f6a44') * (.78 + .3 * hs(i // 12, 1, k, s)) * (.8 if k % 2 else 1))
v, L = V(.2)
for i in range(-60, 60):      # gövde
    x = i * .2; w = en(x); y0 = 1.8 + max(0, (x - 7) * .13)
    v.box(x, -.4, -w + .3, x + .2, .2, w - .3, KR); v.box(x, .2, -w, x + .2, 1.2, w, GV); v.box(x, 1.2, -w, x + .2, 1.4, w, '#d8a838'); v.box(x, 1.4, -w, x + .2, 1.8, w, BY(1)); v.box(x, 1.6, -w + .2, x + .2, 1.8, w - .2, AH(2))
    if y0 > 1.8: v.box(x, 1.8, -w, x + .2, y0 + .4, -w + .2, BY(2)); v.box(x, 1.8, w - .2, x + .2, y0 + .4, w, BY(2))
def kat(x0, x1, w, y0, h, s):      # kamara katı ve çatısı
    v.box(x0, y0, -w, x1, y0 + h, w, BY(s)); v.box(x0 - .6, y0 + h, -w - .4, x1 + .6, y0 + h + .2, w + .4, KB('#c9c4b4', s)); v.box(x0 - .6, y0 + h, w + .2, x1 + .6, y0 + h + .2, w + .4, '#d8a838'); v.box(x0 - .6, y0 + h, -w - .4, x1 + .6, y0 + h + .2, -w - .2, '#d8a838')
kat(-8.6, 7.4, 2.6, 1.8, 2.2, 3)                                  # ana salon
kat(-3.4, 6.0, 2.2, 4.2, 2.0, 4)                                  # üst salon
v.box(-10.0, 4.0, -2.8, -3.4, 4.2, 2.8, AH(3))                     # kıç güvertesi
v.box(-9.8, 6.0, -2.6, -3.6, 6.2, 2.6, lambda i, j, k: hexc('#d8d2bc' if (i // 4) % 2 else '#3f6a86') * (.86 + .14 * hs(i // 4, 1, k // 4)))       # tente
for x in (-9.6, -6.8, -4.0):
    for z in (-2.6, 2.4): v.box(x, 4.2, z, x + .2, 6.0, z + .2, '#8d9296')
for x in (-9.0, -7.6, -6.2, -4.8): v.box(x, 4.2, -1.8, x + .4, 4.6, 1.8, AH(6)); v.box(x, 4.6, -1.8, x + .2, 5.0, 1.8, AH(7))      # banklar
kat(3.2, 6.2, 1.7, 6.4, 1.8, 6)                                   # kaptan köşkü
for a in range(-6, 6):      # baca
    for b in range(-6, 6):
        q = math.hypot((a + .5) / 1.25, b + .5) * .2
        if q <= .92:
            v.box(-.4 + a * .2, 6.4, b * .2, -.2 + a * .2, 9.2, b * .2 + .2, PAS('#d8a030', 7, .08)); v.box(-.4 + a * .2, 9.2, b * .2, -.2 + a * .2, 10.0, b * .2 + .2, '#1c2226')
            if q < .6: v.box(-.4 + a * .2, 9.8, b * .2, -.2 + a * .2, 10.0, b * .2 + .2, '#0a0c0e')
v.box(4.4, 8.4, -.1, 4.6, 12.0, .1, '#8d9296'); v.box(3.8, 10.6, -.1, 5.2, 10.8, .1, '#8d9296'); v.box(-11.4, 1.8, -.1, -11.2, 4.6, .1, '#8d9296')
for z in (-2.5, 1.7):      # can sandalları
    v.box(-2.8, 6.6, z, -1.2 - .4, 7.0, z + .8, '#c8603c'); v.box(-2.6, 6.8, z + .2, -1.8, 7.0, z + .6, '#4a3424')
M['vpGovde'] = v
v, L = Voxel(.1), Voxel(.1)      # ince işler: pencereler, yazı, korkuluk, can simidi, borda iskelesi
def pen(x, y, w, h, z, s=1):
    a, b = (z, z + .06) if s > 0 else (z - .06, z); v.box(x - .1, y - .1, a, x + w + .1, y + h + .1, b, '#7a5232'); L.box(x, y, z if s > 0 else z - .12, x + w, y + h, z + .12 if s > 0 else z, '#ffdf94')
for x in [-8.0 + q * 1.1 for q in range(14)]:
    if not -1.6 < x < .2: pen(x, 2.7, .7, .8, 2.62); pen(x, 2.7, .7, .8, -2.62, -1)
for x in [-2.9 + q * 1.1 for q in range(8)]: pen(x, 4.9, .7, .8, 2.22); pen(x, 4.9, .7, .8, -2.22, -1)
for x in (3.4, 4.3, 5.2): pen(x, 7.1, .7, .7, 1.72)
for z in (-1.4, -.4, .6): v.box(6.2, 7.0, z - .1, 6.26, 7.9, z + .9, '#7a5232'); L.box(6.2, 7.1, z, 6.34, 7.8, z + .8, '#ffdf94')
v.box(-1.3, 1.8, 2.6, .1, 3.9, 2.7, '#5a3a26'); v.box(-1.2, 1.9, 2.66, -.65, 3.7, 2.74, '#7a5232'); v.box(-.55, 1.9, 2.66, 0, 3.7, 2.74, '#7a5232')
v.box(-2.4, 4.2, 2.8, 1.2, 5.0, 2.9, '#23303a'); v.box(-2.5, 4.15, 2.78, 1.3, 4.2, 2.94, '#d8a838'); v.box(-2.5, 5.0, 2.78, 1.3, 5.05, 2.94, '#d8a838')
HR = {'U': ['101', '101', '101', '101', '111'], 'M': ['10001', '11011', '10101', '10001', '10001'], 'T': ['111', '010', '010', '010', '010']}
def ad_yaz(v, x0, y0, z, b, c):
    X = x0
    for h in 'UMUT':
        [v.box(X + i * b, y0 + (4 - r) * b, z, X + (i + 1) * b, y0 + (5 - r) * b, z + .08, c) for r, q in enumerate(HR[h]) for i, d in enumerate(q) if d == '1']; X += (len(HR[h][0]) + 1) * b
ad_yaz(v, -1.6, 4.35, 2.9, .1, '#f0e6c8'); ad_yaz(L, -1.6, 4.35, 2.92, .1, '#ffe9b0'); ad_yaz(v, -7.6, .3, 3.1, .1, '#e8dcc0')
def halka(x, y, z, R=.36):
    for a in range(-5, 5):
        for b in range(-5, 5):
            q = math.hypot(a + .5, b + .5) * .1
            if .2 < q < R + .06: v.box(x + a * .1, y + b * .1, z, x + a * .1 + .1, y + b * .1 + .1, z + .12, '#e6e2d4' if (int((math.atan2(b, a) + 3.2) * 1.28) % 2) else '#c8402c')
for x in (-6.7, 5.2): halka(x, 2.2, 2.7)
halka(-8.4, 4.75, 2.75)
for x0, x1, y, w in ((-10.0, -3.4, 4.2, 2.75), (-11.4, -8.8, 1.8, None), (7.6, 9.6, 1.8, None)):      # korkuluk
    x = x0
    while x < x1:
        w2 = w if w else en(x) - .15
        for z in (-w2, w2 - .08): v.box(x, y, z, x + .08, y + .9, z + .08, '#c9cfd0') if round((x - x0) * 10) % 8 == 0 else None; v.box(x, y + .85, z, x + .1, y + .93, z + .08, '#c9cfd0'); v.box(x, y + .45, z, x + .1, y + .5, z + .08, '#a9afb0')
        x += .1
for a in range(-6, 7):      # bacadaki amblem: dalga ve yıldız
    y = 7.9 + round(math.sin(a * .9) * 1.4) * .1; v.box(-.4 + a * .1, y, .86, -.3 + a * .1, y + .2, 1.02, '#f0ece0')
L.box(4.35, 11.9, -.15, 4.65, 12.2, .15, '#fff0c0'); L.box(3.7, 10.6, -.12, 3.9, 10.85, .12, '#ff4a2a'); L.box(5.1, 10.6, -.12, 5.3, 10.85, .12, '#7af0a0')
M['vpInce'], M['vpInceL'] = v, L
v = Voxel(.1); v.box(-.7, -.1, 0, .7, .1, 2.4, lambda i, j, k: hexc('#9a7a54') * (.7 if k % 4 == 0 else .92)); [v.box(x, .1, 0, x + .08, 1.0, .08, '#8d9296') or v.box(x, .1, 2.3, x + .08, 1.0, 2.38, '#8d9296') or v.box(x, .95, 0, x + .08, 1.03, 2.38, '#c9a23c') for x in (-.7, .62)]; M['vpKopru'] = v
# ---- askeri bot
v, L = V(.1)
for i in range(-45, 45):
    x = i * .1; w = 1.5 if x < 1.8 else max(.15, 1.5 * (1 - ((x - 1.8) / 2.7) ** 2)); v.box(x, -.2, -w, x + .1, .8, w, PAS('#4f5a48', 3, .1)); v.box(x, .7, -w + .15, x + .1, .8, w - .15, '#3a4238')
    if x > 1.8: v.box(x, .8, -w, x + .1, 1.0 + (x - 1.8) * .08, -w + .15, '#4f5a48'); v.box(x, .8, w - .15, x + .1, 1.0 + (x - 1.8) * .08, w, '#4f5a48')
v.box(-1.2, .8, -1.0, 1.2, 2.2, 1.0, PAS('#566250', 5, .08)); v.box(-1.3, 2.2, -1.1, 1.3, 2.35, 1.1, '#3a4238'); [v.box(x, 1.4, 1.0, x + .7, 2.0, 1.06, '#1c2a2e') for x in (-1.0, -.1)]; [v.box(1.2, 1.4, z, 1.26, 2.0, z + .7, '#1c2a2e') for z in (-.8, .1)]
v.box(-.1, 2.35, -.1, .1, 3.6, .1, '#8d9296'); L.box(1.0, 2.35, -.2, 1.3, 2.7, .2, '#fff4d8'); L.box(-.15, 3.6, -.15, .15, 3.8, .15, '#ff3a20'); [v.box(-4.4, .8, z, -4.3, 1.5, z + .08, '#8d9296') for z in (-1.3, 0, 1.2)]; v.box(-4.4, 1.45, -1.3, -4.3, 1.53, 1.28, '#8d9296')
yazi(v, 'HERMES', -2.8, .25, 1.5, '#d8dcd0', .08); M['vpBot'], M['vpBotL'] = v, L
# ---- küçük görev eşyaları
v = Voxel(.1); [sil(v, x, z, 0, .95, .36, PAS('#8a3a2c', 3 + q, .2)) or sil(v, x, z, .3, .36, .4, '#6a2a20') or sil(v, x, z, .62, .68, .4, '#6a2a20') for q, (x, z) in enumerate(((-.4, 0), (.45, .15)))]; M['vpVaril'] = v
v = Voxel(.05); [v.box(a * .05, .1 + b * .05, -.1, a * .05 + .05, .15 + b * .05, .1, CEL(3)) for a in range(-9, 9) for b in range(0, 18) if .15 < math.hypot(a + .5, b - 8.5) * .05 < (.42 if int((math.atan2(b - 8.5, a + .5) + 3.2) * 2.55) % 2 else .34)]; v.box(-.5, 0, -.3, .5, .1, .3, '#7a5a3c'); M['vpParca'] = v
v, L = V(); v.box(-.35, 0, -.25, .35, .75, .25, KB('#4d5f4a', 3)); v.box(-.4, .75, -.3, .4, 1.25, .2, KOYU); L.box(-.3, .95, .2, .05, 1.15, .24, '#7af0a0'); v.box(.12, .9, .2, .3, 1.1, .26, '#c9a23c'); v.box(.3, 1.25, -.2, .36, 2.6, -.14, '#8d9296'); v.box(-.6, .2, .3, -.45, .5, .5, '#17181a'); M['vpTelsiz'], M['vpTelsizL'] = v, L
v, L = V(); v.box(-.1, 0, -.1, .1, 4.2, .1, DM_ if False else '#6d757b'); v.box(-.25, 0, -.25, .25, .2, .25, '#5a5e58'); v.box(-.2, 4.0, -.1, .2, 4.35, .7, '#3a4448'); v.box(-.14, 4.05, .7, .14, 4.3, .78, '#0f1518'); L.box(-.18, 4.35, .5, -.08, 4.42, .6, '#ff3a20'); v.box(-.3, 4.35, -.15, .3, 4.42, .8, '#2b3236'); M['vpKamera'], M['vpKameraL'] = v, L
v = Voxel(.1); v.box(-.05, 0, -.05, .05, .1, .05, '#b99a62'); v.v.clear(); [v.box(-.05 + .04 * (j % 2), j * .1, -.05, .05 + .04 * (j % 2), j * .1 + .1, .05, '#b99a62' if j % 3 else '#96794a') for j in range(110)]; M['vpHalat'] = v
v = Voxel(.1); [v.box(-(.7 - max(0, (abs(k) - 13)) * .09), .1 + (.02 * max(0, k - 14)), k * .1, (.7 - max(0, (abs(k) - 13)) * .09), .65, k * .1 + .1, lambda i, j, kk: hexc('#2f5f7c' if j > 2 else '#4a3424') * (.9 + .12 * hs(i, j, kk // 4))) for k in range(-19, 20)]; [v.erase(-(.55 - max(0, (abs(k) - 13)) * .09), .3, k * .1, (.55 - max(0, (abs(k) - 13)) * .09), .75, k * .1 + .1) for k in range(-17, 18)]; [v.box(-.55, .4, z, .55, .5, z + .3, '#8a6a48') for z in (-1.1, 0, 1.0)]; v.box(-.2, .3, -1.9, .2, .95, -1.5, '#3a3d3e'); M['vpTekne'] = v
if __name__ == '__main__': yaz_glb({k: m for k, m in M.items() if m.v}, sys.argv[1])
