#!/usr/bin/env python3
"""decidir_v10 + validar_aplicacao_v10 (offline, sem Godot) — furos da v9.

Furo A (aplicacao so relativa): validar_aplicacao_v9 so mede centro vs
centro_remedido (dx/dy). centro=remedido=(0;0,65;0,093) — o apice H16 —
PASSA (gate g1 tem teto 0,54<0,65, mas o pico da mascara ficaria no peito);
centro=(0,20;0,415;5,0) tambem passa; dz nem e medido (centro z +100mm
passa). v10: caixa absoluta ancorada no snippet (y<=0,50 teto do g0,
|x|<=sigma_x=0,042, z em [0,03;0,135] do smoothstep/snippet+sigma) para
centro E remedido + elipsoide com dz no mesmo orcamento mask>=0,90.
Furo B (decisao sem identidade/hide): decidir_v9 aceita o bool solto
hide_ok_v30_ok e metricas de qualquer GLB — hide com body_010* oculto
(nao normativo: so dress_001*+panties_001*, nunca body_010*) ou metrica
de GLB velho decidiam igual. v10 exige hide_lista normativa (ambas as
familias, nenhum body_010*/outro) consistente com o bool e glb_sha256
identico ao candidato unico declarado. Semantica v9 preservada no resto.
Snippet copia byte-identica, doses nascem 0."""
import hashlib, itertools, json, math, re, shutil
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
guarda = json.loads((BASE / "out/guarda.json").read_text())
assert guarda["decisao"].startswith("OFFLINE"), "guarda liberou render: redesenhar plano p/ render, nao rodar offline"
src = S / "circulo-preto-barriga-titjob-v9-2026-12-14/out/navel_mask_uniforms.gdshaderinc"
sha = hashlib.sha256(src.read_bytes()).hexdigest()
assert sha == "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855", sha
txt = src.read_text()
def uni(nome):
    m = re.search(rf"uniform \w+ {nome} = ([^;]+);", txt); assert m, nome; return m.group(1)
assert uni("navel_fill") == "0.0" and uni("navel_flat") == "0.0"
assert uni("navel_center") == "vec3(0.0, 0.415, 0.093)" and uni("navel_sigma") == "vec2(0.042, 0.050)"
assert "clamp(navel_flat * nm, 0.0, 0.92)" in txt and "min(navel_center.y + 0.085, 0.50)" in txt
CX, CY, CZ = 0.0, 0.415, 0.093; SX, SY = 0.042, 0.050
BOOLS = ["trio_fechado", "fila_livre", "glb_unico", "antes_liso_visual", "hide_ok_v30_ok"]

def validar_aplicacao_v9(fill_m, flat, centro, centro_remedido, sigma=(SX, SY)):  # replica v9, so p/ provar furo A
    if abs(fill_m - 0.010) > 1e-9 or abs(flat - 0.5) > 1e-9: return {"ok": False}
    if tuple(sigma) != (SX, SY): return {"ok": False}
    dx = (centro[0] - centro_remedido[0]) * 1000; dy = (centro[1] - centro_remedido[1]) * 1000
    if (dx / 13.63) ** 2 + (dy / 16.23) ** 2 > 1.0: return {"ok": False}
    if min(centro[1] + 0.125, 0.54) >= 0.65: return {"ok": False}
    return {"ok": True}

def validar_hide_normativo(lista):
    """Hide normativo: so dress_001*+panties_001*, ambas presentes, nunca body_010*."""
    if not isinstance(lista, (list, tuple)) or not lista:
        return {"ok": False, "motivo": f"hide_lista ausente/vazia {lista!r}; bool solto nao prova hide"}
    if any(not isinstance(n, str) for n in lista):
        return {"ok": False, "motivo": "hide_lista com nao-string"}
    proibidos = [n for n in lista if n.startswith("body_010")]
    if proibidos:
        return {"ok": False, "motivo": f"body_010* oculto {proibidos}: nunca normativo (so dress_001*+panties_001*); DIAG rotulado nao valida"}
    fora = [n for n in lista if not (n.startswith("dress_001") or n.startswith("panties_001"))]
    if fora:
        return {"ok": False, "motivo": f"hide fora do normativo {fora}; so dress_001*+panties_001*"}
    if not any(n.startswith("dress_001") for n in lista) or not any(n.startswith("panties_001") for n in lista):
        return {"ok": False, "motivo": "hide incompleto: dress_001* E panties_001* obrigatorios p/ SEM ROUPA"}
    return {"ok": True, "motivo": f"hide normativo {sorted(lista)}"}

