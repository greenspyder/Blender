#!/usr/bin/env python3
"""decidir_v16 (offline, sem Godot) — furos da v15, sem afrouxar.

Furo M (roupa fora do prefixo / corpo ausente / no nao-ASCII): a v15 exige
hide == nos reais dress_001*/panties_001*, mas ignora todo o resto da lista
de nos — dress_002, Dress_001 (caixa), skirt_001, vestido_001 ou um no
homoglifo/nao-ASCII ficam VISIVEIS com hide "exato" ("sem roupa" falso), e
lista sem nenhum body_010* decide sem corpo provado. v16: todo no real
canonico ASCII [A-Za-z0-9][A-Za-z0-9._-]*; >=1 body_010 canonico presente
(nunca oculto); qualquer no com token de roupa (dress/panties/skirt/saia/
vestido/calcinha/cloth/roupa/shirt/blusa/top/bra/sutia/underwear/shorts/
calca, caixa-insensivel) fora do hide bloqueia — roupa extra nao tem hide
normativo (so dress_001*+panties_001*), fail-closed p/ preflight conferir.
Furo N (identidade nos/folha sem amarra): nos_reais_glb e folha_path da v15
sao declaracoes soltas — nos lidos de GLB velho e folha_path apontando p/
outro arquivo decidem com GLB/folha novos. v16: decidir_v16(...,
nos_glb_sha256, folha_arquivo_sha256) exige nos_glb_sha256 ==
glb_candidato_sha256 e folha_arquivo_sha256 == folha_declarada_sha256
(declaracoes do preflight, conferiveis contra GLB unico/folha no disco).
Furo O (folha v15 / copia da referencia): folha_path v15 passava na v15 e
copia byte-identica da folha v2 de referencia arquivada em v16/sheets/ com
sha declarado = sha da referencia decidia dose/dispensa. v16: folha_path
v>=16 e folha_declarada_sha256 != sha conhecido da folha v2
(b3b32257...). Semantica v15 preservada no resto (funcoes v11..v15 reais
extraidas por AST das fontes hash-conferidas, sem executar os scripts nem
escrever nas frentes). Snippet copia byte-identica, doses 0."""
import ast, copy, hashlib, itertools, json, math, re, shutil
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
guarda = json.loads((BASE / "out/guarda.json").read_text())
assert guarda["decisao"].startswith("OFFLINE"), "guarda liberou render: redesenhar plano p/ render, nao rodar offline"
v15dir = S / "circulo-preto-barriga-titjob-v15-2026-12-14"
v14dir = S / "circulo-preto-barriga-titjob-v14-2026-12-14"
v13dir = S / "circulo-preto-barriga-titjob-v13-2026-12-14"
v12dir = S / "circulo-preto-barriga-titjob-v12-2026-12-14"
v11dir = S / "circulo-preto-barriga-titjob-v11-2026-12-14"
src = v15dir / "out/navel_mask_uniforms.gdshaderinc"
sha = hashlib.sha256(src.read_bytes()).hexdigest()
assert sha == "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855", sha
txt = src.read_text()
def uni(nome):
    m = re.search(rf"uniform \w+ {nome} = ([^;]+);", txt); assert m, nome; return m.group(1)
assert uni("navel_fill") == "0.0" and uni("navel_flat") == "0.0"
assert uni("navel_center") == "vec3(0.0, 0.415, 0.093)" and uni("navel_sigma") == "vec2(0.042, 0.050)"
# --- extrai funcoes v11..v15 reais por AST (fontes hash-conferidas) ---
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
         {"validar_aplicacao_v15", "validar_v15", "decidir_v15"})]:
    py = d / fn
    assert hashlib.sha256(py.read_bytes()).hexdigest() == esperado, fn
    tree = ast.parse(py.read_text())
    achadas = set()
    for node in tree.body:
        if isinstance(node, ast.Assign) and len(node.targets) == 1 \
                and isinstance(node.targets[0], ast.Name) \
                and (node.targets[0].id.startswith("CHAVES_")
                     or node.targets[0].id in ("HIDE_RE", "FRAME_RE", "SEG_RE",
                                                "GLB_BASE_RE", "FOLHA_PATH_RE")):
            exec(compile(ast.Module(body=[node], type_ignores=[]), str(py), "exec"), ns)
        if isinstance(node, ast.FunctionDef) and node.name in queridas:
            exec(compile(ast.Module(body=[node], type_ignores=[]), str(py), "exec"), ns)
            achadas.add(node.name)
    assert achadas == queridas, (fn, achadas)
