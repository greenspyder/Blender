#!/usr/bin/env python3
"""Testes ack 2g + auditoria read-only + deriva (herdados 2h-2ab + novos 2ac)."""
from __future__ import annotations
import hashlib, json, sys, tempfile
from pathlib import Path

BASE = Path(__file__).resolve().parent
sys.path.insert(0, str(BASE))
from ack_gate import (GATE_SHA256, GATE_2E_SHA256, avaliar, parse_ack,  # noqa: E402
                      texto_aviso)
from auditoria_capacidade import auditar  # noqa: E402
import ensaio_ack  # noqa: E402

ACK2G = f"ack-gate 2g {GATE_SHA256}"
ACK2E = f"ack-gate 2e {GATE_2E_SHA256}"
SCRATCH = Path.home() / "workspace/scratch"
PASS = []


def check(nome, cond):
    assert cond, nome
    PASS.append(nome)


def roster2():
    return [{"front_id": "a", "capaz_render": True},
            {"front_id": "b", "capaz_render": None}]


def acks2(ta=ACK2G, tb="sem-render", sa=1.0, sb=2.0):
    return [{"front_id": "a", "texto": ta, "t_s": sa},
            {"front_id": "b", "texto": tb, "t_s": sb}]


# parser
check("parse_2g_exato", parse_ack(ACK2G)["tipo"] == "ack-gate")
check("parse_sha_maiusculo_invalido_2j", parse_ack(f"ack-gate 2g {GATE_SHA256.upper()}")["tipo"] == "invalido")
check("parse_espacos_extras_invalido_2j", parse_ack(f"  ack-gate   2g   {GATE_SHA256} ")["tipo"] == "invalido")
check("parse_2e_condicional", parse_ack(ACK2E)["tipo"] == "ack-gate-condicional")
check("parse_sha_errado", parse_ack(f"ack-gate 2g {'f'*64}")["motivo"]
      == "sha_divergente_do_pinado")
check("parse_sha_2e_com_rotulo_2g", parse_ack(f"ack-gate 2g {GATE_2E_SHA256}")
      ["tipo"] == "invalido")
check("parse_sha_curto", parse_ack("ack-gate 2g abc123")["tipo"] == "invalido")
check("parse_sem_versao", parse_ack(f"ack-gate {GATE_SHA256}")["tipo"] == "invalido")
check("parse_versao_futura", parse_ack(f"ack-gate 2z {GATE_SHA256}")["tipo"]
      == "invalido")
check("parse_sem_render", parse_ack("sem-render")["tipo"] == "sem-render")
check("parse_lixo_e_nao_texto", parse_ack("ok")["tipo"] == "invalido"
      and parse_ack(None)["tipo"] == "invalido" and parse_ack(42)["tipo"]
      == "invalido")
check("aviso_contem_sha_e_janela", GATE_SHA256 in texto_aviso()
      and "120s" in texto_aviso() and "NO-GO" in texto_aviso())

# quorum
d = avaliar(roster2(), acks2(), dono_id="a")
check("quorum_go", d["decisao"] == "GO" and d["ack_contados"] == 2
      and d["cordao_ligado"] is False and d["steer_enviado"] is False)
check("silencio_nogo", avaliar(roster2(), acks2()[:1], dono_id="a")
      ["decisao"] == "NO-GO")
check("limite_120_exato_conta", avaliar(roster2(), acks2(sb=120.0), dono_id="a")
      ["decisao"] == "GO")
d = avaliar(roster2(), acks2(sb=120.001), dono_id="a")
check("tardio_nao_conta_e_listado", d["decisao"] == "NO-GO"
      and d["tardios"][0]["vale_para"] == "proximo_ciclo")
check("t_negativo_rejeitado", avaliar(roster2(), acks2(sa=-1), dono_id="a")
      ["decisao"] == "NO-GO")
check("dono_sem_render_nogo", avaliar(roster2(), acks2(ta="sem-render"),
                                      dono_id="a")["decisao"] == "NO-GO")
check("dono_ausente_do_roster_sem_ack_nogo",
      avaliar(roster2(), acks2(), dono_id="dono-x")["decisao"] == "NO-GO")
check("2e_sem_excecao_nogo", avaliar(roster2(), acks2(tb=ACK2E), dono_id="a")
      ["decisao"] == "NO-GO")
d = avaliar(roster2(), acks2(tb=ACK2E), dono_id="a", excecoes_obediencia=["b"])
check("2e_com_excecao_go_condicional", d["decisao"] == "GO_CONDICIONAL"
      and d["condicionais_2e"] == ["b"])
check("conflito_nogo", avaliar(roster2(), acks2() + [
    {"front_id": "b", "texto": ACK2G, "t_s": 3.0}], dono_id="a")
    ["decisao"] == "NO-GO")
check("duplicado_identico_go", avaliar(roster2(), acks2() + [
    {"front_id": "a", "texto": ACK2G, "t_s": 3.0}], dono_id="a")
    ["decisao"] == "GO")
check("desconhecido_nogo", avaliar(roster2(), acks2() + [
    {"front_id": "zz", "texto": ACK2G, "t_s": 3.0}], dono_id="a")
    ["decisao"] == "NO-GO")
check("roster_vazio_nogo", avaliar([], [])["decisao"] == "NO-GO")
check("roster_duplicado_nogo", avaliar(roster2() + roster2()[:1], acks2(),
                                       dono_id="a")["decisao"] == "NO-GO")
d1 = avaliar(roster2(), acks2(), dono_id="a")
d2 = avaliar(roster2(), acks2(), dono_id="a")
check("deterministico_byte_identico",
      json.dumps(d1, sort_keys=True) == json.dumps(d2, sort_keys=True))

# sha pinado confere com a base 2g fechada (somente leitura)
gate2g = (SCRATCH / "infra-render-slot-rollback-fencing-2g-2026-12-14"
          / "gate_cliente.py")
check("sha_pinado_igual_base_2g",
      hashlib.sha256(gate2g.read_bytes()).hexdigest() == GATE_SHA256)

# ensaio: cenarios + determinismo
e1, e2 = ensaio_ack.rodar(), ensaio_ack.rodar()
check("ensaio_cenarios_e_determinismo", e1["total"] >= 14
      and e1["sha256_canonico"] == e2["sha256_canonico"]
      and e1["steers_reais_enviados"] == 0 and e1["cordao_ligado"] is False)

# auditoria: arvore falsa, read-only provado por hash, classificacao
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    viva = root / "corpo-falsa-v1"; viva.mkdir()
    (viva / "checkpoint.json").write_text('{"status": "running"}')
    (viva / "render.py").write_text(
        "import subprocess\nsubprocess.run(['godot', '--headless'])\n")
    infra = root / "infra-falsa"; infra.mkdir()
    (infra / "checkpoint.json").write_text('{"status": "aguardando_manual"}')
    (infra / "BRIEF.json").write_text('{"tipo": "infra"}')
    (infra / "notas.md").write_text("sem mencao ao motor aqui\n")
    adotante = root / "corpo-adotante"; adotante.mkdir()
    (adotante / "checkpoint.json").write_text('{"status": "running"}')
    (adotante / "doc.md").write_text(f"ack-gate 2g {GATE_SHA256}\n")
    morta = root / "velha"; morta.mkdir()
    (morta / "checkpoint.json").write_text('{"status": "done"}')

    def hash_arvore():
        h = hashlib.sha256()
        for p in sorted(root.rglob("*")):
            if p.is_file():
                h.update(str(p.relative_to(root)).encode())
                h.update(p.read_bytes())
        return h.hexdigest()

    antes = hash_arvore()
    doc = auditar(root, agora=1_800_000_000.0)
    check("auditoria_read_only_hash_igual", hash_arvore() == antes
          and not (root / ".slot-exclusivo").exists())
    por_nome = {v["frente"]: v for v in doc["vivas"]}
    check("auditoria_classifica_spawn_provavel",
          por_nome["corpo-falsa-v1"]["capacidade_render"] == "provavel"
          and por_nome["corpo-falsa-v1"]["adocao"] == "nenhuma")
    check("auditoria_sem_evidencia_mas_no_roster",
          por_nome["infra-falsa"]["capacidade_render"] == "sem_evidencia"
          and doc["frentes_vivas_declaradas"] == 3)
    check("auditoria_detecta_evidencia_2g",
          por_nome["corpo-adotante"]["adocao"] == "gate_2g_evidencia"
          and doc["adocao_gate_2g_evidencia"] == "1/3")


# --- 2i: endurecimento anti-deriva ---
import math  # noqa: E402
import ensaio_deriva  # noqa: E402
from auditoria_capacidade import comparar_snapshot  # noqa: E402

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

check("t_nan_nogo", avaliar(roster2(), acks2(sa=float("nan")), dono_id="a")
      ["decisao"] == "NO-GO")
check("t_inf_nogo", avaliar(roster2(), acks2(sa=float("inf")), dono_id="a")
      ["decisao"] == "NO-GO")
check("ack_nao_objeto_nogo_sem_crash",
      avaliar(roster2(), acks2() + ["lixo"], dono_id="a")["decisao"] == "NO-GO")
check("roster_entrada_invalida_nogo",
      avaliar(roster2() + [{}], acks2(), dono_id="a")["decisao"] == "NO-GO")
check("janela_nan_nogo", avaliar(roster2(), acks2(), dono_id="a",
      janela_s=float("nan"))["decisao"] == "NO-GO")
check("parse_nbsp_invalido",
      parse_ack("ack-gate\u00a02g " + GATE_SHA256)["tipo"] == "invalido")
check("parse_zero_width_invalido",
      parse_ack("ack\u200b-gate 2g " + GATE_SHA256)["tipo"] == "invalido")
check("parse_crase_invalido",
      parse_ack(f"`{ACK2G}`")["tipo"] == "invalido")
d1, d2 = ensaio_deriva.rodar(), ensaio_deriva.rodar()
check("ensaio_deriva_deterministico",
      d1["sha256_canonico"] == d2["sha256_canonico"]
      and d1["total_casos"] >= 40 and d1["steers_reais_enviados"] == 0
      and d1["store_real_tocado"] is False)
snap_a = _snap_completo({"snapshot_utc": "t0", "vivas": [
    {"frente": "x", "status": "running", "capacidade_render": "provavel",
     "adocao": "nenhuma"}]})
snap_b = _snap_completo({"snapshot_utc": "t1", "vivas": [
    {"frente": "y", "status": "running", "capacidade_render": "possivel",
     "adocao": "gate_2g_evidencia"}]})
cmp_ = comparar_snapshot(snap_a, snap_b)
check("deriva_snapshot_entradas_saidas",
      cmp_["deriva"] and cmp_["entradas"] == ["y"] and cmp_["saidas"] == ["x"])
check("deriva_snapshot_igual_sem_deriva",
      comparar_snapshot(snap_a, snap_a)["deriva"] is False)

