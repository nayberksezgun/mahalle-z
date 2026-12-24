#!/usr/bin/env python3
"""suru_pisir.gd'nin ham karelerini ~700 üçgene indirir. Köşeler eski üçgenlere bağlanır, her karede yeniden hesaplanır."""
import sys, numpy as np, trimesh, fast_simplification as fs
D = sys.argv[1]; HEDEF = 760
f = lambda a, t, k: np.fromfile(D + a, t).reshape(-1, k)
for ti in range(4):
    v = f('%d_0_v' % ti, '<f4', 3); uv = f('%d_uv' % ti, '<f4', 2); T = f('%d_idx' % ti, '<i4', 3)
    u, ters = np.unique(np.round(v, 4), axis=0, return_inverse=True); ters = ters.ravel(); W = ters[T]; W = W[(W[:, 0] != W[:, 1]) & (W[:, 1] != W[:, 2]) & (W[:, 0] != W[:, 2])]
    P, F = fs.simplify(u.astype('f4'), W.astype('i4'), target_count=HEDEF, agg=4)
    m = trimesh.Trimesh(v, T, process=False); C = P[F]; o = C.mean(1)
    _, _, tri = trimesh.proximity.closest_point(m, o)
    A = v[T[tri]]; B = np.zeros((len(F), 3, 3))
    for c in range(3): B[:, c] = trimesh.triangles.points_to_barycentric(A, C[:, c], method='cramer')
    B = np.clip(np.nan_to_num(B, nan=1 / 3), -2.5, 3.5); B /= B.sum(-1, keepdims=True); UV = np.einsum('tcw,twk->tck', B, uv[T[tri]])
    lo, hi = uv[T[tri]].min(1)[:, None] - .012, uv[T[tri]].max(1)[:, None] + .012; UV = np.clip(UV, lo, hi)
    # yer: köşenin kendi en yakın üçgeni (kareler arasında yırtılmasın)
    _, _, kt = trimesh.proximity.closest_point(m, P); KB = trimesh.triangles.points_to_barycentric(v[T[kt]], P, method='cramer'); KB = np.clip(np.nan_to_num(KB, nan=1 / 3), 0, 1); KB /= KB.sum(1, keepdims=True)
    UV.reshape(-1, 2).astype('<f4').tofile(D + 'a_%d_uv' % ti)
    for i in range(14):
        q = f('%d_%d_v' % (ti, i), '<f4', 3); nn = f('%d_%d_n' % (ti, i), '<f4', 3); p = np.einsum('vw,vwk->vk', KB, q[T[kt]])[F]
        n = np.cross(p[:, 2] - p[:, 0], p[:, 1] - p[:, 0]); n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-9
        s = np.sign((n * nn[T[tri]].mean(1)).sum(1)); s[s == 0] = 1; n *= s[:, None]
        p.reshape(-1, 3).astype('<f4').tofile(D + 'a_%d_%d_v' % (ti, i)); np.repeat(n[:, None], 3, 1).reshape(-1, 3).astype('<f4').tofile(D + 'a_%d_%d_n' % (ti, i))
    print(ti, len(T), '->', len(F))
