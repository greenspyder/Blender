#!/usr/bin/env python3
"""Manifesto dos renders v6 (saida declarada da etapa render)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
renders = {}
for p in sorted((BASE / "renders").glob("*.png")):
    renders[p.name] = hashlib.sha256(p.read_bytes()).hexdigest()
esperados = []
for var in ["v5b", "v6a", "v6b"]:
    for pose in ["ride", "boner", "amazon", "base"]:
        for view in ["front", "side"]:
            esperados.append(f"{var}_{pose}_semroupa_{view}.png")
        for view in ["hip_front", "hip_side", "hip_back34"]:
            esperados.append(f"{var}_{pose}_comroupa_{view}.png")
    for view in ["hip_front", "hip_side"]:
        esperados.append(f"{var}_ride_diag_{view}.png")
faltando = [e for e in esperados if e not in renders]
(BASE / "renders/manifesto.json").write_text(json.dumps(
    {"renders_sha256": renders, "esperados": len(esperados), "faltando": faltando,
     "clause": "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."},
    indent=1, ensure_ascii=False) + "\n")
print("renders", len(renders), "esperados", len(esperados), "faltando", faltando)
assert not faltando, f"renders faltando: {faltando}"
