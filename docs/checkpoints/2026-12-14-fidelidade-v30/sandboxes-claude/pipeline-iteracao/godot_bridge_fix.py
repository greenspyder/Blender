#!/usr/bin/env python3
"""Ponte stdio <-> TCP para o render_server.gd. NÃO TESTADA (Godot ausente no sandbox).

A fila fala com ela exatamente como fala com engine_sim.py. Ela:
  1. pega o lock do projeto (flock) — o mesmo que a fila e a fila informal respeitam;
  2. sobe o Godot sob display virtual (xvfb-run) com o servidor de render;
  3. resolve a cena em primitivas (scene/mannequin.skeleton) e repassa cada pedido.
Uso: godot_bridge.py --project DIR --godot /caminho/godot --godot-project DIR [--port 47001]
"""
from __future__ import annotations

import argparse, fcntl, json, os, socket, subprocess, sys, time
from pathlib import Path

ROOT = Path("/home/hatch/workspace/claude-sandbox/pipeline-iteracao/pipeline_sandbox")
sys.path.insert(0, str(ROOT))
from scene import mannequin  # noqa: E402


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--project", required=True)
    ap.add_argument("--godot", required=True)
    ap.add_argument("--godot-project", required=True)
    ap.add_argument("--port", type=int, default=47001)
    a = ap.parse_args()
    lockf = open(Path(a.project) / ".engine.lock", "a+")
    fcntl.flock(lockf, fcntl.LOCK_EX)
    proc = subprocess.Popen(["xvfb-run", "-a", a.godot, "--path", a.godot_project,
                             "--rendering-method", "gl_compatibility", "res://render_server.tscn",
                             "--", "--port", str(a.port)],
                            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    sock = None
    for _ in range(600):                       # até 60 s para o motor subir
        try:
            sock = socket.create_connection(("127.0.0.1", a.port), timeout=1); break
        except OSError:
            time.sleep(0.1)
    if sock is None:
        proc.kill(); sys.exit("godot não abriu a porta")
    sock.settimeout(120)
    f = sock.makefile("rw", encoding="utf-8")
    sys.stdout.write(f.readline()); sys.stdout.flush()       # evento ready
    for line in sys.stdin:
        req = json.loads(line)
        if req.get("op") == "render":
            sc = req["scene"]
            prims = [{"pa": list(pa), "pb": list(pb), "r": r}
                     for _, pa, pb, r in mannequin.skeleton(sc.get("pose", {}), sc.get("segment_scale"))]
            prims += [{"pa": d["center"], "pb": d["center"], "r": d["radius"]} for d in sc.get("defects", [])]
            req["prims"] = prims
        f.write(json.dumps(req) + "\n"); f.flush()
        if req.get("op") == "quit":
            break
        sys.stdout.write(f.readline()); sys.stdout.flush()
    proc.wait(timeout=30)


if __name__ == "__main__":
    main()
