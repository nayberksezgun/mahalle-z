#!/usr/bin/env python3
"""Yan bölge ödülleri (32x32, 3x) -> varliklar/esya: el sireni, asker yeleği, yaban dişi, kamış nefeslik, ıhlamur"""
import sys, os; BD = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, BD)
from sprite_kit import Sprite, load_palette, preview_sheet
from ikon_un import golge, PAL
def siren():
    s = Sprite(32, 32, PAL); s.polygon([(5, 14), (12, 11), (12, 23), (5, 27)], "bld2"); s.polygon([(5, 14), (8, 13), (8, 25), (5, 27)], "rst2"); s.line(4, 13, 4, 28, "crm3"); s.line(3, 14, 3, 27, "crm2")   # boru
    s.polygon([(12, 11), (22, 11), (22, 23), (12, 23)], "bld1"); s.polygon([(12, 11), (22, 11), (22, 15), (12, 15)], "bld2"); s.line(12, 11, 21, 11, "rst2"); s.polygon([(14, 17), (20, 17), (20, 20), (14, 20)], "crm2"); s.set(15, 18, "crm3")
    s.polygon([(13, 23), (15, 23), (14, 28), (12, 28)], "met1"); s.polygon([(19, 23), (21, 23), (22, 28), (20, 28)], "met1")
    s.path([(22, 17), (26, 17), (26, 9), (28, 9)], "met2"); s.path([(22, 18), (27, 18)], "met1"); s.polygon([(26, 5), (29, 5), (29, 9), (26, 9)], "wd2"); s.set(26, 5, "wd3")
    s.outline("out", lit="out_lit"); return golge(s)
def yelek():
    s = Sprite(32, 32, PAL); s.polygon([(8, 6), (12, 4), (13, 8), (19, 8), (20, 4), (24, 6), (25, 13), (27, 15), (26, 27), (6, 27), (5, 15), (7, 13)], "olv1"); s.polygon([(8, 6), (12, 4), (13, 9), (15, 10), (15, 27), (6, 27), (5, 15), (7, 13)], "olv2")
    for y in (13, 16): s.line(8, y, 24, y, "olv0")
    for x in (8, 14, 20): s.polygon([(x, 19), (x + 4, 19), (x + 4, 25), (x, 25)], "olv2" if x < 20 else "olv1"); s.line(x, 19, x + 4, 19, "olv3"); s.line(x, 21, x + 4, 21, "olv0"); s.line(x + 4, 20, x + 4, 25, "olv0")
    s.line(9, 6, 12, 5, "olv3"); s.outline("out", lit="out_lit"); return golge(s)
def dis():
    s = Sprite(32, 32, PAL); s.path([(6, 6), (11, 11), (17, 12), (24, 9), (27, 5)], "rope1"); s.path([(6, 7), (11, 12), (17, 13), (24, 10), (27, 6)], "rope2")
    s.polygon([(13, 11), (20, 11), (20, 16), (18, 22), (12, 27), (7, 28), (11, 24), (13, 18)], "crm2"); s.polygon([(13, 11), (16, 11), (16, 17), (13, 23), (8, 27), (11, 24), (13, 18)], "crm3"); s.path([(20, 15), (18, 21), (13, 26)], "crm1"); s.polygon([(12, 10), (21, 10), (21, 13), (12, 13)], "bld1"); s.line(12, 10, 20, 10, "bld2"); s.set(15, 12, "crm2"); s.set(18, 12, "crm2"); s.outline("out", lit="out_lit"); return golge(s)
def kamis():
    s = Sprite(32, 32, PAL)
    for d, t in ((0, ("rope1", "rope2", "rope3")), (5, ("wd1", "rope1", "rope2"))): s.stroke([(6 + d, 27), (20 + d, 4)], 4, lambda st, u, t=t: "wd1" if int(st) % 8 == 0 else (t[2] if u < -.3 else t[1] if u < .4 else t[0]))
    s.stroke([(9, 18), (19, 22)], 3, lambda st, u: "bld2" if int(st) % 3 else "bld1"); s.stroke([(15, 9), (25, 13)], 3, lambda st, u: "bld2" if int(st) % 3 else "bld1"); s.outline("out", lit="out_lit"); return golge(s)
def ihlamur():
    s = Sprite(32, 32, PAL); s.polygon([(8, 12), (22, 12), (20, 27), (10, 27)], "rst2"); s.polygon([(8, 12), (12, 12), (13, 27), (10, 27)], "rst3"); s.polygon([(18, 13), (22, 13), (20, 27), (17, 27)], "rst1"); s.ellipse(15, 12, 7, 2, "crm3", fill=True); s.ellipse(15, 12, 5, 1, "rst2", fill=True)
    s.path([(22, 15), (26, 16), (26, 21), (21, 23)], "crm2"); s.path([(22, 16), (25, 17), (25, 20), (21, 22)], "crm3")
    for x, y in ((11, 8), (12, 6), (11, 4), (17, 8), (18, 6), (17, 4)): s.set(x, y, "crm3")
    s.ellipse(17, 11, 2, 1, "olv2", fill=True); s.set(18, 10, "olv3"); s.outline("out", lit="out_lit"); return golge(s)
L = [("elSireni", siren()), ("askerYelek", yelek()), ("yabanDisi", dis()), ("kamisNefes", kamis()), ("ihlamur", ihlamur())]
for a, s in L: print(a, s.check().get('warnings')); s.save(BD + '/../varliklar/esya/%s.png' % a, scale=3)
preview_sheet(L, '/tmp/gz/ikon.png', scale=9)
