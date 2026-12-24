#!/usr/bin/env python3
"""Sessiz Vadi şehrinin planı -> veri/sehir.json; yeni yolların zemin türü, otları, çalıları ve lambaları da güncellenir.
Kaynak dosyalar genişlemeden önceki hâlleridir: /tmp/{zemin,lambalar}_eski.json, /tmp/ot_sv_eski.bin, /tmp/cali_sv_eski.json (git: b05a97d)"""
import json, base64, zlib, os, math, random
import numpy as np
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'veri'); N = 136
YOL = [(44.5, 12, 83, 15), (44.5, 29, 136, 32), (12, 46, 83, 49), (12, 32.5, 15, 46), (29, 32.5, 32, 64), (46, 2, 49, 46), (63, 2, 66, 46), (80, 2, 83, 46)]
TAS = [(49.5, 15.5, 62.5, 28.5, 0), (66.5, 24.5, 79.5, 28.5, 1), (32.5, 37.5, 45.5, 41.2, 0), (49.5, 32.5, 62.5, 45.5, 2), (50, 9, 62, 11.5, 1), (66.5, 7.2, 79.5, 11.5, 1), (66.5, 37.5, 79.5, 45.5, 3), (32.5, 45.2, 45.5, 45.55, 2)]
# model, x, z, dönüş, renk
BINA = [['sh_saat', 56, 20.2, 0], ['sh_havuz', 56, 25.4, 0], ['sh_cami', 71.6, 24.5, 0], ['sh_ev2', 7.6, 38.4, 0], ['sh_ev1', 8.2, 44.2, 0], ['sh_apart3', 25.7, 38.6, 0], ['sh_ev1', 26, 45.1, 0, '#e6ddd0'],
    ['sh_manav', 39.5, 45.2, 0], ['sh_terzi', 43.5, 45.2, 0], ['sh_kirtasiye', 52.2, 41.6, 0],
    ['sh_ev2', 40, 56, 0, '#e8dccb'], ['sh_ev1', 47.2, 57.2, 0], ['sh_ev1', 54.4, 56.2, 0, '#d8e0d6'], ['sh_ev2', 61.5, 57.4, 0], ['sh_ev1', 69.8, 56.4, 0, '#e8d8c4'], ['sh_ev2', 77, 57, 0, '#d4dce0'], ['sh_ev1', 18.6, 57, 0, '#dcd8c8'],
    ['sh_itfArac', 69.7, 10.3, .12], ['sh_otobus', 69.6, 42, .04], ['sh_otobus', 76.4, 41.6, -.16, '#b9c8d4'], ['sh_nobet', 27.4, 57.6, 0], ['sh_cadir', 23.2, 62.6, 0], ['sh_cadir', 36.2, 62.4, 0, '#e6e0cc'],
    ['sh_bariyer', 34.6, 57.4, .08], ['sh_bariyer', 23.6, 57.6, -.1], ['sh_bariyer', 30.2, 61.2, .22], ['sh_bariyer', 37.9, 57, -.06]]
TENTE = ['#c0564a', '#5f86a0', '#7f9a52', '#c9a24a', '#8a6a9a']
for i, (x, z) in enumerate([(56.6, 36.2), (60.2, 36.4), (57.4, 40.2), (60.8, 40.6), (56.8, 44.2), (60.4, 44.3)]): BINA.append(['sh_tezgah%d' % (i % 2), x, z, [.05, -.08, 0, .1, -.04, .06][i], TENTE[i % 5]])
for x0, x1, z in ((66.6, 70.6, 28.2), (73.6, 79.6, 28.2), (36.6, 44.6, 60), (50.4, 58.4, 60.2), (58.4, 64.4, 60.2), (66.4, 80.4, 60)):
    q = x0 + 1
    while q < x1 - .5:
        BINA.append(['sh_duvar', round(q, 2), z, 0]); q += 2
