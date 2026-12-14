#!/usr/bin/env python3
"""Ack de adocao do gate 2g — parser + quorum (2ac, offline, puro).

2ac: avaliador INALTERADO (nenhuma decisao valida muda; ensaio 14
cenarios com mesmo sha canonico da 2o-2ab). A deriva 2ac era da
auditoria (cadeia wrapper 5/find-fd-exec/launcher restante,
binario pequeno/midia-legenda grande, identidade infixo/DONE
pontuacao/store variantes, nivel8, snapshot frente-barra/exemplo
backslash/scratch dupla-barra/utc offset/cronologia/totais
chave-deriva_vs), corrigida em auditoria_capacidade.py.

2ab: avaliador INALTERADO (nenhuma decisao valida muda; ensaio 14
cenarios com mesmo sha canonico da 2o-2aa). A deriva 2ab era da
auditoria (cadeia wrapper 4/atribuicao com aspas/wrapper com --/
launcher restante, binario pequeno/midia grande, identidade
truncada/DONE/store variantes, nivel7, snapshot vivas
desordenadas/exemplo absoluto/scratch dotdot/deriva_vs chave/
frente vazia/tetos gigantes), corrigida em auditoria_capacidade.py.

2aa: avaliador INALTERADO (nenhuma decisao valida muda; ensaio 14
cenarios com mesmo sha canonico da 2o-2z). A deriva 2aa era da
auditoria (operador/atribuicao/eval/wrapper restante, binario
pequeno/midia grande, identidade prefixo/DONE/store variantes,
nivel6, snapshot naoex/copia/identidade-extra/utc/scratch/deriva_vs/
ordem), corrigida em auditoria_capacidade.py.

2z: avaliador INALTERADO (nenhuma decisao valida muda; ensaio 14
cenarios com mesmo sha canonico da 2o-2y). A deriva 2z era da
auditoria (wrapper/keyword restante, binario/launcher, textura
grande ruidosa, identidade tilde/DONE variante/store sem separador,
nivel5, snapshot schema aberto/leitura trocada/utc/tetos/motivo-
status), corrigida em auditoria_capacidade.py.
2y: avaliador INALTERADO (nenhuma decisao valida muda; ensaio 14
cenarios com mesmo sha canonico da 2o-2x). A deriva 2y era da
auditoria (peek excluido/grande silencioso, wrapper/godot4/import
dinamico/spawn-decode/concat, nivel4/aninhado4/store variante/
identidade .bak, fechamento capacidade/adocao/resposta/canonico/
indeterminada do snapshot), corrigida em auditoria_capacidade.py.
2x: avaliador INALTERADO (nenhuma decisao valida muda; ensaio 14
cenarios com mesmo sha canonico da 2o-2w). A deriva 2x era da
auditoria (sem-extensao/jsx/vue/svg/Pipfile/pck/doc profundo,
ofuscado com literal/spawn multiprocessing-fork-runpy, atividade
nivel3/aninhado 3 niveis/DONE done.md/store .lock, identidade
canonico None e snapshot sem vivas/campos/fechamento), corrigida em
auditoria_capacidade.py.
2w: avaliador INALTERADO idem; deriva da auditoria (sufixo duplo/
binario/doc-config/shebang-BOM, spawn indireto/comando direto/
ofuscado, snapshot sem campos obrigatorios, atividade profunda/
aninhado 2 niveis/DONE e store variante/identidade alias).
2v: avaliador INALTERADO idem; deriva da auditoria (alias/hardlink/
poda-caixa fabricando adocao, executavel/config/binario fora da
lista, snapshot que nao fecha com as vivas, DONE+running/brief
variante/store quebrado).
2u: avaliador INALTERADO (nenhuma decisao valida muda; ensaio 14
cenarios com mesmo sha canonico da 2o-2t). A deriva 2u era da
auditoria (UTF-32 sem BOM, fonte em __pycache__/binario/symlink-fora,
.html/.xml/package.json, checkpoint variante/quebrado, done zumbi,
aninhado recente, consistencia interna do snapshot), corrigida em
auditoria_capacidade.py.
2s: avaliador INALTERADO (nenhuma decisao valida muda; ensaio 14
cenarios com mesmo sha canonico da 2o-2r). A deriva 2s era da
auditoria (roster invisivel: shebang/extensoes/Makefile/.tscn, dir
oculto, recencia de indeterminada, comparar_snapshot cego a topo/
campos), corrigida em auditoria_capacidade.py.
2r: avaliador INALTERADO (nenhuma decisao valida muda; ensaio 14
cenarios com mesmo sha canonico da 2o/2p/2q). A deriva 2r era da
auditoria (scan silencioso restante: spawn atras de profundidade/
poda/sufixo maiusculo/executavel sem extensao/.gd/symlink de
diretorio lia sem_evidencia limpo; total de nao-examinados fora da
deriva), corrigida em auditoria_capacidade.py.
2q: avaliador INALTERADO; deriva era da auditoria (JSON nao-estrito
fabricava status/identidade; scan incompleto silencioso).
2p: avaliador INALTERADO; deriva era da auditoria (status nao-texto
crashava; tetos reais de leitura/scan/snapshot).

Evolui a copia 2n (achado provado nela antes do patch): o eco limitado
da 2n nao cobria o steer GO_CONDICIONAL, que embutia TODAS as
condicionais 2e — roster 512 com ids de ~115 chars, todos 2e+excecao,
gerava steer de 60913 chars e JSON de decisao de 69263 bytes (o teto
de eco valia p/ as listas, nao p/ o texto que o coordenador cola).
Correcao: steer condicional limitado a ECO_MAX com (total=N), mesmo
formato do NO-GO; nenhuma decisao valida muda (so o texto do steer
condicional ganha o total). Dono incapaz/schema/tetos/eco 2n intactos.

Evolui a copia 2m (achados provados nela antes do patch): dono com
capaz_render=False + ack-gate virava GO (slot p/ quem declarou nao
renderizar — dono tem de ser capaz; ack-gate de incapaz nao-dono
segue contando: adocao do gate e mais forte que sem-render); chave de dict subclasse de str passava no schema fechado
(tipo exato 2l nao cobria as chaves); container None era omissao
silenciosa (excecoes=None = nenhuma, sem sinal); saida ainda floodava
dentro dos tetos (4094 desconhecidos canonicos = ~491KB de JSON,
rejeitados 4096 = ~210KB, steer com 512 faltantes = ~61KB).
Correcoes: dono capaz_render=False = NO-GO mesmo com ack-gate; chaves de ack/roster tipo
str exato; roster/acks/excecoes None = malformado; listas de eco
limitadas a ECO_MAX=64 com *_total, steer limitado, motivos sem
duplicar. Ambiguidade rejeitada, nunca normalizada.

Evolui a copia 2l (achados provados nela antes do patch): dono_id=None
(default) virava GO mesmo com TODOS sem-render — esquecer de nomear o
dono apagava a exigencia de ack-gate do dono (fail-open por omissao);
eco cru de dono_id/janela_s no retorno quebrava o registro JSON da
decisao (object nao serializa; int gigante estoura limite de digitos);
front_id desconhecido gigante era ecoado inteiro em desconhecidos e
roster/acks/excecoes nao tinham teto (flood = saida/CPU sem limite);
chaves extras em roster/ack e capaz_render de tipo errado eram
ignorados (outro leitor pode dar significado a chave que este ignora:
parser differential); excecao de obediencia p/ frente fora do roster
era ignorada (excecao velha = deriva de roster nao sinalizada).
Correcoes: dono obrigatorio no roster com ack-gate (None = NO-GO);
retorno sempre JSON-seguro e limitado (eco so canonico/validado,
desconhecido nao-canonico vira placeholder); tetos roster<=512,
acks<=4096, excecoes<=512 (acima = NO-GO, processa so ate o teto);
schema fechado (ack = {front_id,texto,t_s}; roster subset
{front_id,capaz_render} com capaz bool exato ou None); excecao fora
do roster = NO-GO. Ambiguidade rejeitada, nunca normalizada.

Evolui a copia 2k (achados provados nela antes do patch): janela_s
acima do contrato (ex.: 1e15) com ack tardio virava GO — o teto de
120s so existia no texto, nao no avaliador; subclasses de str/dict
com __hash__/__len__/get que levantam quebravam o avaliador/parser
(isinstance aceita subclasse: tipo confundido na fronteira). Correcoes:
janela valida so 0<janela<=120; tipos EXATOS na fronteira (type(x) is
str/dict/list/tuple/int/float) — subclasse = NO-GO/invalido sem excecao
(entrada legitima e JSON: tipos puros). Ambiguidade rejeitada.

Evolui a copia 2j com identidade canonica fail-closed total (achados
provados na copia 2j antes do patch): front_id/dono unhashable quebravam
o avaliador (set/in com list = TypeError); janela_s texto e t_s/janela
int gigante quebravam (TypeError/OverflowError em isfinite); front_id
com espaco/newline/maiuscula/unicode virava GO (identidade ambigua:
dois leitores, dois donos). Correcoes: front_id so canonico
^[a-z0-9]+(-[a-z0-9]+)*$ (<=128) em roster/ack/dono/excecoes; numero
so finito via conversao protegida com teto; janela invalida = NO-GO
sem excecao. Ambiguidade rejeitada, nunca normalizada.

Evolui a copia 2i com endurecimento anti-deriva (achados provados na copia
2i antes do patch, ensaiados em ensaio_deriva.py): dono fora do roster
virava GO espurio (o ack dele contava p/ dono_ok sem estar no denominador);
roster/acks/excecoes nao-iteraveis ou com item unhashable quebravam o
avaliador (TypeError); o parser normalizava espacos/tab/newline e
maiusculas de versao/sha, divergindo do formato canonico unico do pacote
(parser differential: dois leitores, dois significados). Correcoes: dono
tem de estar no roster congelado; container malformado = NO-GO sem
excecao; texto so conta byte-exato canonico (minusculas, um espaco, sem
prefixo/sufixo, teto de tamanho). Herdado da 2i: t_s/janela finitos,
ack/roster malformado = NO-GO, nao-ASCII/controle invalido.

Contrato herdado do pacote 2g (PACOTE_ACK_ATUALIZADO.md): toda frente viva
capaz de render responde, em <=120s, `ack-gate 2g <sha256 do gate adotado>`
ou `sem-render`; silencio = NO-GO. Esta frente NAO envia steer, NAO liga
cordao e NAO toca frente viva: so avalia registros de ack ja coletados pelo
coordenador e gera os textos de AVISO/DECISAO prontos p/ ele.

Regras (fail-closed, tipo 2PC: qualquer NAO/timeout/conflito = abort/NO-GO):
- ack-gate so conta com versao 2g E sha256 EXATO do gate 2g pinado abaixo
  (digest identifica os bytes testados; rotulo de versao sozinho nao basta).
- ack-gate 2e (sha exato do gate 2e) = condicional: so conta se o
  coordenador registrou a excecao do pacote 2g (dono potencial confirma
  obediencia ao steer ROLLBACK) em `excecoes_obediencia`; decisao vira
  GO_CONDICIONAL, nunca GO limpo. Sem registro = pendente = NO-GO.
- sha errado/curto, versao desconhecida, texto malformado = rejeitado.
- sem-render conta como compromisso de nao spawnar Godot na janela
  (regra 2f), exceto p/ o dono nomeado, que precisa ack-gate.
- dono nomeado precisa ack-gate valido (2g, ou 2e+excecao registrada).
- duplicado identico dentro da janela = idempotente; duplicado conflitante
  (ack x sem-render, 2g x 2e, sha divergente) = conflito = NO-GO.
- ack apos a janela nao retroage: listado em tardios, vale proximo ciclo.
- remetente fora do roster = roster desatualizado = NO-GO (re-auditar).
- roster vazio = NO-GO (quorum vacuo nao prova nada; provavel falha de
  auditoria). Capacidade desconhecida (None) e tratada como capaz.
"""
from __future__ import annotations
import math, re

