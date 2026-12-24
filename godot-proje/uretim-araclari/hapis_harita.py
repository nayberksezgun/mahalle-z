#!/usr/bin/env python3
"""Hapishane burnu -> veri/hapishane*.json/.bin + varliklar/hapis_zemin.png. İç odalar eski haritadan (hapis_ayikla.gd). Kullanım: python3 hapis_harita.py [proje kökü]"""
import json, math, random, sys, base64, zlib, os
import numpy as np
from PIL import Image, ImageDraw
from collections import deque
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter as bul
KOK = sys.argv[1] if len(sys.argv) > 1 else '..'; BD = os.path.dirname(os.path.abspath(__file__))
N = 172; R2 = N * 2; K = 24; P = 4; S = (N + 2 * K) * P; r = random.Random(77)
YER, NODES, YUK, ADLAR, LAM = [], [], [], {}, []
SIP = np.zeros((R2, R2), 'u1')      # siper: ışıldak ışığını keser
T = lambda p: [((x + K) * P, (y + K) * P) for x, y in p]
def egri(p, n=8):
    q = [p[0], *p, p[-1]]; o = []
    for a, b, c, d in zip(q, q[1:], q[2:], q[3:]):
        for i in range(n): t = i / n; o.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
    return o + [p[-1]]
def ras(ciz): im = Image.new('L', (S, S)); d = ImageDraw.Draw(im); ciz(d); return np.asarray(im).astype(bool)
def cizgi(L):
    def f(d):
        for p, w in L: q = T(p); w = w * P; d.line(q, fill=1, width=round(w), joint='curve'); [d.ellipse((a - w / 2, b - w / 2, a + w / 2, b + w / 2), fill=1) for a, b in q]
    return f
gx, gy = np.meshgrid((np.arange(S) + .5) / P - K, (np.arange(S) + .5) / P - K)
gur = bul(np.random.default_rng(41).random((S, S)), 9); gur = (gur - gur.min()) / np.ptp(gur); gr2 = bul(np.random.default_rng(8).random((S, S)), 3); gr2 = (gr2 - gr2.min()) / np.ptp(gr2)
D_ = lambda x0, z0, x1, z1: (gx > x0) & (gx < x1) & (gy > z0) & (gy < z1)
# --- burun
KIYI = egri([(34, 44), (60, 38), (90, 40), (118, 37), (140, 44), (147, 66), (144, 90), (147, 112), (150, 126), (151, 142), (138, 147), (118, 145), (100, 149), (80, 148), (62, 151), (44, 147), (32, 138), (27, 120), (30, 100), (24, 84), (18, 66), (22, 50), (34, 44)])
kara = ras(lambda d: d.polygon(T(KIYI), fill=1)); kara = bul(kara.astype(float), 3) + (gur - .5) * .55 > .5; ana = gx > 165 + 5 * (gur - .5) * 2; kara |= ana
KOPRU = D_(147, 131.4, 168, 136.6); ISK = D_(84.4, 146, 87.6, 162); su = ~kara & ~KOPRU & ~ISK
YOL = [('t', 4.4, [(200, 134), (150, 134)]), ('t', 4.0, egri([(150, 134), (136, 134.6), (120, 136), (102, 134.4), (86, 134)])), ('t', 5.0, [(86, 134), (86, 112)]), ('t', 3.0, [(86, 134), (86, 148)]), ('p', 2.4, egri([(86, 134), (72, 137), (58, 135.6), (46, 132), (37, 127), (33, 114), (31, 98), (27, 82), (25.6, 68)]))]
asf = ras(cizgi([(p, w) for t, w, p in YOL if t == 't'])); pat = ras(cizgi([(p, w) for t, w, p in YOL if t == 'p'])) & ~asf; yolm = (asf | pat) & ~su; du = edt(~yolm) / P; ds = edt(su) / P
AVL = D_(50.6, 59, 121.4, 112); DIS = D_(40, 50, 132, 122) & ~AVL
E = np.zeros((R2, R2), np.uint8); DOLU = np.zeros((S, S), bool)
def alan(x0, y0, x1, y1): return slice(max(0, int((y0 + K) * P)), int((y1 + K) * P)), slice(max(0, int((x0 + K) * P)), int((x1 + K) * P))
def kapat(x0, z0, x1, z1): E[max(0, round(z0 * 2)):round(z1 * 2), max(0, round(x0 * 2)):round(x1 * 2)] = 1
def koy(ad, x, z, yaw=0.0, w=0, d=0, s=1.0, nm=None, sip=False):
    YER.append([ad, round(x, 2), round(z, 2), round(yaw, 3), s]); nm and ADLAR.__setitem__(nm, [round(x, 2), round(z, 2)])
    if w:
        w, d = max(w, .56), max(d, .56); kapat(x - w / 2, z - d / 2, x + w / 2, z + d / 2); DOLU[alan(x - w / 2, z - d / 2, x + w / 2, z + d / 2)] = True
        if sip: SIP[round((z - d / 2) * 2):round((z + d / 2) * 2), round((x - w / 2) * 2):round((x + w / 2) * 2)] = 1
