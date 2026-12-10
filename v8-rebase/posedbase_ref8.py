#!/usr/bin/env python3
"""Medida 5 (re-base 02c600b / v8): referencia a partir da BASE POSADA.

Por que: o rest do GLB bind v3 (951a489 e 02c600b) e INCONSISTENTE
(rest_skin_identity_med = 116,06 mm — o rest skinado nao bate o POSITION
cru). analyze_rest sobre ele devolve metricas-artefato (P-1 regiao 0,500,
quadril 522,3, rearmost_z -281,6). O v8 resolveu definindo as medidas na
figura da base posada; faco o mesmo, com instrumento proprio
(measure_whole_mesh.py): o quadro da pelve e os indices da regiao das
nadegas sao derivados da base posada (dump do Godot + npz), nao do rest.

Referencia: body_pos = V_cn da base (skeleton space), dom_names do GLB v8,
O_p/R_p e O_c/R_c dos ossos da base (mesma formula de analyze_rest:
o_pelvis = media DEF-pelvis.L/R; x_trans = ombros + coxas; y_torso =
DEF-spine -> DEF-spine.006; flip de frente pelo centroide dos seios),
hip = width_profile na banda da pelve, idx_L/R = buttock_metrics
geometrico (z<-20 mm, y -120..+120 mm, DEF-thigh/pelvis/spine).
Depois roda analyze_pose em todas as poses com essa referencia,
old-only (verts [:27161], piso excluido)."""
import gc
import json
import os
import sys

import numpy as np

sys.path.insert(0, "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure")
import measure_whole_mesh as mwm

HERE = "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure5-v8"
POSES = ["base", "ride", "ass", "amazon", "boner", "cum", "blow"]
N_OLD = 27161


def bone_pos_map(dump):
    out = {}
    for b in dump["bones"]:
        g = b["global_pose"]
        out[b["name"]] = np.array(g["origin"], dtype=float)
    return out


