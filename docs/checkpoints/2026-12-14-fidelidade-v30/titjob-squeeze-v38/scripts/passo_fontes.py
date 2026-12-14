#!/usr/bin/env python3
"""01_fontes v38: confere bases v37 (17/17) e v36 (15/15) fechadas por
hash integral + copias v38 byte-identicas dos 4 shaders e da receita.
Hash diverge = parar. Nao captura snapshot (isso e so a etapa 02, uma vez)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
    "../titjob-squeeze-v37-2026-12-14/RELATORIO_V37.md": "4244d46a1431d597c4dad51090beec58331b0961b2d9df40b0aec88987c6b3dc",
    "../titjob-squeeze-v37-2026-12-14/MANIFESTO_V37.txt": "22e278abd0449052ae57826090a63b54e1e09760202bd92e55ed7fb0d89b0c4b",
    "../titjob-squeeze-v37-2026-12-14/checkpoint.json": "4b13e1207fcd11d12c13f26c1ba0378c18274b5c43b0eefc6dc0376134c406a0",
    "../titjob-squeeze-v37-2026-12-14/contrato_v37.json": "dd637a93438fee98551f2160519d596a5edc319a0cd35e7a3cf4ebcec7d9fefb",
    "../titjob-squeeze-v36-2026-12-14/RELATORIO_V36.md": "1521dee8f810ddabaf9a6885db439bf3894c98764f18381a221af39c5c3c4751",
    "../titjob-squeeze-v36-2026-12-14/MANIFESTO_V36.txt": "8512f72dd42e8aab758162dfe5dcdae48b38ed9fdb705f5ad79d5ace032894c7",
    "../titjob-squeeze-v36-2026-12-14/checkpoint.json": "8dc1c5e16f3b731c1f10d68d46b1fa2d8cc531d3a82a5ebea7c71654a262d4a3",
    "../titjob-squeeze-v36-2026-12-14/contrato_v36.json": "b0402e64075cea2839b0b0b5f08295b47d2674948debd6b2c86497fdd207f0ec",
    "squeeze_v38.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v38_blend.gdshader": "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v38_quintico.gdshader": "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v38_centroplano.gdshader": "d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551",
    "receita_base_v30.json": "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b",
    "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros, manifestos = {}, [], {}
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
for ver in ("v37", "v36"):
    d = BASE.parent / f"titjob-squeeze-{ver}-2026-12-14"
    linhas = (d / f"MANIFESTO_{ver.upper()}.txt").read_text().splitlines()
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
