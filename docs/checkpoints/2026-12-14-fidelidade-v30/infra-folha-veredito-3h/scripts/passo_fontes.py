#!/usr/bin/env python3
"""01_fontes 3h: confere base 3g por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg. 180 jobs/
passe ID somente se janela exclusiva livre (0 Godot e load1 <= ncpu) e sem
competir com prioritarias; senao preparo offline e pendente declarado.
Scripts herdados da 3g: somente hashes conferidos, NUNCA executados aqui;
executor guardado 3d reusado como esta (hash conferido). Hash nao confere
= parar (exit 1).
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3G = SCRATCH / "infra-folha-veredito-id-3g-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "7a3b230eee82603721d90e467422fb4a63d094dc4be7b9395e4d4a5073e8e767",
    "front.json": "07f3d4734beac408af070465d7ad1e0293cd1c6bec53f618a62f7e5aff4f3d04",
    "checkpoint.json": "816f31e7626d50ec97290a1979224c4f69ad974f218aa7d19de5f81cfe78f469",
    "DONE": "a2f6b492e24773f1cfe96852628eb41cdb653d0f6cb51eff5dc65e5a189bbcdb",
    "RELATORIO.md": "ca86dab9686d1b6dd141be98f3892d891260c9847b66a515bac335762beda77f",
    "MANIFESTO.json": "34385793c9dc9239df327fb4b5e2f98c46877a98855feab9a9be46dc05b14c77",
    "README.md": "df0d532b1489d6af7cf2f7ff31bf8697edb3a7e4034e303b2b491e81e1adcd27",
    "RECEITA_JANELA_EXCLUSIVA.md": "08c7777278ab56393ef7276812db5c95dec5e1f3a73a9f2fab44e10a64e47dd5",
}
HERDADOS_3G = {
    "scripts/passo_fontes.py": "8a05c7f24f936af0c8209baab7c8ad6ff17ce92c023795b8feb0f231c69e57fa",
    "scripts/passo_auditoria_delta.py": "1895ac3c785baa3d6fd4e7d3ff3d2887e56df5cca32136f70ccd7b68c6617f93",
    "scripts/passo_testes.py": "12708b308957777f52a5cef4efabe4485873e1ee0b5220ace87f004f511b76df",
    "scripts/passo_manifesto.py": "510aff712e39d1e563df1b504e42ce8a73bd34e91e15be421dbc575077ef139e",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3G / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3G.items():
    got = sha(B3G / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3g/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3G / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3G / rel).is_file() and sha(B3G / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3g NAO confere: falhas={falhas} manifesto={manifesto}")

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
load1, load5, load15 = os.getloadavg()
ncpu = os.cpu_count() or 1
livre = len(godot) == 0 and load1 <= ncpu
snap = {
    "quando_unix": int(time.time()),
    "metodo": "snapshot unico /proc/*/exe + loadavg; sem polling/sleep",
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
    {"base_3g_sha256": conferidos, "manifesto_3g": manifesto,
     "scripts_herdados_3g_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3g adaptado em scripts proprios 3h; executor "
                     "guardado 3d reusado como esta, sem fork/copia"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3g ok, manifesto", manifesto, "snapshot:", snap)
