#!/usr/bin/env python3
"""Etapa 01_fontes: fontes FECHADAS da v11 com sha256 esperado.
Hash nao confere = parar. Base v10 verificada + GLB base copiados de
versoes encerradas (v8h/v8i/v9a da frente v9, antes/v10j da v10).
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
"""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
 "BRIEF.json": None,
 "../panties-pele-v10-2026-12-14/RELATORIO.md":
   "0b9c46d92776598b0337345af8b4d615de22bcacf0005bec577599164a033163",
 "../panties-pele-v10-2026-12-14/folha_ass_v9ac_v10bdijkl_semroupa_comroupa_diag_titjob_base_v30.png":
   "2596e1d163471b9c3bbf0b60cc8a64e76d96e81b10ed78c76a279927fa949ef4",
 "../panties-pele-v10-2026-12-14/MANIFESTO_SHA256.txt":
   "ce12d3b387b97dba68f310e5c58cc391ce028a9897fe620c8c2326690e9156b0",
 "proj/antes.glb": "4d0e273415de3a009d3008fd3186b191a33f980ab5251a4b5a4f36ee407e7d40",
 "proj/v8h.glb": "8fe413f867c84decc6a513af2c2ca1e79153944fba48086638357ccecb7335fb",
 "proj/v8i.glb": "a5b07300378f4d57fe55a9c02653d12303f912d31ad886f3f79e7f6df039a975",
 "proj/v9a.glb": "627d513f0978dcd0d794a9b0da04c71bb338aaa7b9d0e8b5ca37d0125b3a7045",
 "proj/v10j.glb": "a0982bbbb5beddd282e1b8238decdc12bc27e3da853ffc95a14b92368facfae5",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {}
for rel, esp in ESPERADO.items():
    p = (BASE / rel).resolve()
    if not p.exists():
        print("FONTE AUSENTE:", rel); sys.exit(2)
    h = sha(p); fontes[rel] = h
    if esp and h != esp:
        print("HASH DIVERGE:", rel, h, "!=", esp); sys.exit(3)
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(
    json.dumps({"fontes_sha256": fontes}, indent=1, ensure_ascii=False) + "\n")
print("fontes ok:", len(fontes))
