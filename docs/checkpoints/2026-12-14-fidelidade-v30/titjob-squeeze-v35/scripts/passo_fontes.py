#!/usr/bin/env python3
"""01_fontes v35: confere base v34 fechada (hashes do handoff) + copias
byte-identicas. Hash diverge = parar. Variante quintica so hasheada."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V34 = BASE.parent / "titjob-squeeze-v34-2026-12-14"
ESPERADO = {
    "../titjob-squeeze-v34-2026-12-14/RELATORIO_V34.md": "4973a46e8cdd3f04ece12e7dc6fd052c3b55126ca74a7d39313ebb8df5ac9a06",
    "../titjob-squeeze-v34-2026-12-14/MANIFESTO_V34.txt": "c7a70245edb6566411b4776d012e2f9213e3819078fcf0417667c9b0305dc68c",
    "../titjob-squeeze-v34-2026-12-14/contrato_v34.json": "161ad02a88526c9549f9b50b099ac7cbe1b20271338255e227fa92e0b9adb23d",
    "../titjob-squeeze-v34-2026-12-14/checkpoint.json": "60a317219a075eeeccaa94d9d33693ef5f8651fdbde4c281c4fcca2009acd42a",
    "../titjob-squeeze-v34-2026-12-14/DONE": "766080b248e5aa5cfbf2970c9dbf0f0f7ee0e8559a9e0a48a9213f4c81e298ce",
    "../titjob-squeeze-v34-2026-12-14/squeeze_v34_blend.gdshader": "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v35.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v35_blend.gdshader": "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "receita_base_v30.json": "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b",
    "squeeze_v35_quintico.gdshader": None,
    "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros = {}, []
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
linhas = (V34 / "MANIFESTO_V34.txt").read_text().splitlines()
ok = sum(1 for ln in linhas if len(ln.split()) == 2 and sha(V34 / ln.split()[1]) == ln.split()[0])
if ok != len(linhas): erros.append(f"manifesto v34 {ok}/{len(linhas)}")
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes_sha256": fontes, "manifesto_v34_linhas_ok": f"{ok}/{len(linhas)}", "erros": erros},
    indent=1, ensure_ascii=False) + "\n")
print(f"fontes ok, manifesto v34 {ok}/{len(linhas)}, erros={erros}")
raise SystemExit(1 if erros else 0)
