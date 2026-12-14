#!/usr/bin/env python3
"""decidir_v14 (offline, sem Godot) — furos da v13, sem afrouxar.

Furo G (identidade consistente mas velha/sem origem): a v13 amarra a
evidencia ao sha do snapshot da guarda e exige hashes distintos, mas nao
exige que o trio seja as versoes MAIS NOVAS do snapshot — trio v1/v1/v1
fechado (hashes distintos, conferencia canonica) decide FILL mesmo com
corpo-unificado-v11/barriga-v9/squeeze-v36 abertos no snapshot atual; e
glb_unico.path e relativo limpo qualquer ("proj/unificado.glb", ou GLB de
outra frente) sem dir de origem. v14: decidir_v14(..., versoes_mais_novas)
exige trio[chave].dir == versao mais nova declarada do snapshot (como
sha_guarda, declaracao independente conferivel contra out/guarda.json) e
glb_unico.path prefixado pelo dir corpo-unificado mais novo
("<dir>/.../*.glb", relativo a raiz scratch).
Furo H (hide/frame nao-canonicos): hide v11 e so prefixo — "dress_001 "
(espaco), "dress_001evil" (prefixo sem separador), "panties_001\\n" e lista
duplicada passam como hide normativo sem provar no real oculto; frame_ref
"V30 f_0"/"V30 f_0080"/"V30 f_80" passa. v14: hide unico e canonico
^(dress_001|panties_001)([._-][A-Za-z0-9]+)*$ (sufixo Blender .001/_2 ok;
espaco/newline/barra/prefixo colado nao) e frame canonico com padding
observado f_080/f_083: ^V30 f_(\\d{3}|[1-9]\\d{3,})$.
Furo I (variante sem aplicacao/inconsistente): REJEITAR sai sem aplicacao
— rejeicao por max_local/peito de variante cuja dose aplicada nao foi
provada fill10+flat0,5 (flat0,7 rotulado rejeita igual); e px>0 com
max_local==0 doseia com metrica contraditoria (circulo medido, variante
sem efeito local nenhum). v14: REJEITAR exige aplicacao amarrada validada
(como FILL; NENHUMA segue sem dose/aplicacao) e px>0+max_local==0 bloqueia
inconsistente. Semantica v13 preservada no resto (funcoes v11+v12+v13
reais extraidas por AST das fontes hash-conferidas, sem executar os
scripts nem escrever nas frentes). Snippet copia byte-identica, doses 0."""
import ast, copy, hashlib, itertools, json, math, re, shutil
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
guarda = json.loads((BASE / "out/guarda.json").read_text())
assert guarda["decisao"].startswith("OFFLINE"), "guarda liberou render: redesenhar plano p/ render, nao rodar offline"
v13dir = S / "circulo-preto-barriga-titjob-v13-2026-12-14"
v12dir = S / "circulo-preto-barriga-titjob-v12-2026-12-14"
v11dir = S / "circulo-preto-barriga-titjob-v11-2026-12-14"
src = v13dir / "out/navel_mask_uniforms.gdshaderinc"
sha = hashlib.sha256(src.read_bytes()).hexdigest()
assert sha == "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855", sha
txt = src.read_text()
def uni(nome):
    m = re.search(rf"uniform \w+ {nome} = ([^;]+);", txt); assert m, nome; return m.group(1)
assert uni("navel_fill") == "0.0" and uni("navel_flat") == "0.0"
assert uni("navel_center") == "vec3(0.0, 0.415, 0.093)" and uni("navel_sigma") == "vec2(0.042, 0.050)"
# --- extrai funcoes v11, v12 e v13 reais por AST (fontes hash-conferidas) ---
SX, SY, CZ = 0.042, 0.050, 0.093
X_MAX = 0.01363
TRIO_CHAVES = ("corpo-unificado", "barriga-umbigo", "titjob-squeeze")
SHA_RE = re.compile(r"[0-9a-f]{64}")
ns = {"math": math, "re": re, "CX": 0.0, "CY": 0.415, "CZ": CZ, "SX": SX, "SY": SY,
      "Y_PISO": 0.330, "Y_TETO": 0.500, "X_MAX": X_MAX, "TRIO_CHAVES": TRIO_CHAVES,
      "SHA_RE": SHA_RE, "sha": sha,
      "BOOLS": ["trio_fechado", "fila_livre", "glb_unico", "antes_liso_visual", "hide_ok_v30_ok"]}
