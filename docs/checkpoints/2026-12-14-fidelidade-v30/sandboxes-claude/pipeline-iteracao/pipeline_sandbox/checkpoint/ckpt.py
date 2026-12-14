"""Checkpoint por frente, detector de parcial órfão e retomada determinística.

Sem dependência de outros módulos do sandbox (só stdlib). Formatos em docs/FORMATS.md §1.

Modelo
------
Uma FRENTE é um diretório com `front.json` (spec: parâmetros + lista ordenada de etapas).
Cada etapa declara: nome, função (nome no registro), versão da função, params, entradas
(caminhos relativos à frente, ou absolutos para entradas externas) e saídas.

Chave da etapa (como a action key do Bazel) = sha256(nome, versão, params, hashes das entradas).
Uma etapa é PULADA só se o checkpoint registra a mesma chave E toda saída existe com o
sha256 registrado. Qualquer outra coisa => refaz ("hash confere ou refaz").

Escritas: saída -> write-temp + fsync + rename + fsync(dir); checkpoint idem, sempre
DEPOIS das saídas. `DONE` é escrito por último. Uma frente só é executada por quem
segura seu flock (liberado pelo kernel se o processo morrer — sem lock órfão).
"""
from __future__ import annotations

import fcntl, hashlib, json, os, time
from dataclasses import dataclass, field
from pathlib import Path
from typing import Callable

SCHEMA = "ckpt/1"


# ---------------------------------------------------------------- E/S atômica
def fsync_dir(d: Path) -> None:
    fd = os.open(str(d), os.O_RDONLY)
    try:
        os.fsync(fd)
    finally:
        os.close(fd)


def atomic_write_bytes(path: Path, data: bytes) -> str:
    path = Path(path); path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_name(f".{path.name}.tmp{os.getpid()}")
    with open(tmp, "wb") as f:
        f.write(data); f.flush(); os.fsync(f.fileno())
    os.replace(tmp, path)
    fsync_dir(path.parent)
    return hashlib.sha256(data).hexdigest()


def atomic_write_json(path: Path, obj) -> str:
    return atomic_write_bytes(path, json.dumps(obj, indent=1, sort_keys=True).encode())


def sha256_file(path: Path) -> str | None:
    try:
        with open(path, "rb") as f:
            return hashlib.sha256(f.read()).hexdigest()
    except FileNotFoundError:
        return None


def _canon(obj) -> bytes:
    return json.dumps(obj, sort_keys=True, separators=(",", ":")).encode()


# ---------------------------------------------------------------- modelo
@dataclass
class StepCtx:
    front_dir: Path
    params: dict
    step: dict
    def path(self, rel: str) -> Path:
        p = Path(rel)
        return p if p.is_absolute() else self.front_dir / p
    def write(self, rel: str, data: bytes) -> None:
        atomic_write_bytes(self.path(rel), data)


@dataclass
class PlanItem:
    step: str
    action: str          # "skip" | "run"
    reason: str


@dataclass
class FrontState:
    front_dir: Path
    status: str          # "nova" | "orfa" | "concluida" | "em_uso"
    plan: list = field(default_factory=list)


def load_spec(front_dir: Path) -> dict:
    return json.loads((front_dir / "front.json").read_text())


def load_ckpt(front_dir: Path) -> dict | None:
    p = front_dir / "checkpoint.json"
    if not p.exists():
        return None
    return json.loads(p.read_text())   # nunca é parcial: só aparece via rename


def step_key(step: dict, params: dict, input_hashes: dict) -> str:
    return hashlib.sha256(_canon({"name": step["name"], "fn": step["fn"], "v": step.get("version", 1),
                                  "params": {**params, **step.get("params", {})},
                                  "inputs": input_hashes})).hexdigest()


def _input_hashes(front_dir: Path, step: dict) -> dict:
    out = {}
    for rel in step.get("inputs", []):
        p = Path(rel); p = p if p.is_absolute() else front_dir / p
        out[rel] = sha256_file(p)
    return out


def _verify(front_dir: Path, step: dict, rec: dict | None, params: dict) -> tuple[bool, str]:
    if rec is None:
        return False, "sem registro"
    ih = _input_hashes(front_dir, step)
    if any(v is None for v in ih.values()):
        return False, "entrada ausente (será produzida antes)"
    if rec.get("key") != step_key(step, params, ih):
        return False, "entrada/parâmetro mudou"
    for rel, h in rec.get("outputs", {}).items():
        got = sha256_file(front_dir / rel)
        if got is None:
            return False, f"saída ausente: {rel}"
        if got != h:
            return False, f"hash não confere: {rel}"
    return True, "hash confere"


# ---------------------------------------------------------------- detector de órfãos
def scan(root: Path) -> list[FrontState]:
    """Varre frentes e gera plano de retomada. Ordem determinística (por nome).
    Plano previsto: etapas a jusante de uma refeita aparecem como 'run'
    ('pode pular se a saída a montante sair idêntica') — o executor reavalia."""
    states = []
    for d in sorted(p for p in Path(root).iterdir() if (p / "front.json").exists()):
        for stray in d.rglob(".*.tmp*"):         # restos de escrita interrompida (inclui subpastas)
            stray.unlink(missing_ok=True)
        if (d / "DONE").exists():
            states.append(FrontState(d, "concluida")); continue
        spec = load_spec(d); ck = load_ckpt(d)
        st = FrontState(d, "nova" if ck is None else "orfa")
        done = (ck or {}).get("completed", {})
        upstream_dirty = False
        for s in spec["steps"]:
            ok, why = _verify(d, s, done.get(s["name"]), spec.get("params", {}))
            if ok and not upstream_dirty:
                st.plan.append(PlanItem(s["name"], "skip", why))
            else:
                if ok:
                    why = "pode pular se a saída a montante sair idêntica"
                st.plan.append(PlanItem(s["name"], "run", why))
                upstream_dirty = True
        states.append(st)
    return states


