#!/usr/bin/env python3
"""Etapa 01_fontes: base V16 fechada, sha256 conferido (hash nao confere = parar)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V16 = BASE.parent / "boca-blow-v16-2026-12-14"
ESPERADO = {
    "RELATORIO.md": "9bab0517f4f7145e7698cd83220d1dac3ce972b45af10b8b98c21d8445bd6444",
    "sheets/folha_blow_v16_v30.png": "84ee6d24b53d56322a9d0109ef965fea9d3f4aa93c6f799450105455e62713b0",
    "metricas.json": "4663891038e4bae77eb3d2123c9f09f8d20255bf47f9956ab207a5431943976e",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {"BRIEF.json": sha(BASE / "BRIEF.json")}
for rel, esp in ESPERADO.items():
    got = sha(V16 / rel)
    assert got == esp, f"base v16 divergiu {rel}: {got} != {esp}"
    fontes[f"../boca-blow-v16-2026-12-14/{rel}"] = got
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(
    json.dumps({"fontes_sha256": fontes, "manifesto_v16": "166/166 (declarado tarefa)"},
               indent=1, ensure_ascii=False) + "\n")
print("fontes ok", fontes)
