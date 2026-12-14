#!/usr/bin/env python3
"""01_fontes v37: confere base v36 fechada (hashes integrais do
handoff, manifesto 15/15 linha a linha) + copias v37 byte-identicas
dos 4 shaders e da receita. Hash diverge = parar."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V36 = BASE.parent / "titjob-squeeze-v36-2026-12-14"
ESPERADO = {
    "../titjob-squeeze-v36-2026-12-14/RELATORIO_V36.md": "1521dee8f810ddabaf9a6885db439bf3894c98764f18381a221af39c5c3c4751",
    "../titjob-squeeze-v36-2026-12-14/MANIFESTO_V36.txt": "8512f72dd42e8aab758162dfe5dcdae48b38ed9fdb705f5ad79d5ace032894c7",
    "../titjob-squeeze-v36-2026-12-14/checkpoint.json": "8dc1c5e16f3b731c1f10d68d46b1fa2d8cc531d3a82a5ebea7c71654a262d4a3",
    "../titjob-squeeze-v36-2026-12-14/DONE": "fc44fc23b2293e10979c2f21ed21d85a5a737c98696f2d6047f39c94289fabf9",
    "../titjob-squeeze-v36-2026-12-14/contrato_v36.json": "b0402e64075cea2839b0b0b5f08295b47d2674948debd6b2c86497fdd207f0ec",
    "squeeze_v37.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v37_blend.gdshader": "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v37_quintico.gdshader": "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v37_centroplano.gdshader": "d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551",
    "receita_base_v30.json": "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b",
    "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros = {}, []
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
linhas = (V36 / "MANIFESTO_V36.txt").read_text().splitlines()
ok = sum(1 for ln in linhas if len(ln.split()) == 2
         and sha(V36 / ln.split()[1]) == ln.split()[0])
if ok != len(linhas): erros.append(f"manifesto v36 {ok}/{len(linhas)}")
done = (V36 / "DONE").read_text()
if sha(V36 / "checkpoint.json") not in done:
    erros.append("DONE v36 nao contem sha256 do checkpoint v36")
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"fontes_sha256": fontes, "manifesto_v36_linhas_ok": f"{ok}/{len(linhas)}",
     "erros": erros}, indent=1, ensure_ascii=False) + "\n")
print(f"fontes ok, manifesto v36 {ok}/{len(linhas)}, erros={erros}")
raise SystemExit(1 if erros else 0)
