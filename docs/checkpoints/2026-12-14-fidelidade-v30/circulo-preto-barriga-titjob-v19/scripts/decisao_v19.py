"""decidir_v19 (offline, sem Godot) — furos da v18, sem afrouxar.

Furo V (qualificador acessorio/generico na gramatica v18): QUALIF da v18
inclui chain/link/pair e genericos de cena/rig (main/sub/part/seg/segment/
helper/guide/aux/ctrl/ik/fk/def/bind/orig/rest/pose/geo/geometry/node) e
mesh irrestrito — neck_chain/wrist_chain/hair_chain (colar/pulseira),
ear_pair, chest_main/hip_part/neck_segment (painel de roupa), chest_ctrl/
arm_helper/torso_geo e chest_mesh/hip_mesh/neck_mesh/thigh_mesh/hand_mesh/
head_mesh (malha de roupa/acessorio nomeada haste+generico) VISIVEIS
decidem na v18. v19: qualificadores so posicionais anatomicos
(l/r/left/right/front/back/upper/lower/inner/outer/center/centre/middle/
base/tip/side/mirror); mesh so apos haste de cabeca/cabelo (hair_mesh da
fronteira v18 preservado); resto bloqueia fail-closed p/ preflight conferir
nomes reais e revisar contra o observado, nunca afrouxando no escuro.
Furo W (folha diag/ref/v2/sem-body concatenada/abreviada): a v18 so barra
token exato diag/diagnostico/v2 e substring referencia/reference —
folha_diag2_final/folha_diagfinal/folha_ref_final/folha_v2final/
folha_finalv2/folha_sem_body010/folha_body010_oculto/folha_hidden_final/
folha_antiga_final/folha_sem_corpo em sheets/ decidem (DIAG sem body_010
ou folha velha/de referencia como folha final). v19: folha exatamente v19
e basename compacto sem diag/referencia/reference/v2/body010/sembody/
semcorpo/ocult/hidden/antiga/velha/anterior/previa nem token ref*.
Furo X (duplicata por fold nao-canonico): o fold v18 (caixa+separador)
nao cobre fronteira letra-digito nem borda — hair001+hair_001,
hair_01/hair_1+hair_001 e hair_001_/hair_001-+hair_001
(extracao nao-canonica do mesmo no) decidem; no terminando em separador
sozinho tambem. v19: fold canonico (borda removida, separador antes do
sufixo numerico removido, zeros a esquerda normalizados) sem duplicata e
nenhum no terminando em separador.
Semantica v18 preservada no resto (funcoes v11..v18 reais extraidas por AST
das fontes hash-conferidas, sem executar os scripts nem escrever nas
frentes; folha v19 reescrita p/ v18 so p/ chamar decidir_v18, mesma folha).
Snippet copia byte-identica, doses 0."""
import ast, copy, hashlib, itertools, json, math, re, shutil
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
guarda = json.loads((BASE / "out/guarda.json").read_text())
assert guarda["decisao"].startswith("OFFLINE"), "guarda liberou render: redesenhar plano p/ render, nao rodar offline"
dirs = {v: S / f"circulo-preto-barriga-titjob-v{v}-2026-12-14" for v in range(11, 19)}
src = dirs[18] / "out/navel_mask_uniforms.gdshaderinc"
sha = hashlib.sha256(src.read_bytes()).hexdigest()
assert sha == "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855", sha
txt = src.read_text()
def uni(nome):
    m = re.search(rf"uniform \w+ {nome} = ([^;]+);", txt); assert m, nome; return m.group(1)
assert uni("navel_fill") == "0.0" and uni("navel_flat") == "0.0"
assert uni("navel_center") == "vec3(0.0, 0.415, 0.093)" and uni("navel_sigma") == "vec2(0.042, 0.050)"
SX, SY, CZ = 0.042, 0.050, 0.093
X_MAX = 0.01363
TRIO_CHAVES = ("corpo-unificado", "barriga-umbigo", "titjob-squeeze")
SHA_RE = re.compile(r"[0-9a-f]{64}")
ns = {"math": math, "re": re, "hashlib": hashlib, "json": json, "CX": 0.0, "CY": 0.415, "CZ": CZ, "SX": SX, "SY": SY,
      "Y_PISO": 0.330, "Y_TETO": 0.500, "X_MAX": X_MAX, "TRIO_CHAVES": TRIO_CHAVES,
      "SHA_RE": SHA_RE, "sha": sha,
      "BOOLS": ["trio_fechado", "fila_livre", "glb_unico", "antes_liso_visual", "hide_ok_v30_ok"]}
