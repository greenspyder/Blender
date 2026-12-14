#!/usr/bin/env python3
"""01_fontes v45: confere base v44 fechada por hash integral
(RELATORIO/MANIFESTO 17 linhas/checkpoint/DONE/contrato/guarda v44
importada so p/ provar furos) + v43 historico + copias v45
byte-identicas dos 4 shaders e da receita. Hash diverge = parar.
Nao captura snapshot (so etapa 02, uma vez, apos sinteticos)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
    "../titjob-squeeze-v44-2026-12-14/RELATORIO_V44.md": "4e8a28e9f20c9f3533da2916bba509c1257f748ae2c92752206fd646cac004d5",
    "../titjob-squeeze-v44-2026-12-14/MANIFESTO_V44.txt": "5f449ef4a9f045378f3f0956e89bb4d465ad1d1227bd5a64066ae03f5b60660b",
    "../titjob-squeeze-v44-2026-12-14/checkpoint.json": "a40c91e38062f029ff0ded3eae13a2e0fc2e3aab095bde46e219916d99215a8a",
    "../titjob-squeeze-v44-2026-12-14/DONE": "3204ca1bd2134d2e02cf15d89d132c76ea8b9b7f4fd37c13aab5a08da8c79b33",
    "../titjob-squeeze-v44-2026-12-14/contrato_v44.json": "2dad4096238284c038897a3ce2136634f624263e9a1399f15bc0d3833e83b002",
    "../titjob-squeeze-v44-2026-12-14/scripts/guarda_snapshot_v44.py": "3281ab4b2f304532cbdb69b953b1066efc26621efc5a51f17c1a0f3aefada7ea",
    "../titjob-squeeze-v43-2026-12-14/RELATORIO_V43.md": "eb04764edfe94ea3f7456a5a78bccf1f9ed09549f83fb263e2cda85405981fb6",
    "../titjob-squeeze-v43-2026-12-14/MANIFESTO_V43.txt": "997cb5a1451b5c96ceaeff00aadc753665f81851c3f2637ae75e12e1c102a656",
    "squeeze_v45.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v45_blend.gdshader": "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v45_quintico.gdshader": "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v45_centroplano.gdshader": "d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551",
    "receita_base_v30.json": "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b",
    "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros, manifestos = {}, [], {}
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
for ver in ("v44", "v43"):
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
