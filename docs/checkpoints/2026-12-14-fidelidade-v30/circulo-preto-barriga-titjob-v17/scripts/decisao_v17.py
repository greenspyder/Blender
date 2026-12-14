"""decidir_v17 (offline, sem Godot) — furos da v16, sem afrouxar.

Furo P (denylist de roupa / no generico / corpo duplicado): a v16 bloqueia
token exato de roupa fora do hide, mas dressmesh/skirtmesh (concatenado),
lingerie/bikini/outfit/garment/blouse/pants/camisola/pijama (sinonimos fora
da lista) e mesh_002/object_003/cube_001 (generico, pode ser roupa sem
nome) VISIVEIS decidem, e body_010+body_010.001 (dois corpos) decidem sem
saber qual corpo foi validado. v17: allowlist — todo no fora do hide tem de
classificar como nao-roupa conhecido (corpo/cabelo/olhos/anatomia/osso/
armature/root...), haste de roupa concatenada/sinonimo bloqueia, desconhecido
bloqueia (fail-closed p/ preflight conferir nomes reais e revisar a
allowlist contra o observado, nunca afrouxando no escuro), exatamente UM
body_010 canonico e nenhum outro no body*.
Furo Q (lista de nos sem amarra de conteudo): a v16 amarra nos_glb_sha256 ao
candidato, mas a lista em si e solta — declarar o sha certo com lista
subset limpa (omitindo o dress_002 real) decide. v17: nos_lista_sha256 ==
sha256 da serializacao canonica da lista declarada (registro da extracao do
preflight; omitir/adicionar no muda o hash e bloqueia).
Furo R (folha v16/v999/nome de referencia): folha_path v>=16 sem teto da v16
aceita folha da frente anterior offline (v16, sem folha nova), folha futura
inexistente (v999) e folha_v2_referencia.png renomeada em sheets/ com sha
novo. v17: folha_path exatamente nesta frente (v17) e basename !=
folha_v2_referencia.png. Semantica v16 preservada no resto (funcoes
v11..v16 reais extraidas por AST das fontes hash-conferidas, sem executar
os scripts nem escrever nas frentes). Snippet copia byte-identica, doses 0."""
import ast, copy, hashlib, itertools, json, math, re, shutil
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
guarda = json.loads((BASE / "out/guarda.json").read_text())
assert guarda["decisao"].startswith("OFFLINE"), "guarda liberou render: redesenhar plano p/ render, nao rodar offline"
v16dir = S / "circulo-preto-barriga-titjob-v16-2026-12-14"
v15dir = S / "circulo-preto-barriga-titjob-v15-2026-12-14"
v14dir = S / "circulo-preto-barriga-titjob-v14-2026-12-14"
v13dir = S / "circulo-preto-barriga-titjob-v13-2026-12-14"
v12dir = S / "circulo-preto-barriga-titjob-v12-2026-12-14"
v11dir = S / "circulo-preto-barriga-titjob-v11-2026-12-14"
src = v16dir / "out/navel_mask_uniforms.gdshaderinc"
sha = hashlib.sha256(src.read_bytes()).hexdigest()
assert sha == "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855", sha
txt = src.read_text()
def uni(nome):
    m = re.search(rf"uniform \w+ {nome} = ([^;]+);", txt); assert m, nome; return m.group(1)
assert uni("navel_fill") == "0.0" and uni("navel_flat") == "0.0"
assert uni("navel_center") == "vec3(0.0, 0.415, 0.093)" and uni("navel_sigma") == "vec2(0.042, 0.050)"
# --- extrai funcoes v11..v16 reais por AST (fontes hash-conferidas) ---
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
         {"validar_aplicacao_v14", "validar_v14", "decidir_v14"}),
        (v15dir, "scripts/decisao_v15.py",
         "374ad5c98b3d3453c3e674d8beeea66bd6c6bbcb1e0eb70647347cce231af6b0",
         {"validar_aplicacao_v15", "validar_v15", "decidir_v15"}),
        (v16dir, "scripts/decisao_v16.py",
         "899ffe2d6cfbcbf3be9a13556fc9cf0f555b0ede7c1d08f75dc2efb5f5153386",
         {"validar_aplicacao_v16", "validar_v16", "decidir_v16"})]:
    py = d / fn
    assert hashlib.sha256(py.read_bytes()).hexdigest() == esperado, fn
    tree = ast.parse(py.read_text())
    achadas = set()
    for node in tree.body:
        if isinstance(node, ast.Assign) and len(node.targets) == 1 \
                and isinstance(node.targets[0], ast.Name) \
                and (node.targets[0].id.startswith("CHAVES_")
                     or node.targets[0].id in ("HIDE_RE", "FRAME_RE", "SEG_RE",
                                                "GLB_BASE_RE", "FOLHA_PATH_RE", "NO_RE",
                                                "BODY_RE", "FOLHA_PATH_RE16", "FOLHA_V2_SHA",
                                                "ROUPA_TOKENS")):
            exec(compile(ast.Module(body=[node], type_ignores=[]), str(py), "exec"), ns)
        if isinstance(node, ast.FunctionDef) and node.name in queridas:
            exec(compile(ast.Module(body=[node], type_ignores=[]), str(py), "exec"), ns)
            achadas.add(node.name)
    assert achadas == queridas, (fn, achadas)
