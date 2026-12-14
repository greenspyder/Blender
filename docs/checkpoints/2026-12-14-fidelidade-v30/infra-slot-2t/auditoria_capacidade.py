#!/usr/bin/env python3
"""Auditoria somente leitura das frentes vivas (2t): capacidade de render
2t (achados provados na copia 2s antes do patch, probe somente leitura
em arvore simulada): spawn de Godot em codigo/config fora da lista da
2s (.go exec.Command, .rs Command::new, .ipynb, .yml de workflow,
Dockerfile, CMakeLists.txt execute_process, .toml de task, .pyz) e em
.ps1 UTF-16 (decode utf-8/ignore quebrava "godot" com NULs) lia
sem_evidencia limpo; frente running com prefixo infra-render-slot-
(nao a propria) era excluida do roster em silencio; indeterminada com
render.py editado ha 1min na raiz mas dir/docs antigos sumia das
indeterminadas; comparar_snapshot era cego a listas de topo com o
mesmo total e membros trocados (indeterminadas/desconhecidos/
duplicadas/divergentes) e a capacidade_resumo/adocao_resumo/
status_checkpoint/total_dirs. Correcoes fail-closed, sem afrouxar:
extensoes/nomes de codigo e config executavel comuns examinados em
qualquer profundidade/poda (exceto __pycache__), decode UTF-16/32
com/sem BOM por heuristica de NUL, spawn Go/Rust/PS/CMake no regex;
so a propria frente sai do roster (prefixo nao exclui); recencia da
indeterminada inclui mtime das entradas da raiz; comparar_snapshot
inclui listas/resumos de topo (lista acima do teto/tipo errado =
malformado, eco limitado; contagem /proc fora: volatil, nao e
roster). Nenhuma classificacao valida afrouxa: evidencia so aparece,
roster so cresce, deriva so sinaliza mais.
2s (achados provados na copia 2r antes do patch, probe somente leitura
em arvore simulada): roster ainda invisivel em quatro vias — codigo
executavel com shebang e sufixo qualquer (render.txt/render.py.bak
chmod +x), .pyw, .js (child_process) e Makefile com spawn de Godot, e
main.tscn (projeto Godot), liam sem_evidencia limpo; frente running em
dir oculto (.oculta) era excluida do roster em silencio; indeterminada
era julgada so pelo mtime do dir (checkpoint de status desconhecido
escrito ha 1min com dir antigo sumia das indeterminadas); e
comparar_snapshot era cego a indeterminadas_total/
status_desconhecidos_total/identidades_duplicadas_total/
store_real_existe/frentes_vivas_declaradas divergente da lista e, por
viva, a identidade/tipo_brief/resposta_esperada/scan_nao_examinados/
gate_hits/evidencia (deriva=False com mundo mudado). Correcoes
fail-closed, sem afrouxar: executavel com shebang (qualquer sufixo) e
extensoes/nomes de codigo comuns examinados em qualquer
profundidade/poda (exceto __pycache__), .tscn/.tres = evidencia fraca
de projeto; dir oculto entra no roster (exceto .slot-exclusivo, o
store declarado); recencia da indeterminada = max mtime de
dir/checkpoint/front/BRIEF/DONE; comparar_snapshot inclui campos de
topo e por viva (declaradas != lista = malformado; lista de exemplos
acima do teto = malformado; eco limitado). Nenhuma classificacao
valida afrouxa: evidencia so aparece, roster so cresce, deriva so
sinaliza mais.
2r (achados provados na copia 2q antes do patch, probe somente leitura
em arvore simulada): o scan ainda omitia em silencio codigo fora do
recorte — spawn de Godot em a/b/c/render.py (profundidade>3),
out/render.py (poda), render.PY (sufixo case-sensitive), executavel
sem extensao, main.gd (GDScript fora da lista) e atras de symlink de
diretorio (rglob nao desce em symlink de dir) lia sem_evidencia
limpo, sem scan_incompleto, com "sem-render esperado"; e mudanca de
scan_nao_examinados_total entre snapshots (33->34) nao era deriva.
Correcoes fail-closed, sem afrouxar: codigo (.py/.sh/.gd, sufixo
case-insensitive) e executavel sem extensao examinados em qualquer
profundidade/poda (exceto __pycache__), dentro dos tetos SCAN_MAX/
DOC_MAX (acima = nao_examinado sinalizado); .gd/.godot = evidencia
fraca de projeto Godot e OS.create_process/OS.execute em .gd =
forte; symlink de diretorio ou quebrado = scan_incompleto
sinalizado, nunca seguido (seguir escaparia da frente/ciclo); docs
.md/.json mantem profundidade/poda (resultados/out contem a propria
auditoria com sha do gate: escanear doc ali fabricaria adocao —
auto-evidencia) mas com sufixo case-insensitive; comparar_snapshot
inclui scan_nao_examinados_total nas mudancas. Nenhuma classificacao
valida afrouxa: evidencia so aparece ou incompleto e sinalizado.
2q (achados provados na copia 2p antes do patch, probe somente leitura
em arvore simulada): JSON nao-estrito FABRICAVA status/identidade —
chave duplicada last-wins ({"status":"running","status":"done"} sumia
do roster sem sinal; ordem inversa inventava viva), byte UTF-8
invalido apagado por decode(errors="ignore") virava "running"/"a"
limpos e identidade nao-divergente, NaN/Infinity/1e999 aceitos como
numero; arquivo elegivel acima de DOC_MAX (ou erro de leitura) sumia
do scan em silencio (spawn de Godot atras de render.py >300KB =
sem_evidencia + "sem-render esperado", sem nenhum sinal); flip de
scan_truncado entre snapshots nao era deriva; surrogate solto no
front_id ou nome de dir com bytes invalidos crashava a escrita do
JSON da auditoria (UnicodeEncodeError). Correcoes fail-closed, sem
afrouxar: _ler_json estrito (UTF-8 estrito, chave duplicada em
qualquer nivel = ilegivel via object_pairs_hook, NaN/Infinity via
parse_constant e float nao-finito via parse_float rejeitados,
surrogate solto = ilegivel); scan sinaliza scan_incompleto +
scan_nao_examinados_total/exemplos (nunca silencioso; capacidade
classifica pelo examinado e o incompleto fica visivel p/ o
coordenador = NO-GO ate confirmar, igual scan_truncado);
comparar_snapshot inclui scan_truncado/scan_incompleto nas mudancas;
eco/nomes de saida sem surrogate (JSON sempre registravel).
Nenhuma classificacao valida muda: doc bem-formado do kit classifica
igual a 2p.
2p (achados provados na copia 2o antes do patch, probe somente leitura
em arvore simulada): status nao-texto (lista/dict em checkpoint.json)
CRASHAVA a auditoria inteira (TypeError unhashable em
`status in _STATUS_CONHECIDOS`, set membership) — uma frente com
checkpoint malformado derrubava o roster de todas (fail-open por
crash: sem auditoria, sem denominador); gate_cliente.py era hasheado
sem teto de bytes (20MB lidos inteiros; gate real 2g tem 10675B);
scan rglob sem teto de itens (3000 arquivos = 4,37s numa frente);
comparar_snapshot sem teto de vivas (200k = 8,07s); leitura de doc/
scan era stat+teto+read_text (arquivo que cresce entre stat e read
fura o teto). Correcoes fail-closed, sem afrouxar: status so conta
se tipo str exato conhecido (nao-texto = desconhecido/indeterminada
recente, eco placeholder); GATE_MAX=1_000_000B (acima =
gate_copia_divergente sem hashear); SCAN_MAX=2000 entradas/frente
com scan_truncado sinalizado (nunca silencioso); snapshot
VIVAS_MAX=4096 (acima = malformado/deriva, processa ate o teto,
vivas_antes/agora brutos); leitura limitada de verdade (read
teto+1, nao stat+read inteiro). Nenhuma classificacao valida muda:
frente real bem-formada classifica igual a 2o.
2o (achados provados na copia 2n antes do patch): eco da auditoria
ainda floodava — status/tipo_brief/identidade declarados de 200k chars
geravam JSON de ~1,2MB (status virava chave do contador); BRIEF.json
nome (identidade do kit v3) nao era conferido (divergente passava
limpo); status_desconhecidos truncava em 40 SEM total (truncamento
silencioso = denominador escondido); checkpoint/front/BRIEF eram lidos
inteiros sem teto e gate_cliente via read_bytes; comparar_snapshot
quebrava com snapshot malformado (TypeError/KeyError), colapsava
frente duplicada sem sinal e floodava mudancas (~307KB). Correcoes:
eco limitado (<=64 chars/placeholder de tipo) em status/tipo/
identidade, BRIEF nome na identidade (presente e != dir e != canonico
= divergente), totais em toda lista truncada, leitura de docs com
teto DOC_MAX=300000 (acima = ilegivel, fail-closed), hash do gate em
fluxo, comparar_snapshot fail-closed (malformado/duplicado = deriva
sinalizada, eco limitado com totais, nunca excecao).
2n: identidade declarada (checkpoint/front.json front_id) conferida
contra o nome do dir — divergencia real no roster 2m
(titjob-protoW dir x titjob-protow front_id canonico: roster pelo dir
e nao-canonico e o ack canonico viraria desconhecido) agora e
sinalizada (identidade_divergente, front_id_canonico p/ o ack) e
status desconhecido/ilegivel recente entra nas indeterminadas (antes
sumia do roster E das indeterminadas: denominador menor = GO
espurio). Classificacao capacidade/adocao herdada da 2k/2j.
+ evidencia de adocao do gate 2g. Evolui a auditoria 2i/2f (que so media
adocao generica 0/20) classificando quem deve responder o que na rodada
de ack. Le apenas checkpoint.json/BRIEF.json, arquivos pequenos de codigo/
docs das frentes vivas declaradas, mtime, existencia do store real e
contagem /proc comm. NAO escreve fora do --out do chamador, NAO migra,
NAO sinaliza processo, NAO cria store, NAO envia steer.

Classificacao (evidencia textual, nao prova de runtime):
- capacidade provavel: codigo (.py/.sh) com spawn de Godot/headless/render
  ou uso do gate; possivel: doc/BRIEF menciona Godot/render ou tipo corpo;
  sem_evidencia: nada disso (ainda assim entra no roster: silencio de
  qualquer viva = NO-GO, fail-closed contra falso-negativo da auditoria).
- adocao: gate_2g_evidencia (sha pinado 2g ou ack-gate 2g no texto, ou
  gate_cliente.py com hash exato 2g), gate_generica_ou_2e, nenhuma.
"""
from __future__ import annotations
import argparse, hashlib, json, math, os, re, time
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path

