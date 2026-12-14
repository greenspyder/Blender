#!/usr/bin/env python3
"""Ensaio de deriva parser/quorum/rollback/identidade (2ac) — offline, deterministico.

Deriva = o mundo muda entre o pacote congelado e a coleta: texto de ack
quase-canonico (parser differential), roster que entra/sai/troca dono no
meio da janela, relogio/tempo malformado, rollback acionado/removido/
reacionado. Regra unica: ambiguidade e divergencia = NO-GO/fenceado,
nunca resolvidas por leniencia. Store de rollback e temporario dentro
desta frente (tempfile); store real nunca tocado, nenhum steer enviado,
nenhum cordao ligado, ninguem morto.
"""
from __future__ import annotations
import hashlib, json, sys, tempfile
from pathlib import Path

BASE = Path(__file__).resolve().parent
sys.path.insert(0, str(BASE))
from ack_gate import GATE_SHA256, GATE_2E_SHA256, avaliar, parse_ack  # noqa: E402

def _snap_completo(doc):
    """2y: completa base sintetica com campos obrigatorios consistentes
    (comparar_snapshot exige topo+viva; mutacao depois continua
    malformada/deriva como antes)."""
    import copy as _cp
    from collections import Counter as _Counter
    d = _cp.deepcopy(doc)
    vivas = d.setdefault("vivas", [])
    for v in vivas:
        if type(v) is not dict:
            continue
        v.setdefault("status", "running")
        v.setdefault("done_presente", False)
        v.setdefault("front_id_canonico", v.get("frente"))
        v.setdefault("identidade_divergente", False)
        # 2x: identidade completa consistente + campos restantes
        v.setdefault("identidade", {
            "dir": v.get("frente"), "checkpoint": v.get("frente"),
            "front_json": v.get("frente"), "brief": v.get("frente")})
        if type(v.get("identidade")) is dict:
            for _sub_c in ("dir", "checkpoint", "front_json", "brief"):
                v["identidade"].setdefault(_sub_c, v.get("frente"))
        v.setdefault("tipo_brief", "infra")
        v.setdefault("evidencia_fraca_total", 0)
        v.setdefault("scan_entradas_examinadas", 0)
        for _campo, _resumo, _padrao in (
                ("capacidade_render", "capacidade_resumo",
                 "sem_evidencia"),
                ("adocao", "adocao_resumo", "nenhuma")):
            if _campo not in v:
                _r = d.get(_resumo)
                v[_campo] = (next(iter(_r)) if type(_r) is dict
                             and len(_r) == 1 else _padrao)
        v.setdefault("scan_truncado", False)
        if "scan_nao_examinados_total" not in v:
            v["scan_nao_examinados_total"] = len(
                v.get("scan_nao_examinados") or [])
        if "scan_nao_examinados" not in v:
            v["scan_nao_examinados"] = [
                f"nao{i}.py" for i in range(
                    min(v["scan_nao_examinados_total"], 5))]
        v.setdefault("scan_incompleto",
                     v["scan_nao_examinados_total"] > 0)
        for _lista, _total in (("evidencia_forte",
                                "evidencia_forte_total"),
                               ("gate_hits", "gate_hits_total")):
            v.setdefault(_lista, [])
            v.setdefault(_total, len(v[_lista]))
        # 2y: fechamento capacidade/adocao/resposta consistente
        if v.get("adocao") not in (None, "nenhuma") \
                and v.get("gate_hits_total") == 0:
            v["gate_hits"] = ["sintetico.md"]; v["gate_hits_total"] = 1
        if v.get("capacidade_render") == "provavel" and not (
                v.get("evidencia_forte_total")
                or v.get("gate_hits_total")):
            v["evidencia_forte"] = ["sintetico.py"]
            v["evidencia_forte_total"] = 1
            v["evidencia_fraca_total"] = max(
                v.get("evidencia_fraca_total") or 0, 1)
        if v.get("capacidade_render") == "possivel" and not (
                v.get("evidencia_fraca_total")
                or v.get("tipo_brief") == "corpo"):
            v["evidencia_fraca_total"] = 1
        v.setdefault("resposta_esperada",
                     "sem-render esperado; silencio ainda = NO-GO"
                     if v.get("capacidade_render") == "sem_evidencia"
                     else "ack-gate 2g <sha> ou sem-render "
                          "(compromisso)")
        # 2z: totais nao maiores que o scan; truncado = teto
        v["scan_entradas_examinadas"] = max(
            v.get("scan_entradas_examinadas") or 0,
            v.get("evidencia_forte_total") or 0,
            v.get("evidencia_fraca_total") or 0,
            (v.get("gate_hits_total") or 0) - 1,
            v.get("scan_nao_examinados_total") or 0)
        if v.get("scan_truncado"):
            v["scan_entradas_examinadas"] = 2000
    d.setdefault("somente_leitura", True)
    for _flag in ("tocou_frentes_vivas", "migrou_alguma_frente",
                  "criou_store_real", "enviou_steer", "ligou_cordao"):
        d.setdefault(_flag, False)
    # 2z: utc parseavel com fuso + leitura exata do instrumento
    if d.get("snapshot_utc") in (None, "t", "t0"):
        d["snapshot_utc"] = "2026-12-14T00:00:00+00:00"
    elif d.get("snapshot_utc") == "t1":
        d["snapshot_utc"] = "2026-12-14T00:01:00+00:00"
    d.setdefault("scratch", "/a")
    d.setdefault("frentes_vivas_declaradas", len(vivas))
    if "status_checkpoint" not in d:
        _sc = dict(_Counter(v.get("status") for v in vivas
                             if type(v) is dict))
        _td = d.get("total_dirs")
        if type(_td) is int and _td > sum(_sc.values()):
            _sc["done"] = _sc.get("done", 0) + _td - sum(_sc.values())
        d["status_checkpoint"] = _sc
    d.setdefault("total_dirs", sum(d["status_checkpoint"].values()))
    for _resumo, _campo in (("capacidade_resumo", "capacidade_render"),
                            ("adocao_resumo", "adocao")):
        d.setdefault(_resumo, dict(_Counter(
            v[_campo] for v in vivas if type(v) is dict)))
    d.setdefault("adocao_gate_2g_evidencia",
                 f"{d['adocao_resumo'].get('gate_2g_evidencia', 0)}"
                 f"/{len(vivas)}")
    d.setdefault("store_real_existe", False)
    d.setdefault("store_real_eh_dir", False)
    d.setdefault("store_variante_presente", False)
    d.setdefault("godot_processos_contagem_proc", 0)
    from auditoria_capacidade import LEITURA_SNAPSHOT as _LEIT2z
    if d.get("leitura") in (None, "sintetico"):
        d["leitura"] = _LEIT2z
    for _lista, _total, _prefixo in (
            ("indeterminadas_sem_checkpoint_mtime_2h",
             "indeterminadas_total", "indet"),
            ("status_desconhecidos", "status_desconhecidos_total",
             "desc")):
        if _lista not in d:
            _n = d.get(_total) or 0
            d[_lista] = [{"frente": f"{_prefixo}{i}"}
                         for i in range(min(_n, 40))]
        d.setdefault(_total, len(d[_lista]))
        # 2y: item completo consistente (motivo/idade/status)
        for _it in d[_lista] if type(d.get(_lista)) is list else []:
            if type(_it) is dict:
                if _lista.startswith("indeterminadas"):
                    _it.setdefault("idade_mtime_h", 0.5)
                    _it.setdefault("motivo", "sem_checkpoint")
                # 2z: motivo x status consistente
                _it.setdefault("status_declarado", {
                    "done_com_atividade_posterior": "done",
                    "checkpoint_aninhado_running": "running",
                    "checkpoint_aninhado_variante": "ilegivel",
                }.get(_it.get("motivo")))
    if "identidades_divergentes" not in d:
        d["identidades_divergentes"] = [
            {"frente": v["frente"],
             "front_id_canonico": v.get("front_id_canonico"),
             "identidade": v.get("identidade")} for v in vivas
            if type(v) is dict and v.get("identidade_divergente")]
    d.setdefault("identidades_divergentes_total",
                 len(d["identidades_divergentes"]))
    if "identidades_duplicadas" not in d:
        d["identidades_duplicadas"] = sorted(
            fid for fid, n in _Counter(
                v.get("front_id_canonico") for v in vivas
                if type(v) is dict and v.get("front_id_canonico")
            ).items() if n > 1)
    d.setdefault("identidades_duplicadas_total",
                 len(d["identidades_duplicadas"]))
    d.setdefault("vivas_scan_truncado_total", sum(
        1 for v in vivas if type(v) is dict and v.get("scan_truncado")))
    d.setdefault("vivas_scan_incompleto_total", sum(
        1 for v in vivas if type(v) is dict
        and v.get("scan_incompleto")))
    return d


ACK2G = f"ack-gate 2g {GATE_SHA256}"
ACK2E = f"ack-gate 2e {GATE_2E_SHA256}"
GATE_2G_DIR = BASE.parent / "infra-render-slot-rollback-fencing-2g-2026-12-14"


def _roster():
    return [{"front_id": f"corpo-sim-{i+1}", "capaz_render": True}
            for i in range(3)] + [{"front_id": "infra-sim",
                                   "capaz_render": False}]


def _todos(roster, t=10.0):
    return [{"front_id": r["front_id"],
             "texto": "sem-render" if r["front_id"] == "infra-sim" else ACK2G,
             "t_s": t} for r in roster]


def deriva_parser():
    """Variantes que um parser leniente aceitaria; o canonico byte-exato
    rejeita todas (2j: sem normalizacao de espacos/maiusculas)."""
    casos = [
        ("canonico", ACK2G, "ack-gate"),
        ("espacos_ascii_extras", f"  ack-gate   2g\t{GATE_SHA256} ", "invalido"),
        ("tab_separador", f"ack-gate\t2g\t{GATE_SHA256}", "invalido"),
        ("newline_final", ACK2G + "\n", "invalido"),
        ("sem_render_espacos", " sem-render ", "invalido"),
        ("texto_longo", ACK2G + " " + "x" * 80, "invalido"),
        ("sha_maiusculo", f"ack-gate 2g {GATE_SHA256.upper()}", "invalido"),
        ("versao_maiuscula", f"ack-gate 2G {GATE_SHA256}", "invalido"),
        ("comando_maiusculo", f"ACK-GATE 2g {GATE_SHA256}", "invalido"),
        ("nbsp_separador", "ack-gate\u00a02g\u00a0" + GATE_SHA256, "invalido"),
        ("zero_width_no_comando", "ack\u200b-gate 2g " + GATE_SHA256, "invalido"),
        ("homoglyph_cirilico", "\u0430ck-gate 2g " + GATE_SHA256, "invalido"),
        ("crase_markdown", f"`{ACK2G}`", "invalido"),
        ("prefixo_ok", f"ok {ACK2G}", "invalido"),
        ("sufixo_ponto", ACK2G + ".", "invalido"),
        ("sha_prefixo_0x", f"ack-gate 2g 0x{GATE_SHA256}", "invalido"),
        ("sha_com_hifens", "ack-gate 2g " + "-".join(
            GATE_SHA256[i:i+8] for i in range(0, 64, 8)), "invalido"),
        ("duas_linhas", ACK2G + "\nsem-render", "invalido"),
        ("sem_render_ponto", "sem-render.", "invalido"),
        ("sem_render_espaco_interno", "sem - render", "invalido"),
        ("versao_2h_futura", f"ack-gate 2h {GATE_SHA256}", "invalido"),
        ("rotulo_2g_sha_2e", f"ack-gate 2g {GATE_2E_SHA256}", "invalido"),
        ("controle_nul", ACK2G + "\x00", "invalido"),
    ]
    out = []
    for nome, texto, esperado in casos:
        tipo = parse_ack(texto)["tipo"]
        assert tipo == esperado, (nome, tipo, esperado)
        out.append({"caso": nome, "tipo": tipo, "esperado": esperado})
    return out