decidir_v16, validar_aplicacao_v16 = ns["decidir_v16"], ns["validar_aplicacao_v16"]
BODY_RE, ROUPA_TOKENS = ns["BODY_RE"], ns["ROUPA_TOKENS"]

# NO_RE/BODY_RE/FOLHA_V2_SHA/ROUPA_TOKENS vem da v16 via AST (hash-conferido)
FOLHA_PATH_RE17 = re.compile(
    r"circulo-preto-barriga-titjob-v17-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")
# haste de roupa: substring em qualquer run alfabetico (concatenado/sinonimo)
ROUPA_HASTES = {"dress", "panties", "panty", "skirt", "saia", "vestido",
                "calcinha", "cloth", "roupa", "shirt", "blusa", "blouse",
                "lingerie", "bikini", "outfit", "garment", "apparel",
                "camisola", "pijama", "pajama", "swimsuit", "costume",
                "uniform", "robe", "gown", "jeans", "shorts", "calca",
                "pants", "trouser", "legging", "stocking", "meia", "shoe",
                "sweater", "jacket", "hoodie", "tanktop", "underwear",
                "sutia", "wear", "handbag", "backpack", "necklace", "bracelet",
                "earring", "accessory", "acessorio"}
# allowlist nao-roupa: run alfabetico comeca com haste conhecida
NAO_ROUPA_HASTES = ("hair", "eye", "eyebrow", "eyelash", "teeth", "tooth",
                    "tongue", "mouth", "lip", "nose", "ear", "head", "neck",
                    "spine", "chest", "torso", "pelvis", "hip", "shoulder",
                    "arm", "forearm", "elbow", "wrist", "hand", "finger",
                    "thumb", "thigh", "knee", "shin", "calf", "ankle",
                    "foot", "toe", "breast", "buttock", "belly", "navel",
                    "skin", "bone", "armature", "skeleton", "root", "penis",
                    "testicle", "balls", "face", "jaw", "cheek", "chin")

def _nos_lista_sha(nos):
    return hashlib.sha256(json.dumps(sorted(nos), separators=(",", ":"),
                                     ensure_ascii=True).encode()).hexdigest()

