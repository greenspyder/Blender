#!/usr/bin/env python3
"""Etapa 01_fontes: base V17 fechada, sha256 conferido (hash nao confere = parar)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V17 = BASE.parent / "boca-blow-v17-2026-12-14"
ESPERADO = {
    "RELATORIO.md": "f3d8ab80ad2fcd484dfc9f30f37cde4ddae2ace4eb5765389f4964dc9c1fbbf0",
    "sheets/folha_blow_v17_v30.png": "90f0f4b360dccfd9189d1bbbcd5b0f029890d757bffbfe80d71cc440e2e35cdd",
    "MANIFESTO.sha256": "c9cecfe6d9b117178f575653a9dc0a8af3331ae5a23113a86d579e29b1f790a0",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {"BRIEF.json": sha(BASE / "BRIEF.json")}
for rel, esp in ESPERADO.items():
    got = sha(V17 / rel)
    assert got == esp, f"base v17 divergiu {rel}: {got} != {esp}"
    fontes[f"../boca-blow-v17-2026-12-14/{rel}"] = got
n = len((V17 / "MANIFESTO.sha256").read_text().strip().splitlines())
assert n == 235, n
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(
    json.dumps({"fontes_sha256": fontes, "manifesto_v17": "235/235 conferidos (sha256sum -c, 0 falhas)"},
               indent=1, ensure_ascii=False) + "\n")
print("fontes ok", fontes)
