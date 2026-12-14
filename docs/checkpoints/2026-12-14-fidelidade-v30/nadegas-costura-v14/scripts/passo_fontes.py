#!/usr/bin/env python3
"""Etapa 01_fontes v14: fontes FECHADAS (v13 encerrada) com sha256 esperado.
Hash nao confere = parar. Coordenacao pelve/panties/peca/unificado: receita
por hash, sem empilhar - esta frente parte SO do spec v13 + hibana.glb
abaixo; nenhuma saida de frente viva (pelve/panties/peca/unificado) entra.
H16/tL pre/vestido preservados (fora desta frente, nao tocados)."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
 "v13_RELATORIO.md": ("/home/hatch/workspace/scratch/nadegas-costura-v13-2026-12-14/RELATORIO.md",
   "985c76861488945684f6778266be29bd89093043136ca8dee12efbf2faebf470"),
 "v13_folha.png": ("/home/hatch/workspace/scratch/nadegas-costura-v13-2026-12-14/renders13/folha_costura_v13.png",
   "87c298c1b83438692376d2aa7eb5dda2212908ee8ceecf260c14c2f84a3badba"),
 "v13_stats.json": ("/home/hatch/workspace/scratch/nadegas-costura-v13-2026-12-14/out13/stats_v13.json",
   "9c8147a86a959d2a80c1b1a0f334330b4e93934a4bf3598a203e419dbb8e3d2a"),
 "v13_spec_ass_d55.json": ("/home/hatch/workspace/scratch/nadegas-costura-v13-2026-12-14/out13/spec_ass_d55.json",
   "056794f5cc90a708249f90989b3c61d36e64ec1f31bd3109b334740c03a35229"),
 "v13_spec_ride_d55.json": ("/home/hatch/workspace/scratch/nadegas-costura-v13-2026-12-14/out13/spec_ride_d55.json",
   "41b043a7eb6afa1769f874ee347b6cf94f25c540a98dcc25eb6806968b66cf5c"),
 "hibana.glb": ("/home/hatch/workspace/scratch/nadegas-costura-v13-2026-12-14/game13/assets/hibana.glb",
   "4d43f071ffb01949d675c6bce3c22075f4d9279241125ae81c655247b7fe4bb6"),
 "raw_ass.json": ("/home/hatch/workspace/scratch/nadegas-costura-v12-2026-12-14/out/raw_ass.json",
   "c7a79146846a803efa00e220f5f45bc8768ac0425feb6f8c3fa01885ccc84ca4"),
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {"BRIEF.json": sha(BASE / "BRIEF.json")}
for nome, (path, esperado) in ESPERADO.items():
    h = sha(path)
    if h != esperado:
        print(f"ERRO fonte {nome} hash {h} != esperado {esperado} ({path})", file=sys.stderr)
        raise SystemExit(2)
    fontes[nome] = h
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(
    json.dumps({"fontes_sha256": fontes,
                "coordenacao": "pelve/panties/peca/unificado: sem empilhar; receita = spec v13 + hibana.glb por hash acima; H16/tL pre/vestido preservados (fora desta frente)"},
               indent=1, ensure_ascii=False) + "\n")
print("fontes ok:", list(fontes))
