#!/usr/bin/env python3
"""Etapas da frente-exemplo aplicada sobre artefatos de uma frente real
existente (pelve-v13, arquivos V12 fechados), SOMENTE LEITURA nos originais.
Uso: exemplo_etapa.py inventario|verificacao|resumo  (cwd = frente-exemplo)"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from checkpoint_frentes import ckpt  # noqa: E402

ORIGINAIS = ["../../../pelve-v13-2026-12-14/RELATORIO_V12.md",
             "../../../pelve-v13-2026-12-14/MANIFESTO_V12.sha256"]


def inventario(frente: Path):
    itens = {}
    for rel in ORIGINAIS:
        p = frente / rel
        itens[rel] = {"sha256": ckpt.sha256_file(p), "bytes": p.stat().st_size}
    ckpt.atomic_write_json(frente / "inventario.json", itens)


def verificacao(frente: Path):
    inv = json.loads((frente / "inventario.json").read_text())
    confere = {rel: ckpt.sha256_file(frente / rel) == v["sha256"]
               for rel, v in inv.items()}
    manifesto = (frente / ORIGINAIS[1]).read_text().splitlines()
    ckpt.atomic_write_json(frente / "verificacao.json", {
        "originais_conferem_com_inventario": confere,
        "manifesto_v12_linhas": len([l for l in manifesto if l.strip()]),
        "leitura_somente": True})


def resumo(frente: Path):
    v = json.loads((frente / "verificacao.json").read_text())
    inv = json.loads((frente / "inventario.json").read_text())
    linhas = ["# Exemplo aplicado — frente existente sob checkpoint (só leitura)", "",
              "Artefatos V12 da frente `pelve-v13-2026-12-14` declarados como",
              "entradas; nenhum arquivo original foi tocado (hash+mtime provados",
              "pela etapa externa em `out/exemplo.json`).", ""]
    for rel, item in inv.items():
        linhas.append(f"- `{rel}` — {item['bytes']} bytes — sha256 `{item['sha256']}`")
    linhas += ["", f"Verificação: `{json.dumps(v, ensure_ascii=False)}`", ""]
    ckpt.atomic_write_bytes(frente / "resumo.md", ("\n".join(linhas)).encode())


if __name__ == "__main__":
    frente = Path.cwd()
    {"inventario": inventario, "verificacao": verificacao,
     "resumo": resumo}[sys.argv[1]](frente)
