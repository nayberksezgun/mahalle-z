#!/usr/bin/env python3
"""Hayatta Kalanlar Kampı büyüdükçe kurulan yapılar -> varliklar/kamp_buyume.glb (kodlar/kamp_buyume.gd koyar)
Kök: yapının ortası, önü +z. Kullanım: python3 kamp_model.py <ham.glb> ; sonra nesne_hafiflet.py 16"""
import sys, math
from voxel_modeller import Voxel as _V, hs, hexc, yaz_glb


class Voxel(_V):
    def box(self, *a, **k):
        k['jit'] = 0; super().box(*a, **k)


T = ['#6a4a2e', '#7a5636', '#5c3f27', '#84603c']
def odun(s=0, eks=0): return lambda i, j, k: hexc(T[int(hs((i, j, k)[(eks + 1) % 3] // 3 + s, (i, j, k)[(eks + 2) % 3] // 3, 1) * 4)]) * (.88 + .14 * round(hs((i, j, k)[eks % 3] // 8, 1, s)))
def bez(c, s=0): return lambda i, j, k: hexc(c) * (.86 + .16 * round(hs(i // 5, j // 3, k // 5, s) * 3) / 3) * (.9 if (i + k) % 11 == 0 else 1)
IP = lambda i, j, k: hexc('#b09468' if (i + j + k) % 2 else '#8a7048')


def revir():
    """bezden revir çadırı: önü açık, yeşil artı, içeride sedye ve ilaç sandığı"""
    v = Voxel(.05); X, D, H, T0 = 1.35, 1.1, 1.95, 1.15
    B = bez('#cfc8ae', 1); I = bez('#a49c82', 2)
    n = int(X / .05)
    for a in range(n + 1):      # beşik örtü: sırt z boyunca
        y = T0 + (H - T0) * a / n; x = X - a * .05
        for s in (-1, 1):
            x0 = s * x - (.05 if s > 0 else 0)
            v.box(x0, y - .05, -D, x0 + .05, y + .05, D, B)
    v.box(-X, 0.1, -D, -X + .05, T0, D, B); v.box(X - .05, .1, -D, X, T0, D, B); v.box(-X, .1, -D, X, T0, -D + .05, I)
    for a in range(n): y = T0 + (H - T0) * a / n; v.box(-X + a * .05, T0, -D, X - a * .05, y + .05, -D + .05, I) if a % 2 == 0 else None
    for x in (-X, X - .1): v.box(x, 0, D - .05, x + .1, T0, D + .05, odun(3, 1)); v.box(x, 0, -D - .05, x + .1, T0, -D + .05, odun(4, 1))
    v.box(-.05, 0, -D - .05, .05, H, -D + .05, odun(5, 1)); v.box(-.05, H - .05, -D - .1, .05, H + .05, D + .15, odun(6, 2))
    for s in (-1, 1): v.line((s * X, T0, D), (s * (X + .5), 0, D + .25), '#b09468'); v.line((s * X, T0, -D), (s * (X + .5), 0, -D - .2), '#b09468'); v.box(s * (X + .5) - .05, 0, D + .2, s * (X + .5) + .05, .15, D + .3, T[2])
    for q in ((-.3, .1), (.2, .1)):      # toplanmış ön perdeler
        pass
    v.box(-X + .05, .1, D - .05, -X + .35, T0 + .1, D, bez('#b9b196', 4)); v.box(X - .35, .1, D - .05, X - .05, T0 + .1, D, bez('#b9b196', 5)); v.box(-X + .05, .7, D - .1, -X + .35, .8, D + .05, IP); v.box(X - .35, .7, D - .1, X - .05, .8, D + .05, IP)
    # sırttan sarkan tabela: yeşil artı
    v.box(-.35, 1.3, D + .05, .35, 1.9, D + .1, '#e8e2cd'); v.box(-.25, 1.55, D + .1, .25, 1.7, D + .15, '#2f8a55'); v.box(-.1, 1.4, D + .1, .1, 1.85, D + .15, '#2f8a55')
    # sedye + battaniye, sandık, şişeler, yer bezi
    v.box(-1.2, .0, -.95, 1.2, .05, .95, bez('#7d765f', 6)); v.box(-1.05, .3, -.9, -.45, .4, .7, '#8f8a74'); v.box(-1.05, .4, -.9, -.45, .5, -.6, '#e2dcc6'); v.box(-1.05, .4, -.3, -.45, .47, .7, '#8a4a3e')
    for x in (-1.05, -.5):
        for z in (-.85, .6): v.box(x, .05, z, x + .05, .3, z + .05, T[2])
    v.box(.45, .05, -.9, 1.1, .5, -.4, odun(9, 0)); v.box(.45, .4, -.4, 1.1, .45, -.35, '#3a3a38'); v.box(.7, .2, -.4, .85, .35, -.35, '#e8e2cd'); v.box(.75, .2, -.35, .8, .35, -.3, '#2f8a55')
    for i, c in enumerate(('#c9503f', '#e2dcc6', '#5f8fa6', '#79a85a')): v.box(.5 + i * .14, .5, -.7, .59 + i * .14, .65 + (i % 2) * .05, -.6, c)
    v.box(.55, .05, .1, .95, .35, .5, '#8f969b'); v.box(.6, .3, .15, .9, .35, .45, '#7fb6c8')      # su kovası
    return v


def aski():
    """balık kurutma askısı + altında tütsü ateşi"""
    v = Voxel(.05)
    for x in (-1.0, .95):
        v.line((x, 0, -.35), (x + .02, 1.55, .02), T[1], 1); v.line((x, 0, .35), (x + .02, 1.55, -.02), T[2], 1); v.box(x - .03, 1.3, -.08, x + .08, 1.4, .1, IP)
    v.box(-1.15, 1.5, 0, 1.15, 1.56, .05, odun(2, 0)); v.box(-1.05, 1.1, 0, 1.05, 1.15, .05, odun(5, 0))
    R = ['#7f9aa6', '#93a9b0', '#a88f6a', '#8d7452', '#9c8a63']
    for y0, xs in ((1.5, (-.85, -.6, -.35, -.1, .15, .4, .65)), (1.1, (-.75, -.45, .05, .35, .7))):
        for i, x in enumerate(xs):
            c = R[int(hs(int(x * 40), int(y0 * 10), 3) * 5)]; b = .28 if i % 3 else .34
            v.box(x + .03, y0 - .06, 0, x + .05, y0, .05, '#b09468'); v.box(x, y0 - .06 - b, 0, x + .1, y0 - .06, .05, c); v.box(x - .02, y0 - .1 - b, 0, x + .12, y0 - .05 - b, .05, c); v.box(x + .03, y0 - .12, .05, x + .08, y0 - .08, .07, '#1d1a18')
    for a in range(8): w = a / 8 * 2 * math.pi; v.box(.35 * math.cos(w) - .06, 0, .28 * math.sin(w) - .06, .35 * math.cos(w) + .07, .12, .28 * math.sin(w) + .07, ['#77736a', '#8a867c'][a % 2])
    v.box(-.2, 0, -.06, .2, .08, .05, '#2e2018'); v.box(-.05, .05, -.15, .05, .12, .15, '#4a3322'); v.box(-.1, .08, -.05, .1, .13, .05, '#d9622a')
    v.box(1.25, 0, -.2, 1.65, .4, .2, odun(8, 1)); v.box(1.2, .1, -.22, 1.7, .15, .22, '#4a4d4c'); v.box(1.3, .35, -.15, 1.6, .42, .15, '#8fa6b0')      # balık fıçısı
    return v


def siper():
    """demirle güçlendirilmiş kapı siperi: kalas duvar, sac plakalar, dikenli tel, mazgal"""
    v = Voxel(.05)
    for i, x in enumerate([-1.3 + a * .26 for a in range(10)]): v.box(x, 0, -.08, x + .24, 1.25 + .12 * hs(i, 2, 3), .08, odun(i * 3, 1))
    for y in (.3, .95): v.box(-1.35, y, .08, 1.35, y + .12, .15, odun(int(y * 10), 0))
    pas = lambda s: (lambda i, j, k: hexc(['#7d858a', '#6d757a', '#8a5a3c'][0 if hs(i // 3, j // 3, s) < .55 else 1 if hs(i // 3, j // 3, s) < .88 else 2]) * (.88 + .14 * hs(i, j // 6, s)))
    for x, y, w, h, s in ((-1.2, .15, .75, .7, 1), (-.3, .45, .6, .75, 2), (.5, .1, .7, .8, 3)):
        v.box(x, y, .15, x + w, y + h, .2, pas(s))
        for a in (x + .05, x + w - .1):
            for b in (y + .05, y + h - .1): v.box(a, b, .2, a + .05, b + .05, .22, '#c9ccca')
    for a in range(54):      # tepede dikenli tel sarmalı
        w = a * .62; x = -1.3 + a * .05; v.box(x, 1.45 + .1 * math.sin(w), .1 * math.cos(w), x + .05, 1.5 + .1 * math.sin(w), .1 * math.cos(w) + .05, '#9aa2a6' if a % 4 else '#c9d0d3')
    for x in (-1.0, .9): v.line((x, .95, -.08), (x, 0, -.6), T[2], 2)
    for x in (-1.05, .0, 1.0): v.line((x, .35, .2), (x + .05, .55, .75), '#7a5636', 1); v.box(x + .03, .52, .72, x + .1, .6, .82, '#c9ccca')      # öne uzanan kazıklar
    return v


def bostan():
    """çitli sebze bahçesi: üç sıra, korkuluk"""
    v = Voxel(.05); X, D = 1.5, 1.05
    v.box(-X, 0, -D, X, .06, D, lambda i, j, k: hexc('#4a3220') * (.8 + .25 * round(hs(i // 3, 0, k // 3) * 3) / 3))
    for r, z in enumerate((-.7, -.05, .6)):
        v.box(-X + .15, .06, z - .15, X - .15, .14, z + .15, lambda i, j, k: hexc('#5c3f28') * (.82 + .25 * round(hs(i // 2, j, k // 2, 5) * 3) / 3))
        for i in range(8):
            x = -X + .3 + i * .34; s = hs(i, r, 9)
            if r == 0:      # domates sırıkları
                v.box(x, .14, z, x + .05, .75, z + .05, T[1]); v.box(x - .08, .25, z - .06, x + .12, .65, z + .1, lambda a, b, c: ['#4f8a3a', '#3f7430', '#5f9a48'][int(hs(a, b, c) * 3)] if hs(a, b, c, 2) > .3 else None)
                for q in range(3): v.box(x - .08 + .08 * q, .3 + .12 * q, z + .08, x - .02 + .08 * q, .36 + .12 * q, z + .14, '#d0452f')
            elif r == 1:      # lahana
                v.box(x - .1, .14, z - .1, x + .12, .24, z + .12, lambda a, b, c: ['#6fa85a', '#86bd70', '#5a9048'][int(hs(a, b, c, 4) * 3)]); v.box(x - .05, .24, z - .05, x + .07, .3, z + .07, '#a5d08a')
            else:      # havuç yaprakları
                v.box(x, .14, z, x + .06, .18, z + .06, '#d9782a')
                for q in ((-.05, 0), (.05, .05), (0, -.05), (.06, -.03)): v.box(x + q[0], .18, z + q[1], x + q[0] + .05, .3 + .08 * s, z + q[1] + .05, '#5f9a48')
    for z in (-D - .05, D):
        for i in range(7): x = -X - .05 + i * .5; v.box(x, 0, z, x + .08, .5, z + .08, odun(i, 1)) if not (z > 0 and i == 3) else None
        for a, b in (((-X, X),) if z < 0 else ((-X, -.1), (.55, X))): v.box(a, .3, z + .02, b, .36, z + .06, odun(3, 0))
    for x in (-X - .05, X):
        for i in range(1, 4): v.box(x, 0, -D + i * .53, x + .08, .5, -D + i * .53 + .08, odun(i + 9, 1))
        v.box(x + .02, .3, -D, x + .06, .36, D, odun(5, 2))
    v.box(1.05, .1, .1, 1.12, 1.35, .17, T[2]); v.box(.65, .95, .1, 1.5, 1.02, .17, T[1])      # korkuluk
    v.box(.88, .6, .05, 1.3, 1.05, .22, bez('#8a4a3e', 7)); v.box(.65, .85, .07, .9, 1.05, .2, bez('#8a4a3e', 8)); v.box(1.28, .85, .07, 1.5, 1.05, .2, bez('#8a4a3e', 8)); v.box(.97, 1.08, .03, 1.2, 1.3, .24, '#c9b07a'); v.box(.85, 1.3, -.05, 1.32, 1.35, .32, '#a5823f'); v.box(.95, 1.35, .05, 1.22, 1.48, .22, '#b8934a')
    v.box(1.02, 1.18, .24, 1.06, 1.22, .26, '#1d1a18'); v.box(1.12, 1.18, .24, 1.16, 1.22, .26, '#1d1a18')
    return v


def kule():
    """nöbet kulesi: dört direk, çapraz destek, siperlikli kat, saz çatı, merdiven, çan"""
    v = Voxel(.05); K = 2.5
    for x in (-.9, .8):
        for z in (-.8, .7): v.box(x, 0, z, x + .12, K + 1.6, z + .12, odun(int(x * 9 + z * 5), 1)); v.box(x - .06, 0, z - .06, x + .18, .15, z + .18, '#77736a')
    for z in (-.74, .76): v.line((-.85, .2, z), (.85, 1.3, z), T[1], 2); v.line((.85, .2, z), (-.85, 1.3, z), T[2], 2); v.line((-.85, 1.35, z), (.85, 2.4, z), T[1], 1); v.line((.85, 1.35, z), (-.85, 2.4, z), T[2], 1)
    for x in (-.84, .86): v.line((x, .2, -.74), (x, 1.3, .76), T[1], 1); v.line((x, .2, .76), (x, 1.3, -.74), T[2], 1)
    v.box(-1.05, K, -.95, 1.05, K + .08, .95, odun(4, 0))
    for q in ((-1.05, -.95, 1.05, -.88), (-1.05, -.95, -.98, .95), (.98, -.95, 1.05, .95), (-1.05, .88, .25, .95)): v.box(q[0], K + .08, q[1], q[2], K + .55, q[3], odun(int(q[0] * 7), 1)); v.box(q[0], K + .55, q[1], q[2], K + .62, q[3], T[3])
    for a in range(12):
        r = 1.2 - a * .095; v.box(-r, K + 1.55 + a * .06, -r, r, K + 1.62 + a * .06, r, lambda i, j, k: hexc(['#b3924e', '#a3833f', '#c2a25c'][int(hs(i // 2, j, k // 2, 6) * 3)]))
    for x in (.35, .75): v.box(x, 0, 1.0, x + .06, K + .3, 1.06, T[1])
    for j in range(10): v.box(.35, .15 + j * .26, 1.0, .81, .21 + j * .26, 1.05, T[3])
    v.box(-.6, K + 1.2, .75, -.4, K + 1.35, .95, '#c9a23a'); v.box(-.65, K + 1.15, .7, -.35, K + 1.2, 1.0, '#b08a2c'); v.box(-.52, K + 1.35, .82, -.47, K + 1.6, .87, '#b09468')
    v.box(-.85, K + .08, -.6, -.45, K + .4, -.2, odun(11, 0))
    return v


def kundura():
    """kunduracı köşesi: tezgâh, çizmeler, deri, iki tabure"""
    v = Voxel(.05)
    v.box(-.75, .5, -.3, .75, .58, .3, odun(1, 0))
    for x in (-.7, .6):
        for z in (-.25, .15): v.box(x, 0, z, x + .1, .5, z + .1, T[2])
    v.box(-.7, .15, -.2, .7, .2, .2, odun(6, 0))
    def cizme(x, y, z, c, u=.26):
        v.box(x, y, z, x + .11, y + .08, z + .22, c); v.box(x, y + .08, z, x + .11, y + u, z + .11, c); v.box(x, y, z, x + .11, y + .03, z + .23, '#1f1713')
    cizme(-.6, .58, -.1, '#6a3f26'); cizme(-.45, .58, -.1, '#6a3f26'); cizme(.35, .2, -.1, '#3f3a34', .22); cizme(.5, .2, -.1, '#3f3a34', .22)
    v.box(-.15, .58, -.2, .25, .62, .15, '#a5744a'); v.box(-.05, .62, -.1, .1, .64, .05, '#8a5c38'); v.box(.35, .58, 0, .6, .62, .04, '#8f969b'); v.box(.55, .58, -.02, .7, .66, .06, T[0]); v.box(.4, .58, -.22, .5, .7, -.12, '#c9a94a')
    v.box(-.7, .0, -.75, -.62, 1.5, -.67, T[1]); v.box(.62, 0, -.75, .7, 1.5, -.67, T[1]); v.box(-.75, 1.4, -.74, .75, 1.46, -.68, odun(9, 0))      # deri askısı
    for x, c, b in ((-.5, '#a5744a', .55), (-.05, '#8a5c38', .7), (.35, '#b98a5c', .5)): v.box(x, 1.4 - b, -.72, x + .32, 1.4, -.68, lambda i, j, k, c=c: hexc(c) * (.86 + .2 * round(hs(i // 3, j // 3, 4) * 2) / 2))
    for x in (-.45, .4): v.box(x - .16, .28, .55, x + .16, .35, .87, odun(int(x * 20), 0)); v.box(x - .12, 0, .6, x - .06, .28, .66, T[2]); v.box(x + .06, 0, .6, x + .12, .28, .66, T[2]); v.box(x - .03, 0, .78, x + .03, .28, .84, T[2])
    return v


def salincak():
    """Elif'in salıncağı: kütük ayaklar, ip, tahta"""
    v = Voxel(.05), Voxel(.05); a, s = v
    for x in (-1.0, .95): a.line((x, 0, -.5), (x, 1.85, 0), T[1], 2); a.line((x, 0, .5), (x, 1.85, 0), T[2], 2)
    a.box(-1.2, 1.8, -.05, 1.25, 1.92, .07, odun(3, 0))
    for x in (-1.02, .93): a.box(x, 1.72, -.1, x + .14, 1.84, .12, IP)
    for x in (-.3, .3): s.box(x - .02, -1.35, -.02, x + .03, 0, .03, '#b09468')     # kök: asıldığı kiriş
    s.box(-.4, -1.42, -.14, .4, -1.35, .14, odun(8, 0))
    return v


def isik_dizisi():
    """ateşin iki yanındaki direkler arasında lamba dizisi (yalnız ampuller ışıklı model)"""
    d, l = Voxel(.05), Voxel(.05); G = 3.2
    for x in (-G, G): d.box(x - .06, 0, -.06, x + .06, 2.6, .06, odun(int(x), 1)); d.box(x - .12, 0, -.12, x + .12, .15, .12, '#77736a')
    f = lambda x: 2.5 - .55 * (1 - (x / G) ** 2)
    x = -G
    while x < G: d.box(x, f(x), 0, x + .05, f(x) + .05, .05, '#2a241e'); x += .05
    for i in range(1, 10):
        x = -G + i * G / 5; y = f(x); d.box(x - .03, y - .08, 0, x + .05, y, .05, '#2a241e'); l.box(x - .05, y - .2, -.03, x + .06, y - .08, .08, ['#ffd27a', '#ffb060', '#ffe6a8'][i % 3])
    return d, l


if __name__ == '__main__':
    s = salincak(); i = isik_dizisi()
    yaz_glb({'kbRevir': revir(), 'kbAski': aski(), 'kbSiper': siper(), 'kbBostan': bostan(), 'kbKule': kule(), 'kbKundura': kundura(), 'kbSalincak': s[0], 'kbSalincakT': s[1], 'kbIsik': i[0], 'kbIsikL': i[1]}, sys.argv[1])
