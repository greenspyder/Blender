#!/usr/bin/env python3
"""Manifesto integro 3l: sha256 de todos os arquivos exceto estado vivo."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
EXCL = {"MANIFESTO.json", "checkpoint.json", "DONE", "eventos.jsonl", ".lock"}
arquivos = {}
for p in sorted(BASE.rglob("*")):
    if p.is_file() and p.name not in EXCL and "__pycache__" not in p.parts \
            and ".tmp" not in p.name:
        arquivos[str(p.relative_to(BASE))] = hashlib.sha256(p.read_bytes()).hexdigest()
(BASE / "MANIFESTO.json").write_text(json.dumps(
    {"schema": "manifesto-infra3l/1", "frente": "infra-folha-veredito-id-3l-2026-12-14",
     "arquivos_sha256": arquivos,
     "nota": "estado vivo fora; C2 180/passe ID pendentes de janela exclusiva salvo decisao contraria no snapshot",
     "retomar": "export PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14 && python3 -m checkpoint_frentes plan . && python3 -m checkpoint_frentes run ."},
    indent=1, ensure_ascii=False) + "\n")
print("manifesto:", len(arquivos), "arquivos")