# --- 2j: dono fora do roster / containers / canonico byte-exato ---
check("dono_fora_do_roster_nogo_2j",
      avaliar(roster2(), acks2() + [{"front_id": "externo", "texto": ACK2G,
      "t_s": 1.0}], dono_id="externo")["decisao"] == "NO-GO")
check("roster_nao_lista_nogo_sem_crash_2j",
      avaliar(42, [])["decisao"] == "NO-GO")
check("acks_nao_lista_nogo_sem_crash_2j",
      avaliar(roster2(), 42, dono_id="a")["decisao"] == "NO-GO")
check("excecao_unhashable_nogo_sem_crash_2j",
      avaliar(roster2(), acks2(), dono_id="a",
              excecoes_obediencia=[[]])["decisao"] == "NO-GO")
check("parse_tab_e_newline_invalidos_2j",
      parse_ack(f"ack-gate\t2g\t{GATE_SHA256}")["tipo"] == "invalido"
      and parse_ack(ACK2G + "\n")["tipo"] == "invalido"
      and parse_ack(" sem-render ")["tipo"] == "invalido")
check("aviso_sem_crases_copiavel_2j", "`" not in texto_aviso()
      and f"ack-gate 2g {GATE_SHA256}" in texto_aviso())

# --- 2k: identidade canonica / fail-closed total (crash e GO na 2j) ---
check("roster_id_unhashable_nogo_sem_crash_2k",
      avaliar([{"front_id": []}], acks2(), dono_id="a")["decisao"] == "NO-GO")
check("ack_fid_unhashable_nogo_sem_crash_2k",
      avaliar(roster2(), [{"front_id": [], "texto": ACK2G, "t_s": 1.0}],
              dono_id="a")["decisao"] == "NO-GO")
check("dono_unhashable_nogo_sem_crash_2k",
      avaliar(roster2(), acks2(), dono_id=[])["decisao"] == "NO-GO")
check("janela_texto_e_gigante_nogo_sem_crash_2k",
      avaliar(roster2(), acks2(), dono_id="a", janela_s="120")["decisao"] == "NO-GO"
      and avaliar(roster2(), acks2(), dono_id="a",
                  janela_s=10**400)["decisao"] == "NO-GO")
check("t_gigante_nogo_sem_crash_2k",
      avaliar(roster2(), acks2(sa=10**400), dono_id="a")["decisao"] == "NO-GO")
check("front_id_ambiguo_nogo_2k",
      avaliar([{"front_id": " a\nb "}],
              [{"front_id": " a\nb ", "texto": ACK2G, "t_s": 1.0}],
              dono_id=" a\nb ")["decisao"] == "NO-GO"
      and avaliar([{"front_id": "Aé"}],
                  [{"front_id": "Aé", "texto": ACK2G, "t_s": 1.0}],
                  dono_id="Aé")["decisao"] == "NO-GO")
check("excecao_nao_canonica_nogo_2k",
      avaliar(roster2(), acks2(), dono_id="a",
              excecoes_obediencia=["A B"])["decisao"] == "NO-GO")
from ack_gate import front_id_canonico  # noqa: E402
check("front_id_canonico_gramatica_2k",
      front_id_canonico("infra-render-slot-ack-2k-2026-12-14")
      and not front_id_canonico("-a") and not front_id_canonico("a--b")
      and not front_id_canonico("a_b") and not front_id_canonico(""))

# --- 2l: teto de janela + tipos exatos (GO/crash na 2k) ---
check("janela_acima_do_contrato_nogo_2l",
      avaliar(roster2(), acks2(sa=99999.0), dono_id="a",
              janela_s=1e15)["decisao"] == "NO-GO"
      and avaliar(roster2(), acks2(), dono_id="a",
                  janela_s=120.1)["decisao"] == "NO-GO"
      and avaliar(roster2(), acks2(sa=120.0), dono_id="a",
                  janela_s=120.0)["decisao"] == "GO")
class _SEvil(str):
    def __hash__(self): raise RuntimeError("evil")
check("front_id_subclasse_str_nogo_sem_crash_2l",
      avaliar([{"front_id": _SEvil("a")}], acks2(), dono_id="a")["decisao"] == "NO-GO"
      and avaliar(roster2(), acks2(), dono_id=_SEvil("a"))["decisao"] == "NO-GO")
class _DEvil(dict):
    def get(self, *a): raise RuntimeError("evil")
check("roster_ack_subclasse_dict_nogo_sem_crash_2l",
      avaliar([_DEvil(front_id="a")], acks2(), dono_id="a")["decisao"] == "NO-GO"
      and avaliar(roster2(), [_DEvil(front_id="a")], dono_id="a")["decisao"] == "NO-GO")
class _TEvil(str):
    def __len__(self): raise RuntimeError("evil")
check("texto_subclasse_str_invalido_sem_crash_2l",
      parse_ack(_TEvil(ACK2G))["tipo"] == "invalido")
class _FEvil(float): pass
check("numero_subclasse_nogo_2l",
      avaliar(roster2(), acks2(sa=_FEvil(1.0)), dono_id="a")["decisao"] == "NO-GO"
      and avaliar(roster2(), acks2(), dono_id="a",
                  janela_s=_FEvil(120.0))["decisao"] == "NO-GO")
class _LEvil(list): pass
check("container_subclasse_nogo_2l",
      avaliar(_LEvil(roster2()), acks2(), dono_id="a")["decisao"] == "NO-GO")

# --- 2m: dono obrigatorio, schema fechado, tetos, saida JSON-segura ---
check("dono_omitido_todos_sem_render_nogo_2m",
      avaliar(roster2(), acks2(ta="sem-render"))["decisao"] == "NO-GO"
      and "dono_nao_nomeado" in avaliar(roster2(), acks2())["motivos"])
check("retorno_json_seguro_2m",
      len(json.dumps(avaliar(roster2(), acks2(), dono_id=object()))) < 2000
      and len(json.dumps(avaliar(roster2(), acks2(), dono_id="a",
                                 janela_s=10**5000))) < 2000)
check("desconhecido_gigante_placeholder_2m",
      avaliar(roster2(), [{"front_id": "x"*100000, "texto": ACK2G,
                           "t_s": 1.0}], dono_id="a")["desconhecidos"]
      == ["<front_id_invalido>"])
check("schema_fechado_ack_roster_2m",
      avaliar(roster2(), [dict(acks2()[0], dono=True), acks2()[1]],
              dono_id="a")["decisao"] == "NO-GO"
      and avaliar([dict(roster2()[0], dono=True), roster2()[1]], acks2(),
                  dono_id="a")["decisao"] == "NO-GO"
      and avaliar([{"front_id": "a", "capaz_render": "sim"}, roster2()[1]],
                  acks2(), dono_id="a")["decisao"] == "NO-GO")
check("excecao_fora_do_roster_nogo_2m",
      avaliar(roster2(), acks2(), dono_id="a",
              excecoes_obediencia=["zzz"])["decisao"] == "NO-GO")
check("tetos_container_2m",
      avaliar(roster2(), acks2()*3000, dono_id="a")["decisao"] == "NO-GO"
      and len(avaliar(roster2(), [{"front_id": "a", "texto": "lixo",
                                   "t_s": 1.0}]*200000,
                      dono_id="a")["rejeitados"]) <= 4096
      and avaliar([{"front_id": f"f{i}"} for i in range(513)], [],
                  dono_id="f0")["decisao"] == "NO-GO")
# --- 2n: capacidade x resposta, chaves exatas, None, eco, identidade ---
check("dono_incapaz_ack_gate_nogo_2n",
      avaliar([{"front_id": "a", "capaz_render": False}, roster2()[1]],
              acks2(), dono_id="a")["decisao"] == "NO-GO")
check("incapaz_nao_dono_ack_gate_conta_2n",
      avaliar([roster2()[0], {"front_id": "b", "capaz_render": False}],
              acks2(tb=ACK2G), dono_id="a")["decisao"] == "GO"
      and avaliar([roster2()[0], {"front_id": "b", "capaz_render": False}],
                  acks2(tb=ACK2E), dono_id="a",
                  excecoes_obediencia=["b"])["decisao"] == "GO_CONDICIONAL")
class _KEvil(str): pass
check("chave_subclasse_schema_nogo_2n",
      avaliar(roster2(), [{_KEvil("front_id"): "a", "texto": ACK2G,
                           "t_s": 1.0}, acks2()[1]],
              dono_id="a")["decisao"] == "NO-GO"
      and avaliar([{_KEvil("front_id"): "a", "capaz_render": True},
                   roster2()[1]], acks2(), dono_id="a")["decisao"] == "NO-GO")
check("container_none_malformado_2n",
      avaliar(roster2(), acks2(), dono_id="a",
              excecoes_obediencia=None)["decisao"] == "NO-GO"
      and avaliar(roster2(), None, dono_id="a")["decisao"] == "NO-GO"
      and avaliar(None, acks2(), dono_id="a")["decisao"] == "NO-GO")
d = avaliar(roster2(), acks2() + [{"front_id": f"z{i}-" + "x" * 110,
                                  "texto": ACK2G, "t_s": 1.0}
                                 for i in range(4094)], dono_id="a")
check("eco_limitado_com_total_2n",
      d["decisao"] == "NO-GO" and len(d["desconhecidos"]) <= 64
      and d["desconhecidos_total"] == 4094
      and len(json.dumps(d)) < 30000
      and len(avaliar([{"front_id": f"f{i}-" + "x" * 110}
                       for i in range(512)], [],
                      dono_id="f0-" + "x" * 110)["steer_decisao_texto"]) < 10000)
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    div = root / "titjob-protoW-2026-12-14"; div.mkdir()
    (div / "checkpoint.json").write_text(json.dumps(
        {"status": "running", "front_id": "titjob-protow-2026-12-14"}))
    (div / "front.json").write_text(json.dumps(
        {"front_id": "titjob-protow-2026-12-14"}))
    okf = root / "corpo-ok"; okf.mkdir()
    (okf / "checkpoint.json").write_text(
        '{"status": "running", "front_id": "corpo-ok"}')
    (okf / "front.json").write_text('{"front_id": "corpo-ok"}')
    estranha = root / "status-estranho"; estranha.mkdir()
    (estranha / "checkpoint.json").write_text('{"status": "Running"}')
    ilegivel = root / "status-ilegivel"; ilegivel.mkdir()
    (ilegivel / "checkpoint.json").write_text("{quebrado")
    doc = auditar(root, agora=1_800_000_000.0)
    # mtime real << agora falso: indeterminadas por idade nao disparam;
    # status_desconhecidos registra mesmo assim
    por_nome = {v["frente"]: v for v in doc["vivas"]}
    check("auditoria_identidade_divergente_2n",
          por_nome["titjob-protoW-2026-12-14"]["identidade_divergente"]
          and por_nome["titjob-protoW-2026-12-14"]["front_id_canonico"]
          == "titjob-protow-2026-12-14"
          and not por_nome["corpo-ok"]["identidade_divergente"]
          and len(doc["identidades_divergentes"]) == 1)
    check("auditoria_status_desconhecido_registrado_2n",
          {x["frente"] for x in doc["status_desconhecidos"]}
          == {"status-estranho", "status-ilegivel"}
          and doc["frentes_vivas_declaradas"] == 2)
    import os as _os
    for nome in ("status-estranho", "status-ilegivel"):
        _os.utime(root / nome, (1_800_000_000.0, 1_800_000_000.0))
    doc2 = auditar(root, agora=1_800_000_000.0)
    check("auditoria_status_desconhecido_recente_indeterminada_2n",
          {x["frente"] for x in doc2["indeterminadas_sem_checkpoint_mtime_2h"]}
          == {"status-estranho", "status-ilegivel"})
