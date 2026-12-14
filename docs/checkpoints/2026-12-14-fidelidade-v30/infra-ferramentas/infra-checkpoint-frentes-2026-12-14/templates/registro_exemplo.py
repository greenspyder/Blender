"""Esqueleto de registro Python de uma frente (alternativa a etapas cmd).

Uso: python3 -m checkpoint_frentes run <frente> --registry registro.py
No front.json, a etapa declara "fn": "nome_da_funcao". Ao mudar o
comportamento da função, suba o "version" da etapa no front.json —
é isso que invalida o registro antigo (o código em si não é hasheado;
se quiser isso, declare o próprio arquivo .py como input da etapa).
"""
import hashlib
import json


def hash_fontes(ctx):
    """ctx.front_dir, ctx.params (params da frente + da etapa),
    ctx.step (declaração), ctx.path(rel), ctx.write/write_json (atômicos)."""
    fontes = {}
    for rel in ctx.step["inputs"]:
        p = ctx.path(rel)
        fontes[rel] = {"sha256": hashlib.sha256(p.read_bytes()).hexdigest(),
                       "bytes": p.stat().st_size}
    ctx.write_json(ctx.step["outputs"][0], fontes)


REGISTRY = {"hash_fontes": hash_fontes}
