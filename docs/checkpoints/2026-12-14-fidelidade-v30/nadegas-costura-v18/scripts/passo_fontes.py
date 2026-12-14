#!/usr/bin/env python3
"""Etapa 01_fontes v18: base v17 FECHADA por hash (hashes da tarefa,
conferidos no disco). Hash nao confere = parar.
Coordenacao nadegas-domo/entradas v1 e pelve v16 + pelve/panties/peca/
unificado: receita por hash, sem duplicar/empilhar - so spec v16 (via
canal, base geometrica) + hibana.glb; nenhuma saida de frente viva
entra. H16 perfeito nao iterar; tL rejeitado/vestido ok preservados.
Protegidos intocados."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V17 = "/home/hatch/workspace/scratch/nadegas-costura-v17-2026-12-14"
ESPERADO = {
 "v17_RELATORIO.md": (f"{V17}/RELATORIO.md",
   "0293a5c6117e5211f129c8d2a41087489c91351ec30041e5ff2e955abd515321"),
 "v17_folha.png": (f"{V17}/sheets/folha_costura_v17.png",
   "2812c205ea7ca9e9468dab7048e96379fd2c10901e791269a3bc95724cb9a57d"),
 "v17_stats.json": (f"{V17}/out/stats_v17.json",
   "1d95afc7d21c2bcc794e717af732ad6c40174b3ec30316d83d4a9860b9e9465e"),
 "v17_MANIFEST.sha256": (f"{V17}/MANIFEST.sha256",
   "e8c5f7e48cfc89f4369657ee8fe353fe8cf5974e7950784eab133ba34c1ef25e"),
 "v17_checkpoint.json": (f"{V17}/checkpoint.json",
   "37db3a54663354c8bee7764a3e4c472c5b7e22183414b66118bb0115453379e3"),
 "v17_spec_ass_d55.json": (f"{V17}/out/spec_ass_d55.json",
   "257aeeb3372089de400ffc8d90853f56619078f7777b785bc005fb57fa28db27"),
 "v17_spec_ride_d55.json": (f"{V17}/out/spec_ride_d55.json",
   "41b043a7eb6afa1769f874ee347b6cf94f25c540a98dcc25eb6806968b66cf5c"),
 "hibana.glb": ("/home/hatch/workspace/scratch/nadegas-costura-v18-2026-12-14/game18/assets/hibana.glb",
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
                "coordenacao": "nadegas domo/entradas v1 + pelve v16 + pelve/panties/peca/unificado: sem duplicar/empilhar; receita = spec v16 geometrica + fairing v18 + hibana.glb por hash acima; H16 perfeito/tL rejeitado/vestido ok preservados; protegidos intocados"},
               indent=1, ensure_ascii=False) + "\n")
print("fontes ok:", list(fontes))
