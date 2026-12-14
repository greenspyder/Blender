#!/usr/bin/env python3
"""Gerador/validador de nascimento de frente com checkpoint (1g, v3).

Evolui o gerador 1c sem copiar/forkar a biblioteca `checkpoint_frentes`
(validate_spec/atomic_write_json via PYTHONPATH) e sem migrar frente viva:

1. NASCIMENTO SEMPRE VALIDO: `montar()` valida o BRIEF contra o schema
   `brief-frente/1` (validar_brief_schema) e a spec com validate_spec antes
   de qualquer escrita; `gerar()` revalida o destino em modo estrito apos
   escrever e falha alto se nao conferir. Campo novo `gerador` e aditivo
   opcional: schema continua brief-frente/1 (mudanca nao-quebrante).
2. LEGADO SOMENTE LEITURA: `validar()` em modo auditoria (padrao) mapeia
   BRIEF em formato livre (aliases front/frente/name/id, objetivo/objetivos/
   objetivo_*) para nome/objetivo sem reescrever nada: formato legado vira
   AVISO classificado, nao problema. Identidade slug divergente do front_id
   continua PROBLEMA; nome descritivo/prefixo vira aviso (identidade vem do
   front_id). BRIEF ausente em auditoria = aviso `brief_ausente_legado`
   (pre-kit); em modo estrito (--estrito, nascimento) = problema.
3. ORIGEM != FORK: ckpt.py dentro da frente so e biblioteca-origem se
   caminho resolvido == origem declarada E sha256 == hash conhecido E
   front_id == id da biblioteca. Qualquer outro ckpt.py (copia identica,
   copia modificada ou origem com hash divergente) continua PROBLEMA.
   Symlink resolvendo para o ckpt.py da origem = aviso, nao copia.
4. IDENTIDADE NO PACOTE (1g, opcao c): no destino tools/ a biblioteca
   nao e uma frente (sem BRIEF/front em tools/, que seriam etapas
   falsas). Ela carrega checkpoint_frentes/ORIGEM.json (schema
   checkpoint-origem/1: front_id + ckpt_sha256 + sha256 de cada arquivo
   do pacote). O validador reconhece a origem somente se caminho ==
   origem declarada E artefato confere E ckpt_sha256 == hash esperado
   (ancora fora do pacote: CKPT_SHA256/--biblioteca-hash) E cada arquivo
   listado confere no disco. Artefato adulterado/removido, ckpt
   adulterado (mesmo com artefato reescrito junto) ou identidade fora
   do caminho declarado = PROBLEMA (origem_divergente/fork). Nao ha
   --modo-origem sem artefato: flag sozinha afrouxaria o fork.

Uso:
  export PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14
  # pos-integracao (destino pendente): export PYTHONPATH=<repo>/tools
  python3 gerar_frente.py --nome <frente> --tipo corpo|infra \
      --objetivo "..." --destino ~/workspace/scratch/<frente> \
      --raiz ~/workspace/scratch
  python3 gerar_frente.py --validar DIR            # auditoria (legado ok)
  python3 gerar_frente.py --validar DIR --estrito  # nascimento (schema)
Saida: 0 ok - 2 uso/validacao recusada.
"""
import argparse, hashlib, json, os, re, sys
from pathlib import Path

try:
    from checkpoint_frentes import ckpt
except ImportError:
    print("erro: biblioteca checkpoint_frentes nao encontrada. Rode antes:\n"
          "  export PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14\n"
          "  # pos-integracao: export PYTHONPATH=<repo>/tools", file=sys.stderr)
    raise SystemExit(2)

