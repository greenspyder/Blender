#!/usr/bin/env python3
"""01_fontes 3g: confere base 3f por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg. 180 jobs/
passe ID somente se janela exclusiva livre (0 Godot e load1 <= ncpu) e sem
competir com prioritarias; senao preparo offline e pendente declarado.
Scripts herdados da 3f: somente hashes conferidos, NUNCA executados aqui;
executor guardado 3d reusado como esta (hash conferido). Hash nao confere
= parar (exit 1).
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3F = SCRATCH / "infra-folha-veredito-id-3f-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "RELATORIO.md": "576008b20acf327b619af06fe90b269f3be08dd19ba68f5bc02932cca9163689",
    "MANIFESTO.json": "763798ff041944703342cc06e1086a9ecd9774fe070d2e619748ec8fe4fa1c41",
    "checkpoint.json": "c295fbd1abf844d297e1861e898e51126e481b4b7199a0de3b4ec2998fc186af",
    "DONE": "cb0ef96157ff7212e05bef2b7c2db90bec9ab103c002400967383c43d9783a1b",
    "RECEITA_JANELA_EXCLUSIVA.md": "fc2ec830b249a6dbfcdcecd3a1dcadab178e9928ad3ed6069b9fd2250e80a5fc",
}
# herdados: conferidos por hash antes de adaptar o metodo; nao executados
HERDADOS_3F = {
    "scripts/passo_fontes.py": "34567f18d5e4966904c9c05d86894b3127605d30b3356ab796963730f8d54f76",
    "scripts/passo_auditoria_delta.py": "a84640a948d21f64b7eab9df425a62744798e348b1cb3b2bca51718da7c30ffc",
    "scripts/passo_testes.py": "cb15a1aaea437116e367c38a09d8aeebb9e88bc145bf4b72d4089960b8af357a",
    "scripts/passo_manifesto.py": "1ced317af8c5f0b46ce2eb97f738e856e208c8eade8487354511e63e8f68ddbd",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3F / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3F.items():
    got = sha(B3F / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3f/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3F / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3F / rel).is_file() and sha(B3F / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3f NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3f_sha256": conferidos, "manifesto_3f": manifesto,
     "scripts_herdados_3f_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3f adaptado em scripts proprios 3g; executor "
                     "guardado 3d reusado como esta, sem fork/copia"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3f ok, manifesto", manifesto, "snapshot:", snap)
