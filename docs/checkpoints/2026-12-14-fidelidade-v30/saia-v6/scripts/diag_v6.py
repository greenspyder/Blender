#!/usr/bin/env python3
"""02_diag saia v6 (offline): buraco central/cintura, paineis altos e prims
hip_ride delta-zero no v5b. Pares de fronteira bind<8mm y0.85-1.25 entre
componentes distintas da uniao dress.001*, posados por pose (driver v5)."""
import sys, json
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
from saia_v6_lib import (BASE, V5, CLAUSE, POSES, load_parts, waist_pairs,
                         posed_union, pair_stats, front_central_sel)

g, parts = load_parts(V5 / "proj/v5b.glb")
pairs, (allpos, part_id, comp_id, bnd, key, offs) = waist_pairs(parts)
fc = front_central_sel(pairs, allpos)
prims = []
for p in parts:
    prims.append(dict(mesh=p["nm"], prim=p["pi"], n=int(len(p["pos"])),
                      y=[round(float(p["pos"][:, 1].min()), 3), round(float(p["pos"][:, 1].max()), 3)],
                      tem_target_ride=bool(p["editable"]),
                      delta_ride_max_mm=round(float(np.linalg.norm(p["delta"], axis=1).max()) * 1000, 1),
                      delta_ride_movidos=int((np.linalg.norm(p["delta"], axis=1) > 1e-5).sum())))
res = {"clause": CLAUSE, "base": "v5b 3a06daa83bfa0e7e24ed69a81c9d987077b111d58c312f115e8c9df103275969",
       "prims_dress": prims, "pares_cintura": int(len(pairs)),
       "pares_centro_frontal": int(fc.sum()), "poses": {}}
for pose in POSES:
    posed, _ = posed_union(g, parts, pose)
    res["poses"][pose] = dict(cintura=pair_stats(pairs, allpos, posed, key),
                              centro_frontal=pair_stats(pairs, allpos, posed, key, fc))
    print(pose, json.dumps(res["poses"][pose]["cintura"], ensure_ascii=False)[:300])
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/diag.json").write_text(json.dumps(res, indent=1, ensure_ascii=False) + "\n")
print("diag ok pares", len(pairs), "fc", int(fc.sum()))
