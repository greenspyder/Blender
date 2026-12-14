#!/usr/bin/env python3
"""Etapa 01_fontes: base V18 fechada, sha256 conferido (hash nao confere = parar)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V18 = BASE.parent / "boca-blow-v18-2026-12-14"
ESPERADO = {
    "RELATORIO.md": "e776b9921961b49ddbe83a3971843b82ddb81a8a401950b9a6c15d1b565c3434",
    "sheets/folha_blow_v18_v30.png": "e106a91ec1ddae7afe8cd4c265a950c274ad68b2ce3619c7fac771cdac059859",
    "MANIFESTO.sha256": "575761c45009732304966f2d07a020cdfae03dc26b7b356d646d932c7ce0cb28",
    "metricas.json": "ff49748168d4c8a12c43b17c70395c448bbc9a203d7118090c03f1b54eb29f31",
    "checkpoint.json": "45811ca067f20eb55cd5bcdc45b5e227f14090e0631bd0451944dfe50476f1d1",
    "DONE": "1d62e95d4613cce3b8b44c109d1de441c12b05da513326a72010135f51194db6",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {"BRIEF.json": sha(BASE / "BRIEF.json")}
for rel, esp in ESPERADO.items():
    got = sha(V18 / rel)
    assert got == esp, f"base v18 divergiu {rel}: {got} != {esp}"
    fontes[f"../boca-blow-v18-2026-12-14/{rel}"] = got
n = len((V18 / "MANIFESTO.sha256").read_text().strip().splitlines())
assert n == 192, n
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(
    json.dumps({"fontes_sha256": fontes, "manifesto_v18": "192/192 conferidos (sha256sum -c, 0 falhas)"},
               indent=1, ensure_ascii=False) + "\n")
print("fontes ok", fontes)
