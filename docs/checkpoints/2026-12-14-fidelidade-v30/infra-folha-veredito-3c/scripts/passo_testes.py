#!/usr/bin/env python3
"""05_testes: biblioteca unica + gerador + piloto do comparador (excluido do C2).

Piloto = 18 jobs do plano_piloto rodados no comparador real infra3 para provar
o pipeline ponta a ponta. Desfecho do piloto NAO e evidencia C2 e nao ajusta
criterio nenhum (desenho congelado na etapa 02, antes deste passo).
"""
import copy, json, os, sys, tempfile
from pathlib import Path
os.nice(10)  # baixa prioridade sem inanição total sob contenção
import numpy as np
from PIL import Image
BASE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE / "biblioteca"))
sys.path.insert(0, "/home/hatch/workspace/scratch/infra-folha-veredito-id-2026-12-14/codigo")
import kit_folha_id as kit
import comparador_id

checks, detalhe = {}, {}
def reg(nome, cond):
    checks[nome] = bool(cond)
    print(nome, checks[nome], flush=True)

# --- estatistica: valores conhecidos (3b + success-run classico)
reg("wilson_6_17_bate_3b", kit.wilson(6, 17) == [0.1731, 0.5871] or
    abs(kit.wilson(6, 17)[0] - 0.173) < 0.001)
reg("cp_19_20", abs(kit.clopper_pearson(19, 20)[0] - 0.7513) < 0.001)
reg("n_forte_95_0falha_59", kit.n_minimo_forte(0.95, 0) == 59)
reg("n_forte_95_1falha_93", kit.n_minimo_forte(0.95, 1) == 93)
reg("n_forte_90_0falha_29", kit.n_minimo_forte(0.90, 0) == 29)
reg("cp_lower_30_30_acima_090", kit.cp_lower_unilateral(30, 30) >= 0.90)
reg("poder_herdado_n20_p90", abs(kit.poder_herdado(20, 0.90)[1] - 0.3917) < 0.001)

# --- manifesto: exemplo 3b positivo + negativos
ex = json.loads(Path("/home/hatch/workspace/scratch/infra-folha-veredito-id-3b-2026-12-14"
                     "/out/manifesto_exemplo.json").read_text())
def recusa(man):
    try:
        kit.validar_manifesto(man, estrito=True); return False
    except ValueError:
        return True
reg("exemplo_3b_estrito_ok", not recusa(copy.deepcopy(ex)))
for nome, mut in [
    ("neg_hide_body_010", lambda m: m.update(hide=["dress_001*", "panties_001*", "body_010*"])),
    ("neg_hide_incompleto", lambda m: m.update(hide=["dress_001*"])),
    ("neg_com_roupa", lambda m: m.update(sem_roupa=False)),
    ("neg_diag", lambda m: m.update(diag=True)),
    ("neg_sem_motivo", lambda m: m["referencia"]["costas"].pop("motivo_sem_equivalente")),
    ("neg_celula_sem_id", lambda m: m["variantes"]["depois"]["frente"].pop("id")),
    ("neg_celula_ausente", lambda m: m["variantes"]["depois"].pop("perfil")),
    ("neg_vistas_vazio", lambda m: m.update(vistas=[])),
    ("neg_ref_sem_id", lambda m: m["referencia"]["frente"].pop("id")),
]:
    m = copy.deepcopy(ex); mut(m); reg(nome, recusa(m))

# --- conferir passe de ID sintetico
with tempfile.TemporaryDirectory() as td:
    td = Path(td)
    lab = np.zeros((80, 60), np.uint8); lab[10:70, 15:45] = 5; lab[10:30, 15:30] = 4
    cor = np.zeros((80, 60, 4), np.uint8); cor[lab > 0] = [200, 170, 150, 255]
    Image.fromarray(cor).save(td / "v.png")
    Image.fromarray((lab.astype(np.uint16) * 16).astype(np.uint8)).save(td / "v.id.png")
    r = kit.conferir_passe_id(td / "v.png", td / "v.id.png", espera=[4, 5])
    reg("id_x16_positivo", r["passa"] and r["codificacao"] == "x16")
    Image.fromarray(lab).save(td / "v2.id.png")
    r = kit.conferir_passe_id(td / "v.png", td / "v2.id.png", cod="cru", espera=[4, 5])
    reg("id_cru_positivo", r["passa"])
    lab13 = lab.copy(); lab13[0, 0] = 13
    Image.fromarray(lab13).save(td / "v3.id.png")
    reg("neg_id_rotulo_13", not kit.conferir_passe_id(td / "v.png", td / "v3.id.png")["passa"])
    Image.fromarray(np.zeros_like(lab)).save(td / "v4.id.png")
    reg("neg_id_vazio_iou", not kit.conferir_passe_id(td / "v.png", td / "v4.id.png")["passa"])
    reg("neg_id_regiao_ausente",
        not kit.conferir_passe_id(td / "v.png", td / "v.id.png", espera=[9])["passa"])

# --- gerador: determinismo + geometria do plano piloto
piloto = json.loads((BASE / "out/plano_piloto.json").read_text())["jobs"]
reg("piloto_18_jobs", len(piloto) == 18)
reg("piloto_larguras_exatas", all(j["largura"] in (2.0, 2.828, 4.0) for j in piloto))
j0 = piloto[0]
faixa = next(f for f in kit.DESENHO_C2["faixas_d_vis"] if f[0] <= j0["d_vis"] < f[1])
j0b, mask_b, _ = kit.gerar_job(j0["seed"], j0["largura"], j0["categoria"], faixa, j0["slot"])
reg("gerador_deterministico", j0b == j0 and int(mask_b.sum()) == j0["foot_px"])
med = kit.medir_pegada(mask_b, kit.hospedeiro(j0["view"])[1])
reg("medir_pegada_reconfere", med["foot_px"] == j0["foot_px"]
    and med["largura"] == j0["largura"] and med["categoria"] == j0["categoria"])

