"""decidir_v18 (offline, sem Godot) — furos da v17, sem afrouxar.

Furo S (allowlist so prefixo do 1o run / runs seguintes livres): a v17
classifica no fora do hide por runs[0].startswith(haste nao-roupa) e nao
olha os runs seguintes — headband/necktie/wristwatch/eyeglasses/chestplate/
armband (acessorio concatenado comecando com haste conhecida) e hair_hat/
hair_veil/hand_glove/foot_sock/neck_choker/root_hat/armature_hat (acessorio
no 2o run) VISIVEIS decidem. Era o limite documentado da v17. v18: gramatica
estrita — 1o run e haste anatomica EXATA (plural/lado/qualificador-prefixo
fechados) ou qualificador fechado seguido de haste exata; cada run seguinte
e haste exata ou qualificador fechado; qualquer outro token bloqueia
(fail-closed p/ preflight conferir nomes reais e revisar contra o observado,
nunca afrouxando no escuro).
Furo T (identidade nova fora do conjunto distinto): nos_lista_sha256 nasceu
na v17 e nao entrou no conjunto de hashes distintos da v13
(guarda/GLB/folha/snippet/trio) — folha, GLB, guarda ou hash do trio IGUAL ao
sha canonico da lista de nos decide (identidade reusada entre papeis). v18:
nos_lista_sha256 distinto de todas as demais identidades declaradas.
Furo U (folha diag/referencia/v2 variante + no duplicado por fold): folha
exatamente v17 da v17 aceita folha_diag_sem_body010.png (DIAG nao-normativo
como folha final), folha_referencia_final.png e folha_v2_final.png em
sheets/; e nos Hair_001+hair_001 / hair-001+hair_001 (duplicata por caixa/
separador, extracao nao-canonica) decidem. v18: folha exatamente v18 sem
token diag/referencia/reference/v2 no basename; nos sem duplicata sob fold
(caixa+separador [._-]).
Semantica v17 preservada no resto (funcoes v11..v17 reais extraidas por AST
das fontes hash-conferidas, sem executar os scripts nem escrever nas
frentes; folha v18 reescrita p/ v17 so p/ chamar decidir_v17, mesma folha).
Snippet copia byte-identica, doses 0."""
import ast, copy, hashlib, itertools, json, math, re, shutil
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
guarda = json.loads((BASE / "out/guarda.json").read_text())
assert guarda["decisao"].startswith("OFFLINE"), "guarda liberou render: redesenhar plano p/ render, nao rodar offline"
dirs = {v: S / f"circulo-preto-barriga-titjob-v{v}-2026-12-14" for v in range(11, 18)}
src = dirs[17] / "out/navel_mask_uniforms.gdshaderinc"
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
         {"_nos_lista_sha", "validar_aplicacao_v17", "validar_v17", "decidir_v17"})]:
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
                                                "ROUPA_HASTES", "NAO_ROUPA_HASTES")):
            exec(compile(ast.Module(body=[node], type_ignores=[]), str(py), "exec"), ns)
        if isinstance(node, ast.FunctionDef) and node.name in queridas:
            exec(compile(ast.Module(body=[node], type_ignores=[]), str(py), "exec"), ns)
            achadas.add(node.name)
    assert achadas == queridas, (py, achadas)
decidir_v17, validar_aplicacao_v17 = ns["decidir_v17"], ns["validar_aplicacao_v17"]
BODY_RE, FOLHA_V2_SHA = ns["BODY_RE"], ns["FOLHA_V2_SHA"]
_nos_lista_sha = ns["_nos_lista_sha"]

FOLHA_PATH_RE18 = re.compile(
    r"circulo-preto-barriga-titjob-v18-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")
# gramatica estrita de no nao-roupa: haste anatomica exata + qualificadores fechados
HASTES = set(ns["NAO_ROUPA_HASTES"]) | {
    "eyeball", "eyelid", "forehead", "cheekbone", "collarbone", "nostril",
    "nail", "brow", "lash", "iris", "pupil", "sclera", "gum", "throat",
    "clavicle", "rib", "waist", "abdomen", "butt", "glute", "heel", "sole",
    "palm", "knuckle", "joint", "muscle", "tendon", "vein", "lid", "feet",
    "scalp", "skull", "spine2"}
