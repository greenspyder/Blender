#!/usr/bin/env python3
"""decidir_v15 (offline, sem Godot) — furos da v14, sem afrouxar.

Furo J (hide canonico inventado/incompleto): a v14 valida a FORMA do
hide_lista (dress_001/panties_001 canonicos unicos), mas nao amarra aos
nomes REAIS do GLB final — hide ["dress_001","panties_001"] decide FILL/
dispensa mesmo se os nos reais sao dress_001.001/panties_001_2 (nada foi
ocultado, "sem roupa" falso) ou se ha um dress_001.001 extra visivel.
v15: decidir_v15(..., nos_reais_glb, folha_path) exige a lista de nos
reais declarada do preflight (leitura do GLB unico, como sha_guarda/
versoes: declaracao independente conferivel) e hide_lista == conjunto
exato dos nos reais dress_001*/panties_001* (existencia + completude;
body_010* real nunca entra; no de roupa real nao-canonico bloqueia pela
forma v14 — fail-closed, preflight confere).
Furo K (path GLB nao-canonico): prefixo de origem v14 aceita segmentos
"//", "./", newline/espaco e basename ".glb" sem stem — caminho que nao
prova arquivo real conferivel. v15: segmentos canonicos
[A-Za-z0-9][A-Za-z0-9._-]* sem "..", basename <stem>.glb.
Furo L (folha sem origem): folha_sha256 declarado pode ser a folha v2 de
referencia (ou qualquer folha velha) com trio novo — sha amarra conteudo,
nao origem/recencia. v15: folha_path declarado tem de ser
circulo-preto-barriga-titjob-v>=15-2026-12-14/sheets/<nome>.png (folha
final nasce nesta frente ou sucessora; folha v2/v14 nao decide dose nem
dispensa). Semantica v14 preservada no resto (funcoes v11+v12+v13+v14
reais extraidas por AST das fontes hash-conferidas, sem executar os
scripts nem escrever nas frentes). Snippet copia byte-identica, doses 0."""
import ast, copy, hashlib, itertools, json, math, re, shutil
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
guarda = json.loads((BASE / "out/guarda.json").read_text())
assert guarda["decisao"].startswith("OFFLINE"), "guarda liberou render: redesenhar plano p/ render, nao rodar offline"
v14dir = S / "circulo-preto-barriga-titjob-v14-2026-12-14"
v13dir = S / "circulo-preto-barriga-titjob-v13-2026-12-14"
v12dir = S / "circulo-preto-barriga-titjob-v12-2026-12-14"
v11dir = S / "circulo-preto-barriga-titjob-v11-2026-12-14"
src = v14dir / "out/navel_mask_uniforms.gdshaderinc"
sha = hashlib.sha256(src.read_bytes()).hexdigest()
assert sha == "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855", sha
txt = src.read_text()
def uni(nome):
    m = re.search(rf"uniform \w+ {nome} = ([^;]+);", txt); assert m, nome; return m.group(1)
assert uni("navel_fill") == "0.0" and uni("navel_flat") == "0.0"
assert uni("navel_center") == "vec3(0.0, 0.415, 0.093)" and uni("navel_sigma") == "vec2(0.042, 0.050)"
# --- extrai funcoes v11, v12, v13 e v14 reais por AST (fontes hash-conferidas) ---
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
         {"_exato", "validar_aplicacao_v13", "validar_schema_identidade_v13", "decidir_v13"}),
        (v14dir, "scripts/decisao_v14.py",
         "542811f383ad911b4a128c3f9a3782d36c0d43aa76a4c82995f51538162fc7c1",
         {"validar_aplicacao_v14", "validar_v14", "decidir_v14"})]:
    py = d / fn
    assert hashlib.sha256(py.read_bytes()).hexdigest() == esperado, fn
    tree = ast.parse(py.read_text())
    achadas = set()
    for node in tree.body:
        if isinstance(node, ast.Assign) and len(node.targets) == 1 \
                and isinstance(node.targets[0], ast.Name) \
                and (node.targets[0].id.startswith("CHAVES_")
                     or node.targets[0].id in ("HIDE_RE", "FRAME_RE")):
            exec(compile(ast.Module(body=[node], type_ignores=[]), str(py), "exec"), ns)
        if isinstance(node, ast.FunctionDef) and node.name in queridas:
            exec(compile(ast.Module(body=[node], type_ignores=[]), str(py), "exec"), ns)
            achadas.add(node.name)
    assert achadas == queridas, (fn, achadas)
