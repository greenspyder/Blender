#!/usr/bin/env python3
import hashlib
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
skip_dirs={".godot","__pycache__"}
files=[]
for p in sorted(BASE.rglob("*")):
    if p.is_file() and not (set(p.relative_to(BASE).parts)&skip_dirs) and p.name not in {"MANIFESTO.sha256","checkpoint.json","eventos.jsonl","DONE"}:
        files.append(p)
lines=[f"{hashlib.sha256(p.read_bytes()).hexdigest()}  {p.relative_to(BASE)}" for p in files]
(BASE/"MANIFESTO.sha256").write_text("\n".join(lines)+"\n")
print(len(lines),"arquivos")
