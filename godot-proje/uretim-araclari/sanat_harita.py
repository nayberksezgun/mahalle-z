#!/usr/bin/env python3
"""Panematikos -> veri/panematikos*.json/.bin + varliklar/sanat_zemin.png. Kullanım: python3 sanat_harita.py [proje kökü]"""
import json, math, random, sys, base64, zlib, os
import numpy as np
from PIL import Image, ImageDraw
from collections import deque
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter as bul
KOK = sys.argv[1] if len(sys.argv) > 1 else '..'; BD = os.path.dirname(os.path.abspath(__file__))
N = 128; R2 = N * 2; K = 24; P = 4; S = (N + 2 * K) * P; r = random.Random(1911)
YER, NODES, YUK, ADLAR, LAM, BIN, YB = [], [], [], {}, [], [], []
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
gur = bul(np.random.default_rng(31).random((S, S)), 9); gur = (gur - gur.min()) / np.ptp(gur); gr2 = bul(np.random.default_rng(6).random((S, S)), 3); gr2 = (gr2 - gr2.min()) / np.ptp(gr2)
D_ = lambda x0, z0, x1, z1: (gx > x0) & (gx < x1) & (gy > z0) & (gy < z1)
YOL = [('t', 3.6, egri([(60, 154), (60, 128), (61, 116), (59, 104)])), ('t', 3.0, egri([(49, 98), (45.4, 92), (42, 83), (42, 74), (48, 68.4), (58, 67), (60, 62), (60, 56)])),
    ('t', 2.6, egri([(50, 104), (38, 106), (24, 104), (15, 96), (16, 86), (26, 81), (42, 82)])), ('t', 2.6, egri([(68, 104), (82, 106), (96, 104), (105, 97), (102, 87), (90, 82), (74, 82), (66, 88), (64, 95)])), ('t', 2.4, egri([(60, 116), (44, 118), (28, 116), (24, 104)])), ('t', 2.4, egri([(61, 116), (78, 118.6), (94, 118.6), (98, 112), (96, 104)])),
    ('p', 2.2, egri([(102, 87), (110, 82), (113, 77)])), ('p', 2.0, egri([(16, 86), (8, 80), (-8, 78), (-28, 80)])), ('p', 2.0, egri([(105, 97), (116, 100), (128, 98), (156, 100)])),
    ('t', 3.2, [(60, 56), (60, 28)]), ('t', 2.6, egri([(80, 36), (90, 35), (100, 31.5)])), ('t', 2.4, egri([(40, 36), (30, 35), (22, 33.4)])), ('t', 2.2, [(48, 50), (72, 50)]), ('p', 2.0, egri([(72, 50), (84, 51), (92, 49.4)])), ('p', 1.8, egri([(22, 33), (17, 40), (17, 48)]))]
KUR = D_(39, 29, 81, 41.5); MEY = D_(47, 94, 71, 106); BAH = D_(39, 41.5, 81, 56); plz = KUR | MEY
tas = ras(cizgi([(p, w) for t, w, p in YOL if t == 't'])) & ~plz; pat = ras(cizgi([(p, w) for t, w, p in YOL if t == 'p'])); yolm = tas | pat; du = edt(~yolm) / P
E = np.zeros((R2, R2), np.uint8); DOLU = np.zeros((S, S), bool)
def alan(x0, y0, x1, y1): return slice(max(0, int((y0 + K) * P)), int((y1 + K) * P)), slice(max(0, int((x0 + K) * P)), int((x1 + K) * P))
def kapat(x0, z0, x1, z1): E[max(0, round(z0 * 2)):round(z1 * 2), max(0, round(x0 * 2)):round(x1 * 2)] = 1
OL = {'pmSan': (30.6, 7.8), 'pmYanik': (12.2, 6.2), 'pmKilise': (5.4, 6.6), 'pmKahve': (5.8, 4), 'pmFirin': (5.8, 4), 'pmBekci': (5.8, 4), 'pmEv0': (5.8, 4), 'pmEv1': (6.4, 4), 'pmEv2': (4.8, 4), 'pmEvY': (5.8, 4), 'pmSera': (7, 4.6), 'pmDegirmen': (5.2, 5), 'yb_okul': (5.2, 5.1)}
def dik(ad, x, z, yon): w, d = OL[ad]; return [(x - w / 2, z - d, x + w / 2, z), (x - d, z - w / 2, x, z + w / 2), 0, (x, z - w / 2, x + d, z + w / 2)][yon]
def bina(ad, x, z, yon=0, nm=None, zorla=True, pay=.4):
    x0, z0, x1, z1 = dik(ad, x, z, yon); a = alan(x0 - pay, z0 - pay, x1 + pay, z1 + pay)
    if not zorla and (yolm[a].any() or DOLU[a].any() or plz[a].any() or BAH[a].any() or x0 < 4 or x1 > N - 4 or z1 > N - 3): return False
    if DOLU[alan(x0 + .3, z0 + .3, x1 - .3, z1 - .3)].any() or yolm[alan(x0, z0, x1, z1)].any(): print('CAKISMA', ad, x, z)
    DOLU[alan(x0, z0, x1, z1)] = True; kapat(x0 + .1, z0 + .1, x1 - .1, z1 - .1); BIN.append([ad, x, z, yon]); (YB if ad.startswith('yb_') else YER).append([ad, round(x, 2), round(z, 2), round(yon * math.pi / 2, 4), 1.0]); ADLAR[nm or ad] = [round(x, 2), round(z, 2)]; return True
