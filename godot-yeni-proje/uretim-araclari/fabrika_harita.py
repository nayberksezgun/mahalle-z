#!/usr/bin/env python3
"""Fabrika (demir çelik) -> veri/fabrika*.json/.bin + varliklar/celik_zemin.png. Kullanım: python3 fabrika_harita.py [proje kökü]"""
import json, math, random, sys, base64, zlib, os
import numpy as np
from PIL import Image, ImageDraw
from collections import deque
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter as bul
KOK = sys.argv[1] if len(sys.argv) > 1 else '..'; BD = os.path.dirname(os.path.abspath(__file__))
N = 148; R2 = N * 2; K = 24; P = 4; S = (N + 2 * K) * P; r = random.Random(1937)
YER, NODES, YUK, ADLAR, LAM = [], [], [], {}, []; BIN, YB = [], []
T = lambda p: [((x + K) * P, (y + K) * P) for x, y in p]
def egri(p, n=8):
    q = [p[0], *p, p[-1]]; o = []
    for a, b, c, d in zip(q, q[1:], q[2:], q[3:]):
        for i in range(n): t = i / n; o.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
    return o + [p[-1]]
def sik(p, a=1.0):
    o = []
    for (x0, y0), (x1, y1) in zip(p, p[1:]): n = max(1, int(math.dist((x0, y0), (x1, y1)) / a)); o += [(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n) for i in range(n)]
    return o + [p[-1]]
def ras(ciz): im = Image.new('L', (S, S)); d = ImageDraw.Draw(im); ciz(d); return np.asarray(im).astype(bool)
def cizgi(L):
    def f(d):
        for p, w in L: q = T(p); w = w * P; d.line(q, fill=1, width=round(w), joint='curve'); [d.ellipse((a - w / 2, b - w / 2, a + w / 2, b + w / 2), fill=1) for a, b in q]
    return f
gx, gy = np.meshgrid((np.arange(S) + .5) / P - K, (np.arange(S) + .5) / P - K)
gur = bul(np.random.default_rng(18).random((S, S)), 9); gur = (gur - gur.min()) / np.ptp(gur); gr2 = bul(np.random.default_rng(5).random((S, S)), 3); gr2 = (gr2 - gr2.min()) / np.ptp(gr2)
D_ = lambda x0, z0, x1, z1: (gx > x0) & (gx < x1) & (gy > z0) & (gy < z1)
# --- yollar ve sahalar
YOL = [('a', 5.0, [(74, 172), (74, 142), (74, 120)]), ('a', 4.2, [(74, 120), (20, 120)]), ('a', 4.2, [(74, 120), (124, 120)]), ('a', 3.8, egri([(124, 120), (134, 118), (138, 108), (138, 96), (138, 84), (138, 60), (134, 50), (120, 47.6), (100, 47.6)])), ('a', 3.8, [(100, 47.6), (60, 47.6), (30, 53.6), (14, 53.6)]),
    ('a', 3.6, egri([(14, 53.6), (7, 60), (6, 76), (6, 96), (8, 112), (20, 120)])), ('a', 4.0, [(74, 120), (74, 96), (74, 84)]), ('a', 3.2, [(20, 120), (20, 137), (52, 137), (74, 137)]), ('p', 2.4, egri([(138, 60), (146, 56), (172, 54)])), ('p', 2.2, egri([(6, 96), (-4, 98), (-28, 96)])), ('a', 3.4, [(112, 120), (112, 138)])]
