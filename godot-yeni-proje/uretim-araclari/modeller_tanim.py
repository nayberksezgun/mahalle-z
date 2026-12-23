#!/usr/bin/env python3
"""Mahalle Z yeni voxel modeller: baraka, yatak, tezgâh, çit, kamp ateşi, tavuk, kümes, ağaç, kaya.
Çalıştır: python3 modeller_tanim.py ../varliklar/yeni_objeler.glb"""
import sys
import math
import numpy as np
from voxel_modeller import Voxel, centre, yaz_glb, hexc, hs

AHSAP = ['#7a5a3a', '#6b4d31', '#8a6844', '#5f452c']
ESKI = ['#6e5239', '#5a4330', '#7d6246', '#4f3a28']


def tahta(i, j, k, pal=AHSAP, yon='x', satir=3):
    """Yatay tahta bandı: her satır biraz farklı ton, bantlar arası koyu çizgi."""
    s = j // satir
    c = hexc(pal[int(hs(s, 3, 0) * len(pal)) % len(pal)])
    if j % satir == 0:
        c = c * 0.78
    return c


def dikey(i, j, k, pal=AHSAP):
    s = i // 2 + k // 2
    c = hexc(pal[int(hs(s, 5, 1) * len(pal)) % len(pal)])
    return c * (0.8 if (i % 2 == 0 and k % 2 == 0) else 1.0)


