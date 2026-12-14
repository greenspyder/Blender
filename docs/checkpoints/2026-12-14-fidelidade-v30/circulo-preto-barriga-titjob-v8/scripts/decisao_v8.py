#!/usr/bin/env python3
"""decidir_v8 fail-closed (offline, sem Godot) — avanco sobre v7 decidir() 6/6.

Achado v8: a decidir() v7 NAO e fail-closed: max_local=NaN ou peito=NaN passa
pelas comparacoes (NaN>x e False) e sai FILL10_FLAT05; chave ausente levanta
KeyError; antes inconsistente (0px mas nao-liso, ou >0px mas liso) cai em
FILL/NENHUMA sem re-medicao. decidir_v8 valida tipo/finitude/faixa e
consistencia ANTES de qualquer dose, mantem semantica v7 nos 6 casos e nas
fronteiras inclusivas (max_local==0,30 e |peito|==0,5mm passam; acima rejeita).
Grade exaustiva 768 combinacoes com invariantes. Orcamento de erro de centro
invertido: raio maximo (pior direcao) p/ mask>=0,90/0,85/0,80 + eixos.
Dose NAO presumida: snippet copia byte-identica v7, doses nascem 0."""
import hashlib, itertools, json, math, shutil
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
guarda = json.loads((BASE / "out/guarda.json").read_text())
assert guarda["decisao"].startswith("OFFLINE"), "guarda liberou render: redesenhar plano p/ render, nao rodar offline"
src = S / "circulo-preto-barriga-titjob-v7-2026-12-14/out/navel_mask_uniforms.gdshaderinc"
sha = hashlib.sha256(src.read_bytes()).hexdigest()
assert sha == "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855", sha
CX, CY, CZ = 0.0, 0.415, 0.093; SX, SY = 0.042, 0.050

def decidir_v7(m):  # replica fiel da v7, so p/ demonstrar o buraco
    if not (m["trio_fechado"] and m["fila_livre"] and m["glb_unico"]):
        return "BLOQUEADO_GUARDA"
    if m["antes_px_escuros"] == 0 and m["antes_liso_visual"]:
        return "NENHUMA_DOSE"
    if m["max_local_fill10_flat05"] > 0.30: return "REJEITAR_DOSE"
    if abs(m["peito_disp_mm"]) > 0.5: return "REJEITAR_DOSE"
    if not m["hide_ok_v30_ok"]: return "BLOQUEADO_GUARDA"
    return "FILL10_FLAT05"

BOOLS = ["trio_fechado", "fila_livre", "glb_unico", "antes_liso_visual", "hide_ok_v30_ok"]
def decidir_v8(m):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    faltam = [k for k in BOOLS + ["antes_px_escuros", "max_local_fill10_flat05", "peito_disp_mm"] if k not in m]
    if faltam:
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": f"chaves ausentes {faltam}; nao presumir"}
    for k in BOOLS:
        if not isinstance(m[k], bool):
            return {"decisao": "BLOQUEADO_ENTRADA", "motivo": f"{k} nao-bool {m[k]!r}"}
    px, ml, pe = m["antes_px_escuros"], m["max_local_fill10_flat05"], m["peito_disp_mm"]
    if isinstance(px, bool) or not isinstance(px, int) or px < 0:
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": f"antes_px_escuros invalido {px!r}"}
    for nome, v in [("max_local", ml), ("peito_disp_mm", pe)]:
        if isinstance(v, bool) or not isinstance(v, (int, float)) or not math.isfinite(v):
            return {"decisao": "BLOQUEADO_ENTRADA", "motivo": f"{nome} nao-finito/nao-numerico {v!r}; fail-closed (v7 deixava NaN passar)"}
    if ml < 0:
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": f"max_local negativo {ml}"}
    if (px == 0) != m["antes_liso_visual"]:
        return {"decisao": "BLOQUEADO_INCONSISTENTE",
                "motivo": f"antes_px={px} x liso_visual={m['antes_liso_visual']} divergem; re-medir limiar/folha, sem dose nem dispensa"}
    if not (m["trio_fechado"] and m["fila_livre"] and m["glb_unico"]):
        return {"decisao": "BLOQUEADO_GUARDA", "motivo": "trio/fila/GLB unico nao liberados; offline, sem render nem dose"}
    if px == 0:
        return {"decisao": "NENHUMA_DOSE", "motivo": "antes 0px e barriga lisa na folha sem roupa; nao presumir dose"}
    if ml > 0.30:
        return {"decisao": "REJEITAR_DOSE", "motivo": f"max_local {ml} > 0,30"}
    if abs(pe) > 0.5:
        return {"decisao": "REJEITAR_DOSE", "motivo": f"peito disp {pe}mm != ~0 (H16 perfeito nao iterar)"}
    if not m["hide_ok_v30_ok"]:
        return {"decisao": "BLOQUEADO_GUARDA", "motivo": "hide dress_001*+panties_001*/body_010* ou V30 lado a lado nao conferidos"}
    return {"decisao": "FILL10_FLAT05", "motivo": "circulo reapareceu medido; fill10+flat0,5 recentrado, composto no shader final, nunca override; flat0,7 sem ganho"}

