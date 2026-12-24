#!/usr/bin/env python3
"""Burgaz Adası -> veri/burgaz*.json/.bin, veri/ot, veri/cali, lambalar, zemin + varliklar/ada_zemin.png. Kaynak: ada_plan.py (gerçek kıyı, sokak ve binalar)."""
import json, math, random
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter as bul
from ada_plan import D, N, W, KY, sec, sik, uz
r = random.Random(1912); R2 = N * 2; K = 24; P = 4; S = (N + 2 * K) * P
YER, NODES, DECO, YUK, ADLAR = [], [], [], [], {}
def ras(ciz):
    im = Image.new('L', (S, S)); d = ImageDraw.Draw(im); ciz(d); return np.asarray(im).astype(bool)
T = lambda p: [((x + K) * P, (y + K) * P) for x, y in p]
# --- kıyı + belirgin yerler biraz geniş: kulüp burnu, iskele kökü, küçük ada
kara = ras(lambda d: (d.polygon(T(KY), fill=1), d.rounded_rectangle([*T([(161, 109.5)])[0], *T([(187, 124.5)])[0]], 14, fill=1), d.polygon(T([(140, 77), (151, 79), (152.5, 90), (153, 105), (148, 110), (142, 104)]), fill=1),
     d.polygon(T([(201, 24), (207, 22), (211, 27), (208, 34), (209, 42), (205, 49), (201, 50), (204, 42), (201, 33)]), fill=1)))
# --- yollar
GEN = lambda pr, t: 3.0 if pr < 3 else (2.6 if pr < 9 else (2.2 if t != 'track' else 1.8))
uclar = []
for pr, t, n, p in sec: uclar += [(p[0], p, t), (p[-1], p, t)]
nok = [(q, i) for i, s in enumerate(sec) for q in sik(s[3])]
ek = []
for u, p, tt in uclar:      # kör uçları en yakın sokağa bağla
    i0 = next(i for i, s in enumerate(sec) if s[3] is p); L = [(math.dist(u, q), q) for q, i in nok if i != i0]; m = min(L)
    if .6 < m[0] < 9.5: ek.append((12, tt if tt == 'track' else 'x', '', [u, m[1]]))
OZEL = [(5, 'x', '', [W(657, -128), W(690, -122)]), (9, 'x', '', [(149, 104), (154, 110), (160, 116), (168, 117)]), (60, 'track', '', [W(-190, 240), W(-160, 260), W(-140, 240)]), (60, 'track', '', [(17.5, 134.5), (22, 137)]), (60, 'track', '', [(30.5, 24), (36, 22), (41, 20)])]
sec = sec + ek + OZEL
def yolciz(d, tur, ekle=0):
    for pr, t, n, p in sec:
        if (t == 'track') != tur: continue
        w = (GEN(pr, t) + ekle) * P; q = T(p); d.line(q, fill=1, width=round(w), joint='curve'); [d.ellipse((a - w / 2, b - w / 2, a + w / 2, b + w / 2), fill=1) for a, b in q]
sokak = ras(lambda d: yolciz(d, False)) & kara; kald = ras(lambda d: yolciz(d, False, 1.0)) & kara; patika = ras(lambda d: yolciz(d, True)) & kara
yolm = sokak | patika; du = edt(~yolm) / P; dk = edt(kara) / P; dd = edt(~kara) / P
gx, gy = np.meshgrid((np.arange(S) + .5) / P - K, (np.arange(S) + .5) / P - K)
# --- binalar
E = np.zeros((R2, R2), np.uint8); DOLU = np.zeros((S, S), bool)
def alan(x0, y0, x1, y1): return slice(int((y0 + K) * P), int((y1 + K) * P)), slice(int((x0 + K) * P), int((x1 + K) * P))
def kapat(x0, z0, x1, z1): E[max(0, round(z0 * 2)):round(z1 * 2), max(0, round(x0 * 2)):round(x1 * 2)] = 1
OL = {'adKosk0': (5.2, 4.4), 'adKosk1': (5.2, 4.4), 'adKosk2': (5.2, 4.4), 'adSait': (5.2, 4.4), 'adKule0': (5.8, 4.4), 'adKule1': (5.8, 4.4), 'adSira0': (3.8, 4), 'adSira1': (3.8, 4), 'adSira2': (3.8, 4), 'adBahce0': (4.8, 3.6), 'adBahce1': (4.8, 3.6), 'adLokanta0': (4.6, 4.2), 'adLokanta1': (4.6, 4.2), 'adLokanta2': (4.6, 4.2), 'adYani': (8.2, 9), 'adManastir': (4.2, 4.2), 'adIskele': (8, 4), 'adKulup': (8.8, 3.6), 'sh_cami': (9.7, 8.2)}
def dik(ad, cx, cz, yon, s=1.0):
    w, d = [q * s for q in OL[ad]]; return (cx - w / 2, cz - d / 2, cx + w / 2, cz + d / 2) if yon in (0, 2) else (cx - d / 2, cz - w / 2, cx + d / 2, cz + w / 2)
