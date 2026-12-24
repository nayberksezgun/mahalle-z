#!/usr/bin/env python3
"""Su altı bölümü (yandan görünüş) modelleri -> varliklar/sualti_1.glb. x sağa, z kameraya. Kullanım: python3 sualti2_model.py <ham.glb>; sonra nesne_hafiflet.py 14"""
import sys, math
from voxel_modeller import hs, hexc, yaz_glb
from bina_model import Voxel, yazi, lek
from tekne_model import T
from sualti_model import CEL


def PAS(c='#7c4a34', s=0, y=.16):
    """boyalı sac: iri pas lekeleri, akıntı izleri, az gürültü"""
    def f(i, j, k):
        n = hs(i // 6, j // 5, k // 6, s + 4) * .7 + hs(i // 2, j // 2, k // 2, s + 5) * .3; ak = hs(i // 2, 1, k // 2, s + 6) > .86
        q = '#8a4c30' if n < y * 1.25 or (ak and n < y * 2.4) else ('#5f7f6c' if hs(i // 5, j // 4, k // 5, s + 9) < y * .5 else c)
        return hexc(q) * (.86 + .08 * round(hs(i // 2, j // 2, k // 2, s) * 2)) * (.93 if j % 7 == 0 else 1)
    return f


R = lambda c, k: (lambda i, j, l: hexc(c) * k)
SARI = PAS('#c9a23c', 7, .22); BAK = lambda s=0: (lambda i, j, k: hexc('#5f9a82' if hs(i // 5, j // 4, k // 5, s + 9) * .7 + hs(i // 2, j // 2, k // 2, s + 1) * .3 < .34 else '#a8683a') * (.84 + .10 * round(hs(i // 2, j // 2, k // 2, s) * 2)) * (.42 if k < -5 else (.62 if k < -1 else 1)))


def kubbe(v, r, h, y0, f, cizgi, on=.35, res=.1):
    """önü kesilmiş kubbe kabuğu: içi önden görünür"""
    n = int(r / res) + 1
    for j in range(int((h + r) / res)):
        y = j * res; q = r if y < h else math.sqrt(max(0, r * r - (y - h) ** 2))
        for a in range(-n, n):
            for b in range(-n, n):
                x, z = (a + .5) * res, (b + .5) * res; d = math.hypot(x, z)
                if d <= q and (d > q - .19 or y > h + r * .93) and (z < on or abs(x) > q * .86 and z < on + .5):
                    v.box(a * res, y0 + y, b * res, a * res + res, y0 + y + res, b * res + res, cizgi if (round(y / res) % 9 == 0 and d > q - .12) or (z > on - .12 and z <= on and d > q - .3) else f)


def nefeslik():
    """süngercilerin eski nefesliği: ters çevrilmiş bakır kazan, içinde hava, bank ve lamba"""
    v, L = Voxel(.1), Voxel(.1); kubbe(v, 1.9, 1.2, .9, BAK(2), SARI)
    for x in (-1.7, 1.5):
        for z in (-1.0, .3): v.box(x, 0, z, x + .2, 1.0, z + .2, T('#6a4a30', 3)); v.box(x - .2, 0, z - .2, x + .4, .2, z + .4, T('#7b817a', 5))
    v.box(-1.3, .55, -1.2, 1.3, .7, -.7, T('#8a5f38', 2)); v.box(-1.2, .1, -1.1, -1.0, .55, -.8, T('#6a4a30', 1)); v.box(1.0, .1, -1.1, 1.2, .55, -.8, T('#6a4a30', 1))
    v.box(-.1, 2.8, -.3, .1, 3.0, -.1, '#3a3d3e'); L.box(-.2, 2.45, -.4, .2, 2.8, 0, '#ffe2a0'); v.box(-.3, 2.35, -.5, .3, 2.45, .1, '#c9a23c')
    for q in range(26): a = q * .24; v.box(1.75 + .16 * math.sin(a * 3), .1 + q * .11, .5, 1.88 + .16 * math.sin(a * 3), .22 + q * .11, .62, '#b04a34')     # hortum
    for x, h in ((-1.1, .5), (-.8, .42)): v.box(x, .7, -1.1, x + .25, .7 + h + .3, -.85, SARI); v.box(x + .1, 1.0 + h, -1.0, x + .18, 1.12 + h, -.92, '#30363a')      # tüpler
    v.box(.5, .7, -1.0, .9, .95, -.8, '#8a3a2c'); v.box(.62, .78, -.8, .78, .86, -.76, '#e8dcc0')
    for j in range(31, 40): v.box(-.05 - .1 * (j % 2), j * .1, -.4, .05 + .1 * (j % 2), j * .1 + .1, -.3, '#5f686a')
    return v, L


IC = lambda f, e=.5: (lambda i, j, k: f(i, j, k) * (e if k < -4 else 1))
def nefeslik2():
    """Ana Merkez'in acil hava kapsülü"""
    v, L = Voxel(.1), Voxel(.1); kubbe(v, 1.8, 1.8, .3, IC(CEL(4)), SARI, .3); v.box(-2.0, 0, -1.8, 2.0, .3, .6, CEL(6))
    for i in range(-20, 20, 4): v.box(i * .1, .2, .6, i * .1 + .2, .3, .7, '#d8b03a')
    v.box(-1.3, .8, -1.4, 1.3, .95, -.9, '#4a5f66'); v.box(-1.3, .3, -1.4, -1.1, .8, -1.0, CEL(2)); v.box(1.1, .3, -1.4, 1.3, .8, -1.0, CEL(2))
    L.box(-.9, 3.0, -1.0, .9, 3.12, -.8, '#c8ffe0'); L.box(1.72, 1.6, .32, 1.9, 1.9, .5, '#7af0a0'); L.box(-1.9, 1.6, .32, -1.72, 1.9, .5, '#7af0a0')
    for q in range(5): v.box(-1.1 + q * .5, 1.3, -1.6, -.8 + q * .5, 2.2, -1.35, '#c9a23c' if q % 2 else '#a83a2c')
    for x in (-2.3, 2.0): v.box(x, 0, -.8, x + .3, 2.6, -.5, PAS('#5f6c70', 3)); v.box(x, 2.6, -.8, x + .3, 2.8, -.5, SARI)
    return v, L


def kic():
    """kömür şilebinin kıçı, boydan kesik: ambarın içinde yürünür; üstte güverte, köprü üstü, baca"""
    v, L = Voxel(.2), Voxel(.2); B, H = 19.0, 4.2; n = int(B / .2)
    for a in range(n):
        x = a * .2; u = x / B; dip = 0 if x < 16 else ((x - 16) / 3) ** 2 * 1.6; kop = x < 1.8
        for j in range(int(H / .2)):                                                   # arka borda
            y = j * .2
            if y < dip or (kop and hs(a, j // 2, 3, 5) < .55 - x * .2): continue
            if hs(a // 4, j // 4, 2, 8) > .93 and 2 < y < 3.6: continue
            v.box(x, y, -2.8, x + .2, y + .2, -2.6, IC(PAS('#5f4438' if j < 8 else '#4f5d5a', 3, .2), .72))
        if a % 8 == 0 and x > 1.8:                                                      # postalar (kaburga)
            v.box(x, dip, -2.6, x + .2, H, -2.4, PAS('#4c5a58', 4, .3)); v.box(x, H - .4, -2.6, x + .2, H - .2, .8, PAS('#4c5a58', 4, .3))
        if not (kop and hs(a, 2, 9) < .5): v.box(x, dip - .2, -2.8, x + .2, dip, 1.0, PAS('#5a3a2c', 5, .3))
        amb = 4.4 < x < 9.4                                                            # ambar ağzı: güverte açık
        if not amb and not (kop and hs(a, 4, 1) < .5): v.box(x, H - .2, -2.8, x + .2, H, 1.0, PAS('#75634c', 7, .2)); v.box(x, H, -2.8, x + .2, H + .2, -2.6, PAS('#55635f', 6))
        if a % 5 == 0 and x > 2 and not amb: v.box(x, H, -2.8, x + .2, H + 1.0, -2.6, PAS('#8a8a78', 2, .3))
        if x > 2 and not amb and hs(a // 9, 1, 1) > .2: v.box(x, H + .8, -2.8, x + .2, H + 1.0, -2.6, PAS('#8a8a78', 2, .3))
    v.box(4.2, H - .2, -2.8, 4.4, H + .6, 1.0, PAS('#55635f', 8)); v.box(9.4, H - .2, -2.8, 9.6, H + .6, 1.0, PAS('#55635f', 8))
    v.box(11.0, 0, -2.6, 11.2, H, -.6, PAS('#55635f', 9, .3)); v.erase(11.0, .4, -2.0, 11.2, 2.6, -1.0)                    # perde ve kapı deliği
    for i in range(70):                                                                # kömür yığını, arkada
        x, z = 4.6 + 5.0 * hs(i, 1, 1), -2.5 + 1.0 * hs(i, 2, 1); h = (.4 + 1.5 * hs(i, 3, 1)) * max(.2, 1 - abs(x - 7) / 3); v.box(x - .3, 0, z - .3, x + .3, h, z + .3, T('#262a2e', i))
    for x, y, w in ((12.0, 0, 1.0), (13.1, 0, .8), (12.4, 1.0, .8)): v.box(x, y, -2.4, x + w, y + 1.0, -1.6, T('#7a5a36', int(x * 3))); v.box(x, y + .4, -1.6, x + w, y + .6, -1.5, '#4a3826')
    v.box(14.4, .8, -2.6, 16.6, 1.0, -1.6, T('#6a4a30', 5)); v.box(14.4, 1.0, -2.6, 16.6, 1.2, -1.7, '#8a8f86'); v.box(14.4, 2.0, -2.6, 16.6, 2.2, -1.6, T('#6a4a30', 6)); v.box(14.4, 0, -1.8, 14.6, 2.6, -1.6, CEL(3)); v.box(16.4, 0, -1.8, 16.6, 2.6, -1.6, CEL(3))
    for x in (3.0, 10.2, 13.6): v.box(x, H - .8, -1.0, x + .1, H - .2, -.9, '#3a3d3e'); L.box(x - .2, H - 1.2, -1.2, x + .2, H - .8, -.8, '#ffd890'); v.box(x - .4, H - .8, -1.4, x + .4, H - .6, -.6, SARI)
    y0 = H                                                                             # köprü üstü
    v.box(10.6, y0, -2.8, 16.2, y0 + 2.6, -.8, PAS('#b4ae98', 4, .2)); v.erase(10.8, y0 + .2, -2.6, 16.0, y0 + 2.4, -1.0)
    for x in (11.2, 12.8, 14.4): v.erase(x, y0 + 1.0, -1.0, x + 1.0, y0 + 1.9, -.6); v.erase(x, y0 + 1.0, -2.8, x + 1.0, y0 + 1.9, -2.5)
    v.box(10.2, y0 + 2.6, -3.0, 16.6, y0 + 2.8, -.6, PAS('#6d6a5c', 5, .25)); v.box(12.6, y0 + 2.8, -2.4, 14.6, y0 + 5.8, -1.0, PAS('#8a3a2c', 6, .2)); v.box(12.6, y0 + 4.6, -2.4, 14.6, y0 + 5.0, -1.0, '#d8d0b4'); v.box(12.6, y0 + 5.8, -2.4, 14.6, y0 + 6.0, -1.0, '#23282a')
    v.box(11.0, y0 + 2.8, -1.8, 11.2, y0 + 5.0, -1.6, CEL(2)); v.line((11.1, y0 + 4.8, -1.7), (3.0, y0 + .4, -1.7), '#4a4438')
    yazi(v, 'KISMET', 5.6, y0 - 1.5, -2.6, '#c8c4b0', .2, (2,)) if False else None
    return v, L


def burun():
    """şilebin burnu, dıştan: suyun içinde yana yatmış"""
    v = Voxel(.2); B, H = 13.0, 4.4
    for a in range(int(B / .2)):
        x = a * .2; w = 2.6 * math.sin(min(1, max(.03, x / 5)) * math.pi / 2) ** .7; h = H + 1.3 * max(0, 1 - x / 5) ** 2; dip = 1.6 * max(0, 1 - x / 2.4) ** 2; kop = x > B - 1.8
        for j in range(int(h / .2)):
            y = j * .2; ww = w * (.7 + .3 * min(1, (y - dip) / 1.0))
            if y < dip or (kop and hs(a, j // 2, 3, 6) < .55 - (B - x) * .2): continue
            if hs(a // 4, j // 3, 4, 8) > .955 and y > .6: continue
            v.box(x, y, ww - .2, x + .2, y + .2, ww, PAS('#7a4632' if j < 9 else '#55635f', 3, .2) if j != 9 else '#c8c0a4')
        if not kop or hs(a, 2, 2) < .5: v.box(x, H - .4, -w, x + .2, H - .2, w - .2, PAS('#6d5a44', 7, .2))
        if a % 5 == 0: v.box(x, h - .2, w - .2, x + .2, h + .8, w, PAS('#8a8a78', 2, .3))
        if hs(a // 7, 3, 1) > .25: v.box(x, h + .6, w - .2, x + .2, h + .8, w, PAS('#8a8a78', 2, .3))
    v.box(3.6, H - .2, -.2, 3.9, H + 5.0, .2, PAS('#7a5a3a', 2, .2)); v.box(2.4, H + 3.6, -.1, 5.2, H + 3.8, .1, PAS('#7a5a3a', 3, .2)); v.line((3.7, H + 4.8, 0), (11, H, .6), '#4a4438'); v.line((3.7, H + 4.8, 0), (.4, H + 1.2, 0), '#4a4438')
    v.box(1.6, H - .8, 1.9, 2.2, H - .2, 2.3, '#30363a')
    for q in range(12): v.box(1.7 + .1 * (q % 2), H - 1.0 - q * .3, 2.1, 2.0 + .1 * (q % 2), H - .8 - q * .3, 2.3, '#5f5248')                                          # çapa zinciri
    v.box(8.0, H - .2, -1.6, 10.8, H + .5, 1.6, PAS('#5c6a66', 5)); return v


def yazi_l(v, t, x, y, z, c, b):                                                       # sade 5x7 harf
    G = {'H': ['1001', '1001', '1001', '1111', '1001', '1001', '1001'], 'E': ['1111', '1000', '1000', '1110', '1000', '1000', '1111'], 'R': ['1110', '1001', '1001', '1110', '1100', '1010', '1001'], 'M': ['10001', '11011', '10101', '10101', '10001', '10001', '10001'], 'S': ['0111', '1000', '1000', '0110', '0001', '0001', '1110'],
         'B': ['1110', '1001', '1001', '1110', '1001', '1001', '1110'], '-': ['000', '000', '000', '111', '000', '000', '000'], '5': ['1111', '1000', '1110', '0001', '0001', '1001', '0110'], '6': ['0110', '1000', '1000', '1110', '1001', '1001', '0110'], '7': ['1111', '0001', '0001', '0010', '0010', '0100', '0100'], '8': ['0110', '1001', '1001', '0110', '1001', '1001', '0110'], '9': ['0110', '1001', '1001', '0111', '0001', '0001', '0110']}
    w = sum(len(G[h][0]) + 1 for h in t) - 1; px = x - w * b / 2
    for h in t:
        for j, s in enumerate(G[h]):
            for i, q in enumerate(s):
                if q == '1': v.box(px + i * b, y - (j + 1) * b, z, px + (i + 1) * b, y - j * b, z + .1, c)
        px += (len(G[h][0]) + 1) * b


def kapi():
    """HERMES kapağı: 11 m beton cephe; yuvarlak çelik kapı ve çark ayrı model (açılır)"""
    v, L, Kp, C = Voxel(.1), Voxel(.1), Voxel(.1), Voxel(.1); bt = lek('#828a82', 3, .8, .24); koyu = lek('#626c68', 5, .8, .24); yb = 3.1
    def boz(x0, y0, x1, y1, z0, z1, f):
        for a in range(round(x0 * 10), round(x1 * 10)):
            for b in range(round(y0 * 10), round(y1 * 10)):
                if math.hypot(a * .1 + .05, b * .1 + .05 - yb) > 2.35: v.box(a * .1, b * .1, z0, a * .1 + .1, b * .1 + .1, z1, f)
    boz(-5.6, 0, 5.6, 7.4, -.6, -.2, bt); boz(-5.6, 0, -4.4, 6.6, -.2, .3, koyu); boz(4.4, 0, 5.6, 6.6, -.2, .3, koyu); boz(-5.6, 6.2, 5.6, 7.4, -.2, .4, koyu); boz(-4.4, 0, 4.4, .5, -.2, .6, koyu)
    for i in range(-56, 56, 4): v.box(i * .1, 6.2, .4, i * .1 + .4, 6.4, .5, '#d8b03a' if (i // 4) % 2 else '#23282a')
    yazi_l(v, 'HERMES', 0, 7.25, .4, '#e8ecdc', .12)
    for a in range(-30, 30):
        for b in range(-30, 30):
            q = math.hypot(a + .5, b + .5) * .1; x, y = a * .1, yb + b * .1
            if 2.35 < q <= 2.8 and y > .3: v.box(x, y, -.2, x + .1, y + .1, .3 if q < 2.65 else .1, SARI)
            if q <= 2.3: Kp.box(x, y - yb, -.2, x + .1, y - yb + .1, .1 if q > 2.0 else (.2 if q > 1.7 else 0), PAS('#5c6b70', 7, .13) if q < 2.0 else CEL(3)); v.box(x, y, -1.4, x + .1, y + .1, -1.3, '#0a1418')
            if q > 2.2 and q < 2.36: v.box(x, y, -1.4, x + .1, y + .1, -.2, CEL(9))
            if .78 <= q <= 1.0 or (q < .8 and (abs(a + .5) < 1 or abs(b + .5) < 1)): C.box(x, y - yb, .5, x + .1, y - yb + .1, .65, '#b8402e')
            if q < .3: C.box(x, y - yb, .1, x + .1, y - yb + .1, .75, '#8d9296')
    for s in (-1, 1): v.box(.62 * s - .06, 1.0, -1.3, .62 * s + .06, 5.2, -1.15, '#c9a23c')      # bacanın merdiveni
    for j in range(9): v.box(-.6, 1.3 + j * .44, -1.3, .6, 1.4 + j * .44, -1.18, '#8d9296')
    for q in range(12): a = q * math.pi / 6 + .26; x, y = round(math.cos(a) * 18.5) / 10, round(math.sin(a) * 18.5) / 10; Kp.box(x - .1, y - .1, .2, x + .1, y + .1, .32, '#aab0b2')
    for q in range(4): a = q * math.pi / 2 + .78; Kp.line((math.cos(a) * 1.1, math.sin(a) * 1.1, .1), (math.cos(a) * 1.6, math.sin(a) * 1.6, .1), '#3a4448', 2)
    for s in (-1, 1):
        L.box(4.95 * s - .3, 4.6, .3, 4.95 * s + .3, 5.2, .55, '#ff4a2a'); v.box(4.95 * s - .4, 5.2, .3, 4.95 * s + .4, 5.35, .7, '#5f686a')
        v.box(4.0 * s - .15, .5, -.2, 4.0 * s + .15, 6.2, .1, PAS('#5f6c70', 4)); v.box(3.6 * s - .1, .5, -.2, 3.6 * s + .1, 6.2, 0, PAS('#7a5a3a', 4))
        for y in (1.6, 3.4, 5.2): v.box(4.0 * s - .25, y, -.2, 4.0 * s + .25, y + .2, .2, SARI)
    yazi_l(v, 'B-7', -5.0, 3.9, .3, '#d8b03a', .1); return v, L, Kp, C


def boru(b, r=.45, s=1):
    """yatay boru, 4 m; flanşlı"""
    v = Voxel(.1); n = int(r * 10) + 1; f = PAS('#4f6f72' if s == 1 else '#7a5a44', s, .2)
    for a in range(-n, n):
        for c in range(-n, n):
            q = math.hypot(a + .5, c + .5) * .1
            if q <= r and q > r - .2: v.box(0, a * .1, c * .1, b, a * .1 + .1, c * .1 + .1, f)
            if q <= r + .14 and q > r - .1:
                for x in (0, b - .2): v.box(x, a * .1, c * .1, x + .2, a * .1 + .1, c * .1 + .1, CEL(s + 4))
    for q in range(8): a = q * math.pi / 4; v.box(-.05, round(math.sin(a) * (r + .05), 1), round(math.cos(a) * (r + .05), 1), .3, round(math.sin(a) * (r + .05), 1) + .1, round(math.cos(a) * (r + .05), 1) + .1, '#9aa0a2')
    return v


def vana(no):
    """yerden çıkan kalın boru, üstünde vana gövdesi ve numara levhası; çark ayrı (brCark)"""
    v, L = Voxel(.1), Voxel(.1); f = PAS('#4f6f72', no, .2)
    for a in range(-7, 7):
        for c in range(-7, 7):
            q = math.hypot(a + .5, c + .5) * .1
            if q < .55: v.box(a * .1, 0, c * .1, a * .1 + .1, 1.1, c * .1 + .1, f)
            if q < .72: v.box(a * .1, .2, c * .1, a * .1 + .1, .4, c * .1 + .1, CEL(no)); v.box(a * .1, .9, c * .1, a * .1 + .1, 1.1, c * .1 + .1, CEL(no))
            if q < .5: v.box(a * .1, 1.1, c * .1, a * .1 + .1, 5.6, c * .1 + .1, f)
            if q < .66:
                for y in (2.3, 3.6, 5.0): v.box(a * .1, y, c * .1, a * .1 + .1, y + .2, c * .1 + .1, CEL(no + 1))
    v.box(-.7, 1.1, -.5, .7, 2.2, .5, PAS('#5f777a', no + 3, .2)); v.box(-.3, 1.4, .5, .3, 2.0, .7, CEL(2)); v.box(-.08, 1.6, .7, .08, 1.76, 1.0, '#9aa0a2')
    v.box(-.55, 2.6, .5, .55, 3.5, .62, '#d8cfae' if no != 7 else '#e8c04a'); yazi_l(v, str(no), 0, 3.42, .62, '#23282a', .11)
    L.box(.35, 2.25, .45, .55, 2.45, .65, '#ff6a3a' if no == 7 else '#7af0a0'); return v, L


def cark():
    v = Voxel(.05)
    for a in range(-12, 12):
        for b in range(-12, 12):
            q = math.hypot(a + .5, b + .5) * .05
            if .44 <= q <= .57 or (q < .46 and (abs(a + .5) < 1.1 or abs(b + .5) < 1.1)): v.box(a * .05, b * .05, 0, a * .05 + .05, b * .05 + .05, .1, '#c04a34' if hs(a // 3, b // 3, 1) < .8 else '#7a4a34')
            if q < .13: v.box(a * .05, b * .05, -.05, a * .05 + .05, b * .05 + .05, .2, '#aab0b2')
    return v


def gosterge():
    v, L = Voxel(.05), Voxel(.05); v.box(-.05, 0, -.05, .05, .5, .05, '#7a8a8c')
    for a in range(-6, 6):
        for b in range(-6, 6):
            q = math.hypot(a + .5, b + .5) * .05
            if q < .3: v.box(a * .05, .75 + b * .05, 0, a * .05 + .05, .8 + b * .05, .1, '#c9a23c' if q > .22 else '#e8e4d0')
    v.line((0, .76, .1), (.12, .88, .1), '#a83a2c'); return v


def panel():
    """mağaradaki kontrol dolabı"""
    v, L = Voxel(.1), Voxel(.1); v.box(-.9, 0, -.4, .9, 1.9, .2, PAS('#4f625f', 3, .2)); v.box(-1.0, 1.9, -.5, 1.0, 2.0, .3, CEL(2)); v.box(-.8, 1.1, .2, .8, 1.8, .3, '#1a2628')
    L.box(-.7, 1.2, .28, -.1, 1.7, .34, '#7af0a0'); L.box(.05, 1.5, .28, .2, 1.65, .34, '#ff6a3a'); L.box(.3, 1.5, .28, .45, 1.65, .34, '#ffd060'); L.box(.55, 1.5, .28, .7, 1.65, .34, '#7af0a0')
    v.box(.1, 1.2, .3, .7, 1.35, .36, '#8d9296'); v.box(-.7, .2, .2, .7, .9, .26, CEL(5)); yazi_l(v, 'B-7', 0, .8, .26, '#d8b03a', .06)
    for q in range(3): v.box(-.6 + q * .5, 2.0, -.2, -.5 + q * .5, 3.4, -.1, '#23282a')
    return v, L


def mercan(s, c1, c2):
    """karanlıkta parlayan mercan kümesi"""
    v, L = Voxel(.1), Voxel(.1); v.box(-.5, 0, -.3, .5, .2, .3, T('#56625e', s)); v.box(-.3, .2, -.2, .3, .3, .2, T('#4c5854', s))
    for q in range(7):
        x, z = (hs(q, 1, 2, s) - .5) * .9, (hs(q, 2, 2, s) - .5) * .5; h = 3 + int(hs(q, 3, 2, s) * 9); d = (hs(q, 4, 2, s) - .5) * .9
        for j in range(h):
            xx = x + d * (j / h) ** 1.6; w = .1 if j < h - 2 else .2; (L if j >= h - 2 else v).box(round(xx - w / 2, 1), .2 + j * .1, round(z - w / 2, 1), round(xx - w / 2, 1) + w, .3 + j * .1, round(z - w / 2, 1) + w, c2 if j >= h - 2 else R(c1, .6 + .5 * j / h))
    return v, L


def yelek(s, h):      # uzun esmer yosun: gövde + yan yapraklar
    v = Voxel(.1); x = 0.
    for j in range(int(h * 10)):
        x += .1 * round(math.sin(j * .16 + s) * .55); xx = round(x, 1) * .6; v.box(round(xx, 1), j * .1, 0, round(xx, 1) + .1, j * .1 + .1, .1, R('#5a6a34', .6 + .5 * j / (h * 10)))
        if j % 5 == s % 5 and j > 3:
            y = 1 if (j // 5) % 2 else -1
            for q in range(1, 6): v.box(round(xx + y * q * .1, 1), j * .1 + (.1 if q > 2 else 0), 0, round(xx + y * q * .1, 1) + .1, j * .1 + (.3 if 1 < q < 5 else .2), .1, R('#7a8a3a' if q < 4 else '#98a048', .62 + .5 * j / (h * 10)))
    return v


def vatoz():
    v = Voxel(.1)
    for a in range(-9, 10):
        for b in range(-6, 7):
            if abs(a) / 9 + abs(b) / 6.5 < 1: v.box(a * .1, 0 if abs(a) < 4 else .1 * (abs(a) - 3) // .3 * .1, b * .1, a * .1 + .1, .15 + (.1 if abs(a) < 3 and abs(b) < 3 else 0) + abs(a) * .02, b * .1 + .1, '#5a6a72' if hs(a, b, 1) < .8 else '#8a9aa0')
    for q in range(9): v.box(-.05, .05, -.6 - q * .1, .05, .12, -.5 - q * .1, '#4a5860')
    return v


def deniz_anasi():
    v = Voxel(.06)
    for a in range(-9, 9):
        for b in range(-9, 9):
            q = math.hypot(a + .5, b + .5)
            for j in range(9):
                r = 8.6 * math.sqrt(max(0, 1 - (j / 9) ** 2))
                if r - 1.6 < q <= r or (j == 0 and q <= r and q > r - 2.2): v.box(a * .06, 1.2 + j * .06, b * .06, a * .06 + .06, 1.26 + j * .06, b * .06 + .06, '#f0e6ff' if j < 2 and (a + b) % 3 == 0 else ('#b79af0' if j < 3 else ('#d9c8fb' if hs(a // 2, j, b // 2, 2) < .7 else '#c4a8f5')))
    for t in range(11):
        an = t * .571; r = (3 + (t % 3) * 2.3) * .06; h = 9 + int(hs(t, 1, 1) * 11)
        for j in range(h): x = r * math.cos(an) + .07 * math.sin(j * .55 + t); v.box(x, 1.2 - j * .06, r * math.sin(an), x + .06, 1.26 - j * .06, r * math.sin(an) + .06, '#c9b2f7' if t % 3 else '#f3a8d8')
    return v


def balik2(tur):
    """yandan bakınca okunan balık; burun +z"""
    v = Voxel(.04); boy, en, u, a, k = ((8, 2, '#7fa0ac', '#dfeaec', '#5a7884'), (6, 4, '#e8a23a', '#f6d676', '#d86a2a'), (7, 3, '#d8584a', '#f0b09a', '#a83a34'))[tur]
    for z in range(-boy, boy + 1):
        h = max(1, round(en * math.sin(math.pi * min(1, max(.08, (z + boy + 1.2) / (2 * boy + 2.6)))) ** .7))
        for y in range(-h, h):
            for x in (-1, 0): v.box(x * .04, .3 + y * .04, z * .04, x * .04 + .04, .34 + y * .04, z * .04 + .04, a if y < -h * .25 else (k if (tur == 1 and z % 4 == 0) or (tur == 0 and y == h - 1) else u))
    for q in range(1, 5):
        for y in range(-q, q): v.box(-.02, .3 + y * .04, (-boy - q) * .04, .02, .34 + y * .04, (-boy - q) * .04 + .04, k)
    for z in range(-3, 3): v.box(-.02, .3 + en * .04, z * .04, .02, .3 + (en + (2 if z < 1 else 1)) * .04, z * .04 + .04, k); v.box(-.02, .3 - (en + 1) * .04, z * .04, .02, .3 - en * .04, z * .04 + .04, k) if z < 0 else None
    for x in (-.08, .04): v.box(x, .3, (boy - 3) * .04, x + .04, .34 + .04, (boy - 3) * .04 + .04, '#11161a'); v.box(x, .3 - .04, (boy - 7) * .04, x + .04, .3, (boy - 4) * .04, k)
    return v


def yengec():
    v = Voxel(.05); v.box(-.2, .1, -.12, .2, .25, .12, '#c8542e'); v.box(-.15, .25, -.1, .15, .3, .08, '#e07a44')
    for s in (-1, 1):
        for q in range(3): v.box(s * .25 - .025, 0, -.1 + q * .08, s * .25 + .025, .15, -.05 + q * .08, '#a8441e')
        v.box(s * .3 - .05, .15, .1, s * .3 + .05, .3, .2, '#e07a44'); v.box(s * .1 - .025, .3, .06, s * .1 + .025, .38, .1, '#23282a')
    return v


def tahta():      # dalgıcın yazı tahtası
    v = Voxel(.05); v.box(-.25, 0, 0, .25, .35, .05, '#e4e0cc'); v.box(-.3, -.05, 0, .3, 0, .05, '#6a4a30'); v.box(-.3, .35, 0, .3, .4, .05, '#6a4a30'); v.box(-.3, 0, 0, -.25, .35, .05, '#6a4a30'); v.box(.25, 0, 0, .3, .35, .05, '#6a4a30')
    for j, w in ((.25, .3), (.15, .38), (.05, .22)): v.box(-.2, j, .05, -.2 + w, j + .05, .06, '#3a4044')
    return v


def sutun(s):      # arka plan kayası
    v = Voxel(.25); h = 7 + s * 2
    for j in range(h * 4):
        r = 1.6 - j / (h * 4) * .9 + (hs(j // 3, s, 1) - .5) * .5
        for a in range(-9, 9):
            for b in range(-5, 5):
                if math.hypot(a + .5, (b + .5) * 1.4) * .25 < r + (hs(a // 2, j // 3, b // 2, s) - .5) * .5: v.box(a * .25, j * .25, b * .25, a * .25 + .25, j * .25 + .25, b * .25 + .25, T('#5a6a68', s))
    return v


if __name__ == '__main__':
    M = {'gmBurun': burun(), 'brBoru': boru(4.0), 'brIncE': boru(4.0, .25, 2), 'brCark': cark(), 'brGosterge': gosterge(), 'ysUzun0': yelek(1, 3.2), 'ysUzun1': yelek(3, 4.4), 'ysUzun2': yelek(5, 5.6), 'dnVatoz': vatoz(), 'dnYengec': yengec(), 'dnAna': deniz_anasi(), 'dnBalik0': balik2(0), 'dnBalik1': balik2(1), 'dnBalik2': balik2(2), 'dgTahta': tahta(), 'saSutun0': sutun(0), 'saSutun1': sutun(1)}
    M['kpKapi'], M['kpKapiL'], M['kpDaire'], M['kpCark'] = kapi()
    for ad, r in (('nfNefes', nefeslik()), ('nfKapsul', nefeslik2()), ('gmKic', kic()), ('pnPanel', panel()), ('mrMercan0', mercan(1, '#2f7a86', '#6af0ff')), ('mrMercan1', mercan(4, '#6a4a9a', '#d89aff')), ('mrMercan2', mercan(8, '#3a7a5a', '#8affb0'))): M[ad], M[ad + 'L'] = r
    for n in (5, 6, 7, 8): M['brVana%d' % n], M['brVana%dL' % n] = vana(n)
    yaz_glb(M, sys.argv[1])
