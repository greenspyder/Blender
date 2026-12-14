#!/usr/bin/env python3
"""Prototipo D do rosto (scratch, sem dose presumida; Lucas decide A/B/C/D).

Base = A_mat (material palido + COLOR_0 skin.face restaurados, max_local 0).
D = A + morph target autorado `expr_rosto_M` no head.002 + COLOR_0 dos labios
da M (prim8, que A/B/C nao tinham). O morph NAO e escala de bbox (B): e o
delta vertice-a-vertice M-16b (ordem de vertices identica, corr>=0,999),
mascarado para a metade inferior do rosto:
 - prim8 labios: delta integral (geometria autorada da M: 32,5x9,8 mm,
   espessura central 9,7 vs 6,2 mm, centro +3,35 mm em y);
 - prim0 skin.face: delta x mascara suave (y: 1 ate 1,662 -> 0 em 1,686,
   abaixo dos olhos; z: 0 atras de -0,02 -> 1 em 0,03) = bochecha + crista
   do nariz (16b projeta 129,8 vs 119,5 mm da M em y=1,660, +10,3 mm) +
   queixo (frente mais baixa 1612,2 vs 1619,3 mm, 7,2 mm mais longo);
 - prim5/6/7 dentes/boca/lingua: delta integral (seguem a boca, +2,36 mm y);
 - prim11 pescoco/mandibula: delta mascarado; demais prims (olhos, cilios,
   sobrancelha, cabelo do head): delta ZERO declarado (olho nao regride,
   cabelo nao empilha com a frente depois17).
Peso padrao 0 (mesh.weights=[0]); render compara w=0,5 e w=1,0 lado a lado
com A/B/C - a dose e do Lucas, nao deste build.
Correcao de registro: os morphs do head da M sao corr_head_amazon/ass
(corretivos de pose, delta labial zero), nao expressao; a boca larga da M e
geometria, e e essa geometria que o D transplanta como morph.
Referencias: morph targets glTF sao deltas por vertice
(mesh.primitives[].targets, nomes em extras.targetNames, pesos em
mesh.weights) - https://bitsoulhosting.com/marketplace/blog/blend-shapes-morph-targets-game-characters-blender-unity-unreal
e proporcoes anime da frente anterior (biorust/animefacelab, no RELATORIO v1).
"""
import copy, hashlib, json, shutil, struct
from pathlib import Path
import numpy as np

BASE = Path(__file__).resolve().parent
SCR = Path.home() / "workspace/scratch"
SRC_A = SCR / "rosto-prioridade-2026-12-14/out/rosto_A_mat.glb"
SRC_B = SCR / "rosto-prioridade-2026-12-14/out/rosto_B_mat_boca.glb"
SRC_C = SCR / "rosto-prioridade-2026-12-14/out/rosto_C_completa.glb"
SRC_M = SCR / "rosto-varianteM-2026-12-14/stash_glb/varianteL80M60.glb"
SRC_16 = SCR / "cabelo-depois16-2026-12-14/proj/depois16b.glb"

def parse(p):
    d = Path(p).read_bytes(); ln = struct.unpack("<I", d[12:16])[0]
    g = json.loads(d[20:20+ln]); off = 20+ln
    bln = struct.unpack("<I", d[off:off+4])[0]
    return g, bytearray(d[off+8:off+8+bln])

def acc(g, buf, ai):
    a = g["accessors"][ai]; bv = g["bufferViews"][a["bufferView"]]
    s = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
    nc = {"SCALAR":1,"VEC2":2,"VEC3":3,"VEC4":4}[a["type"]]
    dt = {5126:"f4",5123:"u2",5125:"u4",5121:"u1"}[a["componentType"]]
    return np.frombuffer(bytes(buf[s:s+a["count"]*nc*np.dtype(dt).itemsize]),
                         dtype=dt).reshape(a["count"], nc).copy()

