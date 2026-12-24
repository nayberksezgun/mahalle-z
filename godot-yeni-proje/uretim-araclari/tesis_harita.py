#!/usr/bin/env python3
"""Sarnıç ve Ana Merkez haritası -> veri/tesis*.json/.bin + varliklar/tesis_zemin.png (10 piksel/m), tesis_isik.png (4 piksel/m; R sıcak, G beyaz, B titreyen, A alarm).
Kuzey -z; oyuncu güneyden (Aya Yani'nin altı) kuzeye yürür."""
import json, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFont
N = 160; R2 = 320; r = random.Random(4719); rg = np.random.default_rng(4719)
# ad: x0, z0, x1, z1, zemin
ODA = dict(sarnic=(58, 116, 102, 146, 'tas'), arinma=(72, 104, 88, 114, 'fayans'), salon=(62, 84, 98, 102, 'koyu'), yemek=(34, 88, 60, 102, 'musamba'), yatak=(34, 72, 60, 86, 'musamba2'), pompa=(100, 84, 126, 102, 'beton'), jen=(100, 70, 126, 82, 'beton'),
           kor=(77, 36, 83, 84, 'yol'), k1=(62, 68, 75, 82, 'kogus'), k2=(85, 68, 98, 82, 'kogus'), k3=(62, 53, 75, 66, 'kogus'), k4=(85, 53, 98, 66, 'kogus'), k5=(62, 38, 75, 51, 'kogus'), k6=(85, 38, 98, 51, 'kogus'),
           lab=(34, 38, 60, 70, 'fayans'), arsiv=(100, 38, 126, 68, 'ahsap'), kuzey=(36, 30, 124, 36, 'yol'), k7=(34, 12, 58, 28, 'kogus7'), izleme=(30, 104, 56, 128, 'hali'), cay=(58, 104, 70, 114, 'musamba'), sekreter=(90, 104, 102, 114, 'parke'), makam=(104, 104, 126, 120, 'parke'), kontrol=(64, 8, 96, 28, 'koyu'), asansor=(102, 10, 126, 28, 'beton'))
GEC = [(77, 114, 83, 116), (78, 102, 82, 104), (60, 93, 62, 96), (45, 86, 48, 88), (98, 92, 100, 95), (111, 82, 114, 84), (75, 74, 77, 76), (83, 74, 85, 76), (75, 58, 77, 60), (83, 58, 85, 60), (75, 43, 77, 45), (83, 43, 85, 45), (46, 36, 49, 38), (111, 36, 114, 38), (45, 28, 48, 30), (77, 28, 83, 30), (111, 28, 117, 30), (65, 102, 68, 104), (56, 109, 58, 112), (92, 102, 95, 104), (102, 108, 104, 111)]
A = np.zeros((R2, R2), bool)                 # açık alan
for q in list(ODA.values()) + GEC: A[q[1] * 2:q[3] * 2, q[0] * 2:q[2] * 2] = 1
SU = [(60, 124, 78, 144), (82, 118, 100, 144), (60, 118, 74, 122)]       # sarnıçta su
W = np.zeros((R2, R2), bool)
for x0, z0, x1, z1 in SU: W[z0 * 2:z1 * 2, x0 * 2:x1 * 2] = 1
E = ~A | W
YER, LAM = [], []
def kapat(x0, z0, x1, z1): E[max(0, round(z0 * 2)):round(z1 * 2), max(0, round(x0 * 2)):round(x1 * 2)] = 1
def koy(ad, x, z, yaw=0.0, w=0, d=0): 
    YER.append([ad, round(x, 2), round(z, 2), round(yaw, 3)])
    if w: kapat(x - w / 2, z - d / 2, x + w / 2, z + d / 2)
def isik(x, z, k, yr=8.0, g=1.0): LAM.append((x, z, k, yr, g))
P = math.pi
def fluo(x, z, k=1, yaw=0.0): koy('tsFluo', x, z, yaw); isik(x + math.sin(yaw) * .9, z + math.cos(yaw) * .9, k, 9.5)
# --- sarnıç
for x in (63, 69, 75.2, 84.8, 91, 97):
    for z in (121, 128, 135, 142):
        if (x, z) == (75.2, 121) or (x in (75.2, 84.8) and z == 142): continue
        koy('tsKolonK' if (x, z) in ((69, 135), (91, 121)) else 'tsKolon', x, z, 0, 1.6, 1.6)
