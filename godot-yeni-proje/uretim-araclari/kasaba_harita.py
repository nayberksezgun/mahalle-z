#!/usr/bin/env python3
"""Korkuteli (hayali kasaba) -> veri/korkuteli*.json/.bin, veri/ot, veri/cali, lambalar, zemin + varliklar/kasaba_zemin.png. Kullanım: python3 kasaba_harita.py [proje kökü]"""
import json, math, random, sys, base64, zlib, os
import numpy as np
from PIL import Image, ImageDraw
from collections import deque
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter as bul
KOK = sys.argv[1] if len(sys.argv) > 1 else '..'; BD = os.path.dirname(os.path.abspath(__file__))
N = 176; R2 = N * 2; K = 24; P = 4; S = (N + 2 * K) * P; r = random.Random(1907)
YER, NODES, DECO, YUK, ADLAR, LAM = [], [], [], [], {}, []; BIN, YB = [], []
T = lambda p: [((x + K) * P, (y + K) * P) for x, y in p]
def egri(p, n=8):
    """noktalardan geçen yumuşak çizgi (Catmull-Rom)"""
    q = [p[0], *p, p[-1]]; o = []
    for a, b, c, d in zip(q, q[1:], q[2:], q[3:]):
        for i in range(n): t = i / n; o.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
    return o + [p[-1]]
def sik(p, a=1.0):
    o = []
    for (x0, y0), (x1, y1) in zip(p, p[1:]):
        n = max(1, int(math.dist((x0, y0), (x1, y1)) / a)); o += [(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n) for i in range(n)]
    return o + [p[-1]]
def ras(ciz): im = Image.new('L', (S, S)); d = ImageDraw.Draw(im); ciz(d); return np.asarray(im).astype(bool)
def cizgi(L):
    def f(d):
        for p, w in L: q = T(p); w = w * P; d.line(q, fill=1, width=round(w), joint='curve'); [d.ellipse((a - w / 2, b - w / 2, a + w / 2, b + w / 2), fill=1) for a, b in q]
    return f
gx, gy = np.meshgrid((np.arange(S) + .5) / P - K, (np.arange(S) + .5) / P - K)
# --- çay
CAY = egri([(204, 44), (184, 50), (162, 57), (140, 64), (118, 69), (96, 71), (74, 67), (54, 72), (34, 84), (14, 91), (-6, 94), (-28, 96)])
gur = bul(np.random.default_rng(8).random((S, S)), 9); gur = (gur - gur.min()) / np.ptp(gur)
cm = ras(cizgi([(CAY, .4)])); dc = edt(~cm) / P; su = dc < 3.1 + gur * 1.3; yatak = dc < 4.9 + gur * 1.8
# --- yollar: (tür, en, noktalar) a asfalt, t taş döşeme, p toprak
YOL = [('a', 4.6, egri([(95, 204), (95, 176), (95, 160), (96, 142), (96, 122), (96, 100), (96, 84), (96, 58), (95, 46), (92, 34), (91, 22)])),
    ('a', 3.6, egri([(95, 151), (112, 151), (132, 151), (152, 150), (158, 142), (158, 124), (154, 108), (149, 92), (146, 78), (145, 64), (145, 50)])),   # garaj caddesi + doğu köprüsü
    ('a', 3.2, [(95, 47.4), (120, 47.4), (145, 47.4), (168, 47.4)]), ('a', 3.0, [(116, 47.4), (116, 25)]), ('a', 3.0, [(160, 47.4), (160, 25)]), ('a', 3.2, egri([(92, 27), (104, 25), (116, 25), (140, 25), (160, 25), (170, 25)])),   # lojman
    ('t', 3.2, [(60, 121), (78, 121), (96, 121), (116, 121), (132, 121)]), ('t', 3.0, egri([(132, 121), (144, 122), (156, 122)])), ('t', 2.6, [(66, 121), (66, 104), (68, 98)]), ('t', 2.6, [(124, 121), (124, 100)]), ('t', 2.8, [(68, 98), (82, 98)]), ('t', 2.8, [(108, 98), (124, 99)]),     # çarşı
    ('t', 2.6, egri([(95, 58), (82, 56), (66, 58), (50, 57), (40, 60), (37, 70), (37, 82), (36, 96)])), ('t', 2.4, egri([(95, 40), (80, 41), (64, 40), (48, 42), (34, 44), (22, 48)])), ('t', 2.4, egri([(91, 26), (76, 24), (58, 22), (40, 26), (26, 34), (22, 48), (28, 58), (40, 60)])), ('t', 2.2, egri([(64, 40), (62, 31), (60, 22)])), ('t', 2.2, egri([(50, 57), (48, 50), (48, 42)])), ('t', 2.2, egri([(80, 41), (82, 48), (82, 56)])),        # yukarı mahalle
    ('p', 2.8, egri([(60, 121), (50, 122), (40, 116), (36, 106), (36, 96)])), ('p', 2.6, egri([(95, 153), (80, 154), (62, 152), (44, 154), (26, 150), (16, 138), (18, 122), (28, 112), (36, 106)])), ('p', 2.2, egri([(44, 154), (46, 140), (50, 130), (50, 122)])), ('p', 2.2, egri([(62, 152), (64, 164), (60, 176), (60, 204)])), ('a', 3.2, egri([(95, 166), (112, 166.5), (132, 165), (148, 164), (152, 150)])), ('p', 2.2, egri([(132, 165), (130, 176), (128, 204)])), ('p', 2.0, egri([(170, 25), (180, 22), (204, 20)])), ('p', 2.0, egri([(37, 82), (24, 79), (10, 74), (-28, 70)]))]
