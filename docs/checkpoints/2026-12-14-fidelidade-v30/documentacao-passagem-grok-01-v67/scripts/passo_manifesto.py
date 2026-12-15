#!/usr/bin/env python3
import hashlib,json
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
def sha(p):
    h=hashlib.sha256()
    with open(p,"rb") as f:
        for c in iter(lambda:f.read(1<<20),b""): h.update(c)
    return h.hexdigest()
alvos=["BRIEF.json","front.json","PASSAGEM_GROK_01.md","INDICE_PATHS_HASHES.md","README.md","RELATORIO.md","out/fontes.json","out/indice_coletado.md","out/implementacao.md","resultados/testes.json","resultados/estresse.json"]
man={a:{"sha256":sha(BASE/a),"bytes":(BASE/a).stat().st_size} for a in alvos if (BASE/a).exists()}
(BASE/"MANIFESTO.json").write_text(json.dumps({"frente":"documentacao-passagem-grok-01-v67","arquivos":man},indent=1,ensure_ascii=False)+"\n")
print(len(man),"arquivos")
