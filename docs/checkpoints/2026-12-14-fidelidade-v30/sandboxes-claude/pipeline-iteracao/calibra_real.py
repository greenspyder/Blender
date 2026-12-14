#!/usr/bin/env python3
"""Calibração do pacote (folha + comparador STUB) — critérios C1–C5.

Defeito injetado = esfera centrada na superfície de uma cápsula, diâmetro d px (câmera
ortográfica => tamanho exato). Categoria definida pelo passe de ID do candidato:
  borda = a pegada do defeito encosta no fundo (altera silhueta);
  pele  = pegada inteira sobre o corpo (pele-sobre-pele).
"Entregue" (C3) = discrepância VISÍVEL que sobrepõe a pegada (±2 px), está no top-5 do
par e tem recorte ampliado na folha.
"""
import json, math, random, shutil, sys, tempfile
from multiprocessing import Pool
from pathlib import Path

import cv2, numpy as np

ROOT = Path(__file__).resolve().parent / "pipeline_sandbox"; sys.path.insert(0, str(ROOT)); sys.path.insert(0, str(Path(__file__).resolve().parent))
from scene import mannequin as M  # noqa: E402
from compare import package, verdict
import comparador_real  # noqa: E402

OUT = Path(__file__).resolve().parent / "calibracao_real"
SIZES = [1, 2, 3, 4, 5, 6, 8, 10, 12, 16]
N_PER = 24
PRIMS = ["tronco", "cabeca", "braco_d", "braco_e", "antebraco_d", "antebraco_e", "coxa_d", "coxa_e",
         "canela_d", "canela_e", "quadril", "ombros"]


def _save(d: Path, name, rgb, idp):
    p = d / f"{name}.png"; cv2.imwrite(str(p), cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR))
    q = d / f"{name}.id.png"; cv2.imwrite(str(q), idp)
    return {"image": str(p), "id": str(q)}


def _package(tmp: Path, ref, cand, view, use_id=False):
    man = {"package_id": "cal", "comparator": "comparador_real:compare_real", "usar_id": use_id,
           "vistas": [view], "referencia": {view: ref}, "variantes": {"cand": {view: cand}}, "top_k": 5}
    return package.build(man, tmp / ("pk_id" if use_id else "pk"))