# --- sintetizar: as 4 subfamilias (amostra do plano, geometria apenas)
plano = json.loads((BASE / "out/plano_c2.json").read_text())["jobs"]
for sub in ("fora", "dentro", "sombra", "fronteira"):
    job = min((j for j in plano if j["subfamilia"] == sub),
              key=lambda j: j["tentativas_aceitacao"])
    faixa = next(f for f in kit.DESENHO_C2["faixas_d_vis"] if f[0] <= job["d_vis"] < f[1])
    job2, mask, view = kit.gerar_job(job["seed"], job["largura"], job["categoria"],
                                     faixa, job["slot"])
    Y, alfa, lab = kit.hospedeiro(view)
    Yc, ac, lc = kit.sintetizar_candidato(job, mask)
    if sub == "fora":
        ok = bool((ac[mask] == 1).all() and (alfa[mask] < 0.5).all() and (lc[mask] > 0).all())
    elif sub == "dentro":
        ok = bool((ac[mask] == 0).all() and (alfa[mask] >= 0.5).all() and (lc[mask] == 0).all())
    elif sub == "sombra":
        ok = bool((lc[mask] == lab[mask]).all() and np.abs(Yc[mask] - Y[mask]).max() > 0.01)
    else:
        ok = bool((lc[mask] != lab[mask]).any() and np.abs(Yc[mask] - Y[mask]).max() > 0.01)
    reg(f"sintetizar_{sub}", ok and job2 == job)

# --- analise: decisao congelada em dados sinteticos
def sint(passa_por_largura):
    res = []
    for largura, k in passa_por_largura.items():
        for cat in ("borda", "pele"):
            for i in range(30):
                res.append({"largura": largura, "categoria": cat, "d_vis": 12.0,
                            "entregue": i < k, "peak": 0.1 if i < k else 0.0})
    return res
reg("analise_limiar_2828", kit.analisar_c2(sint({2.0: 10, 2.828: 29, 4.0: 30}))
    ["limiar_confiavel_herdado"] == 2.828)
reg("analise_sem_limiar", kit.analisar_c2(sint({2.0: 10, 2.828: 20, 4.0: 25}))
    ["limiar_confiavel_herdado"] is None)
reg("analise_nao_monotono_sem_limiar_cedo",
    kit.analisar_c2(sint({2.0: 30, 2.828: 10, 4.0: 30}))["limiar_confiavel_herdado"] == 4.0)

# --- piloto no comparador real (pipeline; NAO e evidencia C2)
def rgb_de_Y(Y):
    g = np.clip(np.round(Y * 255), 0, 255).astype(np.uint8)
    return np.stack([g, g, g], axis=2)
def sobrepoe(a, b, pad=2):
    return not (a[2] + pad < b[0] or b[2] + pad < a[0] or a[3] + pad < b[1] or b[3] + pad < a[1])
piloto_res = []
for job in piloto:
    faixa = next(f for f in kit.DESENHO_C2["faixas_d_vis"] if f[0] <= job["d_vis"] < f[1])
    job2, mask, view = kit.gerar_job(job["seed"], job["largura"], job["categoria"],
                                     faixa, job["slot"])
    assert job2 == job, f"plano piloto divergiu ao regenerar: {job['chave']}"
    Y, alfa, lab = kit.hospedeiro(view)
    Yc, ac, lc = kit.sintetizar_candidato(job, mask)
    out = comparador_id.compare_id(rgb_de_Y(Yc), rgb_de_Y(Y), id_pair=(lc, lab))
    discs = out["discrepancies"][:5]
    peaks = [d["peak_max_local"] for d in discs
             if d["peak_max_local"] > kit.TAU_VIS and sobrepoe(d["bbox"], job["bbox_pegada"])]
    piloto_res.append({**{k: job[k] for k in ("chave", "largura", "categoria", "d_vis",
                                              "subfamilia", "forma", "hospedeiro_nome")},
                       "entregue": bool(peaks), "peak": max(peaks) if peaks else 0.0,
                       "max_local_global": out["global"]["max_local"],
                       "n_discrepancias": len(out["discrepancies"])})
    print("piloto", job["chave"], "entregue", bool(peaks), flush=True)
# C1 identicos
c1 = []
for view in ("frente", "costas"):
    Y, alfa, lab = kit.hospedeiro(view)
    out = comparador_id.compare_id(rgb_de_Y(Y), rgb_de_Y(Y), id_pair=(lab, lab))
    c1.append({"view": view, "discrepancias": len(out["discrepancies"]),
               "max_local": out["global"]["max_local"]})
reg("c1_identicos_zero", all(c["discrepancias"] == 0 and c["max_local"] == 0.0 for c in c1))
reg("piloto_pipeline_completo", len(piloto_res) == 18)

detalhe = {"piloto_resultados": piloto_res, "c1_identicos": c1,
           "piloto_entregues": sum(r["entregue"] for r in piloto_res),
           "nota": "piloto excluido do confirmatorio; desfecho nao ajusta criterio"}
out = {"checks": checks, "todos_passam": all(checks.values()), **detalhe}
(BASE / "resultados/testes.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print("testes", sum(checks.values()), "/", len(checks), "piloto entregues",
      detalhe["piloto_entregues"], "/18")
if not out["todos_passam"]:
    raise SystemExit(1)
