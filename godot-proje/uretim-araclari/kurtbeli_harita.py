#!/usr/bin/env python3
"""Kurtbeli Gişeleri (sürü bölümü) haritası -> veri/kurtbeli*.json/.bin. Kuzey -z; oyuncu güneyden kuzeye yürür."""
import json, math, random
import numpy as np
N = 160; R2 = 320; CX = 80.0; r = random.Random(77)
E = np.zeros((R2, R2), np.uint8)
def kapat(x0, z0, x1, z1): E[max(0, round(z0 * 2)):round(z1 * 2), max(0, round(x0 * 2)):round(x1 * 2)] = 1
YER, ARABA, DECO, NODES, TIR = [], [], [], [], []
def koy(ad, x, z, yaw=0.0, w=0, d=0, tint=None):
    YER.append([ad, round(x, 2), round(z, 2), round(yaw, 3)] + ([tint] if tint else []))
    if w: kapat(x - w / 2, z - d / 2, x + w / 2, z + d / 2)
def araba(x, z, yaw, hal, sd):
    ARABA.append([x, z, yaw, hal, sd]); c, s = abs(math.cos(yaw)), abs(math.sin(yaw)); w, d = .75 * c + 1.45 * s, .75 * s + 1.45 * c; kapat(x - w, z - d, x + w, z + d)
E[:] = 1
L, R = 69.0, 91.0                       # yolun iki kenarı
E[2 * 24:2 * 116, int(L * 2) + 1:int(R * 2) - 1] = 0        # sürü koridoru
E[2 * 6:2 * 24, 2 * 66:2 * 94] = 0                           # kuzey: siren kulesi
E[2 * 116:2 * 152, 2 * 60:2 * 100] = 0                      # güney: dinlenme tesisi

# --- güney: dinlenme tesisi
koy('gcTesis', 71.0, 131.0); kapat(65.4, 125.0, 76.6, 131.0)
E[2 * 131:2 * 134, 2 * 64:2 * 76] = 0
[koy(q, 88.6, 133.0) for q in ('yb_benzinlik', 'yb_benzinlik_isik', 'yb_benzinlik_cati')]; kapat(85.1, 130.4, 91.9, 133.2); kapat(85.2, 138.6, 85.9, 139.8); kapat(91.2, 138.6, 91.9, 139.8); kapat(87.4, 135.8, 89.8, 137)
for x, z, y, h, s in ((76.0, 139.5, .08, 0, 5), (73.0, 142.0, -.05, 2, 8), (66.0, 141.6, 3.2, 0, 16), (96.6, 141.0, 1.1, 1, 11), (83.6, 121.0, 1.3, 2, 13), (76.4, 120.0, .5, 0, 24), (95.0, 146.6, 1.5, 0, 2)): araba(x, z, y, h, s)
koy('sh_otobus', 86.0, 144.2, 1.62); kapat(81.9, 143, 90.1, 145.5)
for q in ((66.2, 135.0), (70.4, 136.6), (67.6, 137.9)): koy('bench', q[0], q[1], .1 * r.random(), 1.4, .8)
for q in ((63.0, 134.5, 'sh_cop0'), (76.6, 132.0, 'sh_cop1'), (97.6, 134.5, 'sh_lastik'), (88.0, 131.5, 'sh_lastik'), (79.0, 125.0, 'sh_kagit'), (86.0, 137.6, 'sh_kagit')): koy(q[2], q[0], q[1], r.random() * 6)
koy('sh_cadir', 88.2, 119.4, -.2); kapat(86.8, 118, 89.8, 121)

koy('gcJen', 78.4, 130.2); kapat(77.6, 129.6, 79.2, 130.8); koy('gcCay', 74.8, 131.9); kapat(74.0, 131.5, 75.6, 132.3)

# --- sürü koridoru
for i in range(23):
    z = 26 + i * 4
    for x, y in ((L, math.pi / 2), (R, -math.pi / 2)):
        if x == R and i == 9: continue          # doğu duvarındaki gedik: taş ocağı yolu
        koy('gcIstinat%d' % (r.random() < .5), x, z, y)
for i in range(8):                           # tel kapının iki yanı
    x = 71 + i * 4 - (2 if i > 3 else 0)
