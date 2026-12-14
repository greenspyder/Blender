#!/usr/bin/env python3
"""Trabalhador do caos: 3 frentes x 6 etapas determinísticas, retomada total.
Uso: caos_worker.py RAIZ"""
import hashlib
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from checkpoint_frentes import ckpt  # noqa: E402

N_FRENTES, N_ETAPAS, SONO_S = 3, 6, 0.08


def trabalha(ctx):
    dados = b"".join(ctx.path(r).read_bytes() for r in ctx.step["inputs"])
    time.sleep(SONO_S)  # janela para o SIGKILL cair no meio da etapa
    h = hashlib.sha256(dados + ctx.step["name"].encode()).digest()
    ctx.write(ctx.step["outputs"][0], (h * 2048)[:65536])  # 64 KiB determinísticos


def main():
    root = Path(sys.argv[1])
    root.mkdir(parents=True, exist_ok=True)
    for f in range(N_FRENTES):
        d = root / f"frente_{f:02d}"
        d.mkdir(exist_ok=True)
        ckpt.atomic_write_bytes(d / "entrada.txt", f"entrada-{f}".encode())
        steps = []
        for i in range(N_ETAPAS):
            steps.append({"name": f"{i:02d}_etapa", "fn": "trabalha", "version": 1,
                          "inputs": ["entrada.txt"] if i == 0 else [f"out/{i-1:02d}.bin"],
                          "outputs": [f"out/{i:02d}.bin"]})
        ckpt.create_front(d, {"front_id": f"frente_{f:02d}", "params": {}, "steps": steps})
    out = ckpt.resume_all(root, {"trabalha": trabalha})
    print(out)


if __name__ == "__main__":
    main()
