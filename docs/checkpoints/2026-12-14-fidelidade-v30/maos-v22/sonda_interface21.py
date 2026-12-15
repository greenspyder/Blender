#!/usr/bin/env python3
"""Sonda offline interface bracos21 (fechou durante render v22; na
coleta/build sem DONE+REL+folha = interface build/render foi bracos20
sem empilhar). Audita banda_t/metric dos dicts BE/BF/BG sobre
formaA/thumbA/thumbB, sem presumir candidata."""
import sys, json, hashlib
sys.path.insert(0, '/home/hatch/workspace/scratch/maos-v22-2026-12-14')
from lib22 import *
B21A = "/home/hatch/workspace/scratch/titjob-bracos-v21-2026-12-14"
EXTRA = {f"bracos21{op}": json.load(open(f"{B21A}/proj/dicts/depois_bracosOP{op}v21.json"))
         for op in ["BE", "BF", "BG"]}
out = {"clausula": CLAUSE,
 "bracos21_relatorio_sha256": "13dbf1a77220e4eafda23878d6024587765527e168a6d67e0f8e2c5f9d2c1f2d",
 "bracos21_checkpoint_sha256": "10eb2025c5d95bb2d18d0c7e727079793ba44c7dfaa5718ffc3fcd60eeec956b",
 "bracos21_folha_principal_sha256": "1c2b6f5816de88cf435193de091b3f816d095a272c0fc92be59c58183a53f9de",
 "dicts_sha256": {k: hashlib.sha256(open(f"{B21A}/proj/dicts/depois_bracosOP{k[-2:]}v21.json", 'rb').read()).hexdigest() for k in EXTRA},
 "nota": "fechou durante render v22; build/render interface = bracos20 (coleta sem DONE); sonda offline sem empilhar, candidata nao presumida",
 "variants": {}}
for name in ["formaA", "thumbA", "thumbB"]:
    z = np.load(f"{B22}/v22_{name}.npz"); P, J, W, tri = z["pos"], z["Jn"], z["Wn"], z["tri"]
    set_tri(tri)
    aud, _ = audit(J, W, P, tri, dicts_extra=EXTRA)
    out["variants"][name] = {k: {"banda_t": aud[k]["banda_t"], "metric": aud[k]["metric"]} for k in EXTRA}
    print(name, {k: aud[k]["banda_t"][0] for k in EXTRA}, flush=True)
json.dump(out, open(f"{B22}/interface_bracos21.json", "w"), indent=1)
print("done sonda21")
