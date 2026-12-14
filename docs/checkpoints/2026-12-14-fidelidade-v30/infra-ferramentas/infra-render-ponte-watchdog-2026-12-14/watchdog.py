#!/usr/bin/env python3
"""Watchdog do motor de render: timeout -> kill do PRÓPRIO grupo -> restart -> retry.

Fecha o buraco declarado na verificação: motor travado sem morrer (ex.: o modo
--headless, que escuta e nunca responde) bloqueava a fila para sempre.

Regras:
  - Só sinaliza o processo que a ponte subiu, com identidade conferida em /proc
    (pid + start_ticks + marker + pgid). Processo alheio nunca é tocado.
  - Retry do MESMO pedido (mesmo id; servidor escreve PNG via tmp+rename, então
    reexecutar é idempotente) até max_retries, com backoff.
  - Heartbeat (ping) antes do render se o motor ficou ocioso: travamento entre
    pedidos é detectado antes de custar um timeout de render inteiro.
  - Circuit breaker: N falhas consecutivas de partida/render => para de tentar
    e devolve erro estruturado, em vez de martelar a máquina.
  - Todo evento fica em self.events (dicts JSON) para métricas/relatório.
"""
from __future__ import annotations

import time

from ponte import MotorMorreu, PonteError, RenderTimeout


class WatchdogError(RuntimeError):
    def __init__(self, msg, events):
        super().__init__(msg)
        self.events = events


class Watchdog:
    def __init__(self, bridge_factory, *, render_timeout_s: float = 120.0,
                 ready_timeout_s: float = 180.0, max_retries: int = 2,
                 backoff_s: float = 1.0, heartbeat_idle_s: float = 30.0,
                 ping_timeout_s: float = 5.0, circuit_failures: int = 4):
        self.factory = bridge_factory          # () -> PonteProcesso novo
        self.render_timeout_s = render_timeout_s
        self.ready_timeout_s = ready_timeout_s
        self.max_retries = max_retries
        self.backoff_s = backoff_s
        self.heartbeat_idle_s = heartbeat_idle_s
        self.ping_timeout_s = ping_timeout_s
        self.circuit_failures = circuit_failures
        self.bridge = None
        self.events: list[dict] = []
        self.consecutive_failures = 0
        self.last_ok_at: float | None = None
        self.stats = {"starts": 0, "renders_ok": 0, "timeouts": 0, "kills": 0,
                      "retries": 0, "ping_failures": 0}

    def _ev(self, **kw):
        kw.setdefault("t", round(time.time(), 3))
        self.events.append(kw)

    def _ensure(self):
        if self.bridge is not None and self.bridge.alive():
            if (self.last_ok_at is not None
                    and time.time() - self.last_ok_at > self.heartbeat_idle_s):
                try:
                    self.bridge.ping(self.ping_timeout_s)
                    self.last_ok_at = time.time()
                    self._ev(ev="ping_ok")
                    return
                except Exception as e:
                    self.stats["ping_failures"] += 1
                    self._ev(ev="ping_falhou", erro=repr(e))
                    self._kill("ping")
            else:
                return
        self.bridge = self.factory()
        info = self.bridge.start()
        self.stats["starts"] += 1
        self.last_ok_at = time.time()
        self._ev(ev="start", pid=self.bridge.proc.pid, start_s=info.get("_start_s"),
                 engine=info.get("engine_version"))

    def _kill(self, motivo: str):
        if self.bridge is None:
            return
        try:
            res = self.bridge.terminate_own()
            self.stats["kills"] += 1
            self._ev(ev="kill_proprio", motivo=motivo, **res)
        except Exception as e:
            # identidade não conferiu: NÃO insistir, NÃO matar por nome/pkill.
            self._ev(ev="kill_recusado", motivo=motivo, erro=repr(e))
        self.bridge = None

    def execute(self, req: dict) -> dict:
        """Executa um pedido com timeout/kill/restart/retry. Levanta WatchdogError."""
        if self.consecutive_failures >= self.circuit_failures:
            raise WatchdogError(
                f"circuit breaker aberto ({self.consecutive_failures} falhas seguidas)",
                self.events)
        last_err = None
        for attempt in range(self.max_retries + 1):
            try:
                self._ensure()
                t0 = time.time()
                resp = self.bridge.request({**req, "_attempt": attempt},
                                           timeout_s=self.render_timeout_s)
                resp.setdefault("wall_s", round(time.time() - t0, 3))
                resp["attempts"] = attempt + 1
                self.last_ok_at = time.time()
                self.consecutive_failures = 0
                self.stats["renders_ok"] += 1
                self._ev(ev="render_ok", id=req.get("id"), attempt=attempt,
                         wall_s=resp["wall_s"])
                return resp
            except (RenderTimeout, MotorMorreu, PonteError, OSError) as e:
                last_err = e
                self.consecutive_failures += 1
                if isinstance(e, RenderTimeout):
                    self.stats["timeouts"] += 1
                self._ev(ev="falha", id=req.get("id"), attempt=attempt, erro=repr(e))
                self._kill(type(e).__name__)
                if attempt < self.max_retries:
                    self.stats["retries"] += 1
                    time.sleep(self.backoff_s * (attempt + 1))
        raise WatchdogError(f"pedido {req.get('id')} falhou após "
                            f"{self.max_retries + 1} tentativas: {last_err!r}", self.events)

    def shutdown(self):
        if self.bridge is not None:
            try:
                res = self.bridge.quit()
                self._ev(ev="shutdown", **res)
            except Exception as e:
                self._ev(ev="shutdown_erro", erro=repr(e))
                self._kill("shutdown")
            self.bridge = None
