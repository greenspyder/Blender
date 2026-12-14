#!/usr/bin/env python3
import json, subprocess, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
r = subprocess.run([sys.executable, "testes_ack.py"], cwd=BASE,
                   capture_output=True, text=True)
(BASE / "resultados").mkdir(exist_ok=True)
(BASE / "resultados/testes.json").write_text(json.dumps(
    {"rc": r.returncode, "stdout": r.stdout, "stderr": r.stderr},
    indent=1, ensure_ascii=False) + "\n")
print(r.stdout, r.stderr); sys.exit(r.returncode)
