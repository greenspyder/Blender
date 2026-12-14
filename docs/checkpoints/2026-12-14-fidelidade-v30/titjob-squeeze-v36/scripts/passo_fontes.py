#!/usr/bin/env python3
"""01_fontes v36: confere base v35 fechada (hashes do handoff) + copias
byte-identicas. Hash diverge = parar. Variante centro-plano so hasheada."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V35 = BASE.parent / "titjob-squeeze-v35-2026-12-14"
ESPERADO = {
    "../titjob-squeeze-v35-2026-12-14/RELATORIO_V35.md": "57fc1bffc7cf9659aa05ad8b87b28f06866144c078b8e0fcb3641d357fe4b7c0",
    "../titjob-squeeze-v35-2026-12-14/MANIFESTO_V35.txt": "3817558cdf429c1d6b5891fba66367ab547e9e15c6b6f1fbd05ccc69b3ada309",
    "../titjob-squeeze-v35-2026-12-14/contrato_v35.json": "03fa26568d15846d949b1bfa4e5faec5a48cfac8ab8d8cb4d894d7b75cb0cd63",
    "../titjob-squeeze-v35-2026-12-14/squeeze_v35.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "../titjob-squeeze-v35-2026-12-14/squeeze_v35_blend.gdshader": "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "../titjob-squeeze-v35-2026-12-14/squeeze_v35_quintico.gdshader": "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v36.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v36_blend.gdshader": "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v36_quintico.gdshader": "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "receita_base_v30.json": "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b",
    "squeeze_v36_centroplano.gdshader": None,
    "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros = {}, []
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
linhas = (V35 / "MANIFESTO_V35.txt").read_text().splitlines()
ok = sum(1 for ln in linhas if len(ln.split()) == 2 and sha(V35 / ln.split()[1]) == ln.split()[0])
if ok != len(linhas): erros.append(f"manifesto v35 {ok}/{len(linhas)}")
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes_sha256": fontes, "manifesto_v35_linhas_ok": f"{ok}/{len(linhas)}", "erros": erros},
    indent=1, ensure_ascii=False) + "\n")
print(f"fontes ok, manifesto v35 {ok}/{len(linhas)}, erros={erros}")
raise SystemExit(1 if erros else 0)
