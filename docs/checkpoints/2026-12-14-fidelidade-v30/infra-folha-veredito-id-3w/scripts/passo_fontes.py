#!/usr/bin/env python3
"""01_fontes 3w: confere base 3v por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg no mesmo
instante (dois eixos). 180 jobs/passe ID somente se janela exclusiva livre
(0 Godot e load1 <= ncpu) e sem competir com prioritarias; senao preparo
offline e pendente declarado. Scripts herdados da 3v: somente hashes
conferidos, NUNCA executados aqui; executor guardado 3d reusado como esta
(hash conferido). Hash nao confere = parar (exit 1).
Reutilizacao registrada: metodo da 3v adaptado em script proprio 3w; correcao Lucas 17:25 registrada nos docs/params, sem mudar criterio de janela.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3U = SCRATCH / "infra-folha-veredito-id-3v-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "ba32cbabe8364d9f1c038cbfa435b74ce714defdb8910c28954a83a35e9e4c47",
    "front.json": "18f503098aa7bfb6d52c9fbfac1db55903c9e9425eaeaed3b3ea4a2ec300694c",
    "checkpoint.json": "b37a0b3788991129880b68b6a2420ced78e339ed650c778b4855aa26a72c92ca",
    "DONE": "d6950ad85a7ad6f38081d623d390581147cabfad63f9e5ff71486cdf623d4551",
    "RELATORIO.md": "08505d430741f148ecc2aa63c0a2d69f382b9f7fc9511079420b73336068ea2c",
    "MANIFESTO.json": "e36364dfb58a3c55098e3c98fd21b349aa30e9512b3e5f2f63d0e3dfb57637a4",
    "README.md": "ce7e3133943681fae35b9493cb7fb8338d650ece5056308e3eaea4f5c73f0851",
    "RECEITA_JANELA_EXCLUSIVA.md": "b911b7605f6696a183e62b2b566365f2cd15995cf089f79338eb77b6aa15e08b",
}
HERDADOS_3U = {
    "scripts/passo_fontes.py": "4f0f736c0a77144c4fc4923a68cd260e402324bdc008a8875cb2dd0aa00a86db",
    "scripts/passo_auditoria_delta.py": "31414c2b5f70273f44ea1bd4aabfe0ee45164bf6a7d21da0b2d8c11953b25ca1",
    "scripts/passo_testes.py": "e92f549d1b2ae01c9788db39641f063479cb13106ec2802d4f5383e8ce25fc4c",
    "scripts/passo_manifesto.py": "04e9705cef081a0e8e973b65367ec30384b19dd19ebc89afba618c0249ec762d",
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
        falhas.append({"arquivo": "3v/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3U / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3U / rel).is_file() and sha(B3U / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3v NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3v_sha256": conferidos, "manifesto_3v": manifesto,
     "scripts_herdados_3v_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3v adaptado em scripts proprios 3w; executor "
                     "guardado 3d reusado como esta, sem fork/copia; "
                     "scripts herdados 3v nao executados"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3v ok, manifesto", manifesto, "snapshot:", snap)
