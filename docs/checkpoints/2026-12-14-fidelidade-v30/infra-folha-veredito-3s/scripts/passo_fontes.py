#!/usr/bin/env python3
"""01_fontes 3s: confere base 3r por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg no mesmo
instante (dois eixos). 180 jobs/passe ID somente se janela exclusiva livre
(0 Godot e load1 <= ncpu) e sem competir com prioritarias; senao preparo
offline e pendente declarado. Scripts herdados da 3r: somente hashes
conferidos, NUNCA executados aqui; executor guardado 3d reusado como esta
(hash conferido). Hash nao confere = parar (exit 1).
Reutilizacao registrada: metodo da 3r adaptado em script proprio 3s.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3R = SCRATCH / "infra-folha-veredito-id-3r-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "3b7b159d6f8813e54ae38b28352f2426688dedf4f63570dd0e82ee97f16bc66d",
    "front.json": "999e05266d08c88ca209555e2b25d9a3d3fe9659df176e3b0b00cdb639631898",
    "checkpoint.json": "2e92ff17c34214fec6b75db5a799c170384987f814e6a0899deb93eb25289730",
    "DONE": "07a3a97f7ba405d0470f3b5b138249e5a255d0dd5fc42b121483b7201da25bb3",
    "RELATORIO.md": "48b8e83cff286267ea9eb94380bfc5d6f792cfe258f52834ef1d953101cf7140",
    "MANIFESTO.json": "f2fb8cd60a8d081f4f4df64ed3dbdddfc48374032464ca175bbbb814fbaf9244",
    "README.md": "a0e5ede660b688eabca6ec1aff060b257df22664111500e96e5b00ff87b6dbad",
    "RECEITA_JANELA_EXCLUSIVA.md": "240f14e3a06e3c7a83d3cefc0f02f41e8cf42c0ea4eb65962f1d1e28becd67c8",
}
HERDADOS_3R = {
    "scripts/passo_fontes.py": "1dd0a3c8fe678e45c954f0bab03a18b5423d5cd5d28073e8bc13d5f29f858908",
    "scripts/passo_auditoria_delta.py": "7d900810eabed3c516189c72a0b472f135ea3127e992b4de84e1cbec68eded36",
    "scripts/passo_testes.py": "970a18c53f1a0d81424d3ebd86358e5818352512551da90c2add1558bbb64e92",
    "scripts/passo_manifesto.py": "86be2180c7a206defff2346d778b8069c1fcb7301d640db4bc4d3d7415b037f9",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3R / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3R.items():
    got = sha(B3R / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3r/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3R / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3R / rel).is_file() and sha(B3R / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3r NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3r_sha256": conferidos, "manifesto_3r": manifesto,
     "scripts_herdados_3r_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3r adaptado em scripts proprios 3s; executor "
                     "guardado 3d reusado como esta, sem fork/copia; "
                     "scripts herdados 3r nao executados"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3r ok, manifesto", manifesto, "snapshot:", snap)