def koy(ad, x, z, yaw=0.0, w=0, d=0, s=1.0, nm=None):
    YER.append([ad, round(x, 2), round(z, 2), round(yaw, 3), s]); nm and ADLAR.__setitem__(nm, [round(x, 2), round(z, 2)])
    w, d = (max(w, .56), max(d, .56)) if w else (0, 0)
    if w: kapat(x - w / 2, z - d / 2, x + w / 2, z + d / 2); DOLU[alan(x - w / 2, z - d / 2, x + w / 2, z + d / 2)] = True
# --- tepe: sanatoryum, kür terası, bahçe
bina('pmSan', 60, 27); kapat(56.4, 27, 58.2, 28.6); kapat(61.8, 27, 63.6, 28.6); bina('pmYanik', 100, 29.6); bina('pmKilise', 21, 32); bina('pmSera', 92, 47.6)
koy('pmHavuz', 60, 49.8, 0, 5.2, 5.2, nm='havuz')
yolm[alan(56.6, 46.4, 63.4, 53.2)] = True
YAT = []
for a, x in enumerate((41.5, 44.5, 47.5, 50.5, 53.5, 66.5, 69.5, 72.5, 75.5, 78.5)):
    for b, z in enumerate((32.6, 37.4)):
        if (a, b) in ((3, 1), (7, 0)): continue
        koy('pmYatak%d' % ((a * 3 + b) % 2), x, z, 0, .9, 1.9); YAT.append([x, z])
for x, z, y in ((43, 35.2, 0), (52, 32.4, 1.57), (68, 37.6, 1.57), (77, 35.4, 0)): koy('pmParavan', x, z, y, *((1.9, .3) if y == 0 else (.3, 1.9)))
for x, z, y in ((56.6, 37.4, .6), (71.2, 33.0, -.8), (47.4, 41.0, 2.4)): koy('pmSandalye', x, z, y, .8, .8)
koy('pmGramofon', 62.8, 31.2, 0, .9, .7, nm='gramofon'); koy('pmGramofon', 40.4, 39.8, .4, .9, .7, nm='gramofon2'); koy('pmGramofon', 79.6, 40.2, -.4, .9, .7, nm='gramofon3')
CAM_ = [(46, 39.6), (64, 35.6), (74.4, 39.4), (55.6, 34.4), (92, 36.2), (86, 33.6), (50, 45.6), (70, 53.6)]; YAP_ = [(60, 44), (53.8, 51.6), (66.6, 47.2), (76, 48), (44, 47), (60, 60.6), (57, 66), (30, 36)]
[koy('pmCam', x, z, r.random() * 6) for x, z in CAM_]; [koy('pmYaprak', x, z, r.random() * 6) for x, z in YAP_]
for x in (40.6, 45.2, 49.8, 70.2, 74.8, 79.4):
    for z in (44.2, 54.6): koy('pmServi%d' % (int(x) % 2), x, z, r.random() * 6, .6, .6)
for x, z in ((50, 47.2), (70, 47.2), (50, 52.8), (70, 52.8), (55, 43.4), (65, 43.4)): koy('adBank', x, z, 0, 1.3, .5)
koy('pmHeykel', 44.6, 50, 0, 1, 1); koy('pmHeykel', 77, 50, 0, 1, 1)
for x in range(31, 113, 2):
    if not 57 < x < 63: koy('pmCit', x, 57.4, 0, 2, .3)
