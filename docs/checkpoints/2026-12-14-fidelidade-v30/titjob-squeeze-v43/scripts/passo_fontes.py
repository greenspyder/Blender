#!/usr/bin/env python3
"""01_fontes v43: confere base v42 fechada por hash integral
(RELATORIO/MANIFESTO 17 linhas/checkpoint/DONE/contrato/guarda v42
importada so p/ provar furos) + v41 historico + copias v43
byte-identicas dos 4 shaders e da receita. Hash diverge = parar.
Nao captura snapshot (so etapa 02, uma vez, apos sinteticos)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
    "../titjob-squeeze-v42-2026-12-14/RELATORIO_V42.md": "684aab734676af9db251abf1af9c461114870fe1a030c71360c1151fe13cde34",
    "../titjob-squeeze-v42-2026-12-14/MANIFESTO_V42.txt": "664b754e1d728eea21f85e749c295348454a9eb2094442ff5f616eeb25f56492",
    "../titjob-squeeze-v42-2026-12-14/checkpoint.json": "8aa9fd61f628fbe6b64a1fd831865688e68b96d239c259bd3a7fa535ec07b8b6",
    "../titjob-squeeze-v42-2026-12-14/DONE": "70d139f33471b3ed58c4cf16a9cb97dc8a9c78a2bd6cec738f1520dc8f12b4fc",
    "../titjob-squeeze-v42-2026-12-14/contrato_v42.json": "91e3a3c2abf52193ccc40ee90e09de3042b024562466fc85ad8ef19788847eda",
    "../titjob-squeeze-v42-2026-12-14/scripts/guarda_snapshot_v42.py": "44ce95cb4628a1585bd4bf6bce92ba9b1525f8c05516a65fef01acdfa4866755",
    "../titjob-squeeze-v41-2026-12-14/RELATORIO_V41.md": "9a3132ade1e8c07f169e22f873bad712f8a392ff6a68d227f64d8177bcf037e9",
    "../titjob-squeeze-v41-2026-12-14/MANIFESTO_V41.txt": "0792e40d5779a62f6d0308ce22ca18a1d17d47372675fe433d26055f7d482264",
    "squeeze_v43.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v43_blend.gdshader": "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v43_quintico.gdshader": "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v43_centroplano.gdshader": "d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551",
    "receita_base_v30.json": "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b",
    "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros, manifestos = {}, [], {}
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
for ver in ("v42", "v41"):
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
