# Ayrıntılı modellerden az üçgenli gölge kutuları üretir -> veri/golge.json
# {ad: [hucre, x0,y0,z0, [i0,j0,k0,i1,j1,k1, ...]]}
import json, struct, sys, os
import numpy as np
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
def oku(f):
    b = open(f, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]
    j = json.loads(b[20:20+n]); bn = b[20+n+8:]
    def acc(i):
        a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]
        t = {5121: 'u1', 5123: '<u2', 5125: '<u4', 5126: '<f4'}[a['componentType']]
        c = {'SCALAR': 1, 'VEC3': 3}[a['type']]
        o = v.get('byteOffset', 0) + a.get('byteOffset', 0); st = v.get('byteStride', 0); e = np.dtype(t).itemsize * c
        if st and st != e:
            return np.array([np.frombuffer(bn, t, c, o + q * st) for q in range(a['count'])])
        return np.frombuffer(bn, t, a['count'] * c, o).reshape(-1, c)
    for x in j['nodes']:
        if 'mesh' in x:
            T = []
            for p in j['meshes'][x['mesh']]['primitives']:
                v = acc(p['attributes']['POSITION']).astype(float)
                i = acc(p['indices']).reshape(-1, 3).astype(int) if 'indices' in p else np.arange(len(v)).reshape(-1, 3)
                T.append(v[i])
            yield x['name'], np.concatenate(T)
def kutu(T, hedef):
    lo = T.reshape(-1, 3).min(0); hi = T.reshape(-1, 3).max(0)
    s = max(0.05, (hi - lo).max() / hedef)
    n = np.maximum(1, np.ceil((hi - lo) / s - 1e-6).astype(int)); G = np.zeros(n, bool)
    for t in T:
        m = max(1, int(np.ceil(max(np.linalg.norm(t[1]-t[0]), np.linalg.norm(t[2]-t[0]), np.linalg.norm(t[2]-t[1])) / s * 2)))
        a, b = np.meshgrid(np.arange(m+1), np.arange(m+1)); k = a + b <= m; a = a[k] / m; b = b[k] / m
        p = t[0] + a[:, None] * (t[1]-t[0]) + b[:, None] * (t[2]-t[0])
        c = np.clip(((p + (t.mean(0) - p) * 1e-3 - lo) / s).astype(int), 0, n - 1); G[c[:, 0], c[:, 1], c[:, 2]] = True
    # içi doldur (dikey)
    F = G.copy(); up = np.maximum.accumulate(G[:, ::-1], 1)[:, ::-1]; dn = np.maximum.accumulate(G, 1)
    xl = np.maximum.accumulate(G, 0); xr = np.maximum.accumulate(G[::-1], 0)[::-1]; zl = np.maximum.accumulate(G, 2); zr = np.maximum.accumulate(G[:, :, ::-1], 2)[:, :, ::-1]
    F |= up & dn & xl & xr & zl & zr
    B = []
    while F.any():
        i, j, k = np.argwhere(F)[0]; e = [i+1, j+1, k+1]; ok = True
        while ok:
            ok = False
            for ax in (1, 0, 2):
                if e[ax] < n[ax]:
                    sl = [slice(i, e[0]), slice(j, e[1]), slice(k, e[2])]; sl[ax] = slice(e[ax], e[ax]+1)
                    if F[tuple(sl)].all(): e[ax] += 1; ok = True
        F[i:e[0], j:e[1], k:e[2]] = False; B += [int(i), int(j), int(k)] + [int(q) for q in e]
    return [round(float(s), 4)] + [round(float(q), 3) for q in lo] + [B]
R = {}
for f in ('agac', 'ek_objeler', 'kopru', 'yeni_objeler', 'araclar', 'objeler', 'cali', 'yeni_binalar', 'kamp_buyume', 'bostan', 'bolge_buyume', 'sehir', 'ada', 'gecit', 'kasaba', 'celik', 'sanat', 'hapis', 'vadi', *sorted(q[:-4] for q in os.listdir(K + '/varliklar') if q.endswith('_yan.glb'))):
    for ad, T in oku(K + '/varliklar/%s.glb' % f):
        if (len(T) < 700 and not ad.startswith(('cali', 'yeniKaya'))) or ad.startswith(('pick', 'sign', 'lamba')) or ad in R: continue
        R[ad] = kutu(T, 9 if ad.startswith('yeniKaya') else 7 if ad.startswith(('cali', 'ksElma', 'ksKavak', 'ksCeviz', 'clHurda', 'clKomur', 'clKanca')) else 13 if ad.startswith(('yeniAgac', 'agac_')) else 16 if ad.startswith(('oto', 'dead', 'scrap', 'fire', 'bench')) else 22)
        print(ad, len(T), '->', len(R[ad][4]) // 6 * 12)
json.dump(R, open(K + '/veri/golge.json', 'w'), separators=(',', ':')); print(os.path.getsize(K + '/veri/golge.json'))
