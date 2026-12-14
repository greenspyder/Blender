#!/usr/bin/env python3
"""01_fontes 3q: confere base 3p por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg no mesmo
instante (dois eixos). 180 jobs/passe ID somente se janela exclusiva livre
(0 Godot e load1 <= ncpu) e sem competir com prioritarias; senao preparo
offline e pendente declarado. Scripts herdados da 3p: somente hashes
conferidos, NUNCA executados aqui; executor guardado 3d reusado como esta
(hash conferido). Hash nao confere = parar (exit 1).
Reutilizacao registrada: metodo da 3p adaptado em script proprio 3q.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3P = SCRATCH / "infra-folha-veredito-id-3p-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "3b45f729543d2c108f814704d79c5f574bbce349714fcadf039703e5dacf05ca",
    "front.json": "7b87090204b0b65a7f96f4f474a38b89d9b37ca8488bc69c27c7e5a40f208add",
    "checkpoint.json": "1bb26269bd5723c03d50eb5bbc741922cddb7664215e9ea40dac130885b27c58",
    "DONE": "346cc7e01be5a3a4f542d7c45845f7314eaa9c1b271964b72341d00fdae7ff71",
    "RELATORIO.md": "716972beac51163d490b7e94b2efbd91d89a169b897c04ff2452c15e63a26926",
    "MANIFESTO.json": "cbab8b579ed56132fb05bf291247f324286d031aa0a6ebc9d5cebd79e35e076f",
    "README.md": "c3264b2ef7915dd4140b22bdd89823189a6c9492b674ebeda62c79d8f761a9e6",
    "RECEITA_JANELA_EXCLUSIVA.md": "eea0ebd32af0d154a43dd86e2da6a7dfe31a312a5e0e8894296279d859b7cd4d",
}
HERDADOS_3P = {
    "scripts/passo_fontes.py": "0be24050ba3ddc005d7d09cbd6c98103343ed2d601091c55e578c57c830449c9",
    "scripts/passo_auditoria_delta.py": "56801cd90b77b3e7404b1595834f45073ad6cc36140b229397caefe93338d9e0",
    "scripts/passo_testes.py": "ad81489fa5e7810650b5b4569302427a339d8f7a9364e82f8161414daaadbcb4",
    "scripts/passo_manifesto.py": "abfecf16534a36b2b3e307e7ce87ce459089b03fcdefe35927137e6a904e801f",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3P / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3P.items():
    got = sha(B3P / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3p/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3P / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3P / rel).is_file() and sha(B3P / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3p NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3p_sha256": conferidos, "manifesto_3p": manifesto,
     "scripts_herdados_3p_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3p adaptado em scripts proprios 3q; executor "
                     "guardado 3d reusado como esta, sem fork/copia; "
                     "scripts herdados 3p nao executados"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3p ok, manifesto", manifesto, "snapshot:", snap)
