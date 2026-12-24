#!/usr/bin/env python3
"""Korkuteli (hayali kasaba) modelleri -> varliklar/kasaba.glb. Kök: ön cephenin ortası, bina -z yönünde, önü +z (küçük eşyalarda ortası). Kullanım: python3 kasaba_model.py <ham.glb>; sonra nesne_hafiflet.py 14"""
import sys, math
from voxel_modeller import hexc, yaz_glb
from ada_model import kucukler, hs, KR, BT, ONB, AH, cati, cam, kubbe, silindir, HARF
from sehir_model import doldur
from bina_model import Voxel, lek, siva, yazi, kapi
from sualti2_model import PAS
for k, s in {'B': '110 101 110 101 110', 'E': '111 100 110 100 111', 'R': '110 101 110 101 101', 'K': '101 101 110 101 101', 'A': '010 101 111 101 101', 'L': '100 100 100 100 111', 'H': '101 101 111 101 101', 'S': '111 100 111 001 111', 'D': '110 101 101 101 110', 'F': '111 100 110 100 100', 'Y': '101 101 010 010 010', 'G': '111 100 101 101 111', 'V': '101 101 101 101 010', 'Ş': '111 100 111 001 010'}.items(): HARF.setdefault(k, s.split())


def TAS(c='#a89a80', s=0, g=6, h=4):
    """kesme taş: sıra sıra, koyu derz"""
    t = hexc(c)
    def f(i, j, k):
        r = j // h; q = i + k + (g // 2 if r % 2 else 0)
        if j % h == 0 or q % g == 0: return t * .72
        return t * (.86 + .24 * hs(q // g, r, 0, s))
    return f


def HIMIS(c='#e6dcc4', s=0, ah='#5a4030', gx=9, y0=0):
    """hımış: beyaz sıva arasında ahşap dikme, yatay kuşak ve çapraz"""
    a, t = hexc(ah), lek(c, s, .9, .12)
    def f(i, j, k):
        q, r = (i + k) % gx, (j - y0) % 14
        if q == 0 or r in (0, 13): return a * (.85 + .25 * hs(i // 2, j // 3, k // 2, s))
        if ((i + k) // gx) % 3 == 1 and abs(q - r * gx / 14) < .7: return a * (.85 + .2 * hs(i, j, k, s))
        return t(i, j, k)
    return f


def sacak(v, W, D, y, u=1.0, c='#6a4c36'):
    for x in range(int(-W * 10), int(W * 10) + 1, 4): v.box(x * .1, y - .1, 0, x * .1 + .1, y, u, c)


def konak(s=0, sv='#ece2cc', tas='#a4957a', ah='#5a4030', yikik=False):
    """Anadolu evi: altı taş, üstü hımış, öne taşan üst kat"""
    v = Voxel(.1); W, D = 2.5, 4.0; U = .8; v.box(-W, 0, -D, W, 2.0, 0, TAS(tas, s)); v.box(-W, 2.0, -D, W, 4.6, U, HIMIS(sv, s, ah, 9 if s % 2 else 7, 20)); v.box(-W - .1, 1.9, -D, W + .1, 2.05, U + .1, ah)
    for x in (-W + .1, -.9, .7, W - .3):   # eli böğründeler
        for q in range(7): v.box(x, 1.2 + q * .1, 0, x + .2, 1.35 + q * .1, .1 + q * .1, ah)
    cati(v, -W, W, -D, U, 4.6, 1.2, ('#9a5138', '#8a4a36', '#a35a3c')[s % 3], s, .5)
    kap = ('#4a6a78', '#7a3a2c', '#5a4a30')[s % 3]; kapi(v, (-1.4, 1.3, 0)[s % 3], 1.0, 1.7, 0, kap); a0 = (.4, -1.9, -2.1)[s % 3]; cam(v, a0, .8, 0, .7, .7, kep=None, cer=ah, kirik=yikik)
    for x in (-2.1, -1.1, .5, 1.5): cam(v, x, 2.7, U, .55, 1.2, kep=None if yikik and x > 0 else kap, cer=ah, kirik=yikik)
    for t, a in ((W, 1), (-W, -1)):
        for z in (-3.4, -2.2, -.9): cam(v, z, 2.7, t, .55, 1.2, 'x', None, ah, ac=a, kirik=yikik)
    v.box(1.2, 5.0, -3.0, 1.7, 6.3, -2.5, TAS('#8f6a55', 3, 4, 2)); v.box(1.1, 6.2, -3.1, 1.8, 6.35, -2.4, '#6a4a3c')
    if yikik:
        v.erase(-2.6, 3.6, -1.2, -.4, 6.0, 1.2); v.box(-2.4, 2.05, -1.2, -.4, 2.15, .7, '#17130f'); [v.box(-2.4 + q * .5, 2.1, .6, -2.3 + q * .5, 3.6 + .4 * hs(q, 3), .7, '#2e231b') for q in range(5)]
        for q in range(26): x, z = -2.8 + hs(q, 1, 8) * 2.6, .2 + hs(q, 2, 8) * 1.6; v.box(x, 0, z, x + .3 + .3 * hs(q, 5), .1 + .2 * hs(q, 3, 8), z + .3, ('#8a4a36', '#5a4030', '#b8ac94')[q % 3])
    doldur(v); return v


def toprak_ev(s=0):
    """bağ evi: tek kat, kerpiç, düz toprak dam ya da kiremit; önünde çardak, odun yığını"""
    v = Voxel(.1); W, D = 2.4, 3.4; c = ('#c9a878', '#b99466', '#d4c4a0')[s]; v.box(-W, 0, -D, W, .5, 0, TAS('#9a8c74', s)); v.box(-W, .5, -D, W, 2.3, 0, siva(c, ('#a8875a', '#96774e'), s + 3, .12))
    if s == 2: cati(v, -W, W, -D, 0, 2.3, 1.0, '#9a5138', 4, .35)
    else:
        v.box(-W - .2, 2.3, -D - .2, W + .2, 2.55, .2, lambda i, j, k: hexc('#8d7350') * (.85 + .25 * hs(i // 3, j, k // 3, s))); [v.box(x * .1, 2.15, 0, x * .1 + .15, 2.3, .35, '#5a4030') for x in range(-22, 23, 5)]
        v.box(-1.6, 2.55, -2.6, -.4, 2.7, -1.2, '#b08a4e'); [v.box(-1.5 + hs(q, 1) * 1.0, 2.7, -2.5 + hs(q, 2) * 1.2, -1.3 + hs(q, 1) * 1.0, 2.8, -2.3 + hs(q, 2) * 1.2, '#b8402c') for q in range(24)]; v.box(1.4, 2.55, -2.8, 1.8, 3.4, -2.4, TAS('#8f6a55', 3, 4, 2))   # damda biber kurutma
    kapi(v, .1, .9, 1.6, 0, ('#4f7288', '#5a7a52', '#7a4a34')[s]); cam(v, -1.9, .9, 0, .7, .7, kep=('#4f7288', '#5a7a52', None)[s], cer='#6a4c36'); cam(v, 1.2, .9, 0, .7, .7, kep=('#4f7288', '#5a7a52', None)[s], cer='#6a4c36')
    for t, a in ((W, 1), (-W, -1)): cam(v, -2.1, .9, t, .7, .7, 'x', None, '#6a4c36', ac=a)
    if s != 2:      # asma çardağı
        for x in (-2.2, 2.1): v.box(x, 0, 1.5, x + .12, 2.1, 1.62, '#5a4030')
        for q in range(-5, 6): v.box(q * .42, 2.05, 0, q * .42 + .08, 2.13, 1.7, '#6a4c36')
        for q in range(110): x, z = (hs(q, 1, s) - .5) * 4.8, hs(q, 2, s) * 1.7; v.box(x, 2.05 - .3 * (hs(q, 3, s) > .85), z, x + .3, 2.25, z + .3, ('#4c6a34', '#5c7a3c', '#3f5a2c')[q % 3] if hs(q, 4) < .93 else '#5a3a62')
    for q in range(5):
        for r in range(4 - q // 2): v.box(-2.35 + r * .22 + (q % 2) * .1, q * .16, .1, -2.17 + r * .22 + (q % 2) * .1, .15 + q * .16, .7, ('#7a5a3c', '#8f6c48')[(q + r) % 2])
    doldur(v); return v


def dukkan(s=0):
    """çarşı dükkânı: dar, iki katlı, ahşap kepenk, tente, tabela"""
    v, L = Voxel(.1), Voxel(.1); W, D = 1.8, 3.8; ad = ('BERBER', 'BAKKAL', 'NALBUR', 'KASAP', 'SAATÇİ', 'HELVA')[s]; c = ('#8fb0a8', '#d8bc84', '#b5846a', '#dcd6c4', '#94a4b4', '#c98a74')[s]; t = ('#3f6f8a', '#a83a30', '#4f6a3c', '#a83a30', '#3a4a6a', '#c08a2c')[s]; ah = '#54392a'
    v.box(-W, 0, -D, W, 4.0, 0, siva(c, ('#96584a', '#84493c'), s + 40, .08)); v.box(-W - .05, 2.0, -D, W + .05, 2.12, .1, ah)
    cati(v, -W, W, -D, 0, 4.0, .8, ('#9a5138', '#8a4a36')[s % 2], s, .3)
    kp = s in (2, 4); v.box(-1.5, .0, 0, 1.5, 1.8, .06, ah); v.box(-1.4, .5, .02, .5, 1.7, .1, (lambda i, j, k: hexc('#7d8488') * (.75 if j % 2 else 1)) if kp else (lambda i, j, k: '#10161a' if hs(i // 2, j // 2, 3, s) > .8 else ('#7f9fa8' if (i + j) % 8 < 2 else '#3a4c52'))); v.box(-1.45, .1, .03, .55, .5, .1, ONB('#6a4a34', s)); kapi(v, 1.0, .75, 1.6, .04, ('#7a3a2c', '#3f5a4a', '#5a4030')[s % 3])
    for i in range(9): v.box(-W, 2.0 - i * .04, .06 + i * .12, W, 2.09 - i * .04, .18 + i * .12, lambda i2, j, k: hexc(t if (i2 // 4) % 2 else '#e8dfc8') * (.88 + .12 * hs(i2 // 4, 1, k // 4)) if not (hs(i2 // 3, 5, k // 3, s) > .95) else None)
    v.box(-1.6, 2.15, .02, 1.6, 2.7, .12, '#2e231b' if s % 2 else '#223038'); yazi(L, ad, 0, 2.18, .12, '#ffe0a0', .1)
    for x in (-1.35, .65): cam(v, x, 3.0, 0, .7, .75, kep=None, cer=ah, kirik=s in (3, 5))
    for tt, a in ((W, 1), (-W, -1)): cam(v, -2.4, 2.9, tt, .6, .8, 'x', None, ah, ac=a)
    if s == 0: [v.box(1.62, .9 + q * .1, .15, 1.76, 1.0 + q * .1, .29, ('#c8302c', '#eef0ea', '#2f5f96')[q // 2 % 3]) for q in range(8)]
    if s == 1:
        for x in (-1.4, -.8, -.2): v.box(x, 0, .3, x + .5, .4, .8, '#8a6742'); v.box(x + .05, .35, .35, x + .45, .5, .75, ('#b8402c', '#d8a030', '#5c8a3c')[int((x + 1.4) / .6 + .1)])
    if s == 2: v.line((-1.5, 0, .5), (-1.3, 1.4, .1), '#7a5a3c'); v.box(-1.2, 0, .3, -.7, .5, .8, PAS('#7d8488', 4, .3))
    doldur(v); return v, L


def han():
    """Taş Han: kemerli kapı, iki kat, sıra sıra taş kemer; halkın sığınağı"""
    v, L = Voxel(.1), Voxel(.1); W, D = 6.0, 6.6; T = TAS('#b3a281', 5, 7, 4); T2 = TAS('#9d8c6c', 6, 7, 4); v.box(-W, 0, -D, W, 4.8, 0, T); v.erase(-W + 1.8, 3.4, -D + 1.8, W - 1.8, 4.9, -1.8); v.box(-W + 1.8, 3.2, -D + 1.8, W - 1.8, 3.4, -1.8, '#2a231c'); v.box(-W - .1, 2.35, -D - .1, W + .1, 2.5, .1, '#ab9e80')
    for a, b, z0, z1 in ((-W, W, -1.8, 0), (-W, W, -D, -D + 1.8), (-W, -W + 1.8, -D, 0), (W - 1.8, W, -D, 0)):
        for q in range(8): u = q * .11; v.box(a - .2 + (u if b - a > 3 else u), 4.8 + q * .1, z0 - .2 + u, b + .2 - u, 4.9 + q * .1, z1 + .2 - u, KR(q, '#94563f'))
    # taç kapı
    v.box(-1.7, 0, 0, 1.7, 5.2, .5, TAS('#a89c7e', 9, 6, 4)); v.box(-1.8, 5.2, -.2, 1.8, 5.45, .6, '#b3a88c')
    for j in range(36):
        w = 1.0 if j < 24 else math.sqrt(max(0, 1 - ((j - 24) / 12) ** 2)); v.box(-w - .15, j * .1, .5, w + .15, j * .1 + .1, .56, '#8d3a32' if (j // 3) % 2 else '#b3a88c'); v.box(-w, j * .1, .42, w, j * .1 + .1, .58, lambda i, jj, k: hexc('#4a3424') * (.8 + .3 * hs(i // 2, 1, 2)) if jj < 23 else hexc('#1d1813'))
    for x in (-.8, -.3, .2, .7): [v.box(x, y, .58, x + .1, y + .1, .64, '#c9a24a') for y in (.5, 1.0, 1.5, 2.0)]
    v.box(-1.2, 4.2, .5, 1.2, 4.9, .6, '#2e231b'); yazi(L, 'TAŞ HAN', 0, 4.3, .6, '#ffd890', .1)
    for y, h0 in ((.5, 14), (2.9, 14)):
        for x in (-5.3, -3.9, -2.6, 2.0, 3.3, 4.7):
            for j in range(h0): w = .4 if j < h0 - 4 else .4 * math.sqrt(max(0, 1 - ((j - h0 + 4) / 4) ** 2)); v.box(x + .2 - w - .1, y + j * .1, 0, x + .2 + w + .1, y + .1 + j * .1, .05, '#b3a88c'); v.box(x + .2 - w, y + j * .1, .01, x + .2 + w, y + .1 + j * .1, .07, '#e0a850' if y > 2 and x in (-3.9, 3.3) and j > 1 else '#22282a')
    for t, a in ((W, 1), (-W, -1)):
        for z in (-5.6, -4.1, -2.6, -1.1):
            for y in (.8, 3.0): cam(v, z, y, t, .6, 1.0, 'x', None, '#b3a88c', ac=a)
    for x in (-5.5, 5.1): v.box(x, 0, .1, x + .5, 1.1, .5, T2)
    v.box(2.3, 0, .2, 4.9, .45, .7, ONB('#7a5a3c', 3)); L.box(-1.6, 2.6, .56, -1.35, 3.0, .75, '#ffcf80'); L.box(1.35, 2.6, .56, 1.6, 3.0, .75, '#ffcf80'); doldur(v); return v, L


def cami():
    """eski cami: taş gövde, tek kurşun kubbe, tuğla minare"""
    v, L = Voxel(.1), Voxel(.1); T = TAS('#b8aa8c', 11, 7, 4); v.box(-3.0, 0, -6.4, 3.0, 3.8, -.9, T); v.box(-3.15, 3.8, -6.55, 3.15, 3.95, -.75, '#b0a588'); silindir(v, 0, -3.65, 3.9, 4.6, 2.6, T); silindir(v, 0, -3.65, 4.6, 4.75, 2.75, '#b0a588'); kubbe(v, 0, -3.65, 4.75, 2.6, '#7f8c90', 10, .8); v.box(-.05, 6.7, -3.7, .05, 7.6, -3.6, '#c9a24a'); v.box(-.15, 7.1, -3.75, .15, 7.3, -3.55, '#c9a24a')
    for x in (-3.0, -1.1, .9, 2.8): v.box(x, .2, .7, x + .2, 2.3, .9, '#b0a588')                                 # son cemaat yeri
    v.box(-3.1, 0, -.9, 3.1, .2, 1.1, BT('#a09880')); v.box(-3.2, 2.3, -.9, 3.2, 2.6, 1.1, T)
    for x in (-2.0, 0, 2.0): kubbe(v, x, .05, 2.6, .85, '#7f8c90', 6, .7)
    for j in range(22): w = .7 if j < 15 else .7 * math.sqrt(max(0, 1 - ((j - 15) / 7) ** 2)); v.box(-w - .15, .2 + j * .1, -.9, w + .15, .3 + j * .1, -.8, '#2f7f86' if j % 4 < 2 else '#d8ccaa'); v.box(-w + .1, .2 + j * .1, -.88, w - .1, .3 + j * .1, -.78, '#4a3424')
    for x in (-2.4, 1.7): cam(v, x, .9, -.9, .7, 1.1, kep=None, cer='#b0a588')
    for t, a in ((3.0, 1), (-3.0, -1)):
        for z in (-5.6, -4.2, -2.8): cam(v, z, .9, t, .7, 1.1, 'x', None, '#b0a588', ac=a); cam(v, z, 2.6, t, .6, .7, 'x', None, '#b0a588', ac=a)
    TG = lambda i, j, k: hexc('#a35a3f' if (j // 2 + (i + k) // 3) % 2 else '#8d4a34') * (.85 + .2 * hs(i // 2, j // 2, k // 2)) if (j % 24) > 3 else hexc('#2f7f86') * (.8 + .3 * hs(i, j, k))
    v.box(3.0, 0, -2.6, 4.6, 2.6, -1.0, T); silindir(v, 3.8, -1.8, 2.6, 7.6, .55, TG); silindir(v, 3.8, -1.8, 7.4, 7.6, .85, '#b8aa8c'); silindir(v, 3.8, -1.8, 7.6, 8.1, .95, lambda i, j, k: '#b0a588' if (i + k) % 2 else '#a89a7c'); silindir(v, 3.8, -1.8, 8.1, 9.4, .42, TG)
    for q in range(16): silindir(v, 3.8, -1.8, 9.4 + q * .1, 9.5 + q * .1, .55 - q * .033, '#6f7c80')
    v.box(3.75, 11.0, -1.85, 3.85, 11.5, -1.75, '#c9a24a'); L.box(-.15, 1.9, -.75, .15, 2.2, -.55, '#ffcf80'); doldur(v); return v, L


def hamam():
    v = Voxel(.1); T = TAS('#a8967a', 14, 6, 4); v.box(-3.4, 0, -5.0, 3.4, 2.4, 0, T); v.box(-3.5, 2.4, -5.1, 3.5, 2.55, .1, '#a89c7e'); kubbe(v, -1.5, -2.0, 2.5, 1.6, '#9a7a68', 6, .85); kubbe(v, 1.9, -1.6, 2.5, 1.0, '#9a7a68', 6, .85); kubbe(v, 1.9, -3.7, 2.5, 1.0, '#9a7a68', 6, .85); kubbe(v, -1.7, -4.2, 2.5, .7, '#9a7a68', 6, .85)
    for q in range(12): a = q * .524; v.box(-1.5 + math.cos(a) * .9 - .05, 3.55, -2.0 + math.sin(a) * .9 - .05, -1.5 + math.cos(a) * .9 + .1, 3.72, -2.0 + math.sin(a) * .9 + .1, '#6fa8b0')
    for j in range(20): w = .6 if j < 14 else .6 * math.sqrt(max(0, 1 - ((j - 14) / 6) ** 2)); v.box(-1.5 - w - .12, j * .1, 0, -1.5 + w + .12, j * .1 + .1, .1, '#a89c7e'); v.box(-1.5 - w, j * .1, .02, -1.5 + w, j * .1 + .1, .12, '#4a3424')
    for x in (.6, 2.2): cam(v, x, 1.2, 0, .5, .6, kep=None, cer='#a89c7e')
    v.box(2.6, 2.4, -4.8, 3.2, 4.6, -4.2, TAS('#8f6a55', 3, 4, 2)); doldur(v); return v


def saat():
    """meydanın saat kulesi: kesme taş, dört yüzlü saat, sivri külah"""
    v, L = Voxel(.1), Voxel(.1); T = TAS('#c0ae88', 21, 6, 4); v.box(-1.7, 0, -1.7, 1.7, .3, 1.7, BT('#8f8672')); v.box(-1.4, .3, -1.4, 1.4, .6, 1.4, BT('#9f967f')); v.box(-1.0, .6, -1.0, 1.0, 3.6, 1.0, T); v.box(-1.15, 3.6, -1.15, 1.15, 3.8, 1.15, '#b3a88c'); v.box(-.85, 3.8, -.85, .85, 6.4, .85, T); v.box(-1.05, 6.4, -1.05, 1.05, 6.6, 1.05, '#b3a88c')
    for a in range(-6, 7):
        for b in range(-6, 7):
            r = a * a + b * b
            if r <= 38: c = '#3a2a20' if r > 28 or (a == 0 and 0 <= b < 5) or (b == 0 and 0 >= a > -4) else '#efe6cc'; v.box(a * .1, 5.4 + b * .1, .85, a * .1 + .1, 5.5 + b * .1, .92, c); v.box(.85, 5.4 + b * .1, a * .1, .92, 5.5 + b * .1, a * .1 + .1, c); v.box(-.92, 5.4 + b * .1, a * .1, -.85, 5.5 + b * .1, a * .1 + .1, c)
    for x in (-.85, .65):
        for z in (-.85, .65): v.box(x, 6.6, z, x + .2, 7.6, z + .2, '#b3a88c')
    v.box(-.3, 6.8, -.3, .3, 7.3, .3, '#a8812e'); v.box(-1.0, 7.6, -1.0, 1.0, 7.75, 1.0, '#b3a88c')
    for q in range(16): u = .95 - q * .058; v.box(-u, 7.75 + q * .1, -u, u, 7.85 + q * .1, u, KR(3, '#7d4a3c'))
    v.box(-.05, 9.3, -.05, .05, 10.0, .05, '#c9a24a')
    for j in range(17): w = .45 if j < 12 else .45 * math.sqrt(max(0, 1 - ((j - 12) / 5) ** 2)); v.box(-w - .1, .6 + j * .1, 1.0, w + .1, .7 + j * .1, 1.06, '#b3a88c'); v.box(-w, .6 + j * .1, 1.01, w, .7 + j * .1, 1.08, '#4a3424')
    L.box(-.1, 5.9, .92, .1, 6.0, .95, '#ffe8b0'); doldur(v); return v, L


def blok(s=0):
    """lojman bloğu: dört kat, balkonlar, çatıda güneş ısıtıcılar"""
    v = Voxel(.1); W, D = 3.6, 4.2; c = ('#c8b896', '#a9b6ae', '#c79c86')[s]; b = ('#a8603c', '#5f7a86', '#e0d2b4')[s]; v.box(-W, 0, -D, W, 6.6, 0, lek(c, s + 50)); v.box(-W, 0, -D - .02, W, .5, .04, BT('#8a857a')); v.box(-W - .15, 6.6, -D - .15, W + .15, 6.8, .15, '#b8b0a0')
    for n in range(4):
        y = .4 + n * 1.6; v.box(-W - .02, y + 1.32, -D - .02, W + .02, y + 1.46, .05, b)
        for x in (-3.0, -.35, 2.2):
            if n or x != -.35: cam(v, x, y + .4, 0, .75, .8, kep=None, cer='#e8e4d8', kirik=hs(n, int(x * 10), 3, s) > .75)
        if n:
            for x in (-2.0, .7):
                v.box(x, y - .1, 0, x + 1.35, y, .8, BT('#b8b0a0')); v.box(x, y, .7, x + 1.35, y + .5, .8, b); v.box(x, y, 0, x + .08, y + .5, .8, b); v.box(x + 1.27, y, 0, x + 1.35, y + .5, .8, b); v.box(x + .35, y, 0, x + 1.0, y + 1.15, .05, '#2b383e')
                if hs(n, int(x * 10), 7, s) > .45: [v.box(x + .1 + q * .28, y + .45, .82, x + .32 + q * .28, y + .85, .88, ('#c8d8dc', '#b8402c', '#e8dfb0', '#5f86a0')[int(hs(q, n, int(x * 10), s) * 4)]) for q in range(4)]
        for t, a in ((W, 1), (-W, -1)):
            for z in (-3.5, -1.8): cam(v, z, y + .4, t, .75, .8, 'x', None, '#e8e4d8', ac=a)
    v.box(-.8, 0, 0, .8, 2.0, .25, BT('#9a9284')); kapi(v, 0, .9, 1.7, .25, '#3f4a50')
    for x, z in ((-2.4, -1.2), (.2, -1.6), (2.0, -1.2), (-1.0, -3.2)):       # güneş ısıtıcı
        for q in range(9): v.box(x - .55, 6.85 + q * .08, z + .4 - q * .09, x + .55, 6.95 + q * .08, z + .5 - q * .09, lambda i, j, k: '#1c2c3a' if i % 3 else '#3c5a70')
        v.box(x - .65, 7.55, z - .55, x + .65, 7.9, z - .2, '#c8ccc8')
    doldur(v); return v


def su_kulesi():
    v = Voxel(.1)
    for a in (-1.1, .9):
        for b in (-1.1, .9): v.box(a, 0, b, a + .2, 5.0, b + .2, PAS('#7d8488', 2, .3))
    for y in (1.6, 3.4):
        for a in (-1.1, 1.0): v.box(a, y, -1.1, a + .1, y + .12, 1.1, '#5f6468'); v.box(-1.1, y, a, 1.1, y + .12, a + .1, '#5f6468')
    silindir(v, 0, 0, 5.0, 7.2, 1.6, PAS('#8fa4a8', 6, .35)); silindir(v, 0, 0, 5.9, 6.2, 1.63, '#a83a30'); silindir(v, 0, 0, 5.0, 5.12, 1.75, '#5f6468')
    for q in range(6): silindir(v, 0, 0, 7.2 + q * .1, 7.3 + q * .1, 1.6 - q * .25, '#7d8f93')
    [v.box(1.15, .2 + q * .3, -.2, 1.22, .27 + q * .3, .2, '#5f6468') for q in range(17)]; doldur(v); return v


def hal():
    """elma hali: çelik kolonlu açık sundurma, içi kasa kasa elma"""
    v, L = Voxel(.1), Voxel(.1); W, D = 5.6, 5.0; v.box(-W, 0, -D, W, .15, .6, BT('#9a968a', 3)); v.box(-W, .15, -D, W, 2.9, -D + .15, PAS('#8a7a5c', 7, .35))
    for x in (-W, -1.9, 1.7, W - .2):
        for z in (-D + .1, -.1): v.box(x, .15, z, x + .2, 3.0, z + .2, '#4f5a54')
    for i in range(int(W * 10) + 4): y = 3.0 + (W * 10 + 4 - i) * .016; [v.box(a, y, -D - .4, a + .1, y + .1, .7, lambda ii, j, k: hexc('#6f8074' if ii % 3 else '#55655a') * (1 if hs(ii // 4, 1, k // 5) < .85 else .75)) for a in (-i * .1 - .1, i * .1)]
    v.box(-2.6, 3.0, .7, 2.6, 3.65, .82, '#a83a30'); yazi(L, 'ELMA HALİ', 0, 3.1, .82, '#fff0c8', .1)
    for q, (x, z) in enumerate([(-5.2 + i * 1.15, -4.7) for i in range(9)] + [(a, b) for a in (-5.2, 4.3) for b in (-3.7, -2.6)]):
        h = 1 + int(hs(q, 3) * 4)
        for y in range(h): v.box(x, .15 + y * .4, z, x + .9, .5 + y * .4, z + .65, lambda i, j, k: hexc('#a5824f' if j % 4 else '#5f452c') * (.85 + .2 * hs(i // 3, j, k // 3)))
        v.box(x + .08, .05 + h * .4, z + .08, x + .82, .22 + h * .4, z + .57, lambda i, j, k: ('#b8302c', '#c8462c', '#8fa03c')[int(hs(i, j, k, q) * 2.4)])
    doldur(v); return v, L


def kepenk():
    """halin inmiş kepenkleri: ön ve yanlar"""
    v = Voxel(.1); W, D = 5.6, 5.0; f = lambda i, j, k: PAS('#7d8a80', 9, .3)(i, j, k) * (.74 if j % 3 == 0 else 1)
    v.box(-W, .1, .0, W, 2.95, .12, f); v.box(-W - .02, .1, -D, -W + .1, 2.95, .1, f); v.box(W - .1, .1, -D, W + .02, 2.95, .1, f)
    for x in (-1.95, 1.75): v.box(x, .1, .1, x + .22, 3.0, .2, '#3f4844')
    for x in (-3.8, 0, 3.6): v.box(x - .3, .25, .12, x + .3, .4, .22, '#2c3230')
    v.box(-.9, 1.1, .12, .9, 1.35, .26, '#8a6742'); v.box(-1.1, 1.0, .12, -.8, 1.5, .24, '#3a3f40'); v.box(.8, 1.0, .12, 1.1, 1.5, .24, '#3a3f40'); return v


def trafo():
    """trafo merkezi yönetim binası"""
    v, L = Voxel(.1), Voxel(.1); W, D = 3.8, 4.4; v.box(-W, 0, -D, W, 3.2, 0, lek('#b8b4a2', 61)); v.box(-W, 0, -D, W, .5, .03, '#6d7472'); v.box(-W - .15, 3.2, -D - .15, W + .15, 3.45, .2, '#8d8c82'); kapi(v, -1.6, 1.0, 1.9, 0, '#4a6a52')
    v.box(.2, .2, 0, 3.2, 2.0, .08, lambda i, j, k: hexc('#5f7470') * (.72 if j % 2 else 1)); v.box(-3.4, 1.2, 0, -2.5, 1.9, .06, '#e0a850'); v.box(-3.5, 1.1, 0, -2.4, 1.2, .1, '#8d8c82')
    for i in range(7): v.box(2.4 - (6 - i) * .1 * .9, 2.15 + i * .1, .02, 2.4 + (6 - i) * .1 * .9 + .1, 2.25 + i * .1, .1, '#e0b020')
    v.box(2.4, 2.25, .1, 2.5, 2.55, .14, '#1c1d1f'); v.box(-1.3, 2.3, .02, 1.2, 3.0, .1, '#24405a'); yazi(L, 'TRAFO', 0, 2.4, .1, '#ffe8a0', .1)
    for x in (-2.6, 0, 2.4): v.box(x, 3.45, -2.6, x + .5, 3.95, -2.1, '#7d8488'); v.box(x + .2, 3.95, -2.4, x + .3, 4.6, -2.3, '#8a4a34')
    for t, a in ((W, 1), (-W, -1)): cam(v, -3.2, 1.2, t, .9, .8, 'x', None, '#8d8c82', ac=a)
    L.box(-1.8, 2.1, .02, -1.4, 2.25, .2, '#ffe2a0'); doldur(v); return v, L


def kucuk():
    M = {}
    # büyük trafo kazanı: radyatörler, porselen başlıklar
    v = Voxel(.1); v.box(-1.4, 0, -1.0, 1.4, .25, 1.0, BT('#8f8b80')); v.box(-1.0, .25, -.6, 1.0, 1.9, .6, PAS('#6f8a7c', 5, .25)); [v.box(x * .1, .4, z, x * .1 + .1, 1.7, z + .3, '#5a7266') for x in range(-9, 10, 2) for z in (-.9, .6)]; v.box(-.8, 1.9, .2, .8, 2.3, .55, '#7d968a')
    for x in (-.7, 0, .6): [v.box(x - .1 - (q % 2) * .05, 1.9 + q * .12, -.4, x + .1 + (q % 2) * .05, 2.02 + q * .12, -.15, '#8a4a34') for q in range(8)]; v.box(x - .05, 2.85, -.33, x + .05, 3.1, -.23, '#b8bcb8')
    v.box(-.3, .9, .9, .3, 1.4, .95, '#e0b020'); M['ksKazan'] = v
    # ağaç elektrik direği, çift travers, fincanlar
    v = Voxel(.1); v.box(-.1, 0, -.1, .1, 6.4, .1, ONB('#6a4c36', 4)); [v.box(-.9, y, -.05, .9, y + .12, .05, '#5a4030') for y in (5.3, 5.9)]; [v.box(x, y + .12, -.05, x + .1, y + .32, .05, '#d8dcd8') for y in (5.3, 5.9) for x in (-.85, -.35, .25, .75)]; v.line((-.5, 5.3, 0), (0, 4.7, 0), '#5a4030'); M['ksDirek'] = v
    # yüksek gerilim direği
    v = Voxel(.1)
    for y in range(0, 100): w = 1.1 - min(y, 70) * .0125; [v.box(a * w - .05, y * .1, b * w - .05, a * w + .05, y * .1 + .1, b * w + .05, '#8d9698') for a in (-1, 1) for b in (-1, 1)]
    for q in range(0, 9): y = q * 1.05; w0, w1 = 1.1 - y * .125 if y < 7 else .22, 1.1 - min(y + 1.05, 7) * .125; [(v.line((-w0, y, b * w0), (w1, y + 1.0, b * w1), '#79828a'), v.line((b * w0, y, w0), (b * w1, y + 1.0, -w1), '#79828a')) for b in (-1, 1)]
    for y, w in ((7.2, 2.3), (8.6, 1.7)): v.box(-w, y, -.08, w, y + .15, .08, '#8d9698'); [v.box(x - .05, y - .5, -.05, x + .05, y, .05, '#8a4a34') for x in (-w + .1, w - .1)]
    M['ksPilon'] = v
    # mahalle ışık panosu: gri dolap, sarı şimşek, yandaki kol
    v, L = Voxel(.1), Voxel(.1); v.box(-.7, 0, -.35, .7, .2, .35, BT('#8f8b80')); v.box(-.6, .2, -.25, .6, 1.8, .25, PAS('#8a9890', 3, .2)); v.box(-.7, 1.8, -.35, .7, 1.95, .4, '#5f6a66'); v.box(-.5, .3, .25, -.03, 1.7, .3, '#a0aca4'); v.box(.03, .3, .25, .5, 1.7, .3, '#a0aca4'); v.box(-.45, 1.0, .3, -.1, 1.5, .33, '#e0b020')
    [v.box(-.3 + (q % 2) * .08, 1.05 + q * .1, .33, -.2 + (q % 2) * .08, 1.15 + q * .1, .35, '#1c1d1f') for q in range(4)]; v.box(.6, .8, -.1, .75, 1.3, .1, '#4a4f50'); v.box(.7, 1.2, -.05, .8, 1.7, .05, '#c8302c'); L.box(.15, 1.45, .3, .3, 1.6, .34, '#7dff9a'); M['ksPano'], M['ksPanoL'] = v, L
    # taş köprü korkuluğu (2 m) ve baba
    v = Voxel(.1); v.box(-1, 0, -.2, 1, .75, .2, TAS('#a99a7e', 8, 5, 4)); v.box(-1, .75, -.25, 1, .9, .25, '#a89c7e'); M['ksKorkuluk'] = v
    v = Voxel(.1); v.box(-.35, 0, -.35, .35, 1.3, .35, TAS('#a99a7e', 9, 5, 4)); v.box(-.42, 1.3, -.42, .42, 1.45, .42, '#a89c7e'); v.box(-.25, 1.45, -.25, .25, 1.7, .25, '#a89c7e'); M['ksBaba'] = v
    v = Voxel(.1); [v.box(x, 0, -.06, x + .12, 1.0, .06, ONB('#6a4c36', 2)) for x in (-1, -.05, .88)]; [v.box(-1, y, -.04, 1, y + .1, .04, ONB('#7a5a3c', 3)) for y in (.45, .85)]; M['ksTahtaKork'] = v
    # mahalle çeşmesi
    v = Voxel(.1); v.box(-1.1, 0, -.5, 1.1, 2.0, 0, TAS('#b8a888', 13, 5, 4)); v.box(-1.2, 2.0, -.6, 1.2, 2.2, .15, '#b3a88c'); [v.box(-.7 if j < 9 else -.7 * math.sqrt(1 - ((j - 9) / 6) ** 2), .5 + j * .1, 0, .7 if j < 9 else .7 * math.sqrt(1 - ((j - 9) / 6) ** 2), .6 + j * .1, .05, '#8d7f66') for j in range(15)]; v.box(-.05, .95, .05, .05, 1.05, .3, '#a8812e'); v.box(-1.0, 0, 0, 1.0, .5, .9, TAS('#a89878', 14, 5, 4)); v.erase(-.8, .3, .1, .8, .6, .7); v.box(-.8, .25, .1, .8, .4, .7, '#4a9ab0'); M['ksCesme'] = v
    # elma ağacı: yuvarlak taç, kırmızı elmalar; kavak: ince uzun; ceviz: geniş koyu taç
    def tac(v, f, y0, y1, ren, s):
        """dönel taç: f(y) yarıçap; kenarı pütürlü, yaprak kümeleri .4 m, üstü açık altı koyu"""
        for j in range(int(y0 / .2), int(y1 / .2)):
            y = j * .2; R = f(y); n = int(R / .2) + 2
            for a in range(-n, n + 1):
                for b in range(-n, n + 1):
                    r = math.hypot(a, b) * .2; k = hs(a // 2, j // 2, b // 2, s); e = R * (.80 + .34 * k)
                    if r > e or r < R - .75 and f(y + .4) > r + .35: continue
                    c = hexc(ren[int(hs(a // 2 + 7, j // 2, b // 2 + 3, s) * len(ren))]) * (.70 + .34 * (y - y0) / (y1 - y0) + .10 * hs(a, j, b, s)); v.v[(a, j, b)] = c
    elp = lambda cy, R, H: (lambda y: R * math.sqrt(max(0, 1 - ((y - cy) / H) ** 2)))
    for n in range(2):
        v = Voxel(.2); v.box(-.2, 0, -.2, .2, 1.4, .2, ONB('#6a5240', n)); v.line((0, 1.0, 0), (.7, 1.8, .3), '#6a5240'); v.line((0, 1.0, 0), (-.7, 1.7, -.3), '#6a5240'); f = elp(2.2, 1.35 + n * .15, 1.0); tac(v, f, 1.3, 3.2, ('#557836', '#638840', '#4a6c30', '#6c9046'), n + 5)
        for q in range(24):
            a, u = hs(q, 1, n + 60) * 6.283, hs(q, 2, n + 60) * 1.5 - .8; R = f(2.2 + u * .9) * 1.02; x, y, z = math.cos(a) * R, 2.2 + u * .9, math.sin(a) * R; v.put(x, y, z, '#b8302a' if q % 5 else '#c8a040')
        [v.put((hs(q, 7, n) - .5) * 2.4, .05, (hs(q, 8, n) - .5) * 2.4, '#a8362a') for q in range(4)]; M['ksElma%d' % n] = v
        v = Voxel(.2); v.box(-.2, 0, -.2, .2, 1.4, .2, ONB('#9a917c', n)); H = 6.4 + n; tac(v, lambda y: .82 * math.sin(min(1, (y - .7) / H * 1.02 + .02) * math.pi) ** .55 if .7 < y < .7 + H * .96 else 0, 1.0, .7 + H, ('#66803a', '#728c40', '#5a7434', '#82903e'), n * 9 + 2); M['ksKavak%d' % n] = v
    v = Voxel(.2); v.box(-.2, 0, -.2, .2, 2.4, .2, ONB('#5f4a3a', 7)); [v.line((0, 1.4, 0), (x, 2.6, z), '#5f4a3a') for x, z in ((1, .4), (-1, .2), (.2, -1), (0, .9))]; tac(v, elp(3.4, 2.3, 1.5), 2.0, 5.0, ('#46642c', '#527434', '#3c5626', '#5f7a38'), 31); M['ksCeviz'] = v
    v = Voxel(.1); [v.box(-.9 + (q % 3) * .62, (q // 3) * .4, -.3 + .05 * (q % 2), -.35 + (q % 3) * .62, .35 + (q // 3) * .4, .25, lambda i, j, k: hexc('#a5824f' if j % 4 else '#5f452c') * (.85 + .2 * hs(i // 3, j, k // 3))) for q in range(5)]; [v.box(-.85 + q * .62, .72 if q < 2 else .3, -.22, -.4 + q * .62, .85 if q < 2 else .42, .2, lambda i, j, k: ('#b8302c', '#c8462c', '#8fa03c')[int(hs(i, j, k) * 2.4)]) for q in range(3)]; M['ksKasa'] = v
    v = Voxel(.1); [v.box(-1, y * .2, -.2 + .05 * (y % 2), 1, y * .2 + .2, .2 - .05 * (y % 2), lambda i, j, k: hexc('#9a8c74') * (.7 + .4 * hs(i // 3, j // 2, k // 2)) if hs(i // 3, j // 2, 1) > .06 else None) for y in range(5)]; M['ksTasDuvar'] = v
    v = Voxel(.1); [v.box(x, 0, -.04, x + .08, 1.9, .04, '#6d7472') for x in (-1, .92)]; [v.box(-1, y, -.03, 1, y + .06, .03, '#6d7472') for y in (.1, 1.8)]; [v.box(-1 + q * .1, .1 + r * .1, -.02, -.94 + q * .1, .16 + r * .1, .02, '#7d8785') for q in range(20) for r in range(18) if (q + r) % 2 == 0]; [v.box(-1 + q * .3, 1.95, -.1 + .1 * (q % 2), -.75 + q * .3, 2.05, .1, '#4f5456') for q in range(7)]; M['ksTel'] = v
    v = Voxel(.1); [v.box(x, 0, -.1, x + .2, 1.1, .1, '#5a4030') for x in (-1.6, 1.4)]; [v.box(-1.8, y, -.12 + .06 * q, 1.8, y + .22, .05 + .06 * q, ONB(('#7a5a3c', '#8a6846', '#6a4c36')[q], q)) for q, y in enumerate((.15, .5, .85))]; v.box(-1.3, 0, .2, -.5, .5, .8, '#8f8468'); v.box(-.4, 0, .2, .4, .5, .8, '#9a8e70'); v.box(-.9, .5, .25, -.1, .95, .75, '#8f8468'); v.line((-1.2, 0, -.7), (-1.0, 1.0, 0), '#5a4030', 2); v.line((1.2, 0, -.7), (1.0, 1.0, 0), '#5a4030', 2); M['ksBarikat'] = v
    # saha kalesi, salıncak, kaydırak
    v = Voxel(.1); [v.box(x, 0, 0, x + .1, 1.8, .1, '#e4e4de') for x in (-1.5, 1.4)]; v.box(-1.5, 1.7, 0, 1.5, 1.8, .1, '#e4e4de'); [v.box(-1.4 + q * .4, .1, -.5, -1.3 + q * .4, 1.7, -.4, '#8f9692') for q in range(8)]; [v.box(-1.5, .3 + y * .4, -.5, 1.5, .4 + y * .4, -.4, '#8f9692') for y in range(4)]; [v.box(x, 1.7, -.5, x + .1, 1.8, 0, '#e4e4de') for x in (-1.5, 1.4)]; M['ksKale'] = v
    v = Voxel(.1); [v.line((x, 0, z), (x, 2.1, 0), '#a83a30') for x in (-1.5, 1.4) for z in (-.7, .7)]; v.box(-1.5, 2.1, 0, 1.5, 2.2, .1, '#a83a30'); [v.box(x + a, .6, .02, x + a + .05, 2.1, .06, '#4a4f50') for x in (-.9, .4) for a in (0, .45)]; v.box(-.9, .5, -.1, -.4, .6, .15, '#2f5f86'); v.box(.4, .5, -.1, .9, .6, .15, '#e0b020'); M['ksSalincak'] = v
    v = Voxel(.1); [v.box(-.3, 1.5 - q * .1, .1 + q * .13, .3, 1.6 - q * .1, .25 + q * .13, '#e0b020') for q in range(15)]; [v.box(x, 0, -.5, x + .08, 2.1, -.42, '#2f5f86') for x in (-.35, .3)]; v.box(-.35, 1.5, -.5, .35, 1.6, .15, '#2f5f86'); [v.box(-.3, .2 + q * .28, -.55, .3, .26 + q * .28, -.5, '#8d9296') for q in range(5)]; M['ksKaydirak'] = v
    # küçük mezar taşı kümesi
    v = Voxel(.1); [(v.box(x - .5, 0, z - .8, x + .5, .25, z + .8, TAS('#b0a894', q, 5, 3)), v.box(x - .3, 0, z - .8, x + .3, 1.0 + .3 * hs(q, 1), z - .65, '#cfc8b4'), v.box(x - .35, .25, z - .5, x + .35, .32, z + .7, '#5a7a3c')) for q, (x, z) in enumerate(((-1.6, 0), (0, .2), (1.6, -.1)))]; M['ksMezar'] = v
    return M


if __name__ == '__main__':
    M = kucuk(); AD = kucukler(); M.update({k: AD[k] for k in ('adMasa', 'adSemsiye0', 'adSemsiye1', 'adBank', 'adKonteyner', 'adBisiklet', 'adLamba', 'adLambaL', 'adKaya0', 'adKaya1', 'adKasa')}); R = {'ksKonak%d' % s: konak(s, ('#ece2cc', '#d9c08e', '#c9d0c4')[s], ah=('#5a4030', '#4a3428', '#6a4a36')[s]) for s in range(3)}; R['ksKonakY'] = konak(4, '#a89a84', '#857a68', '#33271f', True)
    R.update({'ksBag%d' % s: toprak_ev(s) for s in range(3)}); R.update({'ksBlok%d' % s: blok(s) for s in range(3)}); R.update(ksHamam=hamam(), ksSuKulesi=su_kulesi(), ksKepenk=kepenk()); M.update(R)
    for ad, r in [('ksDukkan%d' % s, dukkan(s)) for s in range(6)] + [('ksHan', han()), ('ksCami', cami()), ('ksSaat', saat()), ('ksHal', hal()), ('ksTrafo', trafo())]: M[ad], M[ad + 'L'] = r
    yaz_glb({k: m for k, m in M.items() if m.v}, sys.argv[1])
