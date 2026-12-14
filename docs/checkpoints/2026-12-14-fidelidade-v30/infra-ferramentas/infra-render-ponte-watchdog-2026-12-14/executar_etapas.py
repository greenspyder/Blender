#!/usr/bin/env python3
"""Retomada da frente pelo checkpoint (hash confere ou refaz).

Uso: python3 executar_etapas.py     # pula etapas íntegras, refaz o resto
Reusa o checkpoint verificado do pipeline_sandbox (somente leitura de lá).
"""
import hashlib, json, subprocess, sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent
sys.path.insert(0, "/home/hatch/workspace/claude-sandbox/pipeline-iteracao/pipeline_sandbox")
sys.path.insert(0, str(RAIZ))
from checkpoint.ckpt import run_front, atomic_write_json  # noqa: E402


def testes(ctx):
    r = subprocess.run([sys.executable, str(RAIZ / "testes.py")],
                       capture_output=True, text=True, timeout=300)
    print(r.stdout[-3000:])
    if r.returncode != 0:
        raise RuntimeError(f"testes falharam rc={r.returncode}\n{r.stderr[-2000:]}")


def partida(ctx):
    # Sem janela exclusiva: instrumento recusa (rc=3) e grava nao-medido com
    # evidência. Isso é o resultado correto sob contenção, não falha da etapa.
    r = subprocess.run([sys.executable, str(RAIZ / "medir_partida.py")],
                       capture_output=True, text=True, timeout=600)
    print(r.stdout[-2000:])
    if r.returncode not in (0, 3):
        raise RuntimeError(f"medir_partida rc={r.returncode}\n{r.stderr[-2000:]}")


def manifesto(ctx):
    arquivos = {}
    for p in sorted(RAIZ.rglob("*")):
        if p.is_file() and "tmp_testes" not in p.parts and p.name != "manifesto.json" \
                and "__pycache__" not in p.parts:
            arquivos[str(p.relative_to(RAIZ))] = {
                "sha256": hashlib.sha256(p.read_bytes()).hexdigest(),
                "bytes": p.stat().st_size}
    atomic_write_json(RAIZ / "manifesto.json",
                      {"frente": "infra-render-ponte-watchdog-2026-12-14",
                       "estado": "prototipo/checkpoint — fila NAO declarada unico "
                                 "caminho de render (falta medicao real exclusiva)",
                       "arquivos": arquivos})


if __name__ == "__main__":
    print(run_front(RAIZ, {"testes": testes, "partida": partida, "manifesto": manifesto}))
