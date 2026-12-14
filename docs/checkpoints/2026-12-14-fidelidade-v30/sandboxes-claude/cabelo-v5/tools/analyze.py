#!/usr/bin/env python3
"""Analisador comum (Godot e porta de referência). Só biblioteca padrão.
Uso: python3 tools/analyze.py results/godot   |   python3 tools/analyze.py results/reference_port
Lê config/thresholds.json e config/scenario.json, aplica os critérios de THRESHOLDS.md pela letra,
grava summary.json e summary.md na pasta de resultados.
"""
import csv, glob, json, math, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TH = json.load(open(os.path.join(ROOT, "config", "thresholds.json")))
SC = json.load(open(os.path.join(ROOT, "config", "scenario.json")))
CF = json.load(open(os.path.join(ROOT, "config", "configs.json")))
_PRE = os.path.join(ROOT, "config", "v5_prereg.json")
V5 = json.load(open(_PRE)) if os.path.exists(_PRE) else None


def windows():
    keys = SC["keys"]
    trans = [(keys[i][0], keys[i + 1][0]) for i in range(len(keys) - 1) if keys[i][1] != keys[i + 1][1]]
    sh0 = SC["shake"]["start"]
    holds = []  # (inicio, fim, transição_inicio ou None)
    ends = [0.0] + [b for _, b in trans]
    starts_next = [a for a, _ in trans] + [SC["duration"]]
    for i, hs in enumerate(ends):
        he = starts_next[i]
        if hs < sh0 < he:
            he = sh0
        ts = trans[i - 1][0] if i > 0 else None
        holds.append((hs, he, ts))
    return trans, holds


def load(path):
    with open(path) as f:
        r = csv.reader(f)
        hdr = next(r)
        rows = [[float(v) for v in row] for row in r if row]
    idx = {h: i for i, h in enumerate(hdr)}
    tip_cols = [h for h in hdr if h.startswith("tip") and h.endswith("_x")]
    strands = [(h[:-2], h.split("_")[1] == "b") for h in tip_cols]
    return hdr, idx, rows, strands


def tips_of(row, idx, strands):
    return [(row[idx[s + "_x"]], row[idx[s + "_y"]], row[idx[s + "_z"]]) for s, _ in strands]


def dist(a, b):
    return math.sqrt(sum((a[i] - b[i]) ** 2 for i in range(3)))


def mean_tips(rows, idx, strands, t0, t1):
    sel = [tips_of(r, idx, strands) for r in rows if t0 < r[0] <= t1 + 1e-9]
    if not sel:
        return None
    n = len(sel)
    return [tuple(sum(s[k][j] for s in sel) / n for j in range(3)) for k in range(len(strands))]