from ack_gate import GATE_SHA256, GATE_2E_SHA256, front_id_canonico

_RE_SPAWN = re.compile(
    r"subprocess\.(run|Popen|call|check_output|check_call)|os\.system|"
    r"os\.exec|os\.posix_spawn|create_subprocess|pty\.spawn|Popen\(|"
    r"child_process|execSync|spawnSync|"  # 2s: js/python exec
    r"exec\.Command|Command::new|Start-Process|execute_process|"
    r"ProcessBuilder|os/exec")  # 2t: go/rust/ps/cmake/java
_RE_GODOT = re.compile(r"godot", re.I)
_RE_HEADLESS = re.compile(r"--headless|--rendering-driver|--quit-after")
_RE_SPAWN_GD = re.compile(r"OS\.(create_process|execute)\s*\(")  # 2r
_MARCAS_GATE = ("gate_cliente", "pode_iniciar_godot", ".slot-exclusivo",
                "ack-gate")
_PODA = {"resultados", "renders", "prints", "__pycache__", "out"}
# 2s: codigo alem de .py/.sh/.gd; executavel com shebang entra por
# qualquer sufixo (render.txt chmod +x e script, nao doc)
_SUFIXOS_CODIGO = {".py", ".pyw", ".pyz", ".pyx", ".sh", ".bash",
                   ".zsh", ".fish", ".gd", ".js", ".mjs", ".cjs", ".ts",
                   ".cs", ".csx", ".fsx", ".lua", ".rb", ".pl", ".php",
                   ".ps1", ".bat", ".cmd",
                   # 2t: linguagens/config executavel fora da 2s
                   ".go", ".rs", ".c", ".h", ".cpp", ".cc", ".cxx",
                   ".hpp", ".java", ".kt", ".kts", ".swift", ".dart",
                   ".scala", ".groovy", ".gradle", ".r", ".jl", ".ex",
                   ".exs", ".erl", ".hrl", ".hs", ".ml", ".clj", ".cljs",
                   ".vim", ".el", ".awk", ".nim", ".zig", ".ipynb",
                   ".yml", ".yaml", ".toml", ".mk", ".cmake"}
