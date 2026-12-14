#!/usr/bin/env python3
"""01_fontes: confere hashes originais 2m + gate 2g/2e (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ack-2m-2026-12-14/RELATORIO.md":
  "0fc18e9f8384b8d30c03c20985814ded8481e7290dd6c8f059793df0389bf611",
 "infra-render-slot-ack-2m-2026-12-14/PACOTE_RODADA_ACK.md":
  "97b0b64de4a51363c1ce8acac7f2fbe5794e1a7e520c41f21ef02d66b89cee69",
 "infra-render-slot-ack-2m-2026-12-14/MANIFESTO.json":
  "a5c948a2a6cc179c87370292eeba1dfe39efe48d6854a4fd9eebc829f512e294",
 "infra-render-slot-ack-2m-2026-12-14/checkpoint.json":
  "217f4ceabb3820ca6433e30f5b95524ca27e9a24ece1cdf435b23a8241986751",
 "infra-render-slot-ack-2m-2026-12-14/DONE":
  "4a2cab0de714981062c7f54855b422404671be090e82a8cffc9bd7c58a121f45",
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
     "herdado_2m": {"testes": "70/70", "ensaio_cenarios": 14,
                    "deriva_casos": 74, "estresse_rodadas": 5000,
                    "fuzz_parser": 20000, "auditoria_vivas": 15,
                    "capacidade": "8 provavel + 7 possivel",
                    "adocao_gate_2g": "0/15", "store_real": "inexistente",
                    "cordao": "NO-GO"},
     "fontes_web": [
      "https://nalar.dev/canonicalize-resource-identifiers-before-authorization/",
      "https://nhimg.org/faq/what-causes-authentication-bypass-by-alternate-name/",
      "https://maltsev-dev.github.io/blog/2026-10-10-unknown-outcome-is-not-a-failure-state/",
      "http://morrowkin.com/t/44dd3324-e5f0-4d65-b10e-dbb36b36a6cf/starter-discussion-what-should-an-agent-do-when-a-tool-returns-an-unfamiliar-status-value",
      "http://askarlabs.com/cwe/cwe-400/",
      "https://programming.tamnd.com/uncontrolled-resource-consumption/",
      "https://doc.laravel-iam-node.padosoft.com/concepts/fail-closed/",
      "https://soundscode.com/api-security/api-sec-resource-exhaustion",
      "https://www.compilenrun.com/docs/fundamental/security/sec-api-security/sec-api-input-validation/"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
