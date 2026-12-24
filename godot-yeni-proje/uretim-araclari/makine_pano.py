"""Fabrika makine panosu sprite'ları (pixel-sprite düzeni: ışık sol üst, koyu dış çizgi) -> varliklar/arayuz/hud/mk_*.png; oyunda 2x"""
import math, os, re
from sprite_kit import Sprite, load_palette, hex_rgba
A = os.path.dirname(os.path.abspath(__file__)); PAL = load_palette(A + '/palet_mahalle_z.json'); [PAL.setdefault(k, k) for k in re.findall('#[0-9a-f]{6}', open(__file__).read())]; C = A + '/../varliklar/arayuz/hud/'
MET, RST, WD, BLD, CRM = (['met%d' % i for i in range(4)], ['rst%d' % i for i in range(4)], ['wd%d' % i for i in range(4)], ['bld0', 'bld1', 'bld2'], ['crm%d' % i for i in range(4)])
h = lambda i, j, s=0: (math.sin(i * 12.9898 + j * 78.233 + s * 37.7) * 43758.5453) % 1
def kaydet(ad, s): s.save(C + ad + '.png'); return s
def pano():
    W, H = 172, 128; s = Sprite(W, H, PAL)
    for y in range(H):
        for x in range(W):
            if (x < 2 or x > W - 3) and (y < 2 or y > H - 3): continue
            k = min(x, y, W - 1 - x, H - 1 - y); c = MET[1]
            if h(x // 6, y // 5) > .80: c = MET[2]
            if h(x // 5, y // 7, 3) > .90 and (y > 78 or x < 24 or x > W - 26): c = RST[1] if h(x // 2, y // 2, 2) > .4 else RST[2]
            if k == 0: c = 'out'
            elif k < 3: c = MET[3] if (x < 3 or y < 3) else MET[0]
            elif k == 3: c = 'out'
            if H - 17 < y < H - 5 and 5 < x < W - 6: c = '#c79a32' if ((x + y) // 7) % 2 else 'out'
            s.set(x, y, c)
    for x, y in ((8, 8), (W - 9, 8), (8, H - 24), (W - 9, H - 24)): s.ellipse(x, y, 2, 2, 'out', True); s.ellipse(x, y, 1, 1, MET[2], True); s.set(x - 1, y - 1, MET[3])
    s.rect(12, 19, W - 24, 62, 'out'); s.rect(13, 20, W - 26, 60, '#17201f')
    for y in range(21, 79, 4): s.rect(14, y, W - 28, 1, '#1c2827')
    s.rect(13, 80, W - 26, 1, MET[3]); return s
def dugme(bas):
    s = Sprite(48, 48, PAL); c = 23.5
    for y in range(48):
        for x in range(48):
            d = math.hypot(x - c, y - c); i = (-(x - c) - (y - c)) / 33
            if d <= 23.4: s.set(x, y, 'out' if d > 22.4 else MET[max(0, min(3, round(1.6 + 1.6 * i)))] if d > 18.4 else 'out')
            dy = 2 if bas else -1; e = math.hypot(x - c, y - c - dy)
            if e <= 16.6: t = i + (.25 if e < 11 else 0) - (.35 if bas else 0); s.set(x, y, '#6e1a14' if t < -.45 else '#96271d' if t < -.05 else '#bf3a2a' if t < .42 else '#dc5a42')
    if not bas: s.line(15, 13, 21, 10, '#f0987f', 2)
    return s
def kadran():
    s = Sprite(72, 72, PAL); c = 35.5
    for y in range(72):
        for x in range(72):
            d = math.hypot(x - c, y - c); i = (-(x - c) - (y - c)) / 50
            if d <= 35.4: s.set(x, y, 'out' if d > 34.2 else MET[max(0, min(3, round(1.6 + 1.7 * i)))] if d > 28.8 else 'out' if d > 27.6 else (CRM[2] if d < 25 or i < .3 else CRM[1]))
    for a in range(0, 271, 27):
        t = math.radians(135 + a); r0 = 21 if a % 54 == 0 else 23; s.line(round(c + math.cos(t) * r0), round(c + math.sin(t) * r0), round(c + math.cos(t) * 26), round(c + math.sin(t) * 26), 'out')
    return s
def vana(r):
    s = Sprite(32, 32, PAL); K = {'kirmizi': ('#6e1a14', '#a83226', '#d8553f'), 'mavi': ('#1f3f5c', '#33688f', '#5f9ac0'), 'sari': ('#7a5514', '#c79a32', '#edcb62'), 'yesil': ('#2c4a22', '#4f7d38', '#83b357')}[r]; c = 15.5
    for y in range(32):
        for x in range(32):
            d = math.hypot(x - c, y - c); a = math.atan2(y - c, x - c); i = (-(x - c) - (y - c)) / 22; q = K[max(0, min(2, round(1 + 1.4 * i)))]
            if 10.6 <= d <= 15 or d < 4.4 or d < 11 and min(abs((a - b + math.pi) % (2 * math.pi) - math.pi) for b in (0, math.pi / 2, math.pi, -math.pi / 2)) * d < 1.7: s.set(x, y, q)
    s.ellipse(15, 15, 2, 2, MET[2], True); s.outline('out', diagonal=False); return s
def kalip():
    s = Sprite(34, 44, PAL); s.rect(0, 0, 34, 44, 'out')
    for y in range(1, 43):
        for x in range(1, 33): s.set(x, y, (RST[2] if h(x // 3, y // 3) > .7 else MET[1]) if x < 5 or x > 28 or y > 38 else '#140f0d')
    s.rect(1, 1, 4, 1, MET[3]); s.rect(29, 1, 4, 1, MET[2]); s.rect(1, 1, 1, 41, MET[3]); return s
def miknatis():
    s = Sprite(30, 24, PAL); s.line(8, 0, 12, 8, 'out'); s.line(21, 0, 17, 8, 'out'); s.rect(9, 7, 12, 5, MET[1]); s.rect(3, 12, 24, 8, MET[1]); s.rect(3, 12, 24, 2, MET[3]); s.rect(3, 18, 24, 2, '#c79a32'); s.outline('out'); return s
def hurda():
    s = Sprite(36, 20, PAL)
    for q in range(26):
        x, u = int(h(q, 1) * 28) + 2, h(q, 2); y = int(17 - (1 - abs(x - 16) / 18) * 12 * u); s.rect(x, y, 3 + int(h(q, 3) * 5), 2 + int(h(q, 4) * 2), (RST[1], RST[2], MET[1], MET[2], RST[3])[q % 5])
    s.rect(2, 17, 32, 2, RST[0]); s.outline('out'); return s
def ors():
    s = Sprite(56, 26, PAL); s.polygon([(6, 3), (52, 3), (44, 11), (36, 13), (36, 18), (44, 24), (12, 24), (20, 18), (20, 13), (2, 6)], MET[1]); s.rect(8, 3, 42, 2, MET[3]); s.rect(14, 22, 28, 2, MET[0]); s.outline('out'); return s
S = [('mk_pano', pano()), ('mk_dugme', dugme(False)), ('mk_dugme_dn', dugme(True)), ('mk_kadran', kadran())] + [('mk_vana%d' % i, vana(r)) for i, r in enumerate(('kirmizi', 'mavi', 'sari', 'yesil'))] + [('mk_kalip', kalip()), ('mk_miknatis', miknatis()), ('mk_hurda', hurda()), ('mk_ors', ors())]
for a, s in S: kaydet(a, s)
