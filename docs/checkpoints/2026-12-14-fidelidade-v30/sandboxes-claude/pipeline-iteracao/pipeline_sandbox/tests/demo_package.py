#!/usr/bin/env python3
"""Pacote de demonstração: referência × antes × depois, com um defeito corrigido,
uma regressão nova e uma vista sem equivalente na referência."""
import json, sys
from pathlib import Path
import cv2

ROOT = Path(__file__).resolve().parents[1]; sys.path.insert(0, str(ROOT))
from scene import mannequin as M  # noqa: E402
from compare import package  # noqa: E402

OUT = ROOT / "results" / "demo_pacote"; IMG = OUT / "imgs"; IMG.mkdir(parents=True, exist_ok=True)


def save(name, scene, view, yaw=None):
    y, e = M.VIEWS[view] if yaw is None else (yaw, 5.0)
    rgb, idp, _ = M.render(scene, {"yaw": y, "elev": e})
    p = IMG / f"{name}.png"; cv2.imwrite(str(p), cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR))
    cv2.imwrite(str(IMG / f"{name}.id.png"), idp)
    return {"image": str(p), "id": str(IMG / f"{name}.id.png")}


base = {"pose": M.POSES["apose"]}
c, _ = M.surface_point(base, "braco_d", 0.5, 0)
bump = {"center": c.tolist(), "radius": 6 * M.pixel_size() / 2}
antes = {**base, "defects": [bump]}                                      # defeito de 6 px no braço
depois = {**base, "segment_scale": {"coxa_e": 1.08}}                     # corrige o braço, engrossa a coxa
ref = {v: save(f"ref_{v}", base, v) for v in ("frente", "tres_quartos", "lado")}   # sem 'costas'
var = {"antes": {v: save(f"antes_{v}", antes, v) for v in M.VIEWS},
       "depois": {v: save(f"depois_{v}", depois, v) for v in M.VIEWS}}
man = {"package_id": "demo-0001", "comparator": "compare.comparator_stub:compare", "usar_id": True,
       "vistas": list(M.VIEWS), "referencia": ref, "variantes": var, "top_k": 3}
(OUT / "manifesto.json").write_text(json.dumps(man, indent=1))
rep = package.build(man, OUT)
print(open(OUT / "relatorio.md").read())
