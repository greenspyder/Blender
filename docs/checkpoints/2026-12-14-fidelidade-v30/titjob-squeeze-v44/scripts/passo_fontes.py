#!/usr/bin/env python3
"""01_fontes v44: confere base v43 fechada por hash integral
(RELATORIO/MANIFESTO 17 linhas/checkpoint/DONE/contrato/guarda v43
importada so p/ provar furos) + v42 historico + copias v44
byte-identicas dos 4 shaders e da receita. Hash diverge = parar.
Nao captura snapshot (so etapa 02, uma vez, apos sinteticos)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
    "../titjob-squeeze-v43-2026-12-14/RELATORIO_V43.md": "eb04764edfe94ea3f7456a5a78bccf1f9ed09549f83fb263e2cda85405981fb6",
    "../titjob-squeeze-v43-2026-12-14/MANIFESTO_V43.txt": "997cb5a1451b5c96ceaeff00aadc753665f81851c3f2637ae75e12e1c102a656",
    "../titjob-squeeze-v43-2026-12-14/checkpoint.json": "631e2b43d8dafa19ec82e003689ae2b1eedc5da5fb9d60b9871374524653ccef",
    "../titjob-squeeze-v43-2026-12-14/DONE": "e6d529f8f291705b5d7db234ea4bfa0f54f872a80355c659d0e687dd05f5b1dd",
    "../titjob-squeeze-v43-2026-12-14/contrato_v43.json": "68df25458c6dd3d2eb73e38cfce90704fb63b0914ec2773c506f994e510dfc72",
    "../titjob-squeeze-v43-2026-12-14/scripts/guarda_snapshot_v43.py": "1c141fc141f715bfbf5d1b15f86a1f36df8827340527cc8c38fef01e1a282337",
    "../titjob-squeeze-v42-2026-12-14/RELATORIO_V42.md": "684aab734676af9db251abf1af9c461114870fe1a030c71360c1151fe13cde34",
    "../titjob-squeeze-v42-2026-12-14/MANIFESTO_V42.txt": "664b754e1d728eea21f85e749c295348454a9eb2094442ff5f616eeb25f56492",
    "squeeze_v44.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v44_blend.gdshader": "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v44_quintico.gdshader": "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v44_centroplano.gdshader": "d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551",
    "receita_base_v30.json": "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b",
    "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros, manifestos = {}, [], {}
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
for ver in ("v43", "v42"):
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