def koy_bina(ad, cx, cz, yon=0, s=1.0, zorla=False, pay=.55, tint=None):
    x0, z0, x1, z1 = dik(ad, cx, cz, yon, s); a = alan(x0 - pay, z0 - pay, x1 + pay, z1 + pay)
    if not zorla and (not kara[a].all() or sokak[a].any() or DOLU[a].any() or patika[a].any()): return False
    DOLU[alan(x0, z0, x1, z1)] = True; kapat(x0 + .1, z0 + .1, x1 - .1, z1 - .1); d = OL[ad][1] * s / 2; f = [(0, d), (d, 0), (0, -d), (-d, 0)][yon]
    YER.append([ad, round(cx + f[0], 2), round(cz + f[1], 2), round(yon * math.pi / 2, 4), s] + ([tint] if tint else [])); return True
def koy(ad, x, z, yaw=0.0, w=0, d=0, s=1.0, tint=None):
    YER.append([ad, round(x, 2), round(z, 2), round(yaw, 3), s] + ([tint] if tint else []))
    if w: kapat(x - w / 2, z - d / 2, x + w / 2, z + d / 2); DOLU[alan(x - w / 2, z - d / 2, x + w / 2, z + d / 2)] = True
anay = ras(lambda d: [d.line(T(q[3]), fill=1, width=round((GEN(q[0], q[1])) * P), joint='curve') for q in sec if q[0] < 8 and q[1] != 'track'])
anay0 = ras(lambda d: [d.line(T(q[3]), fill=1, width=round((GEN(q[0], q[1])) * P), joint='curve') for q in sec if q[0] < 4])
def yakin_yer(ad, x, z, yon=0, s=1.0, R=9):
    global sokak, patika
    for q in range(1, int((R / .35) ** 2)):
        a, u = q * 2.4, .35 * math.sqrt(q)
        if u < R and koy_bina(ad, x + math.cos(a) * u, z + math.sin(a) * u, yon, s): ADLAR[ad] = YER[-1][1:3]; return True
    for q in range(1, int((R / .3) ** 2)):      # ara sokağın üstüne oturur, sokak kısalır
        a, u = q * 2.4, .3 * math.sqrt(q); X, Z = x + math.cos(a) * u, z + math.sin(a) * u; b = dik(ad, X, Z, yon, s); m = alan(b[0] - .4, b[1] - .4, b[2] + .4, b[3] + .4)
        if kara[m].all() and not (anay0 if ad == 'sh_cami' else anay)[m].any() and not DOLU[m].any(): sokak[m] = False; patika[m] = False; koy_bina(ad, X, Z, yon, s, True); ADLAR[ad] = YER[-1][1:3]; print(ad, 'sokak kesti', round(u, 1)); return True
    print('SIGMADI', ad); return False
