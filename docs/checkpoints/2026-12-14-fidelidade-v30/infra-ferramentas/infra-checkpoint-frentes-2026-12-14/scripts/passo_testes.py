#!/usr/bin/env python3
"""Etapa 05: roda os testes unitários e grava resultados/testes.json."""
import re
import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from checkpoint_frentes import ckpt  # noqa: E402

RAIZ = Path(__file__).resolve().parent.parent


def main():
    t0 = time.time()
    r = subprocess.run([sys.executable, "-m", "unittest", "discover", "-s", "testes",
                        "-p", "test_*.py", "-v"],
                       cwd=RAIZ, capture_output=True, text=True)
    m = re.search(r"Ran (\d+) tests", r.stderr)
    resultado = {"ok": r.returncode == 0,
                 "testes": int(m.group(1)) if m else None,
                 "duracao_s": round(time.time() - t0, 3),
                 "saida_tail": (r.stderr or "")[-3000:]}
    ckpt.atomic_write_json(RAIZ / "resultados/testes.json", resultado)
    print(r.stderr[-3000:])
    return r.returncode


if __name__ == "__main__":
    sys.exit(main())
