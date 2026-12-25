#!/usr/bin/env python3
"""Başarım rozetleri -> varliklar/arayuz/rozet/<ad>.png (31x38, 1x). Madeni pul + kumaş kurdele + 13x12 simge.
Simge harfleri: w çizgi, o koyu dolgu, f parlak dolgu (hud_el_simge.py ile aynı düzen). Kademe: b bronz, g gümüş, a altın"""
import math, os, re
from PIL import Image
K = os.path.dirname(os.path.abspath(__file__)); C = K + '/../varliklar/arayuz/rozet/'; os.makedirs(C, exist_ok=True)
h = lambda s: tuple(int(s[i:i + 2], 16) for i in (1, 3, 5))
def ayna(L): return [r + r[:-1][::-1] for r in L]
def ay(x, y): return ('w' if math.hypot(x - 6, y - 5.5) > 4.6 or math.hypot(x - 9, y - 3.8) < 5.4 else 'f') if math.hypot(x - 6, y - 5.5) <= 5.8 and math.hypot(x - 9, y - 3.8) > 4.4 else '.'
def nokta(f): return [''.join(f(x, y) for x in range(13)) for y in range(12)]
S = {
 'fener': ayna(["....www", "...w...", "...wwww", "..wwwww", "...wfff", "...wfff", "...wffw", "...wfww", "...wffw", "..wwwww", "..woooo", "..wwwww"]),
 'goz': ayna([".......", "......w", "...wwwf", "..wffff", ".wffwww", "wffwooo", "wffwowo", ".wffwww", "..wffff", "...wwwf", "......w", "......."]),
 'ay': nokta(ay),
 'gunes': ayna(["......w", "..w...w", "...w...", "....www", "...wfff", "ww.wfff", "...wfff", "....www", "...w...", "..w...w", "......w", "......."]),
 'takvim': [".ww.....ww...", "wwwwwwwwwwwww", "wfffffffffffw", "wwwwwwwwwwwww", "woowoowoowoow", "wwwwwwwwwwwww", "woowoowoowoow", "wwwwwwwwwwwww", "woowoowffwffw", "wwwwwwwffwffw", "woowoowoowoow", "wwwwwwwwwwwww"],
 'zombi': ayna(["..wwwww", ".wooooo", ".wooooo", ".wooooo", ".wwwooo", ".wffwoo", ".wffwow", ".wwwwoo", "..wooow", "..wwwww", "..w.w.w", "..wwwww"]),
 'tirmik': ["w...w...w....", "ww..ww..ww...", ".ww..ww..ww..", ".www.www.www.", "..ww..ww..ww.", "..www.www.www", "...ww..ww..ww", "...ww..ww..ww", "....w..ww..ww", "....w...w...w", "........w...w", "............."],
 'balik': [".............", "....wwwww....", "...wooooow.ww", "..woooooooowo", ".wofwooooooow", "wooooooowooow", "wooooooowooow", ".woooooooooow", "..woooooooowo", "...wooooow.ww", "....wwwww....", "............."],
 'olta': ["..........ww.", ".........ww.w", "........ww..w", ".......ww...w", "......ww....w", ".....ww.....w", "....ww......w", "...ww.......w", "..ww......w.w", ".ww.......w.w", "ww........www", "............."],
 'balta': ["..www........", ".wfffwww.....", "wfffffoow....", "wffffwooww...", ".wffwwwoow...", "..ww.wwoow...", "......wwoow..", ".......wwoow.", "........wwoow", ".........wwow", "..........www", "............."],
 'ev': ayna(["......w", ".....wo", "....woo", "...wooo", "..woooo", ".wooooo", "wwwwwww", ".wooooo", ".wowwoo", ".wowwow", ".woooow", ".wwwwww"]),
 'tasev': ayna([".......", "...wwww", "..woooo", ".wooooo", "wwwwwww", "wffwfff", "wwwwwww", "wfwffww", "wwwwwwo", "wffwfwo", "wwwwwwo", "wfwffwo"]),
 'kalp': ayna([".......", "..www..", ".wooow.", "wooooow", "woooooo", "woooooo", ".wooooo", "..woooo", "...wooo", "....woo", ".....wo", "......w"]),
 'kopru': ayna([".......", ".......", "w......", "ww.....", "w.ww...", "w...www", "wwwwwww", "ooooooo", "wwwwwww", ".w...w.", ".w...w.", ".w...w."]),
 'direksiyon': nokta(lambda x, y: '.' if math.hypot(x - 6, y - 5.5) > 6.1 else 'w' if math.hypot(x - 6, y - 5.5) > 4.9 else 'f' if math.hypot(x - 6, y - 5.5) < 1.8 else 'w' if y in (5, 6) or (y > 6 and x == 6) else '.' if math.hypot(x - 6, y - 5.5) < 3.9 else 'o'),
 'kaset': [".............", "wwwwwwwwwwwww", "wfffffffffffw", "wfffffffffffw", "woooooooooow".ljust(13, 'w'), "wowwwooowwwow", "wowowwwwwowow", "wowwwooowwwow", "wooooooooooow", "woowwwwwwwoow", "wwwwwwwwwwwww", "............."],
 'dalga': ["......w......", ".....www.....", "......w......", "..w...w...w..", ".w..w.w.w..w.", ".w..w.w.w..w.", "..w...w...w..", "......w......", ".....www.....", "....wwfww....", "...ww.w.ww...", "..wwwwwwwww.."],
 'pusula': nokta(lambda x, y: '.' if math.hypot(x - 6, y - 5.5) > 6.1 else 'w' if math.hypot(x - 6, y - 5.5) > 5 else 'f' if abs(x - 6) <= max(0, 1.6 - abs(y - 3) * .5) and y < 6 else 'w' if abs(x - 6) <= max(0, 1.6 - abs(y - 8) * .5) else 'o'),
 'yildiz': ayna(["......w", "......w", ".....wf", ".....wf", "wwwwwff", ".wfffff", "..wffff", "...wfff", "..wffff", "..wffww", ".wfww..", ".ww...."]),
 'tencere': ["...f..f..f...", "..f..f..f....", "...f..f..f...", ".............", "..wwwwwwwww..", "wwwooooooowww", "w.wooooooow.w", "wwwooooooowww", "..wooooooow..", "..wooooooow..", "..wwwwwwwww..", "............."],
 'sandik': [".............", "..wwwwwwwww..", ".wooooooooow.", "wooooooooooow", "wwwwwwwwwwwww", "wooooofooooow", "woooofffoooow", "wooooofooooow", "wooooooooooow", "wooooooooooow", "wwwwwwwwwwwww", "............."],
 'kapi': ["wwwwwwwwwwwww", "w.w.w.w.ww..w", "w.w.w.w.www.w", "w.w.w.w.wfw.w", "w.w.w.w.wfw.w", "w.w.w.w.wfw.w", "w.w.w.w.wow.w", "w.w.w.w.wfw.w", "w.w.w.w.wfw.w", "w.w.w.w.wfw.w", "w.w.w.w.www.w", "wwwwwwwwww..w"],
 'cadir': ayna(["......w", "......w", ".....wo", ".....wo", "....woo", "....woo", "...woow", "...wooo".replace('o', 'o'), "..woow.", ".wooow.", ".woow..", "wwwww.."]),
}
KAD = {'b': ('#5a2f18', '#a5673a', '#d99a5e', '#ffd2a0'), 'g': ('#3e4448', '#8b9499', '#bcc6ca', '#f2f7f8'), 'a': ('#6a4410', '#c98f22', '#f0c040', '#fff0a8')}
L = [('ilkGece', 'ay', 'b', '#4d6fa8'), ('hafta', 'gunes', 'g', '#4d6fa8'), ('ay', 'takvim', 'a', '#4d6fa8'), ('z1', 'zombi', 'b', '#5f8a3e'), ('z50', 'tirmik', 'g', '#8f3030'), ('z250', 'zombi', 'a', '#8f3030'),
     ('balik1', 'balik', 'b', '#2f7d8c'), ('balik25', 'olta', 'g', '#2f7d8c'), ('odun', 'balta', 'b', '#6f5a2c'), ('yemek', 'tencere', 'g', '#a5602c'), ('yagma', 'sandik', 'g', '#6f5a2c'), ('ev', 'ev', 'b', '#7a4a30'), ('tasev', 'tasev', 'a', '#7a4a30'),
     ('acik', 'cadir', 'b', '#4f6a44'), ('elif', 'kalp', 'g', '#a04a5e'), ('kopru', 'kopru', 'g', '#7a4a30'), ('arac', 'direksiyon', 'g', '#3f5f86'), ('kayit1', 'kaset', 'b', '#6a4f86'), ('kayit4', 'dalga', 'a', '#6a4f86'), ('gezgin', 'pusula', 'a', '#2f7d6a'), ('kapilar', 'kapi', 'a', '#59636a'), ('sv10', 'yildiz', 'g', '#a5802c'),
     ('kayit9', 'kaset', 'a', '#6a4f86'), ('yolustu', 'fener', 'g', '#a5602c'), ('gizli', 'goz', 'a', '#2f4a5a')]
