"""Yan bölge görevlerinin küçük eşyaları: siren, çay sofrası, röle kulesi, ateş çukuru, tenekeli ip, ağaç ev, yoklama masası, kamera, fener, dürbün, iz, vana, taş tablet. yan_model.py çağırır"""
import math
from voxel_modeller import hexc
from vadi_model import TAHTA, DIK, OLUK, MOZ, boru, hs, Voxel, yazi, doldur
AH = '#4f3626'; DEM = lambda c='#5c6266', s=0: (lambda i, j, k: hexc(c) * (.84 + .22 * hs(i // 3, j // 3, k // 3, s)))
TAS = lambda c='#85807a', s=0: (lambda i, j, k: hexc(c) * (.72 + .36 * hs(i // 4, j // 3, k // 4, s)))


def yaprak(v, x, y, z, q):
    for j in range(int(-q * 7.5), int(q * 7.5)):
        r = q * math.sqrt(max(0, 1 - (j / (q * 7.5)) ** 2)); n = int(r * 10)
        for i in range(-n, n + 1):
            k = int(math.sqrt(max(0, n * n - i * i)) * (.85 + .25 * hs(i // 2, j // 2, int(x * 9))))
            v.box(x + i * .1, y + j * .1, z - k * .1, x + i * .1 + .1, y + j * .1 + .1, z + k * .1 + .1, lambda a, b, c: hexc('#3f5a30') * (.7 + .5 * hs(a // 3, b // 3, c // 3)))


def siren():
    """kollu siren: beton ayak, kırmızı gövde, çevirme kolu, direkte iki boru"""
    v = Voxel(.05); v.box(-.55, 0, -.45, .55, .25, .45, TAS('#8b8c88', 1)); v.box(-.09, .25, -.3, .09, 3.0, -.12, DEM('#4f5a5e', 2)); v.box(-.3, .25, -.2, .3, .95, .25, DEM('#a83a2c', 3)); v.box(-.34, .95, -.24, .34, 1.02, .29, '#7a2a20'); v.box(-.2, .45, .25, .2, .75, .28, '#e8dcb8')
    boru(v, (.3, .7, .05), (.5, .7, .05), .06, '#c9ccc4'); boru(v, (.5, .7, .05), (.5, 1.05, .05), .05, '#c9ccc4'); boru(v, (.5, 1.05, .05), (.72, 1.05, .05), .06, '#2f2a26')
    for s in (-1, 1):
        for q in range(12): r = .07 + .22 * (q / 11) ** 1.6; [v.put(s * (.12 + q * .05), 2.85 + math.sin(t * .2) * r, -.21 + math.cos(t * .2) * r, hexc('#c94a34' if q < 10 else '#e8dcb8')) for t in range(32)]
    v.box(-.12, 2.72, -.33, .12, 2.98, -.09, DEM('#4f5a5e', 5)); return v


def cay():
    """sofra: kütük masa, iki cam bardak, çaydanlık, iki tabure"""
    v = Voxel(.05); v.box(-.55, .42, -.38, .55, .5, .38, TAHTA('#8a6a44', 3, 6)); [v.box(x, 0, z, x + .09, .42, z + .09, AH) for x in (-.48, .39) for z in (-.3, .21)]
    for x in (-.32, .32): v.box(x - .05, .5, .06, x + .05, .53, .16, '#e8e2d2'); v.box(x - .04, .53, .07, x + .04, .68, .15, '#b0482a' if x < 0 else '#c9dada')
    v.box(-.11, .5, -.24, .11, .7, -.02, DEM('#a83a2c', 6)); v.box(-.05, .7, -.18, .05, .76, -.08, '#2f2a26'); v.box(.11, .56, -.16, .22, .62, -.1, '#8a2f24')
    for x in (-1.0, 1.0): v.box(x - .2, .32, -.2, x + .2, .4, .2, TAHTA('#7a5636', int(x * 3) + 4, 5)); [v.box(x + a, 0, b, x + a + .07, .32, b + .07, AH) for a in (-.18, .11) for b in (-.18, .11)]
    return v


def cukur(yan=False):
    """taş çevrili ateş çukuru"""
    v = Voxel(.05)
    for q in range(11): t = q / 11 * 6.283; x, z = math.cos(t) * .55, math.sin(t) * .5; h = .16 + .08 * hs(q, 1); v.box(x - .13, 0, z - .11, x + .13, h, z + .11, TAS('#7a756e', q))
    v.box(-.4, 0, -.36, .4, .05, .36, '#241d1a'); [boru(v, (math.cos(a) * .36, .08, math.sin(a) * .32), (-math.cos(a) * .1, .3, -math.sin(a) * .1), .06, ('#4a3626', '#2f2420')[q % 2]) for q, a in enumerate((.3, 1.6, 2.9, 4.3, 5.4))]; return v


def role():
    """askerî röle kulesi: kafes direk, çanak, dipte akü dolabı ve merdiven"""
    v, L = Voxel(.1), Voxel(.1); H = 9.0; w = lambda y: 1.1 - .75 * y / H; G = lambda y: '#6a7258' if int(y // 1.8) % 2 == 0 else '#565e4a'
    v.box(-1.5, 0, -1.5, 1.5, .3, 1.5, TAS('#8b8c88', 2))
    for j in range(int(H / .1)): y = .3 + j * .1; a = w(y); [v.box(x - .07, y, z - .07, x + .07, y + .1, z + .07, G(y)) for x in (-a, a) for z in (-a, a)]
    for q in range(8):
        y0, y1 = .3 + q * 1.1, .3 + (q + 1) * 1.1; a, c = w(y0), w(y1)
        for s in (-1, 1): [v.line(*p, G(y0), 1) for p in (((-a, y0, s * a), (c, y1, s * c)), ((s * a, y0, -a), (s * c, y1, c)), ((-a, y0, s * a), (a, y0, s * a)), ((s * a, y0, -a), (s * a, y0, a)))]
    for q in range(26): y = .4 + q * .3; v.box(-.25, y, w(y) + .08, .25, y + .07, w(y) + .16, '#a8b0a4') if y > 1.6 or q % 2 else None
    v.box(-.75, 6.4, -.75, .75, 6.5, .75, DEM('#565e4a', 4)); [v.put(math.cos(t * .13) * r, 7.4 + math.sin(t * .13) * r, .5 + r * r * .5, '#d8d4c8') for t in range(48) for r in (.1, .2, .3, .4, .5, .6, .7)]
    v.box(-.05, H, -.05, .05, H + 1.4, .05, '#d8d4c8'); L.box(-.12, H + 1.4, -.12, .12, H + 1.65, .12, '#ff3a28')
    v.box(.7, .3, 1.0, 1.5, 1.6, 1.45, DEM('#5c6a4a', 6)); v.box(.78, .4, 1.45, 1.42, 1.5, 1.5, '#6f7d58'); v.box(1.25, .9, 1.5, 1.32, 1.05, 1.55, '#2f2a26'); v.box(.85, 1.15, 1.5, 1.15, 1.4, 1.52, '#c9a02c'); return v, L


def teneke(yan=0):
    """iki kazık arasında tenekeli ip (3 m)"""
    v = Voxel(.05); [v.box(x - .06, 0, -.06, x + .06, 1.1, .06, DIK('#6b4a30', int(x * 3))) for x in (-1.5, 1.5)]
    for q in range(60): x = -1.5 + q * .05; y = .95 - .22 * (1 - (x / 1.5) ** 2); v.put(x, y, 0, '#b0976a')
    for q, x in enumerate((-1.05, -.4, .3, .95)): y = .95 - .22 * (1 - (x / 1.5) ** 2); c = ('#b8bcb8', '#a8482f', '#c9a24a', '#8f9a9c')[q]; v.box(x - .08, y - .3, -.08, x + .08, y - .08, .08, c); v.box(x - .08, y - .3, -.08, x + .08, y - .27, .08, '#6f7476')
    return v


def agacev():
    """ağaç ev: kalın gövde, kütük kulübe, ip merdiven"""
    v = Voxel(.1)
    v.box(-.75, 7.2, -2.3, .75, 7.45, -.9, '#5a4230')
    for x, y, z, q in ((-1.3, 7.2, -2.6, 1.5), (1.2, 7.5, -2.4, 1.6), (0, 8.1, -1.4, 1.7), (-.6, 7.7, -3.4, 1.3)): yaprak(v, x, y, z, q)
    for j in range(75): r = .95 - .006 * j + .35 * max(0, 1 - j / 7); [v.put(math.cos(t * .09) * r * (.92 + .14 * hs(t // 5, 3)), j * .1, -1.6 + math.sin(t * .09) * r * (.92 + .14 * hs(t // 5, 3)), hexc('#5a4230') * (.7 + .5 * hs(t // 3, j // 7))) for t in range(70)]
    v.box(-2.2, 3.2, -3.0, 2.2, 3.4, .6, TAHTA('#7a5a3c', 3, 6)); [boru(v, (x, 1.6, -1.6 + b * .3), (x * 2.2, 3.2, -1.6 + b * 1.6), .1, AH) for x in (-.8, .8) for b in (-1, 1)]
    T = lambda i, j, k: hexc('#75563a') * (.6 if j % 4 == 0 else 1) * (.86 + .2 * hs((i + k) // 9, j // 4, 4)); v.box(-1.8, 3.4, -2.7, 1.8, 5.2, -.2, T); v.erase(-.4, 3.4, -.5, .4, 4.9, 0); v.box(-.4, 3.4, -.55, .4, 4.9, -.5, '#1d1512'); v.box(-1.4, 4.0, -.2, -.8, 4.6, -.15, '#e8c46a'); v.box(.8, 4.0, -.2, 1.4, 4.6, -.15, '#e8c46a')
    for k in range(18): v.box(-2.2, 6.1 - k * .06 - .1, -1.45 - k * .1, 2.2, 6.1 - k * .06, -1.35 - k * .1, OLUK('#5c6a3c', 5)); v.box(-2.2, 6.1 - k * .06 - .1, -1.45 + k * .1, 2.2, 6.1 - k * .06, -1.35 + k * .1, OLUK('#66743f', 6))
    [v.box(x, 0, .5, x + .1, 3.3, .6, '#b0976a') for x in (-.4, .3)]; [v.box(-.4, .3 + q * .4, .5, .4, .4 + q * .4, .6, '#8a6a44') for q in range(8)]; return v


def yoklama():
    """muhtarın masası: defter, çan, duvarda isim listesi"""
    v = Voxel(.05); v.box(-.8, .7, -.4, .8, .8, .4, TAHTA('#7a5636', 4, 6)); [v.box(x, 0, z, x + .1, .7, z + .1, AH) for x in (-.75, .65) for z in (-.35, .25)]; v.box(-.3, .8, -.18, .06, .84, .16, '#efe6cc'); v.box(.06, .8, -.18, .4, .84, .16, '#e2d6b4'); [v.box(-.24, .84, -.12 + q * .07, 0, .85, -.1 + q * .07, '#6a5a4c') for q in range(4)]; v.box(-.65, .8, -.1, -.5, 1.05, .05, '#c9ccc4')
    [v.box(x, 0, -1.0, x + .1, 2.3, -.9, DIK('#5a3f2a', int(x * 5))) for x in (-1.0, .9)]; v.box(-1.1, 2.25, -1.02, 1.1, 2.35, -.88, AH); v.box(-.75, 1.1, -.98, .3, 2.0, -.93, '#e8dcb8'); [v.box(-.65, 1.2 + q * .1, -.93, .1 - .1 * (q % 3), 1.23 + q * .1, -.91, '#3f3630') for q in range(8)]
    v.box(.5, 1.75, -1.05, .8, 1.95, -.83, '#c9a02c'); v.box(.45, 1.65, -1.1, .85, 1.75, -.78, '#b08a24'); v.box(.62, 1.2, -.96, .67, 1.65, -.92, '#b0976a'); return v


def kamera(kafa=False):
    v, L = Voxel(.05), Voxel(.05)
    if kafa: v.box(-.14, -.12, -.3, .14, .14, .3, DEM('#3f4648', 2)); v.box(-.17, .14, -.32, .17, .18, .36, '#2a2f31'); v.box(-.09, -.08, .3, .09, .1, .38, '#14181a'); L.box(-.05, -.04, .38, .05, .06, .4, '#ff3a28'); return v, L
    v.box(-.3, 0, -.3, .3, .2, .3, TAS('#8b8c88', 3)); v.box(-.07, .2, -.07, .07, 3.1, .07, DEM('#4f5a5e', 4)); v.box(-.18, .9, .05, .18, 1.35, .2, DEM('#5c6a4a', 5)); v.box(-.1, 1.05, .2, .1, 1.2, .22, '#c9a02c'); return v, L


def fener(yan=False):
    """yol feneri: kazıkta gaz lambası"""
    v, L = Voxel(.05), Voxel(.05); v.box(-.07, 0, -.07, .07, 2.0, .07, DIK('#5a3f2a', 3)); v.box(-.07, 1.9, -.07, .5, 2.0, .07, AH); [v.box(-.2 + q * .1, 0, -.18, -.1 + q * .1, .12, .18, TAS('#7a756e', q)) for q in range(4)]
    v.box(.28, 1.42, -.1, .5, 1.47, .12, '#3a3630'); v.box(.28, 1.75, -.1, .5, 1.8, .12, '#3a3630'); [v.box(x, 1.47, z, x + .04, 1.75, z + .04, '#3a3630') for x in (.28, .46) for z in (-.1, .08)]; v.box(.37, 1.8, -.01, .42, 1.92, .03, '#3a3630')
    (L if yan else v).box(.33, 1.48, -.05, .45, 1.74, .07, '#ffcf70' if yan else '#8a9a98'); return v, L


def durbun():
    v = Voxel(.05); [boru(v, (0, 1.2, 0), (math.cos(a) * .5, 0, math.sin(a) * .5), .06, AH) for a in (.5, 2.6, 4.7)]; v.box(-.1, 1.15, -.1, .1, 1.3, .1, '#3a3630'); boru(v, (0, 1.4, .45), (0, 1.5, -.35), .14, '#8a6a34'); boru(v, (0, 1.5, -.35), (0, 1.55, -.7), .1, '#c9a24a'); boru(v, (0, 1.38, .45), (0, 1.38, .55), .18, '#c9a24a'); return v


def iz():
    """çamurda domuz izi: dört çift tırnak"""
    v = Voxel(.05); [v.box(x + a, 0, z, x + a + .1, .05, z + .22, '#2a1d14') for x, z in ((-.35, -.5), (.1, -.2), (-.35, .12), (.1, .42)) for a in (0, .14)]; return v


def vana(kapali=False):
    v = Voxel(.05); v.box(-.5, 0, -.35, .5, .45, .35, TAS('#a39a86', 3)); v.box(-.09, .45, -.09, .09, .9, .09, DEM('#6a5a4c', 4)); [v.put(math.cos(t * .1) * r, .95 + (r > .34) * 0, math.sin(t * .1) * r, '#8f5a34') for t in range(63) for r in (.35, .4)]; v.box(-.4, .92, -.04, .4, .98, .04, '#7a4a2c'); v.box(-.04, .92, -.4, .04, .98, .4, '#7a4a2c'); return v


def tablet(n=0):
    """sarnıç taşı: üstünde n+1 dalga"""
    v = Voxel(.05); v.box(-.6, 0, -.18, .6, 1.5, .1, TAS('#b0a68e', n)); v.box(-.66, 0, -.24, .66, .2, .16, TAS('#8f866f', 4)); v.box(-.5, .35, .1, .5, 1.35, .14, TAS('#c2b89c', 7))
    for q in range(n + 1): [v.box(-.4 + i * .05, .48 + q * .2 + math.sin(i * .8) * .04, .14, -.35 + i * .05, .54 + q * .2 + math.sin(i * .8) * .04, .17, '#3f6a7a') for i in range(16)]
    return v


def modeller():
    M = {'yaSiren': siren(), 'yaCay': cay(), 'yaCukur': cukur(), 'yaTeneke': teneke(), 'yaAgacEv': agacev(), 'yaYoklama': yoklama(), 'yaDurbun': durbun(), 'yaIz': iz(), 'yaVana': vana()}
    for ad, (a, b) in (('yaRole', role()), ('yaKameraA', kamera()), ('yaKameraB', kamera(True)), ('yaFener0', fener()), ('yaFener1', fener(True))):
        M[ad] = a
        if b.v: M[ad + 'L'] = b
    M.update({'yaTablet%d' % n: tablet(n) for n in range(4)}); return M