# --- 2o: steer condicional, eco auditoria, BRIEF, snapshot fail-closed ---
roster512 = [{"front_id": f"f{i}-" + "x" * 110, "capaz_render": True}
             for i in range(512)]
d = avaliar(roster512,
            [{"front_id": x["front_id"], "texto": ACK2E, "t_s": 1.0}
             for x in roster512], dono_id=roster512[0]["front_id"],
            excecoes_obediencia=[x["front_id"] for x in roster512])
check("condicional_flood_steer_limitado_2o",
      d["decisao"] == "GO_CONDICIONAL"
      and len(d["steer_decisao_texto"]) < 10000
      and "(total=512)" in d["steer_decisao_texto"]
      and len(json.dumps(d)) < 30000)
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    a = root / "viva-a"; a.mkdir()
    (a / "checkpoint.json").write_text(json.dumps(
        {"status": "running", "front_id": "y" * 200000}))
    (a / "front.json").write_text(json.dumps({"front_id": ["z" * 1000]}))
    (a / "BRIEF.json").write_text(json.dumps(
        {"tipo": "t" * 200000, "nome": "outra-frente"}))
    b = root / "status-gigante"; b.mkdir()
    (b / "checkpoint.json").write_text(json.dumps({"status": "S" * 200000}))
    okf = root / "corpo-ok"; okf.mkdir()
    (okf / "checkpoint.json").write_text(
        '{"status": "running", "front_id": "corpo-ok"}')
    (okf / "front.json").write_text('{"front_id": "corpo-ok"}')
    (okf / "BRIEF.json").write_text('{"nome": "corpo-outro", "tipo": "corpo"}')
    gigante = root / "doc-gigante"; gigante.mkdir()
    (gigante / "checkpoint.json").write_text(json.dumps(
        {"status": "running", "front_id": "doc-gigante",
         "enchimento": "x" * 400000}))
    doc = auditar(root, agora=1_800_000_000.0)
    por_nome = {v["frente"]: v for v in doc["vivas"]}
    check("auditoria_eco_limitado_2o",
          len(json.dumps(doc)) < 30000
          and max(len(k) for k in doc["status_checkpoint"]) <= 64
          and len(str(por_nome["viva-a"]["tipo_brief"])) <= 64
          and len(str(por_nome["viva-a"]["identidade"]["checkpoint"])) <= 64)
    check("auditoria_brief_divergente_2o",
          por_nome["corpo-ok"]["identidade_divergente"] is True
          and por_nome["corpo-ok"]["identidade"]["brief"] == "corpo-outro")
    check("auditoria_doc_gigante_ilegivel_2o",
          "doc-gigante" not in por_nome
          and any(x["frente"] == "doc-gigante"
                  for x in doc["status_desconhecidos"]))
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    import os as _os2
    for i in range(100):
        a = root / f"estranha-{i}"; a.mkdir()
        (a / "checkpoint.json").write_text('{"status": "Running"}')
        _os2.utime(a, (1_800_000_000.0, 1_800_000_000.0))
    doc = auditar(root, agora=1_800_000_000.0)
    check("auditoria_status_desconhecidos_total_2o",
          len(doc["status_desconhecidos"]) == 40
          and doc["status_desconhecidos_total"] == 100
          and doc["indeterminadas_total"] == 100)
check("snapshot_malformado_deriva_sem_crash_2o",
      comparar_snapshot({"vivas": 42}, {"vivas": []})["deriva"] is True
      and comparar_snapshot({"vivas": ["x"]}, None)["deriva"] is True
      and comparar_snapshot({"vivas": [{}]}, {"vivas": []})["deriva"] is True)
_c = comparar_snapshot({"vivas": [{"frente": "x"}, {"frente": "x"}]},
                       {"vivas": [{"frente": "x"}]})
check("snapshot_duplicada_nao_colapsa_2o",
      _c["deriva"] is True and _c["frentes_duplicadas"] == ["x"]
      and _c["vivas_antes"] == 2)
_snap = lambda vs: {"snapshot_utc": "t", "vivas": vs}  # noqa: E731
_big = lambda st: _snap([{"frente": f"f{i}-" + "x" * 110, "status": st,  # noqa: E731
                          "capacidade_render": "provavel",
                          "adocao": "nenhuma"} for i in range(512)])
_c = comparar_snapshot(_big("running"), _big("aguardando_manual"))
check("snapshot_mudancas_limitadas_com_total_2o",
      _c["mudancas_total"] == 512 and len(_c["mudancas"]) <= 64
      and len(json.dumps(_c)) < 30000)
# --- 2p: status nao-texto crashava auditoria; tetos reais ---
import auditoria_capacidade as _ac2p  # noqa: E402
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    import os as _os3
    for nome, st in [("status-lista", ["running"]),
                     ("status-dict", {"s": "running"}),
                     ("status-bool", True)]:
        a = root / nome; a.mkdir()
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": st, "front_id": nome}))
        _os3.utime(a, (1_800_000_000.0, 1_800_000_000.0))
    viva = root / "viva-ok"; viva.mkdir()
    (viva / "checkpoint.json").write_text(
        '{"status": "running", "front_id": "viva-ok"}')
    (viva / "front.json").write_text('{"front_id": "viva-ok"}')
    doc = auditar(root, agora=1_800_000_000.0)  # 2o: TypeError aqui
    check("auditoria_status_nao_texto_sem_crash_2p",
          doc["frentes_vivas_declaradas"] == 1
          and doc["status_checkpoint"].get("desconhecido") == 3
          and {x["frente"] for x in doc["status_desconhecidos"]}
          == {"status-lista", "status-dict", "status-bool"})
    check("auditoria_status_nao_texto_indeterminada_2p",
          {x["frente"] for x in doc["indeterminadas_sem_checkpoint_mtime_2h"]}
          == {"status-lista", "status-dict", "status-bool"}
          and len(json.dumps(doc)) < 30000)
    check("auditoria_scan_campos_2p",
          doc["vivas"][0]["scan_truncado"] is False
          and doc["vivas"][0]["scan_entradas_examinadas"] >= 2)
with tempfile.TemporaryDirectory() as td:
    root = Path(td); a = root / "viva-gate"; a.mkdir()
    (a / "checkpoint.json").write_text(
        '{"status": "running", "front_id": "viva-gate"}')
    (a / "front.json").write_text('{"front_id": "viva-gate"}')
    with open(a / "gate_cliente.py", "wb") as f:
        f.write(b"x" * (_ac2p.GATE_MAX + 1))
    doc = auditar(root, agora=1_800_000_000.0)
    check("auditoria_gate_gigante_divergente_2p",
          doc["vivas"][0]["adocao"] == "gate_copia_divergente"
          and any("tamanho_acima_do_teto" in h
                  for h in doc["vivas"][0]["gate_hits"]))
_scan_real = _ac2p.SCAN_MAX
try:
    _ac2p.SCAN_MAX = 10
    with tempfile.TemporaryDirectory() as td:
        root = Path(td); a = root / "viva-scan"; a.mkdir()
        (a / "checkpoint.json").write_text(
            '{"status": "running", "front_id": "viva-scan"}')
        (a / "front.json").write_text('{"front_id": "viva-scan"}')
        for i in range(30):
            (a / f"f{i}.md").write_text("godot render\n")
        doc = auditar(root, agora=1_800_000_000.0)
        _v = doc["vivas"][0]
    check("auditoria_scan_truncado_sinalizado_2p",
          _v["scan_truncado"] is True
          and _v["scan_entradas_examinadas"] == 10)
finally:
    _ac2p.SCAN_MAX = _scan_real
_c = comparar_snapshot(
    {"vivas": [{"frente": f"f{i}"} for i in range(_ac2p.VIVAS_MAX + 1)]},
    {"vivas": [{"frente": f"f{i}"} for i in range(_ac2p.VIVAS_MAX + 1)]})
check("snapshot_acima_do_teto_deriva_2p",
      _c["deriva"] is True
      and "vivas_acima_do_teto" in _c["snapshot_malformado"]
      and _c["vivas_antes"] == _ac2p.VIVAS_MAX + 1
      and len(json.dumps(_c)) < 30000)
class _SnapEvil(dict):
    def get(self, *a): raise RuntimeError("evil")
check("snapshot_subclasse_dict_deriva_sem_crash_2p",
      comparar_snapshot(_SnapEvil(vivas=[]), {"vivas": []})["deriva"] is True)
check("tetos_2p_valores",
      _ac2p.GATE_MAX == 1_000_000 and _ac2p.SCAN_MAX == 2000
      and _ac2p.VIVAS_MAX == 4096
      and (SCRATCH / "infra-render-slot-rollback-fencing-2g-2026-12-14"
           / "gate_cliente.py").stat().st_size < _ac2p.GATE_MAX)
# --- 2q: JSON estrito, scan incompleto, flip de scan, JSON seguro ---
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    casos = {
        "dup-a": b'{"status":"running","status":"done","front_id":"x"}',
        "dup-b": b'{"status":"done","status":"running","front_id":"x"}',
        "utf8": b'{"status":"run\xffning","front_id":"a\xff"}',
        "nan": b'{"status":"running","front_id":"a","x":NaN}',
        "inf": b'{"status":"running","front_id":"a","x":-Infinity}',
        "bigfloat": b'{"status":"running","front_id":"a","x":1e999}',
        "surr": b'{"status":"running","front_id":"a\\ud800x"}',
    }
    for nome, raw in casos.items():
        a = root / nome; a.mkdir()
        (a / "checkpoint.json").write_bytes(raw)
        (a / "front.json").write_text('{"front_id": "x"}')
    okf = root / "corpo-ok"; okf.mkdir()
    (okf / "checkpoint.json").write_text(json.dumps(
        {"status": "running", "front_id": "corpo-ok",
         "nota": "valido \u00e9", "duracao_s": 1.5}))
    (okf / "front.json").write_text('{"front_id": "corpo-ok"}')
    (okf / "BRIEF.json").write_text('{"nome": "corpo-ok", "tipo": "corpo"}')
    doc = auditar(root, agora=1_800_000_000.0)
    check("auditoria_json_chave_duplicada_ilegivel_2q",
          doc["status_desconhecidos_total"] == len(casos)
          and {x["frente"] for x in doc["status_desconhecidos"]}
          == set(casos))
    check("auditoria_json_valido_continua_viva_2q",
          doc["frentes_vivas_declaradas"] == 1
          and doc["vivas"][0]["frente"] == "corpo-ok"
          and doc["vivas"][0]["identidade_divergente"] is False
          and doc["vivas"][0]["scan_incompleto"] is False)
