#!/usr/bin/env python3
"""Sessiz Vadi (çamlı dağ vadisi) -> veri/sessiz_vadi*.json/.bin + varliklar/vadi_zemin.png. Güney yakası (kamplar, enkaz, gölet) yerinde kalır, kuzeyi yeni. Kullanım: python3 vadi_harita.py [proje kökü]"""
import json, math, random, sys, base64, zlib, os
import numpy as np
from PIL import Image, ImageDraw
from collections import deque
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter as bul
KOK = sys.argv[1] if len(sys.argv) > 1 else '..'; BD = os.path.dirname(os.path.abspath(__file__))
N = 136; R2 = N * 2; K = 24; P = 4; S = (N + 2 * K) * P; r = random.Random(1954); KD = 20
YER, NODES, YUK, ADLAR, LAM, BIN, ON = [], [], [], {}, [], [], []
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
def gur_(t, s): g = bul(np.random.default_rng(t).random((S, S)), s); return (g - g.min()) / np.ptp(g)
gur, gr2, gr3 = gur_(54, 10), gur_(6, 3), gur_(77, 26)
D_ = lambda x0, z0, x1, z1: (gx > x0) & (gx < x1) & (gy > z0) & (gy < z1)
# --- nehir: şelaleden köprüye, köprüden batıya
HAM = egri([(120, 13), (120.4, 22), (117.4, 32), (113.6, 42), (114.6, 52), (118, 61), (115.6, 72), (107, 81), (95, 86.6), (82, 91.2), (70, 95), (58, 95.6), (48, 93.6), (39.06, 92.583), (30, 92.6), (20, 95), (10, 96.6), (0, 95.4), (-14, 94), (-30, 95)], 10)
GEN = lambda x, z: 4.34 + .55 * math.sin(x * .13 + z * .11) * min(1, abs(x - 39.06) / 8)
NS = []
q = sik(HAM, 1.0)
for i, (x, z) in enumerate(q):
    a, b = q[max(0, i - 2)], q[min(len(q) - 1, i + 2)]; l = math.dist(a, b); NS.append([round(x, 3), round(z, 3), round((b[0] - a[0]) / l, 3), round((b[1] - a[1]) / l, 3), round(GEN(x, z), 3)])
def suciz(ek):
    def f(d):
        for x, z, a, b, w in NS: w += ek; d.ellipse([*T([(x - w, z - w)])[0], *T([(x + w, z + w)])[0]], fill=1)
    return f
su = ras(suciz(0)); dsu = edt(~su) / P; kiyi = (dsu < 1.6 + 2.6 * gur) & ~su
# güney yakası: nehrin altı
gun = np.zeros((S, S), bool); alt = np.zeros(S)
for i in range(S): c = np.nonzero(su[:, i])[0]; alt[i] = c.max() if len(c) else 0
gun = np.arange(S)[:, None] > alt[None, :]; dogu = (gx > 112) & (gy < 90); dogu &= gx > np.interp(gy, [q[1] for q in NS if q[0] > 100][:80], [q[0] for q in NS if q[0] > 100][:80])
# --- yollar
YOL = [('a', 5.0, egri([(-30, 74), (-8, 74), (4, 73.4), (20, 70.4), (38, 71), (56, 73.6), (72, 71.4), (86, 66), (97, 61)])), ('a', 4.4, egri([(38.8, 88), (38.5, 80), (38, 71)])),
    ('t', 3.4, egri([(8, 52.6), (22, 47.6), (40, 45.6), (58, 47), (78, 44), (92, 44.6)])), ('t', 3.0, egri([(20, 70), (13.6, 62.6), (17, 55), (23, 47.6)])), ('t', 3.0, egri([(63, 62), (66.4, 54), (62, 47)])), ('t', 3.0, egri([(82.6, 67.4), (80, 57), (78, 44)])),
    ('t', 3.0, egri([(22, 47.6), (13, 39), (19, 29.4), (36, 26.6), (54, 28.6), (72, 26.6), (86, 33), (92, 44.6)])), ('t', 2.8, egri([(76, 71), (79.6, 77), (77, 83)])), ('t', 2.6, [(48.4, 47), (48, 28)]),
    ('p', 2.0, egri([(97, 61), (103, 57), (106.4, 50), (106, 41), (109, 31), (112.4, 24), (113.8, 20)])), ('p', 1.8, egri([(36, 82), (24, 86), (10, 88), (-20, 87)])), ('p', 1.8, egri([(77, 83), (86, 80), (98, 72), (108, 64)])),
    ('p', 2.4, egri([(38.7, 98), (39.4, 104), (52, 106), (58, 115), (64, 124), (71, 131), (74, 140), (76, 160)])), ('p', 2.0, egri([(58, 113), (72, 109), (84, 111), (98, 109), (109, 112)])), ('p', 1.8, egri([(84, 111), (90, 119), (100, 124)])), ('p', 1.8, egri([(39.4, 104), (31, 107), (28, 116)])), ('p', 1.6, egri([(38.7, 102), (24, 101), (7, 102)]))]
MEY = D_(45, 57, 64, 69); PAZ = D_(45, 78, 58, 86); OTO = D_(58.8, 80.4, 75, 88); plz = MEY | PAZ | OTO
asf = ras(cizgi([(p, w) for t, w, p in YOL if t == 'a'])) & ~MEY; tas = ras(cizgi([(p, w) for t, w, p in YOL if t == 't'])) & ~plz & ~asf; pat = ras(cizgi([(p, w) for t, w, p in YOL if t == 'p'])) & ~(asf | tas | plz)
yolm = (asf | tas | pat) & ~su; du = edt(~yolm) / P
E = np.zeros((R2, R2), np.uint8); DOLU = su.copy()
def alan(x0, y0, x1, y1): return slice(max(0, int((y0 + K) * P)), int((y1 + K) * P)), slice(max(0, int((x0 + K) * P)), int((x1 + K) * P))
def kapat(x0, z0, x1, z1): E[max(0, round(z0 * 2)):max(0, round(z1 * 2)), max(0, round(x0 * 2)):max(0, round(x1 * 2))] = 1
OL = {'vdHastane': (13.4, 6), 'vdBelediye': (9, 5.6), 'vdItfaiye': (10.6, 5.4), 'vdOtogar': (10.2, 4.4), 'vdFirin': (4.8, 4), 'vdKahve': (5.6, 4), 'vdElektrik': (5.2, 4), 'vdManav': (4.8, 4), 'vdTerzi': (4.8, 4), 'vdKirtasiye': (5.2, 4), 'vdBakkal': (4.8, 4), 'vdKasap': (4.8, 4), 'vdBerber': (4.8, 4), 'vdCay': (4.8, 4),
    'vdEv0': (5.4, 4.2), 'vdEv1': (5.0, 4.4), 'vdEv2': (6.0, 4.0), 'vdEv3': (4.6, 3.8), 'vdEvY': (6, 4), 'vdApart0': (6, 4.5), 'vdApart1': (6.8, 4.5), 'sh_cami': (8.2, 6.5)}
