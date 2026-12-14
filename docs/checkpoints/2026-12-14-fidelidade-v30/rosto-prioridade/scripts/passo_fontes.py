#!/usr/bin/env python3
"""Fontes FECHADAS conferidas por sha256 integral; divergiu = para."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCR = Path.home() / "workspace/scratch"
ESPERADO = {
 "BRIEF.json": None,
 str(SCR/"cabelo-depois16-2026-12-14/proj/depois16b.glb"): "708bc297a9951bdf622186af58378de2340cb3a1fc30bf1033bb3ef4b9402b23",
 str(SCR/"rosto-varianteM-2026-12-14/stash_glb/varianteL80M60.glb"): "5a0fce3a9a14e62ccc96e85aeada8c8e740989a730a839bf9091dfe6e0bfe2c5",
 str(SCR/"rosto-varianteM-2026-12-14/RELATORIO_VARIANTE_M.md"): "ef8de8bae28abe40b8f1b005473769398498fd06bf50a7885d5cb0e369098579",
 str(SCR/"cabelo-depois16-2026-12-14/RELATORIO_CABELO_DEPOIS16.md"): "602ec0f0ed6fbaa81e10b8243285ee1717d65de1d0e025daaf9d1dbf3822d756",
 str(SCR/"cabelo-depois16-2026-12-14/sheets/folha_rosto_v30.png"): "f518867ef711ae54da446026d2aab1ff772cbc9ff9f804e43b1f2ff1ca3df108",
 str(SCR/"rosto-varianteM-2026-12-14/sheets/folha_V30_contexto_M_sem_equivalente.png"): "21225e5ba8fe3a1e2c694106e441c4ea4ec7cda0e048d16b7c2701d28b30909f",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {}
for caminho, esp in ESPERADO.items():
    p = BASE/caminho if caminho == "BRIEF.json" else Path(caminho)
    h = sha(p)
    if esp and h != esp:
        raise SystemExit(f"FONTE DIVERGIU {caminho}: {h} != {esp}")
    fontes[caminho] = h
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"fontes_sha256": fontes}, indent=1, ensure_ascii=False)+"\n")
print("fontes ok", len(fontes))
