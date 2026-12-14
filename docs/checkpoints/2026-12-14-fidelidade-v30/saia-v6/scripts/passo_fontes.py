#!/usr/bin/env python3
"""01_fontes saia v6: confere hashes fechados da v5 (relatorio, folha
complemento, GLB v5b, manifesto 201 linhas). Hash nao confere = parar."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V5 = BASE.parent / "saia-v5-2026-12-14"
ESPERADO = {
    "RELATORIO_SAIA_V5.md": "38ebd9120b21529ef25c268aae1e544ee0259586885729db0c70537cb854d652",
    "folhas/folha_complemento_saia_v3b_v5a_v5b_v5c_v30.png": "88def3bdbb8e45b8225ca8cd3b65e785854cc406ccf0d1c08e7d9ebda0cf649a",
    "proj/v5b.glb": "3a06daa83bfa0e7e24ed69a81c9d987077b111d58c312f115e8c9df103275969",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {"BRIEF.json": sha(BASE / "BRIEF.json")}
for rel, esp in ESPERADO.items():
    h = sha(V5 / rel)
    assert h == esp, f"hash diverge {rel}: {h} != {esp}"
    fontes[f"../saia-v5-2026-12-14/{rel}"] = h
man = (V5 / "MANIFESTO_SHA256.txt").read_text().splitlines()
assert len(man) == 201, f"manifesto v5 linhas={len(man)} != 201"
fontes["../saia-v5-2026-12-14/MANIFESTO_SHA256.txt"] = sha(V5 / "MANIFESTO_SHA256.txt")
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes_sha256": fontes, "manifesto_v5_linhas": len(man),
     "clause": "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."},
    indent=1, ensure_ascii=False) + "\n")
print("fontes ok:", fontes)
