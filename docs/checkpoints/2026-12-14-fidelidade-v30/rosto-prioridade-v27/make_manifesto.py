#!/usr/bin/env python3
"""Manifesto v27 (sem folha: folha somente se render novo; nesta rodada
offline nenhum render novo e nenhuma folha antiga reusada como entrega)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent
man = {}
for p in sorted(BASE.rglob("*")):
    if p.is_file() and ".godot" not in str(p) and p.name not in (
            "MANIFESTO.json", "checkpoint.json", "eventos.jsonl", "DONE",
            ".lock", "RELATORIO.md") and "__pycache__" not in str(p) \
            and "out/julgamento.md" not in str(p):
        man[str(p.relative_to(BASE))] = hashlib.sha256(p.read_bytes()).hexdigest()
(BASE/"MANIFESTO.json").write_text(json.dumps(
  {"folhas_sha256": {}, "arquivos_sha256": man,
   "fora_do_manifesto": "checkpoint.json/eventos.jsonl/DONE/.lock (estado "
                        "vivo); out/julgamento.md/RELATORIO.md (hash no "
                        "relatorio); nenhuma folha (sem render novo, 0 folhas)"},
  indent=1)+"\n")
print("manifesto", len(man), "arquivos, 0 folhas")
