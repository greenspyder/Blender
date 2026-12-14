#!/usr/bin/env python3
"""Etapa 01_fontes (stub do gerador): hasheia o BRIEF.json.
EDITAR: acrescentar as fontes reais FECHADAS (relatorio/manifesto/GLB de
versao encerrada, com sha256 esperado) - nunca arquivo que outra frente
viva ainda escreve. Hash nao confere = parar, nao seguir."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {"BRIEF.json": sha(BASE / "BRIEF.json")}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(
    json.dumps({"fontes_sha256": fontes}, indent=1, ensure_ascii=False) + "\n")
print("fontes:", fontes)
