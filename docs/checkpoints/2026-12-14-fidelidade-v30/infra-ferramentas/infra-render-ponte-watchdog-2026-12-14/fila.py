#!/usr/bin/env python3
"""Fila de render: dedup + prioridade humana preservados, motor via watchdog.

Base: renderq/queue.py do pipeline_sandbox (verificado: dedup coalesceu 16,
aguardando-humano atendido primeiro). Mudanças desta frente, declaradas:
  - Executor é um callable req->meta (na prática Watchdog.execute sobre a ponte
    corrigida): timeout/kill/retry acontecem dentro dele; a fila não bloqueia
    para sempre num motor travado.
  - Chave de dedup inclui sha256 do GLB/cena real (cacheado por mtime+tamanho),
    pose, câmera, resolução e lista de hide — render idêntico de verdade,
    não só mesma descrição. Sem isso, trocar o GLB reusaria PNG velho.
  - Coalescência/cache só em sucesso; falha entrega erro a todos do grupo
    (o original completava o grupo mesmo com meta ok=False).
  - Sem `watch`/restart por assets: o hash na chave já invalida o cache, e o
    servidor recarrega GLB por (caminho,mtime,tamanho). Menos reinício a frio.

Escalonamento (inalterado): score = prioridade + 100·[aguardando humano]
  + 5·espera_s − 15·renders_recentes_da_frente (janela 30 s).
Transporte: spool em disco (sobrevive a reinício), escrita atômica.
"""
from __future__ import annotations

import fcntl, hashlib, json, os, time, uuid
from collections import deque
from pathlib import Path

BONUS_HUMANO = 100.0
AGING_POR_S = 5.0
JUSTICA_POR_RENDER = 15.0
JANELA_JUSTICA_S = 30.0
HIDE_PERMITIDO = ("dress_001", "panties_001")   # normativo; body_010 NUNCA


def _atomic_json(path: Path, obj) -> None:
    tmp = path.with_name(f".{path.name}.tmp{os.getpid()}")
    with open(tmp, "w") as f:
        json.dump(obj, f, sort_keys=True); f.flush(); os.fsync(f.fileno())
    os.replace(tmp, path)


_asset_cache: dict[tuple, str] = {}


def asset_sha256(path: str | None) -> str | None:
    if not path:
        return None
    p = Path(path)
    try:
        st = p.stat()
    except FileNotFoundError:
        return "AUSENTE:" + path
    key = (str(p.resolve()), st.st_mtime_ns, st.st_size)
    if key not in _asset_cache:
        h = hashlib.sha256()
        with open(p, "rb") as f:
            for chunk in iter(lambda: f.read(1 << 20), b""):
                h.update(chunk)
        _asset_cache[key] = h.hexdigest()
    return _asset_cache[key]


def validar_hide(scene: dict) -> list[str]:
    hide = scene.get("hide_prefixes", list(HIDE_PERMITIDO))
    for h in hide:
        if not any(h.startswith(ok) for ok in HIDE_PERMITIDO):
            raise ValueError(f"hide proibido: {h!r} (permitido só {HIDE_PERMITIDO}; "
                             "body_010 nunca)")
    return hide


def render_key(req: dict, engine_version: str) -> str:
    scene = req["scene"]
    canon = json.dumps({
        "scene": scene, "camera": req["camera"],
        "res": req.get("resolution", 256), "engine": engine_version,
        "glb_sha256": asset_sha256(scene.get("glb_path")),
        "hide": validar_hide(scene),
    }, sort_keys=True, separators=(",", ":"))
    return hashlib.sha256(canon.encode()).hexdigest()[:32]


