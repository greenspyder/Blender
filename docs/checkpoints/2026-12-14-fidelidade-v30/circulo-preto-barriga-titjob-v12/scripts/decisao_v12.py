#!/usr/bin/env python3
"""decidir_v12 + validar_aplicacao_v12 (offline, sem Godot) — furos da v11.

Furo C (contrato em dois passos + flanco x): decidir_v11 devolve
FILL10_FLAT05 sem centro nenhum — validar_aplicacao_v11 e chamada separada
que pode ser pulada; e mesmo chamando, centro=remedido em x=0,042
(=sigma_x) PASSA: pico da mascara 42mm fora da linha media, no flanco
(mascara na linha media exp(-1)=0,37). v12: FILL so sai com `aplicacao`
amarrada na mesma chamada (fill/flat/centro/remedido/sigma + alvo
GLB/folha/snippet/composicao shader_final sem override) e caixa x
|x|<=0,01363 (unidade do orcamento dx: mascara na linha media >=0,90).
Furo D (evidencia sem identidade): guarda_evidencia v11 e so
trio/godot_n/glbs_n consistentes com os bools — evidencia velha/de outra
frente, GLB unico que nao e o candidato, frame_ref="banana", V30 nao
amarrado a folha e glb_sha==folha_sha decidiam igual. v12 exige trio com
dir+hashes RELATORIO/MANIFESTO/DONE+conferencia n/n+folhas, glb_unico
sha == candidato, v30_evidencia.folha_sha256 == folha declarada,
frame_ref ^V30 f_\\d+$ (ou ausente se sem equivalente) e GLB!=folha.
Semantica v11 preservada no resto (funcoes v11 extraidas por AST da fonte
hash-conferida, sem executar o script v11 nem escrever na frente v11).
Snippet copia byte-identica, doses nascem 0."""
import ast, copy, hashlib, itertools, json, math, re, shutil
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
guarda = json.loads((BASE / "out/guarda.json").read_text())
assert guarda["decisao"].startswith("OFFLINE"), "guarda liberou render: redesenhar plano p/ render, nao rodar offline"
v11dir = S / "circulo-preto-barriga-titjob-v11-2026-12-14"
src = v11dir / "out/navel_mask_uniforms.gdshaderinc"
sha = hashlib.sha256(src.read_bytes()).hexdigest()
assert sha == "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855", sha
txt = src.read_text()
def uni(nome):
    m = re.search(rf"uniform \w+ {nome} = ([^;]+);", txt); assert m, nome; return m.group(1)
assert uni("navel_fill") == "0.0" and uni("navel_flat") == "0.0"
assert uni("navel_center") == "vec3(0.0, 0.415, 0.093)" and uni("navel_sigma") == "vec2(0.042, 0.050)"
# --- extrai funcoes v11 reais por AST (fonte hash-conferida) ---
py11 = v11dir / "scripts/decisao_v11.py"
assert hashlib.sha256(py11.read_bytes()).hexdigest() == \
    "cc70992d374e8690d22a828668389d5a2a0cc3e497125c836aaf5db4f3dd383f"
tree = ast.parse(py11.read_text())
queridas = {"validar_hide_normativo", "validar_v30_evidencia", "decidir_v11", "validar_aplicacao_v11"}
ns = {"math": math, "re": re, "CX": 0.0, "CY": 0.415, "CZ": 0.093, "SX": 0.042, "SY": 0.050,
      "Y_PISO": 0.330, "Y_TETO": 0.500,
      "BOOLS": ["trio_fechado", "fila_livre", "glb_unico", "antes_liso_visual", "hide_ok_v30_ok"]}
for node in tree.body:
    if isinstance(node, ast.FunctionDef) and node.name in queridas:
        exec(compile(ast.Module(body=[node], type_ignores=[]), str(py11), "exec"), ns)
assert queridas <= set(ns), set(ns)
decidir_v11, validar_aplicacao_v11 = ns["decidir_v11"], ns["validar_aplicacao_v11"]
SX, SY, CZ = 0.042, 0.050, 0.093
X_MAX = 0.01363  # unidade dx do orcamento mask>=0,90; pico alem disso sai da linha media
TRIO_CHAVES = ("corpo-unificado", "barriga-umbigo", "titjob-squeeze")
SHA_RE = re.compile(r"[0-9a-f]{64}")