_NOMES_CODIGO = {"makefile", "gnumakefile", "justfile",
                 # 2t: nomes canonicos (comparados em minusculas)
                 "dockerfile", "containerfile", "jenkinsfile",
                 "vagrantfile", "rakefile", "gemfile", "cmakelists.txt",
                 "meson.build", "sconstruct", "sconscript", "wscript",
                 "build", "build.bazel", "workspace", "earthfile",
                 "procfile", "brewfile", "podfile", "fastfile"}
_SUFIXOS_PROJETO = {".gd", ".godot", ".tscn", ".tres"}
DOC_MAX = 300_000  # teto de leitura checkpoint/front/BRIEF (2o)
ECO_MAX = 64       # teto de eco por lista/texto declarado (2o)
GATE_MAX = 1_000_000   # teto bytes gate_cliente p/ hash (2p; 2g=10675B)
SCAN_MAX = 2000        # teto entradas examinadas/frente no scan (2p)
VIVAS_MAX = 4096       # teto vivas/snapshot em comparar_snapshot (2p)
_STATUS_CONHECIDOS = {"running", "aguardando_manual", "done"}


def _seguro(x):
    """Texto sempre registravel em JSON/UTF-8 (2q): surrogate solto
    (escape \\ud800 no doc ou nome de dir com bytes invalidos via
    surrogateescape) vira U+FFFD; sem isso a escrita do JSON da
    auditoria crashava com UnicodeEncodeError."""
    return x.encode("utf-8", "replace").decode("utf-8")


def _eco(x):
    """Eco limitado de valor declarado: texto truncado, nao-texto vira
    placeholder de tipo; None fica None. Nunca devolve o valor cru."""
    if x is None or type(x) is bool:
        return x
    if type(x) is int and abs(x) <= 10**12:  # 2r: total legivel
        return x
    if type(x) is str:
        return _seguro(x[:ECO_MAX])
    return f"<{type(x).__name__}>"


def _ler_limitado(p: Path, teto: int):
    """Bytes ate teto, ou None se acima/erro. Le teto+1 de verdade
    (2p): stat+read_text furava o teto se o arquivo crescesse entre
    o stat e a leitura (TOCTOU de tamanho)."""
    try:
        with p.open("rb") as f:
            dados = f.read(teto + 1)
    except OSError:
        return None
    return dados if len(dados) <= teto else None