W, H, M = 31, 38, 15
def ciz(glif, kad, kur):
    im = Image.new('RGBA', (W, H)); p = im.load(); k0, k1, k2, k3 = map(h, KAD[kad]); c = h(kur); koyu = tuple(int(q * .68) for q in c); acik = tuple(min(255, int(q * 1.28)) for q in c); dis = (28, 20, 14)
    for x, d in [(x, 1) for x in range(6, 13)] + [(x, -1) for x in range(18, 25)]:      # kurdele uçları (çatallı)
        ic = (x - 6) if d == 1 else (24 - x)
        for y in range(24, 37 - abs(ic - 3) % 4 * 1 if True else 0):
            alt = 36 - (3 - abs(ic - 3.5)) if 0 <= ic <= 7 else 0
            if y <= alt: p[x, y] = (*(dis if ic in (0, 6) or y > alt - 1 else acik if ic == 2 else koyu if ic > 4 else c), 255)
    for y in range(W):
        for x in range(W):
            r = math.hypot(x - M, y - M); s = (x - M) + (y - M)
            if r > 15.3: continue
            if r > 14.2: q = dis
            elif r > 11.4: q = k3 if s < -13 and r > 12.3 else k2 if s < 2 else k1 if s < 14 else k0
            elif r > 10.4: q = k0
            else: q = tuple(int(a * (.52 if s < 0 else .62)) for a in c)
            if 11.4 < r <= 14.2 and int((math.atan2(y - M, x - M) + math.pi) / math.pi * 12 + .5) % 2 == 0 and 12.4 < r < 13.4: q = k1 if s < 2 else k0
            p[x, y] = (*q, 255)
    R = {'w': k3, 'o': tuple(int((a + b) / 2) for a, b in zip(k0, k1)), 'f': (255, 250, 226) if kad != 'g' else (255, 255, 255)}
    g = S[glif]
    for y, sat in enumerate(g):
        assert len(sat) == 13, (glif, y, len(sat))
        for x, d in enumerate(sat):
            if d != '.':
                X, Y = 9 + x, 9 + y
                if p[X + 1, Y + 1][3] and (x == 12 or y == len(g) - 1 or (g[y + 1][x + 1] if x < 12 and y < len(g) - 1 else '.') == '.'): p[X + 1, Y + 1] = (*[int(q * .3) for q in c], 255)
    for y, sat in enumerate(g):
        for x, d in enumerate(sat):
            if d != '.': p[9 + x, 9 + y] = (*R[d], 255)
    return im
HEP = []
for ad, gl, kad, kur in L: i = ciz(gl, kad, kur); i.save(C + ad + '.png'); HEP.append(i)
if __name__ == '__main__':
    w = Image.new('RGB', (8 * 160, 3 * 170), (74, 50, 30))
    for n, i in enumerate(HEP): b = i.resize((W * 4, H * 4), 0); w.paste(b, (n % 8 * 160 + 10, n // 8 * 170 + 8), b); w.paste(i, (n % 8 * 160 + 128, n // 8 * 170 + 8), i)
    w.save('/tmp/gz/rozet.png'); print(len(HEP))