asf = ras(cizgi([(p, w) for t, w, p in YOL if t == 'a'])); tas = ras(cizgi([(p, w) for t, w, p in YOL if t == 't'])); pat = ras(cizgi([(p, w) for t, w, p in YOL if t == 'p'])); kald = ras(cizgi([(p, w + 1.7) for t, w, p in YOL if t == 'a'])) & ~yatak
MEY = (gx > 80) & (gx < 114) & (gy > 97) & (gy < 114.5); HALA = (gx > 66) & (gx < 88) & (gy > 146.2) & (gy < 153); GARA = (gx > 100) & (gx < 150) & (gy > 139) & (gy < 150); TRA = (gx > 77) & (gx < 107) & (gy > 5) & (gy < 21.5)
SAHA = (gx > 104) & (gx < 126) & (gy > 125.2) & (gy < 135.4); CAYB = (gx > 60) & (gx < 78) & (gy > 81) & (gy < 91); PARK = (gx > 122) & (gx < 154) & (gy > 28.5) & (gy < 36.5)
plz = SAHA | CAYB | PARK | MEY | HALA | GARA | TRA; yolm = asf | tas | pat; KOPRU = {'Taş Köprü': (96, 71, 5.4), 'Tahta Köprü': (37, 82.4, 3.4), 'Doğu Köprüsü': (145.4, 62.5, 4.6)}
kop = np.zeros((S, S), bool)
for a, (x, z, w) in KOPRU.items(): kop |= (abs(gx - x) < w / 2) & (abs(gy - z) < 7.5)
suk = su & ~kop; du = edt(~yolm) / P
E = np.zeros((R2, R2), np.uint8); DOLU = np.zeros((S, S), bool)
def alan(x0, y0, x1, y1): return slice(max(0, int((y0 + K) * P)), int((y1 + K) * P)), slice(max(0, int((x0 + K) * P)), int((x1 + K) * P))
def kapat(x0, z0, x1, z1): E[max(0, round(z0 * 2)):round(z1 * 2), max(0, round(x0 * 2)):round(x1 * 2)] = 1
OL = {'ksKonak': (5.2, 4.2), 'ksBag': (5.0, 3.6), 'ksDukkan': (3.8, 3.9), 'ksBlok': (7.4, 4.4), 'ksHan': (12.2, 6.8), 'ksCami': (7.8, 6.6), 'ksHamam': (7.0, 5.1), 'ksHal': (11.4, 5.2), 'ksTrafo': (7.8, 4.6), 'yb_karakol': (7.6, 5.1), 'yb_eczane': (5.2, 3.1), 'yb_okul': (5.2, 5.1), 'yb_otogar': (10.2, 3.6), 'yb_firin': (5.2, 4.1), 'yb_kahve': (6.2, 4.1), 'yb_benzinlik': (6.8, 2.6), 'yb_elektrik': (6.2, 4.1)}
def olc(ad): return next(v for k, v in OL.items() if ad.startswith(k))
def dik(ad, x, z, yon):       # x,z: ön cephenin ortası
    w, d = olc(ad); return [(x - w / 2, z - d, x + w / 2, z), (x - d, z - w / 2, x, z + w / 2), (x - w / 2, z, x + w / 2, z + d), (x, z - w / 2, x + d, z + w / 2)][yon]
def bina(ad, x, z, yon=0, zorla=False, pay=.35, nm=None):
    x0, z0, x1, z1 = dik(ad, x, z, yon); a = alan(x0 - pay, z0 - pay, x1 + pay, z1 + pay)
    if not zorla and (yolm[a].any() or DOLU[a].any() or yatak[a].any() or plz[a].any() or x0 < 3 or z0 < 3 or x1 > N - 3 or z1 > N - 3): return False
    if DOLU[alan(x0 + .3, z0 + .3, x1 - .3, z1 - .3)].any() or yolm[alan(x0, z0, x1, z1)].any(): print('CAKISMA', ad, x, z)
    DOLU[alan(x0, z0, x1, z1)] = True; kapat(x0 + .1, z0 + .1, x1 - .1, z1 - .1); BIN.append([ad, x, z, yon]); (YB if ad.startswith('yb_') else YER).append([ad, round(x, 2), round(z, 2), round(yon * math.pi / 2, 4), 1.0]); ADLAR[nm or ad] = [round(x, 2), round(z, 2)]; return True
def koy(ad, x, z, yaw=0.0, w=0, d=0, s=1.0):
    YER.append([ad, round(x, 2), round(z, 2), round(yaw, 3), s])
    if w: kapat(x - w / 2, z - d / 2, x + w / 2, z + d / 2); DOLU[alan(x - w / 2, z - d / 2, x + w / 2, z + d / 2)] = True
# --- adı olan yerler
bina('ksHan', 82.5, 97, 0, True); bina('ksDukkan0', 104.4, 97, 0, True); bina('ksDukkan4', 108.4, 97, 0, True); bina('ksDukkan5', 112.4, 97, 0, True)
koy('ksSaat', 104.6, 106.2, 0, 3.4, 3.4); ADLAR['ksSaat'] = [104.6, 108]
for i, ad in enumerate(('yb_kahve', 'ksDukkan1', 'ksDukkan3', 'yb_firin')): bina(ad, (72.0, 77.4, 81.4, 86.4)[i], 119.2, 0, True)
for i, ad in enumerate(('yb_elektrik', 'ksDukkan2', 'ksDukkan5', 'ksDukkan0', 'ksDukkan1')): bina(ad, (103.2, 108.5, 112.5, 116.6, 120.4)[i], 119.2, 0, True, nm=ad if i < 2 else 'x%d' % i)
bina('yb_otogar', 109, 141.6, 0, True); bina('yb_karakol', 129.5, 141.6, 0, True); bina('yb_benzinlik', 143, 139.4, 0, True)
bina('ksHal', 76, 148.2, 0, True); E[round(144.4 * 2):297, round(71.6 * 2):round(80.4 * 2)] = 0; koy('ksPano', 65.4, 148.2, 0, 1.4, .8); ADLAR['halPano'] = [65.4, 148.2]; bina('ksCami', 57.5, 53.4, 0, True); bina('ksHamam', 73.4, 53.6, 0, True)
bina('yb_okul', 126, 44.8, 0, True); bina('yb_eczane', 105.6, 44.9, 0, True); koy('ksSuKulesi', 170, 40, 0, 2.8, 2.8); ADLAR['ksSuKulesi'] = [170, 41.6]
bina('ksTrafo', 91.5, 13.2, 0, True); [koy('ksKazan', x, 14.6, 0, 2.8, 2.0) for x in (81.5, 101.5)]; koy('ksKazan', 101.5, 10.2, 0, 2.8, 2.0); koy('ksKazan', 81.5, 10.2, 0, 2.8, 2.0)
for x in range(78, 107, 2):
    koy('ksTel', x + .5, 5.6, 0, 2, .3)
    if not 87.5 < x + .5 < 95: koy('ksTel', x + .5, 21.2, 0, 2, .3)
