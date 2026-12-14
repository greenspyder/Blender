"""Aplica C1–C7 de CRITERIOS.md a um resumo JSON. Uso: python3 verdict.py resumo.json [rotulo] [caso_ordem] [ordem_esperada]"""
import json, sys
res = json.load(open(sys.argv[1]))
label = sys.argv[2] if len(sys.argv) > 2 else ""
order_case = sys.argv[3] if len(sys.argv) > 3 else "T7_multiplo"
order_exp = sys.argv[4].split(",") if len(sys.argv) > 4 else ["massa", "vinco", "farpa"]
clean = [r for r in res if "limpo" in r["caso"]]
defs = [(r["caso"], d) for r in res for d in r["defeitos"]]
fn = [(c, d) for c, d in defs if not d["detectado"]]
fp = sum(r["falsos_positivos"] for r in res)  # caso limpo: toda discrepância já é FP
C = {}
C["C1 falso negativo = 0"] = (len(fn) == 0, f"{len(defs)-len(fn)}/{len(defs)} detectados; FN: {[f'{c}:{d['defeito']}@{d['regiao']}' for c, d in fn]}")
C["C2 falso positivo = 0"] = (fp == 0, f"FP = {fp} (limpos: {[r['discrepancias'] for r in clean]})")
o = next((r for r in res if r["caso"] == order_case), None)
if o:
    got = [d for d in o["defeitos"] if d["detectado"]]
    got_order = [d["defeito"] for d in sorted(got, key=lambda d: d["rank"])]
    orc = [d["defeito"] for d in sorted(o["defeitos"], key=lambda d: -d["oracle_impact"])]
    if order_exp == ["oraculo"]:
        order_exp = orc
    ok = got_order == order_exp and orc == order_exp and len(got) == len(order_exp)
    C["C3 ordenação"] = (ok, f"obtida {got_order}, oráculo {orc}, esperada {order_exp}")
al = [(r["caso"], v) for r in clean for v in r["alinhamento"].values()]
ok4 = all(a["trans_px"] <= 0.5 and a["escala_pct"] <= 0.5 and a["rot_graus"] <= 0.2 for _, a in al)
C["C4 alinhamento"] = (ok4, "pior: trans {:.3f} px, escala {:.3f} %, rot {:.3f}°".format(
    max(a["trans_px"] for _, a in al), max(a["escala_pct"] for _, a in al), max(a["rot_graus"] for _, a in al)))
tok = sum(1 for _, d in defs if d["tipo_ok"])
C["C5 tipo ≥ 80 %"] = (tok / max(len(defs), 1) >= 0.8, f"{tok}/{len(defs)} = {100*tok/max(len(defs),1):.0f} %")
dr = [(r["caso"], r["direcao_ok"]) for r in res if "direcao_ok" in r]
C["C6 direção"] = (all(v for _, v in dr), str(dr))
v15 = [d for r in res if "vinco15" in r["caso"] for d in r["defeitos"]]
if v15:
    C["C7 vinco 15 px"] = (all(d["detectado"] for d in v15), str([d["detectado"] for d in v15]))
cm = max(max(r["ew_max"].values()) for r in clean)
lines = [f"# Veredito {label}", "", "| Critério | Resultado | Detalhe |", "|---|---|---|"]
for k, (ok, det) in C.items():
    lines.append(f"| {k} | {'PASSA' if ok else 'NÃO PASSA'} | {det} |")
lines.append(f"| margem caso limpo (max e_w ≤ 0,02) | {'OK' if cm <= 0.02 else 'LIMIAR INVÁLIDO'} | max e_w limpo = {cm:.4f} |")
allok = all(ok for ok, _ in C.values()) and cm <= 0.02
lines += ["", f"**Veredito: {'PASSA' if allok else 'NÃO PASSA'}** (pela letra; todos os critérios precisam passar)",
          "", f"Taxas: FN = {len(fn)}/{len(defs)}; FP = {fp} discrepâncias espúrias em {len(res)} casos "
          f"({len(clean)} limpos)."]
print("\n".join(lines))