HOL = (44, 53, 106, 84); hol = D_(*HOL); HURDA = D_(111, 54, 135, 84); KOMUR = D_(10, 58, 38, 84); FIR = D_(54, 24, 112, 47); PLZ = D_(56, 102, 96, 119); GUC = D_(12, 26, 46, 52); STOK = D_(86, 95.5, 131, 105.5); HAD = D_(25, 96.5, 47, 111.8); DEP = D_(100, 124, 126, 141); CUR = D_(112, 4, 144, 44)
RZ = 92.0; ray = D_(-24, RZ - 1.6, N + 24, RZ + 1.6); ray2 = D_(108, 86.6, 136, 89.6)
asf = ras(cizgi([(p, w) for t, w, p in YOL if t == 'a'])); pat = ras(cizgi([(p, w) for t, w, p in YOL if t == 'p'])); kald = ras(cizgi([(p, w + 1.2) for t, w, p in YOL if t == 'a']))
beton = hol | STOK | HAD | FIR | PLZ | GUC | DEP; plz = beton | HURDA | KOMUR | ray | ray2; yolm = asf | pat; du = edt(~yolm) / P
E = np.zeros((R2, R2), np.uint8); DOLU = np.zeros((S, S), bool)
def alan(x0, y0, x1, y1): return slice(max(0, int((y0 + K) * P)), int((y1 + K) * P)), slice(max(0, int((x0 + K) * P)), int((x1 + K) * P))
def kapat(x0, z0, x1, z1): E[max(0, round(z0 * 2)):round(z1 * 2), max(0, round(x0 * 2)):round(x1 * 2)] = 1
OL = {'clFirin': (16.2, 9.4), 'clKazanD': (12.2, 7.2), 'clAtolye': (10.2, 6.2), 'clHadde': (18.2, 7.8), 'clYemek': (10.6, 4.8), 'clRevir': (7.8, 4.4), 'clDepo': (10.2, 8.2), 'clIdare': (12.2, 5.2), 'clIsci': (7.2, 3.6), 'yb_benzinlik': (6.8, 2.6), 'yb_elektrik': (6.2, 4.1)}
def dik(ad, x, z, yon): w, d = next(v for k, v in OL.items() if ad.startswith(k)); return [(x - w / 2, z - d, x + w / 2, z), (x - d, z - w / 2, x, z + w / 2), 0, (x, z - w / 2, x + d, z + w / 2)][yon]
def bina(ad, x, z, yon=0, nm=None):
    x0, z0, x1, z1 = dik(ad, x, z, yon)
    if DOLU[alan(x0 + .3, z0 + .3, x1 - .3, z1 - .3)].any() or asf[alan(x0, z0, x1, z1)].any(): print('CAKISMA', ad, x, z)
    DOLU[alan(x0, z0, x1, z1)] = True; kapat(x0 + .1, z0 + .1, x1 - .1, z1 - .1); BIN.append([ad, x, z, yon]); (YB if ad.startswith('yb_') else YER).append([ad, round(x, 2), round(z, 2), round(yon * math.pi / 2, 4), 1.0]); ADLAR[nm or ad] = [round(x, 2), round(z, 2)]
def koy(ad, x, z, yaw=0.0, w=0, d=0, s=1.0, nm=None):
    YER.append([ad, round(x, 2), round(z, 2), round(yaw, 3), s]); nm and ADLAR.__setitem__(nm, [round(x, 2), round(z, 2)])
    if w: kapat(x - w / 2, z - d / 2, x + w / 2, z + d / 2); DOLU[alan(x - w / 2, z - d / 2, x + w / 2, z + d / 2)] = True
# --- yüksek fırın sahası
bina('clFirin', 78, 44.6); [koy('clCowper', x, 35.6, 0, 3.6, 3.6) for x in (90.6, 95.2, 99.8)]; koy('clBaca0', 63.6, 33, 0, 4, 4, nm='clBaca0'); koy('clBaca1', 57.8, 38.6, 0, 4, 4, nm='clBaca1'); koy('clBacaD', 106.6, 37.4, 0, 4, 4, nm='baca'); [koy('clBoru', x, 40.6, 0) for x in (89, 93, 97, 101)]
koy('clKumanda', 73.6, 46.0, 0, 1, .7, nm='k_firin'); koy('clPota', 78, 46.6, 0, 2.8, 2, nm='ocak')
# --- güç: kazan dairesi, soğutma kulesi, tanklar
bina('clKazanD', 36, 48.6); koy('clSogutma', 19.5, 37.5, 0, 10.6, 10.6, nm='sogutma'); koy('clTank', 48.6, 40.6, 0, 5, 5); [koy('ksKazan', x, 40.2, 0, 2.8, 2) for x in (28.6, 32.4)]; koy('clKumanda', 40.4, 49.4, 0, 1, .7, nm='k_kazan'); [koy('clBoru', x, 50.4, 0) for x in (48, 52)]
# --- üretim holü: çatısı çökmüş, makineler sırada
for x in range(HOL[0] + 1, HOL[2], 10):
    for z in (HOL[1] + 1.0, HOL[3] - 1.0): koy('clKolon', x, z, 0, .8, .8)
