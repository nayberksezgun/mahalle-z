#!/usr/bin/env python3
"""Adaya geçiş: Tarkan'ın teknesi, dalgıç elbisesi, ada ufku, su altı parçaları -> varliklar/tekne.glb (kodlar/tekne.gd, dalgic.gd)
Tekne: burnu -z, su çizgisi y=0. Elbise parçaları: eklemden aşağı (-y) uzanır, yüz +z. Kullanım: python3 tekne_model.py <ham.glb>; sonra nesne_hafiflet.py 14"""
import sys, math
from voxel_modeller import hs, hexc, yaz_glb
from bina_model import Voxel, lek, siva, yazi, HARF
T = lambda c, s=0, a=.8, b=.26, u=7: (lambda i, j, k: hexc(c) * (a + b * round(hs(i // 2, j // 2, k // u, s) * 3) / 3))
PIR = lambda s=0: (lambda i, j, k: hexc('#b8863c') * (.78 + .34 * round(hs(i // 2, j // 2, k // 2, s) * 3) / 3) if hs(i // 3, j // 2, k // 3, s + 9) < .97 else hexc('#7f8a5a'))
BEZ = lambda s=0: (lambda i, j, k: hexc('#a8895c') * (.8 + .24 * round(hs(i // 2, j // 3, k // 2, s) * 3) / 3) * (.86 if j % 6 == 0 else 1))


def yari(z):     # teknenin yarı eni (z: -3.4 burun .. 3.0 kıç)
    if z < -.6: u = (z + 3.4) / 2.8; return 1.25 * math.sin(max(0, u) * math.pi / 2) ** .75
    return 1.25 - .12 * max(0, (z + .6) / 3.6) ** 2


def tekne():
    v = Voxel(.1)
    for a in range(-34, 30):
        z = a * .1; w = yari(z); kal = .75 + (.45 * ((-z - .4) / 3) ** 2 if z < -.4 else 0) + (.08 if z > 2.4 else 0)     # küpeşte yüksekliği
        n = max(1, round(w * 10))
        for y in range(-6, round(kal * 10)):
            wy = w * (1 if y > 1 else .55 + .45 * max(0, (y + 6) / 7)); m = max(1, round(wy * 10))
            c = '#7a2e24' if y < 0 else ('#e0d8c0' if y < round(kal * 10) - 2 else '#2f5f74')
            for sx in (-1, 1):
                x = (m - 1) if sx > 0 else -m
                v.box(x * .1, y * .1, z, x * .1 + .1, y * .1 + .1, z + .1, lambda i, j, k, c=c: hexc(c) * (.8 + .24 * round(hs(i, j // 2, k // 6, 3) * 3) / 3) * (.8 if (j == 3) else 1) if not (c == '#e0d8c0' and hs(j // 2, k // 3, 1, 5) > .93) else hexc('#7a5434'))
            if y == -6 or a in (-34, 29): v.box(-m * .1, y * .1, z, m * .1, y * .1 + .1, z + .1, T(c, 2))
        if n > 2: v.box(-(n - 1) * .1, .2, z, (n - 1) * .1, .3, z + .1, lambda i, j, k: hexc('#8f6a42') * (.76 + .3 * hs(i // 2, 0, k // 14, 4)) * (.7 if i % 3 == 0 else 1))     # güverte
        if kal and n > 1:
            for sx in (-1, 1): v.box((n - 1) * .1 if sx > 0 else -n * .1 - .1, round(kal * 10) * .1, z, n * .1 + .1 if sx > 0 else -(n - 1) * .1, round(kal * 10) * .1 + .1, z + .1, T('#6e4a2c', 6))
    # kaptan köşkü
    v.box(-.8, .3, .7, .8, 1.9, .8, T('#d8d0b8', 7)); v.box(-.8, .3, 2.1, .8, 1.9, 2.2, T('#d8d0b8', 8)); v.box(-.8, .3, .7, -.7, 1.9, 2.2, T('#d8d0b8', 9)); v.box(.7, .3, .7, .8, 1.9, 2.2, T('#d8d0b8', 9))
    v.box(-1.0, 1.9, .4, 1.0, 2.0, 2.4, T('#2f5f74', 10)); v.box(-.9, 2.0, .5, .9, 2.1, 2.3, T('#3d7086', 11))
    v.erase(-.4, .3, 2.1, .3, 1.7, 2.2); v.box(-.6, 1.1, .6, .6, 1.6, .7, lambda i, j, k: '#4a626c' if (i + j) % 7 else '#7f9aa4')
    for s in (-1, 1): v.box(.8 if s > 0 else -.9, 1.1, 1.0, .9 if s > 0 else -.8, 1.6, 1.8, '#4a626c')
    # direk, ağlar, kasalar, lastikler, demir
    v.box(-.1, 2.1, 1.3, .1, 4.0, 1.5, T('#6e4a2c', 3)); v.line((0, 3.9, 1.4), (0, 1.0, 2.8), '#3a332a')
    v.box(-1.0, .3, 2.4, -.3, .6, 2.8, lambda i, j, k: '#5f7f8a' if (i + k) % 2 else '#48646e'); v.box(.3, .3, 2.4, .9, .7, 2.8, T('#7a5a38', 4))
    for z in (-1.6, .1, 1.7):
        for s in (-1, 1):
            w = yari(z)
            for a in range(-2, 3):
                for b in range(-2, 3):
                    if 2 <= a * a + b * b <= 6: v.box((w + .02) * s - (.1 if s < 0 else 0), .25 + b * .1, z + a * .1, (w + .02) * s + (.1 if s > 0 else 0), .35 + b * .1, z + a * .1 + .1, '#1c1d1f')
    v.box(-.3, .3, -2.6, .3, .5, -2.3, '#4a4d4d'); v.box(-.1, .5, -2.5, .1, .7, -2.4, '#4a4d4d')
    L = Voxel(.1); L.box(-.15, 3.5, 1.5, .15, 3.8, 1.7, '#ffe2a0'); L.box(-.5, 1.75, .9, .5, 1.8, 1.9, '#ffcf80')
    return v, L


def sandik():
    v, K = Voxel(.05), Voxel(.05)
    v.box(-.5, 0, -.3, .5, .4, .3, T('#6e4a2c', 2, .74, .3, 12)); v.erase(-.42, .06, -.22, .42, .4, .22); v.box(-.42, .06, -.22, .42, .1, .22, '#241a12')
    for x in (-.4, .3): v.box(x, 0, -.32, x + .1, .4, .32, '#4a4d4d')
    K.box(-.52, 0, 0, .52, .1, .64, T('#7a5434', 3, .76, .3, 12)); K.box(-.4, .1, 0, -.3, .12, .64, '#4a4d4d'); K.box(.3, .1, 0, .4, .12, .64, '#4a4d4d'); K.box(-.08, -.06, .6, .08, .06, .68, '#b8863c')
    return v, K


def tup(r0, r1, h, c, s, r=.04):
    """eklemden aşağı uzanan, incelen silindir"""
    v = Voxel(r); n = round(h / r)
    for j in range(n):
        q = r0 + (r1 - r0) * j / n; m = int(q / r) + 1
        for a in range(-m, m):
            for b in range(-m, m):
                if math.hypot(a + .5, b + .5) * r <= q: v.box(a * r, -(j + 1) * r, b * r, (a + 1) * r, -j * r, (b + 1) * r, c)
    return v


def halka(v, y0, y1, q, c, r=.04):
    m = int(q / r) + 1
    for a in range(-m, m):
        for b in range(-m, m):
            if math.hypot(a + .5, b + .5) * r <= q: v.box(a * r, y0, b * r, (a + 1) * r, y1, (b + 1) * r, c)


def uyluk(): v = tup(.16, .135, .40, BEZ(1), 1); return v
def baldir():
    v = tup(.135, .13, .40, BEZ(2), 2); halka(v, -.36, -.28, .15, '#5a4a34')
    v.box(-.14, -.48, -.16, .14, -.36, .26, T('#6b5030', 4)); v.box(-.16, -.56, -.18, .16, -.48, .28, T('#6d7072', 5)); v.box(-.12, -.42, .2, .12, -.36, .28, PIR(2)); return v
def pazu(): return tup(.12, .10, .30, BEZ(3), 3)
def onkol():
    v = tup(.105, .09, .26, BEZ(4), 4); halka(v, -.26, -.2, .11, '#5a4a34'); v.box(-.12, -.46, -.12, .12, -.24, .12, T('#8a4a2c', 6)); return v


def govde():
    """gövde: kökü omurga dibi (kalça), y yukarı; yakalık, göğüs kurşunu, kemer, sırtta çift tüp"""
    v = Voxel(.04)
    for j in range(0, 17):
        y = j * .04; w = .24 + .05 * min(1, j / 9); d = .17 + .02 * min(1, j / 9)
        for a in range(-9, 9):
            for b in range(-7, 7):
                if ((a + .5) * .04 / w) ** 4 + ((b + .5) * .04 / d) ** 4 <= 1: v.box(a * .04, y, b * .04, a * .04 + .04, y + .04, b * .04 + .04, BEZ(5))
    v.box(-.28, .06, -.2, .28, .14, .2, '#4a3a28')
    for x in (-.24, -.08, .08): v.box(x, .04, .2, x + .12, .16, .24, T('#6d7072', 7))
    v.box(-.28, .52, -.2, .28, .64, .2, PIR(3)); v.box(-.2, .64, -.16, .2, .72, .16, PIR(4)); v.box(-.32, .54, -.12, .32, .64, .12, PIR(5))     # yakalık
    v.box(-.12, .28, .18, .12, .46, .24, T('#6d7072', 8)); v.line((-.1, .46, .2), (-.18, .6, .2), '#3a332a'); v.line((.1, .46, .2), (.18, .6, .2), '#3a332a')     # göğüs kurşunu
    for x in (-.12, .12):     # tüpler
        for j in range(-1, 15):
            for a in range(-3, 3):
                for b in range(-3, 3):
                    if math.hypot(a + .5, b + .5) <= (2.9 if j < 13 else 1.6): v.box(x + a * .04, j * .04, -.32 + b * .04, x + a * .04 + .04, j * .04 + .04, -.28 + b * .04, T('#c98a2e', 9) if j not in (3, 9) else '#3a3d3e')
    v.box(-.14, .58, -.34, .14, .62, -.3, '#8d9296'); return v


def kask():
    """pirinç kask: kökü boyun, y yukarı"""
    v, L = Voxel(.04), Voxel(.04); r = .25
    for a in range(-7, 7):
        for b in range(-7, 7):
            for c in range(-7, 7):
                x, y, z = (a + .5) * .04, (c + .5) * .04, (b + .5) * .04; q = math.sqrt(x * x + y * y * .94 + z * z)
                if .17 < q <= r + .01: v.box(a * .04, .2 + c * .04, b * .04, a * .04 + .04, .24 + c * .04, b * .04 + .04, PIR(6))
    v.box(-.2, -.06, -.18, .2, .02, .18, PIR(7))
    for a in range(-6, 6):     # ön cam ve çerçevesi
        for c in range(-6, 6):
            q = math.hypot(a + .5, c + .5); X, Y = a * .04, .22 + c * .04
            if q <= 3.7: v.erase(X, Y, .12, X + .04, Y + .04, .4); L.box(X, Y, .24, X + .04, Y + .04, .28, '#b9e0e4' if a + c in (1, 2) and a < 2 else '#24404c')
            elif q <= 5.0: v.box(X, Y, .16, X + .04, Y + .04, .32, lambda i, j, k: hexc('#e0b25a') * (.86 + .2 * hs(i, j, k, 3)))
    for q in (-1, 1): v.box(q * .1 - .02, .08, .3, q * .1 + .02, .36, .34, '#a87830')
    for s in (-1, 1):
        for b in range(-3, 3):
            for c in range(-3, 3):
                q = math.hypot(b + .5, c + .5)
                if q <= 3.2: v.box(.24 * s if s > 0 else -.28, .24 + c * .04, b * .04, .28 if s > 0 else -.24, .28 + c * .04, b * .04 + .04, PIR(10) if q > 2 else '#2f4f5a')
    v.box(-.06, .44, -.06, .06, .52, .06, PIR(11)); v.box(-.12, .48, -.02, .12, .52, .02, '#5d625f'); v.box(-.06, .3, -.32, .06, .4, -.24, PIR(12)); return v, L


def ada():
    """uzaktan Burgaz: sırt, çamlar, kilise; ışıklı pencere"""
    v, L = Voxel(.5), Voxel(.5)
    for a in range(-52, 53):
        x = a * .5; h = 5.2 * math.exp(-((x + 3) / 11) ** 2) + 3.4 * math.exp(-((x - 13) / 7) ** 2) + 1.1 * math.exp(-(x / 22) ** 4) + .5 * hs(a // 2, 1, 1)
        v.box(x, 0, 0, x + .5, max(.5, h), 1.0, lambda i, j, k: hexc('#39433a' if j > 1 else '#6b6350') * (.8 + .3 * hs(i // 2, j, 1, 3)))
        if hs(a, 2, 1) > .45 and abs(x + 3) > 2.6: v.box(x, max(.5, h), .2, x + .5, h + .8 + hs(a, 3, 1) * 1.2, .8, T('#2c3a30', 4))
    y = 6.0; v.box(-5, y - 1.5, .2, -1, y + 1.6, 1.2, T('#8f8a7a', 5)); v.box(-4.6, y + 1.6, .2, -1.4, y + 2.4, 1.2, T('#5a4038', 6)); v.box(-4, y + 2.4, .2, -2, y + 3, 1.2, T('#5a4038', 6))
    v.box(-1.5, y - 1, .2, 0, y + 4, 1.2, T('#8f8a7a', 7)); v.box(-1.0, y + 4, .2, -.5, y + 5.5, 1.2, T('#5a4038', 7)); v.box(-1, y + 5.5, .4, -.5, y + 7, .9, '#c9c3b0'); v.box(-1.5, y + 6, .4, 0, y + 6.5, .9, '#c9c3b0')
    L.box(-3.5, y - .5, 1.2, -2.5, y + 1, 1.5, '#ffd27a'); L.box(-1, y + 2, 1.2, -.5, y + 3, 1.5, '#ffb850')
    return v, L


def yosun(s):
    v = Voxel(.1)
    for q in range(6):
        x, z = (hs(q, 1, 1, s) - .5) * .8, (hs(q, 2, 1, s) - .5) * .6; h = 6 + int(hs(q, 3, 1, s) * 12)
        for j in range(h): d = .1 * round(math.sin(j * .7 + q) * 1.1); v.box(x + d, j * .1, z, x + d + .1 + (.1 if j % 4 < 2 else 0), j * .1 + .1, z + .1, lambda i, jj, k, q=q: hexc(('#4a7a52', '#5f8a3e', '#7a5a3a')[q % 3]) * (.7 + .5 * jj / 18))
    return v


def kaya(s):
    v = Voxel(.1)
    for q in range(5):
        x, z, r, h = (hs(q, 1, 2, s) - .5) * 1.2, (hs(q, 2, 2, s) - .5) * .9, .3 + .4 * hs(q, 3, 2, s), .3 + .9 * hs(q, 4, 2, s)
        for j in range(int(h * 10)):
            w = r * (1 - .5 * j / (h * 10)); v.box(x - w, j * .1, z - w, x + w, j * .1 + .1, z + w, lambda i, jj, k: hexc('#6f7f7a' if hs(i // 2, jj // 2, k // 2, 7) < .8 else '#4f7a5a') * (.75 + .3 * hs(i // 3, jj // 2, k // 3, 2)))
    return v


def kablo():     # 2 m kablo parçası, kelepçeli; z boyunca
    v = Voxel(.05)
    for a in range(-3, 3):
        for b in range(-3, 3):
            if math.hypot(a + .5, b + .5) <= 2.9: v.box(a * .05, .15 + b * .05, -1, a * .05 + .05, .2 + b * .05, 1, lambda i, j, k: hexc('#2a2f33') * (.8 + .4 * (k % 5 == 0)))
    v.box(-.2, -.05, -.1, .2, .35, .1, T('#8a4a2c', 3)); v.box(-.05, .3, -.05, .05, .38, .05, '#c9b03c'); return v


def fener():
    v, L = Voxel(.04), Voxel(.04); v.box(-.06, -.16, -.06, .06, -.12, .06, PIR(1)); v.box(-.06, .04, -.06, .06, .08, .06, PIR(1))
    for x in (-.06, .02):
        for z in (-.06, .02): v.box(x, -.12, z, x + .04, .04, z + .04, '#5d625f')
    v.box(-.02, .08, -.02, .02, .14, .02, '#5d625f'); L.box(-.04, -.12, -.04, .04, .04, .04, '#ffe9b0'); return v, L


if __name__ == '__main__':
    M = {}
    for ad, r in (('tkTekne', tekne()), ('tkSandik', sandik()), ('tkAda', ada()), ('dgKask', kask()), ('dgFener', fener())):
        M[ad] = r[0]; M[ad + ('L' if ad != 'tkSandik' else 'K')] = r[1]
    M.update({'dgUyluk': uyluk(), 'dgBaldir': baldir(), 'dgPazu': pazu(), 'dgOnkol': onkol(), 'dgGovde': govde(), 'saYosun0': yosun(1), 'saYosun1': yosun(5), 'saKaya0': kaya(2), 'saKaya1': kaya(6), 'saKablo': kablo()})
    yaz_glb(M, sys.argv[1])
