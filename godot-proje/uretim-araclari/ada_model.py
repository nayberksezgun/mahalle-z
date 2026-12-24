#!/usr/bin/env python3
"""Burgazada modelleri -> varliklar/ada.glb. Kök: ön cephenin ortası, bina -z yönünde, önü +z (küçük eşyalarda ortası). Kullanım: python3 ada_model.py <ham.glb>; sonra nesne_hafiflet.py 14"""
import sys, math
from voxel_modeller import hs, hexc, yaz_glb
from sehir_model import HARF, doldur
from bina_model import Voxel, lek, siva, yazi, pencere, kapi
from sualti2_model import PAS
_hs = hs
def hs(i, j=0, k=0, s=0): return _hs(int(i), int(j), int(k), int(s))
HARF[' '] = ['00'] * 5
for k, s in {'Z': '111 001 010 100 111', 'P': '110 101 110 100 100', 'O': '111 101 101 101 111', 'U': '101 101 101 101 111', 'N': '110 101 101 101 101', 'M': '101 111 111 101 101', 'T': '111 010 010 010 010', 'İ': '010 000 010 010 010', 'I': '010 010 010 010 010'}.items(): HARF.setdefault(k, s.split())
KR = lambda s=0, c='#94563f': (lambda i, j, k: (hexc(c) if hs(i // 4, j // 2, k // 4, s + 9) < .90 else hexc('#5f6a44' if hs(i // 4, j, k // 4, s) < .6 else '#3a2c26')) * (.80 + .12 * ((i + (k // 3) % 2) % 3 > 0) + .16 * hs(i // 3, j, k // 2, s)))          # kiremit
AH = lambda c, s=0: (lambda i, j, k: hexc(c) * ((.80 if j % 3 == 0 else .97) + .07 * hs(i // 9, j // 3, k // 9, s)) * (.80 if j < 3 else 1) * (.86 if hs(i // 5, j // 6, k // 5, s + 1) > .90 else 1))   # yalı baskısı
BT = lambda c='#a49f92', s=0: (lambda i, j, k: hexc(c) * (.86 + .16 * hs(i // 5, j // 4, k // 5, s)))
ONB = lambda c='#8a6a48', s=0: (lambda i, j, k: hexc(c) * (.78 + .26 * hs(i // 2, 1, k // 14, s)))


def cati(v, x0, x1, z0, z1, y, h, c='#94563f', s=0, sac=.3):
    """kırma çatı"""
    n = int(round(h / .1)); f = KR(s, c); q = min((x1 - x0) / 2 + sac, (z1 - z0) / 2 + sac)
    for i in range(n): u = q * i / n; v.box(x0 - sac + u, y + i * .1, z0 - sac + u, x1 + sac - u, y + i * .1 + .1, z1 + sac - u, f)
    v.box(x0 - sac, y - .1, z0 - sac, x1 + sac, y, z1 + sac, '#e8e2d2')


def cam(v, x, y, z, w, h, yon='z', kep='#5a7a58', cer='#ece6d6', ac=0, kirik=False):
    """kepenkli pencere; yon z: öne, x: yana bakar"""
    f = (lambda a0, b0, a1, b1, c, d=.1, o=0: v.box(a0, b0, z + o, a1, b1, z + o + d, c)) if yon == 'z' else (lambda a0, b0, a1, b1, c, d=.1, o=0: v.box(z + (o if ac >= 0 else -o - d), b0, a0, z + (o + d if ac >= 0 else -o), b1, a1, c))
    f(x - .1, y - .1, x + w + .1, y + h + .1, cer); g = lambda i, j, k: '#10161a' if kirik and hs(i // 2, j // 2, k // 2) > .5 else ('#7f9fa8' if (i + j + k) % 9 < 2 else '#34474f')
    f(x, y, x + w, y + h, g, .1, .02); f(x + w / 2 - .05, y, x + w / 2 + .05, y + h, cer, .1, .05)
    if kep:
        for a in (x - .1 - w * .45, x + w + .1): f(a, y - .05, a + w * .45, y + h + .05, lambda i, j, k: hexc(kep) * (.72 if j % 2 else 1), .1, .05)
    f(x - .2, y - .2, x + w + .2, y - .1, '#d8d0bc', .2)


def kosk(s=0, duv='#e9e4d6', kep='#5a7a58', yikik=False, tab=None):
    """iki buçuk katlı ahşap ada köşkü: cumba, balkon, saçak"""
    v, L = Voxel(.1), Voxel(.1); W, D = 2.5, 4.4; f = AH(duv, s); v.box(-W, .3, -D, W, 4.2, 0, f); v.box(-W, 0, -D, W, .3, 0, BT())
    v.box(-1.1, 1.9, 0, 1.1, 4.2, .8, f); v.box(-1.2, 1.8, 0, 1.2, 1.9, .9, '#e8e2d2')                                # cumba
    for x in (-1.0, .8): v.box(x, 1.2, 0, x + .2, 1.8, .6, '#d8d0bc')
    cati(v, -W, W, -D, 0, 4.2, 1.3, ('#94563f', '#87503d', '#784738')[s % 3], s, .4); cati(v, -1.1, 1.1, -1.4, .8, 4.3, .8, '#94563f', s + 1, .2)
    for x in (-2.1, 1.5): cam(v, x, .9, 0, .6, .9, kep=kep, kirik=yikik); cam(v, x, 2.6, 0, .6, 1.0, kep=kep, kirik=yikik)
    cam(v, -.75, 2.5, .8, .5, 1.1, kep=None, kirik=yikik); cam(v, .25, 2.5, .8, .5, 1.1, kep=None, kirik=yikik); kapi(v, 0, .9, 1.6, 0, ('#6a4028', '#3f5a6a', '#7a2f28')[s % 3])
    for t, a in ((W, 1), (-W, -1)):
        for z in (-3.6, -2.0): cam(v, z, .9, t, .6, .9, 'x', kep, ac=a, kirik=yikik); cam(v, z, 2.6, t, .6, 1.0, 'x', kep, ac=a, kirik=yikik)
    for x in range(-24, 25, 2): v.box(x * .1, 4.05, 0, x * .1 + .1, 4.15, .3, '#cfc6b0')
    v.box(1.2, 5.0, -3.0, 1.7, 6.0, -2.6, '#8f5a44')
    if yikik:
        for q in range(60): x, y, z = (hs(q, 1) - .5) * 5, .5 + hs(q, 2) * 3.6, -hs(q, 3) * 4.4; v.erase(-W, y, z, -W + .2, y + .2, z + .5) if q % 2 else v.box(x, y, 0, x + .6, y + .1, .1, '#4a3a2e')
        v.erase(-1.9, 4.2, -3.6, .2, 5.6, -2.0); v.box(-1.9, 4.1, -3.6, .2, 4.2, -2.0, '#17130f')
    if tab: v.box(-1.5, 1.95, .8, 1.5, 2.45, .95, '#3a2a20'); yazi(L, tab, 0, 2.0, .95, '#f0dca8', .1)
    doldur(v); return v, L


def kule_ev(s=0, duv='#e2cf9a'):
    """köşe kuleli köşk"""
    v = Voxel(.1); f = AH(duv, s); v.box(-2.6, .3, -4.4, 2.6, 3.9, 0, f); v.box(-2.6, 0, -4.4, 2.6, .3, 0, BT()); cati(v, -2.6, 2.6, -4.4, 0, 3.9, 1.3, '#8c513d', s, .4)
    for i in range(-11, 12):
        for k in range(-11, 12):
            if i * i + k * k <= 121: v.box(1.7 + i * .1, .3, -.3 + k * .1, 1.8 + i * .1, 5.2, -.2 + k * .1, f)
    for q in range(17): r = 1.35 - q * .08; [v.box(1.75 - math.sqrt(max(0, r * r - a * a * .01)), 5.2 + q * .12, -.25 + a * .1, 1.75 + math.sqrt(max(0, r * r - a * a * .01)), 5.3 + q * .12, -.15 + a * .1, KR(s, '#5a6a72')) for a in range(-14, 15) if a * a * .01 <= r * r]
    for y in (1.0, 2.6, 4.1): cam(v, 1.45, y, .82, .6, .8, kep=None)
    for x in (-2.2, -.9): cam(v, x, 1.0, 0, .55, .9, kep='#6a5a44'); cam(v, x, 2.5, 0, .55, .9, kep='#6a5a44')
    kapi(v, .1, .8, 1.6, 0, '#4a5a3a')
    for z in (-3.6, -2.2): cam(v, z, 1.0, -2.6, .6, .9, 'x', '#6a5a44', ac=-1); cam(v, z, 2.5, -2.6, .6, .9, 'x', '#6a5a44', ac=-1); cam(v, z, 1.0, 2.6, .6, .9, 'x', '#6a5a44', ac=1)
    doldur(v); return v


def sira(s=0):
    """bitişik dar sokak evi, üç katlı"""
    v = Voxel(.1); c = ('#d98a6a', '#8fb0b8', '#e4d6b0')[s]; W, D = 1.9, 4.0; v.box(-W, 0, -D, W, 4.8, 0, siva(c, ('#8a4a3a', '#98584a'), s, .06)); cati(v, -W, W, -D, 0, 4.8, .8, '#90583f', s, .2)
    for y in (1.9, 3.4): cam(v, -1.4, y, 0, .6, .9, kep=('#4f6a56', '#e8e2d2', '#7a4a34')[s]); cam(v, .8, y, 0, .6, .9, kep=('#4f6a56', '#e8e2d2', '#7a4a34')[s])
    v.box(-.7, 1.8, 0, .7, 1.9, .7, BT()); [v.box(x * .1, 1.9, .6, x * .1 + .05, 2.5, .65, '#2c3238') for x in range(-7, 8, 2)]; v.box(-.7, 2.45, .6, .7, 2.55, .7, '#2c3238'); v.box(-.4, 1.9, 0, .4, 3.0, .08, '#34474f')
    kapi(v, -.9, .8, 1.5, 0, ('#3a5a78', '#7a3a2c', '#4a5a3a')[s]); cam(v, .5, .6, 0, .8, .8, kep=None)
    for t, a in ((W, 1), (-W, -1)):
        for y in (.8, 2.0, 3.4): cam(v, -2.6, y, t, .6, .8, 'x', None, ac=a)
    doldur(v); return v


def bahce_evi(s=0):
    v = Voxel(.1); W, D = 2.4, 3.6; v.box(-W, 0, -D, W, 2.3, 0, siva(('#ddd6c4', '#d8c49a')[s], ('#8a4a3a', '#98584a'), s + 7, .05)); cati(v, -W, W, -D, 0, 2.3, 1.1, '#9a6547', s, .4)
    cam(v, -1.8, .8, 0, .7, .9, kep='#4d7488'); cam(v, 1.1, .8, 0, .7, .9, kep='#4d7488'); kapi(v, 0, .8, 1.6, 0, '#4d7488')
    for t, a in ((W, 1), (-W, -1)): cam(v, -2.2, .8, t, .7, .9, 'x', '#4d7488', ac=a)
    for x in (-2.3, 2.2): v.box(x, 0, 1.4, x + .1, 2.1, 1.5, '#6e5238')
    for i in range(-6, 7): v.box(i * .4 - .05, 2.1, 0, i * .4 + .05, 2.2, 1.7, '#7d6044')
    for q in range(90): x, z = (hs(q, 1, s) - .5) * 5, hs(q, 2, s) * 1.7; v.box(x, 2.2 - .2 * (hs(q, 3, s) > .7), z, x + .3, 2.4, z + .3, '#b0407a' if hs(q, 4, s) > .45 else '#4c6a34')
    doldur(v); return v


def lokanta(s=0):
    """rıhtım lokantası: üstü ev, altı tenteli"""
    v, L = Voxel(.1), Voxel(.1); c = ('#e9e3d2', '#8f4a3c', '#c9a85c')[s]; W, D = 2.3, 4.2; v.box(-W, 0, -D, W, 4.4, 0, AH(c, s)); cati(v, -W, W, -D, 0, 4.4, .8, '#8b523e', s, .25); t = ('#2f6a8a', '#e8dfc8', '#a83a30')[s]
    v.box(-2.0, .4, -.02, 2.0, 1.7, .05, lambda i, j, k: '#3c4f57' if i % 8 else '#e8e2d2'); kapi(v, 1.2, .8, 1.6, .02, '#5a3a28')
    for i in range(12): v.box(-W, 2.1 - i * .035, i * .12, W, 2.2 - i * .035, i * .12 + .12, lambda i2, j, k: hexc(t if (i2 // 5) % 2 else '#efe8d6') * (.9 + .1 * hs(i2 // 5, 1, k // 4)))
    v.box(-1.8, 2.25, .02, 1.8, 2.75, .12, '#26343c'); yazi(L, ('BALIK', 'BARBA', 'ÇINAR')[s], 0, 2.28, .12, '#ffe2a0', .1)
    for x in (-1.7, -.35, 1.0): cam(v, x, 3.1, 0, .7, .9, kep=('#4d7488', '#e8e2d2', '#6a4030')[s])
    for tt, a in ((W, 1), (-W, -1)):
        for z in (-3.4, -1.8): cam(v, z, 3.0, tt, .6, .9, 'x', None, ac=a); cam(v, z, .8, tt, .6, .9, 'x', None, ac=a)
    doldur(v); return v, L


def kubbe(v, x, z, y, r, c, kas=8, h=1.0):
    n = int(r / .1 * h)
    for q in range(n + 1):
        rr = r * math.sqrt(max(0, 1 - (q / n) ** 2))
        for a in range(-int(r / .1) - 1, int(r / .1) + 2):
            t = rr * rr - a * a * .01
            if t >= 0: b = math.sqrt(t); v.box(x - b, y + q * .1, z + a * .1, x + b + .05, y + q * .1 + .1, z + a * .1 + .1, lambda i, j, k: hexc(c) * (.80 + .22 * (int((math.atan2(k * .1 - z, i * .1 - x) + 9) * kas) % 2) + .06 * hs(i // 4, j // 3, k // 4)))


def silindir(v, x, z, y0, y1, r, c):
    for a in range(-int(r / .1) - 1, int(r / .1) + 2):
        t = r * r - a * a * .01
        if t >= 0: b = math.sqrt(t); v.box(x - b, y0, z + a * .1, x + b + .05, y1, z + a * .1 + .1, c)


def aya_yani():
    """Aya Yani: krem gövde, kızıl söveler, büyük kaburgalı kurşun kubbe, köşede çan kulesi"""
    v, L = Voxel(.1), Voxel(.1); G = siva('#ded6c2', ('#b9a58a', '#a99478'), 11, .03); K = '#8d3a32'; X = '#c9bfa8'
    v.box(-4.0, 0, -9.0, 4.0, .5, .3, BT('#9a958a')); v.box(-3.0, .5, -8.6, 3.0, 5.2, 0, G); v.box(-4.0, .5, -6.6, 4.0, 4.4, -2.4, G)                       # haç gövde
    for a, b, z0, z1, y in ((-3.0, 3.0, -8.6, 0, 5.2), (-4.0, 4.0, -6.6, -2.4, 4.4)):
        v.box(a - .15, y, z0 - .15, b + .15, y + .15, z1 + .15, X)
    for i in range(14): v.box(-3.1 + i * .22, 5.3 + i * .1, -8.6, 3.1 - i * .22, 5.4 + i * .1, .1, lambda i2, j, k: hexc('#94563f') * (.8 + .2 * hs(i2 // 3, j, k // 3)) if k < 0 else hexc('#ded6c2'))
    v.box(-.7, 5.5, .1, .7, 5.6, .2, K); silindir(v, 0, -4.4, 5.3, 7.2, 2.35, G); silindir(v, 0, -4.4, 7.1, 7.3, 2.5, X); silindir(v, 0, -4.4, 5.6, 5.7, 2.45, X)
    for q in range(12):
        a = q * math.pi / 6; x, z = math.sin(a) * 2.36, -4.4 + math.cos(a) * 2.36; v.box(x - .2, 5.9, z - .2, x + .2, 6.9, z + .2, '#2c3a42'); a += math.pi / 12; x, z = math.sin(a) * 2.42, -4.4 + math.cos(a) * 2.42; v.box(x - .1, 5.7, z - .1, x + .1, 7.1, z + .1, X)
    kubbe(v, 0, -4.4, 7.3, 2.35, '#8d989e', 8, .92); v.box(-.15, 9.4, -4.55, .15, 9.8, -4.25, '#c9a24a'); v.box(-.05, 9.8, -4.45, .05, 10.7, -4.35, '#c9a24a'); v.box(-.3, 10.3, -4.45, .3, 10.4, -4.35, '#c9a24a')
    # ön cephe: üç kemer, yuvarlak pencere
    for x in (-1.7, 0, 1.7):
        for j in range(24): w = .6 if j < 17 else .6 * math.sqrt(max(0, 1 - ((j - 17) / 7) ** 2)); v.box(x - w - .1, .5 + j * .1, 0, x + w + .1, .6 + j * .1, .1, K); v.box(x - w, .5 + j * .1, .02, x + w, .6 + j * .1, .12, '#4a2f22' if x == 0 else '#1d2428')
    for x in (-1.3, 0, 1.3): cam(v, x - .25, 3.6, 0, .5, 1.0, kep=None, cer=K)
    for x in (-3.0, 2.8): v.box(x, .5, 0, x + .2, 5.2, .12, K)
    for t, a in ((4.0, 1), (-4.0, -1)):
        for z in (-6.0, -4.75, -3.5): cam(v, z, 1.6, t, .5, 1.7, 'x', None, K, ac=a)
    # çan kulesi
    v.box(-3.9, .5, -1.9, -2.3, 6.6, -.3, G); v.box(-4.0, 6.6, -2.0, -2.2, 6.75, -.2, X)
    for x in (-3.9, -2.6):
        for z in (-1.9, -.6): v.box(x, 6.75, z, x + .3, 8.2, z + .3, G)
    v.box(-4.0, 8.2, -2.0, -2.2, 8.35, -.2, X); kubbe(v, -3.1, -1.1, 8.35, .8, '#8d989e', 6, .9); v.box(-3.15, 9.0, -1.15, -3.05, 9.7, -1.05, '#c9a24a'); v.box(-3.3, 9.35, -1.15, -2.9, 9.45, -1.05, '#c9a24a'); v.box(-3.3, 7.2, -1.3, -2.9, 7.7, -.9, '#a8812e'); cam(v, -3.35, 3.0, -.3, .5, 1.0, kep=None, cer=K)
    for i in range(4): v.box(-2.4, 0, .3 + i * .25, 2.4, .5 - i * .12, .55 + i * .25, BT('#aaa598', i))
    L.box(-.12, 1.3, .13, .12, 1.7, .2, '#ffcf80'); doldur(v); return v, L


def manastir():
    v, L = Voxel(.1), Voxel(.1); G = siva('#e6e0d0', ('#a08a70',), 4, .04); v.box(-2.0, 0, -4.2, 2.0, 2.8, 0, G); cati(v, -2.0, 2.0, -4.2, 0, 2.8, .8, '#94563f', 3, .2); silindir(v, 0, -2.1, 3.0, 4.3, 1.0, G); kubbe(v, 0, -2.1, 4.3, 1.05, '#a8462f', 5)
    v.box(-.05, 5.3, -2.15, .05, 6.0, -2.05, '#c9a24a'); v.box(-.25, 5.65, -2.15, .25, 5.75, -2.05, '#c9a24a'); kapi(v, 0, .9, 1.7, 0, '#5a3a28'); cam(v, -1.5, 1.2, 0, .4, .9, kep=None); cam(v, 1.1, 1.2, 0, .4, .9, kep=None)
    for a in (-2.7, 2.4): v.box(a, 0, -.4, a + .3, 3.0, -.1, G)
    v.box(-2.7, 3.0, -.4, -2.0, 3.2, -.1, G); L.box(-.1, 1.9, .05, .1, 2.2, .15, '#ffcf80'); doldur(v); return v, L


def iskele():
    """vapur iskelesi binası"""
    v, L = Voxel(.1), Voxel(.1); W, D = 4.0, 4.0; v.box(-W, 0, -D, W, 2.7, 0, siva('#e8e4d8', ('#b0a890',), 5, .03)); v.box(-W, 0, .0, W, .6, .06, '#2f5f86')
    cati(v, -W, W, -D, 0, 2.7, .9, '#8f543f', 4, .5); v.box(-1.4, 2.7, -2.4, 1.4, 4.4, .2, siva('#e8e4d8', ('#b0a890',), 6, .02)); cati(v, -1.4, 1.4, -2.4, .2, 4.4, .7, '#8f543f', 5, .2)
    for x in (-3.4, -2.2, 1.7, 2.9): cam(v, x, 1.0, 0, .7, 1.1, kep=None, cer='#2f5f86')
    v.box(-1.1, 0, .2, 1.1, 2.2, .26, '#22303a'); v.box(-1.1, 2.2, .2, 1.1, 2.3, .3, '#2f5f86'); v.box(-2.0, 2.9, .2, 2.0, 3.5, .34, '#1f3f5e'); yazi(L, 'BURGAZADA', 0, 2.95, .34, '#fff0c0', .1)
    for a in range(-4, 5):
        for b in range(-4, 5):
            if a * a + b * b <= 18: v.box(a * .1, 3.95 + b * .1, .2, a * .1 + .1, 4.05 + b * .1, .3, '#e9e4d2' if a * a + b * b < 14 else '#23282a')
    for t, a in ((W, 1), (-W, -1)):
        for z in (-3.4, -1.8): cam(v, z, 1.0, t, .8, 1.1, 'x', None, '#2f5f86', ac=a)
    doldur(v); return v, L


def kulup():
    """Su Sporları Kulübü: iki katlı beyaz bina, mavi bant, teras, bayrak direği"""
    v, L = Voxel(.1), Voxel(.1); W, D = 4.4, 3.6; v.box(-W, 0, -D, W, 2.4, 0, lek('#e6e6e0', 2)); v.box(-W + .8, 2.4, -D, W - .8, 4.6, -.9, lek('#e6e6e0', 3)); v.box(-W, 2.0, -D - .05, W, 2.4, .06, '#1f5f96'); v.box(-W + .6, 4.5, -D - .1, W - .6, 4.75, -.7, '#1f5f96')
    v.box(-W, .5, .0, W, 1.7, .06, lambda i, j, k: '#e6e6e0' if i % 11 == 0 else ('#7fa8b8' if (i + j) % 9 < 2 else '#35505c')); v.box(-3.2, 2.9, -.9, 3.2, 4.0, -.84, lambda i, j, k: '#e6e6e0' if i % 11 == 0 else ('#7fa8b8' if (i + j) % 9 < 2 else '#35505c')); v.box(-.6, 0, .03, .6, 1.8, .1, '#22303a')
    for x in range(-44, 45, 4): v.box(x * .1, 2.4, -.1, x * .1 + .05, 3.0, -.05, '#c8ccc8')
    v.box(-W, 2.95, -.12, W, 3.05, -.02, '#c8ccc8'); v.box(-3.0, 4.75, -1.1, 3.0, 5.5, -.95, '#12395a'); yazi(L, 'SU SPORLARI', 0, 4.85, -.95, '#eef6ff', .13); v.box(3.9, 2.4, -3.2, 4.0, 7.4, -3.1, '#d8dcd8')
    for i in range(16): v.box(4.0 + i * .1, 6.4 + .08 * round(math.sin(i * .6)), -3.18, 4.1 + i * .1, 7.3 + .08 * round(math.sin(i * .6)), -3.12, '#1f5f96' if (i // 4) % 2 == 0 else '#eef2f0')
    for t, a in ((W, 1), (-W, -1)): cam(v, -2.6, .7, t, 1.2, 1.0, 'x', None, ac=a)
    doldur(v); return v, L


def havuz():
    """yarış havuzu: kulvar şamandıraları, atlama taşları, tramplen; kökü ortası, 9.6x5"""
    v = Voxel(.1); v.box(-5.2, 0, -3.0, 5.2, .25, 3.0, lambda i, j, k: hexc('#d9d4c6') * (.78 if i % 6 == 0 or k % 6 == 0 else .95 + .06 * hs(i // 6, 1, k // 6))); v.erase(-4.5, .1, -2.3, 4.5, .3, 2.3)
    v.box(-4.5, .05, -2.3, 4.5, .15, 2.3, lambda i, j, k: hexc('#2f9fc0') * (.92 + .12 * hs(i // 3, 1, k // 2)) if not (abs((k + 23) % 9 - 4) < 1 and abs(i) < 41) else hexc('#1f6f94')); v.box(-4.6, .2, -2.4, 4.6, .32, -2.3, '#1f5f96'); v.box(-4.6, .2, 2.3, 4.6, .32, 2.4, '#1f5f96')
    for z in (-1.35, -.45, .45, 1.35):
        for x in range(-44, 44, 2): v.box(x * .1, .15, z - .05, x * .1 + .15, .25, z + .05, '#d8402e' if (x // 2) % 6 < 3 else '#eef2f0')
    for z in (-1.8, -.9, 0, .9, 1.8): v.box(-5.0, .25, z - .2, -4.55, .65, z + .2, '#e8e8e2'); v.box(-5.0, .65, z - .2, -4.55, .7, z + .2, '#1f5f96')
    v.box(4.7, .25, -.3, 5.1, 2.6, .3, '#c8ccc8'); v.box(3.2, 2.6, -.25, 5.1, 2.7, .25, '#4a9ab8'); v.box(5.0, 2.7, -.3, 5.1, 3.3, .3, '#c8ccc8'); [v.box(5.1, y * .3 + .3, -.2, 5.2, y * .3 + .4, .2, '#8d9296') for y in range(8)]
    for z in (-1.2, 1.2): v.box(3.9, .1, z * 2 - .1, 4.0, .8, z * 2 + .1, '#d8dcd8')
    return v


def bayrak():
    '''Bayrak Tepe: taş kaide, yüksek direk, dalgalanan bayrak'''
    v = Voxel(.1); [v.box(-r, y, -r, r, y + .3, r, BT('#a89f8c', y)) for r, y in ((1.8, 0), (1.3, .3), (.8, .6))]; v.box(-.1, .9, -.1, .1, 6.3, .1, '#dfe2e0'); v.box(-.15, 6.3, -.15, .15, 6.55, .15, '#c9a24a')
    G, Y = 48, 32
    for i in range(G):
        dy, dz = -.10 * round(i * .05) + .1 * round(math.sin(i * .28) * 1.0), .1 * round(math.sin(i * .28 + .9) * 2.2)
        for j in range(Y):
            x, y = i - 16, j - 16; ay = x * x + y * y <= 64 and (x - 2) ** 2 + y * y > 41
            yx, yy = i - 26.5, j - 16; a = math.atan2(yy, -yx) % (2 * math.pi / 5) - math.pi / 5; r = math.hypot(yx, yy); yil = r * math.cos(a) < 0
            t = (math.atan2(yy, -yx) + 2 * math.pi) % (2 * math.pi / 5); t = min(t, 2 * math.pi / 5 - t); R, q = 4.6, 1.8; lim = R * q * math.sin(math.pi / 5) / (q * math.sin(math.pi / 5 - t) + R * math.sin(t)); yil = r <= lim
            v.box(.1 + i * .1, 2.9 + j * .1 + dy, dz - .05, .2 + i * .1, 3.0 + j * .1 + dy, dz + .05, '#f2efe8' if ay or yil else (lambda a2, b, c: hexc('#c8202c') * (1.0 - .16 * (math.sin(a2 * .28 + .4) > .35))))
    return v


def kucukler():
    M = {}
    v = Voxel(.1); v.box(-.35, .25, -.9, .35, .35, .5, lambda i, j, k: '#eef0ea' if k % 2 else '#8fb6c4'); v.line((-.3, .35, -.9), (-.3, .8, -1.3), '#eef0ea'); v.box(-.35, .35, -1.0, .35, .8, -.9, '#8fb6c4'); [v.box(x, 0, z, x + .1, .25, z + .1, '#d8dcd8') for x in (-.35, .25) for z in (-.8, .4)]; M['adSezlong'] = v
    for n, c in enumerate(('#1f5f96', '#c04a30')):
        v = Voxel(.1); v.box(-.05, 0, -.05, .05, 2.2, .05, '#d8d0bc'); [v.box(-1.2 + q * .17, 1.8 + q * .08, -1.2 + q * .17, 1.2 - q * .17, 1.9 + q * .08, 1.2 - q * .17, lambda i, j, k, c=c: hexc(c if (int((math.atan2(k, i) + 7) * 1.274) % 2) else '#efe8d6')) for q in range(6)]; M['adSemsiye%d' % n] = v
    for n, c in enumerate(('#e8e6de', '#3f7f9c', '#c8603c')):
        v = Voxel(.1); [v.box(-(.7 - max(0, (abs(k) - 9)) * .09), .1 + (.02 * max(0, k - 10)), k * .1, (.7 - max(0, (abs(k) - 9)) * .09), .6, k * .1 + .1, lambda i, j, kk, c=c: hexc(c if j > 2 else '#4a3424') * (.9 + .12 * hs(i, j, kk // 4))) for k in range(-15, 16)]; [v.erase(-(.55 - max(0, (abs(k) - 9)) * .09), .3, k * .1, (.55 - max(0, (abs(k) - 9)) * .09), .7, k * .1 + .1) for k in range(-13, 14)]; [v.box(-.55, .4, z, .55, .5, z + .3, '#8a6a48') for z in (-.8, .2)]; M['adSandal%d' % n] = v
    v = Voxel(.1); [v.box(-(.55 - max(0, k - 2) * .05), .1, k * .1, (.55 - max(0, k - 2) * .05), .45, k * .1 + .1, '#eef0ea') for k in range(-14, 13)]; v.box(-.04, .4, -.1, .06, 4.6, 0, '#c8ccc8'); [v.box(-.02, .9 + j * .1, -.2 - (3.6 - j * .1) * .42, .04, 1.0 + j * .1, -.1, '#f0ece0' if (j // 6) % 3 else '#2f6f9c') for j in range(36)]; M['adYelkenli'] = v
    v = Voxel(.1); v.box(-.5, .7, -.5, .5, .78, .5, '#d8c8a0'); v.box(-.05, 0, -.05, .05, .7, .05, '#4a4a48'); [v.box(x - .2, .4, z - .2, x + .2, .46, z + .2, '#2f6a8a') or v.box(x + (.15 if x > 0 else -.2), .46, z - .2, x + (.2 if x > 0 else -.15), .9, z + .2, '#2f6a8a') for x, z in ((-.95, 0), (.95, 0))]; v.box(-.1, .78, 0, 0, .9, .1, '#a03424'); M['adMasa'] = v
    v = Voxel(.1); v.box(-.15, 0, -.15, .15, .4, .15, '#23302c'); v.box(-.05, .4, -.05, .05, 3.0, .05, '#23302c'); v.box(-.2, 3.0, -.2, .2, 3.05, .2, '#23302c'); v.box(-.25, 3.5, -.25, .25, 3.6, .25, '#23302c'); L = Voxel(.1); L.box(-.15, 3.05, -.15, .15, 3.5, .15, '#ffe2a0'); M['adLamba'], M['adLambaL'] = v, L
    v = Voxel(.1); v.box(-1, 0, -.15, 1, 1.1, .15, siva('#d8cfba', ('#8a7a66', '#9a8a74'), 3, .10)); v.box(-1, 1.1, -.2, 1, 1.2, .2, '#90583f'); M['adDuvar'] = v
    w = Voxel(.1); w.v = dict(v.v); [w.box(x, y, -.25 + .1 * (q % 2), x + .3, y + .2, .3, '#c0407f' if hs(q, 5) > .4 else ('#d868a0' if hs(q, 6) > .5 else '#4c6a34')) for q in range(70) for x, y in (((hs(q, 1) - .5) * 1.7, .5 + hs(q, 2) * .9),)]; M['adDuvarC'] = w
    v = Voxel(.1)
    for a in range(-4, 5):
        for b in range(-4, 5):
            if 11 <= a * a + b * b <= 18: [v.box(z0 + a * .1, .45 + b * .1, 0, z0 + a * .1 + .1, .55 + b * .1, .06, '#17181a') for z0 in (-.6, .6)]
    v.line((-.6, .5, 0), (-.1, .5, 0), '#a83a30'); v.line((-.1, .5, 0), (.45, .95, 0), '#a83a30'); v.line((-.3, 1.0, 0), (.45, .95, 0), '#a83a30'); v.line((-.3, 1.0, 0), (-.1, .5, 0), '#a83a30'); v.box(-.45, 1.05, -.05, -.2, 1.12, .1, '#23282a'); v.box(.4, 1.1, -.2, .5, 1.18, .25, '#8d9296'); v.line((.6, .5, 0), (.45, 1.1, 0), '#8d9296'); M['adBisiklet'] = v
    for n in range(3):
        v = Voxel(.2)
        for q in range(9 + n * 3): x, z = (hs(q, 1, n) - .5) * (2.2 + n * .5), (hs(q, 2, n) - .5) * 1.8; h = .3 + hs(q, 3, n) * (.8 + n * .4); r = .3 + hs(q, 4, n) * .4; v.box(x - r, 0, z - r, x + r, h, z + r, lambda i, j, k: hexc('#8f7a62' if hs(i // 2, j, k // 2, n) > .4 else '#6f5d4c') * (.74 + .2 * min(j, 4) / 4 + .1 * hs(i, j, k)))
        M['adKaya%d' % n] = v
    v = Voxel(.1); v.box(-2, 0, -1, 2, .35, 1, ONB('#8a6e50', 1)); [v.box(x, -.3, z, x + .2, .5, z + .2, '#5a4634') for x in (-2, 1.8) for z in (-1, .8)]; M['adTahtaIskele'] = v
    v = Voxel(.1); v.box(-.5, 0, -.4, .5, .7, .4, lambda i, j, k: hexc('#8a6742' if j % 3 else '#5f452c') * (.85 + .2 * hs(i // 4, j // 3, k // 4))); [v.box(x, 0, z, x + .1, .72, z + .1, '#4a3522') for x in (-.5, .4) for z in (-.42, .33)]; v.box(-.3, .7, -.2, .2, .78, .2, '#a3865c'); M['adKasa'] = v
    v = Voxel(.1); v.box(-.8, .1, -.45, .8, 1.0, .45, PAS('#3f6a4e', 3, .2)); v.box(-.85, 1.0, -.5, .85, 1.12, .1, PAS('#355a42', 4, .2)); v.box(-.7, .95, .1, .7, 1.15, .4, '#4a463c'); [v.box(x, 0, z, x + .15, .15, z + .15, '#17181a') for x in (-.7, .55) for z in (-.35, .2)]; M['adKonteyner'] = v
    v = Voxel(.1); [v.box(x, 0, -.05, x + .1, 2.0, .05, '#5a4634') for x in (-.9, .8)]; v.box(-.95, .8, -.06, .95, 1.8, .04, '#7a5c3c'); v.box(-1.1, 1.8, -.25, 1.1, 1.9, .3, '#6a3a2c')
    for q, (x, y, w, h) in enumerate(((-.8, 1.25, .5, .45), (-.2, 1.0, .4, .6), (.3, 1.3, .5, .4), (-.75, .85, .4, .3), (.35, .88, .4, .32))): v.box(x, y, .04, x + w, y + h, .07, ('#e6dfc8', '#d8c890', '#e8e4d8', '#c8d0c8', '#d8b0a0')[q]); [v.box(x + .1, y + h - .15 - k * .1, .07, x + w - .1, y + h - .1 - k * .1, .08, '#6a6458') for k in range(2)]
    M['adPano'] = v
    v, L = Voxel(.1), Voxel(.1); v.box(-.05, 0, -.05, .05, .7, .05, '#3a3d3e'); v.box(-.35, .6, -.25, .35, 1.4, .25, PAS('#d8a820', 3, .15)); v.box(-.35, 1.4, -.2, .35, 1.5, .2, '#c09018'); v.box(-.2, 1.2, .25, .2, 1.28, .3, '#22262a'); yazi(v, 'PTT', 0, .75, .25, '#23407a', .05); M['adPosta'] = v
    v = Voxel(.1); v.box(-.8, 0, -.8, .8, .45, .8, BT('#8f8b80', 7)); v.erase(-.6, .3, -.6, .6, .5, .6); v.box(-.6, .2, -.6, .6, .3, .6, '#0c0e10'); [v.box(-.6, .35, z, .6, .42, z + .1, '#5a4438') for z in (-.5, -.25, 0, .25, .45)]; [v.box(x, .35, -.6, x + .08, .42, .6, '#6a5040') for x in (-.3, .2)]; v.box(-.8, .45, .7, .8, .5, .8, '#b8a030'); M['adIzgara'] = v
    v = Voxel(.1); silindir(v, 0, 0, 0, .7, 1.1, BT('#c9c2b0', 8)); silindir(v, 0, 0, .7, .8, 1.2, '#d8d2c2'); silindir(v, 0, 0, .72, .82, .9, '#4a9ab0'); [v.box(math.cos(a) * 1.25 - .08, 0, math.sin(a) * 1.25 - .08, math.cos(a) * 1.25 + .08, 2.0, math.sin(a) * 1.25 + .08, '#d8d2c2') for a in [q * math.pi / 3 for q in range(6)]]; kubbe(v, 0, 0, 2.0, 1.5, '#6f8a80', 6, .55); M['adSadirvan'] = v
    v = Voxel(.1); v.box(-2, 0, -.5, 2, .3, .5, BT('#b0aa9c', 4)); [v.box(x, .3, .2, x + .2, .55, .4, '#33302c') for x in (-1.2, 1.0)]; M['adRihtim'] = v
    v = Voxel(.1); v.box(-.7, .4, -.2, .7, .5, .25, ONB('#7a5a3c', 2)); v.box(-.7, .5, -.25, .7, .95, -.15, ONB('#7a5a3c', 3)); [v.box(x, 0, -.2, x + .1, .4, .2, '#2c3238') for x in (-.6, .5)]; M['adBank'] = v
    v, L = Voxel(.1), Voxel(.1); v.box(-3.2, 0, -3.6, 3.2, .4, 1.6, ONB('#8a6a48', 5)); v.box(-3.0, .4, -3.6, 1.0, 2.6, -.8, AH('#7a5a40', 6)); cati(v, -3.0, 1.0, -3.6, -.8, 2.6, .7, '#8b523e', 2, .4); v.box(-2.6, 1.0, -.8, .4, 1.8, -.74, '#35474f'); [v.box(x, .4, z, x + .1, 2.5, z + .1, '#6e5238') for x in (-3.1, 0, 3.0) for z in (1.4,)] + [v.box(3.0, .4, -3.5, 3.1, 2.5, -3.4, '#6e5238')]
    [v.box(-3.2, 2.5, -.8 + q * .3, 3.2, 2.58, -.72 + q * .3, '#9a7a54') for q in range(9)]; v.box(-2.8, 2.7, 1.5, 2.8, 3.25, 1.6, '#3a2a20'); yazi(L, 'KALPAZANKAYA', 0, 2.75, 1.6, '#f0dca8', .1); M['adKalpazan'], M['adKalpazanL'] = v, L
    return M


if __name__ == '__main__':
    M = kucukler()
    for ad, r in (('adKosk0', kosk(0)), ('adKosk1', kosk(1, '#4a3a30', '#2f2a26', True)), ('adKosk2', kosk(2, '#d9b46a', '#e8e2d2')), ('adSait', kosk(3, '#eeeade', '#4a5a6a', tab='SAİT FAİK')), ('adYani', aya_yani()), ('adManastir', manastir()), ('adIskele', iskele()), ('adKulup', kulup()), *(('adLokanta%d' % s, lokanta(s)) for s in range(3))): M[ad], M[ad + 'L'] = r
    M.update({'adKule0': kule_ev(0), 'adKule1': kule_ev(1, '#b9c4b4'), 'adHavuz': havuz(), 'adBayrak': bayrak(), **{'adSira%d' % s: sira(s) for s in range(3)}, **{'adBahce%d' % s: bahce_evi(s) for s in range(2)}})
    yaz_glb({k: m for k, m in M.items() if m.v}, sys.argv[1])
