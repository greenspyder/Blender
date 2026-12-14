#!/usr/bin/env python3
"""Etapa 01_fontes v17: base v16 FECHADA por hash (hashes integrais da
tarefa, conferidos no disco). Hash nao confere = parar.
Coordenacao pelve/panties/peca/unificado: receita por hash, sem
empilhar - so spec v16 + hibana.glb abaixo; nenhuma saida de frente
viva entra. H16 perfeito nao iterar; cap/bico tL rejeitado, vestido
ok (fora desta frente, nao tocados). Protegidos intocados."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V16 = "/home/hatch/workspace/scratch/nadegas-costura-v16-2026-12-14"
ESPERADO = {
 "v16_RELATORIO.md": (f"{V16}/RELATORIO.md",
   "e2a9556a8c5f74414d8a4995b7765d0574f7217e099c37bbf25897bedd288ffe"),
 "v16_folha.png": (f"{V16}/sheets/folha_costura_v16.png",
   "63aeb527a52ff8fe8947caa1d9274b0e48a8a6affd58212b117973477f5285aa"),
 "v16_stats.json": (f"{V16}/out/stats_v16.json",
   "7a817d5a7e1824e3d13215b323377051b081bfe16a2fde957447cc4b7200786a"),
 "v16_julgamento.md": (f"{V16}/out/julgamento.md",
   "f62f5c6f244b88e9c37e3b56b5596d73104c142ad5d8e4f6588e6d1b7a6e13b9"),
 "v16_spec_ass_d40.json": (f"{V16}/out/spec_ass_d40.json",
   "d72df4334c3dc8f99de0d1a435f588ba0dc44fd7e17e9013e4f6428d46cf7719"),
 "v16_spec_ass_d55.json": (f"{V16}/out/spec_ass_d55.json",
   "1e92554fa7386faf6a4c6533653e177a4be2a34df0aa3faeeede4800a1134b70"),
 "v16_spec_ass_d70.json": (f"{V16}/out/spec_ass_d70.json",
   "c43dba23a3b0a11b997376cd1e2ad7d372fabd74c9d14a42176c1fa94ebb6ff6"),
 "v16_spec_ride_d55.json": (f"{V16}/out/spec_ride_d55.json",
   "41b043a7eb6afa1769f874ee347b6cf94f25c540a98dcc25eb6806968b66cf5c"),
 "v16_MANIFEST.sha256": (f"{V16}/MANIFEST.sha256",
   "e9162e7c578f77799c1093fb7fec76e58d14d3d52bca1bffdcb55de1a6256804"),
 "v16_checkpoint.json": (f"{V16}/checkpoint.json",
   "d8880445d5417de16533b46b019a63af007f9af436ea4da77a6d9e94aec9b1dc"),
 "v16_DONE": (f"{V16}/DONE",
   "e8be583d8c26d3c96f37eeaf422bf0006c2395d19bf69dc3df266a666e81dbfc"),
 "hibana.glb": ("/home/hatch/workspace/scratch/nadegas-costura-v17-2026-12-14/game17/assets/hibana.glb",
   "4d43f071ffb01949d675c6bce3c22075f4d9279241125ae81c655247b7fe4bb6"),
 "raw_ass.json": ("/home/hatch/workspace/scratch/nadegas-costura-v12-2026-12-14/out/raw_ass.json",
   "c7a79146846a803efa00e220f5f45bc8768ac0425feb6f8c3fa01885ccc84ca4"),
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {"BRIEF.json": sha(BASE / "BRIEF.json")}
for nome, (path, esperado) in ESPERADO.items():
    h = sha(path)
    if h != esperado:
        print(f"ERRO fonte {nome} hash {h} != esperado {esperado} ({path})")
        raise SystemExit(2)
    fontes[nome] = h
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(
    json.dumps({"fontes_sha256": fontes,
                "coordenacao": "pelve/panties/peca/unificado: sem empilhar; receita = spec v16 + hibana.glb por hash acima; H16 perfeito/tL rejeitado/vestido ok preservados (fora desta frente); protegidos intocados"},
               indent=1, ensure_ascii=False) + "\n")
print("fontes ok:", list(fontes))
