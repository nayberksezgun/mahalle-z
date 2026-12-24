#!/usr/bin/env python3
"""Eldeki oltalar (tahta, demir, çelik) -> varliklar/aletler/*.png + spec.json. tasOlta.png ile aynı duruş: 46x96, ucu üstte."""
import json, os, math
from PIL import Image
K = os.path.dirname(os.path.abspath(__file__)) + '/../varliklar/aletler/'
h = lambda c: tuple(int(c[i:i + 2], 16) for i in (1, 3, 5)) + (255,)
def ciz(ad, kamis, sap, halka, makara, samandira, budak=False):
    im = Image.new('RGBA', (46, 96)); P = im.putpixel
    def px(x, y, c): 0 <= x < 46 and 0 <= y < 96 and P((x, y), h(c))
    ex = lambda y: 1 + (y * 6) // 96 + ((1 if (y // 11) % 3 == 1 else 0) if budak else 0)      # kamışın sol kenarı
    for y in range(80):
        w = 3 if y < 42 else 4; r = kamis
        for i in range(w): px(ex(y) + i, y, r[min(3, i + (1 if (y * 7 + i * 3) % 11 == 0 else 0))])
        if budak and y in (17, 33, 52): px(ex(y) + w, y, r[2]); px(ex(y) + w + 1, y - 1, r[3])
    for y0 in (3, 22, 44, 62):            # misina halkaları
        for i in range(5): px(ex(y0) + i - 1, y0, halka[0 if i < 3 else 1]); px(ex(y0) + i - 1, y0 + 1, halka[1 if i < 3 else 2])
        for i in range(3): px(ex(y0) + 4 + i, y0 - (i == 1), halka[0]); px(ex(y0) + 4 + i, y0 + 1, halka[2])
        px(ex(y0) + 7, y0, halka[1])
    for y in range(4, 66): y % 2 == 0 and px(ex(y) + 6, y, '#d9d2bb')      # misina
    for i, (a, b) in enumerate(((52, samandira[0]), (54, '#e8e0c8'), (56, samandira[0]))): [px(ex(52) + 6 + q, a + j, b) for q in range(3) for j in range(2)]
    for y in range(80, 95):               # sap
        for i in range(6): px(ex(80) - 1 + i, y, sap[min(3, (i + 1) // 2 + (1 if y % 4 == 0 else 0))])
    for y in (64, 65, 78, 79, 94, 95): [px(ex(y) - 1 + i, y, halka[0 if i < 3 else 1 if i < 5 else 2]) for i in range(6)]
    if makara:
        cx, cy, R = 16, 70, makara[4]
        for y in range(-R, R + 1):
            for x in range(-R, R + 1):
                d = math.hypot(x, y)
                if d <= R + .3: px(cx + x, cy + y, makara[3] if d > R - .8 else makara[0] if x + y < -2 else makara[1] if x + y < 3 else makara[2])
        [px(cx + x, cy + y, '#1f2224') for x in (0, 1) for y in (0, 1)]; [px(x, y, halka[1 + (y == 71)]) for x in range(11, 17 - R + 1) for y in (69, 70, 71)]
        for q in range(6): px(cx + R - 1 + q // 3, cy + 2 + q, halka[1]); px(cx + R + q // 3, cy + 2 + q, halka[2])
        [px(cx + R + x, cy + 8 + y, sap[1 + (x > 1)]) for x in range(4) for y in range(3)]
    else:                                 # makarasız: sapa sarılı misina ve ip
        for y in range(66, 78): [px(ex(y) - 1 + i, y, ('#c9b585', '#a8905e', '#7d6840')[(i + y) % 3]) for i in range(6)]
        [px(ex(70) + 5 + i, 70 + i, '#a8905e') for i in range(4)]
    im.save(K + ad + '.png')
G = ('#aeb6ba', '#7d868b', '#4c545a'); A = ('#f0cc62', '#c9982c', '#80591a')
ciz('tahtaOlta', ('#a87a48', '#8a5f36', '#6a4527', '#452c1a'), ('#c49a5c', '#a07a44', '#7c5a30', '#55391f'), ('#c9b585', '#a8905e', '#7d6840'), None, ('#b8302a',), True)
ciz('demirOlta', ('#8f989e', '#6a7379', '#4a5258', '#31383d'), ('#9a968a', '#7c786c', '#5c594f', '#3f3d36'), G, ('#b4bcc0', '#868f94', '#5b6469', '#383f44', 6), ('#b8302a',))
ciz('celikOlta', ('#56616b', '#3c4650', '#2a323a', '#1b2127'), ('#4f8ac4', '#33689e', '#234a78', '#162f50'), A, ('#f0cc62', '#cf9e30', '#96691e', '#5f4212', 7), ('#d8aa2c',))
s = json.load(open(K + 'spec.json'))
for a in ('tahtaOlta', 'demirOlta', 'celikOlta'): s[a] = dict(s['tasOlta'])
json.dump(s, open(K + 'spec.json', 'w'))
