#!/usr/bin/env python3
"""Etapa 01_fontes: fontes FECHADAS hash-pinadas. Hash nao confere = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
 "BRIEF.json": None,
 "../perna-titjob-diagnostico-2026-12-14/RELATORIO.md":
   "f7ff2ae33632b046e2803361afaea39f8a09276a3dd614581066fc177fe839f5",
 "../perna-titjob-diagnostico-2026-12-14/RECEITA.md":
   "0eec8e593d88e4b4a479b3c2126ee0b917c810aaec80090de5120955ee6d1449",
 "../titjob-protoV-2026-12-14/proj/cage_V20_t10.glb":
   "7ccfebebd4e5917cf62a7020185922cda0fff263d9fd52008ab38d48b88e29f8",
 "proj/dicts/depoisO1.json":
   "368e74b49ce91cbe48c6d73f6dce8fdcec5b526523d36a93d6f0c232828ddebe",
 "v30_f080.png":
   "d8b89d76e4b00a18963a95f2c4efeab16faa80337726de284ecf2ff2a00d211b",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {}
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp:
        print(f"HASH NAO CONFERE {rel}: {h} != {esp}"); sys.exit(1)
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes_sha256": fontes,
     "nota": "diag manifesto 11/11 conferido; base V20 t10 H16/bico pre-tL/vestido; "
             "sem empilhar GLB W/prioridade; proj-hibana intocado"},
    indent=1, ensure_ascii=False) + "\n")
print("fontes ok:", fontes)