HASTES.discard("spine2")
QUALIF = {"l", "r", "left", "right", "front", "back", "upper", "lower",
          "inner", "outer", "center", "centre", "middle", "base", "tip",
          "mesh", "geo", "geometry", "node", "ctrl", "ik", "fk", "def",
          "bind", "orig", "rest", "pose", "helper", "guide", "aux", "main",
          "sub", "part", "seg", "segment", "chain", "link", "side", "pair",
          "mirror"}
PREFIXOS = ("upper", "lower", "inner", "outer", "left", "right")

def _haste_exata(run):
    if run in HASTES:
        return True
    for suf in ("es", "s", "l", "r"):
        if run.endswith(suf) and run[:-len(suf)] in HASTES:
            return True
    for p in PREFIXOS:
        if run.startswith(p) and run[len(p):] in HASTES:
            return True
    return False

def _no_gramatica_ok(n):
    runs = [r for r in re.split(r"[^A-Za-z]+", n.lower()) if r]
    if not runs:
        return False
    if _haste_exata(runs[0]):
        resto = runs[1:]
    elif runs[0] in QUALIF and len(runs) > 1 and _haste_exata(runs[1]):
        resto = runs[2:]
    else:
        return False
    return all(_haste_exata(r) or r in QUALIF for r in resto)

