#!/usr/bin/env python3
"""Su altı HUD: pirinç hava saati (hud/manometre.png 52x52) ve ibre çizimi oyunda"""
import math, os
from PIL import Image
n = 52; im = Image.new('RGBA', (n, n)); c = 25.5; AL = ['#3a2810', '#6e4c18', '#a87a28', '#d8aa44', '#f4dc8a']; h = lambda s: tuple(int(s[i:i+2], 16) for i in (1, 3, 5)) + (255,)
for y in range(n):
    for x in range(n):
        d = math.hypot(x - c, y - c); a = math.atan2(y - c, x - c); isi = -math.cos(a - math.radians(-125)) * -1
        if d <= 25.4:
            if d > 24.4: q = '#1a120a'
            elif d > 19.4: q = AL[max(0, min(4, round(2 + 1.7 * isi * (1 if d > 22 else -1))))]
            elif d > 18.4: q = '#1a120a'
            else:
                q = '#d9cfae' if (x + y) % 11 else '#cfc49f'
                if d > 16.6: q = '#c4b88f'
                if isi > .5 and d > 15: q = '#a99d78'
                u = (math.degrees(a) - 135) % 360                                       # 135..405: sağa dolan yay
                if u <= 270 and 12.6 < d < 16.6:
                    q = '#c0432c' if u < 68 else ('#d8a23a' if u < 110 else '#3f8f8a'); q = q if d < 15.6 else '#2a2620' if u % 27 < 3.6 else q
            im.putpixel((x, y), h(q))
for a in range(45, 360, 90):                                                             # vidalar
    x, y = round(c + 22 * math.cos(math.radians(a))), round(c + 22 * math.sin(math.radians(a)))
    for p, q in (((0, 0), '#5a3e14'), ((-1, 0), '#f4dc8a'), ((0, -1), '#f4dc8a'), ((1, 0), '#3a2810'), ((0, 1), '#3a2810')): im.putpixel((x + p[0], y + p[1]), h(q))
im.save(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'varliklar', 'arayuz', 'hud', 'manometre.png'))
