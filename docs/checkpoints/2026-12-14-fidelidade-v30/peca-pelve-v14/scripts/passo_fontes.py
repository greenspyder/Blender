#!/usr/bin/env python3
"""Fontes fechadas v14 por hash; pelve v14/costura/panties so receita/hash,
nenhum GLB empilhado. Hash nao confere = parar."""
import hashlib, json, sys
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
ESPERADO={
 "BRIEF.json":None,
 "RELATORIO_V13.md":"fee05440f398011a5cd5f2dbd9df46ff3b54b5e6396b826f1f935db334e9d413",
 "game/ui/menu_v2/pose_stage.gd":"b645b15103d5a83961ad8c2e815b0c8a9a928ac0e1bc68ce65ed15ed959c0dfe",
 "../pelve-v14-2026-12-14/BRIEF.json":"c781d9df82ff0431583528106774e5013ff578def8495e3d0cc8dd3f32d3cdad",
 "../panties-pele-v11-2026-12-14/RELATORIO.md":"58603ed8eefb9aa4422d3bf89edede32c160f02d1148017ee553deed2252fd90",
}
fontes={}
for rel,exp in ESPERADO.items():
    p=(BASE/rel).resolve(); h=sha(p); fontes[rel]=h
    if exp and h!=exp:
        print("HASH DIVERGE",rel,h,exp); sys.exit(1)
# costura v13: stats registrado, sem empilhar geometria
cs=BASE/"../nadegas-costura-v13-2026-12-14/out13/stats_v13.json"
fontes["../nadegas-costura-v13-2026-12-14/out13/stats_v13.json"]=sha(cs.resolve()) if cs.exists() else "AUSENTE"
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps(
 {"fontes_sha256":fontes,"nota":"pelve v14 sem RELATORIO fechado na leitura (so BRIEF); costura/panties receita/hash; nenhum GLB empilhado"},
 indent=1,ensure_ascii=False)+"\n")
print("fontes ok",fontes)