for z in range(6, 21, 2): koy('ksTel', 77.5, z + .6, math.pi / 2, .3, 2); koy('ksTel', 107.3, z + .6, math.pi / 2, .3, 2)
PIL = [(92, 2.5), (110, 8), (133, 9), (155, 8), (173, 12)]; [koy('ksPilon', x, z, .3, 2.2, 2.2) for x, z in PIL[1:]]
# ışık panoları: her mahallenin sokağında bir tane
PANO = {'Çarşı': (90.2, 113.2), 'Garaj': (119.6, 148.0), 'Bağlar': (56.5, 149.6), 'Yukarı Mahalle': (66.5, 55.4), 'Lojmanlar': (134, 49.9)}
for a, (x, z) in PANO.items(): koy('ksPano', x, z, 0, 1.4, .8); ADLAR['pano ' + a] = [x, z]
# köprü korkulukları
for x0 in (93.0, 99.0): koy('ksBaba', x0, 66.0, 0, .8, .8); koy('ksBaba', x0, 76.4, 0, .8, .8); [koy('ksKorkuluk', x0, 67.4 + i * 1.9, math.pi / 2, .5, 2) for i in range(5)]
for x0 in (35.1, 38.9): [koy('ksTahtaKork', x0, 78.6 + i * 1.95, math.pi / 2, .3, 2) for i in range(5)]
for x0 in (142.9, 148.1): [koy('ksKorkuluk', x0, 58.4 + i * 1.95, math.pi / 2, .5, 2) for i in range(5)]
# meydan ve garaj eşyası
for i, (x, z) in enumerate(((84, 103.4), (88.4, 103.6), (84, 108.4), (88.6, 108.6))): koy('sh_tezgah%d' % (i % 2), x, z, 0, 2.6, 1.4)
koy('ksCesme', 110.8, 104.2, 0, 2.2, 1.4); koy('ksCeviz', 109.8, 111.6, .4, .6, .6); koy('ksCeviz', 82.6, 112.6, 1.4, .6, .6); [koy('adBank', x, z, 0, 1.3, .5) for x, z in ((100.6, 109.6), (108.2, 113.4), (86, 112.9))]
koy('sh_otobus', 103, 146.6, .15, 2.6, 7.8); koy('sh_otobus', 113.4, 146.2, -.08, 2.6, 7.8); koy('sh_lastik', 118.4, 142.4, 0, 1.4, 1); ADLAR['tir'] = [127.5, 147.2]
koy('ksBarikat', 92.4, 168.6, .1, 3.4, 1); koy('ksBarikat', 98.2, 169.2, -.1, 3.4, 1); koy('sh_nobet', 100.6, 165.8, 0, 3.4, 2); koy('ksKasa', 85.6, 147.2, .2, 1.8, .7); koy('adKasa', 109.0, 45.4, .2, .9, .8)
koy('ksKale', 104.9, 130.3, math.pi / 2, .6, 3); koy('ksKale', 125.1, 130.3, -math.pi / 2, .6, 3); [koy('ksTel', x, 125.4, 0, 2, .3) for x in range(105, 126, 2) if x != 115]
for i, (x, z) in enumerate(((63, 83.6), (67.4, 83.2), (72, 83.8), (75.4, 87), (64.6, 87.8), (69.8, 88.2))): koy('adMasa', x, z, .2 * i, 1.9, 1); koy('adSemsiye%d' % (i % 2), x, z - .9)
koy('ksSalincak', 127, 31.4, 0, 3, 1.4); koy('ksKaydirak', 132, 31, 0, .8, 2); koy('ksSalincak', 146, 32, 0, 3, 1.4); koy('ksCeviz', 139, 32, 0, .6, .6); [koy('adBank', x, 35.4, 0, 1.3, .5) for x in (128, 135, 143, 149)]
[koy('ksMezar', 10 + (i % 3) * 5.6, 56 + (i // 3) * 3.4, 0, 4.4, 1.9) for i in range(9)]
# --- evler: sokak boyunca, yüzü sokağa
MAH = {'Çarşı': (60, 88, 134, 128), 'Garaj': (97.5, 128, 170, 172), 'Bağlar': (4, 100, 91, 172), 'Yukarı Mahalle': (8, 14, 90, 76), 'Lojmanlar': (98, 4, 174, 58)}
def mah(x, z):
    for a, (x0, z0, x1, z1) in MAH.items():
        if x0 <= x <= x1 and z0 <= z <= z1: return a
    return ''
say = {}; MCAP = {'Çarşı': 14, 'Garaj': 11, 'Bağlar': 15, 'Yukarı Mahalle': 27, 'Lojmanlar': 14}
SEC = {'Çarşı': lambda: r.choice(('ksDukkan0', 'ksDukkan1', 'ksDukkan2', 'ksDukkan3', 'ksDukkan4', 'ksKonak1', 'ksKonak0')), 'Garaj': lambda: r.choice(('ksDukkan2', 'ksKonak1', 'ksBag2', 'ksBag2', 'ksKonakY', 'ksBag1')), 'Bağlar': lambda: r.choice(('ksBag0', 'ksBag1', 'ksBag2', 'ksBag0', 'ksKonak1')),
    'Yukarı Mahalle': lambda: r.choice(('ksKonak0', 'ksKonak1', 'ksKonak2', 'ksKonak0', 'ksKonak2', 'ksKonakY')), 'Lojmanlar': lambda: 'ksBlok%d' % r.randrange(3)}
DOLU[alan(98, 40, 111, 45)] |= False
nok = [(q, w) for t, w, p in YOL for q in sik(p, 1.0)]; r.shuffle(nok)
for tur in range(2):
    for (x, z), w in nok:
        m = mah(x, z)
        if not m or say.get(m, 0) >= MCAP[m]: continue
        for yon in ((0, 1, 3, 0) if tur == 0 else (0, 3, 1, 0)):
            ad = SEC[m](); g = w / 2 + (1.5 if m != 'Bağlar' else 2.6) + r.random() * (.4 if m != 'Bağlar' else 1.5); X, Z = [(x, z - g), (x - g, z), 0, (x + g, z)][yon]
            if m == 'Lojmanlar' and yon: continue
            if bina(ad, X, Z, yon, pay=.5 if m in ('Çarşı', 'Yukarı Mahalle') else 1.6 if m == 'Garaj' else 1.8 if m == 'Lojmanlar' else 2.2, nm='x'): say[m] = say.get(m, 0) + 1; break
print('ev', say)
# --- elma bahçeleri: taş duvarlı parseller
BAH = [(20, 126, 44, 147), (4, 112, 14, 136), (54, 126, 88, 143), (30, 158, 57, 172), (40, 100, 58, 116), (8, 154, 24, 170), (68, 160, 88, 172)]
def uygun(x, z, w=.6): i, j = int((z + K) * P), int((x + K) * P); return not (yolm[alan(x - w, z - w, x + w, z + w)].any() or DOLU[alan(x - w, z - w, x + w, z + w)].any() or yatak[i, j] or plz[i, j])
elma = 0; bahce = np.zeros((S, S), bool)
for x0, z0, x1, z1 in BAH:
    bahce[alan(x0, z0, x1, z1)] = True
    for a in range(int((x1 - x0) // 4.2)):
        for b in range(int((z1 - z0) // 4.2)):
            x, z = x0 + 2.4 + a * 4.2 + r.uniform(-.3, .3), z0 + 2.4 + b * 4.2 + r.uniform(-.3, .3)
            if uygun(x, z, 1.3) and r.random() < .92: YER.append(['ksElma%d' % r.randrange(2), round(x, 2), round(z, 2), round(r.random() * 6, 2), round(r.uniform(.9, 1.15), 2)]); kapat(x - .25, z - .25, x + .25, z + .25); DOLU[alan(x - .4, z - .4, x + .4, z + .4)] = True; elma += 1
    for x in range(int(x0) + 1, int(x1), 2):
        for z in (z0, z1):
            if uygun(x, z, 1.1) and r.random() < .86: koy('ksTasDuvar', x, z, 0, 2, .4)
    for z in range(int(z0) + 1, int(z1), 2):
        for x in (x0, x1):
            if uygun(x, z, 1.1) and r.random() < .86: koy('ksTasDuvar', x, z, math.pi / 2, .4, 2)
for _ in range(60):
    b = r.choice(BAH); x, z = r.uniform(b[0] + 1, b[2] - 1), r.uniform(b[1] + 1, b[3] - 1)
    if uygun(x, z, 1.0): koy('ksKasa', x, z, r.uniform(-.5, .5), 1.8, .7); break
print('elma', elma)
# --- lambalar ve direkler: mahallesi yazılı (son alan), ışık oyunu bunu okur
MNO = {a: i for i, a in enumerate(MAH)}; son = []; dir_ = []
for t, w, p in YOL:
    for x, z in sik(p, 1.0):
        m = mah(x, z)
        for s in (-1, 1):
            for a in range(4):
                X, Z = x + (w / 2 + .5) * [s, 0, s * .7, -s * .7][a], z + (w / 2 + .5) * [0, s, .7, .7][a]
                if m and 3 < X < N - 3 and 3 < Z < N - 3 and uygun(X, Z, .2) and all(math.dist((X, Z), q) > 10.5 for q in son): son.append((X, Z)); LAM.append([round(X, 2), round(Z, 2), 0.0, 4, 0, MNO[m]]); DOLU[alan(X - .3, Z - .3, X + .3, Z + .3)] = True; break
        for s in (1, -1):
            X, Z = x + s * (w / 2 + 1.3), z + .4
            if 3 < X < N - 3 and 3 < Z < N - 3 and uygun(X, Z, .3) and all(math.dist((X, Z), q) > 17 for q in dir_) and t != 't' or m == 'Çarşı' and uygun(X, Z, .3) and all(math.dist((X, Z), q) > 19 for q in dir_): dir_.append((X, Z)); koy('ksDirek', X, Z, r.choice((0, .3, -.3)), .4, .4); break
for q in ((92.6, 104.2), (99.6, 112.6), (112.6, 109.4)): LAM.append([q[0], q[1], 0.0, 4, 0, 0])
# --- tepeler: kenarlarda çamlık yükselti
bd = edt(~DOLU) / P; dy = edt(~yatak) / P; kd = np.minimum(np.minimum(gx, N - gx), np.minimum(gy, N - gy)); tepe = np.clip((20 - kd) / 16 + np.clip(1.4 - np.hypot((gx - 128) / 22, (gy - 104) / 30), 0, 1) * 0 + (gur - .5) * 1.2, 0, 1)
bos = (gx > 100) & (gx < 142) & (gy > 76) & (gy < 94); tepe = np.maximum(tepe, bos * np.clip(edt(bos) / P / 5, 0, 1) * (.4 + gur))
H = np.clip(np.minimum(np.minimum(np.minimum(du - 2.0, (N - gy) * .8 - .6), bd - 1.6), np.minimum(dy - 1.4, edt(~(plz | bahce)) / P - 1.2)) * .62, 0, 1) * tepe * (1.1 + 3.2 * gur * np.clip(tepe, .2, 1)); H1 = H[K * P + 2:(K + N) * P:P, K * P + 2:(K + N) * P:P]; H1 = np.floor(H1 / .5) * .5; H1[H1 < .5] = 0
for j, i in np.argwhere(H1 > 0): E[j * 2:j * 2 + 2, i * 2:i * 2 + 2] = 1
ss = suk[K * P + 1:(K + N) * P:2, K * P + 1:(K + N) * P:2][:R2, :R2]; E[ss] = 1
NOK = {}
def arali(x, z, a):
    k = (int(x // 5), int(z // 5)); return not any(math.dist((x, z), q) < a for u in (-1, 0, 1) for w in (-1, 0, 1) for q in NOK.get((k[0] + u, k[1] + w), ()))
def ekle(x, z): NOK.setdefault((int(x // 5), int(z // 5)), []).append((x, z))
kv = 0
for x, z in sik(CAY, 1.0):          # çay boyu kavaklar
    for s in (-1, 1):
        X, Z = x + r.uniform(-1, 1), z + s * r.uniform(6.4, 8.6)
        if r.random() < .55 and 2 < X < N - 2 and 2 < Z < N - 2 and uygun(X, Z, 1.0) and arali(X, Z, 2.3): YER.append(['ksKavak%d' % r.randrange(2), round(X, 2), round(Z, 2), round(r.random() * 6, 2), round(r.uniform(.85, 1.2), 2)]); ekle(X, Z); kapat(X - .25, Z - .25, X + .25, Z + .25); kv += 1
for _ in range(5000):         # haritanın dışında orman sürer
    x, z = r.uniform(-16, N + 16), r.uniform(-20, N + 9); i, j = int((z + K) * P), int((x + K) * P)
    if 1.5 < x < N - 1.5 and 1.5 < z < N - 1.5 or yatak[i, j] or du[i, j] < 1.6 or not arali(x, z, 2.6) or dy[i, j] < 2: continue
    ekle(x, z); YUK.append([r.choice(('tree_8', 'tree_9', 'tree_8', 'tree_5')), round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.9, 1.35), 2), 0.0])
for _ in range(9000):
    x, z = r.uniform(1.5, N - 1.5), r.uniform(1.5, N - 1.5); i, j = int((z + K) * P), int((x + K) * P); t = tepe[i, j]
    if yatak[i, j] or plz[i, j] or bahce[i, j] or du[i, j] < 1.6 or bd[i, j] < 1.5 or DOLU[alan(x - 1.4, z - 1.4, x + 1.4, z + 1.4)].any() or dy[i, j] < 1.5: continue
    if t < .25 and r.random() < .72 or not arali(x, z, 1.9 if t > .3 else 4.4): continue
    ekle(x, z); h = H1[int(z), int(x)]; m = r.choice(('tree_8', 'tree_9', 'tree_8', 'tree_5')) if t > .3 else r.choice(('tree_1', 'tree_3', 'tree_5', 'tree_0')); q = [round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.9, 1.3), 2)]
    if h > 0: YUK.append([m] + q + [float(h)])
    else: NODES.append(['tree', m] + q + [6]); kapat(x - .25, z - .25, x + .25, z + .25)
for _ in range(120):       # çay taşları
    x, z = r.choice(CAY); X, Z = x + r.uniform(-2, 2), z + r.choice((-1, 1)) * r.uniform(2.6, 5); i, j = int((Z + K) * P), int((X + K) * P)
    if 1 < X < N - 1 and not kop[i, j] and yatak[i, j]: YER.append(['adKaya%d' % r.randrange(2), round(X, 2), round(Z, 2), round(r.random() * 6, 2), round(r.uniform(.28, .5), 2)])
KO = np.zeros((S, S), bool)
for a_, b_, c_, d_ in ((55.4, 53.4, 59.6, 57), (80, 97, 90, 101.5), (88, 13.2, 97, 19), (70, 148.4, 90, 152)): KO[alan(a_, b_, c_, d_)] = True       # kapı önleri boş
for (x, z), w in r.sample(nok, 260):
    X, Z = x + r.uniform(-3, 3), z + r.uniform(-3, 3); m = mah(X, Z)
    if m and uygun(X, Z, .8) and not KO[int((Z + K) * P), int((X + K) * P)]: ad, w, d = r.choice({'Bağlar': (('ksKasa', 1.8, .7), ('adBisiklet', 1.4, .5)), 'Garaj': (('sh_lastik', 1.4, 1), ('sh_cop1', 1.2, .7), ('adKonteyner', 1.6, .9)), 'Çarşı': (('ksKasa', 1.8, .7), ('sh_cop0', 1, .8), ('adBank', 1.3, .5)), 'Yukarı Mahalle': (('ksCesme', 2.2, 1.4), ('adBank', 1.3, .5), ('sh_moloz1', 0, 0), ('ksKasa', 1.8, .7)), 'Lojmanlar': (('adKonteyner', 1.6, .9), ('adBank', 1.3, .5), ('adBisiklet', 1.4, .5))}[m]); koy(ad, X, Z, r.uniform(-.4, .4), w, d)
print('kavak', kv, 'agac', len(NODES), 'yuk', len(YUK), 'yer', len(YER), 'lamba', len(LAM), [sum(l[5] == i for l in LAM) for i in range(5)])
# --- zemin dokusu
C = np.zeros((S, S, 3)); C[:] = (.235, .290, .135); C[(gur > .58) & (tepe < .3)] = (.275, .305, .150); ciz = SAHA & ((abs(gx - 115) < .15) | (gx < 104.6) | (gx > 125.4) | (gy < 125.8) | (gy > 134.8) | (abs(np.hypot(gx - 115, gy - 130.3) - 2) < .15)); C[bahce] = (.270, .300, .130)
for x0, z0, x1, z1 in BAH: C[bahce & (gx > x0) & (gx < x1) & (gy > z0) & (gy < z1) & (((gy - z0) % 4.2) < .9)] = (.40, .32, .20)
C[yatak] = (.40, .385, .33); C[pat] = (.42, .33, .21); C[kald] = (.44, .44, .42); C[tas] = (.47, .465, .44); C[MEY] = (.48, .47, .44); C[TRA] = (.42, .42, .40); C[HALA] = (.42, .33, .21); C[GARA] = (.30, .30, .295); C[asf] = (.29, .29, .285); C[suk] = (.03, .32, .36); C[SAHA] = (.30, .42, .17); C[ciz] = (.62, .62, .58); C[CAYB] = (.45, .44, .41); C[PARK] = (.44, .36, .24); C[kop & yatak & ~asf & (abs(gx - 96) < 4)] = (.47, .45, .40)
C[kop & (abs(gx - 37) < 2)] = (.42, .33, .21); C[kop & (abs(gx - 145.4) < 3)] = (.40, .40, .385)
Image.fromarray((np.clip(C, 0, 1) * 255).astype('u1')).save(KOK + '/varliklar/kasaba_zemin.png')
# --- ulaşım denetimi
def acikla(k0, E):
    A = np.zeros((R2, R2), bool); G = E > 0; G2 = G.copy(); G2[1:] |= G[:-1]; G2[:-1] |= G[1:]; G2[:, 1:] |= G[:, :-1]; G2[:, :-1] |= G[:, 1:]; q = deque([k0]); A[k0] = 1
    while q:
        j, i = q.popleft()
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if 0 <= j + a < R2 and 0 <= i + b < R2 and not A[j + a, i + b] and not G2[j + a, i + b]: A[j + a, i + b] = 1; q.append((j + a, i + b))
    return A
A = acikla((int(160 * 2), int(95.5 * 2)), E); print('ulasilan', round(A.mean(), 3))
for a, (x, z) in ADLAR.items():
    if a != 'x' and not A[int((z + .4) * 2):int((z + 2.6) * 2), int((x - 2) * 2):int((x + 2) * 2)].any(): print('ULASILMAZ', a, x, z)
W = lambda f: '%s/veri/%s' % (KOK, f)
# --- bırakılmış arabalar: [x, z, yön, yanık, tohum, renk]; tır [x, z, yön, tohum]
AR, TR = [], []; REN = [[.61, .60, .57], [.42, .35, .23], [.25, .33, .40], [.48, .23, .18], [.33, .38, .30], [.54, .51, .44]]
ay = [(p, w, q) for t, w, p in YOL if t == 'a' for q in range(3, len(sik(p)) - 3)]; r.shuffle(ay)
for p, w, q in ay:
    L = sik(p); (x, z), (x1, z1) = L[q], L[q + 2]; a = math.atan2(x1 - x, z1 - z); s = r.choice((-1, 1)); X, Z = x + math.cos(a) * s * (w / 2 - .75), z - math.sin(a) * s * (w / 2 - .75); m = mah(X, Z)
    if len(AR) < 20 and all(math.dist((X, Z), c) > 7 for c in ((96.9, 88.4), (150.6, 122.6), (127.5, 147.4), (139, 48.6), (109, 167.4), (103, 146.6), (113.4, 146.2), (119.6, 148.6), (134, 50.5))) and 4 < X < N - 4 and 4 < Z < N - 4 and not (92 < X < 100 and (62 < Z < 80 or Z > 158)) and not (140 < X < 150 and 54 < Z < 72) and all(math.dist((X, Z), c[:2]) > 9 for c in AR): AR.append([round(X, 2), round(Z, 2), round(a + r.uniform(-.15, .15), 3), int(r.random() < .35), r.randrange(10 ** 6), r.choice(REN)])
TR = [[96.9, 88.4, .22, 822259], [150.6, 122.6, 1.45, 629237], [127.5, 147.4, 1.5, 74514], [139, 48.6, 1.62, 912720], [109, 167.4, 1.5, 223952]]
def sgn(x, z, a, l, w, E=E):
    for q in np.arange(-l, l, .4): xx, zz = x + math.sin(a) * q, z + math.cos(a) * q; kapat(xx - w, zz - w, xx + w, zz + w)
[sgn(c[0], c[1], c[2], 1.4, .6) for c in AR]; [sgn(c[0], c[1], c[2], 4.4, .8) for c in TR]
A2 = acikla((int(160 * 2), int(95.5 * 2)), E); print('arabalarla ulasilan', round(A2.mean(), 3), 'araba', len(AR)); [print('KAPANDI', a) for a, (x, z) in ADLAR.items() if a != 'x' and not A2[int((z + .4) * 2):int((z + 2.6) * 2), int((x - 2) * 2):int((x + 2) * 2)].any()]
sj = json.load(open(W('susler.json'))); sj['korkuteli'] = {'y': [], 'a': AR, 't': TR}; json.dump(sj, open(W('susler.json'), 'w'), separators=(',', ':'))
# --- girilen binalar
A = A2; IC0 = json.load(open(BD + '/korkuteli_ic_eski.json')); SAB = {t: [b for b in IC0 if b['type'] == t] for t in ('ev', 'market', 'depo', 'ofis')}
KAPI = {'ksKonak0': -1.4, 'ksKonak1': 1.3, 'ksKonak2': 0, 'ksKonakY': 1.3, 'ksBag': .1, 'ksDukkan': 1.0, 'ksBlok': 0, 'ksHan': 0, 'ksCami': 0, 'ksHamam': -1.5, 'ksTrafo': -1.6}
AD2 = {'ksHan': ('Taş Han', 'ofis'), 'ksCami': ('Eski Cami', 'ofis'), 'ksHamam': ('Hamam', 'ofis'), 'ksTrafo': ('Trafo Binası', 'depo'), 'ksDukkan0': ('Berber', 'market'), 'ksDukkan1': ('Bakkal', 'market'), 'ksDukkan2': ('Nalbur', 'depo'), 'ksDukkan3': ('Kasap', 'market'), 'ksDukkan4': ('Saatçi', 'market'), 'ksDukkan5': ('Helvacı', 'market')}
YIC, dolug, evs = [], [], {}
IXY = [*PANO.values(), ADLAR['halPano'], (94.5, 14.4), (109, 46), (57.5, 55), (82.5, 99), (91.6, 15.4), (85.2, 98.8)]
ACIKTA = lambda x, z: all(math.dist((x, z), q) > 3 for q in IXY)      # iş yerlerinin önüne eşya düşmez
def bosE(x, z, w=.4): return not (E > 0)[int((z - w) * 2):int((z + w) * 2) + 1, int((x - w) * 2):int((x + w) * 2) + 1].any()
r.shuffle(BIN)
for ad, x, z, yon in sorted(BIN, key=lambda b: b[0] not in ('ksHan', 'ksCami', 'ksHamam', 'ksTrafo')):
    if ad.startswith(('yb_', 'ksHal')): continue
    nm, ty = AD2.get(ad, (None, 'ev')); m = mah(x, z)
    if ty == 'ev' and evs.get(m, 0) >= (6 if m == 'Yukarı Mahalle' else 4) or nm and sum(b['nm'] == nm for b in YIC) >= 2: continue
    k = next(v for q, v in KAPI.items() if ad.startswith(q)); a = yon * math.pi / 2; c, sn = math.cos(a), math.sin(a)
    for on in [1.0 + q * .2 for q in range(9)]:
        ex, ez = x + k * c + on * sn, z - k * sn + on * c
        if A[int(ez * 2), int(ex * 2)] and bosE(ex, ez):
            b = json.loads(json.dumps(r.choice(SAB[ty] if ty != 'ev' else [q for q in SAB['ev'] if not q['nm']]))); b.update(nm=nm, st=2 if ad == 'ksKonakY' else 0, dx=round(ex - .85 * sn, 2), dz=round(ez - .85 * c, 2), ex=round(ex, 2), ez=round(ez, 2)); YIC.append(b); evs[m] = evs.get(m, 0) + (ty == 'ev'); DOLU[alan(ex - 1.3, ez - 1.3, ex + 1.3, ez + 1.3)] = True; break
    else: nm and print('KAPI YOK', ad, x, z)
for n, b in enumerate(YIC): b['bi'] = n
json.dump(YIC, open(W('korkuteli_ic.json'), 'w'), separators=(',', ':'), ensure_ascii=False); print('ic', len(YIC), [b['nm'] for b in YIC if b['nm']], evs)
# --- kişiler, haydutlar, sandıklar
def yakin(x, z, w=.6, R=8, yol=True):
    for q in range(0, int((R / .3) ** 2)):
        a, u = q * 2.4, .3 * math.sqrt(q); X, Z = x + math.cos(a) * u, z + math.sin(a) * u; i, j = int((Z + K) * P), int((X + K) * P)
        if 2 < X < N - 2 and 2 < Z < N - 2 and A[int(Z * 2), int(X * 2)] and bosE(X, Z, w) and not DOLU[alan(X - w, Z - w, X + w, Z + w)].any() and (yol or not yolm[i, j]): return round(X, 2), round(Z, 2)
    print('YER YOK', x, z); return x, z
KISI = {'u0': (92.8, 164.6, .4), 'u1': (85.2, 98.8, 0), 'u2': (91.6, 15.4, 0)}
for ek in ('', 'yeni/'):
    npc = json.load(open(os.path.join(BD, '..', 'veri', ek + 'korkuteli_npc.json')))
    for n in npc: x, z = yakin(*KISI[n['id']][:2], .35, 4); n.update(x=x, z=z, yaw=KISI[n['id']][2])
    t = json.dumps(npc, ensure_ascii=False)
    for a, b in (('Doğudaki terk edilmiş karakolu temizle', 'Garaj’daki terk edilmiş karakolu temizle'), ('Güneydeki eczaneye yerleşen', 'Lojmanlar’daki eczaneye yerleşen'), ('Alt mahalle karanlıkta kaldı', 'Bağlar karanlıkta kaldı'), ('Alt mahalle seni sordu', 'Bağlar seni sordu'), ('Alt mahallede yine', 'Bağlar’da yine')): t = t.replace(a, b)
    open(W(ek + 'korkuteli_npc.json'), 'w').write(t)
def hay(L): return [[*yakin(x, z, .4, 5), s] for x, z, s in L]
json.dump([{'id': 'pusu0', 'bayrak': 'c0_temiz', 'ad': 'Haydut Pususu', 'lv': 3, 'yer': hay([(104, 46.6, 0), (110.5, 45.6, 0), (131.6, 50.6, 1), (112.4, 49.8, 1)])}, {'id': 'karakol1', 'bayrak': 'c1_temiz', 'ad': 'Haydut Kampı', 'lv': 3, 'yer': hay([(127.4, 143.6, 0), (132.6, 143.4, 0), (122.6, 141, 1), (136.6, 145.2, 1)])}], open(W('korkuteli_kamplar.json'), 'w'), ensure_ascii=False)
YG = json.load(open(BD + '/korkuteli_yagma_eski.json')); yerler = []; ozel = [q for q in YG['yerler'] if q.get('cont')]
for q, (x, z) in zip(ozel, ((102, 43.4), (109.4, 43.2), (135.4, 140.4), (123.8, 143.2), (134.6, 143.8), (135, 137.6))): q = dict(q); q['x'], q['z'] = yakin(x, z, .6, 7); yerler.append(q); koy('adKasa', q['x'], q['z'], 0, .9, .8)
def kay(kind): return next(dict(q) for q in YG['yerler'] if q['kind'] == kind and not q.get('cont'))
for c in AR[:14]: q = kay('car'); q.update(x=round(c[0] - math.sin(c[2]) * 1.7, 2), z=round(c[1] - math.cos(c[2]) * 1.7, 2)); yerler.append(q)
for c in TR: q = kay('truck'); q.update(x=round(c[0] - math.sin(c[2]) * 4.5, 2), z=round(c[1] - math.cos(c[2]) * 4.5, 2), ek={'yakit': 1}); yerler.append(q)
sokp = [q for q, w in nok if mah(*q)]
for kind, n, m in (('crate', 34, 'adKasa'), ('dumpster', 12, 'adKonteyner')):
    for t in range(5000):
        if sum(q['kind'] == kind and not q.get('cont') for q in yerler) >= n: break
        q = r.choice(sokp); a = r.random() * 6.28; u = r.uniform(1.8, 4.5); x, z = q[0] + math.cos(a) * u, q[1] + math.sin(a) * u
        if 3 < x < N - 3 and 3 < z < N - 3 and A[int(z * 2), int(x * 2)] and bosE(x, z, .7) and uygun(x, z, .7) and all(math.dist((x, z), (p['x'], p['z'])) > 6 for p in yerler): e = kay(kind); e.update(x=round(x, 2), z=round(z, 2)); yerler.append(e); koy(m, x, z, r.choice((0, 0, .3, -.4)), .9 if kind == 'crate' else 1.6, .8)
YG['yerler'] = yerler; json.dump(YG, open(W('korkuteli_yagma.json'), 'w'), separators=(',', ':'), ensure_ascii=False)
PAZAR = ESK = json.load(open(BD + '/korkuteli_eski.json')); PIC = []
for p in ESK['pickups'][::2]:
    for t in range(60):
        x, z = r.uniform(3, N - 3), r.uniform(3, N - 3); i, j = int((z + K) * P), int((x + K) * P)
        if ACIKTA(x, z) and A[int(z * 2), int(x * 2)] and bosE(x, z, .3) and not yolm[i, j] and not DOLU[i, j]: PIC.append([p[0], p[1], round(x, 2), round(z, 2), p[4], p[5]]); break
for t, m, n in (('rock', 'rock_0', 110), ('dead', 'deadTree', 30), ('scrap', 'scrap', 44)):
    ck = ESK['ornek'][t]
    for _ in range(n):
        for tt in range(80):
            x, z = r.uniform(3, N - 3), r.uniform(3, N - 3); i, j = int((z + K) * P), int((x + K) * P)
            if ACIKTA(x, z) and A[int(z * 2), int(x * 2)] and bosE(x, z, .8) and not plz[i, j] and du[i, j] > 1.2 and not DOLU[i, j] and bd[i, j] > 1 and (t != 'scrap' or mah(x, z)): NODES.append([t, m, round(x, 2), round(z, 2), round(r.random() * 6, 2), ck[5], ck[6]]); kapat(x - .3, z - .3, x + .3, z + .3); break
CAL, OT = [], bytearray()
for t in range(5200):
    x, z = r.uniform(2, N - 2), r.uniform(2, N - 2); i, j = int((z + K) * P), int((x + K) * P)
    if yatak[i, j] or yolm[i, j] or kald[i, j] or DOLU[i, j] or plz[i, j] or H1[int(z), int(x)] > 0: continue
    if t < 700 and A[int(z * 2), int(x * 2)] and du[i, j] > 1 and bosE(x, z, .3): CAL.append([round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.75, 1.25), 2), round(r.uniform(.88, 1.06), 2), r.randrange(3)])
    elif t >= 700: OT += int(x * 100).to_bytes(2, 'little') + int(z * 100).to_bytes(2, 'little') + bytes([r.randrange(70, 190), r.randrange(110, 180), r.randrange(3), 0])
json.dump(CAL, open(W('cali/korkuteli.json'), 'w'), separators=(',', ':')); open(W('ot/korkuteli.bin'), 'wb').write(OT)
sl = (slice(K * P + 2, (K + N) * P, P),) * 2; ZT = np.zeros((N, N), 'u1'); ZT[yatak[sl]] = 5; ZT[pat[sl]] = 3; ZT[(kald | plz | tas)[sl]] = 2; ZT[asf[sl]] = 1; ZT[suk[sl]] = 4
zj = json.load(open(W('zemin.json'))); zj['korkuteli'] = base64.b64encode(zlib.compress(ZT.tobytes(), 9)).decode(); json.dump(zj, open(W('zemin.json'), 'w'), separators=(',', ':'))
lj = json.load(open(W('lambalar.json'))); lj['korkuteli'] = LAM; json.dump(lj, open(W('lambalar.json'), 'w'), separators=(',', ':'), ensure_ascii=False)
# --- sürü yol alanları: 1 m hücre, hedef başına yön (0-7, 8 hedef, 255 yok)
HED = {'Çarşı': (98, 108.5), 'Garaj': (124, 149.6), 'Bağlar': (56, 151.4), 'Yukarı Mahalle': (52, 57.6), 'Lojmanlar': (130, 47.6), 'Hal': (76, 146.2), 'yol': (96, 126), 'tas': (96, 80), 'tahta': (36.8, 92), 'dogu': (146.4, 78), 'trafo': (93.4, 38), 'meydan': (97, 104), 'han': (82.5, 99.4)}
import heapq
E2 = E.copy(); [E2.__setitem__((slice(int(l[1] * 2), int(l[1] * 2) + 1), slice(int(l[0] * 2), int(l[0] * 2) + 1)), 1) for l in LAM]
bosh = (E2.reshape(N, 2, N, 2).max((1, 3)) == 0); Y8 = [(1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1), (1, -1)]; alanlar = []
for ad, (hx, hz) in HED.items():
    dd_ = np.full((N, N), 1e9); yon = np.full((N, N), 255, 'u1'); s0 = min(((j, i) for j in range(int(hz) - 4, int(hz) + 5) for i in range(int(hx) - 4, int(hx) + 5) if bosh[j, i]), key=lambda q: math.dist(q, (hz, hx))); dd_[s0] = 0; yon[s0] = 8; h = [(0, *s0)]
    while h:
        d0, j, i = heapq.heappop(h)
        if d0 > dd_[j, i]: continue
        for k_, (a, b) in enumerate(Y8):
            jj, ii = j + b, i + a
            if not (0 <= jj < N and 0 <= ii < N) or not bosh[jj, ii] or (a and b and not (bosh[j, ii] and bosh[jj, i])): continue
            m = d0 + math.hypot(a, b) + (0 if ZT[jj, ii] in (1, 2, 3) else .8)
            if m < dd_[jj, ii] - 1e-6: dd_[jj, ii] = m; yon[jj, ii] = (k_ + 4) % 8; heapq.heappush(h, (m, jj, ii))
    _, (Jn, In) = edt(yon == 255, return_indices=True)
    for j, i in np.argwhere(yon == 255): a, b = In[j, i] - i, Jn[j, i] - j; yon[j, i] = int(round(math.atan2(b, a) / (math.pi / 4))) % 8
    alanlar.append(yon); print(ad, 'ulasan', round(float((dd_ < 1e8).mean()), 3), end=' ')
print(); np.stack(alanlar).tofile(W('korkuteli_yol.bin'))
d = dict(seed=30901938, key=7, N=N, R2=R2, pc=dict(x=95.5, z=166), start=dict(x=95.5, z=164), crate=None, sun=[0.4148699, -0.8297398, -0.3733829], nodes=NODES, pickups=PIC, deco=[], signs=[], fires=[], boats=[], pond={}, varil=[], dalga=[], yer=YER, yuk=YUK, adlar=ADLAR, pano={a: list(q) for a, q in PANO.items()}, mah={a: list(q) for a, q in MAH.items()}, yeni=1, hed={a: list(q) for a, q in HED.items()})
json.dump(d, open(W('korkuteli.json'), 'w'), separators=(',', ':'), ensure_ascii=False, default=float); E.tofile(W('korkuteli_engel.bin')); np.zeros((R2, R2), 'u1').tofile(W('korkuteli_deniz.bin')); (H1 * 2).astype('u1').tofile(W('korkuteli_yukselti.bin'))
print('yer', len(YER), 'dugum', len(NODES), 'toplanan', len(PIC), 'sandik', len(yerler)); json.dump([[q[0], q[1], q[2]] for q in YB], open('/tmp/kork/yb.json', 'w')); json.dump({'adlar': ADLAR, 'pano': PANO, 'kopru': KOPRU, 'mah': MAH}, open('/tmp/kork/plan.json', 'w'), ensure_ascii=False)
