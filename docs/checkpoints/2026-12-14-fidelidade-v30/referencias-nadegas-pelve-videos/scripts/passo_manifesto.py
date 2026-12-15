#!/usr/bin/env python3
"""06_manifesto: MANIFESTO.json com sha256 de todos os arquivos da frente
(exceto checkpoint.json/eventos.jsonl/DONE/MANIFESTO.json, que o runtime escreve)."""
import hashlib, json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
EXCL={"checkpoint.json","eventos.jsonl","DONE","MANIFESTO.json"}
arquivos={}
for p in sorted(BASE.rglob("*")):
    if p.is_file() and p.name not in EXCL and "__pycache__" not in p.parts:
        arquivos[str(p.relative_to(BASE))]={"sha256":sha(p),"bytes":p.stat().st_size}
(BASE/"MANIFESTO.json").write_text(json.dumps(
  {"frente":"referencias-nadegas-pelve-videos-2026-12-15","arquivos":arquivos},
  indent=1,ensure_ascii=False)+"\n")
print(f"manifesto arquivos={len(arquivos)}")
