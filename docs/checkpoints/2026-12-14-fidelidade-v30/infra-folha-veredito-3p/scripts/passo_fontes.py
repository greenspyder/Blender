#!/usr/bin/env python3
"""01_fontes 3p: confere base 3o por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg no mesmo
instante (dois eixos). 180 jobs/passe ID somente se janela exclusiva livre
(0 Godot e load1 <= ncpu) e sem competir com prioritarias; senao preparo
offline e pendente declarado. Scripts herdados da 3o: somente hashes
conferidos, NUNCA executados aqui; executor guardado 3d reusado como esta
(hash conferido). Hash nao confere = parar (exit 1).
Reutilizacao registrada: metodo da 3o adaptado em script proprio 3p.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3O = SCRATCH / "infra-folha-veredito-id-3o-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "b8d8203d9669baf67cc39267c295cdaf983af6489bab9a5dfbbc05e3ad6b942b",
    "front.json": "0a5ebd2e6aec053d29f01eb360ad84dc9901a6cc82533a05dd5fa879f8e6906a",
    "checkpoint.json": "13445ab9c80c57070b4f04d8c342b7068ce06a0cd8812f563e15eb84eab17280",
    "DONE": "e874fc690f40789273565151fa5801a6f6579cb09f1a1654c5c48d798b44c441",
    "RELATORIO.md": "452965feb2da049dbba39260fb05c90ad7b412a44865618376de4ee0233a0374",
    "MANIFESTO.json": "94d5a3b78e6ee2f7cd50dd8d86dd93765e0861fe9e3b6a5420c6b1db344cdfa4",
    "README.md": "3a47d6da934c6a60f94fbb5bca37ddf5d8a1b979257321a5d862dd8477565e2a",
    "RECEITA_JANELA_EXCLUSIVA.md": "8c432116e94f9f408e3c116350f04041620f72ad848524f2021afd599148efbf",
}
HERDADOS_3O = {
    "scripts/passo_fontes.py": "1c2345151342f3104f8b87aa2287b1711295ddae5b56425e3f52a80bf42fc512",
    "scripts/passo_auditoria_delta.py": "0f43914bdfce01e835349120af909759ec941e9ffb1da8454e930ae26c1b0aea",
    "scripts/passo_testes.py": "e260e0fe8768f39347a7b785a3a1c1913f3aa6363668a9bcbf7c2b751b897362",
    "scripts/passo_manifesto.py": "a1d5dda0af7bad88708fb16a7593f9f3a4b77eabdf219659febf372ff905322f",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3O / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3O.items():
    got = sha(B3O / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3o/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3O / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3O / rel).is_file() and sha(B3O / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3o NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3o_sha256": conferidos, "manifesto_3o": manifesto,
     "scripts_herdados_3o_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3o adaptado em scripts proprios 3p; executor "
                     "guardado 3d reusado como esta, sem fork/copia; "
                     "scripts herdados 3o nao executados"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3o ok, manifesto", manifesto, "snapshot:", snap)
