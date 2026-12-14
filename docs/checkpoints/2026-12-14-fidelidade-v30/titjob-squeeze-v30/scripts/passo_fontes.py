#!/usr/bin/env python3
"""Etapa 01_fontes v30: hasheia fontes FECHADAS (v29 encerrada, shader
v25 origem da copia, GLB v11 coordenado) e confere sha esperado.
Trio bracos v7/maos v16/unificado v11 = estado vivo, so snapshot de
relatorios presentes (nao e fonte fechada; nao empilhar GLB/decurl)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCR = BASE.parent
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
ESPERADO = {
 "v29/RELATORIO_V29.md": (SCR/"titjob-squeeze-v29-2026-12-14/RELATORIO_V29.md",
   "01328ca94477d622d03dd8c9ffb69299bfb425bfe15e450653aa52b8e678c659"),
 "v29/receita_campo_v29.json": (SCR/"titjob-squeeze-v29-2026-12-14/receita_campo_v29.json",
   "013b0661cf47a7a9b43b64701d52d257e0ef8200ee075c5c8ce9ac05185fd693"),
 "v29/out/campo_v29.json": (SCR/"titjob-squeeze-v29-2026-12-14/out/campo_v29.json",
   "8e1acc889449eaa5f2cf087704d1169f63aec4d9582504fd8b5d038e3605144f"),
 "v29/MANIFESTO_V29.txt": (SCR/"titjob-squeeze-v29-2026-12-14/MANIFESTO_V29.txt",
   "2575d798855f92b4fcf766d56959f3154c07f57ebd6372169c659536f2a25b3f"),
 "v29/campo_v29.py": (SCR/"titjob-squeeze-v29-2026-12-14/campo_v29.py",
   "c8c938e244976a24e6008f473d2da6d26b4f30ca714a422aeb1cf22c3e9e5faf"),
 "v25/proj/squeeze_v25.gdshader": (SCR/"titjob-squeeze-v25-2026-12-14/proj/squeeze_v25.gdshader",
   "f0720667ff68bc821cf1317a9b3fc16eb946f815411d14f2c44718674d8b4a17"),
 "v11/proj/v11_unificado.glb": (SCR/"corpo-unificado-v11-2026-12-14/proj/v11_unificado.glb",
   "f18f018a72d6ef445980e3f023794fbadf1b356cb989d43f0d526579c3df677f"),
}
fontes = {"BRIEF.json": sha(BASE/"BRIEF.json")}
for nome,(p,exp) in ESPERADO.items():
    h = sha(p); fontes[nome] = h
    assert h == exp, f"hash nao confere {nome}: {h} != {exp}"
trio = {}
for nome,d in [("bracos_v7","titjob-bracos-v7-2026-12-14"),
               ("maos_v16","maos-v16-2026-12-14"),
               ("unificado_v11","corpo-unificado-v11-2026-12-14")]:
    p = SCR/d
    trio[nome] = {"relatorios": sorted(x.name for x in p.glob("RELATORIO*.md")),
                  "out": sorted(x.name for x in (p/"out").glob("*")) if (p/"out").exists() else []}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps(
  {"fontes_sha256": fontes,
   "nota_manifesto_v29": "3 linhas de cabecalho malformadas p/ sha256sum -c (estado vivo da v29); hashes das linhas validas conferem",
   "trio_estado_snapshot": trio,
   "trio_fechou_por_hash": False},
  indent=1, ensure_ascii=False)+"\n")
print("fontes ok; trio:", trio)