yakin_yer('adYani', *W(521, -95), R=5); yakin_yer('sh_cami', *W(546, -334), s=.66, R=12); yakin_yer('adSait', *W(459, -114))
mx, mz = W(-190, 187); koy_bina('adManastir', mx, mz, 0, zorla=True); ADLAR['adManastir'] = [mx, mz + 2]
tx, tz = W(-180, 262); koy('adBayrak', tx, tz, 0, 3.4, 3.4); ADLAR['adBayrak'] = [tx, tz]
[koy('adBank', tx + a, tz + b, y, 1.2, .5) for a, b, y in ((-4, 2.6, .5), (4, 2.6, -.5), (0, 4.4, 0))]
ix, iz = W(676, -129); koy_bina('adIskele', ix + 3.2, iz - 1.2, 0, zorla=True); ADLAR['adIskele'] = [ix + 3.2, iz + 1]
for i in range(7): koy('adTahtaIskele' if i > 2 else 'adRihtim', ix + 9 + i * 3.9, iz + 2.6)
isk = (ix - 2, iz + 1.2, ix + 9 + 6 * 3.9 + 1.9, iz + 4.0)
# Su Sporları Kulübü
koy_bina('adKulup', 172.6, 113.0, 0, zorla=True); koy('adHavuz', 177.4, 119.6, 0, 10.2, 5.6); ADLAR['adKulup'], ADLAR['adHavuz'] = [172.6, 115], [177.4, 119.6]
for i in range(6): koy('adSezlong', 171.6 + i * 2.1, 123.4 if i % 2 else 123.3, math.pi, .7, 1.4)
for i in range(3): koy('adSemsiye%d' % (i % 2), 172.7 + i * 4.2, 123.4); koy('adMasa', 167.0, 114.4 + i * 2.6, r.random(), 1.4, 1)
for i, (a, b) in enumerate(((189, 113), (190.5, 118), (189, 122.6), (165, 128), (170, 127.4))): koy('adYelkenli', a, b, r.uniform(-.6, .6))
koy('adKalpazan', 18.6, 137.0, 0, 6.2, 4.6); ADLAR['adKalpazan'] = [18.6, 137]
ON = [ADLAR['adYani'], ADLAR['adSait']]; [DOLU.__setitem__(alan(x - 4.2, z, x + 4.2, z + (6.5 if n == 0 else 3.5)), True) for n, (x, z) in enumerate(ON)]; DOLU[alan(142, 77, 153, 92.5)] = True      # meydanlar boş kalsın
# rıhtımdaki renkli lokantalar: Yalı Caddesi boyu, yüzü denize
lk = 0
aday = sorted(((math.hypot(x - 148, (z - 90) * .7), x, z) for x in np.arange(134, 156, .5) for z in np.arange(62, 108, .5)))
for _, x, z in aday:
    if lk < 6 and (x < 143 or z > 91) and any(sokak[int((z + b2 * u + K) * P), int((x + a2 * u + K) * P)] for a2, b2 in ((1, 0), (0, 1), (-1, 0)) for u in (3.0, 3.6, 4.4, 5.2)):
        yon = 1 if sokak[int((z + K) * P), int((x + 3.4 + K) * P)] else (3 if x > 146 and sokak[int((z + K) * P), int((x - 3.4 + K) * P)] and False else 0)
        if koy_bina('adLokanta%d' % (lk % 3), x, z, yon, pay=.25): lk += 1
print('lokanta', lk)
# evler: gerçek yerlerinden, sığdığı kadar
B = [b for b in D['bina'] if len(b) < 6 or 'residential' in b[5] or 'government' in b[5]]
TIN = [None, None, [1.0, .93, .86], [.92, .98, 1.0], [1.0, .97, .82], [.96, .90, .90]]
B.sort(key=lambda b: -(b[2] * b[3]) - (200 if len(b) > 5 and b[5][-1] in '345' else 0)); say = {}
def yonu(x, z):
    en = (9, 0)
    for yon, (a, b) in enumerate(((0, 1), (1, 0), (0, -1), (-1, 0))):
        for u in range(2, 7):
            i, j = int((z + b * u + K) * P), int((x + a * u + K) * P)
            if sokak[i, j]: en = min(en, (u + (0 if yon == 0 else .8 if yon != 2 else 2.4), yon)); break
    return en[1] if en[1] != 2 else 0
for tur in range(3):
    for b in B:
        x, z = W(b[0], b[1]); m = b[2] * b[3]; merkez = 95 < x < 150 and 60 < z < 125
        ads = (['adSira%d' % r.randrange(3)] if merkez and r.random() < .55 or tur > 0 else [r.choice(('adKosk0', 'adKosk2', 'adKule0', 'adKule1', 'adKosk0', 'adKosk1'))]) if (z < 140 or tur) else ['adBahce%d' % r.randrange(2)]
        if x < 60 and r.random() < .6: ads = ['adBahce%d' % r.randrange(2)]
        for q in range(9 if tur else 16):
            a, u = q * 2.4 + tur, (q * .7 if tur else q * .32); X, Z = x + math.cos(a) * u, z + math.sin(a) * u
            if koy_bina(ads[0], X, Z, yonu(X, Z), 1.0, tint=r.choice(TIN)): say[ads[0]] = say.get(ads[0], 0) + 1; break
