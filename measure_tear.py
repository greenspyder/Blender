#!/usr/bin/env python3
"""Corpo Redondo — agente medida 2: rasgo central da bunda no 2fd5d1d.

O Lucas (PC, 2026-12-10 10:41) viu a bunda "rasgada na regiao central,
tipo vertices se conectando de longe" no reshape 2fd5d1d. Metricas por
vertice (P-1, fenda, plateau) NAO veem rasgo — um triangulo esticado
muda a superficie entre os vertices, nao as posicoes deles. Este script
mede a triangulacao: comprimentos das arestas da pele na banda das
nadegas, GLB velho (12a75ce) vs novo (2fd5d1d).
"""
import os
import sys

import numpy as np

sys.path.insert(0, "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure")
import measure_whole_mesh as mwm  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
GLB_OLD = "/home/hatch/workspace/buttocks-fix/hibana_c4b946f.glb"  # GLB A (pre-Fase B; nao e o 12a75ce!)
GLB_12 = os.path.join(HERE, "measure2-out-12a75ce", "glb_12a75ce.bin")  # placeholder, nao existe
# O GLB do 12a75ce nao foi preservado como arquivo; usa-se a malha de
# repouso reconstruida (meshes_head_base.npz) + a triangulacao do GLB
# novo (a topologia nao mudou: o reshape so moveu vertices).


def prim_indices(glb, mesh_name, mat_name):
    for mi, mesh in enumerate(glb.gltf["meshes"]):
        if mesh.get("name") != mesh_name:
            continue
        for prim in mesh["primitives"]:
            mat = glb.gltf["materials"][prim["material"]].get("name") if "material" in prim else None
            if mat == mat_name:
                idx = glb.read_accessor(prim["indices"]).astype(np.int64)
                return idx.reshape(-1, 3)
    raise ValueError("prim nao achado")


def edge_stats(V_f, tris, label):
    """Arestas dos triangulos cujos 3 vertices estao na banda das nadegas
    (y em [-120,120] mm, z < -20 mm no quadro da pelve)."""
    a = V_f[tris[:, 0]]
    b = V_f[tris[:, 1]]
    c = V_f[tris[:, 2]]
    inband = ((np.abs(a[:, 1]) < 0.12) & (a[:, 2] < -0.02)
              & (np.abs(b[:, 1]) < 0.12) & (b[:, 2] < -0.02)
              & (np.abs(c[:, 1]) < 0.12) & (c[:, 2] < -0.02))
    tris_b = tris[inband]
    e01 = np.linalg.norm(V_f[tris_b[:, 0]] - V_f[tris_b[:, 1]], axis=1)
    e12 = np.linalg.norm(V_f[tris_b[:, 1]] - V_f[tris_b[:, 2]], axis=1)
    e20 = np.linalg.norm(V_f[tris_b[:, 2]] - V_f[tris_b[:, 0]], axis=1)
    edges = np.concatenate([e01, e12, e20]) * 1000
    print("%s: tris na banda=%d arestas=%d med=%.2f p50=%.2f p90=%.2f p99=%.2f max=%.1f mm"
          % (label, len(tris_b), len(edges), edges.mean(), np.median(edges),
             np.percentile(edges, 90), np.percentile(edges, 99), edges.max()))
    for thr in (15, 20, 30, 40):
        print("   arestas >%d mm: %d" % (thr, int((edges > thr).sum())))
    # as 10 maiores arestas, com o ponto medio (quadro da pelve, mm)
    all_e = []
    for k, (i, j) in enumerate([(0, 1), (1, 2), (2, 0)]):
        ee = [e01, e12, e20][k]
        all_e.append((ee, tris_b[:, i], tris_b[:, j]))
    ee = np.concatenate([x[0] for x in all_e])
    ii = np.concatenate([x[1] for x in all_e])
    jj = np.concatenate([x[2] for x in all_e])
    order = np.argsort(-ee)[:10]
    print("   10 maiores arestas (mm, ponto medio x/y/z no quadro da pelve):")
    for o in order:
        mid = (V_f[ii[o]] + V_f[jj[o]]) / 2 * 1000
        print("     %.1f mm  mid=(%7.1f, %7.1f, %7.1f)" % (ee[o] * 1000, mid[0], mid[1], mid[2]))
    return edges


def main():
    glb_new = mwm.GLB(os.path.join(HERE, "DynamicInteraction/game/assets/hibana.glb"))
    tris = prim_indices(glb_new, "Plane.017", "skin.001")
    print("tris pele:", len(tris))
    rest_new, info_new = mwm.analyze_rest(
        os.path.join(HERE, "DynamicInteraction/game/assets/hibana.glb"), "new")
    V_new_f = mwm.to_frame(info_new["body_pos"], info_new["O_p"], info_new["R_p"])
    V_old_f = np.load(os.path.join(HERE, "measure2-out-12a75ce/meshes_head_base.npz"))["V_cn"]
    V_old_f = mwm.to_frame(V_old_f, info_new["O_p"], info_new["R_p"])
    print("== 12a75ce (malha de repouso reconstruida; topologia do GLB novo) ==")
    edge_stats(V_old_f, tris, "12a75ce")
    print("== 2fd5d1d ==")
    edge_stats(V_new_f, tris, "2fd5d1d")
    # arestas que CRUZAM a linha media (|x| muda de sinal) na banda
    for label, V in (("12a75ce", V_old_f), ("2fd5d1d", V_new_f)):
        a = V[tris[:, 0]]
        b = V[tris[:, 1]]
        c = V[tris[:, 2]]
        inband = ((np.abs(a[:, 1]) < 0.12) & (a[:, 2] < -0.02)
                  & (np.abs(b[:, 1]) < 0.12) & (b[:, 2] < -0.02)
                  & (np.abs(c[:, 1]) < 0.12) & (c[:, 2] < -0.02))
        tris_b = tris[inband]
        cross = []
        for i, j in ((0, 1), (1, 2), (2, 0)):
            x1 = V[tris_b[:, i], 0]
            x2 = V[tris_b[:, j], 0]
            m = (x1 * x2 < 0) & (np.abs(x1 - x2) > 0.01)
            L = np.linalg.norm(V[tris_b[m, i]] - V[tris_b[m, j]], axis=1) * 1000
            cross.append(L)
        cross = np.concatenate(cross) if cross else np.array([])
        print("%s: arestas cruzando a linha media na banda: %d; >10mm: %d; >20mm: %d; max=%.1f mm"
              % (label, len(cross), int((cross > 10).sum()), int((cross > 20).sum()),
                 cross.max() if len(cross) else 0))


if __name__ == "__main__":
    main()
