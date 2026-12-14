#!/usr/bin/env python3
"""01_fontes v48: confere base v47 fechada por hash integral
(RELATORIO/MANIFESTO 17 linhas/checkpoint/DONE/contrato/guarda v47
importada so p/ provar furos) + v46 historico + copias v48
byte-identicas dos 4 shaders e da receita. Hash diverge = parar.
Nao captura snapshot (so etapa 02, uma vez, apos sinteticos)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
    "../titjob-squeeze-v47-2026-12-14/RELATORIO_V47.md": "d08bd9b491db419158c50d3790dad5354ef0167106ac16ef05d23339fa050499",
    "../titjob-squeeze-v47-2026-12-14/MANIFESTO_V47.txt": "24ad42ef2b1fd305da1880b23b080aa4bd324d15446dd95227a38dbf60e1c8dd",
    "../titjob-squeeze-v47-2026-12-14/checkpoint.json": "b5c65a585cbb7727c46b29cdd4d9d68e46346e01602e9dad859ed0ea45d59781",
    "../titjob-squeeze-v47-2026-12-14/DONE": "8a7deb68bafebe9237bf9e9997f8b7d0b99e10312f3a15a6229e8ac7676960a3",
    "../titjob-squeeze-v47-2026-12-14/contrato_v47.json": "1ab154ddf6bd93430d432281656af943f754c861ad4237f847de37a8b9fe1f8c",
    "../titjob-squeeze-v47-2026-12-14/scripts/guarda_snapshot_v47.py": "c22fba7f31ad90324c7d63d03b9c447aacbeafaff8b2814430b717d295400940",
    "../titjob-squeeze-v46-2026-12-14/RELATORIO_V46.md": "8e8f488907944adf3bf519682adeb118064ee0778ecfb9d35800a29c23805a6e",
    "../titjob-squeeze-v46-2026-12-14/MANIFESTO_V46.txt": "506b4ab8ede09a43f8ddb3aa52b2143db0fd04b938cc2e848fcebc1fb6092961",
    "squeeze_v48.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v48_blend.gdshader": "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v48_quintico.gdshader": "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v48_centroplano.gdshader": "d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551",
    "receita_base_v30.json": "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b",
    "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros, manifestos = {}, [], {}
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
for ver in ("v47", "v46"):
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
