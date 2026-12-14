"""Varreduras de sensibilidade (caracterização, não veredito). Só vista frontal, câmera T0a."""
import json, sys
import numpy as np
import figure as fg, compare as cp, selftest as st
CAM = st.CAM_T0a
YR, aR, lR = fg.render("frente")
def run(defs, region):
    YC, aC, lC = fg.render("frente", defs, CAM)
    R = cp.analyze_view(YR, aR, lR, YC, aC, lC)
    hit = [b for b in R["blobs"] if b["region"] == region]
    YCo, aCo, _ = fg.render("frente", defs)
    _, ewo = cp.error_map(YR, aR, YCo, aCo)
    return dict(detectado=bool(hit), tipo=hit[0]["type"] if hit else None,
                pico=round(max([b["peak"] for b in hit], default=0.0), 3), oraculo_pico=round(float(ewo.max()), 3),
                outros_blobs=len(R["blobs"]) - len(hit))
out = {}
out["vinco_comprimento_px (barriga, prof. 0,35)"] = {L: run([st.vinco(5, 110, 222, 110 + L, 222)], 5) for L in (4, 6, 8, 10, 12, 15)}
out["vinco_profundidade (15 px, barriga)"] = {d: run([dict(st.vinco(5, 110, 222, 125, 222), depth=d)], 5) for d in (0.05, 0.08, 0.12, 0.2, 0.35)}
out["farpa_silhueta_px (coxa E, base 2)"] = {L: run([st.farpa(8, 330, "dir", L, 2.0)], 8) for L in (1.0, 2.0, 3.0, 4.0, 6.0)}
out["farpa_pele_sobre_pele_px (peito E -> tronco)"] = {L: run([st.farpa(3, 175, "esq", L, 2.0)], 3) for L in (3.0, 5.0, 8.0, 12.0)}
out["massa_menor_coxaD_fator (raios x/z)"] = {k: run([dict(kind="massa", label=9, sx=k, sy=1.0, sz=k)], 9) for k in (0.99, 0.98, 0.97, 0.96, 0.95, 0.93, 0.9)}
out["massa_menor_bracoE_fator (raios x/z)"] = {k: run([dict(kind="massa", label=10, sx=k, sy=1.0, sz=k)], 10) for k in (0.95, 0.9, 0.85, 0.8, 0.75)}
out["desloca_nadega... (frente) peitoD dx px"] = {d: run([dict(kind="desloca", label=4, dx=-d, dy=0.0)], 4) for d in (0.5, 1.0, 1.5, 2.0, 3.0)}
json.dump(out, open(sys.argv[1], "w"), ensure_ascii=False, indent=1, default=str)
for k, v in out.items():
    print(k)
    for x, r in v.items(): print("   ", x, r)
