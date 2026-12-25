#!/usr/bin/env python3
"""Seçilen modellerde kameranın hiçbir açıdan göremediği kareleri atar, kalanları nesne_hafiflet ile birleştirir; dosyadaki öbür modellere dokunmaz.
Kullanım: agac_hafiflet.py <girdi.glb> <cikti.glb> <renk_adimi> <ad öneki,...>   (gor.c: gcc -O3 -ffast-math gor.c -o /tmp/gor/gor -lm)"""
import json, os, struct, subprocess, sys, numpy as np
B = os.path.dirname(os.path.abspath(__file__))
CT = {5120: 'i1', 5121: 'u1', 5122: '<i2', 5123: '<u2', 5125: '<u4', 5126: '<f4'}; NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}
def oku(f):
    b = open(f, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); bn = b[28 + n:]
    def acc(i):
        a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; t = np.dtype(CT[a['componentType']]); c = NC[a['type']]; o = v.get('byteOffset', 0) + a.get('byteOffset', 0); st = v.get('byteStride') or t.itemsize * c
        raw = np.frombuffer(bn, 'u1', st * (a['count'] - 1) + t.itemsize * c, o); ix = np.arange(a['count'])[:, None] * st + np.arange(t.itemsize * c); return raw[ix].copy().view(t).reshape(-1, c)
    return j, acc
def yaz(j, acc, cik, yeni, yalniz=False):
    """yeni: ad -> [(at sözlüğü, indeks)]"""
    g = bytearray(); bv = []; ac = []
    def ekle(x, a, mm):
        while len(g) % 4: g.append(0)
        d = dict(bufferView=len(bv), componentType=a['componentType'], count=len(x), type=a['type'])
        if a.get('normalized'): d['normalized'] = True
        if mm: d['min'] = x.min(0).astype(float).tolist(); d['max'] = x.max(0).astype(float).tolist()
        t = x.tobytes(); v = dict(buffer=0, byteOffset=len(g), byteLength=len(t))
        if x.shape[1] > 1 and x.itemsize < 4: v['byteStride'] = x.shape[1] * x.itemsize
        bv.append(v); g.extend(t); ac.append(d); return len(ac) - 1
    j = json.loads(json.dumps(j)); A0 = j['accessors']
    if yalniz:
        j['nodes'] = [n for n in j['nodes'] if n.get('name') in yeni]; kul = [n['mesh'] for n in j['nodes']]; j['meshes'] = [j['meshes'][m] for m in kul]
        for i, n in enumerate(j['nodes']): n['mesh'] = i
        j['scenes'] = [{'nodes': list(range(len(j['nodes'])))}]; j['scene'] = 0
    ad = {n['mesh']: n.get('name') for n in j['nodes'] if 'mesh' in n}
    for mi, m in enumerate(j['meshes']):
        for pi, p in enumerate(m['primitives']):
            if ad.get(mi) in yeni: at, ix = yeni[ad[mi]][pi]
            else: at, ix = {k: acc(i) for k, i in p['attributes'].items()}, acc(p['indices'])
            ti = A0[p['indices']]; ta = {k: A0[i] for k, i in p['attributes'].items()}
            for k, x in at.items():
                if x.dtype != np.dtype(CT[ta[k]['componentType']]): raise SystemExit('tür farklı ' + k)
            p['attributes'] = {k: ekle(x, ta[k], k == 'POSITION') for k, x in at.items()}; p['indices'] = ekle(ix.reshape(-1, 1).astype(CT[ti['componentType']]), ti, False)
    while len(g) % 4: g.append(0)
    j['accessors'] = ac; j['bufferViews'] = bv; j['buffers'] = [{'byteLength': len(g)}]; js = json.dumps(j, separators=(',', ':')).encode(); js += b' ' * (-len(js) % 4)
    open(cik, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(js) + len(g)) + struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(g), 0x4E4942) + bytes(g))
def gorunen(T): return np.frombuffer(subprocess.run(['/tmp/gor/gor', str(len(T))], input=T.astype('<f4').tobytes(), capture_output=True, check=True).stdout, '<i8')
def al(j, acc, ad):
    for n in j['nodes']:
        if n.get('name') == ad: return [({k: acc(i) for k, i in p['attributes'].items()}, acc(p['indices']).astype(int).reshape(-1, 3)) for p in j['meshes'][n['mesh']]['primitives']]
def kirp(pr):
    T = np.concatenate([a['POSITION'][I] for a, I in pr]); s = gorunen(T); c = []; k = 0
    for a, I in pr:
        q = s[k:k + len(I)]; k += len(I); kal = q >= 20
        if len(I) % 2 == 0: kal = np.repeat(kal.reshape(-1, 2).any(1), 2)      # kare bütün kalsın
        I = I[kal]; u, t = np.unique(I, return_inverse=True); c.append(({kk: x[u] for kk, x in a.items()}, t.reshape(-1, 3)))
    return c
def tasir(pr, e=.0009):
    """Kareleri düzleminde azıcık büyütür: birleşme yerlerinden arkası görünmesin."""
    for a, I in pr:
        P = a['POSITION'] = a['POSITION'].copy(); n = len(P) // 4 * 4; Q = P[:n].reshape(-1, 4, 3); N = a['NORMAL'][:n].reshape(-1, 4, 3)
        tam = (np.abs(N - N[:, :1]).max((1, 2)) < 1e-4) & (np.abs(N[:, 0]).max(1) > .99); d = Q - Q.mean(1, keepdims=True); d = np.sign(np.where(np.abs(d) < 1e-5, 0, d)) * e
        Q[tam] += d[tam].astype(P.dtype)
    return pr
if __name__ == '__main__':
    gir, cik, q, on = sys.argv[1:5]; j, acc = oku(gir); adlar = [n['name'] for n in j['nodes'] if 'mesh' in n and n.get('name', '').startswith(tuple(on.split(',')))]
    Y = {a: kirp(al(j, acc, a)) for a in adlar}; yaz(j, acc, '/tmp/gor/_a.glb', Y, True)
    subprocess.run([sys.executable, B + '/nesne_hafiflet.py', q, '/tmp/gor/_a.glb', '/tmp/gor/_b.glb'], check=True, capture_output=True); j2, acc2 = oku('/tmp/gor/_b.glb')
    Y = {a: tasir(kirp(al(j2, acc2, a))) for a in adlar}; yaz(j, acc, cik, Y)
    for a in adlar: print(a, sum(len(I) for _, I in al(j, acc, a)), '->', sum(len(I) for _, I in Y[a]))
    print(os.path.getsize(gir) // 1024, 'KB ->', os.path.getsize(cik) // 1024)