base = {"trio_fechado": True, "fila_livre": True, "glb_unico": True, "antes_px_escuros": 0,
        "antes_liso_visual": True, "max_local_fill10_flat05": 0.0185, "peito_disp_mm": 0.0, "hide_ok_v30_ok": True}
reap = dict(base, antes_px_escuros=120, antes_liso_visual=False)
casos_v7 = {"liso_0px_v2": (dict(base), "NENHUMA_DOSE"),
 "reaparece_medido": (dict(reap), "FILL10_FLAT05"),
 "reaparece_max_local_alto": (dict(reap, max_local_fill10_flat05=0.41), "REJEITAR_DOSE"),
 "reaparece_peito_move": (dict(reap, peito_disp_mm=2.0), "REJEITAR_DOSE"),
 "guarda_fechada": (dict(reap, trio_fechado=False), "BLOQUEADO_GUARDA"),
 "sem_hide_v30": (dict(reap, hide_ok_v30_ok=False), "BLOQUEADO_GUARDA")}
for k, (m, esp) in casos_v7.items():
    assert decidir_v7(m) == esp and decidir_v8(m)["decisao"] == esp, k
# buracos da v7 -> fechados na v8
buracos = {}
for nome, m in [("max_local_NaN", dict(reap, max_local_fill10_flat05=float("nan"))),
                ("peito_NaN", dict(reap, peito_disp_mm=float("nan"))),
                ("max_local_inf", dict(reap, max_local_fill10_flat05=float("inf"))),
                ("0px_nao_liso", dict(base, antes_liso_visual=False)),
                ("px120_liso", dict(reap, antes_liso_visual=True))]:
    buracos[nome] = {"v7": decidir_v7(m), "v8": decidir_v8(m)}
assert buracos["max_local_NaN"]["v7"] == "FILL10_FLAT05"  # o buraco, provado
assert buracos["peito_NaN"]["v7"] == "FILL10_FLAT05"
assert all(v["v8"]["decisao"].startswith("BLOQUEADO") for v in buracos.values())
sem_chave = dict(reap); del sem_chave["hide_ok_v30_ok"]
try:
    decidir_v7(sem_chave); v7_sem = "sem erro"
except KeyError:
    v7_sem = "KeyError"
buracos["chave_ausente"] = {"v7": v7_sem, "v8": decidir_v8(sem_chave)}
assert v7_sem == "KeyError" and buracos["chave_ausente"]["v8"]["decisao"] == "BLOQUEADO_ENTRADA"
# fronteiras inclusivas
front = {"max_local_0,30": decidir_v8(dict(reap, max_local_fill10_flat05=0.30))["decisao"],
 "max_local_0,300001": decidir_v8(dict(reap, max_local_fill10_flat05=0.300001))["decisao"],
 "peito_+0,5": decidir_v8(dict(reap, peito_disp_mm=0.5))["decisao"],
 "peito_-0,5": decidir_v8(dict(reap, peito_disp_mm=-0.5))["decisao"],
 "peito_0,500001": decidir_v8(dict(reap, peito_disp_mm=0.500001))["decisao"]}
