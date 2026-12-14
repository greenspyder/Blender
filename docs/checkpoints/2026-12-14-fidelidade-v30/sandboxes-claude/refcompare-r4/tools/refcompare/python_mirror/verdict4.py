"""Veredito v4 (CRITERIOS.md, rodada 4). Uso: python3 verdict4.py resumo.json rotulo [caso_ordem]"""
import json, sys
res = json.load(open(sys.argv[1]))
label = sys.argv[2] if len(sys.argv) > 2 else ""
order_case = sys.argv[3] if len(sys.argv) > 3 else "T28_multiplo"
clean = [r for r in res if "limpo" in r["caso"]]
defs = [(r["caso"], d) for r in res for d in r["defeitos"]]
vis = [(c, d) for c, d in defs if d["visibilidade"] == "visivel"]
fn = [f"{c}:{d['defeito']}@{d['regiao']}" for c, d in vis if not d["detectado"]]
C = {}
C["C1 FN entre visíveis = 0"] = (not fn, f"{len(vis)-len(fn)}/{len(vis)} visíveis detectados; FN: {fn}")
fp = sum(r["falsos_positivos"] for r in res)
C["C2 FP = 0"] = (fp == 0, f"FP = {fp}; detalhe: {[x for r in res for x in r['fp_detalhe']]}")
o = next((r for r in res if r["caso"] == order_case), None)
if o:
    vd = [d for d in o["defeitos"] if d["visibilidade"] == "visivel"]
    got = [d["defeito"] for d in sorted([d for d in vd if d["detectado"]], key=lambda d: d["rank"])]
    orc = [d["defeito"] for d in sorted(vd, key=lambda d: -d["oracle_impact"])]
    C["C3 ordenação (visíveis)"] = (got == orc, f"obtida {got}, oráculo {orc}")
if clean:
    al = [a for r in clean for a in r["alinhamento"].values()]
    C["C4 alinhamento"] = (all(a["trans_px"] <= 0.5 and a["escala_pct"] <= 0.5 and a["rot_graus"] <= 0.2 for a in al),
                           "pior: {:.3f} px, {:.3f} %, {:.3f}°".format(max(a["trans_px"] for a in al),
                           max(a["escala_pct"] for a in al), max(a["rot_graus"] for a in al)))
tok = sum(1 for _, d in vis if d["tipo_ok"])
wrong = [c + ":" + str(d["tipo"]) + "≠" + d["esperado"] for c, d in vis if not d["tipo_ok"]]
C["C5 tipo ≥ 80 % (visíveis)"] = (not vis or tok / len(vis) >= 0.8, f"{tok}/{len(vis)}; errados: {wrong}")
dr = [(r["caso"], r["direcao_ok"]) for r in res if r.get("direcao_exigida")]
C["C6 direção (visíveis)"] = (all(v for _, v in dr), str(dr))
sf = [(r["caso"], x) for r in res for x in r["secundarios_falsos_restantes"]]
sb = sum(len(r["secundarios_falsos_antes"]) for r in res)
C["C8 secundários falsos restantes = 0"] = (not sf, f"antes da supressão: {sb}; restantes: {len(sf)} {sf}")
cm = max((max(r["ew_max"].values()) for r in clean), default=0.0)
lines = [f"# Veredito {label}", "", "| Critério | Resultado | Detalhe |", "|---|---|---|"]
for k, (ok, det) in C.items():
    lines.append(f"| {k} | {'PASSA' if ok else 'NÃO PASSA'} | {det} |")
if clean:
    lines.append(f"| margem caso limpo (≤ 0,02) | {'OK' if cm <= 0.02 else 'LIMIAR INVÁLIDO'} | {cm:.4f} |")
allok = all(ok for ok, _ in C.values()) and (not clean or cm <= 0.02)
lines += ["", "Visibilidade (oráculo, pico e_w): " + "; ".join(
    f"{c}:{d['defeito']}@{d['regiao']}={d['oraculo_pico']} ({d['visibilidade']}, {'detectado' if d['detectado'] else 'não detectado'})"
    for c, d in defs), "", f"Suprimidos que eram defeito próprio: {[(r['caso'], x) for r in res for x in r['suprimidos_que_eram_proprios']]}",
    "", f"**Veredito: {'PASSA' if allok else 'NÃO PASSA'}** (pela letra)"]
print("\n".join(lines))
