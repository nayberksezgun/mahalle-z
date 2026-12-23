# Voxel nesne GLB'lerini hafifletir: alttan görünen yüzler atılır, aynı düzlemdeki yakın renkli kareler birleştirilir.
# kullanım: nesne_hafiflet.py <renk_adimi> <girdi.glb> <cikti.glb> [atlanacak ad önekleri,...]
import json, struct, sys
import numpy as np
from collections import defaultdict
CT = {5120: 'i1', 5121: 'u1', 5122: '<i2', 5123: '<u2', 5125: '<u4', 5126: '<f4'}; NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}
q, gir, cik = float(sys.argv[1]), sys.argv[2], sys.argv[3]; atla = tuple(sys.argv[4].split(',')) if len(sys.argv) > 4 else ('~',)
b = open(gir, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20+n]); bn = b[28+n:]
def acc(i):
    a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; t = np.dtype(CT[a['componentType']]); c = NC[a['type']]; o = v.get('byteOffset', 0) + a.get('byteOffset', 0); st = v.get('byteStride', 0) or t.itemsize * c
    raw = np.frombuffer(bn, 'u1', st * (a['count'] - 1) + t.itemsize * c, o); ix = np.arange(a['count'])[:, None] * st + np.arange(t.itemsize * c); r = raw[ix].copy().view(t).reshape(-1, c).astype(float)
    return r / np.iinfo(t).max if a.get('normalized') or (t.kind != 'f' and a['type'] != 'SCALAR') else r
top0 = top1 = 0; yeni = {}
for nd in j['nodes']:
    if 'mesh' not in nd or nd['mesh'] in yeni: continue
    ad = nd.get('name', ''); PR = []
    for p in j['meshes'][nd['mesh']]['primitives']:
        P, N, C = [acc(p['attributes'][k]) for k in ('POSITION', 'NORMAL', 'COLOR_0')]; I = acc(p['indices']).astype(int).ravel(); T = I.reshape(-1, 3); top0 += len(T)
        KP, KN, KC = [], [], []; L = defaultdict(list); k = 0
        dok = ad.startswith(atla) or 'TEXCOORD_0' in p['attributes']
        def dort(ps, nn, c): KP.append(ps); KN.append(nn); KC.append(c)
        if dok: PR.append(None); top1 += len(T); continue
        while k < len(T):
            d = None
            if k + 1 < len(T):
                v = np.unique(np.concatenate([T[k], T[k+1]]))
                if len(v) == 4 and (N[v] == N[v[0]]).all(): d = v
            if d is None:
                if N[T[k]][:, 1].max() > -.9: KP.append(P[T[k]]); KN.append(N[T[k]]); KC.append(C[T[k]][:, :3])
                k += 1; continue
            k += 2; nn = N[d[0]]
            if nn[1] < -.9: continue
            ax = int(np.argmax(abs(nn))); ps = P[d]
            if abs(nn[ax]) < .99 or np.ptp(ps[:, ax]) > 1e-4 or np.ptp(C[d], axis=0).max() > .02:
                a6 = np.r_[T[k-2], T[k-1]]; KP.append(P[a6]); KN.append(N[a6]); KC.append(C[a6][:, :3]); continue
            o = [a for a in range(3) if a != ax]; col = C[d[0]][:3]
            L[(ax, nn[ax] > 0, round(ps[0][ax], 4), tuple(np.round(col * 255 / q).astype(int)))].append((ps[:, o[0]].min(), ps[:, o[1]].min(), ps[:, o[0]].max(), ps[:, o[1]].max(), col))
        QP, QN, QC = [], [], []
        for (ax, art, dz, _), R in L.items():
            us = sorted({round(x, 4) for r in R for x in (r[0], r[2])}); vs = sorted({round(x, 4) for r in R for x in (r[1], r[3])}); u = {a: i for i, a in enumerate(us)}; w = {a: i for i, a in enumerate(vs)}
            G = np.zeros((len(us), len(vs)), bool); CC = np.zeros((len(us), len(vs), 3))
            for r in R: s = (slice(u[round(r[0], 4)], u[round(r[2], 4)]), slice(w[round(r[1], 4)], w[round(r[3], 4)])); G[s] = 1; CC[s] = r[4]
            while G.any():
                i, m = np.argwhere(G)[0]; e = m
                while e < G.shape[1] and G[i, e]: e += 1
                f = i
                while f < G.shape[0] and G[f, m:e].all(): f += 1
                G[i:f, m:e] = 0; al = np.outer(np.diff(us[i:f+1]), np.diff(vs[m:e+1]))[..., None]; col = (CC[i:f, m:e] * al).sum((0, 1)) / al.sum()
                o = [a for a in range(3) if a != ax]; ps = np.zeros((4, 3)); ps[:, ax] = dz; ps[:, o[0]] = [us[i], us[f], us[f], us[i]]; ps[:, o[1]] = [vs[m], vs[m], vs[e], vs[e]]
                nn = np.zeros(3); nn[ax] = 1 if art else -1
                if np.dot(np.cross(ps[1] - ps[0], ps[2] - ps[0]), nn) < 0: ps = ps[::-1]
                QP.append(ps); QN.append(np.tile(nn, (4, 1))); QC.append(np.tile(col, (4, 1)))
        nq = len(QP); ix = (np.arange(nq)[:, None] * 4 + np.array([0, 1, 2, 0, 2, 3])).ravel()
        A = [np.concatenate(x + y) if x + y else np.zeros((0, 3)) for x, y in ((QP, KP), (QN, KN), (QC, KC))]; ek = len(A[0]) - nq * 4
        ix = np.r_[ix, nq * 4 + np.arange(ek)]; PR.append((A[0], A[1], A[2], ix)); top1 += len(ix) // 3
    yeni[nd['mesh']] = PR
