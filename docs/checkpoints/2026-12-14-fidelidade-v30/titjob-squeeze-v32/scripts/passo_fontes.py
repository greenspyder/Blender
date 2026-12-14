#!/usr/bin/env python3
"""Etapa 01_fontes v32: confere base v31 FECHADA por hash (valores do
coordenador) + MANIFESTO_V31 integro linha a linha + copias proprias
byte-identicas ao v30. Trio vivo NAO e fonte (snapshot na guarda,
etapa 02). Hash nao confere = parar."""
import hashlib, json, re
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V31 = BASE.parent/"titjob-squeeze-v31-2026-12-14"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
ESPERADO = {
 "v31/RELATORIO_V31.md": (V31/"RELATORIO_V31.md",
   "c1cf5dc052b21c579d19ead00d41fa13a79d4dbdf45a564c66e0c97b8eea222e"),
 "v31/MANIFESTO_V31.txt": (V31/"MANIFESTO_V31.txt",
   "09bea2afaa9c3d82b3a55648e8843c34e1ac894ea7aa903a9bb2fbb6efb9a199"),
 "v31/contrato_v31.json": (V31/"contrato_v31.json",
   "9606073018c47f26909d9132868d474022b5ef0e99e89c6caa260803cf8dc0fe"),
 "v31/out/metricas_v31.json": (V31/"out/metricas_v31.json",
   "ea1bf88a958acecfc385eff45b4c881743992ac3e598ddd9794554beb19e9255"),
 "v31/checkpoint.json": (V31/"checkpoint.json",
   "7d00a0ffa5fecc7420e6e050a07f89941167a57fd9747ec691e08b900944af0e"),
 "v31/DONE": (V31/"DONE",
   "3b8c2977a724ada468ad1e13485ab4d846cdecba8185040f71662a088476eed1"),
 "v32/squeeze_v32.gdshader(copia_v30)": (BASE/"squeeze_v32.gdshader",
   "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06"),
 "v32/receita_base_v30.json(copia)": (BASE/"receita_base_v30.json",
   "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b")}
fontes = {"BRIEF.json": sha(BASE/"BRIEF.json")}
for nome, (p, exp) in ESPERADO.items():
    h = sha(p); fontes[nome] = h
    assert h == exp, f"hash nao confere {nome}: {h} != {exp}"
linhas = (V31/"MANIFESTO_V31.txt").read_text().strip().splitlines()
for ln in linhas:
    m = re.fullmatch(r"([0-9a-f]{64})  (.+)", ln)
    assert m, f"linha malformada manifesto v31: {ln!r}"
    assert sha(V31/m.group(2)) == m.group(1), f"manifesto v31: {ln}"
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps(
  {"fontes_sha256": fontes, "manifesto_v31_linhas_conferidas": len(linhas),
   "manifesto_v31_integro": True,
   "nota": "base v31 fechada offline sem compilar/renderizar; guarda "
           "v31 exit2 no inicio da v32 (snapshot na etapa 02)"},
  indent=1, ensure_ascii=False)+"\n")
print("fontes ok; manifesto v31 integro", len(linhas), "linhas")
