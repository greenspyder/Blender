#!/usr/bin/env python3
"""Benchmark e testes da fila (critérios B1–B7). Rodar em janela exclusiva."""
import json, os, shutil, statistics, subprocess, sys, threading, time
from pathlib import Path

HERE = Path(__file__).resolve().parent; ROOT = HERE.parent
sys.path.insert(0, str(ROOT))
from renderq import client  # noqa: E402
from scene.mannequin import POSES, VIEWS  # noqa: E402  (só para montar a carga)

RUN = ROOT / "runs" / "queue"
PY = sys.executable
VIEW_LIST = list(VIEWS.items())


def engine_cmd(project, cold):
    return [PY, str(ROOT / "engine" / "engine_sim.py"), "--project", str(project), "--cold-start", str(cold)]


def workload(n_fronts=20):
    """20 frentes × 4 pedidos; o 4º de cada frente é um render de referência compartilhado (20 %)."""
    poses = list(POSES)
    W = []
    for f in range(n_fronts):
        fr = f"frente_{f:02d}"
        human = f < 3
        sc = {"pose": POSES[poses[f % len(poses)]], "segment_scale": {"coxa_e": round(1 + 0.01 * f, 3)}}
        for k in range(3):
            yaw, el = VIEW_LIST[k][1]
            W.append(dict(front=fr, scene=sc, camera={"yaw": yaw, "elev": el}, priority=50, awaiting_human=human))
        yaw, el = VIEW_LIST[f % 4][1]
        W.append(dict(front=fr, scene={"pose": POSES["idle"]}, camera={"yaw": yaw, "elev": el},
                      priority=50, awaiting_human=human, ref=True))
    return W


def pct(xs, q):
    xs = sorted(xs); k = min(len(xs) - 1, max(0, int(round(q / 100 * (len(xs) - 1))))); return xs[k]


def lock_overlaps(project):
    L = [json.loads(l) for l in (Path(project) / "lock_log.jsonl").read_text().splitlines()]
    L.sort(key=lambda x: x["t_acquire"])
    return sum(1 for a, b in zip(L, L[1:]) if b["t_acquire"] < a["t_release"]), len(L)


# ------------------------------------------------------------------ fila
def run_queue(tag, W, cold, extra=None):
    d = RUN / tag; shutil.rmtree(d, ignore_errors=True); spool = d / "spool"; proj = d / "proj"
    t0 = time.time()
    dm = subprocess.Popen([PY, str(ROOT / "renderq" / "queue.py"), "--spool", str(spool),
                           "--engine", " ".join(engine_cmd(proj, cold)), "--idle-exit", "3"])
    ids = []
    for w in W:
        ids.append((client.submit(spool, w["front"], w["scene"], w["camera"], priority=w["priority"],
                                  awaiting_human=w["awaiting_human"], supersede_key=w.get("sk")), w))
    if extra:
        extra(spool, ids)
    res = {rid: client.wait(spool, rid) for rid, _ in ids}
    t_end = max(r["t_done"] for r in res.values())
    (spool / "STOP").touch(); dm.wait()
    stats = json.loads((spool / "daemon_stats.json").read_text())
    return d, spool, proj, ids, res, t0, t_end, stats


# ------------------------------------------------------------------ informal
def run_informal(tag, W, cold):
    d = RUN / tag; shutil.rmtree(d, ignore_errors=True); proj = d / "proj"; out = d / "out"
    out.mkdir(parents=True)
    by_front = {}
    for w in W:
        by_front.setdefault(w["front"], []).append(w)
    recs = []; lock = threading.Lock()
    t0 = time.time()

    def front(fr, ws):
        p = subprocess.Popen(engine_cmd(proj, cold), stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, bufsize=1)
        ready = json.loads(p.stdout.readline())
        for i, w in enumerate(ws):
            msg = {"op": "render", "id": f"{fr}-{i}", "scene": w["scene"], "camera": w["camera"],
                   "resolution": 256, "out": str(out / f"{fr}-{i}.png")}
            p.stdin.write(json.dumps(msg) + "\n"); p.stdin.flush()
            r = json.loads(p.stdout.readline()); r["t_done"] = time.time()
            r["front"] = fr; r["awaiting_human"] = w["awaiting_human"]; r["cold"] = ready["cold_start_s"]
            r["lock_wait"] = ready["lock_wait_s"]
            with lock:
                recs.append(r)
        p.stdin.write('{"op":"quit"}\n'); p.stdin.flush(); p.wait()

    th = [threading.Thread(target=front, args=(fr, ws)) for fr, ws in by_front.items()]
    [t.start() for t in th]; [t.join() for t in th]
    t_end = max(r["t_done"] for r in recs)
    return d, proj, recs, t0, t_end


