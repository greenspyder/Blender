"""Checkpoint por frente — adoção interna ROSE/Hibana (stdlib puro).

Origem: mecanismo verificado no sandbox de pipeline de iteração
(RELATORIO_VERIFICACAO.md, caos 44 SIGKILL: A1/A2a/A3/A4/A5/A6/A7 aprovados,
A2b reprovado só por contenção). Esta é a versão de adoção, com correções
sobre o original (ver RELATORIO.md desta frente):

  1. DONE não é confiado às cegas: só vale se contiver o sha256 do
     checkpoint.json E todas as saídas conferirem. Corrupção pós-DONE é
     detectada e refeita (no original, A5 precisou apagar o DONE à mão).
  2. scan/plan é SOMENTE LEITURA. O original apagava restos .tmp sem lock —
     podia apagar a escrita em andamento de uma frente viva. Limpeza de
     .tmp só acontece sob flock, dentro de run_front/mark.
  3. checkpoint.json corrompido não derruba a varredura: scan reporta
     "corrompida"; run põe o arquivo em quarentena e refaz.
  4. sha256 em blocos (GLB grande não vai inteiro para a memória).
  5. Etapas "cmd" (argv, sem shell) e "manual" (agente faz e marca com
     `mark`, saídas hasheadas) além de funções Python do registro — é o
     que as frentes de corpo/infra realmente executam.
  6. Validação de spec: nomes únicos, saídas confinadas à frente e sem
     colisão, arquivos reservados protegidos, create com spec diferente
     é erro (não silêncio).
  7. Retomada repetida é no-op de verdade: 0 etapas, checkpoint não é
     reescrito (seq e mtime intactos).

Modelo
------
Uma FRENTE é um diretório (tipicamente o scratch da frente) com:
  front.json       declaração: front_id, params, steps ordenadas
  checkpoint.json  estado mínimo (escrita atômica, sempre DEPOIS das saídas)
  DONE             sha256 do checkpoint final; escrito por último
  .lock            flock; liberado pelo kernel se o processo morrer
  eventos.jsonl    log só-anexo (diagnóstico; leitor tolera linha parcial)

Cada etapa declara: name, fn ("cmd" | "manual" | nome no registro Python),
version, params, inputs, outputs. Chave da etapa =
sha256(name, fn, version, params efetivos, hashes das entradas).
Etapa é PULADA só se o checkpoint registra a mesma chave E toda saída
existe com o sha256 registrado. Qualquer outra coisa => refaz
("hash confere ou refaz"). Se a etapa refeita reproduz saída idêntica,
as etapas a jusante voltam a pular sozinhas (a chave delas confere).

Entradas: relativas à frente (podem sair com ../ para ler outra frente/
fonte — prefira relativo, mantém o checkpoint commitável/portável) ou
absolutas. Saídas: sempre relativas e dentro da frente.

Escritas: temp + fsync + rename + fsync(dir). Uma frente só é executada
por quem segura seu flock (não-bloqueante: quem chega depois recebe
"em_uso", nunca espera nem duplica).
"""
from __future__ import annotations

import fcntl
import hashlib
import json
import os
import re
import subprocess
import sys
import time
from dataclasses import dataclass, field
from pathlib import Path
from typing import Callable

SCHEMA = "ckpt-frentes/1"
RESERVED = {"front.json", "checkpoint.json", "DONE", ".lock", "eventos.jsonl"}
_NAME_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._-]*$")


class SpecError(ValueError):
    pass


class StepError(RuntimeError):
    pass


# ------------------------------------------------------------------ E/S atômica
def fsync_dir(d: Path) -> None:
    fd = os.open(str(d), os.O_RDONLY)
    try:
        os.fsync(fd)
    finally:
        os.close(fd)


def atomic_write_bytes(path: Path, data: bytes) -> str:
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_name(f".{path.name}.tmp{os.getpid()}-{time.time_ns()}")
    with open(tmp, "wb") as f:
        f.write(data)
        f.flush()
        os.fsync(f.fileno())
    os.replace(tmp, path)
    fsync_dir(path.parent)
    return hashlib.sha256(data).hexdigest()


def atomic_write_json(path: Path, obj) -> str:
    return atomic_write_bytes(
        path, (json.dumps(obj, indent=1, sort_keys=True, ensure_ascii=False) + "\n").encode())


