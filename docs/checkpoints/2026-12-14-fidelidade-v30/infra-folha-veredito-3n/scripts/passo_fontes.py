#!/usr/bin/env python3
"""01_fontes 3n: confere base 3m por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg no mesmo
instante (dois eixos). 180 jobs/passe ID somente se janela exclusiva livre
(0 Godot e load1 <= ncpu) e sem competir com prioritarias; senao preparo
offline e pendente declarado. Scripts herdados da 3m: somente hashes
conferidos, NUNCA executados aqui; executor guardado 3d reusado como esta
(hash conferido). Hash nao confere = parar (exit 1).
Reutilizacao registrada: metodo da 3m adaptado em script proprio 3n.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3M = SCRATCH / "infra-folha-veredito-id-3m-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "585ebaac54976048b8a9c56fa766e89126b559b939c1a2fdd79737f35f422408",
    "front.json": "22263049ab9edbb6825a1004c420e370c44b681b131a6385f4f3ad3cba22d235",
    "checkpoint.json": "ea5a70b72120d2d71e56b6ca517ab01994dba9b7362fe0094e8792fcb8d2ec0d",
    "DONE": "116b6ea29e8c4791da110349e5d9e6eedf0a51525b4e3c8bdbf14df9d007daae",
    "RELATORIO.md": "55fad38c15ec1c2bca4881bd292f4dba35a3604159967826d3533abc3bd0d9ce",
    "MANIFESTO.json": "2605c44543c4bdc2842ca9f350ab70e6589c0df4f1a79e31283b0d33eefe8947",
    "README.md": "677fccd701b6e5668240dffbf5f999b76278193f21c7089fcd273ee254ab800b",
    "RECEITA_JANELA_EXCLUSIVA.md": "e3723366db50974acb6be41ca207d3fb52905bc835469811c29db62f2909646b",
}
HERDADOS_3M = {
    "scripts/passo_fontes.py": "6c8b3cc906c0b3fc755fd16bf2cc3a8a717404b1506560706ad92a90bab8c4a8",
    "scripts/passo_auditoria_delta.py": "bb389518ef40fd11f0833056638417774974b66d58318c87f04920deddbdf320",
    "scripts/passo_testes.py": "2aca93625fb27107a5e2be2231290f0b7d27bdce4ba8ed0d447592e2f6f419d5",
    "scripts/passo_manifesto.py": "fbc41ef54602f195afd4970a16166453e2320a1b7d7efe13954f0e1a78908940",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3M / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3M.items():
    got = sha(B3M / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3m/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3M / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3M / rel).is_file() and sha(B3M / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3m NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3m_sha256": conferidos, "manifesto_3m": manifesto,
     "scripts_herdados_3m_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3m adaptado em scripts proprios 3n; executor "
                     "guardado 3d reusado como esta, sem fork/copia; "
                     "scripts herdados 3m nao executados"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3m ok, manifesto", manifesto, "snapshot:", snap)