print('ev', sum(say.values()), say)
# --- tepeler: ormanda basamaklı yükselti (üstüne çıkılmaz), yollar arasından geçer
kent = np.zeros((S, S)); [kent.__setitem__((int((W(b[0], b[1])[1] + K) * P), int((W(b[0], b[1])[0] + K) * P)), 1) for b in D['bina']]; kent = bul(kent, 18) * 6000; kent = np.clip(kent / 6, 0, 1)
[DOLU.__setitem__(alan(x - 4.2, z, x + 4.2, z + (6.5 if n == 0 else 3.5)), False) for n, (x, z) in enumerate(ON)]; DOLU[alan(142, 77, 153, 92.5)] = False; bd = edt(~DOLU) / P; tepe = np.clip(1.5 - np.hypot((gx - 58) / 46, (gy - 122) / 62), 0, 1)
gur = bul(np.random.default_rng(3).random((S, S)), 14); gur = (gur - gur.min()) / np.ptp(gur)
H = np.clip(np.minimum(np.minimum(du - 1.9, bd - 1.6), dk - 3.2) * .62, 0, 1) * tepe * (1 - kent) * (1.2 + 3.4 * gur * tepe); H[np.hypot(gx - tx, gy - tz) < 6.5] = 0; H[np.hypot(gx - mx, gy - mz) < 5] = 0
H1 = H[K * P + 2:(K + N) * P:P, K * P + 2:(K + N) * P:P]; H1 = np.floor(H1 / .5) * .5; H1[H1 < .5] = 0
for j, i in np.argwhere(H1 > 0): E[j * 2:j * 2 + 2, i * 2:i * 2 + 2] = 1
# --- deniz
iskm = (gx > isk[0]) & (gx < isk[2]) & (gy > isk[1]) & (gy < isk[3]); su = ~kara & ~iskm
DEN = su[K * P + 1:(K + N) * P:2, K * P + 1:(K + N) * P:2][:R2, :R2].astype(np.uint8)
# --- ağaçlar
def ag(x, z): return E[int(z * 2), int(x * 2)]
NOK = {}
for t in range(9000):
    x, z = r.uniform(3, N - 3), r.uniform(3, N - 3); i, j = int((z + K) * P), int((x + K) * P)
    if dk[i, j] < 2.0 or du[i, j] < 1.3 or bd[i, j] < 1.4 or np.hypot(x - tx, z - tz) < 6 or (abs(x - tx) < 2 and 0 < z - tz < 11) or (124 < x < 133 and 92 < z < 101) or (142 < x < 153 and 77 < z < 93) or np.hypot(x - mx, z - mz) < 4.5: continue
    orman = tepe[i, j] * (1 - kent[i, j]); a = 1.7 + 2.6 * (1 - min(1, orman * 1.6)); a = max(a, 1.7)
    if orman < .2 and r.random() < .6: continue
    k = (int(x // 5), int(z // 5))
    if any(math.dist((x, z), q) < a for u in (-1, 0, 1) for w in (-1, 0, 1) for q in NOK.get((k[0] + u, k[1] + w), ())): continue
    NOK.setdefault(k, []).append((x, z)); h = H1[int(z), int(x)]; m = r.choice(('tree_8', 'tree_9', 'tree_8', 'tree_5', 'tree_9')) if orman > .25 else r.choice(('tree_1', 'tree_3', 'tree_5', 'tree_0', 'tree_8')); q = [round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.95, 1.35), 2)]
    if h > 0: YUK.append([m] + q + [float(h)])
    elif not ag(x, z): NODES.append(['tree', m] + q + [6]); kapat(x - .25, z - .25, x + .25, z + .25)
for x, z in [(205, 27), (207, 31), (206, 38), (205, 44), (208, 26), (203.5, 47)]: YUK.append(['tree_8', x, z, r.random() * 6, 1.2, 0.0])
# --- sokak eşyası
LAM = []
pts = [(q, s) for s in sec if s[1] != 'track' for q in sik(s[3], 1.0)]; son = []
for (x, z), s in pts:
    for ad, ara, u0 in (('adLamba', 11, 0),):
        for a in range(8):
            X, Z = x + math.cos(a * .785) * (GEN(s[0], s[1]) / 2 + .35), z + math.sin(a * .785) * (GEN(s[0], s[1]) / 2 + .35); i, j = int((Z + K) * P), int((X + K) * P)
            if kara[i, j] and not sokak[i, j] and not DOLU[i, j] and all(math.dist((X, Z), q) > ara for q in son): son.append((X, Z)); LAM.append([round(X, 2), round(Z, 2), 0.0, 4, 0]); DOLU[alan(X - .3, Z - .3, X + .3, Z + .3)] = True; break
