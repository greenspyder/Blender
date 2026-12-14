#!/usr/bin/env python3
"""Manifesto integral: sha256+bytes de todo arquivo da frente, exceto o
proprio manifesto e o estado da biblioteca ckpt (checkpoint/DONE/eventos/
.lock, hashes finais citados no relatorio)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
EXCLUIR = {"MANIFESTO.json", "manifesto.json", "checkpoint.json", "DONE",
           "eventos.jsonl", ".lock"}
arquivos = {}
for p in sorted(BASE.rglob("*")):
    if p.is_file() and p.name not in EXCLUIR and "__pycache__" not in p.parts:
        arquivos[str(p.relative_to(BASE))] = {
            "sha256": hashlib.sha256(p.read_bytes()).hexdigest(),
            "bytes": p.stat().st_size}
doc = {"frente": "infra-render-slot-ack-2ab-2026-12-14", "arquivos": arquivos,
       "total": len(arquivos),
       "nota": "checkpoint.json/DONE/eventos.jsonl sao da biblioteca ckpt; hashes finais no relatorio"}
for nome in ("MANIFESTO.json", "manifesto.json"):
    (BASE / nome).write_text(json.dumps(doc, indent=1, ensure_ascii=False) + "\n")
print("manifesto", len(arquivos), "arquivos")
