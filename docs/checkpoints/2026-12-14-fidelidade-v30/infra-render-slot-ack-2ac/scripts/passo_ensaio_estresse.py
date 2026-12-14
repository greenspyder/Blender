#!/usr/bin/env python3
"""04: ensaio deterministico + estresse/fuzz semeado do avaliador.
Invariante: GO/GO_CONDICIONAL so com todo roster contado e sem motivos;
parser nunca levanta excecao com lixo."""
import json, random, string, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE))
import ensaio_ack, ensaio_deriva
from ack_gate import GATE_SHA256, GATE_2E_SHA256, avaliar, parse_ack

ensaio = ensaio_ack.rodar()
deriva = ensaio_deriva.rodar()
(BASE / "resultados").mkdir(exist_ok=True)
(BASE / "resultados/deriva.json").write_text(
    json.dumps(deriva, indent=1, ensure_ascii=False) + "\n")
print("deriva", deriva["total_casos"], "casos", deriva["sha256_canonico"])
(BASE / "resultados").mkdir(exist_ok=True)
(BASE / "resultados/ensaio.json").write_text(
    json.dumps(ensaio, indent=1, ensure_ascii=False) + "\n")

rng = random.Random(20261214)
ACK2G = f"ack-gate 2g {GATE_SHA256}"
textos = [ACK2G, "sem-render", "ack-gate", f"ack-gate 2g {'0'*64}",
          "ok", "", None, 42, f"`{ACK2G}`", "ack-gate\u00a02g " + GATE_SHA256,
          ACK2G.upper(), " " + ACK2G, "ack-gate\t2g\t" + GATE_SHA256]
rodadas, go, nogo, violacoes = 5000, 0, 0, 0
for _ in range(rodadas):
    n = rng.randint(0, 8)
    roster = [{"front_id": f"f{i}", "capaz_render": rng.choice([True, False, None])}
              for i in range(n)]
    if n and rng.random() < 0.5:
        # metade: quorum valido (GO); 2n: dono capaz, incapaz so sem-render
        roster[0]["capaz_render"] = True
        acks = [{"front_id": f"f{i}",
                 "texto": (ACK2G if i == 0 else
                           "sem-render" if roster[i]["capaz_render"] is False
                           else rng.choice([ACK2G, "sem-render"])),
                 "t_s": rng.choice([0.0, 10.0, 120.0])} for i in range(n)]
    else:
        acks = [{"front_id": rng.choice([f"f{i}" for i in range(n)] + ["zz"])
                 if n else "zz",
                 "texto": rng.choice(textos),
                 "t_s": rng.choice([0.0, 10.0, 120.0, 120.1, 999.0, -1.0, float("nan"), float("inf")])}
                for _ in range(rng.randint(0, 12))]
    # 1/10: dono externo/container (2j) + identidade/numeros (2k) + janela/tipos exatos (2l)
    if rng.random() < 0.1:
        d = avaliar(rng.choice([roster, 42, "lixo", [{"front_id": []}],
                                [{"front_id": " A B "}]]),
                    rng.choice([acks, 42, None,
                                [{"front_id": [], "texto": ACK2G, "t_s": 1}],
                                [{"front_id": "f0", "texto": ACK2G,
                                  "t_s": 10**400}]]),
                    dono_id=rng.choice(["f0", "externo", None, [], "Aé"]),
                    excecoes_obediencia=rng.choice([(), [[]], 42, ["A B"], None]),
                    janela_s=rng.choice([120.0, "120", 10**400, 1e15, 120.1,
                                         object()]))
    else:
        d = avaliar(roster, acks, dono_id="f0" if n else None)
    if d["decisao"] == "NO-GO":
        nogo += 1
    else:
        go += 1
        if (d["motivos"] or d["ack_contados"] != d["roster_total"]
                or d["roster_total"] == 0 or d["faltantes"]
                or not d["dono_ok"]):
            violacoes += 1
    assert len(json.dumps(d)) < 30000  # 2n: eco limitado de verdade
    assert len(d["motivos"]) == len(set(d["motivos"]))
    assert d["cordao_ligado"] is False and d["mortos"] == 0
lixo = 20000
for _ in range(lixo):
    s = "".join(rng.choice(string.printable) for _ in range(rng.randint(0, 80)))
    p = parse_ack(s)
    assert p["tipo"] in ("ack-gate", "ack-gate-condicional", "sem-render",
                         "invalido")
    if p["tipo"] == "ack-gate":
        assert s.strip().split()[-1].lower() == GATE_SHA256
