#!/usr/bin/env python3
"""Çaycı Niyazi (sabri gövdesi) ve gişeci Perihan (gulay gövdesi) yeniden boyanır -> karakterler/npc_niyazi_e.glb, npc_perihan_k.glb"""
import os, numpy as np
from PIL import Image
import yuz_boya as Y
def yap(kay, hedef, f):
    g = Y.G(os.path.join(Y.V, 'karakterler', kay)); a = np.asarray(g.im).astype(float); H, W = a.shape[:2]; P = np.full((H, W, 3), np.nan)
    for t in g.T:
        u = g.U[t] * [W, H]; p = g.P[t]; d = (u[1, 0] - u[0, 0]) * (u[2, 1] - u[0, 1]) - (u[2, 0] - u[0, 0]) * (u[1, 1] - u[0, 1])
        if abs(d) < 1e-9: continue
        x0, x1 = max(0, int(u[:, 0].min()) - 2), min(W, int(u[:, 0].max()) + 3); y0, y1 = max(0, int(u[:, 1].min()) - 2), min(H, int(u[:, 1].max()) + 3)
        X, YY = np.meshgrid(np.arange(x0, x1) + .5, np.arange(y0, y1) + .5)
        q = ((X - u[0, 0]) * (u[2, 1] - u[0, 1]) - (u[2, 0] - u[0, 0]) * (YY - u[0, 1])) / d; r = ((u[1, 0] - u[0, 0]) * (YY - u[0, 1]) - (X - u[0, 0]) * (u[1, 1] - u[0, 1])) / d
        e = 1.5 / max(1.0, abs(d) ** .5); ic = (q >= -e) & (r >= -e) & (q + r <= 1 + e); k = ic & np.isnan(P[y0:y1, x0:x1, 0]) | ((q >= 0) & (r >= 0) & (q + r <= 1))
        P[y0:y1, x0:x1][k] = (p[0] + q[..., None] * (p[1] - p[0]) + r[..., None] * (p[2] - p[0]))[k]
    x, y, z = np.abs(P[..., 0]), P[..., 1], P[..., 2]; L = a @ [.3, .59, .11]; ten = (a[..., 0] > a[..., 2] * 1.35) & (a[..., 0] > 130) & (a[..., 1] > 75) & (a[..., 0] < a[..., 2] * 2.3)
    def boya(m, renk, gu=.7):
        m = m & ~np.isnan(x)
        if m.any(): l = L[m] / max(1, np.median(L[m])); a[m] = np.array(renk) * np.clip(1 + (l - 1) * gu, .66, 1.22)[:, None]
    f(x, y, z, L, ten, boya); g.im = Image.fromarray(np.clip(a, 0, 255).astype('u1')); o = os.path.join(Y.V, 'karakterler', hedef)
    for im in g.j['images']: im['name'] = hedef[:-4] + '_tex'
    g.kaydet(o); print(o)
def niyazi(x, y, z, L, ten, b):
    bas = y > .245; ky = ~bas & (y > -.10)
    b(ky, (222, 216, 200), .45)                                   # beyaz gömlek
    b(ky & (x < .125) & (y < .215), (128, 44, 38), .5)            # bordo yelek
    b(ky & (x < .030) & (z > .02) & (y > .02), (222, 216, 200), .4)
    b((y <= -.03) & (y > -.25) & (z > 0) & (x < .12), (232, 228, 214), .35)   # önlük
    b(ky & (y < -.0) & (x > .17), (206, 152, 118), .4)            # el
    b((y <= -.10) & ~((y > -.25) & (z > 0) & (x < .12)), (54, 50, 48), .5)
    b((y <= -.05) & (y > -.30) & (x > .165), (206, 152, 118), .4)
    b(bas & (y > .385) & (x < 9), (150, 146, 140), .4)            # kasket yerine kır saç
    b(bas & (y > .372) & (y <= .385) & (z > .05), (206, 152, 118), .25)
    b(bas & (z < .0) & (y > .30), (142, 138, 132), .5)
def perihan(x, y, z, L, ten, b):
    bas = y > .245; ky = ~bas & (y > -.12) & ~(ten & (x > .16))
    b(ky, (44, 58, 82), .5); b(ky & (x < .118), (214, 104, 34), .45)             # turuncu ikaz yeleği
    for s in (.13, .03): b(ky & (x < .118) & (abs(y - s) < .014), (232, 230, 190), .2)
    b(ky & (x < .028) & (z > .02) & (y > .02), (228, 224, 212), .3)
    b((y <= -.12) & (y > -.36) & (x < .165), (46, 50, 60), .5); b(y <= -.36, (40, 34, 32), .5)
    b(bas & ~ten & (L < 95) & ~((z > .03) & (y < .385) & (x < .07)), (156, 150, 146), .55)
yap('npc_sabri_e.glb', 'npc_niyazi_e.glb', niyazi); yap('npc_gulay_k.glb', 'npc_perihan_k.glb', perihan)