with tempfile.TemporaryDirectory() as td:
    root = Path(td); a = root / "viva-grande"; a.mkdir()
    (a / "checkpoint.json").write_text(
        '{"status": "running", "front_id": "viva-grande"}')
    (a / "front.json").write_text('{"front_id": "viva-grande"}')
    (a / "render.py").write_text(
        "#" + "x" * (_ac2p.DOC_MAX + 10) +
        "\nimport subprocess\nsubprocess.run(['godot','--headless'])\n")
    (a / "notas.md").write_text(
        "x" * (_ac2p.DOC_MAX + 10) + f"\nack-gate 2g {GATE_SHA256}\n")
    doc = auditar(root, agora=1_800_000_000.0)
    _v = doc["vivas"][0]
    check("auditoria_scan_incompleto_sinalizado_2q",
          _v["scan_incompleto"] is True
          and _v["scan_nao_examinados_total"] == 2
          and _v["scan_nao_examinados"] == ["notas.md", "render.py"]
          and doc["vivas_scan_incompleto_total"] == 1
          and doc["vivas_scan_truncado_total"] == 0)
_vq = _snap_completo({"vivas": [
    {"frente": "x", "status": "running", "scan_truncado": False,
     "scan_incompleto": False}]})
import copy as _copy_q
_vq_t = _copy_q.deepcopy(_vq); _vq_t["vivas"][0]["scan_truncado"] = True
_vq_i = _copy_q.deepcopy(_vq); _vq_i["vivas"][0]["scan_incompleto"] = True
check("snapshot_scan_truncado_flip_deriva_2q",
      comparar_snapshot(_vq, _vq_t)["deriva"] is True)
check("snapshot_scan_incompleto_flip_deriva_2q",
      comparar_snapshot(_vq, _vq_i)["deriva"] is True
      and comparar_snapshot(_vq, _copy_q.deepcopy(_vq))
      ["deriva"] is False)
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    import os as _os4
    b = root / _os4.fsdecode(b"frente-\xff"); b.mkdir()
    (b / "checkpoint.json").write_text(
        '{"status":"running","front_id":"x"}')
    (b / "front.json").write_text('{"front_id": "x"}')
    doc = auditar(root, agora=1_800_000_000.0)
    _txt = json.dumps(doc, ensure_ascii=False)
    _txt.encode("utf-8")  # 2p: UnicodeEncodeError aqui
    check("auditoria_dir_bytes_invalidos_json_seguro_2q",
          doc["frentes_vivas_declaradas"] == 1 and len(_txt) < 30000)
# --- 2r: scan de codigo oculto, symlink, auto-evidencia, total ---
import os as _os5
_spawn2r = "import subprocess\nsubprocess.run(['godot','--headless'])\n"
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    casos2r = {"profunda": ("a/b/c/render.py", _spawn2r),
               "poda-out": ("out/render.py", _spawn2r),
               "poda-resultados": ("resultados/render.py", _spawn2r),
               "maiuscula": ("render.PY", _spawn2r),
               "sem-ext": ("render", "#!/bin/sh\ngodot --headless\n"),
               "gdscript": ("main.gd",
                            "func _ready(): OS.execute('godot',[])\n")}
    for nome, (rel, txt) in casos2r.items():
        a = root / nome; (a / rel).parent.mkdir(parents=True)
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": nome}))
        (a / "front.json").write_text(json.dumps({"front_id": nome}))
        (a / rel).write_text(txt)
    _os5.chmod(root / "sem-ext/render", 0o755)
    # doc em poda com sha do gate NAO fabrica adocao (auto-evidencia)
    a = root / "autoevidencia"; (a / "resultados").mkdir(parents=True)
    (a / "checkpoint.json").write_text(
        '{"status": "running", "front_id": "autoevidencia"}')
    (a / "front.json").write_text('{"front_id": "autoevidencia"}')
    (a / "resultados/auditoria.json").write_text(
        json.dumps({"sha": GATE_SHA256, "ack": "ack-gate 2g"}))
    # .gd sem spawn = projeto Godot (possivel, nao sem_evidencia)
    a = root / "projeto-gd"; a.mkdir()
    (a / "checkpoint.json").write_text(
        '{"status": "running", "front_id": "projeto-gd"}')
    (a / "front.json").write_text('{"front_id": "projeto-gd"}')
    (a / "main.gd").write_text("extends Node\n")
    (a / "project.godot").write_text("[application]\n")
    doc = auditar(root, agora=1_800_000_000.0)
    _por = {v["frente"]: v for v in doc["vivas"]}
    check("auditoria_scan_codigo_oculto_provavel_2r",
          all(_por[n]["capacidade_render"] == "provavel"
              and _por[n]["scan_incompleto"] is False for n in casos2r))
    check("auditoria_doc_poda_sem_autoevidencia_2r",
          _por["autoevidencia"]["adocao"] == "nenhuma"
          and _por["autoevidencia"]["capacidade_render"]
          == "sem_evidencia")
    check("auditoria_projeto_godot_possivel_2r",
          _por["projeto-gd"]["capacidade_render"] == "possivel")
with tempfile.TemporaryDirectory() as td:
    root = Path(td); a = root / "linkdir"; a.mkdir()
    (a / "checkpoint.json").write_text(
        '{"status": "running", "front_id": "linkdir"}')
    (a / "front.json").write_text('{"front_id": "linkdir"}')
    alvo = root / "alvo-fora"; alvo.mkdir()
    (alvo / "render.py").write_text(_spawn2r)
    (a / "codigo").symlink_to(alvo, target_is_directory=True)
    (a / "quebrado.py").symlink_to(root / "nao-existe.py")
    doc = auditar(root, agora=1_800_000_000.0)
    _v = doc["vivas"][0]
    check("auditoria_symlink_scan_incompleto_2r",
          _v["scan_incompleto"] is True
          and _v["scan_nao_examinados_total"] == 2
          and doc["vivas_scan_incompleto_total"] == 1)
_v2r = _snap_completo({"vivas": [
    {"frente": "x", "status": "running", "scan_incompleto": True,
     "scan_nao_examinados_total": 33}]})
_v2r_m = _copy_q.deepcopy(_v2r)
_v2r_m["vivas"][0]["scan_nao_examinados_total"] = 34
check("snapshot_scan_total_mudanca_deriva_2r",
      comparar_snapshot(_v2r, _v2r_m)["deriva"] is True
      and comparar_snapshot(_v2r, _copy_q.deepcopy(_v2r))
      ["deriva"] is False
      and comparar_snapshot(_v2r, _v2r_m)["mudancas"][0]["antes"] == 33)
check("deriva_casos_2ac_total",
      ensaio_deriva.rodar()["total_casos"] == 147)
# --- 2s: shebang/extensoes, oculta, recencia, deriva topo/campos ---
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    casos2s = {"shebang-txt": ("render.txt",
                               "#!/usr/bin/env python3\n" + _spawn2r),
               "shebang-bak": ("render.py.bak",
                               "#!/bin/sh\ngodot --headless\n"),
               "pyw": ("render.pyw", _spawn2r),
               "js": ("render.js",
                      "require('child_process').exec('godot --headless')\n"),
               "makefile": ("Makefile", "render:\n\tgodot --headless\n")}
    for nome, (rel, txt) in casos2s.items():
        a = root / nome; a.mkdir()
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": nome}))
        (a / "front.json").write_text(json.dumps({"front_id": nome}))
        (a / rel).write_text(txt)
    _os5.chmod(root / "shebang-txt/render.txt", 0o755)
    _os5.chmod(root / "shebang-bak/render.py.bak", 0o755)
    # executavel binario sem shebang nao vira codigo nem incompleto
    a = root / "binario"; a.mkdir()
    (a / "checkpoint.json").write_text(
        '{"status": "running", "front_id": "binario"}')
    (a / "front.json").write_text('{"front_id": "binario"}')
    (a / "render.bin").write_bytes(b"\x7fELF godot --headless")
    _os5.chmod(a / "render.bin", 0o755)
    a = root / "cena"; a.mkdir()
    (a / "checkpoint.json").write_text(
        '{"status": "running", "front_id": "cena"}')
    (a / "front.json").write_text('{"front_id": "cena"}')
    (a / "main.tscn").write_text("[gd_scene]\n")
    a = root / ".oculta"; a.mkdir()
    (a / "checkpoint.json").write_text(
        '{"status": "running", "front_id": "oculta"}')
    (a / "front.json").write_text('{"front_id": "oculta"}')
    (a / "render.py").write_text(_spawn2r)
    doc = auditar(root, agora=1_800_000_000.0)
    _por = {v["frente"]: v for v in doc["vivas"]}
    check("auditoria_scan_shebang_extensoes_provavel_2s",
          all(_por[n]["capacidade_render"] == "provavel"
              and _por[n]["scan_incompleto"] is False for n in casos2s))
    check("auditoria_binario_sem_shebang_incompleto_2w",
          _por["binario"]["capacidade_render"] == "sem_evidencia"
          and _por["binario"]["scan_incompleto"] is True)
    check("auditoria_cena_tscn_possivel_2s",
          _por["cena"]["capacidade_render"] == "possivel")
    check("auditoria_frente_oculta_no_roster_2s",
          _por[".oculta"]["capacidade_render"] == "provavel")
with tempfile.TemporaryDirectory() as td:
    root = Path(td); agora = 1_800_000_000.0
    a = root / "indet"; a.mkdir()
    (a / "checkpoint.json").write_text('{"status": "???", "front_id": "i"}')
    _os5.utime(a, (agora - 10 * 3600, agora - 10 * 3600))
    _os5.utime(a / "checkpoint.json", (agora - 60, agora - 60))
    doc = auditar(root, agora=agora)
    check("auditoria_indeterminada_recencia_checkpoint_2s",
          doc["indeterminadas_total"] == 1
          and doc["indeterminadas_sem_checkpoint_mtime_2h"][0]["frente"]
          == "indet")
_base2s = _snap_completo({"vivas": [{"frente": "x", "status": "running",
                      "scan_nao_examinados": ["z.py"],
                      "identidade": {"dir": "x", "brief": "x"}}],
           "indeterminadas_total": 0, "store_real_existe": False,
           "frentes_vivas_declaradas": 1})
import copy as _copy2s
_atu2s = _copy2s.deepcopy(_base2s); _atu2s["indeterminadas_total"] = 1
check("snapshot_indeterminada_nova_deriva_2s",
      comparar_snapshot(_base2s, _atu2s)["deriva"] is True
      and comparar_snapshot(_base2s, _copy2s.deepcopy(_base2s))["deriva"]
      is False)
