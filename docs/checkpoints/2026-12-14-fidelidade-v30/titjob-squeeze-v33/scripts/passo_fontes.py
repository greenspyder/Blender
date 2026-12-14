#!/usr/bin/env python3
"""01_fontes v33: confere base v32 fechada + copias byte-identicas. Hash diverge = parar."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V32 = BASE.parent / "titjob-squeeze-v32-2026-12-14"
ESPERADO = {
    "../titjob-squeeze-v32-2026-12-14/RELATORIO_V32.md": "45b8f8c34d0366a28c9b195d700cd9782667761090b297b031c4fd07b67699af",
    "../titjob-squeeze-v32-2026-12-14/MANIFESTO_V32.txt": "653a0019f5b558218360fbabcb03b8326d1625fbb7f854d23f01fa68ad3c94c6",
    "../titjob-squeeze-v32-2026-12-14/contrato_v32.json": "74efa4890733fbda56f25e4c9b74fee94658ab959f3cd61ad6231cdcfa7dcc5f",
    "../titjob-squeeze-v32-2026-12-14/checkpoint.json": "480281208d35cc4b7af0ec7a65e5b395c56ab3bde8f5758101903d795adb9afa",
    "../titjob-squeeze-v32-2026-12-14/DONE": "580b615d42a2b2f3ca3a008c91ee2296fe977d3db086782ce275368772012134",
    "squeeze_v33.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "receita_base_v30.json": "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b",
    "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros = {}, []
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
# manifesto v32 integro linha a linha (17/17)
linhas = (V32 / "MANIFESTO_V32.txt").read_text().splitlines()
ok = sum(1 for ln in linhas if len(ln.split()) == 2 and sha(V32 / ln.split()[1]) == ln.split()[0])
if ok != len(linhas): erros.append(f"manifesto v32 {ok}/{len(linhas)}")
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes_sha256": fontes, "manifesto_v32_linhas_ok": f"{ok}/{len(linhas)}", "erros": erros},
    indent=1, ensure_ascii=False) + "\n")
print(f"fontes ok, manifesto v32 {ok}/{len(linhas)}, erros={erros}")
raise SystemExit(1 if erros else 0)