for x in (71.0, 74.9, 85.1, 89.0): koy('gcIstinat0', x, 115.6, 0); kapat(x - 2, 115, x + 2, 116.2)
koy('gcKapi', CX, 115.6); kapat(77.4, 115, 82.6, 116.2) 
for x in (62.5, 66.5, 93.5, 97.5): koy('gcIstinat1', x, 115.6, 0)
for x in (71.0, 74.9, 85.1, 89.0): koy('gcIstinat1', x, 24.2, 0); kapat(x - 2, 23.7, x + 2, 24.8)
koy('gcKapi', CX, 24.2); kapat(77.4, 23.7, 82.6, 24.8)
koy('gcGantri', 80.6, 101.0); kapat(75.4, 100.7, 76, 101.4); kapat(82, 100.9, 85.8, 101.6)
koy('gcTir0', 83.8, 89.5, 0); kapat(79.4, 88.2, 88.2, 91.0); E[177:183, 165:171] = 0
for i, x in enumerate((72.4, 77.4, 82.6, 87.6)): koy('gcGise%d' % (i % 3), x, 68.0, 0); kapat(x - .9, 65, x + .9, 71.2)
koy('gcKanopi', CX, 67.6)
koy('gcUst', CX, 48.0); kapat(69, 47.5, 70, 48.5); kapat(90, 47.5, 91, 48.5); kapat(76.4, 47, 83.6, 49)
koy('gcTir1', 75.4, 56.6, .16); kapat(71, 55.2, 79.8, 58); E[113:117, 148:154] = 0
koy('gcAmb', 85.6, 36.2, .45 + math.pi); kapat(84.2, 33.8, 87, 37.8); E[76:79, 171:176] = 0
koy('sh_otobus', 73.6, 40.4, .22); kapat(72, 36.4, 75.2, 44.4)
for x, z, y, h, s in ((72.0, 110.0, .3, 0, 15), (87.6, 109.4, -.4, 2, 21), (79.0, 106.4, 1.9, 1, 3), (72.6, 95.8, .1, 2, 9), (88.6, 97.4, 2.7, 0, 12), (74.0, 84.0, -.6, 0, 31), (86.6, 81.6, .2, 1, 33), (79.6, 79.0, .05, 0, 7), (73.0, 75.6, 3.0, 2, 41),
                      (88.4, 60.6, .4, 0, 19), (82.4, 58.4, 1.2, 2, 28), (87.6, 53.0, -.2, 1, 5), (80.0, 41.4, 2.2, 0, 26), (79.4, 31.6, .5, 2, 45), (72.4, 30.0, -.3, 0, 37), (88.8, 29.4, .1, 1, 6)): araba(x, z, y, h, s)
for z in (112, 105, 98, 78, 60, 52, 34):
    if r.random() < .8: x = r.uniform(73, 87); koy('gcJersey%d' % (r.random() < .5), x, z, r.uniform(-.5, .5)); kapat(x - 1, z - .4, x + 1, z + .4)
