#!/usr/bin/env python3
"""Etapa 01_fontes: fontes FECHADAS hash-pinadas. Hash nao confere = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
 "BRIEF.json": None,
 "../perna-titjob-aplicacao-2026-12-14/RELATORIO.md":
   "e6b920409a4671626647fd303a5140a0c35f32e480485dbc827b528eb9978638",
 "../perna-titjob-aplicacao-2026-12-14/sheets/folha_v30_perna_aplicacao.png":
   "0c6e3aa7bbabf08f026bac0081015a04574f147d8e4243d0f1d9e472360c78c5",
 "../perna-titjob-aplicacao-2026-12-14/MANIFESTO.sha256":
   "4ae9216f6f4685d3f3cff15363eb7235f6bd22e8760b9add430474bf63149782",
 "proj/cage_perna_p012.glb":
   "92fb357367d6ae4250862702e88d8ce4af02954e606dd432a57cfdd9c3cee20b",
 "proj/cage_V20_t10.glb":
   "7ccfebebd4e5917cf62a7020185922cda0fff263d9fd52008ab38d48b88e29f8",
 "proj/dicts/depoisO1.json":
   "368e74b49ce91cbe48c6d73f6dce8fdcec5b526523d36a93d6f0c232828ddebe",
 "v30_f080.png":
   "d8b89d76e4b00a18963a95f2c4efeab16faa80337726de284ecf2ff2a00d211b",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {}
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp:
        print(f"HASH NAO CONFERE {rel}: {h} != {esp}"); sys.exit(1)
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes_sha256": fontes,
     "nota": "base aplicacao P0-P2 verificada (manifesto 17/17); P3 eixo/costura "
             "em curso em perna-titjob-v2 (so stub no disco), coordenar por hash; "
             "prioridade paralela pior (virilha 4,654/p99 1,878) nao empilhada; "
             "H16/pre-tL/vestido preservados; sem integracao/commit/push"},
    indent=1, ensure_ascii=False) + "\n")
print("fontes ok:", fontes)