NOME_RE = re.compile(r"^[a-z0-9][a-z0-9-]*$")
SCHEMA_BRIEF = "brief-frente/1"
GERADOR = "gerar_frente/3 (1g identidade-origem)"
PYTHONPATH_ATUAL = "~/workspace/scratch/infra-checkpoint-frentes-2026-12-14"
PYTHONPATH_POS = "<repo>/tools"
# Identidade declarada da biblioteca-origem (trocar junto com a integracao;
# --origem/--biblioteca-hash sobrescrevem sem editar codigo).
ORIGEM_PADRAO = "~/workspace/scratch/infra-checkpoint-frentes-2026-12-14"
BIBLIOTECA_FRONT_ID = "infra-checkpoint-frentes-2026-12-14"
CKPT_SHA256 = "6b59a953b8b4ab4acb5661ee4f550223ab7d2860c530fcd29e21687833b51726"
SCHEMA_ORIGEM = "checkpoint-origem/1"
ORIGEM_ARQUIVO = "checkpoint_frentes/ORIGEM.json"
ALIASES_NOME = ("nome", "front", "frente", "name", "id", "front_id")
ALIASES_OBJETIVO = ("objetivo", "objetivos", "objective", "goal")

STUB_FONTES = '''#!/usr/bin/env python3
"""Etapa 01_fontes (stub do gerador): hasheia o BRIEF.json.
EDITAR: acrescentar as fontes reais FECHADAS (relatorio/manifesto/GLB de
versao encerrada, com sha256 esperado) - nunca arquivo que outra frente
viva ainda escreve. Hash nao confere = parar, nao seguir."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {"BRIEF.json": sha(BASE / "BRIEF.json")}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(
    json.dumps({"fontes_sha256": fontes}, indent=1, ensure_ascii=False) + "\\n")
print("fontes:", fontes)
'''


def _step(name, fn, inputs, outputs, params=None):
    return {"name": name, "fn": fn, "version": 1, "params": params or {},
            "inputs": inputs, "outputs": outputs}


def validar_brief_schema(brief):
    """Schema brief-frente/1 estrito. Retorna lista de problemas (vazia=ok).
    Campos extras sao aceitos (aditivo nao quebra); obrigatorios tem tipo."""
    p = []
    if not isinstance(brief, dict):
        return ["BRIEF nao e objeto JSON"]
    if brief.get("schema") != SCHEMA_BRIEF:
        p.append(f"BRIEF schema={brief.get('schema')!r} != {SCHEMA_BRIEF!r}")
    nome = brief.get("nome")
    if not isinstance(nome, str) or not NOME_RE.match(nome):
        p.append(f"BRIEF nome invalido {nome!r}: use ^[a-z0-9][a-z0-9-]*$")
    if brief.get("tipo") not in ("corpo", "infra"):
        p.append(f"BRIEF tipo invalido {brief.get('tipo')!r}: corpo|infra")
    obj = brief.get("objetivo")
    if not isinstance(obj, str) or not obj.strip():
        p.append("BRIEF objetivo vazio/ausente")
    if not isinstance(brief.get("versao_produto"), str) or not brief["versao_produto"]:
        p.append("BRIEF versao_produto ausente")
    # checkpoint e opcional no schema/1 (brief 1c manual nao tinha; o
    # gerador sempre emite). Se presente, tem de ser objeto.
    if "checkpoint" in brief and not isinstance(brief["checkpoint"], dict):
        p.append("BRIEF checkpoint nao e objeto")
    return p


def mapear_brief_legado(brief):
    """Mapeia formato livre -> {nome, fonte_nome, objetivo, fonte_objetivo}
    somente leitura (nunca reescreve). Valores nao-texto sao ignorados."""
    out = {"nome": None, "fonte_nome": None,
           "objetivo": None, "fonte_objetivo": None}
    if not isinstance(brief, dict):
        return out
    for k in ALIASES_NOME:
        v = brief.get(k)
        if isinstance(v, str) and v.strip():
            out["nome"], out["fonte_nome"] = v.strip(), k
            break
    for k in list(ALIASES_OBJETIVO) + sorted(
            k for k in brief if k.startswith("objetivo_")):
        v = brief.get(k)
        if isinstance(v, str) and v.strip():
            out["objetivo"], out["fonte_objetivo"] = v.strip(), k
            break
        if isinstance(v, list) and v and all(isinstance(x, str) for x in v):
            out["objetivo"] = "; ".join(x.strip() for x in v if x.strip())
            out["fonte_objetivo"] = k
            if out["objetivo"]:
                break
    return out


