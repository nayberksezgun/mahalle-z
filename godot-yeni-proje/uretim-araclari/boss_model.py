#!/usr/bin/env python3
"""Bölüm sonu boss'larının eşyaları -> varliklar/boss.glb (kodlar/boss.gd). Aletler +z boyunca (elden dışarı), ağızları -y; diğerlerinin kökü yerde.
python3 boss_model.py <ham.glb> ; nesne_hafiflet.py 16 <ham> ../varliklar/boss.glb"""
import sys
from kamp_model import Voxel, odun, bez, IP
from voxel_modeller import hs, hexc, yaz_glb
def pas(a, b, s=0): return lambda i, j, k: hexc(b if hs(i // 2, j // 2, k // 2, s) > .72 else a) * (.86 + .16 * hs(i, j, k, s))


def satir():
    v = Voxel(.04); v.box(-.03, -.04, -.12, .03, .04, .3, odun(3, 2)); v.box(-.04, -.05, .28, .04, .05, .36, '#55595a')
    v.box(-.02, -.34, .36, .02, .1, .92, pas('#b4bbbe', '#7a4a34', 2)); v.box(-.02, -.38, .4, .02, -.34, .88, '#dfe5e6'); v.box(-.03, .0, .8, .03, .06, .86, '#1c1610')
    for z in (.44, .56, .72): v.box(-.03, -.38, z, .03, -.2 - (z > .6) * .06, z + .06, '#8f2620')
    return v


def fener():
    v = Voxel(.04); v.box(-.02, -.02, -.1, .02, .02, .5, pas('#5b5f60', '#6a4a34')); v.box(-.1, -.46, .38, .1, -.4, .58, '#3a3d3e'); v.box(-.1, -.1, .38, .1, -.04, .58, '#3a3d3e'); v.box(-.04, -.05, .44, .04, .02, .52, '#55595a')
    v.box(-.08, -.4, .4, .08, -.1, .56, '#ffdf8a')
    for x in (-.1, .06):
        for z in (.38, .54): v.box(x, -.42, z, x + .04, -.08, z + .04, '#2c2f30')
    return v


def sirik():
    """kaynakçının hamlacı"""
    v = Voxel(.04); v.box(-.03, -.03, -.15, .03, .03, .62, pas('#a0602c', '#5a3a22')); v.box(-.05, -.05, .1, .05, .05, .24, '#2c2f30'); v.box(-.05, -.05, .62, .05, .05, .74, '#c79a32'); v.box(-.02, -.02, .74, .02, .02, .82, '#7fd0ff')
    v.box(-.02, .03, -.1, .02, .16, -.02, '#b8382c')
    return v


def serum(kirik):
    v = Voxel(.05); m = '#b7bec2'
    if not kirik:
        for a, b in ((-.35, 0), (.3, 0), (0, -.35), (0, .3)): v.box(min(a, 0), 0, min(b, 0), max(a, 0) + .05, .06, max(b, 0) + .05, '#7f8a90')
        v.box(-.02, .05, -.02, .05, 2.0, .05, m); v.box(-.3, 1.95, -.02, .35, 2.0, .05, m)
        for x, c in ((-.32, '#7fb84a'), (.18, '#9ad05a')): v.box(x, 1.45, -.06, x + .18, 1.9, .08, c); v.box(x + .02, 1.7, .08, x + .16, 1.85, .1, '#e8efe0'); v.box(x + .06, 1.2, .0, x + .1, 1.45, .04, '#d8e6c8')
    else:
        v.box(-.8, .02, -.05, .9, .08, .02, m); v.box(.8, .02, -.3, .88, .08, .3, m); v.box(-.75, .0, .1, -.3, .1, .3, '#7fb84a'); v.box(-.5, .0, -.4, .1, .03, .5, '#8fbf4f')
        for i in range(8): v.box(-.9 + i * .2, 0, -.5 + hs(i, 1, 2) * .9, -.84 + i * .2, .05, -.44 + hs(i, 1, 2) * .9, '#dce8e0')
    return v


def lamba(yanik):
    """elle açılan inşaat projektörü: üç ayak, yana dönük kafa, kırmızı şalter"""
    v = Voxel(.05); m = pas('#d8a62c', '#7a5a34', 4); k = '#2c2f30'
    if not yanik:
        for x, z in ((-.5, -.4), (.5, -.4), (0, .55)): v.line((0, .9, 0), (x, .0, z), k); v.line((.05, .9, 0), (x + .05, .0, z), k); v.box(x - .08, 0, z - .08, x + .12, .05, z + .12, '#55595a')
        v.box(-.03, .85, -.03, .05, 1.9, .05, m); v.box(-.45, 1.75, -.12, .45, 2.35, .12, m); v.box(-.15, .95, .02, .15, 1.3, .14, '#55595a'); v.box(-.05, 1.1, .14, .05, 1.22, .2, '#c23a30')
    else: pass
    v.box(-.38, 1.82, .12, .38, 2.28, .16, '#fff2c0' if yanik else '#6a7276')
    return v


def vana():
    v = Voxel(.05); b = pas('#8a5a44', '#5c3a2a', 6); s = '#c23a30'
    v.box(-.18, 0, -.5, .18, .7, -.15, b); v.box(-.25, .0, -.55, .25, .1, -.1, '#55595a'); v.box(-.13, .35, -.2, .13, .62, .55, b); v.box(-.18, .3, .5, .18, .67, .6, '#7f8a90'); v.box(-.18, .7, -.42, .18, .95, -.22, b)
    v.box(-.03, .95, -.35, .03, 1.15, -.29, '#7f8a90'); v.box(-.3, 1.15, -.35, .3, 1.21, -.29, s); v.box(-.03, 1.15, -.62, .03, 1.21, -.02, s); v.box(-.3, 1.15, -.55, -.24, 1.21, -.1, s); v.box(.24, 1.15, -.55, .3, 1.21, -.1, s); v.box(-.24, 1.15, -.62, .24, 1.21, -.56, s); v.box(-.24, 1.15, -.08, .24, 1.21, -.02, s)
    return v


def zirh(q):
    """gövdeye kaynatılmış saç levha: 0 göğüs, 1 sırt, 2 omuzlar"""
    v = Voxel(.04); r = pas('#8b9398', '#8a5434', 7 + q)
    if q < 2: s = 1 if q == 0 else -1; v.box(-.3, 1.0, min(s * .2, s * .27), .3, 1.5, max(s * .2, s * .27), r); [v.box(x, y, min(s * .27, s * .3), x + .05, y + .05, max(s * .27, s * .3), '#3a3d3e') for x in (-.27, .22) for y in (1.03, 1.42)]; v.box(-.3, 1.22, min(s * .27, s * .3), .3, 1.27, max(s * .27, s * .3), '#c8742c')
    else: [v.box(x, 1.4, -.2, x + .26, 1.6, .2, r) for x in (-.52, .26)]; [v.box(x, 1.5, -.05, x + .06, 1.72, .02, '#7f8a90') for x in (-.42, .36)]
    return v


if __name__ == '__main__':
    yaz_glb({'tool_bsSatir': satir(), 'tool_bsFener': fener(), 'tool_bsHamlac': sirik(), 'bsSerum': serum(0), 'bsSerumK': serum(1), 'bsLamba': lamba(0), 'bsLambaL': lamba(1), 'bsVana': vana(), 'bsZirh0': zirh(0), 'bsZirh1': zirh(1), 'bsZirh2': zirh(2)}, sys.argv[1])
