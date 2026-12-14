"""Autoteste do comparador: casos DEV e TESTE (congelados em CRITERIOS.md).
Uso: python3 selftest.py [dev|teste|todos] [pasta_resultados]"""
import json, math, os, sys, time
import numpy as np
import cv2
from scipy import ndimage as ndi
import figure as fg
import compare as cp

CAM_D1 = (6.3, -3.8, 1.025, 1.2)
CAM_T0a = (-9.1, 5.6, 0.97, -1.7)
CAM_T0b = (0.37, -0.61, 1.0, 0.0)
CAM_T0c = (18.0, -14.0, 0.92, 2.5)
FOLD_FRAC = 0.25
VIS_REQ = 0.05   # v4: oráculo >= isto => defeito visível, detecção exigida (pré-registrado)
EXPECT = {"vinco": "vinco", "massa": "massa_menor", "massa+": "massa_maior", "desloca": "massa_deslocada", "farpa": "farpa", "dobra": "dobra"}

_BASE_LAB = None


def anchor(label, y, side):
    """Borda (lado da imagem) da região `label` na linha y do render frontal base."""
    global _BASE_LAB
    if _BASE_LAB is None:
        _BASE_LAB = fg.render("frente")[2]
    xs = np.nonzero(_BASE_LAB[int(y)] == label)[0]
    return (float(xs.min()), float(y) + 0.5) if side == "esq" else (float(xs.max() + 1), float(y) + 0.5)


def farpa(label, y, side, length, base):
    x, yy = anchor(label, y, side)
    return dict(kind="farpa", label=label, x=x, y=yy, ang=180.0 if side == "esq" else 0.0,
                length=length, base=base, z=40.0)


def dobra(label, y, side, depth, width):
    x, yy = anchor(label, y, side)
    return dict(kind="dobra", label=label, x=x, y=yy, ang=0.0 if side == "esq" else 180.0, depth=depth, width=width)


def vinco(label, x0, y0, x1, y1):
    return dict(kind="vinco", label=label, x0=x0, y0=y0, x1=x1, y1=y1, sigma=1.2, depth=0.35)


