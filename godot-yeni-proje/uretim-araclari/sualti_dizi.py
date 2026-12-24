"""Su altı bölümünün yerleşimi ve pişmiş ışığı (sualti_arazi.py çağırır)"""
import json, math
import numpy as np, cv2
from PIL import Image
SARI, YES, KIR, MAV, CAM, MOR = (1.5, 1.02, .5), (.5, 1.2, .86), (1.7, .34, .18), (.4, .8, 1.), (.35, 1.15, 1.3), (.95, .5, 1.45)


def yaz(A, yer, tav, K):
    rng = np.random.default_rng(4); N, I = [], []; nh, nw = A.shape; r2 = lambda v: round(float(v), 2)
    def e(ad, x, d, z=0., yaw=0., s=1., don=0.): N.append([ad, r2(x), r2(-d), r2(z), r2(yaw), r2(s), r2(don)])
    def z(ad, x, d, *a, **k): y = max(yer(x + q, d) for q in (-.2, .2)); e(ad, x, y, *a, **k); return y
    def i(x, d, r, c, g=1.): I.append([x, d, r] + [q * g for q in c])
    # --- 1 batık tekne, çayır, nefeslik
    z('tkTekne', 9.4, 9, -1.6, 1.45, 1, -.16); z('suCapa', 17.6, 10, -1.4, 1.5); z('tkSandik', 13.9, 9, -1.0, .3); z('suAmfora0', 21.4, 10, -1.7); z('suAmfora1', 39.4, 12, -1.6, 1.2)
    y = z('nfNefes', 31, 12, -.5); i(31, y - 2.3, 8.5, SARI, .8); z('suVaril', 35, 12, -1.9)
    # --- 2 uçurum, gizli oyuk
    z('tkSandik', 38.4, 23.4, -.7, .2); z('suAmfora0', 41, 23.4, -1.8); i(39.5, 23.2, 5, MAV, .9); z('mrMercan0', 37.4, 23.4, -1.2); i(37.4, 23.8, 3.4, CAM, .9)
    # --- şilep
    e('gmBurun', 56.6, 33.3, -4.3, .06, 1, -.05); e('gmKic', 71.8, 33.05, 0, 0)
    for x in (74.8, 82, 85.4): i(x, 29.9, 6.5, SARI, 1.15)
    i(69.5, 31.5, 5, SARI, .5); z('suAg', 63.4, 30, -.9, .1); z('suVaril', 70.2, 30, -1.6)
    # --- 3 kafes mağarası (sağdan sola)
    for x, ac in ((99.4, 0), (89.6, 0), (77.6, 1), (68.6, 0), (62.4, 1), (54.6, 0)): y = z('suKafesA' if ac else 'suKafes', x, 47, -2.0, (.08, -.1, .05)[int(x) % 3], 1.25); i(x, y - 3.0, 5.2, KIR if ac else YES, .85)
    for x in (94.4, 84, 73, 58, 48): y = z('suLamba', x, 47, -1.5, 0, 1.2); i(x, y - 2.9, 11.5, YES, 1.15)
    y = z('pnPanel', 65.4, 47, -1.7); i(65.4, y - 1.4, 4, YES, .8); y = z('nfKapsul', 41.2, 47, -.5); i(41.2, y - 2.7, 9, (.8, 1.35, 1.0), 1.15); z('suVaril', 87, 47, -1.8); z('suVaril', 51.4, 47, -1.9, 1.)
    e('suAg', 80.6, tav(80.6, 46) + 2.4, -1.4); e('suAg', 56.4, tav(56.4, 48) + 2.2, -2.2, .1)
    # --- 4 boru salonu
    for k in range(12):
        x = 34.4 + k * 4; e('brBoru', x, 60.4 + .0, -3.0); e('brIncE', x, 61.6, -3.2)
        if k % 2: e('brIncE', x, 66.9, -3.0)
    for q, x in enumerate((42, 50, 59.6, 70)): y = z('brVana%d' % (5 + q), x, 64, -1.5, 0, 1.25 if q == 2 else 1.1); i(x, y - 3.0, 4.4, KIR if q == 2 else YES, .8)
    for x in (37.6, 46, 55, 65, 75.6): y = tav(x, 63); e('tkFener' if 0 else 'suLamba', x, y + .2, -1.8, 0, 1.1, math.pi); i(x, y + 2.7, 12, YES, 1.1)
    for x in (46, 55, 65): e('brGosterge', x + 1, 60.5, -2.4, 0, 1.6)
    z('tkSandik', 22, 66, -.8, -.2); i(23, 66.6, 5, MAV, .9); z('mrMercan1', 21, 66, -1.1, 0, 1.3); i(21, 67, 4, MOR, .8); z('suVaril', 79.4, 64, -1.8)
    # --- 5 parlayan bahçe ve kapak
    for x, q, s in ((86.6, 0, 1.2), (90, 1, 1.4), (94, 2, 1.3), (97, 0, 1.0), (99.6, 1, 1.5), (102.2, 0, 1.2), (105, 2, 1.7), (108, 1, 1.4), (124.4, 0, 1.5)):
        y = z('mrMercan%d' % q, x, 69, -1.4 - .5 * (int(x) % 2), .2, s); i(x, y - .9 * s, 5.2 * s ** .5, (CAM, MOR, YES)[q], .85)
    z('tkSandik', 100.6, 68, -.6, .2)
    y = yer(116.4, 70); e('kpKapi', 116.4, y, -2.2); i(111.4, y - 4.6, 8, KIR, 1.0); i(121.4, y - 4.6, 8, KIR, 1.0); i(116.4, y - 3, 8, (1., 1.05, .85), .8); KP = [116.4, r2(-y)]
    for x, d, r, c in ((97.6, 65, 12, CAM), (108, 64, 13, MOR), (31, 58, 13, MAV), (95, 40, 11, MAV), (30.6, 49, 9, YES), (24, 66, 8, MOR), (89, 68, 9, CAM)): i(x, d, r, c, .45)      # mağara boşluğunun kendi ışığı
    # hava bacaları
    BA = []
    for x, d in ((22.6, 10), (40.6, 13), (50.2, 26), (60.6, 30), (91, 30), (97, 47), (81.4, 46), (70.6, 47), (52.4, 47), (30.6, 64), (45.8, 64), (54.4, 64), (66, 64), (84.6, 66), (95.4, 70), (107, 72)): y = z('suBaca', x, d, -.5); BA.append([x, r2(-y)]); i(x, y - .8, 3.6, MAV, .9)
    # --- serbest dekor
    dolu = [(q[1], q[2], dict(gmKic=0, gmBurun=0, kpKapi=6, tkTekne=3, nfNefes=2.4, nfKapsul=2.4, suKafes=1.8, suKafesA=1.8, pnPanel=1.3, tkSandik=1.2, suBaca=1.0).get(q[0], .9)) for q in N]
    bos = lambda x, y: all(abs(x - a) > c or abs(y - b) > 3 for a, b, c in dolu)
    KAT = ((0, 44, 5, 1), (44.6, 71, 20, 2), (92, 99, 30, 2), (34, 103, 46.6, 3), (20, 85, 63.8, 4), (85, 126, 68.5, 5))
    for x0, x1, d0, k in KAT:
        n = int((x1 - x0) * {1: 9, 2: 3, 3: 2.6, 4: 2.2, 5: 5}[k])
        for _ in range(n):
            x = rng.uniform(x0 + .3, x1 - .3); d = d0 if k > 1 else 3; j = int((d + 2) * 4); q = rng.random()
            if not A[j, int(x * 4)]: continue
            y = yer(x, d); on = q > .955; zz = rng.uniform(.45, .8) if on else -rng.uniform(.9, 5.5 if k < 3 else 2.6) 
            if not on and zz > -2.6 and not bos(x, -y): continue
            yy = y - max(0, -zz - 1.2) * .30 if not on else y
            s = rng.uniform(.55, .75) if on else rng.uniform(.8, 1.25); yaw = rng.uniform(0, 6.28); t = rng.random()
            if k == 1: ad = 'suCayir%d' % rng.integers(3) if t < .80 or on else ['suYelpaze0', 'suSunger0', 'suMidye', 'saKaya0', 'saKaya1', 'ysUzun0'][rng.integers(6)]
            elif k == 2: ad = ['suCayir0', 'suYelpaze0', 'suYelpaze1', 'suSunger0', 'suSunger1', 'saYosun0', 'saYosun1', 'saKaya0', 'saKaya1', 'ysUzun0', 'ysUzun1', 'suMidye'][rng.integers(12)]
            elif k in (3, 4): ad = ['saYosun0', 'saYosun1', 'suSunger1', 'saKaya0', 'saKaya1', 'suMidye', 'suYelpaze1'][rng.integers(7)]
            else: ad = ['suYelpaze0', 'suYelpaze1', 'suSunger0', 'suSunger1', 'saYosun0', 'mrMercan0', 'mrMercan1', 'mrMercan2', 'saKaya1', 'suMidye'][rng.integers(10)]
            if on and not ('Cayir' in ad or 'Midye' in ad): continue
            if 'Yelpaze' in ad or 'mrM' in ad: yaw = rng.uniform(-.5, .5); s *= 1.35
            if 'ysUzun' in ad: zz = min(zz, -2.2); yaw = rng.uniform(-.4, .4)
            e(ad, x, yy + .05, zz, yaw, s)
    for x, q, zz, s in ((3, 2, -3, 1), (15.4, 1, -3.4, 1), (25, 2, -4, 1), (26.4, 1, -3.6, 1), (37, 2, -3.6, .9), (42.6, 1, -3.0, .9), (54, 2, -3.4, 1), (55.2, 1, -3.0, 1.1), (90.8, 0, -3.2, 1.2), (97.6, 2, -3, 1)): y = yer(x, 5 if x < 44 else 28); e('ysUzun%d' % q, x, y - .3, zz, .1, s)
    for x, d, zz, s, q in ((14, 13, -9, .8, 0), (27, 15, -11, 1.0, 1), (48, 27, -8, .9, 0), (61, 33, -11, 1.1, 1), (66, 33.5, -9, .8, 0), (94, 33, -8, 1.0, 1), (99, 30, -7, .9, 0)): e('saSutun%d' % q, x, d + 1, zz, x, s)
    # --- kablo
    P = []
    def kb(p):
        for (x0, d0, s0), (x1, d1, s1) in zip(p[:-1], p[1:]):
            n = max(2, int(max(abs(x1 - x0), abs(d1 - d0)) * 4))
            for t in np.linspace(0, 1, n, endpoint=False):
                x, d = x0 + (x1 - x0) * t, d0 + (d1 - d0) * t; P.append((x, yer(x, d - 2.4) - .12 if s0 and s1 else d))
    kb([(4, 11, 1), (42.6, 16.6, 1), (45.2, 18.5, 0), (46.6, 24.2, 0), (48, 24.6, 1), (49.8, 26.4, 0), (51.4, 28, 1), (53.4, 30, 0), (54.6, 32.2, 1), (71.4, 33, 1), (91.6, 33, 1), (93.8, 34, 0), (95, 40, 0), (96.4, 47, 0), (95.4, 50.6, 1), (35.4, 52, 1), (32.4, 52.6, 0), (30.8, 57, 0), (30.4, 65, 0), (32, 68.4, 1), (81, 69, 1), (90, 73.4, 1), (96.4, 74.2, 1), (98.4, 72.2, 0), (99.4, 71.9, 1), (102.4, 72, 1), (104.6, 74.6, 0), (105.8, 76.6, 1), (110.4, 77, 1)])
    P = np.array(P); k = np.ones(13) / 13; pp = np.pad(P, ((6, 6), (0, 0)), 'edge'); P = np.stack([np.convolve(pp[:, q], k, 'valid') for q in (0, 1)], 1); o = [P[0]]
    for q in P:
        if np.hypot(*(q - o[-1])) >= .98: o.append(q)
    KA = [[r2(x), r2(-d)] for x, d in o]
    # --- canlılar
    BL = [[x, -d, zz, (q if int(x) % 3 else 2), n] for x, d, zz, q, n in ((19, 7.5, -1.6, 0, 20), (30, 9.6, -2.2, 1, 12), (47, 12, -2.5, 0, 26), (52, 22, -1.8, 1, 14), (63, 24, -3, 0, 26), (72, 19, -4, 1, 18), (90, 26, -2, 0, 16), (89, 45.4, -1.6, 1, 10), (70, 45.6, -1.8, 0, 14), (47, 46, -1.6, 1, 10), (38, 63.6, -1.5, 0, 14), (72, 63.4, -1.6, 1, 12), (100, 66, -2, 1, 16), (110, 66, -2.4, 0, 22))]
    AN = [[x, -d, zz] for x, d, zz in ((36, 7, -2.4), (45.6, 12, -1.5), (47.5, 19, -2.2), (55, 20, -3), (68, 15, -2.4), (80, 12, -3), (94.4, 35.6, -1.3), (96.4, 39, -1.6), (93.8, 43, -1.8), (100.4, 45, -1.4), (76, 45, -1.6), (60, 44.6, -1.4), (29.4, 50, -1.2), (31, 54.6, -1.5), (28.8, 59, -1.3), (40, 62.6, -1.4), (88, 69.6, -1.3), (103.6, 64, -1.6), (109, 62.6, -2), (122.6, 66, -1.6))]
    VT = []
    YG = [[x, -yer(x, d), zz] for x, d, zz in ((19.6, 8, -.9), (26.4, 8, .3), (57.4, 30, -.8), (67, 30, .3), (75.4, 46.5, -.9), (44.6, 46.5, .3), (35, 64, -.8), (106.4, 70, -.8))]
    # zombiler: x, d, tür (0 yürüyen, 1 kumdan çıkan, 2 ağır), bölüm
    ZM = [[x, -yer(x, d), t] for x, d, t in ((24.4, 9, 0), (37.6, 9, 0), (49.8, 26, 0), (59.6, 30, 1), (66.4, 30, 0), (77.6, 31, 0), (83.6, 31.4, 0), (89.4, 47, 0), (82.6, 46, 1), (75.4, 46, 0), (59.4, 47, 0), (56.6, 47, 1), (46.4, 47, 2), (37.6, 64, 0), (47.2, 64, 1), (56, 64, 0), (67.6, 64, 0), (77, 64, 2), (92.6, 70, 0), (95.6, 70, 1), (106.4, 72, 0), (109.4, 72, 1), (112, 72, 0))]
    SN = [[38.4, -yer(38.4, 23.4), [["bandaj", 2], ["konserve", 2]]], [22, -yer(22, 66), [["demir", 4], ["disli", 1]]], [100.6, -yer(100.6, 68), [["ilkYardim", 1], ["celik", 1]]]]
    V7 = [59.6, r2(-yer(59.6, 64))]
    json.dump(dict(nesne=N, kablo=KA, baca=BA, balik=BL, ana=AN, vatoz=VT, yengec=YG, zombi=ZM, sandik=SN, kapak=KP, vana=V7, nefes=[[31, r2(-yer(31, 12))], [41.2, r2(-yer(41.2, 47))]], panel=[65.4, r2(-yer(65.4, 47))], olu=[87.6, -33.0], tekne=[9.4, r2(-yer(9.4, 9))],
                   isik=[[r2(q) for q in l] for l in I]), open(K + '/sualti.json', 'w'), separators=(',', ':'))
    # zemin yüksekliği oyunda maskeden okunur
    Image.fromarray(A * 255).save(K + '/sualti_yer.png')
    # --- ışık haritası: 4 px/m, kaya gölge yapar
    B = np.zeros((nh, nw, 3), 'f4'); Af = A.astype('f4')
    for l in I:
        cx, cy, r = l[0] * 4, (l[1] + 2) * 4, l[2] * 4; x0, x1, y0, y1 = int(max(0, cx - r)), int(min(nw, cx + r + 1)), int(max(0, cy - r)), int(min(nh, cy + r + 1)); yy, xx = np.mgrid[y0:y1, x0:x1].astype('f4'); u = np.clip(1 - np.hypot(xx - cx, yy - cy) / r, 0, 1); g = np.ones_like(u); n = int(r * 1.5); kap = np.zeros_like(u)
        for t in np.linspace(0, 1, n): px = np.clip((cx + (xx - cx) * t).astype(int), 0, nw - 1); py = np.clip((cy + (yy - cy) * t).astype(int), 0, nh - 1); kap += (1 - Af[py, px]) * (r / n)
        g = np.clip(1 - np.maximum(0, kap - 1.5) / 3.5, 0, 1); B[y0:y1, x0:x1] += (u * u * g)[..., None] * np.array(l[3:], 'f4')
    B = cv2.GaussianBlur(B, (0, 0), .9)
    # gök ışığı: yüzeyden suyun içinde yayılan yol uzunluğu
    d = np.full((nh, nw), 1e9, 'f4'); d[:8, :] = 0
    for _ in range(14):
        for s in (1, -1):
            for j in (range(1, nh) if s == 1 else range(nh - 2, -1, -1)):
                p = d[j - s] + np.where(A[j] > 0, .25, 1.6); p = np.minimum(p, np.minimum(np.roll(d[j - s], 1), np.roll(d[j - s], -1)) + np.where(A[j] > 0, .36, 2.)); d[j] = np.minimum(d[j], p)
                c = np.where(A[j] > 0, .25, 1.6)
                for q in range(6): d[j] = np.minimum(d[j], np.minimum(np.roll(d[j], 1), np.roll(d[j], -1)) + c)
    g = np.exp(-np.maximum(d - 2, 0) / 21.); g = cv2.GaussianBlur(g, (0, 0), 1.5)
    Image.fromarray((np.dstack([np.sqrt(np.clip(B / 2.4, 0, 1)), g]) * 255).astype('u1'), 'RGBA').save(K + '/sualti_isik.png'); print(len(N), 'nesne', len(I), 'ışık', len(KA), 'kablo')
