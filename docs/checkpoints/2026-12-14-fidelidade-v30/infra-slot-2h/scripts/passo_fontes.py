#!/usr/bin/env python3
"""01_fontes: confere hashes da base 2g fechada (somente leitura).
Hash nao confere = parar, nao seguir."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-rollback-fencing-2g-2026-12-14/RELATORIO.md":
  "52fbbf2b21cdb32ef37c3795c572b0c4d53e5cfa1978149e69479e1494d78514",
 "infra-render-slot-rollback-fencing-2g-2026-12-14/MANIFESTO.json":
  "42f434a94a011e4553a09a81577ae6c76f14548ca76274ec0bc4b343ea983dfd",
 "infra-render-slot-rollback-fencing-2g-2026-12-14/gate_cliente.py":
  "3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9",
 "infra-render-slot-rollback-fencing-2g-2026-12-14/PACOTE_ACK_ATUALIZADO.md":
  "058a3d6e60cd901e6afbbdcb27a40deac31027ced0050b3bb7bdfbf2b535c3f8",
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
     "fontes_web": [
      "https://debtman.dev/blog/how-two-phase-commit-actually-works",
      "https://codeloopback.dev/articles/distributed-transactions-2pc-and-3pc",
      "https://opencontroller.lyzr.com/blog/verify-integrity-of-mcp-servers-and-skills",
      "https://www.entigo.com/docs/infralib-agent/supply-chain-verification",
      "https://devicenexus.ai/guides/staged-robot-rollouts",
      "https://attest.continuu.ms/en/academy/from-source-code-to-delivered-software/"]},
    indent=1, ensure_ascii=False) + "\n")
print("fontes conferem:", ok)
sys.exit(0 if ok else 1)
