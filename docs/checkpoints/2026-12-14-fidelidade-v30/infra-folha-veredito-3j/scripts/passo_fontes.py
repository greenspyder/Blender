#!/usr/bin/env python3
"""01_fontes 3j: confere base 3i por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg no mesmo
instante (dois eixos). 180 jobs/passe ID somente se janela exclusiva livre
(0 Godot e load1 <= ncpu) e sem competir com prioritarias; senao preparo
offline e pendente declarado. Scripts herdados da 3i: somente hashes
conferidos, NUNCA executados aqui; executor guardado 3d reusado como esta
(hash conferido). Hash nao confere = parar (exit 1).
Reutilizacao registrada: metodo da 3i adaptado em script proprio 3j.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3I = SCRATCH / "infra-folha-veredito-id-3i-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "a7b17fa71b9ae9d27a2912ed3bad839a2d5bdf89abb53f4f3b866a8195a8fc5d",
    "front.json": "57b7d89169ae9bd6e9312d23db7d72655bb626bcf9d8e563759964d957686791",
    "checkpoint.json": "7ff095c1e1ada5624d2f1cb7a90ffbb6c4934fedf3cd31461cd397c6859ca8bf",
    "DONE": "902b07c08e059e2d58eb1d3728e134fb15b70b1d5f2cd3141365f2d0229f192f",
    "RELATORIO.md": "33c1872cae5cc71fb62d6de3dc9c0a2dd56665f4e58b7abc66e2af01652b7dc5",
    "MANIFESTO.json": "dc45407090934d71d5275550e6203fdd90ebc3a1c28a79a076984eb036846208",
    "README.md": "b577e41791ad06a299867d4ae72f580a1b981caf21ab64a54a5be51beb26d4c4",
    "RECEITA_JANELA_EXCLUSIVA.md": "fc48a618ddb80e7b3dafea6f243cf24c31b8c908a3c475ff7ae214e24412ede3",
}
HERDADOS_3I = {
    "scripts/passo_fontes.py": "01dfc5557db7085e15d386e34e90edd1e82f7b7a170e9c1568d1102534daae98",
    "scripts/passo_auditoria_delta.py": "60aa30d4b7162f9ec23151312a7b49b5399e7f2561df2903fb12f3df9131518c",
    "scripts/passo_testes.py": "6bcd79674eff2c3ad4ef46696c0a298f3acdf4ea83e54fceecf8fa0e6617cb24",
    "scripts/passo_manifesto.py": "c8214690a8f81956750664fc38a2f54036497b76c85ad98919affd0cfbaefe5d",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3I / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3I.items():
    got = sha(B3I / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3i/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3I / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3I / rel).is_file() and sha(B3I / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3i NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3i_sha256": conferidos, "manifesto_3i": manifesto,
     "scripts_herdados_3i_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3i adaptado em scripts proprios 3j; executor "
                     "guardado 3d reusado como esta, sem fork/copia; "
                     "scripts herdados 3i nao executados"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3i ok, manifesto", manifesto, "snapshot:", snap)
