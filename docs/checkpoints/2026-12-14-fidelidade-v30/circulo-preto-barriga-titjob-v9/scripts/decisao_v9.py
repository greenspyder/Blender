#!/usr/bin/env python3
"""decidir_v9 (offline, sem Godot) — avanco sobre decidir_v8 fail-closed.

Achado v9 (auditoria da ordem da v8): decidir_v8 devolve NENHUMA_DOSE (dispensa
da dose) ANTES de conferir hide_ok_v30_ok — na grade 768 da v8, 12 dos 24
NENHUMA_DOSE saem com hide/V30 NAO conferidos. Mas o 'antes liso 0px' so vale
medido sem roupa (hide dress_001*+panties_001*, body_010* mantido) e com folha
V30 lado a lado; sem isso a dispensa e presumida. v9 confere hide/V30 antes de
qualquer dispensa ou dose (REJEITAR_DOSE segue antes: rejeitar e seguro).
Segundo furo: a v8 decide o rotulo FILL10_FLAT05 mas nao valida os valores que
serao aplicados — chamador podia aplicar flat0,7/fill20/centro errado/NaN.
validar_aplicacao_v9 trava fill==0,010m, flat==0,5, sigma do snippet, centro
finito dentro do orcamento (mask>=0,90 ate 13,63mm pior direcao da v8) do centro
re-medido e gate sem alcancar apice H16. Snippet copia byte-identica, doses 0."""
import hashlib, itertools, json, math, re, shutil
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
guarda = json.loads((BASE / "out/guarda.json").read_text())
assert guarda["decisao"].startswith("OFFLINE"), "guarda liberou render: redesenhar plano p/ render, nao rodar offline"
src = S / "circulo-preto-barriga-titjob-v8-2026-12-14/out/navel_mask_uniforms.gdshaderinc"
sha = hashlib.sha256(src.read_bytes()).hexdigest()
assert sha == "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855", sha
txt = src.read_text()
# snippet parse: defaults nascem 0, centro/sigma conferem com as constantes
def uni(nome):
    m = re.search(rf"uniform \w+ {nome} = ([^;]+);", txt); assert m, nome; return m.group(1)
assert uni("navel_fill") == "0.0" and uni("navel_flat") == "0.0"
assert uni("navel_center") == "vec3(0.0, 0.415, 0.093)" and uni("navel_sigma") == "vec2(0.042, 0.050)"
assert "clamp(navel_flat * nm, 0.0, 0.92)" in txt and "min(navel_center.y + 0.085, 0.50)" in txt
CX, CY, CZ = 0.0, 0.415, 0.093; SX, SY = 0.042, 0.050
BOOLS = ["trio_fechado", "fila_livre", "glb_unico", "antes_liso_visual", "hide_ok_v30_ok"]

def decidir_v8(m):  # replica fiel da ordem v8, so p/ demonstrar o furo
    if (m["antes_px_escuros"] == 0) != m["antes_liso_visual"]:
        return "BLOQUEADO_INCONSISTENTE"
    if not (m["trio_fechado"] and m["fila_livre"] and m["glb_unico"]):
        return "BLOQUEADO_GUARDA"
    if m["antes_px_escuros"] == 0:
        return "NENHUMA_DOSE"  # <-- antes do hide: dispensa sem hide/V30
    if m["max_local_fill10_flat05"] > 0.30: return "REJEITAR_DOSE"
    if abs(m["peito_disp_mm"]) > 0.5: return "REJEITAR_DOSE"
    if not m["hide_ok_v30_ok"]: return "BLOQUEADO_GUARDA"
    return "FILL10_FLAT05"

