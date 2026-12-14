#!/usr/bin/env python3
"""Etapa 01_fontes v15: base v14 FECHADA por hash (tarefa). Hash nao
confere = parar. Coordenacao pelve/panties/peca/unificado: receita por
hash, sem empilhar - so spec v14 + hibana.glb abaixo; nenhuma saida de
frente viva entra. H16 perfeito nao iterar; tL rejeitado/vestido ok
(fora desta frente, nao tocados)."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V14 = "/home/hatch/workspace/scratch/nadegas-costura-v14-2026-12-14"
ESPERADO = {
 "v14_RELATORIO.md": (f"{V14}/RELATORIO.md",
   "0baa6439f4fbd191f27f104ae7c31317c1cd4773d6ddc76e552a56193f36aa13"),
 "v14_folha.png": (f"{V14}/sheets/folha_costura_v14.png",
   "b8219f02543cab7b545cfb7ca464e65210c8d866dcc98d1d20213b1885eefc8b"),
 "v14_stats.json": (f"{V14}/out/stats_v14.json",
   "00e7557290635f731bbf7b3bdbbd283388bc435bb485a03de0436b6f9b3ecba2"),
 "v14_spec_ass_d55.json": (f"{V14}/out/spec_ass_d55.json",
   "79a72e6d92b0952c08ff22a682c9fe8517cd88177369f3c4643a6c4b1b5ada1b"),
 "v14_spec_ride_d55.json": (f"{V14}/out/spec_ride_d55.json",
   "41b043a7eb6afa1769f874ee347b6cf94f25c540a98dcc25eb6806968b66cf5c"),
 "v14_MANIFEST.sha256": (f"{V14}/MANIFEST.sha256",
   "c2e8ebd735006c5e6349a064d2da3e14c5ef2b1f4fca997eb68b1403b2b5b264"),
 "v14_checkpoint.json": (f"{V14}/checkpoint.json",
   "06dbdd829aff8c06879abcf03a3929a9157321f9b92a6356c26ded33b142694a"),
 "v14_DONE": (f"{V14}/DONE",
   "db0a68b8f973c480203947648eb4a79841200808d3ecc8b5f5e5374c62aee022"),
 "hibana.glb": ("/home/hatch/workspace/scratch/nadegas-costura-v15-2026-12-14/game15/assets/hibana.glb",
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
                "coordenacao": "pelve/panties/peca/unificado: sem empilhar; receita = spec v14 + hibana.glb por hash acima; H16/tL/vestido preservados (fora desta frente)"},
               indent=1, ensure_ascii=False) + "\n")
print("fontes ok:", list(fontes))
