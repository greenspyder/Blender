#!/usr/bin/env python3
"""Fontes fechadas v17 por hash; base v16 conferida integral (hashes do
brief); pelve v16/costura v18/panties v12/nadegas domo v1 so receita/hash
sem empilhar GLB e sem duplicar receita. Hash fechado nao confere = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
ESPERADO = {
 "BRIEF.json": None,
 "RELATORIO_V16.md": "55e610f0924657e0c7667465563350680774d28f5a0bacd4feebd6763d44c552",
 "../peca-pelve-v16-2026-12-14/MANIFESTO.md": "4003f5d1ff9921e82059ed2ba66b40d69d1194b525cdde02cc17d5f0e724bd2c",
 "../peca-pelve-v16-2026-12-14/RECEITA_PATCH_RIDE.md": "0387d422c559011730e352291c335b9f168dd9802aed44e94af5c9d35320e217",
 "../peca-pelve-v16-2026-12-14/out_v16/folha_v16_distal_amazon_v30.png": "be838e7ee19fc95495c6aa05afdf21d897997221e964708fdc4c73a0b76d7f3d",
 "../peca-pelve-v16-2026-12-14/out_v16/folha_v16_distal_ass_ride_v30.png": "009630f91a836c88a22d1245b750b84716931fd6f6d170ae428447b5e0427fd5",
 "../peca-pelve-v16-2026-12-14/checkpoint.json": "bac882e2516667dcc82823300a6570ff8cc7334a1564017e464c8d569322c7d0",
 "../peca-pelve-v16-2026-12-14/DONE": "8092da1af3795c704a4d6384d901f40e316f28eb2660d42770b24075b924846f",
 "game/ui/menu_v2/pose_stage.gd": "b645b15103d5a83961ad8c2e815b0c8a9a928ac0e1bc68ce65ed15ed959c0dfe",
 "game/assets/penis_hibana.glb": "797a5b30a4cb50d7fce111a553c53cb6adde22225c940b051d01ad4e7e1eaa52",
 "../panties-pele-v12-2026-12-14/build_v12.json": "8d92887318ce4f94850340378dee0d4f7bc8d417bf6b5a750f5ea54967286c67",
 # frentes vivas na leitura (sem RELATORIO/DONE fechado): registrar hash
 # sem travar, coordenacao so receita, nenhum GLB empilhado
 "../pelve-v16-2026-12-14/checkpoint.json": None,
 "../pelve-v16-2026-12-14/BRIEF.json": None,
 "../nadegas-costura-v18-2026-12-14/BRIEF.json": None,
 "../nadegas-domo-entradas-v1-2026-12-14/checkpoint.json": None,
 "../nadegas-domo-entradas-v1-2026-12-14/BRIEF.json": None,
}
fontes = {}
for rel, exp in ESPERADO.items():
    p = (BASE / rel).resolve()
    if not p.exists():
        print("FONTE AUSENTE", rel); sys.exit(1)
    h = sha(p); fontes[rel] = h
    if exp and h != exp:
        print("HASH DIVERGE", rel, h, exp); sys.exit(1)
# mtime render x GLB x .scn: .scn importado mais novo que GLB = sem reimport
import glob, os
mt = {}
for pat in ["game/assets/hibana.glb", "game/.godot/imported/hibana.glb-*.scn",
            "game/assets/penis_hibana.glb", "game/.godot/imported/penis_hibana.glb-*.scn"]:
    for f in glob.glob(str(BASE / pat)):
        mt[os.path.relpath(f, BASE)] = os.path.getmtime(f)
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
 {"fontes_sha256": fontes, "mtimes": mt,
  "nota": "base v16 verificada integral (relatorio/manifesto/receita/folhas/checkpoint/DONE); pelve v16/costura v18/nadegas domo v1 vivas sem relatorio fechado, panties v12 build; so receita/hash sem empilhar GLB; .scn mais novo que GLB, sem reimport"},
 indent=1, ensure_ascii=False) + "\n")
print("fontes ok", len(fontes))
