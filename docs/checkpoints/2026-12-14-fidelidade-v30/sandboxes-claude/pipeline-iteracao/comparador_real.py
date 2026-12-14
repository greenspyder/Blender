"""Embrulho: comparador REAL (refcompare-r4 python_mirror) na interface do pacote.

O comparador real exige Y premultiplicado + alfa + rótulos semânticos.
Aqui derivamos alfa do fundo (cor do canto) e rótulo único "outros" (12)
para todo o corpo — ou seja: sem passe de ID semântico, que é exatamente
o limite declarado (volume interno lê como sombreamento/outros).
"""
import sys
import numpy as np

import importlib.util, sys
_spec = importlib.util.spec_from_file_location(
    "refcompare_core_py",
    "/home/hatch/workspace/claude-sandbox/refcompare-r4/tools/refcompare/python_mirror/compare.py")
rc = importlib.util.module_from_spec(_spec)
sys.path.insert(0, "/home/hatch/workspace/claude-sandbox/refcompare-r4/tools/refcompare/python_mirror")
_spec.loader.exec_module(rc)


def _ya(rgb):
    img = rgb.astype(np.float64) / 255.0
    bg = img[0, 0]
    dist = np.abs(img - bg).max(axis=2)
    alpha = np.clip(dist / 0.08, 0.0, 1.0)
    y = (0.299 * img[..., 0] + 0.587 * img[..., 1] + 0.114 * img[..., 2]) * alpha
    return y, alpha


def compare_real(candidate, reference, id_pair=None):
    YR, aR = _ya(reference)
    YC, aC = _ya(candidate)
    labR = np.where(aR >= 0.5, 12, 0).astype(np.int64)
    labC = np.where(aC >= 0.5, 12, 0).astype(np.int64)
    out = rc.analyze_view(YR, aR, labR, YC, aC, labC)
    discs = []
    for i, b in enumerate(sorted(out["blobs"], key=lambda b: -b["peak"])):
        peak = float(b["peak"])
        tipo = rc.classify(b, None)[0]
        discs.append({
            "nome": f"D{i+1}",
            "bbox": [int(v) for v in b["bbox"]],
            "tipo": str(tipo),
            "severidade": peak,
            "severidade_rotulo": "media" if peak >= 0.08 else "baixa",
            "visibilidade": "visivel" if peak >= 0.05 else "limiar",
            "peak_max_local": peak,
            "diametro_px": float(max(b["bbox"][2] - b["bbox"][0], b["bbox"][3] - b["bbox"][1]) + 1),
        })
    vol_r = float((aR >= 0.5).sum()); vol_c = float((aC >= 0.5).sum())
    return {"discrepancies": discs,
            "global": {"volume_delta_pct": 100.0 * (vol_c - vol_r) / max(vol_r, 1.0),
                       "deslocamento_px": [0.0, 0.0], "ew_max": float(out["ew_max"]),
                       "comparador": "refcompare-r4-python"}}
