#!/usr/bin/env python3
"""Mahalle Z: koddan voxel (kutu) modeller üretir -> varliklar/yeni_objeler.glb
Her model bir Voxel nesnesidir; yüzeydeki açık yüzler tek bir mesh olur, renk köşe rengidir.
Kullanım: python3 voxel_modeller.py <cikti.glb>
Koordinatlar: x sağ, y yukarı, z ön (kapı +z). Birim metre.
"""
import json, struct, sys, math
import numpy as np


def hs(i, j, k, s=0):
    h = (i * 73856093) ^ (j * 19349663) ^ (k * 83492791) ^ (s * 2654435761)
    h = (h ^ (h >> 13)) * 1274126177
    h &= 0xFFFFFFFF
    return ((h ^ (h >> 16)) & 0xFFFF) / 65535.0


def hexc(h):
    h = h.lstrip('#')
    return np.array([int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)])


class Voxel:
    def __init__(self, res=0.05):
        self.r = res
        self.v = {}

    def idx(self, x, y, z):
        r = self.r
        return (int(math.floor(x / r + 1e-6)), int(math.floor(y / r + 1e-6)), int(math.floor(z / r + 1e-6)))

    def box(self, x0, y0, z0, x1, y1, z1, col, jit=0.05, fn=None):
        """Kutu doldur. col: hex ya da (i,j,k)->renk fonksiyonu."""
        r = self.r
        a = self.idx(min(x0, x1), min(y0, y1), min(z0, z1))
        b = self.idx(max(x0, x1) - 1e-4, max(y0, y1) - 1e-4, max(z0, z1) - 1e-4)
        if callable(col):
            fn, col = col, None
        base = hexc(col) if isinstance(col, str) else None
        for i in range(a[0], b[0] + 1):
            for j in range(a[1], b[1] + 1):
                for k in range(a[2], b[2] + 1):
                    if fn is not None:
                        c = fn(i, j, k)
                        if c is None:
                            continue
                        c = hexc(c) if isinstance(c, str) else c
                    else:
                        c = base
                    n = (hs(i, j, k) - 0.5) * 2 * jit
                    self.v[(i, j, k)] = np.clip(c * (1 + n), 0, 1)

    def erase(self, x0, y0, z0, x1, y1, z1):
        a = self.idx(min(x0, x1), min(y0, y1), min(z0, z1))
        b = self.idx(max(x0, x1) - 1e-4, max(y0, y1) - 1e-4, max(z0, z1) - 1e-4)
        for i in range(a[0], b[0] + 1):
            for j in range(a[1], b[1] + 1):
                for k in range(a[2], b[2] + 1):
                    self.v.pop((i, j, k), None)

    def put(self, x, y, z, col, jit=0.04):
        i, j, k = self.idx(x, y, z)
        n = (hs(i, j, k) - 0.5) * 2 * jit
        c = hexc(col) if isinstance(col, str) else col
        self.v[(i, j, k)] = np.clip(c * (1 + n), 0, 1)

    def line(self, p0, p1, col, th=1):
        n = int(max(abs(p1[0] - p0[0]), abs(p1[1] - p0[1]), abs(p1[2] - p0[2])) / self.r * 1.5) + 1
        for s in range(n + 1):
            t = s / n
            x = p0[0] + (p1[0] - p0[0]) * t
            y = p0[1] + (p1[1] - p0[1]) * t
            z = p0[2] + (p1[2] - p0[2]) * t
            for dx in range(th):
                for dy in range(th):
                    self.put(x + dx * self.r, y + dy * self.r, z, col, 0.06)

    def mesh(self, ground=True):
        r = self.r
        P, N, C, I = [], [], [], []
        dirs = [((1, 0, 0), 0), ((-1, 0, 0), 1), ((0, 1, 0), 2), ((0, -1, 0), 3), ((0, 0, 1), 4), ((0, 0, -1), 5)]
        faces = {
            0: [(1, 0, 0), (1, 1, 0), (1, 1, 1), (1, 0, 1)],
            1: [(0, 0, 1), (0, 1, 1), (0, 1, 0), (0, 0, 0)],
            2: [(0, 1, 0), (0, 1, 1), (1, 1, 1), (1, 1, 0)],
            3: [(0, 0, 1), (0, 0, 0), (1, 0, 0), (1, 0, 1)],
            4: [(1, 0, 1), (1, 1, 1), (0, 1, 1), (0, 0, 1)],
            5: [(0, 0, 0), (0, 1, 0), (1, 1, 0), (1, 0, 0)],
        }
        for (i, j, k), c in self.v.items():
            for (d, fi) in dirs:
                nb = (i + d[0], j + d[1], k + d[2])
                if nb in self.v:
                    continue
                if fi == 3 and j <= 0 and ground:
                    continue
                t = len(P)
                for q in faces[fi]:
                    P.append(((i + q[0]) * r, (j + q[1]) * r, (k + q[2]) * r))
                    N.append(d)
                    C.append(tuple(c))
                I += [t, t + 1, t + 2, t, t + 2, t + 3]
        return np.array(P, np.float32), np.array(N, np.float32), np.array(C, np.float32), np.array(I, np.uint32)

    def bounds(self):
        a = np.array(list(self.v.keys())) * self.r
        return a.min(0), a.max(0) + self.r