for x in (45, 75, 105): koy('clKolon', x, 68.5, 0, .8, .8)
for x in (49, 57, 97): koy('clKiris', x, 54, 0)
for x in (49, 89, 101): koy('clKiris', x, 83, 0)
koy('clPota', 52, 60, 0, 2.8, 2, nm='pota'); koy('clPota', 60.6, 58.4, .4, 2.8, 2); koy('clKalip', 52, 65.4, 0, 4.6, 2.1, nm='kalip'); koy('clKalip', 52, 72.6, 0, 4.6, 2.1); koy('clKumanda', 56.4, 65.6, 0, 1, .7, nm='k_dokum')
for i in range(12): koy('clBant', 58.6 + i * 2, 72.2, 0, 2, 1.4)
koy('clPres', 85.6, 72.2, 0, 3.8, 2.8, nm='pres'); koy('clKumanda', 82.2, 75.4, 0, 1, .7, nm='k_pres'); [koy('clBant', 88.6 + i * 2, 72.2, 0, 2, 1.4) for i in range(4)]; koy('clTezgah', 98.8, 72.0, 0, 3.2, 1.2, nm='tezgah'); koy('clKumanda', 70, 74.4, 0, 1, .7, nm='k_bant')
for x, z in ((66, 60), (72, 60), (81, 60), (87, 60)): koy('clTorna', x, z, 0, 3.4, 1)
for x, z, y in ((94.6, 60, 0), (99, 61.4, .3), (101, 78.4, .1), (60, 79.6, 0), (91, 79.4, 1.57)): koy('clKutuk', x, z, y, 2.2, 2.2)
for x, z in ((48, 79.4), (103.4, 58), (67, 65), (78.6, 79.6), (47.4, 57.6)): koy('clVaril', x, z, r.random() * 6, 1.2, 1.2)
for i, x in enumerate(range(46, 106, 4)):       # yıkık hol duvarları, kapı boşluklarıyla
    if x not in (74, 78): koy('clYikik%d' % ((i * 7 + 1) % 3), x, 53.4, 0, 4, .5)
    if x not in (70, 74, 78) and i % 5 != 3: koy('clYikik%d' % (2 if i % 2 else 1), x, 84.0, 0, 4, .5)
for i, z in enumerate(range(56, 84, 4)):
    if z != 72: koy('clYikik%d' % ((i * 5 + 2) % 3), 43.6, z, math.pi / 2, .5, 4)
    if z not in (68, 72): koy('clYikik%d' % ((i * 3 + 1) % 3), 106.4, z, math.pi / 2, .5, 4)
for i in range(10): koy('clBant', 60.6 + i * 2, 66.6, 0, 2, 1.4)
koy('clTezgah', 98, 66, 0, 3.2, 1.2); koy('clKutuk', 82.4, 66.6, 1.57, 2.4, 2.2); koy('clTorna', 90, 66.4, 0, 3.4, 1); [koy('clSarkit', x, z, 0) for x, z in ((60, 62.6), (84, 62.6), (66, 76.8), (94, 76.8))]
# --- stok sahası, haddehane
for a in range(9):
    for b in range(2):
        if (a, b) not in ((4, 1), (6, 0)): koy(('clKutuk', 'clBoruI', 'clKutuk', 'clVaril')[(a * 3 + b) % 4], 89.5 + a * 4.8, 98.4 + b * 4.2, 0, 4 if (a * 3 + b) % 4 == 1 else 2.2, 2.2)
