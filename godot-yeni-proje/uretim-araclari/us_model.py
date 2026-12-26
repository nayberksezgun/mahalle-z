#!/usr/bin/env python3
"""Oyuncunun üssü büyüdükçe kurulanlar -> varliklar/us.glb (kodlar/us.gd koyar). Kök: yapının ortası, önü +z.
python3 us_model.py <ham.glb> ; sonra nesne_hafiflet.py <ham> <hedef> 16"""
import sys
from kamp_model import Voxel, odun, bez, IP
from voxel_modeller import hs, hexc, yaz_glb


def is_tahtasi():
    """üstü saçaklı iş tahtası: çiviyle tutturulmuş kâğıtlar, iple birbirine bağlı"""
    v = Voxel(.05)
    for x in (-.85, .75): v.box(x, 0, -.05, x + .1, 1.9, .05, odun(2, 1))
    v.box(-.95, .0, -.12, -.65, .12, .12, '#8b8a84'); v.box(.65, .0, -.12, .95, .1, .12, '#7a7974')
    v.box(-.75, .7, -.05, .75, 1.65, .0, odun(5, 0))
    for y in (.65, 1.65): v.box(-.8, y, -.05, .8, y + .05, .05, odun(7, 0))
    for q in range(6): v.box(-1.05, 1.95 - q * .05, -.1 + q * .08, 1.05, 2.02 - q * .05, .0 + q * .08, bez('#7a5636' if q % 2 else '#6a4a2e', q))
    v.box(-1.05, 1.9, -.25, 1.05, 1.95, -.05, bez('#5c3f27', 8))
    K = [(-.65, 1.2, .3, .35, '#efe4c4'), (-.25, 1.3, .25, .25, '#e3d2a2'), (.1, 1.15, .3, .4, '#f3ead2'), (.5, 1.3, .2, .25, '#d9b8a0'), (-.6, .8, .25, .3, '#e6dab4'), (-.2, .85, .35, .3, '#f3ead2'), (.3, .8, .35, .25, '#c9d3c0')]
    for q, (x, y, w, h, c) in enumerate(K):
        v.box(x, y, .0, x + w, y + h, .03, c); v.box(x + w / 2 - .02, y + h - .06, .03, x + w / 2 + .03, y + h - .01, .06, '#b8382c')
        for r in range(int(h / .1) - 1): v.box(x + .05, y + .05 + r * .1, .03, x + w - .05 - (.05 if (r + q) % 2 else 0), y + .08 + r * .1, .04, '#6a5a48')
    v.box(.78, .95, .03, .9, 1.2, .15, '#c79a32'); v.box(.82, .9, .06, .86, .95, .1, '#7a5a1c')      # çağırma çanı
    return v


def cadir():
    """yamalı muşambadan iki kişilik barınak"""
    v = Voxel(.05); X, D, H = 1.05, .95, 1.55; n = int(X / .05); R = ['#6f7a52', '#7d8660', '#8a6f4c', '#5f6b4a']
    B = lambda i, j, k: hexc(R[int(hs((i + 40) // 9, (k + 40) // 8, 3) * 4)]) * (.86 + .16 * round(hs(i // 4, j // 3, k // 5, 2) * 3) / 3)
    for a in range(n + 1):
        y = H * a / n; x = X - a * .05
        for s in (-1, 1): v.box(s * x - (.05 if s > 0 else 0), max(0, y - .08), -D, s * x + (.05 if s < 0 else 0), y + .05, D, B)
    for a in range(n - 1): y = H * a / n; v.box(-X + a * .05, y, -D, X - a * .05, y + .08, -D + .05, bez('#5c6444', 4))
    for z in (-D - .05, D): v.box(-.05, 0, z, .05, H + .1, z + .05, odun(3, 1))
    for s in (-1, 1): v.line((s * X, .1, D), (s * (X + .3), 0, D + .2), '#b09468'); v.box(s * .8 - .1, .05, D - .02, s * .8 + .15, .35, D + .05, bez('#8a9166', 6))
    v.box(-.55, .02, -.8, -.05, .14, .7, bez('#8a4a3e', 7)); v.box(.05, .02, -.8, .55, .14, .7, bez('#4f6a7a', 8)); v.box(-.5, .14, -.8, -.1, .24, -.5, '#e2dcc6'); v.box(.1, .14, -.8, .5, .24, -.5, '#d8cfb4')
    v.box(-.3, .7, D + .03, .02, .98, D + .06, bez('#b8382c', 9))
    return v


def ambar():
    """yan çatılı erzak ambarı: sandıklar, çuvallar, bidon"""
    v = Voxel(.05); X, D = 1.1, .6
    for x in (-X, X - .1): v.box(x, 0, D - .1, x + .1, 1.35, D, odun(1, 1)); v.box(x, 0, -D, x + .1, 1.75, -D + .1, odun(2, 1))
    v.box(-X, 0, -D, X, 1.6, -D + .05, odun(4, 0))
    for q in range(26): z = -D - .1 + q * .05; y = 1.78 - q * .017; v.box(-X - .1, y, z, X + .1, y + .06, z + .05, bez('#7d8487' if (q // 2) % 2 else '#6c7376', 5))
    for x, z, w, h, s in ((-.95, -.45, .55, .45, 1), (-.9, -.4, .45, .85, 2), (-.3, -.45, .5, .4, 3)): v.box(x, h - .4 if h > .5 else 0, z, x + w, h, z + .5, odun(10 + s, 0)); v.box(x, h - .22, z + .48, x + w, h - .17, z + .52, '#55595a')
    for x, z in ((.3, -.35), (.65, -.3), (.45, .0)): v.box(x - .15, 0, z - .12, x + .18, .4, z + .18, bez('#b9a071', int(x * 10))); v.box(x - .08, .4, z - .05, x + .1, .5, z + .1, bez('#a08a5e', 3))
    v.cyl(-.55, .0, .3, .2, .6, '#3f6a86') if hasattr(v, 'cyl') else v.box(-.75, 0, .1, -.35, .6, .5, '#3f6a86')
    v.box(-.78, .2, .08, -.32, .25, .52, '#2c4c62'); v.box(-.1, 0, .1, .15, .2, .35, '#c8563a')
    return v


def bayrak():
    """kumaş parçalarından dikilmiş üs bayrağı"""
    v = Voxel(.05); v.box(-.05, 0, -.05, .05, 4.3, .05, odun(3, 1)); v.box(-.1, 4.3, -.1, .1, 4.4, .1, '#c79a32')
    for q in range(5): v.box(-.35 + q * .04, 0, -.3 + q * .04, .35 - q * .04, .08 + q * .07, .3 - q * .04, '#8b8a84' if q % 2 else '#76756f')
    C = ['#b8382c', '#e2d3a4', '#3f7a86', '#d98a2c']
    for i in range(30):
        w = round(.05 * __import__('math').sin(i * .42) / .05) * .05
        for j in range(4): v.box(.05 + i * .05, 3.2 + j * .25, w - .025, .1 + i * .05, 3.45 + j * .25, w + .025, lambda *_, q=hexc(C[(i // 8 + j) % 4]) * (.88 + .12 * hs(i // 2, j, 2)): q)
    return v


if __name__ == '__main__':
    yaz_glb({'isTahta': is_tahtasi(), 'usCadir': cadir(), 'usAmbar': ambar(), 'usBayrak': bayrak()}, sys.argv[1])
