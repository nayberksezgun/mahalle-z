#!/usr/bin/env python3
"""Final: iskeledeki verici için kollu dinamo -> varliklar/verici.glb. Kullanım: python3 verici_model.py <ham.glb>; sonra nesne_hafiflet.py 14
vpDinamo: kök yerde, ön yüzü +z. vpKol: kök mil ekseninde, z ekseninde döner."""
import sys, math
from tesis_model import Voxel, hexc, CEL, KB, KOYU, V, yaz_glb
M = {}
v, L = V(.05)
for x in (-.3, .22): v.box(x, 0, -.22, x + .08, .62, -.14, '#5a5e58'); v.box(x, 0, .14, x + .08, .62, .22, '#5a5e58')
v.box(-.34, .3, -.2, .34, .35, .2, '#4a4e48')
v.box(-.36, .6, -.26, .36, 1.12, .2, KB('#4d5f4a', 3)); v.box(-.4, 1.1, -.3, .4, 1.17, .24, KOYU)
for i in range(-9, 10):      # öndeki yuvarlak dişli kapağı
    for j in range(-9, 10):
        r = math.hypot(i, j) * .025
        if r < .21: v.box(i * .025, .86 + j * .025, .2, i * .025 + .05, .91 + j * .025, .26, '#3a4238' if r < .16 else '#c9a23c')
v.box(.16, 1.17, -.1, .3, 1.27, .04, '#8d9296'); L.box(-.28, 1.0, .2, -.2, 1.07, .24, '#7af0a0')
v.box(.34, .5, -.25, .4, .72, -.19, '#17181a'); v.box(.34, .05, -.25, .4, .5, -.19, '#17181a'); v.box(.34, 0, -.6, .4, .06, -.19, '#17181a')
M['vpDinamo'], M['vpDinamoL'] = v, L
v = Voxel(.05); v.box(-.05, -.05, 0, .05, .05, .12, '#aab0b2'); v.box(-.05, 0, .06, .05, .3, .12, '#8d9296'); v.box(-.05, .25, .06, .05, .35, .3, '#8a4a2a'); M['vpKol'] = v
if __name__ == '__main__': yaz_glb({k: m for k, m in M.items() if m.v}, sys.argv[1])