W[2 * 140:2 * 144, 2 * 60:2 * 66] = 0; E[2 * 140:2 * 144, 2 * 60:2 * 66] = 0; koy('tsMerdiven', 62.6, 142.0, P / 2); kapat(58, 140.2, 62.6, 143.8); W[2 * 141:2 * 143, 2 * 66:2 * 78] = 0; E[2 * 141:2 * 143, 2 * 66:2 * 78] = 0; isik(62, 142, 1, 8, .9)
YER = [q for q in YER if not (q[0].startswith('tsKolon') and q[1] < 79 and q[2] > 139)]
for x, z in ((76.9, 139.2), (83.2, 131), (76.8, 125), (83.4, 118.6), (61, 139.0)): koy('tsFener', x, z, 0); isik(x, z + .4, 0, 8.5)
koy('tsKapi', 80, 116.0); isik(72, 130, 1, 9, .35); isik(92, 128, 1, 10, .35)
koy('tsTas', 72, 137.4, .4); koy('tsTas', 90, 139.5, 1.4); koy('tsTas', 93.6, 122.6, 2.2); koy('tsTas', 79, 145, .2); koy('tsSandal', 88, 131.5, .7); koy('tsBoru', 100.4, 126, P / 2); koy('tsBoru', 100.4, 130, P / 2); koy('tsBoru', 100.4, 134, P / 2); koy('tsBoru', 100.4, 138, P / 2)
# --- arınma
for x in (74, 76.4, 83.6, 86): koy('tsDus', x, 105.6, 0, 1.8, 1.8)
koy('tsDolap', 74.2, 113.5, P, 3.2, .6); koy('tsDolap', 72.5, 110, P / 2, .6, 3.2); koy('tsDolap', 87.5, 110, -P / 2, .6, 3.2); koy('tsSandik', 86.6, 113.2, .2, 1.4, 1); fluo(80, 104.1, 1); fluo(88, 107.6, 1, -P / 2); isik(75, 109, 1, 7, .5)
# --- güvenlik salonu
koy('tsBanko', 80, 91.4, 0, 6.6, 1.2); [koy('tsTurnike', x, 98.6, 0, .6, 1.6) for x in (73.4, 75.6, 83.8, 86.0)]; koy('tsBolme', 71.6, 98.6, 0, 2.4, .4); koy('tsBolme', 69.0, 98.6, 0, 2.4, .4); koy('tsBolme', 88.4, 98.6, 0, 2.4, .4); koy('tsBolme', 91.0, 98.6, 0, 2.4, .4)
[koy('tsSaksi', x, z, 0, 2.4, .5) for x, z in ((65, 85), (95, 85))]; koy('tsKoltuk', 78.4, 89.6, P); koy('tsKoltuk', 82, 89.6, P); koy('tsSandik', 64, 100.6, .1, 1.4, 1); koy('tsSandik', 65.8, 100.8, -.1, 1.4, 1); koy('tsSandik', 64.6, 87.4, 1.4, 1, 1.4)
for x, k in ((69, 1), (74.6, 1), (86, 1), (92, 2)): fluo(x, 84.1, k)
isik(80, 96.4, 1, 9, .75); isik(80, 89.4, 1, 7, .6); fluo(62, 98, 1, P / 2); fluo(98, 98.5, 1, -P / 2); 
# --- yemekhane, yatakhane
for x in (40, 46.5, 53): [koy('tsMasa', x, z, .06 * (r.random() - .5), 4, 2) for z in (93.6, 97.6)]
koy('tsMutfak', 39, 88.9, 0, 6, 1); koy('tsDolap', 54, 88.5, 0, 3.2, .6); koy('tsKoli', 35.4, 100.4, .3, 2, 1.4); koy('tsVaril', 57.8, 100.8, 0, .8, .8); fluo(43.4, 88.1, 1); fluo(56.8, 88.1, 1); fluo(34, 96, 1, P / 2); fluo(50, 88.1, 1)
for i in range(6): koy('tsRanza', 36.4 + i * 2.6 + (3.6 if i > 3 else 0), 74, 0, 1.2, 2.2) if i != 3 else koy('tsRanza', 44.4, 74.4, .35, 1.4, 2.2)
for x in (36.4, 39.0, 41.6, 52.4, 55.0, 57.6): koy('tsRanza', x, 83.6, P, 1.2, 2.2)
koy('tsDolap', 59.4, 78.6, -P / 2, .6, 3.2); koy('tsDolap', 34.6, 79, P / 2, .6, 3.2); koy('tsBuro', 47.6, 78.6, .1, 1.8, 1.2); fluo(38, 72.1, 1); fluo(48.6, 72.1, 1); fluo(56.3, 72.1, 1)
# --- pompa dairesi: yedi vana
for i in range(7): koy('tsVana%d' % (i + 1), 103.4 + i * 3.3, 85.4, 0, 1.4, 1.4)
koy('tsPompa', 107, 96.6, 0, 3.6, 2); koy('tsPompa', 114, 96.6, 0, 3.6, 2); koy('tsPompa', 121, 96.6, 0, 3.6, 2)
for x in (103, 107, 111, 115, 119, 123): koy('tsBoru', x, 100.8, 0, 4, 1)
[koy('tsBoruY', 125.4, z, P / 2, .6, 4) for z in (90, 94, 98)]; fluo(105, 84.1, 1); fluo(118.4, 84.1, 1); fluo(100, 98.6, 1, P / 2); isik(114, 93, 1, 8, .6); koy('tsAlarm', 124.8, 84.1); isik(124.4, 85.4, 3, 7)
# --- jeneratör
koy('tsJen', 105.6, 73.4, 0, 4.8, 2); koy('tsJen', 105.6, 78, 0, 4.8, 2); [koy('tsVaril', x, z, 0, .8, .8) for x, z in ((117, 71), (118, 71.3), (117.6, 72.2), (124.8, 80.6))]; koy('tsSunucu', 122, 70.8, 0, 2, 1); koy('tsSunucu', 124.4, 70.8, 0, 2, 1); koy('tsBoruY', 114, 70.6, 0, 4, .8); koy('tsKoli', 123.6, 78, 1.2, 1.6, 2)
fluo(110.6, 70.1, 1); fluo(119.6, 70.1, 1); fluo(100, 76, 1, P / 2)
# --- koridor ve koğuşlar
for i, (a, sol) in enumerate((('k1', 1), ('k2', 0), ('k3', 1), ('k4', 0), ('k5', 1), ('k6', 0))):
    x0, z0, x1, z1, _ = ODA[a]
    for j, x in enumerate((x0 + 1.7, x0 + 5.0, x0 + 8.3, x0 + 11.4)):
        koy('tsYatak%d' % ((i + j) % 3), x, z0 + 1.6, .1 * (r.random() - .5), 1.2, 2.3)
        if j != (i % 3) + 1: koy('tsYatak%d' % ((i * 2 + j) % 3), x, z1 - 1.7, P + (.6 if (i, j) == (3, 0) else .08 * r.random()), 1.2, 2.3)
    fluo(x0 + 3.3, z0 + .1, 1 if i in (0, 3, 5) else 2); fluo(x0 + 9.8, z0 + .1, 1)
    if i in (1, 4): koy('tsSedye', (x0 + x1) / 2, (z0 + z1) / 2 + .4, 1.3, 1.8, .9)
    if i in (2, 5): koy('tsBolme', x0 + 6.5, (z0 + z1) / 2 + .3, .3, 2.4, .5)
