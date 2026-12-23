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

# Proporcao 3 (2026-12-22 noite, residual pos-c1e160d: parede
# olho-boca longa, boca-queixo longo, planura frontal). Remap
# vertical da fonte ancorado na linha do olho (1,645): comprime
# tercos medio/inferior subindo boca/nariz/blush/cavidade/dente/
# lingua/canal juntos (centros abaixo somam _p3_dy; buraco da
# pele ja cortado sobe com a pele). HF_PROP3=0 (+HF_LOCKWAVE=0)
# reproduz c1e160d byte-identico.
_p3 = E("PROP3", 0.25) # rosto-maca2 t2 anti-quadrado; 1.45 = rosto-prop3
def _p3_dy(y):
    if not _p3:
        return 0.0
    _d = np.clip((1.645 - np.asarray(y, dtype=np.float64)) / 0.008, -30.0, 30.0)
    return _p3 * E("PROP3_K", 0.13) * 0.008 * np.log1p(np.exp(_d))

# Focinho vertical (2026-12-22 noite, residual pos-c58a305: rampa
# longa diagonal nariz->boca->queixo no perfil, parede olho-boca
# plana/palida, boca oval rosa, cantos da mandibula no 3/4).
# Medido na fonte c58a305: boca y1,597, ponta do nariz y1,635
# (38mm), queixo frontal y1,580 z124; largura z>90mm cai
# 158 (y1,62) -> 129 (y1,60) -> 100 (y1,59) -> 73 (y1,585):
# taper brusco = triangulo/canto quadrado. Rota: remap vertical
# na fonte (boca/queixo sobem p/ o nariz, rampa encurta; centros
# de boca/blush/nariz/morphs/legado/canal somam _f7_dy), massa
# lateral baixa p/ fora (silhueta redonda, sem afunilar), domo da
# maca + vale central olho-boca preenchido com cor quente/sombra.
# HF_FACE7=0 + HF_LIP_FORM2=0 + HF_MOUTH_LIP_DESAT=0,50 +
# HF_MOUTH_LIP_DEEP=0,62 = c58a305 byte-identico.
_f7 = E("FACE7", 1.0) # default rosto-focinho; 0 = anterior
_F7_KY = [1.515, 1.545, 1.565, 1.580, 1.590, 1.600, 1.610, 1.620, 1.632, 1.645]
_F7_KD = [0.0025, 0.0055, 0.0068, 0.0065, 0.0055, 0.0045, 0.0030, 0.0015, 0.0004, 0.0]
def _f7_dy(y):
    if not _f7:
        return 0.0
    # FACE7_DY 1,15 = v7 rampa curta; 1,0 = v6
    return _f7 * E("FACE7_DY", 0.2) * np.interp(
        np.asarray(y, dtype=np.float64), _F7_KY, _F7_KD)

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
_ccol = E("CHEEK_COLOR", 0.95) # rosto-maca: menos parede rosa; 1.25 = anterior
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
_cgeo = E("CHEEK_GEO", 1.3) # rosto-maca: maca/oco mais; 0.9 = anterior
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
    _pp[:, 2] += _f3 * E("FACE3_APPLE_Z", 0.008) * _apple # rosto-maca; 0.005 = anterior
    _muz = _g(0.048, 0.016, _ax) * _g(1.598, 0.014, _pp[:, 1]) * _fr
    _pp[:, 2] -= _f3 * E("FACE3_MUZZLE_Z", 0.0052) * _muz # rosto-maca; 0.0035 = anterior
    _col = _g(0.0, 0.011, _pp[:, 0]) * _g(1.602, 0.012, _pp[:, 1]) * _fr
    _pp[:, 2] += _f3 * E("FACE3_COL_Z", 0.0009) * _col # rosto-maca focinho; 0.0020 = anterior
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
    _pp[:, 2] += _f3 * E("FACE3_JAW_Z", 0.0026) * _jaw # rosto-maca; 0.0015 = anterior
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

if _p3:
    _pp = pos_arr.astype(np.float64)
    _mask = ss(-0.010, 0.045, _pp[:, 2]) \
        * (0.15 + 0.85 * ss(1.540, 1.570, _pp[:, 1]))
    _dy = _p3_dy(_pp[:, 1]) * _mask
    _pp[:, 1] += _dy
    # queixo/mandibula avancam leve: perfil curto sem focinho novo
    _chin = np.exp(-0.5 * (_pp[:, 0] / 0.030) ** 2) \
        * np.exp(-0.5 * ((_pp[:, 1] - 1.575) / 0.018) ** 2) \
        * ss(0.070, 0.110, _pp[:, 2])
    _pp[:, 2] += _p3 * E("PROP3_CHIN_Z", 0.0042) * _chin # rosto-maca queixo perfil; 0.0025 = anterior
    pos_arr = _pp.astype(np.float32)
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
        _nb = 0.5 * min(_p3, 1.0)
        _nn = _nn0 * (1.0 - (_nb * _mask)[:, None]) + _gn * (_nb * _mask)[:, None]
        _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
        new_nrm = list(_nn)
    print("PROP3", _p3, "dy_boca_mm", float(_p3_dy(1.586) * 1000),
          "dy_queixo_mm", float(_p3_dy(1.560) * 1000))

