#!/usr/bin/env python3
"""Gera parity/out/PARITY_REPORT.md a partir do que existir em parity/out/:
  double/, float32/, double_legacy/, float32_legacy/ (réplica) e godot/, godot_legacy/ (engine, via tools/run_parity_godot.sh).
Uso: python3 parity/report.py [--gate]   (--gate: código de saída 0 só se godot L6 corrigido tiver paridade de métricas finais
com a réplica double E com a réplica float32)
"""
import json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "parity"))
import compare_metrics as CM  # noqa: E402
import compare_traces as CT  # noqa: E402

OUT = os.path.join(ROOT, "parity", "out")
TOL = json.load(open(os.path.join(ROOT, "parity", "tolerances.json")))
CFG = TOL["reference_config"]


def paths(impl, rung):
    d = os.path.join(OUT, impl, rung)
    return os.path.join(d, "%s_r60_s1.csv" % CFG), os.path.join(d, "%s.trace.csv" % CFG)


def pair_rows(a, b, title):
    L = ["### %s" % title, "", "| degrau | 1º passo > 1e-5 m | 1ª divergência > 1 mm | 1ª diferença de contato | máx |Δx| | métricas finais |",
         "|---|---|---|---|---|---|"]
    any_row = False
    for rung in [r["id"] for r in TOL["ladder"]]:
        ca, ta = paths(a, rung)
        cb, tb = paths(b, rung)
        if not (os.path.exists(ta) and os.path.exists(tb)):
            continue
        any_row = True
        t = CT.compare(ta, tb)
        m = CM.compare(ca, cb)
        f = lambda d: "—" if d is None else "tick %d, mecha %d k%d (col %d/%d)" % (d["tick"], d["strand"], d["k"], d["A"]["col"], d["B"]["col"])
        L.append("| %s | %s | %s | %s | %.2g m | %s |" % (rung, f(t["first_step_divergence"]), f(t["first_macro_divergence"]),
                                                         f(t["first_contact_topology_difference"]), t["max_dx_overall_m"],
                                                         "PARIDADE" if m["parity"] else "DIVERGE (" + ", ".join(x["metric"] for x in m["rows"] if not x["ok"]) + ")"))
    return L + [""] if any_row else []


def metric_table(a, b, la, lb):
    ca, _ = paths(a, "L6_referencia")
    cb, _ = paths(b, "L6_referencia")
    if not (os.path.exists(ca) and os.path.exists(cb)):
        return [], None
    m = CM.compare(ca, cb)
    return ["#### Métricas finais, L6 (%s × %s)" % (la, lb), "", CM.table(m, la, lb), ""], m["parity"]


def main():
    L = ["# Relatório de paridade — %s (gerado por parity/report.py)" % CFG, "",
         "Tolerâncias pré-registradas: parity/tolerances.json (hash em parity/PRE_RUN_HASHES.txt).", ""]
    have_godot = os.path.isdir(os.path.join(OUT, "godot"))
    if not have_godot:
        L += ["> **Engine não executada:** não há parity/out/godot/. Rode tools/run_parity_godot.sh com Godot 4.7.2.", ""]
    L += pair_rows("double", "float32", "Réplica double × réplica float32 (gatilho inelástico corrigido)")
    L += pair_rows("double_legacy", "float32_legacy", "Réplica double × réplica float32 (gatilho antigo — reproduz a divergência)")
    gate = None
    if have_godot:
        L += pair_rows("float32", "godot", "Réplica float32 × engine (corrigido)")
        L += pair_rows("double", "godot", "Réplica double × engine (corrigido)")
        L += pair_rows("float32_legacy", "godot_legacy", "Réplica float32 × engine (gatilho antigo)")
        t1, p1 = metric_table("double", "godot", "réplica double", "engine")
        t2, p2 = metric_table("float32", "godot", "réplica float32", "engine")
        L += t1 + t2
        gate = bool(p1) and bool(p2)
        inv = []
        for r in (30, 120):
            c = os.path.join(OUT, "godot", "L6_referencia_r%d" % r, "%s_r%d_s1.csv" % (CFG, r))
            base, _ = paths("godot", "L6_referencia")
            if os.path.exists(c) and os.path.exists(base):
                m = CM.compare(base, c)
                inv.append("- engine 60 Hz × %d Hz: %s" % (r, "idêntico nas métricas" if m["parity"] else "DIVERGE"))
        if inv:
            L += ["#### Invariância de taxa de render na engine", ""] + inv + [""]
        L += ["**Gate de paridade (engine L6 × réplica double e float32): %s**" % ("PASSA" if gate else "NÃO PASSA"), ""]
    t, _ = metric_table("double", "float32", "réplica double", "réplica float32")
    L += t
    t, _ = metric_table("double_legacy", "float32_legacy", "double (antigo)", "float32 (antigo)")
    L += t
    open(os.path.join(OUT, "PARITY_REPORT.md"), "w").write("\n".join(L) + "\n")
    print("\n".join(L))
    if "--gate" in sys.argv:
        return 0 if gate else 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