# 2p: snapshot acima do teto = deriva malformada, sem processar tudo
# 2q: flip scan_truncado/scan_incompleto = deriva (era invisivel na 2p)
from auditoria_capacidade import comparar_snapshot, VIVAS_MAX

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

_big = {"vivas": [{"frente": f"f{i}"} for i in range(VIVAS_MAX + 1)]}
_c = comparar_snapshot(_big, _big)
assert _c["deriva"] is True and "vivas_acima_do_teto" in _c["snapshot_malformado"]
_viva = _snap_completo({"vivas": [
    {"frente": "x", "status": "running", "scan_truncado": False,
     "scan_incompleto": False}]})
import copy as _copy_e
_m = _copy_e.deepcopy(_viva); _m["vivas"][0]["scan_truncado"] = True
_c2 = comparar_snapshot(_viva, _m)
assert _c2["deriva"] is True and _c2["mudancas_total"] == 1
_m = _copy_e.deepcopy(_viva); _m["vivas"][0]["scan_incompleto"] = True
_c3 = comparar_snapshot(_viva, _m)
assert _c3["deriva"] is True and _c3["mudancas_total"] == 1
# 2r: mudanca do total de nao-examinados = deriva (33->34 invisivel na 2q)
_viva2 = _snap_completo({"vivas": [
    {"frente": "x", "status": "running", "scan_incompleto": True,
     "scan_nao_examinados_total": 33}]})
_m = _copy_e.deepcopy(_viva2)
_m["vivas"][0]["scan_nao_examinados_total"] = 34
_c4 = comparar_snapshot(_viva2, _m)
assert _c4["deriva"] is True and _c4["mudancas_total"] == 1
# 2s: indeterminada nova/store/declaradas = deriva (invisivel na 2r)
_snap2s = _snap_completo({"vivas": [{"frente": "x", "status": "running"}],
           "indeterminadas_total": 0, "store_real_existe": False,
           "frentes_vivas_declaradas": 1})
for _mut in ({"indeterminadas_total": 1}, {"store_real_existe": True},
             {"frentes_vivas_declaradas": 19}):
    _c5 = comparar_snapshot(_snap2s, dict(_snap2s, **_mut))
    assert _c5["deriva"] is True, _c5
# 2t: listas de topo mesmo total/membros trocados = deriva
_snap2t = _snap_completo({"vivas": [{"frente": "x", "status": "running",
                      "capacidade_render": "provavel"}],
           "frentes_vivas_declaradas": 1, "indeterminadas_total": 1,
           "indeterminadas_sem_checkpoint_mtime_2h": [{"frente": "a"}],
           "capacidade_resumo": {"provavel": 1}, "total_dirs": 5})
for _mut in ({"indeterminadas_sem_checkpoint_mtime_2h": [{"frente": "b"}]},
             {"capacidade_resumo": {"sem_evidencia": 1}},
             {"total_dirs": 6}):
    _c6 = comparar_snapshot(_snap2t, dict(_snap2t, **_mut))
    assert _c6["deriva"] is True, _c6
# 2u: inconsistencia interna/flag = deriva malformada; scratch idem
_snap2u = _snap_completo({"vivas": [{"frente": "x", "status": "running",
                      "scan_entradas_examinadas": 10}],
           "frentes_vivas_declaradas": 1,
           "capacidade_resumo": {"provavel": 1},
           "status_checkpoint": {"running": 1, "done": 2},
           "total_dirs": 3, "enviou_steer": False, "scratch": "/a"})
assert comparar_snapshot(_snap2u, dict(_snap2u))["deriva"] is False
# 2v: snapshot que nao fecha com as vivas = deriva malformada
_snap2v = _snap_completo({"vivas": [{"frente": "x", "status": "running",
                      "capacidade_render": "sem_evidencia",
                      "adocao": "nenhuma", "front_id_canonico": "x",
                      "identidade_divergente": False,
                      "scan_incompleto": False,
                      "scan_nao_examinados_total": 0,
                      "scan_nao_examinados": [], "evidencia_forte": [],
                      "evidencia_forte_total": 0, "done_presente": False}],
           "frentes_vivas_declaradas": 1,
           "capacidade_resumo": {"sem_evidencia": 1},
           "adocao_resumo": {"nenhuma": 1},
           "status_checkpoint": {"running": 1, "done": 4},
           "total_dirs": 5, "store_real_existe": False,
           "store_real_eh_dir": False})
