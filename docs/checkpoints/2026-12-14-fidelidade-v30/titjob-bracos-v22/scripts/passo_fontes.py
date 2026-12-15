#!/usr/bin/env python3
"""Etapa 01_fontes v22: fontes FECHADAS da v21 (relatorio/manifesto
246/checkpoint/folha principal) com sha256 esperado da tarefa.
Hash nao confere = parar, nao seguir. Nunca arquivo de frente viva
(maos22 sem DONE+hash+folha nao entra; interface = maos21 rotulada,
sem empilhar formaA/B)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
esperado = {
 "../titjob-bracos-v21-2026-12-14/RELATORIO.md":
  "13dbf1a77220e4eafda23878d6024587765527e168a6d67e0f8e2c5f9d2c1f2d",
 "../titjob-bracos-v21-2026-12-14/MANIFESTO.sha256":
  "36827ff14f596ecc22151497378448eccf835956a5ad8d6876d2babfe86d73c7",
 "../titjob-bracos-v21-2026-12-14/checkpoint.json":
  "10eb2025c5d95bb2d18d0c7e727079793ba44c7dfaa5718ffc3fcd60eeec956b",
 "../titjob-bracos-v21-2026-12-14/sheets/folha_principal_v21_palma_dorso_empilhado_v30.png":
  "1c2b6f5816de88cf435193de091b3f816d095a272c0fc92be59c58183a53f9de"}
fontes = {"BRIEF.json": sha(BASE / "BRIEF.json"),
          "REFERENCIAS.md": sha(BASE / "REFERENCIAS.md")}
for k, v in esperado.items():
    fontes[k] = sha(BASE / k)
    assert fontes[k] == v, (k, fontes[k], v)
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(
    json.dumps({"fontes_sha256": fontes}, indent=1, ensure_ascii=False) + "\n")
print("fontes:", fontes)
