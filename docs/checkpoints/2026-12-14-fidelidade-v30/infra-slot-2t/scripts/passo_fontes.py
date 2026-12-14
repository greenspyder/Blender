#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2s + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2s-2026-12-14/RELATORIO.md":
  "35747f395ed08059697a79a90bd445dd339da311021439ad6289afcee6fca128",
 "infra-render-slot-ack-2s-2026-12-14/PACOTE_RODADA_ACK.md":
  "e7efdc35c570f98f35685087541532cbd981e2ce46a7da708c7e270d27394248",
 "infra-render-slot-ack-2s-2026-12-14/MANIFESTO.json":
  "b940dd413110b89fddfa37d80b112e378ecd99884ae77de91387f80a6accba2d",
 "infra-render-slot-ack-2s-2026-12-14/checkpoint.json":
  "2372e0b273817c8ac31fdfbb920e7cd2947098166d68b1b37d5659fd13e08a91",
 "infra-render-slot-ack-2s-2026-12-14/DONE":
  "87845bb2e043c95462efcbf612813bd17149a3018ace0146effeca5e51138439",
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
     "herdado_2s": {"testes": "114/114", "ensaio_cenarios": 14,
                    "deriva_casos": 107, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000, "auditoria_vivas": 19,
                    "capacidade": "16 provavel + 3 possivel",
                    "adocao_gate_2g": "0/19", "store_real": "inexistente",
                    "identidade_divergente": "titjob-protoW dir x "
                    "titjob-protow front_id/BRIEF",
                    "scan_incompleto": "3 vivas (boca-blow-v17/cabelo-depois17/pelve-v15)",
                    "cordao": "NO-GO", "ack_fila_declarados": False},
     "fontes_web": [
      "https://man7.org/linux/man-pages/man2/execve.2.html",
      "https://nodejs.org/api/child_process.html",
      "https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/start-process",
      "https://cmake.org/cmake/help/latest/command/execute_process.html"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