def montar(nome, tipo, objetivo):
    """Retorna (brief, spec) deterministicos e auto-validados."""
    if not NOME_RE.match(nome or ""):
        raise ValueError(f"nome invalido {nome!r}: use ^[a-z0-9][a-z0-9-]*$")
    if tipo not in ("corpo", "infra"):
        raise ValueError(f"tipo invalido {tipo!r}: corpo|infra")
    objetivo = (objetivo or "").strip()
    if not objetivo:
        raise ValueError("objetivo vazio: a frente nasce sabendo o que entrega")
    brief = {
        "schema": SCHEMA_BRIEF, "nome": nome, "tipo": tipo,
        "objetivo": objetivo, "versao_produto": "0.0.10",
        "gerador": GERADOR,
        "checkpoint": {
            "decisao": "Lucas 2026-12-14 12:51 - toda frente nasce com checkpoint",
            "front_json": "nome RESERVADO da spec de checkpoint; brief e BRIEF.json",
            "pythonpath_atual": PYTHONPATH_ATUAL,
            "pythonpath_pos_integracao": PYTHONPATH_POS,
            "biblioteca": "unica; proibido copiar/forkar checkpoint_frentes/ para a frente",
            "retomada": "plan . (so leitura, deterministico) + run .; hash confere ou refaz",
            "validacao": "gerar_frente.py --validar . --estrito apos nascer",
        },
    }
    problemas = validar_brief_schema(brief)
    if problemas:  # nascimento invalido nunca sai do gerador
        raise ValueError("BRIEF gerado invalido: " + "; ".join(problemas))
    if tipo == "corpo":
        steps = [
            _step("01_fontes", "cmd", ["BRIEF.json", "scripts/passo_fontes.py"],
                  ["out/fontes.json"],
                  {"argv": ["{python}", "scripts/passo_fontes.py"]}),
            _step("02_build", "cmd", ["out/fontes.json", "build.py"],
                  ["out/modelo.glb", "out/metricas.json"],
                  {"argv": ["{python}", "build.py"], "timeout_s": 1800}),
            _step("03_render", "cmd", ["out/modelo.glb", "run_godot.sh"],
                  ["renders/frente.png", "renders/perfil.png",
                   "renders/tres_quartos.png"],
                  {"argv": ["bash", "run_godot.sh"], "timeout_s": 1800}),
            _step("04_folha", "cmd",
                  ["renders/frente.png", "renders/perfil.png",
                   "renders/tres_quartos.png", "make_sheets.py"],
                  ["sheets/folha_v30_lado_a_lado.png"],
                  {"argv": ["{python}", "make_sheets.py"]}),
            _step("05_julgamento_visual", "manual",
                  ["sheets/folha_v30_lado_a_lado.png", "out/metricas.json"],
                  ["out/julgamento.md"],
                  {"instrucao": "OLHAR a folha (sem roupa, V30 lado a lado na "
                                "mesma pose, perfil incluido) e escrever "
                                "out/julgamento.md com o que confere e o que "
                                "nao confere. So marcar depois de olhar de "
                                "verdade. Se nao conferir, NAO marcar: "
                                "corrigir build/render (a chave muda e as "
                                "etapas refeitas invalidam esta)."}),
            _step("06_relatorio", "manual", ["out/julgamento.md"],
                  ["RELATORIO.md"],
                  {"instrucao": "Escrever RELATORIO.md: criterios antes/depois, "
                                "hashes completos das saidas, limites, estado "
                                "de integracao (scratch/integrado), plano "
                                "final (plan .), aprendizado duravel."}),
        ]
    else:
        steps = [
            _step("01_fontes", "cmd", ["BRIEF.json", "scripts/passo_fontes.py"],
                  ["out/fontes.json"],
                  {"argv": ["{python}", "scripts/passo_fontes.py"]}),
            _step("02_implementacao", "manual", ["out/fontes.json"],
                  ["out/implementacao.md"],
                  {"instrucao": "Implementar e declarar os arquivos REAIS de "
                                "codigo como saidas desta etapa no front.json "
                                "antes de marcar (out/implementacao.md e o "
                                "registro do que foi feito e por que). Marcar "
                                "so com o codigo escrito e relido; os testes "
                                "da etapa seguinte sao quem prova."}),
            _step("03_testes", "cmd",
                  ["out/implementacao.md", "scripts/passo_testes.py"],
                  ["resultados/testes.json"],
                  {"argv": ["{python}", "scripts/passo_testes.py"],
                   "timeout_s": 900}),
            _step("04_estresse", "cmd",
                  ["resultados/testes.json", "scripts/passo_estresse.py"],
                  ["resultados/estresse.json"],
                  {"argv": ["{python}", "scripts/passo_estresse.py"],
                   "timeout_s": 900}),
            _step("05_docs", "manual",
                  ["resultados/testes.json", "resultados/estresse.json"],
                  ["README.md", "RELATORIO.md"],
                  {"instrucao": "README de uso + RELATORIO.md com criterios "
                                "antes/depois, numeros medidos, limites e o "
                                "que NAO foi provado."}),
            _step("06_manifesto", "cmd",
                  ["README.md", "RELATORIO.md", "scripts/passo_manifesto.py"],
                  ["MANIFESTO.json"],
                  {"argv": ["{python}", "scripts/passo_manifesto.py"]}),
        ]
    spec = {"schema": ckpt.SCHEMA, "front_id": nome,
            "params": {"objetivo": objetivo, "tipo": tipo,
                       "versao_produto": "0.0.10",
                       "nota": "params entram na chave de TODAS as etapas: "
                               "mudar aqui refaz tudo. Parametro de uma etapa "
                               "so vai no params dela."},
            "steps": steps}
    ckpt.validate_spec(spec)
    return brief, spec