def bina(ad, x, z, w, d, yon=0):
    x0, z0, x1, z1 = [(x - w / 2, z - d, x + w / 2, z), 0, 0, (x, z - w / 2, x + d, z + w / 2)][yon]; koy(ad, x, z, yon * math.pi / 2); kapat(x0, z0, x1, z1); DOLU[alan(x0, z0, x1, z1)] = True; ADLAR[ad] = [x, z]
# --- cezaevi: duvar, bloklar, avlu
bina('hpBBlok', 99.7, 75, 16, 12.2); bina('hpMutfak', 113, 78.3, 10.4, 15.6); bina('hpMudur', 108.6, 91.9, 20.2, 9.6, 3); bina('hpAtolye', 64, 105, 18.6, 11.2)
for i in range(18): koy('hpDuvar%d' % (0, 0, 1, 0, 2, 0)[i % 6], 52 + i * 4, 59.3, math.pi, 4, .6)
for i in range(7): koy('hpDuvar%d' % (0, 1, 0, 2, 0, 0, 1)[i], 53 + i * 4, 112, 0, 4, .6); koy('hpDuvar%d' % (0, 2, 0, 1, 0, 0, 2)[i], 119 - i * 4, 112, 0, 4, .6)
for i in range(13): koy('hpDuvar%d' % (0, 1, 0)[i % 3], 50.6, 61.4 + i * 4, -math.pi / 2, .6, 4); koy('hpDuvar%d' % (0, 0, 1)[i % 3], 121.4, 61.4 + i * 4, math.pi / 2, .6, 4)
koy('hpKapi', 86, 112.4, 0, nm='kapi'); kapat(79.4, 110, 81.8, 113.4); kapat(90.2, 110, 92.6, 113.4)
for x, z in ((50.6, 59.4), (121.4, 59.4), (50.6, 112), (121.4, 112)): koy('hpKule', x, z, 0 if z > 80 else math.pi, 3.2, 3.2)
ESK = np.fromfile(BD + '/hapishane_engel_eski.bin', 'u1').reshape(R2, R2)
ODA = ((54.5, 59.5, 69.5, 90.5), (71.5, 63.5, 90.5, 78.5), (71.5, 101.5, 80.5, 109.5), (91.5, 98.5, 106.5, 109))
for x0, z0, x1, z1 in ODA: s_ = slice(int(z0 * 2), int(z1 * 2)), slice(int(x0 * 2), int(x1 * 2)); E[s_] = ESK[s_]; DOLU[alan(x0, z0, x1, z1)] = True
koy('hpKutu', 104, 75.8, 0, 1.4, .7); koy('adKasa', 78, 83, .2, .9, .8); koy('adKasa', 102, 94, -.1, .9, .8)
koy('hpPota', 79.6, 91.6, math.pi / 2, .4, .4); koy('hpPota', 96.4, 91.6, -math.pi / 2, .4, .4)
for x, z, y in ((84, 85.2, 0), (92, 85.2, 0), (84, 98, math.pi), (76, 90, math.pi / 2), (76, 95, math.pi / 2)): koy('hpBank', x, z, y, *((1.8, .5) if y in (0, math.pi) else (.5, 1.8)))
for x, z in ((72.6, 82), (75, 84.2)): koy('hpHalter', x, z, .4, 1.6, .6)
for x, z, y in ((94, 81, .5), (83, 106, 1.2), (74.6, 98, 0)): koy('clVaril', x, z, y, 1.2, 1.2)
koy('sh_moloz1', 90, 103, 0); koy('sh_moloz0', 77, 87, 1); koy('adKonteyner', 105.6, 80.2, 0, 1.6, .9); koy('clYikik0', 76, 111, 0) if False else None
# --- dış tel, nöbet kuleleri
for x in range(41, 132, 2):
    koy('hpTel', x, 50, 0, 2, .3)
    if not 80 < x < 92: koy('hpTel', x, 122, 0, 2, .3)