ns["ns"] = ns  # HASTES da v18 referencia o dict ns da propria fonte
for v, esperado, queridas in [
        (11, "cc70992d374e8690d22a828668389d5a2a0cc3e497125c836aaf5db4f3dd383f",
         {"validar_hide_normativo", "validar_v30_evidencia", "decidir_v11", "validar_aplicacao_v11"}),
        (12, "916445eda801ed8a1e6a82c6e414b16cef274fce9ac233dd88f878996a277ed0",
         {"_sha_ok", "validar_guarda_identidade", "validar_v30_identidade",
          "validar_aplicacao_v12", "decidir_v12"}),
        (13, "5877bf62ca720aaa7b077fac811668af3a0af49770adb3990ef2009825de3cda",
         {"_exato", "validar_aplicacao_v13", "validar_schema_identidade_v13", "decidir_v13"}),
        (14, "542811f383ad911b4a128c3f9a3782d36c0d43aa76a4c82995f51538162fc7c1",
         {"validar_aplicacao_v14", "validar_v14", "decidir_v14"}),
        (15, "374ad5c98b3d3453c3e674d8beeea66bd6c6bbcb1e0eb70647347cce231af6b0",
         {"validar_aplicacao_v15", "validar_v15", "decidir_v15"}),
        (16, "899ffe2d6cfbcbf3be9a13556fc9cf0f555b0ede7c1d08f75dc2efb5f5153386",
         {"validar_aplicacao_v16", "validar_v16", "decidir_v16"}),
        (17, "a0798878a349bce30842ed740c27a6b83d6d365db2d3b37dfb7619e72c3eca1b",
         {"_nos_lista_sha", "validar_aplicacao_v17", "validar_v17", "decidir_v17"}),
        (18, "8d71abe3ad43558f568cdb2492864dd44e88bcd3591ae9266d603064034b1088",
         {"_haste_exata", "_no_gramatica_ok", "validar_aplicacao_v18",
          "validar_v18", "decidir_v18"})]:
    py = dirs[v] / f"scripts/decisao_v{v}.py"
    assert hashlib.sha256(py.read_bytes()).hexdigest() == esperado, py
    tree = ast.parse(py.read_text()); achadas = set()
    for node in tree.body:
        if isinstance(node, ast.Assign) and len(node.targets) == 1 \
                and isinstance(node.targets[0], ast.Name) \
                and (node.targets[0].id.startswith("CHAVES_")
                     or node.targets[0].id in ("HIDE_RE", "FRAME_RE", "SEG_RE",
                                                "GLB_BASE_RE", "FOLHA_PATH_RE", "NO_RE",
                                                "BODY_RE", "FOLHA_PATH_RE16", "FOLHA_V2_SHA",
                                                "ROUPA_TOKENS", "FOLHA_PATH_RE17",
                                                "ROUPA_HASTES", "NAO_ROUPA_HASTES",
                                                "FOLHA_PATH_RE18", "HASTES", "QUALIF",
                                                "PREFIXOS")):
            exec(compile(ast.Module(body=[node], type_ignores=[]), str(py), "exec"), ns)
        if isinstance(node, ast.FunctionDef) and node.name in queridas:
            exec(compile(ast.Module(body=[node], type_ignores=[]), str(py), "exec"), ns)
            achadas.add(node.name)
    assert achadas == queridas, (py, achadas)
ns["HASTES"].discard("spine2")  # descarte da fonte v18 (Expr, fora do AST de assigns)
decidir_v18, validar_aplicacao_v18 = ns["decidir_v18"], ns["validar_aplicacao_v18"]
BODY_RE = ns["BODY_RE"]
_nos_lista_sha, _haste_exata = ns["_nos_lista_sha"], ns["_haste_exata"]

FOLHA_PATH_RE19 = re.compile(
    r"circulo-preto-barriga-titjob-v19-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")
# gramatica v19: haste exata (v18) + qualificadores so posicionais anatomicos
QUALIF19 = {"l", "r", "left", "right", "front", "back", "upper", "lower",
            "inner", "outer", "center", "centre", "middle", "base", "tip",
            "side", "mirror"}
