#!/usr/bin/env python3
"""Analise v13: canal/abertura/deslize + regressao exata vs v12."""
import json, os
ROOT = os.path.expanduser("~/workspace/scratch/peca-pelve-v14-2026-12-14")
OUT = f"{ROOT}/out_v14"
V12 = os.path.expanduser("~/workspace/scratch/peca-pelve-v12-2026-12-14/out_v12")
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
COMBOS = ["amazon_v14A_a0_g1185_diagT","amazon_v14A_a05_g1185_diagT",
 "amazon_v14A_a1_g1185_diagT","amazon_v14A_a1_g1185","amazon_v14A_a1_g100_diagT",
 "amazon_v14A_a1_g135_diagT","ass_v14adv_a0_g1185_diagT","ass_v14adv_a1_g1185_diagT",
 "ass_v14adv_a1_g1185","ride_v14_a0_g1185_diagT","ride_v14_a1_g1185_diagT",
 "ride_v14_a1_g1185"]
REG = {}  # regressao v14 = alpha0 vs v13 (abaixo); alpha1 move distal de proposito

def load(base, name):
    try: return json.load(open(f"{base}/{name}.json"))
    except Exception: return None

def counts(prof, seg, key="state_med"):
    pts = [p for p in prof if p["seg"] == seg]
    return {st: sum(1 for p in pts if p[key] == st) for st in
            ["dentro_canal_sem_clip", "cruza_parede_canal", "fora_da_boca", "alem_da_capacidade"]}

def resumo_lines():
    lines = [CLAUSE, "v14 distal segue centerline alpha0/0,5/1 + patch ancorado skinado (alpha/gap nao decididos)"]
    for name in COMBOS:
        d = load(OUT, name)
        if not d:
            lines.append(f"{name}: SEM JSON"); continue
        rows = d["rows"]
        lines.append(f"{name}: hidden={d['hidden']} diag={d['diag'] or 'normativo'} "
                     f"max_local={max(r['lateral_mm'] for r in rows):.2f} "
                     f"base_max={max(r['base_rel_male_disp_mm'] for r in rows):.1f} "
                     f"axial_k1/k3={rows[1]['axial_mm']:+.1f}/{rows[3]['axial_mm']:+.1f}")
        for r in rows:
            c = r["v13_canal"]; prof = c["profile"]
            sh, di = counts(prof, "shaft"), counts(prof, "distal")
            sh95 = counts(prof, "shaft", "state_r95")
            pa = c["patch_abertura"]
            lines.append(
                f"  k{r['k']} gap{c['gap_k']} r_med{c['r_med_mm']:.1f} r95{c['r95_mm']:.1f} "
                f"R_boca{c['r_boca_mm']:.1f} haste dentro{sh['dentro_canal_sem_clip']}/5 "
                f"cruza{sh['cruza_parede_canal']} fora{sh['fora_da_boca']} | distal dentro"
                f"{di['dentro_canal_sem_clip']}/4 cruza{di['cruza_parede_canal']} fora{di['fora_da_boca']} "
                f"| haste_r95 dentro{sh95['dentro_canal_sem_clip']} cruza{sh95['cruza_parede_canal']} "
                f"| slide lat{c['slide_lat_mm']:.1f} guia{c['slide_guia_mm']:.1f} resid{c['slide_residual_mm']:.1f} "
                f"| patch {pa['patch']} disp {pa['verts_deslocados']}/{pa['verts_total']} "
                f"max{pa['max_disp_mm']:.1f}mm axial{pa['max_comp_axial_mm']:.3f}mm")
            al=r.get("v14_align",{})
            import math as _m
            def _d(a,b): return _m.dist(a,b) if a and b else -1
            lines.append(f"    align alpha{al.get('alpha')} ang{al.get('angle_deg',0):.1f}deg s_tip{al.get('s_tip_mm',0):+.0f} s_alvo{al.get('s_alvo_mm',0):+.0f} end_disp{_d(al.get('end_before_mm'),r['tip2_mm']):.1f}mm tip_disp{_d(al.get('tip_before_mm'),r['tip_mm']):.2f} root_disp{_d(al.get('root_before_mm'),r['root_mm']):.2f} patch_skinado{pa.get('skinado')} min_dist_anc{pa.get('min_dist_ancora_mm',-1):.1f} centroid_dist{pa.get('centroid_dist_ancora_mm',-1):.1f}")
            lines.append("    s/radial/clear_med: " + " ".join(
                f"{p['seg'][:2]}{p['t']:.2f}:{p['s_mm']:+.0f}/{p['radial_mm']:.0f}/{p['clearance_med_mm']:+.0f}"
                for p in prof))
    lines.append("REGRESSAO alpha0 vs v13 (mesma pose/gap; distal nao alinhado):")
    V13=os.path.expanduser("~/workspace/scratch/peca-pelve-v13-2026-12-14/out_v13")
    for new,old in [("amazon_v14A_a0_g1185_diagT","amazon_v13A_g1185_diagT"),
                    ("ass_v14adv_a0_g1185_diagT","ass_v13adv_g1185_diagT"),
                    ("ride_v14_a0_g1185_diagT","ride_v13_g1185_diagT")]:
        a,b=load(OUT,new),load(V13,old)
        if not a or not b: lines.append(f"  {new} vs {old}: sem JSON"); continue
        diffs=[abs(ra[f]-rb[f]) for ra,rb in zip(a["rows"],b["rows"]) for f in
               ["lateral_mm","axial_mm","base_rel_male_disp_mm","male_disp_mm"]]
        lines.append(f"  {new} vs {old}: max_diff={max(diffs):.4f}mm max_local {max(r['lateral_mm'] for r in a['rows']):.2f} vs {max(r['lateral_mm'] for r in b['rows']):.2f}")
    lines.append("REGRESSAO vs v12:")
    for new, old in REG.items():
        a, b = load(OUT, new), load(V12, old)
        if not a or not b:
            lines.append(f"  {new} vs {old}: sem JSON"); continue
        diffs = []
        for ra, rb in zip(a["rows"], b["rows"]):
            for f in ["lateral_mm", "axial_mm", "base_rel_male_disp_mm", "male_disp_mm",
                      "pseudo_actual_tip_mm", "pseudo_actual_end_mm"]:
                diffs.append(abs(ra[f] - rb[f]))
        lines.append(f"  {new} vs {old}: max_diff={max(diffs):.4f}mm "
                     f"max_local {max(r['lateral_mm'] for r in a['rows']):.2f} vs "
                     f"{max(r['lateral_mm'] for r in b['rows']):.2f}")
    return lines

if __name__ == "__main__":
    txt = "\n".join(resumo_lines()) + "\n"
    open(f"{OUT}/resumo.txt", "w").write(txt)
    print(txt)
