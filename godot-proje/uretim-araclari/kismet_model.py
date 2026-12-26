#!/usr/bin/env python3
"""Dünya olayları: paraşütlü yardım sandığı, eskicinin el arabası, define yeri -> varliklar/kismet.glb
Kullanım: python3 kismet_model.py /tmp/ks.glb && python3 nesne_hafiflet.py 14 /tmp/ks.glb ../varliklar/kismet.glb"""
import sys, math
from voxel_modeller import Voxel, hs, hexc, yaz_glb

HAKI = ('#5d6438', '#6a7241', '#525931'); AHSAP = ('#8b6844', '#7a5a39', '#99754e', '#6c4e31'); DEMIR = ('#6b6f70', '#5a5e60', '#7c8082')
TOPRAK = ('#6b5136', '#7a5e40', '#5c452e', '#4d3a27')


def sec(L, a):
    return hexc(L[min(int(a * len(L)), len(L) - 1)])


def sandik(acik):
    v = Voxel(.05)
    B = lambda i, j, k: sec(HAKI, hs(i // 5, j // 3, k // 5)) * (.94 + .1 * hs(i, j, k))
    v.box(-.6, .1, -.45, .6, .75, .45, B)
    for x in (-.6, -.05, .5): v.box(x, .1, -.5, x + .1, .8, .5, lambda i, j, k: sec(DEMIR, hs(i, j // 3, k // 3)))          # çember
    for z in (-.35, .25): v.box(-.6, 0, z, .6, .1, z + .1, lambda i, j, k: sec(AHSAP, hs(i // 6, 2, k)))                      # kızak
    for s in (-1, 1):                                                                                                          # beyaz daire, kırmızı üçgen (Ana Merkez)
        for i in range(-5, 6):
            for j in range(-5, 6):
                d = math.hypot(i, j)
                if d < 5.3: v.put(.28 + i * .05, .43 + j * .05, s * .46, '#a8322a' if j > -3 and abs(i) < (3 - j) * .55 + .6 and j < 4 else '#e8dfc6', .03)
    if acik:
        v.erase(-.5, .55, -.35, .5, .85, .35)
        for i in range(-10, 10):
            for k in range(-7, 7): v.put(i * .05, .5, k * .05, sec(('#c9b58a', '#8d3b2f', '#6f8a4a', '#b9a06a', '#4d6a86'), hs(i // 4, 1, k // 4)), .04)
        for q in range(16):                                                                                                    # yana düşmüş kapak
            for i in range(-12, 12): v.put(i * .05, .05 + q * .04, -.55 - q * .022, B(i, q, 3))
    else:
        v.box(-.62, .75, -.47, .62, .87, .47, B)
        for x in (-.6, -.05, .5): v.box(x, .75, -.5, x + .1, .9, .5, lambda i, j, k: sec(DEMIR, hs(i, j, k // 3)))
        v.box(-.06, .6, .47, .08, .78, .54, '#c79a32')
        for x in (-.55, .5):
            for z in (-.42, .38): v.box(x, .87, z, x + .06, .98, z + .06, '#3a2c1f')
    return v


def parasut():
    v = Voxel(.1); R = 1.9
    for i in range(-20, 21):
        for k in range(-20, 21):
            x, z = i * .1, k * .1; d = math.hypot(x, z) / R
            if d < 1:
                y = 2.6 + 1.0 * math.sqrt(1 - d * d * .96); dil = int((math.atan2(z, x) + math.pi) / (2 * math.pi) * 12) % 12
                c = hexc('#d9762b' if dil % 2 else '#e8dfc6') * (.80 + .22 * (1 - d))
                v.put(x, y, z, c, .03)
                if d > .55: v.put(x, y - .1, z, c * .9, .03)
                if d > .90 and dil % 2: v.put(x, y - .2, z, c * .82, .03)
    for a in range(8):
        t = a * math.pi / 4
        v.line((R * .95 * math.cos(t), 2.6, R * .95 * math.sin(t)), (.5 * math.cos(t), .95, .4 * math.sin(t)), hexc('#cfc3a2'))
    return v


def parasut_yatik():
    """Yere inmiş, buruşmuş bez"""
    v = Voxel(.1)
    for i in range(-20, 21):
        for k in range(-13, 14):
            x, z = i * .1, k * .1; a = math.atan2(z / 1.2, x / 1.9); r = math.hypot(x / 1.9, z / 1.2); k0 = 1 + .12 * math.sin(a * 5 + 1) + .08 * math.sin(a * 9)
            if r < k0:
                dil = int((a + math.pi) / (2 * math.pi) * 12) % 12; h = max(0, .28 * abs(math.sin(a * 6 + r * 3)) * (1 - r * .6) + .10 * hs(i // 3, 2, k // 3))
                c = hexc('#d9762b' if dil % 2 else '#e8dfc6') * (.76 + .8 * h)
                for j in range(int(h / .1) + 1): v.put(x, j * .1, z, c, .03)
    return v


def araba():
    """Eskicinin el arabası: iki tekerlek, şemsiye, üstü eski püskü dolu"""
    v = Voxel(.05); A = lambda i, j, k: sec(AHSAP, hs(i // 9, j, k // 3)) * (.92 + .12 * hs(i, j, k))
    v.box(-.95, .55, -.5, .95, .65, .5, A)
    for z in (-.5, .45): v.box(-.95, .65, z, .95, .95, z + .05, A)
    v.box(-.95, .65, -.5, -.9, .95, .5, A)
    for z in (-.45, .4): v.box(.95, .60, z, 1.65, .68, z + .06, A)                                                          # kollar
    v.box(1.6, .60, -.45, 1.66, .68, .46, A); v.box(1.0, 0, -.05, 1.08, .6, .05, A)
    for z in (-.62, .56):                                                                                                     # tekerlek
        for i in range(-10, 11):
            for j in range(-10, 11):
                d = math.hypot(i, j) * .05
                if .38 < d < .50 or d < .09 or (d < .4 and (abs(i) < 1 or abs(j) < 1 or abs(abs(i) - abs(j)) < 1)):
                    v.box(-.2 + i * .05, .5 + j * .05, z, -.15 + i * .05, .55 + j * .05, z + .06, (lambda a, b, c, d=d: sec(DEMIR, hs(a, b, 1)) if d > .45 else hexc("#7c4a2a")))
    v.box(-.8, .65, -.4, -.25, 1.05, .1, lambda i, j, k: sec(('#a08256', '#8d7049', '#b19264'), hs(i // 4, j // 3, k // 4)))      # sandık
    v.box(-.75, 1.05, -.35, -.35, 1.25, .05, lambda i, j, k: hexc(('#b0483a', '#e0cf9f', '#4d6a86')[(j + i // 3) % 3]))             # katlı kilim
    for i in range(-5, 6):                                                                                                    # bakır kazan
        for k in range(-5, 6):
            d = math.hypot(i, k)
            for j in range(0, 7):
                if (4.0 < d + .25 * abs(j - 3) < 5.4) or (j == 0 and d < 5): v.put(.15 + i * .05, .67 + j * .05, -.12 + k * .05, sec(('#b06a34', '#c07a40', '#955527'), hs(i, j, k)), .04)
    v.box(.5, .65, -.35, .85, 1.0, -.05, '#3f4a52'); v.box(.55, .72, -.05, .8, .93, 0, '#8fb0b8')                              # eski televizyon
    v.box(-.7, .65, .2, .7, .75, .4, lambda i, j, k: hexc(('#4d6a86', '#7a3b34', '#6f8a4a')[(i // 5) % 3]))                     # dürülmüş bezler
    for q, (x, c) in enumerate(((.0, '#c9b58a'), (.2, '#8d3b2f'), (.42, '#5d6438'))): v.box(x, .75, .2, x + .14, .95 + .05 * q, .36, c)
    v.box(.2, .65, .3, .24, 1.35, .34, '#6b6f70'); v.box(.12, 1.30, .26, .32, 1.55, .40, '#e9c46a'); v.box(.16, 1.55, .29, .28, 1.62, .37, '#6b6f70')   # gemici feneri
    v.box(-.07, .65, -.03, -.01, 2.25, .03, '#5a4029')                                                                        # şemsiye
    for i in range(-22, 23):
        for k in range(-20, 21):
            x, z = i * .05, k * .05; d = math.hypot(x, z)
            if d < 1.05:
                dil = int((math.atan2(z, x) + math.pi) / (2 * math.pi) * 8) % 8
                if hs(i // 3, 7, k // 3) > .04: v.put(x - .04, 2.25 - .32 * d * d, z, hexc('#a8322a' if dil % 2 else '#e8dfc6') * (.85 + .15 * (1 - d)), .03)
    v.box(1.35, .3, .46, 1.40, .6, .50, '#cfc3a2'); v.box(1.30, .18, .43, 1.45, .32, .53, '#c79a32')                             # çan
    return v


def define_yeri():
    v = Voxel(.05)
    for i in range(-15, 16):
        for k in range(-13, 14):
            d = math.hypot(i / 15, k / 13)
            if d < 1 - .15 * hs(i // 3, 1, k // 3): v.box(i * .05, 0, k * .05, i * .05 + .05, .05 + .10 * max(0, .8 - d) + .04 * hs(i // 2, 3, k // 2), k * .05 + .05, lambda a, b, c: sec(TOPRAK, hs(a // 2, b, c // 2)))
    for s in (-1, 1):                                                                                                        # çarpı: iki eski tahta
        for q in range(-9, 10):
            for w in range(-1, 2): v.box(q * .04 - w * s * .035, .14, s * q * .04 + w * .035, q * .04 - w * s * .035 + .05, .22 + (.03 if s > 0 else 0), s * q * .04 + w * .035 + .05, lambda a, b, c: sec(('#b9a98a', '#a39271'), hs(a, 1, c)))
    return v


def cukur():
    v = Voxel(.05)
    for i in range(-19, 20):
        for k in range(-16, 17):
            d = math.hypot(i / 19, k / 16)
            if d < .62: v.box(i * .05, 0, k * .05, i * .05 + .05, .05, k * .05 + .05, lambda a, b, c: hexc('#33261a') * (.8 + .3 * hs(a // 2, 1, c // 2)))
            elif d < 1 - .12 * hs(i // 3, 1, k // 3):
                v.box(i * .05, 0, k * .05, i * .05 + .05, .08 + .26 * math.sin((d - .62) / .38 * math.pi) * (.6 + .5 * hs(i // 2, 4, k // 2)), k * .05 + .05, lambda a, b, c: sec(TOPRAK, hs(a // 2, b, c // 2)))
    v.box(-.35, .05, -.22, .35, .30, .22, lambda i, j, k: sec(AHSAP, hs(i // 5, j, k // 5))); v.erase(-.28, .20, -.15, .28, .4, .15)
    for i in range(-5, 6):
        for k in range(-3, 3): v.put(i * .05, .18, k * .05, sec(('#c79a32', '#e0c060', '#8d3b2f', '#6b6f70'), hs(i, 1, k)), .04)
    v.box(-.35, .30, -.30, .35, .52, -.24, lambda i, j, k: sec(AHSAP, hs(i // 5, j, 1)))
    for x in (-.36, .30): v.box(x, .05, -.23, x + .06, .32, .23, lambda i, j, k: sec(DEMIR, hs(i, j, k)))
    return v


def ucak_golge():
    """Yere vuran uçak gölgesi (tek kat)"""
    v = Voxel(.2)
    for i in range(-30, 31):
        for k in range(-34, 35):
            x, z = i * .2, k * .2
            if (abs(x) < .55 and -5 < z < 5.4) or (abs(z + .6) < .85 and abs(x) < 5.8) or (abs(z - 4.8) < .45 and abs(x) < 2.0) or (abs(x) < .3 and abs(z) < 5.8) or (abs(abs(x) - 2.3) < .35 and -2.4 < z < 0):
                v.v[(i, 0, k)] = hexc('#000000')
    return v


if __name__ == '__main__':
    yaz_glb({'hvSandik': sandik(False), 'hvSandikA': sandik(True), 'parasut': parasut(), 'parasutYer': parasut_yatik(), 'eskiAraba': araba(), 'define': define_yeri(), 'defineC': cukur(), 'ucakGolge': ucak_golge()}, sys.argv[1])
