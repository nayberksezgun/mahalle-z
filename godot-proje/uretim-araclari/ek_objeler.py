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


def ucak():
    """Düşmüş küçük yolcu uçağı: gövde x ekseninde, kuyruk -x, kopuk uç +x. Yarısı toprağa gömülü."""
    v = Voxel(0.1)
    B, KIR, SER, CAM = '#aaa496', '#8a8478', '#8f3a30', '#20292e'
    def yuz(i, j, k, a, x):
        g = hs(i // 3, j // 2, k // 3 + 5)
        c = hexc(B) if g > .22 else hexc(KIR)
        if .02 < a < .30: c = hexc(SER) * (.92 + .16 * hs(i // 2, j, 3))                      # şerit
        if hs(i, j // 2, k + 9) > .965: c = PAS[1]
        yan = max(0.0, 1.0 - abs(x - 3.2) / 1.5) + max(0.0, 1.0 - abs(x - .4) / .7) * .8        # kopuk uç ve yırtık isli
        if hs(i // 2, j // 2, k // 2) < yan * .85: c = c * .28
        return c * (.93 + .1 * hs(i, j, k))
    for i in range(-32, 33):
        x = i * .1 + .05
        r = 1.15 if x > -1.4 else 1.15 - (-1.4 - x) * .36
        oy = .62 + max(0.0, -1.4 - x) * .20                                                     # kuyruk hafif yukarıda
        kes = 3.25 - .35 * hs(i, 1, 4)
        for j in range(0, 20):
            for k in range(-13, 14):
                y, z = j * .1 + .05 - oy, k * .1 + .05
                d = math.hypot(y, z)
                if d > r or x > kes: continue
                a = math.atan2(y, abs(z))
                if d > r - .13:
                    if x > 2.3 and hs(i // 2, j // 2, k // 2 + 3) < (x - 2.3) * .75: continue   # parçalanmış uç
                    if .15 < x < .75 and a > .9 and hs(i, j // 2, k) < .8: continue            # tavandaki yırtık
                    c = yuz(i, j, k, a, x)
                    if .34 < a < .62 and x > -1.5 and (i % 5) in (1, 2) and abs(z) > .6:         # pencereler
                        c = hexc(CAM) * (1.5 if hs(i // 5, k > 0, 2) > .6 else 1.0)
                    v.put(x - .05, j * .1, z - .05, c, .02)
                elif d > r - .22 and x > 1.6 and i % 4 == 0:
                    v.put(x - .05, j * .1, z - .05, '#5b5f5e')                                   # kaburgalar
                elif y < -.30 and x > -1.0:
                    v.put(x - .05, j * .1, z - .05, hexc('#4a4742') * (.8 + .3 * hs(i, 1, k)), .02)  # döşeme
    for kx in (1.5, 2.1, 2.7):                                                                  # koltuklar
        for z0 in (-.75, .35):
            v.box(kx, .40, z0, kx + .3, .60, z0 + .4, '#35506e'); v.box(kx, .60, z0, kx + .1, 1.0, z0 + .4, '#2d455f')
    # kuyruk
    for i in range(-34, -17):
        x = i * .1
        ust = 3.05 if x < -2.5 else 3.05 - (x + 2.5) * 2.4
        for j in range(12, int(ust * 10)):
            if x < -3.3 + (j * .1 - 1.4) * -.12: continue
            c = hexc(SER) if j > 22 else hexc(B)
            if j == 22: c = hexc('#d8cfa8')
            v.box(x, j * .1, -.1, x + .1, j * .1 + .1, .1, (lambda q: (lambda a, b, d: q * (.92 + .12 * hs(a, b // 2, d))))(c))
    v.box(-3.3, 1.25, -1.15, -2.6, 1.35, -.1, B); v.box(-3.3, 1.25, .1, -2.7, 1.35, .75, KIR)       # yatay kuyruk (biri kırık)
    # kanat kökü ve yere yatmış kanat
    for a in range(0, 13):
        yy = max(0.0, .55 - a * .09)
        v.box(.2 + a * .035, yy, 1.0 + a * .1, 1.35 + a * .02, yy + .12, 1.1 + a * .1, lambda i, j, k: hexc(B) * (.80 + .2 * hs(i // 3, 2, k // 3)))
    # motor
    for i in range(43, 57):
        for j in range(0, 10):
            for k in range(-5, 6):
                d = math.hypot(j * .1 - .38, k * .1)
                if d < .46 and (d > .30 or 45 < i < 47 or i > 54):
                    v.put(i * .1, j * .1, .55 + k * .1, hexc('#6c7072' if i % 7 else '#3c4042') * (.45 if hs(i, j, k) > .72 else .95) if d > .30 else hexc('#2a2d2e'), .03)
    # bavullar, parçalar
    for x, z, w, h, d, c in ((2.4, 1.9, .5, .3, .3, '#7a4a2c'), (3.1, 2.3, .4, .5, .2, '#3f5a48'), (-1.2, 1.7, .4, .3, .5, '#5a3340'), (4.0, -1.0, .5, .2, .3, '#31465e'), (-.3, -1.8, .3, .2, .4, '#8a7a4a')):
        v.box(x, 0, z, x + w, h, z + d, c); v.box(x + w * .35, h, z + d * .35, x + w * .65, h + .1, z + d * .65, '#2b2622')
    for q in range(34):
        x = -3.6 + 9 * hs(q, 1, 1); z = -2.4 + 5.0 * hs(q, 2, 2)
        if abs(z) < 1.3 and x < 3.4: continue
        v.box(x, 0, z, x + .1 + .3 * hs(q, 3, 1), .1, z + .1 + .2 * hs(q, 4, 1), [B, '#5b5f5e', '#2b2622', SER][q % 4])
    return v


def hedef():
    """atış dersi: kesik kütük ve üstündeki konserve tenekesi"""
    a = Voxel(.05); b = Voxel(.05); K = ['#6a4a2e', '#5c3f27', '#7a5636']
    for i in range(-5, 5):
        for k in range(-5, 5):
            d = math.hypot(i + .5, k + .5)
            if d <= 4.6:
                for j in range(12): a.put(i * .05 + .01, j * .05 + .01, k * .05 + .01, hexc(K[int(hs(i, 1, k) * 3)]) * (.8 + .25 * hs(i, j // 4, k)) if j < 11 or d > 3.6 else hexc('#c79a62') * (.8 if int(d * 1.2) % 2 else 1))
            if d <= 2.7:
                for j in range(8): b.put(i * .05 + .01, j * .05 + .01, k * .05 + .01, ('#8d948f' if d > 1.8 else '#6f7672') if j in (0, 7) else ('#a83a2a' if j not in (3, 4) else '#d8c48c'))
    return a, b


def kopru(sv):
    """nehir köprüsü, sv 0-5 (kırık..tamam). Eski uçlar gri ve yosunlu, onarılan orta taze kalas. Uzun kenar z; güverte üstü y=.3"""
    v = Voxel(.1); G = 2.3 * (1 - sv / 5); B0 = 2.3; Lh = 7.7
    ESKI = ['#75644e', '#695843', '#80705a', '#5f503d', '#867760']; YENI = ['#b98a52', '#a87b47', '#c4975c', '#9c7040', '#b58350']
    KUTUK = ['#5f4630', '#6b5036', '#543d29']; TAS = ['#7c7a74', '#6c6a65', '#8b8880', '#625f58']; IP = ('#b09468', '#8a7048')
    yeni = lambda z: abs(z) < B0 and sv > 0
    tas = lambda s: (lambda i, j, k: hexc(TAS[int(hs((i + (j // 2) * 2 + s) // 4, j // 2, k // 3) * 4)]) * (.8 + .3 * hs(i, j, k, 3)) * (.68 if (i + (j // 2) * 2 + s) % 4 == 0 else 1) if hs(i // 2, j, k // 2, 9) < .86 else hexc('#5c6b3a') * (.8 + .3 * hs(i, j, k)))
    kut = lambda s, y=0: (lambda i, j, k: hexc((YENI if y else KUTUK)[int(hs(i + s, 1, k) * 3)]) * (.8 + .25 * hs(i + s, j // 4, k)))
    # boyuna kirişler
    for x in (-1.2, 1.0):
        for a in range(-77, 77):
            z = a * .1 + .05
            if sv < 5 and abs(z) < G - (.35 if sv == 0 and hs(a > 0, int(x * 10), 5) > .3 else 0): continue
            v.box(x, 0, z - .04, x + .2, .1, z + .04, lambda i, j, k: hexc('#4a3827' if not yeni(z) else '#7d5a34') * (.85 + .2 * hs(i, j, k // 4)))
    # güverte kalasları: 4 hücre kalas, 1 hücre aralık
    n = 0
    for a in range(-77, 77, 5):
        z0 = a * .1; zm = z0 + .2; n += 1
        if sv < 5 and abs(zm) < G: continue
        y = yeni(zm); R = YENI if y else ESKI; c0 = R[int(hs(n, 3, 8) * 5)]; e0 = -1.5 - .1 * (hs(n, 1, 2) > .6); e1 = 1.5 + .1 * (hs(n, 2, 2) > .6)
        for i in range(round(e0 * 10), round(e1 * 10)):
            for k in range(4):
                x = i * .1 + .05; z = z0 + k * .1 + .05
                if sv == 0 and abs(zm) < G + .5 and hs(i // 2, k + n * 7, 1) > (.62 if abs(z) < G + .25 else .85): continue             # kırık uç
                if not y and hs(n, i // 9, 6) > .93 and k == 3: continue                                                               # yer yer çatlak
                f = .86 + .2 * hs(i // 5, k, n) + (.05 if k == 0 else 0) - (.12 if hs(i // 3, k + n * 9, 4) > .9 else 0)
                c = hexc(c0) * f
                if not y and hs(i // 2, k // 2 + n * 3, 11) > .9: c = hexc('#5d6b3b') * f                                                # yosun
                if i in (-12, 11) and k in (1, 2): c = hexc('#3a3632' if not y else '#4c4a48')                                         # çivi başı
                for j in (1, 2): v.put(x, j * .1 + .05, z, c * (1 if j == 2 else .62), .03)
        if not (sv < 5 and abs(z0 + .45) < G):
            v.box(-1.4, .1, z0 + .4, 1.4, .2, z0 + .5, '#2c2118')
    # kıyı ayakları: taş örme, güvertenin iki yanında ve ucunda basamak
    for s in (-1, 1):
        for x in (-2.1, 1.6): 
            for q in range(6): 
                z = s * (4.7 + q * .5); h = [.5, .4, .4, .3, .3, .2][q]
                v.box(x, 0, z - .25, x + .5, h, z + .25, tas(q * 3 + (x > 0)))
        v.box(-1.6, 0, min(s * 7.7, s * 8.1), 1.6, .1 + .1, max(s * 7.7, s * 8.1), tas(5)); v.box(-1.3, 0, min(s * 8.1, s * 8.5), 1.4, .1, max(s * 8.1, s * 8.5), tas(8))
    # suyun içindeki ayaklar: kütük demeti, dibinde taş yığını, ip bağ
    for z in (-3.9, -1.9, 0, 1.9, 3.9):
        if sv < 5 and abs(z) < G + .1: continue
        y = yeni(z)
        for x in (-1.9, 1.6):
            v.box(x, 0, z - .15, x + .3, 1.3, z + .15, kut(int(z * 10), y)); v.box(x + .1, 1.3, z - .05, x + .2, 1.4, z + .05, '#c79a62' if y else '#8d7a5e')
            v.box(x - .05, .35, z - .2, x + .35, .55, z + .2, lambda i, j, k: hexc(IP[(i + j + k) % 2]))
            for q in range(9):
                an = q * .7; r = .38 + .12 * hs(q, int(z * 10), 3); xx = x + .15 + math.cos(an) * r; zz = z + math.sin(an) * r; w = .1 + .1 * (hs(q, 2, int(z * 10)) > .4)
                if abs(xx) > 1.55: v.box(xx - w, 0, zz - w, xx + w, .1 + .1 * (hs(q, 5, int(x * 10)) > .55), zz + w, tas(q * 5))
    # korkuluk: direkler, üst tahta, çapraz ip/tahta
    D = [-6.8, -5.4, -3.9, -1.9, 0, 1.9, 3.9, 5.4, 6.8]
    for s in (-1, 1):
        x = 1.7 if s > 0 else -1.8
        for z in (-6.8, -5.4, 5.4, 6.8):
            h = 1.9 if abs(z) == 6.8 else 1.2
            v.box(x - .05, 0, z - .1, x + .15, h, z + .1, kut(int(z * 7)))
            v.box(x - .05, h, z - .1, x + .15, h + .05, z + .1, '#94825f')
        for a, b in zip(D, D[1:]):
            m = (a + b) / 2
            if sv < 5 and (abs(a) < G + .1 or abs(b) < G + .1):
                if sv == 0:                                                                                                    # kopmuş ip aşağı sarkar
                    e = a if abs(a) > abs(b) else b; d = -1 if e > 0 else 1
                    for q in range(8): v.put(x + .05, 1.0 - q * q * .016, e + d * (q * .1 + .15), IP[q % 2])
                continue
            y = yeni(m); L = round((b - a) * 10)
            for q in range(L + 1):
                z = a + q * .1; t = q / L
                if y or sv == 5 and abs(m) < B0: 
                    v.box(x, 1.0, z - .04, x + .1, 1.1, z + .04, lambda i, j, k: hexc(YENI[1]) * (.85 + .2 * hs(1, j, k // 5)))
                    v.put(x + .05, .45 + .5 * t, z, '#8f6a3c'); v.put(x + .05, .95 - .5 * t, z, '#8f6a3c')
                else:
                    sg = 4 * t * (1 - t)
                    v.put(x + .05, 1.05 - .15 * sg, z, IP[q % 2]); v.put(x + .05, .7 - .15 * sg, z, IP[(q + 1) % 2])
    # uçlarda fener ve ip sargısı
    for s, x in ((-1, 1.7), (1, -1.8)):
        z = s * 6.8; dx = .3 if x > 0 else -.3
        v.box(min(x, x + dx), 1.7, z - .05, max(x, x + dx) + .1, 1.8, z + .05, '#4a3827'); xx = x + dx
        v.box(xx - .1, 1.2, z - .1, xx + .2, 1.3, z + .1, '#3f3e3a'); v.box(xx - .1, 1.3, z - .1, xx + .2, 1.6, z + .1, '#ffc65a', 0); v.box(xx, 1.6, z - .05, xx + .1, 1.7, z + .05, '#3a3a38')
        for x2 in (-1.8, 1.7): v.box(x2 - .1, .6, z - .15, x2 + .2, .8, z + .15, lambda i, j, k: hexc(IP[(i + j + k) % 2]))
    # engel: iki sehpa üstünde kırmızı beyaz tahta
    if sv < 5:
        for s in (-1, 1):
            z = s * (G + .25)
            for x in (-1.2, 1.0):
                for q in (-.15, .15): v.line((x + .05, .3, z + q), (x + .05, .8, z + q * .3), '#6b5036')
            v.box(-1.5, .8, z - .05, 1.5, 1.0, z + .05, lambda i, j, k: hexc('#b8382c' if ((i + j) // 3) % 2 else '#e6dfcf') * (.88 + .16 * hs(i, j, 3)))
        if sv == 0:                                                                                                            # suya sarkan ve yüzen parçalar
            v.line((-.9, .2, -G + .1), (-.7, 0, -G + .8), '#695843', 2); v.line((.6, .2, G - .1), (.4, 0, G - .7), '#75644e', 2)
            for x, z, w, l in ((-.3, -.9, .5, .1), (.7, .2, .15, .5), (-1.1, .8, .3, .15)): v.box(x - w, 0, z - l, x + w, .1, z + l, lambda i, j, k: hexc('#6a5a45') * (.8 + .3 * hs(i, 1, k)))
    for a, c in v.v.items(): v.v[a] = np.clip(np.round(np.asarray(c) * 22) / 22, 0, 1)          # tonları seyrelt: komşu kareler birleşsin, model hafiflesin
    return v


def kopru_parca():
    """altı halin ortak yanı tek parça (kopru_uc), yalnız değişen orta bölüm hal başına ayrı"""
    K = [kopru(q) for q in range(6)]; uc = Voxel(.1)
    uc.v = {a: c for a, c in K[5].v.items() if all(a in k.v and np.allclose(k.v[a], c) for k in K)}
    for k in K: k.v = {a: c for a, c in k.v.items() if a not in uc.v}
    return {'kopru_uc': uc, **{'kopru_%d' % q: k for q, k in enumerate(K)}}


def mutfak():
    """ateş başı: çatal ayaklı şiş, üç ayak + kanca, isli tencere, saplı tava"""
    A, B, C, D = Voxel(.05), Voxel(.05), Voxel(.05), Voxel(.05)
    o = lambda i, j, k: hexc(['#6a4a2e', '#5c3f27', '#7a5636'][int(hs(i, j // 4, k) * 3)]) * (.85 + .2 * hs(i, j, k))
    for x in (-.55, .5): A.box(x, 0, 0, x + .05, .75, .05, o); A.box(x, .75, -.05, x + .05, .85, 0, o); A.box(x, .75, .05, x + .05, .85, .1, o)
    A.box(-.7, .75, 0, .7, .8, .05, '#8d7a5e')
    for a, b in ((-.6, -.45), (.6, -.45), (0, .65)): B.line((a, 0, b), (0, 1.35, 0), '#5c3f27', 1)
    B.box(-.05, 1.3, -.05, .1, 1.4, .1, '#b09468'); B.box(0, .95, 0, .05, 1.3, .05, '#3a3a38')
    for i in range(-5, 5):
        for k in range(-5, 5):
            d = math.hypot(i + .5, k + .5)
            if d <= 4.7:
                for j in range(7):
                    if j == 0 or d > 3.6: C.put(i * .05 + .01, j * .05 + .01, k * .05 + .01, hexc('#4a4d4c' if j < 3 else '#6d7270') * (.8 + .3 * hs(i, j, k)) if j < 6 else hexc('#8d948f'))
                if d <= 3.6: C.put(i * .05 + .01, .21, k * .05 + .01, hexc('#7fb6c8') * (.9 + .2 * hs(i, 1, k)))
            if d <= 4.4: D.put(i * .05 + .01, .01, k * .05 + .01, hexc('#3b3d3e') * (.85 + .25 * hs(i, 0, k)))
            if 3.5 < d <= 4.4: D.put(i * .05 + .01, .06, k * .05 + .01, '#565a5a')
    C.line((-.25, .3, 0), (-.1, .5, 0), '#3a3a38'); C.line((.2, .3, 0), (.05, .5, 0), '#3a3a38'); C.box(-.1, .5, 0, .1, .55, .05, '#3a3a38')
    D.box(.2, .05, -.03, .65, .1, .02, '#6a4a2e')
    return {'sisAyak': A, 'ucAyak': B, 'tencere': C, 'tava': D}


def kamp_kapi():
    """dost kampların kapısı: elde ne varsa ondan yapılmış iki kısa kazık, içeri açılmış eğri büğrü tahta kanatlar (iç taraf -z)"""
    v = Voxel(.1); T = ['#6a4a2e', '#7a5636', '#5c3f27', '#84603c', '#8d7350']
    kut = lambda s: (lambda i, j, k: hexc(T[int(hs(i + s, 1, k) * 4)]) * (.82 + .2 * hs(i + s, j // 3, k)))
    ip_ = lambda i, j, k: hexc('#b09468' if (i + j + k) % 2 else '#8a7048')
    for q, (x, h) in enumerate(((-1.6, 1.3), (1.4, 1.1))):
        v.box(x, 0, -.1, x + .2, h * .5, .1, kut(q * 7)); v.box(x + (.05 if q else -.05), h * .5, -.1, x + .2 + (.05 if q else -.05), h, .1, kut(q * 7 + 3))   # hafif yamuk kazık
        v.box(x - .1, 0, -.2, x + .1, .1, .1, '#6f6b62'); v.box(x + .1, 0, 0, x + .3, .1, .2, '#7d786d')
        for y in (.3, .8): v.box(x - .06, y, -.16, x + .26, y + .1, .16, ip_)
    for q, x in enumerate((-1.5, 1.4)):          # kanat: çitten sökme dört beş tahta, hepsi ayrı boyda
        boy = ((.8, .9, .7, .85, .75), (.75, .65, .85, .7, .8))[q]
        for i, h in enumerate(boy):
            z = -.35 - i * .2; c = T[(i * 2 + q) % 5]
            v.box(x, .15 + .05 * (i % 2), z, x + .1, h, z + .15, lambda a, b, k, c=c, i=i: hexc(c) * (.8 + .24 * hs(b // 3, k, i + q * 9)))
        for y in (.3, .6): v.box(x + (.1 if q == 0 else -.1), y, -1.2, x + (.2 if q == 0 else 0), y + .1, -.2, T[2])
    v.box(-1.5, .75, -.62, -1.4, .85, -.52, '#9a9a94'); v.box(1.3, .45, -.8, 1.4, .55, -.7, '#9a9a94')             # çivi başları
    v.box(1.5, 1.1, -.05, 1.55, 1.25, .05, '#3a3a38'); v.box(1.3, .85, .1, 1.5, 1.1, .3, lambda i, j, k: hexc('#e8b04a' if j % 3 else '#4a4a46'))   # kazığa asılı fener
    return v


def elif_():
    """Elif'in eteği (beli y=0, aşağı uzanır) ve örgüleri (baş kemiğine; y=0 kafa altı): karakter ölçüsünde"""
    E, O = Voxel(.05), Voxel(.025); R, K = '#c43e42', '#ad343b'
    for j in range(11):
        u = j / 10; w = .20 + .17 * u ** .8; d = .13 + .16 * u ** .8; y = -j * .05
        n, m = round(w / .05), round(d / .05)
        for i in range(-n, n):
            for k in range(-m, m):
                if (i + .5) ** 4 / n ** 4 + (k + .5) ** 4 / m ** 4 > 1.0: continue
                if 0 < j < 10 and abs(i + .5) < n - 1.6 and abs(k + .5) < m - 1.6: continue
                c = '#e6dfd0' if j == 10 else ('#8f2a30' if j == 0 else (K if (i // 2 + k // 2) % 2 == 0 else R))
                E.box(i * .05, y - .05, k * .05, i * .05 + .05, y, k * .05 + .05, c)
    for s in (-1, 1):                                                           # arkada bağlı fiyonk ve iki örgü
        E.box(.05 * s if s > 0 else -.15, -.05, -.2, .15 if s > 0 else -.05, .05, -.15, '#ece6d8')
        x = .15 * s
        for q in range(9):
            w = .025 if q % 2 else .035
            O.box(x - w, .05 - q * .035, -.09, x + w, .085 - q * .035, -.04 if q % 2 == 0 else -.05, ['#6b4630', '#5a3a28', '#7a5238'][q % 3])
        O.box(x - .05, .07, -.10, x + .05, .10, -.035, '#d9444c'); O.box(x - .035, -.27, -.09, x + .035, -.245, -.04, '#d9444c'); O.box(x - .025, -.32, -.08, x + .025, -.27, -.05, '#6b4630')
    return {'elifEtek': E, 'elifOrgu': O}


HARF = {'H': ['101', '101', '111', '101', '101'], 'V': ['101', '101', '101', '101', '010'], 'K': ['101', '110', '100', '110', '101'], 'A': ['010', '101', '111', '101', '101'], 'S': ['111', '100', '111', '001', '111'], 'P': ['110', '101', '110', '100', '100'], 'B': ['110', '101', '110', '101', '110'], 'E': ['111', '100', '110', '100', '111'],
        'R': ['110', '101', '110', '101', '101'], 'L': ['100', '100', '100', '100', '111'], 'Y': ['101', '101', '010', '010', '010']}
def tabela(yazi, zemin, harf, seed, susu=None):
    """dükkân tabelası: duvara asılı pano (z=0 duvar, +z yola bakar), solmuş boya"""
    v = Voxel(.1); n = len(yazi) * 4 - 1; W2 = (n + 5) // 2; x0 = -W2 * .1; x1 = x0 + (n + 4) * .1
    v.box(x0, 0, 0, x1, .9, .1, lambda i, j, k: hexc(zemin) * (.88 + .16 * hs(i // 3, j // 2, seed)) if hs(i, j, seed) < .95 else hexc('#8a857a') * .8)
    for q in ((x0, 0, x1, .1), (x0, .8, x1, .9), (x0, 0, x0 + .1, .9), (x1 - .1, 0, x1, .9)): v.box(q[0], q[1], .1, q[2], q[3], .2, '#5b4a38')
    import math
    for c in range(n):                                                                              # karalanmış yazı
        for k in (0, 1):
            r = int(round(2.2 + 1.9 * math.sin(c * (.95, .6)[k] + seed * 2 + k))); xx = round(x0 + .2 + c * .1, 2)
            if hs(c // 2, k, seed) > .22: v.box(xx + .001, .2 + r * .1 + .001, .1, xx + .099, .3 + r * .1 - .001, .12, harf)
    for x in (x0 + .3, x1 - .4): v.box(x, .9, .0, x + .1, 1.0, .3, '#3a3a38'); v.box(x - .05, .9, .3, x + .15, 1.0, .4, '#6d6a60')      # tabela lambaları
    if susu: susu(v, x0, x1)
    d = Voxel(.1)                                                                                    # tek kancada kalmış: bir ucu düşük, köşesi kopuk
    for (i, j, k), c in v.v.items():
        u = i if seed % 2 else -i
        if j < 9 and u > (n + 4) // 2 - 1 and hs(i, j, seed) > .45: continue
        d.v[(i, j - (int(round((u + n / 2) * .16)) if j < 9 else 0), k)] = c
    return d
def berber_direk(v, x0, x1):
    for j in range(9): v.box(x1 + .1, j * .1 - .6, .1, x1 + .3, j * .1 - .5, .3, ['#b0392f', '#ddd6c4', '#31608f'][j % 3])
    v.box(x1, .0, .1, x1 + .1, .1, .2, '#5b4a38')


def tuzak():
    """çivili tuzak: ipe bağlı üç kalas, uçları yukarı bakan paslı çiviler, yer yer kan"""
    v = Voxel(.025); T = ('#8a6238', '#74502c', '#94703f')
    for q in range(3):
        z = -.3 + q * .205; o = (.02, -.03, .01)[q]; v.box(-.46 + o, .03, z, .46 + o, .1, z + .19, lambda i, j, k, q=q: hexc(T[q]) * (.74 if k % 8 == 4 and hs(i // 12, k, q) > .4 else (.9, .97, 1.05)[int(hs(i // 12, k // 3, q) * 2.99)]))
    [v.box(x, 0, -.31, x + .09, .04, .31, '#5a3e24') for x in (-.36, .27)]; [v.box(x, .1, -.31, x + .05, .125, .31, lambda i, j, k: hexc('#b9a06a') * (.75 if k % 3 == 0 else 1)) for x in (-.4, .35)]
    for q in range(3):
        for n in range(6):
            x = -.3 + n * .115 + (.05 if q % 2 else 0); z = -.215 + q * .205; h = .13 + .07 * hs(n, q, 3); c = PAS_H[1] if hs(n, q, 5) > .6 else '#b9c0c4'
            v.box(x - .025, .1, z - .025, x + .025, .1 + h * .6, z + .025, c); v.box(x, .1 + h * .6, z, x + .025, .1 + h + .03, z + .025, '#9a2f26' if hs(n, q, 8) > .7 else '#e2e6e8')
    return v


if __name__ == '__main__':
    m = {'yeniKaya_%d' % i: t for i, t in enumerate(kaya())}
    m['pickTas'] = tas()
    m['lamba_0'], m['lamba_1'], m['lamba_2'], m['lamba_3'] = sokak(0), sokak(1), ahsap(0), ahsap(1)
    m['ucak'] = ucak(); m['tuzak'] = tuzak()
    m.update(mutfak()); m.update(elif_())
    m['kampKapi'] = kamp_kapi(); m['hedefKutuk'], m['hedefTeneke'] = hedef()
    m['tabelaKasap'] = tabela('KASAP', '#8f2f28', '#f0e6cc', 1); m['tabelaBakkal'] = tabela('BAKKAL', '#2f5a3c', '#f0e6cc', 2); m['tabelaBerber'] = tabela('BERBER', '#31526e', '#f0e6cc', 3, berber_direk); m['tabelaCay'] = tabela('KAHVE', '#5a3620', '#ecd070', 4)
    yaz_glb(m, sys.argv[1])
    if len(sys.argv) > 2: yaz_glb(kopru_parca(), sys.argv[2])   # yalnız Sessiz Vadi yükler (nehir.gd)