def write_glb(g, buf, path):
    js = json.dumps(g, separators=(",", ":")).encode()
    js += b" " * ((4 - len(js) % 4) % 4)
    bb = bytes(buf); bb += b"\x00" * ((4 - len(bb) % 4) % 4)
    total = 12 + 8 + len(js) + 8 + len(bb)
    out = struct.pack("<III", 0x46546C67, 2, total)
    out += struct.pack("<II", len(js), 0x4E4F534A) + js
    out += struct.pack("<II", len(bb), 0x004E4942) + bb
    Path(path).write_bytes(out)
    return hashlib.sha256(out).hexdigest()

def smooth(t):
    t = np.clip(t, 0, 1); return t*t*(3-2*t)

gm, bufm = parse(SRC_M)
g16, buf16 = parse(SRC_16)
g, buf = parse(SRC_A)
head_m = gm["meshes"][7]["primitives"]
head_16 = g16["meshes"][7]["primitives"]
head = g["meshes"][7]["primitives"]
assert len(head) == 12

def append_accessor(arr_f32, tipo="VEC3"):
    while len(buf) % 4: buf.append(0)
    off = len(buf); raw = arr_f32.astype("<f4").tobytes()
    buf.extend(raw)
    g["bufferViews"].append({"buffer": 0, "byteOffset": off, "byteLength": len(raw)})
    g["accessors"].append({"bufferView": len(g["bufferViews"])-1,
                           "componentType": 5126, "count": len(arr_f32),
                           "type": tipo,
                           "min": arr_f32.min(0).tolist(),
                           "max": arr_f32.max(0).tolist()})
    return len(g["accessors"]) - 1

metricas = {"prototipo_D": {}, "medicao_M_vs_16b": {}}
# medicao de registro (nariz/queixo/boca/olho)
def prim_pos(gg, bb, pi): return acc(gg, bb, gg["meshes"][7]["primitives"][pi]["attributes"]["POSITION"])
for nome, gg, bb in [("M", gm, bufm), ("16b", g16, buf16)]:
    face, lips, eyes = prim_pos(gg, bb, 0), prim_pos(gg, bb, 8), prim_pos(gg, bb, 10)
    nariz = face[(face[:,1] > 1.63) & (face[:,1] < 1.69)]
    frente = face[face[:,2] > 0.08]
    metricas["medicao_M_vs_16b"][nome] = {
        "face_largura_mm": round(float(face[:,0].max()-face[:,0].min())*1000, 2),
        "boca_bbox_mm": [round(float(lips[:,0].max()-lips[:,0].min())*1000, 2),
                         round(float(lips[:,1].max()-lips[:,1].min())*1000, 2)],
        "boca_centro_y_mm": round(float(lips[:,1].mean())*1000, 2),
        "olhos_bbox_mm": [round(float(eyes[:,0].max()-eyes[:,0].min())*1000, 2),
                          round(float(eyes[:,1].max()-eyes[:,1].min())*1000, 2)],
        "nariz_zmax_mm": round(float(nariz[:,2].max())*1000, 2),
        "queixo_y_min_frente_mm": round(float(frente[:,1].min())*1000, 2),
    }

max_local = {}
for pi in range(12):
    pm = prim_pos(gm, bufm, pi); p16 = prim_pos(g16, buf16, pi)
    pa = prim_pos(g, buf, pi)
    assert len(pm) == len(p16) == len(pa), (pi, len(pm), len(p16), len(pa))
    delta = (pm - p16).astype(np.float64)
    nm = acc(gm, bufm, head_m[pi]["attributes"]["NORMAL"]).astype(np.float64)
    n16 = acc(g16, buf16, head_16[pi]["attributes"]["NORMAL"]).astype(np.float64)
    dnormal = nm - n16
    if pi == 0:  # skin.face mascarado metade inferior/frente
        wy = smooth((1.686 - pa[:,1]) / 0.024)
        wz = smooth((pa[:,2] + 0.02) / 0.05)
        w = (wy * wz)[:, None]
    elif pi == 11:
        w = smooth((pa[:,2] + 0.02) / 0.05)[:, None]
    elif pi in (5, 6, 7, 8):
        w = np.ones((len(pa), 1))
    else:
        w = np.zeros((len(pa), 1))
    delta *= w; dnormal *= w
    max_local[f"prim{pi}"] = round(float(np.linalg.norm(delta, axis=1).max())*1000, 3) if len(delta) else 0.0
    head[pi]["targets"] = [{"POSITION": append_accessor(delta.astype(np.float32)),
                            "NORMAL": append_accessor(dnormal.astype(np.float32))}]