def analyze_run(path):
    hdr, idx, rows, strands = load(path)
    trans, holds = windows()
    T = [r[0] for r in rows]
    res = {"rows": len(rows), "t_end": T[-1] if T else 0}
    res["explosion"] = any((r[idx["max_dist_m"]] > TH["explosion_dist_m"]) or math.isnan(r[idx["max_dist_m"]]) for r in rows)
    res["pen_max_mm"] = max(r[idx["max_pen_mm"]] for r in rows)
    res["kink_max_deg"] = max(r[idx["max_kink_deg"]] for r in rows)
    res["stretch_max_pct"] = max(r[idx["max_stretch_pct"]] for r in rows)
    sw = TH["settled_window_s"]
    settled = lambda t: any(he - sw < t <= he for hs, he, _ in holds)
    res["free_tip_max_deg"] = max([r[idx["max_free_tip_deg"]] for r in rows if settled(r[0])] or [0.0])
    res["eye_settled_max"] = int(max([r[idx["eye_samples"]] for r in rows if settled(r[0])] or [0]))
    res["eye_frames_fraction"] = sum(1 for r in rows if r[idx["eye_samples"]] > 0) / len(rows)
    # movimento da franja
    w0, w1 = TH["bang_motion_window"]
    bang_ids = [i for i, (_, b) in enumerate(strands) if b]
    seg = [tips_of(r, idx, strands) for r in rows if w0 <= r[0] <= w1]
    mot = 0.0
    for b in bang_ids:
        lo = [min(s[b][j] for s in seg) for j in range(3)]
        hi = [max(s[b][j] for s in seg) for j in range(3)]
        mot = max(mot, dist(lo, hi))
    res["bang_motion_mm"] = mot * 1000.0
    # C8 (v5, aditivo): balanço natural das mechas longas no balanço de cabeça — mediana da diagonal da caixa envolvente
    long_ids = [i for i, (_, b) in enumerate(strands) if not b]
    ext = []
    for k in long_ids:
        lo = [min(s[k][j] for s in seg) for j in range(3)]
        hi = [max(s[k][j] for s in seg) for j in range(3)]
        ext.append(dist(lo, hi) * 1000.0)
    ext.sort()
    res["swing_long_mm"] = (ext[len(ext) // 2] if len(ext) % 2 else 0.5 * (ext[len(ext) // 2 - 1] + ext[len(ext) // 2])) if ext else 0.0
    # velocidades das pontas por linha
    tipsall = [tips_of(r, idx, strands) for r in rows]
    speed = [0.0] + [max(dist(tipsall[i][k], tipsall[i - 1][k]) for k in range(len(strands))) / (T[i] - T[i - 1]) for i in range(1, len(rows))]
    settles = []
    for hs, he, _ in holds:
        found = None
        ids = [i for i, t in enumerate(T) if hs <= t <= he]
        for a in ids:
            if T[a] + TH["settle_hold_s"] > he:
                break
            ok = all(speed[j] < TH["settle_speed_mps"] for j in ids if T[a] <= T[j] <= T[a] + TH["settle_hold_s"])
            if ok:
                found = T[a] - hs
                break
        settles.append({"hold": [hs, he], "settle_s": found if found is not None else float("inf")})
    res["settle"] = settles
    res["settle_max_s"] = max(s["settle_s"] for s in settles)
    # overshoot
    ovs = []
    for hs, he, ts in holds:
        if ts is None:
            continue
        pre_ok = any(h0 <= ts - TH["overshoot_pre_s"] and ts <= h1 + 1e-9 for h0, h1, _ in holds)
        if not pre_ok:
            continue
        p0 = mean_tips(rows, idx, strands, ts - TH["overshoot_pre_s"], ts)
        p1 = mean_tips(rows, idx, strands, he - TH["final_window_s"], he)
        worst = 0.0
        for k in range(len(strands)):
            D = dist(p0[k], p1[k])
            if D < TH["overshoot_min_travel_m"]:
                continue
            u = [(p1[k][j] - p0[k][j]) / D for j in range(3)]
            smax = max(sum((tipsall[i][k][j] - p0[k][j]) * u[j] for j in range(3)) / D for i, t in enumerate(T) if ts <= t <= he)
            worst = max(worst, smax - 1.0)
        ovs.append({"transition_start": ts, "overshoot": worst})
    res["overshoot"] = ovs
    res["overshoot_max"] = max([o["overshoot"] for o in ovs] or [0.0])
    # jitter
    jw = TH["jitter_window_s"]
    acc, n = 0.0, 0
    for hs, he, _ in holds:
        ids = [i for i, t in enumerate(T) if he - jw < t <= he and i > 0]
        for i in ids:
            scale = (1.0 / SC["physics_hz"]) / (T[i] - T[i - 1])
            for k in range(len(strands)):
                d = dist(tipsall[i][k], tipsall[i - 1][k]) * scale * 1000.0
                acc += d * d
                n += 1
    res["jitter_rms_mm"] = math.sqrt(acc / n) if n else 0.0
    # pontas assentadas (para invariância)
    res["_settled_tips"] = [mean_tips(rows, idx, strands, he - TH["final_window_s"], he) for hs, he, _ in holds]
    us = sorted(r[idx["solve_us"]] for r in rows)
    res["cpu_mean_ms"] = sum(us) / len(us) / 1000.0
    res["cpu_p99_ms"] = us[min(len(us) - 1, int(0.99 * len(us)))] / 1000.0
    res["strands"] = len(strands)
    return res


def verdict(name, per_rate, source):
    fails = []
    def chk(cond, msg):
        if not cond:
            fails.append(msg)
    for r, R in per_rate.items():
        chk(not R["explosion"], "C0 explosão @%d" % r)
        chk(R["pen_max_mm"] <= TH["penetration_max_mm"], "C1 penetração %.2f mm @%d" % (R["pen_max_mm"], r))
        chk(R["kink_max_deg"] <= TH["kink_max_deg"], "C2a dobra %.1f° @%d" % (R["kink_max_deg"], r))
        chk(R["free_tip_max_deg"] <= TH["free_tip_from_vertical_max_deg"], "C2b farpa %.1f° @%d" % (R["free_tip_max_deg"], r))
        chk(R["settle_max_s"] <= TH["settle_max_s"], "C3 settle %.2f s @%d" % (R["settle_max_s"], r))
        chk(R["overshoot_max"] <= TH["overshoot_max"], "C4 overshoot %.2f @%d" % (R["overshoot_max"], r))
        chk(R["jitter_rms_mm"] <= TH["jitter_rms_max_mm_per_tick"], "C5a jitter %.3f mm @%d" % (R["jitter_rms_mm"], r))
        chk(R["eye_settled_max"] <= TH["eye_samples_in_settled_windows_max"], "C6a olhos assentado %d @%d" % (R["eye_settled_max"], r))
        chk(R["eye_frames_fraction"] <= TH["eye_frames_fraction_max"], "C6b olhos %.1f%% @%d" % (100 * R["eye_frames_fraction"], r))
        chk(R["bang_motion_mm"] >= TH["bang_motion_min_mm"], "C6c franja %.1f mm @%d" % (R["bang_motion_mm"], r))
        if source == "godot":
            chk(R["cpu_mean_ms"] <= TH["cpu_mean_ms_max"], "C7 CPU média %.3f ms @%d" % (R["cpu_mean_ms"], r))
            chk(R["cpu_p99_ms"] <= TH["cpu_p99_ms_max"], "C7 CPU p99 %.3f ms @%d" % (R["cpu_p99_ms"], r))
    if V5 and (name in V5["configs"] or name in V5["control"]):
        mm = V5["extra_criterion_C8"]["min_mm"]
        for r, R in per_rate.items():
            chk(R["swing_long_mm"] >= mm, "C8 balanço %.1f mm @%d" % (R["swing_long_mm"], r))
    rates = sorted(per_rate)
    inv = 0.0
    for a in rates:
        for b in rates:
            if a < b:
                for ha, hb in zip(per_rate[a]["_settled_tips"], per_rate[b]["_settled_tips"]):
                    if ha and hb:
                        inv = max(inv, max(dist(x, y) for x, y in zip(ha, hb)) * 1000.0)
    chk(inv <= TH["render_invariance_max_mm"], "C5b invariância %.2f mm" % inv)
    return fails, inv


def main():
    rd = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "results", "godot")
    files = sorted(glob.glob(os.path.join(rd, "*_r*_s*.csv")))
    if not files:
        print("nenhum CSV em", rd); return 1
    source = "godot"
    runs = {}
    for f in files:
        base = os.path.basename(f)[:-4]
        meta_p = f[:-4] + ".meta.json"
        meta = json.load(open(meta_p)) if os.path.exists(meta_p) else {}
        if meta.get("source", "").startswith("reference"):
            source = "reference_port"
        name, rest = base.rsplit("_r", 1)
        rate, sc = rest.split("_s")
        runs[(name, int(rate), int(sc))] = (f, meta)
    out = {"source": source, "thresholds_version": TH["version"], "configs": {}, "scaling": {}}
    for name in CF["configs"]:
        per = {}
        for r in CF["render_rates"]:
            if (name, r, 1) in runs:
                per[r] = analyze_run(runs[(name, r, 1)][0])
                m = runs[(name, r, 1)][1]
                if source == "godot" and CF["configs"][name].get("loop", "physics") == "physics":
                    per[r]["tick_check"] = m.get("physics_ticks") == int(SC["duration"] * SC["physics_hz"])
        if not per:
            continue
        fails, inv = verdict(name, per, source)
        for r, R in per.items():
            if R.get("tick_check") is False:
                fails.append("física não fixa: ticks != duração×Hz @%d" % r)
        if len(per) < len(CF["render_rates"]):
            fails.append("faltam taxas de render")
        out["configs"][name] = {
            "pass": not fails, "fails": fails, "control": bool(CF["configs"][name].get("control")),
            "render_invariance_mm": inv,
            "per_rate": {r: {k: v for k, v in R.items() if not k.startswith("_")} for r, R in per.items()},
        }
    for name in CF["cost_scaling"]["configs"]:
        pts = []
        for sc in CF["cost_scaling"]["scales"]:
            if (name, 60, sc) in runs:
                R = analyze_run(runs[(name, 60, sc)][0]) if sc != 1 else out["configs"].get(name, {}).get("per_rate", {}).get(60)
                if R:
                    pts.append({"scale": sc, "strands": R["strands"], "cpu_mean_ms": R["cpu_mean_ms"], "cpu_p99_ms": R["cpu_p99_ms"]})
        ceiling = None
        if source == "godot" and pts:
            b = TH["cpu_budget_for_ceiling_ms"]
            for p0, p1 in zip(pts, pts[1:]):
                if p0["cpu_mean_ms"] <= b < p1["cpu_mean_ms"]:
                    w = (b - p0["cpu_mean_ms"]) / (p1["cpu_mean_ms"] - p0["cpu_mean_ms"])
                    ceiling = p0["strands"] + w * (p1["strands"] - p0["strands"])
            if ceiling is None and pts[-1]["cpu_mean_ms"] <= b:
                ceiling = ">= %d (não extrapolado)" % pts[-1]["strands"]
            if ceiling is None and pts[0]["cpu_mean_ms"] > b:
                ceiling = "< %d" % pts[0]["strands"]
        out["scaling"][name] = {"points": pts, "ceiling_strands_at_budget": ceiling}
    cand = {n: c for n, c in out["configs"].items() if c["pass"] and not c["control"]}
    if source == "godot":
        if cand:
            best = min(cand, key=lambda n: cand[n]["per_rate"][60]["cpu_mean_ms"])
            ties = [n for n in cand if cand[n]["per_rate"][60]["cpu_mean_ms"] <= 1.1 * cand[best]["per_rate"][60]["cpu_mean_ms"]]
            best = max(ties, key=lambda n: cand[n]["per_rate"][60]["bang_motion_mm"])
            out["recommendation"] = {"config": best, "status": "definitiva (Godot)"}
        else:
            out["recommendation"] = {"config": None, "status": "nenhuma passa"}
    else:
        def margin(c):
            R = c["per_rate"][60]
            return (1 - R["pen_max_mm"] / TH["penetration_max_mm"]) + (1 - R["free_tip_max_deg"] / TH["free_tip_from_vertical_max_deg"]) \
                + (1 - R["settle_max_s"] / TH["settle_max_s"]) + (1 - R["overshoot_max"] / TH["overshoot_max"]) \
                + min(1.0, R["bang_motion_mm"] / TH["bang_motion_min_mm"] - 1)
        if cand:
            best = max(cand, key=lambda n: margin(cand[n]))
            out["recommendation"] = {"config": best, "status": "PROVISÓRIA (só porta de referência; falta Godot)"}
        else:
            out["recommendation"] = {"config": None, "status": "nenhuma passa (porta de referência)"}
    # regra 3: se nenhuma passa, a mais próxima (menos critérios reprovados; desempate pela violação normalizada)
    def violation(c):
        codes, score = set(), 0.0
        lim = {"pen_max_mm": ("C1", TH["penetration_max_mm"], 1), "kink_max_deg": ("C2a", TH["kink_max_deg"], 1),
               "free_tip_max_deg": ("C2b", TH["free_tip_from_vertical_max_deg"], 1), "settle_max_s": ("C3", TH["settle_max_s"], 1),
               "overshoot_max": ("C4", TH["overshoot_max"], 1), "jitter_rms_mm": ("C5a", TH["jitter_rms_max_mm_per_tick"], 1),
               "eye_frames_fraction": ("C6b", TH["eye_frames_fraction_max"], 1), "bang_motion_mm": ("C6c", TH["bang_motion_min_mm"], -1)}
        for k, (code, th, sgn) in lim.items():
            vals = [R[k] for R in c["per_rate"].values()]
            v = max(vals) if sgn > 0 else min(vals)
            if (sgn > 0 and v > th) or (sgn < 0 and v < th):
                codes.add(code)
                score += min(10.0, (v / th - 1.0) if sgn > 0 else (th / max(v, 1e-9) - 1.0)) if math.isfinite(v) else 10.0
        for f in c["fails"]:
            if f.startswith("C8"):
                if "C8" not in codes:
                    codes.add("C8"); score += min(10.0, V5["extra_criterion_C8"]["min_mm"] / max(1e-9, min(R["swing_long_mm"] for R in c["per_rate"].values())) - 1.0)
                continue
            if f.startswith("C0") or f.startswith("C6a") or f.startswith("C5b") or f.startswith("C7"):
                codes.add(f.split()[0]); score += 1.0
        return len(codes), score, sorted(codes)
    if out["recommendation"]["config"] is None:
        pool = {n: c for n, c in out["configs"].items() if not c["control"]}
        ranked = sorted(pool, key=lambda n: violation(pool[n])[:2])
        out["closest"] = [{"config": n, "failed_criteria": violation(pool[n])[2], "n_failed": violation(pool[n])[0],
                           "normalized_violation": round(violation(pool[n])[1], 3)} for n in ranked[:5]]
    json.dump(out, open(os.path.join(rd, "summary.json"), "w"), indent=2, default=str)
    # markdown
    L = ["# Resumo — fonte: **%s** — limiares v%d" % (source, TH["version"]), ""]
    if source != "godot":
        L += ["> Porta de referência em C (double), fora do Godot. CPU não representativa e C7 não avaliado. Não é veredito do Godot.", ""]
    L += ["| config | veredito | pen mm | dobra ° | farpa ° | settle s | overshoot | jitter mm | olhos assent. | olhos % | franja mm | balanço mm | invar. mm | CPU ms (média/p99) |",
          "|---|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
    for n, c in out["configs"].items():
        R = c["per_rate"][60] if 60 in c["per_rate"] else list(c["per_rate"].values())[0]
        worst = lambda k, f=max: f(x[k] for x in c["per_rate"].values())
        L.append("| %s%s | %s | %.2f | %.1f | %.1f | %s | %.2f | %.3f | %d | %.1f | %.1f | %.0f | %.2f | %.3f / %.3f |" % (
            n, " (controle)" if c["control"] else "", "PASSA" if c["pass"] else "REPROVA",
            worst("pen_max_mm"), worst("kink_max_deg"), worst("free_tip_max_deg"),
            "%.2f" % worst("settle_max_s") if math.isfinite(worst("settle_max_s")) else "não assenta",
            worst("overshoot_max"), worst("jitter_rms_mm"), worst("eye_settled_max"), 100 * worst("eye_frames_fraction"),
            worst("bang_motion_mm", min), worst("swing_long_mm", min), c["render_invariance_mm"], R["cpu_mean_ms"], R["cpu_p99_ms"]))
    L += ["", "Valores: pior caso entre 30/60/120 Hz (franja: mínimo). CPU: taxa 60.", "", "## Reprovações", ""]
    for n, c in out["configs"].items():
        if c["fails"]:
            L.append("- **%s**: %s" % (n, "; ".join(dict.fromkeys(f.split(" @")[0].rsplit(" ", 2)[0] + "" for f in c["fails"]))))
            L.append("  - detalhes: %s" % "; ".join(c["fails"][:12]) + (" …" if len(c["fails"]) > 12 else ""))
    L += ["", "## Escala de custo", ""]
    for n, s in out["scaling"].items():
        L.append("- %s: %s — teto @%.1f ms: %s" % (n, ", ".join("%d mechas: %.3f ms" % (p["strands"], p["cpu_mean_ms"]) for p in s["points"]),
                                                  TH["cpu_budget_for_ceiling_ms"], s["ceiling_strands_at_budget"]))
    L += ["", "## Recomendação", "", "- %s — %s" % (out["recommendation"]["config"], out["recommendation"]["status"])]
    if "closest" in out:
        L += ["", "Mais próximas (regra 3 — NÃO aprovadas):", ""]
        for c in out["closest"]:
            L.append("- %s: reprova %d critério(s) %s; violação normalizada %.3f" % (c["config"], c["n_failed"], ", ".join(c["failed_criteria"]), c["normalized_violation"]))
    open(os.path.join(rd, "summary.md"), "w").write("\n".join(L) + "\n")
    print("\n".join(L))
    return 0


if __name__ == "__main__":
    sys.exit(main())
