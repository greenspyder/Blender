#!/usr/bin/env python3
"""01_fontes 3u: confere base 3t por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg no mesmo
instante (dois eixos). 180 jobs/passe ID somente se janela exclusiva livre
(0 Godot e load1 <= ncpu) e sem competir com prioritarias; senao preparo
offline e pendente declarado. Scripts herdados da 3t: somente hashes
conferidos, NUNCA executados aqui; executor guardado 3d reusado como esta
(hash conferido). Hash nao confere = parar (exit 1).
Reutilizacao registrada: metodo da 3t adaptado em script proprio 3u.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3T = SCRATCH / "infra-folha-veredito-id-3t-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "580eba029c79af0fce7d5723bf7b4dc649929bab81244908880cd4294d3870c0",
    "front.json": "2cf76d266a6647950f45bc816cb984e55ae95e5a37bf8d94eba037a6810759d1",
    "checkpoint.json": "da612674bb94ad449c90765a1c953e487bd7c9c67cfd2b4395e3e2563c934262",
    "DONE": "f15088c8993596dd6828147e8cb4e8b44f5274da24ee6d49135326e62f8b4c34",
    "RELATORIO.md": "7d1894f50c5e92c14218c2fed8a157c86639c9763dc4239175ee093b9aa638d6",
    "MANIFESTO.json": "ea642ea5802e4d0981e8aceb21cebc0b768f520ca60413bc538c3bc076c60953",
    "README.md": "014276beb912ab294d15f17ed53ef1168112861ce1b661d48ef726860c2a2323",
    "RECEITA_JANELA_EXCLUSIVA.md": "6a20be2f3802c9e8f338e2f18980c3e0a4d2fc9e0917f23ed145100dbcdac803",
}
HERDADOS_3T = {
    "scripts/passo_fontes.py": "938affc590d18429a705e429ce30d52c297b3355137a39a8f91c050bb1139de4",
    "scripts/passo_auditoria_delta.py": "3b37bc4bf4a0aa724ca49a6b07fbe399c4d30987fe86cbeb9c8908f1e04f469a",
    "scripts/passo_testes.py": "3b978f09109376a47ad6776cc51cecadc8578c4c30aead64fe33e8705dd393f2",
    "scripts/passo_manifesto.py": "f50ca000837f9ee3d05ab8e66b13261586960ef926e86614f49c2235f11c3da7",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3T / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3T.items():
    got = sha(B3T / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3t/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3T / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3T / rel).is_file() and sha(B3T / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3t NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3t_sha256": conferidos, "manifesto_3t": manifesto,
     "scripts_herdados_3t_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3t adaptado em scripts proprios 3u; executor "
                     "guardado 3d reusado como esta, sem fork/copia; "
                     "scripts herdados 3t nao executados"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3t ok, manifesto", manifesto, "snapshot:", snap)
