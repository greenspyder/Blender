#!/usr/bin/env python3
"""Motor sintético: processo de longa duração que fala o PROTOCOLO DO MOTOR
(JSON por linha em stdin/stdout — ver docs/FORMATS.md §3). É o substituto
executável do Godot neste sandbox; engine/godot/render_server.gd fala o mesmo protocolo.

Comportamento que imita o motor real:
  * segura o lock exclusivo do projeto (flock) durante toda a vida do processo;
  * custo de partida a frio SIMULADO (--cold-start s) = abrir projeto + checar import/cache;
  * render real em CPU (scene/mannequin.py), determinístico.
Registra cada posse do lock em <project>/lock_log.jsonl (para provar serialização).
"""
from __future__ import annotations

import argparse, fcntl, hashlib, json, os, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
import cv2  # noqa: E402
from scene import mannequin  # noqa: E402

ENGINE_VERSION = "sim-1.0"


def asset_hash() -> str:
    """Hash dos 'assets importáveis' do projeto (aqui: o código da cena)."""
    return hashlib.sha256((ROOT / "scene" / "mannequin.py").read_bytes()).hexdigest()[:16]


def write_png_atomic(path: Path, img) -> str:
    path.parent.mkdir(parents=True, exist_ok=True)
    ok, buf = cv2.imencode(".png", img)
    data = buf.tobytes()
    tmp = path.with_name(f".{path.name}.tmp{os.getpid()}")
    with open(tmp, "wb") as f:
        f.write(data); f.flush(); os.fsync(f.fileno())
    os.replace(tmp, path)
    return hashlib.sha256(data).hexdigest()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--project", required=True)
    ap.add_argument("--cold-start", type=float, default=1.5)
    a = ap.parse_args()
    proj = Path(a.project); proj.mkdir(parents=True, exist_ok=True)
    lockf = open(proj / ".engine.lock", "a+")
    t_wait = time.time()
    fcntl.flock(lockf, fcntl.LOCK_EX)           # bloqueia até o projeto ficar livre
    t_acq = time.time()
    time.sleep(a.cold_start)                     # SIMULADO: import/cache do projeto
    ahash = asset_hash()
    out = sys.stdout
    out.write(json.dumps({"event": "ready", "engine_version": ENGINE_VERSION, "asset_hash": ahash,
                          "pid": os.getpid(), "lock_wait_s": t_acq - t_wait,
                          "cold_start_s": time.time() - t_acq}) + "\n"); out.flush()
    n = 0
    try:
        for line in sys.stdin:
            line = line.strip()
            if not line:
                continue
            req = json.loads(line)
            if req.get("op") == "quit":
                break
            if req.get("op") != "render":
                out.write(json.dumps({"id": req.get("id"), "ok": False, "error": "op desconhecida"}) + "\n"); out.flush()
                continue
            t0 = time.time()
            try:
                rgb, idp, names = mannequin.render(req["scene"], req["camera"], int(req.get("resolution", 256)))
                outp = Path(req["out"])
                h = write_png_atomic(outp, cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR))
                hid = write_png_atomic(outp.with_name(outp.stem + ".id.png"), idp)
                n += 1
                out.write(json.dumps({"id": req.get("id"), "ok": True, "sha256": h, "id_sha256": hid,
                                      "id_names": names, "render_s": time.time() - t0}) + "\n")
            except Exception as e:  # erro de render não derruba o motor
                out.write(json.dumps({"id": req.get("id"), "ok": False, "error": repr(e)}) + "\n")
            out.flush()
    finally:
        t_rel = time.time()
        with open(proj / "lock_log.jsonl", "a") as lg:
            lg.write(json.dumps({"pid": os.getpid(), "t_acquire": t_acq, "t_release": t_rel, "renders": n}) + "\n")
        fcntl.flock(lockf, fcntl.LOCK_UN)


if __name__ == "__main__":
    main()
