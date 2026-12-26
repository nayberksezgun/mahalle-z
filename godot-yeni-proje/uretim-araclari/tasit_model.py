#!/usr/bin/env python3
"""Yolculuk taşıtları (motor, sal, traktör, ambulans, drezin, teleferik, otobüs, bisiklet) ve yan bölgelerin ufku -> varliklar/tasit.glb
Bütün taşıtların önü -z. Tekerlek modelleri dingil ortasından, x ekseninde döner. Kullanım: python3 tasit_model.py <ham.glb>; sonra nesne_hafiflet.py 18"""
import sys, math
from voxel_modeller import Voxel, hs, hexc, yaz_glb
PAS = ('#733824', '#8a4a2c', '#a05634')


def b_(renk, pas=.06, s=1):      # boyalı sac
    t = hexc(renk)
    return lambda i, j, k: hexc(PAS[int(hs(i, k, s) * 2.99)]) if hs(i // 2, j // 2, k // 2 + s) < pas else t * (.9 + .16 * hs(i // 3, j // 3, k // 3 + s))


def ah(s=1): return lambda i, j, k: hexc(('#7a5a3a', '#8b6844', '#684a2e')[int(hs(i // 2, s, k // 9) * 2.99)]) * (.86 + .22 * hs(i, j, k // 3))


def silindir(v, cx, cy, cz, r, x0, x1, c, ic=0.0):      # x boyunca
    R = v.r; n = int(r / R) + 1
    for j in range(-n, n + 1):
        for k in range(-n, n + 1):
            d = math.hypot((j + .5) * R, (k + .5) * R)
            if ic <= d <= r: v.box(x0, cy + j * R, cz + k * R, x1, cy + (j + 1) * R, cz + (k + 1) * R, c)


def teker(r, w, jant='#8a8f92', res=.05, tel=False):
    v = Voxel(res); silindir(v, 0, 0, 0, r, -w / 2, w / 2, lambda i, j, k: hexc('#26272a') * (1.25 if (j + k) % 3 == 0 else .95), r * .74)
    if tel:
        for a in range(8): v.line((0, 0, 0), (0, math.sin(a * .785) * r * .74, math.cos(a * .785) * r * .74), jant)
        silindir(v, 0, 0, 0, r * .22, -w / 2, w / 2, '#5a6064')
    else:
        silindir(v, 0, 0, 0, r * .74, -w / 2 + res, w / 2 - res, lambda i, j, k: hexc(jant) * (.8 if (j * k) % 5 == 0 else 1)); silindir(v, 0, 0, 0, r * .2, -w / 2, w / 2, '#4a4e52')
    return v


def motor():
    v = Voxel(.05); K = b_('#8f2f28', .05, 3); M = '#8b9094'; S = '#2a2b2e'
    v.box(-.10, .62, -.42, .10, .88, .08, K); v.box(-.15, .66, -.36, .15, .84, .02, K); v.box(-.10, .78, -.36, .10, .92, -.02, b_('#a83a30', .03, 5)); v.box(-.15, .72, -.30, .15, .78, -.05, '#e2d6b8')      # depo, şerit
    v.box(-.13, .74, .08, .13, .84, .72, '#3a2a20'); v.box(-.10, .84, .12, .10, .87, .66, '#4c382a')                                             # sele
    v.box(-.10, .30, -.30, .10, .62, .14, lambda i, j, k: hexc('#9aa0a2') * (.72 if j % 2 else 1.05)); v.box(-.18, .32, -.22, .18, .46, .06, '#6f7578')   # motor bloğu
    v.box(-.05, .28, -.34, .05, .34, .62, S); v.line((0, .62, .10), (0, .34, .68), S, 2); v.line((0, .66, -.40), (0, .30, -.32), S, 2)              # şasi
    for x in (-.11, .08):
        v.line((x, .34, -.92), (x, .98, -.55), M); v.line((x, .33, .72), (x, .74, .50), M)                                                       # çatal, amortisör
    v.box(-.10, .62, -1.06, .10, .67, -.66, K); v.box(-.10, .66, .46, .10, .71, 1.02, K)                                                        # çamurluklar
    v.box(-.36, .98, -.52, .36, 1.03, -.47, S); v.box(-.40, .96, -.52, -.28, 1.05, -.40, '#1c1c1e'); v.box(.28, .96, -.52, .40, 1.05, -.40, '#1c1c1e')  # gidon
    v.box(-.12, .80, -.72, .12, 1.0, -.58, M); v.box(-.08, .84, -.76, .08, .96, -.72, '#fff2c4')                                              # far
    v.box(.14, .26, -.10, .22, .34, .95, M); v.box(.13, .25, .55, .23, .36, 1.0, '#a8adb0'); v.box(-.06, .74, .98, .06, .82, 1.04, '#c0392b')       # egzoz, stop
    v.box(-.28, .50, .34, -.12, .78, .80, '#5b4632'); v.box(.12, .50, .34, .28, .78, .80, '#5b4632'); v.box(-.28, .66, .34, .28, .70, .80, '#3d2e20')   # heybe
    return v


def bisiklet():
    v = Voxel(.05); K = b_('#3f7a6a', .08, 2)
    for a, b in (((0, .35, .55), (0, .85, .35)), ((0, .85, .35), (0, .85, -.40)), ((0, .85, -.40), (0, .32, .05)), ((0, .32, .05), (0, .85, .35)), ((0, .32, .05), (0, .35, .55)), ((0, .98, -.42), (0, .35, -.55))): v.line(a, b, '#3f7a6a')
    v.box(-.10, .90, .24, .10, .96, .52, '#3a2a20'); v.box(-.30, 1.0, -.46, .30, 1.05, -.41, '#26272a'); v.box(-.15, .30, .02, .15, .35, .08, '#26272a'); v.box(-.15, .80, -.85, .15, 1.0, -.55, ah(3)); return v


def sal():
    v = Voxel(.1)
    for q in range(8):
        x = -1.2 + q * .3; o = .1 * (hs(q, 1, 1) - .5)
        for k in range(-17, 18):
            for i in range(3):
                for j in range(3):
                    if (i, j) in ((0, 0), (2, 0), (0, 2), (2, 2)): continue
                    v.put(x + i * .1, j * .1, k * .1 + o, hexc(('#6b4d31', '#7c5b3b', '#5a4029')[int(hs(q, j, k // 6) * 2.99)]) * (1.25 if abs(k) == 17 else 1), .05)
    for z in (-1.3, 0, 1.2): v.box(-1.3, .3, z, 1.3, .4, z + .15, ah(2)); [v.box(x, .3, z - .05, x + .1, .45, z + .2, '#b09468') for x in (-1.0, -.4, .3, .9)]
    v.box(-.9, .4, .5, -.3, .9, 1.1, ah(5)); v.box(-.9, .6, .5, -.3, .65, 1.12, '#4a4a48'); v.box(.5, .4, .7, 1.0, .75, 1.2, '#8a7d62'); return v


def traktor():
    v = Voxel(.1); K = b_('#a8402c', .10, 4)
    v.box(-.4, .7, -1.9, .4, 1.5, -.2, K); v.box(-.45, .8, -1.95, .45, 1.4, -1.85, lambda i, j, k: '#2a2a2c' if j % 2 else '#8a8f92'); v.box(-.3, .4, -1.7, .3, .7, 1.2, '#3a3c3e'); v.box(-.35, 1.0, -2.0, -.2, 1.15, -1.9, '#fff2c4'); v.box(.2, 1.0, -2.0, .35, 1.15, -1.9, '#fff2c4')
    v.box(-1.0, 1.0, .2, -.5, 1.6, 1.4, K); v.box(.5, 1.0, .2, 1.0, 1.6, 1.4, K); v.box(-.5, .8, -.2, .5, 1.0, 1.4, '#3a3c3e'); v.box(-.3, 1.2, .5, .3, 1.3, 1.0, '#2f3033'); v.box(-.3, 1.3, .9, .3, 1.8, 1.0, '#2f3033')
    v.box(-.05, 1.3, -.2, .05, 1.8, -.1, '#26272a'); v.box(-.25, 1.75, -.15, .25, 1.8, .15, '#26272a'); v.box(.25, 1.5, -1.3, .35, 2.4, -1.2, '#2c2c2e'); v.box(-.5, .5, 1.4, .5, .9, 1.6, '#4a4a48'); return v


def ambulans():
    v = Voxel(.1); K = b_('#d9d6cc', .10, 6); C = '#27343a'
    v.box(-1.0, .5, -1.2, 1.0, 2.5, 2.4, K); v.box(-1.0, .5, -2.4, 1.0, 1.4, -1.2, K); v.box(-.95, 1.4, -1.9, .95, 2.2, -1.2, K); v.box(-.85, 1.45, -1.95, .85, 2.1, -1.85, C); v.box(-1.02, 1.5, -1.7, -.95, 2.1, -1.2, C); v.box(.95, 1.5, -1.7, 1.02, 2.1, -1.2, C)
    v.box(-1.03, 1.1, -1.2, 1.03, 1.35, 2.4, '#b0342c'); v.box(-.9, .7, 2.38, .9, 2.3, 2.45, K); v.box(-.03, .7, 2.4, .03, 2.3, 2.48, '#55585a'); v.box(-.7, 1.6, 2.42, -.2, 2.1, 2.48, C); v.box(.2, 1.6, 2.42, .7, 2.1, 2.48, C)
    v.box(-.95, .7, 2.42, -.75, .95, 2.5, '#c0392b'); v.box(.75, .7, 2.42, .95, .95, 2.5, '#c0392b'); v.box(-.6, 2.5, -1.1, .6, 2.7, -.8, '#3a3c3e'); v.box(-.6, 2.5, -1.1, -.2, 2.72, -.8, '#2f62b0'); v.box(.2, 2.5, -1.1, .6, 2.72, -.8, '#b0342c')
    v.box(-.15, 1.55, 2.44, .15, 1.65, 2.5, '#b0342c'); v.box(-.9, .4, -2.4, .9, .5, 2.3, '#2c2d30'); return v


def drezin():
    v = Voxel(.1)
    v.box(-1.0, .5, -1.3, 1.0, .6, 1.3, ah(1)); v.box(-1.0, .4, -1.3, -.8, .5, 1.3, '#4a4e52'); v.box(.8, .4, -1.3, 1.0, .5, 1.3, '#4a4e52'); v.box(-.15, .6, -.35, .15, 1.3, -.15, '#5a6064'); v.box(-.15, .6, .15, .15, 1.3, .35, '#5a6064'); v.box(-.2, 1.3, -.3, .2, 1.4, .3, '#8a4a2c')
    v.box(-.9, .6, -1.2, -.4, .95, -.8, ah(6)); v.box(.5, .6, .8, .9, 1.1, 1.2, '#8a7d62'); v.box(.7, .6, -1.25, .8, 1.6, -1.15, '#3a3c3e'); v.box(.6, 1.6, -1.3, .9, 1.9, -1.1, '#e8b04a'); return v


def drezin_kol():      # ortadan sallanan kol, z boyunca
    v = Voxel(.1); v.box(-.05, -.05, -1.0, .05, .05, 1.0, '#4a4e52'); v.box(-.5, -.05, -1.05, .5, .05, -.95, ah(2)); v.box(-.5, -.05, .95, .5, .05, 1.05, ah(3)); return v


def teleferik():
    v = Voxel(.1); K = b_('#c79a32', .12, 7); C = '#2f4a4e'
    v.box(-1.0, 0, -1.2, 1.0, .15, 1.2, '#4a4e52'); v.box(-1.0, .15, -1.2, 1.0, .9, 1.2, K); v.box(-.9, .3, -1.1, .9, .9, 1.1, '#3a3c3e'); v.erase(-.9, .3, -1.1, .9, .9, 1.1)
    for x in (-1.0, .9):
        for z in (-1.2, 1.1): v.box(x, .9, z, x + .1, 2.1, z + .1, K)
    v.box(-1.0, 2.1, -1.2, 1.0, 2.3, 1.2, K); v.box(-1.05, .45, -1.25, 1.05, .6, 1.25, '#e2d6b8'); v.erase(-.9, .4, -1.1, .9, .7, 1.1); v.box(-.05, 2.3, -.05, .05, 4.2, .05, '#3a3c3e'); v.box(-.1, 4.1, -.5, .1, 4.3, .5, '#5a6064'); v.box(-.15, 4.3, -.45, .15, 4.55, -.2, '#8a8f92'); v.box(-.15, 4.3, .2, .15, 4.55, .45, '#8a8f92'); return v


def otobus():
    v = Voxel(.1); K = b_('#6a7a80', .12, 9); C = '#20292e'
    v.box(-1.15, .5, -3.4, 1.15, 2.7, 3.4, K); v.box(-1.17, 1.6, -3.0, 1.17, 2.2, 3.1, lambda i, j, k: C if k % 9 < 7 else '#5a686e'); v.box(-1.0, 1.4, 3.38, 1.0, 2.3, 3.45, C); v.box(-1.19, 1.85, -3.0, 1.19, 1.92, 3.1, '#8a8f92'); v.box(-1.0, 1.4, -3.45, 1.0, 2.4, -3.38, C)
    v.box(-1.17, 1.0, -3.4, 1.17, 1.15, 3.4, '#c79a32'); v.box(-1.1, .6, 3.4, -.9, .9, 3.5, '#c0392b'); v.box(.9, .6, 3.4, 1.1, .9, 3.5, '#c0392b'); v.box(-.9, 2.7, -2.4, .3, 2.9, .6, ah(4)); v.box(.4, 2.7, .8, .9, 3.0, 2.2, '#8a7d62'); return v


# ------------------------------------------------------------------ yan bölgelerin ufku (.5 m)
R = .5


def tepe(v, boy, orta, renk, en=34, t=0, z=(-4, 2)):
    x = -44.0; H = {}
    while x < 44:
        h = max(0.0, boy * math.exp(-((x - orta) / (en * .5)) ** 2) + 1.2 * math.sin(x * .21 + t) + .8 * math.sin(x * .47 + 2 * t)); H[round(x)] = h
        if h >= R: v.box(x, 0, z[0], x + R, round(h / R) * R, z[1], lambda i, j, k: hexc(renk) * (.82 + .3 * round(hs(i // 3, j // 2, k // 2) * 2) / 2))
        x += R
    return lambda x: H.get(round(x), 0)


def agac(v, x, z, y, h, c='#26382a'):
    for j in range(int(h / R)): w = max(.5, (1 - j / (h / R)) * h * .42); v.box(x - w / 2, y + j * R, z - w / 2, x + w / 2, y + (j + 1) * R, z + w / 2, lambda i, jj, k: hexc(c) * (.8 + .35 * hs(i, jj, k)))


class Uzak(Voxel):
    """uzaktan görülen: arka ve alt yüzler atılır"""
    def mesh(self, ground=True):
        import numpy as np
        P, N, C, I = super().mesh(ground); I = np.asarray(I).reshape(-1, 3); n = np.asarray(N)[I[:, 0]]; I = I[(n[:, 2] > -.5) & (n[:, 1] > -.5)]
        u, y = np.unique(I.ravel(), return_inverse=True); return np.asarray(P)[u], np.asarray(N)[u], np.asarray(C)[u], y.astype(np.asarray(I).dtype)


def ufuk(ad):
    v, i = Uzak(R), Uzak(R)
    if ad == 'degirmendere':
        f = tepe(v, 9, 14, '#4a5a3c', 40, 1); [agac(v, x, 2.5, f(x) * .4, 5 + 3 * hs(x, 1, 1)) for x in range(-40, 42, 4)]
        v.box(-9, 0, 2, -1, 7, 6, '#7d7768'); v.box(-9.5, 7, 1.5, -.5, 8, 6.5, '#6b3f30'); v.box(-8, 8, 2.5, -2, 9.5, 5.5, '#6b3f30'); v.box(-3, 8, 3, -2, 12, 4, '#6a6760')
        for a in range(28): v.put(1.5 + math.cos(a * .224) * 3, 3.5 + math.sin(a * .224) * 3, 5.5, '#5a4029'); v.put(1.5 + math.cos(a * .224) * 1.5, 3.5 + math.sin(a * .224) * 1.5, 5.5, '#5a4029')
        i.box(-7, 3, 6, -6, 4.5, 6.5, '#ffc562'); i.box(-4, 3, 6, -3, 4.5, 6.5, '#ffc562')
    elif ad == 'sarikaya':
        tepe(v, 7, -18, '#a8804a', 30, 2); tepe(v, 5, 20, '#9a7444', 26, 4)
        for q, (x, w, h) in enumerate(((-24, 5, 13), (-15, 3.5, 9), (16, 5, 15), (24, 4, 10), (30, 6, 7))): [v.box(x + (hs(j, q, 1) - .5), j * R, 2, x + w * (1 - .4 * math.sin(j * .5) ** 2), (j + 1) * R, 5, lambda a, b, c: hexc('#b98a4e') * (.8 + .3 * (b % 4 == 0))) for j in range(int(h / R))]
        for x, w, h in ((-7, 5, 3.5), (0, 4, 4.5), (6, 5, 3)): v.box(x, 0, 4, x + w, h, 7, '#c79a62'); v.box(x + 1, 1, 7, x + 2, 2.5, 7.5, '#2a2018')
        i.box(1.5, 1.5, 7, 2.5, 3, 7.5, '#ffc562')
    elif ad == 'belediye':
        for q in range(15):
            x = -38 + q * 5.2; h = 8 + 14 * hs(q, 3, 3) + (6 if abs(q - 7) < 3 else 0); v.box(x, 0, -2 + 3 * hs(q, 1, 1), x + 4.4, h, 3, lambda a, b, c, q=q: hexc(('#5f6468', '#6d665c', '#58606a')[q % 3]) * (.55 if (a % 3 == 1 and b % 4 in (1, 2)) else 1))
            if hs(q, 7, 7) > .45: i.box(x + 1.5, 3 + 2 * int(3 * hs(q, 8, 8)), 3, x + 2, 4 + 2 * int(3 * hs(q, 8, 8)), 3.5, '#ffc562')
        v.box(-1, 28, 0, 0, 33, 1, '#4a4e52'); i.box(-1.5, 32, 1, .5, 33.5, 1.5, '#ff4a30')
    elif ad in ('kurt_deresi', 'karanlik_koru'):
        f = tepe(v, 14, 8 if ad[0] == 'k' and ad[1] == 'u' else -6, '#2f3b34', 46, 3); [agac(v, x + hs(x, 1, 2) * 2, 2.5, f(x) * .5, 7 + 5 * hs(x, 1, 1), '#1d2b22') for x in range(-42, 43, 3)]
        x = 9 if ad == 'kurt_deresi' else -8; y = f(x)
        for j in range(26):
            w = 2.4 - j * .075; [v.box(x + s * w / 2, y + j * R, 2.5, x + s * w / 2 + .5, y + (j + 1) * R, 3, '#6a5f58') for s in (-1, 1)]
            if j % 4 == 0: v.box(x - w / 2, y + j * R, 2.5, x + w / 2, y + j * R + .5, 3, '#6a5f58')
        i.box(x - .5, y + 13, 3, x + .5, y + 14, 3.5, '#ff4a30')
    elif ad == 'sisli_koru':
        f = tepe(v, 6, 0, '#5a6862', 60, 5); [agac(v, x + hs(x, 1, 2) * 2, 2.5, f(x) * .3, 9 + 7 * hs(x, 1, 1), ('#46554c', '#55645c')[x % 2]) for x in range(-42, 43, 2)]
        v.box(-12, 0, 3, -8, 12, 6, '#6a6a64'); v.box(-12.5, 12, 2.5, -7.5, 13, 6.5, '#4a3c36'); v.box(-11, 13, 3.5, -9, 15, 5.5, '#4a3c36'); v.box(-11, 8.5, 6, -9, 11, 6.5, '#20241f'); i.box(-10.5, 9, 6.3, -9.5, 10, 6.6, '#ffd98a')
    elif ad == 'camlibel':
        f = tepe(v, 12, 16, '#5a7a44', 44, 2); tepe(v, 18, -20, '#6a7a78', 40, 6, (-8, -5))
        for q, x in enumerate((-10, -3, 5, 12, 20)): y = f(x); v.box(x, y, 3, x + 4, y + 3, 6, '#8a6844'); v.box(x - .5, y + 3, 2.5, x + 4.5, y + 4, 6.5, '#5b4a3a'); v.box(x + .5, y + 4, 3, x + 3.5, y + 5, 6, '#5b4a3a'); i.box(x + 1.5, y + 1, 6, x + 2.5, y + 2, 6.5, '#ffc562')
        [agac(v, x, 2, f(x) * .8, 6 + 3 * hs(x, 1, 1), '#2c4a30') for x in range(-40, 42, 5)]
    elif ad == 'yaban_tepe':
        f = tepe(v, 20, 4, '#8a7a44', 30, 1); [agac(v, x, 2.5, 0, 4 + 3 * hs(x, 1, 1), '#4a5a30') for x in range(-40, 42, 4)]; y = f(4); v.box(2, y, 2, 5, y + 3, 4, '#6a5038'); v.box(1.5, y + 3, 1.5, 5.5, y + 4, 4.5, '#4a3626'); i.box(3, y + 1, 4, 4, y + 2, 4.5, '#ffc562')
    elif ad == 'sarnic':
        f = tepe(v, 8, -10, '#4f6a48', 50, 4); [agac(v, x, 2, 0, 7 + 4 * hs(x, 1, 1)) for x in range(-42, 43, 4)]
        for q in range(8): x = -14 + q * 4; h = 9 if q not in (2, 5) else 5; v.box(x, 0, 5, x + 1.5, h, 6.5, '#b0a88e'); v.box(x - .5, h, 4.5, x + 2, h + 1, 7, '#c4bca0')
        v.box(-14.5, 10, 4.5, -5, 11.5, 7, '#b0a88e'); i.box(-.5, 1, 7, .5, 2, 7.5, '#8fd0d8')
    return v, i


if __name__ == '__main__':
    M = {'motor': motor(), 'motorTeker': teker(.33, .14, tel=True), 'bisiklet': bisiklet(), 'bisikletTeker': teker(.34, .05, tel=True), 'sal': sal(), 'traktor': traktor(), 'traktorArka': teker(.8, .4, '#c79a32', .1), 'traktorOn': teker(.4, .25, '#c79a32', .1),
         'ambulans': ambulans(), 'ambulansTeker': teker(.42, .25, res=.1), 'drezin': drezin(), 'drezinTeker': teker(.35, .15, '#6a6f72', .1), 'drezinKol': drezin_kol(), 'teleferik': teleferik(), 'otobus': otobus(), 'otobusTeker': teker(.5, .3, res=.1)}
    for ad in ('degirmendere', 'sarikaya', 'belediye', 'kurt_deresi', 'sisli_koru', 'camlibel', 'karanlik_koru', 'yaban_tepe', 'sarnic'): M['ufuk_' + ad], M['ufuk_%s_isik' % ad] = ufuk(ad)
    yaz_glb(M, sys.argv[1])
