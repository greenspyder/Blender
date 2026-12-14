"""Cliente da fila: submeter, cancelar, esperar. Só stdlib; fala o spool em disco."""
from __future__ import annotations

import json, os, time, uuid
from pathlib import Path


def submit(spool, front: str, scene: dict, camera: dict, resolution: int = 256, priority: int = 50,
           awaiting_human: bool = False, supersede_key: str | None = None, req_id: str | None = None) -> str:
    spool = Path(spool); (spool / "requests").mkdir(parents=True, exist_ok=True)
    rid = req_id or f"{front}-{uuid.uuid4().hex[:10]}"
    req = {"id": rid, "front": front, "scene": scene, "camera": camera, "resolution": resolution,
           "priority": priority, "awaiting_human": awaiting_human, "supersede_key": supersede_key,
           "submitted_at": time.time()}
    p = spool / "requests" / f"{rid}.json"
    tmp = p.with_name(f".{p.name}.tmp{os.getpid()}")
    tmp.write_text(json.dumps(req)); os.replace(tmp, p)
    return rid


def cancel(spool, rid: str) -> None:
    (Path(spool) / "cancel").mkdir(parents=True, exist_ok=True)
    (Path(spool) / "cancel" / rid).touch()


def result(spool, rid: str) -> dict | None:
    p = Path(spool) / "results" / f"{rid}.json"
    return json.loads(p.read_text()) if p.exists() else None


def wait(spool, rid: str, timeout: float = 600, poll: float = 0.02) -> dict:
    t0 = time.time()
    while time.time() - t0 < timeout:
        r = result(spool, rid)
        if r is not None:
            return r
        time.sleep(poll)
    raise TimeoutError(rid)