for z, k in ((80, 1), (71.5, 2), (62.6, 1), (54.6, 1), (47.4, 2), (39.4, 1)): fluo(77 if int(z) % 2 else 83, z, k, P / 2 if int(z) % 2 else -P / 2)
koy('tsSedye', 78.2, 65.6, .1, .9, 2); koy('tsSedye', 82, 50.2, -.2, .9, 2); koy('tsAlarm', 77, 68, P / 2); isik(78, 68, 3, 7); koy('tsAlarm', 83, 52, -P / 2); isik(82, 52, 3, 7)
# --- laboratuvar
for i, z in enumerate((42.6, 47.6, 52.6)): koy('tsTank%d' % (0, 1, 0)[i], 35.8, z, P / 2, 2, 2); koy('tsTank%d' % (0, 2, 1)[i], 58.2, z, -P / 2, 2, 2)
for z in (42.6, 52.6): isik(36.6, z, 1, 6, .8)
isik(57.4, 42.6, 1, 6, .8); isik(47, 47.6, 1, 10, .7); isik(47, 55, 1, 8, .5); koy('tsLab', 44.2, 45.4, 0, 4, 1); koy('tsLab', 50, 45.4, 0, 4, 1); koy('tsLab', 44.2, 50.4, 0, 4, 1); koy('tsLab', 50, 50.4, 0, 4, 1); koy('tsAmeliyat', 40.4, 61, 0, 3, 2.2); koy('tsAmeliyat', 47.6, 61, 0, 3, 2.2); koy('tsAmeliyat', 54.6, 61.4, .2, 3, 2.2)
for x in (40.4, 47.6, 54.6): isik(x, 61.4, 1, 6.5, .9)
koy('tsBolme', 36.2, 56.6, 0, 2.4, .4); koy('tsBolme', 39, 56.6, 0, 2.4, .4); koy('tsBolme', 55.4, 56.6, 0, 2.4, .4); koy('tsBolme', 58.4, 56.6, 0, 2.4, .4); koy('tsDolap', 38, 69.4, P, 3.2, .6); koy('tsDolap', 57, 69.4, P, 3.2, .6); koy('tsLab', 47.6, 69.3, P, 4, 1); fluo(41, 38.1, 1); fluo(54, 38.1, 1); fluo(34, 66, 1, P / 2)
# --- arşiv
for i, z in enumerate((42.4, 46, 49.6, 53.2, 56.8, 60.4)):
    for j, x in enumerate((102.4, 105.7, 109, 117.2, 120.5, 123.8)):
        if (i, j) in ((2, 1), (4, 4)): koy('tsKoli', x, z, .5, 2, 1.2); continue
        koy('tsRaf%d' % ((i + j * 2) % 3), x, z, 0, 3.2, .8)
koy('tsBuro', 105, 65.2, .1, 1.8, 1.3); koy('tsBuro', 120.4, 65.2, -.1, 1.8, 1.3); isik(105.6, 65.4, 0, 6.5); isik(121, 65.4, 0, 6.5); koy('tsKoli', 113, 66.4, .2, 2, 1.2); koy('tsKoli', 124.6, 66, 1.0, 1.6, 1.8); fluo(105, 38.1, 1); fluo(119, 38.1, 1); fluo(100, 55, 1, P / 2); fluo(126, 50, 1, -P / 2); isik(113, 46, 1, 9, .6); isik(113, 57, 0, 10, .75)
# --- kuzey koridoru
for x, k in ((40, 1), (54, 2), (63, 1), (72.8, 1), (87.4, 1), (98, 2), (106, 1), (121, 1)): fluo(x, 30.1, k)
koy('tsSandik', 37.2, 35, 1.5, 1, 1.4); koy('tsSandik', 122.8, 35.2, .1, 1.4, 1); koy('tsBoruY', 66, 35.6, 0); koy('tsBoruY', 70, 35.6, 0); koy('tsBoruY', 92, 35.6, 0); koy('tsBoruY', 96, 35.6, 0)

