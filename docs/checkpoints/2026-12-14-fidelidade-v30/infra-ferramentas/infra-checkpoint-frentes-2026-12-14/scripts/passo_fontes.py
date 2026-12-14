#!/usr/bin/env python3
"""Etapa 01: confere os hashes das fontes da verificação (handoff)."""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from checkpoint_frentes import ckpt  # noqa: E402

ESPERADO = {
    "../../claude-sandbox/pipeline-iteracao/RELATORIO_VERIFICACAO.md":
        "a5bd2c0345902c472313355b16b3781805aea81fa08a2a317053556a2305d70b",
    "../../claude-sandbox/pipeline-iteracao/pipeline_sandbox/checkpoint/ckpt.py":
        "bb8a0e47d9212c57e10551e80e7e260883bb4e65f0f2fbbed39185b585a76b25",
}


def main():
    raiz = Path(__file__).resolve().parent.parent
    fontes = {}
    for rel, esperado in ESPERADO.items():
        p = raiz / rel
        got = ckpt.sha256_file(p)
        fontes[rel] = {"sha256": got, "esperado": esperado,
                       "confere": got == esperado, "bytes": p.stat().st_size}
        if got != esperado:
            print(f"FONTE DIVERGE: {rel}\n  esperado {esperado}\n  obtido   {got}",
                  file=sys.stderr)
            return 1
    ckpt.atomic_write_json(raiz / "out/fontes.json", fontes)
    print(json.dumps(fontes, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
