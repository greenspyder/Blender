#!/usr/bin/env python3
"""Re-hasheia cada arquivo citado no indice coletado e confere."""
import hashlib,json,re
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent; SCR=BASE.parent
def sha(p):
    h=hashlib.sha256()
    with open(p,"rb") as f:
        for c in iter(lambda:f.read(1<<20),b""): h.update(c)
    return h.hexdigest()
fontes=json.loads((BASE/"out/fontes.json").read_text()); ok=bad=miss=0; diverg=[]
for nome,ent in fontes["frentes"].items():
    if ent.get("ausente"): continue
    for rel,v in ent["arquivos"].items():
        p=SCR/(nome+"-2026-12-14")/rel
        if not p.exists(): miss+=1; diverg.append(f"MISS {nome}/{rel}")
        elif sha(p)!=v["sha256"]: bad+=1; diverg.append(f"BAD {nome}/{rel}")
        else: ok+=1
res={"ok":bad==0 and miss==0,"conferidos":ok,"bad":bad,"miss":miss,"divergencias":diverg[:50]}
(BASE/"resultados/estresse.json").write_text(json.dumps(res,indent=1,ensure_ascii=False)+"\n")
print(res)
