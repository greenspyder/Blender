#!/usr/bin/env python3
"""Ensaio deterministico da rodada de ack 2g (2h) — offline, descartavel.

Frentes simuladas respondem (ou nao) ao AVISO; o avaliador decide
GO/GO_CONDICIONAL/NO-GO e gera o texto da DECISAO. NENHUM steer real e
enviado, NENHUM cordao liga, nenhum Godot spawna, ninguem e morto:
invariantes assertados em todo cenario. O ensaio prova a regra de quorum
versao/sha, nao a obediencia de frentes vivas.
"""
from __future__ import annotations
import hashlib, json

from ack_gate import GATE_SHA256, GATE_2E_SHA256, avaliar, texto_aviso

ACK2G = f"ack-gate 2g {GATE_SHA256}"
ACK2E = f"ack-gate 2e {GATE_2E_SHA256}"
SHA_ERRADO = "0" * 64


def _roster(n=4):
    return [{"front_id": f"corpo-sim-{i+1}", "capaz_render": True}
            for i in range(n)] + [{"front_id": "infra-sim",
                                   "capaz_render": False}]


def _acks(roster, mapa):
    """mapa front_id -> (texto, t_s); ausente = silencio."""
    return [{"front_id": f, "texto": t, "t_s": s}
            for f, (t, s) in mapa.items()]


def _todos(roster, texto=ACK2G, t=10.0):
    return {r["front_id"]: (texto, t) for r in roster}


def _cenario(nome, roster, acks, esperado, dono_id="corpo-sim-1", **kw):
    d = avaliar(roster, acks, dono_id=dono_id, **kw)
    assert d["decisao"] == esperado, (nome, d)
    assert d["cordao_ligado"] is False and d["steer_enviado"] is False
    assert d["mortos"] == 0
    return {"cenario": nome, "decisao": d["decisao"],
            "ack": f"{d['ack_contados']}/{d['roster_total']}",
            "faltantes": d["faltantes"], "motivos": d["motivos"],
            "condicionais_2e": d["condicionais_2e"],
            "steer_decisao_texto": d["steer_decisao_texto"]}


def rodar():
    r = _roster()
    cenarios = []
    m = _todos(r); m["infra-sim"] = ("sem-render", 5.0)
    cenarios.append(_cenario("feliz_todos_2g_e_sem_render", r, _acks(r, m), "GO"))
    m = _todos(r); del m["corpo-sim-3"]
    cenarios.append(_cenario("silencio_um_nogo", r, _acks(r, m), "NO-GO"))
    m = _todos(r); m["corpo-sim-2"] = (f"ack-gate 2g {SHA_ERRADO}", 10.0)
    cenarios.append(_cenario("sha_errado_rotulo_2g_nogo", r, _acks(r, m), "NO-GO"))
    m = _todos(r); m["corpo-sim-2"] = (ACK2E, 10.0)
    cenarios.append(_cenario("gate_2e_sem_excecao_nogo", r, _acks(r, m), "NO-GO"))
    cenarios.append(_cenario("gate_2e_com_excecao_go_condicional", r,
                             _acks(r, m), "GO_CONDICIONAL",
                             excecoes_obediencia=["corpo-sim-2"]))
    m = _todos(r); m["corpo-sim-4"] = (ACK2G, 119.9)
    cenarios.append(_cenario("ack_no_limite_da_janela_go", r, _acks(r, m), "GO"))
    m = _todos(r); m["corpo-sim-4"] = (ACK2G, 120.1)
    cenarios.append(_cenario("ack_tardio_nao_retroage_nogo", r, _acks(r, m), "NO-GO"))
    m = _todos(r); m["corpo-sim-1"] = ("sem-render", 10.0)
    cenarios.append(_cenario("dono_sem_render_nogo", r, _acks(r, m), "NO-GO"))
    m = _todos(r)
    acks = _acks(r, m) + [{"front_id": "corpo-sim-2", "texto": "sem-render",
                           "t_s": 20.0}]
    cenarios.append(_cenario("duplicado_conflitante_nogo", r, acks, "NO-GO"))
    acks = _acks(r, m) + [{"front_id": "corpo-sim-2", "texto": ACK2G,
                           "t_s": 20.0}]
    cenarios.append(_cenario("duplicado_identico_idempotente_go", r, acks, "GO"))
    acks = _acks(r, m) + [{"front_id": "frente-desconhecida", "texto": ACK2G,
                           "t_s": 20.0}]
    cenarios.append(_cenario("remetente_fora_do_roster_nogo", r, acks, "NO-GO"))
    m = _todos(r); m["corpo-sim-2"] = ("ack-gate", 10.0)
    cenarios.append(_cenario("ack_sem_versao_sha_nogo", r, _acks(r, m), "NO-GO"))
    cenarios.append(_cenario("roster_vazio_nogo", [], [], "NO-GO", dono_id=None))
    m = _todos(r); m["corpo-sim-2"] = ("sem-render", 10.0)
    cenarios.append(_cenario("capaz_sem_render_compromisso_go", r,
                             _acks(r, m), "GO"))
    doc = {"aviso_texto": texto_aviso(), "cenarios": cenarios,
           "total": len(cenarios),
           "decisoes": {d: sum(1 for c in cenarios if c["decisao"] == d)
                        for d in ("GO", "GO_CONDICIONAL", "NO-GO")},
           "steers_reais_enviados": 0, "cordao_ligado": False, "mortos": 0}
    doc["sha256_canonico"] = hashlib.sha256(
        json.dumps(doc, sort_keys=True, ensure_ascii=False).encode()
    ).hexdigest()
    return doc


if __name__ == "__main__":
    print(json.dumps(rodar(), indent=1, ensure_ascii=False))