for z in range(51, 122, 2): koy('hpTel', 40, z, math.pi / 2, .3, 2); koy('hpTel', 132, z, math.pi / 2, .3, 2)
KUL = [[130, 124.4], [108, 124.4], [64, 124.4], [42, 124.4]]
for i, (x, z) in enumerate(KUL): koy('hpKule', x, z, 0, 3.4, 3.4, nm='kule%d' % i)
[koy('hpKule', x, z, math.pi, 3.4, 3.4) for x, z in ((40, 48.4), (132, 48.4))]; koy('hpNizam', 97, 128.4, 0, 6.0, .1); kapat(94, 124.6, 100, 128.4); DOLU[alan(94, 124.6, 100, 128.4)] = True; SIP[249:257, 188:200] = 1; ADLAR['nizam'] = [97, 128.4]
for x, z, y in ((79.4, 125.6, 0), (92.6, 125.6, 0)): koy('hpTorba', x, z, y, 2.1, .5)
koy('hpKutu', 36.4, 121.6, 0, 1.4, .7, nm='kutu'); koy('hpBariyer', 151.4, 137.0, math.pi / 2 + .9, .7, .7)
for i in range(5): koy('hpKopru', 149 + i * 4, 134)
kapat(147, 131, 168, 131.6); kapat(147, 136.4, 168, 137)
for i in range(4): koy('hpIskele', 86, 148 + i * 4)
koy('hpBot', 81.6, 156.4, 0, nm='bot'); koy('adSandal0', 90.4, 158.6, .2, nm='sandal'); koy('hpFener', 25.4, 62, 0, 7.4, 5.4, nm='fener')
# --- siperler: ışıktan saklanılan yerler
SPR = [('hpKaya0', 144.6, 129.6), ('hpTorba', 140.4, 137.6), ('adKonteyner', 136, 131.2), ('hpKaya1', 131.4, 138.6), ('hpTorba', 126.4, 132), ('hpKaya2', 121.6, 141), ('adKonteyner', 117.4, 132.2), ('hpKaya1', 112.4, 138.8), ('hpTorba', 107.6, 131.4), ('hpKaya0', 102.6, 139), ('hpTorba', 93, 137.2), ('hpKaya1', 80.4, 131), ('hpKaya0', 74.4, 141.2), ('adKonteyner', 69.4, 133), ('hpTorba', 64.4, 139.4), ('hpKaya1', 58.6, 131.4), ('hpKaya2', 53, 140.6), ('hpTorba', 49.6, 129.6), ('hpKaya0', 43, 136.2), ('hpKaya1', 38.8, 131.8), ('hpKaya0', 30.4, 119.4)]
OLC = {'hpKaya0': (3.8, 3.0), 'hpKaya1': (2.4, 2.0), 'hpKaya2': (5.6, 4.2), 'hpTorba': (2.1, .5), 'adKonteyner': (1.7, 1.0)}
for ad, x, z in SPR:
    w, d = OLC[ad]; koy(ad, x, z, r.random() * .5 if 'Kaya' in ad else 0, w, d, sip=True)
    if ad == 'hpTorba': koy(ad, x, z, 0)