def _sha_ok(v): return isinstance(v, str) and bool(SHA_RE.fullmatch(v))

def validar_guarda_identidade(ev, sha_glb, sha_folha):
    if not isinstance(ev, dict):
        return {"ok": False, "motivo": "guarda_evidencia ausente/nao-dict"}
    trio = ev.get("trio")
    if not isinstance(trio, dict) or set(trio) != set(TRIO_CHAVES):
        return {"ok": False, "motivo": f"guarda_evidencia.trio sem as 3 frentes {sorted(trio) if isinstance(trio, dict) else trio!r}; bool consistente sem identidade do trio nao prova guarda (evidencia velha decide igual)"}
    for chave in TRIO_CHAVES:
        f = trio[chave]
        if not isinstance(f, dict):
            return {"ok": False, "motivo": f"trio.{chave} nao-dict"}
        if not (isinstance(f.get("dir"), str)
                and re.fullmatch(rf"{re.escape(chave)}-v\d+-2026-12-14", f["dir"])):
            return {"ok": False, "motivo": f"trio.{chave}.dir {f.get('dir')!r} fora do padrao da frente"}
        for campo in ("relatorio_sha256", "manifesto_sha256", "done_sha256"):
            if not _sha_ok(f.get(campo)):
                return {"ok": False, "motivo": f"trio.{chave}.{campo} sem sha256; fechamento por hash nao provado"}
        conf = f.get("manifesto_conferencia")
        m = re.fullmatch(r"(\d+)/(\d+)", conf) if isinstance(conf, str) else None
        if not m or int(m.group(1)) != int(m.group(2)) or int(m.group(2)) < 1:
            return {"ok": False, "motivo": f"trio.{chave}.manifesto_conferencia {conf!r} != n/n integral"}
        if isinstance(f.get("folhas_n"), bool) or not isinstance(f.get("folhas_n"), int) or f["folhas_n"] < 1:
            return {"ok": False, "motivo": f"trio.{chave}.folhas_n {f.get('folhas_n')!r} <1; trio fechado exige folha"}
    gu = ev.get("glb_unico")
    if not isinstance(gu, dict) or not _sha_ok(gu.get("sha256")) \
            or not (isinstance(gu.get("path"), str) and gu["path"].endswith(".glb")):
        return {"ok": False, "motivo": f"guarda_evidencia.glb_unico sem path .glb+sha256 {gu!r}"}
    if gu["sha256"] != sha_glb:
        return {"ok": False, "motivo": "GLB unico da guarda != GLB candidato declarado; metrica de outro GLB"}
    if sha_glb == sha_folha:
        return {"ok": False, "motivo": "glb_sha256 == folha_sha256; identidade confundida"}
    return {"ok": True, "motivo": "trio identificado por dir+hashes n/n+folhas, GLB unico == candidato"}

def validar_v30_identidade(ev, sha_folha):
    if not isinstance(ev, dict):
        return {"ok": False, "motivo": "v30_evidencia ausente/nao-dict"}
    if ev.get("folha_sha256") != sha_folha:
        return {"ok": False, "motivo": "v30_evidencia nao amarrada a folha declarada (folha_sha256 diverge); V30 de outra folha nao vale"}
    if ev.get("equivalente_direto"):
        if not (isinstance(ev.get("frame_ref"), str)
                and re.fullmatch(r"V30 f_\d+", ev["frame_ref"])):
            return {"ok": False, "motivo": f"frame_ref {ev.get('frame_ref')!r} fora de 'V30 f_<n>'; string qualquer nao prova enquadramento"}
    elif ev.get("frame_ref") not in (None, ""):
        return {"ok": False, "motivo": "sem equivalente declarado mas frame_ref presente; declarar um dos dois"}
    return {"ok": True, "motivo": "V30 amarrado a folha, frame_ref no padrao"}