def deriva_quorum():
    r = _roster()
    cen = []

    def caso(nome, roster, acks, esperado, **kw):
        d = avaliar(roster, acks, dono_id=kw.pop("dono_id", "corpo-sim-1"),
                    **kw)
        assert d["decisao"] == esperado, (nome, d)
        json.dumps(d)  # 2m: retorno sempre registravel
        assert d["cordao_ligado"] is False and d["steer_enviado"] is False
        assert d["mortos"] == 0
        cen.append({"cenario": nome, "decisao": d["decisao"],
                    "motivos": d["motivos"], "faltantes": d["faltantes"],
                    "desconhecidos": d["desconhecidos"]})

    caso("base_sem_deriva_go", r, _todos(r), "GO")
    # frente nova nasce durante a janela e responde: roster congelado
    # divergiu do vivo -> re-auditar, nao contar por fora
    caso("frente_nova_na_janela_nogo", r, _todos(r) + [
        {"front_id": "corpo-nova", "texto": ACK2G, "t_s": 30.0}], "NO-GO")
    # frente sai do roster novo mas o ack velho dela chega: idem
    r2 = [x for x in r if x["front_id"] != "corpo-sim-3"]
    caso("ack_de_frente_que_saiu_nogo", r2, _todos(r), "NO-GO")
    # roster novo sem a que saiu, acks so do roster novo: GO (re-congelado)
    caso("roster_recongelado_go", r2, _todos(r2), "GO")
    # dono troca no meio: dono novo so deu sem-render -> NO-GO
    acks = _todos(r)
    acks[1] = {"front_id": "corpo-sim-2", "texto": "sem-render", "t_s": 10.0}
    caso("dono_trocado_sem_ack_gate_nogo", r, acks, "NO-GO",
         dono_id="corpo-sim-2")
    # excecao 2e registrada para outra frente nao cobre esta
    acks = _todos(r)
    acks[1] = {"front_id": "corpo-sim-2", "texto": ACK2E, "t_s": 10.0}
    caso("excecao_2e_de_outra_frente_nogo", r, acks, "NO-GO",
         excecoes_obediencia=["corpo-sim-3"])
    caso("excecao_2e_certa_go_condicional", r, acks, "GO_CONDICIONAL",
         excecoes_obediencia=["corpo-sim-2"])
    # tempo derivado/malformado: NaN (GO espurio na 2h), inf, bool, texto
    for nome, t in [("t_nan_nogo", float("nan")), ("t_inf_nogo", float("inf")),
                    ("t_bool_nogo", True), ("t_texto_nogo", "10")]:
        acks = _todos(r); acks[0] = {**acks[0], "t_s": t}
        caso(nome, r, acks, "NO-GO")
    # entrada malformada nao quebra o avaliador (crash na 2h)
    caso("ack_nao_objeto_nogo", r, _todos(r) + ["lixo"], "NO-GO")
    caso("roster_entrada_invalida_nogo", r + [{}], _todos(r), "NO-GO")
    caso("janela_nan_nogo", r, _todos(r), "NO-GO", janela_s=float("nan"))
    # ack tardio + recoleta no ciclo seguinte com roster recongelado: GO
    acks = _todos(r); acks[2] = {**acks[2], "t_s": 121.0}
    caso("tardio_ciclo1_nogo", r, acks, "NO-GO")
    caso("recoleta_ciclo2_go", r, _todos(r, t=5.0), "GO")
    # 2j: dono fora do roster congelado (GO espurio na 2i) = NO-GO
    caso("dono_fora_do_roster_nogo", r, _todos(r) + [
        {"front_id": "dono-externo", "texto": ACK2G, "t_s": 5.0}], "NO-GO",
        dono_id="dono-externo")
    # 2j: containers malformados nao quebram o avaliador (TypeError na 2i)
    caso("roster_nao_lista_nogo", 42, _todos(r), "NO-GO")
    caso("acks_nao_lista_nogo", r, 42, "NO-GO")
    caso("excecao_unhashable_nogo", r, _todos(r), "NO-GO",
         excecoes_obediencia=[[]])
    caso("roster_texto_nogo", "corpo-sim-1", _todos(r), "NO-GO")
    # 2k: identidade ambigua/unhashable e numeros que quebravam a 2j
    caso("roster_id_unhashable_nogo", [{"front_id": []}], _todos(r), "NO-GO")
    caso("ack_fid_unhashable_nogo", r,
         [{"front_id": [], "texto": ACK2G, "t_s": 1.0}], "NO-GO")
    caso("dono_unhashable_nogo", r, _todos(r), "NO-GO", dono_id=[])
    caso("janela_texto_nogo", r, _todos(r), "NO-GO", janela_s="120")
    caso("t_int_gigante_nogo", r,
         [{**a, "t_s": 10**400} if i == 0 else a
          for i, a in enumerate(_todos(r))], "NO-GO")
    caso("front_id_espaco_newline_nogo", [{"front_id": " a\nb "}],
         [{"front_id": " a\nb ", "texto": ACK2G, "t_s": 1.0}], "NO-GO",
         dono_id=" a\nb ")
    caso("front_id_maiuscula_unicode_nogo", [{"front_id": "Aé"}],
         [{"front_id": "Aé", "texto": ACK2G, "t_s": 1.0}], "NO-GO",
         dono_id="Aé")
    caso("excecao_nao_canonica_nogo", r, _todos(r), "NO-GO",
         excecoes_obediencia=["A B"])
    # 2l: teto de janela e tipos exatos (GO/crash na 2k)
    caso("janela_acima_contrato_nogo", r,
         [{**a, "t_s": 99999.0} if i == 0 else a
          for i, a in enumerate(_todos(r))], "NO-GO", janela_s=1e15)
    caso("janela_120_1_nogo", r, _todos(r), "NO-GO", janela_s=120.1)
    class _SEvil(str):
        def __hash__(self): raise RuntimeError("evil")
    caso("front_id_subclasse_str_nogo", [{"front_id": _SEvil("corpo-sim-1")}],
         _todos(r), "NO-GO")
    class _DEvil(dict):
        def get(self, *a): raise RuntimeError("evil")
    caso("ack_subclasse_dict_nogo", r, [_DEvil(front_id="corpo-sim-1")], "NO-GO")
    class _FEvil(float): pass
    caso("t_subclasse_float_nogo", r,
         [{**a, "t_s": _FEvil(1.0)} if i == 0 else a
          for i, a in enumerate(_todos(r))], "NO-GO")
    class _LEvil(list): pass
    caso("roster_subclasse_list_nogo", _LEvil(r), _todos(r), "NO-GO")
    # 2m: dono omitido/schema/tetos/eco (GO/crash/flood na 2l)
    caso("dono_omitido_todos_sem_render_nogo", r,
         [{**a, "texto": "sem-render"} for a in _todos(r)], "NO-GO",
         dono_id=None)
    caso("ack_chave_extra_nogo", r,
         [dict(a, dono=True) if i == 0 else a
          for i, a in enumerate(_todos(r))], "NO-GO")
    caso("roster_chave_extra_nogo", [dict(x, dono=True) for x in r],
         _todos(r), "NO-GO")
    caso("capaz_render_tipo_errado_nogo",
         [dict(x, capaz_render="sim") for x in r], _todos(r), "NO-GO")
    caso("excecao_fora_do_roster_nogo", r, _todos(r), "NO-GO",
         excecoes_obediencia=["frente-que-saiu"])
    caso("acks_acima_do_teto_nogo", r, _todos(r)*2000, "NO-GO")
    caso("desconhecido_gigante_placeholder_nogo", r, _todos(r) + [
        {"front_id": "x"*100000, "texto": ACK2G, "t_s": 1.0}], "NO-GO")
    caso("dono_objeto_retorno_json_seguro_nogo", r, _todos(r), "NO-GO",
         dono_id=object())
    # 2n: capacidade x resposta / chaves exatas / None / eco limitado
    r_inc = [dict(x, capaz_render=False) if x["front_id"] == "corpo-sim-1"
             else x for x in r]
    caso("dono_incapaz_ack_gate_nogo", r_inc, _todos(r), "NO-GO")
    acks = _todos(r); acks[3] = {**acks[3], "texto": ACK2G}
    caso("incapaz_nao_dono_ack_gate_go", r, acks, "GO")
    acks = _todos(r); acks[3] = {**acks[3], "texto": ACK2E}
    caso("incapaz_nao_dono_2e_com_excecao_go_condicional", r, acks,
         "GO_CONDICIONAL",
         excecoes_obediencia=["infra-sim"])
    class _KEvil(str): pass
    caso("ack_chave_subclasse_nogo", r,
         [{_KEvil("front_id"): a["front_id"], "texto": a["texto"],
           "t_s": a["t_s"]} if i == 0 else a
          for i, a in enumerate(_todos(r))], "NO-GO")
    caso("roster_chave_subclasse_nogo",
         [{_KEvil("front_id"): x["front_id"],
           "capaz_render": x["capaz_render"]} for x in r], _todos(r), "NO-GO")
    caso("excecoes_none_nogo", r, _todos(r), "NO-GO",
         excecoes_obediencia=None)
    caso("acks_none_nogo", r, None, "NO-GO")
    # eco limitado dentro do teto de container (2m: ~491KB de JSON)
    flood = _todos(r) + [{"front_id": f"z{i}-" + "x" * 110,
                          "texto": ACK2G, "t_s": 1.0} for i in range(4092)]
    d = avaliar(r, flood, dono_id="corpo-sim-1")
    assert d["decisao"] == "NO-GO" and len(d["desconhecidos"]) <= 64
    assert d["desconhecidos_total"] == 4092 and len(json.dumps(d)) < 30000
    cen.append({"cenario": "flood_desconhecidos_eco_limitado_nogo",
                "decisao": d["decisao"], "motivos": d["motivos"],
                "faltantes": d["faltantes"],
                "desconhecidos": d["desconhecidos"][:3]})
    d = avaliar(r, _todos(r), dono_id="corpo-sim-1",
                excecoes_obediencia=["x"] * 600)
    assert d["decisao"] == "NO-GO"
    assert len(d["motivos"]) == len(set(d["motivos"]))
    cen.append({"cenario": "motivos_sem_duplicar_nogo",
                "decisao": d["decisao"], "motivos": d["motivos"],
                "faltantes": d["faltantes"], "desconhecidos": []})
    # 2o: steer GO_CONDICIONAL floodava (60913 chars na 2n)
    roster512 = [{"front_id": f"f{i}-" + "x" * 110, "capaz_render": True}
                 for i in range(512)]
    d = avaliar(roster512,
                [{"front_id": x["front_id"], "texto": ACK2E, "t_s": 1.0}
                 for x in roster512],
                dono_id=roster512[0]["front_id"],
                excecoes_obediencia=[x["front_id"] for x in roster512])
    assert d["decisao"] == "GO_CONDICIONAL"
    assert len(d["steer_decisao_texto"]) < 10000
    assert "(total=512)" in d["steer_decisao_texto"]
    assert len(json.dumps(d)) < 30000
    cen.append({"cenario": "condicional_flood_steer_limitado_2o",
                "decisao": d["decisao"], "motivos": d["motivos"],
                "faltantes": [], "desconhecidos": []})
    # 2o: comparar_snapshot malformado/duplicado/flood (crash na 2n)
    from auditoria_capacidade import comparar_snapshot
    import copy as _copy
    for nome, ant, atu in [
            ("snapshot_vivas_nao_lista", {"vivas": 42}, {"vivas": []}),
            ("snapshot_item_nao_objeto", {"vivas": ["x"]}, {"vivas": []}),
            ("snapshot_sem_frente", {"vivas": [{}]}, {"vivas": []}),
            ("snapshot_duplicada", {"vivas": [{"frente": "x"},
                                              {"frente": "x"}]},
             {"vivas": [{"frente": "x"}]})]:
        c = comparar_snapshot(ant, atu)
        assert c["deriva"] is True, (nome, c)
        json.dumps(c)
        cen.append({"cenario": nome + "_deriva_2o", "decisao": "NO-GO",
                    "motivos": c["snapshot_malformado"]
                    or ["frente_duplicada"],
                    "faltantes": [], "desconhecidos": []})
    snap = lambda vs: {"snapshot_utc": "t", "vivas": vs}  # noqa: E731
    big = lambda st: snap([{"frente": f"f{i}-" + "x" * 110,  # noqa: E731
                            "status": st, "capacidade_render": "provavel",
                            "adocao": "nenhuma"} for i in range(512)])
    c = comparar_snapshot(big("running"), big("aguardando_manual"))
    assert c["mudancas_total"] == 512 and len(c["mudancas"]) <= 64
    assert len(json.dumps(c)) < 30000
    cen.append({"cenario": "snapshot_mudancas_flood_limitado_2o",
                "decisao": "NO-GO", "motivos": ["deriva_snapshot"],
                "faltantes": [], "desconhecidos": []})
    # 2p: status nao-texto crashava a auditoria 2o; tetos reais
    import auditoria_capacidade as _ac
    from auditoria_capacidade import auditar
    for nome, st in [("status_lista", ["running"]),
                     ("status_dict", {"s": "running"})]:
        with tempfile.TemporaryDirectory() as td:
            root = Path(td); a = root / "frente-a"; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": st, "front_id": "frente-a"}))
            doc = auditar(root, agora=1_800_000_000.0)  # nao crasha
            assert doc["frentes_vivas_declaradas"] == 0
            assert doc["status_checkpoint"] == {"desconhecido": 1}
            assert len(doc["status_desconhecidos"]) == 1
        cen.append({"cenario": nome + "_sem_crash_2p", "decisao": "NO-GO",
                    "motivos": ["status_desconhecido"],
                    "faltantes": [], "desconhecidos": []})
    c = comparar_snapshot(
        {"vivas": [{"frente": f"f{i}"} for i in range(_ac.VIVAS_MAX + 1)]},
        {"vivas": [{"frente": f"f{i}"} for i in range(_ac.VIVAS_MAX + 1)]})
    assert c["deriva"] is True
    assert "vivas_acima_do_teto" in c["snapshot_malformado"]
    assert c["vivas_antes"] == _ac.VIVAS_MAX + 1
    cen.append({"cenario": "snapshot_acima_do_teto_deriva_2p",
                "decisao": "NO-GO", "motivos": c["snapshot_malformado"],
                "faltantes": [], "desconhecidos": []})
    with tempfile.TemporaryDirectory() as td:
        root = Path(td); a = root / "viva"; a.mkdir()
        (a / "checkpoint.json").write_text(
            '{"status": "running", "front_id": "viva"}')
        (a / "front.json").write_text('{"front_id": "viva"}')
        with open(a / "gate_cliente.py", "wb") as f:
            f.write(b"x" * (_ac.GATE_MAX + 1))
        doc = auditar(root, agora=1_800_000_000.0)
        v = doc["vivas"][0]
        assert v["adocao"] == "gate_copia_divergente", v
        assert any("tamanho_acima_do_teto" in h for h in v["gate_hits"])
    cen.append({"cenario": "gate_gigante_divergente_sem_hash_2p",
                "decisao": "NO-GO", "motivos": ["gate_copia_divergente"],
                "faltantes": [], "desconhecidos": []})
    _scan_max_real = _ac.SCAN_MAX
    try:
        _ac.SCAN_MAX = 10  # teto pequeno so p/ provar o mecanismo rapido
        with tempfile.TemporaryDirectory() as td:
            root = Path(td); a = root / "viva"; a.mkdir()
            (a / "checkpoint.json").write_text(
                '{"status": "running", "front_id": "viva"}')
            (a / "front.json").write_text('{"front_id": "viva"}')
            for i in range(30):
                (a / f"f{i}.md").write_text("godot render\n")
            doc = auditar(root, agora=1_800_000_000.0)
            v = doc["vivas"][0]
            assert v["scan_truncado"] is True, v
            assert v["scan_entradas_examinadas"] == 10
    finally:
        _ac.SCAN_MAX = _scan_max_real
    cen.append({"cenario": "scan_truncado_sinalizado_2p",
                "decisao": "NO-GO", "motivos": ["scan_truncado"],
                "faltantes": [], "desconhecidos": []})
    # 2q: JSON nao-estrito fabricava status/identidade na 2p
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        for nome, raw in [
                ("dup-running-done",
                 b'{"status":"running","status":"done","front_id":"x"}'),
                ("dup-done-running",
                 b'{"status":"done","status":"running","front_id":"x"}')]:
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_bytes(raw)
            (a / "front.json").write_text('{"front_id": "x"}')
        doc = auditar(root, agora=1_800_000_000.0)
        assert doc["frentes_vivas_declaradas"] == 0, doc
        assert doc["status_checkpoint"] == {"desconhecido": 2}
        assert doc["status_desconhecidos_total"] == 2
    cen.append({"cenario": "json_chave_duplicada_ilegivel_2q",
                "decisao": "NO-GO", "motivos": ["status_desconhecido"],
                "faltantes": [], "desconhecidos": []})
    with tempfile.TemporaryDirectory() as td:
        root = Path(td); a = root / "a"; a.mkdir()
        (a / "checkpoint.json").write_bytes(
            b'{"status":"run\xffning","front_id":"a\xff"}')
        (a / "front.json").write_text('{"front_id": "a"}')
        doc = auditar(root, agora=1_800_000_000.0)
        assert doc["frentes_vivas_declaradas"] == 0, doc
        assert doc["status_checkpoint"] == {"desconhecido": 1}
    cen.append({"cenario": "json_utf8_invalido_nao_fabrica_2q",
                "decisao": "NO-GO", "motivos": ["status_desconhecido"],
                "faltantes": [], "desconhecidos": []})
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        for nome, raw in [("nan", '{"status":"running","front_id":"a","x":NaN}'),
                          ("inf", '{"status":"running","front_id":"a","x":Infinity}'),
                          ("big", '{"status":"running","front_id":"a","x":1e999}')]:
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(raw)
            (a / "front.json").write_text('{"front_id": "a"}')
        doc = auditar(root, agora=1_800_000_000.0)
        assert doc["frentes_vivas_declaradas"] == 0, doc
        assert doc["status_checkpoint"] == {"desconhecido": 3}
    cen.append({"cenario": "json_nan_inf_float_ilegivel_2q",
                "decisao": "NO-GO", "motivos": ["status_desconhecido"],
                "faltantes": [], "desconhecidos": []})
    # 2q: evidencia atras de arquivo acima do teto nao some em silencio
    with tempfile.TemporaryDirectory() as td:
        root = Path(td); a = root / "viva"; a.mkdir()
        (a / "checkpoint.json").write_text(
            '{"status": "running", "front_id": "viva"}')
        (a / "front.json").write_text('{"front_id": "viva"}')
        (a / "render.py").write_text(
            "#" + "x" * (_ac.DOC_MAX + 10) +
            "\nimport subprocess\nsubprocess.run(['godot','--headless'])\n")
        doc = auditar(root, agora=1_800_000_000.0)
        v = doc["vivas"][0]
        assert v["scan_incompleto"] is True, v
        assert v["scan_nao_examinados_total"] == 1
        assert v["scan_nao_examinados"] == ["render.py"]
        assert doc["vivas_scan_incompleto_total"] == 1
    cen.append({"cenario": "scan_incompleto_sinalizado_2q",
                "decisao": "NO-GO", "motivos": ["scan_incompleto"],
                "faltantes": [], "desconhecidos": []})
    # 2q: flip scan_truncado/incompleto entre snapshots = deriva
    _v = _snap_completo({"vivas": [
        {"frente": "x", "status": "running", "scan_truncado": False,
         "scan_incompleto": False}]})
    for campo in ("scan_truncado", "scan_incompleto"):
        _mut_v = _copy.deepcopy(_v)
        _mut_v["vivas"][0][campo] = True
        c = comparar_snapshot(_v, _mut_v)
        assert c["deriva"] is True and c["mudancas_total"] == 1, c
    cen.append({"cenario": "scan_flip_deriva_2q",
                "decisao": "NO-GO", "motivos": ["deriva_snapshot"],
                "faltantes": [], "desconhecidos": []})
    # 2q: surrogate solto ilegivel; nome de dir invalido nao crasha JSON
    import os as _os
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        a = root / "surr"; a.mkdir()
        (a / "checkpoint.json").write_text(
            '{"status":"running","front_id":"a\\ud800x"}')
        (a / "front.json").write_text('{"front_id": "surr"}')
        b = root / _os.fsdecode(b"frente-\xff"); b.mkdir()
        (b / "checkpoint.json").write_text(
            '{"status":"running","front_id":"x"}')
        (b / "front.json").write_text('{"front_id": "x"}')
        doc = auditar(root, agora=1_800_000_000.0)
        assert doc["frentes_vivas_declaradas"] == 1, doc
        json.dumps(doc, ensure_ascii=False).encode("utf-8")  # nao crasha
    cen.append({"cenario": "surrogate_e_dir_invalido_json_seguro_2q",
                "decisao": "NO-GO", "motivos": ["status_desconhecido"],
                "faltantes": [], "desconhecidos": []})
    # 2r: spawn atras de profundidade/poda/sufixo/executavel/.gd nao
    # lia sem_evidencia limpo na 2q (probe); agora e provavel
    import os as _os2
    _spawn = ("import subprocess\n"
              "subprocess.run(['godot','--headless'])\n")
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        casos2r = {"profunda": ("a/b/c/render.py", _spawn),
                   "poda-out": ("out/render.py", _spawn),
                   "maiuscula": ("render.PY", _spawn),
                   "sem-ext": ("render", "#!/bin/sh\ngodot --headless\n"),
                   "gdscript": ("main.gd",
                                "func _ready(): OS.create_process("
                                "'godot',['--headless'])\n")}
        for nome, (rel, txt) in casos2r.items():
            a = root / nome; (a / rel).parent.mkdir(parents=True)
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps({"front_id": nome}))
            (a / rel).write_text(txt)
        _os2.chmod(root / "sem-ext/render", 0o755)
        doc = auditar(root, agora=1_800_000_000.0)
        assert doc["frentes_vivas_declaradas"] == 5, doc
        assert all(v["capacidade_render"] == "provavel"
                   and v["scan_incompleto"] is False
                   for v in doc["vivas"]), doc["vivas"]
    cen.append({"cenario": "scan_codigo_oculto_provavel_2r",
                "decisao": "NO-GO", "motivos": ["capacidade_provavel"],
                "faltantes": [], "desconhecidos": []})
    # 2r: symlink de diretorio = scan_incompleto sinalizado, nao seguido
    with tempfile.TemporaryDirectory() as td:
        root = Path(td); a = root / "linkdir"; a.mkdir()
        (a / "checkpoint.json").write_text(
            '{"status": "running", "front_id": "linkdir"}')
        (a / "front.json").write_text('{"front_id": "linkdir"}')
        alvo = root / "alvo-fora"; alvo.mkdir()
        (alvo / "render.py").write_text(_spawn)
        (a / "codigo").symlink_to(alvo, target_is_directory=True)
        doc = auditar(root, agora=1_800_000_000.0)
        v = doc["vivas"][0]
        assert v["scan_incompleto"] is True, v
        assert v["scan_nao_examinados_total"] == 1, v
        assert v["capacidade_render"] == "sem_evidencia", v
    cen.append({"cenario": "scan_symlink_dir_incompleto_2r",
                "decisao": "NO-GO", "motivos": ["scan_incompleto"],
                "faltantes": [], "desconhecidos": []})
    # 2r: total de nao-examinados mudando entre snapshots = deriva
    _v2 = _snap_completo({"vivas": [
        {"frente": "x", "status": "running", "scan_incompleto": True,
         "scan_nao_examinados_total": 33}]})
    _mut_v2 = _copy.deepcopy(_v2)
    _mut_v2["vivas"][0]["scan_nao_examinados_total"] = 34
    c = comparar_snapshot(_v2, _mut_v2)
    assert c["deriva"] is True and c["mudancas_total"] == 1, c
    cen.append({"cenario": "scan_total_mudanca_deriva_2r",
                "decisao": "NO-GO", "motivos": ["deriva_snapshot"],
                "faltantes": [], "desconhecidos": []})
    # 2s: shebang/extensoes/Makefile provavel, .tscn possivel (2r:
    # sem_evidencia limpo em todos)
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        casos2s = {"shebang-txt": ("render.txt",
                                   "#!/usr/bin/env python3\n" + _spawn),
                   "pyw": ("render.pyw", _spawn),
                   "js": ("render.js",
                          "require('child_process').exec("
                          "'godot --headless')\n"),
                   "makefile": ("Makefile",
                                "render:\n\tgodot --headless\n")}
        for nome, (rel, txt) in casos2s.items():
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps({"front_id": nome}))
            (a / rel).write_text(txt)
        _os2.chmod(root / "shebang-txt/render.txt", 0o755)
        a = root / "cena"; a.mkdir()
        (a / "checkpoint.json").write_text(
            '{"status": "running", "front_id": "cena"}')
        (a / "front.json").write_text('{"front_id": "cena"}')
        (a / "main.tscn").write_text("[gd_scene]\n")
        doc = auditar(root, agora=1_800_000_000.0)
        _por = {v["frente"]: v for v in doc["vivas"]}
        assert all(_por[n]["capacidade_render"] == "provavel"
                   for n in casos2s), doc["vivas"]
        assert _por["cena"]["capacidade_render"] == "possivel", doc
    cen.append({"cenario": "scan_shebang_extensoes_provavel_2s",
                "decisao": "NO-GO", "motivos": ["capacidade_provavel"],
                "faltantes": [], "desconhecidos": []})
    # 2s: frente oculta entra no roster; store declarado fica fora
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        for nome in (".oculta", ".slot-exclusivo"):
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome.strip(".")}))
            (a / "front.json").write_text(json.dumps(
                {"front_id": nome.strip(".")}))
            (a / "render.py").write_text(_spawn)
        doc = auditar(root, agora=1_800_000_000.0)
        assert [v["frente"] for v in doc["vivas"]] == [".oculta"], doc
        assert doc["store_real_existe"] is True
    cen.append({"cenario": "frente_oculta_no_roster_2s",
                "decisao": "NO-GO", "motivos": ["roster_oculto"],
                "faltantes": [], "desconhecidos": []})
    # 2s: recencia da indeterminada pelo doc, nao so pelo dir
    with tempfile.TemporaryDirectory() as td:
        root = Path(td); agora = 1_800_000_000.0
        a = root / "indet"; a.mkdir()
        (a / "checkpoint.json").write_text(
            '{"status": "???", "front_id": "indet"}')
        b = root / "sem-ckpt"; b.mkdir()
        (b / "BRIEF.json").write_text('{"nome": "sem-ckpt"}')
        for d, doc_nome in ((a, "checkpoint.json"), (b, "BRIEF.json")):
            _os2.utime(d, (agora - 10 * 3600, agora - 10 * 3600))
            _os2.utime(d / doc_nome, (agora - 60, agora - 60))
        doc = auditar(root, agora=agora)
        assert doc["indeterminadas_total"] == 2, doc
    cen.append({"cenario": "indeterminada_recencia_doc_2s",
                "decisao": "NO-GO", "motivos": ["indeterminada"],
                "faltantes": [], "desconhecidos": []})
    # 2s: comparar_snapshot ve topo e campos por viva (2r: deriva=False)
    _base = _snap_completo({"vivas": [{"frente": "x", "status": "running",
                        "capacidade_render": "provavel",
                        "adocao": "nenhuma", "front_id_canonico": "x",
                        "identidade_divergente": False,
                        "scan_truncado": False, "scan_incompleto": True,
                        "scan_nao_examinados_total": 1,
                        "scan_nao_examinados": ["z.py"],
                        "tipo_brief": "infra",
                        "resposta_esperada": "ack-gate 2g <sha> ou "
                        "sem-render (compromisso)",
                        "identidade": {"dir": "x", "brief": "x"}}],
             "indeterminadas_total": 0, "status_desconhecidos_total": 0,
             "identidades_duplicadas_total": 0,
             "store_real_existe": False, "frentes_vivas_declaradas": 1})
    import copy as _copy
    for _mut in (lambda d: d.update(indeterminadas_total=1),
                 lambda d: d.update(status_desconhecidos_total=1),
                 lambda d: d.update(identidades_duplicadas_total=1),
                 lambda d: d.update(store_real_existe=True),
                 lambda d: d.update(frentes_vivas_declaradas=19),
                 lambda d: d["vivas"][0].update(tipo_brief="corpo"),
                 lambda d: d["vivas"][0].update(resposta_esperada="b"),
                 lambda d: d["vivas"][0].update(
                     scan_nao_examinados=["a.py"]),
                 lambda d: d["vivas"][0]["identidade"].update(brief="y")):
        _atu = _copy.deepcopy(_base); _mut(_atu)
        c = comparar_snapshot(_base, _atu)
        assert c["deriva"] is True, c
        json.dumps(c)
    assert comparar_snapshot(_base, _copy.deepcopy(_base))["deriva"] \
        is False
    cen.append({"cenario": "comparar_topo_e_campos_deriva_2s",
                "decisao": "NO-GO", "motivos": ["deriva_snapshot"],
                "faltantes": [], "desconhecidos": []})
    # 2t: codigo/config fora da lista + UTF-16 provavel (2s:
    # sem_evidencia limpo em todos)
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        casos2t = {
            "go": ("render.go", 'package main\nimport "os/exec"\n'
                   'func main(){exec.Command("godot","--headless")}\n'),
            "rs": ("render.rs", 'fn main(){std::process::Command::new'
                   '("godot").arg("--headless");}\n'),
            "ipynb": ("render.ipynb",
                      json.dumps({"cells": [{"source": _spawn}]})),
            "yml": (".github/workflows/render.yml",
                    "jobs:\n  r:\n    steps:\n"
                    "      - run: godot --headless\n"),
            "dockerfile": ("Dockerfile", "FROM x\nRUN godot --headless\n"),
            "cmake": ("CMakeLists.txt",
                      "execute_process(COMMAND godot --headless)\n"),
            "toml": ("Taskfile.toml",
                     "[tasks.render]\ncmd='godot --headless'\n"),
            "pyz": ("render.pyz", _spawn)}
        for nome, (rel, txt) in casos2t.items():
            a = root / nome; (a / rel).parent.mkdir(parents=True,
                                                     exist_ok=True)
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps({"front_id": nome}))
            (a / rel).write_text(txt)
        a = root / "utf16"; a.mkdir()
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": "utf16"}))
        (a / "front.json").write_text('{"front_id": "utf16"}')
        (a / "render.ps1").write_bytes(
            "Start-Process godot --headless\n".encode("utf-16"))
        (a / "render2.ps1").write_bytes(
            "Start-Process godot --headless\n".encode("utf-16-le"))
        doc = auditar(root, agora=1_800_000_000.0)
        _por = {v["frente"]: v for v in doc["vivas"]}
        assert all(_por[n]["capacidade_render"] == "provavel"
                   and _por[n]["scan_incompleto"] is False
                   for n in list(casos2t) + ["utf16"]), doc["vivas"]
    cen.append({"cenario": "scan_codigo_config_utf16_provavel_2t",
                "decisao": "NO-GO", "motivos": ["capacidade_provavel"],
                "faltantes": [], "desconhecidos": []})
    # 2t: frente running com prefixo infra-render-slot- entra no
    # roster (2s: excluida em silencio; so a propria sai)
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        a = root / "infra-render-slot-falsa-viva"; a.mkdir()
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": "running",
             "front_id": "infra-render-slot-falsa-viva"}))
        (a / "front.json").write_text(json.dumps(
            {"front_id": "infra-render-slot-falsa-viva"}))
        (a / "render.py").write_text(_spawn)
        doc = auditar(root, agora=1_800_000_000.0)
        assert [v["frente"] for v in doc["vivas"]] == \
            ["infra-render-slot-falsa-viva"], doc
        assert doc["vivas"][0]["capacidade_render"] == "provavel"
    cen.append({"cenario": "frente_prefixo_slot_no_roster_2t",
                "decisao": "NO-GO", "motivos": ["roster_prefixo"],
                "faltantes": [], "desconhecidos": []})
    # 2t: recencia da indeterminada pelo codigo na raiz, docs antigos
    with tempfile.TemporaryDirectory() as td:
        root = Path(td); agora = 1_800_000_000.0
        a = root / "indet-codigo"; a.mkdir()
        (a / "checkpoint.json").write_text(
            '{"status": "???", "front_id": "indet-codigo"}')
        (a / "render.py").write_text(_spawn)
        for _p, _t in ((a, agora - 10 * 3600),
                       (a / "checkpoint.json", agora - 10 * 3600),
                       (a / "render.py", agora - 60)):
            _os2.utime(_p, (_t, _t))
        doc = auditar(root, agora=agora)
        assert doc["indeterminadas_total"] == 1, doc
    cen.append({"cenario": "indeterminada_recencia_codigo_raiz_2t",
                "decisao": "NO-GO", "motivos": ["indeterminada"],
                "faltantes": [], "desconhecidos": []})
    # 2t: listas de topo mesmo total/membros trocados + resumos =
    # deriva (2s: deriva=False)
    _base2t = _snap_completo({"vivas": [{"frente": "x", "status": "running",
                          "capacidade_render": "provavel",
                          "adocao": "nenhuma", "front_id_canonico": "x",
                          "identidade_divergente": False}],
               "frentes_vivas_declaradas": 1, "indeterminadas_total": 1,
               "indeterminadas_sem_checkpoint_mtime_2h":
                   [{"frente": "a"}],
               "status_desconhecidos_total": 1,
               "status_desconhecidos": [{"frente": "a"}],
               "identidades_duplicadas_total": 0,
               "identidades_duplicadas": [],
               "identidades_divergentes_total": 0,
               "identidades_divergentes": [],
               "capacidade_resumo": {"provavel": 1},
               "adocao_resumo": {"nenhuma": 1},
               "status_checkpoint": {"running": 1, "done": 4}, "total_dirs": 5})
    for _mut in (
            lambda d: d.update(
                indeterminadas_sem_checkpoint_mtime_2h=[{"frente": "b"}]),
            lambda d: d.update(status_desconhecidos=[{"frente": "b"}]),
            lambda d: d.update(identidades_duplicadas=["fid-b"]),
            lambda d: d.update(identidades_divergentes=[{"frente": "b"}]),
            lambda d: d.update(capacidade_resumo={"sem_evidencia": 1}),
            lambda d: d.update(adocao_resumo={"gate_2g_evidencia": 1}),
            lambda d: d.update(status_checkpoint={"running": 2}),
            lambda d: d.update(total_dirs=6),
            lambda d: d.update(status_desconhecidos="lixo")):
        _atu = _copy.deepcopy(_base2t); _mut(_atu)
        c = comparar_snapshot(_base2t, _atu)
        assert c["deriva"] is True, c
        assert len(json.dumps(c)) < 30000
    assert comparar_snapshot(_base2t, _copy.deepcopy(_base2t))["deriva"] \
        is False
    cen.append({"cenario": "comparar_listas_topo_deriva_2t",
                "decisao": "NO-GO", "motivos": ["deriva_snapshot"],
                "faltantes": [], "desconhecidos": []})

    # 2u: UTF-32 sem BOM, fonte em __pycache__, .html/.xml/package.json
    # provavel; .pyc/.so fora de __pycache__ e symlink p/ fora =
    # scan_incompleto (2t: sem_evidencia/possivel limpo em todos)
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        casos2u = {
            "utf32le": ("render.ps1", "Start-Process godot --headless\n"
                        .encode("utf-32-le")),
            "utf32be": ("render.ps1", "Start-Process godot --headless\n"
                        .encode("utf-32-be")),
            "pycache-fonte": ("__pycache__/render.py", _spawn),
            "html": ("render.html", "<script>require('child_process')"
                     ".exec('godot --headless')</script>"),
            "buildxml": ("build.xml", '<project><exec executable='
                         '"godot"><arg value="--headless"/></exec>'
                         '</project>'),
            "packagejson": ("package.json",
                            '{"scripts":{"r":"godot --headless"}}')}
        for nome, (rel, txt) in casos2u.items():
            a = root / nome; (a / rel).parent.mkdir(parents=True,
                                                     exist_ok=True)
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps({"front_id": nome}))
            (a / rel).write_bytes(txt if isinstance(txt, bytes)
                                  else txt.encode())
        for nome, rel in (("sourceless", "render.pyc"),
                          ("extso", "render.so")):
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps({"front_id": nome}))
            (a / rel).write_bytes(b"\x00godot subprocess")
        a = root / "linkfora"; a.mkdir()
        (a / "checkpoint.json").write_text(
            '{"status": "running", "front_id": "linkfora"}')
        (a / "front.json").write_text('{"front_id": "linkfora"}')
        (a / "link.txt").symlink_to("/etc/hostname")
        doc = auditar(root, agora=1_800_000_000.0)
        _por = {v["frente"]: v for v in doc["vivas"]}
        assert all(_por[n]["capacidade_render"] == "provavel"
                   and _por[n]["scan_incompleto"] is False
                   for n in casos2u), doc["vivas"]
        assert all(_por[n]["scan_incompleto"] is True
                   for n in ("sourceless", "extso", "linkfora")), doc
    cen.append({"cenario": "scan_utf32_binario_symlink_provavel_2u",
                "decisao": "NO-GO", "motivos": ["capacidade_provavel"],
                "faltantes": [], "desconhecidos": []})
    # 2u: checkpoint variante de caixa/quebrado, done zumbi e
    # aninhado recente entram nas indeterminadas (2t: invisiveis)
    with tempfile.TemporaryDirectory() as td:
        root = Path(td); agora = 1_800_000_000.0
        b = root / "caixa"; b.mkdir()
        (b / "CHECKPOINT.json").write_text(
            '{"status":"running","front_id":"caixa"}')
        (b / "render.py").write_text(_spawn)
        c = root / "quebrado"; c.mkdir()
        (c / "checkpoint.json").symlink_to(root / "nao-existe")
        (c / "render.py").write_text(_spawn)
        for _d in (b, c):
            for _e in [_d] + list(_d.iterdir()):
                if not _e.is_symlink():
                    _os2.utime(_e, (agora - 60, agora - 60))
        d = root / "zumbi"; d.mkdir()
        (d / "checkpoint.json").write_text(
            '{"status":"done","front_id":"zumbi"}')
        (d / "front.json").write_text('{"front_id":"zumbi"}')
        (d / "render.py").write_text(_spawn)
        _os2.utime(d / "checkpoint.json", (agora - 3600, agora - 3600))
        _os2.utime(d / "render.py", (agora - 60, agora - 60))
        e = root / "grupo" / "aninhada"; e.mkdir(parents=True)
        (e / "checkpoint.json").write_text(
            '{"status":"running","front_id":"aninhada"}')
        _os2.utime(e / "checkpoint.json", (agora - 60, agora - 60))
        _os2.utime(root / "grupo", (agora - 10 * 3600, agora - 10 * 3600))
        doc = auditar(root, agora=agora)
        _ind = {x["frente"]: x["motivo"] for x in
                doc["indeterminadas_sem_checkpoint_mtime_2h"]}
        assert _ind.get("caixa") == "checkpoint_variante_ou_quebrado", doc
        assert _ind.get("quebrado") == \
            "checkpoint_variante_ou_quebrado", doc
        assert _ind.get("zumbi") == "done_com_atividade_posterior", doc
        assert _ind.get("grupo/aninhada") == \
            "checkpoint_aninhado_running", doc
        assert doc["frentes_vivas_declaradas"] == 0, doc
    cen.append({"cenario": "roster_variante_zumbi_aninhado_2u",
                "decisao": "NO-GO", "motivos": ["indeterminada"],
                "faltantes": [], "desconhecidos": []})
    # 2u: snapshot inconsistente/flag violada = malformado/deriva;
    # scratch e scan_entradas mudando = deriva (2t: deriva=False)
    _base2u = _snap_completo({"vivas": [{"frente": "x", "status": "running",
                          "capacidade_render": "provavel",
                          "adocao": "nenhuma", "scan_truncado": False,
                          "scan_incompleto": False,
                          "scan_entradas_examinadas": 10}],
               "frentes_vivas_declaradas": 1,
               "capacidade_resumo": {"provavel": 1},
               "adocao_resumo": {"nenhuma": 1},
               "adocao_gate_2g_evidencia": "0/1",
               "status_checkpoint": {"running": 1, "done": 2},
               "total_dirs": 3, "somente_leitura": True,
               "enviou_steer": False, "ligou_cordao": False,
               "scratch": "/a", "indeterminadas_total": 0,
               "indeterminadas_sem_checkpoint_mtime_2h": []})
    assert comparar_snapshot(_base2u, _copy.deepcopy(_base2u))["deriva"] \
        is False
    for _mut in (lambda d: d.update(capacidade_resumo={"provavel": 99}),
                 lambda d: d.update(status_checkpoint={"running": 99}),
                 lambda d: d.update(adocao_gate_2g_evidencia="5/1"),
                 lambda d: d.update(enviou_steer=True),
                 lambda d: d.update(somente_leitura=False),
                 lambda d: d.update(indeterminadas_total=3),
                 lambda d: d.update(scratch="/b"),
                 lambda d: d["vivas"][0].update(
                     scan_entradas_examinadas=11)):
        _atu = _copy.deepcopy(_base2u); _mut(_atu)
        c = comparar_snapshot(_base2u, _atu)
        assert c["deriva"] is True, c
        assert len(json.dumps(c)) < 30000
    cen.append({"cenario": "comparar_consistencia_interna_2u",
                "decisao": "NO-GO", "motivos": ["deriva_snapshot"],
                "faltantes": [], "desconhecidos": []})
    # 2u: alias symlink da propria frente nao entra no roster
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        propria = Path(__file__).resolve().parent
        (root / "alias-propria").symlink_to(propria,
                                            target_is_directory=True)
        doc = auditar(root, agora=1_800_000_000.0)
        assert doc["total_dirs"] == 0 and doc["vivas"] == [], doc
    cen.append({"cenario": "alias_propria_fora_roster_2u",
                "decisao": "NO-GO", "motivos": ["roster_propria"],
                "faltantes": [], "desconhecidos": []})
    # 2v: alias/hardlink/poda-caixa nao fabricam adocao gate 2g
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        for nome in ("alias-poda", "hardlink-poda", "caixa-poda"):
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps({"front_id": nome}))
        a = root / "alias-poda"; (a / "resultados").mkdir()
        (a / "resultados" / "auditoria.json").write_text(GATE_SHA256)
        _os2.symlink("resultados/auditoria.json", a / "nota.md")
        a = root / "hardlink-poda"; (a / "resultados").mkdir()
        (a / "resultados" / "auditoria.json").write_text(GATE_SHA256)
        _os2.link(a / "resultados" / "auditoria.json", a / "nota.md")
        a = root / "caixa-poda"; (a / "RESULTADOS").mkdir()
        (a / "RESULTADOS" / "nota.md").write_text(
            f"ack-gate 2g {GATE_SHA256}")
        doc = auditar(root, agora=1_800_000_000.0)
        assert all(v["adocao"] == "nenhuma" for v in doc["vivas"]), doc
        _por = {v["frente"]: v for v in doc["vivas"]}
        assert _por["alias-poda"]["scan_incompleto"] is True
        assert _por["hardlink-poda"]["scan_incompleto"] is True
    cen.append({"cenario": "alias_hardlink_poda_sem_adocao_2v",
                "decisao": "NO-GO", "motivos": ["scan_incompleto"],
                "faltantes": [], "desconhecidos": []})
    # 2v: executavel/config/binario/shebang/tscn/fifo nao lia limpo
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        casos2v = {"desktop": ("render.desktop",
                               "[Desktop Entry]\nExec=godot --headless\n"),
                   "systemd": ("render.service",
                               "[Service]\nExecStart=godot --headless\n"),
                   "envrc": (".envrc", "godot --headless &\n"),
                   "bats": ("render.bats", "run godot --headless\n"),
                   "psm1": ("render.psm1",
                            "Start-Process godot --headless\n"),
                   "vbs": ("render.vbs",
                           'CreateObject("WScript.Shell").Run '
                           '"godot --headless"\n'),
                   "tf": ("main.tf", 'provisioner "local-exec" '
                          '{ command = "godot --headless" }\n'),
                   "sql": ("render.sql",
                           "COPY t TO PROGRAM 'godot --headless';\n"),
                   "jsonc": ("deno.jsonc",
                             '{"tasks":{"r":"godot --headless"}}\n'),
                   "tasksjson": ("tasks.json",
                                 '{"tasks":[{"command":'
                                 '"godot --headless"}]}\n'),
                   "shebang-txt": ("render.txt",
                                   "#!/bin/sh\ngodot --headless\n"),
                   "tscn": ("main.tscn",
                            '[sub_resource type="GDScript"]\n'
                            'script/source = "OS.create_process'
                            '(\\"godot\\", [])"\n')}
        for nome, (rel, txt) in casos2v.items():
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps({"front_id": nome}))
            (a / rel).write_text(txt)
        for nome, rel in (("zipapp", "app.zip"), ("pyd", "mod.pyd"),
                          ("exe", "render.exe")):
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps({"front_id": nome}))
            (a / rel).write_bytes(b"\x00godot --headless")
        a = root / "fifo-py"; a.mkdir()
        (a / "checkpoint.json").write_text(
            '{"status": "running", "front_id": "fifo-py"}')
        (a / "front.json").write_text('{"front_id": "fifo-py"}')
        _os2.mkfifo(a / "render.py")
        doc = auditar(root, agora=1_800_000_000.0)
        _por = {v["frente"]: v for v in doc["vivas"]}
        assert all(_por[n]["capacidade_render"] == "provavel"
                   and _por[n]["scan_incompleto"] is False
                   for n in casos2v), doc["vivas"]
        assert all(_por[n]["scan_incompleto"] is True
                   for n in ("zipapp", "pyd", "exe", "fifo-py")), doc
        assert all(v["evidencia_forte_total"]
                   >= len(v["evidencia_forte"]) for v in doc["vivas"])
    cen.append({"cenario": "scan_executavel_config_binario_2v",
                "decisao": "NO-GO", "motivos": ["capacidade_provavel"],
                "faltantes": [], "desconhecidos": []})
    # 2v: snapshot que nao fecha com as vivas = malformado/deriva
    _base2v = _snap_completo({"vivas": [{"frente": "x", "status": "running",
                          "capacidade_render": "sem_evidencia",
                          "adocao": "nenhuma", "front_id_canonico": "x",
                          "identidade_divergente": False,
                          "scan_truncado": False, "scan_incompleto": False,
                          "scan_nao_examinados_total": 0,
                          "scan_nao_examinados": [],
                          "evidencia_forte": [], "evidencia_forte_total": 0,
                          "gate_hits": [], "gate_hits_total": 0,
                          "done_presente": False}],
               "frentes_vivas_declaradas": 1,
               "capacidade_resumo": {"sem_evidencia": 1},
               "adocao_resumo": {"nenhuma": 1},
               "adocao_gate_2g_evidencia": "0/1",
               "status_checkpoint": {"running": 1, "done": 4},
               "total_dirs": 5, "identidades_duplicadas": [],
               "identidades_duplicadas_total": 0,
               "identidades_divergentes": [],
               "identidades_divergentes_total": 0,
               "indeterminadas_total": 0,
               "indeterminadas_sem_checkpoint_mtime_2h": [],
               "store_real_existe": False, "store_real_eh_dir": False})
    assert comparar_snapshot(_base2v, _copy.deepcopy(_base2v))["deriva"] \
        is False
    for _mut in (lambda d: d.update(capacidade_resumo={"provavel": 1}),
                 lambda d: d.update(adocao_resumo=
                                    {"gate_2g_evidencia": 1}),
                 lambda d: d.update(status_checkpoint={"done": 5}),
                 lambda d: d.update(identidades_duplicadas_total=1),
                 lambda d: d.update(identidades_divergentes=
                                    [{"frente": "x"}],
                                    identidades_divergentes_total=1),
                 lambda d: d["vivas"][0].update(
                     scan_nao_examinados=["q.py"]),
                 lambda d: d["vivas"][0].update(
                     evidencia_forte_total=6),
                 lambda d: d.update(
                     indeterminadas_total=1,
                     indeterminadas_sem_checkpoint_mtime_2h=
                     [{"frente": "x"}]),
                 lambda d: d["vivas"][0].update(done_presente=True),
                 lambda d: d.update(store_real_eh_dir=True)):
        _atu = _copy.deepcopy(_base2v); _mut(_atu)
        c = comparar_snapshot(_base2v, _atu)
        assert c["deriva"] is True, c
        assert len(json.dumps(c)) < 30000
    cen.append({"cenario": "comparar_fecha_com_vivas_2v",
                "decisao": "NO-GO", "motivos": ["deriva_snapshot"],
                "faltantes": [], "desconhecidos": []})
    # 2v: DONE+running, brief variante e store quebrado visiveis
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        a = root / "done-running"; a.mkdir()
        (a / "checkpoint.json").write_text(
            '{"status":"running","front_id":"done-running"}')
        (a / "front.json").write_text('{"front_id":"done-running"}')
        (a / "DONE").write_text("{}")
        b = root / "brief-variante"; b.mkdir()
        (b / "checkpoint.json").write_text(
            '{"status":"running","front_id":"brief-variante"}')
        (b / "front.json").write_text('{"front_id":"brief-variante"}')
        (b / "brief.json").write_text(
            '{"nome":"outra-frente","tipo":"corpo"}')
        _os2.symlink("nao-existe", root / ".slot-exclusivo")
        doc = auditar(root, agora=1_800_000_000.0)
        _por = {v["frente"]: v for v in doc["vivas"]}
        assert _por["done-running"]["done_presente"] is True, doc
        assert _por["brief-variante"]["identidade_divergente"] is True
        assert _por["brief-variante"]["identidade"]["brief"] == \
            "outra-frente"
        assert doc["store_real_existe"] is True
        assert doc["store_real_eh_dir"] is False
    cen.append({"cenario": "roster_done_brief_store_2v",
                "decisao": "NO-GO", "motivos": ["identidade_divergente"],
                "faltantes": [], "desconhecidos": []})
    # 2w: sufixo duplo/binario/doc-config/shebang-BOM nao lia limpo
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        casos2w = {"py-txt": ("render.py.txt", _spawn),
                   "sh-bak": ("render.sh.bak", "godot --headless\n"),
                   "command": ("render.command", "godot --headless\n"),
                   "scpt": ("render.scpt",
                            'do shell script "godot --headless"\n'),
                   "tiltfile": ("Tiltfile",
                                "local_resource('r', "
                                "cmd='godot --headless')\n"),
                   "ini": ("render.ini", "[x]\ncmd=godot --headless\n"),
                   "env": (".env", "GODOT_CMD=godot --headless\n"),
                   "shebang-bom": ("render.txt",
                                   "\ufeff#!/bin/sh\ngodot --headless\n"),
                   "shebang-blank": ("render.txt",
                                     "\n#!/bin/sh\ngodot --headless\n")}
        for nome, (rel, txt) in casos2w.items():
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps({"front_id": nome}))
            (a / rel).write_text(txt)
        for nome, rel in (("bin", "render.bin"), ("pkl", "modelo.pkl"),
                          ("so1", "libx.so.1")):
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps({"front_id": nome}))
            (a / rel).write_bytes(b"\x7fELF\x00godot")
        _os2.chmod(root / "bin" / "render.bin", 0o755)
        a = root / "fifo-sem-ext"; a.mkdir()
        (a / "checkpoint.json").write_text(
            '{"status": "running", "front_id": "fifo-sem-ext"}')
        (a / "front.json").write_text('{"front_id": "fifo-sem-ext"}')
        _os2.mkfifo(a / "render")
        a = root / "txt-doc"; a.mkdir()
        (a / "checkpoint.json").write_text(
            '{"status": "running", "front_id": "txt-doc"}')
        (a / "front.json").write_text('{"front_id": "txt-doc"}')
        (a / "notas.txt").write_text("godot --headless\n")
        doc = auditar(root, agora=1_800_000_000.0)
        _por = {v["frente"]: v for v in doc["vivas"]}
        assert all(_por[n]["capacidade_render"] == "provavel"
                   and _por[n]["scan_incompleto"] is False
                   for n in casos2w), doc["vivas"]
        assert all(_por[n]["scan_incompleto"] is True
                   for n in ("bin", "pkl", "so1", "fifo-sem-ext")), doc
        assert _por["txt-doc"]["capacidade_render"] == "possivel", doc
    cen.append({"cenario": "scan_sufixo_duplo_binario_doc_2w",
                "decisao": "NO-GO", "motivos": ["capacidade_provavel"],
                "faltantes": [], "desconhecidos": []})
    # 2w: spawn indireto/comando direto forte; ofuscado incompleto
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        casos2w = {"shell-direto": ("x.sh", "#!/bin/sh\ngodot --path .\n"),
                   "make-direto": ("Makefile", "render:\n\tgodot --path .\n"),
                   "py-popen": ("x.py", "import os\nos.popen('godot .')\n"),
                   "py-from": ("x.py", "from subprocess import run\n"
                               "run(['godot','.'])\n"),
                   "js-execfile": ("x.js", "execFile('godot',['.'])\n"),
                   "js-spawn": ("x.js", "spawn('godot',['.'])\n"),
                   "lua-popen": ("x.lua", "io.popen('godot .')\n"),
                   "ruby-bt": ("x.rb", "`godot --path .`\n"),
                   "ps-invoke": ("x.ps1", "Invoke-Expression 'godot .'\n"),
                   "gd-pipe": ("main.gd", "func _ready(): "
                               "OS.execute_with_pipe('godot',[])\n")}
        for nome, (rel, txt) in casos2w.items():
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps({"front_id": nome}))
            (a / rel).write_text(txt)
        a = root / "ofuscado"; a.mkdir()
        (a / "checkpoint.json").write_text(
            '{"status": "running", "front_id": "ofuscado"}')
        (a / "front.json").write_text('{"front_id": "ofuscado"}')
        (a / "x.py").write_text(
            "import base64\nexec(base64.b64decode('aW1wb3J0'))\n")
        doc = auditar(root, agora=1_800_000_000.0)
        _por = {v["frente"]: v for v in doc["vivas"]}
        assert all(_por[n]["capacidade_render"] == "provavel"
                   for n in casos2w), doc["vivas"]
        assert _por["ofuscado"]["scan_incompleto"] is True, doc
        assert _por["ofuscado"]["capacidade_render"] == "possivel", doc
    cen.append({"cenario": "scan_spawn_indireto_ofuscado_2w",
                "decisao": "NO-GO", "motivos": ["capacidade_provavel"],
                "faltantes": [], "desconhecidos": []})
    # 2w: snapshot vazio/pelado/duplicada sem campos = malformado
    assert comparar_snapshot({}, {})["deriva"] is True
    assert comparar_snapshot({"vivas": [{"frente": "x"}]},
                             {"vivas": [{"frente": "x"}]}
                             )["snapshot_malformado"]
    _dup = {"vivas": [{"frente": "a", "front_id_canonico": "x"},
                      {"frente": "b", "front_id_canonico": "x"}]}
    assert comparar_snapshot(_dup, _copy.deepcopy(_dup))["deriva"] is True
    cen.append({"cenario": "comparar_campos_obrigatorios_2w",
                "decisao": "NO-GO", "motivos": ["deriva_snapshot"],
                "faltantes": [], "desconhecidos": []})
    # 2w: zumbi/sem-ckpt profundo, aninhado 2 niveis, DONE/store
    # variante e identidade alias visiveis
    with tempfile.TemporaryDirectory() as td:
        root = Path(td); agora = 1_800_000_000.0
        a = root / "zumbi-profundo"; (a / "scripts").mkdir(parents=True)
        (a / "checkpoint.json").write_text(
            '{"status":"done","front_id":"zumbi-profundo"}')
        (a / "front.json").write_text('{"front_id":"zumbi-profundo"}')
        (a / "scripts" / "render.py").write_text(_spawn)
        _os2.utime(a / "checkpoint.json", (agora - 3600, agora - 3600))
        _os2.utime(a / "scripts" / "render.py", (agora - 60, agora - 60))
        _os2.utime(a / "scripts", (agora - 3600, agora - 3600))
        _os2.utime(a, (agora - 3600, agora - 3600))
        b = root / "sem-ckpt-profundo"; (b / "scripts").mkdir(parents=True)
        (b / "scripts" / "render.py").write_text(_spawn)
        _os2.utime(b / "scripts" / "render.py", (agora - 60, agora - 60))
        _os2.utime(b / "scripts", (agora - 36000, agora - 36000))
        _os2.utime(b, (agora - 36000, agora - 36000))
        e = root / "grupo" / "sub" / "aninhada2"; e.mkdir(parents=True)
        (e / "checkpoint.json").write_text(
            '{"status":"running","front_id":"aninhada2"}')
        _os2.utime(e / "checkpoint.json", (agora - 60, agora - 60))
        _os2.utime(root / "grupo", (agora - 36000, agora - 36000))
        s = root / ".SLOT-EXCLUSIVO"; s.mkdir()
        _os2.utime(s, (agora - 36000, agora - 36000))
        v = root / "done-variante"; v.mkdir()
        (v / "checkpoint.json").write_text(
            '{"status":"running","front_id":"done-variante"}')
        (v / "front.json").write_text('{"front_id":"done-variante"}')
        (v / "done").write_text("{}")
        w = root / "identidade-alias"; w.mkdir()
        (w / "checkpoint.json").write_text(
            '{"status":"running","front_id":"identidade-alias"}')
        (w / "alvo.json").write_text('{"front_id":"identidade-alias"}')
        _os2.symlink("alvo.json", w / "front.json")
        doc = auditar(root, agora=agora)
        _ind = {x["frente"]: x["motivo"] for x in
                doc["indeterminadas_sem_checkpoint_mtime_2h"]}
        assert _ind.get("zumbi-profundo") == \
            "done_com_atividade_posterior", doc
        assert _ind.get("sem-ckpt-profundo") == "sem_checkpoint", doc
        assert _ind.get("grupo/sub/aninhada2") == \
            "checkpoint_aninhado_running", doc
        assert doc["store_variante_presente"] is True, doc
        assert doc["store_real_existe"] is False, doc
        _por = {x["frente"]: x for x in doc["vivas"]}
        assert _por["done-variante"]["done_presente"] is True, doc
        assert _por["identidade-alias"]["identidade_divergente"] is True
    cen.append({"cenario": "roster_profundo_variante_alias_2w",
                "decisao": "NO-GO", "motivos": ["indeterminada"],
                "faltantes": [], "desconhecidos": []})

    # 2x: sem-extensao/jsx/vue/svg/Pipfile/pck/doc profundo nao limpo
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        casos2x = {"sem-ext": ("render", "godot --headless --path .\n"),
                   "jsx": ("render.jsx",
                           "execSync('godot --headless')\n"),
                   "vue": ("render.vue",
                           "<script>execSync('godot --headless')"
                           "</script>\n"),
                   "svg": ("render.svg",
                           "<svg><script>execSync('godot --headless')"
                           "</script></svg>\n"),
                   "pipfile": ("Pipfile",
                               "[scripts]\nrender='godot --headless'\n"),
                   "doc-profundo": ("a/b/c/d/render.txt",
                                    "godot --headless\n")}
        for nome, (rel, txt) in casos2x.items():
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps({"front_id": nome}))
            _f = a / rel; _f.parent.mkdir(parents=True, exist_ok=True)
            _f.write_text(txt)
        a = root / "pck"; a.mkdir()
        (a / "checkpoint.json").write_text(
            '{"status": "running", "front_id": "pck"}')
        (a / "front.json").write_text('{"front_id": "pck"}')
        (a / "jogo.pck").write_bytes(b"\x00godot")
        doc = auditar(root, agora=1_800_000_000.0)
        _por = {v["frente"]: v for v in doc["vivas"]}
        assert all(_por[n]["capacidade_render"] == "provavel"
                   for n in casos2x), doc["vivas"]
        assert _por["pck"]["scan_incompleto"] is True, doc
    cen.append({"cenario": "scan_sem_extensao_web_pck_2x",
                "decisao": "NO-GO", "motivos": ["capacidade_provavel"],
                "faltantes": [], "desconhecidos": []})
    # 2x: ofuscado com/sem literal incompleto; spawn indireto forte
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        casos2x = {"multi": ("x.py", "from multiprocessing import "
                              "Process\n# godot\nProcess(target=m)"
                              ".start()\n"),
                   "fork": ("x.py", "import os\n# godot\nos.fork()\n"),
                   "runpy": ("x.py", "import runpy\n# godot\n"
                             "runpy.run_path('y')\n")}
        for nome, (rel, txt) in casos2x.items():
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps({"front_id": nome}))
            (a / rel).write_text(txt)
        for nome, txt in (("ofusc-zlib",
                           "import zlib\nexec(zlib.decompress(b'x'))\n"),
                          ("ofusc-godot",
                           "import base64\nexec(base64.b64decode('eA=='))"
                           " # godot\n")):
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps({"front_id": nome}))
            (a / "x.py").write_text(txt)
        doc = auditar(root, agora=1_800_000_000.0)
        _por = {v["frente"]: v for v in doc["vivas"]}
        assert all(_por[n]["capacidade_render"] == "provavel"
                   for n in casos2x), doc["vivas"]
        assert all(_por[n]["scan_incompleto"] is True
                   for n in ("ofusc-zlib", "ofusc-godot")), doc
    cen.append({"cenario": "scan_ofuscado_spawn_indireto_2x",
                "decisao": "NO-GO", "motivos": ["capacidade_provavel"],
                "faltantes": [], "desconhecidos": []})
    # 2x: snapshot sem vivas nao crasha; sem campos/fechamento deriva
    _sem_vivas = _snap_completo({"vivas": [{"frente": "x"}]})
    del _sem_vivas["vivas"]
    assert comparar_snapshot(_sem_vivas, _copy.deepcopy(_sem_vivas)
                             )["deriva"] is True
    for _campo in ("store_variante_presente",
                   "godot_processos_contagem_proc", "leitura"):
        _s = _snap_completo({"vivas": [{"frente": "x"}]})
        del _s[_campo]
        assert comparar_snapshot(_s, _copy.deepcopy(_s))["deriva"] \
            is True, _campo
    for _campo in ("tipo_brief", "resposta_esperada",
                   "evidencia_fraca_total", "scan_entradas_examinadas"):
        _s = _snap_completo({"vivas": [{"frente": "x"}]})
        del _s["vivas"][0][_campo]
        assert comparar_snapshot(_s, _copy.deepcopy(_s))["deriva"] \
            is True, _campo
    _s = _snap_completo({"vivas": [{"frente": "x"}]})
    _s["vivas"][0]["identidade"] = {}
    assert comparar_snapshot(_s, _copy.deepcopy(_s))["deriva"] is True
    _s = _snap_completo({"vivas": [{"frente": "x"}]})
    _s["vivas"][0]["front_id_canonico"] = None
    assert comparar_snapshot(_s, _copy.deepcopy(_s))["deriva"] is True
    cen.append({"cenario": "comparar_sem_vivas_fechamento_2x",
                "decisao": "NO-GO", "motivos": ["deriva_snapshot"],
                "faltantes": [], "desconhecidos": []})
    # 2x: nivel3/aninhado3/DONE done.md/store .lock/canonico None
    with tempfile.TemporaryDirectory() as td:
        root = Path(td); agora = 1_800_000_000.0
        a = root / "zumbi3"; (a / "a" / "b").mkdir(parents=True)
        (a / "checkpoint.json").write_text(
            '{"status":"done","front_id":"zumbi3"}')
        (a / "a" / "b" / "x.py").write_text(_spawn)
        for _d in (a, a / "a", a / "a" / "b", a / "checkpoint.json"):
            _os2.utime(_d, (agora - 36000, agora - 36000))
        _os2.utime(a / "a" / "b" / "x.py", (agora - 60, agora - 60))
        b = root / "sem-ckpt3"; (b / "a" / "b").mkdir(parents=True)
        (b / "a" / "b" / "x.py").write_text(_spawn)
        for _d in (b, b / "a", b / "a" / "b"):
            _os2.utime(_d, (agora - 36000, agora - 36000))
        _os2.utime(b / "a" / "b" / "x.py", (agora - 60, agora - 60))
        e = root / "grupo" / "a" / "b" / "aninhada3"
        e.mkdir(parents=True)
        (e / "checkpoint.json").write_text(
            '{"status":"running","front_id":"aninhada3"}')
        _os2.utime(e / "checkpoint.json", (agora - 60, agora - 60))
        _os2.utime(root / "grupo", (agora - 36000, agora - 36000))
        (root / ".slot-exclusivo.lock").write_text("x")
        v = root / "done-md"; v.mkdir()
        (v / "checkpoint.json").write_text(
            '{"status":"running","front_id":"done-md"}')
        (v / "front.json").write_text('{"front_id":"done-md"}')
        (v / "done.md").write_text("ok\n")
        w = root / "Canonico-None"; w.mkdir()
        (w / "checkpoint.json").write_text(
            '{"status":"running","front_id":"Canonico-None"}')
        (w / "front.json").write_text('{"front_id":"Canonico-None"}')
        (w / "BRIEF.json").write_text(
            '{"nome":"Canonico-None","tipo":"infra"}')
        doc = auditar(root, agora=agora)
        _ind = {x["frente"]: x["motivo"] for x in
                doc["indeterminadas_sem_checkpoint_mtime_2h"]}
        assert _ind.get("zumbi3") == "done_com_atividade_posterior", doc
        assert _ind.get("sem-ckpt3") == "sem_checkpoint", doc
        assert _ind.get("grupo/a/b/aninhada3") == \
            "checkpoint_aninhado_running", doc
        assert doc["store_variante_presente"] is True, doc
        _por = {x["frente"]: x for x in doc["vivas"]}
        assert _por["done-md"]["done_presente"] is True, doc
        assert _por["Canonico-None"]["front_id_canonico"] is None
        assert _por["Canonico-None"]["identidade_divergente"] is True
    cen.append({"cenario": "roster_nivel3_variante_canonico_2x",
                "decisao": "NO-GO", "motivos": ["indeterminada"],
                "faltantes": [], "desconhecidos": []})
    # 2y: peek textual/grande, wrapper/dinamico/decode/concat
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        casos2y = {"log": ("render.log", "godot --headless\n"),
                   "csv": ("render.csv", "godot --headless\n"),
                   "wrapper": ("r.sh", "timeout 60 godot --path .\n"),
                   "godot4": ("r.sh", "godot4 --path .\n"),
                   "dyn": ("r.py", "m=__import__('subprocess')\n"
                           "m.run(['godot'])\n"),
                   "concat": ("r.py", "import os\n"
                              "os.system('go'+'dot --headless')\n")}
        for nome, (rel, txt) in casos2y.items():
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps(
                {"front_id": nome}))
            (a / rel).write_text(txt)
        for nome, rel, txt in (
                ("grande", "render", None),
                ("spawn-decode", "r.py",
                 "import os,base64\n"
                 "os.system(base64.b64decode('Z29kb3Q=').decode())\n")):
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps(
                {"front_id": nome}))
            if txt is None:
                (a / rel).write_bytes(b"godot --headless\n"
                                      + b"#" * 300010)
            else:
                (a / rel).write_text(txt)
        doc = auditar(root, agora=1_800_000_000.0)
        _por = {v["frente"]: v for v in doc["vivas"]}
        assert all(_por[n]["capacidade_render"] == "provavel"
                   for n in casos2y), doc["vivas"]
        assert all(_por[n]["scan_incompleto"] is True
                   for n in ("grande", "spawn-decode")), doc["vivas"]
    cen.append({"cenario": "scan_peek_wrapper_dinamico_2y",
                "decisao": "NO-GO", "motivos": ["capacidade"],
                "faltantes": [], "desconhecidos": []})
    # 2y: snapshot fechamento capacidade/adocao/canonico/itens
    import copy as _cp2y
    def _mut2y(fn):
        _s = _snap_completo({"vivas": [{"frente": "x"}]})
        fn(_s)
        assert comparar_snapshot(
            _s, _cp2y.deepcopy(_s))["deriva"] is True, _s
    _mut2y(lambda s: (s["vivas"][0].update(
        front_id_canonico="inventado", identidade_divergente=True),
        s.update(identidades_divergentes=[{"frente": "x"}],
                 identidades_divergentes_total=1)))
    _mut2y(lambda s: (s["vivas"][0].update(
        capacidade_render="provavel"),
        s.update(capacidade_resumo={"provavel": 1})))
    _mut2y(lambda s: s["vivas"][0].update(
        evidencia_forte=["r.py"], evidencia_forte_total=1))
    _mut2y(lambda s: (s["vivas"][0].update(
        adocao="gate_2g_evidencia"),
        s.update(adocao_resumo={"gate_2g_evidencia": 1},
                 adocao_gate_2g_evidencia="1/1")))
    _mut2y(lambda s: s["vivas"][0].update(
        gate_hits=["nota.md"], gate_hits_total=1))
    _mut2y(lambda s: s["vivas"][0].update(
        resposta_esperada="ack-gate 2g <sha> ou sem-render "
                          "(compromisso)"))
    _mut2y(lambda s: s.update(
        indeterminadas_sem_checkpoint_mtime_2h=[
            {"frente": "y", "motivo": "inventado",
             "idade_mtime_h": -5, "status_declarado": []}],
        indeterminadas_total=1))
    _mut2y(lambda s: s["vivas"][0].update(
        evidencia_forte=["r.py", "r.py"], evidencia_forte_total=2))
    _mut2y(lambda s: s.update(snapshot_utc=123))
    cen.append({"cenario": "comparar_fechamento_capacidade_2y",
                "decisao": "NO-GO", "motivos": ["deriva_snapshot"],
                "faltantes": [], "desconhecidos": []})
    # 2y: nivel4/aninhado4/store sufixo/identidade .bak
    with tempfile.TemporaryDirectory() as td:
        root = Path(td); agora = 1_800_000_000.0
        a = root / "zumbi4"; (a / "a" / "b" / "c").mkdir(parents=True)
        (a / "checkpoint.json").write_text(
            '{"status":"done","front_id":"zumbi4"}')
        (a / "a" / "b" / "c" / "x.py").write_text(_spawn)
        for _d in (a, a / "a", a / "a" / "b", a / "a" / "b" / "c",
                   a / "checkpoint.json"):
            _os2.utime(_d, (agora - 36000, agora - 36000))
        _os2.utime(a / "a" / "b" / "c" / "x.py",
                   (agora - 60, agora - 60))
        e = root / "grupo" / "a" / "b" / "c" / "aninhada4"
        e.mkdir(parents=True)
        (e / "checkpoint.json").write_text(
            '{"status":"running","front_id":"aninhada4"}')
        _os2.utime(e / "checkpoint.json", (agora - 60, agora - 60))
        _os2.utime(root / "grupo", (agora - 36000, agora - 36000))
        (root / ".slot-exclusivo.old").mkdir()
        (root / ".slot-exclusivo.lock.json").write_text("x")
        v = root / "viva-bak"; v.mkdir()
        (v / "checkpoint.json").write_text(
            '{"status":"running","front_id":"viva-bak"}')
        (v / "front.json").write_text('{"front_id":"viva-bak"}')
        (v / "front.json.bak").write_text('{"front_id":"outra"}')
        doc = auditar(root, agora=agora)
        _ind = {x["frente"]: x["motivo"] for x in
                doc["indeterminadas_sem_checkpoint_mtime_2h"]}
        assert _ind.get("zumbi4") == "done_com_atividade_posterior", doc
        assert _ind.get("grupo/a/b/c/aninhada4") == \
            "checkpoint_aninhado_running", doc
        assert doc["store_variante_presente"] is True, doc
        assert ".slot-exclusivo.old" not in _ind, doc
        _por = {x["frente"]: x for x in doc["vivas"]}
        assert _por["viva-bak"]["identidade_divergente"] is True, doc
    cen.append({"cenario": "roster_nivel4_store_bak_2y",
                "decisao": "NO-GO", "motivos": ["indeterminada"],
                "faltantes": [], "desconhecidos": []})
    # 2y: store sufixo qualquer + checkpoint.json.bak divergente
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        (root / "slot-exclusivo-foo").mkdir()
        v = root / "viva-ckbak"; v.mkdir()
        (v / "checkpoint.json").write_text(
            '{"status":"running","front_id":"viva-ckbak"}')
        (v / "front.json").write_text('{"front_id":"viva-ckbak"}')
        (v / "checkpoint.json.bak").write_text(
            '{"status":"running","front_id":"outra"}')
        doc = auditar(root, agora=1_800_000_000.0)
        assert doc["store_variante_presente"] is True, doc
        assert doc["total_dirs"] == 1, doc
        assert doc["vivas"][0]["identidade_divergente"] is True, doc
    cen.append({"cenario": "store_sufixo_qualquer_ckbak_2y",
                "decisao": "NO-GO", "motivos": ["identidade"],
                "faltantes": [], "desconhecidos": []})
    # 2z: wrapper/keyword restante + binario/launcher + textura
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        casos2z = {"env-puro": "env godot --path .\n",
                   "command": "command godot --path .\n",
                   "exec": "exec godot --path .\n",
                   "taskset": "taskset -c 0 godot --path .\n",
                   "flock": "flock /tmp/l godot --path .\n",
                   "subshell": "(godot --path .)\n",
                   "if": "if godot --path .; then echo ok; fi\n",
                   "consulta": "command -v godot\n"}
        for nome, txt in casos2z.items():
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps(
                {"front_id": nome}))
            (a / "run.sh").write_text(txt)
        b = root / "bin-novos"; b.mkdir()
        (b / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": "bin-novos"}))
        (b / "front.json").write_text(json.dumps(
            {"front_id": "bin-novos"}))
        for rel in ("a.scr", "b.lnk", "c.zipx", "d.svgz"):
            (b / rel).write_text("x")
        (b / "tex.exr").write_bytes(b"x" * 400000)
        doc = auditar(root, agora=1_800_000_000.0)
        _por = {x["frente"]: x for x in doc["vivas"]}
        assert all(_por[n]["capacidade_render"] == "provavel"
                   for n in casos2z if n != "consulta"), doc
        assert _por["consulta"]["capacidade_render"] == "possivel", doc
        assert _por["bin-novos"]["scan_incompleto"] is True, doc
        assert not any("tex.exr" in x for x in
                       _por["bin-novos"]["scan_nao_examinados"]), doc
    cen.append({"cenario": "wrapper_keyword_binario_textura_2z",
                "decisao": "NO-GO", "motivos": ["capacidade"],
                "faltantes": [], "desconhecidos": []})
    # 2z: snapshot schema fechado/leitura/utc/tetos/motivo-status
    import copy as _cp2z
    _s2z = _snap_completo({"vivas": [{"frente": "x",
                                      "status": "running"}]})
    assert comparar_snapshot(_s2z, _cp2z.deepcopy(_s2z))["deriva"] \
        is False
    for _fn2z in (
            lambda s: s.update(leitura="GO cordao liga"),
            lambda s: s.update(cordao_ligado=True),
            lambda s: s["vivas"][0].update(ack="ok"),
            lambda s: s.update(snapshot_utc="ontem"),
            lambda s: s.update(scratch=""),
            lambda s: s["vivas"][0].update(tipo_brief="x" * 5000),
            lambda s: (s["vivas"][0].update(scan_truncado=True),
                       s.update(vivas_scan_truncado_total=1)),
            lambda s: s["vivas"][0].update(
                evidencia_forte_total=999,
                evidencia_forte=["a", "b", "c", "d", "e"],
                scan_entradas_examinadas=3),
            lambda s: s["vivas"][0].update(
                evidencia_forte_total=2,
                evidencia_forte=["z.py", "a.py"]),
            lambda s: s.update(
                indeterminadas_sem_checkpoint_mtime_2h=[{
                    "frente": "x-sem-ck", "idade_mtime_h": 0.5,
                    "motivo": "sem_checkpoint",
                    "status_declarado": "running"}],
                indeterminadas_total=1)):
        _m2z = _cp2z.deepcopy(_s2z); _fn2z(_m2z)
        assert comparar_snapshot(_m2z, _cp2z.deepcopy(_m2z))["deriva"] \
            is True, _m2z
    cen.append({"cenario": "snapshot_schema_fechado_leitura_2z",
                "decisao": "NO-GO", "motivos": ["snapshot"],
                "faltantes": [], "desconhecidos": []})
    # 2z: nivel5 atividade/zumbi/aninhado
    with tempfile.TemporaryDirectory() as td:
        import os as _os2z
        root = Path(td); agora = 1_800_000_000.0
        a = root / "zumbi5"; (a / "a/b/c/d").mkdir(parents=True)
        (a / "checkpoint.json").write_text(
            '{"status":"done","front_id":"zumbi5"}')
        (a / "a/b/c/d/x.py").write_text(_spawn)
        for _d in (a, a / "a", a / "a/b", a / "a/b/c", a / "a/b/c/d",
                   a / "checkpoint.json"):
            _os2z.utime(_d, (agora - 36000,) * 2)
        _os2z.utime(a / "a/b/c/d/x.py", (agora - 60,) * 2)
        e = root / "grupo/a/b/c/d/aninhada5"; e.mkdir(parents=True)
        (e / "checkpoint.json").write_text(
            '{"status":"running","front_id":"aninhada5"}')
        _os2z.utime(e / "checkpoint.json", (agora - 60,) * 2)
        for _d in (root / "grupo", root / "grupo/a", root / "grupo/a/b",
                   root / "grupo/a/b/c", root / "grupo/a/b/c/d", e):
            _os2z.utime(_d, (agora - 36000,) * 2)
        doc = auditar(root, agora=agora)
        _ind = {x["frente"]: x["motivo"] for x in
                doc["indeterminadas_sem_checkpoint_mtime_2h"]}
        assert _ind.get("zumbi5") == \
            "done_com_atividade_posterior", doc
        assert _ind.get("grupo/a/b/c/d/aninhada5") == \
            "checkpoint_aninhado_running", doc
    cen.append({"cenario": "roster_nivel5_2z",
                "decisao": "NO-GO", "motivos": ["indeterminada"],
                "faltantes": [], "desconhecidos": []})
    # 2z: identidade tilde/numerico + DONE variante + store sem sep
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        (root / "slotexclusivo").mkdir()
        (root / "slot.exclusivo").mkdir()
        v = root / "viva-tilde"; v.mkdir()
        (v / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": "viva-tilde"}))
        (v / "front.json").write_text(json.dumps(
            {"front_id": "viva-tilde"}))
        (v / "front.json~").write_text('{"front_id":"outra"}')
        (v / ".front.json.bak").write_text('{"front_id":"outra"}')
        (v / "done-2026").write_text("x")
        doc = auditar(root, agora=1_800_000_000.0)
        assert doc["store_variante_presente"] is True, doc
        assert doc["total_dirs"] == 1, doc
        assert doc["vivas"][0]["identidade_divergente"] is True, doc
        assert doc["vivas"][0]["done_presente"] is True, doc
    cen.append({"cenario": "identidade_tilde_done_store_2z",
                "decisao": "NO-GO", "motivos": ["identidade"],
                "faltantes": [], "desconhecidos": []})

    # 2aa: operador/atribuicao/eval/wrapper + binario pequeno/midia
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        casos2aa = {"op-e": "make && godot --path .\n",
                    "op-pipe": "echo x | godot --path .\n",
                    "atribuicao": "DISPLAY=:0 godot --path .\n",
                    "eval": "eval godot --path .\n",
                    "unshare": "unshare -r godot --path .\n",
                    "bwrap": "bwrap --ro-bind / / godot --path .\n",
                    "flatpak": "flatpak run org.godotengine.Godot\n",
                    "subst": "x=$(godot --path .)\n",
                    "consulta": "echo ok; command -v godot\n",
                    "mencao": "echo godot\n"}
        for nome, txt in casos2aa.items():
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps(
                {"front_id": nome}))
            (a / "run.sh").write_text(txt)
        b = root / "bin-pequeno"; b.mkdir()
        (b / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": "bin-pequeno"}))
        (b / "front.json").write_text(json.dumps(
            {"front_id": "bin-pequeno"}))
        for rel in ("a.msix", "b.war", "c.pak"):
            (b / rel).write_bytes(b"\x00\x01")
        (b / "midia.opus").write_bytes(b"x" * 400000)
        doc = auditar(root, agora=1_800_000_000.0)
        _por = {x["frente"]: x for x in doc["vivas"]}
        assert all(_por[n]["capacidade_render"] == "provavel"
                   for n in casos2aa
                   if n not in ("consulta", "mencao")), doc
        assert _por["consulta"]["capacidade_render"] == "possivel", doc
        assert _por["mencao"]["capacidade_render"] == "possivel", doc
        assert _por["bin-pequeno"]["scan_incompleto"] is True, doc
        assert not any("midia.opus" in x for x in
                       _por["bin-pequeno"]["scan_nao_examinados"]), doc
    cen.append({"cenario": "operador_wrapper_binario_midia_2aa",
                "decisao": "NO-GO", "motivos": ["capacidade"],
                "faltantes": [], "desconhecidos": []})
    # 2aa: snapshot naoex/copia/identidade-extra/utc/scratch/ordem
    import copy as _cp2aa
    _s2aa = _snap_completo({"vivas": [{"frente": "x",
                                       "status": "running"}]})
    assert comparar_snapshot(_s2aa, _cp2aa.deepcopy(_s2aa))["deriva"] \
        is False
    for _fn2aa in (
            lambda s: s["vivas"][0].update(
                scan_nao_examinados_total=9999, scan_incompleto=True,
                scan_nao_examinados=["a", "b", "c", "d", "e"]),
            lambda s: (s["vivas"][0].update(
                adocao="gate_copia_divergente"),
                s.update(adocao_resumo={"gate_copia_divergente": 1})),
            lambda s: s["vivas"][0]["identidade"].update(
                cordao_ligado=True),
            lambda s: s.update(
                snapshot_utc="9999-01-01T00:00:00+00:00"),
            lambda s: s.update(scratch="scratch"),
            lambda s: s.update(deriva_vs_x="A" * 100000),
            lambda s: s.update(
                indeterminadas_sem_checkpoint_mtime_2h=[
                    {"frente": "z", "idade_mtime_h": 0.5,
                     "motivo": "sem_checkpoint",
                     "status_declarado": None},
                    {"frente": "a", "idade_mtime_h": 0.5,
                     "motivo": "sem_checkpoint",
                     "status_declarado": None}],
                indeterminadas_total=2)):
        _m2aa = _cp2aa.deepcopy(_s2aa); _fn2aa(_m2aa)
        assert comparar_snapshot(_m2aa, _cp2aa.deepcopy(_m2aa))["deriva"] \
            is True, _m2aa
    cen.append({"cenario": "snapshot_fechamento_2aa",
                "decisao": "NO-GO", "motivos": ["snapshot"],
                "faltantes": [], "desconhecidos": []})
    # 2aa: nivel6 atividade/zumbi/aninhado
    with tempfile.TemporaryDirectory() as td:
        import os as _os2aa
        root = Path(td); agora = 1_800_000_000.0
        a = root / "zumbi6"; (a / "a/b/c/d/e").mkdir(parents=True)
        (a / "checkpoint.json").write_text(
            '{"status":"done","front_id":"zumbi6"}')
        (a / "a/b/c/d/e/x.py").write_text(_spawn)
        for _d in (a, a / "a", a / "a/b", a / "a/b/c", a / "a/b/c/d",
                   a / "a/b/c/d/e", a / "checkpoint.json"):
            _os2aa.utime(_d, (agora - 36000,) * 2)
        _os2aa.utime(a / "a/b/c/d/e/x.py", (agora - 60,) * 2)
        e = root / "grupo/a/b/c/d/e/aninhada6"; e.mkdir(parents=True)
        (e / "checkpoint.json").write_text(
            '{"status":"running","front_id":"aninhada6"}')
        _os2aa.utime(e / "checkpoint.json", (agora - 60,) * 2)
        for _d in (root / "grupo", root / "grupo/a", root / "grupo/a/b",
                   root / "grupo/a/b/c", root / "grupo/a/b/c/d",
                   root / "grupo/a/b/c/d/e", e):
            _os2aa.utime(_d, (agora - 36000,) * 2)
        doc = auditar(root, agora=agora)
        _ind = {x["frente"]: x["motivo"] for x in
                doc["indeterminadas_sem_checkpoint_mtime_2h"]}
        assert _ind.get("zumbi6") == \
            "done_com_atividade_posterior", doc
        assert _ind.get("grupo/a/b/c/d/e/aninhada6") == \
            "checkpoint_aninhado_running", doc
    cen.append({"cenario": "roster_nivel6_2aa",
                "decisao": "NO-GO", "motivos": ["indeterminada"],
                "faltantes": [], "desconhecidos": []})
    # 2aa: identidade prefixo/hifen + DONE donee + store variantes
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        for _store in ("slot-exclusivos", "exclusivo-slot", ".slot"):
            (root / _store).mkdir()
        v = root / "viva-prefixo"; v.mkdir()
        (v / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": "viva-prefixo"}))
        (v / "front.json").write_text(json.dumps(
            {"front_id": "viva-prefixo"}))
        (v / "xfront.json").write_text('{"front_id":"outra"}')
        (v / "front-json").write_text('{"front_id":"outra"}')
        (v / "donee").write_text("x")
        doc = auditar(root, agora=1_800_000_000.0)
        assert doc["store_variante_presente"] is True, doc
        assert doc["total_dirs"] == 1, doc
        assert doc["vivas"][0]["identidade_divergente"] is True, doc
        assert doc["vivas"][0]["done_presente"] is True, doc
    cen.append({"cenario": "identidade_prefixo_done_store_2aa",
                "decisao": "NO-GO", "motivos": ["identidade"],
                "faltantes": [], "desconhecidos": []})
    # 2ab: cadeia4/atribuicao-aspas/wrapper---/launcher + bin/midia
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        casos2ab = {"cadeia4": "timeout 5 env X=1 nice stdbuf -oL godot\n",
                    "atrib-aspas": 'A="x y" godot\n',
                    "timeout-dd": "timeout 5 -- godot\n",
                    "command-dd": "command -- godot\n",
                    "parallel": "parallel godot ::: a b\n",
                    "podman": "podman run img godot\n",
                    "nix": "nix run nixpkgs#godot\n",
                    "uv": "uv run godot\n",
                    "consulta": "echo ok; command -v godot\n",
                    "mencao": "echo godot\n"}
        for nome, txt in casos2ab.items():
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps(
                {"front_id": nome}))
            (a / "run.sh").write_text(txt)
        b = root / "bin-pequeno2"; b.mkdir()
        (b / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": "bin-pequeno2"}))
        (b / "front.json").write_text(json.dumps(
            {"front_id": "bin-pequeno2"}))
        for rel in ("a.vhd", "b.qcow2", "c.rom"):
            (b / rel).write_bytes(b"\x00\x01")
        (b / "midia.mpg").write_bytes(b"x" * 400000)
        doc = auditar(root, agora=1_800_000_000.0)
        _por = {x["frente"]: x for x in doc["vivas"]}
        assert all(_por[n]["capacidade_render"] == "provavel"
                   for n in casos2ab
                   if n not in ("consulta", "mencao")), doc
        assert _por["consulta"]["capacidade_render"] == "possivel", doc
        assert _por["mencao"]["capacidade_render"] == "possivel", doc
        assert _por["bin-pequeno2"]["scan_incompleto"] is True, doc
        assert not any("midia.mpg" in x for x in
                       _por["bin-pequeno2"]["scan_nao_examinados"]), doc
    cen.append({"cenario": "cadeia_launcher_binario_midia_2ab",
                "decisao": "NO-GO", "motivos": ["capacidade"],
                "faltantes": [], "desconhecidos": []})
    # 2ab: snapshot vivas ordem/exemplo/scratch/chave/frente/tetos
    import copy as _cp2ab
    _s2ab = _snap_completo({"vivas": [{"frente": "a", "status": "running"},
                                      {"frente": "x",
                                       "status": "running"}]})
    assert comparar_snapshot(_s2ab, _cp2ab.deepcopy(_s2ab))["deriva"] \
        is False
    for _fn2ab in (
            lambda s: s["vivas"].reverse(),
            lambda s: s["vivas"][0].update(
                evidencia_forte=["/etc/passwd"],
                evidencia_forte_total=1),
            lambda s: s["vivas"][0].update(
                evidencia_forte=["../fora.py"],
                evidencia_forte_total=1),
            lambda s: s.update(scratch="/home/../etc"),
            lambda s: s.update({"deriva_vs_" + "x" * 5000:
                                {"deriva": False}}),
            lambda s: s.update(
                indeterminadas_sem_checkpoint_mtime_2h=[
                    {"frente": "", "idade_mtime_h": 0.5,
                     "motivo": "sem_checkpoint",
                     "status_declarado": None}],
                indeterminadas_total=1),
            lambda s: s.update(godot_processos_contagem_proc=10 ** 9),
            lambda s: (s.update(total_dirs=10 ** 9),
                       s.update(status_checkpoint={
                           "running": 2, "done": 10 ** 9 - 2}))):
        _m2ab = _cp2ab.deepcopy(_s2ab); _fn2ab(_m2ab)
        assert comparar_snapshot(_m2ab, _cp2ab.deepcopy(_m2ab))["deriva"] \
            is True, _m2ab
    cen.append({"cenario": "snapshot_fechamento_2ab",
                "decisao": "NO-GO", "motivos": ["snapshot"],
                "faltantes": [], "desconhecidos": []})
    # 2ab: nivel7 atividade/zumbi/aninhado
    with tempfile.TemporaryDirectory() as td:
        import os as _os2ab
        root = Path(td); agora = 1_800_000_000.0
        a = root / "zumbi7"; (a / "a/b/c/d/e/f").mkdir(parents=True)
        (a / "checkpoint.json").write_text(
            '{"status":"done","front_id":"zumbi7"}')
        (a / "a/b/c/d/e/f/x.py").write_text(_spawn)
        for _d in (a, a / "a", a / "a/b", a / "a/b/c", a / "a/b/c/d",
                   a / "a/b/c/d/e", a / "a/b/c/d/e/f",
                   a / "checkpoint.json"):
            _os2ab.utime(_d, (agora - 36000,) * 2)
        _os2ab.utime(a / "a/b/c/d/e/f/x.py", (agora - 60,) * 2)
        e = root / "grupo/a/b/c/d/e/f/aninhada7"
        e.mkdir(parents=True)
        (e / "checkpoint.json").write_text(
            '{"status":"running","front_id":"aninhada7"}')
        _os2ab.utime(e / "checkpoint.json", (agora - 60,) * 2)
        for _d in (root / "grupo", root / "grupo/a", root / "grupo/a/b",
                   root / "grupo/a/b/c", root / "grupo/a/b/c/d",
                   root / "grupo/a/b/c/d/e", root / "grupo/a/b/c/d/e/f",
                   e):
            _os2ab.utime(_d, (agora - 36000,) * 2)
        doc = auditar(root, agora=agora)
        _ind = {x["frente"]: x["motivo"] for x in
                doc["indeterminadas_sem_checkpoint_mtime_2h"]}
        assert _ind.get("zumbi7") == \
            "done_com_atividade_posterior", doc
        assert _ind.get("grupo/a/b/c/d/e/f/aninhada7") == \
            "checkpoint_aninhado_running", doc
    cen.append({"cenario": "roster_nivel7_2ab",
                "decisao": "NO-GO", "motivos": ["indeterminada"],
                "faltantes": [], "desconhecidos": []})
    # 2ab: identidade truncada + DONE xdone + store variantes
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        for _store in ("slots", "exclusivos-slot", "slot-exclusiva",
                       "slot - exclusivo"):
            (root / _store).mkdir()
        v = root / "viva-truncada"; v.mkdir()
        (v / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": "viva-truncada"}))
        (v / "front.json").write_text(json.dumps(
            {"front_id": "viva-truncada"}))
        (v / "front.js").write_text('{"front_id":"outra"}')
        (v / "xdone").write_text("x")
        doc = auditar(root, agora=1_800_000_000.0)
        assert doc["store_variante_presente"] is True, doc
        assert doc["total_dirs"] == 1, doc
        assert doc["vivas"][0]["identidade_divergente"] is True, doc
        assert doc["vivas"][0]["done_presente"] is True, doc
    cen.append({"cenario": "identidade_truncada_done_store_2ab",
                "decisao": "NO-GO", "motivos": ["identidade"],
                "faltantes": [], "desconhecidos": []})
    # 2ac: cadeia5/find-exec/launcher restante + bin/midia-legenda
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        casos2ac = {"cadeia5": "timeout 5 env X=1 nice stdbuf -oL "
                               "nohup godot\n",
                    "find-exec": "find . -name '*.tscn' -exec godot {} +\n",
                    "fd-x": "fd -e tscn -x godot\n",
                    "bubblewrap": "bubblewrap --bind / / godot\n",
                    "runuser": "runuser -u lucas -- godot\n",
                    "doas": "doas godot\n",
                    "ssh": "ssh localhost godot\n",
                    "docker-exec": "docker exec cont godot\n",
                    "kubectl-exec": "kubectl exec pod -- godot\n",
                    "time-v": "time -v godot\n",
                    "nice-adj": "nice --adjustment=5 godot\n",
                    "atrib-escapado": "A=x\\ y godot\n",
                    "redirect-aspas": '> "log file" godot\n',
                    "consulta": "echo ok; command -v godot\n",
                    "mencao": "echo godot\n"}
        for nome, txt in casos2ac.items():
            a = root / nome; a.mkdir()
            (a / "checkpoint.json").write_text(json.dumps(
                {"status": "running", "front_id": nome}))
            (a / "front.json").write_text(json.dumps(
                {"front_id": nome}))
            (a / "run.sh").write_text(txt)
        b = root / "bin-pequeno3"; b.mkdir()
        (b / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": "bin-pequeno3"}))
        (b / "front.json").write_text(json.dumps(
            {"front_id": "bin-pequeno3"}))
        for rel in ("a.vdi", "b.epub", "c.uf2"):
            (b / rel).write_bytes(b"\x00\x01")
        (b / "legenda.srt").write_bytes(b"x" * 400000)
        doc = auditar(root, agora=1_800_000_000.0)
        _por = {x["frente"]: x for x in doc["vivas"]}
        assert all(_por[n]["capacidade_render"] == "provavel"
                   for n in casos2ac
                   if n not in ("consulta", "mencao")), doc
        assert _por["consulta"]["capacidade_render"] == "possivel", doc
        assert _por["mencao"]["capacidade_render"] == "possivel", doc
        assert _por["bin-pequeno3"]["scan_incompleto"] is True, doc
        assert not any("legenda.srt" in x for x in
                       _por["bin-pequeno3"]["scan_nao_examinados"]), doc
    cen.append({"cenario": "cadeia_launcher_binario_midia_2ac",
                "decisao": "NO-GO", "motivos": ["capacidade"],
                "faltantes": [], "desconhecidos": []})
    # 2ac: snapshot frente/exemplo/scratch/utc/cronologia/totais/chave
    import copy as _cp2ac
    _s2ac = _snap_completo({"vivas": [{"frente": "a", "status": "running"},
                                      {"frente": "x",
                                       "status": "running"}]})
    assert comparar_snapshot(_s2ac, _cp2ac.deepcopy(_s2ac))["deriva"] \
        is False
    for _fn2ac in (
            lambda s: s.update(scratch="//home/scratch"),
            lambda s: s.update(scratch="/home/scratch/"),
            lambda s: s.update(
                snapshot_utc="2026-12-14T00:00:00-03:00"),
            lambda s: s.update({"deriva_vs_": {"deriva": False}}),
            lambda s: s.update({"deriva_vs_x": {"k" * 5000: 1}}),
            lambda s: s["vivas"][0].update(
                evidencia_forte=["./x.py"], evidencia_forte_total=1),
            lambda s: s["vivas"][0].update(
                evidencia_forte=[""], evidencia_forte_total=1),
            lambda s: s.update(
                indeterminadas_total=10 ** 9,
                indeterminadas_sem_checkpoint_mtime_2h=[
                    {"frente": f"indet{i:02d}", "idade_mtime_h": 0.5,
                     "motivo": "sem_checkpoint",
                     "status_declarado": None} for i in range(40)]),
            lambda s: s.update(
                indeterminadas_sem_checkpoint_mtime_2h=[
                    {"frente": "../fora", "idade_mtime_h": 0.5,
                     "motivo": "sem_checkpoint",
                     "status_declarado": None}],
                indeterminadas_total=1)):
        _m2ac = _cp2ac.deepcopy(_s2ac); _fn2ac(_m2ac)
        assert comparar_snapshot(_m2ac, _cp2ac.deepcopy(_m2ac))["deriva"] \
            is True, _m2ac
    _velho2ac = _cp2ac.deepcopy(_s2ac)
    _velho2ac["snapshot_utc"] = "2026-12-13T00:00:00+00:00"
    assert comparar_snapshot(_s2ac, _velho2ac)["deriva"] is True
    cen.append({"cenario": "snapshot_fechamento_2ac",
                "decisao": "NO-GO", "motivos": ["snapshot"],
                "faltantes": [], "desconhecidos": []})
    # 2ac: nivel8 atividade/zumbi/aninhado
    with tempfile.TemporaryDirectory() as td:
        import os as _os2ac
        root = Path(td); agora = 1_800_000_000.0
        a = root / "zumbi8"; (a / "a/b/c/d/e/f/g").mkdir(parents=True)
        (a / "checkpoint.json").write_text(
            '{"status":"done","front_id":"zumbi8"}')
        (a / "a/b/c/d/e/f/g/x.py").write_text(_spawn)
        for _d in (a, a / "a", a / "a/b", a / "a/b/c", a / "a/b/c/d",
                   a / "a/b/c/d/e", a / "a/b/c/d/e/f",
                   a / "a/b/c/d/e/f/g", a / "checkpoint.json"):
            _os2ac.utime(_d, (agora - 36000,) * 2)
        _os2ac.utime(a / "a/b/c/d/e/f/g/x.py", (agora - 60,) * 2)
        e = root / "grupo/a/b/c/d/e/f/g/aninhada8"
        e.mkdir(parents=True)
        (e / "checkpoint.json").write_text(
            '{"status":"running","front_id":"aninhada8"}')
        _os2ac.utime(e / "checkpoint.json", (agora - 60,) * 2)
        for _d in (root / "grupo", root / "grupo/a", root / "grupo/a/b",
                   root / "grupo/a/b/c", root / "grupo/a/b/c/d",
                   root / "grupo/a/b/c/d/e", root / "grupo/a/b/c/d/e/f",
                   root / "grupo/a/b/c/d/e/f/g", e):
            _os2ac.utime(_d, (agora - 36000,) * 2)
        doc = auditar(root, agora=agora)
        _ind = {x["frente"]: x["motivo"] for x in
                doc["indeterminadas_sem_checkpoint_mtime_2h"]}
        assert _ind.get("zumbi8") == \
            "done_com_atividade_posterior", doc
        assert _ind.get("grupo/a/b/c/d/e/f/g/aninhada8") == \
            "checkpoint_aninhado_running", doc
    cen.append({"cenario": "roster_nivel8_2ac",
                "decisao": "NO-GO", "motivos": ["indeterminada"],
                "faltantes": [], "desconhecidos": []})
    # 2ac: identidade infixo + DONE pontuacao + store variantes
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        for _store in ("exclusive-slot", "slot-exclusive",
                       "render-slot", "lock-slot", "slot.lock",
                       "exclusivo"):
            (root / _store).mkdir()
        v = root / "viva-infixo"; v.mkdir()
        (v / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": "viva-infixo"}))
        (v / "front.json").write_text(json.dumps(
            {"front_id": "viva-infixo"}))
        (v / "front2.json").write_text('{"front_id":"outra"}')
        (v / "fro.json").write_text('{"front_id":"outra"}')
        (v / "done!").write_text("x")
        (v / ".chunk_1.done").write_text("x")
        doc = auditar(root, agora=1_800_000_000.0)
        assert doc["store_variante_presente"] is True, doc
        assert doc["total_dirs"] == 1, doc
        assert doc["vivas"][0]["identidade_divergente"] is True, doc
        assert doc["vivas"][0]["done_presente"] is True, doc
    cen.append({"cenario": "identidade_infixo_done_store_2ac",
                "decisao": "NO-GO", "motivos": ["identidade"],
                "faltantes": [], "desconhecidos": []})
    return cen


def deriva_rollback():
    """Rollback do kit 2g (import somente leitura) em store temporario:
    acionar 2x, remover e reacionar, dono zumbi, nao-dono, ciclo novo."""
    sys.path.insert(0, str(GATE_2G_DIR))
    from gate_cliente import GateCliente, acionar_rollback  # noqa: E402

    rel = {"t": 1000.0}
    now = lambda: rel["t"]  # noqa: E731
    out = []
    with tempfile.TemporaryDirectory(dir=BASE) as td:
        store = Path(td) / "store"; store.mkdir()
        dono = GateCliente(store, "dono-sim", now_fn=now)
        r = dono.pedir("medicao simulada", 180.0)
        assert r.get("ok"), r
        token_velho = dono.token
        out.append({"passo": "dono_reservado", "token": token_velho})
        rb1 = acionar_rollback(store, now_fn=now)
        assert rb1["ok"] and rb1["maior_token_visto"] > token_velho, rb1
        out.append({"passo": "rollback_1", **rb1})
        # dono zumbi tenta efeito depois do rollback: fenceado
        neg = dono.autorizar_medicao()
        assert not neg["ok"], neg
        out.append({"passo": "dono_zumbi_negado", "motivo": neg["motivo"]})
        # nao-dono: gate abre (rollback = voltar ao comportamento anterior)
        comum = GateCliente(store, "comum-sim", now_fn=now)
        assert comum.pode_iniciar_godot()["pode"] is True
        out.append({"passo": "nao_dono_gate_aberto_por_rollback"})
        # acionar de novo: idempotente, geracao nao regride
        rb2 = acionar_rollback(store, now_fn=now)
        assert rb2["ok"] and rb2["maior_token_visto"] >= rb1["maior_token_visto"]
        out.append({"passo": "rollback_2_idempotente", **rb2})
        # remover ROLLBACK nao ressuscita token velho
        (store / "ROLLBACK").unlink()
        neg2 = dono.autorizar_medicao()
        assert not neg2["ok"], neg2
        out.append({"passo": "remover_rollback_nao_ressuscita",
                    "motivo": neg2["motivo"]})
        # ciclo novo: dono novo pede e recebe token maior, nunca reuso
        rel["t"] += 10.0
        novo = GateCliente(store, "dono-novo-sim", now_fn=now)
        r2 = novo.pedir("ciclo novo simulado", 180.0)
        assert r2.get("ok") and novo.token > token_velho, r2
        out.append({"passo": "ciclo_novo_token_maior", "token": novo.token})
        # reacionar no ciclo novo fenceia o dono novo tambem
        rb3 = acionar_rollback(store, now_fn=now)
        assert rb3["ok"] and not novo.autorizar_medicao()["ok"]
        out.append({"passo": "rollback_ciclo_novo_fenceia", **rb3})
    return out


def rodar():
    doc = {"parser": deriva_parser(), "quorum": deriva_quorum(),
           "rollback": deriva_rollback(),
           "steers_reais_enviados": 0, "cordao_ligado": False,
           "store_real_tocado": False, "mortos": 0}
    doc["total_casos"] = (len(doc["parser"]) + len(doc["quorum"])
                          + len(doc["rollback"]))
    doc["sha256_canonico"] = hashlib.sha256(json.dumps(
        doc, sort_keys=True, ensure_ascii=False).encode()).hexdigest()
    return doc


if __name__ == "__main__":
    print(json.dumps(rodar(), indent=1, ensure_ascii=False))
