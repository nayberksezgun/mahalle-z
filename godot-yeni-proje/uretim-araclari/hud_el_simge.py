# Etkileşim düğmesinin yazıya göre değişen simgeleri -> varliklar/arayuz/hud/el_<ad>.png (1x). Zemin: el_on.png'nin boş diski
# w çizgi, o koyu dolgu, f parlak dolgu. Renk ikilisi: (çizgi, parlak)
import math, os
from PIL import Image
C = os.path.dirname(os.path.abspath(__file__)) + '/../varliklar/arayuz/hud/'
h = lambda s: tuple(int(s[i:i+2], 16) for i in (1, 3, 5))
def ayna(L): return [r + r[:-1][::-1] for r in L]
def nokta(f): return [''.join(f(x, y) for x in range(13)) for y in range(12)]
def buyutec(x, y):
    r = math.hypot(x - 5, y - 4.5)
    if r <= 4.6: return 'w' if r > 3.5 else ('f' if x + y in (6, 7) and x < 5 else 'o')
    return 'w' if x - y in (0, 1, 2) and x >= 8 else '.'
def direksiyon(x, y):
    r = math.hypot(x - 6, y - 5.5)
    if r > 6.1: return '.'
    if r > 4.9: return 'w'
    if r < 1.8: return 'f'
    if y in (5, 6) or (y > 6 and x == 6): return 'w'
    return '.' if r < 3.9 else 'o'