_atu2s = _copy2s.deepcopy(_base2s)
_atu2s["frentes_vivas_declaradas"] = 19
check("snapshot_declaradas_diverge_malformado_2s",
      "declaradas_diverge_da_lista" in
      comparar_snapshot(_base2s, _atu2s)["snapshot_malformado"])
_atu2s = _copy2s.deepcopy(_base2s)
_atu2s["vivas"][0]["scan_nao_examinados"] = ["a.py"]
_atu2s["vivas"][0]["identidade"]["brief"] = "y"
_c2s = comparar_snapshot(_base2s, _atu2s)
check("snapshot_exemplos_identidade_deriva_2s",
      _c2s["deriva"] is True and _c2s["mudancas_total"] == 2
      and len(json.dumps(_c2s)) < 30000)
# --- 2t: codigo/config fora da lista, UTF-16, prefixo, recencia, listas ---
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    casos2t = {"go": ("render.go", 'import "os/exec"\n'
                      'exec.Command("godot","--headless")\n'),
               "rs": ("render.rs", 'Command::new("godot")'
                      '.arg("--headless")\n'),
               "ipynb": ("render.ipynb",
                         json.dumps({"cells": [{"source": _spawn2r}]})),
               "yml": (".github/workflows/render.yml",
                       "- run: godot --headless\n"),
               "dockerfile": ("Dockerfile", "RUN godot --headless\n"),
               "cmake": ("CMakeLists.txt",
                         "execute_process(COMMAND godot --headless)\n"),
               "toml": ("Taskfile.toml", "cmd='godot --headless'\n"),
               "pyz": ("render.pyz", _spawn2r)}
    for nome, (rel, txt) in casos2t.items():
        a = root / nome; (a / rel).parent.mkdir(parents=True, exist_ok=True)
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": nome}))
        (a / "front.json").write_text(json.dumps({"front_id": nome}))
        (a / rel).write_text(txt)
    a = root / "utf16"; a.mkdir()
    (a / "checkpoint.json").write_text(
        '{"status": "running", "front_id": "utf16"}')
    (a / "front.json").write_text('{"front_id": "utf16"}')
    (a / "render.ps1").write_bytes(
        "Start-Process godot --headless\n".encode("utf-16"))
    (a / "render2.ps1").write_bytes(
        "Start-Process godot --headless\n".encode("utf-16-le"))
    a = root / "infra-render-slot-falsa-viva"; a.mkdir()
    (a / "checkpoint.json").write_text(json.dumps(
        {"status": "running", "front_id": "infra-render-slot-falsa-viva"}))
    (a / "front.json").write_text(json.dumps(
        {"front_id": "infra-render-slot-falsa-viva"}))
    (a / "render.py").write_text(_spawn2r)
    doc = auditar(root, agora=1_800_000_000.0)
    _por = {v["frente"]: v for v in doc["vivas"]}
    check("auditoria_scan_codigo_config_provavel_2t",
          all(_por[n]["capacidade_render"] == "provavel"
              and _por[n]["scan_incompleto"] is False for n in casos2t))
    check("auditoria_scan_utf16_provavel_2t",
          _por["utf16"]["capacidade_render"] == "provavel")
    check("auditoria_frente_prefixo_slot_no_roster_2t",
          _por["infra-render-slot-falsa-viva"]["capacidade_render"]
          == "provavel")
with tempfile.TemporaryDirectory() as td:
    root = Path(td); agora = 1_800_000_000.0
    a = root / "indet-codigo"; a.mkdir()
    (a / "checkpoint.json").write_text(
        '{"status": "???", "front_id": "indet-codigo"}')
    (a / "render.py").write_text(_spawn2r)
    for _p, _t in ((a, agora - 10 * 3600),
                   (a / "checkpoint.json", agora - 10 * 3600),
                   (a / "render.py", agora - 60)):
        _os5.utime(_p, (_t, _t))
    doc = auditar(root, agora=agora)
    check("auditoria_indeterminada_recencia_codigo_raiz_2t",
          doc["indeterminadas_total"] == 1
          and doc["indeterminadas_sem_checkpoint_mtime_2h"][0]["frente"]
          == "indet-codigo")
_base2t = _snap_completo({"vivas": [{"frente": "x", "status": "running",
                      "capacidade_render": "provavel",
                      "front_id_canonico": "x"}],
           "frentes_vivas_declaradas": 1, "indeterminadas_total": 1,
           "indeterminadas_sem_checkpoint_mtime_2h": [{"frente": "a"}],
           "status_desconhecidos_total": 1,
           "status_desconhecidos": [{"frente": "a"}],
           "identidades_duplicadas_total": 0,
           "identidades_duplicadas": [],
           "capacidade_resumo": {"provavel": 1}, "total_dirs": 5})
_atu2t = _copy2s.deepcopy(_base2t)
_atu2t["indeterminadas_sem_checkpoint_mtime_2h"] = [{"frente": "b"}]
_atu2t["status_desconhecidos"] = [{"frente": "b"}]
_atu2t["identidades_duplicadas"] = ["fid-b"]
_atu2t["capacidade_resumo"] = {"sem_evidencia": 1}
_atu2t["total_dirs"] = 6
_c2t = comparar_snapshot(_base2t, _atu2t)
check("snapshot_listas_topo_membros_trocados_deriva_2t",
      _c2t["deriva"] is True and _c2t["mudancas_total"] == 5
      and comparar_snapshot(_base2t, _copy2s.deepcopy(_base2t))["deriva"]
      is False and len(json.dumps(_c2t)) < 30000)
_atu2t = _copy2s.deepcopy(_base2t); _atu2t["status_desconhecidos"] = "lixo"
check("snapshot_lista_topo_malformada_2t",
      "status_desconhecidos_malformado" in
      comparar_snapshot(_base2t, _atu2t)["snapshot_malformado"])

# --- 2u: UTF-32/binario/symlink-fora, variante/zumbi/aninhado, consistencia ---
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    casos2u = {"utf32le": ("render.ps1", "Start-Process godot --headless\n".encode("utf-32-le")),
               "pycache-fonte": ("__pycache__/render.py", _spawn2r),
               "html": ("render.html", "<script>require('child_process').exec('godot --headless')</script>"),
               "packagejson": ("package.json", '{"scripts":{"r":"godot --headless"}}')}
    for nome, (rel, txt) in casos2u.items():
        a = root / nome; (a / rel).parent.mkdir(parents=True, exist_ok=True)
        (a / "checkpoint.json").write_text(json.dumps({"status": "running", "front_id": nome}))
        (a / "front.json").write_text(json.dumps({"front_id": nome}))
        (a / rel).write_bytes(txt if isinstance(txt, bytes) else txt.encode())
    for nome, rel in (("sourceless", "render.pyc"), ("extso", "render.so")):
        a = root / nome; a.mkdir()
        (a / "checkpoint.json").write_text(json.dumps({"status": "running", "front_id": nome}))
        (a / "front.json").write_text(json.dumps({"front_id": nome}))
        (a / rel).write_bytes(b"\x00godot")
    a = root / "linkfora"; a.mkdir()
    (a / "checkpoint.json").write_text('{"status": "running", "front_id": "linkfora"}')
    (a / "front.json").write_text('{"front_id": "linkfora"}')
    (a / "link.txt").symlink_to("/etc/hostname")
    doc = auditar(root, agora=1_800_000_000.0)
    _por = {v["frente"]: v for v in doc["vivas"]}
    check("auditoria_scan_utf32_pycache_html_package_provavel_2u",
          all(_por[n]["capacidade_render"] == "provavel"
              and _por[n]["scan_incompleto"] is False for n in casos2u))
    check("auditoria_scan_binario_symlink_fora_incompleto_2u",
          all(_por[n]["scan_incompleto"] is True
              for n in ("sourceless", "extso", "linkfora")))
with tempfile.TemporaryDirectory() as td:
    root = Path(td); agora = 1_800_000_000.0
    b = root / "caixa"; b.mkdir()
    (b / "CHECKPOINT.json").write_text('{"status":"running","front_id":"caixa"}')
    (b / "render.py").write_text(_spawn2r)
    for _e in [b] + list(b.iterdir()):
        _os5.utime(_e, (agora - 60, agora - 60))
    d = root / "zumbi"; d.mkdir()
    (d / "checkpoint.json").write_text('{"status":"done","front_id":"zumbi"}')
    (d / "render.py").write_text(_spawn2r)
    _os5.utime(d / "checkpoint.json", (agora - 3600, agora - 3600))
    _os5.utime(d / "render.py", (agora - 60, agora - 60))
    e = root / "grupo" / "aninhada"; e.mkdir(parents=True)
    (e / "checkpoint.json").write_text('{"status":"running","front_id":"aninhada"}')
    _os5.utime(e / "checkpoint.json", (agora - 60, agora - 60))
    _os5.utime(root / "grupo", (agora - 10 * 3600, agora - 10 * 3600))
    doc = auditar(root, agora=agora)
    _ind = {x["frente"]: x["motivo"] for x in doc["indeterminadas_sem_checkpoint_mtime_2h"]}
    check("auditoria_variante_zumbi_aninhado_indeterminadas_2u",
          _ind.get("caixa") == "checkpoint_variante_ou_quebrado"
          and _ind.get("zumbi") == "done_com_atividade_posterior"
          and _ind.get("grupo/aninhada") == "checkpoint_aninhado_running"
          and doc["frentes_vivas_declaradas"] == 0)
_base2u = _snap_completo({"vivas": [{"frente": "x", "status": "running",
                      "capacidade_render": "provavel", "adocao": "nenhuma",
                      "scan_truncado": False, "scan_incompleto": False,
                      "scan_entradas_examinadas": 10}],
           "frentes_vivas_declaradas": 1, "capacidade_resumo": {"provavel": 1},
           "adocao_resumo": {"nenhuma": 1}, "adocao_gate_2g_evidencia": "0/1",
           "status_checkpoint": {"running": 1, "done": 2}, "total_dirs": 3,
           "somente_leitura": True, "enviou_steer": False, "scratch": "/a"})
check("snapshot_consistente_sem_deriva_2u",
      comparar_snapshot(_base2u, _copy2s.deepcopy(_base2u))["deriva"] is False)
_atu2u = _copy2s.deepcopy(_base2u); _atu2u["capacidade_resumo"] = {"provavel": 99}
check("snapshot_resumo_inconsistente_malformado_2u",
      "capacidade_resumo_inconsistente" in
      comparar_snapshot(_base2u, _atu2u)["snapshot_malformado"])
_atu2u = _copy2s.deepcopy(_base2u); _atu2u["enviou_steer"] = True
check("snapshot_flag_violada_malformado_2u",
      "flag_enviou_steer" in
      comparar_snapshot(_base2u, _atu2u)["snapshot_malformado"])
_atu2u = _copy2s.deepcopy(_base2u); _atu2u["scratch"] = "/b"
_atu2u["vivas"][0]["scan_entradas_examinadas"] = 11
check("snapshot_scratch_scan_entradas_deriva_2u",
      comparar_snapshot(_base2u, _atu2u)["deriva"] is True
      and comparar_snapshot(_base2u, _atu2u)["mudancas_total"] == 2)