for d, fn, esperado, queridas in [
        (v11dir, "scripts/decisao_v11.py",
         "cc70992d374e8690d22a828668389d5a2a0cc3e497125c836aaf5db4f3dd383f",
         {"validar_hide_normativo", "validar_v30_evidencia", "decidir_v11", "validar_aplicacao_v11"}),
        (v12dir, "scripts/decisao_v12.py",
         "916445eda801ed8a1e6a82c6e414b16cef274fce9ac233dd88f878996a277ed0",
         {"_sha_ok", "validar_guarda_identidade", "validar_v30_identidade",
          "validar_aplicacao_v12", "decidir_v12"}),
        (v13dir, "scripts/decisao_v13.py",
         "5877bf62ca720aaa7b077fac811668af3a0af49770adb3990ef2009825de3cda",
         {"_exato", "validar_aplicacao_v13", "validar_schema_identidade_v13", "decidir_v13"})]:
    py = d / fn
    assert hashlib.sha256(py.read_bytes()).hexdigest() == esperado, fn
    tree = ast.parse(py.read_text())
    achadas = set()
    for node in tree.body:
        if isinstance(node, ast.Assign) and len(node.targets) == 1 \
                and isinstance(node.targets[0], ast.Name) \
                and node.targets[0].id.startswith("CHAVES_"):
            exec(compile(ast.Module(body=[node], type_ignores=[]), str(py), "exec"), ns)
        if isinstance(node, ast.FunctionDef) and node.name in queridas:
            exec(compile(ast.Module(body=[node], type_ignores=[]), str(py), "exec"), ns)
            achadas.add(node.name)
    assert achadas == queridas, (fn, achadas)
decidir_v13, validar_aplicacao_v13 = ns["decidir_v13"], ns["validar_aplicacao_v13"]

HIDE_RE = re.compile(r"(dress_001|panties_001)([._-][A-Za-z0-9]+)*")
FRAME_RE = re.compile(r"V30 f_(?:\d{3}|[1-9]\d{3,})")  # padding observado f_080/f_083

