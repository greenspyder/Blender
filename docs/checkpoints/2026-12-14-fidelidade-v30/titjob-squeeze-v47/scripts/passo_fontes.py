#!/usr/bin/env python3
"""01_fontes v47: confere base v46 fechada por hash integral
(RELATORIO/MANIFESTO 17 linhas/checkpoint/DONE/contrato/guarda v46
importada so p/ provar furos) + v45 historico + copias v47
byte-identicas dos 4 shaders e da receita. Hash diverge = parar.
Nao captura snapshot (so etapa 02, uma vez, apos sinteticos)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
    "../titjob-squeeze-v46-2026-12-14/RELATORIO_V46.md": "8e8f488907944adf3bf519682adeb118064ee0778ecfb9d35800a29c23805a6e",
    "../titjob-squeeze-v46-2026-12-14/MANIFESTO_V46.txt": "506b4ab8ede09a43f8ddb3aa52b2143db0fd04b938cc2e848fcebc1fb6092961",
    "../titjob-squeeze-v46-2026-12-14/checkpoint.json": "b1febcda858001667fab453402fa112c6915af7e9790a79c2c1022804fdd302b",
    "../titjob-squeeze-v46-2026-12-14/DONE": "627de446ee8f930b0a1eaa094f6abaa620839dc1970c09fcd47c62408b1933da",
    "../titjob-squeeze-v46-2026-12-14/contrato_v46.json": "38ace164410c2f5a5a02ba23113866279e3da7fe01c159c457b27a945ee385ff",
    "../titjob-squeeze-v46-2026-12-14/scripts/guarda_snapshot_v46.py": "f4047bc1eeb7753fedb9eb98706a2407b861fe3a96957927d09a29f2e8ac9e7d",
    "../titjob-squeeze-v45-2026-12-14/RELATORIO_V45.md": "98ea3e4d675c25d0747ed6cf931c20d291c749cbf413c5868b6550ee2f2a4527",
    "../titjob-squeeze-v45-2026-12-14/MANIFESTO_V45.txt": "19338004ffe55fbc9ea128195fcb09e597a547c7931a1558cddb3826404361b5",
    "squeeze_v47.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v47_blend.gdshader": "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v47_quintico.gdshader": "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v47_centroplano.gdshader": "d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551",
    "receita_base_v30.json": "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b",
    "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros, manifestos = {}, [], {}
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
for ver in ("v46", "v45"):
    d = BASE.parent / f"titjob-squeeze-{ver}-2026-12-14"
    linhas = [l for l in (d / f"MANIFESTO_{ver.upper()}.txt")
              .read_text().splitlines() if l.strip()]
    ok = sum(1 for ln in linhas if len(ln.split()) == 2
             and sha(d / ln.split()[1]) == ln.split()[0])
    manifestos[ver] = f"{ok}/{len(linhas)}"
    if ok != len(linhas): erros.append(f"manifesto {ver} {ok}/{len(linhas)}")
    if sha(d / "checkpoint.json") not in (d / "DONE").read_text():
        erros.append(f"DONE {ver} nao contem sha256 do checkpoint {ver}")
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes_sha256": fontes, "manifestos_linhas_ok": manifestos,
     "erros": erros}, indent=1, ensure_ascii=False) + "\n")
print(f"fontes ok, manifestos {manifestos}, erros={erros}")
raise SystemExit(1 if erros else 0)
