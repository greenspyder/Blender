#!/usr/bin/env python3
"""Motor falso p/ testes sem Godot: mesmo protocolo TCP/JSON da ponte.

Imita as armadilhas reais: banner poluindo stdout (a ponte desvia p/ log),
resposta lenta >1s (o bug do timeout de conexão), travamento sem morrer
(modo do --headless) só na primeira instância (arquivo de estado).
Uso: fake_engine.py --port N --marker M --state ARQ [--slow S] [--hang-first]
"""
import argparse, hashlib, json, socket, sys, time
from pathlib import Path

ap = argparse.ArgumentParser()
ap.add_argument("--port", type=int, required=True)
ap.add_argument("--marker", default="")
ap.add_argument("--state", default="")
ap.add_argument("--slow", type=float, default=0.0)
ap.add_argument("--hang-first", action="store_true")
a = ap.parse_args()

print("Godot Engine v4.7.2.stable - banner que poluiria o JSON", flush=True)
print("OpenGL API ... llvmpipe", flush=True)

srv = socket.socket(); srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("127.0.0.1", a.port)); srv.listen(1)
conn, _ = srv.accept()
f = conn.makefile("rw", encoding="utf-8", newline="\n")
f.write(json.dumps({"event": "ready", "engine_version": "fake-1", "pid": 0}) + "\n"); f.flush()

for line in f:
    req = json.loads(line)
    if req.get("op") == "quit":
        break
    if req.get("op") == "ping":
        f.write(json.dumps({"id": req.get("id"), "ok": True, "pong": True}) + "\n"); f.flush()
        continue
    if a.hang_first and a.state and not Path(a.state).exists():
        Path(a.state).write_text("ja-travou")
        time.sleep(3600)            # travado sem morrer: só o watchdog resolve
    if a.slow:
        time.sleep(a.slow)
    out = Path(req["out"]); out.parent.mkdir(parents=True, exist_ok=True)
    data = b"\x89PNG-fake-" + json.dumps(req.get("scene"), sort_keys=True).encode()
    tmp = out.with_suffix(".tmp"); tmp.write_bytes(data); tmp.replace(out)
    f.write(json.dumps({"id": req.get("id"), "ok": True,
                        "sha256": hashlib.sha256(data).hexdigest(),
                        "render_s": a.slow}) + "\n"); f.flush()
sys.exit(0)