def decidir_v9(m):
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
            return {"decisao": "BLOQUEADO_ENTRADA", "motivo": f"{nome} nao-finito/nao-numerico {v!r}; fail-closed"}
    if ml < 0:
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": f"max_local negativo {ml}"}
    if (px == 0) != m["antes_liso_visual"]:
        return {"decisao": "BLOQUEADO_INCONSISTENTE",
                "motivo": f"antes_px={px} x liso_visual={m['antes_liso_visual']} divergem; re-medir limiar/folha, sem dose nem dispensa"}
    if not (m["trio_fechado"] and m["fila_livre"] and m["glb_unico"]):
        return {"decisao": "BLOQUEADO_GUARDA", "motivo": "trio/fila/GLB unico nao liberados; offline, sem render nem dose"}
    if not m["hide_ok_v30_ok"]:
        return {"decisao": "BLOQUEADO_GUARDA",
                "motivo": "hide dress_001*+panties_001*/body_010* ou V30 lado a lado nao conferidos; 'antes liso' sem isso nao dispensa nem doseia (furo v8)"}
    if px == 0:
        return {"decisao": "NENHUMA_DOSE", "motivo": "antes 0px e barriga lisa na folha sem roupa com hide/V30 conferidos; nao presumir dose"}
    if ml > 0.30:
        return {"decisao": "REJEITAR_DOSE", "motivo": f"max_local {ml} > 0,30"}
    if abs(pe) > 0.5:
        return {"decisao": "REJEITAR_DOSE", "motivo": f"peito disp {pe}mm != ~0 (H16 perfeito nao iterar)"}
    return {"decisao": "FILL10_FLAT05", "motivo": "circulo reapareceu medido; fill10+flat0,5 recentrado, composto no shader final, nunca override; flat0,7 sem ganho; aplicar so via validar_aplicacao_v9"}

def validar_aplicacao_v9(fill_m, flat, centro, centro_remedido, sigma=(SX, SY)):
    """Trava os valores aplicados ao rotulo FILL10_FLAT05 (v8 nao validava)."""
    for nome, v in [("fill_m", fill_m), ("flat", flat)]:
        if isinstance(v, bool) or not isinstance(v, (int, float)) or not math.isfinite(v):
            return {"ok": False, "motivo": f"{nome} nao-finito/nao-numerico {v!r}"}
    if abs(fill_m - 0.010) > 1e-9:
        return {"ok": False, "motivo": f"fill {fill_m}m != 0,010m testado (fill10); dose nao testada nao aplica"}
    if abs(flat - 0.5) > 1e-9:
        return {"ok": False, "motivo": f"flat {flat} != 0,5 testado (0,7 sem ganho); dose nao testada nao aplica"}
    for nome, c in [("centro", centro), ("centro_remedido", centro_remedido), ("sigma", sigma)]:
        if (not isinstance(c, (list, tuple)) or len(c) != (2 if nome == "sigma" else 3)
                or any(isinstance(v, bool) or not isinstance(v, (int, float)) or not math.isfinite(v) for v in c)):
            return {"ok": False, "motivo": f"{nome} invalido {c!r}"}
    if tuple(sigma) != (SX, SY):
        return {"ok": False, "motivo": f"sigma {sigma} != snippet {(SX, SY)}; mudar sigma e dose nova nao testada"}
    dx = (centro[0] - centro_remedido[0]) * 1000; dy = (centro[1] - centro_remedido[1]) * 1000
    # orcamento v8 mask>=0,90: elipse (dx/13,63)^2+(dy/16,23)^2<=1 (pior direcao 13,63mm)
    elipse = (dx / 13.63) ** 2 + (dy / 16.23) ** 2
    if elipse > 1.0:
        return {"ok": False, "motivo": f"centro fora do orcamento mask>=0,90 da v8: dx={dx:.2f}mm dy={dy:.2f}mm elipse={elipse:.3f}>1"}
    g1 = min(centro[1] + 0.125, 0.54)
    if g1 >= 0.65:
        return {"ok": False, "motivo": "gate alcancaria apice H16 y~0,65"}
    return {"ok": True, "motivo": f"fill10+flat0,5 exatos, sigma snippet, centro dx={dx:.2f}mm dy={dy:.2f}mm elipse={elipse:.3f}<=1, gate g1={g1:.3f}<0,65 apice H16 intacto"}

base = {"trio_fechado": True, "fila_livre": True, "glb_unico": True, "antes_px_escuros": 0,
        "antes_liso_visual": True, "max_local_fill10_flat05": 0.0185, "peito_disp_mm": 0.0, "hide_ok_v30_ok": True}
