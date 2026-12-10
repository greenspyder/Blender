#!/usr/bin/env python3
"""Medida 5: controle old-only (ref f93589d) + morph no GLB bind v3.
Versao leve (um GLB por vez; sem a referencia v7 — o medida 4 ja provou
v7 == f93589d nos verts antigos)."""
import gc
import json
import os
import sys

import numpy as np

sys.path.insert(0, "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure")
import measure_whole_mesh as mwm
sys.path.insert(0, "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure5-v8")
import measure_tear5 as mt

HERE = "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure5-v8"
POSES = ["base", "ride", "ass", "amazon", "boner", "cum", "blow"]
N_OLD = 27161

full = json.load(open(os.path.join(HERE, "measure5-out/ride_current_measure.json")))
_, rest_f = mwm.analyze_rest(HERE + "/measure5-out/glb_f93589d.bin", "f93589d-piso")
r = dict(rest_f)
r["body_pos"] = rest_f["body_pos"][:N_OLD]
r["dom_names"] = rest_f["dom_names"][:N_OLD]
r["buttock_idx_L"] = np.array([i for i in rest_f["buttock_idx_L"] if i < N_OLD], dtype=int)
r["buttock_idx_R"] = np.array([i for i in rest_f["buttock_idx_R"] if i < N_OLD], dtype=int)
del rest_f
gc.collect()
print("%-7s %8s %8s %6s %6s %6s %6s %7s %7s %6s %6s" % (
    "pose", "hip_full", "hip_old", "P1L_f", "P1L_o", "P1R_f", "P1R_o",
    "fZ_f", "fZ_o", "pal_f", "pal_o"), flush=True)
for tag in POSES:
    V = np.load(os.path.join(HERE, "measure5-out/meshes_head_%s.npz" % tag))["V_cn"]
    np.savez_compressed("/tmp/m5_oldonly_%s.npz" % tag, V_cn=V[:N_OLD])
    del V
    gc.collect()
    res = mwm.analyze_pose("/tmp/m5_oldonly_%s.npz" % tag, r, tag + "-oldonly")
    pf = full["poses"][tag]
    print("%-7s %8.1f %8.1f %6.3f %6.3f %6.3f %6.3f %7.1f %7.1f %6.2f %6.2f" % (
        tag, pf["hip_width_pose_mm"], res["hip_width_pose_mm"],
        pf["P1_vs_rest_hip_L"], res["P1_vs_rest_hip_L"],
        pf["P1_vs_rest_hip_R"], res["P1_vs_rest_hip_R"],
        pf["buttock_cleft_z_mm"], res["buttock_cleft_z_mm"],
        pf["pelvis_align_med_mm"], res["pelvis_align_med_mm"]), flush=True)
    print("        plat full=%.3f old=%.3f | P3r full=%.3f old=%.3f | P4r full=%.3f old=%.3f | fY full=%.1f old=%.1f" % (
        pf["buttock_plateau"], res["buttock_plateau"],
        pf["P3_robust_width_over_sep"], res["P3_robust_width_over_sep"],
        pf["P4_robust_height_over_width"], res["P4_robust_height_over_width"],
        pf["buttock_cleft_mm"], res["buttock_cleft_mm"]), flush=True)
del r
gc.collect()
for lbl, path in (("f93589d", HERE + "/measure5-out/glb_f93589d.bin"),
                  ("951a489", HERE + "/DynamicInteraction/game/assets/hibana.glb")):
    glb = mwm.GLB(path)
    joints, ibm = glb.skin_data()
    prims = glb.mesh_prims()
    bp = next(p for p in prims if p["mesh"] == "Plane.017" and p["mat"] == "skin.001")
    off = mt.morph_offsets(bp["pos"], bp["joints"], bp["weights"].astype(float), joints)
    mag = np.linalg.norm(off, axis=1) * 1000
    print("morph %s: |off| max=%.1f mm; verts>0: %d; verts>5mm: %d" % (
        lbl, mag.max(), int((mag > 0).sum()), int((mag > 5).sum())), flush=True)
    for i in np.argsort(mag)[-5:][::-1]:
        print("   v%d off=%.1f mm pos_local=%s" % (i, mag[i],
              np.array2string(bp["pos"][i] * 1000, precision=1)), flush=True)
    for v in (359, 12309):
        print("   v%d off=%.2f mm pos_local=%s" % (v, mag[v],
              np.array2string(bp["pos"][v] * 1000, precision=1)), flush=True)
    off_new = mag[27161:]
    print("   piso [27161:]: max=%.2f mm; >0: %d" % (off_new.max(), int((off_new > 0).sum())), flush=True)
    sel = mag > 5
    if sel.any():
        c = bp["pos"][sel].mean(axis=0) * 1000
        print("   centroide off>5mm (local): %s n=%d" % (np.array2string(c, precision=1), int(sel.sum())), flush=True)
    del glb, bp, off, mag
    gc.collect()
print("oldonly+morph done", flush=True)