def _dentro(destino: Path, raiz: Path) -> bool:
    try:
        destino.resolve().relative_to(raiz.resolve())
        return True
    except ValueError:
        return False


def gerar(nome, tipo, objetivo, destino: Path, raiz: Path) -> dict:
    brief, spec = montar(nome, tipo, objetivo)
    destino, raiz = Path(destino), Path(raiz)
    if not _dentro(destino, raiz):
        raise ValueError(f"destino {destino} fora da raiz permitida {raiz}; "
                         "passe --raiz explicitamente (coordenador: "
                         "--raiz ~/workspace/scratch)")
    if destino.exists() and any(destino.iterdir()):
        raise ValueError(f"destino {destino} ja existe e nao esta vazio "
                         "(colisao: nunca sobrescrever frente existente; "
                         "se front.json la for brief, o dono renomeia para "
                         "BRIEF.json - ver PLANO_MIGRACAO 1b)")
    destino.mkdir(parents=True, exist_ok=True)
    ckpt.atomic_write_json(destino / "BRIEF.json", brief)
    ckpt.create_front(destino, spec)
    stub = destino / "scripts/passo_fontes.py"
    ckpt.atomic_write_bytes(stub, STUB_FONTES.encode())
    # prova de nascimento: o que nasceu passa no validador estrito
    v = validar(destino, estrito=True)
    if not v["ok"]:
        raise ValueError("frente gerada nao passou no validador estrito: "
                         + "; ".join(v["problemas"]))
    return {"destino": str(destino), "front_id": nome, "tipo": tipo,
            "arquivos": ["BRIEF.json", "front.json", "scripts/passo_fontes.py"],
            "validacao_estrita": "ok",
            "proximo": "editar front.json com as etapas reais; "
                       "python3 -m checkpoint_frentes plan . && run ."}


