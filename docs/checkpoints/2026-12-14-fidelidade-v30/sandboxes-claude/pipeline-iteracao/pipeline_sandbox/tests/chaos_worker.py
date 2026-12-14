#!/usr/bin/env python3
"""Trabalhador do teste de caos: sobe, varre, retoma. Pode ser morto a qualquer instante."""
import json, os, sys, time
T_PROC = time.time()                      # antes de imports pesados
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from checkpoint import ckpt  # noqa: E402

N_FRONTS, N_STEPS = 6, 8
VIEWS = [("frente", 0.0), ("tres_quartos", 45.0), ("lado", 90.0), ("costas", 180.0)]


def specs():
    out = []
    for i in range(N_FRONTS):
        params = {"pose": ["idle", "apose", "crouch", "reach", "tpose", "idle"][i],
                  "thigh_scale": 1.0 + 0.02 * i, "resolution": 256}
        steps = []
        for k, (v, yaw) in enumerate(VIEWS):
            steps.append({"name": f"{k+1}_antes_{v}", "fn": "render", "version": 1,
                          "params": {"yaw": yaw, "variant": "antes"}, "inputs": [],
                          "outputs": [f"out/antes_{v}.png"]})
        for k, (v, yaw) in enumerate(VIEWS[:3]):
            steps.append({"name": f"{k+5}_depois_{v}", "fn": "render", "version": 1,
                          "params": {"yaw": yaw, "variant": "depois"}, "inputs": [],
                          "outputs": [f"out/depois_{v}.png"]})
        ins = [o for s in steps for o in s["outputs"]]
        steps.append({"name": "8_mosaico", "fn": "mosaic", "version": 1, "params": {},
                      "inputs": ins, "outputs": ["out/mosaico.png", "out/resumo.json"]})
        assert len(steps) == N_STEPS
        out.append((f"frente_{i:02d}", params, steps))
    return out


def registry():
    import cv2, numpy as np
    from scene import mannequin

    def render(ctx):
        p, sp = ctx.params, ctx.step["params"]
        scale = {"coxa_e": p["thigh_scale"]} if sp["variant"] == "depois" else {}
        rgb, _, _ = mannequin.render({"pose": mannequin.POSES[p["pose"]], "segment_scale": scale},
                                     {"yaw": sp["yaw"], "elev": 5.0}, p["resolution"])
        ok, buf = cv2.imencode(".png", cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR))
        ctx.write(ctx.step["outputs"][0], buf.tobytes())

    def mosaic(ctx):
        imgs = [cv2.imread(str(ctx.path(r))) for r in ctx.step["inputs"]]
        imgs.append(np.zeros_like(imgs[0]))
        grid = np.vstack([np.hstack(imgs[:4]), np.hstack(imgs[4:8])])
        ok, buf = cv2.imencode(".png", grid)
        ctx.write("out/mosaico.png", buf.tobytes())
        stats = {r: float(cv2.imread(str(ctx.path(r))).mean()) for r in ctx.step["inputs"]}
        ctx.write("out/resumo.json", json.dumps(stats, sort_keys=True).encode())

    return {"render": render, "mosaic": mosaic}


def main():
    root = Path(sys.argv[1]); events = ckpt.Events(Path(sys.argv[2]) if len(sys.argv) > 2 else None)
    events.emit(ev="proc_start", t=T_PROC)
    for fid, params, steps in specs():
        ckpt.create_front(root, fid, params, steps)
    reg = registry()
    events.emit(ev="imports_done")
    res = ckpt.resume_all(root, reg, events)
    events.emit(ev="worker_exit", result=res)


if __name__ == "__main__":
    main()