assert front == {"max_local_0,30": "FILL10_FLAT05", "max_local_0,300001": "REJEITAR_DOSE",
 "peito_+0,5": "FILL10_FLAT05", "peito_-0,5": "FILL10_FLAT05", "peito_0,500001": "REJEITAR_DOSE"}, front
# grade exaustiva + invariantes
cont = {}
n = 0
for trio, fila, glb, hide in itertools.product([True, False], repeat=4):
    for px, liso in [(0, True), (120, False), (0, False), (120, True)]:
        for ml in (0.0185, 0.30, 0.300001):
            for pe in (0.0, 0.5, -0.5, 0.500001):
                m = {"trio_fechado": trio, "fila_livre": fila, "glb_unico": glb,
                     "antes_px_escuros": px, "antes_liso_visual": liso,
                     "max_local_fill10_flat05": ml, "peito_disp_mm": pe, "hide_ok_v30_ok": hide}
                d = decidir_v8(m)["decisao"]; n += 1; cont[d] = cont.get(d, 0) + 1
                if d == "FILL10_FLAT05":
                    assert trio and fila and glb and hide and px > 0 and not liso and ml <= 0.30 and abs(pe) <= 0.5
                if d == "NENHUMA_DOSE":
                    assert trio and fila and glb and px == 0 and liso
                if (px == 0) != liso:
                    assert d == "BLOQUEADO_INCONSISTENTE"
