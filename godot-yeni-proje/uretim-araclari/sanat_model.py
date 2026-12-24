#!/usr/bin/env python3
"""Panematikos (tepede sanatoryum, aşağıda taş köy) modelleri -> varliklar/sanat.glb. Kök: ön cephenin ortası, bina -z yönünde, önü +z. Kullanım: python3 sanat_model.py <ham.glb>; sonra nesne_hafiflet.py 14"""
import sys, math
from voxel_modeller import hexc, yaz_glb
import celik_model as CM
from ada_model import kucukler, hs, KR, BT, ONB, cam, cati, kubbe, silindir, HARF
import kasaba_model as KS
from kasaba_model import TAS
from sehir_model import doldur
from bina_model import Voxel, lek, siva, yazi, kapi
HARF.update({'K': '1001 1010 1100 1010 1001'.split(), '.': '0 0 0 0 1'.split(), '3': '111 001 111 001 111'.split(), 'Ğ': '111 000 101 101 111'.split(), 'G': '111 100 101 101 111'.split(), 'U': '101 101 101 101 111'.split(), 'T': '111 010 010 010 010'.split(), 'F': '111 100 111 100 100'.split(), 'I': '1 1 1 1 1'.split(), 'Ş': '111 100 111 001 011'.split(), 'B': '110 101 110 101 110'.split()}); sil = CM.sil; CL = CM.CL
MOZ = lambda c='#9a968c', s=0: (lambda i, j, k: hexc(c) * (.70 if j % 4 == 0 or (i + k + (j // 4) * 5) % 7 == 0 else .84 + .30 * hs((i + k + (j // 4) * 5) // 7, j // 4, 1, s)) * (.94 if hs(i // 9, j // 9, k // 9, s) > .7 else 1.02))     # düzensiz köy taşı
KAY = lambda s=0: (lambda i, j, k: hexc('#5f676c' if hs(i // 3, j // 2, k // 3, s) < .9 else '#6d7a5a') * (.78 + .30 * hs(i // 3, j, k // 3, s)))     # kayrak çatı


def kemer(v, x, y, z, w, h, cer, ic, yon='z', a=1):
    """kemerli açıklık: söve + iç dolgu"""
    f = (lambda x0, y0, x1, y1, z0, z1, c: v.box(x0, y0, z + z0, x1, y1, z + z1, c)) if yon == 'z' else (lambda x0, y0, x1, y1, z0, z1, c: v.box(z + z0 * a, y0, x0, z + z1 * a, y1, x1, c))
    n = int(h / .1)
    for j in range(n):
        u = w if j * .1 < h - w else math.sqrt(max(0, w * w - (j * .1 - h + w) ** 2))
        if u > .04: f(x - u - .1, y + j * .1, x + u + .1, y + j * .1 + .1, 0, .06, cer); f(x - u, y + j * .1, x + u, y + j * .1 + .1, .01, .08, ic)
    f(x - w * .5, y + h, x + w * .5, y + h + .1, 0, .08, cer)


CAMR = lambda s=0: (lambda i, j, k: '#e8e6dc' if (i + k) % 5 == 0 or j % 6 == 0 else ('#12171a' if hs((i + k) // 5, j // 6, s) > .78 else ('#8fb0b8' if (i + j) % 7 < 2 else '#3f555c')))


def sanatoryum():
    """dev beyaz sanatoryum: zemin kemerleri, iki kat boyunca kür balkonları, iki yan kanat, ortada saatli kule"""
    v, L = Voxel(.1), Voxel(.1); S = siva('#e2ded2', ('#a89a86', '#9a8a76'), 71, .05); N = '#8fa69e'; T = '#cfcabc'; W, D = 15.0, 7.0
    v.box(-W, 0, -D, W, 7.4, 0, S); v.box(-W - .1, 0, -D, W + .1, .6, .1, BT('#8f8a7e'))
    for a, b in ((-W - .2, -10.6), (10.6, W + .2)): v.box(a, 0, -D - .8, b, 8.0, 1.4, siva('#e6e2d6', ('#a89a86',), 72, .05)); v.box(a - .1, 0, -D - .8, b + .1, .6, 1.5, BT('#8f8a7e')); cati(v, a, b, -D - .8, 1.4, 8.0, 1.6, '#96503c', 3, .35)
    cati(v, -W, W, -D, 0, 7.4, 1.6, '#96503c', 4, .35)
    # orta kütle ve kule
    v.box(-2.6, 0, -D, 2.6, 8.6, 1.8, S); v.box(-2.8, 8.6, -5, 2.8, 8.85, 2.0, T); v.box(-1.9, 8.8, -4.2, 1.9, 12.0, -.4, S); v.box(-2.1, 12.0, -4.4, 2.1, 12.25, -.2, T)
    for q in range(19): u = 2.2 - q * .115; v.box(-u, 12.25 + q * .12, -2.3 - u, u, 12.37 + q * .12, -2.3 + u, KR(5, '#8a4836'))
    v.box(-.05, 14.4, -2.35, .05, 15.4, -2.25, '#c9a24a')
    for a in range(-8, 9):
        for b in range(-8, 9):
            r = a * a + b * b
            if r <= 68: v.box(a * .1, 10.5 + b * .1, -.4, a * .1 + .1, 10.6 + b * .1, -.32, '#2f3a3e' if r > 52 or (a == 0 and 0 <= b < 6) or (b == a and 0 < a < 5) else '#f0ead6')
    for x in (-1.75, 0, 1.75): kemer(v, x, .6, 1.8, .55, 2.3, N, CAMR(1) if x else (lambda i, j, k: hexc('#4a6a62') * (.8 + .25 * hs(i // 3, j // 5, 1)))); kemer(v, x, 3.9, 1.8, .5, 1.7, N, CAMR(2)); kemer(v, x, 6.4, 1.8, .45, 1.4, N, CAMR(3))
    v.box(-2.4, 3.2, 1.8, 2.4, 3.75, 1.95, '#2f4a46'); yazi(L, 'SANATORYUM', 0, 3.25, 1.95, '#ffe6b0', .1); [v.box(-1.6 - q * .3, 0, 1.8 + q * .3, 1.6 + q * .3, .6 - q * .15, 2.1 + q * .3, T) for q in range(4)]
    # kür balkonları ve zemin kemerleri
    for m in (-1, 1):
        for q in range(4):
            x = m * (3.9 + q * 1.85); kemer(v, x, .7, 0, .65, 2.0, N, CAMR(q)); [v.box(x - .45, y, .0, x + .45, y + 1.5, .05, CAMR(q + 9)) for y in (3.55, 5.75)]
        a, b = sorted((m * 2.8, m * 10.5))
        for y in (3.2, 5.4):
            v.box(a, y, 0, b, y + .15, 1.3, T); v.box(a, y + .85, 1.2, b, y + .95, 1.3, N); [v.box(a + q * .3, y + .15, 1.22, a + q * .3 + .06, y + .85, 1.28, '#dcd8ca') for q in range(int((b - a) / .3))]
        for q in range(5): x = a + .1 + q * (b - a - .3) / 4; v.box(x, .6, 1.15, x + .15, 7.4, 1.3, '#dcd8ca')
        v.box(a, 7.3, 0, b, 7.45, 1.4, '#96503c')
        for x in (m * 11.8, m * 13.8): [kemer(v, x, y, 1.4, .5, 1.6, N, CAMR(int(y * 3 + x))) for y in (.9, 3.4, 5.9)]
    for t, a in ((W + .2, 1), (-W - .2, -1)):
        for z in (-6.2, -4.0, -1.8, .3): [cam(v, z, y, t, .8, 1.3, 'x', None, N, ac=a, kirik=hs(int(z * 3), int(y), 4) > .6) for y in (1.0, 3.5, 6.0)]
    for q in range(70):          # dökülen sıva altında sarmaşık
        x, y = -14.8 + hs(q, 1) * 4.0, hs(q, 2) * 5.5 * (1 - hs(q, 1) * .7); v.box(x, y, 1.4, x + .35, y + .3, 1.55, ('#4c6a34', '#5c7a3c', '#3f5a2c')[q % 3])
    L.box(-2.55, 2.9, 1.8, -2.35, 3.15, 2.05, '#ffcf80'); L.box(2.35, 2.9, 1.8, 2.55, 3.15, 2.05, '#ffcf80'); doldur(v); return v, L


def yanik_kogus():
    v, L = Voxel(.1), Voxel(.1); W, D = 6.0, 6.0; IS = lambda i, j, k: hexc('#c9c2b2') * (.30 + .62 * min(1, abs(hs(i // 4, j // 5, k // 4, 5) * 1.3 - .1 - max(0, j - 14) * .012))); v.box(-W, 0, -D, W, 5.0, 0, IS); v.box(-W, 0, -D, W, .5, .1, BT('#5f5a52')); v.erase(-W + .4, 4.2, -D + .4, W - .4, 5.2, -.4); v.box(-W + .4, 4.0, -D + .4, W - .4, 4.2, -.4, '#14100e')
    for i in range(-60, 60):      # tırtıklı yanmış duvar başı
        h = 1.4 * hs(i // 3, 7) * hs(i // 9, 3); v.erase(i * .1, 5.0 - h, -.4, i * .1 + .1, 5.2, 0)
    for q in range(7): x = -5.2 + q * 1.6; v.line((x, 4.4, -.6), (x + .8 * (hs(q, 1) - .5), 5.8 - 1.2 * hs(q, 2), -3), '#1c1512', 2); q % 2 and v.line((x, 4.3, -5.4), (x, 5.6, -3), '#1c1512', 2)
    for x in (-4.6, -2.6, 2.6, 4.6):
        for y in (.9, 3.0):
            v.box(x - .5, y, 0, x + .5, y + 1.3, .08, '#0c0a09'); [v.box(x - .5 + q * .22, y, .08, x - .44 + q * .22, y + 1.3, .12, '#3a3f42') for q in range(5)]; [v.box(x - .45 + .15 * q, y + 1.3 + .2 * q, 0, x + .45 - .15 * q, y + 1.5 + .2 * q, .06, '#241d1a') for q in range(3)]
    v.box(-.95, 0, 0, .95, 2.4, .1, '#4a3a30'); v.box(-1.1, 1.1, .1, 1.1, 1.3, .22, '#7d8488'); v.box(-.15, .95, .1, .15, 1.45, .28, '#a8812e'); v.box(-.7, 2.6, .02, .7, 4.0, .14, '#2a211c'); yazi(L, '3', 0, 2.8, .14, '#d9c89c', .2)
    for t, a in ((W, 1), (-W, -1)): [cam(v, z, 1.0, t, .8, 1.3, 'x', None, '#4a443c', ac=a, kirik=True) for z in (-4.8, -2.8)]
    doldur(v); return v, L


def koy_evi(s=0, yikik=False):
    """taş köy evi: iki kat, dış merdiven, mavi kepenk, kiremit ya da kayrak çatı"""
    v = Voxel(.1); W, D = (2.4, 2.8, 2.2)[s % 3], 3.8; H = (4.0, 3.9, 2.4)[s % 3]; M = MOZ(('#a09a8c', '#8f8b82', '#aaa290')[s % 3], s); K = ('#3f6f8f', '#4a7a6a', '#7a4a3a')[s % 3]; v.box(-W, 0, -D, W, H, 0, M); v.box(-W, H / 2 + .05, 0, W, H / 2 + .15, .06, '#c4bca8') if H > 3 else None
    if yikik: v.erase(-.4, 1.6, -1.6, W + .1, H + .1, .1); v.box(-W, H - .4, -D, -.4, H - .3, 0, '#17130f'); [v.line((-.4 + q * .5, 1.6, -1.8), (-.2 + q * .5, 3.2 - q * .3, -2.6), '#4a3628', 2) for q in range(4)]; [v.box(x, 0, z, x + .5, .3 * hs(q, 5) + .1, z + .45, M) for q in range(22) for x, z in ((hs(q, 1) * 3 - .3, hs(q, 2) * 1.8),)]
    else:
        n = 13 if s % 3 < 2 else 10; f = KAY(s) if s % 3 == 1 else KR(s, '#9c5a42')
        for q in range(n): u = q * (D / 2 + .3) / n; v.box(-W - .25, H + q * .1, -D - .25 + u, W + .25, H + .1 + q * .1, .25 - u, f)      # beşik çatı
        for q in range(n): u = q * D / 2 / n; v.box(-W, H + q * .1, -D + u, -W + .15, H + .1 + q * .1, -u, M); v.box(W - .15, H + q * .1, -D + u, W, H + .1 + q * .1, -u, M)
        v.box(.9, H + .3, -2.9, 1.4, H + 1.9, -2.4, MOZ('#8f8578', 5)); v.box(.8, H + 1.9, -3.0, 1.5, H + 2.0, -2.3, '#6a6458')
    if H > 3:
        for q in range(9): v.box(-W - .9, 0, -.4 - q * .26, -W, .22 + q * .22, -.14 - q * .26, MOZ('#b0a894', 6))
        v.box(-W - .9, 1.9, -3.4, -W, 2.1, -2.7, '#6a4c36'); v.box(-W - .06, 2.1, -3.3, -W, 3.6, -2.6, K)
    px = (.9, -1.2, 0)[s % 3]; kemer(v, px, 0, 0, .5, 1.75, '#c4bca8', lambda i, j, k: hexc(K) * (.75 if i % 4 == 0 else 1)); [cam(v, x, .8, 0, .55, .7, kep=K, cer='#c4bca8', kirik=yikik) for x in ((-1.3,), (.9,), (-1.5, .95))[s % 3]]
    if H > 3 and not yikik: [cam(v, x, 2.5, 0, .55, .8, kep=K, cer='#c4bca8') for x in (-1.5, .6)]
    for t, a in ((W, 1),): [cam(v, z, y, t, .55, .7, 'x', None, '#c4bca8', ac=a, kirik=yikik) for z in (-3.0, -1.4) for y in ((.8, 2.5) if H > 3 and not yikik else (.8,))]
    for q in range(26 if s % 3 != 1 else 60): x, y = W - .9 + hs(q, 1, s) * .8, hs(q, 2, s) * H * .8; v.box(x, y, 0, x + .25, y + .25, .14, ('#4c6a34', '#5c7a3c', '#b8486a' if s % 3 == 2 else '#3f5a2c')[q % 3])
    [v.box(x, 0, .1, x + .3, .3, .4, '#a85a3c') or v.box(x - .05, .3, .05, x + .35, .55, .45, ('#c8405a', '#d8a030')[q]) for q, x in enumerate((px + .65, px - .95))]; doldur(v); return v


def dukkan(ad, s=0):
    v, L = Voxel(.1), Voxel(.1); W, D = 2.8, 3.8; v.box(-W, 0, -D, W, 2.7, 0, MOZ('#a8a192', 30 + s)); cati(v, -W, W, -D, 0, 2.7, 1.0, '#9c5a42', s, .3); [kemer(v, x, .2, 0, .6, 1.9, '#c4bca8', CAMR(s) if x else (lambda i, j, k: hexc('#6a4a34') * (.75 if i % 4 == 0 else 1))) for x in (-1.7, 0, 1.7)]
    for q in range(-6, 7): v.box(q * .42, 2.2, 0, q * .42 + .08, 2.28, 1.5, '#6a4c36')
    [v.box(x, 0, 1.35, x + .1, 2.2, 1.45, '#5a4030') for x in (-2.6, 2.5)]; [v.box((hs(q, 1, s) - .5) * 5.2, 2.2 - .2 * (hs(q, 3) > .8), hs(q, 2, s) * 1.5, (hs(q, 1, s) - .5) * 5.2 + .3, 2.4, hs(q, 2, s) * 1.5 + .3, ('#4c6a34', '#5c7a3c', '#3f5a2c')[q % 3]) for q in range(90)]
    v.box(-2.4, 2.35, 1.5, 2.4, 3.65, 1.6, '#3a4a44'); yazi(L, ad, 0, 2.5, 1.6, '#ffe6b0', .2); doldur(v); return v, L


def kilise():
    v, L = Voxel(.1), Voxel(.1); M = MOZ('#b0a894', 41); v.box(-2.6, 0, -6.4, 2.6, 3.4, 0, M); n = 20
    for q in range(n): u = q * 2.8 / n; v.box(-2.8 + u, 3.4 + q * .1, -6.6, 2.8 - u, 3.5 + q * .1, 0, KAY(8)); v.box(-2.6 + u, 3.4 + q * .1, -.3, 2.6 - u, 3.5 + q * .1, 0, M)
    v.box(-.9, 5.0, -.5, .9, 6.6, 0, M); v.erase(-.4, 5.5, -.5, .4, 6.3, 0); v.box(-.25, 5.6, -.4, .25, 6.1, -.1, '#a8812e'); v.box(-1.0, 6.6, -.6, 1.0, 6.75, .1, '#c4bca8'); v.box(-.06, 6.75, -.3, .06, 7.7, -.2, '#3f4548'); v.box(-.3, 7.25, -.3, .3, 7.37, -.2, '#3f4548')
    kemer(v, 0, 0, 0, .7, 2.2, '#c4bca8', lambda i, j, k: hexc('#5a3a28') * (.75 if i % 4 == 0 else 1))
    for a in range(-6, 7):
        for b in range(-6, 7):
            if a * a + b * b <= 36: v.box(a * .07, 3.5 + b * .07, 0, a * .07 + .07, 3.57 + b * .07, .06, '#c4bca8' if a * a + b * b > 24 else ('#a83a4a', '#3f6f8f', '#d8a030')[(a + b) % 3])
    for t, s_ in ((2.6, 1), (-2.6, -1)): [kemer(v, z, 1.0, t, .3, 1.5, '#c4bca8', lambda i, j, k: ('#a83a4a', '#3f6f8f', '#d8a030', '#4a7a6a')[(j // 3 + k // 2) % 4], 'x', s_) for z in (-5.2, -3.4, -1.6)]
    L.box(-.12, 2.4, .02, .12, 2.7, .2, '#ffcf80'); doldur(v); return v, L


def degirmen():
    """yel değirmeni: yuvarlak taş gövde, konik çatı, sekiz bezli kanat (kanatlar ayrı model)"""
    v = Voxel(.1); sil(v, 0, -2.4, 0, 5.4, 2.5, MOZ('#d8d2c2', 51), 2.0); sil(v, 0, -2.4, 5.4, 5.6, 2.2, '#8f8672')
    for q in range(20): sil(v, 0, -2.4, 5.6 + q * .1, 5.7 + q * .1, 2.3 - q * .11, lambda i, j, k: hexc('#8a6a44') * (.75 + .35 * hs(i // 2, j, k // 2)))
    kemer(v, 0, 0, .06, .5, 1.8, '#a89e8a', lambda i, j, k: hexc('#4a6a7a') * (.75 if i % 4 == 0 else 1)); [cam(v, x, y, .0, .4, .5, kep=None, cer='#a89e8a') for x, y in ((.9, 1.6), (-.2, 3.0))]; v.box(-.15, 4.7, -.6, .15, 5.0, .5, '#5a4030'); doldur(v)
    k = Voxel(.1); k.box(-.2, -.2, -.1, .2, .2, .2, '#5a4030')
    for q in range(8):
        a = q * math.pi / 4; c, s_ = math.cos(a), math.sin(a); k.line((0, 0, 0), (c * 3.2, s_ * 3.2, 0), '#6a4c36')
        for r in range(10, 31):
            for w in range(0, int((r - 8) * .5)): b = a + w * .1 / (r * .1) * .9; k.put(math.cos(b) * r * .1, math.sin(b) * r * .1, .02, '#e2dac6' if (r // 4 + q) % 5 else '#b8ad94') if not (q == 3 and r > 18) else None
    return v, k


def kucuk():
    M = {}
    # teras duvarı 4 m: örme taş, üstünde toprak ve ot; merdiven 3 m
    for n in range(2):
        v = Voxel(.1); v.box(-2, 0, -.5, 2, 1.5, .3, MOZ('#928d80', 60 + n)); v.box(-2, 1.5, -.9, 2, 1.7, .1, lambda i, j, k: hexc('#5a6a34') * (.8 + .4 * hs(i // 2, j, k // 2))); v.box(-2, 0, -.9, 2, 1.5, -.5, '#5a4a38')
        [v.box(x, 1.6 - .3 * (q % 3 == 0) - h, .05 + .15 * (q % 2), x + .25, 1.95 - h, .35, ('#5c7a3c', '#4c6a34', '#7a8a48', '#c8a03c' if n else '#8a6ab0')[q % 4]) for q in range(26) for x, h in ((-2 + hs(q, 1, n) * 3.8, .5 * hs(q, 2, n) * (q % 4 == 0)),)]; M['pmTeras%d' % n] = v
    v = Voxel(.1); [v.box(-1.6, 0, -1.6 + q * .4, 1.6, .16 - .015 * q, -1.3 + q * .4, MOZ('#b4ad9c', 70 + q)) for q in range(8)]; [v.box(x, 0, -1.7, x + .35, 1.7 - 0, -1.3, MOZ('#928d80', 80)) for x in (-1.95, 1.6)]; [v.box(x, 0, 1.2, x + .35, .8, 1.55, MOZ('#928d80', 81)) for x in (-1.95, 1.6)]; [v.box(x, 0, -1.3, x + .35, .6, 1.2, MOZ('#928d80', 82)) for x in (-1.95, 1.6)]; M['pmMerdiven'] = v
    # demir karyola: boş/dolu çarşaf; tekerlekli sandalye, paravan, serum
    for n in range(2):
        v = Voxel(.05); D = '#d8dcd6' if n == 0 else '#8a9490'; [v.box(x, 0, z, x + .05, h, z + .05, D) for x in (-.45, .4) for z, h in ((-.95, 1.05), (.9, .75))]; [v.box(-.45, y, z, .45, y + .05, z + .05, D) for z, y in ((-.95, 1.0), (-.95, .7), (.9, .7))]; [v.box(-.35 + q * .16, .4, -.95, -.31 + q * .16, 1.0, -.91, D) for q in range(5)]; v.box(-.42, .35, -.9, .42, .42, .9, '#6d7472')
        v.box(-.41, .42, -.88, .41, .56, .88, lambda i, j, k: hexc('#e6e2d6') * (.86 + .16 * hs(i // 4, j, k // 5, n))); v.box(-.3, .56, -.85, .3, .68, -.5, '#f0ece2')
        if n == 0: v.box(-.43, .5, -.35, .43, .62, .9, lambda i, j, k: hexc('#8fa69e') * (.8 + .25 * hs(i // 3, 1, k // 4)) if k < 14 else hexc('#e6e2d6'))
        else: v.box(-.2, .56, .1, .3, .575, .55, '#5a1f1a'); v.box(.2, .1, .3, .6, .5, .9, '#cfcabc')
        M['pmYatak%d' % n] = v
    v = Voxel(.05); [v.box(-.9 + q * .6, .05, -.02 + .1 * (q % 2), -.32 + q * .6, 1.6, .03 + .1 * (q % 2), lambda i, j, k: hexc('#cfd8d0') * (.82 + .2 * hs(i // 3, j // 8, 1))) for q in range(3)]; [v.box(-.93 + q * .6, 0, 0, -.88 + q * .6, 1.68, .08, '#8d9296') for q in range(4)]; M['pmParavan'] = v
    v = Voxel(.05); v.box(-.28, .45, -.25, .28, .52, .25, '#5a3a2c'); v.box(-.28, .52, -.28, .28, 1.0, -.22, '#5a3a2c'); [v.box(x, .7, -.25, x + .05, .74, .25, '#8d9296') for x in (-.33, .28)]; [v.box(x, .35 + math.sin(a * .3) * .32, math.cos(a * .3) * .32, x + .05, .4 + math.sin(a * .3) * .32, math.cos(a * .3) * .32 + .05, '#2c3236') for x in (-.38, .33) for a in range(21)]; v.box(-.25, .15, .35, .25, .2, .55, '#8d9296'); M['pmSandalye'] = v
    v, L = Voxel(.05), Voxel(.05); v.box(-.4, 0, -.3, .4, .7, .3, ONB('#6a4430', 3)); v.box(-.25, .7, -.22, .25, .9, .22, '#5a3424'); v.box(-.2, .9, -.2, .2, .93, .2, '#17181a'); v.line((.1, .95, -.15), (.15, 1.2, -.2), '#c9a24a', 1)
    for q in range(12):
        r = .06 + q * .028
        for a in range(40): t = a * .157; v.put(.15 + math.cos(t) * r, 1.22 + math.sin(t) * r + q * .02, -.2 + q * .035, '#d8aa44' if q % 3 else '#a87a28')
    L.box(-.38, .72, .24, -.3, .8, .3, '#ffcf80'); M['pmGramofon'], M['pmGramofonL'] = v, L
    # fıskiyeli havuz, dökme demir bahçe çiti, kapı
    v = Voxel(.1); sil(v, 0, 0, 0, .5, 2.6, MOZ('#b8b2a2', 90), ic=.4); sil(v, 0, 0, .2, .3, 2.3, '#4a8a96', ic=3); sil(v, 0, 0, .2, 1.3, .3, '#b8b2a2', ic=1); sil(v, 0, 0, 1.3, 1.45, .9, '#b8b2a2', ic=1); sil(v, 0, 0, 1.45, 1.5, .75, '#4a8a96', ic=1); sil(v, 0, 0, 1.45, 2.1, .15, '#b8b2a2', ic=1); M['pmHavuz'] = v
    v = Voxel(.05); v.box(-1, 0, -.12, 1, .4, .12, MOZ('#9a9486', 91)); [v.box(-1 + q * .2, .4, -.02, -.96 + q * .2, 1.55 + .12 * (q % 2), .02, '#23282a') for q in range(10)]; [v.box(-1, y, -.03, 1, y + .05, .03, '#23282a') for y in (.6, 1.35)]; M['pmCit'] = v
    v, L = Voxel(.1), Voxel(.1); [(v.box(x, 0, -.4, x + .8, 2.8, .4, MOZ('#b0a894', 92)), v.box(x - .1, 2.8, -.5, x + .9, 3.0, .5, '#c4bca8'), sil(v, x + .4, 0, 3.0, 3.4, .3, '#c4bca8', ic=1)) for x in (-2.8, 2.0)]
    for q in range(-20, 21): y = 3.2 + 1.0 * math.sqrt(max(0, 1 - (q / 20) ** 2)); v.box(q * .1, y, -.05, q * .1 + .1, y + .1, .05, '#23282a'); v.box(q * .1, 3.1, -.05, q * .1 + .1, 3.2, .05, '#23282a')
    v.box(-2.4, 3.55, .5, 2.4, 4.25, .62, '#2f4a46'); yazi(L, 'PANEMATİKOS', 0, 3.7, .7, '#ffe6b0', .1); [v.box(-2.0 - 0, .2, .4 + q * .2, -1.95, 2.3, .45 + q * .2, '#23282a') for q in range(9)]; [v.box(1.95, .2, .4 + q * .2, 2.0, 2.3, .45 + q * .2, '#23282a') for q in range(9)]; M['pmKapi'], M['pmKapiL'] = v, L
    # köy kuyusu, çamaşır ipi, sera, el arabası, cam kırığı, kuru yaprak
    v = Voxel(.1); sil(v, 0, 0, 0, .9, 1.0, MOZ('#a09a8c', 93), ic=.35); sil(v, 0, 0, .3, .35, .7, '#1c2a30', ic=2); [v.box(x, .5, -.08, x + .15, 2.2, .08, '#5a4030') for x in (-1.0, .85)]; boru = CM.boru; boru(v, (-.9, 1.7, 0), (.9, 1.7, 0), .12, '#7a5a3c'); [v.box(-1.2, 2.2 + q * .1, -.8 + q * .13, 1.2, 2.3 + q * .1, .8 - q * .13, KR(q, '#9c5a42')) for q in range(6)]; v.box(-.05, 1.0, -.05, .05, 1.7, .05, '#b8a47a'); v.box(-.15, .8, -.15, .15, 1.1, .15, '#8d9296'); M['pmKuyu'] = v
    v = Voxel(.05); [v.box(x, 0, -.05, x + .08, 1.9, .05, '#5a4030') for x in (-1.9, 1.85)]; v.box(-1.9, 1.75, -.02, 1.9, 1.78, .02, '#cfc6ae'); [v.box(-1.7 + q * .72, 1.75 - h, -.02, -1.15 + q * .72, 1.75, .03, lambda i, j, k, q=q: hexc(('#eeeae0', '#dfe4e0', '#e8dcc8', '#eeeae0', '#c8d4d8')[q]) * (.84 + .18 * hs(i // 2, j // 6, q))) for q, h in enumerate((1.1, .9, 1.2, .7, 1.0))]; M['pmCamasir'] = v
    v = Voxel(.1); G = lambda i, j, k: '#e2e6e0' if i % 9 == 0 or k % 9 == 0 or j % 9 == 0 else (None if hs(i // 9, j // 9, k // 9, 8) > .74 else '#8fb8b0'); v.box(-3.4, 0, -4.4, 3.4, .5, 0, MOZ('#a8a192', 94)); v.box(-3.4, .5, -.1, 3.4, 2.2, 0, G); v.box(-3.4, .5, -4.4, 3.4, 2.2, -4.3, G); v.box(-3.4, .5, -4.4, -3.3, 2.2, 0, G); v.box(3.3, .5, -4.4, 3.4, 2.2, 0, G)
    for q in range(12): u = q * 2.2 / 12; v.box(-3.4, 2.2 + q * .1, -4.4 + u, 3.4, 2.3 + q * .1, -4.2 + u, G); v.box(-3.4, 2.2 + q * .1, -.2 - u, 3.4, 2.3 + q * .1, -u, G)
    [v.box(-3.0 + hs(q, 1) * 6, .5, -4.0 + hs(q, 2) * 3.4, -2.6 + hs(q, 1) * 6, .8 + hs(q, 3) * 1.2, -3.6 + hs(q, 2) * 3.4, ('#4c6a34', '#5c7a3c', '#a8405a', '#3f5a2c')[q % 4]) for q in range(46)]; v.box(-.5, 0, 0, .5, 2.0, .06, '#5a7a72'); M['pmSera'] = v
    v = Voxel(.05); [v.box(x, 0, z, x + .06 + .1 * hs(q, 3), .02 + .03 * hs(q, 5), z + .06 + .08 * hs(q, 4), ('#b8d0d4', '#8fb0b8', '#dfeaea')[q % 3]) for q in range(60) for x, z in (((hs(q, 1) - .5) * 2.4, (hs(q, 2) - .5) * 1.6),)]; M['pmCam'] = v
    v = Voxel(.05); [v.box(x, 0, z, x + .12, .03 + .04 * hs(q, 5), z + .1, ('#a8703a', '#8a5a2c', '#c08a3c', '#7a5a34')[q % 4]) for q in range(110) for x, z in (((hs(q, 1, 3) - .5) * 2.8, (hs(q, 2, 3) - .5) * 2.0),)]; M['pmYaprak'] = v
    v = Voxel(.1); v.box(-.5, 0, -.5, .5, .9, .5, MOZ('#b8b2a2', 95)); v.box(-.6, .9, -.6, .6, 1.05, .6, '#c4bca8'); v.box(-.25, 1.05, -.2, .25, 2.0, .2, '#d8d4c8'); v.box(-.35, 1.6, -.15, .35, 1.9, .15, '#d8d4c8'); v.box(-.16, 2.0, -.16, .16, 2.4, .16, '#d8d4c8'); M['pmHeykel'] = v
    # plak, çan direği, kediotu, kapalı bahçe kapısı, şapel kapısının kalası
    v = Voxel(.05); v.box(-.3, 0, -.05, .3, .6, .05, '#a83a2e'); v.box(-.2, .15, .05, .2, .5, .07, '#ead9ae')
    for a in range(-7, 8):
        for b in range(-7, 8):
            if a * a + b * b <= 50: v.put(.12 + a * .04, .45 + b * .04, -.08, '#c8a03c' if a * a + b * b < 5 else ('#17181a' if (a * a + b * b) // 9 % 2 else '#2a2c30'))
    M['pmPlak'] = v
    v = Voxel(.1); v.box(-.6, 0, -.4, .6, .9, .4, MOZ('#b0a894', 97)); v.box(-.7, .9, -.5, .7, 1.05, .5, '#c4bca8'); [v.box(x, 1.05, -.15, x + .2, 2.0, .15, MOZ('#b0a894', 98)) for x in (-.6, .4)]; v.box(-.7, 2.0, -.25, .7, 2.2, .25, KR(3, '#9c5a42'))      # taş ayaklı bahçe çanı
    for q, u in enumerate((.32, .3, .26, .24, .2, .14)): sil(v, 0, 0, 1.25 + q * .1, 1.35 + q * .1, u, '#c9983a' if q else '#8a6424', ic=.3)
    M['pmIp'] = v
    v = Voxel(.05); v.box(-.5, 0, -.25, .5, .25, .25, '#8a4a34'); [v.line((x, .25, z), (x + .1 * (hs(q, 3) - .5), .6 + .3 * hs(q, 4), z), '#4c6a34', 1) or v.box(x - .06, .6 + .3 * hs(q, 4), z - .06, x + .08, .75 + .3 * hs(q, 4), z + .08, ('#c79ad8', '#e0c0ea', '#a878c0')[q % 3]) for q in range(16) for x, z in (((hs(q, 1) - .5) * .85, (hs(q, 2) - .5) * .4),)]; M['pmOt'] = v
    v = Voxel(.05); [v.box(-1.95 + q * .195, .2, -.03, -1.9 + q * .195, 2.3 + .25 * math.sin(q / 20 * math.pi), .03, '#23282a') for q in range(21)]; [v.box(-2, y, -.04, 2, y + .08, .04, '#23282a') for y in (.3, 1.2, 2.1)]; v.box(-.25, 1.0, .02, .25, 1.4, .12, '#a8812e'); [v.box(-.9 + q * .1, .95 + .06 * (q % 2), .05, -.82 + q * .1, 1.05 + .06 * (q % 2), .12, '#8d9296') for q in range(19)]; M['pmKapiK'] = v
    v = Voxel(.1); v.box(-1.1, .9, .06, 1.1, 1.2, .25, '#6a4c36'); v.box(-1.0, 1.7, .06, 1.0, 1.95, .2, '#7a5a40'); M['pmKalas'] = v
    # çınar, servi
    tac = None
    v = Voxel(.2); v.box(-.5, 0, -.5, .5, 2.6, .5, lambda i, j, k: hexc('#a89a80' if hs(i, j // 3, k) > .4 else '#7d7260')); [v.line((0, 2.0, 0), (x, 4.2, z), '#8f826a', 2) for x, z in ((2.2, .4), (-2.2, .6), (.4, -2.2), (-.6, 2.0))]
    for j in range(13, 32):
        y = j * .2; R = 3.3 * math.sqrt(max(0, 1 - ((y - 4.4) / 1.9) ** 2)); n = int(R / .2) + 2
        for a in range(-n, n + 1):
            for b in range(-n, n + 1):
                r = math.hypot(a, b) * .2; k = hs(a // 3, j // 3, b // 3, 7); e = R * (.78 + .36 * k)
                if r <= e and (r > R - .9 or y > 5.6) and hs(a // 2, j // 2, b // 2, 9) > .08: v.v[(a, j, b)] = hexc(('#4f6e30', '#44622c', '#66793a', '#7f7836')[int(hs(a // 2 + 5, j // 2, b // 2, 5) * 3.99)]) * (.68 + .12 * (y - 2.6) + .1 * hs(a, j, b))
    M['pmCinar'] = v
    for n in range(2):
        v = Voxel(.2); v.box(-.2, 0, -.2, .2, .8, .2, '#6a5240'); H = 5.6 + n * 1.2
        for j in range(3, int(H / .2)):
            y = j * .2; R = .85 * math.sin(min(1, (y - .4) / (H - .3)) ** .6 * math.pi) ** .8 if y < H else 0; m = int(R / .2) + 2
            for a in range(-m, m + 1):
                for b in range(-m, m + 1):
                    if math.hypot(a, b) * .2 <= R * (.82 + .3 * hs(a, j // 2, b, n)): v.v[(a, j, b)] = hexc(('#2f4a2c', '#3a5a34', '#28402a')[int(hs(a, j // 2, b, 3 + n) * 2.99)]) * (.75 + .06 * y + .1 * hs(a, j, b))
        M['pmServi%d' % n] = v
    return M


if __name__ == '__main__':
    M = kucuk(); AD = kucukler(); KK = KS.kucuk(); M.update({k: AD[k] for k in ('adBank', 'adKonteyner', 'adBisiklet', 'adLamba', 'adLambaL', 'adKasa', 'adMasa', 'adKaya0', 'adKaya1')}); M.update({k: KK[k] for k in ('ksMezar', 'ksTasDuvar', 'ksDirek', 'ksSalincak')})
    M.update({'pmEv%d' % s: koy_evi(s) for s in range(3)}); M['pmEvY'] = koy_evi(0, True); M['pmDegirmen'], M['pmKanat'] = degirmen()
    for ad, r in (('pmSan', sanatoryum()), ('pmYanik', yanik_kogus()), ('pmKilise', kilise()), ('pmKahve', dukkan('KAHVE', 1)), ('pmFirin', dukkan('FIRIN', 2)), ('pmBekci', dukkan('BEKÇİ', 3))): M[ad], M[ad + 'L'] = r
    yaz_glb({k: m for k, m in M.items() if m.v}, sys.argv[1])
