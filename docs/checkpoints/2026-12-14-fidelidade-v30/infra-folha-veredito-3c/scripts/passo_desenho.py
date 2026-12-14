#!/usr/bin/env python3
"""02_desenho_poder: congela o desenho C2 (hash canonico) + poder/IC/simulacao."""
import hashlib, json, os, sys
from pathlib import Path
os.nice(10)  # baixa prioridade sem inanição total sob contenção
BASE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE / "biblioteca"))
import kit_folha_id as kit

canon = json.dumps(kit.DESENHO_C2, sort_keys=True, ensure_ascii=False)
desenho = {"desenho": kit.DESENHO_C2,
           "desenho_sha256_canonico": hashlib.sha256(canon.encode()).hexdigest(),
           "biblioteca_sha256": hashlib.sha256(
               (BASE / "biblioteca/kit_folha_id.py").read_bytes()).hexdigest(),
           "base_3b": "largura 2.0: 6/17; >2.0: 11/11; falhas inclusive d_vis 17.77; "
                      "pele inconclusivo (n=4); C2 aberto n>=20/faixa x categoria"}
poder = {"tabela_poder_ic": kit.tabela_poder_ic(),
         "simulacao_decisao": kit.simular_decisao(kit.CENARIOS),
         "cenarios_pod": {nome: {f"L{l}|{c}": p for (l, c), p in pod.items()}
                          for nome, pod in kit.CENARIOS.items()}}
for nome, obj in [("out/desenho_c2.json", desenho), ("out/poder_ic.json", poder)]:
    (BASE / nome).write_text(json.dumps(obj, indent=1, ensure_ascii=False) + "\n")
print("desenho sha256", desenho["desenho_sha256_canonico"])
print("simulacao A:", poder["simulacao_decisao"]["A_salto_3b"])