for (x, z), s in r.sample(pts, 150):
    X, Z = x + r.uniform(-2.4, 2.4), z + r.uniform(-2.4, 2.4); i, j = int((Z + K) * P), int((X + K) * P)
    if kara[i, j] and not DOLU[i, j] and bd[i, j] > 1.9 and not sokak[i, j] and math.dist((X, Z), (128.5, 97)) > 6: ad, w, d = r.choice((('adBisiklet', 1.4, .5), ('sh_cop0', 1, .8), ('sh_cop1', 1.2, .7), ('adBank', 1.3, .5), ('sh_moloz0', 0, 0), ('adBisiklet', 1.4, .5))); koy(ad, X, Z, r.random() * 6, w, d)
# bahçe duvarları (begonvilli): evlerin yola bakan boş yanları
dv = 0
for y in list(YER):
    if y[0][:6] in ('adKosk', 'adKule', 'adBahc', 'adSait') and r.random() < .6:
        for a in (-1, 1):
            X, Z = y[1] + a * 1.9, y[2] + 1.2
            if y[3] == 0 and not sokak[int((Z + K) * P), int((X + K) * P)] and kara[int((Z + K) * P), int((X + K) * P)] and bd[int((Z + K) * P), int((X + K) * P)] > .8: koy('adDuvarC' if r.random() < .6 else 'adDuvar', X, Z, 0, 2, .4); dv += 1
# kıyı: kayalar, sandallar
kn = [(x, z) for x, z in sik(KY, 1.0)]; san = []
for x, z in kn:
    dog = x > 138 and 66 < z < 128
    if not dog and r.random() < (.42 if z > 140 or x < 40 else .2) and math.dist((x, z), (34, 24)) > 11 and 1 < x < N - 1: koy('adKaya%d' % r.randrange(3), x + r.uniform(-.8, .8), z + r.uniform(-.8, .8), r.random() * 6)
    if dog and r.random() < .5:
        X, Z = x + r.uniform(1, 5), z + r.uniform(-3, 3); i, j = int((Z + K) * P), int((X + K) * P)
        if ~kara[i, j] and dd[i, j] > 1.6 and not (isk[0] - 1 < X < isk[2] + 2 and isk[1] - 1.8 < Z < isk[3] + 1.8) and all(math.dist((X, Z), q) > 3.4 for q in san): san.append((X, Z)); koy('adSandal%d' % r.randrange(3), X, Z, r.uniform(-.5, .5) + 1.57)
# plajlar
PL = [((33, 25), 9), (W(700, 150), 5), ((20, 140), 5), ((14, 132), 4)]
kum = np.zeros((S, S), bool)
for (x, z), R in PL: kum |= (np.hypot(gx - x, gy - z) < R + gur * 2) & (dk < 3.2)
kum |= (dk < .9) & (gy > 20)
for i in range(7): a = [(30.6, 20.0), (32.4, 23.2), (33.6, 26.4), (35.2, 29.4), (31.6, 21.6), (33.0, 24.8), (34.4, 28.0)][i]; koy('adSezlong' if i < 4 else 'adSemsiye%d' % (i % 2), a[0] + 2.0, a[1], 1.57 if i < 4 else 0)
# --- zemin dokusu: oyundaki piksel boyanın okuyacağı renkler
C = np.zeros((S, S, 3)); rn = np.random.default_rng(5); cim = np.array([.225, .300, .140]); C[:] = cim; C[kum & kara] = (.62, .53, .37)
C[kald & ~sokak] = (.44, .44, .42); C[sokak] = (.355, .355, .345); C[patika & ~kald] = (.42, .33, .21)
plz = kara & (((gx > 161) & (gy > 109.5) & (gy < 124.5)) | ((gx > 139) & (gy > 77) & (gy < 109)) | ((gx > W(640, 0)[0]) & (gy > 78) & (gy < 108) & (gx < 155))); C[plz & ~sokak] = (.46, .455, .43)
for ad in ('adYani', 'adManastir', 'adBayrak'): x, z = ADLAR[ad]; m = np.hypot(gx - x, (gy - z) * 1.1) < (5.5 if ad != 'adYani' else 4.6); C[m & kara & ~sokak] = (.44, .44, .42)
der = np.clip(dd / 13 + (gur - .5) * .25, .0, 1); C[~kara] = np.stack([np.full((S, S), .02), np.maximum(der, np.clip(dd / 2.2, 0, .12)), np.full((S, S), 1.0)], -1)[~kara]
Image.fromarray((np.clip(C, 0, 1) * 255).astype('u1')).save('../varliklar/ada_zemin.png')
# --- oyun: girilen binalar, sandıklar, toplananlar, lambalar, otlar
from collections import deque
bas = (round(ix + 8, 2), round(iz + 2.2, 2))          # rıhtımda iniş yeri
E[DEN > 0] = 0
def acikla(k0):
    A = np.zeros((R2, R2), bool); G = (E > 0) | (DEN > 0); G2 = G.copy(); G2[1:] |= G[:-1]; G2[:-1] |= G[1:]; G2[:, 1:] |= G[:, :-1]; G2[:, :-1] |= G[:, 1:]; q = deque([k0]); A[k0] = 1
    while q:
        j, i = q.popleft()
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if 0 <= j + a < R2 and 0 <= i + b < R2 and not A[j + a, i + b] and not G2[j + a, i + b]: A[j + a, i + b] = 1; q.append((j + a, i + b))
    return A