# x, z, dönüş, hal (0 sağlam 1 yanık 2 hurda), tohum
ARABA = [[47.4, 20.5, 3.1, 1, 9101], [48.2, 36.6, .1, 0, 9112], [52.8, 13.4, 1.6, 2, 9123], [60.3, 30.6, 1.45, 0, 9134], [64.5, 9.5, .05, 0, 9145], [64.8, 21.8, 3.3, 2, 9156], [64.2, 40.4, .08, 1, 9167], [70.6, 30.4, 4.75, 1, 9178],
    [81.4, 18.2, 3.12, 0, 9189], [81.8, 37.6, .3, 2, 9190], [74.8, 47.5, 1.5, 0, 9201], [56.2, 47.6, 4.6, 1, 9212], [38.8, 47.4, 1.66, 2, 9223], [22.4, 47.6, 4.7, 0, 9234], [13.5, 38.8, .1, 0, 9245], [30.4, 40.2, 3.0, 1, 9256], [94, 30.7, 1.55, 0, 9267], [108.5, 30.2, 1.8, 2, 9278], [121, 30.8, 4.7, 1, 9289]]
# aranacak yerler: tür, x, z, yarıçap, ad
ARA = [['crate', 56.6, 37.4, 1.5, 'Pazar Tezgâhı'], ['crate', 60.8, 41.8, 1.5, 'Pazar Tezgâhı'], ['crate', 60.4, 45.4, 1.5, 'Pazar Tezgâhı'], ['truck', 69.6, 46.3, 1.7, 'Otobüs Bagajı'], ['car', 76.9, 46.0, 1.7, 'Otobüs Bagajı'], ['toolbox', 69.4, 13.2, 1.6, 'İtfaiye Aracı'],
    ['crate', 23.2, 63.3, 1.5, 'Karantina Çadırı'], ['crate', 36.2, 63.1, 1.5, 'Karantina Çadırı'], ['car', 60.3, 30.6, 2.1, 'Bagaj'], ['car', 48.2, 36.6, 2.1, 'Bagaj'], ['car', 64.5, 9.5, 2.1, 'Bagaj'], ['car', 81.4, 18.2, 2.1, 'Bagaj'], ['car', 22.4, 47.6, 2.1, 'Bagaj'], ['car', 94, 30.7, 2.1, 'Bagaj']]
GIR = [(56, 9, 11, 6), (40.5, 10, 7, 5.5), (72.5, 7.2, 9, 5), (73, 37.5, 10, 3.5), (34.95, 45.2, 5, 4), (42, 37.5, 6, 4), (35.6, 37.5, 6, 4), (18.9, 39, 6, 4.5), (19.3, 45.2, 7, 4.5)]     # kodlar/yeni_bina.gd ile aynı

g = 4; M = np.zeros((N * g, N * g), 'u1')     # 25 cm: 1 yol, 2 kaldırım, 3 taş döşeme
R = lambda r: (slice(round(r[1] * g), round(r[3] * g)), slice(round(r[0] * g), round(r[2] * g)))
for r in YOL: M[R(r)] = 1
esk = np.zeros_like(M); esk[:round(32.45 * g), :round(44.5 * g)] = 1
yol = M == 1; kom = np.zeros_like(yol)
for a in (1, 2):
    for d in ((0, a), (0, -a), (a, 0), (-a, 0), (a, a), (a, -a), (-a, a), (-a, -a)): kom |= np.roll(yol, d, (0, 1))
kal = kom & ~yol & (esk == 0); kal[:, round(83.6 * g):] = 0; kal[round(49.6 * g):] = 0
kal[round(46 * g):round(49 * g), round(11.4 * g):round(12 * g)] = 0
eski_yol = np.zeros_like(yol); 
for r in ((2, 12, 44.5, 15), (2, 29, 44.5, 32), (12, 2, 15, 32.5), (29, 2, 32, 32.5)): eski_yol[R(r)] = 1
kal &= ~eski_yol


def dikdort(m):
    m = m.copy(); L = []
    for j in range(m.shape[0]):
        i = 0
        while i < m.shape[1]:
            if m[j, i]:
                e = i
                while e < m.shape[1] and m[j, e]: e += 1
                k = j + 1
                while k < m.shape[0] and m[k, i:e].all(): k += 1
                m[j:k, i:e] = 0; L.append([i / g, j / g, e / g, k / g]); i = e
            else: i += 1
    return L