KOP = [[118.6, 129.0], [70, 129.4], [47.6, 134.6]]
for i, (x, z) in enumerate(KOP): koy('hpKulube', x, z, 0, 1.4, 1.3, nm='kopek%d' % i)
# --- kıyı kayaları
kn = [(x, z) for x, z in KIYI if not (76 < x < 96 and z > 140) and not (x > 142 and 126 < z < 142)]
for i, (x, z) in enumerate(kn):
    for t in range(2): n = r.choice((0, 0, 1, 2, 3) if z < 128 else (1, 3, 1, 0)); a, u = r.random() * 6.28, r.uniform(0, 3.2); koy('hpKaya%d' % n, x + math.cos(a) * u, z + math.sin(a) * u, r.random() * 6.28, *((3, 2.6) if n in (0, 2) else (1.6, 1.4)), s=round(r.uniform(.9, 1.35), 2))
for t in range(26): x, z = r.uniform(4, 164), r.uniform(20, 170); i, j = int((z + K) * P), int((x + K) * P); (su[i, j] and 3 < ds[i, j] < 14 and not (70 < x < 104 and z > 140)) and koy('hpKaya%d' % r.choice((1, 3, 0)), x, z, r.random() * 6)
# --- yükselti: kıyı sırtı
bd = edt(~DOLU) / P; kd = edt(kara) / P; H = np.clip(np.minimum(np.minimum(du - 2.4, bd - 1.6), edt(~D_(38, 48, 134, 125)) / P - .8) * .7, 0, 1) * np.clip(1.3 - np.abs(kd - 4) / 4, 0, 1) * (gy < 124) * (gx < 160) * kara * (1.2 + 3.4 * gur); sl = (slice(K * P + 2, (K + N) * P, P),) * 2; H1 = np.floor(H[sl] / .5) * .5; H1[H1 < .5] = 0
for j, i in np.argwhere(H1 > 0): E[j * 2:j * 2 + 2, i * 2:i * 2 + 2] = 1
DEN = su[K * P + 1:(K + N) * P:2, K * P + 1:(K + N) * P:2][:R2, :R2]; dk2 = edt(DEN) / 2; E[DEN] = 1
# --- lamba
for x, z, i in ((82.6, 127.6, 1), (89.6, 131.2, 1), (146, 137.6, 1), (170, 131, 1), (104.6, 131.6, 0), (89, 146, 1), (77, 80.4, 0), (92, 80, 0), (90.6, 98, 0), (105, 97.4, 0), (76, 107.6, 0) if False else (82.4, 104.6, 0), (45, 118, 0), (127, 118, 0), (60, 116.6, 0), (110, 116.4, 0)): LAM.append([x, z, 0.0, 4, i])
# --- bitki
def uygun(x, z, w=.6): i, j = int((z + K) * P), int((x + K) * P); return not (yolm[alan(x - w, z - w, x + w, z + w)].any() or DOLU[alan(x - w, z - w, x + w, z + w)].any() or su[alan(x - w, z - w, x + w, z + w)].any())
NOK = []
for _ in range(3000):
    x, z = r.uniform(18, N + 18), r.uniform(36, 172); i, j = int((z + K) * P), int((x + K) * P); ic = x < N - 1.5
    if su[i, j] or not kara[i, j] or kd[i, j] < 1.6 or D_(39, 49, 133, 123)[i, j] or not uygun(x, z, 1.2) or any(math.dist((x, z), q) < 4.2 for q in NOK) or 124 < z < 146 and 34 < x < 150 and r.random() < .85 or any(math.dist((x, z), q[1:]) < 3 for q in SPR): continue
    NOK.append((x, z)); q = [round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.8, 1.15), 2)]
    if not ic: YUK.append(['tree_8'] + q + [0.0])
    elif H1[int(z), int(x)] > 0: YUK.append([r.choice(('tree_8', 'tree_9', 'deadTree'))] + q + [float(H1[int(z), int(x)])])
    else: NODES.append((['tree', r.choice(('tree_8', 'tree_9', 'tree_5'))] + q + [6]) if r.random() < .6 else (['dead', 'deadTree'] + q + [5])); kapat(x - .25, z - .25, x + .25, z + .25)
