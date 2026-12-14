"""CLI do checkpoint por frente.

  python3 -m checkpoint_frentes init  --front DIR (--spec ARQ | --template corpo|infra --id NOME)
  python3 -m checkpoint_frentes plan  [RAIZ_OU_FRENTE] [--json]   # só leitura
  python3 -m checkpoint_frentes run   FRENTE [--registry modulo.py] [--json]
  python3 -m checkpoint_frentes mark  FRENTE ETAPA [--note "..."]
  python3 -m checkpoint_frentes status FRENTE [--json]
  python3 -m checkpoint_frentes resume RAIZ [--registry modulo.py] [--json]

Códigos de saída: 0 ok/concluída · 1 erro de etapa/verificação ·
2 uso/spec inválida · 3 em_uso (outra retomada viva) · 4 aguardando manual.
"""
import argparse
import importlib.util
import json
import sys
from pathlib import Path

from . import ckpt

TEMPLATES = Path(__file__).resolve().parent.parent / "templates"
EXIT = {"concluida": 0, "ja_concluida": 0, "marcada": 0, "em_uso": 3,
        "aguardando_manual": 4, "erro": 1}


def _registry(path):
    if not path:
        return {}
    spec = importlib.util.spec_from_file_location("registro_frente", path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    reg = getattr(mod, "REGISTRY", None) or getattr(mod, "registry", lambda: {})()
    if not isinstance(reg, dict):
        raise ckpt.SpecError(f"{path}: REGISTRY precisa ser dict nome->função")
    return reg


def _emit(obj, as_json, human):
    print(json.dumps(obj, indent=1, ensure_ascii=False, default=str) if as_json else human)


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(prog="checkpoint_frentes")
    sub = ap.add_subparsers(dest="cmd", required=True)

    p = sub.add_parser("init")
    p.add_argument("--front", required=True)
    p.add_argument("--spec")
    p.add_argument("--template", choices=["corpo", "infra"])
    p.add_argument("--id")

    for name in ("plan", "resume"):
        p = sub.add_parser(name)
        p.add_argument("root", nargs="?", default=".")
        p.add_argument("--json", action="store_true")
        if name == "resume":
            p.add_argument("--registry")

    p = sub.add_parser("run")
    p.add_argument("front")
    p.add_argument("--registry")
    p.add_argument("--json", action="store_true")

    p = sub.add_parser("mark")
    p.add_argument("front")
    p.add_argument("step")
    p.add_argument("--note", default="")
    p.add_argument("--json", action="store_true")

    p = sub.add_parser("status")
    p.add_argument("front")
    p.add_argument("--json", action="store_true")

    a = ap.parse_args(argv)
    try:
        if a.cmd == "init":
            if a.spec:
                spec = json.loads(Path(a.spec).read_text())
            elif a.template and a.id:
                spec = json.loads((TEMPLATES / f"front-{a.template}.json").read_text())
                spec["front_id"] = a.id
            else:
                ap.error("init exige --spec OU --template + --id")
            d = ckpt.create_front(Path(a.front), spec)
            print(f"frente declarada: {d}/front.json")
            print(ckpt.format_plan([ckpt.plan_front(d)]))
            return 0

        if a.cmd == "plan":
            states = ckpt.scan(Path(a.root))
            _emit([{"front_id": s.front_id, "dir": str(s.front_dir), "status": s.status,
                    "detail": s.detail,
                    "plan": [{"step": i.step, "action": i.action, "reason": i.reason}
                             for i in s.plan]} for s in states],
                  a.json, ckpt.format_plan(states))
            return 1 if any(s.status in ("erro", "corrompida") for s in states) else 0

        if a.cmd == "run":
            r = ckpt.run_front(Path(a.front), _registry(a.registry))
            human = (f"{r['status']}: executadas={r['executed']} puladas={r['skipped']}"
                     + (f" aguardando={r['aguardando']} — {r.get('instrucao','')}"
                        if r["aguardando"] else ""))
            _emit(r, a.json, human)
            return EXIT[r["status"]]

        if a.cmd == "mark":
            r = ckpt.mark_step(Path(a.front), a.step, a.note)
            _emit(r, a.json, f"{r['status']}: {r['step']}")
            return EXIT[r["status"]]

        if a.cmd == "status":
            st = ckpt.plan_front(Path(a.front))
            ck, err = ckpt.load_ckpt(Path(a.front))
            obj = {"front_id": st.front_id, "status": st.status, "detail": st.detail,
                   "checkpoint": None if ck is None else {
                       k: ck.get(k) for k in ("seq", "status", "current_step",
                                              "next_step", "updated_at")},
                   "checkpoint_erro": err,
                   "plan": [{"step": i.step, "action": i.action, "reason": i.reason}
                            for i in st.plan]}
            _emit(obj, a.json, ckpt.format_plan([st]))
            return 1 if st.status in ("erro", "corrompida") else 0

        if a.cmd == "resume":
            out = ckpt.resume_all(Path(a.root), _registry(a.registry))
            human = "\n".join(f"{k}: {v['status']}"
                              + (f" ({v.get('detail','')})" if v["status"] == "erro" else "")
                              + (f" aguardando={v['aguardando']}" if v.get("aguardando") else "")
                              for k, v in out.items()) or "(nenhuma frente)"
            _emit(out, a.json, human)
            if any(v["status"] == "erro" for v in out.values()):
                return 1
            if any(v["status"] == "aguardando_manual" for v in out.values()):
                return 4
            if any(v["status"] == "em_uso" for v in out.values()):
                return 3
            return 0
    except ckpt.SpecError as e:
        print(f"spec/uso: {e}", file=sys.stderr)
        return 2
    except ckpt.StepError as e:
        print(f"etapa falhou: {e}", file=sys.stderr)
        return 1
    except FileNotFoundError as e:
        print(f"não encontrado: {e}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
