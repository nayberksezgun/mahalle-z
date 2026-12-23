"""Pilot Rasim portresi: deri uçuş başlığı, alna kaldırılmış gözlük, kır sakal, yünlü yaka -> varliklar/arayuz/yuz/rasim_e.png"""
from PIL import Image
D = '../varliklar/arayuz/yuz/'
im = Image.open(D + 'npc_hasan_e.png').convert('RGBA'); p = im.load()
def h(s): return tuple(int(s[i:i+2], 16) for i in (1, 3, 5)) + (255,)
for y in range(22):                                   # eski kasketi sil
    for x in range(54): p[x, y] = (0, 0, 0, 0)
L = ['#3a2214', '#5a3820', '#744a2b', '#8f6038']
def deri(x, y):
    k = 2 if x < 24 else 1
    if y < 11 or x in (17, 18, 24): k += 1
    if x > 33: k -= 1
    return h(L[max(0, min(3, k - ((x * 7 + y * 3) % 5 == 0)))])
gen = {8: (20, 33), 9: (18, 35), 10: (16, 37), 11: (15, 38)}
for y in range(8, 23):
    a, b = gen.get(y, (14, 39))
    for x in range(a, b + 1): p[x, y] = h('#24150c') if x in (a, b) or y == 8 else deri(x, y)
for x in range(16, 38): p[x, 22] = h('#4a2d18')
for y in range(23, 37):                               # kulak kapakları
    for x in range(35, 40): p[x, y] = h('#24150c') if x == 39 or y == 36 else deri(x, y)
    for x in range(13, 16): p[x, y] = h('#24150c') if x == 13 or y == 36 else deri(x, y)
for y in (15, 16): 
    for x in range(14, 40): p[x, y] = h('#1d1a18')     # gözlük kayışı
for cx in (20, 30):                                   # camlar
    for y in range(12, 20):
        for x in range(cx - 4, cx + 5):
            r = ((x - cx) ** 2 + ((y - 15.5) * 1.08) ** 2) ** .5
            if r <= 4.5: p[x, y] = h('#b08a4a') if r > 3.3 else h('#dfe9d8' if (x - cx) + (y - 15) < -2 else ('#7fa39a' if x < cx + 2 else '#567a74'))
for y in range(23, 42):                               # sakal kırlaşsın
    for x in range(16, 36):
        r, g, b, a = p[x, y]
        if a and max(r, g, b) < 125 and y > 30: v = (r + g + b) // 3 + 38; p[x, y] = (v + 6, v + 2, v - 4, 255)
for y in range(39, 46):                               # yünlü yaka
    for x in list(range(10, 20)) + list(range(33, 43)):
        if p[x, y][3] and (y > 40 or x in (17, 18, 19, 33, 34, 35)): p[x, y] = h(['#d8c8a4', '#c2ae86', '#e6d9ba'][(x * 5 + y * 3) % 3])
im.save(D + 'rasim_e.png')
