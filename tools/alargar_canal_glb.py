#!/usr/bin/env python3
"""Alarga o calibre do tubo canal.vaginal no hibana.glb (rodada R19).

O que faz:
- Localiza o prim de material "canal.vaginal" (mesh Plane.017, prim 5 no
  hibana.glb atual) e le POSITION/indices.
- VERIFICA contra a centerline MEDIDA (R3): entry (0, 0.9575, 0.047),
  eixo (0, 0.9962, -0.0874), comprimento 0.140, raios medios
  33.3/43.2/34.8/28.2 mm. Fato medido nesta rodada (dump Godot 4.7.2 do
  import): no rest, o espaco cru dos vertices do GLB E o espaco do
  esqueleto no Godot (bbox do import identico ao dump), que e o espaco
  onde a centerline foi medida. Se a verificacao falhar, ABORTA sem
  escrever nada.
- Alarga cada vertice radialmente em torno da centerline: novo raio
  r' = max(r, min_radius) dentro de [0, length], com rampa de 15 mm para
  fora das pontas (sem degrau). Vertices de polo (r < 2 mm) ficam
  intactos. O skinning nao e tocado (so muda POSITION; JOINTS/WEIGHTS
  continuam nos accessors originais e a deformacao segue os ossos).
- Recomputa as normais do prim (acumulo por area) e grava POSITION/NORMAL
  em bufferViews/Accessors NOVOS appended ao buffer 0 -- nenhuma outra
  malha e tocada; indices/UVs/joints/weights ficam como estao.

Uso:
  python3 tools/alargar_canal_glb.py ENTRADA.glb SAIDA.glb [--min-radius-mm 53]
      [--material canal.vaginal] [--tol-radius-mm 12] [--dry-run]
 padrao --min-radius-mm 53 = peca 48 mm + margem 5 mm.

Requer: pip install pygltflib numpy
"""
import argparse
import sys

import numpy as np
from pygltflib import Accessor, BufferView, GLTF2

# Centerline medida no prim canal.vaginal (RELATORIO_NOITE_R3_CANAL_GARGANTA.md,
# mesma tabela em ui/menu_v2/internal_anatomy.gd CANALS["vaginal"]).
ENTRY = np.array([0.0, 0.9575, 0.047])
AXIS = np.array([0.0, 0.9962, -0.0874])
AXIS = AXIS / np.linalg.norm(AXIS)
LENGTH = 0.140
FRACS = [0.0, 0.31, 0.64, 1.0]
MEASURED_R_MM = [33.3, 43.2, 34.8, 28.2]
POLE_R = 0.002          # abaixo disso e polo/capo: nao desloca
TAPER_M = 0.015         # rampa para fora de [0, length]

COMP_DTYPE = {5120: "i1", 5121: "u1", 5122: "i2", 5123: "u2",
              5124: "i4", 5125: "u4", 5126: "f4"}
COMP_SIZE = {5120: 1, 5121: 1, 5122: 2, 5123: 2, 5124: 4, 5125: 4, 5126: 4}
N_COMP = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def read_accessor(g, ai, blob):
    a = g.accessors[ai]
    bv = g.bufferViews[a.bufferView]
    base = (bv.byteOffset or 0) + (a.byteOffset or 0)
    n = N_COMP[a.type]
    cs = COMP_SIZE[a.componentType]
    dt = COMP_DTYPE[a.componentType]
    stride = bv.byteStride or (n * cs)
    if stride == n * cs:
        raw = blob[base:base + stride * a.count]
        return np.frombuffer(raw, dtype=dt).reshape(a.count, n).astype(np.float64)
    rows = [blob[base + i * stride: base + i * stride + n * cs] for i in range(a.count)]
    return np.frombuffer(b"".join(rows), dtype=dt).reshape(a.count, n).astype(np.float64)


def find_canal_primitive(g, mat_name):
    for mi, m in enumerate(g.meshes):
        for pi, p in enumerate(m.primitives):
            if p.material is None or p.material >= len(g.materials):
                continue
            if (g.materials[p.material].name or "") == mat_name:
                return mi, pi, p
    return None, None, None


def verify_centerline(P, tol_mm):
    rel = P - ENTRY
    along = rel @ AXIS
    rad = rel - np.outer(along, AXIS)
    r = np.linalg.norm(rad, axis=1)
    in_band = np.mean((along > -0.02) & (along < LENGTH + 0.04))
    means = []
    for f in FRACS:
        c = f * LENGTH
        m = np.abs(along - c) < 0.012
        means.append(round(float(r[m].mean()) * 1000.0, 1) if m.sum() else float("nan"))
    ok_band = in_band > 0.95
    ok_prof = all(abs(a - b) <= tol_mm for a, b in zip(means, MEASURED_R_MM))
    return ok_band and ok_prof, in_band, means, along, r


def recompute_normals(P, idx):
    acc = np.zeros_like(P)
    p0, p1, p2 = P[idx[:, 0]], P[idx[:, 1]], P[idx[:, 2]]
    fn = np.cross(p1 - p0, p2 - p0)
    for k in range(3):
        np.add.at(acc, idx[:, k], fn)
    ln = np.linalg.norm(acc, axis=1)
    ln[ln < 1e-12] = 1.0
    return acc / ln[:, None]