cizgi = []
for x0, z0, x1, z1 in YOL:     # kesik orta çizgi, kavşaklarda yok
    yat = x1 - x0 > z1 - z0; a, b = (x0, x1) if yat else (z0, z1); m = (z0 + z1) / 2 if yat else (x0 + x1) / 2; q = a + 1
    while q < b - 1:
        r = (q, m - .06, q + .9, m + .06) if yat else (m - .06, q, m + .06, q + .9)
        cx, cz = (r[0] + r[2]) / 2, (r[1] + r[3]) / 2
        if sum(1 for u in YOL if u[0] - .7 < cx < u[2] + .7 and u[1] - .7 < cz < u[3] + .7) < 2 and random.Random(int(cx * 31 + cz * 7)).random() < .82: cizgi.append([round(e, 2) for e in r])
        q += 2
for cx, cz, yat in ((56, 30.5, 1), (47.5, 22, 0), (64.5, 22, 0), (56, 13.5, 1), (30.5, 45.0, 0), (56, 47.5, 1)):     # yaya geçidi
    for k in range(6):
        if yat: cizgi.append([cx - 1, cz - 1.4 + k * .5, cx + 1, cz - 1.15 + k * .5])
        else: cizgi.append([cx - 1.4 + k * .5, cz - 1, cx - 1.15 + k * .5, cz + 1])
DOK = []; rr = random.Random(41); GIRK = [[x - w / 2, z - d, x + w / 2, z] for x, z, w, d in GIR]
def dolu(x, z):
    return any(q[0] - .5 < x < q[2] + .5 and q[1] - .5 < z < q[3] + 1.1 for q in GIRK) or any(math.hypot(b[1] - x, b[2] - (0 if b[0] in ('sh_saat', 'sh_havuz') else 1.7 if not b[0].startswith(('sh_te', 'sh_ba', 'sh_du', 'sh_ot', 'sh_it')) else 0) - z) < (4.2 if b[0] == 'sh_cami' else 2.9 if b[0].startswith(('sh_ev', 'sh_ap', 'sh_m', 'sh_ter', 'sh_k', 'sh_c', 'sh_ot')) else 1.7) for b in BINA) or any(math.hypot(a[0] - x, a[1] - z) < 1.9 for a in ARABA)
for ad, n, alan in (('sh_moloz0', 16, 0), ('sh_moloz1', 9, 0), ('sh_cop0', 14, 1), ('sh_cop1', 10, 1), ('sh_lastik', 9, 0), ('sh_kagit', 15, 0)):
    k = 0
    for t in range(4000):
        if k >= n: break
        x, z = rr.uniform(12, 84) if rr.random() < .93 else rr.uniform(84, 130), rr.uniform(3, 60); c = M[int(z * g), int(x * g)]
        if (x < 44.5 and z < 32.6) or dolu(x, z) or (c == 0 and not kal[int(z * g), int(x * g)] and (z > 49 or rr.random() < .6)) or (alan == 1 and c == 1) or any(math.hypot(q[1] - x, q[2] - z) < 3.2 for q in DOK): continue
        DOK.append([ad, round(x, 2), round(z, 2), round(rr.uniform(0, 6.28), 2), round(rr.uniform(.85, 1.2), 2)]); k += 1
json.dump({'dokuntu': DOK, 'yol': [list(r) for r in YOL], 'kal': dikdort(kal), 'tas': [list(r) for r in TAS], 'cizgi': cizgi, 'bina': BINA, 'araba': ARABA, 'ara': ARA}, open(K + '/sehir.json', 'w'), ensure_ascii=False, separators=(',', ':'))
# zemin türü (adım sesi, tutam)
Z = json.load(open('/tmp/zemin_eski.json')); T = np.frombuffer(zlib.decompress(base64.b64decode(Z['sessiz_vadi'])), 'u1').reshape(N, N).copy()
for j in range(N):
    for i in range(N):
        b = M[j * g:(j + 1) * g, i * g:(i + 1) * g]; k = kal[j * g:(j + 1) * g, i * g:(i + 1) * g]
        if (b == 1).mean() >= .5: T[j, i] = 1
        elif k.any(): T[j, i] = 2
