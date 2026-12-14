#!/usr/bin/env python3
"""Instrumento de medição da partida real (Godot+Xvfb, projeto real).

Trava de exclusividade (a medição só vale em janela exclusiva):
  - Se houver QUALQUER Godot estrangeiro vivo (via /proc) ou load1 acima do
    limiar, NÃO mede: escreve resultados/partida.json com medido=false, a
    evidência (pids/cmdlines resumidas, loadavg) e sai com código 3.
    Número sob contenção não é número — foi a lição da verificação
    (15,4/28,7 s no projeto mínimo sob contenção; projeto real não medido).
  - --force mede mesmo assim, mas rotula contaminado=true. Nunca vira
    "partida real" no relatório.
  - Projeto tem de estar sob ~/workspace/scratch/ (cópia/clone): apontar para
    proj-hibana/rose-1.4.10 sujaria .godot/import da árvore protegida. Recusa.
  - Um Godot por projeto via ponte (flock + /proc); kill só do próprio grupo.

Mede, por subida: spawn->ready, primeiro render (se --render-json), renders
quentes seguintes, quit limpo; mediana/mín/máx. Uso na janela exclusiva:
  python3 medir_partida.py --project ~/workspace/scratch/<copia-projeto-real> \
      --render-json pedido.json --repeticoes 3
pedido.json = {"scene":{...},"camera":{...},"resolution":[w,h]} (sem id/out).
"""
from __future__ import annotations

import argparse, json, os, statistics, sys, time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from ponte import godot_bridge, proc_identity, scan_godot  # noqa: E402

RAIZ = Path(__file__).resolve().parent
GODOT_PADRAO = Path.home() / "workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64"


def loadavg() -> list[float]:
    return [float(x) for x in Path("/proc/loadavg").read_text().split()[:3]]


def checar_exclusividade(load_max: float) -> dict:
    estrangeiros = scan_godot()
    la = loadavg()
    return {"exclusiva": not estrangeiros and la[0] < load_max,
            "godot_estrangeiros": [{"pid": g["pid"], "cwd": g["cwd"],
                                    "cmdline": g["cmdline"][:160]} for g in estrangeiros],
            "loadavg": la, "load_max": load_max, "nproc": os.cpu_count()}


def _stats(xs):
    return {"n": len(xs), "mediana": round(statistics.median(xs), 3),
            "min": round(min(xs), 3), "max": round(max(xs), 3),
            "valores": [round(x, 3) for x in xs]} if xs else None


def medir(project: Path, godot: Path, repeticoes: int, render_req: dict | None,
          contaminado: bool) -> dict:
    subidas = []
    for i in range(repeticoes):
        ponte = godot_bridge(godot, project, log_path=RAIZ / "logs" / f"partida_{i}.log",
                             lock_dir=RAIZ / "locks")
        info = ponte.start()
        reg = {"ready_s": info["_start_s"], "pid_ponte": info["_pid_ponte"],
               "engine": info.get("engine_version")}
        if render_req:
            for j, rotulo in enumerate(["primeiro_render", "render_quente_1", "render_quente_2"]):
                req = {**render_req, "op": "render", "id": f"partida-{i}-{j}",
                       "out": str(RAIZ / "resultados" / f"partida_{i}_{j}.png")}
                t0 = time.time()
                resp = ponte.request(req, timeout_s=300)
                reg[rotulo + "_wall_s"] = round(time.time() - t0, 3)
                reg[rotulo + "_ok"] = resp.get("ok")
                reg[rotulo + "_render_s"] = resp.get("render_s")
                reg[rotulo + "_load_s"] = resp.get("load_s")
        reg["quit"] = ponte.quit()
        reg["sobrou_processo_proprio"] = proc_identity(info["_pid_ponte"]) is not None
        subidas.append(reg)
    return {"medido": True, "contaminado": contaminado, "project": str(project),
            "godot": str(godot), "quando": time.strftime("%Y-%m-%dT%H:%M:%S%z"),
            "subidas": subidas,
            "ready_s": _stats([s["ready_s"] for s in subidas]),
            "primeiro_render_wall_s": _stats(
                [s["primeiro_render_wall_s"] for s in subidas if "primeiro_render_wall_s" in s]),
            "render_quente_wall_s": _stats(
                [s[k] for s in subidas for k in ("render_quente_1_wall_s", "render_quente_2_wall_s")
                 if k in s])}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--project", default=str(RAIZ / "servidor"),
                    help="projeto Godot (cópia sob ~/workspace/scratch/); padrão: servidor mínimo")
    ap.add_argument("--godot", default=str(GODOT_PADRAO))
    ap.add_argument("--repeticoes", type=int, default=3)
    ap.add_argument("--render-json", default=None)
    ap.add_argument("--load-max", type=float, default=2.0)
    ap.add_argument("--force", action="store_true",
                    help="mede sob contenção, rotulado contaminado (não é partida real)")
    ap.add_argument("--saida", default=str(RAIZ / "resultados" / "partida.json"))
    a = ap.parse_args()
    project = Path(a.project).resolve()
    scratch = (Path.home() / "workspace" / "scratch").resolve()
    if scratch not in project.parents and project != scratch:
        print(f"RECUSA: projeto fora de {scratch}: {project} "
              "(não tocar proj-hibana/árvore protegida; use cópia em scratch)")
        return 2
    checagem = checar_exclusividade(a.load_max)
    if not checagem["exclusiva"] and not a.force:
        res = {"medido": False, "contaminado": None, "project": str(project),
               "quando": time.strftime("%Y-%m-%dT%H:%M:%S%z"),
               "motivo": "sem janela exclusiva: Godot(s) de outras frentes vivos "
                         "e/ou load alto; medir agora competiria com frentes de "
                         "corpo e o número não valeria",
               "checagem": checagem,
               "como_medir": "python3 medir_partida.py --project <copia-scratch> "
                             "--render-json pedido.json --repeticoes 3"}
        Path(a.saida).parent.mkdir(parents=True, exist_ok=True)
        Path(a.saida).write_text(json.dumps(res, indent=1, ensure_ascii=False))
        print(json.dumps(res, indent=1, ensure_ascii=False))
        return 3
    render_req = json.loads(Path(a.render_json).read_text()) if a.render_json else None
    res = medir(project, Path(a.godot), a.repeticoes, render_req,
                contaminado=not checagem["exclusiva"])
    res["checagem_antes"] = checagem
    Path(a.saida).write_text(json.dumps(res, indent=1, ensure_ascii=False))
    print(json.dumps(res, indent=1, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