# --- 7. Koğuş
for i in range(7): koy('tsYatak%d' % (0 if i % 2 else 2), 36.2 + i * 3.3, 13.8, 0, 1.2, 2.3)
[koy('tsYatak%d' % (i % 2 * 2), 36.4 + i * 3.2 + (6.4 if i > 2 else 0), 26, P, 1.2, 2.3) for i in range(5)]
koy('tsBuro', 54.4, 20, .2, 1.8, 1.3); koy('tsBolme', 40, 19.8, 0, 2.4, .4); isik(54.8, 20.2, 0, 8); isik(46, 19.6, 0, 9, .8); isik(37.6, 20, 0, 7, .8); [koy('tsFener', x, 12.2) for x in (37.9, 44.5, 51.1)]; [isik(x, 13, 0, 6.5, .8) for x in (37.9, 44.5, 51.1)]
# --- kontrol odası
koy('tsEkran', 80, 8.4, 0, 11.2, .8); [koy('tsSunucu', x, 8.8, 0, 2, 1) for x in (65.4, 67.8, 70.2, 89.8, 92.2, 94.6)]
for x, z, y in ((73.6, 14.6, .35), (77.8, 13.4, .1), (82.2, 13.4, -.1), (86.4, 14.6, -.35), (72.4, 20.2, .3), (77.6, 19.4, .1), (82.4, 19.4, -.1), (87.6, 20.2, -.3)): koy('tsKonsol', x, z, y, 3, 1.4); koy('tsKoltuk', x + math.sin(y) * 1.3, z + math.cos(y) * 1.3, y)
isik(80, 21.6, 1, 10, .6); isik(76, 16.6, 1, 7, .45); isik(84, 16.6, 1, 7, .45); isik(80, 10, 1, 9, .8); isik(75, 10, 1, 7, .6); isik(85, 10, 1, 7, .6); isik(80, 9.6, 3, 9, 1); isik(68, 10, 1, 6, .6); isik(92, 10, 1, 6, .6); fluo(64, 20, 1, P / 2); fluo(96, 20, 1, -P / 2); koy('tsAlarm', 73.2, 8.1); koy('tsAlarm', 86.8, 8.1); isik(73.2, 9.4, 3, 6); isik(86.8, 9.4, 3, 6); koy('tsSandik', 94.8, 26.6, .1, 1.4, 1)
# --- yük asansörü
koy('tsAsansor', 114, 15.2); kapat(108.8, 11, 109.2, 19.4); kapat(118.8, 11, 119.2, 19.4); kapat(108.8, 11, 119.2, 11.5); isik(109.4, 18.8, 0, 8); isik(118.6, 18.8, 0, 8); [koy('tsSandik', x, z, .1, 1.4, 1) for x, z in ((103.4, 12), (105.2, 12.2), (104.2, 13.6), (124.4, 26.6))]; [koy('tsVaril', x, z, 0, .8, .8) for x, z in ((123.6, 12), (124.8, 12.2), (124.2, 13.2))]; fluo(105.6, 10.1, 1); fluo(122.4, 10.1, 1); fluo(102, 23, 1, P / 2)
# --- izleme odası: eğik ekran duvarı (tesis.gd kurar), iki sıra masa, komutan kürsüsü
kapat(32, 104, 54, 107.4); EKRAN = [32.6, 107.2, 53.4]
for z in (110.6, 115.4):
    for x in (34.4, 38.8, 47.2, 51.6): koy('tsKonsol', x, z, 0, 3, 1.2); koy('tsKoltuk', x, z + 1.35, 0)
