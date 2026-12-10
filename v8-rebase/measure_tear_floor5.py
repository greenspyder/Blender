#!/usr/bin/env python3
"""Corpo Redondo — agente medida 4: rasgo central no GLB com piso (f93589d).

Pergunta: o piso de vale cria arestas longas novas (em repouso e por pose,
com morph) ou muda o leque do v12309? A heranca (corpo dela) ja esta provada
bit-identica pelo controle old-only (skin4b + diagnostico): ossos bit-identicos
e malha antiga bit-identica em todas as poses. Aqui mede-se SO o GLB com piso.

Reutiliza morph_offsets/edge_stats/pelvis_frame de measure_tear5.py (import).
Uso: python3 measure_tear_floor.py
"""
import json
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import measure_tear5 as mt  # noqa: E402
sys.path.insert(0, "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure")
import measure_whole_mesh as mwm  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
GLB_FLOOR = os.path.join(HERE, "DynamicInteraction/game/assets/hibana.glb")
GLB_V7 = os.path.join(HERE, "measure5-out/glb_f93589d.bin")  # HEAD anterior, com piso
OUT4 = os.path.join(HERE, "measure5-out")                 # f93589d (piso)
OUT_V7 = os.path.join(HERE, "../corpo-redondo-measure4/measure4-out")  # f93589d
POSES = ["base", "ride", "ass", "amazon", "boner", "cum", "blow"]


def main():
    glb_f = mwm.GLB(GLB_FLOOR)
    glb_v = mwm.GLB(GLB_V7)
    tris_f = mt.prim_indices(glb_f, "Plane.017", "skin.001")
    tris_v = mt.prim_indices(glb_v, "Plane.017", "skin.001")
    print("tris piso=%d v7=%d; tris antigos identicos=%s"
          % (len(tris_f), len(tris_v),
             bool(np.array_equal(tris_f[:len(tris_v)], tris_v)) if len(tris_f) >= len(tris_v) else False))
    # os 504 tris do piso: os que tocam verts >= 27161 (append do f93589d, preservado?)
    new_tri = tris_f[(tris_f >= 27161).any(axis=1)]
    print("tris do piso (>=27161): %d (esperados: 504); tris_f==tris_v: %s" % (
        len(new_tri), bool(np.array_equal(tris_f, tris_v))))
    rest_f, info_f = mwm.analyze_rest(GLB_FLOOR, "951a489-bindv3")
    rest_v, info_v = mwm.analyze_rest(GLB_V7, "f93589d-piso")
    d = np.linalg.norm(info_f["body_pos"][:len(info_v["body_pos"])] - info_v["body_pos"], axis=1) * 1000
    print("rest piso vs v7 (verts antigos): max=%.4f mm >1mm=%d" % (d.max(), int((d > 1).sum())))
    joints, ibm = glb_f.skin_data()
    prims = glb_f.mesh_prims()
    body_prim = next(p for p in prims if p["mesh"] == "Plane.017" and p["mat"] == "skin.001")
    off_unit = mt.morph_offsets(body_prim["pos"], body_prim["joints"],
                                body_prim["weights"].astype(float), joints)
    print("morph piso (peso 1.0): |off| max=%.1f mm; verts movidos=%d"
          % (np.linalg.norm(off_unit, axis=1).max() * 1000,
             int((np.linalg.norm(off_unit, axis=1) > 0).sum())))
    # o morph move os verts NOVOS do piso? (off nos indices >= 27161)
    off_new = np.linalg.norm(off_unit[27161:], axis=1) * 1000
    print("morph nos 263 verts novos do piso: max=%.2f mm; >0: %d"
          % (off_new.max(), int((off_new > 0).sum())))
    dom_f = info_v["dom_names"]  # quadro de referencia: repouso f93589d (o do GLB novo e inconsistente, v. audit_rest5)
    rest_g = glb_f.rest_globals()
    for tag in POSES:
        w = mt.POSE_WEIGHT.get(tag, 0.0)
        V = np.load(os.path.join(OUT4, "meshes_head_%s.npz" % tag))["V_cn"]
        Vf = mt.pelvis_frame(V, info_v, dom_f)
        mt.edge_stats(Vf, tris_f, "%s 951a489 LBS" % tag)
        # so os tris novos na banda
        Vn_f = Vf
        a, b, c = Vn_f[new_tri[:, 0]], Vn_f[new_tri[:, 1]], Vn_f[new_tri[:, 2]]
        inband = ((np.abs(a[:, 1]) < 0.12) & (a[:, 2] < -0.02)
                  & (np.abs(b[:, 1]) < 0.12) & (b[:, 2] < -0.02)
                  & (np.abs(c[:, 1]) < 0.12) & (c[:, 2] < -0.02))
        print("   %s 951a489: tris do piso na banda=%d/%d" % (tag, int(inband.sum()), len(new_tri)))
        if w > 0:
            dump = json.load(open(os.path.join(OUT4, "bones", tag + ".json")))
            G = {}
            for bb in dump["bones"]:
                m = np.eye(4)
                bbb = np.array(bb["global_pose"]["basis"], dtype=float).reshape(3, 3).T
                m[:3, :3] = bbb
                m[:3, 3] = np.array(bb["global_pose"]["origin"], dtype=float)
                G[bb["name"]] = m
            pr = dict(body_prim)
            pr["pos"] = pr["pos"] + off_unit * w
            node_g = rest_g[pr["node"]]
            vh = np.hstack([pr["pos"], np.ones((len(pr["pos"]), 1))])
            vm = (node_g @ vh.T).T[:, :3]
            j = pr["joints"]
            ww = pr["weights"].astype(float)
            out = np.zeros_like(vm)
            for k in range(4):
                jk = j[:, k]
                wk = ww[:, k]
                mask = wk > 0
                for ji in np.unique(jk[mask]):
                    Gj = G.get(joints[int(ji)], rest_g[joints[int(ji)]])
                    M = Gj @ ibm[int(ji)]
                    sel = mask & (jk == ji)
                    vh2 = np.hstack([vm[sel], np.ones((sel.sum(), 1))])
                    out[sel] += wk[sel, None] * (M @ vh2.T).T[:, :3]
            Vf_m = mt.pelvis_frame(out, info_v, dom_f)
            mt.edge_stats(Vf_m, tris_f, "%s 951a489 MORPH w=%.2f" % (tag, w))
    # --- leque do v12309 no GLB com piso (triangulacao propria) ---
    print("== leque do v12309 (951a489) ==")
    fan = set()
    for t in tris_f:
        if 12309 in t:
            fan.update(t.tolist())
    fan.discard(12309)
    fan = sorted(fan)
    print("vizinhos diretos de v12309: %s" % fan)
    for tag in POSES:
        w = mt.POSE_WEIGHT.get(tag, 0.0)
        V = np.load(os.path.join(OUT4, "meshes_head_%s.npz" % tag))["V_cn"]
        Vf = mt.pelvis_frame(V, info_v, dom_f)
        e_fan = [float(np.linalg.norm(Vf[12309] - Vf[n]) * 1000) for n in fan]
        print("  %s LBS  leque: max=%.1f %s" % (tag, max(e_fan),
              " ".join("v%d:%.1f" % (n, e) for n, e in zip(fan, e_fan))))


if __name__ == "__main__":
    main()
