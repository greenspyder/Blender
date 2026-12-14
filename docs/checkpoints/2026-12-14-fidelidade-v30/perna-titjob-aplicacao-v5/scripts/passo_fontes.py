#!/usr/bin/env python3
"""01_fontes v5: confere hashes integrais da base aplicacao v4 fechada."""
import hashlib, json, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V4 = BASE.parent / "perna-titjob-aplicacao-v4-2026-12-14"
ESP = {
 "v4/RELATORIO.md": (V4/"RELATORIO.md", "bedd5f64e02152389ccf5ae7ce83318528582cbc375a8eee32b15fb9e468098e"),
 "v4/MANIFESTO.sha256": (V4/"MANIFESTO.sha256", "d15263ff95c4334e97f41969bab64ca0b740514a7ae76720ee358b3ff4a1edc0"),
 "v4/folha_fusao": (V4/"sheets/folha_v30_fusao_p3p5_v4.png", "ddba41d5e64415a197ccc60df0227c5621dc632bfd63b8527fa16e113156c7b4"),
 "v4/metricas": (V4/"out/metricas.json", "8bc570d84661d98a5959caee5b80594d95594856418bfb69f38daf05773fbfd9"),
 "v4/receita": (V4/"out/receita_fusao.json", "dc3b8ac4647b79321c1298ed1a0c52f260be506bde2f5cfc1a1b9a6e271355dd"),
 "v4/checkpoint": (V4/"checkpoint.json", "9ed5f5e996bb31a6a12c7f0796cd0b6d9ed3ab5fd0e3d75ea69cb1ea8eb0ded5"),
 "glb_p5": (BASE/"proj/cage_perna_p5.glb", "6151b5898c81626d41579e2bfaa578dcdeb8e7aebd0f8bf1ef5087ea8f0649ba"),
 "dict_base": (BASE/"proj/dicts/depoisO1.json", "368e74b49ce91cbe48c6d73f6dce8fdcec5b526523d36a93d6f0c232828ddebe"),
 "dict_p3long5": (BASE/"proj/dicts/depoisO1_p3long5.json", "ccb930ad3d86c14dc3c45a9e2516886fda949d8f2b43d3b6c43c1dc4075f911b"),
 "dict_p3long10": (BASE/"proj/dicts/depoisO1_p3long10.json", "5a5e90e0583091e30516f6b98067ec99c38095cab001f825baf96dd9dd2eda4d"),
}
fontes = {}
for k, (p, esp) in ESP.items():
    h = hashlib.sha256(p.read_bytes()).hexdigest()
    if h != esp:
        print("HASH DIVERGE", k, h, "!=", esp); sys.exit(1)
    fontes[k] = h
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps(
 {"fontes_sha256": fontes,
  "coordenacao": "perna-titjob-v4 contato/diamante viva ao nascer (P4 raiz/tor/mix+diamante), nao duplicada nem fonte; delta v5=P5+cauda+quadril-pitch"},
 indent=1, ensure_ascii=False) + "\n")
print("fontes ok", len(fontes))
