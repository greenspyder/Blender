#!/usr/bin/env python3
"""Fila de render única com prioridade, aging, justiça, dedup e cancelamento.

Sem dependência de outros módulos do sandbox (só stdlib). Formatos em docs/FORMATS.md §2–3.

Transporte = spool em disco (sobrevive a reinício do daemon e da máquina):
  <spool>/requests/<id>.json   pedido (escrito atomicamente pelo cliente)
  <spool>/cancel/<id>          marcador de cancelamento
  <spool>/results/<id>.json    resultado (escrito atomicamente pelo daemon)
  <spool>/cas/<key>.png        render endereçado por conteúdo (+ .id.png, .meta.json)
  <spool>/metrics.jsonl        uma linha por pedido concluído/cancelado
Motor = qualquer processo que fale o protocolo JSON-por-linha (engine_sim.py, godot_bridge.py).

Escalonamento (inspirado no peso "balanced" do Deadline e no aging do Slurm):
  score = prioridade + BONUS_HUMANO·[aguardando humano] + AGING·espera_s − JUSTICA·renders_recentes(frente)
"""
from __future__ import annotations

import argparse, fcntl, hashlib, json, os, subprocess, sys, time
from collections import deque
from pathlib import Path

BONUS_HUMANO = 100.0
AGING_POR_S = 5.0
JUSTICA_POR_RENDER = 15.0
JANELA_JUSTICA_S = 30.0
TIMEOUT_RENDER_S = 120.0


def _atomic_json(path: Path, obj) -> None:
    tmp = path.with_name(f".{path.name}.tmp{os.getpid()}")
    with open(tmp, "w") as f:
        json.dump(obj, f, sort_keys=True); f.flush(); os.fsync(f.fileno())
    os.replace(tmp, path)


def render_key(req: dict, engine_version: str, asset_hash: str) -> str:
    canon = json.dumps({"scene": req["scene"], "camera": req["camera"], "res": req.get("resolution", 256),
                        "engine": engine_version, "assets": asset_hash}, sort_keys=True, separators=(",", ":"))
    return hashlib.sha256(canon.encode()).hexdigest()[:32]


class Engine:
    """Processo do motor reaproveitado entre pedidos (import/cache quente)."""
    def __init__(self, cmd: list[str]):
        self.cmd = cmd; self.p = None; self.info = None; self.renders = 0

    def alive(self):
        return self.p is not None and self.p.poll() is None

    def start(self) -> float:
        t0 = time.time()
        self.p = subprocess.Popen(self.cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, bufsize=1)
        self.info = json.loads(self.p.stdout.readline())
        self.renders = 0
        return time.time() - t0

    def stop(self):
        if self.alive():
            try:
                self.p.stdin.write('{"op":"quit"}\n'); self.p.stdin.flush(); self.p.wait(timeout=10)
            except Exception:
                self.p.kill(); self.p.wait()
        self.p = None

    def render(self, msg: dict) -> dict:
        self.p.stdin.write(json.dumps(msg) + "\n"); self.p.stdin.flush()
        line = self.p.stdout.readline()          # (watchdog simples: ver README, limite conhecido)
        if not line:
            raise RuntimeError("motor morreu")
        self.renders += 1
        return json.loads(line)


def watched_hash(globs: list[str]) -> str:
    h = hashlib.sha256()
    for g in globs:
        for p in sorted(Path("/").glob(g.lstrip("/"))) if g.startswith("/") else sorted(Path().glob(g)):
            h.update(str(p).encode()); h.update(p.read_bytes())
    return h.hexdigest()[:16]


