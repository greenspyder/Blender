#!/usr/bin/env python3
"""Teste de caos do módulo A (critérios A1–A7 em ACCEPTANCE.md).

60 s contínuos desde o início: o supervisor mata o trabalhador com SIGKILL em
instantes aleatórios (uniforme 0,3–2,5 s após cada (re)início) e o reinicia na hora.
Quando um ciclo (6 frentes × 8 etapas) termina dentro dos 60 s, ele é verificado contra
a referência e um novo ciclo começa num diretório limpo — a carga continua 6×8 e o caos
continua por 60 s. Depois dos 60 s, o ciclo corrente termina sem mortes.
"""
import json, os, random, shutil, signal, statistics, subprocess, sys, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
WORKER = [sys.executable, str(HERE / "chaos_worker.py")]
RUN = ROOT / "runs" / "chaos"
CHAOS_S = 60.0
rng = random.Random(20261214)


def read_events(p):
    if not p.exists():
        return []
    return [json.loads(l) for l in p.read_text().splitlines() if l.strip()]


def out_hashes(root: Path):
    import hashlib
    res = {}
    for f in sorted(root.glob("frente_*/out/*")):
        res[str(f.relative_to(root))] = hashlib.sha256(f.read_bytes()).hexdigest()
    return res


def run_worker(root, ev):
    return subprocess.run(WORKER + [str(root), str(ev)], check=True)


def pct(xs, q):
    xs = sorted(xs)
    if not xs:
        return float("nan")
    k = min(len(xs) - 1, max(0, int(round(q / 100 * (len(xs) - 1)))))
    return xs[k]


