#!/usr/bin/env python3
"""Validacao ESTRITA do manifesto da folha (adocao pelas frentes prioritarias).

Complementa folha_veredito.validar_manifesto (infra3) sem forkar: chama o
validador original e acrescenta o que ele nao cobra — motivo obrigatorio do
sem-equivalente, vistas/variantes nao vazias, imagem+id declarados por celula,
hide exatamente normativo. Uso como biblioteca ou CLI: validar_manifesto_estrito.py manifesto.json
"""
import json, sys
from pathlib import Path
sys.path.insert(0, "/home/hatch/workspace/scratch/infra-folha-veredito-id-2026-12-14/codigo")
import folha_veredito as fv  # noqa: E402

def validar_estrito(man):
    fv.validar_manifesto(man)  # normativo infra3 (sem roupa/hide/diag/V30)
    erros = []
    if sorted(man.get("hide", [])) != ["dress_001*", "panties_001*"]:
        erros.append(f"hide deve ser exatamente ['dress_001*','panties_001*'], veio {man.get('hide')}")
    if not man.get("vistas"): erros.append("vistas vazio")
    if len(man.get("variantes", {})) < 1: erros.append("sem variantes")
    for view, ref in man.get("referencia", {}).items():
        if ref.get("sem_equivalente_declarado") and not ref.get("motivo_sem_equivalente"):
            erros.append(f"vista {view}: sem_equivalente_declarado sem motivo")
        if not ref.get("image"): erros.append(f"vista {view}: referencia sem image")
    for vn, per in man.get("variantes", {}).items():
        for view in man.get("vistas", []):
            cel = per.get(view)
            if cel is None:
                erros.append(f"{vn}/{view}: celula ausente (declare a vista ou remova de vistas)")
            elif not cel.get("image") or not cel.get("id"):
                erros.append(f"{vn}/{view}: exige image E id (.id.png) — sem ID o rotulo nao vale")
    if erros: raise ValueError("manifesto estrito recusado: " + "; ".join(erros))
    return True

if __name__ == "__main__":
    validar_estrito(json.loads(Path(sys.argv[1]).read_text()))
    print("manifesto estrito: ok")
