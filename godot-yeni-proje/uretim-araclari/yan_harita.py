#!/usr/bin/env python3
"""On yan bölgenin haritaları -> veri/<bölge>*.json/.bin + varliklar/<bölge>_zemin.png. Plan aşağıdaki PLAN sınıfında, ortak kurallar altta. Kullanım: python3 yan_harita.py <proje kökü> <bölge>; ardından yan_paket.py"""
import json, math, random, sys, base64, zlib, os
import numpy as np
from PIL import Image, ImageDraw
from collections import deque
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter as bul, binary_dilation as genis
KOK, B = sys.argv[1], sys.argv[2]; BD = os.path.dirname(os.path.abspath(__file__)); ES = json.load(open('%s/yan_eski/%s.json' % (BD, B)))
N = ES['N']; R2 = N * 2; K = 24; P = 4; S = (N + 2 * K) * P; KD = 20; BAS = (ES['start']['x'], ES['start']['z']); GOL = (ES['pond']['x'], ES['pond']['z'])
SEED = sum(ord(q) * (i + 3) for i, q in enumerate(B)); r = random.Random(SEED); PI2 = math.pi / 2
YER, NODES, YUK, ADLAR, LAM, BIN, ATES = [], [], [], {}, [], [], []
T = lambda p: [((x + K) * P, (y + K) * P) for x, y in p]
def egri(p, n=8):
    q = [p[0], *p, p[-1]]; o = []
    for a, b, c, d in zip(q, q[1:], q[2:], q[3:]):
        for i in range(n): t = i / n; o.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
    return o + [p[-1]]
def sik(p, a=1.0):
    o = []
    for (x0, y0), (x1, y1) in zip(p, p[1:]): n = max(1, int(math.dist((x0, y0), (x1, y1)) / a)); o += [(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n) for i in range(n)]
    return o + [p[-1]]
def ras(ciz): im = Image.new('L', (S, S)); d = ImageDraw.Draw(im); ciz(d); return np.asarray(im).astype(bool)
def cizgi(L):
    def f(d):
        for p, w in L: q = T(p); w = w * P; d.line(q, fill=1, width=round(w), joint='curve'); [d.ellipse((a - w / 2, b - w / 2, a + w / 2, b + w / 2), fill=1) for a, b in q]
    return f
gx, gy = np.meshgrid((np.arange(S) + .5) / P - K, (np.arange(S) + .5) / P - K)
def gur_(t, s): g = bul(np.random.default_rng(t + SEED).random((S, S)), s); return (g - g.min()) / np.ptp(g)
gur, gr2, gr3 = gur_(54, 10), gur_(6, 3), gur_(77, 26); w1, w2 = gur_(91, 14) - .5, gur_(92, 14) - .5
D_ = lambda x0, z0, x1, z1: (gx > x0) & (gx < x1) & (gy > z0) & (gy < z1)
HP = lambda x, z: np.hypot(gx + w1 * 9 - x, gy + w2 * 9 - z)
KEN = lambda a, y, ust: np.clip((a - np.minimum.reduce([gx + w1 * 12, gy + w2 * 12, N - gx + w1 * 12, N - gy + w2 * 12])) * y, 0, ust)      # harita kenarını saran yamaç
YES = dict(ot=(.262, .345, .150), acik=(.292, .368, .162), koyu=(.238, .310, .138), kuru=(.330, .372, .170), yam=(.262, .240, .140), kum=(.44, .42, .345), pat=(.44, .36, .235))
G_ = dict(cam=('tree_8', 'tree_9', 'tree_8'), yap=('tree_1', 'tree_3', 'tree_5'), pc=.8, sikc=.5, araag=3.2, taban=0.0, ic=True, kaya='vdKaya', kayan=(0, 1, 2, 3), renk=YES, ev=0, evler=(), araba=6, tir=1, kasa=26, cop=8, lamba=True, dokuntu=60, hay=.1, kaya_n=30, hurda=10, olu=10, ot=4200, su=[], gol=[], yol=[], mey=[], tepe=lambda: KEN(9, 1.2, 12), bos=[])


# ------------------------------------------------------------ PLANLAR: c = ayar, k = yerleştirme
OL = {'vdEv0': (5.4, 4.2, -1.0), 'vdEv1': (5.0, 4.4, .5), 'vdEv2': (6.0, 4.0, 1.4), 'vdEv3': (4.6, 3.8, -.4), 'vdEvY': (6, 4, None), 'vdApart0': (6, 4.5, .6), 'vdApart1': (6.8, 4.5, .6), 'vdBakkal': (4.8, 4, .98), 'vdKasap': (4.8, 4, 0), 'vdBerber': (4.8, 4, .98), 'vdCay': (4.8, 4, 0), 'vdFirin': (4.8, 4, .98), 'vdManav': (4.8, 4, 0), 'vdHastane': (13.4, 6, 0), 'vdItfaiye': (10.6, 5.4, None), 'vdOtogar': (10.2, 4.4, None),
    'ksKonak0': (5.2, 4.2, -1.4), 'ksKonak1': (5.2, 4.2, 1.3), 'ksKonak2': (5.2, 4.2, 0), 'ksKonakY': (5.2, 4.2, None), 'ksBag0': (5.0, 3.6, .1), 'ksBag1': (5.0, 3.6, .1), 'ksBag2': (5.0, 3.6, .1), 'ksBlok0': (7.4, 4.4, 0), 'ksBlok1': (7.4, 4.4, 0), 'ksBlok2': (7.4, 4.4, 0), 'ksHal': (11.4, 5.2, None), 'sh_cami': (9.0, 7.4, None), 'pmEv0': (5.8, 4, .9), 'pmEv1': (6.4, 4, -1.2), 'pmEv2': (4.8, 4, 0), 'pmEvY': (5.8, 4, None), 'pmSera': (7, 4.6, None), 'adBahce0': (4.8, 3.6, 0), 'adBahce1': (4.8, 3.6, 0),
    'yaKutukEv0': (5.4, 4.2, -.7), 'yaKutukEv1': (6.2, 4.4, .8), 'yaKutukEv2': (4.8, 3.8, .5), 'yaYayla0': (6.6, 4.6, .05), 'yaYayla1': (5.8, 4.2, .05), 'yaKerpic0': (5.4, 4.2, -.95), 'yaKerpic1': (6.2, 4.4, .65), 'yaKerpic2': (4.6, 3.8, .05), 'yaBelediye': (14.8, 6.4, 0), 'yaHizar': (10, 5.6, None), 'yaSuDeg': (5.6, 5.0, 0), 'yaVerici': (6.2, 3.8, -1.45), 'yaMaden': (9.4, 5.6, None), 'yaIn': (7, 4.6, None), 'vdBaraka0': (4, 2.8, None), 'vdBaraka1': (3.6, 2.6, None), 'vdBaraka2': (4.4, 3.0, None)}
