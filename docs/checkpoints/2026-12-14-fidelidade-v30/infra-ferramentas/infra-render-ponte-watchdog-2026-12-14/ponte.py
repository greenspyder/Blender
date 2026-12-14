#!/usr/bin/env python3
"""Ponte corrigida e adotável: processo de render (Godot sob Xvfb) <-> JSON por linha via TCP.

Correções herdadas da verificação de 2026-12-14 (RELATORIO_VERIFICACAO.md,
godot_bridge_fix.py sha256 2905994e...), generalizadas:
  1. stdout/stderr do motor NUNCA herdados (poluíam o protocolo JSON com o banner):
     vão para arquivo de log (ou DEVNULL se log_path=None) — superconjunto do DEVNULL.
  2. Timeout do socket de conexão (1 s) NÃO persiste na leitura: após conectar,
     sock.settimeout(io_timeout) (padrão 120 s). Leitura lenta não morre mais.
  3. `--headless` proibido aqui: render Dummy nunca responde frame_post_draw.
     Godot sempre sob xvfb-run -a.
  4. Um Godot por projeto: flock por hash do caminho do projeto (em lock_dir,
     nunca dentro do projeto — não suja proj-hibana) + varredura /proc recusando
     subir se já houver Godot estrangeiro no mesmo --path. Nunca mata o estrangeiro.
  5. Identidade própria verificável antes de qualquer sinal: (pid, pgid, start_ticks
     de /proc/<pid>/stat, marker único na cmdline). Kill só no próprio grupo de
     processo (start_new_session=True) e só se a identidade conferir — sem pkill amplo.

Protocolo (uma linha JSON por mensagem, TCP 127.0.0.1):
  motor -> {"event":"ready","engine_version":...,"pid":...}
  ponte -> {"op":"ping","id":...}            motor -> {"id":...,"ok":true,"pong":true}
  ponte -> {"op":"render","id":...,...}      motor -> {"id":...,"ok":true,"sha256":...,"render_s":...}
  ponte -> {"op":"quit"}                     motor encerra
"""
from __future__ import annotations

import fcntl, hashlib, json, os, signal, socket, subprocess, time, uuid
from pathlib import Path


class PonteError(RuntimeError):
    pass


class RenderTimeout(PonteError):
    pass


class MotorMorreu(PonteError):
    pass


class GodotEstrangeiro(PonteError):
    """Já há Godot de outra frente no projeto. Recusar subir; nunca matar."""


class IdentidadeNaoConfere(PonteError):
    """PID não é (mais) o processo que subimos. Recusar sinalizar."""


# ------------------------------------------------------------------ /proc
def proc_identity(pid: int) -> dict | None:
    """(pgid, start_ticks, cmdline) de /proc; None se o processo não existe."""
    try:
        stat = Path(f"/proc/{pid}/stat").read_text()
        cmd = Path(f"/proc/{pid}/cmdline").read_bytes().replace(b"\0", b" ").decode(errors="replace").strip()
    except (FileNotFoundError, ProcessLookupError, PermissionError):
        return None
    rest = stat[stat.rfind(")") + 2:].split()   # campos a partir do 3 (state)
    return {"pid": pid, "state": rest[0], "pgid": int(rest[2]),
            "start_ticks": int(rest[19]), "cmdline": cmd}


def scan_godot() -> list[dict]:
    """Todos os processos Godot vivos via /proc (exe + cmdline + cwd). Só leitura."""
    out = []
    for d in Path("/proc").iterdir():
        if not d.name.isdigit():
            continue
        try:
            exe = os.readlink(d / "exe")
        except OSError:
            continue
        if "Godot" not in Path(exe).name:
            continue
        ident = proc_identity(int(d.name))
        if ident is None or ident["state"] == "Z":
            continue
        try:
            cwd = os.readlink(d / "cwd")
        except OSError:
            cwd = "?"
        ident.update(exe=exe, cwd=cwd)
        out.append(ident)
    return sorted(out, key=lambda x: x["pid"])


def _project_of(ident: dict) -> str | None:
    """Resolve o --path da cmdline contra o cwd do processo."""
    parts = ident["cmdline"].split()
    for i, p in enumerate(parts):
        if p == "--path" and i + 1 < len(parts):
            q = Path(parts[i + 1])
            if not q.is_absolute():
                q = Path(ident["cwd"]) / q
            return str(q.resolve())
    return None


def godot_no_projeto(project: Path, exclude_pids: set[int] = frozenset()) -> list[dict]:
    alvo = str(Path(project).resolve())
    return [g for g in scan_godot()
            if g["pid"] not in exclude_pids and _project_of(g) == alvo]