def _sha256(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def _ler_identidade(d: Path, hash_esperado: str):
    """Le checkpoint_frentes/ORIGEM.json (opcao c). Retorna
    (identidade|None, problemas, confere). `confere` so e True se schema,
    front_id, ckpt_sha256 (== ancora hash_esperado E == ckpt no disco) e
    todo arquivo listado conferem. O artefato declara; quem ancora e o
    hash esperado fora do pacote."""
    alvo = d / ORIGEM_ARQUIVO
    if not alvo.exists():
        return None, [], False
    try:
        ident = json.loads(alvo.read_bytes()[:256 * 1024])
    except Exception as e:
        return {}, [f"origem_divergente: {ORIGEM_ARQUIVO} ilegivel: "
                    f"{type(e).__name__}"], False
    if not isinstance(ident, dict):
        return {}, [f"origem_divergente: {ORIGEM_ARQUIVO} nao e objeto JSON"], False
    p = []
    if ident.get("schema") != SCHEMA_ORIGEM:
        p.append(f"origem_divergente: ORIGEM schema={ident.get('schema')!r} "
                 f"!= {SCHEMA_ORIGEM!r}")
    if ident.get("front_id") != BIBLIOTECA_FRONT_ID:
        p.append(f"origem_divergente: ORIGEM front_id={ident.get('front_id')!r} "
                 f"!= {BIBLIOTECA_FRONT_ID!r}")
    ckpt = d / "checkpoint_frentes/ckpt.py"
    h_real = _sha256(ckpt) if ckpt.exists() else None
    if ident.get("ckpt_sha256") != hash_esperado:
        p.append("origem_divergente: ORIGEM ckpt_sha256 nao confere com a "
                 "ancora do validador (hash esperado fora do pacote)")
    if h_real != hash_esperado:
        p.append(f"origem_divergente: ckpt.py no disco sha256={h_real} "
                 "!= ancora do validador")
    arquivos = ident.get("arquivos")
    if arquivos is not None:
        if not isinstance(arquivos, dict) or not arquivos:
            p.append("origem_divergente: ORIGEM arquivos nao e mapa nao-vazio")
        else:
            for rel, h in sorted(arquivos.items()):
                if not isinstance(rel, str) or ".." in Path(rel).parts \
                        or not rel.startswith("checkpoint_frentes/"):
                    p.append(f"origem_divergente: ORIGEM arquivo fora do "
                             f"pacote: {rel!r}")
                elif not (d / rel).exists():
                    p.append(f"origem_divergente: arquivo do pacote ausente: {rel}")
                elif _sha256(d / rel) != h:
                    p.append(f"origem_divergente: arquivo do pacote "
                             f"divergente: {rel}")
            if arquivos.get("checkpoint_frentes/ckpt.py") != ident.get("ckpt_sha256"):
                p.append("origem_divergente: ORIGEM arquivos[ckpt.py] != ckpt_sha256")
    return ident, p, not p


def validar(d: Path, estrito=False, origem=None, biblioteca_hash=None) -> dict:
    """Auditoria somente-leitura. estrito=nascimento (schema obrigatorio);
    padrao=auditoria (legado mapeado/ausente vira aviso classificado)."""
    d = Path(d)
    problemas, avisos = [], []
    origem_dir = Path(origem or os.environ.get(
        "CHECKPOINT_FRENTES_ORIGEM", ORIGEM_PADRAO)).expanduser()
    hash_esperado = biblioteca_hash or CKPT_SHA256
    identidade, id_problemas, id_confere = _ler_identidade(d, hash_esperado)
    # origem-pacote (tools/): identidade no pacote + caminho declarado.
    # Sem os dois, nada muda: front ausente/fork continuam problema.
    eh_pacote_origem = bool(id_confere
                            and d.resolve() == origem_dir.resolve())
    # tools/ com artefato no caminho declarado nao e frente mesmo quando
    # divergente: o problema e a divergencia, nao "front.json ausente".
    eh_tools_origem = bool(identidade is not None
                           and d.resolve() == origem_dir.resolve())
    brief = spec = None
    formato = "ausente"
    mapeado = {"nome": None, "fonte_nome": None,
               "objetivo": None, "fonte_objetivo": None}
    bp, fp = d / "BRIEF.json", d / "front.json"
    if not bp.exists():
        if eh_tools_origem:
            formato = "origem_pacote"
            avisos.append("biblioteca_origem_pacote: tools/ nao e frente; "
                          "identidade vem de checkpoint_frentes/ORIGEM.json")
        elif estrito:
            problemas.append("BRIEF.json ausente (brief nao pode morar em front.json)")
        else:
            avisos.append("brief_ausente_legado: BRIEF.json ausente (pre-kit); "
                          "identidade/objetivo vem do front.json; nao migrar a forca")
    else:
        try:
            brief = json.loads(bp.read_bytes()[:256 * 1024])
        except Exception as e:
            formato = "ilegivel"
            problemas.append(f"BRIEF.json ilegivel: {type(e).__name__}")
    if not fp.exists():
        if not eh_tools_origem:
            problemas.append("front.json ausente (frente sem checkpoint declarado)")
    else:
        try:
            spec = json.loads(fp.read_bytes()[:256 * 1024])
            ckpt.validate_spec(spec)
        except Exception as e:
            problemas.append(f"front.json invalido: {e}")
            spec = None
    if isinstance(brief, dict):
        mapeado = mapear_brief_legado(brief)
        schema_problemas = validar_brief_schema(brief)
        if brief.get("schema") == SCHEMA_BRIEF:
            formato = "schema" if not schema_problemas else "schema_invalido"
            problemas += schema_problemas
        elif estrito:
            formato = "legado"
            problemas.append("BRIEF formato livre legado em modo estrito "
                             "(nascimento exige schema brief-frente/1): "
                             + "; ".join(schema_problemas))
        else:
            formato = "legado"
            avisos.append(
                "brief_legado_mapeado: formato livre sem schema; "
                f"nome={mapeado['nome']!r} via {mapeado['fonte_nome']}, "
                f"objetivo via {mapeado['fonte_objetivo']}; somente leitura, "
                "ninguem migrado")
            if not mapeado["objetivo"]:
                avisos.append("brief_legado_sem_objetivo_mapeavel: nenhum "
                              "objetivo/objetivos/objetivo_* legivel")
    if spec:
        fid = spec.get("front_id")
        nome_map = mapeado["nome"]
        if nome_map and fid and nome_map != fid:
            # sufixo descritivo entre parenteses nao e identidade
            base = re.sub(r"\s*\(.*\)\s*$", "", nome_map).strip()
            if base == fid or fid.startswith(base + "-") or base.startswith(fid + "-"):
                avisos.append(f"brief_nome_legado_prefixo: {nome_map!r} ~ "
                              f"front_id={fid!r} (identidade = front_id)")
            elif NOME_RE.match(base):
                problemas.append(f"BRIEF nome={nome_map!r} != front_id={fid!r} "
                                 "(identidade slug divergente)")
            else:
                avisos.append(f"brief_nome_legado_descritivo: {nome_map!r} nao "
                              f"e slug; identidade = front_id={fid!r}")
        obj_spec = spec.get("params", {}).get("objetivo")
        if formato == "schema" and mapeado["objetivo"] and obj_spec \
                and mapeado["objetivo"] != obj_spec:
            avisos.append("objetivo do BRIEF difere do params do front.json "
                          "(params entram na chave: mudar refaz tudo)")
        tipo = (brief or {}).get("tipo") or spec.get("params", {}).get("tipo")
        # corpo tambem se reconhece pela etapa de julgamento declarada
        tem_julgamento = any(s["fn"] == "manual" and "julgamento" in s["name"]
                             for s in spec["steps"])
        if tipo == "corpo" and not tem_julgamento:
            problemas.append("frente de corpo sem etapa manual de julgamento "
                             "visual (risco de anunciar sem olhar)")
    # origem vs fork: identidade completa ou problema
    eh_origem = False
    if identidade is not None and d.resolve() != origem_dir.resolve():
        problemas.append(f"identidade_origem_fora_da_origem: {ORIGEM_ARQUIVO} "
                         "fora do caminho declarado da origem (identidade "
                         "nao viaja com copia; copiar a biblioteca e fork)")
    elif identidade is not None and id_problemas:
        problemas += id_problemas
    for fork in ("checkpoint_frentes/ckpt.py", "ckpt.py"):
        alvo = d / fork
        if not alvo.exists() and not alvo.is_symlink():
            continue
        resolvido = alvo.resolve()
        origem_ckpt = (origem_dir / "checkpoint_frentes/ckpt.py").resolve()
        if alvo.is_symlink() and resolvido == origem_ckpt:
            avisos.append(f"link_para_biblioteca_origem: {fork} resolve para "
                          "a origem declarada (nao e copia)")
            continue
        h = _sha256(alvo)
        if (eh_pacote_origem and fork == "checkpoint_frentes/ckpt.py"
                and (spec is None
                     or spec.get("front_id") == BIBLIOTECA_FRONT_ID)):
            eh_origem = True
            avisos.append("biblioteca_origem: caminho declarado + ORIGEM.json "
                          "+ sha256 ancorado conferem; ela E a origem, nao fork")
        elif (d.resolve() == origem_dir.resolve() and h == hash_esperado
                and (spec or {}).get("front_id") == BIBLIOTECA_FRONT_ID
                and fork == "checkpoint_frentes/ckpt.py"):
            eh_origem = True
            avisos.append("biblioteca_origem: caminho declarado + sha256 + "
                          "front_id conferem; ela E a origem, nao fork")
        elif d.resolve() == origem_dir.resolve():
            problemas.append(f"origem_divergente: {fork} no caminho da origem "
                             f"mas sha256/front_id nao conferem (sha256={h})")
        elif h == hash_esperado:
            problemas.append(f"fork/copia da biblioteca dentro da frente: {fork} "
                             "byte-identico a origem (biblioteca e unica, via PYTHONPATH)")
        else:
            problemas.append(f"fork/copia da biblioteca dentro da frente: {fork} "
                             f"modificado (sha256={h} != origem)")
    return {"dir": str(d), "ok": not problemas,
            "modo": "estrito" if estrito else "auditoria",
            "formato_brief": formato, "brief_mapeado": mapeado,
            "biblioteca_origem": eh_origem,
            "identidade_origem": eh_pacote_origem,
            "problemas": problemas, "avisos": avisos,
            "front_id": (spec or {}).get("front_id")}


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(prog="gerar_frente")
    ap.add_argument("--nome"); ap.add_argument("--tipo", choices=["corpo", "infra"])
    ap.add_argument("--objetivo"); ap.add_argument("--destino")
    ap.add_argument("--raiz", default=str(Path(__file__).resolve().parent.parent),
                    help="raiz permitida de escrita (padrao: scratch do gerador)")
    ap.add_argument("--somente-validar", action="store_true",
                    help="imprime BRIEF+front gerados sem escrever nada")
    ap.add_argument("--validar", metavar="DIR",
                    help="audita frente existente, somente leitura")
    ap.add_argument("--estrito", action="store_true",
                    help="com --validar: nascimento (schema obrigatorio)")
    ap.add_argument("--origem", help="dir declarado da biblioteca-origem")
    ap.add_argument("--biblioteca-hash", help="sha256 esperado do ckpt.py origem")
    a = ap.parse_args(argv)
    try:
        if a.validar:
            r = validar(Path(a.validar).expanduser(), estrito=a.estrito,
                        origem=a.origem, biblioteca_hash=a.biblioteca_hash)
            print(json.dumps(r, indent=1, ensure_ascii=False))
            return 0 if r["ok"] else 2
        if not (a.nome and a.tipo and a.objetivo):
            ap.error("gerar exige --nome --tipo --objetivo (ou --validar DIR)")
        if a.somente_validar:
            brief, spec = montar(a.nome, a.tipo, a.objetivo)
            print(json.dumps({"BRIEF.json": brief, "front.json": spec},
                             indent=1, ensure_ascii=False, sort_keys=True))
            return 0
        if not a.destino:
            ap.error("gerar exige --destino (ou --somente-validar)")
        r = gerar(a.nome, a.tipo, a.objetivo,
                  Path(a.destino).expanduser(), Path(a.raiz).expanduser())
        print(json.dumps(r, indent=1, ensure_ascii=False))
        return 0
    except (ValueError, ckpt.SpecError) as e:
        print(f"recusado: {e}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