MESH_OK = {"hair", "eye", "eyeball", "eyelash", "eyebrow", "teeth", "tooth",
           "tongue", "lip", "nose", "ear"}

def _mesh_ok(run0):
    if run0 in MESH_OK:
        return True
    return any(run0.endswith(suf) and run0[:-len(suf)] in MESH_OK
               for suf in ("es", "s", "l", "r"))

def _no_gramatica19_ok(n):
    runs = [r for r in re.split(r"[^A-Za-z]+", n.lower()) if r]
    if not runs:
        return False
    if _haste_exata(runs[0]):
        resto = runs[1:]
    elif runs[0] in QUALIF19 and len(runs) > 1 and _haste_exata(runs[1]):
        resto = runs[2:]
    else:
        return False
    return all(_haste_exata(r) or r in QUALIF19
               or (r == "mesh" and _mesh_ok(runs[0])) for r in resto)

def _fold19(n):
    s = re.sub(r"[._-]+", "_", n.lower()).strip("_")
    s = re.sub(r"_(\d+)$", r"\1", s)
    m = re.search(r"(\d+)$", s)
    if m:
        s = s[:m.start()] + str(int(m.group(1)))
    return s

def validar_aplicacao_v19(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v18(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)

def validar_v19(m, nos_reais_glb, folha_path):
    if not FOLHA_PATH_RE19.fullmatch(folha_path or ""):
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v19-2026-12-14/sheets/*.png; folha de frente anterior/futura nao decide dose nem dispensa"}
    base_folha = folha_path.rsplit("/", 1)[1][:-4].lower()
    compacto = re.sub(r"[^a-z0-9]+", "", base_folha)
    tokens = [t for t in re.split(r"[^a-z0-9]+", base_folha) if t]
    proibidas = ("diag", "referencia", "reference", "v2", "body010", "sembody",
                 "semcorpo", "ocult", "hidden", "antiga", "antigo", "velha",
                 "velho", "anterior", "previa", "previo")
    achadas = [p for p in proibidas if p in compacto]
    if achadas or any(re.fullmatch(r"ref\d*|ref(final|antes|depois|v\d+)", t)
                      for t in tokens) or "finalref" in compacto \
            or compacto.endswith("ref"):
        return {"ok": False, "motivo": f"folha {base_folha!r} com marcador diag/ref/v2/sem-body/oculto/antiga {achadas}; folha DIAG nao-normativa, de referencia ou velha nao e folha final da validacao sem roupa"}
    if not isinstance(nos_reais_glb, (list, tuple)) or not nos_reais_glb \
            or any(not isinstance(n, str) for n in nos_reais_glb):
        return {"ok": False, "motivo": f"nos_reais_glb {nos_reais_glb!r} invalida"}
    borda = [n for n in nos_reais_glb if n[-1:] in "._-"]
    if borda:
        return {"ok": False, "motivo": f"nos terminando em separador {borda}; extracao nao-canonica nao prova lista real do GLB"}
    folds = [_fold19(n) for n in nos_reais_glb]
    if len(set(folds)) != len(folds):
        dup = sorted({f for f in folds if folds.count(f) > 1})
        return {"ok": False, "motivo": f"nos duplicados sob fold canonico {dup}; extracao nao-canonica (hair001/hair_01/hair_001_/hair_001) nao prova lista real do GLB"}
    hide = set(m.get("hide_lista") or []) if isinstance(m, dict) else set()
    for n in nos_reais_glb:
        if n in hide or BODY_RE.fullmatch(n):
            continue
        if not _no_gramatica19_ok(n):
            return {"ok": False, "motivo": f"no {n!r} fora do hide fora da gramatica v19 (acessorio/generico: neck_chain/ear_pair/chest_main/hip_part/chest_ctrl/chest_mesh...); qualificador generico nao prova sem roupa, preflight confere nomes reais"}
    return {"ok": True, "motivo": "folha exatamente v19 sem diag/ref/v2/sem-body/oculto/antiga, nos sem duplicata sob fold canonico nem borda de separador, gramatica v19 de nos fora do hide"}

def decidir_v19(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path,
                nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    # folha v19 -> v18 so p/ a semantica v18 (mesma folha, frente-relative)
    fp18 = folha_path.replace("-v19-2026-12-14/", "-v18-2026-12-14/", 1) \
        if isinstance(folha_path, str) else folha_path
    d18 = decidir_v18(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb,
                      fp18, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256)
    if d18["decisao"].startswith("BLOQUEADO"):
        return d18
    s = validar_v19(m, nos_reais_glb, folha_path)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d18["decisao"], "motivo": d18["motivo"] + "; v19: " + s["motivo"]}

# --- provas dos furos v18 (funcoes v18 reais via AST) ---
rem = [0.0, 0.415, 0.093]
CAND, FOLHA = "a" * 64, "c" * 64
GUARDA_SHA = hashlib.sha256(b"guarda-snapshot-declarado-v19").hexdigest()
HIDE_OK = ["dress_001", "panties_001"]
NOS_OK = ["body_010", "dress_001", "panties_001", "hair_001"]
FP18 = "circulo-preto-barriga-titjob-v18-2026-12-14/sheets/folha_final.png"
FP19 = "circulo-preto-barriga-titjob-v19-2026-12-14/sheets/folha_final.png"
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
def D18(m, nos=NOS_OK, fp=FP18, cand=CAND, folha=FOLHA, guarda_sha=GUARDA_SHA, lista_sha=None):
    return decidir_v18(m, cand, folha, guarda_sha, VERSOES, nos, fp, cand, folha,
                       _nos_lista_sha(list(nos)) if lista_sha is None else lista_sha)["decisao"]
def D19(m, nos=NOS_OK, fp=FP19, cand=CAND, folha=FOLHA, guarda_sha=GUARDA_SHA, lista_sha=None):
    return decidir_v19(m, cand, folha, guarda_sha, VERSOES, nos, fp, cand, folha,
                       _nos_lista_sha(list(nos)) if lista_sha is None else lista_sha)["decisao"]
# furo V: acessorio/generico por qualificador + mesh fora da cabeca
furoV = ["neck_chain", "wrist_chain", "ankle_chain", "hair_chain",
         "finger_chain", "ear_chain", "ear_pair", "chest_main", "hip_part",
         "neck_segment", "chest_ctrl", "arm_helper", "hair_guide",
         "torso_geo", "chest_node", "hip_sub", "chest_mesh", "hip_mesh",
         "neck_mesh", "thigh_mesh", "hand_mesh", "head_mesh"]
for nome in furoV:
    nos = NOS_OK + [nome]
    assert D18(reap, nos=nos) == "FILL10_FLAT05", (nome, D18(reap, nos=nos))
    assert D19(reap, nos=nos).startswith("BLOQUEADO"), (nome, D19(reap, nos=nos))
assert D18(base, nos=NOS_OK + ["neck_chain"]) == "NENHUMA_DOSE"
assert D19(base, nos=NOS_OK + ["neck_chain"]).startswith("BLOQUEADO")
# furo W: folha diag/ref/v2/sem-body concatenada/abreviada
furoW = ["folha_diag2_final", "folha_diagfinal", "folha_diagnostico2",
         "folha_ref_final", "folha_ref2_final", "folha_v2final",
         "folha_finalv2", "folha_sem_body010", "folha_sem_body010_final",
         "folha_body010_oculto", "folha_oculto_final", "folha_hidden_final",
         "folha_antiga_final", "folha_sem_corpo"]
for nome in furoW:
    assert D18(reap, fp=f"circulo-preto-barriga-titjob-v18-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D19(reap, fp=f"circulo-preto-barriga-titjob-v19-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D18(base, fp="circulo-preto-barriga-titjob-v18-2026-12-14/sheets/folha_sem_body010.png") == "NENHUMA_DOSE"
assert D19(base, fp="circulo-preto-barriga-titjob-v19-2026-12-14/sheets/folha_sem_body010.png").startswith("BLOQUEADO")
# furo X: duplicata por fold nao-canonico + borda de separador
furoX = {"fronteira_letra_digito": NOS_OK + ["hair001"],
         "zeros_01": NOS_OK + ["hair_01"],
         "sem_zeros_1": NOS_OK + ["hair_1"],
         "borda_underscore": NOS_OK + ["hair_001_"],
         "borda_hifen": NOS_OK + ["hair_001-"],
         "borda_sozinho": NOS_OK + ["hair_002_"]}
for k, nos in furoX.items():
    assert D18(reap, nos=nos) == "FILL10_FLAT05", (k, D18(reap, nos=nos))
    assert D19(reap, nos=nos).startswith("BLOQUEADO"), (k, D19(reap, nos=nos))
assert D18(base, nos=NOS_OK + ["hair001"]) == "NENHUMA_DOSE"
assert D19(base, nos=NOS_OK + ["hair001"]).startswith("BLOQUEADO")
# casos v18 preservados (folha v19)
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
    assert D19(m) == esp, (k, D19(m))
def _path(p): return dict(reap, guarda_evidencia=dict(EV_OK, glb_unico={"path": p, "sha256": CAND}))
front = {"max_local_0,30": D19(dict(reap, max_local_fill10_flat05=0.30)),
 "max_local_0,300001": D19(dict(reap, max_local_fill10_flat05=0.300001)),
 "peito_+0,5": D19(dict(reap, peito_disp_mm=0.5)),
 "peito_0,500001": D19(dict(reap, peito_disp_mm=0.500001)),
 "x_0,01363": D19(dict(reap, aplicacao=dict(AP_OK, centro=[X_MAX, 0.415, 0.093],
                                                    centro_remedido=[X_MAX, 0.415, 0.093]))),
 "x_0,013631": D19(dict(reap, aplicacao=dict(AP_OK, centro=[0.013631, 0.415, 0.093],
                                                     centro_remedido=[0.013631, 0.415, 0.093]))),
 "conferencia_2de2": D19(dict(reap, guarda_evidencia=dict(EV_OK, trio={
     k: dict(v, manifesto_conferencia="2/2") for k, v in _trio(99).items()}))),
 "hide_sufixo_blender_exato_ok": D19(
     dict(reap, hide_lista=["dress_001.001", "panties_001_2"]),
     nos=["body_010", "dress_001.001", "panties_001_2"]),
 "body_sufixo_ok": D19(reap, nos=["body_010.001", "dress_001", "panties_001", "eyes_001"]),
 "folha_v19_ok": D19(reap),
 "folha_v18_bloqueia": D19(reap, fp=FP18),
 "gramatica_spine_breast_ok": D19(reap, nos=NOS_OK + ["spine_001", "breast_l"]),
 "gramatica_eyeball_ok": D19(reap, nos=NOS_OK + ["eyeball_l", "eyelashes_001", "hair_mesh", "cheekbone_r"]),
 "gramatica_posicao_ok": D19(reap, nos=NOS_OK + ["hair_front", "breast_tip", "hair_side"]),
 "path_subdir_ok": D19(_path("corpo-unificado-v99-2026-12-14/proj/sub.dir/unificado_v2.glb"))}
assert front == {"max_local_0,30": "FILL10_FLAT05", "max_local_0,300001": "REJEITAR_DOSE",
 "peito_+0,5": "FILL10_FLAT05", "peito_0,500001": "REJEITAR_DOSE",
 "x_0,01363": "FILL10_FLAT05", "x_0,013631": "BLOQUEADO_APLICACAO",
 "conferencia_2de2": "FILL10_FLAT05", "hide_sufixo_blender_exato_ok": "FILL10_FLAT05",
 "body_sufixo_ok": "FILL10_FLAT05",
 "folha_v19_ok": "FILL10_FLAT05", "folha_v18_bloqueia": "BLOQUEADO_IDENTIDADE",
 "gramatica_spine_breast_ok": "FILL10_FLAT05",
 "gramatica_eyeball_ok": "FILL10_FLAT05",
 "gramatica_posicao_ok": "FILL10_FLAT05",
 "path_subdir_ok": "FILL10_FLAT05"}, front
# grade 768 valida = distribuicao v18; variantes ruins nunca terminais
cont = {}; cont_bad = {}; n = 0
FP19_DIAG = "circulo-preto-barriga-titjob-v19-2026-12-14/sheets/folha_sem_body010.png"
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
                d = D19(m); n += 1; cont[d] = cont.get(d, 0) + 1
                if d in ("FILL10_FLAT05", "NENHUMA_DOSE"):
                    assert trio_f and fila and glb and hide
                ruins = [(m, NOS_OK + ["hair_hat"], FP19),
                         (m, NOS_OK + ["neck_chain"], FP19),
                         (m, NOS_OK + ["chest_mesh"], FP19),
                         (m, NOS_OK, FP19_DIAG),
                         (m, NOS_OK + ["hair001"], FP19),
                         (_sem(m, "aplicacao"), NOS_OK, FP19)]
                for i, (bad, nos, fp) in enumerate(ruins):
                    db = D19(bad, nos=nos, fp=fp)
                    cont_bad[db] = cont_bad.get(db, 0) + 1
                    if i < 5:
                        assert db not in ("FILL10_FLAT05", "NENHUMA_DOSE", "REJEITAR_DOSE"), db
                    else:
                        assert db not in ("FILL10_FLAT05", "REJEITAR_DOSE"), db
assert n == 768 and cont == {"NENHUMA_DOSE": 12, "FILL10_FLAT05": 6, "REJEITAR_DOSE": 6,
 "BLOQUEADO_INCONSISTENTE": 384, "BLOQUEADO_GUARDA": 360}, cont
apl = {"exata": validar_aplicacao_v19(0.010, 0.5, rem, rem, [SX, SY], alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "sigma_none": validar_aplicacao_v19(0.010, 0.5, rem, rem, None, alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "sem_alvo": validar_aplicacao_v19(0.010, 0.5, rem, rem, [SX, SY])}
assert apl["exata"]["ok"] and not apl["sigma_none"]["ok"] and not apl["sem_alvo"]["ok"]
checks = {"casos": f"{len(casos)}/{len(casos)}", "fronteiras_inclusivas": front, "grade_exaustiva_n": n,
 "grade_distribuicao_v19": cont, "grade_variantes_ruins": cont_bad,
 "furoV_v18_decide_v19_bloqueia": furoV,
 "furoW_v18_decide_v19_bloqueia": furoW,
 "furoX_v18_decide_v19_bloqueia": list(furoX),
 "aplicacao_casos": {k: v["ok"] for k, v in apl.items()},
 "snippet_parse_defaults_zero": True, "guarda_offline": True,
 "v11_a_v18_funcoes_via_ast_hash_conferido": True}
out = {"snippet_sha256": sha, "centro": [0.0, 0.415, 0.093], "sigma": [SX, SY], "doses_nascem": [0.0, 0.0],
 "caixa_y": [0.330, 0.500], "x_max": X_MAX,
 "furos_v18": {"V_qualificador_acessorio_generico": "QUALIF v18 com chain/link/pair+genericos main/sub/part/segment/helper/ctrl/geo/node e mesh irrestrito deixava neck_chain/wrist_chain/ear_pair/chest_main/hip_part/chest_ctrl/chest_mesh/hip_mesh/head_mesh visiveis decidirem; v19 qualificadores so posicionais anatomicos e mesh so cabeca/cabelo",
              "W_folha_diag_ref_sem_body_concatenada": "token exato diag/v2 da v18 deixava folha_diag2_final/folha_diagfinal/folha_ref_final/folha_v2final/folha_sem_body010/folha_body010_oculto/folha_antiga_final decidirem; v19 basename compacto sem diag/ref/v2/body010/sembody/semcorpo/ocult/hidden/antiga/velha/anterior/previa",
              "X_fold_nao_canonico": "fold caixa/separador da v18 deixava hair001/hair_01/hair_1/hair_001_/hair_001- + hair_001 decidirem; v19 fold canonico fronteira letra-digito+zeros+borda e nenhum no terminando em separador"},
 "validar_aplicacao_v19": apl, "checks": checks,
 "preflight_base_final": "trio fechado RELATORIO/MANIFESTO/DONE hash integral+folha propria+manifesto conferivel+fila livre+GLB unico origem (sha declarado) -> guarda.json do snapshot com sha declarado + versoes_mais_novas -> reimport/mtime -> ler nomes reais dos nos do GLB unico (nos_glb_sha256 = sha do GLB lido; nos_lista_sha256 = sha canonico da lista extraida, distinto das demais identidades) -> hide so dress_001*+panties_001* canonicos == nos de roupa reais, todo no fora do hide na gramatica v19 (haste exata+qualificadores posicionais, mesh so cabeca/cabelo; nome legitimo fora dela revisa a gramatica contra o observado, nunca afrouxando no escuro), exatamente um body_010* presente nunca oculto, nos sem duplicata sob fold canonico nem borda de separador -> centro re-medido ancora triangulo+baricentricas -> variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil sem roupa V30 lado a lado mesma pose/enquadramento ou sem equivalente declarado, folha nova arquivada em circulo-...-v19/sheets/ sem marcador diag/ref/v2/sem-body/oculto/antiga (folha_arquivo_sha256 = sha do arquivo) -> metricas schema exato + aplicacao(sigma+alvo, obrigatoria FILL/REJEITAR) -> decidir_v19(metricas, sha_glb, sha_folha, sha_guarda, versoes_mais_novas, nos_reais_glb, folha_path, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256) num passo so -> olhar folha -> Lucas/PC/S25",
 "veredito": "Offline: decidir_v19 fecha qualificador acessorio/generico+mesh fora da cabeca, folha diag/ref/v2/sem-body concatenada e duplicata por fold nao-canonico da v18 sem afrouxar; grade/casos/fronteiras v18 preservados; nenhuma dose/render/compilacao com guarda offline."}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/decisao_v19.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
shutil.copyfile(src, BASE / "out/navel_mask_uniforms.gdshaderinc")
contrato = f"""# Contrato v19 — circulo preto barriga titjob: qualificadores posicionais + folha sem diag/ref/sem-body + fold canonico (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado/pre-tL, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto/nadegas-domo nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
corpo-unificado/barriga/squeeze versoes mais novas fechado
RELATORIO/MANIFESTO/DONE hash integral + folha propria + manifesto conferivel
+ fila livre + GLB unico origem/nos reais/hash integral + hide exato nomes
reais GLB; senao offline declarar sem render.
Hide normativo: so `dress_001*`+`panties_001*`, nunca `body_010*` (DIAG com
body_010 oculto nao e validacao normativa).

## decidir_v19 (scripts/decisao_v19.py, out/decisao_v19.json)
Furo V da v18: QUALIF com chain/link/pair+genericos main/sub/part/segment/
helper/ctrl/geo/node e mesh irrestrito — neck_chain/wrist_chain/ear_pair/
chest_main/hip_part/chest_ctrl/chest_mesh/hip_mesh/head_mesh visiveis
decidiam. v19: qualificadores so posicionais anatomicos; mesh so
cabeca/cabelo (hair_mesh preservado).
Furo W da v18: token exato diag/v2 — folha_diag2_final/folha_diagfinal/
folha_ref_final/folha_v2final/folha_sem_body010/folha_body010_oculto/
folha_antiga_final decidiam. v19: folha exatamente v19, basename compacto
sem diag/ref/v2/body010/sembody/semcorpo/ocult/hidden/antiga/velha/
anterior/previa.
Furo X da v18: fold caixa/separador — hair001/hair_01/hair_1/hair_001_/
hair_001- + hair_001 decidiam. v19: fold canonico (fronteira
letra-digito+zeros+borda), nenhum no terminando em separador.
Grade valida 768 = distribuicao v18 {cont}; fronteiras
max_local==0,30 / |peito|==0,5mm / |x|==0,01363 / conferencia 2/2 / hide
sufixo Blender exato / body sufixo / folha v19 / gramatica spine+breast+
eyeball+hair_mesh+posicao inclusivas; casos 19/19.
Snippet `{sha[:8]}…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso condicoes finais com
hide/V30; fill10+flat0,5 recentrado seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha propria+manifesto conferivel+fila livre+GLB
unico origem (sha declarado); guarda.json do snapshot com sha declarado +
versoes_mais_novas; reimport/mtime; ler nomes reais dos nos do GLB unico
(nos_glb_sha256 = sha lido; nos_lista_sha256 = sha canonico da lista,
distinto das demais identidades); hide so `dress_001*`+`panties_001*`
canonicos == nos de roupa reais, todo no fora do hide na gramatica v19,
exatamente um `body_010*` presente nunca oculto, sem duplicata sob fold
canonico nem borda de separador; centro re-medido; variantes
antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30 lado a lado ou sem
equivalente declarado; folha nova em v19/sheets/ sem diag/ref/v2/sem-body/
oculto/antiga (folha_arquivo_sha256 = sha do arquivo); metricas schema
exato + aplicacao (sigma+alvo exato, obrigatoria p/ FILL e REJEITAR);
`decidir_v19()` num passo so; OLHAR folha; Lucas/PC/S25.
"""
(BASE / "out/contrato_v19.md").write_text(contrato)
print(json.dumps(checks)); print("furos V/W/X fechados:", furoV, furoW, list(furoX))
