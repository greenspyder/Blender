#!/usr/bin/env python3
"""01_fontes: bases fechadas 2d/2e/2f conferidas por sha256 (diverge = parar)."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
ESPERADO = {
 "infra-render-slot-ensaio-2f-2026-12-14/RELATORIO.md":
  "187c8ef7ac2251a0bd2982756f9232c4279ee0643db2f6e18730a8dc2c9287bf",
 "infra-render-slot-ensaio-2f-2026-12-14/MANIFESTO.json":
  "b6fe254f3b25dcdffae4b5e004bbaeca1036f26df7f2ecccbdb7ad8f0b06178d",
 "infra-render-slot-ensaio-2f-2026-12-14/PACOTE_DECISAO.md":
  "bc408d94ac5c404eeabcd3ab3bd161d0894fded390abed6c95aeb3f5ae0d09c1",
 "infra-render-slot-adocao-2e-2026-12-14/gate_cliente.py":
  "13238b4c8dd59f3fb32d82f95f61826a730e89191b0ab968cade96580cd93858",
 "infra-render-slot-exclusivo-2026-12-14/slot.py":
  "8d423a8706f6dc7be09ca99b95974369ba5ad8940bb0290cd0c23cc86de1e12e",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {"BRIEF.json": sha(BASE / "BRIEF.json")}
for rel, esp in ESPERADO.items():
    got = sha(SCRATCH / rel)
    if got != esp:
        print(f"FONTE DIVERGE {rel}: {got} != {esp}"); sys.exit(1)
    fontes[rel] = got
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(
    json.dumps({"fontes_sha256": fontes,
                "base_2f": "17/17 verificado pelo coordenador (herdado)"},
               indent=1, ensure_ascii=False) + "\n")
print("fontes ok:", len(fontes))
