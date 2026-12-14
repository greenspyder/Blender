#!/usr/bin/env python3
"""01_fontes v40: confere bases v39 (17/17) e v38 (17/17) fechadas por
hash integral + copias v40 byte-identicas dos 4 shaders e da receita.
Hash diverge = parar. Nao captura snapshot (isso e so a etapa 02, uma vez)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
    "../titjob-squeeze-v39-2026-12-14/RELATORIO_V39.md": "74d910ffeebaf048242d5b3eb3032887c9986295a60ef3019aa377543ec0ab4a",
    "../titjob-squeeze-v39-2026-12-14/MANIFESTO_V39.txt": "d45fb9844145e7b04293cedffde4dc64c038655fb0096c645966ebf3a47bdecb",
    "../titjob-squeeze-v39-2026-12-14/checkpoint.json": "c7cd082d7e0218d2840587afeb7147ed828c148c8864f7284a14006704e972bf",
    "../titjob-squeeze-v39-2026-12-14/contrato_v39.json": "b2b2b3be009d32b790bbba60a4ec66201963645987f04b43b31913f79d458ec4",
    "../titjob-squeeze-v38-2026-12-14/RELATORIO_V38.md": "8207a8cb9267022e3f30f5dc5c46451873711c5e06cce065d396e5d2a1547893",
    "../titjob-squeeze-v38-2026-12-14/MANIFESTO_V38.txt": "96a079f6d3e77621030632de7a52a6c8a2b6aedd4044016b07901aa296753f33",
    "../titjob-squeeze-v38-2026-12-14/checkpoint.json": "d7bd8da3f3f0698406be8c3ce820cff882349ae2beb171d2a22d1e3cdc791349",
    "../titjob-squeeze-v38-2026-12-14/contrato_v38.json": "c0ad50feba3b6919a919a1ec8349421eb77619bb261099b3180c67dc613ffeea",
    "squeeze_v40.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v40_blend.gdshader": "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v40_quintico.gdshader": "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v40_centroplano.gdshader": "d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551",
    "receita_base_v30.json": "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b",
    "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros, manifestos = {}, [], {}
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
for ver in ("v39", "v38"):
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