def _sem_chave_duplicada(pares):
    """object_pairs_hook (2q): chave duplicada em qualquer nivel =
    ilegivel. Last-wins fabricava status (running->done sumia do
    roster); outro leitor pode ver o primeiro valor ou rejeitar —
    ambiguidade nunca resolvida por leniencia."""
    doc = {}
    for k, v in pares:
        if k in doc:
            raise ValueError("chave_duplicada")
        doc[k] = v
    return doc


def _constante_invalida(nome):
    raise ValueError(f"constante_nao_json:{nome}")


def _float_finito(s):
    v = float(s)
    if not math.isfinite(v):  # 1e999 -> inf nao e numero JSON valido
        raise ValueError("float_nao_finito")
    return v


def _tem_surrogate_solto(doc):
    pilha = [doc]
    while pilha:
        x = pilha.pop()
        if type(x) is str:
            if any(0xD800 <= ord(c) <= 0xDFFF for c in x):
                return True
        elif type(x) is dict:
            pilha.extend(x.keys()); pilha.extend(x.values())
        elif type(x) is list:
            pilha.extend(x)
    return False


def _ler_json(p: Path):
    """(doc, ilegivel): doc JSON ESTRITO com teto de tamanho (2q):
    UTF-8 estrito (byte invalido nao e apagado p/ fabricar
    status/identidade), sem chave duplicada, sem NaN/Infinity/float
    nao-finito, sem surrogate solto. Acima do teto ou qualquer erro
    = (None, True) fail-closed, sem ler o arquivo inteiro."""
    dados = _ler_limitado(p, DOC_MAX)
    if dados is None:
        return None, True
    try:
        doc = json.loads(dados.decode("utf-8"),
                         object_pairs_hook=_sem_chave_duplicada,
                         parse_constant=_constante_invalida,
                         parse_float=_float_finito)
    except Exception:
        return None, True
    if _tem_surrogate_solto(doc):
        return None, True
    return doc, False


def _decodificar(dados: bytes) -> str:
    """Texto do scan (2t): UTF-16/32 com BOM, ou sem BOM por
    heuristica de NUL (ps1 salvo em UTF-16LE: decode utf-8/ignore
    quebrava "godot" em g\\0o\\0d... e o spawn sumia). Sem sinal,
    utf-8/ignore como antes."""
    for bom, enc in ((b"\xff\xfe\x00\x00", "utf-32"),
                     (b"\x00\x00\xfe\xff", "utf-32"),
                     (b"\xff\xfe", "utf-16"), (b"\xfe\xff", "utf-16")):
        if dados.startswith(bom):
            return dados.decode(enc, errors="ignore")
    amostra = dados[:4096]
    if len(amostra) >= 4 and b"\x00" in amostra:
        impar = sum(1 for i in range(1, len(amostra), 2)
                    if amostra[i] == 0)
        par = sum(1 for i in range(0, len(amostra), 2)
                  if amostra[i] == 0)
        if impar > len(amostra) // 8 and par == 0:
            return dados.decode("utf-16-le", errors="ignore")
        if par > len(amostra) // 8 and impar == 0:
            return dados.decode("utf-16-be", errors="ignore")
    return dados.decode(errors="ignore")