def sha256_file(path: Path) -> str | None:
    h = hashlib.sha256()
    try:
        with open(path, "rb") as f:
            for chunk in iter(lambda: f.read(1024 * 1024), b""):
                h.update(chunk)
    except (FileNotFoundError, IsADirectoryError):
        return None
    return h.hexdigest()


def _canon(obj) -> bytes:
    return json.dumps(obj, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode()


# ------------------------------------------------------------------ validação
def validate_spec(spec: dict) -> dict:
    if not isinstance(spec, dict):
        raise SpecError("spec não é um objeto JSON")
    if "front_id" not in spec and "steps" not in spec:
        raise SpecError("front.json não é spec de checkpoint (sem front_id/steps): "
                        "front.json é nome reservado do padrão; brief da frente "
                        "deve se chamar BRIEF.json ou similar")
    fid = spec.get("front_id", "")
    if not _NAME_RE.match(str(fid)):
        raise SpecError(f"front_id inválido: {fid!r}")
    if not isinstance(spec.get("params", {}), dict):
        raise SpecError("params precisa ser objeto")
    steps = spec.get("steps")
    if not isinstance(steps, list) or not steps:
        raise SpecError("steps precisa ser lista não-vazia")
    names, outputs_seen = set(), {}
    for s in steps:
        name = s.get("name", "")
        if not _NAME_RE.match(str(name)):
            raise SpecError(f"nome de etapa inválido: {name!r}")
        if name in names:
            raise SpecError(f"etapa duplicada: {name}")
        names.add(name)
        if not isinstance(s.get("fn"), str) or not s["fn"]:
            raise SpecError(f"{name}: fn ausente")
        if not isinstance(s.get("version", 1), int) or s.get("version", 1) < 1:
            raise SpecError(f"{name}: version precisa ser inteiro >= 1")
        if not isinstance(s.get("params", {}), dict):
            raise SpecError(f"{name}: params precisa ser objeto")
        for rel in s.get("inputs", []):
            if not isinstance(rel, str) or not rel:
                raise SpecError(f"{name}: entrada inválida {rel!r}")
        outs = s.get("outputs")
        if not isinstance(outs, list) or not outs:
            raise SpecError(f"{name}: outputs precisa ser lista não-vazia "
                            "(etapa sem saída declarada não tem o que conferir)")
        for rel in outs:
            p = Path(rel)
            if p.is_absolute() or ".." in p.parts or rel in RESERVED or p.name in RESERVED and len(p.parts) == 1:
                raise SpecError(f"{name}: saída fora da frente ou reservada: {rel!r}")
            if rel in outputs_seen:
                raise SpecError(f"saída {rel!r} declarada por {outputs_seen[rel]} e {name}")
            outputs_seen[rel] = name
            if rel in s.get("inputs", []):
                raise SpecError(f"{name}: saída também é entrada da mesma etapa: {rel!r}")
        if s["fn"] == "cmd":
            argv = s.get("params", {}).get("argv")
            if not isinstance(argv, list) or not argv or not all(isinstance(a, str) for a in argv):
                raise SpecError(f"{name}: etapa cmd exige params.argv (lista de strings)")
    return spec


# ------------------------------------------------------------------ modelo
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

    def write_json(self, rel: str, obj) -> None:
        atomic_write_json(self.path(rel), obj)


@dataclass
class PlanItem:
    step: str
    action: str  # "skip" | "run" | "manual"
    reason: str


@dataclass
class FrontState:
    front_dir: Path
    front_id: str
    status: str  # nova | orfa | concluida | corrompida | erro
    plan: list = field(default_factory=list)
    detail: str = ""


def load_spec(front_dir: Path) -> dict:
    return validate_spec(json.loads((Path(front_dir) / "front.json").read_text()))


def load_ckpt(front_dir: Path) -> tuple[dict | None, str | None]:
    """(checkpoint, erro). Nunca levanta por corrupção — quem chama decide."""
    p = Path(front_dir) / "checkpoint.json"
    if not p.exists():
        return None, None
    try:
        ck = json.loads(p.read_text())
        if not isinstance(ck, dict) or not isinstance(ck.get("completed", {}), dict):
            return None, "checkpoint.json sem estrutura esperada"
        return ck, None
    except Exception as e:  # JSON truncado, encoding, etc.
        return None, f"checkpoint.json ilegível: {e}"


def spec_hash(spec: dict) -> str:
    return hashlib.sha256(_canon(spec)).hexdigest()


def step_key(step: dict, params: dict, input_hashes: dict) -> str:
    return hashlib.sha256(_canon({
        "name": step["name"], "fn": step["fn"], "v": step.get("version", 1),
        "params": {**params, **step.get("params", {})},
        "inputs": input_hashes})).hexdigest()


def _resolve(front_dir: Path, rel: str) -> Path:
    p = Path(rel)
    return p if p.is_absolute() else front_dir / p


def _input_hashes(front_dir: Path, step: dict) -> dict:
    return {rel: sha256_file(_resolve(front_dir, rel)) for rel in step.get("inputs", [])}


def _verify(front_dir: Path, step: dict, rec: dict | None, params: dict) -> tuple[bool, str]:
    if rec is None:
        return False, "sem registro"
    ih = _input_hashes(front_dir, step)
    if any(v is None for v in ih.values()):
        falta = [r for r, v in ih.items() if v is None]
        return False, f"entrada ausente: {', '.join(falta)}"
    if rec.get("key") != step_key(step, params, ih):
        return False, "entrada/parâmetro/versão mudou"
    declared = set(step["outputs"])
    if set(rec.get("outputs", {})) != declared:
        return False, "saídas registradas diferem das declaradas"
    for rel, h in rec["outputs"].items():
        got = sha256_file(front_dir / rel)
        if got is None:
            return False, f"saída ausente: {rel}"
        if got != h:
            return False, f"hash não confere: {rel}"
    return True, "hash confere"


def _done_ok(front_dir: Path, spec: dict, ck: dict | None) -> tuple[bool, str]:
    done = front_dir / "DONE"
    if not done.exists():
        return False, "sem DONE"
    if ck is None:
        return False, "DONE sem checkpoint legível"
    if done.read_text().strip() != sha256_file(front_dir / "checkpoint.json"):
        return False, "DONE não bate com o checkpoint atual"
    if ck.get("status") != "done":
        return False, "checkpoint não está done"
    params = spec.get("params", {})
    for s in spec["steps"]:
        ok, why = _verify(front_dir, s, ck.get("completed", {}).get(s["name"]), params)
        if not ok:
            return False, f"{s['name']}: {why}"
    return True, "DONE e todas as saídas conferem"


# ------------------------------------------------------------------ plano (só leitura)
def plan_front(front_dir: Path) -> FrontState:
    front_dir = Path(front_dir)
    try:
        spec = load_spec(front_dir)
    except Exception as e:
        return FrontState(front_dir, front_dir.name, "erro", detail=str(e))
    ck, err = load_ckpt(front_dir)
    if err:
        plan = [PlanItem(s["name"], "manual" if s["fn"] == "manual" else "run",
                         "checkpoint corrompido: refazer") for s in spec["steps"]]
        return FrontState(front_dir, spec["front_id"], "corrompida", plan, err)
    ok_done, why_done = _done_ok(front_dir, spec, ck)
    if ok_done:
        return FrontState(front_dir, spec["front_id"], "concluida",
                          [PlanItem(s["name"], "skip", "hash confere") for s in spec["steps"]],
                          why_done)
    params = spec.get("params", {})
    done = (ck or {}).get("completed", {})
    plan, upstream_dirty = [], False
    for s in spec["steps"]:
        ok, why = _verify(front_dir, s, done.get(s["name"]), params)
        if ok and not upstream_dirty:
            plan.append(PlanItem(s["name"], "skip", why))
        else:
            if ok:
                why = "pode pular se a saída a montante sair idêntica"
            plan.append(PlanItem(s["name"], "manual" if s["fn"] == "manual" else "run", why))
            upstream_dirty = True
    status = "nova" if ck is None else "orfa"
    detail = why_done if (front_dir / "DONE").exists() else ""
    return FrontState(front_dir, spec["front_id"], status, plan, detail)


def scan(root: Path) -> list[FrontState]:
    """Varre frentes (subdiretórios com front.json; ou a própria raiz, se ela
    for uma frente) e gera o plano determinístico, ordenado por nome.
    SOMENTE LEITURA: não apaga .tmp nem escreve nada."""
    root = Path(root)
    if (root / "front.json").exists():
        return [plan_front(root)]
    return [plan_front(d) for d in sorted(root.iterdir())
            if d.is_dir() and (d / "front.json").exists()]


def format_plan(states: list[FrontState]) -> str:
    lines = []
    for st in states:
        lines.append(f"[{st.status}] {st.front_id}  ({st.front_dir})"
                     + (f"  — {st.detail}" if st.detail else ""))
        for it in st.plan:
            lines.append(f"    {it.action:6s} {it.step}  ({it.reason})")
    return "\n".join(lines) if lines else "(nenhuma frente com front.json)"


# ------------------------------------------------------------------ eventos
class Events:
    def __init__(self, front_dir: Path):
        self.path = Path(front_dir) / "eventos.jsonl"

    def emit(self, **kw):
        kw.setdefault("t", round(time.time(), 3))
        kw.setdefault("pid", os.getpid())
        fd = os.open(str(self.path), os.O_WRONLY | os.O_APPEND | os.O_CREAT, 0o644)
        try:
            os.write(fd, (json.dumps(kw, ensure_ascii=False) + "\n").encode())
            os.fsync(fd)
        finally:
            os.close(fd)


def read_events(front_dir: Path) -> list[dict]:
    p = Path(front_dir) / "eventos.jsonl"
    if not p.exists():
        return []
    out = []
    for line in p.read_text(errors="replace").splitlines():
        try:
            out.append(json.loads(line))
        except Exception:
            pass  # linha parcial de morte no meio do append: ignora
    return out


# ------------------------------------------------------------------ execução
class _Lock:
    def __init__(self, front_dir: Path):
        self.f = open(Path(front_dir) / ".lock", "a+")
        try:
            fcntl.flock(self.f, fcntl.LOCK_EX | fcntl.LOCK_NB)
            self.acquired = True
        except BlockingIOError:
            self.acquired = False

    def release(self):
        if self.acquired:
            fcntl.flock(self.f, fcntl.LOCK_UN)
        self.f.close()


def _cleanup_tmp(front_dir: Path, spec: dict) -> int:
    """Apaga restos de escrita interrompida. SÓ sob flock. Limita-se à raiz
    da frente e aos diretórios das saídas declaradas (não varre renders)."""
    dirs = {front_dir} | {(front_dir / rel).parent for s in spec["steps"] for rel in s["outputs"]}
    n = 0
    for d in dirs:
        if d.is_dir():
            for stray in d.glob(".*.tmp*"):
                stray.unlink(missing_ok=True)
                n += 1
    return n


def _new_ckpt(spec: dict) -> dict:
    return {"schema": SCHEMA, "front_id": spec["front_id"], "seq": 0,
            "spec_hash": spec_hash(spec), "params": spec.get("params", {}),
            "steps_declared": [s["name"] for s in spec["steps"]],
            "completed": {}, "status": "running", "current_step": None,
            "next_step": spec["steps"][0]["name"], "updated_at": time.time()}


def _save(front_dir: Path, ck: dict) -> str:
    ck["seq"] = ck.get("seq", 0) + 1
    ck["updated_at"] = time.time()
    return atomic_write_json(front_dir / "checkpoint.json", ck)


def _prepare(front_dir: Path, spec: dict, ev: Events) -> dict:
    """Sob flock: quarentena de checkpoint corrompido, poda de etapas que
    saíram da spec, atualização de spec_hash/params. Retorna o checkpoint."""
    ck, err = load_ckpt(front_dir)
    if err:
        p = front_dir / "checkpoint.json"
        q = front_dir / f"checkpoint.corrompido-{sha256_file(p)[:8]}.json"
        os.replace(p, q)
        fsync_dir(front_dir)
        ev.emit(ev="checkpoint_quarentena", arquivo=q.name, erro=err)
        ck = None
    if ck is None:
        ck = _new_ckpt(spec)
        _save(front_dir, ck)
        return ck
    names = [s["name"] for s in spec["steps"]]
    pruned = [n for n in ck.get("completed", {}) if n not in names]
    for n in pruned:
        del ck["completed"][n]
    if ck.get("spec_hash") != spec_hash(spec) or pruned:
        ev.emit(ev="spec_mudou", etapas_removidas=pruned)
    ck.update(schema=SCHEMA, front_id=spec["front_id"], spec_hash=spec_hash(spec),
              params=spec.get("params", {}), steps_declared=names)
    return ck


def _record(front_dir: Path, ck: dict, spec: dict, step: dict,
            ih: dict, dur: float, extra: dict | None = None) -> None:
    outs = {rel: sha256_file(front_dir / rel) for rel in step["outputs"]}
    if any(v is None for v in outs.values()):
        raise StepError(f"{step['name']}: saída não produzida: "
                        f"{[r for r, v in outs.items() if v is None]}")
    rec = {"key": step_key(step, spec.get("params", {}), ih), "inputs": ih,
           "outputs": outs, "duration_s": round(dur, 4), "finished_at": time.time()}
    if extra:
        rec.update(extra)
    ck["completed"][step["name"]] = rec


def _maybe_finish(front_dir: Path, ck: dict, spec: dict, ev: Events) -> bool:
    params = spec.get("params", {})
    for s in spec["steps"]:
        ok, _ = _verify(front_dir, s, ck["completed"].get(s["name"]), params)
        if not ok:
            return False
    ck.update(status="done", current_step=None, next_step=None)
    h = _save(front_dir, ck)
    atomic_write_bytes(front_dir / "DONE", (h + "\n").encode())
    ev.emit(ev="front_done", front=spec["front_id"])
    return True


def _run_cmd(front_dir: Path, step: dict, params: dict) -> None:
    p = {**params, **step.get("params", {})}
    argv = [a.replace("{front}", str(front_dir)).replace("{python}", sys.executable)
            for a in p["argv"]]
    env = {**os.environ, **{k: str(v) for k, v in p.get("env", {}).items()}}
    try:
        r = subprocess.run(argv, cwd=str(front_dir), env=env,
                           capture_output=True, text=True,
                           timeout=p.get("timeout_s"))
    except subprocess.TimeoutExpired as e:
        raise StepError(f"{step['name']}: timeout após {p.get('timeout_s')}s: {argv}") from e
    if r.returncode != 0:
        tail = (r.stderr or r.stdout or "")[-2000:]
        raise StepError(f"{step['name']}: comando saiu {r.returncode}: {argv}\n{tail}")


def run_front(front_dir: Path, registry: dict[str, Callable[[StepCtx], None]] | None = None) -> dict:
    """Executa/retoma uma frente. Idempotente.

    Retorna {status, executed, skipped, aguardando} com status em
    concluida | ja_concluida | em_uso | aguardando_manual.
    Levanta StepError se uma etapa falhar (checkpoint fica apontando para
    ela, sem registro: a retomada refaz exatamente essa etapa)."""
    front_dir = Path(front_dir)
    registry = registry or {}
    spec = load_spec(front_dir)
    # valida o registro ANTES de tocar no estado
    for s in spec["steps"]:
        if s["fn"] not in ("cmd", "manual") and s["fn"] not in registry:
            raise SpecError(f"{s['name']}: fn {s['fn']!r} não está no registro "
                            "(passe --registry com o módulo da frente)")
    lock = _Lock(front_dir)
    if not lock.acquired:
        lock.release()
        return {"status": "em_uso", "executed": [], "skipped": [], "aguardando": None}
    try:
        ev = Events(front_dir)
        ck0, err0 = load_ckpt(front_dir)
        if not err0 and _done_ok(front_dir, spec, ck0)[0]:
            return {"status": "ja_concluida", "executed": [],
                    "skipped": [s["name"] for s in spec["steps"]], "aguardando": None}
        _cleanup_tmp(front_dir, spec)
        ck = _prepare(front_dir, spec, ev)
        params = spec.get("params", {})
        names = [s["name"] for s in spec["steps"]]
        executed, skipped = [], []
        for i, s in enumerate(spec["steps"]):
            ok, why = _verify(front_dir, s, ck["completed"].get(s["name"]), params)
            if ok:
                skipped.append(s["name"])
                continue
            if s["fn"] == "manual":
                ck.update(status="aguardando_manual", current_step=s["name"],
                          next_step=s["name"])
                _save(front_dir, ck)
                ev.emit(ev="aguardando_manual", front=spec["front_id"], step=s["name"], why=why)
                return {"status": "aguardando_manual", "executed": executed,
                        "skipped": skipped, "aguardando": s["name"],
                        "instrucao": s.get("params", {}).get("instrucao", "")}
            ih = _input_hashes(front_dir, s)
            if any(v is None for v in ih.values()):
                raise StepError(f"{s['name']}: entrada ausente "
                                f"{[r for r, v in ih.items() if v is None]}")
            ck["completed"].pop(s["name"], None)
            ck.update(status="running", current_step=s["name"], next_step=s["name"])
            _save(front_dir, ck)
            ev.emit(ev="start", front=spec["front_id"], step=s["name"], why=why)
            t0 = time.time()
            if s["fn"] == "cmd":
                _run_cmd(front_dir, s, params)
            else:
                registry[s["fn"]](StepCtx(front_dir, {**params, **s.get("params", {})}, s))
            _record(front_dir, ck, spec, s, ih, time.time() - t0)
            ck.update(current_step=None,
                      next_step=names[i + 1] if i + 1 < len(names) else None)
            _save(front_dir, ck)
            ev.emit(ev="end", front=spec["front_id"], step=s["name"],
                    dur=round(time.time() - t0, 4))
            executed.append(s["name"])
        if _maybe_finish(front_dir, ck, spec, ev):
            return {"status": "concluida", "executed": executed,
                    "skipped": skipped, "aguardando": None}
        raise StepError("etapas terminaram mas a verificação final falhou")
    finally:
        lock.release()


def mark_step(front_dir: Path, step_name: str, note: str = "") -> dict:
    """Registra etapa manual como feita pelo agente: hasheia entradas e
    saídas AGORA. Só marca se toda saída declarada existir. Se era a última
    pendência, fecha a frente (DONE)."""
    front_dir = Path(front_dir)
    spec = load_spec(front_dir)
    step = next((s for s in spec["steps"] if s["name"] == step_name), None)
    if step is None:
        raise SpecError(f"etapa desconhecida: {step_name}")
    if step["fn"] != "manual":
        raise SpecError(f"{step_name} é fn={step['fn']!r}, não manual: "
                        "etapa automática se executa, não se marca")
    lock = _Lock(front_dir)
    if not lock.acquired:
        lock.release()
        return {"status": "em_uso", "step": step_name}
    try:
        ev = Events(front_dir)
        _cleanup_tmp(front_dir, spec)
        ck = _prepare(front_dir, spec, ev)
        ih = _input_hashes(front_dir, step)
        if any(v is None for v in ih.values()):
            raise StepError(f"{step_name}: entrada ausente "
                            f"{[r for r, v in ih.items() if v is None]}")
        _record(front_dir, ck, spec, step, ih, 0.0,
                {"manual": True, "note": note})
        names = [s["name"] for s in spec["steps"]]
        i = names.index(step_name)
        ck.update(status="running", current_step=None,
                  next_step=names[i + 1] if i + 1 < len(names) else None)
        _save(front_dir, ck)
        ev.emit(ev="manual_mark", front=spec["front_id"], step=step_name, note=note)
        done = _maybe_finish(front_dir, ck, spec, ev)
        return {"status": "concluida" if done else "marcada", "step": step_name,
                "outputs": ck["completed"][step_name]["outputs"]}
    finally:
        lock.release()


def create_front(front_dir: Path, spec: dict) -> Path:
    """Cria front.json. Se já existir com a MESMA spec, no-op; com spec
    diferente, erro (mudar a declaração é edição consciente do arquivo,
    não efeito colateral de um init repetido)."""
    front_dir = Path(front_dir)
    validate_spec(spec)
    spec = {"schema": SCHEMA, **spec}
    front_dir.mkdir(parents=True, exist_ok=True)
    p = front_dir / "front.json"
    if p.exists():
        atual = json.loads(p.read_text())
        if _canon(atual) == _canon(spec):
            return front_dir
        raise SpecError(f"{p} já existe com spec diferente; edite o arquivo "
                        "conscientemente ou use outro diretório")
    atomic_write_json(p, spec)
    return front_dir


def resume_all(root: Path, registry=None) -> dict:
    """Ponto de entrada pós-reinício: plano determinístico + retoma o que
    dá para retomar sozinho. Manual aguarda o agente; em_uso é de outra
    retomada viva. Erro numa frente não impede as outras."""
    out = {}
    for st in scan(Path(root)):
        if st.status == "concluida":
            out[st.front_id] = {"status": "ja_concluida"}
        elif st.status == "erro":
            out[st.front_id] = {"status": "erro", "detail": st.detail}
        else:
            try:
                out[st.front_id] = run_front(st.front_dir, registry)
            except Exception as e:
                out[st.front_id] = {"status": "erro", "detail": str(e)}
    return out