decidir_v15, validar_aplicacao_v15 = ns["decidir_v15"], ns["validar_aplicacao_v15"]

NO_RE = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]*")
BODY_RE = re.compile(r"body_010([._-][A-Za-z0-9]+)*")
FOLHA_PATH_RE16 = re.compile(
    r"circulo-preto-barriga-titjob-v([1-9]\d*)-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9_-]*\.png")
FOLHA_V2_SHA = "b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"
ROUPA_TOKENS = {"dress", "panties", "skirt", "saia", "vestido", "calcinha",
                "cloth", "clothes", "clothing", "roupa", "shirt", "blusa",
                "top", "bra", "sutia", "underwear", "shorts", "calca"}

def validar_aplicacao_v16(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                          sha_glb=None, sha_folha=None):
    return validar_aplicacao_v15(fill_m, flat, centro, centro_remedido, sigma,
                                 alvo, sha_glb, sha_folha)

def validar_v16(m, nos_reais_glb, folha_path, glb_candidato_sha256,
                folha_declarada_sha256, nos_glb_sha256, folha_arquivo_sha256):
    if nos_glb_sha256 != glb_candidato_sha256 or not SHA_RE.fullmatch(nos_glb_sha256 or ""):
        return {"ok": False, "motivo": f"nos_glb_sha256 {nos_glb_sha256!r} != GLB candidato; nos reais lidos de outro GLB (velho) nao provam hide no candidato"}
    if folha_arquivo_sha256 != folha_declarada_sha256 or not SHA_RE.fullmatch(folha_arquivo_sha256 or ""):
        return {"ok": False, "motivo": f"folha_arquivo_sha256 {folha_arquivo_sha256!r} != folha declarada; folha_path apontando p/ outro arquivo nao prova a folha das metricas"}
    if folha_declarada_sha256 == FOLHA_V2_SHA:
        return {"ok": False, "motivo": "folha declarada == folha v2 de referencia (copia renomeada em sheets/ nao e folha final do trio); re-renderizar folha nova"}
    mm = FOLHA_PATH_RE16.fullmatch(folha_path) if isinstance(folha_path, str) else None
    if not mm or int(mm.group(1)) < 16:
        return {"ok": False, "motivo": f"folha_path {folha_path!r} fora de circulo-preto-barriga-titjob-v>=16-2026-12-14/sheets/*.png; folha de frente anterior nao decide dose nem dispensa"}
    if not isinstance(nos_reais_glb, (list, tuple)) or not nos_reais_glb \
            or any(not isinstance(n, str) or not NO_RE.fullmatch(n) or ".." in n
                   or n.endswith(".") for n in nos_reais_glb):
        return {"ok": False, "motivo": f"nos_reais_glb {nos_reais_glb!r} com nome nao-canonico/nao-ASCII; no homoglifo ou com pontuacao pode ser roupa visivel fora do prefixo"}
    if not any(BODY_RE.fullmatch(n) for n in nos_reais_glb):
        return {"ok": False, "motivo": "nos_reais_glb sem body_010 canonico; sem corpo provado nao ha validacao sem roupa (nunca ocultar body_010*)"}
    hide = set(m.get("hide_lista") or [])
    extras = [n for n in nos_reais_glb if n not in hide
              and ROUPA_TOKENS & set(re.split(r"[^A-Za-z]+", n.lower()))]
    if extras:
        return {"ok": False, "motivo": f"nos de roupa fora do hide {extras}; roupa extra (dress_002/Dress_001/skirt/vestido...) visivel = sem roupa falso, hide normativo so dress_001*+panties_001*"}
    return {"ok": True, "motivo": "nos amarrados ao GLB candidato, folha_path amarrada ao sha e v>=16 sem copia v2, corpo presente, nenhuma roupa fora do hide"}

