#!/usr/bin/env python3
"""Testes sem Godot (contenção: frentes de corpo renderizando; não competir).

Provam a lógica: banner não polui protocolo, leitura lenta >1s sobrevive,
watchdog mata só o próprio grupo travado e retry acerta, processo alheio
recusado e vivo, fila dedup/coalesce/cache/prioridade humana, hide normativo.
NÃO provam: servidor GDScript em runtime, partida real, visual. Isso exige
janela exclusiva (medir_partida.py) — declarado, não inventado.
"""
from __future__ import annotations

import json, subprocess, sys, time
from pathlib import Path

RAIZ = Path(__file__).resolve().parent
sys.path.insert(0, str(RAIZ))
from ponte import IdentidadeNaoConfere, PonteProcesso, kill_own_group, proc_identity, scan_godot  # noqa: E402
from watchdog import Watchdog  # noqa: E402
import fila  # noqa: E402

RESULTADOS = []


def registrar(nome, ok, detalhe):
    RESULTADOS.append({"teste": nome, "ok": bool(ok), "detalhe": detalhe})
    print(("OK  " if ok else "FALHA ") + nome + " — " + str(detalhe)[:200])
    assert ok, nome


def fabrica_fake(tmp: Path, **kw):
    def build(port, marker):
        cmd = [sys.executable, str(RAIZ / "fake_engine.py"), "--port", str(port),
               "--marker", marker]
        for k, v in kw.items():
            cmd += [f"--{k.replace('_', '-')}", str(v)] if v is not True else [f"--{k.replace('_', '-')}"]
        return cmd
    return lambda: PonteProcesso(build, log_path=tmp / "fake.log",
                                 ready_timeout_s=30, io_timeout_s=30)


