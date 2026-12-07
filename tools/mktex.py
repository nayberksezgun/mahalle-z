# Bina dokusu atlasi uretici. Calistir: python -I tools/mktex.py   (Pillow gerekir)
# Cikti: tex.png (onizleme) ve tex.js (base64 gomulu atlas + TX tablosu). Elle duzenleme.
# Alfa kurali: alfa=255 -> piksel duvar/cati rengiyle carpilir (boyanabilir); alfa=0 -> piksel kendi rengini korur (cam, kapi, tahta).
import base64, io, json, os, random
from PIL import Image

W, H = 128, 240
TW, TH = 16, 24          # duvar karosu: 1 m genislik, 1 kat (1.5 m)
img = Image.new('RGBA', (W, H), (255, 255, 255, 255))
px = img.load()
TX = {}

def rnd(seed): return random.Random(seed)

def put(ox, oy, x, y, c, a=255):
    if 0 <= x < TW and 0 <= y < TH:
        px[ox + x, oy + y] = (c[0], c[1], c[2], a)

def fill(ox, oy, x0, y0, x1, y1, c, a=255):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            put(ox, oy, x, y, c, a)

def base(ox, oy, style, seed):
    r = rnd(seed)
    if style == 'brick':
        for y in range(TH):
            for x in range(TW):
                row = y // 3
                off = 3 if row % 2 else 0
                mortar = (y % 3 == 2) or ((x + off) % 6 == 5)
                v = 250 if mortar else r.choice((205, 214, 222, 230))
                put(ox, oy, x, y, (v, v, v))
    else:
        for y in range(TH):
            for x in range(TW):
                v = 242 + r.randint(-6, 6) - (8 if r.random() < .06 else 0)
                put(ox, oy, x, y, (v, v, v))
    fill(ox, oy, 0, 0, TW - 1, 0, (215, 215, 215))            # kat ayirici (ust)
    fill(ox, oy, 0, TH - 2, TW - 1, TH - 1, (205, 205, 205))  # alt pervaz

def frame(ox, oy, x0=4, y0=5, x1=11, y1=17):
    fill(ox, oy, x0 - 1, y0 - 1, x1 + 1, y0 - 1, (255, 255, 255))
    fill(ox, oy, x0 - 1, y1 + 1, x1 + 1, y1 + 1, (255, 255, 255))
    fill(ox, oy, x0 - 1, y0 - 1, x0 - 1, y1 + 1, (255, 255, 255))
    fill(ox, oy, x1 + 1, y0 - 1, x1 + 1, y1 + 1, (255, 255, 255))
    fill(ox, oy, x0 - 2, y1 + 2, x1 + 2, y1 + 2, (190, 190, 190))   # denizlik

def glass(ox, oy, x0=4, y0=5, x1=11, y1=17, dark=1.0):
    for y in range(y0, y1 + 1):
        t = (y - y0) / max(1, y1 - y0)
        for x in range(x0, x1 + 1):
            c = (int((52 + 40 * (1 - t)) * dark), int((72 + 44 * (1 - t)) * dark), int((92 + 44 * (1 - t)) * dark))
            if (x - x0) + (y - y0) in (4, 5) or (x - x0) + (y - y0) == 10:
                c = tuple(min(255, int(v * 1.5)) for v in c)
            put(ox, oy, x, y, c, 0)