def decidir_v16(m, glb_candidato_sha256, folha_declarada_sha256,
                guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path,
                nos_glb_sha256, folha_arquivo_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    d15 = decidir_v15(m, glb_candidato_sha256, folha_declarada_sha256,
                      guarda_declarada_sha256, versoes_mais_novas, nos_reais_glb, folha_path)
    if d15["decisao"].startswith("BLOQUEADO"):
        return d15
    s = validar_v16(m, nos_reais_glb, folha_path, glb_candidato_sha256,
                    folha_declarada_sha256, nos_glb_sha256, folha_arquivo_sha256)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": s["motivo"]}
    return {"decisao": d15["decisao"], "motivo": d15["motivo"] + "; v16: " + s["motivo"]}

# --- provas dos furos v15 (funcoes v15 reais via AST) ---
rem = [0.0, 0.415, 0.093]
CAND, FOLHA = "a" * 64, "c" * 64
GUARDA_SHA = hashlib.sha256(b"guarda-snapshot-declarado-v16").hexdigest()
HIDE_OK = ["dress_001", "panties_001"]
NOS_OK = ["body_010", "dress_001", "panties_001", "hair_001"]
FOLHA_PATH = "circulo-preto-barriga-titjob-v16-2026-12-14/sheets/folha_final.png"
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
def D15(m, nos=NOS_OK, fp=FOLHA_PATH, folha=FOLHA):
    return decidir_v15(m, CAND, folha, GUARDA_SHA, VERSOES, nos, fp)["decisao"]
def D16(m, nos=NOS_OK, fp=FOLHA_PATH, folha=FOLHA, nos_sha=CAND, folha_arq=None):
    return decidir_v16(m, CAND, folha, GUARDA_SHA, VERSOES, nos, fp,
                       nos_sha, FOLHA if folha_arq is None else folha_arq)["decisao"]
# furo M: roupa fora do prefixo / corpo ausente / no nao-ASCII
furoM = {
 "dress_002_visivel": NOS_OK + ["dress_002"],
 "Dress_001_caixa": NOS_OK + ["Dress_001"],
 "skirt_visivel": NOS_OK + ["skirt_001"],
 "vestido_visivel": NOS_OK + ["vestido_001"],
 "sem_body": ["dress_001", "panties_001", "hair_001"],
 "body_caixa": ["Body_010", "dress_001", "panties_001"],
 "no_homoglifo": NOS_OK + ["drеss_001"],  # e cirilico
 "no_pontuacao": NOS_OK + ["dress@002"],
 "liso_dress_002": None,  # dispensa, tratado abaixo
}
for k, nos in furoM.items():
    if nos is None:
        assert D15(base, nos=NOS_OK + ["dress_002"]) == "NENHUMA_DOSE", k
        assert D16(base, nos=NOS_OK + ["dress_002"]).startswith("BLOQUEADO"), k
        continue
    assert D15(reap, nos=nos) == "FILL10_FLAT05", (k, D15(reap, nos=nos))
    assert D16(reap, nos=nos).startswith("BLOQUEADO"), (k, D16(reap, nos=nos))
# furo N: identidade nos/folha sem amarra (v15 nao tem onde declarar)
furoN = {
 "nos_de_glb_velho": dict(nos_sha="b" * 64),
 "nos_sem_sha": dict(nos_sha=None),
 "folha_path_outro_arquivo": dict(folha_arq="d" * 64),
 "folha_sem_sha_arquivo": dict(folha_arq=""),
}
for k, kw in furoN.items():
    assert D15(reap) == "FILL10_FLAT05", k
    assert D16(reap, **kw).startswith("BLOQUEADO"), (k, D16(reap, **kw))
assert D16(base, nos_sha="b" * 64).startswith("BLOQUEADO")
# furo O: folha v15 / copia da referencia v2 renomeada em v16/sheets
furoO = {
 "folha_v15": ("circulo-preto-barriga-titjob-v15-2026-12-14/sheets/folha_final.png", reap, FOLHA, FOLHA),
 "folha_v2_copia_renomeada": (FOLHA_PATH,
    dict(reap, folha_sha256=FOLHA_V2_SHA,
         v30_evidencia=dict(V30_OK, folha_sha256=FOLHA_V2_SHA),
         aplicacao=dict(AP_OK, alvo=dict(AP_OK["alvo"], folha_sha256=FOLHA_V2_SHA))),
    FOLHA_V2_SHA, FOLHA_V2_SHA),
}
for k, (fp, m, folha, arq) in furoO.items():
    assert D15(m, fp=fp, folha=folha) == "FILL10_FLAT05", (k, D15(m, fp=fp, folha=folha))
    assert D16(m, fp=fp, folha=folha, folha_arq=arq).startswith("BLOQUEADO"), k
assert D16(base, fp=furoO["folha_v15"][0]).startswith("BLOQUEADO")
# casos v15 preservados (com identidade nos/folha + folha v16)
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
    assert D16(m) == esp, (k, D16(m))
def _path(p): return dict(reap, guarda_evidencia=dict(EV_OK, glb_unico={"path": p, "sha256": CAND}))
front = {"max_local_0,30": D16(dict(reap, max_local_fill10_flat05=0.30)),
 "max_local_0,300001": D16(dict(reap, max_local_fill10_flat05=0.300001)),
 "peito_+0,5": D16(dict(reap, peito_disp_mm=0.5)),
 "peito_0,500001": D16(dict(reap, peito_disp_mm=0.500001)),
 "x_0,01363": D16(dict(reap, aplicacao=dict(AP_OK, centro=[X_MAX, 0.415, 0.093],
                                                    centro_remedido=[X_MAX, 0.415, 0.093]))),
 "x_0,013631": D16(dict(reap, aplicacao=dict(AP_OK, centro=[0.013631, 0.415, 0.093],
                                                     centro_remedido=[0.013631, 0.415, 0.093]))),
 "conferencia_2de2": D16(dict(reap, guarda_evidencia=dict(EV_OK, trio={
     k: dict(v, manifesto_conferencia="2/2") for k, v in _trio(99).items()}))),
 "hide_sufixo_blender_exato_ok": D16(
     dict(reap, hide_lista=["dress_001.001", "panties_001_2"]),
     nos=["body_010", "dress_001.001", "panties_001_2"]),
 "body_sufixo_ok": D16(reap, nos=["body_010.001", "dress_001", "panties_001", "eyes_001"]),
 "folha_v16_ok": D16(reap),
 "folha_v15_bloqueia": D16(reap, fp=furoO["folha_v15"][0]),
 "path_subdir_ok": D16(_path("corpo-unificado-v99-2026-12-14/proj/sub.dir/unificado_v2.glb"))}
assert front == {"max_local_0,30": "FILL10_FLAT05", "max_local_0,300001": "REJEITAR_DOSE",
 "peito_+0,5": "FILL10_FLAT05", "peito_0,500001": "REJEITAR_DOSE",
 "x_0,01363": "FILL10_FLAT05", "x_0,013631": "BLOQUEADO_APLICACAO",
 "conferencia_2de2": "FILL10_FLAT05", "hide_sufixo_blender_exato_ok": "FILL10_FLAT05",
 "body_sufixo_ok": "FILL10_FLAT05",
 "folha_v16_ok": "FILL10_FLAT05", "folha_v15_bloqueia": "BLOQUEADO_IDENTIDADE",
 "path_subdir_ok": "FILL10_FLAT05"}, front
# grade 768 valida = distribuicao v15; variantes ruins nunca terminais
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
                d = D16(m); n += 1; cont[d] = cont.get(d, 0) + 1
                if d in ("FILL10_FLAT05", "NENHUMA_DOSE"):
                    assert trio_f and fila and glb and hide
                ruins = [(m, NOS_OK + ["dress_002"], FOLHA_PATH, CAND, FOLHA),
                         (m, NOS_OK, FOLHA_PATH, "b" * 64, FOLHA),
                         (m, NOS_OK, furoO["folha_v15"][0], CAND, FOLHA),
                         (_sem(m, "aplicacao"), NOS_OK, FOLHA_PATH, CAND, FOLHA)]
                for i, (bad, nos, fp, ns_sha, arq) in enumerate(ruins):
                    db = D16(bad, nos=nos, fp=fp, nos_sha=ns_sha, folha_arq=arq)
                    cont_bad[db] = cont_bad.get(db, 0) + 1
                    if i < 3:
                        assert db not in ("FILL10_FLAT05", "NENHUMA_DOSE", "REJEITAR_DOSE"), db
                    else:
                        assert db not in ("FILL10_FLAT05", "REJEITAR_DOSE"), db
assert n == 768 and cont == {"NENHUMA_DOSE": 12, "FILL10_FLAT05": 6, "REJEITAR_DOSE": 6,
 "BLOQUEADO_INCONSISTENTE": 384, "BLOQUEADO_GUARDA": 360}, cont
apl = {"exata": validar_aplicacao_v16(0.010, 0.5, rem, rem, [SX, SY], alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "sigma_none": validar_aplicacao_v16(0.010, 0.5, rem, rem, None, alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "sem_alvo": validar_aplicacao_v16(0.010, 0.5, rem, rem, [SX, SY])}
assert apl["exata"]["ok"] and not apl["sigma_none"]["ok"] and not apl["sem_alvo"]["ok"]
checks = {"casos": f"{len(casos)}/{len(casos)}", "fronteiras_inclusivas": front, "grade_exaustiva_n": n,
 "grade_distribuicao_v16": cont, "grade_variantes_ruins": cont_bad,
 "furoM_v15_decide_v16_bloqueia": list(furoM),
 "furoN_v15_decide_v16_bloqueia": list(furoN),
 "furoO_v15_decide_v16_bloqueia": list(furoO),
 "aplicacao_casos": {k: v["ok"] for k, v in apl.items()},
 "snippet_parse_defaults_zero": True, "guarda_offline": True,
 "v11_v12_v13_v14_v15_funcoes_via_ast_hash_conferido": True}
out = {"snippet_sha256": sha, "centro": [0.0, 0.415, 0.093], "sigma": [SX, SY], "doses_nascem": [0.0, 0.0],
 "caixa_y": [0.330, 0.500], "x_max": X_MAX,
 "furos_v15": {"M_roupa_fora_prefixo_corpo_ausente": "hide exato dress_001*/panties_001* ignorava dress_002/Dress_001/skirt/vestido/homoglifo visiveis e lista sem body_010*; v16 nos ASCII canonicos, body_010 presente, token de roupa fora do hide bloqueia",
              "N_identidade_nos_folha_solta": "nos_reais/folha_path sem amarra decidiam com GLB/folha novos; v16 nos_glb_sha256==candidato e folha_arquivo_sha256==folha declarada",
              "O_folha_v15_copia_v2": "folha_path v15 e copia byte-identica da referencia v2 renomeada decidiam; v16 folha v>=16 e sha != folha v2 conhecida"},
 "validar_aplicacao_v16": apl, "checks": checks,
 "preflight_base_final": "trio fechado RELATORIO/MANIFESTO/DONE hash integral+folha+fila livre+GLB unico (sha declarado) -> guarda.json do snapshot com sha declarado + versoes_mais_novas -> reimport/mtime -> ler nomes reais dos nos do GLB unico (nos_glb_sha256 = sha do GLB lido) -> hide so dress_001*+panties_001* canonicos == nos de roupa reais, nenhuma roupa extra visivel, body_010* presente nunca oculto -> centro re-medido ancora triangulo+baricentricas -> variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil sem roupa V30 lado a lado mesma pose/enquadramento ou sem equivalente declarado, folha nova arquivada em circulo-...-v>=16/sheets/ (folha_arquivo_sha256 = sha do arquivo) -> metricas schema exato + aplicacao(sigma+alvo, obrigatoria FILL/REJEITAR) -> decidir_v16(metricas, sha_glb, sha_folha, sha_guarda, versoes_mais_novas, nos_reais_glb, folha_path, nos_glb_sha256, folha_arquivo_sha256) num passo so -> olhar folha -> Lucas/PC/S25",
 "veredito": "Offline: decidir_v16 fecha roupa fora do prefixo/corpo ausente/no nao-ASCII, identidade nos/folha solta e folha v15/copia v2 da v15 sem afrouxar; grade/casos/fronteiras v15 preservados; nenhuma dose/render/compilacao com guarda offline."}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/decisao_v16.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
shutil.copyfile(src, BASE / "out/navel_mask_uniforms.gdshaderinc")
contrato = f"""# Contrato v16 — circulo preto barriga titjob: nenhuma roupa fora do hide + identidade nos/folha (offline)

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

## decidir_v16 (scripts/decisao_v16.py, out/decisao_v16.json)
Furo M da v15: hide exato ignorava o resto dos nos — dress_002, Dress_001,
skirt_001, vestido_001 ou homoglifo visiveis, e lista sem body_010* decidia.
v16: nos reais ASCII canonicos, body_010 canonico presente (nunca oculto),
token de roupa fora do hide bloqueia (roupa extra sem hide normativo).
Furo N da v15: nos_reais/folha_path soltos (nos de GLB velho, folha_path p/
outro arquivo). v16: `nos_glb_sha256` == GLB candidato e
`folha_arquivo_sha256` == folha declarada.
Furo O da v15: folha_path v15 e copia da referencia v2 renomeada decidiam.
v16: folha_path v>=16 e sha da folha != sha conhecido da folha v2.
Grade valida 768 = distribuicao v15 {cont}; fronteiras
max_local==0,30 / |peito|==0,5mm / |x|==0,01363 / conferencia 2/2 / hide
sufixo Blender exato / body sufixo / folha v16 inclusivas; casos 19/19.
Snippet `{sha[:8]}…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso condicoes finais com
hide/V30; fill10+flat0,5 recentrado seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha+fila livre+GLB unico (sha declarado);
guarda.json do snapshot com sha declarado + versoes_mais_novas; reimport/
mtime; ler nomes reais dos nos do GLB unico (nos_glb_sha256 = sha lido);
hide so `dress_001*`+`panties_001*` canonicos == nos de roupa reais, nenhuma
roupa extra visivel, `body_010*` presente nunca oculto; centro re-medido;
variantes antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30 lado a lado
ou sem equivalente declarado; folha nova em v>=16/sheets/
(folha_arquivo_sha256 = sha do arquivo); metricas schema exato + aplicacao
(sigma+alvo exato, obrigatoria p/ FILL e REJEITAR); `decidir_v16()` num
passo so; OLHAR folha; Lucas/PC/S25.
"""
(BASE / "out/contrato_v16.md").write_text(contrato)
print(json.dumps(checks)); print("furos M/N/O fechados:", list(furoM), list(furoN), list(furoO))