def rodar(tmp: Path) -> dict:
    tmp.mkdir(parents=True, exist_ok=True)
    # 1. banner no stdout não polui + resposta lenta 2.5s (> timeout velho de 1s)
    wd = Watchdog(fabrica_fake(tmp, slow=2.5), render_timeout_s=30)
    t0 = time.time()
    r = wd.execute({"op": "render", "id": "lento", "scene": {"pose": "x"},
                    "out": str(tmp / "lento.png")})
    dt = time.time() - t0
    registrar("banner_nao_polui_e_leitura_lenta", r["ok"] and dt > 2.5,
              f"ok={r['ok']} parede={dt:.2f}s attempts={r['attempts']}")
    banner_no_log = "banner que poluiria" in (tmp / "fake.log").read_text(errors="replace")
    registrar("banner_foi_para_log", banner_no_log, "stdout do motor desviado p/ arquivo")
    wd.shutdown()

    # 2. travado sem morrer -> watchdog timeout, kill próprio, restart, retry ok
    estado = tmp / "hang.state"
    estado.unlink(missing_ok=True)   # idempotente entre execuções
    wd = Watchdog(fabrica_fake(tmp, state=estado, hang_first=True),
                  render_timeout_s=2.0, max_retries=2, backoff_s=0.2)
    t0 = time.time()
    r = wd.execute({"op": "render", "id": "travado", "scene": {"pose": "y"},
                    "out": str(tmp / "travado.png")})
    dt = time.time() - t0
    kills = [e for e in wd.events if e["ev"] == "kill_proprio"]
    registrar("watchdog_timeout_kill_retry",
              r["ok"] and r["attempts"] == 2 and len(kills) == 1 and dt < 20,
              f"attempts={r['attempts']} kills={kills} parede={dt:.2f}s stats={wd.stats}")
    pid_morto = kills[0]["pid"]
    registrar("grupo_proprio_morto", proc_identity(pid_morto) is None,
              f"pid {pid_morto} fora de /proc")
    wd.shutdown()

    # 3. processo alheio: identidade errada => recusa, nenhum sinal, vivo depois
    alheio = subprocess.Popen(["sleep", "60"], start_new_session=True)
    try:
        ident = proc_identity(alheio.pid)
        falso = {"pid": alheio.pid, "pgid": alheio.pid,
                 "start_ticks": ident["start_ticks"] + 999999, "marker": "ponte-inexistente"}
        recusou = False
        try:
            kill_own_group(falso, grace_s=0.5)
        except IdentidadeNaoConfere:
            recusou = True
        registrar("nao_mata_processo_alheio", recusou and alheio.poll() is None,
                  f"recusou={recusou} alheio_vivo={alheio.poll() is None}")
    finally:
        alheio.terminate(); alheio.wait(timeout=5)

    # 4. fila: prioridade humana, dedup/coalesce, cache, hide normativo
    import shutil; shutil.rmtree(tmp / "spool", ignore_errors=True)
    spool = tmp / "spool"
    ordem = []

    def executor(msg):
        ordem.append(msg["id"])
        out = Path(msg["out"]); out.parent.mkdir(parents=True, exist_ok=True)
        out.write_bytes(b"\x89PNG-" + msg["id"].encode())
        return {"ok": True, "sha256": "x" * 64, "render_s": 0.01, "attempts": 1}

    cena = {"glb_path": None, "pose": {"animation": "titjob", "time": 0.5}}
    cam = {"yaw": 0, "elev": 5, "dist": 3}
    fila.submit(spool, "frenteA", cena, cam, priority=50, req_id="normal1")
    fila.submit(spool, "frenteB", {**cena, "pose": {"animation": "base", "time": 0}},
                cam, priority=10, awaiting_human=True, req_id="humano1")
    fila.submit(spool, "frenteC", cena, cam, priority=50, req_id="duplicado1")
    d = fila.Daemon(spool, executor, engine_version="fake-1")
    while d.step():
        pass
    registrar("prioridade_humana_primeiro", ordem[0] == "humano1", f"ordem={ordem}")
    registrar("dedup_coalesce", len(ordem) == 2 and d.stats["coalesced"] == 1,
              f"renders={ordem} stats={d.stats}")
    r_dup = fila.result(spool, "duplicado1")
    registrar("coalescido_mesma_imagem",
              r_dup["ok"] and r_dup.get("coalesced_with") == "normal1", r_dup)
    fila.submit(spool, "frenteA", cena, cam, req_id="cache1")
    d2 = fila.Daemon(spool, executor, engine_version="fake-1")
    while d2.step():
        pass
    registrar("cache_hit_sem_render", len(ordem) == 2 and d2.stats["cache_hits"] == 1,
              f"ordem={ordem} stats={d2.stats}")
    try:
        fila.submit(spool, "frenteX", {"hide_prefixes": ["body_010"]}, cam, req_id="proibido")
        hide_ok = False
    except ValueError:
        hide_ok = True
    registrar("hide_body010_proibido", hide_ok, "validar_hide recusa body_010")

    # 5. servidor GDScript: checagem estática (runtime exige janela exclusiva)
    gd = (RAIZ / "servidor" / "render_server.gd").read_text()
    registrar("servidor_cena_real_estatico",
              all(s in gd for s in ("GLTFDocument", "append_from_file", "dress_001",
                                    "panties_001", "body_010", "bone_rotations",
                                    "frame_post_draw", "rename_absolute")),
              "GLB real+pose+hide normativo+escrita atômica presentes no fonte; "
              "runtime NÃO executado sob contenção")

    # 6. varredura /proc só leitura
    gods = scan_godot()
    registrar("scan_godot_somente_leitura", isinstance(gods, list),
              f"{len(gods)} Godot(s) estrangeiro(s) vivos agora: "
              f"pids={[g['pid'] for g in gods][:12]}")
    return {"quando": time.strftime("%Y-%m-%dT%H:%M:%S%z"),
            "loadavg": Path("/proc/loadavg").read_text().split()[:3],
            "testes": RESULTADOS,
            "todos_ok": all(t["ok"] for t in RESULTADOS),
            "nao_provado_aqui": ["servidor GDScript em runtime",
                                 "partida real do projeto",
                                 "validação visual (sem roupa/V30 lado a lado)"]}


if __name__ == "__main__":
    res = rodar(RAIZ / "resultados" / "tmp_testes")
    saida = RAIZ / "resultados" / "testes_unitarios.json"
    saida.write_text(json.dumps(res, indent=1, ensure_ascii=False))
    print(json.dumps({"todos_ok": res["todos_ok"], "n": len(res["testes"])}, indent=1))