T, SU, KIR, SARI, YES = ('#ffa64d', '#ffe2b0'), ('#6cc6f2', '#d6f1ff'), ('#ff6a5a', '#ffd0c8'), ('#ffb13d', '#fff0a0'), ('#8fd45a', '#dcf7b0')
S = {
 'goz': (T, ayna([".......", ".......", "....www", "..wwooo", ".woooww", "wooowwf", "wooowww", ".woooww", "..wwooo", "....www", ".......", "......."])),
 'su': (SU, ayna(["......w", "......w", ".....wo", ".....wo", "....woo", "...wooo", "..woooo", "..woooo", "..woooo", "..woooo", "...wooo", "....www"])),
 'sise': (SU, ayna(["....www", "....woo", "....www", ".....wo", "....woo", "...wooo", "...wooo", "...wfff", "...wfff", "...wfff", "...wfff", "...wwww"])),
 'gir': (T, ["......wwwwwww", "......wooooow", "......wooooow", "...f..wooooow", "...ff.wooooow", "fffffffooowow", "...ff.wooooow", "...f..wooooow", "......wooooow", "......wooooow", "......wooooow", "......wwwwwww"]),
 'cik': (T, ["......wwwwwww", "......wooooow", "......wooooow", "..f...wooooow", ".ff...wooooow", "fffffffooowow", ".ff...wooooow", "..f...wooooow", "......wooooow", "......wooooow", "......wooooow", "......wwwwwww"]),
 'kilit': (T, ayna(["....www", "...w...", "...w...", "...w...", ".wwwwww", ".wooooo", ".wooooo", ".woooof", ".woooof", ".wooooo", ".wooooo", ".wwwwww"])),
 'ara': (T, nokta(buyutec)),
 'konus': (T, [".wwwwwwwwwww.", "wooooooooooow", "wooooooooooow", "woofoofoofoow", "woofoofoofoow", "wooooooooooow", "wooooooooooow", ".wwwwoowwwww.", "....woow.....", "....wow......", "....ww.......", "............."]),
 'bin': (T, nokta(direksiyon)),
 'sok': (T, ["........www..", ".......wow...", "......wow...w", "......woww.ww", "......wooowow", ".....wooooow.", "....wooowww..", "...wooow.....", "..wooow......", ".wooow.......", ".woow........", "..ww........."]),
 'ates': (SARI, ["......w......", "......ww.....", ".....wow.....", "..w.woow.....", "..wwooowww...", "..wooooooow..", ".wooofooooow.", ".wooffoofoow.", ".woofffffoow.", ".woofffffoow.", "..woofffoow..", "...wwwwwww..."]),
 'tencere': (SARI, ["...f..f..f...", "..f..f..f....", "...f..f..f...", ".............", "..wwwwwwwww..", "wwwooooooowww", "w.wooooooow.w", "wwwooooooowww", "..wooooooow..", "..wooooooow..", "..wwwwwwwww..", "...w.....w..."]),
 'yem': (T, [".........ww..", "........wffw.", "........wfffw", ".......wfffw.", "......wfffw..", ".....wfffw...", "....wfffw....", "..wwfffw.....", ".wffffw......", ".wfffw.......", "..wffw.......", "...ww........"]),
 'kalp': (KIR, ayna([".......", "..www..", ".wooow.", "wooooow", "woooooo", "woooooo", ".wooooo", "..woooo", "...wooo", "....woo", ".....wo", "......w"])),
 'cekic': (T, ["...wwwwwww...", "..wooooooow..", "..woooooowww.", "..wooooooow..", "...wwwowww..."] + [".....wow....."] * 6 + [".....www....."]),
 'bidon': (KIR, ["...wwww.ww...", "...w..w.wow..", "..wwwwwwwow..", "..wooooooow..", "..wowooowow..", "..woowowoow..", "..wooowooow..", "..woowowoow..", "..wowooowow..", "..wooooooow..", "..wooooooow..", "..wwwwwwwww.."]),
 'alarm': (KIR, ayna(["......w", "....www", "...wooo", "...wooo", "..woooo", "..woooo", "..woooo", ".wooooo", "wwwwwww", ".......", ".....ww", "......w"])),
 'in': (T, ["wwwww.....f..", "wooow.....f..", "wooow.....f..", "wooowwww.fff.", "wooooooow.f..", "wooooooow....", "wooooooow....", "wooooooowwww.", "wooooooooooow", "wooooooooooow", "wooooooooooow", "wwwwwwwwwwwww"]),
 'it': (T, [".......wwwwww", ".......woooow", ".......woooow", "...f...woooow", "...ff..wwwwww", "ffffff.woooow", "...ff..wooofw", "...f...woooow", ".......woooow", ".......woooow", ".......wwwwww", ".......w....w"]),
 'yatak': (T, [".............", ".............", "ww...........", "wow..........", "wowwww.......", "wowffwwwwwww.", "wowwwwooooow.", "wooooooooooww", "wwwwwwwwwwwow", "wow.......wow", "www.......www", "............."]),
 'sandik': (T, ayna([".......", ".wwwwww", "wwooooo", "woooooo", "wooooow", "wwwwwwf", "wooooow", "woooooo", "woooooo", "woooooo", "wwwwwww", "......."])),
 'filiz': (YES, [".............", "..www...www..", ".wooow.wooow.", ".woooowoooow.", "..wooowooow..", "...wwwwwww...", "......w......", "......w......", "......w......", "..wwwwwwwww..", ".wooooooooow.", "..wwwwwwwww.."]),
}
zemin = Image.open(C + 'el_on.png').convert('RGBA'); orta = Image.open(C + 'kos_on.png')
def disk():
    # elin altındaki pikselleri diskin kendi halkalarından doldur: her piksele aynı uzaklıktaki en sık renk
    o = zemin.copy(); m = 16
    import collections
    el = {h('#ffa64d'), tuple(int(u * .45) for u in h('#ffa64d'))}; hal = collections.defaultdict(collections.Counter)
    for y in range(33):
        for x in range(33):
            q = zemin.getpixel((x, y))
            if q[:3] not in el: hal[round(math.hypot(x - m, y - m))][q] += 1
    for y in range(33):
        for x in range(33):
            r = round(math.hypot(x - m, y - m))
            if zemin.getpixel((x, y))[:3] in el: k = next(hal[a] for a in (r, r + 1, r + 2, r + 3, r + 4, r + 5, r + 6) if hal[a]); o.putpixel((x, y), k.most_common(1)[0][0])
    return o
