#!/usr/bin/env python3
"""Fontes fechadas v15 por hash; pelve v14/costura v14/panties v12 so
receita/hash (sem RELATORIO fechado na leitura, declarado), nenhum GLB
empilhado. Hash nao confere = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
ESPERADO = {
 "BRIEF.json": None,
 "RELATORIO_V14.md": "15b1e5ab3295745f7a7a89078d24d05d683a5a3ecd5dc2e8f3092af91110e234",
 "../peca-pelve-v14-2026-12-14/MANIFESTO.md": "1e6c7ec5c3139a93008f111b45963e4f88f4a8966cb78061e4b5aac2bae402d4",
 "../peca-pelve-v14-2026-12-14/out_v14/folha_v14_distal_amazon_v30.png": "94a2f427c435453efe6be18e84a96ed4bb4d5a7486dda2fbbb9953dfe006eaf2",
 "../peca-pelve-v14-2026-12-14/out_v14/folha_v14_distal_ass_ride_v30.png": "9f40a50159522c2142c56e2c7eebb6ece1858d444180d17de078ebf9e167c4fe",
 "../peca-pelve-v14-2026-12-14/checkpoint.json": "3a8358b7c771a5e123110084a688cee4f5a797fd915f70845b266431f56b2d66",
 "../peca-pelve-v14-2026-12-14/DONE": "3563dd5e1f4913b499047029b79306ee4029f49123867ea614bf9b6422b388c7",
 "game/ui/menu_v2/pose_stage.gd": "b645b15103d5a83961ad8c2e815b0c8a9a928ac0e1bc68ce65ed15ed959c0dfe",
 "game/assets/penis_hibana.glb": "797a5b30a4cb50d7fce111a553c53cb6adde22225c940b051d01ad4e7e1eaa52",
 "../pelve-v14-2026-12-14/BRIEF.json": "c781d9df82ff0431583528106774e5013ff578def8495e3d0cc8dd3f32d3cdad",
 "../pelve-v14-2026-12-14/out/folha_v14_poses_v12_v13_v14_v30.png": None,  # lido 56281abf..., frente viva, nao travar
 "../nadegas-costura-v14-2026-12-14/out/stats_v14.json": "00e7557290635f731bbf7b3bdbbd283388bc435bb485a03de0436b6f9b3ecba2",
 "../nadegas-costura-v14-2026-12-14/out/spec_ride_d55.json": "41b043a7eb6afa1769f874ee347b6cf94f25c540a98dcc25eb6806968b66cf5c",
 "../panties-pele-v12-2026-12-14/build_v12.json": "8d92887318ce4f94850340378dee0d4f7bc8d417bf6b5a750f5ea54967286c67",
 "../panties-pele-v12-2026-12-14/BRIEF.json": "b60bf88e8fc19aff52093cbd27b3f911a0e407d0b554ab447f3d9a0f1d12eeb6",
}
# folha pelve v14: hash registrado na leitura, frente viva pode refazer ->
# registrar sem travar (receita, nao fonte fechada)
ESPERADO["../pelve-v14-2026-12-14/out/folha_v14_poses_v12_v13_v14_v30.png"] = None
fontes = {}
for rel, exp in ESPERADO.items():
    p = (BASE / rel).resolve()
    if not p.exists():
        print("FONTE AUSENTE", rel); sys.exit(1)
    h = sha(p); fontes[rel] = h
    if exp and h != exp:
        print("HASH DIVERGE", rel, h, exp); sys.exit(1)
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
 {"fontes_sha256": fontes,
  "nota": "base v14 verificada coordenador (relatorio/manifesto/folhas/checkpoint/DONE); pelve v14/costura v14/panties v12 sem RELATORIO fechado na leitura, so receita/hash; nenhum GLB empilhado, sem reimport"},
 indent=1, ensure_ascii=False) + "\n")
print("fontes ok", len(fontes))
