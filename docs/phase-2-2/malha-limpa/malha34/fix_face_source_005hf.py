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

# REBUILD_ZERO (2026-12-27, Lucas: "Ta tudo destruido faca do 0"):
# para dose incremental. Superficie julgada reconstruida de fonte
# limpa num desenho unico (rosto/cabelo/nadegas abaixo); campos
# FACE_ZERO3..23 e BUTT_* empilhados desligados por default.
# HF_REBUILD_ZERO=0 reproduz 2225729 byte-identico.
if float(os.environ.get("REBUILD_ZERO", 1.0)):
    for _k in (["FACE_ZERO%d" % _i for _i in range(3, 24)]
               + ["BUTT_DOME", "BUTT_ROUND_DOSE"]
               + ["BUTT_CREASE%d_DOSE" % _i for _i in range(2, 14)]):
        if _k not in ("FACE_ZERO4",):
            os.environ.setdefault(_k, "0")
    os.environ.setdefault("FACE_ZERO_THIN", "0.12")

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
BEAK_FIX = E("BEAK_FIX", 0.96)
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
    n_orig = len(opos)
    assert len(pos) >= n_orig, (n_orig, len(pos))
    p_orig = pos[:n_orig]
    # Restore clean anime face z/x in cheek/jaw/mouth band (y < 1.662), keeping clean narrow x.
    m_z = np.clip((1.662 - opos[:, 1]) / 0.030, 0.0, 1.0) * np.clip((p_orig[:, 2] - 0.06) / 0.04, 0.0, 1.0)
    target_z = opos[:, 2] + E("FACE_Z_OFFSET", -0.022) # 0.0.5ia bico perfil # 0.0.5hz bico perfil # 0.0.5hr bico nariz/labio perfil recua
    # Soft natural anime cheek volume centered on cheek apple (y~1.592), no lower chin pouch.
    _cv = E("SOFT_CHEEK_Z", 0.004) # bochecha-massa: focinho perfil recua # cena neutra 4: focinho perfil recua
    if _cv:
        _cw = np.exp(-0.5 * ((np.abs(opos[:, 0]) - E("SOFT_CHEEK_CX", 0.046)) / 0.026) ** 2) \
            * np.exp(-0.5 * ((opos[:, 1] - E("SOFT_CHEEK_CY", 1.605)) / 0.026) ** 2) \
            * np.clip((opos[:, 2] - 0.08) / 0.05, 0.0, 1.0)
        target_z = target_z + _cv * _cw
    _cl = E("CHEEK_LOBE_Z", 0.002) # bochecha-massa # 0.0.5ib lobo bochecha/mandibula topologia
    if _cl:
        _lw = np.exp(-0.5 * ((np.abs(opos[:, 0]) - 0.038) / 0.020) ** 2) * np.exp(-0.5 * ((opos[:, 1] - 1.565) / 0.020) ** 2) * np.clip((opos[:, 2] - 0.08) / 0.05, 0.0, 1.0)
        target_z = target_z + _cl * _lw
    _cc = E("CHEEK_CREASE_Z", 0.012)
    if _cc:
        _kw = np.exp(-0.5 * ((np.abs(opos[:, 0]) - 0.030) / 0.010) ** 2) * np.exp(-0.5 * ((opos[:, 1] - 1.600) / 0.018) ** 2) * np.clip((opos[:, 2] - 0.08) / 0.05, 0.0, 1.0)
        target_z = target_z - _cc * _kw
    p_orig[:, 2] = p_orig[:, 2] * (1.0 - BEAK_FIX * m_z) + target_z * (BEAK_FIX * m_z)
    # Smoothly pull flared cheek horns back to clean anime jaw width (x ratio ~0.85).
    jaw_x_scale = E("JAW_X_SCALE", 0.85)
    tx_jaw = opos[:, 0] * jaw_x_scale
    _xm = np.clip((1.645 - opos[:, 1]) / 0.028, 0.0, 1.0) * np.clip((p_orig[:, 2] - 0.04) / 0.05, 0.0, 1.0)
    p_orig[:, 0] = p_orig[:, 0] * (1.0 - BEAK_FIX * _xm) + tx_jaw * (BEAK_FIX * _xm)
    # Keep mouth vertical height aligned with skin.lips (y_orig + 0.010 lift).
    _ym = np.clip((1.620 - opos[:, 1]) / 0.020, 0.0, 1.0) * np.clip((p_orig[:, 2] - 0.07) / 0.05, 0.0, 1.0)
    ty = opos[:, 1] + E("MOUTH_Y_LIFT", 0.010)
    if E("BEAK_Y_FIX", 0.0) > 0.0:
        p_orig[:, 1] = p_orig[:, 1] * (1.0 - E("BEAK_Y_FIX", 0.0) * _ym) + ty * (E("BEAK_Y_FIX", 0.0) * _ym)
    pos[:n_orig] = p_orig
    print(f"Applied BEAK_FIX={BEAK_FIX:.2f} cheek_z_max={pos[:,2].max():.4f} soft_cheek={_cv}")

# Recess skin slightly inside the eye-socket band so skin.face.003 never clips through the upper iris/lid.
_ew_rec = np.exp(-0.5 * ((np.abs(pos[:, 0]) - 0.043) / 0.018) ** 2) \
    * np.exp(-0.5 * ((pos[:, 1] - 1.652) / 0.013) ** 2) \
    * np.clip((pos[:, 2] - 0.12) / 0.025, 0.0, 1.0)
pos[:, 2] -= 0.0020 * _ew_rec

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
_es = E('EAR_SHADE', 0.55)
if _es:
    _ew = np.clip((np.abs(pos[:,0])-0.078)/0.020,0,1) * np.exp(-0.5*((pos[:,1]-1.632)/0.040)**2) * np.clip((0.125-pos[:,2])/0.055,0,1)
    col *= (1.0-_es*_ew)[:,None]
# Sombra de bochecha COLOR_0 (sonda bochecha-fonte 2026-12-22):
# runtime do rosto e UNSHADED + vertex color, entao volume da
# bochecha so le por COLOR_0 assado; o clear da testa acima apaga
# a sombra que o bake pintou (99% branco puro na bochecha frontal
# = parede plana). Pintar DEPOIS do clear, dose por env
# (HF_CHEEK_COLOR no bake; 0 = default byte-identico, escala
# sugerida 0,65). Gaussianas: oco sob maca, linha da mandibula
# (gate frontal baixo, z>30mm), nasolabial, canto da boca, vinco
# do queixo; luz da maca negativa so compensa overlap.
_ccol = E("CHEEK_COLOR", 1.25) # cena neutra 4: parede cinza-rosada suaviza
if _ccol:
    def _g(cx, sx, cy, sy):
        return np.exp(-0.5 * ((np.abs(pos[:, 0]) - cx) / sx) ** 2) \
            * np.exp(-0.5 * ((pos[:, 1] - cy) / sy) ** 2)
    _fr = np.clip((pos[:, 2] - 0.07) / 0.05, 0.0, 1.0)
    _fr_jaw = np.clip((pos[:, 2] - 0.03) / 0.05, 0.0, 1.0)
    _shade = (0.20 * _g(0.055, 0.024, 1.578, 0.020)
              + 0.10 * _g(0.031, 0.007, 1.598, 0.018)
              + 0.08 * _g(0.026, 0.006, 1.586, 0.008)
              + 0.10 * np.exp(-0.5 * (pos[:, 0] / 0.020) ** 2)
              * np.exp(-0.5 * ((pos[:, 1] - 1.562) / 0.007) ** 2)
              - 0.05 * _g(0.042, 0.024, 1.615, 0.022)) * _fr \
        + 0.13 * _g(0.050, 0.022, 1.552, 0.013) * _fr_jaw
    _shade = np.clip(_shade, 0.0, 0.30) * _ccol
    col = col * (1.0 - _shade[:, None] * np.array([1.0, 0.93, 0.90])[None, :])
    print("CHEEK_COLOR", _ccol, "shade max", float(_shade.max()),
          "verts>0.05", int((_shade > 0.05).sum()))

# Geometria da bochecha em repouso (cena neutra 3a rodada): parede
# rosada frontal e teto de cor proxy; volume le por silhueta/perfil:
# maca avanca, oco sob a maca e transicao do queixo recuam, sem
# mexer no centro da boca. HF_CHEEK_GEO=0 = default byte-identico.
_cgeo = E("CHEEK_GEO", 0.9) # cena neutra 4: maca/oco/queixo leem mais
if _cgeo:
    def _gg(cx, sx, cy, sy):
        return np.exp(-0.5 * ((np.abs(pos[:, 0]) - cx) / sx) ** 2) \
            * np.exp(-0.5 * ((pos[:, 1] - cy) / sy) ** 2)
    _frg = np.clip((pos[:, 2] - 0.07) / 0.05, 0.0, 1.0)
    pos[:, 2] += _cgeo * _frg * (
        0.0045 * _gg(0.044, 0.020, 1.612, 0.020)
        - 0.0035 * _gg(0.052, 0.022, 1.578, 0.018)
        - 0.0025 * np.exp(-0.5 * (pos[:, 0] / 0.024) ** 2)
        * np.exp(-0.5 * ((pos[:, 1] - 1.560) / 0.010) ** 2))
    print("CHEEK_GEO", _cgeo)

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
tri_arr = np.asarray(new_tri, dtype=np.int32)
# Open clean mouth slit in skin.face.003 (removes center cap triangles covering boca.fonte).
if E("MOUTH_HOLE", 1):
    _rx_h = E("MOUTH_HOLE_RX", 0.020)
    _ry_h = E("MOUTH_HOLE_RY", 0.005)
    _cy_h = E("MOUTH_HOLE_CY", 1.5865)
    # Sonda cena neutra 2026-12-22 (2a rodada): z>0.145 so pegava a
    # ponta frontal (zmax da pele na boca ~0.147); a parede da pele
    # seguia cobrindo a boca.fonte (miolo palido no repouso, fala sem
    # interior; some escondendo skin.face.003). HF_MOUTH_HOLE_Z baixa
    # o corte p/ a metade frontal (default vigente cena neutra 2).
    _z_h = E("MOUTH_HOLE_Z", 0.10)
    _tc = pos_arr[tri_arr].mean(axis=1)
    _keep = ~((_tc[:, 2] > _z_h) & (((_tc[:, 0] / _rx_h) ** 2 + ((_tc[:, 1] - _cy_h) / _ry_h) ** 2) < 1.0))
    _removed = int((~_keep).sum())
    tri_arr = tri_arr[_keep]
    # Smooth sawtooth boundary vertices of the mouth hole onto the clean rim ellipse.
    _ec = {}
    for _a, _b, _c in tri_arr:
        for _u, _v in ((_a, _b), (_b, _c), (_c, _a)):
            _ek = (min(int(_u), int(_v)), max(int(_u), int(_v)))
            _ec[_ek] = _ec.get(_ek, 0) + 1
    _m_rim = set()
    for (_u, _v), _cnt in _ec.items():
        if _cnt == 1:
            for _vi in (_u, _v):
                _p = pos_arr[_vi]
                if _p[2] > _z_h and abs(_p[0]) < max(0.032, _rx_h + 0.0115) and abs(_p[1] - _cy_h) < max(0.014, _ry_h + 0.008):
                    _m_rim.add(_vi)
    for _vi in _m_rim:
        _px, _py = float(pos_arr[_vi, 0]), float(pos_arr[_vi, 1]) - _cy_h
        _ang = math.atan2(_py / _ry_h, _px / _rx_h)
        pos_arr[_vi, 0] = _rx_h * math.cos(_ang)
        pos_arr[_vi, 1] = _cy_h + _ry_h * math.sin(_ang)
    print(f"Opened skin.face.003 mouth slit: removed {_removed} inner tris, smoothed {len(_m_rim)} rim verts")

# Rosto sombreado (2026-12-22, cena neutra sombreada): parede
# rosada frontal e teto do UNSHADED + COLOR_0 cinza (bochecha
# 0,884 cinza, queixo 0,832, testa 0,69) e sombrear com as
# normais da fonte nao muda a folha (sonda Godot: media frontal
# ny=0,74, cone pra cima; folha_sonda_shade ~ base mais cinza).
# UV do rosto sobreposto (area UV total 2,13 > 1) nao permite
# mapa SDF/textura: volume vem de normal proxy elipsoide/esfera
# por regiao com mascara suave (padrao facelab) + COLOR_0 quente
# rico (sombra quente r>g>b, nunca cinza) + perfil: bochecha
# baixa/mandibula recuam, queixo/nariz avancam leve, filtro
# recua. Runtime sombreia skin.face.*/skin.lips (pose_stage_core);
# olho/blush/bolsa seguem unshaded. HF_FACE_SHADE=0 reproduz o
# GLB anterior byte-identico; sub-doses p/ variante.
_fs = E("FACE_SHADE", 1) # default vigente cena neutra sombreada; 0 = GLB anterior
if _fs:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0])
    def _fg(cx, sx, cy, sy):
        return np.exp(-0.5 * ((_ax - cx) / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    def _fc(sx, cy, sy):
        return np.exp(-0.5 * (_pp[:, 0] / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    _front = ss(0.045, 0.095, _pp[:, 2]) * np.clip((1.755 - _pp[:, 1]) / 0.030, 0.0, 1.0)
    # --- geometria de perfil ---
    _fgeo = E("FACE_GEO", 1.0)
    if _fgeo:
        _pp[:, 2] += _fs * _fgeo * _front * (
            -0.0060 * E("FACE_CHEEK_REC", 1.0) * _fg(0.056, 0.024, 1.574, 0.020)
            - 0.0040 * _fg(0.062, 0.020, 1.552, 0.016)
            + 0.0045 * E("FACE_CHIN_Z", 1.6) * _fc(0.021, 1.556, 0.013)
            + 0.0025 * E("FACE_NOSE_Z", 1.4) * _fc(0.012, 1.624, 0.013)
            - 0.0030 * E("FACE_PHILTRUM", 0.5) * _fc(0.016, 1.600, 0.010)
            + 0.0030 * _fg(0.044, 0.020, 1.614, 0.019))
        pos_arr = _pp.astype(np.float32)
        _pp = pos_arr.astype(np.float64)
    # --- COLOR_0 quente rico (AO falso, dose moderada: a luz
    # sombreada ja modela; dobrar sombra suja de cinza) ---
    _fcol = E("FACE_COLOR", 1.45)
    if _fcol:
        _sh = (0.15 * ss(0.048, 0.092, _ax)
               + 0.13 * _fg(0.056, 0.023, 1.576, 0.019)
               + 0.12 * _fg(0.052, 0.024, 1.550, 0.014)
               + 0.10 * np.clip((1.562 - _pp[:, 1]) / 0.030, 0.0, 1.0) * ss(0.018, 0.045, _ax)
               + 0.09 * _fg(0.072, 0.018, 1.662, 0.030)
               + 0.05 * _fg(0.031, 0.007, 1.598, 0.018)
               + 0.05 * _fg(0.017, 0.006, 1.614, 0.020)
               + 0.04 * _fc(0.020, 1.562, 0.007)
               + 0.045 * _fg(0.043, 0.020, 1.638, 0.008)
               - 0.06 * _fg(0.042, 0.022, 1.616, 0.020)
               - 0.05 * _fc(0.014, 1.635, 0.035)
               - 0.04 * _fc(0.035, 1.695, 0.030)
               - 0.05 * _fc(0.020, 1.555, 0.014))
        _sh = np.clip(_sh, -0.07, 0.34) * _fcol
        _tgt = np.clip(1.0 - _sh[:, None] * np.array([0.85, 1.15, 1.22])[None, :], 0.0, 1.02)
        _col_arr = np.asarray(new_col, dtype=np.float64)
        _dark_scalp = (_col_arr.mean(axis=1) < 0.35) & (_pp[:, 1] > 1.70)
        _m = (_front * _fs * np.where(_dark_scalp, 0.0, 1.0))[:, None]
        new_col = list(_col_arr * (1.0 - _m) + _tgt * _m)
    # --- normais proxy elipsoide + esferas locais ---
    _fproxy = E("FACE_PROXY", 0.78)
    if _fproxy:
        _tri = tri_arr.astype(np.int64)
        _fn = np.cross(_pp[_tri[:, 1]] - _pp[_tri[:, 0]], _pp[_tri[:, 2]] - _pp[_tri[:, 0]])
        _gn = np.zeros_like(_pp)
        for _k in range(3):
            np.add.at(_gn, _tri[:, _k], _fn)
        _gl = np.linalg.norm(_gn, axis=1, keepdims=True)
        _gn = np.where(_gl > 1e-12, _gn / np.maximum(_gl, 1e-12), np.array([0.0, 0.0, 1.0]))
        _fm = (_pp[:, 2] > 0.10) & (_pp[:, 1] > 1.50) & (_pp[:, 1] < 1.72)
        if _gn[_fm, 2].mean() < 0:
            _gn = -_gn
        _cen = np.array([0.0, 1.632, 0.038])
        _rad = np.array([0.082, 0.118, 0.108])
        _pn = (_pp - _cen) / (_rad ** 2)
        for _cx, _cy, _cz, _sx, _sy, _w in (
                (0.042, 1.612, 0.105, 0.026, 0.024, 0.45),   # maca
                (0.0, 1.622, 0.128, 0.013, 0.016, 0.55),     # nariz
                (0.0, 1.555, 0.085, 0.024, 0.018, 0.40)):    # queixo
            _g = (np.exp(-0.5 * ((_ax - _cx) / _sx) ** 2)
                  * np.exp(-0.5 * ((_pp[:, 1] - _cy) / _sy) ** 2) * _front)
            _sn = _pp - np.stack([np.sign(_pp[:, 0]) * _cx, np.full(len(_pp), _cy),
                                  np.full(len(_pp), _cz)], axis=1)
            _sl = np.linalg.norm(_sn, axis=1, keepdims=True)
            _sn = _sn / np.maximum(_sl, 1e-9)
            _pn = _pn / np.maximum(np.linalg.norm(_pn, axis=1, keepdims=True), 1e-9)
            _pn = _pn * (1.0 - (_w * _g)[:, None]) + _sn * (_w * _g)[:, None]
        _pn = _pn / np.maximum(np.linalg.norm(_pn, axis=1, keepdims=True), 1e-9)
        _wm = _fproxy * ss(0.0, 0.060, _pp[:, 2]) * (1.0 - ss(0.088, 0.108, _ax)) \
            * np.clip((1.770 - _pp[:, 1]) / 0.040, 0.0, 1.0) * _fs
        _nn = _gn * (1.0 - _wm[:, None]) + _pn * _wm[:, None]
        _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
        new_nrm = list(_nn)
        print("FACE_SHADE", _fs, "proxy", _fproxy, "color", _fcol, "geo", _fgeo,
              "frontN", _nn[_fm].mean(axis=0).round(3))

# Proporcao terco inferior (2026-12-22 cena neutra rosto-proporcao):
# residual da rodada sombreada = rosto largo embaixo/comprido,
# perfil focinho + queixo longo diagonal. Medido na fonte (gate
# fede09ec): largura frontal z>90mm y1,62=150 y1,59=129 y1,58=117
# y1,57=95 y1,56=61 (taper brusco = triangulo diagonal longo),
# queixo frontal y1,552 z115, boca y1,586 (terco inf 34mm vs
# nariz-boca 38mm). HF_PROP dose: estreita mandibula/bochecha
# baixa (gate |x|>30mm, borda do buraco da boca intacta), sobe
# queixo/jaw (centro da boca intacto: lift so |x|>28mm ou
# y<1,578), recua queixo no perfil. Boca/olho/blush/nariz
# conformam depois sobre a pele nova (skin_z_at). 0 = identico.
_prop = E("PROP", 1.0) # default vigente rosto-proporcao; 0 = anterior
if _prop:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0])
    _band = ss(1.545, 1.575, _pp[:, 1]) * (1.0 - ss(1.605, 1.635, _pp[:, 1]))
    _nar = E("PROP_NARROW", 0.10) * _prop * _band \
        * ss(0.030, 0.055, _ax) * ss(0.030, 0.080, _pp[:, 2])
    _pp[:, 0] *= (1.0 - _nar)
    _lift_w = np.maximum(
        ss(0.028, 0.045, _ax) * np.clip((1.612 - _pp[:, 1]) / 0.045, 0.0, 1.0),
        np.clip((1.578 - _pp[:, 1]) / 0.026, 0.0, 1.0))
    _lift_w = _lift_w * _lift_w * (3.0 - 2.0 * _lift_w) \
        * ss(0.010, 0.050, _pp[:, 2])
    _pp[:, 1] += E("PROP_LIFT", 0.007) * _prop * _lift_w
    _chin = np.exp(-0.5 * (_pp[:, 0] / 0.022) ** 2) \
        * np.exp(-0.5 * ((_pp[:, 1] - 1.558) / 0.014) ** 2) \
        * ss(0.060, 0.100, _pp[:, 2])
    _pp[:, 2] -= E("PROP_CHIN_REC", 0.004) * _prop * _chin
    pos_arr = _pp.astype(np.float32)
    print("PROP", _prop, "narrow_max", float(_nar.max()),
          "lift_max_mm", float(E("PROP_LIFT", 0.007) * _prop * _lift_w.max() * 1000))

# Massa/topologia da bochecha (2026-12-22 cena neutra bochecha-massa):
# dose env saturou (SOFT_CHEEK/CHEEK_GEO/FACE_CHEEK_REC/FACE_COLOR
# fortes = folha ~base, focinho ate pior). Sonda na fonte: plato
# z x30-50mm 134-146mm plano em y1,59-1,62 + normal proxy uniforme
# + COLOR_0 parede 0,94 vs maca 1,00 (contraste 6%) = parede rosada
# frontal; coluna x40 z144 na altura da boca (focinho); queixo
# largura z>110mm so 18mm em y1,56 (apontado). Bloco novo pos-PROP
# (boca/blush/olho conformam depois via skin_z_at): domo da maca
# alto, oco sob a maca, vale nasolabial separando massa da boca,
# transicao mandibula, queixo alargado/arredondado; cor quente
# sombra/luz acompanhando; normal proxy local maca convexa + oco
# concavo. HF_CHEEK_MASS=0 identico ao anterior.
_cmass = E("CHEEK_MASS", 1.5) # oval-espinho: domo/oco mais fortes quebram parede; 1.2 = anterior
if _cmass:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0])
    def _mg(cx, sx, cy, sy):
        return np.exp(-0.5 * ((_ax - cx) / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    _mfr = ss(0.045, 0.095, _pp[:, 2]) * np.clip((1.660 - _pp[:, 1]) / 0.025, 0.0, 1.0)
    _pp[:, 2] += _cmass * _mfr * (
        0.0060 * _mg(0.046, 0.018, 1.618, 0.014)
        - 0.0070 * _mg(0.052, 0.020, 1.584, 0.013)
        - 0.0040 * _mg(0.026, 0.010, 1.602, 0.016)
        - 0.0040 * _mg(0.048, 0.018, 1.560, 0.011)
        + 0.0020 * np.exp(-0.5 * (_pp[:, 0] / 0.018) ** 2)
        * np.exp(-0.5 * ((_pp[:, 1] - 1.558) / 0.010) ** 2))
    _chin_w = _mg(0.017, 0.009, 1.558, 0.011) * ss(0.060, 0.095, _pp[:, 2])
    _pp[:, 0] *= (1.0 + 0.10 * _cmass * _chin_w)
    pos_arr = _pp.astype(np.float32)
    _sh = (0.16 * _mg(0.052, 0.022, 1.582, 0.015)
           + 0.10 * _mg(0.028, 0.008, 1.598, 0.018)
           + 0.12 * _mg(0.050, 0.020, 1.556, 0.012)
           - 0.05 * _mg(0.046, 0.020, 1.618, 0.016))
    _sh = np.clip(_sh, -0.06, 0.30) * _cmass
    _col_arr = np.asarray(new_col, dtype=np.float64)
    _tgt = np.clip(_col_arr * (1.0 - _sh[:, None] * np.array([0.85, 1.15, 1.22])[None, :]), 0.0, 1.05)
    _m = (_mfr * np.where(_col_arr.mean(axis=1) < 0.35, 0.0, 1.0))[:, None]
    new_col = list(_col_arr * (1.0 - _m) + _tgt * _m)
    _nn = np.asarray(new_nrm, dtype=np.float64)
    for _cx, _cy, _cz, _sx, _sy, _w, _sgn in (
            (0.046, 1.618, 0.098, 0.022, 0.018, 0.55, 1.0),
            (0.052, 1.584, 0.122, 0.024, 0.016, 0.45, -1.0)):
        _g = _mg(_cx, _sx, _cy, _sy) * _mfr
        _sn = _pp - np.stack([np.sign(_pp[:, 0]) * _cx, np.full(len(_pp), _cy),
                              np.full(len(_pp), _cz)], axis=1)
        _sn = _sgn * _sn / np.maximum(np.linalg.norm(_sn, axis=1, keepdims=True), 1e-9)
        _nn = _nn * (1.0 - (_w * _cmass * _g)[:, None]) + _sn * (_w * _cmass * _g)[:, None]
    _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
    new_nrm = list(_nn)
    print("CHEEK_MASS", _cmass)

# Perfil/queixo (2026-12-22 cena neutra perfil-queixo): residual da
# bochecha-massa = focinho bojo projeta no perfil + queixo apontado/
# recuado. Sonda na fonte (baa8a079): labio z141,0 em y1,594 vs
# queixo z113,9 em y1,558 (27mm a frente), coluna x40 z144,4 em
# y1,606/136,4 em y1,598 (massa baixa a frente), queixo largura
# z>110mm so 19,6mm em y1,560. Bloco pos-CHEEK_MASS (boca/blush/
# nariz conformam depois via skin_z_at; bolsa/lingua recuam junto
# abaixo, morph aberto compensa igual -- cavidade nao abre):
# coluna boca/bochecha baixa recua, vinco mental separa, queixo
# avanca/alarga com massa propria + transicao de mandibula, cor e
# normal proxy do queixo acompanham. HF_PROFILE_CHIN=0 identico.
_pq = E("PROFILE_CHIN", 1.45) # oval-espinho: queixo/coluna; 1.3 = anterior
if _pq:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0])
    def _pg(cx, sx, cy, sy):
        return np.exp(-0.5 * ((_ax - cx) / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    def _pc(sx, cy, sy):
        return np.exp(-0.5 * (_pp[:, 0] / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    _pfr = ss(0.040, 0.090, _pp[:, 2]) * np.clip((1.635 - _pp[:, 1]) / 0.025, 0.0, 1.0) \
        * np.clip((_pp[:, 1] - 1.532) / 0.015, 0.0, 1.0)
    _pp[:, 2] += _pq * _pfr * (
        -0.0015 * _pc(0.034, 1.592, 0.020)
        - 0.0070 * _pg(0.042, 0.020, 1.588, 0.022)
        - 0.0025 * _pc(0.018, 1.572, 0.006)
        + 0.0085 * _pc(0.024, 1.560, 0.012)
        + 0.0035 * _pg(0.034, 0.016, 1.562, 0.012))
    _chin_w2 = _pg(0.016, 0.011, 1.560, 0.014) * ss(0.055, 0.090, _pp[:, 2])
    _pp[:, 0] *= (1.0 + 0.18 * _pq * _chin_w2)
    pos_arr = _pp.astype(np.float32)
    _sh = (0.10 * _pc(0.020, 1.572, 0.007)
           + 0.06 * _pg(0.040, 0.018, 1.578, 0.014)
           - 0.04 * _pc(0.022, 1.558, 0.011))
    _sh = np.clip(_sh, -0.05, 0.20) * _pq
    _col_arr = np.asarray(new_col, dtype=np.float64)
    _tgt = np.clip(_col_arr * (1.0 - _sh[:, None] * np.array([0.85, 1.15, 1.22])[None, :]), 0.0, 1.05)
    _m = (_pfr * np.where(_col_arr.mean(axis=1) < 0.35, 0.0, 1.0))[:, None]
    new_col = list(_col_arr * (1.0 - _m) + _tgt * _m)
    _nn = np.asarray(new_nrm, dtype=np.float64)
    _g = _pc(0.026, 1.560, 0.016) * _pfr
    _sn = _pp - np.stack([np.zeros(len(_pp)), np.full(len(_pp), 1.560),
                          np.full(len(_pp), 0.082)], axis=1)
    _sn = _sn / np.maximum(np.linalg.norm(_sn, axis=1, keepdims=True), 1e-9)
    _nn = _nn * (1.0 - (0.50 * _pq * _g)[:, None]) + _sn * (0.50 * _pq * _g)[:, None]
    _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
    new_nrm = list(_nn)
    print("PROFILE_CHIN", _pq)

# Coluna recuada + parede (2026-12-22 selo-coluna): focinho do
# perfil persistia porque o centro da boca nao recuava -- o selo
# runtime derivava do skin.lips legado fixo (media z115,4mm) e
# soltava da boca.fonte (rim z137,9mm) ao recuar 5-9mm (rejeitado
# na perfil-queixo). Runtime SEAL_SRC deriva mira/selo/rim/cavidade
# do centro real da boca.fonte; aqui a coluna centro recua, a
# massa sobe pra maca alta, a parede frontal estreita/oco, vinco
# mental separa do queixo (que fica). Bolsa/dente/lingua/canal/
# legado recuam junto abaixo (profundidade medida nao muda).
# HF_SEAL_COL=0 + envs antigos = anterior byte-identico.
_sc = E("SEAL_COL", 1.0) # default vigente selo-coluna; 0 = anterior
if _sc:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0])
    def _sg(cx, sx, cy, sy):
        return np.exp(-0.5 * ((_ax - cx) / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    def _scen(sx, cy, sy):
        return np.exp(-0.5 * (_pp[:, 0] / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    _sfr = ss(0.040, 0.090, _pp[:, 2]) * np.clip((1.640 - _pp[:, 1]) / 0.025, 0.0, 1.0) \
        * np.clip((_pp[:, 1] - 1.540) / 0.015, 0.0, 1.0)
    _pp[:, 2] += _sc * _sfr * (
        -0.0065 * _scen(0.032, 1.592, 0.017)
        - 0.0030 * _sg(0.038, 0.016, 1.600, 0.018)
        + 0.0035 * _sg(0.047, 0.017, 1.620, 0.013)
        - 0.0025 * _scen(0.020, 1.572, 0.007))
    _nar2 = 0.05 * _sc * ss(0.035, 0.055, _ax) * (1.0 - ss(0.065, 0.085, _ax)) \
        * ss(1.575, 1.590, _pp[:, 1]) * (1.0 - ss(1.612, 1.628, _pp[:, 1])) \
        * ss(0.080, 0.110, _pp[:, 2])
    _pp[:, 0] *= (1.0 - _nar2)
    pos_arr = _pp.astype(np.float32)
    _sh = (0.07 * _sg(0.040, 0.018, 1.588, 0.016)
           + 0.08 * _scen(0.020, 1.572, 0.007)
           - 0.05 * _sg(0.047, 0.019, 1.620, 0.014))
    _sh = np.clip(_sh, -0.06, 0.22) * _sc
    _col_arr = np.asarray(new_col, dtype=np.float64)
    _tgt = np.clip(_col_arr * (1.0 - _sh[:, None] * np.array([0.85, 1.15, 1.22])[None, :]), 0.0, 1.05)
    _m = (_sfr * np.where(_col_arr.mean(axis=1) < 0.35, 0.0, 1.0))[:, None]
    new_col = list(_col_arr * (1.0 - _m) + _tgt * _m)
    print("SEAL_COL", _sc)

# Parede/bojo forma+material (2026-12-22 parede-selo): sonda na
# fonte (ecf4bfcf) -- domo da maca x40-50 z144-145mm (quase
# nariz 156), vale x30 z128-134 (trincheira nasolabial), parede
# x20-40 cor 0,855 vs maca 1,02 estourada vs oco 0,63 marrom:
# contraste de manchas = parede rosada frontal + bojo no perfil.
# Dose dos blocos anteriores saturou; aqui redistribui: domo
# desce, vale/oco preenchem (volume conservado), parede recua
# leve, cor comprime p/ a media quente, normal proxy suaviza o
# penhasco ny da parede. Boca/blush conformam depois.
# HF_WALL_FORM=0 identico ao anterior.
_wf = E("WALL_FORM", 1.0) # parede-selo default; 0 = anterior
if _wf:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0])
    def _wg(cx, sx, cy, sy):
        return np.exp(-0.5 * ((_ax - cx) / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    _wfr = ss(0.040, 0.090, _pp[:, 2]) * np.clip((1.645 - _pp[:, 1]) / 0.025, 0.0, 1.0) \
        * np.clip((_pp[:, 1] - 1.540) / 0.015, 0.0, 1.0)
    _pp[:, 2] += _wf * _wfr * (
        -0.0045 * _wg(0.046, 0.016, 1.618, 0.013)
        + 0.0040 * _wg(0.028, 0.009, 1.600, 0.017)
        + 0.0035 * _wg(0.052, 0.018, 1.584, 0.013)
        - 0.0025 * _wg(0.036, 0.014, 1.596, 0.015)
        + 0.0020 * _wg(0.044, 0.018, 1.606, 0.012))
    pos_arr = _pp.astype(np.float32)
    _sh = (0.06 * _wg(0.046, 0.020, 1.618, 0.016)
           - 0.14 * _wg(0.052, 0.022, 1.582, 0.015)
           - 0.03 * _wg(0.034, 0.016, 1.598, 0.016)
           - 0.08 * _wg(0.048, 0.020, 1.556, 0.013)
           + 0.03 * _wg(0.028, 0.008, 1.600, 0.018))
    _sh = np.clip(_sh, -0.20, 0.12) * _wf
    _col_arr = np.asarray(new_col, dtype=np.float64)
    _tgt = np.clip(_col_arr * (1.0 - _sh[:, None] * np.array([0.85, 1.15, 1.22])[None, :]), 0.0, 1.05)
    _m = (_wfr * np.where(_col_arr.mean(axis=1) < 0.35, 0.0, 1.0))[:, None]
    new_col = list(_col_arr * (1.0 - _m) + _tgt * _m)
    _nn = np.asarray(new_nrm, dtype=np.float64)
    _cen = np.array([0.0, 1.632, 0.038])
    _rad = np.array([0.082, 0.118, 0.108])
    _pn = (_pp - _cen) / (_rad ** 2)
    _pn = _pn / np.maximum(np.linalg.norm(_pn, axis=1, keepdims=True), 1e-9)
    _g = _wg(0.040, 0.024, 1.600, 0.026) * _wfr
    _nn = _nn * (1.0 - (0.35 * _wf * _g)[:, None]) + _pn * (0.35 * _wf * _g)[:, None]
    _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
    new_nrm = list(_nn)
    print("WALL_FORM", _wf)

# Coluna centro/queixo perfil (2026-12-22 coluna-queixo): sonda na
# fonte (247446f9) -- bojo e coluna x40-50 z135-142mm em
# y1,605-1,625 (quase nivel do nariz 156) com trincheira x30
# z105-119; cor maca/filtro 1,01 estourada x parede 0,74 x queixo
# 0,95; queixo centro z124 projeta 9mm sobre o vinco sublabial
# 114,6 e quase alcanca o labio 130,2. Bloco pos-WALL_FORM:
# coluna lateral recua, vale preenche (volume conservado), filtro
# centro recua leve sem mover o centro da boca (selo runtime le
# loops boca.fonte, centro fica), queixo recua/alarga, vinco
# mental separa, cor comprime quente, normal proxy suaviza.
# Boca/blush conformam depois via skin_z_at.
# HF_COL_CHIN=0 identico ao anterior.
_cc2 = E("COL_CHIN", 1.2) # silhueta-redonda: 1.8 esqueletizava; 0 = anterior
if _cc2:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0])
    def _cg(cx, sx, cy, sy):
        return np.exp(-0.5 * ((_ax - cx) / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    def _ccen(sx, cy, sy):
        return np.exp(-0.5 * (_pp[:, 0] / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    _cfr = ss(0.040, 0.090, _pp[:, 2]) * np.clip((1.645 - _pp[:, 1]) / 0.025, 0.0, 1.0) \
        * np.clip((_pp[:, 1] - 1.535) / 0.015, 0.0, 1.0)
    _pp[:, 2] += _cc2 * _cfr * (
        -0.0040 * _cg(0.046, 0.015, 1.618, 0.013)
        - 0.0040 * _cg(0.042, 0.015, 1.600, 0.014)
        + 0.0035 * _cg(0.029, 0.009, 1.600, 0.016)
        + 0.0030 * _cg(0.030, 0.010, 1.588, 0.012)
        - 0.0020 * _ccen(0.014, 1.606, 0.008)
        - 0.0015 * _ccen(0.018, 1.573, 0.006)
        - 0.0025 * _ccen(0.022, 1.559, 0.011)
        + 0.0020 * _cg(0.034, 0.014, 1.565, 0.012))
    _chin_w3 = _cg(0.018, 0.012, 1.560, 0.014) * ss(0.055, 0.090, _pp[:, 2])
    _pp[:, 0] *= (1.0 + 0.10 * _cc2 * _chin_w3)
    pos_arr = _pp.astype(np.float32)
    _sh = (0.10 * _cg(0.046, 0.020, 1.618, 0.016)
           + 0.08 * _ccen(0.016, 1.606, 0.010)
           + 0.06 * _ccen(0.024, 1.559, 0.013)
           - 0.16 * _cg(0.036, 0.018, 1.596, 0.016)
           - 0.12 * _cg(0.052, 0.020, 1.582, 0.015)
           + 0.05 * _ccen(0.020, 1.573, 0.007))
    _sh = np.clip(_sh, -0.22, 0.16) * _cc2
    _col_arr = np.asarray(new_col, dtype=np.float64)
    _tgt = np.clip(_col_arr * (1.0 - _sh[:, None] * np.array([0.85, 1.15, 1.22])[None, :]), 0.0, 1.05)
    _m = (_cfr * np.where(_col_arr.mean(axis=1) < 0.35, 0.0, 1.0))[:, None]
    new_col = list(_col_arr * (1.0 - _m) + _tgt * _m)
    _nn = np.asarray(new_nrm, dtype=np.float64)
    _cen = np.array([0.0, 1.632, 0.038])
    _rad = np.array([0.082, 0.118, 0.108])
    _pn = (_pp - _cen) / (_rad ** 2)
    _pn = _pn / np.maximum(np.linalg.norm(_pn, axis=1, keepdims=True), 1e-9)
    _g = _cg(0.040, 0.026, 1.600, 0.028) * _cfr
    _nn = _nn * (1.0 - (0.35 * _cc2 * _g)[:, None]) + _pn * (0.35 * _cc2 * _g)[:, None]
    _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
    new_nrm = list(_nn)
    print("COL_CHIN", _cc2)

# Proporcao estrutural terco inferior (2026-12-22 prop2-terco):
# sonda na fonte (88967bd7) -- coluna lateral xmax 104mm em
# y1,600 / 99mm em y1,590 (z59-62) colapsa p/ 41mm em y1,570:
# silhueta retangulo ate a boca + diagonal brusca; queixo frente
# z119,6 em y1,560 com penhasco p/ z64,8 em y1,555 (prateleira);
# terco inferior boca-queixo ~36mm vs nariz-boca 38mm. Remap de
# proporcao (perfil linear em y, sem dose gaussiana/cor): coluna
# lateral afunila por faixa de y, terco inferior comprime subindo
# queixo/mandibula (centro da boca e borda do buraco intactos),
# prateleira do queixo arredonda (frente recua, underside avanca).
# Boca/blush conformam depois via skin_z_at. HF_PROP2=0 identico.
_p2 = E("PROP2", 0.5) # silhueta-redonda: 1.4 afunilava demais (esqueletico); 0 = anterior
if _p2:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0])
    _ty = np.interp(_pp[:, 1],
                    [1.550, 1.560, 1.570, 1.580, 1.590, 1.605, 1.620, 1.640],
                    [0.00, 0.00, 0.02, 0.08, 0.12, 0.10, 0.02, 0.00])
    _pp[:, 0] *= (1.0 - _p2 * _ty * ss(0.045, 0.075, _ax)
                  * ss(0.025, 0.050, _pp[:, 2]))
    _lift = _p2 * 0.006 * np.clip((1.574 - _pp[:, 1]) / 0.024, 0.0, 1.0) \
        * ss(0.030, 0.070, _pp[:, 2]) * ss(1.528, 1.548, _pp[:, 1])
    _pp[:, 1] += _lift
    _shelf = np.clip((1.572 - _pp[:, 1]) / 0.014, 0.0, 1.0) \
        * ss(1.542, 1.554, _pp[:, 1])
    _pp[:, 2] -= _p2 * 0.004 * _shelf * ss(0.090, 0.115, _pp[:, 2])
    _under = ss(1.542, 1.550, _pp[:, 1]) * (1.0 - ss(1.558, 1.566, _pp[:, 1])) \
        * ss(0.045, 0.065, _pp[:, 2]) * (1.0 - ss(0.085, 0.105, _pp[:, 2]))
    _pp[:, 2] += _p2 * 0.008 * _under
    pos_arr = _pp.astype(np.float32)
    print("PROP2", _p2, "lift_max_mm", float(_lift.max() * 1000))

# Material/coluna/underside (2026-12-22 material-coluna): sonda na
# fonte (2cc67d53) -- parede rosada = coluna x40-50 z121-134mm em
# y1,60-1,61 com COLOR_0 estourado 1,05/1,05 (acima de 1: placa
# rosa sem modelagem) e normal proxy uniforme ny=-0,33/nz=0,69-0,74;
# underside do queixo cortado reto: ymin frontal 1,5642 plano em
# z95-120mm e penhasco z116,6 (y1,564) -> z70,5 (y1,562), triangulos
# longos p/ a camada underside y~1,568 z60-67 = linha reta no perfil.
# Bloco pos-PROP2: massa da coluna redistribui (coluna recua, vale
# nasolabial preenche, maca sobe, oco sob a maca; volume conservado),
# coluna frontal afunila em x, fundo do queixo curva (frente desce
# mais no centro, underside desce em arco ate o pescoco), cor quente
# rica comprimida (teto <1, sombra quente sob maca/mandibula/
# underside, luz na maca alta), normal proxy diagonal da coluna +
# underside p/ baixo. Boca/blush conformam depois via skin_z_at.
# HF_MAT_COL=0 identico ao anterior.
_mc = E("MAT_COL", 0.5) # silhueta-redonda: 1.0 estreitava coluna; 0 = anterior
if _mc:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0])
    def _kg(cx, sx, cy, sy):
        return np.exp(-0.5 * ((_ax - cx) / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    def _kcen(sx, cy, sy):
        return np.exp(-0.5 * (_pp[:, 0] / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    _kfr = ss(0.040, 0.090, _pp[:, 2]) * np.clip((1.650 - _pp[:, 1]) / 0.025, 0.0, 1.0) \
        * np.clip((_pp[:, 1] - 1.535) / 0.015, 0.0, 1.0)
    _pp[:, 2] += _mc * _kfr * (
        -0.0060 * _kg(0.046, 0.015, 1.606, 0.014)
        - 0.0048 * _kg(0.052, 0.016, 1.590, 0.013)
        + 0.0035 * _kg(0.029, 0.009, 1.600, 0.016)
        + 0.0025 * _kg(0.030, 0.010, 1.588, 0.012)
        + 0.0020 * _kg(0.044, 0.017, 1.624, 0.011)
        - 0.0030 * _kg(0.050, 0.017, 1.578, 0.011)
        - 0.0015 * _kcen(0.020, 1.572, 0.006))
    _nar3 = 0.055 * _mc * ss(0.038, 0.055, _ax) * (1.0 - ss(0.065, 0.082, _ax)) \
        * ss(1.578, 1.592, _pp[:, 1]) * (1.0 - ss(1.614, 1.630, _pp[:, 1])) \
        * ss(0.085, 0.110, _pp[:, 2])
    _pp[:, 0] *= (1.0 - _nar3)
    _ax = np.abs(_pp[:, 0])
    # underside curvo: frente do queixo desce (centro > lados) e
    # recua leve; camada underside (normal p/ baixo) desce em arco
    # com pico em z~78mm, sumindo no pescoco e na frente.
    _nn0 = np.asarray(new_nrm, dtype=np.float64)
    _chin_front = ss(0.092, 0.110, _pp[:, 2]) * np.clip((1.580 - _pp[:, 1]) / 0.016, 0.0, 1.0) \
        * np.clip((_pp[:, 1] - 1.552) / 0.010, 0.0, 1.0)
    _pp[:, 1] -= _mc * 0.0032 * _chin_front * (1.0 - 0.25 * ss(0.014, 0.038, _ax))
    _pp[:, 2] -= _mc * 0.0020 * _chin_front
    _arc = np.sin(np.pi * np.clip((_pp[:, 2] - 0.038) / 0.062, 0.0, 1.0))
    _under_w = _arc * ss(0.25, 0.55, -_nn0[:, 1]) \
        * np.clip((1.582 - _pp[:, 1]) / 0.018, 0.0, 1.0) \
        * np.clip((_pp[:, 1] - 1.540) / 0.012, 0.0, 1.0) \
        * (1.0 - 0.45 * ss(0.030, 0.055, _ax))
    _pp[:, 1] -= _mc * 0.0045 * _under_w
    pos_arr = _pp.astype(np.float32)
    # cor quente rica: comprime o estouro (>1) e poe sombra quente
    # onde a forma nova escava; luz contida na maca alta/queixo.
    _sh = (0.10 * _kg(0.046, 0.020, 1.604, 0.016)
           + 0.085 * _kg(0.050, 0.020, 1.582, 0.014)
           + 0.05 * _kg(0.040, 0.018, 1.568, 0.011)
           + 0.05 * _kcen(0.020, 1.572, 0.007)
           - 0.05 * _kg(0.044, 0.019, 1.624, 0.012)
           - 0.03 * _kg(0.029, 0.010, 1.600, 0.015))
    _sh = np.clip(_sh, -0.08, 0.24) * _mc
    _col_arr = np.asarray(new_col, dtype=np.float64)
    _tgt = np.clip(_col_arr * (1.0 - _sh[:, None] * np.array([0.80, 1.12, 1.20])[None, :]), 0.0, 1.05)
    _cap = np.minimum(_tgt, np.array([0.985, 0.955, 0.945])[None, :])
    _tgt = _tgt * 0.35 + _cap * 0.65
    _m = (_kfr * np.where(_col_arr.mean(axis=1) < 0.35, 0.0, 1.0))[:, None]
    _col2 = _col_arr * (1.0 - _m) + _tgt * _m
    # underside em sombra quente (a curva le pela sombra, nao linha)
    _uw = (_under_w * _mc)[:, None]
    _col2 = _col2 * (1.0 - 0.22 * _uw * np.array([0.75, 1.05, 1.12])[None, :])
    new_col = list(np.clip(_col2, 0.0, 1.05))
    # normal proxy: coluna diagonal (fora/baixo/frente) + underside
    _nn = _nn0.copy()
    _g = _kg(0.044, 0.024, 1.600, 0.026) * _kfr
    _dn = np.stack([np.sign(_pp[:, 0]) * 0.42, np.full(len(_pp), -0.38),
                    np.full(len(_pp), 0.82)], axis=1)
    _dn = _dn / np.maximum(np.linalg.norm(_dn, axis=1, keepdims=True), 1e-9)
    _nn = _nn * (1.0 - (0.38 * _mc * _g)[:, None]) + _dn * (0.38 * _mc * _g)[:, None]
    _un = np.stack([np.sign(_pp[:, 0]) * 0.22, np.full(len(_pp), -0.88),
                    np.full(len(_pp), 0.42)], axis=1)
    _un = _un / np.maximum(np.linalg.norm(_un, axis=1, keepdims=True), 1e-9)
    _nn = _nn * (1.0 - (0.45 * _under_w * _mc)[:, None]) + _un * (0.45 * _under_w * _mc)[:, None]
    _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
    new_nrm = list(_nn)
    print("MAT_COL", _mc, "under_max_mm", float((0.0045 * _under_w).max() * 1000))

# Silhueta redonda (2026-12-22, veredito Lucas: rosto esqueletico
# quadrado por fora). Contorno medido 64500ab (xmax z>40mm):
# 27mm y1,560 -> 86mm y1,590 (diagonal brusca da mandibula),
# parede vertical 86-89mm y1,590-1,625, testa 100mm = quadrado.
# Remap de largura por altura p/ curva anime macia: testa/olho
# estreitam leve, maca e o maximo redondo, taper continuo ate
# queixo pequeno; so laterais (|x|>20mm, z<115mm), centro da
# boca/nariz intactos. HF_SIL_ROUND=0 identico anterior.
_sil = E("SIL_ROUND", 1.2) # default silhueta-redonda; 0 = anterior
if _sil:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0])
    _ys = np.array([1.540, 1.555, 1.565, 1.575, 1.585, 1.595,
                    1.605, 1.615, 1.630, 1.645, 1.660, 1.675])
    _cur = np.array([0.023, 0.024, 0.040, 0.062, 0.079, 0.088,
                     0.087, 0.085, 0.092, 0.097, 0.100, 0.097])
    _tgt = np.array([0.020, 0.026, 0.040, 0.055, 0.068, 0.078,
                     0.084, 0.086, 0.088, 0.090, 0.092, 0.090])
    _sc_y = np.interp(_pp[:, 1], _ys, _tgt / _cur)
    _sc_y = 1.0 + (_sc_y - 1.0) * _sil
    _lat = ss(0.020, 0.045, _ax) * (1.0 - ss(0.085, 0.120, _pp[:, 2])) \
        * ss(1.535, 1.550, _pp[:, 1]) * (1.0 - ss(1.672, 1.690, _pp[:, 1]))
    _new_ax = _ax * (1.0 - _lat) + np.maximum(
        0.020 + (_ax - 0.020) * _sc_y, 0.0) * _lat
    _pp[:, 0] = np.sign(_pp[:, 0]) * _new_ax
    # massa macia lateral: bochecha/mandibula empurram p/ fora e
    # frente no meio da curva (sem angulo), queixo arredonda.
    _bulge = np.exp(-0.5 * ((_ax - 0.062) / 0.020) ** 2) \
        * np.exp(-0.5 * ((_pp[:, 1] - 1.592) / 0.020) ** 2) \
        * ss(0.030, 0.070, _pp[:, 2]) * (1.0 - ss(0.100, 0.130, _pp[:, 2]))
    _pp[:, 0] += np.sign(_pp[:, 0]) * _sil * 0.0035 * _bulge
    _pp[:, 2] += _sil * 0.0020 * _bulge
    pos_arr = _pp.astype(np.float32)
    print("SIL_ROUND", _sil, "scale_min", float(_sc_y.min()),
          "scale_max", float(_sc_y.max()))

# Topologia coluna/loops (2026-12-22 topologia-coluna): dose
# gaussiana saturou (bojo perfil, parede frontal, placa labio,
# fenda queixo). Sonda na fonte 64500ab: bochecha sem fileiras de
# loops (1833 verts espalhados, aresta med 3,8mm, aspecto med 2,3),
# coluna frontal sobe em diagonal (zmax x35-55: 102mm y1,585 ->
# 131mm y1,615) e largura abre brusca (xmax 62->86mm y1,575-1,590)
# = massa empilhada em diagonal, nao loops redistribuidos. Bloco:
# fluxo de curvatura de Taubin sobre o grafo real da malha
# (adjacencia dos triangulos), mascara coluna/bochecha/transicao
# mandibula/underside, nucleo da boca e nariz fora. Componente
# tangencial cheio (loops deslizam, arestas equalizam, massa
# redistribui ao longo da superficie); normal assimetrico: convexo
# (bojo) recua cheio, concavo (vale nasolabial) preenche so 35%
# (vale nao some). Normal geometrica recalculada mistura no proxy
# na mascara (parede de normal uniforme quebra). Boca/blush
# conformam depois via skin_z_at; centro da boca nao move (selo
# runtime segue o centro real). HF_TOPO_COL=0 identico anterior.
_topo = E("TOPO_COL", 1.0) # default topologia-coluna; 0 = anterior
if _topo:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0])
    _nn0 = np.asarray(new_nrm, dtype=np.float64)
    _mouth_d = (_pp[:, 0] / 0.038) ** 2 + ((_pp[:, 1] - 1.586) / 0.021) ** 2
    _w = ss(0.030, 0.075, _pp[:, 2]) \
        * ss(1.528, 1.552, _pp[:, 1]) * (1.0 - ss(1.610, 1.626, _pp[:, 1])) \
        * ss(0.010, 0.024, _ax) * (1.0 - ss(0.082, 0.098, _ax)) \
        * ss(0.85, 1.65, _mouth_d)
    # underside/queixo: mascara propria (fenda fina do queixo)
    _wu = ss(0.25, 0.55, -_nn0[:, 1]) \
        * np.clip((1.585 - _pp[:, 1]) / 0.018, 0.0, 1.0) \
        * np.clip((_pp[:, 1] - 1.528) / 0.012, 0.0, 1.0) \
        * ss(0.025, 0.060, _pp[:, 2]) * (1.0 - ss(0.055, 0.075, _ax))
    _w = np.maximum(_w, 0.85 * _wu)
    # olho fora: recuo da pele sob o socket abre fenda de profundidade
    # (lineart realtime desenha risco preto, sonda v1-v8).
    _eye_d = ((_ax - 0.043) / 0.034) ** 2 + ((_pp[:, 1] - 1.648) / 0.026) ** 2
    _w = _w * ss(0.9, 1.9, _eye_d)
    # solda duplicados de costura UV por posicao: sem soldar, o
    # fluxo rasga a costura (fendas pretas sob o olho, sonda v1-v5).
    _key = np.round(_pp * 20000.0).astype(np.int64)
    _uniq, _wid = np.unique(_key, axis=0, return_inverse=True)
    _wp = np.zeros((len(_uniq), 3))
    np.add.at(_wp, _wid, _pp)
    _wp /= np.maximum(np.bincount(_wid).astype(np.float64), 1.0)[:, None]
    _wn = np.zeros((len(_uniq), 3))
    np.add.at(_wn, _wid, _nn0)
    _wn /= np.maximum(np.linalg.norm(_wn, axis=1, keepdims=True), 1e-9)
    _ww = np.zeros(len(_uniq))
    np.maximum.at(_ww, _wid, _w)
    _w = _ww[_wid]
    _tri = tri_arr.astype(np.int64)
    _wtri = _wid[_tri]
    _ea = np.concatenate([_wtri[:, 0], _wtri[:, 1], _wtri[:, 2],
                          _wtri[:, 1], _wtri[:, 2], _wtri[:, 0]])
    _eb = np.concatenate([_wtri[:, 1], _wtri[:, 2], _wtri[:, 0],
                          _wtri[:, 0], _wtri[:, 1], _wtri[:, 2]])
    _keep_e = _ea != _eb
    _ea, _eb = _ea[_keep_e], _eb[_keep_e]
    _deg = np.maximum(np.bincount(_ea, minlength=len(_wp)).astype(np.float64), 1.0)
    # borda de buraco (olho/boca) nao desliza: aresta usada 1x marca
    # fronteira, dilata 2 aneis e zera a mascara (sonda v1: deslize
    # tangencial abria fendas pretas sob o olho).
    _ekey = np.minimum(_ea, _eb).astype(np.int64) * len(_wp) + np.maximum(_ea, _eb)
    _uk, _uc = np.unique(_ekey, return_counts=True)
    _bnd = np.zeros(len(_wp), dtype=bool)
    _bad = _uk[_uc == 1]
    _bnd[_bad // len(_wp)] = True
    _bnd[_bad % len(_wp)] = True
    for _ in range(2):
        _nb2 = np.zeros(len(_wp), dtype=bool)
        np.logical_or.at(_nb2, _ea, _bnd[_eb])
        _bnd = _bnd | _nb2
    _ww = _ww * np.where(_bnd, 0.0, 1.0)
    _w = _ww[_wid]
    _iters = int(round(E("TOPO_ITERS", 40) * min(_topo, 2.0)))
    _conc = E("TOPO_CONCAVE", 0.35)
    _p0 = _pp.copy()
    _wp0 = _wp.copy()
    for _it in range(_iters):
        _lam = 0.50 if _it % 2 == 0 else -0.53
        _acc = np.zeros_like(_wp)
        for _k in range(3):
            np.add.at(_acc[:, _k], _ea, _wp[_eb, _k])
        _lap = _acc / _deg[:, None] - _wp
        _ln = np.sum(_lap * _wn, axis=1)
        _tang = _lap - _ln[:, None] * _wn
        _nscale = np.where(_ln < 0.0, 1.0, _conc)
        _step = (E("TOPO_TANG", 0.35) * _tang + (_ln * _nscale)[:, None] * _wn) * (_lam * _ww)[:, None]
        _wp = _wp + _step
    _pp = _pp + (_wp - _wp0)[_wid]
    _cap = E("TOPO_CAP_MM", 2.6) / 1000.0
    _dv = _pp - _p0
    _dl = np.linalg.norm(_dv, axis=1, keepdims=True)
    _pp = _p0 + _dv * np.minimum(1.0, _cap / np.maximum(_dl, 1e-12))
    _disp = np.linalg.norm(_pp - _p0, axis=1)
    pos_arr = _pp.astype(np.float32)
    # normal geometrica da malha nova mistura no proxy (mascara)
    _gn = np.zeros_like(_pp)
    _fn = np.cross(_pp[_tri[:, 1]] - _pp[_tri[:, 0]],
                   _pp[_tri[:, 2]] - _pp[_tri[:, 0]])
    for _k in range(3):
        np.add.at(_gn, _tri[:, _k], _fn)
    _gl = np.linalg.norm(_gn, axis=1, keepdims=True)
    _gn = np.where(_gl > 1e-12, _gn / np.maximum(_gl, 1e-12), _nn0)
    _flip = np.sum(_gn * _nn0, axis=1) < 0.0
    _gn[_flip] *= -1.0
    _nb = E("TOPO_NBLEND", 0.4) * np.clip(_topo, 0.0, 1.0)
    _nn = _nn0 * (1.0 - (_nb * _w)[:, None]) + _gn * (_nb * _w)[:, None]
    _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
    new_nrm = list(_nn)
    print("TOPO_COL", _topo, "iters", _iters, "mask_max", float(_w.max()),
          "disp_med_mm", float(np.median(_disp[_w > 0.5]) * 1000) if (_w > 0.5).any() else 0.0,
          "disp_max_mm", float(_disp.max() * 1000))

# Rosto redondo 2 (2026-12-22, veredito Lucas pos-92d5812: ainda
# esqueletico/quadrado). Sonda gate e624f949: testa xmax94 >= maca
# 93 (retangulo), parede lateral oca y1,575-1,615, queixo fundo
# largo e plano, terco inferior longo. Bloco pos-TOPO_COL: massa
# lateral macia (fora+frente), queixo sobe em arco (cantos mais
# que centro, fundo estreita), testa estreita leve, bojo da maca
# alta recua. Centro da boca/nariz intactos; boca/blush conformam
# depois via skin_z_at. HF_ROUND2=0 identico anterior.
_r2 = E("ROUND2", 1.6) # default rosto-redondo; 0 = anterior
if _r2:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0])
    _sg = np.sign(_pp[:, 0])
    # massa lateral: preenche o oco bochecha/mandibula
    _fill = np.exp(-0.5 * ((_ax - 0.058) / 0.022) ** 2) \
        * np.exp(-0.5 * ((_pp[:, 1] - 1.595) / 0.024) ** 2) \
        * ss(0.035, 0.075, _pp[:, 2]) * (1.0 - ss(0.115, 0.140, _pp[:, 2]))
    _pp[:, 0] += _sg * _r2 * 0.0050 * _fill
    _pp[:, 2] += _r2 * 0.0030 * _fill
    # bojo maca alta recua (some o angulo esqueletico sob o olho)
    _bojo = np.exp(-0.5 * ((_ax - 0.055) / 0.018) ** 2) \
        * np.exp(-0.5 * ((_pp[:, 1] - 1.628) / 0.014) ** 2) \
        * ss(0.085, 0.115, _pp[:, 2])
    _pp[:, 2] -= _r2 * 0.0025 * _bojo
    _pp[:, 0] -= _sg * _r2 * 0.0020 * _bojo
    # testa estreita: retangulo vira curva (maca = maximo)
    _testa = ss(1.655, 1.685, _pp[:, 1]) * ss(0.045, 0.075, _ax) \
        * ss(0.020, 0.060, _pp[:, 2])
    _pp[:, 0] -= _sg * _r2 * 0.0040 * _testa
    # queixo: sobe em arco, fundo estreita e arredonda
    _qw = (1.0 - ss(1.562, 1.580, _pp[:, 1])) * ss(0.045, 0.085, _pp[:, 2]) \
        * (1.0 - ss(0.055, 0.080, _ax))
    _arc = np.clip(_ax / 0.042, 0.0, 1.0) ** 2
    _pp[:, 1] += _r2 * _qw * (0.0028 + 0.0052 * _arc)
    _pp[:, 0] -= _sg * _r2 * _qw * ss(0.018, 0.045, _ax) * 0.0040
    _pp[:, 2] += _r2 * _qw * (1.0 - _arc) * 0.0020
    pos_arr = _pp.astype(np.float32)
    print("ROUND2", _r2, "fill_max_mm", float((0.0050 * _fill).max() * 1000))


# Rosto arco/massa (2026-12-22 noite, veredito Lucas pos-8b8ed8c:
# parede frontal larga/vazia olho->boca, focinho perfil, nariz
# fraco, terco inferior longo/quadrado). Bloco pos-ROUND2 na fonte:
# maca avanca (massa vertical olho-boca, blush conforma depois),
# focinho lateral recua, coluna central nariz->boca avanca, ponte
# do nariz em relevo na pele, queixo comprime p/ cima (arco curto),
# canto da mandibula arredonda p/ dentro. Default rosto-arco;
# HF_FACE3=0 + envs antigos reproduz 6c16421f. Contato intacto.
_f3 = E("FACE3", 1.0) # default rosto-arco; 0 = anterior
if _f3:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0]); _sg = np.sign(_pp[:, 0])
    _fr = ss(0.070, 0.110, _pp[:, 2])
    def _g(c, w, v):
        return np.exp(-0.5 * ((v - c) / w) ** 2)
    _apple = _g(0.040, 0.019, _ax) * _g(1.620, 0.017, _pp[:, 1]) * _fr
    _pp[:, 2] += _f3 * E("FACE3_APPLE_Z", 0.005) * _apple
    _muz = _g(0.048, 0.016, _ax) * _g(1.598, 0.014, _pp[:, 1]) * _fr
    _pp[:, 2] -= _f3 * E("FACE3_MUZZLE_Z", 0.0035) * _muz
    _col = _g(0.0, 0.011, _pp[:, 0]) * _g(1.602, 0.012, _pp[:, 1]) * _fr
    _pp[:, 2] += _f3 * E("FACE3_COL_Z", 0.0020) * _col
    _bridge = _g(0.0, 0.0055, _pp[:, 0]) * _g(1.650, 0.016, _pp[:, 1]) * _fr
    _tip = _g(0.0, 0.008, _pp[:, 0]) * _g(1.632, 0.007, _pp[:, 1]) * _fr
    _pp[:, 2] += _f3 * (E("FACE3_BRIDGE_Z", 0.0012) * _bridge
                        + E("FACE3_TIP_Z", 0.0008) * _tip)
    _chin_m = ss(0.0, 0.050, _pp[:, 2]) * (1.0 - ss(0.070, 0.090, _ax)) \
        * ss(1.500, 1.530, _pp[:, 1]) * (1.0 - ss(1.578, 1.590, _pp[:, 1]))
    _pp[:, 1] += _f3 * E("FACE3_CHIN_K", 0.20) \
        * np.clip(1.586 - _pp[:, 1], 0.0, None) * _chin_m
    _jaw = _g(0.062, 0.014, _ax) * _g(1.578, 0.016, _pp[:, 1]) \
        * ss(0.020, 0.060, _pp[:, 2])
    _pp[:, 0] -= _sg * _f3 * E("FACE3_JAW_X", 0.0030) * _jaw
    _pp[:, 2] += _f3 * E("FACE3_JAW_Z", 0.0015) * _jaw
    pos_arr = _pp.astype(np.float32)
    # normais geometricas misturadas p/ relevo ler na luz
    if "_tri" in globals():
        _gn = np.zeros_like(_pp)
        _fn = np.cross(_pp[_tri[:, 1]] - _pp[_tri[:, 0]],
                       _pp[_tri[:, 2]] - _pp[_tri[:, 0]])
        for _k in range(3):
            np.add.at(_gn, _tri[:, _k], _fn)
        _gl = np.linalg.norm(_gn, axis=1, keepdims=True)
        _nn0 = np.asarray(new_nrm, dtype=np.float64)
        _gn = np.where(_gl > 1e-12, _gn / np.maximum(_gl, 1e-12), _nn0)
        _flip = np.sum(_gn * _nn0, axis=1) < 0.0
        _gn[_flip] *= -1.0
        _nb = E("FACE3_NBLEND", 0.55) * min(_f3, 1.0)
        _mask = np.clip(_apple + _muz + _col + _bridge + _tip + _jaw, 0.0, 1.0)
        _nn = _nn0 * (1.0 - (_nb * _mask)[:, None]) + _gn * (_nb * _mask)[:, None]
        _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
        new_nrm = list(_nn)
    print("FACE3", _f3, "apple_max_mm", float(_apple.max() * 1000) / 1000)

# Parede olho-boca forma/cor (2026-12-23 boca-fonte-local3, ordem
# Grok): sonda na fonte d9eef1b -- plato z131-138mm x30-60mm
# y1,615-1,645 com COLOR_0 chapado 0,93-0,99 e banda lateral dura
# 0,80 em x60-75 = parede longa/plana; blush alpha max 0,154
# invisivel; nariz prim 5mm escura opaca sobre pele sem ponte.
# Bloco pos-FACE3 SEM compressao vertical/dose de silhueta/afunilar
# (destruiu 22/12): maca alta macia avanca, vale nasolabial (curva
# asa->canto da boca) e oco sob a maca recuam (volume conservado),
# ponte do nariz em relevo na pele com vales laterais, cor
# gradiente quente (sombra no vale/oco, teto <1 no plato, banda
# lateral suavizada), normal geometrica misturada na mascara p/ a
# luz ler a forma. Boca/olho/queixo intactos (mascaras longe do
# centro da boca e da orbita); blush/nariz/franja abaixo gateados
# pelo mesmo env. HF_WALL3=0 = anterior byte-identico.
# Beleza parede/olho/nariz/blush/franja (2026-12-23 massa34):
# parede longa ainda placa, olho fenda na funda, nariz traco,
# blush disco fraco, franja placa. Sem compressao/maca/dose de
# silhueta/afunilar (destruiu 22/12): so relevo+cor na parede
# (maca/vale/oco/ponte mais legiveis), olho maior (semicerrado
# segue morph de contato), nariz mais macio/estreito, blush
# difuso largo, franja mechas mais separadas. HF_BEAUTY5=0
# reproduz o anterior byte-identico (delta zero em cada dose).
_b5 = E("BEAUTY5", 1.0)
# Selo sobre o toco + beleza6 (2026-12-23 selo-toco): secao funda
# ja centrada no labio (faixa side -16/+35 mm, centro ~lip_c);
# buraco/lingua frontal = crescente entre anel atras e a face do
# toco recolhido projetada, massa 3/4 cobre o anel. Anel/boca
# emergem p/ frente e fecham leve sobre a haste no morph de
# contato; lingua centra/recua so no morph (fala intacta);
# parede/olho/franja/blush/nariz ganham relevo sem compressao/
# maca/dose de silhueta/afunilar. HF_BEAUTY6=0 = anterior.
_b6 = E("BEAUTY6", 1.0)
# Blush largo da referencia (2026-12-23 cadeia7): disco sobe p/
# maca alta, estreita leve, alpha 0,26->0,34 e tom mais rosa;
# neutra/retirada leem blush sem mascara na funda (alpha 0,45/
# rx 50 mm rejeitado: mascara rosa sobre olho/boca). Parede/
# franja por dose na mesma rodada: diff sem ganho legivel, fora.
# HF_BEAUTY7=0 = anterior byte-identico.
_b7 = E("BEAUTY7", 1.0)
_w3 = E("WALL3", 1.0) # default boca-fonte-local3; 0 = anterior
if _w3:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0])
    _fr = ss(0.070, 0.110, _pp[:, 2])
    def _wg(cx, sx, cy, sy):
        return np.exp(-0.5 * ((_ax - cx) / sx) ** 2) \
            * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2) * _fr
    _apple3 = _wg(0.042, 0.020, 1.628, 0.016)
    _hollow3 = _wg(0.050, 0.022, 1.596, 0.013)
    # vale nasolabial: distancia ao segmento asa(20mm,1,622)-canto(31mm,1,592)
    _va = np.array([0.020, 1.622]); _vb = np.array([0.031, 1.592])
    _vp2 = np.column_stack([_ax, _pp[:, 1]])
    _vt = np.clip(((_vp2 - _va) @ (_vb - _va)) / float((_vb - _va) @ (_vb - _va)), 0.0, 1.0)
    _vd = np.linalg.norm(_vp2 - (_va + _vt[:, None] * (_vb - _va)), axis=1)
    _valley3 = np.exp(-0.5 * (_vd / 0.006) ** 2) * _fr \
        * ss(0.0, 0.25, _vt) * (1.0 - ss(0.80, 1.0, _vt) * 0.55)
    _bridge3 = np.exp(-0.5 * (_pp[:, 0] / 0.007) ** 2) \
        * np.exp(-0.5 * ((_pp[:, 1] - 1.648) / 0.018) ** 2) * _fr
    _bside3 = _wg(0.012, 0.005, 1.640, 0.016)
    _dz3 = (E("WALL3_APPLE_Z", 0.0032 + 0.0013 * _b5 + 0.0008 * _b6) * _apple3
            - E("WALL3_HOLLOW_Z", 0.0012 + 0.0006 * _b5 + 0.0004 * _b6) * _hollow3
            - E("WALL3_VALLEY_Z", 0.0014 + 0.0006 * _b5 + 0.0004 * _b6) * _valley3
            + E("WALL3_BRIDGE_Z", 0.0016 + 0.0008 * _b5 + 0.0005 * _b6) * _bridge3
            - E("WALL3_BSIDE_Z", 0.0012) * _bside3)
    _pp[:, 2] += _w3 * _dz3
    pos_arr = _pp.astype(np.float32)
    # cor: sombra quente no vale/oco/lado da ponte, teto no plato,
    # banda lateral dura suavizada (so levanta onde esta escura)
    _ca = np.asarray(new_col, dtype=np.float64)
    # varA shade 1,0 sujava cinza; B 0,5 limpa
    _sh3 = E("WALL3_SHADE", 0.5 + 0.15 * _b5 + 0.05 * _b6) * np.clip(
        0.10 * _valley3 + 0.09 * _hollow3 + 0.07 * _bside3
        + 0.05 * _wg(0.045, 0.026, 1.652, 0.008), 0.0, 0.20)
    _ca = _ca * (1.0 - (_w3 * _sh3)[:, None]
                 * np.array([1.0, 0.92, 0.88])[None, :])
    _plat = _wg(0.035, 0.035, 1.630, 0.030)
    _ca = _ca * (1.0 - (_w3 * 0.35 * _plat)[:, None]) \
        + np.minimum(_ca, 0.99) * (_w3 * 0.35 * _plat)[:, None]
    _band = ss(0.052, 0.068, _ax) * (1.0 - ss(0.082, 0.095, _ax)) \
        * ss(1.585, 1.610, _pp[:, 1]) * (1.0 - ss(1.690, 1.715, _pp[:, 1])) * _fr
    _lift = np.clip(0.92 - _ca[:, 0], 0.0, None)
    _ca[:, 0] += _w3 * 0.55 * _band * _lift
    _ca[:, 1] += _w3 * 0.50 * _band * np.clip(0.88 - _ca[:, 1], 0.0, None)
    _ca[:, 2] += _w3 * 0.50 * _band * np.clip(0.86 - _ca[:, 2], 0.0, None)
    new_col = list(_ca)
    # normais geometricas na mascara: luz le maca/vale/ponte
    _gn = np.zeros_like(_pp)
    _fn = np.cross(_pp[tri_arr[:, 1]] - _pp[tri_arr[:, 0]],
                   _pp[tri_arr[:, 2]] - _pp[tri_arr[:, 0]])
    for _k in range(3):
        np.add.at(_gn, tri_arr[:, _k], _fn)
    _gl = np.linalg.norm(_gn, axis=1, keepdims=True)
    _nn0 = np.asarray(new_nrm, dtype=np.float64)
    _gn = np.where(_gl > 1e-12, _gn / np.maximum(_gl, 1e-12), _nn0)
    _flip = np.sum(_gn * _nn0, axis=1) < 0.0
    _gn[_flip] *= -1.0
    _mask3 = np.clip(_apple3 + _hollow3 + _valley3 + _bridge3 + _bside3, 0.0, 1.0)
    _nb3 = E("WALL3_NBLEND", 0.5) * min(_w3, 1.0)
    _nn = _nn0 * (1.0 - (_nb3 * _mask3)[:, None]) + _gn * (_nb3 * _mask3)[:, None]
    _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
    new_nrm = list(_nn)
    print("WALL3", _w3, "dz_mm", float(_dz3.min() * 1000), float(_dz3.max() * 1000),
          "shade_max", float(_sh3.max()), "band_verts", int((_band > 0.5).sum()))

# Coluna central nariz-boca (2026-12-23 boca-fonte-local4): folha
# 4723aa4 -- coluna lisa longa entre o gancho do nariz e a boca,
# sem filtro; boca le placa rosa solta no fim da parede. Relevo
# na pele: duas cristas do filtro, sulco central sombreado,
# sombra sob a ponta do nariz e no arco de cupido. Sem mexer
# proporcao/posicao de olho, nariz, boca ou queixo.
# HF_WALL4=0 = anterior byte-identico.
_w4 = E("WALL4", 1.0) # default local4
if _w4:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0])
    _fr = ss(0.080, 0.120, _pp[:, 2])
    def _wg4(cx, sx, cy, sy):
        return np.exp(-0.5 * ((_ax - cx) / sx) ** 2) \
            * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2) * _fr
    _ridge4 = _wg4(0.0065, 0.0032, 1.607, 0.010)
    _groove4 = np.exp(-0.5 * (_pp[:, 0] / 0.0035) ** 2) \
        * np.exp(-0.5 * ((_pp[:, 1] - 1.607) / 0.011) ** 2) * _fr
    _under4 = np.exp(-0.5 * (_pp[:, 0] / 0.011) ** 2) \
        * np.exp(-0.5 * ((_pp[:, 1] - 1.621) / 0.0045) ** 2) * _fr
    _cupid4 = np.exp(-0.5 * (_pp[:, 0] / 0.009) ** 2) \
        * np.exp(-0.5 * ((_pp[:, 1] - 1.598) / 0.0035) ** 2) * _fr
    _dz4 = (E("WALL4_RIDGE_Z", 0.0011) * _ridge4
            - E("WALL4_GROOVE_Z", 0.0007) * _groove4
            - E("WALL4_UNDER_Z", 0.0009) * _under4)
    # local4 sonda: dz na pele perto da boca muda o contato
    # (mouth_phys 0,896->0,870, haste afina) -- filtro entra
    # por cor/normal, posicao intocada (ZSCALE=0).
    _pp[:, 2] += _w4 * E("WALL4_ZSCALE", 0.0) * _dz4
    pos_arr = _pp.astype(np.float32)
    _ca = np.asarray(new_col, dtype=np.float64)
    _sh4 = np.clip(0.055 * _groove4 + 0.075 * _under4
                   + 0.045 * _cupid4, 0.0, 0.12)
    _ca = _ca * (1.0 - (_w4 * _sh4)[:, None]
                 * np.array([1.0, 0.92, 0.88])[None, :])
    new_col = list(_ca)
    _ppn = _pp.copy()
    _ppn[:, 2] += _w4 * _dz4 # normal da forma, mesmo sem dz
    _gn = np.zeros_like(_pp)
    _fn = np.cross(_ppn[tri_arr[:, 1]] - _ppn[tri_arr[:, 0]],
                   _ppn[tri_arr[:, 2]] - _ppn[tri_arr[:, 0]])
    for _k in range(3):
        np.add.at(_gn, tri_arr[:, _k], _fn)
    _gl = np.linalg.norm(_gn, axis=1, keepdims=True)
    _nn0 = np.asarray(new_nrm, dtype=np.float64)
    _gn = np.where(_gl > 1e-12, _gn / np.maximum(_gl, 1e-12), _nn0)
    _flip = np.sum(_gn * _nn0, axis=1) < 0.0
    _gn[_flip] *= -1.0
    _mask4 = np.clip(_ridge4 + _groove4 + _under4, 0.0, 1.0)
    _nb4 = 0.5 * min(_w4, 1.0)
    _nn = _nn0 * (1.0 - (_nb4 * _mask4)[:, None]) + _gn * (_nb4 * _mask4)[:, None]
    _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
    new_nrm = list(_nn)
    print("WALL4", _w4, "dz_mm", float(_dz4.min() * 1000),
          float(_dz4.max() * 1000), "shade_max", float(_sh4.max()))

# Parede inferior cinza (2026-12-24 rodada86): sonda na fonte
# e6446ca0 -- faixa y1,57-1,60 |x|<50mm tem COLOR_0 medio
# 0,83/0,78/0,77 (min 0,64) e normal proxy ny=-0,43: a luz
# sombreia a faixa como mancha cinza larga ao redor da boca na
# neutra/retirada e a parede olho-boca le longa/plana. Cor quente
# levantada + normal menos pra baixo so na faixa (posicao, boca,
# olho e queixo intactos; sem compressao/maca/afunilar).
# HF_WALL5=0 = anterior byte-identico.
_w5 = E("WALL5", 1.0) # default rodada86
if _w5:
    _pp = pos_arr.astype(np.float64)
    _m5 = (ss(1.545, 1.575, _pp[:, 1]) * (1.0 - ss(1.615, 1.640, _pp[:, 1]))
           * (1.0 - ss(0.045, 0.065, np.abs(_pp[:, 0])))
           * ss(0.060, 0.100, _pp[:, 2]))
    _ca = np.asarray(new_col, dtype=np.float64)
    _warm = np.array([1.0, 0.94, 0.91])[None, :]
    _k5 = (_w5 * E("WALL5_LIFT", 0.55) * _m5)[:, None]
    _ca = _ca * (1.0 - _k5) + np.maximum(_ca, _warm) * _k5
    new_col = list(_ca)
    _nn = np.asarray(new_nrm, dtype=np.float64)
    _nn[:, 1] += _w5 * E("WALL5_NY", 0.28) * _m5 * np.clip(-_nn[:, 1], 0.0, 1.0)
    _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
    new_nrm = list(_nn)
    print("WALL5", _w5, "mask_max", float(_m5.max()),
          "verts", int((_m5 > 0.5).sum()))

# WALL8 (2026-12-24 geometria fonte): elimina a prateleira convexa saliente
# (y 1,620..1,630, maxStep 12,7 -> 7,8 mm, -38,6%) que fazia a parede olho-boca
# ler longa/plana em perfil. Move vertices para rampa monotonica (-Z max 14,9 mm)
# + relaxacao Laplaciana dentro da faixa (flips=0, inv=0). Olho, nariz, boca e
# queixo estritamente travados em 0,00 mm; sem avanco +Z, sem compressao total,
# sem maca hamster. HF_WALL8=0 reproduz 70b1bf6 (60cc8bfe) byte-identico.
_w8 = E("WALL8", 1.0)
if _w8:
    _p0_8 = pos_arr.astype(np.float64)
    _p8 = _p0_8.copy()
    _eye8 = (_p0_8[:, 1] >= 1.633) & (_p0_8[:, 1] <= 1.664) & (np.abs(_p0_8[:, 0]) >= 0.012) & (np.abs(_p0_8[:, 0]) <= 0.068) & (_p0_8[:, 2] > 0.12)
    _nose8 = (_p0_8[:, 1] >= 1.626) & (_p0_8[:, 1] <= 1.652) & (np.abs(_p0_8[:, 0]) <= 0.008) & (_p0_8[:, 2] > 0.145)
    _mouth8 = (_p0_8[:, 1] >= 1.574) & (_p0_8[:, 1] <= 1.596) & (np.abs(_p0_8[:, 0]) <= 0.026) & (_p0_8[:, 2] > 0.08)
    _chin8 = (_p0_8[:, 1] <= 1.574) & (_p0_8[:, 2] > 0.07)
    _lock8 = _eye8 | _nose8 | _mouth8 | _chin8
    _wy8 = ss(1.596, 1.614, _p8[:, 1]) * (1.0 - ss(1.627, 1.633, _p8[:, 1]))
    _wx8 = ss(0.008, 0.016, np.abs(_p8[:, 0])) * (1.0 - ss(0.055, 0.072, np.abs(_p8[:, 0])))
    _wz8 = ss(0.095, 0.118, _p8[:, 2])
    _m8 = _wy8 * _wx8 * _wz8
    _m8[_lock8] = 0.0
    _zr8 = (0.119 + (_p8[:, 1] - 1.596) / (1.633 - 1.596) * (0.138 - 0.119)
            - 0.008 * np.clip((np.abs(_p8[:, 0]) - 0.015) / 0.035, 0.0, 1.0))
    _ex8 = np.maximum(0.0, _p8[:, 2] - _zr8)
    _drop8 = _w8 * (E("WALL8_DROP_MM", 24.0) / 1000.0)
    _p8[:, 2] -= np.minimum(_ex8, _drop8) * _m8
    # Relax Laplaciano (12 it) dobrava a borda da mascara: rachadura fina
    # nas duas bochechas na folha (neutra/funda/retirada). Default 0 mantem
    # a rampa sem rachadura (verificado 2026-12-24, folha base x relax0).
    _rit8 = int(E("WALL8_RELAX_IT", 0))
    if _rit8 > 0:
        _adj8 = [set() for _ in range(len(_p8))]
        for _a8, _b8, _c8 in tri_arr:
            _adj8[int(_a8)].update((int(_b8), int(_c8)))
            _adj8[int(_b8)].update((int(_a8), int(_c8)))
            _adj8[int(_c8)].update((int(_a8), int(_b8)))
        _adj8 = [np.array(sorted(_s8), dtype=np.int32) for _s8 in _adj8]
        _act8 = np.where((_m8 > 0.05) & ~_lock8)[0]
        for _ in range(_rit8):
            _np8 = _p8.copy()
            for _vi8 in _act8:
                _nb8 = _adj8[_vi8]
                if len(_nb8):
                    _avg8 = _p8[_nb8].mean(axis=0)
                    _wr8 = 0.45 * _m8[_vi8]
                    _np8[_vi8, 2] = min(_p8[_vi8, 2] * (1.0 - _wr8) + _avg8[2] * _wr8, _p0_8[_vi8, 2])
                    _np8[_vi8, 1] = _p8[_vi8, 1] * (1.0 - 0.25 * _wr8) + _avg8[1] * (0.25 * _wr8)
            _p8 = _np8
    _p8[:, 2] = np.minimum(_p8[:, 2], _p0_8[:, 2])
    _p8[_lock8] = _p0_8[_lock8]
    pos_arr = _p8.astype(np.float32)
    _fn8 = np.cross(_p8[tri_arr[:, 1]] - _p8[tri_arr[:, 0]],
                    _p8[tri_arr[:, 2]] - _p8[tri_arr[:, 0]])
    _nn8 = np.zeros_like(_p8)
    for _k8 in range(3):
        np.add.at(_nn8, tri_arr[:, _k8], _fn8)
    _nn8 /= np.maximum(np.linalg.norm(_nn8, axis=1, keepdims=True), 1e-9)
    _nb8f = (E("WALL8_NBLEND", 0.80) * _m8)[:, None]
    _nout8 = np.asarray(new_nrm, dtype=np.float64) * (1.0 - _nb8f) + _nn8 * _nb8f
    _nout8 /= np.maximum(np.linalg.norm(_nout8, axis=1, keepdims=True), 1e-9)
    new_nrm = list(_nout8)
    print("WALL8", _w8, "max_rec_mm", round(float((_p0_8[:, 2] - _p8[:, 2]).max() * 1000.0), 2),
          "verts", int((_m8 > 0.25).sum()), "relax_it", _rit8)

assert len(pos_arr) < 65535, len(pos_arr)
p0["attributes"]["POSITION"] = add_acc(pos_arr, "VEC3", 5126)
p0["attributes"]["NORMAL"] = add_acc(np.asarray(new_nrm, dtype=np.float32), "VEC3", 5126)
p0["attributes"]["TEXCOORD_0"] = add_acc(np.asarray(new_uv0, dtype=np.float32), "VEC2", 5126)
p0["attributes"]["TEXCOORD_1"] = add_acc(np.asarray(new_uv1, dtype=np.float32), "VEC2", 5126)
p0["attributes"]["JOINTS_0"] = add_acc(np.asarray(new_jnt, dtype=np.uint16), "VEC4", 5123)
p0["attributes"]["WEIGHTS_0"] = add_acc(np.asarray(new_wgt, dtype=np.float32), "VEC4", 5126)
p0["attributes"]["COLOR_0"] = add_acc(np.asarray(new_col, dtype=np.float32), "VEC3", 5126)
p0["indices"] = add_acc(tri_arr.astype(np.uint16).ravel(), "SCALAR", 5123)
print(f"skin.face.003 closed_loops={closed_loops} verts {len(pos)}->{len(pos_arr)} tris {len(tri)}->{len(tri_arr)}")

HEAD_JOINT = 7

# ---------------------------------------------------------------------------
# 2. Fast surface heightfield z(x, y) on the newly closed skin.face.003.
# ---------------------------------------------------------------------------
front_pts = pos_arr[(pos_arr[:, 2] > 0.115) & (pos_arr[:, 1] > 1.54) & (pos_arr[:, 1] < 1.73)].astype(np.float64)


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
EYE_X = E("EYE_X", 0.0410)
EYE_Y = E("EYE_Y", 1.645)
EYE_SX = E("EYE_SX", 1.26)
EYE_SY = E("EYE_SY", 0.72 + 0.08 * _b5 + 0.04 * _b6)
BROW_DY = E("BROW_DY", 0.023)
BROW_SY = E("BROW_SY", 0.26)
BROW_SX = E("BROW_SX", 0.86)


def eye_cols(p_raw):
    side = np.sign(p_raw[:, 0])
    s = side * p_raw[:, 0] - 0.029
    t = p_raw[:, 1] + 0.012
    u = np.clip(s / 0.015, -1.0, 1.0)
    up = 0.024 * 0.62 * np.power(np.maximum(1.0 - u * u, 0.0), 0.55) * (1.0 + 0.12 * u) + 0.0012 * u
    band = 1.0 - ss(0.0012, 0.0068, up - t)
    sclera = np.array([E("SCLERA_R", 0.96), E("SCLERA_G", 0.80), E("SCLERA_B", 0.78)])
    c = np.tile(sclera, (len(p_raw), 1))
    c = c * (1.0 - 0.34 * band[:, None]) + np.array([0.78, 0.58, 0.56]) * 0.34 * band[:, None]
    t0 = E("IRIS_T0", 0.0018)
    rx = E("IRIS_RX", 0.0112)
    ry = E("IRIS_RY", 0.0108 + 0.0012 * _b5 + 0.0006 * _b6)
    dd = np.column_stack([s / rx, (t - t0) / ry])
    r = np.linalg.norm(dd, axis=1)
    v = np.clip((t - (t0 - ry)) / (2.0 * ry), 0.0, 1.0)
    ic = np.array([0.62, 0.36, 0.20]) * (1.0 - ss(0.15, 0.88, v)[:, None]) + np.array([0.20, 0.10, 0.06]) * ss(0.15, 0.88, v)[:, None]
    limbal = ss(0.78, 0.96, r)
    ic = ic * (1.0 - limbal[:, None]) + np.array([0.10, 0.05, 0.03]) * limbal[:, None]
    iris_a = 1.0 - ss(0.92, 1.06, r)
    c = c * (1.0 - iris_a[:, None]) + ic * iris_a[:, None]
    pup_a = 1.0 - ss(0.82, 1.08, np.linalg.norm(dd / np.array([0.40, 0.48]), axis=1))
    c = c * (1.0 - pup_a[:, None]) + np.array([0.04, 0.02, 0.02]) * pup_a[:, None]
    h1_a = 1.0 - ss(0.75, 1.15, np.linalg.norm(np.column_stack([s + 0.30 * 0.0095, t - (t0 + 0.40 * 0.0105)]), axis=1) / (0.25 * 0.0095))
    h2_a = 1.0 - ss(0.75, 1.15, np.linalg.norm(np.column_stack([s - 0.32 * 0.0095, t - (t0 - 0.42 * 0.0105)]), axis=1) / (0.12 * 0.0095))
    c = c * (1.0 - h1_a[:, None]) + np.array([1.0, 1.0, 1.0]) * h1_a[:, None]
    c = c * (1.0 - h2_a[:, None]) + np.array([0.98, 0.94, 0.92]) * h2_a[:, None]
    top_sh = 1.0 - ss(0.0005 - E("LID_COVER", 0.018), 0.0044 - E("LID_COVER", 0.018), up - t)
    c *= (1.0 - E("LID_SHADE", 0.80) * top_sh[:, None])
    return np.column_stack([np.clip(c, 0.0, 1.0), np.ones(len(p_raw))])


def socket_cols(p_raw, sc):
    depth = sc[:, 1] if sc.shape[1] > 1 else np.zeros(len(p_raw))
    c = np.tile(np.array([0.90, 0.68, 0.62]), (len(p_raw), 1))
    return np.column_stack([c * (1.0 - 0.22 * depth[:, None]), np.ones(len(p_raw))])


def make_prim(verts, idx, mat, colors=None, flat_normal=True, jnt_arr=None, wgt_arr=None):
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
    _j = np.asarray(jnt_arr, dtype="u2") if jnt_arr is not None else np.tile([HEAD_JOINT, 0, 0, 0], (len(verts), 1)).astype("u2")
    _w = np.asarray(wgt_arr, dtype="f4") if wgt_arr is not None else np.tile([1.0, 0.0, 0.0, 0.0], (len(verts), 1)).astype("f4")
    attrs = dict(
        POSITION=add_acc(verts, "VEC3", 5126),
        NORMAL=add_acc(nrms.astype("f4"), "VEC3", 5126),
        JOINTS_0=add_acc(_j, "VEC4", 5123),
        WEIGHTS_0=add_acc(_w, "VEC4", 5126),
    )
    if colors is not None:
        attrs["COLOR_0"] = add_acc(np.asarray(colors, dtype="f4"), "VEC4", 5126)
    return dict(attributes=attrs, indices=add_acc(idx, "SCALAR", 5125), material=mat)

# Conform layer offsets directly above the closed skin.face.003 surface.
for nm, z_off, mat_rgb in [
    ("socket", 0.0022, [0.90, 0.70, 0.64, 1.0]),
    ("eye",    0.0038, [1.0, 1.0, 1.0, 1.0]),
    ("lash",   0.0056, [0.12, 0.07, 0.08, 1.0]),
    ("brow",   0.0062, [1.0, 1.0, 1.0, 1.0]),
]:
    pr = ed[nm + "_pos"].astype(np.float64).copy()
    pi_idx = ed[nm + "_idx"]
    sd = np.sign(pr[:, 0])
    sx_m = EYE_SX * (0.98 if nm == "socket" else (0.98 if nm == "lash" else 1.0))
    sy_m = EYE_SY * (0.96 if nm == "socket" else 1.0)
    x = sd * (EYE_X + (pr[:, 0] - sd * 0.029) * sx_m)
    y = EYE_Y + (pr[:, 1] + 0.012) * sy_m
    if nm == "lash":
        y = EYE_Y + (y - EYE_Y) * E("LASH_SY", 0.94) + E("LASH_DY", -0.0006)
        x = sd * EYE_X + (x - sd * EYE_X) * E("LASH_SX", 1.00)
    if nm == "brow":
        # Clean 2-row arched ribbon brow (crisp visible anime brow above eye, never 1px sliver).
        _nb = 13
        _bv_list, _bi_list = [], []
        _bx0, _bx1 = EYE_X - 0.019, EYE_X + 0.022
        _bcy = EYE_Y + BROW_DY
        for _side in (-1.0, 1.0):
            _base = len(_bv_list)
            for _row in (0, 1):
                for _k in range(_nb):
                    _t = float(_k) / float(_nb - 1)
                    _lx = _bx0 + (_bx1 - _bx0) * _t
                    _arch = math.sin(_t * math.pi) * 0.0045 + (1.0 - _t) * 0.0012 - max(0.0, _t - 0.7) * 0.006
                    _thick = (0.0032 * (1.0 - 0.65 * _t ** 1.4)) if _row == 1 else 0.0
                    _px = _side * _lx
                    _py = _bcy + _arch + _thick
                    _bv_list.append([_px, _py])
            for _k in range(_nb - 1):
                _a = _base + _k
                _b = _base + _nb + _k
                if _side > 0:
                    _bi_list += [_a, _a + 1, _b, _a + 1, _b + 1, _b]
                else:
                    _bi_list += [_a, _b, _a + 1, _a + 1, _b, _b + 1]
        _bxy = np.array(_bv_list, dtype=np.float64)
        _bz = skin_z_at(_bxy) + z_off
        verts = np.column_stack([_bxy[:, 0], _bxy[:, 1], _bz])
        pi_idx = np.array(_bi_list, dtype=np.int32)
        cc = np.tile([E("BROW_R", 0.14), E("BROW_G", 0.10), E("BROW_B", 0.12), 1.0], (len(verts), 1))
        mid = add_mat("rosto.olho.claude.brow", mat_rgb)
        g["meshes"][HEAD]["primitives"].append(make_prim(verts, pi_idx, mid, colors=cc, flat_normal=True))
        print(f"Conformed brow  : verts={len(verts)} x[{verts[:,0].min():.4f},{verts[:,0].max():.4f}] y[{verts[:,1].min():.4f},{verts[:,1].max():.4f}] z[{verts[:,2].min():.4f},{verts[:,2].max():.4f}]")
        continue
    base_z = skin_z_at(np.column_stack([x, y]))
    z = base_z + z_off
    if nm == "eye":
        dx_e = (x - sd * EYE_X) / 0.019
        dy_e = (y - EYE_Y) / 0.012
        z += E("EYE_BULGE", 0.0002) * np.clip(1.0 - dx_e * dx_e - dy_e * dy_e, 0.0, 1.0)
    verts = np.column_stack([x, y, z])
    if nm == "eye":
        cc = eye_cols(pr)
    elif nm == "socket":
        cc = socket_cols(pr, ed["socket_col"])
    else:
        cc = np.tile([0.12, 0.07, 0.08, 1.0], (len(verts), 1))
    mid = add_mat("rosto.olho.claude." + nm, mat_rgb)
    g["meshes"][HEAD]["primitives"].append(make_prim(verts, pi_idx, mid, colors=cc, flat_normal=True))
    print(f"Conformed {nm:6s}: verts={len(verts)} x[{x.min():.4f},{x.max():.4f}] y[{y.min():.4f},{y.max():.4f}] z[{z.min():.4f},{z.max():.4f}]")

# Morph palpebra_semicerrada (2026-12-22): olho/socket/lash assados tem
# peso 100% DEF-spine.006 e ZERO nos ossos DEF-lid.* -- osso de palpebra
# nao move o olho assado, entao semicerrado e morph na fonte, dirigido
# pelo sinal lid_half do mixer (arbitragem max com contato). Peso 1 =
# linha da palpebra desce ate perto do centro (iris cortada/comprimida
# em cima, cantos quase fixos); dose de leitura fica no runtime.
# Default vigente desde 2026-12-22 (folha: dose runtime 0,35-0,55
# semicerra com iris visivel; 0,75 apaga, rejeitada). LID_MORPH=0
# reproduz o GLB anterior (eb782207...) byte-identico.
# EYE_RECESS (2026-12-24 padrao FaceLab r6 olho recuado):
# Na base 70b1bf6 o globo rosto.olho.claude.eye avanca +2,49 mm alem do
# socket (mesmo padrao do FaceLab r5: +3,39 mm). Achatar o domo frontal
# acima de z_ref=0,140 (fator 0,55) recua a cornea p/ -0,26 mm (0,00 mm
# alem da palpebra), mantendo folga +2,54 mm sobre skin.face.003 e
# largura/altura X/Y 100% intactas. HF_EYE_RECESS=0 = 70b1bf6 byte-identico.
if E("EYE_RECESS", 1):
    _ez_ref = E("EYE_RECESS_ZREF", 0.140)
    _ez_sc = E("EYE_RECESS_SCALE", 0.55)
    for _ep in g["meshes"][HEAD]["primitives"]:
        if g["materials"][_ep["material"]].get("name") == "rosto.olho.claude.eye":
            _evp = acc(_ep["attributes"]["POSITION"]).astype(np.float64)
            _em = _evp[:, 2] > _ez_ref
            _evp[_em, 2] = _ez_ref + (_evp[_em, 2] - _ez_ref) * _ez_sc
            write_acc(_ep["attributes"]["POSITION"], _evp.astype("f4"))
            print("EYE_RECESS zref", _ez_ref, "scale", _ez_sc,
                  "verts", int(_em.sum()), "zmax_mm", round(float(_evp[:, 2].max() * 1000.0), 2))

if E("LID_MORPH", 1):
    _lid_top = E("LID_MORPH_TOP", 0.85)
    _lid_line = EYE_Y + E("LID_MORPH_LINE_DY", -0.004)
    _lid_bot = E("LID_MORPH_BOT", 0.25)
    _lid_z = E("LID_MORPH_Z", 0.0)
    for p in g["meshes"][HEAD]["primitives"]:
        nm = g["materials"][p["material"]].get("name")
        vp = acc(p["attributes"]["POSITION"]).astype(np.float64)
        delta = np.zeros_like(vp)
        if nm in ("rosto.olho.claude.eye", "rosto.olho.claude.socket",
                  "rosto.olho.claude.lash"):
            dx = np.abs(vp[:, 0]) - EYE_X
            wx = np.sqrt(np.clip(1.0 - (dx / 0.021) ** 2, 0.0, 1.0))
            wx = np.maximum(wx, 0.15)
            above = np.maximum(vp[:, 1] - _lid_line, 0.0)
            delta[:, 1] -= _lid_top * above * wx
            delta[:, 2] += _lid_z * np.clip(above / 0.010, 0.0, 1.0) * wx
            if nm != "rosto.olho.claude.lash":
                below = np.maximum((EYE_Y - 0.002) - vp[:, 1], 0.0)
                delta[:, 1] += _lid_bot * below * wx
        p["targets"] = [dict(POSITION=add_acc(delta.astype("f4"), "VEC3", 5126))]
    g["meshes"][HEAD].setdefault("extras", {})["targetNames"] = ["palpebra_semicerrada"]
    g["meshes"][HEAD]["weights"] = [0.0]
    print("Morph palpebra_semicerrada: top", _lid_top, "line", _lid_line,
          "bot", _lid_bot, "z", _lid_z)

# Morph bochecha_contato (2026-12-22, sonda): bochecha plana na folha;
# osso DEF-cheek empurrando lateral (18->36 mm) so alarga quadrado,
# sem bojo acompanhando a boca -- eixo errado, dose saturada. Bojo de
# contato e morph na fonte dirigido runtime (profundidade/raio):
# pele da bochecha + blush empurram pra fora e pra frente com falloff
# ao redor da boca. Default ligado 2026-12-22 (folha blush-radial:
# dirigido runtime por profundidade via mixer, arbitragem contato).
if E("CHEEK_MORPH", 1):
    _ck_out = E("CHEEK_MORPH_OUT", 0.012)
    _ck_fwd = E("CHEEK_MORPH_FWD", 0.009)
    _ck_cx = E("CHEEK_MORPH_CX", 0.038)
    _ck_cy = E("CHEEK_MORPH_CY", 1.615)
    _ck_rx = E("CHEEK_MORPH_RX", 0.028)
    _ck_ry = E("CHEEK_MORPH_RY", 0.030)
    for p in g["meshes"][HEAD]["primitives"]:
        nm = g["materials"][p["material"]].get("name")
        vp = acc(p["attributes"]["POSITION"]).astype(np.float64)
        delta = np.zeros_like(vp)
        if nm in ("skin.face.003", "rosto.blush", "rosto.blush.001"):
            dx = (np.abs(vp[:, 0]) - _ck_cx) / _ck_rx
            dy = (vp[:, 1] - _ck_cy) / _ck_ry
            r2 = dx * dx + dy * dy
            w = np.clip(1.0 - r2, 0.0, 1.0)
            w = w * w * (3.0 - 2.0 * w)
            if nm == "skin.face.003":
                w = w * ss(0.06, 0.11, vp[:, 2])
            delta[:, 0] = np.sign(vp[:, 0]) * _ck_out * w
            delta[:, 2] = _ck_fwd * w
            delta[:, 1] = -0.002 * w
        p.setdefault("targets", []).append(
            dict(POSITION=add_acc(delta.astype("f4"), "VEC3", 5126)))
    _extras = g["meshes"][HEAD].setdefault("extras", {})
    _extras.setdefault("targetNames", []).append("bochecha_contato")
    g["meshes"][HEAD].setdefault("weights", []).append(0.0)
    print("Morph bochecha_contato: out", _ck_out, "fwd", _ck_fwd)

# Re-conform nose line/tip and blush cleanly on the closed skin and transfer skin.face.003 bone weights
# so they follow facial bones in all poses (base, blow, ride, amazon) instead of floating on HEAD_JOINT.
_src_front_mask = (pos_arr[:, 2] > 0.105) & (pos_arr[:, 1] > 1.54) & (pos_arr[:, 1] < 1.73)
_src_front_idx = np.where(_src_front_mask)[0]
_src_front_xy = pos_arr[_src_front_idx, :2].astype(np.float64)
_src_jnt_all = np.asarray(new_jnt, dtype=np.uint16)
_src_wgt_all = np.asarray(new_wgt, dtype=np.float32)

def _transfer_skin_weights(prim, pts_xyz):
    if "JOINTS_0" not in prim["attributes"] or "WEIGHTS_0" not in prim["attributes"]:
        return
    if len(_src_front_idx) == 0:
        return
    oj = np.zeros((len(pts_xyz), 4), dtype=np.uint16)
    ow = np.zeros((len(pts_xyz), 4), dtype=np.float32)
    for i in range(len(pts_xyz)):
        d2 = (_src_front_xy[:, 0] - pts_xyz[i, 0]) ** 2 + (_src_front_xy[:, 1] - pts_xyz[i, 1]) ** 2
        kb = int(_src_front_idx[int(np.argmin(d2))])
        oj[i] = _src_jnt_all[kb]
        ow[i] = _src_wgt_all[kb]
    write_acc(prim["attributes"]["JOINTS_0"], oj)
    write_acc(prim["attributes"]["WEIGHTS_0"], ow)

for p in g["meshes"][HEAD]["primitives"]:
    nm = g["materials"][p["material"]].get("name")
    if nm in ("rosto.face_nose", "rosto.face_nose_tip"):
        vp = acc(p["attributes"]["POSITION"]).astype(np.float64)
        vp[:, 1] += E("NOSE_DY", -0.005)
        if E("NOSE3", 1.0):
            # ponte: linha do nariz estica p/ cima a partir da ponta
            _ny = 1.631 + E("NOSE_DY", -0.005)
            vp[:, 1] = _ny + (vp[:, 1] - _ny) * E("NOSE3_SY", 1.1) # local5; 1,35 = anterior
            vp[:, 0] *= E("NOSE3_SX", 0.85 - 0.07 * _b5 - 0.03 * _b6) # local5 gancho menor; 1,2 = anterior
        nz = skin_z_at(vp[:, :2])
        vp[:, 2] = nz + (E("NOSE_TIP_ZOFF", 0.0006) if nm == "rosto.face_nose_tip" else E("NOSE_ZOFF", 0.0008))
        write_acc(p["attributes"]["POSITION"], vp.astype("f4"))
        _transfer_skin_weights(p, vp)
        if _w3:
            # WALL3: prim do nariz funde na pele (ponte e relevo da
            # pele acima; traco escuro opaco lia quad/stroke)
            _nm_obj = g["materials"][p["material"]]
            _base = [0.71, 0.35, 0.30] if nm == "rosto.face_nose" else [0.51, 0.20, 0.17]
            _soft = [0.78, 0.52, 0.44] if nm == "rosto.face_nose" else [0.62, 0.34, 0.29]
            _k3 = min(_w3, 1.0)
            _nm_obj["pbrMetallicRoughness"]["baseColorFactor"] = \
                [_base[i] + (_soft[i] - _base[i]) * _k3 for i in range(3)] + [1.0]
    elif nm in ("rosto.blush", "rosto.blush.001"):
        vp = acc(p["attributes"]["POSITION"]).astype(np.float64)
        if E("BLUSH_RADIAL", 1):
            # Blush radial (2026-12-22): primitiva antiga e faixa alta/
            # estreita (44x77 mm) com alpha medio 0,027 centrado baixo
            # (y 1,592, nivel da boca) -- x6 lia risco diagonal + mancha
            # baixa. Redesenho na fonte: mesmo numero de vertices/indices
            # (targets de morph seguem validos), mapa afim da bbox para
            # disco largo macio sobre a maca (centro sob o olho, acima
            # do canto da boca, ref blow_novas) + alpha radial com
            # falloff suave centro->borda, sem risco.
            _sd = 1.0 if vp[:, 0].mean() >= 0 else -1.0
            _cx = _sd * E("BLUSH_CX", 0.037)
            _cy = E("BLUSH_CY", 1.618 + 0.004 * min(_w3, 1.0) + 0.010 * _b7) # WALL3: sobre a maca alta
            _rx = E("BLUSH_RX", 0.034 + 0.004 * min(_w3, 1.0) + 0.004 * _b5 + 0.002 * _b6 - 0.002 * _b7)
            _ry = E("BLUSH_RY", 0.024 + 0.002 * min(_w3, 1.0) + 0.003 * _b5 + 0.0015 * _b6 - 0.0025 * _b7)
            _u = (vp[:, 0] - vp[:, 0].min()) / max(vp[:, 0].max() - vp[:, 0].min(), 1e-9) * 2.0 - 1.0
            _v = (vp[:, 1] - vp[:, 1].min()) / max(vp[:, 1].max() - vp[:, 1].min(), 1e-9) * 2.0 - 1.0
            # Disco: comprime cantos do retangulo p/ elipse (sqrt map).
            _r = np.sqrt(np.clip(_u * _u + _v * _v, 0.0, None))
            _k = np.where(_r > 1.0, 1.0 / np.maximum(_r, 1e-9), 1.0)
            vp[:, 0] = _cx + _u * _k * _rx
            vp[:, 1] = _cy + _v * _k * _ry
            bz = skin_z_at(vp[:, :2])
            vp[:, 2] = bz + E("BLUSH_ZOFF", 0.0022)
            write_acc(p["attributes"]["POSITION"], vp.astype("f4"))
            _transfer_skin_weights(p, vp)
            if E("CHEEK_MORPH_FIX", 0) and E("CHEEK_MORPH", 1):
                # Morph bochecha_contato do blush desregistrado (sonda
                # 2026-12-22): o bloco CHEEK_MORPH roda ANTES do
                # redesenho radial, delta preso ao indice que depois
                # se move (alpha>0,3 movia 2,1mm, invisivel 5,1mm).
                # Reescrever o target com o mesmo campo avaliado na
                # posicao FINAL do disco. Repouso identico.
                _tn = g["meshes"][HEAD].get("extras", {}).get("targetNames", [])
                if "bochecha_contato" in _tn and p.get("targets"):
                    _ti = _tn.index("bochecha_contato")
                    _dx = (np.abs(vp[:, 0]) - _ck_cx) / _ck_rx
                    _dy = (vp[:, 1] - _ck_cy) / _ck_ry
                    _w = np.clip(1.0 - (_dx * _dx + _dy * _dy), 0.0, 1.0)
                    _w = _w * _w * (3.0 - 2.0 * _w)
                    _delta = np.zeros_like(vp)
                    _delta[:, 0] = np.sign(vp[:, 0]) * _ck_out * _w
                    _delta[:, 2] = _ck_fwd * _w
                    _delta[:, 1] = -0.002 * _w
                    write_acc(p["targets"][_ti]["POSITION"],
                              _delta.astype("f4"))
                    print("CHEEK_MORPH_FIX blush delta max",
                          float(np.linalg.norm(_delta, axis=1).max()))
            m_obj = g["materials"][p["material"]]
            m_obj["pbrMetallicRoughness"]["baseColorFactor"] = srgb2lin(
                [0.98, E("BLUSH_TINT_G", 0.60 + 0.06 * min(_w3, 1.0) - 0.08 * _b7), 0.55 + 0.04 * min(_w3, 1.0), 1.0])
            if "COLOR_0" in p["attributes"]:
                _bc = acc(p["attributes"]["COLOR_0"]).astype(np.float64)
                if _bc.shape[1] == 4:
                    _dx = (vp[:, 0] - _cx) / _rx
                    _dy = (vp[:, 1] - _cy) / _ry
                    _r2 = np.clip(_dx * _dx + _dy * _dy, 0.0, 1.0)
                    _fall = (1.0 - _r2) ** E("BLUSH_FALLOFF", 3.2 - 1.0 * min(_w3, 1.0) - 0.6 * _b5 - 0.3 * _b6 + 0.2 * _b7)
                    _bc[:, :3] = 1.0
                    # cena neutra sombreada: alpha 0,22/falloff 3,2 (disco lia redondo)
                    _bc[:, 3] = E("BLUSH_ALPHA_MAX", 0.16 + 0.14 * min(_w3, 1.5) - 0.04 * _b5 + 0.08 * _b7) * _fall # WALL3 alpha le sem disco
                    write_acc(p["attributes"]["COLOR_0"], _bc.astype("f4"))
                    print("Blush radial cx", _cx, "cy", _cy, "rx", _rx,
                          "ry", _ry, "alpha_max", _bc[:, 3].max(),
                          "alpha_mean", _bc[:, 3].mean())
        else:
            vp[:, 0] *= E("BLUSH_X_SCALE", 0.80)
            vp[:, 1] += E("BLUSH_DY_FIX", 0.024)
            bz = skin_z_at(vp[:, :2])
            vp[:, 2] = bz + E("BLUSH_ZOFF", 0.0008)
            write_acc(p["attributes"]["POSITION"], vp.astype("f4"))
            _transfer_skin_weights(p, vp)
            m_obj = g["materials"][p["material"]]
            m_obj["pbrMetallicRoughness"]["baseColorFactor"] = srgb2lin([0.99, 0.42, 0.46, 1.0])
            # Alpha do blush assado: media 0,027, max 0,169 -- invisivel
            # na folha (causa do blush ausente, 2026-12-22). Escala env.
            _ba = E("BLUSH_ALPHA_SCALE", 1.0)
            if _ba != 1.0 and "COLOR_0" in p["attributes"]:
                _bc = acc(p["attributes"]["COLOR_0"]).astype(np.float64)
                if _bc.shape[1] == 4:
                    _bc[:, 3] = np.clip(_bc[:, 3] * _ba, 0.0, 1.0)
                    write_acc(p["attributes"]["COLOR_0"], _bc.astype("f4"))

# Morph sorriso (2026-12-22 cena neutra): smile do mixer nao tinha
# consumidor (sorriso lia igual a neutra na folha). Maca sobe/sai e
# canto da pele acompanha; boca.fonte ganha o mesmo target abaixo
# (cantos sobem/saem). Expressao, nao contato: mixer dirige pelo
# sinal smile; contato continua mandando em boca_abre/bochecha.
if E("SMILE_MORPH", 1):
    _sm_up = E("SMILE_CHEEK_UP", 0.006)
    for p in g["meshes"][HEAD]["primitives"]:
        nm = g["materials"][p["material"]].get("name")
        vp = acc(p["attributes"]["POSITION"]).astype(np.float64)
        delta = np.zeros_like(vp)
        if nm in ("skin.face.003", "rosto.blush", "rosto.blush.001"):
            _dx = (np.abs(vp[:, 0]) - 0.042) / 0.030
            _dy = (vp[:, 1] - 1.608) / 0.028
            _w = np.clip(1.0 - (_dx * _dx + _dy * _dy), 0.0, 1.0)
            _w = _w * _w * (3.0 - 2.0 * _w)
            if nm == "skin.face.003":
                _w = _w * ss(0.06, 0.11, vp[:, 2])
                _cx2 = (np.abs(vp[:, 0]) - 0.030) / 0.012
                _cy2 = (vp[:, 1] - 1.588) / 0.010
                _wc = np.clip(1.0 - (_cx2 * _cx2 + _cy2 * _cy2), 0.0, 1.0)
                _wc = _wc * _wc * (3.0 - 2.0 * _wc) * ss(0.10, 0.14, vp[:, 2])
                delta[:, 1] += 0.005 * _wc
                delta[:, 0] += np.sign(vp[:, 0]) * 0.003 * _wc
            delta[:, 1] += _sm_up * _w
            delta[:, 0] += np.sign(vp[:, 0]) * 0.004 * _w
            delta[:, 2] += 0.004 * _w
        p.setdefault("targets", []).append(
            dict(POSITION=add_acc(delta.astype("f4"), "VEC3", 5126)))
    _extras = g["meshes"][HEAD].setdefault("extras", {})
    _extras.setdefault("targetNames", []).append("sorriso")
    g["meshes"][HEAD].setdefault("weights", []).append(0.0)
    print("Morph sorriso cabeca: cheek_up", _sm_up)

# Morph boca_abre na PELE (cena neutra 2a rodada, sonda: esconder
# skin.face.003 mostra a boca.fonte abrindo com interior escuro; com
# a pele, a parede sem morph cobre a abertura e a fala le palida).
# O buraco da pele acompanha a boca: borda superior sobe, inferior
# desce (mandibula), falloff macio p/ bochecha/queixo, recuo leve
# em z p/ nao clipar o rim. Mixer aplica o mesmo sinal em todas as
# meshes com boca_abre (boca.fonte + Plane.011; em contato a
# dose da pele fica contida no mixer). Default vigente ligado.
if E("SKIN_MOUTH_MORPH", 1):
    _sm_cy = E("SKIN_MOUTH_CY", 1.5865)
    _sm_up = E("SKIN_MOUTH_UP", 0.0) # cena neutra 4: buraco da pele nao sobe (arco/aba)
    _sm_dn = E("SKIN_MOUTH_DN", 0.011)
    for p in g["meshes"][HEAD]["primitives"]:
        nm = g["materials"][p["material"]].get("name")
        vp = acc(p["attributes"]["POSITION"]).astype(np.float64)
        delta = np.zeros_like(vp)
        if nm == "skin.face.003":
            _dx = vp[:, 0] / E("SKIN_MOUTH_RX", 0.030)
            _dy = (vp[:, 1] - _sm_cy) / E("SKIN_MOUTH_RY", 0.032)
            _r2 = _dx * _dx + _dy * _dy
            _w = np.clip(1.0 - _r2, 0.0, 1.0)
            _w = _w * _w * (3.0 - 2.0 * _w) * ss(0.07, 0.115, vp[:, 2])
            _side = np.where(vp[:, 1] >= _sm_cy, _sm_up, -_sm_dn)
            # Perto da linha de encontro o deslocamento ja e cheio
            # (borda do buraco), longe cai com o falloff.
            delta[:, 1] += _side * _w
            delta[:, 2] -= E("SKIN_MOUTH_BACK", 0.008) * _w
        p.setdefault("targets", []).append(
            dict(POSITION=add_acc(delta.astype("f4"), "VEC3", 5126)))
        # MOUTH_ANAT (2026-12-23, boca refeita na fonte): morph
        # boca_haste na pele -- a borda do buraco da fenda
        # (40x10 mm) abre radialmente ate a elipse do selo e a
        # bochecha avanca ao redor da haste (contato runtime
        # dirige o peso; forma de repouso intacta). Sem isto a
        # haste corta a parede da bochecha e o anel labial flutua
        # na frente dela (teto provado das mangas/aneis runtime).
        # Lingua desce/recua sob a haste, dentes sobem/recuam.
        # HF_MOUTH_ANAT=0 reproduz o GLB anterior byte-identico.
        if E("MOUTH_ANAT", 1):
            dh = np.zeros_like(vp)
            if nm == "skin.face.003":
                _ax = vp[:, 0]
                _ay = vp[:, 1] - _sm_cy
                _zf = ss(0.055, 0.105, vp[:, 2])
                # Push radial LIMITADO (varA proporcional ay*2,6
                # inflou o rosto inteiro na folha): borda do buraco
                # sobe/desce ~20 mm ate a elipse do selo, canto sai
                # ~10 mm, falloff gaussiano -- nariz/queixo quase
                # parados, queixo nunca avanca (so desce/abre).
                dh[:, 1] += np.sign(_ay) * E("MOUTH_ANAT_DY", 0.016) \
                    * np.exp(-((np.abs(_ay) - 0.006) / 0.030) ** 2) \
                    * np.exp(-(_ax / 0.045) ** 2) * _zf
                dh[:, 0] += np.sign(_ax) * E("MOUTH_ANAT_DX", 0.004) \
                    * np.exp(-((np.abs(_ax) - 0.018) / 0.035) ** 2) \
                    * np.exp(-(_ay / 0.040) ** 2) * _zf
                # bochecha acompanha: bojo p/ frente ao redor do selo.
                _q = np.sqrt((_ax / 0.034) ** 2 + (_ay / 0.031) ** 2)
                _ring = np.exp(-((_q - 1.25) ** 2) / (2 * 0.55 ** 2))
                dh[:, 2] += E("MOUTH_ANAT_CHEEK_Z", 0.004) * _ring * _zf
            elif nm == "tongue":
                # lingua centra na forma sob a haste (selo-toco:
                # triangulo rosa a esquerda frontal era lingua
                # exposta no crescente do selo)
                dh[:, 0] -= vp[:, 0] * 0.25 * _b6
                dh[:, 1] -= 0.008 + 0.004 * _b6
                dh[:, 2] -= 0.010 + 0.008 * _b6
            elif nm == "teeth.002":
                dh[:, 1] += E("MOUTH_ANAT_TEETH_Y", 0.010)
                dh[:, 2] -= E("MOUTH_ANAT_TEETH_Z", 0.016)
            elif nm == "mouth":
                dh[:, 2] -= E("MOUTH_ANAT_MOUTH_Z", 0.020)
            elif nm == "skin.lips":
                # sliver labial da cabeca (656v): sem recuo vira
                # espinho branco sob a haste na funda (sonda
                # hidesurf rodada2; dentes/canal/face.004 nao).
                dh[:, 2] -= E("MOUTH_ANAT_LIPS_Z", 0.035)
            p["targets"].append(
                dict(POSITION=add_acc(dh.astype("f4"), "VEC3", 5126)))
    _extras = g["meshes"][HEAD].setdefault("extras", {})
    _extras.setdefault("targetNames", []).append("boca_abre")
    g["meshes"][HEAD].setdefault("weights", []).append(0.0)
    if E("MOUTH_ANAT", 1):
        _extras["targetNames"].append("boca_haste")
        g["meshes"][HEAD]["weights"].append(0.0)
    print("Morph boca_abre na pele: up", _sm_up, "dn", _sm_dn)

# Rebuild boca.fonte cleanly: neutral narrow rest slit flush on skin.face.003,
# opening cleanly to shaft size via morph target boca_abre + dark interior bag.
if E("REBUILD_BOCA", 1):
    _boca_mesh_i = next((i for i, m in enumerate(g["meshes"]) if m.get("name") == "boca.fonte"), None)
    if _boca_mesh_i is not None:
        _lip_mat_i = next(i for i, m in enumerate(g["materials"]) if m.get("name") == "skin.lips")
        # Neutralize baked pink tint on skin.lips so vertex COLOR_0 controls skin-to-soft-lip gradient accurately.
        g["materials"][_lip_mat_i]["pbrMetallicRoughness"]["baseColorFactor"] = [1.0, 1.0, 1.0, 1.0]
        _bm = E("MOUTH_BAG_MAT_LIGHT", 0.7)
        if E("MOUTH_ANAT", 1) and not E("MOUTH_SEAL", 0):
            # material claro: COLOR_0 da bolsa manda (gradiente
            # mucosa->fundo); o fator escuro antigo multiplicava
            # e lia caverna preta ao lado da haste.
            _bag_mat_i = add_mat("rosto.boca.bolsa", [1.0, 1.0, 1.0, 1.0])
        else:
            _bag_mat_i = add_mat("rosto.boca.bolsa", [0.16 + 0.55 * _bm, 0.04 + 0.30 * _bm, 0.045 + 0.30 * _bm, 1.0])
        _cy = E("MOUTH_CY", 1.586)
        _seg = 40
        _sx = E("MOUTH_SX_FIX", 0.72) # rosto-arco: boca le boca, nao placa; 0.60 = anterior
        _rest_sy = E("MOUTH_REST_SY_FIX", 0.07)
        # Repouso graduado (2026-12-22, default vigente): fenda achatada
        # esticava p99 13,1x/57,4x no morph; meia-altura de repouso por
        # loop: rim entreaberto com massa labial, bolsa ja tubo por
        # dentro (escondida atras do rim), morph abre o resto.
        # Stretch p99 4,67x/3,69x. Receita completa em docs/BAKE_MALHA.md.
        _grad = E("MOUTH_REST_GRAD", 1)
        _rest_ry = ([0.0102, 0.0085, 0.0060, 0.0090, 0.0150,
                     0.0165, 0.0155, 0.0135, 0.0115, 0.0085]
                    if E("MOUTH_REST_GRAD_V2", 1) else
                    [0.0102, 0.0072, 0.0042, 0.0060, 0.0140,
                     0.0160, 0.0150, 0.0130, 0.0110, 0.0080])
        _grad_s = E("MOUTH_REST_GRAD_S", 0.66) # fonte98: repouso vira linha, nao placa rosa; 0.80 = anterior
        _bag_rest_s = E("MOUTH_BAG_REST_S", 0.22) # oval-espinho: lamina da bolsa achatada no perfil; 0.32 = anterior
        _bag_rest_z = E("MOUTH_BAG_REST_Z", -0.024) - 0.0015 * _pq - 0.006 * _sc # oval-espinho: bolsa recuada, espinho vermelho some do perfil (sonda esconder bolsa); morph compensa, aberto igual; -0.009 = anterior
        # Repouso com massa (cena neutra 2a rodada): loops externos
        # altos (massa labial) e internos baixos (linha de encontro)
        # fecham o centro sem anel palido; HF_MOUTH_REST_INNER_S
        # escala so os loops 2-3 (default vigente 0,18).
        _inner_s = E("MOUTH_REST_INNER_S", 0.18)
        def _rest_half(li, ry):
            # Bolsa (li>=3) contida em repouso (sonda 2026-12-22 cena
            # neutra: topo da bolsa 3mm acima do rim lia trapezio preto
            # sobre a boca; some escondendo rosto.boca.bolsa). Morph
            # abre o resto, stretch segue < p99 do graduado.
            h = _rest_ry[li] * _grad_s if _grad else ry * _rest_sy
            if li in (2, 3):
                h = h * _inner_s
            return h * _bag_rest_s if li >= 3 else h
        _loops = [
            (0.036, 0.145, 0.1455, (1.00, 1.00, 1.00)),
            (0.032, 0.055, 0.1505, (0.99, 0.96, 0.95)),
            (0.027, 0.015, 0.1520, (0.90, 0.66, 0.62)),
            (0.024, 0.010, 0.1485, (0.66, 0.34, 0.32)),
            (0.021, 0.006, 0.1450, (0.48, 0.18, 0.18)),
            (0.0195, 0.005, 0.1280, (0.26, 0.075, 0.08)),
            (0.0170, 0.0046, 0.1100, (0.18, 0.045, 0.05)),
            (0.0155, 0.0036, 0.1020, (0.15, 0.040, 0.045)),
            (0.0140, 0.0040, 0.0940, (0.13, 0.035, 0.04)),
            (0.0100, 0.0032, 0.0800, (0.09, 0.025, 0.03)),
        ]
        _open_ry = [0.030, 0.036, 0.041, 0.043, 0.044, 0.042, 0.038, 0.035, 0.032, 0.026]
        # MOUTH_SEAL: loops concêntricos. O morph glTF é linear
        # (Khronos glTF 2.0, mesh.primitive.targets: P' = P + Σ w Δ),
        # então a ordem radial tem de valer em todo peso, não só
        # nos extremos — o cruzamento do loop interno invertia
        # 39/240 tris em 0,85. Do loop 3 para dentro a seção é
        # círculo (selo no raio da haste ~24 mm). HF_MOUTH_SEAL=0
        # reproduz o byte anterior.
        _seal_on = E("MOUTH_SEAL", 0) > 0.5
        # MOUTH_ANAT (2026-12-23): boca anatomica refeita na fonte.
        # Repouso = neutra vigente intacta (linha com massa, loops
        # 0-2 conformados); boca_abre = fala vigente; boca_haste =
        # loops concentricos ao redor de um centro so (fenda/mira),
        # massa labial superior/inferior por fora, margem molhada
        # no raio da haste, bolsa continua afunilando p/ o fundo
        # (sem caverna, donut ou anel escuro: a cor do contato e
        # labio molhado, o escuro so aprofunda dentro da bolsa).
        # Ordem radial dos loops vale em todo peso (interp linear
        # de sequencias ordenadas) -- sem o cruzamento que dobrava
        # 39/240 tris do morph antigo. HF_MOUTH_ANAT=0 = anterior.
        _anat = E("MOUTH_ANAT", 1) > 0.5 and not _seal_on
        # (rx, ry, z absoluto) alvo boca_haste por loop, m. Z
        # absoluto: o canto de repouso e lamina 32 mm atras do
        # plano labial (loop3 z 84,9 vs topo 116,3) e dz relativo
        # lia placa vermelha vertical no perfil (folha varD).
        # rx recolhido (varE rx cheio: parede lateral dos loops
        # lia placa vermelha vertical no perfil, sonda esconder
        # boca.fonte apaga) -- canto atras da borda da bochecha.
        _anat_r = [
            (0.0279, 0.0310, 0.126), (0.0267, 0.0295, 0.130),
            (0.0254, 0.0280, 0.127), (0.0242, 0.0265, 0.121),
            (0.0234, 0.0255, 0.116), (0.0221, 0.0240, 0.110),
            (0.0205, 0.0220, 0.102), (0.0185, 0.0195, 0.092),
            (0.0160, 0.0165, 0.080), (0.0127, 0.0125, 0.066),
        ]
        _anat_s = E("MOUTH_ANAT_S", 0.86) * (1.0 - 0.04 * _b6) # varA 1,0 caverna; varF 0,92 labio inferior pendurado
        _seal_rest = [0.0075, 0.0055, 0.0032, 0.0016, 0.0014, 0.0012, 0.0010, 0.0008, 0.0006, 0.0004]
        # boca_abre (fala/bocejo): abertura humana. Peso 0,30 fica
        # fenda, nao a caverna do raio da haste.
        _seal_talk = [0.0220, 0.0180, 0.0150, 0.0140, 0.0120, 0.0100, 0.0080, 0.0065, 0.0045, 0.0030]
        # boca_haste: peso 0,85 (funda medida) cai no raio ~25 mm.
        _seal_open = [0.0400, 0.0367, 0.0336, 0.0291, 0.0282, 0.0265, 0.0245, 0.0200, 0.0140, 0.0080]
        # Recuo em z a partir do plano labial (m). Loop 3 é a margem
        # interna; o fundo continua, sem o degrau de ~30 mm que
        # dobrava o quad entre o loop 2 e o 3.
        _seal_back = [0.0, 0.0004, 0.0014, 0.0032, 0.010, 0.016, 0.022, 0.028, 0.034, 0.040]
        def _seal_xy(li, ca, sa, opened, which="haste"):
            li = min(int(li), 9)
            if not opened:
                base = _seal_rest[li]
            elif which == "talk":
                base = _seal_talk[li]
            else:
                base = _seal_open[li]
            if li >= 3:
                return ca * base, sa * base
            _spx = E("MOUTH_SHAPE_P", 0.70)
            corner = 1.0 - 0.20 * abs(ca) ** 2
            # Labio superior mais fino so por fora. O loop 2 tem de
            # continuar por fora do circulo interno (loop 3) tambem
            # no topo, senao o quad dobra.
            if sa > 0:
                side = 1.0 if li >= 2 else (0.94 if li == 1 else 0.88)
            else:
                side = 1.0
            if opened:
                x = math.copysign(abs(ca) ** _spx, ca) * base * 1.12
            else:
                rx0 = _loops[li][0]
                x = math.copysign(abs(ca) ** _spx, ca) * rx0 * E("MOUTH_SX_FIX", 0.72)
            y = math.copysign(abs(sa) ** _spx, sa) * base * corner * side
            return x, y
        # Transfer exact skin.face.003 mouth-rim bone weights to boca.fonte so it moves in lockstep in all poses.
        _m_skin_mask = (pos_arr[:, 2] > 0.145 - 0.010 * _pq - 0.006 * _sc) & (np.abs(pos_arr[:, 0]) < 0.040) & (pos_arr[:, 1] > 1.568) & (pos_arr[:, 1] < 1.612)
        _m_skin_idx = np.where(_m_skin_mask)[0]
        _m_skin_xy = pos_arr[_m_skin_idx, :2].astype(np.float64)
        _jnt_arr_src = np.asarray(new_jnt, dtype=np.int32)
        _wgt_arr_src = np.asarray(new_wgt, dtype=np.float64)
        def _b_weights(verts_list, loop0):
            oj = np.zeros((len(verts_list), 4), dtype=np.uint16)
            ow = np.zeros((len(verts_list), 4), dtype=np.float32)
            for i, (vx, vy, vz) in enumerate(verts_list):
                li = min(loop0 + i // _seg, len(_loops) - 1) if i < len(verts_list) - (1 if loop0 > 0 else 0) else len(_loops) - 1
                if li <= 3 and len(_m_skin_idx) > 0:
                    d2 = (_m_skin_xy[:, 0] - vx) ** 2 + (_m_skin_xy[:, 1] - vy) ** 2
                    k_best = int(_m_skin_idx[int(np.argmin(d2))])
                    oj[i] = _jnt_arr_src[k_best]
                    ow[i] = _wgt_arr_src[k_best]
                else:
                    oj[i] = [HEAD_JOINT, 0, 0, 0]
                    ow[i] = [1.0, 0.0, 0.0, 0.0]
            return oj, ow
        def _b_loop(spec, li):
            rx, ry, z0, col_l = spec
            out_v, out_c = [], []
            for k in range(_seg):
                a = 2.0 * math.pi * k / _seg
                ca, sa = math.cos(a), math.sin(a)
                _sp = E("MOUTH_SHAPE_P", 0.70) # 0.0.5ib boca superelipse cantos/abertura
                # Forma labial (2026-12-22 parede-selo): oval uniforme
                # 50mm cor media 0,90/0,56/0,52 lia placa rosa (sonda
                # esconder skin.lips: placa some, parede fica). Canto
                # afina, superior menor que inferior, linha central
                # escura, canto funde na pele. HF_LIP_FORM=0 identico.
                _lf = E("LIP_FORM", 1.2) # parede-selo default; 0 = anterior
                _lff = 1.0
                if _lf and li in (1, 2):
                    _lff = (1.0 - 0.38 * _lf * abs(ca) ** 3) \
                        * (1.0 - 0.15 * _lf if sa > 0 else 1.0 + 0.02 * _lf)
                if _seal_on:
                    x, _yoff = _seal_xy(li, ca, sa, False)
                    y = _cy + _yoff
                else:
                    x = math.copysign(abs(ca) ** _sp, ca) * rx * _sx
                    y = _cy + math.copysign(abs(sa) ** _sp, sa) * _rest_half(li, ry) * (1.10 if sa > 0 else 0.95) * _lff
                if li <= 2:
                    sz = float(skin_z_at(np.array([[x, y]]))[0])
                    zz = sz + (0.0002 if li == 0 else (0.0004 if li == 1 else -0.0002))
                    # Massa labial em repouso (rosto-proporcao): rim
                    # conformado plano na pele lia placa rosa fina;
                    # bojo em z no centro (inferior mais cheio),
                    # cantos intactos. HF_MOUTH_LIP_Z=0 identico.
                    _lz = E("MOUTH_LIP_Z", 0.0018) # selo-coluna: menos placa no perfil
                    if _lz:
                        zz += _lz * (0.25, 1.0, 0.7)[li] * abs(sa) ** 2 \
                            * (1.15 if sa < 0 else 0.85)
                    # Massa labial por loops (2026-12-22 topologia-
                    # coluna): placa em repouso = loops 1-2 conformados
                    # planos; almofada em z por loop (inferior mais
                    # cheio, canto afina), afastamento y do centro e
                    # arco de cupido no superior. HF_LIP_MASS=0 identico.
                    _lm = E("LIP_MASS", 1.0) # default massa labial; 0 = anterior
                    if _lm and li in (1, 2):
                        _pil = (1.0 - abs(ca) ** 2) ** 0.7
                        zz += _lm * (0.0038 if li == 1 else 0.0028) * _pil \
                            * abs(sa) ** 1.5 * (1.30 if sa < 0 else 0.75)
                        if not _seal_on:
                            y += _lm * (0.0019 if li == 1 else 0.0010) \
                                * (1.0 if sa > 0 else -1.0) * _pil * abs(sa)
                            if sa > 0:
                                y -= _lm * 0.0013 * math.exp(-(x / 0.007) ** 2)
                    if _seal_on:
                        zz -= _seal_back[min(li, 9)]
                elif _seal_on:
                    # Ancora atras do vermelho (loop 2) neste angulo.
                    # skin_z do ponto interno cai no labio saliente e
                    # punha o loop 3 na frente do 2 (1 tri dobrado).
                    x2, yoff2 = _seal_xy(2, ca, sa, False)
                    sz2 = float(skin_z_at(np.array([[x2, _cy + yoff2]]))[0])
                    bulge = 0.0
                    _lz2 = E("MOUTH_LIP_Z", 0.0018)
                    if _lz2:
                        bulge += _lz2 * 0.7 * abs(sa) ** 2 * (1.15 if sa < 0 else 0.85)
                    _lm2b = E("LIP_MASS", 1.0)
                    if _lm2b:
                        _pil2 = (1.0 - abs(ca) ** 2) ** 0.7
                        bulge += _lm2b * 0.0028 * _pil2 * abs(sa) ** 1.5 * (1.30 if sa < 0 else 0.75)
                    z_lip = sz2 - 0.0002 + bulge - _seal_back[2]
                    zz = z_lip - (_seal_back[min(li, 9)] - _seal_back[2]) - 0.001 * abs(ca) ** 2
                else:
                    zz = z0 - 0.008 * (x / max(rx * _sx, 1e-6)) ** 2 - 0.028 * max(0.0, 0.145 - z0) / 0.065
                    # perfil-queixo: canto da bolsa recua extra (vazava
                    # mancha escura no perfil com a coluna recuada)
                    zz -= (0.012 * _pq + 0.006 * _sc) * (x / max(rx * _sx, 1e-6)) ** 2
                    if li >= 3:
                        zz += _bag_rest_z
                out_v.append([x, y, zz])
                _pale = [(1.00,1.00,1.00),(0.92,0.48,0.46),(0.86,0.34,0.33),(0.72,0.24,0.23)]
                # HF_MOUTH_LIP_DEEP aprofunda a cor dos loops 1-3
                # (anel palido da cena neutra; default vigente 0,45).
                _deep = E("MOUTH_LIP_DEEP", 0.35) # oval-espinho: placa rosa menor/palida; 0.55 = anterior
                if _deep and li in (1, 2, 3):
                    _dk = [(0.88,0.34,0.34),(0.78,0.20,0.20),(0.62,0.13,0.14)][li - 1]
                    _pale[li] = tuple(_pale[li][k] * (1.0 - _deep) + _dk[k] * _deep for k in range(3))
                _desat = E("MOUTH_LIP_DESAT", 0.55) # rosto-arco: labio le; 0.85 = anterior
                if _desat and li in (1, 2, 3):
                    _dk2 = [(0.94, 0.66, 0.60), (0.92, 0.58, 0.52), (0.85, 0.44, 0.40)][li - 1]
                    _pale[li] = tuple(_pale[li][k] * (1.0 - _desat) + _dk2[k] * _desat for k in range(3))
                _cc = _pale[li] if (E("MOUTH_LIP_PALE", 1) and li < 4) else col_l
                # Cena neutra 3: loop externo branco puro esticava no
                # morph e lia triangulo branco no topo interior da
                # fala (sonda: fica sem dente/lingua/canal/pele).
                # HF_MOUTH_LOOP0_TINT tinge p/ pele rosada; bolsa
                # preta demais clareia p/ vermelho escuro legivel.
                _lt = E("MOUTH_LOOP0_TINT", 1.0)
                if _lt and li == 0:
                    # local4 LIPSOFT: loop0 palido lia lasca
                    # branca sobre o labio na neutra.
                    _l0 = (0.96, 0.74, 0.70)
                    _sf0 = E("MOUTH_ANAT_LIPSOFT", 1.0) # local5; 0,7 = local4
                    if _sf0:
                        _l0 = tuple(_l0[k] * (1.0 - _sf0)
                                    + (0.94, 0.66, 0.61)[k] * _sf0
                                    for k in range(3))
                    _cc = tuple(_cc[k] * (1.0 - _lt) + _l0[k] * _lt for k in range(3))
                _bl = E("MOUTH_BAG_LIGHT", 0.55)
                if _bl and li >= 4:
                    _cc = tuple(_cc[k] * (1.0 - _bl) + (0.44, 0.13, 0.14)[k] * _bl for k in range(3))
                if _lf and li in (1, 2):
                    # Linha central labial mais marcada (2026-12-22
                    # coluna-queixo): HF_LIP_LINE aprofunda/estreita
                    # a linha de encontro sem escurecer a placa
                    # inteira. =0 identico ao anterior.
                    _ll = E("LIP_LINE", 2.2) # coluna-queixo default; 0 = anterior
                    _dkc = (0.45 * _lf + 0.55 * _ll) * (1.0 - abs(sa)) ** (2.0 + 1.5 * _ll)
                    _lcol = (0.62, 0.28, 0.27) if not _ll else (0.48, 0.16, 0.16)
                    _cc = tuple(_cc[k] * (1.0 - _dkc) + _lcol[k] * _dkc for k in range(3))
                    _cnf = 0.50 * _lf * abs(ca) ** 4
                    _cc = tuple(_cc[k] * (1.0 - _cnf) + (0.95, 0.72, 0.68)[k] * _cnf for k in range(3))
                    if sa < -0.5:
                        _hl = 0.18 * _lf * (-sa - 0.5) * 2.0
                        _cc = tuple(min(_cc[k] * (1.0 - _hl) + (0.98, 0.74, 0.70)[k] * _hl, 1.0) for k in range(3))
                if _anat and li in (1, 2, 3):
                    # massa labial saturada + margem molhada: cor de
                    # labio no contato, nao anel escuro de arruela
                    # nem placa palida (varB banda fina/palida lia
                    # caverna escura ao lado da haste).
                    _cc = [(0.92, 0.45, 0.44), (0.90, 0.36, 0.35),
                           (0.84, 0.32, 0.31)][li - 1]
                    # local4: paleta saturada lia placa neon na
                    # neutra e triangulo rosa na funda; macia
                    # aproxima da pele sem apagar o labio.
                    _soft4 = E("MOUTH_ANAT_LIPSOFT", 1.0) # local5; 0,7 = local4
                    if _soft4:
                        _sp4 = [(0.94, 0.60, 0.56), (0.93, 0.52, 0.49),
                                (0.89, 0.44, 0.42)][li - 1]
                        _cc = tuple(_cc[k] * (1.0 - _soft4)
                                    + _sp4[k] * _soft4 for k in range(3))
                    _cf = abs(ca) ** 4
                    _cc = tuple(_cc[k] * (1.0 - 0.75 * _cf)
                                + (0.96, 0.74, 0.68)[k] * 0.75 * _cf
                                for k in range(3))
                elif _anat and li >= 4:
                    # fundo continuo de mucosa: claro perto do
                    # contato, escurece so no fundo da bolsa.
                    _dk = ((li - 4) / 5.0) ** 1.6
                    # selo-toco: crescente rosa frontal e mucosa
                    # da bolsa (esconder lingua = identico), nao
                    # lingua; fundo aprofunda p/ ler interior.
                    _near = tuple((0.66, 0.30, 0.29)[k] * (1.0 - 0.35 * _b6)
                                  + (0.46, 0.18, 0.18)[k] * 0.35 * _b6
                                  for k in range(3))
                    _cc = tuple(_near[k] * (1.0 - _dk)
                                + (0.30, 0.07, 0.08)[k] * _dk
                                for k in range(3))
                out_c.append([_cc[0], _cc[1], _cc[2], 1.0])
            return out_v, out_c
        def _b_delta(vs, loop0, which="abre"):
            vs_a = np.asarray(vs, dtype=np.float64)
            out_a = vs_a.copy()
            for i in range(len(vs_a)):
                li = min(loop0 + i // _seg, len(_open_ry) - 1)
                a = 2.0 * math.pi * (i % _seg) / _seg
                ca, sa = math.cos(a), math.sin(a)
                prof = 1.0 - E("MOUTH_OPEN_PROF", 0.18) * abs(ca) ** 2
                if _anat and which == "haste":
                    if loop0 > 0 and i == len(vs_a) - 1:
                        out_a[i, 0] = 0.0
                        out_a[i, 1] = _cy
                        out_a[i, 2] = 0.040
                        continue
                    _rxa, _rya, _za = _anat_r[li]
                    # local4: expoente maior arredonda o canto
                    # superior (picos rosa sobre a haste na funda
                    # eram o canto superelipse dos loops externos);
                    # centro/lado intactos, selo nao abre.
                    _pa = E("MOUTH_ANAT_P", 1.2) # local5; 1,05 = local4
                    # Rodada2: RXOUT alarga so loops externos
                    # (massa cobre a borda do buraco da pele sem
                    # abrir o selo); CY/BOT recentram o alvo no
                    # eixo da haste (labio inferior pendurado).
                    _rxo = E("MOUTH_ANAT_RXOUT", 0.0015) \
                        if li <= 1 else 0.0 # local5; 0,0035 = local4
                    out_a[i, 0] = E("MOUTH_ANAT_CX", 0.003 * _b6) \
                        + math.copysign(abs(ca) ** _pa, ca) \
                        * (_rxa * _anat_s + _rxo)
                    # local4: massa externa superior recolhe
                    # (TOPOUT<1 so loops 0-2, graduado ate o loop
                    # 3 do selo) -- picos sobre a haste sem abrir
                    # o selo nem baixar o centro.
                    _topout = 1.0
                    if sa > 0 and li <= 2:
                        _topout = 1.0 - (1.0 - E("MOUTH_ANAT_TOPOUT", 0.75)) \
                            * (3 - li) / 3.0 # local5; 0,88 = local4
                    _ry_side = _rya * _topout * (E("MOUTH_ANAT_TOP", 0.97)
                                       if sa > 0
                                       else E("MOUTH_ANAT_BOT", 0.90))
                    out_a[i, 1] = _cy + E("MOUTH_ANAT_CY", 0.004) \
                        + math.copysign(abs(sa) ** _pa, sa) \
                        * _ry_side * _anat_s
                    out_a[i, 2] = _za + (0.006 * _b6 if li <= 3 else 0.003 * _b6) - (E("MOUTH_ANAT_CORNER_Z", 0.034)
                                         * abs(ca) ** 2 if li <= 4 else 0.0) # local5; 0,024 = local4
                elif _seal_on:
                    if loop0 > 0 and i == len(vs_a) - 1:
                        out_a[i, 0] = 0.0
                        out_a[i, 1] = _cy
                        _zscale = 1.0 if which == "haste" else 0.25
                        out_a[i, 2] = vs_a[i, 2] - (0.0035 + 0.006) * prof * _zscale
                        continue
                    _which = "haste" if which == "haste" else "talk"
                    ox, oy = _seal_xy(li, ca, sa, True, _which)
                    out_a[i, 0] = ox
                    out_a[i, 1] = _cy + oy
                    _zscale = 1.0 if which == "haste" else 0.25
                    if which == "haste" and li <= 3:
                        # Manga ao longo do eixo (~14 mm), nao anel de
                        # 3 mm. Loop 0 fica a frente da pele pra ler;
                        # o fundo escuro comeca no loop 3.
                        sleeve = (0.0025, -0.004, -0.009, -0.014)[li]
                        out_a[i, 2] = vs_a[i, 2] + sleeve * prof
                    else:
                        extra = (0.0035 + 0.006 * max(li - 3, 0) / 6.0) * _zscale
                        out_a[i, 2] = vs_a[i, 2] - extra * prof
                else:
                    _dn = E("MOUTH_UP_OPEN", 0.55) if sa > 0 else E("MOUTH_DN_OPEN", 0.70) # cena neutra 4: mandibula desce, labio sup. fica # 0.0.5ij rim abre no diametro haste
                    target_y = _open_ry[li] * E("MOUTH_OPEN_S", 0.82) * _dn # 0.0.5il fenda funda: +12,2% altura, rosto neutro intacto
                    _lf2 = E("LIP_FORM", 1.2)
                    _lff2 = 1.0
                    if _lf2 and li in (1, 2):
                        _lff2 = (1.0 - 0.38 * _lf2 * abs(ca) ** 3) \
                            * (1.0 - 0.15 * _lf2 if sa > 0 else 1.0 + 0.02 * _lf2)
                    rest_y = _rest_half(li, _loops[li][1]) * (1.10 if sa > 0 else 0.95) * _lff2
                    _lm2 = E("LIP_MASS", 1.0)
                    if _lm2 and li in (1, 2):
                        rest_y += _lm2 * (0.0019 if li == 1 else 0.0010) \
                            * (1.0 - abs(ca) ** 2) ** 0.7 * abs(sa)
                    out_a[i, 1] = vs_a[i, 1] + sa * max(target_y - rest_y, 0.0) * prof
                    out_a[i, 0] = vs_a[i, 0] * (1.0 + E("MOUTH_OPEN_SX", 0.5) * prof)
                    if li <= 3:
                        # Canto da boca e lamina horizontal de 17,4mm em z
                        # (sonda 2026-12-22): no aberto recua atras do selo
                        # (HF_MOUTH_CORNER_RETREAT, 0 = default identico,
                        # sugerido 0,006); repouso intacto.
                        out_a[i, 2] -= E("MOUTH_CORNER_RETREAT", 0.006) * abs(ca) ** 8
                    if li <= 2:
                        out_a[i, 2] = vs_a[i, 2] + E("MOUTH_RIM_FWD", -0.005) * prof # selo-coluna: fala nao projeta
                    else:
                        # 0.0.5ih bolsa recua atras do selo ao abrir (nao le solta no perfil)
                        # compensa a contencao de repouso: aberto igual ao de antes
                        out_a[i, 2] = vs_a[i, 2] - (_bag_rest_z + 0.0015 * _pq + 0.006 * _sc) * prof - E("MOUTH_BAG_RETREAT", 0.018) * prof * min((li - 2) / 3.0, 1.0)
            return (out_a - vs_a).astype("f4")
        def _b_targets(vs, ix, loop0):
            deltas = [_b_delta(vs, loop0, "abre")]
            if _seal_on or _anat:
                deltas.append(_b_delta(vs, loop0, "haste"))
            built = []
            _n0 = None
            if E("MOUTH_MORPH_NORMAL", 1):
                def _nrms(P):
                    P = np.asarray(P, dtype="f4"); tri = np.asarray(ix).reshape(-1, 3)
                    n = np.zeros_like(P)
                    fn = np.cross(P[tri[:, 1]] - P[tri[:, 0]], P[tri[:, 2]] - P[tri[:, 0]])
                    for k in range(3): np.add.at(n, tri[:, k], fn)
                    ln = np.linalg.norm(n, axis=1, keepdims=True)
                    return np.where(ln > 1e-9, n / np.maximum(ln, 1e-9), np.array([0, 0, 1.0], "f4"))
                _n0 = _nrms(vs)
            for d in deltas:
                t = dict(POSITION=add_acc(d, "VEC3", 5126))
                if _n0 is not None:
                    dn = (_nrms(np.asarray(vs, dtype=float) + d) - _n0).astype("f4")
                    t["NORMAL"] = add_acc(dn, "VEC3", 5126)
                built.append(t)
            if not E("SMILE_MORPH", 1):
                return built
            vs_a = np.asarray(vs, dtype=np.float64)
            sd = np.zeros_like(vs_a)
            for i in range(len(vs_a)):
                li = min(loop0 + i // _seg, len(_loops) - 1)
                if li > 3 or (loop0 > 0 and i == len(vs_a) - 1):
                    continue
                a = 2.0 * math.pi * (i % _seg) / _seg
                ca, sa = math.cos(a), math.sin(a)
                corner = abs(ca) ** 4
                sd[i, 1] += E("SMILE_CORNER_UP", 0.007) * corner
                sd[i, 0] += math.copysign(E("SMILE_CORNER_OUT", 0.0035) * corner, ca)
                if sa < -0.7:
                    sd[i, 1] -= 0.002 * (-sa)
            # Cena neutra 3: sorriso lia banda preta (sonda: some
            # escondendo a bolsa). Sorriso fecha a bolsa e os loops
            # internos em vez de abrir: fio sem banda.
            _sbc = E("SMILE_BAG_CLOSE", 1)
            if _sbc:
                for i in range(len(vs_a)):
                    li = min(loop0 + i // _seg, len(_loops) - 1)
                    if _seal_on:
                        if loop0 > 0 and i == len(vs_a) - 1:
                            continue
                        if li >= 2:
                            sd[i, 1] -= (vs_a[i, 1] - _cy) * 0.45 * _sbc
                        sd[i, 2] -= 0.002 * _sbc
                    elif li >= 1:
                        sd[i, 1] -= (vs_a[i, 1] - _cy) * 0.85 * _sbc
                        sd[i, 2] -= 0.010 * _sbc
            ts = dict(POSITION=add_acc(sd.astype("f4"), "VEC3", 5126))
            return built + [ts]
        def _b_band(specs, mat_i, loop0):
            vs, cs, ix = [], [], []
            for li_o, spec in enumerate(specs):
                v, c = _b_loop(spec, loop0 + li_o)
                vs += v; cs += c
            for r in range(len(specs) - 1):
                for k in range(_seg):
                    a = r * _seg + k; b = r * _seg + (k + 1) % _seg
                    ix += [a, b, a + _seg, b, b + _seg, a + _seg]
            oj, ow = _b_weights(vs, loop0)
            pr_b = make_prim(np.array(vs), np.array(ix), mat_i, colors=np.array(cs), flat_normal=False, jnt_arr=oj, wgt_arr=ow)
            pr_b["targets"] = _b_targets(vs, ix, loop0)
            return pr_b
        _rim_p = _b_band(_loops[:4], _lip_mat_i, 0)
        _bv, _bc, _bi = [], [], []
        for li_o, spec in enumerate(_loops[3:]):
            v, c = _b_loop(spec, 3 + li_o)
            _bv += v; _bc += c
        _nl = len(_loops) - 3
        # HF_MOUTH_BAG_FLIP inverte o winding da bolsa (runtime forca
        # CULL_BACK em rosto.boca.*: se a face frontal aponta p/ fora,
        # o interior some e a fala le a parede interna palida da pele
        # pelo buraco; default vigente ligado).
        _bag_flip = E("MOUTH_BAG_FLIP", 1)
        for r in range(_nl - 1):
            for k in range(_seg):
                a = r * _seg + k; b = r * _seg + (k + 1) % _seg
                _bi += ([a, b, a + _seg, b, b + _seg, a + _seg] if _bag_flip
                        else [a, a + _seg, b, b, a + _seg, b + _seg])
        _cap = len(_bv)
        if _seal_on:
            _lz = float(np.mean([p[2] for p in _bv[-_seg:]]))
            _bv.append([0.0, _cy, _lz - 0.010])
        else:
            _bv.append([0.0, _cy, 0.056])
        _bc.append([0.09, 0.025, 0.03, 1.0])
        _last = (_nl - 1) * _seg
        for k in range(_seg):
            _bi += ([_last + k, _last + (k + 1) % _seg, _cap] if _bag_flip
                    else [_last + k, _cap, _last + (k + 1) % _seg])
        _bj, _bw = _b_weights(_bv, 3)
        _bag_p = make_prim(np.array(_bv), np.array(_bi), _bag_mat_i, colors=np.array(_bc), flat_normal=False, jnt_arr=_bj, wgt_arr=_bw)
        _bag_p["targets"] = _b_targets(_bv, _bi, 3)
        g["meshes"][_boca_mesh_i]["primitives"] = [_rim_p, _bag_p]
        if (_seal_on or _anat) and E("SMILE_MORPH", 1):
            _tnames = ["boca_abre", "boca_haste", "sorriso"]
        elif _seal_on or _anat:
            _tnames = ["boca_abre", "boca_haste"]
        elif E("SMILE_MORPH", 1):
            _tnames = ["boca_abre", "sorriso"]
        else:
            _tnames = ["boca_abre"]
        g["meshes"][_boca_mesh_i]["extras"] = dict(targetNames=_tnames)
        if _seal_on:
            _gaps = []
            for _which in ("talk", "haste"):
                for _w in (0.0, 0.30, 0.42, 0.85, 1.0):
                    for _k in range(_seg):
                        _a = 2.0 * math.pi * _k / _seg
                        _ca, _sa = math.cos(_a), math.sin(_a)
                        _pts = []
                        for _li in range(10):
                            _xr, _yr = _seal_xy(_li, _ca, _sa, False)
                            _xo, _yo = _seal_xy(_li, _ca, _sa, True, _which)
                            _pts.append(((1 - _w) * _xr + _w * _xo, (1 - _w) * _yr + _w * _yo))
                        for _li in range(9):
                            _r0 = math.hypot(*_pts[_li])
                            _r1 = math.hypot(*_pts[_li + 1])
                            _gaps.append((_r0 - _r1, _which, _w, _li))
            _gaps.sort()
            print("SEAL radial gap min mm", round(_gaps[0][0] * 1000, 2), "which", _gaps[0][1], "w", _gaps[0][2], "loop", _gaps[0][3])
        print("Rebuilt boca.fonte cleanly: neutral slit + open shaft bag")

    # boca.anel (2026-12-23 selo-eixo): massa labial com topologia
    # propria (7 loops x 48 seg) ao redor do centro do selo
    # (-4 mm, eixo real medido na funda); repouso recolhido atras
    # da boca.fonte (neutra intacta), morph boca_haste emerge e
    # abre no raio da haste -- o mixer dirige pelo contato, e a
    # dose runtime cai com a profundidade (secao funda menor:
    # donut frontal era morph cheio alem da secao). Peso de pele
    # rasgava o anel: rigido no osso da cabeca, material proprio.
    # HF_MOUTH_RING=0 reproduz o GLB anterior byte-identico.
    if E("MOUTH_RING", 1):
        _rseg = 48
        # (r repouso, z repouso, ry aberto, z topo aberto,
        #  cor canto, cor centro) -- canto funde na pele, centro
        #  labial saturado le o selo na retirada sem donut.
        _rprof = [
            (0.0125, 0.0629, 0.0385, 0.118, (0.960, 0.800, 0.740), (0.960, 0.781, 0.721)),
            (0.0118, 0.0659, 0.0360, 0.128, (0.958, 0.765, 0.705), (0.950, 0.720, 0.660)),
            (0.0110, 0.0686, 0.0338, 0.137, (0.956, 0.746, 0.688), (0.940, 0.620, 0.570)),
            (0.0103, 0.0704, 0.0318, 0.143, (0.952, 0.731, 0.675), (0.920, 0.540, 0.500)),
            (0.0094, 0.0692, 0.0290, 0.139, (0.876, 0.616, 0.570), (0.720, 0.310, 0.290)),
            (0.0091, 0.0653, 0.0280, 0.126, (0.757, 0.546, 0.506), (0.380, 0.110, 0.110)),
            (0.0084, 0.0593, 0.0260, 0.106, (0.687, 0.521, 0.482), (0.180, 0.040, 0.040)),
        ]
        _rcx = E("MOUTH_RING_CX", -0.004 + 0.007 * _b6) # selo-toco: anel sobre o crescente (sonda esconder lingua = identico: rosa e mucosa da bolsa)
        _rv, _rc, _ri, _rd = [], [], [], []
        for _li, (_rr, _rz, _ry, _rzt, _rcol, _rcolc) in enumerate(_rprof):
            for _k in range(_rseg):
                _a = 2.0 * math.pi * _k / _rseg
                _ca, _sa = math.cos(_a), math.sin(_a)
                _rv.append([_rcx + _ca * _rr, 1.588 + _sa * _rr * 0.985, _rz])
                _cf = abs(_sa) ** 1.5
                _rc.append([_rcol[i] * (1.0 - _cf) + _rcolc[i] * _cf
                            for i in range(3)] + [1.0])
                _rys = _ry * (1.0 - 0.06 * _b6)
                _ox = _rcx + _ca * _rys * 0.936
                _oy = 1.5865 + _sa * _rys
                _oz = _rzt + 0.010 * _b6 - 0.020 * _ca * _ca
                _rd.append([_ox - _rv[-1][0], _oy - _rv[-1][1], _oz - _rz])
        for _r in range(len(_rprof) - 1):
            for _k in range(_rseg):
                _a0 = _r * _rseg + _k
                _b0 = _r * _rseg + (_k + 1) % _rseg
                _ri += [_a0, _b0, _a0 + _rseg, _b0, _b0 + _rseg, _a0 + _rseg]
        _rmat = add_mat("rosto.boca.anel", [1.0, 1.0, 1.0, 1.0],
                        rough=0.55, unlit=False)
        _rp = make_prim(np.array(_rv), np.array(_ri), _rmat,
                        colors=np.array(_rc), flat_normal=False)
        def _rnrms(P):
            P = np.asarray(P, dtype="f4")
            tri = np.asarray(_ri).reshape(-1, 3)
            n = np.zeros_like(P)
            fn = np.cross(P[tri[:, 1]] - P[tri[:, 0]],
                          P[tri[:, 2]] - P[tri[:, 0]])
            for k in range(3):
                np.add.at(n, tri[:, k], fn)
            ln = np.linalg.norm(n, axis=1, keepdims=True)
            return np.where(ln > 1e-9, n / np.maximum(ln, 1e-9),
                            np.array([0, 0, 1.0], "f4"))
        _rd_a = np.asarray(_rd, dtype="f4")
        _rp["targets"] = [dict(
            POSITION=add_acc(_rd_a, "VEC3", 5126),
            NORMAL=add_acc((_rnrms(np.asarray(_rv, dtype=float) + _rd_a)
                            - _rnrms(_rv)).astype("f4"), "VEC3", 5126))]
        g["meshes"].append(dict(name="boca.anel", primitives=[_rp],
                                extras=dict(targetNames=["boca_haste"])))
        _arm = next(n for n in g["nodes"]
                    if n.get("name") == "ArmatureHibana")
        g["nodes"].append(dict(name="boca.anel",
                               mesh=len(g["meshes"]) - 1, skin=0))
        _arm.setdefault("children", []).append(len(g["nodes"]) - 1)
        print("MOUTH_RING anel loops", len(_rprof), "seg", _rseg)

    # Retract legacy head.002 mouth/tongue/teeth/skin.lips deep behind boca.fonte so nothing pokes at rest.
    if _sc:
        for _pr in g["meshes"][HEAD]["primitives"]:
            if g["materials"][_pr["material"]].get("name") == "canal.garganta":
                _vp = acc(_pr["attributes"]["POSITION"]).astype(np.float64)
                _vp[:, 2] -= 0.006 * _sc * ss(0.055, 0.105, _vp[:, 2])
                write_acc(_pr["attributes"]["POSITION"], _vp.astype("f4"))
                print("SEAL_COL canal recua", _sc)
    for _pr in g["meshes"][HEAD]["primitives"]:
        _mn = g["materials"][_pr["material"]].get("name")
        if _mn in ("mouth", "tongue", "teeth.002", "skin.lips"):
            _vp = acc(_pr["attributes"]["POSITION"]).astype(np.float64)
            _c = np.array([0.0, 1.5905, 0.105 if _mn != "skin.lips" else 0.125])
            _tr = E("TEETH_RETRACT", 1)
            _vp = _c + (_vp - _c) * (0.55 if _mn in ("mouth", "tongue") else ((0.58 - 0.30 * _tr) if _mn == "teeth.002" else 0.35))
            _vp[:, 2] -= (0.018 + 0.006 * _sc) if _mn in ("mouth", "tongue", "skin.lips") else 0.0
            if _mn == "teeth.002":
                # Cena neutra 3: triangulo branco no topo da fala era
                # o dente legado (y 1,598-1,614) espiando sobre a
                # bolsa aberta; sonda esconder nao provava (alpha
                # com depth). Recua/abaixa atras da bolsa.
                _vp[:, 1] += 0.014 - 0.030 * _tr
                _vp[:, 2] = np.minimum(_vp[:, 2], 0.125 - 0.055 * _tr) - 0.002 * _pq - 0.006 * _sc # dente acompanha coluna
            if _mn == "tongue":
                # Cena neutra 4: lingua legada (11 mm, z 85-95 mm)
                # nao lia nada na fala (sonda esconder = identico).
                # Defaults cena neutra 4 (S1,6, -12/+12 mm, tinta
                # 0,62/0,30/0,30): le no fundo da fala sem vazar em
                # repouso/sorriso (S2,4 vazava bloco branco, rejeitada).
                _ts = E("TONGUE_S", 1.35) # selo-coluna: ponta nao espeta no perfil
                if _ts != 1.0:
                    _tc = np.array([0.0, 1.5905, 0.090])
                    _vp = _tc + (_vp - _tc) * _ts
                _tsy = E("TONGUE_SY", 0.55) # lingua achatada, sem bolha na fala
                if _tsy != 1.0:
                    _vp[:, 1] = 1.5905 + (_vp[:, 1] - 1.5905) * _tsy
                _vp[:, 1] += E("TONGUE_DY", -0.012)
                _vp[:, 2] += E("TONGUE_DZ", 0.002) - 0.002 * _pq - 0.006 * _sc # lingua acompanha coluna
                _tt = [float(v) for v in os.environ.get("TONGUE_TINT", "0.50,0.22,0.24").split(",")]
                g["materials"][_pr["material"]]["pbrMetallicRoughness"]["baseColorFactor"] = _tt + [1.0]
            write_acc(_pr["attributes"]["POSITION"], _vp.astype("f4"))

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

mv[:, 0] *= E("MINT_SX", 1.05)
mv[:, 1] = E("MINT_Y", 1.784) + mv[:, 1] * E("MINT_SY", 0.655)
mv[:, 2] = E("MINT_Z", 0.044) + mv[:, 2] * E("MINT_SZ", 0.69)

_mt = np.clip((1.62 - mv[:, 1]) / 0.36, 0.0, 1.0)
mv[:, 0] *= 1.0 - E("MINT_TAPER", 0.24) * _mt * _mt
mv[:, 2] -= E("MINT_BACK_FLAT", 0.24) * _mt * np.clip(-mv[:, 2], 0.0, None)
_fr = np.clip((mv[:, 2] - 0.08) / 0.05, 0.0, 1.0) * np.clip((mv[:, 1] - 1.66) / 0.05, 0.0, 1.0)
mv[:, 2] += E("MINT_BANG_Z", 0.030) * _fr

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

_stag = E("MINT_STAGGER", 0.085)
_fringe_trim = E("MINT_FRINGE_TRIM", 0.0015) # fonte98 franja cheia/reta; 0.003 = anterior
for r in np.unique(roots):
    m = roots == r
    if m.sum() < 40:
        continue
    c = mv[m].mean(axis=0)
    h = ((int(r) * 2654435761) % 1000) / 1000.0
    lock_lum[m] = 1.0 + E("MINT_LOCK_TONE", 2.2) * (h - 0.5) # 0.0.5hu placa tom por lock
    if c[1] > 1.66 and c[2] > 0.04:
        bw = np.clip((1.70 - mv[m, 1]) / 0.04, 0.0, 1.0)
        mv[m, 1] += _fringe_trim * h * bw * bw
        _sep = E("MINT_FRINGE_SEP", 0.15) # fonte98: funde dentes da franja sem placa; 0,35 = anterior
        mv[m, 0] += (c[0] - mv[m, 0]) * _sep * bw * bw
        mv[m, 2] += E("MINT_FRINGE_ZSEP", 0.0) * (h - 0.5) * bw
        continue
    low = np.clip((1.62 - mv[m, 1]) / 0.30, 0.0, 1.0)
    _ec = E('MINT_EAR_COVER', 0.14)
    if _ec and abs(c[0]) > 0.055 and c[1] > 1.45:
        _eg = np.exp(-0.5*((mv[m,1]-1.632)/0.055)**2)
        mv[m,0] = c[0] + (mv[m,0]-c[0])*(1.0+_ec*_eg)
        mv[m,2] = c[2] + (mv[m,2]-c[2])*(1.0+_ec*0.7*_eg)
    mv[m, 1] += _stag * h * low * low
    _lsep = E("MINT_LOCK_SEP", 0.63) # 0.0.5hu placa locks separados
    mv[m, 0] += np.sign(c[0]) * _lsep * (h - 0.3) * low
    mv[m, 2] -= E("MINT_LOCK_ZSEP", 0.10) * (h - 0.5) * low
    _lt = E("MINT_LOCK_TAPER", 0.82) # 0.0.5ib ponta lock afunila placa
    if _lt:
        mv[m, 0] = c[0] + (mv[m, 0] - c[0]) * (1.0 - _lt * low * low)
        mv[m, 2] = c[2] + (mv[m, 2] - c[2]) * (1.0 - _lt * 0.7 * low * low)


# Franja arco/mechas (2026-12-22 noite): borda inferior em arco
# (laterais sobem p/ tempora, centro fica), pontas de mecha em
# dente suave, fundo da franja curva p/ frente. Default
# rosto-arco; HF_FRINGE3=0 = anterior.
_fg3 = E("FRINGE3", 1.0) # default rosto-arco; 0 = anterior
if _fg3:
    _bw = np.clip((1.720 - mv[:, 1]) / 0.055, 0.0, 1.0) ** 2 \
        * ss(0.090, 0.130, mv[:, 2]) * ss(1.640, 1.675, mv[:, 1])
    mv[:, 1] += _fg3 * E("FRINGE3_ARC", 0.020) \
        * np.clip(np.abs(mv[:, 0]) / 0.090, 0.0, 1.0) ** 2.2 * _bw
    _bw2 = np.clip((1.705 - mv[:, 1]) / 0.040, 0.0, 1.0) ** 2 \
        * ss(0.090, 0.130, mv[:, 2]) * ss(1.640, 1.675, mv[:, 1])
    _tooth = (0.5 + 0.5 * np.cos(mv[:, 0] * 2.0 * np.pi
                                  / E("FRINGE3_PERIOD", 0.021 - 0.004 * min(_w3, 1.0) - 0.003 * _b5 - 0.0015 * _b6))) ** 2
    mv[:, 1] -= _fg3 * E("FRINGE3_TIP", 0.002) * _tooth * _bw2 # fonte98; 0,004 = anterior
    mv[:, 2] += _fg3 * E("FRINGE3_CURL_Z", 0.006 + 0.003 * min(_w3, 1.0)) * _bw
    print("FRINGE3", _fg3, "bw_max", float(_bw.max()))

# Clean anime hair vertex shading (low stripe amp so back hair reads sleek, not corduroy).
ph = 0.5 + 0.5 * np.cos(mv[:, 0] * E("MINT_STRIPE_K", 120.0) + mv[:, 2] * 30.0)
tip = np.clip((1.60 - mv[:, 1]) / 0.42, 0.0, 1.0)
ring = np.exp(-((mv[:, 1] - E("MINT_RING_Y", 1.745)) / 0.022) ** 2) * np.clip((mv[:, 2] - 0.02) / 0.08, 0.0, 1.0)
_sa = E("MINT_STRIPE_AMP", 0.55)
lum = ((1.0 - _sa * 0.5) + _sa * ph) * (1.0 + 0.14 * tip) * lock_lum + E("MINT_RING_AMP", 0.22) * ring
mvc = np.stack([lum * 0.96, lum * 0.93, lum * 1.06, np.ones(len(mv))], axis=1)

hair_mat_i = add_mat(
    "rosto.cabelo.mint",
    [E("MINT_R", 0.068), E("MINT_G", 0.055), E("MINT_B", 0.078), 1.0],
    rough=0.52, unlit=False
)
g["meshes"][HAIRF]["primitives"] = [make_prim(mv, midx, hair_mat_i, colors=mvc, flat_normal=False)]
# Drop legacy chin glare dot node head.003 so it never appears on chin in base_front.
for _n_gl in g["nodes"]:
    if _n_gl.get("name") == "head.003" and "mesh" in _n_gl:
        g["meshes"][_n_gl["mesh"]]["primitives"] = []
        del _n_gl["mesh"]
print(f"Rebuilt rosto.cabelo.mint cleanly: verts={len(mv)} x[{mv[:,0].min():.3f},{mv[:,0].max():.3f}] y[{mv[:,1].min():.3f},{mv[:,1].max():.3f}] z[{mv[:,2].min():.3f},{mv[:,2].max():.3f}]")

# ---------------------------------------------------------------------------
# FACE_SHAPE (2026-12-24 round17, GEOMETRIA PURA — zero cor/normal/blush):
# 1) Corrige assimetria X dos cilios rosto.olho.claude.lash (-4,2 mm).
# 2) Recua o domo saliente da franja (rosto.cabelo.mint zmax 198,5 -> ~183 mm,
#    folga natural sobre a testa 165,7 mm, tira aspecto viseira/capacete).
# 3) Afina a silhueta em pera da bochecha/mandibula (y 1,578..1,638, |x|>40 mm)
#    SO em X (zero avanco +Z; queixo y<=1,574, olho, nariz e boca travados
#    em 0,00 mm). HF_FACE_SHAPE=0 reproduz 9b67c83 (bdebe4be) byte-identico.
if E("FACE_SHAPE", 1.0):
    _fs_taper = E("FACE_SHAPE_JAW_TAPER", 0.17)  # ate ~15 mm por lado em |x|=94 mm
    _fs_fz_pull = E("FACE_SHAPE_FRINGE_PULL", 0.45)  # encolhe projecao alem de z=0.165
    # 1) Centraliza cilios L/R exatamente sobre olhos/sockets (x_mid=0)
    for _ep17 in g["meshes"][HEAD]["primitives"]:
        _nm17 = g["materials"][_ep17["material"]].get("name", "") if "material" in _ep17 else ""
        if _nm17 == "rosto.olho.claude.lash":
            _lp = acc(_ep17["attributes"]["POSITION"]).astype(np.float64)
            _lmid = 0.5 * (float(_lp[:, 0].min()) + float(_lp[:, 0].max()))
            if abs(_lmid) > 0.0005:
                _lp[:, 0] -= _lmid
                write_acc(_ep17["attributes"]["POSITION"], _lp.astype("f4"))
                print("FACE_SHAPE lash centered dx_mm", round(-_lmid * 1000.0, 2))
        elif _nm17 == "skin.face.003":
            _fp = acc(_ep17["attributes"]["POSITION"]).astype(np.float64)
            _fy = _fp[:, 1]
            _fx = np.abs(_fp[:, 0])
            # Banda lateral mandibula/bochecha baixa (olho >=1.638, queixo <=1.574 travados)
            _wy17 = ss(1.576, 1.598, _fy) * (1.0 - ss(1.622, 1.638, _fy))
            _wx17 = ss(0.042, 0.088, _fx)
            _wz17 = ss(0.025, 0.095, _fp[:, 2])
            _m17 = _wy17 * _wx17 * _wz17
            # Trava explicita: olho, nariz, boca, queixo 0.00 mm
            _lock17 = (_fy <= 1.575) | (_fy >= 1.638) | (_fx <= 0.040)
            _m17[_lock17] = 0.0
            _dx_max = float((_fx * _fs_taper * _m17).max() * 1000.0)
            _fp[:, 0] *= (1.0 - _fs_taper * _m17)
            write_acc(_ep17["attributes"]["POSITION"], _fp.astype("f4"))
            print("FACE_SHAPE jaw_taper verts", int((_m17 > 0.1).sum()), "max_dx_mm", round(_dx_max, 2))
    # 2) Recua viseira/domo frontal da franja (preserva largura/altura e dentes)
    for _hp17 in g["meshes"][HAIRF]["primitives"]:
        _hp = acc(_hp17["attributes"]["POSITION"]).astype(np.float64)
        _zref17 = 0.165
        _hm17 = (_hp[:, 2] > _zref17) & (_hp[:, 1] > 1.655)
        _old_zmax = float(_hp[:, 2].max() * 1000.0)
        _hp[_hm17, 2] = _zref17 + (_hp[_hm17, 2] - _zref17) * (1.0 - _fs_fz_pull)
        write_acc(_hp17["attributes"]["POSITION"], _hp.astype("f4"))
        print("FACE_SHAPE fringe_z verts", int(_hm17.sum()), "zmax_mm", round(_old_zmax, 2), "->", round(float(_hp[:, 2].max() * 1000.0), 2))

# ---------------------------------------------------------------------------
# FACE_MASS (2026-12-24, Lucas: rosto esqueletico estranho; NAO reverter o
# round17 — taper/franja ficam). Devolve massa redonda macia a bochecha/
# mandibula por campo convexo suave na fonte (geometria pura, zero cor):
# 1) arco lateral convexo y~1,597 (pico) devolvendo largura onde o taper
#    deixou a diagonal reta/concava; zero no queixo (y<=1,572), zero na
#    macas/olho (y>=1,630) — sem quadrado (pico no meio, nao no angulo) e
#    sem hamster (nao enche a macas alta).
# 2) bojo frontal da bochecha (+Z, centro |x|=52mm y=1,612) quebrando a
#    parede plana olho-boca; nariz/boca/olho travados (|x|<=28mm, y>=1,64).
# 3) borda inferior da mandibula desce 1,5mm em arco (centro travado:
#    queixo nao avanca nem desce; sem papada, pico lateral).
# Blush conforma pelo MESMO campo (senao afunda na pele nova).
# HF_FACE_MASS=0 reproduz fe251c1 (e6b7d4a8) byte-identico.
_fm_dose = E("FACE_MASS", 1.4)  # folha: 0,6 sutil, 1,0 moderado, 1,4 ganho claro sem quadrado/hamster
if _fm_dose:
    for _mp in g["meshes"][HEAD]["primitives"]:
        _mn = g["materials"][_mp["material"]].get("name", "") if "material" in _mp else ""
        if _mn not in ("skin.face.003", "rosto.blush"):
            continue
        _pp = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
        _ax = np.abs(_pp[:, 0])
        _yy = _pp[:, 1]
        _zz = _pp[:, 2]
        # 1) arco lateral convexo
        _wy = ss(1.572, 1.590, _yy) * (1.0 - ss(1.608, 1.630, _yy))
        _wx = ss(0.045, 0.075, _ax)
        _wz = ss(0.020, 0.070, _zz)
        _dx = np.sign(_pp[:, 0]) * 0.0055 * _fm_dose * _wy * _wx * _wz
        # 2) bojo frontal da bochecha
        _gy = np.exp(-((_yy - 1.612) / 0.020) ** 2)
        _gx = np.exp(-((_ax - 0.052) / 0.026) ** 2)
        _gz = ss(0.090, 0.120, _zz)
        _dz = 0.0045 * _fm_dose * _gy * _gx * _gz
        _dz[(_yy >= 1.640) | (_ax <= 0.028)] = 0.0
        # 3) arco inferior da mandibula (lateral, centro travado)
        _dy = -0.0015 * _fm_dose * np.exp(-((_yy - 1.582) / 0.010) ** 2) \
            * ss(0.040, 0.070, _ax) * ss(0.030, 0.080, _zz)
        _pp[:, 0] += _dx
        _pp[:, 1] += _dy
        _pp[:, 2] += _dz
        write_acc(_mp["attributes"]["POSITION"], _pp.astype("f4"))
        print("FACE_MASS", _mn, "dose", _fm_dose,
              "dx_max_mm", round(float(np.abs(_dx).max() * 1000.0), 2),
              "dz_max_mm", round(float(_dz.max() * 1000.0), 2),
              "dy_min_mm", round(float(_dy.min() * 1000.0), 2),
              "verts", int((np.abs(_dx) + np.abs(_dz) > 0.0005).sum()))

# ---------------------------------------------------------------------------
# FACE_OVAL_BRIDGE (2026-12-24 round20, GEOMETRIA PURA sobre 751445f):
# Preserva 100% FACE_MASS, FACE_SHAPE, WALL8_RELAX_IT=0, EYE_RECESS, PITCH,
# SEC, shaft_r (zero cor/normal/blush/PAPADA/SEAL).
# Corrige o vinco esqueletico remanescente em y=1.625 (84,8 mm entre 89,2 e
# 91,7 mm) onde FACE_MASS decaiu em y>=1.630:
#   1) Ponte lateral (+X) suave centrada em y=1.625 (skin.face.003 + conform
#      em rosto.blush pelo mesmo campo, zero cor).
#   2) Suavizacao redonda (+Z) no vale zigomatico-bucal (z < 120 mm, MUITO
#      atras do plano frontal 153-163 mm -> avanco global +Z = 0,0000 mm).
#   3) Travas 0,0000 mm: queixo (y<=1.575), olhos/testa (y>=1.642),
#      nariz/boca (|x|<=0.042).
# HF_FACE_OVAL_BRIDGE=0 reproduz 751445f (0494eed8) byte-identico.
if E("FACE_OVAL_BRIDGE", 1.0):
    _ob_lat_mm = E("FACE_OVAL_BRIDGE_LAT_MM", 5.8)
    _ob_z_mm = E("FACE_OVAL_BRIDGE_Z_MM", 4.5)
    for _mp20 in g["meshes"][HEAD]["primitives"]:
        _mn20 = g["materials"][_mp20["material"]].get("name", "") if "material" in _mp20 else ""
        if _mn20 not in ("skin.face.003", "rosto.blush"):
            continue
        _p20 = acc(_mp20["attributes"]["POSITION"]).astype(np.float64)
        _ax20 = np.abs(_p20[:, 0])
        _yy20 = _p20[:, 1]
        _zz20 = _p20[:, 2]
        _sgn20 = np.where(_p20[:, 0] >= 0.0, 1.0, -1.0)
        # 1) Ponte lateral (+X) no vale y=1.625 (zero overwrite de FACE_MASS em y~1.597)
        _gy20 = np.exp(-0.5 * ((_yy20 - 1.625) / 0.0085) ** 2)
        _wy20 = ss(1.610, 1.618, _yy20) * (1.0 - ss(1.633, 1.641, _yy20))
        _wx20 = ss(0.046, 0.080, _ax20)
        _wz20 = ss(0.020, 0.052, _zz20) * (1.0 - ss(0.095, 0.120, _zz20))
        _dx20 = (_ob_lat_mm * 0.001) * _gy20 * _wy20 * _wx20 * _wz20
        # 2) Volume redondo (+Z) na transicao zigomatica atras do plano frontal
        _gx20 = np.exp(-0.5 * ((_ax20 - 0.064) / 0.017) ** 2)
        _dz20 = (_ob_z_mm * 0.001) * _gy20 * _gx20 * _wy20 * ss(0.042, 0.052, _ax20) * _wz20
        # Travas explicitas: queixo, olhos/testa, nariz/boca = 0,0000 mm
        _lk20 = (_yy20 <= 1.575) | (_yy20 >= 1.642) | (_ax20 <= 0.042)
        _dx20[_lk20] = 0.0
        _dz20[_lk20] = 0.0
        _old_zm20 = float(_p20[:, 2].max())
        _p20[:, 0] += _sgn20 * _dx20
        _p20[:, 2] = np.minimum(_p20[:, 2] + _dz20, _old_zm20)
        _mv20 = int(((_dx20 > 1e-4) | (_dz20 > 1e-4)).sum())
        write_acc(_mp20["attributes"]["POSITION"], _p20.astype("f4"))
        print("FACE_OVAL_BRIDGE", _mn20, "verts", _mv20,
              "max_dx_mm", round(float(_dx20.max() * 1000.0), 2),
              "max_dz_mm", round(float(_dz20.max() * 1000.0), 2),
              "global_zmax_delta_mm", round(float((_p20[:, 2].max() - _old_zm20) * 1000.0), 4))


# ---------------------------------------------------------------------------
# ROUND_FACE (2026-12-24 residual cec4cdb, ordem fresca de Lucas: bochecha/
# queixo nada redondos; refs blow_novas d9988248/5edcd3fc: maca cheia
# convexa, curva continua maca->mandibula->queixo redondo com massa, sem
# diagonal reta/concava nem queixo pequeno/pontudo; adaptado ao 3D).
# GEOMETRIA PURA na fonte (silhueta = malha): campo convexo forte sobre
# FACE_MASS/OVAL_BRIDGE preservados. Medido cec4cdb: xmax 93,6mm y=1,60
# caindo p/ 82,0 em 1,58 e 38,7 em 1,57 (diagonal+queixo pequeno).
# 1) Arco lateral redondo centrado y=1,586 (preenche a queda da mandibula).
# 2) Bojo frontal da maca (+Z, |x|~55mm y~1,605) quebrando parede plana.
# 3) Almofada de queixo desce/alarga (zero avanco +Z do queixo).
# 4) Borda da franja puxada ao arco FRINGE3 (dentes rasos somem).
# Travas: olho/testa y>=1,642, boca |x|<=40mm no bojo, sem compressao
# vertical, sem hamster (pico baixo y=1,586, nao na maca alta).
# Blush conforma pelo mesmo campo lateral/frontal (zero cor).
# HF_ROUND_FACE=0 reproduz cec4cdb (260ccb17) byte-identico.
if E("ROUND_FACE", 1.0):
    _rf_lat = E("ROUND_FACE_LAT_MM", 11.0) * 0.001
    _rf_fwd = E("ROUND_FACE_FWD_MM", 6.0) * 0.001
    _cf_drop = E("ROUND_FACE_CHIN_DROP_MM", 10.0) * 0.001
    _cf_wide = E("ROUND_FACE_CHIN_WIDE_MM", 4.5) * 0.001
    _cf_pull = E("ROUND_FACE_FRINGE_PULL", 0.62)
    for _cp in g["meshes"][HEAD]["primitives"]:
        _cn = g["materials"][_cp["material"]].get("name", "") if "material" in _cp else ""
        if _cn not in ("skin.face.003", "rosto.blush"):
            continue
        _pp = acc(_cp["attributes"]["POSITION"]).astype(np.float64)
        _ax = np.abs(_pp[:, 0]); _yy = _pp[:, 1]; _zz = _pp[:, 2]
        _sgn = np.where(_pp[:, 0] >= 0.0, 1.0, -1.0)
        # 1) arco lateral redondo
        _dx = _sgn * _rf_lat * np.exp(-(((_yy - 1.586) / 0.019) ** 2)) \
            * ss(0.038, 0.078, _ax) * ss(0.015, 0.065, _zz) \
            * (1.0 - ss(1.630, 1.642, _yy))
        # 2) bojo frontal da maca (boca/centro travados)
        _dz = _rf_fwd * np.exp(-(((_ax - 0.055) / 0.027) ** 2)) \
            * np.exp(-(((_yy - 1.605) / 0.022) ** 2)) * ss(0.085, 0.120, _zz)
        _dz[(_yy >= 1.642) | (_ax <= 0.040)] = 0.0
        _dy = np.zeros(len(_pp))
        if _cn == "skin.face.003":
            # 3) almofada de queixo: desce + alarga, zero +Z
            _w = np.exp(-((_ax / 0.028) ** 2) - (((_yy - 1.556) / 0.014) ** 2)) \
                * ss(0.030, 0.065, _zz) * (1.0 - ss(1.576, 1.584, _yy)) \
                * ss(1.526, 1.540, _yy)
            _dy = -_cf_drop * _w
            _dx = _dx + _sgn * _cf_wide \
                * np.exp(-(((_ax - 0.024) / 0.012) ** 2)) \
                * np.exp(-(((_yy - 1.556) / 0.014) ** 2)) \
                * ss(0.030, 0.065, _zz) * (1.0 - ss(1.576, 1.584, _yy))
        _pp[:, 0] += _dx
        _pp[:, 1] += _dy
        _pp[:, 2] += _dz
        write_acc(_cp["attributes"]["POSITION"], _pp.astype("f4"))
        print("ROUND_FACE", _cn, "dx_max_mm", round(float(np.abs(_dx).max() * 1000.0), 2),
              "dz_max_mm", round(float(_dz.max() * 1000.0), 2),
              "dy_min_mm", round(float(_dy.min() * 1000.0), 2),
              "verts", int((np.abs(_dx) + np.abs(_dz) + np.abs(_dy) > 0.0005).sum()))
    for _hp in g["meshes"][HAIRF]["primitives"]:
        _pp = acc(_hp["attributes"]["POSITION"]).astype(np.float64)
        _ax = np.abs(_pp[:, 0])
        _arc = 1.678 + 0.020 * np.clip(_ax / 0.090, 0.0, 1.0) ** 2.2
        _m = (_pp[:, 2] > 0.100) & (_pp[:, 1] > 1.640) & (_pp[:, 1] < _arc) \
            & (_ax < 0.095)
        _lift = np.zeros(len(_pp))
        _lift[_m] = (_arc[_m] - _pp[_m, 1]) * _cf_pull \
            * ss(0.100, 0.130, _pp[_m, 2])
        _pp[:, 1] += _lift
        write_acc(_hp["attributes"]["POSITION"], _pp.astype("f4"))
        print("ROUND_FACE fringe verts", int(_m.sum()),
              "lift_max_mm", round(float(_lift.max() * 1000.0), 2))

# ---------------------------------------------------------------------------
# FACE_MID_FULL_ROUND (2026-12-24 round24, GEOMETRIA PURA sobre 381627c):
# Move o CONTORNO EXTERNO REAL do terco medio (y=1.610..1.652) para eliminar
# o formato pera/sino de 381627c (maca 90,3 mm vs papo 99,0 mm, degrau Z de
# -30 mm entre y=1.600 e y=1.616). Independente do round23 (queixo/franja/boca).
# Preserva 100% WALL8_RELAX_IT=0, EYE_RECESS, FACE_MASS, FACE_OVAL_BRIDGE,
# ROUND_FACE, PITCH, SEC, shaft_r (zero cor/normal/blush/PAPADA/SEAL).
# Travas 0,0000 mm: queixo/mandibula (y<=1.592), testa (y>=1.656), olhos,
# nariz, boca (|x|<=0.044), avanco global +Z = 0,0000 mm.
# Blush conforma pelo mesmo campo (zero cor).
# HF_FACE_MID_FULL_ROUND=0 reproduz 381627c (6e1cbbaa) byte-identico.
if E("FACE_MID_FULL_ROUND", 1.0):
    _mf_dx = E("FACE_MID_ROUND_DX_MM", 8.0) * 0.001
    _mf_dz = E("FACE_MID_ROUND_DZ_MM", 10.5) * 0.001
    for _mp24 in g["meshes"][HEAD]["primitives"]:
        _mn24 = g["materials"][_mp24["material"]].get("name", "") if "material" in _mp24 else ""
        if _mn24 not in ("skin.face.003", "rosto.blush"):
            continue
        _p24 = acc(_mp24["attributes"]["POSITION"]).astype(np.float64)
        _ax24 = np.abs(_p24[:, 0])
        _yy24 = _p24[:, 1]
        _zz24 = _p24[:, 2]
        _sgn24 = np.where(_p24[:, 0] >= 0.0, 1.0, -1.0)
        # 1) Alarga contorno externo do terco medio (maca/bochecha alta) p/ oval cheio
        _gy24 = np.exp(-0.5 * ((_yy24 - 1.628) / 0.0135) ** 2)
        _wy24 = ss(1.598, 1.612, _yy24) * (1.0 - ss(1.644, 1.656, _yy24))
        _wx24 = ss(0.046, 0.078, _ax24)
        _wz24 = ss(0.020, 0.052, _zz24) * (1.0 - ss(0.105, 0.130, _zz24))
        _dx24 = _mf_dx * _gy24 * _wy24 * _wx24 * _wz24
        # 2) Preenche o degrau de profundidade (-30 mm) na maca da bochecha (+Z atras do plano frontal)
        _gx24 = np.exp(-0.5 * ((_ax24 - 0.064) / 0.019) ** 2)
        _gy_z24 = np.exp(-0.5 * ((_yy24 - 1.622) / 0.013) ** 2)
        _dz24 = _mf_dz * _gy_z24 * _gx24 * _wy24 * ss(0.044, 0.054, _ax24) * _wz24
        _lk24 = (_yy24 <= 1.592) | (_yy24 >= 1.656) | (_ax24 <= 0.044)
        _dx24[_lk24] = 0.0
        _dz24[_lk24] = 0.0
        _old_zm24 = float(_p24[:, 2].max())
        _p24[:, 0] += _sgn24 * _dx24
        _p24[:, 2] = np.minimum(_p24[:, 2] + _dz24, _old_zm24)
        _mv24 = int(((_dx24 > 1e-4) | (_dz24 > 1e-4)).sum())
        write_acc(_mp24["attributes"]["POSITION"], _p24.astype("f4"))
        print("FACE_MID_FULL_ROUND", _mn24, "verts", _mv24,
              "max_dx_mm", round(float(_dx24.max() * 1000.0), 2),
              "max_dz_mm", round(float(_dz24.max() * 1000.0), 2),
              "global_zmax_delta_mm", round(float((_p24[:, 2].max() - _old_zm24) * 1000.0), 4))

# ---------------------------------------------------------------------------
# FACE_CHIN_FRINGE (2026-12-24 local pos-round24; round23 Helium chegou so
# relatorio, zip pendente — rota refeita aqui): queixo cheio/redondo desce
# e alarga (zero avanco +Z), domo da franja recua, borda da bolsa da boca
# recua atras do labio. Geometria pura; HF_FACE_CHIN_FRINGE=0 reproduz
# 3220777 (5c93d414) byte-identico.
if E("FACE_CHIN_FRINGE", 1.0):
    _dose25 = E("FACE_CHIN_FRINGE_DOSE", 1.0)
    for _mp25 in g["meshes"][HEAD]["primitives"]:
        _mn25 = g["materials"][_mp25["material"]].get("name", "") if "material" in _mp25 else ""
        if _mn25 == "skin.face.003":
            _p25 = acc(_mp25["attributes"]["POSITION"]).astype(np.float64)
            _ax25 = np.abs(_p25[:, 0]); _yy25 = _p25[:, 1]; _zz25 = _p25[:, 2]
            _sgn25 = np.where(_p25[:, 0] >= 0.0, 1.0, -1.0)
            _wz25 = ss(0.030, 0.065, _zz25)
            _wy25 = ss(1.524, 1.540, _yy25) * (1.0 - ss(1.576, 1.586, _yy25))
            _dy25 = -0.007 * _dose25 * np.exp(-((_ax25 / 0.034) ** 2)) \
                * np.exp(-(((_yy25 - 1.554) / 0.016) ** 2)) * _wz25 * _wy25
            _dx25 = _sgn25 * 0.009 * _dose25 \
                * np.exp(-(((_ax25 - 0.038) / 0.020) ** 2)) \
                * np.exp(-(((_yy25 - 1.566) / 0.014) ** 2)) * _wz25 * _wy25
            _p25[:, 0] += _dx25
            _p25[:, 1] += _dy25
            write_acc(_mp25["attributes"]["POSITION"], _p25.astype("f4"))
            print("FACE_CHIN_FRINGE chin dy_min_mm", round(float(_dy25.min() * 1000.0), 2),
                  "dx_max_mm", round(float(np.abs(_dx25).max() * 1000.0), 2),
                  "ymin_mm", round(float(_p25[:, 1].min() * 1000.0), 2))
    for _mesh25 in g["meshes"]:
        for _mp25 in _mesh25["primitives"]:
            _mn25 = g["materials"][_mp25["material"]].get("name", "") if "material" in _mp25 else ""
            if _mn25 != "rosto.boca.bolsa":
                continue
            _p25 = acc(_mp25["attributes"]["POSITION"]).astype(np.float64)
            _dz25 = -0.0055 * _dose25 * ss(0.095, 0.110, _p25[:, 2])
            _p25[:, 2] += _dz25
            write_acc(_mp25["attributes"]["POSITION"], _p25.astype("f4"))
            print("FACE_CHIN_FRINGE bag", _mesh25.get("name"),
                  "zmax_mm", round(float(_p25[:, 2].max() * 1000.0), 2))
    for _hp25 in g["meshes"][HAIRF]["primitives"]:
        _p25 = acc(_hp25["attributes"]["POSITION"]).astype(np.float64)
        _m25 = (_p25[:, 2] > 0.165) & (_p25[:, 1] > 1.665)
        _dz25 = np.zeros(len(_p25))
        _dz25[_m25] = -(_p25[_m25, 2] - 0.165) * 0.50 * _dose25
        _p25[:, 2] += _dz25
        write_acc(_hp25["attributes"]["POSITION"], _p25.astype("f4"))
        print("FACE_CHIN_FRINGE fringe verts", int(_m25.sum()),
              "zmax_mm", round(float(_p25[:, 2].max() * 1000.0), 2))

# ---------------------------------------------------------------------------
# FACE_ROUND_WALL_ARC (2026-12-24 local sobre 7cd6193, Lucas: Helium nao
# melhora o rosto, melhorar local): GEOMETRIA PURA na fonte. Diagnostico
# medido: largura ja ~198 mm, mas (a) parede olho-boca plana com centro/
# focinho ~26 mm a frente da bochecha (z centro 160 vs bochecha 134 mm em
# y=1624) e (b) degrau de silhueta mandibula 42->75->96 mm entre
# y=1568..1584. Rota: maca da bochecha avanca p/ frente e desce um pouco
# (massa redonda continua ate a boca, parede encurta na leitura) + arco
# mandibula-queixo alarga fechando o degrau. Travas: olho (y>=1652),
# centro nariz/boca (|x|<=26 mm no dz), queixo sem avanco +Z, teto z
# 148 mm (atras do plano nariz/testa), zero cor/normal/blush-dose (blush
# conforma pelo mesmo campo). Contato segue runtime. HF_FACE_ROUND_WALL_ARC=0
# reproduz 7cd6193 (b9abeb69) byte-identico.
if E("FACE_ROUND_WALL_ARC", 1.0):
    _dose26 = E("FACE_ROUND_WALL_DOSE", 1.0)
    for _mp26 in g["meshes"][HEAD]["primitives"]:
        _mn26 = g["materials"][_mp26["material"]].get("name", "") if "material" in _mp26 else ""
        if _mn26 not in ("skin.face.003", "rosto.blush"):
            continue
        _p26 = acc(_mp26["attributes"]["POSITION"]).astype(np.float64)
        _ax26 = np.abs(_p26[:, 0]); _yy26 = _p26[:, 1]; _zz26 = _p26[:, 2]
        _sgn26 = np.where(_p26[:, 0] >= 0.0, 1.0, -1.0)
        _wz26 = ss(0.050, 0.090, _zz26) * (1.0 - ss(0.145, 0.160, _zz26))
        _apple26 = np.exp(-0.5 * ((_yy26 - 1.618) / 0.032) ** 2) \
            * np.exp(-0.5 * ((_ax26 - 0.048) / 0.038) ** 2) \
            * ss(1.578, 1.592, _yy26) * (1.0 - ss(1.628, 1.644, _yy26)) \
            * ss(0.026, 0.040, _ax26) * _wz26
        _dz26 = 0.004 * _dose26 * _apple26
        _dy26 = -0.0015 * _dose26 * _apple26
        _arc26 = np.exp(-0.5 * ((_yy26 - 1.580) / 0.017) ** 2) \
            * np.exp(-0.5 * ((_ax26 - 0.052) / 0.030) ** 2) \
            * ss(1.548, 1.562, _yy26) * (1.0 - ss(1.596, 1.610, _yy26)) \
            * ss(0.022, 0.045, _ax26) * ss(0.020, 0.060, _zz26)
        _dx26 = 0.015 * _dose26 * _arc26
        _lk26 = (_yy26 >= 1.652)
        _dx26[_lk26] = 0.0; _dy26[_lk26] = 0.0; _dz26[_lk26] = 0.0
        _old26 = _p26.copy()
        _p26[:, 0] += _sgn26 * _dx26
        _p26[:, 1] += _dy26
        _p26[:, 2] = np.where(_dz26 > 0.0, np.minimum(_p26[:, 2] + _dz26, 0.148), _p26[:, 2])
        _mv26 = int((np.abs(_p26 - _old26).max(axis=1) > 1e-4).sum())
        write_acc(_mp26["attributes"]["POSITION"], _p26.astype("f4"))
        print("FACE_ROUND_WALL_ARC", _mn26, "verts", _mv26,
              "max_dx_mm", round(float(_dx26.max() * 1000.0), 2),
              "max_dz_mm", round(float((_p26[:, 2] - _old26[:, 2]).max() * 1000.0), 2),
              "min_dy_mm", round(float(_dy26.min() * 1000.0), 2),
              "xmax_mm", round(float(np.abs(_p26[:, 0]).max() * 1000.0), 2),
              "zmax_mm", round(float(_p26[:, 2].max() * 1000.0), 2))

# ---------------------------------------------------------------------------
# FACE_CHIN_ARC_FILL (2026-12-24 local sobre e1d8e92): GEOMETRIA PURA.
# Medido na fonte: queixo estreito (xmax 27-29 mm em y=1540-1550) vs
# bochecha 101 mm em y=1590 e degrau de silhueta 60->99 mm entre
# y=1570..1580 -- queixo pequeno/pontudo descolado do arco redondo das
# refs blow_novas (massa macia fundida). Parede: centro z~158-160 vs
# bochecha z~138-143 em y=1620-1630 (focinho ~17 mm); maca +8/+16 mm
# estreita deu vinco/hamster, entao maca LARGA e suave (+5 mm, sigma
# maior) foi REJEITADA na folha (risco branco vertical, olho
# semicerrado torto) -- default CHEEK=0, dose do queixo 1.8 (dx 28,2 mm). Travas: olho y>=1652,
# centro nariz/boca |x|<=30 mm no dz, queixo NUNCA avanca +Z (so
# alarga/desce), teto z=150 mm, zero cor/normal (blush conforma).
# Contato segue runtime. HF_FACE_CHIN_ARC=0 reproduz e1d8e92 (6199281d).
if E("FACE_CHIN_ARC", 1.0):
    _dose27 = E("FACE_CHIN_ARC_DOSE", 1.8)
    _cdose27 = E("FACE_CHIN_ARC_CHEEK", 0.0)  # maca dz rejeitada na folha (risco branco/olho), default 0
    for _mp27 in g["meshes"][HEAD]["primitives"]:
        _mn27 = g["materials"][_mp27["material"]].get("name", "") if "material" in _mp27 else ""
        if _mn27 not in ("skin.face.003", "rosto.blush"):
            continue
        _p27 = acc(_mp27["attributes"]["POSITION"]).astype(np.float64)
        _ax27 = np.abs(_p27[:, 0]); _yy27 = _p27[:, 1]; _zz27 = _p27[:, 2]
        _sgn27 = np.where(_p27[:, 0] >= 0.0, 1.0, -1.0)
        _chin27 = np.exp(-0.5 * ((_yy27 - 1.560) / 0.018) ** 2) \
            * np.exp(-0.5 * ((_ax27 - 0.038) / 0.028) ** 2) \
            * ss(1.532, 1.545, _yy27) * (1.0 - ss(1.578, 1.592, _yy27)) \
            * ss(0.015, 0.030, _ax27) * ss(0.0, 0.040, _zz27)
        _dx27 = 0.016 * _dose27 * _chin27
        _dy27 = -0.003 * _dose27 * _chin27
        _wz27 = ss(0.050, 0.090, _zz27) * (1.0 - ss(0.145, 0.160, _zz27))
        _apple27 = np.exp(-0.5 * ((_yy27 - 1.622) / 0.042) ** 2) \
            * np.exp(-0.5 * ((_ax27 - 0.052) / 0.045) ** 2) \
            * ss(1.585, 1.600, _yy27) * (1.0 - ss(1.645, 1.660, _yy27)) \
            * ss(0.030, 0.045, _ax27) * _wz27
        _dz27 = 0.005 * _cdose27 * _apple27
        _lk27 = (_yy27 >= 1.652)
        _dx27[_lk27] = 0.0; _dy27[_lk27] = 0.0; _dz27[_lk27] = 0.0
        _old27 = _p27.copy()
        _p27[:, 0] += _sgn27 * _dx27
        _p27[:, 1] += _dy27
        _p27[:, 2] = np.where(_dz27 > 0.0, np.minimum(_p27[:, 2] + _dz27, 0.150), _p27[:, 2])
        _mv27 = int((np.abs(_p27 - _old27).max(axis=1) > 1e-4).sum())
        write_acc(_mp27["attributes"]["POSITION"], _p27.astype("f4"))
        print("FACE_CHIN_ARC_FILL", _mn27, "verts", _mv27,
              "max_dx_mm", round(float(_dx27.max() * 1000.0), 2),
              "max_dz_mm", round(float((_p27[:, 2] - _old27[:, 2]).max() * 1000.0), 2),
              "min_dy_mm", round(float(_dy27.min() * 1000.0), 2),
              "xmax_mm", round(float(np.abs(_p27[:, 0]).max() * 1000.0), 2),
              "ymin_mm", round(float(_p27[:, 1].min() * 1000.0), 2))

# ---------------------------------------------------------------------------
# FACE_LOW_CHEEK (2026-12-24 local sobre 621a79b, Lucas: rosto redondo
# pelas refs, formato no bake, Helium nao melhora): GEOMETRIA PURA.
# Residual principal: parede olho-boca longa/plana. Medido: olho
# y=1635-1660, boca ~1584-1600, bochecha z~142 mm vs centro/nariz
# z~160 mm em y=1620, largura ja 98-101 mm em y=1580-1630 (alargar
# mais = quadrado). Maca ALTA dz (centro y=1622) e teto provado:
# risco branco + olho torto. Rota nova: massa da bochecha BAIXA, junto
# a boca como nas refs (bochecha cheia ate a boca), campo cortado em
# y<=1632 (abaixo do olho, sem cisalhar palpebra): dz +8 mm, dx +6 mm,
# dy +2 mm (massa sobe encurtando a leitura da parede) na dose 1; default 1.25.
# Travas: olho y>=1632 intocado, centro nariz/boca |x|<=28 mm sem dz,
# queixo sem avanco, teto z=152 mm, zero cor/normal (blush conforma).
# Contato segue runtime. HF_FACE_LOW_CHEEK=0 reproduz 621a79b
# (ca594e2b) byte-identico.
if E("FACE_LOW_CHEEK", 1.0):
    _dose28 = E("FACE_LOW_CHEEK_DOSE", 1.25)  # dose 1.25 julgada na folha (dz 10,0/dx 7,5 mm); 0.75 sutil, 1.75 bojo/perfil pesado
    for _mp28 in g["meshes"][HEAD]["primitives"]:
        _mn28 = g["materials"][_mp28["material"]].get("name", "") if "material" in _mp28 else ""
        if _mn28 not in ("skin.face.003", "rosto.blush"):
            continue
        _p28 = acc(_mp28["attributes"]["POSITION"]).astype(np.float64)
        _ax28 = np.abs(_p28[:, 0]); _yy28 = _p28[:, 1]; _zz28 = _p28[:, 2]
        _sgn28 = np.where(_p28[:, 0] >= 0.0, 1.0, -1.0)
        _wz28 = ss(0.050, 0.090, _zz28) * (1.0 - ss(0.145, 0.160, _zz28))
        _low28 = np.exp(-0.5 * ((_yy28 - 1.605) / 0.022) ** 2) \
            * np.exp(-0.5 * ((_ax28 - 0.055) / 0.040) ** 2) \
            * ss(1.572, 1.588, _yy28) * (1.0 - ss(1.616, 1.632, _yy28)) \
            * ss(0.028, 0.042, _ax28) * _wz28
        _dz28 = 0.008 * _dose28 * _low28
        _dx28 = 0.006 * _dose28 * _low28
        _dy28 = 0.002 * _dose28 * _low28
        _lk28 = (_yy28 >= 1.632)
        _dx28[_lk28] = 0.0; _dy28[_lk28] = 0.0; _dz28[_lk28] = 0.0
        _old28 = _p28.copy()
        _p28[:, 0] += _sgn28 * _dx28
        _p28[:, 1] += _dy28
        _p28[:, 2] = np.where(_dz28 > 0.0, np.minimum(_p28[:, 2] + _dz28, 0.152), _p28[:, 2])
        _mv28 = int((np.abs(_p28 - _old28).max(axis=1) > 1e-4).sum())
        write_acc(_mp28["attributes"]["POSITION"], _p28.astype("f4"))
        print("FACE_LOW_CHEEK", _mn28, "verts", _mv28,
              "max_dx_mm", round(float(_dx28.max() * 1000.0), 2),
              "max_dz_mm", round(float((_p28[:, 2] - _old28[:, 2]).max() * 1000.0), 2),
              "max_dy_mm", round(float(_dy28.max() * 1000.0), 2),
              "xmax_mm", round(float(np.abs(_p28[:, 0]).max() * 1000.0), 2))

# ---------------------------------------------------------------------------
# FACE_EYE_LOW (2026-12-25 local sobre 2d7264c, Lucas autorizou continuar
# sem parar; Helium nao melhora o rosto, frente local): GEOMETRIA PURA.
# Residual principal: parede olho-boca longa/plana. Medido na fonte:
# olho y=1635-1660, boca ~1584-1600 -> 46 mm de parede vazia sob o olho
# (quase 2x a altura do olho), refs blow_novas com massa curta/compacta,
# olho semicerrado perto da franja e da bochecha cheia. Maca/lift de
# massa e teto/sutil provado (lift dy+8/dz+5 mm na parede = folha quase
# igual, rejeitado nesta rodada); alargar = quadrado. Rota nova:
# reposicionar o complexo do olho (socket/eye/lash/brow) -9 mm, o blush
# -7 mm (bochecha corada desce ate perto da boca, como nas refs) e a
# borda da franja -8 mm com peso suave (franja segue a sobrancelha, sem
# abrir testa). Parede olho-boca 46 -> 37 mm. Olho sem escala/deformacao
# (grande/visivel/semicerrado intacto), boca/queixo/contato runtime
# intocados, queixo sem avanco, zero cor/normal/blush-dose.
# Rejeitados na folha: olho -6 sem franja (abre testa), olho -10 sem
# franja (testa grande), olho/franja -6/-5,5 (ganho menor).
# HF_FACE_EYE_LOW=0 reproduz 2d7264c (00049eef) byte-identico.
if E("FACE_EYE_LOW", 1.0):
    _dose29 = E("FACE_EYE_LOW_DOSE", 1.0)  # dose 1 julgada na folha (olho -9/franja -8/blush -7 mm)
    for _mp29 in g["meshes"][HEAD]["primitives"]:
        _mn29 = g["materials"][_mp29["material"]].get("name", "") if "material" in _mp29 else ""
        if "olho" in _mn29:
            _p29 = acc(_mp29["attributes"]["POSITION"]).astype(np.float64)
            _p29[:, 1] += -0.009 * _dose29
            write_acc(_mp29["attributes"]["POSITION"], _p29.astype("f4"))
            print("FACE_EYE_LOW", _mn29, "dy_mm", round(-9.0 * _dose29, 2),
                  "ymin_mm", round(float(_p29[:, 1].min() * 1000.0), 2),
                  "ymax_mm", round(float(_p29[:, 1].max() * 1000.0), 2))
        elif _mn29 == "rosto.blush":
            _p29 = acc(_mp29["attributes"]["POSITION"]).astype(np.float64)
            _p29[:, 1] += -0.007 * _dose29
            write_acc(_mp29["attributes"]["POSITION"], _p29.astype("f4"))
            print("FACE_EYE_LOW blush dy_mm", round(-7.0 * _dose29, 2),
                  "ymin_mm", round(float(_p29[:, 1].min() * 1000.0), 2),
                  "ymax_mm", round(float(_p29[:, 1].max() * 1000.0), 2))
    for _hp29 in g["meshes"][HAIRF]["primitives"]:
        _p29 = acc(_hp29["attributes"]["POSITION"]).astype(np.float64)
        _ax29 = np.abs(_p29[:, 0]); _yy29 = _p29[:, 1]; _zz29 = _p29[:, 2]
        _w29 = ss(0.095, 0.125, _zz29) * (1.0 - ss(1.690, 1.765, _yy29)) \
            * ss(1.615, 1.645, _yy29) * (1.0 - ss(0.088, 0.105, _ax29))
        _dy29 = -0.008 * _dose29 * _w29
        _p29[:, 1] += _dy29
        write_acc(_hp29["attributes"]["POSITION"], _p29.astype("f4"))
        print("FACE_EYE_LOW fringe verts", int((_w29 > 0.01).sum()),
              "dy_min_mm", round(float(_dy29.min() * 1000.0), 2))

# ---------------------------------------------------------------------------
# FACE_OVAL_CHIN_FRINGE (2026-12-25 local sobre f3b524a, Lucas autorizou
# continuar sem parar nomeando a ponta): GEOMETRIA PURA na fonte.
# Residual: terco inferior quadrado/caixa (largura ~204 mm em y=1590-1600
# e ~201 mm em y=1580, queixo plano largo) + franja placa retangular.
# Refs blow_novas: bochecha cheia preservada e taper oval so abaixo da
# boca ate queixo macio; franja com mechas pontudas. Rota: cantos
# mandibula/queixo recuam -20 mm/lado com peso cheio em y<=1578 e zero
# em y>=1606 (bochecha/olho/boca intocados, centro |x|<=40 mm travado),
# canto inferior sobe +8 mm (borda arredonda, centro do queixo nao sobe
# nem avanca +Z) e borda da franja ganha mechas pontudas -9 mm com
# periodo de 30 mm so na faixa da borda. Blush conforma pelo mesmo
# campo. Zero cor/normal; contato segue runtime.
# Rejeitados na folha: taper ate y=1600 -12/-18 mm (pinca a bochecha na
# altura da boca, degrau), -26 mm (queixo estreito demais/prateleira).
# HF_FACE_OVAL_CHIN_FRINGE=0 reproduz f3b524a (e6a169e4) byte-identico.
if E("FACE_OVAL_CHIN_FRINGE", 1.0):
    _dose30 = E("FACE_OVAL_CHIN_FRINGE_DOSE", 1.0)  # dose 1 julgada na folha (dx -20/dy +8/franja -9 mm)
    for _mp30 in g["meshes"][HEAD]["primitives"]:
        _mn30 = g["materials"][_mp30["material"]].get("name", "") if "material" in _mp30 else ""
        if _mn30 not in ("skin.face.003", "rosto.blush"):
            continue
        _p30 = acc(_mp30["attributes"]["POSITION"]).astype(np.float64)
        _ax30 = np.abs(_p30[:, 0]); _yy30 = _p30[:, 1]; _zz30 = _p30[:, 2]
        _sgn30 = np.where(_p30[:, 0] >= 0.0, 1.0, -1.0)
        _w30 = (1.0 - ss(1.578, 1.606, _yy30)) * ss(1.530, 1.550, _yy30) \
            * ss(0.040, 0.090, _ax30) * ss(-0.020, 0.030, _zz30)
        _dx30 = -0.020 * _dose30 * _w30
        _wc30 = (1.0 - ss(1.560, 1.584, _yy30)) * ss(1.528, 1.548, _yy30) \
            * ss(0.052, 0.095, _ax30) * ss(-0.020, 0.030, _zz30)
        _dy30 = 0.008 * _dose30 * _wc30
        _old30 = _p30.copy()
        _p30[:, 0] += _sgn30 * _dx30
        _p30[:, 1] += _dy30
        write_acc(_mp30["attributes"]["POSITION"], _p30.astype("f4"))
        print("FACE_OVAL_CHIN_FRINGE", _mn30,
              "verts", int((np.abs(_p30 - _old30).max(axis=1) > 1e-4).sum()),
              "min_dx_mm", round(float(_dx30.min() * 1000.0), 2),
              "max_dy_mm", round(float(_dy30.max() * 1000.0), 2))
    for _hp30 in g["meshes"][HAIRF]["primitives"]:
        _p30 = acc(_hp30["attributes"]["POSITION"]).astype(np.float64)
        _ax30 = np.abs(_p30[:, 0]); _yy30 = _p30[:, 1]; _zz30 = _p30[:, 2]
        _edge30 = ss(0.095, 0.125, _zz30) * (1.0 - ss(1.682, 1.720, _yy30)) \
            * ss(1.612, 1.642, _yy30) * (1.0 - ss(0.090, 0.108, _ax30))
        _strand30 = 0.5 - 0.5 * np.cos(2.0 * np.pi * _p30[:, 0] / 0.030)
        _dy30 = -0.009 * _dose30 * _edge30 * _strand30
        _p30[:, 1] += _dy30
        write_acc(_hp30["attributes"]["POSITION"], _p30.astype("f4"))
        print("FACE_OVAL_CHIN_FRINGE fringe verts", int((_edge30 > 0.01).sum()),
              "dy_min_mm", round(float(_dy30.min() * 1000.0), 2))

# ---------------------------------------------------------------------------
# FACE_CHEEK_TURN_HAIR (2026-12-25 local sobre 11b03e1, Lucas autorizou
# continuar sem parar nomeando a ponta): GEOMETRIA PURA na fonte.
# Residual: parede olho-boca plana ate a borda (z lateral 131-145 mm em
# y=1590-1640, largura ~200 mm = placa larga) + franja/mecha lateral em
# cortina dentada ao lado do rosto. Refs blow_novas: bochecha cheia no
# centro e virando pra tras na borda (volume oval), cabelo emoldurando
# junto ao rosto. Rota: borda lateral da bochecha recua -22 mm em Z e
# -5 mm em X (peso |x|55->95 mm, faixa y=1578-1678, centro/nariz/boca/
# olho intocados, queixo sem avanco) e mecha lateral afunila -12 mm pra
# dentro com ponta subindo ate +4,2 mm. Blush conforma pelo mesmo campo.
# Zero cor/normal; boca.fonte/contato runtime intocados.
# Rejeitados na folha: bochecha -14 mm (ganho menor), -30 mm + cabelo
# -18 mm (oco/degrau no 3/4), boca de repouso alargada nas prims
# mouth/skin.lips (diff 0, invisivel) e boca.fonte x1,15/y1,25 (mexe no
# selo medido: shaft_r retirada 25,3->22,8 mm, fora).
# HF_FACE_CHEEK_TURN_HAIR=0 reproduz 11b03e1 (22b0ee00) byte-identico.
if E("FACE_CHEEK_TURN_HAIR", 1.0):
    _dose31 = E("FACE_CHEEK_TURN_HAIR_DOSE", 1.0)  # dose 1 julgada (bochecha dz -22/dx -5, cabelo dx -12 mm)
    for _mp31 in g["meshes"][HEAD]["primitives"]:
        _mn31 = g["materials"][_mp31["material"]].get("name", "") if "material" in _mp31 else ""
        if _mn31 not in ("skin.face.003", "rosto.blush"):
            continue
        _p31 = acc(_mp31["attributes"]["POSITION"]).astype(np.float64)
        _ax31 = np.abs(_p31[:, 0]); _yy31 = _p31[:, 1]; _zz31 = _p31[:, 2]
        _sgn31 = np.where(_p31[:, 0] >= 0.0, 1.0, -1.0)
        _w31 = ss(0.055, 0.095, _ax31) * ss(1.578, 1.600, _yy31) \
            * (1.0 - ss(1.648, 1.678, _yy31)) * ss(0.055, 0.105, _zz31)
        _old31 = _p31.copy()
        _p31[:, 2] -= 0.022 * _dose31 * _w31
        _p31[:, 0] -= _sgn31 * 0.005 * _dose31 * _w31
        write_acc(_mp31["attributes"]["POSITION"], _p31.astype("f4"))
        print("FACE_CHEEK_TURN_HAIR", _mn31,
              "verts", int((np.abs(_p31 - _old31).max(axis=1) > 1e-4).sum()),
              "min_dz_mm", round(float((_p31[:, 2] - _old31[:, 2]).min() * 1000.0), 2),
              "xmax_mm", round(float(np.abs(_p31[:, 0]).max() * 1000.0), 2))
    for _hp31 in g["meshes"][HAIRF]["primitives"]:
        _p31 = acc(_hp31["attributes"]["POSITION"]).astype(np.float64)
        _ax31 = np.abs(_p31[:, 0]); _yy31 = _p31[:, 1]; _zz31 = _p31[:, 2]
        _sgn31 = np.where(_p31[:, 0] >= 0.0, 1.0, -1.0)
        _w31 = ss(0.088, 0.118, _ax31) * ss(1.500, 1.560, _yy31) \
            * (1.0 - ss(1.655, 1.700, _yy31)) * ss(0.030, 0.075, _zz31)
        _old31 = _p31.copy()
        _p31[:, 0] -= _sgn31 * 0.012 * _dose31 * _w31
        _p31[:, 1] += 0.0042 * _dose31 * _w31 * (1.0 - ss(1.580, 1.640, _yy31))
        write_acc(_hp31["attributes"]["POSITION"], _p31.astype("f4"))
        print("FACE_CHEEK_TURN_HAIR hair verts",
              int((np.abs(_p31 - _old31).max(axis=1) > 1e-4).sum()),
              "min_dx_mm", round(float(-np.abs(_p31[:, 0] - _old31[:, 0]).max() * 1000.0), 2))

# ---------------------------------------------------------------------------
# FACE_OVAL_DOME (2026-12-25 local sobre 3c3991f, Lucas autorizou noite
# toda sem parar; Helium nao melhora o rosto, frente local): GEOMETRIA
# PURA na fonte. Residual: rosto nao redondo frente/perfil antes/depois
# da insercao. Medido: franja/testa z=167-174 mm A FRENTE do nariz
# (160 mm) em y=1680-1740 = domo-placa vertical; bochecha mais larga
# na altura da boca (xmax 99 mm y=1580-1620) que no olho (92 mm
# y=1660) com degrau 70->98 mm entre y=1560-1580 = caixa. Refs
# blow_novas: cranio/franja oval recuando, bochecha cheia no olho/blush
# afunilando continuo ate o queixo. Rota dose 1 julgada na folha
# (varE): franja recua -24 mm em Z subindo (peso z>85 mm, y=1660-1760,
# borda da franja intocada), topo do cabelo afunila -12 mm/lado, testa
# recua -13,2 mm sob a franja (continuidade de perfil), bochecha baixa
# afunila -14 mm/lado (peso |x|62-92 mm, faixa y=1562-1645, centro
# boca/nariz intocado). Blush conforma. Olho grande/semicerrado,
# queixo sem avanco +Z, boca.fonte/contato runtime intocados, zero
# cor/normal. Rejeitados na folha: so domo (sutil), domo -32 mm
# (testa afundada/mancha clara), preencher mandibula +9 mm (quadrado),
# taper -11 mm (ganho menor que -14 mm).
# HF_FACE_OVAL_DOME=0 reproduz 3c3991f (54b6d23f) byte-identico.
if E("FACE_OVAL_DOME", 1.0):
    _dose32 = E("FACE_OVAL_DOME_DOSE", 1.0)  # dose 1 julgada (domo -24/topo -12/bochecha -14 mm)
    for _hp32 in g["meshes"][HAIRF]["primitives"]:
        _p32 = acc(_hp32["attributes"]["POSITION"]).astype(np.float64)
        _ax32 = np.abs(_p32[:, 0]); _yy32 = _p32[:, 1]; _zz32 = _p32[:, 2]
        _sgn32 = np.where(_p32[:, 0] >= 0.0, 1.0, -1.0)
        _old32 = _p32.copy()
        _p32[:, 2] -= 0.024 * _dose32 * ss(0.085, 0.130, _zz32) * ss(1.660, 1.760, _yy32)
        _p32[:, 0] -= _sgn32 * 0.012 * _dose32 * ss(0.082, 0.108, _ax32) \
            * ss(1.640, 1.720, _yy32) * ss(0.0, 0.060, _zz32)
        write_acc(_hp32["attributes"]["POSITION"], _p32.astype("f4"))
        print("FACE_OVAL_DOME hair verts",
              int((np.abs(_p32 - _old32).max(axis=1) > 1e-4).sum()),
              "min_dz_mm", round(float((_p32[:, 2] - _old32[:, 2]).min() * 1000.0), 2))
    for _mp32 in g["meshes"][HEAD]["primitives"]:
        _mn32 = g["materials"][_mp32["material"]].get("name", "") if "material" in _mp32 else ""
        if _mn32 not in ("skin.face.003", "rosto.blush"):
            continue
        _p32 = acc(_mp32["attributes"]["POSITION"]).astype(np.float64)
        _ax32 = np.abs(_p32[:, 0]); _yy32 = _p32[:, 1]; _zz32 = _p32[:, 2]
        _sgn32 = np.where(_p32[:, 0] >= 0.0, 1.0, -1.0)
        _old32 = _p32.copy()
        _p32[:, 2] -= 0.0132 * _dose32 * ss(1.685, 1.770, _yy32) * ss(0.080, 0.130, _zz32)
        _w32 = ss(0.062, 0.092, _ax32) * ss(1.562, 1.592, _yy32) \
            * (1.0 - ss(1.612, 1.645, _yy32)) * ss(0.020, 0.070, _zz32)
        _p32[:, 0] -= _sgn32 * 0.014 * _dose32 * _w32
        write_acc(_mp32["attributes"]["POSITION"], _p32.astype("f4"))
        print("FACE_OVAL_DOME", _mn32,
              "verts", int((np.abs(_p32 - _old32).max(axis=1) > 1e-4).sum()),
              "xmax_mm", round(float(np.abs(_p32[:, 0]).max() * 1000.0), 2))

# ---------------------------------------------------------------------------
# FACE_FRAME_TEMPLE (2026-12-25 local sobre 65e3cb4, Lucas autorizou
# noite toda sem parar; frente local sem Helium): GEOMETRIA PURA.
# Residual: moldura de cabelo larga na altura do olho (xmax 110 mm
# y=1620-1640 vs rosto 95 mm) e prateleira de largura 87->95 mm entre
# y=1600-1620 (bochecha alta/têmpora em degrau, rosto nao oval).
# Refs blow_novas: cabelo emoldurando junto ao rosto, silhueta oval
# continua testa->bochecha->queixo. Rota dose 1 julgada (varI):
# mecha lateral frontal entra -14 mm/lado (peso |x|88-108 mm,
# y=1560-1715, z>30 mm), bochecha alta/têmpora afunila -11 mm/lado
# (peso |x|66-90 mm, y=1605-1692) e recua -12 mm em Z na borda.
# Blush conforma; olho/boca/queixo (sem avanco) e contato runtime
# intocados, zero cor/normal. Rejeitados: so cabelo (ganho menor),
# cabelo -20 mm (mecha sobre a bochecha), taper -7 mm (menor).
# HF_FACE_FRAME_TEMPLE=0 reproduz 65e3cb4 (d7b23689) byte-identico.
if E("FACE_FRAME_TEMPLE", 1.0):
    _dose33 = E("FACE_FRAME_TEMPLE_DOSE", 1.0)  # dose 1 julgada (cabelo -14/tempora -11/z -12 mm)
    for _hp33 in g["meshes"][HAIRF]["primitives"]:
        _p33 = acc(_hp33["attributes"]["POSITION"]).astype(np.float64)
        _ax33 = np.abs(_p33[:, 0]); _yy33 = _p33[:, 1]; _zz33 = _p33[:, 2]
        _sgn33 = np.where(_p33[:, 0] >= 0.0, 1.0, -1.0)
        _w33 = ss(0.088, 0.108, _ax33) * ss(1.560, 1.610, _yy33) \
            * (1.0 - ss(1.665, 1.715, _yy33)) * ss(0.030, 0.070, _zz33)
        _old33 = _p33.copy()
        _p33[:, 0] -= _sgn33 * 0.014 * _dose33 * _w33
        write_acc(_hp33["attributes"]["POSITION"], _p33.astype("f4"))
        print("FACE_FRAME_TEMPLE hair verts",
              int((np.abs(_p33 - _old33).max(axis=1) > 1e-4).sum()))
    for _mp33 in g["meshes"][HEAD]["primitives"]:
        _mn33 = g["materials"][_mp33["material"]].get("name", "") if "material" in _mp33 else ""
        if _mn33 not in ("skin.face.003", "rosto.blush"):
            continue
        _p33 = acc(_mp33["attributes"]["POSITION"]).astype(np.float64)
        _ax33 = np.abs(_p33[:, 0]); _yy33 = _p33[:, 1]; _zz33 = _p33[:, 2]
        _sgn33 = np.where(_p33[:, 0] >= 0.0, 1.0, -1.0)
        _w33 = ss(0.066, 0.090, _ax33) * ss(1.605, 1.630, _yy33) \
            * (1.0 - ss(1.662, 1.692, _yy33)) * ss(0.020, 0.070, _zz33)
        _old33 = _p33.copy()
        _p33[:, 0] -= _sgn33 * 0.011 * _dose33 * _w33
        _p33[:, 2] -= 0.012 * _dose33 * _w33 * ss(0.075, 0.100, _ax33)
        write_acc(_mp33["attributes"]["POSITION"], _p33.astype("f4"))
        print("FACE_FRAME_TEMPLE", _mn33,
              "verts", int((np.abs(_p33 - _old33).max(axis=1) > 1e-4).sum()),
              "xmax_mm", round(float(np.abs(_p33[:, 0]).max() * 1000.0), 2))

# ---------------------------------------------------------------------------
# FACE_EYE_FRAME (2026-12-25 local sobre f52c1e9, Lucas autorizou noite
# toda sem parar; frente local): GEOMETRIA PURA. Residual: olhos
# afastados (borda externa |x|=63 mm num rosto de 89 mm) e têmpora
# exposta entre franja e mecha lateral; refs blow_novas com olho
# grande junto ao centro e mecha emoldurando a têmpora. Rota dose 1
# julgada (varP): complexo do olho entra -4 mm/lado sem escala e
# mechas laterais da franja descem -12 mm junto a têmpora (peso
# |x|65-115 mm, z>95 mm, y=1640-1740). Boca/queixo sem avanco e
# contato runtime intocados, zero cor/normal. Rejeitados na folha:
# domo extra -12 mm (sutil), bojo de bochecha +7 mm (olho aperta,
# focinho no perfil), olho -6,5 mm (vesgo na funda).
# HF_FACE_EYE_FRAME=0 reproduz f52c1e9 (3fbfc25a) byte-identico.
if E("FACE_EYE_FRAME", 1.0):
    _dose34 = E("FACE_EYE_FRAME_DOSE", 1.0)  # dose 1 julgada (olho -4/mecha -12 mm)
    for _hp34 in g["meshes"][HAIRF]["primitives"]:
        _p34 = acc(_hp34["attributes"]["POSITION"]).astype(np.float64)
        _ax34 = np.abs(_p34[:, 0]); _yy34 = _p34[:, 1]; _zz34 = _p34[:, 2]
        _w34 = ss(0.065, 0.090, _ax34) * (1.0 - ss(0.100, 0.115, _ax34)) \
            * ss(0.095, 0.125, _zz34) * ss(1.640, 1.675, _yy34) \
            * (1.0 - ss(1.700, 1.740, _yy34))
        _old34 = _p34.copy()
        _p34[:, 1] -= 0.012 * _dose34 * _w34
        write_acc(_hp34["attributes"]["POSITION"], _p34.astype("f4"))
        print("FACE_EYE_FRAME hair verts",
              int((np.abs(_p34 - _old34).max(axis=1) > 1e-4).sum()))
    for _mp34 in g["meshes"][HEAD]["primitives"]:
        _mn34 = g["materials"][_mp34["material"]].get("name", "") if "material" in _mp34 else ""
        if "olho" not in _mn34:
            continue
        _p34 = acc(_mp34["attributes"]["POSITION"]).astype(np.float64)
        _sgn34 = np.where(_p34[:, 0] >= 0.0, 1.0, -1.0)
        _p34[:, 0] -= _sgn34 * 0.004 * _dose34
        write_acc(_mp34["attributes"]["POSITION"], _p34.astype("f4"))
        print("FACE_EYE_FRAME", _mn34,
              "xmax_mm", round(float(np.abs(_p34[:, 0]).max() * 1000.0), 2))

# ---------------------------------------------------------------------------
# FACE_OVAL_PROFILE (2026-12-25 local sobre 71344ed, Lucas autorizou
# noite toda; rosto ainda nao redondo frente/perfil antes/depois da
# insercao): GEOMETRIA PURA. Medido: testa/bochecha xmax 88-89 mm com
# lados verticais, queixo xmax 55 mm em y=1540 (caixa), testa/franja
# z=165-169 mm a frente do nariz (160 mm). Refs blow_novas: oval com
# bochecha mais larga, testa/queixo afunilando e perfil em arco.
# Dose 1,2 julgada (varF): moldura cabelo -7,2 mm/lado e franja
# -14,4 mm Z; testa -9,6, mandibula -7,2 e queixo -18 mm/lado;
# testa -12 mm Z; nariz -7 mm Z; arco mandibular +6 mm Z sem avancar
# a ponta do queixo; complexo do olho escala 1,08 (sobrancelha 1,04)
# em torno do centro de cada olho. Blush conforma; boca/contato
# runtime intocados, zero cor/normal. Rejeitados: dose 1,0 (ganho
# menor), 1,45 (queixo longo/estreito), olho 1,16 + arco de franja
# (testa em M), nariz -10 + mandibula +10 Z (focinho invertido).
# HF_FACE_OVAL_PROFILE=0 reproduz 71344ed (9915721a) byte-identico.
if E("FACE_OVAL_PROFILE", 1.0):
    _dose35 = E("FACE_OVAL_PROFILE_DOSE", 1.2)  # dose 1,2 julgada (varF)
    for _hp35 in g["meshes"][HAIRF]["primitives"]:
        _p35 = acc(_hp35["attributes"]["POSITION"]).astype(np.float64)
        _ax35 = np.abs(_p35[:, 0]); _yy35 = _p35[:, 1]; _zz35 = _p35[:, 2]
        _sgn35 = np.where(_p35[:, 0] >= 0.0, 1.0, -1.0)
        _old35 = _p35.copy()
        _p35[:, 0] -= _sgn35 * 0.006 * _dose35 * ss(0.085, 0.108, _ax35) \
            * ss(1.560, 1.640, _yy35) * (1.0 - ss(1.700, 1.780, _yy35)) \
            * ss(0.0, 0.050, _zz35)
        _p35[:, 2] -= 0.012 * _dose35 * ss(1.640, 1.720, _yy35) \
            * ss(0.100, 0.150, _zz35)
        write_acc(_hp35["attributes"]["POSITION"], _p35.astype("f4"))
        print("FACE_OVAL_PROFILE hair verts",
              int((np.abs(_p35 - _old35).max(axis=1) > 1e-4).sum()))
    for _mp35 in g["meshes"][HEAD]["primitives"]:
        _mn35 = g["materials"][_mp35["material"]].get("name", "") if "material" in _mp35 else ""
        _p35 = acc(_mp35["attributes"]["POSITION"]).astype(np.float64)
        _ax35 = np.abs(_p35[:, 0]); _yy35 = _p35[:, 1]; _zz35 = _p35[:, 2]
        _sgn35 = np.where(_p35[:, 0] >= 0.0, 1.0, -1.0)
        _old35 = _p35.copy()
        if _mn35 in ("skin.face.003", "rosto.blush"):
            _fore35 = 0.008 * ss(0.065, 0.088, _ax35) \
                * ss(1.655, 1.695, _yy35) * (1.0 - ss(1.735, 1.772, _yy35))
            _jaw35 = 0.006 * ss(0.050, 0.075, _ax35) \
                * ss(1.545, 1.575, _yy35) * (1.0 - ss(1.595, 1.625, _yy35))
            _chin35 = 0.015 * ss(0.020, 0.055, _ax35) \
                * (1.0 - ss(1.548, 1.575, _yy35)) * ss(1.520, 1.540, _yy35)
            _p35[:, 0] -= _sgn35 * _dose35 * (_fore35 + _jaw35 + _chin35) \
                * ss(0.0, 0.050, _zz35)
            _p35[:, 2] -= 0.010 * _dose35 * ss(1.665, 1.720, _yy35) \
                * ss(0.090, 0.140, _zz35)
        if "olho" in _mn35:
            for _side35 in (-1.0, 1.0):
                _m35 = _sgn35 == _side35
                if not _m35.any():
                    continue
                _cx35 = np.median(_p35[_m35, 0])
                _cy35 = 1.662 if "brow" in _mn35 else 1.639
                _k35 = 1.04 if "brow" in _mn35 else 1.08
                _p35[_m35, 0] = _cx35 + (_p35[_m35, 0] - _cx35) * _k35
                _p35[_m35, 1] = _cy35 + (_p35[_m35, 1] - _cy35) * _k35
        if "nose" in _mn35:
            _p35[:, 2] -= 0.007
        if _mn35 == "skin.face.003":
            _p35[:, 2] -= 0.007 * (1.0 - ss(0.012, 0.035, _ax35)) \
                * ss(1.615, 1.640, _yy35) * (1.0 - ss(1.650, 1.675, _yy35)) \
                * ss(0.130, 0.155, _zz35)
            _p35[:, 2] += 0.006 * (1.0 - ss(0.035, 0.065, _ax35)) \
                * ss(1.525, 1.555, _yy35) * (1.0 - ss(1.575, 1.605, _yy35)) \
                * ss(0.070, 0.110, _zz35)
        if np.abs(_p35 - _old35).max() > 0:
            write_acc(_mp35["attributes"]["POSITION"], _p35.astype("f4"))
            print("FACE_OVAL_PROFILE", _mn35,
                  "verts", int((np.abs(_p35 - _old35).max(axis=1) > 1e-4).sum()),
                  "xmax_mm", round(float(np.abs(_p35[:, 0]).max() * 1000.0), 2))

# ---------------------------------------------------------------------------
# FACE_ROUND3 (2026-12-25 local sobre 3ce10fd, Lucas autorizou palavra
# fresca "continuar na ponta 3ce10fd sem parar"; varB dose 1,4 julgada
# em scratch/rosto-redondo3-2026-12-25, GLB 0a599f97): GEOMETRIA PURA,
# zero cor/normal. Medido na base abf79186: tempora xmax 89 mm em
# y1620-1660 era o ponto mais largo com lados verticais (bochecha 83),
# queixo 44 mm em y1540 achatado = caixa; testa z_c 162 mm a frente do
# nariz 153 = testa saliente no perfil. Dose 1,4: tempora -15,4 mm/lado,
# moldura cabelo -9,8, franja -14 Z, testa -16,8 Z, bochecha +4,2 mm x
# e +9,8 Z (arco vira o ponto mais largo: 84 mm em y1600), mandibula
# -5,6, queixo -11,2/lado, sublabial +7 Z sem avancar ponta do queixo,
# sobrancelha x*0,97. Blush conforma; boca/contato runtime intocados.
# Rejeitados: dose 1,0 ganho menor; franja retificada = pico central
# em M (feio); dose 1,8 hamster leve + queixo estreito.
# HF_FACE_ROUND3=0 reproduz 3ce10fd (abf79186) byte-identico.
if E("FACE_ROUND3", 1.0):
    _dose36 = E("FACE_ROUND3_DOSE", 1.4)  # dose 1,4 julgada (varB)
    for _hp36 in g["meshes"][HAIRF]["primitives"]:
        _p36 = acc(_hp36["attributes"]["POSITION"]).astype(np.float64)
        _ax36 = np.abs(_p36[:, 0]); _yy36 = _p36[:, 1]; _zz36 = _p36[:, 2]
        _sgn36 = np.where(_p36[:, 0] >= 0.0, 1.0, -1.0)
        _old36 = _p36.copy()
        _p36[:, 0] -= _sgn36 * 0.007 * _dose36 * ss(0.080, 0.102, _ax36) \
            * ss(1.600, 1.660, _yy36) * (1.0 - ss(1.710, 1.770, _yy36)) \
            * ss(0.02, 0.08, _zz36)
        _p36[:, 2] -= 0.010 * _dose36 * ss(1.635, 1.700, _yy36) \
            * ss(0.105, 0.150, _zz36)
        write_acc(_hp36["attributes"]["POSITION"], _p36.astype("f4"))
        print("FACE_ROUND3 hair verts",
              int((np.abs(_p36 - _old36).max(axis=1) > 1e-4).sum()))
    for _mp36 in g["meshes"][HEAD]["primitives"]:
        _mn36 = g["materials"][_mp36["material"]].get("name", "") if "material" in _mp36 else ""
        _p36 = acc(_mp36["attributes"]["POSITION"]).astype(np.float64)
        _ax36 = np.abs(_p36[:, 0]); _yy36 = _p36[:, 1]; _zz36 = _p36[:, 2]
        _sgn36 = np.where(_p36[:, 0] >= 0.0, 1.0, -1.0)
        _old36 = _p36.copy()
        if _mn36 in ("skin.face.003", "rosto.blush"):
            _temple36 = 0.011 * ss(0.060, 0.084, _ax36) \
                * ss(1.605, 1.645, _yy36) * (1.0 - ss(1.710, 1.755, _yy36))
            _jaw36 = 0.004 * ss(0.048, 0.072, _ax36) \
                * ss(1.555, 1.585, _yy36) * (1.0 - ss(1.595, 1.620, _yy36))
            _chin36 = 0.008 * ss(0.024, 0.050, _ax36) \
                * (1.0 - ss(1.552, 1.580, _yy36)) * ss(1.525, 1.545, _yy36)
            _p36[:, 0] -= _sgn36 * _dose36 * (_temple36 + _jaw36 + _chin36) \
                * ss(-0.01, 0.04, _zz36)
            _p36[:, 0] += _sgn36 * 0.003 * _dose36 * ss(0.058, 0.080, _ax36) \
                * ss(1.580, 1.605, _yy36) * (1.0 - ss(1.625, 1.650, _yy36)) \
                * ss(-0.01, 0.04, _zz36)
            _p36[:, 2] -= 0.012 * _dose36 * ss(1.660, 1.705, _yy36) \
                * (1.0 - ss(1.740, 1.772, _yy36)) * ss(0.085, 0.135, _zz36)
            _cheek36 = ss(0.030, 0.058, _ax36) * (1.0 - ss(0.075, 0.092, _ax36)) \
                * ss(1.575, 1.605, _yy36) * (1.0 - ss(1.632, 1.660, _yy36)) \
                * ss(0.06, 0.115, _zz36)
            _p36[:, 2] += 0.007 * _dose36 * _cheek36
            _under36 = (1.0 - ss(0.028, 0.058, _ax36)) \
                * ss(1.545, 1.565, _yy36) * (1.0 - ss(1.580, 1.600, _yy36)) \
                * ss(0.07, 0.115, _zz36)
            _p36[:, 2] += 0.005 * _dose36 * _under36
        if "olho" in _mn36 and "brow" in _mn36:
            _p36[:, 0] *= 0.97
        if np.abs(_p36 - _old36).max() > 0:
            write_acc(_mp36["attributes"]["POSITION"], _p36.astype("f4"))
            print("FACE_ROUND3", _mn36,
                  "verts", int((np.abs(_p36 - _old36).max(axis=1) > 1e-4).sum()),
                  "xmax_mm", round(float(np.abs(_p36[:, 0]).max() * 1000.0), 2))

# ---------------------------------------------------------------------------
# FACE_MIDFACE (2026-12-25 local sobre 656ec44, Lucas autorizou palavra
# fresca nomeando 656ec44; varK julgada em
# scratch/rosto-midface-2026-12-25, GLB b3725c53): GEOMETRIA PURA, zero
# cor/normal. Medido na base 50d0f2a3: parede centro/bochecha z155-162
# em y1580-1660, labios z113, queixo z133, nariz prim z153 x+-5 mm =
# focinho longo no perfil com labio/queixo 40 mm atras da parede (dose
# perfil/franja <=1,5 sutil e >=suavizar franja feia, teto provado na
# rodada rosto-perfil3). Reconstrucao da massa: parede recua 28 mm em Z
# (largura X frontal preservada, redondo de frente intacto), nariz prim
# curto/largo com massa (z153->127, x*2), sobrancelha -10 Z, olho -4 Z
# (nao avanca do nariz; olho grande/semicerrado intacto), blush
# conforma; cabelo/franja, boca e contato runtime intocados, queixo nao
# avanca. Rejeitados: F 18 mm (focinho residual), G cabelo -12 (testa
# exposta/laco preto), H testa -14+olho -8 (mancha coracao na testa),
# I testa -8 (idem), J/L locks descendo (faixa preta ondulada).
# HF_FACE_MIDFACE=0 reproduz 656ec44 (50d0f2a3) byte-identico.
if E("FACE_MIDFACE", 1.0):
    for _mp37 in g["meshes"][HEAD]["primitives"]:
        _mn37 = g["materials"][_mp37["material"]].get("name", "") if "material" in _mp37 else ""
        _p37 = acc(_mp37["attributes"]["POSITION"]).astype(np.float64)
        _ax37 = np.abs(_p37[:, 0]); _yy37 = _p37[:, 1]; _zz37 = _p37[:, 2]
        _old37 = _p37.copy()
        if _mn37 in ("skin.face.003", "rosto.blush"):
            _w37 = (1.0 - ss(0.055, 0.080, _ax37)) * ss(1.585, 1.615, _yy37) \
                * (1.0 - ss(1.650, 1.685, _yy37)) * ss(0.110, 0.145, _zz37)
            _p37[:, 2] -= 0.028 * _w37
        if "nose" in _mn37:
            _p37[:, 2] -= 0.028 * 0.95
            _p37[:, 0] *= 2.0
            _p37[:, 1] += 0.003
        if "brow" in _mn37:
            _p37[:, 2] -= 0.010
        if "olho" in _mn37 and "brow" not in _mn37:
            _p37[:, 2] -= 0.004
        if np.abs(_p37 - _old37).max() > 0:
            write_acc(_mp37["attributes"]["POSITION"], _p37.astype("f4"))
            print("FACE_MIDFACE", _mn37,
                  "verts", int((np.abs(_p37 - _old37).max(axis=1) > 1e-4).sum()),
                  "zmax_mm", round(float(_p37[:, 2].max() * 1000.0), 2))

# ---------------------------------------------------------------------------
# FACE_FRINGE_CAP (2026-12-25 local sobre c45c423, Lucas autorizou
# continuar sem parar; varD julgada em
# scratch/rosto-franja-arco-2026-12-25, GLB f3422376): cap de escalpo/
# franja assado sob os locks (rota malha43), massa de cabelo autorada
# na fonte, nao remendo de pose nem dose de lock (J/L faixa preta
# ondulada, teto provado). Medido na base 3afb90fb: locks frontais
# z155-160 com vaos entre mechas expondo a testa pele z153 em toda a
# altura (franja dentada, vao central palido); ponta da franja
# y1661-1667, sobrancelha y1657-1667, olho topo y1652. Cap de 406
# verts segue a superficie da testa (skin_z+9 mm, piso z apos
# suavizar), borda em arco y1660 centro -> y1674 laterais, x+-75,
# topo y1772, mesmo material/pesos do cabelo Mint; locks na frente
# dao o detalhe. Olho/sobrancelha/boca/contato runtime intocados.
# Rejeitados: A borda reta y1670+3 mm (vao palido residual no topo),
# B arco+5 mm (idem menor), C arco+7 mm (furos palidos na massa).
# HF_FACE_FRINGE_CAP=0 reproduz c45c423 (3afb90fb) byte-identico.
if E("FACE_FRINGE_CAP", 1.0):
    _skin38 = acc(g["meshes"][HEAD]["primitives"][0]["attributes"]["POSITION"]).astype(np.float64)
    _hairp38 = g["meshes"][HAIRF]["primitives"][0]
    _hair38 = acc(_hairp38["attributes"]["POSITION"]).astype(np.float64)
    _jnt38 = acc(_hairp38["attributes"]["JOINTS_0"])
    _wgt38 = acc(_hairp38["attributes"]["WEIGHTS_0"])

    def _skin_z38(x, y):
        _d = ((_skin38[:, 0] - x) / 0.012) ** 2 + ((_skin38[:, 1] - y) / 0.012) ** 2
        _idx = np.argsort(_d)[:40]
        _w = np.exp(-_d[_idx] * 2.0)
        return float((_skin38[_idx, 2] * _w).sum() / _w.sum())

    _xs38 = np.linspace(-0.075, 0.075, 29)
    _rows38 = 14
    _verts38 = []
    for _x38 in _xs38:
        _t38 = abs(_x38) / 0.075
        _edge38 = 1.660 + (1.674 - 1.660) * _t38 * _t38
        for _iy38 in range(_rows38):
            _f38 = _iy38 / (_rows38 - 1)
            _y38 = _edge38 + (1.772 - _edge38) * _f38
            _z38 = _skin_z38(_x38, _y38) + 0.009 * (1.0 - 0.5 * _f38)
            _verts38.append([_x38, _y38, _z38])
    _verts38 = np.array(_verts38)
    _rawz38 = _verts38[:, 2].copy()
    _V38 = _verts38.reshape(len(_xs38), _rows38, 3)
    for _ in range(3):
        _Z38 = _V38[:, :, 2].copy()
        _Z38[1:-1] = (_V38[:-2, :, 2] + 2 * _V38[1:-1, :, 2] + _V38[2:, :, 2]) / 4
        _Z38[:, 1:-1] = (_V38[:, :-2, 2] + 2 * _V38[:, 1:-1, 2] + _V38[:, 2:, 2]) / 4
        _V38[:, :, 2] = _Z38
    _verts38 = _V38.reshape(-1, 3)
    _verts38[:, 2] = np.maximum(_verts38[:, 2], _rawz38 - 0.001)
    # FACE_FRINGE_STRAND (2026-12-25 local sobre 7a9612b, Lucas autorizou
    # continuar sem parar nomeando a ponta; varD julgada em
    # scratch/rosto-mecha-borda-2026-12-25): borda do cap em pontas de
    # mecha, geometria pura, zero cor. Ponta desce amp*tip (tri^1.5,
    # periodo 24 mm) desvanecendo nas 4 primeiras linhas -- vale fica no
    # arco atual, borda nunca sobe acima dele, vao palido nao reabre;
    # crista Z +1,5 mm nas colunas de ponta desvanecendo em 6 linhas
    # separa a mecha por relevo. Rejeitados na folha Godot real dois
    # drives: A amp 4 mm (invisivel, diff 0,00%), B amp 6 sem crista
    # (ganho menor no perfil), C amp 8/periodo 20 (serrilhada/coroa).
    # HF_FACE_FRINGE_STRAND=0 reproduz 7a9612b (77a9c388) byte-identico.
    if E("FACE_FRINGE_STRAND", 1.0):
        _amp39 = E("FACE_FRINGE_STRAND_AMP", 0.006)
        _per39 = E("FACE_FRINGE_STRAND_PER", 0.024)
        _ridge39 = E("FACE_FRINGE_STRAND_RIDGE", 0.0015)
        _V39 = _verts38.reshape(len(_xs38), _rows38, 3)
        for _ix39, _x39 in enumerate(_xs38):
            _u39 = (_x39 / _per39) % 1.0
            _tip39 = (1.0 - abs(2.0 * _u39 - 1.0)) ** 1.5
            for _iy39 in range(_rows38):
                if _iy39 < 4:
                    _V39[_ix39, _iy39, 1] -= _amp39 * _tip39 * (1.0 - _iy39 / 3.0)
                if _iy39 < 6:
                    _V39[_ix39, _iy39, 2] += _ridge39 * _tip39 * (1.0 - _iy39 / 5.0)
        _verts38 = _V39.reshape(-1, 3)
        print("FACE_FRINGE_STRAND amp_mm", round(_amp39 * 1000, 1),
              "per_mm", round(_per39 * 1000, 1),
              "edge_ymin_mm", round(float(_V39[:, 0, 1].min() * 1000), 1))
    _idx38 = []
    for _ix38 in range(len(_xs38) - 1):
        for _iy38 in range(_rows38 - 1):
            _a38 = _ix38 * _rows38 + _iy38
            _b38 = (_ix38 + 1) * _rows38 + _iy38
            _idx38 += [_a38, _b38, _a38 + 1, _b38, _b38 + 1, _a38 + 1]
    _idx38 = np.array(_idx38, dtype=np.uint32)
    _nrm38 = np.zeros_like(_verts38)
    _tri38 = _verts38[_idx38.reshape(-1, 3)]
    _fn38 = np.cross(_tri38[:, 1] - _tri38[:, 0], _tri38[:, 2] - _tri38[:, 0])
    for _k38 in range(3):
        np.add.at(_nrm38, _idx38.reshape(-1, 3)[:, _k38], _fn38)
    _ln38 = np.linalg.norm(_nrm38, axis=1, keepdims=True)
    _nrm38 = _nrm38 / np.maximum(_ln38, 1e-9)
    if _nrm38[:, 2].mean() < 0:
        _nrm38 = -_nrm38
        _idx38 = _idx38.reshape(-1, 3)[:, ::-1].ravel()
    _j38 = []
    _w38 = []
    for _v38 in _verts38:
        _i38 = int(np.argmin(((_hair38 - _v38) ** 2).sum(1)))
        _j38.append(_jnt38[_i38])
        _w38.append(_wgt38[_i38])
    g["meshes"][HAIRF]["primitives"].append(dict(
        attributes=dict(
            POSITION=add_acc(_verts38.astype(np.float32), "VEC3", 5126),
            NORMAL=add_acc(_nrm38.astype(np.float32), "VEC3", 5126),
            JOINTS_0=add_acc(np.array(_j38, dtype=np.uint16), "VEC4", 5123),
            WEIGHTS_0=add_acc(np.array(_w38, dtype=np.float32), "VEC4", 5126),
            COLOR_0=add_acc(np.ones((len(_verts38), 4), dtype=np.float32), "VEC4", 5126),
        ),
        indices=add_acc(_idx38, "SCALAR", 5125),
        material=_hairp38["material"],
    ))
    print("FACE_FRINGE_CAP verts", len(_verts38),
          "z_mm", round(float(_verts38[:, 2].min() * 1000)),
          round(float(_verts38[:, 2].max() * 1000)))

# ---------------------------------------------------------------------------
# FACE_BLUSH_PINK (2026-12-25 local sobre 97a0f1c, Lucas autorizou
# continuar sem parar nomeando a ponta; varG julgada em
# scratch/rosto-residual-2026-12-25): causa do blush pontual/palido
# provada na fonte -- COLOR_0 rgb=1,1,1 no disco e o runtime
# (pose_stage_core) usa vertex_color_use_as_albedo com albedo branco
# alpha 0,5, entao o rosa do material era anulado e o blush lia
# mancha branca translucida; dose de alpha so piorava a mascara
# (varA/B/C brancas rejeitadas). Correcao na fonte: rgb do COLOR_0
# vira o rosa linear do material (0,955/0,296/0,307), alpha em
# plato largo 0,40*(1-r2)^0,45 (media 0,06->0,126, faixa sob o olho
# ate o nariz como a ref, sem mascara) e disco +2 mm em Z p/ a pele
# nao furar o plato (buracos brancos da varE). Rejeitados: D so rgb
# (pontual), E plato sem lift (furado), F faixa 0,50/rosa forte
# (mascara vermelha, teto BEAUTY7), H alpha original x1,3 (menor).
# Olho/boca/contato runtime intocados, queixo nao avanca.
# HF_FACE_BLUSH_PINK=0 reproduz 97a0f1c (05eb10c1) byte-identico.
if E("FACE_BLUSH_PINK", 1.0):
    for _mp40 in g["meshes"][HEAD]["primitives"]:
        _mn40 = g["materials"][_mp40["material"]].get("name", "") if "material" in _mp40 else ""
        if _mn40 != "rosto.blush" or "COLOR_0" not in _mp40["attributes"]:
            continue
        _p40 = acc(_mp40["attributes"]["POSITION"]).astype(np.float64)
        _c40 = acc(_mp40["attributes"]["COLOR_0"]).astype(np.float64)
        _cx40 = (_p40[:, 0].min() + _p40[:, 0].max()) / 2
        _rx40 = (_p40[:, 0].max() - _p40[:, 0].min()) / 2
        _cy40 = (_p40[:, 1].min() + _p40[:, 1].max()) / 2
        _ry40 = (_p40[:, 1].max() - _p40[:, 1].min()) / 2
        _r240 = np.clip(((_p40[:, 0] - _cx40) / _rx40) ** 2
                        + ((_p40[:, 1] - _cy40) / _ry40) ** 2, 0, 1)
        _c40[:, :3] = (0.955, 0.296, 0.307)
        _c40[:, 3] = E("FACE_BLUSH_ALPHA", 0.40) * (1.0 - _r240) ** 0.45
        _p40[:, 2] += E("FACE_BLUSH_ZLIFT", 0.002)
        write_acc(_mp40["attributes"]["POSITION"], _p40.astype("f4"))
        write_acc(_mp40["attributes"]["COLOR_0"], _c40.astype("f4"))
        print("FACE_BLUSH_PINK", _mn40, "alpha_max", round(float(_c40[:, 3].max()), 3),
              "alpha_mean", round(float(_c40[:, 3].mean()), 3))


# FACE_EYE_R25 (2026-12-25 local sobre 03fda2f, Lucas autorizou
# continuar nomeando a ponta; SOMENTE o olho da Round25 do Gemini
# sobre 97a0f1c, sem boca e sem blush da R25 -- blush ja resolvido
# local em FACE_BLUSH_PINK, boca R25 fora desta rodada): olho
# neutro redondo/aberto vs ref semicerrada. Bake parcial de
# palpebra_semicerrada (default 0,36) em socket/eye/lash,
# escalando o target por (1-w): pos+dp invariante, posicao fechada
# de contato preservada. Geometria pura, zero cor/normal/material.
# Boca.fonte/lips, rosto.blush/COLOR_0, contato runtime e queixo
# intocados. HF_FACE_EYE_R25=0 reproduz 03fda2f (caf392b9)
# byte-identico; dose via HF_FACE_EYE_R25_W.
if E("FACE_EYE_R25", 1.0):
    _eye41_w = E("FACE_EYE_R25_W", 0.36)
    def _eye41_read(ai):
        a = g["accessors"][ai]
        bv = g["bufferViews"][a["bufferView"]]
        off = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        return np.frombuffer(buf, dtype=np.float32, count=a["count"] * 3, offset=off).reshape(-1, 3).copy()
    def _eye41_write(ai, arr):
        a = g["accessors"][ai]
        bv = g["bufferViews"][a["bufferView"]]
        off = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        arr32 = np.ascontiguousarray(arr, dtype=np.float32)
        buf[off:off + arr32.nbytes] = arr32.tobytes()
        a["min"] = [float(v) for v in arr32.min(axis=0)]
        a["max"] = [float(v) for v in arr32.max(axis=0)]
    _eye41_mats = {"rosto.olho.claude.socket", "rosto.olho.claude.eye", "rosto.olho.claude.lash"}
    _m41 = g["meshes"][HEAD]
    _tn41 = _m41.get("extras", {}).get("targetNames", [])
    _ti41 = _tn41.index("palpebra_semicerrada") if "palpebra_semicerrada" in _tn41 else -1
    _stats41 = []
    if _eye41_w > 0.0 and _ti41 >= 0:
        for _pr41 in _m41["primitives"]:
            _mn41 = g["materials"][_pr41["material"]].get("name", "") if "material" in _pr41 else ""
            if _mn41 not in _eye41_mats:
                continue
            if "targets" not in _pr41 or _ti41 >= len(_pr41["targets"]) or "POSITION" not in _pr41["targets"][_ti41]:
                continue
            _pos41 = _eye41_read(_pr41["attributes"]["POSITION"])
            _dp41 = _eye41_read(_pr41["targets"][_ti41]["POSITION"])
            _h041 = float((_pos41[:, 1].max() - _pos41[:, 1].min()) * 1000.0)
            _shift41 = _eye41_w * _dp41
            _pos241 = _pos41 + _shift41
            _eye41_write(_pr41["attributes"]["POSITION"], _pos241)
            _eye41_write(_pr41["targets"][_ti41]["POSITION"], _dp41 - _shift41)
            _h141 = float((_pos241[:, 1].max() - _pos241[:, 1].min()) * 1000.0)
            _stats41.append((_mn41.split(".")[-1], round(_h041, 2), round(_h141, 2),
                             round(float(_shift41[:, 1].min() * 1000.0), 2)))
    print("FACE_EYE_R25 w=", _eye41_w, "eye=", _stats41)

# ---------------------------------------------------------------------------
# FACE_CHEEK_CHIN (2026-12-25 local sobre 32eef6c, Lucas: rosto
# quebrado, foco BOCHECHA+QUEIXO+MACA sem hamster): GEOMETRIA PURA
# na fonte, zero cor/normal, zero +Z na maca (teto provado: risco
# branco/olho torto/focinho). Medido na base fa0ab261: xmax por
# faixa y1540=36 y1560=59 y1580=77 y1600=84 y1620=80 y1640=75 mm,
# mas a folha le parede plana + terco inferior retangular palido
# (boca y1584-1606, queixo y1532 fundo chato z133) e maca sem arco
# continuo ate a mandibula. Reconstrucao do arco LATERAL: maca
# +7 mm/lado em X (sino y1620, |x|40-75, sem avancar Z), bochecha
# baixa +3,5 mm (y1585) fundindo na mandibula, canto mandibular
# -6 mm, cantos do queixo sobem 9 mm e ponta do queixo sobe 5 mm
# (encurta o retangulo, centro sem +Z; terco inferior recua 6 Z).
# Nariz prim (y1633-1651, altura do olho, z120-127 atras da parede
# z130 = invisivel) desce 22 mm/projeta +8 Z; disco do blush desce
# 12 mm/sai 6/achata Y x0,78 e conforma pelo arco (geometria do
# disco; alpha do COLOR_0 so suaviza a borda do detalhe de
# superficie (0,34*(1-r2)^1,2), forma e geometria). Olho/boca/contato
# intocados; bochecha de contato segue runtime, nao congelada.
# HF_FACE_CHEEK_CHIN=0 reproduz 32eef6c (fa0ab261) byte-identico;
# doses via HF_FACE_CHEEK_CHIN_DOSE (arco) e _LOWER (queixo/nariz).
if E("FACE_CHEEK_CHIN", 1.0):
    _dose42 = E("FACE_CHEEK_CHIN_DOSE", 1.0)
    _low42 = E("FACE_CHEEK_CHIN_LOWER", 1.0)
    for _mp42 in g["meshes"][HEAD]["primitives"]:
        _mn42 = g["materials"][_mp42["material"]].get("name", "") if "material" in _mp42 else ""
        if _mn42 not in ("skin.face.003", "rosto.blush") and "nose" not in _mn42:
            continue
        _p42 = acc(_mp42["attributes"]["POSITION"]).astype(np.float64)
        _old42 = _p42.copy()
        _ax42 = np.abs(_p42[:, 0]); _yy42 = _p42[:, 1]; _zz42 = _p42[:, 2]
        _sgn42 = np.where(_p42[:, 0] >= 0.0, 1.0, -1.0)
        if "nose" in _mn42:
            _p42[:, 1] -= 0.022 * _low42
            _p42[:, 2] += 0.008 * _low42
            _p42[:, 0] *= 1.0 + 0.25 * _low42
        else:
            # arco lateral maca->bochecha baixa (X puro, zero +Z)
            _apple42 = np.exp(-((_yy42 - 1.620) / 0.026) ** 2)
            _lowc42 = np.exp(-((_yy42 - 1.585) / 0.024) ** 2)
            _arc42 = (0.007 * _apple42 + 0.0035 * _lowc42) \
                * ss(0.040, 0.075, _ax42) * ss(-0.01, 0.05, _zz42)
            _p42[:, 0] += _sgn42 * _dose42 * _arc42
            if _mn42 == "rosto.blush":
                _cy42 = (_old42[:, 1].min() + _old42[:, 1].max()) / 2
                _p42[:, 1] = _cy42 + (_old42[:, 1] - _cy42) * (1.0 - 0.22 * _low42) - 0.012 * _low42
                _p42[:, 0] += _sgn42 * 0.006 * _low42
                if "COLOR_0" in _mp42["attributes"]:
                    _c42 = acc(_mp42["attributes"]["COLOR_0"]).astype(np.float64)
                    _cx42 = (_old42[:, 0].min() + _old42[:, 0].max()) / 2
                    _rx42 = (_old42[:, 0].max() - _old42[:, 0].min()) / 2
                    _ry42 = (_old42[:, 1].max() - _old42[:, 1].min()) / 2
                    _r242 = np.clip(((_old42[:, 0] - _cx42) / _rx42) ** 2
                                    + ((_old42[:, 1] - _cy42) / _ry42) ** 2, 0, 1)
                    _c42[:, 3] = 0.34 * (1.0 - _r242) ** 1.2
                    write_acc(_mp42["attributes"]["COLOR_0"], _c42.astype("f4"))
            else:
                _jaw42 = ss(0.035, 0.065, _ax42) * ss(1.535, 1.560, _yy42) \
                    * (1.0 - ss(1.580, 1.605, _yy42)) * ss(0.02, 0.07, _zz42)
                _p42[:, 0] -= _sgn42 * 0.006 * _low42 * _jaw42
                _lift42 = ss(0.018, 0.045, _ax42) * (1.0 - ss(1.545, 1.575, _yy42)) \
                    * ss(0.02, 0.07, _zz42)
                _p42[:, 1] += 0.009 * _low42 * _lift42
                _tip42 = (1.0 - ss(0.020, 0.042, _ax42)) \
                    * (1.0 - ss(1.540, 1.562, _yy42)) * ss(0.04, 0.09, _zz42)
                _p42[:, 1] += 0.005 * _low42 * _tip42
                _rec42 = (1.0 - ss(1.565, 1.590, _yy42)) * ss(1.530, 1.548, _yy42) \
                    * ss(0.09, 0.125, _zz42)
                _p42[:, 2] -= 0.006 * _low42 * _rec42
        if np.abs(_p42 - _old42).max() > 0:
            write_acc(_mp42["attributes"]["POSITION"], _p42.astype("f4"))
            print("FACE_CHEEK_CHIN", _mn42, "dose", _dose42, "lower", _low42,
                  "verts", int((np.abs(_p42 - _old42).max(axis=1) > 1e-4).sum()),
                  "xmax_mm", round(float(np.abs(_p42[:, 0]).max() * 1000), 1),
                  "y_mm", round(float(_p42[:, 1].min() * 1000), 1), round(float(_p42[:, 1].max() * 1000), 1))

# ---------------------------------------------------------------------------
# FACE_CHIN_MOUTH (2026-12-25 local sobre a26b401, Lucas: rosto
# quebrado -- queixo/boca/franja/disco): GEOMETRIA PURA na fonte,
# zero cor/normal. Medido em 573544b6: parede da mandibula larga e
# reta (xmax y1590=78 y1575=58 y1560=42 mm, frente z125-132 plana =
# placa palida quadrada sob a boca), boca.fonte 52x14 mm le linha
# rosa fina, borda da franja mint reta y1655-1663 sobre a
# sobrancelha (capacete). Tres frentes com dose propria p/ julgar
# uma por vez na folha:
#  CHIN: parede mandibular abaixo de y1585 entra 8 mm (|x|>35, boca
#   intocada) + fundo do queixo sobe 8 mm centro/14 mm cantos e
#   recua 4 Z (queixo NUNCA avanca) = oval fundido, sem taper da
#   bochecha (xmax 90 em y1605 fica).
#  MOUTH: boca.fonte alarga x1,14, altura x1,55 em torno de y1586,
#   labio projeta +5 Z no centro; pos+dp INVARIANTE em todos os
#   targets (boca_abre/boca_haste/sorriso) = posicao inserida/selo
#   identicos, so o repouso ganha massa labial legivel. Nao e o
#   SX/SY do round25 (aquele moveu pos sem dp e quebrou o selo).
#  FRINGE: borda frontal do cap mint desce 7 mm + pontas de mecha
#   5 mm (periodo 36 mm) desvanecendo p/ cima -- testa/capacete
#   encurta sem dose de lock (teto: faixa preta ondulada).
# Contato (selo/bochecha/lingua/garganta) segue runtime, nao
# congelado; olho semicerrado/blush rosa intocados.
# HF_FACE_CHIN_MOUTH=0 reproduz a26b401 (573544b6) byte-identico;
# doses HF_FACE_CHIN_MOUTH_CHIN/_MOUTH/_FRINGE.
# JULGAMENTO folha Godot real (2026-12-25): entra SO a FRANJA
# dose 1,8 (borda desce 12,6 mm + pontas 9 mm, testa/capacete
# encurta frente/perfil/3-4/funda/retirada, olho intacto,
# medidas intactas, diff>12 neutra frente 1,89%). CHIN solo
# limpo mas ganho menor (0,71%) -- fica dose 0, proxima rodada.
# MOUTH rejeitada: boca repouso vira mancha rosa maior, perfil
# labio saliente, shaft_r funda 28,9->27,9 mm e lateral
# 0,05->0,16 (mexe no drive) -- dose 0, nao repetir assim.
# QUEIXO (2026-12-25, sobre e77f4e4, Lucas autorizou a ponta):
# CHIN dose 1,8 entra -- parede mandibular entra 14,4 mm, fundo
# do queixo sobe 14,4 centro/25,2 cantos, recua 7,2 Z (nunca
# avanca); placa palida retangular vira oval curto fundido
# frente/3-4, diff>12 neutra frente 1,14% perfil 1,67% funda
# frente 2,33% retirada 1,42% opening 0,00%, medidas intactas.
# Dose 1,0 sutil (0,71%); dose 2,6 rejeitada: queixo pontudo/
# pequeno, mandibula some no 3-4 (perto do taper esqueletico).
# HF_FACE_CHIN_MOUTH_CHIN=0 reproduz e77f4e4 (aade4689).
if E("FACE_CHIN_MOUTH", 1.0):
    _chin43 = E("FACE_CHIN_MOUTH_CHIN", 1.8)
    _mouth43 = E("FACE_CHIN_MOUTH_MOUTH", 0.0)
    _fringe43 = E("FACE_CHIN_MOUTH_FRINGE", 1.8)
    if _chin43:
        for _mp43 in g["meshes"][HEAD]["primitives"]:
            _mn43 = g["materials"][_mp43["material"]].get("name", "") if "material" in _mp43 else ""
            if _mn43 not in ("skin.face.003", "skin.face.004"):
                continue
            _p43 = acc(_mp43["attributes"]["POSITION"]).astype(np.float64)
            _old43 = _p43.copy()
            _ax43 = np.abs(_p43[:, 0]); _yy43 = _p43[:, 1]; _zz43 = _p43[:, 2]
            _sgn43 = np.where(_p43[:, 0] >= 0.0, 1.0, -1.0)
            if _mn43 == "skin.face.003":
                _front43 = ss(0.03, 0.09, _zz43)
                _narrow43 = (1.0 - ss(1.585, 1.610, _yy43)) \
                    * ss(0.035, 0.060, _ax43) * _front43
                _p43[:, 0] -= _sgn43 * 0.008 * _chin43 * _narrow43
                _liftw43 = (1.0 - ss(1.555, 1.580, _yy43)) * _front43
                _p43[:, 1] += _chin43 * (0.008 + 0.006 * ss(0.020, 0.055, _ax43)) * _liftw43
                _p43[:, 2] -= 0.004 * _chin43 * _liftw43 * (1.0 - ss(0.020, 0.050, _ax43))
            else:
                _w43 = 1.0 - ss(1.530, 1.550, _yy43)
                _p43[:, 1] += 0.006 * _chin43 * _w43
                _p43[:, 0] *= 1.0 - 0.05 * _chin43 * _w43
            if np.abs(_p43 - _old43).max() > 0:
                write_acc(_mp43["attributes"]["POSITION"], _p43.astype("f4"))
                print("FACE_CHIN_MOUTH chin", _mn43, "dose", _chin43,
                      "verts", int((np.abs(_p43 - _old43).max(axis=1) > 1e-4).sum()),
                      "xmax_mm", round(float(np.abs(_p43[:, 0]).max() * 1000), 1),
                      "ymin_mm", round(float(_p43[:, 1].min() * 1000), 1))
    if _mouth43:
        for _mesh43 in g["meshes"]:
            if _mesh43.get("name") not in ("boca.fonte", "Plane.011"):
                continue
            for _mp43 in _mesh43["primitives"]:
                _mn43 = g["materials"][_mp43["material"]].get("name", "") if "material" in _mp43 else ""
                if _mn43 != "skin.lips":
                    continue
                _p43 = acc(_mp43["attributes"]["POSITION"]).astype(np.float64)
                _old43 = _p43.copy()
                _cy43 = 1.586
                _p43[:, 0] = _old43[:, 0] * (1.0 + 0.14 * _mouth43)
                _p43[:, 1] = _cy43 + (_old43[:, 1] - _cy43) * (1.0 + 0.55 * _mouth43)
                _p43[:, 2] = _old43[:, 2] + 0.005 * _mouth43 \
                    * np.exp(-((_old43[:, 0]) / 0.020) ** 2) * ss(0.09, 0.125, _old43[:, 2])
                _shift43 = _p43 - _old43
                write_acc(_mp43["attributes"]["POSITION"], _p43.astype("f4"))
                for _tg43 in _mp43.get("targets", []):
                    if "POSITION" in _tg43:
                        _dp43 = acc(_tg43["POSITION"]).astype(np.float64)
                        write_acc(_tg43["POSITION"], (_dp43 - _shift43).astype("f4"))
                print("FACE_CHIN_MOUTH mouth", _mesh43.get("name"), "dose", _mouth43,
                      "w_mm", round(float((_p43[:, 0].max() - _p43[:, 0].min()) * 1000), 1),
                      "h_mm", round(float((_p43[:, 1].max() - _p43[:, 1].min()) * 1000), 1),
                      "zmax_mm", round(float(_p43[:, 2].max() * 1000), 1))
    if _fringe43:
        for _mesh43 in g["meshes"]:
            for _mp43 in _mesh43["primitives"]:
                _mn43 = g["materials"][_mp43["material"]].get("name", "") if "material" in _mp43 else ""
                if _mn43 != "rosto.cabelo.mint":
                    continue
                _p43 = acc(_mp43["attributes"]["POSITION"]).astype(np.float64)
                _old43 = _p43.copy()
                _w43 = (1.0 - ss(1.660, 1.695, _old43[:, 1])) \
                    * ss(0.10, 0.135, _old43[:, 2])
                _tip43 = (0.5 + 0.5 * np.cos(2.0 * np.pi * _old43[:, 0] / 0.036)) ** 1.5
                _p43[:, 1] -= _fringe43 * (0.007 + 0.005 * _tip43) * _w43
                _p43[:, 2] += _fringe43 * 0.002 * _tip43 * _w43
                if np.abs(_p43 - _old43).max() > 0:
                    write_acc(_mp43["attributes"]["POSITION"], _p43.astype("f4"))
                    print("FACE_CHIN_MOUTH fringe dose", _fringe43,
                          "verts", int((np.abs(_p43 - _old43).max(axis=1) > 1e-4).sum()),
                          "ymin_mm", round(float(_p43[:, 1].min() * 1000), 1))

# ---------------------------------------------------------------------------
# FACE_SIDE_FRAME (2026-12-25 local sobre 6393a06, Lucas autorizou
# continuar sem parar; folha em scratch/rosto-boca-disco-2026-12-25):
# defeitos da folha inteira: franja capacete sem moldura lateral --
# na ref o cabelo emoldura a bochecha ate a mandibula, no jogo a
# parede larga/palida fica exposta e o cabelo lateral cai atras do
# ombro; boca repouso rosa/pequena, disco/lasca marrom na funda,
# parede olho-boca plana. Massa de cabelo autorada na fonte (mesma
# familia do cap de franja aceito, nao dose de lock nem remendo de
# pose): painel lateral por lado seguindo a superficie da pele
# (skin_z+9 mm), borda interna em ponta de mecha descendo ao lado
# da bochecha, pontas periodicas na borda inferior, topo fundido
# na massa da franja. Olho (xmax 61 mm) fora do painel (xin>=62),
# boca/blush central/contato runtime intocados.
# HF_FACE_SIDE_FRAME=0 reproduz 6393a06 (43185ab5) byte-identico;
# doses _LEN (comprimento da ponta), _XIN/_XOUT (mm), _ZLIFT.
# JULGAMENTO folha Godot real dois drives: A painel atras da
# bochecha (ZLIFT 0) sutil 0,52% neutra frente; B LEN 1,4 barra
# preta ate a mandibula; C XIN 66 sutil; E ZLIFT 0,04 lascas
# pretas furando a bochecha na funda -- rejeitadas. Entra D:
# LEN 1,2 + ZLIFT 0,025 (ponta y1530, zmax 130) -- mecha lateral
# emoldura bochecha/mandibula frente/3-4/funda/retirada sem
# lasca, olho/boca intactos, diff>12 neutra frente 0,80%,
# perfil 0,46%, 3/4 0,96%, funda frente 0,34%, opening 0,00%,
# medidas intactas. GLB e442fafb.
if E("FACE_SIDE_FRAME", 1.0):
    _len44 = E("FACE_SIDE_FRAME_LEN", 1.2)
    _xin44 = E("FACE_SIDE_FRAME_XIN", 62.0) / 1000.0
    _xout44 = E("FACE_SIDE_FRAME_XOUT", 94.0) / 1000.0
    _skin44 = acc(g["meshes"][HEAD]["primitives"][0]["attributes"]["POSITION"]).astype(np.float64)
    _skin44 = _skin44[_skin44[:, 2] > 0.02]
    _hairp44 = g["meshes"][HAIRF]["primitives"][0]
    _hair44 = acc(_hairp44["attributes"]["POSITION"]).astype(np.float64)
    _jnt44 = acc(_hairp44["attributes"]["JOINTS_0"])
    _wgt44 = acc(_hairp44["attributes"]["WEIGHTS_0"])

    def _skin_z44(x, y):
        _d = ((_skin44[:, 0] - x) / 0.012) ** 2 + ((_skin44[:, 1] - y) / 0.012) ** 2
        _idx = np.argsort(_d)[:40]
        _w = np.exp(-_d[_idx] * 2.0)
        return float((_skin44[_idx, 2] * _w).sum() / _w.sum())

    for _s44 in (1.0, -1.0):
        _xs44 = np.linspace(_xin44, _xout44, 13)
        _rows44 = 16
        _verts44 = []
        for _xa44 in _xs44:
            _tip44 = (0.5 + 0.5 * np.cos(2.0 * np.pi * _xa44 / 0.018)) ** 1.5
            _bot44 = 1.625 - _len44 * 0.075 * np.exp(-((_xa44 - (_xin44 + 0.006)) / 0.016) ** 2) \
                + 0.030 * ss(_xin44 + 0.018, _xout44, _xa44) - 0.008 * _tip44
            for _iy44 in range(_rows44):
                _f44 = _iy44 / (_rows44 - 1)
                _y44 = _bot44 + (1.720 - _bot44) * _f44
                _z44 = _skin_z44(_s44 * _xa44, _y44) + 0.009 * (1.0 - 0.4 * _f44) \
                    + 0.0015 * _tip44 * (1.0 - _f44) \
                    + E("FACE_SIDE_FRAME_ZLIFT", 0.025) * (1.0 - 0.55 * _f44) \
                    * (1.0 - ss(_xin44 + 0.014, _xout44, _xa44))
                _verts44.append([_s44 * _xa44, _y44, _z44])
        _verts44 = np.array(_verts44)
        _rawz44 = _verts44[:, 2].copy()
        _V44 = _verts44.reshape(len(_xs44), _rows44, 3)
        for _ in range(3):
            _Z44 = _V44[:, :, 2].copy()
            _Z44[1:-1] = (_V44[:-2, :, 2] + 2 * _V44[1:-1, :, 2] + _V44[2:, :, 2]) / 4
            _Z44[:, 1:-1] = (_V44[:, :-2, 2] + 2 * _V44[:, 1:-1, 2] + _V44[:, 2:, 2]) / 4
            _V44[:, :, 2] = _Z44
        _verts44 = _V44.reshape(-1, 3)
        _verts44[:, 2] = np.maximum(_verts44[:, 2], _rawz44 - 0.001)
        _idx44 = []
        for _ix44 in range(len(_xs44) - 1):
            for _iy44 in range(_rows44 - 1):
                _a44 = _ix44 * _rows44 + _iy44
                _b44 = (_ix44 + 1) * _rows44 + _iy44
                _idx44 += [_a44, _b44, _a44 + 1, _b44, _b44 + 1, _a44 + 1]
        _idx44 = np.array(_idx44, dtype=np.uint32)
        _nrm44 = np.zeros_like(_verts44)
        _tri44 = _verts44[_idx44.reshape(-1, 3)]
        _fn44 = np.cross(_tri44[:, 1] - _tri44[:, 0], _tri44[:, 2] - _tri44[:, 0])
        for _k44 in range(3):
            np.add.at(_nrm44, _idx44.reshape(-1, 3)[:, _k44], _fn44)
        _ln44 = np.linalg.norm(_nrm44, axis=1, keepdims=True)
        _nrm44 = _nrm44 / np.maximum(_ln44, 1e-9)
        if float((_nrm44 * np.array([_s44, 0.0, 0.5])).sum()) < 0:
            _nrm44 = -_nrm44
            _idx44 = _idx44.reshape(-1, 3)[:, ::-1].ravel()
        _j44 = []
        _w44 = []
        for _v44 in _verts44:
            _i44 = int(np.argmin(((_hair44 - _v44) ** 2).sum(1)))
            _j44.append(_jnt44[_i44])
            _w44.append(_wgt44[_i44])
        g["meshes"][HAIRF]["primitives"].append(dict(
            attributes=dict(
                POSITION=add_acc(_verts44.astype(np.float32), "VEC3", 5126),
                NORMAL=add_acc(_nrm44.astype(np.float32), "VEC3", 5126),
                JOINTS_0=add_acc(np.array(_j44, dtype=np.uint16), "VEC4", 5123),
                WEIGHTS_0=add_acc(np.array(_w44, dtype=np.float32), "VEC4", 5126),
                COLOR_0=add_acc(np.ones((len(_verts44), 4), dtype=np.float32), "VEC4", 5126),
            ),
            indices=add_acc(_idx44, "SCALAR", 5125),
            material=_hairp44["material"],
        ))
        print("FACE_SIDE_FRAME side", int(_s44), "len", _len44,
              "xin_mm", round(_xin44 * 1000), "xout_mm", round(_xout44 * 1000),
              "ymin_mm", round(float(_verts44[:, 1].min() * 1000), 1),
              "z_mm", round(float(_verts44[:, 2].min() * 1000)),
              round(float(_verts44[:, 2].max() * 1000)))

# ---------------------------------------------------------------------------
# FACE_SKIN_SMOOTH (2026-12-25 local sobre 6393a06, mesma folha):
# parede olho-boca le mancha retangular rosa/branca -- COLOR_0 da
# skin.face.003 com outliers (min 0,15, media 0,81) e o rosto roda
# UNSHADED + cor por vertice, entao a mancha e detalhe de
# superficie assado, nao forma: suaviza COLOR_0 espacialmente
# (media de vizinhos em 14 mm) so na frente do rosto, sem mover
# vertice (silhueta/selo/medidas intactos), labio/blush/olho em
# prims proprias intocados. HF_FACE_SKIN_SMOOTH=0 reproduz
# 6393a06 byte-identico (com SIDE_FRAME=0); dose = blend.
if E("FACE_SKIN_SMOOTH_PCT", 0.0):
    _blend45 = E("FACE_SKIN_SMOOTH_PCT", 0.0) / 100.0
    _mp45 = g["meshes"][HEAD]["primitives"][0]
    _p45 = acc(_mp45["attributes"]["POSITION"]).astype(np.float64)
    _c45 = acc(_mp45["attributes"]["COLOR_0"]).astype(np.float64)
    _old45 = _c45.copy()
    _mask45 = (_p45[:, 1] > 1.525) & (_p45[:, 1] < 1.685) & (_p45[:, 2] > 0.03)
    _idx45 = np.where(_mask45)[0]
    _q45 = _p45[_idx45]
    _cell45 = np.floor(_q45 / 0.012).astype(np.int64)
    _key45 = (_cell45[:, 0] + 64) * 100000 + (_cell45[:, 1] - 100) * 1000 + (_cell45[:, 2] + 64)
    _uk45, _inv45 = np.unique(_key45, return_inverse=True)
    _sum45 = np.zeros((len(_uk45), _c45.shape[1]))
    np.add.at(_sum45, _inv45, _c45[_idx45])
    _cnt45 = np.bincount(_inv45).astype(np.float64)
    _mean45 = _sum45 / _cnt45[:, None]
    # media das celulas vizinhas (3x3x3) via mapa chave->linha
    _pos45 = {int(k): i for i, k in enumerate(_uk45)}
    _cellu45 = np.zeros((len(_uk45), 3), dtype=np.int64)
    _cellu45[_inv45] = _cell45
    _smu45 = _mean45.copy()
    for _i45 in range(len(_uk45)):
        _acc45 = _mean45[_i45] * 2.0
        _n45 = 2.0
        for _dx45 in (-1, 0, 1):
            for _dy45 in (-1, 0, 1):
                for _dz45 in (-1, 0, 1):
                    if _dx45 == _dy45 == _dz45 == 0:
                        continue
                    _k45 = int((_cellu45[_i45, 0] + _dx45 + 64) * 100000
                               + (_cellu45[_i45, 1] + _dy45 - 100) * 1000
                               + (_cellu45[_i45, 2] + _dz45 + 64))
                    _j45 = _pos45.get(_k45)
                    if _j45 is not None:
                        _acc45 += _mean45[_j45]
                        _n45 += 1.0
        _smu45[_i45] = _acc45 / _n45
    _sm45 = _smu45[_inv45]
    _c45[_idx45] = (1.0 - _blend45) * _c45[_idx45] + _blend45 * _sm45
    write_acc(_mp45["attributes"]["COLOR_0"], _c45.astype("f4"))
    print("FACE_SKIN_SMOOTH blend", _blend45, "verts", int(_mask45.sum()),
          "color_min", round(float(_old45[_idx45].min()), 3),
          "->", round(float(_c45[_idx45].min()), 3),
          "std", round(float(_old45[_idx45].std()), 3),
          "->", round(float(_c45[_idx45].std()), 3))


# ---------------------------------------------------------------------------
# FACE_OVAL_CURVE (2026-12-25 local sobre d9d96b8, Lucas: rosto
# ainda quadrado, pontes retas, degraus -- prioridade silhueta
# curva continua frente e perfil, sem degrau, na fonte; folha em
# scratch/rosto-silhueta-2026-12-25). Diagnostico medido na fonte
# (skin.face.003 xmax/faixa Y): degrau mandibula->bochecha
# +21,3 mm entre y1580-1590 (58,6->79,9), plato vertical
# 90,8-91,3 em y1600-1610 (mais largo na altura da boca, nao na
# maca), pinca de tempora -7,3 mm em y1640, queixo 28->59 lento
# e salto; perfil parede testa/franja z153 plato y1670-1680 com
# salto +29 mm y1640-1660. Rota geometria pura: contorno frontal
# redistribuido pra curva oval alvo continua T(y) (max 85 mm em
# y1625, taper progressivo tempora->maca->bochecha->mandibula->
# queixo, sem salto): dx=(T-xmax(y))*dose com peso crescente ate
# a borda (interior olho/boca/nariz intocado, blush conforma),
# mais arco de recuo da franja/testa no perfil (dz<0 crescente
# com y, so y>1650/z>100; queixo nunca avanca, boca/morphs e
# contato runtime intocados). HF_FACE_OVAL_CURVE=0 reproduz
# d9d96b8 (e442fafb) byte-identico; doses _DOSE/_PROFILE/
# _FRAME (moldura lateral conforma o oval)/_CORNER (canto da
# mandibula sobe em arco, mm)/_FRINGE_ARC (borda da franja em
# arco, laterais sobem, mm).
# JULGAMENTO folha Godot real dois drives: A so contorno dose1
# e B +perfil1 ganho menor (moldura cobria o contorno); C
# 1,35/1,4 menor que D/E; D 1,2/1,2/frame/corner14/arc12 ganho
# claro com cunha palida na tempora; E 1,35/1,3/frame/corner18/
# arc7 entra (default) -- oval continuo frente/perfil/3-4/
# funda/retirada, sem quadrado/hamster/esqueletico, olho grande
# semicerrado e blush intactos, opening 0,00%, diff>12 neutra
# frente 1,88%, perfil 1,18%, 3/4 2,64%, funda 1,70%, retirada
# 1,63%. Degrau maximo do contorno 21,3->9,8 mm, xmax vira sino
# continuo max 84,3 mm em y1630 (antes plato 91,3 em y1610).
# GLB 58e8db2f.
if E("FACE_OVAL_CURVE", 1.0):
    _dose47 = E("FACE_OVAL_CURVE_DOSE", 1.35)
    _prof47 = E("FACE_OVAL_CURVE_PROFILE", 1.3)
    _ty47 = np.array([1535, 1550, 1565, 1580, 1595, 1610, 1625,
                      1640, 1655, 1670, 1685], dtype=np.float64)
    _tx47 = np.array([26, 38, 50, 63, 75, 83, 85, 82, 77, 70, 62],
                     dtype=np.float64)
    _skinp47 = g["meshes"][HEAD]["primitives"][0]
    _skin47 = acc(_skinp47["attributes"]["POSITION"]).astype(np.float64) * 1000.0
    _bands47 = np.arange(1525, 1700, 5, dtype=np.float64)
    _xmax47 = np.zeros(len(_bands47))
    for _i47, _y47 in enumerate(_bands47):
        _m47 = (_skin47[:, 1] >= _y47) & (_skin47[:, 1] < _y47 + 5)
        _xmax47[_i47] = np.abs(_skin47[_m47, 0]).max() if _m47.sum() > 2 else 0.0
    _nz47 = _xmax47 > 0
    _xmax47 = np.interp(_bands47, _bands47[_nz47], _xmax47[_nz47])
    _xmax47 = np.convolve(np.pad(_xmax47, 2, mode="edge"),
                          np.ones(5) / 5.0, mode="valid")
    print("FACE_OVAL_CURVE xmax_antes", [round(float(v), 1) for v in _xmax47[::2]])
    for _mp47 in g["meshes"][HEAD]["primitives"]:
        _mn47 = g["materials"][_mp47["material"]].get("name", "") if "material" in _mp47 else ""
        if _mn47 not in ("skin.face.003", "skin.face.004", "rosto.blush"):
            continue
        _p47 = acc(_mp47["attributes"]["POSITION"]).astype(np.float64)
        _old47 = _p47.copy()
        _ymm47 = _p47[:, 1] * 1000.0
        _xm47 = np.interp(_ymm47, _bands47 + 2.5, _xmax47)
        _tg47 = np.interp(_ymm47, _ty47, _tx47)
        _w47 = ss(0.45, 0.95, np.abs(_p47[:, 0] * 1000.0) / np.maximum(_xm47, 1.0)) \
            * ss(-0.03, 0.03, _p47[:, 2]) \
            * ss(1528, 1545, _ymm47) * (1.0 - ss(1675, 1695, _ymm47))
        _sgn47 = np.where(_p47[:, 0] >= 0.0, 1.0, -1.0)
        _p47[:, 0] += _sgn47 * _dose47 * (_tg47 - _xm47) / 1000.0 * _w47
        if _mn47 == "skin.face.003":
            _p47[:, 1] += E("FACE_OVAL_CURVE_CORNER", 18.0) / 1000.0 \
                * ss(0.035, 0.080, np.abs(_p47[:, 0])) \
                * (1.0 - ss(1.560, 1.615, _p47[:, 1])) * ss(0.0, 0.05, _p47[:, 2])
        if _mn47 == "skin.face.003":
            _p47[:, 2] -= _prof47 * 0.020 * ss(1.650, 1.760, _p47[:, 1]) \
                * ss(0.100, 0.145, _p47[:, 2])
        if np.abs(_p47 - _old47).max() > 0:
            write_acc(_mp47["attributes"]["POSITION"], _p47.astype("f4"))
            print("FACE_OVAL_CURVE", _mn47, "dose", _dose47, "profile", _prof47,
                  "dxmax_mm", round(float(np.abs(_p47[:, 0] - _old47[:, 0]).max() * 1000), 1),
                  "dzmin_mm", round(float((_p47[:, 2] - _old47[:, 2]).min() * 1000), 1))
    if _prof47 or E("FACE_OVAL_CURVE_FRAME", 1.0):
        for _hi47, _mp47 in enumerate(g["meshes"][HAIRF]["primitives"]):
            _p47 = acc(_mp47["attributes"]["POSITION"]).astype(np.float64)
            _old47 = _p47.copy()
            _p47[:, 2] -= _prof47 * 0.020 * ss(1.650, 1.760, _p47[:, 1]) \
                * ss(0.100, 0.145, _p47[:, 2])
            if _hi47 in (2, 3) and E("FACE_OVAL_CURVE_FRAME", 1.0):
                _ymm47 = _p47[:, 1] * 1000.0
                _xm47 = np.interp(_ymm47, _bands47 + 2.5, _xmax47)
                _tg47 = np.interp(_ymm47, _ty47, _tx47)
                _w47 = ss(1528, 1545, _ymm47) * (1.0 - ss(1675, 1695, _ymm47))
                _p47[:, 0] += np.where(_p47[:, 0] >= 0.0, 1.0, -1.0) \
                    * _dose47 * (_tg47 - _xm47) / 1000.0 * _w47
            if _hi47 == 1 and E("FACE_OVAL_CURVE_FRINGE_ARC", 7.0):
                _p47[:, 1] += E("FACE_OVAL_CURVE_FRINGE_ARC", 7.0) / 1000.0 \
                    * ss(0.020, 0.070, np.abs(_p47[:, 0])) \
                    * (1.0 - ss(1.665, 1.720, _p47[:, 1])) * ss(0.08, 0.13, _p47[:, 2])
            if np.abs(_p47 - _old47).max() > 0:
                write_acc(_mp47["attributes"]["POSITION"], _p47.astype("f4"))
                print("FACE_OVAL_CURVE cabelo dzmin_mm",
                      round(float((_p47[:, 2] - _old47[:, 2]).min() * 1000), 1),
                      "verts", int((np.abs(_p47 - _old47).max(axis=1) > 1e-4).sum()))


# ---------------------------------------------------------------------------
# FACE_CURVE2 (2026-12-25 local sobre 1dc7c5e, Lucas: rosto ainda
# quadrado, pontes retas, degraus -- curva continua sem degrau;
# folha em scratch/rosto-curva2-2026-12-25). Diagnostico medido
# na fonte (skin.face.003): plato vertical xmax 81-84 mm em
# y1600-1630 com degrau +9,8 mm em y1590->1600 e queda -4,0 em
# y1640; fundo do queixo trapezoidal (ymin mais baixo nos cantos
# |x|20 =1532 que no centro, cantos |x|60-80 em y1582-1606);
# moldura lateral do cabelo (HAIRF prim 2/3, x54-98, y1530-1720)
# reta vertical emoldurando quadrado; borda da franja reta.
# Rota geometria pura: (1) contorno frontal redistribuido pra
# elipse alvo T2(y) com taper continuo forte abaixo da maca
# (max 82 em y1640, sem plato), peso ate a borda, blush conforma,
# olho/boca/nariz intocados; (2) fundo do queixo em U: cantos
# sobem em arco quadratico, centro desce 3 mm -- fundo curvo,
# queixo nunca avanca +Z; (3) moldura lateral afunila pra ponta
# embaixo (largura escala rumo a borda interna); (4) borda da
# franja em arco com pontas de mecha. Contato runtime intocado.
# FACE_CURVE2=0 reproduz 1dc7c5e (58e8db2f) byte-identico.
# JULGAMENTO folha Godot real dois drives: A dose 0,5 ganho
# menor; C dose 1,1/chin26 queixo pontudo e pinca na bochecha,
# rejeitada; B default (0,8/20/0,55/10) entra -- fundo
# trapezoidal vira U continuo, lados sem plato, sem hamster/
# esqueletico, olho/blush intactos, opening 0,00%, diff>12
# neutra frente 1,75%, perfil 1,36%, 3/4 1,97%, funda 1,84%,
# retirada 1,38%. GLB 107f7e91. Residual: franja capacete com
# ponta central em V, espinho de queixo no perfil, disco funda.
if E("FACE_CURVE2", 1.0):
    _dose48 = E("FACE_CURVE2_DOSE", 0.8)
    _chinu48 = E("FACE_CURVE2_CHIN_U", 20.0)
    _frame48 = E("FACE_CURVE2_FRAME", 0.55)
    _fringe48 = E("FACE_CURVE2_FRINGE", 10.0)
    _ty48 = np.array([1535, 1550, 1565, 1580, 1595, 1610, 1625,
                      1640, 1655, 1670, 1685], dtype=np.float64)
    _tx48 = np.array([24, 34, 44, 55, 65, 74, 80, 82, 80, 74, 66],
                     dtype=np.float64)
    _skinp48 = g["meshes"][HEAD]["primitives"][0]
    _skin48 = acc(_skinp48["attributes"]["POSITION"]).astype(np.float64) * 1000.0
    _bands48 = np.arange(1525, 1700, 5, dtype=np.float64)
    _xmax48 = np.zeros(len(_bands48))
    for _i48, _y48 in enumerate(_bands48):
        _m48 = (_skin48[:, 1] >= _y48) & (_skin48[:, 1] < _y48 + 5)
        _xmax48[_i48] = np.abs(_skin48[_m48, 0]).max() if _m48.sum() > 2 else 0.0
    _nz48 = _xmax48 > 0
    _xmax48 = np.interp(_bands48, _bands48[_nz48], _xmax48[_nz48])
    _xmax48 = np.convolve(np.pad(_xmax48, 2, mode="edge"),
                          np.ones(5) / 5.0, mode="valid")
    print("FACE_CURVE2 xmax_antes", [round(float(v), 1) for v in _xmax48[::2]])
    for _mp48 in g["meshes"][HEAD]["primitives"]:
        _mn48 = g["materials"][_mp48["material"]].get("name", "") if "material" in _mp48 else ""
        if _mn48 not in ("skin.face.003", "skin.face.004", "rosto.blush"):
            continue
        _p48 = acc(_mp48["attributes"]["POSITION"]).astype(np.float64)
        _old48 = _p48.copy()
        _ymm48 = _p48[:, 1] * 1000.0
        _xmm48 = np.abs(_p48[:, 0] * 1000.0)
        _xm48 = np.interp(_ymm48, _bands48 + 2.5, _xmax48)
        _tg48 = np.interp(_ymm48, _ty48, _tx48)
        _edge48 = np.clip(_xmm48 / np.maximum(_xm48, 1.0), 0.0, 1.2)
        _w48 = ss(0.45, 0.95, _edge48) * ss(-0.03, 0.03, _p48[:, 2]) \
            * ss(1528, 1545, _ymm48) * (1.0 - ss(1675, 1695, _ymm48))
        _sgn48 = np.where(_p48[:, 0] >= 0.0, 1.0, -1.0)
        _p48[:, 0] += _sgn48 * _dose48 * (_tg48 - _xm48) / 1000.0 * _w48
        if _mn48 in ("skin.face.003", "skin.face.004"):
            _low48 = (1.0 - ss(1560, 1615, _ymm48)) * ss(-0.02, 0.03, _p48[:, 2])
            _p48[:, 1] += _chinu48 / 1000.0 * np.clip(_edge48, 0, 1) ** 2.5 * _low48
            _p48[:, 1] -= 0.003 * (1.0 - ss(0, 32, _xmm48)) \
                * (1.0 - ss(1545, 1585, _ymm48)) * ss(0.0, 0.04, _p48[:, 2])
        if np.abs(_p48 - _old48).max() > 0:
            write_acc(_mp48["attributes"]["POSITION"], _p48.astype("f4"))
            print("FACE_CURVE2", _mn48, "dose", _dose48,
                  "dxmax_mm", round(float(np.abs(_p48[:, 0] - _old48[:, 0]).max() * 1000), 1),
                  "dymax_mm", round(float(np.abs(_p48[:, 1] - _old48[:, 1]).max() * 1000), 1))
    for _hi48, _mp48 in enumerate(g["meshes"][HAIRF]["primitives"]):
        _p48 = acc(_mp48["attributes"]["POSITION"]).astype(np.float64)
        _old48 = _p48.copy()
        _ymm48 = _p48[:, 1] * 1000.0
        if _hi48 in (2, 3) and _frame48:
            _t48 = (1.0 - ss(1530, 1660, _ymm48)) ** 1.5
            _ax48 = np.abs(_p48[:, 0] * 1000.0)
            _new48 = 52.0 + (_ax48 - 52.0) * (1.0 - _frame48 * _t48)
            _p48[:, 0] = np.where(_p48[:, 0] >= 0.0, 1.0, -1.0) * _new48 / 1000.0
            _p48[:, 1] += 0.010 * _t48 * ss(70, 98, _ax48)
        if _hi48 == 1 and _fringe48:
            _ax48 = np.abs(_p48[:, 0] * 1000.0)
            _low48 = 1.0 - ss(1640, 1705, _ymm48)
            _arc48 = (_ax48 / 75.0) ** 2
            _tip48 = np.cos(_p48[:, 0] * 1000.0 / 75.0 * np.pi * 3.0) ** 2
            _p48[:, 1] += _fringe48 / 1000.0 * _arc48 * _low48 \
                - 0.006 * _tip48 * _low48 * ss(0.08, 0.13, _p48[:, 2])
        if np.abs(_p48 - _old48).max() > 0:
            write_acc(_mp48["attributes"]["POSITION"], _p48.astype("f4"))
            print("FACE_CURVE2 cabelo prim", _hi48,
                  "dxmax_mm", round(float(np.abs(_p48[:, 0] - _old48[:, 0]).max() * 1000), 1),
                  "dymax_mm", round(float(np.abs(_p48[:, 1] - _old48[:, 1]).max() * 1000), 1))


# ---------------------------------------------------------------------------
# FACE_CURVE3 (2026-12-25 local sobre 27c358b, Lucas: ainda rosto
# quadrado, pontes retas, degraus -- redondo, curva continua).
# Diagnostico medido na fonte (skin.face.003, folha
# scratch/rosto-curva3-2026-12-25): dx/10mm acelera +8,9/+11,0/
# +14,2 em y1580-1600 e para brusco +3,1/+2,6/+1,5 (quina
# bochecha), plato vertical xmax 78,7-82,9 em y1610-1640, plato
# de tempora xmax ~65 constante y1690-1710, fundo do queixo plano
# ymin 1538 em |x|<25 com salto +22 mm em |x|30, moldura lateral
# do cabelo reta x54-98, borda da franja reta com ponta central
# em V, parede da bochecha plana (z quase constante em x).
# Mecanismo diferente das rodadas OVAL_CURVE/CURVE2: alvo
# analitico suave C-infinito (gaussiana assimetrica, sem nos --
# interp linear entre nos = pontes retas) aplicado como escala
# multiplicativa da secao (sem cisalhamento so na borda), mais
# wrap cilindrico da bochecha (lados recuam em z com |x|^3),
# fundo do queixo em U parabolico, moldura afunilando nas duas
# pontas, franja em arco sem ponta em V, testa/franja recuando
# em perfil e underside do maxilar em arco concavo. Geometria
# pura, zero cor/normal; olho/boca/nariz/morphs e contato
# runtime intocados, queixo nunca avanca +Z, blush conforma.
# HF_FACE_CURVE3=0 reproduz 27c358b (107f7e91) byte-identico.
# JULGAMENTO folha Godot real dois drives: A dose 0,7 ganho
# menor; C dose 1,25/chin18/wrap16 pinca na bochecha e cunha
# na tempora, rejeitada; B default (1,0/14/12/0,55/9/10/8)
# entra -- oval continuo frente/3-4/retirada, quina/plato
# somem, sem hamster/esqueletico, olho/blush intactos,
# opening 0,00%, diff>12 neutra frente 1,71%, perfil 1,76%,
# 3/4 1,79%, funda 2,28%, retirada 2,17%. GLB 4db0f1ba.
# Residual: franja capacete, perfil parede, disco funda.
if E("FACE_CURVE3", 1.0):
    _dose49 = E("FACE_CURVE3_DOSE", 1.0)
    _chin49 = E("FACE_CURVE3_CHIN", 14.0)
    _wrap49 = E("FACE_CURVE3_WRAP", 12.0)
    _frame49 = E("FACE_CURVE3_FRAME", 0.55)
    _fringe49 = E("FACE_CURVE3_FRINGE", 9.0)
    _prof49 = E("FACE_CURVE3_PROFILE", 10.0)
    _jaw49 = E("FACE_CURVE3_JAW", 8.0)
    _skinp49 = g["meshes"][HEAD]["primitives"][0]
    _skin49 = acc(_skinp49["attributes"]["POSITION"]).astype(np.float64) * 1000.0
    _bands49 = np.arange(1525, 1725, 5, dtype=np.float64)
    _xmax49 = np.zeros(len(_bands49))
    for _i49, _y49 in enumerate(_bands49):
        _m49 = (_skin49[:, 1] >= _y49) & (_skin49[:, 1] < _y49 + 5)
        _xmax49[_i49] = np.abs(_skin49[_m49, 0]).max() if _m49.sum() > 2 else 0.0
    _nz49 = _xmax49 > 0
    _xmax49 = np.interp(_bands49, _bands49[_nz49], _xmax49[_nz49])
    _xmax49 = np.convolve(np.pad(_xmax49, 3, mode="edge"),
                          np.ones(7) / 7.0, mode="valid")
    print("FACE_CURVE3 xmax_antes", [round(float(v), 1) for v in _xmax49[::2]])

    def _target49(ymm):
        _d49 = ymm - 1638.0
        _below49 = 80.0 * np.exp(-0.9 * (np.abs(_d49) / 95.0) ** 2.2)
        _above49 = 80.0 * np.exp(-0.85 * (np.abs(_d49) / 88.0) ** 2.0)
        return np.where(_d49 < 0, _below49, _above49)

    for _mp49 in g["meshes"][HEAD]["primitives"]:
        _mn49 = g["materials"][_mp49["material"]].get("name", "") if "material" in _mp49 else ""
        if _mn49 not in ("skin.face.003", "skin.face.004", "rosto.blush"):
            continue
        _p49 = acc(_mp49["attributes"]["POSITION"]).astype(np.float64)
        _old49 = _p49.copy()
        _ymm49 = _p49[:, 1] * 1000.0
        _xmm49 = np.abs(_p49[:, 0] * 1000.0)
        _xm49 = np.maximum(np.interp(_ymm49, _bands49 + 2.5, _xmax49), 1.0)
        _tg49 = _target49(_ymm49)
        _scale49 = np.clip(1.0 + _dose49 * (_tg49 / _xm49 - 1.0), 0.80, 1.20)
        _edge49 = np.clip(_xmm49 / _xm49, 0.0, 1.2)
        _w49 = ss(0.25, 0.85, _edge49) * ss(-0.03, 0.03, _p49[:, 2]) \
            * ss(1528, 1548, _ymm49) * (1.0 - ss(1690, 1720, _ymm49))
        _p49[:, 0] *= 1.0 + (_scale49 - 1.0) * _w49
        if _mn49 in ("skin.face.003", "skin.face.004"):
            _low49 = (1.0 - ss(1585, 1630, _ymm49)) * ss(-0.02, 0.03, _p49[:, 2])
            _p49[:, 1] += _chin49 / 1000.0 * (_xmm49 / 80.0) ** 2 * _low49
            _p49[:, 1] -= 0.002 * (1.0 - ss(0, 28, _xmm49)) \
                * (1.0 - ss(1545, 1585, _ymm49)) * ss(0.0, 0.04, _p49[:, 2])
            _under49 = np.sin(np.pi * np.clip((_ymm49 - 1545.0) / 70.0, 0.0, 1.0))
            _p49[:, 2] -= _jaw49 / 1000.0 * _under49 \
                * ss(0.0, 0.05, _p49[:, 2]) * (1.0 - ss(0.09, 0.13, _p49[:, 2])) \
                * (1.0 - ss(55, 80, _xmm49))
        _p49[:, 2] -= _wrap49 / 1000.0 * _edge49 ** 3 \
            * ss(1560, 1600, _ymm49) * (1.0 - ss(1655, 1690, _ymm49)) \
            * ss(0.02, 0.08, _p49[:, 2])
        if _mn49 == "skin.face.003":
            _p49[:, 2] -= _prof49 / 1000.0 * ss(1645, 1730, _ymm49) \
                * ss(0.09, 0.14, _p49[:, 2])
        if np.abs(_p49 - _old49).max() > 0:
            write_acc(_mp49["attributes"]["POSITION"], _p49.astype("f4"))
            print("FACE_CURVE3", _mn49, "dose", _dose49,
                  "dxmax_mm", round(float(np.abs(_p49[:, 0] - _old49[:, 0]).max() * 1000), 1),
                  "dymax_mm", round(float(np.abs(_p49[:, 1] - _old49[:, 1]).max() * 1000), 1),
                  "dzmin_mm", round(float((_p49[:, 2] - _old49[:, 2]).min() * 1000), 1))
    for _hi49, _mp49 in enumerate(g["meshes"][HAIRF]["primitives"]):
        _p49 = acc(_mp49["attributes"]["POSITION"]).astype(np.float64)
        _old49 = _p49.copy()
        _ymm49 = _p49[:, 1] * 1000.0
        _ax49 = np.abs(_p49[:, 0] * 1000.0)
        if _hi49 in (2, 3) and _frame49:
            _t49 = (1.0 - ss(1530, 1620, _ymm49)) ** 1.5 * 0.9 \
                + ss(1660, 1720, _ymm49) * 0.5
            _new49 = 54.0 + (_ax49 - 54.0) * (1.0 - _frame49 * _t49)
            _p49[:, 0] = np.where(_p49[:, 0] >= 0.0, 1.0, -1.0) * _new49 / 1000.0
            _p49[:, 1] += 0.008 * (_ax49 / 98.0) ** 2 * (1.0 - ss(1530, 1600, _ymm49))
        if _hi49 == 1:
            _p49[:, 2] -= _prof49 / 1000.0 * ss(1645, 1730, _ymm49) \
                * ss(0.09, 0.14, _p49[:, 2])
            if _fringe49:
                _p49[:, 1] += _fringe49 / 1000.0 \
                    * (0.35 + 0.65 * (_ax49 / 75.0) ** 2) \
                    * (1.0 - ss(1655, 1705, _ymm49)) * ss(0.08, 0.13, _p49[:, 2])
        if np.abs(_p49 - _old49).max() > 0:
            write_acc(_mp49["attributes"]["POSITION"], _p49.astype("f4"))
            print("FACE_CURVE3 cabelo prim", _hi49,
                  "dxmax_mm", round(float(np.abs(_p49[:, 0] - _old49[:, 0]).max() * 1000), 1),
                  "dymax_mm", round(float(np.abs(_p49[:, 1] - _old49[:, 1]).max() * 1000), 1),
                  "dzmin_mm", round(float((_p49[:, 2] - _old49[:, 2]).min() * 1000), 1))

# ---------------------------------------------------------------------------
# FACE_CURVE4 (2026-12-25 local sobre b0ef18c, Lucas: ainda rosto
# quadrado, pontes retas, degraus -- redondo). Diagnostico medido
# na fonte (skin.face.003, folha scratch/rosto-curva4-2026-12-25):
# ombro da bochecha dx/10mm +8,6/+8,7/+7,5 ate y1610 e para brusco
# +0,8/+1,6/-2,2 (degrau de ombro), pinca de tempora -5,3/-8,7 em
# y1670-1680 e salto pra fora +2,9/+5,2 em y1700-1710 (degrau do
# cranio); perfil parede da testa plato z143-145 em y1660-1680;
# franja prim1 x+-75 z ate 158 (prateleira 13 mm a frente da pele)
# com borda inferior reta em y~1636 = linha horizontal do capacete;
# moldura lateral x54-98 reta vertical. Um residual: moldura
# superior quadrada (franja+tempora+ombro). Mecanismo novo:
# wrap cilindrico da franja (laterais recuam em z com |x|^2, a
# frente vira cilindro, nao placa), borda inferior em arco
# escalopado (sobe nas laterais, ondas de mecha), moldura lateral
# curvada em oval (pontas pra dentro, meio pra fora) com wrap z,
# ombro/tempora redistribuidos pra alvo gaussiano C-infinito so na
# faixa y1590-1720 (janela seno, sem tocar boca/olho), testa em
# arco convexo de perfil (recuo crescente com y). Geometria pura,
# zero cor/normal; olho/boca/nariz/morphs e contato runtime
# intocados, queixo nunca avanca. HF_FACE_CURVE4=0 reproduz
# b0ef18c (4db0f1ba) byte-identico. Tambem: rosto inferior mais
# largo (+9 mm na borda y1535-1645, janela seno) e queixo sobe
# 10 mm (rosto curto/redondo, sem avancar +Z).
# JULGAMENTO folha Godot real dois drives: A/B/C so moldura
# superior sutil (diff 0,3-1,2%, rejeitadas); E forte demais
# (bochecha hamster, xmax 92 mm, rejeitada); D default
# (1,3/30/24/20/20/9/10) entra -- frente/3-4/perfil mais
# redondos, franja escalopada sem linha reta, queixo curto,
# olho grande semicerrado intacto, opening 0,00%, diff>12
# neutra frente 1,91%, perfil 2,02%, 3/4 2,14%, funda 2,54%,
# retirada 2,31%. GLB 4ddf7d3c. Residual: disco funda, boca
# repouso rosa, blush retangular, perfil espinho de queixo.
if E("FACE_CURVE4", 1.0):
    _dose50 = E("FACE_CURVE4_DOSE", 1.3)
    _wrap50 = E("FACE_CURVE4_FRINGE_WRAP", 30.0)
    _arc50 = E("FACE_CURVE4_FRINGE_ARC", 24.0)
    _frame50 = E("FACE_CURVE4_FRAME", 20.0)
    _prof50 = E("FACE_CURVE4_PROFILE", 20.0)
    _lower50 = E("FACE_CURVE4_LOWER", 9.0)
    _lift50 = E("FACE_CURVE4_CHIN_LIFT", 10.0)
    _skinp50 = g["meshes"][HEAD]["primitives"][0]
    _skin50 = acc(_skinp50["attributes"]["POSITION"]).astype(np.float64) * 1000.0
    _bands50 = np.arange(1525, 1785, 5, dtype=np.float64)
    _xmax50 = np.zeros(len(_bands50))
    for _i50, _y50 in enumerate(_bands50):
        _m50 = (_skin50[:, 1] >= _y50) & (_skin50[:, 1] < _y50 + 5)
        _xmax50[_i50] = np.abs(_skin50[_m50, 0]).max() if _m50.sum() > 2 else 0.0
    _nz50 = _xmax50 > 0
    _xmax50 = np.interp(_bands50, _bands50[_nz50], _xmax50[_nz50])
    _xmax50 = np.convolve(np.pad(_xmax50, 3, mode="edge"),
                          np.ones(7) / 7.0, mode="valid")
    print("FACE_CURVE4 xmax_antes", [round(float(v), 1) for v in _xmax50[::2]])

    def _target50(ymm):
        _d50 = ymm - 1638.0
        _sig50 = np.where(_d50 < 0, 98.0, 108.0)
        return 82.0 * np.exp(-0.5 * (_d50 / _sig50) ** 2)

    for _mp50 in g["meshes"][HEAD]["primitives"]:
        _mn50 = g["materials"][_mp50["material"]].get("name", "") if "material" in _mp50 else ""
        if _mn50 not in ("skin.face.003", "skin.face.004", "rosto.blush"):
            continue
        _p50 = acc(_mp50["attributes"]["POSITION"]).astype(np.float64)
        _old50 = _p50.copy()
        _ymm50 = _p50[:, 1] * 1000.0
        _xmm50 = np.abs(_p50[:, 0] * 1000.0)
        _xm50 = np.maximum(np.interp(_ymm50, _bands50 + 2.5, _xmax50), 1.0)
        _tg50 = _target50(_ymm50)
        _win50 = np.sin(np.pi * np.clip((_ymm50 - 1585.0) / 150.0, 0.0, 1.0)) ** 1.5
        _scale50 = np.clip(1.0 + _dose50 * (_tg50 / _xm50 - 1.0), 0.90, 1.12)
        _edge50 = np.clip(_xmm50 / _xm50, 0.0, 1.2)
        _w50 = ss(0.30, 0.90, _edge50) * ss(-0.03, 0.03, _p50[:, 2]) * _win50
        _p50[:, 0] *= 1.0 + (_scale50 - 1.0) * _w50
        if _lower50:
            _lwin50 = np.sin(np.pi * np.clip((_ymm50 - 1535.0) / 110.0, 0.0, 1.0)) ** 1.2
            _p50[:, 0] += np.where(_p50[:, 0] >= 0.0, 1.0, -1.0) \
                * _lower50 / 1000.0 * _lwin50 * ss(0.35, 0.95, _edge50) \
                * ss(-0.03, 0.03, _p50[:, 2])
        if _lift50 and _mn50 in ("skin.face.003", "skin.face.004"):
            _p50[:, 1] += _lift50 / 1000.0 \
                * (1.0 - ss(1552, 1608, _ymm50)) * ss(-0.04, 0.02, _p50[:, 2]) \
                * (0.45 + 0.55 * ss(0, 45, _xmm50))
        if _mn50 == "skin.face.003":
            _p50[:, 2] -= _prof50 / 1000.0 * ss(1648, 1780, _ymm50) ** 1.5 \
                * ss(0.09, 0.14, _p50[:, 2]) * (1.0 - ss(55, 80, _xmm50))
        if np.abs(_p50 - _old50).max() > 0:
            write_acc(_mp50["attributes"]["POSITION"], _p50.astype("f4"))
            print("FACE_CURVE4", _mn50, "dose", _dose50,
                  "dxmax_mm", round(float(np.abs(_p50[:, 0] - _old50[:, 0]).max() * 1000), 1),
                  "dzmin_mm", round(float((_p50[:, 2] - _old50[:, 2]).min() * 1000), 1))
    for _hi50, _mp50 in enumerate(g["meshes"][HAIRF]["primitives"]):
        _p50 = acc(_mp50["attributes"]["POSITION"]).astype(np.float64)
        _old50 = _p50.copy()
        _ymm50 = _p50[:, 1] * 1000.0
        _ax50 = np.abs(_p50[:, 0] * 1000.0)
        if _hi50 == 1:
            _u50 = np.clip(_ax50 / 75.0, 0.0, 1.15)
            _p50[:, 2] -= _wrap50 / 1000.0 * _u50 ** 2 * ss(0.04, 0.11, _p50[:, 2])
            _p50[:, 2] -= _prof50 / 1000.0 * ss(1648, 1780, _ymm50) ** 1.5 \
                * ss(0.09, 0.14, _p50[:, 2]) * (1.0 - _u50 ** 2)
            _low50 = (1.0 - ss(1652, 1715, _ymm50)) * ss(0.06, 0.12, _p50[:, 2])
            _scall50 = 0.5 - 0.5 * np.cos(2.0 * np.pi * _p50[:, 0] * 1000.0 / 36.0)
            _p50[:, 1] += (_arc50 * _u50 ** 2 + 0.45 * _arc50 * _scall50 * (1.0 - _u50 ** 2)) \
                / 1000.0 * _low50
        if _hi50 in (2, 3):
            _t50 = np.clip((_ymm50 - 1625.0) / 100.0, -1.0, 1.0)
            _outer50 = ss(66, 98, _ax50)
            _p50[:, 0] -= np.where(_p50[:, 0] >= 0.0, 1.0, -1.0) \
                * _frame50 / 1000.0 * _t50 ** 2 * _outer50
            _p50[:, 2] -= 12.0 / 1000.0 * ss(54, 98, _ax50) ** 2 \
                * ss(0.03, 0.09, _p50[:, 2])
        if np.abs(_p50 - _old50).max() > 0:
            write_acc(_mp50["attributes"]["POSITION"], _p50.astype("f4"))
            print("FACE_CURVE4 cabelo prim", _hi50,
                  "dxmax_mm", round(float(np.abs(_p50[:, 0] - _old50[:, 0]).max() * 1000), 1),
                  "dymax_mm", round(float(np.abs(_p50[:, 1] - _old50[:, 1]).max() * 1000), 1),
                  "dzmin_mm", round(float((_p50[:, 2] - _old50[:, 2]).min() * 1000), 1))



# BLUSH_OVAL (2026-12-25 local sobre f2fbcd1, Lucas: rosto redondo
# curva continua; folha: blush mancha retangular com bordas retas e
# degraus na neutra/funda). Diagnostico medido: blush e placa
# decalque rosto.blush 350v/prim (97x42 mm, alpha pico 0,339 em
# x38/y1614) -- triangulacao grossa interpola alpha linear = facetas
# retangulares (remendo planar). Detalhe de superficie e bake na
# malha: campo oval analitico C-infinito no COLOR_0 da
# skin.face.003 densa (1439v na bochecha), dois gaussianos ovais
# sob os olhos (centro +-38/1614, rx34 ry20, tilt suave), cor rosa
# difusa misturada sobre a pele existente; alpha da placa -> 0.
# Geometria/morphs/contato runtime intocados (blush assado segue a
# bochecha por skinning/morph da propria pele). Olho/boca/nariz
# fora do campo (gaussiano ~0). HF_BLUSH_OVAL=0 reproduz f2fbcd1.
if E("BLUSH_OVAL", 1.0):
    _dose51 = E("BLUSH_OVAL_DOSE", 0.9)
    _cx51 = E("BLUSH_OVAL_CX", 36.0)
    _cy51 = E("BLUSH_OVAL_CY", 1616.0)
    _rx51 = E("BLUSH_OVAL_RX", 17.5)
    _ry51 = E("BLUSH_OVAL_RY", 10.5)
    _tilt51 = E("BLUSH_OVAL_TILT", 0.18)
    _pink51 = np.array([E("BLUSH_OVAL_R", 0.97), E("BLUSH_OVAL_G", 0.58),
                        E("BLUSH_OVAL_B", 0.58)])
    for _mp51 in g["meshes"][HEAD]["primitives"]:
        _mn51 = g["materials"][_mp51["material"]].get("name", "") \
            if "material" in _mp51 else ""
        if _mn51 == "rosto.blush" and "COLOR_0" in _mp51["attributes"]:
            _c51 = acc(_mp51["attributes"]["COLOR_0"]).astype(np.float64)
            if _c51.shape[1] == 4:
                _c51[:, 3] = 0.0
                write_acc(_mp51["attributes"]["COLOR_0"],
                          _c51.astype("f4"))
                print("BLUSH_OVAL placa alpha->0", len(_c51))
        if _mn51 != "skin.face.003" or "COLOR_0" not in _mp51["attributes"]:
            continue
        _p51 = acc(_mp51["attributes"]["POSITION"]).astype(np.float64) * 1000.0
        _c51 = acc(_mp51["attributes"]["COLOR_0"]).astype(np.float64)
        _rgb51 = _c51[:, :3].copy()
        _a51 = np.zeros(len(_p51))
        for _sd51 in (1.0, -1.0):
            _dx51 = _p51[:, 0] - _sd51 * _cx51
            _dy51 = _p51[:, 1] - _cy51 + _tilt51 * _sd51 * _dx51
            _d51 = (_dx51 / _rx51) ** 2 + (_dy51 / _ry51) ** 2
            _a51 = np.maximum(_a51, np.exp(-0.5 * _d51))
        _a51 *= 0.62 * _dose51 * ss(55, 95, _p51[:, 2]) \
            * (1.0 - ss(1642, 1658, _p51[:, 1]))
        _rgb51 = _rgb51 * (1.0 - _a51[:, None]) + _pink51[None, :] * _a51[:, None]
        _c51[:, :3] = _rgb51
        write_acc(_mp51["attributes"]["COLOR_0"], _c51.astype("f4"))
        print("BLUSH_OVAL skin dose", _dose51, "amax", round(float(_a51.max()), 3),
              "verts_a>0.05", int((_a51 > 0.05).sum()))


# FACE_FRINGE_MAIN (2026-12-25 local sobre bcdcf46, Lucas: rosto
# redondo curva continua; folha: franja capacete com borda reta e
# espinho central). Diagnostico medido: a massa principal do
# cabelo (HAIRF prim0, 11992v) tem borda inferior frontal RETA
# y1645-1651 em x-55..55, z155-160 -- rodadas anteriores so
# moldaram a prim1 de mechas (espinho central y1636), a prim0
# ficou placa reta a frente da testa. Um residual: franja
# capacete. Campo geometrico na prim0 frontal (|x|<70, z>90):
# borda inferior em arco (sobe nas laterais) + escalope de
# mecha, wrap cilindrico em z nas laterais; prim1 espinho
# central sobe junto. Olho/boca/pele/morphs/contato intocados,
# franja nao cobre olho (borda sobe, nunca desce).
# HF_FACE_FRINGE_MAIN=0 reproduz bcdcf46 (afc625c7).
if E("FACE_FRINGE_MAIN", 1.0):
    _arc52 = E("FACE_FRINGE_MAIN_ARC", 16.0)
    _sc52 = E("FACE_FRINGE_MAIN_SCALLOP", 10.0)
    _wrap52 = E("FACE_FRINGE_MAIN_WRAP", 25.0)
    _tip52 = E("FACE_FRINGE_MAIN_TIP", 10.0)
    for _hi52, _mp52 in enumerate(g["meshes"][HAIRF]["primitives"]):
        if _hi52 not in (0, 1):
            continue
        _p52 = acc(_mp52["attributes"]["POSITION"]).astype(np.float64)
        _old52 = _p52.copy()
        _ymm52 = _p52[:, 1] * 1000.0
        _xmm52 = _p52[:, 0] * 1000.0
        _ax52 = np.abs(_xmm52)
        _u52 = np.clip(_ax52 / 65.0, 0.0, 1.15)
        _front52 = ss(0.09, 0.13, _p52[:, 2]) * (1.0 - ss(62, 78, _ax52))
        _low52 = (1.0 - ss(1660, 1740, _ymm52)) * _front52
        _scall52 = 0.5 - 0.5 * np.cos(2.0 * np.pi * _xmm52 / 36.0)
        if _hi52 == 0:
            _p52[:, 1] += (_arc52 * _u52 ** 2
                           + _sc52 * _scall52 * (1.0 - _u52 ** 2)) / 1000.0 * _low52
            _p52[:, 2] -= _wrap52 / 1000.0 * _u52 ** 2 * _front52 \
                * (1.0 - ss(1700, 1780, _ymm52))
        else:
            _tipw52 = (1.0 - ss(0, 22, _ax52)) * (1.0 - ss(1645, 1700, _ymm52)) \
                * ss(0.10, 0.14, _p52[:, 2])
            _p52[:, 1] += _tip52 / 1000.0 * _tipw52
        if np.abs(_p52 - _old52).max() > 0:
            write_acc(_mp52["attributes"]["POSITION"], _p52.astype("f4"))
            print("FACE_FRINGE_MAIN cabelo prim", _hi52, "arc", _arc52,
                  "scallop", _sc52, "wrap", _wrap52, "tip", _tip52,
                  "dymax_mm", round(float((_p52[:, 1] - _old52[:, 1]).max() * 1000), 1),
                  "dzmin_mm", round(float((_p52[:, 2] - _old52[:, 2]).min() * 1000), 1))


# CHEEK_HAIR_CLEAR (2026-12-25 local sobre 912e8b7, Lucas: casca da
# bochecha continua OU moldura abraca; folha: lascas pretas
# simetricas nas bochechas neutra/3-4/funda/retirada). Sondas:
# fairing laplaciano da faixa dobrada skin.face.003 (y1592-1600,
# x+-65) nao remove; sem cabelo as lascas somem -- e cabelo
# (HAIRF prim0 massa + prim2/3 mechas laterais, 375+61+61 verts na
# caixa da bochecha z55-130) atravessando a casca por dentro, nao
# buraco da pele (sem gap na projecao frontal, pesos/morphs dos
# duplicados identicos). Rota moldura: cabelo lateral recua
# atras da casca da bochecha (dz -26 mm, dx +4 mm p/ fora, campo
# suave |x|>42, y1552-1652, z>48), franja prim1 intocada.
# Pele/olho/boca/morphs/contato runtime intocados; rosto redondo
# curva continua sem quadrado/hamster, queixo sem avanco.
# HF_CHEEK_HAIR_CLEAR=0 reproduz 912e8b7 (f4e3670d).
if E("CHEEK_HAIR_CLEAR", 1.0):
    _dz53 = E("CHEEK_HAIR_CLEAR_DZ", -26.0)
    _dx53 = E("CHEEK_HAIR_CLEAR_DX", 4.0)
    for _hi53, _mp53 in enumerate(g["meshes"][HAIRF]["primitives"]):
        if _hi53 == 1:
            continue
        _p53 = acc(_mp53["attributes"]["POSITION"]).astype(np.float64)
        _old53 = _p53.copy()
        _mm53 = _p53 * 1000.0
        _w53 = np.clip((np.abs(_mm53[:, 0]) - 42.0) / 16.0, 0.0, 1.0) \
            * np.clip((1652.0 - _mm53[:, 1]) / 28.0, 0.0, 1.0) \
            * np.clip((_mm53[:, 1] - 1552.0) / 24.0, 0.0, 1.0) \
            * np.clip((_mm53[:, 2] - 48.0) / 22.0, 0.0, 1.0)
        _p53[:, 2] += _dz53 / 1000.0 * _w53
        _p53[:, 0] += np.sign(_mm53[:, 0]) * _dx53 / 1000.0 * _w53
        if np.abs(_p53 - _old53).max() > 0:
            write_acc(_mp53["attributes"]["POSITION"], _p53.astype("f4"))
            print("CHEEK_HAIR_CLEAR cabelo prim", _hi53, "dz", _dz53,
                  "dx", _dx53, "moved", int((_w53 > 0.01).sum()),
                  "dzmin_mm", round(float((_p53[:, 2] - _old53[:, 2]).min() * 1000), 1))



# FACE_VOLUME3D (2026-12-25 local sobre d6b7e5d, Lucas: rosto
# amassado achatado estranho, degraus, nao redondo -- prioridade
# volume redondo tridimensional curva continua sem achatar;
# cobertura do flare so se nao achatar). Diagnostico medido na
# fonte (skin.face.003, GLB 4fd8f06e): a frente da bochecha e uma
# placa plana -- z frontal 115-128 mm de x0 ate x70 em y1595-1625
# e penhasco pra 57 mm em x80 (borda/degrau); xmax salta
# 49,6->60,7->73,2->82,1->88,3 mm de y1570 a y1610 (prateleira
# horizontal); queixo centro z121,5 em y1570 contra z60,4 em
# y1560 (espinho de perfil). Malha fonte, nao remendo: wrap
# elipsoidal da casca frontal (z recua continuo com |x|^2,4,
# centro/boca/nariz intactos, fade sob o olho y1622-1660),
# silhueta afunila pra oval continua (alvo por faixa y, peso de
# borda C1) e espinho do queixo recua (nunca avanca). Geometria
# pura, zero cor/normal; olho/boca/morphs/contato runtime
# intocados. HF_FACE_VOLUME3D=0 reproduz d6b7e5d (4fd8f06e).
if E("FACE_VOLUME3D", 1.0):
    _wrap54 = E("FACE_VOLUME3D_WRAP_MM", 56.0)
    _taper54 = E("FACE_VOLUME3D_TAPER", 1.2)
    _chin54 = E("FACE_VOLUME3D_CHIN_MM", 8.0)
    _ty54 = np.array([1540, 1560, 1570, 1580, 1590, 1600, 1610,
                      1620, 1630, 1640, 1650, 1660, 1680, 1700],
                     dtype=np.float64)
    _tx54 = np.array([27, 37, 46, 56, 66, 74, 80, 83, 84, 82,
                      82, 81, 74, 62], dtype=np.float64)
    for _mp54 in g["meshes"][HEAD]["primitives"]:
        _mn54 = g["materials"][_mp54["material"]].get("name", "") \
            if "material" in _mp54 else ""
        if _mn54 not in ("skin.face.003", "skin.face.004"):
            continue
        _p54 = acc(_mp54["attributes"]["POSITION"]).astype(np.float64)
        _old54 = _p54.copy()
        _mm54 = _p54 * 1000.0
        _ax54 = np.abs(_mm54[:, 0])
        _yw54 = ss(1548, 1582, _mm54[:, 1]) \
            * (1.0 - 0.75 * ss(1622, 1660, _mm54[:, 1])) \
            * (1.0 - ss(1690, 1760, _mm54[:, 1]))
        if _taper54:
            _tg54 = np.interp(_mm54[:, 1], _ty54, _tx54)
            _xm54 = np.maximum(np.interp(_mm54[:, 1], _ty54,
                               np.array([27.2, 39.3, 49.6, 60.7, 73.2,
                                         82.1, 88.3, 85.9, 86.7, 83.0,
                                         83.3, 82.4, 68.6, 62.6])), 1.0)
            _ew54 = ss(0.20, 1.0, _ax54 / _xm54) \
                * ss(1545, 1575, _mm54[:, 1]) \
                * (1.0 - ss(1655, 1700, _mm54[:, 1]))
            _p54[:, 0] *= 1.0 + _taper54 * (_tg54 / _xm54 - 1.0) * _ew54
            _ax54 = np.abs(_p54[:, 0] * 1000.0)
        _u54 = np.clip(_ax54 / 85.0, 0.0, 1.15)
        _p54[:, 2] -= _wrap54 / 1000.0 * _u54 ** 2.4 \
            * ss(15, 65, _mm54[:, 2]) * _yw54
        if _chin54 and _mn54 == "skin.face.003":
            _p54[:, 2] -= _chin54 / 1000.0 \
                * np.exp(-0.5 * ((_mm54[:, 1] - 1572.0) / 11.0) ** 2) \
                * (1.0 - ss(10, 32, _ax54)) * ss(90, 120, _mm54[:, 2])
        if np.abs(_p54 - _old54).max() > 0:
            write_acc(_mp54["attributes"]["POSITION"], _p54.astype("f4"))
            print("FACE_VOLUME3D", _mn54, "wrap", _wrap54,
                  "taper", _taper54, "chin", _chin54,
                  "dzmin_mm", round(float((_p54[:, 2] - _old54[:, 2]).min() * 1000), 1),
                  "dxmax_mm", round(float(np.abs(_p54[:, 0] - _old54[:, 0]).max() * 1000), 1))

# FACE_OVAL2 (2026-12-25 local sobre 572d3f1, Lucas autorizou a
# ponta; rosto amassado/achatado/degraus/nao redondo/feio).
# Diagnostico medido (skin.face.003, GLB f23d8219): xmax salta
# 64,9->73,1->82,4 mm de y1590 a y1610 (derivada ~0,9, prateleira
# na altura da boca) e fica reto 82-84 mm ate y1670 (lados retos =
# quadrado); z frontal x60-75 salta 39,8 (y1600) -> 91,4 mm
# (y1605), penhasco/degrau horizontal; banda densa em y1595.
# Malha fonte, geometria pura, zero cor/normal: silhueta remapeada
# pra oval continua (xmax alvo por faixa y, derivada suave, mais
# estreita na mandibula/bochecha baixa, centro/boca/olho intactos)
# + wrap extra gradual da borda da bochecha (expoente 2, sem
# penhasco). Contato segue runtime; queixo nunca avanca.
# HF_FACE_OVAL2=0 reproduz 572d3f1 (f23d8219).
if E("FACE_OVAL2", 1.0):
    _s55 = E("FACE_OVAL2_S", 1.25)
    _wrap55 = E("FACE_OVAL2_WRAP_MM", 16.0)
    _ty55 = np.array([1550, 1560, 1570, 1580, 1590, 1600, 1610,
                      1620, 1630, 1640, 1650, 1660, 1670, 1680, 1690],
                     dtype=np.float64)
    _cx55 = np.array([32.0, 36.7, 45.6, 54.4, 64.9, 73.1, 82.4,
                      82.6, 83.7, 81.8, 81.7, 82.4, 80.9, 71.2, 62.9])
    _tx55 = np.array([30.0, 34.0, 41.0, 48.5, 56.0, 63.0, 69.5,
                      75.0, 78.5, 80.0, 80.0, 79.0, 76.0, 69.0, 61.0])
    for _mp55 in g["meshes"][HEAD]["primitives"]:
        _mn55 = g["materials"][_mp55["material"]].get("name", "") \
            if "material" in _mp55 else ""
        if _mn55 not in ("skin.face.003", "skin.face.004"):
            continue
        _p55 = acc(_mp55["attributes"]["POSITION"]).astype(np.float64)
        _old55 = _p55.copy()
        _mm55 = _p55 * 1000.0
        _ax55 = np.abs(_mm55[:, 0])
        _cur55 = np.maximum(np.interp(_mm55[:, 1], _ty55, _cx55), 1.0)
        _tg55 = np.interp(_mm55[:, 1], _ty55, _tx55)
        _ew55 = ss(0.15, 0.95, _ax55 / _cur55) \
            * ss(1552, 1580, _mm55[:, 1]) \
            * (1.0 - ss(1678, 1705, _mm55[:, 1]))
        _p55[:, 0] *= 1.0 + _s55 * (_tg55 / _cur55 - 1.0) * _ew55
        _ax55 = np.abs(_p55[:, 0] * 1000.0)
        if _wrap55:
            _p55[:, 2] -= _wrap55 / 1000.0 \
                * np.clip(_ax55 / 80.0, 0.0, 1.1) ** 2 \
                * ss(20, 70, _mm55[:, 2]) \
                * ss(1575, 1605, _mm55[:, 1]) \
                * (1.0 - ss(1645, 1680, _mm55[:, 1]))
        if np.abs(_p55 - _old55).max() > 0:
            write_acc(_mp55["attributes"]["POSITION"], _p55.astype("f4"))
            print("FACE_OVAL2", _mn55, "S", _s55, "wrap", _wrap55,
                  "dxmax_mm", round(float(np.abs(_p55[:, 0] - _old55[:, 0]).max() * 1000), 1),
                  "dzmin_mm", round(float((_p55[:, 2] - _old55[:, 2]).min() * 1000), 1))


# FACE_DOME3D (2026-12-25 local sobre e811bbe autorizado por
# Lucas: rosto amassado/achatado/estranho, degraus, nao redondo,
# feio -- volume redondo 3D sem achatar, sem degrau).
# Diagnostico medido (skin.face.003, GLB c246acc3): frente da
# bochecha x40-60 e placa vertical z~100-103 mm de y1585 a y1640;
# lateral x60-75 nao existe a frente abaixo de y1610 e salta
# z20,5 (y1610) -> 75,9 mm (y1615): penhasco horizontal/degrau
# na bochecha baixa, casca lateral recuada. Malha fonte,
# geometria pura, zero cor/normal: domo convexo da bochecha
# (z avanca maximo no centro da bochecha, fade centro/boca/olho/
# queixo) + preenchimento da casca lateral recuada sob o degrau
# (z avanca onde |x| grande e y~1603) + alargamento leve da
# bochecha baixa. Volume soma, nada achata/recua; contato segue
# runtime, queixo nunca avanca, olho/boca/morphs intocados.
# HF_FACE_DOME3D=0 reproduz e811bbe (c246acc3).
if E("FACE_DOME3D", 1.0):
    _dome56 = E("FACE_DOME3D_DOME_MM", 16.0)
    _fill56 = E("FACE_DOME3D_FILL_MM", 30.0)
    _out56 = E("FACE_DOME3D_OUT_MM", 5.0)
    _outlow56 = E("FACE_DOME3D_OUTLOW_MM", 7.0)
    _fz056 = E("FACE_DOME3D_FILL_Z0", -50.0)
    _fz156 = E("FACE_DOME3D_FILL_Z1", 10.0)
    for _mp56 in g["meshes"][HEAD]["primitives"]:
        _mn56 = g["materials"][_mp56["material"]].get("name", "") \
            if "material" in _mp56 else ""
        if _mn56 not in ("skin.face.003", "skin.face.004"):
            continue
        _p56 = acc(_mp56["attributes"]["POSITION"]).astype(np.float64)
        _old56 = _p56.copy()
        _mm56 = _p56 * 1000.0
        _ax56 = np.abs(_mm56[:, 0])
        _sig56 = np.where(_mm56[:, 1] < 1620.0, 45.0, 28.0)
        _yw56 = np.exp(-0.5 * ((_mm56[:, 1] - 1620.0) / _sig56) ** 2)
        _lat56 = ss(25, 55, _ax56) * (1.0 - 0.35 * ss(70, 85, _ax56))
        _front56 = ss(0, 60, _mm56[:, 2])
        _p56[:, 2] += _dome56 / 1000.0 * _lat56 * _yw56 * _front56
        _p56[:, 2] += _fill56 / 1000.0 * ss(45, 68, _ax56) \
            * np.exp(-0.5 * ((_mm56[:, 1] - 1603.0) / 20.0) ** 2) \
            * ss(_fz056, _fz156, _mm56[:, 2])
        _p56[:, 0] += np.sign(_mm56[:, 0]) * _out56 / 1000.0 \
            * ss(35, 70, _ax56) * _yw56 * _front56
        _p56[:, 0] += np.sign(_mm56[:, 0]) * _outlow56 / 1000.0 \
            * ss(30, 55, _ax56) \
            * np.exp(-0.5 * ((_mm56[:, 1] - 1600.0) / 28.0) ** 2) \
            * _front56
        if np.abs(_p56 - _old56).max() > 0:
            write_acc(_mp56["attributes"]["POSITION"], _p56.astype("f4"))
            print("FACE_DOME3D", _mn56, "dome", _dome56,
                  "fill", _fill56, "out", _out56, "outlow", _outlow56,
                  "dzmax_mm", round(float((_p56[:, 2] - _old56[:, 2]).max() * 1000), 1),
                  "dxmax_mm", round(float(np.abs(_p56[:, 0] - _old56[:, 0]).max() * 1000), 1))


# FACE_STEP (2026-12-25 local sobre 8146d3b autorizado por Lucas:
# rosto amassado/achatado/degraus/nao redondo/feio).
# Diagnostico medido (skin.face.003, GLB 690888b3): xmax salta
# 61,6 (y1600) -> 74,0 mm (y1610), prateleira lateral aparece de
# uma vez; z x55-68 salta 95,9 (y1590) -> 116,3 mm (y1600):
# linha de degrau horizontal na bochecha. Malha fonte, geometria
# pura, zero cor/normal: volume soma sob a prateleira (alarga a
# bochecha baixa em rampa suave y~1598 + avanca a casca lateral
# recuada y~1592), nada recua/achata; contato segue runtime,
# queixo nunca avanca, olho/boca/morphs intocados.
# HF_FACE_STEP=0 reproduz 8146d3b (690888b3).
if E("FACE_STEP", 1.0):
    _out57 = E("FACE_STEP_OUT_MM", 14.0)
    _fill57 = E("FACE_STEP_FILL_MM", 22.0)
    for _mp57 in g["meshes"][HEAD]["primitives"]:
        _mn57 = g["materials"][_mp57["material"]].get("name", "") \
            if "material" in _mp57 else ""
        if _mn57 not in ("skin.face.003", "skin.face.004"):
            continue
        _p57 = acc(_mp57["attributes"]["POSITION"]).astype(np.float64)
        _old57 = _p57.copy()
        _mm57 = _p57 * 1000.0
        _ax57 = np.abs(_mm57[:, 0])
        _front57 = ss(0, 60, _mm57[:, 2])
        _p57[:, 0] += np.sign(_mm57[:, 0]) * _out57 / 1000.0 \
            * ss(28, 52, _ax57) \
            * np.exp(-0.5 * ((_mm57[:, 1] - 1598.0) / 17.0) ** 2) \
            * _front57
        _p57[:, 2] += _fill57 / 1000.0 * ss(42, 60, _ax57) \
            * np.exp(-0.5 * ((_mm57[:, 1] - 1592.0) / 14.0) ** 2) \
            * ss(-30, 40, _mm57[:, 2])
        if np.abs(_p57 - _old57).max() > 0:
            write_acc(_mp57["attributes"]["POSITION"], _p57.astype("f4"))
            print("FACE_STEP", _mn57, "out", _out57, "fill", _fill57,
                  "dxmax_mm", round(float(np.abs(_p57[:, 0] - _old57[:, 0]).max() * 1000), 1),
                  "dzmax_mm", round(float((_p57[:, 2] - _old57[:, 2]).max() * 1000), 1))

# FACE_WRAP3D (2026-12-25 local sobre 5285465 autorizado por Lucas:
# rosto amassado/achatado/degraus/nao redondo/feio).
# Diagnostico medido (skin.face.003, GLB 89221895): terco inferior
# placa trapezoidal larga/plana -- z frontal ~106-114 mm reto de
# x20 a x68 em y1590-1610 (secao transversal reta, nao arco), cantos
# pontudos xmax71,5 em y1590 sobre queixo xmax56,0 em y1580.
# Malha fonte, geometria pura, zero cor/normal: wrap elipsoidal --
# z recua progressivo com |x| (arco convexo, centro/boca/nariz
# intactos), canto da placa arredonda puxando x p/ dentro em curva
# continua (sem taper esqueletico, sem alargar mandibula), volume
# soma no meio da bochecha onde recuar achataria. Contato segue
# runtime, queixo nunca avanca, olho/boca/morphs intocados.
# HF_FACE_WRAP3D=0 reproduz 5285465 (89221895).
if E("FACE_WRAP3D", 1.0):
    _wrap58 = E("FACE_WRAP3D_WRAP_MM", 24.0)
    _corner58 = E("FACE_WRAP3D_CORNER_MM", 16.0)
    _vol58 = E("FACE_WRAP3D_VOL_MM", 8.0)
    for _mp58 in g["meshes"][HEAD]["primitives"]:
        _mn58 = g["materials"][_mp58["material"]].get("name", "") \
            if "material" in _mp58 else ""
        if _mn58 not in ("skin.face.003", "skin.face.004"):
            continue
        _p58 = acc(_mp58["attributes"]["POSITION"]).astype(np.float64)
        _old58 = _p58.copy()
        _mm58 = _p58 * 1000.0
        _ax58 = np.abs(_mm58[:, 0])
        _front58 = ss(55, 85, _mm58[:, 2])
        _yw58 = ss(1562, 1588, _mm58[:, 1]) \
            * (1.0 - ss(1632, 1662, _mm58[:, 1]))
        _p58[:, 2] -= _wrap58 / 1000.0 * ss(22, 68, _ax58) ** 2 \
            * _yw58 * _front58
        _p58[:, 0] -= np.sign(_mm58[:, 0]) * _corner58 / 1000.0 \
            * ss(46, 68, _ax58) \
            * np.exp(-0.5 * ((_mm58[:, 1] - 1596.0) / 20.0) ** 2) \
            * _front58
        _p58[:, 2] += _vol58 / 1000.0 * ss(16, 34, _ax58) \
            * (1.0 - ss(44, 62, _ax58)) \
            * np.exp(-0.5 * ((_mm58[:, 1] - 1606.0) / 30.0) ** 2) \
            * _front58
        if np.abs(_p58 - _old58).max() > 0:
            write_acc(_mp58["attributes"]["POSITION"], _p58.astype("f4"))
            print("FACE_WRAP3D", _mn58, "wrap", _wrap58,
                  "corner", _corner58, "vol", _vol58,
                  "dzmin_mm", round(float((_p58[:, 2] - _old58[:, 2]).min() * 1000), 1),
                  "dzmax_mm", round(float((_p58[:, 2] - _old58[:, 2]).max() * 1000), 1),
                  "dxmax_mm", round(float(np.abs(_p58[:, 0] - _old58[:, 0]).max() * 1000), 1))

# FACE_ARC3D (2026-12-25 local sobre 0ac5f30 autorizado por Lucas:
# rosto amassado/achatado/degraus/nao redondo/feio).
# Diagnostico medido (skin.face.003, GLB 3d3d8d42): parede olho-boca
# e placa frontal reta -- z ~112-116 mm constante de x0 a x40 em
# y1600-1640, depois penhasco x50 z~94, x60 z~59-85 (secao caixa,
# nao arco; FACE_WRAP3D so recuava ss(22,68)^2, x40 so 3,6 mm).
# xmax salta 70,3 (y1600) -> 78,5 mm (y1610) -> 82,0 (y1630):
# prateleira/degrau horizontal. Malha fonte, geometria pura, zero
# cor/normal: arco elipsoidal saturante do terco medio (z recua
# progressivo desde x18, centro/nariz/boca/olho intactos), prateleira
# arredonda puxando x p/ dentro em y1612-1648 (sem alargar mandibula,
# sem taper esqueletico: volume soma no meio da bochecha). Contato
# segue runtime, queixo nunca avanca, morphs intocados.
# HF_FACE_ARC3D=0 reproduz 0ac5f30 (3d3d8d42).
if E("FACE_ARC3D", 1.0):
    _arc59 = E("FACE_ARC3D_ARC_MM", 26.0)
    _shelf59 = E("FACE_ARC3D_SHELF_MM", 14.0)
    _vol59 = E("FACE_ARC3D_VOL_MM", 8.0)
    _drop59 = E("FACE_ARC3D_DROP_MM", 10.0)
    for _mp59 in g["meshes"][HEAD]["primitives"]:
        _mn59 = g["materials"][_mp59["material"]].get("name", "") \
            if "material" in _mp59 else ""
        if _mn59 not in ("skin.face.003", "skin.face.004"):
            continue
        _p59 = acc(_mp59["attributes"]["POSITION"]).astype(np.float64)
        _old59 = _p59.copy()
        _mm59 = _p59 * 1000.0
        _ax59 = np.abs(_mm59[:, 0])
        _front59 = ss(55, 85, _mm59[:, 2])
        _yw59 = ss(1578, 1602, _mm59[:, 1]) \
            * (1.0 - ss(1646, 1670, _mm59[:, 1]))
        _arcw59 = 1.0 - np.exp(-(np.maximum(_ax59 - 18.0, 0.0) / 38.0) ** 2)
        _p59[:, 2] -= _arc59 / 1000.0 * _arcw59 * _yw59 * _front59
        _side59 = ss(-10, 50, _mm59[:, 2])
        _p59[:, 0] -= np.sign(_mm59[:, 0]) * _shelf59 / 1000.0 \
            * ss(52, 72, _ax59) \
            * np.exp(-0.5 * ((_mm59[:, 1] - 1628.0) / 26.0) ** 2) \
            * _side59
        _p59[:, 1] -= _drop59 / 1000.0 * ss(48, 70, _ax59) \
            * np.exp(-0.5 * ((_mm59[:, 1] - 1628.0) / 24.0) ** 2) \
            * _side59
        _p59[:, 2] += _vol59 / 1000.0 * ss(20, 36, _ax59) \
            * (1.0 - ss(46, 64, _ax59)) \
            * np.exp(-0.5 * ((_mm59[:, 1] - 1620.0) / 34.0) ** 2) \
            * _front59
        if np.abs(_p59 - _old59).max() > 0:
            write_acc(_mp59["attributes"]["POSITION"], _p59.astype("f4"))
            print("FACE_ARC3D", _mn59, "arc", _arc59,
                  "shelf", _shelf59, "vol", _vol59, "drop", _drop59,
                  "dzmin_mm", round(float((_p59[:, 2] - _old59[:, 2]).min() * 1000), 1),
                  "dzmax_mm", round(float((_p59[:, 2] - _old59[:, 2]).max() * 1000), 1),
                  "dxmax_mm", round(float(np.abs(_p59[:, 0] - _old59[:, 0]).max() * 1000), 1))

# FACE_JAWARC (2026-12-25 local sobre f5ab81b autorizado por Lucas:
# rosto amassado/achatado/degraus/nao redondo/feio).
# Diagnostico medido (skin.face.003, GLB 614770c9): canto inferior da
# bochecha e esquina de placa -- xmax 60,5 (y1590) -> 62,6 -> 66,0 ->
# 70,2 mm (y1620) com z frontal x40 saltando 52 (y1580) -> 121 mm
# (y1590): prateleira horizontal na altura da boca, underside do
# queixo reto (ymin frontal 1575 plano, espinho no perfil) e faixa
# COLOR_0 rosa com bordas horizontais duras (g 0,74-0,80 em
# y1600-1620 contra 0,95 em y1640+, rosto unshaded = degrau de cor).
# Tentativas fill-forward (avancar o recesso, quadrou a mandibula) e
# esquina entrando/recuando (taper V esqueletico + lascas pretas na
# funda) rejeitadas na folha. Malha fonte: arco convexo da esquina
# somando massa lateral em x na altura da boca (silhueta oval sem
# plano frontal novo: centro/boca/olho intactos, queixo nunca avanca),
# underside desce em arco atras da ponta (queixo bola, nao espinho)
# e o degrau de cor suaviza na vertical (detalhe de superficie
# assado, forma vem da geometria). Contato runtime, morphs intocados.
# HF_FACE_JAWARC=0 reproduz f5ab81b (614770c9).
if E("FACE_JAWARC", 1.0):
    _in60 = E("FACE_JAWARC_IN_MM", 0.0)
    _out60 = E("FACE_JAWARC_OUT_MM", 10.0)
    _slope60 = E("FACE_JAWARC_SLOPE_MM", 0.0)
    _chin60 = E("FACE_JAWARC_CHIN_MM", 6.0)
    _feather60 = E("FACE_JAWARC_FEATHER", 0.4)
    for _mp60 in g["meshes"][HEAD]["primitives"]:
        _mn60 = g["materials"][_mp60["material"]].get("name", "") \
            if "material" in _mp60 else ""
        if _mn60 not in ("skin.face.003", "skin.face.004"):
            continue
        _p60 = acc(_mp60["attributes"]["POSITION"]).astype(np.float64)
        _old60 = _p60.copy()
        _mm60 = _p60 * 1000.0
        _ax60 = np.abs(_mm60[:, 0])
        _p60[:, 0] -= np.sign(_mm60[:, 0]) * _in60 / 1000.0 \
            * ss(38, 58, _ax60) \
            * np.exp(-0.5 * ((_mm60[:, 1] - 1594.0) / 20.0) ** 2) \
            * ss(-20, 40, _mm60[:, 2])
        _p60[:, 0] += np.sign(_mm60[:, 0]) * _out60 / 1000.0 \
            * ss(38, 56, _ax60) * (1.0 - ss(66, 78, _ax60)) \
            * np.exp(-0.5 * ((_mm60[:, 1] - 1592.0) / 21.0) ** 2) \
            * ss(-25, 35, _mm60[:, 2])
        _p60[:, 2] -= _slope60 / 1000.0 \
            * ss(30, 52, _ax60) * (1.0 - ss(64, 76, _ax60)) \
            * np.exp(-0.5 * ((_mm60[:, 1] - 1600.0) / 24.0) ** 2) \
            * ss(45, 85, _mm60[:, 2])
        _p60[:, 1] -= _chin60 / 1000.0 \
            * (1.0 - ss(16, 36, _ax60)) \
            * np.exp(-0.5 * ((_mm60[:, 1] - 1578.0) / 15.0) ** 2) \
            * ss(25, 65, _mm60[:, 2]) * (1.0 - ss(92, 118, _mm60[:, 2]))
        if np.abs(_p60 - _old60).max() > 0:
            write_acc(_mp60["attributes"]["POSITION"], _p60.astype("f4"))
        if _feather60 > 0 and _mn60 == "skin.face.003" \
                and "COLOR_0" in _mp60["attributes"]:
            _c60 = acc(_mp60["attributes"]["COLOR_0"]).astype(np.float64)
            _mask60 = (_mm60[:, 1] > 1555) & (_mm60[:, 1] < 1675) \
                & (_mm60[:, 2] > 25)
            _idx60 = np.where(_mask60)[0]
            _cell60 = np.floor(_p60[_idx60] / 0.016).astype(np.int64)
            _key60 = (_cell60[:, 0] + 64) * 100000 \
                + (_cell60[:, 1] - 80) * 1000 + (_cell60[:, 2] + 64)
            _uk60, _inv60 = np.unique(_key60, return_inverse=True)
            _sum60 = np.zeros((len(_uk60), _c60.shape[1]))
            np.add.at(_sum60, _inv60, _c60[_idx60])
            _mean60 = _sum60 / np.bincount(_inv60).astype(np.float64)[:, None]
            _pos60 = {int(k): i for i, k in enumerate(_uk60)}
            _cellu60 = np.zeros((len(_uk60), 3), dtype=np.int64)
            _cellu60[_inv60] = _cell60
            _smu60 = _mean60.copy()
            for _i60 in range(len(_uk60)):
                _acc60 = _mean60[_i60] * 2.0
                _n60 = 2.0
                for _dy60 in (-1, 1):
                    _k60 = int((_cellu60[_i60, 0] + 64) * 100000
                               + (_cellu60[_i60, 1] + _dy60 - 80) * 1000
                               + (_cellu60[_i60, 2] + 64))
                    _j60 = _pos60.get(_k60)
                    if _j60 is not None:
                        _acc60 += _mean60[_j60]
                        _n60 += 1.0
                _smu60[_i60] = _acc60 / _n60
            _c60[_idx60] = (1.0 - _feather60) * _c60[_idx60] \
                + _feather60 * _smu60[_inv60]
            write_acc(_mp60["attributes"]["COLOR_0"], _c60.astype("f4"))
        print("FACE_JAWARC", _mn60, "in", _in60, "slope", _slope60,
              "chin", _chin60, "feather", _feather60,
              "dzmin_mm", round(float((_p60[:, 2] - _old60[:, 2]).min() * 1000), 1),
              "dymin_mm", round(float((_p60[:, 1] - _old60[:, 1]).min() * 1000), 1),
              "dxmax_mm", round(float(np.abs(_p60[:, 0] - _old60[:, 0]).max() * 1000), 1))

# FACE_CHEEKOVAL (2026-12-25 local sobre b325cb1 autorizado por Lucas:
# rosto amassado/achatado/degraus/nao redondo/feio; placa rosa frontal
# plana + degrau de cor/geometria na bochecha).
# Diagnostico medido (skin.face.003, GLB 6b59f031): silhueta lateral
# em plato reto -- xmax 72,7 (y1600) 72,7 (y1610) 72,7 (y1620) 73,0
# (y1630) 73,5 (y1640) 73,8 (y1650) 74,0 mm (y1660): lado vertical
# reto = rosto quadrado/placa, sem pico oval. Secao frontal plana:
# z 114-120 mm constante de x10 a x40 em y1600-1640 (parede), faixa
# COLOR_0 rosa g 0,77-0,82 em y1590-1620 com borda dura em y1630
# (g 0,92) = linha horizontal de degrau no unshaded. Malha fonte:
# pico oval da silhueta (massa soma no pico y~1628, lados entram
# acima/abaixo em curva continua -- nao taper V: centro/queixo/boca/
# olho intactos, queixo nunca avanca), secao frontal vira arco
# (z recua saturante desde x30 + domo de volume no meio da bochecha,
# sem plano novo) e feather de cor 2D (x+y) apaga a borda dura da
# faixa rosa (detalhe de superficie; forma vem da geometria).
# Contato segue runtime, morphs intocados.
# HF_FACE_CHEEKOVAL=0 reproduz b325cb1 (6b59f031).
if E("FACE_CHEEKOVAL", 1.0):
    _peak61 = E("FACE_CHEEKOVAL_PEAK_MM", 8.0)
    _low61 = E("FACE_CHEEKOVAL_LOW_MM", 13.0)
    _high61 = E("FACE_CHEEKOVAL_HIGH_MM", 11.0)
    _arc61 = E("FACE_CHEEKOVAL_ARC_MM", 26.0)
    _dome61 = E("FACE_CHEEKOVAL_DOME_MM", 10.0)
    _feather61 = E("FACE_CHEEKOVAL_FEATHER", 0.85)
    for _mp61 in g["meshes"][HEAD]["primitives"]:
        _mn61 = g["materials"][_mp61["material"]].get("name", "") \
            if "material" in _mp61 else ""
        if _mn61 not in ("skin.face.003", "skin.face.004"):
            continue
        _p61 = acc(_mp61["attributes"]["POSITION"]).astype(np.float64)
        _old61 = _p61.copy()
        _mm61 = _p61 * 1000.0
        _ax61 = np.abs(_mm61[:, 0])
        _side61 = ss(-15, 45, _mm61[:, 2])
        _p61[:, 0] += np.sign(_mm61[:, 0]) * _peak61 / 1000.0 \
            * ss(46, 64, _ax61) * (1.0 - ss(70, 80, _ax61)) \
            * np.exp(-0.5 * ((_mm61[:, 1] - 1628.0) / 23.0) ** 2) \
            * _side61
        _p61[:, 0] -= np.sign(_mm61[:, 0]) * _low61 / 1000.0 \
            * ss(44, 62, _ax61) \
            * np.exp(-0.5 * ((_mm61[:, 1] - 1594.0) / 17.0) ** 2) \
            * _side61
        _p61[:, 0] -= np.sign(_mm61[:, 0]) * _high61 / 1000.0 \
            * ss(44, 62, _ax61) \
            * np.exp(-0.5 * ((_mm61[:, 1] - 1664.0) / 19.0) ** 2) \
            * _side61
        _front61 = ss(55, 85, _mm61[:, 2])
        _yw61 = ss(1582, 1606, _mm61[:, 1]) \
            * (1.0 - ss(1642, 1666, _mm61[:, 1]))
        _arcw61 = 1.0 - np.exp(-(np.maximum(_ax61 - 30.0, 0.0) / 30.0) ** 2)
        _p61[:, 2] -= _arc61 / 1000.0 * _arcw61 * _yw61 * _front61
        _p61[:, 2] += _dome61 / 1000.0 \
            * np.exp(-0.5 * ((_ax61 - 32.0) / 17.0) ** 2) \
            * np.exp(-0.5 * ((_mm61[:, 1] - 1618.0) / 32.0) ** 2) \
            * _front61
        if np.abs(_p61 - _old61).max() > 0:
            write_acc(_mp61["attributes"]["POSITION"], _p61.astype("f4"))
        if _feather61 > 0 and _mn61 == "skin.face.003" \
                and "COLOR_0" in _mp61["attributes"]:
            _c61 = acc(_mp61["attributes"]["COLOR_0"]).astype(np.float64)
            _mask61 = (_mm61[:, 1] > 1555) & (_mm61[:, 1] < 1685) \
                & (_mm61[:, 2] > 25)
            _idx61 = np.where(_mask61)[0]
            _cell61 = np.floor(_p61[_idx61] / 0.016).astype(np.int64)
            _key61 = (_cell61[:, 0] + 64) * 100000 \
                + (_cell61[:, 1] - 80) * 1000 + (_cell61[:, 2] + 64)
            _uk61, _inv61 = np.unique(_key61, return_inverse=True)
            _sum61 = np.zeros((len(_uk61), _c61.shape[1]))
            np.add.at(_sum61, _inv61, _c61[_idx61])
            _mean61 = _sum61 / np.bincount(_inv61).astype(np.float64)[:, None]
            _pos61 = {int(k): i for i, k in enumerate(_uk61)}
            _cellu61 = np.zeros((len(_uk61), 3), dtype=np.int64)
            _cellu61[_inv61] = _cell61
            _smu61 = _mean61.copy()
            for _i61 in range(len(_uk61)):
                _acc61 = _mean61[_i61] * 2.0
                _n61 = 2.0
                for _dx61, _dy61 in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                    _k61 = int((_cellu61[_i61, 0] + _dx61 + 64) * 100000
                               + (_cellu61[_i61, 1] + _dy61 - 80) * 1000
                               + (_cellu61[_i61, 2] + 64))
                    _j61 = _pos61.get(_k61)
                    if _j61 is not None:
                        _acc61 += _mean61[_j61]
                        _n61 += 1.0
                _smu61[_i61] = _acc61 / _n61
            _c61[_idx61] = (1.0 - _feather61) * _c61[_idx61] \
                + _feather61 * _smu61[_inv61]
            write_acc(_mp61["attributes"]["COLOR_0"], _c61.astype("f4"))
        print("FACE_CHEEKOVAL", _mn61, "peak", _peak61, "low", _low61,
              "high", _high61, "arc", _arc61, "dome", _dome61,
              "feather", _feather61,
              "dzmin_mm", round(float((_p61[:, 2] - _old61[:, 2]).min() * 1000), 1),
              "dzmax_mm", round(float((_p61[:, 2] - _old61[:, 2]).max() * 1000), 1),
              "dxmax_mm", round(float(np.abs(_p61[:, 0] - _old61[:, 0]).max() * 1000), 1))

# FACE_WALLVOL (2026-12-25 local sobre eb2892a autorizado por Lucas:
# placa rosa frontal legivel + degraus; rosto amassado/nao redondo).
# Diagnostico medido (skin.face.003, GLB 327e8933): parede olho-boca
# plana z 120-131 mm constante x0-40/y1600-1650, degrau vertical
# +14 mm em y1650->1660 (z130->144), faixa COLOR_0 rosa retangular
# g 0,80-0,85 y1600-1620 -> 0,91-0,93 y1630 -> 0,99 y1650 e degrau
# lateral x45 g0,85 vs centro 0,97 = placa com linhas horizontais.
# Fonte/bake: domo largo de volume na parede (gaussiana larga x30/
# y1630, nao dose pontual hamster), preenchimento do vale y1652
# (curva vertical continua ate a testa, sem degrau) e blush
# redistribuido em oval gaussiano (superficie; forma vem do domo).
# Centro/boca/olho/queixo intactos (queixo nunca avanca), contato
# runtime intocado. HF_FACE_WALLVOL=0 reproduz eb2892a (327e8933).
if E("FACE_WALLVOL", 1.0):
    _dome62 = E("FACE_WALLVOL_DOME_MM", 12.0)
    _step62 = E("FACE_WALLVOL_STEP_MM", 8.0)
    _blush62 = E("FACE_WALLVOL_BLUSH", 0.85)
    for _mp62 in g["meshes"][HEAD]["primitives"]:
        _mn62 = g["materials"][_mp62["material"]].get("name", "") \
            if "material" in _mp62 else ""
        if _mn62 not in ("skin.face.003", "skin.face.004"):
            continue
        _p62 = acc(_mp62["attributes"]["POSITION"]).astype(np.float64)
        _old62 = _p62.copy()
        _mm62 = _p62 * 1000.0
        _ax62 = np.abs(_mm62[:, 0])
        _front62 = ss(55, 85, _mm62[:, 2])
        _p62[:, 2] += _dome62 / 1000.0 \
            * np.exp(-0.5 * ((_ax62 - 30.0) / 22.0) ** 2) \
            * np.exp(-0.5 * ((_mm62[:, 1] - 1630.0) / 34.0) ** 2) \
            * _front62
        _p62[:, 2] += _step62 / 1000.0 \
            * np.exp(-0.5 * ((_mm62[:, 1] - 1652.0) / 11.0) ** 2) \
            * np.exp(-0.5 * (_ax62 / 40.0) ** 2) \
            * _front62
        if np.abs(_p62 - _old62).max() > 0:
            write_acc(_mp62["attributes"]["POSITION"], _p62.astype("f4"))
        if _blush62 > 0 and _mn62 == "skin.face.003" \
                and "COLOR_0" in _mp62["attributes"]:
            _c62 = acc(_mp62["attributes"]["COLOR_0"]).astype(np.float64)
            _oval62 = np.exp(-0.5 * ((_ax62 - 34.0) / 20.0) ** 2
                             - 0.5 * ((_mm62[:, 1] - 1618.0) / 25.0) ** 2)
            _tgt62 = 0.97 - 0.17 * _oval62
            _w62 = _blush62 * ss(1580, 1600, _mm62[:, 1]) \
                * (1.0 - ss(1655, 1675, _mm62[:, 1])) \
                * (1.0 - ss(58, 70, _ax62)) * _front62
            _ratio62 = np.where(_c62[:, 1] > 0.05,
                                ((1.0 - _w62) * _c62[:, 1]
                                 + _w62 * _tgt62) / np.maximum(_c62[:, 1], 0.05),
                                1.0)
            _c62[:, 1] *= _ratio62
            if _c62.shape[1] > 2:
                _c62[:, 2] *= np.sqrt(np.maximum(_ratio62, 0.0))
            write_acc(_mp62["attributes"]["COLOR_0"], _c62.astype("f4"))
        print("FACE_WALLVOL", _mn62, "dome", _dome62, "step", _step62,
              "blush", _blush62,
              "dzmax_mm", round(float((_p62[:, 2] - _old62[:, 2]).max() * 1000), 1))

# FACE_SIDEWRAP (2026-12-25 local sobre f0b8ee1 autorizado por Lucas:
# rosto amassado/achatado/degraus/nao redondo). Diagnostico medido
# (skin.face.003, GLB 410d4dd3): parede frontal plana z132-137 mm de
# x0 a x40 em y1580-1650 e penhasco lateral x50->60 (z126->102->68
# em y1620; 120->78->58 em y1590) = borda legivel da placa rosa
# (COLOR_0 g0,80-0,87 x15-60 contra centro 0,90 e testa 0,99).
# Fonte/bake: lateral da bochecha gira pra frente em arco continuo
# (wrap +z crescente de x36 a x68, janela y1578-1685, so frente),
# fechando o penhasco sem mover silhueta/centro/boca/olho/queixo
# (queixo nunca avanca); cor de superficie coadjuvante levanta o
# rosa da placa pra perto da pele mantendo oval de blush.
# Contato runtime intocado. HF_FACE_SIDEWRAP=0 reproduz f0b8ee1.
if E("FACE_SIDEWRAP", 1.0):
    _wrap63 = E("FACE_SIDEWRAP_MM", 20.0)
    _soft63 = E("FACE_SIDEWRAP_SOFT", 0.7)
    _dip63 = E("FACE_SIDEWRAP_DIP_MM", 0.0)
    # Correcao Lucas 2026-12-25 22:39: rosto cada vez menor, parar de
    # encolher/estreitar; direcao e largura e massa redonda real.
    # WIDE soma massa pra fora (xmax cresce), nunca subtrai.
    _wide63 = E("FACE_SIDEWRAP_WIDE_MM", 14.0)
    for _mp63 in g["meshes"][HEAD]["primitives"]:
        _mn63 = g["materials"][_mp63["material"]].get("name", "") \
            if "material" in _mp63 else ""
        if _mn63 not in ("skin.face.003", "skin.face.004"):
            continue
        _p63 = acc(_mp63["attributes"]["POSITION"]).astype(np.float64)
        _old63 = _p63.copy()
        _mm63 = _p63 * 1000.0
        _ax63 = np.abs(_mm63[:, 0])
        _yw63 = ss(1578, 1600, _mm63[:, 1]) \
            * (1.0 - ss(1662, 1685, _mm63[:, 1]))
        _front63 = ss(20, 55, _mm63[:, 2])
        _p63[:, 2] += _wrap63 / 1000.0 * ss(36, 68, _ax63) \
            * _yw63 * _front63
        _p63[:, 0] += np.sign(_mm63[:, 0]) * _wide63 / 1000.0 \
            * ss(28, 62, _ax63) \
            * np.exp(-0.5 * ((_mm63[:, 1] - 1622.0) / 46.0) ** 2) \
            * ss(E("FACE_SIDEWRAP_WIDE_Z0", 0.0),
                 E("FACE_SIDEWRAP_WIDE_Z1", 50.0), _mm63[:, 2])
        _p63[:, 2] -= _dip63 / 1000.0 \
            * np.exp(-0.5 * ((_ax63 - 42.0) / 8.0) ** 2) \
            * _yw63 * ss(55, 85, _mm63[:, 2])
        if np.abs(_p63 - _old63).max() > 0:
            write_acc(_mp63["attributes"]["POSITION"], _p63.astype("f4"))
        if _soft63 > 0 and _mn63 == "skin.face.003" \
                and "COLOR_0" in _mp63["attributes"]:
            _c63 = acc(_mp63["attributes"]["COLOR_0"]).astype(np.float64)
            _oval63 = np.exp(-0.5 * ((_ax63 - 34.0) / 20.0) ** 2
                             - 0.5 * ((_mm63[:, 1] - 1618.0) / 25.0) ** 2)
            _tgt63 = np.maximum(_c63[:, 1], 0.94 - 0.10 * _oval63)
            _w63 = _soft63 * ss(1575, 1595, _mm63[:, 1]) \
                * (1.0 - ss(1655, 1675, _mm63[:, 1])) \
                * (1.0 - ss(60, 72, _ax63)) * ss(55, 85, _mm63[:, 2])
            _ratio63 = np.where(_c63[:, 1] > 0.05,
                                ((1.0 - _w63) * _c63[:, 1]
                                 + _w63 * _tgt63) / np.maximum(_c63[:, 1], 0.05),
                                1.0)
            _c63[:, 1] *= _ratio63
            if _c63.shape[1] > 2:
                _c63[:, 2] *= np.sqrt(np.maximum(_ratio63, 0.0))
            write_acc(_mp63["attributes"]["COLOR_0"], _c63.astype("f4"))
        print("FACE_SIDEWRAP", _mn63, "wrap", _wrap63, "soft", _soft63,
              "dip", _dip63, "wide", _wide63,
              "dxmax_mm", round(float(np.abs(_p63[:, 0] - _old63[:, 0]).max() * 1000), 1),
              "dzmin_mm", round(float((_p63[:, 2] - _old63[:, 2]).min() * 1000), 1),
              "dzmax_mm", round(float((_p63[:, 2] - _old63[:, 2]).max() * 1000), 1))

    # Bochecha mais larga/avancada expoe cabelo lateral que estava
    # atras da casca (lascas pretas na folha E/F/H): moldura recua
    # mais atras da casca nova e abre pra fora, franja prim1 intacta.
    _hdz63 = E("FACE_SIDEWRAP_HAIR_DZ", -20.0)
    _hdx63 = E("FACE_SIDEWRAP_HAIR_DX", 10.0)
    for _hi63, _mp63 in enumerate(g["meshes"][HAIRF]["primitives"]):
        if _hi63 == 1:
            continue
        _p63 = acc(_mp63["attributes"]["POSITION"]).astype(np.float64)
        _old63 = _p63.copy()
        _mm63 = _p63 * 1000.0
        _w63 = ss(40, 58, np.abs(_mm63[:, 0])) \
            * ss(1558, 1582, _mm63[:, 1]) \
            * (1.0 - ss(1648, 1672, _mm63[:, 1])) \
            * ss(38, 62, _mm63[:, 2])
        _p63[:, 2] += _hdz63 / 1000.0 * _w63
        _p63[:, 0] += np.sign(_mm63[:, 0]) * _hdx63 / 1000.0 * _w63
        if np.abs(_p63 - _old63).max() > 0:
            write_acc(_mp63["attributes"]["POSITION"], _p63.astype("f4"))
            print("FACE_SIDEWRAP cabelo prim", _hi63, "dz", _hdz63,
                  "dx", _hdx63, "moved", int((_w63 > 0.01).sum()))

# FACE_BIGROUND (2026-12-25 local sobre c8b4e5c autorizado por Lucas:
# "rosto cada vez menor, formato nao redondo" + prioridade "perfil
# boca aberta bem feio"). Diagnostico medido (skin.face.003, GLB
# 54397386): xmax 84,7 mm (y1630) mas mandibula y1590 so 71,9 e
# testa y1680 68,1 = rosto pequeno/estreito fora do pico; parede
# frontal z135-137 mm constante x0-45/y1590-1650 com penhasco
# lateral (z@x45-60 123, z@x60-90 86-106) = placa. PERFIL boca
# aberta: labio boca.fonte zmax 134 mm ATRAS da parede da bochecha
# z136, entao a placa rosa cobre a boca inteira no perfil funda/
# retirada, queixo vira espinho rosa sob o disco, sem selo legivel,
# underside diagonal reto. Fonte/bake, SOMANDO massa (nunca
# encolhe/estreita): (1) largura larga convexa +x gaussiana larga
# y1618 (silhueta cresce em mandibula/bochecha/tempora), (2) massa
# perioral macia +z centrada na boca y1588 trazendo labio/selo pra
# FRENTE da parede da bochecha no perfil -- sigma assimetrica
# (abaixo 13 mm: ponta do queixo y<=1560 quase nao move, queixo
# nunca avanca; acima 20 mm: nariz intacto), boca.fonte acompanha
# so nos verts frontais, (3) arco de mandibula desce underside
# lateral (queixo bola, sem espinho), (4) lateral da bochecha gira
# pra frente fechando o penhasco em arco continuo, (5) cabelo
# lateral recua/abre atras da casca nova. Cor so coadjuvante.
# Contato/selo segue runtime, morphs intocados.
# HF_FACE_BIGROUND=0 reproduz c8b4e5c (54397386).
if E("FACE_BIGROUND", 1.0):
    _wide64 = E("FACE_BIGROUND_WIDE_MM", 11.0)
    _muz64 = E("FACE_BIGROUND_MUZZLE_MM", 7.0)
    _jaw64 = E("FACE_BIGROUND_JAW_MM", 10.0)
    _wrap64 = E("FACE_BIGROUND_WRAP_MM", 10.0)
    _soft64 = E("FACE_BIGROUND_SOFT", 0.35)
    _boca64 = E("FACE_BIGROUND_BOCA", 0.0)
    _chin64 = E("FACE_BIGROUND_CHIN_MM", 9.0)
    for _mp64 in g["meshes"][HEAD]["primitives"]:
        _mn64 = g["materials"][_mp64["material"]].get("name", "") \
            if "material" in _mp64 else ""
        if _mn64 not in ("skin.face.003", "skin.face.004", "skin.lips"):
            continue
        _p64 = acc(_mp64["attributes"]["POSITION"]).astype(np.float64)
        _old64 = _p64.copy()
        _mm64 = _p64 * 1000.0
        _ax64 = np.abs(_mm64[:, 0])
        if _mn64 != "skin.lips":
            _p64[:, 0] += np.sign(_mm64[:, 0]) * _wide64 / 1000.0 \
                * ss(18, 58, _ax64) \
                * np.exp(-0.5 * ((_mm64[:, 1] - 1618.0) / 58.0) ** 2) \
                * ss(-10, 45, _mm64[:, 2])
            _p64[:, 2] += _wrap64 / 1000.0 * ss(48, 78, _ax64) \
                * np.exp(-0.5 * ((_mm64[:, 1] - 1610.0) / 55.0) ** 2) \
                * ss(20, 60, _mm64[:, 2])
            _p64[:, 1] -= _jaw64 / 1000.0 \
                * ss(22, 48, _ax64) * (1.0 - ss(62, 82, _ax64)) \
                * np.exp(-0.5 * ((_mm64[:, 1] - 1578.0) / 20.0) ** 2) \
                * ss(0, 45, _mm64[:, 2])
        if _mn64 != "skin.lips":
            _p64[:, 1] -= _chin64 / 1000.0 \
                * np.exp(-0.5 * (_ax64 / 30.0) ** 2) \
                * np.exp(-0.5 * ((_mm64[:, 1] - 1566.0) / 15.0) ** 2) \
                * ss(15, 55, _mm64[:, 2])
        _sig64 = np.where(_mm64[:, 1] < 1588.0, 13.0, 20.0)
        _p64[:, 2] += _muz64 / 1000.0 \
            * np.exp(-0.5 * (_ax64 / 30.0) ** 2) \
            * np.exp(-0.5 * ((_mm64[:, 1] - 1588.0) / _sig64) ** 2) \
            * ss(45, 85, _mm64[:, 2])
        if np.abs(_p64 - _old64).max() > 0:
            write_acc(_mp64["attributes"]["POSITION"], _p64.astype("f4"))
        if _soft64 > 0 and _mn64 == "skin.face.003" \
                and "COLOR_0" in _mp64["attributes"]:
            _c64 = acc(_mp64["attributes"]["COLOR_0"]).astype(np.float64)
            _oval64 = np.exp(-0.5 * ((_ax64 - 36.0) / 22.0) ** 2
                             - 0.5 * ((_mm64[:, 1] - 1620.0) / 27.0) ** 2)
            _tgt64 = np.maximum(_c64[:, 1], 0.95 - 0.10 * _oval64)
            _w64 = _soft64 * ss(1570, 1592, _mm64[:, 1]) \
                * (1.0 - ss(1658, 1678, _mm64[:, 1])) \
                * ss(30, 55, _ax64) * ss(35, 70, _mm64[:, 2])
            _ratio64 = np.where(_c64[:, 1] > 0.05,
                                ((1.0 - _w64) * _c64[:, 1]
                                 + _w64 * _tgt64) / np.maximum(_c64[:, 1], 0.05),
                                1.0)
            _c64[:, 1] *= _ratio64
            if _c64.shape[1] > 2:
                _c64[:, 2] *= np.sqrt(np.maximum(_ratio64, 0.0))
            write_acc(_mp64["attributes"]["COLOR_0"], _c64.astype("f4"))
        print("FACE_BIGROUND", _mn64, "wide", _wide64, "muzzle", _muz64,
              "jaw", _jaw64, "wrap", _wrap64,
              "dxmax_mm", round(float(np.abs(_p64[:, 0] - _old64[:, 0]).max() * 1000), 1),
              "dzmax_mm", round(float((_p64[:, 2] - _old64[:, 2]).max() * 1000), 1),
              "dymin_mm", round(float((_p64[:, 1] - _old64[:, 1]).min() * 1000), 1),
              "xmax_mm", round(float(np.abs(_p64[:, 0]).max() * 1000), 1))
    # boca.fonte: labio frontal acompanha a massa perioral (selo na
    # frente da bochecha no perfil); fundo da bolsa nao move.
    _bi64 = next((i for i, m in enumerate(g["meshes"])
                  if m.get("name") == "boca.fonte"), None)
    if _bi64 is not None:
        for _mp64 in g["meshes"][_bi64]["primitives"]:
            _p64 = acc(_mp64["attributes"]["POSITION"]).astype(np.float64)
            _old64 = _p64.copy()
            _mm64 = _p64 * 1000.0
            _p64[:, 2] += _muz64 * _boca64 / 1000.0 \
                * ss(60, 110, _mm64[:, 2]) \
                * np.exp(-0.5 * (np.abs(_mm64[:, 0]) / 36.0) ** 2)
            if np.abs(_p64 - _old64).max() > 0:
                write_acc(_mp64["attributes"]["POSITION"], _p64.astype("f4"))
            print("FACE_BIGROUND boca.fonte dzmax_mm",
                  round(float((_p64[:, 2] - _old64[:, 2]).max() * 1000), 1),
                  "zmax_mm", round(float(_p64[:, 2].max() * 1000), 1))
    # Cabelo lateral atras da casca mais larga (sem lasca preta).
    _hdz64 = E("FACE_BIGROUND_HAIR_DZ", -16.0)
    _hdx64 = E("FACE_BIGROUND_HAIR_DX", 12.0)
    for _hi64, _mp64 in enumerate(g["meshes"][HAIRF]["primitives"]):
        if _hi64 == 1:
            continue
        _p64 = acc(_mp64["attributes"]["POSITION"]).astype(np.float64)
        _old64 = _p64.copy()
        _mm64 = _p64 * 1000.0
        _w64 = ss(40, 58, np.abs(_mm64[:, 0])) \
            * ss(1558, 1582, _mm64[:, 1]) \
            * (1.0 - ss(1650, 1674, _mm64[:, 1])) \
            * ss(38, 62, _mm64[:, 2])
        _p64[:, 2] += _hdz64 / 1000.0 * _w64
        _p64[:, 0] += np.sign(_mm64[:, 0]) * _hdx64 / 1000.0 * _w64
        if np.abs(_p64 - _old64).max() > 0:
            write_acc(_mp64["attributes"]["POSITION"], _p64.astype("f4"))
            print("FACE_BIGROUND cabelo prim", _hi64, "dz", _hdz64,
                  "dx", _hdx64, "moved", int((_w64 > 0.01).sum()))

# FACE_PROFARC (2026-12-25 local sobre 6e4256f autorizado por Lucas:
# perfil boca aberta feio + massa larga redonda, sem encolher).
# Diagnostico medido (skin.face.003, GLB 936ed535): parede frontal
# z136-139 mm constante x15-60/y1580-1640 (boca y~1586, boca.fonte
# zmax 134 ATRAS da parede) = placa rosa cobre boca/selo no perfil
# funda/retirada; queixo z133 em y1560 com penhasco pra z61 em
# y1540 = espinho rosa sob o disco; cabelo lateral cobre o olho no
# perfil. Fonte/bake, largura X INTACTA (xmax nao cai, nao
# encolhe): (1) parede da bochecha recua em z fora do centro
# (arco convexo 3D: centro/perioral na frente, laterais atras --
# selo legivel no perfil, frente nao estreita), (2) underside da
# mandibula desce atras da ponta (bola, sem diagonal/espinho),
# (3) parede central acima da boca recua 14 mm (labio protrui no
# perfil, arco nariz-boca), (4) ponta do queixo recua (nunca
# avanca), (5) cabelo lateral na
# altura do olho recua/abre (olho visivel no perfil). boca.fonte
# NAO move (teto BIGROUND: quebra mira/selo). Contato runtime.
# HF_FACE_PROFARC=0 reproduz 6e4256f (936ed535).
if E("FACE_PROFARC", 1.0):
    _rec65 = E("FACE_PROFARC_RECESS_MM", 20.0)
    _und65 = E("FACE_PROFARC_UNDER_MM", 9.0)
    _chb65 = E("FACE_PROFARC_CHINBACK_MM", 7.0)
    _hai65 = E("FACE_PROFARC_HAIR_MM", 16.0)
    _cen65 = E("FACE_PROFARC_CENTER_MM", 14.0)
    for _mp65 in g["meshes"][HEAD]["primitives"]:
        _mn65 = g["materials"][_mp65["material"]].get("name", "") \
            if "material" in _mp65 else ""
        if _mn65 not in ("skin.face.003", "skin.face.004"):
            continue
        _p65 = acc(_mp65["attributes"]["POSITION"]).astype(np.float64)
        _old65 = _p65.copy()
        _mm65 = _p65 * 1000.0
        _ax65 = np.abs(_mm65[:, 0])
        _p65[:, 2] -= _rec65 / 1000.0 * ss(16, 42, _ax65) \
            * np.exp(-0.5 * ((_mm65[:, 1] - 1612.0) / 48.0) ** 2) \
            * ss(70, 115, _mm65[:, 2])
        _p65[:, 2] -= _cen65 / 1000.0 * (1.0 - ss(28, 55, _ax65)) \
            * np.exp(-0.5 * ((_mm65[:, 1] - 1632.0) / 34.0) ** 2) \
            * ss(90, 125, _mm65[:, 2])
        _p65[:, 1] -= _und65 / 1000.0 \
            * np.exp(-0.5 * ((_mm65[:, 1] - 1562.0) / 16.0) ** 2) \
            * ss(25, 60, _mm65[:, 2]) * (1.0 - ss(55, 80, _ax65))
        _p65[:, 2] -= _chb65 / 1000.0 \
            * np.exp(-0.5 * (_ax65 / 22.0) ** 2) \
            * np.exp(-0.5 * ((_mm65[:, 1] - 1558.0) / 14.0) ** 2) \
            * ss(90, 125, _mm65[:, 2])
        if np.abs(_p65 - _old65).max() > 0:
            write_acc(_mp65["attributes"]["POSITION"], _p65.astype("f4"))
        print("FACE_PROFARC", _mn65, "recess", _rec65, "under", _und65,
              "chinback", _chb65,
              "dzmin_mm", round(float((_p65[:, 2] - _old65[:, 2]).min() * 1000), 1),
              "dymin_mm", round(float((_p65[:, 1] - _old65[:, 1]).min() * 1000), 1),
              "xmax_mm", round(float(np.abs(_p65[:, 0]).max() * 1000), 1))
    for _hi65, _mp65 in enumerate(g["meshes"][HAIRF]["primitives"]):
        if _hi65 == 1:
            continue
        _p65 = acc(_mp65["attributes"]["POSITION"]).astype(np.float64)
        _old65 = _p65.copy()
        _mm65 = _p65 * 1000.0
        _w65 = ss(35, 55, np.abs(_mm65[:, 0])) \
            * ss(1618, 1648, _mm65[:, 1]) \
            * (1.0 - ss(1688, 1718, _mm65[:, 1])) \
            * ss(28, 58, _mm65[:, 2])
        _p65[:, 2] -= _hai65 / 1000.0 * _w65
        _p65[:, 0] += np.sign(_mm65[:, 0]) * _hai65 * 0.4 / 1000.0 * _w65
        if np.abs(_p65 - _old65).max() > 0:
            write_acc(_mp65["attributes"]["POSITION"], _p65.astype("f4"))
            print("FACE_PROFARC cabelo prim", _hi65, "dz", -_hai65,
                  "moved", int((_w65 > 0.01).sum()))

# FACE_LIPFRONT (2026-12-25 sobre c6e1ea0). Medido em skin.face.003
# do GLB c6c12d2f: pico da parede no centro da boca y1588 z136 mm,
# boca.fonte zmax 134 e skin.lips zmax 120 — a placa cobre o selo
# no perfil. Penhasco do queixo y1544 z61 -> y1552 z106. Bloco final
# so recua, nunca em X e nunca avanca a ponta: (1) placa da boca
# |x| pequeno, y1574-1604, z>118 recua 14 mm (fonte fica na frente),
# (2) prateleira do queixo y1550-1578 recua no maximo 14 mm em
# direcao a um arco; ponta y<1550 intacta. boca.fonte nao move.
# HF_FACE_LIPFRONT=0 reproduz c6c12d2f.
if E("FACE_LIPFRONT", 1.0):
    _plate66 = E("FACE_LIPFRONT_PLATE_MM", 14.0)
    _shelf66 = E("FACE_LIPFRONT_SHELF_MM", 14.0)
    for _mp66 in g["meshes"][HEAD]["primitives"]:
        _mn66 = g["materials"][_mp66["material"]].get("name", "") \
            if "material" in _mp66 else ""
        if _mn66 not in ("skin.face.003", "skin.face.004"):
            continue
        _p66 = acc(_mp66["attributes"]["POSITION"]).astype(np.float64)
        _old66 = _p66.copy()
        _mm66 = _p66 * 1000.0
        _ax66 = np.abs(_mm66[:, 0])
        _y66 = _mm66[:, 1]
        _z66 = _mm66[:, 2]
        _wp66 = ss(1574.0, 1584.0, _y66) * (1.0 - ss(1592.0, 1604.0, _y66)) \
            * (1.0 - ss(6.0, 26.0, _ax66)) * ss(118.0, 132.0, _z66)
        _p66[:, 2] -= _plate66 / 1000.0 * _wp66
        _t66 = np.clip((_y66 - 1550.0) / 28.0, 0.0, 1.0)
        _ts66 = _t66 * _t66 * (3.0 - 2.0 * _t66)
        _tgt66 = 64.0 + (128.0 - 64.0) * _ts66
        _ex66 = np.clip(_z66 - _tgt66, 0.0, None)
        _wc66 = ss(1550.0, 1558.0, _y66) * (1.0 - ss(1568.0, 1578.0, _y66)) \
            * (1.0 - ss(4.0, 20.0, _ax66)) * ss(90.0, 115.0, _z66)
        _p66[:, 2] -= np.minimum(_ex66 * 0.7, _shelf66) / 1000.0 * _wc66
        if np.abs(_p66 - _old66).max() > 0:
            write_acc(_mp66["attributes"]["POSITION"], _p66.astype("f4"))
        _mmb66 = _p66 * 1000.0
        _bands66 = []
        for _y0 in (1552, 1560, 1576, 1588, 1600, 1656):
            _sel = (np.abs(_mmb66[:, 0]) < 14.0) & (_mmb66[:, 1] >= _y0) \
                & (_mmb66[:, 1] < _y0 + 4.0) & (_mmb66[:, 2] > -30.0)
            if _sel.sum() < 4:
                continue
            _bands66.append("%d:%.1f" % (_y0, _mmb66[_sel, 2].max()))
        print("FACE_LIPFRONT", _mn66,
              "dzmin_mm", round(float((_p66[:, 2] - _old66[:, 2]).min() * 1000), 1),
              "dxmax_mm", round(float(np.abs(_p66[:, 0] - _old66[:, 0]).max() * 1000), 1),
              "z", " ".join(_bands66))

# FACE_PLATE (2026-12-25 local sobre c6e1ea0 autorizado por Lucas:
# perfil boca aberta feio, massa larga redonda, sem encolher).
# Diagnostico medido (skin.face.003, GLB c6c12d2f): bochecha
# concava no perfil -- zmax 125,7 em y1580 (boca), 113,5 em y1620
# (bochecha), 131,0 em y1660 (testa) = placa/faixas horizontais
# com faixa rosa COLOR_0 G0,83 em y1600-1630 contra testa G1,0;
# morph bochecha_contato enche +8,9z/+11,6x em plato y1600-1620
# na funda e a placa volta; cabelo lateral (x56-102) cobre o olho
# no perfil funda. Blush alpha 0 (invisivel, nao e a placa).
# Fonte/bake, largura X intacta: (1) domo convexo largo +z
# preenchendo o concavo (arco boca-bochecha-testa continuo, sem
# estreitar; centro x<15 e parede lateral x>75 fora), (2) delta
# do morph de contato reduzido no mesmo campo (alvo da funda nao
# volta a plato; contato segue runtime), (3) faixa rosa suavizada
# coadjuvante, (4) janela do olho: cabelo lateral na altura do
# olho recua/abre. boca.fonte nao move, queixo nao avanca.
# HF_FACE_PLATE=0 reproduz 8f5c87b (a5bdc547, com FACE_LIPFRONT).
if E("FACE_PLATE", 1.0):
    _dom66 = E("FACE_PLATE_DOME_MM", 13.0)
    _bnd66 = E("FACE_PLATE_BAND", 0.8)
    _hai66 = E("FACE_PLATE_HAIR_MM", 18.0)
    _mor66 = E("FACE_PLATE_MORPH", 0.7)
    for _mp66 in g["meshes"][HEAD]["primitives"]:
        _mn66 = g["materials"][_mp66["material"]].get("name", "") \
            if "material" in _mp66 else ""
        if _mn66 not in ("skin.face.003", "skin.face.004"):
            continue
        _p66 = acc(_mp66["attributes"]["POSITION"]).astype(np.float64)
        _old66 = _p66.copy()
        _mm66 = _p66 * 1000.0
        _ax66 = np.abs(_mm66[:, 0])
        _w66 = ss(10, 26, _ax66) * (1.0 - ss(66, 88, _ax66)) \
            * np.exp(-0.5 * ((_ax66 - 40.0) / 27.0) ** 2) \
            * np.exp(-0.5 * ((_mm66[:, 1] - 1616.0) / 31.0) ** 2) \
            * ss(55, 92, _mm66[:, 2])
        _p66[:, 2] += _dom66 / 1000.0 * _w66
        if np.abs(_p66 - _old66).max() > 0:
            write_acc(_mp66["attributes"]["POSITION"], _p66.astype("f4"))
        # Morph de contato: alvo nao volta a plato na funda.
        _tn66 = g["meshes"][HEAD].get("extras", {}).get("targetNames", [])
        for _ti66, _tg66 in enumerate(_mp66.get("targets", [])):
            if _ti66 >= len(_tn66) or _tn66[_ti66] != "bochecha_contato":
                continue
            _d66 = acc(_tg66["POSITION"]).astype(np.float64)
            _d66[:, 2] *= (1.0 - _mor66 * _w66)
            write_acc(_tg66["POSITION"], _d66.astype("f4"))
            print("FACE_PLATE morph bochecha_contato dzmin_mm",
                  round(float(_d66[:, 2].min() * 1000), 1))
        if _bnd66 > 0 and _mn66 == "skin.face.003" \
                and "COLOR_0" in _mp66["attributes"]:
            _c66 = acc(_mp66["attributes"]["COLOR_0"]).astype(np.float64)
            # Parede lateral x75-95 e a placa do perfil (G0,58-0,76
            # em y1620-1680): faixa alcanca a parede, sem fade em x.
            _wb66 = _bnd66 * ss(18, 42, _ax66) \
                * np.exp(-0.5 * ((_mm66[:, 1] - 1624.0) / 44.0) ** 2) \
                * ss(28, 62, _mm66[:, 2])
            # Parede lateral e cinza-esverdeada escura (RGB
            # 0,55/0,58/0,55): blend RGB inteiro pra pele, subir so
            # G verdeja. So clareia (max), nunca escurece.
            _skin66 = np.array([0.98, 0.93, 0.88])
            _tgt66 = np.maximum(_c66[:, :3], _skin66)
            _c66[:, :3] = (1.0 - _wb66[:, None]) * _c66[:, :3] \
                + _wb66[:, None] * _tgt66
            write_acc(_mp66["attributes"]["COLOR_0"], _c66.astype("f4"))
        print("FACE_PLATE", _mn66, "dome", _dom66, "band", _bnd66,
              "dzmax_mm", round(float((_p66[:, 2] - _old66[:, 2]).max() * 1000), 1),
              "xmax_mm", round(float(np.abs(_p66[:, 0]).max() * 1000), 1))
    for _hi66, _mp66 in enumerate(g["meshes"][HAIRF]["primitives"]):
        if _hi66 == 1:
            continue
        _p66 = acc(_mp66["attributes"]["POSITION"]).astype(np.float64)
        _old66 = _p66.copy()
        _mm66 = _p66 * 1000.0
        _w66 = ss(48, 68, np.abs(_mm66[:, 0])) \
            * np.exp(-0.5 * ((_mm66[:, 1] - 1638.0) / 27.0) ** 2) \
            * ss(40, 72, _mm66[:, 2])
        _p66[:, 2] -= _hai66 / 1000.0 * _w66
        _p66[:, 0] += np.sign(_mm66[:, 0]) * _hai66 * 0.7 / 1000.0 * _w66
        if np.abs(_p66 - _old66).max() > 0:
            write_acc(_mp66["attributes"]["POSITION"], _p66.astype("f4"))
            print("FACE_PLATE cabelo prim", _hi66, "dz", -_hai66,
                  "moved", int((_w66 > 0.01).sum()))

# FACE_ROUNDARC (2026-12-25 sobre 4b10e81). Medido em skin.face.003
# do GLB f7fb8dca: penhasco do queixo y1550 z60 -> y1552 z100
# (+40 mm em 2 mm); xmax sobe 39->53 de y1556 a y1560 e a coroa
# fica 94,8. A franja que cobre o olho no perfil esta em z147
# y1660 (|x|~34), fora das mascaras antigas (z<72). Bloco final
# soma largura, nunca encolhe a coroa, queixo nao avanca, boca.fonte
# nao move: (1) a prateleira frontal do queixo desce ate 36 mm
# para um arco smoothstep (ponta z<70 intacta), (2) mandibula
# baixa alarga ate +22 mm fechando o degrau, (3) lateral da
# mandibula gira +12 mm pra frente acompanhando a boca, (4) a
# franja da frente do olho (z>120, y~1660) recua 22 mm e sobe 12 mm.
# HF_FACE_ROUNDARC=0 reproduz f7fb8dca.
if E("FACE_ROUNDARC", 1.0):
    _cap67 = E("FACE_ROUNDARC_CAP_MM", 36.0)
    _wide67 = E("FACE_ROUNDARC_WIDE_MM", 22.0)
    _wrap67 = E("FACE_ROUNDARC_WRAP_MM", 12.0)
    _hdz67 = E("FACE_ROUNDARC_HAIR_DZ", -22.0)
    _hdy67 = E("FACE_ROUNDARC_HAIR_DY", 12.0)
    for _mp67 in g["meshes"][HEAD]["primitives"]:
        _mn67 = g["materials"][_mp67["material"]].get("name", "") \
            if "material" in _mp67 else ""
        if _mn67 not in ("skin.face.003", "skin.face.004"):
            continue
        _p67 = acc(_mp67["attributes"]["POSITION"]).astype(np.float64)
        _old67 = _p67.copy()
        _mm67 = _p67 * 1000.0
        _ax67 = np.abs(_mm67[:, 0])
        _y67 = _mm67[:, 1]
        _z67 = _mm67[:, 2]
        _t67 = np.clip((_y67 - 1550.0) / 24.0, 0.0, 1.0)
        _ts67 = _t67 * _t67 * (3.0 - 2.0 * _t67)
        _zt67 = 62.0 + (124.0 - 62.0) * _ts67
        _ex67 = np.clip(_z67 - _zt67, 0.0, None)
        _wc67 = ss(1550.0, 1554.0, _y67) * (1.0 - ss(1568.0, 1578.0, _y67)) \
            * (1.0 - ss(8.0, 46.0, _ax67)) * ss(74.0, 96.0, _z67)
        _p67[:, 2] -= np.minimum(_ex67, _cap67) / 1000.0 * _wc67
        _ky67 = np.array([1544, 1552, 1560, 1572, 1584, 1600, 1628, 1660], np.float64)
        _kw67 = np.array([30, 56, 72, 86, 93, 94, 95, 80], np.float64)
        _tgt67 = np.interp(_y67, _ky67, _kw67)
        _bins67 = np.arange(1536.0, 1700.0, 4.0)
        _cur67 = np.full_like(_bins67, np.nan)
        for _bi67, _b067 in enumerate(_bins67):
            _sel67 = (_y67 >= _b067) & (_y67 < _b067 + 4.0) & (_z67 > -20.0) & (_z67 < 180.0)
            if _sel67.sum() > 4:
                _cur67[_bi67] = _ax67[_sel67].max()
        _ok67 = np.isfinite(_cur67)
        _cury67 = np.interp(_y67, _bins67[_ok67] + 2.0, _cur67[_ok67])
        _gap67 = np.clip(_tgt67 - _ax67, 0.0, _wide67)
        _ratio67 = _ax67 / np.maximum(_cury67, 1.0)
        _sh67 = ss(0.62, 0.88, _ratio67) * ss(1546.0, 1554.0, _y67) \
            * (1.0 - ss(1584.0, 1600.0, _y67)) * ss(-10.0, 30.0, _z67)
        _p67[:, 0] += np.sign(_mm67[:, 0]) * _gap67 / 1000.0 * _sh67
        _zw67 = _wrap67 * np.exp(-0.5 * ((_y67 - 1572.0) / 16.0) ** 2) \
            * ss(40.0, 58.0, _ax67) * (1.0 - ss(72.0, 88.0, _ax67)) \
            * ss(28.0, 55.0, _z67) * (1.0 - ss(85.0, 110.0, _z67))
        _p67[:, 2] += _zw67 / 1000.0
        if np.abs(_p67 - _old67).max() > 0:
            write_acc(_mp67["attributes"]["POSITION"], _p67.astype("f4"))
        _mmb = _p67 * 1000.0
        _bands = []
        for _y0 in (1544, 1552, 1560, 1568, 1580, 1628):
            _sel = (_mmb[:, 1] >= _y0) & (_mmb[:, 1] < _y0 + 4.0) \
                & (_mmb[:, 2] > -30.0) & (_mmb[:, 2] < 190.0)
            if _sel.sum() < 4:
                continue
            _c = _sel & (np.abs(_mmb[:, 0]) < 16.0)
            _zc = _mmb[_c, 2].max() if _c.sum() >= 3 else float("nan")
            _bands.append("%d:%.0f/%.0f" % (_y0, np.abs(_mmb[_sel, 0]).max(), _zc))
        print("FACE_ROUNDARC", _mn67,
              "dzmin_mm", round(float((_p67[:, 2] - _old67[:, 2]).min() * 1000), 1),
              "dzmax_mm", round(float((_p67[:, 2] - _old67[:, 2]).max() * 1000), 1),
              "dxmax_mm", round(float(np.abs(_p67[:, 0] - _old67[:, 0]).max() * 1000), 1),
              "xmax_mm", round(float(np.abs(_p67[:, 0]).max() * 1000), 1),
              "xz", " ".join(_bands))
    for _hi67, _mp67 in enumerate(g["meshes"][HAIRF]["primitives"]):
        if _hi67 == 1:
            continue
        _p67 = acc(_mp67["attributes"]["POSITION"]).astype(np.float64)
        _old67 = _p67.copy()
        _mm67 = _p67 * 1000.0
        _hw67 = ss(1636.0, 1650.0, _mm67[:, 1]) * (1.0 - ss(1674.0, 1690.0, _mm67[:, 1])) \
            * ss(8.0, 20.0, np.abs(_mm67[:, 0])) * (1.0 - ss(55.0, 75.0, np.abs(_mm67[:, 0]))) \
            * ss(120.0, 136.0, _mm67[:, 2])
        _p67[:, 2] += _hdz67 / 1000.0 * _hw67
        _p67[:, 1] += _hdy67 / 1000.0 * _hw67
        if np.abs(_p67 - _old67).max() > 0:
            write_acc(_mp67["attributes"]["POSITION"], _p67.astype("f4"))
            print("FACE_ROUNDARC cabelo prim", _hi67,
                  "n", int((_hw67 > 0.4).sum()),
                  "dz", round(float(((_p67[:, 2] - _old67[:, 2]) * 1000).min()), 1))

# FACE_PROFJAW (2026-12-25 local sobre 4b10e81, Lucas: perfil
# com boca aberta feio; massa larga redonda, sem encolher).
# Base 4b10e81 ja contem Grok 8f5c87b (FACE_LIPFRONT) via
# rebase + FACE_PLATE. Sondas: esconder cabelo nao revela o
# olho no perfil funda (olho de perfil e fio, nao e a mecha;
# janela de cabelo PROFEYE back30/44 sem ganho, rejeitada) e
# esconder labios nao tira a estrela rosa de espinhos sob o
# disco -- e skin.face.003 deformada. Medido: delta do morph
# boca_haste inverte sinal em verts vizinhos (x+-28, y1585
# dy-12,0 contra y1587 dy+11,7 = salto 23,7 mm numa aresta;
# bochecha_contato salto max 11,2 mm) = espinhos da silhueta
# do perfil funda/retirada. Fonte/bake: suavizacao laplaciana
# dos deltas boca_haste/bochecha_contato na face inferior
# (magnitude media preservada, contato segue runtime, selo e
# boca.fonte nao movem, queixo nao avanca, largura intacta) +
# bola de mandibula larga (massa soma embaixo/fora, sem
# estreitar). Integrado sobre 6dcf4d6 (FACE_ROUNDARC paralelo):
# HF_FACE_PROFJAW=0 reproduz 6dcf4d6 (2bd66619).
if E("FACE_PROFJAW", 1.0):
    _sm67 = E("FACE_PROFJAW_SMOOTH", 0.0)
    _it67 = int(E("FACE_PROFJAW_ITERS", 10.0))
    _bal67 = E("FACE_PROFJAW_BALL_MM", 8.0)
    _chn67 = E("FACE_PROFJAW_CHIN_MM", 28.0)
    for _mp67 in g["meshes"][HEAD]["primitives"]:
        _mn67 = g["materials"][_mp67["material"]].get("name", "") \
            if "material" in _mp67 else ""
        if _mn67 not in ("skin.face.003", "skin.face.004"):
            continue
        _p67 = acc(_mp67["attributes"]["POSITION"]).astype(np.float64)
        _old67 = _p67.copy()
        _mm67 = _p67 * 1000.0
        _ax67 = np.abs(_mm67[:, 0])
        # Bola larga da mandibula: soma massa embaixo e pra fora
        # atras da ponta do queixo (perfil redondo, sem encolher,
        # ponta nao avanca: centro |x|<10 e z>112 fora).
        _w67 = ss(10.0, 30.0, _ax67) * (1.0 - ss(62.0, 88.0, _ax67)) \
            * np.exp(-0.5 * ((_mm67[:, 1] - 1562.0) / 22.0) ** 2) \
            * ss(35.0, 70.0, _mm67[:, 2]) \
            * (1.0 - ss(100.0, 118.0, _mm67[:, 2]))
        if _chn67 > 0:
            _t67 = np.clip((_mm67[:, 1] - 1540.0) / 45.0, 0.0, 1.0)
            _tgt67 = 70.0 + 48.0 * (_t67 * _t67 * (3.0 - 2.0 * _t67))
            _ex67 = np.clip(_mm67[:, 2] - _tgt67, 0.0, None)
            _wc67 = (1.0 - ss(18.0, 38.0, _ax67)) \
                * ss(1532.0, 1544.0, _mm67[:, 1]) \
                * (1.0 - ss(1578.0, 1592.0, _mm67[:, 1]))
            _p67[:, 2] -= np.minimum(_ex67 * 0.85, _chn67) / 1000.0 * _wc67
        _p67[:, 1] -= _bal67 / 1000.0 * _w67
        _p67[:, 0] += np.sign(_mm67[:, 0]) * _bal67 * 0.7 / 1000.0 * _w67
        if np.abs(_p67 - _old67).max() > 0:
            write_acc(_mp67["attributes"]["POSITION"], _p67.astype("f4"))
        # Suaviza deltas de contato (adjacencia real da malha).
        if "indices" in _mp67 and _sm67 > 0:
            _tri67 = acc(_mp67["indices"]).ravel().astype(np.int64).reshape(-1, 3)
            _e67 = np.vstack([_tri67[:, [0, 1]], _tri67[:, [1, 2]],
                              _tri67[:, [2, 0]]])
            _e67 = np.unique(np.sort(_e67, axis=1), axis=0)
            _deg67 = np.zeros(len(_p67))
            np.add.at(_deg67, _e67[:, 0], 1.0)
            np.add.at(_deg67, _e67[:, 1], 1.0)
            _deg67[_deg67 == 0] = 1.0
            _zone67 = ((_mm67[:, 1] < 1632.0) & (_mm67[:, 2] > 15.0)
                       & ~((_ax67 < 12.0) & (_mm67[:, 1] > 1570.0)
                           & (_mm67[:, 1] < 1602.0))).astype(np.float64)
            _tn67 = g["meshes"][HEAD].get("extras", {}).get("targetNames", [])
            for _ti67, _tg67 in enumerate(_mp67.get("targets", [])):
                if _ti67 >= len(_tn67) or _tn67[_ti67] not in (
                        "boca_haste", "bochecha_contato"):
                    continue
                _d67 = acc(_tg67["POSITION"]).astype(np.float64)
                _dold67 = _d67.copy()
                for _ in range(_it67):
                    _sum67 = np.zeros_like(_d67)
                    np.add.at(_sum67, _e67[:, 0], _d67[_e67[:, 1]])
                    np.add.at(_sum67, _e67[:, 1], _d67[_e67[:, 0]])
                    _avg67 = _sum67 / _deg67[:, None]
                    _d67 = _d67 + _sm67 * _zone67[:, None] * (_avg67 - _d67)
                write_acc(_tg67["POSITION"], _d67.astype("f4"))
                _j67 = np.linalg.norm((_d67[_e67[:, 0]] - _d67[_e67[:, 1]]) * 1000.0, axis=1)
                _jo67 = np.linalg.norm((_dold67[_e67[:, 0]] - _dold67[_e67[:, 1]]) * 1000.0, axis=1)
                print("FACE_PROFJAW", _mn67, _tn67[_ti67],
                      "jumpmax_mm", round(float(_jo67.max()), 1), "->",
                      round(float(_j67.max()), 1),
                      "dmax_mm", round(float(np.abs(_dold67).max() * 1000), 1), "->",
                      round(float(np.abs(_d67).max() * 1000), 1))
        print("FACE_PROFJAW", _mn67, "ball", _bal67,
              "dymin_mm", round(float((_p67[:, 1] - _old67[:, 1]).min() * 1000), 1),
              "xmax_mm", round(float(np.abs(_p67[:, 0]).max() * 1000), 1))

# FACE_FORM (2026-12-26 sobre 6976823). Uma superficie, nao outra
# dose. Medido no GLB e81ba586: a placa da frente (z>110) tem o
# mesmo z de |x| 0 a 50; o olho (z 136) flutua 15 mm na frente da
# pele (z 121); o nariz tem 4 mm de largura; a testa central e um
# bico (z 143); a mandibula de baixo ja tem a largura da coroa.
# Este bloco poe a casca da frente numa curva so (palpebra encontra
# o olho, bico recua, lados viram), traz o contorno visivel pra uma
# oval sem descer a coroa, alarga o nariz estreito e recalcula a
# normal da pele pra luz seguir a forma. Boca, centro da boca e
# ponta do queixo nao avancam. HF_FACE_FORM=0 reproduz e81ba586.
if E("FACE_FORM", 1.0):
    _zy69 = np.array([1544, 1556, 1572, 1592, 1616, 1638, 1650, 1664, 1682, 1706], np.float64)
    _zz69 = np.array([61, 86, 108, 120, 128, 134, 140, 132, 124, 112], np.float64)
    _xy69 = np.array([1540, 1552, 1564, 1576, 1592, 1612, 1636, 1656, 1680, 1712], np.float64)
    _xw69 = np.array([34, 48, 62, 74, 86, 102, 102, 90, 78, 68], np.float64)
    for _mp69 in g["meshes"][HEAD]["primitives"]:
        _mn69 = g["materials"][_mp69["material"]].get("name", "") \
            if "material" in _mp69 else ""
        if _mn69 not in ("skin.face.003", "skin.face.004"):
            continue
        _p69 = acc(_mp69["attributes"]["POSITION"]).astype(np.float64)
        _old69 = _p69.copy()
        _mm69 = _p69 * 1000.0
        _x69 = _mm69[:, 0]
        _ax69 = np.abs(_x69)
        _y69 = _mm69[:, 1]
        _z69 = _mm69[:, 2]
        _zc69 = np.interp(_y69, _zy69, _zz69)
        _fall69 = 28.0 * np.clip(_ax69 / 82.0, 0.0, 1.0) ** 1.6
        _zt69 = _zc69 - _fall69
        _front69 = ss(82.0, 104.0, _z69)
        _mouth69 = ss(1570.0, 1582.0, _y69) * (1.0 - ss(1606.0, 1618.0, _y69)) \
            * (1.0 - ss(20.0, 34.0, _ax69))
        _iris69 = ss(1626.0, 1634.0, _y69) * (1.0 - ss(1642.0, 1648.0, _y69)) \
            * ss(12.0, 20.0, _ax69) * (1.0 - ss(54.0, 64.0, _ax69))
        _dz69 = _zt69 - _z69
        _dz69 = np.where(_y69 < 1552.0, np.minimum(_dz69, 0.0), _dz69)
        _dz69 = np.where(_iris69 > 0.35, np.minimum(_dz69, 128.0 - _z69), _dz69)
        _dz69 = np.clip(_dz69, -16.0, 18.0)
        _wz69 = _front69 * (1.0 - _mouth69)
        _p69[:, 2] += _dz69 / 1000.0 * _wz69
        _wov69 = np.interp(_y69, _xy69, _xw69)
        _pull69 = np.clip(_ax69 - _wov69, 0.0, 18.0) * ss(1548.0, 1558.0, _y69) \
            * (1.0 - _mouth69)
        _p69[:, 0] -= np.sign(_x69) * _pull69 / 1000.0
        # Palpebra: a pele logo acima da iris avanca e desce por cima
        # do terco superior do olho. A iris de baixo fica atras.
        _lid69 = ss(1638.0, 1646.0, _y69) * (1.0 - ss(1654.0, 1664.0, _y69)) \
            * ss(14.0, 22.0, _ax69) * (1.0 - ss(52.0, 62.0, _ax69)) \
            * ss(96.0, 114.0, _z69)
        _p69[:, 2] += 12.0 / 1000.0 * _lid69
        _p69[:, 1] -= 7.0 / 1000.0 * _lid69
        if np.abs(_p69 - _old69).max() > 0:
            write_acc(_mp69["attributes"]["POSITION"], _p69.astype("f4"))
        if "NORMAL" in _mp69["attributes"] and "indices" in _mp69 and _mn69 == "skin.face.003":
            _idx69 = acc(_mp69["indices"]).ravel().astype(np.int64)
            _fn69 = np.cross(_p69[_idx69[1::3]] - _p69[_idx69[0::3]],
                             _p69[_idx69[2::3]] - _p69[_idx69[0::3]])
            _nn69 = np.zeros_like(_p69)
            np.add.at(_nn69, _idx69[0::3], _fn69)
            np.add.at(_nn69, _idx69[1::3], _fn69)
            np.add.at(_nn69, _idx69[2::3], _fn69)
            _ln69 = np.linalg.norm(_nn69, axis=1, keepdims=True)
            _nn69 /= np.maximum(_ln69, 1e-12)
            _moved69 = (np.abs(_dz69) * _wz69 > 1.0) | (_pull69 > 1.0) | (_lid69 > 0.3)
            _on69 = acc(_mp69["attributes"]["NORMAL"]).astype(np.float64)
            # So troca onde a forma andou e a normal nova aponta pra frente.
            _use69 = _moved69 & (_nn69[:, 2] > 0.15)
            _on69[_use69] = _nn69[_use69]
            write_acc(_mp69["attributes"]["NORMAL"], _on69.astype("f4"))
            print("FACE_FORM normals", int(_use69.sum()))
        _mmb = _p69 * 1000.0
        _bands = []
        for _y0 in (1544, 1556, 1576, 1616, 1648, 1672):
            _sel = (_mmb[:, 1] >= _y0) & (_mmb[:, 1] < _y0 + 8.0) & (_mmb[:, 2] > -20.0)
            if _sel.sum() < 6:
                continue
            _c = _sel & (np.abs(_mmb[:, 0]) < 12.0)
            _zc = _mmb[_c, 2].max() if _c.sum() >= 3 else float("nan")
            _f = _sel & (_mmb[:, 2] > 100.0)
            _xf = np.abs(_mmb[_f, 0]).max() if _f.sum() else 0.0
            _bands.append("%d:%.0f/%.0f/%.0f" % (_y0, np.abs(_mmb[_sel, 0]).max(), _xf, _zc))
        print("FACE_FORM", _mn69,
              "dz", round(float((_p69[:, 2] - _old69[:, 2]).min() * 1000), 1),
              round(float((_p69[:, 2] - _old69[:, 2]).max() * 1000), 1),
              "xmax", round(float(np.abs(_p69[:, 0]).max() * 1000), 1),
              " ".join(_bands))
    for _mp69 in g["meshes"][HEAD]["primitives"]:
        _mn69 = g["materials"][_mp69["material"]].get("name", "") \
            if "material" in _mp69 else ""
        if _mn69 != "rosto.face_nose":
            continue
        _p69 = acc(_mp69["attributes"]["POSITION"]).astype(np.float64)
        _p69[:, 0] *= 3.2
        write_acc(_mp69["attributes"]["POSITION"], _p69.astype("f4"))
        print("FACE_FORM nariz |x|", round(float(np.abs(_p69[:, 0]).max() * 1000), 1))
    for _mp69 in g["meshes"][HEAD]["primitives"]:
        _mn69 = g["materials"][_mp69["material"]].get("name", "") \
            if "material" in _mp69 else ""
        if _mn69 not in ("rosto.olho.claude.eye", "rosto.olho.claude.socket",
                         "rosto.olho.claude.lash"):
            continue
        _p69 = acc(_mp69["attributes"]["POSITION"]).astype(np.float64)
        _p69[:, 2] -= 5.0 / 1000.0
        write_acc(_mp69["attributes"]["POSITION"], _p69.astype("f4"))
        print("FACE_FORM assenta", _mn69)
    for _hi69, _mp69 in enumerate(g["meshes"][HAIRF]["primitives"]):
        if _hi69 == 1:
            continue
        _p69 = acc(_mp69["attributes"]["POSITION"]).astype(np.float64)
        _mm69 = _p69 * 1000.0
        _ax69 = np.abs(_mm69[:, 0])
        _slab69 = ss(1528.0, 1548.0, _mm69[:, 1]) * (1.0 - ss(1604.0, 1624.0, _mm69[:, 1])) \
            * ss(58.0, 72.0, _ax69) * (1.0 - ss(100.0, 116.0, _ax69)) \
            * ss(20.0, 40.0, _mm69[:, 2]) * (1.0 - ss(80.0, 100.0, _mm69[:, 2]))
        _peak69 = ss(1646.0, 1658.0, _mm69[:, 1]) * (1.0 - ss(1694.0, 1708.0, _mm69[:, 1])) \
            * (1.0 - ss(16.0, 34.0, _ax69)) * ss(146.0, 154.0, _mm69[:, 2])
        _arch69 = 1660.0 + 16.0 * np.clip(_ax69 / 72.0, 0.0, 1.0) ** 2
        _hem69 = np.clip(_arch69 - _mm69[:, 1], 0.0, 14.0) / 14.0 \
            * ss(118.0, 136.0, _mm69[:, 2]) * (1.0 - ss(68.0, 84.0, _ax69)) \
            * ss(1638.0, 1652.0, _mm69[:, 1]) * (1.0 - ss(1688.0, 1704.0, _mm69[:, 1]))
        _p69[:, 2] -= (18.0 * _slab69 + np.clip(_mm69[:, 2] - 142.0, 0.0, 16.0) * _peak69) / 1000.0
        _p69[:, 1] += 14.0 / 1000.0 * _hem69
        _p69[:, 0] += np.sign(_mm69[:, 0]) * 8.0 / 1000.0 * _slab69
        if np.abs(_p69[:, 2] - _mm69[:, 2] / 1000.0).max() > 0:
            write_acc(_mp69["attributes"]["POSITION"], _p69.astype("f4"))
            print("FACE_FORM cabelo", _hi69, "slab", int((_slab69 > 0.4).sum()),
                  "pico", int((_peak69 > 0.4).sum()))

# FACE_SIDEARC (2026-12-26 local sobre 6976823, Lucas: perfil
# boca aberta feio, massa larga redonda sem encolher). Folha
# base: placa inferior retangular de frente, parede lateral
# plana com quina em penhasco (xmax 95 plano z30-75, cai a 79
# em z90-105, y1620), slab preto de cabelo (prim0 Mint 1030
# verts + mechas prim2/3 na zona x56-115 y1500-1630) cobrindo
# mandibula/pescoco no perfil funda. Fonte/bake geometria
# pura, massa soma (xmax cresce, nada estreita), boca.fonte e
# centro do rosto nao movem, queixo nao avanca: (1) arco XZ
# da bochecha -- rotacao em torno do eixo vertical (0,z15)
# proporcional a |x|, a quina frontal gira pra fora/tras e a
# secao vira arco continuo em vez de canto de caixa; (2)
# mecha lateral baixa varrida pra tras/fora revelando o arco
# da mandibula no perfil. Contato segue runtime.
# Integrado sobre 41837eb (FACE_FORM paralelo, mantidos os dois);
# HF_FACE_SIDEARC=0 HF_BUTT_DOME=0 reproduz 41837eb (b29b5588).
if E("FACE_SIDEARC", 1.0):
    _arc68 = E("FACE_SIDEARC_RAD", 0.14)
    _lok68 = E("FACE_SIDEARC_LOCK_MM", 45.0)
    _lox68 = E("FACE_SIDEARC_LOCK_X", 14.0)
    for _mp68 in g["meshes"][HEAD]["primitives"]:
        _mn68 = g["materials"][_mp68["material"]].get("name", "") \
            if "material" in _mp68 else ""
        if _mn68 not in ("skin.face.003", "skin.face.004"):
            continue
        _p68 = acc(_mp68["attributes"]["POSITION"]).astype(np.float64)
        _old68 = _p68.copy()
        _mm68 = _p68 * 1000.0
        _ax68 = np.abs(_mm68[:, 0])
        _sg68 = np.sign(_mm68[:, 0])
        _th68 = _arc68 * ss(30.0, 80.0, _ax68) \
            * np.exp(-0.5 * ((_mm68[:, 1] - 1610.0) / 58.0) ** 2) \
            * ss(15.0, 55.0, _mm68[:, 2])
        _zr68 = _mm68[:, 2] - 15.0
        _nx68 = _ax68 * np.cos(_th68) + _zr68 * np.sin(_th68)
        _nz68 = 15.0 - _ax68 * np.sin(_th68) + _zr68 * np.cos(_th68)
        _p68[:, 0] = _sg68 * _nx68 / 1000.0
        _p68[:, 2] = _nz68 / 1000.0
        if np.abs(_p68 - _old68).max() > 0:
            write_acc(_mp68["attributes"]["POSITION"], _p68.astype("f4"))
        print("FACE_SIDEARC", _mn68, "arc", _arc68,
              "dxmax_mm", round(float(np.abs(_p68[:, 0] - _old68[:, 0]).max() * 1000), 1),
              "dzmin_mm", round(float((_p68[:, 2] - _old68[:, 2]).min() * 1000), 1),
              "xmax_mm", round(float(np.abs(_p68[:, 0]).max() * 1000), 1))
    for _hi68, _mp68 in enumerate(g["meshes"][HAIRF]["primitives"]):
        if _hi68 == 1:
            continue
        _p68 = acc(_mp68["attributes"]["POSITION"]).astype(np.float64)
        _old68 = _p68.copy()
        _mm68 = _p68 * 1000.0
        _w68 = ss(52.0, 78.0, np.abs(_mm68[:, 0])) \
            * (1.0 - ss(122.0, 168.0, np.abs(_mm68[:, 0]))) \
            * ss(1470.0, 1530.0, _mm68[:, 1]) \
            * (1.0 - ss(1612.0, 1692.0, _mm68[:, 1])) \
            * ss(18.0, 48.0, _mm68[:, 2])
        _p68[:, 2] -= _lok68 / 1000.0 * _w68
        _p68[:, 0] += np.sign(_mm68[:, 0]) * _lox68 / 1000.0 * _w68
        if np.abs(_p68 - _old68).max() > 0:
            write_acc(_mp68["attributes"]["POSITION"], _p68.astype("f4"))
            print("FACE_SIDEARC cabelo prim", _hi68,
                  "moved", int((_w68 > 0.05).sum()),
                  "dzmin_mm", round(float((_p68[:, 2] - _old68[:, 2]).min() * 1000), 1))

# BUTT_DOME (2026-12-26 local, Lucas: bunda escura feia
# quadrada estranha). Medido skin.001: parede posterior plana
# zmin -177..-179 constante y950-1050 (plato quadrado/escuro
# no perfil e tras), borda inferior reta. Fonte/bake
# geometria pura, massa soma: domo posterior por banda
# (pico y~965, cai pra cintura e pra dobra), sulco central
# |x|<25 fora (bandas partem lateral, nunca cratera), frente
# intacta. HF_BUTT_DOME=0 reproduz a base.
if E("BUTT_DOME", 1.0):
    _bd68 = E("BUTT_DOME_MM", 22.0)
    for _bi68, _mp68 in enumerate(g["meshes"][3]["primitives"]):
        if _bi68 not in (0, 1):
            continue
        _p68 = acc(_mp68["attributes"]["POSITION"]).astype(np.float64)
        _old68 = _p68.copy()
        _mm68 = _p68 * 1000.0
        _w68 = np.exp(-0.5 * ((_mm68[:, 1] - 965.0) / 62.0) ** 2) \
            * ss(24.0, 66.0, np.abs(_mm68[:, 0])) \
            * (1.0 - ss(148.0, 186.0, np.abs(_mm68[:, 0]))) \
            * ss(55.0, 115.0, -_mm68[:, 2])
        _p68[:, 2] -= _bd68 / 1000.0 * _w68
        if np.abs(_p68 - _old68).max() > 0:
            write_acc(_mp68["attributes"]["POSITION"], _p68.astype("f4"))
        print("BUTT_DOME prim", _bi68, "mm", _bd68,
              "moved", int((_w68 > 0.05).sum()),
              "dzmin_mm", round(float((_p68[:, 2] - _old68[:, 2]).min() * 1000), 1))


# FACE_TALL (2026-12-26 local sobre 85fc68a, Lucas: rosto
# amassado/achatado/menor sem ficar redondo, desenho alvo oval
# continuo). Medido: largura 205 mm (xmax 102,5) x queixo1545->
# sobrancelha1662 = 117 mm, razao 1,78; alvo ~0,85. O rosto e
# CURTO demais pra largura, nao largo demais: dezenas de doses
# "sem encolher" alargaram a mascara e achataram a proporcao.
# Uma superficie so: remap vertical coerente ancorado na boca
# (y1592, boca/lips/dentes/lingua/canal/boca.fonte nao movem,
# selo intacto, largura intacta, massa nao some): acima da boca
# olho/sobrancelha/franja/coroa sobem com saturacao suave
# (tanh), abaixo queixo/mandibula descem; cabelo acompanha o
# mesmo remap pra franja nao cobrir o olho. Contato runtime.
# HF_FACE_TALL=0 reproduz 85fc68a (e706ab49).
if E("FACE_TALL", 1.0):
    _up70 = E("FACE_TALL_UP_MM", 36.0)
    _dn70 = E("FACE_TALL_DOWN_MM", 26.0)
    _nm70 = E("FACE_TALL_NORM", 1.0)
    def _remap70(_p):
        _mm = _p * 1000.0
        _dy = _mm[:, 1] - 1592.0
        _shift = np.where(_dy >= 0, _up70 * np.tanh(_dy / 60.0),
                          -_dn70 * np.tanh(-_dy / 35.0))
        _p[:, 1] = (_mm[:, 1] + _shift) / 1000.0
        return _shift
    _face70 = ("skin.face.003", "skin.face.004", "rosto.face_nose",
               "rosto.face_nose_tip", "rosto.blush",
               "rosto.olho.claude.socket", "rosto.olho.claude.eye",
               "rosto.olho.claude.lash", "rosto.olho.claude.brow")
    for _mp70 in g["meshes"][HEAD]["primitives"]:
        _mn70 = g["materials"][_mp70["material"]].get("name", "") \
            if "material" in _mp70 else ""
        if _mn70 not in _face70:
            continue
        _p70 = acc(_mp70["attributes"]["POSITION"]).astype(np.float64)
        _sh70 = _remap70(_p70)
        _sm70 = int(E("FACE_TALL_SMOOTH", 0.0))
        if _sm70 and _mn70 == "skin.face.003" and "indices" in _mp70:
            _tri70 = acc(_mp70["indices"]).ravel().astype(np.int64).reshape(-1, 3)
            _e70 = np.unique(np.sort(np.vstack([_tri70[:, [0, 1]],
                _tri70[:, [1, 2]], _tri70[:, [2, 0]]]), axis=1), axis=0)
            _deg70 = np.zeros(len(_p70))
            np.add.at(_deg70, _e70[:, 0], 1.0); np.add.at(_deg70, _e70[:, 1], 1.0)
            _deg70[_deg70 == 0] = 1.0
            _pre70 = _p70.copy()
            _mm70 = _p70 * 1000.0
            _mask70 = (ss(1490.0, 1520.0, _mm70[:, 1]) * ss(20.0, 50.0, _mm70[:, 2])
                * (1.0 - ss(1578.0, 1588.0, _mm70[:, 1])
                   * (1.0 - ss(1608.0, 1618.0, _mm70[:, 1]))
                   * (1.0 - ss(26.0, 40.0, np.abs(_mm70[:, 0]))))
                * (1.0 - ss(1632.0, 1642.0, _mm70[:, 1])
                   * (1.0 - ss(1664.0, 1674.0, _mm70[:, 1]))
                   * ss(10.0, 20.0, np.abs(_mm70[:, 0]))
                   * (1.0 - ss(54.0, 64.0, np.abs(_mm70[:, 0])))))
            for _it70 in range(_sm70):
                for _lam70 in (0.4,):
                    _sum70 = np.zeros_like(_p70)
                    np.add.at(_sum70, _e70[:, 0], _p70[_e70[:, 1]])
                    np.add.at(_sum70, _e70[:, 1], _p70[_e70[:, 0]])
                    _avg70 = _sum70 / _deg70[:, None]
                    _p70 = _p70 + _lam70 * _mask70[:, None] * (_avg70 - _p70)
            _disp70 = (_p70 - _pre70) * 1000.0
            _dl70 = np.linalg.norm(_disp70, axis=1, keepdims=True)
            _p70 = _pre70 + _disp70 * np.minimum(1.0, 6.0 / np.maximum(_dl70, 1e-9)) / 1000.0
            print("FACE_TALL smooth iters", _sm70, "dispmax_mm",
                  round(float(_dl70.max()), 1))
        write_acc(_mp70["attributes"]["POSITION"], _p70.astype("f4"))
        if _nm70 and _mn70 == "skin.face.003" and "indices" in _mp70:
            _idx70 = acc(_mp70["indices"]).ravel().astype(np.int64)
            _fn70 = np.cross(_p70[_idx70[1::3]] - _p70[_idx70[0::3]],
                             _p70[_idx70[2::3]] - _p70[_idx70[0::3]])
            _nn70 = np.zeros_like(_p70)
            np.add.at(_nn70, _idx70[0::3], _fn70)
            np.add.at(_nn70, _idx70[1::3], _fn70)
            np.add.at(_nn70, _idx70[2::3], _fn70)
            _ln70 = np.linalg.norm(_nn70, axis=1, keepdims=True)
            _nn70 /= np.maximum(_ln70, 1e-12)
            _on70 = acc(_mp70["attributes"]["NORMAL"]).astype(np.float64)
            _use70 = _ln70[:, 0] > 1e-9
            _on70[_use70] = _nn70[_use70]
            write_acc(_mp70["attributes"]["NORMAL"], _on70.astype("f4"))
            print("FACE_TALL normals", int(_use70.sum()))
        print("FACE_TALL", _mn70, "shift_mm",
              round(float(_sh70.min()), 1), round(float(_sh70.max()), 1),
              "y", round(float(_p70[:, 1].min() * 1000)),
              round(float(_p70[:, 1].max() * 1000)))
    for _hm70 in (HAIRF, 9):
        for _mp70 in g["meshes"][_hm70]["primitives"]:
            _p70 = acc(_mp70["attributes"]["POSITION"]).astype(np.float64)
            _sh70 = _remap70(_p70)
            write_acc(_mp70["attributes"]["POSITION"], _p70.astype("f4"))
            print("FACE_TALL cabelo mesh", _hm70, "shift_mm",
                  round(float(_sh70.min()), 1), round(float(_sh70.max()), 1))

# FACE_HEM (2026-12-26 noite local sobre de3904d, desenho
# alvo: franja em arco suave com ponta central, sobrancelha
# visivel). Medido pos-FACE_TALL: hem da franja y1671-1708 em
# zigue-zague de ~20 mm entre bins de x, sobrancelha y1676-1687
# coberta. Fonte/bake geometria pura: hem frontal (z>90,
# |x|<88) levantado ate um arco so -- ponta central y1688,
# laterais y1708 -- sem tocar coroa, mechas laterais nem rosto.
# HF_FACE_HEM=0 reproduz de3904d (ff381f18).
if E("FACE_HEM", 1.0):
    _fc71 = E("FACE_HEM_CENTER_Y", 1688.0)
    _fs71 = E("FACE_HEM_SIDE_Y", 1708.0)
    for _mp71 in g["meshes"][HAIRF]["primitives"]:
        _p71 = acc(_mp71["attributes"]["POSITION"]).astype(np.float64)
        _mm71 = _p71 * 1000.0
        _ax71 = np.abs(_mm71[:, 0])
        _arch71 = _fs71 - (_fs71 - _fc71) * np.exp(-0.5 * (_mm71[:, 0] / 26.0) ** 2)
        _w71 = ss(88.0, 104.0, _mm71[:, 2]) * (1.0 - ss(80.0, 92.0, _ax71)) \
            * (1.0 - ss(1722.0, 1742.0, _mm71[:, 1]))
        _lift71 = np.clip(_arch71 - _mm71[:, 1], 0.0, 34.0) * _w71
        _p71[:, 1] += _lift71 / 1000.0
        if _lift71.max() > 0:
            write_acc(_mp71["attributes"]["POSITION"], _p71.astype("f4"))
            print("FACE_HEM prim moved", int((_lift71 > 0.5).sum()),
                  "liftmax_mm", round(float(_lift71.max()), 1))

# BLUSH2 (2026-12-26 noite local sobre e936181, Lucas: desenho
# alvo blush oval forte sob o olho; folha e936181 blush sumido).
# Medido no GLB f6950695: pink (R-G) max 0,112 na bochecha --
# o gaussiano BLUSH_OVAL (rx17,5 ry10,5) cai entre vertices da
# malha grossa e o pico se perde; centro pre-FACE_TALL. Detalhe
# de superficie = bake na malha: campo oval analitico pos-TALL
# no COLOR_0 da skin.face.003, centro +-42/1632 (sob o olho,
# como o alvo), rx38 ry24, tilt suave, rosa difusa sobre a pele.
# Geometria/morphs/contato intocados. HF_BLUSH2=0 reproduz e936181.
if E("BLUSH2", 1.0):
    _dose72 = E("BLUSH2_DOSE", 0.55)
    _cx72 = E("BLUSH2_CX", 42.0)
    _cy72 = E("BLUSH2_CY", 1632.0)
    _rx72 = E("BLUSH2_RX", 38.0)
    _ry72 = E("BLUSH2_RY", 24.0)
    _pink72 = np.array([0.98, 0.52, 0.55])
    for _mp72 in g["meshes"][HEAD]["primitives"]:
        _mn72 = g["materials"][_mp72["material"]].get("name", "") \
            if "material" in _mp72 else ""
        if _mn72 != "skin.face.003" or "COLOR_0" not in _mp72["attributes"]:
            continue
        _p72 = acc(_mp72["attributes"]["POSITION"]).astype(np.float64) * 1000.0
        _c72 = acc(_mp72["attributes"]["COLOR_0"]).astype(np.float64)
        _a72 = np.zeros(len(_p72))
        for _sd72 in (1.0, -1.0):
            _dx72 = _p72[:, 0] - _sd72 * _cx72
            _dy72 = _p72[:, 1] - _cy72 + 0.15 * _sd72 * _dx72
            _d72 = (_dx72 / _rx72) ** 2 + (_dy72 / _ry72) ** 2
            _a72 = np.maximum(_a72, np.exp(-0.5 * _d72))
        _a72 *= _dose72 * ss(40, 85, _p72[:, 2]) \
            * (1.0 - ss(1652, 1672, _p72[:, 1])) \
            * ss(1548, 1572, _p72[:, 1])
        _c72[:, :3] = _c72[:, :3] * (1.0 - _a72[:, None]) \
            + _pink72[None, :] * _a72[:, None]
        write_acc(_mp72["attributes"]["COLOR_0"], _c72.astype("f4"))
        print("BLUSH2 amax", round(float(_a72.max()), 3),
              "verts_a>0.05", int((_a72 > 0.05).sum()))

# ANEL_PERFIL (2026-12-26 noite local sobre 55679fd, Lucas:
# perfil boca aberta bem feio). Sonda pos-drive: esconder
# boca_anel some a placa rosa pendurada do perfil funda/
# retirada (arco inferior do morph boca_haste em z143/y1548,
# 30+ mm a frente da bochecha), mas a frente perde o selo
# labial (disco marrom nu). Mecanismo: recolher SO o arco
# inferior do alvo do morph (z recua, y sobe, peso suave pelo
# quanto abaixo do centro 1586,5), arco superior/lateral e
# repouso intactos -- selo frontal fica, placa do perfil sai.
# Contato segue runtime (mixer dirige boca_haste).
# HF_ANEL_PERFIL=0 reproduz 55679fd (765df830).
if E("ANEL_PERFIL", 1.0):
    _pull73 = E("ANEL_PERFIL_PULL_MM", 34.0)
    _lift73 = E("ANEL_PERFIL_LIFT_MM", 12.0)
    for _m73 in g["meshes"]:
        if _m73.get("name") != "boca.anel":
            continue
        for _mp73 in _m73["primitives"]:
            _base73 = acc(_mp73["attributes"]["POSITION"]).astype(np.float64)
            _tgt73 = _mp73["targets"][0]
            _d73 = acc(_tgt73["POSITION"]).astype(np.float64)
            _open73 = _base73 + _d73
            _below73 = np.clip((1.5865 - _open73[:, 1]) / 0.0385, 0.0, 1.0)
            _w73 = _below73 ** 1.5
            _side73 = E("ANEL_PERFIL_SIDE_MM", 13.0)
            _sx73 = np.clip(np.abs(_open73[:, 0]) / 0.036, 0.0, 1.0)
            _sw73 = _sx73 ** 2 * (1.0 - ss(1.590, 1.630, _open73[:, 1]))
            _d73[:, 2] -= _side73 / 1000.0 * _sw73
            _d73[:, 2] -= _pull73 / 1000.0 * _w73
            _d73[:, 1] += _lift73 / 1000.0 * _w73
            write_acc(_tgt73["POSITION"], _d73.astype("f4"))
            if "NORMAL" in _tgt73 and "indices" in _mp73:
                _idx73 = acc(_mp73["indices"]).ravel().astype(np.int64)
                def _nr73(P):
                    _fn = np.cross(P[_idx73[1::3]] - P[_idx73[0::3]],
                                   P[_idx73[2::3]] - P[_idx73[0::3]])
                    _nn = np.zeros_like(P)
                    np.add.at(_nn, _idx73[0::3], _fn)
                    np.add.at(_nn, _idx73[1::3], _fn)
                    np.add.at(_nn, _idx73[2::3], _fn)
                    _ln = np.linalg.norm(_nn, axis=1, keepdims=True)
                    return np.where(_ln > 1e-9,
                                    _nn / np.maximum(_ln, 1e-12),
                                    np.array([0.0, 0.0, 1.0]))
                _dn73 = _nr73(_base73 + _d73) - _nr73(_base73)
                write_acc(_tgt73["NORMAL"], _dn73.astype("f4"))
            _new73 = _base73 + _d73
            print("ANEL_PERFIL pull", _pull73, "lift", _lift73,
                  "moved", int((_w73 > 0.05).sum()),
                  "zmax_open_mm", round(float(_new73[:, 2].max() * 1000), 1),
                  "ymin_open_mm", round(float(_new73[:, 1].min() * 1000), 1))

# BUTT_OPEN_ARC (2026-12-26 noite local sobre ef74818, Lucas:
# bunda escura/feia/quadrada/estranha, prateleira no perfil
# opening). Medido skin.001 repouso zmin por banda y (x40-140):
# 840:-144 880:-175 920:-192 960:-199 1000:-191 1040:-189
# 1080:-172 -- plato 920-1040 com paredes; morph opening
# amplifica o pico p/ -209. BUTT_PROFILE no repouso virou bico
# (campo da pose amplifica). Mecanismo no campo da pose: alvo
# do morph "opening" redistribui z -- pico recua, ombros
# (875/1075) avancam, massa conserva, repouso/outras poses e
# frente intactos, sulco |x|<35 fora (bandas partem lateral).
# HF_BUTT_OPEN_ARC=0 reproduz ef74818 (dfaebb5f).
if E("BUTT_OPEN_ARC", 1.0):
    _peak74 = E("BUTT_OPEN_PEAK_MM", 15.0) # opening-bunda-maos2026-12-26: 38/26 passava do ponto (vale y960 -179 contra pico baixo y1040 -202 = prateleira/degrau no perfil); 15/10 domo unico, 0/0 pico baixo, 55/35 beak
    _sh74 = E("BUTT_OPEN_SHOULDER_MM", 10.0)
    for _mp74 in g["meshes"][3]["primitives"][:1]:
        _p74 = acc(_mp74["attributes"]["POSITION"]).astype(np.float64) * 1000.0
        _t74 = _mp74["targets"][0]
        _d74 = acc(_t74["POSITION"]).astype(np.float64)
        _w74 = ss(35.0, 70.0, np.abs(_p74[:, 0])) \
            * (1.0 - ss(140.0, 175.0, np.abs(_p74[:, 0]))) \
            * ss(70.0, 120.0, -_p74[:, 2])
        _g74 = lambda c, s: np.exp(-0.5 * ((_p74[:, 1] - c) / s) ** 2)
        _dz74 = (_peak74 * _g74(970.0, 55.0)
                 - _sh74 * (_g74(875.0, 45.0) + _g74(1075.0, 45.0))) * _w74
        _d74[:, 2] += _dz74 / 1000.0
        write_acc(_t74["POSITION"], _d74.astype("f4"))
        print("BUTT_OPEN_ARC peak", _peak74, "shoulder", _sh74,
              "moved", int((np.abs(_dz74) > 1.0).sum()),
              "dz_mm", round(float(_dz74.min()), 1),
              round(float(_dz74.max()), 1))

# BUTT_ROUND (2026-12-27, Lucas: "arrume as nadegas").
# Medido repouso banda x40-140 zmin: 880:-170 920:-182
# 960:-199 1000:-196 1040:-193 1080:-188 1120:-192 --
# plato longo quadrado/prateleira no perfil, sulco fraco
# embaixo. Redistribui massa: ombros 880/1085 recuam,
# pico 965 avanca leve, bandas partem lateral 4mm,
# sulco |x|<20 fora, frente intacta, sem cratera.
# HF_BUTT_ROUND=0 reproduz a base (com ZERO7=0, a8c63f8).
if E("BUTT_ROUND", 1.0):
    _br = E("BUTT_ROUND_DOSE", 1.4)
    for _bi in (0, 1):
        _mp = g["meshes"][3]["primitives"][_bi]
        _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
        _mm = _p * 1000.0
        _w = ss(35.0, 70.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(140.0, 175.0, np.abs(_mm[:, 0]))) \
            * ss(70.0, 120.0, -_mm[:, 2])
        _g = lambda c, sg: np.exp(-0.5 * ((_mm[:, 1] - c) / sg) ** 2)
        _dz = _br * (14.0 * _g(1085.0, 55.0) + 10.0 * _g(880.0, 45.0)
                     - 6.0 * _g(965.0, 50.0)) * _w
        _p[:, 2] += _dz / 1000.0
        _dx = _br * 4.0 * _g(965.0, 75.0) \
            * ss(20.0, 60.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(120.0, 170.0, np.abs(_mm[:, 0]))) \
            * ss(70.0, 120.0, -_mm[:, 2])
        _p[:, 0] += np.sign(_mm[:, 0]) * _dx / 1000.0
        write_acc(_mp["attributes"]["POSITION"], _p.astype("f4"))
        print("BUTT_ROUND prim", _bi, "dose", _br,
              "dz_mm", round(float(_dz.min()), 1),
              round(float(_dz.max()), 1),
              "moved", int((np.abs(_dz) > 1.0).sum()))

# BUTT_CREASE2 (2026-12-27 sobre af5842b, Lucas: arrume as
# nadegas; residual sulco inferior fraco + degrau alto perfil).
# Medido banda x40-140 zmin: 840:-103 880:-165 (salto 62mm
# em 40 = prateleira inferior, sulco nao le) e 1120:-185
# 1160:-147 (degrau alto 38mm). Suaviza as duas transicoes
# em curva continua: preenche 855, recua 1135, pico 930
# avanca leve, bandas partem lateral embaixo, sulco |x|<20
# e frente fora, sem cratera. HF_BUTT_CREASE2=0 reproduz
# af5842b.
if E("BUTT_CREASE2", 1.0):
    _bc = E("BUTT_CREASE2_DOSE", 2.0)
    for _bi in (0, 1):
        _mp = g["meshes"][3]["primitives"][_bi]
        _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
        _mm = _p * 1000.0
        _w = ss(35.0, 70.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(140.0, 175.0, np.abs(_mm[:, 0]))) \
            * ss(70.0, 120.0, -_mm[:, 2])
        _g = lambda c, sg: np.exp(-0.5 * ((_mm[:, 1] - c) / sg) ** 2)
        _dz = _bc * (-20.0 * _g(855.0, 38.0)
                     + 18.0 * _g(1135.0, 42.0)
                     - 7.0 * _g(930.0, 48.0)) * _w
        _p[:, 2] += _dz / 1000.0
        _dx = _bc * 3.0 * _g(900.0, 65.0) \
            * ss(20.0, 60.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(120.0, 170.0, np.abs(_mm[:, 0]))) \
            * ss(70.0, 120.0, -_mm[:, 2])
        _p[:, 0] += np.sign(_mm[:, 0]) * _dx / 1000.0
        write_acc(_mp["attributes"]["POSITION"], _p.astype("f4"))
        print("BUTT_CREASE2 prim", _bi, "dose", _bc,
              "dz_mm", round(float(_dz.min()), 1),
              round(float(_dz.max()), 1),
              "moved", int((np.abs(_dz) > 1.0).sum()))

# BUTT_CREASE3 (2026-12-27 sobre fa22c64, Lucas: arrume as
# nadegas; residual sulco inferior fraco no opening).
# Dobra inferior y~845 recua em curva suave, pico y950
# avanca leve, bandas partem lateral embaixo, sulco
# central |x|<20 e frente fora, sem cratera.
# HF_BUTT_CREASE3=0 reproduz fa22c64.
if E("BUTT_CREASE3", 1.0):
    _bc3 = E("BUTT_CREASE3_DOSE", 1.4)
    for _bi in (0, 1):
        _mp = g["meshes"][3]["primitives"][_bi]
        _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
        _mm = _p * 1000.0
        _w = ss(35.0, 70.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(140.0, 175.0, np.abs(_mm[:, 0]))) \
            * ss(70.0, 120.0, -_mm[:, 2])
        _g = lambda c, sg: np.exp(-0.5 * ((_mm[:, 1] - c) / sg) ** 2)
        _dz = _bc3 * (13.0 * _g(845.0, 30.0)
                      - 6.0 * _g(950.0, 52.0)
                      + 7.0 * _g(1115.0, 40.0)) * _w
        _p[:, 2] += _dz / 1000.0
        _dx = _bc3 * 3.5 * _g(920.0, 70.0) \
            * ss(20.0, 60.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(120.0, 170.0, np.abs(_mm[:, 0]))) \
            * ss(70.0, 120.0, -_mm[:, 2])
        _p[:, 0] += np.sign(_mm[:, 0]) * _dx / 1000.0
        write_acc(_mp["attributes"]["POSITION"], _p.astype("f4"))
        print("BUTT_CREASE3 prim", _bi, "dose", _bc3,
              "dz_mm", round(float(_dz.min()), 1),
              round(float(_dz.max()), 1),
              "moved", int((np.abs(_dz) > 1.0).sum()))

# BUTT_CREASE4 (2026-12-27 sobre 762cb40, Lucas: arrume as
# nadegas; residual sulco inferior fraco, degrau alto perfil).
# Dobra inferior y~838 recua mais em curva suave, pico y965
# avanca, ombro alto y1125 recua, bandas partem lateral embaixo,
# sulco central |x|<20 e frente fora, sem cratera.
# HF_BUTT_CREASE4=0 reproduz 762cb40.
if E("BUTT_CREASE4", 1.0):
    _bc4 = E("BUTT_CREASE4_DOSE", 1.4)
    for _bi in (0, 1):
        _mp = g["meshes"][3]["primitives"][_bi]
        _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
        _mm = _p * 1000.0
        _w = ss(35.0, 70.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(140.0, 175.0, np.abs(_mm[:, 0]))) \
            * ss(70.0, 120.0, -_mm[:, 2])
        _g = lambda c, sg: np.exp(-0.5 * ((_mm[:, 1] - c) / sg) ** 2)
        _dz = _bc4 * (16.0 * _g(838.0, 26.0)
                      - 7.0 * _g(965.0, 48.0)
                      + 9.0 * _g(1125.0, 36.0)) * _w
        _p[:, 2] += _dz / 1000.0
        _dx = _bc4 * 4.5 * _g(905.0, 62.0) \
            * ss(20.0, 60.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(120.0, 170.0, np.abs(_mm[:, 0]))) \
            * ss(70.0, 120.0, -_mm[:, 2])
        _p[:, 0] += np.sign(_mm[:, 0]) * _dx / 1000.0
        write_acc(_mp["attributes"]["POSITION"], _p.astype("f4"))
        print("BUTT_CREASE4 prim", _bi, "dose", _bc4,
              "dz_mm", round(float(_dz.min()), 1),
              round(float(_dz.max()), 1),
              "moved", int((np.abs(_dz) > 1.0).sum()))

# BUTT_CREASE5 (2026-12-27 sobre fefe734, Lucas: arrume as
# nadegas; residual sulco inferior fraco, degrau alto perfil).
# Dobra inferior y~830 recua em curva suave, pico y960 avanca,
# ombro alto y1130 recua, bandas partem lateral embaixo,
# sulco central |x|<20 e frente fora, sem cratera.
# HF_BUTT_CREASE5=0 reproduz fefe734.
if E("BUTT_CREASE5", 1.0):
    _bc5 = E("BUTT_CREASE5_DOSE", 1.4)
    for _bi in (0, 1):
        _mp = g["meshes"][3]["primitives"][_bi]
        _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
        _mm = _p * 1000.0
        _w = ss(35.0, 70.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(140.0, 175.0, np.abs(_mm[:, 0]))) \
            * ss(70.0, 120.0, -_mm[:, 2])
        _g = lambda c, sg: np.exp(-0.5 * ((_mm[:, 1] - c) / sg) ** 2)
        _dz = _bc5 * (15.0 * _g(830.0, 24.0)
                      - 6.0 * _g(960.0, 46.0)
                      + 8.0 * _g(1130.0, 34.0)) * _w
        _p[:, 2] += _dz / 1000.0
        _dx = _bc5 * 4.0 * _g(900.0, 60.0) \
            * ss(20.0, 60.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(120.0, 170.0, np.abs(_mm[:, 0]))) \
            * ss(70.0, 120.0, -_mm[:, 2])
        _p[:, 0] += np.sign(_mm[:, 0]) * _dx / 1000.0
        write_acc(_mp["attributes"]["POSITION"], _p.astype("f4"))
        print("BUTT_CREASE5 prim", _bi, "dose", _bc5,
              "dz_mm", round(float(_dz.min()), 1),
              round(float(_dz.max()), 1),
              "moved", int((np.abs(_dz) > 1.0).sum()))

# BUTT_CREASE6 (2026-12-27 sobre 20193a2, Lucas: arrume as
# nadegas; residual sulco inferior ainda fraco). Dobra
# inferior y~825 recua mais em curva suave, pico y955 avanca,
# ombro alto y1125 recua, bandas partem lateral embaixo,
# sulco central |x|<20 e frente fora, sem cratera.
# HF_BUTT_CREASE6=0 reproduz 20193a2.
if E("BUTT_CREASE6", 1.0):
    _bc6 = E("BUTT_CREASE6_DOSE", 1.4)  # 0,6 sutil; 1,4 julgada
    for _bi in (0, 1):
        _mp = g["meshes"][3]["primitives"][_bi]
        _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
        _mm = _p * 1000.0
        _w = ss(35.0, 70.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(140.0, 175.0, np.abs(_mm[:, 0]))) \
            * ss(70.0, 120.0, -_mm[:, 2])
        _g = lambda c, sg: np.exp(-0.5 * ((_mm[:, 1] - c) / sg) ** 2)
        _dz = _bc6 * (18.0 * _g(825.0, 22.0)
                      - 7.0 * _g(955.0, 44.0)
                      + 9.0 * _g(1125.0, 32.0)) * _w
        _p[:, 2] += _dz / 1000.0
        _dx = _bc6 * 5.0 * _g(895.0, 55.0) \
            * ss(20.0, 60.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(120.0, 170.0, np.abs(_mm[:, 0]))) \
            * ss(70.0, 120.0, -_mm[:, 2])
        _p[:, 0] += np.sign(_mm[:, 0]) * _dx / 1000.0
        write_acc(_mp["attributes"]["POSITION"], _p.astype("f4"))
        print("BUTT_CREASE6 prim", _bi, "dose", _bc6,
              "dz_mm", round(float(_dz.min()), 1),
              round(float(_dz.max()), 1),
              "moved", int((np.abs(_dz) > 1.0).sum()))

# BUTT_CREASE7 (2026-12-27 sobre e192457, Lucas: arrume as
# nadegas; residual sulco inferior ainda fraco, perfil com
# prateleira). Dobra inferior y~820 recua, pico y950 avanca,
# ombro alto y1130 recua, bandas partem lateral embaixo,
# sulco central |x|<20 e frente fora, sem cratera.
# HF_BUTT_CREASE7=0 reproduz e192457.
if E("BUTT_CREASE7", 1.0):
    _bc7 = E("BUTT_CREASE7_DOSE", 1.0)  # 0,6/1,4 sutis; 1,0 forte julgada
    for _bi in (0, 1):
        _mp = g["meshes"][3]["primitives"][_bi]
        _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
        _mm = _p * 1000.0
        _w = ss(35.0, 70.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(140.0, 175.0, np.abs(_mm[:, 0]))) \
            * ss(70.0, 120.0, -_mm[:, 2])
        _g = lambda c, sg: np.exp(-0.5 * ((_mm[:, 1] - c) / sg) ** 2)
        _dz = _bc7 * (26.0 * _g(820.0, 20.0)
                      - 9.0 * _g(950.0, 42.0)
                      + 12.0 * _g(1130.0, 30.0)) * _w
        _p[:, 2] += _dz / 1000.0
        _dx = _bc7 * 5.0 * _g(890.0, 52.0) \
            * ss(20.0, 60.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(120.0, 170.0, np.abs(_mm[:, 0]))) \
            * ss(70.0, 120.0, -_mm[:, 2])
        _p[:, 0] += np.sign(_mm[:, 0]) * _dx / 1000.0
        write_acc(_mp["attributes"]["POSITION"], _p.astype("f4"))
        print("BUTT_CREASE7 prim", _bi, "dose", _bc7,
              "dz_mm", round(float(_dz.min()), 1),
              round(float(_dz.max()), 1),
              "moved", int((np.abs(_dz) > 1.0).sum()))

# BUTT_CREASE8 (2026-12-27 sobre 4edb063, Lucas: arrume as
# nadegas; residual sulco inferior ainda fraco). Dobra
# inferior y~805 recua, pico y940 avanca, ombro y1115 recua,
# bandas partem lateral embaixo, sulco central |x|<20 e
# frente fora, sem cratera. HF_BUTT_CREASE8_DOSE=0 reproduz
# 4edb063.
if E("BUTT_CREASE8", 1.0):
    _bc8 = E("BUTT_CREASE8_DOSE", 1.4)
    for _bi in (0, 1):
        _mp = g["meshes"][3]["primitives"][_bi]
        _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
        _mm = _p * 1000.0
        _w = ss(32.0, 68.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(138.0, 172.0, np.abs(_mm[:, 0]))) \
            * ss(68.0, 118.0, -_mm[:, 2])
        _g = lambda c, sg: np.exp(-0.5 * ((_mm[:, 1] - c) / sg) ** 2)
        _dz = _bc8 * (18.0 * _g(805.0, 18.0)
                      - 7.0 * _g(940.0, 40.0)
                      + 9.0 * _g(1115.0, 28.0)) * _w
        _p[:, 2] += _dz / 1000.0
        _dx = _bc8 * 6.0 * _g(875.0, 50.0) \
            * ss(18.0, 58.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(118.0, 168.0, np.abs(_mm[:, 0]))) \
            * ss(68.0, 118.0, -_mm[:, 2])
        _p[:, 0] += np.sign(_mm[:, 0]) * _dx / 1000.0
        write_acc(_mp["attributes"]["POSITION"], _p.astype("f4"))
        print("BUTT_CREASE8 prim", _bi, "dose", _bc8,
              "dz_mm", round(float(_dz.min()), 1),
              round(float(_dz.max()), 1),
              "moved", int((np.abs(_dz) > 1.0).sum()))

# BUTT_CREASE9 (2026-12-27 sobre c827b1f, Lucas: arrume as
# nadegas; sulco inferior ainda fraco). Dobra y~800 recua
# mais, pico y940 avanca, ombro y1115 recua, bandas partem
# lateral, sulco central |x|<20 e frente fora, sem cratera.
# HF_BUTT_CREASE9_DOSE=0 reproduz c827b1f.
if E("BUTT_CREASE9", 1.0):
    _bc9 = E("BUTT_CREASE9_DOSE", 1.4)
    for _bi in (0, 1):
        _mp = g["meshes"][3]["primitives"][_bi]
        _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
        _mm = _p * 1000.0
        _w = ss(30.0, 64.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(138.0, 172.0, np.abs(_mm[:, 0]))) \
            * ss(68.0, 118.0, -_mm[:, 2])
        _g = lambda c, sg: np.exp(-0.5 * ((_mm[:, 1] - c) / sg) ** 2)
        _dz = _bc9 * (16.0 * _g(800.0, 16.0)
                      - 6.0 * _g(940.0, 38.0)
                      + 8.0 * _g(1115.0, 26.0)) * _w
        _p[:, 2] += _dz / 1000.0
        _dx = _bc9 * 5.0 * _g(870.0, 48.0) \
            * ss(16.0, 54.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(118.0, 168.0, np.abs(_mm[:, 0]))) \
            * ss(68.0, 118.0, -_mm[:, 2])
        _p[:, 0] += np.sign(_mm[:, 0]) * _dx / 1000.0
        write_acc(_mp["attributes"]["POSITION"], _p.astype("f4"))
        print("BUTT_CREASE9 prim", _bi, "dose", _bc9,
              "dz_mm", round(float(_dz.min()), 1),
              round(float(_dz.max()), 1),
              "moved", int((np.abs(_dz) > 1.0).sum()))

# BUTT_CREASE10 (2026-12-27 sobre c0cb061, Lucas: arrume as
# nadegas; sulco inferior ainda fraco). Dobra y~790 recua,
# pico y945 avanca, ombro y1120 recua, bandas partem mais
# lateral, sulco central |x|<20 e frente fora, sem cratera.
# HF_BUTT_CREASE10_DOSE=0 reproduz c0cb061.
if E("BUTT_CREASE10", 1.0):
    _bc10 = E("BUTT_CREASE10_DOSE", 1.4)
    for _bi in (0, 1):
        _mp = g["meshes"][3]["primitives"][_bi]
        _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
        _mm = _p * 1000.0
        _w = ss(30.0, 64.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(138.0, 172.0, np.abs(_mm[:, 0]))) \
            * ss(68.0, 118.0, -_mm[:, 2])
        _g = lambda c, sg: np.exp(-0.5 * ((_mm[:, 1] - c) / sg) ** 2)
        _dz = _bc10 * (18.0 * _g(790.0, 15.0)
                       - 7.0 * _g(945.0, 40.0)
                       + 9.0 * _g(1120.0, 24.0)) * _w
        _p[:, 2] += _dz / 1000.0
        _dx = _bc10 * 6.0 * _g(865.0, 52.0) \
            * ss(16.0, 54.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(118.0, 168.0, np.abs(_mm[:, 0]))) \
            * ss(68.0, 118.0, -_mm[:, 2])
        _p[:, 0] += np.sign(_mm[:, 0]) * _dx / 1000.0
        write_acc(_mp["attributes"]["POSITION"], _p.astype("f4"))
        print("BUTT_CREASE10 prim", _bi, "dose", _bc10,
              "dz_mm", round(float(_dz.min()), 1),
              round(float(_dz.max()), 1),
              "moved", int((np.abs(_dz) > 1.0).sum()))

# BUTT_CREASE11 (2026-12-27 sobre dc74e7e, Lucas: arrume as
# nadegas; sulco inferior ainda fraco). Dobra y~788 recua mais,
# pico y948 avanca, ombro y1124 recua, bandas partem mais
# lateral, sulco central |x|<20 e frente fora, sem cratera.
# HF_BUTT_CREASE11_DOSE=0 reproduz dc74e7e.
if E("BUTT_CREASE11", 1.0):
    _bc11 = E("BUTT_CREASE11_DOSE", 1.4)
    for _bi in (0, 1):
        _mp = g["meshes"][3]["primitives"][_bi]
        _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
        _mm = _p * 1000.0
        _w = ss(30.0, 64.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(138.0, 172.0, np.abs(_mm[:, 0]))) \
            * ss(68.0, 118.0, -_mm[:, 2])
        _g = lambda c, sg: np.exp(-0.5 * ((_mm[:, 1] - c) / sg) ** 2)
        _dz = _bc11 * (20.0 * _g(788.0, 14.0)
                       - 8.0 * _g(948.0, 42.0)
                       + 10.0 * _g(1124.0, 24.0)) * _w
        _p[:, 2] += _dz / 1000.0
        _dx = _bc11 * 7.0 * _g(868.0, 54.0) \
            * ss(16.0, 54.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(118.0, 168.0, np.abs(_mm[:, 0]))) \
            * ss(68.0, 118.0, -_mm[:, 2])
        _p[:, 0] += np.sign(_mm[:, 0]) * _dx / 1000.0
        write_acc(_mp["attributes"]["POSITION"], _p.astype("f4"))
        print("BUTT_CREASE11 prim", _bi, "dose", _bc11,
              "dz_mm", round(float(_dz.min()), 1),
              round(float(_dz.max()), 1),
              "moved", int((np.abs(_dz) > 1.0).sum()))

# BUTT_CREASE12 (2026-12-27 sobre ef3c4ec, Lucas: arrume as
# nadegas; sulco inferior ainda fraco). Dobra y~784 recua mais
# estreita, pico y952 avanca, ombro y1128 recua, bandas partem
# mais lateral, sulco central |x|<20 e frente fora, sem cratera.
# HF_BUTT_CREASE12_DOSE=0 reproduz ef3c4ec.
if E("BUTT_CREASE12", 1.0):
    _bc12 = E("BUTT_CREASE12_DOSE", 1.4)
    for _bi in (0, 1):
        _mp = g["meshes"][3]["primitives"][_bi]
        _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
        _mm = _p * 1000.0
        _w = ss(30.0, 64.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(138.0, 172.0, np.abs(_mm[:, 0]))) \
            * ss(68.0, 118.0, -_mm[:, 2])
        _g = lambda c, sg: np.exp(-0.5 * ((_mm[:, 1] - c) / sg) ** 2)
        _dz = _bc12 * (22.0 * _g(784.0, 12.0)
                       - 9.0 * _g(952.0, 40.0)
                       + 11.0 * _g(1128.0, 22.0)) * _w
        _p[:, 2] += _dz / 1000.0
        _dx = _bc12 * 8.0 * _g(864.0, 50.0) \
            * ss(16.0, 54.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(118.0, 168.0, np.abs(_mm[:, 0]))) \
            * ss(68.0, 118.0, -_mm[:, 2])
        _p[:, 0] += np.sign(_mm[:, 0]) * _dx / 1000.0
        write_acc(_mp["attributes"]["POSITION"], _p.astype("f4"))
        print("BUTT_CREASE12 prim", _bi, "dose", _bc12,
              "dz_mm", round(float(_dz.min()), 1),
              round(float(_dz.max()), 1),
              "moved", int((np.abs(_dz) > 1.0).sum()))

# BUTT_CREASE13 (2026-12-27 sobre a72f996, Lucas: arrume as
# nadegas; sulco inferior ainda fraco). Dobra y~780 recua
# estreita, pico y948 avanca, ombro y1124 recua, bandas partem
# lateral, sulco central |x|<20 e frente fora, sem cratera.
# HF_BUTT_CREASE13_DOSE=0 reproduz a72f996.
if E("BUTT_CREASE13", 1.0):
    _bc13 = E("BUTT_CREASE13_DOSE", 1.4)
    for _bi in (0, 1):
        _mp = g["meshes"][3]["primitives"][_bi]
        _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
        _mm = _p * 1000.0
        _w = ss(30.0, 64.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(138.0, 172.0, np.abs(_mm[:, 0]))) \
            * ss(68.0, 118.0, -_mm[:, 2])
        _g = lambda c, sg: np.exp(-0.5 * ((_mm[:, 1] - c) / sg) ** 2)
        _dz = _bc13 * (20.0 * _g(780.0, 11.0)
                       - 8.0 * _g(948.0, 38.0)
                       + 10.0 * _g(1124.0, 20.0)) * _w
        _p[:, 2] += _dz / 1000.0
        _dx = _bc13 * 7.0 * _g(860.0, 48.0) \
            * ss(16.0, 54.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(118.0, 168.0, np.abs(_mm[:, 0]))) \
            * ss(68.0, 118.0, -_mm[:, 2])
        _p[:, 0] += np.sign(_mm[:, 0]) * _dx / 1000.0
        write_acc(_mp["attributes"]["POSITION"], _p.astype("f4"))
        print("BUTT_CREASE13 prim", _bi, "dose", _bc13,
              "dz_mm", round(float(_dz.min()), 1),
              round(float(_dz.max()), 1),
              "moved", int((np.abs(_dz) > 1.0).sum()))

# REBUILD_ZERO nadegas: domo redondo + dobra inferior num campo
# unico sobre a fonte limpa (sem BUTT_DOME/ROUND/CREASE empilhados).
# Bandas partem lateral, sulco central e frente fora, sem cratera.
if E("REBUILD_ZERO", 1.0):
    _rb = E("REBUILD_DOSE", 1.0)
    for _bi in (0, 1):
        _mp = g["meshes"][3]["primitives"][_bi]
        _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
        _mm = _p * 1000.0
        _w = ss(28.0, 62.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(140.0, 174.0, np.abs(_mm[:, 0]))) \
            * ss(66.0, 116.0, -_mm[:, 2])
        _g = lambda c, sg: np.exp(-0.5 * ((_mm[:, 1] - c) / sg) ** 2)
        # v14 (sobre 04befbe): perfil ainda prateleira alta e
        # dobra fraca; topo recolhe mais em curva larga,
        # dobra inferior recua definida, domo preservado
        _dz = _rb * (57.0 * _g(770.0, 13.0)
                     - 74.0 * _g(966.0, 37.0)
                     + 62.0 * _g(1146.0, 26.0)) * _w
        _p[:, 2] += _dz / 1000.0
        _dx = _rb * 44.0 * _g(852.0, 36.0) \
            * ss(16.0, 54.0, np.abs(_mm[:, 0])) \
            * (1.0 - ss(118.0, 168.0, np.abs(_mm[:, 0]))) \
            * ss(66.0, 116.0, -_mm[:, 2])
        _p[:, 0] += np.sign(_mm[:, 0]) * _dx / 1000.0
        write_acc(_mp["attributes"]["POSITION"], _p.astype("f4"))
        print("REBUILD_ZERO butt prim", _bi, "dose", _rb,
              "dz_mm", round(float(_dz.min()), 1),
              round(float(_dz.max()), 1))

# CHEEK_RECON (2026-12-26 noite local sobre aefd98a, Lucas: rosto
# amassado/achatado/degraus/nao redondo, desenho alvo oval continuo).
# Medido skin.face.003 pos-ANEL/BUTT: faixa frontal y1510-1652 tem
# ondas residuais vs superficie analitica (media por banda y oscila
# -2,7/+1,8/-1,4/+2,1 mm = degraus horizontais na folha), arestas
# p90 17,5 mm aspecto p90 9,7, normais duplicadas divergem; queixo
# ymin reto 1522 mm em |x|<40 (fundo chato, esquina quadrada).
# Suavizacao Laplacian segue teto (lagrimas pretas). Mecanismo:
# reconstrucao da faixa como UMA superficie coerente -- ajuste
# analitico simetrico z(x,y) robusto sobre a faixa frontal (boca/
# nariz/olho fora) e projecao so em z com teto, sem arrastar xy;
# fundo do queixo vira arco (sobe com |x|^2, centro/boca intactos,
# queixo nunca avanca). Normais geometricas recalculadas. Morphs de
# contato intocados (deltas relativos). HF_CHEEK_RECON=0 reproduz
# aefd98a (1b2a0152).
if E("CHEEK_RECON", 1.0):
    _alpha75 = E("CHEEK_RECON_ALPHA", 0.85)
    _cap75 = E("CHEEK_RECON_CAP_MM", 6.0)
    _chin75 = E("CHEEK_RECON_CHIN_MM", 14.0)
    def _basis75(_x, _y):
        _u = (_x / 100.0) ** 2
        _v = (_y - 1580.0) / 80.0
        return np.column_stack([np.ones_like(_u), _u, _u ** 2, _v,
                                _v ** 2, _v ** 3, _u * _v, _u * _v ** 2,
                                _u ** 2 * _v])
    for _mp75 in g["meshes"][HEAD]["primitives"]:
        _mn75 = g["materials"][_mp75["material"]].get("name", "") \
            if "material" in _mp75 else ""
        if _mn75 not in ("skin.face.003", "skin.face.004"):
            continue
        _p75 = acc(_mp75["attributes"]["POSITION"]).astype(np.float64)
        _old75 = _p75.copy()
        _mm75 = _p75 * 1000.0
        _x75, _y75, _z75 = _mm75[:, 0], _mm75[:, 1], _mm75[:, 2]
        _ax75 = np.abs(_x75)
        # arco do fundo do queixo (as duas peles, sem costura)
        _dy75 = _chin75 * np.minimum((_ax75 / 68.0) ** 2, 1.6) \
            * (1.0 - ss(1548.0, 1586.0, _y75)) \
            * ss(1502.0, 1522.0, _y75) \
            * ss(10.0, 40.0, _z75) * (1.0 - ss(92.0, 106.0, _ax75))
        _p75[:, 1] += _dy75 / 1000.0
        _dz75 = np.zeros(len(_p75))
        _an75 = None
        _n75 = None
        _w75 = np.zeros(len(_p75))
        if _mn75 == "skin.face.003":
            _mouth75 = (_x75 / 42.0) ** 2 + ((_y75 - 1592.0) / 34.0) ** 2
            _fit75 = (_z75 > 72.0) & (_y75 > 1510.0) & (_y75 < 1652.0) \
                & (_ax75 < 96.0) & (_mouth75 > 1.2) \
                & ~((_ax75 < 20.0) & (_y75 > 1596.0))
            _A75 = _basis75(_x75[_fit75], _y75[_fit75])
            _coef75, _, _, _ = np.linalg.lstsq(_A75, _z75[_fit75],
                                               rcond=None)
            for _ in range(2):
                _r75 = _z75[_fit75] - _A75 @ _coef75
                _w75 = 1.0 / (1.0 + (_r75 / 3.0) ** 2)
                _coef75, _, _, _ = np.linalg.lstsq(
                    _A75 * np.sqrt(_w75)[:, None],
                    _z75[_fit75] * np.sqrt(_w75), rcond=None)
            _pred75 = _basis75(_x75, _y75) @ _coef75
            _w75 = ss(1508.0, 1532.0, _y75) \
                * (1.0 - ss(1628.0, 1652.0, _y75)) \
                * (1.0 - ss(88.0, 100.0, _ax75)) \
                * ss(52.0, 78.0, _z75) * ss(0.85, 1.45, _mouth75) \
                * (1.0 - (1.0 - ss(14.0, 26.0, _ax75))
                   * ss(1596.0, 1612.0, _y75))
            _dz75 = _alpha75 * _w75 * np.clip(_pred75 - _z75,
                                              -_cap75, _cap75)
            _p75[:, 2] += _dz75 / 1000.0
            _an75 = None
            if E("CHEEK_RECON_NORM", 1.0):
                # normais analiticas da superficie reconstruida:
                # as geometricas da faixa apontam p/ baixo/lado
                # (nz medio 0,08-0,5) = vincos de sombreamento.
                _u75 = (_x75 / 100.0) ** 2
                _v75 = (_y75 - 1580.0) / 80.0
                _c75 = _coef75
                _dudz75 = _c75[1] + 2.0 * _c75[2] * _u75 \
                    + _c75[6] * _v75 + _c75[7] * _v75 ** 2 \
                    + 2.0 * _c75[8] * _u75 * _v75
                _dzdx75 = _dudz75 * 2.0 * _x75 / 10000.0
                _dzdy75 = (_c75[3] + 2.0 * _c75[4] * _v75
                           + 3.0 * _c75[5] * _v75 ** 2
                           + _c75[6] * _u75 + 2.0 * _c75[7] * _u75 * _v75
                           + _c75[8] * _u75 ** 2) / 80.0
                _an75 = np.column_stack([-_dzdx75, -_dzdy75,
                                         np.ones_like(_x75)])
                _an75 /= np.linalg.norm(_an75, axis=1, keepdims=True)
                # peso das normais: exclusao da boca menor que a da
                # posicao (vincos-bigode vivem em x30-60/y1580-1600,
                # dentro da elipse larga) e faixa vertical maior;
                # posicao/selo seguem com a elipse larga.
                _ms75 = E("CHEEK_RECON_NORM_MOUTH_R", 0.72)
                _mouthn75 = (_x75 / (42.0 * _ms75)) ** 2 \
                    + ((_y75 - 1592.0) / (34.0 * _ms75)) ** 2
                _wn75 = ss(1504.0, 1526.0, _y75) \
                    * (1.0 - ss(1652.0, 1684.0, _y75)) \
                    * (1.0 - ss(90.0, 102.0, _ax75)) \
                    * ss(46.0, 72.0, _z75) * ss(0.70, 1.30, _mouthn75) \
                    * (1.0 - (1.0 - ss(14.0, 26.0, _ax75))
                       * ss(1596.0, 1612.0, _y75))
                _w75 = np.maximum(_w75, _wn75)
            print("CHEEK_RECON fit n", int(_fit75.sum()),
                  "resid_std_mm",
                  round(float((_z75[_fit75]
                               - _A75 @ _coef75).std()), 2))
        if np.abs(_p75 - _old75).max() > 0:
            write_acc(_mp75["attributes"]["POSITION"],
                      _p75.astype("f4"))
            if "indices" in _mp75 and "NORMAL" in _mp75["attributes"]:
                _idx75 = acc(_mp75["indices"]).ravel().astype(np.int64)
                _fn75 = np.cross(
                    _p75[_idx75[1::3]] - _p75[_idx75[0::3]],
                    _p75[_idx75[2::3]] - _p75[_idx75[0::3]])
                _nn75 = np.zeros_like(_p75)
                np.add.at(_nn75, _idx75[0::3], _fn75)
                np.add.at(_nn75, _idx75[1::3], _fn75)
                np.add.at(_nn75, _idx75[2::3], _fn75)
                _ln75 = np.linalg.norm(_nn75, axis=1, keepdims=True)
                _nn75 /= np.maximum(_ln75, 1e-12)
                _on75 = acc(_mp75["attributes"]["NORMAL"]) \
                    .astype(np.float64)
                _use75 = _ln75[:, 0] > 1e-9
                _on75[_use75] = _nn75[_use75]
                if _an75 is not None:
                    _bw75 = np.clip(_w75, 0.0, 1.0)[:, None]
                    _on75 = _on75 * (1.0 - _bw75) + _an75 * _bw75
                    _on75 /= np.maximum(
                        np.linalg.norm(_on75, axis=1, keepdims=True),
                        1e-12)
                write_acc(_mp75["attributes"]["NORMAL"],
                          _on75.astype("f4"))
                _n75 = _on75
        # subdivisao da faixa: tris longas/finas dos cantos da boca
        # geram streaks especulares (bigodes) que normal analitica
        # sozinha nao apaga; cortar arestas longas e projetar os
        # vertices novos na superficie analitica reconstrui a faixa.
        if _mn75 == "skin.face.003" and _n75 is not None \
                and E("CHEEK_RECON_SUBDIV", 1.0):
            _iters75 = int(E("CHEEK_RECON_SUBDIV_ITERS", 2.0))
            _th75 = E("CHEEK_RECON_SUBDIV_MM", 11.0) / 1000.0
            _attrs75 = {}
            for _k75, _ai75 in _mp75["attributes"].items():
                if _k75 == "POSITION":
                    _attrs75[_k75] = _p75.copy()
                elif _k75 == "NORMAL":
                    _attrs75[_k75] = _n75.copy()
                else:
                    _attrs75[_k75] = acc(_ai75).astype(np.float64)
            _tgts75 = [acc(_t75["POSITION"]).astype(np.float64)
                       for _t75 in _mp75.get("targets", [])]
            _tri75 = acc(_mp75["indices"]).ravel().astype(np.int64) \
                .reshape(-1, 3)
            for _it75 in range(_iters75):
                _pos75 = _attrs75["POSITION"]
                _mm75 = _pos75 * 1000.0
                _band75 = (_mm75[:, 1] > 1498.0) & (_mm75[:, 1] < 1684.0) \
                    & (_mm75[:, 2] > 32.0) & (np.abs(_mm75[:, 0]) < 104.0)
                _edges75 = {}
                def _mid75(_a75, _b75):
                    _key75 = (min(_a75, _b75), max(_a75, _b75))
                    if _key75 in _edges75:
                        return _edges75[_key75]
                    _len75 = np.linalg.norm(_pos75[_a75] - _pos75[_b75])
                    if _len75 <= _th75 or not (_band75[_a75]
                                               and _band75[_b75]):
                        _edges75[_key75] = -1
                        return -1
                    _new75 = {}
                    for _k75, _arr75 in _attrs75.items():
                        if _k75 in ("JOINTS_0", "WEIGHTS_0"):
                            continue
                        _new75[_k75] = 0.5 * (_arr75[_a75]
                                              + _arr75[_b75])
                    # merge de influencias: juntas de um extremo com
                    # pesos medios = espinho no skinning da pose.
                    _inf75 = {}
                    for _e75 in (_a75, _b75):
                        for _j75, _w75v in zip(
                                _attrs75["JOINTS_0"][_e75],
                                _attrs75["WEIGHTS_0"][_e75]):
                            _inf75[int(_j75)] = _inf75.get(int(_j75), 0.0) \
                                + 0.5 * float(_w75v)
                    _top75 = sorted(_inf75.items(),
                                    key=lambda _kv: -_kv[1])[:4]
                    _new75["JOINTS_0"] = np.array(
                        [k for k, _ in _top75]
                        + [0] * (4 - len(_top75)), dtype=np.float64)
                    _new75["WEIGHTS_0"] = np.array(
                        [v for _, v in _top75]
                        + [0.0] * (4 - len(_top75)), dtype=np.float64)
                    _mp75mm = _new75["POSITION"] * 1000.0
                    _pred75 = float(_basis75(
                        np.array([_mp75mm[0]]),
                        np.array([_mp75mm[1]])) @ _coef75)
                    _mouthn75 = (_mp75mm[0] / 30.2) ** 2 \
                        + ((_mp75mm[1] - 1592.0) / 24.5) ** 2
                    _wn75 = float(ss(1504.0, 1526.0, _mp75mm[1])
                                  * (1.0 - ss(1652.0, 1684.0, _mp75mm[1]))
                                  * (1.0 - ss(90.0, 102.0,
                                              abs(_mp75mm[0])))
                                  * ss(46.0, 72.0, _mp75mm[2])
                                  * ss(0.70, 1.30, _mouthn75))
                    if _wn75 > 0.0:
                        _new75["POSITION"][2] = (
                            _mp75mm[2] * (1.0 - _alpha75 * _wn75)
                            + _pred75 * _alpha75 * _wn75) / 1000.0
                        _u75 = (_mp75mm[0] / 100.0) ** 2
                        _v75 = (_mp75mm[1] - 1580.0) / 80.0
                        _c75 = _coef75
                        _dzdx75 = (_c75[1] + 2.0 * _c75[2] * _u75
                                   + _c75[6] * _v75
                                   + _c75[7] * _v75 ** 2
                                   + 2.0 * _c75[8] * _u75 * _v75) \
                            * 2.0 * _mp75mm[0] / 10000.0
                        _dzdy75 = (_c75[3] + 2.0 * _c75[4] * _v75
                                   + 3.0 * _c75[5] * _v75 ** 2
                                   + _c75[6] * _u75
                                   + 2.0 * _c75[7] * _u75 * _v75
                                   + _c75[8] * _u75 ** 2) / 80.0
                        _an75v = np.array([-_dzdx75, -_dzdy75, 1.0])
                        _an75v /= np.linalg.norm(_an75v)
                        _new75["NORMAL"] = _new75["NORMAL"] \
                            * (1.0 - _wn75) + _an75v * _wn75
                    _nl75 = np.linalg.norm(_new75["NORMAL"])
                    if _nl75 > 1e-12:
                        _new75["NORMAL"] /= _nl75
                    _wl75 = _new75["WEIGHTS_0"].sum()
                    if _wl75 > 1e-12:
                        _new75["WEIGHTS_0"] /= _wl75
                    _idx75 = len(_attrs75["POSITION"])
                    for _k75 in _attrs75:
                        _attrs75[_k75] = np.vstack(
                            [_attrs75[_k75], _new75[_k75][None, :]])
                    for _ti75 in range(len(_tgts75)):
                        _tgts75[_ti75] = np.vstack(
                            [_tgts75[_ti75],
                             (0.5 * (_tgts75[_ti75][_a75]
                                     + _tgts75[_ti75][_b75]))[None, :]])
                    _edges75[_key75] = _idx75
                    return _idx75
                _out75 = []
                for _a75, _b75, _c75v in _tri75:
                    _ab75 = _mid75(int(_a75), int(_b75))
                    _bc75 = _mid75(int(_b75), int(_c75v))
                    _ca75 = _mid75(int(_c75v), int(_a75))
                    _a75, _b75, _c75v = int(_a75), int(_b75), int(_c75v)
                    _n75s = (_ab75 >= 0) + (_bc75 >= 0) + (_ca75 >= 0)
                    if _n75s == 0:
                        _out75.append((_a75, _b75, _c75v))
                    elif _n75s == 3:
                        _out75 += [(_a75, _ab75, _ca75),
                                   (_ab75, _b75, _bc75),
                                   (_ca75, _bc75, _c75v),
                                   (_ab75, _bc75, _ca75)]
                    elif _ab75 >= 0 and _bc75 >= 0:
                        _out75 += [(_a75, _ab75, _c75v),
                                   (_ab75, _b75, _bc75),
                                   (_ab75, _bc75, _c75v)]
                    elif _bc75 >= 0 and _ca75 >= 0:
                        _out75 += [(_b75, _bc75, _a75),
                                   (_bc75, _c75v, _ca75),
                                   (_bc75, _ca75, _a75)]
                    elif _ca75 >= 0 and _ab75 >= 0:
                        _out75 += [(_c75v, _ca75, _b75),
                                   (_ca75, _a75, _ab75),
                                   (_ca75, _ab75, _b75)]
                    elif _ab75 >= 0:
                        _out75 += [(_a75, _ab75, _c75v),
                                   (_ab75, _b75, _c75v)]
                    elif _bc75 >= 0:
                        _out75 += [(_b75, _bc75, _a75),
                                   (_bc75, _c75v, _a75)]
                    else:
                        _out75 += [(_c75v, _ca75, _b75),
                                   (_ca75, _a75, _b75)]
                _tri75 = np.array(_out75, dtype=np.int64)
                print("CHEEK_RECON subdiv iter", _it75,
                      "verts", len(_attrs75["POSITION"]),
                      "tris", len(_tri75))
            _kind75 = {1: "SCALAR", 2: "VEC2", 3: "VEC3", 4: "VEC4"}
            for _k75, _arr75 in _attrs75.items():
                _oldai75 = _mp75["attributes"][_k75]
                _comp75 = g["accessors"][_oldai75]["componentType"]
                _dt75 = {5126: "f4", 5123: "u2", 5125: "u4",
                         5121: "u1"}[_comp75]
                _mp75["attributes"][_k75] = add_acc(
                    _arr75.astype(_dt75),
                    _kind75[_arr75.shape[1]], _comp75)
            for _ti75, _t75 in enumerate(_mp75.get("targets", [])):
                _t75["POSITION"] = add_acc(_tgts75[_ti75].astype("f4"),
                                           "VEC3", 5126)
            _mp75["indices"] = add_acc(
                _tri75.ravel().astype("u4").reshape(-1, 1),
                "SCALAR", 5125)
        print("CHEEK_RECON", _mn75, "alpha", _alpha75, "cap", _cap75,
              "chin", _chin75, "dz_mm", round(float(_dz75.min()), 1),
              round(float(_dz75.max()), 1),
              "dymax_mm", round(float(_dy75.max()), 1),
              "moved", int((np.abs(_dz75) > 0.5).sum()))

# FACE_NARROW (2026-12-26 noite local sobre 4fe25d0, Lucas:
# mascara larga/menor sem arredondar, desenho alvo oval estreito).
# Medido pos-CHEEK_RECON: skin.face.003 x +-102 mm (205 largo) em
# y1517-1808; rodadas anteriores somaram massa lateral +X
# (FACE_MASS/OVAL_BRIDGE/ROUND_FACE/MID_FULL). Silhueta = malha
# fonte: recolhe o contorno lateral bochecha/mandibula/queixo em
# -X com pico no terco medio-baixo, testa menos, pescoço fora;
# boca.fonte/olho/nariz travados (campo zero em |x|<30), blush
# conforma pelo mesmo campo, slab lateral do cabelo acompanha
# metade. Bojo frontal +Z opcional no meio da bochecha (volume
# redondo sem alargar). Morphs de contato intocados (deltas
# relativos). HF_FACE_NARROW=0 reproduz 4fe25d0 (e7e324aa).
if E("FACE_NARROW", 1.0):
    _amp76 = E("FACE_NARROW_MM", 28.0)
    _bul76 = E("FACE_NARROW_BULGE_MM", 0.0)
    def _field76(_x, _y, _z):
        _ax = np.abs(_x)
        _band = (ss(1496.0, 1536.0, _y)
                 * (1.0 - 0.55 * ss(1668.0, 1740.0, _y))
                 * (1.0 - ss(1760.0, 1810.0, _y)))
        return _amp76 * ss(30.0, 92.0, _ax) * _band \
            * ss(-30.0, 30.0, _z)
    for _mi76, _mesh76 in enumerate(g["meshes"]):
        for _mp76 in _mesh76["primitives"]:
            _mn76 = g["materials"][_mp76["material"]].get("name", "") \
                if "material" in _mp76 else ""
            _k76 = 0.0
            if _mi76 == HEAD and _mn76 in ("skin.face.003",
                                           "skin.face.004",
                                           "rosto.blush"):
                _k76 = 1.0
            elif _mn76 == "rosto.cabelo.mint":
                _pb76 = acc(_mp76["attributes"]["POSITION"]) * 1000.0
                if np.abs(_pb76[:, 0]).min() > 50.0 \
                        and _pb76[:, 1].max() < 1760.0:
                    _k76 = 0.5
            if not _k76:
                continue
            _p76 = acc(_mp76["attributes"]["POSITION"]).astype(np.float64)
            _mm76 = _p76 * 1000.0
            _dx76 = -np.sign(_mm76[:, 0]) * _k76 * _field76(
                _mm76[:, 0], _mm76[:, 1], _mm76[:, 2])
            _p76[:, 0] += _dx76 / 1000.0
            _dz76 = np.zeros(len(_p76))
            if _bul76 and _mn76 == "skin.face.003":
                _dz76 = _bul76 * np.exp(
                    -((np.abs(_mm76[:, 0]) - 52.0) / 26.0) ** 2
                    - ((_mm76[:, 1] - 1612.0) / 42.0) ** 2) \
                    * ss(60.0, 95.0, _mm76[:, 2])
                _p76[:, 2] += _dz76 / 1000.0
            _mp76["attributes"]["POSITION"] = add_acc(
                _p76.astype("f4"), "VEC3", 5126)
            print("FACE_NARROW", _mi76, _mn76, "k", _k76,
                  "dxmax_mm", round(float(np.abs(_dx76).max()), 1),
                  "dzmax_mm", round(float(_dz76.max()), 1),
                  "moved", int((np.abs(_dx76) > 0.5).sum()))

# JAW_OVAL (2026-12-26 noite local sobre 7772346, Lucas: rosto
# amassado/nao redondo, desenho alvo oval com mandibula
# afunilando p/ queixo pequeno redondo). Sonda disco: disco da
# funda = a propria peca (sem penis_001 some; sem boca_anel some
# so o crescente rosa superior; lingua/mouth/SuckMark nao mudam)
# -- selo inferior ja recolhido pelo ANEL_PERFIL, teto conhecido.
# Medido pos-FACE_NARROW skin.face.003 meia-largura por banda y:
# queixo1525:46 mandibula1550:55 boca1575:67 bochecha1625:74
# olho1675:64 -- terco baixo largo/quadrado vs alvo (afunila
# forte abaixo da bochecha). Silhueta = malha fonte: campo -X
# so no terco baixo (pico y1540-1590, zero na bochecha/olho),
# cantos do fundo do queixo sobem (arco, centro intacto, queixo
# nunca avanca), boca.fonte/olho/nariz travados (|x|<24 fora),
# blush conforma, slab lateral do cabelo 0,5x. Morphs de contato
# intocados (deltas relativos); contato segue runtime.
# Campo so na superficie frontal (z45-85): sem o gate z a
# mandibula estreitada expunha a peca na media perfil (lasca
# marrom grande, varA/B/C rejeitadas); varD 16/10 z45-85 le
# oval sem lasca nova alem de triangulo pequeno. HF_JAW_OVAL=0
# reproduz 7772346 (cb7a5f51).
if E("JAW_OVAL", 1.0):
    _amp77 = E("JAW_OVAL_MM", 16.0)
    _lift77 = E("JAW_OVAL_LIFT_MM", 10.0)
    def _field77(_x, _y, _z):
        _ax = np.abs(_x)
        _band = (ss(1498.0, 1542.0, _y)
                 * (1.0 - ss(1588.0, 1642.0, _y)))
        return _amp77 * ss(24.0, 58.0, _ax) * _band \
            * ss(E("JAW_OVAL_Z0", 45.0), E("JAW_OVAL_Z1", 85.0), _z)
    for _mi77, _mesh77 in enumerate(g["meshes"]):
        for _mp77 in _mesh77["primitives"]:
            _mn77 = g["materials"][_mp77["material"]].get("name", "") \
                if "material" in _mp77 else ""
            _k77 = 0.0
            if _mi77 == HEAD and _mn77 in ("skin.face.003",
                                           "skin.face.004",
                                           "rosto.blush"):
                _k77 = 1.0
            elif _mn77 == "rosto.cabelo.mint":
                _pb77 = acc(_mp77["attributes"]["POSITION"]) * 1000.0
                if np.abs(_pb77[:, 0]).min() > 50.0 \
                        and _pb77[:, 1].max() < 1760.0:
                    _k77 = 0.5
            if not _k77:
                continue
            _p77 = acc(_mp77["attributes"]["POSITION"]).astype(np.float64)
            _mm77 = _p77 * 1000.0
            _dx77 = -np.sign(_mm77[:, 0]) * _k77 * _field77(
                _mm77[:, 0], _mm77[:, 1], _mm77[:, 2])
            _p77[:, 0] += _dx77 / 1000.0
            _dy77 = np.zeros(len(_p77))
            if _mn77 in ("skin.face.003", "skin.face.004"):
                _dy77 = _lift77 * ss(18.0, 48.0, np.abs(_mm77[:, 0])) \
                    * (1.0 - ss(1532.0, 1568.0, _mm77[:, 1])) \
                    * ss(1498.0, 1520.0, _mm77[:, 1]) \
                    * ss(0.0, 40.0, _mm77[:, 2])
                _p77[:, 1] += _dy77 / 1000.0
            _mp77["attributes"]["POSITION"] = add_acc(
                _p77.astype("f4"), "VEC3", 5126)
            print("JAW_OVAL", _mi77, _mn77, "k", _k77,
                  "dxmax_mm", round(float(np.abs(_dx77).max()), 1),
                  "dymax_mm", round(float(_dy77.max()), 1),
                  "moved", int((np.abs(_dx77) > 0.5).sum()))

# FACE_ZONE (2026-12-26 noite local sobre 4bb0f80, Lucas: rosto
# horrivel/mascara, blush ate o olho, boca repouso placa sem
# labio). Sonda: pele skin.face.003 e placa continua sobre a
# boca (z121-130, sem buraco), anel rosa coplanar atras; prims
# rosto.blush 62x64mm saturados + rosa assado na pele (R-B
# 0,107 bochecha contra -0,008 testa) = mascara. Tetos desta
# rodada: recesso da pele 18/30mm = ponto escuro/cratera
# (rejeitado), blush 0,72 = ainda mascara. Mecanismo: prim de
# blush recolhido 0,65 p/ oval sob o olho, rosa assado da pele
# atenuado 0,60 p/ tom de pele, leito labial pintado no
# COLOR_0 da pele (elipse 27x8,5 + linha da fenda) -- labio
# legivel frente/perfil sem tocar boca.fonte (nem move nem
# recolore; selo/medidas intactos na folha). Detalhe de
# superficie = bake na malha; contato segue runtime.
# HF_FACE_ZONE=0 reproduz 4bb0f80 (3011411a).
if E("FACE_ZONE", 1.0):
    _bs78 = E("FACE_ZONE_BLUSH_SCALE", 0.65)
    _pa78 = E("FACE_ZONE_PINK_ATTEN", 0.60)
    for _mp78 in g["meshes"][HEAD]["primitives"]:
        _mn78 = g["materials"][_mp78["material"]].get("name", "") \
            if "material" in _mp78 else ""
        if _mn78 == "rosto.blush":
            _p78 = acc(_mp78["attributes"]["POSITION"]).astype(np.float64)
            _mm78 = _p78 * 1000.0
            _cx78 = np.sign(_mm78[:, 0].mean()) * 30.0
            _mm78[:, 0] = _cx78 + (_mm78[:, 0] - _cx78) * _bs78
            _mm78[:, 1] = 1628.0 + (_mm78[:, 1] - 1628.0) * _bs78
            _mp78["attributes"]["POSITION"] = add_acc(
                (_mm78 / 1000.0).astype("f4"), "VEC3", 5126)
            print("FACE_ZONE blush cx", _cx78, "scale", _bs78,
                  "bbox_x", round(float(_mm78[:, 0].min()), 1),
                  round(float(_mm78[:, 0].max()), 1),
                  "bbox_y", round(float(_mm78[:, 1].min()), 1),
                  round(float(_mm78[:, 1].max()), 1))
        elif _mn78 == "skin.face.003" \
                and "COLOR_0" in _mp78["attributes"]:
            _mm78 = acc(_mp78["attributes"]["POSITION"]) \
                .astype(np.float64) * 1000.0
            _c78 = acc(_mp78["attributes"]["COLOR_0"]).astype(np.float64)
            _pink78 = _c78[:, 0] - _c78[:, 2]
            _region78 = ss(1540.0, 1580.0, _mm78[:, 1]) \
                * (1.0 - ss(1660.0, 1710.0, _mm78[:, 1])) \
                * ss(50.0, 90.0, _mm78[:, 2])
            _k78 = np.clip((_pink78 - 0.03) / 0.10, 0.0, 1.0) \
                * _region78 * _pa78
            _tgt78 = np.array([0.905, 0.855, 0.835])
            _c78[:, :3] = _c78[:, :3] * (1.0 - _k78[:, None]) \
                + _tgt78[None, :] * _k78[:, None]
            _e78 = (_mm78[:, 0] / 27.0) ** 2 \
                + ((_mm78[:, 1] - 1587.0) / 8.5) ** 2
            _w78 = (1.0 - ss(0.35, 1.0, _e78)) \
                * ss(90.0, 110.0, _mm78[:, 2])
            _lip78 = np.array([0.94, 0.52, 0.50])
            _c78[:, :3] = _c78[:, :3] * (1.0 - (_w78 * 0.85)[:, None]) \
                + _lip78[None, :] * (_w78 * 0.85)[:, None]
            _line78 = np.exp(-((_mm78[:, 1] - 1588.5) / 1.6) ** 2) \
                * (1.0 - ss(18.0, 26.0, np.abs(_mm78[:, 0]))) \
                * ss(90.0, 110.0, _mm78[:, 2])
            _c78[:, :3] *= (1.0 - 0.55 * _line78)[:, None]
            write_acc(_mp78["attributes"]["COLOR_0"],
                      _c78.astype("f4"))
            print("FACE_ZONE skin pink_kmax", round(float(_k78.max()), 2),
                  "lip_verts", int((_w78 > 0.1).sum()))

# CHIN_ARC (2026-12-26 noite local sobre 5cc5f9e, Lucas: rosto
# amassado/nao redondo, desenho alvo oval, queixo pequeno).
# Medido pos-FACE_ZONE: boca y1588 -> queixo ymin1517 = 71 mm,
# boca -> olho1660 = 72 mm (razao ~1,0); alvo ~0,55. FACE_TALL
# desceu o queixo 26 mm e o terco baixo virou trapezio palido
# longo frente/3-4/blow. Silhueta/proporcao = malha fonte:
# compressao vertical coerente do terco baixo ancorada na boca
# (zero em y>=1588, boca.fonte/lips/dentes/lingua/canal nao
# movem, selo intacto, queixo nunca avanca em z), taper lateral
# da mandibula (centro travado), cabelo lateral conforma 0,4x,
# normais geometricas recalculadas na faixa movida. Morphs de
# contato intocados (deltas relativos); contato segue runtime.
# Variantes: 12mm/0,10 sutil, 28mm/0,22 pinca (queixo some,
# pescoco fino), 20mm/0,16 entrou. HF_CHIN_ARC=0 reproduz
# 5cc5f9e (e8d46d9c).
if E("CHIN_ARC", 1.0):
    _up79 = E("CHIN_ARC_UP_MM", 20.0)
    _tap79 = E("CHIN_ARC_TAPER", 0.16)
    _hair79 = E("CHIN_ARC_HAIR", 0.4)
    for _mp79 in g["meshes"][HEAD]["primitives"]:
        _mn79 = g["materials"][_mp79["material"]].get("name", "") \
            if "material" in _mp79 else ""
        if _mn79 not in ("skin.face.003", "skin.face.004"):
            continue
        _p79 = acc(_mp79["attributes"]["POSITION"]).astype(np.float64)
        _mm79 = _p79 * 1000.0
        _w79 = (1.0 - ss(1522.0, 1588.0, _mm79[:, 1])) \
            * ss(-30.0, -5.0, _mm79[:, 2])
        _dy79 = _up79 * _w79 ** 1.15
        _tw79 = _tap79 * ss(20.0, 48.0, np.abs(_mm79[:, 0])) \
            * (1.0 - ss(1552.0, 1606.0, _mm79[:, 1])) \
            * ss(15.0, 55.0, _mm79[:, 2])
        _p79[:, 1] += _dy79 / 1000.0
        _p79[:, 0] *= (1.0 - _tw79)
        write_acc(_mp79["attributes"]["POSITION"], _p79.astype("f4"))
        _i79 = acc(_mp79["indices"]).ravel().reshape(-1, 3).astype(int)
        _fn79 = np.cross(_p79[_i79[:, 1]] - _p79[_i79[:, 0]],
                         _p79[_i79[:, 2]] - _p79[_i79[:, 0]])
        _nn79 = np.zeros_like(_p79)
        for _k79 in range(3):
            np.add.at(_nn79, _i79[:, _k79], _fn79)
        _nn79 /= np.maximum(np.linalg.norm(_nn79, axis=1,
                                           keepdims=True), 1e-12)
        _n79 = acc(_mp79["attributes"]["NORMAL"]).astype(np.float64)
        _bw79 = np.clip(np.maximum(_w79, _tw79 * 3.0) * 1.4,
                        0.0, 1.0)[:, None]
        _bw79b = _bw79.copy()
        for _k79 in range(3):
            np.maximum.at(_bw79b, _i79[:, _k79],
                          _bw79[_i79].reshape(len(_i79), 3)
                          .max(1)[:, None])
        _sg79 = np.sign((_nn79 * _n79).sum(1, keepdims=True))
        _sg79[_sg79 == 0] = 1.0
        _n79 = _n79 * (1.0 - _bw79b) + _nn79 * _sg79 * _bw79b
        _n79 /= np.maximum(np.linalg.norm(_n79, axis=1,
                                          keepdims=True), 1e-12)
        write_acc(_mp79["attributes"]["NORMAL"], _n79.astype("f4"))
        print("CHIN_ARC", _mn79, "up", _up79, "taper", _tap79,
              "moved", int((_dy79 > 1.0).sum()),
              "ymin", round(float(_p79[:, 1].min() * 1000.0), 1))
    if _hair79 > 0:
        for _hi79 in (0, 2, 3):
            _mp79 = g["meshes"][HAIRF]["primitives"][_hi79]
            _p79 = acc(_mp79["attributes"]["POSITION"]) \
                .astype(np.float64)
            _mm79 = _p79 * 1000.0
            _w79 = (1.0 - ss(1508.0, 1595.0, _mm79[:, 1])) \
                * ss(38.0, 62.0, np.abs(_mm79[:, 0]))
            _p79[:, 1] += _up79 * _hair79 * _w79 / 1000.0
            write_acc(_mp79["attributes"]["POSITION"],
                      _p79.astype("f4"))
            print("CHIN_ARC cabelo prim", _hi79,
                  "moved", int((_up79 * _hair79 * _w79 > 1.0).sum()))

# FINGER_FILL (2026-12-26 noite local sobre a700faa, Lucas:
# maos opening garra/palidas, dedos-palito). Dose de pose e
# teto provado (maos-opening); dedo fino e geometria na fonte:
# engrossa radial ao eixo de cada osso DEF-f_*/DEF-thumb
# (ancora no centroide ponderado dos verts do osso — DEF
# deslocado da malha no bind), cap radial 12-25 mm/disp 7 mm,
# normais recalculadas na faixa. Contato segue runtime.
# Variantes: k0,4 sutil, k0,75 entrou (opening tras diff
# 0,58%, resto da folha ~0). HF_FINGER_FILL=0 reproduz
# a700faa (2b156607).
if E("FINGER_FILL", 1.0):
    _fk80 = E("FINGER_FILL_K", 0.75)
    def _trs80(_n80):
        _T80 = np.eye(4)
        if "matrix" in _n80:
            return np.array(_n80["matrix"]).reshape(4, 4).T
        _x80, _y80, _z80, _w80 = _n80.get("rotation", [0, 0, 0, 1])
        _R80 = np.array([
            [1 - 2 * (_y80 * _y80 + _z80 * _z80),
             2 * (_x80 * _y80 - _z80 * _w80),
             2 * (_x80 * _z80 + _y80 * _w80)],
            [2 * (_x80 * _y80 + _z80 * _w80),
             1 - 2 * (_x80 * _x80 + _z80 * _z80),
             2 * (_y80 * _z80 - _x80 * _w80)],
            [2 * (_x80 * _z80 - _y80 * _w80),
             2 * (_y80 * _z80 + _x80 * _w80),
             1 - 2 * (_x80 * _x80 + _y80 * _y80)]])
        _T80[:3, :3] = _R80 @ np.diag(_n80.get("scale", [1, 1, 1]))
        _T80[:3, 3] = _n80.get("translation", [0, 0, 0])
        return _T80
    _par80 = {}
    for _i80, _n80 in enumerate(g["nodes"]):
        for _c80 in _n80.get("children", []):
            _par80[_c80] = _i80
    _glob80 = {}
    def _G80(_i80):
        if _i80 not in _glob80:
            _glob80[_i80] = (_G80(_par80[_i80]) if _i80 in _par80
                             else np.eye(4)) @ _trs80(g["nodes"][_i80])
        return _glob80[_i80]
    _fing80 = {}
    for _ji80, _jn80 in enumerate(g["skins"][0]["joints"]):
        _nm80 = g["nodes"][_jn80].get("name", "")
        if _nm80.startswith("DEF-f_") or _nm80.startswith("DEF-thumb"):
            _M80 = _G80(_jn80)
            _ax80 = _M80[:3, 1] / np.linalg.norm(_M80[:3, 1])
            _fing80[_ji80] = _ax80
    for _mp80 in g["meshes"][3]["primitives"][:2]:
        _mn80 = g["materials"][_mp80["material"]].get("name", "") \
            if "material" in _mp80 else ""
        if _mn80 != "skin.001":
            continue
        _p80 = acc(_mp80["attributes"]["POSITION"]).astype(np.float64)
        _J80 = acc(_mp80["attributes"]["JOINTS_0"]).astype(int)
        _W80 = acc(_mp80["attributes"]["WEIGHTS_0"]).astype(np.float64)
        _disp80 = np.zeros_like(_p80)
        _ws80 = np.zeros(len(_p80))
        for _ji80, _ax80 in _fing80.items():
            _w80 = np.where(_J80 == _ji80, _W80, 0).sum(1)
            if _w80.sum() <= 0:
                continue
            _head80 = (_p80 * _w80[:, None]).sum(0) / _w80.sum()
            _rel80 = _p80 - _head80
            _al80 = _rel80 @ _ax80
            _rad80 = _rel80 - np.outer(_al80, _ax80)
            _rl80 = np.linalg.norm(_rad80, axis=1)
            _gate80 = np.clip(1 - np.abs(_al80 - 0.02) / 0.035, 0, 1) \
                * np.clip(1 - (_rl80 - 0.012) / 0.013, 0, 1)
            _disp80 += _rad80 * (_fk80 * _w80 * _gate80)[:, None]
            _ws80 = np.maximum(_ws80, _w80 * _gate80)
        _dl80 = np.linalg.norm(_disp80, axis=1, keepdims=True)
        _disp80 *= np.minimum(1, 0.007 / np.maximum(_dl80, 1e-9))
        if np.abs(_disp80).max() <= 0:
            continue
        _p80 = _p80 + _disp80
        write_acc(_mp80["attributes"]["POSITION"], _p80.astype("f4"))
        _i80 = acc(_mp80["indices"]).ravel().reshape(-1, 3).astype(int)
        _fn80 = np.cross(_p80[_i80[:, 1]] - _p80[_i80[:, 0]],
                         _p80[_i80[:, 2]] - _p80[_i80[:, 0]])
        _nn80 = np.zeros_like(_p80)
        for _k80 in range(3):
            np.add.at(_nn80, _i80[:, _k80], _fn80)
        _nn80 /= np.maximum(np.linalg.norm(_nn80, axis=1,
                                           keepdims=True), 1e-12)
        _n80 = acc(_mp80["attributes"]["NORMAL"]).astype(np.float64)
        _bw80 = np.clip(_ws80 * 1.6, 0, 1)[:, None]
        _bw80b = _bw80.copy()
        for _k80 in range(3):
            np.maximum.at(_bw80b, _i80[:, _k80],
                          _bw80[_i80].reshape(len(_i80), 3)
                          .max(1)[:, None])
        _sg80 = np.sign((_nn80 * _n80).sum(1, keepdims=True))
        _sg80[_sg80 == 0] = 1.0
        _n80 = _n80 * (1 - _bw80b) + _nn80 * _sg80 * _bw80b
        _n80 /= np.maximum(np.linalg.norm(_n80, axis=1,
                                          keepdims=True), 1e-12)
        write_acc(_mp80["attributes"]["NORMAL"], _n80.astype("f4"))
        print("FINGER_FILL", _mn80, "k", _fk80,
              "moved", int((np.linalg.norm(_disp80, axis=1)
                            > 0.001).sum()),
              "disp_max_mm",
              round(float(np.linalg.norm(_disp80, axis=1).max()
                          * 1000), 1))

# WAIST_SMOOTH (2026-12-26 noite local sobre 84ff071, Lucas:
# espinhos cintura opening). Sonda skinning CPU na pose opening:
# arestas 5-7,8x na faixa y1,12-1,16 mistura pelvis/spine/thigh
# (peso descontínuo entre vizinhos = triângulo-espinho sobre a
# banda). Mecanismo: suaviza pesos no grafo da malha na faixa
# cintura/quadril (y0,88-1,24, |x|<=0,21, dominante
# pelvis/spine/ass/thigh), alpha 0,7 x12 iter, top4
# renormalizado; contato segue runtime, forma/silhueta intactas.
# Variantes: faixa estreita 0,85x20 espinho some mas faceta;
# larga 0,85x20 idem; 0,7x12 entrou (opening tras diff 0,50%,
# perfil 0,54%, resto da folha ~0, medidas intactas).
# HF_WAIST_SMOOTH=0 reproduz 84ff071 (e5f69428).
if E("WAIST_SMOOTH", 1.0):
    import collections as _col81
    _al81 = E("WAIST_SMOOTH_ALPHA", 0.7)
    _it81 = int(E("WAIST_SMOOTH_ITERS", 12))
    _names81 = [g["nodes"][_j81].get("name", "")
                for _j81 in g["skins"][0]["joints"]]
    _allow81 = np.array([
        any(_s81 in _n81 for _s81 in ("pelvis", "spine", "ass",
                                      "thigh", "root"))
        and not any(_s81 in _n81 for _s81 in (
            "hand", "forearm", "upper_arm", "shoulder", "breast",
            "neck", "head"))
        for _n81 in _names81])
    for _mp81 in g["meshes"][3]["primitives"][:2]:
        _mn81 = g["materials"][_mp81["material"]].get("name", "") \
            if "material" in _mp81 else ""
        if _mn81 != "skin.001":
            continue
        _p81 = acc(_mp81["attributes"]["POSITION"]).astype(np.float64)
        _J81 = acc(_mp81["attributes"]["JOINTS_0"])
        _W81 = acc(_mp81["attributes"]["WEIGHTS_0"])
        _J81i = _J81.astype(int)
        _W81f = _W81.astype(np.float64)
        _i81 = acc(_mp81["indices"]).ravel().reshape(-1, 3).astype(int)
        _band81 = ((_p81[:, 1] >= 0.88) & (_p81[:, 1] <= 1.24)
                   & (np.abs(_p81[:, 0]) <= 0.21))
        _dom81 = _J81i[np.arange(len(_p81)), _W81f.argmax(1)]
        _band81 &= _allow81[_dom81]
        _adj81 = [set() for _ in range(len(_p81))]
        for _a81, _b81, _c81 in _i81:
            _adj81[_a81].update((_b81, _c81))
            _adj81[_b81].update((_a81, _c81))
            _adj81[_c81].update((_a81, _b81))
        _cur81 = [dict(zip(_J81i[_i].tolist(), _W81f[_i].tolist()))
                  for _i in range(len(_p81))]
        _bidx81 = np.where(_band81)[0]
        for _ in range(_it81):
            _nxt81 = list(_cur81)
            for _i in _bidx81:
                _nb81 = [_cur81[_j] for _j in sorted(_adj81[_i])]
                if not _nb81:
                    continue
                _avg81 = _col81.Counter()
                for _dd81 in _nb81:
                    for _k81, _v81 in _dd81.items():
                        if _allow81[_k81]:
                            _avg81[_k81] += _v81 / len(_nb81)
                _s81 = sum(_avg81.values())
                if _s81 <= 0:
                    continue
                _mix81 = _col81.Counter()
                for _k81, _v81 in _cur81[_i].items():
                    _mix81[_k81] += _v81 * (1 - _al81)
                _tot81 = sum(_cur81[_i].values())
                for _k81, _v81 in _avg81.items():
                    _mix81[_k81] += _v81 / _s81 * _al81 * _tot81
                _nxt81[_i] = dict(_mix81)
            _cur81 = _nxt81
        _J81o, _W81o = _J81i.copy(), _W81f.copy()
        _chg81 = 0
        for _i in _bidx81:
            _items81 = sorted(_cur81[_i].items(),
                              key=lambda kv: (-kv[1], kv[0]))[:4]
            _s81 = sum(_v for _, _v in _items81)
            if _s81 <= 0:
                continue
            _nj81 = [_k for _k, _ in _items81] + \
                [_items81[0][0]] * (4 - len(_items81))
            _nw81 = [_v / _s81 for _, _v in _items81] + \
                [0.0] * (4 - len(_items81))
            _old81 = dict(zip(_J81i[_i].tolist(), _W81f[_i].tolist()))
            if max(abs(_old81.get(_k, 0) - _v)
                   for _k, _v in zip(_nj81, _nw81)) > 0.01:
                _chg81 += 1
            _J81o[_i], _W81o[_i] = _nj81, _nw81
        write_acc(_mp81["attributes"]["JOINTS_0"],
                  _J81o.astype(_J81.dtype))
        write_acc(_mp81["attributes"]["WEIGHTS_0"],
                  _W81o.astype(_W81.dtype))
        print("WAIST_SMOOTH", _mn81, "alpha", _al81, "iters", _it81,
              "faixa", int(_band81.sum()), "alterados", _chg81)


# BROW_SHELF (2026-12-26 noite local sobre 924e3fc, Lucas: rosto
# amassado/degraus/nao redondo, olho caido, placa lateral perfil).
# Medido skin.face.003: crista da sobrancelha zmax 148 mm em
# y1660-1680 contra testa parede z112 (y1740-1808) = prateleira
# de 36 mm cobrindo o topo do olho (olho y1644-1672, socket
# z129-135 atras da crista) -- o "olho caido" era pele cobrindo.
# Bloco final geometria pura: crista recolhe gaussiana y1678
# (22 mm, so superficie frontal z>70, |x|<78), testa avanca
# gaussiana y1750 (10 mm) fechando o arco testa-sobrancelha,
# prim da sobrancelha recua 13 mm junto. boca.fonte/lips/olho/
# queixo nao movem (queixo nunca avanca), contato runtime
# intacto. Variantes 14/6/8 sutil, 22/10/13 vence (olho abre
# grande assentado frente/perfil/3-4), 30/14/18 olho salta.
# Tetos da mesma rodada: mancha coxa interna nao e COLOR_0
# (piso 0,985 diff 0,00%), arco morph opening mais forte vira
# bico no perfil (rejeitado). HF_BROW_SHELF=0 reproduz 924e3fc
# (435d85ff).
if E("BROW_SHELF", 1.0):
    _rec82 = E("BROW_SHELF_RECESS_MM", 22.0)
    _fore82 = E("BROW_SHELF_FORE_MM", 10.0)
    _brow82 = E("BROW_SHELF_BROW_MM", 13.0)
    for _mp82 in g["meshes"][HEAD]["primitives"]:
        _mn82 = g["materials"][_mp82["material"]].get("name", "") \
            if "material" in _mp82 else ""
        if _mn82 in ("skin.face.003", "skin.face.004"):
            _p82 = acc(_mp82["attributes"]["POSITION"]).astype(np.float64)
            _mm82 = _p82 * 1000.0
            _dz82 = (-_rec82 * np.exp(-0.5 * ((_mm82[:, 1] - 1678.0) / 30.0) ** 2)
                     + _fore82 * np.exp(-0.5 * ((_mm82[:, 1] - 1750.0) / 55.0) ** 2)) \
                * ss(70.0, 105.0, _mm82[:, 2]) \
                * (1.0 - ss(62.0, 78.0, np.abs(_mm82[:, 0])))
            _p82[:, 2] += _dz82 / 1000.0
            write_acc(_mp82["attributes"]["POSITION"], _p82.astype("f4"))
            print("BROW_SHELF", _mn82, "dz_mm",
                  round(float(_dz82.min()), 1), round(float(_dz82.max()), 1),
                  "moved", int((np.abs(_dz82) > 1.0).sum()))
        elif _mn82 == "rosto.olho.claude.brow":
            _p82 = acc(_mp82["attributes"]["POSITION"]).astype(np.float64)
            _p82[:, 2] -= _brow82 / 1000.0
            write_acc(_mp82["attributes"]["POSITION"], _p82.astype("f4"))
            print("BROW_SHELF brow recua", _brow82, "mm")


# NOSE_PLATE (2026-12-26 noite local sobre 0b2096e, Lucas: rosto
# amassado/degraus/feio, desenho alvo distante). Medido: nariz era
# remendo planar -- prim rosto.face_nose fita plana 16x20 mm
# assimetrica (x -8..+13, z~128) + tip z132-135 sobre pele fonte
# afundada (z118-122 no centro) = retangulo branco colado no
# rosto frente/3-4/perfil. Bloco final: placas afundam 25 mm pra
# dentro da pele (somem) e a crista do nariz nasce na pele fonte
# skin.face.003 (gaussiana estreita 12 mm y1634 sigx5,5 sigy15 +
# ponta 5 mm y1620, so frontal z>90). boca.fonte/lips/olho/queixo
# nao movem, contato runtime intacto. Variantes: so afundar =
# vale liso; crista 8+3 sutil; 12+5 vence (ponta le no perfil/3-4,
# frente limpa sem adesivo, como a referencia). HF_NOSE_PLATE=0
# reproduz 0b2096e (c13d600e).
if E("NOSE_PLATE", 1.0):
    _ridge83 = E("NOSE_PLATE_RIDGE_MM", 12.0)
    _tip83 = E("NOSE_PLATE_TIP_MM", 5.0)
    _sink83 = E("NOSE_PLATE_SINK_MM", 25.0)
    for _mp83 in g["meshes"][HEAD]["primitives"]:
        _mn83 = g["materials"][_mp83["material"]].get("name", "") \
            if "material" in _mp83 else ""
        if _mn83 in ("rosto.face_nose", "rosto.face_nose_tip"):
            _p83 = acc(_mp83["attributes"]["POSITION"]).astype(np.float64)
            _p83[:, 2] -= _sink83 / 1000.0
            write_acc(_mp83["attributes"]["POSITION"], _p83.astype("f4"))
            print("NOSE_PLATE placa afunda", _mn83, _sink83, "mm")
        elif _mn83 == "skin.face.003":
            _p83 = acc(_mp83["attributes"]["POSITION"]).astype(np.float64)
            _mm83 = _p83 * 1000.0
            _dz83 = (_ridge83 * np.exp(-0.5 * (_mm83[:, 0] / 5.5) ** 2)
                     * np.exp(-0.5 * ((_mm83[:, 1] - 1634.0) / 15.0) ** 2)
                     + _tip83 * np.exp(-0.5 * (_mm83[:, 0] / 9.0) ** 2)
                     * np.exp(-0.5 * ((_mm83[:, 1] - 1620.0) / 8.0) ** 2)) \
                * (_mm83[:, 2] > 90.0)
            _p83[:, 2] += _dz83 / 1000.0
            write_acc(_mp83["attributes"]["POSITION"], _p83.astype("f4"))
            print("NOSE_PLATE crista pele dz_mm",
                  round(float(_dz83.max()), 1),
                  "moved", int((_dz83 > 1.0).sum()))


# EYE_SEAT (2026-12-26 noite local sobre 7abc77c, Lucas: rosto
# amassado/degraus/feio, desenho alvo distante, queixo/testa
# palidos). Medido: prims do olho sao placa plana z132-135 sobre
# pele z115-131 (borda inferior/lateral flutua 15-20 mm) = olho
# saltado com anel branco frente/perfil; sobrancelha prim
# y1686-1697 alta longe do olho (referencia: baixa, perto do
# olho semicerrado); COLOR_0 testa y1720 0,964/0,942 contra
# bochecha 0,919/0,829 e prim skin.face.004 (queixo) 0,991 =
# parede palida/degrau. Bloco final: socket afunda 25 mm (some,
# sonda so socket diff 0,01% = teto), eye/lash recuam 5 mm e
# assentam na pele (10 mm olho menor/triste, rejeitado),
# sobrancelha desce 14 mm, COLOR_0 testa frontal (y1670-1740,
# z>50) e queixo puxam pro tom da bochecha 0,93/0,845/0,82.
# boca.fonte/lips/queixo geometria nao movem (queixo nunca
# avanca), contato runtime intacto. HF_EYE_SEAT=0 reproduz
# 7abc77c (56ec8603).
if E("EYE_SEAT", 1.0):
    _eye84 = E("EYE_SEAT_EYE_MM", 5.0)
    _sock84 = E("EYE_SEAT_SOCKET_MM", 25.0)
    _brow84 = E("EYE_SEAT_BROW_DY_MM", 14.0)
    for _mp84 in g["meshes"][HEAD]["primitives"]:
        _mn84 = g["materials"][_mp84["material"]].get("name", "") \
            if "material" in _mp84 else ""
        if _mn84 in ("rosto.olho.claude.socket",
                     "rosto.olho.claude.eye",
                     "rosto.olho.claude.lash",
                     "rosto.olho.claude.brow"):
            _p84 = acc(_mp84["attributes"]["POSITION"]).astype(np.float64)
            if _mn84 == "rosto.olho.claude.socket":
                _p84[:, 2] -= _sock84 / 1000.0
            elif _mn84 == "rosto.olho.claude.brow":
                _p84[:, 1] -= _brow84 / 1000.0
            else:
                _p84[:, 2] -= _eye84 / 1000.0
            write_acc(_mp84["attributes"]["POSITION"], _p84.astype("f4"))
            print("EYE_SEAT", _mn84)
        elif _mn84 in ("skin.face.003", "skin.face.004") \
                and "COLOR_0" in _mp84["attributes"]:
            _p84 = acc(_mp84["attributes"]["POSITION"]).astype(np.float64)
            _mm84 = _p84 * 1000.0
            _c84 = acc(_mp84["attributes"]["COLOR_0"]).astype(np.float64)
            if _mn84 == "skin.face.004":
                _w84 = np.ones(len(_c84)) * 0.85
            else:
                _w84 = (np.clip((_mm84[:, 1] - 1670.0) / 60.0, 0, 1)
                        * np.clip((_mm84[:, 2] - 50.0) / 50.0, 0, 1) * 0.8)
                _w84 = np.where(_mm84[:, 1] > 1740.0, 0.0, _w84)
            _t84 = np.array([0.93, 0.845, 0.82])
            _c84[:, :3] = _c84[:, :3] * (1 - _w84[:, None]) + _t84 * _w84[:, None]
            write_acc(_mp84["attributes"]["COLOR_0"], _c84.astype("f4"))
            print("EYE_SEAT cor", _mn84, "moved", int((_w84 > 0.05).sum()))


# HAIR_SLAB (2026-12-26 noite local sobre c6a1078, Lucas: rosto
# horrivel/amassado, desenho alvo distante, slab de cabelo).
# Medido: placa retangular escura no topo da cabeca = escalpo
# skin.face.003 y>1755 z121 a frente do cabelo z109-114 (cor
# 0,168/0,138/0,201); faixa reta da franja = prim1 HAIRF
# (406v, x+-75 y1688-1808) cobrindo a franja em ponta da massa
# prim0 (borda y1689 centro, 1700-1715 laterais). Sonda
# esconder-um-a-um: sem prim1 a ponta aparece como o alvo;
# perfil identico. Bloco final: prim1 afunda 250 mm (some),
# escalpo recua 35 mm atras do cabelo (campo y1742-1785,
# z55-95, |x|<62-80), ponta central da franja prim0 desce
# 22 mm (gaussiana x sig42, so borda frontal) encurtando a
# testa sem cobrir olho/sobrancelha lateral. boca.fonte/lips/
# olho/queixo nao movem, contato runtime intacto.
# HF_HAIR_SLAB=0 reproduz c6a1078 (98d964c0).
if E("HAIR_SLAB", 1.0):
    _scalp85 = E("HAIR_SLAB_SCALP_MM", 35.0)
    _tip85 = E("HAIR_SLAB_TIP_MM", 22.0)
    for _hi85, _mp85 in enumerate(g["meshes"][HAIRF]["primitives"]):
        _p85 = acc(_mp85["attributes"]["POSITION"]).astype(np.float64)
        _mm85 = _p85 * 1000.0
        if _hi85 == 1:
            _p85[:, 2] -= 0.250
            write_acc(_mp85["attributes"]["POSITION"], _p85.astype("f4"))
            print("HAIR_SLAB prim1 franja placa afunda 250 mm")
        elif _hi85 == 0:
            _w85 = (np.exp(-0.5 * (_mm85[:, 0] / 42.0) ** 2)
                    * ss(95.0, 130.0, _mm85[:, 2])
                    * (1.0 - ss(1715.0, 1760.0, _mm85[:, 1]))
                    * ss(1660.0, 1690.0, _mm85[:, 1]))
            _p85[:, 1] -= _tip85 / 1000.0 * _w85
            write_acc(_mp85["attributes"]["POSITION"], _p85.astype("f4"))
            print("HAIR_SLAB ponta franja desce", _tip85, "mm moved",
                  int((_w85 > 0.05).sum()))
    for _mp85 in g["meshes"][HEAD]["primitives"]:
        _mn85 = g["materials"][_mp85["material"]].get("name", "") \
            if "material" in _mp85 else ""
        if _mn85 == "skin.face.003":
            _p85 = acc(_mp85["attributes"]["POSITION"]).astype(np.float64)
            _mm85 = _p85 * 1000.0
            _w85 = (ss(1742.0, 1785.0, _mm85[:, 1])
                    * ss(55.0, 95.0, _mm85[:, 2])
                    * (1.0 - ss(62.0, 80.0, np.abs(_mm85[:, 0]))))
            _p85[:, 2] -= _scalp85 / 1000.0 * _w85
            write_acc(_mp85["attributes"]["POSITION"], _p85.astype("f4"))
            print("HAIR_SLAB escalpo recua", _scalp85, "mm moved",
                  int((_w85 > 0.05).sum()))

# HAIR_WINGS (2026-12-26 noite local sobre 631790d, Lucas: rosto
# horrivel, desenho alvo distante; fila: mechas laterais jagged).
# Medido: massa prim0 HAIRF asas x+-268 em y1400-1600 (referencia
# cabelo ate o ombro, largura ~cabeca) + fios frontais finos
# z55-77 y1450-1520 descendo sobre o peito (espinhos). Sonda:
# esconder prim2/3 nao tira espinho (e prim0); recolher so /
# encurtar so = parcial. Bloco final prim0: teto |x| 268->135 mm
# rampa y1650-1450 (excedente comprime 0,15), pontas y<1480 sobem
# 70 mm, fios frontais z>20 y<1520 |x|<120 sobem 90 mm e recuam
# z 40 mm, fios z>30 y<1560 35<|x|<125 sobem mais 110 mm.
# Rosto/olho/boca.fonte/queixo nao movem, contato runtime intacto.
# HF_HAIR_WINGS=0 reproduz 631790d (3fe300d8).
if E("HAIR_WINGS", 1.0):
    _mp86 = g["meshes"][HAIRF]["primitives"][0]
    _p86 = acc(_mp86["attributes"]["POSITION"]).astype(np.float64)
    _mm86 = _p86 * 1000.0
    _x86, _y86, _z86 = _mm86[:, 0].copy(), _mm86[:, 1].copy(), _mm86[:, 2].copy()
    _w86 = 1.0 - ss(1450.0, 1650.0, _y86)
    _teto86 = 268.0 - (268.0 - 135.0) * _w86
    _over86 = np.abs(_x86) > _teto86
    _x86[_over86] = np.sign(_x86[_over86]) * (
        _teto86[_over86] + (np.abs(_x86[_over86]) - _teto86[_over86]) * 0.15)
    _w86 = 1.0 - ss(1366.0, 1480.0, _y86)
    _y86 = _y86 + 70.0 * _w86 * _w86
    _m86 = (_z86 > 20.0) & (_y86 < 1520.0) & (np.abs(_x86) < 120.0)
    _wf86 = (1.0 - ss(1366.0, 1520.0, _y86)) * _m86
    _y86 = _y86 + 90.0 * _wf86 * _wf86
    _z86 = _z86 - 40.0 * _wf86
    _m86 = (_z86 > 30.0) & (_y86 < 1560.0) & (np.abs(_x86) > 35.0) \
        & (np.abs(_x86) < 125.0)
    _wf86 = (1.0 - ss(1420.0, 1560.0, _y86)) * _m86
    _y86 = _y86 + 110.0 * _wf86 * _wf86
    _p86[:, 0], _p86[:, 1], _p86[:, 2] = _x86 / 1000.0, _y86 / 1000.0, _z86 / 1000.0
    write_acc(_mp86["attributes"]["POSITION"], _p86.astype("f4"))
    print("HAIR_WINGS asas recolhem teto 135 fios sobem moved",
          int(_over86.sum()))


# EYE_ALMOND (2026-12-26 noite local sobre a78d65b, Lucas: rosto
# horrivel/amassado, desenho alvo distante). Medido: olho prim
# 47x28 mm por lado (razao 1,68, redondo totalmente aberto) +
# sobrancelha arco grosso y1672-1683 contra alvo amendoado largo
# semicerrado (razao ~3, iris visivel, sobrancelha fina baixa).
# Bloco final forma na fonte: socket/eye/lash comprimem y 0,70
# em torno de 1658 e alargam x 1,05 em torno de +-37 (olho
# 49x20, razao 2,5, iris marrom visivel grande), sobrancelha
# achata/afina (desvio y 0,65, desce 1 mm). boca.fonte/lips/
# queixo nao movem, morph palpebra segue runtime. Variantes:
# 0,58 fenda sonolenta rejeitada, 0,78 ganho menor, 0,70 vence
# (diff neutra frente 1,07% media frente 1,93% funda frente
# 1,87% opening 0,00%). HF_EYE_ALMOND=0 reproduz a78d65b
# (03933f67).
if E("EYE_ALMOND", 1.0):
    _ys87 = E("EYE_ALMOND_SY", 0.70)
    _xs87 = E("EYE_ALMOND_SX", 1.05)
    _br87 = E("EYE_ALMOND_BROW", 0.65)
    for _mp87 in g["meshes"][HEAD]["primitives"]:
        _mn87 = g["materials"][_mp87["material"]].get("name", "") \
            if "material" in _mp87 else ""
        if _mn87 in ("rosto.olho.claude.socket",
                     "rosto.olho.claude.eye",
                     "rosto.olho.claude.lash"):
            _p87 = acc(_mp87["attributes"]["POSITION"]).astype(np.float64)
            _mm87 = _p87 * 1000.0
            _mm87[:, 1] = 1658.0 + (_mm87[:, 1] - 1658.0) * _ys87
            _cx87 = np.sign(_mm87[:, 0]) * 37.0
            _mm87[:, 0] = _cx87 + (_mm87[:, 0] - _cx87) * _xs87
            write_acc(_mp87["attributes"]["POSITION"],
                      (_mm87 / 1000.0).astype("f4"))
            print("EYE_ALMOND", _mn87, "sy", _ys87, "sx", _xs87)
        elif _mn87 == "rosto.olho.claude.brow":
            _p87 = acc(_mp87["attributes"]["POSITION"]).astype(np.float64)
            _mm87 = _p87 * 1000.0
            _mm87[:, 1] = 1676.5 + (_mm87[:, 1] - 1677.5) * _br87
            write_acc(_mp87["attributes"]["POSITION"],
                      (_mm87 / 1000.0).astype("f4"))
            print("EYE_ALMOND brow achata", _br87)


# FACE_SHORT (2026-12-26 noite local sobre 2a42aa0, Lucas: rosto
# horrivel/amassado, desenho alvo curto/redondo distante; fila:
# proporcao longo/estreito do conjunto). Medido pos-EYE_ALMOND:
# olho y1658, boca y1586 (72 mm), queixo y1523 (63 mm sob a
# boca) -- terco inferior longo tipo focinho contra alvo curto.
# Mecanismo conjunto, nao dose local: remap vertical coerente
# ancorado na boca y1592 (boca.fonte/lips/dentes/lingua/canal
# nao movem, selo/contato runtime intactos, largura intacta):
# acima olho/sobrancelha/nariz/blush/franja/coroa descem
# 16*tanh(dy/60), abaixo queixo/mandibula sobem
# 13*tanh(-dy/35); cabelo acompanha o mesmo remap; normais da
# pele recalculadas. Variantes: 12/10 ganho menor, 20/16
# achata/alarga, 28/22 engracado rejeitado; 16/13 vence (diff
# neutra frente 11,46% perfil 7,78% 3/4 10,98% media frente
# 16,24% funda frente 16,47% opening 0,00%).
# HF_FACE_SHORT=0 reproduz 2a42aa0 (40815369).
if E("FACE_SHORT", 1.0):
    _up88 = E("FACE_SHORT_UP_MM", 16.0)
    _dn88 = E("FACE_SHORT_DOWN_MM", 13.0)
    def _remap88(_p):
        _mm = _p * 1000.0
        _dy = _mm[:, 1] - 1592.0
        _shift = np.where(_dy >= 0, -_up88 * np.tanh(_dy / 60.0),
                          _dn88 * np.tanh(-_dy / 35.0))
        _p[:, 1] = (_mm[:, 1] + _shift) / 1000.0
        return _shift
    _face88 = ("skin.face.003", "skin.face.004", "rosto.face_nose",
               "rosto.face_nose_tip", "rosto.blush",
               "rosto.olho.claude.socket", "rosto.olho.claude.eye",
               "rosto.olho.claude.lash", "rosto.olho.claude.brow")
    for _mp88 in g["meshes"][HEAD]["primitives"]:
        _mn88 = g["materials"][_mp88["material"]].get("name", "") \
            if "material" in _mp88 else ""
        if _mn88 not in _face88:
            continue
        _p88 = acc(_mp88["attributes"]["POSITION"]).astype(np.float64)
        _sh88 = _remap88(_p88)
        write_acc(_mp88["attributes"]["POSITION"], _p88.astype("f4"))
        if _mn88 == "skin.face.003" and "indices" in _mp88:
            _idx88 = acc(_mp88["indices"]).ravel().astype(np.int64)
            _fn88 = np.cross(_p88[_idx88[1::3]] - _p88[_idx88[0::3]],
                             _p88[_idx88[2::3]] - _p88[_idx88[0::3]])
            _nn88 = np.zeros_like(_p88)
            np.add.at(_nn88, _idx88[0::3], _fn88)
            np.add.at(_nn88, _idx88[1::3], _fn88)
            np.add.at(_nn88, _idx88[2::3], _fn88)
            _ln88 = np.linalg.norm(_nn88, axis=1, keepdims=True)
            _nn88 /= np.maximum(_ln88, 1e-12)
            _on88 = acc(_mp88["attributes"]["NORMAL"]).astype(np.float64)
            _use88 = _ln88[:, 0] > 1e-9
            _on88[_use88] = _nn88[_use88]
            write_acc(_mp88["attributes"]["NORMAL"], _on88.astype("f4"))
            print("FACE_SHORT normals", int(_use88.sum()))
        print("FACE_SHORT", _mn88, "shift_mm",
              round(float(_sh88.min()), 1), round(float(_sh88.max()), 1))
    for _hm88 in (HAIRF, 9):
        for _mp88 in g["meshes"][_hm88]["primitives"]:
            _p88 = acc(_mp88["attributes"]["POSITION"]).astype(np.float64)
            if len(_p88) == 0:
                continue
            _remap88(_p88)
            write_acc(_mp88["attributes"]["POSITION"], _p88.astype("f4"))
            print("FACE_SHORT cabelo mesh", _hm88)


# CHEEK_ARC (2026-12-26 noite local sobre 46cdd5d, Lucas: rosto
# nao redondo, desenho alvo bochecha larga baixa arco convexo p/
# queixo pequeno; fila rosto redondo conjunto pos-FACE_SHORT).
# Medido pos-FACE_SHORT skin.face.003 meia-largura: bochecha
# y1620:74,5 boca y1580:60 mandibula y1560:51,7 queixo y1548:33
# -- contorno reto convergente (trapezoide), alvo e arco convexo
# com o mais largo baixo. Silhueta = malha fonte: remap
# multiplicativo em x, pico y1595 sigma40 amp0,20, zero no olho/
# testa e no fundo do queixo (ss1528-1552); centro x~0 quase nao
# desloca, boca.fonte/lips/mouth/dentes/lingua/canal nao movem
# nem recolore, selo/contato runtime intactos, massa soma sem
# sumir; blush conforma, skin.face.004 0,6x, slab lateral do
# cabelo 0,5x, normais da pele recalculadas. Variantes da base
# limpa: 0,14/1578/36 ganho menor, 0,20/1578/36 bojo baixo,
# 0,20/1595/40 vence (diff neutra frente 1,32% 3/4 1,66% media
# frente 2,83% funda frente 3,47% perfil 2,08% opening 0,00%).
# HF_CHEEK_ARC=0 reproduz 46cdd5d (4c3b9f70).
if E("CHEEK_ARC", 1.0):
    _amp89 = E("CHEEK_ARC_AMP", 0.20)
    _yc89 = E("CHEEK_ARC_YC", 1595.0)
    _sig89 = E("CHEEK_ARC_SIG", 40.0)
    def _field89(_mm):
        return _amp89 * np.exp(-((_mm[:, 1] - _yc89) / _sig89) ** 2) \
            * ss(1528.0, 1552.0, _mm[:, 1])
    for _mi89, _mesh89 in enumerate(g["meshes"]):
        for _mp89 in _mesh89["primitives"]:
            _mn89 = g["materials"][_mp89["material"]].get("name", "") \
                if "material" in _mp89 else ""
            _k89 = 0.0
            if _mi89 == HEAD and _mn89 in ("skin.face.003",
                                           "rosto.blush"):
                _k89 = 1.0
            elif _mi89 == HEAD and _mn89 == "skin.face.004":
                _k89 = 0.6
            elif _mn89 == "rosto.cabelo.mint":
                _pb89 = acc(_mp89["attributes"]["POSITION"]) * 1000.0
                if np.abs(_pb89[:, 0]).min() > 50.0 \
                        and _pb89[:, 1].max() < 1760.0:
                    _k89 = 0.5
            if not _k89:
                continue
            _p89 = acc(_mp89["attributes"]["POSITION"]).astype(np.float64)
            _mm89 = _p89 * 1000.0
            _dx89 = _mm89[:, 0] * _k89 * _field89(_mm89)
            _p89[:, 0] += _dx89 / 1000.0
            write_acc(_mp89["attributes"]["POSITION"],
                      _p89.astype("f4"))
            if _mn89 == "skin.face.003" and "indices" in _mp89:
                _idx89 = acc(_mp89["indices"]).ravel().astype(np.int64)
                _fn89 = np.cross(_p89[_idx89[1::3]] - _p89[_idx89[0::3]],
                                 _p89[_idx89[2::3]] - _p89[_idx89[0::3]])
                _nn89 = np.zeros_like(_p89)
                np.add.at(_nn89, _idx89[0::3], _fn89)
                np.add.at(_nn89, _idx89[1::3], _fn89)
                np.add.at(_nn89, _idx89[2::3], _fn89)
                _ln89 = np.linalg.norm(_nn89, axis=1, keepdims=True)
                _nn89 /= np.maximum(_ln89, 1e-12)
                _on89 = acc(_mp89["attributes"]["NORMAL"]).astype(np.float64)
                _use89 = _ln89[:, 0] > 1e-9
                _on89[_use89] = _nn89[_use89]
                write_acc(_mp89["attributes"]["NORMAL"],
                          _on89.astype("f4"))
                print("CHEEK_ARC normals", int(_use89.sum()))
            print("CHEEK_ARC", _mi89, _mn89, "k", _k89,
                  "dxmax_mm", round(float(np.abs(_dx89).max()), 1))


# PROFILE_ARC (2026-12-26 noite local sobre 95b774e, Lucas:
# perfil boca aberta bem feio, rosto placa/focinho; fila placa
# lateral bochecha perfil blow + perfil placa/focinho).
# Medido pos-CHEEK_ARC skin.face.003: parede frontal quase
# vertical z120-136 da testa (y1680-1720) a boca (y1580-1620),
# ponta do nariz z110 afundada atras da parede, lips z134 --
# focinho/placa, nariz nao existe no perfil. Superficie
# coerente do perfil na malha fonte: ponta avanca 9 mm na pele
# (gaussiana y1622 sigx13 sigy14), focinho lateral recolhe
# 14 mm (y1592 sig26, |x|14-78), bochecha lateral recolhe
# 8 mm (y1635 sig35, |x|30-82), testa inclina -7 mm
# (y1675-1780); so frontal z>60. Centro da boca intocado:
# boca.fonte/lips/mouth/dentes/lingua/canal nao movem nem
# recolore, queixo nao avanca, selo/contato runtime intactos;
# blush conforma 0,9x, normais da pele recalculadas. Variantes
# da base limpa: pA 8/8/4/4 ganho menor, pB 12/14/8/7 nariz
# pontudo, pD 9/14/8/7 vence (diff neutra perfil 1,17%
# frente 0,32% 3/4 0,68% media perfil 2,92% funda perfil
# 3,03% opening 0,00%, shaft_r 28,87 intacto).
# PROFILE_ARC=0 reproduz 95b774e (c0b6642e).
if E("PROFILE_ARC", 1.0):
    _nose90 = E("PROFILE_ARC_NOSE", 9.0)
    _muz90 = E("PROFILE_ARC_MUZZLE", 14.0)
    _chk90 = E("PROFILE_ARC_CHEEK", 8.0)
    _fore90 = E("PROFILE_ARC_FORE", 7.0)
    def _dz90(_mm):
        _ax90 = np.abs(_mm[:, 0])
        _d90 = _nose90 * np.exp(-(_mm[:, 0] / 13.0) ** 2) \
            * np.exp(-((_mm[:, 1] - 1622.0) / 14.0) ** 2)
        _d90 -= _muz90 * ss(14.0, 34.0, _ax90) \
            * (1 - ss(58.0, 78.0, _ax90)) \
            * np.exp(-((_mm[:, 1] - 1592.0) / 26.0) ** 2)
        _d90 -= _chk90 * ss(30.0, 50.0, _ax90) \
            * (1 - ss(65.0, 82.0, _ax90)) \
            * np.exp(-((_mm[:, 1] - 1635.0) / 35.0) ** 2)
        _d90 -= _fore90 * ss(1675.0, 1710.0, _mm[:, 1]) \
            * (1 - ss(1745.0, 1780.0, _mm[:, 1])) \
            * (1 - ss(45.0, 65.0, _ax90))
        return _d90 * ss(60.0, 95.0, _mm[:, 2])
    for _mi90, _mesh90 in enumerate(g["meshes"]):
        for _mp90 in _mesh90["primitives"]:
            _mn90 = g["materials"][_mp90["material"]].get("name", "") \
                if "material" in _mp90 else ""
            _k90 = 0.0
            if _mi90 == HEAD and _mn90 == "skin.face.003":
                _k90 = 1.0
            elif _mi90 == HEAD and _mn90 == "rosto.blush":
                _k90 = 0.9
            if not _k90:
                continue
            _p90 = acc(_mp90["attributes"]["POSITION"]).astype(np.float64)
            _d90 = _dz90(_p90 * 1000.0) * _k90
            _p90[:, 2] += _d90 / 1000.0
            write_acc(_mp90["attributes"]["POSITION"],
                      _p90.astype("f4"))
            if _mn90 == "skin.face.003" and "indices" in _mp90:
                _idx90 = acc(_mp90["indices"]).ravel().astype(np.int64)
                _fn90 = np.cross(_p90[_idx90[1::3]] - _p90[_idx90[0::3]],
                                 _p90[_idx90[2::3]] - _p90[_idx90[0::3]])
                _nn90 = np.zeros_like(_p90)
                np.add.at(_nn90, _idx90[0::3], _fn90)
                np.add.at(_nn90, _idx90[1::3], _fn90)
                np.add.at(_nn90, _idx90[2::3], _fn90)
                _ln90 = np.linalg.norm(_nn90, axis=1, keepdims=True)
                _nn90 /= np.maximum(_ln90, 1e-12)
                _on90 = acc(_mp90["attributes"]["NORMAL"]).astype(np.float64)
                _use90 = _ln90[:, 0] > 1e-9
                _on90[_use90] = _nn90[_use90]
                write_acc(_mp90["attributes"]["NORMAL"],
                          _on90.astype("f4"))
                print("PROFILE_ARC normals", int(_use90.sum()))
            print("PROFILE_ARC", _mi90, _mn90, "k", _k90,
                  "dzmin_mm", round(float(_d90.min()), 1),
                  "dzmax_mm", round(float(_d90.max()), 1))



# JAW_MASS (2026-12-26 noite local sobre 3c2538b, Lucas: rosto
# amassado/nao redondo, desenho alvo distante). Medido
# skin.face.003: xmax y1620=82 (bochecha) vs y1580=70
# (mandibula) vs y1560=49 -- terco baixo estreito = rosto
# longo. Massa lateral soma (nunca taper): dx gaussiano
# y1598 sig34, rampa |x|25-55, cai 78-95, so frontal z>-20,
# centro da boca |x|<25 intocado (boca.fonte/lips/queixo nao
# movem, selo runtime intacto), blush conforma 0,85, normais
# da pele recalculadas. Variantes base limpa: 8 menor, 20
# hamster, 14 vence (diff neutra frente 1,40% 3/4 1,99%
# perfil 0,22% media frente 3,44% funda frente 3,67%
# opening 0,00%, shaft_r 28,87). Teto da rodada: laplaciano
# dobra bunda vA-vE piora linha tras. HF_JAW_MASS=0 reproduz
# 3c2538b (354ef56e).
if E("JAW_MASS", 1.0):
    _amp91 = E("JAW_MASS_MM", 14.0)
    for _mp91 in g["meshes"][HEAD]["primitives"]:
        _mn91 = g["materials"][_mp91["material"]].get("name", "") \
            if "material" in _mp91 else ""
        _k91 = 1.0 if _mn91 == "skin.face.003" else (
            0.85 if _mn91 == "rosto.blush" else 0.0)
        if not _k91:
            continue
        _p91 = acc(_mp91["attributes"]["POSITION"]).astype(np.float64)
        _mm91 = _p91 * 1000.0
        _ax91 = np.abs(_mm91[:, 0])
        _w91 = (ss(25.0, 55.0, _ax91) * (1 - ss(78.0, 95.0, _ax91))
                * np.exp(-0.5 * ((_mm91[:, 1] - 1598.0) / 34.0) ** 2)
                * ss(-20.0, 40.0, _mm91[:, 2]))
        _dx91 = np.sign(_mm91[:, 0]) * _amp91 * _w91 * _k91
        _p91[:, 0] += _dx91 / 1000.0
        write_acc(_mp91["attributes"]["POSITION"], _p91.astype("f4"))
        if _mn91 == "skin.face.003" and "indices" in _mp91:
            _idx91 = acc(_mp91["indices"]).ravel().astype(np.int64)
            _tr91 = _idx91.reshape(-1, 3)
            _fn91 = np.cross(_p91[_tr91[:, 1]] - _p91[_tr91[:, 0]],
                             _p91[_tr91[:, 2]] - _p91[_tr91[:, 0]])
            _nn91 = np.zeros_like(_p91)
            for _kk91 in range(3):
                np.add.at(_nn91, _tr91[:, _kk91], _fn91)
            _ln91 = np.linalg.norm(_nn91, axis=1, keepdims=True)
            _nn91 /= np.maximum(_ln91, 1e-12)
            _on91 = acc(_mp91["attributes"]["NORMAL"]).astype(np.float64)
            _use91 = _ln91[:, 0] > 1e-9
            _on91[_use91] = _nn91[_use91]
            write_acc(_mp91["attributes"]["NORMAL"], _on91.astype("f4"))
        print("JAW_MASS", _mn91, "dxmax_mm",
              round(float(np.abs(_dx91).max()), 1),
              "moved", int((np.abs(_dx91) > 1).sum()))


# FACE_OVAL3 (2026-12-26 noite local sobre c657d19, Lucas: rosto
# nao redondo/amassado, desenho alvo distante). Medido
# skin.face.003: xmax y1600-1620=93 (bochecha) vs y1680=64
# (tempora) vs y1560=56 (mandibula baixa) -- trapezio: topo e
# base estreitos, meio largo. Massa lateral soma nos dois
# extremos (nunca taper, centro boca/queixo/olho intocados,
# boca.fonte nao move): tempora dx gaussiano y1695 sig42
# rampa |x|30-55 cai 85-108 frontal z>-10; mandibula baixa
# y1568 sig30 rampa |x|20-45 cai 68-92 frontal z>-20; blush
# conforma 0,85, sobrancelha 0,6, normais da pele
# recalculadas. Variantes base limpa: so tempora 16 (vE) e
# so mandibula 12 (vF) ganham menos; os dois a 14 (vG) vence
# (diff neutra frente 2,22% 3/4 2,47% perfil 0,49% media
# frente 5,70% funda frente 6,22% perfil 2,49% opening
# 0,00%, shaft_r 28,87). Tetos da rodada: normais de morph
# (cabeca sutil, corpo piora placa coxa) e regularizar campo
# dos morphs da bochecha (vC/vD: placa segue, vinco preto
# novo). HF_FACE_OVAL3=0 reproduz c657d19 (71972ade).
if E("FACE_OVAL3", 1.0):
    _amp92 = E("FACE_OVAL3_MM", 14.0)
    for _mp92 in g["meshes"][HEAD]["primitives"]:
        _mn92 = g["materials"][_mp92["material"]].get("name", "") \
            if "material" in _mp92 else ""
        _k92 = {"skin.face.003": 1.0, "rosto.blush": 0.85,
                "rosto.olho.claude.brow": 0.6}.get(_mn92, 0.0)
        if not _k92:
            continue
        _p92 = acc(_mp92["attributes"]["POSITION"]).astype(np.float64)
        _mm92 = _p92 * 1000.0
        _ax92 = np.abs(_mm92[:, 0])
        _w92 = np.maximum(
            ss(30.0, 55.0, _ax92) * (1 - ss(85.0, 108.0, _ax92))
            * np.exp(-0.5 * ((_mm92[:, 1] - 1695.0) / 42.0) ** 2)
            * ss(-10.0, 50.0, _mm92[:, 2]),
            ss(20.0, 45.0, _ax92) * (1 - ss(68.0, 92.0, _ax92))
            * np.exp(-0.5 * ((_mm92[:, 1] - 1568.0) / 30.0) ** 2)
            * ss(-20.0, 40.0, _mm92[:, 2]))
        _dx92 = np.sign(_mm92[:, 0]) * _amp92 * _w92 * _k92
        _p92[:, 0] += _dx92 / 1000.0
        write_acc(_mp92["attributes"]["POSITION"], _p92.astype("f4"))
        if _mn92 == "skin.face.003" and "indices" in _mp92:
            _idx92 = acc(_mp92["indices"]).ravel().astype(np.int64)
            _tr92 = _idx92.reshape(-1, 3)
            _fn92 = np.cross(_p92[_tr92[:, 1]] - _p92[_tr92[:, 0]],
                             _p92[_tr92[:, 2]] - _p92[_tr92[:, 0]])
            _nn92 = np.zeros_like(_p92)
            for _kk92 in range(3):
                np.add.at(_nn92, _tr92[:, _kk92], _fn92)
            _ln92 = np.linalg.norm(_nn92, axis=1, keepdims=True)
            _nn92 /= np.maximum(_ln92, 1e-12)
            _on92 = acc(_mp92["attributes"]["NORMAL"]).astype(np.float64)
            _use92 = _ln92[:, 0] > 1e-9
            _on92[_use92] = _nn92[_use92]
            write_acc(_mp92["attributes"]["NORMAL"], _on92.astype("f4"))
        print("FACE_OVAL3", _mn92, "dxmax_mm",
              round(float(np.abs(_dx92).max()), 1),
              "moved", int((np.abs(_dx92) > 1).sum()))


# FACE_COHERENT (2026-12-26 noite local sobre b7369c7, Lucas:
# rosto amassado/placa perfil blow). Causa medida: skin.face.003
# nao e uma superficie -- 77 componentes, cascas sobrepostas
# (principal 11152, placa frontal 1149 x+-64 y1588-1698 z88-145
# sobre buraco da principal, bochechas laterais 459/451, banda
# boca 319, banda baixa 216); cada casca deforma com pesos/morph
# proprios e a costura le placa amassada. Sondas: COL_FACE=0 e
# COL_FWD/BULGE/PAPADA=0 quase identicas (placa nao e campo
# runtime), blush oculto diff 0,01%, normais autoradas = geometricas
# (0,1 grau), pesos por adjacencia 60it regressao (fenda branca),
# focinho -18mm sutil. Mecanismo: superficie coerente espacial --
# harmonizar pesos de skinning + deltas de morph (gaussiana
# espacial r14 sig7, banda y1552-1666 frontal, boca protegida) e
# posicao (r22 sig11, boca/nariz protegidos, move max 10,9mm media
# banda 3,6mm) atravessando cascas; normais recalculadas;
# boca.fonte nao move nem recolore, contato segue runtime.
# vK sig8 ganha, vL sig11 vence (diff base: neutra frente 1,12%
# media perfil 2,61% media frente 3,48% funda frente 4,34%
# opening 0,00%, shaft_r 28,87). HF_FACE_COHERENT=0 reproduz
# b7369c7 (f4939993).
if E("FACE_COHERENT", 1.0):
    _mp93 = g["meshes"][HEAD]["primitives"][0]
    assert g["materials"][_mp93["material"]].get("name") == "skin.face.003"
    _p93 = acc(_mp93["attributes"]["POSITION"]).astype(np.float64)
    _mm93 = _p93 * 1000.0
    _mouth93 = np.exp(-((_mm93[:, 0] / 26.0) ** 2
                        + ((_mm93[:, 1] - 1592.0) / 20.0) ** 2))
    _mask93 = (ss(1552.0, 1572.0, _mm93[:, 1])
               * (1 - ss(1642.0, 1666.0, _mm93[:, 1]))
               * (1 - np.clip(_mouth93 * 1.4, 0, 1))
               * ss(20.0, 55.0, _mm93[:, 2]))
    _mouth93b = np.exp(-((_mm93[:, 0] / 30.0) ** 2
                         + ((_mm93[:, 1] - 1592.0) / 24.0) ** 2))
    _nose93 = np.exp(-((_mm93[:, 0] / 16.0) ** 2
                       + ((_mm93[:, 1] - 1626.0) / 18.0) ** 2))
    _mask93p = (ss(1550.0, 1570.0, _mm93[:, 1])
                * (1 - ss(1640.0, 1664.0, _mm93[:, 1]))
                * (1 - np.clip(_mouth93b * 1.5, 0, 1))
                * (1 - np.clip(_nose93 * 0.5, 0, 1))
                * ss(15.0, 50.0, _mm93[:, 2]))
    _sel93 = np.where((_mask93 > 0.01) | (_mask93p > 0.01))[0]
    _nbr93 = {}
    for _s93 in range(0, len(_sel93), 512):
        _chunk93 = _sel93[_s93:_s93 + 512]
        _d93 = np.linalg.norm(
            _mm93[_chunk93][:, None, :] - _mm93[None, :, :], axis=2)
        for _r93, _i93 in enumerate(_chunk93):
            _nb93 = np.where(_d93[_r93] <= 22.0)[0]
            _nbr93[int(_i93)] = (_nb93, _d93[_r93][_nb93])

    def _smooth93(_F93, _mask93x, _rad93, _sig93):
        _out93 = _F93.copy()
        for _i93 in _sel93:
            if _mask93x[_i93] <= 0.01:
                continue
            _nb93, _dd93 = _nbr93[int(_i93)]
            _keep93 = _dd93 <= _rad93
            _nb93, _dd93 = _nb93[_keep93], _dd93[_keep93]
            _w93 = np.exp(-0.5 * (_dd93 / _sig93) ** 2)
            _w93 /= _w93.sum()
            _out93[_i93] = _w93 @ _F93[_nb93]
        return _F93 * (1 - _mask93x[:, None]) + _out93 * _mask93x[:, None]

    _J93 = acc(_mp93["attributes"]["JOINTS_0"]).astype(int)
    _W93 = acc(_mp93["attributes"]["WEIGHTS_0"]).astype(np.float64)
    _bones93 = sorted(set(_J93.ravel().tolist()))
    _bidx93 = {b: i for i, b in enumerate(_bones93)}
    _F93 = np.zeros((len(_p93), len(_bones93)))
    for _k93 in range(4):
        _F93[np.arange(len(_p93)),
             [_bidx93[j] for j in _J93[:, _k93]]] += _W93[:, _k93]
    _F93 = _smooth93(_F93, _mask93, 14.0, 7.0)
    _F93 = np.maximum(_F93, 0)
    _F93 /= _F93.sum(1, keepdims=True)
    _top93 = np.argsort(-_F93, axis=1)[:, :4]
    _Jn93 = np.array(_bones93)[_top93]
    _Wn93 = np.take_along_axis(_F93, _top93, 1)
    _Wn93 /= _Wn93.sum(1, keepdims=True)
    write_acc(_mp93["attributes"]["JOINTS_0"], _Jn93.astype("u2"))
    write_acc(_mp93["attributes"]["WEIGHTS_0"], _Wn93.astype("f4"))
    for _t93 in _mp93["targets"]:
        _D93 = acc(_t93["POSITION"]).astype(np.float64) * 1000.0
        if np.abs(_D93).max() < 0.01:
            continue
        _D93 = _smooth93(_D93, _mask93, 14.0, 7.0)
        write_acc(_t93["POSITION"], (_D93 / 1000.0).astype("f4"))
    _new93 = _smooth93(_mm93, _mask93p, 22.0, 11.0)
    print("FACE_COHERENT pos move max_mm",
          round(float(np.linalg.norm(_new93 - _mm93, axis=1).max()), 1),
          "mask", int((_mask93 > 0.5).sum()))
    _p93 = _new93 / 1000.0
    write_acc(_mp93["attributes"]["POSITION"], _p93.astype("f4"))
    _idx93 = acc(_mp93["indices"]).ravel().astype(np.int64)
    _tr93 = _idx93.reshape(-1, 3)
    _fn93 = np.cross(_p93[_tr93[:, 1]] - _p93[_tr93[:, 0]],
                     _p93[_tr93[:, 2]] - _p93[_tr93[:, 0]])
    _nn93 = np.zeros_like(_p93)
    for _kk93 in range(3):
        np.add.at(_nn93, _tr93[:, _kk93], _fn93)
    _ln93 = np.linalg.norm(_nn93, axis=1, keepdims=True)
    _nn93 /= np.maximum(_ln93, 1e-12)
    _on93 = acc(_mp93["attributes"]["NORMAL"]).astype(np.float64)
    _use93 = _ln93[:, 0] > 1e-9
    _on93[_use93] = _nn93[_use93]
    write_acc(_mp93["attributes"]["NORMAL"], _on93.astype("f4"))





# FACE_COHERENT2 (2026-12-26 noite local sobre 423b228): estende a
# coerencia espacial as cascas laterais (|x|>50, z<72, y1500-1676,
# 2880 verts) e banda baixa/queixo (y1478-1572, 78 verts) fora da
# banda frontal do FACE_COHERENT -- placa facetada do perfil blow
# menor mas presente. Pesos+morph r14 sig7, posicao r28 sig14,
# boca/nariz protegidos, move max 13,1mm media banda 4,8mm.
# vB r22 sig11 sutil, vD vence (diff base: media perfil 2,12%
# funda perfil 1,99% neutra 3/4 0,57% opening 0,00%).
# HF_FACE_COHERENT2=0 reproduz 423b228 (143ad51c).
if E("FACE_COHERENT2", 1.0):
    _mp94 = g["meshes"][HEAD]["primitives"][0]
    assert g["materials"][_mp94["material"]].get("name") == "skin.face.003"
    _p94 = acc(_mp94["attributes"]["POSITION"]).astype(np.float64)
    _mm94 = _p94 * 1000.0
    _mouth94 = np.exp(-((_mm94[:, 0] / 30.0) ** 2
                        + ((_mm94[:, 1] - 1592.0) / 24.0) ** 2))
    _nose94 = np.exp(-((_mm94[:, 0] / 16.0) ** 2
                       + ((_mm94[:, 1] - 1626.0) / 18.0) ** 2))
    _prot94 = ((1 - np.clip(_mouth94 * 1.5, 0, 1))
               * (1 - np.clip(_nose94 * 0.5, 0, 1)))
    _low94 = (ss(1478.0, 1502.0, _mm94[:, 1])
              * (1 - ss(1548.0, 1572.0, _mm94[:, 1]))
              * ss(-30.0, 15.0, _mm94[:, 2]) * _prot94)
    _lat94 = (ss(50.0, 66.0, np.abs(_mm94[:, 0]))
              * (1 - ss(48.0, 72.0, _mm94[:, 2]))
              * ss(1500.0, 1524.0, _mm94[:, 1])
              * (1 - ss(1652.0, 1676.0, _mm94[:, 1])) * _prot94)
    _mask94 = np.maximum(_low94, _lat94)
    _sel94 = np.where(_mask94 > 0.01)[0]
    _nbr94 = {}
    for _s94 in range(0, len(_sel94), 512):
        _chunk94 = _sel94[_s94:_s94 + 512]
        _d94 = np.linalg.norm(
            _mm94[_chunk94][:, None, :] - _mm94[None, :, :], axis=2)
        for _r94, _i94 in enumerate(_chunk94):
            _nb94 = np.where(_d94[_r94] <= 28.0)[0]
            _nbr94[int(_i94)] = (_nb94, _d94[_r94][_nb94])

    def _smooth94(_F94, _rad94, _sig94):
        _out94 = _F94.copy()
        for _i94 in _sel94:
            _nb94, _dd94 = _nbr94[int(_i94)]
            _keep94 = _dd94 <= _rad94
            _nb94, _dd94 = _nb94[_keep94], _dd94[_keep94]
            _w94 = np.exp(-0.5 * (_dd94 / _sig94) ** 2)
            _w94 /= _w94.sum()
            _out94[_i94] = _w94 @ _F94[_nb94]
        return _F94 * (1 - _mask94[:, None]) + _out94 * _mask94[:, None]

    _J94 = acc(_mp94["attributes"]["JOINTS_0"]).astype(int)
    _W94 = acc(_mp94["attributes"]["WEIGHTS_0"]).astype(np.float64)
    _bones94 = sorted(set(_J94.ravel().tolist()))
    _bidx94 = {b: i for i, b in enumerate(_bones94)}
    _F94 = np.zeros((len(_p94), len(_bones94)))
    for _k94 in range(4):
        _F94[np.arange(len(_p94)),
             [_bidx94[j] for j in _J94[:, _k94]]] += _W94[:, _k94]
    _F94 = _smooth94(_F94, 14.0, 7.0)
    _F94 = np.maximum(_F94, 0)
    _F94 /= _F94.sum(1, keepdims=True)
    _top94 = np.argsort(-_F94, axis=1)[:, :4]
    _Jn94 = np.array(_bones94)[_top94]
    _Wn94 = np.take_along_axis(_F94, _top94, 1)
    _Wn94 /= _Wn94.sum(1, keepdims=True)
    write_acc(_mp94["attributes"]["JOINTS_0"], _Jn94.astype("u2"))
    write_acc(_mp94["attributes"]["WEIGHTS_0"], _Wn94.astype("f4"))
    for _t94 in _mp94["targets"]:
        _D94 = acc(_t94["POSITION"]).astype(np.float64) * 1000.0
        if np.abs(_D94).max() < 0.01:
            continue
        _D94 = _smooth94(_D94, 14.0, 7.0)
        write_acc(_t94["POSITION"], (_D94 / 1000.0).astype("f4"))
    _new94 = _smooth94(_mm94, 28.0, 14.0)
    print("FACE_COHERENT2 pos move max_mm",
          round(float(np.linalg.norm(_new94 - _mm94, axis=1).max()), 1),
          "mask", int((_mask94 > 0.5).sum()))
    _p94 = _new94 / 1000.0
    write_acc(_mp94["attributes"]["POSITION"], _p94.astype("f4"))
    _idx94 = acc(_mp94["indices"]).ravel().astype(np.int64)
    _tr94 = _idx94.reshape(-1, 3)
    _fn94 = np.cross(_p94[_tr94[:, 1]] - _p94[_tr94[:, 0]],
                     _p94[_tr94[:, 2]] - _p94[_tr94[:, 0]])
    _nn94 = np.zeros_like(_p94)
    for _kk94 in range(3):
        np.add.at(_nn94, _tr94[:, _kk94], _fn94)
    _ln94 = np.linalg.norm(_nn94, axis=1, keepdims=True)
    _nn94 /= np.maximum(_ln94, 1e-12)
    _on94 = acc(_mp94["attributes"]["NORMAL"]).astype(np.float64)
    _use94 = _ln94[:, 0] > 1e-9
    _on94[_use94] = _nn94[_use94]
    write_acc(_mp94["attributes"]["NORMAL"], _on94.astype("f4"))


# FACE_SLIM (2026-12-26, julgamento de Lucas sobre 712d981:
# "quase la redondinha muito bochechuda" + "testa larga tambem"):
# massas laterais da noite passaram do ponto. Campo oval unico
# testa/temporas+bochecha (banda y1528-1760, lateral |x|>34,
# pico 14 mm em |x|>=78, xmax 88,0->74,0) + trim frontal da
# bochecha 0,35x; centro boca/nariz/olho/queixo parados, oval
# convexo continuo preservado (nao taper esqueletico). vS3
# 20 mm perde o redondo (estreito/longo, olho na borda) --
# rejeitada; vS2 14 mm vence (neutra frente diff 2,35%, 3/4
# 2,26%, funda frente 5,7% com clip da peca). Normais
# recalculadas; boca.fonte nao move nem recolore.
# HF_FACE_SLIM=0 reproduz 712d981 (1ce85412).
if E("FACE_SLIM", 1.0):
    _mp95 = g["meshes"][HEAD]["primitives"][0]
    assert g["materials"][_mp95["material"]].get("name") == "skin.face.003"
    _p95 = acc(_mp95["attributes"]["POSITION"]).astype(np.float64)
    _mm95 = _p95 * 1000.0
    _ax95 = np.abs(_mm95[:, 0])
    _band95 = (ss(1528.0, 1560.0, _mm95[:, 1])
               * (1 - ss(1728.0, 1760.0, _mm95[:, 1])))
    _lat95 = ss(34.0, 78.0, _ax95)
    _new95 = _mm95.copy()
    _new95[:, 0] -= np.sign(_mm95[:, 0]) * 14.0 * _band95 * _lat95 ** 1.5
    _cheek95 = (ss(1545.0, 1585.0, _mm95[:, 1])
                * (1 - ss(1635.0, 1675.0, _mm95[:, 1])))
    _new95[:, 2] -= 14.0 * 0.35 * _cheek95 * _lat95 * ss(30.0, 70.0, _mm95[:, 2])
    print("FACE_SLIM move max_mm",
          round(float(np.linalg.norm(_new95 - _mm95, axis=1).max()), 1),
          "xmax", round(float(_ax95.max()), 1),
          "->", round(float(np.abs(_new95[:, 0]).max()), 1))
    _p95 = _new95 / 1000.0
    write_acc(_mp95["attributes"]["POSITION"], _p95.astype("f4"))
    _idx95 = acc(_mp95["indices"]).ravel().astype(np.int64)
    _tr95 = _idx95.reshape(-1, 3)
    _fn95 = np.cross(_p95[_tr95[:, 1]] - _p95[_tr95[:, 0]],
                     _p95[_tr95[:, 2]] - _p95[_tr95[:, 0]])
    _nn95 = np.zeros_like(_p95)
    for _kk95 in range(3):
        np.add.at(_nn95, _tr95[:, _kk95], _fn95)
    _ln95 = np.linalg.norm(_nn95, axis=1, keepdims=True)
    _nn95 /= np.maximum(_ln95, 1e-12)
    _on95 = acc(_mp95["attributes"]["NORMAL"]).astype(np.float64)
    _use95 = _ln95[:, 0] > 1e-9
    _on95[_use95] = _nn95[_use95]
    write_acc(_mp95["attributes"]["NORMAL"], _on95.astype("f4"))


# CHIN_PRESENCE + MOUTH_NARROW + FACE_SLIM2 (2026-12-26,
# julgamento de Lucas sobre 96ed9a1: "sem queixo melhorar boca
# bochechuda testa larga redondinha"): fonte media queixo so
# 37 mm abaixo da boca e 18 mm recuado dos labios (soma
# CHIN_ARC/FACE_SHORT/JAW_OVAL/FACE_SLIM). Campo terco baixo
# desce 18 mm centro/frente, ponta +7 mm z (teto 120,8 <
# labios 134: queixo nao avanca na peca), arco mandibula
# alarga 5 mm; skin.face.003+.004 juntas. Boca repouso slab
# era forma base da boca.fonte (sonda esconder; neutra
# boca_abre=0): estreita x0,78 centro/z intactos (mira/selo;
# x0,65 shaft_r 28,87->32,07 rejeitada, x0,78 shaft_r 28,47).
# Slim calibracao +3 mm (total ~17, teto 20 perde redondo).
# HF_CHIN_PRESENCE=0 HF_MOUTH_NARROW=0 HF_FACE_SLIM2=0
# reproduz 96ed9a1 (21fb0a9e).
def _recompute_normals96(_mp):
    _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
    _tr = acc(_mp["indices"]).ravel().astype(np.int64).reshape(-1, 3)
    _fn = np.cross(_p[_tr[:, 1]] - _p[_tr[:, 0]],
                   _p[_tr[:, 2]] - _p[_tr[:, 0]])
    _nn = np.zeros_like(_p)
    for _k in range(3):
        np.add.at(_nn, _tr[:, _k], _fn)
    _ln = np.linalg.norm(_nn, axis=1, keepdims=True)
    _nn /= np.maximum(_ln, 1e-12)
    _on = acc(_mp["attributes"]["NORMAL"]).astype(np.float64)
    _use = _ln[:, 0] > 1e-9
    _on[_use] = _nn[_use]
    write_acc(_mp["attributes"]["NORMAL"], _on.astype("f4"))
if E("CHIN_PRESENCE", 1.0):
    for _mp96 in g["meshes"][HEAD]["primitives"]:
        _mn96 = g["materials"][_mp96["material"]].get("name", "") \
            if "material" in _mp96 else ""
        if _mn96 not in ("skin.face.003", "skin.face.004"):
            continue
        _mm96 = acc(_mp96["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _ax96 = np.abs(_mm96[:, 0])
        _low96 = 1 - ss(1562.0, 1596.0, _mm96[:, 1])
        _front96 = ss(-10.0, 55.0, _mm96[:, 2])
        _cen96 = 1 - ss(26.0, 62.0, _ax96)
        _new96 = _mm96.copy()
        _new96[:, 1] -= 18.0 * _low96 ** 1.3 * _front96 \
            * (0.35 + 0.65 * _cen96)
        _new96[:, 2] += 7.0 * _low96 ** 1.5 * _cen96 \
            * ss(70.0, 110.0, _mm96[:, 2])
        _jaw96 = (ss(18.0, 42.0, _ax96)
                  * (1 - ss(52.0, 72.0, _ax96))
                  * (1 - ss(1570.0, 1605.0, _mm96[:, 1]))
                  * ss(1520.0, 1555.0, _mm96[:, 1]) * _front96)
        _new96[:, 0] += np.sign(_mm96[:, 0]) * 5.0 * _jaw96
        print("CHIN_PRESENCE", _mn96, "ymin",
              round(float(_mm96[:, 1].min()), 1), "->",
              round(float(_new96[:, 1].min()), 1))
        write_acc(_mp96["attributes"]["POSITION"],
                  (_new96 / 1000.0).astype("f4"))
        _recompute_normals96(_mp96)
if E("MOUTH_NARROW", 1.0):
    for _mesh96 in g["meshes"]:
        if _mesh96.get("name") != "boca.fonte":
            continue
        for _mp96 in _mesh96["primitives"]:
            _mm96 = acc(_mp96["attributes"]["POSITION"]).astype(
                np.float64) * 1000.0
            _mm96[:, 0] *= 0.78
            write_acc(_mp96["attributes"]["POSITION"],
                      (_mm96 / 1000.0).astype("f4"))
            for _t96 in _mp96.get("targets", []):
                _d96 = acc(_t96["POSITION"]).astype(np.float64)
                _d96[:, 0] *= 0.78
                write_acc(_t96["POSITION"], _d96.astype("f4"))
    print("MOUTH_NARROW x0.78 centro/z intactos")
if E("FACE_SLIM2", 1.0):
    _mp96 = g["meshes"][HEAD]["primitives"][0]
    assert g["materials"][_mp96["material"]].get(
        "name") == "skin.face.003"
    _mm96 = acc(_mp96["attributes"]["POSITION"]).astype(
        np.float64) * 1000.0
    _ax96 = np.abs(_mm96[:, 0])
    _band96 = (ss(1528.0, 1560.0, _mm96[:, 1])
               * (1 - ss(1728.0, 1760.0, _mm96[:, 1])))
    _lat96 = ss(34.0, 78.0, _ax96)
    _new96 = _mm96.copy()
    _new96[:, 0] -= np.sign(_mm96[:, 0]) * 3.0 * _band96 \
        * _lat96 ** 1.5
    _cheek96 = (ss(1545.0, 1585.0, _mm96[:, 1])
                * (1 - ss(1635.0, 1675.0, _mm96[:, 1])))
    _new96[:, 2] -= 3.0 * 0.35 * _cheek96 * _lat96 \
        * ss(30.0, 70.0, _mm96[:, 2])
    print("FACE_SLIM2 +3mm xmax", round(float(_ax96.max()), 1),
          "->", round(float(np.abs(_new96[:, 0]).max()), 1))
    write_acc(_mp96["attributes"]["POSITION"],
              (_new96 / 1000.0).astype("f4"))
    _recompute_normals96(_mp96)


# CALIBRA_CONJUNTO (2026-12-26, julgamento de Lucas sobre
# 43dcdd0: "quase la redondinha muito bochechuda/testa larga
# reduzir sem perder redondo; sem queixo melhorar boca"):
# slim3 diferenciado (testa 5 mm banda alta, bochecha 4 mm
# banda media, trim frontal 0,3x; total ~20-21 mm com queixo
# presente a proporcao segura o redondo que o slim unico de
# 20 mm perdia; dose forte testa7/bochecha6/queixo11/boca
# x0,88 alonga e perde o redondinho -- teto), queixo2 desce
# +8 mm e ponta +3 mm z (teto
# ~123,8 < labios 134), boca x0,90 sobre o x0,78 (total
# ~0,70; centro/z intactos). Doses por env p/ variante:
# HF_SLIM3_TESTA_MM/HF_SLIM3_BOCHECHA_MM/HF_CHIN2_MM/
# HF_MOUTH2_X. HF_FACE_SLIM3=0 HF_CHIN2=0 HF_MOUTH_NARROW2=0
# reproduz 43dcdd0 (404dce21).
if E("FACE_SLIM3", 1.0):
    _mp97 = g["meshes"][HEAD]["primitives"][0]
    assert g["materials"][_mp97["material"]].get(
        "name") == "skin.face.003"
    _mm97 = acc(_mp97["attributes"]["POSITION"]).astype(
        np.float64) * 1000.0
    _ax97 = np.abs(_mm97[:, 0])
    _lat97 = ss(30.0, 72.0, _ax97) ** 1.5
    _testa97 = (ss(1635.0, 1675.0, _mm97[:, 1])
                * (1 - ss(1728.0, 1760.0, _mm97[:, 1])))
    _boch97 = (ss(1535.0, 1575.0, _mm97[:, 1])
               * (1 - ss(1620.0, 1660.0, _mm97[:, 1])))
    _dose_t97 = E("SLIM3_TESTA_MM", 5.0)
    _dose_b97 = E("SLIM3_BOCHECHA_MM", 4.0)
    _new97 = _mm97.copy()
    _new97[:, 0] -= np.sign(_mm97[:, 0]) * _lat97 * (
        _dose_t97 * _testa97 + _dose_b97 * _boch97)
    _new97[:, 2] -= _dose_b97 * 0.3 * _boch97 * _lat97 \
        * ss(30.0, 70.0, _mm97[:, 2])
    print("FACE_SLIM3 testa", _dose_t97, "bochecha", _dose_b97,
          "xmax", round(float(_ax97.max()), 1), "->",
          round(float(np.abs(_new97[:, 0]).max()), 1))
    write_acc(_mp97["attributes"]["POSITION"],
              (_new97 / 1000.0).astype("f4"))
    _recompute_normals96(_mp97)
if E("CHIN2", 1.0):
    _dose_c97 = E("CHIN2_MM", 8.0)
    for _mp97 in g["meshes"][HEAD]["primitives"]:
        _mn97 = g["materials"][_mp97["material"]].get("name", "") \
            if "material" in _mp97 else ""
        if _mn97 not in ("skin.face.003", "skin.face.004"):
            continue
        _mm97 = acc(_mp97["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _ax97 = np.abs(_mm97[:, 0])
        _low97 = 1 - ss(1550.0, 1588.0, _mm97[:, 1])
        _front97 = ss(-10.0, 55.0, _mm97[:, 2])
        _cen97 = 1 - ss(24.0, 58.0, _ax97)
        _new97 = _mm97.copy()
        _new97[:, 1] -= _dose_c97 * _low97 ** 1.3 * _front97 \
            * (0.35 + 0.65 * _cen97)
        _new97[:, 2] += 3.0 * _low97 ** 1.5 * _cen97 \
            * ss(70.0, 110.0, _mm97[:, 2])
        _jaw97 = (ss(16.0, 38.0, _ax97)
                  * (1 - ss(48.0, 68.0, _ax97))
                  * (1 - ss(1560.0, 1595.0, _mm97[:, 1]))
                  * ss(1510.0, 1545.0, _mm97[:, 1]) * _front97)
        _new97[:, 0] += np.sign(_mm97[:, 0]) * 2.0 * _jaw97
        print("CHIN2", _mn97, "dose", _dose_c97, "ymin",
              round(float(_mm97[:, 1].min()), 1), "->",
              round(float(_new97[:, 1].min()), 1))
        write_acc(_mp97["attributes"]["POSITION"],
                  (_new97 / 1000.0).astype("f4"))
        _recompute_normals96(_mp97)
if E("MOUTH_NARROW2", 1.0):
    _fx97 = E("MOUTH2_X", 0.90)
    for _mesh97 in g["meshes"]:
        if _mesh97.get("name") != "boca.fonte":
            continue
        for _mp97 in _mesh97["primitives"]:
            _mm97 = acc(_mp97["attributes"]["POSITION"]).astype(
                np.float64) * 1000.0
            _mm97[:, 0] *= _fx97
            write_acc(_mp97["attributes"]["POSITION"],
                      (_mm97 / 1000.0).astype("f4"))
            for _t97 in _mp97.get("targets", []):
                _d97 = acc(_t97["POSITION"]).astype(np.float64)
                _d97[:, 0] *= _fx97
                write_acc(_t97["POSITION"], _d97.astype("f4"))
    print("MOUTH_NARROW2 x", _fx97, "centro/z intactos")


# FAIXA_ZONA (2026-12-26, residual faixa palida/rugas boca-queixo):
# medido na fonte 9346fb5: fileiras densas da boca y1585-1595
# esticam ate |x|45 com COLOR_0 rosa (g~0,52-0,71) e crista z
# (+~10 mm sobre y1560 em x25-35), contra queixo palido g~0,89
# abaixo e bochecha g~0,80 acima -- faixa/rugas horizontais ate a
# bochecha (bigode), placa palida no queixo. Superficie coerente,
# nao dose: fora dos labios (|x|>18) a crista recua em gaussiano
# y1588 (oco suave ao lado da boca, centro/labios/mira intactos)
# e a cor da zona vira campo de pele suave em y (rosa da fileira
# some, queixo aquece), blush oval acima preservado (y>1612 fora).
# Contato/morphs relativos intactos. Doses HF_FAIXA_ZONA_MM/_COR.
# HF_FAIXA_ZONA=0 reproduz 9346fb5 (a13310bf).
if E("FAIXA_ZONA", 1.0):
    _dose98 = E("FAIXA_ZONA_MM", 9.0)
    _cor98 = E("FAIXA_ZONA_COR", 0.85)
    _mp98 = g["meshes"][HEAD]["primitives"][0]
    assert g["materials"][_mp98["material"]].get(
        "name") == "skin.face.003"
    _mm98 = acc(_mp98["attributes"]["POSITION"]).astype(
        np.float64) * 1000.0
    _ax98 = np.abs(_mm98[:, 0])
    _side98 = (ss(16.0, 30.0, _ax98)
               * (1 - ss(46.0, 62.0, _ax98))
               * ss(65.0, 95.0, _mm98[:, 2]))
    _ridge98 = np.exp(-0.5 * ((_mm98[:, 1] - 1588.0) / 11.0) ** 2)
    _new98 = _mm98.copy()
    _new98[:, 2] -= _dose98 * _ridge98 * _side98
    # placa especular queixo-boca: z frontal plano 119-122 de
    # y1560 a 1600 le faixa palida/mancha amarela (sonda: fica sem
    # boca/lips, cor ja harmonizada). Queixo recua (comprimento
    # ymin e arco mandibula ficam; queixo nunca avanca na peca),
    # labios y>1584 intactos, curvatura coerente volta.
    _chin98 = (np.exp(-0.5 * ((_mm98[:, 1] - 1562.0) / 14.0) ** 2)
               * (1 - ss(28.0, 48.0, _ax98))
               * ss(75.0, 100.0, _mm98[:, 2]))
    _new98[:, 2] -= E("FAIXA_QUEIXO_MM", 9.0) * _chin98
    # vao y1570-1585 centro sem vertices: borda superior da placa
    # do queixo le faixa sorridente. Borda sobe ate o labio
    # (superficie sublabial coerente), ponta do queixo fica.
    _lift98 = (ss(1554.0, 1576.0, _mm98[:, 1])
               * (1 - ss(1578.0, 1590.0, _mm98[:, 1]))
               * (1 - ss(38.0, 54.0, _ax98))
               * ss(85.0, 105.0, _mm98[:, 2]))
    _new98[:, 1] += E("FAIXA_LIFT_MM", 12.0) * _lift98
    print("FAIXA_ZONA recesso mm", _dose98, "verts>1mm",
          int(((_dose98 * _ridge98 * _side98) > 1.0).sum()),
          "zmax zona", round(float(_mm98[:, 2].max()), 1),
          "->", round(float(_new98[:, 2].max()), 1))
    write_acc(_mp98["attributes"]["POSITION"],
              (_new98 / 1000.0).astype("f4"))
    _recompute_normals96(_mp98)
    # normais das fileiras densas da boca nz~0,2 contra pele
    # nz~0,9 acima: banda sombreada = faixa/rugas (medido).
    # Campo de normal de pele suave (elipsoide frontal) fora dos
    # labios, centro da boca intacto; forma/cor nao mudam aqui.
    _n98 = acc(_mp98["attributes"]["NORMAL"]).astype(np.float64)
    _tgt98 = np.stack([_new98[:, 0] / 62.0,
                       (_new98[:, 1] - 1645.0) / 95.0,
                       np.ones(len(_new98))], axis=1)
    _tgt98 /= np.maximum(np.linalg.norm(_tgt98, axis=1,
                                        keepdims=True), 1e-9)
    _w98 = (E("FAIXA_NORM", 0.88)
            * ss(5.0, 15.0, _ax98)
            * (1 - ss(50.0, 64.0, _ax98))
            * ss(1542.0, 1562.0, _new98[:, 1])
            * (1 - ss(1604.0, 1622.0, _new98[:, 1]))
            * ss(60.0, 90.0, _new98[:, 2]))[:, None]
    _n98 = _n98 * (1 - _w98) + _tgt98 * _w98
    _n98 /= np.maximum(np.linalg.norm(_n98, axis=1,
                                      keepdims=True), 1e-9)
    write_acc(_mp98["attributes"]["NORMAL"], _n98.astype("f4"))
    print("FAIXA_ZONA normais verts w>0.4",
          int((_w98[:, 0] > 0.4).sum()))
    # placa especular: rosto fosco como a referencia (anime),
    # roughness 0,72 lia faixa palida/mancha amarela no queixo.
    _mat98 = g["materials"][_mp98["material"]]
    _mat98.setdefault("pbrMetallicRoughness", {})[
        "roughnessFactor"] = E("FAIXA_ROUGH", 1.0)
    if "COLOR_0" in _mp98["attributes"]:
        _c98 = acc(_mp98["attributes"]["COLOR_0"]).astype(np.float64)
        # campo de pele suave: queixo quente -> bochecha, sem degrau
        _t98 = ss(1545.0, 1625.0, _mm98[:, 1])[:, None]
        _skin98 = (np.array([0.94, 0.86, 0.84])[None, :]
                   * (1 - _t98)
                   + np.array([0.93, 0.81, 0.80])[None, :] * _t98)
        _zone98 = (ss(1532.0, 1552.0, _mm98[:, 1])
                   * (1 - ss(1602.0, 1618.0, _mm98[:, 1]))
                   * (1 - ss(52.0, 66.0, _ax98))
                   * ss(55.0, 85.0, _mm98[:, 2]))
        # labios centro preservados: mascara cai em |x|<16 na banda
        _lip98 = ((1 - ss(13.0, 20.0, _ax98))
                  * ss(1572.0, 1582.0, _mm98[:, 1])
                  * (1 - ss(1594.0, 1604.0, _mm98[:, 1])))
        _k98 = (_cor98 * _zone98 * (1 - _lip98))[:, None]
        _c98[:, :3] = _c98[:, :3] * (1 - _k98) + _skin98 * _k98
        write_acc(_mp98["attributes"]["COLOR_0"],
                  _c98.astype("f4"))
        print("FAIXA_ZONA cor", _cor98, "verts k>0.3",
              int((_k98[:, 0] > 0.3).sum()))


# PERFIL_CASCA (2026-12-26, residual placa perfil blow/focinho/
# olho saliente sobre c802b6e; Lucas: quase la redondinha,
# reduzir sem perder redondo, sem queixo melhorar boca).
# Medido na fonte: olho/cilio sao placa plana z125-134 de
# |x|12 a 62, mas a pele na altura do olho recua z128 (x20)
# -> 109 (x50) -> 73 (x60): borda lateral do olho flutua
# 19-55 mm a frente da pele = olho fora da silhueta no perfil
# neutro e anel branco na frente. Blush e casca z141 centro/
# 118 em x50 sobre pele 95 = placa rosa do perfil blow.
# Espinho central da pele z142 em y1610-1630 |x|<10, a frente
# dos labios z134 e da testa z120 = focinho. Superficie
# coerente, nao dose: cascas conformam a curvatura da pele
# (recesso cresce com |x|), espinho central recolhe sob os
# labios, parede lateral |nx|~0,9 ganha normal de domo
# elipsoide (placa facetada vira gradiente). Boca.fonte/
# centro/mira, queixo, contato runtime intactos; olho x/y
# (tamanho frontal) intactos. Doses HF_CASCA_OLHO_MM (wrap),
# _OLHO_BASE, _BLUSH_MM, _BLUSH_CENTRO, _ESPINHO_MM, _NORM.
# HF_PERFIL_CASCA=0 reproduz c802b6e (5d4ce2a6).
if E("PERFIL_CASCA", 1.0):
    _olho99 = E("CASCA_OLHO_MM", 36.0)
    _base99 = E("CASCA_OLHO_BASE", 1.5)
    _ini99 = E("CASCA_OLHO_INI", 38.0)
    _bl99 = E("CASCA_BLUSH_MM", 20.0)
    _blc99 = E("CASCA_BLUSH_CENTRO", 10.0)
    _esp99 = E("CASCA_ESPINHO_MM", 10.0)
    for _mp99 in g["meshes"][HEAD]["primitives"]:
        _mn99 = g["materials"][_mp99["material"]].get("name", "") \
            if "material" in _mp99 else ""
        if _mn99 in ("rosto.olho.claude.eye",
                     "rosto.olho.claude.lash",
                     "rosto.olho.claude.brow"):
            _mm99 = acc(_mp99["attributes"]["POSITION"]).astype(
                np.float64) * 1000.0
            _ax99 = np.abs(_mm99[:, 0])
            _f99 = 0.45 if _mn99.endswith("brow") else 1.0
            _dz99 = -_f99 * (_base99 + _olho99
                             * ss(_ini99, 64.0, _ax99) ** 1.5)
            _mm99[:, 2] += _dz99
            write_acc(_mp99["attributes"]["POSITION"],
                      (_mm99 / 1000.0).astype("f4"))
            print("PERFIL_CASCA", _mn99, "dz", round(float(
                _dz99.min()), 1), round(float(_dz99.max()), 1),
                "zmax", round(float(_mm99[:, 2].max()), 1))
        elif _mn99 == "rosto.blush":
            _mm99 = acc(_mp99["attributes"]["POSITION"]).astype(
                np.float64) * 1000.0
            _ax99 = np.abs(_mm99[:, 0])
            _dz99 = -(_bl99 * ss(32.0, 62.0, _ax99) ** 1.5
                      + _blc99 * np.exp(-0.5 * (_ax99 / 15.0) ** 2)
                      * np.exp(-0.5 * ((_mm99[:, 1] - 1620.0)
                                       / 17.0) ** 2))
            _mm99[:, 2] += _dz99
            write_acc(_mp99["attributes"]["POSITION"],
                      (_mm99 / 1000.0).astype("f4"))
            print("PERFIL_CASCA blush dz", round(float(
                _dz99.min()), 1), "zmax", round(float(
                _mm99[:, 2].max()), 1))
        elif _mn99 == "skin.face.003":
            _mm99 = acc(_mp99["attributes"]["POSITION"]).astype(
                np.float64) * 1000.0
            _ax99 = np.abs(_mm99[:, 0])
            _dz99 = -(_esp99
                      * np.exp(-0.5 * (_mm99[:, 0] / 10.0) ** 2)
                      * np.exp(-0.5 * ((_mm99[:, 1] - 1618.0)
                                       / 19.0) ** 2)
                      * ss(105.0, 130.0, _mm99[:, 2]))
            _mm99[:, 2] += _dz99
            write_acc(_mp99["attributes"]["POSITION"],
                      (_mm99 / 1000.0).astype("f4"))
            _recompute_normals96(_mp99)
            print("PERFIL_CASCA espinho dz", round(float(
                _dz99.min()), 1), "verts>2mm", int(
                (_dz99 < -2.0).sum()))
            # parede lateral plana |nx|~0,9 = placa facetada no
            # perfil; normal de domo elipsoide da gradiente sem
            # mover silhueta frontal (forma fica, leitura muda).
            _wn99 = E("CASCA_NORM", 0.85)
            if _wn99:
                _n99 = acc(_mp99["attributes"]["NORMAL"]).astype(
                    np.float64)
                _tgt99 = np.stack([_mm99[:, 0] / 62.0,
                                   (_mm99[:, 1] - 1642.0) / 108.0,
                                   (_mm99[:, 2] - 48.0) / 78.0],
                                  axis=1)
                _tgt99 /= np.maximum(np.linalg.norm(
                    _tgt99, axis=1, keepdims=True), 1e-9)
                _w99 = (_wn99 * ss(30.0, 52.0, _ax99)
                        * ss(1528.0, 1560.0, _mm99[:, 1])
                        * (1 - ss(1695.0, 1745.0, _mm99[:, 1]))
                        * ss(-5.0, 35.0, _mm99[:, 2]))[:, None]
                _n99 = _n99 * (1 - _w99) + _tgt99 * _w99
                _n99 /= np.maximum(np.linalg.norm(
                    _n99, axis=1, keepdims=True), 1e-9)
                write_acc(_mp99["attributes"]["NORMAL"],
                          _n99.astype("f4"))
                print("PERFIL_CASCA normais parede verts w>0.4",
                      int((_w99[:, 0] > 0.4).sum()))


# FACE_TONE (2026-12-26, Lucas: quase la redondinha muito
# bochechuda/testa larga reduzir sem perder redondo; sem queixo
# melhorar boca). Medido: COLOR_0 do rosto (mediana
# 0,933/0,845/0,825, banda boca verde 0,84) contra corpo
# 1,0/1,0/1,0 com o mesmo albedo runtime -- o rosto lia mascara
# rosa mais escura que o corpo e a massa rosa lia bochecha maior
# (placa no perfil blow, mascara na neutra). Sondas da rodada:
# esconder cascas laterais abre buraco (sao a superficie),
# esconder placa frontal/banda boca nao tira linhas bigode,
# arco eliptico forte abre buraco sob a boca, normais espaciais
# 0,05-0,14%, difusao runtime atravessando cascas 0,02%, fosco
# 0,0-0,04% -- forma/campo/normal sao teto nesta frente.
# Mecanismo: campo de tom de pele na fonte -- COLOR_0 do rosto
# converge p/ pele clara da referencia/corpo preservando
# variacao relativa comprimida (blush primitiva, labios,
# boca.fonte, escalpo escuro e centro da boca protegidos;
# geometria/morph/pesos/contato intocados, queixo nao avanca).
# Doses HF_FACE_TONE_AMP/_VAR. HF_FACE_TONE=0 reproduz
# 121a356 (b35d623e).
if E("FACE_TONE", 1.0):
    _amp100 = E("FACE_TONE_AMP", 0.85)
    _var100 = E("FACE_TONE_VAR", 0.45)
    _mp100 = g["meshes"][HEAD]["primitives"][0]
    assert g["materials"][_mp100["material"]].get("name") == "skin.face.003"
    _mm100 = acc(_mp100["attributes"]["POSITION"]).astype(
        np.float64) * 1000.0
    _col100 = acc(_mp100["attributes"]["COLOR_0"]).astype(np.float64)
    _mouth100 = np.exp(-((_mm100[:, 0] / 24.0) ** 2
                         + ((_mm100[:, 1] - 1592.0) / 18.0) ** 2))
    _w100 = (ss(1528.0, 1555.0, _mm100[:, 1])
             * (1 - ss(1705.0, 1740.0, _mm100[:, 1]))
             * ss(25.0, 60.0, _mm100[:, 2])
             * (1 - np.clip(_mouth100 * 1.2, 0, 1))
             * ss(0.55, 0.75, _col100[:, 1]))[:, None]
    _tgt100 = np.array([0.965, 0.925, 0.905])
    _new100 = _tgt100 + (_col100[:, :3]
                         - np.array([0.933, 0.845, 0.825])) * _var100
    _out100 = _col100.copy()
    _out100[:, :3] = (_col100[:, :3] * (1 - _amp100 * _w100)
                      + _new100 * (_amp100 * _w100))
    write_acc(_mp100["attributes"]["COLOR_0"],
              _out100.astype("f4"))
    print("FACE_TONE verts w>0.5", int((_w100[:, 0] > 0.5).sum()),
          "col change max",
          round(float(np.abs(_out100 - _col100).max()), 3))



# FOREHEAD_TAPER + LIP_TUCK + CHIN_PAD (2026-12-26, Lucas:
# quase la redondinha muito bochechuda/testa larga reduzir sem
# perder redondo; sem queixo melhorar boca). Medido na fonte
# pos-FACE_TONE: meia-largura skin.face.003 olho y1675:57,8
# y1700:55,9 mas tempora alarga y1725:61,1 y1750:67,9
# y1775:68,8 -- testa mais larga que a bochecha (66,7), flare
# do cranio acima do olho. Silhueta = malha fonte: recolhe -X
# so acima da sobrancelha (banda y1692-1745+, |x|>30), olho/
# bochecha/redondo intactos, cabelo cobre a transicao.
# Perfil: labio z120,5 x queixo z101,1 (19 mm de prateleira).
# LIP_TUCK recolhe a pele do labio -Z 5 mm no centro (boca.
# fonte intocada, centro nao move) e CHIN_PAD soma +Z 8 mm no
# coxim do queixo (teto z<labios, queixo nunca avanca na peca;
# contato/selo seguem runtime). Morphs intocados (deltas
# relativos). HF_FOREHEAD_TAPER=0 HF_LIP_TUCK=0 HF_CHIN_PAD=0
# reproduz 0d76d68 (1c393c64).
# CORRECAO Lucas 2026-12-26 ("queixo aumentou demais lados
# cuidado reverter largura queixo"): medido, o CHIN_PAD somou
# dx=0,0 mm em toda faixa y1525-1615 (so +Z frontal dz+7,2
# y1535/+4,7 y1545) -- a "largura" era o ombro lateral do
# coxim frontal (falloff cheio ate |x|16, morre em 40) lendo
# bochechudo sob os cantos da boca. Reverte o componente
# lateral: falloff estreito |x|6->16, presenca central/perfil
# mantida (variante CHIN_PAD=0 apaga o queixo, rejeitada na
# folha). HF_CHIN_PAD_X0=16 HF_CHIN_PAD_X1=40 reproduz cc1be4a
# (b7ccea39).
def _recompute_normals101(_mp):
    _p = acc(_mp["attributes"]["POSITION"]).astype(np.float64)
    _tr = acc(_mp["indices"]).ravel().astype(np.int64).reshape(-1, 3)
    _fn = np.cross(_p[_tr[:, 1]] - _p[_tr[:, 0]],
                   _p[_tr[:, 2]] - _p[_tr[:, 0]])
    _nn = np.zeros_like(_p)
    for _k in range(3):
        np.add.at(_nn, _tr[:, _k], _fn)
    _ln = np.linalg.norm(_nn, axis=1, keepdims=True)
    _nn /= np.maximum(_ln, 1e-12)
    _on = acc(_mp["attributes"]["NORMAL"]).astype(np.float64)
    _use = _ln[:, 0] > 1e-9
    _on[_use] = _nn[_use]
    write_acc(_mp["attributes"]["NORMAL"], _on.astype("f4"))
if E("FOREHEAD_TAPER", 1.0) or E("LIP_TUCK", 1.0) \
        or E("CHIN_PAD", 1.0):
    _amp101 = E("FOREHEAD_TAPER_MM", 13.0) \
        if E("FOREHEAD_TAPER", 1.0) else 0.0
    _lip101 = E("LIP_TUCK_MM", 5.0) if E("LIP_TUCK", 1.0) else 0.0
    _chin101 = E("CHIN_PAD_MM", 8.0) if E("CHIN_PAD", 1.0) else 0.0
    _chin_x0 = E("CHIN_PAD_X0", 6.0)
    _chin_x1 = E("CHIN_PAD_X1", 16.0)
    _chin_sy = E("CHIN_PAD_SY", 22.0)
    for _mp101 in g["meshes"][HEAD]["primitives"]:
        _mn101 = g["materials"][_mp101["material"]].get(
            "name", "") if "material" in _mp101 else ""
        if _mn101 not in ("skin.face.003", "skin.face.004"):
            continue
        _mm101 = acc(_mp101["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _ax101 = np.abs(_mm101[:, 0])
        _new101 = _mm101.copy()
        _new101[:, 0] -= np.sign(_mm101[:, 0]) * _amp101 \
            * ss(1692.0, 1745.0, _mm101[:, 1]) \
            * ss(30.0, 60.0, _ax101) ** 1.2 \
            * ss(-20.0, 25.0, _mm101[:, 2])
        _new101[:, 2] -= _lip101 * np.exp(
            -((_mm101[:, 1] - 1578.0) / 16.0) ** 2) \
            * (1 - ss(18.0, 34.0, _ax101)) \
            * ss(85.0, 112.0, _mm101[:, 2])
        _new101[:, 2] += _chin101 * np.exp(
            -((_mm101[:, 1] - 1538.0) / _chin_sy) ** 2) \
            * (1 - ss(_chin_x0, _chin_x1, _ax101)) \
            * ss(60.0, 95.0, _mm101[:, 2])
        print("FOREHEAD_TAPER/LIP_TUCK/CHIN_PAD", _mn101,
              "dxmax", round(float(np.abs(
                  _new101[:, 0] - _mm101[:, 0]).max()), 1),
              "dzmin", round(float(
                  (_new101[:, 2] - _mm101[:, 2]).min()), 1),
              "dzmax", round(float(
                  (_new101[:, 2] - _mm101[:, 2]).max()), 1))
        write_acc(_mp101["attributes"]["POSITION"],
                  (_new101 / 1000.0).astype("f4"))
        _recompute_normals101(_mp101)



# BROW_NARROW + CORNER_SMOOTH (2026-12-26, mesma rodada).
# Sondas: FOREHEAD_TAPER sozinho le 0,26% na neutra (cabelo
# cobre a tempora; quem define a largura da testa exposta e a
# sobrancelha x+-64 e a franja) e comprimir a profundidade da
# boca.fonte (skin.lips z134->125) desloca a calibracao do
# drive/selo runtime (shaft_r retirada 25,7->23,0, diff blow
# 8-19%) -- teto, nao repetir. BROW_NARROW recolhe as pontas
# da sobrancelha (x*0,90 alem de |x|20) p/ a testa ler menor
# sem perder o redondo. CORNER_SMOOTH: linhas bigode nos
# cantos da boca = vinco entre cascas da skin.face.003;
# suavizacao espacial atravessando componentes so na faixa do
# canto (y1558-1608, |x|22-68, z>55), posicao E deltas morph
# com os mesmos pesos (laplaciano sem morph rasgava), vizinhos
# 7 mm, blend 0,55. Contato segue runtime.
# HF_BROW_NARROW=0 HF_CORNER_SMOOTH=0 voltam.
if E("BROW_NARROW", 1.0):
    _f103 = E("BROW_NARROW_F", 0.90)
    for _mp103 in g["meshes"][HEAD]["primitives"]:
        _mn103 = g["materials"][_mp103["material"]].get(
            "name", "") if "material" in _mp103 else ""
        if _mn103 != "rosto.olho.claude.brow":
            continue
        _mm103 = acc(_mp103["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _w103 = ss(20.0, 48.0, np.abs(_mm103[:, 0]))
        _mm103[:, 0] *= (1 - _w103) + _w103 * _f103
        print("BROW_NARROW xmax ->",
              round(float(np.abs(_mm103[:, 0]).max()), 1))
        write_acc(_mp103["attributes"]["POSITION"],
                  (_mm103 / 1000.0).astype("f4"))
if E("CORNER_SMOOTH", 1.0):
    _blend103 = E("CORNER_SMOOTH_BLEND", 0.55)
    _mp103 = g["meshes"][HEAD]["primitives"][0]
    assert g["materials"][_mp103["material"]].get(
        "name") == "skin.face.003"
    _mm103 = acc(_mp103["attributes"]["POSITION"]).astype(
        np.float64) * 1000.0
    _ax103 = np.abs(_mm103[:, 0])
    _band103 = (ss(1558.0, 1572.0, _mm103[:, 1])
                * (1 - ss(1596.0, 1608.0, _mm103[:, 1]))
                * ss(22.0, 34.0, _ax103)
                * (1 - ss(56.0, 68.0, _ax103))
                * ss(55.0, 75.0, _mm103[:, 2]))
    _idx103 = np.where(_band103 > 0.01)[0]
    from scipy.spatial import cKDTree as _KD103
    _tree103 = _KD103(_mm103)
    _nbrs103 = _tree103.query_ball_point(_mm103[_idx103], 7.0)
    _new103 = _mm103.copy()
    _tgts103 = [acc(_t["POSITION"]).astype(np.float64) * 1000.0
                for _t in _mp103.get("targets", [])]
    _ntgts103 = [t.copy() for t in _tgts103]
    for _k103, _i103 in enumerate(_idx103):
        _nb103 = np.array(_nbrs103[_k103], dtype=np.int64)
        if len(_nb103) < 3:
            continue
        _d103 = np.linalg.norm(_mm103[_nb103] - _mm103[_i103],
                               axis=1)
        _w103 = np.exp(-(_d103 / 3.5) ** 2)
        _w103 /= _w103.sum()
        _b103 = _blend103 * _band103[_i103]
        _new103[_i103] = (1 - _b103) * _mm103[_i103] \
            + _b103 * (_w103[:, None] * _mm103[_nb103]).sum(0)
        for _ti103 in range(len(_tgts103)):
            _ntgts103[_ti103][_i103] = \
                (1 - _b103) * _tgts103[_ti103][_i103] + _b103 * \
                (_w103[:, None] * _tgts103[_ti103][_nb103]).sum(0)
    print("CORNER_SMOOTH verts", len(_idx103), "disp max mm",
          round(float(np.linalg.norm(
              _new103 - _mm103, axis=1).max()), 2))
    write_acc(_mp103["attributes"]["POSITION"],
              (_new103 / 1000.0).astype("f4"))
    for _ti103, _t103 in enumerate(_mp103.get("targets", [])):
        write_acc(_t103["POSITION"],
                  (_ntgts103[_ti103] / 1000.0).astype("f4"))
    _recompute_normals101(_mp103)


# CHEEK_NORMAL_FIX + CHEEK_MORPH_SMOOTH (2026-12-26, placa
# rosa facetada no perfil blow media/funda = pior residual).
# Medido na fonte pos-cc1be4a: blush primitiva alpha 0 (sonda
# hidesurf diff 0,02% -- placa e a pele); skin.face.003 tem 77
# componentes (casca principal 11152, interna 1537, placa
# frontal 1149, laterais 459/451 limpas); na faixa bochecha/
# mandibula (y1540-1660, |x|>25) 24% das normais apontam pra
# dentro (N.radial<0, centro 0/1615/15) e o angulo entre
# normais vizinhas tem p90 142 graus -- dominios de winding
# virado nas cascas principal/interna = faceta/amassado no
# perfil e vinco na costura das cascas laterais (linhas
# bigode, borda inferior y1585). Suavizacao espacial entre
# cascas contamina (deltas diferentes no mesmo xy, max piora)
# e laplaciano com sinal polariza (p90 177) -- tetos, nao
# repetir. Mecanismo: flip radial das normais viradas +
# laplaciano topologico das normais (p90 142->6,9 graus
# offline) e laplaciano topologico dos deltas morph
# bochecha_contato/sorriso/boca_abre/boca_haste (boca_haste
# edge-diff p95 2,56->1,11 mm, magnitude media preservada;
# precedente BUTT_MORPH_SMOOTH). Centro da boca/seio |x|<18-24
# protegido (calibracao drive/selo), olho y>1652 protegido,
# posicao intocada, contato segue runtime (so o campo delta
# fica suave). Na folha o MORPH_SMOOTH regrediu: tracos pretos
# diagonais de lineart nas bochechas na media frente (sonda
# isolada: NORMAL_FIX sozinho limpo, diff blow perfil
# 0,83-1,03%) -- MORPH_SMOOTH fica default 0, teto provado,
# nao ligar sem resolver o lineart. HF_CHEEK_NORMAL_FIX=0
# reproduz o anterior (so correcao do queixo).
def _edges104(_mp):
    _tr = acc(_mp["indices"]).ravel().astype(np.int64).reshape(-1, 3)
    _e = set()
    for _a, _b in ((0, 1), (1, 2), (2, 0)):
        for _u, _v in zip(_tr[:, _a], _tr[:, _b]):
            _e.add((min(_u, _v), max(_u, _v)))
    return np.array(sorted(_e), dtype=np.int64)
if E("CHEEK_NORMAL_FIX", 1.0) or E("CHEEK_MORPH_SMOOTH", 0.0):
    for _mp104 in g["meshes"][HEAD]["primitives"]:
        _mn104 = g["materials"][_mp104["material"]].get(
            "name", "") if "material" in _mp104 else ""
        if _mn104 not in ("skin.face.003", "skin.face.004"):
            continue
        _mm104 = acc(_mp104["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _ax104 = np.abs(_mm104[:, 0])
        _E104 = _edges104(_mp104)
        if E("CHEEK_NORMAL_FIX", 1.0):
            _band104 = (ss(18.0, 34.0, _ax104)
                        * ss(1518.0, 1542.0, _mm104[:, 1])
                        * (1 - ss(1652.0, 1678.0, _mm104[:, 1])))
            _N104 = acc(_mp104["attributes"]["NORMAL"]).astype(
                np.float64)
            _R104 = _mm104 - np.array([0.0, 1615.0, 15.0])
            _R104 /= np.maximum(
                np.linalg.norm(_R104, axis=1, keepdims=True), 1e-12)
            _flip104 = ((_N104 * _R104).sum(1) < 0) & (_band104 > 0.5)
            _N104[_flip104] *= -1.0
            for _it104 in range(20):
                _acc104 = np.zeros_like(_N104)
                _cnt104 = np.zeros(len(_mm104))
                np.add.at(_acc104, _E104[:, 0], _N104[_E104[:, 1]])
                np.add.at(_acc104, _E104[:, 1], _N104[_E104[:, 0]])
                np.add.at(_cnt104, _E104[:, 0], 1)
                np.add.at(_cnt104, _E104[:, 1], 1)
                _avg104 = _acc104 / np.maximum(_cnt104, 1)[:, None]
                _b104 = (0.5 * _band104)[:, None]
                _N104 = (1 - _b104) * _N104 + _b104 * _avg104
                _N104 /= np.maximum(
                    np.linalg.norm(_N104, axis=1, keepdims=True),
                    1e-12)
            print("CHEEK_NORMAL_FIX", _mn104, "flips",
                  int(_flip104.sum()))
            write_acc(_mp104["attributes"]["NORMAL"],
                      _N104.astype("f4"))
        if E("CHEEK_MORPH_SMOOTH", 0.0) and _mn104 == "skin.face.003":
            _band104 = (ss(24.0, 40.0, _ax104)
                        * ss(1520.0, 1545.0, _mm104[:, 1])
                        * (1 - ss(1645.0, 1670.0, _mm104[:, 1])))
            for _ti104 in (1, 2, 3, 4):
                _t104 = _mp104["targets"][_ti104]
                _D104 = acc(_t104["POSITION"]).astype(
                    np.float64) * 1000.0
                _Dn104 = _D104.copy()
                for _it104 in range(24):
                    _acc104 = np.zeros_like(_Dn104)
                    _cnt104 = np.zeros(len(_mm104))
                    np.add.at(_acc104, _E104[:, 0], _Dn104[_E104[:, 1]])
                    np.add.at(_acc104, _E104[:, 1], _Dn104[_E104[:, 0]])
                    np.add.at(_cnt104, _E104[:, 0], 1)
                    np.add.at(_cnt104, _E104[:, 1], 1)
                    _avg104 = _acc104 / np.maximum(_cnt104, 1)[:, None]
                    _b104 = (0.5 * _band104)[:, None]
                    _Dn104 = (1 - _b104) * _Dn104 + _b104 * _avg104
                print("CHEEK_MORPH_SMOOTH target", _ti104,
                      "disp max mm", round(float(np.linalg.norm(
                          _Dn104 - _D104, axis=1).max()), 2))
                write_acc(_t104["POSITION"],
                          (_Dn104 / 1000.0).astype("f4"))


# FRINGE_ARC2 (2026-12-26, Lucas: testa larga, reduzir sem perder
# redondo; taper de tempora le 0,26% porque cabelo cobre -- testa
# exposta e definida pela borda da franja). Medido na fonte
# d341e74 (c81c12ab): borda inferior da franja prim0 centro
# y1653 (na sobrancelha y1658-1665), x+-35 y1670, x+-55 y1680,
# x+-70 y1690 -- vao de testa exposta cresce pra lateral
# (triangulos palidos entre mecha central rombuda e mechas
# laterais longe, prim2/3 topo interno x+-50 y1727). Mecanismo:
# arco de borda autorado -- franja lateral desce ate perto da
# sobrancelha (campo suave em y, morre no domo), mechas laterais
# fecham a tempora (dentro+baixo no topo interno), ponta central
# afunila o trapezio. So cabelo; pele/olho/sobrancelha/boca/
# queixo/contato intocados. HF_FRINGE_ARC2=0 reproduz d341e74.
if E("FRINGE_ARC2", 1.0):
    _dose105 = E("FRINGE_ARC2_MM", 16.0)
    _lock105 = E("FRINGE_ARC2_LOCK_MM", 8.0)
    _point105 = E("FRINGE_ARC2_POINT_MM", 5.0)
    for _pi105, _mp105 in enumerate(
            g["meshes"][HAIRF]["primitives"]):
        _mn105 = g["materials"][_mp105["material"]].get(
            "name", "") if "material" in _mp105 else ""
        if _mn105 != "rosto.cabelo.mint" or _pi105 == 1:
            continue
        _mm105 = acc(_mp105["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _ax105 = np.abs(_mm105[:, 0])
        _new105 = _mm105.copy()
        if _pi105 == 0:
            _band105 = (ss(1642.0, 1658.0, _mm105[:, 1])
                        * (1 - ss(1722.0, 1762.0, _mm105[:, 1]))
                        * ss(68.0, 94.0, _mm105[:, 2]))
            _amp105 = (ss(16.0, 34.0, _ax105)
                       * (1 - 0.55 * ss(58.0, 80.0, _ax105)))
            _new105[:, 1] -= _dose105 * _amp105 * _band105
            _new105[:, 1] -= _point105 \
                * (1 - ss(2.0, 17.0, _ax105)) * _band105
            _new105[:, 1] += 0.35 * _point105 * np.exp(
                -((_ax105 - 21.0) / 7.0) ** 2) * _band105
        else:
            _w105 = (ss(1648.0, 1696.0, _mm105[:, 1])
                     * (1 - ss(1736.0, 1776.0, _mm105[:, 1]))
                     * ss(38.0, 68.0, _mm105[:, 2])
                     * (1 - ss(84.0, 104.0, _ax105)))
            _new105[:, 0] -= np.sign(_mm105[:, 0]) \
                * _lock105 * _w105
            _new105[:, 1] -= 0.75 * _lock105 * _w105
        print("FRINGE_ARC2 prim", _pi105, "verts",
              int((np.linalg.norm(_new105 - _mm105, axis=1)
                   > 0.5).sum()), "disp max mm",
              round(float(np.linalg.norm(
                  _new105 - _mm105, axis=1).max()), 1))
        write_acc(_mp105["attributes"]["POSITION"],
                  (_new105 / 1000.0).astype("f4"))
        _recompute_normals101(_mp105)


# INNER_TUCK (2026-12-26, placa geometrica do perfil blow
# media/funda + linhas bigode; rota nomeada era costura das
# cascas laterais comp3/4 y1585 -- sondas provaram que nao:
# coerencia deltas/pesos/normais + sink 1,2/2,5 mm das
# laterais le <=0,37% e a placa fica; esconder laterais abre
# buraco na bochecha; esconder a faixa comp5 le <=0,35% sem
# mudar bigode). Dono provado por sonda de esconder: a casca
# interna comp1 (1537 verts, y1533-1594, mandibula/pescoco)
# esta coplanar/fora da principal comp0 (971/1537 verts com
# offset radial >0, dist mediana 1,49 mm) mas com deltas
# morph ~zero (boca_haste diff p90 0,46/max 3,71 mm) -- no
# blow a principal se move pelo contato e a interna fica,
# furando a superficie como placa amassada no perfil.
# Esconder comp1 limpa o perfil (diff blow perfil
# 0,62-0,72%, neutra <=0,25% sem buraco), mas deletar casca
# arrisca cobertura em pose nao julgada. Mecanismo: tuck
# coerente -- comp1 herda deltas morph/pesos/normais do
# vizinho comp0 (feather dist 3->10 mm) e afunda 8 mm ao
# longo da normal (feather dist 1,5->10, |x|8->20 protege
# centro do queixo/pescoco). Sink 2/4 mm nao bastou (placa
# fica), 8 mm iguala a sonda de esconder sem deletar.
# Contato segue runtime; boca/queixo/olho intocados.
# INNER_TUCK=0 reproduz 07e7530 (47b88a50).
if E("INNER_TUCK", 1.0):
    _sink106 = E("INNER_TUCK_MM", 8.0)
    for _mp106 in g["meshes"][HEAD]["primitives"]:
        _mn106 = g["materials"][_mp106["material"]].get(
            "name", "") if "material" in _mp106 else ""
        if _mn106 != "skin.face.003":
            continue
        _mm106 = acc(_mp106["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _nn106 = acc(_mp106["attributes"]["NORMAL"]).astype(
            np.float64)
        _tr106 = acc(_mp106["indices"]).ravel().astype(
            np.int64).reshape(-1, 3)
        _par106 = list(range(len(_mm106)))
        def _find106(_a106):
            while _par106[_a106] != _a106:
                _par106[_a106] = _par106[_par106[_a106]]
                _a106 = _par106[_a106]
            return _a106
        for _a106, _b106, _c106 in _tr106:
            for _u106, _v106 in ((_a106, _b106), (_b106, _c106)):
                _ru106, _rv106 = _find106(_u106), _find106(_v106)
                if _ru106 != _rv106:
                    _par106[_ru106] = _rv106
        from collections import Counter as _Ctr106
        _comp106 = _Ctr106(_find106(_i106)
                            for _i106 in range(len(_mm106)))
        _roots106 = sorted(_comp106, key=lambda _r: -_comp106[_r])
        _cid106 = np.array([
            _roots106.index(_find106(_i106))
            if _find106(_i106) in _roots106[:10] else 99
            for _i106 in range(len(_mm106))])
        _lat106 = np.where(_cid106 == 1)[0]
        _oth106 = np.where(_cid106 == 0)[0]
        from scipy.spatial import cKDTree as _KD106
        _dist106, _j106 = _KD106(_mm106[_oth106]).query(
            _mm106[_lat106])
        _nb106 = _oth106[_j106]
        _w106 = 1 - ss(3.0, 10.0, _dist106)
        _ws106 = ((1 - ss(1.5, 10.0, _dist106))
                  * ss(8.0, 20.0, np.abs(_mm106[_lat106, 0])))
        _new106 = _mm106.copy()
        _new106[_lat106] -= (_sink106 * _ws106)[:, None] \
            * _nn106[_lat106]
        _nnew106 = _nn106.copy()
        _nnew106[_lat106] = (1 - _w106)[:, None] \
            * _nn106[_lat106] + _w106[:, None] * _nn106[_nb106]
        _nnew106 /= np.maximum(
            np.linalg.norm(_nnew106, axis=1, keepdims=True),
            1e-12)
        write_acc(_mp106["attributes"]["POSITION"],
                  (_new106 / 1000.0).astype("f4"))
        write_acc(_mp106["attributes"]["NORMAL"],
                  _nnew106.astype("f4"))
        for _t106 in _mp106.get("targets", []):
            _d106 = acc(_t106["POSITION"]).astype(
                np.float64) * 1000.0
            _dn106 = _d106.copy()
            _dn106[_lat106] = (1 - _w106)[:, None] \
                * _d106[_lat106] + _w106[:, None] * _d106[_nb106]
            write_acc(_t106["POSITION"],
                      (_dn106 / 1000.0).astype("f4"))
        _jj106 = acc(_mp106["attributes"]["JOINTS_0"]).astype(
            np.int64)
        _ww106 = acc(_mp106["attributes"]["WEIGHTS_0"]).astype(
            np.float64)
        _jn106 = _jj106.copy()
        _wn106 = _ww106.copy()
        for _k106, _i106 in enumerate(_lat106):
            if _w106[_k106] < 0.01:
                continue
            _vec106 = {}
            for _q106 in range(4):
                _vec106[int(_jj106[_i106, _q106])] = \
                    _vec106.get(int(_jj106[_i106, _q106]), 0) \
                    + (1 - _w106[_k106]) * _ww106[_i106, _q106]
                _vec106[int(_jj106[_nb106[_k106], _q106])] = \
                    _vec106.get(int(_jj106[_nb106[_k106],
                                            _q106]), 0) \
                    + _w106[_k106] * _ww106[_nb106[_k106], _q106]
            _top106 = sorted(_vec106.items(),
                             key=lambda _kv: -_kv[1])[:4]
            _s106 = sum(_v for _, _v in _top106)
            _jn106[_i106] = [_t[0] for _t in _top106] \
                + [0] * (4 - len(_top106))
            _wn106[_i106] = [_t[1] / _s106 for _t in _top106] \
                + [0] * (4 - len(_top106))
        _jdt106 = {5121: "u1", 5123: "u2", 5125: "u4"}[
            g["accessors"][_mp106["attributes"]["JOINTS_0"]]
            ["componentType"]]
        write_acc(_mp106["attributes"]["JOINTS_0"],
                  _jn106.astype(_jdt106))
        write_acc(_mp106["attributes"]["WEIGHTS_0"],
                  _wn106.astype("f4"))
        print("INNER_TUCK verts", len(_lat106), "w>0.5",
              int((_w106 > 0.5).sum()), "sink>0.5mm",
              int((_sink106 * _ws106 > 0.5).sum()))


# CORNER_RETOPO (2026-12-26, linhas bigode boca->bochecha;
# teto provado na rodada bigode: fenda aberta comp0 y~1589
# x+-16..43+, leque de triangulos longos aresta max 40 mm,
# diedro p50 56/p90 165 graus, 711 normais viradas, pesos e
# delta boca_haste descontinuos atraves da fenda; doses de
# cor/normal/coerencia/tuck/fusao/subdivisao nao removem sem
# achatar a bochecha). Retopologia do canto como casca unica
# coerente na fonte: apaga os triangulos de TODAS as cascas
# com centroide |x|18-49, y1584-1596, z>50 (1080 tris:
# comp0 685, comp5 285, laterais 73, comp2 23, comp1 14) e
# costura uma grade regular por lado (|x|15-54 passo 2,8,
# y1580-1600 passo 2,5; 126 verts/lado) com z por MLS linear
# ponderado (sigma 4 mm) das cascas 0/2/3/4/5, cor/UV/pesos/
# deltas morph herdados por gaussiana kNN da superficie
# original (deltas ainda suavizados na grade), normais
# geometricas da grade misturadas 0,4 com a normal herdada
# suavizada, borda afundando 2 mm com feather 7 mm sob a
# superficie vizinha e interior +0,3 mm (sem buraco, sem
# pinca no canto |x|<15 intocado, bochecha nao achata:
# folha neutra/media/funda bigode some, tom igual).
# Contato/selo seguem runtime (runtime le material+posicao,
# nao indice); queixo/boca.fonte/olho intocados.
# CORNER_RETOPO=0 reproduz 57ed9bf (8f78a0f9).
if E("CORNER_RETOPO", 1.0):
    for _mp107 in g["meshes"][HEAD]["primitives"]:
        _mn107 = g["materials"][_mp107["material"]].get(
            "name", "") if "material" in _mp107 else ""
        if _mn107 != "skin.face.003":
            continue
        _p107 = acc(_mp107["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _n107 = acc(_mp107["attributes"]["NORMAL"]).astype(
            np.float64)
        _c107 = acc(_mp107["attributes"]["COLOR_0"]).astype(
            np.float64)
        _u0107 = acc(_mp107["attributes"]["TEXCOORD_0"]).astype(
            np.float64)
        _u1107 = acc(_mp107["attributes"]["TEXCOORD_1"]).astype(
            np.float64)
        _j107 = acc(_mp107["attributes"]["JOINTS_0"]).astype(int)
        _w107 = acc(_mp107["attributes"]["WEIGHTS_0"]).astype(
            np.float64)
        _tr107 = acc(_mp107["indices"]).ravel().astype(
            np.int64).reshape(-1, 3)
        _dl107 = [acc(_t107["POSITION"]).astype(np.float64)
                  * 1000.0 for _t107 in _mp107["targets"]]
        _par107 = list(range(len(_p107)))
        def _find107(_a107):
            while _par107[_a107] != _a107:
                _par107[_a107] = _par107[_par107[_a107]]
                _a107 = _par107[_a107]
            return _a107
        for _a107, _b107, _c107x in _tr107:
            for _u107, _v107 in ((_a107, _b107), (_b107, _c107x)):
                _ru107, _rv107 = _find107(_u107), _find107(_v107)
                if _ru107 != _rv107:
                    _par107[_ru107] = _rv107
        from collections import Counter as _Ctr107
        _comp107 = _Ctr107(_find107(_i107)
                           for _i107 in range(len(_p107)))
        _roots107 = sorted(_comp107, key=lambda _r: -_comp107[_r])
        _cid107 = np.array([
            _roots107.index(_find107(_i107))
            if _find107(_i107) in _roots107[:12] else 99
            for _i107 in range(len(_p107))])
        _cen107 = _p107[_tr107].mean(1)
        _del107 = ((np.abs(_cen107[:, 0]) >= 18.0)
                   & (np.abs(_cen107[:, 0]) <= 49.0)
                   & (_cen107[:, 1] >= 1584.0)
                   & (_cen107[:, 1] <= 1596.0)
                   & (_cen107[:, 2] > 50.0))
        _keep107 = _tr107[~_del107]
        _bones107 = sorted(set(_j107.ravel().tolist()))
        _bidx107 = {_b: _i for _i, _b in enumerate(_bones107)}
        _F107 = np.zeros((len(_p107), len(_bones107)))
        for _k107 in range(4):
            _F107[np.arange(len(_p107)),
                  [_bidx107[_j] for _j in _j107[:, _k107]]] \
                += _w107[:, _k107]
        from scipy.spatial import cKDTree as _KD107
        _newp107 = []; _newn107 = []; _newc107 = []
        _newu0107 = []; _newu1107 = []; _newF107 = []
        _newd107 = [[] for _ in _dl107]; _newtr107 = []
        for _side107 in (1, -1):
            _xs107 = np.arange(15.0, 54.01, 2.8)
            _ys107 = np.arange(1580.0, 1600.01, 2.5)
            _nx107, _ny107 = len(_xs107), len(_ys107)
            _src107 = np.where(
                np.isin(_cid107, [0, 2, 3, 4, 5])
                & (np.sign(_p107[:, 0]) == _side107)
                & (np.abs(_p107[:, 0]) > 6)
                & (np.abs(_p107[:, 0]) < 64)
                & (_p107[:, 1] > 1564) & (_p107[:, 1] < 1618)
                & (_p107[:, 2] > 42))[0]
            _tree107 = _KD107(_p107[_src107][:, :2])
            _gp107 = np.zeros((_ny107, _nx107, 3))
            for _iy107, _y107 in enumerate(_ys107):
                for _ix107, _x107 in enumerate(_xs107):
                    _q107 = np.array([_side107 * _x107, _y107])
                    _d107, _idx107 = _tree107.query(_q107, k=40)
                    _ww107 = np.exp(-0.5 * (_d107 / 4.0) ** 2)
                    _A107 = np.stack(
                        [np.ones_like(_d107),
                         _p107[_src107[_idx107], 0] - _q107[0],
                         _p107[_src107[_idx107], 1] - _q107[1]], 1)
                    _Aw107 = _A107 * _ww107[:, None]
                    _coef107, *_ = np.linalg.lstsq(
                        _Aw107.T @ _A107
                        + np.diag([1e-6, 0.02, 0.02]),
                        _Aw107.T @ _p107[_src107[_idx107], 2],
                        rcond=None)
                    _wavg107 = float((_ww107
                                      * _p107[_src107[_idx107], 2]
                                      ).sum() / _ww107.sum())
                    _z107 = float(_coef107[0])
                    if not np.isfinite(_z107) \
                            or abs(_z107 - _wavg107) > 7:
                        _z107 = _wavg107
                    _gp107[_iy107, _ix107] = [_q107[0], _q107[1],
                                              _z107]
            for _it107 in range(3):
                _z107g = _gp107[:, :, 2].copy()
                _avg107 = (np.roll(_z107g, 1, 0)
                           + np.roll(_z107g, -1, 0)
                           + np.roll(_z107g, 1, 1)
                           + np.roll(_z107g, -1, 1)) / 4
                _gp107[1:-1, 1:-1, 2] += 0.35 * (
                    _avg107[1:-1, 1:-1] - _z107g[1:-1, 1:-1])
            _flat107 = _gp107.reshape(-1, 3)
            _gt107 = []
            for _iy107 in range(_ny107 - 1):
                for _ix107 in range(_nx107 - 1):
                    _a107 = _iy107 * _nx107 + _ix107
                    _b107 = _a107 + 1
                    _c107y = _a107 + _nx107
                    _d107y = _c107y + 1
                    _gt107 += ([(_a107, _c107y, _b107),
                                (_b107, _c107y, _d107y)]
                               if _side107 > 0 else
                               [(_a107, _b107, _c107y),
                                (_b107, _d107y, _c107y)])
            _gt107 = np.array(_gt107)
            _gn107 = np.zeros_like(_flat107)
            _fn107 = np.cross(
                _flat107[_gt107[:, 1]] - _flat107[_gt107[:, 0]],
                _flat107[_gt107[:, 2]] - _flat107[_gt107[:, 0]])
            for _k107 in range(3):
                np.add.at(_gn107, _gt107[:, _k107], _fn107)
            _gn107 /= np.maximum(
                np.linalg.norm(_gn107, axis=1, keepdims=True),
                1e-12)
            if _gn107[:, 2].mean() < 0:
                _gn107 = -_gn107
                _gt107 = _gt107[:, ::-1]
            _fx107 = np.minimum(_xs107 - 15.0, 54.0 - _xs107)
            _fy107 = np.minimum(_ys107 - 1580.0, 1600.0 - _ys107)
            _fd107 = np.minimum(_fx107[None, :],
                                _fy107[:, None]).ravel()
            _fe107 = ss(0, 7.0, _fd107)
            _flat107 = _flat107 + _gn107 * (
                (0.3 * _fe107 - 2.0 * (1 - _fe107))[:, None])
            _tree3107 = _KD107(_p107[_src107])
            _d107, _idx107 = _tree3107.query(_flat107, k=24)
            _ww107 = np.exp(-0.5 * (_d107 / 4.0) ** 2)
            _ww107 /= _ww107.sum(1, keepdims=True)
            def _inh107(_V107):
                return np.einsum('nk,nkd->nd', _ww107,
                                 _V107[_src107[_idx107]])
            def _gs107(_V107):
                _G107 = _V107.reshape(_ny107, _nx107, -1).copy()
                for _it107 in range(2):
                    _avg107 = (np.roll(_G107, 1, 0)
                               + np.roll(_G107, -1, 0)
                               + np.roll(_G107, 1, 1)
                               + np.roll(_G107, -1, 1)) / 4
                    _G107[1:-1, 1:-1] += 0.4 * (
                        _avg107[1:-1, 1:-1] - _G107[1:-1, 1:-1])
                return _G107.reshape(-1, _V107.shape[1])
            _off107 = len(_p107) + sum(len(_x) for _x in _newp107)
            _newp107.append(_flat107)
            _newn107.append(_inh107(_n107))
            _newc107.append(_inh107(_c107))
            _newu0107.append(_inh107(_u0107))
            _newu1107.append(_inh107(_u1107))
            _Fg107 = np.maximum(_inh107(_F107), 0)
            _Fg107 /= _Fg107.sum(1, keepdims=True)
            _newF107.append(_Fg107)
            for _ti107, _D107 in enumerate(_dl107):
                _newd107[_ti107].append(_gs107(_inh107(_D107)))
            _newtr107.append(_gt107 + _off107)
        _P2107 = np.vstack([_p107] + _newp107)
        _alltr107 = np.vstack([_keep107] + _newtr107)
        _fn107 = np.cross(
            _P2107[_alltr107[:, 1]] - _P2107[_alltr107[:, 0]],
            _P2107[_alltr107[:, 2]] - _P2107[_alltr107[:, 0]])
        _gn107 = np.zeros_like(_P2107)
        for _k107 in range(3):
            np.add.at(_gn107, _alltr107[:, _k107], _fn107)
        _gn107 /= np.maximum(
            np.linalg.norm(_gn107, axis=1, keepdims=True), 1e-12)
        _sheet107 = _gn107[len(_p107):]
        _rad107 = _P2107[len(_p107):] - np.array([0, 1615, 15])
        _rad107 /= np.linalg.norm(_rad107, axis=1, keepdims=True)
        _sheet107[(_sheet107 * _rad107).sum(1) < 0] *= -1
        _inhn107 = np.vstack(_newn107)
        _inhn107 /= np.maximum(
            np.linalg.norm(_inhn107, axis=1, keepdims=True), 1e-12)
        _sheet107 = 0.6 * _sheet107 + 0.4 * _inhn107
        _sheet107 /= np.maximum(
            np.linalg.norm(_sheet107, axis=1, keepdims=True), 1e-12)
        _N2107 = np.vstack([_n107, _sheet107])
        _C2107 = np.vstack([_c107] + _newc107)
        _U0107 = np.vstack([_u0107] + _newu0107)
        _U1107 = np.vstack([_u1107] + _newu1107)
        _F2107 = np.vstack([_F107] + _newF107)
        _top107 = np.argsort(-_F2107, axis=1)[:, :4]
        _J2107 = np.array(_bones107)[_top107]
        _W2107 = np.take_along_axis(_F2107, _top107, 1)
        _W2107 /= _W2107.sum(1, keepdims=True)
        _J2107[:len(_p107)] = _j107
        _W2107[:len(_p107)] = _w107
        _mp107["attributes"]["POSITION"] = add_acc(
            (_P2107 / 1000.0).astype("f4"), "VEC3", 5126)
        _mp107["attributes"]["NORMAL"] = add_acc(
            _N2107.astype("f4"), "VEC3", 5126)
        _mp107["attributes"]["COLOR_0"] = add_acc(
            _C2107.astype("f4"), "VEC3", 5126)
        _mp107["attributes"]["TEXCOORD_0"] = add_acc(
            _U0107.astype("f4"), "VEC2", 5126)
        _mp107["attributes"]["TEXCOORD_1"] = add_acc(
            _U1107.astype("f4"), "VEC2", 5126)
        _jct107 = g["accessors"][
            _mp107["attributes"]["JOINTS_0"]]["componentType"]
        _jdt107 = {5121: "u1", 5123: "u2", 5125: "u4"}[_jct107]
        _mp107["attributes"]["JOINTS_0"] = add_acc(
            _J2107.astype(_jdt107), "VEC4", _jct107)
        _mp107["attributes"]["WEIGHTS_0"] = add_acc(
            _W2107.astype("f4"), "VEC4", 5126)
        for _ti107, _t107 in enumerate(_mp107["targets"]):
            _D2107 = np.vstack([_dl107[_ti107]]
                               + _newd107[_ti107])
            _t107["POSITION"] = add_acc(
                (_D2107 / 1000.0).astype("f4"), "VEC3", 5126)
        _mp107["indices"] = add_acc(
            _alltr107.ravel().astype("u4"), "SCALAR", 5125)
        print("CORNER_RETOPO deleted", int(_del107.sum()),
              "verts", len(_p107), "->", len(_P2107),
              "tris", len(_tr107), "->", len(_alltr107))



# SIDE_JAW_RETOPO (2026-12-26, Lucas: perfil feio, bochechuda,
# queixo largo dos lados; manter redondinha). Dono: cascas
# laterais comp3/4 (445/438 verts, x25-67 y1585-1651 z55-110)
# + principal sobrepostas leem placa vertical com dobras no
# perfil neutro/media/funda/retirada (mesmo teto de casca em
# camadas do canto, CORNER_RETOPO). Retopologia lateral como
# casca unica coerente: apaga tris de todas as cascas com
# centroide |x|>=42, y1544-1636, z32-106 (12555 tris, maioria
# camadas duplicadas) e costura grade regular (y1538-1642
# passo 4, z26-112 passo 4,5) por lado com x por MLS linear
# ponderado sigma 7,5 das cascas 0/3/4, arco de mandibula
# autorado (inset 15 mm baixo/atras, 5 mm bochecha media --
# queixo NAO alarga dos lados, centro do queixo intocado),
# cor/UV/pesos/deltas morph herdados por gaussiana kNN
# (deltas suavizados na grade), normais geometricas misturadas
# 0,4 com herdada, borda -2 mm feather 8 sob vizinha, interior
# +0,3. Variantes: A zona alta (y1662/z124) rasgos pretos sob
# olho rejeitada; B jaw9/cheek3 limpa parcial; C jaw15/cheek5
# entrou (perfil media/funda/retirada diff 3,0-3,2%, neutra
# perfil 1,35%, frente 0,60%, opening 0,00%). Contato/selo
# runtime, boca.fonte/olho/centro queixo intocados.
# HF_SIDE_JAW_RETOPO=0 reproduz 00ca677 (ef6881b8).
# Doses: HF_SIDE_JAW_MM / HF_SIDE_CHEEK_MM.
def _side_jaw_retopo108():
    from collections import Counter as _Ctr108
    from scipy.spatial import cKDTree as _KD108
    _jaw108 = E("SIDE_JAW_MM", 15.0)
    _cheek108 = E("SIDE_CHEEK_MM", 5.0)
    for _mp108 in g["meshes"][HEAD]["primitives"]:
        _mn108 = g["materials"][_mp108["material"]].get(
            "name", "") if "material" in _mp108 else ""
        if _mn108 != "skin.face.003":
            continue
        _p108 = acc(_mp108["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _n108 = acc(_mp108["attributes"]["NORMAL"]).astype(np.float64)
        _c108 = acc(_mp108["attributes"]["COLOR_0"]).astype(np.float64)
        _u0108 = acc(_mp108["attributes"]["TEXCOORD_0"]).astype(np.float64)
        _u1108 = acc(_mp108["attributes"]["TEXCOORD_1"]).astype(np.float64)
        _j108 = acc(_mp108["attributes"]["JOINTS_0"]).astype(int)
        _w108 = acc(_mp108["attributes"]["WEIGHTS_0"]).astype(np.float64)
        _tr108 = acc(_mp108["indices"]).ravel().astype(
            np.int64).reshape(-1, 3)
        _dl108 = [acc(_t108["POSITION"]).astype(np.float64) * 1000.0
                  for _t108 in _mp108["targets"]]
        _par108 = list(range(len(_p108)))
        def _find108(_a108):
            while _par108[_a108] != _a108:
                _par108[_a108] = _par108[_par108[_a108]]
                _a108 = _par108[_a108]
            return _a108
        for _a108, _b108, _c108x in _tr108:
            for _u108, _v108 in ((_a108, _b108), (_b108, _c108x)):
                _ru108, _rv108 = _find108(_u108), _find108(_v108)
                if _ru108 != _rv108:
                    _par108[_ru108] = _rv108
        _comp108 = _Ctr108(_find108(_i108) for _i108 in range(len(_p108)))
        _roots108 = sorted(_comp108, key=lambda _r: -_comp108[_r])
        _cid108 = np.array([
            _roots108.index(_find108(_i108))
            if _find108(_i108) in _roots108[:12] else 99
            for _i108 in range(len(_p108))])
        _cen108 = _p108[_tr108].mean(1)
        _del108 = ((np.abs(_cen108[:, 0]) >= 42.0)
                   & (_cen108[:, 1] >= 1544.0)
                   & (_cen108[:, 1] <= 1636.0)
                   & (_cen108[:, 2] >= 32.0)
                   & (_cen108[:, 2] <= 106.0))
        _keep108 = _tr108[~_del108]
        _bones108 = sorted(set(_j108.ravel().tolist()))
        _bidx108 = {_b: _i for _i, _b in enumerate(_bones108)}
        _F108 = np.zeros((len(_p108), len(_bones108)))
        for _k108 in range(4):
            _F108[np.arange(len(_p108)),
                  [_bidx108[_j] for _j in _j108[:, _k108]]] += _w108[:, _k108]
        _newp108 = []; _newn108 = []; _newc108 = []
        _newu0108 = []; _newu1108 = []; _newF108 = []
        _newd108 = [[] for _ in _dl108]; _newtr108 = []
        for _side108 in (1, -1):
            _ys108 = np.arange(1538.0, 1642.01, 4.0)
            _zs108 = np.arange(26.0, 112.01, 4.5)
            _ny108, _nz108 = len(_ys108), len(_zs108)
            _src108 = np.where(
                np.isin(_cid108, [0, 3, 4])
                & (np.sign(_p108[:, 0]) == _side108)
                & (np.abs(_p108[:, 0]) > 22)
                & (_p108[:, 1] > 1516) & (_p108[:, 1] < 1664)
                & (_p108[:, 2] > 4) & (_p108[:, 2] < 134))[0]
            _tree108 = _KD108(_p108[_src108][:, 1:3])
            _gp108 = np.zeros((_ny108, _nz108, 3))
            for _iy108, _y108 in enumerate(_ys108):
                for _iz108, _z108 in enumerate(_zs108):
                    _q108 = np.array([_y108, _z108])
                    _d108, _idx108 = _tree108.query(_q108, k=48)
                    _ww108 = np.exp(-0.5 * (_d108 / 7.5) ** 2)
                    _A108 = np.stack(
                        [np.ones_like(_d108),
                         _p108[_src108[_idx108], 1] - _y108,
                         _p108[_src108[_idx108], 2] - _z108], 1)
                    _Aw108 = _A108 * _ww108[:, None]
                    _coef108, *_ = np.linalg.lstsq(
                        _Aw108.T @ _A108 + np.diag([1e-6, 0.02, 0.02]),
                        _Aw108.T @ (_side108 * _p108[_src108[_idx108], 0]),
                        rcond=None)
                    _wavg108 = float((_ww108 * _side108
                                      * _p108[_src108[_idx108], 0]).sum()
                                     / _ww108.sum())
                    _x108 = float(_coef108[0])
                    if not np.isfinite(_x108) or abs(_x108 - _wavg108) > 8:
                        _x108 = _wavg108
                    _gp108[_iy108, _iz108] = [_side108 * _x108, _y108, _z108]
            for _it108 in range(3):
                _xg108 = np.abs(_gp108[:, :, 0]).copy()
                _avg108 = (np.roll(_xg108, 1, 0) + np.roll(_xg108, -1, 0)
                           + np.roll(_xg108, 1, 1)
                           + np.roll(_xg108, -1, 1)) / 4
                _gp108[1:-1, 1:-1, 0] = _side108 * (
                    _xg108[1:-1, 1:-1]
                    + 0.35 * (_avg108[1:-1, 1:-1] - _xg108[1:-1, 1:-1]))
            _Y108, _Z108 = np.meshgrid(_ys108, _zs108, indexing="ij")
            _jawm108 = (1 - ss(1552.0, 1610.0, _Y108)) * (1 - ss(62.0, 112.0, _Z108))
            _cheekm108 = (np.exp(-0.5 * ((_Y108 - 1628.0) / 26.0) ** 2)
                          * ss(30.0, 60.0, _Z108) * (1 - ss(104.0, 124.0, _Z108)))
            _inset108 = _jaw108 * _jawm108 + _cheek108 * _cheekm108
            _fd108 = np.minimum(
                np.minimum(_Y108 - 1538.0, 1642.0 - _Y108),
                np.minimum(_Z108 - 26.0, 112.0 - _Z108))
            _inset108 = _inset108 * ss(0, 8.0, _fd108)
            _gp108[:, :, 0] -= _side108 * _inset108
            _flat108 = _gp108.reshape(-1, 3)
            _gt108 = []
            for _iy108 in range(_ny108 - 1):
                for _iz108 in range(_nz108 - 1):
                    _a108 = _iy108 * _nz108 + _iz108
                    _b108 = _a108 + 1
                    _c108y = _a108 + _nz108
                    _d108y = _c108y + 1
                    _gt108 += ([(_a108, _b108, _c108y),
                                (_b108, _d108y, _c108y)]
                               if _side108 > 0 else
                               [(_a108, _c108y, _b108),
                                (_b108, _c108y, _d108y)])
            _gt108 = np.array(_gt108)
            _gn108 = np.zeros_like(_flat108)
            _fn108 = np.cross(
                _flat108[_gt108[:, 1]] - _flat108[_gt108[:, 0]],
                _flat108[_gt108[:, 2]] - _flat108[_gt108[:, 0]])
            for _k108 in range(3):
                np.add.at(_gn108, _gt108[:, _k108], _fn108)
            _gn108 /= np.maximum(
                np.linalg.norm(_gn108, axis=1, keepdims=True), 1e-12)
            if _gn108[:, 0].mean() * _side108 < 0:
                _gn108 = -_gn108
                _gt108 = _gt108[:, ::-1]
            _fe108 = ss(0, 8.0, _fd108).ravel()
            _flat108 = _flat108 + _gn108 * (
                (0.3 * _fe108 - 2.0 * (1 - _fe108))[:, None])
            _tree3108 = _KD108(_p108[_src108])
            _d108, _idx108 = _tree3108.query(_flat108, k=24)
            _ww108 = np.exp(-0.5 * (_d108 / 5.0) ** 2)
            _ww108 /= _ww108.sum(1, keepdims=True)
            def _inh108(_V108):
                return np.einsum("nk,nkd->nd", _ww108,
                                 _V108[_src108[_idx108]])
            def _gs108(_V108):
                _G108 = _V108.reshape(_ny108, _nz108, -1).copy()
                for _it108 in range(2):
                    _avg108 = (np.roll(_G108, 1, 0) + np.roll(_G108, -1, 0)
                               + np.roll(_G108, 1, 1)
                               + np.roll(_G108, -1, 1)) / 4
                    _G108[1:-1, 1:-1] += 0.4 * (
                        _avg108[1:-1, 1:-1] - _G108[1:-1, 1:-1])
                return _G108.reshape(-1, _V108.shape[1])
            _off108 = len(_p108) + sum(len(_x) for _x in _newp108)
            _newp108.append(_flat108)
            _newn108.append(_inh108(_n108))
            _newc108.append(_inh108(_c108))
            _newu0108.append(_inh108(_u0108))
            _newu1108.append(_inh108(_u1108))
            _Fg108 = np.maximum(_inh108(_F108), 0)
            _Fg108 /= _Fg108.sum(1, keepdims=True)
            _newF108.append(_Fg108)
            for _ti108, _D108 in enumerate(_dl108):
                _newd108[_ti108].append(_gs108(_inh108(_D108)))
            _newtr108.append(_gt108 + _off108)
        _P2108 = np.vstack([_p108] + _newp108)
        _alltr108 = np.vstack([_keep108] + _newtr108)
        _fn108 = np.cross(
            _P2108[_alltr108[:, 1]] - _P2108[_alltr108[:, 0]],
            _P2108[_alltr108[:, 2]] - _P2108[_alltr108[:, 0]])
        _gn108 = np.zeros_like(_P2108)
        for _k108 in range(3):
            np.add.at(_gn108, _alltr108[:, _k108], _fn108)
        _gn108 /= np.maximum(
            np.linalg.norm(_gn108, axis=1, keepdims=True), 1e-12)
        _sheet108 = _gn108[len(_p108):]
        _rad108 = _P2108[len(_p108):] - np.array([0, 1615, 15])
        _rad108 /= np.linalg.norm(_rad108, axis=1, keepdims=True)
        _sheet108[(_sheet108 * _rad108).sum(1) < 0] *= -1
        _inhn108 = np.vstack(_newn108)
        _inhn108 /= np.maximum(
            np.linalg.norm(_inhn108, axis=1, keepdims=True), 1e-12)
        _sheet108 = 0.6 * _sheet108 + 0.4 * _inhn108
        _sheet108 /= np.maximum(
            np.linalg.norm(_sheet108, axis=1, keepdims=True), 1e-12)
        _N2108 = np.vstack([_n108, _sheet108])
        _C2108 = np.vstack([_c108] + _newc108)
        _U0108 = np.vstack([_u0108] + _newu0108)
        _U1108 = np.vstack([_u1108] + _newu1108)
        _F2108 = np.vstack([_F108] + _newF108)
        _top108 = np.argsort(-_F2108, axis=1)[:,:4]
        _J2108 = np.array(_bones108)[_top108]
        _W2108 = np.take_along_axis(_F2108, _top108, 1)
        _W2108 /= _W2108.sum(1, keepdims=True)
        _J2108[:len(_p108)] = _j108
        _W2108[:len(_p108)] = _w108
        _mp108["attributes"]["POSITION"] = add_acc(
            (_P2108 / 1000.0).astype("f4"), "VEC3", 5126)
        _mp108["attributes"]["NORMAL"] = add_acc(
            _N2108.astype("f4"), "VEC3", 5126)
        _mp108["attributes"]["COLOR_0"] = add_acc(
            _C2108.astype("f4"), "VEC3", 5126)
        _mp108["attributes"]["TEXCOORD_0"] = add_acc(
            _U0108.astype("f4"), "VEC2", 5126)
        _mp108["attributes"]["TEXCOORD_1"] = add_acc(
            _U1108.astype("f4"), "VEC2", 5126)
        _jct108 = g["accessors"][
            _mp108["attributes"]["JOINTS_0"]]["componentType"]
        _jdt108 = {5121: "u1", 5123: "u2", 5125: "u4"}[_jct108]
        _mp108["attributes"]["JOINTS_0"] = add_acc(
            _J2108.astype(_jdt108), "VEC4", _jct108)
        _mp108["attributes"]["WEIGHTS_0"] = add_acc(
            _W2108.astype("f4"), "VEC4", 5126)
        for _ti108, _t108 in enumerate(_mp108["targets"]):
            _D2108 = np.vstack([_dl108[_ti108]] + _newd108[_ti108])
            _t108["POSITION"] = add_acc(
                (_D2108 / 1000.0).astype("f4"), "VEC3", 5126)
        _mp108["indices"] = add_acc(
            _alltr108.ravel().astype("u4"), "SCALAR", 5125)
        print("SIDE_JAW_RETOPO deleted", int(_del108.sum()),
              "verts", len(_p108), "->", len(_P2108),
              "tris", len(_tr108), "->", len(_alltr108))


if E("SIDE_JAW_RETOPO", 1.0):
    _side_jaw_retopo108()


# CHIN_MOUTH_RETOPO (2026-12-26, Lucas: boca melhor, queixo
# presente sem alargar dos lados, perfil feio). Dono medido:
# pele sob a boca/queixo sao cascas sobrepostas (comp5
# y1534-1588 z47-108, comp9 faixa rosa x+-22 y1589-1597
# z112-118, comp11/12 cantos, + grade lateral) lendo slab
# com notch preto sob a boca no 3-4 e queixo chato vertical
# no perfil (centro: labio z114-118, queixo z107-108 plano).
# boca.fonte (rim z116-134) intocada: nao move/comprime/
# recolore (teto selo). Retopologia central casca unica:
# apaga tris skin.face.003 centroide |x|<=36, y1532-1600,
# z>=56 (2087 tris) e costura grade x-42..42/y1524..1608
# passo 3,5, z por MLS linear sigma 6 de doadores externos
# (exclui cascas internas brancas comp4/8, z>42), perfil
# autorado: queixo +9 mm gaussiano centro (sigma x17/y13,
# nao alarga dos lados), recesso concavo -10 sob labio
# inferior (y1570), labio pele -3 (y1591); cor/UV/pesos/
# deltas herdados gaussiana kNN (deltas suavizados grade),
# normais geometricas mistura 0,4 herdada, borda -2 feather
# 9, interior +0,3. Variantes: B chin6/recess5 limpa notch;
# C chin9/recess7/lip2 igual; D chin9/recess10/lip3 entrou
# (neutra perfil diff 1,47%, 3-4 0,88%, frente 0,56%,
# media/funda/retirada ~1,1%, notch 3-4 some, arco queixo
# le no perfil). Contato/selo runtime.
# HF_CHIN_MOUTH_RETOPO=0 reproduz b461879 (2fdf0ab4).
# Doses: HF_CHIN_MOUTH_CHIN_MM/_RECESS_MM/_LIP_MM.
def _chin_mouth_retopo109():
    from collections import Counter as _Ctr109
    from scipy.spatial import cKDTree as _KD109
    _chin109 = E("CHIN_MOUTH_CHIN_MM", 9.0)
    _rec109 = E("CHIN_MOUTH_RECESS_MM", 10.0)
    _lip109 = E("CHIN_MOUTH_LIP_MM", 3.0)
    for _mp in g["meshes"][HEAD]["primitives"]:
        _mn = g["materials"][_mp["material"]].get("name", "") if "material" in _mp else ""
        if _mn != "skin.face.003":
            continue
        p = acc(_mp["attributes"]["POSITION"]).astype(np.float64) * 1000.0
        nrm = acc(_mp["attributes"]["NORMAL"]).astype(np.float64)
        col = acc(_mp["attributes"]["COLOR_0"]).astype(np.float64)
        uv0 = acc(_mp["attributes"]["TEXCOORD_0"]).astype(np.float64)
        uv1 = acc(_mp["attributes"]["TEXCOORD_1"]).astype(np.float64)
        J = acc(_mp["attributes"]["JOINTS_0"]).astype(int)
        W = acc(_mp["attributes"]["WEIGHTS_0"]).astype(np.float64)
        tris = acc(_mp["indices"]).ravel().astype(np.int64).reshape(-1, 3)
        deltas = [acc(t["POSITION"]).astype(np.float64) * 1000.0 for t in _mp["targets"]]
        par = list(range(len(p)))
        def find(a):
            while par[a] != a:
                par[a] = par[par[a]]; a = par[a]
            return a
        for a, b, c in tris:
            for u, v in ((a, b), (b, c)):
                ru, rv = find(u), find(v)
                if ru != rv: par[ru] = rv
        comp = _Ctr109(find(i) for i in range(len(p)))
        roots = sorted(comp, key=lambda r: -comp[r])
        cid = np.array([roots.index(find(i)) if find(i) in roots[:12] else 99 for i in range(len(p))])
        cen = p[tris].mean(1)
        dele = (np.abs(cen[:,0]) <= 36.0) & (cen[:,1] >= 1532.0) & (cen[:,1] <= 1600.0) & (cen[:,2] >= 56.0)
        keep = tris[~dele]
        bones = sorted(set(J.ravel().tolist())); bidx = {b: i for i, b in enumerate(bones)}
        F = np.zeros((len(p), len(bones)))
        for k in range(4): F[np.arange(len(p)), [bidx[j] for j in J[:,k]]] += W[:,k]
        xs = np.arange(-42., 42.01, 3.5); ys = np.arange(1524., 1608.01, 3.5)
        nx, ny = len(xs), len(ys)
        src = np.where((~np.isin(cid, [4, 8])) & (np.abs(p[:,0]) < 58) & (p[:,1] > 1504) & (p[:,1] < 1630) & (p[:,2] > 42))[0]
        tree = _KD109(p[src][:,:2])
        gp = np.zeros((ny, nx, 3))
        for iy, y in enumerate(ys):
            for ix, x in enumerate(xs):
                d, idx = tree.query(np.array([x, y]), k=56)
                w = np.exp(-0.5 * (d / 6.0) ** 2)
                A = np.stack([np.ones_like(d), p[src[idx],0] - x, p[src[idx],1] - y], 1)
                Aw = A * w[:,None]
                coef, *_ = np.linalg.lstsq(Aw.T @ A + np.diag([1e-6, 0.02, 0.02]), Aw.T @ p[src[idx],2], rcond=None)
                wavg = float((w * p[src[idx],2]).sum() / w.sum()); z = float(coef[0])
                if not np.isfinite(z) or abs(z - wavg) > 9: z = wavg
                gp[iy, ix] = [x, y, z]
        for _ in range(3):
            zg = gp[:,:,2].copy()
            avg = (np.roll(zg,1,0) + np.roll(zg,-1,0) + np.roll(zg,1,1) + np.roll(zg,-1,1)) / 4
            gp[1:-1,1:-1,2] = zg[1:-1,1:-1] + 0.35 * (avg[1:-1,1:-1] - zg[1:-1,1:-1])
        X, Y = np.meshgrid(xs, ys)
        fd = np.minimum(np.minimum(X + 42., 42. - X), np.minimum(Y - 1524., 1608. - Y))
        fe = ss(0, 9.0, fd)
        chinm = np.exp(-0.5 * ((Y - 1546) / 13) ** 2) * np.exp(-0.5 * (X / 17) ** 2)
        recessm = np.exp(-0.5 * ((Y - 1570) / 9) ** 2) * np.exp(-0.5 * (X / 20) ** 2)
        lipm = np.exp(-0.5 * ((Y - 1591) / 7) ** 2) * np.exp(-0.5 * (X / 22) ** 2)
        gp[:,:,2] += (_chin109 * chinm - _rec109 * recessm - _lip109 * lipm) * fe
        flat = gp.reshape(-1, 3)
        gt = []
        for iy in range(ny - 1):
            for ix in range(nx - 1):
                a = iy * nx + ix; b = a + 1; c = a + nx; dd = c + 1
                gt += [(a, c, b), (b, c, dd)]
        gt = np.array(gt)
        gn = np.zeros_like(flat)
        fn = np.cross(flat[gt[:,1]] - flat[gt[:,0]], flat[gt[:,2]] - flat[gt[:,0]])
        for k in range(3): np.add.at(gn, gt[:,k], fn)
        gn /= np.maximum(np.linalg.norm(gn, axis=1, keepdims=True), 1e-12)
        if gn[:,2].mean() < 0: gn = -gn; gt = gt[:,::-1]
        flat = flat + gn * ((0.3 * fe.ravel() - 2.0 * (1 - fe.ravel()))[:,None])
        tree3 = _KD109(p[src]); d, idx = tree3.query(flat, k=24)
        w = np.exp(-0.5 * (d / 5.0) ** 2); w /= w.sum(1, keepdims=True)
        def inh(V): return np.einsum('nk,nkd->nd', w, V[src[idx]])
        def gs(V):
            G = V.reshape(ny, nx, -1).copy()
            for _ in range(2):
                avg = (np.roll(G,1,0) + np.roll(G,-1,0) + np.roll(G,1,1) + np.roll(G,-1,1)) / 4
                G[1:-1,1:-1] += 0.4 * (avg[1:-1,1:-1] - G[1:-1,1:-1])
            return G.reshape(-1, V.shape[1])
        newp = [flat]; newn = [inh(nrm)]; newc = [inh(col)]
        newu0 = [inh(uv0)]; newu1 = [inh(uv1)]
        Fg = np.maximum(inh(F), 0); Fg /= Fg.sum(1, keepdims=True); newF = [Fg]
        newd = [[gs(inh(D))] for D in deltas]
        newtr = [gt + len(p)]
        P2 = np.vstack([p] + newp); alltr = np.vstack([keep] + newtr)
        fn = np.cross(P2[alltr[:,1]] - P2[alltr[:,0]], P2[alltr[:,2]] - P2[alltr[:,0]])
        gn2 = np.zeros_like(P2)
        for k in range(3): np.add.at(gn2, alltr[:,k], fn)
        gn2 /= np.maximum(np.linalg.norm(gn2, axis=1, keepdims=True), 1e-12)
        sheet = gn2[len(p):]
        rad = P2[len(p):] - np.array([0, 1580, 10]); rad /= np.linalg.norm(rad, axis=1, keepdims=True)
        sheet[(sheet * rad).sum(1) < 0] *= -1
        inhn = np.vstack(newn); inhn /= np.maximum(np.linalg.norm(inhn, axis=1, keepdims=True), 1e-12)
        sheet = 0.6 * sheet + 0.4 * inhn
        sheet /= np.maximum(np.linalg.norm(sheet, axis=1, keepdims=True), 1e-12)
        N2 = np.vstack([nrm, sheet]); C2 = np.vstack([col] + newc)
        U0 = np.vstack([uv0] + newu0); U1 = np.vstack([uv1] + newu1); F2 = np.vstack([F] + newF)
        top = np.argsort(-F2, axis=1)[:,:4]; J2 = np.array(bones)[top]
        W2 = np.take_along_axis(F2, top, 1); W2 /= W2.sum(1, keepdims=True)
        J2[:len(p)] = J; W2[:len(p)] = W
        _mp["attributes"]["POSITION"] = add_acc((P2 / 1000.0).astype("f4"), "VEC3", 5126)
        _mp["attributes"]["NORMAL"] = add_acc(N2.astype("f4"), "VEC3", 5126)
        _mp["attributes"]["COLOR_0"] = add_acc(C2.astype("f4"), "VEC3", 5126)
        _mp["attributes"]["TEXCOORD_0"] = add_acc(U0.astype("f4"), "VEC2", 5126)
        _mp["attributes"]["TEXCOORD_1"] = add_acc(U1.astype("f4"), "VEC2", 5126)
        jct = g["accessors"][_mp["attributes"]["JOINTS_0"]]["componentType"]
        jdt = {5121: "u1", 5123: "u2", 5125: "u4"}[jct]
        _mp["attributes"]["JOINTS_0"] = add_acc(J2.astype(jdt), "VEC4", jct)
        _mp["attributes"]["WEIGHTS_0"] = add_acc(W2.astype("f4"), "VEC4", 5126)
        for ti, t in enumerate(_mp["targets"]):
            D2 = np.vstack([deltas[ti]] + newd[ti])
            t["POSITION"] = add_acc((D2 / 1000.0).astype("f4"), "VEC3", 5126)
        _mp["indices"] = add_acc(alltr.ravel().astype("u4"), "SCALAR", 5125)
        print("CHIN_MOUTH_RETOPO deleted", int(dele.sum()), "verts", len(p), "->", len(P2), "tris", len(tris), "->", len(alltr))


if E("CHIN_MOUTH_RETOPO", 1.0):
    _chin_mouth_retopo109()

# TEMPLE_RETOPO (2026-12-26, Lucas: perfil feio, testa larga;
# manter redondinha sem bochechuda). Dono: placa traseira/
# temporal do perfil blow = cascas comp1/2 (x+-54..65
# y1632-1690 z34-72, cor mais escura) + comp0 lateral
# sobrepostas com dobras/degraus acima da grade SIDE_JAW
# (que para em y1642). Retopologia temporal casca unica:
# apaga tris centroide |x|>=48, y1632-1696, z30-90 (6176,
# maioria camadas densas duplicadas) e costura grade
# y1626-1702 passo 4 / z24-96 passo 4,5 por lado, x por MLS
# sigma 7 das cascas 0/1/2/6/8, arco temporal autorado
# inset 7 mm (gaussiana y1672, tras) + 3 mm bochecha alta
# -- testa nao larga, largura maxima da bochecha preservada,
# frente intacta; cor herdada so de comp0/6/8 (comp1/2
# escura = mancha cinza, varF rejeitada), UV/pesos/deltas
# kNN suavizados, normais geometricas 0,4 herdada, borda
# -2 feather 8, interior +0,3. Variantes rejeitadas na
# rodada: harmonizar skin.face.004 (diff 0,04%), apagar
# cascas <100 (buracos), inset mandibula/tempora dose
# (esqueletico), grade queixo estendida ao pescoco (coluna/
# espinho), jaw11/cheek4 (igual, dose maior). VarG entrou:
# blow perfil diff 1,62-1,82%, neutra frente 0,15%, 3-4
# 0,37%, placa temporal lisa em arco no perfil.
# Contato/selo runtime; boca.fonte/olho/queixo intocados.
# HF_TEMPLE_RETOPO=0 reproduz c9542ac (74adb327).
# Doses: HF_TEMPLE_MM / HF_TEMPLE_CHEEK_MM.
def _temple_retopo110():
    from collections import Counter as _Ctr110
    from scipy.spatial import cKDTree as _KD110
    _jaw110 = E("TEMPLE_MM", 7.0)
    _cheek110 = E("TEMPLE_CHEEK_MM", 3.0)
    for _mp110 in g["meshes"][HEAD]["primitives"]:
        _mn110 = g["materials"][_mp110["material"]].get(
            "name", "") if "material" in _mp110 else ""
        if _mn110 != "skin.face.003":
            continue
        _p110 = acc(_mp110["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _n110 = acc(_mp110["attributes"]["NORMAL"]).astype(np.float64)
        _c110 = acc(_mp110["attributes"]["COLOR_0"]).astype(np.float64)
        _u0110 = acc(_mp110["attributes"]["TEXCOORD_0"]).astype(np.float64)
        _u1110 = acc(_mp110["attributes"]["TEXCOORD_1"]).astype(np.float64)
        _j110 = acc(_mp110["attributes"]["JOINTS_0"]).astype(int)
        _w110 = acc(_mp110["attributes"]["WEIGHTS_0"]).astype(np.float64)
        _tr110 = acc(_mp110["indices"]).ravel().astype(
            np.int64).reshape(-1, 3)
        _dl110 = [acc(_t110["POSITION"]).astype(np.float64) * 1000.0
                  for _t110 in _mp110["targets"]]
        _par110 = list(range(len(_p110)))
        def _find110(_a110):
            while _par110[_a110] != _a110:
                _par110[_a110] = _par110[_par110[_a110]]
                _a110 = _par110[_a110]
            return _a110
        for _a110, _b110, _c110x in _tr110:
            for _u110, _v110 in ((_a110, _b110), (_b110, _c110x)):
                _ru110, _rv110 = _find110(_u110), _find110(_v110)
                if _ru110 != _rv110:
                    _par110[_ru110] = _rv110
        _comp110 = _Ctr110(_find110(_i110) for _i110 in range(len(_p110)))
        _roots110 = sorted(_comp110, key=lambda _r: -_comp110[_r])
        _cid110 = np.array([
            _roots110.index(_find110(_i110))
            if _find110(_i110) in _roots110[:12] else 99
            for _i110 in range(len(_p110))])
        _cen110 = _p110[_tr110].mean(1)
        _del110 = ((np.abs(_cen110[:, 0]) >= 48.0)
                   & (_cen110[:, 1] >= 1632.0)
                   & (_cen110[:, 1] <= 1696.0)
                   & (_cen110[:, 2] >= 30.0)
                   & (_cen110[:, 2] <= 90.0))
        _keep110 = _tr110[~_del110]
        _bones110 = sorted(set(_j110.ravel().tolist()))
        _bidx110 = {_b: _i for _i, _b in enumerate(_bones110)}
        _F110 = np.zeros((len(_p110), len(_bones110)))
        for _k110 in range(4):
            _F110[np.arange(len(_p110)),
                  [_bidx110[_j] for _j in _j110[:, _k110]]] += _w110[:, _k110]
        _newp110 = []; _newn110 = []; _newc110 = []
        _newu0110 = []; _newu1110 = []; _newF110 = []
        _newd110 = [[] for _ in _dl110]; _newtr110 = []
        for _side110 in (1, -1):
            _ys110 = np.arange(1626.0, 1702.01, 4.0)
            _zs110 = np.arange(24.0, 96.01, 4.5)
            _ny110, _nz110 = len(_ys110), len(_zs110)
            _src110 = np.where(
                np.isin(_cid110, [0, 1, 2, 6, 8])
                & (np.sign(_p110[:, 0]) == _side110)
                & (np.abs(_p110[:, 0]) > 22)
                & (_p110[:, 1] > 1604) & (_p110[:, 1] < 1724)
                & (_p110[:, 2] > 2) & (_p110[:, 2] < 118))[0]
            _tree110 = _KD110(_p110[_src110][:, 1:3])
            _gp110 = np.zeros((_ny110, _nz110, 3))
            for _iy110, _y110 in enumerate(_ys110):
                for _iz110, _z110 in enumerate(_zs110):
                    _q110 = np.array([_y110, _z110])
                    _d110, _idx110 = _tree110.query(_q110, k=48)
                    _ww110 = np.exp(-0.5 * (_d110 / 7.0) ** 2)
                    _A110 = np.stack(
                        [np.ones_like(_d110),
                         _p110[_src110[_idx110], 1] - _y110,
                         _p110[_src110[_idx110], 2] - _z110], 1)
                    _Aw110 = _A110 * _ww110[:, None]
                    _coef110, *_ = np.linalg.lstsq(
                        _Aw110.T @ _A110 + np.diag([1e-6, 0.02, 0.02]),
                        _Aw110.T @ (_side110 * _p110[_src110[_idx110], 0]),
                        rcond=None)
                    _wavg110 = float((_ww110 * _side110
                                      * _p110[_src110[_idx110], 0]).sum()
                                     / _ww110.sum())
                    _x110 = float(_coef110[0])
                    if not np.isfinite(_x110) or abs(_x110 - _wavg110) > 8:
                        _x110 = _wavg110
                    _gp110[_iy110, _iz110] = [_side110 * _x110, _y110, _z110]
            for _it110 in range(3):
                _xg110 = np.abs(_gp110[:, :, 0]).copy()
                _avg110 = (np.roll(_xg110, 1, 0) + np.roll(_xg110, -1, 0)
                           + np.roll(_xg110, 1, 1)
                           + np.roll(_xg110, -1, 1)) / 4
                _gp110[1:-1, 1:-1, 0] = _side110 * (
                    _xg110[1:-1, 1:-1]
                    + 0.35 * (_avg110[1:-1, 1:-1] - _xg110[1:-1, 1:-1]))
            _Y110, _Z110 = np.meshgrid(_ys110, _zs110, indexing="ij")
            _jawm110 = (np.exp(-0.5 * ((_Y110 - 1672.0) / 36.0) ** 2)
                        * (1 - ss(58.0, 98.0, _Z110)))
            _cheekm110 = (np.exp(-0.5 * ((_Y110 - 1642.0) / 24.0) ** 2)
                          * ss(24.0, 48.0, _Z110) * (1 - ss(78.0, 96.0, _Z110)))
            _inset110 = _jaw110 * _jawm110 + _cheek110 * _cheekm110
            _fd110 = np.minimum(
                np.minimum(_Y110 - 1626.0, 1702.0 - _Y110),
                np.minimum(_Z110 - 24.0, 96.0 - _Z110))
            _inset110 = _inset110 * ss(0, 8.0, _fd110)
            _gp110[:, :, 0] -= _side110 * _inset110
            _flat110 = _gp110.reshape(-1, 3)
            _gt110 = []
            for _iy110 in range(_ny110 - 1):
                for _iz110 in range(_nz110 - 1):
                    _a110 = _iy110 * _nz110 + _iz110
                    _b110 = _a110 + 1
                    _c110y = _a110 + _nz110
                    _d110y = _c110y + 1
                    _gt110 += ([(_a110, _b110, _c110y),
                                (_b110, _d110y, _c110y)]
                               if _side110 > 0 else
                               [(_a110, _c110y, _b110),
                                (_b110, _c110y, _d110y)])
            _gt110 = np.array(_gt110)
            _gn110 = np.zeros_like(_flat110)
            _fn110 = np.cross(
                _flat110[_gt110[:, 1]] - _flat110[_gt110[:, 0]],
                _flat110[_gt110[:, 2]] - _flat110[_gt110[:, 0]])
            for _k110 in range(3):
                np.add.at(_gn110, _gt110[:, _k110], _fn110)
            _gn110 /= np.maximum(
                np.linalg.norm(_gn110, axis=1, keepdims=True), 1e-12)
            if _gn110[:, 0].mean() * _side110 < 0:
                _gn110 = -_gn110
                _gt110 = _gt110[:, ::-1]
            _fe110 = ss(0, 8.0, _fd110).ravel()
            _flat110 = _flat110 + _gn110 * (
                (0.3 * _fe110 - 2.0 * (1 - _fe110))[:, None])
            _tree3110 = _KD110(_p110[_src110])
            _d110, _idx110 = _tree3110.query(_flat110, k=24)
            _ww110 = np.exp(-0.5 * (_d110 / 5.0) ** 2)
            _ww110 /= _ww110.sum(1, keepdims=True)
            def _inh110(_V110):
                return np.einsum("nk,nkd->nd", _ww110,
                                 _V110[_src110[_idx110]])
            def _gs110(_V110):
                _G110 = _V110.reshape(_ny110, _nz110, -1).copy()
                for _it110 in range(2):
                    _avg110 = (np.roll(_G110, 1, 0) + np.roll(_G110, -1, 0)
                               + np.roll(_G110, 1, 1)
                               + np.roll(_G110, -1, 1)) / 4
                    _G110[1:-1, 1:-1] += 0.4 * (
                        _avg110[1:-1, 1:-1] - _G110[1:-1, 1:-1])
                return _G110.reshape(-1, _V110.shape[1])
            _off110 = len(_p110) + sum(len(_x) for _x in _newp110)
            _newp110.append(_flat110)
            _newn110.append(_inh110(_n110))
            _src2110 = np.where(
                np.isin(_cid110, [0, 6, 8])
                & (np.sign(_p110[:, 0]) == _side110)
                & (np.abs(_p110[:, 0]) > 22)
                & (_p110[:, 1] > 1604) & (_p110[:, 1] < 1724)
                & (_p110[:, 2] > 2) & (_p110[:, 2] < 118))[0]
            _d2110, _idx2110 = _KD110(_p110[_src2110]).query(
                _flat110, k=24)
            _ww2110 = np.exp(-0.5 * (_d2110 / 5.0) ** 2)
            _ww2110 /= _ww2110.sum(1, keepdims=True)
            _newc110.append(np.einsum(
                "nk,nkd->nd", _ww2110, _c110[_src2110[_idx2110]]))
            _newu0110.append(_inh110(_u0110))
            _newu1110.append(_inh110(_u1110))
            _Fg110 = np.maximum(_inh110(_F110), 0)
            _Fg110 /= _Fg110.sum(1, keepdims=True)
            _newF110.append(_Fg110)
            for _ti110, _D110 in enumerate(_dl110):
                _newd110[_ti110].append(_gs110(_inh110(_D110)))
            _newtr110.append(_gt110 + _off110)
        _P2110 = np.vstack([_p110] + _newp110)
        _alltr110 = np.vstack([_keep110] + _newtr110)
        _fn110 = np.cross(
            _P2110[_alltr110[:, 1]] - _P2110[_alltr110[:, 0]],
            _P2110[_alltr110[:, 2]] - _P2110[_alltr110[:, 0]])
        _gn110 = np.zeros_like(_P2110)
        for _k110 in range(3):
            np.add.at(_gn110, _alltr110[:, _k110], _fn110)
        _gn110 /= np.maximum(
            np.linalg.norm(_gn110, axis=1, keepdims=True), 1e-12)
        _sheet110 = _gn110[len(_p110):]
        _rad110 = _P2110[len(_p110):] - np.array([0, 1615, 15])
        _rad110 /= np.linalg.norm(_rad110, axis=1, keepdims=True)
        _sheet110[(_sheet110 * _rad110).sum(1) < 0] *= -1
        _inhn110 = np.vstack(_newn110)
        _inhn110 /= np.maximum(
            np.linalg.norm(_inhn110, axis=1, keepdims=True), 1e-12)
        _sheet110 = 0.6 * _sheet110 + 0.4 * _inhn110
        _sheet110 /= np.maximum(
            np.linalg.norm(_sheet110, axis=1, keepdims=True), 1e-12)
        _N2110 = np.vstack([_n110, _sheet110])
        _C2110 = np.vstack([_c110] + _newc110)
        _U0110 = np.vstack([_u0110] + _newu0110)
        _U1110 = np.vstack([_u1110] + _newu1110)
        _F2110 = np.vstack([_F110] + _newF110)
        _top110 = np.argsort(-_F2110, axis=1)[:,:4]
        _J2110 = np.array(_bones110)[_top110]
        _W2110 = np.take_along_axis(_F2110, _top110, 1)
        _W2110 /= _W2110.sum(1, keepdims=True)
        _J2110[:len(_p110)] = _j110
        _W2110[:len(_p110)] = _w110
        _mp110["attributes"]["POSITION"] = add_acc(
            (_P2110 / 1000.0).astype("f4"), "VEC3", 5126)
        _mp110["attributes"]["NORMAL"] = add_acc(
            _N2110.astype("f4"), "VEC3", 5126)
        _mp110["attributes"]["COLOR_0"] = add_acc(
            _C2110.astype("f4"), "VEC3", 5126)
        _mp110["attributes"]["TEXCOORD_0"] = add_acc(
            _U0110.astype("f4"), "VEC2", 5126)
        _mp110["attributes"]["TEXCOORD_1"] = add_acc(
            _U1110.astype("f4"), "VEC2", 5126)
        _jct110 = g["accessors"][
            _mp110["attributes"]["JOINTS_0"]]["componentType"]
        _jdt110 = {5121: "u1", 5123: "u2", 5125: "u4"}[_jct110]
        _mp110["attributes"]["JOINTS_0"] = add_acc(
            _J2110.astype(_jdt110), "VEC4", _jct110)
        _mp110["attributes"]["WEIGHTS_0"] = add_acc(
            _W2110.astype("f4"), "VEC4", 5126)
        for _ti110, _t110 in enumerate(_mp110["targets"]):
            _D2110 = np.vstack([_dl110[_ti110]] + _newd110[_ti110])
            _t110["POSITION"] = add_acc(
                (_D2110 / 1000.0).astype("f4"), "VEC3", 5126)
        _mp110["indices"] = add_acc(
            _alltr110.ravel().astype("u4"), "SCALAR", 5125)
        print("TEMPLE_RETOPO deleted", int(_del110.sum()),
              "verts", len(_p110), "->", len(_P2110),
              "tris", len(_tr110), "->", len(_alltr110))


if E("TEMPLE_RETOPO", 1.0):
    _temple_retopo110()

# LOWER_SLIM (2026-12-26, Lucas: rosto gordo embaixo; reduzir
# terco inferior sem alargar queixo dos lados, manter redondo,
# sem taper esqueletico). Geometria pura: inset lateral
# gaussiano y1562 sigma34 (9 mm) nas cascas skin.face.003/.004,
# centro do queixo |x|<18 preservado, largura maxima da
# bochecha (y>1610) quase intacta (67,1->65,5), largura baixa
# y1540-1590 61,5->55,0 mm, leve lift papada. Variantes
# renderizadas: 6 mm ganho menor; 9 mm entrou (neutra frente/
# 3-4 terco inferior menos gordo, queixo redondo presente,
# blow media/funda sem esqueletizar). Contato/selo runtime;
# boca.fonte/olho intocados. HF_LOWER_SLIM=0 reproduz 3d091ff
# (1ddfefff). Dose: HF_LOWER_SLIM_MM.
def _lower_slim111():
    _mm111 = E("LOWER_SLIM_MM", 9.0)
    for _mp111 in g["meshes"][HEAD]["primitives"]:
        _mn111 = g["materials"][_mp111["material"]].get(
            "name", "") if "material" in _mp111 else ""
        if _mn111 not in ("skin.face.003", "skin.face.004"):
            continue
        _p111 = acc(_mp111["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _ax111 = np.abs(_p111[:, 0])
        _w111 = (ss(18, 38, _ax111)
                 * np.exp(-0.5 * ((_p111[:, 1] - 1562.0) / 34.0) ** 2)
                 * (1 - 0.55 * ss(88, 112, _p111[:, 2]))
                 * ss(1508, 1532, _p111[:, 1]))
        _p111[:, 0] -= np.sign(_p111[:, 0]) * _mm111 * _w111
        _p111[:, 1] += 0.18 * _mm111 * _w111 * ss(1580, 1540, _p111[:, 1])
        _mp111["attributes"]["POSITION"] = add_acc(
            (_p111 / 1000.0).astype("f4"), "VEC3", 5126)
        print("LOWER_SLIM", _mn111, "moved",
              int((_w111 > 0.05).sum()))


if E("LOWER_SLIM", 1.0):
    _lower_slim111()

# LOWER_ESCADA (2026-12-26, Lucas: rosto gordo embaixo, perfil
# feio, "escada largura queixo bochecha uniforme curva continua
# sem degrau"). Medido em 36fba1a (xmax skin.face.003/.004 por
# y): plato 1530-1540 (37,5->38,4), salto 1550 (+5,0), plato
# bochecha 1610-1640 (64,9->64,6); largura na boca y1590 59,0
# quase a maxima 65,5 = terco inferior gordo. Geometria pura:
# remapeia xmax(y) por ancoras para escada uniforme (x escalado
# proporcional, centro preservado, queixo nao alarga nem avanca,
# maxima da bochecha preservada 65,5->64,8): xmax 28,7@1530 ->
# 36,5@1550 -> 44,5@1570 -> 52,3@1590 -> 61,3@1610 -> 64,8@1630,
# passos 2,3-4,6 mm/10mm sem plato/salto. Blush segue o campo.
# Perfil: recessao z lateral-frontal 7 mm (gauss y1558 sigma48,
# |x|>18, z>65) curva a placa inferior de volta ao pescoco sem
# avancar/recolher o centro do queixo. Variantes renderizadas:
# moderada (ganho menor) e escada sem recessao (perfil placa
# igual) rejeitadas; escada+recessao entrou (neutra frente/3-4
# terco inferior visivelmente menos gordo em curva continua,
# blow media/funda sem esqueletizar, selo igual). Contato/selo
# runtime; boca.fonte/olho intocados. HF_LOWER_ESCADA=0
# reproduz 36fba1a (d9e1837a). Dose: HF_LOWER_ESCADA_ZREC_MM.
def _lower_escada112():
    _zrec112 = E("LOWER_ESCADA_ZREC_MM", 7.0)
    _cy112 = np.array([1515, 1525, 1535, 1545, 1555, 1565, 1575,
                       1585, 1595, 1605, 1615, 1625, 1635, 1645,
                       1660], float)
    _cx112 = np.array([21.8, 40.0, 37.5, 38.4, 43.4, 47.4, 51.2,
                       54.6, 59.0, 62.7, 64.9, 65.4, 65.5, 64.6,
                       61.9])
    _tx112 = np.array([16, 26, 30, 33, 36.5, 40, 44, 48, 52, 56,
                       60, 63, 65, 64.6, 61.9], float)
    for _mp112 in g["meshes"][HEAD]["primitives"]:
        _mn112 = g["materials"][_mp112["material"]].get(
            "name", "") if "material" in _mp112 else ""
        if _mn112 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush"):
            continue
        _p112 = acc(_mp112["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _f112 = np.interp(_p112[:, 1], _cy112, _tx112 / _cx112,
                          left=1.0, right=1.0)
        _f112 = 1 + (_f112 - 1) * ss(1506, 1520, _p112[:, 1])
        _p2112 = _p112.copy()
        _p2112[:, 0] = _p112[:, 0] * _f112
        _w112 = (ss(18, 38, np.abs(_p112[:, 0]))
                 * np.exp(-0.5 * ((_p112[:, 1] - 1558.0) / 48.0) ** 2)
                 * ss(65, 100, _p112[:, 2]))
        _p2112[:, 2] -= _zrec112 * _w112
        _mp112["attributes"]["POSITION"] = add_acc(
            (_p2112 / 1000.0).astype("f4"), "VEC3", 5126)
        print("LOWER_ESCADA", _mn112, "moved",
              int((np.abs(_f112 - 1) > 0.01).sum()))


if E("LOWER_ESCADA", 1.0):
    _lower_escada112()


# UNIFORM_OVAL (2026-12-26, Lucas sobre da00032: "parece ter uma
# escada agora do queixo pra bochecha de largura? Era pra estar
# tudo uniforme"). Sonda xmax(y) skin.face.003 em da00032:
# plato queixo 26,2@1520->30,0@1540, salto +5,1@1550, rampa
# reta +3,6..4,9/10mm ate 62,0@1620, canto p/ plato bochecha
# 64,8@1630-1640 = tres patamares (LOWER_ESCADA linearizou).
# Geometria pura: remapeia xmax(y) p/ curva convexa suave
# (Catmull-Rom nas razoes, sem canto de ancora): 34,7@1520 ->
# 40,0@1540 -> 46,9@1560 -> 52,1@1580 -> 56,3@1600 ->
# 60,7@1620 -> 62,6@1640, passos decrescendo 4,6->0,3,
# patamares fundidos, boca mais estreita que bochecha, maxima
# 64,8->62,6 (sem bochechuda/testa larga), queixo presente sem
# avancar, blush segue. Variantes: U1/U3 ganho menor (patamar
# fica), U4 entrou. Contato/selo runtime; boca.fonte/olho
# intocados. HF_UNIFORM_OVAL=0 reproduz da00032 (b13491e3).
def _uniform_oval113():
    _ys113 = np.array([1510, 1520, 1530, 1540, 1550, 1560, 1570,
                       1580, 1590, 1600, 1610, 1620, 1630, 1640,
                       1655, 1670], float)
    _cur113 = np.array([24, 26.2, 28.7, 30.0, 35.1, 38.5, 42.1,
                        46.1, 50.1, 54.4, 59.3, 62.0, 64.8, 64.8,
                        62.5, 57.1])
    _tgt113 = np.array([28, 34, 38.5, 41.5, 44.5, 47.5, 50.3, 53,
                        55.5, 57.8, 59.8, 61.2, 62.2, 62.8, 61.5,
                        57.1])
    _r113 = _tgt113 / _cur113
    for _mp113 in g["meshes"][HEAD]["primitives"]:
        _mn113 = g["materials"][_mp113["material"]].get(
            "name", "") if "material" in _mp113 else ""
        if _mn113 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush"):
            continue
        _p113 = acc(_mp113["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _x113 = np.interp(_p113[:, 1], _ys113,
                          np.arange(len(_ys113)))
        _i113 = np.clip(np.floor(_x113).astype(int), 0,
                        len(_ys113) - 2)
        _t113 = _x113 - _i113
        _rr113 = np.concatenate([[_r113[0]], _r113, [_r113[-1]]])
        _f113 = 0.5 * ((2 * _rr113[_i113 + 1])
                       + (-_rr113[_i113] + _rr113[_i113 + 2]) * _t113
                       + (2 * _rr113[_i113] - 5 * _rr113[_i113 + 1]
                          + 4 * _rr113[_i113 + 2]
                          - _rr113[_i113 + 3]) * _t113 ** 2
                       + (-_rr113[_i113] + 3 * _rr113[_i113 + 1]
                          - 3 * _rr113[_i113 + 2]
                          + _rr113[_i113 + 3]) * _t113 ** 3)
        _f113 = np.where(_p113[:, 1] <= _ys113[0], _r113[0],
                         np.where(_p113[:, 1] >= _ys113[-1], 1.0,
                                  _f113))
        _f113 = 1 + (_f113 - 1) * ss(1504, 1518, _p113[:, 1])
        _p2113 = _p113.copy()
        _p2113[:, 0] = _p113[:, 0] * _f113
        _mp113["attributes"]["POSITION"] = add_acc(
            (_p2113 / 1000.0).astype("f4"), "VEC3", 5126)
        print("UNIFORM_OVAL", _mn113, "xmax",
              round(float(np.abs(_p113[:, 0]).max()), 1), "->",
              round(float(np.abs(_p2113[:, 0]).max()), 1))


if E("UNIFORM_OVAL", 1.0):
    _uniform_oval113()


# FACE_SHORT2 (2026-12-26, Lucas: rosto longo/gordo embaixo,
# perfil placa; residual pos-UNIFORM_OVAL sobre 6670385).
# Medido na fonte: olho y1645, boca y1590 (55 mm olho->boca),
# queixo y1523 (67 mm boca->queixo) -- terco inferior mais
# longo que o medio; largura maxima caiu 74,5->62,6 desde o
# FACE_SHORT (slim/oval) sem encurtar junto = coluna longa.
# Remap vertical coerente ancorado na boca y1590 (boca.fonte/
# lips/mouth/dentes/lingua/canal nao movem, selo/contato
# runtime intactos, largura intacta, queixo nao avanca nem
# alarga): acima olho/sobrancelha/nariz/blush/franja/coroa
# descem 9*tanh(dy/55), abaixo queixo/mandibula sobem
# 14*tanh(-dy/32) (queixo 1523->1536, boca->queixo 67->54);
# cabelo acompanha o mesmo remap; normais da pele
# recalculadas. Variantes renderizadas: S2 7/11 ganho menor
# rejeitada; S4 9/14 entrou (diff>12 neutra frente 9,57%
# perfil 8,60% 3-4 9,62%, media frente 13,27% perfil 11,2%,
# funda frente 13,21% perfil 10,02%, retirada 10,79%,
# raio-X 7,47%, opening 0,00%), sem achatar/esqueletizar.
# HF_FACE_SHORT2=0 reproduz 6670385 (87302c2d).
if E("FACE_SHORT2", 1.0):
    _up114 = E("FACE_SHORT2_UP_MM", 9.0)
    _dn114 = E("FACE_SHORT2_DOWN_MM", 14.0)

    def _remap114(_p):
        _mm = _p * 1000.0
        _dy = _mm[:, 1] - 1590.0
        _shift = np.where(_dy >= 0, -_up114 * np.tanh(_dy / 55.0),
                          _dn114 * np.tanh(-_dy / 32.0))
        _p[:, 1] = (_mm[:, 1] + _shift) / 1000.0
        return _shift

    _face114 = ("skin.face.003", "skin.face.004", "rosto.face_nose",
                "rosto.face_nose_tip", "rosto.blush",
                "rosto.olho.claude.socket", "rosto.olho.claude.eye",
                "rosto.olho.claude.lash", "rosto.olho.claude.brow")
    for _mp114 in g["meshes"][HEAD]["primitives"]:
        _mn114 = g["materials"][_mp114["material"]].get("name", "") \
            if "material" in _mp114 else ""
        if _mn114 not in _face114:
            continue
        _p114 = acc(_mp114["attributes"]["POSITION"]).astype(np.float64)
        _sh114 = _remap114(_p114)
        write_acc(_mp114["attributes"]["POSITION"], _p114.astype("f4"))
        if _mn114 == "skin.face.003" and "indices" in _mp114:
            _idx114 = acc(_mp114["indices"]).ravel().astype(np.int64)
            _fn114 = np.cross(_p114[_idx114[1::3]] - _p114[_idx114[0::3]],
                              _p114[_idx114[2::3]] - _p114[_idx114[0::3]])
            _nn114 = np.zeros_like(_p114)
            np.add.at(_nn114, _idx114[0::3], _fn114)
            np.add.at(_nn114, _idx114[1::3], _fn114)
            np.add.at(_nn114, _idx114[2::3], _fn114)
            _ln114 = np.linalg.norm(_nn114, axis=1, keepdims=True)
            _nn114 /= np.maximum(_ln114, 1e-12)
            _on114 = acc(_mp114["attributes"]["NORMAL"]).astype(np.float64)
            _use114 = _ln114[:, 0] > 1e-9
            _on114[_use114] = _nn114[_use114]
            write_acc(_mp114["attributes"]["NORMAL"], _on114.astype("f4"))
            print("FACE_SHORT2 normals", int(_use114.sum()))
        print("FACE_SHORT2", _mn114, "shift_mm",
              round(float(_sh114.min()), 1), round(float(_sh114.max()), 1))
    for _hm114 in (HAIRF, 9):
        for _mp114 in g["meshes"][_hm114]["primitives"]:
            if "POSITION" not in _mp114.get("attributes", {}):
                continue
            _p114 = acc(_mp114["attributes"]["POSITION"]).astype(np.float64)
            if len(_p114) == 0:
                continue
            _remap114(_p114)
            write_acc(_mp114["attributes"]["POSITION"], _p114.astype("f4"))
            print("FACE_SHORT2 cabelo mesh", _hm114)


# JAW_CONNECT (2026-12-26, Lucas: queixo/mandibula desconectados
# do rosto, rosto nao redondo como a referencia; perfil placa).
# Medido na fonte 36ef7ad: fundo do queixo disco chato y1536-38
# z55-67 x+-35, parede frontal salta z62@1540 -> z108@1555
# (blob desconectado), base da mandibula horizontal y~1550 de
# z20 a z110, canto lateral quadrado y~1570 |x|~46. Sondas:
# sem cabelo a placa piora (dono skin.face.003), esconder
# skin.face.004 nao muda. Campo analitico continuo (superficie
# unica queixo->mandibula->bochecha, sem escada/plato):
# canto da mandibula recolhe 16mm p/ dentro +0,75x p/ cima
# (gauss y1570 s24, lado/frente), parede do queixo recua 10mm
# (gauss y1562 s15, centro frontal; queixo nunca avanca nem
# alarga), canto traseiro-inferior sobe 14mm (diagonal do
# perfil). boca.fonte/lips/mouth/dentes/lingua/canal intocados,
# contato/selo/bochecha runtime. Variantes: lift traseiro so
# quase nada (cabelo cobre), smoothing laplaciano abre buracos
# pretos (rejeitado), canto10/queixo7 ganho menor, canto16/
# queixo10/lift14 entrou. HF_JAW_CONNECT=0 reproduz 36ef7ad
# (68ce1861).
if E("JAW_CONNECT", 1.0):
    _corner115 = E("JAW_CONNECT_CORNER_MM", 16.0)
    _chin115 = E("JAW_CONNECT_CHIN_MM", 10.0)
    _lift115 = E("JAW_CONNECT_LIFT_MM", 14.0)
    for _mp115 in g["meshes"][HEAD]["primitives"]:
        _mn115 = g["materials"][_mp115["material"]].get("name", "") \
            if "material" in _mp115 else ""
        if _mn115 not in ("skin.face.003", "skin.face.004"):
            continue
        _p115 = acc(_mp115["attributes"]["POSITION"]).astype(np.float64)
        _mm115 = _p115 * 1000.0
        _orig115 = _mm115.copy()
        _wc115 = (np.exp(-((_mm115[:, 1] - 1570.0) / 24.0) ** 2)
                  * ss(26, 48, np.abs(_mm115[:, 0]))
                  * ss(22, 52, _mm115[:, 2])
                  * (1 - ss(88, 118, _mm115[:, 2])))
        _mm115[:, 0] -= np.sign(_mm115[:, 0]) * _corner115 * _wc115
        _mm115[:, 1] += 0.75 * _corner115 * _wc115
        _mm115[:, 2] -= 0.25 * _corner115 * _wc115
        _wz115 = (np.exp(-((_mm115[:, 1] - 1562.0) / 15.0) ** 2)
                  * ss(82, 106, _mm115[:, 2])
                  * (1 - ss(14, 42, np.abs(_mm115[:, 0]))))
        _mm115[:, 2] -= _chin115 * _wz115
        _mm115[:, 1] += 0.3 * _chin115 * _wz115
        _wl115 = ((1 - ss(15, 75, _mm115[:, 2]))
                  * (1 - ss(1545, 1595, _mm115[:, 1]))
                  * ss(10, 35, np.abs(_mm115[:, 0])))
        _mm115[:, 1] += _lift115 * _wl115
        _p2115 = _mm115 / 1000.0
        _disp115 = np.linalg.norm(_mm115 - _orig115, axis=1)
        write_acc(_mp115["attributes"]["POSITION"], _p2115.astype("f4"))
        if "indices" in _mp115 and "NORMAL" in _mp115["attributes"]:
            _idx115 = acc(_mp115["indices"]).ravel().astype(np.int64)
            _fn115 = np.cross(_p2115[_idx115[1::3]] - _p2115[_idx115[0::3]],
                              _p2115[_idx115[2::3]] - _p2115[_idx115[0::3]])
            _nn115 = np.zeros_like(_p2115)
            np.add.at(_nn115, _idx115[0::3], _fn115)
            np.add.at(_nn115, _idx115[1::3], _fn115)
            np.add.at(_nn115, _idx115[2::3], _fn115)
            _ln115 = np.linalg.norm(_nn115, axis=1, keepdims=True)
            _nn115 /= np.maximum(_ln115, 1e-12)
            _on115 = acc(_mp115["attributes"]["NORMAL"]).astype(np.float64)
            _use115 = (_ln115[:, 0] > 1e-9) & (_disp115 > 0.3)
            _on115[_use115] = _nn115[_use115]
            write_acc(_mp115["attributes"]["NORMAL"], _on115.astype("f4"))
        print("JAW_CONNECT", _mn115, "disp_max_mm",
              round(float(_disp115.max()), 1), "n>2mm",
              int((_disp115 > 2).sum()))




# JAW_OVAL2 (2026-12-26, Lucas sobre 66fbf72: queixo/mandibula
# desconectados, rosto nao redondo; JAW_CONNECT foi sutil
# 0,66-1,69% e nao contou). Sonda xmax(y) skin.face.003 em
# 66fbf72: coluna 33,9@1540 34,9@1550 34,1@1560 36,5@1570,
# salto 47,3@1580 48,6@1590 54,1@1600 59,4@1610 62,6@1630 =
# queixo estreito desconectado da bochecha larga (FACE_SHORT2
# comprimiu o terco baixo sem reconstruir a curva de largura).
# Superficie unica: remapeia xmax(y) p/ oval convexa continua
# (Catmull-Rom nas razoes): 35@1540 38@1550 41@1560 44@1570
# 47,5@1580 50@1590 53@1600 56@1610 58@1620 59@1630 58,5@1640
# 57@1650 55,5@1660 55@1670 -- preenche a coluna do queixo,
# recolhe o pico da bochecha (buchechuda), passos ~3mm/10mm
# decrescendo, sem plato/salto/escada. Fundo do queixo disco
# chato vira arco: laterais do fundo sobem 10mm (centro fica,
# queixo presente sem avancar/alargar a base). boca.fonte/
# lips/mouth/olho intocados, contato/selo runtime.
# HF_JAW_OVAL2=0 reproduz 66fbf72 (ac1d652a).
if E("JAW_OVAL2", 1.0):
    _dose116 = E("JAW_OVAL2_DOSE", 1.0)
    _ys116 = np.array([1536, 1540, 1550, 1560, 1570, 1580, 1590,
                       1600, 1610, 1620, 1630, 1640, 1650, 1660,
                       1670, 1685], float)
    _cur116 = np.array([34.5, 33.9, 34.9, 34.1, 36.5, 47.3, 48.6,
                        54.1, 59.4, 61.3, 62.6, 62.2, 59.9, 57.3,
                        57.2, 57.6])
    _tgt116 = np.array([34.5, 35.0, 38.0, 41.0, 44.0, 47.5, 50.0,
                        53.0, 56.0, 58.0, 59.0, 58.5, 57.0, 55.5,
                        55.0, 56.0])
    _r116 = 1 + (_tgt116 / _cur116 - 1) * _dose116
    for _mp116 in g["meshes"][HEAD]["primitives"]:
        _mn116 = g["materials"][_mp116["material"]].get(
            "name", "") if "material" in _mp116 else ""
        if _mn116 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush"):
            continue
        _p116 = acc(_mp116["attributes"]["POSITION"]).astype(np.float64)
        _mm116 = _p116 * 1000.0
        _orig116 = _mm116.copy()
        _x116 = np.interp(_mm116[:, 1], _ys116,
                          np.arange(len(_ys116)))
        _i116 = np.clip(np.floor(_x116).astype(int), 0,
                        len(_ys116) - 2)
        _t116 = _x116 - _i116
        _rr116 = np.concatenate([[_r116[0]], _r116, [_r116[-1]]])
        _f116 = 0.5 * ((2 * _rr116[_i116 + 1])
                       + (-_rr116[_i116] + _rr116[_i116 + 2]) * _t116
                       + (2 * _rr116[_i116] - 5 * _rr116[_i116 + 1]
                          + 4 * _rr116[_i116 + 2]
                          - _rr116[_i116 + 3]) * _t116 ** 2
                       + (-_rr116[_i116] + 3 * _rr116[_i116 + 1]
                          - 3 * _rr116[_i116 + 2]
                          + _rr116[_i116 + 3]) * _t116 ** 3)
        _f116 = np.where(_mm116[:, 1] <= _ys116[0], _r116[0],
                         np.where(_mm116[:, 1] >= _ys116[-1], 1.0,
                                  _f116))
        _mm116[:, 0] = _mm116[:, 0] * _f116
        _arc116 = (10.0 * _dose116 * ss(10, 32, np.abs(_orig116[:, 0]))
                   * (1 - ss(1546, 1574, _orig116[:, 1]))
                   * ss(28, 52, _orig116[:, 2]))
        _mm116[:, 1] += _arc116
        _diag116 = _dose116 * (
            -11.0 * ss(68, 102, _orig116[:, 2])
            * (1 - ss(14, 34, np.abs(_orig116[:, 0])))
            * (1 - ss(1558, 1586, _orig116[:, 1]))
            + 9.0 * (1 - ss(18, 55, _orig116[:, 2]))
            * (1 - ss(1548, 1580, _orig116[:, 1]))
            * ss(8, 30, np.abs(_orig116[:, 0])))
        _mm116[:, 1] += _diag116
        _p2116 = _mm116 / 1000.0
        _disp116 = np.linalg.norm(_mm116 - _orig116, axis=1)
        write_acc(_mp116["attributes"]["POSITION"], _p2116.astype("f4"))
        if "indices" in _mp116 and "NORMAL" in _mp116["attributes"]:
            _idx116 = acc(_mp116["indices"]).ravel().astype(np.int64)
            _fn116 = np.cross(_p2116[_idx116[1::3]] - _p2116[_idx116[0::3]],
                              _p2116[_idx116[2::3]] - _p2116[_idx116[0::3]])
            _nn116 = np.zeros_like(_p2116)
            np.add.at(_nn116, _idx116[0::3], _fn116)
            np.add.at(_nn116, _idx116[1::3], _fn116)
            np.add.at(_nn116, _idx116[2::3], _fn116)
            _ln116 = np.linalg.norm(_nn116, axis=1, keepdims=True)
            _nn116 /= np.maximum(_ln116, 1e-12)
            _on116 = acc(_mp116["attributes"]["NORMAL"]).astype(np.float64)
            _use116 = (_ln116[:, 0] > 1e-9) & (_disp116 > 0.3)
            _on116[_use116] = _nn116[_use116]
            write_acc(_mp116["attributes"]["NORMAL"], _on116.astype("f4"))
        print("JAW_OVAL2", _mn116, "xmax",
              round(float(np.abs(_orig116[:, 0]).max()), 1), "->",
              round(float(np.abs(_mm116[:, 0]).max()), 1),
              "disp_max_mm", round(float(_disp116.max()), 1))


# PROFILE_SURFACE (2026-12-26 placa-perfil sobre 7478dbf, Lucas:
# rosto muito estranho, nao redondo, queixo/mandibula desconectados;
# ordem ampliada: superficie unica coerente + selo/contato HyperDeep).
# Sonda pos-drive: sem cabelo (cabelo+hair) a placa lateral PIORA --
# dono skin.face.003, nao cabelo. Medido: xmax(z) plato 57-59 mm de
# z40 a z100 (parede lateral chata frente-tras = placa palida no
# perfil), base da mandibula horizontal, canto traseiro quadrado.
# Campo analitico continuo sobre a casca (superficie unica, sem
# escada): (1) xmax vira convexo em z -- pico z~55 intacto (oval
# frontal preservado), frente z>70 recolhe ate -20% em z110,
# tras z<35 recolhe ate -12% em z0; bochecha vira volume redondo
# que vira p/ a boca/testa em vez de parede. (2) underside traseira
# da mandibula sobe +16 mm (diagonal queixo->orelha, sem plato
# horizontal). (3) parede frontal lateral recua 8 mm em z (testa/
# bochecha frontal em curva, centro/boca.fonte intocados).
# boca.fonte/lips/mouth/olho intocados; selo/bochecha contato
# runtime; queixo nao avanca nem alarga. HF_PROFILE_SURFACE=0
# reproduz 7478dbf (915cc37d).
if E("PROFILE_SURFACE", 1.0):
    _dose117 = E("PROFILE_SURFACE_DOSE", 1.0)
    for _mp117 in g["meshes"][HEAD]["primitives"]:
        _mn117 = g["materials"][_mp117["material"]].get(
            "name", "") if "material" in _mp117 else ""
        if _mn117 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush"):
            continue
        _p117 = acc(_mp117["attributes"]["POSITION"]).astype(np.float64)
        _mm117 = _p117 * 1000.0
        _orig117 = _mm117.copy()
        _ax117 = np.abs(_orig117[:, 0])
        _band117 = (ss(1542, 1575, _orig117[:, 1])
                    * (1 - ss(1695, 1730, _orig117[:, 1])))
        _side117 = ss(22, 42, _ax117)
        _taper117 = (0.20 * ss(68, 110, _orig117[:, 2])
                     + 0.12 * (1 - ss(0, 38, _orig117[:, 2])))
        _mm117[:, 0] = _orig117[:, 0] * (
            1 - _dose117 * _taper117 * _side117 * _band117)
        # silhueta do perfil (dose x sozinha leu sutil 0,46%:
        # camera de perfil ve contorno z/y, nao largura)
        _mm117[:, 1] += (30.0 * _dose117
                         * (1 - ss(20, 100, _orig117[:, 2]))
                         * ss(15, 35, _ax117)
                         * (1 - ss(1548, 1592, _orig117[:, 1])))
        _mm117[:, 1] += (6.0 * _dose117
                         * ss(70, 100, _orig117[:, 2])
                         * (1 - ss(25, 45, _ax117))
                         * (1 - ss(1545, 1575, _orig117[:, 1])))
        _mm117[:, 2] -= _dose117 * (
            14.0 * ss(1650, 1720, _orig117[:, 1])
            * ss(70, 110, _orig117[:, 2])
            + 10.0 * ss(85, 120, _orig117[:, 2])
            * ss(20, 40, _ax117)
            * ss(1590, 1625, _orig117[:, 1])
            * (1 - ss(1645, 1680, _orig117[:, 1])))
        _p2117 = _mm117 / 1000.0
        _disp117 = np.linalg.norm(_mm117 - _orig117, axis=1)
        write_acc(_mp117["attributes"]["POSITION"], _p2117.astype("f4"))
        if "indices" in _mp117 and "NORMAL" in _mp117["attributes"]:
            _idx117 = acc(_mp117["indices"]).ravel().astype(np.int64)
            _fn117 = np.cross(_p2117[_idx117[1::3]] - _p2117[_idx117[0::3]],
                              _p2117[_idx117[2::3]] - _p2117[_idx117[0::3]])
            _nn117 = np.zeros_like(_p2117)
            np.add.at(_nn117, _idx117[0::3], _fn117)
            np.add.at(_nn117, _idx117[1::3], _fn117)
            np.add.at(_nn117, _idx117[2::3], _fn117)
            _ln117 = np.linalg.norm(_nn117, axis=1, keepdims=True)
            _nn117 /= np.maximum(_ln117, 1e-12)
            _on117 = acc(_mp117["attributes"]["NORMAL"]).astype(np.float64)
            _use117 = (_ln117[:, 0] > 1e-9) & (_disp117 > 0.3)
            _on117[_use117] = _nn117[_use117]
            write_acc(_mp117["attributes"]["NORMAL"], _on117.astype("f4"))
        print("PROFILE_SURFACE", _mn117, "xmax",
              round(float(np.abs(_orig117[:, 0]).max()), 1), "->",
              round(float(np.abs(_mm117[:, 0]).max()), 1),
              "disp_max_mm", round(float(_disp117.max()), 1))

    # mechas laterais (mesh5 prim2/3): slab preto sob a mandibula
    # no blow cobre a diagonal nova; recua p/ tras da mandibula
    # (ref: cabelo atras da bochecha, mandibula visivel), mais embaixo.
    for _mp117 in g["meshes"][5]["primitives"][2:4]:
        _p117 = acc(_mp117["attributes"]["POSITION"]).astype(np.float64)
        _mm117 = _p117 * 1000.0
        _orig117 = _mm117.copy()
        _low117 = 1 - ss(1580, 1680, _orig117[:, 1])
        _mm117[:, 2] -= _dose117 * (10.0 + 26.0 * _low117)
        _mm117[:, 0] = _orig117[:, 0] * (1 + 0.06 * _dose117 * _low117)
        write_acc(_mp117["attributes"]["POSITION"],
                  (_mm117 / 1000.0).astype("f4"))
        print("PROFILE_SURFACE mecha", "disp_max_mm",
              round(float(np.linalg.norm(_mm117 - _orig117, axis=1).max()), 1))


# MOUTH_SEAT (2026-12-26 boca-superficie sobre 6004bf1, Lucas:
# rosto muito estranho, superficie unica + selo/contato HyperDeep,
# experiencia nao boa). Sonda pos-drive: hide=boca remove o slab
# inteiro (perfil da pele liso/recuado, so dente branco); dono =
# boca.fonte skin.lips z134 flutuando 16 mm a frente da pele no
# mesmo y (pele z116-118 @y1590, sublabial z101-104 @y1570-80,
# queixo z103 @y1560 = bico rosa sobre vao de 30 mm). boca.fonte
# NAO move/comprime/recolore (teto selo provado); malha fonte:
# a superficie perioral da pele sobe ate assentar a boca numa
# superficie unica convexa nariz->labios->sublabial, como
# HyperDeep (boca nasce da superficie, nao placa colada). Campo
# analitico continuo de (x,y) sobre todas as cascas da pele
# juntas (offsets entre cascas preservados, sem escada): monte
# perioral +15 mm centro sublabial/cantos, +7 mm halo largo
# filtrum/bochecha baixa; gate y>1548 (base do queixo nao
# avanca nem alarga) e z frontal. Selo/bochecha contato seguem
# runtime, nada congelado; olho intocado.
# HF_MOUTH_SEAT=0 reproduz 6004bf1 (adebb41b).
if E("MOUTH_SEAT", 1.0):
    _dose118 = E("MOUTH_SEAT_DOSE", 1.0)
    for _mp118 in g["meshes"][HEAD]["primitives"]:
        _mn118 = g["materials"][_mp118["material"]].get(
            "name", "") if "material" in _mp118 else ""
        if _mn118 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush"):
            continue
        _p118 = acc(_mp118["attributes"]["POSITION"]).astype(np.float64)
        _mm118 = _p118 * 1000.0
        _orig118 = _mm118.copy()
        _dz118 = _dose118 * (
            15.0 * np.exp(-((_orig118[:, 0] / 34.0) ** 2)
                          - ((_orig118[:, 1] - 1582.0) / 26.0) ** 2)
            + 7.0 * np.exp(-((_orig118[:, 0] / 46.0) ** 2)
                           - ((_orig118[:, 1] - 1596.0) / 30.0) ** 2))
        _dz118 *= (ss(1548, 1562, _orig118[:, 1])
                   * ss(40, 75, _orig118[:, 2])
                   # relevo do rim: dose cheia enterrava o labio
                   # (frente palido); faixa do labio sobe menos e
                   # o labio segue legivel sobre o monte.
                   * (1 - 0.42 * np.exp(
                       -((_orig118[:, 0] / 21.0) ** 2)
                       - ((_orig118[:, 1] - 1591.0) / 10.0) ** 2)))
        _mm118[:, 2] += _dz118
        _p2118 = _mm118 / 1000.0
        _disp118 = np.linalg.norm(_mm118 - _orig118, axis=1)
        write_acc(_mp118["attributes"]["POSITION"], _p2118.astype("f4"))
        if "indices" in _mp118 and "NORMAL" in _mp118["attributes"]:
            _idx118 = acc(_mp118["indices"]).ravel().astype(np.int64)
            _fn118 = np.cross(_p2118[_idx118[1::3]] - _p2118[_idx118[0::3]],
                              _p2118[_idx118[2::3]] - _p2118[_idx118[0::3]])
            _nn118 = np.zeros_like(_p2118)
            np.add.at(_nn118, _idx118[0::3], _fn118)
            np.add.at(_nn118, _idx118[1::3], _fn118)
            np.add.at(_nn118, _idx118[2::3], _fn118)
            _ln118 = np.linalg.norm(_nn118, axis=1, keepdims=True)
            _nn118 /= np.maximum(_ln118, 1e-12)
            _on118 = acc(_mp118["attributes"]["NORMAL"]).astype(np.float64)
            _use118 = (_ln118[:, 0] > 1e-9) & (_disp118 > 0.3)
            _on118[_use118] = _nn118[_use118]
            write_acc(_mp118["attributes"]["NORMAL"], _on118.astype("f4"))
        print("MOUTH_SEAT", _mn118, "dz_max_mm",
              round(float(_dz118.max()), 1), "n>2mm",
              int((_disp118 > 2).sum()))


# ROUND_SEAL (2026-12-26 selo-notch sobre 1249760, Lucas: rosto
# muito estranho + "rosto ta muito fino agora", selo/notch foco,
# HyperDeep adaptado ao 3D). Sondas pos-drive: hide=boca remove
# o torus do selo mas disco deslocado e notch sob a mandibula
# ficam = pele; runtime COL_FWD_MM=22 piora o notch (queixo
# separa), PAPADA_MM=16/CHEEK_BULGE_MM=10 sutis (teto de dose).
# Classificacao: volume/silhueta e superficie que assenta o selo
# = malha fonte; selo/bochecha de contato seguem runtime, nada
# congelado. Campo analitico continuo de (x,y) sobre as cascas
# juntas (offsets preservados, sem escada): volume convexo 3D
# de bochecha/mandibula (dx oval + dz maca/bochecha baixa, gate
# testa y>1672 fora = sem testa larga, queixo centro/base fora
# = nao avanca nem alarga dos lados) + monte sublabial/mandibula
# lateral que fecha o notch e assenta a metade inferior do selo
# numa superficie unica. boca.fonte/anel/olho intocados.
# HF_ROUND_SEAL=0 reproduz 1249760 (34876c9f).
if E("ROUND_SEAL", 1.0):
    _dose119 = E("ROUND_SEAL_DOSE", 1.0)
    for _mp119 in g["meshes"][HEAD]["primitives"]:
        _mn119 = g["materials"][_mp119["material"]].get(
            "name", "") if "material" in _mp119 else ""
        if _mn119 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush"):
            continue
        _p119 = acc(_mp119["attributes"]["POSITION"]).astype(np.float64)
        _mm119 = _p119 * 1000.0
        _orig119 = _mm119.copy()
        _ax119 = np.abs(_orig119[:, 0])
        _y119 = _orig119[:, 1]
        _front119 = ss(30, 65, _orig119[:, 2])
        _dx119 = _dose119 * np.sign(_orig119[:, 0]) * (
            3.2 * np.exp(-((_y119 - 1616.0) / 54.0) ** 2)
            * ss(16, 40, _ax119) * (1 - ss(1672, 1705, _y119))
            + 2.6 * np.exp(-((_ax119 - 44.0) / 20.0) ** 2
                           - ((_y119 - 1584.0) / 40.0) ** 2)
            * ss(1548, 1562, _y119))
        _dz119 = _dose119 * _front119 * (
            7.0 * np.exp(-((_ax119 - 33.0) / 25.0) ** 2
                         - ((_y119 - 1610.0) / 36.0) ** 2)
            + 4.5 * np.exp(-((_ax119 - 38.0) / 24.0) ** 2
                           - ((_y119 - 1590.0) / 32.0) ** 2)
            + 9.0 * np.exp(-((_orig119[:, 0] / 34.0) ** 2)
                           - ((_y119 - 1576.0) / 22.0) ** 2)
            * ss(1560, 1570, _y119)
            * (1 - 0.45 * np.exp(
                -((_orig119[:, 0] / 21.0) ** 2)
                - ((_y119 - 1591.0) / 10.0) ** 2)))
        _mm119[:, 0] += _dx119
        _mm119[:, 2] += _dz119
        _p2119 = _mm119 / 1000.0
        _disp119 = np.linalg.norm(_mm119 - _orig119, axis=1)
        write_acc(_mp119["attributes"]["POSITION"], _p2119.astype("f4"))
        if "indices" in _mp119 and "NORMAL" in _mp119["attributes"]:
            _idx119 = acc(_mp119["indices"]).ravel().astype(np.int64)
            _fn119 = np.cross(_p2119[_idx119[1::3]] - _p2119[_idx119[0::3]],
                              _p2119[_idx119[2::3]] - _p2119[_idx119[0::3]])
            _nn119 = np.zeros_like(_p2119)
            np.add.at(_nn119, _idx119[0::3], _fn119)
            np.add.at(_nn119, _idx119[1::3], _fn119)
            np.add.at(_nn119, _idx119[2::3], _fn119)
            _ln119 = np.linalg.norm(_nn119, axis=1, keepdims=True)
            _nn119 /= np.maximum(_ln119, 1e-12)
            _on119 = acc(_mp119["attributes"]["NORMAL"]).astype(np.float64)
            _use119 = (_ln119[:, 0] > 1e-9) & (_disp119 > 0.3)
            _on119[_use119] = _nn119[_use119]
            write_acc(_mp119["attributes"]["NORMAL"], _on119.astype("f4"))
        print("ROUND_SEAL", _mn119, "disp_max_mm",
              round(float(_disp119.max()), 1),
              "xmax_mm", round(float(np.abs(_mm119[:, 0]).max()), 1),
              "n>2mm", int((_disp119 > 2).sum()))
# FACE_FORM2 (2026-12-26 rosto-formato sobre f501a00, Lucas: rosto
# fino, precisa formato bonito e convincente; perfil sem queixo --
# queixo presente no perfil sem avancar a mandibula). Medido base:
# xmax 62,2 (y1620-40) mas frente le trapezio estreito: plano da
# bochecha z141 enterra olho z128/brow z133/nariz z110 (features
# recessadas 13-31 mm = alien), franja espinho central entre os
# olhos, queixo centro z120 sem definicao contra underside plana.
# Classificacao: silhueta/proporcao = malha fonte; contato runtime.
# Campo analitico continuo sobre cascas juntas: (1) largura oval
# bochecha/tempora/mandibula (testa fora, base do queixo fora =
# nao alarga dos lados embaixo nem avanca); (2) maca convexa dz;
# (3) features (olho/socket/lash/brow/nariz) avancam p/ assentar
# na superficie, forma intacta; (4) espinho central da franja
# sobe; (5) queixo perfil: pad central +dz sob o labio (segue
# atras do labio z134) + underside lateral sobe = diagonal e
# ponto de queixo legivel sem avancar mandibula. boca.fonte/anel
# intocados. HF_FACE_FORM2=0 reproduz f501a00 (19b7ba79).
if E("FACE_FORM2", 1.0):
    _dose120 = E("FACE_FORM2_DOSE", 1.0)
    for _mp120 in g["meshes"][HEAD]["primitives"]:
        _mn120 = g["materials"][_mp120["material"]].get(
            "name", "") if "material" in _mp120 else ""
        if _mn120 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush", "rosto.olho.claude.eye",
                          "rosto.olho.claude.socket",
                          "rosto.olho.claude.lash",
                          "rosto.olho.claude.brow",
                          "rosto.face_nose", "rosto.face_nose_tip"):
            continue
        _p120 = acc(_mp120["attributes"]["POSITION"]).astype(np.float64)
        _mm120 = _p120 * 1000.0
        _orig120 = _mm120.copy()
        _ax120 = np.abs(_orig120[:, 0])
        _y120 = _orig120[:, 1]
        if _mn120 in ("skin.face.003", "skin.face.004", "rosto.blush"):
            _dx120 = _dose120 * np.sign(_orig120[:, 0]) * (
                7.0 * np.exp(-((_y120 - 1628.0) / 58.0) ** 2)
                * ss(18, 42, _ax120)
                + 4.0 * np.exp(-((_y120 - 1588.0) / 42.0) ** 2)
                * ss(20, 40, _ax120) * ss(1552, 1568, _y120))
            _dz120 = _dose120 * ss(30, 65, _orig120[:, 2]) * (
                5.0 * np.exp(-((_ax120 - 38.0) / 26.0) ** 2
                             - ((_y120 - 1618.0) / 40.0) ** 2)
                + 6.0 * np.exp(-((_orig120[:, 0] / 20.0) ** 2)
                               - ((_y120 - 1562.0) / 16.0) ** 2)
                * ss(1548, 1558, _y120))
            _dy120 = _dose120 * (
                8.0 * ss(22, 40, _ax120)
                * (1 - ss(1552, 1572, _y120))
                * ss(20, 60, _orig120[:, 2]))
            _mm120[:, 0] += _dx120
            _mm120[:, 1] += _dy120
            _mm120[:, 2] += _dz120
        elif _mn120 in ("rosto.face_nose", "rosto.face_nose_tip"):
            _mm120[:, 2] += 14.0 * _dose120
        else:
            _mm120[:, 2] += 9.0 * _dose120
        _p2120 = _mm120 / 1000.0
        _disp120 = np.linalg.norm(_mm120 - _orig120, axis=1)
        write_acc(_mp120["attributes"]["POSITION"], _p2120.astype("f4"))
        if "indices" in _mp120 and "NORMAL" in _mp120["attributes"]:
            _idx120 = acc(_mp120["indices"]).ravel().astype(np.int64)
            _fn120 = np.cross(_p2120[_idx120[1::3]] - _p2120[_idx120[0::3]],
                              _p2120[_idx120[2::3]] - _p2120[_idx120[0::3]])
            _nn120 = np.zeros_like(_p2120)
            np.add.at(_nn120, _idx120[0::3], _fn120)
            np.add.at(_nn120, _idx120[1::3], _fn120)
            np.add.at(_nn120, _idx120[2::3], _fn120)
            _ln120 = np.linalg.norm(_nn120, axis=1, keepdims=True)
            _nn120 /= np.maximum(_ln120, 1e-12)
            _on120 = acc(_mp120["attributes"]["NORMAL"]).astype(np.float64)
            _use120 = (_ln120[:, 0] > 1e-9) & (_disp120 > 0.3)
            _on120[_use120] = _nn120[_use120]
            write_acc(_mp120["attributes"]["NORMAL"], _on120.astype("f4"))
        print("FACE_FORM2", _mn120, "disp_max_mm",
              round(float(_disp120.max()), 1),
              "xmax_mm", round(float(np.abs(_mm120[:, 0]).max()), 1))
    # espinho central da franja (mesh5 prim0): sobe o centro baixo
    _mp120 = g["meshes"][5]["primitives"][0]
    _p120 = acc(_mp120["attributes"]["POSITION"]).astype(np.float64)
    _mm120 = _p120 * 1000.0
    _orig120 = _mm120.copy()
    _spike120 = (np.exp(-((_orig120[:, 0] / 16.0) ** 2))
                 * (1 - ss(1662, 1700, _orig120[:, 1]))
                 * ss(60, 100, _orig120[:, 2]))
    _mm120[:, 1] += 16.0 * _dose120 * _spike120
    write_acc(_mp120["attributes"]["POSITION"],
              (_mm120 / 1000.0).astype("f4"))
    print("FACE_FORM2 franja disp_max_mm",
          round(float(np.linalg.norm(_mm120 - _orig120, axis=1).max()), 1))

# FACE_FORM3 (2026-12-26 rosto-formato2 sobre 1e35cbf, Lucas: rosto
# ainda muito fino de frente, perfil sem queixo, formato bonito/
# convincente/redondo, superficie unica; nao repetir dose sutil).
# Medido 1e35cbf: xmax 70,8 (y1620) contra cabelo frente xmax
# ~125 (y1660) = frente fina; olho externo x62 com margem de so
# 6-9 mm ate a borda (olhos nas bordas); boca 36 mm; perfil centro
# z: labio 134, queixo rampa 132(y1572)->115(y1556)->96(y1548)
# ->63(y1524) = sem ponto de queixo, 28 mm atras do labio em
# y1552; nariz z124 enterrado 13 atras do plano da bochecha
# z137; underside lateral sobe ate y1588 em |x|60 = buraco preto
# sob mandibula/orelha. Silhueta/proporcao = malha fonte; contato
# runtime. Campo continuo: (1) oval pele/blush +9,5 bochecha/
# tempora, +3,5 mandibula, testa/base do queixo fora (features e
# franja nao alargam = margem do olho cresce); (2) maca convexa
# +4; (3) queixo centro: gaussiana assimetrica amp22 centro
# y1549 (sigma22 abaixo/11 acima, x sigma30, lados fora) leva a
# frente do queixo a plato z127-131 y1552-72, atras do labio,
# ponto legivel sem avancar mandibula nem alargar dos lados, sem
# escada; (4) angulo da mandibula desce 9 (diagonal queixo->
# orelha, fecha o buraco); (5) nariz +7, olho/socket/lash/brow
# +3 assentam; (6) franja arqua +10 sobre os olhos (menos
# capacete). boca.fonte/anel/labios intocados.
# HF_FACE_FORM3=0 reproduz 1e35cbf (6fc2d925).
if E("FACE_FORM3", 1.0):
    _dose121 = E("FACE_FORM3_DOSE", 1.0)
    for _mp121 in g["meshes"][HEAD]["primitives"]:
        _mn121 = g["materials"][_mp121["material"]].get(
            "name", "") if "material" in _mp121 else ""
        if _mn121 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush",
                          "rosto.olho.claude.eye",
                          "rosto.olho.claude.socket",
                          "rosto.olho.claude.lash",
                          "rosto.olho.claude.brow",
                          "rosto.face_nose", "rosto.face_nose_tip"):
            continue
        _p121 = acc(_mp121["attributes"]["POSITION"]).astype(np.float64)
        _mm121 = _p121 * 1000.0
        _orig121 = _mm121.copy()
        _ax121 = np.abs(_orig121[:, 0])
        _y121 = _orig121[:, 1]
        if _mn121 in ("skin.face.003", "skin.face.004", "rosto.blush"):
            _dx121 = _dose121 * np.sign(_orig121[:, 0]) * (
                9.5 * np.exp(-((_y121 - 1618.0) / 52.0) ** 2)
                * ss(20, 45, _ax121)
                + 3.5 * np.exp(-((_y121 - 1582.0) / 38.0) ** 2)
                * ss(18, 38, _ax121) * ss(1550, 1566, _y121))
            _sig121 = np.where(_y121 < 1549.0, 22.0, 11.0)
            _dz121 = _dose121 * (
                4.0 * np.exp(-((_ax121 - 42.0) / 28.0) ** 2
                             - ((_y121 - 1612.0) / 42.0) ** 2)
                * ss(30, 65, _orig121[:, 2])
                + 22.0 * np.exp(-((_orig121[:, 0] / 30.0) ** 2)
                                - ((_y121 - 1549.0) / _sig121) ** 2)
                * ss(35, 70, _orig121[:, 2]))
            _dy121 = _dose121 * (
                -9.0 * ss(38, 58, _ax121)
                * (1 - ss(62, 78, _ax121))
                * np.exp(-((_y121 - 1588.0) / 34.0) ** 2)
                * ss(10, 45, _orig121[:, 2])
                * (1 - ss(85, 110, _orig121[:, 2])))
            _mm121[:, 0] += _dx121
            _mm121[:, 1] += _dy121
            _mm121[:, 2] += _dz121
        elif _mn121 in ("rosto.face_nose", "rosto.face_nose_tip"):
            _mm121[:, 2] += 7.0 * _dose121
        else:
            _mm121[:, 2] += 3.0 * _dose121
        _p2121 = _mm121 / 1000.0
        _disp121 = np.linalg.norm(_mm121 - _orig121, axis=1)
        write_acc(_mp121["attributes"]["POSITION"], _p2121.astype("f4"))
        if "indices" in _mp121 and "NORMAL" in _mp121["attributes"]:
            _idx121 = acc(_mp121["indices"]).ravel().astype(np.int64)
            _fn121 = np.cross(_p2121[_idx121[1::3]] - _p2121[_idx121[0::3]],
                              _p2121[_idx121[2::3]] - _p2121[_idx121[0::3]])
            _nn121 = np.zeros_like(_p2121)
            np.add.at(_nn121, _idx121[0::3], _fn121)
            np.add.at(_nn121, _idx121[1::3], _fn121)
            np.add.at(_nn121, _idx121[2::3], _fn121)
            _ln121 = np.linalg.norm(_nn121, axis=1, keepdims=True)
            _nn121 /= np.maximum(_ln121, 1e-12)
            _on121 = acc(_mp121["attributes"]["NORMAL"]).astype(np.float64)
            _use121 = (_ln121[:, 0] > 1e-9) & (_disp121 > 0.3)
            _on121[_use121] = _nn121[_use121]
            write_acc(_mp121["attributes"]["NORMAL"], _on121.astype("f4"))
        print("FACE_FORM3", _mn121, "disp_max_mm",
              round(float(_disp121.max()), 1),
              "xmax_mm", round(float(np.abs(_mm121[:, 0]).max()), 1))
    # franja (mesh5 prim0): arco sobre os olhos, menos capacete
    _mp121 = g["meshes"][5]["primitives"][0]
    _p121 = acc(_mp121["attributes"]["POSITION"]).astype(np.float64)
    _mm121 = _p121 * 1000.0
    _orig121 = _mm121.copy()
    _ax121 = np.abs(_orig121[:, 0])
    _arch121 = (np.exp(-((_ax121 - 38.0) / 26.0) ** 2)
                * (1 - ss(1675, 1710, _orig121[:, 1]))
                * ss(70, 110, _orig121[:, 2]))
    _mm121[:, 1] += 10.0 * _dose121 * _arch121
    write_acc(_mp121["attributes"]["POSITION"],
              (_mm121 / 1000.0).astype("f4"))
    print("FACE_FORM3 franja disp_max_mm",
          round(float(np.linalg.norm(_mm121 - _orig121, axis=1).max()), 1))



# FACE_FORM4 (2026-12-26 rosto-formato3 sobre 7bc1a10, Lucas: rosto
# fino de frente, perfil sem queixo, formato bonito/convincente/
# redondo superficie unica, sem dose sutil). Medido 7bc1a10: xmax
# 81,3 bochecha (y1605-20) mas terco inferior afunila 75 (y1575)
# -> 62 (y1560) -> 31 (y1545): frente le fina/longa embaixo da
# boca; queixo frente z126 em y1556, fundo y1523 z68, underside
# lateral plana y1565-82 em todo z = sem diagonal de mandibula,
# placa lateral frente z131-34 a so 8-10 mm atras do centro
# (z142) = perfil placa pale, queixo nao le. Silhueta/proporcao
# = malha fonte; contato/selo runtime. Campo continuo pele/blush
# juntos: (1) lift do terco inferior +14 no fundo rampando a 0
# na boca (y1586, gradiente max 0,33 = nao amassa a casca):
# queixo sobe p/ perto da boca, rosto encurta/redonda; (2) fill
# da mandibula +9 em y1570 (ax 25-72, bochecha/testa/base do
# queixo fora = nao quadrada, nao alarga dos lados embaixo);
# (3) underside lateral sobe +10 atras (diagonal queixo->angulo
# da mandibula); (4) placa lateral frente recua 8 (ax>55) p/ o
# centro do perfil ficar em relevo e a superficie virar curva.
# boca.fonte/anel/labios/olho/nariz intocados; queixo nao avanca
# (dz centro zero), mandibula nao avanca.
# HF_FACE_FORM4=0 reproduz 7bc1a10 (9f0e2f58).
if E("FACE_FORM4", 1.0):
    _dose122 = E("FACE_FORM4_DOSE", 1.2)  # dose 0,8 sutil rejeitada; 1,2 entrou
    for _mp122 in g["meshes"][HEAD]["primitives"]:
        _mn122 = g["materials"][_mp122["material"]].get(
            "name", "") if "material" in _mp122 else ""
        if _mn122 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush"):
            continue
        _p122 = acc(_mp122["attributes"]["POSITION"]).astype(np.float64)
        _mm122 = _p122 * 1000.0
        _orig122 = _mm122.copy()
        _ax122 = np.abs(_orig122[:, 0])
        _y122 = _orig122[:, 1]
        _z122 = _orig122[:, 2]
        _dx122 = _dose122 * np.sign(_orig122[:, 0]) * (
            9.0 * np.exp(-((_y122 - 1570.0) / 30.0) ** 2)
            * ss(25, 50, _ax122) * (1 - ss(72, 84, _ax122)))
        _dy122 = _dose122 * (
            14.0 * (1 - ss(1523, 1586, _y122))
            + 10.0 * ss(38, 60, _ax122) * (1 - ss(60, 95, _z122))
            * (1 - ss(1560, 1600, _y122)))
        _dz122 = _dose122 * (
            -8.0 * ss(55, 75, _ax122)
            * np.exp(-((_y122 - 1610.0) / 55.0) ** 2)
            * ss(90, 125, _z122))
        _mm122[:, 0] += _dx122
        _mm122[:, 1] += _dy122
        _mm122[:, 2] += _dz122
        _p2122 = _mm122 / 1000.0
        _disp122 = np.linalg.norm(_mm122 - _orig122, axis=1)
        write_acc(_mp122["attributes"]["POSITION"], _p2122.astype("f4"))
        if "indices" in _mp122 and "NORMAL" in _mp122["attributes"]:
            _idx122 = acc(_mp122["indices"]).ravel().astype(np.int64)
            _fn122 = np.cross(_p2122[_idx122[1::3]] - _p2122[_idx122[0::3]],
                              _p2122[_idx122[2::3]] - _p2122[_idx122[0::3]])
            _nn122 = np.zeros_like(_p2122)
            np.add.at(_nn122, _idx122[0::3], _fn122)
            np.add.at(_nn122, _idx122[1::3], _fn122)
            np.add.at(_nn122, _idx122[2::3], _fn122)
            _ln122 = np.linalg.norm(_nn122, axis=1, keepdims=True)
            _nn122 /= np.maximum(_ln122, 1e-12)
            _on122 = acc(_mp122["attributes"]["NORMAL"]).astype(np.float64)
            _use122 = (_ln122[:, 0] > 1e-9) & (_disp122 > 0.3)
            _on122[_use122] = _nn122[_use122]
            write_acc(_mp122["attributes"]["NORMAL"], _on122.astype("f4"))
        print("FACE_FORM4", _mn122, "disp_max_mm",
              round(float(_disp122.max()), 1),
              "xmax_mm", round(float(np.abs(_mm122[:, 0]).max()), 1),
              "ymin_mm", round(float(_mm122[:, 1].min()), 1))


# FACE_FORM5 (2026-12-26 rosto-formato4 sobre 13d3fff, Lucas: rosto
# fino de frente, perfil sem queixo, formato bonito/convincente/
# redondo, superficie unica, sem dose sutil). Medido 13d3fff: a
# largura ja existe (xmax 81,8 y1580-1620) mas e placa: parede
# central do terco medio z142-144 (y1600-1620) enterra nariz
# (ponta z131) e labio (z134); lateral |x|>45 so 7-10 mm atras
# do centro (z134-136) = perfil placa pale sem relevo, nariz/
# boca ilegiveis de frente e de perfil; xmax igual na maca e no
# canto da mandibula (81,8 y1580 = 81,0 y1620) = canto quadrado
# de frente/3-4, nao oval. Silhueta/curvatura = malha fonte;
# contato/selo runtime. Campo continuo unico pele/blush juntos
# (olho/socket/lash/brow acompanham so o recuo lateral p/ nao
# ficarem placa orgulhosa; nariz ganha relevo): (1) recuo
# lateral parabolico -20 ss(18,78,|x|) banda y1615 = superficie
# convexa, centro em relevo; (2) parede central acima da boca
# recua -11 (rampa ss(1582,1606,y): queixo/labio fora, queixo
# nao recua nem avanca) = nariz/labio leem; (3) ponte estreita
# +5 e nariz +8; (4) oval: canto da mandibula -4 (y1578), maca
# +3 (y1632) = maxima sobe pra maca, taper continuo sem escada,
# testa/base do queixo fora. boca.fonte/anel/labios intocados.
# HF_FACE_FORM5=0 reproduz 13d3fff (98888b23).
if E("FACE_FORM5", 1.0):
    _dose123 = E("FACE_FORM5_DOSE", 1.3)  # 0,7 sutil, 1,0 menor; 1,3 entrou
    for _mp123 in g["meshes"][HEAD]["primitives"]:
        _mn123 = g["materials"][_mp123["material"]].get(
            "name", "") if "material" in _mp123 else ""
        if _mn123 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush",
                          "rosto.olho.claude.eye",
                          "rosto.olho.claude.socket",
                          "rosto.olho.claude.lash",
                          "rosto.olho.claude.brow",
                          "rosto.face_nose", "rosto.face_nose_tip"):
            continue
        _p123 = acc(_mp123["attributes"]["POSITION"]).astype(np.float64)
        _mm123 = _p123 * 1000.0
        _orig123 = _mm123.copy()
        _ax123 = np.abs(_orig123[:, 0])
        _y123 = _orig123[:, 1]
        _z123 = _orig123[:, 2]
        _dzlat123 = (-20.0 * ss(18, 78, _ax123)
                     * np.exp(-((_y123 - 1615.0) / 72.0) ** 2)
                     * ss(55, 100, _z123))
        if _mn123 in ("skin.face.003", "skin.face.004", "rosto.blush"):
            _dz123 = _dose123 * (
                _dzlat123
                - 11.0 * np.exp(-((_orig123[:, 0] / 34.0) ** 2)
                                - ((_y123 - 1612.0) / 48.0) ** 2)
                * ss(100, 128, _z123) * ss(1582, 1606, _y123)
                + 5.0 * np.exp(-((_orig123[:, 0] / 13.0) ** 2)
                               - ((_y123 - 1630.0) / 24.0) ** 2)
                * ss(95, 120, _z123))
            _dx123 = _dose123 * np.sign(_orig123[:, 0]) * (
                -4.0 * np.exp(-((_y123 - 1578.0) / 30.0) ** 2)
                * ss(45, 75, _ax123)
                + 3.0 * np.exp(-((_y123 - 1632.0) / 28.0) ** 2)
                * ss(40, 70, _ax123))
            _mm123[:, 0] += _dx123
            _mm123[:, 2] += _dz123
        elif _mn123 in ("rosto.face_nose", "rosto.face_nose_tip"):
            _mm123[:, 2] += 8.0 * _dose123
        else:
            _mm123[:, 2] += 0.85 * _dose123 * _dzlat123
        _p2123 = _mm123 / 1000.0
        _disp123 = np.linalg.norm(_mm123 - _orig123, axis=1)
        write_acc(_mp123["attributes"]["POSITION"], _p2123.astype("f4"))
        if "indices" in _mp123 and "NORMAL" in _mp123["attributes"]:
            _idx123 = acc(_mp123["indices"]).ravel().astype(np.int64)
            _fn123 = np.cross(_p2123[_idx123[1::3]] - _p2123[_idx123[0::3]],
                              _p2123[_idx123[2::3]] - _p2123[_idx123[0::3]])
            _nn123 = np.zeros_like(_p2123)
            np.add.at(_nn123, _idx123[0::3], _fn123)
            np.add.at(_nn123, _idx123[1::3], _fn123)
            np.add.at(_nn123, _idx123[2::3], _fn123)
            _ln123 = np.linalg.norm(_nn123, axis=1, keepdims=True)
            _nn123 /= np.maximum(_ln123, 1e-12)
            _on123 = acc(_mp123["attributes"]["NORMAL"]).astype(np.float64)
            _use123 = (_ln123[:, 0] > 1e-9) & (_disp123 > 0.3)
            _on123[_use123] = _nn123[_use123]
            write_acc(_mp123["attributes"]["NORMAL"], _on123.astype("f4"))
        print("FACE_FORM5", _mn123, "disp_max_mm",
              round(float(_disp123.max()), 1),
              "xmax_mm", round(float(np.abs(_mm123[:, 0]).max()), 1),
              "zmax_mm", round(float(_mm123[:, 2].max()), 1))

# FACE_FORM6 (2026-12-26 rosto-formato5 sobre 5cd2674, Lucas:
# formato bonito/convincente, fino de frente, perfil sem queixo,
# superficie unica, sem dose sutil). Medido 5cd2674 (fee38c72):
# ponta do queixo z132 (y1572-80) mas submental colapsa z108
# (y1556) -> z80 (y1552) -> z70 (y1548): degrau de 52 mm em
# 24 mm = prateleira sem transicao, perfil sem queixo e buraco
# preto sob a mandibula (underside lateral ymin1570 z95 |x|50
# contra centro ymin1540 z68); de frente a largura e lateral
# (xmax 84,2) mas a frente da bochecha z>90 so chega a |x|63
# (y1605) = fino de frente. Silhueta/curvatura = malha fonte;
# contato/selo runtime. Campo continuo pele/blush juntos:
# (1) preenche a curva submental +22 gauss(y1557,s15) gauss(x42)
# janela z45-128 (ponta do queixo z132 fora: queixo nao avanca;
# garganta profunda z<45 fora) e alonga -4 em y; (2) underside
# lateral desce -9 e avanca +5 (|x|30-84, y1578) fechando o vao
# preto com mandibula continua, xmax intacto; (3) frente da
# bochecha alarga +6 so onde z>88 (banda y1612 s26, |x|22-80):
# redondo de frente sem alargar testa nem canto. boca.fonte/
# anel/labios/nariz intocados; v1 sem o termo (4) leu sutil nas
# 3 doses e foi rejeitada: (4) recuo lateral extra -16
# ss(30,84,|x|)^1.5 banda y1618 (olho/socket/lash/brow 0,85x)
# porque a lateral z115-124 so 8-17 mm atras do centro ainda le
# placa no perfil. Teto submental z<=124: sem ele dose1,3
# projetava z143,8 alem da ponta do queixo (z132) = papada.
# FACE_FORM6=0 reproduz
# 5cd2674 (fee38c72).
if E("FACE_FORM6", 1.0):
    _dose124 = E("FACE_FORM6_DOSE", 1.3)  # v1 sutil rejeitada; 1,3 com teto submental entrou
    for _mp124 in g["meshes"][HEAD]["primitives"]:
        _mn124 = g["materials"][_mp124["material"]].get(
            "name", "") if "material" in _mp124 else ""
        if _mn124 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush",
                          "rosto.olho.claude.eye",
                          "rosto.olho.claude.socket",
                          "rosto.olho.claude.lash",
                          "rosto.olho.claude.brow"):
            continue
        _p124 = acc(_mp124["attributes"]["POSITION"]).astype(np.float64)
        _mm124 = _p124 * 1000.0
        _orig124 = _mm124.copy()
        _ax124 = np.abs(_orig124[:, 0])
        _y124 = _orig124[:, 1]
        _z124 = _orig124[:, 2]
        _wsub124 = (np.exp(-((_y124 - 1557.0) / 15.0) ** 2)
                    * np.exp(-((_orig124[:, 0] / 42.0) ** 2))
                    * ss(45, 75, _z124) * (1.0 - ss(112, 128, _z124)))
        _wund124 = (ss(30, 55, _ax124) * (1.0 - ss(68, 84, _ax124))
                    * np.exp(-((_y124 - 1578.0) / 20.0) ** 2)
                    * ss(55, 90, _z124) * (1.0 - ss(118, 132, _z124)))
        _wfront124 = (np.exp(-((_y124 - 1612.0) / 26.0) ** 2)
                      * ss(22, 48, _ax124) * (1.0 - ss(62, 80, _ax124))
                      * ss(88, 112, _z124))
        _wlat124 = (-16.0 * ss(30, 84, _ax124) ** 1.5
                    * np.exp(-((_y124 - 1618.0) / 55.0) ** 2)
                    * ss(60, 100, _z124))
        if _mn124 in ("skin.face.003", "skin.face.004", "rosto.blush"):
            _dzsub124 = np.minimum(
                _dose124 * 26.0 * _wsub124,
                np.maximum(0.0, 124.0 - _z124))
            _mm124[:, 2] += (_dzsub124
                             + _dose124 * (5.0 * _wund124 + _wlat124))
            _mm124[:, 1] += _dose124 * (-4.0 * _wsub124
                                        - 11.0 * _wund124)
            _mm124[:, 0] += (_dose124 * np.sign(_orig124[:, 0])
                             * 9.0 * _wfront124)
        else:
            _mm124[:, 2] += 0.85 * _dose124 * _wlat124
        _p2124 = _mm124 / 1000.0
        _disp124 = np.linalg.norm(_mm124 - _orig124, axis=1)
        write_acc(_mp124["attributes"]["POSITION"], _p2124.astype("f4"))
        if "indices" in _mp124 and "NORMAL" in _mp124["attributes"]:
            _idx124 = acc(_mp124["indices"]).ravel().astype(np.int64)
            _fn124 = np.cross(_p2124[_idx124[1::3]] - _p2124[_idx124[0::3]],
                              _p2124[_idx124[2::3]] - _p2124[_idx124[0::3]])
            _nn124 = np.zeros_like(_p2124)
            np.add.at(_nn124, _idx124[0::3], _fn124)
            np.add.at(_nn124, _idx124[1::3], _fn124)
            np.add.at(_nn124, _idx124[2::3], _fn124)
            _ln124 = np.linalg.norm(_nn124, axis=1, keepdims=True)
            _nn124 /= np.maximum(_ln124, 1e-12)
            _on124 = acc(_mp124["attributes"]["NORMAL"]).astype(np.float64)
            _use124 = (_ln124[:, 0] > 1e-9) & (_disp124 > 0.3)
            _on124[_use124] = _nn124[_use124]
            write_acc(_mp124["attributes"]["NORMAL"], _on124.astype("f4"))
        print("FACE_FORM6", _mn124, "disp_max_mm",
              round(float(_disp124.max()), 1),
              "xmax_mm", round(float(np.abs(_mm124[:, 0]).max()), 1),
              "ymin_mm", round(float(_mm124[:, 1].min()), 1))


# FACE_FORM7 (2026-12-26 rosto-formato6 sobre 9912efd, Lucas:
# formato bonito/convincente/redondo, superficie unica, fino de
# frente, perfil sem queixo, sem dose sutil). Medido 9912efd
# (e3604598): olho zmax139, brow zmax145, lash zmax144 contra
# pele central z118 em y1640 = olho/sobrancelha 21-27 mm a
# frente da superficie (focinho no perfil, placa montada);
# nariz prim x[-8,13] centroide x3,7 z134-138 cor
# 0,78/0,52/0,44 = retangulo cinza assimetrico de frente;
# olho so 16 mm de altura (y1630-1647) numa face xmax84.
# Silhueta/superficie = malha fonte; contato/selo runtime.
# (1) olho/lash/brow recuam -14 e socket -8 (dose) pra
# assentarem na superficie; (2) olho/lash/socket crescem
# 1,28x em y em torno de 1638 (olho visivel e grande, sem
# alargar pra borda); (3) nariz estreita 0,55x em x centrado
# em 0, recua -3 e ganha cor de pele rosada (ponta idem,
# 0,7x) = some o retangulo cinza, relevo de perfil fica.
# boca.fonte/anel/labios/pele/queixo intocados.
# FACE_FORM7=0 reproduz 9912efd (e3604598).
if E("FACE_FORM7", 1.0):
    _dose125 = E("FACE_FORM7_DOSE", 1.0)
    for _mp125 in g["meshes"][HEAD]["primitives"]:
        _mn125 = g["materials"][_mp125["material"]].get(
            "name", "") if "material" in _mp125 else ""
        if _mn125 not in ("rosto.olho.claude.eye",
                          "rosto.olho.claude.socket",
                          "rosto.olho.claude.lash",
                          "rosto.olho.claude.brow",
                          "rosto.face_nose", "rosto.face_nose_tip"):
            continue
        _p125 = acc(_mp125["attributes"]["POSITION"]).astype(np.float64)
        _mm125 = _p125 * 1000.0
        _orig125 = _mm125.copy()
        if _mn125 in ("rosto.olho.claude.eye",
                      "rosto.olho.claude.lash",
                      "rosto.olho.claude.socket"):
            _mm125[:, 1] = 1638.0 + (_orig125[:, 1] - 1638.0) * (
                1.0 + 0.28 * _dose125)
            _mm125[:, 2] -= (8.0 if "socket" in _mn125
                             else 14.0) * _dose125
        elif _mn125 == "rosto.olho.claude.brow":
            _mm125[:, 2] -= 14.0 * _dose125
            _mm125[:, 1] += 3.0 * _dose125
        else:
            _sx125 = 1.0 - (0.45 if _mn125 == "rosto.face_nose"
                            else 0.30) * _dose125
            _mm125[:, 0] = _orig125[:, 0] * _sx125
            _mm125[:, 2] -= 3.0 * _dose125
            _mat125 = g["materials"][_mp125["material"]]
            _mat125.setdefault("pbrMetallicRoughness", {})[
                "baseColorFactor"] = (
                [0.88, 0.55, 0.48, 1.0]
                if _mn125 == "rosto.face_nose"
                else [0.82, 0.46, 0.42, 1.0])
        _p2125 = _mm125 / 1000.0
        _disp125 = np.linalg.norm(_mm125 - _orig125, axis=1)
        write_acc(_mp125["attributes"]["POSITION"], _p2125.astype("f4"))
        print("FACE_FORM7", _mn125, "disp_max_mm",
              round(float(_disp125.max()), 1),
              "xrange", round(float(_mm125[:, 0].min()), 1),
              round(float(_mm125[:, 0].max()), 1),
              "yrange", round(float(_mm125[:, 1].min()), 1),
              round(float(_mm125[:, 1].max()), 1),
              "zmax_mm", round(float(_mm125[:, 2].max()), 1))


# FACE_FORM8 (2026-12-26 rosto-formato8 sobre a77411f, Lucas:
# oval redondo SEM CANTO, nada quadrado/base reta/escada, sem
# fino/esqueletico nem bochechuda/testa larga). Medido a77411f
# (efbc47e1) xmax(y) pele: 18@1545 59@1555 62@1565 65@1575
# 77@1585 78@1595 81@1605 84@1615-1635 80@1645 = salto
# queixo->mandibula + patamar de bochecha = canto quadrado.
# v1 (afunila+sobe fundo) leu quadrado de novo: xmax 24@1550
# ->59@1560, degrau pior. v2 so remapeio: xmax continuo mas
# fundo largo/chato de frente. v3 = remapeio + afunila -10 +
# fundo lateral sobe +5 (suave, sem degrau): remapeia |x|>30 pra oval convexa
# continua alvo 34@1545 48@1555 55@1565 62@1575 68@1585
# 73@1595 78@1605 81@1615 83@1625-1635 80@1645 (sem patamar,
# maximo nao sobe = sem bochechuda; centro/boca |x|<=30 fora),
# dose interpola o fator; submental central avanca +20 teto
# z<=118 desce -3 = curva de queixo no perfil sem passar da
# frente z124 (queixo presente, nao avanca/alarga).
# boca.fonte/anel/labios/olho/nariz/cabelo intocados; selo/
# bochecha/garganta = contato runtime. FACE_FORM8=0 reproduz
# a77411f (efbc47e1).
if E("FACE_FORM8", 1.0):
    _dose126 = E("FACE_FORM8_DOSE", 1.0)
    _ty126 = np.array([1535., 1545., 1555., 1565., 1575., 1585.,
                       1595., 1605., 1615., 1625., 1635., 1645.,
                       1655., 1665.])
    _tgt126 = np.array([24., 34., 48., 55., 62., 68., 73., 78.,
                        81., 83., 83., 80., 76., 72.])
    _cur126 = np.array([14., 30., 59., 62., 65., 77., 78., 81.,
                        84., 84., 84., 80., 74., 68.])
    for _mp126 in g["meshes"][HEAD]["primitives"]:
        _mn126 = g["materials"][_mp126["material"]].get(
            "name", "") if "material" in _mp126 else ""
        if _mn126 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush"):
            continue
        _p126 = acc(_mp126["attributes"]["POSITION"]).astype(np.float64)
        _mm126 = _p126 * 1000.0
        _orig126 = _mm126.copy()
        _ax126 = np.abs(_orig126[:, 0])
        _y126 = _orig126[:, 1]
        _z126 = _orig126[:, 2]
        _t126 = np.interp(_y126, _ty126, _tgt126)
        _c126 = np.interp(_y126, _ty126, _cur126)
        _s126 = np.clip((_t126 - 30.0) / np.maximum(_c126 - 30.0, 1.0),
                        0.35, 1.15)
        _s126 = 1.0 - _dose126 * (1.0 - _s126)
        _w126 = ss(30, 48, _ax126) * (1.0 - ss(1655, 1675, _y126))
        _newax126 = 30.0 + (_ax126 - 30.0) * _s126
        _mm126[:, 0] = np.sign(_orig126[:, 0]) * (
            _ax126 + _w126 * (_newax126 - _ax126))
        _wtap126 = (np.exp(-((_y126 - 1562.0) / 30.0) ** 2)
                    * ss(18, 45, _ax126) * (1.0 - ss(62, 82, _ax126))
                    * ss(70, 105, _z126))
        _wup126 = (ss(35, 65, _ax126) * (1.0 - ss(70, 84, _ax126))
                   * np.exp(-((_y126 - 1562.0) / 20.0) ** 2)
                   * ss(60, 95, _z126))
        _mm126[:, 0] -= (_dose126 * np.sign(_orig126[:, 0])
                         * 10.0 * _wtap126)
        _mm126[:, 1] += _dose126 * 5.0 * _wup126
        _wsub126 = (np.exp(-((_y126 - 1546.0) / 12.0) ** 2)
                    * np.exp(-((_orig126[:, 0] / 30.0) ** 2))
                    * ss(35, 65, _z126) * (1.0 - ss(100, 122, _z126)))
        _mm126[:, 1] += _dose126 * (-3.0 * _wsub126)
        _mm126[:, 2] += np.minimum(
            _dose126 * 20.0 * _wsub126,
            np.maximum(0.0, 118.0 - _z126))
        _p2126 = _mm126 / 1000.0
        _disp126 = np.linalg.norm(_mm126 - _orig126, axis=1)
        write_acc(_mp126["attributes"]["POSITION"], _p2126.astype("f4"))
        if "indices" in _mp126 and "NORMAL" in _mp126["attributes"]:
            _idx126 = acc(_mp126["indices"]).ravel().astype(np.int64)
            _fn126 = np.cross(_p2126[_idx126[1::3]] - _p2126[_idx126[0::3]],
                              _p2126[_idx126[2::3]] - _p2126[_idx126[0::3]])
            _nn126 = np.zeros_like(_p2126)
            np.add.at(_nn126, _idx126[0::3], _fn126)
            np.add.at(_nn126, _idx126[1::3], _fn126)
            np.add.at(_nn126, _idx126[2::3], _fn126)
            _ln126 = np.linalg.norm(_nn126, axis=1, keepdims=True)
            _nn126 /= np.maximum(_ln126, 1e-12)
            _on126 = acc(_mp126["attributes"]["NORMAL"]).astype(np.float64)
            _use126 = (_ln126[:, 0] > 1e-9) & (_disp126 > 0.3)
            _on126[_use126] = _nn126[_use126]
            write_acc(_mp126["attributes"]["NORMAL"], _on126.astype("f4"))
        print("FACE_FORM8", _mn126, "disp_max_mm",
              round(float(_disp126.max()), 1),
              "xmax_mm", round(float(np.abs(_mm126[:, 0]).max()), 1),
              "ymin_mm", round(float(_mm126[:, 1].min()), 1))


# FACE_FORM9 (2026-12-26 rosto-oval sobre c0c3e2e, Lucas 20:56:
# "rosto meio quadrado de novo", oval redondo superficie unica).
# Medido c0c3e2e (82d0b347) xmax(y) bins pele: 20@1540 26@1550
# 55@1560 62@1570 70@1580 74@1590 78@1600 81@1610 83@1620-30
# 79@1640 75@1650 = degrau +29/10mm queixo->mandibula que o
# remapeio suave FORM8 nao fechou + tercio inferior largo
# (74@1590 = 89% da bochecha) lados verticais/fundo reto +
# canto frente->lateral em penhasco (zmax bochecha 118@x50-60
# ->71@x70-80) = placa quadrada frente/3-4/perfil. Silhueta/
# curvatura = malha fonte/bake; selo/bochecha/garganta =
# contato runtime; boca.fonte/anel/olho/nariz/cabelo intocados.
# Remapeia secao inteira (todo z) |x|>24 pra oval convexa de
# inclinacao continua ~7-8/10mm alvo 30@1545 38@1555 46@1565
# 53@1575 60@1585 66@1595 72@1605 77@1615 81@1625 82@1635
# 80@1645 76@1655 (maximo nao sobe = sem bochechuda, centro/
# boca fora) + bevel do canto: frente lateral recua em z com
# |x| (curva continua, nao penhasco) + fundo da mandibula
# lateral sobe suave (underside oval, sem base reta). Queixo
# centro nao avanca/alarga. Variantes renderizadas: v1 so
# remapeio e v2 +bevel quase iguais a base (rejeitadas), v3
# +lift modesta, v4 dose1,35/bevel1,4/lift1,6 julgada (oval
# claro frente/media, sem fino/bochechuda). FACE_FORM9=0
# reproduz c0c3e2e (82d0b347).
if E("FACE_FORM9", 1.0):
    _dose127 = E("FACE_FORM9_DOSE", 1.35)
    _bev127 = E("FACE_FORM9_BEVEL", 1.4)
    _lift127 = E("FACE_FORM9_LIFT", 1.6)
    _ty127 = np.array([1535., 1545., 1555., 1565., 1575., 1585.,
                       1595., 1605., 1615., 1625., 1635., 1645.,
                       1655., 1665., 1675.])
    _tgt127 = np.array([18., 30., 38., 46., 53., 60., 66., 72.,
                        77., 81., 82., 80., 76., 71., 66.])
    _cur127 = np.array([12., 20., 34., 55., 62., 70., 74., 78.,
                        81., 83., 83., 79., 75., 69., 63.])
    for _mp127 in g["meshes"][HEAD]["primitives"]:
        _mn127 = g["materials"][_mp127["material"]].get(
            "name", "") if "material" in _mp127 else ""
        if _mn127 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush"):
            continue
        _p127 = acc(_mp127["attributes"]["POSITION"]).astype(np.float64)
        _mm127 = _p127 * 1000.0
        _orig127 = _mm127.copy()
        _ax127 = np.abs(_orig127[:, 0])
        _y127 = _orig127[:, 1]
        _z127 = _orig127[:, 2]
        _t127 = np.interp(_y127, _ty127, _tgt127)
        _c127 = np.interp(_y127, _ty127, _cur127)
        _s127 = np.clip((_t127 - 24.0) / np.maximum(_c127 - 24.0, 1.0),
                        0.30, 1.30)
        _s127 = 1.0 - _dose127 * (1.0 - _s127)
        _w127 = ss(24, 40, _ax127) * (1.0 - ss(1665, 1685, _y127))
        _newax127 = 24.0 + (_ax127 - 24.0) * _s127
        _mm127[:, 0] = np.sign(_orig127[:, 0]) * (
            _ax127 + _w127 * (_newax127 - _ax127))
        _axn127 = np.abs(_mm127[:, 0])
        _yband127 = ss(1538, 1560, _y127) * (1.0 - ss(1655, 1680, _y127))
        _wbev127 = (ss(36, 76, _axn127) ** 2 * ss(50, 95, _z127)
                    * _yband127)
        _mm127[:, 2] -= _dose127 * _bev127 * 17.0 * _wbev127
        _wlift127 = (ss(34, 66, _axn127) * (1.0 - ss(1588, 1612, _y127))
                     * ss(1542, 1562, _y127) * (1.0 - ss(88, 112, _z127)))
        _mm127[:, 1] += _dose127 * _lift127 * 6.0 * _wlift127
        _p2127 = _mm127 / 1000.0
        _disp127 = np.linalg.norm(_mm127 - _orig127, axis=1)
        write_acc(_mp127["attributes"]["POSITION"], _p2127.astype("f4"))
        if "indices" in _mp127 and "NORMAL" in _mp127["attributes"]:
            _idx127 = acc(_mp127["indices"]).ravel().astype(np.int64)
            _fn127 = np.cross(_p2127[_idx127[1::3]] - _p2127[_idx127[0::3]],
                              _p2127[_idx127[2::3]] - _p2127[_idx127[0::3]])
            _nn127 = np.zeros_like(_p2127)
            np.add.at(_nn127, _idx127[0::3], _fn127)
            np.add.at(_nn127, _idx127[1::3], _fn127)
            np.add.at(_nn127, _idx127[2::3], _fn127)
            _ln127 = np.linalg.norm(_nn127, axis=1, keepdims=True)
            _nn127 /= np.maximum(_ln127, 1e-12)
            _on127 = acc(_mp127["attributes"]["NORMAL"]).astype(np.float64)
            _use127 = (_ln127[:, 0] > 1e-9) & (_disp127 > 0.3)
            _on127[_use127] = _nn127[_use127]
            write_acc(_mp127["attributes"]["NORMAL"], _on127.astype("f4"))
        print("FACE_FORM9", _mn127, "disp_max_mm",
              round(float(_disp127.max()), 1),
              "xmax_mm", round(float(np.abs(_mm127[:, 0]).max()), 1),
              "ymin_mm", round(float(_mm127[:, 1].min()), 1))


# FACE_FORM10 (2026-12-26 rosto-oval2 sobre ea80b31, Lucas 20:56
# "rosto meio quadrado de novo" + 21:30 "magro embaixo, mas
# melhorou" + "um olho maior que o outro, bugando apos
# penetracao, fechando um dos olhos").
# Medido ea80b31 (a484f372) xmax(y) pele: 42@1560 48@1570
# 50@1580 58@1590 71@1600 77@1610 81@1620-30 79@1640 76@1650
# = salto +13/10mm em 1590->1600 + plato 1620-30 + terco
# inferior a 52-62% da bochecha (magro) + penhasco do canto
# frente->lateral (zmax bochecha 110@x50-60 -> 71@x60-70).
# Olho: prims/morph palpebra simetricos no GLB (dy min -10,16
# os dois lados, morph unico 0,51 na blow); sonda esconder
# skin.face na media = olhos simetricos abertos; sonda lid0 =
# abre os dois mas assimetria fica. Dono = pele (fill/rim do
# olho z127,6 a frente do olho z125,5) deformada por ossos/
# morphs de contato cobrindo um olho + yaw/roll da pose.
# Silhueta/curvatura e assento do olho = malha fonte/bake;
# selo/bochecha/papada = contato runtime; boca.fonte/anel
# intocados. Remapeia secao inteira |x|>24 pra oval convexa
# de inclinacao continua preenchendo abaixo do salto
# (alvo 50@1565 57@1575 63@1585 69@1595, maximo nao sobe
# 80@1625, apara plato/testa 79@1635 76@1645 72@1655) +
# bevel do canto (frente lateral recua em z com |x|, curva
# nao penhasco) + underside da mandibula sobe em curva +
# rim de pele do olho recua em z (elipse simetrica, olho
# assentado sem projetar). Queixo centro nao avanca/alarga.
# FACE_FORM10=0 reproduz ea80b31 (a484f372).
if E("FACE_FORM10", 1.0):
    _dose128 = E("FACE_FORM10_DOSE", 1.2)
    _bev128 = E("FACE_FORM10_BEVEL", 1.2)
    _lift128 = E("FACE_FORM10_LIFT", 1.2)
    _eye128 = E("FACE_FORM10_EYE", 1.3)
    _ty128 = np.array([1535., 1545., 1555., 1565., 1575., 1585.,
                       1595., 1605., 1615., 1625., 1635., 1645.,
                       1655., 1665., 1675.])
    _tgt128 = np.array([16., 24., 34., 46., 54., 61., 67., 73.,
                        78., 80., 79., 76., 72., 67., 62.])
    _cur128 = np.array([12., 17., 23., 38., 46., 49., 54., 65.,
                        75., 80., 80., 78., 73., 68., 63.])
    for _mp128 in g["meshes"][HEAD]["primitives"]:
        _mn128 = g["materials"][_mp128["material"]].get(
            "name", "") if "material" in _mp128 else ""
        if _mn128 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush"):
            continue
        _p128 = acc(_mp128["attributes"]["POSITION"]).astype(np.float64)
        _mm128 = _p128 * 1000.0
        _orig128 = _mm128.copy()
        _ax128 = np.abs(_orig128[:, 0])
        _y128 = _orig128[:, 1]
        _z128 = _orig128[:, 2]
        _t128 = np.interp(_y128, _ty128, _tgt128)
        _c128 = np.interp(_y128, _ty128, _cur128)
        _s128 = np.clip((_t128 - 24.0) / np.maximum(_c128 - 24.0, 1.0),
                        0.30, 1.45)
        _s128 = 1.0 - _dose128 * (1.0 - _s128)
        _w128 = ss(24, 40, _ax128) * (1.0 - ss(1665, 1685, _y128))
        _newax128 = 24.0 + (_ax128 - 24.0) * _s128
        _mm128[:, 0] = np.sign(_orig128[:, 0]) * (
            _ax128 + _w128 * (_newax128 - _ax128))
        _axn128 = np.abs(_mm128[:, 0])
        _yband128 = ss(1538, 1560, _y128) * (1.0 - ss(1655, 1680, _y128))
        _wbev128 = (ss(36, 76, _axn128) ** 2 * ss(50, 95, _z128)
                    * _yband128)
        _mm128[:, 2] -= _dose128 * _bev128 * 9.0 * _wbev128
        _wlift128 = (ss(34, 66, _axn128) * (1.0 - ss(1588, 1612, _y128))
                     * ss(1542, 1562, _y128) * (1.0 - ss(88, 112, _z128)))
        _mm128[:, 1] += _dose128 * _lift128 * 5.0 * _wlift128
        if _mn128 == "skin.face.003":
            _ex128 = (_ax128 - 38.0) / 30.0
            _ey128 = (_y128 - 1640.0) / 21.0
            _er128 = _ex128 ** 2 + _ey128 ** 2
            _weye128 = (1.0 - ss(0.55, 1.35, _er128)) * ss(88, 108, _z128)
            _mm128[:, 2] -= _eye128 * 6.0 * _weye128
        _p2128 = _mm128 / 1000.0
        _disp128 = np.linalg.norm(_mm128 - _orig128, axis=1)
        write_acc(_mp128["attributes"]["POSITION"], _p2128.astype("f4"))
        if "indices" in _mp128 and "NORMAL" in _mp128["attributes"]:
            _idx128 = acc(_mp128["indices"]).ravel().astype(np.int64)
            _fn128 = np.cross(_p2128[_idx128[1::3]] - _p2128[_idx128[0::3]],
                              _p2128[_idx128[2::3]] - _p2128[_idx128[0::3]])
            _nn128 = np.zeros_like(_p2128)
            np.add.at(_nn128, _idx128[0::3], _fn128)
            np.add.at(_nn128, _idx128[1::3], _fn128)
            np.add.at(_nn128, _idx128[2::3], _fn128)
            _ln128 = np.linalg.norm(_nn128, axis=1, keepdims=True)
            _nn128 /= np.maximum(_ln128, 1e-12)
            _on128 = acc(_mp128["attributes"]["NORMAL"]).astype(np.float64)
            _use128 = (_ln128[:, 0] > 1e-9) & (_disp128 > 0.3)
            _on128[_use128] = _nn128[_use128]
            write_acc(_mp128["attributes"]["NORMAL"], _on128.astype("f4"))
        print("FACE_FORM10", _mn128, "disp_max_mm",
              round(float(_disp128.max()), 1),
              "xmax_mm", round(float(np.abs(_mm128[:, 0]).max()), 1),
              "ymin_mm", round(float(_mm128[:, 1].min()), 1))

# FACE_FORM11 (2026-12-26 rosto-olho2 sobre 82f54f4, Lucas:
# "rosto magro embaixo (mas melhorou), um olho maior que o
# outro e buga apos penetracao fechando um dos olhos, meio
# quadrado antes, formato bonito/convincente redondo/oval
# sem canto, queixo no perfil sem alargar/avancar, testa nao
# larga, nao bochechuda, nao fino, superficie unica").
# Medido 82f54f4 (b13f466a) xmax(y) pele: 48@1560 54@1570
# 64@1580 67@1590 78@1600 79@1610 80@1620-30 77@1640 =
# salto +11/10mm em 1590->1600 e terco inferior 60-84% da
# bochecha (magro embaixo, trapezio). Olho marrom px frente:
# neutra imgL 67x36 imgR 76x37; media 73x40 vs 74x30;
# funda 77x38 vs 69x27; retirada 74x35 vs 78x36 simetrica.
# Dono ja provado na FORM10 (prims/morph simetricos, sonda
# esconder pele = simetrico): rim de pele deformado por
# contato cobre o olho imgR so na media/funda. Silhueta e
# assento do olho = malha fonte/bake; selo/bochecha/papada
# = contato runtime, nunca congelado; boca.fonte/anel
# intocados, queixo centro nao avanca nem alarga.
# Remapeia secao inteira |x|>24 pra oval convexa de
# inclinacao continua preenchendo o terco inferior
# (alvo 54@1565 60@1575 66@1585 72@1595 77@1605 79@1615,
# maximo nao sobe 80@1625 = sem bochechuda, testa apara)
# + bevel leve do canto + pele ao redor do olho recua em z
# (elipse larga simetrica, mais forte embaixo/fora onde a
# bochecha de contato cobre, abertura livre nos dois lados;
# sonda sem pele = olhos simetricos, rim superior so nao
# bastava: perda de altura vinha de baixo). FACE_FORM11=0
# reproduz 82f54f4 (b13f466a).
if E("FACE_FORM11", 1.0):
    _dose129 = E("FACE_FORM11_DOSE", 1.25)
    _eye129 = E("FACE_FORM11_EYE", 7.0)
    _lid129 = E("FACE_FORM11_LID", 0.25)
    _ty129 = np.array([1535., 1545., 1555., 1565., 1575., 1585.,
                       1595., 1605., 1615., 1625., 1635., 1645.,
                       1655., 1665., 1675.])
    _tgt129 = np.array([16., 26., 40., 54., 60., 66., 72., 77.,
                        79., 80., 79., 76., 72., 67., 62.])
    _cur129 = np.array([12., 20., 26., 48., 54., 64., 67., 78.,
                        79., 80., 80., 77., 74., 70., 65.])
    for _mp129 in g["meshes"][HEAD]["primitives"]:
        _mn129 = g["materials"][_mp129["material"]].get(
            "name", "") if "material" in _mp129 else ""
        if _mn129 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush"):
            continue
        _p129 = acc(_mp129["attributes"]["POSITION"]).astype(np.float64)
        _mm129 = _p129 * 1000.0
        _orig129 = _mm129.copy()
        _ax129 = np.abs(_orig129[:, 0])
        _y129 = _orig129[:, 1]
        _z129 = _orig129[:, 2]
        _t129 = np.interp(_y129, _ty129, _tgt129)
        _c129 = np.interp(_y129, _ty129, _cur129)
        _s129 = np.clip((_t129 - 24.0) / np.maximum(_c129 - 24.0, 1.0),
                        0.30, 1.60)
        _s129 = 1.0 - _dose129 * (1.0 - _s129)
        _w129 = ss(24, 40, _ax129) * (1.0 - ss(1665, 1685, _y129))
        _newax129 = 24.0 + (_ax129 - 24.0) * _s129
        _mm129[:, 0] = np.sign(_orig129[:, 0]) * (
            _ax129 + _w129 * (_newax129 - _ax129))
        _axn129 = np.abs(_mm129[:, 0])
        _yband129 = ss(1538, 1560, _y129) * (1.0 - ss(1655, 1680, _y129))
        _wbev129 = (ss(40, 78, _axn129) ** 2 * ss(50, 95, _z129)
                    * _yband129)
        _mm129[:, 2] -= _dose129 * 4.0 * _wbev129
        if _mn129 == "skin.face.003":
            _ex129 = (_ax129 - 42.0) / 38.0
            _ey129 = (_y129 - 1638.0) / 30.0
            _er129 = _ex129 ** 2 + _ey129 ** 2
            _weye129 = (1.0 - ss(0.40, 1.25, _er129)) * ss(80, 100, _z129)
            _up129 = ss(1638, 1660, _y129)
            _mm129[:, 2] -= _eye129 * (1.15 - 0.55 * _up129) * _weye129
            _mm129[:, 1] += _eye129 * _lid129 * (2.0 * _up129 - 1.0) * _weye129
        _p2129 = _mm129 / 1000.0
        _disp129 = np.linalg.norm(_mm129 - _orig129, axis=1)
        write_acc(_mp129["attributes"]["POSITION"], _p2129.astype("f4"))
        if "indices" in _mp129 and "NORMAL" in _mp129["attributes"]:
            _idx129 = acc(_mp129["indices"]).ravel().astype(np.int64)
            _fn129 = np.cross(_p2129[_idx129[1::3]] - _p2129[_idx129[0::3]],
                              _p2129[_idx129[2::3]] - _p2129[_idx129[0::3]])
            _nn129 = np.zeros_like(_p2129)
            np.add.at(_nn129, _idx129[0::3], _fn129)
            np.add.at(_nn129, _idx129[1::3], _fn129)
            np.add.at(_nn129, _idx129[2::3], _fn129)
            _ln129 = np.linalg.norm(_nn129, axis=1, keepdims=True)
            _nn129 /= np.maximum(_ln129, 1e-12)
            _on129 = acc(_mp129["attributes"]["NORMAL"]).astype(np.float64)
            _use129 = (_ln129[:, 0] > 1e-9) & (_disp129 > 0.3)
            _on129[_use129] = _nn129[_use129]
            write_acc(_mp129["attributes"]["NORMAL"], _on129.astype("f4"))
        print("FACE_FORM11", _mn129, "disp_max_mm",
              round(float(_disp129.max()), 1),
              "xmax_mm", round(float(np.abs(_mm129[:, 0]).max()), 1),
              "ymin_mm", round(float(_mm129[:, 1].min()), 1))



# FACE_FORM12 (2026-12-27 rosto-forma12 sobre 7884492, Lucas:
# formato bonito/convincente, ganho alto). Defeito: placa
# palida plana enorme no perfil/3-4 testa->bochecha->
# mandibula com canto vivo. Dono medido 7884492 (fffed9d6):
# parede lateral x>70 plana (x medio 77,3 std 2,4 mm,
# z 23..57, y 1620-1640) e penhasco no canto frente/lado:
# zmax@|x| bochecha y1600-1620 = 114@50-60, 102@60-70,
# 62@70-80; olho y1620-1640 = 90@50-60, 66@60-70. Secao
# XZ e caixa de canto vivo, nao oval: frente chata, parede
# chata, diagonal ingreme entre as duas = placa. Silhueta/
# curvatura = malha fonte/bake; selo/bochecha/papada =
# contato runtime, nunca congelado; boca.fonte/anel/olho
# intocados (guarda eliptica do olho da FORM11), queixo
# centro nao avanca/alarga, xmax nao sobe (sem bochechuda).
# Campo continuo: parede lateral envolve pra frente em z
# (convexidade frente-tras, pico no canto z~52-88, some na
# frente z>118 e atras z<18) + canto frontal recua em |x|
# (z 72-130, pico |x|~62-72) + borda traseira da parede
# recua em |x| (z<48): secao vira oval convexa, xmax fica
# no pico z~50 intacto. FACE_FORM12=0 reproduz 7884492
# (fffed9d6).
if E("FACE_FORM12", 1.0):
    _dose130 = E("FACE_FORM12_DOSE", 22.0)
    _pull130 = E("FACE_FORM12_PULL", 8.0)
    for _mp130 in g["meshes"][HEAD]["primitives"]:
        _mn130 = g["materials"][_mp130["material"]].get(
            "name", "") if "material" in _mp130 else ""
        if _mn130 not in ("skin.face.003", "skin.face.004",
                          "rosto.blush"):
            continue
        _p130 = acc(_mp130["attributes"]["POSITION"]).astype(np.float64)
        _mm130 = _p130 * 1000.0
        _orig130 = _mm130.copy()
        _ax130 = np.abs(_orig130[:, 0])
        _y130 = _orig130[:, 1]
        _z130 = _orig130[:, 2]
        _wy130 = ss(1558, 1592, _y130) * (1.0 - ss(1658, 1692, _y130))
        _ex130 = (_ax130 - 42.0) / 38.0
        _ey130 = (_y130 - 1638.0) / 30.0
        _er130 = _ex130 ** 2 + _ey130 ** 2
        _weye130 = (1.0 - ss(0.40, 1.25, _er130)) * ss(55, 85, _z130)
        _wx130 = ss(42, 72, _ax130) ** 1.5
        _wz130 = ss(18, 52, _z130) * (1.0 - ss(88, 118, _z130))
        _mm130[:, 2] += (_dose130 * _wx130 * _wz130 * _wy130
                         * (1.0 - 0.55 * _weye130))
        _wpx130 = ss(46, 62, _ax130) * (1.0 - ss(72, 82, _ax130))
        _wpz130 = ss(72, 95, _z130) * (1.0 - ss(112, 130, _z130))
        _wbx130 = ss(55, 75, _ax130) * (1.0 - ss(28, 48, _z130))
        _dx130 = -_pull130 * (_wpx130 * _wpz130
                              + 0.7 * _wbx130) * _wy130
        _mm130[:, 0] = np.sign(_orig130[:, 0]) * (_ax130 + _dx130)
        _p2130 = _mm130 / 1000.0
        _disp130 = np.linalg.norm(_mm130 - _orig130, axis=1)
        write_acc(_mp130["attributes"]["POSITION"], _p2130.astype("f4"))
        if "indices" in _mp130 and "NORMAL" in _mp130["attributes"]:
            _idx130 = acc(_mp130["indices"]).ravel().astype(np.int64)
            _fn130 = np.cross(_p2130[_idx130[1::3]] - _p2130[_idx130[0::3]],
                              _p2130[_idx130[2::3]] - _p2130[_idx130[0::3]])
            _nn130 = np.zeros_like(_p2130)
            np.add.at(_nn130, _idx130[0::3], _fn130)
            np.add.at(_nn130, _idx130[1::3], _fn130)
            np.add.at(_nn130, _idx130[2::3], _fn130)
            _ln130 = np.linalg.norm(_nn130, axis=1, keepdims=True)
            _nn130 /= np.maximum(_ln130, 1e-12)
            _on130 = acc(_mp130["attributes"]["NORMAL"]).astype(np.float64)
            _use130 = (_ln130[:, 0] > 1e-9) & (_disp130 > 0.3)
            _on130[_use130] = _nn130[_use130]
            write_acc(_mp130["attributes"]["NORMAL"], _on130.astype("f4"))
        print("FACE_FORM12", _mn130, "disp_max_mm",
              round(float(_disp130.max()), 1),
              "xmax_mm", round(float(np.abs(_mm130[:, 0]).max()), 1),
              "zmax_mm", round(float(_mm130[:, 2].max()), 1))

# FACE_BLUSH2 (2026-12-27 blush-boca sobre 5192345, Lucas:
# formato bonito/convincente, blush oval suave assentado +
# boca legivel, ganho alto). Dono medido 5192345 (59c2d50b):
# placa rosto.blush COLOR_0 alpha 0 (BLUSH_OVAL aposentou a
# placa) e o campo oval assado na pele ANTES das rodadas de
# forma le lavado -- R-G bochecha 0,077 vs fundo 0,036, so
# 11 verts com gaussiano >0,7 (posicoes finais mudaram, campo
# ficou pra tras). Detalhe de superficie = bake na malha:
# campo oval analitico reavaliado nas posicoes FINAIS (bloco
# final, apos FACE_FORM12) no COLOR_0 da skin.face.003,
# centro |x|34/y1613 rx19 ry11,5 dose 0,65 (v3; v2 dose 0,8 rx23 mancha larga no perfil rejeitada) tilt suave, plato macio
# exp(-0,5*d^1,3), gate z frontal e teto sob o olho; rosa
# difuso misturado sobre a pele existente (sem placa/faixa
# dura, segue bochecha por skinning/morph da propria pele).
# Boca legivel sem mover/comprimir/recolorir boca.fonte:
# mesmo dono/superficie -- campo labial oval na pele ao redor
# da boca (centro 0/1586 rx20 ry9, gate z frontal) + skin.lips
# da cabeca aprofundado no COLOR_0; selo/bochecha/papada =
# contato runtime, geometria/morphs/olho/queixo intocados.
# FACE_BLUSH2=0 reproduz 5192345 (59c2d50b).
if E("FACE_BLUSH2", 1.0):
    _dose131 = E("FACE_BLUSH2_DOSE", 0.65)
    _lip131 = E("FACE_BLUSH2_LIP", 0.45)
    _pink131 = np.array([1.05, 0.60, 0.64])
    _rose131 = np.array([1.02, 0.52, 0.55])
    for _mp131 in g["meshes"][HEAD]["primitives"]:
        _mn131 = g["materials"][_mp131["material"]].get(
            "name", "") if "material" in _mp131 else ""
        if _mn131 not in ("skin.face.003", "skin.lips"):
            continue
        if "COLOR_0" not in _mp131["attributes"]:
            continue
        _p131 = acc(_mp131["attributes"]["POSITION"]).astype(np.float64) * 1000.0
        _c131 = acc(_mp131["attributes"]["COLOR_0"]).astype(np.float64)
        if _mn131 == "skin.face.003":
            _a131 = np.zeros(len(_p131))
            for _sd131 in (1.0, -1.0):
                _dx131 = _p131[:, 0] - _sd131 * E("FACE_BLUSH2_CX", 34.0)
                _dy131 = _p131[:, 1] - 1613.0 + 0.16 * _sd131 * _dx131
                _d131 = (_dx131 / E("FACE_BLUSH2_RX", 19.0)) ** 2 + (_dy131 / E("FACE_BLUSH2_RY", 11.5)) ** 2
                _a131 = np.maximum(_a131, np.exp(-0.5 * _d131 ** 1.3))
            _a131 *= _dose131 * ss(E("FACE_BLUSH2_Z0", 60.0), E("FACE_BLUSH2_Z1", 92.0), _p131[:, 2]) \
                * (1.0 - ss(1638, 1654, _p131[:, 1]))
            _c131[:, :3] = _c131[:, :3] * (1.0 - _a131[:, None]) \
                + _pink131[None, :] * _a131[:, None]
            _lx131 = _p131[:, 0] / 20.0
            _ly131 = (_p131[:, 1] - 1586.0) / 9.0
            _ld131 = _lx131 ** 2 + _ly131 ** 2
            _la131 = _lip131 * np.exp(-0.5 * _ld131 ** 1.2) \
                * ss(80, 105, _p131[:, 2])
            _c131[:, :3] = _c131[:, :3] * (1.0 - _la131[:, None]) \
                + _rose131[None, :] * _la131[:, None]
            print("FACE_BLUSH2 pele dose", _dose131, "lip", _lip131,
                  "amax", round(float(_a131.max()), 3),
                  "verts_a>0.1", int((_a131 > 0.1).sum()),
                  "lip_max", round(float(_la131.max()), 3))
        else:
            _c131[:, :3] = _c131[:, :3] * (1.0 - _lip131) \
                + _rose131[None, :] * _lip131
            print("FACE_BLUSH2 skin.lips cabeca lip", _lip131,
                  "verts", len(_c131))
        write_acc(_mp131["attributes"]["COLOR_0"], _c131.astype("f4"))

# FACE_MOUTH3 (2026-12-27 boca-legivel sobre 565f2b3, Lucas:
# blush/boca/formato bonito e convincente). Defeito base na
# folha: boca neutra de frente e fenda branca minuscula entre
# os blushes, sem labio legivel; media/funda selo le, mas a
# boca some de frente. Dono medido 565f2b3 (b160d425):
# boca.fonte 36x15mm (intocada -- mover/comprimir/recolorir
# quebra mira/selo, teto provado), labio de pele da cabeca
# (skin.lips) so 8x5mm e o campo labial do FACE_BLUSH2 e
# oval unico palido rx20/ry9 -- nao separa labio superior/
# inferior nem sulco central. Superficie perioral = malha
# fonte/bake: dois montes labiais na pele (superior y1591,
# inferior y1580, relevo z +3..4mm dose 1) com sulco central
# y1586 recuado e escurecido no COLOR_0, campo continuo
# sobre skin.face.003/.004 juntas, gate z frontal. Selo/
# bochecha/papada = contato runtime, nada congelado; queixo
# nao avanca/alarga, olho/blush intocados.
# HF_FACE_MOUTH3=0 reproduz 565f2b3 (b160d425).
if E("FACE_MOUTH3", 1.0):
    _dose132 = E("FACE_MOUTH3_DOSE", 1.0)
    _rose132 = np.array([1.03, 0.44, 0.47])
    _dark132 = np.array([0.60, 0.24, 0.27])
    for _mp132 in g["meshes"][HEAD]["primitives"]:
        _mn132 = g["materials"][_mp132["material"]].get(
            "name", "") if "material" in _mp132 else ""
        if _mn132 not in ("skin.face.003", "skin.face.004"):
            continue
        _p132 = acc(_mp132["attributes"]["POSITION"]).astype(np.float64)
        _mm132 = _p132 * 1000.0
        _orig132 = _mm132.copy()
        _x132 = _orig132[:, 0]
        _y132 = _orig132[:, 1]
        _gate132 = ss(65, 100, _orig132[:, 2])
        _up132 = np.exp(-((_x132 / 19.0) ** 2)
                        - ((_y132 - 1591.0) / 3.4) ** 2)
        _lo132 = np.exp(-((_x132 / 17.0) ** 2)
                        - ((_y132 - 1580.0) / 4.2) ** 2)
        _gr132 = np.exp(-((_x132 / 20.0) ** 2)
                        - ((_y132 - 1586.0) / 1.7) ** 2)
        _dz132 = _dose132 * _gate132 * (
            3.2 * _up132 + 4.2 * _lo132 - 1.4 * _gr132)
        _mm132[:, 2] += _dz132
        _p2132 = _mm132 / 1000.0
        _disp132 = np.abs(_dz132)
        write_acc(_mp132["attributes"]["POSITION"],
                  _p2132.astype("f4"))
        if "indices" in _mp132 and "NORMAL" in _mp132["attributes"]:
            _idx132 = acc(_mp132["indices"]).ravel().astype(np.int64)
            _fn132 = np.cross(
                _p2132[_idx132[1::3]] - _p2132[_idx132[0::3]],
                _p2132[_idx132[2::3]] - _p2132[_idx132[0::3]])
            _nn132 = np.zeros_like(_p2132)
            np.add.at(_nn132, _idx132[0::3], _fn132)
            np.add.at(_nn132, _idx132[1::3], _fn132)
            np.add.at(_nn132, _idx132[2::3], _fn132)
            _ln132 = np.linalg.norm(_nn132, axis=1, keepdims=True)
            _nn132 /= np.maximum(_ln132, 1e-12)
            _on132 = acc(_mp132["attributes"]["NORMAL"]).astype(np.float64)
            _use132 = (_ln132[:, 0] > 1e-9) & (_disp132 > 0.2)
            _on132[_use132] = _nn132[_use132]
            write_acc(_mp132["attributes"]["NORMAL"],
                      _on132.astype("f4"))
        if "COLOR_0" in _mp132["attributes"]:
            _c132 = acc(_mp132["attributes"]["COLOR_0"]).astype(np.float64)
            _la132 = np.clip(_dose132 * 0.80
                             * np.maximum(_up132, _lo132)
                             * _gate132, 0.0, 0.92)
            _c132[:, :3] = _c132[:, :3] * (1.0 - _la132[:, None]) \
                + _rose132[None, :] * _la132[:, None]
            _ga132 = np.clip(_dose132 * 0.85 * _gr132
                             * _gate132, 0.0, 0.92)
            _c132[:, :3] = _c132[:, :3] * (1.0 - _ga132[:, None]) \
                + _dark132[None, :] * _ga132[:, None]
            write_acc(_mp132["attributes"]["COLOR_0"],
                      _c132.astype("f4"))
        print("FACE_MOUTH3", _mn132, "dose", _dose132,
              "dz_max_mm", round(float(_dz132.max()), 2),
              "n>1mm", int((_disp132 > 1).sum()))

# FACE_HAIRCOVER (2026-12-27 placa-perfil sobre c067eaa, Lucas:
# selo centrado, formato bonito/convincente). Defeito base:
# placa palida enorme no perfil/3-4 (testa->bochecha->
# mandibula) com orelha/blob palido e buraco preto sob a
# mandibula; disco media/funda sem anel labial (doses runtime
# haste/bojo/secao/ext-up testadas: ganho sutil ou disco
# fragmentado, teto da familia). Sondas pos-drive/esconder:
# sem cabelo a placa continua (skin.face.003) mas slab/buraco
# somem; sem skin.face.003 a placa some e o slab fica; dose
# FORM12 22->38 quase igual (leitura unshaded, nao secao);
# lift da mecha baixa vira fio pendurado (rejeitado); shade
# lateral sozinho sutil/sujo (rejeitado). Dono: mecha lateral
# do cabelo (HAIRF prim0/2/3, |x|55-140 y1520-1720 z-70..85)
# atras da parede lateral, nao cobrindo a metade traseira da
# placa/orelha como a referencia. Bloco final: campo continuo
# traz a mecha pra frente (dz+42, dy-16, dx+6 p/ fora), dose
# 30 parcial, 55 asa horizontal no perfil blow rejeitada;
# rosto/olho/boca.fonte/queixo/franja intocados, selo/
# bochecha/papada contato runtime, queixo nunca avanca.
# HF_FACE_HAIRCOVER=0 reproduz c067eaa (31cdb8f7).
if E("FACE_HAIRCOVER", 1.0):
    _dz133 = E("FACE_HAIRCOVER_DZ", 42.0)
    _dy133 = E("FACE_HAIRCOVER_DY", -16.0)
    _dx133 = E("FACE_HAIRCOVER_DX", 6.0)
    for _hi133 in (0, 2, 3):
        _mp133 = g["meshes"][HAIRF]["primitives"][_hi133]
        _p133 = acc(_mp133["attributes"]["POSITION"]).astype(np.float64)
        _mm133 = _p133 * 1000.0
        _orig133 = _mm133.copy()
        _w133 = (ss(55, 85, np.abs(_mm133[:, 0]))
                 * (1.0 - ss(105, 140, np.abs(_mm133[:, 0])))
                 * ss(1520, 1580, _mm133[:, 1])
                 * (1.0 - ss(1660, 1720, _mm133[:, 1]))
                 * (1.0 - ss(45, 85, _mm133[:, 2]))
                 * ss(-70, -30, _mm133[:, 2]))
        _mm133[:, 2] += _dz133 * _w133
        _mm133[:, 1] += _dy133 * _w133
        _mm133[:, 0] += np.sign(_mm133[:, 0]) * _dx133 * _w133
        write_acc(_mp133["attributes"]["POSITION"],
                  (_mm133 / 1000.0).astype("f4"))
        print("FACE_HAIRCOVER cabelo prim", _hi133,
              "moved", int((_w133 > 0.05).sum()),
              "dz_max_mm",
              round(float((_mm133[:, 2] - _orig133[:, 2]).max()), 1))


# FACE_FRINGE_CONFORM (2026-12-27 franja-placa sobre 703cf3d,
# Lucas: placa perfil, formato bonito/convincente). Defeito
# base folha/zoom: franja em blocos retangulares com dentes,
# triangulos de testa expostos e sobrancelha flutuando;
# perfil capacete. Medido na fonte 703cf3d (8ed85d91): borda
# da franja prim0 y1657-1672 (nivel sobrancelha y1654-1661,
# olho topo y1649) mas z125-152, prateleira 25-34 mm a
# frente da testa (pele z118 em y1660, z103 em y1700);
# wrap anterior so recuou laterais |x|>0. Mecanismo novo:
# conformar a casca frontal da franja a superficie da testa
# (alvo z pele(y)+10 mm, so excesso recua, fracao dose),
# conform sozinho (0,45/0,70/0,95) sutil rejeitado;
# fecha vaos da borda (gap16 julgado, gap10 parcial):
# dentes x+-36 y1656, vaos x+-24-30 y1670-75 descem ate
# arco continuo, olho topo y1649/sobrancelha visiveis,
# sem tocar pele/olho/boca.fonte/queixo/contato runtime.
# HF_FACE_FRINGE_CONFORM=0 reproduz 703cf3d (8ed85d91).
if E("FACE_FRINGE_CONFORM", 1.0):
    _dose134 = E("FACE_FRINGE_CONFORM_DOSE", 0.7)
    _off134 = E("FACE_FRINGE_CONFORM_OFF", 10.0)
    _mp134 = g["meshes"][HAIRF]["primitives"][0]
    _mm134 = acc(_mp134["attributes"]["POSITION"]).astype(
        np.float64) * 1000.0
    _orig134 = _mm134.copy()
    _ax134 = np.abs(_mm134[:, 0])
    _y134 = _mm134[:, 1]
    _skin134 = np.interp(_y134, [1630.0, 1660.0, 1700.0,
                                 1740.0, 1780.0, 1820.0],
                         [122.0, 118.0, 103.0, 85.0, 72.0, 60.0])
    _excess134 = np.clip(_mm134[:, 2] - (_skin134 + _off134),
                         0.0, None)
    _w134 = ((1.0 - ss(72.0, 95.0, _ax134))
             * ss(1632.0, 1652.0, _y134)
             * (1.0 - 0.55 * ss(1745.0, 1795.0, _y134))
             * ss(62.0, 92.0, _mm134[:, 2]))
    _mm134[:, 2] -= _dose134 * _excess134 * _w134
    # Fecha os vaos entre dentes (borda sobe y1670-75 em
    # x+-24-30 e laterais) descendo so a faixa da borda ate
    # arco continuo ~y1658-65; centro/dentes ficam, olho
    # topo y1649 nunca coberto.
    _gap134 = E("FACE_FRINGE_CONFORM_GAP", 16.0)
    _prof134 = (np.exp(-((_ax134 - 25.0) / 8.0) ** 2)
                + 0.72 * ss(42.0, 62.0, _ax134)
                * (1.0 - ss(68.0, 84.0, _ax134)))
    _band134 = ((1.0 - ss(1688.0, 1732.0, _y134))
                * ss(1640.0, 1656.0, _y134)
                * ss(74.0, 96.0, _orig134[:, 2]))
    _mm134[:, 1] -= _gap134 * _prof134 * _band134
    write_acc(_mp134["attributes"]["POSITION"],
              (_mm134 / 1000.0).astype("f4"))
    _recompute_normals101(_mp134)
    print("FACE_FRINGE_CONFORM dose", _dose134,
          "moved", int((np.abs(_mm134[:, 2]
                               - _orig134[:, 2]) > 0.5).sum()),
          "dz_min_mm", round(float((_mm134[:, 2]
                                    - _orig134[:, 2]).min()), 1),
          "gap", _gap134,
          "dy_min_mm", round(float((_mm134[:, 1]
                                    - _orig134[:, 1]).min()), 1))

# FACE_FRINGE_ARC3 (2026-12-27 franja-forma2 sobre 10bf7c4,
# Lucas: franja, formato bonito/convincente). Defeito base
# folha/zoom: franja reta rombuda tipo capacete, faixa alta
# de testa palida entre a borda e a sobrancelha flutuando;
# referencia tem franja mais baixa em arco varrido cobrindo
# parte da sobrancelha, testa curta. Medido na fonte
# 10bf7c4 (a0f15d8f): borda prim0 y1651-1662 reta em todo
# |x|<70, z125-135 centro (prateleira sobre pele z118 em
# y1660); sobrancelha y1654-1661, olho topo y1649. Bloco
# final: baixa a faixa da borda em arco continuo (centro
# mais, pontas leves x+-36, laterais sobem) com taper pra
# cima, e conforma o excesso z a pele(y)+6; olho nunca
# coberto, pele/olho/sobrancelha/boca.fonte/queixo/contato
# runtime intocados. HF_FACE_FRINGE_ARC3=0 reproduz
# 10bf7c4 (a0f15d8f).
if E("FACE_FRINGE_ARC3", 1.0):
    _lower135 = E("FACE_FRINGE_ARC3_LOWER", 14.0)
    _conf135 = E("FACE_FRINGE_ARC3_CONFORM", 0.5)
    _mp135 = g["meshes"][HAIRF]["primitives"][0]
    _mm135 = acc(_mp135["attributes"]["POSITION"]).astype(
        np.float64) * 1000.0
    _orig135 = _mm135.copy()
    _ax135 = np.abs(_mm135[:, 0])
    _y135 = _mm135[:, 1]
    _arch135 = (0.35 + 0.65 * np.exp(-(_ax135 / 42.0) ** 2)
                + 0.22 * np.exp(-((_ax135 - 36.0) / 7.0) ** 2))
    _band135 = (ss(1636.0, 1656.0, _y135)
                * (1.0 - ss(1685.0, 1760.0, _y135))
                * (1.0 - ss(68.0, 88.0, _ax135))
                * ss(72.0, 96.0, _orig135[:, 2]))
    _mm135[:, 1] -= _lower135 * _arch135 * _band135
    _skin135 = np.interp(_y135, [1630.0, 1660.0, 1700.0,
                                 1740.0, 1780.0, 1820.0],
                         [122.0, 118.0, 103.0, 85.0, 72.0, 60.0])
    _excess135 = np.clip(_orig135[:, 2] - (_skin135 + 6.0),
                         0.0, None)
    _w135 = ((1.0 - ss(72.0, 95.0, _ax135))
             * ss(1632.0, 1652.0, _y135)
             * (1.0 - 0.55 * ss(1745.0, 1795.0, _y135))
             * ss(62.0, 92.0, _orig135[:, 2]))
    _mm135[:, 2] -= _conf135 * _excess135 * _w135
    write_acc(_mp135["attributes"]["POSITION"],
              (_mm135 / 1000.0).astype("f4"))
    _recompute_normals101(_mp135)
    print("FACE_FRINGE_ARC3 lower", _lower135,
          "conform", _conf135,
          "moved", int((np.abs(_mm135[:, 1]
                               - _orig135[:, 1]) > 0.5).sum()),
          "dy_min_mm", round(float((_mm135[:, 1]
                                    - _orig135[:, 1]).min()), 1),
          "dz_min_mm", round(float((_mm135[:, 2]
                                    - _orig135[:, 2]).min()), 1))


# FACE_FRINGE_STRAND2 (2026-12-27 franja-forma3 sobre 869c346,
# Lucas: franja, formato bonito/convincente). Defeito base
# folha: franja capacete rombuda com dentes leves, mechas
# laterais em massa larga; referencia mechas pontudas com
# separacao leve e laterais estreitas emoldurando. Medido
# 869c346 (558dca49): borda prim0 y1640-1656 z125-130,
# massa lateral ate |x|188, mechas prim2/3 x49-114
# y1541-1724. Bloco final: entalhes entre pontas sobem
# (x+-18/+-54), pontas descem leve (0/+-36) sem cobrir
# olho, taper lateral recolhe massa baixa pra dentro;
# pele/olho/boca.fonte/queixo/contato runtime intocados.
# HF_FACE_FRINGE_STRAND2=0 reproduz 869c346 (558dca49).
if E("FACE_FRINGE_STRAND2", 1.0):
    _notch136 = E("FACE_FRINGE_STRAND2_NOTCH", 10.0)
    _tip136 = E("FACE_FRINGE_STRAND2_TIP", 5.0)
    _side136 = E("FACE_FRINGE_STRAND2_SIDE", 14.0)
    for _hi136 in (0, 2, 3):
        _mp136 = g["meshes"][HAIRF]["primitives"][_hi136]
        _mm136 = acc(_mp136["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _orig136 = _mm136.copy()
        _ax136 = np.abs(_mm136[:, 0])
        _y136 = _mm136[:, 1]
        if _hi136 == 0:
            _band136 = (ss(1634.0, 1652.0, _y136)
                        * (1.0 - ss(1672.0, 1712.0, _y136))
                        * (1.0 - ss(66.0, 84.0, _ax136))
                        * ss(78.0, 98.0, _orig136[:, 2]))
            _not136 = (np.exp(-((_ax136 - 18.0) / 6.0) ** 2)
                       + 0.85 * np.exp(-((_ax136 - 54.0) / 6.0) ** 2))
            _tipf136 = (np.exp(-(_ax136 / 7.0) ** 2)
                        + 0.9 * np.exp(-((_ax136 - 36.0) / 7.0) ** 2))
            _mm136[:, 1] += (_notch136 * _not136
                             - _tip136 * _tipf136) * _band136
        _tap136 = (ss(62.0, 112.0, _ax136)
                   * (1.0 - ss(1600.0, 1700.0, _y136))
                   * ss(1455.0, 1505.0, _y136))
        _mm136[:, 0] -= np.sign(_mm136[:, 0]) * _side136 * _tap136
        write_acc(_mp136["attributes"]["POSITION"],
                  (_mm136 / 1000.0).astype("f4"))
        _recompute_normals101(_mp136)
        print("FACE_FRINGE_STRAND2 prim", _hi136,
              "moved", int((np.abs(_mm136 - _orig136).max(1) > 0.5).sum()),
              "dy", round(float((_mm136[:,1]-_orig136[:,1]).min()),1),
              round(float((_mm136[:,1]-_orig136[:,1]).max()),1),
              "dx_max", round(float(np.abs(_mm136[:,0]-_orig136[:,0]).max()),1))


# FACE_FRINGE_LIFT (2026-12-27 rosto-forma13 sobre 03b5c97,
# Lucas: franja, formato bonito/convincente). Defeito base
# folha: franja pesada reta cobrindo sobrancelha/topo do
# olho, placa perfil, disco media/funda, boca pequena.
# Variantes placa FACE_FORM13 renderizadas e rejeitadas
# (quase iguais, bochecha rosa projetando). Medido 03b5c97
# (f54a74fe): borda franja prim0 y1640-1656 z125-131 sobre
# olho y1628-1649 e brow y1654-1661; referencia franja
# acima da sobrancelha, olho/brow legiveis. Silhueta cabelo
# malha fonte; contato runtime. Borda sobe em arco continuo
# (centro mais, laterais menos, pontas preservadas pelo
# relevo STRAND2), massa alta acompanha suave; pele/olho/
# boca.fonte/queixo intocados, sem testa larga (laterais
# fechadas). HF_FACE_FRINGE_LIFT=0 reproduz 03b5c97
# (f54a74fe). Dose: HF_FACE_FRINGE_LIFT_MM.
if E("FACE_FRINGE_LIFT", 1.0):
    _lift137 = E("FACE_FRINGE_LIFT_MM", 12.0)
    _mp137 = g["meshes"][HAIRF]["primitives"][0]
    _mm137 = acc(_mp137["attributes"]["POSITION"]).astype(
        np.float64) * 1000.0
    _orig137 = _mm137.copy()
    _ax137 = np.abs(_orig137[:, 0])
    _y137 = _orig137[:, 1]
    _band137 = (ss(1628.0, 1650.0, _y137)
                * (1.0 - ss(1682.0, 1745.0, _y137))
                * (1.0 - ss(58.0, 86.0, _ax137))
                * ss(72.0, 100.0, _orig137[:, 2]))
    _arc137 = 1.0 - 0.45 * ss(18.0, 62.0, _ax137)
    _mm137[:, 1] += _lift137 * _arc137 * _band137
    _mm137[:, 2] -= 0.25 * _lift137 * _arc137 * _band137
    write_acc(_mp137["attributes"]["POSITION"],
              (_mm137 / 1000.0).astype("f4"))
    _recompute_normals101(_mp137)
    print("FACE_FRINGE_LIFT moved",
          int((np.abs(_mm137 - _orig137).max(1) > 0.5).sum()),
          "dy_max", round(float((_mm137[:, 1]
                                 - _orig137[:, 1]).max()), 1))

# FACE_FRINGE_SWEEP (2026-12-27 franja-forma4 sobre dc47d17,
# Lucas: franja, formato bonito/convincente). Defeito base
# folha/zoom: borda da franja em dentes zigzag (pontas
# y1645 em x+-35, centro y1650, entalhes y1658-62,
# amplitude ~15 mm) e mechas laterais em slab largo
# (prim2/3 x49-100) emoldurando pesado; referencia franja
# varrida macia, onda leve, mechas estreitas. Rodadas
# baixar/subir/pontas ja oscilaram: mecanismo novo e
# remapear a borda pra onda continua de amplitude ~6 mm
# (alvo y(x), so faixa da borda, massa alta intacta) +
# varredura lateral leve da faixa + taper das mechas
# laterais recolhendo a borda externa. Pele/olho/brow/
# boca.fonte/queixo intocados, contato runtime, olho
# nunca coberto (alvo >= y1650, olho topo y1649).
# HF_FACE_FRINGE_SWEEP=0 reproduz dc47d17 (a9320e9f).
# Dose: HF_FACE_FRINGE_SWEEP_DOSE.
if E("FACE_FRINGE_SWEEP", 1.0):
    _dose138 = E("FACE_FRINGE_SWEEP_DOSE", 1.0)
    for _hi138 in (0, 2, 3):
        _mp138 = g["meshes"][HAIRF]["primitives"][_hi138]
        _mm138 = acc(_mp138["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _orig138 = _mm138.copy()
        _ax138 = np.abs(_orig138[:, 0])
        _y138 = _orig138[:, 1]
        if _hi138 == 0:
            _tgt138 = (1659.0
                       - 6.0 * np.exp(-((_ax138 - 35.0) / 20.0) ** 2)
                       - 4.0 * np.exp(-(_ax138 / 16.0) ** 2)
                       + 7.0 * ss(58.0, 82.0, _ax138))
            _band138 = (np.exp(-((_y138 - 1656.0) / 26.0) ** 2)
                        * (1.0 - ss(70.0, 92.0, _ax138))
                        * ss(78.0, 100.0, _orig138[:, 2]))
            _mm138[:, 1] += (_dose138 * (_tgt138 - _y138)
                             * _band138)
            _mm138[:, 0] += _dose138 * 7.0 * _band138
            _mm138[:, 2] -= _dose138 * 3.0 * _band138
        else:
            _tap138 = (ss(72.0, 100.0, _ax138)
                       * ss(1520.0, 1580.0, _y138)
                       * (1.0 - ss(1660.0, 1730.0, _y138)))
            _mm138[:, 0] -= (np.sign(_orig138[:, 0])
                             * _dose138 * 11.0 * _tap138)
            _mm138[:, 2] -= _dose138 * 6.0 * _tap138
        write_acc(_mp138["attributes"]["POSITION"],
                  (_mm138 / 1000.0).astype("f4"))
        _recompute_normals101(_mp138)
        print("FACE_FRINGE_SWEEP prim", _hi138,
              "dose", _dose138,
              "moved", int((np.abs(_mm138 - _orig138).max(1)
                            > 0.5).sum()),
              "dy", round(float((_mm138[:, 1]
                                 - _orig138[:, 1]).min()), 1),
              round(float((_mm138[:, 1]
                           - _orig138[:, 1]).max()), 1),
              "dx_max", round(float(np.abs(
                  _mm138[:, 0] - _orig138[:, 0]).max()), 1))


# FACE_HAIR_NARROW (2026-12-27 franja-forma5 sobre
# 616a3d8, Lucas: franja, formato bonito/convincente).
# Defeito base folha/zoom: franja capacete reta e massa
# lateral do cabelo em fitas largas emoldurando pesado
# (slab sob a mandibula no perfil); referencia cabelo
# estreito junto ao rosto. Medido 616a3d8 (3397ccb8):
# borda franja y1652-1659 reta |x|<70, prim0 |x| max
# 174 em y1540 e 145 em y1580 contra cabeca |x|80 --
# massa lateral 2x a largura da cabeca. Canais em z na
# franja (GROOVE) abrem triangulos de testa (casca ~7 mm
# sobre a pele) e diagonal da borda (DIAG) le sutil com
# entalhe: ambos renderizados e rejeitados nesta rodada.
# Mecanismo: recolher a massa lateral prim0 |x|>90 pra
# junto da cabeca, progressivo com a distancia e mais
# forte embaixo; franja frontal/olho/brow/pele/
# boca.fonte/queixo intocados, contato runtime.
# HF_FACE_HAIR_NARROW=0 reproduz 616a3d8 (3397ccb8).
# Dose: HF_FACE_HAIR_NARROW_DOSE.
if E("FACE_HAIR_NARROW", 1.0):
    _dose139 = E("FACE_HAIR_NARROW_DOSE", 1.0)
    _mp139 = g["meshes"][HAIRF]["primitives"][0]
    _mm139 = acc(_mp139["attributes"]["POSITION"]).astype(
        np.float64) * 1000.0
    _orig139 = _mm139.copy()
    _ax139 = np.abs(_orig139[:, 0])
    _y139 = _orig139[:, 1]
    _pull139 = (np.clip(_ax139 - 90.0, 0.0, 84.0) * 0.38
                * (1.0 - 0.55 * ss(1600.0, 1760.0, _y139))
                * ss(1440.0, 1500.0, _y139))
    _mm139[:, 0] -= (np.sign(_orig139[:, 0])
                     * _dose139 * _pull139)
    write_acc(_mp139["attributes"]["POSITION"],
              (_mm139 / 1000.0).astype("f4"))
    _recompute_normals101(_mp139)
    print("FACE_HAIR_NARROW dose", _dose139,
          "moved", int((np.abs(_mm139 - _orig139).max(1)
                        > 0.5).sum()),
          "dx_max", round(float(np.abs(
              _mm139[:, 0] - _orig139[:, 0]).max()), 1),
          "xmax", round(float(np.abs(_mm139[:, 0]).max()), 1))


# FACE_HAIR_TIP (2026-12-27 cabelo-forma6 sobre 86989ba,
# Lucas: cabelo, formato bonito/convincente). Defeito base
# folha: massa inferior do cabelo em fitas largas/longas
# abaixo da mandibula (slab sob queixo no perfil, moldura
# pesada de frente); referencia mechas estreitas terminando
# perto da mandibula/gargantilha. Medido 86989ba (b3776673):
# prim0 xmax 136-143 em y1460-1580 contra cabeca |x|80,
# fundo y1467 (78 mm abaixo do queixo y1545), z ate 79 na
# faixa da mandibula. NARROW maior comprimiu tudo e foi
# rejeitado; mecanismo novo e so a ponta inferior: sobe o
# fundo progressivo pra fora, recolhe |x| so abaixo de
# y1580 e recua z da mecha frontal baixa; franja/olho/
# pele/boca.fonte/queixo intocados, contato runtime.
# HF_FACE_HAIR_TIP=0 reproduz 86989ba (b3776673).
# Dose: HF_FACE_HAIR_TIP_DOSE.
if E("FACE_HAIR_TIP", 1.0):
    _dose140 = E("FACE_HAIR_TIP_DOSE", 1.0)
    for _hi140 in (0, 2, 3):
        _mp140 = g["meshes"][HAIRF]["primitives"][_hi140]
        _mm140 = acc(_mp140["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _orig140 = _mm140.copy()
        _ax140 = np.abs(_orig140[:, 0])
        _y140 = _orig140[:, 1]
        _low140 = (1.0 - ss(1520.0, 1610.0, _y140))
        _out140 = ss(55.0, 110.0, _ax140)
        if _hi140 == 0:
            _mm140[:, 1] += (_dose140 * 52.0 * _low140
                             * (0.35 + 0.65 * _out140))
            _mm140[:, 0] -= (np.sign(_orig140[:, 0]) * _dose140
                             * np.clip(_ax140 - 82.0, 0.0, 61.0)
                             * 0.34 * _low140)
            _mm140[:, 2] -= (_dose140 * 20.0 * _low140
                             * _out140
                             * ss(0.0, 55.0, _orig140[:, 2]))
        else:
            _mm140[:, 1] += _dose140 * 30.0 * _low140
            _mm140[:, 0] -= (np.sign(_orig140[:, 0])
                             * _dose140 * 8.0 * _low140)
            _mm140[:, 2] -= _dose140 * 14.0 * _low140
        write_acc(_mp140["attributes"]["POSITION"],
                  (_mm140 / 1000.0).astype("f4"))
        _recompute_normals101(_mp140)
        print("FACE_HAIR_TIP prim", _hi140, "dose", _dose140,
              "moved", int((np.abs(_mm140 - _orig140).max(1)
                            > 0.5).sum()),
              "dy_max", round(float((_mm140[:, 1]
                                     - _orig140[:, 1]).max()), 1),
              "dx_max", round(float(np.abs(
                  _mm140[:, 0] - _orig140[:, 0]).max()), 1),
              "ymin", round(float(_mm140[:, 1].min()), 1),
              "xmax", round(float(np.abs(_mm140[:, 0]).max()), 1))

# FACE_HAIR_EDGE (2026-12-27 cabelo-forma7 sobre 1cc19fc,
# Lucas: cabelo, formato bonito/convincente). Defeito base
# folha/zoom: placa palida plana enorme no perfil/3-4 com
# borda de cabelo quase vertical e orelha/blob palido sob a
# mecha; referencia mecha lateral diagonal cobrindo
# tempora/orelha, ponta perto da mandibula, bochecha curva
# exposta so na frente. Medido 1cc19fc (123d289c): pele
# lateral |x|>55 y1580-1660 z8..108 xmax80; cabelo prim0
# lateral so alcanca z61-64 em y1580-1620 (cobre metade
# traseira), mechas prim2/3 z0-28 embaixo subindo diagonal
# ate z104 no topo. HAIRCOVER ja trouxe z-70..45; mecanismo
# novo e a borda frontal da mecha (z20..75): avanca em dz
# progressivo, ponta desce leve, sem tocar franja/olho/
# pele/boca.fonte/queixo; selo/bochecha contato runtime.
# HF_FACE_HAIR_EDGE=0 reproduz 1cc19fc (123d289c).
# Dose: HF_FACE_HAIR_EDGE_DOSE.
if E("FACE_HAIR_EDGE", 1.0):
    _dose141 = E("FACE_HAIR_EDGE_DOSE", 1.0)
    for _hi141 in (0, 2, 3):
        _mp141 = g["meshes"][HAIRF]["primitives"][_hi141]
        _mm141 = acc(_mp141["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _orig141 = _mm141.copy()
        _ax141 = np.abs(_orig141[:, 0])
        _y141 = _orig141[:, 1]
        _z141 = _orig141[:, 2]
        if _hi141 == 0:
            _w141 = (ss(65.0, 90.0, _ax141)
                     * (1.0 - ss(115.0, 135.0, _ax141))
                     * ss(1540.0, 1580.0, _y141)
                     * (1.0 - ss(1660.0, 1710.0, _y141))
                     * ss(15.0, 45.0, _z141)
                     * (1.0 - ss(68.0, 95.0, _z141)))
            _mm141[:, 2] += _dose141 * 30.0 * _w141
            _mm141[:, 1] -= (_dose141 * 10.0 * _w141
                             * (1.0 - ss(1580.0, 1640.0, _y141)))
            _mm141[:, 0] += (np.sign(_orig141[:, 0])
                             * _dose141 * 4.0 * _w141)
        else:
            _w141 = (ss(45.0, 70.0, _ax141)
                     * (1.0 - ss(1620.0, 1700.0, _y141))
                     * ss(1540.0, 1570.0, _y141)
                     * (1.0 - ss(28.0, 58.0, _z141)))
            _mm141[:, 2] += _dose141 * 22.0 * _w141
            _mm141[:, 1] -= _dose141 * 8.0 * _w141
            _mm141[:, 0] += (np.sign(_orig141[:, 0])
                             * _dose141 * 3.0 * _w141)
        write_acc(_mp141["attributes"]["POSITION"],
                  (_mm141 / 1000.0).astype("f4"))
        _recompute_normals101(_mp141)
        print("FACE_HAIR_EDGE prim", _hi141, "dose", _dose141,
              "moved", int((np.abs(_mm141 - _orig141).max(1)
                            > 0.5).sum()),
              "dz_max", round(float((_mm141[:, 2]
                                     - _orig141[:, 2]).max()), 1),
              "dy_min", round(float((_mm141[:, 1]
                                     - _orig141[:, 1]).min()), 1))

# FACE_FRINGE_STRAND3 (2026-12-27 cabelo-placa sobre
# 0ae4864, Lucas: cabelo/placa, formato bonito/
# convincente). Defeito base folha/zoom: franja reta
# rombuda tipo capacete, borda horizontal sobre a
# sobrancelha, placa frontal do perfil, disco sem anel,
# boca repouso pequena. Referencia: franja em mechas com
# ponta central e entalhes, testa curta. Medido 0ae4864
# (3192cc14): borda prim0 y1652-1658 reta em |x|<75,
# z116-127, sobrancelha y1654-1661, olho topo y1649.
# LIFT/SWEEP achataram as pontas do STRAND2 pra onda de
# ~6 mm; mecanismo e a curva da borda em amplitude maior
# e suave (ponta central -13, entalhes x+-32 +5, pontas
# laterais x+-58 -5), taper pra cima, sem canal em z
# (teto: abre testa) e sem cobrir o olho. Variantes
# FACE_HAIR_BACK 0,7/1,0/1,3 renderizadas e rejeitadas
# antes: massa traseira oculta, diff perfil ~0-0,2%.
# Pele/olho/sobrancelha/boca.fonte/queixo intocados,
# contato runtime. HF_FACE_FRINGE_STRAND3=0 reproduz
# 0ae4864 (3192cc14). Dose: HF_FACE_FRINGE_STRAND3_DOSE.
if E("FACE_FRINGE_STRAND3", 1.0):
    _dose142 = E("FACE_FRINGE_STRAND3_DOSE", 1.0)
    _mp142 = g["meshes"][HAIRF]["primitives"][0]
    _mm142 = acc(_mp142["attributes"]["POSITION"]).astype(
        np.float64) * 1000.0
    _orig142 = _mm142.copy()
    _ax142 = np.abs(_orig142[:, 0])
    _y142 = _orig142[:, 1]
    _z142 = _orig142[:, 2]
    _curve142 = (-13.0 * np.exp(-((_orig142[:, 0] / 18.0) ** 2))
                 + 5.0 * np.exp(-(((_ax142 - 32.0) / 14.0) ** 2))
                 - 5.0 * np.exp(-(((_ax142 - 58.0) / 12.0) ** 2)))
    _w142 = (ss(80.0, 105.0, _z142)
             * (1.0 - ss(72.0, 88.0, _ax142))
             * ss(1620.0, 1650.0, _y142)
             * (1.0 - ss(1700.0, 1780.0, _y142)))
    _mm142[:, 1] += _dose142 * _curve142 * _w142
    _mm142[:, 2] += (_dose142 * _w142
                     * (8.0 * np.exp(-(((_ax142 - 32.0) / 16.0) ** 2))
                        + 4.0 * np.exp(-((_orig142[:, 0] / 20.0) ** 2))))
    write_acc(_mp142["attributes"]["POSITION"],
              (_mm142 / 1000.0).astype("f4"))
    _recompute_normals101(_mp142)
    print("FACE_FRINGE_STRAND3 dose", _dose142,
          "moved", int((np.abs(_mm142 - _orig142).max(1)
                        > 0.5).sum()),
          "dy_min", round(float((_mm142[:, 1]
                                 - _orig142[:, 1]).min()), 1),
          "dy_max", round(float((_mm142[:, 1]
                                 - _orig142[:, 1]).max()), 1))



# FACE_HAIR_DIAGONAL (2026-12-27 placa-forma8 sobre
# 2f54315, Lucas: franja/placa, formato bonito/
# convincente). Defeito base folha/zoom: placa frontal
# do perfil parede palida vertical testa->bochecha->
# mandibula, slab inferior retangular contra borda de
# cabelo quase vertical; disco sem anel, pontos sob
# olho, boca repouso pequena. Dono medido 2f54315
# (f76891f3): parede lateral x>65 y1580-1660 normal
# |x| 0,85-0,88; cabelo prim0 lateral |x|>55 alcanca
# z90-94 em y1580-1640 (borda vertical), referencia
# mecha lateral diagonal tempora->mandibula cobrindo
# orelha/slab, bochecha frontal exposta em triangulo.
# Variantes FACE_PROFILE_JAWOVAL 0,7/1,0/1,3 (recolher
# bordas da parede em |x| + levantar fundo lateral)
# renderizadas e rejeitadas: quase iguais no zoom
# (perfil 0,61-0,95%), placa segue -- teto da dose na
# pele. Mecanismo novo: so a faixa inferior da borda
# da mecha avanca em diagonal (pico y1560-1610, some
# no topo y>1660 e na franja), ponta desce leve perto
# da mandibula; HAIR_EDGE uniforme 1,3 virou asa, aqui
# o avanco e localizado embaixo. Dose 0,7 julgada;
# 1,0/1,3 cobrem o olho no perfil media/funda e viram
# massa/asa horizontal, rejeitadas renderizadas. Pele/olho/boca.fonte/
# queixo intocados, queixo nao avanca/alarga, selo/
# bochecha contato runtime.
# HF_FACE_HAIR_DIAGONAL=0 reproduz 2f54315 (f76891f3).
# Dose: HF_FACE_HAIR_DIAGONAL_DOSE.
if E("FACE_HAIR_DIAGONAL", 1.0):
    _dose143 = E("FACE_HAIR_DIAGONAL_DOSE", 0.7)
    for _hi143 in (0, 2, 3):
        _mp143 = g["meshes"][HAIRF]["primitives"][_hi143]
        _mm143 = acc(_mp143["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _orig143 = _mm143.copy()
        _ax143 = np.abs(_orig143[:, 0])
        _y143 = _orig143[:, 1]
        _z143 = _orig143[:, 2]
        _w143 = (ss(52.0, 78.0, _ax143)
                 * (1.0 - ss(122.0, 150.0, _ax143))
                 * ss(1518.0, 1560.0, _y143)
                 * (1.0 - ss(1608.0, 1662.0, _y143))
                 * ss(32.0, 68.0, _z143)
                 * (1.0 - ss(90.0, 112.0, _z143)))
        _amp143 = 24.0 if _hi143 == 0 else 16.0
        _mm143[:, 2] += _dose143 * _amp143 * _w143
        _mm143[:, 1] -= (_dose143 * 9.0 * _w143
                         * (1.0 - ss(1578.0, 1630.0, _y143)))
        _mm143[:, 0] += (np.sign(_orig143[:, 0])
                         * _dose143 * 4.0 * _w143)
        write_acc(_mp143["attributes"]["POSITION"],
                  (_mm143 / 1000.0).astype("f4"))
        _recompute_normals101(_mp143)
        print("FACE_HAIR_DIAGONAL prim", _hi143, "dose", _dose143,
              "moved", int((np.abs(_mm143 - _orig143).max(1)
                            > 0.5).sum()),
              "dz_max", round(float((_mm143[:, 2]
                                     - _orig143[:, 2]).max()), 1),
              "dy_min", round(float((_mm143[:, 1]
                                     - _orig143[:, 1]).min()), 1))





# FACE_HAIR_STRAND_EDGE (2026-12-27 placa-forma9 sobre
# 5d1e94a, Lucas: formato bonito/convincente, superficie
# unica, ganho alto). Defeito base folha/zoom: borda
# inferior da mecha horizontal no blow perfil -- asa/
# prateleira preta reta sobre bochecha/mandibula, ponta
# rombuda apontando pra frente; placa frontal menor,
# disco sem anel, pontos sob olho, boca repouso
# pequena. Dono medido 5d1e94a (08436ac1): cabelo prim0
# lateral |x|>50 fundo ymin 1519-1558 quase constante
# em z20..120 (prateleira), zmax 105-108 em y1520-1640;
# prim2/3 fundo y1565 em z20-53. Referencia: mecha
# lateral termina em pontas de mecha sobre a mandibula,
# borda inferior recortada, nunca prateleira reta.
# Mecanismo novo (nao avancar/recuar a borda, tetos
# HAIR_EDGE/DIAGONAL): entalhes ao longo de z na faixa
# inferior -- vales sobem dy ate ~22 e recuam dz leve,
# pontas em z~45/80/112 ficam baixas cobrindo o slab;
# some acima de y1645 (olho/franja intactos) e atras
# de z0. Pele/olho/boca.fonte/queixo intocados, queixo
# nao avanca/alarga, selo/bochecha contato runtime.
# HF_FACE_HAIR_STRAND_EDGE=0 reproduz 5d1e94a (08436ac1).
# Dose: HF_FACE_HAIR_STRAND_EDGE_DOSE.
if E("FACE_HAIR_STRAND_EDGE", 1.0):
    _dose144 = E("FACE_HAIR_STRAND_EDGE_DOSE", 1.0)
    for _hi144 in (0, 2, 3):
        _mp144 = g["meshes"][HAIRF]["primitives"][_hi144]
        _mm144 = acc(_mp144["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _orig144 = _mm144.copy()
        _ax144 = np.abs(_orig144[:, 0])
        _y144 = _orig144[:, 1]
        _z144 = _orig144[:, 2]
        _w144 = (ss(50.0, 76.0, _ax144)
                 * (1.0 - ss(122.0, 150.0, _ax144))
                 * ss(1496.0, 1536.0, _y144)
                 * (1.0 - ss(1588.0, 1648.0, _y144))
                 * ss(-6.0, 26.0, _z144)
                 * (1.0 - ss(108.0, 132.0, _z144)))
        _val144 = 0.5 + 0.5 * np.cos(
            2.0 * np.pi * (_z144 - 28.0) / 35.0)
        _amp144 = 24.0 if _hi144 == 0 else 14.0
        _mm144[:, 1] += _dose144 * _amp144 * _w144 * _val144
        _mm144[:, 2] -= _dose144 * 7.0 * _w144 * _val144
        write_acc(_mp144["attributes"]["POSITION"],
                  (_mm144 / 1000.0).astype("f4"))
        _recompute_normals101(_mp144)
        print("FACE_HAIR_STRAND_EDGE prim", _hi144, "dose",
              _dose144,
              "moved", int((np.abs(_mm144 - _orig144).max(1)
                            > 0.5).sum()),
              "dy_max", round(float((_mm144[:, 1]
                                     - _orig144[:, 1]).max()), 1),
              "dz_min", round(float((_mm144[:, 2]
                                     - _orig144[:, 2]).min()), 1))


# FACE_DEFAULT_FEATURES (2026-12-27 rosto-default2 sobre
# 7a6a6d1, Lucas: rosto estranho por default, formato
# bonito/convincente). Defeito base zoom neutra: triangulo
# branco no centro da boca e mancha branca vertical do
# nariz contra referencia (nariz pequeno rosa/pele, boca
# rosa legivel sem branco). Dono provado por hidesurf
# pos-drive: sem face_nose some a mancha, sem skin.lips
# some o triangulo. Causa medida fe26c12c: prims
# rosto.face_nose/_tip (34+26 verts, z131-138) e skin.lips
# legado da cabeca (656 verts, 8x5mm, z114-120) sao as
# unicas do rosto SEM COLOR_0; runtime liga
# vertex_color_use_as_albedo nelas => branco puro
# unshaded/sombreado, ignorando a cor rosa do material.
# Detalhe de superficie = bake na malha: COLOR_0 assado
# nas tres prims (nariz gradiente pele->ponta rosa, labio
# legado rosa labial), geometria/morphs (boca_haste dz35
# do legado)/boca.fonte/selo runtime intocados, queixo nao
# avanca/alarga. HF_FACE_DEFAULT_FEATURES=0 reproduz
# 7a6a6d1 (fe26c12c). Dose interpola branco->alvo:
# HF_FACE_DEFAULT_FEATURES_DOSE.
if E("FACE_DEFAULT_FEATURES", 1.0):
    _dose145 = E("FACE_DEFAULT_FEATURES_DOSE", 1.0)
    for _pi145 in (4, 7, 8):
        _mp145 = g["meshes"][HEAD]["primitives"][_pi145]
        _mn145 = g["materials"][_mp145["material"]].get("name", "")
        assert "COLOR_0" not in _mp145["attributes"], _mn145
        _mm145 = acc(_mp145["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        if _mn145 == "skin.lips":
            _t145 = np.clip((_mm145[:, 1] - 1588.0) / 5.0, 0, 1)
            _col145 = (np.array([0.95, 0.62, 0.58])[None, :]
                       * (1 - _t145[:, None])
                       + np.array([0.93, 0.50, 0.48])[None, :]
                       * _t145[:, None])
        elif _mn145 == "rosto.face_nose_tip":
            _t145 = np.clip(np.abs(_mm145[:, 0]) / 8.0, 0, 1)
            _col145 = (np.array([0.955, 0.74, 0.70])[None, :]
                       * (1 - _t145[:, None])
                       + np.array([0.94, 0.68, 0.64])[None, :]
                       * _t145[:, None])
        else:
            _t145 = np.clip((1630.0 - _mm145[:, 1]) / 16.0, 0, 1)
            _col145 = (np.array([0.97, 0.86, 0.83])[None, :]
                       * (1 - _t145[:, None])
                       + np.array([0.955, 0.76, 0.72])[None, :]
                       * _t145[:, None])
        _col145 = np.clip(1.0 + _dose145 * (_col145 - 1.0), 0, 1)
        _rgba145 = np.hstack([_col145,
                              np.ones((len(_col145), 1))]).astype("f4")
        _mp145["attributes"]["COLOR_0"] = add_acc(
            _rgba145, "VEC4", 5126)
        print("FACE_DEFAULT_FEATURES", _mn145, "dose", _dose145,
              "verts", len(_rgba145),
              "rgb_mean", _col145.mean(0).round(3).tolist())


# FACE_BLUSH3 (2026-12-27 rosto-default3 sobre 0e8209a,
# Lucas: rosto estranho por default, formato bonito e
# convincente). Defeito base na folha/zoom neutra: dois
# circulos rosa isolados e baixos nas bochechas (leitura
# palhaco/mascara), contra a referencia de faixa difusa
# alta sob os olhos atravessando bochecha/nariz. Dono
# medido: pilha de campos assados (BLUSH_OVAL dose 0,9 +
# BLUSH2 + FACE_BLUSH2) -- mexer so no FACE_BLUSH2 via env
# (cx26/rx24/ry10/dose0,5) deu diff neutra frente 0,014%,
# quase igual, rejeitado. Detalhe de superficie = bake:
# bloco final neutraliza a saturacao rosa acumulada na zona
# da bochecha (preserva luminancia/variacao, alvo R-G pele
# 0,055) e reaplica UM campo unico em faixa difusa alta
# (centro |x|28/y1622, rx26 ry10, dose 0,55, rosa macio;
# 0,45 lavado e 0,65 forte demais renderizados),
# gate z frontal pra nao pintar a placa do perfil. Boca/
# nariz/olho/queixo/geometria/morphs intocados; selo e
# bochecha seguem contato runtime.
# HF_FACE_BLUSH3=0 reproduz 0e8209a (d56a03d6).
if E("FACE_BLUSH3", 1.0):
    _dose146 = E("FACE_BLUSH3_DOSE", 0.55)
    _pink146 = np.array([1.03, 0.66, 0.66])
    for _mp146 in g["meshes"][HEAD]["primitives"]:
        _mn146 = g["materials"][_mp146["material"]].get(
            "name", "") if "material" in _mp146 else ""
        if _mn146 != "skin.face.003":
            continue
        if "COLOR_0" not in _mp146["attributes"]:
            continue
        _p146 = acc(_mp146["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _c146 = acc(_mp146["attributes"]["COLOR_0"]).astype(
            np.float64)
        _ax146 = np.abs(_p146[:, 0])
        _m146 = (ss(1592, 1604, _p146[:, 1])
                 * (1.0 - ss(1634, 1648, _p146[:, 1]))
                 * ss(4, 14, _ax146)
                 * (1.0 - ss(56, 68, _ax146))
                 * ss(45, 75, _p146[:, 2]))
        _k146 = 0.92 * _m146
        _c146[:, 1] = (_c146[:, 1] * (1.0 - _k146)
                       + (_c146[:, 0] - 0.055) * _k146)
        _c146[:, 2] = (_c146[:, 2] * (1.0 - _k146)
                       + (_c146[:, 0] - 0.075) * _k146)
        _a146 = np.zeros(len(_p146))
        for _sd146 in (1.0, -1.0):
            _dx146 = _p146[:, 0] - _sd146 * E(
                "FACE_BLUSH3_CX", 28.0)
            _dy146 = (_p146[:, 1] - E("FACE_BLUSH3_CY", 1622.0)
                      + 0.10 * _sd146 * _dx146)
            _d146 = ((_dx146 / E("FACE_BLUSH3_RX", 26.0)) ** 2
                     + (_dy146 / E("FACE_BLUSH3_RY", 10.0)) ** 2)
            _a146 = np.maximum(
                _a146, np.exp(-0.5 * _d146 ** 1.15))
        _a146 *= (_dose146 * ss(55, 90, _p146[:, 2])
                  * (1.0 - ss(1640, 1656, _p146[:, 1])))
        _c146[:, :3] = (_c146[:, :3] * (1.0 - _a146[:, None])
                        + _pink146[None, :] * _a146[:, None])
        write_acc(_mp146["attributes"]["COLOR_0"],
                  _c146.astype("f4"))
        print("FACE_BLUSH3 dose", _dose146,
              "mask_verts>0.1", int((_m146 > 0.1).sum()),
              "amax", round(float(_a146.max()), 3))


# FACE_JAW_TUCK (2026-12-27 rosto-default4 sobre 63a4b48,
# Lucas: rosto estranho por default, formato bonito e
# convincente; residual nomeado queixo/mandibula).
# Defeito base folha/zoom: fragmentos pretos/cinza sob a
# mandibula no perfil neutra/media/funda/retirada e nas
# laterais inferiores de frente, queixo recuado 17mm atras
# do labio (z124 y1550-60 contra boca z142) com slab plano.
# Dono provado hidesurf pos-drive: sem skin.face.004 os
# fragmentos somem nas quatro fases e o queixo le limpo --
# casca sobreposta (726 verts, y1537-1601) vazando abaixo/
# atras da skin.face.003. Silhueta/topologia = malha fonte/
# bake, nao remendo; selo/bochecha seguem contato runtime,
# boca.fonte/olho/nariz/cabelo intocados, queixo centro sem
# alargar lados. Recolhe a .004 pra dentro (x*0,82, z rumo
# a 35, y+10 abaixo de y1585) + pad central de queixo na
# .003. HF_FACE_JAW_TUCK=0 reproduz 63a4b48 (5b617c8a).
if E("FACE_JAW_TUCK", 1.0):
    _dose147 = E("FACE_JAW_TUCK_DOSE", 1.0)
    _chin147 = E("FACE_JAW_TUCK_CHIN", 6.0)
    for _mp147 in g["meshes"][HEAD]["primitives"]:
        _mn147 = g["materials"][_mp147["material"]].get(
            "name", "") if "material" in _mp147 else ""
        if _mn147 not in ("skin.face.003", "skin.face.004"):
            continue
        _p147 = acc(_mp147["attributes"]["POSITION"]).astype(
            np.float64) * 1000.0
        _orig147 = _p147.copy()
        if _mn147 == "skin.face.004":
            _w147 = _dose147 * (1.0 - ss(1585, 1605, _p147[:, 1]))
            _p147[:, 0] *= (1.0 - 0.18 * _w147)
            _p147[:, 2] += _w147 * (35.0 - _orig147[:, 2]) * 0.35
            _p147[:, 1] += _w147 * 10.0
        else:
            _g147 = np.exp(-0.5 * ((_p147[:, 0] / 20.0) ** 2
                                   + ((_p147[:, 1] - 1558.0) / 16.0) ** 2))
            _g147 *= ss(85, 110, _p147[:, 2])
            _p147[:, 2] += _chin147 * _g147
        _disp147 = np.linalg.norm(_p147 - _orig147, axis=1)
        _p2147 = _p147 / 1000.0
        write_acc(_mp147["attributes"]["POSITION"],
                  _p2147.astype("f4"))
        if "indices" in _mp147 and "NORMAL" in _mp147["attributes"]:
            _idx147 = acc(_mp147["indices"]).ravel().astype(np.int64)
            _fn147 = np.cross(
                _p2147[_idx147[1::3]] - _p2147[_idx147[0::3]],
                _p2147[_idx147[2::3]] - _p2147[_idx147[0::3]])
            _nn147 = np.zeros_like(_p2147)
            np.add.at(_nn147, _idx147[0::3], _fn147)
            np.add.at(_nn147, _idx147[1::3], _fn147)
            np.add.at(_nn147, _idx147[2::3], _fn147)
            _ln147 = np.linalg.norm(_nn147, axis=1, keepdims=True)
            _nn147 /= np.maximum(_ln147, 1e-12)
            _on147 = acc(_mp147["attributes"]["NORMAL"]).astype(
                np.float64)
            _use147 = (_ln147[:, 0] > 1e-9) & (_disp147 > 0.3)
            _on147[_use147] = _nn147[_use147]
            write_acc(_mp147["attributes"]["NORMAL"],
                      _on147.astype("f4"))
        print("FACE_JAW_TUCK", _mn147, "dose", _dose147,
              "chin", _chin147, "disp_max_mm",
              round(float(_disp147.max()), 1),
              "verts>1mm", int((_disp147 > 1).sum()))


# FACE_ZERO (2026-12-27, Lucas: "O rosto ta muito destruído...
# talvez ate fazer o rosto do 0 com todas as melhorias").
# Auditoria: pele prim0 fragmentada em milhares de cascas pelas
# doses empilhadas (fonte tinha superficie continua). Rota: pele
# nova de superficie unica (aneis suaves, 1 componente), curta e
# redonda, feicoes reassentadas (olho/palpebra/boca preservados,
# blush/nariz/labio em COLOR_0, placas blush/nariz/lips/skin.004
# removidas), morphs refeitos como campos suaves, pesos so
# cabeca(6)+mandibula(52). Contato segue runtime.
# HF_FACE_ZERO=0 reproduz o GLB anterior (12e61cb1).
if E("FACE_ZERO", 1.0):
    _w148 = E("FACE_ZERO_W", 1.0)
    # FACE_ZERO2: feicoes legiveis na superficie limpa (boca dois
    # labios+linha, nariz ponte/ponta/narina, queixo, blush suave,
    # sobrancelha sobe por dentro = menos brava). =0 reproduz b46408c.
    _f149 = E("FACE_ZERO2", 1.0)
    # Lucas 12:55: "rosto ta meio gordinho demais" -- afina bochecha/
    # terco inferior sem voltar magro/quadrado (testa preservada).
    _t149 = E("FACE_ZERO_THIN", 0.22)
    # FACE_ZERO3: olho menos bravo (sobrancelha/cilio arco suave),
    # nariz sem mustache (cor narina/ponta mais leve), boca sem
    # ponto branco (dentes/mouth recuam). =0 reproduz 2a5529d.
    _f150 = E("FACE_ZERO3", 1.0)
    # FACE_ZERO4 (2026-12-27 sobre c27d65f, GLB 08acaa4a): nao duplica
    # boca.fonte/specular/cheek shelf/jaw weight ja integrados em c27d65f.
    # Ataca residuais restantes: nariz/boca/queixo fracos, mustache _no149
    # ainda largo marrom, queda externa da sobrancelha (-11.0 mm).
    # HF_FACE_ZERO4=0 reproduz c27d65f (08acaa4a) byte-identico.
    _f151 = E("FACE_ZERO4", 1.0)
    # FACE_ZERO5 (local sobre Gemini): rosto em si -- terco
    # inferior retangular/prateleira afina em curva continua,
    # franja capacete vira mechas com entalhes, sobrancelha/
    # cilio internos sobem. =0 reproduz o GLB do Gemini.
    _f152 = E("FACE_ZERO5", 1.0)
    # FACE_ZERO6 (Lucas: "quero melhoria no rosto em si"): boca
    # legivel de frente (labio/fenda relevo+cor), blush deixa de
    # ser mascara rosa larga, nariz com sombra lateral, queixo
    # presente, olho menos bravo, franja menos capacete.
    # =0 reproduz 9b2cb05. Dose escala o incremento.
    _f153 = E("FACE_ZERO6", 1.4)
    # FACE_ZERO7 (rosto em si, desenho alvo): terco inferior
    # curto/redondo (comprime abaixo da boca, boca ancorada),
    # boca menor/definida, sobrancelha interna sobe (menos
    # brava), ponta central da franja sobe. =0 reproduz a8c63f8.
    _f154 = E("FACE_ZERO7", 1.0)
    # FACE_ZERO8 (rosto em si sobre d490bc7): olho bravo e
    # franja pesada residuais -- sobrancelha interna/externa
    # sobem em arco calmo, cilio interno sobe, borda da franja
    # sobe com entalhes mais fundos e mecha lateral afunila.
    # =0 reproduz d490bc7. Dose escala o incremento.
    _f155 = E("FACE_ZERO8", 1.4)  # 0,6 sutil na folha; 1,4 julgada
    # FACE_ZERO9 (rosto em si sobre a931050): folha neutra le
    # rosto longo/estreito, bochecha plana e olho bravo leve --
    # maca/bochecha alargam em curva continua (sem voltar
    # gordinho: testa/queixo quase intactos), sobrancelha/
    # cilio internos sobem, franja menos pesada.
    # =0 reproduz a931050. Dose escala o incremento.
    _f156 = E("FACE_ZERO9", 1.0)
    # FACE_ZERO10 (rosto em si sobre fa22c64): folha neutra
    # ainda le rosto longo/estreito e boca larga/chata --
    # maca/bochecha/mandibula alargam em curva continua,
    # boca estreita/definida, franja menos pesada.
    # =0 reproduz fa22c64. Dose escala o incremento.
    _f157 = E("FACE_ZERO10", 1.4)  # 0,6 sutil; 1,4 julgada
    # FACE_ZERO11 (rosto em si sobre 762cb40): folha neutra
    # ainda le rosto longo, boca larga/chata, franja pesada --
    # bochecha/mandibula alargam em curva continua, terco
    # inferior encurta, boca estreita, franja menos pesada.
    # =0 reproduz 762cb40. Dose escala o incremento.
    _f158 = E("FACE_ZERO11", 1.4)
    # FACE_ZERO12 (rosto em si sobre fefe734): neutra ainda
    # longa, franja pesada -- bochecha alarga em curva, terco
    # inferior encurta, boca estreita, franja leve. =0 fefe734.
    _f159 = E("FACE_ZERO12", 1.4)
    # FACE_ZERO13/14/15 (Gemini 9bba29f sobre c27d65f, portados
    # 2026-12-27 sobre fefe734): mochi-oval/boca arco, olho
    # luminoso ambar, olho amendoado/bochecha macia/queixo V.
    # =0 (com ZERO12=0/BUTT_CREASE5=0) reproduz fefe734.
    _f160 = E("FACE_ZERO13", 1.0)
    _f161 = E("FACE_ZERO14", 1.0)
    _f162 = E("FACE_ZERO15", 1.0)
    # FACE_ZERO16 (rosto em si sobre 20193a2): franja pesada
    # reta (franja M do Gemini nao portada), blush forte em
    # circulo, bochecha larga/gordinha vs Gemini. Franja M
    # com entalhes |x|18/48, blush difuso, bochecha afina
    # leve sem voltar magro. =0 reproduz 20193a2.
    _f163 = E("FACE_ZERO16", 1.4)  # 0,6 sutil; 1,4 julgada
    # FACE_ZERO17 (rosto em si sobre e192457): franja ainda
    # pesada nas laterais, blush ainda marcado, terco inferior
    # largo. Laterais da franja sobem/afunilam, blush difunde,
    # mandibula afina leve sem voltar magro. =0 reproduz e192457.
    _f164 = E("FACE_ZERO17", 1.0)  # laterais curtas julgadas
    # FACE_ZERO18 (rosto em si sobre 4edb063): franja/cabelo
    # lateral ainda pesados cobrindo bochecha, oval longo.
    # Pontas laterais sobem/afunilam, borda frontal abre leve,
    # maca alarga e mandibula afina em curva continua, blush
    # difunde. =0 reproduz 4edb063.
    _f165 = E("FACE_ZERO18", 1.4)
    # FACE_ZERO19 (rosto em si sobre c827b1f): pontas altas do
    # cabelo leem orelha/espinho, franja pesada, rosto longo.
    # Topo achata em curva, borda frontal abre, laterais sobem,
    # terco inferior encurta ancorado na boca, maca alarga leve.
    # =0 reproduz c827b1f.
    _f166 = E("FACE_ZERO19", 1.4)
    # FACE_ZERO20 (rosto em si sobre c0cb061): picos do cabelo
    # em x+-61/y1818 leem orelha de gato 46mm acima do centro;
    # boca neutra le ponto pequeno. Pico desce em curva mirado,
    # boca alarga sem mover centro do selo. =0 reproduz c0cb061.
    _f167 = E("FACE_ZERO20", 1.4)
    # FACE_ZERO21 (rosto em si sobre dc74e7e): picos menores do
    # cabelo ainda leem ponta alta; boca neutra ainda pequena.
    # Pico desce mais largo, boca alarga sem mover centro selo.
    # =0 reproduz dc74e7e.
    _f168 = E("FACE_ZERO21", 1.4)
    # FACE_ZERO22 (rosto em si sobre ef3c4ec): nariz fraco de
    # frente, picos laterais do cabelo, oval longo. Nariz ganha
    # sombra lateral/ponta na cor da superficie unica, maca
    # alarga e mandibula afina em curva, picos laterais descem.
    # =0 reproduz ef3c4ec.
    _f169 = E("FACE_ZERO22", 1.4)
    # FACE_ZERO23 (rosto em si sobre a72f996): olho semicerrado
    # assimetrico/blush forte no contato, boca pequena, oval
    # longo. Maca alarga e mandibula afina em curva, blush
    # difunde p/ pele, linha da boca alarga, laterais do
    # cabelo sobem/afunilam. =0 reproduz a72f996.
    _f170 = E("FACE_ZERO23", 1.4)
    _rb148 = E("REBUILD_ZERO", 1.0) * E("REBUILD_DOSE", 1.0)
    # v17 (sobre c7fdc1e, rosto horroroso): redesenho no mesmo
    # bloco unico; dose propria p/ variantes sem mexer nas
    # nadegas (REBUILD_DOSE=1). =0 reproduz v16; REBUILD_ZERO=0
    # segue reproduzindo 2225729 (v17 zerado junto).
    _v17 = E("REBUILD_V17", 1.0) * (1.0 if _rb148 else 0.0)
    # v18 (sobre 64e0349, rosto horroroso): redesenho no mesmo
    # bloco unico; dose propria p/ variantes sem mexer nas
    # nadegas. =0 reproduz v17; REBUILD_ZERO=0 reproduz 2225729.
    _v18 = E("REBUILD_V18", 1.0) * (1.0 if _rb148 else 0.0)
    # v19 (sobre 02cb74d, rosto horroroso): redesenho no mesmo
    # bloco unico; dose propria sem mexer nas nadegas.
    # =0 reproduz v18; REBUILD_ZERO=0 reproduz 2225729.
    _v19 = E("REBUILD_V19", 1.0) * (1.0 if _rb148 else 0.0)
    # v20 (sobre fbcff53, rosto horroroso): redesenho no mesmo
    # bloco unico; sobrancelha brava/franja capacete-picos/
    # nariz invisivel/boca mancha. =0 reproduz v19;
    # REBUILD_ZERO=0 reproduz 2225729.
    _v20 = E("REBUILD_V20", 2.0) * (1.0 if _rb148 else 0.0)
    # v21 (sobre 3b74c6a, rosto horroroso): maca acumulou
    # rx~96,5 contra testa 41,8 = pera larga/chata, franja
    # capacete, olho fenda brava. Redesenho no mesmo bloco:
    # maca recolhe, testa volta, mandibula afunila, franja
    # sobe em arco, olho abre. =0 reproduz v20;
    # REBUILD_ZERO=0 reproduz 2225729.
    _v21 = E("REBUILD_V21", 1.0) * (1.0 if _rb148 else 0.0)
    # v22 (sobre e49de17, rosto horroroso): pera larga segue,
    # franja capacete c/ mancha de testa, olho fenda brava.
    # Maca recolhe forte/testa volta, franja desce fechando a
    # mancha, olho abre. =0 reproduz v21; REBUILD_ZERO=0
    # reproduz 2225729.
    _v22 = E("REBUILD_V22", 1.4) * (1.0 if _rb148 else 0.0)
    # v23 (sobre a1af42c, rosto horroroso): franja capacete/massa
    # preta topo, pera, olho fenda brava, blush faixa. Franja
    # sobe arco, topo desce/estreita, maca recolhe, olho abre,
    # sobrancelha interna sobe. =0 reproduz v22.
    _v23 = E("REBUILD_V23", 1.0) * (1.0 if _rb148 else 0.0)
    # v24 (sobre 4b1d12c, rosto horroroso): retangulo longo
    # (rx 58-79 de y1560 a 1650), queixo prateleira, nariz
    # bico no perfil, franja capacete. Oval de verdade: max
    # so na maca, afunila forte p/ queixo e testa em curva
    # unica, nariz recolhe/alarga, franja/topo/laterais
    # abrem, sobrancelha interna sobe. =0 reproduz v23;
    # REBUILD_ZERO=0 reproduz 2225729.
    _v24 = E("REBUILD_V24", 1.0) * (1.0 if _rb148 else 0.0)
    # v25 (sobre b5516d5, rosto horroroso): sobrancelha brava
    # diagonal, franja capacete c/ furo na testa, nariz bico
    # perfil/invisivel frente, boca mancha. Dentro da
    # sobrancelha sobe em arco calmo, franja fecha o furo no
    # centro e abre nas laterais, nariz recolhe/alarga,
    # mandibula enche redonda c/ maca recolhendo leve, labios
    # definidos, blush neutraliza. =0 reproduz v24;
    # REBUILD_ZERO=0 reproduz 2225729.
    _v25 = E("REBUILD_V25", 1.4) * (1.0 if _rb148 else 0.0)
    # v26 (sobre 65858a8, rosto horroroso): franja capacete c/
    # mechas pretas na testa, sobrancelha diagonal brava, olho
    # oval enorme, mancha rosa nariz/blush. Topo/laterais descem
    # e afunilam, mechas sobem, sobrancelha achata (dentro sobe,
    # fora desce), olho recolhe leve sem fechar, rosa neutraliza,
    # testa volta e mandibula enche em curva unica c/ maca
    # recolhendo. =0 reproduz v25; REBUILD_ZERO=0 reproduz 2225729.
    _v26 = E("REBUILD_V26", 1.4) * (1.0 if _rb148 else 0.0)
    # v27 (sobre 0dbb2f3, rosto horroroso): olho oval enorme/
    # sobrancelha diagonal, terco inferior longo retangular,
    # franja capacete c/ furo, boca/nariz mancha, blush faixa.
    # Olho recolhe sem fechar, sobrancelha achata em arco,
    # mandibula/maca enchem redondas e testa recolhe em curva
    # unica, franja centro fecha o furo, labios/nariz definem,
    # rosa neutraliza. =0 reproduz v26; REBUILD_ZERO=0 2225729.
    _v27 = E("REBUILD_V27", 1.4) * (1.0 if _rb148 else 0.0)
    # v28 (sobre 69e313f, rosto horroroso): aro branco sobre o
    # olho (oculos), sobrancelha diagonal brava, furo na
    # franja, terco inferior retangular, boca/nariz mancha.
    # Olho recolhe na vertical sem fechar, sobrancelha achata
    # (dentro sobe, fora desce), franja fecha o furo no centro
    # e abre nas laterais, terco inferior afunila em curva
    # unica c/ maca preservada, labios/nariz definem, rosa
    # neutraliza. =0 reproduz v27; REBUILD_ZERO=0 2225729.
    _v28 = E("REBUILD_V28", 1.4) * (1.0 if _rb148 else 0.0)
    # v29 (sobre 29a2f8b, rosto horroroso): sobrancelha com
    # pico no centro (dentro subiu demais nas rodadas), franja
    # c/ ponta central preta entre as sobrancelhas e furo no
    # topo, olho-oculos c/ aro branco, mandibula retangular
    # (rx 70-77 de y1575 a 1620), queixo recuado no perfil,
    # boca minuscula (campo labial estreitou p/ ~4 mm), nariz
    # invisivel de frente. Redesenho no mesmo bloco unico:
    # dentro da sobrancelha desce e fora sobe (arco calmo c/
    # pico sobre o olho), franja centro sobe em arco sem
    # ponta, olho recolhe sem fechar, terco inferior afunila
    # em curva unica c/ maca preservada, queixo ganha frente
    # no perfil sem avancar boca/selo, labios alargam, nariz
    # ganha relevo/estreita, rosa neutraliza. =0 reproduz
    # v28; REBUILD_ZERO=0 reproduz 2225729.
    _v29 = E("REBUILD_V29", 1.4) * (1.0 if _rb148 else 0.0)
    # v30 (sobre 83ef587, rosto horroroso): franja capacete c/
    # ponta central e furo no topo, olho-oculos pequeno c/ aro
    # branco, sobrancelha diagonal, nariz invisivel de frente
    # (mancha rosa), boca mancha minuscula, mandibula larga
    # retangular embaixo, blush faixa. Redesenho mesmo bloco:
    # terco inferior afunila forte em curva unica c/ maca/testa
    # preservadas, queixo frente perfil, franja centro sobe sem
    # ponta, olho abre maior sem fechar, sobrancelha achata,
    # nariz relevo/estreita c/ sombra, labios alargam/definem,
    # rosa neutraliza. =0 reproduz v29; ZERO=0 reproduz 2225729.
    _v30 = E("REBUILD_V30", 1.4) * (1.0 if _rb148 else 0.0)
    # v31 (sobre 81fe8c0, zoom neutro): sobrancelha fio solto
    # diagonal (dentro alto/fora baixo), aro branco olho largo
    # chato, nariz mancha rosa frente/bico perfil, boca borrao
    # rosa sem linha, franja capacete borda reta c/ furo, lados
    # verticais e mandibula larga c/ queixo chato. Redesenho
    # mesmo bloco: maca cheia, mandibula afunila curva unica,
    # queixo redondo, testa recolhe; sobrancelha achata (dentro
    # desce/fora sobe), olho semicerrado menor, nariz recolhe/
    # estreita e mancha neutraliza, labios estreitos c/ linha
    # forte, franja centro desce em arco sem borda reta, blush
    # neutraliza. =0 reproduz v30; ZERO=0 reproduz 2225729.
    _v31 = E("REBUILD_V31", 1.0) * (1.0 if _rb148 else 0.0)
    # v32 (sobre d4e0958, zoom neutro): sobrancelha fio solto
    # alta e destacada do olho (dentro subiu demais nas
    # rodadas), olho largo/chato c/ aro branco lateral, nariz
    # invisivel de frente e bico no perfil, boca borrao rosa
    # sem linha, terco inferior longo retangular, franja
    # capacete c/ furo no topo e laterais placa verticais,
    # blush rosa forte no contato. Redesenho mesmo bloco:
    # sobrancelha desce p/ perto do olho em arco calmo, olho
    # mais redondo e menos largo, mandibula afunila curva
    # unica c/ maca preservada e queixo redondo, franja centro
    # desce largo fechando o furo sem ponta (termos de topo/
    # laterais zerados: abriam oval de escalpo na folha), nariz recolhe c/ sombra, linha da boca forte
    # c/ mancha neutralizada, blush neutraliza. =0 reproduz
    # v31; ZERO=0 reproduz 2225729.
    _v32 = E("REBUILD_V32", 1.0) * (1.0 if _rb148 else 0.0)
    # v33 (sobre 31457e8, zoom neutro): afunilamentos das
    # rodadas deixaram terco inferior longo/estreito e rosto
    # comprido, olho meia-lua achatado c/ branco lateral,
    # sobrancelha fio alta perto da franja, franja capacete
    # c/ furo, nariz invisivel de frente, boca borrao, blush
    # forte no contato. Redesenho mesmo bloco: mandibula/
    # queixo enchem em curva unica (rosto curto/redondo sem
    # gordinho), testa recolhe leve, olho abre mais redondo,
    # sobrancelha desce em arco calmo, franja centro desce
    # largo fechando o furo sem ponta, nariz ganha relevo,
    # labios/linha definem, rosa neutraliza. Termos topo/
    # laterais cabelo seguem zerados (teto escalpo v26/v32).
    # =0 reproduz v32; ZERO=0 reproduz 2225729.
    _v33 = E("REBUILD_V33", 1.0) * (1.0 if _rb148 else 0.0)
    # v34 (sobre 9f86455, folha inteira): olho oval enorme c/
    # branco lateral, sobrancelha fio diagonal brava, maca
    # bojo na altura do olho e terco inferior longo/estreito
    # (rosto comprido), franja capacete c/ furo, nariz
    # invisivel de frente, boca borrao, blush forte contato.
    # Redesenho mesmo bloco: oval curto (mandibula/queixo
    # cheios, maca recolhe, tempora volta em curva unica),
    # olho recolhe sem fechar, sobrancelha achata em arco
    # calmo (dentro sobe/fora desce), franja abre em arco,
    # nariz recolhe/alarga, labios/linha definem, rosa
    # neutraliza. =0 reproduz v33; ZERO=0 reproduz 2225729.
    _v34 = E("REBUILD_V34", 1.0) * (1.0 if _rb148 else 0.0)
    # v35 (sobre aae12d5, folha inteira): mandibula retangular
    # de lados verticais e queixo chato/largo, degrau de maca,
    # sobrancelha fragmentada diagonal, olho c/ branco lateral,
    # franja capacete c/ furo no topo, nariz ausente, boca
    # borrao. Redesenho mesmo bloco: terco inferior afunila em
    # curva unica c/ maca preservada e queixo redondo, franja
    # fecha o furo no centro, olho mais redondo, sobrancelha
    # achata, nariz relevo/estreita, labios/linha definem,
    # rosa neutraliza. =0 reproduz v34; ZERO=0 reproduz 2225729.
    _v35 = E("REBUILD_V35", 1.0) * (1.0 if _rb148 else 0.0)
    # v36 (sobre 080aa45, zoom neutro): sobrancelha fio
    # fragmentado diagonal destacado do olho, franja capacete
    # c/ furo de testa no centro, olho c/ aro branco lateral,
    # terco inferior longo, boca borrao largo, nariz ausente
    # de frente. Redesenho mesmo bloco: sobrancelha dentro sobe/fora desce
    # em arco calmo (dentro baixo lia brava), franja centro sobe em arco sem
    # ponta (descer criava pico viuva na folha), olho recolhe sem fechar, mandibula/
    # queixo enchem curtos/redondos c/ maca recolhendo leve,
    # nariz recolhe/alarga, labios/linha definem, rosa
    # neutraliza. =0 reproduz v35; ZERO=0 reproduz 2225729.
    _v36 = E("REBUILD_V36", 1.0) * (1.0 if _rb148 else 0.0)
    # v37 (sobre d76bcac, folha inteira): rosto longo/estreito
    # retangular, queixo comprido, sobrancelha fio alta, franja
    # capacete c/ furo no topo, nariz ausente, boca borrao.
    # Redesenho mesmo bloco: mandibula/maca alargam em curva
    # unica (oval curto sem gordinho), testa recolhe, queixo
    # recolhe no perfil, franja centro desce fechando o furo
    # largo sem ponta, olho abre leve, sobrancelha achata,
    # labios/linha definem, rosa neutraliza. =0 reproduz v36;
    # ZERO=0 reproduz 2225729.
    _v37 = E("REBUILD_V37", 1.0) * (1.0 if _rb148 else 0.0)
    # v38 (sobre f3e187f, folha inteira): mandibula quadrada/
    # longa embaixo, queixo chato, olho oval c/ branco lateral,
    # sobrancelha fio alta, franja capacete c/ furo, nariz
    # ausente, boca borrao. Redesenho mesmo bloco: terco
    # inferior afunila em curva unica c/ maca preservada,
    # queixo ganha frente no perfil, olho recolhe sem fechar,
    # sobrancelha achata/desce, franja sobe em arco, nariz
    # relevo/estreita, labios/linha definem, rosa neutraliza.
    # =0 reproduz v37; ZERO=0 reproduz 2225729.
    _v38 = E("REBUILD_V38", 1.0) * (1.0 if _rb148 else 0.0)
    # v39 (sobre 25b407e, folha inteira+zoom): mandibula
    # quadrada lados verticais, queixo chato largo de frente e
    # prateleira pontuda no perfil, sobrancelha triste dentro
    # alto, olho pequeno oval c/ branco nos cantos, franja reta
    # capacete c/ furo, nariz bico/sombra larga, boca borrao.
    # Redesenho mesmo bloco: terco inferior afunila em curva
    # unica c/ maca preservada, queixo recolhe no perfil,
    # sobrancelha dentro desce/fora sobe em arco calmo, olho
    # abre mais redondo, franja centro desce largo sem ponta,
    # nariz recolhe/estreita, labios/linha definem, rosa
    # neutraliza. =0 reproduz v38; ZERO=0 reproduz 2225729.
    _v39 = E("REBUILD_V39", 1.0) * (1.0 if _rb148 else 0.0)
    # v40 residual-donos: cap de escalpo assado sob a franja
    # (furo claro no topo lia pele); sem dose de oval.
    # =0 reproduz v39; ZERO=0 reproduz 2225729.
    _v40 = E("REBUILD_V40", 1.0) * (1.0 if _rb148 else 0.0)
    # v41 residual-donos2: sem dose de oval; cap escalpo
    # estende, labios/linha definem, sombra nariz, blush
    # neutraliza, sobrancelha engrossa. =0 reproduz v40.
    _v41 = E("REBUILD_V41", 1.0) * (1.0 if _rb148 else 0.0)
    # v42 (Lucas 09:50 "ainda tem algo estranho no rosto, olhe
    # a referencia"): folha alvo x atual nomeou a moldura de
    # cabelo como maior estranheza -- alvo franja lisa c/ ponta
    # central e laterais longas retas emoldurando ate a
    # mandibula; atual capacete/cartola c/ laterais curtas
    # desfiadas. Causa acumulada: _side subiu ~146 mm e
    # estreitou ~62 mm nas v17-v25. v42 devolve parte: laterais
    # descem emoldurando, ponta central da franja desce sobre
    # o cap de escalpo v40/41 (sem abrir testa). Sem dose de
    # oval. =0 reproduz v41; ZERO=0 reproduz 2225729.
    _v42 = E("REBUILD_V42", 1.0) * (1.0 if _rb148 else 0.0)
    # v43 (Lucas 09:50 referencia; maior diferenca seguinte):
    # olho coruja redondo c/ iris cheia e branco nos cantos ->
    # amendoa semicerrada assentada (alvo: larga, faixa de
    # cilio cobrindo topo da iris, iris cortada, cantos
    # quentes sem branco) + nariz/boca separados (ponta e
    # narina legiveis, faixa de pele entre nariz e boca).
    # Geometria: escala Y do olho/cilio/socket recolhe (sy
    # tinha acumulado ~1,19), cilio desce; cor: iris amendoa
    # repintada nas coordenadas finais. Sem dose de oval.
    # =0 reproduz v42; ZERO=0 reproduz 2225729.
    _v43 = E("REBUILD_V43", 1.0) * (1.0 if _rb148 else 0.0)
    # v44 (sobre 94c863b, folha alvo x atual): proxima maior
    # diferenca = nariz/boca fundidos numa mascara rosa e
    # blush faixa no contato. Causa: pintura COLOR_0
    # acumulada (blush/nariz/labio fortes na base + dezenas
    # de neutralizacoes parciais). v44 repinta a zona frontal
    # num desenho unico: pele limpa, blush oval lateral sob
    # o olho, nariz pequeno (ponta/narinas/sombra lateral),
    # faixa de pele entre nariz e boca, dois labios estreitos
    # + linha. Nariz alarga leve em geometria. Sem dose de
    # oval. =0 reproduz v43; ZERO=0 reproduz 2225729.
    _v44 = E("REBUILD_V44", 1.0) * (1.0 if _rb148 else 0.0)
    # v45 (sobre a7e2dd9, folha alvo x atual): maior estranho
    # restante = moldura do cabelo ainda capacete/cartola --
    # topo alto em massa, franja serrilhada, laterais curtas
    # desfiadas; alvo: domo liso rente, franja lisa c/ ponta
    # central, laterais longas retas ate a mandibula. v42
    # devolveu so parte (_side ainda +88mm/-48mm acumulados).
    # v45 devolve mais laterais descendo retas, topo/picos e
    # cartola traseira descem/estreitam, franja arco liso.
    # Sem dose de oval. =0 reproduz v44; ZERO=0 reproduz 2225729.
    _v45 = E("REBUILD_V45", 1.0) * (1.0 if _rb148 else 0.0)
    # v46 (Lucas 11:10: referencia 3D = propria Hibana fonte;
    # folha fonte x atual mesma camera): fonte rosto largo/
    # redondo, maca cheia, queixo pequeno, olho grande aberto;
    # atual estreito/longo, olho pequeno bravo. Recupera
    # largura/redondo/olho dela sem tocar boca/selo (keys da
    # boca y<=1575 quase intactos). =0 reproduz v45.
    _v46 = E("REBUILD_V46", 1.0) * (1.0 if _rb148 else 0.0)
    _z148 = E("FACE_ZERO_Z", 0.0)
    _keys148 = np.array([
        [1540, 14, 58, 26], [1550, 34, 66, 44], [1560, 52, 70, 54],
        [1575, 64, 72, 56], [1590, 70, 72, 54], [1605, 75, 71, 53],
        [1620, 78, 70, 52], [1635, 72, 68, 50], [1650, 68, 66, 48],
        [1665, 63, 63, 46], [1685, 56, 59, 42], [1705, 46, 54, 36],
        [1725, 32, 48, 28], [1745, 16, 42, 18]], float)

    if _f150:
        # prateleira horizontal da bochecha: suaviza degrau de
        # largura y1605/1620 sem afinar testa/queixo
        _keys148[5, 1] -= 3.0 * _f150
        _keys148[6, 1] -= 2.0 * _f150
        _keys148[4, 1] += 1.5 * _f150
    if _f152:
        _keys148[:7, 1] -= _f152 * np.array(
            [0.0, 4.0, 7.0, 9.0, 10.0, 9.0, 6.0])
    if _f153:
        # oval do Gemini 2037255 (FACE_ZERO5 dele sobre c27,
        # renomeado aqui p/ nao colidir com ZERO5 local):
        # degrau/prateleira y1590-1620 suaviza em curva continua
        _keys148[2, 1] -= 2.4 * _f153
        _keys148[3, 1] -= 4.0 * _f153
        _keys148[4, 1] -= 7.0 * _f153
        _keys148[5, 1] += 1.6 * _f153
        _keys148[6, 1] += 3.0 * _f153
    if _f154:
        _keys148[:6, 1] -= _f154 * np.array(
            [0.0, 2.0, 4.0, 5.0, 4.0, 2.0])
    if _f156:
        _keys148[:, 1] += _f156 * np.array(
            [0.0, 1.0, 2.0, 3.5, 5.0, 6.0, 6.0, 5.0, 3.0, 1.5,
             0.5, 0.0, 0.0, 0.0])
    if _f157:
        _keys148[:, 1] += _f157 * np.array(
            [0.0, 1.5, 3.0, 5.0, 7.0, 8.0, 8.0, 6.0, 3.0, 1.0,
             0.0, 0.0, 0.0, 0.0])

    if _f158:
        _keys148[:, 1] += _f158 * np.array(
            [0.0, 2.0, 4.0, 6.0, 7.0, 7.0, 6.0, 4.0, 2.0, 0.5,
             0.0, 0.0, 0.0, 0.0])

    if _f159:
        _keys148[:, 1] += _f159 * np.array(
            [0.0, 2.0, 4.0, 6.0, 7.0, 7.0, 6.0, 4.0, 2.0, 0.5,
             0.0, 0.0, 0.0, 0.0])
    if _f169:
        _keys148[:, 1] += _f169 * np.array(
            [0.0, -1.0, -2.0, -2.5, -2.0, 1.0, 3.0, 2.0, 0.5,
             0.0, 0.0, 0.0, 0.0, 0.0])
    if _f170:
        _keys148[:, 1] += _f170 * np.array(
            [0.0, -1.5, -3.0, -3.0, -1.5, 1.5, 3.5, 2.5, 1.0,
             0.0, 0.0, 0.0, 0.0, 0.0])

    if _rb148:
        # desenho limpo: oval curto, maca max y1620, mandibula
        # estreita em curva continua, testa sem alargar
        # v2 (sobre 27fbb39): terco inferior afina em curva
        # continua c/ maca preservada (sem voltar magro/quadrado),
        # queixo ganha profundidade de perfil sem avancar
        # v14 (sobre 04befbe): picos-orelha e moldura pesada,
        # rosto longo, boca mancha, blush forte contato;
        # boca mancha, blush forte contato; maca preservada e
        # mandibula afunila em curva unica (sem gordinho/magro/
        # quadrado), queixo presente
        # v15 (Kimi parou sem ganho; rosto horroroso volta local):
        # diamante longo -> oval curto/largo, queixo redondo
        # (valores efetivos da dose 0,6 julgada na folha:
        # 1,0 dobrava a franja, 1,4 espinhuda/olho fechando)
        # presente, maca larga sem gordinho, testa sem alargar
        # v16 (sobre 58d345e, rosto horroroso): perfil placa rosa,
        # franja cartola/zigzag, sobrancelha reta brava, boca/
        # blush/nariz mancha. Oval mais curto/redondo (maca um
        # pouco menor, queixo/mandibula mais cheios em curva),
        # profundidade de perfil menor (rz limpo abaixo).
        # Dose 0,6 julgada na folha (1,0 abria triangulo na
        # testa, 1,4 espinhuda); valores efetivos da 0,6
        # assados como dose 1,0, nadegas intactas.
        _clean148 = np.array(
            [15.2, 34.0, 52.0, 64.6, 73.0, 80.4, 84.0, 77.4, 70.4, 63.0, 54.8, 44.8, 31.4, 14.8],
            float)
        _keys148[:, 1] = _keys148[:, 1] * (1.0 - _rb148) \
            + _clean148 * _rb148
        _cleanz148 = np.array(
            [63.04, 70.32, 73.96, 75.6, 75.6, 74.6, 73.6, 71.96, 69.96, 66.96, 62.6, 57.6, 51.6, 45.24],
            float)
        _keys148[:, 2] = _keys148[:, 2] * (1.0 - _rb148) \
            + _cleanz148 * _rb148
        _cleanrz148 = np.array(
            [24.8, 41.6, 50.4, 52.4, 51.6, 50.6, 49.6, 47.6, 45.6, 43.6, 39.6, 33.6, 25.6, 16.8],
            float)
        _keys148[:, 3] = _keys148[:, 3] * (1.0 - _rb148) \
            + _cleanrz148 * _rb148
        # v17: queixo/mandibula mais cheios em curva unica (sem
        # gordinho), testa um pouco mais estreita, queixo de
        # perfil presente (frente do queixo +12 mm embaixo,
        # sem avancar a boca/selo)
        _keys148[:, 1] += _v17 * np.array(
            [2.5, 4.0, 4.0, 3.5, 2.5, 2.0, 1.5, 0.0, -1.0, -1.5,
             -2.0, -2.0, -1.5, 0.0])
        _keys148[:, 2] += _v17 * np.array(
            [6.0, 4.0, 2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0])
        _keys148[:, 3] += _v17 * np.array(
            [6.0, 4.0, 2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0])
        # v18: mandibula afunila em curva unica c/ maca
        # preservada (sem magro/quadrado/gordinho), prateleira
        # do queixo no perfil recolhe, testa estreita leve
        _keys148[:, 1] += _v18 * np.array(
            [-1.0, -2.5, -3.0, -2.0, 0.0, 1.0, 1.0, 0.0, -1.0,
             -1.5, -2.0, -2.0, -1.0, 0.0])
        _keys148[:, 2] += _v18 * np.array(
            [-4.0, -3.0, -1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0])
        _keys148[:, 3] += _v18 * np.array(
            [-4.0, -3.0, -1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0])
        # v19: oval curto/redondo de verdade (maca/mandibula
        # largas em curva unica, testa estreita, sem longo/
        # magro/quadrado/gordinho), queixo recolhe no perfil
        _keys148[:, 1] += _v19 * np.array(
            [1.0, 3.0, 5.0, 6.0, 6.0, 5.0, 4.0, 1.0, -2.0,
             -3.0, -3.0, -2.0, -1.0, 0.0])
        _keys148[:, 2] += _v19 * np.array(
            [-3.0, -2.0, -1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 3] += _v19 * np.array(
            [-3.0, -2.0, -1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0])
        # v20: oval curto/redondo (maca/mandibula cheias em
        # curva unica, testa estreita, queixo recolhe perfil)
        _keys148[:, 1] += _v20 * np.array(
            [1.5, 3.5, 5.0, 5.5, 5.0, 4.0, 3.0, 0.5, -2.0,
             -3.0, -3.0, -2.0, -1.0, 0.0])
        _keys148[:, 2] += _v20 * np.array(
            [-2.5, -1.5, -0.5, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 3] += _v20 * np.array(
            [-2.5, -1.5, -0.5, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0])
        # v21: maca recolhe/testa volta/mandibula afunila
        _keys148[:, 1] += _v21 * np.array(
            [-1.0, -2.0, -3.0, -4.0, -5.0, -5.0, -4.0, -1.0,
             2.0, 3.0, 3.0, 2.0, 1.0, 0.0])
        # v22: pera recolhe forte, testa volta em curva unica
        _keys148[:, 1] += _v22 * np.array(
            [-2.0, -4.0, -6.0, -7.0, -8.0, -8.0, -7.0, -3.0,
             2.0, 4.0, 4.0, 3.0, 1.0, 0.0])
        _keys148[:, 1] += _v23 * np.array(
            [1.0, 2.0, 1.0, -2.0, -4.0, -5.0, -4.0, -1.0,
             1.0, 2.0, 2.0, 1.0, 0.0, 0.0])
        _keys148[:, 1] += _v24 * np.array(
            [2.0, -1.0, -6.0, -7.0, -5.0, -2.0, 1.0, -2.0,
             -5.0, -6.0, -6.0, -4.0, -2.0, 0.0])
        _keys148[:, 2] += _v24 * np.array(
            [-2.0, -2.0, -1.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 1] += _v25 * np.array(
            [0.0, 2.0, 4.0, 4.0, 2.0, 0.0, -1.0, 1.0,
             2.0, 2.0, 1.0, 0.0, 0.0, 0.0])
        _keys148[:, 1] += _v26 * np.array(
            [0.0, 1.0, 2.0, 2.0, 1.0, -1.0, -2.0, -1.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 1] += _v27 * np.array(
            [1.0, 3.0, 4.0, 4.0, 3.0, 1.0, -1.0, -2.0,
             -3.0, -3.0, -2.0, -1.0, 0.0, 0.0])
        _keys148[:, 2] += _v27 * np.array(
            [-2.0, -1.5, -1.0, -0.5, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 1] += _v28 * np.array(
            [-1.0, -3.0, -4.0, -3.0, -1.0, 1.0, 2.0, 1.0,
             -1.0, -2.0, -2.0, -1.0, 0.0, 0.0])
        _keys148[:, 2] += _v28 * np.array(
            [-1.5, -1.0, -0.5, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        # v29: mandibula retangular afunila em curva unica c/
        # maca preservada; queixo ganha frente no perfil
        _keys148[:, 1] += _v29 * np.array(
            [0.0, -3.0, -6.0, -7.0, -6.0, -3.0, -2.0, -1.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 2] += _v29 * np.array(
            [10.0, 6.0, 3.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 3] += _v29 * np.array(
            [7.0, 5.0, 2.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        # v30: terco inferior afunila em curva unica, maca/testa
        # preservadas; queixo ganha frente no perfil
        _keys148[:, 1] += _v30 * np.array(
            [0.0, -4.0, -7.0, -8.0, -6.0, -3.0, 0.0, 1.0,
             2.0, 2.0, 1.0, 0.0, 0.0, 0.0])
        _keys148[:, 2] += _v30 * np.array(
            [4.0, 2.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 3] += _v30 * np.array(
            [3.0, 1.5, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        # v31: maca cheia, mandibula afunila, queixo redondo,
        # testa recolhe em curva unica
        _keys148[:, 1] += _v31 * np.array(
            [1.0, 1.5, -2.0, -5.0, -5.0, 0.5, 1.0, 0.0,
             -2.0, -3.0, -2.0, 0.0, 0.0, 0.0])
        _keys148[:, 2] += _v31 * np.array(
            [2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 3] += _v31 * np.array(
            [2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        # v32: mandibula afunila, maca preservada, queixo
        # redondo c/ frente no perfil, testa recolhe leve
        _keys148[:, 1] += _v32 * np.array(
            [0.0, -3.0, -6.0, -7.0, -5.0, -2.0, 0.0, 0.0,
             -1.0, -2.0, -2.0, -1.0, 0.0, 0.0])
        _keys148[:, 2] += _v32 * np.array(
            [3.0, 2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 3] += _v32 * np.array(
            [2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        # v33: terco inferior enche redondo, testa recolhe
        _keys148[:, 1] += _v33 * np.array(
            [2.0, 5.0, 6.0, 5.0, 3.0, 1.0, 0.0, -1.0,
             -2.0, -2.0, -1.0, 0.0, 0.0, 0.0])
        _keys148[:, 2] += _v33 * np.array(
            [3.0, 2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 3] += _v33 * np.array(
            [2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        # v34: oval curto, maca recolhe, tempora volta
        _keys148[:, 1] += _v34 * np.array(
            [2.0, 6.0, 8.0, 8.0, 5.0, 1.0, -3.0, -2.0,
             0.0, 2.0, 3.0, 2.0, 1.0, 0.0])
        _keys148[:, 2] += _v34 * np.array(
            [2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        # v35: afunila terco inferior, maca preservada
        _keys148[:, 1] += _v35 * np.array(
            [-7.0, -9.0, -7.0, -3.0, 1.0, 3.0, 2.0, 0.0,
             -1.0, -1.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 2] += _v35 * np.array(
            [4.0, 2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 3] += _v35 * np.array(
            [2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        # v36: terco inferior curto/redondo, maca recolhe leve
        _keys148[:, 1] += _v36 * np.array(
            [5.0, 7.0, 6.0, 4.0, 1.0, -2.0, -3.0, -1.0,
             1.0, 2.0, 1.0, 0.0, 0.0, 0.0])
        _keys148[:, 2] += _v36 * np.array(
            [3.0, 2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 3] += _v36 * np.array(
            [2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        # v37: oval curto/largo, testa recolhe, queixo recolhe
        _keys148[:, 1] += _v37 * np.array(
            [3.0, 6.0, 7.0, 6.0, 4.0, 2.0, 0.0, -1.0,
             -2.0, -2.0, -1.0, 0.0, 0.0, 0.0])
        _keys148[:, 2] += _v37 * np.array(
            [-2.0, -1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 3] += _v37 * np.array(
            [-2.0, -1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        # v38: mandibula afunila, maca preservada, queixo frente
        _keys148[:, 1] += _v38 * np.array(
            [-2.0, -5.0, -6.0, -5.0, -2.0, 1.0, 2.0, 1.0,
             0.0, -1.0, -1.0, 0.0, 0.0, 0.0])
        _keys148[:, 2] += _v38 * np.array(
            [3.0, 2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 3] += _v38 * np.array(
            [2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        # v39: afunila queixo/mandibula, maca preservada,
        # queixo recolhe no perfil (sem prateleira)
        _keys148[:, 1] += _v39 * np.array(
            [-3.0, -6.0, -5.0, -3.0, 0.0, 2.0, 2.0, 0.0,
             -1.0, -1.0, -1.0, 0.0, 0.0, 0.0])
        _keys148[:, 2] += _v39 * np.array(
            [-3.0, -2.0, -1.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        _keys148[:, 3] += _v39 * np.array(
            [-2.0, -1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
             0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
        # v46: largura/redondo da Hibana fonte (maca/mandibula/
        # tempora enchem em curva unica, boca preservada)
        _keys148[:, 1] += _v46 * np.array(
            [0.0, 1.0, 3.0, 6.0, 9.0, 11.0, 11.0, 9.0,
             7.0, 5.0, 3.0, 1.0, 0.0, 0.0])
        _keys148[:, 2] += _v46 * np.array(
            [0.0, 0.0, 1.0, 2.0, 3.0, 3.0, 3.0, 2.0,
             2.0, 1.0, 0.0, 0.0, 0.0, 0.0])
    def _ring148(y):
        ks = _keys148
        if y <= ks[0, 0]:
            return ks[0, 1:]
        if y >= ks[-1, 0]:
            return ks[-1, 1:]
        i = int(np.searchsorted(ks[:, 0], y)) - 1
        t = (y - ks[i, 0]) / (ks[i + 1, 0] - ks[i, 0])
        p0 = ks[max(i - 1, 0), 1:]; p1 = ks[i, 1:]
        p2 = ks[i + 1, 1:]; p3 = ks[min(i + 2, len(ks) - 1), 1:]
        return 0.5 * ((2 * p1) + (-p0 + p2) * t
                      + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t
                      + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3)

    _NY148, _NT148 = 72, 96
    _verts148 = []
    for _iy in range(_NY148):
        _y = 1540.0 + (1745.0 - 1540.0) * _iy / (_NY148 - 1)
        if _f154 and _y < 1588.0:
            _y = 1588.0 + (_y - 1588.0) * (1.0 - 0.14 * _f154)
        if _f158 and _y < 1588.0:
            _y = 1588.0 + (_y - 1588.0) * (1.0 - 0.10 * _f158)
        if _f159 and _y < 1588.0:
            _y = 1588.0 + (_y - 1588.0) * (1.0 - 0.10 * _f159)
        _rx, _zc, _rz = _ring148(_y)
        _rx *= _w148 * (1.0 - _t149 * (
            0.55 * math.exp(-((_y - 1615.0) / 45.0) ** 2)
            + 0.45 * ss(1600.0, 1545.0, _y)))
        for _it in range(_NT148):
            _th = 2 * math.pi * _it / _NT148
            _s, _c = math.sin(_th), math.cos(_th)
            _p = 2.25 - 0.18 * _rb148  # v16 secao redonda, sem placa
            _x = _rx * math.copysign(abs(_s) ** (2 / _p), _s)
            _z = _zc + _z148 + _rz * math.copysign(abs(_c) ** (2 / _p), _c)
            _fr = max(_c, 0.0) ** 1.5
            # nariz, labio, queixo, maca: bojos suaves na superficie
            _z += _fr * (13.0 + 4.0 * _f149 + 3.5 * _f151 + 2.0 * _f153) \
                * (1.0 - 0.35 * _v17 - 0.10 * _v18 - 0.15 * _v19 + 0.25 * _v20 + 0.35 * _v21 + 0.20 * _v22 - 0.38 * _v24 - 0.18 * _v25 - 0.12 * _v26 - 0.10 * _v27 - 0.12 * _v28  + 0.30 * _v29 + 0.20 * _v30 - 0.25 * _v31 - 0.20 * _v32 + 0.15 * _v33 - 0.10 * _v34 + 0.15 * _v35 - 0.15 * _v36 + 0.10 * _v37 + 0.12 * _v38 - 0.10 * _v39 + 0.10 * _v44) \
                * math.exp(-((_y - 1614) / (13.0 - 3.5 * _f151)) ** 2) \
                * math.exp(-(_x / (10.0 - _f149 - 1.8 * _f151
                                   + 2.5 * _v17 + 2.0 * _v18 + 2.0 * _v19 - 2.0 * _v20 - 1.5 * _v21 - 1.0 * _v22 + 2.5 * _v24 + 2.0 * _v25 + 1.5 * _v26 + 1.0 * _v27 + 1.2 * _v28 - 3.0 * _v29 - 2.5 * _v30 - 2.0 * _v31 - 1.5 * _v32 - 1.0 * _v33 + 1.5 * _v34 - 2.0 * _v35 + 1.0 * _v36 - 1.0 * _v37 - 1.0 * _v38 - 1.0 * _v39 + 3.0 * _v44)) ** 2)
            _z += _fr * (_f149 * 1.5 + _f151 * 0.7) \
                * math.exp(-((_y - (1606 + 1.0 * _f151)) / (7.0 - 1.5 * _f151)) ** 2) \
                * math.exp(-((abs(_x) - (13.0 - 3.5 * _f151)) / (6.0 - 1.5 * _f151)) ** 2)
            _z += _fr * (_f149 * 4.0 + _f151 * 2.8 + 1.5 * _f153) \
                * math.exp(-((_y - 1632) / 12.0) ** 2) \
                * math.exp(-(_x / (6.0 - 1.4 * _f151)) ** 2)
            _z += _fr * (4.0 + 5.0 * _f149 + 1.8 * _f151 + 2.5 * _f153
                         + 2.0 * _v17 + 1.5 * _v18) \
                * math.exp(-((_y - (1588 + 7 * _f149 - 0.5 * _f151)) / (9.0 - 3.0 * _f149 - 0.8 * _f151)) ** 2) \
                * math.exp(-(_x / (19.0 + _f149 + 1.5 * _f151
                                   - 4.0 * _v17 - 2.0 * _v18 - 2.0 * _v19 - 2.0 * _v21)) ** 2)
            _z += _fr * (_f149 * 8.0 + _f151 * 2.2 + 3.0 * _f153
                         + 2.5 * _v17 + 1.5 * _v18) \
                * math.exp(-((_y - (1580 + 0.5 * _f151 + 1.1 * _f154)) / (7.0 - 0.8 * _f151)) ** 2) \
                * math.exp(-(_x / (18.0 + 1.5 * _f151
                                   - 3.5 * _v17 - 2.0 * _v18 - 2.0 * _v19 - 2.0 * _v21)) ** 2)
            _z -= _fr * (7.0 + 1.8 * _f151 + 2.5 * _f153) \
                * math.exp(-((_y - 1588) / (11.0 - 7.5 * _f149 - 0.9 * _f151)) ** 2) \
                * math.exp(-(_x / 24.0) ** 2)
            _z += _fr * (5.0 + 4.0 * _f149 + 2.2 * _f151 + 2.5 * _f153
                         + 3.0 * _v17) \
                * math.exp(-((_y - (1558 + 4.2 * _f154)) / (12.0 - 1.0 * _f151)) ** 2) \
                * math.exp(-(_x / (17.0 + 2.0 * _v17)) ** 2)
            _z += _fr * (3.0 + 2.0 * _v17) \
                * math.exp(-((_y - 1618) / 16.0) ** 2) \
                * math.exp(-((abs(_x) - 38.0) / 20.0) ** 2)
            # orbita: recuo suave p/ assentar o olho preservado
            _z -= _fr * (6.0 - 2.0 * _f149 - 1.5 * _v17 - 1.0 * _v18) \
                * math.exp(-((_y - 1638) / 12.0) ** 2) \
                * math.exp(-((abs(_x) - 32.0) / 20.0) ** 2)
            _verts148.append([_x, _y, _z])
    _V148 = np.array(_verts148)
    _idx148 = []
    for _iy in range(_NY148 - 1):
        for _it in range(_NT148):
            _a = _iy * _NT148 + _it
            _b = _iy * _NT148 + (_it + 1) % _NT148
            _c2 = (_iy + 1) * _NT148 + _it
            _d2 = (_iy + 1) * _NT148 + (_it + 1) % _NT148
            _idx148 += [_a, _c2, _b, _b, _c2, _d2]
    _I148 = np.array(_idx148).reshape(-1, 3)
    _fn148 = np.cross(_V148[_I148[:, 1]] - _V148[_I148[:, 0]],
                      _V148[_I148[:, 2]] - _V148[_I148[:, 0]])
    _N148 = np.zeros_like(_V148)
    for _k in range(3):
        np.add.at(_N148, _I148[:, _k], _fn148)
    _N148 /= np.maximum(np.linalg.norm(_N148, axis=1, keepdims=True), 1e-9)
    _x148, _y148, _z148v = _V148[:, 0], _V148[:, 1], _V148[:, 2]
    _front148 = np.clip((_z148v - 70.0) / 45.0, 0.0, 1.0)
    # COLOR_0: pele palida + blush difuso + labio + ponta do nariz
    _C148 = np.tile(np.array([0.985, 0.885, 0.845]), (len(_V148), 1))
    _bl148 = np.exp(-((_y148 - (1618 - 4 * _f149 + 8.0 * _f153)) / (11.0 + 2.0 * _f149 - 2.0 * _f153)) ** 2) \
        * np.exp(-((np.abs(_x148) - (34.0 + 6.0 * _f153)) / (24.0 - 6.0 * _f153)) ** 2) * _front148
    _bk149 = 0.32 - 0.08 * _f149 - 0.09 * _f153
    _C148 = _C148 * (1 - _bk149 * _bl148[:, None]) \
        + np.array([1.0, 0.52, 0.52]) * (_bk149 * _bl148[:, None])
    _lp148 = np.exp(-((_y148 - 1588) / (8.0 + _f149 - 2.0 * _f153)) ** 2) \
        * np.exp(-(_x148 / (27.0 + 2.0 * _f149 - 5.0 * _f153 - 3.0 * _f154 - 4.0 * _f157 - 3.0 * _f158 - 3.0 * _f159)) ** 2) * _front148
    _lk149 = 0.62 + 0.10 * _f149 + 0.16 * _f153
    _C148 = _C148 * (1 - _lk149 * _lp148[:, None]) \
        + np.array([0.96, 0.38, 0.42]) * (_lk149 * _lp148[:, None])
    _gl149 = _f149 * np.exp(-((_y148 - 1588) / (2.2 - 0.6 * _f151)) ** 2) \
        * np.exp(-(_x148 / (20.0 + 2.0 * _f151 - 2.0 * _f154)) ** 2) * _front148
    _glk151 = 0.40 + 0.16 * _f151 + 0.22 * _f153
    _C148 = _C148 * (1 - _glk151 * _gl149[:, None]) \
        + np.array([0.55, 0.16, 0.20]) * (_glk151 * _gl149[:, None])
    if _f151:
        # Micro-narinas proximas da ponta: remove o mustache marrom largo de _no149
        _no149 = _f151 * np.exp(-((_y148 - 1607.5) / 1.2) ** 2) \
            * np.exp(-((np.abs(_x148) - 4.2) / 1.8) ** 2) * _front148
        _C148 = _C148 * (1 - 0.16 * _no149[:, None]) \
            + np.array([0.76, 0.44, 0.40]) * (0.16 * _no149[:, None])
    else:
        _no149 = _f149 * np.exp(-((_y148 - 1604) / 3.5) ** 2) \
            * np.exp(-((np.abs(_x148) - 9.0) / 4.0) ** 2) * _front148
        _C148 = _C148 * (1 - 0.30 * _no149[:, None]) \
            + np.array([0.62, 0.34, 0.30]) * (0.30 * _no149[:, None])
    _nt148 = np.exp(-((_y148 - 1612) / 7.0) ** 2) \
        * np.exp(-(_x148 / 8.0) ** 2) * _front148 \
        + 0.55 * np.exp(-((_y148 - 1624) / 14.0) ** 2) \
        * np.exp(-(_x148 / 6.0) ** 2) * _front148
    _ntk153 = 0.45 - 0.18 * _f153
    _C148 = _C148 * (1 - _ntk153 * _nt148[:, None]) \
        + np.array([0.99, 0.52, 0.50]) * (_ntk153 * _nt148[:, None])
    if _f153:
        # sombra lateral do nariz: le de frente sem mustache
        _ns153 = _f153 * np.exp(-((_y148 - 1620) / 13.0) ** 2) \
            * np.exp(-((np.abs(_x148) - 11.5) / 3.5) ** 2) * _front148
        _C148 = _C148 * (1 - 0.20 * _ns153[:, None]) \
            + np.array([0.82, 0.60, 0.56]) * (0.20 * _ns153[:, None])
    # pesos: cabeca 6 + mandibula 52 no terco inferior frontal
    _wj148 = (0.55 - 0.20 * _f150) * ss(1605.0, 1560.0, _y148) \
        * (0.35 + 0.65 * _front148)
    _J148 = np.tile(np.array([6, 52, 0, 0], dtype=np.uint8), (len(_V148), 1))
    _W148 = np.stack([1 - _wj148, _wj148,
                      np.zeros(len(_V148)), np.zeros(len(_V148))], 1)
    _UV148 = np.stack([np.tile(np.arange(_NT148) / _NT148, _NY148),
                       np.repeat(np.arange(_NY148) / (_NY148 - 1), _NT148)], 1)
    # morphs suaves refeitos (mm): palpebra, bochecha, sorriso,
    # boca_abre, boca_haste -- contato decide dose em runtime
    _dose148 = E("FACE_ZERO_MORPH", 1.0)
    _M148 = [np.zeros_like(_V148) for _ in range(5)]
    _chk148 = np.exp(-((_y148 - 1608) / 26.0) ** 2) \
        * np.exp(-((np.abs(_x148) - 48.0) / 24.0) ** 2) * _front148
    _M148[1][:, 0] = np.sign(_x148) * 4.0 * _chk148
    _M148[1][:, 2] = 3.0 * _chk148
    _sm148 = np.exp(-((_y148 - 1588) / 10.0) ** 2) \
        * np.exp(-((np.abs(_x148) - 20.0) / 9.0) ** 2) * _front148
    _M148[2][:, 0] = np.sign(_x148) * 3.0 * _sm148
    _M148[2][:, 1] = 3.5 * _sm148
    _op148 = ss(1592.0, 1552.0, _y148) * np.exp(-(_x148 / 34.0) ** 2) \
        * (0.3 + 0.7 * _front148)
    _M148[3][:, 1] = -9.0 * _op148
    _hs148 = np.exp(-((_y148 - 1588) / 24.0) ** 2) \
        * np.exp(-(_x148 / 40.0) ** 2) * _front148
    _M148[4][:, 2] = 11.0 * _hs148
    _M148[4][:, 0] = np.sign(_x148) * 2.5 * _chk148
    _prim148 = g["meshes"][HEAD]["primitives"][0]
    _prim148["attributes"] = dict(
        POSITION=add_acc((_V148 / 1000.0).astype("f4"), "VEC3", 5126),
        NORMAL=add_acc(_N148.astype("f4"), "VEC3", 5126),
        TEXCOORD_0=add_acc(_UV148.astype("f4"), "VEC2", 5126),
        TEXCOORD_1=add_acc(_UV148.astype("f4"), "VEC2", 5126),
        JOINTS_0=add_acc(_J148, "VEC4", 5121),
        WEIGHTS_0=add_acc(_W148.astype("f4"), "VEC4", 5126),
        COLOR_0=add_acc(_C148.astype("f4"), "VEC3", 5126))
    _prim148["indices"] = add_acc(
        _I148.ravel().astype("u4"), "SCALAR", 5125)
    _prim148["targets"] = [dict(POSITION=add_acc(
        (_dose148 * _m / 1000.0).astype("f4"), "VEC3", 5126))
        for _m in _M148]
    # remove placas: lips(4) skin.004(5) nariz(7,8) blush(9,10)
    _keep148 = [0, 1, 2, 3, 6, 11, 12, 13, 14]
    g["meshes"][HEAD]["primitives"] = [
        g["meshes"][HEAD]["primitives"][_i] for _i in _keep148]
    if _f149:
        _bp149 = g["meshes"][HEAD]["primitives"][-1]
        _bv149 = acc(_bp149["attributes"]["POSITION"]).astype("f8")
        _bv149[:, 1] += _f149 * (0.003 + 0.004
                                 * np.exp(-(_bv149[:, 0] / 0.02) ** 2))
        write_acc(_bp149["attributes"]["POSITION"],
                  _bv149.astype("f4"))
        print("FACE_ZERO2 brow inner raise mm", 7.0 * _f149)
    if _f150:
        # sobrancelha: dentro sobe mais, fora desce leve = arco
        # suave, sem V de brava; cilio idem (canto interno sobe)
        _bp150 = g["meshes"][HEAD]["primitives"][-1]
        _bv150 = acc(_bp150["attributes"]["POSITION"]).astype("f8")
        _bv150[:, 1] += _f150 * (
            0.005 * np.exp(-(_bv150[:, 0] / 0.022) ** 2)
            - 0.0025 * ss(0.030, 0.055, np.abs(_bv150[:, 0])))
        write_acc(_bp150["attributes"]["POSITION"],
                  _bv150.astype("f4"))
        _lp150 = g["meshes"][HEAD]["primitives"][-2]
        _lv150 = acc(_lp150["attributes"]["POSITION"]).astype("f8")
        _lv150[:, 1] += _f150 * (
            0.0015 * np.exp(-((np.abs(_lv150[:, 0]) - 0.014)
                              / 0.012) ** 2)
            - 0.001 * ss(0.038, 0.058, np.abs(_lv150[:, 0])))
        write_acc(_lp150["attributes"]["POSITION"],
                  _lv150.astype("f4"))
        # ponto branco na boca: dentes(1)/mouth(2) recuam 8/5mm
        for _pi150, _dz150 in ((1, 0.008), (2, 0.005)):
            _pp150 = g["meshes"][HEAD]["primitives"][_pi150]
            _pv150 = acc(_pp150["attributes"]["POSITION"]).astype("f8")
            _pv150[:, 2] -= _f150 * _dz150
            write_acc(_pp150["attributes"]["POSITION"],
                      _pv150.astype("f4"))
        # ponto branco = boca.fonte (sonda hide=boca some, teeth
        # nao): tinge verts claros de rosa labial, sem mover
        for _m150 in g["meshes"]:
            if _m150.get("name") == "boca.fonte":
                _cp150 = _m150["primitives"][0]
                _cc150 = acc(_cp150["attributes"]["COLOR_0"]).astype("f8")
                _lum150 = _cc150[:, :3].mean(1)
                _sel150 = np.clip((_lum150 - 0.55) / 0.45, 0, 1) * _f150
                _cc150[:, :3] = _cc150[:, :3] * (1 - 0.75 * _sel150[:, None]) \
                    + np.array([0.90, 0.38, 0.42]) * (0.75 * _sel150[:, None])
                write_acc(_cp150["attributes"]["COLOR_0"],
                          _cc150.astype("f4"))
                # labio fonte protrui 6mm da superficie limpa e
                # le ponto branco: recua so a frente (z>110)
                _vp150 = acc(_cp150["attributes"]["POSITION"]).astype("f8")
                _front150 = np.clip((_vp150[:, 2] - 0.110) / 0.024, 0, 1)
                _vp150[:, 2] -= _f150 * 0.006 * _front150
                write_acc(_cp150["attributes"]["POSITION"],
                          _vp150.astype("f4"))
                print("FACE_ZERO3 boca.fonte tint verts",
                      int((_sel150 > 0.1).sum()))
        # ponto branco e highlight especular do material skin.lips
        # (specular 0.8/rough 0.72) no centro do labio: mata o
        # brilho sem mover/recolorir a boca
        for _mat150 in g["materials"]:
            if _mat150.get("name") == "skin.lips":
                _mat150["pbrMetallicRoughness"]["roughnessFactor"] = \
                    0.72 + 0.26 * _f150
                _sp150 = _mat150.get("extensions", {}).get(
                    "KHR_materials_specular")
                if _sp150 is not None:
                    _sp150["specularFactor"] = 0.8 * (1.0 - 0.9 * _f150)
                print("FACE_ZERO3 skin.lips specular off")
        print("FACE_ZERO3 brow/lash soft, nose light, teeth back")
    if _f151:
        # Suaviza queda externa acumulada da sobrancelha (-11.0 mm -> ~-5.0 mm)
        _bp151 = g["meshes"][HEAD]["primitives"][-1]
        _bv151 = acc(_bp151["attributes"]["POSITION"]).astype("f8")
        _outer151 = ss(0.030, 0.056, np.abs(_bv151[:, 0]))
        _bv151[:, 1] += 0.0060 * _f151 * _outer151
        write_acc(_bp151["attributes"]["POSITION"], _bv151.astype("f4"))
        print("FACE_ZERO4 brow_outer_lift_mm", round(6.0 * _f151, 2))
    if _f152:
        _hp152 = g["meshes"][HAIRF]["primitives"][0]
        _hv152 = acc(_hp152["attributes"]["POSITION"]).astype("f8") * 1000.0
        _edge152 = ss(1705.0, 1648.0, _hv152[:, 1]) \
            * ss(88.0, 112.0, _hv152[:, 2]) \
            * ss(72.0, 58.0, np.abs(_hv152[:, 0]))
        _notch152 = 0.5 - 0.5 * np.cos(
            2 * math.pi * _hv152[:, 0] / 24.0)
        _hv152[:, 1] += _f152 * _edge152 * (4.0 + 13.0 * _notch152)
        _hv152[:, 2] -= _f152 * _edge152 * 4.0
        write_acc(_hp152["attributes"]["POSITION"],
                  (_hv152 / 1000.0).astype("f4"))
        for _pi152 in (2, 3):
            _sp152 = g["meshes"][HAIRF]["primitives"][_pi152]
            _sv152 = acc(_sp152["attributes"]["POSITION"]).astype("f8")
            _low152 = ss(1.640, 1.570, _sv152[:, 1])
            _sv152[:, 0] -= np.sign(_sv152[:, 0]) \
                * _f152 * 0.007 * _low152
            _sv152[:, 2] -= _f152 * 0.004 * _low152
            write_acc(_sp152["attributes"]["POSITION"],
                      _sv152.astype("f4"))
        _bp152 = g["meshes"][HEAD]["primitives"][-1]
        _bv152 = acc(_bp152["attributes"]["POSITION"]).astype("f8")
        _bv152[:, 1] += _f152 * (
            0.004 * np.exp(-(_bv152[:, 0] / 0.024) ** 2)
            + 0.002 * np.exp(-((np.abs(_bv152[:, 0]) - 0.034)
                               / 0.016) ** 2))
        write_acc(_bp152["attributes"]["POSITION"],
                  _bv152.astype("f4"))
        _lp152 = g["meshes"][HEAD]["primitives"][-2]
        _lv152 = acc(_lp152["attributes"]["POSITION"]).astype("f8")
        _lv152[:, 1] += _f152 * 0.002 * np.exp(
            -((np.abs(_lv152[:, 0]) - 0.016) / 0.014) ** 2)
        write_acc(_lp152["attributes"]["POSITION"],
                  _lv152.astype("f4"))
        print("FACE_ZERO5 lower face curve, fringe strands")
    if _f153:
        _bp153 = g["meshes"][HEAD]["primitives"][-1]
        _bv153 = acc(_bp153["attributes"]["POSITION"]).astype("f8")
        _bv153[:, 1] += _f153 * (
            -0.0016 * np.exp(-(_bv153[:, 0] / 0.020) ** 2)
            + 0.0015 * ss(0.030, 0.056, np.abs(_bv153[:, 0])))
        write_acc(_bp153["attributes"]["POSITION"],
                  _bv153.astype("f4"))
        _lp153 = g["meshes"][HEAD]["primitives"][-2]
        _lv153 = acc(_lp153["attributes"]["POSITION"]).astype("f8")
        _lv153[:, 1] += _f153 * 0.0025 * np.exp(
            -((np.abs(_lv153[:, 0]) - 0.016) / 0.015) ** 2)
        write_acc(_lp153["attributes"]["POSITION"],
                  _lv153.astype("f4"))
        _hp153 = g["meshes"][HAIRF]["primitives"][0]
        _hv153 = acc(_hp153["attributes"]["POSITION"]).astype("f8") * 1000.0
        _edge153 = ss(1705.0, 1648.0, _hv153[:, 1]) \
            * ss(88.0, 112.0, _hv153[:, 2]) \
            * ss(72.0, 58.0, np.abs(_hv153[:, 0]))
        _notch153 = 0.5 - 0.5 * np.cos(
            2 * math.pi * _hv153[:, 0] / 24.0)
        _hv153[:, 1] += _f153 * _edge153 * (3.0 + 9.0 * _notch153)
        _hv153[:, 2] -= _f153 * _edge153 * 3.0
        write_acc(_hp153["attributes"]["POSITION"],
                  (_hv153 / 1000.0).astype("f4"))
        print("FACE_ZERO6 face itself dose", _f153)
    if _f154:
        _bp154 = g["meshes"][HEAD]["primitives"][-1]
        _bv154 = acc(_bp154["attributes"]["POSITION"]).astype("f8")
        _bv154[:, 1] += _f154 * (
            0.0032 * np.exp(-(_bv154[:, 0] / 0.022) ** 2)
            + 0.0012 * np.exp(-((np.abs(_bv154[:, 0]) - 0.034)
                                / 0.016) ** 2))
        write_acc(_bp154["attributes"]["POSITION"],
                  _bv154.astype("f4"))
        _lp154 = g["meshes"][HEAD]["primitives"][-2]
        _lv154 = acc(_lp154["attributes"]["POSITION"]).astype("f8")
        _lv154[:, 1] += _f154 * 0.0016 * np.exp(
            -((np.abs(_lv154[:, 0]) - 0.015) / 0.014) ** 2)
        write_acc(_lp154["attributes"]["POSITION"],
                  _lv154.astype("f4"))
        _hp154 = g["meshes"][HAIRF]["primitives"][0]
        _hv154 = acc(_hp154["attributes"]["POSITION"]).astype("f8") * 1000.0
        _edge154 = ss(1705.0, 1648.0, _hv154[:, 1]) \
            * ss(88.0, 112.0, _hv154[:, 2])
        _hv154[:, 1] += _f154 * _edge154 * 7.0 * np.exp(
            -(_hv154[:, 0] / 17.0) ** 2)
        write_acc(_hp154["attributes"]["POSITION"],
                  (_hv154 / 1000.0).astype("f4"))
        print("FACE_ZERO7 short lower face dose", _f154)
    if _f155:
        _bp155 = g["meshes"][HEAD]["primitives"][-1]
        _bv155 = acc(_bp155["attributes"]["POSITION"]).astype("f8")
        _bv155[:, 1] += _f155 * (
            0.0045 * np.exp(-(_bv155[:, 0] / 0.020) ** 2)
            + 0.0035 * np.exp(-((np.abs(_bv155[:, 0]) - 0.036)
                                / 0.015) ** 2)
            + 0.0025 * ss(0.038, 0.058, np.abs(_bv155[:, 0])))
        write_acc(_bp155["attributes"]["POSITION"],
                  _bv155.astype("f4"))
        _lp155 = g["meshes"][HEAD]["primitives"][-2]
        _lv155 = acc(_lp155["attributes"]["POSITION"]).astype("f8")
        _lv155[:, 1] += _f155 * (
            0.0025 * np.exp(-((np.abs(_lv155[:, 0]) - 0.014)
                              / 0.013) ** 2)
            + 0.0015 * ss(0.036, 0.056, np.abs(_lv155[:, 0])))
        write_acc(_lp155["attributes"]["POSITION"],
                  _lv155.astype("f4"))
        _hp155 = g["meshes"][HAIRF]["primitives"][0]
        _hv155 = acc(_hp155["attributes"]["POSITION"]).astype("f8") * 1000.0
        _edge155 = ss(1705.0, 1648.0, _hv155[:, 1]) \
            * ss(88.0, 112.0, _hv155[:, 2]) \
            * ss(74.0, 56.0, np.abs(_hv155[:, 0]))
        _notch155 = 0.5 - 0.5 * np.cos(
            2 * math.pi * _hv155[:, 0] / 24.0)
        _hv155[:, 1] += _f155 * _edge155 * (5.0 + 11.0 * _notch155)
        _hv155[:, 2] -= _f155 * _edge155 * 3.0
        write_acc(_hp155["attributes"]["POSITION"],
                  (_hv155 / 1000.0).astype("f4"))
        for _pi155 in (2, 3):
            _sp155 = g["meshes"][HAIRF]["primitives"][_pi155]
            _sv155 = acc(_sp155["attributes"]["POSITION"]).astype("f8")
            _low155 = ss(1.640, 1.560, _sv155[:, 1])
            _sv155[:, 0] -= np.sign(_sv155[:, 0]) \
                * _f155 * 0.006 * _low155
            _sv155[:, 2] -= _f155 * 0.003 * _low155
            write_acc(_sp155["attributes"]["POSITION"],
                      _sv155.astype("f4"))
        print("FACE_ZERO8 calm brow fringe dose", _f155)
    if _f156:
        _bp156 = g["meshes"][HEAD]["primitives"][-1]
        _bv156 = acc(_bp156["attributes"]["POSITION"]).astype("f8")
        _bv156[:, 1] += _f156 * (
            0.0035 * np.exp(-(_bv156[:, 0] / 0.019) ** 2)
            + 0.0020 * np.exp(-((np.abs(_bv156[:, 0]) - 0.034)
                                / 0.014) ** 2))
        write_acc(_bp156["attributes"]["POSITION"],
                  _bv156.astype("f4"))
        # sonda hide=lash: o "bravo" e o cilio (linha diagonal
        # y1653 dentro -> y1642 fora + fio baixo y1632 cruzando
        # a iris), nao a sobrancelha (escondida na franja).
        # Remapeia a linha do cilio p/ arco calmo acima do olho:
        # dentro 1646, meio 1650, fora 1647; fio baixo sobe.
        _lp156 = g["meshes"][HEAD]["primitives"][-2]
        _lv156 = acc(_lp156["attributes"]["POSITION"]).astype("f8")
        _ax156 = np.abs(_lv156[:, 0]) * 1000.0
        _cur156 = np.interp(_ax156, [10, 25, 35, 45, 58],
                            [1653, 1647, 1644, 1642, 1642])
        _des156 = np.interp(_ax156, [10, 25, 35, 45, 58],
                            [1646, 1649, 1650, 1649, 1647])
        _dy156 = (_des156 - _cur156) + np.maximum(
            0.0, 1644.0 - _lv156[:, 1] * 1000.0) * 0.8
        _lv156[:, 1] += _f156 * _dy156 / 1000.0
        write_acc(_lp156["attributes"]["POSITION"],
                  _lv156.astype("f4"))
        print("FACE_ZERO9 lash arc dy_mm", round(float(_dy156.min()), 1),
              round(float(_dy156.max()), 1))
        _hp156 = g["meshes"][HAIRF]["primitives"][0]
        _hv156 = acc(_hp156["attributes"]["POSITION"]).astype("f8") * 1000.0
        _edge156 = ss(1705.0, 1648.0, _hv156[:, 1]) \
            * ss(88.0, 112.0, _hv156[:, 2]) \
            * ss(74.0, 56.0, np.abs(_hv156[:, 0]))
        _notch156 = 0.5 - 0.5 * np.cos(
            2 * math.pi * _hv156[:, 0] / 24.0)
        _hv156[:, 1] += _f156 * _edge156 * (3.0 + 7.0 * _notch156)
        _hv156[:, 2] -= _f156 * _edge156 * 2.0
        write_acc(_hp156["attributes"]["POSITION"],
                  (_hv156 / 1000.0).astype("f4"))
        print("FACE_ZERO9 round cheek calm eye dose", _f156)
    if _f157:
        _hp157 = g["meshes"][HAIRF]["primitives"][0]
        _hv157 = acc(_hp157["attributes"]["POSITION"]).astype("f8") * 1000.0
        _edge157 = ss(1705.0, 1648.0, _hv157[:, 1]) \
            * ss(88.0, 112.0, _hv157[:, 2]) \
            * ss(74.0, 56.0, np.abs(_hv157[:, 0]))
        _notch157 = 0.5 - 0.5 * np.cos(
            2 * math.pi * _hv157[:, 0] / 24.0)
        _hv157[:, 1] += _f157 * _edge157 * (4.0 + 10.0 * _notch157)
        _hv157[:, 2] -= _f157 * _edge157 * 3.0
        write_acc(_hp157["attributes"]["POSITION"],
                  (_hv157 / 1000.0).astype("f4"))
        print("FACE_ZERO10 round short face dose", _f157)
    if _f158:
        _hp158 = g["meshes"][HAIRF]["primitives"][0]
        _hv158 = acc(_hp158["attributes"]["POSITION"]).astype("f8") * 1000.0
        _edge158 = ss(1705.0, 1648.0, _hv158[:, 1]) \
            * ss(88.0, 112.0, _hv158[:, 2]) \
            * ss(74.0, 56.0, np.abs(_hv158[:, 0]))
        _notch158 = 0.5 - 0.5 * np.cos(
            2 * math.pi * _hv158[:, 0] / 24.0)
        _hv158[:, 1] += _f158 * _edge158 * (5.0 + 12.0 * _notch158)
        _hv158[:, 2] -= _f158 * _edge158 * 3.0
        write_acc(_hp158["attributes"]["POSITION"],
                  (_hv158 / 1000.0).astype("f4"))
        _bp158 = g["meshes"][HEAD]["primitives"][-1]
        _bv158 = acc(_bp158["attributes"]["POSITION"]).astype("f8")
        _bv158[:, 1] += _f158 * (
            0.0030 * np.exp(-(_bv158[:, 0] / 0.019) ** 2)
            + 0.0018 * np.exp(-((np.abs(_bv158[:, 0]) - 0.034)
                                / 0.014) ** 2))
        write_acc(_bp158["attributes"]["POSITION"],
                  _bv158.astype("f4"))
        print("FACE_ZERO11 round short face dose", _f158)
    if _f159:
        _hp159 = g["meshes"][HAIRF]["primitives"][0]
        _hv159 = acc(_hp159["attributes"]["POSITION"]).astype("f8") * 1000.0
        _edge159 = ss(1705.0, 1648.0, _hv159[:, 1]) \
            * ss(88.0, 112.0, _hv159[:, 2]) \
            * ss(74.0, 56.0, np.abs(_hv159[:, 0]))
        _notch159 = 0.5 - 0.5 * np.cos(
            2 * math.pi * _hv159[:, 0] / 24.0)
        _hv159[:, 1] += _f159 * _edge159 * (5.0 + 12.0 * _notch159)
        _hv159[:, 2] -= _f159 * _edge159 * 3.0
        write_acc(_hp159["attributes"]["POSITION"],
                  (_hv159 / 1000.0).astype("f4"))
        _bp159 = g["meshes"][HEAD]["primitives"][-1]
        _bv159 = acc(_bp159["attributes"]["POSITION"]).astype("f8")
        _bv159[:, 1] += _f159 * (
            0.0030 * np.exp(-(_bv159[:, 0] / 0.019) ** 2)
            + 0.0018 * np.exp(-((np.abs(_bv159[:, 0]) - 0.034)
                                / 0.014) ** 2))
        write_acc(_bp159["attributes"]["POSITION"],
                  _bv159.astype("f4"))
        print("FACE_ZERO12 round short face dose", _f159)
    if _f160:
        _sp160 = g["meshes"][HEAD]["primitives"][0]
        _sv160 = acc(_sp160["attributes"]["POSITION"]).astype("f8")
        _sx0 = _sv160[:, 0] * 1000.0
        _sy0 = _sv160[:, 1] * 1000.0
        _sz0 = _sv160[:, 2] * 1000.0
        _sf0 = np.clip((_sz0 - 70.0) / 48.0, 0.0, 1.0)

        # 1) Re-contorno continuo mochi/oval suave abaixo dos olhos (y <= 1632)
        #    Tira completamente a parede vertical e a quina/degrau em y=1563..1571
        #    Mapeia o piso inferior de y=1555..1632 -> 1559..1632 (rosto mais curto/doce)
        _m_low = _sy0 < 1632.0
        if _m_low.any():
            _yl = _sy0[_m_low]
            # Encurta verticalmente o terco inferior (mais parecido com REF frente)
            _u_y = np.clip((1632.0 - _yl) / 76.5, 0.0, 1.0)
            _y_new = 1632.0 - 72.0 * (_u_y ** 0.96)
            _sv160[_m_low, 1] = (_yl * (1.0 - _f160) + _y_new * _f160) / 1000.0

            # Largura-alvo por superelipse continua suave (zero degrau / zero quina)
            # Pico macio na bochecha (y=1616 -> ~70.8 mm), curva redonda ate queixo
            _y_cur = _sv160[_m_low, 1] * 1000.0
            _t_c = np.clip((1616.0 - _y_cur) / 56.5, 0.0, 1.0)
            # Acima de 1616 mistura suave com a largura da tempera (66 mm em 1632)
            _up_b = np.clip((_y_cur - 1616.0) / 16.0, 0.0, 1.0)
            _rx_mochi = 71.0 * (np.maximum(1.0 - (_t_c ** 2.02), 0.0) ** 0.56)
            _rx_mochi = np.maximum(_rx_mochi, 11.5)
            _rx_target = _rx_mochi * (1.0 - _up_b) + 65.5 * _up_b

            # Mede raio lateral atual por faixa Y (so escala o contorno externo, preserva centro)
            _xl = _sx0[_m_low]
            _zl = _sz0[_m_low]
            _cur_rx = np.zeros_like(_yl)
            _bins = np.linspace(1555.0, 1633.0, 26)
            for _bi in range(len(_bins) - 1):
                _bm = (_y_cur >= _bins[_bi]) & (_y_cur < _bins[_bi + 1]) & (_zl > 35.0)
                if _bm.any():
                    _rm = max(float(np.abs(_xl[_bm]).max()), 12.0)
                    _bm_all = (_y_cur >= _bins[_bi]) & (_y_cur < _bins[_bi + 1])
                    _cur_rx[_bm_all] = _rm
            _cur_rx = np.maximum(_cur_rx, 12.0)
            _ratio = np.clip(_rx_target / _cur_rx, 0.52, 1.18)
            # Mistura suave p/ nao esticar o meio (olho/boca/nariz preservados)
            _edge_w = np.clip(ss(10.0, 34.0, np.abs(_xl)), 0.0, 1.0)
            _blend_x = ss(1632.0, 1618.0, _y_cur) * (0.28 + 0.72 * _edge_w)
            _scale_x = 1.0 + (_ratio - 1.0) * _blend_x * _f160
            _sv160[_m_low, 0] = (_xl * _scale_x) / 1000.0

            # Perfil: recolhe levemente a parte mais baixa do queixo p/ curva suave
            _ch_tuck = np.clip((1574.0 - _y_cur) / 16.0, 0.0, 1.0) ** 1.5
            _sv160[_m_low, 2] -= 0.001 * _f160 * 3.0 * _ch_tuck * np.clip((_zl - 60.0) / 50.0, 0.0, 1.0)

        # 2) Micro-escultura labial doce (almofada do labio inferior + centro suave)
        _sx1 = _sv160[:, 0] * 1000.0
        _sy1 = _sv160[:, 1] * 1000.0
        _sz1 = _sv160[:, 2] * 1000.0
        _sf1 = np.clip((_sz1 - 75.0) / 45.0, 0.0, 1.0)
        _lp_pil = np.exp(-((_sy1 - 1587.2) / 3.4) ** 2) * np.exp(-(_sx1 / 8.0) ** 2) * _sf1
        _sv160[:, 2] += 0.001 * _f160 * 1.4 * _lp_pil
        _lp_up = np.exp(-((_sy1 - 1592.4) / 2.6) ** 2) * np.exp(-(_sx1 / 7.5) ** 2) * _sf1
        _sv160[:, 2] += 0.001 * _f160 * 0.9 * _lp_up
        write_acc(_sp160["attributes"]["POSITION"], _sv160.astype("f4"))

        # Recompute smooth vertex normals (mesma convencao de winding de _I148)
        _sn160 = np.zeros_like(_sv160)
        _fn160 = np.cross(_sv160[_I148[:, 1]] - _sv160[_I148[:, 0]],
                          _sv160[_I148[:, 2]] - _sv160[_I148[:, 0]])
        for _k in range(3):
            np.add.at(_sn160, _I148[:, _k], _fn160)
        _sn160 /= np.maximum(np.linalg.norm(_sn160, axis=1, keepdims=True), 1e-9)
        write_acc(_sp160["attributes"]["NORMAL"], _sn160.astype("f4"))

        # 3) COLOR_0: pele pessego-creme + blush macio + BOCA BONITA EM ARCO M-BOW
        _base_skin10 = np.array([0.948, 0.808, 0.728])
        _C160 = np.tile(_base_skin10, (len(_sv160), 1))
        # Blush oval macio e difuso sob os olhos (ref)
        _bl10 = np.exp(-((_sy1 - 1618.0) / 13.0) ** 2)             * np.exp(-((np.abs(_sx1) - 35.0) / 26.0) ** 2) * _sf1
        _C160 = _C160 * (1.0 - 0.52 * _bl10[:, None])             + np.array([0.96, 0.51, 0.47]) * (0.52 * _bl10[:, None])
        # Ponta do nariz sutil e quente (zero barra/mustache)
        _nt10 = np.exp(-((_sy1 - 1614.0) / 2.8) ** 2) * np.exp(-(_sx1 / 3.4) ** 2) * _sf1
        _C160 = _C160 * (1.0 - 0.16 * _nt10[:, None])             + np.array([0.93, 0.63, 0.55]) * (0.16 * _nt10[:, None])

        # Boca bonita da ref: arco de sorriso suave + labio inferior pessego-rosa + brilho
        _ax10 = np.abs(_sx1)
        _y_smile = 1590.0 + 1.05 * np.clip(_ax10 / 9.2, 0.0, 1.35) ** 2
        # Upper lip soft rose M-bow (casado ao passo vertical ~2.85 mm dos vertices)
        _y_up = _y_smile + 2.4 - 0.65 * np.exp(-(_ax10 / 2.8) ** 2)
        _up_lip = np.exp(-((_sy1 - _y_up) / 2.4) ** 2) * np.exp(-(_ax10 / 9.8) ** 2) * _sf1
        _C160 = _C160 * (1.0 - 0.58 * _up_lip[:, None]) \
            + np.array([0.93, 0.45, 0.46]) * (0.58 * _up_lip[:, None])
        # Lower lip plush coral-peach pillow (macio, cheio e bonito como na ref)
        _y_lo = _y_smile - 2.6
        _lo_lip = np.exp(-((_sy1 - _y_lo) / 3.6) ** 2) * np.exp(-(_ax10 / 10.2) ** 2) * _sf1
        _C160 = _C160 * (1.0 - 0.84 * _lo_lip[:, None]) \
            + np.array([0.95, 0.44, 0.46]) * (0.84 * _lo_lip[:, None])
        # Warm glossy peach highlight on lower lip center (nao eh ponto branco!)
        _hi_lip = np.exp(-((_sy1 - (_y_lo - 0.2)) / 2.0) ** 2) * np.exp(-(_ax10 / 5.0) ** 2) * _sf1
        _C160 = _C160 * (1.0 - 0.52 * _hi_lip[:, None]) \
            + np.array([0.99, 0.74, 0.70]) * (0.52 * _hi_lip[:, None])
        # Crisp smiling parting line (sigma 1.75 mm p/ nao cair entre linhas de vertice!)
        _gl10 = np.exp(-((_sy1 - _y_smile) / 1.75) ** 2) * np.exp(-(_ax10 / 10.2) ** 2) * _sf1
        _C160 = _C160 * (1.0 - 0.86 * _gl10[:, None]) \
            + np.array([0.48, 0.14, 0.16]) * (0.86 * _gl10[:, None])
        write_acc(_sp160["attributes"]["COLOR_0"], _C160.astype("f4"))
        print("FACE_ZERO13 mochi-oval-recontour pretty-M-bow-mouth glossy-lower-lip")
    if _f161:
        # 1) m7 p6: rosto.olho.claude.eye (5122 verts, COLOR_0 RGBA)
        _ep161 = g["meshes"][HEAD]["primitives"][6]
        _ev161 = acc(_ep161["attributes"]["POSITION"]).astype("f8") * 1000.0
        _ec161 = acc(_ep161["attributes"]["COLOR_0"]).astype("f8")
        _ex = _ev161[:, 0]
        _ey = _ev161[:, 1]
        _ez = _ev161[:, 2]

        # Centro real de cada olho (evita deslocamento de pupila/cantos)
        _xc = np.where(_ex >= 0.0, 37.2, -36.8)
        _yc = 1636.3
        _dx = _ex - _xc
        _dy = _ey - _yc

        # Iris um pouco mais larga e calma (leitura sonolenta/doce da ref)
        _r_iris = np.sqrt((_dx / 11.0) ** 2 + (_dy / 7.8) ** 2)
        _r_pupil = np.sqrt((_dx / 4.4) ** 2 + ((_dy - 0.1) / 4.0) ** 2)

        # Esclera marfim suave (nao branco duro!) + sombra de palpebra e cantos rosados
        _sclera = np.tile(np.array([0.960, 0.928, 0.922]), (len(_ev161), 1))
        _lid_sh = ss(1638.5, 1644.0, _ey)
        _sclera = _sclera * (1.0 - 0.42 * _lid_sh[:, None]) \
            + np.array([0.62, 0.54, 0.58]) * (0.42 * _lid_sh[:, None])
        _corner_sh = ss(11.5, 22.0, np.abs(_dx))
        _sclera = _sclera * (1.0 - 0.42 * _corner_sh[:, None]) \
            + np.array([0.88, 0.70, 0.68]) * (0.42 * _corner_sh[:, None])

        # Iris castanho-ambar rica da referencia
        _ty = np.clip((_dy + 7.8) / 15.6, 0.0, 1.0)
        _col_low = np.array([0.84, 0.54, 0.27])     # ambar-mel brilhante
        _col_mid = np.array([0.40, 0.19, 0.10])     # castanho quente
        _col_top = np.array([0.12, 0.05, 0.035])    # espresso escuro

        _w_low = np.clip(1.0 - _ty / 0.58, 0.0, 1.0) ** 1.15
        _w_top = np.clip((_ty - 0.40) / 0.60, 0.0, 1.0) ** 1.05
        _iris = _col_mid[None, :] * (1.0 - _w_low[:, None] - _w_top[:, None]).clip(0.0, 1.0) \
            + _col_low[None, :] * _w_low[:, None] \
            + _col_top[None, :] * _w_top[:, None]

        # Crescente luminoso extra no fundo da iris
        _cresc = np.exp(-((_dy + 3.4) / 2.4) ** 2) * np.exp(-(_dx / 6.0) ** 2)
        _iris = _iris * (1.0 - 0.60 * _cresc[:, None]) \
            + np.array([0.96, 0.68, 0.36]) * (0.60 * _cresc[:, None])

        # Anel limbal escuro nitido na borda externa da iris
        _limbus = ss(0.76, 0.96, _r_iris) * (1.0 - ss(1.00, 1.08, _r_iris))
        _iris = _iris * (1.0 - 0.85 * _limbus[:, None]) \
            + np.array([0.09, 0.035, 0.028]) * (0.85 * _limbus[:, None])

        # Pupila nitida escura central
        _p_mask = 1.0 - ss(0.68, 1.02, _r_pupil)
        _iris = _iris * (1.0 - 0.94 * _p_mask[:, None]) \
            + np.array([0.05, 0.02, 0.018]) * (0.94 * _p_mask[:, None])

        # Mistura iris sobre esclera com borda antialiasada suave
        _i_mask = 1.0 - ss(0.95, 1.06, _r_iris)
        _eye_rgb = _sclera * (1.0 - _i_mask[:, None]) + _iris * _i_mask[:, None]

        # Dois catchlights brilhantes (mesma direcao de luz em ambos os olhos)
        _dx_l = _dx + 3.5
        _dy_l = _dy - 2.2
        _h1 = np.exp(-((_dx_l / 2.2) ** 2 + (_dy_l / 1.7) ** 2))
        _dx_s = _dx - 3.0
        _dy_s = _dy + 2.4
        _h2 = np.exp(-((_dx_s / 1.3) ** 2 + (_dy_s / 1.05) ** 2))
        _eye_rgb = _eye_rgb * (1.0 - 0.95 * _h1[:, None]) + np.array([1.0, 0.99, 0.97]) * (0.95 * _h1[:, None])
        _eye_rgb = _eye_rgb * (1.0 - 0.82 * _h2[:, None]) + np.array([1.0, 0.94, 0.86]) * (0.82 * _h2[:, None])

        # Aplica apenas na face frontal do olho (evita mexer em fundo interno Z < 92)
        _front_e = ss(92.0, 105.0, _ez) * _f161
        _ec161[:, :3] = _ec161[:, :3] * (1.0 - _front_e[:, None]) + _eye_rgb * _front_e[:, None]
        write_acc(_ep161["attributes"]["COLOR_0"], np.clip(_ec161, 0.0, 1.0).astype("f4"))

        # 2) m7 p7: cilio superior mais escuro/definido (espresso-preto suave)
        _lp161 = g["meshes"][HEAD]["primitives"][7]
        _lc161 = acc(_lp161["attributes"]["COLOR_0"]).astype("f8")
        _lc161[:, :3] = _lc161[:, :3] * (1.0 - _f161) + np.array([0.045, 0.022, 0.028]) * _f161
        write_acc(_lp161["attributes"]["COLOR_0"], _lc161.astype("f4"))

        # 3) m7 p5: socket aquecido suave para casar com pele pessego-creme
        _sk161 = g["meshes"][HEAD]["primitives"][5]
        _sc161 = acc(_sk161["attributes"]["COLOR_0"]).astype("f8")
        _sc161[:, :3] = _sc161[:, :3] * (1.0 - 0.55 * _f161) + np.array([0.88, 0.68, 0.60]) * (0.55 * _f161)
        write_acc(_sk161["attributes"]["COLOR_0"], _sc161.astype("f4"))
        print("FACE_ZERO14 luminous-amber-iris crisp-pupil dual-catchlights dark-lash")
    if _f162:
        # 1) Formato do rosto: bochecha mais cheia/doce + queixo em V-mochi sem quina
        _sp162 = g["meshes"][HEAD]["primitives"][0]
        _sv162 = acc(_sp162["attributes"]["POSITION"]).astype("f8")
        _sx2 = _sv162[:, 0] * 1000.0
        _sy2 = _sv162[:, 1] * 1000.0
        _sz2 = _sv162[:, 2] * 1000.0
        _sf2 = np.clip((_sz2 - 65.0) / 50.0, 0.0, 1.0)

        # Enche suave a bochecha macia (y=1602..1624) p/ tirar aspecto murcho/estreito
        _plump2 = np.exp(-((_sy2 - 1612.0) / 14.0) ** 2) * ss(22.0, 56.0, np.abs(_sx2))
        _sv162[:, 0] += np.sign(_sv162[:, 0]) * 0.001 * _f162 * 4.2 * _plump2 * (0.45 + 0.55 * _sf2)

        # Afina suavemente a ponta baixa do queixo e ergue quinas externas (V-mochi doce)
        _t_ch2 = np.clip((1598.0 - _sy2) / 38.0, 0.0, 1.0) ** 1.35
        _sv162[:, 0] *= (1.0 - 0.115 * _f162 * _t_ch2 * ss(8.0, 32.0, np.abs(_sx2)))
        _lift_c2 = np.clip((1578.0 - _sy2) / 22.0, 0.0, 1.0) * ss(18.0, 44.0, np.abs(_sx2))
        _sv162[:, 1] += 0.001 * _f162 * 2.8 * _lift_c2
        write_acc(_sp162["attributes"]["POSITION"], _sv162.astype("f4"))

        # Recompute smooth vertex normals (mesma convencao de winding de _I148)
        _sn162 = np.zeros_like(_sv162)
        _fn162 = np.cross(_sv162[_I148[:, 1]] - _sv162[_I148[:, 0]],
                          _sv162[_I148[:, 2]] - _sv162[_I148[:, 0]])
        for _k in range(3):
            np.add.at(_sn162, _I148[:, _k], _fn162)
        _sn162 /= np.maximum(np.linalg.norm(_sn162, axis=1, keepdims=True), 1e-9)
        write_acc(_sp162["attributes"]["NORMAL"], _sn162.astype("f4"))

        # 2) Olhos mais largos/amendoados e semicerrados (m7 p5 socket, p6 eye, p7 lash)
        for _pi162 in (5, 6, 7):
            _ep = g["meshes"][HEAD]["primitives"][_pi162]
            _ev = acc(_ep["attributes"]["POSITION"]).astype("f8")
            _xc_m = np.where(_ev[:, 0] >= 0.0, 0.0372, -0.0368)
            _yc_m = 1.6363
            # Alarga leve X (+5.5%) e calma levemente Y (-4%) p/ amendoa doce
            _ev[:, 0] = _xc_m + (_ev[:, 0] - _xc_m) * (1.0 + 0.055 * _f162)
            _ev[:, 1] = _yc_m + (_ev[:, 1] - _yc_m) * (1.0 - 0.04 * _f162)
            if _pi162 == 7:
                # Baixa leve o cilio superior p/ leitura semicerrada serena
                _ev[:, 1] -= 0.0012 * _f162 * ss(1.6375, 1.6435, _ev[:, 1])
            write_acc(_ep["attributes"]["POSITION"], _ev.astype("f4"))

        # 3) Repinta m7 p6 (olho): faixa superior escura de cilio, cantos sem filete
        #    branco, iris 11.6x8.1 encaixada sob a palpebra e catchlights brilhantes
        _ep162 = g["meshes"][HEAD]["primitives"][6]
        _ev162 = acc(_ep162["attributes"]["POSITION"]).astype("f8") * 1000.0
        _ec162 = acc(_ep162["attributes"]["COLOR_0"]).astype("f8")
        _ex2, _ey2, _ez2 = _ev162[:, 0], _ev162[:, 1], _ev162[:, 2]
        _xc2 = np.where(_ex2 >= 0.0, 37.2, -36.8)
        _yc2 = 1635.7
        _dx2 = _ex2 - _xc2
        _dy2 = _ey2 - _yc2

        _r_ir2 = np.sqrt((_dx2 / 11.6) ** 2 + (_dy2 / 8.1) ** 2)
        _r_pu2 = np.sqrt((_dx2 / 4.5) ** 2 + ((_dy2 - 0.1) / 4.1) ** 2)

        # Esclera marfim suave + sombra forte sob palpebra + cantos rosados quentes
        _scl2 = np.tile(np.array([0.955, 0.922, 0.916]), (len(_ev162), 1))
        _lid_s2 = ss(1637.8, 1642.5, _ey2)
        _scl2 = _scl2 * (1.0 - 0.56 * _lid_s2[:, None])             + np.array([0.52, 0.42, 0.45]) * (0.56 * _lid_s2[:, None])
        _crn2 = ss(12.2, 20.5, np.abs(_dx2))
        _scl2 = _scl2 * (1.0 - 0.72 * _crn2[:, None])             + np.array([0.84, 0.63, 0.58]) * (0.72 * _crn2[:, None])

        # Iris castanho-ambar luminosa rica
        _ty2 = np.clip((_dy2 + 8.1) / 16.2, 0.0, 1.0)
        _w_l2 = np.clip(1.0 - _ty2 / 0.58, 0.0, 1.0) ** 1.15
        _w_t2 = np.clip((_ty2 - 0.38) / 0.62, 0.0, 1.0) ** 1.05
        _ir2 = np.array([0.40, 0.19, 0.10])[None, :] * np.clip(1.0 - _w_l2 - _w_t2, 0.0, 1.0)[:, None]             + np.array([0.86, 0.55, 0.27])[None, :] * _w_l2[:, None]             + np.array([0.11, 0.045, 0.03])[None, :] * _w_t2[:, None]
        _cres2 = np.exp(-((_dy2 + 3.6) / 2.5) ** 2) * np.exp(-(_dx2 / 6.2) ** 2)
        _ir2 = _ir2 * (1.0 - 0.62 * _cres2[:, None])             + np.array([0.97, 0.69, 0.37]) * (0.62 * _cres2[:, None])
        _lmb2 = ss(0.76, 0.96, _r_ir2) * (1.0 - ss(1.00, 1.08, _r_ir2))
        _ir2 = _ir2 * (1.0 - 0.88 * _lmb2[:, None])             + np.array([0.075, 0.03, 0.025]) * (0.88 * _lmb2[:, None])
        _pu2 = 1.0 - ss(0.68, 1.02, _r_pu2)
        _ir2 = _ir2 * (1.0 - 0.95 * _pu2[:, None])             + np.array([0.04, 0.018, 0.016]) * (0.95 * _pu2[:, None])

        _im2 = 1.0 - ss(0.95, 1.06, _r_ir2)
        _rgb2 = _scl2 * (1.0 - _im2[:, None]) + _ir2 * _im2[:, None]

        # Faixa superior escura de cilio/palpebra (dá leitura grossa/serena da ref!)
        _top_band = ss(1640.0, 1642.2, _ey2)
        _rgb2 = _rgb2 * (1.0 - 0.88 * _top_band[:, None])             + np.array([0.055, 0.025, 0.03]) * (0.88 * _top_band[:, None])

        # Dois catchlights brilhantes abaixo da faixa superior
        _h1_2 = np.exp(-(((_dx2 + 3.6) / 2.2) ** 2 + ((_dy2 - 1.8) / 1.7) ** 2))
        _h2_2 = np.exp(-(((_dx2 - 3.2) / 1.3) ** 2 + ((_dy2 + 2.6) / 1.05) ** 2))
        _rgb2 = _rgb2 * (1.0 - 0.95 * _h1_2[:, None]) + np.array([1.0, 0.99, 0.97]) * (0.95 * _h1_2[:, None])
        _rgb2 = _rgb2 * (1.0 - 0.84 * _h2_2[:, None]) + np.array([1.0, 0.94, 0.86]) * (0.84 * _h2_2[:, None])

        _fe2 = ss(92.0, 105.0, _ez2) * _f162
        _ec162[:, :3] = _ec162[:, :3] * (1.0 - _fe2[:, None]) + _rgb2 * _fe2[:, None]
        write_acc(_ep162["attributes"]["COLOR_0"], np.clip(_ec162, 0.0, 1.0).astype("f4"))
        print("FACE_ZERO15 almond-half-lid-eye top-lash-band plump-cheek V-mochi-chin")
    if _f163:
        # Franja M: entalhes sobem em |x|~18/48, centro e
        # pontas |x|~30/62 ficam baixos (leitura M do Gemini).
        _hp163 = g["meshes"][HAIRF]["primitives"][0]
        _hv163 = acc(_hp163["attributes"]["POSITION"]).astype("f8") * 1000.0
        _edge163 = ss(1705.0, 1648.0, _hv163[:, 1]) \
            * ss(88.0, 112.0, _hv163[:, 2]) \
            * ss(78.0, 58.0, np.abs(_hv163[:, 0]))
        _ax163 = np.abs(_hv163[:, 0])
        _m163 = (4.0
                 + 15.0 * np.exp(-((_ax163 - 18.0) / 7.0) ** 2)
                 + 17.0 * np.exp(-((_ax163 - 48.0) / 8.0) ** 2)
                 - 7.0 * np.exp(-(_hv163[:, 0] / 6.0) ** 2)
                 - 5.0 * np.exp(-((_ax163 - 31.0) / 6.0) ** 2))
        _hv163[:, 1] += _f163 * _edge163 * _m163
        _hv163[:, 2] -= _f163 * _edge163 * 2.0
        write_acc(_hp163["attributes"]["POSITION"],
                  (_hv163 / 1000.0).astype("f4"))
        # Bochecha afina leve + blush difuso na superficie unica.
        _sp163 = g["meshes"][HEAD]["primitives"][0]
        _sv163 = acc(_sp163["attributes"]["POSITION"]).astype("f8")
        _sx163 = _sv163[:, 0] * 1000.0
        _sy163 = _sv163[:, 1] * 1000.0
        _sz163 = _sv163[:, 2] * 1000.0
        _slim163 = np.exp(-((_sy163 - 1612.0) / 17.0) ** 2) \
            * ss(25.0, 55.0, np.abs(_sx163))
        _sv163[:, 0] *= (1.0 - 0.038 * _f163 * _slim163)
        write_acc(_sp163["attributes"]["POSITION"], _sv163.astype("f4"))
        _sn163 = np.zeros_like(_sv163)
        _fn163 = np.cross(_sv163[_I148[:, 1]] - _sv163[_I148[:, 0]],
                          _sv163[_I148[:, 2]] - _sv163[_I148[:, 0]])
        for _k in range(3):
            np.add.at(_sn163, _I148[:, _k], _fn163)
        _sn163 /= np.maximum(np.linalg.norm(_sn163, axis=1, keepdims=True), 1e-9)
        write_acc(_sp163["attributes"]["NORMAL"], _sn163.astype("f4"))
        _sc163 = acc(_sp163["attributes"]["COLOR_0"]).astype("f8")
        _sf163 = np.clip((_sz163 - 75.0) / 45.0, 0.0, 1.0)
        _bl163 = np.exp(-((_sy163 - 1618.0) / 14.0) ** 2) \
            * np.exp(-((np.abs(_sx163) - 35.0) / 27.0) ** 2) * _sf163
        _base163 = np.array([0.948, 0.808, 0.728])
        _mix163 = np.clip(0.50 * _f163 * _bl163, 0.0, 0.85)
        _sc163[:, :3] = _sc163[:, :3] * (1.0 - _mix163[:, None]) \
            + _base163[None, :] * _mix163[:, None]
        write_acc(_sp163["attributes"]["COLOR_0"],
                  np.clip(_sc163, 0.0, 1.0).astype("f4"))
        print("FACE_ZERO16 M-bangs diffuse-blush slim-cheek dose", _f163)
    if _f164:
        _hp164 = g["meshes"][HAIRF]["primitives"][0]
        _hv164 = acc(_hp164["attributes"]["POSITION"]).astype("f8") * 1000.0
        _ax164 = np.abs(_hv164[:, 0])
        _side164 = ss(52.0, 84.0, _ax164) * ss(1670.0, 1550.0, _hv164[:, 1])
        _hv164[:, 1] += _f164 * _side164 * 24.0
        _hv164[:, 0] *= (1.0 - 0.10 * _f164 * _side164)
        _hv164[:, 2] -= _f164 * _side164 * 3.0
        write_acc(_hp164["attributes"]["POSITION"],
                  (_hv164 / 1000.0).astype("f4"))
        _sp164 = g["meshes"][HEAD]["primitives"][0]
        _sv164 = acc(_sp164["attributes"]["POSITION"]).astype("f8")
        _sx164 = _sv164[:, 0] * 1000.0
        _sy164 = _sv164[:, 1] * 1000.0
        _sz164 = _sv164[:, 2] * 1000.0
        _jaw164 = np.exp(-((_sy164 - 1578.0) / 22.0) ** 2) \
            * ss(28.0, 58.0, np.abs(_sx164))
        _sv164[:, 0] *= (1.0 - 0.05 * _f164 * _jaw164)
        write_acc(_sp164["attributes"]["POSITION"], _sv164.astype("f4"))
        _sn164 = np.zeros_like(_sv164)
        _fn164 = np.cross(_sv164[_I148[:, 1]] - _sv164[_I148[:, 0]],
                          _sv164[_I148[:, 2]] - _sv164[_I148[:, 0]])
        for _k in range(3):
            np.add.at(_sn164, _I148[:, _k], _fn164)
        _sn164 /= np.maximum(np.linalg.norm(_sn164, axis=1, keepdims=True), 1e-9)
        write_acc(_sp164["attributes"]["NORMAL"], _sn164.astype("f4"))
        _sc164 = acc(_sp164["attributes"]["COLOR_0"]).astype("f8")
        _sf164 = np.clip((_sz164 - 75.0) / 45.0, 0.0, 1.0)
        _bl164 = np.exp(-((_sy164 - 1618.0) / 15.0) ** 2) \
            * np.exp(-((np.abs(_sx164) - 35.0) / 28.0) ** 2) * _sf164
        _base164 = np.array([0.948, 0.808, 0.728])
        _mix164 = np.clip(0.55 * _f164 * _bl164, 0.0, 0.80)
        _sc164[:, :3] = _sc164[:, :3] * (1.0 - _mix164[:, None]) \
            + _base164[None, :] * _mix164[:, None]
        write_acc(_sp164["attributes"]["COLOR_0"],
                  np.clip(_sc164, 0.0, 1.0).astype("f4"))
        print("FACE_ZERO17 side-fringe diffuse-blush slim-jaw dose", _f164)
    if _f165:
        _hp165 = g["meshes"][HAIRF]["primitives"][0]
        _hv165 = acc(_hp165["attributes"]["POSITION"]).astype("f8") * 1000.0
        _ax165 = np.abs(_hv165[:, 0])
        _side165 = ss(42.0, 70.0, _ax165) * ss(1685.0, 1625.0, _hv165[:, 1]) \
            * ss(55.0, 100.0, _hv165[:, 2])
        _hv165[:, 1] += _f165 * _side165 * 18.0
        _hv165[:, 0] *= (1.0 - 0.070 * _f165 * _side165)
        _hv165[:, 2] -= _f165 * _side165 * 5.0
        _front165 = np.exp(-((_hv165[:, 1] - 1658.0) / 24.0) ** 2) \
            * (1.0 - ss(52.0, 78.0, _ax165)) * ss(85.0, 115.0, _hv165[:, 2])
        _hv165[:, 1] += _f165 * _front165 * 7.0
        write_acc(_hp165["attributes"]["POSITION"],
                  (_hv165 / 1000.0).astype("f4"))
        _sp165 = g["meshes"][HEAD]["primitives"][0]
        _sv165 = acc(_sp165["attributes"]["POSITION"]).astype("f8")
        _sx165 = _sv165[:, 0] * 1000.0
        _sy165 = _sv165[:, 1] * 1000.0
        _sz165 = _sv165[:, 2] * 1000.0
        _cheek165 = np.exp(-((_sy165 - 1612.0) / 26.0) ** 2) \
            * ss(30.0, 60.0, np.abs(_sx165))
        _jaw165 = np.exp(-((_sy165 - 1568.0) / 20.0) ** 2) \
            * ss(26.0, 56.0, np.abs(_sx165))
        _sv165[:, 0] *= (1.0 + 0.020 * _f165 * _cheek165
                         - 0.035 * _f165 * _jaw165)
        write_acc(_sp165["attributes"]["POSITION"], _sv165.astype("f4"))
        _sn165 = np.zeros_like(_sv165)
        _fn165 = np.cross(_sv165[_I148[:, 1]] - _sv165[_I148[:, 0]],
                          _sv165[_I148[:, 2]] - _sv165[_I148[:, 0]])
        for _k in range(3):
            np.add.at(_sn165, _I148[:, _k], _fn165)
        _sn165 /= np.maximum(np.linalg.norm(_sn165, axis=1, keepdims=True), 1e-9)
        write_acc(_sp165["attributes"]["NORMAL"], _sn165.astype("f4"))
        _sc165 = acc(_sp165["attributes"]["COLOR_0"]).astype("f8")
        _sf165 = np.clip((_sz165 - 75.0) / 45.0, 0.0, 1.0)
        _bl165 = np.exp(-((_sy165 - 1616.0) / 17.0) ** 2) \
            * np.exp(-((np.abs(_sx165) - 36.0) / 30.0) ** 2) * _sf165
        _base165 = np.array([0.948, 0.808, 0.728])
        _mix165 = np.clip(0.45 * _f165 * _bl165, 0.0, 0.80)
        _sc165[:, :3] = _sc165[:, :3] * (1.0 - _mix165[:, None]) \
            + _base165[None, :] * _mix165[:, None]
        write_acc(_sp165["attributes"]["COLOR_0"],
                  np.clip(_sc165, 0.0, 1.0).astype("f4"))
        print("FACE_ZERO18 side-hair fringe oval diffuse-blush dose", _f165)
    if _f166:
        _hp166 = g["meshes"][HAIRF]["primitives"][0]
        _hv166 = acc(_hp166["attributes"]["POSITION"]).astype("f8") * 1000.0
        _ax166 = np.abs(_hv166[:, 0])
        _top166 = ss(1695.0, 1760.0, _hv166[:, 1])
        _hv166[:, 1] -= _f166 * _top166 * 16.0
        _hv166[:, 0] *= (1.0 - 0.045 * _f166 * _top166)
        _side166 = ss(44.0, 72.0, _ax166) * ss(1675.0, 1615.0, _hv166[:, 1]) \
            * ss(55.0, 100.0, _hv166[:, 2])
        _hv166[:, 1] += _f166 * _side166 * 14.0
        _hv166[:, 0] *= (1.0 - 0.055 * _f166 * _side166)
        _front166 = np.exp(-((_hv166[:, 1] - 1662.0) / 22.0) ** 2) \
            * (1.0 - ss(50.0, 76.0, _ax166)) * ss(85.0, 115.0, _hv166[:, 2])
        _hv166[:, 1] += _f166 * _front166 * 6.0
        write_acc(_hp166["attributes"]["POSITION"],
                  (_hv166 / 1000.0).astype("f4"))
        _sp166 = g["meshes"][HEAD]["primitives"][0]
        _sv166 = acc(_sp166["attributes"]["POSITION"]).astype("f8")
        _sx166 = _sv166[:, 0] * 1000.0
        _sy166 = _sv166[:, 1] * 1000.0
        _sz166 = _sv166[:, 2] * 1000.0
        _low166 = ss(1592.0, 1548.0, _sy166) * ss(55.0, 95.0, _sz166)
        _sv166[:, 1] += _f166 * _low166 * 0.005
        _cheek166 = np.exp(-((_sy166 - 1608.0) / 24.0) ** 2) \
            * ss(30.0, 58.0, np.abs(_sx166))
        _sv166[:, 0] *= (1.0 + 0.016 * _f166 * _cheek166)
        write_acc(_sp166["attributes"]["POSITION"], _sv166.astype("f4"))
        _sn166 = np.zeros_like(_sv166)
        _fn166 = np.cross(_sv166[_I148[:, 1]] - _sv166[_I148[:, 0]],
                          _sv166[_I148[:, 2]] - _sv166[_I148[:, 0]])
        for _k in range(3):
            np.add.at(_sn166, _I148[:, _k], _fn166)
        _sn166 /= np.maximum(np.linalg.norm(_sn166, axis=1, keepdims=True), 1e-9)
        write_acc(_sp166["attributes"]["NORMAL"], _sn166.astype("f4"))
        print("FACE_ZERO19 flat-top fringe short-lower cheek dose", _f166)
    if _f167:
        _hp167 = g["meshes"][HAIRF]["primitives"][0]
        _hv167 = acc(_hp167["attributes"]["POSITION"]).astype("f8") * 1000.0
        _ax167 = np.abs(_hv167[:, 0])
        _spike167 = np.exp(-((_ax167 - 61.0) / 10.0) ** 2) \
            * ss(1758.0, 1792.0, _hv167[:, 1]) \
            * ss(42.0, 72.0, _hv167[:, 2])
        _hv167[:, 1] -= _f167 * _spike167 * 27.0
        _hv167[:, 0] -= np.sign(_hv167[:, 0]) * _f167 * _spike167 * 4.0
        _hv167[:, 2] -= _f167 * _spike167 * 3.0
        write_acc(_hp167["attributes"]["POSITION"],
                  (_hv167 / 1000.0).astype("f4"))
        # boca mais larga/legivel, centro e eixo intactos
        for _mesh167, _prim167, _sx167 in ((11, 0, 0.10), (HEAD, 2, 0.08)):
            _mp167 = g["meshes"][_mesh167]["primitives"][_prim167]
            _mv167 = acc(_mp167["attributes"]["POSITION"]).astype("f8")
            _mv167[:, 0] *= (1.0 + _sx167 * _f167)
            _mv167[:, 1] = 1.586 + (_mv167[:, 1] - 1.586) \
                * (1.0 + 0.035 * _f167)
            write_acc(_mp167["attributes"]["POSITION"], _mv167.astype("f4"))
            for _tg167 in _mp167.get("targets", []):
                if "POSITION" in _tg167:
                    _tv167 = acc(_tg167["POSITION"]).astype("f8")
                    _tv167[:, 0] *= (1.0 + _sx167 * _f167)
                    write_acc(_tg167["POSITION"], _tv167.astype("f4"))
        _sp167 = g["meshes"][HEAD]["primitives"][0]
        if "COLOR_0" in _sp167["attributes"]:
            _sv167 = acc(_sp167["attributes"]["POSITION"]).astype("f8") * 1000.0
            _sc167 = acc(_sp167["attributes"]["COLOR_0"]).astype("f8").copy()
            _lip167 = np.exp(-((_sv167[:, 0] / 25.0) ** 2
                               + ((_sv167[:, 1] - 1586.0) / 8.5) ** 2)) \
                * ss(100.0, 122.0, _sv167[:, 2])
            _mix167 = np.clip(0.30 * _f167 * _lip167, 0.0, 0.55)
            _pink167 = np.array([0.84, 0.40, 0.44])
            _sc167[:, :3] = _sc167[:, :3] * (1.0 - _mix167[:, None]) \
                + _pink167[None, :] * _mix167[:, None]
            write_acc(_sp167["attributes"]["COLOR_0"],
                      np.clip(_sc167, 0.0, 1.0).astype("f4"))
        print("FACE_ZERO20 cat-ear cap wide mouth dose", _f167,
              "spike_max", round(float(_spike167.max()), 3))
    if _f168:
        _hp168 = g["meshes"][HAIRF]["primitives"][0]
        _hv168 = acc(_hp168["attributes"]["POSITION"]).astype("f8") * 1000.0
        _ax168 = np.abs(_hv168[:, 0])
        _spike168 = np.exp(-((_ax168 - 61.0) / 14.0) ** 2) \
            * ss(1748.0, 1784.0, _hv168[:, 1]) \
            * ss(38.0, 70.0, _hv168[:, 2])
        _hv168[:, 1] -= _f168 * _spike168 * 24.0
        _hv168[:, 0] -= np.sign(_hv168[:, 0]) * _f168 * _spike168 * 5.0
        _hv168[:, 2] -= _f168 * _spike168 * 4.0
        write_acc(_hp168["attributes"]["POSITION"],
                  (_hv168 / 1000.0).astype("f4"))
        for _mesh168, _prim168, _sx168 in ((11, 0, 0.09), (HEAD, 2, 0.07)):
            _mp168 = g["meshes"][_mesh168]["primitives"][_prim168]
            _mv168 = acc(_mp168["attributes"]["POSITION"]).astype("f8")
            _mv168[:, 0] *= (1.0 + _sx168 * _f168)
            _mv168[:, 1] = 1.586 + (_mv168[:, 1] - 1.586) \
                * (1.0 + 0.03 * _f168)
            write_acc(_mp168["attributes"]["POSITION"], _mv168.astype("f4"))
            for _tg168 in _mp168.get("targets", []):
                if "POSITION" in _tg168:
                    _tv168 = acc(_tg168["POSITION"]).astype("f8")
                    _tv168[:, 0] *= (1.0 + _sx168 * _f168)
                    write_acc(_tg168["POSITION"], _tv168.astype("f4"))
        _sp168 = g["meshes"][HEAD]["primitives"][0]
        if "COLOR_0" in _sp168["attributes"]:
            _sv168 = acc(_sp168["attributes"]["POSITION"]).astype("f8") * 1000.0
            _sc168 = acc(_sp168["attributes"]["COLOR_0"]).astype("f8").copy()
            _lip168 = np.exp(-((_sv168[:, 0] / 27.0) ** 2
                               + ((_sv168[:, 1] - 1586.0) / 9.0) ** 2)) \
                * ss(100.0, 122.0, _sv168[:, 2])
            _mix168 = np.clip(0.26 * _f168 * _lip168, 0.0, 0.50)
            _pink168 = np.array([0.84, 0.40, 0.44])
            _sc168[:, :3] = _sc168[:, :3] * (1.0 - _mix168[:, None]) \
                + _pink168[None, :] * _mix168[:, None]
            write_acc(_sp168["attributes"]["COLOR_0"],
                      np.clip(_sc168, 0.0, 1.0).astype("f4"))
        print("FACE_ZERO21 cap spikes wide mouth dose", _f168,
              "spike_max", round(float(_spike168.max()), 3))
    if _f169:
        _hp169 = g["meshes"][HAIRF]["primitives"][0]
        _hv169 = acc(_hp169["attributes"]["POSITION"]).astype("f8") * 1000.0
        _ax169 = np.abs(_hv169[:, 0])
        _spike169 = np.exp(-((_ax169 - 84.0) / 18.0) ** 2) \
            * ss(1700.0, 1760.0, _hv169[:, 1]) \
            * ss(20.0, 60.0, _hv169[:, 2])
        _hv169[:, 1] -= _f169 * _spike169 * 20.0
        _hv169[:, 0] -= np.sign(_hv169[:, 0]) * _f169 * _spike169 * 6.0
        write_acc(_hp169["attributes"]["POSITION"],
                  (_hv169 / 1000.0).astype("f4"))
        _sp169 = g["meshes"][HEAD]["primitives"][0]
        if "COLOR_0" in _sp169["attributes"]:
            _sv169 = acc(_sp169["attributes"]["POSITION"]).astype("f8") * 1000.0
            _sc169 = acc(_sp169["attributes"]["COLOR_0"]).astype("f8").copy()
            _front169 = ss(95.0, 120.0, _sv169[:, 2])
            _side169 = np.exp(-(((np.abs(_sv169[:, 0]) - 11.0) / 5.0) ** 2
                                + ((_sv169[:, 1] - 1612.0) / 12.0) ** 2)) * _front169
            _tip169 = np.exp(-((_sv169[:, 0] / 8.0) ** 2
                               + ((_sv169[:, 1] - 1608.0) / 7.0) ** 2)) * _front169
            _line169 = np.exp(-((_sv169[:, 0] / 24.0) ** 2
                                + ((_sv169[:, 1] - 1586.0) / 3.5) ** 2)) * _front169
            _mix169 = np.clip(0.30 * _f169 * _side169, 0.0, 0.55)
            _sc169[:, :3] = _sc169[:, :3] * (1.0 - _mix169[:, None]) \
                + np.array([0.82, 0.58, 0.54]) * _mix169[:, None]
            _mix169 = np.clip(0.22 * _f169 * _tip169, 0.0, 0.45)
            _sc169[:, :3] = _sc169[:, :3] * (1.0 - _mix169[:, None]) \
                + np.array([1.0, 0.78, 0.72]) * _mix169[:, None]
            _mix169 = np.clip(0.28 * _f169 * _line169, 0.0, 0.55)
            _sc169[:, :3] = _sc169[:, :3] * (1.0 - _mix169[:, None]) \
                + np.array([0.62, 0.28, 0.32]) * _mix169[:, None]
            write_acc(_sp169["attributes"]["COLOR_0"],
                      np.clip(_sc169, 0.0, 1.0).astype("f4"))
        print("FACE_ZERO22 nose cheek hair dose", _f169,
              "spike_max", round(float(_spike169.max()), 3))
    if _f170:
        _hp170 = g["meshes"][HAIRF]["primitives"][0]
        _hv170 = acc(_hp170["attributes"]["POSITION"]).astype("f8") * 1000.0
        _ax170 = np.abs(_hv170[:, 0])
        _side170 = ss(62.0, 92.0, _ax170) \
            * (1.0 - ss(1640.0, 1700.0, _hv170[:, 1])) \
            * ss(0.0, 50.0, _hv170[:, 2])
        _hv170[:, 1] += _f170 * _side170 * 14.0
        _hv170[:, 0] -= np.sign(_hv170[:, 0]) * _f170 * _side170 * 7.0
        write_acc(_hp170["attributes"]["POSITION"],
                  (_hv170 / 1000.0).astype("f4"))
        _sp170 = g["meshes"][HEAD]["primitives"][0]
        if "COLOR_0" in _sp170["attributes"]:
            _sv170 = acc(_sp170["attributes"]["POSITION"]).astype("f8") * 1000.0
            _sc170 = acc(_sp170["attributes"]["COLOR_0"]).astype("f8").copy()
            _front170 = ss(95.0, 120.0, _sv170[:, 2])
            _blush170 = np.exp(-(((np.abs(_sv170[:, 0]) - 38.0) / 20.0) ** 2
                                 + ((_sv170[:, 1] - 1618.0) / 16.0) ** 2)) * _front170
            _mix170 = np.clip(0.34 * _f170 * _blush170, 0.0, 0.60)
            _sc170[:, :3] = _sc170[:, :3] * (1.0 - _mix170[:, None]) \
                + np.array([0.99, 0.84, 0.78]) * _mix170[:, None]
            _lip170 = np.exp(-((_sv170[:, 0] / 30.0) ** 2
                               + ((_sv170[:, 1] - 1586.0) / 4.0) ** 2)) * _front170
            _mix170 = np.clip(0.30 * _f170 * _lip170, 0.0, 0.55)
            _sc170[:, :3] = _sc170[:, :3] * (1.0 - _mix170[:, None]) \
                + np.array([0.66, 0.30, 0.34]) * _mix170[:, None]
            write_acc(_sp170["attributes"]["COLOR_0"],
                      np.clip(_sc170, 0.0, 1.0).astype("f4"))
        print("FACE_ZERO23 cheek blush mouth hair dose", _f170,
              "side_max", round(float(_side170.max()), 3))
    if _rb148:
        # cabelo limpo: franja M (entalhes |x|20/55 sobem, centro
        # e laterais pontas), laterais sobem/afunilam sem capacete
        _hp = g["meshes"][HAIRF]["primitives"][0]
        _hv = acc(_hp["attributes"]["POSITION"]).astype("f8") * 1000.0
        _ax = np.abs(_hv[:, 0])
        _fringe = ss(30.0, 70.0, _hv[:, 2]) \
            * (1.0 - ss(1662.0, 1692.0, _hv[:, 1])) \
            * ss(1560.0, 1620.0, _hv[:, 1])
        # v14: picos-orelha altos e laterais espinhudas; franja
        # rosto; borda sobe em arco continuo com menos
        # serrilhado, sem ponta central, laterais mais curtas
        # v15: franja zigzag preta sobre a sobrancelha -> borda
        # sobe mais em arco continuo, testa/sobrancelha legiveis
        _notch = 19.8 + 4.2 * np.exp(-((_ax - 40.0) / 34.0) ** 2) \
            - 1.8 * np.exp(-(_ax / 22.0) ** 2) \
            + _v17 * (2.0 + 5.5 * np.exp(-(_ax / 26.0) ** 2)) \
            + _v18 * (-3.0 * np.exp(-(_ax / 24.0) ** 2) + 3.0 * np.exp(-((_ax - 45.0) / 25.0) ** 2)) \
            + _v19 * (7.0 * np.exp(-(_ax / 30.0) ** 2) + 4.0 * np.exp(-((_ax - 48.0) / 26.0) ** 2)) \
            + _v21 * (6.0 * np.exp(-(_ax / 30.0) ** 2) + 4.0 * np.exp(-((_ax - 48.0) / 26.0) ** 2)) \
            - _v22 * (8.0 * np.exp(-(_ax / 30.0) ** 2) + 5.0 * np.exp(-((_ax - 48.0) / 26.0) ** 2)) \
            + _v23 * (10.0 * np.exp(-(_ax / 34.0) ** 2) + 6.0 * np.exp(-((_ax - 50.0) / 28.0) ** 2)) \
            + _v24 * (3.0 * np.exp(-(_ax / 36.0) ** 2) + 2.0 * np.exp(-((_ax - 52.0) / 26.0) ** 2)) \
            + _v25 * (-6.0 * np.exp(-(_ax / 28.0) ** 2) + 3.0 * np.exp(-((_ax - 50.0) / 26.0) ** 2)) \
            + _v26 * (-3.0 * np.exp(-(_ax / 30.0) ** 2) + 0.0 * np.exp(-((_ax - 50.0) / 26.0) ** 2)) \
            + _v27 * (-4.0 * np.exp(-(_ax / 26.0) ** 2) + 2.0 * np.exp(-((_ax - 52.0) / 24.0) ** 2)) \
            + _v28 * (-6.0 * np.exp(-(_ax / 24.0) ** 2) + 3.0 * np.exp(-((_ax - 52.0) / 24.0) ** 2)) \
            + _v29 * (16.0 * np.exp(-(_ax / 30.0) ** 2)  + 5.0 * np.exp(-((_ax - 52.0) / 26.0) ** 2)) \
            + _v30 * (10.0 * np.exp(-(_ax / 34.0) ** 2) + 3.0 * np.exp(-((_ax - 54.0) / 28.0) ** 2)) \
            + _v31 * (-5.0 * np.exp(-(_ax / 32.0) ** 2) + 4.0 * np.exp(-((_ax - 54.0) / 26.0) ** 2)) \
            + _v32 * (-7.0 * np.exp(-(_ax / 40.0) ** 2) + 2.0 * np.exp(-((_ax - 54.0) / 26.0) ** 2)) \
            + _v33 * (-6.0 * np.exp(-(_ax / 44.0) ** 2) + 3.0 * np.exp(-((_ax - 56.0) / 26.0) ** 2)) \
            + _v34 * (7.0 * np.exp(-(_ax / 36.0) ** 2) + 3.0 * np.exp(-((_ax - 54.0) / 26.0) ** 2)) \
            + _v35 * (-6.0 * np.exp(-(_ax / 30.0) ** 2) + 2.0 * np.exp(-((_ax - 56.0) / 24.0) ** 2)) \
            + _v36 * (6.0 * np.exp(-(_ax / 34.0) ** 2) + 3.0 * np.exp(-((_ax - 56.0) / 24.0) ** 2)) \
            + _v37 * (-6.0 * np.exp(-(_ax / 38.0) ** 2) + 2.0 * np.exp(-((_ax - 56.0) / 24.0) ** 2)) \
            + _v38 * (4.0 * np.exp(-(_ax / 36.0) ** 2) + 1.0 * np.exp(-((_ax - 56.0) / 24.0) ** 2)) \
            + _v39 * (-6.0 * np.exp(-(_ax / 40.0) ** 2) + 2.0 * np.exp(-((_ax - 56.0) / 24.0) ** 2)) \
            + _v42 * (-16.0 * np.exp(-(_ax / 26.0) ** 2) - 6.0 * np.exp(-((_ax - 52.0) / 22.0) ** 2)) \
            + _v45 * (2.0 * np.exp(-(_ax / 30.0) ** 2) + 0.0 * np.exp(-((_ax - 50.0) / 26.0) ** 2))
        _hv[:, 1] += _rb148 * _fringe * _notch
        _side = ss(62.0, 92.0, _ax) \
            * (1.0 - ss(1640.0, 1700.0, _hv[:, 1])) \
            * ss(0.0, 50.0, _hv[:, 2])
        _hv[:, 1] += _rb148 * _side * (54.0 + 18.0 * _v17 + 14.0 * _v18 + 10.0 * _v19 + 12.0 * _v21 + 8.0 * _v22 + 10.0 * _v23 + 12.0 * _v24 + 8.0 * _v25 + 0.0 * _v26 + 0.0 * _v32 - 58.0 * _v42 - 40.0 * _v45)
        _hv[:, 0] -= np.sign(_hv[:, 0]) * _rb148 * _side * (26.4 + 8.0 * _v17 + 6.0 * _v18 + 5.0 * _v19 + 6.0 * _v21 + 4.0 * _v22 + 6.0 * _v23 + 7.0 * _v24 + 4.0 * _v25 + 0.0 * _v26 + 0.0 * _v32 - 14.0 * _v42 - 10.0 * _v45)
        # picos altos do topo (orelha de gato) descem em curva
        _peak = ss(1660.0, 1750.0, _hv[:, 1]) \
            * np.exp(-((_ax - 62.0) / (70.0 + 18.0 * _v17 + 20.0 * _v18)) ** 2)
        _hv[:, 1] -= _rb148 * _peak * (49.2 + 8.0 * _v17 + 10.0 * _v21 - 6.0 * _v22 + 0.0 * _v26 + 0.0 * _v32 + 0.0 * _v45)
        write_acc(_hp["attributes"]["POSITION"],
                  (_hv / 1000.0).astype("f4"))
        # v17 cartola: massa traseira (prim1, topo plano y1783
        # atras) le retangulo preto sobre a cabeca na camera
        # blow; topo desce em curva e estreita
        _hp1 = g["meshes"][HAIRF]["primitives"][1]
        _hv1 = acc(_hp1["attributes"]["POSITION"]).astype("f8") * 1000.0
        _top1 = ss(1690.0, 1783.0, _hv1[:, 1])
        _hv1[:, 1] -= (_v17 * 42.0 + _v18 * 8.0 + _v19 * 10.0 + _v21 * 12.0 - _v22 * 10.0 + _v24 * 14.0 + _v25 * 10.0 + _v26 * 0.0 + _v32 * 0.0 + _v45 * 0.0) * _top1
        _hv1[:, 0] *= (1.0 - (0.18 * _v17 + 0.04 * _v18 + 0.05 * _v19 + 0.05 * _v21 + 0.06 * _v24 + 0.04 * _v25 + 0.0 * _v26 + 0.0 * _v32 + 0.0 * _v45) * _top1)
        write_acc(_hp1["attributes"]["POSITION"],
                  (_hv1 / 1000.0).astype("f4"))
        # cor limpa: blush difuso sem circulo, linha da boca legivel
        _sp = g["meshes"][HEAD]["primitives"][0]
        if "COLOR_0" in _sp["attributes"]:
            _sv = acc(_sp["attributes"]["POSITION"]).astype("f8") * 1000.0
            _sc = acc(_sp["attributes"]["COLOR_0"]).astype("f8").copy()
            _front = ss(95.0, 120.0, _sv[:, 2])
            # v10: blush ainda forte no contato; neutraliza mais
            # p/ pele em campo lateral/baixo, sem faixa/circulo
            _bl = np.exp(-(((np.abs(_sv[:, 0]) - 56.0) / 38.0) ** 2
                           + ((_sv[:, 1] - 1600.0) / 24.0) ** 2)) * _front
            _mix = np.clip((0.33 * _rb148 + 0.15 * _v21 + 0.18 * _v23 + 0.12 * _v24 + 0.10 * _v25 + 0.12 * _v26 + 0.12 * _v27 + 0.14 * _v28 + 0.18 * _v29 + 0.12 * _v30 + 0.12 * _v31 + 0.15 * _v32 + 0.12 * _v33 + 0.12 * _v34 + 0.12 * _v35 + 0.12 * _v36 + 0.12 * _v37 + 0.12 * _v38 + 0.12 * _v39 + 0.12 * _v41) * _bl, 0.0, 0.36 + 0.12 * min(_v21, 1.0) + 0.18 * min(_v23, 1.0) + 0.12 * min(_v24, 1.0) + 0.10 * min(_v25, 1.0) + 0.12 * min(_v26, 1.0) + 0.12 * min(_v27, 1.0) + 0.14 * min(_v28, 1.0) + 0.14 * min(_v29, 1.0) + 0.10 * min(_v30, 1.0) + 0.10 * min(_v31, 1.0) + 0.12 * min(_v32, 1.0) + 0.10 * min(_v33, 1.0) + 0.10 * min(_v34, 1.0) + 0.10 * min(_v35, 1.0) + 0.10 * min(_v36, 1.0) + 0.10 * min(_v37, 1.0) + 0.10 * min(_v38, 1.0) + 0.10 * min(_v39, 1.0) + 0.10 * min(_v41, 1.0))
            _sc[:, :3] = _sc[:, :3] * (1.0 - _mix[:, None]) \
                + np.array([0.99, 0.85, 0.79]) * _mix[:, None]
            # v10: boca ainda mancha palida; linha mais estreita
            # e escura, centro do selo intacto
            # v16: neutraliza mancha labial larga, linha fica
            _stain = np.exp(-((_sv[:, 0] / 30.0) ** 2
                              + ((_sv[:, 1] - 1588.0) / 10.0) ** 2)) * _front
            _mix = np.clip((0.27 * _rb148 + 0.12 * _v21 + 0.15 * _v32 + 0.12 * _v33 + 0.12 * _v34 + 0.12 * _v35 + 0.12 * _v36 + 0.12 * _v37 + 0.12 * _v38 + 0.12 * _v39 + 0.12 * _v41) * _stain, 0.0, 0.30 + 0.10 * min(_v21, 1.0) + 0.12 * min(_v32, 1.0) + 0.10 * min(_v33, 1.0) + 0.10 * min(_v34, 1.0) + 0.10 * min(_v35, 1.0) + 0.10 * min(_v36, 1.0) + 0.10 * min(_v37, 1.0) + 0.10 * min(_v38, 1.0) + 0.10 * min(_v39, 1.0))
            _sc[:, :3] = _sc[:, :3] * (1.0 - _mix[:, None]) \
                + np.array([0.99, 0.86, 0.80]) * _mix[:, None]
            # v16: ponta do nariz rosa mancha -> pele + sombra lateral
            _nose = np.exp(-((_sv[:, 0] / 13.0) ** 2
                             + ((_sv[:, 1] - 1616.0) / 13.0) ** 2)) * _front
            _mix = np.clip((0.24 * _rb148 + 0.10 * _v21 + 0.14 * _v26 + 0.10 * _v27 + 0.12 * _v28 + 0.16 * _v29 + 0.10 * _v30 + 0.15 * _v31 + 0.15 * _v32 + 0.10 * _v33 + 0.10 * _v34 + 0.10 * _v35 + 0.10 * _v36 + 0.10 * _v37 + 0.10 * _v38 + 0.10 * _v39 + 0.10 * _v41) * _nose, 0.0, 0.27 + 0.08 * min(_v21, 1.0) + 0.14 * min(_v26, 1.0) + 0.10 * min(_v27, 1.0) + 0.12 * min(_v28, 1.0) + 0.12 * min(_v29, 1.0))
            _sc[:, :3] = _sc[:, :3] * (1.0 - _mix[:, None]) \
                + np.array([0.99, 0.87, 0.81]) * _mix[:, None]
            _lip = np.exp(-((_sv[:, 0] / 20.0) ** 2
                            + ((_sv[:, 1] - 1586.0) / 2.2) ** 2)) * _front
            _mix = np.clip((0.318 + 0.20 * _v31 + 0.15 * _v32 + 0.15 * _v33 + 0.15 * _v34 + 0.15 * _v35 + 0.15 * _v36 + 0.15 * _v37 + 0.15 * _v38 + 0.15 * _v39 + 0.15 * _v41) * _rb148 * _lip, 0.0, 0.318 + 0.20 * min(_v31, 1.0) + 0.12 * min(_v32, 1.0) + 0.12 * min(_v33, 1.0) + 0.12 * min(_v34, 1.0) + 0.12 * min(_v35, 1.0) + 0.12 * min(_v36, 1.0) + 0.12 * min(_v37, 1.0) + 0.12 * min(_v38, 1.0) + 0.12 * min(_v39, 1.0) + 0.12 * min(_v41, 1.0))
            _sc[:, :3] = _sc[:, :3] * (1.0 - _mix[:, None]) \
                + np.array([0.40, 0.13, 0.20]) * _mix[:, None]
            # v17: dois labios legiveis (campos estreitos acima/
            # abaixo da linha) + sombra lateral do nariz + blush
            # mais suave; sem mancha larga
            for _cy17, _ry17, _k17 in ((1593.0, 4.5, 0.42 + 0.18 * _v18 + 0.20 * _v19 + 0.22 * _v20 + 0.15 * _v21 + 0.15 * _v25 - 0.10 * _v26 + 0.12 * _v27 + 0.15 * _v28 + 0.16 * _v29 + 0.12 * _v30 - 0.25 * _v31 - 0.20 * _v32 + 0.10 * _v33 + 0.12 * _v34 + 0.12 * _v35 + 0.12 * _v36 + 0.12 * _v37 + 0.12 * _v38 + 0.12 * _v39 + 0.12 * _v41),
                                       (1579.0, 5.5, 0.48 + 0.18 * _v18 + 0.20 * _v19 + 0.22 * _v20 + 0.15 * _v21 + 0.15 * _v25 + 0.12 * _v27 + 0.15 * _v28 + 0.16 * _v29 + 0.12 * _v30 - 0.25 * _v31 - 0.20 * _v32 + 0.10 * _v33 + 0.12 * _v34 + 0.12 * _v35 + 0.12 * _v36 + 0.12 * _v37 + 0.12 * _v38 + 0.12 * _v39)):
                _lf17 = np.exp(-((_sv[:, 0] / (15.0 - 2.0 * _v18 - 2.0 * _v19 - 2.0 * _v20 - 1.5 * _v21 - 1.0 * _v25 + 5.0 * _v29 + 2.0 * _v30 - 2.5 * _v31)) ** 2
                                 + ((_sv[:, 1] - _cy17) / _ry17) ** 2)) * _front
                _mix = np.clip(_k17 * _v17 * _lf17, 0.0, 0.50)
                _sc[:, :3] = _sc[:, :3] * (1.0 - _mix[:, None]) \
                    + np.array([0.92, 0.45, 0.48]) * _mix[:, None]
            _ns17 = np.exp(-(((np.abs(_sv[:, 0]) - 12.0) / 5.0) ** 2
                             + ((_sv[:, 1] - 1610.0) / 11.0) ** 2)) * _front
            _mix = np.clip((0.30 * _v17 + 0.15 * _v18 + 0.20 * _v19 + 0.25 * _v20 + 0.15 * _v21 + 0.12 * _v25 - 0.25 * _v26 + 0.15 * _v27 + 0.15 * _v28 + 0.15 * _v29 + 0.10 * _v30 + 0.10 * _v31 + 0.12 * _v32 + 0.10 * _v33 + 0.10 * _v34 + 0.10 * _v35 + 0.10 * _v36 + 0.10 * _v37 + 0.10 * _v38 + 0.10 * _v39 + 0.12 * _v41) * _ns17, 0.0, 0.45 + 0.10 * min(_v20, 1.0))
            _sc[:, :3] = _sc[:, :3] * (1.0 - _mix[:, None]) \
                + np.array([0.84, 0.62, 0.57]) * _mix[:, None]
            _bl17 = np.exp(-(((np.abs(_sv[:, 0]) - 42.0) / 26.0) ** 2
                             + ((_sv[:, 1] - 1614.0) / 15.0) ** 2)) * _front
            _mix = np.clip((0.22 * _v17 + 0.18 * _v18 + 0.22 * _v19 + 0.25 * _v20 + 0.15 * _v21) * _bl17, 0.0, 0.42 + 0.13 * min(_v20, 1.0))
            _sc[:, :3] = _sc[:, :3] * (1.0 - _mix[:, None]) \
                + np.array([0.99, 0.86, 0.80]) * _mix[:, None]
            # v43 nariz/boca separados: ponta c/ brilho pequeno,
            # narinas sombra, faixa de pele entre nariz e boca
            # neutraliza o rosa que fundia os dois.
            _tip43 = np.exp(-((_sv[:, 0] / 4.5) ** 2
                              + ((_sv[:, 1] - 1613.0) / 3.5) ** 2)) * _front
            _mix = np.clip(0.35 * _v43 * _tip43, 0.0, 0.35)
            _sc[:, :3] = _sc[:, :3] * (1.0 - _mix[:, None]) \
                + np.array([0.99, 0.80, 0.72]) * _mix[:, None]
            _nos43 = np.exp(-(((np.abs(_sv[:, 0]) - 6.5) / 3.0) ** 2
                              + ((_sv[:, 1] - 1607.0) / 2.6) ** 2)) * _front
            _mix = np.clip(0.45 * _v43 * _nos43, 0.0, 0.45)
            _sc[:, :3] = _sc[:, :3] * (1.0 - _mix[:, None]) \
                + np.array([0.72, 0.45, 0.42]) * _mix[:, None]
            _gap43 = np.exp(-((_sv[:, 0] / 14.0) ** 2
                              + ((_sv[:, 1] - 1600.0) / 4.0) ** 2)) * _front
            _mix = np.clip(0.40 * _v43 * _gap43, 0.0, 0.40)
            _sc[:, :3] = _sc[:, :3] * (1.0 - _mix[:, None]) \
                + np.array([0.98, 0.84, 0.78]) * _mix[:, None]
            if _v44:
                # v44 repintura unica da zona frontal (ver _v44)
                _d44 = min(_v44, 1.4)
                _ks44 = 0.7 + 0.3 * _d44
                _zone44 = _front * ss(1558.0, 1572.0, _sv[:, 1]) \
                    * (1.0 - ss(1636.0, 1650.0, _sv[:, 1])) \
                    * (1.0 - ss(68.0, 82.0, np.abs(_sv[:, 0])))
                _new44 = np.tile(np.array([0.985, 0.885, 0.845]),
                                 (len(_sv), 1))
                for _cx44, _rx44, _cy44, _ry44, _k44, _col44 in (
                        (40.0, 19.0, 1617.0, 9.5, 0.32,
                         [1.0, 0.58, 0.58]),
                        (10.5, 3.0, 1612.0, 10.0, 0.18,
                         [0.86, 0.66, 0.60]),
                        (0.0, 4.0, 1613.0, 3.0, 0.35,
                         [1.0, 0.88, 0.80]),
                        (5.5, 2.4, 1606.5, 2.0, 0.50,
                         [0.66, 0.40, 0.38]),
                        (0.0, 8.0, 1603.0, 2.0, 0.15,
                         [0.88, 0.68, 0.62]),
                        (0.0, 13.0, 1592.0, 3.2, 0.55,
                         [0.93, 0.50, 0.52]),
                        (0.0, 12.0, 1580.0, 4.2, 0.60,
                         [0.95, 0.55, 0.55]),
                        (0.0, 14.5, 1586.3, 2.0, 0.85,
                         [0.45, 0.16, 0.22]),
                        (0.0, 10.0, 1572.0, 3.0, 0.10,
                         [0.90, 0.72, 0.66])):
                    _f44 = np.exp(
                        -(((np.abs(_sv[:, 0]) - _cx44) / _rx44) ** 2
                          + ((_sv[:, 1] - _cy44) / _ry44) ** 2))
                    _m44 = np.clip(_k44 * _ks44 * _f44, 0.0, 0.85)
                    _new44 = _new44 * (1.0 - _m44[:, None]) \
                        + np.array(_col44) * _m44[:, None]
                _m44 = np.clip(_v44, 0.0, 1.0) * _zone44
                _sc[:, :3] = _sc[:, :3] * (1.0 - _m44[:, None]) \
                    + _new44 * _m44[:, None]
                print("REBUILD_V44 nose mouth blush repaint dose",
                      _v44)
            # v40 cap escalpo: pele sob a franja/topo escurece
            # p/ cor de cabelo, furo da franja fecha sem mover
            # franja (canal de mecha abria testa, teto v26).
            _cap40 = ss(1672.0 - 14.0 * _v41, 1692.0 - 10.0 * _v41, _sv[:, 1]) \
                * ss(20.0, 55.0, _sv[:, 2]) \
                * (1.0 - ss(48.0 + 10.0 * _v41, 68.0 + 10.0 * _v41, np.abs(_sv[:, 0])))
            _mix = np.clip(_v40 * _cap40, 0.0, 1.0)
            _sc[:, :3] = _sc[:, :3] * (1.0 - _mix[:, None]) \
                + np.array([0.04, 0.04, 0.08]) * _mix[:, None]
            write_acc(_sp["attributes"]["COLOR_0"],
                      np.clip(_sc, 0.0, 1.0).astype("f4"))
        # v15 olho: fenda fechada -> olho maior/visivel semicerrado
        # (escala em torno do centro de cada olho, cilio acompanha,
        # sobrancelha sobe; dose interpola, =0 reproduz base)
        for _pi, _sx, _sy, _dy in ((5, 1.0 - 0.075 * _v43 + 0.08 * _v46, 1.0 - 0.300 * _v43 + 0.16 * _v46, 0.36 * _v43),
                                   (6, 1.078 + 0.030 * _v17 + 0.035 * _v18 + 0.020 * _v19 + 0.025 * _v20 + 0.020 * _v21 + 0.025 * _v22 + 0.020 * _v23 + 0.015 * _v25 - 0.020 * _v26 - 0.025 * _v27 - 0.030 * _v28 - 0.065 * _v29 + 0.050 * _v30 - 0.020 * _v31 - 0.040 * _v32 + 0.020 * _v33 - 0.090 * _v34 - 0.040 * _v35 - 0.050 * _v36 + 0.030 * _v37 - 0.040 * _v38 + 0.040 * _v39 - 0.075 * _v43 + 0.10 * _v46,
                                    1.162 + 0.040 * _v17 + 0.045 * _v18 - 0.030 * _v19 - 0.020 * _v20 + 0.030 * _v21 + 0.050 * _v22 + 0.045 * _v23 + 0.020 * _v25 - 0.050 * _v26 - 0.060 * _v27 - 0.080 * _v28 - 0.075 * _v29 + 0.040 * _v30 - 0.030 * _v31 + 0.060 * _v32 + 0.050 * _v33 - 0.040 * _v34 + 0.030 * _v35 - 0.020 * _v36 + 0.030 * _v37 - 0.030 * _v38 + 0.050 * _v39 - 0.340 * _v43 + 0.20 * _v46, 0.36),
                                   (7, 1.078 + 0.030 * _v17 + 0.035 * _v18 + 0.020 * _v19 + 0.025 * _v20 + 0.020 * _v21 + 0.025 * _v22 + 0.020 * _v23 + 0.015 * _v25 - 0.020 * _v26 - 0.025 * _v27 - 0.030 * _v28 - 0.065 * _v29 + 0.050 * _v30 - 0.020 * _v31 - 0.040 * _v32 + 0.020 * _v33 - 0.090 * _v34 - 0.040 * _v35 - 0.050 * _v36 + 0.030 * _v37 - 0.040 * _v38 + 0.040 * _v39 - 0.075 * _v43 + 0.10 * _v46,
                                    1.108 + 0.030 * _v17 + 0.040 * _v18 - 0.020 * _v19 - 0.015 * _v20 + 0.030 * _v21 + 0.050 * _v22 + 0.040 * _v23 + 0.020 * _v25 - 0.040 * _v26 - 0.050 * _v27 - 0.070 * _v28 - 0.065 * _v29 + 0.035 * _v30 - 0.025 * _v31 + 0.050 * _v32 + 0.040 * _v33 - 0.030 * _v34 + 0.030 * _v35 - 0.020 * _v36 + 0.030 * _v37 - 0.030 * _v38 + 0.050 * _v39 - 0.300 * _v43 + 0.18 * _v46, 0.9 - 2.6 * _v43 + 1.2 * _v46),
                                   (8, 1.036, 1.0 + 0.28 * _v41, 1.8)):
            _ep = g["meshes"][HEAD]["primitives"][_pi]
            _ev = acc(_ep["attributes"]["POSITION"]).astype("f8") * 1000.0
            _xc = np.where(_ev[:, 0] >= 0.0, 37.2, -36.8)
            _ev[:, 0] = _xc + (_ev[:, 0] - _xc) * (1.0 + (_sx - 1.0) * _rb148)
            _ev[:, 1] = 1636.3 + (_ev[:, 1] - 1636.3) * (1.0 + (_sy - 1.0) * _rb148) + _dy * _rb148
            write_acc(_ep["attributes"]["POSITION"],
                      (_ev / 1000.0).astype("f4"))
        # v16 sobrancelha em arco calmo (pico no meio, dentro
        # desce leve) e cilio externo sobe: sem reta brava
        for _pi, _amp, _in, _out in ((8, 3.0 + 2.5 * _v17 + 2.0 * _v18 + 1.0 * _v19 - 1.0 * _v20 + 0.5 * _v21 + 1.0 * _v22 + 1.0 * _v23 + 0.5 * _v24 - 1.0 * _v25 - 1.5 * _v26 - 1.0 * _v27 - 1.2 * _v28 + 6.0 * _v29 - 3.0 * _v30 - 2.0 * _v31 + 2.0 * _v32 + 2.0 * _v33 + 1.0 * _v34 - 2.0 * _v35 - 3.0 * _v36 - 2.0 * _v37 - 2.0 * _v38 + 2.0 * _v39, -1.5 + 1.2 * _v17 + 1.5 * _v18 + 2.5 * _v19 + 4.5 * _v20 + 3.0 * _v21 + 2.0 * _v22 + 3.0 * _v23 + 2.5 * _v24 + 9.0 * _v25 + 6.0 * _v26 + 5.0 * _v27 + 6.0 * _v28 - 22.0 * _v29 + 4.0 * _v30 - 12.0 * _v31 - 14.0 * _v32 - 4.0 * _v33 + 8.0 * _v34 - 6.0 * _v35 + 7.0 * _v36 - 4.0 * _v37 + 2.0 * _v38 - 6.0 * _v39, -7.0 * _v26 - 4.0 * _v27 - 5.0 * _v28 + 12.0 * _v29 - 4.0 * _v30 + 8.0 * _v31 + 6.0 * _v32 + 2.0 * _v33 - 4.0 * _v34 + 4.0 * _v35 - 6.0 * _v36 + 3.0 * _v37 - 3.0 * _v38 + 4.0 * _v39),
                               (7, 1.2 + 1.8 * _v17 + 1.5 * _v18 + 0.8 * _v19 + 0.5 * _v20 + 0.5 * _v21 + 0.8 * _v25, 1.0 * _v19 + 1.5 * _v20 + 1.0 * _v21 + 1.0 * _v25, 0.0)):
            _ep = g["meshes"][HEAD]["primitives"][_pi]
            _ev = acc(_ep["attributes"]["POSITION"]).astype("f8") * 1000.0
            _ev[:, 1] += _rb148 * (
                _amp * np.exp(-((np.abs(_ev[:, 0]) - 37.0) / 20.0) ** 2)
                + _in * np.exp(-(_ev[:, 0] / 18.0) ** 2)
                + _out * np.exp(-((np.abs(_ev[:, 0]) - 58.0) / 16.0) ** 2))
            write_acc(_ep["attributes"]["POSITION"],
                      (_ev / 1000.0).astype("f4"))

        # v43 repintura amendoa nas coordenadas finais do olho:
        # iris larga/baixa cortada em cima pela faixa de cilio
        # pintada e embaixo pela linha da palpebra inferior,
        # cantos quentes sem branco, catchlight pequeno.
        if _v43:
            _ep43 = g["meshes"][HEAD]["primitives"][6]
            _ev43 = acc(_ep43["attributes"]["POSITION"]).astype("f8") * 1000.0
            _ec43 = acc(_ep43["attributes"]["COLOR_0"]).astype("f8").copy()
            _xc43 = np.where(_ev43[:, 0] >= 0.0, 37.2, -36.8)
            _dx43 = _ev43[:, 0] - _xc43
            _dy43 = _ev43[:, 1] - 1636.6
            _ri43 = np.sqrt((_dx43 / 9.6) ** 2 + (_dy43 / 5.9) ** 2)
            _rp43 = np.sqrt((_dx43 / 3.6) ** 2 + (_dy43 / 3.2) ** 2)
            _scl43 = np.tile(np.array([0.94, 0.86, 0.83]), (len(_ev43), 1))
            _cor43 = ss(8.0, 20.0, np.abs(_dx43))
            _scl43 = _scl43 * (1.0 - 0.55 * _cor43[:, None]) \
                + np.array([0.84, 0.62, 0.58]) * (0.55 * _cor43[:, None])
            _ty43 = np.clip((_dy43 + 5.9) / 11.8, 0.0, 1.0)
            _iris43 = np.tile(np.array([0.42, 0.20, 0.10]), (len(_ev43), 1))
            _low43 = np.clip(1.0 - _ty43 / 0.55, 0.0, 1.0) ** 1.2
            _iris43 = _iris43 * (1.0 - _low43[:, None]) \
                + np.array([0.86, 0.55, 0.27]) * _low43[:, None]
            _top43 = np.clip((_ty43 - 0.45) / 0.55, 0.0, 1.0)
            _iris43 = _iris43 * (1.0 - _top43[:, None]) \
                + np.array([0.10, 0.04, 0.03]) * _top43[:, None]
            _lim43 = ss(0.74, 0.95, _ri43) * (1.0 - ss(1.0, 1.08, _ri43))
            _iris43 = _iris43 * (1.0 - 0.85 * _lim43[:, None]) \
                + np.array([0.08, 0.03, 0.025]) * (0.85 * _lim43[:, None])
            _pm43 = 1.0 - ss(0.68, 1.02, _rp43)
            _iris43 = _iris43 * (1.0 - 0.94 * _pm43[:, None]) \
                + np.array([0.04, 0.018, 0.016]) * (0.94 * _pm43[:, None])
            _im43 = 1.0 - ss(0.95, 1.06, _ri43)
            _rgb43 = _scl43 * (1.0 - _im43[:, None]) + _iris43 * _im43[:, None]
            # faixa de cilio superior cobrindo topo da iris
            _band43 = ss(2.6, 4.6, _dy43) * (1.0 - ss(16.0, 23.0, np.abs(_dx43)))
            _rgb43 = _rgb43 * (1.0 - 0.92 * _band43[:, None]) \
                + np.array([0.05, 0.025, 0.03]) * (0.92 * _band43[:, None])
            # linha palpebra inferior fina
            _lowline43 = np.exp(-((_dy43 + 5.4) / 1.1) ** 2) \
                * (1.0 - ss(13.0, 20.0, np.abs(_dx43)))
            _rgb43 = _rgb43 * (1.0 - 0.55 * _lowline43[:, None]) \
                + np.array([0.45, 0.25, 0.22]) * (0.55 * _lowline43[:, None])
            _h43 = np.exp(-(((_dx43 + 3.0) / 1.8) ** 2 + ((_dy43 - 1.6) / 1.3) ** 2))
            _rgb43 = _rgb43 * (1.0 - 0.9 * _h43[:, None]) \
                + np.array([1.0, 0.99, 0.97]) * (0.9 * _h43[:, None])
            _front43 = ss(92.0, 105.0, _ev43[:, 2]) * min(_v43, 1.0)
            _ec43[:, :3] = _ec43[:, :3] * (1.0 - _front43[:, None]) \
                + _rgb43 * _front43[:, None]
            write_acc(_ep43["attributes"]["COLOR_0"],
                      np.clip(_ec43, 0.0, 1.0).astype("f4"))
            print("REBUILD_V43 almond eye repaint dose", _v43)
        print("REBUILD_ZERO face hair color dose", _rb148)
    print("FACE_ZERO verts", len(_V148), "tris", len(_I148),
          "prims", len(_keep148), "w", _w148, "z", _z148,
          "morph", _dose148,
          "bbox_mm", np.round(_V148.min(0), 0), np.round(_V148.max(0), 0))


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