for z in range(20, 57, 2): koy('pmCit', 30 if z > 37 else 13, z, math.pi / 2, .3, 2); koy('pmCit', 112, z, math.pi / 2, .3, 2)
kapat(12.8, 18.4, 112.2, 19.0)
for x in range(14, 30, 2): koy('pmCit', x, 57.4 if False else 52.4, 0, 2, .3)
for z in range(38, 52, 2): koy('pmCit', 13, z, math.pi / 2, .3, 2)
koy('pmKapi', 60, 57.4, 0, nm='kapi'); koy('pmIp', 16.4, 33.0, 0, 1.2, .8, nm='ip'); koy('pmOt', 90.8, 48.7, 0, 1.0, .5, nm='ot'); koy('pmOt', 93.4, 48.7, 0, 1.0, .5); [kapat(x - .45, 57, x + .45, 57.8) for x in (57.6, 62.4)]
for i in range(9): koy('ksMezar', 20.6 + (i % 3) * 0 + (0 if i % 3 else 0) + (i % 3 - 1) * 5.0 + (2 if i % 3 == 2 else 0), 38.6 + (i // 3) * 3.8, 0, 4.4, 1.9) if i % 3 else None
for x, z in ((13.6, 30), (14.6, 37), (27, 30), (27.6, 37), (27.6, 43), (27.6, 49)): koy('pmServi1', x, z, 0, .6, .6)
# --- teraslar: örme taş setler, merdiven boşluklarıyla
for i, x in enumerate(range(8, 122, 4)):
    for z0, bosl in ((63.6, ((57, 63),)), (71.6, ((38.5, 45.5),))):
        z = z0 + 1.0 * math.sin(x * .09 + z0)
        if any(a < x + 2 and x - 2 < b for a, b in bosl) or (z0 > 70 and x > 100): continue
        koy('pmTeras%d' % (i % 2), x, z, -.09 * math.cos(x * .09 + z0), 4, 1.1)
koy('pmMerdiven', 60, 63.0, 0); koy('pmMerdiven', 41.9, 71.0, 0); [kapat(x - .2, z - 1.6, x + .2, z + 1.6) for x, z in ((58.2, 63), (61.8, 63), (40.1, 71), (43.7, 71))]
for x0, x1, z in ((57, 58.2, 63.3), (61.8, 63, 63.3), (38, 40, 71.6), (43.8, 46, 71.6)): kapat(x0, z - .4, x1, z + .4)
bina('pmDegirmen', 112, 75); koy('pmKanat', 112, 75.65, nm='kanat')
# --- köy
bina('pmKahve', 52, 93.4); bina('pmFirin', 69.6, 93.2) if False else bina('pmFirin', 76.4, 93.8); bina('yb_okul', 84.2, 101.4); bina('pmBekci', 88, 115.8); koy('pmCinar', 55.2, 98.8, 0, 1.2, 1.2); koy('pmKuyu', 62.6, 98.8, 0, 2.2, 2.2, nm='kuyu')
for x, z in ((50.4, 101.8), (55.8, 101.6), (57.4, 95.6)): koy('adMasa', x, z, .2, 1.9, 1)
bina('pmEv0', 40, 102.4, nm='yusuf'); koy('pmCamasir', 33.2, 98.6, .1, 3.8, .3); koy('ksSalincak', 84, 97, 0, 3, 1.4) if False else None
nok = [(q, w) for t, w, p in YOL for q in sik(p, 1.0) if q[1] > 76]; r.shuffle(nok); ev = 0
for tur in range(2):
    for (x, z), w in nok:
        if ev >= 25: break
        for yon in (0, 1, 3):
            ad = r.choice(('pmEv0', 'pmEv1', 'pmEv2', 'pmEv0', 'pmEv1', 'pmEv2', 'pmEvY')); g = w / 2 + .9 + r.random() * .5; X, Z = [(x, z - g), (x - g, z), 0, (x + g, z)][yon]
            if Z > 77.5 and bina(ad, X, Z, yon, 'x', False, .5 if tur == 0 else .3): ev += 1; break
print('ev', ev)
def uygun(x, z, w=.6): i, j = int((z + K) * P), int((x + K) * P); return not (yolm[alan(x - w, z - w, x + w, z + w)].any() or DOLU[alan(x - w, z - w, x + w, z + w)].any())
for _ in range(500):
    x, z = r.uniform(6, N - 6), r.uniform(78, N - 6); i, j = int((z + K) * P), int((x + K) * P)
    if du[i, j] < 6 and uygun(x, z, 1.2) and not plz[i, j] and r.random() < .16: ad, w, d = r.choice((('ksTasDuvar', 2, .4), ('ksTasDuvar', 2, .4), ('adBank', 1.3, .5), ('pmCamasir', 3.8, .3), ('adBisiklet', 1.4, .5), ('sh_moloz1', 0, 0), ('adKonteyner', 1.6, .9), ('ksTasDuvar', 2, .4))); koy(ad, x, z, 0 if ad != 'adBisiklet' else r.random() * 6, w, d)
son = []
for t, w, p in YOL:
    for x, z in sik(p, 1.0):
        for s in (-1, 1):
            for a in range(4):
                X, Z = x + (w / 2 + .5) * [s, 0, s * .7, -s * .7][a], z + (w / 2 + .5) * [0, s, .7, .7][a]
                if t == 't' and 3 < X < N - 3 and 3 < Z < N - 4 and uygun(X, Z, .2) and all(math.dist((X, Z), q) > 11.5 for q in son): son.append((X, Z)); LAM.append([round(X, 2), round(Z, 2), 0.0, 4, r.choice((0, 0, 0, 1, 2))]); DOLU[alan(X - .3, Z - .3, X + .3, Z + .3)] = True; break
# --- yamaçlar
bd = edt(~DOLU) / P; kd = np.minimum(np.minimum(gx, N - gx), gy); tepe = np.clip((15 - kd) / 11 + (gur - .5) * 1.3, 0, 1) * (gy < 118); tepe = np.maximum(tepe, np.clip((20 - gy) / 6, 0, 1) * 1.2); dg = np.clip(1 - np.hypot((gx - 113) / 9, (gy - 68) / 5), 0, 1); tepe = np.maximum(tepe, dg)
H = np.clip(np.minimum(np.minimum(np.minimum(du - 1.8, bd - 1.5), (N - gy) * .8 - .6), edt(~(plz | BAH)) / P - 1.4) * .62, 0, 1) * np.clip(tepe, 0, 1.2) * (1.4 + 3.0 * gur); H1 = H[K * P + 2:(K + N) * P:P, K * P + 2:(K + N) * P:P]; H1 = np.floor(H1 / .5) * .5; H1[H1 < .5] = 0
for j, i in np.argwhere(H1 > 0): E[j * 2:j * 2 + 2, i * 2:i * 2 + 2] = 1
NOK = {}
def arali(x, z, a): k = (int(x // 5), int(z // 5)); return not any(math.dist((x, z), q) < a for u in (-1, 0, 1) for w in (-1, 0, 1) for q in NOK.get((k[0] + u, k[1] + w), ()))
def ekle(x, z): NOK.setdefault((int(x // 5), int(z // 5)), []).append((x, z))
for _ in range(9000):
    x, z = r.uniform(-17, N + 17), r.uniform(-20, N + 9); i, j = int((z + K) * P), int((x + K) * P); ic = 1.5 < x < N - 1.5 and 1.5 < z < N - 1.5
    if yolm[i, j] or du[i, j] < 1.5: continue
    if not ic:
        if arali(x, z, 2.6): ekle(x, z); YUK.append([r.choice(('tree_8', 'tree_9', 'tree_8', 'tree_5')), round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.95, 1.4), 2), 0.0])
        continue
    orman = 58.5 < z < 76 and not 98 < x < 122 or tepe[i, j] > .3 or z < 20
    if plz[i, j] or BAH[i, j] or bd[i, j] < 1.4 or DOLU[alan(x - 1.3, z - 1.3, x + 1.3, z + 1.3)].any() or not arali(x, z, 2.3 if orman else 4.8) or not orman and r.random() < .6 or 28 < z < 57 and 13 < x < 112 and r.random() < .6: continue
    ekle(x, z); h = H1[int(z), int(x)]; q = [round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.9, 1.3), 2)]
    if h > 0: YUK.append([r.choice(('tree_8', 'tree_9', 'tree_8'))] + q + [float(h)])
    else: NODES.append(['tree', r.choice(('tree_8', 'tree_9', 'tree_5') if orman else ('tree_1', 'tree_3', 'tree_0', 'tree_5'))] + q + [6]); kapat(x - .25, z - .25, x + .25, z + .25)
print('yer', len(YER), 'lamba', len(LAM), 'agac', len(NODES), 'yuk', len(YUK))
C = np.zeros((S, S, 3)); C[:] = (.235, .285, .135); C[gur > .56] = (.275, .300, .150); ig = (D_(2, 58, N - 2, 77) | (tepe > .35)) & (gur + gr2 * .4 > .45); C[ig] = (.255, .225, .130)
C[BAH] = (.225, .330, .140); C[BAH & (((gx - 39) % 14 < .5) | ((gy - 41.5) % 7 < .5))] = (.33, .36, .20); C[pat] = (.42, .34, .22); kld = ras(cizgi([(p, w + .7) for t, w, p in YOL if t == 't'])) & ~plz & ~pat; C[kld & ~tas] = (.38, .37, .33); C[tas] = (.47, .455, .42); C[MEY] = (.49, .475, .44); C[KUR] = (.50, .49, .46)
C[KUR & (((gx % 3) < .22) | ((gy % 3) < .22))] = (.42, .41, .385); C[KUR & (gr2 > .7)] = (.40, .38, .34)
Image.fromarray((np.clip(C, 0, 1) * 255).astype('u1')).save(KOK + '/varliklar/sanat_zemin.png')
def acikla(k0, E):
    A = np.zeros((R2, R2), bool); G = E > 0; G2 = G.copy(); G2[1:] |= G[:-1]; G2[:-1] |= G[1:]; G2[:, 1:] |= G[:, :-1]; G2[:, :-1] |= G[:, 1:]; q = deque([k0]); A[k0] = 1
    while q:
        j, i = q.popleft()
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if 0 <= j + a < R2 and 0 <= i + b < R2 and not A[j + a, i + b] and not G2[j + a, i + b]: A[j + a, i + b] = 1; q.append((j + a, i + b))
    return A
A = acikla((int(122 * 2), int(60 * 2)), E); print('ulasilan', round(A.mean(), 3))
for a, (x, z) in ADLAR.items():
    if a not in ('x', 'kanat') and not A[int((z + .4) * 2):int((z + 3) * 2), int((x - 2) * 2):int((x + 2) * 2)].any(): print('ULASILMAZ', a, x, z)
W = lambda f: '%s/veri/%s' % (KOK, f)
lj = json.load(open(W('lambalar.json'))); lj['panematikos'] = LAM; json.dump(lj, open(W('lambalar.json'), 'w'), separators=(',', ':'), ensure_ascii=False)
AR = [[62.4, 122, .05, 0, 111, [.42, .35, .23]], [72, 106.4, 1.5, 1, 222, [.25, .33, .40]], [30, 117.2, 1.5, 0, 333, [.48, .23, .18]], [97.4, 110, .1, 1, 444, [.33, .38, .30]], [17, 92, .1, 0, 555, [.54, .51, .44]]]; TR = [[57.2, 121, .04, 822259], [70, 120.6, 1.45, 629237]]
sj = json.load(open(W('susler.json'))); sj['panematikos'] = {'y': [], 'a': AR, 't': TR}; json.dump(sj, open(W('susler.json'), 'w'), separators=(',', ':'))
ZT = np.zeros((N, N), 'u1'); sl = (slice(K * P + 2, (K + N) * P, P),) * 2; ZT[pat[sl]] = 3; ZT[(tas | plz)[sl]] = 2; zj = json.load(open(W('zemin.json'))); zj['panematikos'] = base64.b64encode(zlib.compress(ZT.tobytes(), 9)).decode(); json.dump(zj, open(W('zemin.json'), 'w'), separators=(',', ':'))
def sgn(x, z, a, l, w):
    for q in np.arange(-l, l, .4): xx, zz = x + math.sin(a) * q, z + math.cos(a) * q; kapat(xx - w, zz - w, xx + w, zz + w)
[sgn(c[0], c[1], c[2], 1.4, .6) for c in AR]; [sgn(c[0], c[1], c[2], 4.4, .8) for c in TR]
A = acikla((int(122 * 2), int(60 * 2)), E); print('arabalarla', round(A.mean(), 3)); IC0 = json.load(open(BD + '/panematikos_ic_eski.json')) + json.load(open(BD + '/korkuteli_ic_eski.json'))
def sec(f): return json.loads(json.dumps(r.choice([b for b in IC0 if f(b)])))
def bosE(x, z, w=.4): return not (E > 0)[int((z - w) * 2):int((z + w) * 2) + 1, int((x - w) * 2):int((x + w) * 2) + 1].any()
AD2 = {'pmSan': ('Sanatoryum', lambda b: b['type'] == 'ofis', 0), 'pmKahve': ('Kahve', lambda b: b['nm'] == 'Çay Ocağı', 0), 'pmFirin': ('Fırın', lambda b: b['nm'] == 'Bakkal', 0), 'pmBekci': ('Bekçi Evi', lambda b: b['type'] == 'ev' and not b['nm'], 0)}; YIC = []
for ad, x, z, yon in BIN:
    if ad.startswith('yb_') or ad in ('pmYanik', 'pmKilise', 'pmSera', 'pmDegirmen', 'pmEvY'): continue
    nm, f, k = AD2.get(ad) or (None, AD2['pmBekci'][1], {'pmEv0': .9, 'pmEv1': -1.2, 'pmEv2': 0}[ad])
    for on in [1.0 + q * .2 for q in range(14)]:
        ux, uz = [(0, 1), (1, 0), 0, (-1, 0)][yon]; ex, ez = x + ux * on + (k if yon == 0 else 0), z + uz * on + (-k if yon == 1 else k if yon == 3 else 0)
        if A[int(ez * 2), int(ex * 2)] and bosE(ex, ez): b = sec(f); b.update(nm=nm, st=0, dx=round(ex - ux * .85, 2), dz=round(ez - uz * .85, 2), ex=round(ex, 2), ez=round(ez, 2)); YIC.append(b); DOLU[alan(ex - 1.2, ez - 1.2, ex + 1.2, ez + 1.2)] = True; break
    else: print('KAPI YOK', ad, x, z)
for n, b in enumerate(YIC): b['bi'] = n
json.dump(YIC, open(W('panematikos_ic.json'), 'w'), separators=(',', ':'), ensure_ascii=False); print('ic', len(YIC), [b['nm'] for b in YIC if b['nm']])
def yakin(x, z, w=.6, R=8):
    for q in range(0, int((R / .3) ** 2)):
        a, u = q * 2.4, .3 * math.sqrt(q); X, Z = x + math.cos(a) * u, z + math.sin(a) * u
        if 3 < X < N - 3 and 2 < Z < N - 3 and A[int(Z * 2), int(X * 2)] and bosE(X, Z, w) and not DOLU[alan(X - w, Z - w, X + w, Z + w)].any(): return round(X, 2), round(Z, 2)
    print('YER YOK', x, z); return x, z
# --- hikâyenin yerleri
KISI = {'u0': (42.4, 103.6, 0), 'u1': (65.6, 29.9, 0)}
UYU = [yakin(x, z, .35, 4) for x, z in ((42.8, 34.6), (48.6, 35.4), (52.0, 38.6), (57.4, 35.2), (65.0, 34.4), (70.6, 35.6), (75.0, 34.4), (79.6, 38.4), (46.2, 45.0), (54.2, 48.0), (67.6, 45.0), (74, 52.4), (64.6, 54.6), (87, 34.8), (94, 38.4), (98.6, 44.4), (32.6, 39.6), (24.4, 35.8))]
HED = dict(plak=[[54.0, 94.5], [78.6, 94.9], [87.4, 102.4]], deg=[112, 76.0], kogus=[100, 30.4], ip=[16.4, 34.0], sapel=[21, 32.6], ot=[90.8, 49.6], gen=[42.0, 30.0], meydan=[60.6, 101.2],
    gram=[[62.8, 32.1], [40.4, 40.7], [79.6, 41.1]], dosya=[[YAT[i][0], YAT[i][1] + 1.35] for i in (0, 5, 8, 11, 17)], uyu=UYU, kapi=[60, 57.4], merdiven=[60, 66])
print('dosya', HED['dosya']); kapat(41.2, 29.6, 42.8, 30.4)
IXY = [tuple(q) for k in HED for q in (HED[k] if isinstance(HED[k][0], list) else [HED[k]]) if k != 'uyu'] + [q[:2] for q in KISI.values()] + [(35, 103), (62.6, 101), (60, 122)]
for q in IXY:
    if not A[int((q[1] - 1.2) * 2):int((q[1] + 1.2) * 2) + 1, int((q[0] - 1.2) * 2):int((q[0] + 1.2) * 2) + 1].any(): print('IS YERI KAPALI', q)
ACIKTA = lambda x, z: all(math.dist((x, z), q) > 2.6 for q in IXY)
DEG = {"Su kuyusu": dict(h="Kuyudaki haydutları temizle, değirmenin kanadını kurtar.", a="Kuyunun başına silahlı adamlar yerleşti. Hem su değirmenle çekilir, onun da kanadı sarmaşığa takıldı. İkisini de halleder misin?", r="Kuyudan hâlâ su gelmiyor. Haydutlar gitsin, değirmen dönsün."),
    "Bahçe kapısı": dict(ok="Bu bahçe kapısının anahtarı. Yukarıda hastalar ayakta uyur. Ses çıkarma. Dr. Nevin gramofonla onları uyutuyordu, plakları kahveye, fırına, okula dağıttı."),
    "İlaç dolabı": dict(h="Köydeki 3 ilaç dolabından 3 ilaç kutusu topla, Dr. Nevin'e ver."),
    "Yanık koğuş": dict(h="Yanık 3. Koğuş'taki isimleri oku, dön.", a="Arşivin anahtarı bende. Ama önce doğudaki yanık koğuşa git. Kapıdaki isimleri oku. Sonra gel, bana ne düşündüğünü söyle.", r="Koğuş doğuda. Kapıdaki isimleri oku.", ok="Okudun demek. Yirmi üç isim."),
    "Elektrik": dict(a="Batı kanadının yanındaki jeneratör parçasız çalışmaz. Korkuteli'de Hasan Usta'dan aldığın parça işe yarar. Bir de iki bidon yakıt."),
    "Arşiv": dict(h="Kür terasındaki yataklardan 5 hasta dosyası topla.", a="Her yatağın ucunda bir dosya asılı. Hastalar hâlâ yataklarının başında uyuyor. Beş dosya getir. O kayıtlarda bir şey saklıyorlar."),
    "Kaçış": dict(t='bayrak', b='pn_gece', h="Şapelin çanıyla topla ya da köyü savun.", r="Daha bitmedi!", ok="Bitti. Bu gece kimse kilitli bir kapının arkasında yanmadı.", done="O geceyi unutmam.")}
for ek in ('', 'yeni/'):
    npc = json.load(open(os.path.join(BD, '..', 'veri', ek + 'panematikos_npc.json')))
    for n in npc:
        x, z = yakin(*KISI[n['id']][:2], .35, 4); n.update(x=x, z=z, yaw=KISI[n['id']][2])
        for q in n['gor']: q.update(DEG.get(q['n'], {}))
    open(W(ek + 'panematikos_npc.json'), 'w').write(json.dumps(npc, ensure_ascii=False))
json.dump([{'id': 'pusu0', 'bayrak': 'pnPusu', 'ad': 'Haydut Pususu', 'lv': 3, 'yer': [[*yakin(x, z, .4, 5), s] for x, z, s in ((60, 100.6, 0), (66.2, 99.6, 0), (64.4, 95.2, 1), (69.4, 102.6, 1))]}], open(W('panematikos_kamplar.json'), 'w'), ensure_ascii=False)
YG = json.load(open(BD + '/panematikos_yagma_eski.json')); yerler = []
OZ = [q for q in YG['yerler'] if q.get('cont')]; OY = {'Bekçi Evi': [(91.6, 117.0)], 'İlaç Dolabı': [(48.6, 95.0), (100.6, 101.6), (20, 101.4)], 'Yağmacı Kasası': [(66.6, 95.4), (68.4, 97.0), (109, 78.4), (26.0, 38.2)], 'Arşiv Rafı': []}
for q in OZ:
    if OY[q['name']]: q = dict(q); q['x'], q['z'] = yakin(*OY[q['name']].pop(0), .6, 7); yerler.append(q); koy('adKasa', q['x'], q['z'], 0, .9, .8); print(q['name'], q['x'], q['z'], end=' ')
def kay(kind): return next(dict(q) for q in YG['yerler'] if q['kind'] == kind and not q.get('cont'))
for c in AR: q = kay('car'); q.update(x=round(c[0] - math.sin(c[2]) * 1.7, 2), z=round(c[1] - math.cos(c[2]) * 1.7, 2)); yerler.append(q)
for c in TR: q = kay('truck'); q.update(x=round(c[0] - math.sin(c[2]) * 4.5, 2), z=round(c[1] - math.cos(c[2]) * 4.5, 2), ek={'yakit': 1}); yerler.append(q)
for kind, n, m in (('crate', 26, 'adKasa'), ('dumpster', 9, 'adKonteyner')):
    for t in range(9000):
        if sum(q['kind'] == kind and not q.get('cont') for q in yerler) >= n: break
        x, z = r.uniform(5, N - 5), r.uniform(30, N - 6); i, j = int((z + K) * P), int((x + K) * P)
        if ACIKTA(x, z) and A[int(z * 2), int(x * 2)] and bosE(x, z, .7) and uygun(x, z, .7) and du[i, j] < 9 and (z > 76 or kind == 'crate' and r.random() < .15) and all(math.dist((x, z), (p['x'], p['z'])) > 6.5 for p in yerler): e = kay(kind); e.update(x=round(x, 2), z=round(z, 2)); yerler.append(e); koy(m, x, z, r.choice((0, 0, .3, -.4)), .9 if kind == 'crate' else 1.6, .8)
YG['yerler'] = yerler; json.dump(YG, open(W('panematikos_yagma.json'), 'w'), separators=(',', ':'), ensure_ascii=False)
ESK = json.load(open(BD + '/korkuteli_eski.json')); PIC = []
for p in ESK['pickups'][::3]:
    for t in range(60):
        x, z = r.uniform(3, N - 3), r.uniform(30, N - 4); i, j = int((z + K) * P), int((x + K) * P)
        if ACIKTA(x, z) and A[int(z * 2), int(x * 2)] and bosE(x, z, .3) and not yolm[i, j] and not DOLU[i, j] and not plz[i, j]: PIC.append([p[0], p[1], round(x, 2), round(z, 2), p[4], p[5]]); break
for t, m, n in (('rock', 'rock_0', 60), ('scrap', 'scrap', 34)):
    ck = ESK['ornek'][t]
    for _ in range(n):
        for tt in range(80):
            x, z = r.uniform(4, N - 4), r.uniform(58, N - 5); i, j = int((z + K) * P), int((x + K) * P)
            if ACIKTA(x, z) and A[int(z * 2), int(x * 2)] and bosE(x, z, .8) and not plz[i, j] and du[i, j] > 1.2 and not DOLU[i, j]: NODES.append([t, m, round(x, 2), round(z, 2), round(r.random() * 6, 2), ck[5], ck[6]]); kapat(x - .3, z - .3, x + .3, z + .3); break
A = acikla((int(122 * 2), int(60 * 2)), E); print('\ntoplanan', len(PIC), 'sandik', len(yerler), 'dugum', len(NODES), 'son', round(A.mean(), 3))
for q in yerler + [dict(x=a, z=b, name='uyu') for a, b in UYU] + [dict(x=a, z=b, name='is') for a, b in IXY]:
    if not A[int((q['z'] - 1.4) * 2):int((q['z'] + 1.4) * 2) + 1, int((q['x'] - 1.4) * 2):int((q['x'] + 1.4) * 2) + 1].any(): print('KAPANDI', q['name'], q['x'], q['z'])
E3 = E.copy(); E3[int(56.6 * 2):int(58.2 * 2), int(57.6 * 2):int(62.4 * 2)] = 1; A3 = acikla((int(122 * 2), int(60 * 2)), E3); BA = A3[int(30 * 2):int(56 * 2), int(32 * 2):int(110 * 2)]; print('kapi kapaliyken bahce', BA.sum())
# --- yürüme alanları: şapel, meydan
import heapq
E2 = E[:N * 2, :N * 2]; bosh = (E2.reshape(N, 2, N, 2).max((1, 3)) == 0); dar = edt(E2 == 0).reshape(N, 2, N, 2).min((1, 3)); Y8 = [(1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1), (1, -1)]; alanlar = []
for hx, hz in (HED['sapel'], HED['meydan']):
    dd_ = np.full((N, N), 1e9); yon = np.full((N, N), 255, 'u1'); s0 = min(((j, i) for j in range(int(hz) - 4, int(hz) + 5) for i in range(int(hx) - 4, int(hx) + 5) if bosh[j, i]), key=lambda q: math.dist(q, (hz, hx))); dd_[s0] = 0; yon[s0] = 8; h = [(0, *s0)]
    while h:
        d0, j, i = heapq.heappop(h)
        if d0 > dd_[j, i]: continue
        for k_, (a, b) in enumerate(Y8):
            jj, ii = j + b, i + a
            if not (0 <= jj < N and 0 <= ii < N) or not bosh[jj, ii] or (a and b and not (bosh[j, ii] and bosh[jj, i])): continue
            m = d0 + math.hypot(a, b) + (0 if ZT[jj, ii] else .8) + (4 if dar[jj, ii] < 1.9 else 0)
            if m < dd_[jj, ii] - 1e-6: dd_[jj, ii] = m; yon[jj, ii] = (k_ + 4) % 8; heapq.heappush(h, (m, jj, ii))
    _, (Jn, In) = edt(yon == 255, return_indices=True)
    for j, i in np.argwhere(yon == 255): a, b = In[j, i] - i, Jn[j, i] - j; yon[j, i] = int(round(math.atan2(b, a) / (math.pi / 4))) % 8
    alanlar.append(yon); print('hedef', s0, 'ulasan', round(float((dd_ < 1e8).mean()), 3), [round(float(dd_[int(b), int(a)])) for a, b in UYU])
np.stack(alanlar).tofile(W('panematikos_yol.bin'))
CAL, OT = [], bytearray()
for t in range(4200):
    x, z = r.uniform(2, N - 2), r.uniform(2, N - 2); i, j = int((z + K) * P), int((x + K) * P)
    if yolm[i, j] or DOLU[i, j] or plz[i, j] or H1[int(z), int(x)] > 0: continue
    if t < 520 and A[int(z * 2), int(x * 2)]: CAL.append([round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.75, 1.25), 2), round(r.uniform(.88, 1.06), 2), r.randrange(3)])
    elif t >= 520: OT += int(x * 100).to_bytes(2, 'little') + int(z * 100).to_bytes(2, 'little') + bytes([r.randrange(70, 190), r.randrange(110, 180), r.randrange(3), 0])
json.dump(CAL, open(W('cali/panematikos.json'), 'w'), separators=(',', ':')); open(W('ot/panematikos.bin'), 'wb').write(OT)
d = dict(seed=30901938, key=3, N=N, R2=R2, pc=dict(x=60, z=123), start=dict(x=60, z=122), crate=None, sun=[0.4148699, -0.8297398, -0.3733829], nodes=NODES, pickups=PIC, deco=[], signs=[], fires=[], boats=[], pond={}, varil=[], dalga=[], yer=YER, yuk=YUK, adlar=ADLAR, cam=CAM_, yaprak=YAP_, hed=HED)
json.dump(d, open(W('panematikos.json'), 'w'), separators=(',', ':'), ensure_ascii=False, default=float); E.tofile(W('panematikos_engel.bin')); np.zeros((R2, R2), 'u1').tofile(W('panematikos_deniz.bin')); (H1 * 2).astype('u1').tofile(W('panematikos_yukselti.bin'))
