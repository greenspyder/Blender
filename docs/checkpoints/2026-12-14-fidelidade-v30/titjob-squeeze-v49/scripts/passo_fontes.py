#!/usr/bin/env python3
"""01_fontes v49: confere base v48 fechada por hash integral
(RELATORIO/MANIFESTO 17 linhas/checkpoint/DONE/contrato/guarda v48
importada so p/ provar furos) + v47 historico + copias v49
byte-identicas dos 4 shaders e da receita. Hash diverge = parar.
Nao captura snapshot (so etapa 02, uma vez, apos sinteticos)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
    "../titjob-squeeze-v48-2026-12-14/RELATORIO_V48.md": "47d78909eb0fb237bdbdfdb16987f2a7a3bf8c169368cb6174c5ccf63e07a5ff",
    "../titjob-squeeze-v48-2026-12-14/MANIFESTO_V48.txt": "e2f9074bc05a365d961d70a0f135077047419b41e32f865a22379711c2361558",
    "../titjob-squeeze-v48-2026-12-14/checkpoint.json": "4f7b0be483efaa793748e5bdbf9aa1f17ce65e0cef092589e01b09f8ce644d6f",
    "../titjob-squeeze-v48-2026-12-14/DONE": "291303dc00d7387ac8a4fa3c314d64746c6c2f26d4859b888c95a34d18924f8c",
    "../titjob-squeeze-v48-2026-12-14/contrato_v48.json": "4808195a69d0f0af7914f24c09ba0cfc93b6d64394b00a49a0f11c70af04a4ba",
    "../titjob-squeeze-v48-2026-12-14/scripts/guarda_snapshot_v48.py": "4c8b7f5fbb9ba87347b9b4bd7e89ca13fb6234ff43b5e71ac32f49ff68c7a58d",
    "../titjob-squeeze-v47-2026-12-14/RELATORIO_V47.md": "d08bd9b491db419158c50d3790dad5354ef0167106ac16ef05d23339fa050499",
    "../titjob-squeeze-v47-2026-12-14/MANIFESTO_V47.txt": "24ad42ef2b1fd305da1880b23b080aa4bd324d15446dd95227a38dbf60e1c8dd",
    "squeeze_v49.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v49_blend.gdshader": "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v49_quintico.gdshader": "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v49_centroplano.gdshader": "d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551",
    "receita_base_v30.json": "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b",
    "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros, manifestos = {}, [], {}
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
for ver in ("v48", "v47"):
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
