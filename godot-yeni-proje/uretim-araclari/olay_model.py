#!/usr/bin/env python3
"""Yol olaylarının nesneleri -> varliklar/olay.glb (kodlar/olay.gd koyar). Kök: ortası, önü +z.
python3 olay_model.py <ham.glb> ; sonra nesne_hafiflet.py 16 <ham> <hedef>"""
import sys, math
from kamp_model import Voxel, odun, bez
from voxel_modeller import hs, hexc, yaz_glb


def teker(v, x, y, z, r, yan='x', c='#6a4a2e', eksik=0):
    """çubuklu ahşap teker; yan: hangi eksene bakar"""
    n = int(r / .05) + 1
    for a in range(-n, n + 1):
        for b in range(-n, n + 1):
            d = math.hypot(a, b) * .05
            if d > r or d < r - .13 and not (d < .12 or abs(a) < 1 or abs(b) < 1 or abs(abs(a) - abs(b)) < 1): continue
            if eksik and a > 1 and b > 1: continue
            col = '#4a4d52' if d > r - .055 else c
            if yan == 'x': v.box(x, y + b * .05, z + a * .05, x + .1, y + b * .05 + .05, z + a * .05 + .05, col)
            else: v.box(x + a * .05, y, z + b * .05, x + a * .05 + .05, y + .1, z + b * .05 + .05, col)


