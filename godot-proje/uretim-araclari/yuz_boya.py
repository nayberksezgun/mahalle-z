#!/usr/bin/env python3
"""Oynanabilir 12 karakterin yüzünü dokunun üstünde boyar: üzgün/kapalı ağızlar düz ya da hafif gülümser, kaş ve göz düzeni.
Önden bakışta her noktanın hangi dokuya düştüğü bulunur, o noktalar boyanır. karakterler/*.glb ve kiyafet/bas_*.glb birlikte değişir.
Kullanım: yuz_boya.py bak -> /tmp/gz/yb.png (ızgaralı) · yuz_boya.py boya (kaynak: /tmp/yuz_eski/ yedeği)"""
import json, struct, sys, io, os, shutil
import numpy as np
from PIL import Image, ImageDraw
V = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'varliklar'); ES = '/tmp/yuz_eski'
M = ['itfaiyeci', 'doktor', 'insaat', 'asker', 'ciftci', 'issiz']
CT = {5121: 'u1', 5123: '<u2', 5125: '<u4', 5126: '<f4'}; NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}


class G:
    def __init__(s, yol):
        s.yol = yol; b = open(yol, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; s.j = json.loads(b[20:20 + n]); s.b = b[28 + n:]
        p = s.j['meshes'][0]['primitives'][0]; s.P = s.acc(p['attributes']['POSITION']); s.U = s.acc(p['attributes']['TEXCOORD_0']); s.T = s.acc(p['indices']).astype(int).reshape(-1, 3)
        v = s.j['bufferViews'][s.j['images'][0]['bufferView']]; s.im = Image.open(io.BytesIO(s.b[v.get('byteOffset', 0):v.get('byteOffset', 0) + v['byteLength']])).convert('RGB')
        if (s.U > 1.01).any(): s.U = s.U / 65535

    def acc(s, i):
        a = s.j['accessors'][i]; v = s.j['bufferViews'][a['bufferView']]; t = np.dtype(CT[a['componentType']]); c = NC[a['type']]; o = v.get('byteOffset', 0) + a.get('byteOffset', 0); st = v.get('byteStride', 0) or t.itemsize * c
        raw = np.frombuffer(s.b, 'u1', st * (a['count'] - 1) + t.itemsize * c, o); ix = np.arange(a['count'])[:, None] * st + np.arange(t.itemsize * c); r = raw[ix].copy().view(t).reshape(-1, c).astype(float)
        return r / np.iinfo(t).max if a.get('normalized') else r

    def duzle(s, m):
        """seçilen köşelerin normali öne baksın (kırık çene gölgesi gitsin)"""
        a = s.j['accessors'][s.j['meshes'][0]['primitives'][0]['attributes']['NORMAL']]; v = s.j['bufferViews'][a['bufferView']]; o = v.get('byteOffset', 0) + a.get('byteOffset', 0); b = bytearray(s.b)
        flo = a['componentType'] == 5126; st = v.get('byteStride', 0) or (12 if flo else 4); n = struct.pack('<3f', 0, .10, .995) if flo else struct.pack('3b', 0, 13, 126)
        for i in np.flatnonzero(m): b[o + i * st:o + i * st + len(n)] = n
        s.b = bytes(b)

    def kaydet(s, yol):
        o = io.BytesIO(); s.im.save(o, 'JPEG', quality=93, subsampling=0); d = o.getvalue(); vi = s.j['images'][0]['bufferView']; parca = []; off = 0
        for i, v in enumerate(s.j['bufferViews']):
            q = d if i == vi else s.b[v.get('byteOffset', 0):v.get('byteOffset', 0) + v['byteLength']]
            v['byteOffset'] = off; v['byteLength'] = len(q); q += b'\0' * (-len(q) % 4); parca.append(q); off += len(q)
        bn = b''.join(parca); s.j['buffers'][0]['byteLength'] = len(bn); s.j['images'][0]['mimeType'] = 'image/jpeg'; js = json.dumps(s.j).encode(); js += b' ' * (-len(js) % 4)
        open(yol, 'wb').write(b'glTF' + struct.pack('<II', 2, 28 + len(js) + len(bn)) + struct.pack('<I', len(js)) + b'JSON' + js + struct.pack('<I', len(bn)) + b'BIN\0' + bn)

    def on(s, x0, x1, y0, y1, r):
        """önden bakış: her pikselde doku koordinatı ve derinlik"""
        w, h = round((x1 - x0) / r), round((y1 - y0) / r); Z = np.full((h, w), -9.0); UV = np.zeros((h, w, 2))
        for t in s.T:
            a, b, c = s.P[t]
            if max(a[1], b[1], c[1]) < y0 or min(a[0], b[0], c[0]) > x1 or max(a[0], b[0], c[0]) < x0 or min(a[1], b[1], c[1]) > y1: continue
            d = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
            if abs(d) < 1e-9: continue
            i0 = max(0, int((min(a[0], b[0], c[0]) - x0) / r) - 1); i1 = min(w, int((max(a[0], b[0], c[0]) - x0) / r) + 2); k0 = max(0, int((y1 - max(a[1], b[1], c[1])) / r) - 1); k1 = min(h, int((y1 - min(a[1], b[1], c[1])) / r) + 2)
            X, Y = np.meshgrid(x0 + (np.arange(i0, i1) + .5) * r, y1 - (np.arange(k0, k1) + .5) * r)
            q = ((X - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (Y - a[1])) / d; u = ((b[0] - a[0]) * (Y - a[1]) - (X - a[0]) * (b[1] - a[1])) / d
            m = (q >= -1e-4) & (u >= -1e-4) & (q + u <= 1.0001); z = a[2] + q * (b[2] - a[2]) + u * (c[2] - a[2]); m &= z > Z[k0:k1, i0:i1]
            Z[k0:k1, i0:i1][m] = z[m]; UV[k0:k1, i0:i1][m] = (s.U[t[0]] + q[..., None] * (s.U[t[1]] - s.U[t[0]]) + u[..., None] * (s.U[t[2]] - s.U[t[0]]))[m]
        return Z, UV


def yollar(m, c): return ['karakterler/%s_%s.glb' % (m, c), 'kiyafet/bas_%s_%s.glb' % (m, c)]


if __name__ == '__main__':
    os.makedirs(ES + '/karakterler', exist_ok=True); os.makedirs(ES + '/kiyafet', exist_ok=True)
    for m in M:
        for c in 'ek':
            for y in yollar(m, c):
                if not os.path.exists(ES + '/' + y): shutil.copy(V + '/' + y, ES + '/' + y)
    if sys.argv[1] == 'bak':
        kay = ES if len(sys.argv) < 3 else V; W = Image.new('RGB', (6 * 340, 4 * 340)); d = ImageDraw.Draw(W)
        for a, m in enumerate(M):
            for b, c in enumerate('ek'):
                for e, y in enumerate(yollar(m, c)):
                    g = G(kay + '/' + y); ust = g.P[:, 1].max(); x0, y0 = -.11, ust - .24; Z, UV = g.on(x0, x0 + .22, y0, y0 + .22, .22 / 330)
                    T = np.array(g.im); I = T[np.clip((UV[..., 1] * T.shape[0]).astype(int), 0, T.shape[0] - 1), np.clip((UV[..., 0] * T.shape[1]).astype(int), 0, T.shape[1] - 1)]; I[Z < -8] = 40
                    px, py = a * 340, (b * 2 + e) * 340; W.paste(Image.fromarray(I), (px, py))
                    for k in range(0, 23, 2):
                        q = k * 15; d.line((px + q, py, px + q, py + 330), fill=(0, 255, 255) if k % 10 == 0 else (0, 110, 110)); d.line((px, py + q, px + 330, py + q), fill=(255, 255, 0) if k % 10 == 0 else (110, 110, 0))
                    d.text((px + 4, py + 4), '%s_%s ust %.3f doku %s' % (m, c, ust, g.im.size), fill=(255, 80, 80))
        W.save('/tmp/gz/yb.png')
    if sys.argv[1] == 'boya':
        R = .22 / 330; h = lambda s: np.array([int(s[i:i + 2], 16) for i in (1, 3, 5)], 'u1')
        # sakallı erkeklerde ağız çevresi: (merkezden x sol, sağ, üst y, alt y) bakış pikselinde; sonra ağzın üst çizgisi
        SAK = {'itfaiyeci': (-44, 44, 260, 302), 'doktor': (-44, 44, 242, 284), 'insaat': (-66, 66, 260, 302), 'asker': (-44, 44, 240, 282), 'ciftci': (-44, 44, 240, 282)}
        KAD = {'itfaiyeci': 270, 'doktor': 251, 'insaat': 258, 'asker': 251, 'ciftci': 257, 'issiz': 270}
        for m in M:
            for c in 'ek':
                ust = G(ES + '/' + yollar(m, c)[0]).P[:, 1].max()
                for y in yollar(m, c):
                    g = G(ES + '/' + y); T = np.array(g.im); H, W = T.shape[:2]; k = 4; r = R / k
                    y1 = ust - .02 - 190 * R; Z, UV = g.on(-.11, .11, y1 - 130 * R, y1, r)     # ağız ve çene bandı
                    ix = np.clip((UV[..., 0] * W).astype(int), 0, W - 1); iy = np.clip((UV[..., 1] * H).astype(int), 0, H - 1); on = np.nanmax(np.where(Z > -8, Z, np.nan))
                    def renk(px, py): return T[iy[(py - 190) * k, (165 + px) * k], ix[(py - 190) * k, (165 + px) * k]].astype(float)
                    IS = []
                    def dik(x0, x1, y0, yy1, col, oyna=.06):
                        a = slice(max(0, (y0 - 190) * k), (yy1 - 190) * k); b = slice((165 + x0) * k, (165 + x1) * k); mm = Z[a, b] > on - .06
                        yy, xx = np.mgrid[a, b]; n = (((xx // 28) * 73856093 ^ (yy // 28) * 19349663) % 97) / 97 - .5
                        T[iy[a, b][mm], ix[a, b][mm]] = np.clip(col * (1 + n[..., None] * 2 * oyna), 0, 255).astype('u1')[mm]
                    if m == 'asker':     # zeytin rengi çene kayışı ağzı örtüyordu: erkekte sakal, kadında ten rengi
                        yy, xx = np.mgrid[0:iy.shape[0], 0:iy.shape[1]]; px, py = xx // k - 165, yy // k + 190; q = T[iy, ix].astype(float)
                        mm = (Z > on - .13) & (np.abs(px) < (104 if c == 'e' else 60)) & (py > (205 if c == 'e' else 268)) & (q[..., 1] > q[..., 0] * .93)
                        hed = h('#6b4a35' if c == 'e' else '#d3a184').astype(float); T[iy[mm], ix[mm]] = np.clip(hed * (q[mm].mean(-1, keepdims=True) / max(1, np.median(q[mm].mean(-1)) if mm.any() else 1)) ** .6, 0, 255).astype('u1')
                    if c == 'e' and m in SAK:
                        x0, x1, ya, yb = SAK[m]; sk = np.mean([renk(q, yb + 6) for q in (-20, 0, 20)] + [renk(q, ya - 8) for q in (-14, 14)], 0)
                        dik(x0, x1, ya, yb, sk, .10); o = ya + 10
                        dik(-32, 32, o + 8, o + 17, h('#7e3f36').astype(float), .03); dik(-42, -32, o, o + 9, h('#7e3f36').astype(float), .03); dik(32, 42, o, o + 9, h('#7e3f36').astype(float), .03); dik(-22, 22, o + 17, o + 25, h('#b8776a').astype(float), .04)
                    else:
                        o = 238 if c == 'e' else KAD[m]; ten = np.mean([renk(q, o - 9) for q in (-40, 40)], 0) if c == 'k' else np.mean([renk(q, o + 1) for q in (-50, 50)], 0)
                        L = h('#a85a55' if c == 'k' else '#8d5247').astype(float)
                        dik(-46, 46, o - 2, o + 24, np.mean([renk(q, o + 22) for q in (-26, 26)], 0), .03)
                        dik(-28, 28, o + 6, o + 14, L, .03); dik(-37, -28, o - 1, o + 7, L, .03); dik(28, 37, o - 1, o + 7, L, .03); dik(-19, 19, o + 14, o + 22, L * .55 + ten * .45, .03)
                    if m == 'asker': P = g.P; g.duzle((np.abs(P[:, 0]) < .075) & (P[:, 2] > .062) & (P[:, 1] < ust - .02 - 236 * R) & (P[:, 1] > ust - .02 - 318 * R))
                    g.im = Image.fromarray(T); g.kaydet(V + '/' + y); bas = os.path.splitext(V + '/' + y)[0]
                    for d in os.listdir(os.path.dirname(bas)):
                        if d.startswith(os.path.basename(bas) + '_') and (d.endswith('_tex.jpg') or d.endswith('_0.jpg')): g.im.save(os.path.dirname(bas) + '/' + d, quality=93, subsampling=0)