# --- zemin
C = np.zeros((S, S, 3)); C[:] = (.290, .295, .175); C[gur > .52] = (.320, .310, .200); C[gr2 > .66] = (.250, .270, .150); kk = (kd < 3.2 + 3 * gur) & kara; C[kk] = (.375, .375, .365); C[kk & (gr2 > .55)] = (.320, .322, .318); C[ana & kara] = (.255, .285, .145); C[ana & (gur > .55)] = (.285, .300, .160)
C[DIS] = (.460, .405, .300); C[DIS & (gur + gr2 * .4 > .72)] = (.400, .350, .260); C[pat] = (.440, .390, .290); C[asf] = (.285, .285, .290); C[asf & (gr2 > .68)] = (.245, .245, .250)
C[AVL] = (.440, .435, .420); C[AVL & (((gx % 4) < .25) | ((gy % 4) < .25))] = (.375, .370, .360); C[AVL & (gr2 > .68)] = (.385, .375, .350)
ch = lambda m: C.__setitem__(m & AVL, (.70, .66, .50)); sy = lambda x0, z0, x1, z1, w=.25: D_(x0 - w, z0 - w, x1 + w, z1 + w) & ~D_(x0, z0, x1, z1)
C[D_(80, 87, 96, 96)] = (.395, .270, .215); C[D_(80, 87, 96, 96) & (gr2 > .62)] = (.350, .245, .200); ch(sy(80, 87, 96, 96)); ch(np.abs(gx - 88) < .13) if False else ch((np.abs(gx - 88) < .14) & D_(80, 87, 96, 96)); ch(np.abs(np.hypot(gx - 88, gy - 91.5) - 1.8) < .14)
C[D_(82, 100, 90, 134) & (np.abs(gx - 86) < .12) & ((gy % 2) < 1)] = (.62, .58, .42); C[asf & (np.abs(gy - 134) < .14) & ((gx % 3) < 1.5) & (gx > 142)] = (.62, .58, .42)
C[KOPRU & ~kara] = (.40, .395, .37); der = np.clip(ds / 13 + (gur - .5) * .25, 0, 1); C[su] = np.stack([np.full((S, S), .02), np.maximum(der, np.clip(ds / 2.2, 0, .12)), np.full((S, S), 1.0)], -1)[su]
Image.fromarray((np.clip(C, 0, 1) * 255).astype('u1')).save(KOK + '/varliklar/hapis_zemin.png')
W = lambda f: '%s/veri/%s' % (KOK, f)
def acikla(k0, E):
    A = np.zeros((R2, R2), bool); G = E > 0; G2 = G.copy(); G2[1:] |= G[:-1]; G2[:-1] |= G[1:]; G2[:, 1:] |= G[:, :-1]; G2[:, :-1] |= G[:, 1:]; q = deque([k0]); A[k0] = 1
    while q:
        j, i = q.popleft()
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if 0 <= j + a < R2 and 0 <= i + b < R2 and not A[j + a, i + b] and not G2[j + a, i + b]: A[j + a, i + b] = 1; q.append((j + a, i + b))
    return A
AR = [[60, 119, 1.5, 1, 111, [.48, .23, .18]], [72, 117.5, .05, 0, 222, [.25, .33, .40]], [100, 119, 1.6, 0, 333, [.54, .51, .44]], [112, 118, .1, 1, 444, [.42, .35, .23]], [168.6, 139.6, .3, 0, 555, [.33, .38, .30]]]; TR = [[170.4, 126, .06, 912720]]
for c, l, w in [(c, 1.4, .6) for c in AR] + [(c, 4.4, .8) for c in TR]:
    for q in np.arange(-l, l, .4): xx, zz = c[0] + math.sin(c[2]) * q, c[1] + math.cos(c[2]) * q; kapat(xx - w, zz - w, xx + w, zz + w); SIP[round((zz - w) * 2):round((zz + w) * 2), round((xx - w) * 2):round((xx + w) * 2)] = 1