def validar_aplicacao_v12(fill_m, flat, centro, centro_remedido, sigma=(SX, SY), alvo=None,
                           sha_glb=None, sha_folha=None):
    base = validar_aplicacao_v11(fill_m, flat, centro, centro_remedido, sigma)
    if not base["ok"]:
        return base
    for nome, c in [("centro", centro), ("centro_remedido", centro_remedido)]:
        if abs(c[0]) > X_MAX:
            return {"ok": False, "motivo": f"{nome} |x|={abs(c[0])} > {X_MAX}: pico da mascara fora da linha media (flanco; v11 aceitava ate sigma_x=0,042, mascara no meio 0,37); ancora errada, re-medir"}
    if not isinstance(alvo, dict):
        return {"ok": False, "motivo": "aplicacao sem alvo; dose sem GLB/folha/snippet/composicao nao aplica"}
    if alvo.get("glb_sha256") != sha_glb or alvo.get("folha_sha256") != sha_folha:
        return {"ok": False, "motivo": "alvo GLB/folha diverge do candidato/folha declarados"}
    if alvo.get("snippet_sha256") != sha:
        return {"ok": False, "motivo": "alvo snippet_sha256 != snippet conferido; shader nao e o testado"}
    if alvo.get("composicao") != "shader_final" or alvo.get("override") is not False:
        return {"ok": False, "motivo": "composicao != shader_final ou override nao-False; compor dentro do shader final, nunca override paralelo"}
    return {"ok": True, "motivo": base["motivo"] + f"; |x|<={X_MAX} linha media; alvo GLB/folha/snippet/composicao amarrados"}

def decidir_v12(m, glb_candidato_sha256, folha_declarada_sha256):
    d11 = decidir_v11(m, glb_candidato_sha256, folha_declarada_sha256)
    if d11["decisao"].startswith("BLOQUEADO"):
        return d11
    # terminal v11 (NENHUMA/FILL/REJEITAR): identidade antes de valer
    g = validar_guarda_identidade(m.get("guarda_evidencia"), glb_candidato_sha256, folha_declarada_sha256)
    if not g["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": g["motivo"]}
    v = validar_v30_identidade(m.get("v30_evidencia"), folha_declarada_sha256)
    if not v["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": v["motivo"]}
    if d11["decisao"] == "FILL10_FLAT05":
        ap = m.get("aplicacao")
        if not isinstance(ap, dict):
            return {"decisao": "BLOQUEADO_APLICACAO",
                    "motivo": "FILL sem aplicacao amarrada na mesma chamada; validar_aplicacao separado pode ser pulado (furo C)"}
        r = validar_aplicacao_v12(ap.get("fill_m"), ap.get("flat"), ap.get("centro"),
                                  ap.get("centro_remedido"), tuple(ap.get("sigma") or (SX, SY)),
                                  ap.get("alvo"), glb_candidato_sha256, folha_declarada_sha256)
        if not r["ok"]:
            return {"decisao": "BLOQUEADO_APLICACAO", "motivo": r["motivo"]}
        return {"decisao": "FILL10_FLAT05", "motivo": d11["motivo"] + "; aplicacao v12 validada no mesmo passo: " + r["motivo"]}
    return d11

# --- provas dos furos v11 (funcoes v11 reais via AST) ---
rem = [0.0, 0.415, 0.093]
assert validar_aplicacao_v11(0.010, 0.5, [0.042, 0.415, 0.093], [0.042, 0.415, 0.093])["ok"]
assert not validar_aplicacao_v12(0.010, 0.5, [0.042, 0.415, 0.093], [0.042, 0.415, 0.093],
                                 alvo={"glb_sha256": "a" * 64, "folha_sha256": "c" * 64,
                                       "snippet_sha256": sha, "composicao": "shader_final",
                                       "override": False},
                                 sha_glb="a" * 64, sha_folha="c" * 64)["ok"]
CAND, FOLHA = "a" * 64, "c" * 64
HIDE_OK = ["dress_001", "panties_001"]
def _trio_ok():
    return {k: {"dir": f"{k}-v99-2026-12-14", "relatorio_sha256": "1" * 64,
                "manifesto_sha256": "2" * 64, "done_sha256": "3" * 64,
                "manifesto_conferencia": "14/14", "folhas_n": 1} for k in TRIO_CHAVES}
EV_OK = {"trio_fechado": True, "godot_rodando_n": 0, "glbs_n": 1,
         "trio": _trio_ok(), "glb_unico": {"path": "proj/unificado.glb", "sha256": CAND}}
V30_OK = {"lado_a_lado": True, "pose": "titjob", "equivalente_direto": True,
          "sem_equivalente_declarado": False, "frame_ref": "V30 f_080", "folha_sha256": FOLHA}
