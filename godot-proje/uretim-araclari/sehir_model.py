#!/usr/bin/env python3
"""Sessiz Vadi'nin büyüyen şehri: binalar, meydan, araçlar -> varliklar/sehir.glb (kodlar/sehir.gd koyar)
Kök: ön cephenin ortası, zeminde; bina -z yönüne uzanır, kapı +z'ye bakar. Kullanım: python3 sehir_model.py <ham.glb>; sonra nesne_hafiflet.py 14"""
import sys, math
from voxel_modeller import hs, hexc, yaz_glb
from bina_model import Voxel, lek, siva, yazi, pencere, kapi, klima, HARF
HARF.update({'Ş': ['111', '100', '111', '001', '111'], 'Ç': ['111', '100', '100', '100', '111'], 'Y': ['101', '101', '010', '010', '010'], 'V': ['101', '101', '101', '101', '010'],
    'D': ['110', '101', '101', '101', '110'], 'B': ['110', '101', '110', '101', '110'], 'G': ['111', '100', '101', '101', '111'], 'H': ['101', '101', '111', '101', '101'], 'S': ['111', '100', '111', '001', '111'],
    'F': ['111', '100', '110', '100', '100'], 'A': ['111', '101', '111', '101', '101'], 'E': ['111', '100', '110', '100', '111'], 'R': ['110', '101', '110', '101', '101'], 'K': ['101', '110', '100', '110', '101'], 'L': ['100', '100', '100', '100', '111'], 'P': ['111', '101', '111', '100', '100']})
TUG = ('#8a4a3a', '#7a4234', '#98584a')
KH = 1.6     # kat yüksekliği


def doldur(v):
    """dışarıdan görünmeyen boşluklar dolar: iç yüzler çizilmez"""
    import numpy as np
    from scipy.ndimage import label
    K = np.array(list(v.v.keys())); a = K.min(0) - 1; G = np.zeros(K.max(0) - a + 2, bool); G[tuple((K - a).T)] = True
    G2 = G.copy(); G2[:, 0, :] = True     # zemin altından sızmasın
    L, n = label(~G2); dis = L[0, -1, 0]
    c = hexc('#1a1712')
    for q in np.argwhere((L != dis) & (L != 0)): v.v[tuple(int(e) for e in q + a)] = c


def arka_at(yol):
    """kamera hep güneyden bakar: kuzeye bakan yüzler atılır"""
    import json, struct, numpy as np
    b = open(yol, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); bn = bytearray(b[28 + n:])
    for m in j['meshes']:
        if m['name'].rstrip('_isik') in ('sh_otobus', 'sh_itfArac', 'sh_duvar', 'sh_bariyer', 'sh_moloz0', 'sh_moloz1', 'sh_cop0', 'sh_cop1', 'sh_lastik', 'sh_kagit'): continue     # döndürülerek konanlar
        p = m['primitives'][0]; ai = j['accessors'][p['indices']]; an = j['accessors'][p['attributes']['NORMAL']]
        vi = j['bufferViews'][ai['bufferView']]; vn = j['bufferViews'][an['bufferView']]; t = '<u2' if ai['componentType'] == 5123 else '<u4'
        I = np.frombuffer(bytes(bn), t, ai['count'], vi['byteOffset']).reshape(-1, 3); N = np.frombuffer(bytes(bn), 'i1', an['count'] * 4, vn['byteOffset']).reshape(-1, 4)
        J = I[N[I[:, 0], 2] > -100].copy(); ai['count'] = J.size; bn[vi['byteOffset']:vi['byteOffset'] + J.nbytes] = J.tobytes()
    js = json.dumps(j).encode(); js += b' ' * (-len(js) % 4)
    open(yol, 'wb').write(b'glTF' + struct.pack('<II', 2, 28 + len(js) + len(bn)) + struct.pack('<I', len(js)) + b'JSON' + js + struct.pack('<I', len(bn)) + b'BIN\x00' + bytes(bn))


def kabuk(v, x0, y0, z0, x1, y1, z1, c, t=.2):
    """içi boş kutu (üstü açık)"""
    v.box(x0, y0, z1 - t, x1, y1, z1, c); v.box(x0, y0, z0, x1, y1, z0 + t, c); v.box(x0, y0, z0 + t, x0 + t, y1, z1 - t, c); v.box(x1 - t, y0, z0 + t, x1, y1, z1 - t, c)


