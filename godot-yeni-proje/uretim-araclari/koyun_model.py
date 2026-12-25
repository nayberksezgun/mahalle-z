#!/usr/bin/env python3
"""Koyun -> varliklar/koyun.glb + veri/hayvanlar.json içine 'koyun'. Kullanım: python3 koyun_model.py <ham.glb>; sonra nesne_hafiflet.py"""
import sys, json
import hayvanlar as A
from hayvanlar import E, K, ekle, hs, hexc, GOZ
def koyun():
    b, l, d = '#d9d2bd', '#eee8d6', '#33291f'; R = .045
    def boya(x, y, z, c, h):
        if h == b: c = c * (.80 + .30 * hs(int(x * 11 + 50), int(y * 11), int(z * 11 + 50), 9)) * (.80 if y < .42 else 1)
        return c
    ekle('koyun', 'g', [E((0, .58, -.12), (.30, .27, .40), b), E((0, .62, .16), (.27, .27, .28), b), E((0, .74, -.02), (.22, .16, .36), l), E((0, .60, -.50), (.07, .10, .07), b)], (0, 0, 0), r=R, boya=boya)
    ekle('koyun', 'b', [E((0, .84, .40), (.12, .13, .14), d), K((0, .80, .46), (0, .70, .62), .085, .06, d), E((0, .95, .36), (.12, .08, .11), b), K((.10, .86, .38), (.24, .80, .36), .045, .03, d), E((.075, .84, .50), (.022, .025, .028), GOZ), E((0, .60, .40), (.05, .06, .05), '#c9982c')], (0, .72, .30), r=R, boya=boya)
    A.AYN = False
    ekle('koyun', 'o', [K((0, .40, .18), (0, .06, .18), .055, .042, d)], (0, .40, .18), r=R); ekle('koyun', 'a', [K((0, .40, -.30), (0, .06, -.30), .06, .042, d)], (0, .40, -.30), r=R); A.AYN = True
    A.J['koyun']['bx'] = [.14, .15]
koyun(); A.yaz_glb(A.M, sys.argv[1]); p = '../veri/hayvanlar.json'; j = json.load(open(p)); j['koyun'] = {a: [round(q, 4) for q in v] for a, v in A.J['koyun'].items()}; json.dump(j, open(p, 'w'), separators=(',', ':'))
