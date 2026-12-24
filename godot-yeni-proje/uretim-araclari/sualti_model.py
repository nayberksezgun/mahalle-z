#!/usr/bin/env python3
"""Su altı haritası (Tarkan'ın batan teknesinden adanın altındaki kapağa): modeller -> varliklar/sualti.glb
Kullanım: python3 sualti_model.py <ham.glb>; sonra nesne_hafiflet.py 14. Kablo, yosun, kaya, tekne: tekne_model.py"""
import sys, math
from voxel_modeller import hs, hexc, yaz_glb
from bina_model import Voxel, yazi, lek
from tekne_model import T, PIR
PAS = lambda c='#7c4a34', s=0, y=.16: (lambda i, j, k: hexc('#4f7a63' if hs(i // 3, j // 2, k // 3, s + 9) < y * .6 else ('#b0653a' if hs(i // 2, j // 3, k // 2, s + 4) < y else c)) * (.72 + .36 * round(hs(i // 2, j // 2, k // 2, s) * 3) / 3))
CEL = lambda s=0: PAS('#66757a', s, .10)


def cayir(s):      # deniz çayırı (Posidonia): uzun şerit yapraklar
    v = Voxel(.1)
    for q in range(11):
        x, z = (hs(q, 1, 1, s) - .5) * 1.5, (hs(q, 2, 1, s) - .5) * 1.5; h = 4 + int(hs(q, 3, 1, s) * 6); yon = 1 if hs(q, 4, 1, s) > .5 else -1; c = ('#4c8a4a', '#6aa04a', '#3f7a52', '#8a9a48')[q % 4]
        for j in range(h):
            d = yon * .1 * round((j / h) ** 2 * 2); v.box(x + d, j * .1, z, x + d + .1, j * .1 + .1, z + .1, lambda i, jj, k, c=c, h=h: hexc(c) * (.62 + .55 * jj / h))
    return v


def yelpaze(s, c, c2):   # gorgonya: yelpaze gibi dallanan mercan
    v = Voxel(.1); v.box(-.2, 0, -.2, .2, .1, .2, '#7a7466')
    def dal(x, y, a, b, n):
        for t in range(int(b)):
            x += math.cos(a) * .1; y += math.sin(a) * .1; v.box(round(x, 1), round(y, 1), 0, round(x, 1) + .1, round(y, 1) + .1, .1, lambda i, j, k: hexc(c if hs(i, j, k, s) < .7 else c2) * (.75 + .03 * min(j, 11)))
        if n:
            for q in (-.55, .1, .6): dal(x, y, a + q + (hs(n, int(b), int(q * 9), s) - .5) * .4, b * .72, n - 1)
    dal(0, 0, math.pi / 2, 4.5, 3); return v


def sunger(s):
    v = Voxel(.1)
    for q in range(4):
        x, z = (hs(q, 1, 3, s) - .5) * .9, (hs(q, 2, 3, s) - .5) * .7; h = .3 + round(hs(q, 3, 3, s) * 5) / 10; c = ('#d8903a', '#c9b04a', '#a8586a')[(q + s) % 3]
        v.box(x - .1, 0, z - .1, x + .2, h, z + .2, T(c, q, .74, .34, 2)); v.erase(x, h - .1, z, x + .1, h, z + .1)
    return v


def midye(s):      # midyeli küçük taş, denizyıldızı
    v = Voxel(.1); v.box(-.4, 0, -.3, .4, .2, .3, T('#6c7772', s)); v.box(-.3, .2, -.2, .2, .3, .2, T('#5f6b68', s + 1))
    for q in range(16):
        x, z = (hs(q, 1, 5, s) - .5) * .8, (hs(q, 2, 5, s) - .5) * .6; v.box(x, .2, z, x + .1, .3 + .1 * (q % 2), z + .1, '#23263a' if q % 3 else '#3a3f58')
    for a, b in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1), (2, 0), (-2, -1), (1, 2), (-1, 2)): v.box(.7 + a * .1, 0, .3 + b * .1, .8 + a * .1, .1, .4 + b * .1, '#e0663a')
    return v


def amfora(s):
    """antik batıktan kalma amfora yığını"""
    v = Voxel(.1); C = lambda q: (lambda i, j, k: hexc('#b0704a' if hs(i // 2, j // 2, k // 2, q) < .8 else '#6f8a68') * (.76 + .32 * hs(i, j // 2, k, q)))
    for q in range(7):
        x, z = (hs(q, 1, 7, s) - .5) * 2.4, (hs(q, 2, 7, s) - .5) * 1.7; b = .8 + .3 * hs(q, 3, 7, s)
        if q % 3 == 0:     # ayakta
            for j in range(int(b * 10)):
                u = j / (b * 10); r = .1 + .16 * math.sin(math.pi * min(1, u * 1.25)) if u < .8 else .08
                v.box(x - r, j * .1, z - r, x + r, j * .1 + .1, z + r, C(q))
            v.box(x - .2, b - .3, z, x + .2, b - .2, z + .1, C(q))
        else:              # yan yatmış, yarı gömülü
            for j in range(int(b * 10)):
                u = j / (b * 10); r = .1 + .16 * math.sin(math.pi * min(1, u * 1.25)) if u < .8 else .08
                if q % 2: v.box(x + j * .1, 0, z - r, x + j * .1 + .1, r * 1.7, z + r, C(q))
                else: v.box(x - r, 0, z + j * .1, x + r, r * 1.7, z + j * .1 + .1, C(q))
    return v


def can():
    """dalgıç çanı: tavanı kubbeli çelik oda, altı açık, içeride hava, bank ve lamba; zincirden sarkar"""
    v, L = Voxel(.1), Voxel(.1); f = CEL(3)
    for j in range(5, 28):
        y = j * .1; r = 1.3 if j < 20 else 1.3 * math.sqrt(max(0, 1 - ((j - 19) / 9) ** 2)); n = int(r * 10) + 1
        for a in range(-n, n):
            for b in range(-n, n):
                q = math.hypot(a + .5, b + .5) * .1
                if q <= r and (q > r - .17 or j > 24): v.box(a * .1, y, b * .1, a * .1 + .1, y + .1, b * .1 + .1, '#c9a23c' if j in (6, 7, 19) and q > r - .1 else f)
    v.erase(-.4, .5, .9, .4, 1.9, 1.5)                                                                 # giriş
    for x in (-.5, .4): v.box(x, .5, 1.15, x + .1, 2.0, 1.35, '#c9a23c')
    v.box(-.5, 1.9, 1.15, .5, 2.0, 1.35, '#c9a23c')
    for s in (-1, 1):                                                                                   # lombozlar
        L.box(1.2 * s - .1, 1.2, -.2, 1.2 * s + .2 * (s > 0), 1.6, .2, '#ffe2a0')
        for q in ((-.3, 1.1, .3, 1.2), (-.3, 1.6, .3, 1.7)): v.box(1.3 * s - .1, q[1], q[0], 1.3 * s + .1, q[3], q[2], '#c9a23c')
    L.box(-.2, 2.2, -.2, .2, 2.4, .2, '#ffe9b0'); v.box(-.9, .8, -1.0, .9, 1.0, -.6, '#6e4a2c')
    for a, b in ((-1, -1), (1, -1), (-1, 1), (1, 1)): v.box(a * .9 - .1, 0, b * .9 - .1, a * .9 + .1, .6, b * .9 + .1, CEL(5)); v.box(a * .9 - .3, 0, b * .9 - .3, a * .9 + .3, .1, b * .9 + .3, CEL(6))
    for j in range(28, 62): v.box(-.1 if j % 4 < 2 else 0, j * .1, 0 if j % 4 < 2 else -.1, .1 if j % 4 < 2 else .1, j * .1 + .1, .1, '#4d5557' if j % 4 < 2 else '#5f686a')
    for x in (-1.7, 1.5): v.box(x, 0, -.5, x + .3, 1.2, -.2, T('#c98a2e', 4)); v.box(x, 1.2, -.4, x + .2, 1.3, -.3, '#3a3d3e')      # yedek tüpler
    return v, L


def govde_yari(z, L, G):      # şilep gövdesinin yarı eni: burun -L/2 tarafında
    u = (z + L / 2) / 4.2
    return G * math.sin(min(1, max(0.02, u)) * math.pi / 2) ** .7


def silep(kic):
    """ortadan kırılmış kömür şilebi: kic=False burun yarısı, True köprü üstü ve baca"""
    v, I = Voxel(.2), Voxel(.2); L, G, H = 9.0, 2.6, 2.6; n = int(L / .2)
    kir = '#7a4632'; ust = '#5c6a66'
    for a in range(n):
        z = -L / 2 + a * .2; w = G if kic else govde_yari(z, L, G)
        if kic and z > L / 2 - 1.6: w = G * (1 - .35 * ((z - L / 2 + 1.6) / 1.6) ** 2)
        kop = (z > L / 2 - 1.4) if not kic else (z < -L / 2 + 1.4)      # kırık uç: tırtıklı saç
        m = max(1, round(w / .2)); h = H + (0 if kic else .9 * max(0, (-z - 2) / 2.5) ** 2)
        for j in range(int(h / .2)):
            y = j * .2; mm = max(1, round(m * (.72 + .28 * min(1, j / 4))))
            if kop and hs(a, j // 2, 3, 5) < .45: continue
            for s in (-1, 1):
                if hs(a // 4, j // 3, s + 2, 8) > .93: continue         # saçta delik
                x = (mm - 1) * .2 if s > 0 else -mm * .2
                v.box(x, y, z, x + .2, y + .2, z + .2, PAS(kir if j < 7 else ust, 3, .2))
        if not kop or hs(a, 1, 1) > .4: v.box(-m * .16, 0, z, m * .16, .2, z + .2, PAS('#5a3a2c', 5))
        ambar = -1.8 < z < 2.6 if not kic else z < .4                  # açık ambar
        for i in range(-m + 1, m - 1):
            if ambar and abs(i + .5) * .2 < 1.5: continue
            if kop and hs(i // 2, a, 7) < .5: continue
            if hs(i // 3, a // 3, 6) > .94: continue
            v.box(i * .2, H - .4, z, i * .2 + .2, H - .2, z + .2, PAS('#6d5a44', 7, .2))
        if a in (0, n - 1) and (a == 0) != kic:
            v.box(-m * .2, 0, z, m * .2, h, z + .2, PAS(kir, 8))
    if not kic:
        for i in range(34):                                             # ambardaki kömür
            x, z = (hs(i, 1, 1) - .5) * 2.8, (hs(i, 2, 1) - .4) * 3.6; h = .3 + .9 * hs(i, 3, 1); v.box(x - .3, .2, z - .3, x + .3, .2 + h, z + .3, T('#24282a', i))
        v.box(-.2, H - .2, -2.8, .2, H + 2.2, -2.4, PAS('#6d6a5c', 2)); v.line((0, H + 2.0, -2.6), (1.6, .6, 1.4), '#4a4438'); v.box(-1.0, H - .2, -3.2, -.6, H + .2, -2.8, PAS('#4f5a58')); v.box(.6, H - .2, -3.2, 1.0, H + .2, -2.8, PAS('#4f5a58'))
    else:
        v.box(-1.8, H - .2, .8, 1.8, H + 1.6, 3.4, PAS('#a9a48e', 4, .2)); v.erase(-1.6, H, 1.0, 1.6, H + 1.4, 3.2); v.box(-2.0, H + 1.6, .6, 2.0, H + 1.8, 3.6, PAS('#6d6a5c', 5, .2))
        for x in (-1.2, -.2, .8): v.erase(x, H + .6, .6, x + .6, H + 1.2, 1.0)
        for z in (1.4, 2.4):
            for x in (-1.8, 1.6): v.erase(x, H + .6, z, x + .2, H + 1.2, z + .6)
        v.erase(-.4, H - .2, 3.2, .4, H + 1.2, 3.4)
        v.box(-.6, H + 1.8, 2.0, .6, H + 3.6, 3.0, PAS('#8a3a2c', 6, .2)); v.box(-.6, H + 3.0, 2.0, .6, H + 3.2, 3.0, '#d8d0b4'); v.box(-.6, H + 3.6, 2.0, .6, H + 3.8, 3.0, '#23282a')
        for i in range(10): x, z = (hs(i, 5, 1) - .5) * 2.6, -4.2 + 3.4 * hs(i, 6, 1); v.box(x - .3, .2, z - .3, x + .3, .4 + .5 * hs(i, 7, 1), z + .3, T('#24282a', i))
    return v


def kafes(acik):
    """B-7 kafesi: kalın demir, üstte etiket ve yeşil lamba"""
    v, L = Voxel(.1), Voxel(.1); f = CEL(11 + acik)
    v.box(-1.2, 0, -1.2, 1.2, .1, 1.2, f); v.box(-1.2, 2.1, -1.2, 1.2, 2.3, -1.0, f); v.box(-1.2, 2.1, 1.0, 1.2, 2.3, 1.2, f); v.box(-1.2, 2.1, -1.2, -1.0, 2.3, 1.2, f); v.box(1.0, 2.1, -1.2, 1.2, 2.3, 1.2, f)
    for q in range(-11, 12, 3):
        x = q * .1
        for a in ((x, -1.2), (x, 1.1), (-1.2, x), (1.1, x)):
            if acik and a[1] == 1.1 and abs(x) < .9: continue
            v.box(a[0], .1, a[1], a[0] + .1, 2.1, a[1] + .1, f)
        v.box(x, 2.2, -1.1, x + .1, 2.3, 1.1, f)
    for a, b in ((-1.2, -1.2), (1.0, -1.2), (-1.2, 1.0), (1.0, 1.0)): v.box(a, 0, b, a + .2, 2.3, b + .2, '#c9a23c' if hs(int(a * 10), int(b * 10), 1) > .4 else f)
    if acik:                                                            # kapı içeriden kırılmış, yerde
        for q in range(-8, 9, 3): v.box(q * .1, 0, 1.6, q * .1 + .1, .1, 3.2, f)
        v.box(-.9, 0, 1.5, 1.0, .1, 1.7, f); v.box(-.9, 0, 3.1, 1.0, .1, 3.3, f); v.line((.9, 1.8, 1.1), (1.5, 1.0, 1.7), '#5f686a')
    v.box(-.5, 1.55, 1.2, .5, 2.05, 1.3, '#1f3a34')
    L.box(-.15, 2.3, .95, .15, 2.45, 1.2, '#ff5a3a' if acik else '#7af0a0'); return v, L


def lamba():
    """Ana Merkez'in dip lambası"""
    v, L = Voxel(.1), Voxel(.1); v.box(-.3, 0, -.3, .3, .2, .3, CEL(2)); v.box(-.1, .2, -.1, .1, 2.0, .1, CEL(3)); v.box(-.3, 2.0, -.3, .3, 2.1, .3, CEL(4)); v.box(-.3, 2.5, -.3, .3, 2.6, .3, CEL(5))
    for a, b in ((-.3, -.3), (.2, -.3), (-.3, .2), (.2, .2)): v.box(a, 2.1, b, a + .1, 2.5, b + .1, CEL(6))
    L.box(-.2, 2.1, -.2, .2, 2.5, .2, '#bff7d0'); return v, L


def kapak():
    """su altı kapağı: kayaya gömülü beton çerçeve, çarklı yuvarlak çelik kapı, kırmızı lambalar (yüz +z)"""
    v, L = Voxel(.1), Voxel(.1); bt = lek('#8a8f86', 3, .8, .24)
    v.box(-3.4, 0, -1.2, 3.4, 4.2, 0, bt); v.box(-3.6, 0, 0, -2.6, 3.8, .5, bt); v.box(2.6, 0, 0, 3.6, 3.8, .5, bt); v.box(-3.6, 3.4, 0, 3.6, 4.2, .6, bt); v.box(-3.4, 0, 0, 3.4, .3, 1.4, bt); v.box(-2.4, 0, 1.4, 2.4, .1, 2.2, bt)
    for i in range(-36, 36, 3):
        if (i // 3) % 2: v.box(i * .1, 3.4, .6, i * .1 + .3, 3.6, .7, '#d8b03a')
        else: v.box(i * .1, 3.4, .6, i * .1 + .3, 3.6, .7, '#23282a')
    for a in range(-17, 17):
        for b in range(-17, 17):
            q = math.hypot(a + .5, b + .5); x, y = a * .1, 1.8 + b * .1
            if q <= 16.5: v.box(x, y, 0, x + .1, y + .1, .2 if q > 14 else (.3 if q < 12.6 else .1), ('#c9a23c' if hs(a, b, 1) < .85 else '#8a5a34') if 14 < q else PAS('#59686c', 7, .12))
            if 4.4 <= q <= 6 or (q < 5 and (abs(a + .5) < 1 or abs(b + .5) < 1)): v.box(x, y, .4, x + .1, y + .1, .5, '#a83a2c')
            if q < 1.6: v.box(x, y, .3, x + .1, y + .1, .6, '#5f686a')
    for q in range(8): a = q * math.pi / 4 + .39; x, y = round(math.cos(a) * 11) / 10, 1.8 + round(math.sin(a) * 11) / 10; v.box(x - .1, y - .1, .3, x + .1, y + .1, .4, '#8d9296')
    yazi(v, 'HERMES', 0, 3.72, .6, '#d8dccf', .1)
    for s in (-1, 1): L.box(3.1 * s - .2, 2.6, .5, 3.1 * s + .2, 3.0, .7, '#ff4a2a'); v.box(3.1 * s - .3, 3.0, .5, 3.1 * s + .3, 3.1, .8, '#5f686a')
    for x in (-2.9, 2.7): v.box(x, .3, .5, x + .2, 2.4, .7, PAS('#5f6c70', 4))
    return v, L


def bacali_kaya():     # hava bacası: dipten kabarcık çıkan oyuk taş
    v = Voxel(.1)
    for j in range(5):
        r = .7 - j * .09
        for a in range(-8, 8):
            for b in range(-8, 8):
                q = math.hypot(a + .5, b + .5) * .1 + (hs(a // 2, j, b // 2) - .5) * .16
                if .16 < q < r: v.box(a * .1, j * .1, b * .1, a * .1 + .1, j * .1 + .1, b * .1 + .1, lambda i, jj, k: hexc('#9aa79a' if jj > 3 else '#7d8a82') * (.74 + .36 * hs(i // 2, jj, k // 2, 6)))
    v.box(-.2, 0, -.2, .2, .1, .2, '#12242a'); return v


def capa():
    v = Voxel(.1); f = PAS('#5f5248', 4, .25); v.box(-.1, .1, -1.6, .1, .3, 1.2, f); v.box(-.7, .1, -1.5, .7, .3, -1.3, f); v.box(-1.0, .1, .9, 1.0, .4, 1.2, f)
    for s in (-1, 1): v.box(s * 1.0 - .1, .1, .3, s * 1.0 + .1, .4, 1.1, f); v.box(s * 1.0 - .3, .1, .2, s * 1.0 + .3, .3, .5, f)
    for q in range(22): x = -.1 + math.sin(q * .5) * .5; v.box(x, 0, -1.8 - q * .2, x + .2, .12, -1.7 - q * .2 + (.05 if q % 2 else 0), '#5a5048')
    return v


def ag():      # hayalet ağ: iki kaya arasında asılı, şamandıralı
    v = Voxel(.1)
    for i in range(-24, 25):
        ust = 1.9 - .5 * (1 - (i / 24) ** 2) - .15 * hs(i // 3, 1, 1)
        for j in range(int(ust * 10)):
            if (i + j) % 4 == 0 or (i - j) % 4 == 0:
                if hs(i // 5, j // 4, 2, 6) > .8: continue
                v.box(i * .1, j * .1, .1 * round(math.sin(i * .3)), i * .1 + .1, j * .1 + .1, .1 * round(math.sin(i * .3)) + .1, '#5c8a78' if hs(i, j, 1) < .7 else '#3f6a5a')
        if i % 6 == 0: v.box(i * .1 - .1, ust, -.1, i * .1 + .1, ust + .2, .1, '#d86a2e')
    return v


def variller():
    v = Voxel(.1)
    for x, z, yat, c in ((-.7, -.2, 0, '#3f6a72'), (.1, -.5, 0, '#c9a23c'), (.5, .6, 1, '#3f6a72')):
        for a in range(-3, 3):
            for b in range(-3, 3):
                if math.hypot(a + .5, b + .5) > 2.9: continue
                if yat: v.box(x - .45, .3 + b * .1, z + a * .1, x + .45, .4 + b * .1, z + a * .1 + .1, PAS(c, 5, .2))
                else: v.box(x + a * .1, 0, z + b * .1, x + a * .1 + .1, .9, z + b * .1 + .1, PAS(c, 6, .2))
    return v


def balik(c, k):
    v = Voxel(.05); v.box(-.05, 0, -.15, .05, .15, .15, c); v.box(-.05, .05, .15, .05, .1, .2, c); v.box(-.05, 0, -.25, .05, .15, -.2, k); v.box(-.05, .05, -.2, .05, .1, -.15, c); v.box(-.05, .1, .05, .05, .15, .1, '#101418'); return v


def deniz_anasi():
    v = Voxel(.05)
    for a in range(-5, 5):
        for b in range(-5, 5):
            q = math.hypot(a + .5, b + .5)
            if q < 4.9: v.box(a * .05, .3 - (.05 if q > 3.5 else 0), b * .05, a * .05 + .05, .4 - (.05 if q > 3.5 else 0), b * .05 + .05, '#d8c8f0' if q > 3.5 else '#b8a0e8')
            if 2 < q < 3.6 and (a + b) % 3 == 0:
                for j in range(6 + (a * b) % 4): v.box(a * .05, .25 - j * .05, b * .05, a * .05 + .05, .3 - j * .05, b * .05 + .05, '#a890d8')
    return v


if __name__ == '__main__':
    M = {'suCayir0': cayir(1), 'suCayir1': cayir(4), 'suCayir2': cayir(9), 'suYelpaze0': yelpaze(1, '#c8384a', '#e87a5a'), 'suYelpaze1': yelpaze(3, '#d8a83a', '#f0d070'), 'suSunger0': sunger(1), 'suSunger1': sunger(2), 'suMidye': midye(1),
         'suAmfora0': amfora(1), 'suAmfora1': amfora(4), 'suBurun': silep(False), 'suKic': silep(True), 'suBaca': bacali_kaya(), 'suCapa': capa(), 'suAg': ag(), 'suVaril': variller(),
         'suBalik0': balik('#c8d4d8', '#e0b040'), 'suBalik1': balik('#e07a3a', '#f0c060'), 'suAna': deniz_anasi()}
    for ad, r in (('suCan', can()), ('suKafes', kafes(0)), ('suKafesA', kafes(1)), ('suLamba', lamba()), ('suKapak', kapak())): M[ad], M[ad + 'L'] = r
    yaz_glb(M, sys.argv[1])
