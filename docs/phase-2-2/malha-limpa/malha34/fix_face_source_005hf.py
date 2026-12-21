"""0.0.5hf source-mesh face fix: close head.002 skin holes + clean forehead + conform eyes + clean Mint hair.

Context:
- Original bake source (hibana.base.glb / patch_posed.json) is absent in this container.
- Starts from published 0.0.5he hibana.glb (md5 06cf71a7) + repo assets:
  docs/phase-2-2/malha-limpa/malha34/cabelo_mint_cc0.glb
  docs/phase-2-2/malha-limpa/malha34/eye_claude/eye_prims.npz
- Root cause: skin.face.003 had 4 open geometric holes (2 eye cutouts y[1.649,1.696],
  2 brow cutouts y[1.692,1.713]). Realtime lineart outlined those holes as dark triangles.
  SCALP_PAINT smeared dark purple down to y=1.662 across the exposed forehead.
  Mint hair was shredded into floating spikes by extreme stagger/out/curl/splay/seg/part.
- Untouched: mouth, skin.lips, boca.fonte, teeth, tongue, canal.garganta, body, jaw, chin, neck, rig.

Usage: python3 fix_face_source_005hf.py <in_base.glb> <out.glb>
"""
import json
import math
import os
import struct
import sys
import numpy as np

E = lambda k, d: float(os.environ.get(k, d))

IN_GLB = sys.argv[1]
OUT_GLB = sys.argv[2]
HERE = os.path.dirname(os.path.abspath(__file__))
MINT_GLB = os.path.join(HERE, "cabelo_mint_cc0.glb")
EYE_NPZ = os.path.join(HERE, "eye_claude", "eye_prims.npz")

d = open(IN_GLB, "rb").read()
ln = struct.unpack("<I", d[12:16])[0]
g = json.loads(d[20:20 + ln])
off = 20 + ln
bln = struct.unpack("<I", d[off:off + 4])[0]
buf = bytearray(d[off + 8:off + 8 + bln])


def acc(i):
    a = g["accessors"][i]
    bv = g["bufferViews"][a["bufferView"]]
    ct = {5126: "f4", 5123: "u2", 5125: "u4", 5121: "u1", 5122: "i2", 5120: "i1"}[a["componentType"]]
    n = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}[a["type"]]
    return np.frombuffer(
        bytes(buf), dtype=ct, count=a["count"] * n,
        offset=bv.get("byteOffset", 0) + a.get("byteOffset", 0)
    ).reshape(-1, n).copy()


def add_view(raw):
    while len(buf) % 4:
        buf.append(0)
    g["bufferViews"].append(dict(buffer=0, byteOffset=len(buf), byteLength=len(raw)))
    buf.extend(raw)
    return len(g["bufferViews"]) - 1


def add_acc(values, kind, comp):
    values = np.ascontiguousarray(values)
    a = dict(bufferView=add_view(values.tobytes()), componentType=comp,
             count=len(values), type=kind)
    if kind == "VEC3":
        a.update(min=values.min(0).tolist(), max=values.max(0).tolist())
    g["accessors"].append(a)
    return len(g["accessors"]) - 1


def write_acc(i, values):
    a = g["accessors"][i]
    bv = g["bufferViews"][a["bufferView"]]
    raw = np.ascontiguousarray(values).tobytes()
    assert len(raw) == bv["byteLength"], (len(raw), bv["byteLength"])
    buf[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + len(raw)] = raw
    if a["type"] == "VEC3":
        a["min"] = values.min(0).tolist()
        a["max"] = values.max(0).tolist()


def srgb2lin(c):
    return [((v + 0.055) / 1.055) ** 2.4 if v > 0.04045 else v / 12.92 for v in c[:3]] + [c[3] if len(c) > 3 else 1.0]


