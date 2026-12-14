#!/usr/bin/env python3
"""Etapa 08: MANIFESTO.json com sha256 completo de cada arquivo entregue.

Fora do manifesto (estado, não entrega): o próprio MANIFESTO.json,
front.json entra (declaração), checkpoint.json/DONE/.lock/eventos.jsonl
são estado vivo da frente, __pycache__/_caos_run são regeneráveis."""
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from checkpoint_frentes import ckpt  # noqa: E402

RAIZ = Path(__file__).resolve().parent.parent
FORA_NOMES = {"MANIFESTO.json", "checkpoint.json", "DONE", ".lock", "eventos.jsonl"}
FORA_PARTES = {"__pycache__", "_caos_run"}


def main():
    arquivos = {}
    for p in sorted(RAIZ.rglob("*")):
        if not p.is_file():
            continue
        rel = p.relative_to(RAIZ)
        if p.name in FORA_NOMES or FORA_PARTES & set(rel.parts) or p.suffix == ".pyc":
            continue
        if p.name.startswith("checkpoint.corrompido-"):
            continue
        arquivos[str(rel)] = {"sha256": ckpt.sha256_file(p), "bytes": p.stat().st_size}
    ckpt.atomic_write_json(RAIZ / "MANIFESTO.json", {
        "frente": "infra-checkpoint-frentes-2026-12-14",
        "gerado_em_unix": round(time.time(), 3),
        "total_arquivos": len(arquivos), "arquivos": arquivos})
    print(f"manifesto: {len(arquivos)} arquivos")
    return 0


if __name__ == "__main__":
    sys.exit(main())
