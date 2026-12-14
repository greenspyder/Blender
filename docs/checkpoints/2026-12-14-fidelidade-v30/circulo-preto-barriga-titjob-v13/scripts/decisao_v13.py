#!/usr/bin/env python3
"""decidir_v13 + validar_aplicacao_v13 (offline, sem Godot) — furos da v12.

Furo E (schema frouxo: presuncao + contrabando): decidir_v12 faz
`tuple(ap.get("sigma") or (SX, SY))` — sigma ausente/None/vazio vira o sigma
do snippet em silencio e FILL sai com aplicacao incompleta presumida; e
chaves extras sao ignoradas em todo nivel (aplicacao.override=True com
alvo.override=False, alvo.shader_override, guarda/v30/metricas com chave
contrabandeada decidem igual). v13: schema exato em metricas/guarda/trio/
glb_unico/v30/aplicacao/alvo, sigma obrigatorio sem default, aplicacao
presente sempre validada (mesmo em dispensa/rejeicao).
Furo F (identidade inventada/repetida, guarda sem snapshot): a identidade
v12 aceita hashes repetidos entre as 3 frentes e campos (o proprio fixture
v12 usa '1'*64/'2'*64/'3'*64 p/ todas), trio hash == GLB candidato,
conferencia 1/1 ou 01/01, dir v0/v01, glb_unico.path absoluto ou com ../ —
e nao amarra a evidencia a nenhum snapshot da guarda: evidencia de snapshot
velho/inventado decide igual. v13: decidir_v13 exige guarda_declarada_sha256
independente (como GLB/folha) e guarda_evidencia.guarda_sha256 == declarado;
9 hashes do trio + guarda + GLB + folha + snippet todos distintos;
conferencia canonica n/n com n>=2 (manifesto fechado cobre ao menos
RELATORIO+folha); dir versao canonica >=1; path do GLB relativo sem ../.
Semantica v12 preservada no resto (funcoes v11+v12 extraidas por AST das
fontes hash-conferidas, sem executar os scripts nem escrever nas frentes).
Snippet copia byte-identica, doses nascem 0."""
import ast, copy, hashlib, itertools, json, math, re, shutil
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
guarda = json.loads((BASE / "out/guarda.json").read_text())
assert guarda["decisao"].startswith("OFFLINE"), "guarda liberou render: redesenhar plano p/ render, nao rodar offline"
v12dir = S / "circulo-preto-barriga-titjob-v12-2026-12-14"
v11dir = S / "circulo-preto-barriga-titjob-v11-2026-12-14"
src = v12dir / "out/navel_mask_uniforms.gdshaderinc"
sha = hashlib.sha256(src.read_bytes()).hexdigest()
assert sha == "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855", sha
txt = src.read_text()
def uni(nome):
    m = re.search(rf"uniform \w+ {nome} = ([^;]+);", txt); assert m, nome; return m.group(1)
assert uni("navel_fill") == "0.0" and uni("navel_flat") == "0.0"
assert uni("navel_center") == "vec3(0.0, 0.415, 0.093)" and uni("navel_sigma") == "vec2(0.042, 0.050)"
# --- extrai funcoes v11 e v12 reais por AST (fontes hash-conferidas) ---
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
          "validar_aplicacao_v12", "decidir_v12"})]:
    py = d / fn
    assert hashlib.sha256(py.read_bytes()).hexdigest() == esperado, fn
    tree = ast.parse(py.read_text())
    achadas = set()
    for node in tree.body:
        if isinstance(node, ast.FunctionDef) and node.name in queridas:
            exec(compile(ast.Module(body=[node], type_ignores=[]), str(py), "exec"), ns)
            achadas.add(node.name)
    assert achadas == queridas, (fn, achadas)
decidir_v12, validar_aplicacao_v12 = ns["decidir_v12"], ns["validar_aplicacao_v12"]

def _sha_ok(v): return isinstance(v, str) and bool(SHA_RE.fullmatch(v))