def kervan():
    """örtülü kağnı: sol ön tekeri kırık, o yana yatmış; örtüsü yamalı ve yırtık"""
    v = Voxel(.05); Y = lambda x: .55 + .16 * (x / 1.0)      # kasa sola yatık
    for q in range(40):
        x = -1.0 + q * .05; y = round(Y(x) / .05) * .05
        v.box(x, y, -.6, x + .05, y + .1, .6, odun(4, 0))
        for z in (-.62, .57): v.box(x, y + .1, z, x + .05, y + .42, z + .05, odun(6, 0))
        if q % 13 == 2:
            for a in range(19):      # kasnak
                t = math.pi * a / 18; v.box(x, y + .4 + .75 * math.sin(t), -.6 * math.cos(t) - .03, x + .05, y + .47 + .75 * math.sin(t), -.6 * math.cos(t) + .03, '#8a6a44')
        if q < 29:      # örtü (arka tarafı yırtık, önü açık)
            for a in range(33):
                t = math.pi * a / 32
                if q > 22 and (a + q * 3) % 7 < 2 + (q - 22) // 2: continue
                R = ['#d8ccac', '#cbbd98', '#b9a986', '#a8553a' if 6 < q < 13 and 5 < a < 12 else '#d2c5a2']
                c = hexc(R[int(hs(q // 6, a // 6, 3) * 4)]) * (.86 + .14 * hs(q // 3, a // 3, 1))
                v.box(x, y + .43 + .8 * math.sin(t), -.64 * math.cos(t) - .04, x + .05, y + .5 + .8 * math.sin(t), -.64 * math.cos(t) + .04, lambda *_, c=c: c)
    teker(v, .55, .55, -.78, .5, 'z') if False else None
    for z in (-.78, .7):
        n = 11
        for a in range(-n, n + 1):
            for b in range(-n, n + 1):
                d = math.hypot(a, b) * .05
                if d > .55 or d < .42 and not (d < .13 or abs(a) < 1 or abs(b) < 1 or abs(abs(a) - abs(b)) < 1): continue
                v.box(.45 + a * .05, .55 + b * .05, z, .5 + a * .05, .6 + b * .05, z + .08, '#4a4d52' if d > .5 else '#6a4a2e')
                if z < 0: v.box(-.7 + a * .05, .5 + b * .05, z, -.65 + a * .05, .55 + b * .05, z + .08, '#4a4d52' if d > .5 else '#6a4a2e')
    for a in range(-10, 11):      # yerde yatan kırık teker
        for b in range(-10, 11):
            d = math.hypot(a, b) * .05
            if d > .52 or (a > 2 and b > 1) or d < .4 and not (d < .13 or abs(a) < 1 or abs(b) < 1): continue
            v.box(-1.0 + a * .05, .0, 1.25 + b * .05, -.95 + a * .05, .08, 1.3 + b * .05, '#4a4d52' if d > .46 else '#6a4a2e')
    v.box(1.0, .6, -.05, 1.9, .68, .05, odun(2, 0)); v.line((1.9, .62, 0), (2.25, .05, 0), '#6a4a2e'); v.box(1.75, .55, -.45, 1.85, .65, .45, odun(3, 2))
    v.box(-.5, .62, -.4, .0, .95, .1, bez('#8a4a3e', 3)); v.box(.1, .7, -.35, .55, 1.0, .2, bez('#4f6a7a', 4)); v.box(-.9, .5, .1, -.55, .85, .45, bez('#b9a071', 5))
    v.box(.95, 1.0, .4, 1.05, 1.25, .5, '#c79a32'); v.box(.92, 1.25, .37, 1.08, 1.3, .53, '#4a4d52')      # sönmüş fener
    return v


def bavul(acik=False):
    """köşeleri demirli eski tahta bavul; açıkken kapağı geride, içinde bez"""
    v = Voxel(.05); C = '#7c4a2c'
    v.box(-.45, 0, -.28, .45, .38, .28, bez(C, 2))
    for x in (-.3, .2): v.box(x, 0, -.3, x + .1, .4, .3, '#4e3018')
    for x in (-.45, .37):
        for z in (-.28, .2): v.box(x, 0, z, x + .08, .1, z + .08, '#8d8f94')
    if acik:
        v.erase(-.38, .12, -.2, .38, .4, .2)
        v.box(-.38, .1, -.2, .38, .16, .2, bez('#c9b98e', 3)); v.box(-.2, .16, -.1, .1, .22, .15, bez('#4f7a6a', 4))
        v.box(-.45, .36, -.42, .45, .95, -.3, bez(C, 6))
        for x in (-.3, .2): v.box(x, .36, -.44, x + .1, .97, -.28, '#4e3018')
    else:
        v.box(-.45, .4, -.28, .45, .5, .28, bez('#8a5634', 5))
        for x in (-.3, .2): v.box(x, .4, -.3, x + .1, .52, .3, '#4e3018')
        v.box(-.06, .3, .28, .07, .46, .33, '#c79a32'); v.box(-.15, .52, -.04, .15, .58, .04, '#3a2416')
    return v


def kulube(yanik=False):
    """bahçe kulübesi 2.6x2.2; yanikken çatısı çökmüş, kömür duvarlar"""
    v = Voxel(.05); X, D = 1.3, 1.1
    def ton(s, e):
        o_ = odun(s, e)
        if not yanik: return o_
        return lambda i, j, k: hexc('#1f1b19') * (.7 + .9 * hs(i // 2, j // 3, k // 2, s)) if hs(i // 4, j // 4, k // 4, 9) > .12 else hexc('#7a2c14')
    H = 1.75
    for q in range(-int(X / .05), int(X / .05)):      # ön ve arka duvar
        x = q * .05; tep = H if not yanik else .35 + 1.15 * hs(q // 3, 1, 4)
        v.box(x, 0, -D, x + .05, tep, -D + .1, ton(3, 1))
        if not (-.4 <= x < .4): v.box(x, 0, D - .1, x + .05, tep if not yanik else tep * .7, D, ton(5, 1))
        elif not yanik: v.box(x, 1.45, D - .1, x + .05, H, D, ton(5, 1)); v.box(x, .0, D - .06, x + .05, 1.45, D - .01, bez('#5c4028', 4))
    for q in range(-int(D / .05), int(D / .05)):
        z = q * .05; tep = H if not yanik else .3 + 1.2 * hs(q // 3, 2, 6)
        for x in (-X, X - .1): v.box(x, 0, z, x + .1, tep, z + .05, ton(6, 1))
    for x in (-X, X - .12):
        for z in (-D, D - .12): v.box(x - .02, 0, z - .02, x + .14, (H + .1) if not yanik else .9 + .8 * hs(int(x * 9), int(z * 9), 3), z + .14, ton(1, 1))
    if not yanik:
        for a in range(27):      # beşik çatı
            y = H + (a * .03 if a < 27 else 0); 
            for s in (-1, 1):
                z = s * (D + .2 - a * .05); v.box(-X - .15, y, min(z, z - s * .05), X + .15, y + .07, max(z, z - s * .05), bez('#7a4630' if (a // 4) % 2 else '#6a3a28', 3))
        for q in range(-22, 22):
            h = (1.1 - abs(q) * .05) * .6
            for x in (-X, X - .1): v.box(x, H, q * .05, x + .1, H + h, q * .05 + .05, odun(7, 1))
        for x in (-.4, .35): v.box(x, 0, D - .02, x + .05, 1.5, D + .04, '#8a6a44')
        v.box(-.4, 1.45, D - .02, .4, 1.52, D + .04, '#8a6a44'); v.box(-.4, .65, D - .02, .4, .75, D + .06, '#4a4d52'); v.box(.2, .8, D - .02, .28, .9, D + .05, '#c79a32')
        v.box(-1.05, .85, D - .02, -.6, 1.3, D + .02, '#ffb347'); v.box(.6, .85, D - .02, 1.05, 1.3, D + .02, '#ffb347')      # içerideki ateş camdan vurur
        for x in (-.85, .8): v.box(x, .85, D, x + .05, 1.3, D + .04, '#5c4028')
    else:
        for a, (x0, z0, x1, z1) in enumerate([(-1.1, -.8, .9, .5), (-.6, .7, 1.1, -.6), (-1.0, .3, .4, -.9), (.2, .9, 1.2, .1)]):      # düşen kirişler
            for q in range(30): t = q / 29; v.box(x0 + (x1 - x0) * t, .05 + a * .1 + .25 * t, z0 + (z1 - z0) * t, x0 + (x1 - x0) * t + .1, .15 + a * .1 + .25 * t, z0 + (z1 - z0) * t + .1, '#241f1c' if (q // 3) % 4 else '#8a3416')
        for q in range(110):
            x = -1.2 + 2.4 * hs(q, 1, 1); z = -1.0 + 2.0 * hs(q, 2, 1); h = .05 + .1 * hs(q, 3, 1); v.box(x, 0, z, x + .15, h, z + .15, ['#2b2724', '#3b3632', '#56504a'][q % 3])
    return v


def el_arabasi():
    """pusunun yemi: devrilmiş el arabası, saçılmış konserveler"""
    v = Voxel(.05)
    for q in range(16): v.box(-.55 + q * .05, .08 + q * .03, -.35, -.5 + q * .05, .16 + q * .03, .35, bez('#4f7a5a', 2))
    for z in (-.38, .33): v.box(-.55, .1, z, .3, .75, z + .05, bez('#456b4f', 3))
    v.box(.25, .1, -.35, .3, .75, .35, bez('#3d5f46', 4)); v.box(.3, .6, -.3, 1.05, .66, -.24, '#6f7276'); v.box(.3, .6, .24, 1.05, .66, .3, '#6f7276')
    for a in range(-4, 5):
        for b in range(-4, 5):
            if math.hypot(a, b) <= 4.3: v.box(-.8 + a * .05, .22 + b * .05, -.05, -.75 + a * .05, .27 + b * .05, .05, '#26272b' if math.hypot(a, b) > 2.6 else '#9a9ca0')
    for x, z, c in ((-.2, .6, '#b8382c'), (.15, .75, '#c79a32'), (.5, .55, '#3f7a86'), (-.6, .7, '#b8382c')): v.box(x, 0, z, x + .15, .18, z + .15, c); v.box(x, .18, z, x + .15, .2, z + .15, '#b9bcc0')
    return v


# ------------------------------------------------------------ üsteki kişilerin görevleri (kodlar/us_gorev.gd)
def kedi(yurur=False):
    """tekir kedi; oturur ya da yürür. Önü +z"""
    v = Voxel(.035); r = .035
    def tuy(i, j, k): return hexc('#8a5a34' if (k + j // 2) % 5 in (0, 1) else '#c98d4e') * (.9 + .14 * hs(i, j, k))
    ak = '#efe2cc'
    if yurur:
        v.box(-.09, .16, -.26, .09, .34, .2, tuy); v.box(-.07, .14, -.2, .07, .18, .16, ak)
        for x in (-.09, .03):
            for z, d in ((-.24, .02), (.12, -.02)): v.box(x, 0, z + d, x + .06, .18, z + d + .07, tuy); v.box(x, 0, z + d, x + .06, .04, z + d + .08, ak)
        hz, hy = .17, .28; v.line((0, .32, -.26), (0, .52, -.38), '#8a5a34', 2); v.line((0, .52, -.38), (0, .62, -.34), '#5c3a20', 2)
    else:
        for q in range(8): w = .1 - q * .005; v.box(-w, q * .042, -.16 + q * .012, w, q * .042 + .045, .1 - q * .004, tuy)
        v.box(-.05, .05, .08, .05, .28, .12, ak)
        for x in (-.09, .03): v.box(x, 0, .06, x + .06, .22, .13, tuy); v.box(x, 0, .06, x + .06, .04, .16, ak)
        hz, hy = -.03, .32; v.line((-.1, .03, -.16), (-.24, .03, -.02), '#8a5a34', 2); v.line((-.24, .03, -.02), (-.2, .03, .12), '#5c3a20', 2)
    v.box(-.11, hy, hz, .11, hy + .18, hz + .19, tuy); v.box(-.06, hy, hz + .17, .06, hy + .08, hz + .22, ak); v.box(-.018, hy + .06, hz + .21, .018, hy + .09, hz + .235, '#d98a86')
    for x in (-.11, .045): v.box(x, hy + .18, hz + .05, x + .065, hy + .23, hz + .1, tuy); v.box(x + .018, hy + .23, hz + .055, x + .05, hy + .265, hz + .09, '#5c3a20')
    for x in (-.075, .04): v.box(x, hy + .09, hz + .18, x + .036, hy + .13, hz + .2, '#9fd46a')
    return v


def kazan():
    """üç taşın üstünde düğün kazanı, kepçesi içinde"""
    v = Voxel(.05)
    for a in range(3):
        x = .42 * math.cos(a * 2.09 + .5); z = .42 * math.sin(a * 2.09 + .5); v.box(x - .13, 0, z - .13, x + .13, .28, z + .13, ['#8b8a84', '#7a7974', '#96958f'][a])
    for a in range(4): v.box(-.35 + a * .16, .02, -.2 + (a % 2) * .1, -.25 + a * .16, .1, .25, '#3a2416'); v.box(-.3 + a * .16, .1, -.05, -.22 + a * .16, .15, .1, '#ff8a2c')
    for j in range(12):
        R = .3 + .28 * math.sin(min(1, (j + 2) / 9) * math.pi / 2)
        for a in range(-13, 14):
            for b in range(-13, 14):
                d = math.hypot(a, b) * .05
                if d <= R and (d > R - .08 or j < 1): v.put(a * .05, .28 + j * .05, b * .05, '#5b5e63' if (a + b + j) % 7 else '#74777c')
                elif d <= R and j == 9: v.put(a * .05, .28 + j * .05, b * .05, ['#d9a441', '#c98c2e', '#e6c06a', '#7fa04a'][int(hs(a, b, 1) * 4)])
    for a in range(-14, 15):
        for b in range(-14, 15):
            d = math.hypot(a, b) * .05
            if .56 < d <= .66: v.put(a * .05, .88, b * .05, '#83868b')
    for x in (-.78, .68): v.box(x, .7, -.12, x + .1, .76, .12, '#3f4247')
    v.line((.1, .75, .05), (.45, 1.45, -.2), '#8a6a44', 2)
    return v


def posta():
    """apartman girişi: basamak, kapı, posta kutuları"""
    v = Voxel(.05); v.box(-.7, 0, -.1, .7, .15, .45, '#8b8a84'); v.box(-.7, .15, -.15, .7, 2.2, -.05, bez('#7d6a58', 2)); v.box(-.45, .15, -.08, .3, 1.95, .0, bez('#3f6a5a', 3))
    for x in (-.5, .3): v.box(x, .15, -.06, x + .05, 2.0, .04, '#d8ccac')
    v.box(-.5, 1.95, -.06, .35, 2.03, .04, '#d8ccac'); v.box(-.38, 1.25, -.02, .22, 1.8, .02, '#28343a'); v.box(.15, .95, .0, .22, 1.05, .05, '#c79a32')
    for q in range(3): v.box(.4, .8 + q * .3, -.05, .66, 1.05 + q * .3, .12, ['#a8402c', '#5b6a74', '#5b6a74'][q]); v.box(.45, .97 + q * .3, .12, .61, 1.0 + q * .3, .14, '#1e1a18')
    v.box(-.6, 2.2, -.2, .6, 2.27, .35, bez('#6a4a2e', 3)); v.box(-.35, .15, .1, .2, .18, .4, bez('#6a4a3a', 6))
    return v


def hat():
    """karantina hattı: kum torbaları, uyarı levhası, telsiz"""
    v = Voxel(.05)
    for q in range(3):
        for a in range(5 - q): x = -1.25 + a * .5 + q * .25; v.box(x, q * .2, -.2, x + .46, q * .2 + .19, .2, bez(['#a08a5e', '#b39c6c', '#8f7a50'][(a + q) % 3], a))
    for a in range(24): v.box(-1.4 + a * .12, .72 + .05 * (a % 2), -.24, -1.32 + a * .12, .76 + .05 * (a % 2), -.2, '#8d8f94')
    v.box(1.3, 0, -.05, 1.4, 1.9, .05, '#6f7276'); v.box(1.0, 1.2, .05, 1.75, 1.8, .1, '#d8a22c'); v.box(1.05, 1.25, .1, 1.7, 1.75, .12, '#2a2420')
    for a in range(5): v.box(1.12 + a * .1, 1.32 + abs(a - 2) * .06, .12, 1.2 + a * .1, 1.66 - abs(a - 2) * .06, .14, '#d8a22c')
    v.box(-.35, .6, -.15, .25, .95, .15, '#4d5a3c'); v.box(-.3, .65, .15, -.05, .9, .17, '#1e1a18'); v.box(.02, .78, .15, .1, .86, .19, '#c79a32'); v.box(.12, .66, .15, .2, .74, .19, '#b8382c'); v.line((.2, .95, -.1), (.35, 1.75, -.15), '#8d8f94')
    return v


def direk():
    v = Voxel(.05); v.box(-.09, 0, -.09, .09, 1.7, .09, odun(3, 1)); v.box(-.14, 0, -.14, .14, .1, .14, '#8b8a84'); v.box(-.14, 1.6, -.14, .14, 1.7, .14, odun(5, 0)); return v


def cati():
    """dört direğin taşıdığı yıkık çatı; altında alet sandığı görünür"""
    v = Voxel(.05)
    for z in (-.85, 0, .75): v.box(-1.3, 0, z, 1.3, .12, z + .1, odun(2, 0))
    for q in range(26):
        x = -1.35 + q * .104
        for a in range(18):
            if hs(q // 3, a // 3, 5) < .16: continue
            z = -1.0 + a * .11; y = .12 + .28 * (1 - abs(z) / 1.0); v.box(x, y, z, x + .1, y + .07, z + .11, ['#8a4632', '#7a3c2a', '#96503a'][int(hs(q // 2, a, 2) * 3)])
    return v


def kavanoz():
    v = Voxel(.04); v.box(-.12, 0, -.12, .12, .3, .12, '#a9c4b8'); v.box(-.08, .04, -.08, .08, .22, .125, '#d9a441'); v.box(-.1, .3, -.1, .1, .37, .1, '#b8382c'); v.box(-.09, .1, .12, .09, .22, .14, '#efe4c4')
    for a in range(22): x = .5 * math.cos(a * .286) * (.8 + .3 * hs(a, 1, 1)); z = .5 * math.sin(a * .286) * (.8 + .3 * hs(a, 2, 1)); v.box(x - .08, 0, z - .08, x + .08, .06 + .08 * hs(a, 3, 1), z + .08, '#5a4128')
    return v


if __name__ == '__main__':
    yaz_glb({'olKervan': kervan(), 'olBavul': bavul(), 'olBavulA': bavul(True), 'olKulube': kulube(), 'olKul': kulube(True), 'olAraba': el_arabasi(), 'ugKedi': kedi(), 'ugKediY': kedi(True), 'ugKazan': kazan(), 'ugPosta': posta(), 'ugHat': hat(), 'ugDirek': direk(), 'ugCati': cati(), 'ugKavanoz': kavanoz()}, sys.argv[1])
