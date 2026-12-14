#!/usr/bin/env python3
"""Compara results/godot/godot_r2_results.json com results/python_ref/python_ref_r2_results.json."""
import json, os, sys
root = os.path.join(os.path.dirname(__file__), "..")
g = json.load(open(sys.argv[1] if len(sys.argv) > 1 else os.path.join(root, "results/godot/godot_r2_results.json")))
p = json.load(open(sys.argv[2] if len(sys.argv) > 2 else os.path.join(root, "results/python_ref/python_ref_r2_results.json")))
print("D recomendado  godot:", g["D_diagnostico"]["_veredito"], " python:", p["D_diagnostico"]["_veredito"])
for mk in ("loA", "hiA"):
    for v in ("euclidiano", "pose_ref", "visibilidade"):
        a, b = g["D_diagnostico"][mk][v], p["D_diagnostico"][mk][v]
        print(f"  {mk} {v:12s} prec {a['precisao']:.3f}/{b['precisao']:.3f}  FPverdade {a['fp_verdade']}/{b['fp_verdade']}  passa {a['passa']}/{b['passa']}")
print("T recomendado  godot:", g["T_transferencia"]["_veredito"]["recomendado"], " python:", p["T_transferencia"]["_veredito"]["recomendado"])
for n, v in p["T_transferencia"]["_veredito"]["pior_deform_cm"].items():
    gv = g["T_transferencia"]["_veredito"]
    print(f"  {n:24s} def {gv['pior_deform_cm'][n]:.3f}/{v:.3f}  costura {gv['pior_costura_cm'][n]:.3f}/{p['T_transferencia']['_veredito']['pior_costura_cm'][n]:.3f}  peso {gv['pior_peso_medio'][n]:.4f}/{p['T_transferencia']['_veredito']['pior_peso_medio'][n]:.4f}")
print("R regressão godot/python:", g["R_regressao"]["passa"], p["R_regressao"]["passa"])
if "C6_corrida_60s" in g: print("C6:", json.dumps(g["C6_corrida_60s"], ensure_ascii=False))
