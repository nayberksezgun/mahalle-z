#!/usr/bin/env python3
"""İş tahtası ikonu (32x32, 3x) -> varliklar/esya/ib_istahta.png"""
import sys, os, glob; BD = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [BD] + glob.glob('/root/.claude/skills/synced/*/pixel-sprite/scripts')
from sprite_kit import Sprite, load_palette, preview_sheet
PAL = load_palette((glob.glob('/root/.claude/skills/synced/*/pixel-sprite/references/palettes/mahalle-z.json') + [BD + '/mahalle-z.json'])[0])
s = Sprite(32, 32, PAL)
def kutu(x0, y0, x1, y1, r):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1): s.set(x, y, r)
for x in (5, 24): kutu(x, 9, x + 1, 28, "wd2"); kutu(x + 1, 9, x + 1, 28, "wd1")
kutu(4, 8, 27, 21, "wd2")
for y in (12, 16, 20): kutu(5, y, 26, y, "wd1")
kutu(4, 8, 27, 8, "wd3")
for q in range(3): kutu(2 + (q == 0), 4 + q, 29 - (q == 0), 4 + q, ("wd3", "wd2", "wd1")[q])
for x, y, w, h in ((7, 10, 5, 7), (14, 10, 4, 4), (20, 11, 5, 6), (13, 16, 6, 4)):
    kutu(x, y, x + w - 1, y + h - 1, "crm3"); kutu(x + w - 1, y + 1, x + w - 1, y + h - 1, "crm2"); s.set(x + w // 2, y, "bld2")
    for r in range(y + 2, y + h - 1, 2): kutu(x + 1, r, x + w - 3, r, "crm1")
s.outline("out", lit="out_lit")
g = Sprite(32, 32, PAL); g.ellipse(16, 29, 12, 1.6, "shadow", fill=True); g.paste(s, 0, 0); print(g.check())
g.save(BD + '/../varliklar/esya/ib_istahta.png', scale=3); preview_sheet([("istahta", g)], '/tmp/gz/ikon.png', scale=9)