def cases():
    D = [
        ("D1_limpo", CAM_D1, []),
        ("D2_vinco40_barriga", CAM_D1, [vinco(5, 102, 215, 138, 234)]),
        ("D3_menor_peitoE", CAM_D1, [dict(kind="massa", label=3, sx=0.85, sy=0.85, sz=0.85)]),
        ("D4_desloca_nadegaD", CAM_D1, [dict(kind="desloca", label=7, dx=0.0, dy=10.0)]),
        ("D5_farpa8_coxaE", CAM_D1, [farpa(8, 330, "dir", 8.0, 2.5)]),
        ("D6_dobra6_bracoD", CAM_D1, [dobra(11, 185, "esq", 6.0, 2.5)]),
        ("D7_vinco15_barriga", CAM_D1, [vinco(5, 125, 210, 139, 215.5)]),
    ]
    T = [
        ("T0a_limpo", CAM_T0a, []),
        ("T0b_limpo_jitter", CAM_T0b, []),
        ("T0c_limpo_camera_grande", CAM_T0c, []),
        ("T1_vinco15_peitoD", CAM_T0a, [vinco(4, 93, 158, 107, 163.5)]),
        ("T2_vinco120_coxaD", CAM_T0a, [vinco(9, 90, 282, 108, 401)]),
        ("T3_menor_coxaD", CAM_T0a, [dict(kind="massa", label=9, sx=0.9, sy=1.0, sz=0.9)]),
        ("T4_desloca_peitoD_fora", CAM_T0a, [dict(kind="desloca", label=4, dx=-6.0, dy=0.0)]),
        ("T5_farpa6_bracoE", CAM_T0a, [farpa(10, 190, "dir", 6.0, 2.0)]),
        ("T6_dobra5_coxaE", CAM_T0a, [dobra(8, 360, "dir", 5.0, 2.5)]),
        ("T7_multiplo", CAM_T0c, [dict(kind="massa", label=6, sx=0.88, sy=0.88, sz=0.88),
                                  vinco(5, 95, 226, 152, 245),
                                  farpa(1, 75, "esq", 5.0, 2.0)]),
    ]
    CAM_T8 = (3.3, 11.0, 1.06, -0.8)
    T2 = [
        ("T8_limpo", CAM_T8, []),
        ("T9_farpa4_cabeca_sobre_cabelo", CAM_T8, [farpa(1, 70, "dir", 4.0, 2.0)]),
        ("T10_farpa6_antebracoD", CAM_T8, [farpa(11, 250, "esq", 6.0, 2.0)]),
        ("T11_maior_barriga", CAM_T8, [dict(kind="massa+", label=5, sx=1.08, sy=1.08, sz=1.08)]),
        ("T12_multiplo", CAM_T0c, [dict(kind="desloca", label=8, dx=0.0, dy=6.0),
                                   vinco(11, 58, 160, 64, 184.3),
                                   farpa(3, 175, "esq", 5.0, 2.0)]),
    ]
    CAM_T13 = (-2.0, 14.0, 1.05, 0.6)
    CAM_T14 = (4.0, -16.0, 1.04, 1.0)
    T3 = [
        ("T13_limpo_corte_pes", CAM_T13, []),
        ("T14_limpo_corte_cabeca", CAM_T14, []),
        ("T15_vinco30_barriga_corte", CAM_T13, [vinco(5, 100, 230, 129.5, 235.4)]),
        ("T16_menor_peitoD", CAM_T8, [dict(kind="massa", label=4, sx=0.88, sy=0.88, sz=0.88)]),
        ("T17_multiplo", CAM_T13, [farpa(9, 330, "esq", 6.0, 2.0),
                                   dict(kind="massa", label=10, sx=0.9, sy=1.0, sz=0.9),
                                   vinco(8, 134, 330, 140, 349.1)]),
    ]
    D4 = D + [
        ("D8_desloca_peitoD_fora", CAM_T0a, [dict(kind="desloca", label=4, dx=-6.0, dy=0.0)]),
        ("D9_multiplo_antigoT12", CAM_T0c, [dict(kind="desloca", label=8, dx=0.0, dy=6.0),
                                            vinco(11, 58, 160, 64, 184.3), farpa(3, 175, "esq", 5.0, 2.0)]),
        ("D10_menor_coxaD", CAM_T0a, [dict(kind="massa", label=9, sx=0.9, sy=1.0, sz=0.9)]),
    ]
    CAM_T18 = (38.0, 12.0, 1.03, -1.2)
    CAM_T19 = (-6.0, -12.0, 1.05, 1.8)
    T4 = [
        ("T18_limpo_corte_lateral", CAM_T18, []),
        ("T19_limpo_corte_cabeca", CAM_T19, []),
        ("T20_limiar_vinco15_raso", CAM_T18, [dict(vinco(5, 125, 210, 139, 215.5), depth=0.10)]),
        ("T21_limiar_menor_coxaE", CAM_T18, [dict(kind="massa", label=8, sx=0.94, sy=1.0, sz=0.94)]),
        ("T22_limiar_farpa7_pele", CAM_T18, [farpa(3, 178, "esq", 7.0, 2.0)]),
        ("T23_desloca_peitoE_fora", CAM_T18, [dict(kind="desloca", label=3, dx=5.0, dy=0.0)]),
        ("T24_desloca_coxaD_baixo", CAM_T19, [dict(kind="desloca", label=9, dx=0.0, dy=7.0)]),
        ("T25_desloca_bracoD_fora", CAM_T18, [dict(kind="desloca", label=11, dx=-4.0, dy=0.0)]),
        ("T26_menor_peitoE_com_id", CAM_T19, [dict(kind="massa", label=3, sx=0.9, sy=0.9, sz=0.9)]),
        ("T27_menor_peitoE_sem_id", CAM_T19, [dict(kind="massa", label=3, sx=0.9, sy=0.9, sz=0.9)], {"sem_id": True}),
        ("T28_multiplo", CAM_T0c, [dict(kind="desloca", label=6, dx=0.0, dy=6.0),
                                   vinco(9, 95, 330, 103, 353.7), farpa(10, 200, "dir", 4.0, 2.0)]),
    ]
    return D, T, T2, T3, D4, T4


