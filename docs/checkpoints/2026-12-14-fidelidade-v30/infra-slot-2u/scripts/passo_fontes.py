#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2t + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2t-2026-12-14/RELATORIO.md":
  "a0d5283a1771cebfddc01d810736547dd306301fecdffcdd52542fc02d0a5d00",
 "infra-render-slot-ack-2t-2026-12-14/PACOTE_RODADA_ACK.md":
  "c338dab1a05c1f667439950455409b360d2e90087f936c6ab72de04cff004dfa",
 "infra-render-slot-ack-2t-2026-12-14/MANIFESTO.json":
  "c487e20fd65d8a40269d94d287bc718337e35fea9f4acb2ac3f578fda16e81c0",
 "infra-render-slot-ack-2t-2026-12-14/checkpoint.json":
  "f809c02ca1e6672a4a38b7edbe73097b493e32bc174f63a746870438411627f3",
 "infra-render-slot-ack-2t-2026-12-14/DONE":
  "258c212437462b8d9d9a0f7dee445c0594b52b7e4346a3f63f1463bc66cb4566",
 "infra-render-slot-rollback-fencing-2g-2026-12-14/gate_cliente.py":
  "3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9",
 "infra-render-slot-adocao-2e-2026-12-14/gate_cliente.py":
  "13238b4c8dd59f3fb32d82f95f61826a730e89191b0ab968cade96580cd93858",
}
fontes, ok = {}, True
for rel, esperado in ESPERADO.items():
    p = SCRATCH / rel
    h = hashlib.sha256(p.read_bytes()).hexdigest() if p.is_file() else None
    fontes[rel] = {"sha256": h, "esperado": esperado, "confere": h == esperado}
    ok = ok and h == esperado
fontes["BRIEF.json"] = {"sha256": hashlib.sha256(
    (BASE / "BRIEF.json").read_bytes()).hexdigest()}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes": fontes, "todas_conferem": ok,
     "herdado_2t": {"testes": "120/120", "ensaio_cenarios": 14,
                    "deriva_casos": 111, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000, "auditoria_vivas": 17,
                    "capacidade": "14 provavel + 3 possivel",
                    "adocao_gate_2g": "0/17", "store_real": "inexistente",
                    "identidade_divergente": "titjob-protoW dir x "
                    "titjob-protow front_id/BRIEF",
                    "scan_incompleto": "2 vivas (cabelo-depois17/pelve-v15)",
                    "cordao": "NO-GO", "ack_fila_declarados": False},
     "fontes_web": [
      "https://man7.org/linux/man-pages/man2/execve.2.html",
      "https://nodejs.org/api/child_process.html",
      "https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/start-process",
      "https://cmake.org/cmake/help/latest/command/execute_process.html",
      "https://docs.python.org/3/library/importlib.html",
      "https://docs.npmjs.com/cli/v10/using-npm/scripts"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