def validar_aplicacao_v14(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    # aplicacao inalterada da v13 (schema exato, sigma declarado sem default)
    return validar_aplicacao_v13(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)

def validar_v14(m, versoes_mais_novas):
    if not isinstance(versoes_mais_novas, dict) or set(versoes_mais_novas) != set(TRIO_CHAVES):
        return {"ok": False, "motivo": "versoes_mais_novas ausentes/sem as 3 frentes exatas; trio sem amarra as versoes do snapshot nao decide"}
    for chave in TRIO_CHAVES:
        v = versoes_mais_novas[chave]
        if not (isinstance(v, str)
                and re.fullmatch(rf"{re.escape(chave)}-v[1-9]\d*-2026-12-14", v)):
            return {"ok": False, "motivo": f"versoes_mais_novas.{chave} {v!r} fora do padrao canonico"}
    ev = m.get("guarda_evidencia") or {}
    trio = ev.get("trio") or {}
    for chave in TRIO_CHAVES:
        if (trio.get(chave) or {}).get("dir") != versoes_mais_novas[chave]:
            return {"ok": False, "motivo": f"trio.{chave}.dir {(trio.get(chave) or {}).get('dir')!r} != versao mais nova declarada {versoes_mais_novas[chave]!r}; evidencia de trio velho fechado nao decide com frente mais nova aberta"}
    p = (ev.get("glb_unico") or {}).get("path")
    prefixo = versoes_mais_novas["corpo-unificado"] + "/"
    if not (isinstance(p, str) and p.startswith(prefixo) and p.endswith(".glb")
            and len(p) > len(prefixo) + 4 and ".." not in p.split("/")):
        return {"ok": False, "motivo": f"glb_unico.path {p!r} sem dir de origem {prefixo!r}; GLB unico tem de ser o do corpo-unificado mais novo, nao caminho solto/de outra frente"}
    hide = m.get("hide_lista")
    if not isinstance(hide, (list, tuple)) or len(set(hide)) != len(hide) \
            or any(not isinstance(n, str) or not HIDE_RE.fullmatch(n) for n in hide):
        return {"ok": False, "motivo": f"hide_lista {hide!r} nao-canonica/duplicada; so dress_001*/panties_001* com separador [._-] (espaco/newline/prefixo colado nao prova no oculto, nunca body_010*)"}
    v30 = m.get("v30_evidencia") or {}
    if v30.get("equivalente_direto"):
        fr = v30.get("frame_ref")
        if not (isinstance(fr, str) and FRAME_RE.fullmatch(fr)):
            return {"ok": False, "motivo": f"frame_ref {fr!r} fora do canonico V30 f_<nnn> (padding 3 digitos, ex. f_080); frame inventado/nao-canonico nao prova enquadramento"}
    if m.get("antes_px_escuros", 0) > 0 and m.get("max_local_fill10_flat05") == 0:
        return {"ok": False, "motivo": "antes_px>0 mas max_local_fill10_flat05==0; circulo medido com variante sem efeito local = metrica contraditoria, re-medir sem dose nem dispensa"}
    return {"ok": True, "motivo": "trio = versoes mais novas declaradas, GLB com dir de origem, hide/frame canonicos, metricas consistentes"}

def decidir_v14(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    d13 = decidir_v13(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256)
    if d13["decisao"].startswith("BLOQUEADO"):
        return d13
    # terminal v13 (NENHUMA/FILL/REJEITAR): v14 antes de valer
    s = validar_v14(m, versoes_mais_novas)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    if d13["decisao"] == "REJEITAR_DOSE" and "aplicacao" not in m:
        return {"decisao": "BLOQUEADO_APLICACAO",
                "motivo": "REJEITAR sem aplicacao amarrada na mesma chamada; max_local/peito de variante sem dose provada fill10+flat0,5 nao rejeita (nem doseia) — re-medir com aplicacao validada"}
    return {"decisao": d13["decisao"], "motivo": d13["motivo"] + "; v14: " + s["motivo"]}

# --- provas dos furos v13 (funcoes v13 reais via AST) ---
rem = [0.0, 0.415, 0.093]
CAND, FOLHA = "a" * 64, "c" * 64
GUARDA_SHA = hashlib.sha256(b"guarda-snapshot-declarado-v14").hexdigest()
HIDE_OK = ["dress_001", "panties_001"]
VERSOES = {k: f"{k}-v99-2026-12-14" for k in TRIO_CHAVES}
def _h(rotulo): return hashlib.sha256(rotulo.encode()).hexdigest()
def _trio(versao):
    return {k: {"dir": f"{k}-v{versao}-2026-12-14",
                "relatorio_sha256": _h(f"{k}:relatorio"),
                "manifesto_sha256": _h(f"{k}:manifesto"),
                "done_sha256": _h(f"{k}:done"),
                "manifesto_conferencia": "14/14", "folhas_n": 1} for k in TRIO_CHAVES}
EV_OK = {"trio_fechado": True, "godot_rodando_n": 0, "glbs_n": 1,
         "trio": _trio(99),
         "glb_unico": {"path": "corpo-unificado-v99-2026-12-14/proj/unificado.glb", "sha256": CAND},
         "guarda_sha256": GUARDA_SHA}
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
def _sem(d, *ks):
    d = copy.deepcopy(d)
    for k in ks: d.pop(k, None)
    return d
# furo G: v13 decide com trio velho / GLB sem origem; v14 bloqueia
furoG = {
 "trio_velho_v1": (dict(reap, guarda_evidencia=dict(EV_OK, trio=_trio(1),
     glb_unico={"path": "corpo-unificado-v1-2026-12-14/proj/unificado.glb", "sha256": CAND})), VERSOES),
 "trio_misto_corpo_v98": (dict(reap, guarda_evidencia=dict(EV_OK, trio={
     k: (dict(v, dir="corpo-unificado-v98-2026-12-14") if k == "corpo-unificado" else v)
     for k, v in _trio(99).items()})), VERSOES),
 "glb_path_sem_dir": (dict(reap, guarda_evidencia=dict(
     EV_OK, glb_unico={"path": "proj/unificado.glb", "sha256": CAND})), VERSOES),
 "glb_path_outra_frente": (dict(reap, guarda_evidencia=dict(
     EV_OK, glb_unico={"path": "barriga-umbigo-v99-2026-12-14/proj/unificado.glb", "sha256": CAND})), VERSOES),
 "versoes_ausentes": (dict(reap), None),
 "versoes_incompletas": (dict(reap), {"corpo-unificado": VERSOES["corpo-unificado"]}),
}
# furo H: hide/frame nao-canonicos
furoH = {
 "hide_duplicado": dict(reap, hide_lista=["dress_001", "dress_001", "panties_001"]),
 "hide_espaco": dict(reap, hide_lista=["dress_001 ", "panties_001"]),
 "hide_prefixo_colado": dict(reap, hide_lista=["dress_001evil", "panties_001"]),
 "hide_newline": dict(reap, hide_lista=["dress_001", "panties_001\n"]),
 "frame_f0": dict(reap, v30_evidencia=dict(V30_OK, frame_ref="V30 f_0")),
 "frame_f0080": dict(reap, v30_evidencia=dict(V30_OK, frame_ref="V30 f_0080")),
 "frame_f80": dict(reap, v30_evidencia=dict(V30_OK, frame_ref="V30 f_80")),
}
# furo I: variante sem aplicacao / metrica contraditoria (terminal v13 = REJEITAR/FILL)
furoI = {
 "rejeitar_max_local_sem_aplicacao": _sem(dict(reap, max_local_fill10_flat05=0.41), "aplicacao"),
 "rejeitar_peito_sem_aplicacao": _sem(dict(reap, peito_disp_mm=2.0), "aplicacao"),
 "fill_max_local_zero": dict(reap, max_local_fill10_flat05=0.0),
}
for k, (m, vers) in furoG.items():
    assert decidir_v13(m, CAND, FOLHA, GUARDA_SHA)["decisao"] == "FILL10_FLAT05", (k, decidir_v13(m, CAND, FOLHA, GUARDA_SHA))
    assert decidir_v14(m, CAND, FOLHA, GUARDA_SHA, vers)["decisao"].startswith("BLOQUEADO"), (k, decidir_v14(m, CAND, FOLHA, GUARDA_SHA, vers))
for k, m in furoH.items():
    assert decidir_v13(m, CAND, FOLHA, GUARDA_SHA)["decisao"] == "FILL10_FLAT05", (k, decidir_v13(m, CAND, FOLHA, GUARDA_SHA))
    assert decidir_v14(m, CAND, FOLHA, GUARDA_SHA, VERSOES)["decisao"].startswith("BLOQUEADO"), k
for k, m in furoI.items():
    assert decidir_v13(m, CAND, FOLHA, GUARDA_SHA)["decisao"] in ("FILL10_FLAT05", "REJEITAR_DOSE"), (k, decidir_v13(m, CAND, FOLHA, GUARDA_SHA))
    assert decidir_v14(m, CAND, FOLHA, GUARDA_SHA, VERSOES)["decisao"].startswith("BLOQUEADO"), k
# dispensa tambem nao vale com trio velho / hide nao-canonico
for k, m in {"liso_trio_velho": dict(base, guarda_evidencia=dict(EV_OK, trio=_trio(1),
                 glb_unico={"path": "corpo-unificado-v1-2026-12-14/proj/unificado.glb", "sha256": CAND})),
             "liso_hide_duplicado": dict(base, hide_lista=["dress_001", "dress_001", "panties_001"])}.items():
    assert decidir_v13(m, CAND, FOLHA, GUARDA_SHA)["decisao"] == "NENHUMA_DOSE", k
    assert decidir_v14(m, CAND, FOLHA, GUARDA_SHA, VERSOES)["decisao"].startswith("BLOQUEADO"), k
# casos v13 preservados (com versoes declaradas + path com dir)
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
 "fill_sem_aplicacao": (_sem(reap, "aplicacao"), "BLOQUEADO_APLICACAO"),
 "centro_flanco": (dict(reap, aplicacao=dict(AP_OK, centro=[0.042, 0.415, 0.093],
                                             centro_remedido=[0.042, 0.415, 0.093])), "BLOQUEADO_APLICACAO"),
 "guarda_sem_id": (dict(reap, guarda_evidencia={"trio_fechado": True, "godot_rodando_n": 0, "glbs_n": 1}), "BLOQUEADO_IDENTIDADE"),
 "frame_banana": (dict(reap, v30_evidencia=dict(V30_OK, frame_ref="banana")), "BLOQUEADO_IDENTIDADE")}
for k, (m, esp) in casos.items():
    assert decidir_v14(m, CAND, FOLHA, GUARDA_SHA, VERSOES)["decisao"] == esp, \
        (k, decidir_v14(m, CAND, FOLHA, GUARDA_SHA, VERSOES))
front = {"max_local_0,30": decidir_v14(dict(reap, max_local_fill10_flat05=0.30), CAND, FOLHA, GUARDA_SHA, VERSOES)["decisao"],
 "max_local_0,300001": decidir_v14(dict(reap, max_local_fill10_flat05=0.300001), CAND, FOLHA, GUARDA_SHA, VERSOES)["decisao"],
 "peito_+0,5": decidir_v14(dict(reap, peito_disp_mm=0.5), CAND, FOLHA, GUARDA_SHA, VERSOES)["decisao"],
 "peito_0,500001": decidir_v14(dict(reap, peito_disp_mm=0.500001), CAND, FOLHA, GUARDA_SHA, VERSOES)["decisao"],
 "x_0,01363": decidir_v14(dict(reap, aplicacao=dict(AP_OK, centro=[X_MAX, 0.415, 0.093],
                                                    centro_remedido=[X_MAX, 0.415, 0.093])), CAND, FOLHA, GUARDA_SHA, VERSOES)["decisao"],
 "x_0,013631": decidir_v14(dict(reap, aplicacao=dict(AP_OK, centro=[0.013631, 0.415, 0.093],
                                                     centro_remedido=[0.013631, 0.415, 0.093])), CAND, FOLHA, GUARDA_SHA, VERSOES)["decisao"],
 "conferencia_2de2": decidir_v14(dict(reap, guarda_evidencia=dict(EV_OK, trio={
     k: dict(v, manifesto_conferencia="2/2") for k, v in _trio(99).items()})), CAND, FOLHA, GUARDA_SHA, VERSOES)["decisao"],
 "hide_sufixo_blender_ok": decidir_v14(dict(reap, hide_lista=["dress_001.001", "panties_001_2"]), CAND, FOLHA, GUARDA_SHA, VERSOES)["decisao"]}
assert front == {"max_local_0,30": "FILL10_FLAT05", "max_local_0,300001": "REJEITAR_DOSE",
 "peito_+0,5": "FILL10_FLAT05", "peito_0,500001": "REJEITAR_DOSE",
 "x_0,01363": "FILL10_FLAT05", "x_0,013631": "BLOQUEADO_APLICACAO",
 "conferencia_2de2": "FILL10_FLAT05", "hide_sufixo_blender_ok": "FILL10_FLAT05"}, front
# grade 768 valida = distribuicao v13/v12; variantes ruins nunca terminais
cont = {}; cont_bad = {}; n = 0
for trio_f, fila, glb, hide in itertools.product([True, False], repeat=4):
    for px, liso in [(0, True), (120, False), (0, False), (120, True)]:
        for ml in (0.0185, 0.30, 0.300001):
            for pe in (0.0, 0.5, -0.5, 0.500001):
                m = {"trio_fechado": trio_f, "fila_livre": fila, "glb_unico": glb,
                     "antes_px_escuros": px, "antes_liso_visual": liso,
                     "max_local_fill10_flat05": ml, "peito_disp_mm": pe, "hide_ok_v30_ok": hide,
                     "hide_lista": HIDE_OK, "glb_sha256": CAND, "folha_sha256": FOLHA,
                     "guarda_evidencia": {"trio_fechado": trio_f, "godot_rodando_n": 0 if fila else 3,
                                          "glbs_n": 1 if glb else 2, "trio": _trio(99),
                                          "glb_unico": {"path": "corpo-unificado-v99-2026-12-14/proj/unificado.glb", "sha256": CAND},
                                          "guarda_sha256": GUARDA_SHA},
                     "v30_evidencia": copy.deepcopy(V30_OK), "aplicacao": copy.deepcopy(AP_OK)}
                d = decidir_v14(m, CAND, FOLHA, GUARDA_SHA, VERSOES)["decisao"]; n += 1; cont[d] = cont.get(d, 0) + 1
                if d in ("FILL10_FLAT05", "NENHUMA_DOSE"):
                    assert trio_f and fila and glb and hide
                ruins = [dict(m, guarda_evidencia=dict(m["guarda_evidencia"], trio=_trio(1),
                                glb_unico={"path": "corpo-unificado-v1-2026-12-14/proj/unificado.glb", "sha256": CAND})),
                         dict(m, hide_lista=["dress_001", "dress_001", "panties_001"]),
                         dict(m, v30_evidencia=dict(V30_OK, frame_ref="V30 f_0")),
                         _sem(m, "aplicacao")]
                for i, bad in enumerate(ruins):
                    db = decidir_v14(bad, CAND, FOLHA, GUARDA_SHA, VERSOES)["decisao"]
                    cont_bad[db] = cont_bad.get(db, 0) + 1
                    if i < 3:  # identidade/hide/frame ruins bloqueiam qualquer terminal
                        assert db not in ("FILL10_FLAT05", "NENHUMA_DOSE", "REJEITAR_DOSE"), db
                    else:  # sem aplicacao: FILL/REJEITAR bloqueiam; NENHUMA (sem dose) dispensa
                        assert db not in ("FILL10_FLAT05", "REJEITAR_DOSE"), db
assert n == 768 and cont == {"NENHUMA_DOSE": 12, "FILL10_FLAT05": 6, "REJEITAR_DOSE": 6,
 "BLOQUEADO_INCONSISTENTE": 384, "BLOQUEADO_GUARDA": 360}, cont
apl = {"exata": validar_aplicacao_v14(0.010, 0.5, rem, rem, [SX, SY], alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "sigma_none": validar_aplicacao_v14(0.010, 0.5, rem, rem, None, alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "sem_alvo": validar_aplicacao_v14(0.010, 0.5, rem, rem, [SX, SY])}
assert apl["exata"]["ok"] and not apl["sigma_none"]["ok"] and not apl["sem_alvo"]["ok"]
checks = {"casos": f"{len(casos)}/{len(casos)}", "fronteiras_inclusivas": front, "grade_exaustiva_n": n,
 "grade_distribuicao_v14": cont, "grade_variantes_ruins": cont_bad,
 "furoG_v13_decide_v14_bloqueia": list(furoG),
 "furoH_v13_decide_v14_bloqueia": list(furoH),
 "furoI_v13_decide_v14_bloqueia": list(furoI),
 "aplicacao_casos": {k: v["ok"] for k, v in apl.items()},
 "snippet_parse_defaults_zero": True, "guarda_offline": True,
 "v11_v12_v13_funcoes_via_ast_hash_conferido": True}
out = {"snippet_sha256": sha, "centro": [0.0, 0.415, 0.093], "sigma": [SX, SY], "doses_nascem": [0.0, 0.0],
 "caixa_y": [0.330, 0.500], "x_max": X_MAX,
 "furos_v13": {"G_trio_velho_glb_sem_origem": "trio v1 fechado consistente e glb_unico.path solto/de outra frente decidiam com frentes mais novas abertas; v14 versoes_mais_novas declaradas == trio.dir e path prefixado pelo dir corpo-unificado mais novo",
              "H_hide_frame_nao_canonicos": "hide so prefixo (espaco/prefixo colado/newline/duplicado) e frame f_0/f_0080 passavam; v14 hide unico canonico com separador [._-] e frame f_[1-9] sem zero a esquerda",
              "I_variante_sem_aplicacao": "REJEITAR sem aplicacao (dose da variante nao provada) e px>0 com max_local==0 doseavam/rejeitavam; v14 REJEITAR exige aplicacao validada e px>0+max_local==0 bloqueia inconsistente"},
 "validar_aplicacao_v14": apl, "checks": checks,
 "preflight_base_final": "trio fechado RELATORIO/MANIFESTO/DONE hash integral+folha+fila livre+GLB unico (sha declarado) -> guarda.json do snapshot com sha declarado + versoes_mais_novas do snapshot -> reimport/mtime -> hide so dress_001*+panties_001* canonicos unicos nunca body_010* -> centro re-medido ancora triangulo+baricentricas -> variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil sem roupa V30 lado a lado mesma pose/enquadramento ou sem equivalente declarado -> metricas schema exato com hide_lista+glb_sha256+folha_sha256+guarda_evidencia(guarda_sha256+trio=versoes mais novas+glb_unico path com dir de origem)+v30_evidencia(frame canonico)+aplicacao(sigma declarado+alvo exato, obrigatoria p/ FILL e REJEITAR) -> decidir_v14(metricas, sha_glb, sha_folha, sha_guarda, versoes_mais_novas) num passo so -> olhar folha -> Lucas/PC/S25",
 "veredito": "Offline: decidir_v14 fecha trio velho/GLB sem origem, hide/frame nao-canonicos e variante sem aplicacao da v13 sem afrouxar; grade/casos/fronteiras v13 preservados; nenhuma dose/render/compilacao com guarda offline."}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/decisao_v14.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
shutil.copyfile(src, BASE / "out/navel_mask_uniforms.gdshaderinc")
contrato = f"""# Contrato v14 — circulo preto barriga titjob: trio mais novo + origem do GLB + canonico (offline)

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

## decidir_v14 (scripts/decisao_v14.py, out/decisao_v14.json)
Furo G da v13: trio v1 fechado consistente (hashes distintos, conferencia
canonica, snapshot declarado) decidia com frentes mais novas abertas, e
glb_unico.path relativo solto/de outra frente nao provava origem. v14:
`decidir_v14(m, sha_glb, sha_folha, sha_guarda, versoes_mais_novas)` exige
trio.dir == versao mais nova declarada do snapshot e path prefixado pelo
dir corpo-unificado mais novo.
Furo H da v13: hide so prefixo ("dress_001 ", "dress_001evil",
"panties_001\\n", duplicado) e frame "V30 f_0"/"f_80"/"f_0080" passavam.
v14: hide unico canonico ^(dress_001|panties_001)([._-][A-Za-z0-9]+)*$ e
frame ^V30 f_(\\d{3}|[1-9]\\d{3,})$ (padding observado f_080/f_083).
Furo I da v13: REJEITAR sem aplicacao (dose da variante nao provada
fill10+flat0,5) e px>0 com max_local==0 decidiam. v14: REJEITAR exige
aplicacao amarrada validada (NENHUMA segue sem dose); px>0+max_local==0
bloqueia inconsistente. Grade valida 768 = distribuicao v13 {cont};
fronteiras max_local==0,30 / |peito|==0,5mm / |x|==0,01363 / conferencia
2/2 inclusivas; casos 19/19.
Snippet `{sha[:8]}…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso com hide/V30;
fill10+flat0,5 seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha+fila livre+GLB unico (sha declarado);
guarda.json do snapshot com sha declarado + versoes_mais_novas; reimport/
mtime; hide so `dress_001*`+`panties_001*` canonicos unicos, nunca
`body_010*`; centro re-medido; variantes antes/fill10/fill10+flat0,5;
frontal/zoom/perfil; V30 lado a lado ou sem equivalente declarado;
metricas schema exato com hide_lista+glb_sha256+folha_sha256+
guarda_evidencia(guarda_sha256+trio=versoes mais novas+glb_unico path com
dir de origem)+v30_evidencia(frame canonico)+aplicacao(sigma+alvo exato,
obrigatoria p/ FILL e REJEITAR); `decidir_v14()` num passo so; OLHAR
folha; Lucas/PC/S25.
"""
(BASE / "out/contrato_v14.md").write_text(contrato)
print(json.dumps(checks)); print("furos G/H/I fechados:", list(furoG), list(furoH), list(furoI))