class PLAN:
    def sisli_koru():
        c = dict(bos=[(48, 123, 10), (117, 128, 6), (26, 94, 3), (77, 97, 3), (101, 118, 3), (60, 86, 3)], gol=[(114, 84, 33, 23), (134, 100, 18, 14)], yol=[('a', 4.4, egri([(198, 36), (174, 36), (150, 38), (126, 44), (98, 45), (74, 54), (54, 68), (44, 84), (38, 102), (35, 122), (40, 142), (43, 160), (42, 198)])), ('p', 2.4, egri([(56, 67), (62, 82), (74, 90), (80, 92)])), ('p', 2.2, egri([(80, 92), (84, 106), (98, 114), (118, 120), (140, 122), (156, 108), (158, 86), (150, 66), (134, 52), (127, 45)])), ('p', 2.2, egri([(38, 104), (24, 98), (16, 84), (22, 70), (36, 60), (54, 67)])), ('p', 2.4, egri([(36, 124), (54, 130), (72, 134), (88, 128), (98, 114)])), ('p', 1.8, egri([(-20, 118), (10, 120), (35, 122)])), ('p', 1.8, egri([(98, 45), (96, 28), (100, 12), (100, -20)]))],
            evler=('yaKutukEv0', 'yaKutukEv1', 'yaKutukEv2', 'yaKutukEv0', 'yaKutukEv1', 'yaKutukEv2', 'vdEvY'), ev=19, sikc=.75, araag=2.5, tepe=lambda: np.maximum(KEN(9, 1.3, 13), np.maximum(np.clip((15 - HP(70, 112)) * .8, 0, 6), np.clip((13 - HP(74, 30)) * .9, 0, 8))), renk=dict(YES, ot=(.225, .300, .165), acik=(.255, .328, .180), koyu=(.196, .262, .150), kuru=(.290, .325, .195), yam=(.225, .220, .145)))
        def k():
            bina('yaHizar', 66, 131.4 - 3.6, 0, nm='hizar'); [koy('clKutuk', x, z, y, 2, 2.2) for x, z, y in ((58.4, 126.4, 0), (74.6, 126.6, .3))]; koy('vdOdun', 60, 135.4, 0, 2, .9); koy('vdOdun', 63, 135.4, .1, 2, .9)
            for q in range(3): iskele('adTahtaIskele', 83.4 + q * 4, 92, 0, 4, 2)
            koy('adSandal0', 90, 95.4, .5); koy('adSandal1', 97, 90.6, 1.9); koy('adSandal2', 82.4, 96.6, 1.2, 1.4, 2.6); koy('vdBaraka1', 79.4, 88.2, 0, 3.6, 2.6, dz=-1.3); koy('vdKule', 146, 128, 0, 2.2, 2.2); koy('ksCesme', 47.6, 78.4, -1.0, 2.2, 1.5); kamp(165, 97); kamp(24, 80); kamp(104, 24); koy('yaIn', 71, 24, 0, 7, 4.6, dz=-2.3)
            koy('yaYoklama', 48.6, 122.4, 0, 1.8, .9, nm='masa'); kapat(47.4, 121.2, 49.8, 121.8); koy('yaCukur', 45.4, 124.6, 0, .9, .9, nm='ates'); koy('vdCadir1', 42.6, 121.4, .2, 2.6, 2.4); koy('vdCadir2', 53.6, 121.2, -.2, 2.6, 2.4); DOLU[alan(40, 118, 57, 129)] = True
            [koy('yaTeneke', x, z, y, *((3.2, .3) if not y else (.3, 3.2))) for x, z, y in ((44, 117, 0), (52, 117.2, 0), (57.4, 121, PI2), (44.4, 131.4, 0), (40.4, 128, PI2))]
            for i, (x, z) in enumerate(((25.6, 93.4), (77.4, 96.4), (101.4, 117.6), (60.4, 85.4))): ADLAR['kayip%d' % i] = [x, z]; DOLU[alan(x - 1.8, z - 1.6, x + 1.8, z + 2.6)] = True
            koy('yaTeneke', 27.6, 95.6, 1.2); koy('yaTeneke', 74.6, 98.4, .4); koy('yaTeneke', 104, 119.6, -.3); koy('yaTeneke', 63.4, 87.4, .9)
            koy('yaAgacEv', 117, 128, 0, nm='agacev'); kapat(115.8, 125.2, 118.2, 127.4); DOLU[alan(113, 123, 121, 133)] = True
        return c, k
    def kurt_deresi():
        DE = egri([(100, -26), (99, 0), (94, 20), (84, 38), (82, 56), (90, 74), (95, 92), (87, 110), (78, 126), (82, 144), (92, 160), (94, 180), (96, 206)])
        def tepe():
            q = np.array(sik(DE, 2.0)); d = np.full((S, S), 99.0)
            for x, z in q: d = np.minimum(d, np.hypot(gx - x, gy - z))
            return np.maximum(KEN(8, 1.2, 12), np.clip(np.minimum((d - 4.6) * 2.4, (17 + 7 * (gr3 - .5) * 2 - d) * 1.3), 0, 9))
        c = dict(su=[(DE, 3.1)], tepe=tepe, sikc=.6, yol=[('a', 4.6, egri([(-26, 62), (0, 62), (24, 60), (48, 58), (66, 57), (75, 56.6)])), ('a', 4.6, egri([(89.4, 56.6), (100, 57), (116, 60), (134, 66), (156, 68), (180, 66), (206, 66)])), ('t', 3.2, egri([(134, 66), (130, 50), (136, 34), (152, 28), (162, 42), (156, 68)])), ('t', 3.0, egri([(120, 61), (122, 80), (134, 94), (152, 92), (158, 68)])), ('p', 2.6, egri([(24, 60), (28, 38), (34, 22), (50, 14), (62, 4), (64, -24)])),
            ('p', 2.6, egri([(48, 58), (50, 80), (58, 102), (66, 118), (76, 127), (81, 129), (92, 128), (108, 120), (122, 104), (128, 90)])), ('p', 2.2, egri([(58, 102), (40, 112), (28, 126), (34, 146), (54, 152), (66, 160), (66, 204)])), ('p', 2.0, egri([(108, 120), (118, 138), (138, 146), (150, 134), (146, 112), (140, 94)])), ('p', 2.0, egri([(118, 138), (120, 160), (118, 204)]))],
            evler=('vdEv0', 'vdEv1', 'vdEv2', 'vdEv3', 'vdEvY'), ev=22, evb=(104, 16, 176, 104), kopru=[(75.6, 126.6, 82, 131)], bos=[(28, 130, 7), (79, 129, 7), (60, 122, 9), (154, 119, 9), (139, 122, 5)])
        def k():
            koy('yaCokuk', 75.6, 56.6, PI2); koy('yaCokuk', 88.6, 56.6, -PI2); koy('sh_bariyer', 67, 55.4, 1.57, .7, 2.4); koy('sh_bariyer', 67.4, 58.6, 1.4, .7, 2.4); koy('sh_bariyer', 97, 56, 1.6, .7, 2.4); koy('yaTasKopru', 78.7, 128.8); kopru_e(78.7, 128.8, 1); koy('yaAsma', 81.6, 92.6, -PI2, 1.2, 2.4); koy('yaAsma', 101.6, 92.4, PI2, 1.2, 2.4)
            bina('yaIn', 26, 126, 1, nm='in'); [bina(a, x, z, 0) for a, x, z in (('vdBakkal', 111, 55.4), ('vdKasap', 117.4, 56.6), ('vdCay', 146, 63.4), ('vdBerber', 140, 63))]; koy('ksCesme', 128.6, 69.4, 0, 2.2, 1.5); koy('vdKule', 62, 50, 0, 2.2, 2.2); kamp(40, 84); kamp(132, 132); koy('pmKuyu', 146.6, 47, 0, 1.8, 1.8); koy('ksMezar', 164, 84, 0, 4, 1.8); koy('ksMezar', 164, 88, 0, 4, 1.8)
            bina('yaKutukEv1', 56, 119.6, 0, 'x'); koy('yaCay', 60.4, 123.4, 0, 1.2, .8, nm='cay'); koy('vdOdun', 51.6, 121.4, 0, 2, .9); DOLU[alan(52, 118, 68, 130)] = True
            for i, (x, z) in enumerate(((64.4, 123.6), (91.4, 131.6), (110.4, 122.8), (124.4, 139.8), (152.4, 138.4))): koy('yaCukur', x, z, i, .9, .9, nm='cukur%d' % i); DOLU[alan(x - 2.2, z - 1.8, x + 2.2, z + 3)] = True
            koy('yaRole', 154.4, 117.6, 0, 3, 3, nm='role'); DOLU[alan(150, 113, 160, 125)] = True; koy('vdHurda', 139, 121.6, .3, 3.6, 1.6, nm='hurda'); DOLU[alan(135.6, 119, 142.6, 126)] = True; koy('sh_bariyer', 148.6, 121.6, .2, 2.4, .7); koy('sh_nobet', 159.4, 121, 0, 1.6, 1.6)
        return c, k
    def belediye():
        c = dict(yol=[('a', 5.4, egri([(-26, 78), (0, 78), (30, 77), (58, 78), (84, 80), (112, 78), (140, 76), (160, 76), (186, 76)])), ('a', 5.0, egri([(80, 80), (79, 98), (82, 118), (80, 140), (80, 160), (80, 186)])), ('a', 4.6, egri([(116, 78), (118, 56), (114, 34), (116, 14), (116, -26)])), ('t', 3.4, egri([(36, 77), (34, 58), (38, 38), (58, 32), (80, 34), (98, 32), (114, 34)])), ('t', 3.4, egri([(34, 58), (18, 54), (14, 66), (14, 78)])), ('t', 3.2, egri([(38, 38), (36, 20), (54, 14), (78, 16), (96, 14), (98, 32)])), ('t', 3.2, egri([(118, 56), (136, 54), (144, 64), (142, 76)])), ('t', 3.2, egri([(30, 77), (28, 96), (34, 112), (54, 116), (82, 116)])), ('t', 3.2, egri([(52, 78), (54, 96), (54, 116)])), ('t', 3.2, egri([(81, 104), (102, 102), (124, 104), (126, 90), (124, 77)])), ('t', 3.0, egri([(102, 102), (104, 122), (122, 128), (138, 118), (124, 104)])), ('t', 3.0, egri([(34, 112), (40, 130), (60, 136), (80, 138)])), ('t', 3.2, egri([(114, 34), (132, 32), (144, 42), (136, 54)])), ('t', 3.0, egri([(58, 32), (60, 48), (62, 62)])), ('t', 3.0, egri([(98, 32), (100, 48), (98, 62)]))],
            mey=[(60, 56, 102, 72, 'm'), (60, 86, 74, 102, 'p')], evler=('ksBlok0', 'ksBlok1', 'ksBlok2', 'vdApart0', 'vdApart1', 'ksKonak0', 'ksKonak1', 'ksKonak2', 'vdEv0', 'vdEv2', 'ksKonakY'), ev=66, sikc=.22, araag=4.6, pc=.35, araba=26, tir=4, kasa=52, cop=26, dokuntu=170, tepe=lambda: KEN(5.5, 1.2, 9), kaya_n=14)
        def k():
            bina('yaBelediye', 80, 55.4, 0, nm='belediye'); koy('yaAnit', 80, 66.4, 0, 3.6, 3.6); [koy('pmCinar', x, z, x, 1.6, 1.6) for x, z in ((65, 62), (96, 62))]; koy('sh_havuz', 90.4, 67.6, 0, 3.7, 3.7); koy('sh_saat', 69.6, 68, 0, 3, 3); [koy('adBank', x, z, y, *((1.3, .5) if not y else (.5, 1.3))) for x, z, y in ((74, 63, 0), (86, 63, 0), (74.6, 68.8, PI2), (85.6, 68.8, -PI2), (64, 68.6, 0), (97, 68.4, 0))]
            [koy('pmServi%d' % (i % 2), 62 + i * 3.6, 87.6, i, .6, .6) for i in range(4)]; koy('ksSalincak', 64, 92, 0, 3, 1.4); koy('ksKaydirak', 69, 92.4, 0, 1, 2.6); koy('ksCesme', 71.6, 97.4, 0, 2.2, 1.5); koy('pmCinar', 65.6, 98, 2, 1.6, 1.6); [koy('adBank', x, 95.4, 0, 1.3, .5) for x in (62, 67.6)]
            bina('sh_cami', 46, 70.8, 0, nm='cami'); bina('vdHastane', 100, 98.8, 0, nm='hastane'); bina('ksHal', 21, 91, 0, nm='hal'); bina('vdItfaiye', 130, 73, 0, nm='itfaiye'); bina('vdOtogar', 67, 113.4, 0, nm='otogar'); koy('sh_otobus', 64, 119.6, 1.5, 7, 2.4); koy('sh_otobus', 72.4, 120.8, 1.7, 7, 2.4); koy('sh_itfArac', 126.4, 75.0 + 6.4, 1.4, 5.6, 2.2); koy('sh_nobet', 80, 146, 0, 1.6, 1.6); [koy('sh_cadir', x, z, 0, 3, 3) for x, z in ((88, 92), (63.4, 59 + 24))]
            [bina(a, x, z, 0) for a, x, z in (('vdBakkal', 25, 73.6), ('vdKasap', 58.4, 74.4 + 13.4), ('vdBerber', 105.6, 75), ('vdCay', 111 - .2, 75), ('vdFirin', 6.6, 74.6), ('vdManav', 148, 72.4), ('vdCay', 47, 112), ('vdKasap', 110, 99.4 + 1.2), ('vdBakkal', 90, 30.4), ('vdBerber', 50.6, 29.8), ('vdCay', 128, 51.4))]
            [(koy('yaSiren', x, z, 0, 1.0, .8, nm='siren%d' % i), DOLU.__setitem__(alan(x - 1.8, z - 1.4, x + 1.8, z + 2.6), True)) for i, (x, z) in enumerate(((24.6, 90.4), (75.6, 110.6), (133.6, 51)))]; DOLU[alan(122, 72, 138, 78)] = True
            for i, (x, z) in enumerate([(88.6, 59.8 - .4), (92.4, 59.4)]): koy('sh_tezgah%d' % (i % 2), x, z, 0, 2.6, 1.6)
        return c, k
    def yesilkoy():
        c = dict(yol=[('a', 4.4, egri([(-26, 70), (0, 70), (24, 72), (48, 70), (70, 74), (92, 84), (96, 104), (94, 124), (95, 136), (96, 162)])), ('t', 3.0, egri([(24, 72), (22, 52), (28, 32), (48, 26), (68, 32), (70, 52), (70, 74)])), ('t', 3.0, egri([(48, 26), (50, 12), (52, -26)])), ('t', 3.0, egri([(48, 70), (46, 92), (54, 110), (74, 114), (94, 110)])), ('t', 3.0, egri([(70, 52), (92, 48), (112, 56), (114, 76), (92, 84)])), ('p', 2.0, egri([(28, 50), (48, 48), (69, 50)])), ('p', 2.0, egri([(22, 92), (46, 92)])), ('p', 2.0, egri([(68, 32), (90, 26), (112, 30), (112, 56)])), ('p', 2.4, egri([(114, 72), (126, 70), (136, 72), (162, 72)]))],
            evler=('adBahce0', 'adBahce1', 'pmEv0', 'pmEv1', 'pmEv2', 'ksBag0', 'ksBag1', 'ksBag2', 'pmEvY'), ev=34, bahce=True, sikc=.25, araag=4.4, pc=.15, yap=('tree_1', 'tree_3', 'tree_5'), tepe=lambda: KEN(6, 1.1, 8), renk=dict(YES, ot=(.285, .395, .150), acik=(.325, .425, .165), koyu=(.245, .345, .135), kuru=(.375, .420, .175)), araba=8, kasa=36, cop=12, kaya_n=10)
        def k():
            for x, z in ((38, 41), (47.4, 41), (56.8, 41), (38, 61.4)): bina('pmSera', x, z, 0, 'x')
            [koy('yaBostan%d' % (i % 3), 44 + (i % 5) * 4.4, 54.6 + (i // 5) * 3.4, 0) for i in range(10)]; koy('yaKorkuluk', 55, 63.6, .2, .4, .4); [koy('yaBostan%d' % ((i + 1) % 3), 84 + (i % 5) * 4.4, 35 + (i // 5) * 3.4, 0) for i in range(10)]; koy('yaKorkuluk', 95, 43.8, -.3, .4, .4); [koy('ksElma%d' % (i % 2), 14 + (i % 3) * 5.2, 98 + (i // 3) * 5.4, i, .7, .7) for i in range(12)]; koy('ksSuKulesi', 78, 60, 0, 3, 3); koy('pmKuyu', 33, 87, 0, 1.8, 1.8); koy('ksCesme', 76, 66.6 + 1, 0, 2.2, 1.5); koy('ksCeviz', 60, 86, 0, 1.4, 1.4); koy('ksCeviz', 103, 68, 1, 1.4, 1.4); koy('ksCeviz', 82, 100, 2, 1.4, 1.4); koy('yaRuzgar', 33, 55.6, 0, 2, 2)
            bina('sh_cami', 62, 67.2 - 2.4, 0, nm='cami'); [bina(a, x, z, 0) for a, x, z in (('vdBakkal', 9, 66), ('vdCay', 15.6, 66), ('vdManav', 77.6, 71.6), ('vdKasap', 63, 109))]
        return c, k
    def karanlik_koru():
        c = dict(yol=[('p', 2.6, egri([(71, 98), (66, 78), (76, 58), (94, 44), (110, 36), (120, 34)])), ('p', 2.4, egri([(-24, 90), (12, 92), (36, 100), (56, 102), (71, 98), (92, 104), (116, 98), (140, 88), (164, 90), (206, 90)])), ('p', 2.4, egri([(71, 98), (76, 122), (66, 144), (74, 164), (76, 206)])), ('p', 2.2, egri([(116, 98), (124, 120), (144, 134), (152, 116), (140, 88)])), ('p', 2.2, egri([(36, 100), (28, 76), (38, 54), (30, 34), (44, 14), (46, -24)])), ('p', 2.0, egri([(38, 54), (56, 52), (74, 60)])), ('p', 2.0, egri([(120, 34), (142, 44), (150, 64), (140, 88)])), ('p', 2.0, egri([(66, 144), (44, 142), (30, 126), (34, 101)]))],
            sikc=.9, araag=2.35, pc=.55, tepe=lambda: np.maximum.reduce([KEN(9, 1.3, 13), np.clip((20 - HP(118, 20)) * .9, 0, 11), np.clip((12 - HP(100, 72)) * .9, 0, 6), np.clip((13 - HP(50, 122)) * .9, 0, 7), np.clip((10 - HP(14, 52)) * .9, 0, 6)]), renk=dict(YES, ot=(.165, .225, .125), acik=(.190, .250, .135), koyu=(.140, .190, .110), kuru=(.215, .230, .135), yam=(.175, .165, .110), pat=(.300, .245, .170)), gol=[(56, 74, 9, 6)], araba=0, tir=0, kasa=12, cop=0, lamba=False, dokuntu=0, bos=[(120, 34, 11)], hurda=16, olu=26)
        def k():
            bina('yaMaden', 120, 28.6, 0, nm='maden'); [koy('clRay', 120, 31.6 + q * 2, PI2) for q in range(6)]; koy('clVagon', 120, 42.4, 1.4, 2, 5); koy('clKomur0', 112.6, 34, 0, 5, 3.8); koy('vdBaraka0', 128.4, 33.6, 0, 4, 2.8, dz=-1.4); koy('vdBaraka2', 131, 41, 0, 4.4, 3, dz=-1.5); koy('clVaril', 125, 37, 0, 1.2, 1.2); koy('clHurda0', 110, 43.6, .3, 4.6, 3.4)
            for i, (x, z) in enumerate(((84, 92), (60, 112), (90, 118), (46, 88), (22, 88), (104, 88), (130, 104), (150, 98), (44, 66), (24, 60), (66, 52), (84, 66), (134, 64), (62, 156), (86, 150), (38, 132), (134, 124))): koy('yaDevAgac%d' % (i % 2), x, z, i * 1.3, 2.6, 2.6)
            n = 0
            for q in range(900):
                x, z = r.uniform(8, N - 8), r.uniform(8, N - 8); i, j = int((z + K) * P), int((x + K) * P)
                if n < 26 and uygun(x, z, .9) and du[i, j] < 7: koy('yaMantar', x, z, r.random() * 6, .8, .8, s=round(r.uniform(.6, 1.15), 2)); n += 1
            [koy('ksMezar', 146 + (i % 2) * 5, 124 + i // 2 * 3.2, 0, 4, 1.8) for i in range(6)]; koy('vdKule', 32, 38, .2, 2.2, 2.2, nm='gozcu'); kamp(152, 70); kamp(24, 104); DOLU[alan(29, 37, 35, 43)] = True
            for i, (x, z) in enumerate(((49, 97), (26.8, 89), (38, 65), (41.6, 48))): koy('yaKameraA', x, z, (0, PI2, -PI2, -PI2)[i], .7, .7, nm='kamera%d' % i); DOLU[alan(x - 2, z - 2, x + 2, z + 2)] = True
        return c, k
    def camlibel():
        c = dict(yol=[('p', 3.0, egri([(54, 51), (52, 70), (58, 90), (74, 100), (92, 94), (98, 74), (90, 54), (72, 46), (54, 51)])), ('p', 2.8, egri([(54, 51), (44, 34), (48, 14), (50, -24)])), ('p', 2.6, egri([(98, 74), (118, 72), (144, 74), (170, 74)])), ('p', 2.6, egri([(74, 100), (72, 120), (74, 144), (74, 170)])), ('p', 2.0, egri([(52, 70), (36, 74), (26, 88), (32, 104), (46, 106), (58, 90)])), ('p', 2.0, egri([(90, 54), (106, 44), (110, 28)]))],
            evler=('yaYayla0', 'yaYayla1'), ev=13, sikc=.85, araag=2.6, pc=1.0, bos=[(74, 73, 24), (40, 90, 14), (106, 36, 10), (50, 46, 12)], tepe=lambda: np.maximum(KEN(13, 1.25, 17), np.clip((9 - HP(112, 100)) * .9, 0, 5)), renk=dict(YES, ot=(.300, .400, .165), acik=(.345, .435, .180), koyu=(.262, .355, .150), kuru=(.405, .430, .200), yam=(.300, .275, .165)), araba=0, tir=0, kasa=16, cop=0, lamba=False, dokuntu=0, gol=[(76, 74, 8, 5)])
        def k():
            bina('yaMaden', 0, 0) if False else None; koy('yaAgil', 38, 92, 0, 0, 0); agil_e(38, 92); koy('yaAgil', 106, 36, 0, 0, 0); agil_e(106, 36); [koy('yaSaman', x, z, x, 1.9, 1.9) for x, z in ((30.6, 94), (45.4, 90.8), (98.6, 37), (62, 60), (88, 84), (90.6, 86.4))]; koy('pmKuyu', 66, 63, 0, 1.8, 1.8); koy('ksCesme', 84.6, 62.4, -.4, 2.2, 1.5)
            for x, z, y, n in ((60, 66, PI2, 5), (86, 66, PI2, 4), (66, 88, 0, 6)): [koy('vdCit', x + (q * 2 if not y else 0), z + (q * 2 if y else 0), y, *((2, .4) if not y else (.4, 2))) for q in range(n)]
            [koy('vdOdun', x, z, 0, 2, .9) for x, z in ((57, 58), (94, 62), (68, 96))]; koy('vdKule', 116, 60, 0, 2.2, 2.2); koy('ksMezar', 28, 62, 0, 4, 1.8); kamp(80, 84)
            for i, (x, z) in enumerate(((75.8, 139), (71.2, 130), (75.0, 121), (69.4, 112.4), (76.2, 104.6), (79.4, 95.4))): ADLAR['fener%d' % i] = [x, z]; kapat(x - .25, z - .25, x + .25, z + .25); DOLU[alan(x - 1.2, z - 1, x + 1.4, z + 1.8)] = True
            DOLU[alan(74, 79, 90, 91)] = True; DOLU[alan(108, 59, 114, 66)] = True; kapat(111, 61.6, 111.8, 62.4)
        return c, k
    def yaban_tepe():
        c = dict(yol=[('p', 2.8, egri([(51, 25), (62, 40), (58, 58), (68, 70), (84, 76), (96, 80)])), ('p', 2.8, egri([(-24, 78), (10, 78), (34, 72), (58, 58)])), ('p', 2.6, egri([(51, 25), (62, 12), (78, 4), (78, -24)])), ('p', 2.6, egri([(84, 76), (88, 98), (78, 118), (80, 138), (80, 180)])), ('p', 2.2, egri([(34, 72), (28, 94), (40, 114), (60, 120), (78, 118)])), ('p', 2.2, egri([(62, 40), (84, 38), (106, 44), (124, 58), (126, 82), (116, 104), (96, 114), (80, 116)]))],
            sikc=.18, araag=4.8, pc=.7, kaya_n=70, tepe=lambda: np.maximum.reduce([KEN(9, 1.3, 13), np.clip((13 - np.abs(HP(94, 80) - 26)) * 1.3, 0, 13), np.clip((13 - HP(44, 96)) * .9, 0, 7), np.clip((9 - HP(30, 44)) * .9, 0, 6), np.clip((9 - HP(128, 28)) * .9, 0, 6)]), renk=dict(YES, ot=(.330, .330, .190), acik=(.365, .355, .205), koyu=(.290, .295, .170), kuru=(.420, .385, .235), yam=(.335, .300, .220), pat=(.470, .400, .290)), bos=[(95, 80, 15), (94, 104, 5), (121, 106, 12), (71, 35, 3), (91, 43, 3), (113, 47, 3), (127, 64, 3), (125, 84, 3)], araba=3, tir=0, kasa=16, cop=2, lamba=False, dokuntu=0, hurda=22, kayacok=1)
        def k():
            koy('yaAnten', 98, 76, .3, 3.8, 3.8, nm='anten'); bina('yaVerici', 87, 74.4, 0, nm='verici'); [koy('hpTel', 84 + q * 2, 88.6, 0, 2, .3) for q in range(4)]; [koy('hpTel', 97 + q * 2, 88.6, 0, 2, .3) for q in range(5)]; koy('clTank', 104, 84, 0, 4.6, 4.6); koy('clVaril', 93, 72, 0, 1.2, 1.2); koy('hpNizam', 0, 0) if False else None; koy('vdBaraka2', 86, 85.4, 0, 4.4, 3, dz=-1.5); koy('vdHurda', 64, 100, .4, 3.6, 1.4); koy('vdKule', 112, 52, 0, 2.2, 2.2); koy('yaIn', 121, 99, 0, 7, 4.6, dz=-2.3, nm='in'); kamp(66, 30); kamp(44, 118); koy('ksPilon', 74, 92, .2, 3.8, 2.4); koy('ksPilon', 60, 106, .2, 3.8, 2.4)
            [ADLAR.__setitem__('iz%d' % i, q) for i, q in enumerate(([71.0, 35.4], [90.6, 43.0], [113.4, 47.0], [127.0, 63.6], [124.6, 84.0]))]; [DOLU.__setitem__(alan(x - 2.4, z - 1.2, x + 2.4, z + 5), True) for x, z in ((71, 35.4), (90.6, 43), (113.4, 47), (127, 63.6), (124.6, 84))]
            DOLU[alan(60, 29, 66, 35)] = True; DOLU[alan(112, 99, 130, 116)] = True; [koy('vdKaya%d' % (i % 3), x, z, i, 2.2, 2.0) for i, (x, z) in enumerate(((113.4, 104.6), (128.6, 105), (115.6, 113.4), (126.6, 113.6), (121, 109.6)))]
        return c, k
    def degirmendere():
        DE = egri([(64, -26), (66, 0), (72, 20), (66, 40), (74, 58), (86, 72), (82, 92), (70, 108), (74, 128), (88, 144), (90, 172), (92, 198)])
        AR_ = egri([(70, 1), (65.4, 3), (62.2, 8), (62.2, 14), (62.2, 24), (62.2, 32), (64.4, 38), (69, 44)]); c = dict(su=[(DE, 3.4), (AR_, 1.1)], kopru=[(69, 53.8, 80, 57.8), (66, 112.8, 77, 116.8)], yol=[('a', 4.2, egri([(198, 46), (172, 46), (143, 48), (118, 52), (96, 55), (84, 55.8)])), ('a', 4.2, egri([(84, 55.8), (66, 55.8), (48, 58), (26, 62), (0, 62), (-26, 62)])), ('t', 3.0, egri([(118, 52), (116, 72), (108, 92), (98, 106), (82, 114.8), (62, 114.8), (48, 108), (40, 90), (42, 70), (48, 58)])), ('t', 2.8, egri([(48, 58), (46, 38), (34, 24), (30, 0), (30, -24)])), ('p', 2.2, egri([(62, 114.8), (56, 132), (60, 152), (58, 172), (58, 198)])), ('p', 2.2, egri([(108, 92), (128, 96), (144, 84), (143, 48)])), ('p', 2.2, egri([(98, 106), (108, 124), (126, 134), (144, 126), (128, 96)])), ('p', 2.0, egri([(118, 52), (108, 34), (92, 26), (84, 28)])), ('p', 2.2, egri([(46, 38), (52, 36.4), (57.4, 33.4)])), ('p', 1.8, egri([(52, 36), (53, 27), (54.6, 18), (59.4, 10.6)]))],
            evler=('pmEv0', 'pmEv1', 'pmEv2', 'ksBag0', 'ksBag1', 'ksBag2', 'vdEv1', 'pmEvY'), ev=26, bahce=True, sikc=.45, araag=3.2, pc=.35, tepe=lambda: np.maximum(KEN(8, 1.2, 11), np.maximum(np.clip((12 - HP(22, 126)) * .9, 0, 7), np.clip((13 - HP(142, 22)) * .9, 0, 7))), renk=dict(YES, ot=(.262, .372, .160), acik=(.295, .400, .172), koyu=(.228, .325, .142)), kasa=26, bos=[(92, 24, 8), (100, 80, 7)])
        def k():
            koy('yaTasKopru', 74.4, 55.8, .0, s=1.5); kopru_e(74.4, 55.8, 1.5); koy('yaTasKopru', 71.6, 114.8, 0, s=1.4); kopru_e(71.6, 114.8, 1.4); bina('yaSuDeg', 77.4 + .4, 34.6 + 1.4, 0, nm='degirmen') if False else None; bina('yaSuDeg', 58.1, 30, 0, nm='degirmen'); kapat(62.4, 27, 62.9, 28); kapat(60.4, 10, 61, 11); kapat(63.4, 10, 64, 11); koy('yaKapak', 62.2, 10.5, nm='kapak'); koy('yaKol', 60.2, 30.6, 0, .6, .5, nm='kol'); koy('yaUn', 55.9, 31.0, 0, 1.6, .9); koy('vdOdun', 55.2, 27.4, PI2, .9, 2); DOLU[alan(50, 24, 66, 39)] = True; DOLU[alan(56, 8, 66, 16)] = True; [ADLAR.__setitem__('kanat%d' % i, q) for i, q in enumerate(([78.6, 66.0], [80.2, 96.4], [73.2, 124.4]))]; bina('yaSuDeg', 91.8 - 18.4, 84.6, 0, nm='degirmen2') if False else None; koy('yaSaman', 122, 76, 0, 1.9, 1.9); koy('yaSaman', 125, 78.4, 1, 1.9, 1.9)
            [koy('ksKavak%d' % (i % 2), x, z, i, .6, .6) for i, (x, z) in enumerate(((78, 18), (59, 42), (82, 46), (66, 64), (94, 68), (92, 80), (74, 78), (72, 94), (90, 96), (62, 104), (82, 124), (66, 134), (96, 148), (80, 150), (58, 14)))]; [koy('yaBostan%d' % (i % 3), 128 + (i % 3) * 4.4, 62 + (i // 3) * 3.4, 0) for i in range(9)]; koy('yaKorkuluk', 126, 70.4 + 1.6, 0, .4, .4); koy('pmKuyu', 54, 74, 0, 1.8, 1.8); koy('ksCesme', 110, 60, 0, 2.2, 1.5); kamp(128, 114); bina('sh_cami', 104, 50.4, 0, nm='cami')
            [bina(a, x, z, 0) for a, x, z in (('vdBakkal', 56, 53.8), ('vdCay', 36, 57), ('vdBerber', 126, 47.4 + .0))]
        return c, k
    def sarikaya():
        c = dict(yol=[('a', 4.4, egri([(-26, 72), (0, 72), (26, 74), (52, 70), (78, 74), (104, 72), (128, 76), (146, 74), (172, 74)])), ('p', 3.0, egri([(79, 102), (78, 88), (78, 74)])), ('p', 3.0, egri([(52, 70), (50, 52), (58, 38), (78, 34), (96, 40), (102, 56), (104, 72)])), ('p', 2.6, egri([(78, 34), (76, 16), (78, -24)])), ('p', 2.6, egri([(79, 102), (62, 108), (42, 104), (28, 92), (26, 74)])), ('p', 2.6, egri([(79, 102), (98, 106), (116, 98), (126, 76)])), ('p', 2.4, egri([(79, 102), (80, 124), (76, 146), (76, 170)])), ('p', 2.2, egri([(50, 52), (32, 46), (22, 32)])), ('p', 2.2, egri([(102, 56), (122, 46), (126, 28)]))],
            evler=('yaKerpic0', 'yaKerpic1', 'yaKerpic2'), ev=27, evtut=('p', 'a'), sikc=.05, araag=8, pc=.0, yap=('tree_3', 'tree_5'), tepe=lambda: np.maximum(KEN(7, 1.2, 9), np.maximum(np.clip((9 - HP(20, 116)) * .9, 0, 6), np.clip((10 - HP(116, 124)) * .9, 0, 6))), kaya='peri', renk=dict(ot=(.520, .430, .235), acik=(.560, .470, .265), koyu=(.465, .385, .210), kuru=(.600, .510, .310), yam=(.500, .400, .230), kum=(.60, .53, .37), pat=(.620, .520, .345)), araba=6, tir=1, kasa=24, cop=5, kaya_n=26, ot=1500, olu=18, tepe_renk='sari')
        def k():
            for i, (x, z) in enumerate(((18, 58), (24, 24), (36, 22), (30, 34), (120, 22), (130, 34), (112, 34), (134, 48), (18, 100), (34, 118), (48, 122), (100, 124), (128, 104), (132, 94), (62, 20), (96, 20), (12, 40), (60, 124), (90, 90), (64, 92))): koy('yaPeri%d' % (i % 3), x, z, i, 2.6, 2.0, s=[1.0, 1.25, .9][i % 3])
            koy('yaRuzgarA', 66, 58, 0, 2.4, 2.4, nm='yel'); kapat(67.2, 57, 69.6, 59.4); [(koy('yaKiler0', x, z, 0, nm='tas%d' % i), DOLU.__setitem__(alan(x - 1.6, z - 1.6, x + 1.6, z + 1.6), True)) for i, (x, z) in enumerate(((66, 44.6), (84, 60.4), (62.4, 79.6), (47.6, 60)))]; DOLU[alan(36, 62, 41, 68)] = True; DOLU[alan(59, 54, 74, 69.4)] = True; [(ADLAR.__setitem__('koyun%d' % i, q), DOLU.__setitem__(alan(q[0] - 1.5, q[1] - 1.5, q[0] + 1.5, q[1] + 1.5), True)) for i, q in enumerate(([26, 30], [58, 23.6], [98, 25], [45, 118.6], [104, 100]))]; koy('yaRuzgar', 114, 88, .4, 2, 2); koy('pmKuyu', 78, 54, 0, 1.8, 1.8); [koy('yaSaman', x, z, x, 1.9, 1.9) for x, z in ((70, 48), (90, 56), (38, 84), (106, 88), (44, 94))]; koy('yaAgil', 34, 100 - 38, 0); agil_e(34, 62); koy('vdHurda', 114, 60, .5, 3.6, 1.4); koy('ksMezar', 60, 100, 0, 4, 1.8); koy('ksMezar', 60, 96.6, 0, 4, 1.8); kamp(88, 116); bina('vdBakkal', 15, 69, 0); bina('vdCay', 90, 69.4, 0)
        return c, k
    def sarnic():
        c = dict(yol=[('t', 3.8, egri([(77, 190), (77, 164), (78, 140), (80, 118), (80, 96), (80, 88)])), ('t', 3.2, egri([(80, 100), (58, 96), (48, 78), (56, 58), (80, 50), (104, 58), (112, 78), (102, 96), (80, 100)])), ('p', 2.4, egri([(48, 78), (28, 76), (0, 78), (-24, 78)])), ('p', 2.4, egri([(80, 50), (82, 32), (80, 14), (82, 0), (82, -24)])), ('p', 2.2, egri([(112, 78), (132, 84), (142, 104), (128, 122), (104, 126), (79, 128)])), ('p', 2.2, egri([(28, 76), (22, 100), (34, 122), (56, 130), (78, 132)])), ('p', 2.0, egri([(82, 32), (108, 28), (130, 40), (132, 62), (132, 84)]))],
            mey=[(66, 60, 94, 90, 'n')], sikc=.4, araag=3.4, pc=.5, tepe=lambda: np.maximum.reduce([KEN(9, 1.2, 12), np.clip((10 - HP(34, 54)) * .9, 0, 6), np.clip((9 - HP(120, 106)) * .9, 0, 6)]), renk=dict(YES, ot=(.300, .350, .175), acik=(.340, .385, .190), koyu=(.260, .305, .155), kuru=(.415, .400, .235)), araba=0, tir=0, kasa=14, cop=0, lamba=False, dokuntu=0, kaya_n=18)
        def k():
            koy('yaSarnic', 80, 80.6, 0, 0, 0, nm='sarnic'); [kapat(*q) for q in ((73.2, 70.8, 86.8, 71.6), (73.2, 70.8, 74, 81.4), (86, 70.8, 86.8, 81.4), (73.2, 80.6, 78.4, 81.4), (81.6, 80.6, 86.8, 81.4), (74, 71.6, 86, 80))]; DOLU[alan(72, 70, 88, 84)] = True
            for i in range(9):
                for s in (-1, 1): z = 93 + i * 5; x = 80 - max(0, (z - 118) * .1) + s * 3.4; koy('yaSutun%d' % ((0, 1, 0, 2, 0, 1, 1, 0, 2, 0, 0, 1, 2, 0, 1, 0, 0, 2)[i * 2 + (s > 0)]), x, z, i * 1.3 * s, 1.2, 1.2)
            for i, x in enumerate((18, 28, 38, 60, 98, 108, 128)): koy('yaKemer', x, 41 + math.sin(x) * .4, 0, 9, 1.4) if 14 < x < 150 else None
            for x, z, n in ((66, 62, 0), (94, 62, 1), (66, 88, 2), (94, 88, 0), (62, 76, 1), (98, 76, 0), (58, 108, 2), (100, 108, 1), (70, 46, 0), (92, 46, 0)): koy('yaSutun%d' % n, x, z, x, 1.2, 1.2)
            [(koy('yaTablet%d' % i, x - 1.7, z, 0, 1.2, .5), koy('yaVana', x, z, 0, 1.0, .7, nm='vana%d' % i), DOLU.__setitem__(alan(x - 3, z - 1, x + 1.4, z + 3), True)) for i, (x, z) in enumerate(((44, 66), (118.6, 90), (83.6, 44.4), (62, 112)))]; [koy('yaLahit', x, z, y, 2, 1.2) for x, z, y in ((60, 66, 0), (99, 68, .3), (56, 88, .1), (104, 88, -.2), (40, 72, 0), (118, 72, .4), (90, 104, .1))]; [koy('pmServi%d' % (i % 2), x, z, i, .6, .6) for i, (x, z) in enumerate(((72, 98), (88, 98), (72, 112), (88, 112), (70, 126), (86, 128), (64, 56), (96, 56), (44, 88), (116, 90)))]; koy('vdCadir1', 100, 132, 0, 3, 3.2); kamp(104, 134); koy('vdCadir2', 28, 88, 0, 3, 3.2)
        return c, k


c, YERLES = getattr(PLAN, B)(); C_ = dict(G_); C_.update(c); c = C_
# --- su, yollar, meydan
NS = [(p, w) for p, w in c['su']]; su = np.zeros((S, S), bool)
for p, w in NS:
    q = sik(p, .5)
    su |= ras(lambda d: [d.ellipse([*T([(x - e, z - e)])[0], *T([(x + e, z + e)])[0]], fill=1) for i, (x, z) in enumerate(q) for e in (w + .5 * math.sin(i * .11) + .3 * math.sin(i * .37),)])
for x, z, rx, rz in c['gol']: su |= ((gx - x) / rx) ** 2 + ((gy - z) / rz) ** 2 < 1 + (gur - .5) * .9
YOL = c['yol']; plz = np.zeros((S, S), bool)
for q in c['mey']: plz |= D_(*q[:4])
kop = np.zeros((S, S), bool)
for q in c.get('kopru', []): kop |= D_(*q)
su0 = su.copy(); su &= ~kop; dsu = edt(~su0) / P if su0.any() else np.full((S, S), 99.0); kiyi = (dsu < .8 + 2.2 * gur) & ~su0
asf = ras(cizgi([(p, w) for t, w, p in YOL if t == 'a'])) & ~plz; tas = ras(cizgi([(p, w) for t, w, p in YOL if t == 't'])) & ~plz & ~asf; pat = ras(cizgi([(p, w) for t, w, p in YOL if t == 'p'])) & ~(asf | tas | plz)
if B == 'kurt_deresi': asf &= ~D_(77, 50, 87.4, 63)
yolm = (asf | tas | pat) & ~su; du = edt(~yolm) / P
E = np.zeros((R2, R2), np.uint8); DOLU = su0.copy()
def alan(x0, y0, x1, y1): return slice(max(0, int((y0 + K) * P)), max(0, int((y1 + K) * P))), slice(max(0, int((x0 + K) * P)), max(0, int((x1 + K) * P)))
def kapat(x0, z0, x1, z1, d=1): E[max(0, round(z0 * 2)):max(0, round(z1 * 2)), max(0, round(x0 * 2)):max(0, round(x1 * 2))] = d
def dik(ad, x, z, yon): w, d = OL[ad][:2]; return [(x - w / 2, z - d, x + w / 2, z), (x - d, z - w / 2, x, z + w / 2), 0, (x, z - w / 2, x + d, z + w / 2)][yon]
def bina(ad, x, z, yon=0, nm=None, zorla=True, pay=.4):
    x0, z0, x1, z1 = dik(ad, x, z, yon); a = alan(x0 - pay, z0 - pay, x1 + pay, z1 + pay)
    if not zorla and (yolm[a].any() or DOLU[a].any() or plz[a].any() or min(x0, z0) < 5 or max(x1, z1) > N - 5 or dsu[a].min() < 2 or HAM_[a].max() > 1.2): return False
    if zorla and yon == 0:      # yola taşıyorsa yolun kıyısına, uzaksa yola yaklaştır
        for q in range(24):
            if not (yolm[alan(x0 - .2, z0, x1 + .2, z1 + .4)].any() or DOLU[alan(x0 + .3, z0 + .3, x1 - .3, z1 - .3)].any()): break
            z = round(z - .4, 2); x0, z0, x1, z1 = dik(ad, x, z, yon)
    if zorla and (DOLU[alan(x0 + .3, z0 + .3, x1 - .3, z1 - .3)].any() or yolm[alan(x0, z0, x1, z1)].any()): print('CAKISMA', ad, x, z)
    DOLU[alan(x0, z0, x1, z1)] = True; kapat(x0 + .1, z0 + .1, x1 - .1, z1 - .1); BIN.append([ad, x, z, yon]); YER.append([ad, round(x, 2), round(z, 2), round(yon * PI2, 4), 1.0]); nm and nm != 'x' and ADLAR.__setitem__(nm, [round(x, 2), round(z, 2)])
    on = 2.6 if ad == 'yaBelediye' else 1.0 if ad.startswith(('yaKutukEv', 'yaYayla')) and 0 else 0
    if on: kapat(x - 2.6, z, x + 2.6, z + on)
    ux, uz = [(0, 1), (1, 0), 0, (-1, 0)][yon]; cx, cz = x + ux * (1.4 + on), z + uz * (1.4 + on); DOLU[alan(cx - 1.8, cz - 1.8, cx + 1.8, cz + 1.8)] = True; return True
def koy(ad, x, z, yaw=0.0, w=0, d=0, s=1.0, nm=None, dz=0.0):
    YER.append([ad, round(x, 2), round(z, 2), round(yaw, 3), s]); nm and ADLAR.__setitem__(nm, [round(x, 2), round(z, 2)])
    if w: w, d = max(w, .56), max(d, .56); kapat(x - w / 2, z + dz - d / 2, x + w / 2, z + dz + d / 2); DOLU[alan(x - w / 2, z + dz - d / 2, x + w / 2, z + dz + d / 2)] = True
def iskele(ad, x, z, yaw, w, d): koy(ad, x, z, yaw); a = alan(x - w / 2, z - d / 2, x + w / 2, z + d / 2); su[a] = False; DOLU[a] = True
def kopru_e(x, z, s): [kapat(x - 3.4 * s, z + a * s, x + 3.4 * s, z + a * s + .5) for a in (-1.95, 1.62)]
def agil_e(x, z): [kapat(x + a, z + b, x + e, z + f) for a, b, e, f in ((-3.4, -4.6, 3.4, -4.1), (-3.4, -4.6, -3, 0), (3, -4.6, 3.4, 0), (-3.4, -.5, -1, 0), (1, -.5, 3.4, 0), (1, -1.8, 2.6, -1.2))]; DOLU[alan(x - 4, z - 5, x + 4, z + 2)] = True
def uygun(x, z, w=.6): a = alan(x - w, z - w, x + w, z + w); return not (yolm[a].any() or DOLU[a].any() or plz[a].any())
def kamp(x, z):
    """terk edilmiş kamp: ateş, kütükler, çadır, sandık"""
    ATES.append([round(x, 2), round(z, 2), .12]); koy('fire', x, z, 0, .8, .8); [koy('vdKutuk', x + math.cos(q) * 1.8, z + math.sin(q) * 1.7, PI2 - q, .9, .6) for q in (.4, 2.6, 5.0)]; koy('vdCadir%d' % r.randrange(3), x - 3.6, z - 2.4, r.uniform(-.2, .2), 3.0, 3.2); DOLU[alan(x - 3, z - 3, x + 3, z + 3)] = True
HAM_ = np.clip(c['tepe'](), 0, 30); HAM_ = np.where(plz, 0, HAM_)
for a, b, e in c['bos'] + [(BAS[0], BAS[1], 7), (GOL[0], GOL[1], 5)]: HAM_ = np.minimum(HAM_, np.maximum(np.hypot(gx - a, gy - b) - e, 0) * 1.1)
HAM_ = np.minimum(HAM_, np.maximum(0, (du - 1.5) * 1.1)); DOLU[alan(GOL[0] - 3.6, GOL[1] - 2.6, GOL[0] + 3.6, GOL[1] + 2.6)] = True; golc = lambda x, z: ((x - GOL[0]) / 3) ** 2 + ((z - GOL[1]) / 2.1) ** 2 < 1
for j in range(R2):
    if abs(j / 2 - GOL[1]) < 3:
        for i in range(R2):
            if golc(i / 2 + .25, j / 2 + .25): E[j, i] = 1
DOLU[alan(BAS[0] - 2.5, BAS[1] - 2.5, BAS[0] + 2.5, BAS[1] + 2.5)] = True; YERLES()
# --- evler
if c['ev']:
    tut = c.get('evtut', ('a', 't')); x0_, z0_, x1_, z1_ = c.get('evb', (4, 4, N - 4, N - 4)); nok = [(q, w) for t, w, p in YOL if t in tut or B in ('camlibel',) for q in sik(p, 1.0) if x0_ < q[0] < x1_ and z0_ < q[1] < z1_]; r.shuffle(nok); ev = 0; sir = 0
    if B == 'camlibel': nok = [q for q in nok if math.dist(q[0], (74, 74)) < 44]
    for tur in range(3):
        for (x, z), w in nok:
            if ev >= c['ev']: break
            for yon in (0, 1, 3):
                ad = c['evler'][(sir + tur) % len(c['evler'])]; g = w / 2 + 1.0 + r.random() * 1.4; X, Z = [(x, z - g), (x - g, z), 0, (x + g, z)][yon]
                if bina(ad, X, Z, yon, 'x', False, ((1.6, 1.2, .8) if c.get('bahce') or B in ('sisli_koru', 'camlibel', 'sarikaya') else (.8, .5, .3))[tur]):
                    ev += 1; sir += 1
                    if c.get('bahce') and r.random() < .7:      # yanında bostan
                        a, b_, e, f = dik(ad, X, Z, yon)
                        for bx, bz in ((e + 2.6, (b_ + f) / 2), (a - 2.6, (b_ + f) / 2), ((a + e) / 2, b_ - 2)):
                            if uygun(bx, bz, 1.9) and dsu[int((bz + K) * P), int((bx + K) * P)] > 2: koy('yaBostan%d' % r.randrange(3), bx, bz, 0); DOLU[alan(bx - 2, bz - 1.3, bx + 2, bz + 1.3)] = True; break
                    break
    print('ev', ev)
# --- yükselti
bd = edt(~DOLU) / P; H = np.minimum(HAM_, np.maximum(0, (bd - 1.3) * 1.1)); H = np.where(su0 | (dsu < .9), 0, H) + (gur - .5) * 4 * (HAM_ > 2); H = np.minimum(H, np.maximum(0, (du - 1.5) * 1.1)); H = np.minimum(H, np.maximum(0, (bd - 1.3) * 1.1)); H = np.minimum(H, np.maximum(0, (dsu - .9) * 1.6))
HD = np.zeros((N + 2 * KD, N + 2 * KD))
for j in range(N + 2 * KD):
    for i in range(N + 2 * KD): b = H[(j + K - KD) * P + 2, (i + K - KD) * P + 2]; HD[j, i] = max(0, math.floor(b / .5) * .5 if b < 2.5 else math.floor(b / 1.5) * 1.5 + .5)
H1 = HD[KD:KD + N, KD:KD + N]
for j, i in np.argwhere(H1 > 0): E[j * 2:j * 2 + 2, i * 2:i * 2 + 2] = 1
# --- ağaç ve kayalar
NOK = {}
def arali(x, z, a): k = (int(x // 5), int(z // 5)); return not any(math.dist((x, z), q) < a for u in (-1, 0, 1) for w in (-1, 0, 1) for q in NOK.get((k[0] + u, k[1] + w), ()))
def ekle(x, z): NOK.setdefault((int(x // 5), int(z // 5)), []).append((x, z))
bosl = np.min([np.hypot(gx - a, gy - b) - e for a, b, e in c['bos']], 0) if c['bos'] else np.full((S, S), 99.0)
for _ in range(26000):
    x, z = r.uniform(-15, N + 15), r.uniform(-16, N + 12); i, j = int((z + K) * P), int((x + K) * P); ic = 1.5 < x < N - 1.5 and 1.5 < z < N - 1.5
    if yolm[i, j] or du[i, j] < 1.4 or dsu[i, j] < 1.4 or plz[i, j] or bd[i, j] < 1.2: continue
    h = HD[int(z + KD), int(x + KD)]
    if h <= 0 and ic and (bosl[i, j] < 1 or r.random() > c['sikc'] * (1.5 if gr3[i, j] > .5 else .6) or len(NODES) > 900): continue
    if not arali(x, z, c['araag'] if h <= 0 and ic else (2.1 if h <= 5 and ic else 2.6 if ic else 3.1) * (1.0 if c['sikc'] > .1 else 3.0) * (1.35 if c.get('kayacok') else 1)): continue
    if h > 0 and len(YUK) > 820: continue
    ekle(x, z); q = [round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.95, 1.45), 2)]; ad = r.choice(c['cam'] if r.random() < c['pc'] else c['yap'])
    if h > 0 or not ic: YUK.append([ad] + q + [float(h)])
    else: NODES.append(['tree', ad] + q + [6]); kapat(x - .25, z - .25, x + .25, z + .25)
for _ in range(2600):
    x, z = r.uniform(-12, N + 12), r.uniform(-14, N - 2); h = HD[int(z + KD), int(x + KD)]; i, j = int((z + K) * P), int((x + K) * P)
    if h > 1.0 and arali(x, z, 1.7) and r.random() < (.6 if gr3[i, j] > .5 or c.get('kayacok') else .12) and len(YUK) < 1050: ekle(x, z); YUK.append(['yaPeri%d' % r.randrange(3) if c['kaya'] == 'peri' else 'vdKaya%d' % r.choice((0, 1, 3, 1, 3, 2) if c.get('kayacok') else (1, 3, 1, 3, 0)), round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.5, .9) if c['kaya'] == 'peri' else r.uniform(.6, 1.1), 2), float(h - .2)])
if su0.any():
    kk = np.argwhere((dsu > .2) & (dsu < 1.0) & (du > 3) & ~kop); say = 0
    for t in range(900):
        i, j = kk[r.randrange(len(kk))]; x, z = j / P - K, i / P - K
        if say < 70 and 2 < x < N - 2 and 2 < z < N - 2 and arali(x, z, 2.6) and not DOLU[i, j] and math.dist((x, z), BAS) > 5: ekle(x, z); n = r.choice((1, 3, 3, 1)); koy('vdKaya%d' % n, x, z, r.random() * 6.28, .9, .8, s=round(r.uniform(.45, .8), 2)); say += 1
for _ in range(1200):      # evlerin çevresi: çit, odun, sandalye
    if not c['ev']: break
    x, z = r.uniform(6, N - 6), r.uniform(6, N - 6); i, j = int((z + K) * P), int((x + K) * P)
    if 1.2 < du[i, j] < 6 and uygun(x, z, 1.2) and H1[int(z), int(x)] == 0 and dsu[i, j] > 2 and r.random() < .10 and any(math.dist((x, z), q[1:3]) < 9 for q in BIN): ad, w, d = r.choice({'belediye': (('adKonteyner', 1.6, 1), ('adBank', 1.3, .5), ('adBisiklet', 1.4, .5), ('pmCamasir', 3.8, .3)), 'sarikaya': (('vdOdun', 2, .9), ('ksTasDuvar', 2, .5), ('ksTasDuvar', 2, .5))}.get(B, (('vdCit', 2, .4), ('vdCit', 2, .4), ('vdOdun', 2, .9), ('adBank', 1.3, .5), ('pmCamasir', 3.8, .3)))); koy(ad, x, z, 0, w, d)
# --- lambalar
son = []
if c['lamba']:
    for t, w, p in YOL:
        for x, z in sik(p, 1.0):
            for s in (-1, 1):
                X, Z = x, z + s * (w / 2 + .5)
                for X, Z in ((x, z + s * (w / 2 + .5)), (x + s * (w / 2 + .5), z)):
                    if t != 'p' and 3 < X < N - 3 and 3 < Z < N - 3 and uygun(X, Z, .2) and dsu[int((Z + K) * P), int((X + K) * P)] > 1 and all(math.dist((X, Z), q) > 12.5 for q in son): son.append((X, Z)); LAM.append([round(X, 2), round(Z, 2), 0.0, 4, r.choice((0, 0, 1, 2, 2))]); DOLU[alan(X - .3, Z - .3, X + .3, Z + .3)] = True; break
# --- arabalar ve tırlar
AR, TR = [], []; aday = [(q, a) for t, w, p in YOL if t == 'a' for s in [sik(p, 1.0)] for q, a in [((x + (1.1 if i % 2 else -1.1) * math.cos(math.atan2(s[i + 1][0] - x, s[i + 1][1] - z)), z - (1.1 if i % 2 else -1.1) * math.sin(math.atan2(s[i + 1][0] - x, s[i + 1][1] - z))), math.atan2(s[i + 1][0] - x, s[i + 1][1] - z)) for i, (x, z) in enumerate(s[:-1])] if 7 < q[0] < N - 7 and 7 < q[1] < N - 7]; r.shuffle(aday)
KR_ = [[.42, .35, .23], [.25, .33, .40], [.48, .23, .18], [.33, .38, .30], [.54, .51, .44], [.30, .34, .42], [.5, .45, .3]]
for (x, z), a in aday:
    if su0[int((z + K) * P), int((x + K) * P)] or dsu[int((z + K) * P), int((x + K) * P)] < 6 or kop[int((z + K) * P), int((x + K) * P)] or math.dist((x, z), BAS) < 7 or any(math.dist((x, z), q[1:3]) < 5 for q in YER if q[0].startswith(('sh_', 'yaCok'))): continue
    if len(TR) < c['tir'] and all(math.dist((x, z), q[:2]) > 26 for q in TR) and all(math.dist((x, z), q[:2]) > 9 for q in AR): TR.append([round(x, 2), round(z, 2), round(a + r.uniform(-.05, .05), 2), r.randrange(99999)]); continue
    if len(AR) < c['araba'] and all(math.dist((x, z), q[:2]) > 9 for q in AR) and all(math.dist((x, z), q[:2]) > 10 for q in TR): AR.append([round(x, 2), round(z, 2), round(a + r.choice((0, 0, math.pi)) + r.uniform(-.2, .2), 2), r.choice((0, 0, 0, 1, 2)), r.randrange(999), r.choice(KR_)])
def sgn(x, z, a, l, w):
    for q in np.arange(-l, l, .4): xx, zz = x + math.sin(a) * q, z + math.cos(a) * q; kapat(xx - w, zz - w, xx + w, zz + w)
[sgn(q[0], q[1], q[2], 1.4, .6) for q in AR]; [sgn(q[0], q[1], q[2], 4.4, .8) for q in TR]
# --- zemin
R = c['renk']; C = np.zeros((S, S, 3)); C[:] = R['ot']; C[gur > .52] = R['acik']; C[gr2 > .66] = R['koyu']; C[(gr3 > .6) & (gr2 > .52)] = R['kuru']; C[(HAM_ > .3) & (gr2 > .45)] = R['yam']; C[(bd < 2.6) & (gr2 > .58) & (dsu > 5)] = R['pat']; C[kiyi] = R['kum']; C[kiyi & (gr2 > .55)] = tuple(q * .82 for q in R['kum']); C[kiyi & (gr2 < .33)] = tuple(q * 1.13 for q in R['kum'])
C[pat] = R['pat']; C[pat & (gr2 > .62)] = tuple(q * .87 for q in R['pat']); kld = ras(cizgi([(p, w + (1.6 if t == 'a' else .7)) for t, w, p in YOL if t != 'p'])) & ~plz & ~pat & ~su0
if B == 'kurt_deresi': kld &= ~D_(76.4, 50, 88, 63)
C[kld] = (.42, .41, .375); C[asf] = (.262, .262, .270); C[asf & (gr2 > .66)] = (.225, .225, .232); TT = np.random.default_rng(3).random((400, 400)); jj = np.floor(gy / .75).astype(int); ii = np.floor((gx + (jj % 2) * .37 + 40) / .75).astype(int); C[tas] = (.47, .45, .405) if B != 'sarnic' else (.60, .56, .45); C[tas & (gr2 > .6)] = (.45, .43, .385) if B != 'sarnic' else (.56, .525, .42); C[tas] *= (.97 + .16 * TT[jj % 400, ii % 400])[tas][:, None]
for t, w, p in YOL:
    if t == 'a':
        for x, z in sik(p, 1.0)[::4]: C[(np.hypot(gx - x, gy - z) < .55) & asf] = (.60, .57, .44)
for x0, z0, x1, z1, t in c['mey']:
    m = D_(x0, z0, x1, z1)
    if t == 'm': C[m] = (.50, .475, .43); C[m & (((gx % 2) < .22) | ((gy % 2) < .22))] = (.42, .40, .365); C[m & (gr2 > .7)] = (.40, .42, .31)
    if t == 'p': C[m] = R['acik']; C[m & (np.abs((gx - x0) - (gy - z0)) < 1.1)] = R['pat']; C[m & (np.abs((gx - x0) + (gy - z0) - (x1 - x0)) < 1.1)] = R['pat']
    if t == 'n': C[m] = (.60, .56, .45); C[m & (((gx % 3) < .26) | ((gy % 3) < .26))] = (.50, .465, .37); C[m & (gr2 > .56)] = R['kuru']; C[m & (gr2 > .68)] = R['ot']
ds = edt(su0) / P; der = np.clip(ds / 11 + (gur - .5) * .2, 0, 1); der = np.maximum(der, np.clip(ds / 2.2, 0, .16)); C[su0] = np.stack([np.full((S, S), .02), der, np.ones((S, S))], -1)[su0]; C[su0 & kop] = R['kum']; Image.fromarray((np.clip(C, 0, 1) * 255).astype('u1')).save('%s/varliklar/%s_zemin.png' % (KOK, B))
W = lambda f: '%s/veri/%s' % (KOK, f); ses = {}
def acikla(k0, E):
    A = np.zeros((R2, R2), bool); G = E > 0; G2 = genis(G, np.ones((3, 3))); q = deque([k0]); A[k0] = 1
    while q:
        j, i = q.popleft()
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if 0 <= j + a < R2 and 0 <= i + b < R2 and not A[j + a, i + b] and not G2[j + a, i + b]: A[j + a, i + b] = 1; q.append((j + a, i + b))
    return A
A = acikla((int(BAS[1] * 2), int(BAS[0] * 2)), E); print(B, 'ulasilan', round(A.mean(), 3), 'yer', len(YER), 'agac', len(NODES), 'yuk', len(YUK), 'lamba', len(LAM), 'araba', len(AR), len(TR))
def bosE(x, z, w=.4): return not (E > 0)[max(0, int((z - w) * 2)):int((z + w) * 2) + 1, max(0, int((x - w) * 2)):int((x + w) * 2) + 1].any()
def kuru(x, z): return dsu[int((z + K) * P), int((x + K) * P)] > .8
def yakin(x, z, w=.6, R=8):
    for q in range(0, int((R / .3) ** 2)):
        a, u = q * 2.4, .3 * math.sqrt(q); X, Z = x + math.cos(a) * u, z + math.sin(a) * u
        if 3 < X < N - 3 and 3 < Z < N - 3 and A[int(Z * 2), int(X * 2)] and bosE(X, Z, w) and kuru(X, Z): return round(X, 2), round(Z, 2)
    print('YER YOK', x, z); return x, z
# --- kapılar
def kapi_yer(ad, x, z, yon):
    k = OL[ad][2]
    for on in [.95 + q * .2 for q in range(16)]:
        ux, uz = [(0, 1), (1, 0), 0, (-1, 0)][yon]; ex, ez = x + ux * on + (k if yon == 0 else 0), z + uz * on + (-k if yon == 1 else k if yon == 3 else 0)
        if A[int(ez * 2), int(ex * 2)] and bosE(ex, ez, .3): return [round(ex - ux * .85, 2), round(ez - uz * .85, 2), round(ex, 2), round(ez, 2)]
yuk_ = lambda b: json.load(open('%s/yan_eski/%s_ic.json' % (BD, b))) if os.path.exists('%s/yan_eski/%s_ic.json' % (BD, b)) else []
HAVUZ = yuk_(B) + yuk_('belediye') + yuk_('sisli_koru') + yuk_('yesilkoy'); r2 = random.Random(5); IC = []; kul = set()
def sec(f):
    q = [i for i, b in enumerate(HAVUZ) if i not in kul and f(b)] or [i for i, b in enumerate(HAVUZ) if f(b)]; i = q[0]; kul.add(i); return json.loads(json.dumps(HAVUZ[i]))
SEV = lambda b: b['type'] == 'ev' and not b['nm']; YD = {'vdBakkal': 'Bakkal', 'vdKasap': 'Kasap', 'vdBerber': 'Berber', 'vdCay': 'Çay Ocağı', 'vdFirin': 'Bakkal', 'vdManav': 'Bakkal'}
for ad, x, z, yon in BIN:
    if OL[ad][2] is None: continue
    g = kapi_yer(ad, x, z, yon)
    if not g: print('KAPI YOK', ad, x, z); continue
    f = (lambda b: b['nm'] == YD[ad]) if ad in YD else (lambda b: b['type'] == 'ofis' and not b['nm']) if ad in ('yaBelediye', 'vdHastane', 'yaVerici') else (lambda b: b['type'] == 'depo') if ad == 'yaSuDeg' else (lambda b: b['type'] in ('ev', 'ofis') and not b['nm']) if ad.startswith('ksBlok') else SEV
    b = sec(f); nm = {'vdFirin': 'Fırın', 'vdManav': 'Manav', 'yaBelediye': 'İlçe Belediyesi', 'vdHastane': 'Hastane', 'yaVerici': 'Radyo Vericisi', 'yaSuDeg': 'Su Değirmeni'}.get(ad); b['nm'] = nm or b['nm']; b.update(bi=len(IC), dx=g[0], dz=g[1], ex=g[2], ez=g[3]); IC.append(b); DOLU[alan(g[2] - .9, g[3] - .9, g[2] + .9, g[3] + .9)] = True
if B == 'sisli_koru': b = sec(lambda b: b['nm'] == 'Balıkçı Barınağı'); b.update(bi=len(IC), dx=79.6, dz=88.3, ex=79.6, ez=89.2); IC.append(b)
json.dump(IC, open(W(B + '_ic.json'), 'w'), separators=(',', ':'), ensure_ascii=False)
# --- yağma
YG = json.load(open('%s/yan_eski/%s_yagma.json' % (BD, B))); YL = []; SB = dict(cont=None, once=False, start=False, keep=False)
for q in AR: x, z = yakin(q[0] - math.sin(q[2]) * 1.9, q[1] - math.cos(q[2]) * 1.9, .3, 3); YL.append(dict(kind='car', x=x, z=z, r=2.0, name='Bagaj', **SB))
for q in TR: x, z = yakin(q[0] - math.sin(q[2]) * 5, q[1] - math.cos(q[2]) * 5, .3, 3); YL.append(dict(kind='truck', x=x, z=z, r=1.8, name='Tır', **SB))
for tur, n in (('crate', c['kasa']), ('dumpster', c['cop'])):
    k = 0
    for t in range(9000):
        if k >= n: break
        x, z = r.uniform(6, N - 6), r.uniform(6, N - 6); i, j = int((z + K) * P), int((x + K) * P)
        if A[int(z * 2), int(x * 2)] and bosE(x, z, .8) and uygun(x, z, .7) and dsu[i, j] > 2 and .8 < du[i, j] < (9 if BIN else 14) and all(math.dist((x, z), (p['x'], p['z'])) > (9 if tur == 'crate' else 12) for p in YL) and (tur == 'crate' or any(math.dist((x, z), q[1:3]) < 10 for q in BIN)):
            YL.append(dict(kind=tur, x=round(x, 2), z=round(z, 2), r=1.5, name='Kasa' if tur == 'crate' else 'Çöp Konteyneri', **SB)); koy('adKasa' if tur == 'crate' else 'adKonteyner', x, z, round(r.uniform(-.3, .3), 2), *((.9, .8) if tur == 'crate' else (1.6, 1.0))); k += 1
YG['yerler'] = YL; json.dump(YG, open(W(B + '_yagma.json'), 'w'), separators=(',', ':'), ensure_ascii=False)
# --- toplanacaklar, kaya, hurda
IXY = [[b['ex'], b['ez']] for b in IC] + [[q['x'], q['z']] for q in YL]; PIC = []
def rastgele(f, n=120):
    for t in range(n):
        x, z = r.uniform(4, N - 4), r.uniform(4, N - 4)
        if A[int(z * 2), int(x * 2)] and f(x, z, int((z + K) * P), int((x + K) * P)): return round(x, 2), round(z, 2)
for p in ES['pickups']:
    q = rastgele(lambda x, z, i, j: bosE(x, z, .3) and not yolm[i, j] and not DOLU[i, j] and not plz[i, j] and dsu[i, j] > 1)
    if q and min(q) > 8 and max(q) < N - 8: PIC.append([p[0], p[1], q[0], q[1], p[4], p[5]])
for t, m, n in (('rock', 'rock_0', c['kaya_n'] + 20), ('scrap', 'scrap', c['hurda']), ('dead', 'deadTree', c['olu'])):
    ck = next(q for q in ES['nodes'] if q[0] == t)
    for _ in range(n):
        q = rastgele(lambda x, z, i, j: bosE(x, z, .8) and not plz[i, j] and du[i, j] > 1.4 and not DOLU[i, j] and dsu[i, j] > 1.4 and math.dist((x, z), BAS) > 4 and all(math.dist((x, z), v) > 2.6 for v in IXY))
        if q: NODES.append([t, ck[1], q[0], q[1], round(r.random() * 6, 2), ck[5], ck[6]]); kapat(q[0] - .3, q[1] - .3, q[0] + .3, q[1] + .3)
A2 = acikla((int(BAS[1] * 2), int(BAS[0] * 2)), E)
def acik(ad, x, z, w=1.2):
    if not A2[max(0, int((z - w) * 2)):int((z + w) * 2) + 1, max(0, int((x - w) * 2)):int((x + w) * 2) + 1].any(): print('KAPANDI', ad, x, z)
E[edt(~A2) > 2.3] = 1      # yamaç arasında kalan, hiçbir yerden girilemeyen cepler kapanır
[acik(b['nm'] or 'ev', b['ex'], b['ez'], .4) for b in IC]; [acik(q['name'], q['x'], q['z'], q['r'] - .3) for q in YL]; [acik(*k, v[0], v[1], 6) for k, v in [((a,), v) for a, v in ADLAR.items()]]
kx = B; key = ES['key']; kenar = [('B', 1, None) if key % 4 > 0 else None, ('D', N - 1.5, None) if key % 4 < 3 else None, ('K', None, 1) if key >= 4 else None, ('G', None, N - 1.5) if key < 12 else None]
for q in kenar:
    if q and not (A2[:, int(q[1] * 2)] if q[1] else A2[int(q[2] * 2)]).any(): print('KENAR KAPALI', q[0])
CAL, OT = [], bytearray()
for t in range(c['ot'] + 600):
    x, z = r.uniform(2, N - 2), r.uniform(2, N - 2); i, j = int((z + K) * P), int((x + K) * P)
    if yolm[i, j] or DOLU[i, j] or plz[i, j] or H1[int(z), int(x)] > 0 or dsu[i, j] < .8: continue
    if t < 600: CAL.append([round(x, 2), round(z, 2), round(r.random() * 6.28, 2), round(r.uniform(.75, 1.25), 2), round(r.uniform(.88, 1.06), 2), r.randrange(3)])
    else: OT += int(x * 100).to_bytes(2, 'little') + int(z * 100).to_bytes(2, 'little') + bytes([r.randrange(70, 190), r.randrange(110, 180), r.randrange(3), 0])
json.dump(CAL, open(W('cali/%s.json' % B), 'w'), separators=(',', ':')); open(W('ot/%s.bin' % B), 'wb').write(OT)
DOK = []
for _ in range(c['dokuntu']):
    ad = r.choice(('sh_kagit', 'sh_kagit', 'sh_cop0', 'sh_cop1', 'sh_moloz0', 'sh_moloz1', 'sh_lastik')); q = rastgele(lambda x, z, i, j: du[i, j] < (3 if 'moloz' in ad else 1.4) and bosE(x, z, .5) and dsu[i, j] > 1.5 and (not BIN or any(math.dist((x, z), v[1:3]) < 16 for v in BIN)), 200)
    if q: YER.append([ad, q[0], q[1], round(r.random() * 6.28, 2), round(r.uniform(.88, 1.15), 2)])
for f, v in (('lambalar', LAM), ('susler', {'y': [], 'a': AR, 't': TR})): j = json.load(open(W(f + '.json'))); j[B] = v; json.dump(j, open(W(f + '.json'), 'w'), separators=(',', ':'), ensure_ascii=False)
ZT = np.zeros((N, N), 'u1'); sl = (slice(K * P + 2, (K + N) * P, P),) * 2; ZT[pat[sl]] = 3; ZT[(tas | plz)[sl]] = 2; ZT[asf[sl]] = 1; j = json.load(open(W('zemin.json'))); j[B] = base64.b64encode(zlib.compress(ZT.tobytes(), 9)).decode(); json.dump(j, open(W('zemin.json'), 'w'), separators=(',', ':'))
sl2 = (slice(K * P + 1, (K + N) * P, 2),) * 2; DZ = su[sl2].astype('u1'); d = dict(ES); d.update(nodes=NODES, pickups=PIC, deco=[], signs=[], fires=[], boats=[], kampAtes=ATES, yer=YER, yuk=YUK, adlar=ADLAR, vadi=KD, tatli=1)
if c.get('tepe_renk'): d['sari'] = 1
if c.get('kayacok'): d['kaya'] = 1
json.dump(d, open(W(B + '.json'), 'w'), separators=(',', ':'), ensure_ascii=False, default=float); E.tofile(W(B + '_engel.bin')); DZ.tofile(W(B + '_deniz.bin')); (HD * 2).clip(0, 255).astype('u1').tofile(W(B + '_yukselti.bin'))
json.dump(sorted({q[0] for q in YER} | {q[0] for q in YUK} | ({'yaCark0', 'yaCark1', 'yaKapakK', 'yaKanat', 'yaSedir'} if B == 'degirmendere' else {'yaRuzgarB', 'yaKiler1', 'yaSedir'} if B == 'sarikaya' else {'belediye': {'yaSedir'}, 'kurt_deresi': {'yaCukur'}, 'karanlik_koru': {'yaKameraB'}, 'camlibel': {'yaFener0', 'yaFener1', 'yaSedir', 'yaDurbun'}, 'yaban_tepe': {'yaIz'}}.get(B, set()))), open('/tmp/yan_%s.json' % B, 'w')); print('ic', len(IC), 'yagma', len(YL), 'pick', len(PIC))