bina('clHadde', 36, 106.0); koy('clKutuk', 29, 108.6, 0, 2.2, 2.2); koy('clBoruI', 43.4, 109, 0, 4, 2.6)
# --- hurda sahası ve kömür
koy('clVinc', 123, 70, 0); ADLAR['vincA'] = [123, 70]; [kapat(x - .4, 67, x + .8, 73.2) for x in (116, 129.6)]; ADLAR['vinc'] = [125, 73]; koy('clKumanda', 117.8, 75.6, 0, 1, .7, nm='k_vinc')
for x, z, n, s in ((117.4, 59.6, 1, 1.1), (124, 58, 2, 1.2), (131, 60, 1, 1.0), (122.6, 64.4, 0, 1), (131.6, 67, 0, 1.1), (113.6, 66, 0, 1), (121.4, 80.4, 2, 1), (130.6, 80, 1, .9)): koy('clHurda%d' % n, x, z, r.random() * 6, 3.4 * s, 2.6 * s, s)
for x, z, n in ((16, 64, 1), (24, 62, 0), (32, 64.4, 1), (15, 73, 0), (23.4, 72, 1), (32.6, 73.6, 0), (18, 80.6, 0)): koy('clKomur%d' % n, x, z, r.random() * 6, 4, 3)
# --- demiryolu
[koy('clRay', x, RZ, 0) for x in range(-23, N + 24, 2)]; [koy('clRay', x, 88.0, 0) for x in range(109, 137, 2)]
koy('clLoko', 97, RZ, 0, 6.8, 2, nm='loko'); koy('clVagon', 90.4, RZ, 0, 5.6, 2); koy('clVagon', 84.4, RZ, 0, 5.6, 2); koy('clPotaVagon', 60, RZ, 0, 4.8, 1.8); koy('clPotaVagon', 54.6, RZ, 0, 4.8, 1.8); [koy('clVagon', x, RZ, 0, 5.6, 2) for x in (20, 26, 32)]; koy('clVagon', 116, 88.0, 0, 5.6, 2); koy('clVagon', 126, 88.0, 0, 5.6, 2)
# --- güney: idare, yemekhane, revir, atölye, depo, evler
bina('clIdare', 86, 112.6); bina('clYemek', 62, 112.6); bina('clRevir', 104, 112.6); bina('clAtolye', 122, 112.6); bina('clDepo', 119.4, 137.4); bina('yb_benzinlik', 92, 131)
for i, x in enumerate((28, 36.4, 44.8, 53.2)): bina('clIsci%d' % (i % 2), x, 133.8, nm='x'); bina('clIsci%d' % ((i + 1) % 2), x, 116.6, nm='x')
bina('clIsci0', 28, 145 - 1.0, nm='x'); bina('clIsci1', 38, 145 - 1.0, nm='x'); bina('clIsci0', 48, 145 - 1.0, nm='x')
koy('ksKale', 14.6, 131, math.pi / 2, .6, 3); koy('clTank', 104, 130, 0, 5, 5); koy('clTank', 104, 137, 0, 5, 5)
koy('clKapi', 74, 145.4, 0); [kapat(x - .5, 144.9, x + .5, 145.9) for x in (69, 79)]; koy('clKule', 65.6, 141.6, 0, 2.2, 2.2); koy('clKule', 138, 143.4, 0, 2.2, 2.2); koy('clKule', 143, 47, 0, 2.2, 2.2); koy('clKule', 3.4, 47, 0, 2.2, 2.2)
for x in range(3, N - 2, 2):
    if not 68 < x < 80: koy('clDuvar', x, 146.6, 0, 2, .4)
for z in range(3, 146, 2):
    if not (89 < z < 95 or 94 < z < 99): koy('clDuvar', 1.6, z, math.pi / 2, .4, 2)
    if not (89 < z < 95 or 52 < z < 58): koy('clDuvar', N - 1.6, z, math.pi / 2, .4, 2)
def uygun(x, z, w=.6): i, j = int((z + K) * P), int((x + K) * P); return not (yolm[alan(x - w, z - w, x + w, z + w)].any() or DOLU[alan(x - w, z - w, x + w, z + w)].any() or ray[i, j] or ray2[i, j])
# --- lambalar, direkler, ufak eşya
son = []; dir_ = []
for t, w, p in YOL:
    for x, z in sik(p, 1.0):
        for s in (-1, 1):
            for a in range(4):
                X, Z = x + (w / 2 + .5) * [s, 0, s * .7, -s * .7][a], z + (w / 2 + .5) * [0, s, .7, .7][a]
                if t == 'a' and 3 < X < N - 3 and 3 < Z < N - 4 and uygun(X, Z, .2) and all(math.dist((X, Z), q) > 13 for q in son): son.append((X, Z)); LAM.append([round(X, 2), round(Z, 2), 0.0, 4, r.choice((0, 0, 1, 2))]); DOLU[alan(X - .3, Z - .3, X + .3, Z + .3)] = True; break
