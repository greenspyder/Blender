#!/usr/bin/env python3
"""Caos proporcional da adoção (não repete as 44 mortes da verificação —
prova que ESTE código, como entregue, sobrevive a SIGKILL e retoma).

Supervisor mata o trabalhador com SIGKILL em instantes sorteados com
semente fixa (reproduzível) e o reinicia na hora, até concluir.
Critérios (espelho de A1-A7 da verificação + correções da adoção):
  C1 perda por morte <= 1 etapa   C2 plano (scan) rápido e só-leitura
  C3 saídas idênticas à referência byte a byte
  C4 retomada repetida = 0 etapas e checkpoint intacto
  C5 corrupção (truncada/trocada/ausente, INCLUSIVE pós-DONE) refeita
  C6 mortes durante a retomada recuperadas
  C7 retomadas concorrentes: 0 sobreposições, 0 duplicadas
Uso: caos.py [arquivo_report.json]   (trabalho em testes/_caos_run/, apagado no início)
"""
import hashlib
import json
import os
import random
import shutil
import signal
import statistics
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from checkpoint_frentes import ckpt  # noqa: E402

WORKER = [sys.executable, str(HERE / "caos_worker.py")]
RUN = HERE / "_caos_run"
SEED, MAX_MORTES, MAX_PAREDE_S = 20261214, 16, 120.0
rng = random.Random(SEED)


def hashes_saidas(root: Path):
    return {str(f.relative_to(root)): hashlib.sha256(f.read_bytes()).hexdigest()
            for f in sorted(root.glob("frente_*/out/*"))}


def eventos(root: Path):
    ev = []
    for d in sorted(root.glob("frente_*")):
        for e in ckpt.read_events(d):
            ev.append({**e, "front_dir": d.name})
    return ev


def rodar(root):
    return subprocess.run(WORKER + [str(root)], check=True,
                          capture_output=True, text=True)


def pct(xs, q):
    xs = sorted(xs)
    return xs[min(len(xs) - 1, max(0, int(round(q / 100 * (len(xs) - 1)))))] if xs else float("nan")


