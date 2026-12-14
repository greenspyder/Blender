#!/usr/bin/env python3
"""01_fontes: confere base 3d por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg. 180 jobs/
passe ID somente se janela exclusiva livre (0 Godot e load1 <= ncpu); senao
preparo offline e pendente declarado. Hash nao confere = parar (exit 1).
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "RELATORIO.md": "40218b6f4d41179aa0d7910b043d08e80636e209915a49b3844cce189de3fcd3",
    "checkpoint.json": "81beaffb9d1610c068c82cfd528e2c9168b41d75ffc9f42aaf4f36c837f73ada",
    "DONE": "d3e7a35178d71c3281d87b2ae1e81844eb983f9046ea3ac29fe6899314a51e10",
    "MANIFESTO.json": "08acbea878b7926d4c22a83d4a579ed6d006b7fd9dab3fc585142049ed619ebf",
    "RECEITA_JANELA_EXCLUSIVA.md": "3b6ba964d4a59e290ec08d526c9e40bbc2c614a09e2c18aec3bc0b82a1f5e324",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3D / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
man = json.loads((B3D / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3D / rel).is_file() and sha(B3D / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3d NAO confere: falhas={falhas} manifesto={manifesto}")

godot = []
for d in Path("/proc").iterdir():
    if not d.name.isdigit():
        continue
    try:
        exe = os.readlink(d / "exe")
    except OSError:
        continue
    if "Godot" in Path(exe).name:
        try:
            cwd = os.readlink(d / "cwd")
        except OSError:
            cwd = "?"
        godot.append({"pid": int(d.name), "cwd": cwd})
load1, load5, load15 = os.getloadavg()
ncpu = os.cpu_count() or 1
livre = len(godot) == 0 and load1 <= ncpu
snap = {
    "quando_unix": int(time.time()),
    "metodo": "snapshot unico /proc/*/exe + loadavg; sem polling/sleep",
    "godot_vivos": len(godot),
    "godot_cwds_amostra": sorted({g["cwd"] for g in godot})[:12],
    "loadavg": [round(load1, 2), round(load5, 2), round(load15, 2)],
    "ncpu": ncpu,
    "criterio_janela_livre": "0 Godot e load1 <= ncpu",
    "janela_exclusiva_livre": livre,
    "decisao": ("executar 180 jobs + passe ID" if livre else
                "NAO executar: preparo offline/auditoria; C2 180 e passe ID pendentes"),
}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"base_3d_sha256": conferidos, "manifesto_3d": manifesto,
     "executor_3d_sha256": sha(B3D / "executor/executar_c2_guardado.py")},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3d ok, manifesto", manifesto, "snapshot:", snap)