# --- 2v: alias/hardlink/poda-caixa, executavel/config/binario, fechamento ---
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    for nome in ("alias-poda", "hardlink-poda", "caixa-poda",
                 "desktop", "zipapp", "fifo-py", "done-running"):
        a = root / nome; a.mkdir()
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": nome}))
        (a / "front.json").write_text(json.dumps({"front_id": nome}))
    a = root / "alias-poda"; (a / "resultados").mkdir()
    (a / "resultados" / "auditoria.json").write_text(GATE_SHA256)
    _os5.symlink("resultados/auditoria.json", a / "nota.md")
    a = root / "hardlink-poda"; (a / "resultados").mkdir()
    (a / "resultados" / "auditoria.json").write_text(GATE_SHA256)
    _os5.link(a / "resultados" / "auditoria.json", a / "nota.md")
    a = root / "caixa-poda"; (a / "RESULTADOS").mkdir()
    (a / "RESULTADOS" / "nota.md").write_text(f"ack-gate 2g {GATE_SHA256}")
    (root / "desktop" / "render.desktop").write_text(
        "[Desktop Entry]\nExec=godot --headless\n")
    (root / "zipapp" / "app.zip").write_bytes(b"\x00godot --headless")
    _os5.mkfifo(root / "fifo-py" / "render.py")
    (root / "done-running" / "DONE").write_text("{}")
    _os5.symlink("nao-existe", root / ".slot-exclusivo")
    doc = auditar(root, agora=1_800_000_000.0)
    _por = {v["frente"]: v for v in doc["vivas"]}
    check("auditoria_alias_hardlink_poda_sem_adocao_2v",
          all(_por[n]["adocao"] == "nenhuma"
              for n in ("alias-poda", "hardlink-poda", "caixa-poda"))
          and _por["alias-poda"]["scan_incompleto"] is True
          and _por["hardlink-poda"]["scan_incompleto"] is True)
    check("auditoria_desktop_provavel_zip_fifo_incompleto_2v",
          _por["desktop"]["capacidade_render"] == "provavel"
          and _por["desktop"]["evidencia_forte_total"] == 1
          and _por["zipapp"]["scan_incompleto"] is True
          and _por["fifo-py"]["scan_incompleto"] is True)
    check("auditoria_done_running_store_quebrado_2v",
          _por["done-running"]["done_presente"] is True
          and doc["store_real_existe"] is True
          and doc["store_real_eh_dir"] is False)