CHAVES_METRICAS = {"trio_fechado", "fila_livre", "glb_unico", "antes_liso_visual",
                   "hide_ok_v30_ok", "antes_px_escuros", "max_local_fill10_flat05",
                   "peito_disp_mm", "hide_lista", "glb_sha256", "folha_sha256",
                   "guarda_evidencia", "v30_evidencia"}
CHAVES_GUARDA = {"trio_fechado", "godot_rodando_n", "glbs_n", "trio", "glb_unico", "guarda_sha256"}
CHAVES_TRIO = {"dir", "relatorio_sha256", "manifesto_sha256", "done_sha256",
               "manifesto_conferencia", "folhas_n"}
CHAVES_GLB = {"path", "sha256"}
CHAVES_V30 = {"lado_a_lado", "pose", "equivalente_direto", "sem_equivalente_declarado",
              "frame_ref", "folha_sha256"}
CHAVES_APLICACAO = {"fill_m", "flat", "centro", "centro_remedido", "sigma", "alvo"}
CHAVES_ALVO = {"glb_sha256", "folha_sha256", "snippet_sha256", "composicao", "override"}

def _exato(nome, d, chaves):
    if not isinstance(d, dict) or set(d) != chaves:
        extra = sorted(set(d) - chaves) if isinstance(d, dict) else d
        falta = sorted(chaves - set(d)) if isinstance(d, dict) else []
        return {"ok": False, "motivo": f"{nome} schema nao-exato (extras={extra} faltam={falta}); chave contrabandeada/ausente nao presume nem ignora"}
    return {"ok": True, "motivo": f"{nome} schema exato"}

def validar_aplicacao_v13(fill_m, flat, centro, centro_remedido, sigma, alvo=None,
                           sha_glb=None, sha_folha=None):
    if sigma is None:
        return {"ok": False, "motivo": "sigma ausente/None; v12 presumia o sigma do snippet em silencio — aplicacao incompleta nao doseia"}
    if not isinstance(alvo, dict):
        return {"ok": False, "motivo": "aplicacao sem alvo; dose sem GLB/folha/snippet/composicao nao aplica"}
    e = _exato("aplicacao.alvo", alvo, CHAVES_ALVO)
    if not e["ok"]:
        return e
    r = validar_aplicacao_v12(fill_m, flat, centro, centro_remedido, tuple(sigma)
                              if isinstance(sigma, (list, tuple)) else sigma,
                              alvo, sha_glb, sha_folha)
    if not r["ok"]:
        return r
    return {"ok": True, "motivo": r["motivo"] + "; sigma declarado (sem default), alvo schema exato"}

