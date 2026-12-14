#!/usr/bin/env python3
"""01_fontes 3r: confere base 3q por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg no mesmo
instante (dois eixos). 180 jobs/passe ID somente se janela exclusiva livre
(0 Godot e load1 <= ncpu) e sem competir com prioritarias; senao preparo
offline e pendente declarado. Scripts herdados da 3q: somente hashes
conferidos, NUNCA executados aqui; executor guardado 3d reusado como esta
(hash conferido). Hash nao confere = parar (exit 1).
Reutilizacao registrada: metodo da 3q adaptado em script proprio 3r.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3Q = SCRATCH / "infra-folha-veredito-id-3q-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "d533d0ef60c29146807dbe989cb5ad835607206d202be9278f9594239ac35af6",
    "front.json": "a45ff1e802ef740f8fec400a750e552ff7bf72bdaba30e7d7e53ef8d0b51ac4d",
    "checkpoint.json": "63d3a29d2e2aa908ecdb6c0a8689f29f24bfa2c2704fc2e97aa1fce86c4d146b",
    "DONE": "9e4677412c3cf85449735a5654b87134e6f0a6f26658f393f751f34b2a23de86",
    "RELATORIO.md": "0fc46e059f5986d32e13fc26cf9a4c272a52210cb94808ee8151ba55425d5e1b",
    "MANIFESTO.json": "0faf8c6de07fc048acb7777825c749cb40a2557cf1cee4f7a18fe77511e08f02",
    "README.md": "2f9098df6ee1c10044c40ac95b543edca9c3dc1d7d6ee8d374545daf4b61adec",
    "RECEITA_JANELA_EXCLUSIVA.md": "6522732f27bdb24d8d13ffbaa7ee2fc9648c0692d0d5543ad23f98faf3e9c12b",
}
HERDADOS_3Q = {
    "scripts/passo_fontes.py": "e7c91329d44a6998666a79de56bfa454e519fc2e4f449ecf3667328d5f05e19a",
    "scripts/passo_auditoria_delta.py": "dcd6b346af764a10cca8a102f8dbcd207ab96a3de5748edf63ac3044c751abdf",
    "scripts/passo_testes.py": "f112845761466ae90c5754811c5753d0331c28d6b6ec134e51ab82b4d4fa7fca",
    "scripts/passo_manifesto.py": "2ac5038d7e10a1d5a60c62bb80503f65f3ce0e23ef39dbf1574055bf87aaae1c",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3Q / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3Q.items():
    got = sha(B3Q / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3q/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3Q / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3Q / rel).is_file() and sha(B3Q / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3q NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3q_sha256": conferidos, "manifesto_3q": manifesto,
     "scripts_herdados_3q_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3q adaptado em scripts proprios 3r; executor "
                     "guardado 3d reusado como esta, sem fork/copia; "
                     "scripts herdados 3q nao executados"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3q ok, manifesto", manifesto, "snapshot:", snap)
