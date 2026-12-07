# Bina dokusu atlasi uretici. Calistir: python -I tools/mktex.py   (Pillow gerekir)
# Cikti: tex.png (onizleme) ve tex.js (base64 gomulu atlas + TX tablosu). Elle duzenleme.
# Alfa kurali: alfa=255 -> piksel duvar/cati rengiyle carpilir (boyanabilir); alfa=0 -> piksel kendi rengini korur (cam, kapi, tahta).
import base64, io, json, os, random
from PIL import Image

W, H = 128, 160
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