g = b''; bv = []; ac = []
def ekle(x, ct, ty, norm=False, mm=False):
    global g
    x = np.asarray(x); t = x.tobytes(); 
    d = dict(bufferView=len(bv), componentType=ct, count=len(x), type=ty)
    if norm: d['normalized'] = True
    if mm: d['min'] = x.min(0).astype(float).tolist(); d['max'] = x.max(0).astype(float).tolist()
    v = dict(buffer=0, byteOffset=len(g), byteLength=len(t))
    if x.ndim > 1 and x.itemsize < 4: v['byteStride'] = x.shape[1] * x.itemsize
    bv.append(v); g += t + b'\0' * (-len(t) % 4); ac.append(d); return len(ac) - 1
for m, PR in yeni.items():
    for p, d in zip(j['meshes'][m]['primitives'], PR):
        if d is None:
            at = {k: acc(i) for k, i in p['attributes'].items()}; ii = acc(p['indices']).astype('<u4').ravel()
            y = {}
            for k, x in at.items(): y[k] = ekle(x.astype('<f4'), 5126, {2: 'VEC2', 3: 'VEC3', 4: 'VEC4'}[x.shape[1]], mm=k == 'POSITION')
            p['attributes'] = y; p['indices'] = ekle(ii, 5125, 'SCALAR'); continue
        Po, No, Co, ix = d; c8 = np.c_[np.round(np.clip(Co, 0, 1) * 255), np.full(len(Co), 255)].astype('u1')
        p['attributes'] = dict(POSITION=ekle(Po.astype('<f4'), 5126, 'VEC3', mm=True), NORMAL=ekle(No.astype('<f4'), 5126, 'VEC3'), COLOR_0=ekle(c8, 5121, 'VEC4', norm=True))
        p['indices'] = ekle(ix.astype('<u4'), 5125, 'SCALAR')
assert not j.get('images'), 'dokulu dosya'
j['accessors'] = ac; j['bufferViews'] = bv; j['buffers'] = [{'byteLength': len(g)}]; js = json.dumps(j, separators=(',', ':')).encode(); js += b' ' * (-len(js) % 4)
open(cik, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(js) + len(g)) + struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(g), 0x4E4942) + g)
print(gir.split('/')[-1], 'üçgen', top0, '->', top1, len(b) // 1024, 'KB ->', (28 + len(js) + len(g)) // 1024)