def kill_own_group(identity: dict, grace_s: float = 5.0) -> dict:
    """SIGTERM->SIGKILL somente no grupo do processo cuja identidade confere.

    identity = {pid, pgid, start_ticks, marker}. Qualquer divergência
    (pid reciclado, marker ausente, pgid != pid) => IdentidadeNaoConfere
    e NENHUM sinal é enviado. É a trava anti-matar-processo-alheio.
    """
    pid = identity["pid"]
    atual = proc_identity(pid)
    if atual is None or atual["state"] == "Z":   # zumbi = morto, /proc ainda existe
        return {"pid": pid, "ja_morto": True}
    if (atual["start_ticks"] != identity["start_ticks"]
            or identity["marker"] not in atual["cmdline"]
            or atual["pgid"] != pid or identity["pgid"] != pid):
        raise IdentidadeNaoConfere(
            f"pid {pid}: identidade não confere (start {atual['start_ticks']} vs "
            f"{identity['start_ticks']}, pgid {atual['pgid']}, marker presente="
            f"{identity['marker'] in atual['cmdline']}); nenhum sinal enviado")
    os.killpg(pid, signal.SIGTERM)
    t0 = time.time()
    while time.time() - t0 < grace_s:
        a = proc_identity(pid)
        if a is None or a["state"] == "Z":
            return {"pid": pid, "sinal": "SIGTERM", "espera_s": round(time.time() - t0, 3)}
        time.sleep(0.05)
    # reconfere antes do SIGKILL: o líder pode ter morrido e o pgid reciclado é
    # improvável em segundos, mas a trava é barata.
    atual = proc_identity(pid)
    if atual is not None and atual["state"] != "Z" and atual["start_ticks"] == identity["start_ticks"]:
        os.killpg(pid, signal.SIGKILL)
    t0 = time.time()
    while time.time() - t0 < 5.0:
        a = proc_identity(pid)
        if a is None or a["state"] == "Z":
            break
        time.sleep(0.05)
    a = proc_identity(pid)
    return {"pid": pid, "sinal": "SIGKILL", "morto": a is None or a["state"] == "Z"}


def _free_port() -> int:
    s = socket.socket(); s.bind(("127.0.0.1", 0))
    p = s.getsockname()[1]; s.close(); return p


