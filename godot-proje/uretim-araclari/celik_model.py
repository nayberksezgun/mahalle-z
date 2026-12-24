#!/usr/bin/env python3
"""Fabrika (demir çelik) modelleri -> varliklar/celik.glb. Kök: ön cephenin ortası, bina -z yönünde, önü +z (makine ve küçük eşyada ortası). Kullanım: python3 celik_model.py <ham.glb>; sonra nesne_hafiflet.py 14"""
import sys, math
from voxel_modeller import hexc, yaz_glb
from ada_model import kucukler, hs, KR, BT, ONB, cam, cati, HARF
import kasaba_model as KS
from kasaba_model import TAS
from sehir_model import doldur
from bina_model import Voxel, lek, siva, yazi, kapi
from sualti2_model import PAS
HARF.update({k: q.split() for k, q in {'S': '111 100 111 001 111', 'R': '111 101 110 101 101', 'E': '111 100 111 100 111', 'A': '111 101 111 101 101', 'K': '101 101 110 101 101', 'D': '110 101 101 101 110', 'M': '10001 11011 10101 10001 10001', 'Z': '111 001 010 100 111', 'N': '1001 1101 1011 1001 1001', 'Ç': '111 100 100 111 010', 'L': '100 100 100 100 111', 'H': '101 101 111 101 101', 'V': '101 101 101 101 010', 'Y': '101 101 111 010 010', 'İ': '1 0 1 1 1', 'P': '111 101 111 100 100', 'O': '111 101 101 101 111'}.items()}); HARF.setdefault('Ö', '101 000 111 101 111'.split()); HARF.setdefault('2', '111 001 111 100 111'.split())
CL = lambda c='#5f666a', s=0, p=.22: PAS(c, s, p * .5)
TUGLA = lambda c='#8a4434', s=0: (lambda i, j, k: hexc(c) * ((.72 if j % 3 == 0 or (i + k + (j // 3) * 3) % 6 == 0 else .92 + .22 * hs((i + k + (j // 3) * 3) // 6, j // 3, 0, s)) * (.72 + .28 * min(1, j / 18)) * (.8 if hs(i // 7, j // 9, k // 7, s) > .86 else 1)))
KOR = lambda i, j, k: (hexc('#ffd860'), hexc('#ff9a2c'), hexc('#ff6a1c'))[int(hs(i, j, k, 3) * 2.99)]


def sil(v, x, z, y0, y1, r, c, r1=None, ic=0):
    """dik silindir (koni): r altta, r1 üstte; ic: içi boş kalınlık"""
    d = v.r; n = max(1, round((y1 - y0) / d)); r1 = r if r1 is None else r1
    for q in range(n):
        R = r + (r1 - r) * q / n; m = int(R / d) + 1
        for a in range(-m, m + 1):
            for b in range(-m, m + 1):
                h = math.hypot(a + .5, b + .5) * d
                if h <= R and h > R - (ic or max(.35, d * 2.2)): v.box(x + a * d, y0 + q * d, z + b * d, x + a * d + d, y0 + q * d + d, z + b * d + d, c)


def boru(v, p, q, r, c):
    """eksene paralel boru"""
    d = v.r; m = int(r / d) + 1; e = max(range(3), key=lambda i: abs(q[i] - p[i])); lo, hi = min(p[e], q[e]), max(p[e], q[e]); o = [i for i in range(3) if i != e]
    for a in range(-m, m + 1):
        for b in range(-m, m + 1):
            if math.hypot(a + .5, b + .5) * d <= r:
                A = [0] * 3; B = [0] * 3; A[e], B[e] = lo, hi
                for i, w in zip(o, (a, b)): A[i] = p[i] + w * d; B[i] = A[i] + d
                v.box(*A, *B, c)


def firin():
    """yüksek fırın: taban sahası, boğumlu gövde, tepe donanımı, eğik skip köprüsü, borular"""
    v, L = Voxel(.2), Voxel(.2); G = CL('#6a4a3c', 1, .4); K = CL('#4f565a', 2); v.box(-8, 0, -9, 8, 1.2, 0, BT('#7a7468', 3)); v.box(-8, 1.2, -9, 8, 1.4, 0, CL('#5a5f60', 3)); [v.box(x, 0, 0, x + 1.6, 1.2 - q * .2, .4 + q * .4, BT('#8a8478')) for x in (-6.4,) for q in range(6)]
    sil(v, 0, -4.6, 1.4, 4.0, 3.0, G, 3.4); sil(v, 0, -4.6, 4.0, 5.2, 3.4, G, 3.4); sil(v, 0, -4.6, 5.2, 11.0, 3.4, CL('#73503f', 4, .4), 2.0); sil(v, 0, -4.6, 11.0, 12.4, 2.0, K, 1.2)
    for y in (4.0, 5.2, 7.4, 9.6): sil(v, 0, -4.6, y, y + .2, 3.7 - max(0, y - 5.2) * .25, K)
    sil(v, 0, -4.6, 2.6, 3.2, 3.9, CL('#7d6048', 5, .3), ic=.6)                                                                 # sıcak hava halkası
    for a in range(10): t = a * .628 + .3; x, z = math.cos(t) * 3.5, -4.6 + math.sin(t) * 3.5; v.box(x - .2, 1.4, z - .2, x + .2, 2.8, z + .2, K)
    for x in (-3.6, 3.4):
        for z in (-8.2, -1.2): v.box(x, 1.4, z, x + .4, 12.6, z + .4, K)
    for y in (6.4, 9.0, 12.4):
        v.box(-3.8, y, -8.4, 4.0, y + .2, -.8, lambda i, j, k: K(i, j, k) if i % 3 and (abs(i) > 11 or k > -10 or k < -36) else None); [v.box(x, y + .8, z, x + (.2 if w == 'z' else 7.6), y + 1.0, z + (7.4 if w == 'z' else .2), '#c89a2c') for x, z, w in ((-3.8, -8.4, 'z'), (3.8, -8.4, 'z'), (-3.8, -.8, 'x'))]
    for q in range(52):                                                                      # skip köprüsü: sağ önden tepeye
        x, y = 8.0 - q * .15, 1.4 + q * .22; v.box(x, y, -5.4, x + .4, y + .3, -3.8, K); v.box(x, y + 1.0, -5.4, x + .4, y + 1.2, -5.2, K); v.box(x, y + 1.0, -4.0, x + .4, y + 1.2, -3.8, K); q % 4 or [v.box(x, y, z, x + .2, y + 1.1, z + .2, K) for z in (-5.4, -4.0)]
    v.box(4.6, 6.6, -5.0, 5.8, 7.6, -4.2, CL('#8a3a2c', 7, .3)); boru(v, (0, 12.8, -4.6), (0, 14.0, -4.6), .5, G); boru(v, (0, 13.8, -4.6), (-6.4, 13.8, -4.6), .6, CL('#7d6048', 8, .35)); boru(v, (-6.4, 13.8, -4.6), (-6.4, 3.0, -4.6), .6, CL('#7d6048', 9, .35)); sil(v, -6.4, -4.6, 1.4, 5.4, 1.3, CL('#5f5046', 6, .3))
    v.box(-1.2, 1.4, -1.4, 1.2, 3.4, -.9, BT('#4a3a32')); L.box(-.6, 1.5, -.9, .6, 2.5, -.7, KOR); L.box(-.4, 1.3, -.8, .4, 1.5, .4, KOR); v.box(-.8, 1.2, -.8, .8, 1.4, .4, '#3a2c26'); doldur(v); return v, L


def cowper():
    v = Voxel(.2); g = CL('#7a5a48', 11, .35); sil(v, 0, 0, 0, .6, 1.9, BT('#7a7468')); sil(v, 0, 0, .6, 7.6, 1.6, g); [sil(v, 0, 0, y, y + .2, 1.8, CL('#4f565a')) for y in (2.4, 4.8, 7.2)]
    for q in range(6): sil(v, 0, 0, 7.6 + q * .2, 7.8 + q * .2, 1.6 * math.sqrt(1 - (q / 6.5) ** 2), g, ic=1.7)
    boru(v, (0, 8.8, 0), (0, 9.6, 0), .3, '#4f565a'); [v.box(1.6, q * .4, -.3, 1.8, q * .4 + .1, .3, '#3f4548') for q in range(22)]; doldur(v); return v


def baca(serit=True, H=17, deniz=False):
    v, L = Voxel(.2), Voxel(.2); T = TUGLA('#8a4838', 5); f = (lambda i, j, k: (hexc('#a83a30') if (j // 9) % 2 == 0 else hexc('#d8d0c0')) * (.82 + .2 * hs(i // 3, j // 3, k // 3)) * (.75 if j > H * 5 - 5 else 1)) if serit else T
    v.box(-1.8, 0, -1.8, 1.8, 1.6, 1.8, T); v.box(-2, 1.6, -2, 2, 1.8, 2, BT('#8f8672')); sil(v, 0, 0, 1.8, H, 1.5, f, .9); sil(v, 0, 0, H, H + .2, 1.1, '#2c2624', ic=.4)
    [v.box(-.3, q * .4 + .4, 1.5 - q * .4 * .6 / H, .3, q * .4 + .5, 1.8 - q * .4 * .6 / H, '#3f4548') for q in range(int((H - 1) / .4))]
    if deniz:
        v.box(-2.4, 7.4, -2.4, 2.4, 7.6, 2.4, CL('#4f565a')); [v.box(x, 7.6, z, x + a, 8.4, z + b, '#c89a2c') for x, z, a, b in ((-2.4, -2.4, .1, 4.8), (2.3, -2.4, .1, 4.8), (-2.4, 2.3, 4.8, .1))]; v.box(-2.2, 7.6, .8, -.9, 8.6, 2.0, '#4a5a4a'); v.box(.9, 7.6, 1.0, 2.0, 8.4, 1.9, '#7a5a3c'); v.box(1.0, 8.4, 1.2, 1.8, 8.9, 1.7, '#2c3236'); L.box(1.1, 8.5, 1.65, 1.5, 8.8, 1.75, '#7dff9a')
        v.box(-.1, H, -.1, .1, H + 3.4, .1, '#c8ccc8'); [v.box(-w, H + y, -.1, w, H + y + .1, .1, '#c8ccc8') for y, w in ((1.2, 1.1), (2.0, .8), (2.8, .5))]; L.box(-.1, H + 3.4, -.1, .1, H + 3.6, .1, '#ff5040')
    doldur(v); return v, L


def kule():
    """soğutma kulesi"""
    v = Voxel(.3); H = 12
    for q in range(int(H / .3)): y = q * .3; R = 3.3 + 2.5 * ((y - 8.4) / 8.4) ** 2 if y < 8.4 else 3.3 + .5 * ((y - 8.4) / 3.6) ** 2; sil(v, 0, 0, y, y + .3, R, (lambda i, j, k: hexc('#a8a294') * (.84 + .14 * (int((math.atan2(k, i) + 4) * 9) % 2) + .08 * hs(i // 3, j // 5, k // 3)) * (.78 if hs(i // 2, 1, k // 2) > .8 and j > 10 else 1)) if y > 1.4 else (lambda i, j, k: hexc('#7a7468') if int((math.atan2(k, i) + 4) * 6) % 2 else None), ic=.6)
    return v


def tugla_bina(W, D, H, ad, s=0, kat=1, cerceve='#c9c0a8', cat='testere', kapi_x=0, vit=True):
    """tuğla sanayi binası: yüksek kemerli pencereler, testere dişli çatı, tabela"""
    v, L = Voxel(.1), Voxel(.1); T = TUGLA(('#8f4a38', '#96543e', '#7d4236')[s % 3], s); v.box(-W, 0, -D, W, H, 0, T); v.box(-W, 0, -D - .02, W, .5, .05, BT('#7a7468')); v.box(-W - .1, H, -D - .1, W + .1, H + .25, .1, cerceve)
    [v.box(x, .5, 0, x + .3, H, .12, T) for x in (-W, W - .3)]
    if cat == 'testere':
        n = max(2, int(D // 2.2)); g = D / n
        for a in range(n):
            for q in range(int(g / .1)): z = -D + a * g + q * .1; y = H + .25 + (g - q * .1) * .55; v.box(-W + .1, y - .1, z, W - .1, y, z + .1, CL('#5f5a52', 9, .35)); v.box(-W + .1, H + .2, z, -W + .2, y, z + .1, T); v.box(W - .2, H + .2, z, W - .1, y, z + .1, T)
            z = -D + a * g; v.box(-W + .2, H + .25, z, W - .2, H + .25 + g * .55, z + .1, lambda i, j, k: '#3f4548' if i % 6 == 0 else ('#7f9fa8' if hs(i // 6, a, 1, s) > .35 else '#1c2226'))
    else: v.box(-W + .2, H + .25, -D + .2, W - .2, H + .35, -.2, BT('#6f6a60')); [v.box(x, H + .3, z, x + .9, H + 1.0, z + .7, '#8d9296') for x, z in ((-W + 1, -D + 1), (W - 2.2, -D + 1.6))]
    hh = (H - .9) / kat
    for n in range(kat):
        y0 = .8 + n * hh; x = -W + .7
        while x < W - 1.2:
            if n or abs(x + .5 - kapi_x) > 1.5:
                h = hh - 1.0
                for j in range(int(h / .1)): w = .5 if j * .1 < h - .4 else .5 * math.sqrt(max(0, 1 - ((j * .1 - h + .4) / .42) ** 2)); v.box(x + .5 - w - .1, y0 + j * .1, 0, x + .5 + w + .1, y0 + j * .1 + .1, .06, cerceve); v.box(x + .5 - w, y0 + j * .1, .01, x + .5 + w, y0 + j * .1 + .1, .08, lambda i, jj, k: '#3f4548' if i % 4 == 0 or jj % 5 == 0 else ('#12171a' if hs(i // 4, jj // 5, int(x * 3), s) > .6 else '#5f7f88'))
            x += 1.75
    for t, a in ((W, 1), (-W, -1)):
        z = -D + .8
        while z < -1.0:
            for n in range(kat): cam(v, z, .9 + n * hh, t, .9, hh - 1.2, 'x', None, cerceve, ac=a, kirik=hs(int(z * 4), n, s) > .5)
            z += 2.0
    v.box(kapi_x - 1.0, 0, .02, kapi_x + 1.0, 2.2, .14, lambda i, j, k: hexc('#4a5a5f') * (.75 if i % 4 == 0 else 1) * (.8 + .25 * hs(i // 3, j // 4, 1))); v.box(kapi_x - 1.15, 2.2, 0, kapi_x + 1.15, 2.4, .3, cerceve); g = sum(len(HARF[h][0]) + 1 for h in ad) * .05 + .2
    v.box(kapi_x - g, 2.55, .05, kapi_x + g, 3.25, .16, '#1f262a'); yazi(L, ad, kapi_x, 2.65, .16, '#ffd890', .1); L.box(kapi_x - .15, 2.35, .3, kapi_x + .15, 2.5, .4, '#ffcf80'); doldur(v); return v, L


def depo():
    """sac hangar: tonoz çatı"""
    v, L = Voxel(.1), Voxel(.1); W, D = 5.0, 8.0; c = CL('#74787a', 21, .30)
    for a in range(int(W * 10)):
        y = 2.0 + 2.4 * math.sqrt(1 - (a / (W * 10)) ** 2); [v.box(x, y - .15, -D, x + .1, y, 0, lambda i, j, k: c(i, j, k) * (.78 if k % 4 == 0 else 1)) for x in (a * .1, -a * .1 - .1)]; [v.box(x, 0, z, x + .1, y - .1, z + .1, lambda i, j, k: c(i, j, k) * (.8 if i % 4 == 0 else 1)) for x in (a * .1, -a * .1 - .1) for z in (-.1, -D)]
    for x in (-W, W - .1): v.box(x, 0, -D, x + .1, 2.1, 0, lambda i, j, k: c(i, j, k) * (.78 if k % 4 == 0 else 1))
    v.box(-1.8, 0, 0, 1.8, 2.8, .1, lambda i, j, k: hexc('#7d4a34') * (.75 if j % 4 == 0 else 1) * (.8 + .3 * hs(i // 4, j // 4, 2))); v.box(-1.2, 3.1, 0, 1.2, 3.75, .1, '#1f262a'); yazi(L, 'DEPO 2', 0, 3.15, .1, '#ffd890', .1); v.box(2.6, 1.0, 0, 3.4, 1.8, .06, '#1a1c1e'); v.box(2.75, 1.15, .06, 3.25, 1.65, .1, '#c8ccc8'); doldur(v); return v, L


def idare():
    """idare binası: üç katlı beton, geniş pencereler, çatıda Kara Bayrak"""
    v, L = Voxel(.1), Voxel(.1); W, D = 6.0, 5.0; v.box(-W, 0, -D, W, 5.6, 0, lek('#b0a890', 31)); v.box(-W - .15, 5.6, -D - .15, W + .15, 5.85, .2, '#8a8474'); v.box(-W, 0, 0, W, .5, .05, BT('#7a7468'))
    for y in (.8, 2.5, 4.1):
        v.box(-W + .4, y - .15, 0, W - .4, y + 1.05, .05, '#8f8672')
        for q in range(13):
            x = -W + .5 + q * .86
            if y > 1 or abs(x + .35) > 1.3: v.box(x, y, .02, x + .68, y + .9, .08, lambda i, j, k: '#5a4a34' if hs(q, int(y), 5) > .8 and j % 3 else ('#101518' if hs(q, int(y), 7) > .72 else ('#7f9fa8' if (i + j) % 9 < 2 else '#34474f')))
    v.box(-1.4, 0, 0, 1.4, 2.2, .3, BT('#9a9284')); v.box(-.9, 0, .3, .9, 1.9, .36, '#2f3a3e'); v.box(-2.0, 2.2, 0, 2.0, 2.4, 1.4, '#8a8474'); [v.box(x, 0, 1.1, x + .2, 2.2, 1.3, '#8a8474') for x in (-1.9, 1.7)]
    v.box(-4.2, 5.85, -.6, 4.2, 7.15, -.4, '#3a2c26'); yazi(L, 'DEMİR ÇELİK', 0, 6.0, -.4, '#ffb060', .2)
    v.box(4.6, 5.85, -3.0, 4.7, 9.4, -2.9, '#c8ccc8'); [v.box(4.7 + i * .1, 8.0 + .08 * round(math.sin(i * .5)), -3.0, 4.8 + i * .1, 9.2 + .08 * round(math.sin(i * .5)), -2.92, '#17181a' if hs(i // 3, 1) < .93 else '#c8ccc8') for i in range(17)]
    for t, a in ((W, 1), (-W, -1)):
        for y in (.8, 2.5, 4.1):
            for z in (-4.0, -2.2): cam(v, z, y, t, 1.0, .9, 'x', None, '#8f8672', ac=a)
    v.box(-4.6, 5.85, -4, -3.0, 6.9, -2.6, '#8d9296'); doldur(v); return v, L


def isci_evi(s=0):
    """ikiz işçi evi: tek kat tuğla, sac çatı, önünde merdiven"""
    v = Voxel(.1); W, D = 3.4, 3.4; T = TUGLA(('#96543e', '#a06a4c')[s], s + 7); v.box(-W, 0, -D, W, 2.3, 0, T); n = 12
    for q in range(n): v.box(-W - .3, 2.3 + q * .1, -D - .3 + q * .17, W + .3, 2.4 + q * .1, .3 - q * .17, lambda i, j, k: CL(('#6f5a4c', '#5f6a66')[s], 5, .4)(i, j, k) * (.8 if i % 5 == 0 else 1))
    for x, m in ((-1.7, -1), (1.7, 1)): kapi(v, x, .85, 1.6, 0, ('#4a6a5a', '#7a4a34')[(s + (m > 0)) % 2]); cam(v, x + m * .7 - (.35 if m < 0 else -.0) - .2, .8, 0, .65, .8, kep=None, cer='#cfc6ae', kirik=s and m > 0)
    v.box(-.05, 0, -D, .05, 2.6, .1, '#6a3a2c'); [v.box(x, 2.6, -2.2, x + .5, 4.0, -1.7, TUGLA('#7d4236', 3)) for x in (-1.9, 1.4)]
    for t, a in ((W, 1), (-W, -1)): cam(v, -2.1, .8, t, .7, .8, 'x', None, '#cfc6ae', ac=a)
    doldur(v); return v


def makine():
    M = {}; K = CL('#4f565a', 2); SA = '#c89a2c'
    # hol kolonu (tepesinde konsol), tavan kirişi, gezer vinç
    v = Voxel(.1); v.box(-.35, 0, -.35, .35, .3, .35, BT('#8a8478')); [v.box(x, .3, -.25, x + .1, 6.0, .25, K) for x in (-.25, .15)]; v.box(-.2, .3, -.05, .2, 6.0, .05, K); v.box(-.3, 6.0, -.4, .3, 6.2, .4, K); v.box(-.26, .3, -.26, .26, 1.3, .26, lambda i, j, k: SA if ((i + j + k) // 3) % 2 else '#1c1d1f'); M['clKolon'] = v
    v = Voxel(.2); v.box(-4, 6.2, -.2, 4, 6.4, .2, K); v.box(-4, 7.0, -.2, 4, 7.2, .2, K); [v.line((x, 6.3, 0), (x + 1, 7.1, 0), '#4f565a') or v.line((x + 1, 7.1, 0), (x + 2, 6.3, 0), '#4f565a') for x in range(-4, 4, 2)]; M['clKiris'] = v
    # ergimiş çelik potası, taşıyıcı askısıyla
    v, L = Voxel(.1), Voxel(.1); sil(v, 0, 0, .3, 2.0, .9, CL('#5a463c', 5, .35), 1.2, .25); sil(v, 0, 0, 1.0, 1.2, 1.2, K, ic=.3); sil(v, 0, 0, .3, .4, .9, K, ic=2); sil(L, 0, 0, 1.75, 1.85, 1.0, KOR, ic=2); [v.box(x, 1.1, -.12, x + .15, 3.0, .12, K) for x in (-1.45, 1.3)]; v.box(-1.45, 3.0, -.15, 1.45, 3.25, .15, SA); [v.box(x, 0, z, x + .3, .3, z + .3, K) for x in (-.8, .5) for z in (-.8, .5)]; M['clPota'], M['clPotaL'] = v, L
    # döküm kalıpları
    v, L = Voxel(.1), Voxel(.1); v.box(-2.2, 0, -1.0, 2.2, .3, 1.0, BT('#6f6a60')); [(v.box(x, .3, -.8, x + .7, .8, .8, CL('#5f5046', int(x * 9), .3)), v.erase(x + .15, .5, -.65, x + .55, .9, .65), L.box(x + .15, .5, -.65, x + .55, .65, .65, KOR) if n in (1, 2, 4) else v.box(x + .15, .5, -.65, x + .55, .62, .65, '#3a3f42')) for n, x in enumerate((-2.1, -1.2, -.35, .5, 1.4))]; M['clKalip'], M['clKalipL'] = v, L
    # konveyör parçası 2 m, uç parçası
    v = Voxel(.1); v.box(-1, .7, -.6, 1, .8, .6, lambda i, j, k: hexc('#26282a') * (1.35 if i % 5 == 0 else 1)); [v.box(-1, .55, z, 1, .85, z + .12, CL('#8a6a2c', 3, .3)) for z in (-.72, .6)]; [v.box(x, 0, z, x + .12, .6, z + .12, K) for x in (-.8, .7) for z in (-.65, .55)]; [v.box(x, .5, -.55, x + .15, .65, .55, '#8d9296') for x in (-.7, 0, .6)]; M['clBant'] = v
    # dev dövme presi
    v, L = Voxel(.1), Voxel(.1); G = CL('#4a6a5c', 13, .25); v.box(-1.9, 0, -1.4, 1.9, .5, 1.4, BT('#7a7468')); [v.box(x, .5, -1.0, x + .8, 5.0, 1.0, G) for x in (-1.7, .9)]; v.box(-1.8, 4.6, -1.15, 1.8, 6.0, 1.15, G); v.box(-.9, .5, -.8, .9, 1.1, .8, CL('#5f666a', 7)); [v.box(-1.8, y, 1.0, -.9, y + .1, 1.05, SA) for y in (.7, 1.0, 1.3)]; v.box(-1.7, 4.65, 1.15, 1.7, 5.85, 1.25, '#1f262a'); yazi(L, 'PRES', 0, 4.8, 1.25, '#ffd890', .2); sil(v, 0, 0, 6.0, 6.6, .7, CL('#5f666a', 9)); v.box(1.75, 1.2, .9, 2.1, 2.1, 1.2, '#8d9296'); L.box(1.85, 1.8, 1.2, 1.95, 1.9, 1.25, '#7dff9a'); L.box(-.3, 1.1, -.2, .3, 1.25, .2, KOR); M['clPres'], M['clPresL'] = v, L
    v = Voxel(.1); v.box(-.75, 0, -.65, .75, .6, .65, CL('#7d8488', 8)); v.box(-.7, 0, -.6, .7, .1, .6, '#5f666a'); v.box(-.35, .6, -.35, .35, 3.2, .35, '#b8bcb8'); M['clPresB'] = v      # inen baş (kökü altı)
    v, L = Voxel(.1), Voxel(.1); v.box(-.35, 0, -.25, .35, .1, .25, '#2c2624'); L.box(-.3, .05, -.2, .3, .3, .2, KOR); M['clKor'], M['clKorL'] = v, L
    # montaj tezgâhı, torna
    v = Voxel(.1); v.box(-1.6, .8, -.6, 1.6, .95, .6, ONB('#7a5a3c', 3)); [v.box(x, 0, z, x + .15, .8, z + .15, K) for x in (-1.5, 1.35) for z in (-.5, .35)]; v.box(-1.6, .95, -.6, 1.6, 1.9, -.5, CL('#5a6a5f', 4)); [v.box(-1.4 + q * .4, 1.2 + .3 * (q % 2), -.5, -1.3 + q * .4, 1.7, -.42, ('#b8bcb8', '#a83a30', '#8d9296')[q % 3]) for q in range(8)]; v.box(-1.2, .95, -.2, -.7, 1.3, .2, '#3f5a6a'); v.box(.2, .95, -.1, 1.2, 1.05, .1, '#b8bcb8'); M['clTezgah'] = v
    v = Voxel(.1); v.box(-1.7, 0, -.5, 1.7, .7, .5, CL('#4a6a5c', 15)); v.box(-1.7, .7, -.5, -.7, 1.6, .5, CL('#4a6a5c', 16)); boru(v, (-.7, 1.2, 0), (-.4, 1.2, 0), .35, '#8d9296'); boru(v, (-.4, 1.2, 0), (1.1, 1.2, 0), .12, '#c8ccc8'); v.box(1.1, .7, -.3, 1.6, 1.4, .3, CL('#4a6a5c', 17)); v.box(-.2, .7, .1, .3, 1.0, .5, '#8d9296'); M['clTorna'] = v
    # mıknatıslı hurda vinci (portal), ekseni x
    v, L = Voxel(.2), Voxel(.2)
    for x in (-7, 6.6):
        for z in (-2.4, 2.0): v.line((x + .2, 0, z), (x + .2, 8, z * .3), '#b8862c', 2)
        v.box(x - .2, 0, -3, x + .8, .5, 3, K)
    v.box(-9, 8, -.8, 9, 8.4, -.4, CL('#b8862c', 5, .25)); v.box(-9, 8, .4, 9, 8.4, .8, CL('#b8862c', 6, .25)); v.box(-9, 9, -.8, 9, 9.2, -.6, CL('#b8862c', 7, .25)); v.box(-9, 9, .6, 9, 9.2, .8, CL('#b8862c', 8, .25)); [v.box(x, 8.4, z, x + .2, 9, z + .2, '#8a6420') for x in range(-9, 9, 1) for z in (-.8, .6)]
    L.box(-9, 9.2, -.1, -8.8, 9.4, .1, '#ff5040'); L.box(8.8, 9.2, -.1, 9, 9.4, .1, '#ff5040'); M['clVinc'], M['clVincL'] = v, L
    v = Voxel(.2); v.box(-1, 7.4, -1.2, 1, 9.4, 1.2, CL('#8a3a2c', 9)); v.box(-.8, 6.2, .8, .8, 7.6, 2.2, '#3f5a6a'); v.box(-.6, 6.6, 2.2, .6, 7.3, 2.3, '#7f9fa8'); M['clVincA'] = v
    v = Voxel(.2); [v.box(x, .6, 0, x + .1, 4.6, .1, '#1c1d1f') for x in (-.3, .3)]; sil(v, 0, 0, 0, .6, 1.4, CL('#3f4548', 3), ic=2); sil(v, 0, 0, .1, .3, 1.5, '#c89a2c', ic=.2); M['clVincM'] = v
    v = Voxel(.2); [v.box((hs(q, 1) - .5) * 2.2, -.9 + hs(q, 2) * .6, (hs(q, 3) - .5) * 2.2, .5 + (hs(q, 1) - .5) * 2.2, -.05 - .3 * hs(q, 5), .5 + (hs(q, 3) - .5) * 2.2, CL(('#7a4a34', '#5f666a', '#8a5a3c')[q % 3], q, .3)) for q in range(20)]; M['clVincH'] = v
    # hurda ve kömür yığınları
    for n in range(3):
        v = Voxel(.2); R = (2.0, 2.8, 2.4)[n]
        for q in range(110 + n * 50):
            a, u = hs(q, 1, n) * 6.28, math.sqrt(hs(q, 2, n)) * R; x, z = math.cos(a) * u, math.sin(a) * u * .75; h = (1 - u / R) * (1.6 + n * .5); y = h * hs(q, 3, n); w, d, e = .2 + hs(q, 4, n) * .9, .2 + hs(q, 5, n) * .5, .2 + hs(q, 6, n) * .3; c = ('#7a4a34', '#8a5a3c', '#5f666a', '#6a4030', '#4a5a5f', '#8a7a4c', '#8a3a2c')[int(hs(q, 7, n) * 6.99)]; v.box(x - w / 2, y, z - d / 2, x + w / 2, y + e, z + d / 2, CL(c, q, .4))
        M['clHurda%d' % n] = v
    for n in range(2):
        v = Voxel(.2); R = 2.6 + n * .8
        for a in range(-18, 19):
            for b in range(-18, 19):
                u = math.hypot(a * .2, b * .2 * 1.25); h = (1 - u / R) * (1.9 + n * .5) + .3 * (hs(a // 2, b // 2, n) - .5)
                if h > .05: v.box(a * .2, 0, b * .2, a * .2 + .2, h, b * .2 + .2, lambda i, j, k: hexc('#24262a') * (.7 + .8 * hs(i, j, k)))
        M['clKomur%d' % n] = v
    # demiryolu (2 m, doğu-batı), lokomotif, vagonlar
    v = Voxel(.1); [v.box(x, 0, -1.1, x + .3, .1, 1.1, ONB('#4a3a2c', 2)) for x in (-.9, -.25, .4)]; [v.box(-1, .1, z, 1, .22, z + .1, '#8a8078') for z in (-.72, .62)]; M['clRay'] = v
    def tekerler(v, X): [boru(v, (x, .5, z), (x, .5, z + .15), .38, '#1c1d1f') for x in X for z in (-.8, .65)]
    v, L = Voxel(.1), Voxel(.1); g = CL('#8a3a2c', 31, .22); tekerler(v, (-2.6, -1.7, 1.7, 2.6)); v.box(-3.4, .7, -1.0, 3.4, 1.1, 1.0, '#2c3236'); v.box(-3.2, 1.1, -.85, 1.0, 2.3, .85, g); v.box(1.0, 1.1, -1.0, 3.2, 3.1, 1.0, g); v.box(.9, 3.1, -1.1, 3.3, 3.25, 1.1, '#2c3236'); [v.box(1.4, 2.1, z, 2.8, 2.8, z + .06, '#34474f') for z in (-1.04, 1.0)]; v.box(3.2, 2.1, -.7, 3.26, 2.8, .7, '#34474f'); [v.box(x, 1.4, .85, x + .5, 2.0, .9, '#2c3236') for x in (-2.8, -2.1, -1.4, -.7)]; v.box(-3.2, 1.6, .85, 1.0, 1.72, .92, SA); v.box(-2.4, 2.3, -.2, -2.0, 2.8, .2, '#2c2624'); v.box(-3.5, .8, -.9, -3.4, 1.2, .9, lambda i, j, k: SA if ((k + j) // 3) % 2 else '#1c1d1f'); L.box(-3.28, 1.8, -.2, -3.2, 2.1, .2, '#ffe2a0'); M['clLoko'], M['clLokoL'] = v, L
    v = Voxel(.1); tekerler(v, (-2.0, -1.2, 1.2, 2.0)); v.box(-2.8, .7, -1.0, 2.8, .9, 1.0, '#2c3236'); [v.box(-2.8 + (0 if a else .0), .9, z, 2.8, 2.1, z + .1, lambda i, j, k: CL('#6a4a3c', 33, .4)(i, j, k) * (.75 if i % 9 == 0 else 1)) for a, z in enumerate((-1.0, .9))]; [v.box(x, .9, -1.0, x + .1, 2.1, 1.0, CL('#6a4a3c', 34, .4)) for x in (-2.8, 2.7)]; v.box(-2.7, .9, -.9, 2.7, 1.9, .9, lambda i, j, k: hexc('#24262a') * (.7 + .8 * hs(i // 2, j // 2, k // 2)) if j < 17 + 3 * hs(i // 3, 1, k // 3) else None); M['clVagon'] = v
    v, L = Voxel(.1), Voxel(.1); tekerler(v, (-1.8, -1.0, 1.0, 1.8)); v.box(-2.4, .7, -.9, 2.4, .95, .9, '#2c3236'); sil(v, 0, 0, .95, 2.5, .8, CL('#5a463c', 35, .4), 1.1, .25); sil(L, 0, 0, 2.25, 2.35, .9, KOR, ic=2); [v.box(x, .95, -.3, x + .4, 1.9, .3, K) for x in (-1.7, 1.3)]; M['clPotaVagon'], M['clPotaVagonL'] = v, L
    # çevre duvarı, kapı, boru köprüsü, tank, nöbet kulesi, elektrik panosu
    v = Voxel(.1); v.box(-1, 0, -.12, 1, 2.0, .12, lambda i, j, k: lek('#8f897c', 41)(i, j, k) * (.8 if j % 7 == 0 else 1)); v.box(-1.05, 0, -.2, -.85, 2.2, .2, BT('#7a7468')); [v.box(-1, y, -.03, 1, y + .05, .03, '#4f5456') for y in (2.15, 2.35)]; [v.box(x, 2.0, -.05, x + .06, 2.45, .05, '#4f5456') for x in (-.95, 0)]; M['clDuvar'] = v
    v, L = Voxel(.1), Voxel(.1); [v.box(x, 0, -.5, x + .9, 4.6, .5, TUGLA('#8f4a38', 2)) for x in (-5.4, 4.5)]; v.box(-5.6, 4.6, -.6, 5.6, 4.8, .6, '#8f8672'); v.box(-4.5, 4.7, -.1, 4.5, 5.95, .1, '#3a2c26'); yazi(L, 'DEMİR ÇELİK', 0, 4.8, .1, '#ffb060', .2); v.box(-4.5, .2, -.1, -4.3, 2.4, .1, K); [v.box(-4.4 - 0 * q, .3 + q * .3, .1 + 0, -4.35, .35 + q * .3, 2.6, K) for q in range(7)]; [v.box(4.35, .3 + q * .3, .1, 4.4, .35 + q * .3, 2.6, K) for q in range(7)]; M['clKapi'], M['clKapiL'] = v, L
    v = Voxel(.1); [boru(v, (-2, y, z), (2, y, z), r, c) for y, z, r, c in ((3.9, -.35, .28, CL('#7d6048', 43, .35)), (3.85, .25, .18, CL('#4a6a5c', 44, .3)), (4.3, 0, .12, '#a83a30'))]; [v.box(x, 0, -.1, x + .15, 3.6, .1, K) for x in (-1.9,)]; v.box(-2.0, 3.55, -.7, -1.6, 3.7, .5, K); M['clBoru'] = v
    v = Voxel(.2); sil(v, 0, 0, 0, .4, 2.6, BT('#7a7468')); sil(v, 0, 0, .4, 4.0, 2.4, CL('#a89a84', 45, .3)); [sil(v, 0, 0, 4.0 + q * .2, 4.2 + q * .2, 2.4 - q * .7, CL('#8f8672', 46, .3), ic=3) for q in range(3)]; sil(v, 0, 0, 2.2, 2.6, 2.45, '#a83a30'); [v.box(2.3, q * .4, -.3, 2.5, q * .4 + .1, .3, '#3f4548') for q in range(11)]; doldur(v); M['clTank'] = v
    v, L = Voxel(.1), Voxel(.1); [v.box(x, 0, z, x + .15, 3.2, z + .15, K) for x in (-.9, .75) for z in (-.9, .75)]; v.box(-1.1, 3.2, -1.1, 1.1, 3.35, 1.1, ONB('#6a4c36', 4)); [v.box(a, 3.35, b, a + c, 4.1, b + e, CL('#5a5f52', 47)) for a, b, c, e in ((-1.1, -1.1, 2.2, .1), (-1.1, 1.0, 2.2, .1), (-1.1, -1.1, .1, 2.2), (1.0, -1.1, .1, 2.2))]; [v.box(x, 4.1, z, x + .1, 5.2, z + .1, K) for x in (-1.1, 1.0) for z in (-1.1, 1.0)]; v.box(-1.3, 5.2, -1.3, 1.3, 5.35, 1.3, CL('#5f5a52', 48, .4)); v.box(.4, 4.1, 1.0, .9, 4.5, 1.3, '#3f4548'); L.box(.45, 4.15, 1.3, .85, 4.45, 1.36, '#ffe8b0'); [v.box(-.3, q * .3, .9, .3, q * .3 + .06, .96, K) for q in range(11)]; M['clKule'], M['clKuleL'] = v, L
    v, L = Voxel(.1), Voxel(.1); v.box(-.5, 0, -.3, .5, 1.6, .3, CL('#5a6a72', 49)); v.box(-.42, .9, .3, .42, 1.5, .33, '#23282a'); L.box(-.35, 1.25, .33, -.2, 1.4, .37, '#ff5040'); L.box(-.05, 1.25, .33, .1, 1.4, .37, '#ffc24a'); L.box(.22, 1.25, .33, .37, 1.4, .37, '#7dff9a'); v.box(-.1, .4, .3, .1, .8, .45, '#c8302c'); M['clKumanda'], M['clKumandaL'] = v, L
    v = Voxel(.1); [(sil(v, x, z, 0, .9, .3, CL(c, n, .3), ic=1)) for n, (x, z, c) in enumerate(((-.4, 0, '#8a3a2c'), (.3, -.2, '#3f5a6a'), (.1, .45, '#8a6a2c')))]; M['clVaril'] = v
    v = Voxel(.1); [v.box(x, .0, -1.2, x + .35, .3, 1.2, CL('#8a5a44', n, .35)) for n, x in enumerate((-1.0, -.6, -.2, .2, .6))]; [v.box(x, .3, -1.1, x + .35, .6, 1.1, CL('#7d6a5c', n + 9, .35)) for n, x in enumerate((-.8, -.4, 0, .4))]; [v.box(x, .6, -1.2, x + .35, .9, 1.0, CL('#8a5a44', n + 5, .35)) for n, x in enumerate((-.6, -.2, .2))]; M['clKutuk'] = v
    # yıkık hol duvarı (4 m): tuğla, kemerli pencere boşlukları, düzensiz tepe
    for n in range(3):
        v = Voxel(.1); T = TUGLA('#8a4636', 60 + n)
        for i in range(-20, 20):
            h = (3.4, 2.6, 1.6)[n] + .9 * (hs(i // 4, 1, n) - .5) + .4 * (hs(i, 2, n) - .5); v.box(i * .1, 0, -.2, i * .1 + .1, h, .2, T)
        for x in (-1.2, .5): [v.erase(x + .35 - w, 1.0 + j * .1, -.2, x + .35 + w, 1.1 + j * .1, .2) for j in range(20) for w in (.42 if j < 15 else .42 * math.sqrt(max(0, 1 - ((j - 14) / 6) ** 2)),)]; v.box(x - .15, .9, -.25, x + .85, 1.0, .25, '#c9c0a8')
        [v.box((hs(q, 1, n) - .5) * 3.6, 0, .2 + hs(q, 2, n) * .8, (hs(q, 1, n) - .5) * 3.6 + .35, .1 + .2 * hs(q, 3, n), .45 + hs(q, 2, n) * .8, T) for q in range(9)]; M['clYikik%d' % n] = v
    # çelik boru istifi, ray istifi
    v = Voxel(.1); [boru(v, (-2, .3 + r * .52, (q - (5 - r) / 2) * .6 + .3), (2, .3 + r * .52, (q - (5 - r) / 2) * .6 + .3), .28, CL(('#6a6e70', '#7a5a48')[(q + r) % 2], q + r, .35)) for r in range(3) for q in range(5 - r)]; M['clBoruI'] = v
    # tavandan sarkan ışık hattı ve zincir vinci
    v, L = Voxel(.1), Voxel(.1); v.box(-3, 5.2, -.05, 3, 5.3, .05, K); [(v.box(x - .25, 4.7, -.25, x + .25, 4.95, .25, '#4a6a5c'), v.box(x - .02, 4.95, -.02, x + .04, 5.2, .04, '#1c1d1f'), L.box(x - .2, 4.62, -.2, x + .2, 4.7, .2, '#ffe2a0')) for x in (-2, 0, 2)]; M['clSarkit'], M['clSarkitL'] = v, L
    return M


if __name__ == '__main__':
    M = makine(); AD = kucukler(); KK = KS.kucuk(); M.update({k: AD[k] for k in ('adBank', 'adKonteyner', 'adBisiklet', 'adLamba', 'adLambaL', 'adKasa')}); M.update({k: KK[k] for k in ('ksDirek', 'ksPilon', 'ksTel', 'ksKazan', 'ksKale')})
    M['clCowper'] = cowper(); M['clSogutma'] = kule(); M['clIsci0'], M['clIsci1'] = isci_evi(0), isci_evi(1)
    for ad, r in (('clFirin', firin()), ('clBaca0', baca()), ('clBaca1', baca(False, 14)), ('clBacaD', baca(True, 15, True)), ('clKazanD', tugla_bina(6, 7, 5.0, 'KAZAN DAİRESİ', 0)), ('clHadde', tugla_bina(9, 7.6, 4.8, 'HADDEHANE', 2)), ('clAtolye', tugla_bina(5, 6, 3.8, 'ATÖLYE', 1, kapi_x=-2)), ('clYemek', tugla_bina(5.2, 4.6, 3.4, 'YEMEKHANE', 2, cat='duz')), ('clRevir', tugla_bina(3.8, 4.2, 3.4, 'REVİR', 1, cat='duz')), ('clDepo', depo()), ('clIdare', idare())): M[ad], M[ad + 'L'] = r
    yaz_glb({k: m for k, m in M.items() if m.v}, sys.argv[1])