def _scan_frente(p: Path):
    forte, fraca, gate_hits, adocao = [], [], [], "nenhuma"
    gc = p / "gate_cliente.py"
    if gc.is_file():
        # 2p: teto de bytes antes/durante o hash (gate gigante nao
        # consome a auditoria; acima do teto ja e copia divergente)
        try:
            _tam = gc.stat().st_size
        except OSError:
            _tam = None
        if _tam is None or _tam > GATE_MAX:
            adocao = "gate_copia_divergente"
            gate_hits.append("gate_cliente.py tamanho_acima_do_teto")
            _tam = -1
        h = None
        if _tam >= 0:
            try:
                _h = hashlib.sha256()
                _lidos = 0
                with gc.open("rb") as _f:  # fluxo com teto real (2p)
                    for _bloco in iter(lambda: _f.read(65536), b""):
                        _lidos += len(_bloco)
                        if _lidos > GATE_MAX:
                            break
                        _h.update(_bloco)
                h = _h.hexdigest() if _lidos <= GATE_MAX else None
            except OSError:
                h = None
        if h is not None:
            if h == GATE_SHA256:
                adocao = "gate_2g_evidencia"
            elif h == GATE_2E_SHA256:
                adocao = "gate_2e"
            else:
                adocao = "gate_copia_divergente"
            gate_hits.append(f"gate_cliente.py sha256={h}")
        elif adocao == "nenhuma":
            adocao = "gate_copia_divergente"
    examinadas, truncado = 0, False
    nao_examinados = []  # 2q: elegivel nao lido nunca some em silencio
    for f in p.rglob("*"):
        examinadas += 1
        if examinadas > SCAN_MAX:  # 2p: teto sinalizado, nunca silencioso
            truncado = True
            break
        rel = f.relative_to(p)
        nome = str(rel)
        if f.is_symlink() and (f.is_dir() or not f.exists()):
            # 2r: rglob nao desce em symlink de diretorio e link
            # quebrado nao e arquivo: evidencia atras dele nao some
            # em silencio nem e seguida (escaparia da frente/ciclo)
            nao_examinados.append(nome + "/ (symlink)")
            continue
        if "__pycache__" in rel.parts or not f.is_file():
            continue
        sufixo = f.suffix.lower()  # 2r: .PY/.SH/.MD nao escapam
        eh_codigo = (sufixo in _SUFIXOS_CODIGO
                         or f.name.lower() in _NOMES_CODIGO)  # 2t
        if not eh_codigo:
            try:  # 2r/2s: executavel e codigo potencial
                _exec = bool(f.stat().st_mode & 0o111)
            except OSError:
                nao_examinados.append(nome)  # stat falhou: sinaliza
                continue
            if _exec and sufixo == "":
                eh_codigo = True
            elif _exec:
                # 2s: shebang decide (binario executavel nao e lido
                # inteiro; script disfarcado de .txt/.bak e codigo)
                try:
                    with f.open("rb") as _f:
                        eh_codigo = _f.read(2) == b"#!"
                except OSError:
                    nao_examinados.append(nome)
                    continue
        eh_projeto_godot = sufixo in _SUFIXOS_PROJETO
        if eh_codigo or eh_projeto_godot:
            pass  # 2r: codigo em qualquer profundidade/poda
        elif sufixo in (".md", ".json"):
            # doc mantem recorte: resultados/out tem a propria
            # auditoria (sha do gate) = auto-evidencia de adocao
            if len(rel.parts) > 3 or any(d in _PODA for d in rel.parts):
                continue
        else:
            continue
        dados = _ler_limitado(f, DOC_MAX)  # 2p: teto real na leitura
        if dados is None:
            # 2q: acima do teto ou erro de leitura = scan incompleto
            # sinalizado (spawn/gate atras de arquivo grande nao vira
            # sem_evidencia limpo em silencio)
            nao_examinados.append(nome)
            continue
        t = _decodificar(dados)  # 2t: UTF-16 nao esconde spawn
        if eh_codigo:
            if (_RE_GODOT.search(t) and (_RE_SPAWN.search(t)
                                         or _RE_HEADLESS.search(t))):
                forte.append(nome)
            elif sufixo == ".gd" and _RE_SPAWN_GD.search(t):
                forte.append(nome)  # 2r: GDScript que spawna processo
            elif "render" in f.name.lower() and _RE_GODOT.search(t):
                forte.append(nome)
        if (_RE_GODOT.search(t) or "render" in t.lower()
                or eh_projeto_godot):  # 2r: presenca .gd/.godot
            fraca.append(nome)
        if any(m in t for m in _MARCAS_GATE):
            gate_hits.append(nome)
            if adocao == "nenhuma":
                adocao = "gate_generica"
        if GATE_SHA256 in t or "ack-gate 2g" in t:
            adocao = "gate_2g_evidencia"
    tipo = None
    brief = p / "BRIEF.json"
    if brief.is_file():
        _doc, _ileg = _ler_json(brief)
        if not _ileg and isinstance(_doc, dict):
            tipo = _eco(_doc.get("tipo"))  # 2o: eco limitado
    if forte or gate_hits:
        capacidade = "provavel"
    elif fraca or tipo == "corpo":
        capacidade = "possivel"
    else:
        capacidade = "sem_evidencia"
    esperado = ("ack-gate 2g <sha> ou sem-render (compromisso)"
                if capacidade != "sem_evidencia"
                else "sem-render esperado; silencio ainda = NO-GO")
    return {"capacidade_render": capacidade, "tipo_brief": tipo,
            "scan_entradas_examinadas": min(examinadas, SCAN_MAX),
            "scan_truncado": truncado,
            "scan_incompleto": bool(nao_examinados),
            "scan_nao_examinados_total": len(set(nao_examinados)),
            "scan_nao_examinados": [_seguro(x) for x in
                                    sorted(set(nao_examinados))[:5]],
            "evidencia_forte": [_seguro(x) for x in
                                sorted(set(forte))[:5]],
            "evidencia_fraca_total": len(set(fraca)),
            "gate_hits": [_seguro(x) for x in
                          sorted(set(gate_hits))[:5]], "adocao": adocao,
            "resposta_esperada": esperado}


