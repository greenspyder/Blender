#!/usr/bin/env python3
"""01_fontes saia v7: confere hashes fechados da v6 (relatorio, folhas,
manifesto 140 linhas, checkpoint, GLB v6a). Hash nao confere = parar."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V6 = BASE.parent / "saia-v6-2026-12-14"
ESPERADO = {
    "RELATORIO_SAIA_V6.md": "59734144f417477dd770ac14c6c1f555eb9b0e270defe8812ad645b1b630dbb0",
    "folhas/folha_complemento_saia_v5b_v6_v30.png": "1eaaf913c32c67333b558b0b326f843edc202ee86f100dcf5db916f54ac64804",
    "folhas/folha_semroupa_v5b_v6.png": "6891201fa475e62d9455ce43918e64c8ad00103cb5ad79c246d5a1d4bbf1e5a5",
    "MANIFESTO_SHA256.txt": "8e37e95a4ad81b8266fb0c3eae2b5401a6bd8b82acd65979da7fd61df0f5ef01",
    "checkpoint.json": "aef961bb44e2a1e36a7c6767d8c1a3cb1c261dd367f4ec59709c0a1587220b02",
    "out/v6a.glb": "e0923ecbe5e05d2bed9ab7c9f24ba47dbfc52259c8e10785136d1122654a5e00",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {"BRIEF.json": sha(BASE / "BRIEF.json")}
for rel, esp in ESPERADO.items():
    h = sha(V6 / rel)
    assert h == esp, f"hash diverge {rel}: {h} != {esp}"
    fontes[f"../saia-v6-2026-12-14/{rel}"] = h
man = (V6 / "MANIFESTO_SHA256.txt").read_text().splitlines()
assert len(man) == 140, f"manifesto v6 linhas={len(man)} != 140"
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes_sha256": fontes, "manifesto_v6_linhas": len(man),
     "clause": "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."},
    indent=1, ensure_ascii=False) + "\n")
print("fontes ok:", fontes)
