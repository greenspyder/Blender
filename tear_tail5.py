#!/usr/bin/env python3
"""Medida 5: cauda do tear_floor (cum/blow + leque v12309) — processo
separado e leve porque o run completo morreu apos o boner (OOM da celula)."""
import gc
import json
import os
import sys

import numpy as np

sys.path.insert(0, "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure")
import measure_whole_mesh as mwm
sys.path.insert(0, "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure5")
import measure_tear5 as mt

HERE = "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-measure5"
POSES = ["base", "ride", "ass", "amazon", "boner", "cum", "blow"]

glb_f = mwm.GLB(HERE + "/DynamicInteraction/game/assets/hibana.glb")
tris_f = mt.prim_indices(glb_f, "Plane.017", "skin.001")
_, info_v = mwm.analyze_rest(HERE + "/measure5-out/glb_f93589d.bin", "f93589d-piso")
dom_f = info_v["dom_names"]
print("tris=%d" % len(tris_f), flush=True)

joints, ibm = glb_f.skin_data()
prims = glb_f.mesh_prims()
body_prim = next(p for p in prims if p["mesh"] == "Plane.017" and p["mat"] == "skin.001")
off_unit = mt.morph_offsets(body_prim["pos"], body_prim["joints"],
                            body_prim["weights"].astype(float), joints)
rest_g = glb_f.rest_globals()
new_tri = tris_f[(tris_f >= 27161).any(axis=1)]


def morph_lbs(tag, w):
    dump = json.load(open(os.path.join(HERE, "measure5-out/bones", tag + ".json")))
    G = {}
    for bb in dump["bones"]:
        m = np.eye(4)
        m[:3, :3] = np.array(bb["global_pose"]["basis"], dtype=float).reshape(3, 3).T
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
    return out


for tag in ["cum", "blow"]:
    w = mt.POSE_WEIGHT.get(tag, 0.0)
    V = np.load(os.path.join(HERE, "measure5-out/meshes_head_%s.npz" % tag))["V_cn"]
    Vf = mt.pelvis_frame(V, info_v, dom_f)
    mt.edge_stats(Vf, tris_f, "%s 951a489 LBS" % tag)
    a, b, c = Vf[new_tri[:, 0]], Vf[new_tri[:, 1]], Vf[new_tri[:, 2]]
    inband = ((np.abs(a[:, 1]) < 0.12) & (a[:, 2] < -0.02)
              & (np.abs(b[:, 1]) < 0.12) & (b[:, 2] < -0.02)
              & (np.abs(c[:, 1]) < 0.12) & (c[:, 2] < -0.02))
    print("   %s 951a489: tris do piso na banda=%d/%d" % (tag, int(inband.sum()), len(new_tri)), flush=True)
    del V, Vf
    gc.collect()
    if w > 0:
        out = morph_lbs(tag, w)
        Vf_m = mt.pelvis_frame(out, info_v, dom_f)
        mt.edge_stats(Vf_m, tris_f, "%s 951a489 MORPH w=%.2f" % (tag, w))
        del out, Vf_m
        gc.collect()

print("== leque do v12309 (951a489) ==", flush=True)
fan = set()
for t in tris_f:
    if 12309 in t:
        fan.update(t.tolist())
fan.discard(12309)
fan = sorted(fan)
print("vizinhos diretos de v12309: %s" % fan, flush=True)
for tag in POSES:
    V = np.load(os.path.join(HERE, "measure5-out/meshes_head_%s.npz" % tag))["V_cn"]
    Vf = mt.pelvis_frame(V, info_v, dom_f)
    e_fan = [float(np.linalg.norm(Vf[12309] - Vf[n]) * 1000) for n in fan]
    print("  %s LBS  leque: max=%.1f %s" % (tag, max(e_fan),
          " ".join("v%d:%.1f" % (n, e) for n, e in zip(fan, e_fan))), flush=True)
    del V, Vf
    gc.collect()
print("tear tail done", flush=True)