decidir_v14, validar_aplicacao_v14 = ns["decidir_v14"], ns["validar_aplicacao_v14"]

SEG_RE = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]*")
GLB_BASE_RE = re.compile(r"[A-Za-z0-9][A-Za-z0-9_-]*\.glb")
FOLHA_PATH_RE = re.compile(
    r"circulo-preto-barriga-titjob-v([1-9]\d*)-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")

def validar_aplicacao_v15(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v14(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)

def validar_v15(m, nos_reais_glb, folha_path):
    if not isinstance(nos_reais_glb, (list, tuple)) or not nos_reais_glb \
            or any(not isinstance(n, str) or not n
                   or any(c.isspace() or ord(c) < 32 or c in "/\\:" for c in n)
                   for n in nos_reais_glb) \
            or len(set(nos_reais_glb)) != len(nos_reais_glb):
        return {"ok": False, "motivo": f"nos_reais_glb {nos_reais_glb!r} ausentes/duplicados/nao-canonicos; hide sem nomes reais do GLB unico nao prova sem roupa"}
    roupa_real = {n for n in nos_reais_glb
                  if n.startswith("dress_001") or n.startswith("panties_001")}
    hide = m.get("hide_lista") or []
    if set(hide) != roupa_real:
        return {"ok": False, "motivo": f"hide_lista {sorted(hide)} != nos de roupa reais {sorted(roupa_real)}; hide inventado (no inexistente, nada oculto) ou incompleto (roupa visivel) nao valida sem roupa, nunca body_010*"}
    p = ((m.get("guarda_evidencia") or {}).get("glb_unico") or {}).get("path")
    segs = p.split("/") if isinstance(p, str) else []
    if len(segs) < 2 or any(not SEG_RE.fullmatch(s) or ".." in s or s.endswith(".")
                            for s in segs) \
            or not GLB_BASE_RE.fullmatch(segs[-1]):
        return {"ok": False, "motivo": f"glb_unico.path {p!r} nao-canonico (segmento vazio/./espaco/newline ou basename sem stem); caminho nao prova o GLB unico conferivel"}
    mm = FOLHA_PATH_RE.fullmatch(folha_path) if isinstance(folha_path, str) else None
    if not mm or int(mm.group(1)) < 15:
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v>=15-2026-12-14/sheets/*.png; folha velha/de outra frente (ex. referencia v2) nao decide dose nem dispensa"}
    return {"ok": True, "motivo": "hide == nos de roupa reais do GLB, path GLB canonico, folha origem v15+"}

def decidir_v15(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    d14 = decidir_v14(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas)
    if d14["decisao"].startswith("BLOQUEADO"):
        return d14
    s = validar_v15(m, nos_reais_glb, folha_path)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d14["decisao"], "motivo": d14["motivo"] + "; v15: " + s["motivo"]}

# --- provas dos furos v14 (funcoes v14 reais via AST) ---
rem = [0.0, 0.415, 0.093]
CAND, FOLHA = "a" * 64, "c" * 64
GUARDA_SHA = hashlib.sha256(b"guarda-snapshot-declarado-v15").hexdigest()
HIDE_OK = ["dress_001", "panties_001"]
NOS_OK = ["body_010", "dress_001", "panties_001", "hair_001"]
FOLHA_PATH = "circulo-preto-barriga-titjob-v15-2026-12-14/sheets/folha_final.png"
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
def D14(m): return decidir_v14(m, CAND, FOLHA, GUARDA_SHA, VERSOES)["decisao"]
def D15(m, nos=NOS_OK, fp=FOLHA_PATH):
    return decidir_v15(m, CAND, FOLHA, GUARDA_SHA, VERSOES, nos, fp)["decisao"]
# furo J: hide nao amarrado aos nos reais
furoJ = {
 "hide_inventado_nos_sufixo": (dict(reap), ["body_010", "dress_001.001", "panties_001_2"]),
 "hide_incompleto_dress_extra": (dict(reap), ["body_010", "dress_001", "dress_001.001", "panties_001"]),
 "nos_ausentes": (dict(reap), None),
 "nos_duplicados": (dict(reap), ["body_010", "dress_001", "dress_001", "panties_001"]),
 "nos_sem_roupa": (dict(reap), ["body_010", "hair_001"]),
 "liso_hide_inventado": (dict(base), ["body_010", "dress_001.001", "panties_001_2"]),
}
# furo K: path GLB nao-canonico (prefixo de origem ok)
def _path(p): return dict(reap, guarda_evidencia=dict(EV_OK, glb_unico={"path": p, "sha256": CAND}))
furoK = {
 "path_barra_dupla": _path("corpo-unificado-v99-2026-12-14/proj//unificado.glb"),
 "path_ponto": _path("corpo-unificado-v99-2026-12-14/proj/./unificado.glb"),
 "path_newline": _path("corpo-unificado-v99-2026-12-14/proj\n/unificado.glb"),
 "path_basename_sem_stem": _path("corpo-unificado-v99-2026-12-14/proj/.glb"),
 "path_espaco_stem": _path("corpo-unificado-v99-2026-12-14/proj/unificado .glb"),
}
# furo L: folha sem origem v15+
furoL = {
 "folha_v2_referencia": "circulo-preto-barriga-titjob-v2-2026-12-14/sheets/folha_v2_referencia.png",
 "folha_v14": "circulo-preto-barriga-titjob-v14-2026-12-14/sheets/folha_final.png",
 "folha_outra_frente": "corpo-unificado-v99-2026-12-14/sheets/folha_final.png",
 "folha_sem_sheets": "circulo-preto-barriga-titjob-v15-2026-12-14/folha_final.png",
 "folha_ausente": None,
}
for k, (m, nos) in furoJ.items():
    assert D14(m) in ("FILL10_FLAT05", "NENHUMA_DOSE"), (k, D14(m))
    assert D15(m, nos=nos).startswith("BLOQUEADO"), (k, D15(m, nos=nos))
for k, m in furoK.items():
    assert D14(m) == "FILL10_FLAT05", (k, D14(m))
    assert D15(m).startswith("BLOQUEADO"), (k, D15(m))
for k, fp in furoL.items():
    assert D14(reap) == "FILL10_FLAT05", k
    assert D15(reap, fp=fp).startswith("BLOQUEADO"), (k, D15(reap, fp=fp))
assert D15(base, fp=furoL["folha_v2_referencia"]).startswith("BLOQUEADO")
# casos v14 preservados (com nos reais + folha origem)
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
    assert D15(m) == esp, (k, D15(m))
front = {"max_local_0,30": D15(dict(reap, max_local_fill10_flat05=0.30)),
 "max_local_0,300001": D15(dict(reap, max_local_fill10_flat05=0.300001)),
 "peito_+0,5": D15(dict(reap, peito_disp_mm=0.5)),
 "peito_0,500001": D15(dict(reap, peito_disp_mm=0.500001)),
 "x_0,01363": D15(dict(reap, aplicacao=dict(AP_OK, centro=[X_MAX, 0.415, 0.093],
                                                    centro_remedido=[X_MAX, 0.415, 0.093]))),
 "x_0,013631": D15(dict(reap, aplicacao=dict(AP_OK, centro=[0.013631, 0.415, 0.093],
                                                     centro_remedido=[0.013631, 0.415, 0.093]))),
 "conferencia_2de2": D15(dict(reap, guarda_evidencia=dict(EV_OK, trio={
     k: dict(v, manifesto_conferencia="2/2") for k, v in _trio(99).items()}))),
 "hide_sufixo_blender_exato_ok": D15(
     dict(reap, hide_lista=["dress_001.001", "panties_001_2"]),
     nos=["body_010", "dress_001.001", "panties_001_2"]),
 "folha_v15_ok": D15(reap),
 "folha_v14_bloqueia": D15(reap, fp=furoL["folha_v14"]),
 "path_subdir_ok": D15(_path("corpo-unificado-v99-2026-12-14/proj/sub.dir/unificado_v2.glb"))}
assert front == {"max_local_0,30": "FILL10_FLAT05", "max_local_0,300001": "REJEITAR_DOSE",
 "peito_+0,5": "FILL10_FLAT05", "peito_0,500001": "REJEITAR_DOSE",
 "x_0,01363": "FILL10_FLAT05", "x_0,013631": "BLOQUEADO_APLICACAO",
 "conferencia_2de2": "FILL10_FLAT05", "hide_sufixo_blender_exato_ok": "FILL10_FLAT05",
 "folha_v15_ok": "FILL10_FLAT05", "folha_v14_bloqueia": "BLOQUEADO_IDENTIDADE",
 "path_subdir_ok": "FILL10_FLAT05"}, front
# grade 768 valida = distribuicao v14; variantes ruins nunca terminais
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
                d = D15(m); n += 1; cont[d] = cont.get(d, 0) + 1
                if d in ("FILL10_FLAT05", "NENHUMA_DOSE"):
                    assert trio_f and fila and glb and hide
                ruins = [(m, ["body_010", "dress_001.001", "panties_001_2"], FOLHA_PATH),
                         (dict(m, guarda_evidencia=dict(m["guarda_evidencia"],
                              glb_unico={"path": "corpo-unificado-v99-2026-12-14/proj//unificado.glb", "sha256": CAND})),
                          NOS_OK, FOLHA_PATH),
                         (m, NOS_OK, furoL["folha_v2_referencia"]),
                         (_sem(m, "aplicacao"), NOS_OK, FOLHA_PATH)]
                for i, (bad, nos, fp) in enumerate(ruins):
                    db = D15(bad, nos=nos, fp=fp)
                    cont_bad[db] = cont_bad.get(db, 0) + 1
                    if i < 3:
                        assert db not in ("FILL10_FLAT05", "NENHUMA_DOSE", "REJEITAR_DOSE"), db
                    else:
                        assert db not in ("FILL10_FLAT05", "REJEITAR_DOSE"), db
assert n == 768 and cont == {"NENHUMA_DOSE": 12, "FILL10_FLAT05": 6, "REJEITAR_DOSE": 6,
 "BLOQUEADO_INCONSISTENTE": 384, "BLOQUEADO_GUARDA": 360}, cont
apl = {"exata": validar_aplicacao_v15(0.010, 0.5, rem, rem, [SX, SY], alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "sigma_none": validar_aplicacao_v15(0.010, 0.5, rem, rem, None, alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "sem_alvo": validar_aplicacao_v15(0.010, 0.5, rem, rem, [SX, SY])}
assert apl["exata"]["ok"] and not apl["sigma_none"]["ok"] and not apl["sem_alvo"]["ok"]
checks = {"casos": f"{len(casos)}/{len(casos)}", "fronteiras_inclusivas": front, "grade_exaustiva_n": n,
 "grade_distribuicao_v15": cont, "grade_variantes_ruins": cont_bad,
 "furoJ_v14_decide_v15_bloqueia": list(furoJ),
 "furoK_v14_decide_v15_bloqueia": list(furoK),
 "furoL_v14_decide_v15_bloqueia": list(furoL),
 "aplicacao_casos": {k: v["ok"] for k, v in apl.items()},
 "snippet_parse_defaults_zero": True, "guarda_offline": True,
 "v11_v12_v13_v14_funcoes_via_ast_hash_conferido": True}
out = {"snippet_sha256": sha, "centro": [0.0, 0.415, 0.093], "sigma": [SX, SY], "doses_nascem": [0.0, 0.0],
 "caixa_y": [0.330, 0.500], "x_max": X_MAX,
 "furos_v14": {"J_hide_inventado_incompleto": "hide canonico decidia sem amarra aos nomes reais do GLB (no inexistente nada oculto / dress extra visivel); v15 nos_reais_glb declarados do preflight e hide == conjunto exato dress_001*/panties_001* reais",
              "K_path_glb_nao_canonico": "prefixo de origem aceitava //, ./, newline/espaco, basename .glb sem stem; v15 segmentos canonicos sem .. e basename <stem>.glb",
              "L_folha_sem_origem": "folha_sha declarado podia ser folha v2 de referencia com trio novo; v15 folha_path circulo-...-v>=15/sheets/*.png"},
 "validar_aplicacao_v15": apl, "checks": checks,
 "preflight_base_final": "trio fechado RELATORIO/MANIFESTO/DONE hash integral+folha+fila livre+GLB unico (sha declarado) -> guarda.json do snapshot com sha declarado + versoes_mais_novas -> reimport/mtime -> ler nomes reais dos nos do GLB unico -> hide so dress_001*+panties_001* canonicos == nos de roupa reais, nunca body_010* -> centro re-medido ancora triangulo+baricentricas -> variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil sem roupa V30 lado a lado mesma pose/enquadramento ou sem equivalente declarado, folha arquivada em circulo-...-v>=15/sheets/ -> metricas schema exato + aplicacao(sigma+alvo, obrigatoria FILL/REJEITAR) -> decidir_v15(metricas, sha_glb, sha_folha, sha_guarda, versoes_mais_novas, nos_reais_glb, folha_path) num passo so -> olhar folha -> Lucas/PC/S25",
 "veredito": "Offline: decidir_v15 fecha hide inventado/incompleto, path GLB nao-canonico e folha sem origem da v14 sem afrouxar; grade/casos/fronteiras v14 preservados; nenhuma dose/render/compilacao com guarda offline."}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/decisao_v15.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
