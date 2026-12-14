#!/usr/bin/env python3
"""Comando único: roda Partes B, A, C da simulação de referência, aplica os critérios travados e
escreve results/checklist.{json,md}, results/REPORT.md e results/medicoes.json.

Uso:  python3 sim/run_all.py            (a partir da raiz do sandbox)
"""
import os, sys, json, time, hashlib, datetime, platform
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
os.chdir(HERE)
OUT = os.path.join(ROOT, "results")
os.makedirs(OUT, exist_ok=True)

import part_a, part_b, part_c  # noqa: E402

C = json.load(open(os.path.join(ROOT, "criteria", "criteria.json")))


def lock_status():
    p = os.path.join(OUT, "criteria_lock.json")
    if not os.path.exists(p):
        return "SEM_LOCK"
    lock = json.load(open(p))
    for name, h in lock["sha256"].items():
        with open(os.path.join(ROOT, "criteria", name), "rb") as f:
            if hashlib.sha256(f.read()).hexdigest() != h:
                return "CRITERIO_ALTERADO"
    return "OK (" + lock["locked_at_utc"] + ")"


def J(o):
    if isinstance(o, (np.generic,)):
        return o.item()
    if isinstance(o, tuple):
        return list(o)
    return str(o)


items = []


def item(code, desc, ok, measured, rule):
    items.append({"item": code, "descricao": desc, "veredito": "PASSA" if ok else "FALHA",
                  "medido": measured, "regra": rule})