reap = dict(base, antes_px_escuros=120, antes_liso_visual=False)
casos_v8 = {"liso_0px": (dict(base), "NENHUMA_DOSE"), "reaparece": (dict(reap), "FILL10_FLAT05"),
 "max_local_alto": (dict(reap, max_local_fill10_flat05=0.41), "REJEITAR_DOSE"),
 "peito_move": (dict(reap, peito_disp_mm=2.0), "REJEITAR_DOSE"),
 "guarda_fechada": (dict(reap, trio_fechado=False), "BLOQUEADO_GUARDA"),
 "reap_sem_hide": (dict(reap, hide_ok_v30_ok=False), "BLOQUEADO_GUARDA"),
 "nan": (dict(reap, max_local_fill10_flat05=float("nan")), "BLOQUEADO_ENTRADA"),
 "inconsistente": (dict(base, antes_liso_visual=False), "BLOQUEADO_INCONSISTENTE")}
for k, (m, esp) in casos_v8.items():
    assert decidir_v9(m)["decisao"] == esp, k
# o furo v8 provado + fechado v9
furo = dict(base, hide_ok_v30_ok=False)
assert decidir_v8(furo) == "NENHUMA_DOSE" and decidir_v9(furo)["decisao"] == "BLOQUEADO_GUARDA"
front = {"max_local_0,30": decidir_v9(dict(reap, max_local_fill10_flat05=0.30))["decisao"],
 "max_local_0,300001": decidir_v9(dict(reap, max_local_fill10_flat05=0.300001))["decisao"],
 "peito_+0,5": decidir_v9(dict(reap, peito_disp_mm=0.5))["decisao"],
 "peito_0,500001": decidir_v9(dict(reap, peito_disp_mm=0.500001))["decisao"]}
assert front == {"max_local_0,30": "FILL10_FLAT05", "max_local_0,300001": "REJEITAR_DOSE",
 "peito_+0,5": "FILL10_FLAT05", "peito_0,500001": "REJEITAR_DOSE"}, front
# grade exaustiva 768 (mesma da v8) + invariante nova
cont = {}; cont8 = {}; n = 0; nenhuma_sem_hide_v8 = 0
for trio, fila, glb, hide in itertools.product([True, False], repeat=4):
    for px, liso in [(0, True), (120, False), (0, False), (120, True)]:
        for ml in (0.0185, 0.30, 0.300001):
            for pe in (0.0, 0.5, -0.5, 0.500001):
                m = {"trio_fechado": trio, "fila_livre": fila, "glb_unico": glb,
                     "antes_px_escuros": px, "antes_liso_visual": liso,
                     "max_local_fill10_flat05": ml, "peito_disp_mm": pe, "hide_ok_v30_ok": hide}
                d = decidir_v9(m)["decisao"]; d8 = decidir_v8(m); n += 1
                cont[d] = cont.get(d, 0) + 1; cont8[d8] = cont8.get(d8, 0) + 1
                if d8 == "NENHUMA_DOSE" and not hide: nenhuma_sem_hide_v8 += 1
                if d == "FILL10_FLAT05":
                    assert trio and fila and glb and hide and px > 0 and not liso and ml <= 0.30 and abs(pe) <= 0.5
                if d == "NENHUMA_DOSE":
                    assert trio and fila and glb and hide and px == 0 and liso  # invariante v9: hide obrigatorio
assert n == 768 and nenhuma_sem_hide_v8 == 12, (n, nenhuma_sem_hide_v8)
# validar_aplicacao: casos
rem = [0.0, 0.415, 0.093]
apl = {"exata": validar_aplicacao_v9(0.010, 0.5, rem, rem),
 "flat07": validar_aplicacao_v9(0.010, 0.7, rem, rem),
 "fill20": validar_aplicacao_v9(0.020, 0.5, rem, rem),
 "fill_nan": validar_aplicacao_v9(float("nan"), 0.5, rem, rem),
 "centro_10mm_x": validar_aplicacao_v9(0.010, 0.5, [0.010, 0.415, 0.093], rem),
 "centro_14mm_x": validar_aplicacao_v9(0.010, 0.5, [0.014, 0.415, 0.093], rem),
 "centro_16mm_y": validar_aplicacao_v9(0.010, 0.5, [0.0, 0.431, 0.093], rem),
 "sigma_mudado": validar_aplicacao_v9(0.010, 0.5, rem, rem, sigma=(0.06, 0.05))}