def dik(ad, x, z, yon): w, d = OL[ad]; return [(x - w / 2, z - d, x + w / 2, z), (x - d, z - w / 2, x, z + w / 2), 0, (x, z - w / 2, x + d, z + w / 2)][yon]
def bina(ad, x, z, yon=0, nm=None, zorla=True, pay=.4):
    x0, z0, x1, z1 = dik(ad, x, z, yon); a = alan(x0 - pay, z0 - pay, x1 + pay, z1 + pay)
    if not zorla and (yolm[a].any() or DOLU[a].any() or plz[a].any() or x0 < 5 or x1 > N - 5 or z0 < 15): return False
    if DOLU[alan(x0 + .3, z0 + .3, x1 - .3, z1 - .3)].any() or yolm[alan(x0, z0, x1, z1)].any(): print('CAKISMA', ad, x, z)
    DOLU[alan(x0, z0, x1, z1)] = True; kapat(x0 + .1, z0 + .1, x1 - .1, z1 - .1); BIN.append([ad, x, z, yon]); ON.append((x, z, yon)); YER.append([ad, round(x, 2), round(z, 2), round(yon * math.pi / 2, 4), 1.0]); ad in ('vdHastane', 'vdBelediye', 'vdItfaiye', 'vdOtogar') and kapat(x - 2, z, x + 2, z + .5); ADLAR[nm or ad] = [round(x, 2), round(z, 2)]; return True
def koy(ad, x, z, yaw=0.0, w=0, d=0, s=1.0, nm=None, renk=None):
    YER.append([ad, round(x, 2), round(z, 2), round(yaw, 3), s] + ([renk] if renk else [])); nm and ADLAR.__setitem__(nm, [round(x, 2), round(z, 2)])
    if w: w, d = max(w, .56), max(d, .56); kapat(x - w / 2, z - d / 2, x + w / 2, z + d / 2); DOLU[alan(x - w / 2, z - d / 2, x + w / 2, z + d / 2)] = True
# --- viyadük ve şelale
for x in (134.6, 124.6, 114.6): koy('vdViya', x, 50, math.pi / 2)
koy('vdViyaK', 104.6, 50, -math.pi / 2, nm='viyaduk'); koy('vdVagon', 109.4, 50, math.pi / 2, nm='vagon')
for x in (129.6, 119.6, 109.6): kapat(x - 1.7, 47.6, x + 1.7, 52.4); DOLU[alan(x - 1.7, 47.6, x + 1.7, 52.4)] = True
kapat(98, 48.6, 103.2, 51.8); DOLU[alan(98, 48.4, 103.4, 52)] = True; koy('vdSelale', 120, 12.4, 0, nm='selale'); DOLU[alan(111, 9.5, 129, 14)] = True; DOLU[alan(116, -24, 124, 14)] = True
# --- resmî binalar, meydan
bina('vdBelediye', 54, 56.2); bina('vdHastane', 33, 42.6); bina('sh_cami', 73.4, 65.2); bina('vdItfaiye', 91.4, 57.4); bina('vdOtogar', 67, 80.6)
koy('sh_saat', 49.4, 62.6, 0, 3, 3, nm='saat'); koy('sh_havuz', 57.6, 63.4, 0, 3.7, 3.7, nm='havuz'); [koy('adBank', x, z, y, *((1.3, .5) if not y else (.5, 1.3))) for x, z, y in ((57.6, 60.4, 0), (54.6, 63.4, 1.57), (60.8, 63.4, 1.57), (49.4, 66.2, 0))]
for i, (x, z) in enumerate([(47.4, 80.2), (51.4, 80), (55.6, 80.4), (47.6, 84.4), (51.8, 84.2), (55.6, 84.4)]): koy('sh_tezgah%d' % (i % 2), x, z, [.05, -.08, 0, .1, -.04, .06][i], 2.6, 1.6, renk=['#c0564a', '#5f86a0', '#7f9a52', '#c9a24a', '#8a6a9a'][i % 5])
koy('sh_otobus', 63.0, 84.4, 1.62, 6.6, 2.4, nm='otobus'); koy('sh_otobus', 70.8, 86.4, 1.45, 6.6, 2.4, renk='#b9c8d4'); koy('sh_nobet', 34.6, 80.6, 0, 1.6, 1.6); koy('sh_cadir', 31.2, 84.4, 0, 3, 3); koy('sh_cadir', 43.0, 87.6, 0, 2.8, 2.6, renk='#e6e0cc')
for x, z, y in ((35.7, 86, .1), (42.4, 85.4, -.12), (41.0, 78.4, .25)): koy('sh_bariyer', x, z, y, 1.8, .6)
koy('sh_itfArac', 87.8, 60.2, 1.35, 5.6, 2.2)
# --- çarşı: Ana Cadde boyunca dükkânlar
def cadde(x): return min(YOL[0][2], key=lambda q: abs(q[0] - x))[1]
for ad, x in (('vdElektrik', 8.4), ('vdKasap', 25.4), ('vdFirin', 30.8), ('vdKahve', 36.6), ('vdBakkal', 42.2)): bina(ad, x, min(cadde(x - 2.6), cadde(x + 2.6)) - 3.5)
bina('vdBerber', 64.6, 66.4) if False else None
[bina(ad, x, z, 0) for ad, x, z in (('vdCay', 66.2, 68.0), ('vdTerzi', 44.8, 41.8), ('vdManav', 50.4 + 3.4, 42.6), ('vdKirtasiye', 59.4, 43.2), ('vdBerber', 65, 42.8))]
# --- evler: sokakların iki yanında
nok = [(q, w) for t, w, p in YOL[:9] for q in sik(p, 1.0) if 4 < q[0] < 100 and q[1] < 78]; r.shuffle(nok); ev = 0
for tur in range(3):
    for (x, z), w in nok:
        if ev >= 34: break
        for yon in (0, 1, 3):
            ad = r.choice(('vdEv0', 'vdEv1', 'vdEv2', 'vdEv3', 'vdEv0', 'vdEv1', 'vdEv2', 'vdEv3', 'vdEvY', 'vdApart0', 'vdApart1')); g = w / 2 + .9 + r.random() * .6; X, Z = [(x, z - g), (x - g, z), 0, (x + g, z)][yon]
            if bina(ad, X, Z, yon, 'x', False, (.7, .5, .3)[tur]): ev += 1; break
