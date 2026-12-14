#!/usr/bin/env python3
"""01_fontes 3k: confere base 3j por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg no mesmo
instante (dois eixos). 180 jobs/passe ID somente se janela exclusiva livre
(0 Godot e load1 <= ncpu) e sem competir com prioritarias; senao preparo
offline e pendente declarado. Scripts herdados da 3j: somente hashes
conferidos, NUNCA executados aqui; executor guardado 3d reusado como esta
(hash conferido). Hash nao confere = parar (exit 1).
Reutilizacao registrada: metodo da 3j adaptado em script proprio 3k.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3J = SCRATCH / "infra-folha-veredito-id-3j-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "bbcc221c92c97aab36011a714304f1710499a61ead9e2b935e5fff04dd7d0a72",
    "front.json": "4fb8ba8d0bf91b41bfe319e02869c3e9e2f43acc1f39548733101d36537617fe",
    "checkpoint.json": "cc4beedbca09214210f4b08824731381b765f032ed550d21cacc1c43026644ee",
    "DONE": "6315d6ad6bad7ad8b26f67ea8844a463413e25909d297ea982ae40f13dde51c5",
    "RELATORIO.md": "959e46638c52377f155cd0152abfd5be25a45f3df8f080a5a734da1eeef42b3f",
    "MANIFESTO.json": "af01c18827483e3ac91d3bc22613381f1d6242938325a131a550cbf6fd7ecc3e",
    "README.md": "70027dc2983212556c0108d6fe8ebccfd7ffa0064299a3a260ebf3c05d83be23",
    "RECEITA_JANELA_EXCLUSIVA.md": "39dd83174bdbd974b2d23b217105e7572f1d9be0df6f4d3d66cd72c4b70a29ba",
}
HERDADOS_3J = {
    "scripts/passo_fontes.py": "6cba8f361da3bc7f53c958728e3788ca7869ec6c39bf9c487ac1f715ff8b6661",
    "scripts/passo_auditoria_delta.py": "e6bedc77a291acdc4b594c2eabc1f4fd005ead5d4d509e7f71722b173a2dad19",
    "scripts/passo_testes.py": "631f986e629dafeaa75391cd49db6774bc210a1894335ee0357c7860478ecce1",
    "scripts/passo_manifesto.py": "3731e181e548fdd588b7f40d0541d482c91bf3638c9f521f182168c02fd2019d",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3J / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3J.items():
    got = sha(B3J / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3j/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3J / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3J / rel).is_file() and sha(B3J / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3j NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3j_sha256": conferidos, "manifesto_3j": manifesto,
     "scripts_herdados_3j_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3j adaptado em scripts proprios 3k; executor "
                     "guardado 3d reusado como esta, sem fork/copia; "
                     "scripts herdados 3j nao executados"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3j ok, manifesto", manifesto, "snapshot:", snap)
