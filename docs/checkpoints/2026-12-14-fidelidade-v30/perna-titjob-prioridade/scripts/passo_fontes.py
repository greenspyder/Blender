#!/usr/bin/env python3
"""01_fontes perna: base V t10 fechada por hash + pivo Lucas 13:29
(bico W parado/rejeitado, vestido ok, prioridade perna)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; SCR = BASE.parent
V = SCR / "titjob-protoV-2026-12-14"
ESP = {"RELATORIO_V.md": "7366407f14d1f39ed73c1d07b1114dc0ce0771f60ef5528f1c08c51378fbd02f",
       "proj/cage_V20_t10.glb": "7ccfebebd4e5917cf62a7020185922cda0fff263d9fd52008ab38d48b88e29f8"}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {}
for rel, esp in ESP.items():
    got = sha(V / rel); assert got == esp, (rel, got)
    fontes[f"titjob-protoV/{rel}"] = got
fontes["BRIEF.json"] = sha(BASE / "BRIEF.json")
fontes["pivo"] = "Lucas 2026-12-14 13:29: bico W parado, vestido ok, prioridade perna/bracos/maos/rosto"
iface = {n: (SCR / n).is_dir() for n in ("titjob-bracos-v6-2026-12-14", "maos-v15-2026-12-14",
         "titjob-squeeze-v26-2026-12-14", "corpo-unificado-v11-2026-12-14")}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes_sha256": fontes, "interface_disco_sem_empilhar": iface}, indent=1, ensure_ascii=False) + "\n")
print("fontes OK", fontes, iface)