GATE_VERSAO = "2g"
# sha256 do gate_cliente.py da base 2g fechada (conferido em passo_fontes).
GATE_SHA256 = "3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9"
GATE_2E_SHA256 = "13238b4c8dd59f3fb32d82f95f61826a730e89191b0ab968cade96580cd93858"
JANELA_ACK_S = 120.0

_RE_ACK = re.compile(r"^ack-gate (2[eg]) ([0-9a-f]{64})$")
TEXTO_MAX = 128  # ack canonico tem 80 chars; teto antes de parsear
_RE_SEM = re.compile(r"^sem-render$")
_RE_FRONT_ID = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
NUM_MAX = 1e15  # teto p/ t_s/janela: acima = malformado, nao infinito
ROSTER_MAX, ACKS_MAX, EXCECOES_MAX = 512, 4096, 512  # tetos de container
ECO_MAX = 64  # teto de eco por lista no retorno (total vai em *_total)


def front_id_canonico(x):
    return (type(x) is str and len(x) <= TEXTO_MAX
            and bool(_RE_FRONT_ID.match(x)))


def _numero_finito(x):
    if type(x) not in (int, float):  # exato: bool/subclasse fora
        return None
    try:
        v = float(x)
    except (OverflowError, ValueError):
        return None
    return v if math.isfinite(v) and abs(v) <= NUM_MAX else None