g["meshes"][7].setdefault("extras", {})["targetNames"] = ["expr_rosto_M"]
g["meshes"][7]["weights"] = [0.0]

# COLOR_0 dos labios da M (A/B/C nao tinham)
cores_labios = acc(gm, bufm, head_m[8]["attributes"]["COLOR_0"])
a_m = gm["accessors"][head_m[8]["attributes"]["COLOR_0"]]
while len(buf) % 4: buf.append(0)
off = len(buf)
raw = cores_labios.tobytes()
buf += raw
g["bufferViews"].append({"buffer": 0, "byteOffset": off, "byteLength": len(raw)})
acc_cor = {"bufferView": len(g["bufferViews"])-1, "componentType": a_m["componentType"],
           "count": a_m["count"], "type": a_m["type"]}
if a_m.get("normalized"): acc_cor["normalized"] = True
g["accessors"].append(acc_cor)
head[8]["attributes"]["COLOR_0"] = len(g["accessors"]) - 1
g["buffers"][0]["byteLength"] = len(buf)

(BASE/"out").mkdir(exist_ok=True); (BASE/"proj").mkdir(exist_ok=True)
h = write_glb(g, buf, BASE/"out/rosto_D_expr.glb")
write_glb(g, buf, BASE/"proj/rosto_D_expr.glb")
for src, nome in [(SRC_A, "rosto_A_mat.glb"), (SRC_B, "rosto_B_mat_boca.glb"),
                  (SRC_C, "rosto_C_completa.glb")]:
    shutil.copy(src, BASE/"proj"/nome)  # duplicata regeneravel p/ render

# bbox previsto por peso (geometria, antes do render)
def bbox_em_peso(pi, peso):
    pa = prim_pos(g, buf, pi).astype(np.float64)
    pm = prim_pos(gm, bufm, pi); p16 = prim_pos(g16, buf16, pi)
    # reconstroi delta mascarado igual ao build
    delta = (pm - p16).astype(np.float64)
    if pi == 0:
        w = (smooth((1.686-pa[:,1])/0.024) * smooth((pa[:,2]+0.02)/0.05))[:, None]
        delta *= w
    p = pa + peso * delta
    nariz = p[(p[:,1] > 1.63) & (p[:,1] < 1.69)]
    return [round(float(p[:,0].max()-p[:,0].min())*1000, 2),
            round(float(p[:,1].max()-p[:,1].min())*1000, 2),
            round(float(nariz[:,2].max())*1000, 2) if len(nariz) else None]
metricas["prototipo_D"] = {
    "sha256": h, "base": "A_mat (material+COLOR_0 skin.face preservados)",
    "morph": "expr_rosto_M (delta vertice-a-vertice M-16b mascarado; peso padrao 0)",
    "color_0_labios_da_M": True,
    "max_local_mm_por_prim_w100": max_local,
    "max_local_mm_w100": max(max_local.values()),
    "max_local_mm_w50": round(max(max_local.values())/2, 3),
    "boca_bbox_mm": {f"w{int(p*100)}": bbox_em_peso(8, p)[:2] for p in (0, 0.5, 1.0)},
    "face_largura_mm": {f"w{int(p*100)}": bbox_em_peso(0, p)[0] for p in (0, 0.5, 1.0)},
    "nariz_zmax_mm_faixa_163_169": {f"w{int(p*100)}": bbox_em_peso(0, p)[2] for p in (0, 0.5, 1.0)},
    "olhos_delta_mm": max_local["prim10"],
    "cabelo_head_delta_mm": max_local["prim4"],
}
(BASE/"out/metricas.json").write_text(json.dumps(metricas, indent=1, ensure_ascii=False)+"\n")
print("D", h); print(json.dumps(metricas, indent=1, ensure_ascii=False))
