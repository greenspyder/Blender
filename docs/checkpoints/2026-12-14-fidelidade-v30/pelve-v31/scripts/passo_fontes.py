#!/usr/bin/env python3
"""Fontes fechadas v30 (hash esperado; nao confere = parar). v30 nao editada."""
import hashlib, json, re
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V30 = BASE.parent / "pelve-v30-2026-12-14"
ESPERADO = {
 "RELATORIO_V30.md": "38b2fe6f9012b09a3adb286b575f74dd33976037814748286152157da92f2c1a",
 "PRE_REGISTRO_V30.md": "4ccface8acdae99fd402efd554a14b7bfde53132cc02db7cd9876c0921b842d1",
 "sheets/folha_v30_principal_afastada_v19f_v27x_v28a_v29a_v30b_v30video.png": "31495f3ac12661a7ea2216a51da77ed22728f299db607b5f76167dafd7474afc",
 "sheets/folha_v30_below_k_menor_cap17_v19f_v27x_v28a_v29a_v30a_v30b_v30video.png": "aea3efd360a734874368be1692b5d4cfdd02c9e6e29232ed5d42d1774693b7da",
 "sheets/folha_v30_zoom_below_complemento_v30video.png": "3586104fa2d9b099809f6977afefcae7194408f7571b971804fe295766924437",
 "data/objetivo_v30.json": "b2e5c85d94950e98f392009811d225138864aff94a41e57db2c6e24a468eaeb0",
 "checkpoint.json": "39acf20c24b7830085f09a805346678468e109a1b5c5ecb1490acbc52bcfa983",
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {}
for rel, esp in ESPERADO.items():
    got = sha(V30 / rel)
    assert got == esp, f"fonte v30 diverge {rel}: {got} != {esp}"
    fontes[rel] = got
assert (V30 / "DONE").read_text().strip() == ESPERADO["checkpoint.json"], "DONE v30 conteudo != checkpoint"
controles = {}
padrao = re.compile(r"^(base|ride|ass)_(diag)?(v19f|v27x|v28a|v29a|v30b)_(below|rear|rearfar|rearlow|sidefar)\.png$")
for p in sorted((BASE / "out").glob("*.png")):
    if not padrao.match(p.name):
        continue
    q = V30 / "out" / p.name
    assert q.exists(), f"controle sem origem v30: {p.name}"
    assert sha(p) == sha(q), f"controle diverge v30: {p.name}"
    controles[p.name] = sha(p)
assert len(controles) == 65, f"controles={len(controles)} esperado=65"
fontes["BRIEF.json"] = sha(BASE / "BRIEF.json")
fontes["PRE_REGISTRO_V31.md"] = sha(BASE / "PRE_REGISTRO_V31.md")
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(json.dumps(
    {"clause": "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.",
     "fontes_v30_sha256": fontes, "controles_reutilizados_sha256": controles},
    indent=1, ensure_ascii=False) + "\n")
print("fontes v30 conferidas", len(ESPERADO), "controles", len(controles))
