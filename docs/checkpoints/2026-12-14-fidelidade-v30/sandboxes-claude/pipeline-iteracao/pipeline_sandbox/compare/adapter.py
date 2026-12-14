"""Adaptador: liga QUALQUER comparador com a interface documentada ao pacote.

Interface esperada (docs/FORMATS.md §4):
    fn(candidate_rgb: uint8 HxWx3, reference_rgb: uint8 HxWx3, id_pair=None) -> {
        "discrepancies": [{"nome","bbox":[x0,y0,x1,y1],"tipo","severidade":float,
                           "severidade_rotulo","visibilidade":"visivel"|"limiar",
                           "peak_max_local","diametro_px", ...}],   # ordenadas por severidade
        "global": {...}}
Se o comparador real tiver outra assinatura, escreva um embrulho de 10 linhas e aponte para ele.
"""
from __future__ import annotations

import hashlib, importlib
from pathlib import Path

import cv2

REQUIRED = ("nome", "bbox", "tipo", "severidade", "visibilidade")


def load(spec: str):
    mod, fn = spec.split(":")
    return getattr(importlib.import_module(mod), fn)


def read_rgb(path):
    img = cv2.imread(str(path), cv2.IMREAD_COLOR)
    if img is None:
        raise FileNotFoundError(path)
    return cv2.cvtColor(img, cv2.COLOR_BGR2RGB)


def read_id(path):
    return None if not path or not Path(path).exists() else cv2.imread(str(path), cv2.IMREAD_UNCHANGED)


def sha256(path) -> str:
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def run(fn, cand: dict, ref: dict, use_id: bool = False) -> dict:
    """cand/ref: {"image": caminho, "id": caminho opcional}."""
    a, b = read_rgb(cand["image"]), read_rgb(ref["image"])
    kw = {}
    if use_id:
        ia, ib = read_id(cand.get("id")), read_id(ref.get("id"))
        if ia is not None and ib is not None:
            kw["id_pair"] = (ia, ib)
    out = fn(a, b, **kw)
    for d in out["discrepancies"]:
        missing = [k for k in REQUIRED if k not in d]
        if missing:
            raise ValueError(f"comparador não cumpre a interface: faltam {missing}")
    return out
