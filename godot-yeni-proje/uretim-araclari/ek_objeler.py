#!/usr/bin/env python3
"""Yeni kayalar, yerdeki taş ve sokak lambaları -> varliklar/ek_objeler.glb (yeni_objeler.glb'deki aynı adların yerine geçer)
Kullanım: python3 ek_objeler.py <ham.glb>   ardından nesne_hafiflet.py ile yüzler birleştirilir."""
import sys, math
import numpy as np
from voxel_modeller import Voxel, hs, hexc, yaz_glb
from modeller_tanim import kaya, tas

PAS_H = ('#733824', '#a05634', '#8a4a2c')
PAS = [hexc(q) for q in PAS_H]


def boyali(taban, pas_alt, seed):
    """Boyalı demir: dipte ve ek yerlerinde pas."""
    t = hexc(taban)
    def f(i, j, k):
        y = j * .05
        p = hs(i // 2, j // 3, seed + k // 2)
        if p < pas_alt * max(0.0, 1.1 - y * .9) + .035:
            return PAS[int(p * 997) % 3] * (0.85 + .2 * hs(i, j, k))
        return t * (0.92 + .10 * hs(i, j // 4, k + seed))
    return f


def panel(v, x0, y, z0, x1, z1):
    """Güneş paneli: hafif eğik, mavi hücreler, açık çerçeve."""
    r = v.r
    n = int(round((z1 - z0) / r))
    for a in range(n):
        yy = y + a * .4 * r
        for i in range(int(round((x1 - x0) / r))):
            ke = a in (0, n - 1) or i in (0, int(round((x1 - x0) / r)) - 1)
            c = hexc('#8f969b') if ke else hexc('#2b4a72') * (1.18 if (i + a) % 3 == 0 else .92)
            v.put(x0 + i * r, yy, z0 + a * r, c, .03)


def sokak(hal):
    """Demir sokak lambası; kol +z yönüne uzanır. hal 0 sağlam, 1 kırık (kolu sarkık)."""
    v = Voxel(0.05)
    dem = boyali('#4d5a57', .55, 5 + hal)
    v.box(-.20, 0, -.20, .20, .10, .20, lambda i, j, k: hexc('#8b8579') * (.86 + .16 * hs(i, j, k)))
    v.box(-.15, .10, -.15, .15, .20, .15, lambda i, j, k: hexc('#7b766b') * (.86 + .16 * hs(i, j, k)))
    v.box(-.10, .20, -.10, .10, .75, .10, dem)
    v.box(-.05, .32, .10, .05, .58, .10 + .05, '#39433f')         # sigorta kapağı
    v.box(-.05, .75, -.05, .05, 3.10 if not hal else 2.75, .05, dem)
    for y in (.75, 1.85):
        v.box(-.10, y, -.10, .10, y + .05, .10, '#3a4441')
    v.box(-.10, 1.20, .05, .10, 1.50, .10, lambda i, j, k: hexc('#cfc4a4') * (.88 + .14 * hs(i, j, k)) if hs(i, j, 7) > .12 else None)   # kayıp ilanı
    v.box(-.05, 1.32, .05, .05, 1.42, .10, '#5a5148')
    if not hal:
        for a, (z, y) in enumerate([(0.05, 3.05), (.10, 3.12), (.18, 3.18), (.28, 3.22), (.38, 3.24), (.48, 3.24)]):
            v.box(-.05, y, z, .05, y + .10, z + .12, dem)
        v.box(-.15, 3.20, .55, .15, 3.32, 1.05, boyali('#57635f', .1, 9))
        v.box(-.10, 3.32, .62, .10, 3.38, .98, '#4a5552')
        v.box(-.10, 3.15, .60, .10, 3.20, 1.00, '#d8d2bd')   # cam (ışığı ayrı çizilir)
        v.box(-.05, 3.10, -.05, .05, 3.42, .05, dem)
        panel(v, -.25, 3.42, -.25, .25, .20)
    else:
        v.box(-.10, 2.70, -.10, .10, 2.80, .10, PAS_H[1])
        for z, y in [(.05, 2.72), (.10, 2.62), (.15, 2.50), (.20, 2.38)]:
            v.box(-.05, y, z, .05, y + .14, z + .08, dem)
        v.box(-.15, 1.95, .15, .15, 2.40, .30, boyali('#57635f', .3, 9))
        v.box(-.10, 2.00, .30, .10, 2.35, .35, lambda i, j, k: '#2a2f2e' if hs(i, j, 3) > .4 else '#b9b49f')
        v.line((.05, 2.75, .0), (.16, 2.42, .12), '#1f1a17')
    return v


def ahsap(hal):
    """Ahşap direkte teneke şapkalı lamba (köy, orman, patika)."""
    v = Voxel(0.05)
    odun = lambda i, j, k: hexc(['#64462e', '#7a5638', '#58402b'][int(hs(i, 0, k + 3) * 2.99)]) * (.86 + .2 * hs(i, j // 5, k))
    ust = 2.85 if not hal else 2.35
    v.box(-.10, 0, -.10, .10, ust, .10, odun)
    for a in range(9):
        if hs(a, 1, 2) > .3:
            v.put(-.18 + .045 * a, 0, .13 if a % 2 else -.15, '#77726a')
    v.box(-.15, .0, -.15, .15, .08, .15, lambda i, j, k: hexc('#6a6760') * (.8 + .3 * hs(i, j, k)))
    v.box(-.10, 1.62, -.10, .10, 1.68, .10, '#46443f')
    if not hal:
        v.box(-.05, 2.62, .10, .05, 2.72, .62, odun)
        v.line((0, 2.25, .10), (0, 2.62, .42), '#64462e', 1)
        v.box(-.05, 2.50, .52, .05, 2.62, .58, '#363a3f')
        v.box(-.10, 2.44, .42, .10, 2.52, .68, PAS_H[2])
        v.box(-.20, 2.38, .34, .20, 2.44, .76, boyali('#5c4a40', .5, 3))
        v.box(-.10, 2.28, .45, .10, 2.38, .65, '#d8d2bd')
        panel(v, -.20, 2.86, -.20, .20, .20)
    else:
        for q in (-.10, -.05, 0, .05):
            v.box(q, ust, -.10, q + .05, ust + .10 + .25 * hs(int(q * 40), 2, 5), .0, odun)
        v.line((.05, 1.70, .10), (.05, .35, .16), '#1f1a17')
        v.box(-.20, .08, .30, .20, .14, .70, boyali('#5c4a40', .6, 3))
        v.box(-.10, .14, .40, .10, .24, .60, PAS_H[2])
    return v


if __name__ == '__main__':
    m = {'yeniKaya_%d' % i: t for i, t in enumerate(kaya())}
    m['pickTas'] = tas()
    m['lamba_0'], m['lamba_1'], m['lamba_2'], m['lamba_3'] = sokak(0), sokak(1), ahsap(0), ahsap(1)
    yaz_glb(m, sys.argv[1])
