#!/usr/bin/env python3
"""Etapa 06: MANIFESTO.json com sha256 integral dos entregaveis.
Estado vivo (checkpoint.json/DONE/eventos) fora."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ARQUIVOS = ["BRIEF.json", "front.json",
 "BRIEF_DECISAO_DESTINO_IDENTIDADE.md", "RECEITA_ADOCAO_KIT_V2_ATUALIZADA.md",
 "RELATORIO.md", "scripts/passo_fontes.py", "scripts/gerar_frente_v3.py",
 "scripts/passo_ensaio_opcoes.py", "scripts/passo_regressao.py",
 "scripts/passo_manifesto.py", "pacote-simulado/ORIGEM.json",
 "pacote-simulado/README_IDENTIDADE.md", "out/fontes.json",
 "out/implementacao.md", "resultados/ensaio_opcoes.json",
 "resultados/regressao.json"]
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
man = {"frente": BASE.name,
       "arquivos": {rel: sha(BASE/rel) for rel in ARQUIVOS},
       "nota": "estado vivo (checkpoint.json/DONE/eventos) fora; conferir sha256 de cada arquivo"}
(BASE/"MANIFESTO.json").write_text(json.dumps(man, indent=1, ensure_ascii=False) + "\n")
print("manifesto", len(man["arquivos"]), "arquivos")
