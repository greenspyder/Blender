#!/usr/bin/env python3
"""Testes 2g offline (relogio falso, store descartavel, sem Godot/cordao).
Negativos centrais: dono zumbi, rollback em exclusivo, rollback em drenagem."""
import json, sys, tempfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from gate_cliente import GateCliente, acionar_rollback

PASS = FAIL = 0
def check(nome, cond, detalhe=""):
    global PASS, FAIL
    if cond: PASS += 1; print(f"PASS {nome}")
    else: FAIL += 1; print(f"FAIL {nome} {detalhe}")

class Relogio:
    def __init__(self): self.t = 1000.0
    def __call__(self): return self.t
    def avanca(self, s): self.t += s

def cenario_exclusivo(d, rel):
    dono = GateCliente(d, "dono", now_fn=rel, classe="infra")
    r = dono.pedir("medicao", 180); assert r["estado"] == "reservado", r
    assert dono.iniciar_drenagem()["ok"]
    rel.avanca(5); dono.heartbeat()
    assert not dono.tentar_exclusivo(0, 0.5)["ok"]  # falta 2a checagem
    rel.avanca(10); dono.heartbeat()
    assert dono.tentar_exclusivo(0, 0.5)["ok"]
    return dono

def main():
    # 1 positivo regressao: sem rollback, exclusivo autoriza
    with tempfile.TemporaryDirectory() as d:
        rel = Relogio(); dono = cenario_exclusivo(d, rel)
        check("positivo_sem_rollback_autoriza", dono.autorizar_medicao()["ok"] is True)
        check("positivo_liberar", dono.liberar()["ok"] is True)

    # 2 rollback CRU em exclusivo: autorizar nega, gate nao-dono abre, latch
    with tempfile.TemporaryDirectory() as d:
        rel = Relogio(); dono = cenario_exclusivo(d, rel); tok = dono.token
        (Path(d)/"ROLLBACK").write_text("cru\n")
        outro = GateCliente(d, "outra", now_fn=rel)
        check("rollback_exclusivo_gate_nao_dono_abre", outro.pode_iniciar_godot()["pode"] is True)
        r = dono.autorizar_medicao()
        check("rollback_exclusivo_autorizar_nega", r["ok"] is False and r["motivo"] == "rollback_fenceia_dono", str(r))
        check("rollback_exclusivo_auto_fence_latch", dono.auto_fenceado and dono.fenceado_por_rollback)
        (Path(d)/"ROLLBACK").unlink()
        check("rollback_removido_nao_ressuscita_mesmo_cliente", dono.autorizar_medicao()["ok"] is False)
        zumbi = GateCliente(d, "dono", now_fn=rel, classe="infra"); zumbi.token = tok
        check("rollback_removido_nao_ressuscita_instancia_nova", zumbi.autorizar_medicao()["ok"] is False)
        check("rollback_removido_heartbeat_token_velho_nega", zumbi.heartbeat()["ok"] is False)
        # proximo ciclo: token maior, nunca reusa
        novo = GateCliente(d, "novo", now_fn=rel, classe="infra")
        r2 = novo.pedir("proximo", 180)
        check("proximo_ciclo_token_maior", r2.get("token", 0) > tok, f"{r2} tok={tok}")

    # 3 rollback em drenagem: tentar_exclusivo e autorizar negam, cordao cai
    with tempfile.TemporaryDirectory() as d:
        rel = Relogio(); dono = GateCliente(d, "dono", now_fn=rel, classe="infra")
        dono.pedir("medicao", 180); dono.iniciar_drenagem()
        outro = GateCliente(d, "outra", now_fn=rel)
        check("drenagem_gate_fechado_antes", outro.pode_iniciar_godot()["pode"] is False)
        (Path(d)/"ROLLBACK").write_text("cru\n")
        rel.avanca(10)
        check("rollback_drenagem_tentar_exclusivo_nega", dono.tentar_exclusivo(0, 0.5)["ok"] is False)
        check("rollback_drenagem_autorizar_nega", dono.autorizar_medicao()["ok"] is False)
        check("rollback_drenagem_gate_abre", outro.pode_iniciar_godot()["pode"] is True)

    # 4 dono zumbi: pausa > renew_deadline, rollback do coordenador, acorda
    with tempfile.TemporaryDirectory() as d:
        rel = Relogio(); dono = cenario_exclusivo(d, rel); tok = dono.token
        rel.avanca(30)  # pausado alem de renew 12s e TTL 20s
        rb = acionar_rollback(d, now_fn=rel)
        check("coordenador_rollback_ok_geracao_avanca", rb["ok"] and rb["maior_token_visto"] == tok + 1, str(rb))
        check("zumbi_acorda_autorizar_nega", dono.autorizar_medicao()["ok"] is False)
        check("zumbi_acorda_heartbeat_nega", dono.heartbeat()["ok"] is False)
        (Path(d)/"ROLLBACK").unlink()
        zumbi = GateCliente(d, "dono", now_fn=rel, classe="infra"); zumbi.token = tok
        check("zumbi_pos_remocao_autorizar_nega", zumbi.autorizar_medicao()["ok"] is False)
        check("zumbi_pos_remocao_registrar_nega", zumbi.registrar_godot(123, 456)["ok"] is False)

    # 5 rollback antes de pedir: nenhum token novo concedido
    with tempfile.TemporaryDirectory() as d:
        rel = Relogio(); (Path(d)/"ROLLBACK").write_text("cru\n")
        g = GateCliente(d, "cedo", now_fn=rel, classe="infra")
        r = g.pedir("cedo", 180)
        check("rollback_antes_pedir_nega_sem_token", r["ok"] is False and g.token is None, str(r))

    # 6 rollback em reservado: iniciar_drenagem nega (cordao nunca liga)
    with tempfile.TemporaryDirectory() as d:
        rel = Relogio(); dono = GateCliente(d, "dono", now_fn=rel, classe="infra")
        dono.pedir("medicao", 180); (Path(d)/"ROLLBACK").write_text("cru\n")
        check("rollback_reservado_drenagem_nega", dono.iniciar_drenagem()["ok"] is False)

    # 7 limpeza apos rollback: abortar/liberar nao travam, idempotente
    with tempfile.TemporaryDirectory() as d:
        rel = Relogio(); dono = cenario_exclusivo(d, rel)
        acionar_rollback(d, now_fn=rel)
        check("abortar_apos_rollback_ok", dono.abortar_seguro("rollback")["ok"] is True)
        check("abortar_segunda_vez_ok", dono.abortar_seguro("rollback")["ok"] is True)

    # 8 store corrompido: dono fail-closed (sem excecao), gate idem sem rollback
    with tempfile.TemporaryDirectory() as d:
        rel = Relogio(); dono = cenario_exclusivo(d, rel)
        (Path(d)/"slot_estado.json").write_text("{corrompido")
        r = dono.autorizar_medicao()
        check("store_corrompido_autorizar_fail_closed", r["ok"] is False and r["motivo"] == "store_ilegivel_fail_closed", str(r))
        check("store_corrompido_gate_fail_closed", GateCliente(d, "x", now_fn=rel).pode_iniciar_godot()["pode"] is False)
        rb = acionar_rollback(d, now_fn=rel)
        check("store_corrompido_rollback_cru_abre_gate", rb["ok"] is False and GateCliente(d, "x", now_fn=rel).pode_iniciar_godot()["pode"] is True, str(rb))
        dono2 = GateCliente(d, "dono", now_fn=rel, classe="infra"); dono2.token = 1
        check("store_corrompido_rollback_dono_segue_negado", dono2.autorizar_medicao()["ok"] is False)

    # 9 acionar_rollback idempotente e fila limpa (ninguem assume no rollback)
    with tempfile.TemporaryDirectory() as d:
        rel = Relogio(); dono = cenario_exclusivo(d, rel)
        fila = GateCliente(d, "fila", now_fn=rel, classe="corpo"); fila.pedir("espera", 180)
        rb1 = acionar_rollback(d, now_fn=rel); rb2 = acionar_rollback(d, now_fn=rel)
        estado = json.loads((Path(d)/"slot_estado.json").read_text())
        check("rollback_idempotente_livre_sem_fila", rb1["ok"] and rb2["ok"] and estado["estado"] == "livre" and estado["fila"] == [], str(estado.get("estado")))

    print(f"TOTAL {PASS}/{PASS+FAIL}")
    return 0 if FAIL == 0 else 1

if __name__ == "__main__":
    sys.exit(main())