def centre(vx, cx=True, cz=True):
    """x/z ortalar (i,k kaydır), y tabana oturur."""
    a = np.array(list(vx.v.keys()))
    mn, mx = a.min(0), a.max(0)
    sx = -((mn[0] + mx[0] + 1) // 2) if cx else 0
    sz = -((mn[2] + mx[2] + 1) // 2) if cz else 0
    sy = -mn[1]
    vx.v = {(i + sx, j + sy, k + sz): c for (i, j, k), c in vx.v.items()}
    return vx


def yaz_glb(modeller, yol):
    """modeller: {ad: Voxel}"""
    buf = bytearray()
    views, accs, meshes, nodes = [], [], [], []

    def ekle(arr, target, stride=None):
        while len(buf) % 4:
            buf.append(0)
        off = len(buf)
        buf.extend(arr.tobytes())
        v = {"buffer": 0, "byteOffset": off, "byteLength": arr.nbytes, "target": target}
        if stride:
            v["byteStride"] = stride
        views.append(v)
        return len(views) - 1

    for ad, vx in modeller.items():
        P, N, C, I = vx.mesh()
        n = len(P)
        N4 = np.zeros((n, 4), np.int8)
        N4[:, :3] = np.round(N * 127).astype(np.int8)
        C4 = np.full((n, 4), 255, np.uint8)
        C4[:, :3] = np.clip(np.round(C * 255), 0, 255).astype(np.uint8)
        vp = ekle(P, 34962)
        vn = ekle(N4, 34962, 4)
        vc = ekle(C4, 34962, 4)
        I = I.astype(np.uint16) if n < 65535 else I
        vi = ekle(I, 34963)
        a0 = len(accs)
        accs.append({"bufferView": vp, "componentType": 5126, "count": n, "type": "VEC3", "min": P.min(0).tolist(), "max": P.max(0).tolist()})
        accs.append({"bufferView": vn, "componentType": 5120, "normalized": True, "count": n, "type": "VEC3"})
        accs.append({"bufferView": vc, "componentType": 5121, "normalized": True, "count": n, "type": "VEC4"})
        accs.append({"bufferView": vi, "componentType": 5123 if n < 65535 else 5125, "count": len(I), "type": "SCALAR"})
        meshes.append({"name": ad, "primitives": [{"attributes": {"POSITION": a0, "NORMAL": a0 + 1, "COLOR_0": a0 + 2}, "indices": a0 + 3, "mode": 4}]})
        nodes.append({"name": ad, "mesh": len(meshes) - 1})
    j = {"asset": {"version": "2.0", "generator": "voxel_modeller"}, "scene": 0, "scenes": [{"nodes": list(range(len(nodes)))}],
         "nodes": nodes, "meshes": meshes, "accessors": accs, "bufferViews": views, "buffers": [{"byteLength": len(buf)}]}
    js = json.dumps(j).encode()
    while len(js) % 4:
        js += b' '
    while len(buf) % 4:
        buf.append(0)
    out = b'glTF' + struct.pack('<II', 2, 12 + 8 + len(js) + 8 + len(buf))
    out += struct.pack('<I', len(js)) + b'JSON' + js + struct.pack('<I', len(buf)) + b'BIN\x00' + bytes(buf)
    open(yol, 'wb').write(out)
    print("yazildi", yol, len(out) // 1024, "KB", {k: len(v.v) for k, v in modeller.items()})
