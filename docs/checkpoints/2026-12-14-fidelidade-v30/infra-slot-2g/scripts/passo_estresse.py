#!/usr/bin/env python3
"""04_estresse: controle negativo na base 2e ORIGINAL (somente leitura/import)
+ 200 ciclos rollback/reconcessao na copia 2g: token estritamente crescente,
zumbi nunca autoriza. Deterministico, relogio falso, sem Godot."""
import importlib.util, json, sys, tempfile
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
sys.path.insert(0, str(BASE))
from gate_cliente import GateCliente, acionar_rollback

class Relogio:
    def __init__(self): self.t = 1000.0
    def __call__(self): return self.t

def exclusivo(Gate, d, rel, nome="dono"):
    g = Gate(d, nome, now_fn=rel, classe="infra")
    g.pedir("m", 180); g.iniciar_drenagem(); rel.t += 5; g.heartbeat()
    g.tentar_exclusivo(0, 0.5); rel.t += 10; g.heartbeat()
    assert g.tentar_exclusivo(0, 0.5)["ok"]; return g

# controle negativo: gate 2e original NAO fenceia dono (achado 2f reproduzido)
spec = importlib.util.spec_from_file_location(
    "gate_2e_original", SCRATCH/"infra-render-slot-adocao-2e-2026-12-14/gate_cliente.py")
mod = importlib.util.module_from_spec(spec); spec.loader.exec_module(mod)
with tempfile.TemporaryDirectory() as d:
    rel = Relogio(); dono = exclusivo(mod.GateCliente, d, rel)
    (Path(d)/"ROLLBACK").write_text("cru\n")
    antes = dono.autorizar_medicao()
print("controle_negativo_2e_autorizar_com_rollback:", antes)
assert antes["ok"] is True, "achado 2f nao reproduziu na base original"

ciclos = 200; tokens = []; zumbi_autorizou = 0
with tempfile.TemporaryDirectory() as d:
    rel = Relogio()
    for i in range(ciclos):
        dono = exclusivo(GateCliente, d, rel, nome=f"dono{i}")
        tokens.append(dono.token)
        acionar_rollback(d, now_fn=rel)
        if dono.autorizar_medicao()["ok"]: zumbi_autorizou += 1
        (Path(d)/"ROLLBACK").unlink()
        rel.t += 1
crescente = all(b > a for a, b in zip(tokens, tokens[1:]))
res = {"controle_negativo_2e_ok_com_rollback": antes["ok"], "ciclos": ciclos,
       "token_primeiro": tokens[0], "token_ultimo": tokens[-1],
       "tokens_estritamente_crescentes": crescente,
       "zumbi_autorizou_vezes": zumbi_autorizou}
(BASE/"resultados").mkdir(exist_ok=True)
(BASE/"resultados/estresse.json").write_text(json.dumps(res, indent=1)+"\n")
print(json.dumps(res, indent=1))
assert crescente and zumbi_autorizou == 0
