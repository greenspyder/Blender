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
_big = {"vivas": [{"frente": f"f{i}"} for i in range(VIVAS_MAX + 1)]}
_c = comparar_snapshot(_big, _big)
assert _c["deriva"] is True and "vivas_acima_do_teto" in _c["snapshot_malformado"]
_viva = {"frente": "x", "status": "running", "scan_truncado": False,
         "scan_incompleto": False}
_c2 = comparar_snapshot({"vivas": [_viva]},
                        {"vivas": [dict(_viva, scan_truncado=True)]})
assert _c2["deriva"] is True and _c2["mudancas_total"] == 1
_c3 = comparar_snapshot({"vivas": [_viva]},
                        {"vivas": [dict(_viva, scan_incompleto=True)]})
assert _c3["deriva"] is True and _c3["mudancas_total"] == 1
# 2r: mudanca do total de nao-examinados = deriva (33->34 invisivel na 2q)
_viva2 = dict(_viva, scan_incompleto=True, scan_nao_examinados_total=33)
_c4 = comparar_snapshot({"vivas": [_viva2]},
                        {"vivas": [dict(_viva2,
                                        scan_nao_examinados_total=34)]})
assert _c4["deriva"] is True and _c4["mudancas_total"] == 1
# 2s: indeterminada nova/store/declaradas = deriva (invisivel na 2r)
_snap2s = {"vivas": [{"frente": "x", "status": "running"}],
           "indeterminadas_total": 0, "store_real_existe": False,
           "frentes_vivas_declaradas": 1}
for _mut in ({"indeterminadas_total": 1}, {"store_real_existe": True},
             {"frentes_vivas_declaradas": 19}):
    _c5 = comparar_snapshot(_snap2s, dict(_snap2s, **_mut))
    assert _c5["deriva"] is True, _c5
# 2t: listas de topo mesmo total/membros trocados = deriva
_snap2t = {"vivas": [{"frente": "x", "status": "running",
                      "capacidade_render": "provavel"}],
           "frentes_vivas_declaradas": 1, "indeterminadas_total": 1,
           "indeterminadas_sem_checkpoint_mtime_2h": [{"frente": "a"}],
           "capacidade_resumo": {"provavel": 1}, "total_dirs": 5}
for _mut in ({"indeterminadas_sem_checkpoint_mtime_2h": [{"frente": "b"}]},
             {"capacidade_resumo": {"sem_evidencia": 1}},
             {"total_dirs": 6}):
    _c6 = comparar_snapshot(_snap2t, dict(_snap2t, **_mut))
    assert _c6["deriva"] is True, _c6
# 2u: inconsistencia interna/flag = deriva malformada; scratch idem
_snap2u = {"vivas": [{"frente": "x", "status": "running",
                      "scan_entradas_examinadas": 10}],
           "frentes_vivas_declaradas": 1,
           "capacidade_resumo": {"provavel": 1},
           "status_checkpoint": {"running": 1, "done": 2},
           "total_dirs": 3, "enviou_steer": False, "scratch": "/a"}
assert comparar_snapshot(_snap2u, dict(_snap2u))["deriva"] is False
# 2v: snapshot que nao fecha com as vivas = deriva malformada
_snap2v = {"vivas": [{"frente": "x", "status": "running",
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
           "store_real_eh_dir": False}
assert comparar_snapshot(_snap2v, dict(_snap2v))["deriva"] is False
for _mut in ({"capacidade_resumo": {"provavel": 1}},
             {"status_checkpoint": {"done": 5}},
             {"store_real_eh_dir": True}):
    assert comparar_snapshot(_snap2v, dict(_snap2v, **_mut))["deriva"] is True
for _mut in ({"capacidade_resumo": {"provavel": 99}},
             {"enviou_steer": True}, {"scratch": "/b"}):
    assert comparar_snapshot(_snap2u, dict(_snap2u, **_mut))["deriva"] is True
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
       "seed": 20261214, "cordao_ligado": False, "mortos": 0}
(BASE / "resultados/estresse.json").write_text(
    json.dumps(doc, indent=1, ensure_ascii=False) + "\n")
print("ensaio", ensaio["total"], "cenarios", ensaio["decisoes"],
      ensaio["sha256_canonico"])
print("estresse", doc)
sys.exit(0 if violacoes == 0 else 1)
