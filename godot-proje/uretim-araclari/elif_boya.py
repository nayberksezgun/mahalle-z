#!/usr/bin/env python3
"""Elif (8 yaşında): issiz_k gövdesi yeniden boyanır -> karakterler/npc_elif_k.glb. Kırmızı elbise, beyaz yaka, kısa kol, çıplak kol/bacak, beyaz çorap, kırmızı pabuç.
Etek, örgüler ve kurdeleler ek_objeler.py'deki elifEtek / elifOrgu (kodlar/elif.gd takar). Kullanım: python3 elif_boya.py"""
import os, numpy as np
from PIL import Image
import yuz_boya as Y
g = Y.G(os.path.join(Y.V, 'karakterler', 'issiz_k.glb')); a = np.asarray(g.im).astype(float); H, W = a.shape[:2]
P = np.full((H, W, 3), np.nan)      # doku noktası -> gövdedeki yeri
for t in g.T:
    u = g.U[t] * [W, H]; p = g.P[t]; d = (u[1, 0] - u[0, 0]) * (u[2, 1] - u[0, 1]) - (u[2, 0] - u[0, 0]) * (u[1, 1] - u[0, 1])
    if abs(d) < 1e-9: continue
    x0, x1 = max(0, int(u[:, 0].min()) - 2), min(W, int(u[:, 0].max()) + 3); y0, y1 = max(0, int(u[:, 1].min()) - 2), min(H, int(u[:, 1].max()) + 3)
    X, YY = np.meshgrid(np.arange(x0, x1) + .5, np.arange(y0, y1) + .5)
    q = ((X - u[0, 0]) * (u[2, 1] - u[0, 1]) - (u[2, 0] - u[0, 0]) * (YY - u[0, 1])) / d; r = ((u[1, 0] - u[0, 0]) * (YY - u[0, 1]) - (X - u[0, 0]) * (u[1, 1] - u[0, 1])) / d
    e = 1.5 * max(1, np.abs(u - u.mean(0)).max()) ** 0 / max(1.0, np.abs(d) ** .5); ic = (q >= -e) & (r >= -e) & (q + r <= 1 + e)
    k = ic & np.isnan(P[y0:y1, x0:x1, 0]) | ((q >= 0) & (r >= 0) & (q + r <= 1))
    P[y0:y1, x0:x1][k] = (p[0] + q[..., None] * (p[1] - p[0]) + r[..., None] * (p[2] - p[0]))[k]
x, y, z = np.abs(P[..., 0]), P[..., 1], P[..., 2]; L = a @ [.3, .59, .11]; ten = (a[..., 0] > a[..., 2] * 1.35) & (a[..., 0] > 120)
def boya(m, renk, gu=.75, orta=None):
    m = m & ~np.isnan(x)
    if not m.any(): return
    l = L[m] / (np.median(L[m]) if orta is None else orta); a[m] = np.array(renk) * np.clip(1 + (l - 1) * gu, .62, 1.22)[:, None]
R = (196, 62, 66); T = (226, 172, 138); B = (236, 230, 216)
kol = (x > .119 + (.24 - y) * .075) & (y < .27) & (y > -.16)
govde = (y < .27) & (y > -.12) & ~kol & ~(ten & (y > .17))
boya(govde, R); boya(kol & (y > .115), R); boya(kol & (y <= .115) & (y > -.13) & ~ten, T, .3); boya(kol & (y <= .135) & (y > .115), B, .3)
boya(govde & (y > .205) & (x < .115) & ~ten, B, .35)                                                   # yaka
bac = (y <= -.12); boya(bac & (y > -.31), T, .3); boya(bac & (y <= -.31) & (y > -.435), B, .3); boya(bac & (y <= -.435), (176, 44, 50), .5)
sac = (y > .25) & ~ten & (L < 95) & ~np.isnan(x); a[sac] = np.array([104, 68, 46]) * np.clip(L[sac] / 46, .55, 1.5)[:, None]     # kestane saç
# çocuk yüzü: iri göz, ince kaş, pembe yanak (önden bakışla boyanır)
r = .0026; Z, UV = g.on(-.14, .14, .24, .46, r); U, V = np.clip((UV[..., 0] * W).astype(int), 0, W - 1), np.clip((UV[..., 1] * H).astype(int), 0, H - 1)
def kutu(x0, y0, x1, y1, c, gu=1.):
    for sx in (-1, 1):
        for j in range(Z.shape[0]):
            yy = .46 - (j + .5) * r
            if not y0 <= yy < y1: continue
            for i in range(Z.shape[1]):
                xx = (-.14 + (i + .5) * r) * sx
                if x0 <= xx < x1 and Z[j, i] > 0:
                    k = slice(max(0, V[j, i] - 3), V[j, i] + 4), slice(max(0, U[j, i] - 3), U[j, i] + 4); a[k] = a[k] * (1 - gu) + np.array(c) * gu
TN = np.median(a[ten & (y > .29) & (y < .32) & (x < .06)], 0)
kutu(.016, .336, .066, .386, TN); kutu(.020, .334, .058, .368, (244, 240, 232)); kutu(.028, .334, .050, .368, (70, 42, 26)); kutu(.040, .355, .048, .364, (250, 250, 250)); kutu(.020, .368, .060, .3735, (52, 34, 26)); kutu(.022, .384, .056, .389, (104, 68, 46))
kutu(.040, .306, .064, .322, (232, 128, 112), .5)
g.im = Image.fromarray(np.clip(a, 0, 255).astype('u1')); o = os.path.join(Y.V, 'karakterler', 'npc_elif_k.glb')
for im in g.j['images']: im['name'] = 'npc_elif_k_tex'
g.kaydet(o); print(o, np.isnan(P[..., 0]).mean().round(3))