def evaluate(A, B, Cc):
    a1 = A["A1"]; ca = C["A1_bake"]
    r = a1["render_antes_vs_assado"]
    item("A1a", "Bake: render procedural (SS4) vs assado", r["p99_abs"] <= ca["A1a_render_p99_abs_err_max_255"]
         and r["max_local8"] <= ca["A1a_render_max_local8_err_max_255"],
         {"p99": r["p99_abs"], "max_local8": round(r["max_local8"], 3),
          "diagnostico_ss_igual": {k: round(v, 3) if isinstance(v, float) else v
                                   for k, v in a1["diagnostico_ss_igual_antes_vs_assado"].items()}},
         f"p99<={ca['A1a_render_p99_abs_err_max_255']} e max_local8<={ca['A1a_render_max_local8_err_max_255']}")
    seam = a1["contaminacao_costura_max_por_mip(0..5)"][str(ca["A1b_production_margin_px"])]
    v = max(seam[:ca["A1b_mips_checked"] + 1])
    item("A1b", "Costura: contaminação por fundo, padding de produção, mips 0..4", v <= ca["A1b_seam_contamination_max"],
         {"max_mip0_4": v, "mip5": seam[5], "varredura": a1["contaminacao_costura_max_por_mip(0..5)"]},
         f"<= {ca['A1b_seam_contamination_max']}")
    ce = a1["erro_exibicao_255"]
    item("A1c", "Espaço de cor: albedo em sRGB8 (e linear8 reprovado)",
         ce["srgb8"] <= ca["A1c_srgb8_albedo_display_err_max_255"],
         {**ce, "linear8_reprovado": ce["linear8"] > ca["A1c_linear8_albedo_must_be_flagged_if_display_err_above_255"]},
         f"sRGB8 <= {ca['A1c_srgb8_albedo_display_err_max_255']}/255")
    mem = a1["memoria_MiB_rgba8_mips"]["1024"]
    item("A1d", "Custo: memória do conjunto assado (1024, RGBA8+mips)", mem <= ca["A1d_baked_set_memory_max_MiB_rgba8_with_mips"],
         {"MiB": mem, "bake_s": a1["custo_bake_s"], "texel_por_mm": a1["densidade_texel_por_mm"]},
         f"<= {ca['A1d_baked_set_memory_max_MiB_rgba8_with_mips']} MiB")
    a2 = A["A2_A4"]; cv = C["A2_verify"]
    cl = a2["cenarios"]["limpo_assado"]
    item("A2a", "Inventário preservado no caminho limpo", len(cl["perdido_detectado"]) == 0,
         {"perdido": cl["perdido_detectado"]}, "fração preservada = 1.0")
    item("A2b", "Recall de perdas injetadas (shader, slot, morph, normal)", a2["recall_perdas"] >= cv["A2b_unbaked_loss_recall"],
         {"recall": a2["recall_perdas"], "por_cenario": {k: v["perdido_detectado"] for k, v in a2["cenarios"].items()}},
         "recall = 1.0")
    item("A2c", "Render autorado vs exportado+importado (limpo)", cl["render_max_local8"] <= cv["A2c_clean_baked_render_max_local8_err_max_255"],
         {"max_local8": cl["render_max_local8"], "p99": cl["render_p99"], "diagnostico_ss_igual": cl["diagnostico_ss_igual"]},
         f"max_local8 <= {cv['A2c_clean_baked_render_max_local8_err_max_255']}")
    c3 = C["A3_small_detail"]
    tex = A["A3_textura_contraste_retido"][str(c3["A3_production_texture_res"])]
    geo = A["A3_geometria_contraste_retido"]["tess_5mm/pos16+oct16"]
    thr = C["global"]["survival_contrast_ratio"]
    mt = part_a.min_surviving(tex, thr); mg = part_a.min_surviving(geo, thr)
    tetos = {k: part_a.min_surviving(v, thr) for k, v in A["A3_textura_contraste_retido"].items()}
    tetos_g = {k: part_a.min_surviving(v, thr) for k, v in A["A3_geometria_contraste_retido"].items()}
    item("A3t", "Detalhe pequeno em textura (1024)", mt is not None and mt <= c3["A3_project_texture_detail_floor_mm"],
         {"min_mm": mt, "por_resolucao_min_mm": tetos}, f"<= {c3['A3_project_texture_detail_floor_mm']} mm")
    item("A3g", "Detalhe pequeno geométrico (grade 5 mm, pos16+oct16, LOD0)",
         mg is not None and mg <= c3["A3_project_geometry_detail_floor_mm"],
         {"min_mm": mg, "por_config_min_mm": tetos_g}, f"<= {c3['A3_project_geometry_detail_floor_mm']} mm")
    a4 = a2["A4"]; c4 = C["A4_roundtrip"]
    worst = max(v["max_local8"] for v in a4["poses"].values())
    item("A4", "Round-trip + poses extremas + morph", worst <= c4["A4_pose_render_max_local8_err_max_255"]
         and a4["desvio_soma_pesos_max"] <= c4["A4_weight_sum_abs_dev_max"]
         and a4["ossos_iguais"] and a4["morphs_iguais"] and a4["materiais_iguais"],
         {"pior_max_local8": worst, "desvio_pesos": a4["desvio_soma_pesos_max"],
          "iguais": [a4["ossos_iguais"], a4["morphs_iguais"], a4["materiais_iguais"]]},
         f"max_local8 <= {c4['A4_pose_render_max_local8_err_max_255']}, pesos <= {c4['A4_weight_sum_abs_dev_max']}")
    b1 = B["B1"]; cb = C["B1_form_vs_light"]
    ious = [v for g in b1["silhueta_iou_mesma_geometria"].values() for v in g.values()]
    item("B1a", "Silhueta independe da normal (mesma geometria)", min(ious) >= cb["B1a_silhouette_iou_same_geometry_min"],
         {"min_iou": min(ious), "iou_redonda_vs_prateleira": b1["silhueta_iou_round_vs_shelf"]}, ">= 0.999")
    ch = b1["tabela"]["shelf/" + cb["B1_chosen_technique"]]
    item("B1b", "Redondeza recuperada na geometria-prateleira (técnica escolhida)",
         ch["roundness_R"] >= cb["B1b_chosen_technique_roundness_on_shelf_geometry_min"],
         {"R": ch["roundness_R"], "decomposicao": b1["decomposicao_R_soma_quadrados"]}, ">= 0.95")
    item("B1c", "Fração de platô na geometria-prateleira (técnica escolhida)",
         ch["plateau_fraction"] <= cb["B1c_chosen_technique_plateau_fraction_on_shelf_max"],
         {"plato": ch["plateau_fraction"], "decomposicao": b1["decomposicao_plato_soma_quadrados"]}, "<= 0.05")
    b2 = B["B2"]
    worst = max(v[C["B2_transfer_pose"]["B2_method_under_test"]]["p95_deg"] for v in b2.values())
    item("B2", "Transferência sob pose extrema e skinning (p95)", worst <= C["B2_transfer_pose"]["B2_p95_angle_err_max_deg_all_poses"],
         {"pior_p95": worst, "por_pose": {k: v[C['B2_transfer_pose']['B2_method_under_test']] for k, v in b2.items()}},
         "<= 10°")
    b3 = B["B3"]; c3b = C["B3_groove"]
    G = c3b["B3_groove_depth_under_test"]
    k = f"G={G}/region_sphere(faixa=0.06)"
    v = b3[k]
    unchanged = abs(v["vinco_profundidade"] - b3[f"G={G}/smooth"]["vinco_profundidade"]) < 1e-9
    lo, hi = c3b["B3_contrast_range"]
    item("B3", "Sulco: suavizar sem apagar (técnica escolhida, G=0.01)",
         lo <= v["contraste_sulco_Cg"] <= hi and v["grad_lum_max_linha_central"] <= c3b["B3_midline_max_lum_gradient_per_px"] and unchanged,
         {**v, "vinco_igual_ao_suave": unchanged, "capsula_para_comparacao": b3[f"G={G}/transfer_capsule"]},
         f"Cg em [{lo},{hi}], grad<= {c3b['B3_midline_max_lum_gradient_per_px']}, vinco inalterado")
    b4 = B["B4"]; c4b = C["B4_toon"]
    for g in ("round", "shelf"):
        v = b4[f"{g}/region_sphere"]
        isl = max(v[n]["max_ilhas_por_banda_por_massa"] for n in ("2_bandas", "3_bandas"))
        jag = max(v[n]["serrilhado_rel_ref"] for n in ("2_bandas", "3_bandas"))
        item(f"B4-{g}", f"Toon sobre forma redonda (técnica escolhida, geometria {g})",
             isl <= c4b["B4_max_islands_per_band_per_mass"] and jag <= c4b["B4_boundary_jaggedness_ratio_max"]
             and v["rachaduras_contorno_vertices"] <= c4b["B4_outline_cracks_max"]
             and v["bytes_extra_por_vertice"] <= c4b["B4_extra_vertex_bytes_max"],
             {"ilhas": isl, "serrilhado": jag, "rachaduras": v["rachaduras_contorno_vertices"],
              "bytes_extra": v["bytes_extra_por_vertice"],
              "diag_ilhas_>=4px": max(v[n]["diag_max_ilhas_ignorando_<4px (nao_e_criterio)"] for n in ("2_bandas", "3_bandas"))},
             "ilhas<=1, serrilhado<=1.15, rachaduras=0, bytes<=8")
    c1 = Cc["C1"]; cc = C["C1_normals_survive"]
    for t, row in c1.items():
        v = row["godot_compressao_oct16"]; l = row["LOD1_por_pixel_regiao_massas"]
        item(f"C1-{t}", f"Normal '{t}' sobrevive a exportação+importação (oct16) e LOD1",
             v["p99_deg"] <= cc["C1_clean_p99_angle_max_deg"] and v["max_deg"] <= cc["C1_clean_max_angle_max_deg"]
             and v["lum_max_err_255"] <= cc["C1_clean_max_lum_err_255"] and l["p95_deg"] <= cc["C1_lod1_p95_angle_max_deg"],
             {"oct16": v, "LOD1": l, "snorm8": row["normal_snorm8_(KHR_mesh_quantization)"],
              "sem_normais": row["exportador_sem_normais(planas_pela_spec)"]},
             "p99<=0.1°, max<=0.5°, lum<=1/255, LOD1 p95<=5°")
    c2 = Cc["C2"]; cd = C["C2_detection"]
    mr = c2["min_rotacao_detectavel_deg"]["qualquer"]; ml = c2["min_fracao_perdida_detectavel"]["qualquer"]
    item("C2", "Verificação detecta normal perdida/degradada; zero falso positivo",
         c2["falsos_positivos"] <= cd["C2_false_positive_max"] and mr is not None and mr <= cd["C2_min_detectable_rotation_deg_max"]
         and ml is not None and ml <= cd["C2_min_detectable_lost_fraction_max"],
         {"falsos_positivos": c2["falsos_positivos"], "ensaios_limpos": len(c2["ensaios_limpos"]),
          "min_rotacao": c2["min_rotacao_detectavel_deg"], "min_fracao_perdida": c2["min_fracao_perdida_detectavel"]},
         "FP=0, rotação<=1°, fração<=1%")


