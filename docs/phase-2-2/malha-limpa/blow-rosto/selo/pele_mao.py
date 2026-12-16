#!/usr/bin/env python3
"""Distancia minima pele do braco x rosto (verts). Nao e cruzamento."""
import sys
import numpy as np
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
# cross.py vive no repo; este script recebe dois bins.
def load(path):
    f = open(path, "rb").read()
    import struct
    n = struct.unpack_from("<I", f, 0)[0]
    pos = np.frombuffer(f, dtype="<f4", count=n * 3, offset=4).reshape(n, 3).astype(np.float64)
    return pos

def min_mm(a, b):
    if len(a) > 6000:
        a = a[:: max(1, len(a) // 6000)]
    if len(b) > 8000:
        b = b[:: max(1, len(b) // 8000)]
    best = 1e9
    step = 1500
    aa = np.asarray(a)
    bb = np.asarray(b)
    for i in range(0, len(bb), step):
        chunk = bb[i:i + step]
        d2 = (aa * aa).sum(1)[:, None] + (chunk * chunk).sum(1)[None, :] - 2.0 * aa.dot(chunk.T)
        best = min(best, float(np.sqrt(np.maximum(d2, 0.0).min())))
    return best * 1000.0

if __name__ == "__main__":
    print(sys.argv[3], "mao_pele_mm", round(min_mm(load(sys.argv[1]), load(sys.argv[2])), 1))
