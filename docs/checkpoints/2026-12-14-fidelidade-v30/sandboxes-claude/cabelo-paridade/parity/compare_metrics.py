#!/usr/bin/env python3
"""Compara métricas finais de duas execuções da MESMA configuração (CSV de métricas por tick, mesmo formato nas duas
implementações) contra as tolerâncias pré-registradas em parity/tolerances.json.
Uso: python3 parity/compare_metrics.py A.csv B.csv [rótulo_A rótulo_B]
"""
import json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
import analyze  # noqa: E402

TOL = json.load(open(os.path.join(ROOT, "parity", "tolerances.json")))
KEYS = ["pen_max_mm", "kink_max_deg", "free_tip_max_deg", "settle_max_s", "overshoot_max", "jitter_rms_mm",
        "eye_frames_fraction", "eye_settled_max", "bang_motion_mm", "swing_long_mm"]


def compare(a_csv, b_csv):
    A = analyze.analyze_run(a_csv)
    B = analyze.analyze_run(b_csv)
    rows, ok_all = [], True
    for k in KEYS:
        a, b = A[k], B[k]
        if k in TOL["final_metrics_abs"]:
            tol = TOL["final_metrics_abs"][k]
            d = abs(a - b) if (a == a and b == b and abs(a) != float("inf") and abs(b) != float("inf")) else (0.0 if a == b else float("inf"))
            ok = d <= tol
            tol_s = "±%g" % tol
        else:
            tol = TOL["final_metrics_rel"][k]
            d = abs(a - b) / max(abs(a), 1e-12)
            ok = d <= tol
            tol_s = "±%g%%" % (tol * 100)
        ok_all &= ok
        rows.append({"metric": k, "A": a, "B": b, "diff": d, "tol": tol_s, "ok": ok})
    return {"parity": ok_all, "rows": rows}


def table(res, la="A", lb="B"):
    L = ["| métrica | %s | %s | dif. | tolerância | ok |" % (la, lb), "|---|---|---|---|---|---|"]
    for r in res["rows"]:
        L.append("| %s | %.4g | %.4g | %.3g | %s | %s |" % (r["metric"], r["A"], r["B"], r["diff"], r["tol"], "✓" if r["ok"] else "✗"))
    L.append("")
    L.append("**Paridade das métricas finais: %s**" % ("SIM" if res["parity"] else "NÃO"))
    return "\n".join(L)


if __name__ == "__main__":
    res = compare(sys.argv[1], sys.argv[2])
    la = sys.argv[3] if len(sys.argv) > 3 else "A"
    lb = sys.argv[4] if len(sys.argv) > 4 else "B"
    print(table(res, la, lb))
    sys.exit(0 if res["parity"] else 1)