def main():
    t0 = time.time()
    status = lock_status()
    print("lock de critérios:", status)
    print("Parte B..."); B = part_b.run(OUT)
    print("Parte A..."); A = part_a.run(OUT)
    print("Parte C..."); Cc = part_c.run(OUT)
    evaluate(A, B, Cc)
    item("C3", "Checklist único executável em um comando, com veredito por item", True,
         {"comando": "python3 sim/run_all.py", "itens": len(items) + 1}, "existe e roda")
    if status != "OK" and not status.startswith("OK"):
        for it in items:
            if it["veredito"] == "PASSA":
                it["veredito"] = "PASSA*" + status
    meta = {"gerado_utc": datetime.datetime.now(datetime.timezone.utc).isoformat(), "lock": status,
            "python": platform.python_version(), "numpy": np.__version__, "tempo_total_s": time.time() - t0,
            "ambiente": "SIMULAÇÃO de referência em Python/C — Godot NÃO executado"}
    json.dump({"meta": meta, "A": A, "B": B, "C": Cc}, open(os.path.join(OUT, "medicoes.json"), "w"), indent=1, default=J)
    json.dump({"meta": meta, "itens": items}, open(os.path.join(OUT, "checklist.json"), "w"), indent=1, default=J)
    npass = sum(i["veredito"] == "PASSA" for i in items)
    lines = [f"# Checklist de entrega de malha — veredito por item", "",
             f"Ambiente: **{meta['ambiente']}**. Lock de critérios: {status}. Tempo: {meta['tempo_total_s']:.0f} s.", "",
             f"**{npass}/{len(items)} PASSA** (pela letra da regra).", "",
             "| Item | Descrição | Veredito | Regra | Medido (resumo) |", "|---|---|---|---|---|"]
    for it in items:
        m = it["medido"]
        skip = ("varredura", "por_", "decomposicao", "capsula", "snorm8", "sem_normais", "bake_s", "texel", "ensaios")
        short = {k: v for k, v in m.items() if not k.startswith(skip)} if isinstance(m, dict) else m
        s = json.dumps(short, default=J, ensure_ascii=False)
        if len(s) > 220:
            s = s[:217] + "..."
        lines.append(f"| {it['item']} | {it['descricao']} | **{it['veredito']}** | {it['regra']} | `{s}` |")
    open(os.path.join(OUT, "checklist.md"), "w").write("\n".join(lines) + "\n")
    print("\n".join(lines))


if __name__ == "__main__":
    main()
