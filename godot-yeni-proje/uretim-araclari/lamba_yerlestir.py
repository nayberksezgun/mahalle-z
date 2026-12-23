#!/usr/bin/env python3
"""Sokak lambalarının yerini seçer -> veri/lambalar.json  {bölge: [[x, z, yön, model, ışık], ...]}
model: 0 demir, 1 demir kırık, 2 ahşap, 3 ahşap kırık | ışık: 0 sönük, 1 sabit, 2-3 titreyen (iki ayrı ritim)
Kural: yol kenarı, araları açık, çevresi en az 1 m boş (yolu kapatmaz), kapı/sandık/kişi/araç dibinde değil."""
import json, base64, zlib, math, os, random
import numpy as np
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'veri')
oku = lambda a: json.load(open(os.path.join(K, a))) if os.path.exists(os.path.join(K, a)) else None
ZM, SUS = oku('zemin.json'), oku('susler.json')
KOY = {'burgaz', 'sessiz_vadi', 'yesilkoy', 'degirmendere', 'sarikaya'}   # ahşap direkli yerler (yollarda karışık)
def noktalar(b, d):
    P = [(d['start']['x'], d['start']['z'], 1.6)]
    for n in d['nodes']: P.append((n[2], n[3], 1.15 if n[0] == 'rock' else 1.5 if n[0] == 'tree' else 1.0))
    for s in d['signs']: P.append((s[1], s[2], 1.8))
    for f in d['fires'] + d.get('kampAtes', []): P.append((f[0], f[1], 2.0))
    for a in ('%s_npc.json' % b, 'yeni/%s_npc.json' % b) + (('npc.json',) if b == 'sessiz_vadi' else ()):
        for n in oku(a) or []:
            if isinstance(n, dict) and 'x' in n: P.append((n['x'], n['z'], 1.8))
    y = oku('yagma.json' if b == 'sessiz_vadi' else '%s_yagma.json' % b)
    for q in (y or {}).get('yerler', []):
        P.append((q['x'], q['z'], 1.7))
    for a in SUS.get(b, {}).get('a', []): P.append((a[0], a[1], 1.7))
    for a in SUS.get(b, {}).get('t', []):
        for u in np.arange(-4.5, 4.1, 1): P.append((a[0] + math.sin(a[2]) * u, a[1] + math.cos(a[2]) * u, 1.6))
    return np.array(P, float)