for r in TAS: T[int(r[1]):math.ceil(r[3]), int(r[0]):math.ceil(r[2])] = np.where(T[int(r[1]):math.ceil(r[3]), int(r[0]):math.ceil(r[2])] == 1, 1, 2)
Z['sessiz_vadi'] = base64.b64encode(zlib.compress(T.tobytes(), 9)).decode(); json.dump(Z, open(K + '/zemin.json', 'w'), separators=(',', ':'))
# yeni yolun, taşın ve binaların altındaki otlar ve çalılar kalkar
D = np.array([[r[0] - .5, r[1] - .5, r[2] + .5, r[3] + .5] for r in YOL] + [[r[0], r[1], r[2], r[3]] for r in TAS] + [[x - w / 2 - .2, z - d - .3, x + w / 2 + .2, z + .6] for x, z, w, d in GIR]
    + [[b[1] - 3.2, b[2] - 4.2, b[1] + 3.2, b[2] + .5] for b in BINA if b[0].startswith(('sh_ev', 'sh_ap', 'sh_ca', 'sh_no', 'sh_ma', 'sh_te', 'sh_ki'))])
ic = lambda x, z, p=0: ((x > D[:, 0] - p) & (x < D[:, 2] + p) & (z > D[:, 1] - p) & (z < D[:, 3] + p)).any()
b = open('/tmp/ot_sv_eski.bin', 'rb').read(); out = b''.join(b[i:i + 8] for i in range(0, len(b) - 7, 8) if not ic(int.from_bytes(b[i:i + 2], 'little') * .01, int.from_bytes(b[i + 2:i + 4], 'little') * .01)); open(K + '/ot/sessiz_vadi.bin', 'wb').write(out)
C = json.load(open('/tmp/cali_sv_eski.json')); C2 = [c for c in C if not ic(c[0], c[1], .5)]; json.dump(C2, open(K + '/sessiz_vadi_cali.json', 'w'), separators=(',', ':'))
# lambalar: yolların kenarında ~11 m'de bir
LJ = json.load(open('/tmp/lambalar_eski.json')); L = LJ['sessiz_vadi']; rnd = random.Random(7); n0 = len(L)
kapali = lambda x, z: any(x0 - 1.0 < x < x1 + 1.0 and z0 - .4 < z < z1 + 1.6 for x0, z0, x1, z1 in [[x - w / 2, z - d, x + w / 2, z] for x, z, w, d in GIR]) or any(math.hypot(a[0] - x, a[1] - z) < 2.4 for a in ARABA) or any(math.hypot(b[1] - x, b[2] - z) < 2.2 for b in BINA) or any(math.hypot(a[1] - x, a[2] - z) < 2 for a in ARA)
for x0, z0, x1, z1 in YOL:
    yat = x1 - x0 > z1 - z0; a, bb = (x0, x1) if yat else (z0, z1); q = a + 4; s = 0
    while q < bb - 2:
        for dq in (0, 1.5, -1.5, 3):
            x, z, y = (q + dq, (z0 - .35 if s % 2 else z1 + .3), (0 if s % 2 else math.pi)) if yat else ((x0 - .35 if s % 2 else x1 + .3), q + dq, (math.pi / 2 if s % 2 else -math.pi / 2))
            if any(u[0] - .1 < x < u[2] + .1 and u[1] - .1 < z < u[3] + .1 for u in YOL) or kapali(x, z) or any(math.hypot(l[0] - x, l[1] - z) < 8 for l in L) or (x < 44.5 and z < 32.6): continue
            r = rnd.random(); isik = 0 if r < .3 else 1 if r < .55 else 2 + s % 2; ah = z > 50 or x > 84
            L.append([round(math.floor(x * 2) / 2 + .25, 2), round(math.floor(z * 2) / 2 + .25, 2), round(y, 3), (2 if ah else 0) + int(isik == 0 and rnd.random() < .5), isik]); break
        q += 11; s += 1
for x, z in ((53, 22.6), (59, 22.6), (56, 28), (38.6, 41), (58.8, 38.4), (73, 45)): L.append([x + .25, z + .25, 0, 0, [1, 2, 1, 3, 2, 1][(n0 + len(L)) % 6]])
for l in L:
    if 38 < l[0] < 43 and 10 < l[1] < 12: l[0] = 44.25     # belediyenin kapısı açık kalsın
json.dump(LJ, open(K + '/lambalar.json', 'w'), separators=(',', ':'))
print('kaldırım', len(dikdort(kal)), 'çizgi', len(cizgi), 'bina', len(BINA), 'ot', len(b) // 8, '->', len(out) // 8, 'çalı', len(C), '->', len(C2), 'lamba', n0, '->', len(L))