EXPECT_DIR = {"D8_desloca_peitoD_fora": "mais separado", "D9_multiplo_antigoT12": "mais baixo",
              "D10_menor_coxaD": "menor", "T21_limiar_menor_coxaE": "menor", "T23_desloca_peitoE_fora": "mais separado",
              "T24_desloca_coxaD_baixo": "mais baixo", "T25_desloca_bracoD_fora": "mais separado",
              "T26_menor_peitoE_com_id": "menor", "T28_multiplo": "mais baixo", "T16_menor_peitoD": "menor", "T17_multiplo": "menor", "T11_maior_barriga": "maior", "T12_multiplo": "mais baixo", "D3_menor_peitoE": "menor", "D4_desloca_nadegaD": "mais baixo", "T3_menor_coxaD": "menor",
              "T4_desloca_peitoD_fora": "mais separado", "T7_multiplo": "menor"}


def oracle(view, defect):
    """Máscara verdadeira e impacto verdadeiro de UM defeito (câmera idêntica, sem alinhamento)."""
    YR, aR, _ = REF[view]
    YC, aC, _ = fg.render(view, [defect])
    e, ew = cp.error_map(YR, aR, YC, aC)
    raw = (np.abs(YR - YC) > 0.01) | (np.abs(aR - aC) > 0.01)
    imp = float(ew[ew > cp.TAU_VIS].sum())
    return cp.dilate(raw, 4), imp, float(ew.max())


def merge(view_results, has_ids=True):
    """Une blobs por (região, tipo) em cada vista; depois une as vistas (impacto = máximo entre vistas)."""
    per_key = {}
    for view, R in view_results.items():
        groups = {}
        for b in R["blobs"]:
            groups.setdefault((b["region"], b["type"]), []).append(b)
        for key, bl in groups.items():
            item = dict(view=view, impact=sum(b["mass"] for b in bl), peak=max(b["peak"] for b in bl),
                        area=sum(b["area"] for b in bl), blobs=bl,
                        type_conf=max(b["type_conf"] for b in bl), det_conf=max(b["det_conf"] for b in bl),
                        why=max(bl, key=lambda b: b["mass"])["why"])
            per_key.setdefault(key, []).append(item)
    # v2: dobra entradas da mesma região vindas de OUTRA vista com impacto < 25 % da maior da região
    entries = []
    for (reg, typ), items in per_key.items():
        best = max(items, key=lambda i: i["impact"])
        entries.append(dict(reg=reg, typ=typ, items=items, best=best, folded=[]))
    for reg in {e["reg"] for e in entries}:
        group = sorted([e for e in entries if e["reg"] == reg], key=lambda e: -e["best"]["impact"])
        main = group[0]
        for e in group[1:]:
            if e["best"]["view"] != main["best"]["view"] and e["best"]["impact"] < FOLD_FRAC * main["best"]["impact"]:
                main["folded"].append(e)
                e["dead"] = True
    out = []
    for e in entries:
        if e.get("dead"):
            continue
        reg, typ, items, best = e["reg"], e["typ"], list(e["items"]), e["best"]
        for f in e["folded"]:
            items += f["items"]
        R = view_results[best["view"]]
        rinfo = next((r for r in R["regions"] if r["regiao"] == fg.LABELS[reg]), {})
        segs = [s for s in R["segments"] if s["regiao"] == fg.LABELS[reg]]
        out.append(dict(regiao=fg.LABELS[reg], region_id=reg, tipo=typ, impacto=round(best["impact"], 2),
                        erro_local_max=round(best["peak"], 4), area_px=best["area"],
                        direcao=rinfo.get("direcao", []), vista=best["view"],
                        vistas=sorted({i["view"] for i in items}),
                        tambem_visivel=[f"{f['typ']} na vista {f['best']['view']} (impacto {f['best']['impact']:.1f})"
                                        for f in e["folded"]],
                        confianca=round(0.5 * best["det_conf"] + 0.5 * best["type_conf"], 2),
                        conf_deteccao=round(best["det_conf"], 2), conf_tipo=round(best["type_conf"], 2),
                        motivo=best["why"], silhueta=segs[:3], _items=items))
    out.sort(key=lambda d: -d["impacto"])
    main, sec = suppress_secondaries(out, has_ids)
    for k, d in enumerate(main):
        d["rank"] = k + 1
        d["sugestao"] = suggest(d)
    for d in sec:
        d["rank"] = None
        d["sugestao"] = f"efeito de {d['causa']}: corrigir a causa primeiro"
    return main, sec


