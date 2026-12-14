#!/usr/bin/env python3
"""01_fontes v42: confere bases v41 (17 ok/0 bad/0 miss) e v40 (17/17)
fechadas por hash integral + copias v42 byte-identicas dos 4 shaders e
da receita + guarda v41 (importada so p/ provar os furos). Hash diverge
= parar. Nao captura snapshot (isso e so a etapa 02, uma vez)."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
    "../titjob-squeeze-v41-2026-12-14/RELATORIO_V41.md": "9a3132ade1e8c07f169e22f873bad712f8a392ff6a68d227f64d8177bcf037e9",
    "../titjob-squeeze-v41-2026-12-14/MANIFESTO_V41.txt": "0792e40d5779a62f6d0308ce22ca18a1d17d47372675fe433d26055f7d482264",
    "../titjob-squeeze-v41-2026-12-14/checkpoint.json": "c309dabd49e8243af402d0da02672458c4caffe5b40eafa376165241a70c9f6a",
    "../titjob-squeeze-v41-2026-12-14/contrato_v41.json": "389cbed0f992c50ddd7068e31c333cdf5f9f844c14e3aab1496c4126a5fa6945",
    "../titjob-squeeze-v41-2026-12-14/scripts/guarda_snapshot_v41.py": "9250758f65daf4eb45176f350da904dc629563597237f0b22ae7210f801c39bd",
    "../titjob-squeeze-v40-2026-12-14/RELATORIO_V40.md": "fd6e4e34869a6e30ae70511121e3cfa1e619449aa70efed2e16290d1f0b06eb3",
    "../titjob-squeeze-v40-2026-12-14/MANIFESTO_V40.txt": "040697886e06eaea2d9c63b577ac0f35cba713d40ba5363ba8426267206651b9",
    "../titjob-squeeze-v40-2026-12-14/checkpoint.json": "633ba1b9d45c27803d1b11ee29d6b71ca80f87fc3111d1e2192f0cf6c79fe6c3",
    "../titjob-squeeze-v40-2026-12-14/contrato_v40.json": "8d34cd95ba6b54663bd2052b3b73548c776245a22eb0bb63ced146cb802d8545",
    "squeeze_v42.gdshader": "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v42_blend.gdshader": "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v42_quintico.gdshader": "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v42_centroplano.gdshader": "d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551",
    "receita_base_v30.json": "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b",
    "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes, erros, manifestos = {}, [], {}
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel); fontes[rel] = h
    if esp and h != esp: erros.append(f"{rel}: {h} != {esp}")
for ver in ("v41", "v40"):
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
