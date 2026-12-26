#!/usr/bin/env python3
"""Zombi kıyafet maskeleri: her zombi dokusunda üst, alt, ayakkabı, saç bölgesini ve gövdedeki yeri çıkarır -> varliklar/karakterler/zmaske_<tür>.png
R: bölge (0 ten, 60 üst, 120 alt, 180 ayak, 240 saç/başlık) · G: göreli parlaklık · B: gövdede x (128 = orta) · A: gövdede y. Kullanım: python3 zombi_maske.py"""
import json, struct, os, numpy as np
from PIL import Image, ImageFilter
B = os.path.dirname(os.path.abspath(__file__)) + '/../varliklar/karakterler/'
CT = {5120: 'i1', 5121: 'u1', 5122: '<i2', 5123: '<u2', 5125: '<u4', 5126: '<f4'}; NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}
for tur in ('normal', 'kosan', 'zirhli', 'zehir'):
    b = open(B + 'zombi_%s.glb' % tur, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); bn = b[28 + n:]
    def acc(i):
        a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; t = np.dtype(CT[a['componentType']]); c = NC[a['type']]; r = np.frombuffer(bn, t, a['count'] * c, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, c).astype(float)
        return r / np.iinfo(t).max if a.get('normalized') else r
    p = j['meshes'][0]['primitives'][0]['attributes']; P, U = acc(p['POSITION']), acc(p['TEXCOORD_0'])
    im = Image.open(B + 'zombi_%s_zombi_%s_tex.jpg' % (tur, tur)).convert('RGB'); W, H = 768, 512; k = np.asarray(im.resize((W, H), Image.BOX)).astype(float)
    uu, vv = np.meshgrid((np.arange(W) + .5) / W, (np.arange(H) + .5) / H); X = np.zeros((H, W)); Y = np.zeros((H, W))
    for m, mm in ((U[:, 0] < .5, uu < .5), (U[:, 0] >= .5, uu >= .5)):
        A = np.c_[U[m], np.ones(m.sum())]; M = np.linalg.lstsq(A, P[m], rcond=None)[0]; q = np.c_[uu[mm], vv[mm], np.ones(mm.sum())] @ M; X[mm], Y[mm] = q[:, 0], q[:, 1]
    print(tur, 'y', P[:, 1].min().round(3), P[:, 1].max().round(3), 'x', P[:, 0].min().round(3), P[:, 0].max().round(3))
    r, g, bb = k[..., 0], k[..., 1], k[..., 2]; L = k @ [.3, .59, .11]; ax = np.abs(X)
    ten = (g > bb * 1.10) & (g >= r * .97) & (L > 74) if tur != 'zirhli' else ((g > bb * 1.16) & (g >= r) & (L > 118))
    if tur == 'zehir': ten = (g > r * 1.12) & (g > bb * 1.25)
    ten |= (k.max(-1) - k.min(-1) < 60) & (L > 165) & (Y > .22)
    bas = Y > .235; R = np.full((H, W), 60); R[Y < -.05] = 120; R[Y < -.385] = 180
    R[bas] = 0; sac = bas & (((r > g * 1.04) | (L < 62)) & (Y > np.where(uu < .5, .405, .28))); R[sac] = 240
    if tur == 'zirhli': R[bas & (Y > .345)] = 240
    kol = (ax > .20) & (Y < .02) & ~bas; R[kol] = np.where(ten[kol], 0, 60)
    R[ten & ~bas] = 0
    im2 = Image.fromarray(R.astype(np.uint8)).filter(ImageFilter.MedianFilter(5)); R = np.asarray(im2).copy()
    G = np.zeros((H, W))
    for z in (60, 120, 180, 240):
        for yr in (uu < .5, uu >= .5):
            m = (R == z) & yr
            if m.sum() > 50: G[m] = L[m] / np.median(L[m])
    o = np.dstack([R, np.clip(G * 100, 0, 255), np.clip(X * 200 + 128, 0, 255), np.clip((Y + .5) * 250, 1, 255)]).astype(np.uint8)
    Image.fromarray(o, 'RGBA').save(B + 'zmaske_%s.png' % tur)
    Image.fromarray(np.dstack([R, np.clip(G * 100, 0, 255), R * 0]).astype(np.uint8)).save('/tmp/zk/%s.png' % tur)