def parse_ack(texto):
    """Texto cru -> dict normalizado. Nunca levanta excecao."""
    if type(texto) is not str:  # exato: subclasse pode mentir em __len__
        return {"tipo": "invalido", "motivo": "nao_texto"}
    if len(texto) > TEXTO_MAX:
        return {"tipo": "invalido", "motivo": "texto_longo_demais"}
    if any(not (32 <= ord(c) <= 126) for c in texto):
        return {"tipo": "invalido",
                "motivo": "caractere_nao_ascii_ou_controle"}
    t = texto  # byte-exato: sem strip/colapso; quase-canonico = invalido
    if _RE_SEM.match(t):
        return {"tipo": "sem-render"}
    m = _RE_ACK.match(t)
    if m:
        versao, sha = m.group(1), m.group(2)
        if versao == "2g" and sha == GATE_SHA256:
            return {"tipo": "ack-gate", "versao": "2g", "sha256": sha}
        if versao == "2e" and sha == GATE_2E_SHA256:
            return {"tipo": "ack-gate-condicional", "versao": "2e",
                    "sha256": sha, "motivo": "gate_2e_sem_fencing_rollback"}
        return {"tipo": "invalido", "versao": versao, "sha256": sha,
                "motivo": "sha_divergente_do_pinado"}
    if t.startswith("ack-gate"):
        return {"tipo": "invalido", "motivo": "ack_malformado_ou_versao_desconhecida"}
    return {"tipo": "invalido", "motivo": "texto_desconhecido"}


