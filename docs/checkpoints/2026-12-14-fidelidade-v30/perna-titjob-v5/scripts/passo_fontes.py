#!/usr/bin/env python3
"""01_fontes: pinos fechados v4 + fusao aplicacao-v4. Hash diverge = parar."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCR = BASE.parent
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
PINOS = {
 "v4/RELATORIO.md": (SCR/"perna-titjob-v4-2026-12-14/RELATORIO.md","f3f06ffb3ca09040957e1d6166ee3188b72f6434882f9ac95faef2aa67fe6195"),
 "v4/MANIFESTO.sha256": (SCR/"perna-titjob-v4-2026-12-14/MANIFESTO.sha256","7ae17b3cb63e4d26392b9037e9ce06e36f12c8eeef344cb95ac37009092c1393"),
 "v4/sheets/folha_v30_perna_v4.png": (SCR/"perna-titjob-v4-2026-12-14/sheets/folha_v30_perna_v4.png","072c447f2bbeef26e3e4e30455baa0783883b16cb87830668d734023d0e6169f"),
 "v4/out/metricas.json": (SCR/"perna-titjob-v4-2026-12-14/out/metricas.json","720b7c3a2fb08cfb6cd5af38e7acc31ef5d6d3de8b5385fcd67ef195fc27830c"),
 "v4/checkpoint.json": (SCR/"perna-titjob-v4-2026-12-14/checkpoint.json","5e307ab3bbdfac7275b14a8a3d566ec58700fd0f1aefa574d0ba94879bd70031"),
 "aplicacao-v4/RELATORIO.md": (SCR/"perna-titjob-aplicacao-v4-2026-12-14/RELATORIO.md","bedd5f64e02152389ccf5ae7ce83318528582cbc375a8eee32b15fb9e468098e"),
 "aplicacao-v4/out/receita_fusao.json": (SCR/"perna-titjob-aplicacao-v4-2026-12-14/out/receita_fusao.json","dc3b8ac4647b79321c1298ed1a0c52f260be506bde2f5cfc1a1b9a6e271355dd"),
 "proj/cage_perna_p5.glb": (BASE/"proj/cage_perna_p5.glb","6151b5898c81626d41579e2bfaa578dcdeb8e7aebd0f8bf1ef5087ea8f0649ba"),
 "proj/dicts/depoisO1_p3long5_mix.json": (BASE/"proj/dicts/depoisO1_p3long5_mix.json","9e7389185df65beca41783b63a5ffe824b4810427e24a3bfca92eb51e6c55375"),
 "proj/dicts/depoisO1_p3long10_mix.json": (BASE/"proj/dicts/depoisO1_p3long10_mix.json","9877e6beccd4c5b876ecaefacdd80152cd1d83d29dfa908961cbb51271f01f49"),
 "BRIEF.json": (BASE/"BRIEF.json", None),
}
fontes, erros = {}, []
for nome,(p,esperado) in PINOS.items():
    h = sha(p); fontes[nome] = h
    if esperado and h != esperado: erros.append(f"{nome}: {h} != {esperado}")
if erros:
    print("FONTES DIVERGEM:\n"+"\n".join(erros), file=sys.stderr); sys.exit(2)
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps({"fontes_sha256": fontes, "pinos_ok": True}, indent=1, ensure_ascii=False)+"\n")
print("fontes ok:", len(fontes))
