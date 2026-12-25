#!/usr/bin/env python3
"""Un bombası ve ekmek ikonları (32x32, 3x büyütülür) -> varliklar/esya"""
import sys, os; BD = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, BD)
from sprite_kit import Sprite, load_palette, preview_sheet
import glob
PAL = load_palette((glob.glob('/root/.claude/skills/synced/*/pixel-sprite/references/palettes/mahalle-z.json') + [BD + '/mahalle-z.json'])[0])
def golge(s):
    g = Sprite(32, 32, PAL); bb = s.bbox(); g.ellipse((bb[0] + bb[2]) / 2, bb[3], (bb[2] - bb[0]) / 2 - 1, 1.6, "shadow", fill=True); g.paste(s); return g
def un():
    s = Sprite(32, 32, PAL)
    s.ellipse(15, 20, 9, 8, "crm2", fill=True); s.polygon([(8, 16), (12, 10), (18, 10), (22, 16)], "crm2")
    s.ellipse(12, 18, 5, 5, "crm3", fill=True)
    for x, y in ((21, 17), (22, 19), (22, 21), (21, 23), (20, 25), (18, 26), (16, 27), (14, 27), (20, 21), (19, 24), (17, 25), (12, 26)): s.set(x, y, "crm1")
    for x in range(9, 22, 3): s.set(x, 22, "crm1")                       # dikiş izi
    s.stroke([(11, 11), (19, 11)], 3, lambda st, u: "rope1" if int(st) % 3 == 0 else "rope2"); s.polygon([(12, 9), (10, 5), (14, 7), (17, 5), (19, 9)], "crm2"); s.set(13, 7, "crm3"); s.set(17, 7, "crm1"); s.set(18, 8, "crm1")
    s.path([(16, 6), (19, 3), (23, 3), (25, 5)], "rope1"); s.path([(16, 7), (19, 4), (23, 4)], "rope0")   # fitil
    for x, y in ((12, 20), (13, 19), (14, 20), (13, 21), (17, 20), (18, 19), (19, 20), (18, 21)): s.set(x, y, "rst1")      # damga
    s.outline("out", lit="out_lit"); s = golge(s)
    for x, y, c in ((26, 5, "rst3"), (27, 4, "crm3"), (27, 6, "crm3"), (28, 5, "rst2"), (26, 3, "rst2"), (26, 7, "rst2")): s.set(x, y, c)
    return s
def ekmek():
    s = Sprite(32, 32, PAL)
    s.ellipse(16, 18, 12, 7, "wd2", fill=True); s.ellipse(15, 16, 10, 5, "wd3", fill=True); s.ellipse(13, 15, 6, 2, "rope3", fill=True)
    for x in range(6, 27): s.set(x, 23 - (abs(x - 16) // 5), "wd1")
    for q in (9, 14, 19): s.stroke([(q, 19), (q + 4, 12)], 2, lambda st, u: "crm3" if u < 0 else "rope3"); s.set(q + 4, 14, "wd1"); s.set(q + 3, 17, "wd1"); s.set(q + 2, 19, "wd1")
    for x, y in ((8, 17), (24, 17), (23, 20), (12, 21), (18, 22)): s.set(x, y, "wd1")
    s.outline("out", lit="out_lit"); return golge(s)
L = [("unBomba", un()), ("ekmek", ekmek())]
for a, s in L: print(a, s.check()); s.save(BD + '/../varliklar/esya/%s.png' % a, scale=3)
preview_sheet(L, '/tmp/gz/ikon.png', scale=9)