koy('tsPlatform', 43, 121.4); koy('tsKursu', 43, 120.6, P); kapat(42.4, 120.2, 43.6, 121); kapat(39.6, 119.5, 41.4, 119.8); kapat(44.6, 119.5, 46.4, 119.8)
[koy('tsSunucu', x, 127.4, P, 2, 1) for x in (32, 34.2, 36.4, 49.6, 51.8, 54)]; koy('tsDolap', 30.6, 118, P / 2, .6, 3.2); koy('tsCay', 32.6, 123.8, P / 2); kapat(32, 121.8, 33.2, 125.8)
for x in (34, 38, 43, 48, 52): isik(x, 108.4, 1, 6.5, .8)
isik(43, 113.6, 1, 10, .7); isik(36, 118, 1, 9, .55); isik(50, 118, 1, 9, .55); isik(43, 122, 0, 8, .8)
# --- çay ocağı
koy('tsCay', 62, 104.8, 0, 4.2, 1); koy('tsMasa', 63.4, 111, 0, 4, 2); koy('tsSaksi', 68.6, 113.4, 0, 2.4, .5); isik(62, 106, 0, 7, .9); isik(64.4, 110.6, 0, 8, .8)
# --- sekreterlik ve komutanın makamı
koy('tsBuro', 98, 108, P / 2, 1.3, 1.8); koy('tsKanape', 93.4, 113.2, P, 2, 1); koy('tsSaksi', 97.6, 113.5, 0, 2.4, .5); koy('tsKitap', 98.6, 104.5, 0, 3, .6); isik(96, 109, 0, 9)
koy('tsMakam', 115, 109, 0, 3.6, 1.6); koy('tsDeriKoltuk', 115, 107.2, P, .9, .9); koy('tsDeriKoltuk', 113.6, 111.4, 0, .9, .9); koy('tsDeriKoltuk', 116.4, 111.4, 0, .9, .9); [koy('tsKitap', x, 104.5, 0, 3, .6) for x in (109, 112.2, 117.8, 121)]; koy('tsSancak', 114.4, 104.8); koy('tsSancak', 115.8, 104.8)
koy('tsToplanti', 121, 115.6, 0, 4.4, 1.6); [koy('tsDeriKoltuk', x, z, y, .9, .9) for x in (119.6, 122.4) for z, y in ((114, P), (117.3, 0))]; koy('tsKanape', 107, 118.8, P, 2, 1); koy('tsKanape', 104.9, 115.6, P / 2, 1, 2); isik(115, 108.6, 0, 9); isik(121, 115, 0, 8, .9); isik(108, 115.6, 0, 8, .9)
E |= ~A
# --- çalışanlar: model, x, z, yön, duruş (0 ayakta, 1 oturuyor), gezinme yarıçapı
INSAN = []
def kisi(m, x, z, yaw=0.0, ot=0, gez=0, ad=''): INSAN.append([m, round(x, 2), round(z, 2), round(yaw, 2), ot, gez, ad])
ME = ('npc_tuncay_e', 'npc_sevgi_k', 'npc_ilhan_e', 'npc_handan_k'); BK = 'npc_bekci_e'
for i, (x, z) in enumerate([(x, z) for z in (110.6, 115.4) for x in (34.4, 38.8, 47.2, 51.6)]): kisi(ME[(i * 3 + i // 4) % 4], x, z + 1.3, P, 1)
kisi('npc_korur_e', 41.6, 121.4, P, ad='korur'); kisi('npc_ilhan_e', 44.8, 121.8, -2.3, ad='yaver'); kisi(BK, 54.6, 113.4, -P / 2); kisi('npc_sevgi_k', 43, 113.2, -1.2, 0, 2)
kisi('npc_tuncay_e', 78.4, 89.5, 0, 1); kisi('npc_handan_k', 82, 89.5, 0, 1, ad='danisma'); kisi(BK, 74.5, 96.6, 0); kisi(BK, 85, 96.6, 0); kisi(BK, 76.6, 85.4, .4); kisi('npc_ilhan_e', 68, 92, 1.2, 0, 4); kisi('npc_sevgi_k', 90.4, 92.4, -1.4, 0, 4); kisi('doktor_e', 91.8, 93.4, 2.4)
for x, z, m, y in ((39.4, 95.0, 0, P), (47.2, 95.0, 1, P), (52.4, 99.0, 2, P), (46, 92.2, 3, 0), (53.6, 92.2, 0, 0), (40.8, 99, 1, P)): kisi(ME[m], x, z, y, 1)
kisi('doktor_k', 39.6, 90.4, P); kisi('npc_ilhan_e', 61, 106.3, P); kisi('npc_handan_k', 66.4, 107.8, -1.0); kisi('npc_tuncay_e', 64.8, 108.2, 1.4); kisi('npc_handan_k', 98.95, 108, -P / 2, 1, ad='sekreter'); kisi(BK, 91.2, 113, 1.2)
kisi('doktor_e', 44.4, 46.9, P); kisi('doktor_k', 50.4, 51.9, P); kisi('doktor_e', 37.8, 47.6, -P / 2); kisi('doktor_k', 49.4, 61.2, -P / 2); kisi('doktor_e', 45.8, 60.8, P / 2); kisi('doktor_k', 54, 48, .4, 0, 3)
kisi('npc_ilhan_e', 105, 66.5, P, 1); kisi('npc_sevgi_k', 113, 50, .3, 0, 4); kisi('npc_tuncay_e', 114.6, 58.8, -1.4)
for i, (x, z) in enumerate(((73.6, 14.6), (77.8, 13.4), (82.2, 13.4), (86.4, 14.6), (77.6, 19.4), (87.6, 20.2))): kisi(ME[(i * 3 + 1) % 4], x, z + 1.3, P, 1)
kisi(BK, 75.6, 26.6, .3); kisi(BK, 84.6, 26.6, -.3); kisi(BK, 109.8, 21.6, .4); kisi('insaat_e', 105.8, 15.4, 2.0); kisi('insaat_e', 112, 88.6, P); kisi('insaat_k', 109.4, 75.6, -P / 2, ad='teknisyen'); kisi(BK, 43.6, 31.2, .3); kisi('doktor_e', 62, 33.4, P / 2, 0, 5); kisi('npc_tuncay_e', 96, 33.2, -P / 2, 0, 5); kisi(BK, 78.4, 60.6, .2); kisi(BK, 81.8, 78, -.2); kisi('doktor_k', 79.4, 46, 0, 0, 5); kisi('npc_handan_k', 47, 81, 1, 0, 3)

# ---------------- zemin dokusu
S = 10; H = N * S; yy, xx = np.mgrid[0:H, 0:H]; X = xx / S; Z = yy / S
g = rg.random((H, H)); buyuk = lambda k, s=1: np.kron(np.random.default_rng(s).random((H // k + 1, H // k + 1)), np.ones((k, k)))[:H, :H]
from scipy.ndimage import zoom, distance_transform_edt, gaussian_filter
def yum(k, s): q = np.random.default_rng(s).random((H // k + 3, H // k + 3)); return np.clip(zoom(q, k, order=1)[:H, :H], 0, 1)
L1, L2 = yum(24, 5), yum(9, 6); hx = lambda c: np.array([int(c[i:i + 2], 16) / 255 for i in (1, 3, 5)])
C = np.zeros((H, H, 3)) + hx('#101214')
def karo(a, b, boy, derz=.7, kir=.08):
    k = ((xx // boy + yy // boy) % 2)[..., None]; c = np.where(k, hx(a), hx(b)); t = buyuk(boy, 7)[..., None]; c = c * (.9 + .16 * t)
    c = np.where((((xx % boy) == 0) | ((yy % boy) == 0))[..., None], c * derz, c); kirik = (buyuk(boy, 9) > 1 - kir) & (L2 > .5); return np.where(kirik[..., None], hx('#57544c') * (.8 + .3 * g[..., None]), c)
def tas():
    sr = yy // 12; kx = (xx + (sr % 2) * 9) // 18; rr = np.random.default_rng(3).random((400, 400)); t = rr[sr % 400, kx % 400][..., None]; c = hx('#7d7463') * (.78 + .34 * t); d = ((yy % 12) == 0) | (((xx + (sr % 2) * 9) % 18) == 0); c = np.where(d[..., None], hx('#3c3a32'), c); return np.where((L1 * .6 + L2 * .5 > .66)[..., None], c * .55 + hx('#4c6038') * .4, c)
def beton(c0='#75766f', p=40): c = hx(c0) * (.86 + .2 * buyuk(p, 4)[..., None]) * (.93 + .1 * L1[..., None]); return np.where((((xx % p) == 0) | ((yy % p) == 0))[..., None], c * .68, c)
def ahsap(): sr = yy // 3; q = (xx + (sr * 37) % 50) // 20; t = np.random.default_rng(8).random((600, 200))[sr, q][..., None]; c = hx('#6e5238') * (.76 + .4 * t); return np.where(((yy % 3 == 0) | ((xx + (sr * 37) % 50) % 20 == 0))[..., None], c * .7, c)
D = dict(tas=tas(), fayans=karo('#a9b5b0', '#97a6a1', 5, .75, .02), koyu=karo('#566266', '#4a5559', 10, .78, .0), musamba=karo('#8f8a72', '#7d7a64', 10, .85, .01), musamba2=karo('#6a7a72', '#5d6d66', 10, .85, .01), beton=beton(), yol=beton('#6c7370', 30), kogus=karo('#9aa59c', '#87948c', 8, .8), kogus7=karo('#a39a80', '#90886f', 8, .8, .02), ahsap=ahsap(), hali=karo('#39464d', '#334047', 10, .9, 0), parke=ahsap() * 1.12)
def dik(q): return slice(int(q[1] * S), int(q[3] * S)), slice(int(q[0] * S), int(q[2] * S))
for q in ODA.values(): s = dik(q); C[s] = D[q[4]][s]
for q in GEC: s = dik(q); C[s] = D['yol'][s]; C[s] = np.where((((xx[s] + yy[s]) // 4) % 2 == 0)[..., None], hx('#c9a23c') * .8, hx('#2b3034'))
im = Image.fromarray((np.clip(C, 0, 1) * 255).astype('u1')); d = ImageDraw.Draw(im)
F = '../varliklar/font/Rubik.ttf'
def f(n): q = ImageFont.truetype(F, n); q.set_variation_by_axes([800]); return q
d.fontmode = '1'
def cizgi(x0, z0, x1, z1, c, w=2): d.rectangle([x0 * S, z0 * S, x1 * S + (w if x0 == x1 else 0), z1 * S + (w if z0 == z1 else 0)], fill=c)
# yönlendirme çizgileri: kırmızı koğuşlar, sarı pompa, yeşil çıkış
cizgi(79.2, 36, 79.2, 90, '#a8442f'); cizgi(79.9, 32, 79.9, 90, '#c9a23c'); cizgi(80.6, 33, 80.6, 90, '#4f9a74'); cizgi(37, 32.6, 79.2, 32.6, '#a8442f'); cizgi(79.2, 32.6, 79.2, 36, '#a8442f'); cizgi(80.6, 33, 114, 33, '#4f9a74'); cizgi(114, 28, 114, 33, '#4f9a74'); cizgi(46.5, 29, 46.5, 32.6, '#a8442f')
for n, x, z in ((1, 78.1, 75), (2, 81.9, 75), (3, 78.1, 59), (4, 81.9, 59), (5, 78.1, 44), (6, 81.9, 44)): d.rectangle([x * S - 7, z * S - 8, x * S + 7, z * S + 8], fill='#d8d2bc'); d.text((x * S, z * S), str(n), font=f(15), fill='#a03424', anchor='mm')
d.rectangle([49.4 * S, 30.7 * S, 51.8 * S, 32.4 * S], fill='#e8c04a'); d.text((50.6 * S, 31.55 * S), '7', font=f(17), fill='#23282a', anchor='mm')
# salon amblemi: kanatlı miğfer yerine sade H halkası
c = (80 * S, 95.4 * S); d.ellipse([c[0] - 27, c[1] - 27, c[0] + 27, c[1] + 27], fill='#c9a23c'); d.ellipse([c[0] - 23, c[1] - 23, c[0] + 23, c[1] + 23], fill='#2a363a'); d.text(c, 'H', font=f(34), fill='#e2d6ac', anchor='mm'); [d.polygon([(c[0] + s * 29, c[1] - 10 + q * 7), (c[0] + s * (62 - q * 9), c[1] - 16 + q * 8), (c[0] + s * (58 - q * 9), c[1] - 9 + q * 8), (c[0] + s * 29, c[1] - 5 + q * 7)], fill='#c9a23c') for s in (-1, 1) for q in range(3)]
d.rectangle([110 * S, 106 * S, 120 * S, 112.6 * S], fill='#5a2420', outline='#c9a23c', width=3); d.rectangle([111 * S, 107 * S, 119 * S, 111.6 * S], outline='#8a5a34', width=1); d.rectangle([42 * S, 108.4 * S, 44 * S, 119 * S], fill='#5a2f2c')
d.rectangle([108.2 * S, 20 * S, 119.8 * S, 21.4 * S], fill='#2b3034'); [d.polygon([(1082 + q * 12, 214), (1088 + q * 12, 214), (1094 + q * 12, 200), (1088 + q * 12, 200)], fill='#d8b03a') for q in range(9)]
[d.ellipse([x * S - 5, z * S - 5, x * S + 5, z * S + 5], fill='#23282a', outline='#5a6264') for x, z in ((74, 107.6), (76.4, 107.6), (83.6, 107.6), (86, 107.6), (47.6, 65), (40.4, 65), (54.6, 65), (112, 92), (118, 91))]
C = np.asarray(im) / 255.
def leke(x, z, b, renk, sd, akis=None):
    s = (slice(max(0, int((z - b) * S)), int((z + b) * S)), slice(max(0, int((x - b) * S)), int((x + b) * S))); q = np.hypot(X[s] - x, Z[s] - z) / b + (L2[s] - .5) * .9 + (g[s] - .5) * .2
    if akis: q = np.minimum(q, np.where((np.abs((X[s] - x) - (Z[s] - z) * akis) < .25 + .2 * L2[s]) & (Z[s] > z), .3, 9))
    m = q < .55; C[s][m] = (C[s] * .35 + hx(renk) * .6)[m]
for i, (x, z, b) in enumerate(((68, 74.6, 1.6), (91, 60, 2.0), (70, 45.6, 1.4), (92.4, 45, 1.8), (47.6, 62.4, 1.3), (66.6, 60, 1.3))): leke(x, z, b, '#5a1a15', i)
for i, (x, z, b) in enumerate(((110, 90, 2), (120, 92.6, 1.8), (112, 80, 1.4), (57.4, 48, 2.2))): leke(x, z, b, '#26343a', 50 + i)
kn = distance_transform_edt(np.kron(A, np.ones((S // 2, S // 2), bool))) / S      # duvar dibi gölgesi
C = C * (.62 + .38 * np.clip(kn * 1.1, 0, 1))[..., None] * (.93 + .1 * g[..., None])
Image.fromarray((np.clip(C, 0, 1) * 31).round().astype('u1') * 8 + 3).save('../varliklar/tesis_zemin.png')

# ---------------- ışık haritası: ışık duvardan geçmez
PX = 4; PAY = 8; n = (N + 16) * PX; K = np.zeros((n, n), bool); K[PAY * PX:-PAY * PX, PAY * PX:-PAY * PX] = np.kron(A, np.ones((2, 2), bool))
def harita_yaz(liste, ad):
    I = np.zeros((n, n, 4))
    for x, z, k, yr, gc in liste:
        cx, cz = (x + PAY) * PX, (z + PAY) * PX; R = int(yr * PX); i0, j0 = int(cx) - R, int(cz) - R; jj, ii = np.mgrid[j0:j0 + 2 * R + 1, i0:i0 + 2 * R + 1]; dx, dz = ii + .5 - cx, jj + .5 - cz; u = np.hypot(dx, dz) / R; a = np.clip(1 - u * u, 0, 1); a = a * a * (.62 + .38 * (1 - np.clip(u, 0, 1))); gor = np.ones_like(a)
        for t in np.linspace(.06, 1, 40): gor *= np.where(K[np.clip((cz + dz * t).astype(int), 0, n - 1), np.clip((cx + dx * t).astype(int), 0, n - 1)] | (t > .985), 1, .55 if t > .9 else 0)
        I[jj, ii, k] += a * gor * gc
    I = np.stack([gaussian_filter(I[..., q], .8) for q in range(4)], -1); b = (np.clip(I, 0, 1) * 235).astype('u1'); b[..., 3] = np.maximum(b[..., 3], 1); Image.fromarray(b, 'RGBA').save('../varliklar/%s.png' % ad)
harita_yaz(LAM, 'tesis_isik')

# ikinci ışık haritası: elektrik kesilince yalnız alarm lambaları ve gaz fenerleri
NOR = LAM; LAM = [q for q in NOR if q[2] == 0 and (q[1] > 116 and q[0] > 57 or q[1] < 28 and q[0] < 60)]
for q in ODA.values():
    w, h = q[2] - q[0], q[3] - q[1]; na = max(1, round(w / 14)); nb = max(1, round(h / 14))
    if q is ODA['sarnic'] or q is ODA['k7']: continue
    [isik(q[0] + w * (a + .5) / na, q[1] + h * (b_ + .5) / nb, 3, 9.5, .85) for a in range(na) for b_ in range(nb)]
LAM2 = LAM; LAM = NOR; harita_yaz(LAM2, 'tesis_isik2')
# suyun yayılışı: vana dairesinden başlayarak odadan odaya (metre / 2; 255 = kuru kalır)
from collections import deque
Q = deque(); UZ = np.full((R2, R2), 255, 'u1'); D0 = np.full((R2, R2), 9999); AA = A.copy(); AA[ODA['k7'][1] * 2:GEC[14][3] * 2, ODA['k7'][0] * 2:ODA['k7'][2] * 2] = 0;
def yayil(j0, i0, bas):
    D = np.full((R2, R2), 9999); D[j0, i0] = bas; Q.append((j0, i0))
    while Q:
        j, i = Q.popleft()
        for a, b_ in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if AA[j + a, i + b_] and D[j + a, i + b_] == 9999: D[j + a, i + b_] = D[j, i] + 1; Q.append((j + a, i + b_))
    return D
D0 = np.minimum(yayil(172, 246, 0), yayil(70, 186, 16))      # ikinci patlak: kuzey koridorundaki borular
UZ[D0 < 9999] = np.minimum(254, D0[D0 < 9999] // 4); UZ.tofile('../veri/tesis_su.bin'); print('su en uzak', UZ[UZ < 255].max() * 2, 'm')
d = dict(seed=4719, key=77, N=N, R2=R2, pc=dict(x=80, z=5), start=dict(x=65.0, z=142.0), crate=None, sun=[0.4148699, -0.8297398, -0.3733829], nodes=[], pickups=[], deco=[], signs=[], fires=[], boats=[], pond={}, varil=[], dalga=[], yer=YER, insan=INSAN, ekran=EKRAN, oda={k: v for k, v in ODA.items()}, gec=GEC, su=SU)
json.dump(d, open('../veri/tesis.json', 'w'), separators=(',', ':'), ensure_ascii=False); E.astype('u1').tofile('../veri/tesis_engel.bin'); np.zeros((R2, R2), 'u1').tofile('../veri/tesis_deniz.bin'); (A.astype('u1') + 2 * W.astype('u1')).tofile('../veri/tesis_alan.bin')
for q, v in (('npc', []), ('kamplar', []), ('yagma', dict(loot=json.load(open('../veri/hapis_b_yagma.json'))['loot'], yerler=[dict(kind='cabinet', x=x, z=z, r=1.8, name=ad, cont=c, once=True, start=False, keep=True, full=True, trap=0) for x, z, ad, c in ((64.6, 99.4, 'Güvenlik Sandığı', dict(mermi=2, bandaj=1)), (86.6, 112.0, 'Emanet Sandığı', dict(fener=1, pil=2)), (38.4, 34.4, 'Koridor Sandığı', dict(mermi=2, ilkYardim=1)), (104.2, 14.8, 'Yük Sandığı', dict(mermi=2, bandaj=2)), (123.0, 79.4, 'Teknisyenin Kolisi', dict(yakit=1, civi=4)), (54.0, 89.6, 'Yemekhane Dolabı', dict(konserve=2, su=2)))]))): json.dump(v, open('../veri/tesis_%s.json' % q, 'w'))
# her odaya yürünebiliyor mu
from scipy.ndimage import label, binary_erosion
lb, _ = label(binary_erosion(~E, np.ones((2, 2)))); s0 = lb[284, 130]; print('nesne', len(YER), 'ışık', len(LAM), 'ulaşılmayan:', [k for k, q in ODA.items() if not (lb[q[1] * 2:q[3] * 2, q[0] * 2:q[2] * 2] == s0).any()])
