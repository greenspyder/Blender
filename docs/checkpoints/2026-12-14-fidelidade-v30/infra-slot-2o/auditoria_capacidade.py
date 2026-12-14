#!/usr/bin/env python3
"""Auditoria somente leitura das frentes vivas (2o): capacidade de render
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
import argparse, hashlib, json, re, time
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path

from ack_gate import GATE_SHA256, GATE_2E_SHA256, front_id_canonico

_RE_SPAWN = re.compile(
    r"subprocess\.(run|Popen|call|check_output|check_call)|os\.system|Popen\(")
_RE_GODOT = re.compile(r"godot", re.I)
_RE_HEADLESS = re.compile(r"--headless|--rendering-driver|--quit-after")
_MARCAS_GATE = ("gate_cliente", "pode_iniciar_godot", ".slot-exclusivo",
                "ack-gate")
_PODA = {"resultados", "renders", "prints", "__pycache__", "out"}
DOC_MAX = 300_000  # teto de leitura checkpoint/front/BRIEF (2o)
ECO_MAX = 64       # teto de eco por lista/texto declarado (2o)
_STATUS_CONHECIDOS = {"running", "aguardando_manual", "done"}


def _eco(x):
    """Eco limitado de valor declarado: texto truncado, nao-texto vira
    placeholder de tipo; None fica None. Nunca devolve o valor cru."""
    if x is None or type(x) is bool:
        return x
    if type(x) is str:
        return x[:ECO_MAX]
    return f"<{type(x).__name__}>"


def _ler_json(p: Path):
    """(doc, ilegivel): doc JSON com teto de tamanho; acima do teto ou
    erro = (None, True) fail-closed, sem ler o arquivo inteiro."""
    try:
        if p.stat().st_size > DOC_MAX:
            return None, True
        return json.loads(p.read_text(errors="ignore")), False
    except Exception:
        return None, True


def _scan_frente(p: Path):
    forte, fraca, gate_hits, adocao = [], [], [], "nenhuma"
    gc = p / "gate_cliente.py"
    if gc.is_file():
        try:
            _h = hashlib.sha256()
            with gc.open("rb") as _f:  # fluxo: sem read_bytes gigante
                for _bloco in iter(lambda: _f.read(65536), b""):
                    _h.update(_bloco)
            h = _h.hexdigest()
        except OSError:
            h = None
        if h == GATE_SHA256:
            adocao = "gate_2g_evidencia"
        elif h == GATE_2E_SHA256:
            adocao = "gate_2e"
        else:
            adocao = "gate_copia_divergente"
        gate_hits.append(f"gate_cliente.py sha256={h}")
    for f in p.rglob("*"):
        rel = f.relative_to(p)
        if len(rel.parts) > 3 or any(d in _PODA for d in rel.parts):
            continue
        if not (f.is_file() and f.suffix in (".py", ".md", ".json", ".sh")):
            continue
        try:
            if f.stat().st_size > 300_000:
                continue
            t = f.read_text(errors="ignore")
        except OSError:
            continue
        nome = str(rel)
        if f.suffix in (".py", ".sh"):
            if (_RE_GODOT.search(t) and (_RE_SPAWN.search(t)
                                         or _RE_HEADLESS.search(t))):
                forte.append(nome)
            elif "render" in f.name.lower() and _RE_GODOT.search(t):
                forte.append(nome)
        if _RE_GODOT.search(t) or "render" in t.lower():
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
            "evidencia_forte": sorted(set(forte))[:5],
            "evidencia_fraca_total": len(set(fraca)),
            "gate_hits": sorted(set(gate_hits))[:5], "adocao": adocao,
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
            "identidade": {"dir": p.name, "checkpoint": _eco(ck_id),
                           "front_json": _eco(fj_id),
                           "brief": _eco(brief_nome)}}

def auditar(scratch: Path, agora=None):
    agora = time.time() if agora is None else agora
    vivas, indeterminadas, status_cont = [], [], Counter()
    status_desconhecidos = []
    total_dirs = 0
    propria = Path(__file__).resolve().parent.name
    for p in sorted(scratch.iterdir()):
        if not p.is_dir() or p.name.startswith("."):
            continue
        if p.name == propria or p.name.startswith("infra-render-slot-"):
            continue  # kit/ensaio nao contam como frente adotante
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
        _chave = (status if status in _STATUS_CONHECIDOS
                  else "None" if status is None else "desconhecido")
        status_cont[_chave] += 1
        if status in ("running", "aguardando_manual"):
            vivas.append({"frente": p.name, "status": status,
                          **_identidade(p, ck_doc), **_scan_frente(p)})
        elif status != "done":
            # 2n: sem checkpoint OU status desconhecido/ilegivel recente
            # = indeterminada (antes o desconhecido sumia dos dois)
            if ck.is_file():
                status_desconhecidos.append(
                    {"frente": p.name,
                     "status_declarado": _eco(status)})
            try:
                idade_h = (agora - p.stat().st_mtime) / 3600.0
            except OSError:
                continue
            if idade_h < 2.0:
                indeterminadas.append(
                    {"frente": p.name, "idade_mtime_h": round(idade_h, 2),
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
        "identidades_duplicadas_total": sum(
            1 for fid, n in Counter(
                v["front_id_canonico"] for v in vivas
                if v["front_id_canonico"]).items() if n > 1),
        "leitura": ("roster da rodada = vivas declaradas conferidas contra a "
                    "lista de agentes do coordenador; divergencia = NO-GO ate "
                    "reconciliar. Sem ack quorum com versao/sha, cordao real "
                    "segue NO-GO; indeterminadas sao risco a confirmar pelo "
                    "coordenador (nao sao agentes steeraveis por esta auditoria); "
                    "identidade divergente/duplicada = NO-GO ate o coordenador "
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
        if not isinstance(doc, dict):
            return out, ["snapshot_nao_objeto"], duplicadas, 0
        vivas = doc.get("vivas", [])
        if type(vivas) is not list:
            return out, ["vivas_nao_lista"], duplicadas, 0
        for v in vivas:
            if not isinstance(v, dict) or type(v.get("frente")) is not str:
                malformado.append("viva_sem_frente_texto")
                continue
            nome = v["frente"]  # chave integral; eco trunca na saida
            if nome in out:
                duplicadas.append(nome[:ECO_MAX])
                continue
            out[nome] = v
        return out, malformado, duplicadas, len(vivas)
    a, mal_a, dup_a, total_a = mapa(anterior)
    b, mal_b, dup_b, total_b = mapa(atual)
    malformado = sorted(set(mal_a + mal_b))
    duplicadas = sorted(set(dup_a + dup_b))
    mudancas = []
    for nome in sorted(set(a) & set(b)):
        for campo in ("status", "capacidade_render", "adocao",
                      "front_id_canonico", "identidade_divergente"):
            # campo ausente no snapshot velho = instrumento novo, nao deriva
            if campo in a[nome] and a[nome].get(campo) != b[nome].get(campo):
                mudancas.append({"frente": nome[:ECO_MAX], "campo": campo,
                                 "antes": _eco(a[nome].get(campo)),
                                 "agora": _eco(b[nome].get(campo))})
    entradas = sorted(set(b) - set(a)); saidas = sorted(set(a) - set(b))
    deriva = bool(entradas or saidas or mudancas or malformado or duplicadas)
    return {"snapshot_anterior_utc": _eco(
                anterior.get("snapshot_utc")
                if isinstance(anterior, dict) else None),
            "snapshot_atual_utc": _eco(
                atual.get("snapshot_utc")
                if isinstance(atual, dict) else None),
            "vivas_antes": total_a, "vivas_agora": total_b,
            "entradas": [e[:ECO_MAX] for e in entradas[:ECO_MAX]],
            "entradas_total": len(entradas),
            "saidas": [s[:ECO_MAX] for s in saidas[:ECO_MAX]],
            "saidas_total": len(saidas),
            "mudancas": mudancas[:ECO_MAX],
            "mudancas_total": len(mudancas),
            "snapshot_malformado": malformado,
            "frentes_duplicadas": duplicadas[:ECO_MAX],
            "frentes_duplicadas_total": len(duplicadas),
            "deriva": deriva,
            "leitura": ("deriva detectada: roster do pacote anterior NAO "
                        "vale para a rodada; re-auditar e congelar roster "
                        "novo (divergencia na coleta = NO-GO)"
                        if deriva else
                        "sem deriva entre snapshots; ainda assim "
                        "re-auditar na hora da rodada")}