A = acikla((int(ADLAR['adIskele'][1] * 2 + 4), int((ix - 3) * 2))); print('ulasilan', A.mean())
KAPI = {'adLok': 1.2, 'adSir': -.9, 'adKul': .1, 'adBah': 0, 'adKos': 0, 'adSai': 0, 'adYan': 0, 'adMan': 0, 'adIsk': 0, 'sh_ca': 0, 'adKal': -1.0}
adaylar = []
for y in YER:
    if y[0][:5] not in KAPI or y[0] == 'adKalpazan': continue
    k = KAPI[y[0][:5]] if y[0] != 'adKulup' else 0; c, sn = math.cos(y[3]), math.sin(y[3])
    for on in (np.arange(1.0, 2.6, .2) if y[0] != 'adYani' else np.arange(2.0, 3.4, .2)):
        ex, ez = y[1] + k * c + on * sn, y[2] - k * sn + on * c; dx, dz = y[1] + k * c + (on - .85) * sn, y[2] - k * sn + (on - .85) * c
        if A[int(ez * 2), int(ex * 2)] and not (E > 0)[int((ez - .4) * 2):int((ez + .4) * 2) + 1, int((ex - .4) * 2):int((ex + .4) * 2) + 1].any() and not DEN[int((ez + 1.4) * 2), int(ex * 2)] and not DEN[int(ez * 2), int((ex + 1.2) * 2)]:
            adaylar.append([y[0], dx, dz, ex, ez]); DOLU[alan(ex - 1.3, ez - 1.3, ex + 1.3, ez + 1.3)] = True; break
print('girilebilir', len(adaylar)); IC = json.load(open('burgaz_ic_eski.json')); ozel = {'Aya Yani Kilisesi': 'adYani', 'Sait Faik Müzesi': 'adSait', 'Adalar Su Sporları Kulübü': 'adKulup', 'Burgazada Camii': 'sh_cami', 'Metamorfoz Manastırı': 'adManastir', 'Deniz Otobüsü İskelesi': 'adIskele'}
GER = {'Burgazada Eczanesi': (607, 0), 'Burgazada Muhtarlığı': (559, 39), 'Pyrgos Otel Restoran': (632, -475), 'Sait Faik İlkokulu': (148, -437), 'İdeal': (513, 105), 'Harrison Cafe': (605, -509), 'Nadir Çay Bahçesi': (572, -334), 'Yasemin': (557, -255), 'Burgazada PTT': (606, -90), 'Aile Sağlığı Merkezi': (610, 41), 'Burgazada İtfaiyesi': (672, 71), 'Adalar Cemevi': (535, 93)}
kul, YIC = set(), []
def ata(b, i): kul.add(i); a = adaylar[i]; b = dict(b); b.update(dx=round(a[1], 2), dz=round(a[2], 2), ex=round(a[3], 2), ez=round(a[4], 2)); YIC.append(b)
for b in IC:
    if b['nm'] in ozel:
        i = next((i for i, a in enumerate(adaylar) if a[0] == ozel[b['nm']]), None)
        if i is None: print('KAPI YOK', b['nm'])
        elif i not in kul: ata(b, i)
