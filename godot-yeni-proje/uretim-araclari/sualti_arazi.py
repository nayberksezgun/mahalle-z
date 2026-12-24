#!/usr/bin/env python3
"""Su altı bölümü (yandan görünüş): kesit harita -> voxel arazi + pişmiş ışık + yerleşim.
Çıktı: /tmp/sualti_arazi.bin (araziyi sualti_arazi.gd .res yapar), veri/sualti_isik.png, veri/sualti.json. Kullanım: python3 sualti_arazi.py
x sağa, d derinlik (m, 0 = su yüzü), z kameraya. Hücre: 0.25 x 0.25, z'de 0.5"""
import json, math, os, sys
import numpy as np, cv2
from PIL import Image
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'veri'); W, D, U = 132, 84, 4; UST = 2      # UST: yüzeyin üstünden kalan pay
nw, nh, NZ = W * 4, (D + UST) * 4, 18                                              # z: +1.0 ... -8.0
rng = np.random.default_rng(11)
a = np.zeros((nh, nw), np.uint8)
def poli(p, v=1): cv2.fillPoly(a, [np.array([[x * 4, (d + UST) * 4] for x, d in p], np.int32)], v)
ZEM = [(0, 7.5), (3, 9), (6, 12), (17, 12.6), (19, 13.6), (27, 14.6), (33, 15.4), (41, 16), (43.6, 17.0), (44.4, 20.5), (44.6, 24.4), (48.4, 24.8), (48.9, 28.0), (52.2, 28.4), (52.7, 32.0), (56, 32.6), (66, 33), (92.4, 33), (98.4, 33.2), (99.5, 30), (101, 24), (104, 18), (107, 12), (111, 6), (114, 1), (116, -1), (132, -2)]
poli([(0, -UST), (132, -UST)] + ZEM[::-1])
poli([(36.4, 22.6), (39, 21.2), (43, 21.0), (46, 21.4), (46, 24.7), (37.6, 24.8), (36, 24.4)])                                        # gizli oyuk 1
poli([(92.8, 32), (97.6, 32), (98.2, 38), (101.6, 41.6), (104, 46), (103, 51.0), (92, 51.2), (84, 51.0), (81, 49.6), (75, 49.6), (72, 51.8), (60, 52.4), (50, 51.6), (40, 52), (33.4, 52), (33.2, 60), (36, 59.0), (46, 57.6), (58, 59), (70, 57.4), (81, 59.4), (86, 64.0), (92, 66.4), (96, 61), (106, 58.6), (117, 60), (125, 63), (126.6, 70), (126, 77), (112, 77.2), (103.6, 76.6), (103.2, 72.6), (98, 72.4), (97.4, 74.8), (91, 74.0), (86, 71.0), (82, 69.2), (66, 69), (52, 68.4), (38, 69), (27, 68.8), (20.6, 68.4), (19.4, 65.6), (22, 64), (26.6, 63.6), (27.4, 52), (28.4, 46), (31, 42.4), (40, 41.4), (52, 43.4), (62, 40.8), (74, 42.6), (84, 40.6), (91.4, 41.6), (92.6, 38)])
def gur(b, s): r = np.random.default_rng(s).random((nh // b + 2, nw // b + 2)); return np.repeat(np.repeat(r, b, 0), b, 1)[:nh, :nw]
sd = cv2.distanceTransform(a, cv2.DIST_L2, 5) - cv2.distanceTransform(1 - a, cv2.DIST_L2, 5)
A = cv2.medianBlur((sd > (gur(3, 1) * .6 + gur(7, 2) * .7 - .65) * 4.4).astype(np.uint8), 5); A[:UST * 4 + 2, :int(112 * 4)] = 1
kok = cv2.connectedComponents(A)[1]; A = (kok == kok[UST * 4 + 20, 200]).astype(np.uint8)                                             # kopuk boşluklar kapansın
def yer(x, d):                                                                     # d'den aşağı ilk zemin
    i = int(np.clip(x * 4, 0, nw - 1)); j = int((d + UST) * 4)
    while j < nh - 1 and A[j, i]: j += 1
    return j / 4 - UST
def tav(x, d):
    i = int(x * 4); j = int((d + UST) * 4)
    while j > 0 and A[j, i]: j -= 1
    return (j + 1) / 4 - UST
# ---- hacim: S[k, j, i] kaya mı (k=0 önde, z=+1)
Y, X = np.mgrid[0:nh, 0:nw]; dep = Y / 4 - UST; xm = X / 4
magara = (dep > 34.5) | ((xm < 46) & (dep > 19.5) & (dep < 26))
S = np.zeros((NZ, nh, nw), bool); s1 = sd
for k in range(NZ):
    n = (np.random.default_rng(50 + k // 2).random((nh // 3 + 2, nw // 3 + 2)).repeat(3, 0).repeat(3, 1)[:nh, :nw] - .5)
    n2 = (np.random.default_rng(90 + k // 3).random((nh // 7 + 2, nw // 7 + 2)).repeat(7, 0).repeat(7, 1)[:nh, :nw] - .5)
    z = 1 - k * .5; g = max(0., -z - .6)                                                # oyuncunun yürüdüğü şerit düzgün, arkası kabarık
    if k < 4: s = A == 0
    else:
        kal = np.minimum(g * (.55 if True else 0), 2.6) * 4                            # geriye doğru zemin yükselir, tavan alçalır
        t = np.roll(sd, 0) ; s = (t < kal * (.35 + n2 * .9 + .2) + n * 2.4 * min(1, g))
        s &= ~((xm > 70.6) & (xm < 92) & (dep > 25) & (dep < 33.2) & (z > -4))      # şilebin içi boş kalsın
        s |= A == 0
    if z < -3: s |= magara & (sd < 999) & ((-z - 3.0) > (n + n2 + 1) * 1.1)            # mağara arka duvarı
    if z > -7: s &= ~((np.hypot(xm - 116.4, dep - 73.9) < 3.1) & (z < -1.6))      # kapağın arkasındaki baca
    S[k] = s
S[:, :, :] &= True
S[:, (dep < -.2) & (xm < 112)] = False
# ---- yüzler
P, NR, CO, KM = [], [], [], []
derin = cv2.distanceTransform((A == 0).astype(np.uint8), cv2.DIST_L2, 5) / 4
Sp = np.pad(S, 1, constant_values=True); Sp[0] = False                                  # önü boş
def al(dk, dj, di): return Sp[1 + dk:NZ + 1 + dk, 1 + dj:nh + 1 + dj, 1 + di:nw + 1 + di]
def yuz(nk, nj, ni, u, v, kose, nrm):
    """dolu hücre + (nk,nj,ni) komşusu boş olan yüzler; u,v: yüz düzlemindeki iki eksen (dk,dj,di)"""
    m = S & ~al(nk, nj, ni)
    if nk == -1: m[0] &= derin < 3.2                                                     # ön yüz: derin kaya ayrı, tek parça
    kk, jj, ii = np.nonzero(m); f = Sp
    q = lambda *o: f[kk + 1 + nk + sum(x[0] for x in o), jj + 1 + nj + sum(x[1] for x in o), ii + 1 + ni + sum(x[2] for x in o)]
    ne = lambda t: tuple(-c for c in t); V, C = [], []
    for su, sv in ((0, 0), (1, 0), (1, 1), (0, 1)):
        uu = u if su else ne(u); vv = v if sv else ne(v); a1, a2, a3 = q(uu), q(vv), q(uu, vv); ao = 3 - (a1.astype(int) + a2 + np.where(a1 & a2, True, a3)); C.append(.46 + .18 * ao)
        ku, kv = kose(su, sv); V.append(np.stack([(ii + ku[2] + kv[2] + kose.o[2]) * .25, -((jj + ku[1] + kv[1] + kose.o[1]) * .25 - UST), 1 - (kk + ku[0] + kv[0] + kose.o[0]) * .5], 1))
    V, C = np.stack(V, 1), np.stack(C, 1)
    P.append(V); NR.append(np.tile(np.array(nrm, 'f4'), (len(kk), 1))); CO.append(C); KM.append(np.stack([ii // 64, jj // 64], 1)); return len(kk)
class Kose:
    def __init__(s, u, v, o): s.u, s.v, s.o = u, v, o
    def __call__(s, a, b): return tuple(c * a for c in s.u), tuple(c * b for c in s.v)
sy = dict(on=yuz(-1, 0, 0, (0, 0, 1), (0, 1, 0), Kose((0, 0, 1), (0, 1, 0), (0, 0, 0)), (0, 0, 1)),
          ust=yuz(0, -1, 0, (0, 0, 1), (1, 0, 0), Kose((0, 0, 1), (1, 0, 0), (0, 0, 0)), (0, 1, 0)),
          alt=yuz(0, 1, 0, (0, 0, 1), (1, 0, 0), Kose((0, 0, 1), (1, 0, 0), (0, 1, 0)), (0, -1, 0)),
          sag=yuz(0, 0, 1, (0, 1, 0), (1, 0, 0), Kose((0, 1, 0), (1, 0, 0), (0, 0, 1)), (1, 0, 0)),
          sol=yuz(0, 0, -1, (0, 1, 0), (1, 0, 0), Kose((0, 1, 0), (1, 0, 0), (0, 0, 0)), (-1, 0, 0)))
# derin kaya: 2 m'lik karolar
b = 8; dv, dc = [], []
for j in range(0, nh - b + 1, 2):
    pass
m = derin >= 3.2; kul = np.zeros_like(m)
for j in range(0, nh, 1):
    i = 0
    while i < nw:
        if m[j, i] and not kul[j, i]:
            e = i
            while e < nw and m[j, e] and not kul[j, e] and e - i < 64: e += 1
            h = j
            while h < nh and h - j < 64 and m[h, i:e].all() and not kul[h, i:e].any(): h += 1
            kul[j:h, i:e] = True; x0, x1, y0, y1 = i * .25, e * .25, -(j * .25 - UST), -(h * .25 - UST); P.append(np.array([[[x0, y0, 1], [x1, y0, 1], [x1, y1, 1], [x0, y1, 1]]])); NR.append(np.array([[0, 0, 1.]])); CO.append(np.full((1, 4), 1.)); KM.append(np.array([[(i + e) // 2 // 64, (j + h) // 2 // 64]])); i = e
        else: i += 1
P, NR, CO, KM = [np.concatenate(q) for q in (P, NR, CO, KM)]
print(sy, 'toplam yüz', len(P))
with open('/tmp/sualti_arazi.bin', 'wb') as f:
    an = sorted(set(map(tuple, KM))); f.write(np.array([len(an)], '<i4').tobytes())
    for c in an:
        s = (KM == c).all(1); f.write(np.array([c[0], c[1], s.sum()], '<i4').tobytes()); f.write(P[s].astype('<f4').tobytes()); f.write(np.repeat(NR[s], 4, 0).astype('<f4').tobytes()); f.write(CO[s].astype('<f4').tobytes())
np.savez_compressed('/tmp/sualti_maske.npz', A=A, sd=sd, dep=dep)
if __name__ == '__main__':
    import sualti_dizi; sualti_dizi.yaz(A, yer, tav, K)
