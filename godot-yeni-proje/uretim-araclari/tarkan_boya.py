#!/usr/bin/env python3
"""Tarkan Kaptan: npc_bora_e gövdesi yeniden boyanır -> karakterler/npc_tarkan_e.glb. Beyaz kaptan şapkası, ak sakal, sarı muşamba ceket, koyu kazak, lastik çizme. Kullanım: python3 tarkan_boya.py"""
import os, numpy as np
from PIL import Image
import yuz_boya as Y
g = Y.G(os.path.join(Y.V, 'karakterler', 'npc_bora_e.glb')); a = np.asarray(g.im).astype(float); H, W = a.shape[:2]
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
x, y, z = np.abs(P[..., 0]), P[..., 1], P[..., 2]; L = a @ [.3, .59, .11]; ten = (a[..., 0] > a[..., 2] * 1.35) & (a[..., 0] > 120); altin = (a[..., 0] > a[..., 2] * 1.6) & (a[..., 0] > 105) & (y > .40)
def boya(m, renk, gu=.75, orta=None):
    m = m & ~np.isnan(x)
    if not m.any(): return
    l = L[m] / (np.median(L[m]) if orta is None else orta); a[m] = np.array(renk) * np.clip(1 + (l - 1) * gu, .62, 1.25)[:, None]
mavi = (a[..., 2] >= a[..., 0] * .98) & ~ten; on = z > 0
bas = y > .245
ceket = ~bas & (y > -.135) & ~ten & (mavi | (x > .12))
acik = (x < .035) & (z > .03) & (y < .22)                                                 # önü açık: içteki kazak
ony = np.zeros((H, W), bool); ony[:, :W // 2] = True
for yr in (ony, ~ony): boya(ceket & ~acik & yr, (196, 148, 52), .8); boya(acik & ~bas & (y > -.10) & ~ten, (58, 66, 74), .5)
boya(~bas & (y <= -.135) & (y > -.315) & ~ten, (62, 74, 88), .5); boya((y <= -.315), (92, 84, 52), .5)
sap = (y > .425) & ~ten & ~altin; boya(sap, (226, 224, 214), .35)                          # şapkanın tepesi
sakal = bas & (y < .335) & ~ten & on; boya(sakal, (206, 204, 198), .55)
kas = bas & (y > .352) & (y < .385) & (x < .062) & (L < 75) & on & ~ten; boya(kas, (168, 164, 156), .4)
sac = bas & (y >= .335) & (y < .40) & ~ten & (L < 120) & (x > .062); boya(sac, (200, 198, 192), .5)
g.im = Image.fromarray(np.clip(a, 0, 255).astype('u1')); o = os.path.join(Y.V, 'karakterler', 'npc_tarkan_e.glb')
for im in g.j['images']: im['name'] = 'npc_tarkan_e_tex'
g.kaydet(o); print(o)
g.im.resize((900, 900)).save('/tmp/gz/t.png')