def _identidade(p: Path, ck_doc):
    """dir x checkpoint.front_id x front.json.front_id x BRIEF.nome
    (somente leitura, docs com teto). Canonico p/ ack = checkpoint,
    senao front.json, senao dir — so se canonico; divergencia nunca
    resolvida por normalizacao. Eco limitado (2o): valor declarado
    gigante/nao-texto nao flooda o JSON. BRIEF nome ausente (frente
    antiga sem BRIEF/schema) nao diverge sozinho; presente e diferente
    do dir E do canonico = divergente (identidade do kit v3)."""
    ck_id = ck_doc.get("front_id") if isinstance(ck_doc, dict) else None
    fj_id = None
    fj = p / "front.json"
    if fj.is_file():
        doc, ileg = _ler_json(fj)
        fj_id = ("ilegivel" if ileg else
                 doc.get("front_id") if isinstance(doc, dict) else None)
    brief_nome = None
    bf = p / "BRIEF.json"
    if bf.is_file():
        doc, ileg = _ler_json(bf)
        brief_nome = ("ilegivel" if ileg else
                      doc.get("nome") if isinstance(doc, dict) else None)
    canonico = next((x for x in (ck_id, fj_id, p.name)
                     if front_id_canonico(x)), None)
    divergente = not (ck_id == p.name and fj_id == p.name)
    if (brief_nome is not None and brief_nome != p.name
            and brief_nome != canonico):
        divergente = True
    return {"front_id_canonico": canonico,
            "identidade_divergente": divergente,
            "identidade": {"dir": _seguro(p.name), "checkpoint": _eco(ck_id),
                           "front_json": _eco(fj_id),
                           "brief": _eco(brief_nome)}}

def auditar(scratch: Path, agora=None):
    agora = time.time() if agora is None else agora
    vivas, indeterminadas, status_cont = [], [], Counter()
    status_desconhecidos = []
    total_dirs = 0
    propria = Path(__file__).resolve().parent.name
    for p in sorted(scratch.iterdir()):
        # 2s: dir oculto entra (frente .oculta running sumia do
        # roster); so o store declarado fica fora
        if not p.is_dir() or p.name == ".slot-exclusivo":
            continue
        if p.name == propria:
            continue  # 2t: so a propria; prefixo infra-render-slot-
            # de outra frente running nao a exclui do roster
        total_dirs += 1
        status, ck_doc = None, None
        ck = p / "checkpoint.json"
        if ck.is_file():
            ck_doc, _ileg = _ler_json(ck)  # 2o: teto de leitura
            status = ("ilegivel" if _ileg else
                      ck_doc.get("status")
                      if isinstance(ck_doc, dict) else "ilegivel")
        # 2o: chave do contador limitada (status gigante nao flooda;
        # detalhe truncado vai em status_desconhecidos)
        # 2p: tipo exato antes do set (status lista/dict crashava a
        # auditoria inteira na 2o: TypeError unhashable)
        _chave = (status if type(status) is str
                  and status in _STATUS_CONHECIDOS
                  else "None" if status is None else "desconhecido")
        status_cont[_chave] += 1
        if status in ("running", "aguardando_manual"):
            vivas.append({"frente": _seguro(p.name), "status": status,
                          **_identidade(p, ck_doc), **_scan_frente(p)})
        elif status != "done":
            # 2n: sem checkpoint OU status desconhecido/ilegivel recente
            # = indeterminada (antes o desconhecido sumia dos dois)
            if ck.is_file():
                status_desconhecidos.append(
                    {"frente": _seguro(p.name),
                     "status_declarado": _eco(status)})
            try:
                # 2s: recencia nao e so o dir (editar checkpoint nao
                # toca o mtime do dir): max dos docs de identidade
                _mtimes = [p.stat().st_mtime]
                for _doc in ("checkpoint.json", "front.json",
                             "BRIEF.json", "DONE"):
                    try:
                        _mtimes.append((p / _doc).stat().st_mtime)
                    except OSError:
                        pass
                # 2t: codigo editado na raiz com docs antigos tambem
                # e recencia (so entradas da raiz: custo limitado;
                # editar so arquivo profundo segue limite declarado)
                try:
                    for _e in p.iterdir():
                        try:
                            _mtimes.append(_e.stat().st_mtime)
                        except OSError:
                            pass
                except OSError:
                    pass
                idade_h = (agora - max(_mtimes)) / 3600.0
            except OSError:
                continue
            if idade_h < 2.0:
                indeterminadas.append(
                    {"frente": _seguro(p.name), "idade_mtime_h": round(idade_h, 2),
                     "motivo": ("sem_checkpoint" if not ck.is_file()
                                else "status_desconhecido_ou_ilegivel"),
                     "status_declarado": (None if not ck.is_file()
                                          else _eco(status))})
    godot = 0
    proc = Path("/proc")
    if proc.is_dir():
        for d in proc.iterdir():
            if d.name.isdigit():
                try:
                    if "godot" in (d / "comm").read_text(errors="ignore").lower():
                        godot += 1
                except OSError:
                    pass
    cap = Counter(v["capacidade_render"] for v in vivas)
    ado = Counter(v["adocao"] for v in vivas)
    return {
        "somente_leitura": True, "tocou_frentes_vivas": False,
        "migrou_alguma_frente": False, "criou_store_real": False,
        "enviou_steer": False, "ligou_cordao": False,
        "snapshot_utc": datetime.fromtimestamp(agora, timezone.utc).isoformat(),
        "scratch": str(scratch), "total_dirs": total_dirs,
        "status_checkpoint": dict(status_cont),
        "frentes_vivas_declaradas": len(vivas), "vivas": vivas,
        "capacidade_resumo": dict(cap), "adocao_resumo": dict(ado),
        "adocao_gate_2g_evidencia": f"{ado.get('gate_2g_evidencia', 0)}/{len(vivas)}",
        "store_real_existe": (scratch / ".slot-exclusivo").exists(),
        "godot_processos_contagem_proc": godot,
        "indeterminadas_sem_checkpoint_mtime_2h": indeterminadas[:40],
        "indeterminadas_total": len(indeterminadas),
        "status_desconhecidos": status_desconhecidos[:40],
        "status_desconhecidos_total": len(status_desconhecidos),
        "identidades_divergentes": [
            {"frente": v["frente"],
             "front_id_canonico": v["front_id_canonico"],
             "identidade": v["identidade"]}
            for v in vivas if v["identidade_divergente"]][:ECO_MAX],
        "identidades_divergentes_total": sum(
            1 for v in vivas if v["identidade_divergente"]),
        "identidades_duplicadas": sorted(
            fid for fid, n in Counter(
                v["front_id_canonico"] for v in vivas
                if v["front_id_canonico"]).items() if n > 1)[:ECO_MAX],
        "vivas_scan_truncado_total": sum(
            1 for v in vivas if v["scan_truncado"]),
        "vivas_scan_incompleto_total": sum(
            1 for v in vivas if v["scan_incompleto"]),
        "identidades_duplicadas_total": sum(
            1 for fid, n in Counter(
                v["front_id_canonico"] for v in vivas
                if v["front_id_canonico"]).items() if n > 1),
        "leitura": ("roster da rodada = vivas declaradas conferidas contra a "
                    "lista de agentes do coordenador; divergencia = NO-GO ate "
                    "reconciliar. Sem ack quorum com versao/sha, cordao real "
                    "segue NO-GO; indeterminadas sao risco a confirmar pelo "
                    "coordenador (nao sao agentes steeraveis por esta auditoria); "
                    "identidade divergente/duplicada ou scan_truncado/incompleto "
                    "em viva do roster = NO-GO ate o coordenador "
                    "confirmar o mapeamento dir<->front_id (ack usa "
                    "front_id_canonico, nunca o nome do dir nao-canonico)"),
    }


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--scratch", default=str(Path.home() / "workspace/scratch"))
    ap.add_argument("--out", default=None)
    a = ap.parse_args()
    doc = auditar(Path(a.scratch))
    txt = json.dumps(doc, indent=1, ensure_ascii=False) + "\n"
    if a.out:
        Path(a.out).parent.mkdir(parents=True, exist_ok=True)
        Path(a.out).write_text(txt)
    print(txt)


