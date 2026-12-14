#!/usr/bin/env python3
"""Compara bench Godot com a referência Python (regra de decisão 2).
Uso: python3 tools/compare_runs.py results/ref_metrics.json results/godot_config2_metrics.json"""
import json, sys
ref, god = (json.load(open(p)) for p in sys.argv[1:3])
ok = True
for key, tol in [("lag_equiv_s", .10), ("alpha_transition_0to1_s", .10), ("dv_ratio", .10), ("jerk_ratio", .10)]:
    r, g = ref[key], god[key]; rel = abs(g - r) / max(abs(r), 1e-12); good = rel <= tol; ok &= good
    print(f"{key:28s} ref={r:.4g} godot={g:.4g} dif={rel*100:.1f}% {'OK' if good else 'FORA'}")
for key in ("tier_switches_hysteresis", "envelope_violation_ticks"):
    d = abs(ref[key] - god[key]); good = d <= 1; ok &= good
    print(f"{key:28s} ref={ref[key]} godot={god[key]} {'OK' if good else 'FORA'}")
crit = all(v["pass"] for v in god["criteria"].values())
print("Godot C1–C10:", "todos passam" if crit else "há reprovação:", [k for k, v in god["criteria"].items() if not v["pass"]])
print("CONCORDÂNCIA:", "OK" if ok else "FORA DA TOLERÂNCIA"); sys.exit(0 if ok and crit else 1)