def trial(args):
    size, cat, seed = args
    rng = random.Random(seed)
    tmp = Path(tempfile.mkdtemp(prefix="cal_"))
    try:
        for attempt in range(60):
            pose = rng.choice(list(M.POSES)); view = rng.choice(list(M.VIEWS)); prim = rng.choice(PRIMS)
            yaw, el = M.VIEWS[view]
            scene = {"pose": M.POSES[pose]}
            # direção de câmera para mirar a categoria (a classificação final vem do passe de ID)
            t = rng.uniform(0.15, 0.85); around = rng.uniform(0, 360)
            c, nrm = M.surface_point(scene, prim, t, around)
            cam = -np.array([math.sin(math.radians(yaw)), 0.0, math.cos(math.radians(yaw))])
            facing = float(nrm @ -cam)
            if cat == "pele" and facing < 0.5:
                continue
            if cat == "borda" and abs(facing) > 0.35:
                continue
            r = size * M.pixel_size() / 2
            cand_scene = {**scene, "defects": [{"center": c.tolist(), "radius": r}]}
            rgb_c, id_c, names = M.render(cand_scene, {"yaw": yaw, "elev": el})
            did = max(names)                                     # último id = defeito
            foot = id_c == did
            if not foot.any():
                continue
            touches_bg = (cv2.dilate(foot.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0) & (id_c == 0)
            got = "borda" if touches_bg.any() else "pele"
            if got != cat:
                continue
            rgb_r, id_r, _ = M.render(scene, {"yaw": yaw, "elev": el})
            ref = _save(tmp, "ref", rgb_r, id_r); cand = _save(tmp, "cand", rgb_c, id_c)
            rep = _package(tmp, ref, cand, view)
            pair = rep["pares"][f"cand/{view}"]
            ys, xs = np.nonzero(foot); fb = [int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1]
            crops = {c["nome"] for c in rep["recortes"] if c["par"] == f"cand/{view}"}
            hits = [(i, d) for i, d in enumerate(pair["discrepancies"]) if package._overlap(d["bbox"], fb, 2)]
            delivered = any(d["visibilidade"] == "visivel" and i < 5 and d["nome"] in crops for i, d in hits)
            any_hit = bool(hits)
            extra = [d for d in pair["discrepancies"] if not package._overlap(d["bbox"], fb, 2)]
            rep_id = _package(tmp, ref, cand, view, use_id=True)
            pid = rep_id["pares"][f"cand/{view}"]
            lab = [d["tipo"] for i, d in hits]
            lab_id = [d["tipo"] for d in pid["discrepancies"] if package._overlap(d["bbox"], fb, 2)]
            return {"size": size, "cat": cat, "pose": pose, "view": view, "prim": prim,
                    "foot_px": int(foot.sum()), "delivered": delivered, "any_hit": any_hit,
                    "peak": max((d["peak_max_local"] for _, d in hits), default=0.0),
                    "extra_regions": len(extra), "tipos": lab, "tipos_com_id": lab_id}
        return {"size": size, "cat": cat, "invalid": True}
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def fp_pair(args):
    pose, view, el, pan, align = args
    yaw, _ = M.VIEWS[view]
    a, _, _ = M.render({"pose": M.POSES[pose]}, {"yaw": yaw, "elev": el})
    b, _, _ = M.render({"pose": M.POSES[pose]}, {"yaw": yaw, "elev": el, "pan_px": [pan, pan * 0.5]})
    if pan == 0 and align:
        tmp = Path(tempfile.mkdtemp(prefix="fp_"))
        try:   # pacote inteiro, como em produção
            rep = _package(tmp, _save(tmp, "ref", a, a[..., 0] * 0), _save(tmp, "cand", b, b[..., 0] * 0), view)
            ds = rep["pares"][f"cand/{view}"]["discrepancies"]
        finally:
            shutil.rmtree(tmp, ignore_errors=True)
    else:
        ds = comparador_real.compare_real(b, a)["discrepancies"]
    return {"pose": pose, "view": view, "el": el, "pan": pan, "align": align, "identicos_bytes": bool((a == b).all()),
            "visiveis": sum(d["visibilidade"] == "visivel" for d in ds), "limiar": sum(d["visibilidade"] == "limiar" for d in ds)}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    res = {}
    with Pool(2) as pool:
        # ---- C1: pares idênticos (5 poses × 4 vistas × 2 elevações = 40)
        jobs = [(p, v, el, 0.0, True) for p in M.POSES for v in M.VIEWS for el in (5.0, 15.0)]
        fp = pool.map(fp_pair, jobs)
        res["C1"] = {"pares": len(fp), "bytes_identicos": sum(f["identicos_bytes"] for f in fp),
                     "discrepancias": sum(f["visiveis"] + f["limiar"] for f in fp)}
        # ---- informativo: jitter subpixel de câmera, com e sem alinhamento
        jit = [(p, v, 5.0, pan, al) for p in M.POSES for v in M.VIEWS for pan in (0.25, 0.5) for al in (True, False)]
        fj = pool.map(fp_pair, jit)
        res["jitter_subpixel"] = {f"pan{pan}_alinhar{al}": {"pares": n, "pares_com_visivel": k, "pares_com_limiar": l}
                                  for pan in (0.25, 0.5) for al in (True, False)
                                  for n, k, l in [(sum(1 for f in fj if f["pan"] == pan and f["align"] == al),
                                                   sum(1 for f in fj if f["pan"] == pan and f["align"] == al and f["visiveis"]),
                                                   sum(1 for f in fj if f["pan"] == pan and f["align"] == al and f["limiar"]))]}
        print(json.dumps({k: res[k] for k in ("C1", "jitter_subpixel")}, indent=1), flush=True)
        # ---- C2: defeitos injetados
        tj = [(s, c, 1000 * s + (0 if c == "borda" else 500) + i) for s in SIZES for c in ("borda", "pele") for i in range(N_PER)]
        T = pool.map(trial, tj, chunksize=4)
    (OUT / "tentativas.json").write_text(json.dumps(T, indent=0))
    table = {}
    for cat in ("borda", "pele"):
        for s in SIZES:
            v = [t for t in T if t["size"] == s and t["cat"] == cat and not t.get("invalid")]
            table.setdefault(cat, {})[s] = {
                "n": len(v), "entregue": sum(t["delivered"] for t in v),
                "taxa": sum(t["delivered"] for t in v) / max(len(v), 1),
                "qualquer_regiao": sum(t["any_hit"] for t in v),
                "regioes_extras": sum(t["extra_regions"] for t in v),
                "pico_mediano": float(np.median([t["peak"] for t in v])) if v else None,
                "rotulo_sombreamento_sem_id": sum("sombreamento" in t["tipos"] for t in v),
                "rotulo_volume_interno_com_id": sum("volume_interno" in t["tipos_com_id"] for t in v)}
    res["C2_tabela"] = table
    dmin = {}
    for cat in table:
        ok = [s for s in SIZES if table[cat][s]["n"] >= 20 and all(table[cat][x]["taxa"] >= 0.95 for x in SIZES if x >= s)]
        dmin[cat] = min(ok) if ok else None
    res["C2_menor_defeito_confiavel_px"] = dmin
    res["invalidas"] = sum(1 for t in T if t.get("invalid"))

    # ---- C4/C5 no pacote de demonstração + C6 veredito
    demo = json.loads((ROOT / "results" / "demo_pacote" / "relatorio.json").read_text())
    res["C4"] = {"sem_referencia_declaradas": demo["sem_referencia"],
                 "todas_declaradas": all(demo["pares"][k].get("aviso") for k in demo["sem_referencia"])}
    res["C5"] = {"escalas": demo["escala_celulas"]}
    res["C6"] = c6_test()
    v = {"C1": res["C1"]["discrepancias"] == 0 and res["C1"]["pares"] >= 40,
         "C2_meta_borda_<=6px": dmin["borda"] is not None and dmin["borda"] <= 6,
         "C4": res["C4"]["todas_declaradas"] and len(res["C4"]["sem_referencia_declaradas"]) == 2,
         "C5": len(res["C5"]["escalas"]) == 1, "C6": res["C6"]["ok"]}
    res["veredito"] = v
    (ROOT / "results" / "calibration_report.json").write_text(json.dumps(res, indent=1))
    print(json.dumps({k: res[k] for k in ("C2_menor_defeito_confiavel_px", "invalidas", "C4", "C5", "C6", "veredito")}, indent=1))
    for cat in table:
        print(cat, {s: f"{t['entregue']}/{t['n']}" for s, t in table[cat].items()})


def c6_test():
    """A frente seguinte lê o veredito e só revisa o que mudou ou não foi aprovado."""
    d = ROOT / "results" / "demo_pacote"
    rep = json.loads((d / "relatorio.json").read_text())
    v = verdict.load(d / "veredito.json")
    for view, per in v["vistas"].items():                    # julgamento humano simulado
        for variant, e in per.items():
            if e["sugestao_auto"] == "reprovar":
                e["status"] = "reprovado"; e["notas"] = "ver discrepâncias"
            elif e["sugestao_auto"] in ("aprovar", "revisar"):
                e["status"] = "aprovado"
    v["autor"] = "humano (simulado no teste)"; v["proxima_acao"] = "corrigir coxa_e (regressão em depois)"
    verdict.save(d / "veredito_julgado.json", v)
    v2 = verdict.load(d / "veredito_julgado.json")
    rep2 = json.loads(json.dumps(rep))
    rep2["pares"]["depois/lado"]["imagem_sha256"] = "0" * 64           # simula novo render de uma vista aprovada
    todo = verdict.to_review(v2, rep2)
    approved_unchanged = [(e["variante"], e["vista"]) for e in rep2["pares"].values()
                          if v2["vistas"][e["vista"]][e["variante"]]["status"] == "aprovado"
                          and e["imagem_sha256"] == v2["vistas"][e["vista"]][e["variante"]]["imagem_sha256"]]
    skipped_ok = all((var, vw) not in [(a, b) for a, b, _ in todo] for var, vw in approved_unchanged)
    changed = ("depois", "lado") in [(a, b) for a, b, _ in todo]
    bad = False
    try:
        x = json.loads(json.dumps(v2)); x["proxima_acao"] = ""; verdict.validate(x)
    except AssertionError:
        bad = True
    return {"ok": skipped_ok and changed and bad and len(approved_unchanged) > 0,
            "a_revisar": todo, "herdadas_sem_reauditar": approved_unchanged,
            "rejeita_reprovado_sem_proxima_acao": bad}


if __name__ == "__main__":
    main()