assert n == 768, n
# orcamento de erro de centro invertido (mask analitica do snippet)
def ss(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
def mask(x, y, z=CZ, cy=CY):
    g0 = min(cy + 0.085, 0.50); g1 = min(cy + 0.125, 0.54)
    return math.exp(-((x - CX) / SX) ** 2) * math.exp(-((y - cy) / SY) ** 2) * ss(0.03, 0.07, z) * (1 - ss(g0, g1, y))
def raio_dir(lim, ang):
    lo, hi = 0.0, 0.08
    for _ in range(60):
        mid = (lo + hi) / 2
        if mask(mid * math.cos(ang), CY + mid * math.sin(ang)) >= lim: lo = mid
        else: hi = mid
    return lo * 1000
orc = {}
for lim in (0.90, 0.85, 0.80):
    raios = [(raio_dir(lim, math.radians(a / 2)), a / 2) for a in range(720)]
    pior = min(raios); melhor = max(raios)
    orc[f"mask_ge_{lim}"] = {"raio_pior_direcao_mm": round(pior[0], 2), "angulo_pior_graus": pior[1],
        "raio_melhor_direcao_mm": round(melhor[0], 2), "angulo_melhor_graus": melhor[1],
        "eixo_x_mm": round(raio_dir(lim, 0), 2), "eixo_y_cima_mm": round(raio_dir(lim, math.pi / 2), 2),
        "eixo_y_baixo_mm": round(raio_dir(lim, -math.pi / 2), 2)}
# centro re-medido +-50mm em y: gate com teto protege apice H16?
gate = {f"cy_{cy}": {"g0": round(min(cy + 0.085, 0.50), 3), "g1": round(min(cy + 0.125, 0.54), 3),
        "mask_apice_y065": mask(0, 0.65, z=0.10, cy=cy), "mask_no_centro": round(mask(0, cy, cy=cy), 4)}
        for cy in (0.365, 0.415, 0.465)}
assert all(v["mask_apice_y065"] == 0.0 for v in gate.values())
checks = {"casos_v7_preservados": "6/6", "buracos_v7_fechados": f"{len(buracos)}/{len(buracos)}",
          "fronteiras": front, "grade_exaustiva_n": n, "grade_distribuicao": cont,
          "invariantes_fill_nenhuma": True, "apice_H16_zero_cy_pm50mm": True, "guarda_offline": True}
out = {"snippet_sha256": sha, "centro": [CX, CY, CZ], "sigma": [SX, SY], "doses_nascem": [0.0, 0.0],
       "buracos_v7_fechados_v8": buracos, "fronteiras_inclusivas": front,
       "grade_exaustiva": {"n": n, "distribuicao": cont},
       "orcamento_erro_centro_mm": orc, "gate_centro_y_pm50mm": gate, "checks": checks,
       "preflight_base_final": "trio fechado hash+folha+fila livre+GLB unico -> reimport/mtime -> hide dress_001*+panties_001* body_010* mantido DIAG rotulado -> centro re-medido ancora triangulo+baricentricas (orcamento pior direcao mask>=0,90 no json) -> variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil sem roupa V30 lado a lado mesma pose ou sem equivalente -> metricas finitas/consistentes -> decidir_v8(metricas) -> olhar folha -> Lucas/PC/S25",
       "veredito": "Offline: decidir_v8 fail-closed (NaN/inf/ausente/inconsistente bloqueiam; v7 deixava NaN virar dose), 6/6 v7 preservados, fronteiras inclusivas provadas, grade 768 com invariantes, orcamento de erro invertido; nenhuma dose/render/compilacao com guarda offline."}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/decisao_v8.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
shutil.copyfile(src, BASE / "out/navel_mask_uniforms.gdshaderinc")
o90 = orc["mask_ge_0.9"]; o80 = orc["mask_ge_0.8"]
contrato = f"""# Contrato v8 — circulo preto barriga titjob: decidir fail-closed (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
unificado/barriga/squeeze fechado hash+folha + fila livre + GLB unico; senao
offline declarar sem render.

## decidir_v8 (scripts/decisao_v8.py, out/decisao_v8.json)
Buraco provado na v7: max_local=NaN ou peito=NaN -> FILL10_FLAT05 (comparacao
com NaN e False); chave ausente -> KeyError; antes inconsistente sem re-medicao.
v8 bloqueia entrada nao-finita/ausente/nao-bool/negativa e inconsistencia
px x liso (BLOQUEADO_ENTRADA/INCONSISTENTE), preserva 6/6 casos v7 e fronteiras
inclusivas max_local==0,30 / |peito|==0,5mm (acima: REJEITAR_DOSE). Grade
exaustiva {n} combinacoes, distribuicao {cont}, invariantes: FILL so com
guarda+hide+reaparece+max_local<=0,30+|peito|<=0,5; NENHUMA so liso 0px.
Snippet `{sha[:8]}…` copia byte-identica, doses nascem 0; flat0,7 sem ganho.

## Orcamento de erro de centro (invertido, mask analitica)
mask>=0,90: pior direcao {o90['raio_pior_direcao_mm']}mm a {o90['angulo_pior_graus']} graus
(eixo x {o90['eixo_x_mm']}mm, y cima {o90['eixo_y_cima_mm']}mm, y baixo {o90['eixo_y_baixo_mm']}mm);
mask>=0,80: pior direcao {o80['raio_pior_direcao_mm']}mm. Criterio <=10mm/eixo da v6/v7
fica dentro do orcamento 0,90 em qualquer direcao. Centro y +-50mm: teto do
gate 0,50/0,54 mantem mask no apice H16 (y~0,65) = 0 nos tres casos.

## Preflight base final
Trio fechado+fila livre+GLB unico; reimport/mtime; hide `dress_001*`+`panties_001*`
`body_010*` mantido (DIAG rotulado); centro re-medido; variantes
antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30 lado a lado ou sem
equivalente; metricas finitas e consistentes; `decidir_v8()`; OLHAR folha.
"""
(BASE / "out/contrato_v8.md").write_text(contrato)
print(json.dumps(checks)); print("orc90", o90); print("buracos", {k: (v["v7"], v["v8"]["decisao"]) for k, v in buracos.items()})
