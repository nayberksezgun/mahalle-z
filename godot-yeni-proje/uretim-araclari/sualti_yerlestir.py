#!/usr/bin/env python3
"""Su altı bölgesinin planı -> veri/sualti.json + veri/sualti_yer.png (R: kaya yüksekliği x20, G: çayır, B: çamur/patika). Kullanım: python3 sualti_yerlestir.py"""
import json, math, os
import numpy as np
from PIL import Image
from voxel_modeller import hs
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'veri'); W, D = 48, 114
# kablo: tekneden kapağa; yanında yolun yarı eni
YOL = [(25, 107, 7.5), (21, 99, 6.5), (15.5, 91, 7.0), (18, 83, 5.6), (27, 77, 6.0), (32.5, 70, 8.0), (30, 62, 7.2), (22, 57, 4.6), (15, 50, 7.6), (16.5, 42, 7.6), (25, 36, 4.8), (32, 30, 5.6), (31, 21.5, 5.0), (25, 15, 6.4), (24, 8.6, 6.0)]
CEP = [(33, 102, 4.6), (8.5, 84, 3.6), (38.5, 77, 3.8), (22, 68, 3.6), (30, 48, 4.4), (9, 34, 4.0), (39, 24, 3.4)]      # yan cepler: ganimet, sır


def egri(P, n=16):
    o = []
    for i in range(len(P) - 1):
        a, b, c, d = [np.array(P[max(0, min(len(P) - 1, i + q))], float) for q in (-1, 0, 1, 2)]
        for t in np.arange(0, 1, 1 / n): o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - 3 * c + d - a) * t ** 3))
    return np.array(o + [P[-1]])


E = egri(YOL); R = 2; H, G, B = (np.zeros((D * R, W * R)) for _ in range(3)); U = np.full((D * R, W * R), 99.)
Y, X = np.mgrid[0:D * R, 0:W * R]; X = X / R + .25; Y = Y / R + .25
kb = np.full_like(U, 99.)
for x, z, w in E: d = np.hypot(X - x, Y - z); U = np.minimum(U, d - w); kb = np.minimum(kb, d)
for i, (x, z, w) in enumerate(CEP):
    U = np.minimum(U, np.hypot(X - x, Y - z) - w); j = np.argmin(np.hypot(E[:, 0] - x, E[:, 1] - z)); a, b = E[j][:2]
    for t in np.linspace(0, 1, 12): U = np.minimum(U, np.hypot(X - (x + (a - x) * t), Y - (z + (b - z) * t)) - 2.2)