def validar_aplicacao_v17(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v16(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)

def validar_v17(m, nos_reais_glb, folha_path, nos_lista_sha256):
    if not isinstance(nos_reais_glb, (list, tuple)) or not nos_reais_glb \
            or any(not isinstance(n, str) for n in nos_reais_glb):
        return {"ok": False, "motivo": f"nos_reais_glb {nos_reais_glb!r} invalida"}
    if nos_lista_sha256 != _nos_lista_sha(list(nos_reais_glb)) \
            or not SHA_RE.fullmatch(nos_lista_sha256 or ""):
        return {"ok": False, "motivo": "nos_lista_sha256 != sha canonico da lista declarada; lista subset/fabricada (omitindo no real do GLB) nao prova hide nem corpo"}
    if not FOLHA_PATH_RE17.fullmatch(folha_path or "") \
            or (folha_path or "").endswith("/folha_v2_referencia.png"):
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v17-2026-12-14/sheets/*.png ou com nome da referencia v2; folha de frente anterior/futura/referencia nao decide dose nem dispensa"}
    corpos = [n for n in nos_reais_glb if BODY_RE.fullmatch(n)]
    if len(corpos) != 1:
        return {"ok": False, "motivo": f"body_010 canonico n={len(corpos)} {corpos}; exatamente um corpo (dois corpos = nao se sabe qual foi validado; nunca ocultar body_010*)"}
    hide = set(m.get("hide_lista") or [])
    for n in nos_reais_glb:
        if n in hide or BODY_RE.fullmatch(n):
            continue
        runs = [r for r in re.split(r"[^A-Za-z]+", n.lower()) if r]
        if "body" in runs:
            return {"ok": False, "motivo": f"no body* nao-canonico {n!r} visivel; segundo corpo/malha de corpo fora do body_010 unico"}
        if any(r in ROUPA_TOKENS or any(h in r for h in ROUPA_HASTES) for r in runs):
            return {"ok": False, "motivo": f"no de roupa fora do hide {n!r} (concatenado/sinonimo: dressmesh/lingerie/bikini/outfit...); hide normativo so dress_001*+panties_001*"}
        if not runs or not runs[0].startswith(NAO_ROUPA_HASTES):
            return {"ok": False, "motivo": f"no desconhecido/generico {n!r} fora do hide nao classifica como nao-roupa (mesh/object/cube pode ser roupa sem nome); allowlist fail-closed, preflight confere nomes reais"}
    return {"ok": True, "motivo": "lista de nos amarrada por sha canonico, folha exatamente v17 sem nome de referencia, corpo unico, todo no fora do hide classificado nao-roupa"}

def decidir_v17(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path,
                nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    d16 = decidir_v16(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb,
                      folha_path, nos_glb_sha256, folha_arquivo_sha256)
    if d16["decisao"].startswith("BLOQUEADO"):
        return d16
    s = validar_v17(m, nos_reais_glb, folha_path, nos_lista_sha256)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d16["decisao"], "motivo": d16["motivo"] + "; v17: " + s["motivo"]}

# --- provas dos furos v16 (funcoes v16 reais via AST) ---
rem = [0.0, 0.415, 0.093]
CAND, FOLHA = "a" * 64, "c" * 64
GUARDA_SHA = hashlib.sha256(b"guarda-snapshot-declarado-v17").hexdigest()
HIDE_OK = ["dress_001", "panties_001"]
NOS_OK = ["body_010", "dress_001", "panties_001", "hair_001"]
FOLHA_PATH = "circulo-preto-barriga-titjob-v17-2026-12-14/sheets/folha_final.png"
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
def D16(m, nos=NOS_OK, fp=FOLHA_PATH):
    return decidir_v16(m, CAND, FOLHA, GUARDA_SHA, VERSOES, nos, fp, CAND, FOLHA)["decisao"]
def D17(m, nos=NOS_OK, fp=FOLHA_PATH, lista_sha=None):
    return decidir_v17(m, CAND, FOLHA, GUARDA_SHA, VERSOES, nos, fp, CAND, FOLHA,
                       _nos_lista_sha(list(nos)) if lista_sha is None else lista_sha)["decisao"]
# furo P: denylist token exato / generico / corpo duplicado
furoP = {
 "dressmesh": NOS_OK + ["dressmesh_001"],
 "skirtmesh": NOS_OK + ["skirtmesh"],
 "lingerie": NOS_OK + ["lingerie_001"],
 "bikini": NOS_OK + ["bikini_001"],
 "outfit": NOS_OK + ["outfit_001"],
 "garment": NOS_OK + ["garment_001"],
 "blouse": NOS_OK + ["blouse_001"],
 "pants": NOS_OK + ["pants_001"],
 "camisola": NOS_OK + ["camisola_001"],
 "pijama": NOS_OK + ["pijama_001"],
 "mesh_generico": NOS_OK + ["mesh_002"],
 "object_generico": NOS_OK + ["object_003"],
 "cube_generico": NOS_OK + ["cube_001"],
 "dois_corpos": NOS_OK + ["body_010.001"],
 "body_011": NOS_OK + ["body_011"],
 "liso_mesh_generico": None,
}
for k, nos in furoP.items():
    if nos is None:
        assert D16(base, nos=NOS_OK + ["mesh_002"]) == "NENHUMA_DOSE", k
        assert D17(base, nos=NOS_OK + ["mesh_002"]).startswith("BLOQUEADO"), k
        continue
    assert D16(reap, nos=nos) == "FILL10_FLAT05", (k, D16(reap, nos=nos))
    assert D17(reap, nos=nos).startswith("BLOQUEADO"), (k, D17(reap, nos=nos))
# furo Q: lista de nos sem amarra (subset limpa com sha do GLB certo)
furoQ = {
 "subset_omitindo_dress_002": _nos_lista_sha(NOS_OK + ["dress_002"]),
 "lista_sha_errado": "b" * 64,
 "lista_sem_sha": "",
 "lista_sha_none": None,
}
for k, ls in furoQ.items():
    assert D16(reap) == "FILL10_FLAT05", k
    got = decidir_v17(reap, CAND, FOLHA, GUARDA_SHA, VERSOES, NOS_OK, FOLHA_PATH,
                      CAND, FOLHA, ls)["decisao"]
    assert got.startswith("BLOQUEADO"), (k, got)
assert D17(base, lista_sha=_nos_lista_sha(NOS_OK + ["dress_002"])).startswith("BLOQUEADO")
# furo R: folha v16 / futura / nome de referencia
furoR = {
 "folha_v16": "circulo-preto-barriga-titjob-v16-2026-12-14/sheets/folha_final.png",
 "folha_v18_futura": "circulo-preto-barriga-titjob-v18-2026-12-14/sheets/folha_final.png",
 "folha_v999": "circulo-preto-barriga-titjob-v999-2026-12-14/sheets/folha_final.png",
 "folha_nome_referencia": "circulo-preto-barriga-titjob-v17-2026-12-14/sheets/folha_v2_referencia.png",
}
for k, fp in furoR.items():
    assert D16(reap, fp=fp) == "FILL10_FLAT05", (k, D16(reap, fp=fp))
    assert D17(reap, fp=fp).startswith("BLOQUEADO"), k
assert D17(base, fp=furoR["folha_v16"]).startswith("BLOQUEADO")
# casos v16 preservados (com lista amarrada + folha v17)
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
    assert D17(m) == esp, (k, D17(m))
def _path(p): return dict(reap, guarda_evidencia=dict(EV_OK, glb_unico={"path": p, "sha256": CAND}))
front = {"max_local_0,30": D17(dict(reap, max_local_fill10_flat05=0.30)),
 "max_local_0,300001": D17(dict(reap, max_local_fill10_flat05=0.300001)),
 "peito_+0,5": D17(dict(reap, peito_disp_mm=0.5)),
 "peito_0,500001": D17(dict(reap, peito_disp_mm=0.500001)),
 "x_0,01363": D17(dict(reap, aplicacao=dict(AP_OK, centro=[X_MAX, 0.415, 0.093],
                                                    centro_remedido=[X_MAX, 0.415, 0.093]))),
 "x_0,013631": D17(dict(reap, aplicacao=dict(AP_OK, centro=[0.013631, 0.415, 0.093],
                                                     centro_remedido=[0.013631, 0.415, 0.093]))),
 "conferencia_2de2": D17(dict(reap, guarda_evidencia=dict(EV_OK, trio={
     k: dict(v, manifesto_conferencia="2/2") for k, v in _trio(99).items()}))),
 "hide_sufixo_blender_exato_ok": D17(
     dict(reap, hide_lista=["dress_001.001", "panties_001_2"]),
     nos=["body_010", "dress_001.001", "panties_001_2"]),
 "body_sufixo_ok": D17(reap, nos=["body_010.001", "dress_001", "panties_001", "eyes_001"]),
 "folha_v17_ok": D17(reap),
 "folha_v16_bloqueia": D17(reap, fp=furoR["folha_v16"]),
 "allowlist_spine_breast_ok": D17(reap, nos=NOS_OK + ["spine_001", "breast_l"]),
 "path_subdir_ok": D17(_path("corpo-unificado-v99-2026-12-14/proj/sub.dir/unificado_v2.glb"))}
assert front == {"max_local_0,30": "FILL10_FLAT05", "max_local_0,300001": "REJEITAR_DOSE",
 "peito_+0,5": "FILL10_FLAT05", "peito_0,500001": "REJEITAR_DOSE",
 "x_0,01363": "FILL10_FLAT05", "x_0,013631": "BLOQUEADO_APLICACAO",
 "conferencia_2de2": "FILL10_FLAT05", "hide_sufixo_blender_exato_ok": "FILL10_FLAT05",
 "body_sufixo_ok": "FILL10_FLAT05",
 "folha_v17_ok": "FILL10_FLAT05", "folha_v16_bloqueia": "BLOQUEADO_IDENTIDADE",
 "allowlist_spine_breast_ok": "FILL10_FLAT05",
 "path_subdir_ok": "FILL10_FLAT05"}, front
# grade 768 valida = distribuicao v16; variantes ruins nunca terminais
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
                d = D17(m); n += 1; cont[d] = cont.get(d, 0) + 1
                if d in ("FILL10_FLAT05", "NENHUMA_DOSE"):
                    assert trio_f and fila and glb and hide
                ruins = [(m, NOS_OK + ["dressmesh_001"], FOLHA_PATH, None),
                         (m, NOS_OK, FOLHA_PATH, "b" * 64),
                         (m, NOS_OK, furoR["folha_v16"], None),
                         (_sem(m, "aplicacao"), NOS_OK, FOLHA_PATH, None)]
                for i, (bad, nos, fp, ls) in enumerate(ruins):
                    db = D17(bad, nos=nos, fp=fp, lista_sha=ls)
                    cont_bad[db] = cont_bad.get(db, 0) + 1
                    if i < 3:
                        assert db not in ("FILL10_FLAT05", "NENHUMA_DOSE", "REJEITAR_DOSE"), db
                    else:
                        assert db not in ("FILL10_FLAT05", "REJEITAR_DOSE"), db
assert n == 768 and cont == {"NENHUMA_DOSE": 12, "FILL10_FLAT05": 6, "REJEITAR_DOSE": 6,
 "BLOQUEADO_INCONSISTENTE": 384, "BLOQUEADO_GUARDA": 360}, cont
apl = {"exata": validar_aplicacao_v17(0.010, 0.5, rem, rem, [SX, SY], alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "sigma_none": validar_aplicacao_v17(0.010, 0.5, rem, rem, None, alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "sem_alvo": validar_aplicacao_v17(0.010, 0.5, rem, rem, [SX, SY])}
assert apl["exata"]["ok"] and not apl["sigma_none"]["ok"] and not apl["sem_alvo"]["ok"]
checks = {"casos": f"{len(casos)}/{len(casos)}", "fronteiras_inclusivas": front, "grade_exaustiva_n": n,
 "grade_distribuicao_v17": cont, "grade_variantes_ruins": cont_bad,
 "furoP_v16_decide_v17_bloqueia": list(furoP),
 "furoQ_v16_decide_v17_bloqueia": list(furoQ),
 "furoR_v16_decide_v17_bloqueia": list(furoR),
 "aplicacao_casos": {k: v["ok"] for k, v in apl.items()},
 "snippet_parse_defaults_zero": True, "guarda_offline": True,
 "v11_v12_v13_v14_v15_v16_funcoes_via_ast_hash_conferido": True}
out = {"snippet_sha256": sha, "centro": [0.0, 0.415, 0.093], "sigma": [SX, SY], "doses_nascem": [0.0, 0.0],
 "caixa_y": [0.330, 0.500], "x_max": X_MAX,
 "furos_v16": {"P_denylist_generico_dois_corpos": "token exato de roupa ignorava dressmesh/lingerie/bikini/outfit/garment/blouse/pants/camisola/pijama e mesh/object/cube genericos visiveis, e body_010+body_010.001 decidiam; v17 allowlist nao-roupa fora do hide, haste de roupa concatenada/sinonimo bloqueia, desconhecido bloqueia, exatamente um body_010 e nenhum outro body*",
              "Q_lista_nos_sem_amarra": "nos_glb_sha256 certo com lista subset limpa omitindo no real decidia; v17 nos_lista_sha256 == sha canonico da lista declarada (registro da extracao)",
              "R_folha_v16_futura_referencia": "folha v>=16 sem teto aceitava v16 offline, v999 futura e folha_v2_referencia.png renomeada; v17 folha exatamente v17 e basename != folha_v2_referencia.png"},
 "validar_aplicacao_v17": apl, "checks": checks,
 "preflight_base_final": "trio fechado RELATORIO/MANIFESTO/DONE hash integral+folha+fila livre+GLB unico (sha declarado) -> guarda.json do snapshot com sha declarado + versoes_mais_novas -> reimport/mtime -> ler nomes reais dos nos do GLB unico (nos_glb_sha256 = sha do GLB lido; nos_lista_sha256 = sha canonico da lista extraida) -> hide so dress_001*+panties_001* canonicos == nos de roupa reais, todo no fora do hide classificado nao-roupa na allowlist, exatamente um body_010* presente nunca oculto -> centro re-medido ancora triangulo+baricentricas -> variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil sem roupa V30 lado a lado mesma pose/enquadramento ou sem equivalente declarado, folha nova arquivada em circulo-...-v17/sheets/ (folha_arquivo_sha256 = sha do arquivo) -> metricas schema exato + aplicacao(sigma+alvo, obrigatoria FILL/REJEITAR) -> decidir_v17(metricas, sha_glb, sha_folha, sha_guarda, versoes_mais_novas, nos_reais_glb, folha_path, nos_glb_sha256, folha_arquivo_sha256, nos_lista_sha256) num passo so -> olhar folha -> Lucas/PC/S25",
 "veredito": "Offline: decidir_v17 fecha denylist/generico/dois-corpos, lista de nos sem amarra e folha v16/futura/referencia da v16 sem afrouxar; grade/casos/fronteiras v16 preservados; nenhuma dose/render/compilacao com guarda offline."}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/decisao_v17.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
shutil.copyfile(src, BASE / "out/navel_mask_uniforms.gdshaderinc")
contrato = f"""# Contrato v17 — circulo preto barriga titjob: allowlist de nos + lista amarrada + folha v17 (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL fora, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
corpo-unificado/barriga/squeeze versoes mais novas fechado
RELATORIO/MANIFESTO/DONE hash integral + folha + fila livre + GLB unico
origem + hide exato nomes reais GLB; senao offline declarar sem render.
Hide normativo: so `dress_001*`+`panties_001*`, nunca `body_010*` (DIAG com
body_010 oculto nao e validacao normativa).

## decidir_v17 (scripts/decisao_v17.py, out/decisao_v17.json)
Furo P da v16: denylist token exato — dressmesh/lingerie/bikini/outfit/
garment/blouse/pants/camisola/pijama e mesh/object/cube genericos visiveis
decidiam; body_010+body_010.001 (dois corpos) decidiam.
v17: allowlist nao-roupa fora do hide, haste de roupa bloqueia, desconhecido
bloqueia (fail-closed), exatamente um body_010, nenhum outro body*.
Furo Q da v16: lista de nos solta — sha do GLB certo com lista subset limpa
omitindo no real decidia. v17: `nos_lista_sha256` == sha canonico da lista.
Furo R da v16: folha v>=16 sem teto — v16 offline, v999 futura e
folha_v2_referencia.png renomeada decidiam. v17: folha exatamente v17,
basename != folha_v2_referencia.png.
Grade valida 768 = distribuicao v16 {cont}; fronteiras
max_local==0,30 / |peito|==0,5mm / |x|==0,01363 / conferencia 2/2 / hide
sufixo Blender exato / body sufixo / folha v17 / allowlist spine+breast
inclusivas; casos 19/19.
Snippet `{sha[:8]}…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso condicoes finais com
hide/V30; fill10+flat0,5 recentrado seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha+fila livre+GLB unico (sha declarado);
guarda.json do snapshot com sha declarado + versoes_mais_novas; reimport/
mtime; ler nomes reais dos nos do GLB unico (nos_glb_sha256 = sha lido;
nos_lista_sha256 = sha canonico da lista extraida); hide so
`dress_001*`+`panties_001*` canonicos == nos de roupa reais, todo no fora do
hide classificado nao-roupa, exatamente um `body_010*` presente nunca
oculto; centro re-medido; variantes antes/fill10/fill10+flat0,5;
frontal/zoom/perfil; V30 lado a lado ou sem equivalente declarado; folha
nova em v17/sheets/ (folha_arquivo_sha256 = sha do arquivo); metricas schema
exato + aplicacao (sigma+alvo exato, obrigatoria p/ FILL e REJEITAR);
`decidir_v17()` num passo so; OLHAR folha; Lucas/PC/S25.
"""
(BASE / "out/contrato_v17.md").write_text(contrato)
print(json.dumps(checks)); print("furos P/Q/R fechados:", list(furoP), list(furoQ), list(furoR))
