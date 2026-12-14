"""python -m checkpoint scan <raiz>   — mostra frentes órfãs e o plano de retomada (não executa etapas; só apaga restos .tmp de escrita interrompida)."""
import sys
from pathlib import Path
from . import ckpt

if len(sys.argv) == 3 and sys.argv[1] == "scan":
    print(ckpt.format_plan(ckpt.scan(Path(sys.argv[2]))))
else:
    print(__doc__)
