#!/usr/bin/env python3
"""01_fontes: confere base 3c por sha256 integral + snapshot unico da guarda.

Snapshot SEM polling: uma leitura de /proc (exe Godot) + loadavg. Decide
executar 180 jobs/passe ID somente se janela exclusiva livre (0 Godot e
load1 <= ncpu); senao a frente e preparo offline e declara pendente.
Hash nao confere = parar (exit 1), nao seguir.
"""
import hashlib, json, os, time
from pathlib import Path
os.nice(19)
BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3C = SCRATCH / "infra-folha-veredito-id-3c-2026-12-14"
ESPERADO = {
    "RELATORIO.md": "9fa434e6b208174ca982977133d77ccfc4881168cdb7bafa4ac021a41496d582",
    "DESENHO_C2_PREREGISTRADO.md": "8be8f59c1319635a8f2e836ef453591825a14ecff1a96f05deb10286876cf9bd",
    "RECEITA_C2_E_PASSE_ID.md": "4c6da2853a54d590ee3c46687bb55e05bd725de7d0623a87571de42c6ac65f5f",
    "biblioteca/kit_folha_id.py": "182a99b2a50488f9976148cef8ba32fbf575c62bca6f2bf548ef0227bc687f8f",
    "out/plano_c2.json": "4562e3b2094741fb5fe3b98708d23ba7ad8fb1e6c351b7bdedb6791fdae473aa",
    "MANIFESTO.json": "41219fa5f67ccb909b6749440bf7cf00f97be91354b78164b74baa21a45404fb",
    "checkpoint.json": "d7c0e147f2b19d25875cc8d22c1ea853309fba4197b95c362af84ecdfc7365c1",
    "DONE": "cf98655e7e7c8f599c9bc9d8ac2896b13c6c5f2c08534908bb16bb8d1f01ab53",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

conferidos, falhas = {}, []
for rel, esp in ESPERADO.items():
    got = sha(B3C / rel)
    conferidos[rel] = got
    if got != esp:
        falhas.append({"arquivo": rel, "esperado": esp, "obtido": got})
# manifesto 3c integro arquivo a arquivo
man = json.loads((B3C / "MANIFESTO.json").read_text())
ok = sum(1 for rel, esp in man["arquivos_sha256"].items()
         if (B3C / rel).is_file() and sha(B3C / rel) == esp)
manifesto = {"arquivos": len(man["arquivos_sha256"]), "integros": ok}
if falhas or ok != len(man["arquivos_sha256"]):
    raise SystemExit(f"base 3c NAO confere: falhas={falhas} manifesto={manifesto}")

# snapshot unico (sem polling, sem sleep)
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
    {"base_3c_sha256": conferidos, "manifesto_3c": manifesto,
     "herdado_3c": "larguras 2/2.828/4 x categoria x d_vis, n30/estrato, "
                   "180 jobs, herdado>=29/30, forte90 30/30, plano 180/180, "
                   "testes 35/35, adocao 0 prioritarias, passe ID/C2 pendentes"},
    indent=1, ensure_ascii=False) + "\n")
(BASE / "out/snapshot_guarda.json").write_text(
    json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
print("fontes 3c ok", len(conferidos), "manifesto", manifesto,
      "| godot", len(godot), "load1", round(load1, 2), "livre", livre)