def bosE(x, z, w=.4): return not (E > 0)[int((z - w) * 2):int((z + w) * 2) + 1, int((x - w) * 2):int((x + w) * 2) + 1].any()
A = acikla((int(134 * 2), int(166 * 2)), E); print('ulasilan', round(A.mean(), 3)); KE = E.copy(); KE[244:246, 160:184] = 1; A0 = acikla((int(134 * 2), int(166 * 2)), KE); print('dis kapi kapali: avlu', A0[int(52 * 2):int(120 * 2), int(42 * 2):int(130 * 2)].sum())
HED = dict(kule=KUL, kopek=KOP, kutu=[36.4, 122.6], nizam=[95.8, 129.4], kapi=[86, 122], ickapi=[86, 113.6], iskele=[86, 158], bot=[81.6, 156.4], sandal=[90.4, 158.6], tarkan=[88.2, 158.4] if False else [87.0, 157.6], siper=[[x, z] for a, x, z in SPR])
for k in ('kutu', 'nizam', 'kapi', 'ickapi', 'tarkan'):
    x, z = HED[k]
    if not A[int((z - .8) * 2):int((z + .8) * 2) + 1, int((x - .8) * 2):int((x + .8) * 2) + 1].any(): print('KAPALI', k, x, z)
for nm, (x, z) in dict(kemal=(66.5, 66.6), kapi_k=(113, 79.6), kapi_b=(100, 76.6), kapi_m=(107.6, 92), jen=(104, 77.4), hucre=(62, 84), oda2=(80, 80.6), oda3=(82, 105), oda4=(99, 97)).items():
    if not A[int((z - 1) * 2):int((z + 1) * 2) + 1, int((x - 1) * 2):int((x + 1) * 2) + 1].any(): print('IC KAPALI', nm, x, z)
lj = json.load(open(W('lambalar.json'))); lj['hapishane'] = LAM; json.dump(lj, open(W('lambalar.json'), 'w'), separators=(',', ':'), ensure_ascii=False)
sj = json.load(open(W('susler.json'))); sj['hapishane'] = {'y': [], 'a': AR, 't': TR}; json.dump(sj, open(W('susler.json'), 'w'), separators=(',', ':'))
ZT = np.zeros((N, N), 'u1'); ZT[pat[sl]] = 3; ZT[(AVL | KOPRU)[sl]] = 2; ZT[asf[sl]] = 1; zj = json.load(open(W('zemin.json'))); zj['hapishane'] = base64.b64encode(zlib.compress(ZT.tobytes(), 9)).decode(); json.dump(zj, open(W('zemin.json'), 'w'), separators=(',', ':'))
npc = json.load(open(os.path.join(BD, '..', 'veri', 'yeni', 'hapishane_npc.json')))
for n in npc:
    if n['id'] == 'tarkan': n.update(x=HED['tarkan'][0], z=HED['tarkan'][1], yaw=3.14)
open(W('yeni/hapishane_npc.json'), 'w').write(json.dumps(npc, ensure_ascii=False))
YG = json.load(open(BD + '/hapishane_yagma_eski.json')); yerler = [dict(q) for q in YG['yerler']]; YP = json.load(open(BD + '/panematikos_yagma_eski.json'))
def kay(kind): return next(dict(q) for q in YP['yerler'] if q['kind'] == kind and not q.get('cont'))
q = kay('truck'); q.update(x=round(170.4 - math.sin(.06) * 4.5, 2), z=round(126 - math.cos(.06) * 4.5, 2), ek={'yakit': 1}); yerler.append(q); q = kay('car'); q.update(x=168.1, z=138.0); yerler.append(q)
for x, z in ((141, 140.6), (122.6, 136.6), (106.4, 138.6), (77, 137.4), (61, 134.6), (45, 139), (35.4, 108), (32.6, 92), (32, 72)):
    if A[int(z * 2), int(x * 2)] and bosE(x, z, .6): q = kay('crate'); q.update(x=x, z=z); yerler.append(q); koy('adKasa', x, z, 0, .9, .8)
    else: print('KASA YOK', x, z)