def main():
    shutil.rmtree(RUN, ignore_errors=True); RUN.mkdir(parents=True)
    report = {"loadavg_inicio": os.getloadavg()}

    # ---- referência (sem mortes)
    ref = RUN / "ref"; ref_ev = RUN / "ref_events.jsonl"
    t0 = time.time(); run_worker(ref, ref_ev); report["ref_wall_s"] = time.time() - t0
    ref_h = out_hashes(ref)
    durs = [e["dur"] for e in read_events(ref_ev) if e["ev"] == "end"]
    max_step = max(durs)
    report["etapa_dur_s"] = {"min": min(durs), "med": statistics.median(durs), "max": max_step}
    print("referência ok", report["etapa_dur_s"], flush=True)

    # ---- caos
    ev = RUN / "chaos_events.jsonl"
    kills, cycles = [], []
    t_start = time.time(); cyc = 0; cdir = RUN / f"ciclo_{cyc:02d}"
    while True:
        chaos_on = time.time() - t_start < CHAOS_S
        p = subprocess.Popen(WORKER + [str(cdir), str(ev)])
        if chaos_on:
            delay = rng.uniform(0.3, 2.5)
            try:
                p.wait(timeout=delay); done = True
            except subprocess.TimeoutExpired:
                tk = time.time(); p.send_signal(signal.SIGKILL); p.wait()
                kills.append({"t": tk, "pid": p.pid, "ciclo": cyc}); done = False
        else:
            p.wait(); done = True
        if done:
            ok = out_hashes(cdir) == ref_h
            cycles.append({"ciclo": cyc, "identico_a_referencia": ok, "t_fim": time.time() - t_start})
            print(f"ciclo {cyc} concluído em t={time.time()-t_start:.1f}s idêntico={ok}", flush=True)
            if time.time() - t_start >= CHAOS_S:
                break
            cyc += 1; cdir = RUN / f"ciclo_{cyc:02d}"
    report["caos_total_s"] = time.time() - t_start
    report["mortes"] = len(kills)
    report["ciclos"] = cycles

    # ---- métricas por morte
    E = read_events(ev)
    starts = [e for e in E if e["ev"] == "start"]
    ends = {(e["pid"], e["front"], e["step"]): e for e in E if e["ev"] == "end"}
    plan = [e for e in E if e["ev"] == "plan_ready"]
    lost, ret, down, in_resume = [], [], [], 0
    kill_ts = [k["t"] for k in kills]
    for k in kills:
        mine = [s for s in starts if s["pid"] == k["pid"] and s["t"] < k["t"]]
        open_ = [s for s in mine if (s["pid"], s["front"], s["step"]) not in ends]
        l = (k["t"] - open_[-1]["t"]) if open_ else 0.0
        # ACCEPTANCE A6: "durante a própria retomada (varredura/plano/1ª etapa)":
        # morte antes do fim da 1ª etapa desta vida do processo.
        first_end = min((ends[(s["pid"], s["front"], s["step"])]["t"] for s in mine
                         if (s["pid"], s["front"], s["step"]) in ends), default=float("inf"))
        if not mine or k["t"] < first_end:
            in_resume += 1
        lost.append(l)
        # primeira etapa iniciada depois da morte que sobreviveu pelo menos `l` segundos
        tr = None
        for s in starts:
            if s["t"] <= k["t"]:
                continue
            e = ends.get((s["pid"], s["front"], s["step"]))
            nk = min([t for t in kill_ts if t > s["t"]], default=float("inf"))
            alive_until = e["t"] if e else nk
            if alive_until - s["t"] >= l or e:
                tr = s["t"] + l - k["t"]; down.append(s["t"] - k["t"]); break
        if tr is not None:
            ret.append(tr)
    report["perda_por_morte_s"] = {"media": statistics.mean(lost), "p95": pct(lost, 95), "max": max(lost)}
    report["perda_total_s"] = sum(lost)
    report["varredura_plano_s"] = {"p50": pct([p["scan_s"] for p in plan], 50),
                                   "p95": pct([p["scan_s"] for p in plan], 95),
                                   "max": max(p["scan_s"] for p in plan)}
    report["subida_ate_1a_etapa_s"] = {"p50": pct(down, 50), "p95": pct(down, 95)}
    report["tempo_para_voltar_ao_ponto_s"] = {"p50": pct(ret, 50), "p95": pct(ret, 95), "max": max(ret)}
    report["mortes_durante_retomada"] = in_resume
    work = sum(e["dur"] for e in E if e["ev"] == "end")
    report["trabalho_util_vs_refeito"] = {"util_s": work, "refeito_s": sum(lost)}

    # ---- A4: retomada sobre frentes concluídas
    ev4 = RUN / "a4_events.jsonl"; run_worker(RUN / "ciclo_00", ev4); run_worker(RUN / "ciclo_00", ev4)
    report["A4_etapas_executadas"] = sum(1 for e in read_events(ev4) if e["ev"] == "start")

    # ---- A5: corrupção depois do registro
    c5 = RUN / "a5"; shutil.copytree(ref, c5)
    f0 = c5 / "frente_02"
    (f0 / "DONE").unlink()
    ck = json.loads((f0 / "checkpoint.json").read_text()); ck["status"] = "running"
    (f0 / "checkpoint.json").write_text(json.dumps(ck))
    a = f0 / "out/antes_frente.png"; a.write_bytes(a.read_bytes()[: len(a.read_bytes()) // 2])  # truncado
    b = f0 / "out/depois_lado.png"; b.write_bytes(b.read_bytes()[:-1] + b"\x00")              # 1 byte trocado
    (f0 / "out/antes_costas.png").unlink()                                                     # sumiu
    ev5 = RUN / "a5_events.jsonl"; run_worker(c5, ev5)
    re5 = sorted(e["step"] for e in read_events(ev5) if e["ev"] == "start")
    report["A5_refeitas"] = re5
    report["A5_identico"] = out_hashes(c5) == ref_h

    # ---- A7: duas retomadas concorrentes
    c7 = RUN / "a7"; ev7 = RUN / "a7_events.jsonl"
    ps = [subprocess.Popen(WORKER + [str(c7), str(ev7)]) for _ in range(2)]
    [p.wait() for p in ps]
    E7 = read_events(ev7)
    iv = {}
    for s in (e for e in E7 if e["ev"] == "start"):
        e = next(x for x in E7 if x["ev"] == "end" and x["pid"] == s["pid"] and x["front"] == s["front"] and x["step"] == s["step"])
        iv.setdefault((s["front"], s["step"]), []).append((s["t"], e["t"], s["pid"]))
    overl = 0; dup = 0
    for k, lst in iv.items():
        dup += len(lst) - 1
        for i in range(len(lst)):
            for j in range(i + 1, len(lst)):
                if lst[i][0] < lst[j][1] and lst[j][0] < lst[i][1]:
                    overl += 1
    report["A7_sobreposicoes"] = overl; report["A7_execucoes_duplicadas"] = dup
    report["A7_identico"] = out_hashes(c7) == ref_h
    report["A7_pids"] = sorted({e["pid"] for e in E7 if e["ev"] == "start"})
    report["loadavg_fim"] = os.getloadavg()

    # ---- veredito
    v = {}
    v["A1"] = report["perda_por_morte_s"]["max"] <= max_step * 1.10
    v["A2a"] = report["varredura_plano_s"]["p95"] <= 0.5
    v["A2b"] = report["tempo_para_voltar_ao_ponto_s"]["p95"] <= max_step + 1.0
    v["A3"] = all(c["identico_a_referencia"] for c in cycles)
    v["A4"] = report["A4_etapas_executadas"] == 0
    v["A5"] = report["A5_identico"] and len(re5) == 3
    v["A6"] = in_resume >= 1 and v["A3"]
    v["A7"] = overl == 0 and report["A7_identico"]
    report["limites"] = {"A1_max_perda_s": max_step * 1.10, "A2b_p95_s": max_step + 1.0}
    report["veredito"] = v
    (ROOT / "results").mkdir(exist_ok=True)
    (ROOT / "results" / "chaos_report.json").write_text(json.dumps(report, indent=1))
    print(json.dumps(report, indent=1))


if __name__ == "__main__":
    main()