def main():
    glb = mwm.GLB(HERE + "/DynamicInteraction/game/assets/hibana.glb")
    joints, ibm = glb.skin_data()
    prims = glb.mesh_prims()
    bp = next(p for p in prims if p["mesh"] == "Plane.017" and p["mat"] == "skin.001")
    dom = mwm.dominant_bone(bp["weights"], bp["joints"])
    dom_names = np.array(joints)[dom]
    print("dom_names n=%d (skin prim)" % len(dom_names), flush=True)

    dump = json.load(open(HERE + "/measure5-out/bones/base.json"))
    bpos = bone_pos_map(dump)
    o_pelvis = (bpos["DEF-pelvis.L"] + bpos["DEF-pelvis.R"]) / 2
    x_trans = (bpos["DEF-shoulder.L"] - bpos["DEF-shoulder.R"]) + \
        (bpos["DEF-thigh.L"] - bpos["DEF-thigh.R"])
    y_torso = bpos["DEF-spine.006"] - bpos["DEF-spine"]
    O_p, R_p = mwm.frame_from(o_pelvis, x_trans, y_torso)
    o_chest = bpos["DEF-spine.002"]
    O_c, R_c = mwm.frame_from(o_chest, x_trans, y_torso)

    V = np.load(HERE + "/measure5-out/meshes_head_base.npz")["V_cn"]
    assert len(V) == len(dom_names), (len(V), len(dom_names))
    breast_mask = np.isin(dom_names, ["DEF-breast.L", "DEF-breast.R"])
    body_p = mwm.to_frame(V, O_p, R_p)
    front_sign = np.sign(np.median(body_p[breast_mask, 2]))
    print("front_sign (seios, quadro base posada) = %.1f" % front_sign, flush=True)
    if front_sign < 0:
        R_p = R_p @ np.diag([-1.0, 1.0, -1.0])
        R_c = R_c @ np.diag([-1.0, 1.0, -1.0])
        body_p = mwm.to_frame(V, O_p, R_p)
    # quadril na banda da pelve — MESMA chamada de analyze_pose / v8
    # (width_profile -0,15..0,55; a chamada de analyze_rest usa
    # y_feet+0,05..max-0,05 e da 486,1 por artefato de binning — o denominador
    # de P-1 do v8/m4 e 482,8, e o da tabela por pose tambem).
    def _startswith(names, prefixes):
        return np.array([any(n.startswith(p) for p in prefixes) for n in names])
    hip_bones = _startswith(dom_names, ["DEF-pelvis", "DEF-thigh", "DEF-spine"])
    y_feet = body_p[:, 1].min()
    ys, ws = mwm.width_profile(body_p, -0.15, 0.55, mask=hip_bones)
    sel = (ys >= -0.08) & (ys <= 0.08)
    hip = float(ws[sel].max() * 1000)
    y_hw = float(ys[sel][np.argmax(ws[sel])] * 1000)
    print("base posada: hip=%.1f mm (y=%.1f) pelvis_y=%.1f" % (hip, y_hw, (0.0 - y_feet) * 1000), flush=True)
    bm = mwm.buttock_metrics(body_p, dom_names, hip)
    print("base posada: P1L=%.3f P1R=%.3f nadega L=%.1f R=%.1f plateau=%.3f fendaY=%.1f fendaZ=%.1f" % (
        bm["P1_region_L"], bm["P1_region_R"],
        bm["buttock_L_rear_width_mm"], bm["buttock_R_rear_width_mm"],
        bm["buttock_plateau"], bm["buttock_cleft_mm"], bm["buttock_cleft_z_mm"]), flush=True)
    # razao bochecha/coxa (definicao v7, como no measure_v8_m4.py):
    # espaco do esqueleto (= quadro de jogo a menos de translacao na base),
    # bandas ancoradas na altura da pelve (DEF-pelvis.L, skeleton space),
    # equador pelvis_y-164..-114 mm; coxa pelvis_y-314..-264 mm;
    # traseira = so z<-10 mm; piso excluido; ossos inferiores.
    py = float(bpos["DEF-pelvis.L"][1] * 1000.0)
    keep = np.arange(len(V)) < N_OLD
    p8 = V[keep] * 1000.0
    domk = dom_names[keep]
    lower = np.array([str(n).startswith(("DEF-pelvis", "DEF-thigh", "DEF-spine",
                                         "DEF-shin", "DEF-foot")) for n in domk])
    q = p8[lower]

    def _xmax(y0, y1, zmax=None):
        s = (q[:, 1] >= y0) & (q[:, 1] < y1)
        if zmax is not None:
            s &= (q[:, 2] < zmax)
        ss = q[s]
        return float(np.abs(ss[:, 0]).max()) if len(ss) else float("nan")
    eq, cx = _xmax(py - 164, py - 114), _xmax(py - 314, py - 264)
    eqr, cxr = _xmax(py - 164, py - 114, zmax=-10), _xmax(py - 314, py - 264, zmax=-10)
    print("base posada: razao=%.3f traseira=%.3f eq=%.1f coxa=%.1f eq_r=%.1f coxa_r=%.1f (py=%.1f)" % (
        eq / cx, eqr / cxr, eq, cx, eqr, cxr, py), flush=True)
    print("base posada: equador |x|max traseiro=%.1f mm" % eq, flush=True)

    ref = {"body_pos": V, "dom_names": dom_names,
           "O_p": O_p, "R_p": R_p, "O_c": O_c, "R_c": R_c,
           "hip_width_max_mm": hip,
           "buttock_idx_L": np.array(bm["idx_L"], dtype=int),
           "buttock_idx_R": np.array(bm["idx_R"], dtype=int)}
    # old-only: trunca ref e poses
    ref_old = dict(ref)
    ref_old["body_pos"] = V[:N_OLD]
    ref_old["dom_names"] = dom_names[:N_OLD]
    ref_old["buttock_idx_L"] = np.array([i for i in bm["idx_L"] if i < N_OLD], dtype=int)
    ref_old["buttock_idx_R"] = np.array([i for i in bm["idx_R"] if i < N_OLD], dtype=int)
    out = {"ref": {"hip_width_max_mm": hip, "P1_region_L": bm["P1_region_L"],
                   "P1_region_R": bm["P1_region_R"],
                   "buttock_L_rear_width_mm": bm["buttock_L_rear_width_mm"],
                   "buttock_R_rear_width_mm": bm["buttock_R_rear_width_mm"],
                   "buttock_plateau": bm["buttock_plateau"],
                   "buttock_cleft_mm": bm["buttock_cleft_mm"],
                   "buttock_cleft_z_mm": bm["buttock_cleft_z_mm"],
                   "buttock_rearmost_z_mm": bm["buttock_rearmost_z_mm"],
                   "buttock_cleft_floor_z_mm": bm["buttock_cleft_floor_z_mm"],
                   "equador_mm": eq, "coxa_mm": cx,
                   "rear_ratio": eq / cx, "rear_ratio_traseira": eqr / cxr,
                   "equador_r_mm": eqr, "coxa_r_mm": cxr,
                   "n_idx_L": len(bm["idx_L"]), "n_idx_R": len(bm["idx_R"])},
           "poses": {}}
    print("%-7s %8s %6s %6s %6s %7s %7s %6s %6s %6s" % (
        "pose", "hip_old", "P1L", "P1R", "plat", "fY", "fZ", "P3r", "P4r", "palg"), flush=True)
    for tag in POSES:
        Vp = np.load(HERE + "/measure5-out/meshes_head_%s.npz" % tag)["V_cn"]
        np.savez_compressed("/tmp/m8_oldonly_%s.npz" % tag, V_cn=Vp[:N_OLD])
        del Vp
        gc.collect()
        res = mwm.analyze_pose("/tmp/m8_oldonly_%s.npz" % tag, ref_old, tag + "-oldonly-v8ref")
        keep = {k: v for k, v in res.items() if isinstance(v, (int, float, str)) or v is None}
        out["poses"][tag] = keep
        print("%-7s %8.1f %6.3f %6.3f %6.3f %7.1f %7.1f %6.3f %6.3f %6.1f" % (
            tag, res["hip_width_pose_mm"], res["P1_vs_rest_hip_L"], res["P1_vs_rest_hip_R"],
            res["buttock_plateau"], res["buttock_cleft_mm"], res["buttock_cleft_z_mm"],
            res["P3_robust_width_over_sep"], res["P4_robust_height_over_width"],
            res["pelvis_align_med_mm"]), flush=True)
        del res
        gc.collect()
    with open(HERE + "/measure5-out/posedbase_full8.json", "w") as f:
        json.dump(out, f, indent=1, default=str)
    print("posedbase_full8.json written", flush=True)


if __name__ == "__main__":
    main()