def dam(v, X, D, y, renk, kenar, s=0, kor=.3):
    """düz çatı: ziftli yamalar, korkuluk"""
    v.box(-X, y, -D, X, y + .1, 0, lambda i, j, k: hexc(renk) * (.8 + .26 * round(hs(i // 9, 1, k // 8, s) * 3) / 3) * (.72 if hs(i // 5, 2, k // 6, s + 4) > .86 else 1))
    f = lek(kenar, s, .9, .12)
    for q in ((-X - .1, -D - .1, X + .1, -D + .1), (-X - .1, -.1, X + .1, .1), (-X - .1, -D, -X + .1, 0), (X - .1, -D, X + .1, 0)): v.box(q[0], y, q[1], q[2], y + kor, q[3], f)


def depo_su(v, x, z, y):
    v.box(x, y, z, x + .1, y + .3, z + .1, '#5d5a54'); v.box(x + .7, y, z + .5, x + .8, y + .3, z + .6, '#5d5a54'); v.box(x, y, z + .5, x + .1, y + .3, z + .6, '#5d5a54'); v.box(x + .7, y, z, x + .8, y + .3, z + .1, '#5d5a54')
    v.box(x, y + .3, z, x + .8, y + .8, z + .6, lek('#a9b3b5', 4)); v.box(x + .3, y + .8, z + .2, x + .5, y + .9, z + .4, '#6d7678')


def canak(v, x, z, y):
    v.box(x, y, z, x + .1, y + .4, z + .1, '#6d7370')
    for a in range(-3, 4):
        for b in range(-3, 4):
            if a * a + b * b <= 10: v.box(x + a * .1, y + .5 + b * .1, z + .1 + (.1 if a * a + b * b > 5 else 0), x + a * .1 + .1, y + .6 + b * .1, z + .2 + (.1 if a * a + b * b > 5 else 0), '#c9c6ba')


def merdiven_kulesi(v, x, z, y, c, s=3):
    v.box(x, y, z, x + 1.2, y + 1.1, z + 1.2, lek(c, s)); v.box(x - .1, y + 1.1, z - .1, x + 1.3, y + 1.2, z + 1.3, '#5e5b56'); v.box(x + .3, y + .1, z + 1.2, x + .9, y + .9, z + 1.3, '#4a3a2c')


def balkon(v, x, y, w, c, dolu=0):
    v.box(x, y, 0, x + w, y + .1, .7, '#a39d8e')
    if dolu: v.box(x, y + .1, .6, x + w, y + .5, .7, c); v.box(x, y + .1, .1, x + .1, y + .5, .6, c); v.box(x + w - .1, y + .1, .1, x + w, y + .5, .6, c)
    else:
        v.box(x, y + .5, .6, x + w, y + .6, .7, '#2f3436')
        a = x
        while a < x + w - .05: v.box(a, y + .1, .6, a + .1, y + .5, .7, '#3b4144'); a += .3


def cam_dizi(v, X, y, n, z=0, s=0, w=.7, h=.7):
    ad = 2 * X / n
    for i in range(n):
        q = hs(i, int(y * 10), s, 5); x = round((-X + ad * (i + .5) - w / 2) * 10) / 10
        pencere(v, x, y, w, h, z, 1 if q > .62 else 2 if q > .48 else 0)


def apartman(X, D, kat, c, s, balk=0, yikik=0, alt='#7d776a'):
    v = Voxel(.1); H = kat * KH; f = siva(c, TUG, s, .05)
    kabuk(v, -X, 0, -D, X, H, 0, f)
    v.box(-X, 0, 0, X, .5, .1, lek(alt, s + 1))
    for k in range(kat):
        if k: v.box(-X, k * KH - .1, 0, X, k * KH, .1, lek(alt, s + 2)); 
        n = max(2, int(X * 2 / 1.5)); ad = 2 * X / n
        for i in range(n):
            x = round((-X + ad * (i + .5) - .4) * 10) / 10
            if k == 0 and abs(x + .4) < .75: continue
            q = hs(i, k, s, 5)
            pencere(v, x, k * KH + .55, .8, .7, 0, 1 if q > .6 else 2 if q > .47 else 0)
            if k and balk and (i + k * balk) % 2 == 0: balkon(v, x - .2, k * KH + .1, 1.2, lek(c, s + 7), (i + s) % 2)
            elif k and hs(i, k, s, 8) > .7: klima(v, x + .1, k * KH + .05, 0)
    kapi(v, 0, .9, 1.3, 0, '#5b4632' if s % 2 else '#3d5560', s % 2 == 0)
    v.box(-.8, 1.45, 0, .8, 1.55, .6, lek(alt, s + 3))
    dam(v, X, D, H, '#6a665e', alt, s)
    merdiven_kulesi(v, -X + .5, -D + .5, H + .1, c, s)
    depo_su(v, X - 1.3, -D + .5, H + .1); canak(v, X - .8, -1.0, H + .1)
    if s % 2: v.line((-X + .4, H + .9, -.8), (X - .3, H + .9, -1.2), '#d8d2c0'); [v.box(-X + .8 + q * .7, H + .4, -.95, -X + 1.2 + q * .7, H + .9, -.85, ('#a8483c', '#5f8fa6', '#d9cfae', '#6b7f56')[q % 4]) for q in range(int(X * 2 / .7) - 1)]
    if yikik:     # üst köşe çökmüş: içi görünür
        for i in range(int(X * 10) + 2):
            for k in range(int(D * 10) + 2):
                u = (i / (X * 10), k / (D * 10)); r = u[0] + u[1] + .22 * hs(i // 4, 0, k // 4, s)
                if r < .95:
                    y0 = H - KH * (1 + (1.15 if r < .5 else 0)) + .2 * int(hs(i // 3, 1, k // 3, s) * 5)
                    v.erase(X - i * .1, y0, -k * .1 - .1 + .2, X - i * .1 + .2, H + 1.3, -k * .1 + .2)
        v.box(.2, H - KH, -D + .2, X - .2, H - KH + .1, -.2, lambda i, j, k: hexc('#8a8172') * (.75 + .3 * hs(i // 4, 0, k // 4, 2)))
        for q in range(26):
            a, b = hs(q, 1, 1, s), hs(q, 2, 1, s); v.box(X * .2 + a * X * .7, H - KH + .1, -.4 - b * (D - 1), X * .2 + a * X * .7 + .3, H - KH + .2 + .2 * int(hs(q, 3, 1) * 2), -.1 - b * (D - 1), TUG[q % 3])
        for q in range(16):     # önünde moloz
            a = hs(q, 4, 1, s); b = hs(q, 5, 1, s); v.box(X * .3 + a * X * .8, 0, .1 + b * .6, X * .3 + a * X * .8 + .3, .1 + .1 * int(hs(q, 6, 1) * 3), .4 + b * .6, ('#8a8172', TUG[0], '#6f695d')[q % 3])
    return v


def kiremit(v, X, D, y, c, s, pay=.2):
    """kiremit çatı: mahya x yönünde"""
    n = int((D / 2 + pay) * 10); 
    f = lambda i, j, k: hexc(c) * (.8 + .1 * (j % 2) + .2 * round(hs(i // 7, j // 2, k // 5, s) * 2) / 2) if hs(i // 6, j // 2, k // 5, s + 2) < .96 else None
    for a in range(n):
        h = y + round(a * .55) * .1
        v.box(-X - pay, h, pay - a * .1 - .1, X + pay, h + .1, pay - a * .1, f); v.box(-X - pay, h, -D - pay + a * .1, X + pay, h + .1, -D - pay + a * .1 + .1, f)
        if a * .1 > pay: 
            for e in (-X, X - .1): v.box(e, y, -a * .1 + pay - .1, e + .1, h, -a * .1 + pay, '#c2b698'); v.box(e, y, -D + a * .1 - pay, e + .1, h, -D + a * .1 - pay + .1, '#c2b698')
    v.box(-X - pay, y + round(n * .55) * .1, -D / 2 - .1, X + pay, y + round(n * .55) * .1 + .1, -D / 2 + .1, '#6e3a2c')


def ev(X, D, kat, c, cat, s):
    v = Voxel(.1); H = kat * KH; kabuk(v, -X, 0, -D, X, H, 0, siva(c, TUG, s, .06)); v.box(-X, 0, 0, X, .3, .1, lek('#7f786a', s))
    v.box(-X + .2, H - .1, -D + .2, X - .2, H, -.2, '#3a332a')
    for k in range(kat):
        for x in (-X + .5, X - 1.3):
            q = hs(int(x * 10), k, s, 5); pencere(v, round(x * 10) / 10, k * KH + .5, .8, .7, 0, 1 if q > .6 else 2 if q > .4 else 0, '#e2dcc6')
    if kat > 1: pencere(v, -.4, KH + .5, .8, .7, 0, 0, '#e2dcc6'); balkon(v, -.8, KH + .05, 1.6, '#6e4a30')
    kapi(v, 0, .8, 1.3, 0, '#6b4a30'); kiremit(v, X, D, H, cat, s)
    v.box(X - 1.1, H, -D + .7, X - .7, H + .55 + D * .28, -D + 1.1, lek('#8f5a48', s)); v.box(X - 1.2, H + .55 + D * .28, -D + .6, X - .6, H + .65 + D * .28, -D + 1.2, '#5a5248')
    return v


def dukkan(X, D, kat, c, ten, ad, s, kepenk=False):
    """dükkân: vitrin ya da kepenk, çizgili tente, tabela; üstü konut"""
    v = Voxel(.1); H = max(2.2, .6 + kat * KH); f = siva(c, TUG, s, .05); kabuk(v, -X, 0, -D, X, H, 0, f)
    v.box(-X, 0, 0, X, .4, .1, lek('#6f695d', s))
    kapi(v, 0, .9, 1.4, 0, '#5a4a3a', True)
    for a, b in ((-X + .3, -.7), (.7, X - .3)):
        if kepenk and a > 0 or kepenk == 2: v.box(a, .3, 0, b, 1.5, .1, lambda i, j, k: hexc('#8d9296') * (.72 if j % 2 else 1) * (.85 + .2 * hs(i // 5, j // 4, 1, s)))
        else:
            v.erase(a, .4, -.1, b, 1.4, 0); v.box(a, .4, -.3, b, 1.4, -.2, lambda i, j, k: '#10161a' if hs(i // 4, j // 3, 9, s) > .55 else '#3d5058')
            v.box(a - .1, .3, 0, b + .1, .4, .1, '#4c463c'); v.box((a + b) / 2, .4, -.1, (a + b) / 2 + .1, 1.4, 0, '#4c463c')
    if ten:
        for q in range(8): v.box(-X, 1.75 - q * .05 if q % 2 == 0 else 1.75 - (q - 1) * .05, .1 + q * .1, X, 1.85 - (q // 2) * .1, .2 + q * .1, lambda i, j, k: (hexc(ten) if (i // 4) % 2 else hexc('#d8d0ba')) * (.85 + .2 * hs(i // 3, 1, k // 3, s)) if hs(i // 4, 0, k // 3, s + 9) < .93 else None)
    v.box(-X + .1, 1.75, 0, X - .1, 2.45, .1, lek('#2f3b40' if s % 2 else '#4a2f26', s)); yazi(v, ad, 0, 1.87, .1, '#e8dfc4', .1, (s % 5,) if s % 3 == 0 else ())
    if kat > 1:
        for k in range(1, kat): cam_dizi(v, X, .6 + k * KH + .4 + (.2 if k == 1 else 0), max(2, int(X * 2 / 1.6)), 0, s)
    dam(v, X, D, H, '#68645c', '#8c8474', s); klima(v, X - 1.2, H + .1, -D + .6)
    v.box(-X + .5, H + .1, -D + .6, -X + 1.1, H + .3, -D + 1.4, '#7a5a38')
    return v


def hastane():
    v, L = Voxel(.1), Voxel(.1); X, D, H = 5.5, 6.0, 4.8; f = siva('#d6d8d2', TUG, 5, .03)
    kabuk(v, -X, 0, -D, X, H, 0, f); v.box(-X, 0, 0, X, .4, .1, lek('#5f7f8a', 3))
    for k in range(3):
        v.box(-X, k * KH + 1.45, 0, X, k * KH + 1.6, .1, lek('#8fa3a6', k))
        for x in (-4.9, -3.6, -2.3, 1.6, 2.9, 4.2): 
            q = hs(int(x * 10), k, 5, 5); pencere(v, x, k * KH + .5, .9, .7, 0, 1 if q > .55 else 2 if q > .42 else 0)
    for k in (1, 2): pencere(v, -.6, k * KH + .4, 1.2, .9, 0, k - 1)
    kapi(v, 0, 1.6, 1.5, 0, '#6f8f96', True)
    v.box(-2.0, 1.7, 0, 2.0, 1.9, 1.6, lek('#b9bdb8', 7)); v.box(-1.9, 0, 1.4, -1.7, 1.7, 1.6, '#8d938f'); v.box(1.7, 0, 1.4, 1.9, 1.7, 1.6, '#8d938f')
    v.box(-2.0, 1.9, 1.4, 2.0, 2.7, 1.5, lek('#2f5f7a', 4)); yazi(v, 'HASTANE', 0, 2.05, 1.5, '#eceade', .1, (4,))
    dam(v, X, D, H, '#77746b', '#a9ada6', 6)
    # çatı: helikopter pisti H işareti, havalandırma, su depoları
    v.box(-1.6, H + .1, -4.9, 2.0, H + .2, -1.3, lambda i, j, k: '#d8d2ba' if ((i - 2) ** 2 + (k + 31) ** 2 > 210 and (i - 2) ** 2 + (k + 31) ** 2 < 300) or (abs(k + 31) < 9 and abs(abs(i - 2) - 6) < 2) or (abs(k + 31) < 2 and abs(i - 2) < 6) else ('#55534d' if (i - 2) ** 2 + (k + 31) ** 2 < 300 else None))
    for z in (-5.2, -4.2): v.box(-4.8, H + .1, z, -3.9, H + .7, z + .7, lek('#9aa09c', 2)); v.box(-4.7, H + .7, z + .1, -4.0, H + .8, z + .6, '#3f4443')
    depo_su(v, 3.6, -5.2, H + .1); depo_su(v, 4.5, -5.2, H + .1); merdiven_kulesi(v, 3.6, -3.2, H + .1, '#c9ccc6', 8)
    v.box(-5.2, 3.5, .1, -4.4, 4.5, .2, '#2f5f7a')
    for k in range(5): v.box(-5.1 + k * .0, 3.6 + k * .16, .2, -4.9, 3.8 + k * .16, .3, '#eceade'); v.box(-4.7, 3.6 + k * .16, .2, -4.5, 3.8 + k * .16, .3, '#eceade')
    v.box(-5.1, 3.95, .2, -4.5, 4.1, .3, '#eceade')
    for r in range(3):     # devrilmiş sedyeler, kum torbası
        for q in range(4 - r): v.box(2.4 + r * .2 + q * .45, r * .2, .9, 2.8 + r * .2 + q * .45, r * .2 + .2, 1.25, (lambda i, j, k, q=q: hexc('#a39468') * (.85 + .1 * (q % 3))))
    v.box(-3.9, .3, .7, -2.3, .4, 1.2, '#c9ccc6'); v.box(-3.9, 0, .7, -3.8, .3, .8, '#6d7370'); v.box(-2.4, 0, 1.1, -2.3, .3, 1.2, '#6d7370'); v.box(-3.8, .4, .7, -3.4, .5, 1.2, '#e2ded0'); v.box(-3.2, .4, .75, -2.7, .42, 1.1, '#7a241c')
    L.box(-.3, 1.6, .7, .3, 1.7, 1.0, '#ffe9b0')
    return v, L


def itfaiye():
    v, L = Voxel(.1), Voxel(.1); X, D, H = 4.5, 5.0, 2.8; f = siva('#b8503c', ('#9a4030', '#8a382a', '#a84a38'), 7, .1)
    kabuk(v, -X, 0, -D, X, H, 0, f); v.box(-X, 0, 0, X, .3, .1, lek('#8c8474', 3))
    for x, ac in ((-3.9, 1), (-1.5, 0)):     # iki garaj kapısı: biri yarı açık
        v.erase(x, 0, -.1, x + 2.1, 2.0, 0); v.box(x, 0, -.6, x + 2.1, 2.0, -.5, '#0f1214')
        v.box(x, 1.0 if ac else 0, -.2, x + 2.1, 2.0, -.1, lambda i, j, k: hexc('#c9c3b0') * (.72 if j % 4 == 0 else 1) * (.86 + .2 * hs(i // 5, j // 4, 1, 3)))
        for q in ((x - .1, 0, x, 2.1), (x + 2.1, 0, x + 2.2, 2.1), (x - .1, 2.0, x + 2.2, 2.1)): v.box(q[0], q[1], 0, q[2], q[3], .1, '#d8d0ba')
    v.box(-4.3, 2.15, 0, .9, 2.75, .1, lek('#d8d0ba', 6)); yazi(v, 'İTFAİYE', -1.7, 2.2, .1, '#8f2a20', .1)
    kapi(v, 2.6, .9, 1.4, 0, '#8f2a20', True); pencere(v, 1.3, .6, .7, .7, 0, 1); pencere(v, 3.4, .6, .7, .7, 0, 2)
    dam(v, X, D, H, '#6a665e', '#8c4436', 9)
    v.box(2.2, H, -4.6, 4.0, 6.4, -2.8, f); v.box(2.0, 6.4, -4.8, 4.2, 6.6, -2.6, lek('#8c4436', 2)); v.box(2.4, 5.2, -2.8, 3.8, 6.1, -2.7, '#1a1f22')     # hortum kulesi
    for y in (3.2, 4.2): pencere(v, 2.8, y, .6, .6, -2.8, 1)
    v.box(2.9, 6.6, -3.9, 3.3, 7.0, -3.5, '#5d625f'); L.box(2.8, 5.4, -3.0, 3.4, 5.6, -2.8, '#e0503a')
    klima(v, -3.6, H + .1, -4.2); depo_su(v, -1.9, -4.3, H + .1)
    return v, L


def belediye():
    """eski belediye: taş cephe, sütunlu giriş, bayrak direği, çatıda telsiz direği"""
    v, L = Voxel(.1), Voxel(.1); X, D, H = 3.5, 5.5, 3.6; f = siva('#cfc4a6', ('#a99c7e', '#9d9074', '#b8ab8c'), 9, .05)
    kabuk(v, -X, 0, -D, X, H, 0, f); v.box(-X, 0, 0, X, .5, .1, lek('#8f8672', 3)); v.box(-X, 1.7, 0, X, 1.85, .1, lek('#e2d9c0', 2)); v.box(-X - .1, H - .2, -.1, X + .1, H, .2, lek('#e2d9c0', 5))
    for x in (-3.0, -2.0, 1.3, 2.3):
        for k in (0, 1): pencere(v, x, .65 + k * 1.45, .7, .85, 0, 1 if hs(int(x * 10), k, 4) > .6 else 0)
    pencere(v, -.45, 2.15, .9, .9, 0, 0); kapi(v, 0, 1.0, 1.5, 0, '#5a3a24', True)
    for x in (-1.2, .9):          # sütunlar ve sundurma
        v.box(x, 0, .9, x + .3, .2, 1.2, lek('#b8ab8c', 4)); v.box(x + .05, .2, .95, x + .25, 1.8, 1.15, lek('#e2d9c0', 6)); v.box(x, 1.75, .9, x + .3, 1.9, 1.2, lek('#e2d9c0', 7))
    v.box(-1.4, 1.9, 0, 1.4, 2.1, 1.3, lek('#cfc4a6', 8)); v.box(-1.4, 0, 0, 1.4, .1, 1.4, lek('#9d9074', 9))
    v.box(-1.9, 2.0, 1.3, 1.9, 2.75, 1.4, lek('#3f4a3a', 6)); yazi(v, 'BELEDİYE', 0, 2.12, 1.4, '#eceade', .1)
    dam(v, X, D, H, '#6a665e', '#a99c7e', 6)
    x = 1.6; z = -3.4                                                     # telsiz direği: kafes, çanaklar, tepede kırmızı lamba
    for q in range(30):
        w = .32 - q * .007; y = H + .1 + q * .1
        for a, b in ((-1, -1), (1, -1), (-1, 1), (1, 1)): v.box(x + a * w - .05, y, z + b * w - .05, x + a * w + .05, y + .1, z + b * w + .05, '#8d938f' if q // 5 % 2 else '#a8483c')
        if q % 5 == 0: v.box(x - w, y, z - w, x + w, y + .1, z + w, lambda i, j, k: '#6d7370' if (i + k) % 2 else None)
    v.box(x - .05, H + 3.1, z - .05, x + .05, H + 4.1, z + .05, '#8d938f'); v.box(x - .5, H + 2.2, z + .3, x - .1, H + 2.6, z + .4, '#d8d6cc'); v.box(x + .1, H + 1.5, z + .3, x + .6, H + 2.0, z + .4, '#d8d6cc')
    L.box(x - .15, H + 4.1, z - .15, x + .15, H + 4.4, z + .15, '#ff3020')
    v.box(-1.5, H + .1, -4.8, .1, H + 1.0, -3.6, lek('#a99c7e', 3)); depo_su(v, -2.8, -4.6, H + .1)
    v.box(2.9, 0, .5, 3.0, 3.4, .6, '#8d938f'); v.box(2.5, 2.7, .53, 2.9, 3.3, .56, lambda i, j, k: '#a8322a' if hs(i, j, 7) < .8 else None)
    return v, L


def itf_arac():
    """itfaiye kamyonu: burnu +z"""
    v = Voxel(.1); k = lek('#a82f22', 3); b = '#d8d0ba'
    v.box(-.9, .5, .9, .9, 1.7, 2.4, k); v.box(-.8, 1.1, 2.3, .8, 1.6, 2.5, '#1d2a30'); v.box(-1.0, 1.1, 1.2, -.9, 1.6, 2.1, '#1d2a30'); v.box(.9, 1.1, 1.2, 1.0, 1.6, 2.1, '#1d2a30')
    v.box(-.9, .5, -2.6, .9, 1.6, .8, k); v.box(-1.0, .8, -2.6, 1.0, .95, 2.4, b); v.box(-.9, .3, -2.6, .9, .5, 2.5, '#2a2c2c')
    for z in (-2.3, -1.4, -.5): v.box(.9, 1.0, z, 1.0, 1.5, z + .8, lambda i, j, kk: hexc('#9aa09c') * (.7 if j % 2 else 1)); v.box(-1.0, 1.0, z, -.9, 1.5, z + .8, lambda i, j, kk: hexc('#9aa09c') * (.7 if j % 2 else 1))
    v.box(-.5, 1.7, 1.8, .5, 1.9, 2.0, '#3f6fb0'); v.box(-.7, .6, 2.4, -.4, .8, 2.5, '#e8dfc4'); v.box(.4, .6, 2.4, .7, .8, 2.5, '#e8dfc4'); v.box(-.9, .35, 2.4, .9, .5, 2.6, '#8d9296')
    for x in (-.5, .4): v.box(x, 1.8, -2.9, x + .1, 1.9, 1.6, '#c9c3b0')     # merdiven
    for q in range(15): v.box(-.4, 1.8, -2.7 + q * .3, .4, 1.9, -2.6 + q * .3, '#c9c3b0')
    for z in (1.4, -1.9, -1.1):
        for x in (-1.0, .8):
            for a in range(-4, 5):
                for c in range(-4, 5):
                    if a * a + c * c <= 17: v.box(x, .4 + c * .1 - .0, z + a * .1, x + .2, .5 + c * .1, z + a * .1 + .1, '#17181a' if a * a + c * c > 4 else '#8d9296')
    return v


def saat_kulesi():
    v, L = Voxel(.1), Voxel(.1); t = lambda c, s: (lambda i, j, k: hexc(c) * (.78 + .24 * round(hs((i + (j // 3 % 2) * 2) // 4, j // 3, (k + (j // 3 % 2) * 2) // 4, s) * 3) / 3) * (.8 if j % 3 == 0 else 1))
    v.box(-1.5, 0, -1.5, 1.5, .2, 1.5, t('#9b9484', 1)); v.box(-1.2, .2, -1.2, 1.2, .5, 1.2, t('#a39c8a', 2)); v.box(-.9, .5, -.9, .9, 4.6, .9, t('#c2b28c', 3))
    v.box(-1.1, 2.0, -1.1, 1.1, 2.2, 1.1, '#9b8a64'); v.box(-1.1, 4.5, -1.1, 1.1, 4.8, 1.1, '#9b8a64')
    v.erase(-.4, .5, .8, .4, 1.7, .9); v.box(-.4, .5, .7, .4, 1.7, .8, '#4a3626'); v.box(-.5, 1.7, .9, .5, 1.8, 1.0, '#9b8a64')
    v.box(-.8, 4.8, -.8, .8, 6.6, .8, t('#c9ba96', 4))
    for q in (0, 1):     # saat kadranı: 10'u 10 geçiyor, çatlak
        for a in range(-6, 7):
            for b in range(-6, 7):
                r = a * a + b * b
                if r <= 38:
                    c = '#4a3b28' if r > 28 else ('#1d1a16' if (a == 0 and 0 <= b <= 4) or (b == a and 0 > a > -4) or (b == -a // 2 and 0 > a > -4) else ('#8c8676' if a + b in (5, 6) and a > 0 else '#e6dfc6'))
                    if q == 0: v.box(a * .1, 5.7 + b * .1, .8, a * .1 + .1, 5.8 + b * .1, .9, c)
                    else: v.box(.8, 5.7 + b * .1, a * .1, .9, 5.8 + b * .1, a * .1 + .1, c)
    v.box(-1.0, 6.6, -1.0, 1.0, 6.8, 1.0, '#9b8a64')
    for x in (-.8, .6):
        for z in (-.8, .6): v.box(x, 6.8, z, x + .2, 7.7, z + .2, t('#c2b28c', 5))
    v.box(-.3, 7.0, -.3, .3, 7.4, .3, '#a07a30'); v.box(-.1, 7.4, -.1, .1, 7.7, .1, '#5a4a2a')
    for a in range(10): v.box(-1.0 + a * .1, 7.7 + a * .15, -1.0 + a * .1, 1.0 - a * .1, 7.9 + a * .15, 1.0 - a * .1, lambda i, j, k: hexc('#5f7f78') * (.8 + .25 * hs(i // 3, j, k // 3, 2)))
    v.box(-.05, 9.2, -.05, .05, 9.8, .05, '#a07a30')
    L.box(-.5, 5.2, .9, .5, 6.3, .95, '#ffe6a8')
    return v, L


def cami():
    v = Voxel(.1); X, D, H = 4.0, 6.5, 2.8; t = lambda i, j, k: hexc('#cfc6ae') * (.84 + .2 * round(hs((i + j // 4 % 2 * 3) // 6, j // 4, (k + j // 4 % 2 * 3) // 6, 3) * 3) / 3)
    kabuk(v, -X, 0, -D, X, H, 0, t); v.box(-X - .1, H, -D - .1, X + .1, H + .2, .1, '#a89f88'); v.box(-X, H + .2, -D, X, H + .3, 0, lek('#8b8576', 2))
    for x in (-3.2, -1.9, 1.2, 2.5): pencere(v, x, .7, .7, 1.1, 0, 0, '#a89f88'); v.box(x + .1, 1.9, 0, x + .6, 2.0, .1, '#a89f88')
    kapi(v, 0, 1.2, 1.7, 0, '#5b3f28')
    v.box(-3.6, 1.95, 0, 3.6, 2.15, 1.6, lek('#8a9a96', 4))     # son cemaat yeri
    for x in (-3.5, -1.3, 1.1, 3.3): v.box(x, 0, 1.3, x + .2, 1.95, 1.5, '#d8d0ba')
    cz = -3.3
    for a in range(-26, 27):     # kubbe
        for b in range(-26, 27):
            r = a * a + b * b
            if r <= 676:
                y = math.sqrt(676 - r) * .1 * .78; yy = int(y * 10) / 10
                v.box(a * .1, H + .3 + max(0, yy - .3), cz + b * .1, a * .1 + .1, H + .4 + yy, cz + b * .1 + .1, lambda i, j, k: hexc('#7f9490') * (.84 + .2 * round(hs(i // 9, j // 5, k // 9, 6) * 2) / 2))
    v.box(-.05, H + 2.3, cz - .05, .05, H + 3.2, cz + .05, '#b08a38')
    mx, mz = 4.8, -.9     # minare
    v.box(mx - .6, 0, mz - .6, mx + .6, 1.6, mz + .6, t)
    for y0, y1, r in ((1.6, 6.2, 4), (6.2, 6.4, 7), (6.4, 6.8, 6), (6.8, 8.0, 3)):
        for a in range(-r, r + 1):
            for b in range(-r, r + 1):
                if a * a + b * b <= r * r + 1 and (y0 != 6.4 or a * a + b * b > 18 or a * a + b * b <= 10): v.box(mx + a * .1, y0, mz + b * .1, mx + a * .1 + .1, y1, mz + b * .1 + .1, t if y0 != 6.2 else '#a89f88')
    for a in range(5): v.box(mx - .4 + a * .1, 8.0 + a * .3, mz - .4 + a * .1, mx + .5 - a * .1, 8.4 + a * .3, mz + .5 - a * .1, '#6f8580')
    return v


def havuz():
    v = Voxel(.1); t = lambda i, j, k: hexc('#aaa392') * (.8 + .24 * round(hs(i // 4, j, k // 4, 3) * 3) / 3)
    for a in range(-19, 20):
        for b in range(-19, 20):
            r = math.hypot(a, b)
            if 15.5 < r <= 18.6: v.box(a * .1, 0, b * .1, a * .1 + .1, .5, b * .1 + .1, t)
            elif r <= 15.5: v.box(a * .1, .1, b * .1, a * .1 + .1, .3, b * .1 + .1, lambda i, j, k: hexc('#4c6a58') * (.8 + .3 * round(hs(i // 3, 0, k // 3, 7) * 2) / 2))
            if r <= 3: v.box(a * .1, .3, b * .1, a * .1 + .1, 1.2, b * .1 + .1, t)
            if r <= 7 and r > 1: v.box(a * .1, 1.2, b * .1, a * .1 + .1, 1.3 if r < 6 else 1.5, b * .1 + .1, t)
    return v


def otogar():
    v, L = Voxel(.1), Voxel(.1); X, D, H = 5.0, 3.5, 2.5
    kabuk(v, -X, 0, -D, X, H, 0, siva('#c8b98f', TUG, 12, .04)); v.box(-X, 0, 0, X, .4, .1, lek('#4f6f63', 2))
    for x in (-4.5, -3.1, 1.0, 2.6): pencere(v, x, .6, 1.1, .9, 0, 1 if x > 0 else 0)
    kapi(v, -.4, 1.4, 1.5, 0, '#4f6f63', True)
    v.box(-X, 1.9, 0, X, 2.1, 2.2, lek('#7c8f86', 5))     # peron saçağı
    for x in (-4.8, -1.8, 1.6, 4.6): v.box(x, 0, 1.9, x + .2, 1.9, 2.1, '#4f6f63'); v.box(x - .1, 0, 1.8, x + .3, .3, 2.2, '#c9b03c')
    v.box(-2.2, 2.1, 2.0, 2.2, 2.9, 2.1, lek('#24463c', 4)); yazi(v, 'OTOGAR', 0, 2.25, 2.1, '#e8dfc4', .1, (3,))
    dam(v, X, D, H, '#6e6a60', '#a89c78', 11); klima(v, -3.8, H + .1, -2.6); klima(v, 2.6, H + .1, -2.8); depo_su(v, .2, -2.9, H + .1)
    L.box(-1.0, 1.8, 1.0, -.4, 1.9, 1.3, '#ffe9b0')
    for x in (3.2,): v.box(x, .3, .6, x + 1.4, .4, 1.0, '#8a5a34'); v.box(x, 0, .7, x + .1, .3, .9, '#3a3d3e'); v.box(x + 1.3, 0, .7, x + 1.4, .3, .9, '#3a3d3e')
    return v, L


def otobus():
    """şehirler arası otobüs: burnu +z, camlar kırık, lastiği patlak"""
    v = Voxel(.1); g = lek('#d0c9b4', 3)
    v.box(-1.1, .4, -4.0, 1.1, 2.4, 4.0, lambda i, j, k: None if abs(i + .5) < 9 and 6 < j < 22 and abs(k) < 38 else (hexc('#a8483c') if 9 <= j <= 11 or (j in (12, 13) and (k // 6) % 2) else hexc('#d0c9b4')) * (.84 + .18 * round(hs(i // 5, j // 4, k // 6, 3) * 3) / 3) * (.78 if j < 7 else 1))
    for z in range(-7, 7): 
        q = hs(z, 1, 1, 6)
        for x in (-1.1, 1.0): v.box(x, 1.45, z * .52, x + .1, 2.05, z * .52 + .42, '#0f1417' if q > .5 else '#3d525c')
    v.box(-1.0, 1.2, 3.9, 1.0, 2.1, 4.0, lambda i, j, k: '#10161a' if hs(i // 3, j // 3, 2) > .5 else '#4a626c'); v.box(-1.0, 1.4, -4.0, 1.0, 2.0, -3.9, '#1d2a30')
    v.box(-.9, .55, 4.0, -.6, .75, 4.1, '#e8dfc4'); v.box(.6, .55, 4.0, .9, .75, 4.1, '#e8dfc4'); v.box(-1.1, .3, 3.9, 1.1, .5, 4.1, '#4a4d4d')
    v.box(-.7, 2.4, -2.6, .7, 2.6, -1.2, '#b0a992'); v.box(-.4, 2.4, .6, .4, 2.5, 1.4, '#3a3d3e'); v.box(-.9, 2.4, 2.0, .3, 2.7, 3.0, '#8a5a34'); v.box(.4, 2.4, 1.9, .9, 2.65, 2.6, '#5f7f8a')
    for z in (2.4, -2.4):
        for x in (-1.2, 1.0):
            for a in range(-4, 5):
                for c in range(-4, 5):
                    if a * a + c * c <= 18: v.box(x, .4 + c * .1, z + a * .1, x + .2, .5 + c * .1, z + a * .1 + .1, '#17181a' if a * a + c * c > 5 else '#8d9296')
    return v


def tezgah(s=0):
    """pazar tezgâhı: tente, kasalar"""
    v = Voxel(.1); A = lambda i, j, k: hexc('#8a6238') * (.8 + .25 * hs(i // 7, j, k // 2, s))
    for x in (-1.2, 1.1):
        for z in (-.7, .6): v.box(x, 0, z, x + .1, 1.9 if z < 0 else 1.6, z + .1, '#6e4c2c')
    v.box(-1.2, .6, -.7, 1.2, .7, .7, A); v.box(-1.2, .2, -.6, 1.2, .3, .5, A)
    for q in range(16): v.box(-1.4, 1.95 - q * .025, -.8 + q * .1, 1.4, 2.05 - q * .025, -.7 + q * .1, lambda i, j, k: (hexc('#ffffff') if (i // 4) % 2 else hexc('#b4ae9c')) * (.84 + .14 * hs(i // 3, 0, k // 3, s)) if hs(i // 5, 0, k // 4, s + 3) < .92 else None)
    R = ('#b0392f', '#c98a2e', '#6b8a3a', '#7a4a8a', '#b8a04a')
    for q in range(5): v.box(-1.1 + q * .46, .7, -.5, -.75 + q * .46, .85, .5, '#7a5a38'); v.box(-1.05 + q * .46, .8, -.45, -.8 + q * .46, .95, .45, lambda i, j, k: hexc(R[(q + s) % 5]) * (.7 + .4 * hs(i, j, k, s)) if hs(i, j, k // 2, q + s) > .35 else None)
    v.box(.3, .3, -.4, .8, .55, .2, '#7a5a38'); v.box(-1.0, .3, -.3, -.4, .5, .3, '#6b5a3a')
    return v


def cadir():
    """sahra çadırı"""
    v = Voxel(.1); c = lambda i, j, k: hexc('#6b7350') * (.8 + .24 * round(hs(i // 5, j // 3, k // 5, 4) * 3) / 3) * (.85 if k % 12 == 0 else 1)
    for a in range(16): v.box(-1.6 + a * .1, .6 + a * .08, -3.0, -1.5 + a * .1, .75 + a * .08, 0, c); v.box(1.5 - a * .1, .6 + a * .08, -3.0, 1.6 - a * .1, .75 + a * .08, 0, c)
    v.box(-1.6, 0, -3.0, -1.5, .7, 0, c); v.box(1.5, 0, -3.0, 1.6, .7, 0, c); v.box(-1.6, 0, -3.0, 1.6, .7, -2.9, c)
    for a in range(15): v.box(-1.5 + a * .1, .6, -3.0, -1.4 + a * .1, .7 + a * .08, -2.9, c); v.box(1.4 - a * .1, .6, -3.0, 1.5 - a * .1, .7 + a * .08, -2.9, c); v.box(-1.5 + a * .1, 0 if a < 9 else 9, -.1, -1.4 + a * .1, .7 + a * .08, 0, c); v.box(1.4 - a * .1, 0 if a < 9 else 9, -.1, 1.5 - a * .1, .7 + a * .08, 0, c)
    v.box(-.6, 0, -.4, .6, 1.4, -.2, '#14140f'); v.box(-.05, 0, 0, .05, 1.9, .1, '#6e4c2c')
    return v


def bariyer():
    """beton bariyer, kum torbası, tel"""
    v = Voxel(.1); b = lek('#a8a498', 3)
    for x in (-1.5, .1): v.box(x, 0, -.3, x + 1.4, .3, .3, b); v.box(x + .1, .3, -.2, x + 1.3, .8, .2, lambda i, j, k: (hexc('#a8372b') if (i // 5) % 2 and 5 <= j <= 6 else hexc('#b3aea0')) * (.84 + .2 * hs(i // 4, j // 3, 1, 5)))
    for q in range(28): v.box(-1.5 + q * .11, .85 + .12 * math.sin(q * 1.3), -.05 + .12 * math.cos(q * 1.3), -1.4 + q * .11, .95 + .12 * math.sin(q * 1.3), .05 + .12 * math.cos(q * 1.3), '#7a7d7c')
    return v


def nobet():
    """kontrol noktası kulübesi ve inik bariyer kolu"""
    v, L = Voxel(.1), Voxel(.1)
    kabuk(v, -.8, 0, -1.6, .8, 2.0, 0, lambda i, j, k: (hexc('#a8372b') if ((i + j) // 5) % 2 and j < 8 else hexc('#c9c3b0')) * (.84 + .2 * hs(i // 4, j // 3, k // 4, 2)))
    v.erase(-.5, .9, -.2, .5, 1.6, 0); v.box(-.5, .9, -.3, .5, 1.6, -.2, '#1a2226'); v.box(-1.0, 2.0, -1.8, 1.0, 2.2, .3, lek('#5d6a58', 3)); v.box(.7, 1.9, 0, .8, 2.0, .1, '#5d625f'); L.box(-.2, 2.2, -.2, .2, 2.5, .1, '#e0503a')
    v.box(1.1, 0, -.2, 1.3, 1.1, .1, '#5d625f'); [v.box(1.15 + q * .06, 1.0 + q * .1, -.1, 1.3 + q * .06, 1.15 + q * .1, 0, '#a8372b' if (q // 5) % 2 else '#d8d0ba') for q in range(30)]
    v.box(-1.3, 0, .2, -1.2, 1.9, .3, '#6d7370'); v.box(-1.7, 1.3, .3, -.8, 2.0, .4, '#a8372b'); yazi(v, 'DUR', -1.25, 1.42, .4, '#eceade', .07)
    return v, L


def duvar():
    """2 m bahçe duvarı"""
    v = Voxel(.1); v.box(-1, 0, -.1, 1, .7, .1, lambda i, j, k: hexc('#9b9078') * (.8 + .24 * round(hs((i + j // 2 % 2 * 2) // 4, j // 2, k, 3) * 3) / 3)); v.box(-1, .7, -.2, 1, .8, .2, '#7f786a'); return v


def moloz(s):
    v = Voxel(.1)
    for q in range(11 + s * 4):
        a, b, c = hs(q, 1, 1, s), hs(q, 2, 1, s), hs(q, 3, 1, s); r = .75; w = .1 + .1 * int(c * 3.4); x, z = (a - .5) * 2 * r, (b - .5) * 2 * r * .8
        v.box(x, 0, z, x + w + .1, .1 * (1 + int(c * 2.6) if abs(x) + abs(z) < .8 else 1), z + w, ('#6f695d', '#6e4034', '#5b564c', '#7a7264', '#4f4a42')[q % 5])
    return v


def cop(s):
    v = Voxel(.1)
    for q in range(3 + s): 
        x, z = (hs(q, 1, 2, s) - .5) * .9, (hs(q, 2, 2, s) - .5) * .6; c = ('#22252a', '#2c3036', '#3a4a3a')[q % 3]; v.box(x - .2, 0, z - .2, x + .2, .3, z + .2, c); v.box(x - .1, .3, z - .1, x + .1, .4, z + .1, c)
    v.box(-.5, 0, .3, -.4, .1, .5, '#c9c3b0'); v.box(.4, 0, .4, .6, .1, .5, '#a8483c'); v.box(.1, 0, .5, .2, .1, .6, '#7f9a52'); return v


def lastik():
    v = Voxel(.1)
    for ox, oz, n in ((0, 0, 3), (.55, .25, 1)):
        for h in range(n):
            for a in range(-3, 4):
                for b in range(-3, 4):
                    if 3 <= a * a + b * b <= 13: v.box(ox + a * .1, h * .2, oz + b * .1, ox + a * .1 + .1, h * .2 + .2, oz + b * .1 + .1, '#1c1d1f' if (a + b + h) % 3 else '#26282a')
    return v


def kagit():
    v = Voxel(.1)
    for q in range(9): x, z = (hs(q, 1, 5) - .5) * 2.4, (hs(q, 2, 5) - .5) * 1.8; v.box(x, 0, z, x + .1 + .1 * (q % 2), .03, z + .1 + .1 * (q % 3 == 0), ('#a8a290', '#8f8978', '#9a8a6a')[q % 3])
    return v


if __name__ == '__main__':
    M = {}
    def koy(ad, r):
        if isinstance(r, tuple): M[ad] = r[0]; M[ad + '_isik'] = r[1]
        else: M[ad] = r
    koy('yb_hastane', hastane()); koy('yb_itfaiye', itfaiye()); koy('yb_otogar', otogar()); koy('yb_belediye', belediye())
    koy('yb_firin', dukkan(2.5, 4.0, 2, '#d9c08e', '#a8483c', 'FIRIN', 21)); koy('yb_kahve', dukkan(3.0, 4.0, 1, '#a9b096', '#4f6f63', 'KAHVE', 24)); koy('yb_elektrik', dukkan(3.0, 4.0, 1, '#c2ab8c', None, 'ELEKTRİK', 31, 1))
    koy('yb_apart1', apartman(3.0, 4.5, 4, '#c9b79a', 3, 1)); koy('yb_apart2', apartman(3.5, 4.5, 3, '#a9b7b4', 8, 2))
    koy('sh_apart3', apartman(2.5, 4.0, 4, '#b98f7c', 13, 0, 1)); koy('sh_ev1', ev(2.2, 3.5, 1, '#d6cdb2', '#a5533c', 4)); koy('sh_ev2', ev(2.5, 3.5, 2, '#c7b38f', '#8f4a3a', 9))
    koy('sh_manav', dukkan(2.0, 3.5, 2, '#b7a184', '#6b8a3a', 'MANAV', 25)); koy('sh_terzi', dukkan(2.0, 3.5, 1, '#b58f7c', '#3f6276', 'TERZİ', 26, 1)); koy('sh_kirtasiye', dukkan(2.5, 3.5, 2, '#9aa9b0', None, 'KİTAP', 27, 2))
    koy('sh_saat', saat_kulesi()); koy('sh_cami', cami()); koy('sh_havuz', havuz()); koy('sh_itfArac', itf_arac()); koy('sh_otobus', otobus())
    koy('sh_tezgah0', tezgah(0)); koy('sh_tezgah1', tezgah(3)); koy('sh_cadir', cadir()); koy('sh_bariyer', bariyer()); koy('sh_nobet', nobet()); koy('sh_duvar', duvar())
    koy('sh_moloz0', moloz(0)); koy('sh_moloz1', moloz(2)); koy('sh_cop0', cop(0)); koy('sh_cop1', cop(2)); koy('sh_lastik', lastik()); koy('sh_kagit', kagit())
    for a, v in M.items(): doldur(v)
    yaz_glb(M, sys.argv[1]); arka_at(sys.argv[1])
