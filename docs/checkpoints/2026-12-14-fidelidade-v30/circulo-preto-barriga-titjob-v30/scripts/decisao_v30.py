"""decidir_v30 (offline, sem Godot) — furos BC/BD/BE da v29, sem afrouxar.
Correcao Lucas 2026-12-14 17:22-17:26: render que nao mostra a parte nao
conta; vista de julgamento legivel e afastada, sem roupa de verdade (casaco
body_010 oculto na vista = excecao Lucas rotulada; hide normativo so
dress_001*+panties_001*, nunca body_010*), barriga frontal na titjob, V30
mesma pose ou sem equivalente declarado; zoom so complemento.
BC: vista contraria 3 (aerea/zenital/nadir/plongee/contraplongee/rasante/
escorco/enviesada/desalinhada/inclinada) com declaracao frontal decidia
na v29. v30 bloqueia.
BD: roupa/acessorio sinonimo 4 (camiseta/agasalho/capa/manta/cobertor/
lencol/toalha/fralda/ceroula/anagua/bustier/moleton) decidia na v29.
v30 bloqueia: sem roupa de verdade.
BE: ilegivel/oclusao sinonimo 4 (suja/empoeirada/tremida/sacudida/
ondulada/baixaqualidade/comprimida/artefato/ruido/chuvisco/fantasma)
decidia na v29. v30 bloqueia.
Camadas v11-v29 abaixo intactas (furos AZ/BA/BB da v28 etc, docstrings
historicas resumidas aqui; fontes v11-v18 via AST hash-conferido).
"""
import ast, copy, hashlib, itertools, json, math, re, shutil
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
guarda = json.loads((BASE / "out/guarda.json").read_text())
assert guarda["decisao"].startswith("OFFLINE"), "guarda liberou render: redesenhar plano p/ render, nao rodar offline"
dirs = {v: S / f"circulo-preto-barriga-titjob-v{v}-2026-12-14" for v in range(11, 19)}
src = S / "circulo-preto-barriga-titjob-v29-2026-12-14/out/navel_mask_uniforms.gdshaderinc"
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

# --- camada v20: furos Y/Z/AA da v19, sem afrouxar ---
FOLHA_PATH_RE20 = re.compile(
    r"circulo-preto-barriga-titjob-v20-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")
SINONIMOS20 = {"l": "left", "r": "right", "centre": "center", "middle": "center"}
def _fold20(n):
    s = _fold19(n)
    partes = s.split("_")
    out_p = []
    for p in partes:
        m = re.fullmatch(r"([a-z]+?)(\d*)", p)
        if m:
            alfa, num = m.group(1), m.group(2)
            alfa = SINONIMOS20.get(alfa, alfa)
            if alfa.endswith(("shes", "ches", "sses")) and len(alfa) > 4:
                alfa = alfa[:-2]
            elif alfa.endswith("s") and len(alfa) > 2:
                alfa = alfa[:-1]
            alfa = SINONIMOS20.get(alfa, alfa)
            p = alfa + num
        out_p.append(p)
    return "_".join(out_p)
def _no_gramatica20_ok(n):
    runs = [r for r in re.split(r"[^A-Za-z]+", n.lower()) if r]
    if not runs:
        return False
    if _haste_exata(runs[0]):
        resto = runs[1:]
    elif runs[0] in QUALIF19 and len(runs) > 1 and _haste_exata(runs[1]):
        resto = runs[2:]
    else:
        return False
    # furo Y: 2a haste (composto/parceiro/acessorio) fora; so qualif/mesh cabeca
    return all(r in QUALIF19 or (r == "mesh" and _mesh_ok(runs[0])) for r in resto)