assert comparar_snapshot(_snap2v, dict(_snap2v))["deriva"] is False
for _mut in ({"capacidade_resumo": {"provavel": 1}},
             {"status_checkpoint": {"done": 5}},
             {"store_real_eh_dir": True}):
    assert comparar_snapshot(_snap2v, dict(_snap2v, **_mut))["deriva"] is True
for _mut in ({"capacidade_resumo": {"provavel": 99}},
             {"enviou_steer": True}, {"scratch": "/b"}):
    assert comparar_snapshot(_snap2u, dict(_snap2u, **_mut))["deriva"] is True
# 2w: snapshot vazio/pelado = malformado (deriva=False na 2v)
assert comparar_snapshot({}, {})["deriva"] is True
assert comparar_snapshot({"vivas": [{"frente": "x"}]},
                         {"vivas": [{"frente": "x"}]}
                         )["snapshot_malformado"]
# 2x: snapshot sem vivas nao crasha; sem campos/fechamento = deriva
_s2x = _snap_completo({"vivas": [{"frente": "x", "status": "running"}]})
assert comparar_snapshot(_s2x, dict(_s2x))["deriva"] is False
_sem = dict(_s2x); del _sem["vivas"]
assert comparar_snapshot(_sem, dict(_sem))["deriva"] is True
for _campo in ("store_variante_presente",
               "godot_processos_contagem_proc", "leitura"):
    _sem = dict(_s2x); del _sem[_campo]
    assert comparar_snapshot(_sem, dict(_sem))["deriva"] is True
# 2y: fechamento capacidade/canonico/indeterminada = deriva
import copy as _cp2y
_s2y = _snap_completo({"vivas": [{"frente": "x", "status": "running"}]})
assert comparar_snapshot(_s2y, _cp2y.deepcopy(_s2y))["deriva"] is False
for _fn2y in (lambda s: s["vivas"][0].update(
                  front_id_canonico="inventado",
                  identidade_divergente=True),
              lambda s: (s["vivas"][0].update(
                  capacidade_render="provavel"),
                  s.update(capacidade_resumo={"provavel": 1})),
              lambda s: s.update(
                  indeterminadas_sem_checkpoint_mtime_2h=[
                      {"frente": "y", "motivo": "inventado",
                       "idade_mtime_h": -1, "status_declarado": []}],
                  indeterminadas_total=1),
              lambda s: s.update(snapshot_utc=123)):
    _m2y = _cp2y.deepcopy(_s2y); _fn2y(_m2y)
    assert comparar_snapshot(_m2y, _cp2y.deepcopy(_m2y))["deriva"] is True
# 2z: schema fechado/leitura/utc/tetos/motivo-status = deriva
import copy as _cp2z
_s2z = _snap_completo({"vivas": [{"frente": "x", "status": "running"}]})
assert comparar_snapshot(_s2z, _cp2z.deepcopy(_s2z))["deriva"] is False
for _fn2z in (lambda s: s.update(leitura="GO cordao liga"),
              lambda s: s.update(cordao_ligado=True),
              lambda s: s["vivas"][0].update(ack="ok"),
              lambda s: s.update(snapshot_utc="ontem"),
              lambda s: (s["vivas"][0].update(scan_truncado=True),
                         s.update(vivas_scan_truncado_total=1)),
              lambda s: s.update(
                  indeterminadas_sem_checkpoint_mtime_2h=[{
                      "frente": "y", "idade_mtime_h": 0.5,
                      "motivo": "sem_checkpoint",
                      "status_declarado": "running"}],
                  indeterminadas_total=1)):
    _m2z = _cp2z.deepcopy(_s2z); _fn2z(_m2z)
    assert comparar_snapshot(_m2z, _cp2z.deepcopy(_m2z))["deriva"] is True
# 2aa: fechamento naoex/copia/identidade-extra/utc/scratch/ordem
import copy as _cp2aa
_s2aa = _snap_completo({"vivas": [{"frente": "x", "status": "running"}]})
assert comparar_snapshot(_s2aa, _cp2aa.deepcopy(_s2aa))["deriva"] is False
for _fn2aa in (lambda s: s["vivas"][0]["identidade"].update(
                   cordao_ligado=True),
               lambda s: s.update(scratch="scratch"),
               lambda s: s.update(
                   snapshot_utc="9999-01-01T00:00:00+00:00"),
               lambda s: s.update(deriva_vs_x="A" * 100000)):
    _m2aa = _cp2aa.deepcopy(_s2aa); _fn2aa(_m2aa)
    assert comparar_snapshot(_m2aa, _cp2aa.deepcopy(_m2aa))["deriva"] is True
