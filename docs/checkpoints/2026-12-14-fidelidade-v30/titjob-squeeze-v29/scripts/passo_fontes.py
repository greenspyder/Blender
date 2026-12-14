#!/usr/bin/env python3
"""Fontes fechadas v29: hash nao confere = parar. Trio vivo (bracos v7/
maos v16/unificado v11 sem RELATORIO) NAO entra como fonte fechada;
estado observado vai em campo_v29.py, sem empilhar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCR = BASE.parent
ESPERADO = {
 "BRIEF.json": None,
 "../titjob-squeeze-v28-2026-12-14/RELATORIO_V28.md": "e5bc114f9bf866f23d35b2c25d9c0ca681d6aaa33815a1c8f0e1d905d39d3a4d",
 "../titjob-squeeze-v28-2026-12-14/receita_campo_v28.json": "e95dc0a40b50a4370179b7da5619a4a2547b4068096b371323945d7c5657157f",
 "../titjob-squeeze-v28-2026-12-14/out/rebase_v28.json": "ba9edeaa9036372c67a9df7150cf41aed0194d099cc10bec4c7d25f7fba4431b",
 "../titjob-squeeze-v28-2026-12-14/MANIFESTO_V28.txt": "7fbf954091aa58f6513433380db19fec956d9d7e79cb165539cf63d80d52f962",
 "../titjob-squeeze-v27-2026-12-14/RELATORIO_V27.md": "db4682b5edcc8dda14cabfc71bae3d368c75d4de94da1d781730af171387931c",
 "../titjob-squeeze-v27-2026-12-14/receita_campo_v27.json": "56a9eaaa2a76f0a1e894d832c32f21ffd275e537c4b18b3f65b44c5c0d8bcc1c",
 "../corpo-unificado-v11-2026-12-14/proj/v11_unificado.glb": "f18f018a72d6ef445980e3f023794fbadf1b356cb989d43f0d526579c3df677f",
 "../corpo-unificado-v11-2026-12-14/receita.json": "5f18e83c06c7ed65ffb1ff3d78b8f03a9d292b3ccd7addf8d4e359079151c1a6",
 "../corpo-unificado-v11-2026-12-14/proj/penis_G.glb": "8c7a74e11c441595382fca20b5fe813fef2af9b84f327132fb08942adba15f43",
 "../corpo-unificado-v11-2026-12-14/proj/render_v11.gd": "c1be03bb9fab632115d5ae3ddae9b4be5223be61aa38b6d04772ce4b78d128e3",
 "../corpo-unificado-v11-2026-12-14/proj/dicts931/titjob_OH.json": "c9d376451a59835fcff8fb1b95ce02adf70c8a16c29743a10670ea81a62e86d4",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros = {}, []
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
if erros:
    print("FONTES DIVERGEM, parar:", *erros, sep="\n"); sys.exit(1)
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes_sha256": fontes, "trio_vivo_nao_fonte_fechada":
     "bracos v7/maos v16/unificado v11 sem RELATORIO proprio ao conferir; contrato offline por hash, sem empilhar"},
    indent=1, ensure_ascii=False) + "\n")
print("fontes ok", len(fontes))