for z in (106, 92, 78, 58, 42, 30): koy('gcLamba', 69.9 if (z // 2) % 2 else 90.1, z, 0 if (z // 2) % 2 else math.pi)
for i in range(22): koy(r.choice(('sh_moloz0', 'sh_moloz1', 'sh_cop0', 'sh_cop1', 'sh_kagit', 'sh_lastik')), r.uniform(70.5, 89.5), r.uniform(27, 113), r.random() * 6)

# --- kuzey: siren kulesi
koy('gcKule', 86.6, 15.4, 0); kapat(85, 14, 88.2, 16.7)
koy('sh_nobet', 72.0, 14.4, 0); kapat(69.6, 12, 74.4, 14.6)
for x in (67.5, 71.0, 89.2, 92.6): koy('sh_bariyer', x, 20.6, r.uniform(-.2, .2)); kapat(x - 1.5, 20.2, x + 1.5, 21)
koy('oto', 77, 10); YER.pop(); araba(76.2, 9.8, .2, 0, 14)

# --- iki yandaki kayalık ve orman
for i in range(520):
    x, z = r.uniform(44, 116), r.uniform(-12, 168)
    if (z < 136 and L - 40 < x < R + 40) or (118 <= z < 153 and 59 < x < 101): continue
    if 74 < x < 86 : continue
    DECO.append([r.choice(('tree_1', 'tree_3', 'tree_5', 'tree_8', 'tree_9', 'tree_8')), round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(1.0, 1.45), 2)])

# --- sürü: aralıklı rastgele yerleşim, gişelerde sıkışık
def bos(x, z, y=.35): return not E[int((z - y) * 2):int((z + y) * 2) + 1, int((x - y) * 2):int((x + y) * 2) + 1].any()
CES = [[84.6, 90.0, 1.4, 0, 13], [76.3, 57.5, 1.7, 1, 12], [86.9, 38.3, .5, 3, 13], [80.9, 123.2, .8, 0, 12], [83.2, 118.0, -.7, 2, 13], [78.6, 104.2, 1.9, 1, 12], [81.0, 94.2, .3, 0, 13], [75.6, 86.6, 2.6, 3, 12], [79.8, 74.6, -1.2, 0, 12], [78.6, 59.4, .9, 1, 13], [84.6, 51.6, 2.2, 0, 12], [82.0, 42.6, -.4, 2, 12], [80.8, 29.4, 1.5, 1, 13]]
Z = []; gz = {}
for t in range(60000):
    x, z = r.uniform(L + .7, R - .7), r.uniform(26, 111.5)
    a = .92 + .42 * max(0, math.sin(z * .23 + x * .31)) + .35 * max(0, (z - 98) / 14)
    if not bos(x, z) or any((x - c[0]) ** 2 + (z - c[1]) ** 2 < 1.1 for c in CES) or (78 < x < 89 and 88 < z < 91.2) or (70 < x < 81 and 55 < z < 58.4) or (x - 86.4) ** 2 + (z - 38.4) ** 2 < 3 or (abs(x - 80) < 2.5 and z > 109.5) or (abs(x - 77.4) < 1.3 and 71 < z < 73): continue
    k = (int(x // 2), int(z // 2))
    if any((q[0] - x) ** 2 + (q[1] - z) ** 2 < a * a for i in (-1, 0, 1) for j in (-1, 0, 1) for q in gz.get((k[0] + i, k[1] + j), ())): continue
    yon = math.sin(z * .09) * 1.1 + r.gauss(0, .8) + (0 if r.random() < .75 else math.pi)
    q = (round(x, 2), round(z, 2), round(yon, 2), r.choices((0, 1, 2, 3), (52, 24, 20, 4))[0], r.randrange(8)); Z.append(q); gz.setdefault(k, []).append(q)
print('zombi', len(Z))
d = dict(seed=77, key=77, N=N, R2=R2, pc=dict(x=80, z=5), start=dict(x=78.4, z=143.4), crate=None, sun=[0.4148699, -0.8297398, -0.3733829], nodes=NODES, pickups=[], deco=DECO, signs=[], fires=[], boats=[], pond={}, varil=[], dalga=[],
         yer=YER, araba=ARABA, suru=Z, su=[[77.0, 61.5, 2.6], [84.6, 45.0, 2.2]], ceset=CES)
json.dump(d, open('../veri/kurtbeli.json', 'w'), separators=(',', ':'), ensure_ascii=False)
E.tofile('../veri/kurtbeli_engel.bin'); np.zeros((R2, R2), np.uint8).tofile('../veri/kurtbeli_deniz.bin')
npc = lambda i, ad, m, x, z, y: dict(id=i, ad=ad, model=m, x=x, z=z, yaw=y, ln=[], gorunum='hat' if m == 'perihan' else 'cem', gor=None)
json.dump([npc('niyazi', 'ÇAYCI NİYAZİ', 'niyazi', 73.6, 133.1, .3), npc('perihan', 'PERİHAN', 'perihan', 74.9, 133.3, -.5)], open('../veri/kurtbeli_npc.json', 'w'), ensure_ascii=False)
json.dump([], open('../veri/kurtbeli_kamplar.json', 'w')); json.dump({"loot": {}, "yerler": []}, open('../veri/kurtbeli_yagma.json', 'w'))