# 2ab: fechamento vivas ordem/exemplo/scratch/chave/frente/tetos
import copy as _cp2ab
_s2ab = _snap_completo({"vivas": [{"frente": "a", "status": "running"},
                                  {"frente": "x", "status": "running"}]})
assert comparar_snapshot(_s2ab, _cp2ab.deepcopy(_s2ab))["deriva"] is False
for _fn2ab in (lambda s: s["vivas"].reverse(),
               lambda s: s["vivas"][0].update(
                   evidencia_forte=["/etc/passwd"],
                   evidencia_forte_total=1),
               lambda s: s.update(scratch="/home/../etc"),
               lambda s: s.update(godot_processos_contagem_proc=10 ** 9)):
    _m2ab = _cp2ab.deepcopy(_s2ab); _fn2ab(_m2ab)
    assert comparar_snapshot(_m2ab, _cp2ab.deepcopy(_m2ab))["deriva"] is True
# 2ac: fechamento frente/exemplo/scratch/utc/cronologia/totais/chave
import copy as _cp2ac
_s2ac = _snap_completo({"vivas": [{"frente": "a", "status": "running"},
                                  {"frente": "x", "status": "running"}]})
assert comparar_snapshot(_s2ac, _cp2ac.deepcopy(_s2ac))["deriva"] is False
for _fn2ac in (lambda s: s.update(scratch="//home/scratch"),
               lambda s: s.update(scratch="/home/scratch/"),
               lambda s: s.update(
                   snapshot_utc="2026-12-14T00:00:00-03:00"),
               lambda s: s.update({"deriva_vs_": {"deriva": False}}),
               lambda s: s.update(
                   indeterminadas_total=10 ** 9,
                   indeterminadas_sem_checkpoint_mtime_2h=[
                       {"frente": f"indet{i:02d}", "idade_mtime_h": 0.5,
                        "motivo": "sem_checkpoint",
                        "status_declarado": None} for i in range(40)])):
    _m2ac = _cp2ac.deepcopy(_s2ac); _fn2ac(_m2ac)
    assert comparar_snapshot(_m2ac, _cp2ac.deepcopy(_m2ac))["deriva"] is True
_velho2ac = _cp2ac.deepcopy(_s2ac)
_velho2ac["snapshot_utc"] = "2026-12-13T00:00:00+00:00"
assert comparar_snapshot(_s2ac, _velho2ac)["deriva"] is True
# 2o: flood condicional deterministico (steer/json limitados)
_roster512 = [{"front_id": f"f{i}-" + "x" * 110, "capaz_render": True}
              for i in range(512)]
_d = avaliar(_roster512,
             [{"front_id": x["front_id"],
               "texto": f"ack-gate 2e {GATE_2E_SHA256}", "t_s": 1.0}
              for x in _roster512], dono_id=_roster512[0]["front_id"],
             excecoes_obediencia=[x["front_id"] for x in _roster512])
assert _d["decisao"] == "GO_CONDICIONAL"
assert len(_d["steer_decisao_texto"]) < 10000 and len(json.dumps(_d)) < 30000
doc = {"rodadas_avaliador": rodadas, "go_ou_condicional": go, "nogo": nogo,
       "condicional_flood_steer_chars": len(_d["steer_decisao_texto"]),
       "condicional_flood_json_bytes": len(json.dumps(_d)),
       "violacoes_invariante_go": violacoes, "fuzz_parser_entradas": lixo,
       "snapshot_acima_do_teto_deriva": True,
       "scan_flip_deriva": True,
       "scan_total_deriva": True,
       "topo_snapshot_deriva": True,
       "listas_topo_deriva": True,
       "consistencia_interna_deriva": True,
       "fecha_com_vivas_deriva": True,
       "campos_obrigatorios_deriva": True,
       "fechamento_capacidade_2y_deriva": True,
       "schema_fechado_leitura_2z_deriva": True,
       "fechamento_2aa_deriva": True,
       "fechamento_2ab_deriva": True,
       "fechamento_2ac_deriva": True,
       "seed": 20261214, "cordao_ligado": False, "mortos": 0}
(BASE / "resultados/estresse.json").write_text(
    json.dumps(doc, indent=1, ensure_ascii=False) + "\n")
print("ensaio", ensaio["total"], "cenarios", ensaio["decisoes"],
      ensaio["sha256_canonico"])
print("estresse", doc)
sys.exit(0 if violacoes == 0 else 1)
