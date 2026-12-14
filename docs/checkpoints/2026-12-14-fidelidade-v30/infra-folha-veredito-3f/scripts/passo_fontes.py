#!/usr/bin/env python3
"""01_fontes: confere base 3e por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg. 180 jobs/
passe ID somente se janela exclusiva livre (0 Godot e load1 <= ncpu); senao
preparo offline e pendente declarado. Hash nao confere = parar (exit 1).
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3E = SCRATCH / "infra-folha-veredito-id-3e-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "RELATORIO.md": "165274020fa1ecf69fb8beb0c7f3e4ed8f2fa563cfe9c2ad3362b88e7febee1b",
    "checkpoint.json": "bd1dad7488b247e75efe401dbed03b0884310744d8739c035b019029e51bb549",
    "DONE": "213da3c14488f25dfb80015e40c9521385e8432f682787c50265ea40329a65c5",
    "MANIFESTO.json": "f7e654e5a02efde0dd20afd379c3cde178ecad02f03b8c0931995d538ff736c4",
    "RECEITA_JANELA_EXCLUSIVA.md": "cba2287401bec6859a6720affa7d3e1f4fef13a472304c373e04e903f5c188c4",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3E / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
man = json.loads((B3E / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3E / rel).is_file() and sha(B3E / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3e NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3e_sha256": conferidos, "manifesto_3e": manifesto,
     "executor_3d_sha256": sha(B3D / "executor/executar_c2_guardado.py")},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3e ok, manifesto", manifesto, "snapshot:", snap)