def validar_aplicacao_v20(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v19(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)
def validar_v20(m, nos_reais_glb, folha_path):
    if not FOLHA_PATH_RE20.fullmatch(folha_path or ""):
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v20-2026-12-14/sheets/*.png; folha de frente anterior/futura nao decide dose nem dispensa"}
    base_folha = folha_path.rsplit("/", 1)[1][:-4].lower()
    compacto = re.sub(r"[^a-z0-9]+", "", base_folha)
    tokens = [t for t in re.split(r"[^a-z0-9]+", base_folha) if t]
    proibidas = ("debug", "dbg", "teste", "test", "tmp", "draft", "rascunho",
                 "old", "legacy", "backup", "copia", "copy", "nobody", "bodyoff",
                 "hide", "invisivel", "mock", "fake", "proto", "cheat")
    achadas = [p for p in proibidas if p in compacto]
    if achadas or any(re.fullmatch(r"prev\d*|prev(final|antes|depois|v\d+)", t) for t in tokens) \
            or "finalprev" in compacto or compacto.endswith("prev"):
        return {"ok": False, "motivo": f"folha {base_folha!r} com marcador debug/teste/old/prev/nobody/bodyoff/hide/mock/proto {achadas}; folha de teste/velha/sem-corpo nao e folha final da validacao sem roupa"}
    if not isinstance(nos_reais_glb, (list, tuple)) or not nos_reais_glb \
            or any(not isinstance(n, str) for n in nos_reais_glb):
        return {"ok": False, "motivo": f"nos_reais_glb {nos_reais_glb!r} invalida"}
    borda = [n for n in nos_reais_glb if n[:1] in "._-"]
    if borda:
        return {"ok": False, "motivo": f"nos comecando em separador {borda}; extracao nao-canonica nao prova lista real do GLB"}
    folds = [_fold20(n) for n in nos_reais_glb]
    if len(set(folds)) != len(folds):
        dup = sorted({f for f in folds if folds.count(f) > 1})
        return {"ok": False, "motivo": f"nos duplicados sob fold sinonimo/plural {dup}; extracao nao-canonica (breast_l/breast_left, hairs_001/hair_001, eye_r/eye_right) nao prova lista real do GLB"}
    hide = set(m.get("hide_lista") or []) if isinstance(m, dict) else set()
    for n in nos_reais_glb:
        if n in hide or BODY_RE.fullmatch(n):
            continue
        if not _no_gramatica20_ok(n):
            return {"ok": False, "motivo": f"no {n!r} fora do hide fora da gramatica v20 (composto 2a haste: hand_breast/finger_breast/arm_breast/eye_breast...); composto/parceiro/acessorio nao prova sem roupa nem estado, preflight confere nomes reais"}
    return {"ok": True, "motivo": "folha exatamente v20 sem debug/teste/old/prev/nobody/bodyoff/hide/mock/proto, nos sem duplicata sob fold sinonimo/plural nem borda inicial, gramatica v20 sem 2a haste"}
def decidir_v20(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path,
                nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    fp19 = folha_path.replace("-v20-2026-12-14/", "-v19-2026-12-14/", 1) \
        if isinstance(folha_path, str) else folha_path
    d19 = decidir_v19(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb,
                      fp19, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256)
    if d19["decisao"].startswith("BLOQUEADO"):
        return d19
    s = validar_v20(m, nos_reais_glb, folha_path)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d19["decisao"], "motivo": d19["motivo"] + "; v20: " + s["motivo"]}
FP20 = "circulo-preto-barriga-titjob-v20-2026-12-14/sheets/folha_final.png"
def D20(m, nos=NOS_OK, fp=FP20, cand=CAND, folha=FOLHA, guarda_sha=GUARDA_SHA, lista_sha=None):
    return decidir_v20(m, cand, folha, guarda_sha, VERSOES, nos, fp, cand, folha,
                       _nos_lista_sha(list(nos)) if lista_sha is None else lista_sha)["decisao"]


# --- camada v21: furos AB/AC/AD da v20, sem afrouxar ---
FOLHA_PATH_RE21 = re.compile(
    r"circulo-preto-barriga-titjob-v21-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")
EIXOS21 = [{"l","r","left","right"}, {"front","back"}, {"upper","lower"},
           {"inner","outer"}, {"center","centre","middle","side"}]
def _fold21(n):
    s = _fold20(n)
    partes = []
    for parte in s.split("_"):
        mi = re.fullmatch(r"(teeth|feet)(\d*)", parte)
        if mi:
            parte = ("tooth" if mi.group(1) == "teeth" else "foot") + mi.group(2)
        m = re.fullmatch(r"(breast|eye|hair|arm|hand|foot|ear|cheek|shoulder|thigh|hip)(l|r)(\d*)", parte)
        if m:
            partes += [m.group(1), "left" if m.group(2) == "l" else "right"]
            if m.group(3):
                partes[-1] += m.group(3)
        else:
            partes.append(parte)
    return "_".join(sorted(partes))
def _no_gramatica21_ok(n):
    if not _no_gramatica20_ok(n):
        return False
    runs = [r for r in re.split(r"[^A-Za-z]+", n.lower()) if r]
    quals = [r for r in runs if r in QUALIF19]
    if len(quals) != len(set(quals)):
        return False  # repetido: breast_l_l
    return all(sum(1 for q in quals if q in eixo) <= 1 for eixo in EIXOS21)
def validar_aplicacao_v21(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v20(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)
def validar_v21(m, nos_reais_glb, folha_path):
    if not FOLHA_PATH_RE21.fullmatch(folha_path or ""):
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v21-2026-12-14/sheets/*.png; folha de frente anterior/futura nao decide dose nem dispensa"}
    base_folha = folha_path.rsplit("/", 1)[1][:-4].lower()
    compacto = re.sub(r"[^a-z0-9]+", "", base_folha)
    proibidas = ("invisible","wip","scratch","temp","parcial","provisoria",
                 "provisorio","preview","sample","demo","ghost","exemplo",
                 "incompleta","incompleto","rascunho2","wip2")
    achadas = [p for p in proibidas if p in compacto]
    if achadas:
        return {"ok": False, "motivo": f"folha {base_folha!r} com marcador invisible/wip/scratch/temp/parcial/provisoria/preview/sample/demo/ghost {achadas}; folha parcial/provisoria/sem-corpo nao e folha final da validacao sem roupa"}
    if not isinstance(nos_reais_glb, (list, tuple)) or not nos_reais_glb \
            or any(not isinstance(n, str) for n in nos_reais_glb):
        return {"ok": False, "motivo": f"nos_reais_glb {nos_reais_glb!r} invalida"}
    folds = [_fold21(n) for n in nos_reais_glb]
    if len(set(folds)) != len(folds):
        dup = sorted({f for f in folds if folds.count(f) > 1})
        return {"ok": False, "motivo": f"nos duplicados sob fold plural-irregular/l-r-concatenado {dup}; extracao nao-canonica (tooth_001/teeth_001, breastl/breast_left) nao prova lista real do GLB"}
    hide = set(m.get("hide_lista") or []) if isinstance(m, dict) else set()
    for n in nos_reais_glb:
        if n in hide or BODY_RE.fullmatch(n):
            continue
        if not _no_gramatica21_ok(n):
            return {"ok": False, "motivo": f"no {n!r} fora do hide fora da gramatica v21 (lados contraditorios/repetidos: breast_l_r/breast_left_right/hair_front_back...); dois lados fundidos nao prova sem roupa nem estado, preflight confere nomes reais"}
    return {"ok": True, "motivo": "folha exatamente v21 sem invisible/wip/scratch/temp/parcial/provisoria/preview/sample/demo/ghost, nos sem duplicata sob fold plural-irregular/l-r-concatenado, gramatica v21 sem lados contraditorios/repetidos"}
def decidir_v21(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path,
                nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    fp20 = folha_path.replace("-v21-2026-12-14/", "-v20-2026-12-14/", 1) \
        if isinstance(folha_path, str) else folha_path
    d20 = decidir_v20(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb,
                      fp20, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256)
    if d20["decisao"].startswith("BLOQUEADO"):
        return d20
    s = validar_v21(m, nos_reais_glb, folha_path)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d20["decisao"], "motivo": d20["motivo"] + "; v21: " + s["motivo"]}
FP21 = "circulo-preto-barriga-titjob-v21-2026-12-14/sheets/folha_final.png"
def D21(m, nos=NOS_OK, fp=FP21, cand=CAND, folha=FOLHA, guarda_sha=GUARDA_SHA, lista_sha=None):
    return decidir_v21(m, cand, folha, guarda_sha, VERSOES, nos, fp, cand, folha,
                       _nos_lista_sha(list(nos)) if lista_sha is None else lista_sha)["decisao"]

# --- camada v22: furos AE/AF/AG da v21, sem afrouxar ---
FOLHA_PATH_RE22 = re.compile(
    r"circulo-preto-barriga-titjob-v22-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")
EIXOS22 = EIXOS21 + [{"base", "tip"}]
PREFIXOS22 = ("upper", "lower", "inner", "outer", "left", "right")
def _quals_embutidos22(run):
    qs = []
    for p in PREFIXOS22:
        if run.startswith(p) and _haste_exata(run[len(p):]):
            qs.append(p)
    if run[-1:] in ("l", "r") and run[:-1] in ns["HASTES"]:
        qs.append("left" if run[-1] == "l" else "right")
    return qs
def _no_gramatica22_ok(n):
    if not _no_gramatica21_ok(n):
        return False
    runs = [r for r in re.split(r"[^A-Za-z]+", n.lower()) if r]
    quals = [r for r in runs if r in QUALIF19]
    for r in runs:
        quals += _quals_embutidos22(r)
    quals = [{"l": "left", "r": "right"}.get(q, q) for q in quals]
    if len(quals) != len(set(quals)):
        return False  # repetido embutido/token: left_leftbreast, breastl_left
    return all(sum(1 for q in quals if q in eixo) <= 1 for eixo in EIXOS22)
def _fold22(n):
    s = n.lower().strip()
    s = re.sub(r"[\(\[\{]\d+[\)\]\}]$", "", s)      # hair_001(1)
    s = re.sub(r"\.\d+$", "", s)                       # sufixo Blender .NNN
    m = re.search(r"([._-])(\d+)\1(\d+)$", s)          # hair_001_001
    while m and int(m.group(2)) == int(m.group(3)):
        s = s[:m.start()] + m.group(1) + m.group(2)
        m = re.search(r"([._-])(\d+)\1(\d+)$", s)
    s = re.sub(r"[^a-z0-9]+", "_", s)                    # separador qualquer
    return _fold21(s)
def validar_aplicacao_v22(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v21(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)
def validar_v22(m, nos_reais_glb, folha_path):
    if not FOLHA_PATH_RE22.fullmatch(folha_path or ""):
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v22-2026-12-14/sheets/*.png; folha de frente anterior/futura nao decide dose nem dispensa"}
    base_folha = folha_path.rsplit("/", 1)[1][:-4].lower()
    compacto = re.sub(r"[^a-z0-9]+", "", base_folha)
    proibidas = ("vestida", "vestido", "comroupa", "dressed", "clothed",
                 "isolada", "isolado", "isolated", "semv30", "nov30",
                 "censurada", "censurado", "censored", "borrada", "borrado",
                 "blurred", "pixelada", "pixelado")
    achadas = [p for p in proibidas if p in compacto]
    if achadas:
        return {"ok": False, "motivo": f"folha {base_folha!r} com marcador vestida/comroupa/isolada/semv30/censurada/borrada {achadas}; folha com roupa ou print isolado sem V30 nao e folha final da validacao sem roupa lado a lado"}
    if not isinstance(nos_reais_glb, (list, tuple)) or not nos_reais_glb \
            or any(not isinstance(n, str) for n in nos_reais_glb):
        return {"ok": False, "motivo": f"nos_reais_glb {nos_reais_glb!r} invalida"}
    folds = [_fold22(n) for n in nos_reais_glb]
    if len(set(folds)) != len(folds):
        dup = sorted({f for f in folds if folds.count(f) > 1})
        return {"ok": False, "motivo": f"nos duplicados sob fold separador-nao-canonico/sufixo-Blender {dup}; extracao nao-canonica (hair_001.001/hair_001, breast_l.001/breast_l) nao prova lista real do GLB"}
    hide = set(m.get("hide_lista") or []) if isinstance(m, dict) else set()
    for n in nos_reais_glb:
        if n in hide or BODY_RE.fullmatch(n):
            continue
        if not _no_gramatica22_ok(n):
            return {"ok": False, "motivo": f"no {n!r} fora do hide fora da gramatica v22 (qualificador embutido contraditorio/repetido ou base/tip: breastl_r/breastl_left/breast_base_tip...); dois lados fundidos nao prova sem roupa nem estado, preflight confere nomes reais"}
    return {"ok": True, "motivo": "folha exatamente v22 sem vestida/comroupa/isolada/semv30/censurada/borrada, nos sem duplicata sob fold separador-nao-canonico/sufixo-Blender, gramatica v22 sem qualificador embutido contraditorio nem base/tip"}
def decidir_v22(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path,
                nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    fp21 = folha_path.replace("-v22-2026-12-14/", "-v21-2026-12-14/", 1) \
        if isinstance(folha_path, str) else folha_path
    d21 = decidir_v21(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb,
                      fp21, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256)
    if d21["decisao"].startswith("BLOQUEADO"):
        return d21
    s = validar_v22(m, nos_reais_glb, folha_path)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d21["decisao"], "motivo": d21["motivo"] + "; v22: " + s["motivo"]}
FP22 = "circulo-preto-barriga-titjob-v22-2026-12-14/sheets/folha_final.png"
def D22(m, nos=NOS_OK, fp=FP22, cand=CAND, folha=FOLHA, guarda_sha=GUARDA_SHA, lista_sha=None):
    return decidir_v22(m, cand, folha, guarda_sha, VERSOES, nos, fp, cand, folha,
                       _nos_lista_sha(list(nos)) if lista_sha is None else lista_sha)["decisao"]


# --- camada v23: furos AH/AI/AJ da v22, sem afrouxar ---
FOLHA_PATH_RE23 = re.compile(
    r"circulo-preto-barriga-titjob-v23-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")
def _no_gramatica23_ok(n):
    if not _no_gramatica22_ok(n):
        return False
    runs = [r for r in re.split(r"[^A-Za-z]+", n.lower()) if r]
    quals = [r for r in runs if r in QUALIF19]
    for r in runs:
        quals += _quals_embutidos22(r)
    quals = [{"l": "left", "r": "right"}.get(q, q) for q in quals]
    centro = bool(set(quals) & {"center", "centre", "middle"})
    lado = bool(set(quals) & {"left", "right"})
    if centro and lado:
        return False  # breast_center_r: centro fundido com lado
    if "mirror" in quals and (lado or centro or "side" in quals):
        return False  # breast_mirror_l: espelho com lado/centro explicito
    return True
def _dup_sufixo_numerico23(nos):
    dups = []
    for i, n in enumerate(nos):
        base = n.lower().strip()
        while True:
            m = re.search(r"[^a-z0-9]+\d+$", base)
            if not m:
                break
            base = base[:m.start()]
            if base and any(j != i and _fold22(o) == _fold22(base)
                            for j, o in enumerate(nos)):
                dups.append(n)
                break
    return sorted(set(dups))
def validar_aplicacao_v23(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v22(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)
def validar_v23(m, nos_reais_glb, folha_path):
    if not FOLHA_PATH_RE23.fullmatch(folha_path or ""):
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v23-2026-12-14/sheets/*.png; folha de frente anterior/futura nao decide dose nem dispensa"}
    base_folha = folha_path.rsplit("/", 1)[1][:-4].lower()
    compacto = re.sub(r"[^a-z0-9]+", "", base_folha)
    proibidas = ("tapada", "tapado", "escondida", "escondido", "sozinha",
                 "sozinho", "single", "crop", "recorte", "recortada",
                 "recortado", "montagem", "colagem", "editada", "editado",
                 "filtrada", "filtrado", "thumbnail", "thumb")
    achadas = [p for p in proibidas if p in compacto]
    if re.search(r"(?<!des)coberta|(?<!des)coberto|(?<!sem)roupa", compacto):
        achadas.append("coberta/roupa")
    if achadas:
        return {"ok": False, "motivo": f"folha {base_folha!r} com marcador tapada/escondida/coberta/roupa/sozinha/single/crop/recorte/montagem/colagem/editada/filtrada/thumbnail {achadas}; folha com corpo tapado, print sozinho/recortado ou montagem editada nao e folha final da validacao sem roupa lado a lado"}
    if not isinstance(nos_reais_glb, (list, tuple)) or not nos_reais_glb \
            or any(not isinstance(n, str) for n in nos_reais_glb):
        return {"ok": False, "motivo": f"nos_reais_glb {nos_reais_glb!r} invalida"}
    dups = _dup_sufixo_numerico23(nos_reais_glb)
    if dups:
        return {"ok": False, "motivo": f"nos duplicados por sufixo numerico sobre base presente {dups}; extracao nao-canonica (breast_l/breast_l_001, hair/hair_001) nao prova lista real do GLB"}
    hide = set(m.get("hide_lista") or []) if isinstance(m, dict) else set()
    for n in nos_reais_glb:
        if n in hide or BODY_RE.fullmatch(n):
            continue
        if not _no_gramatica23_ok(n):
            return {"ok": False, "motivo": f"no {n!r} fora do hide fora da gramatica v23 (centro/mirror x lado: breast_center_r/breast_mirror_l/hair_middle_left...); centro/espelho fundido com lado nao prova sem roupa nem estado, preflight confere nomes reais"}
    return {"ok": True, "motivo": "folha exatamente v23 sem tapada/escondida/coberta/roupa/sozinha/single/crop/recorte/montagem/colagem/editada/filtrada/thumbnail, nos sem duplicata por sufixo numerico sobre base presente, gramatica v23 sem centro/mirror x lado"}
def decidir_v23(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path,
                nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    fp22 = folha_path.replace("-v23-2026-12-14/", "-v22-2026-12-14/", 1) \
        if isinstance(folha_path, str) else folha_path
    d22 = decidir_v22(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb,
                      fp22, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256)
    if d22["decisao"].startswith("BLOQUEADO"):
        return d22
    s = validar_v23(m, nos_reais_glb, folha_path)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d22["decisao"], "motivo": d22["motivo"] + "; v23: " + s["motivo"]}
FP23 = "circulo-preto-barriga-titjob-v23-2026-12-14/sheets/folha_final.png"
def D23(m, nos=NOS_OK, fp=FP23, cand=CAND, folha=FOLHA, guarda_sha=GUARDA_SHA, lista_sha=None):
    return decidir_v23(m, cand, folha, guarda_sha, VERSOES, nos, fp, cand, folha,
                       _nos_lista_sha(list(nos)) if lista_sha is None else lista_sha)["decisao"]



# --- camada v24: furos AK/AL/AM da v23, sem afrouxar ---
FOLHA_PATH_RE24 = re.compile(
    r"circulo-preto-barriga-titjob-v24-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")
def _no_gramatica24_ok(n):
    if not _no_gramatica23_ok(n):
        return False
    runs = [r for r in re.split(r"[^A-Za-z]+", n.lower()) if r]
    quals = [r for r in runs if r in QUALIF19]
    for r in runs:
        quals += _quals_embutidos22(r)
    quals = [{"l": "left", "r": "right"}.get(q, q) for q in quals]
    if "mirror" in quals and len(set(quals)) > 1:
        return False  # breast_mirror_front: espelho fundido com posicao
    if set(quals) & {"center", "centre", "middle"} and set(quals) & {"inner", "outer"}:
        return False  # breast_center_inner: centro fundido com interno/externo
    return True
def _dup_digito_concat24(nos):
    dups = []
    for i, n in enumerate(nos):
        m = re.search(r"^(.*[a-z])(\d+)$", n.lower().strip())
        if not m:
            continue
        base = m.group(1)
        if any(j != i and _fold22(o) == _fold22(base) for j, o in enumerate(nos)):
            dups.append(n)
    return sorted(set(dups))
def validar_aplicacao_v24(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v23(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)
def validar_v24(m, nos_reais_glb, folha_path):
    if not FOLHA_PATH_RE24.fullmatch(folha_path or ""):
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v24-2026-12-14/sheets/*.png; folha de frente anterior/futura nao decide dose nem dispensa"}
    base_folha = folha_path.rsplit("/", 1)[1][:-4].lower()
    compacto = re.sub(r"[^a-z0-9]+", "", base_folha)
    proibidas = ("blur", "desfocada", "desfocado", "lowres", "miniatura",
                 "ampliada", "ampliado", "closeup", "metade")
    achadas = [p for p in proibidas if p in compacto]
    if achadas:
        return {"ok": False, "motivo": f"folha {base_folha!r} com marcador blur/desfocada/lowres/miniatura/ampliada/closeup/metade {achadas}; folha borrada/baixa-resolucao/miniatura ou so ampliada/metade nao e folha final da validacao sem roupa lado a lado"}
    if not isinstance(nos_reais_glb, (list, tuple)) or not nos_reais_glb \
            or any(not isinstance(n, str) for n in nos_reais_glb):
        return {"ok": False, "motivo": f"nos_reais_glb {nos_reais_glb!r} invalida"}
    dups = _dup_digito_concat24(nos_reais_glb)
    if dups:
        return {"ok": False, "motivo": f"nos duplicados por digito concatenado sobre base presente {dups}; extracao nao-canonica (breast_l/breast_l2, eye/eye2) nao prova lista real do GLB"}
    hide = set(m.get("hide_lista") or []) if isinstance(m, dict) else set()
    for n in nos_reais_glb:
        if n in hide or BODY_RE.fullmatch(n):
            continue
        if not _no_gramatica24_ok(n):
            return {"ok": False, "motivo": f"no {n!r} fora do hide fora da gramatica v24 (mirror x posicao/centro x inner-outer: breast_mirror_front/breast_center_inner...); espelho/centro fundido com posicao nao prova sem roupa nem estado, preflight confere nomes reais"}
    return {"ok": True, "motivo": "folha exatamente v24 sem blur/desfocada/lowres/miniatura/ampliada/closeup/metade, nos sem duplicata por digito concatenado sobre base presente, gramatica v24 sem mirror x posicao nem centro x inner/outer"}
def decidir_v24(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path,
                nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    fp23 = folha_path.replace("-v24-2026-12-14/", "-v23-2026-12-14/", 1) \
        if isinstance(folha_path, str) else folha_path
    d23 = decidir_v23(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb,
                      fp23, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256)
    if d23["decisao"].startswith("BLOQUEADO"):
        return d23
    s = validar_v24(m, nos_reais_glb, folha_path)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d23["decisao"], "motivo": d23["motivo"] + "; v24: " + s["motivo"]}
FP24 = "circulo-preto-barriga-titjob-v24-2026-12-14/sheets/folha_final.png"
def D24(m, nos=NOS_OK, fp=FP24, cand=CAND, folha=FOLHA, guarda_sha=GUARDA_SHA, lista_sha=None):
    return decidir_v24(m, cand, folha, guarda_sha, VERSOES, nos, fp, cand, folha,
                       _nos_lista_sha(list(nos)) if lista_sha is None else lista_sha)["decisao"]

# --- camada v25: furos AN/AO/AP da v24, sem afrouxar ---
FOLHA_PATH_RE25 = re.compile(
    r"circulo-preto-barriga-titjob-v25-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")
def _no_gramatica25_ok(n):
    if not _no_gramatica24_ok(n):
        return False
    runs = [r for r in re.split(r"[^A-Za-z]+", n.lower()) if r]
    quals = [r for r in runs if r in QUALIF19]
    for r in runs:
        quals += _quals_embutidos22(r)
    quals = [{"l": "left", "r": "right"}.get(q, q) for q in quals]
    if "side" in quals and (set(quals) & {"left", "right", "inner", "outer"}):
        return False  # breast_side_l: lateral fundido com lado/interno-externo
    return True
def _dup_digito_meio25(nos):
    dups = []
    for i, n in enumerate(nos):
        s = n.lower().strip()
        variantes = set()
        v = re.sub(r"(?<=[a-z])\d+(?=[a-z_])", "", s)  # breast2_l -> breast_l
        if v != s:
            variantes.add(v)
        for m in re.finditer(r"[^a-z0-9]+\d+(?=[^a-z0-9]+[a-z0-9])", s):
            variantes.add(s[:m.start()] + s[m.end():])  # hair_002_001 -> hair_001 (grupo do meio removido)
        for m in re.finditer(r"([^a-z0-9]+\d+)+$", s):
            grupos = re.findall(r"[^a-z0-9]+\d+", m.group(0))
            if len(grupos) >= 2:
                variantes.add(s[:m.start()] + "".join(grupos[:-1]))  # hair_001_002 -> hair_001 (defesa, AJ ja bloqueia)
        if any(j != i and _fold22(o) == _fold22(v) for v in variantes
               for j, o in enumerate(nos)):
            dups.append(n)
    return sorted(set(dups))
def validar_aplicacao_v25(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v24(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)
def validar_v25(m, nos_reais_glb, folha_path):
    if not FOLHA_PATH_RE25.fullmatch(folha_path or ""):
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v25-2026-12-14/sheets/*.png; folha de frente anterior/futura nao decide dose nem dispensa"}
    base_folha = folha_path.rsplit("/", 1)[1][:-4].lower()
    compacto = re.sub(r"[^a-z0-9]+", "", base_folha)
    proibidas = ("zoom", "espelhada", "espelhado", "invertida", "invertido",
                 "girada", "girado", "rotacionada", "rotacionado", "flipped",
                 "mirrored", "detalhe", "detail", "macro", "reduzida",
                 "reduzido", "pequena", "pequeno", "esticada", "esticado",
                 "deformada", "deformado", "achatada", "achatado")
    achadas = [p for p in proibidas if p in compacto]
    if achadas:
        return {"ok": False, "motivo": f"folha {base_folha!r} com marcador zoom/espelhada/invertida/girada/detalhe/macro/reduzida/pequena/esticada/deformada {achadas}; folha so de zoom/detalhe, espelhada/invertida/girada ou reduzida/deformada nao e folha final da validacao sem roupa lado a lado"}
    if not isinstance(nos_reais_glb, (list, tuple)) or not nos_reais_glb \
            or any(not isinstance(n, str) for n in nos_reais_glb):
        return {"ok": False, "motivo": f"nos_reais_glb {nos_reais_glb!r} invalida"}
    dups = _dup_digito_meio25(nos_reais_glb)
    if dups:
        return {"ok": False, "motivo": f"nos duplicados por digito/grupo numerico embutido no meio {dups}; extracao nao-canonica (breast_l/breast2_l, hair_001/hair_002_001) nao prova lista real do GLB"}
    hide = set(m.get("hide_lista") or []) if isinstance(m, dict) else set()
    for n in nos_reais_glb:
        if n in hide or BODY_RE.fullmatch(n):
            continue
        if not _no_gramatica25_ok(n):
            return {"ok": False, "motivo": f"no {n!r} fora do hide fora da gramatica v25 (side x lado/inner-outer: breast_side_l/breast_side_inner...); lateral fundido com lado nao prova sem roupa nem estado, preflight confere nomes reais"}
    return {"ok": True, "motivo": "folha exatamente v25 sem zoom/espelhada/invertida/girada/detalhe/macro/reduzida/pequena/esticada/deformada, nos sem duplicata por digito/grupo numerico no meio, gramatica v25 sem side x lado/inner-outer"}
def decidir_v25(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path,
                nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    fp24 = folha_path.replace("-v25-2026-12-14/", "-v24-2026-12-14/", 1) \
        if isinstance(folha_path, str) else folha_path
    d24 = decidir_v24(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb,
                      fp24, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256)
    if d24["decisao"].startswith("BLOQUEADO"):
        return d24
    s = validar_v25(m, nos_reais_glb, folha_path)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d24["decisao"], "motivo": d24["motivo"] + "; v25: " + s["motivo"]}
FP25 = "circulo-preto-barriga-titjob-v25-2026-12-14/sheets/folha_final.png"
def D25(m, nos=NOS_OK, fp=FP25, cand=CAND, folha=FOLHA, guarda_sha=GUARDA_SHA, lista_sha=None):
    return decidir_v25(m, cand, folha, guarda_sha, VERSOES, nos, fp, cand, folha,
                       _nos_lista_sha(list(nos)) if lista_sha is None else lista_sha)["decisao"]


# --- camada v26: furos AQ/AR/AS da v25 (correcao Lucas 17:25), sem afrouxar ---
FOLHA_PATH_RE26 = re.compile(
    r"circulo-preto-barriga-titjob-v26-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")
def validar_aplicacao_v26(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v25(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)
def validar_v26(m, nos_reais_glb, folha_path):
    if not FOLHA_PATH_RE26.fullmatch(folha_path or ""):
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v26-2026-12-14/sheets/*.png; folha de frente anterior/futura nao decide dose nem dispensa"}
    base_folha = folha_path.rsplit("/", 1)[1][:-4].lower()
    compacto = re.sub(r"[^a-z0-9]+", "", base_folha)
    exigidos = ("frontal", "afastada", "barriga", "titjob", "semcasaco")
    faltam = [p for p in exigidos if p not in compacto]
    if faltam:
        return {"ok": False, "motivo": f"folha {base_folha!r} sem declarar vista de julgamento {faltam}; folha final tem de declarar barriga frontal afastada legivel na titjob sem casaco cobrindo (Lucas 17:25, zoom so complemento, render que nao mostra a parte nao conta)"}
    resto = compacto.replace("semcasaco", "")
    contrad = [p for p in ("casaco", "vestido", "jaqueta", "perto", "proxima", "proximo", "encostada", "encostado") if p in resto]
    if contrad:
        return {"ok": False, "motivo": f"folha {base_folha!r} contraditoria {contrad}; casaco/jaqueta cobrindo ou camera perto/proxima nao e vista de julgamento sem roupa afastada"}
    if "v30" not in compacto and "semequivalente" not in compacto:
        return {"ok": False, "motivo": f"folha {base_folha!r} sem declarar v30 nem semequivalente; V30 mesma pose lado a lado ou sem equivalente direto declarado e obrigatorio"}
    return {"ok": True, "motivo": "folha exatamente v26 declarando barriga frontal afastada titjob semcasaco, sem casaco/jaqueta/perto contraditorio, com v30 ou semequivalente declarado"}
def decidir_v26(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path,
                nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    fp25 = folha_path.replace("-v26-2026-12-14/", "-v25-2026-12-14/", 1) \
        if isinstance(folha_path, str) else folha_path
    d25 = decidir_v25(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb,
                      fp25, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256)
    if d25["decisao"].startswith("BLOQUEADO"):
        return d25
    s = validar_v26(m, nos_reais_glb, folha_path)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d25["decisao"], "motivo": d25["motivo"] + "; v26: " + s["motivo"]}
FP26 = "circulo-preto-barriga-titjob-v26-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_final.png"
def D26(m, nos=NOS_OK, fp=FP26, cand=CAND, folha=FOLHA, guarda_sha=GUARDA_SHA, lista_sha=None):
    return decidir_v26(m, cand, folha, guarda_sha, VERSOES, nos, fp, cand, folha,
                       _nos_lista_sha(list(nos)) if lista_sha is None else lista_sha)["decisao"]


# --- camada v27: furos AT/AU/AV da v26 (correcao Lucas 17:25), sem afrouxar ---
FOLHA_PATH_RE27 = re.compile(
    r"circulo-preto-barriga-titjob-v27-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")
def validar_aplicacao_v27(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v26(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)
def validar_v27(m, nos_reais_glb, folha_path):
    if not FOLHA_PATH_RE27.fullmatch(folha_path or ""):
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v27-2026-12-14/sheets/*.png; folha de frente anterior/futura nao decide dose nem dispensa"}
    base_folha = folha_path.rsplit("/", 1)[1][:-4].lower()
    compacto = re.sub(r"[^a-z0-9]+", "", base_folha)
    neg = re.findall(r"(?:sem|nao)(?:frontal|afastada|barriga|titjob)|(?:frontal|afastada|barriga|titjob)(?:ausente|nao)|naov30|v30(?:nao|ausente)|ausentev30|naosemequivalente|semequivalentenao", compacto)
    if neg:
        return {"ok": False, "motivo": f"folha {base_folha!r} com declaracao negada {neg}; token exigido negado (semfrontal/naov30) nao declara vista de julgamento nem V30"}
    roupa = [p for p in ("saia", "calcinha", "sutia", "manga", "dress", "panties", "blazer", "sobretudo", "capuz", "casaca", "jaquetinha", "colete", "moletom", "pijama", "camisola", "lingerie", "biquini", "shorts", "blusa", "camisa", "regata", "calca") if p in compacto]
    if roupa:
        return {"ok": False, "motivo": f"folha {base_folha!r} com roupa sinonima {roupa}; sem roupa de verdade (casaco oculto excecao Lucas rotulada) nao admite saia/calcinha/manga/dress/panties nem sinonimo"}
    ileg = [p for p in ("close", "colada", "colado", "junto", "grudada", "grudado", "ilegivel", "escura", "escuro", "sombra", "apagada", "apagado", "semluz", "minuscula", "minusculo", "afastadademais", "muitolonge", "longedemais", "distantedemais") if p in compacto]
    if ileg:
        return {"ok": False, "motivo": f"folha {base_folha!r} ilegivel/perto/longe-demais {ileg}; vista de julgamento legivel afastada nao e close/colada, escura/ilegivel nem afastada demais"}
    return {"ok": True, "motivo": "folha exatamente v27 declarando vista sem negacao, sem roupa sinonima, sem close/colada/ilegivel/escura/afastadademais"}
def decidir_v27(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path,
                nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    fp26 = folha_path.replace("-v27-2026-12-14/", "-v26-2026-12-14/", 1) \
        if isinstance(folha_path, str) else folha_path
    d26 = decidir_v26(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb,
                      fp26, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256)
    if d26["decisao"].startswith("BLOQUEADO"):
        return d26
    s = validar_v27(m, nos_reais_glb, folha_path)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d26["decisao"], "motivo": d26["motivo"] + "; v27: " + s["motivo"]}
FP27 = "circulo-preto-barriga-titjob-v27-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_final.png"
def D27(m, nos=NOS_OK, fp=FP27, cand=CAND, folha=FOLHA, guarda_sha=GUARDA_SHA, lista_sha=None):
    return decidir_v27(m, cand, folha, guarda_sha, VERSOES, nos, fp, cand, folha,
                       _nos_lista_sha(list(nos)) if lista_sha is None else lista_sha)["decisao"]

# --- camada v28: furos AW/AX/AY da v27 (Lucas 17:22-17:26), sem afrouxar ---
FOLHA_PATH_RE28 = re.compile(
    r"circulo-preto-barriga-titjob-v28-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")
def validar_aplicacao_v28(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v27(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)
def validar_v28(m, nos_reais_glb, folha_path):
    if not FOLHA_PATH_RE28.fullmatch(folha_path or ""):
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v28-2026-12-14/sheets/*.png; folha de frente anterior/futura nao decide dose nem dispensa"}
    base_folha = folha_path.rsplit("/", 1)[1][:-4].lower()
    compacto = re.sub(r"[^a-z0-9]+", "", base_folha)
    contraria = [p for p in ("costas", "traseira", "traseiro", "lateral", "perfil", "diagonal", "tresquartos", "angulada", "angulado", "virada", "virado", "decostas", "delado") if p in compacto]
    if contraria:
        return {"ok": False, "motivo": f"folha {base_folha!r} com vista contraria {contraria}; barriga frontal afastada legivel na titjob nao e costas/traseira/lateral/perfil (render que nao mostra a parte nao conta, Lucas 17:22-17:26)"}
    roupa2 = [p for p in ("macacao", "onesie", "top", "traje", "fantasia", "gorro", "luva", "meia", "cinto", "manto", "tunica", "quimono", "collant", "legging", "bermuda", "avental", "jaleco", "terno", "uniforme", "cachecol", "poncho", "sunga", "maio", "chapeu", "bota", "sapato") if p in compacto]
    if roupa2:
        return {"ok": False, "motivo": f"folha {base_folha!r} com roupa/acessorio sinonimo {roupa2}; sem roupa de verdade (casaco body_010 oculto so excecao Lucas rotulada) nao admite macacao/onesie/top/traje nem sinonimo"}
    ileg2 = [p for p in ("turva", "turvo", "embacada", "embacado", "pixelada", "pixelado", "granulada", "cortada", "cortado", "truncada", "truncado", "sombreada", "contraluz", "estourada", "opaca", "opaco", "longe", "distante", "remota", "remoto") if p in compacto]
    if ileg2:
        return {"ok": False, "motivo": f"folha {base_folha!r} ilegivel/ocluida/longe {ileg2}; vista de julgamento legivel afastada mostrando a parte nao e turva/embacada/cortada nem longe/distante a ponto de nao ler"}
    return {"ok": True, "motivo": "folha exatamente v28 declarando vista sem vista contraria, sem roupa sinonima 2, sem turva/embacada/cortada/longe/distante"}
def decidir_v28(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path,
                nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    fp27 = folha_path.replace("-v28-2026-12-14/", "-v27-2026-12-14/", 1) \
        if isinstance(folha_path, str) else folha_path
    d27 = decidir_v27(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb,
                      fp27, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256)
    if d27["decisao"].startswith("BLOQUEADO"):
        return d27
    s = validar_v28(m, nos_reais_glb, folha_path)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d27["decisao"], "motivo": d27["motivo"] + "; v28: " + s["motivo"]}
FP28 = "circulo-preto-barriga-titjob-v28-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_final.png"
def D28(m, nos=NOS_OK, fp=FP28, cand=CAND, folha=FOLHA, guarda_sha=GUARDA_SHA, lista_sha=None):
    return decidir_v28(m, cand, folha, guarda_sha, VERSOES, nos, fp, cand, folha,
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

# furo Y: no composto 2a haste (parceiro/acessorio/estado squeeze disfarcado)
furoY = ["hand_breast", "finger_breast", "arm_breast", "eye_breast",
         "head_breast", "thigh_breast", "foot_chest", "hand_hip",
         "hair_breast", "neck_chest", "hand_neck", "finger_hip"]
for nome in furoY:
    nos = NOS_OK + [nome]
    assert D19(reap, nos=nos) == "FILL10_FLAT05", (nome, D19(reap, nos=nos))
    assert D20(reap, nos=nos).startswith("BLOQUEADO"), (nome, D20(reap, nos=nos))
assert D19(base, nos=NOS_OK + ["hand_breast"]) == "NENHUMA_DOSE"
assert D20(base, nos=NOS_OK + ["hand_breast"]).startswith("BLOQUEADO")
# furo Z: folha debug/teste/old/prev/nobody/bodyoff/hide/mock/proto
furoZ = ["folha_debug_final", "folha_dbg_final", "folha_teste_final",
         "folha_test_final", "folha_tmp_final", "folha_draft_final",
         "folha_rascunho_final", "folha_old_final", "folha_legacy_final",
         "folha_backup_final", "folha_copia_final", "folha_copy_final",
         "folha_prev_final", "folha_nobody_final", "folha_bodyoff_final",
         "folha_hide_final", "folha_invisivel_final", "folha_mock_final",
         "folha_fake_final", "folha_proto_final"]
for nome in furoZ:
    assert D19(reap, fp=f"circulo-preto-barriga-titjob-v19-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D20(reap, fp=f"circulo-preto-barriga-titjob-v20-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D19(base, fp="circulo-preto-barriga-titjob-v19-2026-12-14/sheets/folha_nobody_final.png") == "NENHUMA_DOSE"
assert D20(base, fp="circulo-preto-barriga-titjob-v20-2026-12-14/sheets/folha_nobody_final.png").startswith("BLOQUEADO")
# furo AA: duplicata sinonimo/plural + borda inicial
furoAA = {"l_left": NOS_OK + ["breast_l", "breast_left"],
          "r_right": NOS_OK + ["eye_r", "eye_right"],
          "plural_hairs": NOS_OK + ["hairs_001"],
          "plural_eyes": NOS_OK + ["eyes_001", "eye_001"],
          "centre_center": NOS_OK + ["hair_center", "hair_centre"]}
# (_hair_002 ja bloqueava na v19 — fora da prova, defesa mantida na v20)
for k, nos in furoAA.items():
    assert D19(reap, nos=nos) == "FILL10_FLAT05", (k, D19(reap, nos=nos))
    assert D20(reap, nos=nos).startswith("BLOQUEADO"), (k, D20(reap, nos=nos))
assert D19(base, nos=NOS_OK + ["breast_l", "breast_left"]) == "NENHUMA_DOSE"
assert D20(base, nos=NOS_OK + ["breast_l", "breast_left"]).startswith("BLOQUEADO")

# furo AB: lados contraditorios/repetidos (dois lados fundidos)
furoAB = ["breast_l_r", "breast_left_right", "eye_l_r", "hair_front_back",
          "breast_upper_lower", "breast_inner_outer", "breast_l_l",
          "hair_front_front", "breast_center_middle", "breast_center_side"]
for nome in furoAB:
    nos = NOS_OK + [nome]
    assert D20(reap, nos=nos) == "FILL10_FLAT05", (nome, D20(reap, nos=nos))
    assert D21(reap, nos=nos).startswith("BLOQUEADO"), (nome, D21(reap, nos=nos))
assert D20(base, nos=NOS_OK + ["breast_l_r"]) == "NENHUMA_DOSE"
assert D21(base, nos=NOS_OK + ["breast_l_r"]).startswith("BLOQUEADO")
# furo AC: folha invisible/wip/scratch/temp/parcial/provisoria/preview/sample/demo/ghost
furoAC = ["folha_invisible_final", "folha_wip_final", "folha_scratch_final",
          "folha_temp_final", "folha_parcial_final", "folha_provisoria_final",
          "folha_preview_final", "folha_sample_final", "folha_demo_final",
          "folha_ghost_final", "folha_exemplo_final", "folha_incompleta_final"]
for nome in furoAC:
    assert D20(reap, fp=f"circulo-preto-barriga-titjob-v20-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D21(reap, fp=f"circulo-preto-barriga-titjob-v21-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D20(base, fp="circulo-preto-barriga-titjob-v20-2026-12-14/sheets/folha_wip_final.png") == "NENHUMA_DOSE"
assert D21(base, fp="circulo-preto-barriga-titjob-v21-2026-12-14/sheets/folha_wip_final.png").startswith("BLOQUEADO")
# furo AD: duplicata plural irregular / l-r concatenado
furoAD = {"plural_irregular_teeth": NOS_OK + ["tooth_001", "teeth_001"],
          "l_concatenado_breastl": NOS_OK + ["breastl", "breast_left"],
          "r_concatenado_eyer": NOS_OK + ["eyer", "eye_right"],
          "l_concatenado_hairl": NOS_OK + ["hairl_001", "hair_left_001"]}
for k, nos in furoAD.items():
    assert D20(reap, nos=nos) == "FILL10_FLAT05", (k, D20(reap, nos=nos))
    assert D21(reap, nos=nos).startswith("BLOQUEADO"), (k, D21(reap, nos=nos))
assert D20(base, nos=NOS_OK + ["breastl", "breast_left"]) == "NENHUMA_DOSE"
assert D21(base, nos=NOS_OK + ["breastl", "breast_left"]).startswith("BLOQUEADO")

# furo AE: qualificador embutido (prefixo/sufixo l-r) + eixo base/tip ausente
furoAE = ["breastl_r", "eyer_l", "hairl_right", "breastr_left",
          "breastl_left", "eyer_right", "hairl_l", "armr_left",
          "handl_r", "breast_base_tip", "hair_base_tip", "breast_tip_base"]
# (prefixo embutido leftbreast_right ja bloqueava nas camadas anteriores)
for nome in furoAE:
    nos = NOS_OK + [nome]
    assert D21(reap, nos=nos) == "FILL10_FLAT05", (nome, D21(reap, nos=nos))
    assert D22(reap, nos=nos).startswith("BLOQUEADO"), (nome, D22(reap, nos=nos))
assert D21(base, nos=NOS_OK + ["breastl_r"]) == "NENHUMA_DOSE"
assert D22(base, nos=NOS_OK + ["breastl_r"]).startswith("BLOQUEADO")
# furo AF: folha vestida/comroupa/isolada/semv30/censurada/borrada
furoAF = ["folha_vestida_final", "folha_comroupa_final", "folha_dressed_final",
          "folha_clothed_final", "folha_isolada_final", "folha_isolated_final",
          "folha_semv30_final", "folha_nov30_final", "folha_censurada_final",
          "folha_borrada_final", "folha_blurred_final", "folha_pixelada_final"]
for nome in furoAF:
    assert D21(reap, fp=f"circulo-preto-barriga-titjob-v21-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D22(reap, fp=f"circulo-preto-barriga-titjob-v22-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D21(base, fp="circulo-preto-barriga-titjob-v21-2026-12-14/sheets/folha_vestida_final.png") == "NENHUMA_DOSE"
assert D22(base, fp="circulo-preto-barriga-titjob-v22-2026-12-14/sheets/folha_vestida_final.png").startswith("BLOQUEADO")
# furo AG: duplicata separador nao-canonico / sufixo Blender / parenteses
furoAG = {"blender_repetido": NOS_OK + ["hair_001.001"],
          "blender_002": NOS_OK + ["hair_001.002"],
          "blender_breast_l": NOS_OK + ["breast_l.001", "breast_l"],
          "blender_eye_l": NOS_OK + ["eye_l", "eye_l.001"],
          "blender_duplo": NOS_OK + ["hair.001.001"],
          "numerico_repetido": NOS_OK + ["hair_001_001"]}
# (separador hair:001 e parenteses hair_001(1) ja bloqueavam antes)
for k, nos in furoAG.items():
    assert D21(reap, nos=nos) == "FILL10_FLAT05", (k, D21(reap, nos=nos))
    assert D22(reap, nos=nos).startswith("BLOQUEADO"), (k, D22(reap, nos=nos))
assert D21(base, nos=NOS_OK + ["hair_001.001"]) == "NENHUMA_DOSE"
assert D22(base, nos=NOS_OK + ["hair_001.001"]).startswith("BLOQUEADO")

# furo AH: centro/mirror x lado (eixos nao cruzados na v22)
furoAH = ["breast_center_r", "hair_middle_left", "breast_centre_left",
          "eye_center_l", "breast_middle_r", "breast_mirror_l",
          "eye_mirror_right", "hair_mirror_left", "breast_side_mirror",
          "breast_center_left", "hair_mirror_right", "eye_middle_r"]
# (hair_center_side ja bloqueava no eixo centro/side da v21)
for nome in furoAH:
    nos = NOS_OK + [nome]
    assert D22(reap, nos=nos) == "FILL10_FLAT05", (nome, D22(reap, nos=nos))
    assert D23(reap, nos=nos).startswith("BLOQUEADO"), (nome, D23(reap, nos=nos))
assert D22(base, nos=NOS_OK + ["breast_center_r"]) == "NENHUMA_DOSE"
assert D23(base, nos=NOS_OK + ["breast_center_r"]).startswith("BLOQUEADO")
# furo AI: folha tapada/escondida/coberta/roupa/sozinha/crop/montagem/editada
furoAI = ["folha_tapada_final", "folha_escondida_final", "folha_coberta_final",
          "folha_roupa_final", "folha_sozinha_final", "folha_single_final",
          "folha_crop_final", "folha_recorte_final", "folha_montagem_final",
          "folha_colagem_final", "folha_editada_final", "folha_thumbnail_final"]
for nome in furoAI:
    assert D22(reap, fp=f"circulo-preto-barriga-titjob-v22-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D23(reap, fp=f"circulo-preto-barriga-titjob-v23-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D22(base, fp="circulo-preto-barriga-titjob-v22-2026-12-14/sheets/folha_tapada_final.png") == "NENHUMA_DOSE"
assert D23(base, fp="circulo-preto-barriga-titjob-v23-2026-12-14/sheets/folha_tapada_final.png").startswith("BLOQUEADO")
# furo AJ: duplicata sufixo numerico sobre base presente
furoAJ = {"breast_l_001": NOS_OK + ["breast_l", "breast_l_001"],
          "breast_left_001": NOS_OK + ["breast_left", "breast_left_001"],
          "hair_front_001": NOS_OK + ["hair_front", "hair_front_001"],
          "eye_r_001": NOS_OK + ["eye_r", "eye_r_001"],
          "hair_mesh_001": NOS_OK + ["hair_mesh", "hair_mesh_001"],
          "breast_tip_001": NOS_OK + ["breast_tip", "breast_tip_001"],
          "spine_001": NOS_OK + ["spine", "spine_001"],
          "hair_base": NOS_OK + ["hair"],
          "breast_001": NOS_OK + ["breast", "breast_001"],
          "eye_001": NOS_OK + ["eye", "eye_001"]}
for k, nos in furoAJ.items():
    assert D22(reap, nos=nos) == "FILL10_FLAT05", (k, D22(reap, nos=nos))
    assert D23(reap, nos=nos).startswith("BLOQUEADO"), (k, D23(reap, nos=nos))
assert D22(base, nos=NOS_OK + ["breast_l", "breast_l_001"]) == "NENHUMA_DOSE"
assert D23(base, nos=NOS_OK + ["breast_l", "breast_l_001"]).startswith("BLOQUEADO")

# furo AK: mirror x posicao / centro x inner-outer (eixos nao cruzados na v23)
furoAK = ["breast_mirror_front", "hair_mirror_upper", "eye_mirror_inner",
          "breast_mirror_base", "breast_mirror_tip", "hair_mirror_back",
          "eye_mirror_outer", "breast_mirror_lower", "breast_center_inner",
          "hair_middle_outer", "eye_centre_inner", "breast_center_outer"]
for nome in furoAK:
    nos = NOS_OK + [nome]
    assert D23(reap, nos=nos) == "FILL10_FLAT05", (nome, D23(reap, nos=nos))
    assert D24(reap, nos=nos).startswith("BLOQUEADO"), (nome, D24(reap, nos=nos))
assert D23(base, nos=NOS_OK + ["breast_mirror_front"]) == "NENHUMA_DOSE"
assert D24(base, nos=NOS_OK + ["breast_mirror_front"]).startswith("BLOQUEADO")
# furo AL: folha blur/desfocada/lowres/miniatura/ampliada/closeup/metade
furoAL = ["folha_blur_final", "folha_desfocada_final", "folha_desfocado_final",
          "folha_lowres_final", "folha_miniatura_final", "folha_ampliada_final",
          "folha_ampliado_final", "folha_closeup_final", "folha_metade_final",
          "folha_blur2_final", "folha_miniatura2_final", "folha_closeup2_final"]
for nome in furoAL:
    assert D23(reap, fp=f"circulo-preto-barriga-titjob-v23-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D24(reap, fp=f"circulo-preto-barriga-titjob-v24-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D23(base, fp="circulo-preto-barriga-titjob-v23-2026-12-14/sheets/folha_blur_final.png") == "NENHUMA_DOSE"
assert D24(base, fp="circulo-preto-barriga-titjob-v24-2026-12-14/sheets/folha_blur_final.png").startswith("BLOQUEADO")
# furo AM: duplicata digito concatenado sem separador sobre base presente
furoAM = {"breast_l2": NOS_OK + ["breast_l", "breast_l2"],
          "eye2": NOS_OK + ["eye", "eye2"],
          "breast2": NOS_OK + ["breast", "breast2"],
          "spine2": NOS_OK + ["spine", "spine2"],
          "hair_front2": NOS_OK + ["hair_front", "hair_front2"],
          "eyer2": NOS_OK + ["eye_r", "eyer2"],
          "breast_left2": NOS_OK + ["breast_left", "breast_left2"],
          "hair_mesh2": NOS_OK + ["hair_mesh", "hair_mesh2"],
          "breast_tip2": NOS_OK + ["breast_tip", "breast_tip2"],
          "eye_l2": NOS_OK + ["eye_l", "eye_l2"]}
for k, nos in furoAM.items():
    assert D23(reap, nos=nos) == "FILL10_FLAT05", (k, D23(reap, nos=nos))
    assert D24(reap, nos=nos).startswith("BLOQUEADO"), (k, D24(reap, nos=nos))
assert D23(base, nos=NOS_OK + ["breast_l", "breast_l2"]) == "NENHUMA_DOSE"
assert D24(base, nos=NOS_OK + ["breast_l", "breast_l2"]).startswith("BLOQUEADO")

# furo AN: side x lado/inner-outer (eixos nao cruzados na v24)
furoAN = ["breast_side_l", "hair_side_left", "eye_side_r", "breast_side_right",
          "breast_side_inner", "hair_side_outer", "eye_side_inner",
          "breastl_side", "eyer_side", "hairl_side", "breast_side_left",
          "eye_side_outer"]
for nome in furoAN:
    nos = NOS_OK + [nome]
    assert D24(reap, nos=nos) == "FILL10_FLAT05", (nome, D24(reap, nos=nos))
    assert D25(reap, nos=nos).startswith("BLOQUEADO"), (nome, D25(reap, nos=nos))
assert D24(base, nos=NOS_OK + ["breast_side_l"]) == "NENHUMA_DOSE"
assert D25(base, nos=NOS_OK + ["breast_side_l"]).startswith("BLOQUEADO")
# furo AO: folha zoom/espelhada/invertida/girada/detalhe/reduzida/deformada
furoAO = ["folha_zoom_final", "folha_espelhada_final", "folha_invertida_final",
          "folha_girada_final", "folha_rotacionada_final", "folha_flipped_final",
          "folha_detalhe_final", "folha_macro_final", "folha_reduzida_final",
          "folha_pequena_final", "folha_esticada_final", "folha_deformada_final"]
for nome in furoAO:
    assert D24(reap, fp=f"circulo-preto-barriga-titjob-v24-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D25(reap, fp=f"circulo-preto-barriga-titjob-v25-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D24(base, fp="circulo-preto-barriga-titjob-v24-2026-12-14/sheets/folha_zoom_final.png") == "NENHUMA_DOSE"
assert D25(base, fp="circulo-preto-barriga-titjob-v25-2026-12-14/sheets/folha_zoom_final.png").startswith("BLOQUEADO")
# furo AP: duplicata digito/grupo numerico embutido no meio
furoAP = {"breast2_l": NOS_OK + ["breast_l", "breast2_l"],
          "eye2_r": NOS_OK + ["eye_r", "eye2_r"],
          "hair2_front": NOS_OK + ["hair_front", "hair2_front"],
          "breast2_left": NOS_OK + ["breast_left", "breast2_left"],
          "hair2_mesh": NOS_OK + ["hair_mesh", "hair2_mesh"],
          "breast2_tip": NOS_OK + ["breast_tip", "breast2_tip"],
          "breast2_base": NOS_OK + ["breast_base", "breast2_base"],
          "hair_002_001": NOS_OK + ["hair_002_001"],
          "breast_l_002_001": NOS_OK + ["breast_l_001", "breast_l_002_001"],
          "eye_003_001": NOS_OK + ["eye_001", "eye_003_001"]}
for k, nos in furoAP.items():
    assert D24(reap, nos=nos) == "FILL10_FLAT05", (k, D24(reap, nos=nos))
    assert D25(reap, nos=nos).startswith("BLOQUEADO"), (k, D25(reap, nos=nos))
assert D24(base, nos=NOS_OK + ["breast_l", "breast2_l"]) == "NENHUMA_DOSE"
assert D25(base, nos=NOS_OK + ["breast_l", "breast2_l"]).startswith("BLOQUEADO")

# furo AQ: folha generica sem declarar vista de julgamento (Lucas 17:25)
furoAQ = ["folha_final", "folha_frontal_final", "folha_afastada_final",
          "folha_barriga_final", "folha_titjob_final", "folha_semcasaco_final",
          "folha_frontal_afastada_final", "folha_frontal_barriga_titjob_final",
          "folha_afastada_barriga_titjob_semcasaco_final",
          "folha_frontal_afastada_barriga_semcasaco_final"]
for nome in furoAQ:
    assert D25(reap, fp=f"circulo-preto-barriga-titjob-v25-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D26(reap, fp=f"circulo-preto-barriga-titjob-v26-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D25(base, fp="circulo-preto-barriga-titjob-v25-2026-12-14/sheets/folha_final.png") == "NENHUMA_DOSE"
assert D26(base, fp="circulo-preto-barriga-titjob-v26-2026-12-14/sheets/folha_final.png").startswith("BLOQUEADO")
# furo AR: vista declarada mas casaco/jaqueta/perto contraditorio
furoAR = ["folha_frontal_afastada_barriga_titjob_semcasaco_comcasaco_v30_final",
          "folha_frontal_afastada_barriga_titjob_semcasaco_jaqueta_v30_final",
          "folha_frontal_afastada_barriga_titjob_semcasaco_perto_v30_final",
          "folha_frontal_afastada_barriga_titjob_semcasaco_proxima_v30_final",
          "folha_frontal_afastada_barriga_titjob_semcasaco_encostada_v30_final"]
for nome in furoAR:
    assert D25(reap, fp=f"circulo-preto-barriga-titjob-v25-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D26(reap, fp=f"circulo-preto-barriga-titjob-v26-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D26(base, fp="circulo-preto-barriga-titjob-v26-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_perto_v30_final.png").startswith("BLOQUEADO")
# furo AS: vista declarada sem v30 nem semequivalente
furoAS = ["folha_frontal_afastada_barriga_titjob_semcasaco_final",
          "folha_frontal_afastada_barriga_titjob_semcasaco_ladoalado_final",
          "folha_frontal_afastada_barriga_titjob_semcasaco_semroupa_final"]
for nome in furoAS:
    assert D25(reap, fp=f"circulo-preto-barriga-titjob-v25-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D26(reap, fp=f"circulo-preto-barriga-titjob-v26-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D26(base, fp="circulo-preto-barriga-titjob-v26-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_final.png").startswith("BLOQUEADO")

# furo AT: declaracao negada contem token exigido (Lucas 17:25)
furoAT = ["folha_frontal_afastada_barriga_titjob_semcasaco_v30_semfrontal_final",
          "folha_frontal_afastada_barriga_titjob_semcasaco_v30_naoafastada_final",
          "folha_frontal_afastada_barriga_titjob_semcasaco_v30_sembarriga_final",
          "folha_frontal_afastada_barriga_titjob_semcasaco_v30_semtitjob_final",
          "folha_frontal_afastada_barriga_titjob_semcasaco_naov30_final",
          "folha_frontal_afastada_barriga_titjob_semcasaco_v30ausente_final",
          "folha_frontal_afastada_barriga_titjob_semcasaco_naosemequivalente_final"]
for nome in furoAT:
    assert D26(reap, fp=f"circulo-preto-barriga-titjob-v26-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D27(reap, fp=f"circulo-preto-barriga-titjob-v27-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D27(base, fp="circulo-preto-barriga-titjob-v27-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_naov30_final.png").startswith("BLOQUEADO")
# furo AU: roupa sinonima com vista declarada
furoAU = [f"folha_frontal_afastada_barriga_titjob_semcasaco_v30_{p}_final" for p in
          ("saia", "calcinha", "sutia", "mangas", "dress", "panties", "blazer",
           "sobretudo", "capuz", "casaca", "jaquetinha", "colete", "moletom",
           "pijama", "camisola", "lingerie", "biquini", "shorts", "blusa",
           "camisa", "regata", "calca")]
for nome in furoAU:
    assert D26(reap, fp=f"circulo-preto-barriga-titjob-v26-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D27(reap, fp=f"circulo-preto-barriga-titjob-v27-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D27(base, fp="circulo-preto-barriga-titjob-v27-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_saia_final.png").startswith("BLOQUEADO")
# furo AV: ilegivel/close/longe-demais sinonimo
furoAV = [f"folha_frontal_afastada_barriga_titjob_semcasaco_v30_{p}_final" for p in
          ("close", "colada", "junto", "grudada", "ilegivel", "escura",
           "sombra", "apagada", "semluz", "minuscula", "afastadademais",
           "muitolonge", "longedemais", "distantedemais")]
for nome in furoAV:
    assert D26(reap, fp=f"circulo-preto-barriga-titjob-v26-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D27(reap, fp=f"circulo-preto-barriga-titjob-v27-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D27(base, fp="circulo-preto-barriga-titjob-v27-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_ilegivel_final.png").startswith("BLOQUEADO")
# furo AW: vista contraria com declaracao frontal (Lucas 17:22-17:26)
furoAW = [f"folha_frontal_afastada_barriga_titjob_semcasaco_v30_{p}_final" for p in
          ("costas", "traseira", "lateral", "perfil", "tresquartos",
           "angulada", "virada", "decostas", "delado")]
for nome in furoAW:
    assert D27(reap, fp=f"circulo-preto-barriga-titjob-v27-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D28(reap, fp=f"circulo-preto-barriga-titjob-v28-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D28(base, fp="circulo-preto-barriga-titjob-v28-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_costas_final.png").startswith("BLOQUEADO")
# furo AX: roupa/acessorio sinonimo 2 com vista declarada
furoAX = [f"folha_frontal_afastada_barriga_titjob_semcasaco_v30_{p}_final" for p in
          ("macacao", "onesie", "top", "traje", "fantasia", "gorro", "luva",
           "meia", "cinto", "manto", "tunica", "quimono", "collant", "legging",
           "bermuda", "avental", "jaleco", "terno", "uniforme", "cachecol")]
for nome in furoAX:
    assert D27(reap, fp=f"circulo-preto-barriga-titjob-v27-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D28(reap, fp=f"circulo-preto-barriga-titjob-v28-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D28(base, fp="circulo-preto-barriga-titjob-v28-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_macacao_final.png").startswith("BLOQUEADO")
# furo AY: ilegivel/oclusao/distancia sinonimo 2
furoAY = [f"folha_frontal_afastada_barriga_titjob_semcasaco_v30_{p}_final" for p in
          ("turva", "embacada", "granulada", "cortada", "truncada",
           "sombreada", "contraluz", "estourada", "opaca", "longe", "distante",
           "remota")]
for nome in furoAY:
    assert D27(reap, fp=f"circulo-preto-barriga-titjob-v27-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D28(reap, fp=f"circulo-preto-barriga-titjob-v28-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D28(base, fp="circulo-preto-barriga-titjob-v28-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_turva_final.png").startswith("BLOQUEADO")

# --- camada v29: furos AZ/BA/BB da v28 (Lucas 17:22-17:26), sem afrouxar ---
FOLHA_PATH_RE29 = re.compile(
    r"circulo-preto-barriga-titjob-v29-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")
def validar_aplicacao_v29(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v28(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)
def validar_v29(m, nos_reais_glb, folha_path):
    if not FOLHA_PATH_RE29.fullmatch(folha_path or ""):
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v29-2026-12-14/sheets/*.png; folha de frente anterior/futura nao decide dose nem dispensa"}
    base_folha = folha_path.rsplit("/", 1)[1][:-4].lower()
    compacto = re.sub(r"[^a-z0-9]+", "", base_folha)
    contraria2 = [p for p in ("posterior", "dorsal", "obliqua", "obliquo", "detras", "verso", "reverso", "avesso") if p in compacto]
    if contraria2:
        return {"ok": False, "motivo": f"folha {base_folha!r} com vista contraria 2 {contraria2}; barriga frontal afastada legivel na titjob nao e posterior/dorsal/obliqua (render que nao mostra a parte nao conta, Lucas 17:22-17:26)"}
    roupa3 = [p for p in ("vestimenta", "indumentaria", "farda", "paleto", "hoodie", "cardigan", "sueter", "parka", "kimono", "canga", "tanga", "cueca", "robe", "penhoar", "babydoll", "espartilho", "corset", "bodysuit") if p in compacto]
    if roupa3:
        return {"ok": False, "motivo": f"folha {base_folha!r} com roupa/acessorio sinonimo 3 {roupa3}; sem roupa de verdade (casaco body_010 oculto so excecao Lucas rotulada) nao admite vestimenta/hoodie/kimono nem sinonimo"}
    ileg3 = [p for p in ("nebulosa", "nebuloso", "fosca", "fosco", "lavada", "lavado", "desbotada", "desbotado", "ruidosa", "ruidoso", "serrilhada", "serrilhado", "manchada", "manchado", "distorcida", "distorcido", "tampada", "tampado", "vedada", "vedado") if p in compacto]
    if ileg3:
        return {"ok": False, "motivo": f"folha {base_folha!r} ilegivel/ocluida 3 {ileg3}; vista de julgamento legivel afastada mostrando a parte nao e nebulosa/fosca/manchada/tampada"}
    return {"ok": True, "motivo": "folha exatamente v29 sem vista contraria 2 posterior/dorsal/obliqua, sem roupa sinonima 3 vestimenta/hoodie/kimono, sem ilegivel 3 nebulosa/fosca/tampada"}
def decidir_v29(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path,
                nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    fp28 = folha_path.replace("-v29-2026-12-14/", "-v28-2026-12-14/", 1) \
        if isinstance(folha_path, str) else folha_path
    d28 = decidir_v28(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb,
                      fp28, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256)
    if d28["decisao"].startswith("BLOQUEADO"):
        return d28
    s = validar_v29(m, nos_reais_glb, folha_path)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d28["decisao"], "motivo": d28["motivo"] + "; v29: " + s["motivo"]}
FP29 = "circulo-preto-barriga-titjob-v29-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_final.png"
def D29(m, nos=NOS_OK, fp=FP29, cand=CAND, folha=FOLHA, guarda_sha=GUARDA_SHA, lista_sha=None):
    return decidir_v29(m, cand, folha, guarda_sha, VERSOES, nos, fp, cand, folha,
                       _nos_lista_sha(list(nos)) if lista_sha is None else lista_sha)["decisao"]
# furo AZ: vista contraria 2 com declaracao frontal (Lucas 17:22-17:26)
furoAZ = [f"folha_frontal_afastada_barriga_titjob_semcasaco_v30_{p}_final" for p in
          ("posterior", "dorsal", "obliqua", "detras", "verso", "reverso", "avesso")]
for nome in furoAZ:
    assert D28(reap, fp=f"circulo-preto-barriga-titjob-v28-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D29(reap, fp=f"circulo-preto-barriga-titjob-v29-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D28(base, fp="circulo-preto-barriga-titjob-v28-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_posterior_final.png") == "NENHUMA_DOSE"
assert D29(base, fp="circulo-preto-barriga-titjob-v29-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_posterior_final.png").startswith("BLOQUEADO")
# furo BA: roupa/acessorio sinonimo 3 com vista declarada
furoBA = [f"folha_frontal_afastada_barriga_titjob_semcasaco_v30_{p}_final" for p in
          ("vestimenta", "indumentaria", "farda", "paleto", "hoodie", "cardigan",
           "sueter", "parka", "kimono", "canga", "tanga", "cueca",
           "robe", "penhoar", "babydoll", "espartilho", "corset", "bodysuit")]
for nome in furoBA:
    assert D28(reap, fp=f"circulo-preto-barriga-titjob-v28-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D29(reap, fp=f"circulo-preto-barriga-titjob-v29-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D28(base, fp="circulo-preto-barriga-titjob-v28-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_vestimenta_final.png") == "NENHUMA_DOSE"
assert D29(base, fp="circulo-preto-barriga-titjob-v29-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_vestimenta_final.png").startswith("BLOQUEADO")
# furo BB: ilegivel/oclusao sinonimo 3
furoBB = [f"folha_frontal_afastada_barriga_titjob_semcasaco_v30_{p}_final" for p in
          ("nebulosa", "fosca", "lavada", "ruidosa", "serrilhada",
           "manchada", "distorcida", "tampada", "vedada")]
for nome in furoBB:
    assert D28(reap, fp=f"circulo-preto-barriga-titjob-v28-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D29(reap, fp=f"circulo-preto-barriga-titjob-v29-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D28(base, fp="circulo-preto-barriga-titjob-v28-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_nebulosa_final.png") == "NENHUMA_DOSE"
assert D29(base, fp="circulo-preto-barriga-titjob-v29-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_nebulosa_final.png").startswith("BLOQUEADO")

# --- camada v30: furos BC/BD/BE da v29 (Lucas 17:22-17:26), sem afrouxar ---
FOLHA_PATH_RE30 = re.compile(
    r"circulo-preto-barriga-titjob-v30-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")
def validar_aplicacao_v30(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v29(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)
def validar_v30(m, nos_reais_glb, folha_path):
    if not FOLHA_PATH_RE30.fullmatch(folha_path or ""):
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v30-2026-12-14/sheets/*.png; folha de frente anterior/futura nao decide dose nem dispensa"}
    base_folha = folha_path.rsplit("/", 1)[1][:-4].lower()
    compacto = re.sub(r"[^a-z0-9]+", "", base_folha)
    contraria3 = [p for p in ("aerea", "aereo", "zenital", "nadir", "plongee", "contraplongee", "rasante", "escorco", "enviesada", "enviesado", "desalinhada", "desalinhado", "inclinada", "inclinado") if p in compacto]
    if contraria3:
        return {"ok": False, "motivo": f"folha {base_folha!r} com vista contraria 3 {contraria3}; barriga frontal afastada legivel na titjob nao e aerea/zenital/plongee/escorco/inclinada (render que nao mostra a parte nao conta, Lucas 17:22-17:26)"}
    roupa4 = [p for p in ("camiseta", "agasalho", "capa", "manta", "cobertor", "lencol", "toalha", "fralda", "ceroula", "anagua", "bustier", "moleton") if p in compacto]
    if roupa4:
        return {"ok": False, "motivo": f"folha {base_folha!r} com roupa/acessorio sinonimo 4 {roupa4}; sem roupa de verdade (casaco body_010 oculto so excecao Lucas rotulada) nao admite camiseta/agasalho/capa/manta nem sinonimo"}
    ileg4 = [p for p in ("suja", "sujo", "empoeirada", "empoeirado", "tremida", "tremido", "sacudida", "sacudido", "ondulada", "ondulado", "baixaqualidade", "comprimida", "comprimido", "artefato", "ruido", "chuvisco", "fantasma") if p in compacto]
    if ileg4:
        return {"ok": False, "motivo": f"folha {base_folha!r} ilegivel/ocluida 4 {ileg4}; vista de julgamento legivel afastada mostrando a parte nao e suja/tremida/ondulada/comprimida/fantasma"}
    return {"ok": True, "motivo": "folha exatamente v30 sem vista contraria 3 aerea/zenital/plongee, sem roupa sinonima 4 camiseta/agasalho/capa, sem ilegivel 4 suja/tremida/fantasma"}
def decidir_v30(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path,
                nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    fp29 = folha_path.replace("-v30-2026-12-14/", "-v29-2026-12-14/", 1) \
        if isinstance(folha_path, str) else folha_path
    d29 = decidir_v29(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb,
                      fp29, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256)
    if d29["decisao"].startswith("BLOQUEADO"):
        return d29
    s = validar_v30(m, nos_reais_glb, folha_path)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d29["decisao"], "motivo": d29["motivo"] + "; v30: " + s["motivo"]}
FP30 = "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_final.png"
def D30(m, nos=NOS_OK, fp=FP30, cand=CAND, folha=FOLHA, guarda_sha=GUARDA_SHA, lista_sha=None):
    return decidir_v30(m, cand, folha, guarda_sha, VERSOES, nos, fp, cand, folha,
                       _nos_lista_sha(list(nos)) if lista_sha is None else lista_sha)["decisao"]
# furo BC: vista contraria 3 com declaracao frontal (Lucas 17:22-17:26)
furoBC = [f"folha_frontal_afastada_barriga_titjob_semcasaco_v30_{p}_final" for p in
          ("aerea", "zenital", "nadir", "rasante",
           "escorco", "enviesada", "desalinhada", "inclinada")]  # plongee/contraplongee fora da prova: ja bloqueavam por "longe"
for nome in furoBC:
    assert D29(reap, fp=f"circulo-preto-barriga-titjob-v29-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D30(reap, fp=f"circulo-preto-barriga-titjob-v30-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D29(base, fp="circulo-preto-barriga-titjob-v29-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_aerea_final.png") == "NENHUMA_DOSE"
assert D30(base, fp="circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_aerea_final.png").startswith("BLOQUEADO")
# furo BD: roupa/acessorio sinonimo 4 com vista declarada
furoBD = [f"folha_frontal_afastada_barriga_titjob_semcasaco_v30_{p}_final" for p in
          ("camiseta", "agasalho", "capa", "manta", "lencol",  # cobertor fora da prova: ja bloqueava nas camadas v11-v29
           "toalha", "fralda", "ceroula", "anagua", "bustier", "moleton")]
for nome in furoBD:
    assert D29(reap, fp=f"circulo-preto-barriga-titjob-v29-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D30(reap, fp=f"circulo-preto-barriga-titjob-v30-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D29(base, fp="circulo-preto-barriga-titjob-v29-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_camiseta_final.png") == "NENHUMA_DOSE"
assert D30(base, fp="circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_camiseta_final.png").startswith("BLOQUEADO")
# furo BE: ilegivel/oclusao sinonimo 4
furoBE = [f"folha_frontal_afastada_barriga_titjob_semcasaco_v30_{p}_final" for p in
          ("suja", "empoeirada", "tremida", "sacudida", "ondulada",
           "baixaqualidade", "comprimida", "artefato", "ruido", "chuvisco", "fantasma")]
for nome in furoBE:
    assert D29(reap, fp=f"circulo-preto-barriga-titjob-v29-2026-12-14/sheets/{nome}.png") == "FILL10_FLAT05", nome
    assert D30(reap, fp=f"circulo-preto-barriga-titjob-v30-2026-12-14/sheets/{nome}.png").startswith("BLOQUEADO"), nome
assert D29(base, fp="circulo-preto-barriga-titjob-v29-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_suja_final.png") == "NENHUMA_DOSE"
assert D30(base, fp="circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_suja_final.png").startswith("BLOQUEADO")
# casos preservados (folha v30 vista declarada)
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
    assert D30(m) == esp, (k, D30(m))
def _path(p): return dict(reap, guarda_evidencia=dict(EV_OK, glb_unico={"path": p, "sha256": CAND}))
front = {"max_local_0,30": D30(dict(reap, max_local_fill10_flat05=0.30)),
 "max_local_0,300001": D30(dict(reap, max_local_fill10_flat05=0.300001)),
 "peito_+0,5": D30(dict(reap, peito_disp_mm=0.5)),
 "peito_0,500001": D30(dict(reap, peito_disp_mm=0.500001)),
 "x_0,01363": D30(dict(reap, aplicacao=dict(AP_OK, centro=[X_MAX, 0.415, 0.093],
                                                    centro_remedido=[X_MAX, 0.415, 0.093]))),
 "x_0,013631": D30(dict(reap, aplicacao=dict(AP_OK, centro=[0.013631, 0.415, 0.093],
                                                     centro_remedido=[0.013631, 0.415, 0.093]))),
 "conferencia_2de2": D30(dict(reap, guarda_evidencia=dict(EV_OK, trio={
     k: dict(v, manifesto_conferencia="2/2") for k, v in _trio(99).items()}))),
 "hide_sufixo_blender_exato_ok": D30(
     dict(reap, hide_lista=["dress_001.001", "panties_001_2"]),
     nos=["body_010", "dress_001.001", "panties_001_2"]),
 "body_sufixo_ok": D30(reap, nos=["body_010.001", "dress_001", "panties_001", "eyes_001"]),
 "folha_v30_ok": D30(reap),
 "folha_v25_bloqueia": D30(reap, fp=FP25),
 "gramatica_spine_breast_ok": D30(reap, nos=NOS_OK + ["spine_001", "breast_l"]),
 "gramatica_eyeball_ok": D30(reap, nos=NOS_OK + ["eyeball_l", "eyelashes_001", "hair_mesh", "cheekbone_r"]),
 "gramatica_posicao_ok": D30(reap, nos=NOS_OK + ["hair_front", "breast_tip", "hair_side"]),
 "path_subdir_ok": D30(_path("corpo-unificado-v99-2026-12-14/proj/sub.dir/unificado_v2.glb")),
 "embutido_legitimo_ok": D30(reap, nos=NOS_OK + ["breastl", "eyer"]),
 "centro_mirror_legitimo_ok": D30(reap, nos=NOS_OK + ["breast_center", "hair_mirror", "breast_side"]),
 "folha_negacao_ok": D30(reap, fp="circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_semroupa_descoberta_final.png"),
 "numerico_distinto_ok": D30(reap, nos=NOS_OK + ["breast_l_001", "breast_l_002", "hair_002"]),
 "mirror_centro_posicao_legitimo_ok": D30(reap, nos=NOS_OK + ["hair_mirror_mesh", "breast_front_center", "breast_upper_center", "breast_center_base", "breast_front_upper", "breast_inner_upper"]),
 "folha_ladoalado_ok": D30(reap, fp="circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_semequivalente_ladoalado_final.png"),
 "digito_concat_distinto_ok": D30(reap, nos=NOS_OK + ["breast_l2", "eye2"]),
 "side_posicao_legitimo_ok": D30(reap, nos=NOS_OK + ["breast_side_front", "hair_side_upper", "breast_side_base", "breast_side"]),
 "folha_inteira_completa_ok": D30(reap, fp="circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_inteira_completa_final.png"),
 "digito_meio_distinto_ok": D30(reap, nos=NOS_OK + ["breast2_l", "hair_002_003", "breast_l_002", "breast_l_003"])}
assert front == {"max_local_0,30": "FILL10_FLAT05", "max_local_0,300001": "REJEITAR_DOSE",
 "peito_+0,5": "FILL10_FLAT05", "peito_0,500001": "REJEITAR_DOSE",
 "x_0,01363": "FILL10_FLAT05", "x_0,013631": "BLOQUEADO_APLICACAO",
 "conferencia_2de2": "FILL10_FLAT05", "hide_sufixo_blender_exato_ok": "FILL10_FLAT05",
 "body_sufixo_ok": "FILL10_FLAT05",
 "folha_v30_ok": "FILL10_FLAT05", "folha_v25_bloqueia": "BLOQUEADO_IDENTIDADE",
 "gramatica_spine_breast_ok": "FILL10_FLAT05",
 "gramatica_eyeball_ok": "FILL10_FLAT05",
 "gramatica_posicao_ok": "FILL10_FLAT05",
 "path_subdir_ok": "FILL10_FLAT05",
 "embutido_legitimo_ok": "FILL10_FLAT05",
 "centro_mirror_legitimo_ok": "FILL10_FLAT05",
 "folha_negacao_ok": "FILL10_FLAT05",
 "numerico_distinto_ok": "FILL10_FLAT05",
 "mirror_centro_posicao_legitimo_ok": "FILL10_FLAT05",
 "folha_ladoalado_ok": "FILL10_FLAT05",
 "digito_concat_distinto_ok": "FILL10_FLAT05",
 "side_posicao_legitimo_ok": "FILL10_FLAT05",
 "folha_inteira_completa_ok": "FILL10_FLAT05",
 "digito_meio_distinto_ok": "FILL10_FLAT05"}, front
# grade 768 valida = distribuicao v18; variantes ruins nunca terminais
cont = {}; cont_bad = {}; n = 0
FP30_DIAG = "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_wip_final.png"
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
                d = D30(m); n += 1; cont[d] = cont.get(d, 0) + 1
                if d in ("FILL10_FLAT05", "NENHUMA_DOSE"):
                    assert trio_f and fila and glb and hide
                ruins = [(m, NOS_OK + ["hair_hat"], FP30),
                         (m, NOS_OK + ["neck_chain"], FP30),
                         (m, NOS_OK + ["chest_mesh"], FP30),
                         (m, NOS_OK, FP30_DIAG),
                         (m, NOS_OK + ["hair001"], FP30),
                         (m, NOS_OK + ["hand_breast"], FP30),
                         (m, NOS_OK + ["breast_l", "breast_left"], FP30),
                         (m, NOS_OK + ["breast_l_r"], FP30),
                         (m, NOS_OK + ["breastl", "breast_left"], FP30),
                         (m, NOS_OK + ["breastl_r"], FP30),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_vestida_final.png"),
                         (m, NOS_OK + ["breast_center_r"], FP30),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_tapada_final.png"),
                         (m, NOS_OK + ["breast_l", "breast_l_001"], FP30),
                         (m, NOS_OK + ["hair_001.001"], FP30),
                         (m, NOS_OK + ["breast_mirror_front"], FP30),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_blur_final.png"),
                         (m, NOS_OK + ["breast_l", "breast_l2"], FP30),
                         (m, NOS_OK + ["breast_side_l"], FP30),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_zoom_final.png"),
                         (m, NOS_OK + ["breast_l", "breast2_l"], FP30),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_final.png"),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_perto_v30_final.png"),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_final.png"),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_naov30_final.png"),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_saia_final.png"),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_ilegivel_final.png"),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_costas_final.png"),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_macacao_final.png"),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_turva_final.png"),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_posterior_final.png"),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_vestimenta_final.png"),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_nebulosa_final.png"),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_aerea_final.png"),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_camiseta_final.png"),
                         (m, NOS_OK, "circulo-preto-barriga-titjob-v30-2026-12-14/sheets/folha_frontal_afastada_barriga_titjob_semcasaco_v30_suja_final.png"),
                         (_sem(m, "aplicacao"), NOS_OK, FP30)]
                for i, (bad, nos, fp) in enumerate(ruins):
                    db = D30(bad, nos=nos, fp=fp)
                    cont_bad[db] = cont_bad.get(db, 0) + 1
                    if i < 36:
                        assert db not in ("FILL10_FLAT05", "NENHUMA_DOSE", "REJEITAR_DOSE"), db
                    else:
                        assert db not in ("FILL10_FLAT05", "REJEITAR_DOSE"), db
assert n == 768 and cont == {"NENHUMA_DOSE": 12, "FILL10_FLAT05": 6, "REJEITAR_DOSE": 6,
 "BLOQUEADO_INCONSISTENTE": 384, "BLOQUEADO_GUARDA": 360}, cont
apl = {"exata": validar_aplicacao_v30(0.010, 0.5, rem, rem, [SX, SY], alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "sigma_none": validar_aplicacao_v30(0.010, 0.5, rem, rem, None, alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "sem_alvo": validar_aplicacao_v30(0.010, 0.5, rem, rem, [SX, SY])}
assert apl["exata"]["ok"] and not apl["sigma_none"]["ok"] and not apl["sem_alvo"]["ok"]
checks = {"casos": f"{len(casos)}/{len(casos)}", "fronteiras_inclusivas": front, "grade_exaustiva_n": n,
 "grade_distribuicao_v30": cont, "grade_variantes_ruins": cont_bad,
 "furoBC_v29_decide_v30_bloqueia": furoBC, "furoBD_v29_decide_v30_bloqueia": furoBD, "furoBE_v29_decide_v30_bloqueia": furoBE, "furoAZ_v28_decide_v29_bloqueia": furoAZ, "furoBA_v28_decide_v29_bloqueia": furoBA, "furoBB_v28_decide_v29_bloqueia": furoBB, "furoAW_v27_decide_v28_bloqueia": furoAW, "furoAX_v27_decide_v28_bloqueia": furoAX, "furoAY_v27_decide_v28_bloqueia": furoAY, "furoAT_v26_decide_v27_bloqueia": furoAT, "furoAU_v26_decide_v27_bloqueia": furoAU, "furoAV_v26_decide_v27_bloqueia": furoAV, "furoAQ_v25_decide_v26_bloqueia": furoAQ, "furoAR_v25_decide_v26_bloqueia": furoAR, "furoAS_v25_decide_v26_bloqueia": furoAS, "furoAN_v24_decide_v25_bloqueia": furoAN, "furoAO_v24_decide_v25_bloqueia": furoAO, "furoAP_v24_decide_v25_bloqueia": list(furoAP), "furoAK_v23_decide_v24_bloqueia": furoAK, "furoAL_v23_decide_v24_bloqueia": furoAL, "furoAM_v23_decide_v24_bloqueia": list(furoAM), "furoAH_v22_decide_v23_bloqueia": furoAH, "furoAI_v22_decide_v23_bloqueia": furoAI, "furoAJ_v22_decide_v23_bloqueia": list(furoAJ), "furoAE_v21_decide_v22_bloqueia": furoAE, "furoAF_v21_decide_v22_bloqueia": furoAF, "furoAG_v21_decide_v22_bloqueia": list(furoAG), "furoAB_v20_decide_v21_bloqueia": furoAB, "furoAC_v20_decide_v21_bloqueia": furoAC, "furoAD_v20_decide_v21_bloqueia": list(furoAD), "furoY_v19_decide_v20_bloqueia": furoY,
 "furoZ_v19_decide_v20_bloqueia": furoZ,
 "furoAA_v19_decide_v20_bloqueia": list(furoAA),
 "furoW_v18_decide_v19_bloqueia": furoW,
 "furoX_v18_decide_v19_bloqueia": list(furoX),
 "aplicacao_casos": {k: v["ok"] for k, v in apl.items()},
 "snippet_parse_defaults_zero": True, "guarda_offline": True,
 "v11_a_v18_funcoes_via_ast_hash_conferido": True}
out = {"snippet_sha256": sha, "centro": [0.0, 0.415, 0.093], "sigma": [SX, SY], "doses_nascem": [0.0, 0.0],
 "caixa_y": [0.330, 0.500], "x_max": X_MAX,
 "furos_v29": {"BC_vista_contraria3": "folha v29 vista declarada + aerea/zenital/nadir/plongee/contraplongee/rasante/escorco/enviesada/desalinhada/inclinada decidia; v30 bloqueia (barriga frontal afastada legivel titjob, render que nao mostra a parte nao conta, Lucas 17:22-17:26)", "BD_roupa_sinonima4": "folha v29 vista declarada + camiseta/agasalho/capa/manta/cobertor/lencol/toalha/fralda/ceroula/anagua/bustier/moleton decidia; v30 bloqueia (sem roupa de verdade, casaco body_010 oculto so excecao Lucas rotulada)", "BE_ilegivel_oclusao4": "folha v29 vista declarada + suja/empoeirada/tremida/sacudida/ondulada/baixaqualidade/comprimida/artefato/ruido/chuvisco/fantasma decidia; v30 bloqueia (vista legivel afastada mostrando a parte)", "_v28_AZBABB_preservados": {"AZ_vista_contraria2": "folha v28 vista declarada + posterior/dorsal/obliqua/detras/verso/reverso/avesso decidia; v29 bloqueia (barriga frontal afastada legivel titjob, render que nao mostra a parte nao conta, Lucas 17:22-17:26)", "BA_roupa_sinonima3": "folha v28 vista declarada + vestimenta/indumentaria/farda/paleto/hoodie/cardigan/sueter/parka/kimono/canga/tanga/cueca/robe/penhoar/babydoll/espartilho/corset/bodysuit decidia; v29 bloqueia (sem roupa de verdade, casaco body_010 oculto so excecao Lucas rotulada)", "BB_ilegivel_oclusao3": "folha v28 vista declarada + nebulosa/fosca/lavada/ruidosa/serrilhada/manchada/distorcida/tampada/vedada decidia; v29 bloqueia (vista legivel afastada mostrando a parte)", "_v27_AWAXAY_preservados":  {"AW_vista_contraria": "folha v27 vista declarada + costas/traseira/lateral/perfil/diagonal/tresquartos/angulada/virada decidia; v28 bloqueia (barriga frontal afastada legivel titjob, render que nao mostra a parte nao conta, Lucas 17:22-17:26)", "AX_roupa_sinonima2": "folha v27 vista declarada + macacao/onesie/top/traje/fantasia/gorro/luva/meia/cinto/manto/tunica/quimono/collant/legging/bermuda/avental/jaleco/terno/uniforme/cachecol decidia; v28 bloqueia (sem roupa de verdade, casaco body_010 oculto so excecao Lucas rotulada)", "AY_ilegivel_oclusao_longe2": "folha v27 vista declarada + turva/embacada/pixelada/granulada/cortada/truncada/sombreada/contraluz/estourada/opaca/longe/distante/remota decidia; v28 bloqueia (vista legivel afastada mostrando a parte)", "_v26_ATAUAV_preservados": {"AT_declaracao_negada": "folha v26 com semfrontal/naoafastada/sembarriga/semtitjob/naov30/v30ausente/naosemequivalente decidia (token exigido presente mas negado); v27 bloqueia negacao de frontal/afastada/barriga/titjob/v30/semequivalente, semcasaco/semroupa/semequivalente preservados", "AU_roupa_sinonima": "folha v26 vista declarada + saia/calcinha/sutia/manga/dress/panties/blazer/sobretudo/capuz/casaca/jaquetinha/colete/moletom/pijama/camisola/lingerie/biquini/shorts/blusa/camisa/regata/calca decidia; v27 bloqueia sinonimo de roupa (sem roupa de verdade, casaco body_010 oculto so excecao Lucas rotulada)", "AV_ilegivel_close_longe_demais": "folha v26 vista declarada + close/colada/junto/grudada/ilegivel/escura/sombra/apagada/semluz/minuscula/afastadademais/muitolonge/longedemais/distantedemais decidia; v27 bloqueia (vista legivel afastada, render que nao mostra a parte nao conta)", "_v25_AQARAS_preservados": {"AQ_folha_sem_vista_declarada": "folha v25 generica folha_final/frontal/afastada/barriga/titjob/semcasaco isolados decidiam sem provar vista de julgamento; v26 basename compacto contem frontal+afastada+barriga+titjob+semcasaco (Lucas 17:25)", "AR_casaco_perto_contraditorio": "vista declarada + comcasaco/jaqueta/perto/proxima/encostada decidia na v25; v26 bloqueia apos remover semcasaco", "AS_sem_v30_semequivalente": "vista declarada sem v30 nem semequivalente decidia na v25; v26 exige v30|semequivalente", "_v24_ANAOAP_preservados": {"AN_side_x_lado_inner_outer": "side v24 so incompatível com centro/mirror: breast_side_l/hair_side_left/eye_side_r/breast_side_inner/hair_side_outer/breastl_side visiveis decidiam; v25 side incompatível com lado e inner/outer (sozinho e side+front/upper/base preservados)", "AO_folha_zoom_espelhada_detalhe_reduzida": "folha v24 deixava folha_zoom/espelhada/invertida/girada/detalhe/macro/reduzida/pequena/esticada/deformada_final decidirem; v25 basename compacto sem zoom/espelhada/invertida/girada/rotacionada/flipped/mirrored/detalhe/detail/macro/reduzida/pequena/esticada/deformada/achatada (inteira/completa preservados)", "AP_dup_digito_meio": "fold v24 deixava breast_l+breast2_l/eye_r+eye2_r/hair_front+hair2_front/hair_001+hair_002_001/breast_l_001+breast_l_002_001 decidirem; v25 remover digito no meio ou grupo numerico nao-final que reproduz outro no bloqueia (breast2_l sozinho, hair_002_003, breast_l_002+breast_l_003 preservados)", "_v23_AKALAM_preservados": {"AK_mirror_x_posicao_centro_x_inner_outer": "mirror v23 so incompatível com lado/centro/side e centro livre com inner/outer: breast_mirror_front/hair_mirror_upper/eye_mirror_inner/breast_mirror_base/breast_center_inner/hair_middle_outer visiveis decidiam; v24 mirror incompatível com qualquer outro qualificador posicional, centro incompatível com inner/outer (sozinhos, hair_mirror_mesh, front/upper+centro, centro+base/tip preservados)", "AL_folha_blur_lowres_miniatura_closeup": "folha v23 deixava folha_blur/desfocada/lowres/miniatura/ampliada/closeup/metade_final decidirem; v24 basename compacto sem blur/desfocada/desfocado/lowres/miniatura/ampliada/ampliado/closeup/metade (semroupa/descoberta/ladoalado preservados)", "AM_dup_digito_concatenado_base_presente": "fold v23 deixava breast_l+breast_l2/eye+eye2/breast+breast2/spine+spine2/hair_front+hair_front2/eye_r+eyer2 decidirem; v24 par base/base+digitos concatenados bloqueia (breast_l2 sozinho, breast_l_001+breast_l_002 preservados)", "_v22_AHAIAJ_preservados": {"AH_centro_mirror_x_lado": "eixos v22 nao cruzavam centro x lado nem mirror x lado/centro: breast_center_r/hair_middle_left/breast_centre_left/breast_mirror_l/eye_mirror_right/breast_side_mirror visiveis decidiam (hair_center_side ja bloqueava); v23 centro incompativel com lado, mirror incompativel com lado/centro/side (sozinhos e front/upper+centro preservados)", "AI_folha_tapada_sozinha_crop_montagem": "folha v22 deixava folha_tapada/escondida/coberta/roupa/sozinha/single/crop/recorte/montagem/colagem/editada/thumbnail_final decidirem; v23 basename compacto sem tapada/escondida/coberta/roupa/sozinha/single/crop/recorte/montagem/colagem/editada/filtrada/thumbnail (descoberta/semroupa/nude preservados)", "AJ_dup_sufixo_numerico_base_presente": "fold v22 deixava breast_l+breast_l_001/breast_left_001/hair_front_001/eye_r_001/hair_mesh_001/spine+spine_001/hair+hair_001/breast+breast_001 decidirem; v23 par base/base+separador+digitos bloqueia (breast_l_001+breast_l_002, hair_001+hair_002 preservados)", "_v21_AEAFAG_preservados": {"AE_qualificador_embutido": "gramatica v21 so contava token separado: breastl_r/eyer_l/hairl_right/breastl_left/breast_base_tip visiveis decidiam; v22 embutido conta no eixo + eixo base/tip", "AF_folha_vestida_isolada_semv30": "folha v21 deixava folha_vestida/comroupa/dressed/clothed/isolada/semv30/censurada/borrada_final decidirem; v22 basename compacto sem esses", "AG_fold_separador_blender": "fold v21 deixava hair_001.001/breast_l.001/hair_001_001 + original decidirem; v22 strip .NNN + grupo numerico repetido"}, "_v20_ABACAD_preservados": {"AB_lados_contraditorios": "gramatica v20 aceitava breast_l_r/breast_left_right/eye_l_r/hair_front_back/breast_l_l visiveis; v21 um qualificador por eixo, nenhum repetido", "AC_folha_invisible_wip_parcial": "folha v20 deixava folha_invisible/wip/scratch/temp/parcial/provisoria/preview/sample/demo/ghost_final decidirem; v21 basename compacto sem invisible/wip/scratch/temp/parcial/provisoria/preview/sample/demo/ghost/exemplo/incompleta", "AD_fold_plural_irregular_lr_concatenado": "fold v20 deixava tooth_001+teeth_001/breastl+breast_left/eyer+eye_right/hairl_001+hair_left_001 decidirem; v21 fold teeth->tooth/feet->foot + l/r concatenado apos haste conhecida (+tokens ordenados)", "_v19_YZAA_preservados": {"Y_no_composto_2a_haste": "gramatica v19 aceitava hand_breast/finger_breast/arm_breast/eye_breast/foot_chest/hand_hip visiveis; v20 resto so qualif posicional/mesh cabeca",
              "Z_folha_debug_teste_old_nobody": "folha v19 deixava folha_debug/teste/old/prev/nobody/bodyoff/hide/mock/proto_final decidirem; v20 basename compacto sem debug/dbg/teste/test/tmp/draft/rascunho/old/legacy/backup/copia/copy/nobody/bodyoff/hide/invisivel/mock/fake/proto nem token prev*",
              "AA_fold_sinonimo_plural_borda_inicial": "fold v19 deixava breast_l+breast_left/eye_r+eye_right/hairs_001+hair_001/hair_center+hair_centre decidirem; v20 fold sinonimo+plural (borda inicial ja bloqueava, defesa mantida)",
              "_v18_VWX_preservados": {"V_qualificador_acessorio_generico": "QUALIF v18 com chain/link/pair+genericos main/sub/part/segment/helper/ctrl/geo/node e mesh irrestrito deixava neck_chain/wrist_chain/ear_pair/chest_main/hip_part/chest_ctrl/chest_mesh/hip_mesh/head_mesh visiveis decidirem; v19 qualificadores so posicionais anatomicos e mesh so cabeca/cabelo",
              "W_folha_diag_ref_sem_body_concatenada": "token exato diag/v2 da v18 deixava folha_diag2_final/folha_diagfinal/folha_ref_final/folha_v2final/folha_sem_body010/folha_body010_oculto/folha_antiga_final decidirem; v19 basename compacto sem diag/ref/v2/body010/sembody/semcorpo/ocult/hidden/antiga/velha/anterior/previa",
              "X_fold_nao_canonico": "fold caixa/separador da v18 deixava hair001/hair_01/hair_1/hair_001_/hair_001- + hair_001 decidirem; v19 fold canonico fronteira letra-digito+zeros+borda e nenhum no terminando em separador"}}}}}}}}}}},
 "validar_aplicacao_v30": apl, "checks": checks,
 "preflight_base_final": "trio fechado RELATORIO/MANIFESTO/DONE hash integral+folha propria+manifesto conferivel+fila livre+GLB unico origem (sha declarado) -> guarda.json do snapshot com sha declarado + versoes_mais_novas -> reimport/mtime -> ler nomes reais dos nos do GLB unico (nos_glb_sha256 = sha do GLB lido; nos_lista_sha256 = sha canonico da lista extraida, distinto das demais identidades) -> hide so dress_001*+panties_001* canonicos == nos de roupa reais, todo no fora do hide na gramatica v30 (haste exata+qualificadores posicionais sem 2a haste nem lados contraditorios/repetidos nem qualificador embutido contraditorio nem base/tip nem centro/mirror x lado nem mirror x posicao/centro x inner-outer nem side x lado/inner-outer, mesh so cabeca/cabelo; nome legitimo fora dela revisa a gramatica contra o observado, nunca afrouxando no escuro), exatamente um body_010* presente nunca oculto, nos sem duplicata sob fold canonico+sinonimo/plural+plural-irregular/l-r-concatenado+separador-nao-canonico/sufixo-Blender/sufixo-numerico-sobre-base/digito-concatenado-sobre-base/digito-ou-grupo-numerico-no-meio nem borda de separador -> centro re-medido ancora triangulo+baricentricas -> variantes antes/fill10/fill10+flat0,5 barriga frontal afastada legivel titjob sem casaco cobrindo (zoom so complemento) sem roupa de verdade V30 lado a lado mesma pose/enquadramento ou sem equivalente declarado, folha nova arquivada em circulo-...-v30/sheets/ sem marcador diag/ref/v2/sem-body/oculto/antiga/debug/teste/old/prev/nobody/bodyoff/hide/mock/proto/invisible/wip/scratch/temp/parcial/provisoria/preview/sample/demo/ghost/vestida/comroupa/isolada/semv30/censurada/borrada/tapada/escondida/coberta/roupa/sozinha/crop/recorte/montagem/editada/thumbnail/blur/desfocada/lowres/miniatura/ampliada/closeup/metade/zoom/espelhada/invertida/girada/detalhe/macro/reduzida/pequena/esticada/deformada (folha_arquivo_sha256 = sha do arquivo) -> metricas schema exato + aplicacao(sigma+alvo, obrigatoria FILL/REJEITAR) -> decidir_v30(metricas, sha_glb, sha_folha, sha_guarda, versoes_mais_novas, nos_reais_glb, folha_path, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256) num passo so -> olhar folha -> Lucas/PC/S25",
 "veredito": "Offline: decidir_v30 fecha vista contraria 3, roupa sinonima 4 e ilegivel/oclusao 4 da v29 (correcao Lucas 17:22-17:26) sem afrouxar; grade/casos/fronteiras v29 preservados; nenhuma dose/render/compilacao com guarda offline."}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/decisao_v30.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
shutil.copyfile(src, BASE / "out/navel_mask_uniforms.gdshaderinc")
contrato = f"""# Contrato v30 — circulo preto barriga titjob: folha declara vista de julgamento sem negacao, sem roupa sinonima, legivel (barriga frontal afastada titjob semcasaco + v30/semequivalente) (offline)

v30 fecha BC/BD/BE da v29: vista contraria 3 aerea/zenital/nadir/plongee/rasante/escorco/enviesada/desalinhada/inclinada, roupa sinonima 4 camiseta/agasalho/capa/manta/cobertor/lencol/toalha/fralda/ceroula/anagua/bustier/moleton, ilegivel 4 suja/empoeirada/tremida/sacudida/ondulada/baixaqualidade/comprimida/artefato/ruido/chuvisco/fantasma bloqueiam; camadas v11-v29 preservadas.\n
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
Validacao SEM ROUPA de verdade, casaco oculto quando julgamento Lucas declarar; vista legivel afastada mostrando a parte (barriga frontal afastada titjob sem casaco cobrindo, zoom so complemento, render que nao mostra a parte nao conta); V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado/pre-tL, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto/nadegas-domo nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
corpo-unificado/barriga/squeeze versoes mais novas fechado
RELATORIO/MANIFESTO/DONE hash integral + folha propria + manifesto conferivel
+ fila livre + GLB unico origem/nos reais/hash integral + hide exato nomes
reais GLB; senao offline declarar sem render.
Hide normativo: so `dress_001*`+`panties_001*`, nunca `body_010*`; excecao de
julgamento Lucas rotulada a parte (DIAG com body_010 oculto nao e normativa).

## decidir_v30 (scripts/decisao_v30.py, out/decisao_v30.json)
Furo V da v18: QUALIF com chain/link/pair+genericos main/sub/part/segment/
helper/ctrl/geo/node e mesh irrestrito — neck_chain/wrist_chain/ear_pair/
chest_main/hip_part/chest_ctrl/chest_mesh/hip_mesh/head_mesh visiveis
decidiam. v19: qualificadores so posicionais anatomicos; mesh so
cabeca/cabelo (hair_mesh preservado).
Furo W da v18: token exato diag/v2 — folha_diag2_final/folha_diagfinal/
folha_ref_final/folha_v2final/folha_sem_body010/folha_body010_oculto/
folha_antiga_final decidiam. v19: folha exatamente v19 (v25: exatamente v25), basename compacto
sem diag/ref/v2/body010/sembody/semcorpo/ocult/hidden/antiga/velha/
anterior/previa.
Furo X da v18: fold caixa/separador — hair001/hair_01/hair_1/hair_001_/
hair_001- + hair_001 decidiam. v19: fold canonico (fronteira
letra-digito+zeros+borda), nenhum no terminando em separador.
Furo Y da v19: 2a haste — hand_breast/finger_breast/arm_breast/eye_breast/
foot_chest/hand_hip decidiam. v20: resto so qualif posicional/mesh cabeca.
Furo Z da v19: folha_debug/teste/old/prev/nobody/bodyoff/hide/mock/proto_
final decidia. v20: basename compacto sem esses marcadores nem prev*.
Furo AA da v19: breast_l+breast_left/hairs_001+hair_001 decidiam
(_hair_002 ja bloqueava, defesa mantida). v20: fold sinonimo+plural.
Furo AB da v20: lados contraditorios/repetidos — breast_l_r/breast_left_right/
eye_l_r/hair_front_back/breast_l_l decidiam. v21: um qualificador por eixo.
Furo AC da v20: folha_invisible/wip/scratch/temp/parcial/provisoria/preview/
sample/demo/ghost_final decidia. v21: basename compacto sem esses marcadores.
Furo AD da v20: tooth_001+teeth_001/breastl+breast_left decidiam.
v21: fold teeth->tooth + l/r concatenado apos haste conhecida.
Furo AE da v21: qualificador embutido — breastl_r/breastl_left/
breast_base_tip decidiam. v22: embutido conta no eixo + eixo base/tip.
Furo AF da v21: folha_vestida/comroupa/isolada/semv30/censurada/borrada
decidia. v22: basename compacto sem esses marcadores.
Furo AG da v21: hair_001.001/breast_l.001/hair_001_001 + original
decidiam. v22: strip .NNN final + grupo numerico repetido igual.
Furo AH da v22: centro/mirror x lado — breast_center_r/hair_middle_left/
breast_mirror_l/eye_mirror_right/breast_side_mirror decidiam.
v23: centro incompativel com lado; mirror incompativel com lado/centro/side.
Furo AI da v22: folha_tapada/escondida/coberta/roupa/sozinha/single/crop/
recorte/montagem/colagem/editada/thumbnail_final decidia.
v23: basename compacto sem esses (descoberta/semroupa preservados).
Furo AJ da v22: breast_l+breast_l_001/hair+hair_001/breast+breast_001
decidiam. v23: par base/base+separador+digitos bloqueia.
Furo AK da v23: mirror x posicao/centro x inner-outer — breast_mirror_front/
hair_mirror_upper/breast_center_inner decidiam. v24: mirror so sozinho;
centro sem inner/outer.
Furo AL da v23: folha_blur/desfocada/lowres/miniatura/ampliada/closeup/
metade_final decidia. v24: basename compacto sem esses marcadores.
Furo AM da v23: breast_l+breast_l2/eye+eye2/spine+spine2 decidiam.
v24: par base/base+digitos concatenados bloqueia.
Furo AN da v24: side x lado/inner-outer — breast_side_l/hair_side_left/
breast_side_inner decidiam. v25: side sem lado nem inner/outer.
Furo AO da v24: folha_zoom/espelhada/invertida/girada/detalhe/macro/
reduzida/pequena/esticada/deformada_final decidia. v25: basename compacto
sem esses marcadores.
Furo AP da v24: breast_l+breast2_l/hair_001+hair_002_001 decidiam.
v25: digito/grupo numerico no meio que reproduz outro no bloqueia.
Furo AQ da v25 (Lucas 17:25): folha_final generica decidia sem declarar
vista. v26: basename contem frontal+afastada+barriga+titjob+semcasaco.
Furo AR da v25: vista declarada + comcasaco/jaqueta/perto/proxima decidia.
v26: contradicao bloqueia (semcasaco removido antes).
Furo AS da v25: vista sem v30/semequivalente decidia. v26: exige um dos dois.
Furo AT da v26: declaracao negada semfrontal/naov30/v30ausente decidia.
v27: negacao de frontal/afastada/barriga/titjob/v30/semequivalente bloqueia.
Furo AU da v26: roupa sinonima saia/calcinha/manga/dress/panties decidia.
v27: sinonimo de roupa bloqueia (sem roupa de verdade).
Furo AV da v26: close/colada/ilegivel/escura/afastadademais decidia.
v27: ilegivel/perto/longe-demais bloqueia (vista legivel afastada).
Furo AW da v27: vista contraria costas/traseira/lateral/perfil decidia.
v28: vista contraria bloqueia (render que nao mostra a parte nao conta).
Furo AX da v27: roupa sinonima 2 macacao/onesie/top/traje decidia.
v28: sinonimo de roupa/acessorio bloqueia (sem roupa de verdade).
Furo AY da v27: turva/embacada/cortada/longe/distante decidia.
v28: ilegivel/ocluida/longe bloqueia (vista legivel afastada).
Grade valida 768 = distribuicao v29 {cont}; fronteiras
max_local==0,30 / |peito|==0,5mm / |x|==0,01363 / conferencia 2/2 / hide
sufixo Blender exato / body sufixo / folha v30 vista declarada sem negacao/vista-contraria/roupa-sinonima/ilegivel / gramatica spine+breast+
eyeball+hair_mesh+posicao+embutido legitimo (breastl/eyer)+centro/mirror sozinhos+mirror_mesh/front-centro+side-posicao+folha semroupa/descoberta/ladoalado/inteira-completa+numerico distinto+digito concatenado distinto+digito-meio distinto inclusivas; casos 19/19.
Snippet `{sha[:8]}…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso condicoes finais com
hide/V30; fill10+flat0,5 recentrado seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha propria+manifesto conferivel+fila livre+GLB
unico origem (sha declarado); guarda.json do snapshot com sha declarado +
versoes_mais_novas; reimport/mtime; ler nomes reais dos nos do GLB unico
(nos_glb_sha256 = sha lido; nos_lista_sha256 = sha canonico da lista,
distinto das demais identidades); hide so `dress_001*`+`panties_001*`
canonicos == nos de roupa reais, todo no fora do hide na gramatica v30 sem 2a haste, lados contraditorios, qualificador embutido/base-tip, centro/mirror x lado nem mirror x posicao/centro x inner-outer nem side x lado/inner-outer,
exatamente um `body_010*` presente nunca oculto, sem duplicata sob fold
canonico+sinonimo/plural+plural-irregular/l-r-concatenado+separador-nao-canonico/sufixo-Blender/sufixo-numerico-sobre-base/digito-concatenado-sobre-base/digito-ou-grupo-numerico-no-meio nem borda de separador; centro re-medido; variantes
antes/fill10/fill10+flat0,5; barriga frontal afastada legivel titjob sem
casaco cobrindo (zoom so complemento) + perfil; V30 mesma pose lado a lado
ou sem equivalente declarado; folha nova em v30/sheets/ declarando
frontal+afastada+barriga+titjob+semcasaco+(v30|semequivalente) sem
casaco/jaqueta/perto contraditorio, sem negacao da declaracao, sem roupa sinonima saia/calcinha/manga/dress/panties, sem close/colada/ilegivel/escura/afastadademais, sem vista contraria costas/traseira/lateral/perfil, sem roupa sinonima 2 macacao/onesie/top/traje, sem turva/embacada/cortada/longe/distante e sem marcador sem diag/ref/v2/sem-body/
oculto/antiga/debug/teste/old/prev/nobody/bodyoff/hide/mock/proto/invisible/wip/scratch/temp/parcial/provisoria/preview/sample/demo/ghost/vestida/comroupa/isolada/semv30/censurada/borrada/tapada/escondida/coberta/roupa/sozinha/crop/recorte/montagem/editada/thumbnail/blur/desfocada/lowres/miniatura/ampliada/closeup/metade/zoom/espelhada/invertida/girada/detalhe/macro/reduzida/pequena/esticada/deformada (folha_arquivo_sha256 = sha do arquivo); metricas schema
exato + aplicacao (sigma+alvo exato, obrigatoria p/ FILL e REJEITAR);
`decidir_v30()` num passo so; OLHAR folha; Lucas/PC/S25.
"""
(BASE / "out/contrato_v30.md").write_text(contrato)
print(json.dumps(checks)); print("furos BC/BD/BE fechados:", len(furoBC), len(furoBD), len(furoBE))
