#!/usr/bin/env python3
"""01_fontes: confere a base 3b por sha256 (hash nao confere = parar) e
registra se ha Godot de frente prioritaria vivo (janela exclusiva ou nao)."""
import hashlib, json, os
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
B3 = Path("/home/hatch/workspace/scratch/infra-folha-veredito-id-3b-2026-12-14")
INFRA3 = Path("/home/hatch/workspace/scratch/infra-folha-veredito-id-2026-12-14")
MIRROR = Path("/home/hatch/workspace/claude-sandbox/refcompare-r4/tools/refcompare/python_mirror")
ESPERADO = {
    "3b/RELATORIO.md": (B3 / "RELATORIO.md",
        "a42759ea052d27bcb8a1b118150afe18e7a107740f76759beb576526781fd0da"),
    "3b/RECEITA_PASSE_ID_REAL.md": (B3 / "RECEITA_PASSE_ID_REAL.md",
        "56e59f71adb81c1972034d141aa0c52fb23fb0b61174ddb2a5872c644f6c5f41"),
    "3b/ADOCAO_MANIFESTO.md": (B3 / "ADOCAO_MANIFESTO.md",
        "7d2bdc09565efd57cacbc2000520e6ae625949a9b56c741ffa0dc6646c1a5e7a"),
    "3b/MANIFESTO.json": (B3 / "MANIFESTO.json",
        "a4450f696db2935fdd3278388bdbeb9600b7291f63aeb91e1ee7b4b121bde40f"),
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

fontes, problemas = {}, []
for nome, (p, esperado) in ESPERADO.items():
    fontes[nome] = sha(p)
    if fontes[nome] != esperado:
        problemas.append(f"{nome}: {fontes[nome]} != esperado {esperado}")
# manifesto 3b integro arquivo a arquivo
man = json.loads((B3 / "MANIFESTO.json").read_text())
ok = 0
for rel, h in man["arquivos_sha256"].items():
    if sha(B3 / rel) == h:
        ok += 1
    else:
        problemas.append(f"manifesto 3b diverge: {rel}")
# fontes de codigo que o desenho/gerador usam (registrar, sem esperado fixo)
for nome, p in [("infra3/spec_c2_id.md", INFRA3 / "frente/out/spec_c2_id.md"),
                ("infra3/comparador_id.py", INFRA3 / "codigo/comparador_id.py"),
                ("infra3/folha_veredito.py", INFRA3 / "codigo/folha_veredito.py"),
                ("mirror/figure.py", MIRROR / "figure.py"),
                ("mirror/compare.py", MIRROR / "compare.py"),
                ("3b/out/calibracao_largura.json", B3 / "out/calibracao_largura.json"),
                ("3b/out/manifesto_exemplo.json", B3 / "out/manifesto_exemplo.json")]:
    fontes[nome] = sha(p)
# Godot vivo? (somente leitura de /proc; nao competir com frente prioritaria)
godot = []
for pid in os.listdir("/proc"):
    if not pid.isdigit():
        continue
    try:
        cmd = Path(f"/proc/{pid}/cmdline").read_bytes().replace(b"\0", b" ").decode(errors="ignore")
    except OSError:
        continue
    if "Godot" in cmd and "render" in cmd:
        godot.append({"pid": int(pid), "cmd_resumo": cmd.strip()[:160]})
out = {"fontes_sha256": fontes,
       "manifesto_3b": {"ok": ok, "total": len(man["arquivos_sha256"])},
       "godot_render_vivo": godot,
       "janela_exclusiva": len(godot) == 0,
       "problemas": problemas}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print("fontes ok; manifesto 3b", ok, "/", len(man["arquivos_sha256"]),
      "; godot vivo:", len(godot), "; problemas:", problemas)
if problemas:
    raise SystemExit(1)
