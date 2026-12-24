#!/usr/bin/env python3
"""Hapishanenin içi: odalar (duvar + zemin) ve eşyalar -> varliklar/hapis_ic.glb, yerleri veri/hapis_ic.json.
Oda kökü: dünya (0,0). Eşya kökü: tabanın ortası, önü +z. Kullanım: python3 hapis_ic_model.py <ham.glb>; sonra nesne_hafiflet.py 14"""
import sys, math, json, os
from voxel_modeller import hexc, yaz_glb
import celik_model as CM, hapis_model as HM
from ada_model import hs, ONB
from bina_model import Voxel, yazi
BET, boru, CL = HM.BET, CM.boru, CM.CL
SIL = lambda v, x, z, r, y0, y1, c: CM.sil(v, x, z, y0, y1, r, c, ic=99)
BD = os.path.dirname(os.path.abspath(__file__))
TAHTA = lambda c='#7a5636', s=0, e=6: (lambda i, j, k: hexc(c) * (.68 if j % e == 0 else .86 + .24 * hs((i + k) // 14, j // e, 1, s)))
SAC = lambda c='#6d7a80', s=0, p=.92: (lambda i, j, k: hexc('#7a4a30' if hs(i // 3, j // 3, k // 3, s) > p else c) * (.88 + .16 * hs(i // 5, j // 7, k // 5, s)))


# ------------------------------------------------------------ oda: duvar ve zemin
def boya(tur, s=0):
    """duvar yüzeyi: altta yağlı boya, üstte badana, dökük yerlerde tuğla; mutfakta fayans, müdürde ahşap lambri, bodrumda taş"""
    A, U, C = {'hucre': ('#4f6f62', '#b9b7a2', '#2f4038'), 'mudur': ('#5a3826', '#a8906a', '#3a2418'), 'atolye': ('#6a5a4a', '#9a9486', '#4a4038')}.get(tur, ('#4f6f62', '#b9b7a2', '#2f4038'))
    def f(i, j, k):
        q = i + k
        if tur == 'mutfak':
            if j < 14: return '#8f9690' if j % 3 == 0 or q % 3 == 0 else (hexc('#6a5a4c') if hs(q // 3, j // 3, 0, s) > .93 else hexc('#c9d0c8') * (.86 + .16 * hs(q // 3, j // 3, 1, s)))
            return hexc('#a9ad9c') * (.88 + .14 * hs(q // 5, j // 3, 2, s))
        if tur == 'tas':
            r = j // 4; p = q + (4 if r % 2 else 0); return hexc('#3f3d38') if j % 4 == 0 or p % 8 == 0 else hexc('#4f6440' if hs(p // 8, r, 3, s) > .86 else '#77736a') * (.74 + .34 * hs(p // 8, r, 0, s))
        if hs(q // 6, j // 5, 5, s) > .93 and j > 2 and tur != 'mudur': return hexc('#6a4436' if j % 3 == 0 or (q + (3 if (j // 3) % 2 else 0)) % 6 == 0 else '#96604a')
        if j == 11: return C
        if j < 11: return hexc(A) * ((.7 if q % 7 == 0 else 1) if tur == 'mudur' else 1) * (.86 + .16 * hs(q // 6, j // 4, 1, s)) * (.7 if j < 1 else 1)
        return hexc(U) * (.84 + .18 * hs(q // 7, j // 4, 2, s)) * (.86 if hs(q // 2, 1, 4, s) > .9 and j > 13 else 1)
    return f


def zem(tur, s=0):
    def f(i, j, k):
        a, b = i // 8, k // 8; t = hs(a, 0, b, s); u = hs(i // 2, 1, k // 2, s)
        if tur == 'tas':
            r = k // 6; a = (i + (5 if r % 2 else 0)) // 10; return hexc('#34332f') if k % 6 == 0 or (i + (5 if r % 2 else 0)) % 10 == 0 else hexc('#4c5a40' if hs(a, 2, r, s) > .85 else '#5f5c55') * (.76 + .3 * hs(a, 0, r, s))
        if tur == 'mudur': r = k // 3; return hexc('#6a4228') * (.66 if k % 3 == 0 or (i + r * 7) % 22 == 0 else .82 + .3 * hs((i + r * 7) // 22, 0, r, s))
        if tur == 'atolye': return hexc('#76726a') * (.86 + .18 * hs(i // 9, 0, k // 9, s)) * (.72 if u > .95 else 1) * (.8 if i % 40 == 0 or k % 40 == 0 else 1)
        if i % 8 == 0 or k % 8 == 0: return '#4a4e4a'
        if t > .955: return hexc('#5a5348') * (.8 + .3 * u)      # kırık karo
        c = {'mutfak': ('#949a90', '#77827e'), 'hucre': ('#8d948c', '#68736e')}[tur][(a + b) % 2]; return hexc(c) * (.88 + .14 * t) * (.86 if u > .9 else 1)
    return f


def duvar(v, x0, z0, x1, z1, h, tur, s=0):
    v.box(x0, 0, z0, x1, h, z1, boya(tur, s)); v.box(x0, h, z0, x1, h + .1, z1, lambda i, j, k: hexc('#5d5f5a' if tur != 'tas' else '#55524b') * (.88 + .16 * hs(i // 5, 0, k // 5, s)))


def oda(W, D, tur, ic, s=0, dis=2.9, kapi=(None, None), zt=None, leke=()):
    """W x D oda: arka ve yan duvar yüksek, ön duvar alçak (kamera), kapı boşluğunda demir kapı"""
    v = Voxel(.1); z = zem(zt or tur, s)
    def zf(i, j, k):
        c = z(i, j, k)
        for lx, lz, r, cc in leke:
            if math.hypot(i * .1 - lx, k * .1 - lz) < r * (.65 + .5 * hs(i // 3, 2, k // 3, s)): return hexc(cc) * (.8 + .3 * hs(i, 3, k, s))
        return c
    v.box(0, -.1, 0, W, 0, D, zf); duvar(v, -.3, -.3, W + .3, 0, dis, tur, s); duvar(v, -.3, 0, 0, D + .3, dis, tur, s + 1); duvar(v, W, 0, W + .3, D + .3, dis, tur, s + 2); a, b = kapi
    duvar(v, 0, D, a, D + .3, .5, tur, s); duvar(v, b, D, W, D + .3, .5, tur, s); v.box(a, 0, D, b, 1.8, D + .2, SAC('#4a565c', s)); [v.box(a + .1, y, D - .05, b - .1, y + .1, D, '#2f363a') for y in (.3, .9, 1.5)]; v.box(b - .35, .85, D - .1, b - .2, 1.05, D, '#c9a24a')
    [duvar(v, *q, tur, s + 3 + n) for n, q in enumerate(ic)]
    # arka duvarda parmaklıklı pencereler, tavana yakın borular
    if tur != 'tas':
        for x in [W * q / 5 for q in (1, 2, 3, 4)]: v.box(x - .6, 1.5, -.02, x + .6, 2.3, .06, '#3a4146'); v.box(x - .5, 1.6, 0, x + .5, 2.2, .08, '#7f9aa2'); [v.box(x - .5 + q * .2, 1.6, .06, x - .4 + q * .2, 2.2, .12, '#2c3236') for q in range(5)]
    v.box(0, 2.5, .02, W, 2.62, .14, SAC('#7d6a4e', s, .8)); [v.box(x * 1.0, 2.44, .0, x + .1, 2.68, .18, '#3a3630') for x in range(1, int(W), 3)]
    return v


def parmak(v, x0, z0, x1, z1, h=2.0):
    """parmaklık: x ya da z boyunca"""
    yat = x1 - x0 > z1 - z0; m = (z0 + z1) / 2 if yat else (x0 + x1) / 2; a, b = (x0, x1) if yat else (z0, z1); P = lambda t0, t1, y0, y1, w, c: v.box(t0, y0, m - w, t1, y1, m + w, c) if yat else v.box(m - w, y0, t0, m + w, y1, t1, c)
    for y in (.05, 1.0, h - .1): P(a, b, y, y + .1, .06, '#454d52')
    for q in range(int((b - a) / .2) + 1): P(a + q * .2, a + q * .2 + .07, 0, h, .035, '#7a858b' if q % 5 else '#5d676c')
    [P(t, t + .12, 0, h + .05, .09, '#3a4146') for t in (a, b - .12)]


# ------------------------------------------------------------ eşyalar
def ranza(s=0, L=2.0, W=1.0):
    v = Voxel(.05); d = SAC('#5f6f6a', s, .88); a, b = W / 2, L / 2
    for x in (-a, a - .06):
        for z in (-b, b - .06): v.box(x, 0, z, x + .06, 1.55, z + .06, d)
    for y in (.32, 1.15): v.box(-a, y, -b, a, y + .06, b, d); c = ('#8a8f78', '#9a8a68', '#6f7f86')[(s + int(y)) % 3]; v.box(-a + .05, y + .06, -b + .05, a - .05, y + .2, b - .05, lambda i, j, k: hexc(c) * (.72 if k % 6 == 0 else .9 + .14 * hs(i // 3, 0, k // 3, s))); v.box(-a + .1, y + .2, -b + .08, a - .1, y + .3, -b + .4, '#c9c4ae')
    v.box(-a + .05, .5, -.1, a - .05, .56, b - .1, lambda i, j, k: hexc('#6a4a42') * (.8 + .3 * hs(i // 2, 0, k // 2, s))); [v.box(a, .4 + q * .22, b - .5, a + .04, .44 + q * .22, b - .2, '#454d52') for q in range(4)]; return v


def klozet():
    v = Voxel(.05); v.box(-.2, 0, -.25, .2, .38, .2, SAC('#b9c0ba', 1)); v.box(-.15, .36, -.2, .15, .4, .15, '#5a6a6a'); v.box(-.2, 0, -.35, .2, .9, -.25, SAC('#a9b0aa', 2)); v.box(-.25, .75, -.35, .25, .85, .0, '#c9cfc8'); v.box(-.15, .8, -.3, .15, .86, -.05, '#7d8a8a'); v.box(-.03, .85, -.3, .03, 1.0, -.2, '#8f989c'); return v


def hasta(s=0):
    v = Voxel(.05); W, L = .75, 1.12; m = '#b9c2c2'; [v.box(x, 0, z, x + .06, .4, z + .06, m) for x in (-W, W - .06) for z in (-L, L - .06)]; v.box(-W, .38, -L, W, .45, L, m)
    v.box(-W + .05, .45, -L + .05, W - .05, .6, L - .05, lambda i, j, k: hexc('#d3d3c4') * (.9 + .12 * hs(i // 4, 0, k // 4, s))); v.box(-W + .15, .6, -L + .1, W - .15, .72, -L + .5, '#e8e6da'); v.box(-W + .03, .56, -.3, W - .03, .66, L - .03, lambda i, j, k: hexc(('#6f8f86', '#7f8a9a', '#9a7a6a', '#7a8f6a')[s % 4]) * (.74 if k % 8 == 0 else .92 + .12 * hs(i // 4, 1, k // 4, s)))
    for z in (-L, L - .06): v.box(-W, .85 if z < 0 else .6, z, W, .91 if z < 0 else .66, z + .06, m); [v.box(-W + .1 + q * .3, .4, z, -W + .14 + q * .3, .88 if z < 0 else .62, z + .05, m) for q in range(5)]; [v.box(x, .4, z, x + .06, .91 if z < 0 else .66, z + .06, m) for x in (-W, W - .06)]
    if s % 2 == 0: v.box(W + .05, 0, -L, W + .1, 1.6, -L + .05, '#9aa4a6'); v.box(W - .05, 1.55, -L, W + .2, 1.6, -L + .05, '#9aa4a6'); v.box(W + .1, 1.2, -L, W + .22, 1.5, -L + .06, '#c9dfe4')
    if s % 3 == 1: [v.box(-.4 + hs(q, 1) * .7, .6, -.6 + hs(q, 2) * .5, -.3 + hs(q, 1) * .7, .62, -.5 + hs(q, 2) * .5, '#7a2a24') for q in range(9)]
    return v


def tezgah(W=7.25, D=.75):
    """mutfak tezgâhı: ocak, evye, dolap kapakları, üstte tencereler"""
    v = Voxel(.05); a, b = W / 2, D / 2; v.box(-a, 0, -b, a, .84, b, SAC('#8d979a', 3)); v.box(-a, .84, -b, a, .9, b + .03, '#b9c0c0'); [v.box(-a + .1 + q * .72, .1, b, -a + .74 + q * .72, .74, b + .03, SAC('#768288', 5 + q)) for q in range(int(W / .73))]; [v.box(-a + .62 + q * .72, .45, b + .03, -a + .68 + q * .72, .6, b + .06, '#3a4146') for q in range(int(W / .73))]
    v.box(-2.9, .9, -.28, -1.4, .94, .28, '#2c2e30'); [SIL(v, x, z, .13, .94, .98, '#6a3a2a' if x < -2.4 else '#454a4c') for x in (-2.6, -1.7) for z in (-.13, .15)]
    [v.box(-2.8 + q * .3, .7, b + .03, -2.7 + q * .3, .8, b + .08, '#22262a') for q in range(5)]; v.box(.4, .88, -.25, 1.6, .92, .25, '#4a5458'); v.box(.45, .8, -.2, 1.55, .9, .2, '#5f6c70'); v.box(.95, .9, -.33, 1.03, 1.25, -.25, '#c4cbcb'); v.box(.95, 1.2, -.33, 1.03, 1.26, -.05, '#c4cbcb')
    for x, r, h, c in ((-2.6, .2, .3, '#8f979a'), (-1.7, .16, .2, '#7a4a34'), (2.4, .22, .34, '#a0a7a8'), (3.0, .15, .22, '#8a6a3a')): n = 12; [v.box(x + math.cos(q / n * 6.283) * r - .03, .95, math.sin(q / n * 6.283) * r - .03, x + math.cos(q / n * 6.283) * r + .03, .95 + h, math.sin(q / n * 6.283) * r + .03, c) for q in range(n)]; v.box(x - r * .7, .95, -r * .7, x + r * .7, .95 + h * .6, r * .7, '#4a3524')
    v.box(-.6, .9, -.2, -.1, .93, .2, '#b98a54'); v.box(-.5, .93, -.02, -.15, .96, .05, '#d0d4d4'); return v


def buzdolabi():
    v = Voxel(.05); v.box(-.38, 0, -.38, .38, 1.8, .35, SAC('#c3c8bf', 7, .9)); v.box(-.36, .7, .35, .36, 1.76, .39, SAC('#d0d4ca', 8, .93)); v.box(-.36, .08, .35, .36, .66, .39, SAC('#d0d4ca', 9, .93)); v.box(.24, 1.0, .39, .29, 1.4, .43, '#5a6266'); v.box(.24, .4, .39, .29, .6, .43, '#5a6266'); v.box(-.2, 1.3, .39, .05, 1.55, .4, '#d8c27a'); return v


def ada():
    v = Voxel(.05); a, b = 2.0, .62; v.box(-a, .72, -b, a, .8, b, '#aab2b2'); [v.box(x, 0, z, x + .08, .72, z + .08, '#6d777a') for x in (-a, a - .08, -.04) for z in (-b, b - .08)]; v.box(-a + .05, .22, -b + .05, a - .05, .27, b - .05, SAC('#7d888b', 4))
    v.box(-1.6, .8, -.3, -.7, .84, .3, '#b98a54'); v.box(-1.4, .84, -.1, -1.0, .96, .12, '#8a3a30'); v.box(-.95, .84, -.05, -.75, .87, .0, '#3a2a1c'); v.box(-1.35, .84, .16, -.95, .86, .2, '#d5dada')
    [v.box(.2 + q * .28, .8, -.3 + (q % 2) * .3, .4 + q * .28, .8 + (.12, .2, .16)[q % 3], -.1 + (q % 2) * .3, ('#c9b07a', '#8f979a', '#7a4a34', '#b8bdb8')[q % 4]) for q in range(6)]; [v.box(-1.5 + q * .5, .27, -.3, -1.2 + q * .5, .55, .1, ('#8a6a42', '#a08a5a', '#6a7a80')[q % 3]) for q in range(6)]; return v


def masa(W=2.25, D=1.0, tur=0):
    """çalışma masası: çekmece, lamba, kâğıt, telsiz/telefon"""
    v = Voxel(.05); a, b = W / 2, D / 2; c = ('#7a5636', '#4f3020', '#8a6a48')[tur]; v.box(-a, .72, -b, a, .8, b, ONB(c, 2)); v.box(-a + .05, 0, -b + .05, -a + .6, .72, b - .05, TAHTA(c, 3, 5)); v.box(a - .6, 0, -b + .05, a - .05, .72, b - .05, TAHTA(c, 4, 5)); v.box(-a + .05, .1, b - .1, a - .05, .72, b - .05, TAHTA(c, 5, 5))
    for s in (-1, 1): [v.box(s * (a - .32) - .06, y, b - .05, s * (a - .32) + .06, y + .04, b, '#c9a24a') for y in (.2, .42, .6)]
    [v.box(-.5 + q * .22, .8, -.2 + (q % 2) * .15, -.32 + q * .22, .81 + (q % 3) * .01, .05 + (q % 2) * .15, '#e6dfc8') for q in range(5)]; v.box(-a + .15, .8, -b + .1, -a + .35, .84, -b + .3, '#2f4a3a'); v.box(-a + .23, .84, -b + .18, -a + .27, 1.15, -b + .22, '#c9a24a'); v.box(-a + .1, 1.12, -b + .1, -a + .5, 1.22, -b + .3, '#3f6a4a')
    v.box(a - .55, .8, -.3, a - .15, .92, -.05, '#22262a'); v.box(a - .5, .92, -.25, a - .2, .96, -.18, '#22262a'); v.box(.1, .8, .15, .2, .92, .25, '#a83a30'); return v


def mudurmasa():
    v = masa(7.0, 1.2, 1); v.box(-3.4, .8, -.5, -2.6, 1.3, -.42, '#1f2326'); v.box(-3.35, .85, -.42, -2.65, 1.25, -.4, '#4a6a6a'); v.box(1.2, .8, -.2, 1.9, .84, .3, '#8a3a30'); v.box(1.25, .84, -.15, 1.85, .87, .25, '#e6dfc8'); v.box(-1.7, .8, -.3, -1.5, 1.1, -.1, '#5a7a5a'); [v.box(2.3 + q * .12, .8, -.35, 2.4 + q * .12, 1.05 + (q % 3) * .05, -.1, ('#8a3a30', '#3a5a7a', '#6a6a3a', '#7a5a3a')[q % 4]) for q in range(7)]
    v.box(-.45, 0, -.62, .45, 1.35, -.56, TAHTA('#3a2418', 6)); v.box(-.4, .5, -.62, .4, 1.3, -.58, '#6a2a24'); return v


def dolap(n=3, W=1.5, H=1.9, D=.75, c='#5f6f78'):
    """metal soyunma dolabı, n kapak"""
    v = Voxel(.05); a, b = W / 2, D / 2; v.box(-a, 0, -b, a, H, b - .04, SAC(c, 3)); w = W / n
    for q in range(n):
        x = -a + q * w; o = q == 1; v.box(x + .02, .08, b - .04, x + w - .02, H - .05, b, SAC(c, 5 + q, .9)); [v.box(x + .1, y, b, x + w - .1, y + .03, b + .01, '#2c3438') for y in (H - .25, H - .32, H - .39)]; v.box(x + w - .12, .95, b, x + w - .06, 1.1, b + .04, '#c9a24a' if q % 2 else '#2c3438')
        if o: v.box(x + .08, .3, b, x + .2, .5, b + .01, '#d8cfa8')
    v.box(-a + .1, H, -.2, -a + .6, H + .25, .15, '#8a6a42'); v.box(a - .4, H, -.15, a - .1, H + .12, .1, '#6a7a5a'); return v


def ilac(W=1.5, D=1.0, H=1.8):
    v = Voxel(.05); a, b = W / 2, D / 2; v.box(-a, 0, -b, a, H, b - .05, SAC('#c9d0cc', 2, .94)); v.box(-a + .06, .1, b - .3, a - .06, H - .1, b - .04, '#2f3a3c'); [v.box(-a + .06, y, b - .3, a - .06, y + .04, b - .04, '#b9c2c0') for y in (.5, .95, 1.35)]
    for y in (.14, .54, .99, 1.39): [v.box(-a + .1 + q * .13, y, b - .25, -a + .19 + q * .13, y + .12 + .14 * hs(q, int(y * 10)), b - .1, ('#c9503f', '#e2dcc6', '#5f8fa6', '#79a85a', '#c9a24a')[int(hs(q, 3, int(y * 9)) * 5)]) for q in range(int((W - .2) / .13)) if hs(q, 7, int(y * 7)) > .25]
    v.box(-a, 0, b - .05, -a + .06, H, b, '#c9d0cc'); v.box(a - .06, 0, b - .05, a, H, b, '#c9d0cc'); v.box(-.03, 0, b - .05, .03, H, b, '#c9d0cc'); v.box(-.2, H - .02, b - .05, .2, H + .28, b, '#e8e6da'); v.box(-.13, H + .09, b, .13, H + .17, b + .02, '#b8302a'); v.box(-.04, H, b, .04, H + .26, b + .02, '#b8302a'); return v


def raf():
    v = Voxel(.05); a, b = .75, .36; [v.box(x, 0, z, x + .06, 1.9, z + .06, '#5a6468') for x in (-a, a - .06) for z in (-b, b - .06)]; [v.box(-a, y, -b, a, y + .05, b, SAC('#7d888b', 2)) for y in (.15, .65, 1.15, 1.65)]
    for y in (.2, .7, 1.2, 1.7): [v.box(-a + .08 + q * .24, y, -.25 + .1 * hs(q, 2), -a + .26 + q * .24, y + .14 + .2 * hs(q, int(y * 10)), .15, ('#a08a5a', '#8a4a34', '#7f8a8c', '#c9b07a', '#5f7a5a')[int(hs(q, 5, int(y * 7)) * 5)]) for q in range(6)]
    return v


def bidon():
    v = Voxel(.05)
    for x, z, c in ((-.18, -.2, '#b8432c'), (.16, .1, '#b8432c'), (-.12, .28, '#4a6a4a')): v.box(x - .15, 0, z - .1, x + .15, .5, z + .1, SAC(c, 3)); v.box(x - .1, .5, z - .04, x + .1, .6, z + .04, c); v.box(x - .06, .48, z - .06, x + .06, .52, z + .06, '#2c2c2c'); v.box(x - .15, .22, z + .1, x + .15, .27, z + .11, '#7a2a1c')
    return v


def kitaplik():
    v = Voxel(.05); a, b = 1.5, .36; v.box(-a, 0, -b, a, 1.9, b, ONB('#4f3020', 2)); C = ('#8a3a30', '#3a5a7a', '#6a6a3a', '#7a5a3a', '#4a6a5a', '#9a8a5a')
    for y in (.1, .55, 1.0, 1.45):
        v.erase(-a + .08, y, 0, a - .08, y + .38, b + .02); v.box(-a + .08, y, -.05, a - .08, y + .38, 0, '#2a1a10'); x = -a + .1; q = 0
        while x < a - .2: w = .05 + .05 * int(hs(q, int(y * 9)) * 2.9); h = .22 + .14 * hs(q, 3, int(y * 9)); hs(q, 8, int(y * 5)) > .16 and v.box(x, y, .02, x + w, y + h, .26, C[int(hs(q, 5, int(y * 7)) * 6)]); x += w; q += 1
    v.box(-a - .03, 1.9, -b, a + .03, 1.96, b + .03, '#3a2418'); return v


def kasa():
    v = Voxel(.05); v.box(-1.0, 0, -.62, 1.0, 1.4, .58, SAC('#4a5a58', 3, .96)); v.box(-.9, .1, .58, .9, 1.3, .64, SAC('#566864', 4, .97)); [v.box(x, y, .64, x + .12, y + .2, .68, '#2c3436') for x in (-.95,) for y in (.25, .95)]
    for q in range(20): t = q / 20 * 6.283; v.box(.25 + math.cos(t) * .24 - .03, .7 + math.sin(t) * .24 - .03, .66, .25 + math.cos(t) * .24 + .03, .7 + math.sin(t) * .24 + .03, .72, '#c9ccc4')
    for t in (0, 1.05, 2.1): v.line((.25 - math.cos(t) * .24, .7 - math.sin(t) * .24, .7), (.25 + math.cos(t) * .24, .7 + math.sin(t) * .24, .7), '#aab0aa', 1)
    v.box(-.4, .62, .64, -.2, .82, .7, '#22282a'); v.box(-.34, .68, .7, -.26, .76, .72, '#d8c27a'); return v


def bank(W=5.0):
    v = Voxel(.05); a = W / 2; [v.box(-a, .42, z, a, .5, z + .26, ONB('#7a5636', int(z * 10))) for z in (-.45, -.13, .19)]; [v.box(x, 0, -.4, x + .08, .42, .4, '#3a4146') for x in [-a + .2 + q * (W - .48) / 3 for q in range(4)]]; return v


def zimmet():
    v = Voxel(.05); v.box(-1.25, 0, -.36, 1.25, .8, .36, TAHTA('#5a4630', 3)); [v.box(x, 0, -.38, x + .1, .82, .38, '#5f676a') for x in (-1.2, -.05, 1.1)]; v.box(-1.27, .74, -.38, 1.27, .82, .38, '#6a5238'); v.box(-.15, .45, .36, .15, .7, .42, '#c9a24a'); v.box(-.04, .52, .42, .04, .62, .43, '#2a1a10'); yazi(v, 'ZİMMET', -.62, .2, .37, '#d8cfa8', .05) if False else None; return v


def sandiklar(s=0):
    v = Voxel(.05); T = TAHTA('#7a5a38', s, 5); v.box(-.6, 0, -.6, .1, .55, .1, T); v.box(.12, 0, -.5, .62, .4, .1, TAHTA('#6a4a30', s + 1, 5)); v.box(-.5, 0, .15, .1, .4, .6, TAHTA('#8a6a44', s + 2, 5)); v.box(-.45, .55, -.5, -.02, .9, -.05, T); v.box(.15, 0, .15, .6, .3, .6, lambda i, j, k: hexc('#8a8058') * (.85 + .2 * hs(i // 2, j // 2, k // 2, s))); return v


def canta():
    v = sandik_ = Voxel(.05); v.box(-.5, 0, -.36, .5, .4, .36, TAHTA('#6a4a30', 1, 5)); v.box(-.3, .4, -.2, .32, .75, .18, lambda i, j, k: hexc('#5a6a42') * (.84 + .2 * hs(i // 3, j // 2, k // 3, 4))); v.box(-.3, .62, .18, .32, .76, .22, '#46532f'); [v.box(x, .4, .18, x + .06, .64, .24, '#3a2a1c') for x in (-.2, .14)]; v.box(-.08, .74, -.05, .1, .82, .02, '#3a2a1c'); return v


def sutun():
    v = Voxel(.05); f = boya('tas', 7); v.box(-.36, 0, -.36, .36, .15, .36, '#5a574f'); v.box(-.3, .15, -.3, .3, 1.75, .3, lambda i, j, k: f(i // 2, j // 2, k // 2)); v.box(-.36, 1.75, -.36, .36, 1.9, .36, '#68655c'); v.box(-.05, 1.2, .3, .05, 1.4, .4, '#3a3630'); return v


def kazan():
    v = Voxel(.05); SIL(v, 0, 0, .36, .1, 1.6, SAC('#7a5a4a', 2, .75)); v.box(-.2, .3, .3, .2, .7, .42, '#2c2c2a'); v.box(-.14, .36, .42, .14, .62, .44, '#d9722a'); SIL(v, 0, 0, .1, 1.6, 2.3, '#4a4640'); v.box(.05, 1.0, .33, .25, 1.2, .4, '#d8d2bc'); [v.box(-.4, y, -.05, .4, y + .05, .05, '#3a3630') for y in (.4, 1.4)]; return v


def tunel():
    v = Voxel(.1); f = boya('tas', 9); v.box(-1.2, 0, -.5, 1.2, 2.5, .3, f); v.box(-.9, 0, .3, .9, 2.1, .42, SAC('#4a4238', 3, .7)); [v.box(-.9, y, .42, .9, y + .12, .5, '#2f2a24') for y in (.3, 1.0, 1.7)]; [v.box(x, 0, .42, x + .1, 2.1, .48, '#2f2a24') for x in (-.9, .8)]
    [v.box(-.7 + q * .1, .7 + .35 * math.sin(q * .45), .5, -.6 + q * .1, .85 + .35 * math.sin(q * .45), .58, '#8f989c' if q % 2 else '#6d7478') for q in range(15)]; v.box(-.12, .9, .52, .12, 1.15, .62, '#c9a24a'); [v.box(-.9, 0, z, .9, .02, z + .1, '#3a5a62') for z in (.5, .7)]; return v


def yemek(W=3.0, D=1.25):
    """yemekhane/ofis masası"""
    v = Voxel(.05); a, b = W / 2, D / 2; v.box(-a, .76, -b, a, .84, b, SAC('#8f9a98', 2, .95)); [v.box(x, 0, z, x + .08, .76, z + .08, '#4a5458') for x in (-a + .1, a - .18) for z in (-b + .1, b - .18)]; [v.box(-a + .4 + q * .7, .84, -.2 + (q % 2) * .3, -a + .75 + q * .7, .88, .1 + (q % 2) * .3, ('#c8cfcc', '#b9a27a')[q % 2]) for q in range(int(W / .75))]; [v.box(-a + .5 + q * .9, .88, -.1, -a + .6 + q * .9, .98, 0, '#a9b2b0') for q in range(int(W / 1.0))]; return v


def camasir(W=2.0, D=2.0):
    """dört çamaşır makinesi"""
    v = Voxel(.05)
    for x in (-.5, .5):
        for z, y in ((-.5, -1), (.5, 1)):
            v.box(x - .46, 0, z - .46, x + .46, .9, z + .46, SAC('#c3c9c4', int(x * 7 + z * 3) + 9, .9)); f = z + y * .46; e = sorted((f, f + y * .04)); [v.box(x + math.cos(q / 16 * 6.283) * .24 - .04, .45 + math.sin(q / 16 * 6.283) * .24 - .04, e[0], x + math.cos(q / 16 * 6.283) * .24 + .04, .45 + math.sin(q / 16 * 6.283) * .24 + .04, e[1], '#5a6468') for q in range(16)]; v.box(x - .2, .25, *(e[0], x + .2, .65, e[1]), '#2f3f46'); v.box(x - .4, .76, e[0], x + .4, .86, e[1], '#7d8a8c')
    v.box(-.3, .9, -.3, .2, 1.15, .2, '#b9a27a'); v.box(.3, .9, .2, .8, 1.05, .6, '#7a8f8a'); return v


def tezgah2(W=4.0, D=1.0):
    """atölye tezgâhı: mengene, testere, tahta parçaları"""
    v = Voxel(.05); a, b = W / 2, D / 2; v.box(-a, .75, -b, a, .87, b, ONB('#8a6a44', 3)); [v.box(x, 0, z, x + .12, .75, z + .12, '#5a4028') for x in (-a, a - .12, -.06) for z in (-b, b - .12)]; v.box(-a + .1, .2, -b + .1, a - .1, .26, b - .1, ONB('#6a4a30', 4)); v.box(-a + .1, .87, .1, -a + .5, 1.12, .4, '#3f6a7a'); v.box(-a + .05, .95, .2, -a + .55, 1.02, .28, '#8f989c')
    v.box(-.5, .87, -.3, .4, .93, -.1, '#c49a62'); v.box(-.3, .93, -.25, .5, .95, -.18, '#c4cbcb'); v.box(.5, .9, -.3, .7, .98, -.12, '#7a3a24'); [v.box(.9 + q * .14, .87, -.3, 1.0 + q * .14, .9 + .05 * (q % 3), .3, ('#c49a62', '#a87e4a')[q % 2]) for q in range(6)]; [v.box(-1.6 + q * .5, .26, -.3, -1.2 + q * .5, .55, .1, ('#6a7a80', '#8a4a34', '#7a6a3a')[q % 3]) for q in range(6)]; return v


def merdiven():
    """üst galeriye çıkan, yarısı kopmuş demir merdiven"""
    v = Voxel(.1)
    for q in range(11): v.box(-1.0, .15 + q * .24, -1.5 + q * .27, 1.0, .23 + q * .24, -1.2 + q * .27, SAC('#6d7880', q)) if q not in (7,) else None
    for x in (-1.0, .92): v.line((x, .1, -1.5), (x, 2.8, 1.5), '#4a5458', 1); [v.box(x, .2 + q * .5, -1.45 + q * .55, x + .08, 1.2 + q * .5, -1.37 + q * .55, '#4a5458') for q in range(6)]; v.line((x, 1.2, -1.45), (x, 3.7, 1.4), '#7a858b', 1)
    v.box(-1.05, 0, 1.3, -.95, 2.8, 1.4, '#4a5458'); v.box(.95, 0, 1.3, 1.05, 2.8, 1.4, '#4a5458'); return v


def gizli():
    v = Voxel(.05); v.box(-1.0, 0, -.38, 1.0, 2.5, .36, ONB('#5a4028', 2)); [(v.box(x, .12, .36, x + .92, 2.38, .42, TAHTA('#6e5638', 3 + int(x), 22)), v.box(x + .1, .3, .42, x + .82, 1.1, .44, '#5a4630'), v.box(x + .1, 1.3, .42, x + .82, 2.2, .44, '#5a4630')) for x in (-.95, .03)]; [v.box(x, 1.15, .42, x + .05, 1.4, .48, '#c8b060') for x in (-.12, .08)]; v.box(-1.05, 2.5, -.4, 1.05, 2.6, .42, '#3e2e1c'); return v


def depo(H=7.8):
    """su deposu kulesi (avlunun köşesinde)"""
    v = Voxel(.1); [v.box(x, 0, z, x + .16, 4.6, z + .16, SAC('#5a4a40', 2, .8)) for x in (-.8, .64) for z in (-1.7, 1.54)]; [v.line((x, .3, -1.6), (x, 4.4, 1.6), '#5a4a40', 1) for x in (-.75, .7)]; [v.line((x, .3, 1.6), (x, 4.4, -1.6), '#5a4a40', 1) for x in (-.75, .7)]; v.box(-1.1, 4.6, -2.0, 1.1, 4.8, 2.0, '#4a4640'); v.box(-1.0, 4.8, -1.9, 1.0, 7.2, 1.9, lambda i, j, k: hexc('#7a4a30' if hs(i // 3, j // 4, k // 3, 5) > .74 else '#74828a') * (.7 if j % 8 == 0 else .92 + .12 * hs(i // 5, j // 5, k // 5, 1))); v.box(-.7, 7.2, -1.5, .7, 7.5, 1.5, '#5a666c'); [v.box(1.0, .3 + q * .3, -.2, 1.1, .36 + q * .3, .2, '#8f989c') for q in range(22)]; return v


def pano():
    """duvardaki alarm panosu: kırmızı lamba (parlayan ikizi ayrı), kol, kablo"""
    v, L = Voxel(.05), Voxel(.05); v.box(-.32, .85, 0, .32, 1.6, .12, SAC('#8a3a30', 3, .95)); v.box(-.26, .91, .12, .26, 1.54, .15, '#a8483a'); v.box(-.2, 1.0, .15, .0, 1.2, .17, '#2c3236'); v.box(.08, .98, .15, .16, 1.32, .22, '#d8c27a'); [v.box(-.2 + q * .1, 1.28, .15, -.14 + q * .1, 1.34, .17, '#e8e0c8') for q in range(3)]; v.box(-.03, 1.6, .03, .03, 2.1, .09, '#2c3236'); L.box(-.1, 1.62, .0, .1, 1.8, .16, '#ff4a34'); return v, L


def cop(s=0):
    """yerdeki dağınıklık: kâğıt, tabldot, kutu, battaniye"""
    v = Voxel(.05); [v.box(a, 0, b, a + .22, .03, b + .16, ('#d8d2bc', '#b9b096', '#c9c4ae')[q % 3]) for q in range(5) for a, b in ((-.8 + 1.5 * hs(q, 1, s), -.6 + 1.1 * hs(q, 2, s)),)]
    if s == 0: v.box(-.5, .02, -.3, .1, .1, .3, lambda i, j, k: hexc('#7a5a4a') * (.75 if k % 4 == 0 else 1)); v.box(.3, .02, .1, .65, .06, .35, '#8f979a'); v.box(.35, .06, .14, .48, .1, .24, '#b9a27a')
    if s == 1: v.box(-.2, .02, -.2, .2, .32, .15, TAHTA('#8a6a42', 4, 6)); v.box(.35, .02, -.3, .45, .2, -.2, '#8a3a30'); v.box(-.6, .02, .2, -.42, .12, .3, '#7f8a8c')
    if s == 2: [v.box(-.6 + .9 * hs(q, 5), 0, -.5 + .8 * hs(q, 6), -.48 + .9 * hs(q, 5), .08 + .08 * hs(q, 7), -.4 + .8 * hs(q, 6), ('#96604a', '#8b8c88')[q % 2]) for q in range(11)]
    return v


# ------------------------------------------------------------ yerleşim
R = json.load(open(BD + '/hapis_ic_eski.json')) if os.path.exists(BD + '/hapis_ic_eski.json') else json.load(open('/tmp/icr.json'))
if __name__ == '__main__':
    M = {}; Y = {b: [] for b in ('hapis_k', 'hapis_b', 'hapis_m', 'hapis_z', 'hapishane')}; H = math.pi / 2
    def k(b, ad, r, yon=0.0, ek=0.0): Y[b].append([ad, round((r[0] + r[2]) / 2, 2), round((r[1] + r[3]) / 2 + ek, 2), round(yon, 4)])
    M['icK'] = oda(22, 16, 'mutfak', [(10.75, 0, 11.25, 8.25, 1.5), (10.75, 11, 11.25, 13, 1.5)], 1, 2.9, (10, 12), leke=((13, 6, .9, '#6a2a22'), (17, 12.5, 1.2, '#5a2820'), (6, 9.5, .8, '#4a4a30'))); Y['hapis_k'].append(['icK', 0, 0, 0])
    k('hapis_k', 'icTezgah', (.25, .25, 7.5, 1.0)); k('hapis_k', 'icBuz', (8.25, .25, 9, 1)); [k('hapis_k', 'icHasta%d' % q, (11.75 + q * 2.5, .25, 13.25 + q * 2.5, 2.5)) for q in range(4)]; k('hapis_k', 'icIlac', (20.6, 3.9, 21.6, 5.4), -H); k('hapis_k', 'icAda', (2.25, 4.25, 6.25, 5.5)); k('hapis_k', 'icMasa0', (14, 5.5, 16.25, 6.5)); k('hapis_k', 'icBidon', (20.75, 8.5, 21.5, 9.5)); k('hapis_k', 'icRaf', (.25, 8.75, 1, 10.25), H); k('hapis_k', 'icIlac', (15.85, 9, 17.35, 10))
    hw = [(.0, z, 8.0, z + .3, 1.5) for z in (4.75, 9.25, 13.75)] + [(16, z, 24, z + .3, 1.5) for z in (4.75, 9.25, 13.75)]; M['icB'] = oda(24, 18, 'hucre', hw, 11, 2.9, (11, 13), leke=((12, 9, 1.1, '#5a2820'), (4, 7.6, .7, '#4f2a22'), (20, 11.6, .8, '#5a2820')))
    for x in (8.25, 15.75): [parmak(M['icB'], x - .05, a, x + .05, b_) for a, b_ in ((0, 1.5), (3, 6), (7.5, 10.5), (12, 13.75))]
    for q in range(14): x, z = (.02, 1.2 + hs(q, 1) * 11) if q % 2 else (23.9, 1.2 + hs(q, 2) * 11); [M['icB'].box(x, 1.3 + (q % 3) * .1, z + t * .1, x + .06, 1.6 + (q % 3) * .1, z + t * .1 + .05, '#33403a') for t in range(5)]      # sayılan günler
    Y['hapis_b'].append(['icB', 0, 0, 0]); v = Voxel(.1); parmak(v, 8.5, 3.8, 15.5, 3.95); v.box(11.6, .8, 3.95, 12.4, 1.3, 4.05, '#4a5458'); v.box(11.9, .95, 4.05, 12.1, 1.15, 4.1, '#c9a24a'); M['icKafes'] = v; Y['hapis_b'].append(['icKafes', 0, 0, 0])
    k('hapis_b', 'icZimmet', (10.75, .5, 13.25, 1.25)); k('hapis_b', 'icMasa2', (10.5, 13, 13.5, 14)); k('hapis_b', 'icDolap', (8.75, 15, 9.5, 16.5), H); k('hapis_b', 'icDolap', (14.5, 15, 15.25, 16.5), -H)
    for q, z in enumerate((.75, 5.25, 9.75)): k('hapis_b', 'icRanza%d' % (q % 3), (.5, z, 1.5, z + 2)); k('hapis_b', 'icRanza%d' % ((q + 1) % 3), (22.5, z, 23.5, z + 2)); k('hapis_b', 'icKlozet', (3.0, z - .45 if q else .1, 3.6, z + .3 if q else .8)); k('hapis_b', 'icKlozet', (20.4, z - .45 if q else .1, 21.0, z + .3 if q else .8))
    M['icM'] = oda(24, 18, 'mudur', [(0, 6.75, 10.5, 7.25, 1.5), (13.5, 6.75, 24, 7.25, 1.5)], 21, 2.9, (11, 13), leke=((13.5, 5, .7, '#3a1a14'),)); M['icM'].box(8, 0, 3.4, 16, .02, 6.2, lambda i, j, kk: '#c9a24a' if i in (81, 158) or kk in (35, 60) else hexc('#7a2a26') * (.84 + .2 * hs(i // 3, 0, kk // 3, 2))); Y['hapis_m'].append(['icM', 0, 0, 0])
    k('hapis_m', 'icKitap', (.5, .5, 3.5, 1.25)); k('hapis_m', 'icKasa', (21.25, .5, 23.25, 1.75)); k('hapis_m', 'icMudur', (8.5, 1.5, 15.5, 2.75)); k('hapis_m', 'icBank', (3, 10.5, 8, 11.5)); k('hapis_m', 'icBank', (16, 10.5, 21, 11.5)); k('hapis_m', 'icMasa1', (9.5, 13, 14.5, 14)); k('hapis_m', 'icDolap', (.5, 13.75, 1.25, 15.5), H); k('hapis_m', 'icDolap', (22.75, 13.75, 23.5, 15.5), -H)
    M['icZ'] = oda(26, 20, 'tas', [(0, 4.75, 17, 5.25, 1.6), (8, 9.75, 26, 10.25, 1.6), (0, 14.75, 17, 15.25, 1.6)], 31, 2.9, (12, 14), leke=((22, 3, 1.6, '#2f4a50'), (4, 12, 1.4, '#2f4a50'), (19, 17, 1.0, '#3a3a2a'))); Y['hapis_z'].append(['icZ', 0, 0, 0])
    k('hapis_z', 'icCanta', (.5, .5, 1.5, 1.25)); k('hapis_z', 'icTunel', (23.5, .5, 25.5, 1.1)); [k('hapis_z', 'icSutun', q) for q in ((18, 7, 18.75, 7.75), (5, 7.5, 5.75, 8.25), (13, 12, 13.75, 12.75), (8, 12.5, 8.75, 13.25), (6, 17, 6.75, 17.75))]; k('hapis_z', 'icSandik0', (23.5, 12.5, 24.5, 13.5)); k('hapis_z', 'icSandik1', (20, 16.4, 21.25, 17.4)); k('hapis_z', 'icKazan', (20.5, 17.5, 21.25, 18.25)); k('hapis_z', 'icSandik1', (2, 17.25, 3.25, 18.5))
    # --- burundaki hapishane: A Blok, idare, nöbetçi odası, atölye
    b = 'hapishane'; v = Voxel(.1); v.box(55.5, 0, 60.7, 68.5, .02, 90, zem('hucre', 41)); D3 = lambda *q: duvar(v, *q, 'hucre', 40)
    [D3(*q) for q in ((59.5, 60.5, 64.5, 60.8, 3), (59.5, 60.8, 59.9, 64.1, 3), (64.1, 60.8, 64.5, 64.1, 3), (55, 64.1, 61, 64.5, 3), (63, 64.1, 69, 64.5, 3), (55, 64.5, 55.4, 90, 3), (68.6, 64.5, 69, 90, 3), (55.4, 89.6, 60.75, 90, 3), (63.25, 89.6, 68.6, 90, 3))]; [D3(*q) for z in (69.1, 74.25, 79.4, 84.75) for q in ((55.4, z, 60.2, z + .3, 2.0), (63.8, z, 68.6, z + .3, 2.0))]
    for x in (60.3, 63.7): [parmak(v, x - .05, a, x + .05, b_, 2.2) for a, b_ in (((64.5, 65.5), (67.0, 70.5)) if x < 62 else ((64.5, 70.5),)) + ((72.5, 75.5), (77.5, 81.0), (82.5, 86.0), (88.0, 89.6))]
    M['icA'] = v; Y[b].append(['icA', 0, 0, 0]); k(b, 'icMerd', (61, 83.5, 63, 86.5)); k(b, 'icSandik0', (60.6, 60.9, 61.8, 61.9)) if False else None; k(b, 'icZimmet', (60.6, 60.9, 63.1, 61.6))
    for q, z in enumerate((64.5, 69.75, 75, 80, 85.25)): k(b, 'icRanza%d' % (q % 3), (55.5, z, 56.5, z + 2)); k(b, 'icRanza%d' % ((q + 2) % 3), (67.5, z, 68.5, z + 2)); zz = (67.75, 73, 78.25, 83.5, 88.6)[q]; k(b, 'icKlozet', (58.7, zz, 59.3, zz + .7)); k(b, 'icKlozet', (64.0, zz, 64.7, zz + .7), H)
    v = Voxel(.1); v.box(72.4, 0, 64.4, 89.6, .02, 77.6, zem('mutfak', 45)); D4 = lambda *q: duvar(v, *q, 'mudur', 46); [D4(*q) for q in ((72, 64, 90, 64.4, 3), (72, 64.4, 72.4, 78, 3), (89.6, 64.4, 90, 78, 3), (81.8, 64.4, 82.2, 71.4, 2.4), (82.2, 71.1, 84.75, 71.5, 2.4), (87.5, 71.1, 89.6, 71.5, 2.4), (72.4, 77.6, 78.75, 78, 3), (81.25, 77.6, 89.6, 78, 3))]; M['icY'] = v; Y[b].append(['icY', 0, 0, 0])
    k(b, 'icMasa1b', (73, 65, 76, 66.2)); k(b, 'icYemek', (77, 73, 80, 74.25)); k(b, 'icCamasir', (73, 75, 75, 77)); k(b, 'icKasa', (87.4, 64.5, 89.4, 65.7))
    v = Voxel(.1); v.box(72, 0, 102.4, 79.6, .02, 108.6, zem('atolye', 47)); D5 = lambda *q: duvar(v, *q, 'hucre', 48); [D5(*q) for q in ((72, 102, 80, 102.4, 2.6), (79.6, 102.4, 80, 104.5, 2.6), (72, 102.4, 72.4, 109, 2.6), (79.6, 106.5, 80, 109, 2.6), (72.4, 108.6, 79.6, 109, 2.6))]; M['icG'] = v; Y[b].append(['icG', 0, 0, 0]); k(b, 'icMasa2', (73.2, 103, 76.2, 104)); k(b, 'icDolap', (76.6, 102.5, 78.1, 103.2))
    v = Voxel(.1); v.box(92.4, 0, 99.4, 105.6, .02, 107.6, zem('atolye', 49)); D6 = lambda *q: duvar(v, *q, 'atolye', 50); [D6(*q) for q in ((92, 99, 106, 99.4, 3), (92, 99.4, 92.4, 102.25, 3), (92, 104.75, 92.4, 108, 3), (105.6, 99.4, 106, 108, 3), (92.4, 107.6, 105.6, 108, 3))]; M['icT'] = v; Y[b].append(['icT', 0, 0, 0]); k(b, 'icTezgah2', (98, 100, 102, 101)); k(b, 'icRaf', (93.4, 99.45, 94.9, 100.15)); k(b, 'icDepo', (71.0, 101.25, 71.9, 105.25)) if False else None
    M.update({'icTezgah': tezgah(), 'icBuz': buzdolabi(), 'icIlac': ilac(), 'icAda': ada(), 'icMasa0': masa(), 'icMasa1': masa(5.0, 1.0, 1), 'icMasa1b': masa(3.0, 1.2, 1), 'icMasa2': masa(3.0, 1.0, 2), 'icBidon': bidon(), 'icRaf': raf(), 'icZimmet': zimmet(), 'icDolap': dolap(), 'icKlozet': klozet(), 'icKitap': kitaplik(), 'icKasa': kasa(), 'icMudur': mudurmasa(), 'icBank': bank(), 'icCanta': canta(), 'icTunel': tunel(), 'icSutun': sutun(), 'icKazan': kazan(), 'icYemek': yemek(), 'icCamasir': camasir(), 'icTezgah2': tezgah2(), 'icMerd': merdiven(), 'icGizli': gizli()})
    for b, x, z, r in (('hapis_k', 10.62, 7.2, -H), ('hapis_b', 15.4, 7.8, -H), ('hapis_m', 3.2, 7.27, 0)): Y[b].append(['icPano', x, z, round(r, 4)])
    M['icPano'], M['icPanoL'] = pano(); M.update({'icCop%d' % s: cop(s) for s in range(3)})
    for b, L in (('hapis_k', ((3, 12.5), (8.2, 9.8), (13, 14.5), (19, 12.6), (18.6, 3.6))), ('hapis_b', ((4, 2.6), (5, 11.8), (20, 2.4), (18.6, 7.2), (12, 11), (9.6, 6), (4, 16.4), (20, 16.2))), ('hapis_m', ((5, 3.4), (19, 4.8), (7.5, 15.6), (17.8, 15.4))), ('hapis_z', ((4, 2.8), (12, 7.4), (18, 12), (3, 12), (14, 17.6))), ('hapishane', ((57.4, 66.8), (66, 72.4), (57.6, 77.4), (66.2, 87.8), (62, 75), (86.4, 75.4), (76.4, 69.6), (77.6, 106.8), (95, 105), (102.6, 103.6)))): [Y[b].append(['icCop%d' % (n % 3), x, z, round(hs(n, 4) * 6.2, 3)]) for n, (x, z) in enumerate(L)]
    M.update({'icRanza%d' % s: ranza(s) for s in range(3)}); M.update({'icHasta%d' % s: hasta(s) for s in range(4)}); M.update({'icSandik%d' % s: sandiklar(s) for s in range(2)})
    json.dump(Y, open(sys.argv[2] if len(sys.argv) > 2 else BD + '/../veri/hapis_ic.json', 'w'), separators=(',', ':')); yaz_glb({a: m for a, m in M.items() if m.v}, sys.argv[1])
