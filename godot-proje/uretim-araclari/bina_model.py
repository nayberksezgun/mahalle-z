#!/usr/bin/env python3
"""Yeni binaların dış modelleri: karakol, eczane, okul, benzinlik -> varliklar/yeni_binalar.glb (kodlar/yeni_bina.gd koyar)
Kök noktası: ön cephenin ortası, zeminde; bina -z yönüne uzanır, kapı +z'ye bakar. Kullanım: python3 bina_model.py <ham.glb> ; sonra nesne_hafiflet.py 12"""
import sys, math
from voxel_modeller import Voxel as _V, hs, hexc, yaz_glb
from ek_objeler import HARF
HARF = dict(HARF, **{'C': ['111', '100', '100', '100', '111'], 'Z': ['111', '001', '010', '100', '111'], 'N': ['101', '111', '111', '101', '101'], 'İ': ['1', '0', '1', '1', '1'], 'O': ['111', '101', '101', '101', '111'],
    'M': ['10001', '11011', '10101', '10001', '10001'], 'U': ['101', '101', '101', '101', '111'], 'T': ['111', '010', '010', '010', '010'], 'I': ['1', '1', '1', '1', '1']})


class Voxel(_V):
    def box(self, *a, **k):
        k['jit'] = 0; super().box(*a, **k)


