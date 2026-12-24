#!/usr/bin/env python3
"""Hapishane burnu modelleri -> varliklar/hapis.glb. Kök: ön cephenin ortası, bina -z yönünde, önü +z. Kullanım: python3 hapis_model.py <ham.glb>; sonra nesne_hafiflet.py 14"""
import sys, math
from voxel_modeller import hexc, yaz_glb
import celik_model as CM
from ada_model import kucukler, hs, KR, BT, ONB, cam, silindir, HARF
import kasaba_model as KS
import sanat_model as SM
from sehir_model import doldur
from bina_model import Voxel, siva, yazi
HARF.update({'Ü': '101 000 101 101 111'.split(), '7': '111 001 010 010 010'.split(), '-': '000 000 111 000 000'.split()}); sil, CL, TUGLA, boru, MOZ = CM.sil, CM.CL, CM.TUGLA, CM.boru, SM.MOZ
BET = lambda c='#8b8c88', s=0: (lambda i, j, k: hexc(c) * (.86 + .16 * hs(i // 6, j // 6, k // 6, s)) * (.72 if hs(i // 3, 7, k // 3, s) > .86 and j % 40 > 8 else 1) * (.80 if j < 6 else 1))      # akıntı lekeli beton
KY = lambda s=0: (lambda i, j, k: hexc(('#6d7072', '#5b5f63', '#7d7f7c', '#51565b')[int(hs(i // 2, j // 2, k // 2, s) * 3.99)]) * (.62 + .05 * min(8, j)) * (1.12 if hs(i, j // 3, k, s) > .8 else 1))
DM, SAR = '#3a4146', '#c9a02c'


def tel_rulo(v, x0, x1, y, z, eks='x'):
    """duvar üstündeki dikenli tel halkaları"""
    n = int((x1 - x0) / .1)
    for q in range(n):
        t = q * .45; a, b = math.cos(t) * .28, math.sin(t) * .28; x = x0 + q * .1
        v.box(*((x, y + .3 + b, z + a, x + .1, y + .38 + b, z + a + .08) if eks == 'x' else (z + a, y + .3 + b, x, z + a + .08, y + .38 + b, x + .1)), '#a9b0b3' if q % 7 else '#6d7478')


def duvar(n=0):
    v = Voxel(.1); v.box(-2, 0, -.3, 2, 4.8, .3, BET('#8b8c88', 10 + n)); v.box(-2, 0, -.4, 2, .5, .4, BET('#6f716e', 20 + n)); v.box(-2, 4.8, -.4, 2, 5.0, .4, '#6a6d6b'); v.box(-.25, .5, .3, .25, 4.8, .5, BET('#7f817d', 30 + n)); v.box(-.25, .5, -.5, .25, 4.8, -.3, BET('#7f817d', 31 + n))
    [v.box(x, 5.0, -.05, x + .1, 5.6, .05, DM) for x in (-1.9, 0, 1.8)]; tel_rulo(v, -2, 2, 5.0, 0)
    if n == 1: [v.box(-1.6 + hs(q, 1) * 1.1, 1.0 + hs(q, 2) * 1.6, .3, -1.3 + hs(q, 1) * 1.1, 1.25 + hs(q, 2) * 1.6, .32, '#8a4434') for q in range(16)]     # sıvası dökülmüş tuğla
    if n == 2: v.box(.6, 1.2, .3, 1.7, 2.1, .34, '#d8d2bc'); yazi(v, 'DUR', 1.15, 1.4, .34, '#a83226', .1)
    return v


def kule():
    """nöbet kulesi: beton ayaklar, merdiven, camlı kabin, kiremitsiz sac çatı"""
    v, L = Voxel(.1), Voxel(.1); B = BET('#84867f', 41); [v.box(x, 0, z, x + .5, 6.4, z + .5, B) for x in (-1.6, 1.1) for z in (-1.6, 1.1)]
    for y in (2.0, 4.2): [v.box(-1.6, y, z, 1.6, y + .25, z + .3, B) for z in (-1.5, 1.2)]; [v.box(x, y, -1.6, x + .3, y + .25, 1.6, B) for x in (-1.5, 1.2)]
    for q in range(32): v.box(-.4, .1 + q * .2, 1.65, .4, .18 + q * .2, 1.75, '#6d7478')
    [v.box(x, 0, 1.65, x + .08, 6.6, 1.75, '#6d7478') for x in (-.45, .38)]
    v.box(-2.3, 6.4, -2.3, 2.3, 6.65, 2.3, B); v.box(-1.7, 6.65, -1.7, 1.7, 7.5, 1.7, BET('#8f918a', 42)); C = lambda i, j, k: '#7d8a8c' if (i + k) % 9 == 0 else ('#2c3a40' if (i + j) % 7 else '#5a727a'); v.box(-1.6, 7.5, -1.6, 1.6, 8.5, 1.6, C); [v.box(x, 7.5, z, x + .2, 8.5, z + .2, '#4a5052') for x in (-1.7, 1.5) for z in (-1.7, 1.5)]
    for q in range(4): v.box(-2.2 + q * .3, 8.5 + q * .15, -2.2 + q * .3, 2.2 - q * .3, 8.65 + q * .15, 2.2 - q * .3, CL('#6b4038', 43, .4))
    for a, b in ((-2.3, -2.3), (-2.3, 2.2), (2.2, -2.3), (2.2, 2.2)): v.box(a, 6.65, b, a + .1, 7.6, b + .1, DM)
    for y in (7.1, 7.5): [v.box(-2.3, y, z, 2.3, y + .06, z + .06, DM) for z in (-2.3, 2.24)]; [v.box(x, y, -2.3, x + .06, y + .06, 2.3, DM) for x in (-2.3, 2.24)]
    L.box(-1.0, 8.2, 1.6, 1.0, 8.35, 1.65, '#ffcf80'); doldur(v); return v, L


def isildak():
    """dönen ışıldak başı; kök: dönme ekseni"""
    v, L = Voxel(.1), Voxel(.1); boru(v, (0, .5, -.5), (0, .5, .5), .55, CL('#4a5256', 45)); [v.box(x, -.1, -.1, x + .1, .6, .1, DM) for x in (-.7, .6)]; v.box(-.7, -.2, -.15, .7, -.1, .15, DM); boru(L, (0, .5, .5), (0, .5, .6), .45, '#fff2c0'); return v, L


def ana_kapi():
    """cezaevi ana kapısı: iki taş kule, kemerli üst geçit, demir kanatlar ayrı (hpKanat)"""
    v, L = Voxel(.1), Voxel(.1); M = MOZ('#8f8d85', 51)
    for x in (-6.6, 4.2):
        v.box(x, 0, -2.4, x + 2.4, 6.6, 1.0, M); v.box(x - .2, 6.6, -2.6, x + 2.6, 7.0, 1.2, '#6f6d66'); [v.box(x + q * .7, 7.0, z, x + .4 + q * .7, 7.5, z + .4, M) for q in range(4) for z in (-2.5, .7)]; [v.box(x + 1.0, y, 1.0, x + 1.4, y + 1.1, 1.05, '#1c2226') for y in (2.0, 4.4)]
    v.box(-4.2, 4.6, -1.6, 4.2, 6.6, .4, M); v.box(-4.2, 6.6, -1.7, 4.2, 6.9, .5, '#6f6d66')
    for q in range(-42, 42): h = .9 * (1 - math.sqrt(max(0, 1 - (q / 42) ** 2))); v.box(q * .1, 4.6 - h, -1.6, q * .1 + .1, 4.6, .4, M) if h > .05 else None
    v.box(-3.4, 4.95, .4, 3.4, 6.25, .55, '#23282a'); yazi(L, 'CEZAEVİ', 0, 5.1, .55, '#e8dcb8', .2); [L.box(x, 3.4, 1.0, x + .4, 3.8, 1.25, '#ffcf80') for x in (-5.6, 5.2)]; tel_rulo(v, -4.2, 4.2, 6.9, -.6); doldur(v); return v, L


def kanat():
    v = Voxel(.1); v.box(0, .1, -.12, 4.1, 4.0, .12, CL('#34454a', 55, .5)); [v.box(0, y, -.18, 4.1, y + .25, .18, '#28343a') for y in (.2, 2.0, 3.7)]; [v.box(.4 + q * .8, .2, -.2, .5 + q * .8, 3.9, .2, '#28343a') for q in range(5)]; [v.box(.7 + q * .8, 1.0 + (q % 2), .12, .8 + q * .8, 1.1 + (q % 2), .24, '#8d9296') for q in range(4)]; return v


def blok(W, D, H, ad, kx, s=0, L2=None):
    """hücre bloğu: boyalı beton, parmaklıklı küçük pencereler, düz teras; kx: kapının x'i (kök: ön cephenin ortası)"""
    v, L = Voxel(.1), Voxel(.1); S = siva(('#a9a48f', '#9a9c94', '#a58d78')[s % 3], ('#7f7a68', '#8a4434'), 60 + s, .05); v.box(-W / 2, 0, -D, W / 2, H, 0, S); v.box(-W / 2 - .05, 0, -D - .05, W / 2 + .05, 1.1, .05, lambda i, j, k: hexc('#4f6a5a') * (.8 + .22 * hs(i // 4, j // 4, k // 4, s))); v.box(-W / 2 - .15, H, -D - .15, W / 2 + .15, H + .5, .15, BET('#7d7f79', 63)); v.erase(-W / 2 + .2, H + .1, -D + .2, W / 2 - .2, H + .6, -.2); v.box(-W / 2 + .2, H - .1, -D + .2, W / 2 - .2, H + .1, -.2, lambda i, j, k: hexc('#5a5d5b') * (.84 + .2 * hs(i // 8, 1, k // 8, s) + (.12 if hs(i // 14, 2, k // 14, s) > .8 else 0)))
    n = max(2, int(W / 1.9)); kat = max(1, int(H / 2.7))
    for q in range(n):
        x = -W / 2 + (q + .5) * W / n
        for y in [1.5 + 2.6 * u for u in range(kat)]:
            if abs(x - kx) < 1.5 and y < 2: continue
            v.box(x - .45, y, 0, x + .45, y + .85, .06, '#6d706a'); v.box(x - .35, y + .1, .02, x + .35, y + .75, .08, '#12171a'); [v.box(x - .3 + u * .18, y + .1, .06, x - .24 + u * .18, y + .75, .12, '#8d9296') for u in range(4)]
            if hs(q, int(y), s) > .72: [v.box(x - .3 + u * .1, y + .75, .06, x - .2 + u * .1, y + 1.0 + .5 * hs(q, u, s), .1, '#2a2523') for u in range(6)]           # is izi
    for a, t in ((-1, -W / 2), (1, W / 2)):
        for q in range(max(2, int(D / 2.4))):
            z = -(q + .5) * D / max(2, int(D / 2.4))
            for y in [1.5 + 2.6 * u for u in range(kat)]: x0, x1 = (t, t + .08) if a > 0 else (t - .08, t); v.box(x0, y, z - .4, x1, y + .8, z + .4, '#12171a'); [v.box(x0 + .04 * a, y, z - .35 + u * .2, x1 + .04 * a, y + .8, z - .28 + u * .2, '#8d9296') for u in range(4)]
    v.box(kx - .9, 0, 0, kx + .9, 2.5, .1, '#4a5052'); v.box(kx - .7, 0, .02, kx + .7, 2.3, .14, CL('#3f5860', 65 + s, .45)); v.box(kx - .7, 1.1, .1, kx + .7, 1.2, .2, '#28343a'); v.box(kx + .4, 1.0, .14, kx + .55, 1.2, .24, SAR); v.box(kx - 1.2, 2.6, 0, kx + 1.2, 2.75, .9, BET('#7d7f79', 66)); L.box(kx - .15, 2.45, .3, kx + .15, 2.6, .5, '#ffcf80')
    t = len(ad) * .8 / 2 + .3; v.box(kx - t, 2.95, .02, kx + t, 4.15, .14, '#2b3436') if H > 4.2 else None; H > 4.2 and yazi(L, ad, kx, 3.05, .14, '#e8dcb8', .2)
    for q in range(3): x, z = (hs(q, 1, s) - .5) * (W - 3), -1.5 - hs(q, 2, s) * (D - 3); v.box(x - .6, H, z - .5, x + .6, H + .9, z + .5, CL('#7d8488', 67 + q, .3)); v.box(x - .4, H + .9, z - .3, x + .4, H + 1.0, z + .3, '#3a4146')
    doldur(v); return v, L


def fener():
    """deniz feneri: beyaz-kırmızı kule, taş ev"""
    v, L = Voxel(.2), Voxel(.2); v.box(-3.4, 0, -3.8, 3.4, .6, 1.4, MOZ('#8f8d85', 71)); sil(v, 0, -1.2, .6, 9.4, 1.9, lambda i, j, k: hexc('#d8d4c8' if (j // 9) % 2 else '#a83a2e') * (.82 + .2 * hs(i // 3, j // 2, k // 3)), 1.2); sil(v, 0, -1.2, 9.4, 9.8, 1.8, '#4a5052'); sil(v, 0, -1.2, 9.8, 11.2, .9, '#3f555c'); sil(L, 0, -1.2, 10.0, 11.0, .5, '#ffe6a0')
    for q in range(5): sil(v, 0, -1.2, 11.2 + q * .2, 11.4 + q * .2, 1.4 - q * .26, '#a83a2e')
    v.box(-.5, .6, .4, .5, 2.4, .8, '#3f5860'); [v.box(-.3, y, .3, .3, y + .8, .6, '#1c2226') for y in (4.0, 6.6)]; v.box(1.8, .6, -3.4, 4.6, 3.0, .2, siva('#d2ccba', ('#8f8d85',), 72, .06)); [v.box(1.6 + q * .2, 3.0 + q * .2, -3.6, 4.8 - q * .2, 3.2 + q * .2, .4, KR(9)) for q in range(6)]; doldur(v); return v, L


def kayalar():
    M = {}
    for n, (w, h, d) in enumerate(((2.6, 2.2, 2.2), (1.6, 1.4, 1.5), (3.6, 3.8, 2.8), (1.0, .8, .9))):
        v = Voxel(.2)
        for i in range(int(-w / .2), int(w / .2)):
            for k in range(int(-d / .2), int(d / .2)):
                x, z = i * .2, k * .2; u = math.hypot(x / w, z / d) + .28 * (hs(i // 3, k // 3, n) - .5); H = h * max(0, 1 - max(0, u) ** 2.2) * (.7 + .5 * hs(i // 4, k // 4, n + 9))
                if u < 1:
                    for j in range(int(H / .2) + 1): v.v[(i, j, k)] = KY(n)(i, j, k) * (.8 if j == 0 else 1)
        M['hpKaya%d' % n] = v
    return M


def kucuk():
    M = {}
    # tel çit 2 m, kum torbası siperi, köpek kulübesi, dağıtım kutusu, barikat, tekne
    v = Voxel(.05); [v.box(x, 0, -.04, x + .08, 2.7, .04, '#6d7478') for x in (-1, .92)]; [v.box(-1 + q * .2 + .06 * (r % 2), .1 + r * .2, -.01, -.96 + q * .2 + .06 * (r % 2), .3 + r * .2, .01, '#8d9598') for q in range(10) for r in range(11) if hs(q, r, 3) > .06]; [v.box(-1, y, -.02, 1, y + .04, .02, '#8d9598') for y in (.1, 1.2, 2.3)]; [v.box(-1, 2.4 + q * .1, -.02 + q * .03, 1, 2.42 + q * .1, .0 + q * .03, '#6d7478') for q in range(3)]; M['hpTel'] = v
    v = Voxel(.05)
    for r in range(3):
        for q in range(4 - r % 2):
            x = -1.0 + q * .5 + (r % 2) * .25
            for i in range(10):
                for k in range(7):
                    for j in range(4):
                        if (abs(i - 4.5) / 5) ** 4 + (abs(k - 3) / 3.6) ** 4 + (abs(j - 1.5) / 2.2) ** 4 < 1.1: v.put(x + i * .05, .04 + r * .2 + j * .05, -.18 + k * .05, hexc('#9a8a5e') * (.75 + .25 * hs(i // 2, j, k // 2, r * 9 + q)))
    M['hpTorba'] = v
    v = Voxel(.1); v.box(-.7, 0, -1.3, .7, .9, 0, ONB('#7a5a3c', 3)); [v.box(-.9 + q * .1, .9 + q * .1, -1.4, .9 - q * .1, 1.0 + q * .1, .1, CL('#6b4038', 81, .3)) for q in range(8)]; v.box(-.3, 0, -.1, .3, .7, .05, '#17130f'); v.box(.9, 0, .2, 1.0, .5, .3, DM); M['hpKulube'] = v
    v, L = Voxel(.05), Voxel(.05); v.box(-.7, 0, -.35, .7, .3, .35, BET('#7d7f79', 82)); v.box(-.6, .3, -.3, .6, 1.8, .25, CL('#5f6a5a', 83, .4)); v.box(-.65, 1.8, -.35, .65, 1.9, .32, '#3f483c'); v.box(-.03, .35, .25, .03, 1.75, .28, '#3f483c'); v.box(-.45, 1.2, .25, -.15, 1.5, .28, SAR); v.box(-.33, 1.25, .28, -.27, 1.45, .3, '#17181a'); v.box(.12, .9, .25, .2, 1.1, .32, '#17181a'); L.box(.3, 1.45, .25, .4, 1.55, .3, '#ff6a3a'); [boru(v, (x, 1.9, -.05), (x, 2.8, -.05), .06, '#2c3236') for x in (-.3, 0, .3)]; M['hpKutu'], M['hpKutuL'] = v, L
    # devriye teknesi (gri hücumbot)
    v, L = Voxel(.1), Voxel(.1)
    for q in range(86):
        z = -4.3 + q * .1; w = 1.5 * min(1, ((8.6 - q * .1) / 2.6) ** .6 if q > 60 else 1); v.box(-w, 0, z, w, .9 + max(0, q - 60) * .012, z + .1, lambda i, j, k: hexc('#5d686d' if j > 3 else '#7a3a30') * (.85 + .2 * hs(i // 5, j, k // 5))); w > .4 and v.box(-w + .2, .75, z, w - .2, 1.0 + max(0, q - 60) * .012, z + .1, lambda i, j, k: hexc('#7d868a') * (.88 + .16 * hs(i // 3, 1, k // 6)) if j < 9 else None)
    v.box(-1.0, .8, -1.8, 1.0, 2.3, .6, CL('#6d787c', 85, .15)); v.box(-.9, 1.5, .55, .9, 2.1, .65, '#243238'); [v.box(x, 1.5, -1.4, x + .08, 2.0, .3, '#243238') for x in (-1.05, .98)]; v.box(-1.1, 2.3, -1.9, 1.1, 2.4, .8, '#4a5458'); v.box(-.05, 2.4, -.8, .05, 3.8, -.7, DM); boru(v, (0, 1.7, 1.7), (0, 1.7, 3.0), .1, '#23282a'); v.box(-.25, .9, 1.4, .25, 1.6, 1.9, DM); L.box(-.2, 2.4, .5, .2, 2.7, .8, '#fff2c0'); yazi(v, 'AM 7', 0, 1.0, .6, '#d8d2bc', .1); doldur(v); M['hpBot'], M['hpBotL'] = v, L
    # taş köprü 4 m, iskele 4 m, demir bariyer, basket potası, banklar, ağırlık, çamaşır, varil
    v = Voxel(.1); M1 = MOZ('#8a8880', 87); v.box(-2, -.05, -2.6, 2, .0, 2.6, MOZ('#7d7b74', 88)); [v.box(-2, -.05, z, 2, .9, z + .4, M1) for z in (-3.0, 2.6)]; [v.box(-2, .9, z - .05, 2, 1.0, z + .45, '#9a978d') for z in (-3.0, 2.6)]; [v.box(x, 1.0, z, x + .5, 1.3, z + .4, M1) for x in (-2, 0) for z in (-3.0, 2.6)]; M['hpKopru'] = v
    v = Voxel(.1); [v.box(-1.6, .0, -2 + q * .25, 1.6, .12, -1.79 + q * .25, lambda i, j, k, q=q: hexc('#8a6f50') * (.72 + .3 * hs(i // 9, q, 3))) for q in range(16)]; [v.box(x, 0, z, x + .25, .9, z + .25, '#5a4636') for x in (-1.75, 1.5) for z in (-1.9, 1.6)]; [boru(v, (x, .8, -2), (x, .8, 2), .05, '#cdb98a') for x in (-1.62, 1.62)]; M['hpIskele'] = v
    v, L = Voxel(.1), Voxel(.1); v.box(-.3, 0, -.3, .3, 1.1, .3, SAR); v.box(-.32, .5, -.32, .32, .7, .32, '#23282a'); [v.box(.3 + q * .4, .8, -.06, .7 + q * .4, 1.0, .06, '#a83226' if q % 2 else '#d8d2bc') for q in range(12)]; L.box(-.1, 1.1, -.1, .1, 1.3, .1, '#ff6a3a'); M['hpBariyer'], M['hpBariyerL'] = v, L
    v = Voxel(.1); v.box(-.1, 0, -.6, .1, 3.2, -.4, '#6d7478'); v.box(-.05, 2.9, -.5, .05, 3.0, 0, '#6d7478'); v.box(-.9, 2.5, 0, .9, 3.7, .1, '#d8d2bc'); [v.box(a, 2.7, .1, b, 3.2, .12, '#a83226') for a, b in ((-.3, -.2), (.2, .3))]; v.box(-.3, 3.2, .1, .3, 3.3, .12, '#a83226'); [v.box(-.25 + .25 * math.cos(q * .4) + .2, 2.6, .35 + .25 * math.sin(q * .4), -.15 + .25 * math.cos(q * .4) + .2, 2.68, .45 + .25 * math.sin(q * .4), '#c85a2c') for q in range(16)]; M['hpPota'] = v
    v = Voxel(.05); v.box(-.9, .42, -.2, .9, .5, .2, '#7d5a3c'); [v.box(x, 0, -.18, x + .08, .42, .18, BET('#7d7f79')) for x in (-.7, .62)]; M['hpBank'] = v
    v = Voxel(.05); boru(v, (-.8, .3, 0), (.8, .3, 0), .04, '#8d9296'); [boru(v, (x, .3, 0), (x + .12, .3, 0), .3, '#23282a') for x in (-.8, .68)]; M['hpHalter'] = v
    return M


if __name__ == '__main__':
    M = kucuk(); M.update(kayalar()); AD = kucukler(); M.update({k: AD[k] for k in ('adKonteyner', 'adKasa', 'adLamba', 'adLambaL', 'adSandal0')}); CK = CM.makine(); M.update({k: CK[k] for k in ('clVaril', 'clYikik0', 'clYikik1') if k in CK})
    M.update({'hpDuvar%d' % n: duvar(n) for n in range(3)}); M['hpKanat'] = kanat()
    for ad, r in (('hpKule', kule()), ('hpIsik', isildak()), ('hpKapi', ana_kapi()), ('hpFener', fener()), ('hpMutfak', blok(10.4, 15.6, 5.6, 'MUTFAK', .1, 0)), ('hpBBlok', blok(16.0, 12.2, 8.2, 'B BLOK', .3, 1)), ('hpMudur', blok(20.2, 9.6, 8.2, 'MÜDÜR', 0, 2)), ('hpAtolye', blok(18.6, 11.2, 5.4, 'ATÖLYE', 0, 1)), ('hpNizam', blok(6.0, 3.8, 3.0, '', -1.2, 0))): M[ad], M[ad + 'L'] = r
    yaz_glb({k: m for k, m in M.items() if m.v}, sys.argv[1])