_base2v = _snap_completo({"vivas": [{"frente": "x", "status": "running",
                      "capacidade_render": "sem_evidencia",
                      "adocao": "nenhuma", "front_id_canonico": "x",
                      "identidade_divergente": False,
                      "scan_truncado": False, "scan_incompleto": False,
                      "scan_nao_examinados_total": 0,
                      "scan_nao_examinados": [], "evidencia_forte": [],
                      "evidencia_forte_total": 0, "gate_hits": [],
                      "gate_hits_total": 0, "done_presente": False}],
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
check("snapshot_fecha_com_vivas_sem_deriva_2v",
      comparar_snapshot(_base2v, _copy2s.deepcopy(_base2v))["deriva"]
      is False)
_atu2v = _copy2s.deepcopy(_base2v)
_atu2v["capacidade_resumo"] = {"provavel": 1}
_atu2v["status_checkpoint"] = {"done": 5}
_c2v = comparar_snapshot(_base2v, _atu2v)
check("snapshot_resumo_status_nao_fecha_malformado_2v",
      "capacidade_resumo_nao_fecha_vivas" in _c2v["snapshot_malformado"]
      and "status_checkpoint_nao_fecha_vivas"
      in _c2v["snapshot_malformado"] and _c2v["deriva"] is True)
_atu2v = _copy2s.deepcopy(_base2v)
_atu2v["vivas"][0]["evidencia_forte_total"] = 6
check("snapshot_forte_total_inconsistente_2v",
      "evidencia_forte_total_inconsistente" in
      comparar_snapshot(_base2v, _atu2v)["snapshot_malformado"])
# dir ilegivel via onerror simulado (root ignora chmod 000)
import auditoria_capacidade as _aud2v
_walk_real = _aud2v.os.walk
def _walk_ilegivel(top, topdown=True, followlinks=False, onerror=None):
    if onerror is not None:
        _e = PermissionError(13, "denied"); _e.filename = str(top)
        onerror(_e)
    yield (str(top), [], [])
_aud2v.os.walk = _walk_ilegivel
try:
    with tempfile.TemporaryDirectory() as td:
        _scan = _aud2v._scan_frente(Path(td))
finally:
    _aud2v.os.walk = _walk_real
check("scan_dir_ilegivel_incompleto_2v",
      _scan["scan_incompleto"] is True
      and any("ilegivel" in x for x in _scan["scan_nao_examinados"]))

# --- 2w: sufixo duplo/binario/doc, spawn indireto, campos, profundo ---
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    casos2w = {"py-txt": ("render.py.txt", _spawn2r),
               "sh-bak": ("render.sh.bak", "godot --headless\n"),
               "shell-direto": ("x.sh", "#!/bin/sh\ngodot --path .\n"),
               "py-popen": ("x.py", "import os\nos.popen('godot .')\n"),
               "shebang-bom": ("render.txt",
                               "\ufeff#!/bin/sh\ngodot --headless\n")}
    for nome, (rel, txt) in casos2w.items():
        a = root / nome; a.mkdir()
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": nome}))
        (a / "front.json").write_text(json.dumps({"front_id": nome}))
        (a / rel).write_text(txt)
    for nome, rel in (("pkl", "modelo.pkl"), ("so1", "libx.so.1")):
        a = root / nome; a.mkdir()
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": nome}))
        (a / "front.json").write_text(json.dumps({"front_id": nome}))
        (a / rel).write_bytes(b"\x00godot")
    a = root / "ofuscado"; a.mkdir()
    (a / "checkpoint.json").write_text(
        '{"status": "running", "front_id": "ofuscado"}')
    (a / "front.json").write_text('{"front_id": "ofuscado"}')
    (a / "x.py").write_text(
        "import base64\nexec(base64.b64decode('aW1wb3J0'))\n")
    doc = auditar(root, agora=1_800_000_000.0)
    _por = {v["frente"]: v for v in doc["vivas"]}
    check("auditoria_sufixo_duplo_spawn_indireto_provavel_2w",
          all(_por[n]["capacidade_render"] == "provavel"
              and _por[n]["scan_incompleto"] is False for n in casos2w))
    check("auditoria_binario_ofuscado_incompleto_2w",
          all(_por[n]["scan_incompleto"] is True
              for n in ("pkl", "so1", "ofuscado")))
check("snapshot_vazio_pelado_malformado_2w",
      comparar_snapshot({}, {})["deriva"] is True
      and comparar_snapshot({"vivas": [{"frente": "x"}]},
                            {"vivas": [{"frente": "x"}]}
                            )["snapshot_malformado"])
with tempfile.TemporaryDirectory() as td:
    root = Path(td); agora = 1_800_000_000.0
    a = root / "zumbi-profundo"; (a / "scripts").mkdir(parents=True)
    (a / "checkpoint.json").write_text(
        '{"status":"done","front_id":"zumbi-profundo"}')
    (a / "scripts" / "render.py").write_text(_spawn2r)
    _os5.utime(a / "checkpoint.json", (agora - 3600, agora - 3600))
    _os5.utime(a / "scripts" / "render.py", (agora - 60, agora - 60))
    _os5.utime(a / "scripts", (agora - 3600, agora - 3600))
    _os5.utime(a, (agora - 3600, agora - 3600))
    e = root / "grupo" / "sub" / "aninhada2"; e.mkdir(parents=True)
    (e / "checkpoint.json").write_text(
        '{"status":"running","front_id":"aninhada2"}')
    _os5.utime(e / "checkpoint.json", (agora - 60, agora - 60))
    _os5.utime(root / "grupo", (agora - 36000, agora - 36000))
    s = root / ".SLOT-EXCLUSIVO"; s.mkdir()
    _os5.utime(s, (agora - 36000, agora - 36000))
    doc = auditar(root, agora=agora)
    _ind = {x["frente"]: x["motivo"] for x in
            doc["indeterminadas_sem_checkpoint_mtime_2h"]}
    check("auditoria_profundo_aninhado2_store_variante_2w",
          _ind.get("zumbi-profundo") == "done_com_atividade_posterior"
          and _ind.get("grupo/sub/aninhada2")
          == "checkpoint_aninhado_running"
          and doc["store_variante_presente"] is True)
# --- 2x: sem-extensao/web, ofuscado/spawn, snapshot, nivel3 ---
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    casos2x = {"sem-ext": ("render", "godot --headless\n"),
               "jsx": ("render.jsx", "execSync('godot --headless')\n"),
               "pipfile": ("Pipfile", "[scripts]\nr='godot --headless'\n"),
               "doc-profundo": ("a/b/c/d/render.txt",
                                "godot --headless\n"),
               "multi": ("x.py", "from multiprocessing import Process\n"
                         "# godot\nProcess(target=m).start()\n")}
    for nome, (rel, txt) in casos2x.items():
        a = root / nome; a.mkdir()
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": nome}))
        (a / "front.json").write_text(json.dumps({"front_id": nome}))
        _f = a / rel; _f.parent.mkdir(parents=True, exist_ok=True)
        _f.write_text(txt)
    for nome, rel, txt in (("pck", "jogo.pck", None),
                           ("ofusc-zlib", "x.py",
                            "import zlib\nexec(zlib.decompress(b'x'))\n"),
                           ("ofusc-godot", "x.py",
                            "import base64\n"
                            "exec(base64.b64decode('eA==')) # godot\n")):
        a = root / nome; a.mkdir()
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": nome}))
        (a / "front.json").write_text(json.dumps({"front_id": nome}))
        if txt is None:
            (a / rel).write_bytes(b"\x00godot")
        else:
            (a / rel).write_text(txt)
    doc = auditar(root, agora=1_800_000_000.0)
    _por = {v["frente"]: v for v in doc["vivas"]}
    check("auditoria_sem_extensao_web_doc_profundo_provavel_2x",
          all(_por[n]["capacidade_render"] == "provavel"
              for n in casos2x))
    check("auditoria_pck_ofuscado_incompleto_2x",
          all(_por[n]["scan_incompleto"] is True
              for n in ("pck", "ofusc-zlib", "ofusc-godot")))
_s2x = _snap_completo({"vivas": [{"frente": "x"}]})
del _s2x["vivas"]
check("snapshot_sem_vivas_nao_crasha_deriva_2x",
      comparar_snapshot(_s2x, _s2x)["deriva"] is True)
with tempfile.TemporaryDirectory() as td:
    root = Path(td); agora = 1_800_000_000.0
    a = root / "zumbi3"; (a / "a" / "b").mkdir(parents=True)
    (a / "checkpoint.json").write_text(
        '{"status":"done","front_id":"zumbi3"}')
    (a / "a" / "b" / "x.py").write_text(_spawn2r)
    for _d in (a, a / "a", a / "a" / "b", a / "checkpoint.json"):
        _os5.utime(_d, (agora - 36000, agora - 36000))
    _os5.utime(a / "a" / "b" / "x.py", (agora - 60, agora - 60))
    e = root / "grupo" / "a" / "b" / "aninhada3"; e.mkdir(parents=True)
    (e / "checkpoint.json").write_text(
        '{"status":"running","front_id":"aninhada3"}')
    _os5.utime(e / "checkpoint.json", (agora - 60, agora - 60))
    _os5.utime(root / "grupo", (agora - 36000, agora - 36000))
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
    doc = auditar(root, agora=agora)
    _ind = {x["frente"]: x["motivo"] for x in
            doc["indeterminadas_sem_checkpoint_mtime_2h"]}
    _por = {x["frente"]: x for x in doc["vivas"]}
    check("auditoria_nivel3_aninhado3_store_lock_canonico_2x",
          _ind.get("zumbi3") == "done_com_atividade_posterior"
          and _ind.get("grupo/a/b/aninhada3")
          == "checkpoint_aninhado_running"
          and doc["store_variante_presente"] is True
          and _por["done-md"]["done_presente"] is True
          and _por["Canonico-None"]["identidade_divergente"] is True)
# --- 2y: peek/wrapper, snapshot fechamento, nivel4/store/bak ---
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    casos2y = {"log": ("render.log", "godot --headless\n"),
               "wrapper": ("r.sh", "env FOO=1 godot --path .\n"),
               "dyn": ("r.py", "import importlib\n"
                       "m=importlib.import_module('subprocess')\n"
                       "m.run(['godot'])\n")}
    for nome, (rel, txt) in casos2y.items():
        a = root / nome; a.mkdir()
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": nome}))
        (a / "front.json").write_text(json.dumps({"front_id": nome}))
        (a / rel).write_text(txt)
    a = root / "grande"; a.mkdir()
    (a / "checkpoint.json").write_text(json.dumps(
        {"status": "running", "front_id": "grande"}))
    (a / "front.json").write_text(json.dumps(
        {"front_id": "grande"}))
    (a / "render").write_bytes(b"godot --headless\n" + b"#" * 300010)
    doc = auditar(root, agora=1_800_000_000.0)
    _por = {v["frente"]: v for v in doc["vivas"]}
    check("auditoria_peek_wrapper_dinamico_provavel_2y",
          all(_por[n]["capacidade_render"] == "provavel"
              for n in casos2y))
    check("auditoria_sem_extensao_grande_incompleto_2y",
          _por["grande"]["scan_incompleto"] is True)
import copy as _cp2y
_s2y = _snap_completo({"vivas": [{"frente": "x"}]})
_s2y["vivas"][0].update(front_id_canonico="inventado",
                        identidade_divergente=True)
_s2y.update(identidades_divergentes=[{"frente": "x"}],
            identidades_divergentes_total=1)
check("snapshot_canonico_inventado_deriva_2y",
      comparar_snapshot(_s2y, _cp2y.deepcopy(_s2y))["deriva"] is True)
with tempfile.TemporaryDirectory() as td:
    root = Path(td); agora = 1_800_000_000.0
    a = root / "zumbi4"; (a / "a" / "b" / "c").mkdir(parents=True)
    (a / "checkpoint.json").write_text(
        '{"status":"done","front_id":"zumbi4"}')
    (a / "a" / "b" / "c" / "x.py").write_text(_spawn2r)
    for _d in (a, a / "a", a / "a" / "b", a / "a" / "b" / "c",
               a / "checkpoint.json"):
        _os5.utime(_d, (agora - 36000, agora - 36000))
    _os5.utime(a / "a" / "b" / "c" / "x.py", (agora - 60, agora - 60))
    (root / ".slot-exclusivo_2").mkdir()
    v = root / "viva-bak"; v.mkdir()
    (v / "checkpoint.json").write_text(
        '{"status":"running","front_id":"viva-bak"}')
    (v / "front.json").write_text('{"front_id":"viva-bak"}')
    (v / "checkpoint.json.bak").write_text(
        '{"status":"running","front_id":"outra"}')
    doc = auditar(root, agora=agora)
    _ind = {x["frente"]: x["motivo"] for x in
            doc["indeterminadas_sem_checkpoint_mtime_2h"]}
    _por = {x["frente"]: x for x in doc["vivas"]}
    check("auditoria_nivel4_store_sufixo_bak_2y",
          _ind.get("zumbi4") == "done_com_atividade_posterior"
          and doc["store_variante_presente"] is True
          and ".slot-exclusivo_2" not in _ind
          and _por["viva-bak"]["identidade_divergente"] is True)
# --- 2z: wrapper/keyword, snapshot fechado, nivel5, tilde/store ---
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    casos2z = {"env-puro": "env godot --path .\n",
               "command": "command godot --path .\n",
               "exec": "exec godot --path .\n",
               "taskset": "taskset -c 0 godot --path .\n",
               "consulta": "command -v godot\n"}
    for nome, txt in casos2z.items():
        a = root / nome; a.mkdir()
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": nome}))
        (a / "front.json").write_text(json.dumps({"front_id": nome}))
        (a / "run.sh").write_text(txt)
    b = root / "bin-novos"; b.mkdir()
    (b / "checkpoint.json").write_text(json.dumps(
        {"status": "running", "front_id": "bin-novos"}))
    (b / "front.json").write_text(json.dumps({"front_id": "bin-novos"}))
    (b / "a.scr").write_text("x"); (b / "tex.exr").write_bytes(
        b"x" * 400000)
    doc = auditar(root, agora=1_800_000_000.0)
    _por = {v["frente"]: v for v in doc["vivas"]}
    check("auditoria_wrapper_keyword_binario_2z",
          all(_por[n]["capacidade_render"] == "provavel"
              for n in casos2z if n != "consulta")
          and _por["consulta"]["capacidade_render"] == "possivel"
          and _por["bin-novos"]["scan_incompleto"] is True
          and not any("tex.exr" in x for x in
                      _por["bin-novos"]["scan_nao_examinados"]))
import copy as _cp2z
_s2z = _snap_completo({"vivas": [{"frente": "x"}]})
_m2z = _cp2z.deepcopy(_s2z); _m2z["leitura"] = "GO cordao liga"
_m2z2 = _cp2z.deepcopy(_s2z); _m2z2["cordao_ligado"] = True
check("snapshot_schema_fechado_leitura_2z",
      comparar_snapshot(_s2z, _cp2z.deepcopy(_s2z))["deriva"] is False
      and comparar_snapshot(_m2z, _cp2z.deepcopy(_m2z))["deriva"]
      is True
      and comparar_snapshot(_m2z2, _cp2z.deepcopy(_m2z2))["deriva"]
      is True)
with tempfile.TemporaryDirectory() as td:
    root = Path(td); agora = 1_800_000_000.0
    a = root / "zumbi5"; (a / "a/b/c/d").mkdir(parents=True)
    (a / "checkpoint.json").write_text(
        '{"status":"done","front_id":"zumbi5"}')
    (a / "a/b/c/d/x.py").write_text(_spawn2r)
    for _d in (a, a / "a", a / "a/b", a / "a/b/c", a / "a/b/c/d",
               a / "checkpoint.json"):
        _os5.utime(_d, (agora - 36000,) * 2)
    _os5.utime(a / "a/b/c/d/x.py", (agora - 60,) * 2)
    (root / "slotexclusivo").mkdir()
    v = root / "viva-tilde"; v.mkdir()
    (v / "checkpoint.json").write_text(json.dumps(
        {"status": "running", "front_id": "viva-tilde"}))
    (v / "front.json").write_text(json.dumps(
        {"front_id": "viva-tilde"}))
    (v / "front.json~").write_text('{"front_id":"outra"}')
    (v / "done-2026").write_text("x")
    doc = auditar(root, agora=agora)
    _ind = {x["frente"]: x["motivo"] for x in
            doc["indeterminadas_sem_checkpoint_mtime_2h"]}
    _por = {x["frente"]: x for x in doc["vivas"]}
    check("auditoria_nivel5_tilde_store_2z",
          _ind.get("zumbi5") == "done_com_atividade_posterior"
          and doc["store_variante_presente"] is True
          and "slotexclusivo" not in _por
          and _por["viva-tilde"]["identidade_divergente"] is True
          and _por["viva-tilde"]["done_presente"] is True)
# --- 2aa: operador/wrapper, snapshot fechamento, nivel6, prefixo ---
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    casos2aa = {"op-e": "make && godot --path .\n",
                "atribuicao": "DISPLAY=:0 godot --path .\n",
                "eval": "eval godot --path .\n",
                "flatpak": "flatpak run org.godotengine.Godot\n",
                "consulta": "echo ok; command -v godot\n",
                "mencao": "echo godot\n"}
    for nome, txt in casos2aa.items():
        a = root / nome; a.mkdir()
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": nome}))
        (a / "front.json").write_text(json.dumps({"front_id": nome}))
        (a / "run.sh").write_text(txt)
    b = root / "bin-pequeno"; b.mkdir()
    (b / "checkpoint.json").write_text(json.dumps(
        {"status": "running", "front_id": "bin-pequeno"}))
    (b / "front.json").write_text(json.dumps({"front_id": "bin-pequeno"}))
    (b / "a.msix").write_bytes(b"\x00\x01")
    (b / "midia.opus").write_bytes(b"x" * 400000)
    doc = auditar(root, agora=1_800_000_000.0)
    _por = {v["frente"]: v for v in doc["vivas"]}
    check("auditoria_operador_wrapper_binario_2aa",
          all(_por[n]["capacidade_render"] == "provavel"
              for n in casos2aa if n not in ("consulta", "mencao"))
          and _por["consulta"]["capacidade_render"] == "possivel"
          and _por["mencao"]["capacidade_render"] == "possivel"
          and _por["bin-pequeno"]["scan_incompleto"] is True
          and not any("midia.opus" in x for x in
                      _por["bin-pequeno"]["scan_nao_examinados"]))
import copy as _cp2aa
_s2aa = _snap_completo({"vivas": [{"frente": "x"}]})
_m2aa = _cp2aa.deepcopy(_s2aa)
_m2aa["vivas"][0]["identidade"]["cordao_ligado"] = True
_m2aa2 = _cp2aa.deepcopy(_s2aa); _m2aa2["scratch"] = "scratch"
check("snapshot_fechamento_2aa",
      comparar_snapshot(_s2aa, _cp2aa.deepcopy(_s2aa))["deriva"] is False
      and comparar_snapshot(_m2aa, _cp2aa.deepcopy(_m2aa))["deriva"]
      is True
      and comparar_snapshot(_m2aa2, _cp2aa.deepcopy(_m2aa2))["deriva"]
      is True)
with tempfile.TemporaryDirectory() as td:
    root = Path(td); agora = 1_800_000_000.0
    a = root / "zumbi6"; (a / "a/b/c/d/e").mkdir(parents=True)
    (a / "checkpoint.json").write_text(
        '{"status":"done","front_id":"zumbi6"}')
    (a / "a/b/c/d/e/x.py").write_text(_spawn2r)
    for _d in (a, a / "a", a / "a/b", a / "a/b/c", a / "a/b/c/d",
               a / "a/b/c/d/e", a / "checkpoint.json"):
        _os5.utime(_d, (agora - 36000,) * 2)
    _os5.utime(a / "a/b/c/d/e/x.py", (agora - 60,) * 2)
    (root / "slot-exclusivos").mkdir()
    (root / ".slot").mkdir()
    v = root / "viva-prefixo"; v.mkdir()
    (v / "checkpoint.json").write_text(json.dumps(
        {"status": "running", "front_id": "viva-prefixo"}))
    (v / "front.json").write_text(json.dumps(
        {"front_id": "viva-prefixo"}))
    (v / "xfront.json").write_text('{"front_id":"outra"}')
    (v / "donee").write_text("x")
    doc = auditar(root, agora=agora)
    _ind = {x["frente"]: x["motivo"] for x in
            doc["indeterminadas_sem_checkpoint_mtime_2h"]}
    _por = {x["frente"]: x for x in doc["vivas"]}
    check("auditoria_nivel6_prefixo_store_2aa",
          _ind.get("zumbi6") == "done_com_atividade_posterior"
          and doc["store_variante_presente"] is True
          and "slot-exclusivos" not in _por and ".slot" not in _por
          and _por["viva-prefixo"]["identidade_divergente"] is True
          and _por["viva-prefixo"]["done_presente"] is True)

# --- 2ab: cadeia/launcher, snapshot fechamento, nivel7, truncada ---
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    casos2ab = {"cadeia4": "timeout 5 env X=1 nice stdbuf -oL godot\n",
                "atrib-aspas": 'A="x y" godot\n',
                "timeout-dd": "timeout 5 -- godot\n",
                "parallel": "parallel godot ::: a b\n",
                "nix": "nix run nixpkgs#godot\n",
                "consulta": "echo ok; command -v godot\n",
                "mencao": "echo godot\n"}
    for nome, txt in casos2ab.items():
        a = root / nome; a.mkdir()
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": nome}))
        (a / "front.json").write_text(json.dumps({"front_id": nome}))
        (a / "run.sh").write_text(txt)
    b = root / "bin-pequeno2"; b.mkdir()
    (b / "checkpoint.json").write_text(json.dumps(
        {"status": "running", "front_id": "bin-pequeno2"}))
    (b / "front.json").write_text(json.dumps({"front_id": "bin-pequeno2"}))
    (b / "a.vhd").write_bytes(b"\x00\x01")
    (b / "midia.mpg").write_bytes(b"x" * 400000)
    doc = auditar(root, agora=1_800_000_000.0)
    _por = {v["frente"]: v for v in doc["vivas"]}
    check("auditoria_cadeia_launcher_binario_2ab",
          all(_por[n]["capacidade_render"] == "provavel"
              for n in casos2ab if n not in ("consulta", "mencao"))
          and _por["consulta"]["capacidade_render"] == "possivel"
          and _por["mencao"]["capacidade_render"] == "possivel"
          and _por["bin-pequeno2"]["scan_incompleto"] is True
          and not any("midia.mpg" in x for x in
                      _por["bin-pequeno2"]["scan_nao_examinados"]))
import copy as _cp2ab
_s2ab = _snap_completo({"vivas": [{"frente": "a"}, {"frente": "x"}]})
_m2ab = _cp2ab.deepcopy(_s2ab); _m2ab["vivas"].reverse()
_m2ab2 = _cp2ab.deepcopy(_s2ab); _m2ab2["scratch"] = "/home/../etc"
check("snapshot_fechamento_2ab",
      comparar_snapshot(_s2ab, _cp2ab.deepcopy(_s2ab))["deriva"] is False
      and comparar_snapshot(_m2ab, _cp2ab.deepcopy(_m2ab))["deriva"]
      is True
      and comparar_snapshot(_m2ab2, _cp2ab.deepcopy(_m2ab2))["deriva"]
      is True)
with tempfile.TemporaryDirectory() as td:
    root = Path(td); agora = 1_800_000_000.0
    a = root / "zumbi7"; (a / "a/b/c/d/e/f").mkdir(parents=True)
    (a / "checkpoint.json").write_text(
        '{"status":"done","front_id":"zumbi7"}')
    (a / "a/b/c/d/e/f/x.py").write_text(_spawn2r)
    for _d in (a, a / "a", a / "a/b", a / "a/b/c", a / "a/b/c/d",
               a / "a/b/c/d/e", a / "a/b/c/d/e/f", a / "checkpoint.json"):
        _os5.utime(_d, (agora - 36000,) * 2)
    _os5.utime(a / "a/b/c/d/e/f/x.py", (agora - 60,) * 2)
    (root / "slots").mkdir()
    (root / "slot-exclusiva").mkdir()
    v = root / "viva-truncada"; v.mkdir()
    (v / "checkpoint.json").write_text(json.dumps(
        {"status": "running", "front_id": "viva-truncada"}))
    (v / "front.json").write_text(json.dumps(
        {"front_id": "viva-truncada"}))
    (v / "front.js").write_text('{"front_id":"outra"}')
    (v / "xdone").write_text("x")
    doc = auditar(root, agora=agora)
    _ind = {x["frente"]: x["motivo"] for x in
            doc["indeterminadas_sem_checkpoint_mtime_2h"]}
    _por = {x["frente"]: x for x in doc["vivas"]}
    check("auditoria_nivel7_truncada_store_2ab",
          _ind.get("zumbi7") == "done_com_atividade_posterior"
          and doc["store_variante_presente"] is True
          and "slots" not in _por and "slot-exclusiva" not in _por
          and _por["viva-truncada"]["identidade_divergente"] is True
          and _por["viva-truncada"]["done_presente"] is True)
# --- 2ac: cadeia5/launcher, snapshot fechamento, nivel8, infixo ---
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    casos2ac = {"cadeia5": "timeout 5 env X=1 nice stdbuf -oL nohup godot\n",
                "find-exec": "find . -exec godot {} +\n",
                "runuser": "runuser -u lucas -- godot\n",
                "ssh": "ssh localhost godot\n",
                "kubectl-exec": "kubectl exec pod -- godot\n",
                "consulta": "echo ok; command -v godot\n",
                "mencao": "echo godot\n"}
    for nome, txt in casos2ac.items():
        a = root / nome; a.mkdir()
        (a / "checkpoint.json").write_text(json.dumps(
            {"status": "running", "front_id": nome}))
        (a / "front.json").write_text(json.dumps({"front_id": nome}))
        (a / "run.sh").write_text(txt)
    b = root / "bin-pequeno3"; b.mkdir()
    (b / "checkpoint.json").write_text(json.dumps(
        {"status": "running", "front_id": "bin-pequeno3"}))
    (b / "front.json").write_text(json.dumps({"front_id": "bin-pequeno3"}))
    (b / "a.vdi").write_bytes(b"\x00\x01")
    (b / "legenda.srt").write_bytes(b"x" * 400000)
    doc = auditar(root, agora=1_800_000_000.0)
    _por = {v["frente"]: v for v in doc["vivas"]}
    check("auditoria_cadeia_launcher_binario_2ac",
          all(_por[n]["capacidade_render"] == "provavel"
              for n in casos2ac if n not in ("consulta", "mencao"))
          and _por["consulta"]["capacidade_render"] == "possivel"
          and _por["mencao"]["capacidade_render"] == "possivel"
          and _por["bin-pequeno3"]["scan_incompleto"] is True
          and not any("legenda.srt" in x for x in
                      _por["bin-pequeno3"]["scan_nao_examinados"]))
import copy as _cp2ac
_s2ac = _snap_completo({"vivas": [{"frente": "a"}, {"frente": "x"}]})
_m2ac = _cp2ac.deepcopy(_s2ac); _m2ac["scratch"] = "//home/scratch"
_m2ac2 = _cp2ac.deepcopy(_s2ac)
_m2ac2["snapshot_utc"] = "2026-12-13T00:00:00+00:00"
check("snapshot_fechamento_2ac",
      comparar_snapshot(_s2ac, _cp2ac.deepcopy(_s2ac))["deriva"] is False
      and comparar_snapshot(_m2ac, _cp2ac.deepcopy(_m2ac))["deriva"]
      is True
      and comparar_snapshot(_s2ac, _m2ac2)["deriva"] is True)
with tempfile.TemporaryDirectory() as td:
    root = Path(td); agora = 1_800_000_000.0
    a = root / "zumbi8"; (a / "a/b/c/d/e/f/g").mkdir(parents=True)
    (a / "checkpoint.json").write_text(
        '{"status":"done","front_id":"zumbi8"}')
    (a / "a/b/c/d/e/f/g/x.py").write_text(_spawn2r)
    for _d in (a, a / "a", a / "a/b", a / "a/b/c", a / "a/b/c/d",
               a / "a/b/c/d/e", a / "a/b/c/d/e/f", a / "a/b/c/d/e/f/g",
               a / "checkpoint.json"):
        _os5.utime(_d, (agora - 36000,) * 2)
    _os5.utime(a / "a/b/c/d/e/f/g/x.py", (agora - 60,) * 2)
    (root / "exclusive-slot").mkdir()
    (root / "slot.lock").mkdir()
    v = root / "viva-infixo"; v.mkdir()
    (v / "checkpoint.json").write_text(json.dumps(
        {"status": "running", "front_id": "viva-infixo"}))
    (v / "front.json").write_text(json.dumps(
        {"front_id": "viva-infixo"}))
    (v / "front2.json").write_text('{"front_id":"outra"}')
    (v / "done!").write_text("x")
    doc = auditar(root, agora=agora)
    _ind = {x["frente"]: x["motivo"] for x in
            doc["indeterminadas_sem_checkpoint_mtime_2h"]}
    _por = {x["frente"]: x for x in doc["vivas"]}
    check("auditoria_nivel8_infixo_store_2ac",
          _ind.get("zumbi8") == "done_com_atividade_posterior"
          and doc["store_variante_presente"] is True
          and "exclusive-slot" not in _por
          and "slot.lock" not in _por
          and _por["viva-infixo"]["identidade_divergente"] is True
          and _por["viva-infixo"]["done_presente"] is True)
check("deriva_sha_canonico_2ac",
      ensaio_deriva.rodar()["sha256_canonico"]
      == "5b9c844efe20925e370320bf4d4772f5f5453c153f4345d9d437f909f527985a")
print(f"testes_ack: {len(PASS)}/{len(PASS)} PASS")
for n in PASS:
    print(" PASS", n)
