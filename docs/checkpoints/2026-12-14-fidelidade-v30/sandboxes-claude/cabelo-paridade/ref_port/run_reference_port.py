#!/usr/bin/env python3
"""Roda a porta de referência em C para todas as configurações e taxas, gravando em results/reference_port/.
Uso: python3 ref_port/run_reference_port.py [pasta_saida_relativa] [config ...]   (precisa gcc)
   ex.: python3 ref_port/run_reference_port.py results/reference_port
"""
import json, os, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "results", "reference_port")
BIN = os.path.join(ROOT, "ref_port", "hairref")


def model_line(which, m):
    is_vrm = m["model"] == "vrm"
    return "model %s %d %g %g %d %g %g %d %g %g %d %g %g %g %d %g %d %d %d %d %d %g" % (
        which, 0 if is_vrm else 1, m.get("f_root", 0), m.get("f_tip", 0), m.get("spring_segments", -1),
        m.get("zeta", 0), m.get("drag", 0), 1 if m.get("collide", False) else 0, m.get("cone_deg", 0),
        m.get("asym", 1.0), 1 if m.get("guard", False) else 0,
        m.get("vrm_stiffness", 0), m.get("vrm_drag", 0), m.get("vrm_gravity_power", 0),
        m.get("slide_iters", 0), m.get("kink_deg", 0), 1 if m.get("damp_ref", "parent") == "root" else 0,
        1 if m.get("inelastic", False) else 0, 1 if m.get("kink_in_slide", False) else 0,
        1 if m.get("rest_predrape", False) else 0, 1 if m.get("crease_fillers", False) else 0, m.get("inertia_alpha", 0.0))


def main():
    global OUT
    cfgs = json.load(open(os.path.join(ROOT, "config", "configs.json")))
    scen = json.load(open(os.path.join(ROOT, "config", "scenario.json")))
    src = os.path.join(ROOT, "ref_port", "hairref.c")
    global BIN
    real = os.environ.get("REF_REAL", "double")   # "float32" emula o real_t do Godot (-DREAL_FLOAT)
    flags = ["-DREAL_FLOAT"] if real == "float32" else []
    if real == "float32":
        BIN = BIN + "_f32"
    subprocess.check_call(["gcc", "-O2", "-ffp-contract=off"] + flags + ["-o", BIN, src, "-lm"])
    only60 = os.environ.get("REF_ONLY60") == "1"
    c = cfgs["common"]
    base = ["common %d %g %g %g %g %g %g %d" % (c["substeps"], c["gravity"], c["r_hit"], c["r_vis"],
                                                 c["guard_x"], c["guard_y"], c["guard_z"], c["physics_hz"]),
            "duration %g" % scen["duration"]]
    for t, p in scen["keys"]:
        P = scen["poses"][p]
        base.append("key %g %g %g %g" % (t, P["torso_deg"], P["head_deg"], P["hip_y"]))
    s = scen["shake"]
    base.append("shake %g %g %g %g %g" % (s["start"], s["end"], s["yaw_deg"], s["hz"], s["ramp"]))
    only = set(sys.argv[2:]) if len(sys.argv) > 2 else None
    if len(sys.argv) > 1:
        OUT = os.path.join(ROOT, sys.argv[1])
    os.makedirs(OUT, exist_ok=True)
    jobs = []
    for name, cf in cfgs["configs"].items():
        if only and name not in only:
            continue
        for r in ([60] if only60 else cfgs["render_rates"]):
            jobs.append((name, cf, r, 1))
    for name in ([] if only60 else cfgs["cost_scaling"]["configs"]):
        if only and name not in only:
            continue
        for sc in cfgs["cost_scaling"]["scales"]:
            if sc != 1:
                jobs.append((name, cfgs["configs"][name], 60, sc))
    for name, cf, r, sc in jobs:
        lm = cfgs["strand_models"][cf["long"]]
        bm = lm if cf["bangs"] == "same" else cfgs["bang_models"][cf["bangs"]]
        out = os.path.join(OUT, "%s_r%d_s%d.csv" % (name, r, sc))
        lines = base + [model_line("long", lm), model_line("bang", bm),
                        "run %d %d %d %s" % (0 if cf.get("loop", "physics") == "physics" else 1, r, sc, out)]
        pf = out + ".params.txt"
        open(pf, "w").write("\n".join(lines) + "\n")
        subprocess.check_call([BIN, pf], stdout=subprocess.DEVNULL)
        meta = {"source": "reference_port_c_" + real, "real_precision": real, "config": name, "rate": r, "scale": sc,
                "loop": cf.get("loop", "physics"),
                "warning": "Porta de referencia em C (double). Nao e Godot: CPU nao representativa; float32 do Godot pode diferir."}
        json.dump(meta, open(out[:-4] + ".meta.json", "w"), indent=2)
        os.remove(pf)


if __name__ == "__main__":
    sys.exit(main())