# Rosto-maca (2026-12-22 noite, residual pos-aa32da5: parede
# olho-boca, focinho, placa rosa, pilares, queixo pequeno no
# perfil). Bloco pos-PROP3 em coordenadas finais: domo da maca,
# oco sob a maca, afunilar lateral p/ queixo redondo, queixo
# avanca/desce leve, filtro recua (focinho), cor quente da maca
# + sombra sob/lateral em COLOR_0, normal geometrica misturada.
# Boca/blush conformam depois via skin_z_at. HF_FACE4=0 + envs
# antigos reproduz aa32da5 byte-identico.
_f4 = E("FACE4", 0.55) # default rosto-maca (1.0 queixo triangular, rejeitada); 0 = anterior
if _f4:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0]); _sg = np.sign(_pp[:, 0])
    _fr = ss(0.055, 0.100, _pp[:, 2])
    def _g4(cx, sx, cy, sy):
        return np.exp(-0.5 * ((_ax - cx) / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    def _c4(sx, cy, sy):
        return np.exp(-0.5 * (_pp[:, 0] / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    _apple4 = _g4(0.042, 0.020, 1.627, 0.018) * _fr
    _hollow4 = _g4(0.048, 0.018, 1.602, 0.014) * _fr
    _jaw4 = _g4(0.058, 0.016, 1.590, 0.020) * ss(0.020, 0.060, _pp[:, 2])
    _chin4 = _c4(0.022, 1.580, 0.014) * _fr
    _phil4 = _c4(0.016, 1.612, 0.011) * _fr
    _pp[:, 2] += _f4 * (0.0040 * _apple4 - 0.0030 * _hollow4
                        + 0.0030 * _chin4 - 0.0025 * _phil4)
    _pp[:, 0] += _sg * _f4 * (0.0025 * _apple4 - 0.0035 * _jaw4)
    _pp[:, 1] -= _f4 * 0.0015 * _chin4
    pos_arr = _pp.astype(np.float32)
    _col_arr = np.asarray(new_col, dtype=np.float64)
    _warm = np.clip(_apple4, 0.0, 1.0) * _f4
    _tgt = _col_arr * (1.0 - 0.10 * _warm[:, None]) \
        + np.array([0.99, 0.76, 0.70])[None, :] * (0.10 * _warm[:, None])
    _sh4 = np.clip(0.14 * _hollow4 + 0.10 * _jaw4, 0.0, 0.25) * _f4
    _tgt = np.clip(_tgt * (1.0 - _sh4[:, None] * np.array([0.85, 1.12, 1.18])[None, :]), 0.0, 1.05)
    _m4 = (_fr * np.where(_col_arr.mean(axis=1) < 0.35, 0.0, 1.0))[:, None]
    new_col = list(_col_arr * (1.0 - _m4) + _tgt * _m4)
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
        _mask4 = np.clip(_apple4 + _hollow4 + _jaw4 + _chin4 + _phil4, 0.0, 1.0)
        _nb4 = 0.5 * min(_f4, 1.0)
        _nn = _nn0 * (1.0 - (_nb4 * _mask4)[:, None]) + _gn * (_nb4 * _mask4)[:, None]
        _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
        new_nrm = list(_nn)
    print("FACE4", _f4, "apple_max", float(_apple4.max()))

# Perfil/maca 2 (2026-12-22 noite, residual pos-0e7878c: focinho
# saliente + queixo pequeno/recuado no perfil, parede plana
# olho-boca no frontal, cantos quadrados da mandibula). Bloco
# pos-FACE4 em coordenadas finais: domo largo/baixo da maca
# (gradiente na parede), filtro+focinho lateral recuam, queixo
# avanca/desce com massa larga, massa baixa da bochecha enche
# acima do canto e o canto sobe/entrar leve (arco, nao triangulo).
# Boca/blush/olho conformam depois via skin_z_at. Contato intacto.
# HF_FACE5=0 = anterior byte-identico.
_f5 = E("FACE5", 1.2) # default rosto-perfil2; 0 = anterior
if _f5:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0]); _sg = np.sign(_pp[:, 0])
    _fr = ss(0.055, 0.100, _pp[:, 2])
    def _g5(cx, sx, cy, sy):
        return np.exp(-0.5 * ((_ax - cx) / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    def _c5(sx, cy, sy):
        return np.exp(-0.5 * (_pp[:, 0] / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    _apple5 = _g5(0.046, 0.026, 1.620, 0.027) * _fr
    _phil5 = _c5(0.020, 1.608, 0.013) * _fr
    _muz5 = _g5(0.034, 0.018, 1.600, 0.014) * _fr
    _chin5 = _c5(0.026, 1.578, 0.016) * _fr
    _low5 = _g5(0.056, 0.020, 1.592, 0.022) * ss(0.020, 0.060, _pp[:, 2])
    _cor5 = _g5(0.066, 0.012, 1.580, 0.012) * ss(0.020, 0.060, _pp[:, 2])
    _slope5 = _c5(0.045, 1.614, 0.016) * _fr
    _pp[:, 2] += _f5 * (E("FACE5_APPLE_Z", 0.0045) * _apple5
                        - E("FACE5_SLOPE_Z", 0.003) * _slope5
                        - E("FACE5_PHIL_Z", 0.006) * _phil5
                        - E("FACE5_MUZ_Z", 0.0030) * _muz5
                        + E("FACE5_CHIN_Z", 0.007) * _chin5
                        + 0.0020 * _low5)
    _pp[:, 0] += _sg * _f5 * (0.0020 * _apple5 + 0.0025 * _low5
                              - 0.0020 * _cor5)
    _pp[:, 1] += _f5 * (-E("FACE5_CHIN_DY", 0.0020) * _chin5
                        + 0.0020 * _cor5)
    pos_arr = _pp.astype(np.float32)
    _col_arr = np.asarray(new_col, dtype=np.float64)
    _warm5 = np.clip(_apple5, 0.0, 1.0) * min(_f5, 1.0)
    _tgt5 = _col_arr * (1.0 - 0.08 * _warm5[:, None]) \
        + np.array([0.99, 0.78, 0.72])[None, :] * (0.08 * _warm5[:, None])
    _sh5 = np.clip(0.10 * _muz5 + 0.08 * _cor5, 0.0, 0.20) * min(_f5, 1.0)
    _tgt5 = np.clip(_tgt5 * (1.0 - _sh5[:, None] * np.array([0.85, 1.12, 1.18])[None, :]), 0.0, 1.05)
    _m5 = (_fr * np.where(_col_arr.mean(axis=1) < 0.35, 0.0, 1.0))[:, None]
    new_col = list(_col_arr * (1.0 - _m5) + _tgt5 * _m5)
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
        _mask5 = np.clip(_apple5 + _phil5 + _muz5 + _chin5 + _low5 + _cor5, 0.0, 1.0)
        _nb5 = 0.5 * min(_f5, 1.0)
        _nn = _nn0 * (1.0 - (_nb5 * _mask5)[:, None]) + _gn * (_nb5 * _mask5)[:, None]
        _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
        new_nrm = list(_nn)
    print("FACE5", _f5, "apple_max", float(_apple5.max()),
          "chin_max", float(_chin5.max()))

# Topologia perfil/queixo (2026-12-22 noite, residual pos-f4d3f3a:
# focinho/rampa, queixo prateleira z135 > boca z120, parede plana).
# Remap da curva de perfil na fonte (nao dose gaussiana): nos de
# dz(y) na faixa central frontal -- rampa sob o nariz recua, filtro
# curto, massa do labio inferior, queixo recua/alarga/desce em arco
# (reverte projecao do FACE5_CHIN_Z), massa lateral baixa p/ fora
# (silhueta redonda, sem afunilar). Boca conforma via skin_z_at.
# HF_FACE6=0 + boca antiga = anterior byte-identico.
_f6 = E("FACE6", 1.2) # default rosto-topo v6; 0 = anterior
if _f6:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0]); _sg = np.sign(_pp[:, 0])
    _fr = ss(0.055, 0.100, _pp[:, 2])
    _wc = np.exp(-0.5 * (_pp[:, 0] / E("FACE6_SX", 0.032)) ** 2) * _fr
    _ky = np.array([1.545, 1.560, 1.572, 1.582, 1.590, 1.597, 1.605,
                    1.613, 1.622, 1.632, 1.645])
    _kz = np.array([-0.001, -0.003, -0.007, -0.006, -0.002, 0.0025,
                    -0.001, -0.0045, -0.003, -0.001, 0.0]) \
        * E("FACE6_KZ", 1.5)
    _dz6 = np.interp(_pp[:, 1], _ky, _kz)
    _pp[:, 2] += _f6 * _wc * _dz6
    _chin6 = np.exp(-0.5 * (_pp[:, 0] / 0.030) ** 2) \
        * np.exp(-0.5 * ((_pp[:, 1] - 1.578) / 0.013) ** 2) * _fr
    _pp[:, 0] += _sg * _f6 * E("FACE6_CHIN_X", 0.005) * _chin6 \
        * np.clip(_ax / 0.030, 0.0, 1.0)
    _pp[:, 1] -= _f6 * E("FACE6_CHIN_DY", 0.0015) * _chin6
    _jaw6 = np.exp(-0.5 * ((_ax - 0.058) / 0.018) ** 2) \
        * np.exp(-0.5 * ((_pp[:, 1] - 1.600) / 0.020) ** 2) \
        * ss(0.020, 0.060, _pp[:, 2])
    _pp[:, 0] += _sg * _f6 * E("FACE6_JAW_X", 0.0) * _jaw6
    _pp[:, 2] += _f6 * 0.0015 * _jaw6
    pos_arr = _pp.astype(np.float32)
    _col6 = E("FACE6_COL", 0.6)
    if _col6:
        _ca = np.asarray(new_col, dtype=np.float64)
        _ap6 = np.exp(-0.5 * ((_ax - 0.044) / 0.022) ** 2) \
            * np.exp(-0.5 * ((_pp[:, 1] - 1.622) / 0.020) ** 2) * _fr
        _un6 = np.exp(-0.5 * ((_ax - 0.050) / 0.020) ** 2) \
            * np.exp(-0.5 * ((_pp[:, 1] - 1.600) / 0.014) ** 2) * _fr
        _w6 = np.clip(_ap6, 0.0, 1.0) * min(_f6, 1.0) * _col6
        _t6 = _ca * (1.0 - 0.14 * _w6[:, None]) \
            + np.array([0.99, 0.74, 0.68])[None, :] * (0.14 * _w6[:, None])
        _s6 = np.clip(0.16 * _un6 + 0.08 * _jaw6, 0.0, 0.28) * min(_f6, 1.0) * _col6
        _t6 = np.clip(_t6 * (1.0 - _s6[:, None] * np.array([0.85, 1.12, 1.18])[None, :]), 0.0, 1.05)
        _m6 = (_fr * np.where(_ca.mean(axis=1) < 0.35, 0.0, 1.0))[:, None]
        new_col = list(_ca * (1.0 - _m6) + _t6 * _m6)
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
        _mask6 = np.clip(_wc * np.clip(np.abs(_dz6) / 0.004, 0.0, 1.0)
                         + _chin6 + _jaw6, 0.0, 1.0)
        _nb6 = 0.55 * min(_f6, 1.0)
        _nn = _nn0 * (1.0 - (_nb6 * _mask6)[:, None]) + _gn * (_nb6 * _mask6)[:, None]
        _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
        new_nrm = list(_nn)
    print("FACE6", _f6, "dz_min_mm", float(_dz6.min() * 1000))

# Bloco FACE7 pos-FACE6 em coordenadas finais (ver _f7_dy no topo):
# remap vertical + massa lateral/maca/parede + cor/normal. Boca,
# blush e nariz conformam depois (skin_z_at + centros com _f7_dy).
if _f7:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0]); _sg = np.sign(_pp[:, 0])
    _fr = ss(0.055, 0.100, _pp[:, 2])
    def _g7(cx, sx, cy, sy):
        return np.exp(-0.5 * ((_ax - cx) / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    def _c7(sx, cy, sy):
        return np.exp(-0.5 * (_pp[:, 0] / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    _apple7 = _g7(0.044, 0.024, 1.618, 0.022) * _fr
    _wall7 = _c7(0.030, 1.612, 0.014) * _fr
    _jaw7 = _g7(0.060, 0.020, 1.592, 0.024) * ss(0.020, 0.060, _pp[:, 2])
    _chin7 = _c7(0.026, 1.578, 0.015) * _fr
    _pp[:, 1] += _f7_dy(_pp[:, 1]) * ss(-0.010, 0.045, _pp[:, 2]) \
        * (0.30 + 0.70 * ss(1.515, 1.555, _pp[:, 1]))
    _pp[:, 2] += _f7 * (E("FACE7_APPLE_Z", 0.0035) * _apple7
                        + E("FACE7_WALL_Z", 0.0025) * _wall7
                        + 0.0020 * _jaw7 + 0.0010 * _chin7)
    _pp[:, 0] += _sg * _f7 * (E("FACE7_JAW_X", 0.0) * _jaw7 # v7: 0,0045 prateleira hamster
                              + 0.0020 * _apple7
                              + E("FACE7_CHIN_X", 0.001) * _chin7
                              * np.clip(_ax / 0.026, 0.0, 1.0))
    pos_arr = _pp.astype(np.float32)
    _col7 = E("FACE7_COL", 1.0) # rosto-maca2 t2; 1.3 = v7
    if _col7:
        _ca = np.asarray(new_col, dtype=np.float64)
        _un7 = _g7(0.050, 0.022, 1.598, 0.015) * _fr
        _w7 = np.clip(_apple7 + 0.6 * _wall7, 0.0, 1.0) * min(_f7, 1.0) * _col7
        _t7 = _ca * (1.0 - 0.13 * _w7[:, None]) \
            + np.array([0.99, 0.75, 0.69])[None, :] * (0.13 * _w7[:, None])
        _s7 = np.clip(0.15 * _un7 + 0.07 * _jaw7, 0.0, 0.26) * min(_f7, 1.0) * _col7
        _t7 = np.clip(_t7 * (1.0 - _s7[:, None] * np.array([0.85, 1.12, 1.18])[None, :]), 0.0, 1.05)
        _m7 = (_fr * np.where(_ca.mean(axis=1) < 0.35, 0.0, 1.0))[:, None]
        new_col = list(_ca * (1.0 - _m7) + _t7 * _m7)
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
        _mask7 = np.clip(_apple7 + _wall7 + _jaw7 + _chin7, 0.0, 1.0)
        _nb7 = 0.55 * min(_f7, 1.0)
        _nn = _nn0 * (1.0 - (_nb7 * _mask7)[:, None]) + _gn * (_nb7 * _mask7)[:, None]
        _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
        new_nrm = list(_nn)
    print("FACE7", _f7, "dy_boca_mm", float(_f7_dy(1.597) * 1000),
          "dy_queixo_mm", float(_f7_dy(1.580) * 1000))

# Topologia da maca (2026-12-22 noite, residual pos-108e328:
# parede olho-boca plana/palida, prateleira lateral da boca,
# canto quadrado). Plano frontal uniforme nao quebra com domo
# simetrico: fluxo diagonal -- domo da maca alto/lateral, vale
# nasolabial recuado da asa do nariz ao canto da boca, massa
# baixa da bochecha p/ fora/frente (arco ate a mandibula, sem
# afunilar), prateleira lateral da boca recua. Cor: maca quente,
# vale sombreado. HF_FACE8=0 + boca antiga (SX 0,66/GRAD 0,74/
# DESAT 0,65/DEEP 0,45/LINE 2,2/LOOP0_SKIN 1/TUCK 0) = 108e328.
_f8 = E("FACE8", 1.2) # rosto-maca2 v6; 0 = anterior
if _f8:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0]); _sg = np.sign(_pp[:, 0])
    _fr = ss(0.055, 0.100, _pp[:, 2])
    def _g8(cx, sx, cy, sy):
        return np.exp(-0.5 * ((_ax - cx) / sx) ** 2) * np.exp(-0.5 * ((_pp[:, 1] - cy) / sy) ** 2)
    # vale nasolabial: distancia ao segmento (0.019,1.622)-(0.031,1.600)
    _vx, _vy = 0.012, -0.022
    _t8 = np.clip(((_ax - 0.019) * _vx + (_pp[:, 1] - 1.622) * _vy)
                  / (_vx * _vx + _vy * _vy), 0.0, 1.0)
    _dx8 = _ax - (0.019 + _t8 * _vx); _dy8 = _pp[:, 1] - (1.622 + _t8 * _vy)
    _naso8 = np.exp(-0.5 * (_dx8 ** 2 + _dy8 ** 2) / 0.0075 ** 2) * _fr
    _apple8 = _g8(0.047, 0.020, 1.624, 0.018) * _fr
    _low8 = _g8(0.058, 0.018, 1.598, 0.020) * ss(0.020, 0.060, _pp[:, 2])
    _shelf8 = _g8(0.034, 0.010, 1.601, 0.009) * _fr
    _under8 = _g8(0.036, 0.020, 1.638, 0.008) * _fr
    _pp[:, 2] += _f8 * (E("FACE8_APPLE_Z", 0.005) * _apple8
                        - E("FACE8_NASO_Z", 0.003) * _naso8
                        + E("FACE8_LOW_Z", 0.001) * _low8
                        - E("FACE8_SHELF_Z", 0.0018) * _shelf8
                        - E("FACE8_UNDER_Z", 0.0012) * _under8)
    _pp[:, 0] += _sg * _f8 * (E("FACE8_LOW_X", 0.0) * _low8
                              + 0.0015 * _apple8)
    pos_arr = _pp.astype(np.float32)
    _col8 = E("FACE8_COL", 0.8)
    if _col8:
        _ca = np.asarray(new_col, dtype=np.float64)
        _w8 = np.clip(_apple8, 0.0, 1.0) * min(_f8, 1.0) * _col8
        _t8c = _ca * (1.0 - 0.15 * _w8[:, None]) \
            + np.array([0.99, 0.73, 0.67])[None, :] * (0.15 * _w8[:, None])
        _s8 = np.clip(0.20 * _naso8 + 0.10 * _under8 + 0.08 * _shelf8,
                      0.0, 0.30) * min(_f8, 1.0) * _col8
        _t8c = np.clip(_t8c * (1.0 - _s8[:, None] * np.array([0.85, 1.12, 1.18])[None, :]), 0.0, 1.05)
        _m8 = (_fr * np.where(_ca.mean(axis=1) < 0.35, 0.0, 1.0))[:, None]
        new_col = list(_ca * (1.0 - _m8) + _t8c * _m8)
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
        _mask8 = np.clip(_apple8 + _naso8 + _low8 + _shelf8 + _under8, 0.0, 1.0)
        _nb8 = 0.6 * min(_f8, 1.0)
        _nn = _nn0 * (1.0 - (_nb8 * _mask8)[:, None]) + _gn * (_nb8 * _mask8)[:, None]
        _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
        new_nrm = list(_nn)
    print("FACE8", _f8, "apple_max", float(_apple8.max()),
          "naso_max", float(_naso8.max()))

# Silhueta anti-quadrada dose 1 (2026-12-22 noite, Lucas: rosto
# cada vez mais quadrado). Causa medida vs facelab r4 (relatorio
# scratch/facelab-r4-silhueta-2026-12-22): largura maxima nossa
# na mandibula baixa (t=0,175, plato mandibula 0,87-0,91), dele
# na maca/olho (t=0,375, plato 0,66); testa nossa plato 0,90.
# Correcao em duas doses de ~50%: recuar so a borda lateral
# (|x|>45mm, z baixo) nas faixas baixas, maximo sobe pra maca
# (+1,5mm/lado no olho), testa/topo afunilam, massa redistribui
# p/ cima (domo da maca) e banda escura da bolsa clareia. Sem
# comprimir altura, sem mexer boca/olho. HF_FACE9=0 = 4b9d0a8.
_f9 = E("FACE9", 1.0)
if _f9:
    _pp = pos_arr.astype(np.float64)
    _ax = np.abs(_pp[:, 0]); _sg = np.sign(_pp[:, 0])
    _ky9 = [1.560, 1.575, 1.585, 1.595, 1.605, 1.615, 1.625,
            1.635, 1.645, 1.660, 1.680, 1.700, 1.720, 1.745, 1.772]
    _kd9 = [0.000, 0.002, 0.005, 0.009, 0.010, 0.008, 0.004,
            0.000, -0.0015, 0.002, 0.0035, 0.0045, 0.006,
            0.007, 0.004]
    # Dose 2 (2026-12-22): escala pura 1,6 deu plato mandibula
    # 0,776 sem esvaziar bochecha, mas testa so 0,873 (alvo
    # <=0,86) e 2,0 cria degrau t.28->.33. Curva extra: mandibula
    # nivel 1,6 suave, testa/topo mais fortes, maca sai 1mm.
    # HF_FACE9_DOSE2=0 + FACE9=1 reproduz dose 1 (d251832).
    _d2 = E("FACE9_DOSE2", 1.0)
    if _d2:
        _kd9b = [0.000, 0.0015, 0.0035, 0.0055, 0.006, 0.005,
                 0.0025, 0.000, -0.001, 0.004, 0.006, 0.0075,
                 0.0085, 0.0085, 0.005]
        _kd9 = [a + _d2 * b for a, b in zip(_kd9, _kd9b)]
    _in9 = np.interp(_pp[:, 1], _ky9, _kd9)
    _wx9 = ss(0.030, 0.055, _ax)
    _wz9 = 1.0 - 0.75 * ss(0.095, 0.130, _pp[:, 2])
    _pp[:, 0] -= _sg * _f9 * _in9 * _wx9 * _wz9
    _fr9 = ss(0.055, 0.100, _pp[:, 2])
    _apple9 = np.exp(-0.5 * ((_ax - 0.046) / 0.020) ** 2) \
        * np.exp(-0.5 * ((_pp[:, 1] - 1.632) / 0.018) ** 2) * _fr9
    _pp[:, 2] += _f9 * E("FACE9_APPLE_Z", 0.003) * _apple9
    pos_arr = _pp.astype(np.float32)
    _col9 = E("FACE9_COL", 1.0)
    if _col9:
        _ca = np.asarray(new_col, dtype=np.float64)
        _band9 = np.exp(-0.5 * ((_ax - 0.055) / 0.022) ** 2) \
            * np.exp(-0.5 * ((_pp[:, 1] - 1.600) / 0.020) ** 2) * _fr9
        _w9 = np.clip(_band9, 0.0, 1.0) * min(_f9, 1.0) * _col9
        _t9 = _ca * (1.0 - 0.22 * _w9[:, None]) \
            + np.array([0.99, 0.82, 0.76])[None, :] * (0.22 * _w9[:, None])
        _m9 = (_fr9 * np.where(_ca.mean(axis=1) < 0.35, 0.0, 1.0))[:, None]
        new_col = list(_ca * (1.0 - _m9) + _t9 * _m9)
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
        _mask9 = np.clip(_wx9 * ss(1.560, 1.590, _pp[:, 1])
                         * (1.0 - ss(1.730, 1.770, _pp[:, 1]))
                         + _apple9, 0.0, 1.0)
        _nb9 = 0.6 * min(_f9, 1.0)
        _nn = _nn0 * (1.0 - (_nb9 * _mask9)[:, None]) + _gn * (_nb9 * _mask9)[:, None]
        _nn = _nn / np.maximum(np.linalg.norm(_nn, axis=1, keepdims=True), 1e-9)
        new_nrm = list(_nn)
    print("FACE9", _f9, "in_max_mm", float(_in9.max() * 1000))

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
EYE_SY = E("EYE_SY", 0.72)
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
    ry = E("IRIS_RY", 0.0108)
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
    _ck_cy = E("CHEEK_MORPH_CY", 1.615) + _p3_dy(1.615) + _f7_dy(1.621)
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
        vp[:, 1] += E("NOSE_DY", -0.005) + _p3_dy(1.631) + _f7_dy(1.627)
        if E("NOSE3", 1.0):
            # ponte: linha do nariz estica p/ cima a partir da ponta
            _ny = 1.631 + E("NOSE_DY", -0.005) + _p3_dy(1.631) + _f7_dy(1.627)
            vp[:, 1] = _ny + (vp[:, 1] - _ny) * E("NOSE3_SY", 1.35)
            vp[:, 0] *= E("NOSE3_SX", 1.2)
        nz = skin_z_at(vp[:, :2])
        vp[:, 2] = nz + (E("NOSE_TIP_ZOFF", 0.0006) if nm == "rosto.face_nose_tip" else E("NOSE_ZOFF", 0.0008))
        write_acc(p["attributes"]["POSITION"], vp.astype("f4"))
        _transfer_skin_weights(p, vp)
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
            _cx = _sd * E("BLUSH_CX", 0.042) # rosto-maca; 0.037 = anterior
            _cy = E("BLUSH_CY", 1.624) + _p3_dy(1.618) + _f7_dy(1.629) # rosto-maca sobre a maca; 1.618 = anterior
            _rx = E("BLUSH_RX", 0.025) # rosto-maca disco menor; 0.034 = anterior
            _ry = E("BLUSH_RY", 0.017) # rosto-maca; 0.024 = anterior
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
                [0.98, E("BLUSH_TINT_G", 0.60), 0.55, 1.0])
            if "COLOR_0" in p["attributes"]:
                _bc = acc(p["attributes"]["COLOR_0"]).astype(np.float64)
                if _bc.shape[1] == 4:
                    _dx = (vp[:, 0] - _cx) / _rx
                    _dy = (vp[:, 1] - _cy) / _ry
                    _r2 = np.clip(_dx * _dx + _dy * _dy, 0.0, 1.0)
                    _fall = (1.0 - _r2) ** E("BLUSH_FALLOFF", 2.3) # rosto-maca; 3.2 = anterior
                    _bc[:, :3] = 1.0
                    # cena neutra sombreada: alpha 0,22/falloff 3,2 (disco lia redondo)
                    _bc[:, 3] = E("BLUSH_ALPHA_MAX", 0.20) * _fall # rosto-maca: maca concentrada; 0.16 = anterior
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
            _dy = (vp[:, 1] - (1.608 + _p3_dy(1.608) + _f7_dy(1.618))) / 0.028
            _w = np.clip(1.0 - (_dx * _dx + _dy * _dy), 0.0, 1.0)
            _w = _w * _w * (3.0 - 2.0 * _w)
            if nm == "skin.face.003":
                _w = _w * ss(0.06, 0.11, vp[:, 2])
                _cx2 = (np.abs(vp[:, 0]) - 0.030) / 0.012
                _cy2 = (vp[:, 1] - (1.588 + _p3_dy(1.588) + _f7_dy(1.599))) / 0.010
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
    _sm_cy = E("SKIN_MOUTH_CY", 1.5865) + _p3_dy(1.5865) + _f7_dy(1.5975)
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
    _extras = g["meshes"][HEAD].setdefault("extras", {})
    _extras.setdefault("targetNames", []).append("boca_abre")
    g["meshes"][HEAD].setdefault("weights", []).append(0.0)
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
        _bag_mat_i = add_mat("rosto.boca.bolsa", [0.16 + 0.55 * _bm, 0.04 + 0.30 * _bm, 0.045 + 0.30 * _bm, 1.0])
        _cy = E("MOUTH_CY", 1.586) + _p3_dy(1.586) + _f7_dy(1.597)
        _seg = 40
        _sx = E("MOUTH_SX_FIX", 0.70) # rosto-maca2 v6; 0.66 = rosto-topo
        _rest_sy = E("MOUTH_REST_SY_FIX", 0.04) # rosto-topo; 0.07 = anterior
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
        _grad_s = E("MOUTH_REST_GRAD_S", 0.66) # rosto-maca2 v6; 0.74 = rosto-maca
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
                x = math.copysign(abs(ca) ** _sp, ca) * rx * _sx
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
                y = _cy + math.copysign(abs(sa) ** _sp, sa) * _rest_half(li, ry) * (1.10 if sa > 0 else 0.95) * _lff
                if li <= 2:
                    sz = float(skin_z_at(np.array([[x, y]]))[0])
                    zz = sz + (0.0002 if li == 0 else (0.0004 if li == 1 else -0.0002))
                    # Canto da boca (2026-12-22 rosto-maca2): risquinho
                    # branco = loop0 claro e proud da pele no canto.
                    # Recua o canto p/ dentro da pele (funde, nao
                    # risca). HF_LIP_CORNER_TUCK=0 identico.
                    _ct = E("LIP_CORNER_TUCK", 1.5)
                    if _ct:
                        zz -= _ct * abs(ca) ** 6 * (0.0012 if li == 0 else 0.0007 if li == 1 else 0.0003)
                    # Massa labial em repouso (rosto-proporcao): rim
                    # conformado plano na pele lia placa rosa fina;
                    # bojo em z no centro (inferior mais cheio),
                    # cantos intactos. HF_MOUTH_LIP_Z=0 identico.
                    _lz = E("MOUTH_LIP_Z", 0.001) # rosto-perfil2 focinho; 0.0018 = anterior
                    if _lz:
                        zz += _lz * (0.25, 1.0, 0.7)[li] * abs(sa) ** 2 \
                            * (1.15 if sa < 0 else 0.85)
                    # Massa labial por loops (2026-12-22 topologia-
                    # coluna): placa em repouso = loops 1-2 conformados
                    # planos; almofada em z por loop (inferior mais
                    # cheio, canto afina), afastamento y do centro e
                    # arco de cupido no superior. HF_LIP_MASS=0 identico.
                    _lm = E("LIP_MASS", 0.95) # rosto-perfil2 focinho (massa z menor); 1.45 = rosto-maca
                    if _lm and li in (1, 2):
                        _pil = (1.0 - abs(ca) ** 2) ** 0.7
                        zz += _lm * (0.0038 if li == 1 else 0.0028) * _pil \
                            * abs(sa) ** 1.5 * (1.30 if sa < 0 else 0.75)
                        y += _lm * (0.0019 if li == 1 else 0.0010) \
                            * (1.0 if sa > 0 else -1.0) * _pil * abs(sa)
                        if sa > 0:
                            y -= _lm * 0.0013 * math.exp(-(x / 0.007) ** 2)
                    # Forma labial 2 (2026-12-22 rosto-focinho): oval
                    # rosa uniforme = loops elipticos simetricos.
                    # Canto sobe/afina, arco de cupido com dois
                    # picos, inferior cheio no centro, superior
                    # achatado. HF_LIP_FORM2=0 identico.
                    _lf2g = E("LIP_FORM2", 1.4) # v7 forma forte
                    if _lf2g and li in (1, 2):
                        y += _lf2g * 0.0008 * abs(ca) ** 6
                        if sa > 0:
                            y += _lf2g * 0.0009 * math.exp(
                                -((abs(x) - 0.006) / 0.0035) ** 2) * sa
                            y -= _lf2g * 0.0006 * (1.0 - abs(ca) ** 2) * sa
                        else:
                            y -= _lf2g * 0.0011 * (1.0 - abs(ca) ** 2) * (-sa)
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
                _deep = E("MOUTH_LIP_DEEP", 0.65) # rosto-maca2 v6; 0.45 = rosto-focinho
                if _deep and li in (1, 2, 3):
                    _dk = [(0.88,0.34,0.34),(0.78,0.20,0.20),(0.62,0.13,0.14)][li - 1]
                    _pale[li] = tuple(_pale[li][k] * (1.0 - _deep) + _dk[k] * _deep for k in range(3))
                _desat = E("MOUTH_LIP_DESAT", 0.55) # rosto-maca2 v6; 0.65 = rosto-focinho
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
                    _lsk = E("LOOP0_SKIN", 0.0) # rosto-maca2 v6 loop0 quente; 1 = rosto-maca
                    _ltgt = tuple((0.96, 0.74, 0.70)[k] * (1.0 - _lsk) + (0.97, 0.83, 0.79)[k] * _lsk for k in range(3))
                    _cc = tuple(_cc[k] * (1.0 - _lt) + _ltgt[k] * _lt for k in range(3))
                _bl = E("MOUTH_BAG_LIGHT", 0.55)
                if _bl and li >= 4:
                    _cc = tuple(_cc[k] * (1.0 - _bl) + (0.44, 0.13, 0.14)[k] * _bl for k in range(3))
                if _lf and li in (1, 2):
                    # Linha central labial mais marcada (2026-12-22
                    # coluna-queixo): HF_LIP_LINE aprofunda/estreita
                    # a linha de encontro sem escurecer a placa
                    # inteira. =0 identico ao anterior.
                    _ll = E("LIP_LINE", 2.8) # rosto-maca2 v6; 2.2 = coluna-queixo
                    _dkc = (0.45 * _lf + 0.55 * _ll) * (1.0 - abs(sa)) ** (2.0 + 1.5 * _ll)
                    _lcol = (0.62, 0.28, 0.27) if not _ll else (0.48, 0.16, 0.16)
                    _cc = tuple(_cc[k] * (1.0 - _dkc) + _lcol[k] * _dkc for k in range(3))
                    _cnf = 0.50 * _lf * abs(ca) ** 4
                    _cc = tuple(_cc[k] * (1.0 - _cnf) + (0.95, 0.72, 0.68)[k] * _cnf for k in range(3))
                    if sa < -0.5:
                        _hl = 0.18 * _lf * (-sa - 0.5) * 2.0
                        _cc = tuple(min(_cc[k] * (1.0 - _hl) + (0.98, 0.74, 0.70)[k] * _hl, 1.0) for k in range(3))
                _lf2c = E("LIP_FORM2", 1.4)
                if _lf2c and li in (1, 2):
                    _cn2 = 0.35 * _lf2c * abs(ca) ** 3
                    _cc = tuple(_cc[k] * (1.0 - _cn2) + (0.93, 0.70, 0.66)[k] * _cn2 for k in range(3))
                    if sa > 0.3 and li == 1:
                        _up2 = 0.18 * _lf2c * (sa - 0.3)
                        _cc = tuple(_cc[k] * (1.0 - _up2) + (0.95, 0.74, 0.70)[k] * _up2 for k in range(3))
                _ct2 = E("LIP_CORNER_TUCK", 1.5)
                if _ct2 and li <= 2:
                    # sonda esconder skin.lips: risquinho branco some
                    # = canto claro do rim sobre pele sombreada.
                    # Funde cor do canto p/ sombra quente da pele.
                    _cn3 = min(0.85 * _ct2, 0.9) * abs(ca) ** 4
                    _cc = tuple(_cc[k] * (1.0 - _cn3) + (0.86, 0.60, 0.56)[k] * _cn3 for k in range(3))
                out_c.append([_cc[0], _cc[1], _cc[2], 1.0])
            return out_v, out_c
        def _b_delta(vs, loop0):
            vs_a = np.asarray(vs, dtype=np.float64)
            out_a = vs_a.copy()
            for i in range(len(vs_a)):
                li = min(loop0 + i // _seg, len(_open_ry) - 1)
                a = 2.0 * math.pi * (i % _seg) / _seg
                ca, sa = math.cos(a), math.sin(a)
                prof = 1.0 - E("MOUTH_OPEN_PROF", 0.18) * abs(ca) ** 2
                _dn = E("MOUTH_UP_OPEN", 0.55) if sa > 0 else E("MOUTH_DN_OPEN", 0.70) # cena neutra 4: mandibula desce, labio sup. fica # 0.0.5ij rim abre no diametro haste
                target_y = _open_ry[li] * E("MOUTH_OPEN_S", 0.82) * _dn # 0.0.5il fenda funda: +12,2% altura, rosto neutro intacto
                _lf2 = E("LIP_FORM", 1.2)
                _lff2 = 1.0
                if _lf2 and li in (1, 2):
                    _lff2 = (1.0 - 0.38 * _lf2 * abs(ca) ** 3) \
                        * (1.0 - 0.15 * _lf2 if sa > 0 else 1.0 + 0.02 * _lf2)
                rest_y = _rest_half(li, _loops[li][1]) * (1.10 if sa > 0 else 0.95) * _lff2
                _lm2 = E("LIP_MASS", 0.95) # rosto-perfil2; 1.45 = rosto-maca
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
            d = _b_delta(vs, loop0)
            t = dict(POSITION=add_acc(d, "VEC3", 5126))
            if E("MOUTH_MORPH_NORMAL", 1):
                def _nrms(P):
                    P = np.asarray(P, dtype="f4"); tri = np.asarray(ix).reshape(-1, 3)
                    n = np.zeros_like(P)
                    fn = np.cross(P[tri[:, 1]] - P[tri[:, 0]], P[tri[:, 2]] - P[tri[:, 0]])
                    for k in range(3): np.add.at(n, tri[:, k], fn)
                    ln = np.linalg.norm(n, axis=1, keepdims=True)
                    return np.where(ln > 1e-9, n / np.maximum(ln, 1e-9), np.array([0, 0, 1.0], "f4"))
                dn = (_nrms(np.asarray(vs, dtype=float) + d) - _nrms(vs)).astype("f4")
                t["NORMAL"] = add_acc(dn, "VEC3", 5126)
            if not E("SMILE_MORPH", 1):
                return [t]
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
                    if li >= 1:
                        sd[i, 1] -= (vs_a[i, 1] - _cy) * 0.85 * _sbc
                        sd[i, 2] -= 0.010 * _sbc
            ts = dict(POSITION=add_acc(sd.astype("f4"), "VEC3", 5126))
            return [t, ts]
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
        g["meshes"][_boca_mesh_i]["extras"] = dict(targetNames=["boca_abre", "sorriso"] if E("SMILE_MORPH", 1) else ["boca_abre"])
        print("Rebuilt boca.fonte cleanly: neutral slit + open shaft bag")

    # Retract legacy head.002 mouth/tongue/teeth/skin.lips deep behind boca.fonte so nothing pokes at rest.
    if _sc or _p3:
        for _pr in g["meshes"][HEAD]["primitives"]:
            if g["materials"][_pr["material"]].get("name") == "canal.garganta":
                _vp = acc(_pr["attributes"]["POSITION"]).astype(np.float64)
                _vp[:, 2] -= 0.006 * _sc * ss(0.055, 0.105, _vp[:, 2])
                _vp[:, 1] += (_p3_dy(_vp[:, 1]) + _f7_dy(_vp[:, 1])) * ss(-0.010, 0.050, _vp[:, 2])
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
            _vp[:, 1] += _p3_dy(1.5905) + _f7_dy(1.597) # legado sobe com a boca (PROP3+FACE7)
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
_fringe_trim = E("MINT_FRINGE_TRIM", 0.006) # rosto-arco; 0.004 = anterior
for r in np.unique(roots):
    m = roots == r
    if m.sum() < 40:
        continue
    c = mv[m].mean(axis=0)
    h = ((int(r) * 2654435761) % 1000) / 1000.0
    lock_lum[m] = 1.0 + E("MINT_LOCK_TONE", 0.9) * (h - 0.5) # rosto-maca: sem pilar cinza; 2.2 = anterior
    if c[1] > 1.66 and c[2] > 0.04:
        bw = np.clip((1.70 - mv[m, 1]) / 0.04, 0.0, 1.0)
        mv[m, 1] += _fringe_trim * h * bw * bw
        _sep = E("MINT_FRINGE_SEP", 0.25) # rosto-arco: ponta de mecha afunila; -0.7 = placa anterior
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
                                  / E("FRINGE3_PERIOD", 0.021))) ** 2
    mv[:, 1] -= _fg3 * E("FRINGE3_TIP", 0.0045) * _tooth * _bw2
    mv[:, 2] += _fg3 * E("FRINGE3_CURL_Z", 0.006) * _bw
    print("FRINGE3", _fg3, "bw_max", float(_bw.max()))

# Mechas laterais onda/recuo (2026-12-22 noite, residual
# pos-c1e160d: pilares retos enquadrando o rosto). Campo suave
# nas mechas frontais laterais: onda em x crescendo p/ baixo +
# recuo em z sob a maca (tuck atras do plano da bochecha).
# HF_LOCKWAVE=0 = anterior.
_lw = E("LOCKWAVE", 2.1) # rosto-maca; 1.8 = rosto-prop3
if _lw:
    _axm = np.abs(mv[:, 0]); _sgm = np.sign(mv[:, 0])
    _side = ss(0.052, 0.075, _axm) * (1.0 - ss(0.115, 0.150, _axm)) \
        * ss(-0.010, 0.045, mv[:, 2]) * (1.0 - ss(1.640, 1.685, mv[:, 1]))
    _amp = np.clip((1.660 - mv[:, 1]) / 0.200, 0.0, 1.0)
    _ph = (1.660 - mv[:, 1]) * (2.0 * np.pi / E("LOCKWAVE_PERIOD", 0.115)) \
        + _sgm * 0.7
    mv[:, 0] += _sgm * _lw * E("LOCKWAVE_X", 0.007) * _side * _amp * np.sin(_ph) # rosto-maca; 0.0055 = anterior
    mv[:, 2] += _lw * E("LOCKWAVE_Z", 0.0030) * _side * _amp * np.cos(_ph)
    mv[:, 2] -= _lw * E("LOCKWAVE_RECD", 0.010) * _side \
        * np.clip((1.640 - mv[:, 1]) / 0.110, 0.0, 1.0)
    print("LOCKWAVE", _lw, "side_max", float(_side.max()))

# Mechas em C (2026-12-22 noite, residual pos-0e7878c: mechas
# retas/placa no frontal). Curva de enquadramento: a mecha
# abraça a bochecha (entra no meio, altura da maca/mandibula) e
# a ponta abre leve p/ fora/tras embaixo -- borda interna curva,
# nao pilar vertical. HF_LOCKCURVE=0 = anterior byte-identico.
_lc = E("LOCKCURVE", 1.0) # default rosto-perfil2; 0 = anterior
if _lc:
    _axm = np.abs(mv[:, 0]); _sgm = np.sign(mv[:, 0])
    _sidec = ss(0.052, 0.075, _axm) * (1.0 - ss(0.115, 0.150, _axm)) \
        * ss(-0.010, 0.045, mv[:, 2]) * (1.0 - ss(1.660, 1.700, mv[:, 1]))
    _tc = np.clip((1.665 - mv[:, 1]) / 0.240, 0.0, 1.0)
    _bend = np.sin(np.pi * np.clip(_tc * 1.12, 0.0, 1.0))
    mv[:, 0] -= _sgm * _lc * E("LOCKCURVE_X", 0.011) * _sidec * _bend
    mv[:, 2] += _lc * E("LOCKCURVE_Z", 0.004) * _sidec * _bend
    _tipc = ss(0.72, 1.0, _tc)
    mv[:, 0] += _sgm * _lc * 0.006 * _sidec * _tipc
    mv[:, 2] -= _lc * 0.006 * _sidec * _tipc
    print("LOCKCURVE", _lc, "side_max", float(_sidec.max()))

# Clean anime hair vertex shading (low stripe amp so back hair reads sleek, not corduroy).
ph = 0.5 + 0.5 * np.cos(mv[:, 0] * E("MINT_STRIPE_K", 120.0) + mv[:, 2] * 30.0)
tip = np.clip((1.60 - mv[:, 1]) / 0.42, 0.0, 1.0)
ring = np.exp(-((mv[:, 1] - E("MINT_RING_Y", 1.745)) / 0.022) ** 2) * np.clip((mv[:, 2] - 0.02) / 0.08, 0.0, 1.0)
_sa = E("MINT_STRIPE_AMP", 0.38) # rosto-maca; 0.55 = anterior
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



