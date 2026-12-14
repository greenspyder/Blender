#!/usr/bin/env python3
"""01_fontes 3t: confere base 3s por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg no mesmo
instante (dois eixos). 180 jobs/passe ID somente se janela exclusiva livre
(0 Godot e load1 <= ncpu) e sem competir com prioritarias; senao preparo
offline e pendente declarado. Scripts herdados da 3s: somente hashes
conferidos, NUNCA executados aqui; executor guardado 3d reusado como esta
(hash conferido). Hash nao confere = parar (exit 1).
Reutilizacao registrada: metodo da 3s adaptado em script proprio 3t.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3S = SCRATCH / "infra-folha-veredito-id-3s-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "80cc92f52c913c6037258df578d0dad7e9b271db7bb4b2a15229ac09ac88778c",
    "front.json": "02412e375971a1214c99d21cbd5a70cc8c5749f798bc038902d06bad64be8b42",
    "checkpoint.json": "afded863b815f2cc2e454128a0e74c40a29b56f7506606c32234061832fcbdb3",
    "DONE": "5127738d5b4f88c24d70f4d816fcfbb3cf1e9afdced503273dc853aa5e65c164",
    "RELATORIO.md": "982f88ccf8e1db36d7e0495f73c58d9b32a7f69fdeb2ef1cddf60c757265d62b",
    "MANIFESTO.json": "1c03a31d172dc817d1f5a705041f88f45b57a7ef4fb27f62f462eb87235efb20",
    "README.md": "97b6de23f5051286fc99a40a6619c8259bbb6b74b9b217ad8b3babc0ae62b7cf",
    "RECEITA_JANELA_EXCLUSIVA.md": "d96110741b9fd22e6c5d01101d7eb46fd912736d5b5e32c3157c18fbf4f8b53e",
}
HERDADOS_3S = {
    "scripts/passo_fontes.py": "8cc998ec882592388922e5c0064dc43638e005bd518e3043a3d0c48f351f5808",
    "scripts/passo_auditoria_delta.py": "587db2bfae20b92a9302262c45ee0f2fb86248632818ccd31f49ab561d04a02d",
    "scripts/passo_testes.py": "6379b72092e2c0a52540f245723f658e6d3b1d6efda5564d12e1df5f240963df",
    "scripts/passo_manifesto.py": "e451e21b0d627302ae5155f0e69b39d1de9b90194749c46be004ab2cea063474",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3S / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3S.items():
    got = sha(B3S / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3s/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3S / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3S / rel).is_file() and sha(B3S / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3s NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3s_sha256": conferidos, "manifesto_3s": manifesto,
     "scripts_herdados_3s_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3s adaptado em scripts proprios 3t; executor "
                     "guardado 3d reusado como esta, sem fork/copia; "
                     "scripts herdados 3s nao executados"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3s ok, manifesto", manifesto, "snapshot:", snap)
