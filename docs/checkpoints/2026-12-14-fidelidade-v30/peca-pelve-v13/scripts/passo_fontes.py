#!/usr/bin/env python3
"""Fontes fechadas v13 peca-pelve: hash confere ou para."""
import hashlib, json, os, sys
BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCR = os.path.expanduser("~/workspace/scratch")
EXPECTED = {
 "RELATORIO_V12.md": "d6230196dbb5699f99a89125adb5113caa3c7ca3995e05788e5f387ceda702f0",
 f"{SCR}/peca-pelve-v12-2026-12-14/MANIFESTO.md": "715c511b0508b85bc3e4b83890ac908235487831433206f79eb2e28bcbcc9e9c",
 f"{SCR}/peca-pelve-v12-2026-12-14/out_v12/folha_v12_amazon_parte1.png": "02befba279a6c87240a77b210fb84a7a36b274d0841565a1642d942d8a8055cb",
 f"{SCR}/pelve-v13-2026-12-14/RELATORIO_V13.md": "11ba9e1465c8b4e9aacae00e9408232c9801934740dbe0dcea40d4a6b8aeb0d7",
 f"{SCR}/nadegas-costura-v13-2026-12-14/out13/stats_v13.json": "180e282b36e90941947c397840795ceb46d250db75f102ef183720f7a47e826b",
}
def sha(p): return hashlib.sha256(open(p, "rb").read()).hexdigest()
out = {}
for p, exp in EXPECTED.items():
    full = p if p.startswith("/") else os.path.join(BASE, p)
    got = sha(full)
    out[p] = got
    if got != exp:
        print(f"FONTE DIVERGE {p}: {got} != {exp}"); sys.exit(1)
os.makedirs(os.path.join(BASE, "out"), exist_ok=True)
json.dump({"fontes_sha256": out, "coordenacao": "pelve v13 dose passou do ponto (v14 intermediaria recomendada, nao empilhada); costura v13 gap 1,185xD (stats, nao empilhada); panties v11 sem RELATORIO.md fechado em disco na leitura (so v10), nada empilhado"},
          open(os.path.join(BASE, "out/fontes.json"), "w"), indent=1, ensure_ascii=False)
print("fontes ok", len(out))
