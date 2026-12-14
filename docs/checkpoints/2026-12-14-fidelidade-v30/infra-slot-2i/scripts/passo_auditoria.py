#!/usr/bin/env python3
"""05: auditoria somente leitura da arvore real -> resultados/auditoria.json.
Snapshot: re-rodar depois muda o retrato (frentes nascem/morrem)."""
import json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE))
from auditoria_capacidade import auditar, comparar_snapshot
doc = auditar(BASE.parent)
ant = BASE.parent / "infra-render-slot-ack-2h-2026-12-14/resultados/auditoria.json"
if ant.is_file():
    doc["deriva_vs_2h"] = comparar_snapshot(
        json.loads(ant.read_text()), doc)
(BASE / "resultados").mkdir(exist_ok=True)
(BASE / "resultados/auditoria.json").write_text(
    json.dumps(doc, indent=1, ensure_ascii=False) + "\n")
print("vivas", doc["frentes_vivas_declaradas"], "capacidade",
      doc["capacidade_resumo"], "adocao", doc["adocao_resumo"],
      "gate2g", doc["adocao_gate_2g_evidencia"], "store",
      doc["store_real_existe"], "godot_proc",
      doc["godot_processos_contagem_proc"], "indeterminadas",
      doc["indeterminadas_total"], "deriva_vs_2h",
      doc.get("deriva_vs_2h", {}).get("deriva"),
      "entradas", len(doc.get("deriva_vs_2h", {}).get("entradas", [])),
      "saidas", len(doc.get("deriva_vs_2h", {}).get("saidas", [])),
      "mudancas", len(doc.get("deriva_vs_2h", {}).get("mudancas", [])))