def mullion(ox, oy, x0=4, y0=5, x1=11, y1=17):
    fill(ox, oy, (x0 + x1) // 2, y0, (x0 + x1) // 2 + 0, y1, (245, 245, 245))
    fill(ox, oy, x0, (y0 + y1) // 2, x1, (y0 + y1) // 2, (245, 245, 245))

def t_glass(ox, oy, s):
    frame(ox, oy); glass(ox, oy); mullion(ox, oy)

def t_broken(ox, oy, s):
    r = rnd(s + 5); frame(ox, oy); glass(ox, oy, dark=.8)
    for _ in range(14):
        x, y = r.randint(4, 11), r.randint(5, 17)
        if r.random() < .75: put(ox, oy, x, y, (14, 12, 11), 0)
    for i in range(6):   # catlak cizgileri
        put(ox, oy, 4 + i, 5 + i * 2 // 1 % 13, (200, 210, 215), 0)
    mullion(ox, oy)

def t_board(ox, oy, s):
    r = rnd(s + 9); frame(ox, oy)
    for y in range(5, 18):
        k = (y - 5) // 4
        c = [(122, 92, 60), (104, 78, 50), (132, 100, 66)][k % 3]
        for x in range(4, 12):
            v = r.randint(-8, 8)
            put(ox, oy, x, y, (c[0] + v, c[1] + v, c[2] + v), 0)
        if (y - 5) % 4 == 3:
            fill(ox, oy, 4, y, 11, y, (58, 42, 28), 0)
    for (x, y) in ((4, 6), (11, 6), (4, 16), (11, 16), (7, 11)):
        put(ox, oy, x, y, (190, 190, 180), 0)

def t_shutter(ox, oy, s):
    r = rnd(s + 13); frame(ox, oy, 3, 5, 12, 17); glass(ox, oy, 5, 5, 10, 17)
    green = r.random() < .5
    c = (88, 108, 76) if green else (126, 84, 54)
    for side in (range(3, 6), range(10, 13)):
        for x in side:
            for y in range(5, 18):
                v = -14 if y % 2 else 6
                put(ox, oy, x, y, (c[0] + v, c[1] + v, c[2] + v), 0)

def t_hole(ox, oy, s):
    r = rnd(s + 17); frame(ox, oy)
    for y in range(5, 18):
        for x in range(4, 12):
            put(ox, oy, x, y, (22 + r.randint(0, 6), 19, 17), 0)
    for y in range(0, 5):
        for x in range(4, 12):
            if r.random() < .55: put(ox, oy, x, y, (110 - y * 8,) * 3)   # is izi

def t_curtain(ox, oy, s):
    r = rnd(s + 21); frame(ox, oy); glass(ox, oy)
    c = r.choice(((205, 190, 150), (170, 90, 80), (140, 150, 170)))
    for y in range(5, 15):
        for x in range(4, 12):
            if x < 7 or x > 9 or y < 8:
                v = r.randint(-10, 8)
                put(ox, oy, x, y, (c[0] + v, c[1] + v, c[2] + v), 0)
    mullion(ox, oy)

def t_crack(ox, oy, s):
    r = rnd(s + 25); x, y = r.randint(3, 12), 1
    while y < TH - 2:
        put(ox, oy, x, y, (150, 150, 150)); put(ox, oy, x, y + 1, (170, 170, 170))
        x = max(1, min(14, x + r.choice((-1, 0, 1)))); y += 1
    for _ in range(14): put(ox, oy, r.randint(0, 15), r.randint(2, 20), (200, 200, 200))

def t_graf(ox, oy, s):
    r = rnd(s + 29)
    cols = [(210, 60, 50), (240, 240, 235), (60, 130, 200), (230, 190, 40)]
    c = r.choice(cols); x, y = r.randint(2, 8), r.randint(8, 15)
    for i in range(r.randint(10, 18)):
        put(ox, oy, x, y, c, 0); put(ox, oy, x + 1, y, c, 0)
        x += r.choice((0, 1, 1)); y += r.choice((-1, 0, 1)); x = min(14, x); y = max(6, min(19, y))
    for _ in range(9): put(ox, oy, r.randint(2, 13), r.randint(5, 19), (30, 30, 30), 0)

def t_vines(ox, oy, s):
    r = rnd(s + 33)
    for x in range(1, 15):
        h = r.randint(5, 18) if r.random() < .75 else 0
        for k in range(h):
            g = r.choice(((52, 90, 40), (70, 110, 48), (40, 72, 34)))
            put(ox, oy, x, TH - 3 - k, g, 0)

def door_base(ox, oy, s): pass

def t_door_ev(ox, oy, s):
    r = rnd(s + 37)
    fill(ox, oy, 2, 4, 13, TH - 1, (255, 255, 255))               # kasa
    fill(ox, oy, 3, 5, 12, TH - 1, (112, 78, 48), 0)
    for y in range(5, TH):
        for x in range(3, 13):
            if (x - 3) % 3 == 2: put(ox, oy, x, y, (86, 58, 36), 0)
    fill(ox, oy, 4, 7, 11, 11, (126, 92, 60), 0); fill(ox, oy, 4, 13, 11, 20, (126, 92, 60), 0)
    put(ox, oy, 11, 15, (220, 200, 90), 0)

def t_door_open(ox, oy, s):
    r = rnd(s + 41)
    fill(ox, oy, 2, 4, 13, TH - 1, (255, 255, 255))
    for y in range(5, TH):
        for x in range(3, 13): put(ox, oy, x, y, (14 + r.randint(0, 6), 12, 11), 0)
    fill(ox, oy, 3, 5, 3, 12, (70, 50, 32), 0)  # kirik kanat

def t_door_market(ox, oy, s):
    fill(ox, oy, 0, 3, 15, TH - 1, (255, 255, 255))
    for y in range(4, TH):
        t = (y - 4) / 20
        for x in range(1, 15):
            put(ox, oy, x, y, (int(40 + 30 * (1 - t)), int(80 + 40 * (1 - t)), int(76 + 38 * (1 - t))), 0)
    fill(ox, oy, 7, 4, 8, TH - 1, (230, 230, 225), 0)
    fill(ox, oy, 1, 4, 14, 5, (200, 70, 50), 0)         # ust serit
    for x in range(1, 15, 2): put(ox, oy, x, 5, (240, 240, 235), 0)
    put(ox, oy, 6, 14, (230, 220, 160), 0); put(ox, oy, 9, 14, (230, 220, 160), 0)

def t_door_ofis(ox, oy, s):
    fill(ox, oy, 2, 3, 13, TH - 1, (255, 255, 255))
    for y in range(4, TH):
        for x in range(3, 13): put(ox, oy, x, y, (40 + (y - 4), 54 + (y - 4), 82 + (y - 4)), 0)
    fill(ox, oy, 7, 4, 8, TH - 1, (190, 195, 200), 0)
    put(ox, oy, 6, 14, (220, 220, 220), 0); put(ox, oy, 9, 14, (220, 220, 220), 0)

def t_door_depo(ox, oy, s):
    fill(ox, oy, 1, 2, 14, TH - 1, (255, 255, 255))
    for y in range(3, TH):
        v = 150 if y % 3 else 112
        for x in range(2, 14): put(ox, oy, x, y, (v, v + 2, v + 5), 0)
    fill(ox, oy, 7, 21, 8, 22, (60, 60, 60), 0)

def t_burn_win(ox, oy, s):
    r = rnd(s + 45); frame(ox, oy)
    for y in range(5, 18):
        for x in range(4, 12): put(ox, oy, x, y, (10, 9, 8), 0)
    for y in range(0, 6):
        for x in range(3, 13):
            if r.random() < .8: put(ox, oy, x, y, (60 - y * 6,) * 3)

def t_burn_wall(ox, oy, s):
    r = rnd(s + 49)
    for y in range(TH):
        for x in range(TW):
            v = 130 + r.randint(-12, 12) - (y * 2 if y < 12 else 0)
            put(ox, oy, x, y, (max(60, v),) * 3)

KINDS = [('glass', t_glass), ('broken', t_broken), ('board', t_board), ('shutter', t_shutter),
         ('hole', t_hole), ('curtain', t_curtain), ('crack', t_crack), ('graf', t_graf), ('vines', t_vines),
         ('plain', None)]
DOORS = [('d_ev', t_door_ev), ('d_open', t_door_open), ('d_market', t_door_market),
         ('d_ofis', t_door_ofis), ('d_depo', t_door_depo)]

slot = 0
def place(name, style, fn, seed):
    global slot
    cols = W // TW
    ox, oy = (slot % cols) * TW, (slot // cols) * TH
    slot += 1
    base(ox, oy, style, seed)
    if fn: fn(ox, oy, seed)
    TX[name] = [ox, oy, TW, TH]

for style in ('plaster', 'brick'):
    for i, (k, fn) in enumerate(KINDS):
        for v in range(2 if k in ('glass', 'plain', 'hole') else 1):
            place(f'{style}_{k}{v}', style, fn, 100 + i * 7 + v * 3 + (50 if style == 'brick' else 0))
    for i, (k, fn) in enumerate(DOORS):
        place(f'{style}_{k}', style, fn, 300 + i)
    place(f'{style}_burnwin', style, t_burn_win, 400)
    place(f'{style}_burnwall', style, t_burn_wall, 410)
print('duvar karosu:', slot)

# cati karolari 16x16 (y=120'den)
RY = 120
def roof(name, i, fn):
    ox, oy = i * 16, RY
    TX[name] = [ox, oy, 16, 16]
    r = rnd(900 + i)
    for y in range(16):
        for x in range(16):
            px[ox + x, oy + y] = fn(r, x, y)
def f_tar(r, x, y):
    v = 222 + r.randint(-6, 6)
    if r.random() < .03: v = 240
    return (v, v, v, 255)
def f_gravel(r, x, y):
    v = r.choice((205, 215, 225, 235, 200)); return (v, v, v, 255)
def f_tile(r, x, y):
    row = y // 4; off = 4 if row % 2 else 0
    edge = (y % 4 == 3) or ((x + off) % 8 == 7)
    v = 150 if edge else r.choice((225, 235, 215)); return (v, v, v, 255)
def f_metal(r, x, y):
    v = 235 if x % 4 < 2 else 190; v += r.randint(-6, 6)
    if y % 8 == 7: v -= 25
    return (v, v, v, 255)
def f_concrete(r, x, y):
    v = 225 + r.randint(-8, 8)
    if x == 15 or y == 15: v = 170
    return (v, v, v, 255)
def f_plank(r, x, y):
    v = 220 + r.randint(-10, 10) - (50 if y % 4 == 3 else 0); return (v, v, v, 255)
def f_rubble(r, x, y):
    v = r.choice((130, 150, 170, 120, 195)); return (v, v, v, 255)
for i, (n, f) in enumerate([('r_tar', f_tar), ('r_gravel', f_gravel), ('r_tile', f_tile), ('r_metal', f_metal),
                            ('r_concrete', f_concrete), ('r_plank', f_plank), ('r_rubble', f_rubble)]):
    roof(n, i, f)


# ---- zemin, yaprak, govde ve araba karolari (16x16) ----
def mini(name, x, y, fn, seed):
    TX[name] = [x, y, 16, 16]
    r = rnd(seed)
    for yy in range(16):
        for xx in range(16):
            px[x + xx, y + yy] = fn(r, xx, yy)

def clampv(v): return max(0, min(255, int(v)))
def g(v, a=255): v = clampv(v); return (v, v, v, a)

def gr_grass(r, x, y):
    v = 226 + r.randint(-7, 7)
    if r.random() < .05: v = 190
    if r.random() < .03: v = 244
    return g(v)
def gr_dirt(r, x, y):
    v = 224 + r.randint(-9, 9)
    if r.random() < .04: v = 248
    if r.random() < .04: v = 188
    return g(v)
def gr_road(r, x, y):
    v = 222 + r.randint(-6, 6)
    if r.random() < .05: v = 192
    if r.random() < .02: v = 240
    return g(v)
def gr_walk(r, x, y):
    v = 232 + r.randint(-5, 5) + (6 if (x // 8 + y // 8) % 2 else -4)
    if x % 8 == 7 or y % 8 == 7: v = 182
    return g(v)
def gr_sand(r, x, y):
    v = 230 + r.randint(-7, 7)
    if (x + y * 2) % 7 == 0: v -= 14
    return g(v)
gy = 144
for i in range(4): mini('g_grass%d' % i, i * 16, gy, gr_grass, 600 + i)
for i in range(2): mini('g_dirt%d' % i, (4 + i) * 16, gy, gr_dirt, 620 + i)
for i in range(2): mini('g_road%d' % i, (6 + i) * 16, gy, gr_road, 640 + i)
for i in range(2): mini('g_walk%d' % i, i * 16, gy + 16, gr_walk, 660 + i)
for i in range(2): mini('g_sand%d' % i, (2 + i) * 16, gy + 16, gr_sand, 680 + i)

def leaf(seed):
    def f(r, x, y): return g(214 + r.randint(-6, 6))
    return f
def mk_leaf(name, x, y, seed):
    mini(name, x, y, leaf(seed), seed)
    r = rnd(seed + 1)
    for _ in range(11):                    # yaprak kumeleri: acik uc, koyu alt
        cx, cy = r.randint(0, 13), r.randint(0, 13)
        for dx in range(3):
            for dy in range(2):
                px[x + (cx + dx) % 16, y + (cy + dy) % 16] = g(246 - dy * 6)
        for dx in range(3): px[x + (cx + dx) % 16, y + (cy + 2) % 16] = g(168)
    for _ in range(7): px[x + r.randint(0, 15), y + r.randint(0, 15)] = g(140)
my = 176
mk_leaf('leaf_a', 0, my, 700); mk_leaf('leaf_b', 16, my, 710)
def needle(r, x, y):
    v = 226 + r.randint(-5, 5)
    if y % 3 == 2: v = 172 if (x + y) % 5 else 200
    return g(v)
mini('needle', 32, my, needle, 720)
def bark(r, x, y):
    v = 222 + r.randint(-8, 8)
    if x % 4 == 0: v = 160
    if r.random() < .03: v = 120
    return g(v)
mini('bark', 48, my, bark, 730)
def birch(r, x, y):
    v = 240 + r.randint(-5, 5)
    if r.random() < .09 and y % 3 == 1: v = 110
    return g(v)
mini('birch', 64, my, birch, 740)

def car_hood(r, x, y):
    v = 234 + r.randint(-3, 3)
    if x in (0, 15) or y in (0, 15): v = 205
    if x in (7, 8): v = 216
    if y in (3, 4, 5) and (x in (3, 4, 5) or x in (10, 11, 12)): v = 172
    return g(v)
mini('car_hood', 80, my, car_hood, 750)
def car_roof(r, x, y):
    v = 238 + r.randint(-3, 3)
    if x in (0, 15) or y in (0, 15): v = 210
    if x in (3, 12): v = 188
    if (x, y) == (8, 8): v = 120
    return g(v)
mini('car_roof', 96, my, car_roof, 760)
def car_glass(r, x, y):
    if y in (0, 15): return g(205)
    t = y / 15
    c = (int(38 + 34 * (1 - t)), int(54 + 38 * (1 - t)), int(66 + 40 * (1 - t)), 0)
    if (x + y) % 9 in (0, 1): c = (min(255, c[0] + 58), min(255, c[1] + 62), min(255, c[2] + 60), 0)
    return c
mini('car_glass', 112, my, car_glass, 770)
def car_win(r, x, y):
    if y >= 13 or x in (0, 1, 7, 8, 14, 15) or y == 0: return g(216)
    return car_glass(r, x, y)
mini('car_win', 0, my + 16, car_win, 780)
def car_door(r, x, y):
    v = 234 + r.randint(-3, 3)
    if x in (0, 7, 15): v = 172
    if y >= 13: v = 192
    if (x, y) in ((4, 5), (5, 5), (11, 5), (12, 5)): v = 252
    return g(v)
mini('car_door', 16, my + 16, car_door, 790)

# ---- genel malzeme karolari (otomatik: hexa/kutu yuzlerine renge gore uygulanir) ----
def m_wood(r, x, y):
    v = 226 + r.randint(-8, 8)
    if y % 4 == 3: v = 168
    if (x * 3 + (y // 4) * 7) % 16 == 0: v = 190
    return g(v)
def m_metal(r, x, y):
    v = 232 + r.randint(-5, 5)
    if x % 8 == 0: v = 196
    if r.random() < .06: v = 172
    if y == 0: v = 206
    return g(v)
def m_stone(r, x, y):
    v = 228 + r.randint(-10, 10)
    if r.random() < .05: v = 170
    if r.random() < .04: v = 250
    return g(v)
yy2 = 208
mini('m_wood', 0, yy2, m_wood, 800)
mini('m_metal', 16, yy2, m_metal, 810)
mini('m_stone', 32, yy2, m_stone, 820)

def m_skin(r, x, y):
    v = 244 + r.randint(-4, 4)
    if r.random() < .05: v = 228
    return g(v)
def m_cloth(r, x, y):
    v = 238 + (6 if (x + y) % 2 else -2) + r.randint(-3, 3)
    if y % 4 == 3: v -= 10
    return g(v)
mini('m_skin', 48, yy2, m_skin, 830)
mini('m_cloth', 64, yy2, m_cloth, 840)

def f_plank(r, x, y):
    v = 228 + r.randint(-6, 6)
    if y % 5 == 4: v = 170
    if (x + (y // 5) * 9) % 16 == 0 and y % 5 != 4: v = 176
    return g(v)
def f_tile(r, x, y):
    v = 236 + r.randint(-4, 4)
    if x % 8 == 7 or y % 8 == 7: v = 188
    return g(v)
def f_carpet(r, x, y):
    v = 232 + r.randint(-7, 7)
    return g(v)
def f_conc(r, x, y):
    v = 226 + r.randint(-9, 9)
    if r.random() < .04: v = 170
    if x == 15 or y == 15: v = 186
    return g(v)
def m_flame(r, x, y):
    v = 255 if (x + y // 2) % 3 else 200
    return g(v)
mini('f_plank', 80, yy2, f_plank, 850)
mini('f_tile', 96, yy2, f_tile, 860)
mini('f_carpet', 112, yy2, f_carpet, 870)
mini('f_conc', 0, yy2 + 16, f_conc, 880)
mini('m_flame', 16, yy2 + 16, m_flame, 890)
here = os.path.dirname(os.path.abspath(__file__))
out = os.path.dirname(here)
img.save(os.path.join(out, 'tex.png'))
buf = io.BytesIO(); img.save(buf, 'PNG', optimize=True)
b64 = base64.b64encode(buf.getvalue()).decode()
with open(os.path.join(out, 'tex.js'), 'w', encoding='utf-8', newline='\n') as f:
    f.write('// Otomatik uretildi: tools/mktex.py. Elle duzenleme. Bina doku atlasi (data URI, file:// ile de calisir).\n')
    f.write('window.TEXW=%d;window.TEXH=%d;window.TX=%s;\n' % (W, H, json.dumps(TX, separators=(',', ':'))))
    f.write("window.TEXURL='data:image/png;base64,%s';\n" % b64)
print('tex.js bytes', os.path.getsize(os.path.join(out, 'tex.js')))
