#!/usr/bin/env python3
"""01_fontes v34: confere base v33 fechada (hashes do handoff) + copias
byte-identicas. Hash diverge = parar. Variante blend so hasheada (sem
esperado: e o objeto novo da frente, registrado em out/fontes.json)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V33 = BASE.parent / "titjob-squeeze-v33-2026-12-14"
ESPERADO = {
    "../titjob-squeeze-v33-2026-12-14/RELATORIO_V33.md": "65583dd8185c22ea8f79074474dacb2f7d8173d2149d43f660c663d03e0fd017",
    "../titjob-squeeze-v33-2026-12-14/MANIFESTO_V33.txt": "ac1e8090dbb3f0dbd40703e42c04326b3cce3b366f998e7b02c7839cbac625ac",
    "../titjob-squeeze-v33-2026-12-14/contrato_v33.json": "b935a64957f6d7ad40a4e0920311f66cf921ca505d5a3b30e41ae6122796c013",
    "../titjob-squeeze-v33-2026-12-14/checkpoint.json": "4bf8a4dd5346fc402ba19172679628012466d555f7500610d4e5898effed8379",
    "../titjob-squeeze-v33-2026-12-14/DONE": "874cd198ba69c9e47b7633b17da43f76e8cc6b547ccc300a11fcc1f072d4e687",
    "squeeze_v34.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "receita_base_v30.json": "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b",
    "squeeze_v34_blend.gdshader": None,
    "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros = {}, []
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
# manifesto v33 integro linha a linha (12/12)
linhas = (V33 / "MANIFESTO_V33.txt").read_text().splitlines()
ok = sum(1 for ln in linhas if len(ln.split()) == 2 and sha(V33 / ln.split()[1]) == ln.split()[0])
if ok != len(linhas): erros.append(f"manifesto v33 {ok}/{len(linhas)}")
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes_sha256": fontes, "manifesto_v33_linhas_ok": f"{ok}/{len(linhas)}", "erros": erros},
    indent=1, ensure_ascii=False) + "\n")
print(f"fontes ok, manifesto v33 {ok}/{len(linhas)}, erros={erros}")
raise SystemExit(1 if erros else 0)
