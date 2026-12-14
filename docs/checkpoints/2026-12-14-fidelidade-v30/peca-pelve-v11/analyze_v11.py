#!/usr/bin/env python3
"""Resumo v11: preco amazon (seg mm e %), canal local (perfil pseudonormal
amostrado raiz->ponta->distal, sinal local pele aberta sem canal autorado),
variantes ass. Sem decidir dose/Pareto."""
import json, os, glob, sys, statistics
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
outdir = os.path.expanduser(sys.argv[1])
print(CLAUSE)
for path in sorted(glob.glob(outdir + "/*.json")):
    d = json.load(open(path)); rs = d["rows"]
    if not rs or not rs[0].get("has_piece"):
        print(os.path.basename(path), "sem peca"); continue
    def mx(b): return max((r["male_disp_by_bone_mm"].get(b, -1) for r in rs), default=-1)
    seg_mm = 0.0; seg_pct = 0.0; seg_name = ""
    for r in rs:
        for k, v in r["male_seg_dev_mm"].items():
            if abs(v) > seg_mm:
                seg_mm = abs(v); seg_name = k
            ln = r.get("male_seg_len_mm", {}).get(k, 0)
            if ln: seg_pct = max(seg_pct, abs(v) / ln * 100)
    # canal local por k: fracao negativa haste/distal, flips de sinal no
    # perfil ordenado, distancia mediana a parede dos pontos negativos
    canal = []
    for r in rs:
        prof = r.get("pseudo_actual_profile", [])
        if not prof:
            canal.append("sem-perfil"); continue
        sh = [p for p in prof if p["seg"] == "shaft"]
        di = [p for p in prof if p["seg"] == "distal"]
        signs = [1 if p["signed_mm"] >= 0 else -1 for p in prof]
        flips = sum(1 for a, b in zip(signs, signs[1:]) if a != b)
        negd = [p["dist_mm"] for p in prof if p["signed_mm"] < 0]
        canal.append("h%d/5 d%d/4 flips%d parede%s" % (
            sum(1 for p in sh if p["signed_mm"] < 0),
            sum(1 for p in di if p["signed_mm"] < 0), flips,
            ("%.0f" % statistics.median(negd)) if negd else "-"))
    print("%s hidden=%s max_local=%.2f axial=[%.1f,%.1f] axial_k1k3=%s lat_orig=%s axial_orig=%s base=%.1f male=%.1f male_k1k3=%s cabeca=%.1f seg=%.2fmm/%.2f%%(%s) scale=%s bend=%s curl=%s slide=%s stretch=%s" % (
        os.path.basename(path), d["hidden"], max(r["lateral_mm"] for r in rs),
        min(r["axial_mm"] for r in rs), max(r["axial_mm"] for r in rs),
        [round(rs[k]["axial_mm"], 1) for k in (1, 3)],
        [round(r.get("lateral_orig_mm", 999), 1) for r in rs],
        [round(r.get("axial_orig_mm", 999), 1) for r in rs],
        max(r["base_rel_male_disp_mm"] for r in rs), max(r["male_disp_mm"] for r in rs),
        [round(rs[k]["male_disp_mm"], 1) for k in (1, 3)], mx("DEF-spine.006"),
        seg_mm, seg_pct, seg_name,
        [round(r["spine_scale"], 3) for r in rs],
        [round(r["bend_deg"], 1) for r in rs], [round(r["curl_deg"]) for r in rs],
        [round(r["slide_mm"], 1) for r in rs], [round(r["stretch_mm"], 1) for r in rs]),
        "ACTUAL tip=%s end=%s shaft=%s contact_tip=%s contact_distal=%s" % (
        [round(r.get("pseudo_actual_tip_mm", 999), 1) for r in rs],
        [round(r.get("pseudo_actual_end_mm", 999), 1) for r in rs],
        [round(r.get("pseudo_actual_shaft_mm", 999), 1) for r in rs],
        [round(r.get("contact_actual_tip_mm", -1), 1) for r in rs],
        [round(r.get("contact_actual_distal_mm", -1), 1) for r in rs]),
        "CANAL", canal)