def texto_aviso():
    return (f"SLOT: em ~2min possivel cordao de render "
            f"(drenagem<=180s+slot<=300s). Responder ack-gate 2g {GATE_SHA256} "
            f"(sha256 do gate_cliente.py adotado) ou sem-render "
            f"em <={JANELA_ACK_S:.0f}s; silencio = NO-GO. "
            f"Ack com gate 2e exige atualizacao ou obediencia ao ROLLBACK "
            f"confirmada e registrada.")


def avaliar(roster, acks, dono_id=None, excecoes_obediencia=(),
            janela_s=JANELA_ACK_S):
    """roster: [{front_id, capaz_render: True|False|None}];
    acks: [{front_id, texto, t_s}] relativos ao AVISO;
    excecoes_obediencia: front_ids com excecao 2e registrada pelo coordenador.
    Retorna decisao deterministica; nao envia nada, nao liga cordao."""
    motivos0 = []
    def _lista(x, nome, teto):
        if x is None:  # 2n: None nao e omissao silenciosa
            motivos0.append(nome)
            return []
        if type(x) in (list, tuple):
            if len(x) > teto:
                motivos0.append(nome)
                return list(x[:teto])  # saida limitada; decisao ja NO-GO
            return list(x)
        motivos0.append(nome)
        return []
    _exc = _lista(excecoes_obediencia, "excecoes_malformadas", EXCECOES_MAX)
    excecoes = {e for e in _exc if front_id_canonico(e)}
    if len(excecoes) != len(_exc):
        motivos0.append("excecoes_malformadas")
    roster = [r if type(r) is dict else {}
              for r in _lista(roster, "roster_malformado", ROSTER_MAX)]
    acks = _lista(acks, "acks_malformados", ACKS_MAX)
    ids = [r.get("front_id") for r in roster]
    roster_set = {i for i in ids if front_id_canonico(i)}
    motivos, faltantes, rejeitados, condicionais = list(motivos0), [], [], []
    sem_render, tardios, conflitos, desconhecidos = [], [], [], []
    validos = {}          # front_id -> tipo que conta
    vistos = {}           # front_id -> set de tipos parseados na janela

    if not roster:
        motivos.append("roster_vazio")
    if len(roster_set) != len([i for i in ids if front_id_canonico(i)]):
        motivos.append("roster_com_front_id_duplicado")
    if any(not front_id_canonico(i) for i in ids):
        motivos.append("roster_com_front_id_invalido")
    if any(type(r) is not dict or not set(r) <= {"front_id", "capaz_render"}
           or any(type(k) is not str for k in r)  # 2n: chave tipo exato
           or "front_id" not in r
           or ("capaz_render" in r and r["capaz_render"] is not None
               and type(r["capaz_render"]) is not bool) for r in roster):
        motivos.append("roster_schema_invalido")
    capaz = {r["front_id"]: r.get("capaz_render") for r in roster
             if front_id_canonico(r.get("front_id"))}
    if excecoes - roster_set:
        motivos.append("excecoes_fora_do_roster_reauditar")
    janela = _numero_finito(janela_s)
    if janela is None or janela <= 0 or janela > JANELA_ACK_S:
        motivos.append("janela_invalida")
        janela = JANELA_ACK_S  # so p/ comparar sem excecao; decisao ja NO-GO

    for a in acks:
        if (type(a) is not dict or set(a) != {"front_id", "texto", "t_s"}
                or any(type(k) is not str for k in a)):
            rejeitados.append({"front_id": None,
                               "motivo": "ack_schema_invalido"})
            continue
        fid, t = a.get("front_id"), _numero_finito(a.get("t_s"))
        if not front_id_canonico(fid) or fid not in roster_set:
            rotulo = fid if front_id_canonico(fid) else "<front_id_invalido>"
            if rotulo not in desconhecidos:
                desconhecidos.append(rotulo)
            continue
        if t is None or t < 0:
            rejeitados.append({"front_id": fid, "motivo": "t_invalido"})
            continue
        p = parse_ack(a.get("texto"))
        if t > janela:
            tardios.append({"front_id": fid, "t_s": t, "tipo": p["tipo"],
                            "vale_para": "proximo_ciclo"})
            continue
        chave = (p["tipo"], p.get("versao"), p.get("sha256"))
        antes = vistos.setdefault(fid, set())
        if antes and chave not in antes:
            if fid not in conflitos:
                conflitos.append(fid)
            validos.pop(fid, None)
            continue
        antes.add(chave)
        if fid in conflitos:
            continue
        if p["tipo"] == "ack-gate":
            validos[fid] = "ack-gate-2g"
        elif p["tipo"] == "sem-render":
            if fid == dono_id:
                rejeitados.append({"front_id": fid,
                                   "motivo": "dono_nao_pode_sem_render"})
            else:
                validos[fid] = "sem-render"
                if fid not in sem_render:
                    sem_render.append(fid)
        elif p["tipo"] == "ack-gate-condicional":
            if fid in excecoes:
                validos[fid] = "ack-gate-2e-condicional"
                if fid not in condicionais:
                    condicionais.append(fid)
            else:
                rejeitados.append({"front_id": fid,
                                   "motivo": "gate_2e_sem_excecao_registrada"})
        else:
            rejeitados.append({"front_id": fid, "motivo": p["motivo"]})

    for i in ids:
        if front_id_canonico(i) and i not in validos and i not in conflitos:
            faltantes.append(i)
    dono_ok = False
    if dono_id is None:
        motivos.append("dono_nao_nomeado")
    elif not front_id_canonico(dono_id) or dono_id not in roster_set:
        motivos.append("dono_fora_do_roster_reauditar")
    if front_id_canonico(dono_id) and capaz.get(dono_id) is False:
        motivos.append("dono_incapaz_render")
    if dono_id is not None:
        dono_ok = ((validos.get(dono_id) if front_id_canonico(dono_id)
                    else None) in ("ack-gate-2g",
                                    "ack-gate-2e-condicional")
                   and capaz.get(dono_id) is not False)
        if not dono_ok:
            motivos.append("dono_sem_ack_gate_valido")
    if faltantes:
        motivos.append("ack_incompleto")
    if conflitos:
        motivos.append("ack_conflitante")
    if rejeitados:
        motivos.append("ack_rejeitado")
    if desconhecidos:
        motivos.append("remetente_fora_do_roster_reauditar")

    motivos = list(dict.fromkeys(motivos))  # 2n: sem duplicar
    contados = sum(1 for f in roster_set if f in validos)
    if motivos:
        decisao = "NO-GO"
    elif condicionais:
        decisao = "GO_CONDICIONAL"
    else:
        decisao = "GO"
    if decisao == "GO":
        steer = (f"GO ack {contados}/{len(ids)} "
                 f"(dono ack-gate 2g; demais ack-gate ou sem-render)")
    elif decisao == "GO_CONDICIONAL":
        steer = (f"GO_CONDICIONAL ack {contados}/{len(ids)} "
                 f"condicionais_2e={sorted(condicionais)[:ECO_MAX]}"
                 f"(total={len(condicionais)}) "
                 f"(excecao de obediencia registrada; atualizar p/ 2g)")
    else:
        steer = (f"NO-GO ack {contados}/{len(ids)} "
                 f"faltantes={faltantes[:ECO_MAX]}"
                 f"(total={len(faltantes)}) motivos={motivos}: "
                 f"cordao nao liga, trabalho segue normal.")
    return {
        "decisao": decisao, "ack_contados": contados, "roster_total": len(ids),
        "janela_s": janela if "janela_invalida" not in motivos else None, "gate_versao": GATE_VERSAO,
        "gate_sha256_esperado": GATE_SHA256,
        "dono_id": dono_id if front_id_canonico(dono_id) else None,
        "dono_ok": dono_ok,
        "faltantes": faltantes[:ECO_MAX], "faltantes_total": len(faltantes),
        "rejeitados": rejeitados[:ECO_MAX],
        "rejeitados_total": len(rejeitados),
        "condicionais_2e": sorted(condicionais)[:ECO_MAX],
        "condicionais_2e_total": len(condicionais),
        "sem_render": sorted(sem_render)[:ECO_MAX],
        "sem_render_total": len(sem_render),
        "tardios": tardios[:ECO_MAX], "tardios_total": len(tardios),
        "conflitos": sorted(conflitos)[:ECO_MAX],
        "conflitos_total": len(conflitos),
        "desconhecidos": desconhecidos[:ECO_MAX],
        "desconhecidos_total": len(desconhecidos),
        "motivos": motivos, "steer_decisao_texto": steer,
        "steer_enviado": False, "cordao_ligado": False, "mortos": 0,
    }
