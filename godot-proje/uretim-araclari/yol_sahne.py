#!/usr/bin/env python3
"""Yol sahnesi (kodlar/yol.gd): dört bölgenin ufuk çizgisi, elektrik direği, yol tabelası -> varliklar/yol_sahne.glb
Kullanım: python3 yol_sahne.py <ham.glb>   ardından nesne_hafiflet.py. "<ad>_isik" adlı modeller ışıklı parçalardır."""
import sys, math
import numpy as np
from voxel_modeller import Voxel as _V, hs, hexc, yaz_glb


class Voxel(_V):
    """uzaktan görülen modeller: kare kare gürültü yok, arka yüzler atılır (dosya küçülür)"""
    def box(self, *a, **k):
        k['jit'] = 0; super().box(*a, **k)

    def put(self, x, y, z, col, jit=0):
        super().put(x, y, z, col, 0)

    def mesh(self, ground=True):
        P, N, C, I = super().mesh(ground)
        I = np.asarray(I).reshape(-1, 3); n = np.asarray(N)[I[:, 0]]
        I = I[(n[:, 2] > -.5) & (n[:, 1] > -.5)] if self.r >= .5 else I
        u, y = np.unique(I.ravel(), return_inverse=True)
        return np.asarray(P)[u], np.asarray(N)[u], np.asarray(C)[u], y.astype(np.asarray(I).dtype)

R = .5