def comparar_snapshot(anterior, atual):
    """Deriva roster/capacidade/adocao entre dois snapshots de auditoria
    (dicts de auditar()). Puro, somente leitura, nunca levanta excecao
    (2o): snapshot malformado ou frente duplicada = deriva sinalizada
    (fail-closed, nao colapsa em silencio); eco limitado com totais.
    Deriva != erro: e o sinal de re-auditar/congelar roster novo antes
    da rodada; roster congelado que diverge do vivo na hora da coleta
    = NO-GO ate reconciliar."""
    def mapa(doc):
        malformado, duplicadas, out = [], [], {}
        if type(doc) is not dict:  # 2p: tipo exato (subclasse pode mentir)
            return out, ["snapshot_nao_objeto"], duplicadas, 0
        vivas = doc.get("vivas", [])
        if type(vivas) is not list:
            return out, ["vivas_nao_lista"], duplicadas, 0
        # 2s: total declarado divergente da lista = snapshot
        # malformado (19 declaradas com lista vazia lia sem deriva)
        _decl = doc.get("frentes_vivas_declaradas")
        if _decl is not None and (type(_decl) is not int
                                  or _decl != len(vivas)):
            malformado.append("declaradas_diverge_da_lista")
        if len(vivas) > VIVAS_MAX:  # 2p: teto; total bruto preservado
            malformado.append("vivas_acima_do_teto")
            vivas = vivas[:VIVAS_MAX]
        for v in vivas:
            if type(v) is not dict or type(v.get("frente")) is not str:
                malformado.append("viva_sem_frente_texto")
                continue
            # 2s: exemplos/identidade acima do teto ou tipo errado =
            # malformado (comparacao/eco sem limite nao)
            for _campo_lista in ("scan_nao_examinados", "gate_hits",
                                 "evidencia_forte"):
                _lv = v.get(_campo_lista)
                if _lv is not None and (type(_lv) is not list
                                        or len(_lv) > ECO_MAX
                                        or any(type(x) is not str
                                               for x in _lv)):
                    malformado.append(f"{_campo_lista}_malformado")
            if v.get("identidade") is not None and \
                    type(v.get("identidade")) is not dict:
                malformado.append("identidade_malformada")
            nome = v["frente"]  # chave integral; eco trunca na saida
            if nome in out:
                duplicadas.append(nome[:ECO_MAX])
                continue
            out[nome] = v
        return out, malformado, duplicadas, len(doc.get("vivas", []))
    a, mal_a, dup_a, total_a = mapa(anterior)
    b, mal_b, dup_b, total_b = mapa(atual)
    malformado = sorted(set(mal_a + mal_b))
    duplicadas = sorted(set(dup_a + dup_b))
    def _eco_campo(campo, valor):
        # 2s: eco limitado de lista/dict (exemplos/identidade)
        # 2t: item dict ecoa raso limitado, nao so placeholder
        if type(valor) is list:
            return [({str(k)[:ECO_MAX]: _eco(v[k])
                      for k in list(v)[:8]} if type(v) is dict
                     else _eco(v)) for v in valor[:5]]
        if type(valor) is dict:
            return {str(k)[:ECO_MAX]: _eco(valor[k])
                    for k in list(valor)[:8]}
        return _eco(valor)
    mudancas = []
    # 2s: campos de topo (indeterminada/desconhecido/duplicada/store
    # novos com vivas iguais liam deriva=False na 2r)
    # 2t: listas de topo com mesmo total e membros trocados e
    # resumos/total_dirs/status_checkpoint tambem sao deriva
    # (contagem /proc fora: volatil, nao e roster)
    for _campo_lista in ("indeterminadas_sem_checkpoint_mtime_2h",
                         "status_desconhecidos",
                         "identidades_duplicadas",
                         "identidades_divergentes"):
        for _doc in (anterior, atual):
            _lv = _doc.get(_campo_lista) if type(_doc) is dict else None
            if _lv is not None and (type(_lv) is not list
                                    or len(_lv) > VIVAS_MAX):
                malformado.append(f"{_campo_lista}_malformado")
    malformado = sorted(set(malformado))
    for campo in ("indeterminadas_total", "status_desconhecidos_total",
                  "identidades_duplicadas_total",
                  "identidades_divergentes_total",
                  "vivas_scan_truncado_total",
                  "vivas_scan_incompleto_total", "store_real_existe",
                  "frentes_vivas_declaradas",
                  "indeterminadas_sem_checkpoint_mtime_2h",
                  "status_desconhecidos", "identidades_duplicadas",
                  "identidades_divergentes", "capacidade_resumo",
                  "adocao_resumo", "status_checkpoint", "total_dirs"):
        if (type(anterior) is dict and type(atual) is dict
                and campo in anterior
                and anterior.get(campo) != atual.get(campo)):
            mudancas.append({"frente": "(snapshot)", "campo": campo,
                             "antes": _eco_campo(campo,
                                                 anterior.get(campo)),
                             "agora": _eco_campo(campo,
                                                 atual.get(campo))})
    for nome in sorted(set(a) & set(b)):
        for campo in ("status", "capacidade_render", "adocao",
                      "front_id_canonico", "identidade_divergente",
                      "scan_truncado", "scan_incompleto",
                      "scan_nao_examinados_total",  # 2q/2r
                      "tipo_brief", "resposta_esperada",  # 2s
                      "scan_nao_examinados", "gate_hits",
                      "evidencia_forte", "evidencia_fraca_total",
                      "identidade"):
            # campo ausente no snapshot velho = instrumento novo, nao deriva
            if campo in a[nome] and a[nome].get(campo) != b[nome].get(campo):
                mudancas.append({"frente": _seguro(nome[:ECO_MAX]), "campo": campo,
                                 "antes": _eco_campo(campo, a[nome].get(campo)),
                                 "agora": _eco_campo(campo, b[nome].get(campo))})
    entradas = sorted(set(b) - set(a)); saidas = sorted(set(a) - set(b))
    deriva = bool(entradas or saidas or mudancas or malformado or duplicadas)
    return {"snapshot_anterior_utc": _eco(
                anterior.get("snapshot_utc")
                if type(anterior) is dict else None),
            "snapshot_atual_utc": _eco(
                atual.get("snapshot_utc")
                if type(atual) is dict else None),
            "vivas_antes": total_a, "vivas_agora": total_b,
            "entradas": [_seguro(e[:ECO_MAX]) for e in entradas[:ECO_MAX]],
            "entradas_total": len(entradas),
            "saidas": [_seguro(s[:ECO_MAX]) for s in saidas[:ECO_MAX]],
            "saidas_total": len(saidas),
            "mudancas": mudancas[:ECO_MAX],
            "mudancas_total": len(mudancas),
            "snapshot_malformado": malformado,
            "frentes_duplicadas": [_seguro(x) for x in duplicadas[:ECO_MAX]],
            "frentes_duplicadas_total": len(duplicadas),
            "deriva": deriva,
            "leitura": ("deriva detectada: roster do pacote anterior NAO "
                        "vale para a rodada; re-auditar e congelar roster "
                        "novo (divergencia na coleta = NO-GO)"
                        if deriva else
                        "sem deriva entre snapshots; ainda assim "
                        "re-auditar na hora da rodada")}
