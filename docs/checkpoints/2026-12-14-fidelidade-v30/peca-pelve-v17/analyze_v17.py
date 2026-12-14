#!/usr/bin/env python3
"""Analise v13: canal/abertura/deslize + regressao exata vs v12."""
import json, os
ROOT = os.path.expanduser("~/workspace/scratch/peca-pelve-v17-2026-12-14")
OUT = f"{ROOT}/out_v17"
V12 = os.path.expanduser("~/workspace/scratch/peca-pelve-v12-2026-12-14/out_v12")
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
COMBOS = ["amazon_v17A_a0_g1185_diagT","amazon_v17A_a1_g1185_diagT",
 "amazon_v17A_a1_g1185","amazon_v17A_a1_g110_diagT","amazon_v17A_a1_g125_diagT",
 "ass_v17adv_a1_g1185_diagT","ass_v17adv_a1_g1185","ride_v17_a0_g1185_diagT",
 "ride_v17_a1_g1185_diagT","ride_v17_a075_g1185_diagT",
 "ride_v17_a1_g1185_reanc_diagT","ride_v17_a1_g1185"]
REG = {}  # regressao v14 = alpha0 vs v13 (abaixo); alpha1 move distal de proposito

def load(base, name):
    try: return json.load(open(f"{base}/{name}.json"))
    except Exception: return None

def counts(prof, seg, key="state_med"):
    pts = [p for p in prof if p["seg"] == seg]
    return {st: sum(1 for p in pts if p[key] == st) for st in
            ["dentro_canal_sem_clip", "cruza_parede_canal", "fora_da_boca", "alem_da_capacidade"]}

def resumo_lines():
    lines = [CLAUSE, "v17 bend_w proporcional dot+centroide bin s skinado+writeback calibrado sem x3+r_local p95 centroide (dose alpha/gap decisao Lucas, so comparacao)"]
    for name in COMBOS:
        d = load(OUT, name)
        if not d:
            lines.append(f"{name}: SEM JSON"); continue
        rows = d["rows"]
        lines.append(f"{name}: hidden={d['hidden']} hide_counts={d.get('hide_counts')} diag={d['diag'] or 'normativo'} "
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
            dil = counts(prof, "distal", "state_local"); shl = counts(prof, "shaft", "state_local")
            bd = r.get("v17_bend", {})
            lines.append(f"    LOCAL distal dentro{dil['dentro_canal_sem_clip']}/4 cruza{dil['cruza_parede_canal']} fora{dil['fora_da_boca']} alem{dil['alem_da_capacidade']} | haste_local dentro{shl['dentro_canal_sem_clip']}/5 cruza{shl['cruza_parede_canal']} | r_local_max{bd.get('r_local_max_mm',0):.1f}@u{bd.get('r_local_max_u_mm',0):.0f} bend_verts{bd.get('verts_deformados',0)} max_delta{bd.get('max_delta_mm',0):.1f}mm | patch_reanc_vec{pa.get('reancora_vec_mm')} parent_local{pa.get('reancora_vec_parent_local_mm')} diag_sim{pa.get('reancora_diag_simulada')}")
            vm = bd.get("vert_metric", {})
            if vm:
                dv, hv = vm["distal"], vm["haste"]
                lines.append(f"    VERTS distal+glande dentro{dv['dentro']}/{dv['n']} cruza{dv['cruza']} fora{dv['fora']} alem{dv['alem']} min_clear{dv['min_clear_mm']:+.1f} | haste_verts dentro{hv['dentro']}/{hv['n']} cruza{hv['cruza']} fora{hv['fora']} alem{hv['alem']} | glande_s_max{bd.get('glande_s_max_mm',0):.0f} depth{bd.get('depth_mm',0):.0f}")
                lines.append("    VBINS s:centroid_radial/p95_radial/min_clear/dentro% " + " ".join(
                    f"s{vb.get('s_mm',0):.0f}:{vb['centroid_radial_mm']:.1f}/{vb['p95_radial_mm']:.1f}/{vb['min_clear_mm']:+.1f}/{100*vb['dentro']/max(vb['n'],1):.0f}%"
                    for vb in bd.get("vert_bins", []) if vb.get("s_mm",0) >= -15))
            lines.append("    R(s): " + " ".join(f"s{rr['s_mm']:+.0f}:R{rr['R_mm']:.0f}/r{rr['r_local_mm']:.0f}" for rr in c.get("ring_R",[])))
            al=r.get("v14_align",{})
            import math as _m
            def _d(a,b): return _m.dist(a,b) if a and b else -1
            lines.append(f"    align alpha{al.get('alpha')} ang{al.get('angle_deg',0):.1f}deg s_tip{al.get('s_tip_mm',0):+.0f} s_alvo{al.get('s_alvo_mm',0):+.0f} end_disp{_d(al.get('end_before_mm'),r['tip2_mm']):.1f}mm tip_disp{_d(al.get('tip_before_mm'),r['tip_mm']):.2f} root_disp{_d(al.get('root_before_mm'),r['root_mm']):.2f} patch_skinado{pa.get('skinado')} min_dist_anc{pa.get('min_dist_ancora_mm',-1):.1f} centroid_dist{pa.get('centroid_dist_ancora_mm',-1):.1f}")
            lines.append("    s/radial/clear_local(r_local): " + " ".join(
                f"{p['seg'][:2]}{p['t']:.2f}:{p['s_mm']:+.0f}/{p['radial_mm']:.0f}/{p.get('clearance_local_mm',0):+.0f}({p.get('r_local_mm',0):.0f})"
                for p in prof))
            lines.append(f"    align dev_meio{al.get('dev_meio_mm',0):.1f}mm glande_tan{al.get('glande_tan_deg',0):.1f}deg")
    lines.append("REGRESSAO alpha0 vs v16 alpha0 (radial/max_local exatos; clearance muda definicao capacidade/perfil/envelope, declarado):")
    V13=os.path.expanduser("~/workspace/scratch/peca-pelve-v16-2026-12-14/out_v16")
    for new,old in [("amazon_v17A_a0_g1185_diagT","amazon_v16A_a0_g1185_diagT"),
                    ("ride_v17_a0_g1185_diagT","ride_v16_a0_g1185_diagT")]:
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