def validar_aplicacao_v18(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v17(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)

def validar_v18(m, nos_reais_glb, folha_path, nos_lista_sha256,
                glb_candidato_sha256, folha_declarada_sha256, guarda_declarada_sha256):
    if not FOLHA_PATH_RE18.fullmatch(folha_path or ""):
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v18-2026-12-14/sheets/*.png; folha de frente anterior/futura nao decide dose nem dispensa"}
    base_folha = folha_path.rsplit("/", 1)[1][:-4].lower()
    tokens = [t for t in re.split(r"[^a-z0-9]+", base_folha) if t]
    if {"diag", "diagnostico", "referencia", "reference", "v2"} & set(tokens) \
            or "referencia" in base_folha or "reference" in base_folha:
        return {"ok": False, "motivo": f"folha {base_folha!r} com token diag/referencia/v2; folha DIAG nao-normativa ou de referencia nao e folha final da validacao sem roupa"}
    if not isinstance(nos_reais_glb, (list, tuple)) or not nos_reais_glb \
            or any(not isinstance(n, str) for n in nos_reais_glb):
        return {"ok": False, "motivo": f"nos_reais_glb {nos_reais_glb!r} invalida"}
    folds = [re.sub(r"[._-]+", "_", n.lower()) for n in nos_reais_glb]
    if len(set(folds)) != len(folds):
        dup = sorted({f for f in folds if folds.count(f) > 1})
        return {"ok": False, "motivo": f"nos duplicados sob fold caixa/separador {dup}; extracao nao-canonica (Hair_001+hair_001) nao prova lista real do GLB"}
    identidades = {"glb": glb_candidato_sha256, "folha": folha_declarada_sha256,
                   "guarda": guarda_declarada_sha256, "snippet": sha,
                   "folha_v2": FOLHA_V2_SHA}
    trio = ((m.get("guarda_evidencia") or {}).get("trio") or {}) if isinstance(m, dict) else {}
    for chave in TRIO_CHAVES:
        for campo in ("relatorio_sha256", "manifesto_sha256", "done_sha256"):
            identidades[f"{chave}.{campo}"] = (trio.get(chave) or {}).get(campo)
    reusos = sorted(k for k, v in identidades.items() if v == nos_lista_sha256)
    if reusos:
        return {"ok": False, "motivo": f"nos_lista_sha256 reusado como identidade {reusos}; sha da lista de nos nao e folha/GLB/guarda/snippet/hash do trio — identidade reusada entre papeis nao decide"}
    hide = set(m.get("hide_lista") or []) if isinstance(m, dict) else set()
    for n in nos_reais_glb:
        if n in hide or BODY_RE.fullmatch(n):
            continue
        if not _no_gramatica_ok(n):
            return {"ok": False, "motivo": f"no {n!r} fora do hide fora da gramatica estrita nao-roupa (acessorio concatenado/2o run: headband/necktie/hair_hat/hand_glove/root_hat...); allowlist por prefixo nao prova sem roupa, preflight confere nomes reais"}
    return {"ok": True, "motivo": "folha exatamente v18 sem diag/referencia/v2, nos sem duplicata por fold, lista sha distinta das demais identidades, gramatica estrita de nos fora do hide"}

def decidir_v18(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path,
                nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    # folha v18 -> v17 so p/ a semantica v17 (mesma folha, frente-relative)
    fp17 = folha_path.replace("-v18-2026-12-14/", "-v17-2026-12-14/", 1) \
        if isinstance(folha_path, str) else folha_path
    d17 = decidir_v17(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb,
                      fp17, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256)
    if d17["decisao"].startswith("BLOQUEADO"):
        return d17
    s = validar_v18(m, nos_reais_glb, folha_path, nos_lista_sha256,
                    glb_candidato_sha256, folha_declarada_sha256, guarda_declarada_sha256)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d17["decisao"], "motivo": d17["motivo"] + "; v18: " + s["motivo"]}

# --- provas dos furos v17 (funcoes v17 reais via AST) ---
rem = [0.0, 0.415, 0.093]
CAND, FOLHA = "a" * 64, "c" * 64
GUARDA_SHA = hashlib.sha256(b"guarda-snapshot-declarado-v18").hexdigest()
HIDE_OK = ["dress_001", "panties_001"]
NOS_OK = ["body_010", "dress_001", "panties_001", "hair_001"]
FP17 = "circulo-preto-barriga-titjob-v17-2026-12-14/sheets/folha_final.png"
FP18 = "circulo-preto-barriga-titjob-v18-2026-12-14/sheets/folha_final.png"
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
def D17(m, nos=NOS_OK, fp=FP17, cand=CAND, folha=FOLHA, guarda_sha=GUARDA_SHA, lista_sha=None):
    return decidir_v17(m, cand, folha, guarda_sha, VERSOES, nos, fp, cand, folha,
                       _nos_lista_sha(list(nos)) if lista_sha is None else lista_sha)["decisao"]
def D18(m, nos=NOS_OK, fp=FP18, cand=CAND, folha=FOLHA, guarda_sha=GUARDA_SHA, lista_sha=None):
    return decidir_v18(m, cand, folha, guarda_sha, VERSOES, nos, fp, cand, folha,
                       _nos_lista_sha(list(nos)) if lista_sha is None else lista_sha)["decisao"]
# furo S: acessorio concatenado / 2o run livre
furoS = ["headband_001", "necktie_001", "wristwatch_001", "eyeglasses_001",
         "chestplate_001", "armband_001", "hairband_001", "earmuff_001",
         "hair_hat", "hair_veil", "hand_glove", "foot_sock", "neck_choker",
         "root_hat", "armature_hat", "finger_ring", "lip_stick", "thigh_high"]
for nome in furoS:
    nos = NOS_OK + [nome]
    assert D17(reap, nos=nos) == "FILL10_FLAT05", (nome, D17(reap, nos=nos))
    assert D18(reap, nos=nos).startswith("BLOQUEADO"), (nome, D18(reap, nos=nos))
assert D17(base, nos=NOS_OK + ["hair_hat"]) == "NENHUMA_DOSE"
assert D18(base, nos=NOS_OK + ["hair_hat"]).startswith("BLOQUEADO")
# furo T: lista sha reusado como outra identidade
LISTA = _nos_lista_sha(NOS_OK)
def _com_folha(m, f):
    m = copy.deepcopy(m); m["folha_sha256"] = f
    m["v30_evidencia"]["folha_sha256"] = f; m["aplicacao"]["alvo"]["folha_sha256"] = f
    return m
def _com_glb(m, g):
    m = copy.deepcopy(m); m["glb_sha256"] = g
    m["guarda_evidencia"]["glb_unico"]["sha256"] = g; m["aplicacao"]["alvo"]["glb_sha256"] = g
    return m
def _com_guarda(m, g):
    m = copy.deepcopy(m); m["guarda_evidencia"]["guarda_sha256"] = g; return m
def _com_trio(m, h):
    m = copy.deepcopy(m)
    m["guarda_evidencia"]["trio"]["corpo-unificado"]["relatorio_sha256"] = h; return m
furoT = {
 "folha_igual_lista": (_com_folha(reap, LISTA), {"folha": LISTA}),
 "glb_igual_lista": (_com_glb(reap, LISTA), {"cand": LISTA}),
 "guarda_igual_lista": (_com_guarda(reap, LISTA), {"guarda_sha": LISTA}),
 "trio_igual_lista": (_com_trio(reap, LISTA), {}),
}
for k, (m, kw) in furoT.items():
    assert D17(m, **kw) == "FILL10_FLAT05", (k, D17(m, **kw))
    assert D18(m, **kw).startswith("BLOQUEADO"), (k, D18(m, **kw))
assert D17(_com_folha(base, LISTA), folha=LISTA) == "NENHUMA_DOSE"
assert D18(_com_folha(base, LISTA), folha=LISTA).startswith("BLOQUEADO")
# furo U: folha diag/referencia/v2 variante + duplicata por fold
furoU_folha = ["folha_diag_sem_body010", "folha_referencia_final",
               "folha_v2_final", "referencia_final", "folha_reference_v2"]
for nome in furoU_folha:
    assert D17(reap, fp=f"circulo-preto-barriga-titjob-v17-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D18(reap, fp=f"circulo-preto-barriga-titjob-v18-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
furoU_nos = {"caixa": NOS_OK + ["Hair_001"], "separador": NOS_OK + ["hair-001"],
             "ponto": NOS_OK + ["hair.001"]}
for k, nos in furoU_nos.items():
    assert D17(reap, nos=nos) == "FILL10_FLAT05", (k, D17(reap, nos=nos))
    assert D18(reap, nos=nos).startswith("BLOQUEADO"), (k, D18(reap, nos=nos))
assert D17(base, fp="circulo-preto-barriga-titjob-v17-2026-12-14/sheets/folha_diag_sem_body010.png") == "NENHUMA_DOSE"
assert D18(base, fp="circulo-preto-barriga-titjob-v18-2026-12-14/sheets/folha_diag_sem_body010.png").startswith("BLOQUEADO")
# casos v17 preservados (folha v18)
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
    assert D18(m) == esp, (k, D18(m))
def _path(p): return dict(reap, guarda_evidencia=dict(EV_OK, glb_unico={"path": p, "sha256": CAND}))
front = {"max_local_0,30": D18(dict(reap, max_local_fill10_flat05=0.30)),
 "max_local_0,300001": D18(dict(reap, max_local_fill10_flat05=0.300001)),
 "peito_+0,5": D18(dict(reap, peito_disp_mm=0.5)),
 "peito_0,500001": D18(dict(reap, peito_disp_mm=0.500001)),
 "x_0,01363": D18(dict(reap, aplicacao=dict(AP_OK, centro=[X_MAX, 0.415, 0.093],
                                                    centro_remedido=[X_MAX, 0.415, 0.093]))),
 "x_0,013631": D18(dict(reap, aplicacao=dict(AP_OK, centro=[0.013631, 0.415, 0.093],
                                                     centro_remedido=[0.013631, 0.415, 0.093]))),
 "conferencia_2de2": D18(dict(reap, guarda_evidencia=dict(EV_OK, trio={
     k: dict(v, manifesto_conferencia="2/2") for k, v in _trio(99).items()}))),
 "hide_sufixo_blender_exato_ok": D18(
     dict(reap, hide_lista=["dress_001.001", "panties_001_2"]),
     nos=["body_010", "dress_001.001", "panties_001_2"]),
 "body_sufixo_ok": D18(reap, nos=["body_010.001", "dress_001", "panties_001", "eyes_001"]),
 "folha_v18_ok": D18(reap),
 "folha_v17_bloqueia": D18(reap, fp=FP17),
 "gramatica_spine_breast_ok": D18(reap, nos=NOS_OK + ["spine_001", "breast_l"]),
 "gramatica_eyeball_ok": D18(reap, nos=NOS_OK + ["eyeball_l", "eyelashes_001", "hair_mesh", "cheekbone_r"]),
 "path_subdir_ok": D18(_path("corpo-unificado-v99-2026-12-14/proj/sub.dir/unificado_v2.glb"))}
assert front == {"max_local_0,30": "FILL10_FLAT05", "max_local_0,300001": "REJEITAR_DOSE",
 "peito_+0,5": "FILL10_FLAT05", "peito_0,500001": "REJEITAR_DOSE",
 "x_0,01363": "FILL10_FLAT05", "x_0,013631": "BLOQUEADO_APLICACAO",
 "conferencia_2de2": "FILL10_FLAT05", "hide_sufixo_blender_exato_ok": "FILL10_FLAT05",
 "body_sufixo_ok": "FILL10_FLAT05",
 "folha_v18_ok": "FILL10_FLAT05", "folha_v17_bloqueia": "BLOQUEADO_IDENTIDADE",
 "gramatica_spine_breast_ok": "FILL10_FLAT05",
 "gramatica_eyeball_ok": "FILL10_FLAT05",
 "path_subdir_ok": "FILL10_FLAT05"}, front
# grade 768 valida = distribuicao v17; variantes ruins nunca terminais
cont = {}; cont_bad = {}; n = 0
FP18_DIAG = "circulo-preto-barriga-titjob-v18-2026-12-14/sheets/folha_diag_final.png"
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
                d = D18(m); n += 1; cont[d] = cont.get(d, 0) + 1
                if d in ("FILL10_FLAT05", "NENHUMA_DOSE"):
                    assert trio_f and fila and glb and hide
                ruins = [(m, NOS_OK + ["hair_hat"], FP18),
                         (m, NOS_OK + ["Hair_001"], FP18),
                         (m, NOS_OK, FP18_DIAG),
                         (_sem(m, "aplicacao"), NOS_OK, FP18)]
                for i, (bad, nos, fp) in enumerate(ruins):
                    db = D18(bad, nos=nos, fp=fp)
                    cont_bad[db] = cont_bad.get(db, 0) + 1
                    if i < 3:
                        assert db not in ("FILL10_FLAT05", "NENHUMA_DOSE", "REJEITAR_DOSE"), db
                    else:
                        assert db not in ("FILL10_FLAT05", "REJEITAR_DOSE"), db
assert n == 768 and cont == {"NENHUMA_DOSE": 12, "FILL10_FLAT05": 6, "REJEITAR_DOSE": 6,
 "BLOQUEADO_INCONSISTENTE": 384, "BLOQUEADO_GUARDA": 360}, cont
apl = {"exata": validar_aplicacao_v18(0.010, 0.5, rem, rem, [SX, SY], alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "sigma_none": validar_aplicacao_v18(0.010, 0.5, rem, rem, None, alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "sem_alvo": validar_aplicacao_v18(0.010, 0.5, rem, rem, [SX, SY])}
assert apl["exata"]["ok"] and not apl["sigma_none"]["ok"] and not apl["sem_alvo"]["ok"]
checks = {"casos": f"{len(casos)}/{len(casos)}", "fronteiras_inclusivas": front, "grade_exaustiva_n": n,
 "grade_distribuicao_v18": cont, "grade_variantes_ruins": cont_bad,
 "furoS_v17_decide_v18_bloqueia": furoS,
 "furoT_v17_decide_v18_bloqueia": list(furoT),
 "furoU_folha_v17_decide_v18_bloqueia": furoU_folha,
 "furoU_nos_v17_decide_v18_bloqueia": list(furoU_nos),
 "aplicacao_casos": {k: v["ok"] for k, v in apl.items()},
 "snippet_parse_defaults_zero": True, "guarda_offline": True,
 "v11_a_v17_funcoes_via_ast_hash_conferido": True}
out = {"snippet_sha256": sha, "centro": [0.0, 0.415, 0.093], "sigma": [SX, SY], "doses_nascem": [0.0, 0.0],
 "caixa_y": [0.330, 0.500], "x_max": X_MAX,
 "furos_v17": {"S_allowlist_prefixo_segundo_run": "runs[0] startswith haste + runs seguintes livres deixavam headband/necktie/wristwatch/eyeglasses/chestplate/armband e hair_hat/hair_veil/hand_glove/foot_sock/neck_choker/root_hat visiveis decidirem; v18 gramatica estrita haste exata + qualificadores fechados em todos os runs",
              "T_lista_sha_fora_distintos": "nos_lista_sha256 (v17) fora do conjunto distinto v13: folha/GLB/guarda/hash-trio igual ao sha da lista decidia; v18 lista sha distinta de glb/folha/guarda/snippet/folha_v2/trio",
              "U_folha_diag_referencia_fold": "folha_diag_sem_body010/folha_referencia_final/folha_v2_final em sheets/ e nos Hair_001+hair_001/hair-001+hair_001 decidiam; v18 folha exatamente v18 sem token diag/referencia/reference/v2 e nos sem duplicata sob fold caixa/separador"},
 "validar_aplicacao_v18": apl, "checks": checks,
 "preflight_base_final": "trio fechado RELATORIO/MANIFESTO/DONE hash integral+folha propria+manifesto conferivel+fila livre+GLB unico origem (sha declarado) -> guarda.json do snapshot com sha declarado + versoes_mais_novas -> reimport/mtime -> ler nomes reais dos nos do GLB unico (nos_glb_sha256 = sha do GLB lido; nos_lista_sha256 = sha canonico da lista extraida, distinto das demais identidades) -> hide so dress_001*+panties_001* canonicos == nos de roupa reais, todo no fora do hide na gramatica estrita nao-roupa (haste exata+qualificadores fechados; nome legitimo fora dela revisa a gramatica contra o observado, nunca afrouxando no escuro), exatamente um body_010* presente nunca oculto, nos sem duplicata por fold -> centro re-medido ancora triangulo+baricentricas -> variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil sem roupa V30 lado a lado mesma pose/enquadramento ou sem equivalente declarado, folha nova arquivada em circulo-...-v18/sheets/ sem token diag/referencia/v2 (folha_arquivo_sha256 = sha do arquivo) -> metricas schema exato + aplicacao(sigma+alvo, obrigatoria FILL/REJEITAR) -> decidir_v18(metricas, sha_glb, sha_folha, sha_guarda, versoes_mais_novas, nos_reais_glb, folha_path, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256) num passo so -> olhar folha -> Lucas/PC/S25",
 "veredito": "Offline: decidir_v18 fecha acessorio por prefixo/2o run, lista sha reusado como identidade e folha diag/referencia/v2 + duplicata por fold da v17 sem afrouxar; grade/casos/fronteiras v17 preservados; nenhuma dose/render/compilacao com guarda offline."}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/decisao_v18.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
shutil.copyfile(src, BASE / "out/navel_mask_uniforms.gdshaderinc")
contrato = f"""# Contrato v18 — circulo preto barriga titjob: gramatica estrita de nos + lista distinta + folha v18 sem diag/referencia (offline)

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

## decidir_v18 (scripts/decisao_v18.py, out/decisao_v18.json)
Furo S da v17: allowlist por prefixo do 1o run, runs seguintes livres —
headband/necktie/wristwatch/eyeglasses/chestplate/armband e hair_hat/
hair_veil/hand_glove/foot_sock/neck_choker/root_hat visiveis decidiam.
v18: gramatica estrita (haste anatomica exata, plural/lado/prefixo fechados;
runs seguintes haste exata ou qualificador fechado), resto bloqueia.
Furo T da v17: `nos_lista_sha256` fora do conjunto de hashes distintos —
folha/GLB/guarda/hash do trio igual ao sha da lista decidia. v18: lista sha
distinta de glb/folha/guarda/snippet/folha_v2/trio.
Furo U da v17: folha_diag_sem_body010/folha_referencia_final/folha_v2_final
e nos Hair_001+hair_001 decidiam. v18: folha exatamente v18 sem token
diag/referencia/reference/v2; nos sem duplicata sob fold caixa/separador.
Grade valida 768 = distribuicao v17 {cont}; fronteiras
max_local==0,30 / |peito|==0,5mm / |x|==0,01363 / conferencia 2/2 / hide
sufixo Blender exato / body sufixo / folha v18 / gramatica spine+breast+
eyeball inclusivas; casos 19/19.
Snippet `{sha[:8]}…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso condicoes finais com
hide/V30; fill10+flat0,5 recentrado seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha propria+manifesto conferivel+fila livre+GLB
unico origem (sha declarado); guarda.json do snapshot com sha declarado +
versoes_mais_novas; reimport/mtime; ler nomes reais dos nos do GLB unico
(nos_glb_sha256 = sha lido; nos_lista_sha256 = sha canonico da lista,
distinto das demais identidades); hide so `dress_001*`+`panties_001*`
canonicos == nos de roupa reais, todo no fora do hide na gramatica estrita,
exatamente um `body_010*` presente nunca oculto, sem duplicata por fold;
centro re-medido; variantes antes/fill10/fill10+flat0,5;
frontal/zoom/perfil; V30 lado a lado ou sem equivalente declarado; folha
nova em v18/sheets/ sem diag/referencia/v2 (folha_arquivo_sha256 = sha do
arquivo); metricas schema exato + aplicacao (sigma+alvo exato, obrigatoria
p/ FILL e REJEITAR); `decidir_v18()` num passo so; OLHAR folha; Lucas/PC/S25.
"""
(BASE / "out/contrato_v18.md").write_text(contrato)
print(json.dumps(checks)); print("furos S/T/U fechados:", furoS, list(furoT), furoU_folha, list(furoU_nos))