def dk(c, a=.86, b=.2):
    t = hexc(c)
    return lambda i, j, k: t * (a + b * round(hs(i // 3, j // 2, k // 2) * 2) / 2)


def bina(v, x0, z0, x1, z1, h, duvar, cam='#1d2326', pen=(1.5, 2.5), isik=None, yanan=()):
    """Kutu bina + ön yüzde pencere ızgarası. yanan: ışığı yanan (sütun, kat) çiftleri isik modeline yazılır."""
    v.box(x0, 0, z0, x1, h, z1, dk(duvar))
    s = 0
    x = x0 + 1.0
    while x + .9 < x1:
        kat = 0
        y = 1.5
        while y + 1.4 < h:
            if (s, kat) in yanan:
                isik.box(x, y, z1, x + 1, y + 1.5, z1 + .5, '#ffc562')
            else:
                v.box(x, y, z1 - .5, x + 1, y + 1.5, z1, cam)
            y += pen[1] + .5; kat += 1
        x += pen[0] + 1; s += 1


def besik(v, x0, z0, x1, z1, y, renk):
    """beşik çatı (sırt x boyunca)"""
    d = (z1 - z0) / 2; n = int(d / R)
    for a in range(n + 1):
        v.box(x0 - .5, y + a * R, z0 - .5 + a * R, x1 + .5, y + (a + 1) * R, z1 + .5 - a * R, dk(renk))


def servi(v, x, z, h):
    for j in range(int(h / R)):
        w = max(.5, 1.6 * math.sin(min(1, (j + 1) / (h / R)) * math.pi * .92 + .2))
        v.box(x - w / 2, j * R, z - w / 2, x + w / 2, (j + 1) * R, z + w / 2, dk('#26382a', .8, .4))


def tepe(v, boy, kesme, renk, en=34, tohum=0):
    """ufuk boyunca uzanan yumuşak tepe; döndürür: x -> yükseklik"""
    f = lambda x: max(0.0, boy * math.exp(-((x - kesme) / (en * .5)) ** 2) + 1.2 * math.sin(x * .21 + tohum) + .8 * math.sin(x * .47 + 2 * tohum))
    x = -40.0
    while x < 40:
        h = f(x)
        if h >= R:
            v.box(x, 0, -4, x + R, round(h / R) * R, 2, dk(renk, .82, .3))
        x += R
    return f


def korkuteli():
    v, i = Voxel(R), Voxel(R)
    renk = ['#8f8573', '#7c7f7a', '#94836a', '#6f7468', '#8a7a6e', '#a08e74']
    x = -31.0; a = 0
    while x < 30:
        w = 4 + int(hs(a, 3, 1) * 5); h = 4 + int(hs(a, 7, 2) * 3) * 3
        z = -3 if a % 2 else 0
        if not (-9 < x + w / 2 < 1):
            bina(v, x, z - 3, x + w, z + 1, h, renk[a % 6])
            if h < 9: besik(v, x, z - 3, x + w, z + 1, h, ['#7a3f2c', '#6b3a2b', '#84503a'][a % 3])
            else: v.box(x + 1, h, z - 2, x + 2, h + 1.5, z - 1, '#5c5f5e'); v.box(x, h, z - 3, x + w, h + .5, z + 1, '#5e5a50')
        x += w + .5 + hs(a, 1, 9) * 1.5; a += 1
    # cami: kubbe ve minare
    v.box(-8.5, 0, -5, .5, 6, 2, dk('#a59c86')); v.box(-7, 6, -4, -1, 7, 1, dk('#978e79'))
    for j in range(7):
        r = 3.2 * math.cos(math.asin(min(1, j / 6.8)))
        for p in range(-7, 7):
            for q in range(-7, 7):
                if math.hypot(p + .5, q + .5) * R <= r: v.put(-4 + p * R + .01, 7 + j * R + .01, -1.5 + q * R + .01, hexc('#5f7470') * (.86 + .2 * hs(p, j, q)))
    for x in (-7, -4.5, -2): v.box(x, 1.5, 1.5, x + 1, 4.5, 2, '#1d2326')
    v.box(1, 0, -1, 2.5, 17, .5, dk('#b0a68f')); v.box(.5, 12, -1.5, 3, 13, 1, dk('#978e79'))
    for j in range(5): v.box(1 + j * .15, 17 + j * .7, -1 + j * .15, 2.5 - j * .15, 17.7 + j * .7, .5 - j * .15, '#4f625f')
    # su kulesi
    for x in (18, 21): v.box(x, 0, -6, x + .5, 11, -5.5, '#4c4a45'); v.box(x, 0, -3.5, x + .5, 11, -3, '#4c4a45')
    v.box(17, 11, -7, 22.5, 15, -2, dk('#7d5a45')); v.box(17.5, 15, -6.5, 22, 15.5, -2.5, '#5c4335')
    i.box(-1.5, 1, 4, 1.5, 3, 4.5, '#ff7a24'); i.box(-1, 3, 4, 1, 4, 4.5, '#ff9a34'); i.box(-.5, 1, 4.5, .5, 3.5, 5, '#ffd27a'); i.box(-.5, 4, 4, .5, 5, 4.5, '#ffb84c')   # barikattaki ateş
    v.box(-6, 0, 3, 6, 1.5, 3.5, dk('#4a3626')); v.box(-5, 1.5, 3, -2.5, 2.5, 3.5, '#5b4432'); v.box(2.5, 1.5, 3, 4.5, 2, 3.5, '#3b2c20')
    return v, i


def panematikos():
    v, i = Voxel(R), Voxel(R)
    f = tepe(v, 11, 3, '#4a5239', 38, 1)
    t = 11.0
    def b(x0, x1, h, z0=-5, z1=0, **k):
        w = Voxel(R); q = Voxel(R)
        bina(w, x0, z0, x1, z1, h, k.get('c', '#a7a392'), isik=q, yanan=k.get('y', ()))
        for (p, r, s), c in w.v.items(): v.v[(p, r + int(t / R), s)] = c
        for (p, r, s), c in q.v.items(): i.v[(p, r + int(t / R), s)] = c
    b(-12, -2, 10, y=((1, 2),)); b(8, 18, 10); b(-2, 8, 13, -5, 1, c='#b3ae9b'); b(.5, 5.5, 18, -4, 0, c='#9c9786')
    v.box(-13, t + 10, -5.5, -2, t + 10.5, .5, '#5f594d'); v.box(8, t + 10, -5.5, 19, t + 10.5, .5, '#5f594d')
    for j in range(5): v.box(.5 + j * .5, t + 18 + j * .5, -4 + j * .4, 5.5 - j * .5, t + 18.5 + j * .5, 0 - j * .4, dk('#6b3a2b'))
    v.box(2.5, t + 14.5, 0, 3.5, t + 16.5, .5, '#6e2a22'); v.box(2, t + 15, 0, 4, t + 16, .5, '#6e2a22')   # solmuş artı işareti
    v.box(2, t, 1, 4, t + 3, 1.5, '#1d2326')
    for x, h in ((-17, 7), (-14.5, 9), (21, 8), (23, 6)): 
        w = Voxel(R); servi(w, x, -1, h); y0 = int(max(0, f(x) - 1) / R)
        for (p, r, s), c in w.v.items(): v.v[(p, r + y0, s)] = c
    for a, x in enumerate((-29, -23.5, -18, 20, 26)):   # eteklerde köy
        h = 4 + (a % 2); bina(v, x, 1, x + 4.5, 4, h, ['#8f8573', '#a08e74', '#7c7f7a'][a % 3]); besik(v, x, 1, x + 4.5, 4, h, '#6b3a2b')
    return v, i


def fabrika():
    v, i = Voxel(R), Voxel(R)
    for x, h in ((-14, 23), (-8.5, 27), (15, 21)):
        for j in range(int(h / R)):
            w = 1.75 - .75 * j * R / h
            c = '#8d4a3b' if (j // 5) % 2 and j * R > h * .55 else '#8a8378'
            v.box(x - w, j * R, -5 - w, x + w, (j + 1) * R, -5 + w, dk(c))
        i.box(x - .5, h, -5.5, x + .5, h + .5, -4.5, '#ff3b22')
    bina(v, -27, -6, -16, -1, 9, '#77746b', yanan=((1, 0), (2, 0)), isik=i); v.box(-27.5, 9, -6.5, -15.5, 9.5, -.5, '#4c4a45')
    for a in range(5):   # testere dişi çatı
        x = -5 + a * 4.0
        v.box(x, 0, -6, x + 4, 7, 0, dk('#6d6a61'))
        for j in range(6): v.box(x + j * .66, 7 + j * R, -6, x + 4, 7.5 + j * R, 0, dk('#565a59'))
        v.box(x + 1, 3.5, -.5, x + 3, 5.5, 0, '#1d2326')
    for x in (19, 24):   # silolar
        for p in range(-5, 5):
            for q in range(-5, 5):
                if math.hypot(p + .5, q + .5) < 5: v.box(x + p * R + 1.5, 0, -3 + q * R, x + p * R + 2, 13, -2.5 + q * R, dk('#8b8d88'))
        v.box(x, 13, -4.5, x + 3, 14, -1.5, '#5e605d')
    v.line((-7, 8, -3), (19, 13.5, -3), '#4c4a45', 2)   # taşıma bandı
    v.box(4, 10, 0, 4.5, 16, .5, '#3a3a38'); v.box(4.5, 12.5, 0, 9, 15.5, .5, lambda i_, j, k: '#17161a' if hs(i_ // 2, j, 5) > .08 else None)   # kara bayrak
    v.box(-31, 0, 2, 31, 2.5, 2.5, lambda i_, j, k: hexc('#6b665b') * (.8 + .3 * round(hs(i_ // 4, j // 2, 0) * 2) / 2) if (i_ < -4 or i_ > 4) else None)
    i.box(9, 0, 2.5, 11.5, 2, 3, '#ff7a24'); i.box(9.5, 2, 2.5, 11, 3, 3, '#ffa03c'); i.box(10, .5, 3, 10.5, 3.5, 3.5, '#ffd27a')
    i.box(-13.5, 0, 2.5, -11.5, 1.5, 3, '#ff8a2e'); i.box(-13, 1.5, 2.5, -12, 2.5, 3, '#ffc562')
    return v, i


def hapishane():
    v, i = Voxel(R), Voxel(R)
    bina(v, -21, -10, -6, -5, 14, '#7f7d76', pen=(1, 2)); bina(v, 5, -10, 22, -5, 14, '#797770', pen=(1, 2)); bina(v, -5, -9, 4, -4, 18, '#8a877d')
    for x0, x1, h in ((-21.5, -5.5, 14), (4.5, 22.5, 14), (-5.5, 4.5, 18)): v.box(x0, h, -10.5, x1, h + .5, -3.5, '#54524c')
    v.box(-34, 0, 0, 34, 8, 1.5, lambda a, j, k: hexc('#8d897d') * (.74 + .12 * hs(a // 6, 0, 3) + .16 * round(hs(a // 3, j // 2, 1) * 2) / 2) * (1 if j > 2 else .85))
    v.box(-34, 8, 0, 34, 8.5, 1.5, '#5d5a52')
    v.box(-34, 9.5, .5, 34, 10, 1, lambda a, j, k: '#8f969b' if a % 2 else None); v.box(-34, 9, .5, 34, 9.5, 1, lambda a, j, k: '#6d7378' if a % 2 == 0 else None)
    for x in (-24, -9, 9, 24):   # kuleler
        v.box(x - 1.5, 0, .5, x + 1.5, 12, 3, dk('#7d796e')); v.box(x - 2.5, 12, 0, x + 2.5, 13, 3.5, '#54524c')
        v.box(x - 2, 13, .5, x + 2, 15.5, 3, '#22282b')
        for q in (-2, 1.5): v.box(x + q, 13, 3, x + q + .5, 15.5, 3.5, '#6f6b61')
        v.box(x - 3, 15.5, 0, x + 3, 16.5, 4, '#4a4943')
    v.box(-3, 0, 1.5, 3, 6.5, 2, '#3f4442'); v.box(-.25, 0, 2, .25, 6.5, 2.5, '#2a2e2d')
    for x in (-2.5, -1.5, 1, 2): v.box(x, 1, 2, x + .5, 6, 2.5, '#5b625f')
    i.box(-9.5, 13.5, 3, -8.5, 14.5, 3.5, '#fff0b8')
    return v, i


def direk():
    v = Voxel(.1)
    o = lambda i, j, k: hexc(['#5b4432', '#4f3a2a', '#665040'][int(hs(i, j // 6, k) * 3)]) * (.85 + .2 * hs(i, j, k))
    v.box(-.1, 0, -.1, .1, 7, .1, o); v.box(-1.1, 6.2, -.1, 1.1, 6.4, .1, o); v.box(-.8, 5.5, -.1, .8, 5.7, .1, o)
    for x in (-1, -.5, .4, .9): v.box(x, 6.4, 0, x + .1, 6.6, .1, '#c9c4b4')
    return v


def yol_tabela():
    """karayolu tabelası: paslı mavi sac, beyaz çerçeve; yazıyı oyun yazar"""
    v = Voxel(.1)
    for x in (-1.4, 1.2): v.box(x, 0, -.1, x + .2, 3.4, 0, '#7b7f7d')
    def f(i, j, k):
        x, y = i * .1, j * .1 - 1.9
        ke = i in (-21, 20) or j in (19, 33)
        p = hs(i // 2, j // 2, 5)
        if p < .07 + (.14 if j > 31 or i > 17 else 0): return hexc(['#733824', '#8a4a2c', '#a05634'][int(p * 997) % 3])
        return hexc('#d5d2c4' if ke else '#1f4b7c') * (.88 + .16 * hs(i, j, k))
    v.box(-2.1, 1.9, 0, 2.1, 3.4, .1, f)
    for x, y in ((-1.7, 3.0), (1.5, 2.1), (.9, 3.2)): v.box(x, y, 0, x + .1, y + .1, .1, '#14181a')
    return v


M = {}
for f in (korkuteli, panematikos, fabrika, hapishane):
    a, b = f(); M['ufuk_' + f.__name__] = a; M['ufuk_%s_isik' % f.__name__] = b
M['yolDirek'] = direk(); M['yolTabela'] = yol_tabela()
yaz_glb(M, sys.argv[1])