PRIMARY_TYPES = ("massa_deslocada", "massa_maior", "massa_menor")
SEC_CHANGED_FRAC = 0.20   # (d) fração mínima de pixels de B que mudaram de rótulo
SEC_INVOLVE_FRAC = 0.50   # (e) fração desses que envolve a região de A


def suppress_secondaries(out, has_ids):
    """v4 (S0–S2): rebaixa B a secundário de A quando a mudança de rótulo de B é explicada pela região de A.
    Inspirado em correlação de alarmes (causa raiz × sintoma) e em non-max merging: nada é apagado."""
    if not has_ids:
        return out, []
    kept, sec = [], []
    for B in out:  # out já está em ordem decrescente de impacto
        area = sum(b["area"] for it in B["_items"] for b in it["blobs"])
        changed = sum(b["lab_changed"] for it in B["_items"] for b in it["blobs"])
        cause = None
        if B["tipo"] not in ("farpa", "dobra") and area > 0 and changed >= SEC_CHANGED_FRAC * area:
            for A in kept:
                if A["tipo"] not in PRIMARY_TYPES or A["region_id"] == B["region_id"] or A["impacto"] <= B["impacto"]:
                    continue
                inv = sum(b["involve"].get(A["region_id"], 0) for it in B["_items"] for b in it["blobs"])
                if inv >= SEC_INVOLVE_FRAC * changed:
                    cause = A
                    break   # kept está em ordem decrescente: o primeiro que serve é o de maior impacto
        B["pix_rotulo_mudado"] = changed
        if cause is None:
            kept.append(B)
        else:
            B["causa"] = f"{cause['tipo']} em {cause['regiao']}"
            B["causa_regiao"] = cause["regiao"]
            sec.append(B)
    return kept, sec


def suggest(d):
    t, r = d["tipo"], d["regiao"]
    return {
        "farpa": f"remover saliência em {r}: vértice/osso de skin puxando para fora",
        "dobra": f"desfazer entalhe em {r}: pesos de skin ou corretivo colapsando a borda",
        "vinco": f"suavizar vinco em {r}: normais/sombreamento ou corretivo marcando linha",
        "massa_menor": f"aumentar volume de {r}" + (f" ({', '.join(d['direcao'])})" if d["direcao"] else ""),
        "massa_maior": f"reduzir volume de {r}" + (f" ({', '.join(d['direcao'])})" if d["direcao"] else ""),
        "massa_deslocada": f"reposicionar {r}" + (f" ({', '.join(d['direcao'])})" if d["direcao"] else ""),
    }.get(t, f"revisar tom/sombreamento em {r}")


REF = {}


