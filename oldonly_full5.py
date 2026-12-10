#!/usr/bin/env python3
"""Medida 5: re-emite o dict COMPLETO do analyze_pose old-only por pose
(ref f93589d, verts [:27161]) para o JSON — a versao oldonly_morph5.py
so imprimiu um subconjunto (sem P1_silhouette, cintura, ombros, cabelo,
razao bochecha/coxa). Reusa os /tmp/m5_oldonly_*.npz ja gerados."""
import gc
import json
import os
import sys

import numpy as np

sys.path.insert(0, "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure")
import measure_whole_mesh as mwm

HERE = "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure5"
POSES = ["base", "ride", "ass", "amazon", "boner", "cum", "blow"]
N_OLD = 27161

_, rest_f = mwm.analyze_rest(HERE + "/measure5-out/glb_f93589d.bin", "f93589d-piso")
r = dict(rest_f)
r["body_pos"] = rest_f["body_pos"][:N_OLD]
r["dom_names"] = rest_f["dom_names"][:N_OLD]
r["buttock_idx_L"] = np.array([i for i in rest_f["buttock_idx_L"] if i < N_OLD], dtype=int)
r["buttock_idx_R"] = np.array([i for i in rest_f["buttock_idx_R"] if i < N_OLD], dtype=int)
del rest_f
gc.collect()

out = {"poses": {}}
for tag in POSES:
    res = mwm.analyze_pose("/tmp/m5_oldonly_%s.npz" % tag, r, tag + "-oldonly")
    keep = {k: v for k, v in res.items()
            if isinstance(v, (int, float, str)) or v is None}
    keep["width_profile_hipband_n"] = len(res.get("width_profile_hipband", []))
    out["poses"][tag] = keep
    print("%-7s hip_old=%.1f P1L=%.3f P1R=%.3f plat=%.3f fY=%.1f fZ=%.1f P3r=%.3f P4r=%.3f palg=%.1f" % (
        tag, res["hip_width_pose_mm"], res["P1_vs_rest_hip_L"], res["P1_vs_rest_hip_R"],
        res["buttock_plateau"], res["buttock_cleft_mm"], res["buttock_cleft_z_mm"],
        res["P3_robust_width_over_sep"], res["P4_robust_height_over_width"],
        res["pelvis_align_med_mm"]), flush=True)
    del res
    gc.collect()
with open(HERE + "/measure5-out/oldonly_full.json", "w") as f:
    json.dump(out, f, indent=1, default=str)
print("oldonly_full.json written", flush=True)
