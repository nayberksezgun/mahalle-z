#!/usr/bin/env python3
"""Yan bölgelerin simge yapıları (ya...) -> ham glb; bölge başına paket: yan_paket.py. Kök: yapılarda ön cephenin ortası (bina -z yönünde), küçüklerde taban ortası. Kullanım: python3 yan_model.py <ham.glb>"""
import sys, math
from voxel_modeller import hexc, yaz_glb
from vadi_model import TAHTA, DIK, CA, besik, baca, OLUK, MOZ, cam, kapi, siva, boru, hs, KR, yazi, Voxel, doldur
import kasaba_model as KS
import celik_model as CM
sil = lambda v, x, z, r, y0, y1, c: CM.sil(v, x, z, y0, y1, r, c, ic=99)
AH = '#4f3626'
KAYA = lambda c='#85807a', s=0: (lambda i, j, k: hexc('#5c6a3c' if j > 6 and hs(i // 3, j // 3, k // 3, s + 5) > .9 else c) * (.68 + .4 * hs(i // 4, j // 3, k // 4, s)))
BET = lambda c='#8b8c88', s=0: (lambda i, j, k: hexc(c) * (.84 + .2 * hs(i // 6, j // 6, k // 6, s)) * (.76 if hs(i // 3, 7, k // 3, s) > .86 else 1))
OT = lambda s=0, c='#4c6a34': (lambda i, j, k: hexc(c) * (.72 + .45 * hs(i // 2, j // 2, k // 2, s)))


# ------------------------------------------------------------ sisli koru
def kutukev(s=0):
    """kütük ev: üst üste yuvarlak tomruklar, yosunlu dik çatı, sundurma"""
    v = Voxel(.1); W, D = (2.6, 3.0, 2.3)[s], (4.0, 4.2, 3.6)[s]; T = lambda i, j, k: hexc(('#6b4a30', '#75563a', '#5e4430')[s]) * (.55 if j % 4 == 0 else (.95, 1.1, .82)[j % 4 - 1]) * (.86 + .2 * hs((i + k) // 11, j // 4, s))
    v.box(-W - .1, 0, -D - .1, W + .1, .4, .1, MOZ('#7d786c', s)); v.box(-W, .4, -D, W, 2.7, 0, T); [v.box(x, .4, z, x + .3, 2.7, z + .3, lambda i, j, k: hexc('#8f6c48') * (.6 if j % 4 == 0 else 1)) for x in (-W - .1, W - .2) for z in (-D - .1, -.2)]
    besik(v, W, D, 2.7, (2.3, 2.0, 2.5)[s], CA['m'](s), s, .7, T, s % 2); baca(v, W - 1.2, -D + .8, 3.2, 5.6); px = (-1.2, .3, 0)[s]; kapi(v, px, 1.0, 1.8, 0, ('#4a6a4a', '#7a3a2c', '#3f6078')[s]); [cam(v, x, 1.1, 0, .7, .8, kep=None, cer='#3a2a1c') for x in ((.7,), (-2.1, 1.7), (-1.7, 1.2))[s]]
    for q, a in ((W, 1), (-W, -1)): cam(v, -2.4, 1.1, q, .7, .8, 'x', None, '#3a2a1c', ac=a)
    v.box(-W, 0, 0, W, .3, 1.0, TAHTA('#6a4c34', s)); [v.box(x, .3, .85, x + .14, 2.4, 1.0, AH) for x in (-W, W - .14)]
    for k in range(13): v.box(-W - .2, 2.65 - k * .03, k * .1, W + .2, 2.75 - k * .03, .1 + k * .1, CA['m'](s))
    [boru(v, (-W + .2 + q * .2, .4 + (q % 3) * .18, .1), (-W + .2 + q * .2, .4 + (q % 3) * .18, .7), .09, ('#8f6c48', '#7a5a3c')[q % 2]) for q in range(5) if s != 0]; doldur(v); return v


def hizar():
    """kereste atölyesi: açık sundurma, dev testere, tomruk ve tahta istifleri"""
    v = Voxel(.1); W, D = 5.0, 5.6; v.box(-W, 0, -D, W, .15, 0, TAHTA('#6a553c', 2)); [v.box(x, .1, z, x + .3, 3.4, z + .3, DIK('#5a3f2a', 3)) for x in (-W, -1.8, 1.5, W - .3) for z in (-D, -.4)]; v.box(-W, .1, -D, W, 3.4, -D + .15, DIK('#7a5a3c', 4)); v.box(-W, .1, -D, -W + .15, 2.2, -2, DIK('#6e5236', 5))
    for k in range(int((D + .8) / .1)): z = -D - .3 + k * .1; y = 4.3 - abs(z + D / 2) * .42; v.box(-W - .4, y - .1, z, W + .4, y + .1, z + .1, OLUK('#6f6258', 6))
    v.box(-2.6, .7, -3.2, 2.8, .9, -2.0, TAHTA('#8a6a44', 7)); [v.box(x, .1, z, x + .2, .7, z + .2, AH) for x in (-2.6, .0, 2.6) for z in (-3.2, -2.2)]
    for q in range(60): t = q / 60 * 6.283; [v.put(.3 + math.cos(t) * r, 1.0 + math.sin(t) * r, -2.6, '#c4cbcb' if r > .5 else '#8f989c') for r in (.1, .2, .3, .4, .5, .6, .7, .8, .85 + .1 * (q % 2)) if 1.0 + math.sin(t) * r > .9]
    boru(v, (-2.3, 1.15, -2.6), (-.7, 1.15, -2.6), .26, '#8f6c48'); [v.box(3.2, .15 + q * .16, -3.6, 4.6, .27 + q * .16, -.8, ('#c49a62', '#b0854e', '#d0aa74')[q % 3]) for q in range(8)]
    [boru(v, (-4.6, .35 + (q // 4) * .42, -1.5 + (q % 4) * .46 + (q // 4) * .2 - .4), (-2.9, .35 + (q // 4) * .42, -1.5 + (q % 4) * .46 + (q // 4) * .2 - .4), .21, ('#7a5a3c', '#8f6c48', '#6b4a30')[q % 3]) for q in range(7)]; v.box(-.4, .15, -1.8, 1.2, .5, -1.0, lambda i, j, k: hexc('#c9a870') * (.8 + .3 * hs(i, j, k, 2)) if hs(i, 1, k, 3) > j * .14 - .1 else None)
    v.box(-2.4, 2.6, -.42, 2.4, 3.3, -.3, TAHTA('#3f5a3f', 3, 8)); yazi(v, 'KERESTE', 0, 2.72, -.3, '#e8dcb8', .1); return v


# ------------------------------------------------------------ kurt deresi
def cokukyol(s=0):
    """çökmüş yol köprüsü: kırık tabliye boşluğa sarkıyor, demirleri dışarıda. Yol +z yönünden gelir, kök kırık uçtan 6 m geride"""
    v = Voxel(.1); A = lambda i, j, k: hexc('#43444a') * (.86 + .2 * hs(i // 5, 0, k // 5, s))
    for k in range(60):
        z = 0 - k * .1; u = 2.6 - (1.8 * hs(k // 6, 1, s) if k > 40 else 0); u2 = 2.6 - (1.8 * hs(k // 5, 2, s) if k > 42 else 0); d = max(0, k - 34) * .012; v.box(-u, .02 - d, z - .1, u2, .22 - d, z, A); k % 14 < 7 and v.box(-.1, .2 - d, z - .1, .1, .24 - d, z, '#b9b49c')
        k < 46 and [v.box(x, .2 - d, z - .1, x + .2, .9 - d, z, BET('#8f8d84', 3)) for x in (-2.7, 2.5) if hs(k // 9, x > 0, s) > .2 or k < 20]
    for q in range(9): x = -2 + q * .5; v.line((x, .0, -5.2), (x + .2, -.0 + .3 * hs(q, 2), -6.0 - .8 * hs(q, 3)), '#7a4a30', 1)
    [v.box(-3.2 + hs(q, 1) * 6.4, 0, -4.8 - hs(q, 2) * 1.4, -2.9 + hs(q, 1) * 6.4, .2 + .3 * hs(q, 3), -4.4 - hs(q, 2) * 1.4, BET('#7d7b74', q)) for q in range(9)]; return v


def asma():
    """kopmuş asma köprü: iki direk, sarkan halatlar, birkaç tahta (derenin bir yakası)"""
    v = Voxel(.1); [v.box(x, 0, -.2, x + .3, 3.0, .1, DIK('#6a4630', 2)) for x in (-1.1, .8)]; v.box(-1.1, 2.6, -.15, 1.1, 2.8, .05, AH); [v.line((x, 2.7, .0), (x * 1.5, .1, 2.0), '#a08a5a', 1) for x in (-1.0, .95)]
    for q in range(16): z = -.2 - q * .3; y = .4 - .1 * q if q > 9 else .35 - .02 * q * q * .2; [v.box(x, max(.02, 2.5 - q * .19), z - .3, x + .1, max(.12, 2.6 - q * .19), z, '#a08a5a') for x in (-1.0, .95)]; q < 9 and hs(q, 4) > .25 and v.box(-.9, max(.02, y), z - .2, .9, max(.1, y + .08), z, TAHTA('#7a5a3c', q, 5))
    return v


def inmagara():
    """kurt ini: kayaların arasında kara ağız, kemikler"""
    v = Voxel(.1)
    for x, z, w, h, d, q in ((-2.4, -1.6, 1.9, 2.6, 2.6, 1), (2.3, -1.8, 2.0, 2.9, 2.8, 2), (0, -2.6, 2.6, 3.4, 2.6, 3), (-1.1, -3.8, 2.4, 2.8, 2, 4), (1.4, -3.9, 2.2, 3.1, 2, 5)):
        for j in range(int(h / .1)): t = j / (h / .1); e = .5 * t * t + .25 * hs(j // 4, q); v.box(x - w / 2 * (1.1 - e), j * .1, z - d / 2 * (1.1 - e), x + w / 2 * (1.1 - e * .9), j * .1 + .1, z + d / 2 * (1.1 - e * .9), KAYA('#7d7a74', q))
    v.box(-1.5, 1.7, -2.2, 1.5, 2.5, -.7, KAYA('#77736c', 8)); v.erase(-1.0, 0, -2.4, 1.0, 1.5, .5); v.erase(-.7, 1.5, -2.4, .7, 1.7, .5); v.box(-1.1, 0, -2.5, 1.1, 1.8, -2.3, '#0c0b0c'); [v.box(-1.4 + hs(q, 1) * 2.6, 0, .1 + hs(q, 2) * 1.2, -1.1 + hs(q, 1) * 2.6, .08, .2 + hs(q, 2) * 1.2, '#d8d2bc') for q in range(8)]; v.box(.5, 0, .5, .8, .22, .8, '#d8d2bc'); return v


# ------------------------------------------------------------ belediye
def konakbel():
    """ilçe belediyesi: sütunlu giriş, geniş merdiven, saatli orta kule, bayrak direkleri"""
    v = Voxel(.1); W, D, B = 7.4, 6.4, siva('#d6c8a6', ('#9a7a5c', '#8f6f55'), 4, .04); v.box(-W - .1, 0, -D, W + .1, .8, 0, MOZ('#8f887a', 2)); v.box(-W, .8, -D, W, 7.0, 0, B); v.box(-W - .15, 3.8, -D, W + .15, 4.05, .15, '#efe6cc'); v.box(-W - .3, 7.0, -D - .1, W + .3, 7.35, .3, '#efe6cc'); v.box(-W, 7.35, -D, W, 7.5, 0, BET('#7a756a', 3)); v.box(-W - .1, 7.35, -.2, W + .1, 7.9, 0, B); [v.box(x, 7.35, -.24, x + .3, 8.1, .1, '#efe6cc') for x in (-W - .1, -4.6, -2.6, 2.3, 4.3, W - .2)]
    for x in (-6.6, -5.2, -3.8, 3.0, 4.4, 5.8): cam(v, x, 1.6, 0, .8, 1.5, kep=None, cer='#efe6cc', kirik=x in (4.4,)); cam(v, x, 4.7, 0, .8, 1.5, kep='#5a6a5a', cer='#efe6cc')
    [cam(v, x, 4.7, 0, .8, 1.6, kep=None, cer='#efe6cc') for x in (-1.6, -.4, .8)]; v.box(-2.6, 0, 0, 2.6, .8, 1.6, MOZ('#a39c8c', 6)); [v.box(-2.6, 0, 1.6 + q * .25, 2.6, .7 - q * .2, 1.85 + q * .25, '#b9b2a0') for q in range(4)]
    for x in (-2.4, -1.0, .7, 2.1): sil(v, x + .15, 1.3, .2, .8, 3.7, '#ece4cf'); v.box(x - .1, .8, 1.05, x + .4, 1.0, 1.55, '#d8cfb8'); v.box(x - .1, 3.5, 1.05, x + .4, 3.8, 1.55, '#d8cfb8')
    v.box(-2.8, 3.8, 0, 2.8, 4.2, 1.8, '#efe6cc'); [v.box(-2.8 + q * .28, 4.2 + q * .1, 0, 2.8 - q * .28, 4.3 + q * .1, 1.7, B) for q in range(9)]; kapi(v, -.9, 1.8, 2.4, .02, '#6a3a24', True); v.box(-2.6, 3.86, 1.8, 2.6, 4.16, 1.86, '#4a3a2c')
    v.box(-1.5, 7.0, -3.6, 1.5, 10.6, -.6, B); v.box(-1.7, 10.6, -3.8, 1.7, 10.9, -.4, '#efe6cc'); [v.box(-1.6 + q * .2, 10.9 + q * .2, -3.7 + q * .2, 1.6 - q * .2, 11.1 + q * .2, -.5 - q * .2, KR(5, '#4f6a62')) for q in range(8)]; v.box(-.05, 12.4, -2.15, .05, 13.4, -2.05, '#c9a24a')
    for q in range(24): t = q / 24 * 6.283; [v.box(math.cos(t) * r - .06, 9.3 + math.sin(t) * r - .06, -.6, math.cos(t) * r + .06, 9.3 + math.sin(t) * r + .06, -.5, '#efe6cc' if r < .8 else '#4a3a2c') for r in (.0, .15, .3, .45, .6, .7, .85)]
    v.line((0, 9.3, -.46), (0, 9.85, -.46), '#2a2420', 1); v.line((0, 9.3, -.46), (.4, 9.1, -.46), '#2a2420', 1); [(v.box(x, 0, 2.6, x + .1, 5.6, 2.7, '#b9c0c4'), v.box(x + .1, 4.5, 2.62, x + 1.2, 5.3, 2.68, '#b8302a' if x < 0 else '#4a6a8a')) for x in (-5.6, 4.6)]; doldur(v); return v


def anit():
    """meydan anıtı: basamaklı kaide, göğe uzanan taş dikilitaş, çelenk"""
    v = Voxel(.1); [v.box(-1.8 + q * .4, q * .25, -1.8 + q * .4, 1.8 - q * .4, .25 + q * .25, 1.8 - q * .4, MOZ('#a39c8c', q)) for q in range(3)]; v.box(-.7, .75, -.7, .7, 2.0, .7, MOZ('#b5ad9a', 5)); [v.box(-.45 + q * .06, 2.0 + q * .9, -.45 + q * .06, .45 - q * .06, 2.9 + q * .9, .45 - q * .06, BET('#c4bca8', 6)) for q in range(5)]; v.box(-.15, 6.5, -.15, .15, 6.9, .15, '#c9a24a'); v.box(-.5, 1.1, .7, .5, 1.7, .78, '#8a6a3a')
    for q in range(20): t = q / 20 * 6.283; v.box(math.cos(t) * .5 - .1, .95 + math.sin(t) * .45, .85, math.cos(t) * .5 + .1, 1.1 + math.sin(t) * .45, 1.0, ('#4c6a34', '#5f7f3a', '#a83a30')[q % 3])
    return v


# ------------------------------------------------------------ yeşilköy
def bostan(s=0):
    """evlek: toprak sırtlar üstünde sebzeler"""
    v = Voxel(.1); v.box(-1.9, 0, -1.2, 1.9, .08, 1.2, lambda i, j, k: hexc('#5a4030') * (.8 + .3 * hs(i // 2, j, k // 2, s)))
    for q in range(4):
        z = -.95 + q * .6; v.box(-1.8, .08, z, 1.8, .2, z + .3, lambda i, j, k: hexc('#6a4a34') * (.8 + .3 * hs(i // 2, j, k, s)))
        for n in range(9):
            x = -1.65 + n * .38
            if hs(q, n, s) < .18: continue
            if s == 0: v.box(x, .2, z, x + .3, .4, z + .3, OT(q + n, '#5f8a3a')); hs(n, q, 5) > .5 and v.box(x + .1, .4, z + .1, x + .2, .5, z + .2, '#9ac05a')
            elif s == 1: v.box(x + .1, .2, z + .1, x + .2, 1.1, z + .2, '#8a6a44'); v.box(x, .4, z, x + .3, 1.0, z + .3, lambda i, j, k: None if hs(i, j // 2, k, n) > .7 else hexc('#4c7a34') * (.8 + .3 * hs(i, j // 3, k))); [v.box(x + .3 * hs(n, t), .5 + .4 * hs(n, t, 2), z + .25, x + .1 + .3 * hs(n, t), .62 + .4 * hs(n, t, 2), z + .35, '#c9402c') for t in range(2)]
            else: v.box(x + .1, .2, z + .1, x + .2, 1.3 + .3 * hs(n, q), z + .2, '#7a9a4a'); v.box(x, .6, z + .1, x + .3, .7, z + .2, '#6a8a3a'); v.box(x + .1, .9, z + .15, x + .2, 1.2, z + .3, '#e0b84a')
    return v


def korkuluk():
    v = Voxel(.1); v.box(-.05, 0, -.05, .05, 1.9, .05, AH); v.box(-.8, 1.3, -.05, .8, 1.4, .05, AH); v.box(-.3, .7, -.15, .3, 1.45, .15, lambda i, j, k: hexc('#a83a30' if (i // 2 + j // 2) % 2 else '#7a2a24')); v.box(-.7, 1.2, -.1, .7, 1.5, .1, lambda i, j, k: hexc('#a83a30' if (i // 2 + j // 2) % 2 else '#7a2a24')); v.box(-.2, 1.5, -.2, .2, 1.9, .2, '#d8c08a'); v.box(-.35, 1.9, -.35, .35, 1.96, .35, '#8a6a3a'); v.box(-.2, 1.95, -.2, .2, 2.2, .2, '#9a7a44'); [v.box(x, 1.65, .2, x + .1, 1.75, .22, '#2a2420') for x in (-.15, .06)]; return v


# ------------------------------------------------------------ karanlık koru
def devagac(s=0):
    """yüzyıllık dev ağaç: kalın gövde, yılankavi kökler, kovuk"""
    v = Voxel(.2); K = lambda i, j, k: hexc('#4c5a34' if hs(i // 2, j // 3, k // 2, s) > .84 else '#4a3626') * (.6 if (i + k + j // 5) % 4 == 0 else .82 + .3 * hs(i // 2, j // 6, k // 2, s)); H = 6 + s * .8
    for j in range(int(H / .2)): y = j * .2; r = 1.35 - y * .09 + 1.1 * max(0, 1 - y / 1.6) ** 2; sil(v, .25 * math.sin(y * .5 + s), .2 * math.cos(y * .4), r, y, y + .2, K)
    for q in range(6): t = q * 1.047 + s; [sil(v, math.cos(t + d * .12) * (1.2 + d * .4), math.sin(t + d * .12) * (1.2 + d * .4), .42 - d * .07, 0, .7 - d * .14, K) for d in range(5)]
    for q in range(5): t = q * 1.26 + s; y = H * .55 + q * .25; v.line((0, y, 0), (math.cos(t) * 2.6, y + 1.0, math.sin(t) * 2.6), '#4a3626', 2)
    L_ = lambda n: (lambda i, j, k: hexc('#24401f' if hs(i // 4, j // 3, k // 4, n) > .4 else '#1b3219') * (.75 + .45 * hs(i // 3, j // 2, k // 3, n)))
    for q in range(6): t = q * 1.26 + s; y = H * .62 + (q % 2) * .7 if q < 5 else H * .85; R = 2.0; cx, cz = (math.cos(t) * 2.2, math.sin(t) * 2.2) if q < 5 else (0, 0); [sil(v, cx, cz, R * math.sqrt(max(.05, 1 - (d / 1.3) ** 2)), y + 1.2 + d, y + 1.4 + d, L_(q)) for d in [-1.2 + a * .2 for a in range(13)]]
    v.box(-.5, .6, .9, .5, 2.2, 1.8, lambda i, j, k: '#120d0a' if k < 7 else None); return v


def maden():
    """terk edilmiş maden ağzı: kütük çatkı, ray, devrilmiş vagonet, tehlike levhası; parlayan ikizi fener"""
    v, L = Voxel(.1), Voxel(.1)
    for x, z, w, h, d, q in ((-3.2, -2.4, 3.2, 3.4, 4.4, 1), (3.2, -2.4, 3.2, 3.8, 4.4, 2), (0, -3.4, 5, 5.0, 3.6, 3), (-1.8, -4.4, 4, 4.4, 3, 4)):
        for j in range(int(h / .1)): t = j / (h / .1); e = .55 * t * t + .22 * hs(j // 5, q); v.box(x - w / 2 * (1.1 - e), j * .1, z - d / 2 * (1.1 - e), x + w / 2 * (1.1 - e), j * .1 + .1, z + d / 2 * (1.1 - e), KAYA('#5f5e60', q))
    v.erase(-1.4, 0, -3.4, 1.4, 2.6, 1); v.box(-1.5, 0, -3.5, 1.5, 2.7, -3.3, '#08080a')
    for z in (-.4, -1.7, -3.0): [v.box(x, 0, z, x + .3, 2.6, z + .3, DIK('#5a4028', int(z * 9))) for x in (-1.6, 1.3)]; v.box(-1.8, 2.6, z, 1.8, 2.95, z + .35, TAHTA('#5a4028', int(z * 7), 9))
    [v.box(x, .08, -3.3, x + .1, .2, 3.0, '#7a6a5c') for x in (-.6, .5)]; [v.box(-.9, 0, z * .5, .9, .1, z * .5 + .2, '#4a3626') for z in range(-6, 6)]; v.box(-.9, 3.05, -.1, .9, 3.75, .02, TAHTA('#c9a02c', 3, 9)); yazi(v, 'GİRME', 0, 3.15, .02, '#2a2420', .1); [v.line((-1.4, a, .1), (1.4, b, .1), '#7a5a3c', 2) for a, b in ((.7, 1.7), (1.8, 1.0))]
    v.box(1.9, .1, 1.0, 3.3, .9, 2.0, OLUK('#6a5a4c', 3)); v.erase(2.0, .3, 1.1, 3.2, 1, 1.9); v.box(2.0, .3, 1.1, 3.2, .75, 1.9, KAYA('#2f2f33', 6)); v.box(-1.95, 1.9, .0, -1.7, 2.3, .25, '#3a3630'); L.box(-1.92, 1.95, .25, -1.73, 2.22, .3, '#ffbe5c'); return v, L


def mantarlar():
    """karanlıkta parlayan dev mantar öbeği"""
    v, L = Voxel(.1), Voxel(.1)
    for x, z, h, r in ((0, 0, 1.3, .6), (.8, .3, .8, .4), (-.7, .4, .6, .35), (.3, .8, .4, .25), (-.4, -.6, .9, .42)): sil(v, x, z, .13, 0, h, '#b9b49c'); sil(v, x, z, r, h, h + .12, '#3a7a78'); sil(v, x, z, r * .75, h + .12, h + .26, '#4a9a94'); sil(v, x, z, r * .4, h + .26, h + .36, '#5fb8ae'); [L.box(x + math.cos(q * 1.3) * r * .6 - .05, h + .26 - .14 * (q % 2), z + math.sin(q * 1.3) * r * .6, x + math.cos(q * 1.3) * r * .6 + .06, h + .32 - .14 * (q % 2) + .1, z + math.sin(q * 1.3) * r * .6 + .1, '#8ff0dc') for q in range(5)]
    return v, L


# ------------------------------------------------------------ çamlıbel (yayla)
def yaylaevi(s=0):
    """yayla evi: taş alt kat, geniş saçaklı pedavra çatı, önde boydan boya balkon"""
    v = Voxel(.1); W, D = (3.0, 2.6)[s], (4.4, 4.0)[s]; t = MOZ(('#a59c8c', '#8f887c')[s], s + 3); u = DIK(('#8a6038', '#a07848')[s], s); v.box(-W, 0, -D, W, 2.0, 0, t); v.box(-W - .3, 2.0, -D, W + .3, 3.9, 0, u); v.box(-W - .4, 1.95, -D - .05, W + .4, 2.12, 1.1, TAHTA('#5a4028', s, 9))
    pd = lambda i, j, k: hexc('#7a6d5c') * (.74 if k % 5 == 0 else .84 + .22 * hs(i // 3, 0, k // 5, s)); besik(v, W + .3, D, 3.9, 1.5, pd, s, 1.1, u, 1); [v.box(-W - .3 + q * .5, 2.1, 1.0, -W - .2 + q * .5, 3.0, 1.1, '#6a4a30') for q in range(int((2 * W + .6) / .5) + 1)]; v.box(-W - .4, 3.0, .95, W + .4, 3.1, 1.12, '#5a4028'); [v.box(x, 0, .95, x + .16, 4.0, 1.12, AH) for x in (-W - .3, 0, W + .14)]
    kapi(v, -.5, 1.1, 1.7, 0, '#6a3a24'); [cam(v, x, 2.6, 0, .6, .8, kep=('#8a3a2c', '#3f6a5a')[s], cer='#e2dac6') for x in (-W + .5, -.3, W - 1.1)]; cam(v, W - 1.4, .9, 0, .6, .6, kep=None, cer=AH); baca(v, -W + .8, -D + 1.2, 4.2, 6.0); [v.box(-W - .1 + q * .45, 2.3 + .1 * (q % 2), 1.12, -W + .1 + q * .45, 2.7, 1.2, ('#c9503f', '#d8c27a', '#7a9a4a')[q % 3]) for q in range(3)]; doldur(v); return v


def saman(s=0):
    v = Voxel(.1); C = lambda i, j, k: hexc('#c9a44e') * (.7 + .45 * hs(i, j // 2, k, s))
    for j in range(20): sil(v, 0, 0, (1.15 + .15 * math.sin(j * .3)) * math.sqrt(max(.02, 1 - (j / 21) ** 3)), j * .1, j * .1 + .1, C)
    v.box(-.05, 1.9, -.05, .05, 2.5, .05, AH); v.line((1.1, 0, .6), (.6, 1.7, .2), '#7a5a3c', 1); return v


def agil():
    """koyun ağılı: taş duvar halkası, sundurma, yalak. Ön taraf açık"""
    v = Voxel(.1); T = MOZ('#8f887c', 9); [v.box(*q, T) for q in ((-3.4, 0, -4.6, 3.4, 1.1, -4.2), (-3.4, 0, -4.6, -3.0, 1.1, 0), (3.0, 0, -4.6, 3.4, 1.1, 0), (-3.4, 0, -.4, -1.0, 1.0, 0), (1.0, 0, -.4, 3.4, 1.0, 0))]; [v.box(x, 0, -2.8, x + .16, 1.9, -2.64, AH) for x in (-3.0, 0, 2.84)]
    for k in range(20): v.box(-3.5, 2.5 - k * .03, -4.7 + k * .1, 3.5, 2.6 - k * .03, -4.6 + k * .1, TAHTA('#8f8474', 2, 3) if k % 5 else '#5a5248')
    v.box(-3.4, 1.1, -4.6, 3.4, 2.4, -4.45, DIK('#7a5a3c', 4)); v.box(1.0, 0, -1.8, 2.6, .5, -1.2, MOZ('#77736a', 5)); v.box(1.1, .4, -1.7, 2.5, .5, -1.3, '#5f8f9a'); v.box(-3.0, 0, -4.2, 3.0, .06, -2.6, lambda i, j, k: hexc('#c9a44e') * (.7 + .4 * hs(i, 0, k, 3)) if hs(i // 2, 0, k // 2, 4) > .35 else None); return v


# ------------------------------------------------------------ yaban tepe
def anten():
    """verici kulesi: kafes direk, çanaklar, tepede kırmızı lamba"""
    v, L = Voxel(.1), Voxel(.1); H = 20; w = lambda y: 1.5 - 1.2 * y / H; G = lambda y: '#b8402c' if int(y // 2.5) % 2 == 0 else '#d8d4c8'
    v.box(-1.9, 0, -1.9, 1.9, .5, 1.9, BET('#8b8c88', 2))
    for j in range(int(H / .1)): y = .5 + j * .1; a = w(y); [v.box(x - .07, y, z - .07, x + .07, y + .1, z + .07, G(y)) for x in (-a, a) for z in (-a, a)]
    for q in range(16):
        y0, y1 = .5 + q * 1.25, .5 + (q + 1) * 1.25; a, b = w(y0), w(y1)
        for s in (-1, 1): [v.line(*p, G(y0), 1) for p in (((-a, y0, s * a), (b, y1, s * b)), ((s * a, y0, -a), (s * b, y1, b)), ((-a, y0, s * a), (a, y0, s * a)), ((s * a, y0, -a), (s * a, y0, a)))]
    for y, a in ((9, 0), (12, 2.2), (14.5, 4.1)): cx, cz = math.sin(a) * 1.1, math.cos(a) * 1.1; [v.box(cx + math.cos(t * .4) * r * math.cos(a) - .06, y + math.sin(t * .4) * r, cz - math.cos(t * .4) * r * math.sin(a) - .06, cx + math.cos(t * .4) * r * math.cos(a) + .06, y + .12 + math.sin(t * .4) * r, cz - math.cos(t * .4) * r * math.sin(a) + .06, '#d8d4c8') for t in range(16) for r in (.0, .2, .4, .6, .75)]
    v.box(-.05, H, -.05, .05, H + 2.2, .05, '#d8d4c8'); L.box(-.15, H + 2.2, -.15, .15, H + 2.5, .15, '#ff3a28'); L.box(-1.2, 10, -.1, -.95, 10.25, .1, '#ff3a28'); return v, L


def vericibina():
    """verici binası: basık beton, jeneratör, telsiz çanağı"""
    v = Voxel(.1); v.box(-3, 0, -3.6, 3, 2.9, 0, BET('#a39f8f', 4)); v.box(-3.2, 2.9, -3.8, 3.2, 3.2, .2, '#6d6a62'); kapi(v, -2.0, 1.1, 1.9, 0, '#4a6a5a'); [cam(v, x, 1.3, 0, .8, .8, kep=None, cer='#3a3630', kirik=x > 1) for x in (-.2, 1.4)]; v.box(-1.2, 3.2, -2.6, -.6, 3.9, -2.0, '#5d6266'); [sil(v, 1.4, -1.8, .12, 3.2, 4.2, '#b9c0c4')]
    for q in range(12): r = 1.2 - (q / 12) ** 2 * .9; [v.box(1.4 + math.cos(t * .26) * r - .06, 4.2 + q * .06, -1.8 + math.sin(t * .26) * r - .06, 1.4 + math.cos(t * .26) * r + .06, 4.26 + (12 - q) * .05, -1.8 + math.sin(t * .26) * r + .06, '#c9ccc4') for t in range(24)] if q < 7 else None
    v.box(-2.8, 2.3, 0, -.6, 2.7, .06, '#2f4a5a'); yazi(v, 'RADYO', -1.7, 2.35, .06, '#e8e0c8', .05) if False else None; v.box(3.1, 0, -2.6, 4.2, 1.2, -1.0, OLUK('#c9a02c', 3)); v.box(3.3, 1.2, -2.2, 3.5, 1.9, -2.0, '#3a3630'); doldur(v); return v


# ------------------------------------------------------------ değirmendere
def sudegirmen():
    """su değirmeni: taş bina, dev ahşap çark, tahta oluk"""
    v = Voxel(.1); W, D = 2.8, 5.0; v.box(-W, 0, -D, W, 2.6, 0, MOZ('#8f8a7c', 2)); v.box(-W, 2.6, -D, W, 4.4, 0, TAHTA('#7a5636', 3)); besik(v, W, D, 4.4, 2.2, CA['m'](4), 1, .6, TAHTA('#6a4a30', 5), 0); kapi(v, -.6, 1.2, 2.0, 0, '#5a3a24'); [cam(v, x, 3.0, 0, .7, .8, kep='#4a6a5a', cer='#e2dac6') for x in (-1.9, 1.2)]; cam(v, 1.4, 1.0, 0, .7, .7, kep=None, cer=AH); baca(v, -W + .7, -D + 1, 5.0, 7.0)
    cx, cy, cz = W + .75, 2.2, -2.5; boru(v, (W - .1, cy, cz), (cx + .95, cy, cz), .16, '#3a2a1c'); v.box(cx + .75, 0, cz - .35, cx + 1.1, cy + .3, cz + .35, MOZ('#77736a', 6)); v.box(W, 0, -D, W + .15, .35, 0, MOZ('#77736a', 7)); doldur(v); return v


def cark(tam=True):
    """dönen su çarkı (ayrı parça): kök göbekte, x ekseninde döner. tam=False: üç kanadı kopuk"""
    v = Voxel(.1); R = 2.05
    for q in range(110):
        t = q / 110 * 6.283; [v.box(x, math.sin(t) * r - .07, math.cos(t) * r - .07, x + .12, math.sin(t) * r + .07, math.cos(t) * r + .07, '#5a4028' if r > 1.8 else '#6a4c34') for x in (-.5, .4) for r in (R, R - .5)]
    for q in range(12):
        t = q / 12 * 6.283; a, b = math.sin(t), math.cos(t); [v.line((x, 0, 0), (x, a * R, b * R), '#6a4c34', 1) for x in (-.45, .4)]
        if tam or q not in (1, 2, 7): v.box(-.5, a * (R - .2) - .2, b * (R - .2) - .2, .5, a * (R - .2) + .2, b * (R - .2) + .2, lambda i, j, k: hexc('#4c5a34' if hs(i, j, k) > .82 else '#7a5a3c'))
    boru(v, (-.55, 0, 0), (.55, 0, 0), .28, '#3a2a1c'); return v


def kapak():
    """su kapağı: taş ayaklar, ahşap çatkı, el çarkı (levha ayrı: yaKapakK)"""
    v = Voxel(.1); [v.box(x, 0, -.5, x + .7, 1.0, .5, MOZ('#8f8a7c', 3)) for x in (-1.95, 1.25)]; [v.box(x, 0, -.15, x + .25, 2.9, .1, DIK('#5a4028', 4)) for x in (-1.3, 1.05)]; v.box(-1.5, 2.7, -.2, 1.5, 3.0, .15, TAHTA('#6a4a30', 5)); v.box(-1.3, 1.5, -.12, 1.3, 1.65, .08, AH)
    v.box(-.06, 1.6, .1, .06, 2.8, .2, '#4a4640')
    for q in range(24): t = q / 24 * 6.283; v.box(math.cos(t) * .42 - .05, 2.1 + math.sin(t) * .42 - .05, .22, math.cos(t) * .42 + .05, 2.1 + math.sin(t) * .42 + .05, .32, '#a83a30')
    [v.line((-math.cos(t) * .4, 2.1 - math.sin(t) * .4, .26), (math.cos(t) * .4, 2.1 + math.sin(t) * .4, .26), '#7a2a24', 1) for t in (0, 1.05, 2.1)]; return v


def kapakk(): v = Voxel(.1); v.box(-1.05, 0, -.1, 1.05, 1.4, .1, TAHTA('#7a5a3c', 6, 4)); [v.box(x, 0, .1, x + .15, 1.4, .15, '#5f676a') for x in (-.8, .65)]; return v


def kanat(): v = Voxel(.05); v.box(-.5, .02, -.22, .5, .1, .22, lambda i, j, k: hexc('#5c6a3c' if hs(i // 3, 1, k // 3) > .8 else '#8a6844') * (.75 if k % 4 == 0 else .9 + .2 * hs(i // 5, 0, k // 4))); [v.box(x, .1, -.22, x + .06, .14, .22, '#5f676a') for x in (-.36, .3)]; return v


def kol(): v = Voxel(.05); v.box(-.25, 0, -.2, .25, .5, .2, MOZ('#8f8a7c', 2)); v.box(-.1, .5, -.1, .1, .75, .1, '#4a4640'); v.line((0, .7, 0), (.45, 1.5, 0), '#6d777a', 2); v.box(.38, 1.42, -.08, .56, 1.62, .1, '#a83a30'); return v


def sedir():
    """değirmen duvarının dibinde sundurmalı sedir"""
    v = Voxel(.05); v.box(-.55, 0, -1.0, .55, .34, 1.0, TAHTA('#7a5636', 3, 5)); v.box(-.5, .34, -.95, .5, .48, .95, '#cfc7ae'); v.box(-.52, .44, -.35, .52, .54, .97, lambda i, j, k: hexc(('#8a3a30', '#c9a24a', '#3f6a5a')[(k // 4) % 3]) * (.86 + .2 * hs(i // 3, j, k // 2))); v.box(-.36, .48, -.9, .36, .6, -.5, '#e8e2cc')
    [v.box(x, 0, z, x + .08, 1.9 + (.35 if z < 0 else 0), z + .08, AH) for x in (-.75, .67) for z in (-1.2, 1.12)]
    for k in range(50): v.box(-.85, 2.25 - k * .008, -1.3 + k * .05, .85, 2.3 - k * .008, -1.25 + k * .05, lambda i, j, kk: hexc(('#a83a30', '#d8cfb4')[(i // 5) % 2]) * (.88 + .16 * hs(i // 3, 0, kk // 3)))
    return v


def uncuval(n=3):
    v = Voxel(.05); C = lambda q: (lambda i, j, k: hexc('#d8cfb4') * (.8 + .22 * hs(i // 3, j // 2, k // 3, q)) * (.78 if j % 9 == 0 else 1))
    for q, (x, y, z) in enumerate(((-.4, 0, 0), (.4, 0, .05), (0, .42, 0), (.1, 0, .6), (-.7, 0, .55))[:n + 2]): v.box(x - .36, y, z - .24, x + .36, y + .4, z + .24, C(q)); v.box(x + .3, y + .12, z - .1, x + .42, y + .28, z + .1, '#b9a878'); v.box(x - .14, y + .14, z + .24, x + .14, y + .28, z + .26, '#7a5a3c')
    return v


def taskopru(L_=7.0):
    """kemerli taş köprü: x boyunca, üstü düz ve yürünür; yanlarda korkuluk"""
    v = Voxel(.1); a = L_ / 2; T = MOZ('#9a9282', 3)
    v.box(-a, 0, -1.6, a, .06, 1.6, lambda i, j, k: hexc('#8f887a') * (.7 if (i + (3 if (k // 4) % 2 else 0)) % 6 == 0 or k % 4 == 0 else .9 + .2 * hs(i // 6, 0, k // 4)))
    for z in (-1.9, 1.6):
        for i in range(int(L_ / .1)): x = -a + i * .1; v.box(x, 0, z, x + .1, .75 + .45 * math.cos(x / a * 1.4), z + .3, T); i % 14 == 0 and v.box(x - .1, 0, z - .05, x + .3, 1.0 + .45 * math.cos(x / a * 1.4), z + .35, MOZ('#aaa292', 5))
    return v


# ------------------------------------------------------------ sarıkaya (bozkır)
def kerpic(s=0):
    """kerpiç ev: kalın duvar, düz toprak dam, dışarı taşan hatıllar"""
    v = Voxel(.1); W, D, H = (2.6, 3.0, 2.2)[s], (4.0, 4.2, 3.6)[s], (2.7, 2.9, 2.6)[s]; K = lambda i, j, k: hexc(('#b98f5c', '#c49c68', '#ab8252')[s]) * (.7 if hs(i // 5, j // 4, k // 5, s) > .93 else .9 + .16 * hs(i // 4, j // 3, k // 4, s + 2)) * (.84 if j < 5 else 1)
    v.box(-W, 0, -D, W, H, 0, K); v.box(-W - .1, H, -D - .1, W + .1, H + .3, .1, K); v.box(-W + .2, H + .1, -D + .2, W - .2, H + .3, -.2, lambda i, j, k: hexc('#8a7046') * (.8 + .3 * hs(i // 2, 0, k // 2, s)) if j < (H + .2) * 10 else None); [v.box(-W + .3 + q * .6, H - .35, 0, -W + .5 + q * .6, H - .15, .4, AH) for q in range(int(2 * W / .6))]
    kapi(v, (-1.4, .2, -.4)[s], .9, 1.8, 0, ('#4a7a8a', '#6a4a30', '#5a7a4a')[s]); [cam(v, x, 1.2, 0, .5, .6, kep=None, cer='#e8dcc0') for x in ((.5, 1.6), (-2.2, -1.0, 1.9), (1.0,))[s]]
    if s == 1: v.box(-W, H + .3, -D, -.2, H + 2.4, -1.4, K); v.box(-W - .1, H + 2.4, -D - .1, -.1, H + 2.6, -1.3, K); cam(v, -2.0, H + 1.0, -1.4, .6, .7, kep='#4a7a8a', cer='#e8dcc0')
    if s != 1: [v.line((W - .9 + x, 0, .7), (W - .9 + x, H + .8, .1), '#6a4c34', 1) for x in (0, .5)]; [v.box(W - .9, .4 + q * .4, .62 - q * .07, W - .35, .5 + q * .4, .7 - q * .07, '#6a4c34') for q in range(7)]
    [v.box(-W - .02 + q * .14, H - .6 - .1 * (q % 3), .02, -W + .08 + q * .14, H - .3, .12, '#b8302a') for q in range(5)]; sil(v, W + .5, -.6, .45, 0, .9, K); v.box(W + .3, .1, -.2, W + .7, .5, .0, '#1a1410'); doldur(v); return v


def peri(s=0):
    """sarı kaya: şapkalı peri bacası öbeği"""
    v = Voxel(.1); C = lambda i, j, k: hexc(('#b99a62', '#a98a54', '#c6aa74', '#987a4a')[(j // 5 + (1 if hs(i // 6, 1, k // 6, s) > .6 else 0)) % 4]) * (.88 + .16 * hs(i // 4, j // 5, k // 4, s))
    for x, z, r, h in (((0, 0, 1.0, 4.6), (1.7, .4, .75, 3.2), (-1.5, .6, .6, 2.4)), ((0, 0, 1.3, 3.4), (-1.6, -.3, .8, 5.2)), ((0, 0, 1.7, 1.8), (1.5, .6, .9, 1.1), (-1.6, .5, .8, .9)))[s]:
        for j in range(int(h / .1)): t = j / (h / .1); sil(v, x + .1 * math.sin(j * .2), z, r * (1.15 - .62 * t + .08 * math.sin(j * .5)), j * .1, j * .1 + .1, C)
        if s < 2: [sil(v, x, z, r * (.75 - q * .12), h + q * .15, h + .15 + q * .15, lambda i, j, k: hexc('#7a5a44') * (.8 + .3 * hs(i // 2, j, k // 2, 3))) for q in range(4)]
    return v


def ruzgar(bas=True, govde=True):
    """su çeken bozkır yel çarkı ve deposu. bas/govde ayrı çizilebilir: ilk çarkın başı rüzgâra döner (kök: göbek)"""
    v = Voxel(.1); H = (7.5 if bas else 4.6) if govde else 0
    if govde:
        [v.line((x * 1.1, 0, z * 1.1), (x * .25, H, z * .25), '#7a5a4a', 1) for x in (-1, 1) for z in (-1, 1)]
        for y in ((1.6, 3.2, 4.8, 6.2) if bas else (1.4, 2.8, 4.0)): a = 1.1 - .85 * y / H; [v.line(p, q, '#7a5a4a', 1) for p, q in (((-a, y, -a), (a, y, -a)), ((-a, y, a), (a, y, a)), ((-a, y, -a), (-a, y, a)), ((a, y, -a), (a, y, a)))]
        sil(v, 2.4, .2, 1.2, 0, 1.2, MOZ('#a08a5c', 4)); sil(v, 2.4, .2, 1.0, 1.0, 1.21, '#5f9fa8'); v.box(0, .9, .1, 1.6, 1.0, .2, '#7a6a5c')
    if bas:
        for q in range(12): t = q / 12 * 6.283; [v.box(math.cos(t + d) * r - .08, H + math.sin(t + d) * r - .08, .4, math.cos(t + d) * r + .08, H + math.sin(t + d) * r + .08, .5, ('#b9c0c0', '#8f989c')[q % 2]) for r in [.4 + a * .12 for a in range(11)] for d in (0, .07, .14)]
        T = 1 if govde else 1.6; v.box(-.1, H - .1, -1.8 * T, .1, H + .1, .4, '#5a4a40'); v.box(-.05, H - .5 * T, -2.6 * T, .05, H + .5 * T, -1.7 * T, '#a83a30')
        if not govde: [v.box(-.25 + .06 * q, H - .04, -2.6 * T - .06 * (8 - q) * 0 - .1 * (8 - q) - .0, .25 - .06 * q if q < 4 else .06, H + .08, -2.6 * T + .1 - .1 * (8 - q), '#c9452f') for q in range(4)]
    return v


def kiler(acik=False):
    """köy kilerinin kapağı: yassı değirmi taş, demir halka; açıkken karanlık ağız ve merdiven"""
    v = Voxel(.05); C = KAYA('#a08a5c', 5)
    if acik: sil(v, 0, 0, .85, 0, .1, C); sil(v, 0, 0, .66, .05, .12, '#0f0c0a'); [v.box(x, .1, -.6, x + .07, .75, -.52, AH) for x in (-.25, .2)]; [v.box(-.25, y, -.6, .27, y + .05, -.54, '#6a4c34') for y in (.25, .5)]; sil(v, 1.35, .5, .72, 0, .16, C); v.box(1.25, .16, .4, 1.45, .2, .6, '#4a4640')
    else: sil(v, 0, 0, .9, 0, .08, KAYA('#8f7a4c', 7)); sil(v, 0, 0, .74, .08, .22, C); [v.box(math.cos(q * .4) * .16 - .03, .22, math.sin(q * .4) * .16 - .03, math.cos(q * .4) * .16 + .03, .28, math.sin(q * .4) * .16 + .03, '#4a4640') for q in range(16)]
    return v


# ------------------------------------------------------------ sarnıç (antik kalıntı)
MR = lambda s=0, c='#c4b896': (lambda i, j, k: hexc('#6f7a4c' if hs(i // 3, j // 4, k // 3, s) > .9 else c) * (.78 + .28 * hs(i // 5, j // 4, k // 5, s)))
def sutun(s=0):
    v = Voxel(.1); H = (4.6, 2.2, 1.0)[s]; v.box(-.7, 0, -.7, .7, .3, .7, MR(1)); v.box(-.58, .3, -.58, .58, .5, .58, MR(2)); sil(v, 0, 0, .42, .5, H, lambda i, j, k: MR(3)(i, j, k) * (.8 if (int(math.degrees(math.atan2(k, i))) // 18) % 2 else 1.04) if j < H * 10 - 6 * hs(i // 2, 1, k // 2, s) or s == 0 else None)
    if s == 0: v.box(-.55, H, -.55, .55, H + .25, .55, MR(4)); v.box(-.7, H + .25, -.7, .7, H + .5, .7, MR(5, '#d0c4a2'))
    if s == 1: boru(v, (.9, .4, -.6), (2.6, .4, .5), .4, '#b9ad8c'); v.box(2.7, 0, .1, 3.6, .7, 1.0, MR(6))
    return v


def kemer():
    """ayakta kalmış su kemeri parçası"""
    v = Voxel(.1); W, H = 4.5, 5.2; v.box(-W, 0, -.7, W, H, .7, MR(7))
    for cx in (-2.2, 2.2):
        for i in range(-16, 17): h = 2.2 + math.sqrt(max(0, 1.6 ** 2 - (i * .1) ** 2)); v.erase(cx + i * .1, 0, -.8, cx + i * .1 + .1, h, .8)
    v.box(-W - .1, H, -.85, W + .1, H + .25, .85, MR(8, '#d0c4a2')); [v.erase(W - .1 * q, H - .9 + .16 * (q % 7) + (0 if q < 14 else 9), -1, W - .1 * q + .1, 9, 1) for q in range(20)]; [v.box(-W + hs(q, 1) * 2 * W, H + .2, -.7 + hs(q, 2), -W + .5 + hs(q, 1) * 2 * W, H + .4, -.3 + hs(q, 2), OT(q)) for q in range(7)]; v.erase(W - 1.8, H + .25, -1, W + 1, 9, 1); return v


def sarnic():
    """çökmüş yeraltı sarnıcı: taş çerçeve, basamaklar, kara suda sütunlar (çukur değil: su yüzeyi yerde, çerçeve yükseltili)"""
    v = Voxel(.1); W, D = 6.0, 9.0; v.box(-W, 0, -D, W, .05, 0, lambda i, j, k: hexc('#1f4a4c') * (.8 + .3 * hs(i // 4, 0, k // 3, 2)))
    for q in ((-W - .8, 0, -D - .8, W + .8, .9, -D), (-W - .8, 0, -D, -W, .9, 0), (W, 0, -D, W + .8, .9, 0), (-W - .8, 0, 0, -1.6, .9, .8), (1.6, 0, 0, W + .8, .9, .8)): v.box(*q, MR(int(q[0] * 3)))
    [v.box(-1.6, 0, -q * .4 - .4 + .8, 1.6, .4 - q * .1, -q * .4 + .8, MR(q)) for q in range(4)]
    for x in (-4.2, -1.4, 1.4, 4.2):
        for z in (-7.2, -4.6, -2.0):
            h = 2.6 if hs(int(x * 9), int(z * 9), 2) > .35 else .5 + 1.2 * hs(int(x * 5), int(z * 7)); v.box(x - .45, 0, z - .45, x + .45, .25, z + .45, MR(3)); sil(v, x, z, .3, .25, h, MR(int(x * 7 + z)))
            if h == 2.6: v.box(x - .45, h, z - .45, x + .45, h + .35, z + .45, MR(9, '#d0c4a2'))
    v.box(-4.6, 2.95, -7.6, 1.8, 3.35, -6.8, MR(11)); v.box(-4.6, 2.95, -5.0, -1.0, 3.35, -4.2, MR(12)); return v


def lahit():
    v = Voxel(.1); v.box(-1.1, 0, -.6, 1.1, .2, .6, MR(1)); v.box(-1.0, .2, -.5, 1.0, .9, .5, MR(2)); v.erase(-.85, .5, -.35, .85, 1, .35); v.box(-.85, .4, -.35, .85, .5, .35, '#2a2620'); [v.box(-1.0 + q * .3, .9 + .0, -.55 + .1, -.7 + q * .3, 1.1, .7, MR(4, '#d0c4a2')) for q in range(4)]; [v.box(-.8 + q * .4, .4, .5, -.6 + q * .4, .75, .55, '#a89c7c') for q in range(5)]; return v


def modeller():
    M = {'yaHizar': hizar(), 'yaCokuk': cokukyol(), 'yaAsma': asma(), 'yaIn': inmagara(), 'yaBelediye': konakbel(), 'yaAnit': anit(), 'yaKorkuluk': korkuluk(), 'yaSaman': saman(), 'yaAgil': agil(), 'yaVerici': vericibina(), 'yaSuDeg': sudegirmen(), 'yaCark0': cark(False), 'yaCark1': cark(), 'yaKapak': kapak(), 'yaKapakK': kapakk(), 'yaKanat': kanat(), 'yaKol': kol(), 'yaUn': uncuval(), 'yaSedir': sedir(), 'yaTasKopru': taskopru(), 'yaRuzgar': ruzgar(), 'yaRuzgarA': ruzgar(False), 'yaRuzgarB': ruzgar(True, False), 'yaKiler0': kiler(), 'yaKiler1': kiler(True), 'yaKemer': kemer(), 'yaSarnic': sarnic(), 'yaLahit': lahit()}
    for ad, f in (('yaMaden', maden), ('yaMantar', mantarlar), ('yaAnten', anten)): M[ad], M[ad + 'L'] = f()
    for ad, f, n in (('yaKutukEv', kutukev, 3), ('yaBostan', bostan, 3), ('yaDevAgac', devagac, 2), ('yaYayla', yaylaevi, 2), ('yaKerpic', kerpic, 3), ('yaPeri', peri, 3), ('yaSutun', sutun, 3)): M.update({'%s%d' % (ad, s): f(s) for s in range(n)})
    import yan_esya_model; M.update(yan_esya_model.modeller()); return M


if __name__ == '__main__': yaz_glb(modeller(), sys.argv[1])