def baraka():
    v = Voxel(0.05)
    W, H = 1.2, 1.1        # duvar yarı genişlik (x), yükseklik
    Z0, Z1 = -1.05, 1.2    # arka/ön duvar
    # taban kütükleri
    v.box(-W - 0.05, 0, Z0 - 0.05, W + 0.05, 0.1, Z1 + 0.05, '#5a452e')
    # arka, yan duvarlar: yatay tahtalar
    v.box(-W, 0.1, Z0, W, H, Z0 + 0.1, lambda i, j, k: tahta(i, j, k, ESKI))
    v.box(-W, 0.1, Z0, -W + 0.1, H, Z1, lambda i, j, k: tahta(i, j, k, AHSAP))
    v.box(W - 0.1, 0.1, Z0, W, H, Z1, lambda i, j, k: tahta(i, j, k, AHSAP))
    # ön duvar: kapının iki yanı dikey tahta
    kx = 0.3
    v.box(-W, 0.1, Z1 - 0.1, -kx, H, Z1, lambda i, j, k: dikey(i, j, k, ESKI))
    v.box(kx, 0.1, Z1 - 0.1, W, H, Z1, lambda i, j, k: dikey(i, j, k, ESKI))
    v.box(-kx, 0.95, Z1 - 0.1, kx, H, Z1, '#5f452c')       # kapı üstü
    # iç karanlık
    v.box(-kx, 0.1, Z1 - 0.1, kx, 0.95, Z1 - 0.05, '#1a1410', jit=0.02)
    # kapı pervazı
    v.box(-kx - 0.06, 0.1, Z1 - 0.02, -kx, 1.0, Z1 + 0.04, '#4a3622')
    v.box(kx, 0.1, Z1 - 0.02, kx + 0.06, 1.0, Z1 + 0.04, '#4a3622')
    v.box(-kx - 0.06, 0.95, Z1 - 0.02, kx + 0.06, 1.02, Z1 + 0.04, '#4a3622')
    # kumaş perde (kapının önünde, yırtık alt kenar)
    def perde(i, j, k):
        if j * 0.05 < 0.2 and hs(i, j, 9) < 0.45 and (i % 2 == 0):
            return None
        return hexc('#d8cdb0') * (0.92 + 0.08 * hs(i, 1, 2))
    v.box(-0.22, 0.12, Z1 + 0.02, 0.22, 0.95, Z1 + 0.07, perde)
    v.box(-0.27, 0.93, Z1 + 0.0, 0.27, 1.0, Z1 + 0.1, '#6a4c30')   # perde çubuğu
    # köşe direkleri
    for sx in (-1, 1):
        for z in (Z0, Z1 - 0.15):
            x0 = sx * W - (0.0 if sx > 0 else -0.0)
            v.box(sx * W - 0.08 if sx > 0 else sx * W - 0.02, 0.0, z - 0.02, sx * W + 0.02 if sx > 0 else sx * W + 0.08, H + 0.12, z + 0.18, '#4f3a28')
    # yatay çapraz destek (ön duvar)
    v.line((-W + 0.05, 0.2, Z1 + 0.03), (-kx - 0.1, 0.9, Z1 + 0.03), '#5a432c', 2)
    # çatı: ön/arka eğimli, sırt x boyunca
    ridge = 1.8
    eave = H + 0.05
    zc = (Z0 + Z1) / 2
    half = (Z1 - Z0) / 2 + 0.25
    xs0, xs1 = -W - 0.25, W + 0.25
    for ci in range(int(xs0 / 0.05), int(xs1 / 0.05) + 1):
        x = ci * 0.05
        for ck in range(int((zc - half) / 0.05), int((zc + half) / 0.05) + 1):
            z = ck * 0.05
            t = abs(z - zc) / half
            y = ridge - (ridge - eave) * t
            ý = y
            front = z > zc
            # çatı kaplaması: tahta kaplama + prelit bez
            # bez parçaları (ön eğim): mavi, yeşil, bej; arka eğim: bej-mavi
            u = (x - xs0) / (xs1 - xs0)
            kum = None
            if front:
                if u < 0.34:
                    kum = '#6f9ec4'
                elif u < 0.66:
                    kum = '#7aa56e'
                else:
                    kum = '#cdbd96'
                # ortada tahta yama
                if 0.38 < u < 0.62 and 0.25 < t < 0.55:
                    kum = None
            else:
                kum = '#6f9ec4' if u < 0.5 else '#cdbd96'
                if u > 0.55 and t > 0.45:
                    kum = '#7aa56e'
            alt = ý - 0.07
            for yy in np.arange(alt, ý + 0.001, 0.05):
                col = hexc(AHSAP[int(hs(ci // 2, ck // 1, 4) * 4) % 4])
                if kum is not None and yy > ý - 0.04:
                    col = hexc(kum) * (0.93 + 0.1 * hs(ci, ck, 5))
                    # bez kıvrımı
                    if ck % 6 == 0:
                        col = col * 0.9
                v.put(x, yy, z, col, 0.03)
    # kenar kirişleri (çıkıntılı gövde kütükleri)
    for sz_ in (-1, 1):
        zz = zc + sz_ * (half - 0.05)
        v.box(xs0 - 0.1, eave - 0.1, zz - 0.06, xs1 + 0.1, eave, zz + 0.06, '#4a3622')
    v.box(xs0 - 0.05, ridge - 0.02, zc - 0.07, xs1 + 0.05, ridge + 0.08, zc + 0.07, '#4a3622')
    # halatlar (çaprazlama)
    for off in (-0.55, 0.35):
        for sgn in (1, -1):
            za = zc + sgn * (half - 0.05)
            v.line((off, eave + 0.04, za), (off + 0.5, ridge + 0.04, zc + sgn * 0.02), '#cdb27a', 1)
    # tahta yama (bez üstü, ön eğim)
    for q in range(5):
        x = -0.3 + q * 0.14
        v.box(x, 1.48, 0.32, x + 0.12, 1.5, 0.8, lambda i, j, k: hexc(AHSAP[(i + k) % 4]) * 1.05)
    # çatı taşları
    for (x, z) in ((-1.2, 0.5), (1.2, 0.45), (-0.9, -0.55), (0.8, -0.6), (0.0, 0.95)):
        t = abs(z - zc) / half
        y = ridge - (ridge - eave) * t
        v.box(x - 0.1, y + 0.02, z - 0.1, x + 0.1, y + 0.18, z + 0.1, '#8a8a86', 0.1)
    # yan destek sırığı
    v.line((W + 0.3, 0.0, Z1 - 0.1), (W - 0.1, 1.0, Z1 - 0.25), '#5a432c', 2)
    v.line((-W - 0.3, 0.0, 0.2), (-W + 0.0, 1.0, 0.1), '#5a432c', 2)
    # basamak
    v.box(-0.35, 0, Z1 + 0.1, 0.35, 0.08, Z1 + 0.3, lambda i, j, k: tahta(i, j + k, k, AHSAP, satir=2))
    return centre(v)


def yatak():
    v = Voxel(0.05)
    # ayaklar ve çerçeve
    for x in (-0.42, 0.34):
        for z in (-0.95, 0.85):
            v.box(x, 0, z, x + 0.1, 0.3, z + 0.1, '#5a432c')
    v.box(-0.45, 0.2, -0.95, 0.45, 0.3, 0.95, lambda i, j, k: tahta(i, j, k, AHSAP, satir=2))
    # baş ucu
    v.box(-0.45, 0.2, -1.0, 0.45, 0.7, -0.9, lambda i, j, k: dikey(i, j, k, AHSAP))
    v.box(-0.45, 0.2, 0.9, 0.45, 0.42, 0.98, lambda i, j, k: dikey(i, j, k, AHSAP))
    # şilte
    v.box(-0.4, 0.3, -0.9, 0.4, 0.42, 0.9, '#d7ccae')
    # yamalı battaniye (yeşil/mavi/kahve karolar)
    def bat(i, j, k):
        if k * 0.05 < -0.1:
            return None
        s = ((i // 4) + (k // 4)) % 3
        return ['#7aa56e', '#6f9ec4', '#a9835a'][s]
    v.box(-0.42, 0.4, -0.1, 0.42, 0.46, 0.92, bat)
    # yastık
    v.box(-0.3, 0.42, -0.85, 0.3, 0.52, -0.4, '#ece3c8')
    return centre(v)


def tezgah():
    v = Voxel(0.05)
    for x in (-0.68, 0.58):
        for z in (-0.33, 0.23):
            v.box(x, 0, z, x + 0.1, 0.8, z + 0.1, '#5a432c')
    v.box(-0.7, 0.8, -0.35, 0.7, 0.9, 0.35, lambda i, j, k: tahta(i, j, k, AHSAP, satir=2) if False else hexc(AHSAP[(k // 2) % 4]) * (0.8 if k % 2 == 0 else 1.0))
    # alt raf
    v.box(-0.6, 0.25, -0.3, 0.6, 0.3, 0.3, '#5f452c')
    # çapraz destekler
    v.line((-0.6, 0.35, -0.3), (-0.6, 0.78, -0.05), '#4f3a28', 2)
    v.line((0.6, 0.35, -0.3), (0.6, 0.78, -0.05), '#4f3a28', 2)
    # üst: alet kutusu, testere, çekiç, mengene
    v.box(-0.1, 0.9, -0.28, 0.25, 1.0, -0.05, '#7c5a36')
    v.box(-0.1, 1.0, -0.27, 0.25, 1.1, -0.25, '#7c5a36')
    v.box(-0.1, 1.0, -0.08, 0.25, 1.1, -0.06, '#7c5a36')
    v.box(-0.1, 1.1, -0.27, 0.25, 1.15, -0.06, '#8c8c88')
    v.box(-0.55, 0.9, 0.05, 0.05, 0.93, 0.1, '#b9bec6')    # testere
    v.box(-0.55, 0.9, 0.1, -0.35, 0.92, 0.2, '#a9835a')
    v.box(0.35, 0.9, 0.0, 0.6, 0.95, 0.05, '#5a432c')       # çekiç sapı
    v.box(0.55, 0.9, -0.05, 0.65, 1.0, 0.1, '#8c8f94')
    v.box(-0.62, 0.9, -0.3, -0.42, 1.05, -0.12, '#6b6e75')   # mengene
    return centre(v)


def cit():
    v = Voxel(0.04)
    for x in (-0.46, 0.38):
        v.box(x, 0, -0.06, x + 0.08, 1.1, 0.06, '#5a432c')
    for y in (0.35, 0.8):
        v.box(-0.5, y, -0.04, 0.5, y + 0.1, 0.04, lambda i, j, k: hexc(AHSAP[(i // 3) % 4]))
    for n in range(9):
        x = -0.38 + n * 0.095
        v.box(x, 0.05, -0.03, x + 0.06, 1.0 + 0.04 * (n % 3), 0.03, lambda i, j, k: hexc(ESKI[(i + n) % 4]))
    return centre(v)


def ates():
    v = Voxel(0.04)
    import math
    for a in range(10):
        t = a / 10 * 2 * math.pi
        x, z = math.cos(t) * 0.42, math.sin(t) * 0.42
        v.box(x - 0.09, 0, z - 0.09, x + 0.09, 0.14 + 0.04 * (a % 2), z + 0.09, ['#8a8a86', '#767672', '#9a9a95'][a % 3], 0.1)
    # odunlar
    v.line((-0.25, 0.08, -0.2), (0.25, 0.14, 0.2), '#6a4a2c', 3)
    v.line((0.25, 0.08, -0.2), (-0.25, 0.14, 0.2), '#5a3c22', 3)
    v.box(-0.2, 0, -0.2, 0.2, 0.06, 0.2, '#2a2420')    # kül
    return centre(v)


def tavuk():
    v = Voxel(0.025)
    B = '#f3efe3'
    v.box(-0.09, 0.12, -0.12, 0.09, 0.27, 0.12, B)          # gövde
    v.box(-0.09, 0.14, 0.1, 0.09, 0.3, 0.17, '#ece6d6')      # göğüs
    v.box(-0.04, 0.27, 0.1, 0.04, 0.4, 0.17, B)              # boyun
    v.box(-0.045, 0.34, 0.1, 0.045, 0.44, 0.2, B)           # kafa
    v.box(-0.015, 0.44, 0.12, 0.015, 0.5, 0.18, '#c8302a')   # ibik
    v.box(-0.02, 0.37, 0.2, 0.02, 0.4, 0.24, '#e0a030')      # gaga
    v.box(-0.012, 0.3, 0.17, 0.012, 0.35, 0.2, '#c8302a')    # gerdan
    v.box(-0.05, 0.38, 0.17, -0.04, 0.41, 0.2, '#1a1a1a')
    v.box(0.04, 0.38, 0.17, 0.05, 0.41, 0.2, '#1a1a1a')
    v.box(-0.03, 0.22, -0.2, 0.03, 0.36, -0.12, '#d8d0bc')   # kuyruk
    v.box(-0.115, 0.15, -0.08, -0.09, 0.26, 0.07, '#e2d9c6')  # kanatlar
    v.box(0.09, 0.15, -0.08, 0.115, 0.26, 0.07, '#e2d9c6')
    for x in (-0.04, 0.025):
        v.box(x, 0.0, -0.01, x + 0.02, 0.12, 0.02, '#e0a030')
        v.box(x - 0.01, 0.0, 0.0, x + 0.03, 0.02, 0.07, '#e0a030')
    return centre(v)


def kumes():
    v = Voxel(0.04)
    # ayaklar
    for x in (-0.55, 0.47):
        for z in (-0.42, 0.34):
            v.box(x, 0, z, x + 0.08, 0.35, z + 0.08, '#4f3a28')
    # gövde (yatay tahta)
    v.box(-0.55, 0.35, -0.42, 0.55, 1.0, 0.42, lambda i, j, k: tahta(i, j, k, AHSAP, satir=3))
    # kapı deliği (ön +z)
    v.erase(-0.12, 0.35, 0.38, 0.12, 0.75, 0.43)
    v.box(-0.12, 0.35, 0.38, 0.12, 0.75, 0.4, '#241b13', 0.02)
    v.box(-0.12, 0.35, 0.39, 0.12, 0.38, 0.5, '#d6b85a')     # saman
    # rampa
    v.line((0.0, 0.0, 0.8), (0.0, 0.33, 0.45), '#6a4a2c', 4)
    # pencere ızgara
    v.box(0.2, 0.62, 0.38, 0.42, 0.85, 0.44, '#4a3622')
    v.box(0.24, 0.66, 0.4, 0.38, 0.8, 0.45, '#2a2d33', 0.02)
    # çatı: tek eğim
    for ck in range(-14, 15):
        z = ck * 0.04
        y = 1.2 - (z + 0.5) * 0.35
        for ci in range(-15, 15):
            x = ci * 0.04
            v.put(x, y, z, hexc(AHSAP[(ci // 3) % 4]) * 1.0, 0.04)
            v.put(x, y - 0.04, z, hexc(AHSAP[(ci // 3) % 4]) * 0.85, 0.04)
    # bez yama
    v.box(0.0, 1.15 - 0.2, -0.1, 0.4, 1.17 - 0.2, 0.3, '#d9ceae')
    return centre(v)


def agac():
    """Çam ağacı: gövde + kademeli kare katmanlar (menü görseline uygun)."""
    vs = []
    for s in range(3):
        v = Voxel(0.1)
        H = [2.6, 3.1, 3.6][s]
        for y in np.arange(0, 1.0, 0.1):
            w = 0.16 - 0.04 * y
            v.box(-w, y, -w, w, y + 0.1, w, lambda i, j, k: hexc(['#5a3f26', '#6a4a2c', '#4a321d'][(i + k) % 3]))
        layers = int((H - 0.7) / 0.3)
        for L in range(layers):
            y = 0.7 + L * 0.3
            t = L / max(1, layers - 1)
            r = 1.0 * (1 - t) ** 0.9 + 0.12
            r *= 1.0 - 0.18 * (L % 2)
            n = int(r / 0.1) + 1
            for i in range(-n, n + 1):
                for k in range(-n, n + 1):
                    d = max(abs(i), abs(k)) * 0.1 + 0.4 * min(abs(i), abs(k)) * 0.1
                    if d <= r and hs(i + L * 7, k, s + 3) > 0.08:
                        g = 0.55 + 0.35 * hs(i, k, L + s) + 0.25 * t
                        col = np.array([0.10, 0.30, 0.13]) * g
                        for yy in np.arange(y, y + 0.3, 0.1):
                            v.put(i * 0.1, yy, k * 0.1, np.clip(col * (0.85 + 0.2 * hs(i, int(yy * 17), k)), 0, 1), 0.04)
        vs.append(centre(v))
    return vs


def _yontu(v, mx, mz, planlar, ton, seed, yosun=0.0, damar=0.0, yer=0.0):
    """Düzlemlerle kesilmiş köşeli kaya. planlar: [(yön, uzaklık)], renk yüz yüz değişir (pütür değil)."""
    r = v.r
    D = [(np.array(n, float) / np.linalg.norm(n), d) for n, d in planlar]
    # üst kenarları ve köşeleri kır: rastgele yönlerde, köşeyi biraz içeriden kesen düzlemler
    U = [(math.cos(q), math.sin(q)) for q in np.linspace(0, 2 * math.pi, 9)[:-1]]
    for a, (cx, cz) in enumerate(U):
        n = np.array([cx, .30 + .75 * hs(a, 1, seed), cz]) + .35 * np.array([hs(a, 2, seed) - .5, 0, hs(a, 3, seed) - .5])
        n /= np.linalg.norm(n)
        # bu yönde kayanın en uç noktası
        g = np.stack(np.meshgrid(*[np.linspace(-1.1, 1.1, 34), np.linspace(0, 1.1, 17), np.linspace(-1.1, 1.1, 34)], indexing='ij'), -1).reshape(-1, 3)
        ic = g[np.all([g @ q <= w for q, w in D[:len(planlar)]], axis=0)]
        if len(ic):
            uc = (ic @ n).max()
            D.append((n, uc - r * (.9 + 1.3 * hs(a, 4, seed)) * min(1, uc / .5)))
    R = int(1.3 / r)
    for i in range(-R, R + 1):
        for k in range(-R, R + 1):
            for j in range(0, R + 1):
                p = np.array([(i + .5) * r, (j + .5) * r, (k + .5) * r])
                u = [d - n @ p for n, d in D]
                m = int(np.argmin(u))
                if u[m] < 0:
                    continue
                n = D[m][0]
                g = 0.66 + 0.24 * n[1] + 0.09 * n[0] + 0.05 * n[2] + 0.07 * (hs(m, 3, seed) - .5)   # yüzün tonu
                g += 0.05 * (hs(i // 2, j // 2, seed + k // 2) - .5)
                if u[m] < r * 1.05 and sorted(u)[1] < r * 1.2:
                    g += 0.09        # kırık kenar parlar
                if j == 0:
                    g *= 0.72        # toprağa değen sıra
                elif j == 1:
                    g *= 0.88
                c = np.array(ton) * g
                if yosun and n[1] > .45:
                    q = math.sin(i * r * 5.1 + seed) + math.sin(k * r * 6.3 + seed * 2.1) + .5 * hs(i, k, seed)
                    if q > 1.35 - yosun:
                        c = np.array([.27, .33, .15]) * (0.82 + .16 * hs(i, j + k, seed + 4))
                if damar:            # demir damarı: eğik ince şerit
                    q = p[1] * .9 + p[0] * .55 - p[2] * .2 - damar
                    if abs(q) < r * .5 and hs(i // 2, k // 2, seed + 9) > .45:
                        c = np.array([.44, .29, .18]) * (0.85 + .2 * hs(i, j, k))
                ii, jj, kk = v.idx(mx + p[0], yer + p[1], mz + p[2])
                v.v[(ii, jj, kk)] = np.clip(c, 0, 1)


def kaya():
    """Köşeli kayalar: 0-1 iri blok, 2 yatık tabaka, 3 dik sivri."""
    T = (.47, .465, .43)
    out = []
    v = Voxel(0.08)
    _yontu(v, -.06, -.02, [((.18, 1, .16), .60), ((1, .12, .1), .50), ((-1, .10, .2), .48), ((.1, .14, 1), .46), ((-.1, .06, -1), .44), ((1, .1, 1), .58), ((-1, .1, 1), .60), ((-1, .05, -1), .56), ((1, .9, .3), .70), ((-.5, 1, .9), .72)], T, 3, .5, .34)
    _yontu(v, .50, .32, [((-.1, 1, .2), .24), ((1, .2, 0), .16), ((-1, .1, .2), .20), ((0, .2, 1), .18), ((.2, .1, -1), .18), ((1, .1, 1), .20)], T, 8)
    out.append(centre(v))
    v = Voxel(0.08)
    _yontu(v, -.02, 0, [((-.28, 1, .10), .64), ((1, .08, .25), .52), ((-1, .16, -.1), .50), ((-.1, .15, 1), .48), ((.1, .06, -1), .46), ((1, .1, -1), .60), ((-1, .1, 1), .58), ((1, .2, 1), .64), ((-1, 1.1, .2), .74)], T, 5, .75, .46)
    _yontu(v, -.48, .40, [((0, 1, .2), .20), ((1, .2, 0), .16), ((-1, .2, 0), .15), ((0, .2, 1), .14), ((0, .1, -1), .16), ((-1, .1, 1), .17)], T, 13)
    out.append(centre(v))
    v = Voxel(0.08)
    _yontu(v, 0, .02, [((.05, 1, .08), .30), ((1, .08, .15), .62), ((-1, .1, 0), .60), ((.1, .12, 1), .48), ((0, .06, -1), .48), ((1, .1, 1), .68), ((-1, .1, -1), .66), ((-1, .1, 1), .70)], T, 21, .3)
    _yontu(v, -.10, -.06, [((.10, 1, .16), .26), ((1, .10, .3), .42), ((-1, .1, .2), .40), ((.3, .14, 1), .34), ((0, .06, -1), .34), ((1, .1, -1), .44)], tuple(q * 1.05 for q in T), 24, .7, 0, .28)
    out.append(centre(v))
    v = Voxel(0.08)
    _yontu(v, -.10, -.04, [((.55, 1, .15), .84), ((1, .10, .1), .34), ((-1, .10, .15), .36), ((.1, .12, 1), .36), ((0, .05, -1), .34), ((-1, .8, .6), .82), ((1, .1, 1), .42), ((-1, .1, -1), .42)], T, 31, .3, .58)
    _yontu(v, .34, .18, [((.45, 1, .3), .42), ((1, .12, 0), .24), ((-1, .1, 0), .28), ((.1, .14, 1), .26), ((0, .1, -1), .24), ((1, .1, 1), .30)], T, 34, .6)
    out.append(centre(v))
    return out


def bina():
    v = Voxel(0.1)
    W, D, H = 4.0, 2.4, 7.0
    def duvar(i, j, k):
        y = j * 0.1
        kat = int(y // 2.3)
        x = i * 0.1
        pencere = (y % 2.3) > 1.0 and (y % 2.3) < 1.9 and (int(abs(x) * 10 // 9) % 2 == 0) and abs(x) < W - 0.4
        if pencere:
            return '#1b2024' if hs(i // 9, kat, 3) > 0.35 else '#3a4a50'
        c = hexc('#8d8a80') * (0.85 + 0.15 * hs(i // 3, j // 3, 2))
        if y % 2.3 < 0.12:
            c = c * 0.7
        return c
    v.box(-W, 0, -D, W, H, D, duvar)
    v.box(-W + 0.4, 0, D - 0.1, W - 0.4, H, D, duvar)
    # çökmüş köşe
    v.erase(W - 1.6, H - 1.8, -D, W, H, D)
    v.erase(-W, H - 0.8, -D, -W + 1.0, H, D)
    v.box(-W - 0.2, H - 0.8 if False else 0, -D - 0.2, W + 0.2, 0.3, D + 0.2, '#55524a')
    # çatı parçası
    v.box(-W, H, -D, W - 1.7, H + 0.2, D, '#4a4640')
    # kapı
    v.erase(-0.6, 0, D - 0.2, 0.6, 1.9, D + 0.1)
    v.box(-0.6, 0, D - 0.3, 0.6, 1.9, D - 0.2, '#14110e')
    # sarmaşık
    for i in range(-35, 36):
        for k in (D,):
            if hs(i, 1, 6) > 0.6:
                h = 0.5 + hs(i, 2, 6) * 3.0
                v.box(i * 0.1, 0, k - 0.1, i * 0.1 + 0.1, h, k + 0.1, '#3f5a2e')
    return centre(v)


def sandik(gelismis=False):
    """Ahşap sandık; gelişmiş olanda metal bantlar ve kilit."""
    v = Voxel(0.04)
    W, D, H = 0.5, 0.3, 0.42
    pal = ESKI if not gelismis else AHSAP
    v.box(-W, 0, -D, W, H * 0.62, D, lambda i, j, k: tahta(i, j, k, pal, satir=3))
    # kapak: hafif yuvarlak
    for j in range(0, 6):
        e = 0.05 * (j / 5.0) ** 2 * 3
        v.box(-W + e, H * 0.62 + j * 0.04, -D + e, W - e, H * 0.62 + j * 0.04 + 0.04, D - e,
              lambda i, jj, k: tahta(i, jj, k, pal, satir=2))
    band = '#3b3f44' if gelismis else '#4a3622'
    for bx in (-W * 0.62, W * 0.62):
        v.box(bx - 0.05, 0, -D - 0.02, bx + 0.05, H * 0.62 + 0.24, D + 0.02, band)
    v.box(-W - 0.02, 0, -D - 0.02, -W + 0.04, 0.06, D + 0.02, '#3a2c1c')
    v.box(W - 0.04, 0, -D - 0.02, W + 0.02, 0.06, D + 0.02, '#3a2c1c')
    # kilit
    v.box(-0.06, H * 0.62 - 0.08, D, 0.06, H * 0.62 + 0.08, D + 0.04, '#c9a43a' if gelismis else '#7a6a4a')
    if gelismis:
        v.box(-W, H * 0.62, -D - 0.02, W, H * 0.62 + 0.04, D + 0.02, '#3b3f44')
    return centre(v)


def barikat():
    """Ahşap barikat: çapraz ayaklar, üç yatay kalas, sivri uçlar."""
    v = Voxel(0.04)
    for sx in (-0.5, 0.5):
        v.line((sx - 0.08, 0.0, -0.12), (sx + 0.08, 0.85, 0.12), '#5a4330', 3)
        v.line((sx + 0.08, 0.0, -0.12), (sx - 0.08, 0.85, 0.12), '#4f3a28', 3)
    for y in (0.22, 0.46, 0.70):
        v.box(-0.62, y, -0.1, 0.62, y + 0.14, 0.1, lambda i, j, k: tahta(i, j, k, ESKI, satir=2))
    for x in (-0.5, -0.15, 0.2, 0.55):
        v.line((x, 0.84, 0.0), (x + 0.04, 1.0, 0.0), '#3a2c1c', 2)
    return centre(v)


def kapan():
    """Ayı kapanı: dişli çene halkası ve tetik plakası."""
    import math
    v = Voxel(0.03)
    v.box(-0.3, 0, -0.3, 0.3, 0.04, 0.3, '#3b3f44')
    for a in range(20):
        t = a / 20 * 2 * math.pi
        x, z = math.cos(t) * 0.26, math.sin(t) * 0.26
        v.box(x - 0.03, 0.04, z - 0.03, x + 0.03, 0.14 if a % 2 == 0 else 0.1, z + 0.03, '#8a8d90')
    v.box(-0.09, 0.04, -0.09, 0.09, 0.08, 0.09, '#6a4a2c')
    v.line((0.0, 0.04, 0.26), (0.0, 0.04, 0.42), '#4a4d52', 1)
    return centre(v)


def alarm():
    """Teneke alarm: iki kazık arasında ip ve asılı teneke kutular."""
    v = Voxel(0.03)
    for sx in (-0.75, 0.75):
        v.box(sx - 0.04, 0, -0.04, sx + 0.04, 0.72, 0.04, '#5a4330')
    v.line((-0.75, 0.62, 0.0), (0.75, 0.62, 0.0), '#c9bfa6', 1)
    for i, x in enumerate((-0.5, -0.2, 0.1, 0.4)):
        v.box(x - 0.07, 0.34 - 0.03 * (i % 2), -0.07, x + 0.07, 0.56 - 0.03 * (i % 2), 0.07,
              lambda a, b, c, i=i: hexc(['#9aa1a6', '#b08a5a', '#8a9096', '#a67c52'][i]) * (0.85 + 0.15 * hs(a, b, c)))
        v.line((x, 0.56 - 0.03 * (i % 2), 0.0), (x, 0.62, 0.0), '#c9bfa6', 1)
    return centre(v)


def toplayici():
    """Yağmur toplayıcı: tahta ayaklı varil, üstte huni ve musluk."""
    v = Voxel(0.05)
    for sx in (-0.45, 0.45):
        for sz in (-0.45, 0.45):
            v.box(sx - 0.05, 0, sz - 0.05, sx + 0.05, 0.4, sz + 0.05, '#5a4330')
    v.box(-0.5, 0.4, -0.5, 0.5, 0.48, 0.5, '#6a4a2c')
    for y in np.arange(0.48, 1.0, 0.05):
        r = 0.4 - 0.03 * abs(y - 0.74) * 2
        v.box(-r, y, -r, r, y + 0.05, r, lambda i, j, k: hexc('#3f6f8a') * (0.8 + 0.3 * hs(i, j // 3, k)) if (j // 5) % 4 else hexc('#2a2f33'))
    v.box(-0.45, 1.0, -0.45, 0.45, 1.05, 0.45, '#8fb4c8')
    v.box(-0.06, 0.52, 0.4, 0.06, 0.62, 0.55, '#8a8d90')
    return centre(v)


def _cati(v, x0, x1, z0, z1, yb, yr, renk):
    """Sırtı x boyunca uzanan basamaklı çatı (voxel)."""
    zc = (z0 + z1) / 2
    half = (z1 - z0) / 2
    n = int((yr - yb) / 0.1)
    for s in range(n + 1):
        t = s / max(1, n)
        zz = half * (1 - t) + 0.02
        y = yb + s * 0.1
        v.box(x0, y, zc - zz, x1, y + 0.1, zc + zz,
              lambda i, j, k, s=s: hexc(renk) * (0.82 + 0.25 * hs(i // 2, s, k // 2)))


def kulube():
    """Kütük kulübe (yükseltme 1): yuvarlak kütük duvar, kapı ve pencere, tahta çatı."""
    v = Voxel(0.1)
    W, Z0, Z1, H = 1.45, -1.25, 1.25, 2.0
    v.box(-W - 0.1, 0, Z0 - 0.1, W + 0.1, 0.2, Z1 + 0.1, '#5a5348')
    def kutuk(i, j, k):
        c = hexc(['#6b4a2c', '#7a5634', '#5d3f25'][(j // 2) % 3])
        return c * (0.88 + 0.18 * hs(i // 2, j, k // 2))
    v.box(-W, 0.2, Z0, W, H, Z0 + 0.3, kutuk)
    v.box(-W, 0.2, Z0, -W + 0.3, H, Z1, kutuk)
    v.box(W - 0.3, 0.2, Z0, W, H, Z1, kutuk)
    kx = 0.45
    v.box(-W, 0.2, Z1 - 0.3, -kx, H, Z1, kutuk)
    v.box(kx, 0.2, Z1 - 0.3, W, H, Z1, kutuk)
    v.box(-kx, 1.5, Z1 - 0.3, kx, H, Z1, kutuk)
    v.box(-kx, 0.2, Z1 - 0.3, kx, 1.5, Z1 - 0.2, '#1a1410')
    v.box(-kx - 0.1, 0.2, Z1 - 0.1, -kx, 1.6, Z1 + 0.1, '#4a3622')
    v.box(kx, 0.2, Z1 - 0.1, kx + 0.1, 1.6, Z1 + 0.1, '#4a3622')
    v.box(-kx - 0.1, 1.5, Z1 - 0.1, kx + 0.1, 1.6, Z1 + 0.1, '#4a3622')
    # pencere (yan duvar)
    v.box(W - 0.35, 1.0, -0.4, W - 0.25, 1.6, 0.4, '#2a3a44')
    v.box(W - 0.4, 0.95, -0.45, W - 0.2, 1.0, 0.45, '#4a3622')
    v.box(W - 0.4, 1.6, -0.45, W - 0.2, 1.65, 0.45, '#4a3622')
    _cati(v, -W - 0.45, W + 0.45, Z0 - 0.45, Z1 + 0.45, H, 3.0, '#6a4a30')
    v.box(-0.2, 2.6, Z1 - 0.2, 0.2, 3.0, Z1 + 0.2, '#4f3a28') if False else None
    return centre(v)


def ev():
    """Ev (yükseltme 2): taş temel, sıvalı üst duvar, kiremit çatı, baca."""
    v = Voxel(0.1)
    W, Z0, Z1, H = 1.7, -1.45, 1.45, 2.2
    def tas(i, j, k):
        return hexc('#8a857a') * (0.8 + 0.3 * hs(i // 2, j // 2, k // 2))
    def siva(i, j, k):
        return hexc('#d9cdb0') * (0.9 + 0.1 * hs(i // 3, j // 3, k // 3))
    for (a, b, c, d) in [(-W, Z0, W, Z0 + 0.3), (-W, Z0, -W + 0.3, Z1), (W - 0.3, Z0, W, Z1)]:
        v.box(a, 0, b, c, 0.7, d, tas)
        v.box(a, 0.7, b, c, H, d, siva)
    kx = 0.5
    for (a, c) in [(-W, -kx), (kx, W)]:
        v.box(a, 0, Z1 - 0.3, c, 0.7, Z1, tas)
        v.box(a, 0.7, Z1 - 0.3, c, H, Z1, siva)
    v.box(-kx, 1.7, Z1 - 0.3, kx, H, Z1, siva)
    v.box(-kx, 0, Z1 - 0.3, kx, 1.7, Z1 - 0.2, '#1a1410')
    v.box(-kx - 0.1, 0, Z1 - 0.1, -kx, 1.8, Z1 + 0.1, '#5a3f26')
    v.box(kx, 0, Z1 - 0.1, kx + 0.1, 1.8, Z1 + 0.1, '#5a3f26')
    v.box(-kx - 0.1, 1.7, Z1 - 0.1, kx + 0.1, 1.8, Z1 + 0.1, '#5a3f26')
    for z in (-0.6, 0.6):
        v.box(W - 0.35, 1.1, z - 0.3, W - 0.25, 1.8, z + 0.3, '#2a3a44')
        v.box(W - 0.4, 1.05, z - 0.35, W - 0.2, 1.1, z + 0.35, '#5a3f26')
        v.box(W - 0.4, 1.8, z - 0.35, W - 0.2, 1.85, z + 0.35, '#5a3f26')
    _cati(v, -W - 0.4, W + 0.4, Z0 - 0.4, Z1 + 0.4, H, 3.1, '#9a4a32')
    v.box(0.9, 2.2, -0.9, 1.3, 3.3, -0.5, tas)
    return centre(v)


def bostan():
    """Bostan: tahta çerçeveli yükseltilmiş toprak yatağı, sıralı fidanlar."""
    v = Voxel(0.05)
    W, D = 0.8, 0.6
    v.box(-W, 0, -D, W, 0.2, D, lambda i, j, k: hexc('#4a3220') * (0.8 + 0.3 * hs(i, j, k)))
    for (a, b, c, d) in [(-W, -D, W, -D + 0.05), (-W, D - 0.05, W, D), (-W, -D, -W + 0.05, D), (W - 0.05, -D, W, D)]:
        v.box(a, 0, b, c, 0.27, d, lambda i, j, k: tahta(i, j, k, AHSAP, satir=2))
    for r in (-0.3, 0.0, 0.3):
        for x in np.arange(-0.6, 0.65, 0.2):
            v.box(x - 0.02, 0.2, r - 0.02, x + 0.03, 0.27, r + 0.03, '#3f7a2c')
    return centre(v)


def dallar():
    """Yerdeki dal demeti (6 çeşit): birkaç ince çubuk, farklı yönlerde."""
    out = []
    for s in range(6):
        v = Voxel(0.03)
        n = 3 + s % 3
        for q in range(n):
            a = (hs(q, s, 1) - 0.5) * 1.1 + (0.6 if s % 2 else 0)
            L = 0.5 + 0.4 * hs(q, s, 2)
            x0 = (hs(q, s, 3) - 0.5) * 0.3
            ca, sa = np.cos(a), np.sin(a)
            for t in np.arange(0, L, 0.03):
                col = hexc(['#6b4a2c', '#7a5634', '#5d3f25'][q % 3]) * (0.9 + 0.2 * hs(q, int(t * 30), s))
                v.put(x0 + sa * t, 0.0 + 0.03 * (q % 2), -L / 2 + ca * t, col, 0.02)
        for q in range(n):
            pass
        out.append(centre(v))
    return out


def mantarlar():
    out = []
    for s in range(2):
        v = Voxel(0.03)
        for (x, z, h, r) in [(-0.06, 0.0, 0.09, 0.07), (0.07, 0.03, 0.06, 0.05)][: 2 - 0]:
            for y in np.arange(0, h, 0.03):
                v.put(x, y, z, hexc('#e8dfc8'), 0.02)
            for i in range(-3, 4):
                for k in range(-3, 4):
                    if i * i + k * k <= 9:
                        v.put(x + i * 0.03, h, z + k * 0.03, hexc(['#c8402a', '#a8743a'][s]) * (0.9 + 0.2 * hs(i, k, s)), 0.02)
        out.append(centre(v))
    return out


def tas():
    """Yerden alınan taşlar: üç köşeli parça."""
    v = Voxel(0.045)
    T = (.60, .595, .55)
    _yontu(v, 0, 0, [((.15, 1, .1), .17), ((1, .5, 0), .17), ((-1, .4, .2), .17), ((.1, .6, 1), .15), ((0, .4, -1), .14)], T, 41)
    _yontu(v, .25, .13, [((-.1, 1, .1), .11), ((1, .5, 0), .10), ((-1, .4, 0), .10), ((0, .5, 1), .10), ((0, .4, -1), .09)], T, 44)
    _yontu(v, -.20, .20, [((.2, 1, 0), .08), ((1, .4, 0), .08), ((-1, .4, 0), .08), ((0, .4, 1), .07), ((0, .4, -1), .07)], T, 47)
    return centre(v)


def hurda():
    """Hurda yığını: paslı metal levhalar, boru ve teneke."""
    v = Voxel(0.05)
    v.box(-0.5, 0, -0.4, 0.2, 0.08, 0.3, lambda i, j, k: hexc('#7a5a44') * (0.8 + 0.3 * hs(i, j, k)))
    v.box(-0.1, 0.08, -0.2, 0.55, 0.2, 0.35, lambda i, j, k: hexc('#5b6670') * (0.8 + 0.3 * hs(i, j, k)))
    v.box(-0.4, 0.08, 0.1, 0.1, 0.22, 0.55, lambda i, j, k: hexc('#8a6a4c') * (0.8 + 0.3 * hs(i, j, k)))
    v.box(0.2, 0.2, -0.1, 0.5, 0.52, 0.2, lambda i, j, k: hexc('#9a5a38') * (0.8 + 0.3 * hs(i, j, k)))
    v.line((-0.5, 0.1, 0.5), (0.4, 0.45, -0.4), '#4a4f55', 2)
    return centre(v)


def olu_agac():
    """Kuru ağaç: çıplak gövde ve kırık dallar."""
    v = Voxel(0.06)
    for y in np.arange(0, 2.1, 0.06):
        w = 0.2 - 0.06 * min(1.0, y / 2.0)
        n = int(w / 0.06) + 1
        for i in range(-n, n + 1):
            for k in range(-n, n + 1):
                if (i * i + k * k) * 0.0036 <= w * w:
                    v.put(i * 0.06, y, k * 0.06, hexc(['#5a4a3a', '#6a5a48', '#4a3c2e'][(i + k + int(y * 8)) % 3]), 0.03)
    for (y0, dx, dz) in [(1.0, 1, 0), (1.4, -1, 0.5), (1.7, 0.4, -1)]:
        for t in np.arange(0, 0.6, 0.06):
            v.put(dx * t, y0 + t * 0.6, dz * t, hexc('#5a4a3a'), 0.02)
    return centre(v)


if __name__ == '__main__':
    m = {'home_0': baraka(), 'bed': yatak(), 'bench': tezgah(), 'fenceSeg': cit(), 'fire': ates(), 'yeniTavuk': tavuk(), 'yeniKumes': kumes(), 'chest': sandik(), 'chest2': sandik(True), 'barikat': barikat(), 'kapan': kapan(), 'alarm': alarm(), 'collector': toplayici(), 'home_1': kulube(), 'home_2': ev(), 'garden': bostan()}
    for i, t in enumerate(agac()):
        m['yeniAgac_%d' % i] = t
    for i, t in enumerate(kaya()):
        m['yeniKaya_%d' % i] = t
    for i, t in enumerate(dallar()):
        m['pickDal_%d' % i] = t
    for i, t in enumerate(mantarlar()):
        m['pickMantar_%d' % i] = t
    m['pickTas'] = tas()
    m['scrap'] = hurda()
    m['deadTree'] = olu_agac()
    yaz_glb(m, sys.argv[1])