AP_OK = {"fill_m": 0.010, "flat": 0.5, "centro": rem, "centro_remedido": rem, "sigma": [SX, SY],
         "alvo": {"glb_sha256": CAND, "folha_sha256": FOLHA, "snippet_sha256": sha,
                  "composicao": "shader_final", "override": False}}
base = {"trio_fechado": True, "fila_livre": True, "glb_unico": True, "antes_px_escuros": 0,
        "antes_liso_visual": True, "max_local_fill10_flat05": 0.0185, "peito_disp_mm": 0.0,
        "hide_ok_v30_ok": True, "hide_lista": HIDE_OK, "glb_sha256": CAND,
        "folha_sha256": FOLHA, "guarda_evidencia": copy.deepcopy(EV_OK),
        "v30_evidencia": copy.deepcopy(V30_OK), "aplicacao": copy.deepcopy(AP_OK)}
reap = dict(base, antes_px_escuros=120, antes_liso_visual=False)
# furo C/D: v11 decide, v12 bloqueia
def _sem(d, *ks):
    d = copy.deepcopy(d)
    for k in ks: d.pop(k, None)
    return d
furoCD = {
 "fill_sem_aplicacao": _sem(reap, "aplicacao"),
 "centro_flanco_x42": dict(reap, aplicacao=dict(AP_OK, centro=[0.042, 0.415, 0.093],
                                                centro_remedido=[0.042, 0.415, 0.093])),
 "aplicacao_override": dict(reap, aplicacao=dict(AP_OK, alvo=dict(AP_OK["alvo"], override=True))),
 "aplicacao_outro_glb": dict(reap, aplicacao=dict(AP_OK, alvo=dict(AP_OK["alvo"], glb_sha256="b" * 64))),
 "guarda_sem_identidade": dict(reap, guarda_evidencia={"trio_fechado": True, "godot_rodando_n": 0, "glbs_n": 1}),
 "glb_unico_outro": dict(reap, guarda_evidencia=dict(EV_OK, glb_unico={"path": "proj/x.glb", "sha256": "b" * 64})),
 "frame_banana": dict(reap, v30_evidencia=dict(V30_OK, frame_ref="banana")),
 "v30_outra_folha": dict(reap, v30_evidencia=dict(V30_OK, folha_sha256="b" * 64)),
 "manifesto_parcial": dict(reap, guarda_evidencia=dict(EV_OK, trio={k: dict(v, manifesto_conferencia="13/14") for k, v in _trio_ok().items()})),
}
for k, m in furoCD.items():
    assert decidir_v11(m, CAND, FOLHA)["decisao"] == "FILL10_FLAT05", k
    assert decidir_v12(m, CAND, FOLHA)["decisao"].startswith("BLOQUEADO"), (k, decidir_v12(m, CAND, FOLHA))
# dispensa tambem nao vale com evidencia sem identidade
assert decidir_v11(furoCD["guarda_sem_identidade"], CAND, FOLHA)["decisao"] == "FILL10_FLAT05"
liso_sem_id = dict(base, guarda_evidencia={"trio_fechado": True, "godot_rodando_n": 0, "glbs_n": 1})
assert decidir_v11(liso_sem_id, CAND, FOLHA)["decisao"] == "NENHUMA_DOSE"
assert decidir_v12(liso_sem_id, CAND, FOLHA)["decisao"] == "BLOQUEADO_IDENTIDADE"
assert decidir_v12(dict(reap, folha_sha256=CAND, v30_evidencia=dict(V30_OK, folha_sha256=CAND),
                        aplicacao=dict(AP_OK, alvo=dict(AP_OK["alvo"], folha_sha256=CAND))),
                   CAND, CAND)["decisao"] == "BLOQUEADO_IDENTIDADE"