def decidir_v10(m, glb_candidato_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    faltam = [k for k in BOOLS + ["antes_px_escuros", "max_local_fill10_flat05", "peito_disp_mm",
                                  "hide_lista", "glb_sha256"] if k not in m]
    if faltam:
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": f"chaves ausentes {faltam}; nao presumir (v10 exige hide_lista+glb_sha256)"}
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
    # identidade: metrica so vale do GLB candidato unico declarado
    if not (isinstance(glb_candidato_sha256, str) and re.fullmatch(r"[0-9a-f]{64}", glb_candidato_sha256 or "")):
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": "glb candidato sem sha256 declarado; sem GLB unico nao ha metrica valida"}
    if m["glb_sha256"] != glb_candidato_sha256:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": f"metrica de outro GLB ({str(m['glb_sha256'])[:12]}… != candidato {glb_candidato_sha256[:12]}…); re-medir no candidato"}
    hide = validar_hide_normativo(m["hide_lista"])
    if m["hide_ok_v30_ok"] and not hide["ok"]:
        return {"decisao": "BLOQUEADO_INCONSISTENTE", "motivo": f"hide_ok_v30_ok=True mas {hide['motivo']}"}
    if (px == 0) != m["antes_liso_visual"]:
        return {"decisao": "BLOQUEADO_INCONSISTENTE",
                "motivo": f"antes_px={px} x liso_visual={m['antes_liso_visual']} divergem; re-medir limiar/folha, sem dose nem dispensa"}
    if not (m["trio_fechado"] and m["fila_livre"] and m["glb_unico"]):
        return {"decisao": "BLOQUEADO_GUARDA", "motivo": "trio/fila/GLB unico nao liberados; offline, sem render nem dose"}
    if not m["hide_ok_v30_ok"] or not hide["ok"]:
        return {"decisao": "BLOQUEADO_GUARDA",
                "motivo": f"hide normativo/V30 nao conferidos ({hide['motivo']}); 'antes liso' sem isso nao dispensa nem doseia"}
    if px == 0:
        return {"decisao": "NENHUMA_DOSE", "motivo": "antes 0px e barriga lisa na folha sem roupa (hide normativo, GLB candidato) com V30 conferido; nao presumir dose"}
    if ml > 0.30:
        return {"decisao": "REJEITAR_DOSE", "motivo": f"max_local {ml} > 0,30"}
    if abs(pe) > 0.5:
        return {"decisao": "REJEITAR_DOSE", "motivo": f"peito disp {pe}mm != ~0 (H16 perfeito nao iterar)"}
    return {"decisao": "FILL10_FLAT05", "motivo": "circulo reapareceu medido no GLB candidato; fill10+flat0,5 recentrado, composto no shader final, nunca override; flat0,7 sem ganho; aplicar so via validar_aplicacao_v10"}

def validar_aplicacao_v10(fill_m, flat, centro, centro_remedido, sigma=(SX, SY)):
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
    # caixa absoluta (furo A): centro E remedido tem de ser umbigo plausivel do snippet
    for nome, c in [("centro", centro), ("centro_remedido", centro_remedido)]:
        if c[1] > 0.50:
            return {"ok": False, "motivo": f"{nome} y={c[1]} > 0,50 teto g0 do snippet: pico da mascara acima da barriga (apice H16 y~0,65); ancora errada, re-medir"}
        if abs(c[0]) > SX:
            return {"ok": False, "motivo": f"{nome} |x|={abs(c[0])} > sigma_x {SX}: fora da linha media da barriga; ancora errada, re-medir"}
        if not (0.03 <= c[2] <= CZ + SX):
            return {"ok": False, "motivo": f"{nome} z={c[2]} fora de [0,03;{CZ+SX:.3f}] (smoothstep z do snippet/snippet+sigma); ancora errada, re-medir"}
    dx = (centro[0] - centro_remedido[0]) * 1000; dy = (centro[1] - centro_remedido[1]) * 1000
    dz = (centro[2] - centro_remedido[2]) * 1000
    elip = (dx / 13.63) ** 2 + (dy / 16.23) ** 2 + (dz / 13.63) ** 2
    if elip > 1.0:
        return {"ok": False, "motivo": f"centro fora do orcamento mask>=0,90: dx={dx:.2f} dy={dy:.2f} dz={dz:.2f}mm elipsoide={elip:.3f}>1"}
    g1 = min(centro[1] + 0.125, 0.54)
    return {"ok": True, "motivo": f"fill10+flat0,5 exatos, sigma snippet, caixa absoluta ok, dx={dx:.2f} dy={dy:.2f} dz={dz:.2f}mm elipsoide={elip:.3f}<=1, gate g1={g1:.3f}<0,65 apice H16 intacto"}

# --- provas dos furos v9 ---
rem = [0.0, 0.415, 0.093]
furoA = {"apice_h16": [0.0, 0.65, 0.093], "longe": [0.20, 0.415, 5.0], "dz_100mm": [0.0, 0.415, 0.193]}
for k, c in furoA.items():
    assert validar_aplicacao_v9(0.010, 0.5, c, c if k != "dz_100mm" else rem)["ok"], k  # v9 aceita
    assert not validar_aplicacao_v10(0.010, 0.5, c, c if k != "dz_100mm" else rem)["ok"], k  # v10 rejeita
CAND = "a" * 64
HIDE_OK = ["dress_001", "panties_001"]
base = {"trio_fechado": True, "fila_livre": True, "glb_unico": True, "antes_px_escuros": 0,
        "antes_liso_visual": True, "max_local_fill10_flat05": 0.0185, "peito_disp_mm": 0.0,
        "hide_ok_v30_ok": True, "hide_lista": HIDE_OK, "glb_sha256": CAND}
reap = dict(base, antes_px_escuros=120, antes_liso_visual=False)
casos = {"liso_0px": (dict(base), "NENHUMA_DOSE"), "reaparece": (dict(reap), "FILL10_FLAT05"),
 "max_local_alto": (dict(reap, max_local_fill10_flat05=0.41), "REJEITAR_DOSE"),
 "peito_move": (dict(reap, peito_disp_mm=2.0), "REJEITAR_DOSE"),
 "guarda_fechada": (dict(reap, trio_fechado=False), "BLOQUEADO_GUARDA"),
 "reap_sem_hide": (dict(reap, hide_ok_v30_ok=False), "BLOQUEADO_GUARDA"),
 "liso_sem_hide": (dict(base, hide_ok_v30_ok=False), "BLOQUEADO_GUARDA"),
 "nan": (dict(reap, max_local_fill10_flat05=float("nan")), "BLOQUEADO_ENTRADA"),
 "inconsistente": (dict(base, antes_liso_visual=False), "BLOQUEADO_INCONSISTENTE"),
 "hide_body010": (dict(reap, hide_lista=["dress_001", "panties_001", "body_010"]), "BLOQUEADO_INCONSISTENTE"),
 "hide_so_dress": (dict(reap, hide_lista=["dress_001"]), "BLOQUEADO_INCONSISTENTE"),
 "hide_outro": (dict(reap, hide_lista=["dress_001", "panties_001", "hair_001"]), "BLOQUEADO_INCONSISTENTE"),
 "glb_velho": (dict(reap, glb_sha256="b" * 64), "BLOQUEADO_IDENTIDADE"),
 "glb_ausente": ({k: v for k, v in reap.items() if k != "glb_sha256"}, "BLOQUEADO_ENTRADA")}
for k, (m, esp) in casos.items():
    assert decidir_v10(m, CAND)["decisao"] == esp, (k, decidir_v10(m, CAND))
assert decidir_v10(reap, None)["decisao"] == "BLOQUEADO_IDENTIDADE"
front = {"max_local_0,30": decidir_v10(dict(reap, max_local_fill10_flat05=0.30), CAND)["decisao"],
 "max_local_0,300001": decidir_v10(dict(reap, max_local_fill10_flat05=0.300001), CAND)["decisao"],
 "peito_+0,5": decidir_v10(dict(reap, peito_disp_mm=0.5), CAND)["decisao"],
 "peito_0,500001": decidir_v10(dict(reap, peito_disp_mm=0.500001), CAND)["decisao"]}
assert front == {"max_local_0,30": "FILL10_FLAT05", "max_local_0,300001": "REJEITAR_DOSE",
 "peito_+0,5": "FILL10_FLAT05", "peito_0,500001": "REJEITAR_DOSE"}, front
# grade 768 identidade/hide validos = distribuicao v9; com hide body_010 ou GLB velho, nada decide
cont = {}; cont_bad = {}; n = 0
for trio, fila, glb, hide in itertools.product([True, False], repeat=4):
    for px, liso in [(0, True), (120, False), (0, False), (120, True)]:
        for ml in (0.0185, 0.30, 0.300001):
            for pe in (0.0, 0.5, -0.5, 0.500001):
                m = {"trio_fechado": trio, "fila_livre": fila, "glb_unico": glb,
                     "antes_px_escuros": px, "antes_liso_visual": liso,
                     "max_local_fill10_flat05": ml, "peito_disp_mm": pe, "hide_ok_v30_ok": hide,
                     "hide_lista": HIDE_OK, "glb_sha256": CAND}
                d = decidir_v10(m, CAND)["decisao"]; n += 1; cont[d] = cont.get(d, 0) + 1
                if d in ("FILL10_FLAT05", "NENHUMA_DOSE"):
                    assert trio and fila and glb and hide
                for bad in (dict(m, hide_lista=HIDE_OK + ["body_010"]), dict(m, glb_sha256="b" * 64)):
                    db = decidir_v10(bad, CAND)["decisao"]; cont_bad[db] = cont_bad.get(db, 0) + 1
                    assert db not in ("FILL10_FLAT05", "NENHUMA_DOSE", "REJEITAR_DOSE"), db
assert n == 768 and cont == {"NENHUMA_DOSE": 12, "FILL10_FLAT05": 6, "REJEITAR_DOSE": 6,
 "BLOQUEADO_INCONSISTENTE": 384, "BLOQUEADO_GUARDA": 360}, cont
apl = {"exata": validar_aplicacao_v10(0.010, 0.5, rem, rem),
 "flat07": validar_aplicacao_v10(0.010, 0.7, rem, rem),
 "centro_10mm_x": validar_aplicacao_v10(0.010, 0.5, [0.010, 0.415, 0.093], rem),
 "centro_14mm_x": validar_aplicacao_v10(0.010, 0.5, [0.014, 0.415, 0.093], rem),
 "centro_16mm_y": validar_aplicacao_v10(0.010, 0.5, [0.0, 0.431, 0.093], rem),
 "apice_h16": validar_aplicacao_v10(0.010, 0.5, furoA["apice_h16"], furoA["apice_h16"]),
 "longe": validar_aplicacao_v10(0.010, 0.5, furoA["longe"], furoA["longe"]),
 "dz_100mm": validar_aplicacao_v10(0.010, 0.5, furoA["dz_100mm"], rem),
 "y_0,50_fronteira": validar_aplicacao_v10(0.010, 0.5, [0.0, 0.50, 0.093], [0.0, 0.50, 0.093])}
assert apl["exata"]["ok"] and apl["centro_10mm_x"]["ok"] and apl["centro_16mm_y"]["ok"] and apl["y_0,50_fronteira"]["ok"]
assert not any(apl[k]["ok"] for k in ("flat07", "centro_14mm_x", "apice_h16", "longe", "dz_100mm"))
checks = {"casos": f"{len(casos)}/{len(casos)}", "fronteiras_inclusivas": front, "grade_exaustiva_n": n,
 "grade_distribuicao_v10": cont, "grade_hide_body010_ou_glb_velho": cont_bad,
 "furoA_v9_aceita_v10_rejeita": list(furoA), "aplicacao_casos": {k: v["ok"] for k, v in apl.items()},
 "snippet_parse_defaults_zero": True, "guarda_offline": True}
out = {"snippet_sha256": sha, "centro": [CX, CY, CZ], "sigma": [SX, SY], "doses_nascem": [0.0, 0.0],
 "furos_v9": {"A_aplicacao_relativa": "validar_aplicacao_v9 aceita centro=remedido no apice H16 (0;0,65;0,093), centro (0,20;0,415;5,0) e dz+100mm; v10 caixa absoluta+elipsoide dz rejeita os tres",
              "B_decisao_sem_identidade": "decidir_v9 aceita bool hide solto (body_010 oculto passaria) e metrica de qualquer GLB; v10 exige hide_lista normativa + glb_sha256 == candidato"},
 "validar_aplicacao_v10": apl, "checks": checks,
 "preflight_base_final": "trio fechado RELATORIO/MANIFESTO/DONE hash integral+fila livre+GLB unico (sha declarado) -> reimport/mtime -> hide so dress_001*+panties_001* nunca body_010* -> centro re-medido ancora triangulo+baricentricas -> variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil sem roupa V30 lado a lado mesma pose ou sem equivalente -> metricas finitas/consistentes com hide_lista+glb_sha256 -> decidir_v10(metricas, sha_candidato) -> se FILL validar_aplicacao_v10 -> olhar folha -> Lucas/PC/S25",
 "veredito": "Offline: decidir_v10 amarra metrica ao GLB candidato e ao hide normativo (body_010 nunca); validar_aplicacao_v10 fecha centro absoluto/dz que a v9 aceitava ate no apice H16; grade/casos/fronteiras v9 preservados; nenhuma dose/render/compilacao com guarda offline."}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/decisao_v10.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
shutil.copyfile(src, BASE / "out/navel_mask_uniforms.gdshaderinc")
contrato = f"""# Contrato v10 — circulo preto barriga titjob: identidade GLB + hide normativo + centro absoluto (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
corpo-unificado/barriga/squeeze fechado RELATORIO/MANIFESTO/DONE hash integral
+ fila livre + GLB unico; senao offline declarar sem render.
Hide normativo: so `dress_001*`+`panties_001*`, nunca `body_010*` (DIAG com
body_010 oculto nao e validacao normativa).

## decidir_v10 / validar_aplicacao_v10 (scripts/decisao_v10.py, out/decisao_v10.json)
Furo A da v9: aplicacao so relativa — centro=remedido no apice H16
(0; 0,65; 0,093), centro (0,20; 0,415; 5,0) e dz+100mm passavam. v10: caixa
absoluta do snippet (y<=0,50 teto g0, |x|<=0,042 sigma_x, z em [0,03; 0,135])
p/ centro e remedido + elipsoide dx/dy/dz mask>=0,90; fill10/flat0,5/sigma
exatos da v9 mantidos.
Furo B da v9: bool hide solto + metrica de qualquer GLB. v10 exige
`hide_lista` normativa (dress_001* E panties_001*, nenhum body_010*/outro,
consistente com o bool) e `glb_sha256` identico ao candidato unico; na grade
768 com hide body_010 ou GLB velho (1536 variantes) nada dispensa/doseia/
rejeita — tudo BLOQUEADO. Grade valida = distribuicao v9 {cont};
fronteiras max_local==0,30 / |peito|==0,5mm inclusivas preservadas.
Snippet `{sha[:8]}…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso com hide/V30;
fill10+flat0,5 seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+fila livre+GLB unico (sha declarado); reimport/
mtime; hide so `dress_001*`+`panties_001*`, nunca `body_010*`; centro
re-medido; variantes antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30
lado a lado ou sem equivalente; metricas com hide_lista+glb_sha256;
`decidir_v10()`; se FILL, `validar_aplicacao_v10()`; OLHAR folha; Lucas/PC/S25.
"""
(BASE / "out/contrato_v10.md").write_text(contrato)
print(json.dumps(checks)); print("furos A fechados:", list(furoA))