class Daemon:
    def __init__(self, spool: Path, engine_cmd: list[str], watch: list[str], max_renders: int = 500):
        self.spool = Path(spool)
        for sub in ("requests", "cancel", "results", "cas"):
            (self.spool / sub).mkdir(parents=True, exist_ok=True)
        self.engine = Engine(engine_cmd); self.watch = watch; self.max_renders = max_renders
        self.pending: dict[str, dict] = {}; self.seen: set[str] = set()
        self.served = deque()       # (t, frente) para justiça
        self.metrics = open(self.spool / "metrics.jsonl", "a")
        self.assets_at_start = None
        self.stats = {"cold_starts": 0, "cold_start_s": 0.0, "render_s": 0.0, "renders": 0,
                      "cache_hits": 0, "coalesced": 0, "cancelled": 0, "restarts_assets": 0}
        # pedidos já resolvidos antes de um reinício do daemon não voltam à fila
        for r in (self.spool / "results").glob("*.json"):
            self.seen.add(r.stem)

    # ------------------------------------------------ ingestão
    def ingest(self):
        now = time.time()
        for f in (self.spool / "requests").iterdir():
            rid = f.stem
            if rid in self.seen or f.name.startswith("."):
                continue
            self.seen.add(rid)
            req = json.loads(f.read_text())
            req.setdefault("submitted_at", now); req["_ingested"] = now
            self.pending[rid] = req
            sk = req.get("supersede_key")
            if sk:   # no mesmo slot da mesma frente, só o pedido mais novo sobrevive (independe da ordem de leitura)
                same = [r for r in self.pending.values()
                        if r.get("supersede_key") == sk and r["front"] == req["front"]]
                newest = max(same, key=lambda r: (r["submitted_at"], r["id"]))
                for old in same:
                    if old is not newest:
                        self.finish_cancel(old, "obsoleto (substituído por %s)" % newest["id"])
        for c in (self.spool / "cancel").iterdir():
            if c.stem in self.pending:
                self.finish_cancel(self.pending[c.stem], "cancelado pela frente")

    def finish_cancel(self, req, why):
        self.pending.pop(req["id"], None)
        res = {"id": req["id"], "front": req["front"], "ok": False, "cancelled": True, "reason": why,
               "t_submit": req["submitted_at"], "t_done": time.time()}
        _atomic_json(self.spool / "results" / f"{req['id']}.json", res)
        self.metrics.write(json.dumps(res) + "\n"); self.metrics.flush()
        self.stats["cancelled"] += 1

    # ------------------------------------------------ escalonamento
    def score(self, req, now):
        while self.served and now - self.served[0][0] > JANELA_JUSTICA_S:
            self.served.popleft()
        recent = sum(1 for _, fr in self.served if fr == req["front"])
        return (float(req.get("priority", 50)) + (BONUS_HUMANO if req.get("awaiting_human") else 0.0)
                + AGING_POR_S * (now - req["submitted_at"]) - JUSTICA_POR_RENDER * recent)

    def pick(self):
        now = time.time()
        return max(self.pending.values(), key=lambda r: (self.score(r, now), -r["submitted_at"]))

    # ------------------------------------------------ conclusão
    def complete(self, req, key, meta, t_pick, cache_hit, coalesced_with=None, cold=0.0):
        self.pending.pop(req["id"], None)
        now = time.time()
        res = {"id": req["id"], "front": req["front"], "ok": meta.get("ok", True), "key": key,
               "image": str(self.spool / "cas" / f"{key}.png"), "id_image": str(self.spool / "cas" / f"{key}.id.png"),
               "sha256": meta.get("sha256"), "id_sha256": meta.get("id_sha256"),
               "cache_hit": cache_hit, "coalesced_with": coalesced_with,
               "priority": req.get("priority", 50), "awaiting_human": bool(req.get("awaiting_human")),
               "t_submit": req["submitted_at"], "t_pick": t_pick, "t_done": now,
               "queue_s": t_pick - req["submitted_at"], "render_s": 0.0 if (cache_hit or coalesced_with) else meta.get("render_s"),
               "engine_cold_start_paid_s": cold, "engine": self.engine.info and self.engine.info.get("engine_version")}
        _atomic_json(self.spool / "results" / f"{req['id']}.json", res)
        self.metrics.write(json.dumps(res) + "\n"); self.metrics.flush()

    def ensure_engine(self) -> float:
        cur = watched_hash(self.watch) if self.watch else ""
        if self.engine.alive() and (cur != self.assets_at_start or self.engine.renders >= self.max_renders):
            self.stats["restarts_assets"] += cur != self.assets_at_start
            self.engine.stop()                 # assets mudaram: reaproveitar não é seguro
        if not self.engine.alive():
            dt = self.engine.start(); self.assets_at_start = cur
            self.stats["cold_starts"] += 1; self.stats["cold_start_s"] += dt
            return dt
        return 0.0

    def step(self) -> bool:
        self.ingest()
        if not self.pending:
            return False
        cold = self.ensure_engine()
        self.ingest()                           # cancelamentos que chegaram durante a partida a frio
        if not self.pending:
            return False
        ev, ah = self.engine.info["engine_version"], self.engine.info.get("asset_hash", self.assets_at_start)
        # dedup contra o CAS (render já feito com os mesmos hashes de entrada)
        for req in list(self.pending.values()):
            key = render_key(req, ev, ah)
            mp = self.spool / "cas" / f"{key}.meta.json"
            if mp.exists():
                self.stats["cache_hits"] += 1
                self.complete(req, key, json.loads(mp.read_text()), time.time(), True)
        if not self.pending:
            return True
        req = self.pick(); t_pick = time.time()
        key = render_key(req, ev, ah)
        group = [r for r in self.pending.values() if r is not req and render_key(r, ev, ah) == key]
        msg = {"op": "render", "id": req["id"], "scene": req["scene"], "camera": req["camera"],
               "resolution": req.get("resolution", 256), "out": str(self.spool / "cas" / f"{key}.png")}
        try:
            meta = self.engine.render(msg)
        except Exception as e:
            self.engine.stop(); meta = {"ok": False, "error": repr(e)}
        if meta.get("ok"):
            _atomic_json(self.spool / "cas" / f"{key}.meta.json", meta)
        self.stats["renders"] += 1; self.stats["render_s"] += meta.get("render_s") or 0.0
        self.served.append((time.time(), req["front"]))
        self.complete(req, key, meta, t_pick, False, cold=cold)
        for g in group:
            self.stats["coalesced"] += 1
            self.complete(g, key, meta, t_pick, False, coalesced_with=req["id"])
        return True

    def run(self, idle_exit_s: float | None = None):
        lock = open(self.spool / ".daemon.lock", "a+")
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)      # uma única fila por spool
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
            self.engine.stop()
            _atomic_json(self.spool / "daemon_stats.json", self.stats)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--spool", required=True)
    ap.add_argument("--engine", required=True, help="comando do motor, entre aspas")
    ap.add_argument("--watch", action="append", default=[], help="glob dos assets que exigem reimport")
    ap.add_argument("--idle-exit", type=float, default=None)
    a = ap.parse_args()
    Daemon(Path(a.spool), a.engine.split(), a.watch).run(a.idle_exit)


if __name__ == "__main__":
    main()
