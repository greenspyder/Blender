#!/usr/bin/env python3
"""01_fontes 3v: confere base 3u por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg no mesmo
instante (dois eixos). 180 jobs/passe ID somente se janela exclusiva livre
(0 Godot e load1 <= ncpu) e sem competir com prioritarias; senao preparo
offline e pendente declarado. Scripts herdados da 3u: somente hashes
conferidos, NUNCA executados aqui; executor guardado 3d reusado como esta
(hash conferido). Hash nao confere = parar (exit 1).
Reutilizacao registrada: metodo da 3u adaptado em script proprio 3v.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3U = SCRATCH / "infra-folha-veredito-id-3u-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "8a4147794991e5a33b180243fcf8e8b7ee22b3f9b4daa47c7e1ead56284b697e",
    "front.json": "380f0aa1862042b0101bd6633812aea16b81d1dfa7f098f03111296112bd75db",
    "checkpoint.json": "15fa67cb437e8b90994d44a2df099c7aafc391f8f96d70236a0fe55521ee95e7",
    "DONE": "8e60336bca621dab50bd194433114fe9a84c307897b82c66cb884d1ea5c7d25f",
    "RELATORIO.md": "4dfbfe45fb726904e11d5cce7755a0df169ddc94d918bdc888f06d69f200fcb1",
    "MANIFESTO.json": "4d2186b7577176f6d0392dead335a64b609178aa9f3bcabaa3a4928e125dff18",
    "README.md": "8dc2fc71bfa4d49e9e76dcf36a7ef9cf351d40779317d87608b2c97c29cb6ef7",
    "RECEITA_JANELA_EXCLUSIVA.md": "45f019cae71d0abc87a3df1ae4c20d4b1b79ac5c13b7d3db3f155b7095a410ba",
}
HERDADOS_3U = {
    "scripts/passo_fontes.py": "c09b9cf3ed7257b9536e49ea8af70db142079f3d72df1f432b36a0df55b18a16",
    "scripts/passo_auditoria_delta.py": "53f4411ea0296ba67f55c250b73212eae55a602411fc08bc044851fe237950f6",
    "scripts/passo_testes.py": "7db10623fe7fd35596fb10adebc382c6167adda2c6eae76f73f8f3d2468951dd",
    "scripts/passo_manifesto.py": "4976c62119915d01aef5f1110b1234a1f739986a28acada8659d1057bb58e092",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3U / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3U.items():
    got = sha(B3U / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3u/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3U / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3U / rel).is_file() and sha(B3U / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3u NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3u_sha256": conferidos, "manifesto_3u": manifesto,
     "scripts_herdados_3u_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3u adaptado em scripts proprios 3v; executor "
                     "guardado 3d reusado como esta, sem fork/copia; "
                     "scripts herdados 3u nao executados"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3u ok, manifesto", manifesto, "snapshot:", snap)