casos = {"liso_0px": (dict(base), "NENHUMA_DOSE"), "reaparece": (dict(reap), "FILL10_FLAT05"),
 "max_local_alto": (dict(reap, max_local_fill10_flat05=0.41), "REJEITAR_DOSE"),
 "peito_move": (dict(reap, peito_disp_mm=2.0), "REJEITAR_DOSE"),
 "guarda_fechada": (dict(reap, trio_fechado=False, guarda_evidencia=dict(EV_OK, trio_fechado=False)), "BLOQUEADO_GUARDA"),
 "reap_sem_hide": (dict(reap, hide_ok_v30_ok=False), "BLOQUEADO_GUARDA"),
 "liso_sem_hide": (dict(base, hide_ok_v30_ok=False), "BLOQUEADO_GUARDA"),
 "nan": (dict(reap, max_local_fill10_flat05=float("nan")), "BLOQUEADO_ENTRADA"),
 "inconsistente": (dict(base, antes_liso_visual=False), "BLOQUEADO_INCONSISTENTE"),
 "hide_body010": (dict(reap, hide_lista=["dress_001", "panties_001", "body_010"]), "BLOQUEADO_INCONSISTENTE"),
 "glb_velho": (dict(reap, glb_sha256="b" * 64), "BLOQUEADO_IDENTIDADE"),
 "folha_velha": (dict(reap, folha_sha256="b" * 64), "BLOQUEADO_IDENTIDADE"),
 "fila_bool_mente": (dict(reap, guarda_evidencia=dict(EV_OK, godot_rodando_n=3)), "BLOQUEADO_INCONSISTENTE"),
 "print_isolado": (dict(reap, v30_evidencia=dict(V30_OK, lado_a_lado=False)), "BLOQUEADO_INCONSISTENTE"),
 "v30_sem_equivalente_ok": (dict(reap, v30_evidencia=dict(V30_OK, equivalente_direto=False, sem_equivalente_declarado=True, frame_ref=None)), "FILL10_FLAT05"),
 "fill_sem_aplicacao": (furoCD["fill_sem_aplicacao"], "BLOQUEADO_APLICACAO"),
 "centro_flanco": (furoCD["centro_flanco_x42"], "BLOQUEADO_APLICACAO"),
 "guarda_sem_id": (furoCD["guarda_sem_identidade"], "BLOQUEADO_IDENTIDADE"),
 "frame_banana": (furoCD["frame_banana"], "BLOQUEADO_IDENTIDADE")}
for k, (m, esp) in casos.items():
    assert decidir_v12(m, CAND, FOLHA)["decisao"] == esp, (k, decidir_v12(m, CAND, FOLHA))
front = {"max_local_0,30": decidir_v12(dict(reap, max_local_fill10_flat05=0.30), CAND, FOLHA)["decisao"],
 "max_local_0,300001": decidir_v12(dict(reap, max_local_fill10_flat05=0.300001), CAND, FOLHA)["decisao"],
 "peito_+0,5": decidir_v12(dict(reap, peito_disp_mm=0.5), CAND, FOLHA)["decisao"],
 "peito_0,500001": decidir_v12(dict(reap, peito_disp_mm=0.500001), CAND, FOLHA)["decisao"],
 "x_0,01363": decidir_v12(dict(reap, aplicacao=dict(AP_OK, centro=[X_MAX, 0.415, 0.093],
                                                    centro_remedido=[X_MAX, 0.415, 0.093])), CAND, FOLHA)["decisao"],
 "x_0,013631": decidir_v12(dict(reap, aplicacao=dict(AP_OK, centro=[0.013631, 0.415, 0.093],
                                                     centro_remedido=[0.013631, 0.415, 0.093])), CAND, FOLHA)["decisao"]}
assert front == {"max_local_0,30": "FILL10_FLAT05", "max_local_0,300001": "REJEITAR_DOSE",
 "peito_+0,5": "FILL10_FLAT05", "peito_0,500001": "REJEITAR_DOSE",
 "x_0,01363": "FILL10_FLAT05", "x_0,013631": "BLOQUEADO_APLICACAO"}, front
