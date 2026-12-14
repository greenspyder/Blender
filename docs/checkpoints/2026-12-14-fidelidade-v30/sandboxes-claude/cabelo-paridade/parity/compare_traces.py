#!/usr/bin/env python3
"""Compara dois rastros por passo (réplica × engine, ou double × float32) e acha o primeiro passo de divergência.
Uso: python3 parity/compare_traces.py A.trace.csv B.trace.csv [--json out.json]
Formato (as duas implementações gravam igual): tick,s,k,x,y,z,vx,vy,vz,cnx,cny,cnz,col,depth
Tolerâncias: parity/tolerances.json (pré-registradas).
"""
import csv, json, math, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOL = json.load(open(os.path.join(ROOT, "parity", "tolerances.json")))["step"]


def load(path):
    rows = {}
    meta = ""
    with open(path) as f:
        for line in f:
            if line.startswith("#"):
                meta += line.strip("# \n") + " "
                continue
            if line.startswith("tick"):
                continue
            p = line.rstrip("\n").split(",")
            rows[(int(p[0]), int(p[1]), int(p[2]))] = [float(v) for v in p[3:12]] + [int(p[12]), float(p[13])]
    return rows, meta.strip()


def compare(a_path, b_path):
    A, ma = load(a_path)
    B, mb = load(b_path)
    keys = sorted(set(A) & set(B))
    missing = len(set(A) ^ set(B))
    ticks = sorted({k[0] for k in keys})
    per_tick = {}
    first = {"step": None, "macro": None, "vel": None, "contact_topology": None, "bit": None}
    for key in keys:
        a, b = A[key], B[key]
        dx = math.dist(a[0:3], b[0:3])
        dv = math.dist(a[3:6], b[3:6])
        t = key[0]
        cur = per_tick.get(t, (0.0, None, 0.0))
        if dx > cur[0]:
            cur = (dx, key, cur[2])
        cur = (cur[0], cur[1], max(cur[2], dv))
        per_tick[t] = cur
        if first["bit"] is None and (a[0:3] != b[0:3]):
            first["bit"] = key
        if a[9] != b[9] and (first["contact_topology"] is None or t < first["contact_topology"][0]):
            first["contact_topology"] = key
    for t in ticks:
        dx, key, dv = per_tick[t]
        if first["step"] is None and dx > TOL["pos_step_tol_m"]:
            first["step"] = key
        if first["macro"] is None and dx > TOL["pos_macro_tol_m"]:
            first["macro"] = key
        if first["vel"] is None and dv > TOL["vel_step_tol_mps"]:
            first["vel"] = key

    def describe(key):
        if key is None:
            return None
        t, s, k = key
        out = {"tick": t, "t_s": round(t / 60.0, 4), "strand": s, "k": k,
               "dx_m": math.dist(A[key][0:3], B[key][0:3]),
               "A": {"pos": A[key][0:3], "vel": A[key][3:6], "cn": A[key][6:9], "col": A[key][9], "depth": A[key][10]},
               "B": {"pos": B[key][0:3], "vel": B[key][3:6], "cn": B[key][6:9], "col": B[key][9], "depth": B[key][10]}}
        prev = (t - 1, s, k)
        if prev in A and prev in B:
            out["prev_tick"] = {"A_col": A[prev][9], "B_col": B[prev][9], "A_depth": A[prev][10], "B_depth": B[prev][10],
                                "dx_m": math.dist(A[prev][0:3], B[prev][0:3])}
        return out

    growth = {}
    for t in [1, 2, 5, 10, 30, 60, 120, 180, 240, 300, 330, 360]:
        if t in per_tick:
            growth[t] = per_tick[t][0]
    res = {"A": a_path, "B": b_path, "A_meta": ma, "B_meta": mb, "ticks": len(ticks), "missing_keys": missing,
           "tolerances": TOL, "first_bit_difference": describe(first["bit"]),
           "first_step_divergence": describe(first["step"]), "first_macro_divergence": describe(first["macro"]),
           "first_velocity_divergence": describe(first["vel"]), "first_contact_topology_difference": describe(first["contact_topology"]),
           "max_dx_by_tick": growth, "max_dx_overall_m": max(v[0] for v in per_tick.values()) if per_tick else 0.0}
    return res


def fmt(d):
    return "nenhum" if d is None else "tick %d (t=%.3f s) mecha %d k%d, |Δx|=%.3g m, colisor A=%d B=%d" % (
        d["tick"], d["t_s"], d["strand"], d["k"], d["dx_m"], d["A"]["col"], d["B"]["col"])


def main():
    res = compare(sys.argv[1], sys.argv[2])
    if "--json" in sys.argv:
        json.dump(res, open(sys.argv[sys.argv.index("--json") + 1], "w"), indent=2)
    growth = res["max_dx_by_tick"]
    print("A:", res["A_meta"], "| B:", res["B_meta"])
    print("  primeira diferença de bit   :", fmt(res["first_bit_difference"]))
    print("  primeiro passo > %.0e m     :" % TOL["pos_step_tol_m"], fmt(res["first_step_divergence"]))
    print("  primeira divergência > %.0e m:" % TOL["pos_macro_tol_m"], fmt(res["first_macro_divergence"]))
    print("  primeira diferença de contato:", fmt(res["first_contact_topology_difference"]))
    print("  max|Δx| por tick:", ", ".join("%d:%.2g" % (t, v) for t, v in growth.items()))
    return 0


if __name__ == "__main__":
    sys.exit(main())
