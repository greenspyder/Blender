#!/usr/bin/env python3
"""Fontes fechadas v6: hashes esperados conferidos, divergencia=parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCR = BASE.parent
ESP = {
 "v5_RELATORIO": (SCR/"perna-titjob-aplicacao-v5-2026-12-14/RELATORIO.md","61900c21c4ecc7e9472f399e25129761cfff1772ebae05c015d808905968a64b"),
 "v5_MANIFESTO": (SCR/"perna-titjob-aplicacao-v5-2026-12-14/MANIFESTO.sha256","f06594a0bfd46079e1c470c92e089be279b2e88456cf553edac74710febd1e3c"),
 "v5_folha_v30": (SCR/"perna-titjob-aplicacao-v5-2026-12-14/sheets/folha_v30_contato_v5.png","f2ef453106d9542dedd419cbef82fa19890be412e135bd6330829b88c96adc6f"),
 "decisao_v6_RELATORIO": (SCR/"perna-titjob-v6-2026-12-14/RELATORIO.md","623786859962f19f1c2fbec731ff73e589dcd275602f8b3e53d36ca9ef29d2f9"),
 "decisao_v6_folha": (SCR/"perna-titjob-v6-2026-12-14/sheets/folha_decisao_v30_perna_v6.png","51f5641b9fc7b6ea6ada48175c082dc953e69b858bdd2d4df9264ae290c06c53"),
 "glb_p5": (BASE/"proj/cage_perna_p5.glb","6151b5898c81626d41579e2bfaa578dcdeb8e7aebd0f8bf1ef5087ea8f0649ba"),
 "BRIEF.json": (BASE/"BRIEF.json",None),
}
out={}
for k,(p,esp) in ESP.items():
    h=hashlib.sha256(p.read_bytes()).hexdigest(); out[k]=h
    if esp and h!=esp:
        print("FONTE DIVERGE",k,h,"esperado",esp); sys.exit(2)
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"fontes_sha256":out},indent=1,ensure_ascii=False)+"\n")
print("fontes ok",out)
