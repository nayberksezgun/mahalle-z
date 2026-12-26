#!/usr/bin/env python3
"""Eski oyundan kalan son küçük parçalar: gölet, ağaç kütüğü, meşale, boş konserve, bostan fidesi -> varliklar/golet.glb
Kullanım: python3 golet_model.py /tmp/golet_ham.glb && python3 nesne_hafiflet.py 14 /tmp/golet_ham.glb ../varliklar/golet.glb"""
import sys, math
from voxel_modeller import Voxel, hs, hexc, yaz_glb

TOPRAK = ('#6b5136', '#7a5e40', '#5c452e'); CIM = ('#5f7a34', '#6f8c3c', '#4f6a2c'); TAS = ('#8b8a82', '#76766f', '#9c9a90')


def sec(L, a):
    return hexc(L[min(int(a * len(L)), len(L) - 1)])


def golet():
    v = Voxel(.1); RX, RZ = 2.9, 2.0
    def kiy(a):   # kıyı çizgisi: elips üstünde girinti çıkıntı
        return 1 + .05 * math.sin(a * 3 + .6) + .04 * math.sin(a * 5 + 2.1) + .025 * math.sin(a * 9)
    for i in range(-40, 41):
        for k in range(-32, 33):
            x, z = i * .1 + .05, k * .1 + .05
            u = math.hypot(x / RX, z / RZ) / kiy(math.atan2(z / RZ, x / RX))
            if u < .97:
                v.v[(i, 0, k)] = hexc('#2a4f86')                                       # su: rengini gölgelendirici verir (mavi > kırmızı)
            elif u < 1.05:
                v.box(x - .05, 0, z - .05, x + .05, .1, z + .05, lambda a, b, c: sec(TOPRAK, hs(a // 2, 1, c // 2)) * .72)      # ıslak çamur
            elif u < 1.05 + .10 + .09 * hs(i // 3, 5, k // 3):
                h = .2 if hs(i // 2, 7, k // 2) > .30 else .1
                v.box(x - .05, 0, z - .05, x + .05, h, z + .05, lambda a, b, c: sec(TOPRAK, hs(a // 2, 2, c // 2)) if b < 1 or hs(a, 3, c) < .45 else sec(CIM, hs(a, 4, c)))
            elif u < 1.30 and hs(i // 2, 8, k // 2) < (1.30 - u) * 3.2:
                v.box(x - .05, 0, z - .05, x + .05, .1, z + .05, lambda a, b, c: sec(CIM, hs(a, 5, c)) * .95)
    def kenar(a, r=1.06):
        return RX * r * kiy(a) * math.cos(a), RZ * r * kiy(a) * math.sin(a)
    for a, s in ((.35, .36), (.62, .22), (1.95, .20), (2.55, .44), (2.86, .24), (3.9, .22), (4.55, .40), (4.85, .24), (5.75, .28)):     # taşlar
        x, z = kenar(a, 1.08); n = int(s * 10) + 1
        for i in range(-n, n + 1):
            for j in range(0, n + 1):
                for k in range(-n, n + 1):
                    if (i * .1 / s) ** 2 + (j * .1 / (s * .9)) ** 2 + (k * .1 / (s * .8)) ** 2 < 1 - .22 * hs(i, j, k + int(a * 9)):
                        c = sec(TAS, hs((i + 9) // 2, j // 2, (k + 9) // 2 + int(a * 7)))
                        if j >= n - 2 and hs(i, 9, k) > .5: c = hexc('#667a3a')
                        v.put(x + i * .1, .1 + j * .1, z + k * .1, c * (.78 + .22 * min(1, j / max(1, n - 1))), .03)
    for x, z, s in ((-1.3, -.55, .32), (-.85, -.95, .22), (-1.75, .15, .2), (1.35, .55, .3), (1.8, .1, .2), (.55, -1.15, .24)):            # nilüfer
        for i in range(-4, 5):
            for k in range(-4, 5):
                d = math.hypot(i, k) * .1
                if d < s and not (i > 0 and abs(k) < 1): v.put(x + i * .1, .1, z + k * .1, sec(('#5d8a3a', '#6f9c44', '#4f7a33'), hs(i, 3, k)) * (.82 if d > s - .1 else 1), .03)
        if s > .28: v.put(x - .1, .2, z, '#f2dfe6'); v.put(x, .2, z, '#e7a9c0'); v.put(x - .1, .2, z + .1, '#e7a9c0'); v.put(x - .1, .3, z, '#f0d070')
    for q in range(17):                                                                     # suya devrilmiş kütük
        t = q / 16; x, z, y = 2.9 - 1.9 * t, 1.75 - .95 * t, .28 - .22 * t; r = .19
        for i in range(-2, 3):
            for j in range(-2, 3):
                if math.hypot(i, j) * .1 < r + .02:
                    v.put(x + i * .05, max(.05, y + j * .1), z + i * .09, hexc('#5a7034') if j > 0 and hs(q // 2, i, 4) > .45 else sec(('#6a4b30', '#7c5a3a', '#543a25'), hs(q // 3, i, j)), .05)
    return v


def kamis():
    """Gölet kıyısındaki kamışlar (daha ince piksel)"""
    v = Voxel(.05); RX, RZ = 2.9, 2.0
    for a, n in ((1.2, 9), (2.2, 8), (3.45, 12), (5.2, 10), (6.05, 6)):
        for q in range(n):
            aa = a + (hs(q, 1, n) - .5) * .36; r = .95 + .15 * hs(q, 2, n); x, z = RX * r * math.cos(aa), RZ * r * math.sin(aa); h = .55 + .65 * hs(q, 3, n); e = (hs(q, 4, n) - .5) * .35
            v.line((x, .05, z), (x + e, h, z), sec(('#7d8f3e', '#94a04c', '#66782f'), hs(q, 5, n)))
            if hs(q, 6, n) > .35:
                v.box(x + e - .03, h, z - .03, x + e + .06, h + .20, z + .06, '#5b3a22'); v.put(x + e, h + .20, z, '#94a04c'); v.put(x + e, h + .25, z, '#94a04c')
            v.line((x + .05, .05, z), (x - e * .8 + .05, h * .6, z + .1), sec(('#6f8238', '#87964a'), hs(q, 7, n)))
    return v


def kutuk():
    v = Voxel(.04); R = .23
    for i in range(-10, 11):
        for k in range(-10, 11):
            x, z = i * .04 + .02, k * .04 + .02; d = math.hypot(x, z); a = math.atan2(z, x)
            h = .24 + .05 * hs(int(a * 3 + 9), 1, 2) if d > R - .05 else .24
            if d < R + .02 * math.sin(a * 6):
                for j in range(int(h / .04) + 1):
                    if d > R - .05: c = sec(('#5a3f28', '#6b4c31', '#4b3420'), hs(int(a * 7 + 30), j // 4, 1))
                    else: c = hexc('#a8834f') if int(d / .04) % 2 else hexc('#8f6a3c')
                    if d > R - .05 and x < 0 and j > 2 and hs(int(a * 5 + 30), j // 2, 6) > .55: c = hexc('#6c8038')
                    v.put(x, j * .04, z, c, .04)
            elif d < R + .16 and (math.cos(a * 5 + .8) > .55) and hs(i, 0, k) > .12:       # kökler
                for j in range(1 + int((R + .16 - d) / .05)): v.put(x, j * .04, z, sec(('#5a3f28', '#6b4c31'), hs(i, j, k)), .04)
    v.box(-.02, .24, -.16, .02, .32, -.10, '#bd9a62'); v.box(.06, .24, .02, .10, .30, .10, '#bd9a62')                                    # balta çentiği, kıymık
    return v


def mesale():
    """Yere dikili sönük meşale: iple sarılı kazık, katranlı bez başlık, dibinde taşlar"""
    v = Voxel(.04)
    v.box(-.04, 0, -.04, .04, 1.05, .04, lambda i, j, k: sec(('#6e4e30', '#7f5c3a', '#5c4027'), hs(i, j // 5, k)))
    for y in (.72, .80, .88): v.box(-.08, y, -.08, .08, y + .04, .08, '#c0a872')
    v.box(-.08, .96, -.08, .08, 1.24, .08, lambda i, j, k: sec(('#3a2f28', '#4a3a2e', '#2a221d'), hs(i, j // 2, k)))
    v.box(-.12, 1.00, -.12, .12, 1.16, .12, lambda i, j, k: sec(('#4a3a2e', '#5a4636', '#2a221d'), hs(i, j // 2, k)) if hs(i, j, k) > .2 else None)
    v.box(-.04, 1.24, -.04, .04, 1.28, .04, '#1d1815')
    for q in range(7):
        a = q / 7 * 6.28; s = .06 + .03 * hs(q, 1, 1); x, z = math.cos(a) * .15, math.sin(a) * .15
        v.box(x - s, 0, z - s, x + s, .08 + .06 * hs(q, 2, 1), z + s, lambda i, j, k, q=q: sec(TAS, hs(q, 3, 1)) * (.9 + .15 * hs(i, j, k)))
    return v


def konserve():
    """Boş konserve: kesik kapağı kalkık, içi boş, solmuş etiketli, paslı"""
    v = Voxel(.02); R = .085
    for i in range(-5, 6):
        for k in range(-5, 6):
            x, z = i * .02 + .01, k * .02 + .01; d = math.hypot(x, z)
            if d > R: continue
            for j in range(9):
                ic = d < R - .022
                if ic and j > 0: continue
                c = hexc('#b9bec0') if j in (0, 8) else hexc('#b2452f') if j in (2, 3, 5, 6) else hexc('#e4d4a6')
                if hs(i // 2, j // 2, k // 2) > .86: c = hexc('#7a4a2c')
                v.put(x, j * .02, z, c * (.55 if ic else 1), .04)
    for i in range(-4, 5):
        for j in range(8):
            if math.hypot(i * .02, (j - 4) * .02) < .08: v.put(i * .02, .18 + j * .018, -.09 - j * .006, '#c9cfd1' if j not in (3, 4) else '#a9afb1', .04)
    return v


def fide():
    """Bostan fidesi: iki sıra domates (boy olgunlukla uzar)"""
    v = Voxel(.05)
    for q in range(8):
        x = -.45 + (q % 4) * .3; z = -.2 + (q // 4) * .4; h = .35 + .05 * (hs(q, 2, 1) > .5)
        v.box(x, 0, z, x + .05, h + .05, z + .05, '#9a7a4c')                                   # herek
        for j in range(1, int(h / .05)):
            g = 2 if j in (2, 3, 4) else 1
            for i in range(-g, g + 1):
                for k in range(-g, g + 1):
                    if abs(i) + abs(k) <= g + (hs(i + q, j, k) > .6) and (i or k): v.put(x + i * .05 + .01, j * .05 + .01, z + k * .05 + .01, ('#4f8a34', '#62a03e', '#3f7029')[int(hs(i + q, j, k + 5) * 2.99)], .0)
        for n, (i, j, k) in enumerate(((2, 2, 1), (-1, 4, 2), (1, 5, 1))):
            v.put(x + i * .05 + .01, j * .05 + .01, z + k * .05 + .01, '#d23b2a' if hs(q, n, 8) > .3 else '#e08a34', .0)
    return v


if __name__ == '__main__':
    yaz_glb({'pond': golet(), 'kamis': kamis(), 'stump': kutuk(), 'torch': mesale(), 'pickKutu': konserve(), 'sprout': fide()}, sys.argv[1])
