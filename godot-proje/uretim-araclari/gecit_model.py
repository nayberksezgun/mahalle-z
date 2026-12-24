#!/usr/bin/env python3
"""Kurtbeli Geçidi (sürü bölümü) modelleri -> varliklar/gecit.glb. Kök: ortası, önü +z. Kullanım: python3 gecit_model.py <ham.glb>; sonra nesne_hafiflet.py 14"""
import sys, math
from voxel_modeller import hs, hexc, yaz_glb
from sehir_model import HARF
from bina_model import Voxel, lek, siva, yazi, pencere, kapi
from sualti2_model import PAS
BT = lambda s=0, c='#8f8d84': (lambda i, j, k: hexc(c) * (.80 + .12 * round(hs(i // 6, j // 4, k // 6, s) * 2) + (.05 if hs(i, j, k, s) > .8 else 0)) * (.72 if hs(i // 2, 3, k // 2, s) > .86 and j > 4 else 1) * (.8 if j < 3 else 1))
SK = lambda a='#d8b03a', b='#23282a', n=4: (lambda i, j, k: hexc(a if ((i + j) // n) % 2 else b) * (.86 + .14 * hs(i // 3, j // 3, k)))
DM = PAS('#6d757b', 4, .2)


def gise(s=0):
    """gişe kulübesi: betona oturmuş dar kabin, cam, şerit, kasa penceresi"""
    v, L = Voxel(.1), Voxel(.1); v.box(-.9, 0, -3.0, .9, .25, 3.0, BT(s)); v.box(-.9, 0, 2.6, .9, .9, 3.0, SK()); v.box(-.7, 0, 3.0, .7, .7, 3.2, SK('#b8402e', '#d8d2c0', 3))
    g = lek(('#c9c2ae', '#a9b4b4', '#c9b98a')[s % 3], s); v.box(-.7, .25, -1.3, .7, 2.5, 1.3, g); v.box(-.8, 2.5, -1.5, .8, 2.7, 1.5, PAS('#4f6f86', 3, .2)); v.box(-.6, .35, -1.2, .6, 2.4, 1.2, '#14191c')
    for z in (-1.0, .2):
        for x in (-.7, .6): v.box(x, 1.2, z, x + .1, 2.1, z + .8, lambda i, j, k: '#0f1518' if hs(j // 3, k // 3, s) > .55 else '#5f7f8a')
    v.box(-.5, 1.2, 1.2, .5, 2.1, 1.3, '#0f1518' if s % 2 else '#4f6a74'); v.box(-.6, .25, 1.28, .6, .32, 1.4, '#6d675a')
    (L if s != 1 else v).box(-.3, 2.7, 1.2, .3, 3.0, 1.35, '#ff5a3a' if s % 2 else '#7af0a0')
    v.box(.95, 0, .9, 1.05, 1.0, 1.0, DM); v.box(.95, .85, .9, 1.05 if s == 2 else 2.6, .95, 1.0, SK('#b8402e', '#e4dccb', 3))
    if s == 1: v.box(-.7, .5, 1.3, .7, .7, 1.36, '#6a1f1a'); v.box(-.2, .9, 1.3, .3, 1.1, 1.36, '#7a241e')
    return v, L


def kanopi():
    """gişelerin üstündeki çelik çatı: yarısı çökmüş, ışıklı yazı"""
    v, L = Voxel(.2), Voxel(.1); X = 10.4
    for x in (-10.2, -5.2, 0, 5.2, 10.0): v.box(x, 0, -.2, x + .3, 5.0, .2, DM)
    for z in (-1.4, 1.2): v.box(-X, 5.0, z, X, 5.4, z + .2, DM)
    for i in range(-26, 26): v.box(i * .4, 5.1, -1.2, i * .4 + .2, 5.3, 1.2, DM)
    for i in range(-13, 13):
        if hs(i, 1, 1) > .42 and not 2 < i < 8: v.box(i * .8, 5.4, -1.6, i * .8 + .8, 5.6, 1.6, PAS('#a9a48e', i, .25))
    v.box(-4.2, 5.2, 1.4, 4.2, 6.6, 1.6, '#24303a'); yazi(L, 'KURTBELİ', 0, 5.5, 1.62, '#ffd890', .2); return v, L


def istinat(s=0):
    """yol kenarı istinat duvarı, 4 m; üstü tel örgülü"""
    v = Voxel(.1); v.box(-2, 0, -.3, 2, 2.6, .3, BT(s, '#87857c')); v.box(-2, 2.6, -.4, 2, 2.8, .4, BT(s + 1, '#77756c'))
    for x in (-1.95, -.05): v.box(x, 0, .3, x + .1, 2.6, .36, '#5f5d56')
    for i in range(10): v.box(-1.9 + i * .4, .4 + hs(i, 2, s) * 1.8, .3, -1.7 + i * .4, .6 + hs(i, 2, s) * 1.8, .34, '#6a7a4a' if hs(i, 5, s) > .5 else '#6d6a60')
    for x in (-1.9, 0, 1.8): v.box(x, 2.8, -.05, x + .1, 4.2, .05, DM)
    for a in range(-20, 20):
        for b in range(14):
            if (a + b) % 4 == 0 or (a - b) % 4 == 0:
                if hs(a // 6, b // 5, s, 3) < .84: v.box(a * .1, 2.8 + b * .1, 0, a * .1 + .1, 2.9 + b * .1, .06, '#7d8488')
    v.box(-2, 4.15, -.06, 2, 4.25, .06, DM); return v


def jersey(s=0):
    v = Voxel(.1)
    for j in range(9): w = .35 if j < 2 else (.25 if j < 4 else .15); v.box(-1.0, j * .1, -w, 1.0, j * .1 + .1, w, BT(s, '#a19e92'))
    v.box(-.9, .45, .15, .9, .65, .27, SK('#b8402e', '#d8d2c0', 3) if s else BT(2)); return v


def gantri():
    """yola devrilmiş yön tabelası"""
    v = Voxel(.1); v.box(-5.2, 0, -.2, -4.9, 4.6, .2, DM); v.line((-5.0, 4.5, 0), (4.8, .5, .3), '#6d757b', 3); v.line((-5.0, 4.1, 0), (4.8, .2, .3), '#5d656b', 2)
    for i in range(-20, 25):
        y = 2.4 - i * .041
        for j in range(16):
            r = hexc('#e6e4d8') if j in (0, 15) or i in (-20, 24) or (hs(i // 3, j // 5, 7) > .62 and 4 < j % 8 < 7) else hexc('#2f6a4c') * (.85 + .2 * hs(i // 4, j // 3, 2))
            v.box(i * .1, y - .5 + j * .1, .3, i * .1 + .1, y - .4 + j * .1, .4, lambda *q, r=r: r)
    return v


def ustgecit():
    """çökmüş yaya üst geçidi: iki yanda merdiven ayağı, ortası düşmüş"""
    v = Voxel(.2)
    for s in (-1, 1):
        x = 10.6 * s; v.box(x - .4, 0, -.5, x + .4, 5.0, .5, BT(3)); a = min(x, x - 4.4 * s); v.box(a, 5.0, -1.0, a + 4.4, 5.4, 1.0, BT(4)); 
        for i in range(int(4.4 / .4)): q = a + i * .4; v.box(q, 5.4, -1.0, q + .2, 6.4, -.8, DM); v.box(q, 5.4, .8, q + .2, 6.4, 1.0, DM)
        v.box(a, 6.2, -1.0, a + 4.4, 6.4, -.8, DM); v.box(a, 6.2, .8, a + 4.4, 6.4, 1.0, DM)
        for i in range(4): v.line((x - 4.4 * s, 5.1, -.8 + i * .5), (x - (5.0 + hs(i, 1, 1)) * s, 4.6 - hs(i, 2, 1), -.8 + i * .5), '#7a4a34')
    for i in range(46): x, z = (hs(i, 1, 9) - .5) * 9, (hs(i, 2, 9) - .5) * 2.6; h = .2 + hs(i, 3, 9) * .9 * (1 - abs(x) / 6); v.box(x - .4, 0, z - .3, x + .4, h, z + .4, BT(i))
    v.box(-3.4, .4, -.9, .4, .8, .9, BT(7)); return v


def tir(s=0):
    """devrilmiş tır dorsesi: kapısı açık, içi boş (sığınak). Uzun ekseni x"""
    v = Voxel(.1); c = ('#9c4a3a', '#56788a')[s]; f = lambda i, j, k: hexc(c) * (.72 if (i // 2) % 2 else .92) * (.9 + .12 * hs(i // 5, j // 4, k // 4, s)) if hs(i // 5, j // 4, k // 5, 8) > .10 else hexc('#7a4a34')
    v.box(-4.4, .3, -1.3, 4.4, 2.9, 1.3, f); v.erase(-4.3, .5, -1.1, 4.4, 2.7, 1.1); v.box(-4.3, .4, -1.1, 4.4, .5, 1.1, PAS('#5a5046', 3)); v.erase(-1.4, .5, 1.0, 1.4, 2.6, 1.4)
    for x in (-1.6, 1.4): v.box(x, .3, 1.2, x + .2, 2.9, 1.4, DM)
    v.box(1.6, .5, 1.3, 2.9, 2.6, 1.4, f)
    for x in (-3.6, -2.7, 3.2): 
        for a in range(-4, 5):
            for b in range(-4, 5):
                if a * a + b * b <= 18: v.box(x + a * .1, .4 + b * .1, 1.3, x + a * .1 + .1, .5 + b * .1, 1.5, '#17181a' if a * a + b * b > 5 else '#8d9296')
    return v


def ambulans():
    v, L = Voxel(.1), Voxel(.1); g = lek('#dcd8c8', 5); v.box(-1.0, .4, -2.4, 1.0, 2.5, 1.0, g); v.box(-1.0, .4, 1.0, 1.0, 1.4, 2.4, g); v.box(-.95, 1.4, 1.0, .95, 2.2, 1.7, '#26343c'); v.box(-.95, 2.2, .9, .95, 2.4, 1.6, g)
    for x in (-1.05, .95): v.box(x, 1.1, -2.4, x + .1, 1.35, 1.6, '#b8402e'); v.box(x, 1.5, -1.0, x + .1, 2.2, -.8, '#b8402e'); v.box(x, 1.75, -1.25, x + .1, 1.95, -.55, '#b8402e')
    L.box(-.6, 2.5, .3, -.1, 2.75, .7, '#ff4a2a'); L.box(.1, 2.5, .3, .6, 2.75, .7, '#5a9aff'); v.erase(-.8, .6, -2.4, .8, 2.3, -1.6); v.box(-.8, .5, -2.4, .8, .6, -1.6, '#8a8f86'); v.box(-1.7, .5, -2.6, -1.0, 2.4, -2.5, g)
    for z in (-1.6, 1.5):
        for x in (-1.1, .9):
            for a in range(-4, 5):
                for b in range(-4, 5):
                    if a * a + b * b <= 16: v.box(x, .4 + a * .1, z + b * .1, x + .2, .5 + a * .1, z + b * .1 + .1, '#17181a')
    return v, L


def kule():
    """siren kulesi ve kumanda kulübesi: bölümün sonu"""
    v, L = Voxel(.1), Voxel(.1); v.box(-1.6, 0, -1.4, 1.6, 2.4, 1.2, siva('#b7ab8c', ('#8a4a3a', '#98584a'), 3)); v.box(-1.8, 2.4, -1.6, 1.8, 2.6, 1.5, PAS('#5a6468', 3)); v.erase(-.4, .1, 1.0, .5, 1.9, 1.3); v.box(-.4, .1, .9, .5, 1.9, 1.0, '#1a1f22'); v.box(.7, 1.1, 1.2, 1.4, 1.8, 1.28, '#4a626c')
    for a, b in ((-1.0, -1.0), (.8, -1.0), (-1.0, .6), (.8, .6)): v.box(a, 2.6, b, a + .2, 7.4, b + .2, DM)
    for q in range(4): y = 2.8 + q * 1.15; v.line((-1.0, y, .75), (.9, y + 1.1, .75), '#6d757b'); v.line((.9, y, .75), (-1.0, y + 1.1, .75), '#6d757b'); v.box(-1.0, y + 1.1, .6, 1.0, y + 1.2, .8, DM)
    v.box(-1.3, 7.4, -1.3, 1.3, 7.6, 1.1, PAS('#5a6468', 5))
    for s in (-1, 1):
        for q in range(6): r = .15 + q * .09; v.box(s * (.4 + q * .14) - .07, 8.1 - r, .1 - r, s * (.4 + q * .14) + .07, 8.1 + r, .1 + r, '#b8402e' if q % 2 else '#c8c0a4')
    v.box(-.1, 7.6, 0, .1, 9.0, .2, DM); L.box(-.2, 9.0, -.1, .2, 9.4, .3, '#ff3a20'); L.box(-1.2, 2.0, 1.5, -.8, 2.3, 1.62, '#ffd890'); return v, L


def tesis():
    """dinlenme tesisi: lokanta ve çay ocağı"""
    v, L = Voxel(.1), Voxel(.1); W, D, H = 5.6, 6.0, 3.0; v.box(-W, 0, -D, W, H, 0, siva('#c9b78e', ('#8a4a3a', '#98584a'), 6)); v.box(-W, H, -D, W, H + .3, 0, BT(4, '#8b877a'))
    for x in (-4.8, -2.7, 1.8, 3.8): pencere(v, x, .8, 1.5, 1.4, 0, 2 if x in (-2.7,) else (1 if x == 3.8 else 0))
    kapi(v, -.7, 1.4, 2.2, 0, '#7a4a30'); v.box(-W, 2.5, 0, W, 2.6, 1.6, lambda i, j, k: hexc('#b0413a' if (i // 5) % 2 else '#e6dfc8') * (.85 + .15 * hs(i // 5, 1, k // 4)))
    for x in (-W, W - .1): v.box(x, 0, 1.5, x + .1, 2.5, 1.6, DM)
    v.box(-4.6, H + .3, -.3, 4.6, H + 1.4, -.1, '#26343c'); yazi(L, 'DİNLENME', 0, H + .55, -.08, '#ffd890', .16)
    v.box(-4.4, H + .3, -4.4, -3.2, H + 1.0, -3.4, '#9aa0a2'); v.box(2.4, H + .3, -4.6, 2.9, H + 2.2, -4.1, BT(5)); return v, L


def lamba():
    v, L = Voxel(.1), Voxel(.1); v.box(-.2, 0, -.2, .2, .4, .2, BT(1)); v.box(-.1, .4, -.1, .1, 6.0, .1, DM)
    for s in (-1, 1): v.line((0, 5.9, 0), (1.5 * s, 6.3, 0), '#6d757b', 1); v.box(1.5 * s - .35, 6.2, -.15, 1.5 * s + .35, 6.4, .15, '#4a5256'); (L if s < 0 else v).box(1.5 * s - .3, 6.1, -.1, 1.5 * s + .3, 6.2, .1, '#ffe2a0' if s < 0 else '#2a2f30')
    return v, L


def kapi_tel():
    """geçidin ağzındaki tel kapı"""
    v, L = Voxel(.1), Voxel(.1)
    for x in (-2.6, 2.4): v.box(x, 0, -.1, x + .2, 3.2, .1, DM)
    for s in (0, 1):
        x0 = -2.4 + s * 2.4; v.box(x0, .1, -.05, x0 + 2.4, .2, .05, DM); v.box(x0, 2.8, -.05, x0 + 2.4, 2.9, .05, DM); v.box(x0, .1, -.05, x0 + .1, 2.9, .05, DM)
        for a in range(24):
            for b in range(27):
                if (a + b) % 4 == 0 or (a - b) % 4 == 0: v.box(x0 + a * .1, .2 + b * .1, 0, x0 + a * .1 + .1, .3 + b * .1, .06, '#868d90')
    v.box(-1.2, 1.2, .06, 1.2, 2.2, .14, '#c8b03a'); yazi(v, 'DUR', 0, 1.45, .14, '#8a2418', .1); L.box(2.4, 3.2, -.1, 2.6, 3.4, .1, '#ff5a3a'); return v, L


def jen():
    v, L = Voxel(.1), Voxel(.1); v.box(-.8, 0, -.5, .8, .15, .5, DM); v.box(-.7, .15, -.4, .3, .95, .4, PAS('#b8862e', 3, .25)); v.box(.3, .2, -.35, .7, .8, .35, PAS('#3f4a50', 2)); v.box(-.6, .95, -.2, .1, 1.1, .2, DM)
    for i in range(5): v.box(-.6 + i * .18, .35, .4, -.52 + i * .18, .8, .44, '#23282a')
    v.box(.45, .8, -.1, .6, 1.4, .05, '#5a4a40'); v.line((-.7, .3, .3), (-1.4, .1, .9), '#17181a'); L.box(.4, .6, .35, .6, .72, .42, '#7af0a0'); return v, L


def cay():
    '''çay ocağı: semaver, bardaklar, telsiz'''
    v, L = Voxel(.1), Voxel(.1); v.box(-.8, 0, -.4, .8, .8, .4, lambda i, j, k: hexc('#7a5232') * (.8 + .25 * hs(i // 6, j // 2, k // 3))); v.box(-.9, .8, -.45, .9, .9, .45, '#8f6a42')
    v.box(-.6, .9, -.2, -.2, 1.5, .2, '#c08a3a'); v.box(-.5, 1.5, -.1, -.3, 1.75, .1, '#a8742e'); v.box(-.65, 1.0, -.05, -.6, 1.2, .05, '#8a5c22')
    for x in (0, .15, .3): v.box(x, .9, .15, x + .08, 1.02, .23, '#9a3a22')
    v.box(.4, .9, -.2, .75, 1.25, .1, '#3d4a3c'); v.box(.68, 1.25, -.1, .72, 1.9, -.06, '#22262a'); L.box(.46, 1.12, .1, .54, 1.18, .13, '#ff6a3a'); return v, L


if __name__ == '__main__':
    M = {'gcIstinat0': istinat(0), 'gcIstinat1': istinat(3), 'gcJersey0': jersey(0), 'gcJersey1': jersey(1), 'gcGantri': gantri(), 'gcUst': ustgecit(), 'gcTir0': tir(0), 'gcTir1': tir(1)}
    for ad, r in (('gcGise0', gise(0)), ('gcGise1', gise(1)), ('gcGise2', gise(2)), ('gcKanopi', kanopi()), ('gcAmb', ambulans()), ('gcKule', kule()), ('gcTesis', tesis()), ('gcLamba', lamba()), ('gcKapi', kapi_tel()), ('gcJen', jen()), ('gcCay', cay())): M[ad], M[ad + 'L'] = r
    M = {k: m for k, m in M.items() if m.v}; yaz_glb(M, sys.argv[1])