def validar_schema_identidade_v13(m, sha_glb, sha_folha, sha_guarda):
    if not _sha_ok(sha_guarda):
        return {"ok": False, "motivo": "guarda_declarada_sha256 sem sha256; evidencia sem snapshot declarado nao vale"}
    if set(m) - CHAVES_METRICAS - {"aplicacao"} or not CHAVES_METRICAS <= set(m):
        return {"ok": False, "motivo": f"metricas schema nao-exato (extras={sorted(set(m)-CHAVES_METRICAS-{'aplicacao'})}); chave contrabandeada nao decide"}
    ev = m.get("guarda_evidencia")
    e = _exato("guarda_evidencia", ev, CHAVES_GUARDA)
    if not e["ok"]:
        return e
    if ev.get("guarda_sha256") != sha_guarda:
        return {"ok": False, "motivo": "guarda_evidencia.guarda_sha256 != snapshot da guarda declarado; evidencia de outro snapshot (velho/inventado) nao decide"}
    trio = ev.get("trio")
    if not isinstance(trio, dict) or set(trio) != set(TRIO_CHAVES):
        return {"ok": False, "motivo": "guarda_evidencia.trio sem as 3 frentes exatas"}
    hashes = {"guarda": sha_guarda, "glb": sha_glb, "folha": sha_folha, "snippet": sha}
    for chave in TRIO_CHAVES:
        f = trio[chave]
        e = _exato(f"trio.{chave}", f, CHAVES_TRIO)
        if not e["ok"]:
            return e
        if not (isinstance(f.get("dir"), str)
                and re.fullmatch(rf"{re.escape(chave)}-v[1-9]\d*-2026-12-14", f["dir"])):
            return {"ok": False, "motivo": f"trio.{chave}.dir {f.get('dir')!r} fora do padrao canonico (versao >=1, sem zero a esquerda)"}
        conf = f.get("manifesto_conferencia")
        mm = re.fullmatch(r"([1-9]\d*)/([1-9]\d*)", conf) if isinstance(conf, str) else None
        if not mm or mm.group(1) != mm.group(2) or int(mm.group(2)) < 2:
            return {"ok": False, "motivo": f"trio.{chave}.manifesto_conferencia {conf!r} != n/n canonica com n>=2 (manifesto fechado cobre ao menos RELATORIO+folha; 1/1 e 01/01 nao provam)"}
        for campo in ("relatorio_sha256", "manifesto_sha256", "done_sha256"):
            if not _sha_ok(f.get(campo)):
                return {"ok": False, "motivo": f"trio.{chave}.{campo} sem sha256"}
            hashes[f"{chave}.{campo}"] = f[campo]
    gu = ev.get("glb_unico")
    e = _exato("guarda_evidencia.glb_unico", gu, CHAVES_GLB)
    if not e["ok"]:
        return e
    p = gu.get("path")
    if not (isinstance(p, str) and p.endswith(".glb") and len(p) > 4
            and not p.startswith("/") and "\\" not in p
            and ".." not in p.split("/")):
        return {"ok": False, "motivo": f"glb_unico.path {p!r} nao e relativo limpo .glb (absoluto/../backslash nao prova o GLB do trio)"}
    e = _exato("v30_evidencia", m.get("v30_evidencia"), CHAVES_V30)
    if not e["ok"]:
        return e
    if len(set(hashes.values())) != len(hashes):
        repetidos = sorted(k for k, v in hashes.items() if list(hashes.values()).count(v) > 1)
        return {"ok": False, "motivo": f"hashes repetidos entre identidade {repetidos}; RELATORIO/MANIFESTO/DONE de 3 frentes + guarda/GLB/folha/snippet nao compartilham sha — identidade inventada/reusada nao decide"}
    return {"ok": True, "motivo": "schema exato, guarda amarrada ao snapshot declarado, hashes todos distintos, conferencia canonica n>=2, path GLB relativo"}