assert apl["exata"]["ok"] and apl["centro_10mm_x"]["ok"] and apl["centro_16mm_y"]["ok"]
assert not any(apl[k]["ok"] for k in ("flat07", "fill20", "fill_nan", "centro_14mm_x", "sigma_mudado"))
checks = {"casos_v8_preservados": f"{len(casos_v8)}/{len(casos_v8)}", "furo_v8_nenhuma_sem_hide_grade": nenhuma_sem_hide_v8,
 "furo_v8_fechado_v9": True, "fronteiras_inclusivas": front, "grade_exaustiva_n": n,
 "grade_distribuicao_v9": cont, "grade_distribuicao_v8_replica": cont8,
 "invariante_nenhuma_exige_hide": True, "aplicacao_casos": {k: v["ok"] for k, v in apl.items()},
 "snippet_parse_defaults_zero": True, "guarda_offline": True}
out = {"snippet_sha256": sha, "centro": [CX, CY, CZ], "sigma": [SX, SY], "doses_nascem": [0.0, 0.0],
 "furo_v8": {"caso": "antes liso 0px + hide_ok_v30_ok=False", "v8": decidir_v8(furo), "v9": decidir_v9(furo),
             "na_grade_768_v8": f"{nenhuma_sem_hide_v8} de {cont8['NENHUMA_DOSE']} NENHUMA_DOSE sem hide/V30"},
 "validar_aplicacao_v9": apl, "checks": checks,
 "preflight_base_final": "trio fechado hash+folha+fila livre+GLB unico -> reimport/mtime -> hide dress_001*+panties_001* body_010* mantido DIAG rotulado -> centro re-medido ancora triangulo+baricentricas -> variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil sem roupa V30 lado a lado mesma pose ou sem equivalente -> metricas finitas/consistentes -> decidir_v9(metricas) -> se FILL validar_aplicacao_v9(fill,flat,centro,centro_remedido) -> olhar folha -> Lucas/PC/S25",
 "veredito": "Offline: decidir_v9 fecha dispensa sem hide/V30 da v8 (12/24 NENHUMA na grade) e trava valores aplicados (fill10/flat0,5 exatos, sigma snippet, centro na elipse mask>=0,90); casos v8 e fronteiras preservados; nenhuma dose/render/compilacao com guarda offline."}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/decisao_v9.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
shutil.copyfile(src, BASE / "out/navel_mask_uniforms.gdshaderinc")
contrato = f"""# Contrato v9 — circulo preto barriga titjob: dispensa exige hide/V30 + aplicacao travada (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
unificado/barriga/squeeze fechado hash+folha + fila livre + GLB unico; senao
offline declarar sem render.

## decidir_v9 (scripts/decisao_v9.py, out/decisao_v9.json)
Furo provado na v8: NENHUMA_DOSE saia antes de conferir hide/V30 — {nenhuma_sem_hide_v8} dos
{cont8['NENHUMA_DOSE']} NENHUMA_DOSE da grade 768 sem hide conferido; 'antes liso' sem
hide dress_001*+panties_001*/body_010* e folha V30 nao dispensa nada. v9 confere
hide/V30 antes de dispensa e dose; grade 768 distribuicao {cont};
invariante nova: NENHUMA so com trio+fila+GLB+hide+liso 0px. Casos v8 e
fronteiras inclusivas max_local==0,30 / |peito|==0,5mm preservados.
validar_aplicacao_v9 trava o que a v8 nao validava: fill==0,010m e flat==0,5
exatos (flat0,7/fill20/NaN rejeitados), sigma do snippet, centro na elipse
mask>=0,90 da v8 ((dx/13,63mm)^2+(dy/16,23mm)^2<=1 do centro re-medido),
gate sem alcancar apice H16. Snippet `{sha[:8]}…` copia byte-identica,
defaults parseados fill/flat=0, centro/sigma conferem; doses nascem 0.

## Preflight base final
Trio fechado+fila livre+GLB unico; reimport/mtime; hide `dress_001*`+`panties_001*`
`body_010*` mantido (DIAG rotulado); centro re-medido; variantes
antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30 lado a lado ou sem
equivalente; metricas finitas e consistentes; `decidir_v9()`; se FILL,
`validar_aplicacao_v9()`; OLHAR folha; Lucas/PC/S25.
"""
(BASE / "out/contrato_v9.md").write_text(contrato)
print(json.dumps(checks)); print("furo", out["furo_v8"])
