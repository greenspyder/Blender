#!/usr/bin/env python3
"""02_diag saia v7 (offline): pares de fronteira restantes no v6a e quem
sao os fragmentos sem target ride (torso/hip_ass). Pares bind<8mm
y0.85-1.25 componentes distintas, posados por pose (driver v5/v6)."""
import sys, json, collections
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
from saia_v7_lib import (BASE, V6, CLAUSE, POSES, load_parts, waist_pairs,
                         posed_union, pair_stats, front_central_sel)

g, parts = load_parts(V6 / "out/v6a.glb")
pairs, (allpos, part_id, comp_id, bnd, key, offs) = waist_pairs(parts)
fc = front_central_sel(pairs, allpos)
prims = []
for p in parts:
    prims.append(dict(mesh=p["nm"], prim=p["pi"], n=int(len(p["pos"])),
                      y=[round(float(p["pos"][:, 1].min()), 3), round(float(p["pos"][:, 1].max()), 3)],
                      tem_target_ride=bool(p["editable"]), novo_v7=bool(p["novo"]),
                      delta_ride_max_mm=round(float(np.linalg.norm(p["delta"], axis=1).max()) * 1000, 1),
                      delta_ride_movidos=int((np.linalg.norm(p["delta"], axis=1) > 1e-5).sum())))
res = {"clause": CLAUSE,
       "base": "v6a e0923ecbe5e05d2bed9ab7c9f24ba47dbfc52259c8e10785136d1122654a5e00",
       "prims_dress": prims, "pares_cintura": int(len(pairs)),
       "pares_centro_frontal": int(fc.sum()), "poses": {}}
novo_v = np.concatenate([np.full(len(p["pos"]), p["novo"]) for p in parts])
for pose in POSES:
    posed, _ = posed_union(g, parts, pose)
    d = np.linalg.norm(posed[pairs[:, 0]] - posed[pairs[:, 1]], axis=1) * 1000
    gt = d > 20
    res["poses"][pose] = dict(
        cintura=pair_stats(pairs, allpos, posed, key),
        centro_frontal=pair_stats(pairs, allpos, posed, key, fc),
        gt20_com_fragmento_novo=int((gt & (novo_v[pairs[:, 0]] | novo_v[pairs[:, 1]])).sum()),
        gt20_sem_fragmento_novo=int((gt & ~(novo_v[pairs[:, 0]] | novo_v[pairs[:, 1]])).sum()))
    print(pose, json.dumps(res["poses"][pose]["cintura"], ensure_ascii=False)[:300],
          "gt20 novo/sem", res["poses"][pose]["gt20_com_fragmento_novo"],
          res["poses"][pose]["gt20_sem_fragmento_novo"])
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/diag.json").write_text(json.dumps(res, indent=1, ensure_ascii=False) + "\n")
print("diag ok pares", len(pairs), "fc", int(fc.sum()))
