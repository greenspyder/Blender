#!/usr/bin/env python3
"""01_fontes 3l: confere base 3k por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg no mesmo
instante (dois eixos). 180 jobs/passe ID somente se janela exclusiva livre
(0 Godot e load1 <= ncpu) e sem competir com prioritarias; senao preparo
offline e pendente declarado. Scripts herdados da 3k: somente hashes
conferidos, NUNCA executados aqui; executor guardado 3d reusado como esta
(hash conferido). Hash nao confere = parar (exit 1).
Reutilizacao registrada: metodo da 3k adaptado em script proprio 3l.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3K = SCRATCH / "infra-folha-veredito-id-3k-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "bbf793521185c8c508c36fe020cc5922e819a75cff46cf475cd70efef9cdc9d2",
    "front.json": "0f7b4a9bb88a9e5a12f2603a1f3f5c3bd3bb6b5581de98c9329ddae9eee139bc",
    "checkpoint.json": "88bd33f90d8b9b79ef229437e4816110714c5deffe9173767855516afad0e73b",
    "DONE": "1fb451642545a18af6623f35c5b1e1e3cd3e605a10be28f6007b08b54b5829e1",
    "RELATORIO.md": "9efc8ff70f81e4677fa00aa49d736132d3f8fbb8be8f02b06a617509bab24042",
    "MANIFESTO.json": "f81182e597ed009b87752206c6e026cc7fd25c1dfc30862cc6e457b60abde5fe",
    "README.md": "97b6cdc0804f0f3fb58ca3b515e77585d58242c91d098fc13dd3fb61491ce452",
    "RECEITA_JANELA_EXCLUSIVA.md": "ab6ea96b294b220cff27c282fb7c10bccc7fac38bc4dda874655d91658a3b6aa",
}
HERDADOS_3K = {
    "scripts/passo_fontes.py": "15436797b530c2a90a2d1ca6a36e852010629cb9fb1744906705d9fb97f7ec5d",
    "scripts/passo_auditoria_delta.py": "11bfa90be271b5e4cdc70be6b53e26f9b71451794d47ec48cbb15cbaaed01dc7",
    "scripts/passo_testes.py": "9ce29378406cd48927494b5bcf4ffb5dfc0c5919af9b28d9912998ed3b43c8c7",
    "scripts/passo_manifesto.py": "19353dcb1cc2ca6f970d51a626c7d51134679bed5345ee293227508160c0884f",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3K / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3K.items():
    got = sha(B3K / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3k/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3K / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3K / rel).is_file() and sha(B3K / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3k NAO confere: falhas={falhas} manifesto={manifesto}")

# Snapshot unico: os dois eixos no mesmo instante, sem polling/sleep.
load1, load5, load15 = os.getloadavg()
quando = int(time.time())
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
ncpu = os.cpu_count() or 1
livre = len(godot) == 0 and load1 <= ncpu
snap = {
    "quando_unix": quando,
    "metodo": "snapshot unico /proc/*/exe + loadavg no mesmo instante; sem polling/sleep",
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
    {"base_3k_sha256": conferidos, "manifesto_3k": manifesto,
     "scripts_herdados_3k_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3k adaptado em scripts proprios 3l; executor "
                     "guardado 3d reusado como esta, sem fork/copia; "
                     "scripts herdados 3k nao executados"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3k ok, manifesto", manifesto, "snapshot:", snap)