for b in IC:
    if b['nm'] and b['nm'] not in ozel and 'Kalpazan' not in b['nm']:
        lk2 = b['nm'] not in GER; g = W(*GER[b['nm']]) if not lk2 else (148, 92); u = sorted((math.dist(g, a[1:3]) + (0 if (a[0][:5] == 'adLok') == lk2 else 60), i) for i, a in enumerate(adaylar) if i not in kul)
        if u and u[0][0] < (60 if lk2 else 200): ata(b, u[0][1])
ev = [b for b in IC if not b['nm'] or b['type'] == 'ev']; r.shuffle(ev)
for b in ev:
    u = [i for i, a in enumerate(adaylar) if i not in kul and a[0][:5] != 'adKul' or i not in kul and a[0][:6] == 'adKule']
    if u: ata(b, r.choice(u))
for n, b in enumerate(YIC): b['bi'] = n
json.dump(YIC, open('../veri/burgaz_ic.json', 'w'), separators=(',', ':'), ensure_ascii=False); print('ic', len(YIC))
def bosnokta(x, z, R=9, w=1.0):
    for q in range(1, int((R / .35) ** 2)):
        a, u = q * 2.4, .35 * math.sqrt(q); X, Z = x + math.cos(a) * u, z + math.sin(a) * u
        if E[int((Z - w) * 2):int((Z + w) * 2) + 1, int((X - w) * 2):int((X + w) * 2) + 1].any() or not A[int(Z * 2), int(X * 2)] or DOLU[alan(X - w, Z - w, X + w, Z + w)].any() or sokak[alan(X - w, Z - w, X + w, Z + w)].any() or not A[int((Z + w + .8) * 2), int(X * 2)]: continue
        DOLU[alan(X - w, Z - w, X + w, Z + w + 1)] = True; return X, Z
    print('YER YOK', x, z)
cx, cz = ADLAR['sh_cami']
for ad, m, (x, z), w in (('pano', 'adPano', W(559, 39), 1.0), ('posta', 'adPosta', W(606, -100), .6), ('sadirvan', 'adSadirvan', (cx + 1, cz + 3.5), 1.3), ('izgara0', 'adIzgara', W(330, 60), .9), ('izgara1', 'adIzgara', W(440, -290), .9), ('izgara2', 'adIzgara', W(470, 330), .9)):
    X, Z = bosnokta(x, z, 12, w); koy(m, X, Z, 0, 2 * w - .3, .5 if m == 'adPano' else 2 * w - .3); ADLAR[ad] = [round(X, 2), round(Z, 2)]
YG = json.load(open('burgaz_yagma_eski.json')); y0 = {k: next(q for q in YG['yerler'] if q['kind'] == k) for k in ('crate', 'dumpster')}; yerler, YN = [], []
sokp = [q for q, s in pts]; pat = [q for s in sec if s[1] == 'track' for q in sik(s[3], 1.0)]
def bosyer(x, z, w=.5):
    i, j = int((z + K) * P), int((x + K) * P); return 2 < x < N - 2 and 2 < z < N - 2 and A[int(z * 2), int(x * 2)] and not E[int((z - w) * 2):int((z + w) * 2) + 1, int((x - w) * 2):int((x + w) * 2) + 1].any() and not DOLU[i, j]
for kind, n, L, m in (('crate', 46, sokp + pat, 'adKasa'), ('dumpster', 24, sokp, 'adKonteyner')):
    for t in range(4000):
        if sum(q['kind'] == kind for q in yerler) >= n: break
        q = r.choice(L); a = r.random() * 6.28; u = r.uniform(1.7, 3.6); x, z = q[0] + math.cos(a) * u, q[1] + math.sin(a) * u
        if bosyer(x, z, .6) and not yolm[int((z + K) * P), int((x + K) * P)] and all(math.dist((x, z), (p['x'], p['z'])) > 6 for p in yerler): e = dict(y0[kind]); e.update(x=round(x, 2), z=round(z, 2)); yerler.append(e); koy(m, x, z, r.choice((0, 0, .3, -.4)), .9 if kind == 'crate' else 1.6, .8)
YG['yerler'] = yerler; json.dump(YG, open('../veri/burgaz_yagma.json', 'w'), separators=(',', ':'), ensure_ascii=False)
PIC = []; ESK = json.load(open('/home/claude/ada/eski/burgaz.json')) if __import__('os').path.exists('/home/claude/ada/eski/burgaz.json') else json.load(open('../veri/burgaz.json'))
for p in ESK['pickups'][::2]:
    for t in range(60):
        x, z = r.uniform(4, N - 4), r.uniform(4, N - 4)
        if bosyer(x, z, .3) and not sokak[int((z + K) * P), int((x + K) * P)] and (p[0] != 'mantar' or x < 90): PIC.append([p[0], p[1], round(x, 2), round(z, 2), p[4], p[5]]); break
