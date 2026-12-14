#!/usr/bin/env python3
"""Etapa 06 (1ad): MANIFESTO.json sha256 integral (estado vivo fora)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ARQUIVOS = ["BRIEF.json", "front.json", "RELATORIO.md",
 "RECEITA_COMMIT_FUTURO.md", "scripts/passo_fontes.py",
 "scripts/passo_varredura.py", "scripts/passo_ensaio_descartavel.py",
 "scripts/passo_manifesto.py", "out/fontes.json", "out/implementacao.md",
 "out/brief_decisao_atualizado.md", "out/varredura.json", "out/varredura.md",
 "out/saude.json", "resultados/ensaio_descartavel.json"]
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
man = {"frente": BASE.name,
 "arquivos": {rel: sha(BASE / rel) for rel in ARQUIVOS},
 "nota": "estado vivo (checkpoint.json/DONE/eventos) fora; conferir sha256 de cada arquivo"}
(BASE / "MANIFESTO.json").write_text(
 json.dumps(man, indent=1, ensure_ascii=False) + "\n")
print("manifesto", len(man["arquivos"]), "arquivos")