YG['yerler'] = yerler; YG['loot'] = {**YP['loot'], **YG['loot']}; json.dump(YG, open(W('hapishane_yagma.json'), 'w'), separators=(',', ':'), ensure_ascii=False)
ES2 = json.load(open(BD + '/korkuteli_eski.json')); PIC = []
for p in ES2['pickups'][::4]:
    for t in range(80):
        x, z = r.uniform(20, N - 3), r.uniform(40, 150); i, j = int((z + K) * P), int((x + K) * P)
        if A[int(z * 2), int(x * 2)] and bosE(x, z, .3) and not yolm[i, j] and not DOLU[i, j] and not AVL[i, j]: PIC.append([p[0], p[1], round(x, 2), round(z, 2), p[4], p[5]]); break
for t, m, n in (('rock', 'rock_0', 40), ('scrap', 'scrap', 34)):
    ck = ES2['ornek'][t]
    for _ in range(n):
        for tt in range(80):
            x, z = r.uniform(22, 150), r.uniform(44, 146); i, j = int((z + K) * P), int((x + K) * P)
            if A[int(z * 2), int(x * 2)] and bosE(x, z, .9) and not AVL[i, j] and du[i, j] > 1.4 and not DOLU[i, j]: NODES.append([t, m, round(x, 2), round(z, 2), round(r.random() * 6, 2), ck[5], ck[6]]); kapat(x - .3, z - .3, x + .3, z + .3); break
A = acikla((int(134 * 2), int(166 * 2)), E); print('yer', len(YER), 'dugum', len(NODES), 'toplanan', len(PIC), 'sandik', len(yerler), 'yuk', len(YUK), 'son', round(A.mean(), 3))
for q in yerler + [dict(x=a[1], z=a[2], name='siper') for a in SPR]:
    if not A[int((q['z'] - 1.8) * 2):int((q['z'] + 1.8) * 2) + 1, int((q['x'] - 1.8) * 2):int((q['x'] + 1.8) * 2) + 1].any(): print('KAPANDI', q['name'], q['x'], q['z'])
CAL, OT = [], bytearray()
for t in range(3400):
    x, z = r.uniform(18, N - 2), r.uniform(36, 170); i, j = int((z + K) * P), int((x + K) * P)
    if su[i, j] or not kara[i, j] or yolm[i, j] or DOLU[i, j] or AVL[i, j] or DIS[i, j] and r.random() < .8 or H1[int(z), int(x)] > 0 or kd[i, j] < 2.4: continue
    if t < 300 and A[int(z * 2), int(x * 2)] and bosE(x, z, .3): CAL.append([round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.6, 1.0), 2), round(r.uniform(.78, .95), 2), r.randrange(3)])
    elif t >= 300: OT += int(x * 100).to_bytes(2, 'little') + int(z * 100).to_bytes(2, 'little') + bytes([r.randrange(70, 170), r.randrange(110, 160), r.randrange(3), 0])
json.dump(CAL, open(W('cali/hapishane.json'), 'w'), separators=(',', ':')); open(W('ot/hapishane.bin'), 'wb').write(OT)
d = dict(seed=30901938, key=9, N=N, R2=R2, pc=dict(x=168, z=135), start=dict(x=166.4, z=134.2), crate=None, sun=[0.4148699, -0.8297398, -0.3733829], nodes=NODES, pickups=PIC, deco=[], signs=[], fires=[], boats=[], pond={}, varil=[], dalga=[], yer=YER, yuk=YUK, adlar=ADLAR, hed=HED, kaya=1)
json.dump(d, open(W('hapishane.json'), 'w'), separators=(',', ':'), ensure_ascii=False, default=float); E.tofile(W('hapishane_engel.bin')); print('fener yolu', A[int(68 * 2), int(26 * 2)], A[int(100 * 2), int(31 * 2)], 'kutu yolu', A[int(123 * 2), int(36 * 2)]); DEN.astype('u1').tofile(W('hapishane_deniz.bin')); (H1 * 2).astype('u1').tofile(W('hapishane_yukselti.bin')); SIP.tofile(W('hapishane_siper.bin'))