def summarize_queue(res, t0, t_end, stats):
    done = [r for r in res.values() if not r.get("cancelled")]
    waits = [r["t_done"] - r["t_submit"] - (r["render_s"] or 0) for r in done]
    hum = [r["t_done"] - r["t_submit"] - (r["render_s"] or 0) for r in done if r["awaiting_human"]]
    nor = [r["t_done"] - r["t_submit"] - (r["render_s"] or 0) for r in done if not r["awaiting_human"]]
    mk = t_end - t0
    rs = stats["render_s"]; cs = stats["cold_start_s"]
    return {"makespan_s": mk, "vazao_pedidos_por_s": len(done) / mk, "pedidos": len(done),
            "renders_reais": stats["renders"], "cache_hits": stats["cache_hits"], "coalescidos": stats["coalesced"],
            "espera_p50_s": pct(waits, 50), "espera_p95_s": pct(waits, 95),
            "espera_humano_p95_s": pct(hum, 95) if hum else None, "espera_normal_p95_s": pct(nor, 95),
            "onde_o_tempo_vai_s": {"partida_a_frio": cs, "render": rs,
                                   "sobrecarga_fila_png_ociosidade": mk - cs - rs},
            "partidas_a_frio": stats["cold_starts"]}


def summarize_informal(recs, t0, t_end):
    waits = [r["t_done"] - t0 - r["render_s"] for r in recs]
    hum = [r["t_done"] - t0 - r["render_s"] for r in recs if r["awaiting_human"]]
    nor = [r["t_done"] - t0 - r["render_s"] for r in recs if not r["awaiting_human"]]
    fronts = {r["front"]: r for r in recs}
    mk = t_end - t0
    rs = sum(r["render_s"] for r in recs); cs = sum(r["cold"] for r in fronts.values())
    return {"makespan_s": mk, "vazao_pedidos_por_s": len(recs) / mk, "pedidos": len(recs), "renders_reais": len(recs),
            "espera_p50_s": pct(waits, 50), "espera_p95_s": pct(waits, 95),
            "espera_humano_p95_s": pct(hum, 95), "espera_normal_p95_s": pct(nor, 95),
            "onde_o_tempo_vai_s": {"partida_a_frio": cs, "render": rs, "sobrecarga_processos_lock": mk - cs - rs},
            "partidas_a_frio": len(fronts)}


