#!/usr/bin/env python3
"""Rodada de paridade só com a réplica (quando não há engine): escada de isolamento em C_F2_v3,
réplica double × réplica float32 (emulando real_t do Godot), determinismo (double × double) e teste de sensibilidade.
Uso: python3 parity/run_parity_replica.py   (precisa gcc). Saídas em parity/out/.
"""
import json, os, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "ref_port"))
import run_reference_port as R  # noqa: E402

OUT = os.path.join(ROOT, "parity", "out")
SRC = os.path.join(ROOT, "ref_port", "hairref.c")
BIN = {"double": os.path.join(ROOT, "ref_port", "hairref"), "float32": os.path.join(ROOT, "ref_port", "hairref_f32")}


def params(cfg_name, out_csv, rung, trace_path, trace_until):
    cfgs = json.load(open(os.path.join(ROOT, "config", "configs.json")))
    scen = json.load(open(os.path.join(ROOT, "config", "scenario.json")))
    c = cfgs["common"]
    lines = ["common %d %g %g %g %g %g %g %d" % (c["substeps"], c["gravity"], c["r_hit"], c["r_vis"], c["guard_x"], c["guard_y"], c["guard_z"], c["physics_hz"]),
             "duration %g" % scen["duration"]]
    for t, p in scen["keys"]:
        P = scen["poses"][p]
        lines.append("key %g %g %g %g" % (t, P["torso_deg"], P["head_deg"], P["hip_y"]))
    s = scen["shake"]
    lines.append("shake %g %g %g %g %g" % (s["start"], s["end"], s["yaw_deg"], s["hz"], s["ramp"]))
    cf = cfgs["configs"][cfg_name]
    lm = cfgs["strand_models"][cf["long"]]
    bm = lm if cf["bangs"] == "same" else cfgs["bang_models"][cf["bangs"]]
    lines += [R.model_line("long", lm), R.model_line("bang", bm), "run 0 60 1 %s" % out_csv,
              "parity %d %d %d %d %g %s" % (-1 if rung["collide"] else 0, -1 if rung["guard"] else 0, rung["inelastic"], rung["mask"], trace_until, trace_path)]
    return "\n".join(lines) + "\n"


def run(impl, cfg, rung, tag=None, env=None):
    d = os.path.join(OUT, tag or impl, rung["id"])
    os.makedirs(d, exist_ok=True)
    csv_p = os.path.join(d, "%s_r60_s1.csv" % cfg)
    tr_p = os.path.join(d, "%s.trace.csv" % cfg)
    pf = os.path.join(d, "params.txt")
    open(pf, "w").write(params(cfg, csv_p, rung, tr_p, TOL["trace_until_s"]))
    e = dict(os.environ)
    if env:
        e.update(env)
    subprocess.check_call([BIN[impl], pf], env=e, stdout=subprocess.DEVNULL)
    return csv_p, tr_p


TOL = json.load(open(os.path.join(ROOT, "parity", "tolerances.json")))


def main():
    subprocess.check_call(["gcc", "-O2", "-ffp-contract=off", "-o", BIN["double"], SRC, "-lm"])
    subprocess.check_call(["gcc", "-O2", "-ffp-contract=off", "-DREAL_FLOAT", "-o", BIN["float32"], SRC, "-lm"])
    cfg = TOL["reference_config"]
    legacy = {"HAIRREF_LEGACY_INELASTIC": "1"}
    for rung in TOL["ladder"]:
        for impl in ("double", "float32"):
            run(impl, cfg, rung)                                   # gatilho inelástico corrigido (padrão)
            run(impl, cfg, rung, tag=impl + "_legacy", env=legacy)  # gatilho antigo (reproduz v3–v5)
        print("ok", rung["id"])
    ref = [r for r in TOL["ladder"] if r["id"] == "L6_referencia"][0]
    run("double", cfg, ref, tag="double_repeat")                                   # determinismo
    run("double", cfg, ref, tag="double_perturb_1e-9", env={"HAIRREF_PERTURB_M": "1e-9"})  # sensibilidade
    free = [r for r in TOL["ladder"] if r["id"] == "L0_voo_livre"][0]
    run("double", cfg, free, tag="double_perturb_1e-9", env={"HAIRREF_PERTURB_M": "1e-9"})
    run("float32", cfg, ref, tag="float32_perturb_1e-6", env={"HAIRREF_PERTURB_M": "1e-6"})  # sensibilidade em float32 (corrigido)
    print("ok extras")
    return 0


if __name__ == "__main__":
    sys.exit(main())