# ------------------------------------------------------------------ cliente
def submit(spool, front: str, scene: dict, camera: dict, resolution=256,
           priority: int = 50, awaiting_human: bool = False,
           supersede_key: str | None = None, req_id: str | None = None) -> str:
    validar_hide(scene)
    spool = Path(spool); (spool / "requests").mkdir(parents=True, exist_ok=True)
    rid = req_id or f"{front}-{uuid.uuid4().hex[:10]}"
    req = {"id": rid, "front": front, "scene": scene, "camera": camera,
           "resolution": resolution, "priority": priority,
           "awaiting_human": awaiting_human, "supersede_key": supersede_key,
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


# ------------------------------------------------------------------ daemon
class Daemon:
    def __init__(self, spool: Path, executor, engine_version: str = "desconhecida"):
        """executor: callable(msg_dict) -> meta_dict (ex.: Watchdog.execute)."""
        self.spool = Path(spool)
        for sub in ("requests", "cancel", "results", "cas"):
            (self.spool / sub).mkdir(parents=True, exist_ok=True)
        self.executor = executor
        self.engine_version = engine_version
        self.pending: dict[str, dict] = {}
        self.seen: set[str] = {r.stem for r in (self.spool / "results").glob("*.json")}
        self.served = deque()
        self.metrics = open(self.spool / "metrics.jsonl", "a")
        self.stats = {"renders": 0, "cache_hits": 0, "coalesced": 0,
                      "cancelled": 0, "errors": 0}

    def ingest(self):
        now = time.time()
        for f in sorted((self.spool / "requests").iterdir()):
            if f.stem in self.seen or f.name.startswith("."):
                continue
            self.seen.add(f.stem)
            req = json.loads(f.read_text())
            req.setdefault("submitted_at", now)
            self.pending[req["id"]] = req
            sk = req.get("supersede_key")
            if sk:
                same = [r for r in self.pending.values()
                        if r.get("supersede_key") == sk and r["front"] == req["front"]]
                newest = max(same, key=lambda r: (r["submitted_at"], r["id"]))
                for old in same:
                    if old is not newest:
                        self._finish(old, {"ok": False, "cancelled": True,
                                           "reason": f"obsoleto (substituído por {newest['id']})"})
        for c in (self.spool / "cancel").iterdir():
            if c.stem in self.pending:
                self._finish(self.pending[c.stem],
                             {"ok": False, "cancelled": True, "reason": "cancelado pela frente"})

    def score(self, req, now):
        while self.served and now - self.served[0][0] > JANELA_JUSTICA_S:
            self.served.popleft()
        recent = sum(1 for _, fr in self.served if fr == req["front"])
        return (float(req.get("priority", 50))
                + (BONUS_HUMANO if req.get("awaiting_human") else 0.0)
                + AGING_POR_S * (now - req["submitted_at"])
                - JUSTICA_POR_RENDER * recent)

    def pick(self):
        now = time.time()
        return max(self.pending.values(),
                   key=lambda r: (self.score(r, now), -r["submitted_at"]))

    def _finish(self, req, res: dict):
        self.pending.pop(req["id"], None)
        res = {"id": req["id"], "front": req["front"],
               "priority": req.get("priority", 50),
               "awaiting_human": bool(req.get("awaiting_human")),
               "t_submit": req["submitted_at"], "t_done": time.time(), **res}
        res["queue_s"] = res["t_done"] - req["submitted_at"]
        _atomic_json(self.spool / "results" / f"{req['id']}.json", res)
        self.metrics.write(json.dumps(res) + "\n"); self.metrics.flush()
        if res.get("cancelled"):
            self.stats["cancelled"] += 1
        return res

    def step(self) -> bool:
        self.ingest()
        if not self.pending:
            return False
        # dedup contra o CAS
        for req in list(self.pending.values()):
            key = render_key(req, self.engine_version)
            mp = self.spool / "cas" / f"{key}.meta.json"
            if mp.exists() and (self.spool / "cas" / f"{key}.png").exists():
                self.stats["cache_hits"] += 1
                meta = json.loads(mp.read_text())
                self._finish(req, {"ok": True, "key": key, "cache_hit": True,
                                   "image": str(self.spool / "cas" / f"{key}.png"),
                                   "sha256": meta.get("sha256"), "render_s": 0.0})
        if not self.pending:
            return True
        req = self.pick()
        key = render_key(req, self.engine_version)
        group = [r for r in self.pending.values()
                 if r is not req and render_key(r, self.engine_version) == key]
        msg = {"op": "render", "id": req["id"], "scene": req["scene"],
               "camera": req["camera"], "resolution": req.get("resolution", 256),
               "out": str(self.spool / "cas" / f"{key}.png")}
        try:
            meta = self.executor(msg)
            if not meta.get("ok"):
                raise RuntimeError(meta.get("error", "motor devolveu ok=false"))
        except Exception as e:
            self.stats["errors"] += 1
            for r in [req, *group]:
                self._finish(r, {"ok": False, "key": key, "error": repr(e)})
            return True
        _atomic_json(self.spool / "cas" / f"{key}.meta.json", meta)
        self.stats["renders"] += 1
        self.served.append((time.time(), req["front"]))
        base = {"ok": True, "key": key, "cache_hit": False,
                "image": str(self.spool / "cas" / f"{key}.png"),
                "sha256": meta.get("sha256"), "render_s": meta.get("render_s"),
                "attempts": meta.get("attempts"), "hidden_nodes": meta.get("hidden_nodes")}
        self._finish(req, dict(base))
        for g in group:
            self.stats["coalesced"] += 1
            self._finish(g, {**base, "coalesced_with": req["id"]})
        return True

    def run(self, idle_exit_s: float | None = None):
        lock = open(self.spool / ".daemon.lock", "a+")
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)   # uma fila por spool
        last = time.time()
        try:
            while True:
                if self.step():
                    last = time.time(); continue
                if (self.spool / "STOP").exists():
                    break
                if idle_exit_s is not None and time.time() - last > idle_exit_s:
                    break
                time.sleep(0.01)
        finally:
            _atomic_json(self.spool / "daemon_stats.json", self.stats)
