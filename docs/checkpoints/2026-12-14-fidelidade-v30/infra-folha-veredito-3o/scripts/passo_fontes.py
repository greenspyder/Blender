#!/usr/bin/env python3
"""01_fontes 3o: confere base 3n por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg no mesmo
instante (dois eixos). 180 jobs/passe ID somente se janela exclusiva livre
(0 Godot e load1 <= ncpu) e sem competir com prioritarias; senao preparo
offline e pendente declarado. Scripts herdados da 3n: somente hashes
conferidos, NUNCA executados aqui; executor guardado 3d reusado como esta
(hash conferido). Hash nao confere = parar (exit 1).
Reutilizacao registrada: metodo da 3n adaptado em script proprio 3o.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3N = SCRATCH / "infra-folha-veredito-id-3n-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "4b156047764452a1c0437e0cd502554ecf6c2ec64b402d9a8607c2e4f80f2034",
    "front.json": "513481f1529dd76b2e9a1222e4dd3bb517f360e7e0707a2617e0b3ae0abfaab4",
    "checkpoint.json": "d4ecab4d7e381859fb089d524ea762b1ccaaeb72d7d156b06d01fb0640ff368c",
    "DONE": "9d51a5f84a6024f839abaf5e59bd2bd2b15580adfdc1494020276e4827208479",
    "RELATORIO.md": "d56549eed8147fc4b25afe3c2cab209e20ff538731d2261d18676ac39a2a742d",
    "MANIFESTO.json": "3807bd602c6e3a29cc697fea3909bf4edaef9eeb854db3dce254cc763bee37a7",
    "README.md": "1bdbd0573ea0035b77de5f44dc9f9db56bf4276e3fe115bf777f9feb0a24bc20",
    "RECEITA_JANELA_EXCLUSIVA.md": "885bef6013c7fe8a7b06786c14d2f68291998d921700433430c8f8a47f6bce06",
}
HERDADOS_3N = {
    "scripts/passo_fontes.py": "619109236a93767edd7f54a9929f6465790829ce353e62bcb0ab4bb6d1125b22",
    "scripts/passo_auditoria_delta.py": "e134c72d012852a2353cfb058d171f6d5fa75e86974c6a84e2e7ae4a6078b346",
    "scripts/passo_testes.py": "5cbbe10dc3e48bfa68ef33cfcb37b09eef3e06c45bcad958dbf0e153e0e031ec",
    "scripts/passo_manifesto.py": "d98775a3be2046894c75ba1b73efa9b5bd214eb88ca5dc643a8faf13737a42ae",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3N / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3N.items():
    got = sha(B3N / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3n/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3N / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3N / rel).is_file() and sha(B3N / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3n NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3n_sha256": conferidos, "manifesto_3n": manifesto,
     "scripts_herdados_3n_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3n adaptado em scripts proprios 3o; executor "
                     "guardado 3d reusado como esta, sem fork/copia; "
                     "scripts herdados 3n nao executados"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3n ok, manifesto", manifesto, "snapshot:", snap)