def main():
    RUN.mkdir(parents=True, exist_ok=True)
    rep = {"loadavg_inicio": os.getloadavg(), "nota": "motor sintético; partida a frio SIMULADA"}
    W = workload()

    # ---------- carga principal, cold 1.5 (critérios) e 0.3 (informativo)
    for cold in (1.5, 0.3):
        time.sleep(3)   # deixa a máquina assentar entre medições
        d, spool, proj, ids, res, t0, t_end, stats = run_queue(f"fila_cold{cold}", W, cold)
        sq = summarize_queue(res, t0, t_end, stats); sq["B1_sobreposicoes_lock"], sq["posses_lock"] = lock_overlaps(proj)
        sq["loadavg"] = os.getloadavg()
        time.sleep(3)
        d2, proj2, recs, t0i, t_endi = run_informal(f"informal_cold{cold}", W, cold)
        si = summarize_informal(recs, t0i, t_endi); si["B1_sobreposicoes_lock"], si["posses_lock"] = lock_overlaps(proj2)
        si["loadavg"] = os.getloadavg()
        rep[f"cold_{cold}"] = {"fila": sq, "informal": si, "razao_makespan": sq["makespan_s"] / si["makespan_s"]}
        print(json.dumps(rep[f"cold_{cold}"], indent=1), flush=True)
        if cold == 1.5:
            # B5 dedup: cada chave de referência renderizada exatamente 1 vez, mesmo hash para todos
            refs = [(rid, w) for rid, w in ids if w.get("ref")]
            by_key = {}
            for rid, w in refs:
                r = res[rid]; by_key.setdefault(r["key"], []).append(r)
            real = {k: sum(1 for r in v if not r["cache_hit"] and not r["coalesced_with"]) for k, v in by_key.items()}
            same = all(len({r["sha256"] for r in v}) == 1 for v in by_key.values())
            # ressubmissão posterior => cache hit
            (spool / "STOP").unlink(missing_ok=True)
            dm = subprocess.Popen([PY, str(ROOT / "renderq" / "queue.py"), "--spool", str(spool),
                                   "--engine", " ".join(engine_cmd(proj, cold)), "--idle-exit", "2"])
            rid2 = client.submit(spool, "frente_99", refs[0][1]["scene"], refs[0][1]["camera"])
            r2 = client.wait(spool, rid2); dm.wait()
            rep["B5"] = {"chaves_ref": len(by_key), "pedidos_ref": len(refs), "renders_reais_por_chave": real,
                         "hash_unico_por_chave": same, "ressubmissao_cache_hit": r2["cache_hit"],
                         "ressubmissao_mesmo_hash": r2["sha256"] == res[refs[0][0]]["sha256"]}
            rep["B7_metricas_completas"] = all(all(k in r for k in ("queue_s", "render_s", "sha256", "t_submit", "t_done"))
                                               for r in res.values())

    # ---------- B3 inundação
    time.sleep(3)
    F = [dict(front="inundadora", scene={"pose": POSES["tpose"]}, camera={"yaw": float(9 * i), "elev": 5.0},
              priority=80, awaiting_human=False) for i in range(40)]
    L = [dict(front=f"baixa_{i:02d}", scene={"pose": POSES["apose"], "segment_scale": {"tronco": 1 + 0.01 * i}},
              camera={"yaw": 0.0, "elev": 5.0}, priority=10, awaiting_human=False) for i in range(19)]
    d, spool, proj, ids, res, t0, t_end, stats = run_queue("inundacao", F + L, 1.5)
    fl = sorted(r["t_done"] for r in res.values() if r["front"] == "inundadora")
    lo = [r["t_done"] for r in res.values() if r["front"] != "inundadora"]
    rep["B3"] = {"ultimo_baixa_t": max(lo) - t0, "inundadora_60pct_t": fl[23] - t0, "inundadora_fim_t": fl[-1] - t0,
                 "espera_max_baixa_s": max(r["queue_s"] for r in res.values() if r["front"] != "inundadora")}

    # ---------- B4 cancelamento
    time.sleep(3)
    C = [dict(front=f"c{i:02d}", scene={"pose": POSES["idle"], "segment_scale": {"cabeca": 1 + 0.01 * i}},
              camera={"yaw": 45.0, "elev": 5.0}, priority=50 if i < 16 else 5, awaiting_human=False, sk=f"slot{i}")
         for i in range(20)]
    late = {}

    def extra(spool, ids):
        for rid, w in ids[:6]:
            client.cancel(spool, rid)                       # cancelados logo após submeter
        for rid, w in ids[6:10]:                            # frente mudou de ideia: pedido novo no mesmo slot
            nw = dict(w); nw["scene"] = {"pose": POSES["reach"]}
            nid = client.submit(spool, w["front"], nw["scene"], w["camera"], supersede_key=w["sk"])
            ids.append((nid, nw))
        time.sleep(2.5)
        for rid, w in ids[16:18]:                           # cancelamento tardio, fundo da fila
            client.cancel(spool, rid); late[rid] = time.time()

    d, spool, proj, ids, res, t0, t_end, stats = run_queue("cancelamento", C, 1.5, extra)
    cancelled_ids = {rid for rid, _ in ids[:10]} | set(late)
    rendered_cancelled = [rid for rid in cancelled_ids if not res[rid].get("cancelled")]
    others = [rid for rid, _ in ids if rid not in cancelled_ids]
    rep["B4"] = {"cancelados_ou_obsoletos": len(cancelled_ids), "renderizados_mesmo_cancelados": rendered_cancelled,
                 "demais_concluidos": sum(1 for rid in others if res[rid].get("ok")), "demais_total": len(others),
                 "motivos": sorted({res[r].get("reason", "") for r in cancelled_ids})}
    rep["loadavg_fim"] = os.getloadavg()

    c = rep["cold_1.5"]
    v = {"B1": c["fila"]["B1_sobreposicoes_lock"] == 0 and c["informal"]["B1_sobreposicoes_lock"] == 0,
         "B2": c["fila"]["espera_humano_p95_s"] <= 0.25 * c["fila"]["espera_normal_p95_s"],
         "B3": rep["B3"]["ultimo_baixa_t"] < rep["B3"]["inundadora_60pct_t"],
         "B4": not rendered_cancelled and rep["B4"]["demais_concluidos"] == rep["B4"]["demais_total"],
         "B5": all(n == 1 for n in rep["B5"]["renders_reais_por_chave"].values()) and rep["B5"]["hash_unico_por_chave"]
               and rep["B5"]["ressubmissao_cache_hit"],
         "B6": c["razao_makespan"] <= 0.60,
         "B7": rep["B7_metricas_completas"]}
    rep["veredito"] = v
    (ROOT / "results").mkdir(exist_ok=True)
    (ROOT / "results" / "queue_report.json").write_text(json.dumps(rep, indent=1))
    print(json.dumps({k: rep[k] for k in ("B3", "B4", "B5", "veredito")}, indent=1))


if __name__ == "__main__":
    main()