# ---------------------------------------------------------------- execução
class Events:
    """Log só-anexo (O_APPEND) usado pelas métricas do teste de caos."""
    def __init__(self, path: Path | None):
        self.fd = os.open(str(path), os.O_WRONLY | os.O_APPEND | os.O_CREAT, 0o644) if path else None
    def emit(self, **kw):
        if self.fd is not None:
            kw.setdefault("t", time.time()); kw.setdefault("pid", os.getpid())
            os.write(self.fd, (json.dumps(kw) + "\n").encode())


def run_front(front_dir: Path, registry: dict[str, Callable[[StepCtx], None]],
              events: Events | None = None) -> str:
    """Executa/retoma uma frente. Idempotente. Retorna 'concluida' | 'em_uso' | 'ja_concluida'."""
    events = events or Events(None)
    front_dir = Path(front_dir)
    lockf = open(front_dir / ".lock", "a+")
    try:
        fcntl.flock(lockf, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        return "em_uso"
    try:
        if (front_dir / "DONE").exists():
            return "ja_concluida"
        spec = load_spec(front_dir); params = spec.get("params", {})
        ck = load_ckpt(front_dir) or {"schema": SCHEMA, "front_id": spec["front_id"], "seq": 0,
                                       "params": params, "steps_declared": [s["name"] for s in spec["steps"]],
                                       "completed": {}, "status": "running"}
        names = [s["name"] for s in spec["steps"]]
        for i, s in enumerate(spec["steps"]):
            rec = ck["completed"].get(s["name"])
            ok, why = _verify(front_dir, s, rec, params)
            if ok:
                events.emit(ev="skip", front=spec["front_id"], step=s["name"]); continue
            ih = _input_hashes(front_dir, s)
            if any(v is None for v in ih.values()):
                raise RuntimeError(f"{s['name']}: entrada ausente {ih}")
            ck["completed"].pop(s["name"], None)
            ck.update(current_step=s["name"], next_step=s["name"], seq=ck["seq"] + 1, updated_at=time.time())
            atomic_write_json(front_dir / "checkpoint.json", ck)
            events.emit(ev="start", front=spec["front_id"], step=s["name"], why=why)
            t0 = time.time()
            registry[s["fn"]](StepCtx(front_dir, params, s))
            outs = {rel: sha256_file(front_dir / rel) for rel in s["outputs"]}
            if any(v is None for v in outs.values()):
                raise RuntimeError(f"{s['name']}: função não produziu {outs}")
            dur = time.time() - t0
            ck["completed"][s["name"]] = {"key": step_key(s, params, ih), "inputs": ih,
                                          "outputs": outs, "duration_s": round(dur, 4)}
            nxt = names[i + 1] if i + 1 < len(names) else None
            ck.update(current_step=None, next_step=nxt, seq=ck["seq"] + 1, updated_at=time.time())
            atomic_write_json(front_dir / "checkpoint.json", ck)
            events.emit(ev="end", front=spec["front_id"], step=s["name"], dur=dur)
        ck.update(status="done", next_step=None, seq=ck["seq"] + 1, updated_at=time.time())
        h = atomic_write_json(front_dir / "checkpoint.json", ck)
        atomic_write_bytes(front_dir / "DONE", h.encode())
        events.emit(ev="front_done", front=spec["front_id"])
        return "concluida"
    finally:
        fcntl.flock(lockf, fcntl.LOCK_UN); lockf.close()


def resume_all(root: Path, registry, events: Events | None = None) -> dict:
    """Ponto de entrada ao subir: varre, planeja e retoma tudo que não terminou."""
    events = events or Events(None)
    t0 = time.time()
    states = scan(Path(root))
    events.emit(ev="plan_ready", scan_s=time.time() - t0,
                orphans=[s.front_dir.name for s in states if s.status == "orfa"])
    result = {}
    for st in states:
        if st.status == "concluida":
            result[st.front_dir.name] = "ja_concluida"; continue
        result[st.front_dir.name] = run_front(st.front_dir, registry, events)
    return result


def create_front(root: Path, front_id: str, params: dict, steps: list[dict]) -> Path:
    d = Path(root) / front_id; d.mkdir(parents=True, exist_ok=True)
    if not (d / "front.json").exists():
        atomic_write_json(d / "front.json", {"schema": SCHEMA, "front_id": front_id,
                                              "params": params, "steps": steps})
    return d


def format_plan(states: list[FrontState]) -> str:
    lines = []
    for st in states:
        lines.append(f"[{st.status}] {st.front_dir.name}")
        for it in st.plan:
            lines.append(f"    {it.action:4s} {it.step}  ({it.reason})")
    return "\n".join(lines)