def run_case(name, cam, defects, outdir, opts=None):
    opts = opts or {}
    has_ids = not opts.get("sem_id", False)
    t0 = time.time()
    vr = {}
    for view in ("frente", "costas"):
        YR, aR, lR = REF[view]
        YC, aC, lC = fg.render(view, defects, cam)
        vr[view] = cp.analyze_view(YR, aR, lR, YC, aC, lC if has_ids else None)
    disc, sec = merge(vr, has_ids)
    # verdade
    truth = []
    for k, d in enumerate(defects):
        per_view = {}
        for view in ("frente", "costas"):
            per_view[view] = oracle(view, d)
        V = max(v[2] for v in per_view.values())
        vis = "visivel" if V >= VIS_REQ else ("zona_de_limiar" if V >= cp.TAU_VIS else "abaixo_do_visivel")
        expect = "sombreamento" if (not has_ids and d["kind"] in ("massa", "massa+")) else EXPECT[d["kind"]]
        truth.append(dict(k=k, kind=d["kind"], label=d["label"], expect=expect, per_view=per_view,
                          oracle_impact=max(v[1] for v in per_view.values()), V=V, vis=vis))
    # casamento (lista principal e secundários)
    for d in disc + sec:
        d["acerta"] = []
        for it in d["_items"]:
            for b in it["blobs"]:
                for t in truth:
                    if (b["mask"] & t["per_view"][it["view"]][0]).any():
                        d["acerta"].append(t["k"])
        d["acerta"] = sorted(set(d["acerta"]))
    found = []
    for t in truth:
        m = [d for d in disc if t["k"] in d["acerta"] and d["region_id"] == t["label"]]
        best = max(m, key=lambda d: d["impacto"]) if m else None
        found.append(dict(defeito=t["kind"], regiao=fg.LABELS[t["label"]], esperado=t["expect"],
                          detectado=best is not None, tipo=best["tipo"] if best else None,
                          tipo_ok=bool(best and best["tipo"] == t["expect"]),
                          impacto=best["impacto"] if best else 0.0, rank=best["rank"] if best else None,
                          direcao=best["direcao"] if best else [], oracle_impact=round(t["oracle_impact"], 2),
                          oraculo_pico=round(t["V"], 4), visibilidade=t["vis"]))
    fps = [d for d in disc if not d["acerta"]]
    def is_false_secondary(d):
        regs = {truth[k]["label"] for k in d["acerta"]}
        return bool(d["acerta"]) and d["region_id"] not in regs
    sec_false_after = [f"{d['regiao']}/{d['tipo']}" for d in disc if is_false_secondary(d)]
    sec_false_before = [f"{d['regiao']}/{d['tipo']}" for d in disc + sec if is_false_secondary(d)]
    sec_wrongly = [f"{d['regiao']}/{d['tipo']}" for d in sec if not is_false_secondary(d)]
    cam_err = {}
    for view, R in vr.items():
        tx, ty, s, th = R["camera_est"]
        # erro de translação medido no centróide da referência
        mx, my = R["align"]["mref"]
        def mp(c):
            a = math.radians(c[3]); ca, sa = math.cos(a), math.sin(a)
            return (c[2] * (ca * (mx - 120) - sa * (my - 240)) + 120 + c[0],
                    c[2] * (sa * (mx - 120) + ca * (my - 240)) + 240 + c[1])
        pe, pt = mp((tx, ty, s, th)), mp(cam)
        cam_err[view] = dict(trans_px=round(math.hypot(pe[0] - pt[0], pe[1] - pt[1]), 3),
                             escala_pct=round(abs(s / cam[2] - 1) * 100, 3), rot_graus=round(abs(th - cam[3]), 3),
                             residuo_px=round(R["align"]["residual_px"], 4), avaliacoes=R["align"]["evals"],
                             estimado=dict(tx=round(tx, 3), ty=round(ty, 3), s=round(s, 5), theta=round(th, 3)))
    write_outputs(name, cam, defects, vr, disc, outdir, sec, has_ids)
    res = dict(caso=name, camera=cam, passe_id_candidata=has_ids, discrepancias=len(disc), falsos_positivos=len(fps),
               secundarios=[f"{d['regiao']}/{d['tipo']} <- {d['causa']}" for d in sec],
               secundarios_falsos_antes=sec_false_before, secundarios_falsos_restantes=sec_false_after,
               suprimidos_que_eram_proprios=sec_wrongly,
               fp_detalhe=[f"{d['regiao']}/{d['tipo']} imp={d['impacto']}" for d in fps],
               defeitos=found, alinhamento=cam_err,
               ew_max={v: round(R["ew_max"], 4) for v, R in vr.items()},
               zero_visivel=all(R["ew_max"] <= cp.TAU_VIS and
                                all(abs(s["d"]) <= cp.TAU_SIL for s in R["samples"] if s["d"] is not None)
                                for R in vr.values()),
               fora_do_quadro={v: R["fora_do_quadro"] for v, R in vr.items()},
               segundos=round(time.time() - t0, 1))
    if name in EXPECT_DIR:
        exp = EXPECT_DIR[name]
        tgt = [f for f in found if f["esperado"] in ("massa_menor", "massa_maior", "massa_deslocada")]
        res["direcao_esperada"] = exp
        res["direcao_ok"] = bool(tgt and exp in tgt[0]["direcao"])
        res["direcao_exigida"] = bool(tgt and tgt[0]["visibilidade"] == "visivel")
    return res


def clean(d):
    return {k: v for k, v in d.items() if not k.startswith("_")}