print('ev', ev)
# --- güney yakasının kampları
OL.update(vdBaraka0=(4, 2.8), vdBaraka1=(3.6, 2.6), vdBaraka2=(4.4, 3.0))
for n, x, z in ((2, 25.6, 111.6), (0, 52.2, 112.6), (1, 70.8, 114.2), (2, 77.2, 115.0), (0, 118.0, 111.4), (1, 94.4, 121.4), (2, 103.6, 122.4), (0, 108.4, 128.0)): bina('vdBaraka%d' % n, x, z, 0, 'x')
for n, x, z, y in ((0, 22.4, 118.6, .15), (1, 53.0, 123.6, -.1), (2, 57.8, 125.2, .08), (0, 70.6, 125.0, -.12), (1, 108.8, 118.4, .2), (2, 94.6, 127.6, .1)): koy('vdCadir%d' % n, x, z, y, 3.0, 3.2)
koy('vdKule', 35.4, 113.6, 0, 2.2, 2.2, nm='kule'); koy('vdHurda', 87.4, 113.0, 0, 3.6, 1.2, nm='hurda'); koy('vdSiper', 107.8, 112.8, .5, 2.6, 1.0); koy('vdSiper', 114.4, 106.6, -.25, 3.4, .7); koy('vdYon', 54.0, 104.6, 0, .3, .3, nm='tabela')
for a, b in ((31.79, 111.44), (81.14, 110.85), (111.52, 111.49), (60, 115), (101, 127.3)): koy('fire', a, b, a, .8, .8)
for q in json.load(open(BD + '/vadi_eski.json'))['yagma']['yerler']:
    if q['z'] > 97 and q['kind'] == 'crate': koy('adKasa', q['x'], q['z'], (q['x'] * 7) % 1 - .5, .9, .8)
koy('adMasa', 57.0, 116.9, .1, 1.9, 1.0)
for a, b in ((31.79, 111.44), (81.14, 110.85), (111.52, 111.49), (101, 127.3)):
    for q in (.4, 2.0, 3.7, 5.2): koy('vdKutuk', a + math.cos(q) * 1.75, b + math.sin(q) * 1.6, math.pi / 2 - q, .9, .6)
