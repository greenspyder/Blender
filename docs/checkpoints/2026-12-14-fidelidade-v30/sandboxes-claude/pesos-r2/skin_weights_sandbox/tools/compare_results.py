#!/usr/bin/env python3
"""Compara results/godot/godot_results.json com results/python_ref/python_ref_results.json.
Uso: python3 tools/compare_results.py [godot.json] [python.json]
Imprime vereditos lado a lado e as maiores diferenças numéricas (esperado: pequenas;
Godot usa Vector3 float32, a réplica usa float64)."""
import json, sys, os
root = os.path.join(os.path.dirname(__file__), "..")
g = json.load(open(sys.argv[1] if len(sys.argv) > 1 else os.path.join(root, "results/godot/godot_results.json")))
p = json.load(open(sys.argv[2] if len(sys.argv) > 2 else os.path.join(root, "results/python_ref/python_ref_results.json")))
def ver(d, k): return d.get(k, {}).get("_veredito", d.get(k, {}).get("passa"))
for k in ["E1_transferencia", "E2_suavizacao", "E3_limites", "E5_twist"]:
    print(k, "\n  godot :", json.dumps(ver(g, k), ensure_ascii=False), "\n  python:", json.dumps(ver(p, k), ensure_ascii=False))
print("E4 passa godot/python:", g["E4_diagnostico"]["passa"], p["E4_diagnostico"]["passa"],
      "| FP verdade:", g["E4_diagnostico"]["falsos_positivos_verdade"], p["E4_diagnostico"]["falsos_positivos_verdade"])
if "C6_corrida_60s" in g: print("C6:", json.dumps(g["C6_corrida_60s"], ensure_ascii=False))
diffs = []
def walk(a, b, path):
    if isinstance(a, dict) and isinstance(b, dict):
        for k in a:
            if k in b: walk(a[k], b[k], path + "/" + str(k))
    elif isinstance(a, (int, float)) and isinstance(b, (int, float)) and not isinstance(a, bool):
        diffs.append((abs(a - b), path, a, b))
for k in ["E1_transferencia", "E2_suavizacao", "E3_limites", "E4_diagnostico", "E5_twist"]:
    walk(g[k], p[k], k)
diffs = [d for d in diffs if "tempo" not in d[1]]
diffs.sort(reverse=True)
print("\nMaiores diferenças numéricas (sem tempos):")
for d in diffs[:15]: print(f"  {d[0]:.5g}  {d[1]}  godot={d[2]} python={d[3]}")
