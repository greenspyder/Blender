#!/usr/bin/env python3
"""Retoma/executa a frente pelo checkpoint. Uso (nice, sem travar render do corpo):
  nice -n 19 ~/workspace/claude-sandbox/pipeline-iteracao/venv-local/bin/python codigo/run.py
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, "/home/hatch/workspace/claude-sandbox/pipeline-iteracao/pipeline_sandbox")
from checkpoint import ckpt  # noqa: E402
from etapas import REGISTRY  # noqa: E402

if __name__ == "__main__":
    root = Path(__file__).resolve().parent.parent
    print(ckpt.format_plan(ckpt.scan(root)))
    print(ckpt.run_front(root / "frente", REGISTRY))
