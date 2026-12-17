#!/usr/bin/env python3
"""Encolhe a massa da nadeega que faz o salto de largura.

Medido no GLB (posterior, z<=0), contorno |x|:
  y0,78 max 152 mm -> y0,94 max 248 -> y0,98 max 257 -> y1,10 max 184.
A pose base gira DEF-thigh 16 graus, mas a casca so anda ~6 mm.
DEF-ass nao gira. Nao e osso nem helper.

O que empurra: a propria casca (prim 0/1 de body.011) e, por cima,
buttock_boner_forma soma +35 mm em X na dobra em TODA pose.

Aqui a massa posterior (nao a borda sozinha) aproxima do centro da
banda (x=±0,09) na proporcao em que o contorno passa de uma curva
lisa ~17,5–21 cm. Fenda |x|<0,13, barriga e cintura (y>1,08) ficam.
O delta X do morph opening que aumenta |x| cai para 25% na mesma
faixa; Y/Z do morph ficam. Patch/canal nao entram.
"""
import json, struct, sys
import numpy as np

SRC = sys.argv[1]
DST = sys.argv[2]

YS = np.array([0.82, 0.86, 0.90, 0.94, 0.98, 1.02, 1.06, 1.08])
CUR = np.array([0.180, 0.199, 0.226, 0.248, 0.255, 0.232, 0.209, 0.199])
TGT = np.array([0.178, 0.190, 0.202, 0.210, 0.212, 0.204, 0.192, 0.186])
CX = 0.090


def smoothstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def scale_of(y):
    cur = np.interp(y, YS, CUR)
    tgt = np.interp(y, YS, TGT)
    return (tgt - CX) / np.maximum(cur - CX, 1e-4)


d = bytearray(open(SRC, "rb").read())
ln = struct.unpack("<I", d[12:16])[0]
g = json.loads(d[20:20 + ln])
off = 20 + ln
buf = off + 8


def accessor(ai):
    a = g["accessors"][ai]
    bv = g["bufferViews"][a["bufferView"]]
    ct = a["componentType"]
    dt = {5126: "<f4", 5123: "<u2", 5121: "u1", 5125: "<u4"}[ct]
    nc = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
    stride = bv.get("byteStride", 0)
    o = buf + bv.get("byteOffset", 0) + a.get("byteOffset", 0)
    item = np.dtype(dt).itemsize * nc
    if stride and stride != item:
        raise SystemExit("stride %s no accessor %s" % (stride, ai))
    arr = np.frombuffer(d, dtype=dt, count=a["count"] * nc, offset=o).reshape(-1, nc)
    return arr


def names_of(skin_i):
    sk = g["skins"][skin_i]
    return [g["nodes"][j].get("name", "") for j in sk["joints"]]


def is_butt(nm):
    return (nm.startswith("DEF-ass") or nm.startswith("DEF-pelvis")
            or nm.startswith("DEF-thigh")
            or nm in ("DEF-spine", "DEF-spine.001", "DEF-spine.002"))


def butt_mask(joints, weights, jnames):
    n = joints.shape[0]
    w = weights.reshape(n, -1)
    j = joints.reshape(n, -1).astype(np.int64)
    best = np.argmax(w, axis=1)
    idx = j[np.arange(n), best]
    idx = np.clip(idx, 0, len(jnames) - 1)
    nm = np.array([is_butt(jnames[i]) for i in idx], dtype=bool)
    return nm & (w[np.arange(n), best] > 0.20)


def edit_positions(pos, mask):
    x = pos[:, 0]
    y = pos[:, 1]
    z = pos[:, 2]
    ax = np.abs(x)
    # massa posterior, fora da fenda e da cintura/barriga
    region = (mask & (z < 0.02) & (y > 0.82) & (y < 1.08)
              & (ax > 0.055) & (ax < 0.36))
    s = scale_of(y)
    t = smoothstep(0.13, 0.22, ax) * smoothstep(0.82, 0.86, y) * (1.0 - smoothstep(1.04, 1.08, y))
    k = 1.0 + (s - 1.0) * t
    cx = np.sign(x) * CX
    # sign(0) nao deve existir na regiao (ax>0.055)
    nx = cx + (x - cx) * k
    out = pos.copy()
    use = region & (t > 0.001) & (k < 0.999)
    out[use, 0] = nx[use]
    # Fundo da dobra: a profundidade salta de -37 mm em y0,88 para
    # -102 mm em y0,92 (prateleira no perfil). A massa de baixo vem
    # um pouco para frente; a coroa (y>0,97) fica.
    gz = np.exp(-0.5 * ((y - 0.905) / 0.028) ** 2)
    kz = 1.0 - 0.22 * gz
    tz = smoothstep(0.08, 0.14, ax) * smoothstep(-0.05, -0.09, z) * (y > 0.84) * (y < 0.98)
    zz = -0.025 + (z + 0.025) * (1.0 + (kz - 1.0) * tz)
    zuse = region & (tz > 0.02)
    out[zuse, 2] = zz[zuse]
    return out, use


def edit_morph_outward(rest_before, delta, region):
    out = delta.copy()
    x0 = rest_before[:, 0]
    x1 = x0 + delta[:, 0]
    outward = np.abs(x1) > np.abs(x0) + 1e-5
    use = region & outward
    out[use, 0] = delta[use, 0] * 0.25
    return out, use


def run_mesh(prim, jnames, with_morph):
    _, pos_v = None, accessor(prim["attributes"]["POSITION"])
    pos = np.array(pos_v, dtype=np.float32)
    joints = np.array(accessor(prim["attributes"]["JOINTS_0"]))
    weights = np.array(accessor(prim["attributes"]["WEIGHTS_0"]), dtype=np.float32)
    dom = butt_mask(joints, weights, jnames)
    new_pos, region = edit_positions(pos, dom)
    n = int(region.sum())
    before = pos[region, 0]
    after = new_pos[region, 0]
    mean = float(np.mean(np.abs(after) - np.abs(before)) * 1000) if n else 0.0
    pos_v[:] = new_pos
    morph_n = 0
    if with_morph:
        tgt = prim.get("targets") or []
        if tgt and "POSITION" in tgt[0]:
            d_v = accessor(tgt[0]["POSITION"])
            delta = np.array(d_v, dtype=np.float32)
            new_d, used = edit_morph_outward(pos, delta, region)
            morph_n = int(used.sum())
            d_v[:] = new_d
    return n, mean, morph_n, len(pos)


report = []
jnames = names_of(g["nodes"][930]["skin"])
for pi in (0, 1):
    prim = g["meshes"][3]["primitives"][pi]
    n, mean, morph_n, nv = run_mesh(prim, jnames, True)
    report.append("pele prim %d verts %d massa %d dx_medio_mm %.1f morph %d" % (
        pi, nv, n, mean, morph_n))

coat_node = g["nodes"][929]
if "skin" not in coat_node:
    report.append("casaco sem skin")
else:
    cskin = names_of(coat_node["skin"])
    for pi, prim in enumerate(g["meshes"][2]["primitives"]):
        if "JOINTS_0" not in prim["attributes"]:
            continue
        n, mean, _, nv = run_mesh(prim, cskin, False)
        if n:
            report.append("casaco prim %d verts %d massa %d dx_medio_mm %.1f" % (
                pi, nv, n, mean))

open(DST, "wb").write(d)
print("\n".join(report))
print("escreveu", DST, len(d))
