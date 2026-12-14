#!/usr/bin/env python3
"""Etapa 04: aplica checkpoint a uma frente scratch existente sem tocar
nos originais — declara uma frente-exemplo cujas entradas apontam (só
leitura) para artefatos fechados da pelve-v13, executa/retoma, e prova
hash+mtime dos originais idênticos antes/depois."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from checkpoint_frentes import ckpt  # noqa: E402

RAIZ = Path(__file__).resolve().parent.parent
EXEMPLO = RAIZ / "exemplos/aplicado-pelve-v12"
ORIGINAIS = [RAIZ.parent / "pelve-v13-2026-12-14/RELATORIO_V12.md",
             RAIZ.parent / "pelve-v13-2026-12-14/MANIFESTO_V12.sha256"]
REL = ["../../../pelve-v13-2026-12-14/RELATORIO_V12.md",
       "../../../pelve-v13-2026-12-14/MANIFESTO_V12.sha256"]


def foto():
    return {str(p): {"sha256": ckpt.sha256_file(p),
                     "mtime_ns": p.stat().st_mtime_ns, "bytes": p.stat().st_size}
            for p in ORIGINAIS}


def main():
    antes = foto()
    etapa = ["{python}", "../../scripts/exemplo_etapa.py"]
    ckpt.create_front(EXEMPLO, {
        "front_id": "exemplo-aplicado-pelve-v12",
        "params": {"origem": "pelve-v13-2026-12-14 (artefatos V12, só leitura)"},
        "steps": [
            {"name": "01_inventario", "fn": "cmd", "version": 1,
             "params": {"argv": etapa + ["inventario"]},
             "inputs": REL + ["../../scripts/exemplo_etapa.py"],
             "outputs": ["inventario.json"]},
            {"name": "02_verificacao", "fn": "cmd", "version": 1,
             "params": {"argv": etapa + ["verificacao"]},
             "inputs": ["inventario.json"] + REL,
             "outputs": ["verificacao.json"]},
            {"name": "03_resumo", "fn": "cmd", "version": 1,
             "params": {"argv": etapa + ["resumo"]},
             "inputs": ["inventario.json", "verificacao.json"],
             "outputs": ["resumo.md"]}]})
    plano_antes = ckpt.format_plan([ckpt.plan_front(EXEMPLO)])
    r = ckpt.run_front(EXEMPLO)
    r2 = ckpt.run_front(EXEMPLO)  # retomada repetida: precisa ser no-op
    depois = foto()
    resultado = {"plano_antes": plano_antes, "execucao": r, "retomada_repetida": r2,
                 "originais_antes": antes, "originais_depois": depois,
                 "originais_intactos": antes == depois}
    ckpt.atomic_write_json(RAIZ / "out/exemplo.json", resultado)
    print(plano_antes)
    print(r, r2, "originais_intactos=", antes == depois)
    ok = (r["status"] in ("concluida", "ja_concluida")
          and r2["status"] == "ja_concluida" and r2["executed"] == []
          and antes == depois)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