def decidir_v13(m, glb_candidato_sha256, folha_declarada_sha256, guarda_declarada_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    d12 = decidir_v12(m, glb_candidato_sha256, folha_declarada_sha256)
    if d12["decisao"].startswith("BLOQUEADO"):
        return d12
    # terminal v12 (NENHUMA/FILL/REJEITAR): schema+snapshot antes de valer
    s = validar_schema_identidade_v13(m, glb_candidato_sha256, folha_declarada_sha256,
                                       guarda_declarada_sha256)
    if not s["ok"]:
        return {"decisao": "BLOQUEADO_SCHEMA", "motivo": s["motivo"]}
    if "aplicacao" in m:
        ap = m["aplicacao"]
        e = _exato("aplicacao", ap, CHAVES_APLICACAO)
        if not e["ok"]:
            return {"decisao": "BLOQUEADO_APLICACAO", "motivo": e["motivo"]}
        r = validar_aplicacao_v13(ap.get("fill_m"), ap.get("flat"), ap.get("centro"),
                                  ap.get("centro_remedido"), ap.get("sigma"),
                                  ap.get("alvo"), glb_candidato_sha256, folha_declarada_sha256)
        if not r["ok"]:
            return {"decisao": "BLOQUEADO_APLICACAO", "motivo": r["motivo"]}
        if d12["decisao"] == "FILL10_FLAT05":
            return {"decisao": "FILL10_FLAT05",
                    "motivo": d12["motivo"] + "; schema/snapshot v13: " + s["motivo"] + "; " + r["motivo"]}
        return d12
    if d12["decisao"] == "FILL10_FLAT05":
        return {"decisao": "BLOQUEADO_APLICACAO",
                "motivo": "FILL sem aplicacao amarrada na mesma chamada (furo C v11, mantido)"}
    return d12

# --- provas dos furos v12 (funcoes v12 reais via AST) ---
rem = [0.0, 0.415, 0.093]
CAND, FOLHA = "a" * 64, "c" * 64
GUARDA_SHA = hashlib.sha256(b"guarda-snapshot-declarado-v13").hexdigest()
HIDE_OK = ["dress_001", "panties_001"]
def _h(rotulo): return hashlib.sha256(rotulo.encode()).hexdigest()
def _trio_ok():
    return {k: {"dir": f"{k}-v99-2026-12-14",
                "relatorio_sha256": _h(f"{k}:relatorio"),
                "manifesto_sha256": _h(f"{k}:manifesto"),
                "done_sha256": _h(f"{k}:done"),
                "manifesto_conferencia": "14/14", "folhas_n": 1} for k in TRIO_CHAVES}
def _trio_repetido():  # fixture da propria v12: '1'*64/'2'*64/'3'*64 p/ todas
    return {k: {"dir": f"{k}-v99-2026-12-14", "relatorio_sha256": "1" * 64,
                "manifesto_sha256": "2" * 64, "done_sha256": "3" * 64,
                "manifesto_conferencia": "14/14", "folhas_n": 1} for k in TRIO_CHAVES}
EV_OK = {"trio_fechado": True, "godot_rodando_n": 0, "glbs_n": 1,
         "trio": _trio_ok(), "glb_unico": {"path": "proj/unificado.glb", "sha256": CAND},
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
def _ap_sem_sigma():
    ap = copy.deepcopy(AP_OK); ap.pop("sigma"); return ap
furoEF = {
 "sigma_ausente": dict(reap, aplicacao=_ap_sem_sigma()),
 "sigma_none": dict(reap, aplicacao=dict(AP_OK, sigma=None)),
 "sigma_vazio": dict(reap, aplicacao=dict(AP_OK, sigma=[])),
 "aplicacao_override_contrabando": dict(reap, aplicacao=dict(AP_OK, override=True)),
 "alvo_extra": dict(reap, aplicacao=dict(AP_OK, alvo=dict(AP_OK["alvo"], shader_override=True))),
 "metricas_extra": dict(reap, dose_override=True),
 "guarda_extra": dict(reap, guarda_evidencia=dict(EV_OK, fila_ignorada=True)),
 "v30_extra": dict(reap, v30_evidencia=dict(V30_OK, frame_conferido=True)),
 "hashes_repetidos_trio": dict(reap, guarda_evidencia=dict(EV_OK, trio=_trio_repetido())),
 "trio_hash_igual_glb": dict(reap, guarda_evidencia=dict(EV_OK, trio={
     k: (dict(v, relatorio_sha256=CAND) if k == "corpo-unificado" else v)
     for k, v in _trio_ok().items()})),
 "guarda_sem_snapshot": dict(reap, guarda_evidencia=_sem(EV_OK, "guarda_sha256")),
 "guarda_snapshot_outro": dict(reap, guarda_evidencia=dict(EV_OK, guarda_sha256=_h("outro-snapshot"))),
 "conferencia_1de1": dict(reap, guarda_evidencia=dict(EV_OK, trio={
     k: dict(v, manifesto_conferencia="1/1") for k, v in _trio_ok().items()})),
 "conferencia_01de01": dict(reap, guarda_evidencia=dict(EV_OK, trio={
     k: dict(v, manifesto_conferencia="01/01") for k, v in _trio_ok().items()})),
 "dir_v0": dict(reap, guarda_evidencia=dict(EV_OK, trio={
     k: dict(v, dir=f"{k}-v0-2026-12-14") for k, v in _trio_ok().items()})),
 "glb_path_absoluto": dict(reap, guarda_evidencia=dict(
     EV_OK, glb_unico={"path": "/tmp/unificado.glb", "sha256": CAND})),
 "glb_path_traversal": dict(reap, guarda_evidencia=dict(
     EV_OK, glb_unico={"path": "../unificado.glb", "sha256": CAND})),
}
for k, m in furoEF.items():
    assert decidir_v12(m, CAND, FOLHA)["decisao"] == "FILL10_FLAT05", (k, decidir_v12(m, CAND, FOLHA))
    assert decidir_v13(m, CAND, FOLHA, GUARDA_SHA)["decisao"].startswith("BLOQUEADO"), \
        (k, decidir_v13(m, CAND, FOLHA, GUARDA_SHA))
# dispensa tambem nao vale com identidade repetida/sem snapshot/contrabando
for k, m in {"liso_hashes_repetidos": dict(base, guarda_evidencia=dict(EV_OK, trio=_trio_repetido())),
             "liso_sem_snapshot": dict(base, guarda_evidencia=_sem(EV_OK, "guarda_sha256")),
             "liso_aplicacao_contrabando": dict(base, aplicacao=dict(AP_OK, override=True))}.items():
    assert decidir_v12(m, CAND, FOLHA)["decisao"] == "NENHUMA_DOSE", k
    assert decidir_v13(m, CAND, FOLHA, GUARDA_SHA)["decisao"].startswith("BLOQUEADO"), k
# casos v12 preservados (com snapshot declarado)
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
    assert decidir_v13(m, CAND, FOLHA, GUARDA_SHA)["decisao"] == esp, \
        (k, decidir_v13(m, CAND, FOLHA, GUARDA_SHA))
front = {"max_local_0,30": decidir_v13(dict(reap, max_local_fill10_flat05=0.30), CAND, FOLHA, GUARDA_SHA)["decisao"],
 "max_local_0,300001": decidir_v13(dict(reap, max_local_fill10_flat05=0.300001), CAND, FOLHA, GUARDA_SHA)["decisao"],
 "peito_+0,5": decidir_v13(dict(reap, peito_disp_mm=0.5), CAND, FOLHA, GUARDA_SHA)["decisao"],
 "peito_0,500001": decidir_v13(dict(reap, peito_disp_mm=0.500001), CAND, FOLHA, GUARDA_SHA)["decisao"],
 "x_0,01363": decidir_v13(dict(reap, aplicacao=dict(AP_OK, centro=[X_MAX, 0.415, 0.093],
                                                    centro_remedido=[X_MAX, 0.415, 0.093])), CAND, FOLHA, GUARDA_SHA)["decisao"],
 "x_0,013631": decidir_v13(dict(reap, aplicacao=dict(AP_OK, centro=[0.013631, 0.415, 0.093],
                                                     centro_remedido=[0.013631, 0.415, 0.093])), CAND, FOLHA, GUARDA_SHA)["decisao"],
 "conferencia_2de2": decidir_v13(dict(reap, guarda_evidencia=dict(EV_OK, trio={
     k: dict(v, manifesto_conferencia="2/2") for k, v in _trio_ok().items()})), CAND, FOLHA, GUARDA_SHA)["decisao"]}
assert front == {"max_local_0,30": "FILL10_FLAT05", "max_local_0,300001": "REJEITAR_DOSE",
 "peito_+0,5": "FILL10_FLAT05", "peito_0,500001": "REJEITAR_DOSE",
 "x_0,01363": "FILL10_FLAT05", "x_0,013631": "BLOQUEADO_APLICACAO",
 "conferencia_2de2": "FILL10_FLAT05"}, front
# grade 768 schema/snapshot validos = distribuicao v12; variantes ruins nunca terminais/doseiam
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
                                          "glbs_n": 1 if glb else 2, "trio": _trio_ok(),
                                          "glb_unico": {"path": "proj/unificado.glb", "sha256": CAND},
                                          "guarda_sha256": GUARDA_SHA},
                     "v30_evidencia": copy.deepcopy(V30_OK), "aplicacao": copy.deepcopy(AP_OK)}
                d = decidir_v13(m, CAND, FOLHA, GUARDA_SHA)["decisao"]; n += 1; cont[d] = cont.get(d, 0) + 1
                if d in ("FILL10_FLAT05", "NENHUMA_DOSE"):
                    assert trio and fila and glb and hide
                ruins = [dict(m, guarda_evidencia=_sem(m["guarda_evidencia"], "guarda_sha256")),
                         dict(m, guarda_evidencia=dict(m["guarda_evidencia"], trio=_trio_repetido())),
                         dict(m, aplicacao=_ap_sem_sigma()),
                         dict(m, aplicacao=dict(AP_OK, override=True))]
                for i, bad in enumerate(ruins):
                    db = decidir_v13(bad, CAND, FOLHA, GUARDA_SHA)["decisao"]
                    cont_bad[db] = cont_bad.get(db, 0) + 1
                    if i < 2:  # snapshot/identidade ruim bloqueia qualquer terminal
                        assert db not in ("FILL10_FLAT05", "NENHUMA_DOSE", "REJEITAR_DOSE"), db
                    else:  # aplicacao ruim (presente) tambem bloqueia qualquer terminal na v13
                        assert db not in ("FILL10_FLAT05", "NENHUMA_DOSE", "REJEITAR_DOSE"), db
