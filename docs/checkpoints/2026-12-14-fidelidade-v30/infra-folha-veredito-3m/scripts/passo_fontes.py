#!/usr/bin/env python3
"""01_fontes 3m: confere base 3l por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg no mesmo
instante (dois eixos). 180 jobs/passe ID somente se janela exclusiva livre
(0 Godot e load1 <= ncpu) e sem competir com prioritarias; senao preparo
offline e pendente declarado. Scripts herdados da 3l: somente hashes
conferidos, NUNCA executados aqui; executor guardado 3d reusado como esta
(hash conferido). Hash nao confere = parar (exit 1).
Reutilizacao registrada: metodo da 3l adaptado em script proprio 3m.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3L = SCRATCH / "infra-folha-veredito-id-3l-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "327799f024b4338698483f92e397fa155d4052e88ca51b4e43fdc16eed183d6a",
    "front.json": "810373d874b57a337811fda55c1798e1b7a0aea823ae030fb41aebfb89fbfb6b",
    "checkpoint.json": "fc96b4c271584a3c7e84b6f57611c3dbad33f2d3a4aa6abd860acd4a99fa8209",
    "DONE": "c9a6da50d1d49c0f7aa187632c54c2b4986313f0dcd32e3f6c401928d833751e",
    "RELATORIO.md": "635e479b8b066f2c6b1d09c413f50461ba7c59e104995de21d813b86bc673d3e",
    "MANIFESTO.json": "fed54916b2f0233307dfd3dbf19c56da36269a23c92a211f6065a2ac7af2a607",
    "README.md": "1f135d78cf2ab9603bd7fd7b18d6889c1957a73f340c3c2aed9397b18f9269f0",
    "RECEITA_JANELA_EXCLUSIVA.md": "c85c0b2f8fbe14ae53c9b54a7e052ccb03f6db3d25d4e20a65efaba7df3aee24",
}
HERDADOS_3L = {
    "scripts/passo_fontes.py": "3b57b977720f32367bc1bff1815bd945c17ce1a6038d5ab98d5ad319d1c78cde",
    "scripts/passo_auditoria_delta.py": "7d1531d13c8cfb5e85ac46644c59ff102f75434e046c0a866a198aeae96d0cdb",
    "scripts/passo_testes.py": "8605aea056e5154a70ee2babd4afd6143860836879f8112af9f92afd86e707d9",
    "scripts/passo_manifesto.py": "a2e26d067ffde83d966c0a6cbc953d40ac98aa3449461021ddd8647d848a63d5",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3L / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3L.items():
    got = sha(B3L / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3l/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3L / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3L / rel).is_file() and sha(B3L / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3l NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3l_sha256": conferidos, "manifesto_3l": manifesto,
     "scripts_herdados_3l_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3l adaptado em scripts proprios 3m; executor "
                     "guardado 3d reusado como esta, sem fork/copia; "
                     "scripts herdados 3l nao executados"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3l ok, manifesto", manifesto, "snapshot:", snap)