# ------------------------------------------------------------------ ponte genérica
class PonteProcesso:
    """Sobe um processo servidor (cmd_builder(port, marker)->argv), fala JSON/TCP.

    Subclasses/motores falsos reusam tudo: só muda o argv. O watchdog opera
    sobre esta interface (start/request/terminate_own/identity)."""

    def __init__(self, cmd_builder, *, log_path: Path | None = None,
                 ready_timeout_s: float = 180.0, io_timeout_s: float = 120.0,
                 lock_key: str | None = None, lock_dir: Path | None = None,
                 pre_start_check=None):
        self.cmd_builder = cmd_builder
        self.log_path = Path(log_path) if log_path else None
        self.ready_timeout_s = ready_timeout_s
        self.io_timeout_s = io_timeout_s
        self.lock_key = lock_key
        self.lock_dir = Path(lock_dir) if lock_dir else None
        self.pre_start_check = pre_start_check  # callable() -> None ou levanta
        self.proc: subprocess.Popen | None = None
        self.sock: socket.socket | None = None
        self.file = None
        self.identity: dict | None = None
        self.info: dict | None = None
        self.marker: str | None = None
        self.port: int | None = None
        self._lockf = None
        self._logf = None
        self.start_s: float | None = None

    def alive(self) -> bool:
        return self.proc is not None and self.proc.poll() is None

    def _acquire_lock(self):
        if not (self.lock_key and self.lock_dir):
            return
        self.lock_dir.mkdir(parents=True, exist_ok=True)
        name = hashlib.sha256(self.lock_key.encode()).hexdigest()[:16] + ".lock"
        self._lockf = open(self.lock_dir / name, "a+")
        try:
            fcntl.flock(self._lockf, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            raise PonteError(f"lock do projeto ocupado ({self.lock_key}): outra ponte ativa")

    def start(self) -> dict:
        if self.alive():
            return self.info
        if self.pre_start_check:
            self.pre_start_check()
        self._acquire_lock()
        self.marker = "ponte-" + uuid.uuid4().hex[:16]
        self.port = _free_port()
        argv = self.cmd_builder(self.port, self.marker)
        if self.log_path:
            self.log_path.parent.mkdir(parents=True, exist_ok=True)
            self._logf = open(self.log_path, "ab")
            out = err = self._logf
        else:
            out = err = subprocess.DEVNULL     # correção 1: nunca herdar
        t0 = time.time()
        self.proc = subprocess.Popen(argv, stdout=out, stderr=err,
                                     stdin=subprocess.DEVNULL, start_new_session=True)
        ident = proc_identity(self.proc.pid)
        self.identity = {"pid": self.proc.pid, "pgid": self.proc.pid,
                         "start_ticks": ident["start_ticks"] if ident else -1,
                         "marker": self.marker}
        deadline = t0 + self.ready_timeout_s
        sock = None
        while time.time() < deadline:
            if self.proc.poll() is not None:
                raise MotorMorreu(f"motor saiu rc={self.proc.returncode} antes do ready; "
                                  f"log={self.log_path}")
            try:
                sock = socket.create_connection(("127.0.0.1", self.port), timeout=1)
                break
            except OSError:
                time.sleep(0.1)
        if sock is None:
            self.terminate_own()
            raise RenderTimeout(f"motor não abriu a porta em {self.ready_timeout_s}s")
        sock.settimeout(self.io_timeout_s)     # correção 2: 1s não persiste
        self.sock = sock
        self.file = sock.makefile("rw", encoding="utf-8", newline="\n")
        try:
            line = self.file.readline()
        except (socket.timeout, TimeoutError) as e:
            self.terminate_own()
            raise RenderTimeout(f"ready não chegou em {self.io_timeout_s}s") from e
        if not line:
            self.terminate_own()
            raise MotorMorreu("motor fechou a conexão antes do ready")
        self.info = json.loads(line)
        self.start_s = time.time() - t0
        self.info["_start_s"] = round(self.start_s, 3)
        self.info["_pid_ponte"] = self.proc.pid
        return self.info

    def request(self, req: dict, timeout_s: float | None = None) -> dict:
        if not self.alive() or self.file is None:
            raise MotorMorreu("ponte sem motor vivo")
        self.sock.settimeout(timeout_s if timeout_s is not None else self.io_timeout_s)
        try:
            self.file.write(json.dumps(req) + "\n"); self.file.flush()
            if req.get("op") == "quit":
                return {"ok": True, "quit": True}
            line = self.file.readline()
        except (socket.timeout, TimeoutError) as e:
            raise RenderTimeout(f"sem resposta em {timeout_s or self.io_timeout_s}s "
                                f"(op={req.get('op')} id={req.get('id')})") from e
        except (BrokenPipeError, ConnectionResetError) as e:
            raise MotorMorreu(f"conexão caiu: {e}") from e
        if not line:
            raise MotorMorreu("motor fechou a conexão sem responder")
        resp = json.loads(line)
        if req.get("id") is not None and resp.get("id") not in (None, req["id"]):
            raise PonteError(f"resposta dessincronizada: esperado id={req['id']}, veio {resp.get('id')}")
        return resp

    def ping(self, timeout_s: float = 5.0) -> dict:
        return self.request({"op": "ping", "id": "ping-" + uuid.uuid4().hex[:8]}, timeout_s)

    def terminate_own(self, grace_s: float = 5.0) -> dict:
        """Mata só o próprio grupo (identidade conferida). Idempotente."""
        res = {"pid": self.proc.pid if self.proc else None, "ja_morto": True}
        if self.identity and self.proc and self.proc.poll() is None:
            res = kill_own_group(self.identity, grace_s)
        if self.proc:
            try:
                self.proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                pass
        self._close_io()
        return res

    def quit(self, grace_s: float = 10.0) -> dict:
        if self.alive():
            try:
                self.request({"op": "quit"}, timeout_s=5)
                self.proc.wait(timeout=grace_s)
                res = {"pid": self.proc.pid, "sinal": "quit", "rc": self.proc.returncode}
                self._close_io(); return res
            except Exception:
                pass
        return self.terminate_own()

    def _close_io(self):
        for x in (self.file, self.sock, self._logf, self._lockf):
            try:
                if x: x.close()
            except Exception:
                pass
        self.file = self.sock = self._logf = self._lockf = None
        self.info = None


# ------------------------------------------------------------------ ponte Godot
def godot_bridge(godot: Path, project: Path, *, server_scene: str = "res://render_server.tscn",
                 log_path: Path | None = None, lock_dir: Path | None = None,
                 ready_timeout_s: float = 180.0, io_timeout_s: float = 120.0,
                 nice: int | None = 5) -> PonteProcesso:
    """Ponte para o servidor de render Godot real. Xvfb obrigatório, nunca --headless.

    Um Godot por projeto: flock (em lock_dir, fora do projeto) + /proc — se já
    houver Godot estrangeiro com o mesmo --path, recusa subir (não mata ninguém).
    """
    godot, project = Path(godot), Path(project)

    def check():
        estrangeiros = godot_no_projeto(project)
        if estrangeiros:
            raise GodotEstrangeiro(
                f"já há Godot no projeto {project}: pids={[g['pid'] for g in estrangeiros]}; "
                "recusando subir o segundo (um Godot/projeto)")

    def build(port, marker):
        cmd = ["xvfb-run", "-a", str(godot), "--path", str(project),
               "--rendering-method", "gl_compatibility", server_scene,
               "--", "--port", str(port), "--marker", marker]
        return (["nice", "-n", str(nice)] + cmd) if nice is not None else cmd

    return PonteProcesso(build, log_path=log_path, ready_timeout_s=ready_timeout_s,
                         io_timeout_s=io_timeout_s, lock_key=str(project.resolve()),
                         lock_dir=lock_dir, pre_start_check=check)