# grade 768 evidencia/aplicacao validas = distribuicao v11; variantes ruins nunca terminais
cont = {}; cont_bad = {}; n = 0
for trio, fila, glb, hide in itertools.product([True, False], repeat=4):
    for px, liso in [(0, True), (120, False), (0, False), (120, True)]:
        for ml in (0.0185, 0.30, 0.300001):
            for pe in (0.0, 0.5, -0.5, 0.500001):
                m = {"trio_fechado": trio, "fila_livre": fila, "glb_unico": glb,
                     "antes_px_escuros": px, "antes_liso_visual": liso,
                     "max_local_fill10_flat05": ml, "peito_disp_mm": pe, "hide_ok_v30_ok": hide,
                     "hide_lista": HIDE_OK, "glb_sha256": CAND, "folha_sha256": FOLHA,
                     "guarda_evidencia": {"trio_fechado": trio, "godot_rodando_n": 0 if fila else 3,
                                          "glbs_n": 1 if glb else 2,
                                          "trio": _trio_ok(),
                                          "glb_unico": {"path": "proj/unificado.glb", "sha256": CAND}},
                     "v30_evidencia": copy.deepcopy(V30_OK), "aplicacao": copy.deepcopy(AP_OK)}
                d = decidir_v12(m, CAND, FOLHA)["decisao"]; n += 1; cont[d] = cont.get(d, 0) + 1
                if d in ("FILL10_FLAT05", "NENHUMA_DOSE"):
                    assert trio and fila and glb and hide
                ruins = [dict(m, guarda_evidencia={"trio_fechado": trio,
                                                   "godot_rodando_n": 0 if fila else 3,
                                                   "glbs_n": 1 if glb else 2}),
                         dict(m, v30_evidencia=dict(V30_OK, frame_ref="banana")),
                         _sem(m, "aplicacao"),
                         dict(m, aplicacao=dict(AP_OK, centro=[0.042, 0.415, 0.093],
                                                centro_remedido=[0.042, 0.415, 0.093]))]
                for i, bad in enumerate(ruins):
                    db = decidir_v12(bad, CAND, FOLHA)["decisao"]
                    cont_bad[db] = cont_bad.get(db, 0) + 1
                    # aplicacao ruim so bloqueia FILL (dispensa/rejeicao nao doseiam);
                    # identidade ruim bloqueia qualquer terminal
                    if i < 2:
                        assert db not in ("FILL10_FLAT05", "NENHUMA_DOSE", "REJEITAR_DOSE"), db
                    else:
                        assert db != "FILL10_FLAT05", db
assert n == 768 and cont == {"NENHUMA_DOSE": 12, "FILL10_FLAT05": 6, "REJEITAR_DOSE": 6,
 "BLOQUEADO_INCONSISTENTE": 384, "BLOQUEADO_GUARDA": 360}, cont
