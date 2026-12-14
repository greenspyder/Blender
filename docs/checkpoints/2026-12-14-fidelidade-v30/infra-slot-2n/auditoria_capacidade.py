#!/usr/bin/env python3
"""Auditoria somente leitura das frentes vivas (2n): capacidade de render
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


def _scan_frente(p: Path):
    forte, fraca, gate_hits, adocao = [], [], [], "nenhuma"
    gc = p / "gate_cliente.py"
    if gc.is_file():
        try:
            h = hashlib.sha256(gc.read_bytes()).hexdigest()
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
        try:
            tipo = json.loads(brief.read_text(errors="ignore")).get("tipo")
        except Exception:
            tipo = None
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
    """dir x checkpoint.front_id x front.json.front_id (somente leitura).
    Canonico p/ ack = checkpoint, senao front.json, senao dir — so se
    canonico; divergencia nunca resolvida por normalizacao."""
    ck_id = ck_doc.get("front_id") if isinstance(ck_doc, dict) else None
    fj_id = None
    fj = p / "front.json"
    if fj.is_file():
        try:
            doc = json.loads(fj.read_text(errors="ignore"))
            fj_id = doc.get("front_id") if isinstance(doc, dict) else None
        except Exception:
            fj_id = "ilegivel"
    canonico = next((x for x in (ck_id, fj_id, p.name)
                     if front_id_canonico(x)), None)
    divergente = not (ck_id == p.name and fj_id == p.name)
    return {"front_id_canonico": canonico,
            "identidade_divergente": divergente,
            "identidade": {"dir": p.name, "checkpoint": ck_id,
                           "front_json": fj_id}}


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
            try:
                ck_doc = json.loads(ck.read_text(errors="ignore"))
                status = (ck_doc.get("status")
                          if isinstance(ck_doc, dict) else "ilegivel")
            except Exception:
                status = "ilegivel"
        status_cont[str(status)] += 1
        if status in ("running", "aguardando_manual"):
            vivas.append({"frente": p.name, "status": status,
                          **_identidade(p, ck_doc), **_scan_frente(p)})
        elif status != "done":
            # 2n: sem checkpoint OU status desconhecido/ilegivel recente
            # = indeterminada (antes o desconhecido sumia dos dois)
            if ck.is_file() and len(status_desconhecidos) < 40:
                status_desconhecidos.append(
                    {"frente": p.name, "status_declarado": str(status)[:64]})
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
                                          else str(status)[:64])})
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
        "status_desconhecidos": status_desconhecidos,
        "identidades_divergentes": [
            {"frente": v["frente"],
             "front_id_canonico": v["front_id_canonico"],
             "identidade": v["identidade"]}
            for v in vivas if v["identidade_divergente"]],
        "identidades_duplicadas": sorted(
            fid for fid, n in Counter(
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
    (dicts de auditar()). Puro, somente leitura. Deriva != erro: e o sinal
    de re-auditar/congelar roster novo antes da rodada; roster congelado
    que diverge do vivo na hora da coleta = NO-GO ate reconciliar."""
    def mapa(doc):
        return {v["frente"]: v for v in (doc or {}).get("vivas", [])}
    a, b = mapa(anterior), mapa(atual)
    mudancas = []
    for nome in sorted(set(a) & set(b)):
        for campo in ("status", "capacidade_render", "adocao",
                      "front_id_canonico", "identidade_divergente"):
            # campo ausente no snapshot velho = instrumento novo, nao deriva
            if campo in a[nome] and a[nome].get(campo) != b[nome].get(campo):
                mudancas.append({"frente": nome, "campo": campo,
                                 "antes": a[nome].get(campo),
                                 "agora": b[nome].get(campo)})
    entradas = sorted(set(b) - set(a)); saidas = sorted(set(a) - set(b))
    return {"snapshot_anterior_utc": (anterior or {}).get("snapshot_utc"),
            "snapshot_atual_utc": (atual or {}).get("snapshot_utc"),
            "vivas_antes": len(a), "vivas_agora": len(b),
            "entradas": entradas, "saidas": saidas, "mudancas": mudancas,
            "deriva": bool(entradas or saidas or mudancas),
            "leitura": ("deriva detectada: roster do pacote anterior NAO "
                        "vale para a rodada; re-auditar e congelar roster "
                        "novo (divergencia na coleta = NO-GO)"
                        if entradas or saidas or mudancas else
                        "sem deriva entre snapshots; ainda assim "
                        "re-auditar na hora da rodada")}
