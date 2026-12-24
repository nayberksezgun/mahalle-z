#!/usr/bin/env python3
"""Sessiz Vadi (çamlı dağ vadisi) modelleri -> varliklar/vadi.glb. Kök: ön cephenin ortası, bina -z yönünde, önü +z. Kullanım: python3 vadi_model.py <ham.glb>; sonra nesne_hafiflet.py 14"""
import sys, math
from voxel_modeller import hexc, yaz_glb
import celik_model as CM, sanat_model as SM, hapis_model as HM
from ada_model import kucukler, hs, KR, BT, ONB, cam, silindir, HARF
import kasaba_model as KS
from sehir_model import doldur
from bina_model import Voxel, siva, yazi, kapi
HARF.update({'Ü': '101 000 101 101 111'.split(), 'İ': '1 0 1 1 1'.split(), 'Ğ': '111 000 101 101 111'.split()})
sil, CL, boru, MOZ, KAY, kemer = CM.sil, CM.CL, CM.boru, SM.MOZ, SM.KAY, SM.kemer
TAHTA = lambda c='#7a5236', s=0, e=3: (lambda i, j, k: hexc(c) * (.62 if j % e == 0 else .84 + .28 * hs((i + k) // 9, j // e, 0, s)))      # yatay tahta kaplama
DIK = lambda c='#6a4630', s=0: (lambda i, j, k: hexc(c) * (.66 if (i + k) % 4 == 0 else .84 + .26 * hs((i + k) // 4, j // 12, 1, s)))      # dik tahta
CA = {'k': lambda s: KR(s, '#8f4634'), 's': lambda s: KAY(s), 'm': lambda s: (lambda i, j, k: hexc('#5a4a3a' if hs(i // 3, j // 2, k // 3, s) < .86 else '#5c6a3c') * (.72 + .34 * hs(i // 3, j, k // 2, s)))}


def besik(v, W, D, y, h, f, s=0, sac=.6, ucgen=None, on=0):
    """beşik çatı: mahya x boyunca (on=0) ya da z boyunca (on=1); geniş saçak, uçları açık"""
    n = int(round(h / .1)); t = .45
    for q in range(n):
        y0, y1 = y + q * .1, y + q * .1 + .1
        if on:
            a = (W + sac) * (1 - q / n); b = W * (1 - q / n)
            if ucgen and b > .1: v.box(-b, y0, -D, b, y1, 0, ucgen)
            for g in (-1, 1): v.box(*sorted((g * a, g * max(0, a - t)))[:1], y0, -D - .3, sorted((g * a, g * max(0, a - t)))[1], y1, .5, f)
        else:
            a = (D / 2 + sac) * (1 - q / n); b = D / 2 * (1 - q / n); m = -D / 2
            if ucgen and b > .1: v.box(-W, y0, m - b, W, y1, m + b, ucgen)
            for g in (-1, 1): e = sorted((m + g * a, m + g * max(0, a - t))); v.box(-W - .4, y0, e[0], W + .4, y1, e[1], f)
    if on: v.box(-.1, y + h - .05, -D - .35, .1, y + h + .1, .55, '#3f3026')
    else: v.box(-W - .45, y + h - .05, -D / 2 - .1, W + .45, y + h + .1, -D / 2 + .1, '#3f3026')


def baca(v, x, z, y0, y1): v.box(x, y0, z, x + .6, y1, z + .6, MOZ('#8f8578', 5)); v.box(x - .1, y1, z - .1, x + .7, y1 + .12, z + .7, '#5f5a52')


def balkon(v, x0, x1, y, z, c='#6a4630', ciz=1):
    v.box(x0, y, 0, x1, y + .12, z, c); v.box(x0, y + .8, z - .1, x1, y + .9, z, c); [v.box(x0 + q * .2, y + .1, z - .08, x0 + q * .2 + .1, y + .8, z - .02, c) for q in range(int((x1 - x0) / .2))]
    [v.box(x, 0 if ciz else y - .8, z - .15, x + .15, y, z, c) for x in (x0, x1 - .15)]; [v.box(x0 + .3 + q * .5, y + .9, z - .02, x0 + .6 + q * .5, y + 1.1, z + .16, ('#c8405a', '#d8a030', '#c86a3a')[q % 3]) for q in range(int((x1 - x0) / .55))]


def odun(v, x0, x1, z, h): [boru(v, (x0 + q * .22 + (r % 2) * .1, .1 + r * .2, z), (x0 + q * .22 + (r % 2) * .1, .1 + r * .2, z + .6), .1, ('#8f6c48', '#7a5a3c', '#a5825a')[(q * 3 + r) % 3]) for q in range(int((x1 - x0) / .22)) for r in range(int(h / .2))]


def ev(s=0):
    """yamaç evi: taş zemin kat, ahşap üst kat, derin saçak, balkon, odun yığını"""
    v = Voxel(.1); W, D = (2.6, 2.4, 2.9, 2.2)[s % 4], (4.2, 4.4, 4.0, 3.8)[s % 4]; t = MOZ(('#8f8b82', '#9a9384', '#858078', '#958e80')[s % 4], s); u = [TAHTA('#7a5236', s), DIK('#6a4630', s), siva('#d8cfb8', ('#a08c70',), s + 3, .05), TAHTA('#8f6a48', s)][s % 4]; ah = '#4f3626'; K = ('#4a6a4a', '#8a3a2c', '#3f6078', '#5a4a3a')[s % 4]; f = CA['kmsk'[s % 4]](s)
    v.box(-W, 0, -D, W, 1.9, 0, t); v.box(-W, 1.9, -D, W, 3.9, 0, u); v.box(-W - .08, 1.85, -D - .05, W + .08, 2.0, .08, ah); [v.box(x, 1.9, z, x + .14, 3.9, z + .14, ah) for x in (-W - .04, W - .1) for z in (-D - .04, -.1)]
    besik(v, W, D, 3.9, (1.8, 2.3, 1.7, 1.9)[s % 4], f, s, .7, u if s % 4 != 2 else DIK('#6a4630', 9), s % 2); baca(v, W - 1.3, -D + .9, 4.2, 6.2)
    px = (-1.5, 0, .9, -.9)[s % 4]; kapi(v, px, 1.0, 1.6, 0, K); [cam(v, x, .7, 0, .6, .7, kep=None, cer=ah) for x in ((.4, 1.4), (-1.9, 1.3), (-2.3, -1.1), (.5,))[s % 4]]
    [cam(v, x, 2.5, 0, .55, .85, kep=K, cer='#e2dac6') for x in ((-1.9, -.3, 1.3), (-1.6, 1.05), (-2.2, -.3, 1.6), (-1.4, .8))[s % 4]]
    if s % 4 in (0, 2): balkon(v, -W, W, 1.95, 1.0)
    else: balkon(v, -1.0, 1.0, 1.95, .9, ciz=0)
    if s % 2: cam(v, -.3, 4.3, 0, .6, .6, kep=None, cer='#e2dac6')
    for T, a in ((W, 1), (-W, -1)): [cam(v, z, 2.5, T, .55, .85, 'x', None, '#e2dac6', ac=a) for z in (-3.2, -1.5)]
    odun(v, W + .05, W + .9, -2.6, 1.3) if s % 2 == 0 else odun(v, -W + .1, -W + .9, .1, .9)
    if s % 4 == 3: [v.box(-W - .02 + .1 * 0, y, z, -W - .0, y + .3, z + .4, '#4c6a34') for y, z in ((1, -2),)]
    doldur(v); return v


def ev_yikik():
    v = ev(2); v.erase(-.2, 2.1, -4.8, 3.6, 6.4, 1.2); v.box(-.2, 1.95, -4.0, 2.9, 2.1, 0, '#17130f'); [v.line((.2 + q * .6, 2.0, -3.6 + q * .5), (.6 + q * .5, 3.6 - q * .3, -2 + q * .3), '#2e231b', 2) for q in range(5)]; [v.box(x, 0, z, x + .5, .3 * hs(q, 5) + .1, z + .45, MOZ('#858078', 2)) for q in range(26) for x, z in ((hs(q, 1) * 3.6, .1 + hs(q, 2) * 1.8),)]; return v


def apart(s=0):
    """üç katlı kasaba apartmanı: taş zemin, ahşap çıkmalı katlar"""
    v = Voxel(.1); W, D = (3.0, 3.4)[s], 4.5; u = [siva('#c9b48f', ('#96794e',), 21, .06), TAHTA('#6f4c34', 22)][s]; ah = '#4f3626'; K = ('#4a6a4a', '#8a3a2c')[s]; v.box(-W, 0, -D, W, 2.1, 0, MOZ('#8f8b82', 30 + s)); v.box(-W, 2.1, -D, W, 6.6, .5, u); [v.box(-W - .06, y, -D - .05, W + .06, y + .14, .58, ah) for y in (2.05, 4.3)]
    besik(v, W, D + .5, 6.6, 2.0, CA['ks'[s]](30 + s), 0, .7, DIK('#6a4630', 9), 1); v.box(-W, 6.6, 0, W, 6.7, .5, ah); baca(v, W - 1.4, -3.6, 7.0, 9.0); kapi(v, 0, 1.2, 1.8, 0, K); [cam(v, x, .7, 0, .8, .9, kep=None, cer=ah) for x in (-2.4, 1.6)]
    for y in (2.8, 5.0): [cam(v, x, y, .5, .6, .9, kep=K, cer='#e2dac6') for x in (-2.4, -.9, .4, 1.8)]; [cam(v, z, y, W * a, .6, .9, 'x', None, '#e2dac6', ac=a) for z in (-3.6, -1.8) for a in (1, -1)]
    cam(v, -.35, 7.2, 0.02 + .5 * 0, .7, .7, kep=None, cer='#e2dac6'); doldur(v); return v


def kamu(W, D, H, ad, s=0, kap='k', kat=2, kule=False, kapilar=None):
    """kasaba boyunda resmî bina: taş söveli sıva, kırma değil beşik çatı, ortada alınlık, tabela"""
    v, L = Voxel(.1), Voxel(.1); S = siva(('#ddd5c2', '#c9bfa4', '#b9685a', '#c4b896')[s], ('#a08c70', '#8f7a5c'), 40 + s, .05); ah = '#4f3626'; T = MOZ('#8f8b82', 41 + s); v.box(-W, 0, -D, W, H, 0, S); v.box(-W - .06, 0, -D - .05, W + .06, .8, .08, T); [v.box(x, 0, -.1, x + .35, H, .1, T) for x in (-W - .05, W - .3)]; v.box(-W - .1, H - .15, -D - .1, W + .1, H, .12, '#c4bca8')
    besik(v, W, D, H, 1.9, CA[kap](40 + s), 0, .6, S, 0); G = 1.9; v.box(-G, 0, 0, G, H + .2, .5, S); [v.box(x, 0, .4, x + .3, H + .2, .6, T) for x in (-G - .05, G - .25)]
    for q in range(16): u = G + .4 - q * .145; v.box(-u, H + .2 + q * .1, -D / 2, u, H + .3 + q * .1, .8, CA[kap](44 + s)); w = G * (1 - q / 16); v.box(-w, H + .2 + q * .1, .45, w, H + .3 + q * .1, .5, S)
    if kapilar: [(v.box(x - 1.2, 0, .02 if abs(x) > G else .5, x + 1.2, 2.7, .12 if abs(x) > G else .6, ah), v.box(x - 1.05, 0, .04 if abs(x) > G else .52, x + 1.05, 2.5, .16 if abs(x) > G else .64, lambda i, j, k: hexc('#a83a2e') * (.7 if j % 6 == 0 or i % 11 == 0 else 1)), [v.box(x - .8 + q * .6, 1.6, .16 if abs(x) > G else .64, x - .5 + q * .6, 2.0, .18 if abs(x) > G else .66, '#22303a') for q in range(3)]) for x in kapilar]
    else: v.box(-.9, 0, .5, .9, 2.4, .6, T); v.box(-.7, 0, .52, .7, 2.2, .66, DIK('#5a3c2a', 4)); v.box(-.05, .1, .6, .05, 2.1, .7, '#2e231b'); v.box(-1.3, 2.5, .5, 1.3, 2.62, 1.3, ah)
    for y in [.95 + 2.3 * q for q in range(kat)]:
        for x in [a * (G + .75 + b * 1.3) for a in (-1, 1) for b in range(int((W - G - .5) / 1.3))]:
            if kapilar and y < 2 and any(abs(x - k) < 1.7 for k in kapilar): continue
            cam(v, x - .35, y, 0, .7, 1.1, kep=None, cer='#efe8d6')
        y > 2 and [cam(v, x, y, .5, .6, 1.1, kep=None, cer='#efe8d6') for x in (-1.3, .7)]
        [cam(v, z, y, W * a, .7, 1.1, 'x', None, '#efe8d6', ac=a) for z in [-1.3 - q * 1.7 for q in range(int((D - 1) / 1.7))] for a in (1, -1)]
    tw = len(ad) * .4 / 2 + .25; v.box(-tw, round(H + .3, 1), .8, tw, round(H + 1.1, 1), .9, '#23383a'); yazi(L, ad, 0, round(H + .5, 1), .9, '#ffe6b0', .1); L.box(-.12, 2.3, .8, .12, 2.5, 1.0, '#ffcf80')
    if ad == 'BELEDİYE':      # telsiz direği: kafes, çanak, tepede kırmızı lamba
        x, z = 2.6, -2.8; y0 = H + 1.2
        for q in range(34):
            w_ = .34 - q * .007; y = y0 + q * .1
            for a, b in ((-1, -1), (1, -1), (-1, 1), (1, 1)): v.box(x + a * w_ - .05, y, z + b * w_ - .05, x + a * w_ + .05, y + .1, z + b * w_ + .05, '#8d938f' if q // 5 % 2 else '#a8483c')
            if q % 5 == 0: v.box(x - w_, y, z - w_, x + w_, y + .1, z + w_, lambda i, j, k: '#6d7370' if (i + k) % 2 else None)
        v.box(x - .05, y0 + 3.4, z - .05, x + .05, y0 + 4.3, z + .05, '#8d938f'); v.box(x - .5, y0 + 2.4, z + .3, x - .1, y0 + 2.8, z + .4, '#d8d6cc'); L.box(x - .15, y0 + 4.3, z - .15, x + .15, y0 + 4.6, z + .15, '#ff3020')
    if kule: v.box(-W + .3, H, -2.4, -W + 2.3, H + 4.2, -.4, S); v.box(-W + .15, H + 4.2, -2.55, -W + 2.45, H + 4.35, -.25, ah); [v.box(-W + .2 + q * .11, H + 4.35 + q * .16, -2.5 + q * .11, -W + 2.4 - q * .11, H + 4.51 + q * .16, -.3 - q * .11, CA['s'](3)) for q in range(10)]; [cam(v, -W + .95, H + y, -.4, .6, .9, kep=None, cer='#efe8d6') for y in (1.2, 2.8)]
    return v, L


def dukkan(ad, s=0, W=2.4):
    """vadi dükkânı: taş zemin, ahşap üst, önünde sundurma"""
    v, L = Voxel(.1), Voxel(.1); D = 4.0; ah = '#4f3626'; u = [DIK('#6f4c34', s), siva('#cfc2a2', ('#96794e',), s, .06), TAHTA('#84603f', s)][s % 3]; v.box(-W, 0, -D, W, 2.4, 0, MOZ('#8f8b82', 50 + s)); v.box(-W, 2.4, -D, W, 3.9, 0, u); besik(v, W, D, 3.9, 1.7, CA['kms'[s % 3]](50 + s), 0, .6, u, 0); baca(v, W - 1.2, -3.0, 4.6, 6.2)
    kapi(v, -.5 if s % 2 else .5, 1.0, 1.9, 0, ('#8a3a2c', '#3f6078', '#4a6a4a')[s % 3]); [cam(v, x, .6, 0, 1.0, 1.1, kep=None, cer=ah) for x in ((-2.0, .7) if s % 2 else (-1.9, 1.35))]; [cam(v, x, 2.7, 0, .5, .8, kep=('#8a3a2c', '#3f6078', '#4a6a4a')[s % 3], cer='#e2dac6') for x in (-1.7, -.25, 1.2)]
    for q in range(7): v.box(-W - .1, 2.45 - q * .06, q * .2, W + .1, 2.55 - q * .06, q * .2 + .22, CA['m'](s))
    [v.box(x, 0, 1.25, x + .12, 2.1, 1.37, ah) for x in (-W, 0, W - .12)]; t = len(ad) * .4 / 2 + .25; v.box(-t, 1.95 + .25, 1.36, t, 2.9, 1.46, '#2b2018'); yazi(L, ad, 0, 2.3, 1.46, '#ffe6b0', .1); L.box(-W + .2, 1.8, 1.2, -W + .4, 2.0, 1.4, '#ffcf80'); doldur(v); return v, L


def viyaduk(son=False):
    """taş viyadük: 10 m'lik göz (ayak + kemer), üstünde ray; son: yıkık uç"""
    v = Voxel(.2); M = MOZ('#8d887c', 60); H = 10.0
    for k in range(-25, 25):
        z = k * .2; h = H - 1.2 - (math.sqrt(max(0, 1 - (z / 3.6) ** 2)) * 3.4 if abs(z) < 3.6 else 9)
        if son and z > 1.0: top = H - (z - 1.0) * 1.3 - 1.2 * hs(k, 4)
        else: top = H
        for i in range(-9, 9):
            t2 = top - (.8 * hs(i, k // 2, 5) if son and z > 1.0 else 0); lo = max(0, h if abs(z) < 3.6 else 0) if abs(z) < 3.6 else 0
            if abs(z) >= 3.6: lo = 0
            if t2 > lo and not (son and z > 3.6): v.box(i * .2, lo, z, i * .2 + .2, t2, z + .2, M)
    for z0, z1 in ((-5.2, -3.6), (3.6, 5.2)):
        if not (son and z0 > 0): v.box(-2.2, 0, z0, 2.2, 1.4, z1, MOZ('#7d786c', 61)); v.box(-2.0, H - 1.4, z0, 2.0, H - 1.2, z1, '#a59f90')
    zs = 1.0 if son else 5.0; [v.box(x, H, -5, x + .4, H + .7, zs, MOZ('#9a9486', 62)) for x in (-1.8, 1.4)]; v.box(-1.4, H, -5, 1.4, H + .2, zs, lambda i, j, k: hexc('#6a645a') * (.8 + .3 * hs(i, j, k))); [v.box(-1.2, H + .2, -4.8 + q * .8, 1.2, H + .3, -4.4 + q * .8, '#4a3626') for q in range(12 if not son else 8)]; [v.box(x, H + .3, -5, x + .2, H + .5, zs + (1.6 if son else 0), '#7a5a48') for x in (-.9, .7)]
    if son: [v.box((hs(q, 1) - .5) * 5, 0, 2.6 + hs(q, 2) * 3.6, (hs(q, 1) - .5) * 5 + .8 + .8 * hs(q, 5), .4 + 1.1 * hs(q, 3), 3.4 + hs(q, 2) * 3.6, M) for q in range(22)]
    return v


def vagon():
    v = Voxel(.1); K = lambda i, j, k: hexc('#7a2e28' if j < 16 else '#d8cba6') * (.8 + .26 * hs(i // 5, j // 4, k // 5)) if hs(i // 4, j // 4, k // 4, 3) < .82 else hexc('#7d5038'); v.box(-1.3, .7, -4.4, 1.3, 3.1, 4.4, K); v.box(-1.35, 3.1, -4.5, 1.35, 3.25, 4.5, '#4a4640'); v.box(-1.0, 3.25, -4.4, 1.0, 3.45, 4.4, '#5a554c')
    for a in (1, -1): [v.box(*sorted((a * 1.28, a * 1.36))[:1], 1.9, z, sorted((a * 1.28, a * 1.36))[1], 2.7, z + .8, '#22303a' if hs(int(z * 3), a) < .7 else '#0e1214') for z in [-4.0 + q * 1.15 for q in range(7)]]
    [v.box(-.6 + q * .7, 1.9, 4.38, -.1 + q * .7, 2.7, 4.46, '#22303a') for q in range(2)]; v.box(-1.1, .4, -4.0, 1.1, .7, 4.0, '#2c2a28'); [boru(v, (x, .35, z), (x + .2, .35, z), .4, '#3a3634') for x in (-1.0, .8) for z in (-3.4, -2.4, 2.4, 3.4)]; return v


def selale():
    """şelale: 12 m geniş kaya basamağı; su ayrı düzlem (vdSu)"""
    v, S = Voxel(.2), Voxel(.2)
    for i in range(-42, 42):
        x = i * .2; yt = 8.4 + 1.6 * hs(i // 5, 3) - (1.6 if abs(x) < 3.0 else 0)
        for j in range(int(yt / .2) + 1):
            y = j * .2; q = 1.1 * (1 - y / 9) + .9 * hs(i // 4, j // 4, 7) + (1.2 if abs(x) > 3.4 else 0) + .6 * (abs(x) > 5.6); v.box(x, y, -2.2, x + .2, y + .2, max(-1.6, q), HM.KY(4))
        yt > 8 and hs(i, 9) > .45 and v.box(x, yt + .2, -2.0, x + .2, yt + .4 + .3 * hs(i, 2), .2, ('#5a7a34', '#6a8a3a', '#4a6a2c')[i % 3])
    for i in range(-14, 14):
        x = i * .2; c = lambda a, j, k: hexc(('#a8dce4', '#dff2f4', '#7fc4d2', '#c4e8ee')[int(hs(a, j // 3, 2) * 3.99)]); S.box(x, 0, 1.4 + .3 * hs(i, 1), x + .2, 7.4, 1.7 + .3 * hs(i, 1), c); S.box(x, 7.2, -30.0, x + .2, 7.4, 1.5, lambda i, j, k: hexc('#4f93a6') * (.86 + .3 * hs(i, k // 5, 4)))
    [S.box((hs(q, 1) - .5) * 7, 0, 1.6 + hs(q, 2) * 1.6, (hs(q, 1) - .5) * 7 + .5, .2 + .7 * hs(q, 3), 2.1 + hs(q, 2) * 1.6, '#eaf6f8') for q in range(40)]
    return v, S


OLUK = lambda c='#6a7078', s=0, e='x': (lambda i, j, k: hexc('#7a4a2e' if hs((i if e == 'x' else k) // 5, (k if e == 'x' else i) // 4, 3, s) > .86 else c) * (.74 if ((i if e == 'x' else k) % 3 == 0) else .96 + .1 * hs(i // 6, j, k // 6, s)))      # oluklu sac, yer yer pas


def baraka(s=0):
    """derme çatma kamp barakası: dik tahta duvar, tek yana eğik oluklu sac çatı, yamalar, soba borusu"""
    v, L = Voxel(.1), Voxel(.1); W, D = (1.9, 1.7, 2.1)[s], (2.6, 2.4, 2.8)[s]; d = DIK(('#7a5636', '#6e5a42', '#84603c')[s], s); ah = '#3f2c1c'; sc = ('#6a7078', '#7d5b46', '#5f6e62')[s]
    v.box(-W, 0, -D, W, .15, 0, '#4b4238')
    for k in range(int(D / .1)):
        z = -D + k * .1; h = 1.95 + .55 * k / (D / .1); v.box(-W, .1, z, -W + .1, h, z + .1, d); v.box(W - .1, .1, z, W, h, z + .1, d)
    v.box(-W, .1, -D, W, 1.95, -D + .1, d); v.box(-W, .1, -.1, W, 2.5, 0, d); [v.box(x, 0, z, x + .14, 2.5 if z > -1 else 1.95, z + .14, ah) for x in (-W - .04, W - .1) for z in (-D - .04, -.1)]
    for k in range(int((D + .9) / .1)): z = -D - .3 + k * .1; y = 1.92 + .55 * (z + D) / D; v.box(-W - .3, y, z, W + .3, y + .1, z + .1, OLUK(sc, s))
    v.box(-W + .2, 2.0, -D + .5, -W + 1.1, 2.3, -D + 1.3, OLUK('#8a8f94', 9, 'z')) if s != 1 else None
    [v.box(x, 2.62, z, x + .35, 2.9, z + .3, MOZ('#7d786c', 7)) for x, z in ((-W + .2, -.3), (W - .7, -.6), (-.3, -.2))]      # çatıyı tutan taşlar
    px = (.3, -.9, -.2)[s]; v.box(px - .05, .1, 0, px + .95, 2.0, .06, ah); v.box(px, .15, .02, px + .9, 1.9, .1, TAHTA(('#5f7f8a', '#8a4a34', '#7a6a3a')[s], s, 4)); v.box(px + .1, .5, .1, px + .8, .6, .14, ah); v.box(px + .1, 1.5, .1, px + .8, 1.6, .14, ah); v.box(px + .72, 1.0, .1, px + .8, 1.1, .18, '#c9a24a')
    a = (-1.5, .6, 1.1)[s]; v.box(a - .08, .95, 0, a + .68, 1.65, .08, ah); v.box(a, 1.02, .02, a + .6, 1.58, .1, lambda i, j, k: '#e0b566' if (i // 3 + j // 3) % 2 else '#b98a44'); L.box(a, 1.02, .1, a + .6, 1.58, .11, '#ffd28a')
    v.box(-W - .04, .9, -1.5, -W, 1.5, -.8, OLUK('#7d8a94', 3, 'z')); boru(v, (W - .5, 1.9, -D + .6), (W - .5, 3.3, -D + .6), .1, '#3a3836'); v.box(W - .66, 3.3, -D + .44, W - .34, 3.4, -D + .76, '#2c2a28')
    if s == 0: odun(v, -W + .1, -W + .9, .1, .7)
    if s == 1: v.box(W + .05, 0, -1.4, W + .65, .8, -.8, lambda i, j, k: hexc('#4a6a8a') * (.7 if j % 4 == 0 else 1)); v.box(W + .1, .75, -1.35, W + .6, .8, -.85, '#7fb6c8')
    if s == 2: v.box(-W, 2.0, .05, W, 2.1, 1.1, bez_('#8a8a62')); [v.box(x, 0, 1.0, x + .1, 2.0, 1.1, ah) for x in (-W, W - .1)]
    return v, L


bez_ = lambda c, s=0: (lambda i, j, k: hexc(c) * (.84 + .2 * hs(i // 4, j // 4, k // 4, s)) * (.9 if (i + k) % 9 == 0 else 1))


def cadir(s=0):
    """branda kamp çadırı: beşik örtü, önü aralık, gergi ipleri, içeride yatak"""
    v = Voxel(.1); X, D, H = 1.5, 1.6, 1.9; c = ('#7d8558', '#8a6a44', '#5a6a72')[s]; n = int(X / .1)
    for a in range(n + 1): y = .1 + (H - .1) * a / n; x = X - a * .1; [v.box(q * x - .05, y - .08, -D, q * x + .08, y + .12, D, bez_(c, s)) for q in (-1, 1)]
    for a in range(n): y = .1 + (H - .1) * a / n; x = X - a * .1; v.box(-x, y, -D, x, y + .13, -D + .1, bez_(c, s + 1)); [v.box(*sorted((q * x, q * max(x * .45, x - .5)))[:1], y, D - .1, sorted((q * x, q * max(x * .45, x - .5)))[1], y + .13, D, bez_(c, s + 2)) for q in (-1, 1)]
    v.box(-.05, 0, D, .05, H + .15, D + .1, '#4a3626'); v.box(-.05, H, -D - .1, .05, H + .1, D + .1, '#4a3626'); [v.line((q * X * .6, 1.1, z), (q * (X + .7), 0, z * 1.15), '#b09468', 1) for q in (-1, 1) for z in (-D, D)]; [v.box(q * (X + .7) - .05, 0, z - .05, q * (X + .7) + .05, .2, z + .05, '#3f2c1c') for q in (-1, 1) for z in (-D * 1.15, D * 1.15)]
    v.box(-1.2, 0, -1.4, 1.2, .08, 1.3, '#6a6048'); v.box(-1.0, .08, -1.2, -.3, .3, .6, ('#7a3a34', '#4a6a5a', '#6a5a7a')[s]); v.box(-1.0, .3, -1.2, -.3, .42, -.8, '#d8d0b8'); return v


def kamp_kucuk():
    M = {}
    v = Voxel(.1); boru(v, (-.8, .22, 0), (.8, .22, 0), .24, '#6a4a30'); [boru(v, (a, .22, 0), (a + (.06 if a > 0 else -.06), .22, 0), .2, '#c49a66') for a in (-.78, .74)]; v.box(-.4, .42, -.12, .5, .48, .14, '#7f8a5a'); M['vdKutuk'] = v
    v = Voxel(.1); v.box(-.1, 0, -.1, .1, 2.7, .1, ONB('#5a4030', 3)); v.box(-.14, 2.7, -.14, .14, 2.8, .14, '#3f2c1c'); v.box(-1.4, 1.8, .1, 1.4, 2.6, .2, TAHTA('#8a6440', 4, 6)); [v.box(-1.5 - q * .1, 1.9 + q * .1, .1, -1.4 - q * .1, 2.5 - q * .1, .2, '#8a6440') for q in range(3)]; yazi(v, 'KASABA', .1, 2.0, .2, '#f6e6be', .1); M['vdYon'] = v
    for n in range(2):      # sivri kazıklı kamp çiti
        v = Voxel(.1); [v.box(-1 + q * .2, 0, -.05, -.84 + q * .2, 1.25 + .3 * hs(q, n), .1, ONB(('#6a4a30', '#7a5638', '#5c4028')[q % 3], q)) for q in range(10)]; [v.box(-1, y, -.12, 1, y + .1, -.05, '#4a3424') for y in (.4, .95)]; [v.box(-.95 + q * .2, 1.25 + .3 * hs(q, n), 0, -.89 + q * .2, 1.4 + .3 * hs(q, n), .06, '#8a6440') for q in range(10)]; M['vdKazik%d' % n] = v
    v = Voxel(.1)      # hurdacı tezgâhı: sac tente, parça dolu tabla
    v.box(-1.4, .7, -.5, 1.4, .82, .5, TAHTA('#7a5636', 2)); [v.box(x, 0, z, x + .12, .7, z + .12, '#4a3424') for x in (-1.35, 1.23) for z in (-.45, .35)]; [v.box(x, .8, -.6, x + .1, 2.3, -.5, '#4a3424') for x in (-1.45, 1.35)]
    for q in range(14): v.box(-1.7, 2.2 + q * .03, -.8 + q * .12, 1.7, 2.3 + q * .03, -.68 + q * .12, OLUK('#6e7a80', 4))
    for q in range(18): x, z = -1.3 + hs(q, 1, 5) * 2.4, -.4 + hs(q, 2, 5) * .7; v.box(x, .82, z, x + .1 + .2 * hs(q, 3), .92 + .25 * hs(q, 4), z + .16, ('#7a4a2e', '#8d9296', '#b06a34', '#55606a', '#c9a24a')[q % 5])
    v.box(-1.9, 0, .1, -1.5, .8, .5, OLUK('#5f7a8a', 2)); [boru(v, (1.7, .12 + q * .24, .1), (1.7, .3 + q * .24, .1), .34, '#26241f') for q in range(3)]; M['vdHurda'] = v
    v = Voxel(.1)      # nöbetçi kulesi
    for x in (-1.0, .86):
        for z in (-1.0, .86): v.box(x, 0, z, x + .14, 4.0, z + .14, ONB('#5a4030', 2))
    v.box(-1.2, 2.4, -1.2, 1.2, 2.52, 1.2, TAHTA('#7a5636', 5)); [v.box(*q, ONB('#6a4a30', 4)) for q in ((-1.2, 2.5, 1.08, 1.2, 3.2, 1.2), (-1.2, 2.5, -1.2, -1.08, 3.2, 1.2), (1.08, 2.5, -1.2, 1.2, 3.2, 1.2))]
    for q in range(12): v.box(-1.5 + q * .12, 4.0 + q * .08, -1.5 + q * .12, 1.5 - q * .12, 4.1 + q * .08, 1.5 - q * .12, CA['m'](6))
    [v.line((x, .2, 1.0), (-x, 2.3, 1.0), '#4a3424', 1) for x in (-.9, .9)]; [v.box(-.25, .2 + q * .32, 1.12, .25, .28 + q * .32, 1.2, '#8a6440') for q in range(7)]; [v.box(x, 0, 1.12, x + .08, 2.5, 1.2, '#5a4030') for x in (-.32, .24)]; v.box(.6, 2.9, .7, .9, 3.2, 1.0, '#c9b26a'); M['vdKule'] = v
    v = Voxel(.1)      # haydut siperi: kum torbası, devrik araç kapısı, kara bayrak
    for r_ in range(3): [v.box(-1.6 + q * .5 + (r_ % 2) * .25, r_ * .24, -.25, -1.14 + q * .5 + (r_ % 2) * .25, .22 + r_ * .24, .25, bez_('#8f8258', q + r_ * 7)) for q in range(6 - r_)]
    v.box(1.3, 0, -.2, 2.3, 1.1, 0, OLUK('#7a2e28', 5)); v.box(-1.7, 0, -.5, -1.6, 3.4, -.4, '#3f2c1c'); [v.box(-1.6, 2.5 + (q % 3) * .02, -.48, -.6 - (q % 2) * .12, 2.6 + q * .1, -.42, '#17161a') for q in range(8)]; [v.box(-1.3 + a, 2.75 + b, -.42, -1.2 + a, 2.85 + b, -.38, '#c8c2b0') for a, b in ((0, 0), (.1, .1), (.2, .2), (.2, 0), (0, .2), (.1, .3))]; M['vdSiper'] = v
    return M


def kucuk():
    M = {}
    v = Voxel(.1); [v.box(-1 + a, 0, -.05, -.88 + a, 1.0, .07, '#6a4c36') for a in (0, 1.0, 1.88)]; [v.box(-1, y, -.03, 1, y + .14, .03, ONB('#7a5a3c', 3)) for y in (.35, .75)]; M['vdCit'] = v
    v = Voxel(.1); odun(v, -.9, .9, -.3, 1.0); v.box(-1.0, 1.0, -.45, 1.0, 1.1, .5, CA['m'](2)); [v.box(x, 0, z, x + .1, 1.0, z + .1, '#5a4030') for x in (-1.0, .9) for z in (-.4, .35)]; M['vdOdun'] = v
    v = Voxel(.1); v.box(-.08, 0, -.08, .08, 2.6, .08, '#5a4030'); [(v.box(-.1, y, -.06, 1.3, y + .3, .06, '#7a5a3c'), v.box(1.3, y + .1, -.05, 1.45, y + .2, .05, '#7a5a3c')) for y in (1.7, 2.15)]; M['vdTabela'] = v
    # köprü ayağındaki kaya; yamaç seti 4 m
    for n in range(2):
        v = Voxel(.1); v.box(-2, 0, -.5, 2, 1.4, .3, MOZ('#7d786c', 70 + n)); v.box(-2, 1.4, -1.0, 2, 1.6, .1, lambda i, j, k: hexc('#4f6430') * (.8 + .4 * hs(i // 2, j, k // 2))); v.box(-2, 0, -1.0, 2, 1.4, -.5, '#4f4234'); [v.box(x, 1.5 - h, .05 + .15 * (q % 2), x + .3, 1.9 - h, .4, ('#4c6a34', '#5c7a3c', '#3f5a2c')[q % 3]) for q in range(20) for x, h in ((-2 + hs(q, 1, n) * 3.7, .6 * hs(q, 2, n) * (q % 4 == 0)),)]; M['vdSet%d' % n] = v
    return M


if __name__ == '__main__':
    M = kucuk(); AD = kucukler(); KK = KS.kucuk(); PM = SM.kucuk(); HK = HM.kayalar(); M.update({k: AD[k] for k in ('adBank', 'adKonteyner', 'adBisiklet', 'adLamba', 'adLambaL', 'adKasa', 'adMasa')}); M.update({k: KK[k] for k in ('ksMezar', 'ksDirek', 'ksCesme') if k in KK}); M.update({k: PM[k] for k in ('pmMerdiven', 'pmCamasir')}); M.update({'vdKaya%d' % n: HK['hpKaya%d' % n] for n in range(4)})
    M.update({'vdEv%d' % s: ev(s) for s in range(4)}); M['vdEvY'] = ev_yikik(); M['vdApart0'], M['vdApart1'] = apart(0), apart(1); M['vdViya'], M['vdViyaK'], M['vdVagon'] = viyaduk(), viyaduk(True), vagon(); M['vdSelale'], M['vdSelaleL'] = selale()
    for ad, r in (('vdHastane', kamu(6.6, 6.0, 5.0, 'HASTANE', 0)), ('vdBelediye', kamu(4.4, 5.6, 5.0, 'BELEDİYE', 1, 's', 2, True)), ('vdItfaiye', kamu(5.2, 5.4, 4.4, 'İTFAİYE', 2, 'k', 2, True, (-3.4, 0, 3.4))), ('vdOtogar', kamu(5.0, 4.4, 3.4, 'OTOGAR', 3, 'm', 1)), ('vdFirin', dukkan('FIRIN', 0)), ('vdKahve', dukkan('KAHVE', 1, 2.8)), ('vdElektrik', dukkan('ELEKTRİK', 2, 2.6)), ('vdManav', dukkan('MANAV', 3)), ('vdTerzi', dukkan('TERZİ', 4)), ('vdKirtasiye', dukkan('KIRTASİYE', 5, 2.6)), ('vdBakkal', dukkan('BAKKAL', 6)), ('vdKasap', dukkan('KASAP', 7)), ('vdBerber', dukkan('BERBER', 8)), ('vdCay', dukkan('ÇAY EVİ', 9))): M[ad], M[ad + 'L'] = r
    M.update(kamp_kucuk()); M.update({'vdCadir%d' % s: cadir(s) for s in range(3)})
    for s in range(3): M['vdBaraka%d' % s], M['vdBaraka%dL' % s] = baraka(s)
    yaz_glb({k: m for k, m in M.items() if m.v}, sys.argv[1])