for t, m, n, hp in (('rock', 'rock_0', 46, 8), ('dead', 'deadTree', 16, 4), ('scrap', 'scrap', 18, 5)):
    ck = next(q for q in ESK['nodes'] if q[0] == t)
    for _ in range(n):
        for tt in range(80):
            x, z = r.uniform(4, N - 4), r.uniform(4, N - 4); i, j = int((z + K) * P), int((x + K) * P)
            if bosyer(x, z, .8) and du[i, j] > 1.2 and (t != 'scrap' or x > 80) and bd[i, j] > 1: NODES.append([t, m, round(x, 2), round(z, 2), round(r.random() * 6, 2), ck[5], ck[6]]); kapat(x - .3, z - .3, x + .3, z + .3); break
for q in LAM:
    if math.dist(q[:2], ADLAR['adYani']) < 9: q[4] = 1
    elif math.dist(q[:2], (150, 88)) < 14 or r.random() < .12: q[4] = 2
lj = json.load(open('../veri/lambalar.json')); lj['burgaz'] = LAM; json.dump(lj, open('../veri/lambalar.json', 'w'), separators=(',', ':'), ensure_ascii=False)
CAL, OT = [], bytearray()
for t in range(5200):
    x, z = r.uniform(3, N - 3), r.uniform(3, N - 3); i, j = int((z + K) * P), int((x + K) * P)
    if dk[i, j] < 1 or yolm[i, j] or kald[i, j] or DOLU[i, j] or plz[i, j] or H1[int(z), int(x)] > 0: continue
    if t < 700 and bosyer(x, z, .4) and du[i, j] > 1.0: CAL.append([round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.75, 1.25), 2), round(r.uniform(.88, 1.06), 2), r.randrange(3)])
    elif t >= 700: OT += int(x * 100).to_bytes(2, 'little') + int(z * 100).to_bytes(2, 'little') + bytes([r.randrange(70, 190), r.randrange(110, 180), r.randrange(3), 0])
json.dump(CAL, open('../veri/cali/burgaz.json', 'w'), separators=(',', ':')); open('../veri/ot/burgaz.bin', 'wb').write(OT)
import base64, zlib
sl = (slice(K * P + 2, (K + N) * P, P),) * 2; ZT = np.zeros((N, N), 'u1'); ZT[kum[sl]] = 5; ZT[patika[sl]] = 3; ZT[(kald | plz)[sl]] = 2; ZT[sokak[sl]] = 1; ZT[su[sl]] = 4
zj = json.load(open('../veri/zemin.json')); zj['burgaz'] = base64.b64encode(zlib.compress(ZT.tobytes(), 9)).decode(); json.dump(zj, open('../veri/zemin.json', 'w'), separators=(',', ':'))
d = dict(seed=5, key=5, N=N, R2=R2, pc=dict(x=80, z=5), start=dict(x=round(ix - 3, 1), z=round(iz + 2.6, 1)), crate=None, sun=[0.4148699, -0.8297398, -0.3733829], nodes=NODES, pickups=PIC, deco=[], signs=[], fires=[], boats=[dict(x=round(ix + 14, 1), z=round(iz + 5.2, 1), dock=True, start=False, sea=False)], pond={}, varil=[], dalga=[], yer=YER, yuk=YUK, adlar=ADLAR)
json.dump(d, open('../veri/burgaz.json', 'w'), separators=(',', ':'), ensure_ascii=False); E[DEN > 0] = 0; E.tofile('../veri/burgaz_engel.bin'); DEN.tofile('../veri/burgaz_deniz.bin'); (H1 * 2).astype('u1').tofile('../veri/burgaz_yukselti.bin')
json.dump([], open('../veri/burgaz_npc.json', 'w')); json.dump([], open('../veri/burgaz_kamplar.json', 'w'))
print('yer', len(YER), 'dugum', len(NODES), 'yuk agac', len(YUK), 'toplanan', len(PIC), 'lamba', len(LAM), 'cali', len(CAL), 'ot', len(OT) // 8, 'sandik', len(yerler), 'inis', bas, 'tekne', d['boats'], d['start'])
