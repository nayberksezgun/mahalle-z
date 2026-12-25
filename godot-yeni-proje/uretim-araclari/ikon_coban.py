#!/usr/bin/env python3
"""Keçe çarık ve peynir ikonları (32x32, 3x) -> varliklar/esya"""
import sys, os; BD = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, BD)
from sprite_kit import Sprite, load_palette, preview_sheet
from ikon_un import golge, PAL
def cark():
    s = Sprite(32, 32, PAL)
    def tek(x, y, t):
        s.polygon([(x, y), (x + 5, y), (x + 6, y + 7), (x + 13, y + 9), (x + 14, y + 13), (x, y + 13)], t[1]); s.polygon([(x, y), (x + 3, y), (x + 3, y + 9), (x + 9, y + 11), (x, y + 11)], t[2])
        for q in range(x, x + 15): s.set(q, y + 13, t[0]); s.set(q, y + 14, "wd1")
        s.path([(x + 13, y + 9), (x + 15, y + 7), (x + 14, y + 6)], t[1])                 # kalkık burun
        for q in range(4): s.set(x + 5 + q, y + 4 + q, "bld1"); s.set(x + 3 + q, y + 6 + q, "crm3")       # bağcık
        for q in range(0, 6, 2): s.set(x + q, y, "crm3"); s.set(x + q, y + 1, t[0])
    tek(11, 5, ("rope0", "rope1", "rope2")); s.outline("out", lit="out_lit"); a = Sprite(32, 32, PAL); s2 = s; s = a; 
    def tek2(): pass
    t = ("rope1", "rope2", "rope3"); x, y = 3, 12; s.polygon([(x, y), (x + 5, y), (x + 6, y + 7), (x + 13, y + 9), (x + 14, y + 13), (x, y + 13)], t[1]); s.polygon([(x, y), (x + 3, y), (x + 3, y + 9), (x + 9, y + 11), (x, y + 11)], t[2])
    for q in range(x, x + 15): s.set(q, y + 13, t[0]); s.set(q, y + 14, "wd1")
    s.path([(x + 13, y + 9), (x + 15, y + 7), (x + 14, y + 6)], t[1])
    for q in range(4): s.set(x + 5 + q, y + 4 + q, "bld1"); s.set(x + 3 + q, y + 6 + q, "bld1")
    for q in range(0, 6, 2): s.set(x + q, y, "crm3"); s.set(x + q, y + 1, t[0])
    s.outline("out", lit="out_lit"); s2.paste(s); return golge(s2)
def peynir():
    s = Sprite(32, 32, PAL); s.polygon([(4, 18), (17, 9), (28, 15), (15, 24)], "crm3"); s.polygon([(4, 18), (15, 24), (15, 29), (4, 23)], "crm2"); s.polygon([(15, 24), (28, 15), (28, 20), (15, 29)], "crm1")
    for x, y in ((12, 17), (18, 14), (21, 17), (15, 20)): s.ellipse(x, y, 1.6, 1.1, "crm2", fill=True); s.set(x, y, "crm1")
    for x, y in ((7, 21), (11, 24), (19, 24), (24, 19), (22, 22)): s.set(x, y, "crm0")
    s.path([(4, 21), (15, 27), (28, 18)], "rope1"); s.path([(10, 14), (21, 20)], "rope1"); s.path([(10, 14), (10, 13)], "rope2"); s.outline("out", lit="out_lit"); return golge(s)
L = [("keceCarik", cark()), ("peynir", peynir())]
for a, s in L: print(a, s.check()['warnings']); s.save(BD + '/../varliklar/esya/%s.png' % a, scale=3)
preview_sheet(L, '/tmp/gz/ikon.png', scale=9)