def ss(a, b, x):
    t = np.clip((x - a) / max(b - a, 1e-9), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def add_mat(name, color, blend=False, rough=1.0, unlit=True):
    m = dict(
        name=name, doubleSided=True,
        pbrMetallicRoughness=dict(baseColorFactor=srgb2lin(color), metallicFactor=0.0, roughnessFactor=rough)
    )
    if unlit:
        m["extensions"] = {"KHR_materials_unlit": {}}
    if blend:
        m["alphaMode"] = "BLEND"
    g["materials"].append(m)
    return len(g["materials"]) - 1


HEAD = 7

# ---------------------------------------------------------------------------
# 1. Close the 4 open face holes (2 eye cutouts + 2 brow cutouts) in skin.face.003
#    and clean the exposed forehead COLOR_0 smudge.
# ---------------------------------------------------------------------------
p0 = g["meshes"][HEAD]["primitives"][0]
assert g["materials"][p0["material"]].get("name") == "skin.face.003"

pos = acc(p0["attributes"]["POSITION"]).astype(np.float64)
nrm = acc(p0["attributes"]["NORMAL"]).astype(np.float64)
uv0 = acc(p0["attributes"]["TEXCOORD_0"]).astype(np.float64)
uv1 = acc(p0["attributes"]["TEXCOORD_1"]).astype(np.float64)
jnt = acc(p0["attributes"]["JOINTS_0"]).astype(np.int32)
wgt = acc(p0["attributes"]["WEIGHTS_0"]).astype(np.float64)
col = acc(p0["attributes"]["COLOR_0"]).astype(np.float64)
tri = acc(p0["indices"]).ravel().astype(np.int32).reshape(-1, 3)

# Clean exposed forehead COLOR_0 (keep ear tint untouched and dark scalp high/back).
# Optional: undo the +105.8mm cheek/muzzle beak against original hibana_original.glb.
ORIG_GLB = os.environ.get("ORIG_GLB", "")
BEAK_FIX = E("BEAK_FIX", 0.85)
if ORIG_GLB and BEAK_FIX > 0.0:
    od = open(ORIG_GLB, "rb").read()
    oln = struct.unpack("<I", od[12:16])[0]
    og = json.loads(od[20:20 + oln])
    ooff = 20 + oln
    obln = struct.unpack("<I", od[ooff:ooff + 4])[0]
    obuf = od[ooff + 8:ooff + 8 + obln]
    op0 = og["meshes"][HEAD]["primitives"][0]
    oa = og["accessors"][op0["attributes"]["POSITION"]]
    obv = og["bufferViews"][oa["bufferView"]]
    opos = np.frombuffer(
        obuf, dtype="f4", count=oa["count"] * 3,
        offset=obv.get("byteOffset", 0) + oa.get("byteOffset", 0)
    ).reshape(-1, 3).astype(np.float64)
    assert len(opos) == len(pos), (len(opos), len(pos))
    # Restore clean anime face z/x in cheek/jaw/mouth band (y < 1.648), keeping clean narrow x.
    # Preserves mouth lift (y unchanged) and keeps exact match with skin.lips z[0.143,0.160].
    m_z = np.clip((1.648 - opos[:, 1]) / 0.025, 0.0, 1.0) * np.clip((pos[:, 2] - 0.06) / 0.04, 0.0, 1.0)
    target_z = opos[:, 2] + E("FACE_Z_OFFSET", 0.005)
    # Soft natural anime cheek volume (max 6-12mm, never 106mm!).
    _cv = E("SOFT_CHEEK_Z", 0.007)
    if _cv:
        _cw = np.exp(-0.5 * ((np.abs(opos[:, 0]) - 0.048) / 0.025) ** 2) \
            * np.exp(-0.5 * ((opos[:, 1] - 1.568) / 0.028) ** 2) \
            * np.clip((opos[:, 2] - 0.08) / 0.05, 0.0, 1.0)
        target_z = target_z + _cv * _cw
    pos[:, 2] = pos[:, 2] * (1.0 - BEAK_FIX * m_z) + target_z * (BEAK_FIX * m_z)
    # Smoothly pull out the flared square cheek horns back to clean anime jaw width (x ratio ~0.86).
    jaw_x_scale = E("JAW_X_SCALE", 0.86)
    tx_jaw = opos[:, 0] * jaw_x_scale
    _xm = np.clip((1.635 - opos[:, 1]) / 0.025, 0.0, 1.0) * np.clip((pos[:, 2] - 0.04) / 0.05, 0.0, 1.0)
    pos[:, 0] = pos[:, 0] * (1.0 - BEAK_FIX * _xm) + tx_jaw * (BEAK_FIX * _xm)
    # Keep mouth vertical height cleanly aligned with skin.lips (y_orig + 0.010 lift).
    _ym = np.clip((1.620 - opos[:, 1]) / 0.020, 0.0, 1.0) * np.clip((pos[:, 2] - 0.07) / 0.05, 0.0, 1.0)
    ty = opos[:, 1] + E("MOUTH_Y_LIFT", 0.010)
    if E("BEAK_Y_FIX", 0.0) > 0.0:
        pos[:, 1] = pos[:, 1] * (1.0 - E("BEAK_Y_FIX", 0.0) * _ym) + ty * (E("BEAK_Y_FIX", 0.0) * _ym)
    print(f"Applied BEAK_FIX={BEAK_FIX:.2f} cheek_z_max={pos[:,2].max():.4f} soft_cheek={_cv}")

_fh_clear_y = E("FOREHEAD_COLOR_Y", 1.730)
_fh_fade_w = E("FOREHEAD_COLOR_W", 0.025)
_fh_clear_x = E("FOREHEAD_COLOR_X", 0.100)
_w_clear = np.clip((_fh_clear_y - pos[:, 1]) / max(_fh_fade_w, 1e-4), 0.0, 1.0)
_w_clear = _w_clear * _w_clear * (3.0 - 2.0 * _w_clear)
_w_clear = _w_clear * np.clip((pos[:, 2] - 0.075) / 0.030, 0.0, 1.0)
_w_clear = np.where((np.abs(pos[:, 0]) < _fh_clear_x) & (pos[:, 1] > 1.660), _w_clear,
                    np.where(np.abs(pos[:, 0]) < 0.086, _w_clear, 0.0))
col = col * (1.0 - _w_clear[:, None]) + np.array([1.0, 1.0, 1.0])[None, :] * _w_clear[:, None]
# 0.0.5hk orelha palida: sombra final na concha (gate apos clear da testa).
_es = E('EAR_SHADE', 0.0)
if _es:
    _ew = np.clip((np.abs(pos[:,0])-0.078)/0.020,0,1) * np.exp(-0.5*((pos[:,1]-1.632)/0.040)**2) * np.clip((0.125-pos[:,2])/0.055,0,1)
    col *= (1.0-_es*_ew)[:,None]

# Find TRUE geometric boundary loops (merging vertices within 0.1 mm).
k2id = {}
canon = np.zeros(len(pos), dtype=np.int32)
cpos_list = []
c2rep = []
for i, v in enumerate(pos):
    k = (round(float(v[0]), 4), round(float(v[1]), 4), round(float(v[2]), 4))
    cid = k2id.get(k)
    if cid is None:
        cid = len(cpos_list)
        k2id[k] = cid
        cpos_list.append(v)
        c2rep.append(i)
    canon[i] = cid
cpos = np.array(cpos_list, dtype=np.float64)
ctri = canon[tri]

ecnt = {}
for a, b, c in ctri:
    if a == b or b == c or c == a:
        continue
    for u, v in ((a, b), (b, c), (c, a)):
        e = (min(int(u), int(v)), max(int(u), int(v)))
        ecnt[e] = ecnt.get(e, 0) + 1

bedges = [e for e, cnt in ecnt.items() if cnt == 1]
adj = {}
for u, v in bedges:
    adj.setdefault(u, []).append(v)
    adj.setdefault(v, []).append(u)

visited = set()
raw_loops = []
for start in adj:
    if start in visited:
        continue
    comp = []
    cur = start
    prev = -1
    while True:
        comp.append(cur)
        visited.add(cur)
        nbrs = [nb for nb in adj[cur] if nb != prev]
        nxt = next((nb for nb in nbrs if nb not in visited), None)
        if nxt is None:
            break
        prev = cur
        cur = nxt
    raw_loops.append(comp)

HAIRF = 5


def blend_weights(b_reps, w_norm):
    dense = {}
    for vi, ww in zip(b_reps, w_norm):
        if ww < 1e-6:
            continue
        for k in range(4):
            bw = wgt[vi, k] * ww
            if bw > 1e-6:
                bj = int(jnt[vi, k])
                dense[bj] = dense.get(bj, 0.0) + bw
    top = sorted(dense.items(), key=lambda kv: -kv[1])[:4]
    s = sum(v for _, v in top) or 1.0
    oj = [0, 0, 0, 0]
    ow = [0.0, 0.0, 0.0, 0.0]
    for k, (bj, bw) in enumerate(top):
        oj[k] = bj
        ow[k] = bw / s
    return oj, ow


new_pos, new_nrm, new_uv0, new_uv1 = list(pos), list(nrm), list(uv0), list(uv1)
new_jnt, new_wgt, new_col, new_tri = list(jnt), list(wgt), list(col), list(tri)

closed_loops = 0
for loop in raw_loops:
    lp = cpos[loop]
    cx, cy, cz = lp.mean(0)
    if len(loop) > 100 or cy < 1.64 or cy > 1.72 or cz < 0.11:
        continue
    xs, ys = lp[:, 0], lp[:, 1]
    if np.sum(xs * np.roll(ys, -1) - np.roll(xs, -1) * ys) < 0:
        loop = list(reversed(loop))
    n_b = len(loop)
    b_reps = [c2rep[cid] for cid in loop]
    b_pos = cpos[loop]
    b_nrm, b_uv0, b_uv1 = nrm[b_reps], uv0[b_reps], uv1[b_reps]
    is_eye = n_b >= 40
    center_z_bias = E("HOLE_Z_BIAS", 0.0020) if is_eye else 0.0005
    ring_fracs = [0.68, 0.35] if is_eye else [0.50]

    def make_vert(tx, ty):
        d2 = (b_pos[:, 0] - tx) ** 2 + (b_pos[:, 1] - ty) ** 2 + 1e-6
        ww = 1.0 / d2
        ww /= ww.sum()
        tz = float(np.dot(ww, b_pos[:, 2])) + center_z_bias * max(0.0, 1.0 - math.hypot((tx - cx) / 0.028, (ty - cy) / 0.024))
        tn = ww @ b_nrm
        tn /= max(np.linalg.norm(tn), 1e-9)
        oj, ow = blend_weights(b_reps, ww)
        vi = len(new_pos)
        new_pos.append([tx, ty, tz])
        new_nrm.append(tn)
        new_uv0.append(ww @ b_uv0)
        new_uv1.append(ww @ b_uv1)
        new_jnt.append(oj)
        new_wgt.append(ow)
        new_col.append([1.0, 1.0, 1.0])
        return vi

    outer_ring = list(b_reps)
    for vi in outer_ring:
        new_col[vi] = [1.0, 1.0, 1.0]
    rings = [outer_ring]
    for frac in ring_fracs:
        rings.append([make_vert(cx + (b_pos[k, 0] - cx) * frac, cy + (b_pos[k, 1] - cy) * frac) for k in range(n_b)])

    def add_tri_ccw(a, b, c):
        va, vb, vc = np.array(new_pos[a]), np.array(new_pos[b]), np.array(new_pos[c])
        fnz = float(np.cross(vb - va, vc - va)[2])
        new_tri.append([a, b, c] if fnz >= 0 else [a, c, b])

    for r in range(len(rings) - 1):
        r0, r1 = rings[r], rings[r + 1]
        for k in range(n_b):
            kn = (k + 1) % n_b
            add_tri_ccw(r0[k], r0[kn], r1[kn])
            add_tri_ccw(r0[k], r1[kn], r1[k])
    ctr_i = make_vert(float(cx), float(cy))
    last_r = rings[-1]
    for k in range(n_b):
        add_tri_ccw(last_r[k], last_r[(k + 1) % n_b], ctr_i)
    closed_loops += 1
    print(f"Closed hole loop n={n_b} center=({cx:.4f},{cy:.4f},{cz:.4f}) is_eye={is_eye}")

pos_arr = np.asarray(new_pos, dtype=np.float32)
assert len(pos_arr) < 65535, len(pos_arr)
p0["attributes"]["POSITION"] = add_acc(pos_arr, "VEC3", 5126)
p0["attributes"]["NORMAL"] = add_acc(np.asarray(new_nrm, dtype=np.float32), "VEC3", 5126)
p0["attributes"]["TEXCOORD_0"] = add_acc(np.asarray(new_uv0, dtype=np.float32), "VEC2", 5126)
p0["attributes"]["TEXCOORD_1"] = add_acc(np.asarray(new_uv1, dtype=np.float32), "VEC2", 5126)
p0["attributes"]["JOINTS_0"] = add_acc(np.asarray(new_jnt, dtype=np.uint16), "VEC4", 5123)
p0["attributes"]["WEIGHTS_0"] = add_acc(np.asarray(new_wgt, dtype=np.float32), "VEC4", 5126)
p0["attributes"]["COLOR_0"] = add_acc(np.asarray(new_col, dtype=np.float32), "VEC3", 5126)
p0["indices"] = add_acc(np.asarray(new_tri, dtype=np.uint16).ravel(), "SCALAR", 5123)
print(f"skin.face.003 closed_loops={closed_loops} verts {len(pos)}->{len(pos_arr)} tris {len(tri)}->{len(new_tri)}")

HEAD_JOINT = 7

# ---------------------------------------------------------------------------
# 2. Fast surface heightfield z(x, y) on the newly closed skin.face.003.
# ---------------------------------------------------------------------------
front_pts = pos_arr[(pos_arr[:, 2] > 0.115) & (pos_arr[:, 1] > 1.60) & (pos_arr[:, 1] < 1.73)].astype(np.float64)


def skin_z_at(xy):
    out = np.zeros(len(xy), dtype=np.float64)
    for i, (px, py) in enumerate(xy):
        d2 = (front_pts[:, 0] - px) ** 2 + (front_pts[:, 1] - py) ** 2
        idx_k = np.argpartition(d2, 12)[:12]
        ww = 1.0 / (d2[idx_k] + 2e-6)
        ww /= ww.sum()
        out[i] = float(np.dot(ww, front_pts[idx_k, 2]))
    return out


# ---------------------------------------------------------------------------
# 3. Rebuild eye/socket/lash/brow conformed to the closed skin.face.003.
#    Removes rosto.olho.claude.fill and bulbous rosto.palpebra dome bump.
# ---------------------------------------------------------------------------
drop_mats = {
    "rosto.olho.claude.socket",
    "rosto.olho.claude.eye",
    "rosto.olho.claude.lash",
    "rosto.olho.claude.brow",
    "rosto.olho.claude.fill",
    "rosto.palpebra",
}
g["meshes"][HEAD]["primitives"] = [
    p for p in g["meshes"][HEAD]["primitives"]
    if g["materials"][p["material"]].get("name") not in drop_mats
]

ed = np.load(EYE_NPZ)
EYE_X = E("EYE_X", 0.0475)
EYE_Y = E("EYE_Y", 1.658)
EYE_SX = E("EYE_SX", 1.28)
EYE_SY = E("EYE_SY", 0.94)
BROW_DY = E("BROW_DY", 0.009)
BROW_SY = E("BROW_SY", 0.14)
BROW_SX = E("BROW_SX", 0.68)


def eye_cols(p_raw):
    side = np.sign(p_raw[:, 0])
    s = side * p_raw[:, 0] - 0.029
    t = p_raw[:, 1] + 0.012
    u = np.clip(s / 0.015, -1.0, 1.0)
    up = 0.024 * 0.62 * np.power(np.maximum(1.0 - u * u, 0.0), 0.55) * (1.0 + 0.12 * u) + 0.0012 * u
    band = 1.0 - ss(0.0012, 0.0062, up - t)
    sclera = np.array([E("SCLERA_R", 0.94), E("SCLERA_G", 0.87), E("SCLERA_B", 0.85)])
    c = np.tile(sclera, (len(p_raw), 1))
    c = c * (1.0 - 0.28 * band[:, None]) + np.array([0.80, 0.60, 0.58]) * 0.28 * band[:, None]
    t0 = E("IRIS_T0", 0.0030)
    rx = E("IRIS_RX", 0.0092)
    ry = E("IRIS_RY", 0.0084)
    dd = np.column_stack([s / rx, (t - t0) / ry])
    r = np.linalg.norm(dd, axis=1)
    v = np.clip((t - (t0 - ry)) / (2.0 * ry), 0.0, 1.0)
    ic = np.array([0.66, 0.40, 0.22]) * (1.0 - ss(0.15, 0.88, v)[:, None]) + np.array([0.24, 0.12, 0.07]) * ss(0.15, 0.88, v)[:, None]
    limbal = ss(0.80, 0.96, r)
    ic = ic * (1.0 - limbal[:, None]) + np.array([0.12, 0.06, 0.04]) * limbal[:, None]
    iris_a = 1.0 - ss(0.92, 1.06, r)
    c = c * (1.0 - iris_a[:, None]) + ic * iris_a[:, None]
    pup_a = 1.0 - ss(0.82, 1.08, np.linalg.norm(dd / np.array([0.40, 0.48]), axis=1))
    c = c * (1.0 - pup_a[:, None]) + np.array([0.04, 0.02, 0.02]) * pup_a[:, None]
    h1_a = 1.0 - ss(0.75, 1.15, np.linalg.norm(np.column_stack([s + 0.30 * 0.0085, t - (t0 + 0.40 * 0.0095)]), axis=1) / (0.24 * 0.0085))
    h2_a = 1.0 - ss(0.75, 1.15, np.linalg.norm(np.column_stack([s - 0.32 * 0.0085, t - (t0 - 0.42 * 0.0095)]), axis=1) / (0.11 * 0.0085))
    c = c * (1.0 - h1_a[:, None]) + np.array([1.0, 1.0, 1.0]) * h1_a[:, None]
    c = c * (1.0 - h2_a[:, None]) + np.array([0.98, 0.94, 0.92]) * h2_a[:, None]
    top_sh = 1.0 - ss(0.0005 - E("LID_COVER", 0.005), 0.0038 - E("LID_COVER", 0.005), up - t)
    c *= (1.0 - E("LID_SHADE", 0.42) * top_sh[:, None])
    return np.column_stack([np.clip(c, 0.0, 1.0), np.ones(len(p_raw))])


def socket_cols(p_raw, sc):
    depth = sc[:, 1] if sc.shape[1] > 1 else np.zeros(len(p_raw))
    c = np.tile(np.array([0.92, 0.72, 0.65]), (len(p_raw), 1))
    return np.column_stack([c * (1.0 - 0.16 * depth[:, None]), np.ones(len(p_raw))])


def make_prim(verts, idx, mat, colors=None, flat_normal=True):
    verts = np.asarray(verts, dtype="f4")
    idx = np.asarray(idx, dtype="u4").ravel()
    if flat_normal:
        nrms = np.tile(np.array([0.0, 0.0, 1.0], "f4"), (len(verts), 1))
    else:
        nrms = np.zeros_like(verts)
        tri_i = idx.reshape(-1, 3)
        fn = np.cross(verts[tri_i[:, 1]] - verts[tri_i[:, 0]], verts[tri_i[:, 2]] - verts[tri_i[:, 0]])
        for k in range(3):
            np.add.at(nrms, tri_i[:, k], fn)
        ln_ = np.linalg.norm(nrms, axis=1, keepdims=True)
        nrms = np.where(ln_ > 1e-9, nrms / np.maximum(ln_, 1e-9), np.array([0.0, 0.0, 1.0], "f4"))
    attrs = dict(
        POSITION=add_acc(verts, "VEC3", 5126),
        NORMAL=add_acc(nrms.astype("f4"), "VEC3", 5126),
        JOINTS_0=add_acc(np.tile([HEAD_JOINT, 0, 0, 0], (len(verts), 1)).astype("u2"), "VEC4", 5123),
        WEIGHTS_0=add_acc(np.tile([1.0, 0.0, 0.0, 0.0], (len(verts), 1)).astype("f4"), "VEC4", 5126),
    )
    if colors is not None:
        attrs["COLOR_0"] = add_acc(np.asarray(colors, dtype="f4"), "VEC4", 5126)
    return dict(attributes=attrs, indices=add_acc(idx, "SCALAR", 5125), material=mat)

# Conform layer offsets directly above the closed skin.face.003 surface.
for nm, z_off, mat_rgb in [
    ("socket", 0.0014, [0.90, 0.72, 0.66, 1.0]),
    ("eye",    0.0024, [1.0, 1.0, 1.0, 1.0]),
    ("lash",   0.0038, [0.22, 0.14, 0.14, 1.0]),
    ("brow",   0.0036, [1.0, 1.0, 1.0, 1.0]),
]:
    pr = ed[nm + "_pos"].astype(np.float64).copy()
    pi_idx = ed[nm + "_idx"]
    sd = np.sign(pr[:, 0])
    sx_m = EYE_SX * (0.98 if nm == "socket" else (0.96 if nm == "lash" else 1.0))
    sy_m = EYE_SY * (0.96 if nm == "socket" else 1.0)
    x = sd * (EYE_X + (pr[:, 0] - sd * 0.029) * sx_m)
    y = EYE_Y + (pr[:, 1] + 0.012) * sy_m
    if nm == "lash":
        y = EYE_Y + (y - EYE_Y) * E("LASH_SY", 0.90) + E("LASH_DY", -0.0012)
        x = sd * EYE_X + (x - sd * EYE_X) * E("LASH_SX", 0.96)
    if nm == "brow":
        cy_b = EYE_Y + BROW_DY
        x = sd * EYE_X + (x - sd * EYE_X) * BROW_SX
        y = cy_b + (y - (EYE_Y + 0.012 * EYE_SY)) * BROW_SY
        u_b = np.clip((x - sd * EYE_X) / 0.018, -1.0, 1.0)
        y = cy_b + (y - cy_b) * (1.0 - 0.55 * np.abs(u_b) ** 1.4) + 0.0020 * np.maximum(-sd * u_b, 0.0) - 0.0025 * np.maximum(sd * u_b, 0.0) ** 1.6
    base_z = skin_z_at(np.column_stack([x, y]))
    z = base_z + z_off
    if nm == "eye":
        dx_e = (x - sd * EYE_X) / 0.019
        dy_e = (y - EYE_Y) / 0.012
        z += E("EYE_BULGE", 0.0005) * np.clip(1.0 - dx_e * dx_e - dy_e * dy_e, 0.0, 1.0)
    verts = np.column_stack([x, y, z])
    if nm == "eye":
        cc = eye_cols(pr)
    elif nm == "socket":
        cc = socket_cols(pr, ed["socket_col"])
    elif nm == "lash":
        cc = np.tile([0.20, 0.12, 0.12, 1.0], (len(verts), 1))
    else:
        cc = np.tile([E("BROW_R", 0.28), E("BROW_G", 0.20), E("BROW_B", 0.24), 1.0], (len(verts), 1))
    mid = add_mat("rosto.olho.claude." + nm, mat_rgb)
    g["meshes"][HEAD]["primitives"].append(make_prim(verts, pi_idx, mid, colors=cc, flat_normal=True))
    print(f"Conformed {nm:6s}: verts={len(verts)} x[{x.min():.4f},{x.max():.4f}] y[{y.min():.4f},{y.max():.4f}] z[{z.min():.4f},{z.max():.4f}]")

# Re-conform nose line/tip cleanly below the eye level on the closed skin.
for p in g["meshes"][HEAD]["primitives"]:
    nm = g["materials"][p["material"]].get("name")
    if nm in ("rosto.face_nose", "rosto.face_nose_tip"):
        vp = acc(p["attributes"]["POSITION"]).astype(np.float64)
        vp[:, 1] += E("NOSE_DY", -0.008)
        nz = skin_z_at(vp[:, :2])
        vp[:, 2] = nz + (0.0030 if nm == "rosto.face_nose_tip" else 0.0022)
        write_acc(p["attributes"]["POSITION"], vp.astype("f4"))

# ---------------------------------------------------------------------------
# 4. Rebuild rosto.cabelo.mint cleanly from cabelo_mint_cc0.glb.
# ---------------------------------------------------------------------------
md = open(MINT_GLB, "rb").read()
mln = struct.unpack("<I", md[12:16])[0]
mg = json.loads(md[20:20 + mln])
moff = 20 + mln
mbln = struct.unpack("<I", md[moff:moff + 4])[0]
mbuf = md[moff + 8:moff + 8 + mbln]


def macc(i):
    a = mg["accessors"][i]
    bv = mg["bufferViews"][a["bufferView"]]
    ct = {5126: "f4", 5123: "u2", 5125: "u4"}[a["componentType"]]
    n = {"SCALAR": 1, "VEC3": 3}[a["type"]]
    return np.frombuffer(mbuf, dtype=ct, count=a["count"] * n,
                         offset=bv.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, n).copy()


mpr = mg["meshes"][0]["primitives"][0]
mv = macc(mpr["attributes"]["POSITION"]).astype(np.float64)
midx = macc(mpr["indices"]).ravel().astype(np.int32)

mv[:, 0] *= E("MINT_SX", 1.03)
mv[:, 1] = E("MINT_Y", 1.812) + mv[:, 1] * E("MINT_SY", 0.614)
mv[:, 2] = E("MINT_Z", 0.044) + mv[:, 2] * E("MINT_SZ", 0.68)

_mt = np.clip((1.62 - mv[:, 1]) / 0.36, 0.0, 1.0)
mv[:, 0] *= 1.0 - E("MINT_TAPER", 0.20) * _mt * _mt
mv[:, 2] -= E("MINT_BACK_FLAT", 0.30) * _mt * np.clip(-mv[:, 2], 0.0, None)
_fr = np.clip((mv[:, 2] - 0.08) / 0.05, 0.0, 1.0) * np.clip((mv[:, 1] - 1.66) / 0.05, 0.0, 1.0)
mv[:, 2] += E("MINT_BANG_Z", 0.019) * _fr

par = list(range(len(mv)))


def find(a):
    while par[a] != a:
        par[a] = par[par[a]]
        a = par[a]
    return a


for a, b in zip(midx[0::3], midx[1::3]):
    ra, rb = find(int(a)), find(int(b))
    if ra != rb:
        par[ra] = rb
for a, b in zip(midx[1::3], midx[2::3]):
    ra, rb = find(int(a)), find(int(b))
    if ra != rb:
        par[ra] = rb
roots = np.array([find(i) for i in range(len(mv))])
lock_lum = np.ones(len(mv), dtype=np.float64)

_stag = E("MINT_STAGGER", 0.160)
_fringe_trim = E("MINT_FRINGE_TRIM", 0.055)
for r in np.unique(roots):
    m = roots == r
    if m.sum() < 40:
        continue
    c = mv[m].mean(axis=0)
    h = ((int(r) * 2654435761) % 1000) / 1000.0
    lock_lum[m] = 1.0 + E("MINT_LOCK_TONE", 0.82) * (h - 0.5)
    if c[1] > 1.66 and c[2] > 0.04:
        bw = np.clip((1.70 - mv[m, 1]) / 0.04, 0.0, 1.0)
        mv[m, 1] += _fringe_trim * h * bw * bw
        _sep = E("MINT_FRINGE_SEP", 0.74)
        mv[m, 0] += (c[0] - mv[m, 0]) * _sep * bw * bw
        mv[m, 2] += E("MINT_FRINGE_ZSEP", 0.036) * (h - 0.5) * bw
        continue
    low = np.clip((1.62 - mv[m, 1]) / 0.30, 0.0, 1.0)
    _ec = E('MINT_EAR_COVER', 0.0)
    if _ec and abs(c[0]) > 0.055 and c[1] > 1.45:
        _eg = np.exp(-0.5*((mv[m,1]-1.632)/0.055)**2)
        mv[m,0] = c[0] + (mv[m,0]-c[0])*(1.0+_ec*_eg)
        mv[m,2] = c[2] + (mv[m,2]-c[2])*(1.0+_ec*0.7*_eg)
    mv[m, 1] += _stag * h * low * low
    _lsep = E("MINT_LOCK_SEP", 0.052)
    mv[m, 0] += np.sign(c[0]) * _lsep * (h - 0.3) * low
    mv[m, 2] -= E("MINT_LOCK_ZSEP", 0.052) * (h - 0.5) * low

# Clean anime hair vertex shading (low stripe amp so back hair reads sleek, not corduroy).
ph = 0.5 + 0.5 * np.cos(mv[:, 0] * E("MINT_STRIPE_K", 120.0) + mv[:, 2] * 30.0)
tip = np.clip((1.60 - mv[:, 1]) / 0.42, 0.0, 1.0)
ring = np.exp(-((mv[:, 1] - E("MINT_RING_Y", 1.745)) / 0.022) ** 2) * np.clip((mv[:, 2] - 0.02) / 0.08, 0.0, 1.0)
_sa = E("MINT_STRIPE_AMP", 0.54)
lum = ((1.0 - _sa * 0.5) + _sa * ph) * (1.0 + 0.14 * tip) * lock_lum + E("MINT_RING_AMP", 0.30) * ring
mvc = np.stack([lum * 0.96, lum * 0.93, lum * 1.06, np.ones(len(mv))], axis=1)

hair_mat_i = add_mat(
    "rosto.cabelo.mint",
    [E("MINT_R", 0.135), E("MINT_G", 0.108), E("MINT_B", 0.168), 1.0],
    rough=0.52, unlit=False
)
g["meshes"][HAIRF]["primitives"] = [make_prim(mv, midx, hair_mat_i, colors=mvc, flat_normal=False)]
print(f"Rebuilt rosto.cabelo.mint cleanly: verts={len(mv)} x[{mv[:,0].min():.3f},{mv[:,0].max():.3f}] y[{mv[:,1].min():.3f},{mv[:,1].max():.3f}] z[{mv[:,2].min():.3f},{mv[:,2].max():.3f}]")

# ---------------------------------------------------------------------------
# 5. Validate every accessor and write output GLB.
# ---------------------------------------------------------------------------
_ct = {5120: 1, 5121: 1, 5122: 2, 5123: 2, 5125: 4, 5126: 4}
_nc = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
bad = []
for i, a in enumerate(g["accessors"]):
    if "bufferView" not in a:
        continue
    bv = g["bufferViews"][a["bufferView"]]
    need = a.get("byteOffset", 0) + a["count"] * _nc[a["type"]] * _ct[a["componentType"]]
    if bv.get("byteStride") and a["count"] > 1:
        need = a.get("byteOffset", 0) + (a["count"] - 1) * bv["byteStride"] + _nc[a["type"]] * _ct[a["componentType"]]
    if need > bv["byteLength"]:
        bad.append(i)
assert not bad, f"Invalid accessors: {bad}"

g["buffers"][0]["byteLength"] = len(buf)
js = json.dumps(g).encode()
js += b" " * (-len(js) % 4)
bb = bytes(buf) + b"\x00" * (-len(buf) % 4)
total = 12 + 8 + len(js) + 8 + len(bb)
with open(OUT_GLB, "wb") as f:
    f.write(struct.pack("<III", 0x46546C67, 2, total))
    f.write(struct.pack("<II", len(js), 0x4E4F534A))
    f.write(js)
    f.write(struct.pack("<II", len(bb), 0x004E4942))
    f.write(bb)
print("OK", OUT_GLB, total, "bad_accessors=0")