for x, z, y in ((57.6, 113.0, .5), (62.4, 113.4, -.5)): koy('vdKutuk', x, z, y, .9, .6)
for x in range(94, 110, 2):
    if x not in (100, 102): koy('vdKazik%d' % (x // 2 % 2), x, 117.6, 0, 2, .3)
for z in range(123, 132, 2): koy('vdKazik%d' % (z // 2 % 2), 91.4, z, math.pi / 2, .3, 2); koy('vdKazik%d' % (z // 2 % 2), 111.6, z, math.pi / 2, .3, 2)
def uygun(x, z, w=.6): return not (yolm[alan(x - w, z - w, x + w, z + w)].any() or DOLU[alan(x - w, z - w, x + w, z + w)].any())
for x, z, yon in ON:      # kapı önleri açık kalsın
    ux, uz = [(0, 1), (1, 0), 0, (-1, 0)][yon]; cx, cz = x + ux * 1.4, z + uz * 1.4; DOLU[alan(cx - 1.4, cz - 1.4, cx + 1.4, cz + 1.4)] = True
DOLU[alan(85.6, 57.4, 97.2, 61)] = True; DOLU[alan(36, 97, 42.4, 103)] = True; DOLU[alan(36, 80, 41.6, 89)] = True
# --- yamaçlar: iki yanda basamak basamak; kasabada alçak setler
bd = edt(~DOLU) / P; X_, Z_ = gx, gy
wx, wy = gx + (gur_(91, 14) - .5) * 11, gy + (gur_(92, 14) - .5) * 9      # yamaç eteği düz çizgi olmasın
kuz = np.clip((23 - wy) * 1.15, 0, 19) + np.clip((8.5 - wx) * 1.3, 0, 12) * (gy < 90)      # kuzey ve batı yamacı
ds_ = (dsu - 1.6) * 1.2; dog = np.where((gx > 108) & (gx > np.interp(gy, [q[1] for q in NS if q[0] > 100][:90], [q[0] for q in NS if q[0] > 100][:90])), np.clip(np.minimum(ds_, np.maximum(np.clip((84 - gy) * .8, 0, 17), np.clip((gx - 121) * 1.2, 0, 17))), 0, 17), 0)
gny = np.where(gun | (gy > 97), np.clip((10 - wx) * 1.2, 0, 13) + np.clip((wx - 121) * 1.2, 0, 15) + np.clip((wy - 128.5) * .8, 0, 6), 0)
set_ = np.where(~gun & (gx < 100), np.clip(1.7 - np.abs(gy - (36 + 2 * np.sin(gx * .1))) / 2.2, 0, 1.4) + np.clip(1.7 - np.abs(gy - (56 + 2 * np.sin(gx * .08 + 1))) / 2.2, 0, 1.4), 0)
kb = np.where((~gun) & (gx > 90) & (gx < 112) & (gy < 44), np.clip((gx - 92) * .3, 0, 2) * np.clip((44 - gy) * .15, 0, 1), 0)
H = np.maximum.reduce([kuz, dog, gny, set_, kb]) + (gur - .5) * 5 * (np.maximum.reduce([kuz, dog, gny]) > .6)
ENG = json.load(open(BD + '/vadi_guney.json')) if os.path.exists(BD + '/vadi_guney.json') else {'bos': [[60, 115, 14], [101, 125, 11], [82, 111, 7], [112, 110, 8], [30, 112, 8], [46, 109, 8], [43.5, 129, 5], [72, 133, 8], [70, 121, 6], [6, 101.5, 4]]}
bosl = np.min([np.hypot(gx - a, gy - b) - c for a, b, c in ENG['bos']], 0)
H = np.minimum(np.minimum(np.minimum(H, (du - 1.5) * 1.1), (bd - 1.3) * 1.1), np.minimum((dsu - .9) * 1.3, np.maximum(bosl, 0) * .9)); H = np.where(D_(111, -30, 129, 11.2), 8.6 + (gur - .5) * 2, H)
H[(np.abs(gx - 134) < 3) & (np.abs(gy - 50) < 2.6)] = 0; H[D_(116.8, -30, 123.2, 11.4)] = 6.5
HD = np.zeros((N + 2 * KD, N + 2 * KD))
for j in range(N + 2 * KD):
    for i in range(N + 2 * KD): b = H[(j + K - KD) * P + 2, (i + K - KD) * P + 2]; HD[j, i] = max(0, math.floor(b / .5) * .5 if b < 2.5 else math.floor(b / 1.5) * 1.5 + .5)
H1 = HD[KD:KD + N, KD:KD + N]
for j, i in np.argwhere(H1 > 0): E[j * 2:j * 2 + 2, i * 2:i * 2 + 2] = 1
NOK = {}
def arali(x, z, a): k = (int(x // 5), int(z // 5)); return not any(math.dist((x, z), q) < a for u in (-1, 0, 1) for w in (-1, 0, 1) for q in NOK.get((k[0] + u, k[1] + w), ()))
def ekle(x, z): NOK.setdefault((int(x // 5), int(z // 5)), []).append((x, z))
ESK = json.load(open(BD + '/sessiz_vadi_eski.json'))
CAM = ('tree_8', 'tree_9', 'tree_8')
for n in ESK['nodes']:      # güney yakasının ağaç, kaya ve hurdaları yerinde
    x, z = n[2], n[3]; i, j = int((z + K) * P), int((x + K) * P)
    if not gun[i, j] or z < 97 or not (3 < x < N - 3 and z < N) or H1[min(N - 1, int(z)), int(x)] > 0 or yolm[i, j] or dsu[i, j] < 1: continue
    m = list(n)
    if m[0] == 'tree': m[1] = CAM[len(NODES) % 3] if len(NODES) % 5 else m[1]
    NODES.append(m); ekle(x, z); kapat(x - .25, z - .25, x + .25, z + .25)
print('eski dugum', len(NODES))
for _ in range(30000):
    x, z = r.uniform(-17, N + 17), r.uniform(-18, N + 12); i, j = int((z + K) * P), int((x + K) * P); ic = 1.5 < x < N - 1.5 and 1.5 < z < N - 1.5
    if yolm[i, j] or du[i, j] < 1.4 or dsu[i, j] < 1.4 or plz[i, j] or bd[i, j] < 1.2 or (z > N - 2 and 66 < x < 84) or (115.4 < x < 124.6 and z < 14): continue
    h = HD[int(z + KD), int(x + KD)]
    if h <= 0 and ic and bosl[i, j] < 1: continue
    if h <= 0 and (not arali(x, z, 2.9 if gun[i, j] else 3.4) or (not gun[i, j] and r.random() < .72 and x < 104)) or not arali(x, z, 1.75 if h <= 5 and ic else 2.05 if h <= 9 and ic else 2.7): continue
    if h > 1 and gr3[i, j] > .68 and r.random() < .6: continue
    ekle(x, z); q = [round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.95, 1.45), 2)]
    if h > 0 or not ic: YUK.append([r.choice(CAM)] + q + [float(h)])
    else: NODES.append(['tree', r.choice(CAM if r.random() < .8 else ('tree_1', 'tree_3', 'tree_5'))] + q + [6]); kapat(x - .25, z - .25, x + .25, z + .25)
def kaya(x, z, n, s, h=0.0): YUK.append(['vdKaya%d' % n, round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(s, 2), float(h)])
for _ in range(2200):
    x, z = r.uniform(-12, N + 12), r.uniform(-14, N - 2); h = HD[int(z + KD), int(x + KD)]; i, j = int((z + K) * P), int((x + K) * P)
    if h > 1.5 and not (114 < x < 126 and z < 14) and arali(x, z, 1.7) and r.random() < (.6 if gr3[i, j] > .56 else .12): ekle(x, z); kaya(x, z, r.choice((0, 1, 2, 3)), r.uniform(.6, 1.1), h - .2)
for t in range(260):      # nehir kıyısında kayalar
    q = r.choice(NS); s = r.choice((-1, 1)); u = q[4] + r.uniform(-.7, .5); x, z = q[0] - q[3] * u * s, q[1] + q[2] * u * s
    if 1 < x < N - 1 and 14 < z < N and math.dist((x, z), (39, 92.6)) > 10 and math.dist((x, z), (114, 21)) > 5 and math.dist((x, z), (6.5, 101)) > 5 and arali(x, z, 1.6): ekle(x, z); n = r.choice((1, 3, 1, 3, 1, 3, 0)); w = r.uniform(.5, .85); koy('vdKaya%d' % n, x, z, r.random() * 6.28, 1.0 if n else 2.2, .9 if n else 1.8, s=round(w, 2))
for x, z, n in ((126.8, 18.8, 2), (126.2, 25.4, 0), (112.4, 14.8, 1)): koy('vdKaya%d' % n, x, z, r.random() * 6, 2.4, 2)
# setlerin önündeki taş duvar
for t in range(2):
    for x in range(8, 98, 4):
        z = (36 + 2 * math.sin(x * .1) if t == 0 else 56 + 2 * math.sin(x * .08 + 1)) + 2.4; i, j = int((z + K) * P), int((x + K) * P)
        if du[i, j] > 3.2 and bd[i, j] > 2.6 and H1[int(z - 2), int(x)] > .4: koy('vdSet%d' % (x // 4 % 2), x, z, 0, 4, 1.0)
for _ in range(700):
    x, z = r.uniform(6, 98), r.uniform(24, 86); i, j = int((z + K) * P), int((x + K) * P)
    if not gun[i, j] and du[i, j] < 5 and uygun(x, z, 1.1) and not plz[i, j] and H1[int(z), int(x)] == 0 and r.random() < .16: ad, w, d = r.choice((('vdCit', 2, .4), ('vdCit', 2, .4), ('vdOdun', 2, .9), ('vdOdun', 2, .9), ('adBank', 1.3, .5), ('pmCamasir', 3.8, .3), ('adBisiklet', 1.4, .5), ('adKonteyner', 1.6, 1.0), ('sh_moloz1', 0, 0))); koy(ad, x, z, 0, w, d)
son = []
for t, w, p in YOL:
    for x, z in sik(p, 1.0):
        for s in (-1, 1):
            for a in range(4):
                X, Z = x + (w / 2 + .5) * [s, 0, s * .7, -s * .7][a], z + (w / 2 + .5) * [0, s, .7, .7][a]
                if t != 'p' and 3 < X < N - 3 and 3 < Z < 90 and uygun(X, Z, .2) and all(math.dist((X, Z), q) > 11.5 for q in son): son.append((X, Z)); LAM.append([round(X, 2), round(Z, 2), 0.0, 4, r.choice((0, 0, 0, 1, 2))]); DOLU[alan(X - .3, Z - .3, X + .3, Z + .3)] = True; break
print('yer', len(YER), 'lamba', len(LAM), 'agac', len(NODES), 'yuk', len(YUK))
# --- zemin
C = np.zeros((S, S, 3)); C[:] = (.262, .345, .150); C[gur > .52] = (.292, .368, .162); C[gr2 > .66] = (.238, .310, .138); C[(gr3 > .6) & (gr2 > .52)] = (.330, .372, .170)
yam = np.maximum.reduce([kuz, dog, gny]) > .3; C[yam & (gr2 > .45)] = (.262, .240, .140); C[(bd < 3) & ~gun & (gr2 > .56)] = (.36, .32, .20); C[kiyi] = (.44, .42, .345); C[kiyi & (gr2 > .55)] = (.36, .37, .28); C[kiyi & (gr2 < .33)] = (.50, .485, .42)
C[pat] = (.44, .36, .235); C[pat & (gr2 > .62)] = (.38, .32, .21); kld = ras(cizgi([(p, w + (1.6 if t == 'a' else .7)) for t, w, p in YOL if t != 'p'])) & ~plz & ~pat & ~su; C[kld] = (.42, .41, .375); C[asf & ~su] = (.262, .262, .270); C[asf & (gr2 > .66) & ~su] = (.225, .225, .232); C[tas] = (.47, .45, .405); C[tas & (gr2 > .6)] = (.45, .43, .385); TT = np.random.default_rng(3).random((400, 400)); jj = np.floor(gy / .75).astype(int); ii = np.floor((gx + (jj % 2) * .37 + 40) / .75).astype(int); C[tas] *= (.97 + .16 * TT[jj % 400, ii % 400])[tas][:, None]
for x, z in sik(YOL[0][2], 1.0)[::3]: C[(np.hypot(gx - x, (gy - z) * 4) < .7) & asf] = (.60, .57, .44)
C[MEY] = (.50, .475, .43); C[MEY & (((gx % 2) < .22) | ((gy % 2) < .22))] = (.42, .40, .365); C[MEY & (gr2 > .7)] = (.40, .42, .31); C[OTO] = (.36, .355, .345); C[PAZ] = (.47, .385, .25); C[PAZ & (gr2 > .6)] = (.41, .335, .22)
C[su] = (.05, .23, .27)
Image.fromarray((np.clip(C, 0, 1) * 255).astype('u1')).save(KOK + '/varliklar/vadi_zemin.png')
W = lambda f: '%s/veri/%s' % (KOK, f)
rv = np.zeros((R2, R2), 'u1'); sl2 = (slice(K * P + 1, (K + N) * P, 2),) * 2; rv[su[sl2]] = 1; rv[(kiyi & (dsu < 1.2))[sl2]] = 3; rv.tofile(W('sessiz_vadi_nehir.bin'))
EV = json.load(open(BD + '/vadi_eski.json')); B = EV['B']; json.dump({'riv': [{'w': 10, 'sam': NS}], 'B': B}, open(W('sessiz_vadi_nehir.json'), 'w'), separators=(',', ':'))
def acikla(k0, E):
    A = np.zeros((R2, R2), bool); G = E > 0; G2 = G.copy(); G2[1:] |= G[:-1]; G2[:-1] |= G[1:]; G2[:, 1:] |= G[:, :-1]; G2[:, :-1] |= G[:, 1:]; q = deque([k0]); A[k0] = 1
    while q:
        j, i = q.popleft()
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if 0 <= j + a < R2 and 0 <= i + b < R2 and not A[j + a, i + b] and not G2[j + a, i + b]: A[j + a, i + b] = 1; q.append((j + a, i + b))
    return A
ES = E.copy(); ES[rv == 1] = 1; ES[int(84 * 2):int(101 * 2), int(37.9 * 2):int(40.3 * 2)] = 0; A = acikla((int(133 * 2), int(72 * 2)), ES); print('ulasilan', round(A.mean(), 3))
for a, (x, z) in ADLAR.items():
    if a not in ('x', 'vagon', 'selale') and not A[int((z + .4) * 2):int((z + 3) * 2), int((x - 2) * 2):int((x + 2) * 2)].any(): print('ULASILMAZ', a, x, z)
lj = json.load(open(W('lambalar.json'))); lj['sessiz_vadi'] = LAM + EV['lamba']; json.dump(lj, open(W('lambalar.json'), 'w'), separators=(',', ':'), ensure_ascii=False)
AR = [[18.6, 71.4, 1.75, 0, 111, [.42, .35, .23]], [47.4, 71.2, 1.4, 1, 222, [.25, .33, .40]], [69, 73.4, 1.5, 0, 333, [.48, .23, .18]], [80.4, 69.6, 1.2, 2, 444, [.33, .38, .30]], [39.6, 76.4, .1, 0, 555, [.54, .51, .44]], [25, 46.2, 1.45, 0, 666, [.30, .34, .42]], [70.6, 46.6, 1.6, 1, 777, [.40, .3, .25]], [33.4, 27.4, 1.5, 0, 888, [.5, .45, .3]]]; TR = [[58, 74.6, 1.55, 822259], [29.6, 72.3, 1.6, 912720]]
def sgn(x, z, a, l, w):
    for q in np.arange(-l, l, .4): xx, zz = x + math.sin(a) * q, z + math.cos(a) * q; kapat(xx - w, zz - w, xx + w, zz + w)
[sgn(c[0], c[1], c[2], 1.4, .6) for c in AR]; [sgn(c[0], c[1], c[2], 4.4, .8) for c in TR]
sj = json.load(open(W('susler.json'))); sj['sessiz_vadi'] = {'y': [], 'a': AR, 't': TR}; json.dump(sj, open(W('susler.json'), 'w'), separators=(',', ':'))
ZT = np.zeros((N, N), 'u1'); sl = (slice(K * P + 2, (K + N) * P, P),) * 2; ZT[pat[sl]] = 3; ZT[(tas | plz)[sl]] = 2; ZT[asf[sl]] = 1; zj = json.load(open(W('zemin.json'))); zj['sessiz_vadi'] = base64.b64encode(zlib.compress(ZT.tobytes(), 9)).decode(); json.dump(zj, open(W('zemin.json'), 'w'), separators=(',', ':'))
A = acikla((int(133 * 2), int(72 * 2)), np.maximum(ES, np.where((rv != 1) & (E > 0), 1, 0)))
def bosE(x, z, w=.4): return not (E > 0)[int((z - w) * 2):int((z + w) * 2) + 1, int((x - w) * 2):int((x + w) * 2) + 1].any()
def suya(x, z): return dsu[int((z + K) * P), int((x + K) * P)]
def yakin(x, z, w=.6, R=8):
    for q in range(0, int((R / .3) ** 2)):
        a, u = q * 2.4, .3 * math.sqrt(q); X, Z = x + math.cos(a) * u, z + math.sin(a) * u
        if 3 < X < N - 3 and 2 < Z < N - 3 and A[int(Z * 2), int(X * 2)] and bosE(X, Z, w) and not DOLU[alan(X - w, Z - w, X + w, Z + w)].any(): return round(X, 2), round(Z, 2)
    print('YER YOK', x, z); return x, z
# --- kapılar: eski içler yeni evlere, dükkânlara
IC = []; ONK = dict(vdBakkal=0.98, vdKasap=0, vdBerber=.98, vdCay=0); EVK = {'vdEv0': -1.0, 'vdEv1': .5, 'vdEv2': 1.4, 'vdEv3': -.4, 'vdApart0': .6, 'vdApart1': .6}
KAPI = {}
def kapi_yer(ad, x, z, yon, k):
    for on in [.95 + q * .2 for q in range(12)]:
        ux, uz = [(0, 1), (1, 0), 0, (-1, 0)][yon]; ex, ez = x + ux * on + (k if yon == 0 else 0), z + uz * on + (-k if yon == 1 else k if yon == 3 else 0)
        if A[int(ez * 2), int(ex * 2)] and bosE(ex, ez, .3): return [round(ex - ux * .85, 2), round(ez - uz * .85, 2), round(ex, 2), round(ez, 2)]
bos_ev = [q for q in BIN if q[0] in ('vdEv0', 'vdEv1', 'vdEv2', 'vdEv3')]; ap = [q for q in BIN if q[0].startswith('vdApart')]; r.shuffle(bos_ev)
for b in EV['ic']:
    if b['type'] == 'market': q = next(q for q in BIN if q[0] == {'Bakkal': 'vdBakkal', 'Kasap': 'vdKasap', 'Berber': 'vdBerber', 'Çay Ocağı': 'vdCay'}[b['nm']]); g = kapi_yer(*q, ONK[q[0]])
    elif b['type'] == 'ofis': q = next(q for q in BIN if q[0] == 'vdKirtasiye'); b['nm'] = 'Kırtasiye'; g = kapi_yer(*q, 0)
    else:
        g = None
        while not g: q = bos_ev.pop(); g = kapi_yer(*q, EVK[q[0]])
    if not g: print('KAPI YOK', q); continue
    b.update(dx=g[0], dz=g[1], ex=g[2], ez=g[3]); IC.append(b); DOLU[alan(g[2] - .8, g[3] - .8, g[2] + .8, g[3] + .8)] = True
json.dump(IC, open(W('sessiz_vadi_ic.json'), 'w'), separators=(',', ':'), ensure_ascii=False); print('ic', len(IC))
for k, ad, kx in (('hastane', 'vdHastane', 0), ('belediye', 'vdBelediye', 0), ('itfaiye', 'vdItfaiye', 0), ('otogar', 'vdOtogar', 0), ('firin', 'vdFirin', .98), ('kahve', 'vdKahve', 0), ('elektrik', 'vdElektrik', .98), ('manav', 'vdManav', 0), ('terzi', 'vdTerzi', .98), ('apart1', ap[0], 0), ('apart2', ap[1], 0)):
    q = ad if isinstance(ad, list) else next(q for q in BIN if q[0] == ad); g = kapi_yer(*q, kx)
    if g: KAPI[k] = g; DOLU[alan(g[2] - .8, g[3] - .8, g[2] + .8, g[3] + .8)] = True
    else: print('KAPI YOK', k)
# --- sahipli nesneler: sehir.gd
SH = [[y[0], y[1], y[2], y[3]] + y[5:6] for y in YER if y[0].startswith('sh_') and y[0] not in ('sh_moloz1',)] + [['sh_cami', *ADLAR['sh_cami'], 0]]; YER[:] = [y for y in YER if not y[0].startswith('sh_')]
DOK = []
for ad, n in (('sh_moloz0', 26), ('sh_moloz1', 18), ('sh_cop0', 22), ('sh_cop1', 22), ('sh_lastik', 8), ('sh_kagit', 34)):
    for _ in range(n):
        for t in range(80):
            x, z = r.uniform(5, 100), r.uniform(24, 88); i, j = int((z + K) * P), int((x + K) * P)
            if du[i, j] < (2.5 if 'moloz' in ad else 1.2) and not gun[i, j] and bosE(x, z, .5) and dsu[i, j] > 1.5 and math.dist((x, z), (54, 63)) > 3: DOK.append([ad, round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.88, 1.15), 2)]); break
on = lambda x, z, d=2.2: list(yakin(x, z + d, .4, 4))
ARA = [['crate', *on(47.4, 80.2, 1.4), 1.6, 'Pazar Tezgâhı'], ['crate', *on(55.6, 80.4, 1.4), 1.6, 'Pazar Tezgâhı'], ['crate', *on(51.8, 84.2, 1.4), 1.6, 'Pazar Tezgâhı'], ['truck', *on(60.2, 84.4), 1.7, 'Otobüs Bagajı'], ['car', *yakin(70.6, 84.4, .3, 3), 1.7, 'Otobüs Bagajı'], ['toolbox', *on(87.8, 60.2), 1.7, 'İtfaiye Aracı'],
    ['crate', *on(31.2, 84.4, 1.6), 1.6, 'Karantina Çadırı'], ['crate', *on(43, 87.6, 1.6), 1.6, 'Karantina Çadırı']] + [['car', *yakin(c[0] - math.sin(c[2]) * 1.8, c[1] - math.cos(c[2]) * 1.8, .3, 3), 2.0, 'Bagaj'] for c in AR[2:]]
json.dump(dict(yol=[], kal=[], tas=[], cizgi=[], dokuntu=DOK, bina=SH, araba=[], ara=ARA), open(W('sehir.json'), 'w'), separators=(',', ':'), ensure_ascii=False)
# --- kişiler
ZN = json.load(open(BD + '/../veri/npc.json')); KIS = {'u5': (52.2, 65.0, .3), 'u6': (93.6, 59.4, -.2), 'u7': (67.4, 85.0, 0)}
for n in ZN:
    if n['id'] in KIS: n['x'], n['z'] = yakin(*KIS[n['id']][:2], .35, 4); n['yaw'] = KIS[n['id']][2]
    if not A[int(n['z'] * 2) - 1:int(n['z'] * 2) + 2, int(n['x'] * 2) - 1:int(n['x'] * 2) + 2].any(): print('KISI KAPALI', n['id'], n['x'], n['z'])
    for q in (n['gor'] if isinstance(n.get('gor'), list) else []): q['a'] = q.get('a', '').replace('Karşıdaki hastanede', 'Yukarı sokaktaki hastanede')
open(W('npc.json'), 'w').write(json.dumps(ZN, ensure_ascii=False))
# --- yağma: güneydeki kasalar yerinde, kuzeydekiler kasabaya
YG = EV['yagma']; tk, ck, kk_ = iter([TR[0], TR[1], None]), iter(AR), []
for q in YG['yerler']:
    if q['z'] > 97: pass
    elif q['name'] == 'Belediye Telsiz Odası': q['x'], q['z'] = KAPI['belediye'][2], KAPI['belediye'][3]
    elif q['kind'] == 'truck':
        c = next(tk)
        if c: q['x'], q['z'] = yakin(c[0] - math.sin(c[2]) * 5.0, c[1] - math.cos(c[2]) * 5.0, .3, 3)
        else: q['x'], q['z'] = yakin(35.4, 77.4, .6, 5)
    elif q['kind'] == 'car': c = next(ck); q['x'], q['z'] = yakin(c[0] - math.sin(c[2]) * 1.8, c[1] - math.cos(c[2]) * 1.8, .3, 3)
    else:
        for t in range(3000):
            x, z = r.uniform(6, 100), r.uniform(24, 86); i, j = int((z + K) * P), int((x + K) * P)
            if not gun[i, j] and A[int(z * 2), int(x * 2)] and bosE(x, z, .7) and uygun(x, z, .7) and du[i, j] < 9 and sum(A[int((z + b) * 2), int((x + a) * 2)] for a, b in ((1.5, 0), (-1.5, 0), (0, 1.5), (0, -1.5), (3, 0), (-3, 0), (0, 3))) > 4 and all(math.dist((x, z), p) > 9 for p in kk_): q['x'], q['z'] = round(x, 2), round(z, 2); kk_.append((x, z)); koy('adKasa' if q['kind'] == 'crate' else 'adKonteyner', x, z, 0, *((.9, .8) if q['kind'] == 'crate' else (1.6, 1.0))); break
for q in YG['yerler']: q['r'] = max(q['r'], 1.5) if q['z'] < 97 else q['r']
json.dump(YG, open(W('yagma.json'), 'w'), separators=(',', ':'), ensure_ascii=False)
# --- kuzeyde toplanacaklar, kaya ve hurda
PIC = []; IXY = [v[2:] for v in KAPI.values()] + [[b['ex'], b['ez']] for b in IC]
for p in ESK['pickups']:
    if p[3] > 97:
        x, z = (p[2], p[3]) if bosE(p[2], p[3], .2) and suya(p[2], p[3]) > .8 and A[int(p[3] * 2), int(p[2] * 2)] else yakin(p[2], min(p[3], 131), .3, 10); PIC.append([p[0], p[1], x, z, p[4], p[5]]); continue
    for t in range(90):
        x, z = r.uniform(4, 112), r.uniform(16, 90); i, j = int((z + K) * P), int((x + K) * P)
        if not gun[i, j] and A[int(z * 2), int(x * 2)] and bosE(x, z, .3) and not yolm[i, j] and not DOLU[i, j] and not plz[i, j] and dsu[i, j] > 1: PIC.append([p[0], p[1], round(x, 2), round(z, 2), p[4], p[5]]); break
for t, m, n in (('rock', 'rock_0', 40), ('scrap', 'scrap', 14), ('dead', 'deadTree', 12)):
    ck = next(q for q in ESK['nodes'] if q[0] == t)
    for _ in range(n):
        for tt in range(80):
            x, z = r.uniform(5, 112), r.uniform(18, 90); i, j = int((z + K) * P), int((x + K) * P)
            if not gun[i, j] and A[int(z * 2), int(x * 2)] and bosE(x, z, .8) and not plz[i, j] and du[i, j] > 1.4 and not DOLU[i, j] and dsu[i, j] > 1.2 and all(math.dist((x, z), q) > 2.6 for q in IXY): NODES.append([t, ck[1], round(x, 2), round(z, 2), round(r.random() * 6, 2), ck[5], ck[6]]); kapat(x - .3, z - .3, x + .3, z + .3); break
ES2 = E.copy(); ES2[rv == 1] = 1; ES2[int(84 * 2):int(101 * 2), int(37.9 * 2):int(40.3 * 2)] = 0; A = acikla((int(133 * 2), int(72 * 2)), ES2); print('son ulasilan', round(A.mean(), 3), 'toplanan', len(PIC), 'dugum', len(NODES))
for p in PIC:      # kenarda kalan yerdeki eşya ulaşılır yere
    if not A[int(p[3] * 2), int(p[2] * 2)] or not bosE(p[2], p[3], .3): p[2], p[3] = yakin(p[2], p[3], .5, 10)
def acik(ad, x, z, w=1.2):
    if not A[int((z - w) * 2):int((z + w) * 2) + 1, int((x - w) * 2):int((x + w) * 2) + 1].any(): print('KAPANDI', ad, x, z)
[acik(k, v[2], v[3], .4) for k, v in KAPI.items()]; [acik(b['nm'] or 'ev', b['ex'], b['ez'], .4) for b in IC]; [acik(n['id'], n['x'], n['z'], .6) for n in ZN]; [acik(q['name'], q['x'], q['z'], float(q['r']) - .4) for q in YG['yerler']]; [acik(q[4], q[1], q[2], 1) for q in ARA]; [acik('son kiyi', 7.6, 102.6, .4), acik('direk', 69.4, 121.2), acik('emanet', 35.5, 121.5), acik('kamyonet', 10.6, 75.4), acik('gelen', 65, 87)]
CAL, OT = [], bytearray()
for t in range(5200):
    x, z = r.uniform(2, N - 2), r.uniform(2, N - 2); i, j = int((z + K) * P), int((x + K) * P)
    if yolm[i, j] or DOLU[i, j] or plz[i, j] or H1[int(z), int(x)] > 0: continue
    if t < 700: CAL.append([round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.75, 1.25), 2), round(r.uniform(.88, 1.06), 2), r.randrange(3)])
    else: OT += int(x * 100).to_bytes(2, 'little') + int(z * 100).to_bytes(2, 'little') + bytes([r.randrange(70, 190), r.randrange(110, 180), r.randrange(3), 0])
# --- uçak enkazı kampın dibinden (45.25, 108.75) güneybatı ormanına taşındı; ötekilerin yeri değişmesin diye en sonda. Kod tarafı: kodlar/susler.gd UCAK
UC, r2 = (12.6, 120.75), random.Random(2512)
def hucre(x0, z0, x1, z1, v): E[round(z0 * 2):round(z1 * 2), round(x0 * 2):round(x1 * 2)] = v
def ucakta(x, z, p=.9): return UC[0] - 4.2 - p < x < UC[0] + 6 + p and UC[1] - 2.6 - p < z < UC[1] + 3.4 + p
hucre(44, 108, 49, 111.5, 0); hucre(21, 117, 24, 120.5, 0)
for y in YER:      # çobanın çadırı kulübesinin doğusuna
    if y[0] == 'vdCadir0' and abs(y[1] - 22.4) < .1: y[1], y[2] = 31.0, 116.8; hucre(29.5, 115, 32.5, 118.5, 1)
YERI = [n for n in NODES if ucakta(n[2], n[3]) or (29 < n[2] < 33 and 114.6 < n[3] < 119)]      # kayıtlar ağacı sırasıyla tutuyor: silinmez, yeri değişir
for n in YERI: hucre(math.floor(n[2] * 2 - .5) / 2, math.floor(n[3] * 2 - .5) / 2, math.floor(n[2] * 2 + .5) / 2 + .5, math.floor(n[3] * 2 + .5) / 2 + .5, 0)
hucre(UC[0] - 3.5, UC[1] - 1.75, UC[0] + 3.5, UC[1] + 1.25, 1); hucre(UC[0] + 4, UC[1] - .25, UC[0] + 6, UC[1] + .75, 1)
BOS = [(42.4, 109.0), (45.4, 110.9), (47.9, 108.2), (44.6, 106.9), (48.6, 112.6), (41.6, 112.2), (22.8, 119.4), (21.4, 115.4), (24.2, 124.2), (16.6, 113.8), (12.4, 114.6), (28.4, 121.6)]
for n in YERI + [None] * max(0, 6 - len(YERI)):
    x, z = BOS.pop(0); q = math.floor(x * 2) / 2, math.floor(z * 2) / 2; hucre(*q, q[0] + .5, q[1] + .5, 1)
    if n is None: NODES.append(['tree', r2.choice(CAM), x, z, round(r2.random() * 6.28, 2), round(r2.uniform(.95, 1.35), 2), 6])
    else: n[2], n[3] = x, z
YUK = [q for q in YUK if not (q[0].startswith('tree') and 1 < q[1] < 29 and 124 < q[2] < 134.5)]      # önü açık: kamera güneyden bakıyor
for n in NODES:      # uçağın önünde oyuncuyu kapatan ağaçlar geriye, ormanın içine
    if n[0] == 'tree' and 7 < n[2] < 22 and 124 < n[3] < 131: hucre(math.floor(n[2] * 2 - .5) / 2, math.floor(n[3] * 2 - .5) / 2, math.floor(n[2] * 2 + .5) / 2 + .5, math.floor(n[3] * 2 + .5) / 2 + .5, 0); n[2], n[3] = yakin(r2.uniform(31, 39), r2.uniform(120, 126), .5, 8); hucre(math.floor(n[2] * 2) / 2, math.floor(n[3] * 2) / 2, math.floor(n[2] * 2) / 2 + .5, math.floor(n[3] * 2) / 2 + .5, 1)
print('ucak icin yeri degisen', len(YERI))
for q in YG['yerler']:
    if q['kind'] == 'wreck': q['x'], q['z'] = round(UC[0] + .74, 2), round(UC[1] + 2.37, 2)
for p in PIC:
    if ucakta(p[2], p[3], .3) or (29 < p[2] < 33 and 114.6 < p[3] < 119): p[2], p[3] = yakin(p[2] + (9 if p[2] < 25 else 4), p[3] - 3, .4, 8)
CAL = [c for c in CAL if not ucakta(c[0], c[1], .4) and not (29.2 < c[0] < 32.8 and 114.8 < c[1] < 118.8)]
OT = bytearray(b''.join(bytes(OT[i:i + 8]) for i in range(0, len(OT), 8) if not ucakta(int.from_bytes(OT[i:i + 2], 'little') / 100, int.from_bytes(OT[i + 2:i + 4], 'little') / 100, 0)))
ESK['crate'] = dict(x=round(UC[0] + .74, 2), z=round(UC[1] + 2.37, 2))
json.dump(YG, open(W('yagma.json'), 'w'), separators=(',', ':'), ensure_ascii=False)
ES2 = E.copy(); ES2[int(84 * 2):int(101 * 2), int(37.9 * 2):int(40.3 * 2)] = 0; A = acikla((int(133 * 2), int(72 * 2)), ES2); acik('ucak', UC[0] + 2, UC[1] + 2.6, .6); acik('coban', 27, 118, .6); acik('cadir', 31, 119.2, .6)
json.dump(CAL, open(W('sessiz_vadi_cali.json'), 'w'), separators=(',', ':')); open(W('ot/sessiz_vadi.bin'), 'wb').write(OT)
d = dict(ESK); d.update(nodes=NODES, pickups=PIC, deco=[], signs=[], fires=[], boats=[dict(x=8.4, z=102.6, dock=False, start=True, sea=True)], kapi=KAPI, yer=YER, yuk=YUK, adlar=ADLAR, vadi=KD)
json.dump(d, open(W('sessiz_vadi.json'), 'w'), separators=(',', ':'), ensure_ascii=False, default=float); E.tofile(W('sessiz_vadi_engel.bin')); np.zeros((R2, R2), 'u1').tofile(W('sessiz_vadi_deniz.bin')); (HD * 2).astype('u1').tofile(W('sessiz_vadi_yukselti.bin'))
