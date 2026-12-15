#!/usr/bin/env python3
"""Etapa 01_fontes v22: confere hashes FECHADOS da base maos v21 +
interface bracos20 (AY/AZ/BA/BB/BC/BD); bracos21 so entra se
DONE+RELATORIO+folha existirem na coleta (registrado, nao bloqueia:
interface cai p/ bracos20 fechada sem empilhar). Hash nao confere = parar."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
ESPERADO = {
 "../maos-v21-2026-12-14/RELATORIO.md": "1f2869dfc3caff2efd63bf39a638c7c5c1d3dfe25155c700533400d42178687e",
 "../maos-v21-2026-12-14/MANIFESTO.sha256": "b5b62082215be6a8f6cbdcb19d2ee947486490a1181121a6a8a9f3c66ed58776",
 "../maos-v21-2026-12-14/checkpoint.json": "da122a21e631f59d8ac97b5e9d59d13fa8c545e02a63ce14eaefe646f81a99c4",
 "../maos-v21-2026-12-14/sheets/folha_principal_titjob_semroupa_v21.png": "9929645d9f2c1c2c865150c7eb5c1cfdb5032c43098bf76d683c559302f223f3",
 "../maos-v21-2026-12-14/sheets/folha_interface_opcoes_v21.png": "252378d034d57c18fc6a31a758290ffe9b4de089f5c82e1d5b2644bc605e615c",
 "../maos-v21-2026-12-14/sheets/folha_v30_lado_a_lado_v21.png": "8b555c59995ddfbaeb0c43698effbf7c6fbaa3da67496659256abb1dcedd1044",
 "../maos-v21-2026-12-14/v21_controle_prop.npz": "8e26c43eb331e703aed834f37e985c7788a78794a709edd075d8c160f69641ad",
 "../maos-v21-2026-12-14/v21_retopoA.npz": "14b2a6aeede6d15e89d0bc0df849b4ab5b4caabc4c257fadff78ecafecde62f1",
 "../maos-v21-2026-12-14/v21_banda_blow.npz": "d62e72cc6ee3f63624336eefb7704d84eb6680c290aa61feedb13617babdbcdd",
 "../maos-v21-2026-12-14/v21_formaA.npz": "7b49a501406eb5dd80dfa2cade92ddebc4b1ffd120a2aa07cf42ce67dcd2a6fd",
 "../maos-v21-2026-12-14/v21_formaB.npz": "fa117bf58b675e9291f5686c232b3e1e7c275c015614d5ad9f45700ab1b1ba10",
 "../titjob-bracos-v20-2026-12-14/RELATORIO.md": "1da1dadcf8a137ac053013f0ee225025048ad58ebdc155ce38af5fff0ff42379",
 "../titjob-bracos-v20-2026-12-14/checkpoint.json": "e9030cd65858b264e8a0921f2ae9cb83f07aeeb3bdc498b516b9bbaccf115125",
 "proj/dicts_bracos20/depois_bracosOPAYv20.json": "b31bcee0ebe8e04ab325e0e7e91f14d50249b052f6a69ebd12652042f3abf896",
 "proj/dicts_bracos20/depois_bracosOPAZv20.json": "6135bd6b3449ce0bf76e02df469714637e5d402f0b358b0ffa1f45e5cb677392",
 "proj/dicts_bracos20/depois_bracosOPBAv20.json": "c5e5dbf508f92cbd0525893f0678aec852b60ee26812d741415670a5819c81bb",
 "proj/dicts_bracos20/depois_bracosOPBBv20.json": "a8f5b62445af38eaca49e349db361d09df7f0247fa3d7a17eeaf006cf1b549ae",
 "proj/dicts_bracos20/depois_bracosOPBCv20.json": "956135ce38d22e365692a801b4bc63bb8580d3639e5c1aeb39fbffcd12c84d89",
 "proj/dicts_bracos20/depois_bracosOPBDv20.json": "31c5cbd63f9a6e0238e992ba32998feddba879bf7132b6d93f5ab22a70ff5f54",
 "BRIEF.json": None,
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = {}
for rel, esp in ESPERADO.items():
    h = sha(BASE / rel)
    if esp and h != esp:
        raise SystemExit(f"hash nao confere {rel}: {h} != {esp} - parar")
    fontes[rel] = h
# DONE v21 = hash do checkpoint (conteudo), manifesto 564 linhas
done = (BASE.parent / "maos-v21-2026-12-14/DONE").read_text().strip()
assert done == ESPERADO["../maos-v21-2026-12-14/checkpoint.json"], done
man = (BASE.parent / "maos-v21-2026-12-14/MANIFESTO.sha256").read_text().strip().splitlines()
fontes["_v21_manifesto_linhas"] = len(man)
b21 = BASE.parent / "titjob-bracos-v21-2026-12-14"
folhas = list((b21 / "sheets").glob("*.png")) if (b21 / "sheets").exists() else []
fontes["_bracos21_fechada_done_rel_folha"] = bool(
    (b21 / "DONE").exists() and (b21 / "RELATORIO.md").exists() and folhas)
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/fontes.json").write_text(
    json.dumps({"fontes_sha256": fontes}, indent=1, ensure_ascii=False) + "\n")
print("fontes ok; manifesto v21 linhas=", len(man),
      "bracos21_fechada=", fontes["_bracos21_fechada_done_rel_folha"])
