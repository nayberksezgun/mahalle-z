#!/usr/bin/env python3
"""Korkuteli, Panematikos ve Fabrika'da görev yaptıkça kurulan parçalar -> varliklar/bolge_buyume.glb (kodlar/kamp_buyume.gd koyar)
Kök: ortası, önü +z. Kullanım: python3 bolge_model.py ham.glb ; nesne_hafiflet.py 30"""
import sys, math
from voxel_modeller import hs, hexc, yaz_glb
from kamp_model import Voxel, odun, bez, IP, T

CUVAL = lambda i, j, k: hexc('#a08a5c') * (.8 + .2 * round(hs(i // 7, j // 3, k // 5, 2) * 3) / 3) * (.84 if j % 3 == 0 else 1)
PAS = lambda i, j, k: hexc(['#7d4a30', '#6b4634', '#8a5a3c'][int(hs(i // 3, j // 3, k // 3) * 3)]) * (.86 + .16 * hs(i, j, k))
DEMIR = lambda i, j, k: hexc('#6d757b') * (.84 + .18 * round(hs(i // 3, j // 2, k // 3) * 3) / 3)
TAS = lambda i, j, k: hexc(['#84807a', '#77736d', '#918d86'][int(hs(i // 4 + (j // 3) % 2 * 2, j // 3, k // 4) * 3)]) * (.82 if j % 3 == 0 else 1)


def silindir(v, x, z, r, y0, y1, c, h=.05):
    n = int(r / h) + 1
    for a in range(-n, n + 1):
        for b in range(-n, n + 1):
            if (a * a + b * b) * h * h <= r * r: v.box(x + a * h, y0, z + b * h, x + a * h + h, y1, z + b * h + h, c)


def barikat():
    """onarılmış giriş barikatı: çapraz kalaslar, çuvallar, uyarı bezi"""
    v = Voxel(.05); X = 1.25
    for x in (-1.15, -.05, 1.05): v.box(x, 0, -.06, x + .12, 1.25, .06, odun(int(x * 9), 1)); v.line((x + .05, .9, 0), (x + .05, 0, -.42), T[2], 1)
    for i, y in enumerate((.35, .68, 1.0)): v.box(-X, y, .06, X, y + .2, .12, odun(i + 2, 0))
    v.line((-X, .3, .14), (X, 1.15, .14), T[3], 2)
    for r, (n, y) in enumerate(((5, 0), (4, .15), (2, .3))):
        for i in range(n): x = -1.15 + i * .47 + r * .23; v.box(x, y, .15, x + .44, y + .15, .42, CUVAL)
    v.box(.45, .75, .13, .8, 1.15, .16, bez('#b0413a', 3))
    return v


def eczane():
    """Gülay'ın kapı önü tezgâhı: tenteli masa, yeşil artı, şişeler, ecza sandığı"""
    v = Voxel(.05); X, D = .85, .38
    v.box(-X, .72, -D, X, .8, D, odun(1, 0)); v.box(-X + .05, .2, -D + .05, X - .05, .26, D - .05, odun(2, 0)); v.box(-X, .3, D - .05, X, .72, D, bez('#e2dcc6', 1))
    for x in (-X, X - .07):
        for z in (-D, D - .07): v.box(x, 0, z, x + .07, 1.75 if z < 0 else 1.6, z + .07, odun(int(x * 7), 1))
    n = int(X * 2 / .2) + 1
    for i in range(n):
        x = -X - .1 + i * .2
        for a in range(10): z = -D - .08 + a * .1; y = 1.78 - a * .025; v.box(x, y, z, x + .2, y + .05, z + .1, bez(['#3f8f5f', '#e6e0cc'][i % 2], i))
        v.box(x, 1.42, D + .1, x + .2, 1.56, D + .14, bez(['#3f8f5f', '#e6e0cc'][i % 2], i))
    v.box(-.12, .36, D, .12, .66, D + .03, '#2f8a55'); v.box(-.25, .46, D, .25, .57, D + .03, '#2f8a55')
    for i, c in enumerate(('#c9503f', '#5f8fa6', '#79a85a', '#d9b25a', '#8a6aa6', '#e2dcc6')): x = -.72 + i * .15; v.box(x, .8, -.2, x + .09, .95 + .05 * (i % 3), -.11, c); v.box(x + .02, .95 + .05 * (i % 3), -.18, x + .07, 1.0 + .05 * (i % 3), -.13, '#f0ead6')
    v.box(.3, .8, -.15, .72, 1.02, .15, '#e8e2cd'); v.box(.46, .88, .15, .56, .98, .17, '#b0413a'); v.box(-.6, .8, .05, -.25, .83, .28, '#d8d2be'); v.box(.05, .8, .02, .2, .9, .17, '#8f969b')
    v.box(-.6, .26, -.25, -.1, .5, .2, odun(5, 0)); v.box(.1, .26, -.2, .55, .46, .2, bez('#a49c82', 6))
    return v


def bank():
    """ninenin oturduğu bank, yanında örgü sepeti ve kandil direği"""
    v = Voxel(.05)
    for z in (-.18, -.02, .14): v.box(-.75, .42, z, .75, .48, z + .13, odun(int(z * 30) + 9, 0))
    for y in (.65, .85): v.box(-.75, y, -.26, .75, y + .13, -.2, odun(int(y * 10), 0))
    for x in (-.62, .54): v.box(x, 0, -.24, x + .08, .98, -.16, T[2]); v.box(x, 0, .16, x + .08, .42, .24, T[2])
    v.box(.86, 0, -.05, 1.16, .22, .25, bez('#b08a48', 1)); v.box(.9, .22, 0, 1.02, .33, .12, '#b0413a'); v.box(1.0, .22, .08, 1.12, .32, .2, '#5f8fa6'); v.box(-.7, .48, -.15, -.2, .53, .2, bez('#7a4a6a', 2))
    return v


def corba():
    """meydan aşı: üç ayaklı kazan, köz, kâse dolu tezgâh"""
    v = Voxel(.05)
    v.box(-.95, .66, -.3, .1, .74, .3, odun(3, 0))
    for x in (-.92, .0):
        for z in (-.27, .2): v.box(x, 0, z, x + .07, .66, z + .07, T[2])
    for i in range(5): x = -.85 + (i % 3) * .3; z = -.18 + (i // 3) * .28; v.box(x, .74, z, x + .18, .82, z + .18, '#c9b48a'); v.box(x + .03, .82, z + .03, x + .15, .84, z + .15, '#b8622f')
    v.box(-.2, .74, .08, .05, .86, .25, bez('#c08a4a', 2)); v.box(-.9, .2, -.2, -.4, .5, .2, CUVAL)
    x0, z0 = .62, 0
    for a in range(9): w = a / 9 * 2 * math.pi; v.box(x0 + .36 * math.cos(w) - .06, 0, z0 + .36 * math.sin(w) - .06, x0 + .36 * math.cos(w) + .07, .13, z0 + .36 * math.sin(w) + .07, TAS)
    silindir(v, x0, z0, .24, .0, .08, lambda i, j, k: ['#e8862f', '#f2b04a', '#5a2a1c'][int(hs(i, j, k) * 3)])
    silindir(v, x0, z0, .3, .34, .76, lambda i, j, k: hexc('#3a3d40') * (.85 + .2 * round(hs(i, j // 3, k)))); silindir(v, x0, z0, .24, .74, .8, '#b8622f')
    for a in range(3): w = a / 3 * 2 * math.pi + .5; v.line((x0 + .5 * math.cos(w), 0, z0 + .5 * math.sin(w)), (x0, 1.5, z0), '#4a4f55', 1)
    v.box(x0 - .02, .8, z0 - .02, x0 + .03, 1.5, z0 + .03, '#4a4f55'); v.line((x0 + .1, .78, z0 + .05), (x0 + .35, 1.15, z0 + .2), T[3], 1)
    return v


def lamba():
    """elektrik gelince yanan sokak lambası: ahşap direk, teneke başlık (ampul ayrı, ışıklı)"""
    d, l = Voxel(.05), Voxel(.05)
    d.box(-.15, 0, -.15, .15, .14, .15, TAS); d.box(-.06, .1, -.06, .06, 2.75, .06, odun(1, 1)); d.box(-.05, 2.55, 0, .05, 2.63, .62, odun(2, 2)); d.line((0, 2.2, .03), (0, 2.55, .38), T[2], 1)
    d.box(-.17, 2.42, .42, .17, 2.48, .76, DEMIR); d.box(-.1, 2.48, .49, .1, 2.55, .69, DEMIR); d.line((0, 2.7, 0), (-.0, 2.6, -.4), '#22262a')
    l.box(-.08, 2.28, .51, .08, 2.42, .67, '#ffd88a')
    return d, l


def kuyu():
    """onarılmış taş kuyu: çatılı, çıkrıklı, kova"""
    v = Voxel(.05); R = .62
    for a in range(-14, 15):
        for b in range(-14, 15):
            q = (a * a + b * b) * .0025
            if .4 ** 2 <= q <= R * R: v.box(a * .05, 0, b * .05, a * .05 + .05, .62, b * .05 + .05, TAS)
            if .4 ** 2 <= q <= (R + .04) ** 2: v.box(a * .05, .62, b * .05, a * .05 + .05, .7, b * .05 + .05, '#9a958d')
            if q < .4 ** 2: v.box(a * .05, .36, b * .05, a * .05 + .05, .4, b * .05 + .05, '#3f7f9c')
    for x in (-.62, .52): v.box(x, .1, -.05, x + .1, 1.75, .05, odun(int(x * 9), 1))
    v.box(-.66, 1.28, -.05, .68, 1.38, .05, odun(4, 0)); v.box(-.2, 1.24, -.08, .2, 1.42, .08, IP); v.box(0, .75, 0, .03, 1.26, .03, '#b09468'); v.box(-.11, .52, -.1, .14, .76, .13, odun(6, 1)); v.line((.68, 1.33, 0), (.68, 1.08, .16), '#4a4f55')
    for a in range(12):
        y = 1.72 + (11 - a) * .04
        for s in (-1, 1): z = s * a * .05 - (.05 if s < 0 else 0); v.box(-.82, y, z, .84, y + .06, z + .05, odun(a // 3 + 2, 0))
    v.box(.75, 0, .3, 1.0, .3, .55, '#8f969b'); v.box(.8, .24, .35, .95, .28, .5, '#7fb6c8')
    return v


def camasir():
    """çocukların yeni battaniyeleri ipte"""
    v = Voxel(.05)
    for x in (-1.3, 1.22): v.box(x, 0, -.04, x + .08, 1.65, .04, odun(int(x * 5), 1)); v.box(x - .14, 1.5, -.03, x + .22, 1.56, .03, odun(2, 0))
    for i in range(50): x = -1.25 + i * .05; v.box(x, 1.5 - .1 * (1 - (x / 1.25) ** 2), 0, x + .05, 1.54 - .1 * (1 - (x / 1.25) ** 2), .03, '#d8ccb0')
    for x, w, h, c, s in ((-1.1, .62, .85, '#a8483c', '#e2c48a'), (-.38, .7, .95, '#3f6f8f', '#d8d2be'), (.42, .62, .8, '#6f8f4a', '#e8d9a8')):
        v.box(x, 1.45 - h, -.02, x + w, 1.46, .05, lambda i, j, k, c=c, s=s: hexc(s if j % 7 == 3 or (i // 3 + j // 4) % 6 == 0 else c) * (.88 + .14 * round(hs(i // 3, j // 3, 1))))
        for q in (.06, w - .1): v.box(x + q, 1.4, -.04, x + q + .05, 1.52, .07, T[3])
    v.box(-.3, 0, .2, .2, .24, .5, bez('#b08a48', 1)); v.box(-.25, .2, .24, .15, .3, .46, bez('#e2dcc6', 3))
    return v


def oyun():
    """çocukların köşesi: tebeşirle seksek, top, tahta at"""
    v = Voxel(.05); C = lambda i, j, k: '#e6e0cc' if hs(i, k, 3) > .18 else None
    for q, xs in enumerate(((0,), (-.21, .21), (0,), (-.21, .21), (0,))):
        z = .7 - q * .42
        for x in xs:
            for a in ((x - .2, z - .4, x + .2, z - .36), (x - .2, z, x + .2, z + .04), (x - .21, z - .4, x - .17, z), (x + .17, z - .4, x + .21, z)): v.box(a[0], 0, a[1], a[2], .02, a[3], C)
    silindir(v, .75, -.5, .13, .0, .26, lambda i, j, k: '#c9503f' if (j // 2 + (i > 15)) % 2 else '#e2dcc6')
    x = -.95; v.box(x, .3, .1, x + .2, .5, .65, odun(1, 2)); v.box(x + .04, .45, -.02, x + .16, .8, .14, odun(2, 1)); v.box(x + .04, .66, -.18, x + .16, .8, .0, odun(3, 2)); v.box(x + .06, .8, .05, x + .14, .9, .12, bez('#5c3f27')); v.box(x + .07, .2, .65, x + .13, .5, .72, bez('#5c3f27'))
    for z in (.14, .54): v.box(x, .06, z, x + .05, .3, z + .06, T[2]); v.box(x + .15, .06, z, x + .2, .3, z + .06, T[2])
    for q in (x - .02, x + .17): v.box(q, 0, -.1, q + .05, .07, .85, '#a8483c')
    return v


def jenerator():
    """revirin jeneratörü: kırmızı gövde, egzoz, yakıt bidonları, kablo"""
    v = Voxel(.05); K = lambda i, j, k: hexc('#a8483c') * (.8 + .22 * round(hs(i // 3, j // 3, k // 3, 1) * 3) / 3)
    v.box(-.7, 0, -.4, .55, .1, .4, odun(2, 0)); v.box(-.62, .1, -.34, -.02, .72, .34, K); v.box(-.0, .16, -.28, .46, .62, .28, DEMIR)
    for i in range(5): v.box(.04 + i * .08, .62, -.24, .08 + i * .08, .68, .24, '#3a3d40')
    v.box(-.55, .72, -.2, -.15, .84, .2, '#d9b25a'); v.box(-.4, .84, -.05, -.3, .89, .05, '#22262a'); v.box(-.56, .35, .34, -.12, .62, .37, '#22262a')
    for i, c in enumerate(('#79a85a', '#d9b25a', '#c9503f')): v.box(-.52 + i * .13, .5, .37, -.45 + i * .13, .57, .39, c)
    v.box(.34, .62, -.05, .42, 1.15, .03, '#4a4f55'); v.box(.34, 1.1, -.05, .56, 1.18, .03, '#4a4f55'); v.box(-.66, .3, -.4, .5, .35, -.34, '#4a4f55')
    for x, z in ((.72, -.25), (.72, .08)): v.box(x, 0, z, x + .26, .42, z + .2, '#6a7548'); v.box(x + .05, .42, z + .06, x + .2, .48, z + .12, '#4f5836')
    v.line((-.6, .12, .38), (-1.0, .02, .6), '#22262a', 1)
    return v


def anten():
    """Deniz'in yeni anteni: kafes direk, çanak, gergi telleri (tepe ışığı ayrı)"""
    d, l = Voxel(.05), Voxel(.05); H = 4.2
    d.box(-.45, 0, -.45, .45, .12, .45, TAS)
    n = 21
    for i in range(n):
        y = .1 + i * .2; w = .3 - .22 * i / n
        for s in (-1, 1):
            for q in (-1, 1): d.box(s * w - .025, y, q * w - .025, s * w + .03, y + .22, q * w + .03, DEMIR)
        if i % 2 == 0:
            for q in (-1, 1): d.line((-w, y, q * w), (w, y + .4, q * w), '#5a6268'); d.line((q * w, y, w), (q * w, y + .4, -w), '#5a6268')
    d.box(-.03, H, -.03, .04, H + .7, .04, '#8f969b')
    for y in (H + .15, H + .4): d.box(-.5, y, -.02, .5, y + .04, .03, '#8f969b')
    for a in range(-7, 8):
        for b in range(-7, 8):
            if a * a + b * b <= 50: q = (a * a + b * b) * .0035; d.box(a * .05, 2.9 + b * .05, .28 + q, a * .05 + .05, 2.95 + b * .05, .34 + q, '#c4c8cc' if a * a + b * b < 40 else '#9aa0a5')
    d.line((0, 2.92, .3), (0, 2.92, .75), '#4a4f55', 1)
    for s in ((-1, -1), (1, -1), (-1, 1), (1, 1)): d.line((s[0] * .12, 3.2, s[1] * .12), (s[0] * .95, 0, s[1] * .95), '#9aa0a5')
    d.box(.3, .12, -.3, .62, .6, .1, '#5f6a50'); d.box(.62, .25, -.2, .64, .48, 0, '#c4c8cc')
    l.box(-.07, H + .7, -.07, .08, H + .84, .08, '#ff5a46')
    return d, l


def varil():
    """palet üstünde dört dolu varil ve hortum"""
    v = Voxel(.05); v.box(-.85, 0, -.5, .85, .12, .5, odun(1, 0))
    for i, (x, z, c) in enumerate(((-.5, -.2, '#8a3f34'), (.05, -.2, '#3f5f7a'), (.58, -.18, '#8a3f34'), (-.2, .26, '#6a7548'))): silindir(v, x, z, .23, .12, .92, lambda i, j, k, c=c: hexc(c) * (.68 if j in (7, 12) else .86 + .16 * round(hs(i // 2, j // 2, k // 2)))); silindir(v, x, z, .19, .9, .94, PAS)
    for x in (.3, .55): v.box(x, .12, .2, x + .2, .5, .44, '#a8483c'); v.box(x + .04, .5, .28, x + .16, .56, .34, '#7a3028')
    v.line((-.5, .95, -.2), (-.7, .3, .45), '#22262a', 1)
    return v


def sandik():
    """geri alınan depo malları: sandık yığını, yarı örtülü branda, kara bayrak"""
    v = Voxel(.05)
    for i, (x, y, z, w, h, d) in enumerate(((-.85, 0, -.45, .7, .5, .7), (-.1, 0, -.45, .8, .55, .75), (-.6, .5, -.4, .75, .45, .6), (.25, .55, -.35, .5, .4, .5), (-.8, 0, .28, .5, .32, .3))):
        v.box(x, y, z, x + w, y + h, z + d, odun(i * 3, 0)); v.box(x, y + h / 2 - .03, z + d, x + w, y + h / 2 + .04, z + d + .03, '#4a4f55'); v.box(x + w / 2 - .05, y + h / 2 - .08, z + d + .02, x + w / 2 + .05, y + h / 2 + .08, z + d + .05, '#8f969b')
    B = bez('#5f6a50', 2); v.box(-.1, .95, -.47, .78, 1.0, .2, B); v.box(.72, .3, -.47, .8, .97, .25, B); v.box(-.1, .5, -.5, .8, .97, -.45, B)
    v.box(-.9, 0, -.55, -.84, 1.95, -.49, odun(4, 1)); v.box(-.84, 1.4, -.54, -.2, 1.9, -.5, lambda i, j, k: hexc('#1f1d1c') * (.9 + .3 * round(hs(i // 3, j // 3, 1))))
    return v


def siper():
    """avlu siperi: yarım ay çuvallar, projektör (camı ayrı, ışıklı)"""
    d, l = Voxel(.05), Voxel(.05)
    for r in range(4):
        for i in range(6 - (r > 2)):
            x = -1.35 + i * .46 + (r % 2) * .2; z = .22 * abs(x) ** 1.4 * -1
            d.box(x, r * .17, z - .2, x + .44, r * .17 + .17, z + .14, CUVAL)
    d.box(-.3, .68, -.22, .4, .74, .16, odun(2, 0)); d.box(.0, .74, -.06, .1, .95, .04, '#4a4f55'); d.box(-.16, .95, -.18, .26, 1.3, .1, DEMIR); d.box(-.2, .92, .1, .3, 1.33, .14, '#3a3d40')
    for x in (.62, .9): d.box(x, .68, -.15, x + .16, .84, .05, '#6a7548')
    l.box(-.12, .99, .14, .22, 1.26, .17, '#fff0c0')
    return d, l


def araba():
    """yola hazır el arabası: çuvallar, su bidonları, battaniye, halat"""
    v = Voxel(.05)
    v.box(-.8, .38, -.38, .6, .46, .38, odun(1, 0))
    for z in (-.4, .34): v.box(-.8, .46, z, .6, .7, z + .06, odun(int(z * 9), 0)); v.box(.6, .42, z, 1.15, .48, z + .06, odun(3, 0))
    v.box(-.82, .46, -.38, -.76, .7, .38, odun(5, 2)); v.box(1.08, .42, -.4, 1.15, .48, .4, odun(6, 2))
    for z in (-.5, .44):
        for a in range(-7, 8):
            for b in range(-7, 8):
                q = a * a + b * b
                if 34 <= q <= 52 or (a == 0 and q < 40) or (b == 0 and q < 40) or q < 4: v.box(-.25 + a * .05, .36 + b * .05, z, -.2 + a * .05, .41 + b * .05, z + .06, T[2] if q >= 34 else T[3])
    v.box(-.7, .46, -.3, -.2, .82, .05, CUVAL); v.box(-.65, .46, .06, -.25, .76, .32, CUVAL); v.box(-.6, .8, -.25, -.25, 1.02, .2, bez('#c08a4a', 3))
    for x in (-.1, .14): v.box(x, .46, -.28, x + .2, .9, -.02, '#5f8fa6'); v.box(x + .06, .9, -.2, x + .14, .96, -.12, '#e2dcc6')
    v.box(-.1, .46, .04, .5, .66, .32, bez('#a8483c', 4)); v.box(.38, .46, -.28, .56, .72, 0, IP); v.box(.7, 0, .28, .76, .42, .34, T[2]); v.box(.7, 0, -.34, .76, .42, -.28, T[2])
    return v


if __name__ == '__main__':
    la, an, si = lamba(), anten(), siper()
    yaz_glb({'kkBarikat': barikat(), 'kkEczane': eczane(), 'kkBank': bank(), 'kkCorba': corba(), 'kkLamba': la[0], 'kkLambaL': la[1], 'pnKuyu': kuyu(), 'pnCamasir': camasir(), 'pnOyun': oyun(), 'pnJen': jenerator(), 'fbAnten': an[0], 'fbAntenL': an[1], 'fbVaril': varil(), 'fbSandik': sandik(), 'fbSiper': si[0], 'fbSiperL': si[1], 'fbAraba': araba()}, sys.argv[1])
