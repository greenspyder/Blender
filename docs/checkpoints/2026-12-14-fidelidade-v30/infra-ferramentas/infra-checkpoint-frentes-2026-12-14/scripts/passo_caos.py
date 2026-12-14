#!/usr/bin/env python3
"""Etapa 06: roda o caos proporcional (SIGKILL semeado) e grava o report."""
import subprocess
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent


def main():
    r = subprocess.run([sys.executable, str(RAIZ / "testes/caos.py"),
                        str(RAIZ / "resultados/caos_report.json")], cwd=RAIZ)
    return r.returncode


if __name__ == "__main__":
    sys.exit(main())
