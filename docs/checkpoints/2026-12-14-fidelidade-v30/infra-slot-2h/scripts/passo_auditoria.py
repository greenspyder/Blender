#!/usr/bin/env python3
"""05: auditoria somente leitura da arvore real -> resultados/auditoria.json.
Snapshot: re-rodar depois muda o retrato (frentes nascem/morrem)."""
import json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE))
from auditoria_capacidade import auditar
doc = auditar(BASE.parent)
(BASE / "resultados").mkdir(exist_ok=True)
(BASE / "resultados/auditoria.json").write_text(
    json.dumps(doc, indent=1, ensure_ascii=False) + "\n")
print("vivas", doc["frentes_vivas_declaradas"], "capacidade",
      doc["capacidade_resumo"], "adocao", doc["adocao_resumo"],
      "gate2g", doc["adocao_gate_2g_evidencia"], "store",
      doc["store_real_existe"], "godot_proc",
      doc["godot_processos_contagem_proc"], "indeterminadas",
      doc["indeterminadas_total"])
