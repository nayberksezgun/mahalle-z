# Karakter GLB'lerini hafifletir: aynı siluet, daha az üçgen. Doku ön/arka izdüşüm olduğu için UV yeniden hesaplanır.
# kullanım: karakter_hafiflet.py <hedef_ucgen> <cikti_klasoru> dosya.glb ...
import json, struct, sys, os
import numpy as np, fast_simplification
from scipy.spatial import cKDTree
CT = {5120: 'i1', 5121: 'u1', 5122: '<i2', 5123: '<u2', 5125: '<u4', 5126: '<f4'}; NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}
def isle(yol, hedef, cikti):
    b = open(yol, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20+n]); bn = b[28+n:]
    def acc(i):
        a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; t = np.dtype(CT[a['componentType']]); c = NC[a['type']]
        return np.frombuffer(bn, t, a['count'] * c, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, c)
    p = j['meshes'][0]['primitives'][0]; A = p['attributes']
    P, N, U, J, W = [acc(A[k]) for k in ('POSITION', 'NORMAL', 'TEXCOORD_0', 'JOINTS_0', 'WEIGHTS_0')]; I = acc(p['indices']).astype(int).reshape(-1, 3)
    if W.dtype != np.float32: W = W.astype(float) / np.iinfo(W.dtype).max
    # ön/arka izdüşümü ve sınıf eşiği
    fu = U[I].mean(1)[:, 0] < .5; fn = np.cross(P[I[:, 1]] - P[I[:, 0]], P[I[:, 2]] - P[I[:, 0]]).astype(float); fn /= np.linalg.norm(fn, axis=1)[:, None] + 1e-12
    M = []
    for m in (fu, ~fu):
        v = I[m].ravel(); M.append(np.linalg.lstsq(np.c_[P[v], np.ones(len(v))], U[v], rcond=None)[0])
    es = min(np.linspace(-.9, .5, 57), key=lambda e: ((fn[:, 2] > e) != fu).mean())
    # kaynak köşeler birleşik
    q, ilk, ters = np.unique(np.round(P, 5), axis=0, return_index=True, return_inverse=True); F = ters.reshape(-1)[I]
    F = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]
    V2, F2 = fast_simplification.simplify(q.astype(np.float32), F.astype(np.int32), target_count=hedef, agg=3)
    n2 = np.cross(V2[F2[:, 1]] - V2[F2[:, 0]], V2[F2[:, 2]] - V2[F2[:, 0]]).astype(float); al = np.linalg.norm(n2, axis=1); F2, n2, al = F2[al > 1e-10], n2[al > 1e-10], al[al > 1e-10]; b2 = n2 / al[:, None]
    on = b2[:, 2] > es
    # köşe normali: yumuşak ama keskin kenarda ayrık (45 derece)
    kn = np.zeros((len(F2), 3, 3)); kom = [[] for _ in V2]
    for f, t in enumerate(F2):
        for v in t: kom[v].append(f)
    for f, t in enumerate(F2):
        for k, v in enumerate(t):
            g = np.array(kom[v]); g = g[b2[g] @ b2[f] > .72]; s = (n2[g]).sum(0); kn[f, k] = s / (np.linalg.norm(s) + 1e-12)
    pos = V2[F2].reshape(-1, 3); nor = kn.reshape(-1, 3); onk = np.repeat(on, 3); X = np.c_[pos, np.ones(len(pos))]
    uv = np.where(onk[:, None], X @ M[0], X @ M[1])
    d, k = cKDTree(q).query(pos, k=1); s = ilk[k]; jo, we = J[s], W[s].astype(np.float32)
    kay = np.c_[np.round(pos, 5), np.round(nor, 2), np.round(uv, 4)]; _, a, ge = np.unique(kay, axis=0, return_index=True, return_inverse=True)
    idx = ge.reshape(-1).astype(np.uint16)
    # yaz
    img = j['bufferViews'][j['images'][0]['bufferView']]; ibm = acc(j['skins'][0]['inverseBindMatrices']).tobytes()
    parca = [pos[a].astype('<f4').tobytes(), nor[a].astype('<f4').tobytes(), uv[a].astype('<f4').tobytes(), jo[a].astype('u1').tobytes(), we[a].astype('<f4').tobytes(), idx.tobytes(), ibm, bn[img.get('byteOffset', 0):img.get('byteOffset', 0) + img['byteLength']]]
    bv = []; o = 0; g = b''
    for x in parca: bv.append({'buffer': 0, 'byteOffset': o, 'byteLength': len(x)}); x += b'\0' * (-len(x) % 4); g += x; o += len(x)
    c = len(a); pp = pos[a]
    j['accessors'] = [dict(bufferView=0, componentType=5126, count=c, type='VEC3', min=pp.min(0).astype(float).tolist(), max=pp.max(0).astype(float).tolist()), dict(bufferView=1, componentType=5126, count=c, type='VEC3'), dict(bufferView=2, componentType=5126, count=c, type='VEC2'), dict(bufferView=3, componentType=5121, count=c, type='VEC4'), dict(bufferView=4, componentType=5126, count=c, type='VEC4'), dict(bufferView=5, componentType=5123, count=len(idx), type='SCALAR'), dict(bufferView=6, componentType=5126, count=len(ibm) // 64, type='MAT4')]
    p['attributes'] = dict(POSITION=0, NORMAL=1, TEXCOORD_0=2, JOINTS_0=3, WEIGHTS_0=4); p['indices'] = 5; j['skins'][0]['inverseBindMatrices'] = 6; j['images'][0]['bufferView'] = 7; j['bufferViews'] = bv; j['buffers'] = [{'byteLength': len(g)}]
    js = json.dumps(j, separators=(',', ':')).encode(); js += b' ' * (-len(js) % 4)
    open(os.path.join(cikti, os.path.basename(yol)), 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(js) + len(g)) + struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(g), 0x4E4942) + g)
    print(os.path.basename(yol), len(I), '->', len(F2), 'köşe', len(P), '->', c, 'esik', round(float(es), 2), 'sinif hatasi %', round(100 * ((fn[:, 2] > es) != fu).mean(), 1), len(b) // 1024, 'KB ->', (28 + len(js) + len(g)) // 1024)
if __name__ == '__main__':
    os.makedirs(sys.argv[2], exist_ok=True)
    for f in sys.argv[3:]: isle(f, int(sys.argv[1]), sys.argv[2])
