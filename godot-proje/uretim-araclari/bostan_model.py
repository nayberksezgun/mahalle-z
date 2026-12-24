#!/usr/bin/env python3
"""Büyütülmüş bostanlar (2. ve 3. seviye) -> varliklar/bostan.glb. Birinci seviyeyle aynı dil: ahşap çerçeveli yükseltilmiş yatak.
Fideleri oyun koyar (insa.gd kare: toprak yüksekliği 0.2). Kullanım: python3 bostan_model.py ham.glb ; nesne_hafiflet.py 16"""
import sys
from voxel_modeller import hs, hexc, yaz_glb
from kamp_model import Voxel, odun, bez, IP, T

TOP = lambda i, j, k: hexc('#4a3220') * (.8 + .28 * round(hs(i // 2, 0, k // 2) * 3) / 3)
SIRT = lambda i, j, k: hexc('#5e4129') * (.84 + .24 * round(hs(i // 2, j, k // 2, 5) * 3) / 3)


def yatak(v, W, D, h=.27):
    v.box(-W, 0, -D, W, .17, D, TOP)
    for z in (-D, D - .06): v.box(-W, 0, z, W, h, z + .06, odun(int(z * 9), 0))
    for x in (-W, W - .06): v.box(x, 0, -D, x + .06, h, D, odun(int(x * 7) + 3, 2))
    for x in (-W - .02, W - .08):
        for z in (-D - .02, D - .08): v.box(x, 0, z, x + .1, h + .06, z + .1, T[2])


def korkuluk(v, x, z):
    v.box(x, 0, z, x + .05, 1.15, z + .05, odun(1, 1)); v.box(x - .3, .78, z, x + .35, .83, z + .05, odun(2, 0))
    v.box(x - .12, .45, z - .06, x + .17, .85, z + .11, bez('#7a4238', 3)); v.box(x - .28, .7, z - .03, x - .1, .84, z + .08, bez('#7a4238', 4)); v.box(x + .15, .7, z - .03, x + .33, .84, z + .08, bez('#7a4238', 5))
    v.box(x - .08, .9, z - .07, x + .13, 1.1, z + .12, bez('#c8ab72', 6)); v.box(x - .17, 1.08, z - .16, x + .22, 1.13, z + .21, bez('#b08a48', 7)); v.box(x - .08, 1.13, z - .07, x + .13, 1.24, z + .12, bez('#a57f40', 8))
    v.box(x - .04, 1.0, z + .12, x, 1.04, z + .14, '#1d1a18'); v.box(x + .05, 1.0, z + .12, x + .09, 1.04, z + .14, '#1d1a18')


def iki():
    """4 fide: iki sırt, köşelerde kazık ve ip, bir korkuluk"""
    v = Voxel(.05); W, D = .9, .7; yatak(v, W, D)
    for z in (-.25, .25): v.box(-W + .1, .17, z - .14, W - .1, .22, z + .14, SIRT)
    for x in (-W - .02, W - .06):
        for z in (-D - .02, D - .06): v.box(x, 0, z, x + .08, .62, z + .08, odun(int(x * 5 + z * 3), 1))
    for y in (.4, .55):
        v.box(-W, y, -D, W, y + .03, -D + .03, IP)
        for x in (-W, W - .03): v.box(x, y, -D, x + .03, y + .03, D, IP)
    korkuluk(v, .0, -D + .0)
    return v


def uc():
    """10 fide: beş bölmeli yatak, arkada sırık çatkı, yanda mavi varil ve damla hortumu"""
    v = Voxel(.05); W, D = .95, .75; yatak(v, W, D, .32)
    for i in range(5): v.box((i - 2) * .34 - .13, .17, -D + .1, (i - 2) * .34 + .13, .22, D - .1, SIRT)
    for i in range(6): x = -.85 + i * .34; v.box(x - .02, .1, -D, x + .02, .27, D, odun(i, 2))
    for x in (-.9, -.3, .3, .86): v.box(x, 0, -D - .04, x + .05, 1.05, -D + .01, odun(int(x * 9), 1))
    for y in (.5, .75, 1.0): v.box(-W, y, -D - .02, W, y + .04, -D + .02, odun(int(y * 10), 0))
    for i in range(11):     # çatkıya sarılan yeşillik
        x = -.85 + i * .17
        for q in range(4):
            y = .35 + q * .17 + .06 * hs(i, q, 2)
            if hs(i, q, 1) > .32: v.box(x, y, -D - .06, x + .12, y + .11, -D + .06, ['#4f8a3a', '#3f7430', '#5f9a48'][int(hs(i, q, 3) * 3)])
            if hs(i, q, 7) > .72: v.box(x + .03, y - .02, -D + .06, x + .09, y + .05, -D + .1, '#d0452f')
    X, Z = 1.18, .1      # varil
    for a in range(-5, 6):
        for b in range(-5, 6):
            if a * a + b * b <= 27: v.box(X + a * .05, .25, Z + b * .05, X + a * .05 + .05, .95, Z + b * .05 + .05, lambda i, j, k: hexc('#3b6f9c') * (.72 if j in (8, 13, 17) else .92 + .1 * round(hs(i, j // 3, k))))
            if a * a + b * b <= 17: v.box(X + a * .05, .93, Z + b * .05, X + a * .05 + .05, .97, Z + b * .05 + .05, '#7fb6d8')
    for q in ((-.2, -.2), (.15, -.2), (-.2, .15), (.15, .15)): v.box(X + q[0], 0, Z + q[1], X + q[0] + .08, .25, Z + q[1] + .08, T[2])
    v.box(X - .32, .16, Z - .22, X + .3, .25, Z + .28, odun(4, 0))
    v.box(.0, .27, -.02, X - .25, .31, .02, '#22262a'); v.box(-W + .1, .24, -.02, .02, .28, .02, '#22262a')
    for i in range(5): v.box((i - 2) * .34 - .02, .22, -.3, (i - 2) * .34 + .02, .25, .3, '#22262a')
    return v


if __name__ == '__main__': yaz_glb({'garden2': iki(), 'garden3': uc()}, sys.argv[1])