apl = {"exata": validar_aplicacao_v12(0.010, 0.5, rem, rem, alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "flanco_x42": validar_aplicacao_v12(0.010, 0.5, [0.042, 0.415, 0.093], [0.042, 0.415, 0.093], alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "x_fronteira": validar_aplicacao_v12(0.010, 0.5, [X_MAX, 0.415, 0.093], [X_MAX, 0.415, 0.093], alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "pelve_y0,10": validar_aplicacao_v12(0.010, 0.5, [0.0, 0.10, 0.093], [0.0, 0.10, 0.093], alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "override": validar_aplicacao_v12(0.010, 0.5, rem, rem, alvo=dict(AP_OK["alvo"], override=True), sha_glb=CAND, sha_folha=FOLHA),
 "sem_alvo": validar_aplicacao_v12(0.010, 0.5, rem, rem)}
assert apl["exata"]["ok"] and apl["x_fronteira"]["ok"]
assert not any(apl[k]["ok"] for k in ("flanco_x42", "pelve_y0,10", "override", "sem_alvo"))
checks = {"casos": f"{len(casos)}/{len(casos)}", "fronteiras_inclusivas": front, "grade_exaustiva_n": n,
 "grade_distribuicao_v12": cont, "grade_variantes_ruins": cont_bad,
 "furoCD_v11_decide_v12_bloqueia": list(furoCD),
 "aplicacao_casos": {k: v["ok"] for k, v in apl.items()},
 "snippet_parse_defaults_zero": True, "guarda_offline": True,
 "v11_funcoes_via_ast_hash_conferido": True}
out = {"snippet_sha256": sha, "centro": [0.0, 0.415, 0.093], "sigma": [SX, SY], "doses_nascem": [0.0, 0.0],
 "caixa_y": [0.330, 0.500], "x_max": X_MAX,
 "furos_v11": {"C_dois_passos_flanco": "decidir_v11 devolve FILL sem centro (validar_aplicacao separado pulavel) e centro=remedido x=0,042=sigma_x passa (pico no flanco, mascara linha media 0,37); v12 FILL so com aplicacao amarrada no mesmo passo, |x|<=0,01363, alvo GLB/folha/snippet/shader_final sem override",
              "D_evidencia_sem_identidade": "guarda_evidencia v11 so bools consistentes: evidencia velha, GLB unico != candidato, frame_ref qualquer, V30 sem folha e glb==folha decidiam; v12 exige trio dir+hashes+conferencia n/n+folhas, glb_unico==candidato, v30 folha_sha256==declarada, frame_ref V30 f_<n>"},
 "validar_aplicacao_v12": apl, "checks": checks,
 "preflight_base_final": "trio fechado RELATORIO/MANIFESTO/DONE hash integral+folha+fila livre+GLB unico (sha declarado) -> reimport/mtime -> hide so dress_001*+panties_001* nunca body_010* -> centro re-medido ancora triangulo+baricentricas -> variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil sem roupa V30 lado a lado mesma pose/enquadramento ou sem equivalente declarado -> metricas finitas/consistentes com hide_lista+glb_sha256+folha_sha256+guarda_evidencia(trio identidade+glb_unico)+v30_evidencia(folha_sha256+frame_ref)+aplicacao(alvo) -> decidir_v12(metricas, sha_glb, sha_folha) num passo so -> olhar folha -> Lucas/PC/S25",
 "veredito": "Offline: decidir_v12 amarra identidade do trio/GLB unico/V30-folha e so doseia com aplicacao validada no mesmo passo (flanco x e override bloqueados); grade/casos/fronteiras v11 preservados; nenhuma dose/render/compilacao com guarda offline."}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/decisao_v12.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
shutil.copyfile(src, BASE / "out/navel_mask_uniforms.gdshaderinc")
contrato = f"""# Contrato v12 — circulo preto barriga titjob: identidade guarda/V30 + aplicacao num passo so (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
corpo-unificado/barriga/squeeze fechado RELATORIO/MANIFESTO/DONE hash integral
+ folha + fila livre + GLB unico; senao offline declarar sem render.
Hide normativo: so `dress_001*`+`panties_001*`, nunca `body_010*` (DIAG com
body_010 oculto nao e validacao normativa).

## decidir_v12 / validar_aplicacao_v12 (scripts/decisao_v12.py, out/decisao_v12.json)
Furo C da v11: FILL saia sem centro (validar_aplicacao separado, pulavel) e
centro=remedido x=0,042=sigma_x passava — pico no flanco, mascara na linha
media 0,37. v12: FILL so com `aplicacao` validada na mesma chamada,
|x|<=0,01363 (linha media, mascara>=0,90), alvo GLB/folha/snippet amarrados,
composicao `shader_final` sem override. Piso/teto y [0,330;0,500] mantidos.
Furo D da v11: guarda_evidencia sem identidade — evidencia velha, GLB unico
!= candidato, frame_ref qualquer, V30 sem folha, glb==folha decidiam igual.
v12 exige trio com dir+hashes RELATORIO/MANIFESTO/DONE+conferencia n/n+folhas,
`glb_unico.sha256` == candidato, `v30_evidencia.folha_sha256` == folha
declarada, frame_ref `V30 f_<n>` (ausente se sem equivalente). Na grade 768
as variantes com identidade ruim nao dispensam/doseiam/rejeitam e aplicacao
ruim nunca doseia. Grade valida = distribuicao v11 {cont};
fronteiras max_local==0,30 / |peito|==0,5mm / |x|==0,01363 inclusivas.
Snippet `{sha[:8]}…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso com hide/V30;
fill10+flat0,5 seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha+fila livre+GLB unico (sha declarado);
reimport/mtime; hide so `dress_001*`+`panties_001*`, nunca `body_010*`; centro
re-medido; variantes antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30
lado a lado ou sem equivalente declarado; metricas com
hide_lista+glb_sha256+folha_sha256+guarda_evidencia(identidade trio+glb_unico)
+v30_evidencia(folha_sha256+frame_ref)+aplicacao(alvo); `decidir_v12()` num
passo so; OLHAR folha; Lucas/PC/S25.
"""
(BASE / "out/contrato_v12.md").write_text(contrato)
print(json.dumps(checks)); print("furos C/D fechados:", list(furoCD))