assert n == 768 and cont == {"NENHUMA_DOSE": 12, "FILL10_FLAT05": 6, "REJEITAR_DOSE": 6,
 "BLOQUEADO_INCONSISTENTE": 384, "BLOQUEADO_GUARDA": 360}, cont
apl = {"exata": validar_aplicacao_v13(0.010, 0.5, rem, rem, [SX, SY], alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "sigma_none": validar_aplicacao_v13(0.010, 0.5, rem, rem, None, alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "alvo_extra": validar_aplicacao_v13(0.010, 0.5, rem, rem, [SX, SY],
                                     alvo=dict(AP_OK["alvo"], shader_override=True), sha_glb=CAND, sha_folha=FOLHA),
 "flanco_x42": validar_aplicacao_v13(0.010, 0.5, [0.042, 0.415, 0.093], [0.042, 0.415, 0.093], [SX, SY], alvo=AP_OK["alvo"], sha_glb=CAND, sha_folha=FOLHA),
 "override": validar_aplicacao_v13(0.010, 0.5, rem, rem, [SX, SY],
                                   alvo=dict(AP_OK["alvo"], override=True), sha_glb=CAND, sha_folha=FOLHA),
 "sem_alvo": validar_aplicacao_v13(0.010, 0.5, rem, rem, [SX, SY])}
assert apl["exata"]["ok"]
assert not any(apl[k]["ok"] for k in ("sigma_none", "alvo_extra", "flanco_x42", "override", "sem_alvo"))
checks = {"casos": f"{len(casos)}/{len(casos)}", "fronteiras_inclusivas": front, "grade_exaustiva_n": n,
 "grade_distribuicao_v13": cont, "grade_variantes_ruins": cont_bad,
 "furoEF_v12_decide_v13_bloqueia": list(furoEF),
 "aplicacao_casos": {k: v["ok"] for k, v in apl.items()},
 "snippet_parse_defaults_zero": True, "guarda_offline": True,
 "v11_v12_funcoes_via_ast_hash_conferido": True}
out = {"snippet_sha256": sha, "centro": [0.0, 0.415, 0.093], "sigma": [SX, SY], "doses_nascem": [0.0, 0.0],
 "caixa_y": [0.330, 0.500], "x_max": X_MAX,
 "furos_v12": {"E_schema_frouxo": "sigma ausente/None/vazio virava sigma do snippet em silencio (ap.get('sigma') or default) e chaves extras (aplicacao.override, alvo.shader_override, metricas/guarda/v30 extras) eram ignoradas; v13 schema exato em todos os niveis, sigma obrigatorio, aplicacao presente sempre validada",
              "F_identidade_repetida_sem_snapshot": "hashes repetidos entre frentes/campos (fixture v12 '1'*64/'2'*64/'3'*64), trio==GLB, conferencia 1/1 e 01/01, dir v0, path absoluto/../ e evidencia sem snapshot da guarda decidiam; v13 guarda_declarada_sha256 independente == guarda_evidencia.guarda_sha256, hashes todos distintos, conferencia canonica n/n n>=2, dir canonico >=1, path relativo limpo"},
 "validar_aplicacao_v13": apl, "checks": checks,
 "preflight_base_final": "trio fechado RELATORIO/MANIFESTO/DONE hash integral+folha+fila livre+GLB unico (sha declarado) -> guarda.json do snapshot com sha declarado -> reimport/mtime -> hide so dress_001*+panties_001* nunca body_010* -> centro re-medido ancora triangulo+baricentricas -> variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil sem roupa V30 lado a lado mesma pose/enquadramento ou sem equivalente declarado -> metricas schema exato com hide_lista+glb_sha256+folha_sha256+guarda_evidencia(guarda_sha256+trio hashes distintos+glb_unico)+v30_evidencia+aplicacao(sigma declarado+alvo exato) -> decidir_v13(metricas, sha_glb, sha_folha, sha_guarda) num passo so -> olhar folha -> Lucas/PC/S25",
 "veredito": "Offline: decidir_v13 fecha presuncao/contrabando de schema e identidade repetida/sem snapshot da v12 sem afrouxar; grade/casos/fronteiras v12 preservados; nenhuma dose/render/compilacao com guarda offline."}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/decisao_v13.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
shutil.copyfile(src, BASE / "out/navel_mask_uniforms.gdshaderinc")
contrato = f"""# Contrato v13 — circulo preto barriga titjob: schema estrito + snapshot da guarda (offline)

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

## decidir_v13 / validar_aplicacao_v13 (scripts/decisao_v13.py, out/decisao_v13.json)
Furo E da v12: sigma ausente/None/vazio virava o sigma do snippet em silencio
(`ap.get("sigma") or (SX, SY)`) e chaves extras eram ignoradas em todo nivel
(aplicacao.override=True com alvo.override=False, alvo.shader_override,
metricas/guarda/v30 contrabandeados decidiam igual). v13: schema exato em
metricas/guarda/trio/glb_unico/v30/aplicacao/alvo, sigma obrigatorio sem
default, aplicacao presente sempre validada.
Furo F da v12: identidade repetida/inventada — hashes iguais entre frentes e
campos (o fixture v12 usa '1'*64/'2'*64/'3'*64 p/ todas), trio hash == GLB,
conferencia 1/1 e 01/01, dir v0, glb path absoluto ou ../ — e evidencia sem
amarra a snapshot nenhum da guarda decidiam igual. v13:
`decidir_v13(m, sha_glb, sha_folha, sha_guarda)` exige
guarda_evidencia.guarda_sha256 == snapshot declarado; 9 hashes do trio +
guarda/GLB/folha/snippet todos distintos; conferencia canonica n/n com n>=2;
dir versao canonica >=1; path do GLB relativo limpo. Na grade 768 as
variantes ruins nao dispensam/doseiam/rejeitam. Grade valida = distribuicao
v12 {cont}; fronteiras max_local==0,30 / |peito|==0,5mm / |x|==0,01363 /
conferencia 2/2 inclusivas.
Snippet `{sha[:8]}…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso com hide/V30;
fill10+flat0,5 seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha+fila livre+GLB unico (sha declarado);
guarda.json do snapshot com sha declarado; reimport/mtime; hide so
`dress_001*`+`panties_001*`, nunca `body_010*`; centro re-medido; variantes
antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30 lado a lado ou sem
equivalente declarado; metricas schema exato com
hide_lista+glb_sha256+folha_sha256+guarda_evidencia(guarda_sha256+trio
distinto+glb_unico)+v30_evidencia+aplicacao(sigma+alvo exato);
`decidir_v13()` num passo so; OLHAR folha; Lucas/PC/S25.
"""
(BASE / "out/contrato_v13.md").write_text(contrato)
print(json.dumps(checks)); print("furos E/F fechados:", list(furoEF))