shutil.copyfile(src, BASE / "out/navel_mask_uniforms.gdshaderinc")
contrato = f"""# Contrato v15 — circulo preto barriga titjob: hide = nos reais + path/folha origem (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL fora, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
corpo-unificado/barriga/squeeze versoes mais novas fechado
RELATORIO/MANIFESTO/DONE hash integral + folha + fila livre + GLB unico
origem + hide canonico nomes reais GLB; senao offline declarar sem render.
Hide normativo: so `dress_001*`+`panties_001*`, nunca `body_010*` (DIAG com
body_010 oculto nao e validacao normativa).

## decidir_v15 (scripts/decisao_v15.py, out/decisao_v15.json)
Furo J da v14: hide canonico inventado/incompleto decidia — nos reais
dress_001.001/panties_001_2 com hide dress_001/panties_001 (nada oculto) ou
dress extra visivel. v15: `decidir_v15(..., nos_reais_glb, folha_path)` exige
nos reais declarados do preflight (leitura do GLB unico) e hide == conjunto
exato dos nos reais dress_001*/panties_001*.
Furo K da v14: path GLB com //, ./, newline/espaco ou basename .glb sem stem
passava com prefixo de origem. v15: segmentos canonicos sem `..`, basename
<stem>.glb.
Furo L da v14: folha_sha declarado podia ser a folha v2 de referencia com
trio novo. v15: folha_path em circulo-preto-barriga-titjob-v>=15-2026-12-14/
sheets/*.png. Grade valida 768 = distribuicao v14 {cont}; fronteiras
max_local==0,30 / |peito|==0,5mm / |x|==0,01363 / conferencia 2/2 / hide
sufixo Blender exato / folha v15 inclusivas; casos 19/19.
Snippet `{sha[:8]}…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso condicoes finais com
hide/V30; fill10+flat0,5 recentrado seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha+fila livre+GLB unico (sha declarado);
guarda.json do snapshot com sha declarado + versoes_mais_novas; reimport/
mtime; ler nomes reais dos nos do GLB unico; hide so `dress_001*`+
`panties_001*` canonicos == nos de roupa reais, nunca `body_010*`; centro
re-medido; variantes antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30
lado a lado ou sem equivalente declarado; folha em v>=15/sheets/; metricas
schema exato + aplicacao (sigma+alvo exato, obrigatoria p/ FILL e REJEITAR);
`decidir_v15()` num passo so; OLHAR folha; Lucas/PC/S25.
"""
(BASE / "out/contrato_v15.md").write_text(contrato)
print(json.dumps(checks)); print("furos J/K/L fechados:", list(furoJ), list(furoK), list(furoL))
