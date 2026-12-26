#!/usr/bin/env python3
"""Define haritası ikonu (32x32, 3x) -> varliklar/esya"""
import sys, os, glob; BD = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, BD)
from sprite_kit import Sprite, load_palette, preview_sheet
PAL = load_palette((glob.glob('/root/.claude/skills/synced/*/pixel-sprite/references/palettes/mahalle-z.json') + [BD + '/mahalle-z.json'])[0])
def harita():
    s = Sprite(32, 32, PAL)
    s.polygon([(5, 8), (26, 6), (27, 24), (6, 26)], "crm2")
    s.polygon([(6, 9), (15, 8), (15, 17), (6, 18)], "crm3")
    for x, y in ((5, 13), (5, 19), (26, 12), (27, 17), (12, 26), (20, 25), (11, 7), (19, 6)): s.set(x, y, None) if False else s.set(x, y, "crm1")
    s.path([(16, 7), (16, 25)], "crm1"); s.path([(6, 16), (27, 15)], "crm1")                       # kat izi
    for i, (x, y) in enumerate(((8, 22), (10, 21), (12, 20), (13, 18), (14, 16), (16, 14), (18, 14), (20, 13))):            # kesik yol
        if i % 2 == 0 or i > 5: s.set(x, y, "wd1"); s.set(x + 1, y, "wd1")
    for q in range(-2, 3):                                                                                                 # kırmızı çarpı
        for w in (0, 1): s.set(22 + q + w, 11 + q, "bld2"); s.set(22 + q + w, 11 - q, "bld2")
    s.path([(8, 12), (10, 10), (12, 12)], "wd1"); s.path([(11, 13), (13, 11), (14, 13)], "wd1")          # tepe
    s.path([(18, 21), (20, 20), (22, 21), (24, 20)], "wd1")                                              # su
    for x, y in ((7, 24), (25, 8), (24, 23), (9, 25)): s.set(x, y, "rope1")
    s.outline("out", lit="out_lit")
    g = Sprite(32, 32, PAL); bb = s.bbox(); g.ellipse((bb[0] + bb[2]) / 2, bb[3], (bb[2] - bb[0]) / 2 - 1, 1.6, "shadow", fill=True); g.paste(s, 0, 0); return g
s = harita(); print(s.check()); s.save(BD + '/../varliklar/esya/defineHaritasi.png', scale=3); preview_sheet([("define", s)], '/tmp/gz/ikon.png', scale=9)