def kur(b):
    d = oku(b + '.json'); N = d['N']; R2 = d['R2']; rnd = random.Random(b)
    E = np.frombuffer(open(os.path.join(K, b + '_engel.bin'), 'rb').read(), 'u1').reshape(R2, R2)
    S = np.frombuffer(open(os.path.join(K, b + '_deniz.bin'), 'rb').read(), 'u1').reshape(R2, R2)
    T = np.frombuffer(zlib.decompress(base64.b64decode(ZM[b])), 'u1').reshape(N, N); P = noktalar(b, d); L = []
    if b == 'sessiz_vadi': S = S | (np.frombuffer(open(os.path.join(K, 'sessiz_vadi_nehir.bin'), 'rb').read(), 'u1').reshape(R2, R2) != 0)
    def uygun(x, z, ara):
        i, j = int(x * 2), int(z * 2)
        if i < 5 or j < 5 or i >= R2 - 5 or j >= R2 - 5: return False
        if E[j-2:j+3, i-2:i+3].any() or S[j-3:j+4, i-3:i+4].any(): return False
        if (np.hypot(P[:, 0] - x, P[:, 1] - z) < P[:, 2]).any(): return False
        return all(math.hypot(q[0] - x, q[1] - z) >= ara for q in L)
    def koy(x, z, yon, ahsap):
        r = rnd.random(); k = len(L)
        isik = 0 if r < .16 else 1 if r < .58 else 2 + k % 2
        kirik = isik == 0 and rnd.random() < .6
        L.append([round(x, 2), round(z, 2), round(yon, 3), (2 if ahsap else 0) + int(kirik), isik])
    aday = []
    kald = (T == 2).sum() > 40
    for j in range(2, N - 2):
        for i in range(2, N - 2):
            if (T[j, i] != 2) if kald else (T[j, i] not in (0, 3)): continue
            for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if T[j + dz, i + dx] == 1 and T[j + 2 * dz, i + 2 * dx] == 1: aday.append((i, j, dx, dz))
    rnd.shuffle(aday)
    aday.sort(key=lambda a: (a[0] // 11, a[1] // 11))
    for i, j, dx, dz in aday:
        for u in (-.25, .25):
            x = i + .5 + dx * u + (.25 if dx == 0 else 0); z = j + .5 + dz * u + (.25 if dz == 0 else 0)
            if uygun(x, z, 9.5):
                koy(x, z, math.atan2(dx, dz), b in KOY and rnd.random() < .6 and not kald); break
    if b == 'sessiz_vadi':   # toprak patikalar
        pt = [(i, j) for j in range(3, N - 3) for i in range(3, N - 3) if T[j, i] == 0 and (T[j-1:j+2, i-1:i+2] == 3).sum() >= 3]; rnd.shuffle(pt)
        for i, j in pt:
            y = [(a, c) for a in range(-2, 3) for c in range(-2, 3) if T[j + c, i + a] == 3]
            dx = sum(a for a, c in y); dz = sum(c for a, c in y)
            if uygun(i + .25, j + .25, 15): koy(i + .25, j + .25, math.atan2(dx, dz), True)
    if True:                 # başlangıç ve sağ kalanların çevresi (yolu olmayan bölgelerde araç ve sandık yanı da)
        az = len(L) < 6; ust = 9 if az else len(L) + 7
        M = [(d['start']['x'], d['start']['z'])] + [(p[0], p[1]) for p in P if p[2] == 1.8 or (az and p[2] == 1.7)]
        for mx, mz in M:
            if len(L) >= ust: break
            for q in range(60):
                a = rnd.random() * 6.283; r = 2.4 + 3 * rnd.random(); x = math.floor((mx + math.cos(a) * r) * 2) / 2 + .25; z = math.floor((mz + math.sin(a) * r) * 2) / 2 + .25
                if uygun(x, z, 7.5 if (mx, mz) == M[0] else 12): koy(x, z, math.atan2(mx - x, mz - z), b != 'hapishane'); break
        a0 = [q for q in range(60)]
        for q in a0:         # girişe ikinci lamba
            if sum(math.hypot(l[0] - M[0][0], l[1] - M[0][1]) < 9 for l in L) >= 2: break
            a = rnd.random() * 6.283; r = 4 + 4 * rnd.random(); x = math.floor((M[0][0] + math.cos(a) * r) * 2) / 2 + .25; z = math.floor((M[0][1] + math.sin(a) * r) * 2) / 2 + .25
            if uygun(x, z, 7): koy(x, z, math.atan2(M[0][0] - x, M[0][1] - z), b != 'hapishane')
    if not any(l[4] == 1 for l in L) and L: L[0][3:] = [2 if L[0][3] > 1 else 0, 1]
    if not any(l[4] > 1 for l in L) and len(L) > 1: L[1][3:] = [2 if L[1][3] > 1 else 0, 2]
    return L, T, E
if __name__ == '__main__':
    R = {}; from PIL import Image; pan = []
    for b in sorted(ZM):
        R[b], T, E = kur(b); L = R[b]
        print('%-14s %3d lamba | sabit %d titreyen %d sönük %d' % (b, len(L), sum(l[4] == 1 for l in L), sum(l[4] > 1 for l in L), sum(l[4] == 0 for l in L)))
        im = np.array([[60, 90, 50], [70, 70, 75], [150, 145, 130], [130, 100, 60], [50, 90, 130], [190, 170, 110]], 'u1')[T].repeat(4, 0).repeat(4, 1)
        im[E.repeat(2, 0).repeat(2, 1) != 0] //= 2
        for l in L:
            x, z = int(l[0] * 4), int(l[1] * 4); im[z-2:z+3, x-2:x+3] = [(255, 40, 40), (255, 230, 60), (90, 230, 255), (90, 230, 255)][l[4]]
        Image.fromarray(im).save('/tmp/gz/lh_%s.png' % b)
    json.dump(R, open(os.path.join(K, 'lambalar.json'), 'w'), separators=(',', ':'))
