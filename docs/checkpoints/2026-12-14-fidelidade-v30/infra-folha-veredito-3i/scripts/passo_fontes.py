#!/usr/bin/env python3
"""01_fontes 3i: confere base 3h por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg no mesmo
instante (dois eixos). 180 jobs/passe ID somente se janela exclusiva livre
(0 Godot e load1 <= ncpu) e sem competir com prioritarias; senao preparo
offline e pendente declarado. Scripts herdados da 3h: somente hashes
conferidos, NUNCA executados aqui; executor guardado 3d reusado como esta
(hash conferido). Hash nao confere = parar (exit 1).
Reutilizacao registrada: metodo da 3h adaptado em script proprio 3i.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3H = SCRATCH / "infra-folha-veredito-id-3h-2026-12-14"
B3D = SCRATCH / "infra-folha-veredito-id-3d-2026-12-14"
ESPERADO = {
    "BRIEF.json": "1a0c40965c3d9f0b65f9468bbbc370343d6eb9f8f8f8f345709b34b9ec3931bd",
    "front.json": "d31b5649bc168bd04e2ec6a5f9f54169b205bd7b7537eaf66645aa88a81c4101",
    "checkpoint.json": "3be1d271475d7eecbde2f456c4cdf64e80712930abb9e1baf3b704c424eceede",
    "DONE": "9c527a131bc1d1b09cde330d45ea619ca2f0e1f923decbd069a9e709eea4460a",
    "RELATORIO.md": "ffdf92e50a43d1d27ea8f236f4260e08557588ac18ed3c26b0d405f022230fd5",
    "MANIFESTO.json": "b2a4d2c84da801a73885a7106a3f2322b1bbd536f0951459942635e9ce403df1",
    "README.md": "6e094d0611ec05a8dfb370d376ea11d5ba133d741569d7a24a784be8f577a464",
    "RECEITA_JANELA_EXCLUSIVA.md": "adc27c31f359e961a806cb860ed9ee6f44c8632692275b22c302cf3efb20ce95",
}
HERDADOS_3H = {
    "scripts/passo_fontes.py": "d34865ebf3dd6617c3e80edcaa312f126226e032a72db09f29374e63112856f3",
    "scripts/passo_auditoria_delta.py": "227142d33d265a07dedeeee0242750de3b4a67ef2ad4f9223c8dbf5ee51a993b",
    "scripts/passo_testes.py": "21d468e2b480ca61429de27f23f385da02f213c6d9809b70998677e10026cc0b",
    "scripts/passo_manifesto.py": "8ac6a3aac84e6b995dac8df8f92999812224e22139175dea5544813a7d5c2d41",
}
EXECUTOR_ESPERADO = "3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3H / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
herdados = {}
for rel, esp in HERDADOS_3H.items():
    got = sha(B3H / rel)
    herdados[rel] = got
    if got != esp:
        falhas.append({"arquivo": "3h/" + rel, "esperado": esp, "obtido": got})
exec_sha = sha(B3D / "executor/executar_c2_guardado.py")
if exec_sha != EXECUTOR_ESPERADO:
    falhas.append({"arquivo": "executor_3d", "esperado": EXECUTOR_ESPERADO,
                   "obtido": exec_sha})
man = json.loads((B3H / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3H / rel).is_file() and sha(B3H / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3h NAO confere: falhas={falhas} manifesto={manifesto}")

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
    {"base_3h_sha256": conferidos, "manifesto_3h": manifesto,
     "scripts_herdados_3h_sha256_conferidos_nao_executados": herdados,
     "executor_3d_sha256": exec_sha,
     "reutilizacao": "metodo 3h adaptado em scripts proprios 3i; executor "
                     "guardado 3d reusado como esta, sem fork/copia; "
                     "scripts herdados 3h nao executados"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3h ok, manifesto", manifesto, "snapshot:", snap)