nok = [(q, w) for t, w, p in YOL for q in sik(p, 1.0)]; r.shuffle(nok)
for (x, z), w in nok:
    X, Z = x + r.uniform(-4, 4), z + r.uniform(-4, 4)
    if 4 < X < N - 4 and 4 < Z < 142 and uygun(X, Z, .9) and not hol[int((Z + K) * P), int((X + K) * P)] and sum(y[0] == 'q' for y in YER) == 0 and r.random() < .16: ad, w_, d_ = r.choice((('clVaril', 1.2, 1.2), ('clKutuk', 2.2, 2.2), ('sh_lastik', 1.4, 1), ('sh_moloz1', 0, 0), ('clVaril', 1.2, 1.2), ('adKonteyner', 1.6, .9), ('clHurda0', 3, 2.4), ('sh_moloz0', 0, 0))); koy(ad, X, Z, r.random() * 6 if ad != 'adKonteyner' else 0, w_, d_)
# --- cüruf tepesi ve kenar yükseltileri
bd = edt(~DOLU) / P; kd = np.minimum(np.minimum(gx - 2.4, N - 2.4 - gx), np.minimum(gy, N - gy)); curuf = np.clip(1.25 - np.hypot((gx - 128) / 17, (gy - 24) / 19), 0, 1); tepe = np.maximum(np.clip((16 - gy) / 12, 0, 1) * .55 * (gy > 0), curuf * 1.5)
H = np.clip(np.minimum(np.minimum(du - 2.2, bd - 1.8), np.minimum(kd - .6, edt(~plz) / P - 1.2)) * .6, 0, 1) * np.clip(tepe, 0, 1.4) * (1.4 + 3.2 * curuf + 1.4 * gur); H1 = H[K * P + 2:(K + N) * P:P, K * P + 2:(K + N) * P:P]; H1 = np.floor(H1 / .5) * .5; H1[H1 < .5] = 0
for j, i in np.argwhere(H1 > 0): E[j * 2:j * 2 + 2, i * 2:i * 2 + 2] = 1
NOK = {}
def arali(x, z, a): k = (int(x // 5), int(z // 5)); return not any(math.dist((x, z), q) < a for u in (-1, 0, 1) for w in (-1, 0, 1) for q in NOK.get((k[0] + u, k[1] + w), ()))
def ekle(x, z): NOK.setdefault((int(x // 5), int(z // 5)), []).append((x, z))
for _ in range(5200):
    x, z = r.uniform(-16, N + 16), r.uniform(-20, N + 9); i, j = int((z + K) * P), int((x + K) * P); ic = 2.6 < x < N - 2.6 and 1.5 < z < N - 2.4; kn = -1.5 < x < N + 1.5 and -1 < z < N
    if (kn and not ic) or yolm[i, j] or du[i, j] < 1.6 or ray[i, j] or gx[i, j] > N and r.random() < .3: continue
    if not ic:
        if arali(x, z, 3.0): ekle(x, z); YUK.append([r.choice(('tree_8', 'tree_9', 'tree_8', 'tree_5')), round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.9, 1.35), 2), 0.0])
        continue
    if plz[i, j] or bd[i, j] < 1.6 or curuf[i, j] > .1 or not arali(x, z, 2.4 if z < 18 else 4.6) or z > 18 and r.random() < .5: continue
    ekle(x, z); h = H1[int(z), int(x)]; q = [round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.85, 1.2), 2)]
    if h > 0: YUK.append([r.choice(('tree_8', 'tree_9', 'tree_5'))] + q + [float(h)])
    else: NODES.append((['tree', r.choice(('tree_8', 'tree_5', 'tree_3'))] + q + [6]) if r.random() < .6 else (['dead', 'deadTree'] + q + [5])); kapat(x - .25, z - .25, x + .25, z + .25)
print('yer', len(YER), 'lamba', len(LAM), 'agac', len(NODES), 'yuk', len(YUK))
# --- zemin
C = np.zeros((S, S, 3)); C[:] = (.225, .240, .130); C[gur > .52] = (.255, .235, .150); ic = D_(2, 0, N - 2, N - 1); kr = ic & (gur + gr2 * .5 > .62); kr |= ic & (gy > 18) & (gur * .7 + gr2 * .5 > .44); C[kr] = (.270, .215, .150); C[curuf > .08] = (.215, .205, .200)
C[HURDA] = (.300, .225, .155); C[KOMUR] = (.165, .162, .165); C[kald] = (.40, .395, .38); C[beton] = (.415, .405, .385); C[beton & (((gx % 6) < .3) | ((gy % 6) < .3))] = (.345, .338, .325); C[beton & (gr2 > .66)] = (.330, .318, .300); C[hol & (gr2 > .72)] = (.270, .245, .225)
C[asf] = (.27, .27, .27); C[pat] = (.40, .32, .21); C[ray | ray2] = (.335, .315, .290); C[D_(60, 47, 96, 48) & False] = 0
Image.fromarray((np.clip(C, 0, 1) * 255).astype('u1')).save(KOK + '/varliklar/celik_zemin.png')
def acikla(k0, E):
    A = np.zeros((R2, R2), bool); G = E > 0; G2 = G.copy(); G2[1:] |= G[:-1]; G2[:-1] |= G[1:]; G2[:, 1:] |= G[:, :-1]; G2[:, :-1] |= G[:, 1:]; q = deque([k0]); A[k0] = 1
    while q:
        j, i = q.popleft()
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if 0 <= j + a < R2 and 0 <= i + b < R2 and not A[j + a, i + b] and not G2[j + a, i + b]: A[j + a, i + b] = 1; q.append((j + a, i + b))
    return A
A = acikla((int(138 * 2), int(74 * 2)), E); print('ulasilan', round(A.mean(), 3))
for a, (x, z) in ADLAR.items():
    if a not in ('x', 'vincA', 'baca', 'sogutma', 'clBaca0', 'clBaca1') and not A[int((z + .4) * 2):int((z + 3) * 2), int((x - 2) * 2):int((x + 2) * 2)].any(): print('ULASILMAZ', a, x, z)
W = lambda f: '%s/veri/%s' % (KOK, f)
lj = json.load(open(W('lambalar.json'))); lj['fabrika'] = LAM; json.dump(lj, open(W('lambalar.json'), 'w'), separators=(',', ':'), ensure_ascii=False)
AR = [[70.8, 128, .05, 0, 111, [.42, .35, .23]], [100, 118.6, 1.6, 1, 222, [.25, .33, .40]], [136.4, 100, .1, 1, 333, [.48, .23, .18]], [8.6, 84, 3.1, 0, 444, [.33, .38, .30]], [40, 121.4, 1.5, 0, 555, [.54, .51, .44]], [18.6, 128, .1, 1, 666, [.61, .60, .57]], [56, 46.4, 1.5, 1, 777, [.42, .35, .23]], [120, 49, 1.7, 0, 888, [.25, .33, .40]]]; TR = [[84, 122.4, 1.55, 822259], [113.4, 126, .06, 629237], [137, 72, .02, 74514], [24, 55.4, 1.4, 912720]]
sj = json.load(open(W('susler.json'))); sj['fabrika'] = {'y': [], 'a': AR, 't': TR}; json.dump(sj, open(W('susler.json'), 'w'), separators=(',', ':'))
ZT = np.zeros((N, N), 'u1'); sl = (slice(K * P + 2, (K + N) * P, P),) * 2; ZT[pat[sl]] = 3; ZT[(kald | plz)[sl]] = 2; ZT[asf[sl]] = 1; zj = json.load(open(W('zemin.json'))); zj['fabrika'] = base64.b64encode(zlib.compress(ZT.tobytes(), 9)).decode(); json.dump(zj, open(W('zemin.json'), 'w'), separators=(',', ':'))
def sgn(x, z, a, l, w):
    for q in np.arange(-l, l, .4): xx, zz = x + math.sin(a) * q, z + math.cos(a) * q; kapat(xx - w, zz - w, xx + w, zz + w)
[sgn(c[0], c[1], c[2], 1.4, .6) for c in AR]; [sgn(c[0], c[1], c[2], 4.4, .8) for c in TR]
A = acikla((int(138 * 2), int(74 * 2)), E); print('arabalarla', round(A.mean(), 3)); IC0 = json.load(open(BD + '/fabrika_ic_eski.json')) + json.load(open(BD + '/korkuteli_ic_eski.json')); SAB = {t: [b for b in IC0 if b['type'] == t] for t in ('ev', 'market', 'depo', 'ofis')}
def bosE(x, z, w=.4): return not (E > 0)[int((z - w) * 2):int((z + w) * 2) + 1, int((x - w) * 2):int((x + w) * 2) + 1].any()
AD2 = {'clIdare': ('İdare Binası', 'ofis', 0), 'clKazanD': ('Kazan Dairesi', 'depo', 0), 'clHadde': ('Haddehane', 'depo', 0), 'clYemek': ('Yemekhane', 'market', 0), 'clRevir': ('Revir', 'ofis', 0), 'clAtolye': ('Atölye', 'depo', -2), 'clDepo': ('Depo 2', 'depo', 0)}; YIC = []
for ad, x, z, yon in BIN:
    if ad.startswith('yb_') or ad == 'clFirin': continue
    nm, ty, k = AD2.get(ad, (None, 'ev', -1.7 if len(YIC) % 2 else 1.7))
    for on in [1.0 + q * .2 for q in range(12)]:
        ex, ez = x + k, z + on
        if A[int(ez * 2), int(ex * 2)] and bosE(ex, ez): b = json.loads(json.dumps(r.choice(SAB[ty] if ty != 'ev' else [q for q in SAB['ev'] if not q['nm']]))); b.update(nm=nm, st=0, dx=round(ex, 2), dz=round(ez - .85, 2), ex=round(ex, 2), ez=round(ez, 2)); YIC.append(b); DOLU[alan(ex - 1.3, ez - 1.3, ex + 1.3, ez + 1.3)] = True; break
    else: print('KAPI YOK', ad, x, z)
for n, b in enumerate(YIC): b['bi'] = n
json.dump(YIC, open(W('fabrika_ic.json'), 'w'), separators=(',', ':'), ensure_ascii=False); print('ic', len(YIC), [b['nm'] for b in YIC if b['nm']])
IXY = [(ADLAR[k][0], ADLAR[k][1] + .8) for k in ADLAR if k.startswith('k_')] + [(86, 115), (107, 41.6), (74, 138), (100.6, 66.6), (39, 110), (102, 115)]
ACIKTA = lambda x, z: all(math.dist((x, z), q) > 3 for q in IXY)
def yakin(x, z, w=.6, R=8):
    for q in range(0, int((R / .3) ** 2)):
        a, u = q * 2.4, .3 * math.sqrt(q); X, Z = x + math.cos(a) * u, z + math.sin(a) * u
        if 3 < X < N - 3 and 2 < Z < N - 3 and A[int(Z * 2), int(X * 2)] and bosE(X, Z, w) and not DOLU[alan(X - w, Z - w, X + w, Z + w)].any(): return round(X, 2), round(Z, 2)
    print('YER YOK', x, z); return x, z
KISI = {'u0': (107.4, 41.4, 0), 'u1': (87.6, 115.2, 0)}
for ek in ('', 'yeni/'):
    npc = json.load(open(os.path.join(BD, '..', 'veri', ek + 'fabrika_npc.json')))
    for n in npc: x, z = yakin(*KISI[n['id']][:2], .35, 4); n.update(x=x, z=z, yaw=KISI[n['id']][2])
    for q in next(n for n in npc if n['id'] == 'u1')['gor']:
        if q['n'] == 'Gece saldırısı': q.update(t='bayrak', b='clk_gece', a='Silahlar hazır, adamlarım yerinde. Gece sürü üretim holüne girecek. Makinelerin başında sen dur.', r='Holü tut!')
    open(W(ek + 'fabrika_npc.json'), 'w').write(json.dumps(npc, ensure_ascii=False))
json.dump([{'id': 'pusu0', 'bayrak': 'c0_temiz', 'ad': 'Haydut Pususu', 'lv': 3, 'yer': [[*yakin(x, z, .4, 5), s] for x, z, s in ((117, 140, 0), (122.4, 139.6, 0), (113.6, 133, 1), (125.4, 141, 1))]}], open(W('fabrika_kamplar.json'), 'w'), ensure_ascii=False)
YG = json.load(open(BD + '/fabrika_yagma_eski.json')); yerler = []
for q, (x, z) in zip([q for q in YG['yerler'] if q.get('cont')], ((110, 139.6), (124.8, 138.6))): q = dict(q); q['x'], q['z'] = yakin(x, z, .6, 7); yerler.append(q); koy('adKasa', q['x'], q['z'], 0, .9, .8)
def kay(kind): return next(dict(q) for q in YG['yerler'] if q['kind'] == kind and not q.get('cont'))
for c in AR: q = kay('car'); q.update(x=round(c[0] - math.sin(c[2]) * 1.7, 2), z=round(c[1] - math.cos(c[2]) * 1.7, 2)); yerler.append(q)
for c in TR: q = kay('truck'); q.update(x=round(c[0] - math.sin(c[2]) * 4.5, 2), z=round(c[1] - math.cos(c[2]) * 4.5, 2), ek={'yakit': 1}); yerler.append(q)
for kind, n, m in (('crate', 26, 'adKasa'), ('dumpster', 9, 'adKonteyner')):
    for t in range(6000):
        if sum(q['kind'] == kind and not q.get('cont') for q in yerler) >= n: break
        x, z = r.uniform(5, N - 5), r.uniform(24, N - 6); i, j = int((z + K) * P), int((x + K) * P)
        if ACIKTA(x, z) and A[int(z * 2), int(x * 2)] and bosE(x, z, .7) and uygun(x, z, .7) and du[i, j] < 9 and all(math.dist((x, z), (p['x'], p['z'])) > 7 for p in yerler): e = kay(kind); e.update(x=round(x, 2), z=round(z, 2)); yerler.append(e); koy(m, x, z, r.choice((0, 0, .3, -.4)), .9 if kind == 'crate' else 1.6, .8)
YG['yerler'] = yerler; json.dump(YG, open(W('fabrika_yagma.json'), 'w'), separators=(',', ':'), ensure_ascii=False)
ESK = json.load(open(BD + '/korkuteli_eski.json')); PIC = []
for p in ESK['pickups'][::3]:
    for t in range(60):
        x, z = r.uniform(3, N - 3), r.uniform(18, N - 4); i, j = int((z + K) * P), int((x + K) * P)
        if ACIKTA(x, z) and A[int(z * 2), int(x * 2)] and bosE(x, z, .3) and not yolm[i, j] and not DOLU[i, j] and not hol[i, j]: PIC.append([p[0], p[1], round(x, 2), round(z, 2), p[4], p[5]]); break
for t, m, n in (('rock', 'rock_0', 60), ('scrap', 'scrap', 60)):
    ck = ESK['ornek'][t]
    for _ in range(n):
        for tt in range(80):
            x, z = r.uniform(4, N - 4), r.uniform(20, N - 5); i, j = int((z + K) * P), int((x + K) * P)
            if ACIKTA(x, z) and A[int(z * 2), int(x * 2)] and bosE(x, z, .8) and not plz[i, j] and du[i, j] > 1.2 and not DOLU[i, j]: NODES.append([t, m, round(x, 2), round(z, 2), round(r.random() * 6, 2), ck[5], ck[6]]); kapat(x - .3, z - .3, x + .3, z + .3); break
print('toplanan', len(PIC), 'sandik', len(yerler), 'dugum', len(NODES))
CAL, OT = [], bytearray()
for t in range(3600):
    x, z = r.uniform(3, N - 3), r.uniform(2, N - 3); i, j = int((z + K) * P), int((x + K) * P)
    if yolm[i, j] or kald[i, j] or DOLU[i, j] or plz[i, j] or H1[int(z), int(x)] > 0 or curuf[i, j] > .05: continue
    if t < 420 and bosE(x, z, .3) and A[int(z * 2), int(x * 2)]: CAL.append([round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.7, 1.15), 2), round(r.uniform(.8, .98), 2), r.randrange(3)])
    elif t >= 420 and (not kr[i, j] or r.random() < .25): OT += int(x * 100).to_bytes(2, 'little') + int(z * 100).to_bytes(2, 'little') + bytes([r.randrange(70, 170), r.randrange(100, 160), r.randrange(3), 0])
json.dump(CAL, open(W('cali/fabrika.json'), 'w'), separators=(',', ':')); open(W('ot/fabrika.bin'), 'wb').write(OT)
d = dict(seed=30901938, key=2, N=N, R2=R2, pc=dict(x=74, z=139), start=dict(x=74, z=138), crate=None, sun=[0.4148699, -0.8297398, -0.3733829], nodes=NODES, pickups=PIC, deco=[], signs=[], fires=[], boats=[], pond={}, varil=[], dalga=[], yer=YER, yuk=YUK, adlar=ADLAR, curuf=[108, 0, 148, 47])
json.dump(d, open(W('fabrika.json'), 'w'), separators=(',', ':'), ensure_ascii=False, default=float); E.tofile(W('fabrika_engel.bin')); np.zeros((R2, R2), 'u1').tofile(W('fabrika_deniz.bin')); (H1 * 2).astype('u1').tofile(W('fabrika_yukselti.bin'))
json.dump({'adlar': ADLAR, 'yb': YB}, open('/tmp/kork/plan_f.json', 'w'), ensure_ascii=False)