D = disk()
for ad, ((w, f), L) in S.items():
    assert len(L) == 12 and all(len(r) == 13 for r in L), (ad, [len(r) for r in L])
    W, F = h(w), h(f); K = tuple(int(u * .42) for u in W); o = D.copy(); x0, y0 = 10, 10
    for y, r in enumerate(L):
        for x, q in enumerate(r):
            if q != '.':                                # koyu kenar: diskin üstünde okunsun
                for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    X, Y = x + a, y + b
                    if not (0 <= X < 13 and 0 <= Y < 12) or L[Y][X] == '.': o.putpixel((x0 + X, y0 + Y), (28, 18, 12, 255))
    for y, r in enumerate(L):
        for x, q in enumerate(r):
            if q != '.': o.putpixel((x0 + x, y0 + y), {'w': W, 'o': K, 'f': F}[q] + (255,))
    if ad == 'su':
        for p in ((4, 7), (4, 8), (5, 9)): o.putpixel((x0 + p[0], y0 + p[1]), F + (255,))
    o.save(C + 'el_%s.png' % ad)
# yapı yeri seçme düğmeleri: döndür, vazgeç (küçük disk), kur (büyük disk)
def par(x, y, a, b):
    ax, ay = a; dx, dy = b[0] - ax, b[1] - ay; t = max(0, min(1, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy))); return math.hypot(x - ax - t * dx, y - ay - t * dy)
def bas(zem, f, W, ad, F=None):
    o = zem.copy(); m = o.width // 2; P = {(x, y) for x in range(-12, 13) for y in range(-12, 13) if f(x, y)}
    for x, y in P:
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (x + a, y + b) not in P: o.putpixel((m + x + a, m + y + b), (28, 18, 12, 255))
    for x, y in P: o.putpixel((m + x, m + y), (F or W) + (255,) if F and (x - 1, y - 1) not in P else W + (255,))
    o.save(C + ad + '.png')
def don(x, y):
    r = math.hypot(x, y); a = math.degrees(math.atan2(y, x)) % 360
    return (3.6 <= r <= 5.4 and not 300 < a < 352) or (0 <= y + 3 + 0 and y <= 0 and x >= 2 and abs(x - 4.5) <= -y * 1.0 + 0.6 and y >= -4 + 0 and False) or (x, y) in {(2, -8), (2, -7), (3, -7), (2, -6), (3, -6), (4, -6), (2, -5), (3, -5), (4, -5), (5, -5), (2, -4), (3, -4), (4, -4), (2, -3), (3, -3), (2, -2)}
B = Image.open(C + 'vur.png').convert('RGBA')
bas(D, don, h('#ffa64d'), 'yer_don', h('#ffe2b0'))
bas(D, lambda x, y: min(par(x, y, (-4, -4), (4, 4)), par(x, y, (-4, 4), (4, -4))) <= 1.15, h('#ff6a5a'), 'yer_iptal', h('#ffd0c8'))
tik = lambda x, y: min(par(x, y, (-8, 1), (-3, 6)), par(x, y, (-3, 6), (8, -6))) <= 2.0
bas(B, tik, h('#8fd45a'), 'yer_tamam', h('#dcf7b0')); bas(B, tik, h('#7d7466'), 'yer_yok', h('#a09684'))
s = Image.new('RGB', (8 * 170, 3 * 170), '#4a5a2a')
for i, ad in enumerate(S):
    a = Image.open(C + 'el_%s.png' % ad); a = a.resize((165, 165), 0); s.paste(a, (i % 8 * 170, i // 8 * 170), a)
for i, ad in enumerate(('yer_don', 'yer_tamam', 'yer_yok', 'yer_iptal')):
    a = Image.open(C + ad + '.png'); a = a.resize((a.width * 3, a.height * 3), 0); s.paste(a, (880 + i * 120, 345), a)
s.save('/tmp/gz/el_simge.png'); print(list(S))
