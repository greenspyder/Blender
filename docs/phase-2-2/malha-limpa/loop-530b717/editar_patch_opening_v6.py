#!/usr/bin/env python3
"""Patch opening v6 (loop 530b717): folha mais estreita/vertical,
anus menor e rosado (sem losango marrom), lobos menos saturados e
fenda central escura. So primitiva patch.mesh.anatomica (mesh 3,
prim 3): base + delta opening + COLOR_0. Idempotente via extras."""
import json, struct, sys
import numpy as np

path = sys.argv[1] if len(sys.argv) > 1 else "DynamicInteraction/game/assets/hibana.glb"
data = open(path, "rb").read()
assert data[:4] == b"glTF"
jlen = struct.unpack("<I", data[12:16])[0]
g = json.loads(data[20:20 + jlen])
off = 20 + jlen
blen = struct.unpack("<I", data[off:off + 4])[0]
binbuf = bytearray(data[off + 8:off + 8 + blen])
mesh = g["meshes"][3]
if mesh.get("extras", {}).get("openingV6"):
    print("ja aplicado"); raise SystemExit
prim = mesh["primitives"][3]

def view(acc_i):
    acc = g["accessors"][acc_i]; bv = g["bufferViews"][acc["bufferView"]]
    dt = {5126: np.float32, 5123: np.uint16, 5125: np.uint32}[acc["componentType"]]
    n = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[acc["type"]]
    a = np.frombuffer(binbuf, dtype=dt, count=acc["count"] * n,
                      offset=bv.get("byteOffset", 0) + acc.get("byteOffset", 0))
    return a.reshape(acc["count"], n).copy(), acc, bv

def write(acc_i, arr):
    acc = g["accessors"][acc_i]; bv = g["bufferViews"][acc["bufferView"]]
    raw = arr.astype(np.float32).tobytes()
    start = bv.get("byteOffset", 0) + acc.get("byteOffset", 0)
    binbuf[start:start + len(raw)] = raw
    if arr.shape[1] == 3:
        acc["min"] = arr.min(0).tolist(); acc["max"] = arr.max(0).tolist()

base, _, _ = view(prim["attributes"]["POSITION"])
delta, _, _ = view(prim["targets"][0]["POSITION"])
opened = base + delta
col, _, _ = view(prim["attributes"]["COLOR_0"])

def xscale(y):
    # anus estreito, folha vaginal vertical estreita, ponta fina
    pts_y = np.array([0.80, 0.83, 0.87, 0.895, 0.91, 0.94, 0.99])
    pts_s = np.array([0.78, 0.80, 0.82, 0.78, 0.72, 0.72, 0.85])
    return np.interp(y, pts_y, pts_s)

for P in (base, opened):
    P[:, 0] *= xscale(P[:, 1])
# anus: centro recua um pouco p/ dentro (anel, nao losango plano)
anus = (base[:, 1] > 0.905) & (np.abs(base[:, 0]) < 0.010)
base[anus, 2] += 0.004; opened[anus, 2] += 0.004

pink = col[:, 3] > 0.5
y = base[:, 1]
# anus rosado claro, sem marrom escuro
m = pink & (y > 0.905)
col[m, :3] = col[m, :3] * 0.45 + np.array([0.82, 0.55, 0.50]) * 0.55
# lacinho entre anus e vagina: clareia junto
m = pink & (y > 0.885) & (y <= 0.905)
col[m, :3] = col[m, :3] * 0.6 + np.array([0.80, 0.52, 0.49]) * 0.4
# lobos vaginais menos saturados
m = pink & (y <= 0.885)
col[m, :3] = col[m, :3] * 0.65 + np.array([0.78, 0.48, 0.46]) * 0.35
# fenda central escura e fina
m = pink & (y <= 0.89) & (np.abs(base[:, 0]) < 0.0035)
col[m, :3] = col[m, :3] * 0.35 + np.array([0.35, 0.12, 0.14]) * 0.65

write(prim["attributes"]["POSITION"], base)
write(prim["targets"][0]["POSITION"], opened - base)
write(prim["attributes"]["COLOR_0"], col)
mesh.setdefault("extras", {})["openingV6"] = "loop-530b717"
jb = json.dumps(g, separators=(",", ":")).encode()
jb += b" " * ((4 - len(jb) % 4) % 4)
out = struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(jb) + 8 + len(binbuf))
out += struct.pack("<II", len(jb), 0x4E4F534A) + jb
out += struct.pack("<II", len(binbuf), 0x004E4942) + bytes(binbuf)
open(path, "wb").write(out)
for label, P in (("base", base), ("open", opened)):
    for name, y0, y1 in (("anus", .905, .94), ("vag", .83, .885)):
        m = pink & (P[:, 1] >= y0) & (P[:, 1] < y1)
        print(label, name, "largura mm", round(float(P[m,0].max()-P[m,0].min())*1000, 1))
print("ok", path)
