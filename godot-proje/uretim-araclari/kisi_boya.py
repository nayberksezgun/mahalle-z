#!/usr/bin/env python3
"""Var olan kişiden giysisi başka renkte yeni kişi üretir (glb dokusu + konuşma portresi). Kullanım: python3 kisi_boya.py"""
import json, struct, io, os, colorsys, numpy as np
from PIL import Image
V = os.path.dirname(os.path.abspath(__file__)) + '/../varliklar/'
def boya(im, kural):
    a = np.asarray(im.convert('RGBA')).astype(float) / 255; r, g, b = a[..., 0], a[..., 1], a[..., 2]; mx = a[..., :3].max(-1); mn = a[..., :3].min(-1); d = mx - mn + 1e-6
    h = np.where(mx == r, ((g - b) / d) % 6, np.where(mx == g, (b - r) / d + 2, (r - g) / d + 4)) / 6; s = d / (mx + 1e-6)
    out = a.copy()
    for (h0, h1, s0, v0, v1), hedef, guc in kural:
        m = (((h >= h0) & (h <= h1)) if h0 <= h1 else ((h >= h0) | (h <= h1))) & (s >= s0) & (mx >= v0) & (mx <= v1); t = np.array([int(hedef[i:i + 2], 16) / 255 for i in (1, 3, 5)]); c = t * (mx[..., None] * guc); out[..., :3] = np.where(m[..., None], np.clip(c, 0, 1), out[..., :3])
    return Image.fromarray((out * 255).astype('uint8'), 'RGBA')
def yap(src, ad, kural):
    b = open(V + 'karakterler/%s.glb' % src, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); bn = b[28 + n:]; k = j['images'][0]['bufferView']; ob = bytearray()
    for i, v in enumerate(j['bufferViews']):
        o = v.get('byteOffset', 0); q = bn[o:o + v['byteLength']]
        if i == k: im = boya(Image.open(io.BytesIO(q)), kural).convert('RGB'); f = io.BytesIO(); im.save(f, 'JPEG', quality=93); q = f.getvalue(); im.save('/tmp/gz/tex_%s.png' % ad)
        while len(ob) % 4: ob.append(0)
        v['byteOffset'] = len(ob); v['byteLength'] = len(q); ob.extend(q)
    while len(ob) % 4: ob.append(0)
    j['buffers'][0]['byteLength'] = len(ob); s = json.dumps(j, separators=(',', ':')).replace(src, ad).encode(); s += b' ' * (-len(s) % 4)
    open(V + 'karakterler/%s.glb' % ad, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(s) + len(ob)) + struct.pack('<I4s', len(s), b'JSON') + s + struct.pack('<I4s', len(ob), b'BIN\0') + bytes(ob))
    boya(Image.open(V + 'arayuz/yuz/%s.png' % src), kural).save(V + 'arayuz/yuz/%s.png' % ad)
    for y in ('karakterler/%s.glb.import', 'arayuz/yuz/%s.png.import'): open(V + y % ad, 'w').write(''.join(l for l in open(V + y % src).read().replace(src, ad).splitlines(1) if not l.startswith('uid=')))
if __name__ == '__main__':
    yap('npc_perihan_k', 'npc_ayse_k', [((.02, .12, .62, .35, 1), '#8a5a86', 1.0), ((.55, .72, .2, .1, .8), '#4a5a48', 1.5)])
    yap('npc_remzi_e', 'npc_fikret_e', [((.5, .75, .12, .08, .7), '#b87a5a', 1.35)])
    yap('npc_orhan_e', 'npc_nafiz_e', [((.13, .48, .1, .05, .7), '#d08a4a', 1.25)])
