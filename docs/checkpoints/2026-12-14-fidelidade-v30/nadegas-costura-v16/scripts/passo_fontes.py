#!/usr/bin/env python3
"""Etapa 01_fontes v16: base v15 FECHADA por hash (brief, com DONE
corrigido 118f0211...3fa6... - grafia com 3 extra ignorada, conferido
no disco). Hash nao confere = parar. Coordenacao pelve/panties/peca/
unificado: receita por hash, sem empilhar - so spec v15 + hibana.glb
abaixo; nenhuma saida de frente viva entra. H16 perfeito nao iterar;
cap/bico tL rejeitado, vestido ok (fora desta frente, nao tocados).
Protegidos/proj-hibana suja HEAD f483e6f intocados."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V15 = "/home/hatch/workspace/scratch/nadegas-costura-v15-2026-12-14"
ESPERADO = {
 "v15_RELATORIO.md": (f"{V15}/RELATORIO.md",
   "d26cf6976cac4ab91806e71b764e83a6685a888dc104bc696712dc33588cef4c"),
 "v15_folha.png": (f"{V15}/sheets/folha_costura_v15.png",
   "8ffa4d463eb81afdc9aa8403799d32b12ba65a01bfcdfc6c8c4650dd09bc9d7e"),
 "v15_stats.json": (f"{V15}/out/stats_v15.json",
   "95a4c2c1adf0d3cdc76d77553502160d2f0bf649c3ce3dc3c965edc0f88dc2ea"),
 "v15_julgamento.md": (f"{V15}/out/julgamento.md",
   "a47fec73103f587392bd447a9afa25c4f724d53d82e59c18391b68a8e4c56d48"),
 "v15_spec_ass_d55.json": (f"{V15}/out/spec_ass_d55.json",
   "8e3db45d2d98d6c3b515610f58069522a09e9dcdb9f4e45775a3bc9140948a25"),
 "v15_spec_ride_d55.json": (f"{V15}/out/spec_ride_d55.json",
   "41b043a7eb6afa1769f874ee347b6cf94f25c540a98dcc25eb6806968b66cf5c"),
 "v15_MANIFEST.sha256": (f"{V15}/MANIFEST.sha256",
   "6bb91a6d2386edd2814cdd8c43b079f67800d9ff8b2143ae83013eab857e9236"),
 "v15_checkpoint.json": (f"{V15}/checkpoint.json",
   "036129110e9f4343e0e8f21e210003d6837cb3f8e52ad9768e46807aa4591f7a"),
 "v15_DONE": (f"{V15}/DONE",
   "118f02116a9b037df90475b3fa646902e13e1ab10693d9070e0a2f11841c37bb"),
 "hibana.glb": ("/home/hatch/workspace/scratch/nadegas-costura-v16-2026-12-14/game16/assets/hibana.glb",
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
                "coordenacao": "pelve/panties/peca/unificado: sem empilhar; receita = spec v15 + hibana.glb por hash acima; H16 perfeito/tL rejeitado/vestido ok preservados (fora desta frente); protegidos intocados"},
               indent=1, ensure_ascii=False) + "\n")
print("fontes ok:", list(fontes))
