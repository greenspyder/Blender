#!/usr/bin/env python3
"""01_fontes v46: confere base v45 fechada por hash integral
(RELATORIO/MANIFESTO 17 linhas/checkpoint/DONE/contrato/guarda v45
importada so p/ provar furos) + v44 historico + copias v46
byte-identicas dos 4 shaders e da receita. Hash diverge = parar.
Nao captura snapshot (so etapa 02, uma vez, apos sinteticos)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
    "../titjob-squeeze-v45-2026-12-14/RELATORIO_V45.md": "98ea3e4d675c25d0747ed6cf931c20d291c749cbf413c5868b6550ee2f2a4527",
    "../titjob-squeeze-v45-2026-12-14/MANIFESTO_V45.txt": "19338004ffe55fbc9ea128195fcb09e597a547c7931a1558cddb3826404361b5",
    "../titjob-squeeze-v45-2026-12-14/checkpoint.json": "08c712b464f173ce562161e91ad5339a754aed9d478db9c4c9267187d54ec2f9",
    "../titjob-squeeze-v45-2026-12-14/DONE": "e952749d9fa14b13ebbd9b3a558b203918137cb4d0aaa9ee05c8f46c6fe60721",
    "../titjob-squeeze-v45-2026-12-14/contrato_v45.json": "8cf98ed2a66f095c262091cf507d969db251d66dc8144c92982d8c5b34b97c7a",
    "../titjob-squeeze-v45-2026-12-14/scripts/guarda_snapshot_v45.py": "40d410172f189498c9fe5b3eac93ef0ee06487ca4f07971bf549ace11f9f718a",
    "../titjob-squeeze-v44-2026-12-14/RELATORIO_V44.md": "4e8a28e9f20c9f3533da2916bba509c1257f748ae2c92752206fd646cac004d5",
    "../titjob-squeeze-v44-2026-12-14/MANIFESTO_V44.txt": "5f449ef4a9f045378f3f0956e89bb4d465ad1d1227bd5a64066ae03f5b60660b",
    "squeeze_v46.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v46_blend.gdshader": "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v46_quintico.gdshader": "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v46_centroplano.gdshader": "d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551",
    "receita_base_v30.json": "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b",
    "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros, manifestos = {}, [], {}
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
for ver in ("v45", "v44"):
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