def lek(c, s=0, a=.86, b=.18):
    """boya: iri lekeli, alt sırada kir, yağmur izi"""
    t = hexc(c)
    def f(i, j, k):
        q = a + b * round(hs(i // 4, j // 3, k // 4, s) * 3) / 3
        if j < 3 + int(hs(i // 2, 0, k // 2, s) * 4): q *= .78
        if hs(i // 2, 7, k // 2, s) > .9 and j % 23 > 8: q *= .9
        return t * q
    return f


def siva(c, ic, s=0, oran=.05):
    """sıva: yer yer dökülmüş, altından tuğla çıkmış"""
    f0 = lek(c, s); tg = [hexc(q) for q in ic]
    def f(i, j, k):
        n = hs(i // 5, j // 4, k // 5, s + 3) + .35 * hs(i // 2, j // 2, k // 2, s + 5)
        if n > 1.35 - oran * 2.2:
            return tg[(i // 3 + (j // 2) * 2 + k // 3) % len(tg)] * (.8 if j % 2 else .95)
        return f0(i, j, k)
    return f


def yazi(v, t, xo, y, z, renk, b=.1, kayip=()):
    """Okunmayan tabela: yazının yerinde boyayla karalanmış, yer yer dökülmüş çizgiler ve akmış boya (oyunda yazılı tabela istenmiyor)"""
    import math
    g = sum(len(HARF[h][0]) + 1 for h in t) - 1; x = round((xo - g * b / 2) / .1) * .1; T = sum(ord(h) for h in t) + int(abs(xo) * 7)
    def nk(c, r):
        if 0 <= c < g and -1 <= r < 5: v.box(x + c * b + .002, y + r * b + .002, z + .002, x + (c + 1) * b - .002, y + (r + 1) * b - .002, z + .098, renk)
    for k, (h0, gen, f, s) in enumerate(((2.6, 1.9, .95, 0), (1.7, 1.5, .62, 2.2))):            # iki kat üst üste zikzak
        o = None
        for c in range(g):
            r = int(round(h0 + gen * (2 / math.pi) * math.asin(math.sin(c * f + s + T)))); r = max(0, min(4, r))
            if hs(c // 2, k, T) > .2 - .06 * k:
                for q in range(min(r, o if o is not None else r), max(r, o if o is not None else r) + 1): nk(c, q)
            o = r
    for c in range(0, g, 3):                                                                        # akan boya
        if hs(c, 9, T) > .72: nk(c, 0); nk(c, -1)



def pencere(v, x, y, w, h, z, hal=0, cer='#d9d3c0'):
    """hal 0 sağlam, 1 kırık, 2 tahtalı, 3 parmaklıklı"""
    v.erase(x, y, z - .1, x + w, y + h, z)
    v.box(x, y, z - .2, x + w, y + h, z - .1, lambda i, j, k: '#0f1316' if hal == 1 and hs(i // 2, j // 2, 9) > .42 else ('#5f7f8a' if (i + j) % 9 < 2 else '#33454e'))
    for q in ((x - .1, y - .1, x + w + .1, y), (x - .1, y + h, x + w + .1, y + h + .1), (x - .1, y, x, y + h), (x + w, y, x + w + .1, y + h)): v.box(q[0], q[1], z, q[2], q[3], z + .1, cer)
    if hal != 1: v.box(x + w / 2 - .05, y, z - .1, x + w / 2 + .05, y + h, z, cer)
    v.box(x - .2, y - .2, z, x + w + .2, y - .1, z + .2, '#9b9484')
    if hal == 2:
        for a in (0, .3, .6): v.box(x - .1, y + a, z + .1, x + w + .1, y + a + .2, z + .2, lambda i, j, k: hexc('#7a5a38') * (.8 + .3 * hs(i // 6, j, 4)))
    if hal == 3:
        a = x + .1
        while a < x + w: v.box(a, y, z, a + .1, y + h, z + .1, '#2c2f31'); a += .2


def kapi(v, x, w, h, z, renk, cam=False):
    v.box(x - w / 2 - .1, 0, z, x + w / 2 + .1, h + .1, z + .1, '#4c463c'); v.erase(x - w / 2, .1, z - .1, x + w / 2, h, z + .1)
    v.box(x - w / 2, .1, z - .2, x + w / 2, h, z - .1, renk)
    if cam:
        v.box(x - w / 2 + .1, .6, z - .1, x - .1, h - .2, z - .0, '#2f434c'); v.box(x + .1, .6, z - .1, x + w / 2 - .1, h - .2, z, '#141a1d')
    v.box(x + w / 2 - .2, .7, z - .1, x + w / 2 - .1, .8, z, '#c9a94a'); v.box(x - w / 2 - .2, 0, z + .1, x + w / 2 + .2, .1, z + .5, '#8b8579')


def cati(v, x0, z0, x1, z1, y, renk, kenar):
    v.box(x0, y, z0, x1, y + .1, z1, lambda i, j, k: hexc(renk) * (.84 + .2 * round(hs(i // 3, k // 3, 5) * 3) / 3))
    for q in ((x0, z0, x1, z0 + .2), (x0, z1 - .2, x1, z1), (x0, z0, x0 + .2, z1), (x1 - .2, z0, x1, z1)): v.box(q[0], y, q[1], q[2], y + .3, q[3], lek(kenar, 4))


def klima(v, x, y, z):
    v.box(x, y, z, x + .7, y + .4, z + .4, '#b9b7ad'); v.box(x + .1, y + .1, z + .4, x + .4, y + .3, z + .5, '#4a4d4d')


def karakol():
    v, L = Voxel(.1), Voxel(.1); X = 3.7; D = 5.0
    s = siva('#c9ccc6', ('#8a4a3a', '#7a4234', '#98584a'), 1, .05)
    v.box(-X, 0, -D, X, 2.9, 0, s)
    v.box(-X, .0, -.1, X, .5, .1, lek('#56707f', 2)); v.box(-X - .1, 0, -D, -X, .5, .1, lek('#56707f', 2)); v.box(X, 0, -D, X + .1, .5, .1, lek('#56707f', 2))
    v.box(-X, 2.0, 0, X, 2.2, .1, lek('#2d4c78', 3))     # mavi şerit
    cati(v, -X - .1, -D - .1, X + .1, .2, 2.9, '#6b6862', '#8f938f')
    v.box(-X + .2, 3.0, -D + .3, -.6, 4.3, -1.6, s); cati(v, -X + .1, -D + .2, -.5, -1.5, 4.3, '#5e5b56', '#8f938f')     # üst kat
    pencere(v, -2.9, 3.3, .8, .6, -1.6, 1); pencere(v, -1.7, 3.3, .6, .6, -1.6, 3)
    for x, h in ((-3.1, 3), (-1.9, 1), (1.3, 3), (2.5, 2)): pencere(v, x, .9, .8, .8, 0, h)
    kapi(v, 0, 1.0, 1.6, 0, '#2d4c78', True)
    v.box(-1.0, 1.8, 0, 1.0, 1.9, .9, lek('#8f938f', 6)); v.box(-1.0, 0, .8, -.9, 1.8, .9, '#5d625f'); v.box(.9, 0, .8, 1.0, 1.8, .9, '#5d625f')     # sundurma
    v.box(-1.9, 2.3, .1, 1.9, 3.1, .2, lek('#24406a', 7)); yazi(v, 'KARAKOL', 0, 2.4, .2, '#e8e6da')
    # mavi tepe lambası, bayrak direği (bayrak yerine yırtık kara bez: Kara Bayrak), telsiz anteni
    v.box(-.2, 3.2, -.2, .2, 3.3, .1, '#5d625f'); L.box(-.2, 3.3, -.2, .2, 3.6, .1, '#3f7fe0')
    v.box(3.3, 0, .9, 3.4, 4.6, 1.0, '#b9b9b2'); v.box(3.2, 0, .8, 3.5, .2, 1.1, '#8b8579')
    v.box(2.3, 3.6, .9, 3.3, 4.4, 1.0, lambda i, j, k: '#17161a' if hs(i // 2, j // 2, 2) > .12 and not (i < 26 and hs(j, 1, 3) > .5) else None)
    v.line((1.9, 3.2, -3.6), (1.9, 5.0, -3.6), '#8f969b'); v.box(1.5, 4.5, -3.6, 2.4, 4.6, -3.5, '#8f969b'); v.box(1.7, 4.8, -3.6, 2.2, 4.9, -3.5, '#8f969b')
    klima(v, 2.2, 3.1, -2.2)
    for r, (n, y) in enumerate(((5, 0), (4, .2), (3, .4))):     # kum torbaları
        for q in range(n): v.box(-3.5 + r * .15 + q * .42, y, .7, -3.12 + r * .15 + q * .42, y + .2, 1.0, lambda i, j, k: hexc('#a39468') * (.82 + .2 * round(hs(i // 4, j // 2, k, 8) * 2) / 2))
    return v, L


def eczane():
    v, L = Voxel(.1), Voxel(.1); X = 2.5; D = 3.0
    v.box(-X, 0, -D, X, 2.4, 0, siva('#d4d1bf', ('#8a4a3a', '#7a4234', '#98584a'), 11, .04))
    v.box(-X, 0, 0, X, .4, .1, lek('#5f8f78', 3)); cati(v, -X - .1, -D - .1, X + .1, .2, 2.4, '#726d63', '#b9b5a4')
    v.erase(-2.2, .5, -.1, -.4, 1.6, 0)     # kırık vitrin
    v.box(-2.2, .5, -.3, -.4, 1.6, -.2, '#12171a')
    for y in (.8, 1.2): v.box(-2.2, y, -.3, -.4, y + .1, -.1, '#8a8f88')
    for x, y, c in ((-2.0, .6, '#c9453a'), (-1.5, .6, '#e2e0d2'), (-.9, .9, '#4d86b0'), (-1.8, .9, '#e2e0d2'), (-.7, 1.3, '#79a85a')): v.box(x, y, -.2, x + .2, y + .2, -.1, c)
    for x, y in ((-2.2, .5), (-2.2, .6), (-2.1, .5), (-.5, .5), (-.5, .6), (-.6, .5), (-.5, 1.5), (-.6, 1.5), (-1.4, .5)): v.box(x, y, -.1, x + .1, y + .1, 0, '#8fb0b5')
    for q in ((-2.3, .4, -.3, .5), (-2.3, 1.6, -.3, 1.7), (-2.3, .5, -2.2, 1.6), (-.4, .5, -.3, 1.6)): v.box(q[0], q[1], 0, q[2], q[3], .1, '#e0ddcf')
    kapi(v, .5, .9, 1.6, 0, '#d8d6c8', True)
    pencere(v, 1.4, .8, .7, .7, 0, 2)
    for a in range(5):     # yeşil beyaz tente
        for x in range(12): v.box(-2.4 + x * .2 - .1, 2.0 - a * .1, .1 + a * .1, -2.2 + x * .2 - .1, 2.1 - a * .1, .2 + a * .1, '#4f8d6a' if x % 2 else '#dcd8c6') if not (x > 8 and a > 2) else None
    v.box(-1.9, 2.4, .2, 1.9, 3.2, .3, lek('#d9d7ca', 5)); yazi(v, 'ECZANE', .3, 2.5, .3, '#c23a30', kayip=())
    for q in ((-1.7, 2.7, -1.1, 2.9), (-1.5, 2.5, -1.3, 3.1)): v.box(q[0], q[1], .3, q[2], q[3], .4, '#2f8a55')
    v.box(2.5, 1.7, -.2, 2.6, 1.8, .4, '#5d625f')     # yan ışıklı artı
    for q in ((2.5, 1.9, .1, 2.6, 2.1, .7), (2.5, 1.7, .3, 2.6, 2.3, .5)): L.box(q[0], q[1], q[2], q[3], q[4], q[5], '#5fe08a')
    klima(v, 1.2, 2.5, -1.4); v.box(-1.8, 2.5, -2.4, -1.2, 3.0, -1.8, lek('#a05634', 6))
    v.box(-1.9, 0, .4, -1.3, .1, .8, '#c9b98c'); v.box(.0, 0, .9, .3, .1, 1.1, '#e2e0d2')     # yere saçılan kutular
    return v, L


def okul():
    v, L = Voxel(.1), Voxel(.1); X = 2.5; D = 5.0
    s = siva('#d3b878', ('#8a4a3a', '#7a4234', '#98584a'), 21, .05)
    v.box(-X, 0, -D, X, 4.2, 0, s); v.box(-X, 0, 0, X, .5, .1, lek('#8c5a40', 3)); v.box(-X, 2.1, 0, X, 2.2, .1, '#ece4cc'); v.box(-X - .1, 0, -D, -X, .5, .1, lek('#8c5a40', 3)); v.box(X, 0, -D, X + .1, .5, .1, lek('#8c5a40', 3))
    cati(v, -X - .1, -D - .1, X + .1, .2, 4.2, '#7b6a58', '#b89a62')
    for i, x in enumerate((-2.2, -1.2, .5, 1.5)): pencere(v, x, 2.6, .7, .9, 0, (0, 1, 0, 2)[i], '#ece4cc')
    for i, x in enumerate((-2.2, -1.2, 1.5)): pencere(v, x, .8, .7, .8, 0, (2, 0, 1)[i], '#ece4cc')
    kapi(v, 0, 1.0, 1.6, 0, '#6b3a2b', False); v.box(-.1, .1, -.1, 0, 1.6, 0, '#4a281e')
    v.box(-.9, 1.8, 0, .9, 1.9, .7, lek('#8c5a40', 5))
    v.box(-1.7, 4.4, .1, 1.7, 5.5, .2, lek('#7a2f28', 6)); yazi(v, 'İLKOKUL', 0, 4.8, .2, '#ece4cc')
    v.box(-.3, 5.2, -.4, -.2, 5.9, -.3, '#5b4432'); v.box(.2, 5.2, -.4, .3, 5.9, -.3, '#5b4432'); v.box(-.4, 5.9, -.5, .4, 6.0, -.2, '#6b3a2b'); v.box(-.1, 5.4, -.5, .1, 5.7, -.2, '#c9a23a'); v.box(-.2, 5.3, -.5, .2, 5.4, -.2, '#b08a2c')     # zil
    v.box(-.4, 4.3, -.6, .4, 5.2, -.1, s)
    for i, c in enumerate(('#d05a3a', '#e0b03c', '#4d86b0', '#5f9a5a')): v.box(.45 + i * .2, 2.65, -.1, .55 + i * .2, 2.8, -.0, c) if i < 3 else None     # camdaki kâğıt süsler
    for r in range(3):     # duvarda tebeşir seksek
        v.box(-2.2 + r * .3, .1, .1, -2.0 + r * .3, .3, .2, '#e8e2cf') if False else None
    return v, L


def benzinlik():
    v, L, C = Voxel(.1), Voxel(.1), Voxel(.1); X = 2.5; D = 2.5
    v.box(-X, 0, -D, X, 2.3, 0, siva('#c8c3b2', ('#8b8f8c', '#7a7e7b'), 31, .05)); v.box(-X, 0, 0, X, .4, .1, lek('#b0392f', 3)); v.box(-X, 1.8, 0, X, 2.0, .1, lek('#b0392f', 4))
    cati(v, -X - .1, -D - .1, X + .1, .2, 2.3, '#6b6862', '#b0392f')
    v.erase(-2.2, .5, -.1, -.6, 1.6, 0); v.box(-2.2, .5, -.2, -.6, 1.6, -.1, lambda i, j, k: '#101518' if hs(i // 3, j // 3, 4) > .5 else '#3c5059')
    for q in ((-2.3, .4, -.5, .5), (-2.3, 1.6, -.5, 1.7), (-2.3, .5, -2.2, 1.6), (-.6, .5, -.5, 1.6), (-1.5, .5, -1.4, 1.6)): v.box(q[0], q[1], 0, q[2], q[3], .1, '#d9d3c0')
    kapi(v, .4, .9, 1.6, 0, '#b0392f', True); pencere(v, 1.4, .8, .7, .7, 0, 3)
    v.box(-1.5, 2.4, .1, 1.5, 3.0, .2, lek('#d9d3c0', 6)); yazi(v, 'MARKET', 0, 2.45, .2, '#b0392f')
    v.box(1.9, 0, .2, 2.3, .8, .5, lambda i, j, k: hexc('#4a6a78') * (.85 + .15 * (j % 3 == 0)))     # tüp dolabı
    # beton saha, adalar, pompalar (ön saha z 1.5..6.5)
    v.box(-3.2, 0, .1, 3.2, .05, 7.0, lambda i, j, k: (hexc('#8d8a80') if (i // 16 + k // 16) % 2 else hexc('#86837a')) * (.86 + .14 * round(hs(i // 3, 0, k // 3, 6) * 3) / 3 if hs(i // 6, 1, k // 6, 6) < .86 else .55))
    for x in (-1.4, 1.4):
        v.box(x - .3, 0, 3.4, x + .3, .2, 5.0, lambda i, j, k: '#c9b03c' if (k // 3) % 2 else '#2c2c2a')
        for z in (3.7, ):
            v.box(x - .2, .2, z, x + .2, 1.4, z + .5, lek('#b0392f' if x < 0 else '#3f6a5a', 8)); v.box(x - .2, 1.4, z, x + .2, 1.6, z + .5, '#d9d3c0')
            v.box(x - .15, .9, z + .5, x + .15, 1.2, z + .6, '#1d2326'); v.box(x - .15, .9, z - .1, x + .15, 1.2, z, '#1d2326')
            v.box(x + .2, .7, z + .1, x + .3, 1.1, z + .3, '#2a2a28')
        v.line((x + .25, .7, 4.0), (x + .5, .15, 4.3), '#1f1a17'); v.line((x + .5, .15, 4.3), (x + .3, .1, 4.7), '#1f1a17')
    # fiyat totemi
    v.box(-3.1, 0, 6.3, -2.9, 3.6, 6.5, '#6d7370'); v.box(-3.5, 2.2, 6.3, -2.4, 4.3, 6.6, lek('#d9d3c0', 9)); v.box(-3.5, 3.6, 6.6, -2.4, 4.3, 6.7, lek('#b0392f', 10)); v.box(-3.1, 3.75, 6.7, -2.8, 4.15, 6.8, '#e8c04a')
    for y in (3.2, 2.8, 2.4): v.box(-3.4, y, 6.6, -2.9, y + .2, 6.7, '#3a3a38'); v.box(-2.8, y, 6.6, -2.5, y + .2, 6.7, '#7a2a22')
    # sundurma ayrı model: altına girince saydamlaşır
    for x in (-2.7, 2.6):
        for z in (2.4, 5.8): C.box(x, 0, z, x + .2, 3.0, z + .2, lek('#d0cbbb', 12)); C.box(x - .1, 0, z - .1, x + .3, .4, z + .3, '#c9b03c')
    C.box(-3.2, 3.0, 1.8, 3.2, 3.2, 6.6, '#a8a498'); C.box(-3.3, 3.2, 1.7, 3.3, 3.5, 6.7, lambda i, j, k: None if -30 < i < 29 and 19 < k < 64 and j > 32 else hexc('#b0392f') * (.84 + .2 * round(hs(i // 4, j, k // 4, 13) * 2) / 2))
    C.box(-3.0, 3.2, 1.9, 3.0, 3.3, 6.5, lambda i, j, k: hexc('#77736a') * (.84 + .2 * round(hs(i // 4, 0, k // 4, 14) * 3) / 3) if hs(i // 5, 2, k // 5, 15) < .93 else None)
    yazi(C, 'PETROL', 0, 3.3, 6.7, '#ece4cc', .1, (3,))
    for x in (-1.5, 1.2): L.box(x, 2.9, 4.0, x + .3, 3.0, 4.6, '#fff0b8')
    return v, L, C


if __name__ == '__main__':
    M = {}
    for f in (karakol, eczane, okul, benzinlik):
        r = f(); n = f.__name__; M['yb_' + n] = r[0]
        if r[1].v: M['yb_%s_isik' % n] = r[1]
        if len(r) > 2: M['yb_%s_cati' % n] = r[2]
    yaz_glb(M, sys.argv[1])
