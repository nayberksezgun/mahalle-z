#!/usr/bin/env python3
"""Ana Merkez çalışanları: var olan gövdeler yeniden boyanır -> karakterler/npc_{tuncay,ilhan}_e, npc_{sevgi,handan}_k (memurlar), npc_bekci_e (güvenlik), npc_korur_e (Tümgeneral Haşmet Korur)"""
import os, numpy as np
from PIL import Image
import yuz_boya as Y
def yap(kay, hedef, f, turuncu=None):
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
    if turuncu is not None: m = (a[..., 0] > a[..., 2] * 2.15) & (a[..., 0] > 95) & (a[..., 0] > a[..., 1] * 1.45) & (y < .262); a[m] = np.array(turuncu) * np.clip(L[m] / 120, .7, 1.15)[:, None]; ten &= ~m
    f(x, y, z, L, ten, boya); g.im = Image.fromarray(np.clip(a, 0, 255).astype('u1')); o = os.path.join(Y.V, 'karakterler', hedef)
    for im in g.j['images']: im['name'] = hedef[:-4] + '_tex'
    g.kaydet(o); print(o)

SAC = lambda a: a
def memur(gomlek, kravat, pantolon, yelek=None, sac=None):
    def f(x, y, z, L, ten, b):
        bas = y > .245; el = ten & (x > .16); ky = ~bas & (y > -.10) & ~el
        b(ky, gomlek, .35)
        if yelek: b(ky & ((x < .125) | (yelek[1] == 1)) & (y < .225), yelek[0], .4); b(ky & (x < .036) & (z > .02) & (y > .05), gomlek, .3)
        b(ky & (x < .017) & (z > .02) & (y > -.06 if not yelek else y > .05) & (y < .215), kravat, .3)
        b((y <= -.10) & (y > -.36) & ~el, pantolon, .4); b(y <= -.36, (30, 28, 30), .4)
        b(ky & (y < -.08) & (x < .125), (38, 32, 28), .3)                                # kemer
        b(ky & (x > .055) & (x < .10) & (z > .02) & (y > .055) & (y < .115), (240, 238, 226), .1)       # yaka kartı
        b(ky & (x > .062) & (x < .092) & (z > .02) & (y > .088) & (y < .106), (196, 150, 44), .1)
        if sac: b(bas & ~ten & (L < 95) & ~((z > .03) & (y < .385) & (x < .07)), sac, .5)
    return f
def bekci(x, y, z, L, ten, b):
    bas = y > .245; el = ten & (x > .16); g = ~bas & ~el
    b(g, (40, 46, 54), .55); b(g & (x < .118) & (y > -.06) & (y < .20), (24, 28, 33), .5); b(g & (y <= -.36), (18, 18, 20), .5)
    b(g & (x < .062) & (z > .02) & (y > .125) & (y < .160), (206, 164, 52), .15)          # göğüs şeridi
    b(g & (x > .165) & (y > .10) & (y < .15), (206, 164, 52), .2); b(bas & ~ten & (y > .38), (26, 30, 36), .5)
    b(bas & ~ten & (y > .398) & (y < .414), (206, 164, 52), .2)
def korur(x, y, z, L, ten, b):
    bas = y > .245; el = ten & (x > .16); ky = ~bas & (y > -.20) & ~el
    b(ky, (74, 80, 58), .45); b(~bas & (y <= -.20) & ~el, (58, 62, 46), .4); b(~bas & (y <= -.36), (24, 22, 22), .4)
    b(ky & (x < .030) & (z > .02) & (y > .11) & (y < .24), (226, 224, 212), .3); b(ky & (x < .013) & (z > .02) & (y > .11) & (y < .225), (30, 34, 30), .3)
    b(ky & (x > .034) & (x < .062) & (z > .02) & (y > .175) & (y < .235), (168, 34, 30), .25)          # yaka
    b(ky & (x > .115) & (y > .205), (206, 164, 62), .35)                                    # apolet
    for i, c in enumerate(((170, 40, 34), (52, 92, 150), (214, 176, 70), (62, 120, 74))): b(ky & (x > .052 + i * .014) & (x < .066 + i * .014) & (z > .02) & (y > .125) & (y < .158), c, .15)
    b(ky & (x < .125) & (y > -.035) & (y < -.008), (88, 56, 34), .3); b(ky & (x < .018) & (z > .02) & (y > -.04) & (y < -.003), (214, 176, 70), .2)
    for q in (.075, .035, -.06): b(ky & (x > .012) & (x < .024) & (z > .02) & (abs(y - q) < .008), (214, 176, 70), .2)
    b(ky & (x > .165) & (y > -.075) & (y < -.055), (214, 176, 70), .2)
    sap = bas & ~ten & (y > .395); b(sap & (y > .418), (74, 80, 58), .4); b(sap & (y <= .418) & (L < 110), (128, 28, 26), .3)
    sak = bas & (y < .335) & ~ten; b(sak & ((y < .300) | (x > .055)), (206, 156, 122), .12); b(sak & (y >= .300) & (x <= .055), (176, 174, 168), .3)
    b(bas & (y >= .335) & (y < .395) & ~ten & (L < 120) & ((x > .062) | (z < 0)), (172, 170, 164), .4)
yap('npc_yusuf_e.glb', 'npc_tuncay_e.glb', memur((226, 226, 218), (36, 52, 92), (52, 54, 62)))
yap('npc_kemal_e.glb', 'npc_ilhan_e.glb', memur((168, 190, 208), (112, 34, 34), (66, 60, 54), sac=(110, 104, 98)), (168, 190, 208))
yap('npc_deniz_k.glb', 'npc_sevgi_k.glb', memur((230, 228, 220), (230, 228, 220), (40, 44, 58), yelek=((44, 54, 82), 1)))
yap('npc_nuray_k.glb', 'npc_handan_k.glb', memur((214, 196, 176), (214, 196, 176), (70, 66, 70), yelek=((104, 96, 98), 1), sac=(118, 74, 44)))
yap('npc_orhan_e.glb', 'npc_bekci_e.glb', bekci); yap('npc_bora_e.glb', 'npc_korur_e.glb', korur)
def atlas(x, y, z, L, ten, b):
    bas = y > .245; el = ten & (x > .16); ky = ~bas & (y > -.10) & ~el
    b(ky, (178, 190, 172), .4); b((y <= -.10) & (y > -.36) & ~el, (160, 172, 156), .4); b(y <= -.36, (70, 62, 54), .4)
    b(ky & (x < .02) & (z > .02) & (y > .10), (206, 160, 128), .2); b(ky & (x > .05) & (x < .10) & (z > .02) & (y > .07) & (y < .10), (70, 74, 78), .1)
    b(bas & ten & (z > .02) & (y < .318) & ((y < .285) | (x > .035)), (92, 72, 58), .4); b(bas & ten & (z > .02) & (y > .303) & (y < .315) & (x < .04), (92, 72, 58), .3)      # sakal, bıyık
    b(bas & ~ten & (y > .39) & (x > .05), (120, 108, 98), .5)                      # ağaran şakaklar
yap('npc_yusuf_e.glb', 'npc_atlas_e.glb', atlas)