bl = lambda s, k: np.array([[hs(int(i // k), int(j // k), 3, s) for i in range(W * R)] for j in range(D * R)])
nz = bl(1, 2) * .5 + bl(2, 4) * .6 + bl(3, 8) * .6                                 # kaya basamakları
U2 = U + (nz - .85) * 1.5
for j in range(D * R):
    for i in range(W * R):
        u = U2[j, i]
        if u <= 0: continue
        h = .7 + min(3.4, u * .75) + (nz[j, i] - .85) * 1.3
        ust = U[max(0, j - 8):j, i]                                              # kuzeyi açık yol: kamera önünü kapatmasın diye alçak
        if len(ust) and ust.min() < 0: h *= .42
        H[j, i] = max(.4, round(h * 5) / 5)
sif = np.hypot(X - 24, Y - 5) < 5.2; H[(Y < 4.4) & (np.abs(X - 24) < 3.7)] = 0; H[(Y < 4.0) & (np.abs(X - 24) < 9)] = 4.6
G = ((bl(5, 3) * .5 + bl(6, 7) * .6) > .52) & (Y > 74) & (H == 0) & (kb > 1.6) | ((bl(7, 3) * .5 + bl(8, 6) * .6) > .78) & (H == 0) & (kb > 2.0) & (Y > 52)
B = np.clip(1.3 - kb / 1.7, 0, 1) * .8 + np.clip((64 - Y) / 60, 0, 1) * .4 * bl(9, 5)
N = []; ekle = lambda ad, x, z, a=0., s=1., y=0.: N.append([ad, round(float(x), 2), round(float(z), 2), round(float(a), 2), round(float(s), 2), round(float(y), 2)])
ISIK = []; isik = lambda x, y, z, r, c, g=1.: ISIK.append([x, y, z, r] + [round(q * g, 2) for q in c])
SARI, YES, KIR, MAV = (1.5, 1.05, .5), (.5, 1.25, .8), (1.5, .32, .16), (.35, .75, .95)
# 0 başlangıç: batan tekne   1 dalgıç çanı
ekle('tkTekne', 29.6, 103.4, 2.2, 1, .1); ekle('suCapa', 20.6, 106.6, .5)
ekle('suCan', 11.6, 90.4, .5); isik(11.6, 1.3, 90.9, 8.5, SARI, 1.25); ekle('suVaril', 8.6, 87.0, .3)
# 2 kablo: amfora tarlası, hayalet ağ   3 kayıp dalgıç: ikiye kırılmış şilep
for x, z, a, q in ((24.6, 80.6, .3, 0), (30.8, 80.0, 1.4, 1), (39.0, 77.6, .8, 0), (38.0, 75.2, 2.5, 1)): ekle('suAmfora%d' % q, x, z, a)
ekle('suBurun', 24.6, 67.6, 2.45, 1, -.1); ekle('suKic', 36.0, 65.4, .55, 1, -.1); isik(31.6, .8, 65.6, 5.5, SARI, .85); ekle('dgFener', 31.4, 65.4, 0, 1.2, .2)
ekle('suAg', 23.6, 59.8, -.35); ekle('suVaril', 28.2, 59.0, 1.2)
# 4 B-7 kafesleri
for i, (x, z, a, ac) in enumerate(((9.9, 52.6, .25, 0), (13.6, 54.6, .1, 1), (20.4, 49.0, -.3, 0), (10.0, 45.0, .15, 1), (20.6, 43.4, -.15, 0), (12.2, 38.6, .3, 0), (17.6, 37.4, -.1, 1))):
    ekle('suKafesA' if ac else 'suKafes', x, z, a); isik(x, 2.2, z + 1.0, 3.6, KIR if ac else YES, .55)
for x, z in ((8.6, 48.8), (16.9, 46.4), (22.2, 52.8), (15.0, 41.4), (26.6, 33.4), (35.2, 33.0), (34.0, 24.2), (27.4, 19.6), (19.8, 12.8), (29.2, 11.6)): ekle('suLamba', x, z); isik(x, 2.2, z, 6.5, YES, .95)
ekle('suVaril', 29.6, 47.2, .2); ekle('suVaril', 21.8, 39.6, 1.9); ekle('suVaril', 31.4, 50.0, 2.2); isik(30, 1.6, 48.6, 5, MAV, .8)
# 5 kapak
ekle('suKapak', 24, 4.4); isik(20.9, 2.8, 5.6, 6, KIR, 1.0); isik(27.1, 2.8, 5.6, 6, KIR, 1.0); isik(24, 2.0, 7.0, 6.5, (.9, 1.1, .95), .8); ekle('suVaril', 18.6, 8.4, 1.0)
# hava bacaları
BACA = [(20, 95.4), (22.6, 84.2), (34.6, 73.6), (26.0, 62.4), (18.4, 55.2), (12.0, 42.0), (22.6, 38.6), (35.4, 28.4), (28.2, 17.6)]
for x, z in BACA: ekle('suBaca', x, z, x * 3.1); isik(x, .8, z, 3.2, MAV, .8)
rng = np.random.default_rng(5); dolu = [(n[1], n[2], 5.2 if n[0] in ('suBurun', 'suKic') else (3.4 if n[0] in ('tkTekne', 'suKapak') else 2.0)) for n in N] + [(24, 7, 3)]
def bos(x, z, r=0.): return 0 < x < W and 0 < z < D and all(math.hypot(x - a, z - b) > c + r for a, b, c in dolu)
yer = lambda x, z: (int(z * R), int(x * R))
for _ in range(5200):
    x, z = rng.uniform(1, W - 1), rng.uniform(2, D - 1); j, i = yer(x, z); q = rng.random(); a = rng.uniform(0, 6.28)
    if not bos(x, z): continue
    if H[j, i] == 0:
        if G[j, i] and kb[j, i] > 1.2 and q < .55: ekle('suCayir%d' % rng.integers(3), x, z, a, rng.uniform(.8, 1.25))
        elif kb[j, i] > 2.2 and q > .955: ekle(['suMidye', 'suSunger0', 'suSunger1', 'saKaya0', 'saKaya1', 'saYosun0', 'saYosun1'][rng.integers(7)], x, z, a, rng.uniform(.8, 1.2)); dolu.append((x, z, .9))
    elif U2[j, i] < 5 and q < .20:
        ad = ['suYelpaze0', 'suYelpaze1', 'saYosun0', 'saYosun1', 'suSunger0', 'suSunger1', 'suYelpaze0', 'saYosun0'][rng.integers(8)]; ekle(ad, x, z, a if 'Yel' not in ad else rng.uniform(-.7, .7), rng.uniform(.9, 1.5), H[j, i] - .05)
BAL = [[x, z, int(q), int(n)] for x, z, q, n in ((18, 100, 0, 16), (33, 100, 1, 9), (13, 85, 1, 8), (29, 74, 0, 20), (24, 64, 1, 9), (31, 46, 0, 12), (29, 26, 0, 14))]
ANA = [[28, 88], [10, 57], [26, 54], [33, 38], [38, 33], [20, 25], [36, 18]]
ZOM = [[17, 86.5, .4], [28.5, 71.5, -.6], [33.6, 60.6, .9], [27.6, 65, 2], [13.2, 57.6, 1.4], [16.4, 51.6, .3], [12.8, 47.2, 2.2], [18.2, 40.4, -.8], [14.6, 35.6, .5], [28.6, 34.2, 1.1], [31.4, 25.6, .2], [26.4, 13.6, 0], [21.6, 11.2, .7]]
kabl = [[round(float(a), 2), round(float(b), 2)] for a, b, _ in E]
json.dump({'W': W, 'D': D, 'kablo': kabl, 'nesne': N, 'isik': ISIK, 'baca': BACA, 'balik': BAL, 'ana': ANA, 'zombi': ZOM, 'bas': [22.5, 104.5]}, open(K + '/sualti.json', 'w'), separators=(',', ':'))
Image.fromarray(np.dstack([(H * 40).clip(0, 255), G * 255, (B.clip(0, 1) * 255)]).astype('u1')).save(K + '/sualti_yer.png'); print(len(N), 'nesne', len(ISIK), 'ışık')
