#!/usr/bin/env python3
"""Intersecao malha x malha. So conta triangulo que cruza triangulo.
Sem teto. Concavidade sem cruzamento nao entra."""
import struct, sys
from collections import defaultdict
import numpy as np

def load(path):
    f = open(path, "rb").read()
    n = struct.unpack_from("<I", f, 0)[0]
    pos = np.frombuffer(f, dtype="<f4", count=n * 3, offset=4).reshape(n, 3).astype(np.float64)
    off = 4 + n * 12
    ni = struct.unpack_from("<I", f, off)[0]
    idx = np.frombuffer(f, dtype="<u4", count=ni, offset=off + 4).astype(np.int64)
    return pos, idx.reshape(-1, 3)

def edge_hits_tri(p0, p1, a, b, c):
    d = p1 - p0
    e1 = b - a
    e2 = c - a
    pv = np.cross(d, e2)
    det = np.dot(e1, pv)
    if abs(det) < 1e-12:
        return False
    inv = 1.0 / det
    tv = p0 - a
    u = np.dot(tv, pv) * inv
    if u < -1e-6 or u > 1.0 + 1e-6:
        return False
    qv = np.cross(tv, e1)
    v = np.dot(d, qv) * inv
    if v < -1e-6 or u + v > 1.0 + 1e-6:
        return False
    t = np.dot(e2, qv) * inv
    return 1e-5 < t < 1.0 - 1e-5

def tris_cross(a, b, c, d, e, f):
    return (edge_hits_tri(a, b, d, e, f) or edge_hits_tri(b, c, d, e, f) or edge_hits_tri(c, a, d, e, f)
            or edge_hits_tri(d, e, a, b, c) or edge_hits_tri(e, f, a, b, c) or edge_hits_tri(f, d, a, b, c))

def measure(path_a, path_b, label):
    """Triangulos de A que furam B. Profundidade: vertice de A do lado de dentro do plano de B, sem teto."""
    pa, ta = load(path_a)
    pb, tb = load(path_b)
    ba, bb, bc = pb[tb[:, 0]], pb[tb[:, 1]], pb[tb[:, 2]]
    nrm = np.cross(bb - ba, bc - ba)
    ln = np.linalg.norm(nrm, axis=1)
    ln[ln < 1e-12] = 1.0
    nrm = nrm / ln[:, None]
    cell = 0.05
    grid = defaultdict(list)
    lo = np.floor(np.minimum(np.minimum(ba, bb), bc) / cell).astype(int)
    hi = np.floor(np.maximum(np.maximum(ba, bb), bc) / cell).astype(int)
    for i in range(len(tb)):
        for x in range(lo[i, 0], hi[i, 0] + 1):
            for y in range(lo[i, 1], hi[i, 1] + 1):
                for z in range(lo[i, 2], hi[i, 2] + 1):
                    grid[(x, y, z)].append(i)
    worst = 0.0
    where = None
    n_cross = 0
    n_vert = 0
    acc = np.zeros(3)
    seen = set()
    for i, t in enumerate(ta):
        p0, p1, p2 = pa[t[0]], pa[t[1]], pa[t[2]]
        mn = np.minimum(np.minimum(p0, p1), p2)
        mx = np.maximum(np.maximum(p0, p1), p2)
        c0 = np.floor(mn / cell).astype(int)
        c1 = np.floor(mx / cell).astype(int)
        cand = set()
        for x in range(c0[0], c1[0] + 1):
            for y in range(c0[1], c1[1] + 1):
                for z in range(c0[2], c1[2] + 1):
                    cand.update(grid.get((int(x), int(y), int(z)), ()))
        for j in cand:
            if not tris_cross(p0, p1, p2, ba[j], bb[j], bc[j]):
                continue
            n_cross += 1
            # normal de B aponta para dentro: lado positivo e o interior
            for p in (p0, p1, p2):
                key = (round(p[0], 4), round(p[1], 4), round(p[2], 4))
                if key in seen:
                    continue
                seen.add(key)
                sd = float(np.dot(nrm[j], p - ba[j]))
                if sd > 0.001:
                    n_vert += 1
                    acc += p
                    if sd > worst:
                        worst = sd
                        where = p
            break
    centro = None if n_vert == 0 else np.round(acc / n_vert, 3)
    print(f"{label} cruzamentos {n_cross} verts {n_vert} pior_mm {worst * 1000:.1f} onde {None if where is None else np.round(where, 3)} centro {centro}")

if __name__ == "__main__":
    measure(sys.argv[1], sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else "")