def main():
    ap = argparse.ArgumentParser(description="Alarga o canal.vaginal no GLB")
    ap.add_argument("input_glb")
    ap.add_argument("output_glb")
    ap.add_argument("--min-radius-mm", type=float, default=53.0,
                    help="raio minimo do tubo em mm (padrao 53 = peca 48 + margem 5)")
    ap.add_argument("--material", default="canal.vaginal")
    ap.add_argument("--tol-radius-mm", type=float, default=12.0,
                    help="tolerancia da verificacao contra a centerline medida")
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()

    g = GLTF2().load(args.input_glb)
    if len(g.buffers) != 1:
        print(f"ERRO: esperado 1 buffer, achado {len(g.buffers)}")
        return 2
    blob = bytearray(g.binary_blob() or b"")
    while len(blob) % 4:
        blob.append(0)

    mi, pi, prim = find_canal_primitive(g, args.material)
    if prim is None:
        print(f"ERRO: material '{args.material}' nao encontrado")
        return 2
    print(f"prim alvo: mesh {mi} '{g.meshes[mi].name}' prim {pi} material '{args.material}'")

    P = read_accessor(g, prim.attributes.POSITION, bytes(blob))
    I = read_accessor(g, prim.indices, bytes(blob)).astype(np.int64).ravel()
    print(f"verts {len(P)} indices {len(I)}")

    ok, in_band, means, along, r = verify_centerline(P, args.tol_radius_mm)
    print(f"verificacao centerline: banda {in_band * 100:.1f}%  raios medios mm "
          f"{means} (medido {MEASURED_R_MM})  along "
          f"{along.min() * 1000:.1f}..{along.max() * 1000:.1f} mm  ok={ok}")
    if not ok:
        print("ERRO: centerline medida nao confere com o prim. Nada foi escrito.")
        return 3

    # Alargamento radial (espaco cru do GLB = espaco esqueleto no rest).
    min_r = args.min_radius_mm / 1000.0
    radial = P - ENTRY - np.outer(along, AXIS)
    rn = np.linalg.norm(radial, axis=1)
    dirv = np.where(rn[:, None] > 1e-9, radial / np.maximum(rn, 1e-9)[:, None], 0.0)
    k = np.ones(len(P))
    neg = along < 0.0
    k[neg] = np.clip(1.0 + along[neg] / TAPER_M, 0.0, 1.0)
    over = along > LENGTH
    k[over] = np.clip(1.0 - (along[over] - LENGTH) / TAPER_M, 0.0, 1.0)
    gain = np.clip(min_r - r, 0.0, None) * k
    poles = rn < POLE_R
    gain[poles] = 0.0
    P_new = P + dirv * gain[:, None]
    print(f"verts deslocados {int(np.sum(gain > 1e-6))} / {len(P)} "
          f"(polos intactos {int(poles.sum())}), deslocamento max {gain.max() * 1000:.1f} mm")

    N_new = recompute_normals(P_new, I.reshape(-1, 3))

    rel = P_new - ENTRY
    al2 = rel @ AXIS
    rr = np.linalg.norm(rel - np.outer(al2, AXIS), axis=1)
    prof = []
    for f in FRACS:
        c = f * LENGTH
        m = np.abs(al2 - c) < 0.012
        prof.append(round(float(rr[m].mean()) * 1000.0, 1) if m.sum() else float("nan"))
    print(f"raios medios DEPOIS mm: {prof} (alvo min {args.min_radius_mm:.0f})")
    print(f"along DEPOIS: {al2.min() * 1000:.1f}..{al2.max() * 1000:.1f} mm")

    if args.dry_run:
        print("dry-run: nada escrito")
        return 0

    # POSITION/NORMAL em bufferViews + accessors novos (append ao buffer 0).
    pos_b = P_new.astype("<f4").tobytes()
    nrm_b = N_new.astype("<f4").tobytes()
    while len(blob) % 4:
        blob.append(0)
    off_pos = len(blob)
    blob += pos_b
    while len(blob) % 4:
        blob.append(0)
    off_nrm = len(blob)
    blob += nrm_b

    orig_pos_ai = prim.attributes.POSITION
    bv_pos = len(g.bufferViews)
    g.bufferViews.append(BufferView(buffer=0, byteOffset=off_pos, byteLength=len(pos_b)))
    bv_nrm = len(g.bufferViews)
    g.bufferViews.append(BufferView(buffer=0, byteOffset=off_nrm, byteLength=len(nrm_b)))
    acc_pos = len(g.accessors)
    g.accessors.append(Accessor(bufferView=bv_pos, componentType=5126, count=len(P_new),
                                type="VEC3",
                                min=[float(x) for x in P_new.min(0)],
                                max=[float(x) for x in P_new.max(0)]))
    acc_nrm = len(g.accessors)
    g.accessors.append(Accessor(bufferView=bv_nrm, componentType=5126, count=len(N_new),
                                type="VEC3"))
    prim.attributes.POSITION = acc_pos
    prim.attributes.NORMAL = acc_nrm
    g.buffers[0].byteLength = len(blob)
    g.set_binary_blob(bytes(blob))
    g.save(args.output_glb)
    print(f"gravado {args.output_glb} (accessors novos POSITION={acc_pos} NORMAL={acc_nrm})")

    # Auto-verificacao: recarrega e compara.
    g2 = GLTF2().load(args.output_glb)
    blob2 = g2.binary_blob() or b""
    _, _, prim2 = find_canal_primitive(g2, args.material)
    P2 = read_accessor(g2, prim2.attributes.POSITION, blob2)
    dmax = float(np.abs(P2 - P_new).max())
    # O accessor POSITION antigo (indice preservado) deve continuar com os
    # dados originais no arquivo gravado -- nada mais foi tocado.
    old_intact = bytes(read_accessor(g2, orig_pos_ai, blob2).astype("<f4")) \
        == P.astype("<f4").tobytes()
    print(f"verificacao: recarregado, desvio max vs calculado {dmax:.2e} m; "
          f"dados antigos do accessor intactos={old_intact}")
    if dmax > 1e-6:
        print("ERRO: GLB gravado diverge do calculado")
        return 4
    return 0


if __name__ == "__main__":
    sys.exit(main())