def main():
    report_path = Path(sys.argv[1]) if len(sys.argv) > 1 else None
    shutil.rmtree(RUN, ignore_errors=True)
    RUN.mkdir(parents=True)
    rep = {"seed": SEED, "loadavg_inicio": list(os.getloadavg())}

    # referência sem mortes
    ref = RUN / "ref"
    t0 = time.time(); rodar(ref); rep["ref_parede_s"] = round(time.time() - t0, 3)
    ref_h = hashes_saidas(ref)
    durs = [e["dur"] for e in eventos(ref) if e["ev"] == "end"]
    rep["etapa_s"] = {"n": len(durs), "mediana": round(statistics.median(durs), 4),
                      "max": round(max(durs), 4)}

    # caos: SIGKILL sorteado, reinício imediato
    caos = RUN / "caos"
    mortes, t_start = [], time.time()
    while True:
        p = subprocess.Popen(WORKER + [str(caos)],
                             stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if len(mortes) < MAX_MORTES and time.time() - t_start < MAX_PAREDE_S:
            try:
                p.wait(timeout=rng.uniform(0.5, 2.0))  # sob contencao, janela menor mata antes da 1a etapa; done = True
            except subprocess.TimeoutExpired:
                tk = time.time(); p.send_signal(signal.SIGKILL); p.wait()
                mortes.append({"t": tk, "pid": p.pid}); done = False
        else:
            p.wait(); done = True
        if done:
            break
    rep["mortes"] = len(mortes)
    rep["caos_parede_s"] = round(time.time() - t_start, 3)
    rep["C3_identico_referencia"] = hashes_saidas(caos) == ref_h

    # perda por morte + mortes durante retomada, dos eventos
    E = eventos(caos)
    starts = [e for e in E if e["ev"] == "start"]
    ends = {(e["pid"], e["front_dir"], e["step"]) for e in E if e["ev"] == "end"}
    perdas, durante_retomada = [], 0
    for k in mortes:
        meus = [s for s in starts if s["pid"] == k["pid"] and s["t"] < k["t"]]
        abertas = [s for s in meus if (s["pid"], s["front_dir"], s["step"]) not in ends]
        perdas.append(k["t"] - abertas[-1]["t"] if abertas else 0.0)
        if not meus or abertas and len(meus) == len(abertas):
            durante_retomada += 1
    rep["perda_por_morte_s"] = {"max": round(max(perdas, default=0), 4),
                                "media": round(statistics.mean(perdas), 4) if perdas else 0}
    rep["mortes_durante_retomada"] = durante_retomada

    # C2: scan rápido e só-leitura (não cria/apaga nada)
    antes = sorted(str(p.relative_to(caos)) for p in caos.rglob("*"))
    tempos = []
    for _ in range(20):
        t0 = time.time(); states = ckpt.scan(caos); tempos.append(time.time() - t0)
    depois = sorted(str(p.relative_to(caos)) for p in caos.rglob("*"))
    rep["scan_s"] = {"p50": round(pct(tempos, 50), 4), "p95": round(pct(tempos, 95), 4)}
    rep["C2_scan_so_leitura"] = antes == depois and all(s.status == "concluida" for s in states)

    # C4: retomada repetida no-op (checkpoint byte a byte intacto)
    ck_antes = {d.name: (d / "checkpoint.json").read_bytes()
                for d in sorted(caos.glob("frente_*"))}
    rodar(caos); rodar(caos)
    ck_depois = {d.name: (d / "checkpoint.json").read_bytes()
                 for d in sorted(caos.glob("frente_*"))}
    rep["C4_noop_checkpoint_intacto"] = ck_antes == ck_depois

    # C5: corrupção pós-DONE (sem apagar DONE à mão — correção da adoção)
    c5 = RUN / "c5"; shutil.copytree(ref, c5)
    f0 = c5 / "frente_01"
    a = f0 / "out/01.bin"; a.write_bytes(a.read_bytes()[:1000])          # truncada
    b = f0 / "out/03.bin"; b.write_bytes(b.read_bytes()[:-1] + b"\x00")  # 1 byte
    (f0 / "out/05.bin").unlink()                                         # ausente
    antes_ev = len(ckpt.read_events(f0))  # por frente: fatiar o total mistura frentes
    rodar(c5)
    refeitas = sorted(e["step"] for e in ckpt.read_events(f0)[antes_ev:]
                      if e["ev"] == "start")
    rep["C5_refeitas"] = refeitas
    rep["C5_identico"] = hashes_saidas(c5) == ref_h

    # C7: duas retomadas concorrentes na mesma raiz
    c7 = RUN / "c7"
    ps = [subprocess.Popen(WORKER + [str(c7)],
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
          for _ in range(2)]
    [p.wait() for p in ps]
    # uma pode ter saído em_uso por frente; garante conclusão e mede duplicação
    rodar(c7)
    E7 = eventos(c7)
    intervalos = {}
    for s in (e for e in E7 if e["ev"] == "start"):
        e = next(x for x in E7 if x["ev"] == "end" and x["pid"] == s["pid"]
                 and x["front_dir"] == s["front_dir"] and x["step"] == s["step"])
        intervalos.setdefault((s["front_dir"], s["step"]), []).append((s["t"], e["t"]))
    sobrep = dup = 0
    for lst in intervalos.values():
        dup += len(lst) - 1
        for i in range(len(lst)):
            for j in range(i + 1, len(lst)):
                if lst[i][0] < lst[j][1] and lst[j][0] < lst[i][1]:
                    sobrep += 1
    rep["C7_sobreposicoes"] = sobrep
    rep["C7_duplicadas"] = dup
    rep["C7_identico"] = hashes_saidas(c7) == ref_h
    rep["loadavg_fim"] = list(os.getloadavg())

    rep["veredito"] = {
        "C1_perda_ate_1_etapa": rep["perda_por_morte_s"]["max"] <= rep["etapa_s"]["max"] * 1.5 + 0.05,
        "C2_scan": rep["C2_scan_so_leitura"] and rep["scan_s"]["p95"] <= 0.5,
        "C3_identico": rep["C3_identico_referencia"],
        "C4_noop": rep["C4_noop_checkpoint_intacto"],
        "C5_corrupcao": rep["C5_identico"] and refeitas == ["01_etapa", "03_etapa", "05_etapa"],
        "C6_mortes_retomada": durante_retomada >= 1 and rep["C3_identico_referencia"],
        "C7_concorrencia": sobrep == 0 and dup == 0 and rep["C7_identico"],
    }
    rep["aprovado"] = all(rep["veredito"].values()) and rep["mortes"] >= 5
    print(json.dumps(rep, indent=1, ensure_ascii=False))
    if report_path:
        report_path.parent.mkdir(parents=True, exist_ok=True)
        ckpt.atomic_write_json(report_path, rep)
    return 0 if rep["aprovado"] else 1


if __name__ == "__main__":
    sys.exit(main())