def write_outputs(name, cam, defects, vr, disc, outdir, sec=(), has_ids=True):
    od = os.path.join(outdir, name)
    os.makedirs(od, exist_ok=True)
    rep = dict(caso=name, limiares=dict(tau_vis=cp.TAU_VIS, tau_sil_px=cp.TAU_SIL, janela="5x5"),
               zero_visivel_definicao="max e_w <= tau_vis e |desvio silhueta| <= tau_sil",
               discrepancias=[clean(d) for d in disc], secundarios=[clean(d) for d in sec],
               passe_id_candidata=has_ids,
               supressao="ativa" if has_ids else "desligada (sem passe de ID da candidata)", vistas={})
    for view, R in vr.items():
        rep["vistas"][view] = dict(fora_do_quadro=R["fora_do_quadro"], alinhamento=dict(camera_estimada=R["camera_est"],
                                                    residuo_px=R["align"]["residual_px"]),
                                   erro_local_max=R["ew_max"], mm_por_px=R["mm_per_px"],
                                   regioes=R["regions"], silhueta_trechos=R["segments"])
        with open(os.path.join(od, f"perfil_silhueta_{view}.csv"), "w") as f:
            f.write("y,altura_mm,desvio_esq_px,desvio_dir_px\n")
            for r in R["profile"]:
                f.write(f"{r['y']},{r['altura_mm']},{'' if r['esq_px'] is None else r['esq_px']},"
                        f"{'' if r['dir_px'] is None else r['dir_px']}\n")
        # mapa de calor
        ew = R["ew"]
        h = np.clip(ew / (4 * cp.TAU_VIS), 0, 1)
        heat = cv2.applyColorMap((h * 255).astype(np.uint8), cv2.COLORMAP_INFERNO)
        base = cv2.cvtColor(np.clip(REF[view][0] * 255, 0, 255).astype(np.uint8), cv2.COLOR_GRAY2BGR)
        over = base.copy()
        for b in R["blobs"]:
            x0, y0, x1, y1 = b["bbox"]
            cv2.rectangle(over, (x0 - 2, y0 - 2), (x1 + 2, y1 + 2), (0, 0, 255), 1)
        cand = cv2.cvtColor(np.clip(R["YCw"] * 255, 0, 255).astype(np.uint8), cv2.COLOR_GRAY2BGR)
        cv2.imwrite(os.path.join(od, f"painel_{view}.png"), np.hstack([base, cand, heat, over]))
    with open(os.path.join(od, "relatorio.json"), "w") as f:
        json.dump(rep, f, ensure_ascii=False, indent=1, default=float)
    with open(os.path.join(od, "relatorio.txt"), "w") as f:
        f.write(f"Caso {name}\n")
        if not disc:
            f.write("Nenhuma diferença visível (pelos limiares declarados).\n")
        for d in disc:
            f.write(f"{d['rank']}. [{d['tipo']}] {d['regiao']} — impacto {d['impacto']}, erro local máx "
                    f"{d['erro_local_max']}, área {d['area_px']} px, vista {d['vista']}, conf {d['confianca']}\n"
                    f"   direção: {', '.join(d['direcao']) or '—'}; motivo: {d['motivo']}\n"
                    f"   corrigir: {d['sugestao']}\n")
        for d in sec:
            f.write(f"   (secundário) [{d['tipo']}] {d['regiao']} — impacto {d['impacto']}; efeito de {d['causa']}\n")
        if not has_ids:
            f.write("AVISO: sem passe de ID da candidata — sem supressão de secundários; massa interna sai como "
                    "'sombreamento'.\n")


def main():
    which = sys.argv[1] if len(sys.argv) > 1 else "todos"
    outdir = sys.argv[2] if len(sys.argv) > 2 else "../../../results/python_mirror_v4"
    os.makedirs(outdir, exist_ok=True)
    for v in ("frente", "costas"):
        REF[v] = fg.render(v)
    D, T, T2, T3, D4, T4 = cases()
    sets = {"dev": D, "teste": T, "teste2": T2, "teste3": T3, "dev4": D4, "teste4": T4}
    sel = sum((sets[k] for k in ("dev4", "teste", "teste2", "teste3", "teste4")), []) if which == "todos" else sets[which]
    results = []
    for c in sel:
        r = run_case(c[0], c[1], c[2], outdir, c[3] if len(c) > 3 else None)
        results.append(r)
        print(json.dumps(r, ensure_ascii=False), flush=True)
    with open(os.path.join(outdir, f"resumo_{which}.json"), "w") as f:
        json.dump(results, f, ensure_ascii=False, indent=1)


if __name__ == "__main__":
    main()
