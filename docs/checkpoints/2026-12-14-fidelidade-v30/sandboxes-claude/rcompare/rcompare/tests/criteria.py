"""Mede os critérios do README. Uso: python tests/criteria.py [pasta_trabalho]"""
from __future__ import annotations

import json
import math
import subprocess
import sys
import time
from pathlib import Path

import numpy as np
import cv2

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tests"))
import synth  # noqa: E402
from rcompare import compare_pair, compare_sequence, load_config, flip_map  # noqa: E402
from rcompare import metrics as M  # noqa: E402
from rcompare.report import write_pair_report  # noqa: E402

def main():
    W, H = 1920, 1080
    work = Path(sys.argv[1] if len(sys.argv) > 1 else ROOT / "work")
    work.mkdir(parents=True, exist_ok=True)
    R = {}

    cfg_path = work / "cfg.json"
    cfg_path.write_text(json.dumps({
        "regions": synth.regions(W, H),
        "thresholds": {
            "default": {"flip_mean": 0.03, "flip_p95": 0.15, "flip_max_local": 0.35},
            "rosto": {"flip_max_local": 0.25},
            "silhouette": {"iou_min": 0.98}},
    }, indent=2))
    cfg, digest, base = load_config(str(cfg_path))


    def save(name, img):
        p = work / name
        cv2.imwrite(str(p), img, [cv2.IMWRITE_PNG_COMPRESSION, 1])
        return p


    def pick(res, region, metric="flip"):
        s = res["regions"][region]["stats"][metric]
        return {k: round(s[k], 5) for k in M.STATS}


    ref = save("ref.png", synth.character(W, H))

    # 1) idêntica
    r = compare_pair(ref, ref, cfg, base)
    mx = max(v for reg in r["regions"].values() for st in reg["stats"].values() for k, v in st.items() if k != "pixels")
    R["identica"] = {"max_any_stat": mx, "iou": r["silhouette"]["iou"], "pass": r["pass"]}

    # 2) vinco de tamanho crescente no tronco
    R["vinco"] = []
    for length in (0, 15, 30, 60, 120, 240):
        cur = ref if length == 0 else save(f"crease_{length}.png", synth.character(W, H, crease=dict(
            x=W / 2, y=0.43 * H, length=length, width=2, angle_deg=20, darken=0.55)))
        r = compare_pair(ref, cur, cfg, base)
        R["vinco"].append({"comprimento_px": length, "tronco": pick(r, "tronco"),
                           "imagem_inteira_mean": round(r["regions"]["_imagem_inteira"]["stats"]["flip"]["mean"], 6),
                           "tronco_pass": r["regions"]["tronco"]["pass"],
                           "falhou": [c["key"] for c in r["regions"]["tronco"]["checks"] if not c["pass"]]})

    # 3) falso positivo: deslocamento subpixel do personagem inteiro (jitter de AA/TAA)
    R["subpixel"] = []
    for d in (0.25, 0.5, 1.0):
        cur = save(f"sub_{d}.png", synth.character(W, H, dx=d))
        r = compare_pair(ref, cur, cfg, base)
        R["subpixel"].append({"dx_px": d, "tronco": pick(r, "tronco"), "rosto": pick(r, "rosto"),
                              "iou": round(r["silhouette"]["iou"], 5), "pass": r["pass"]})

    # 4) ruído ±2/255 (dithering)
    rng = np.random.default_rng(7)
    img = synth.character(W, H).astype(np.int16)
    img[..., :3] += rng.integers(-2, 3, img[..., :3].shape, dtype=np.int16)
    cur = save("noise.png", np.clip(img, 0, 255).astype(np.uint8))
    r = compare_pair(ref, cur, cfg, base)
    R["ruido_2_255"] = {"tronco": pick(r, "tronco"), "pass": r["pass"]}

    # 5) IoU com deslocamento conhecido
    R["iou"] = []
    rw, rh = 400, 600
    a = save("rect_a.png", synth.rect_mask_image(W, H, 700, 200, rw, rh))
    for dx, dy in ((5, 0), (3, 4), (20, 0)):
        b = save(f"rect_b_{dx}_{dy}.png", synth.rect_mask_image(W, H, 700 + dx, 200 + dy, rw, rh))
        inter = (rw - dx) * (rh - dy)
        expect = inter / (2 * rw * rh - inter)
        got = compare_pair(a, b, cfg, base)["silhouette"]["iou"]
        R["iou"].append({"forma": "retângulo 400x600", "desloc": [dx, dy], "esperado": expect, "medido": got,
                         "erro_abs": abs(expect - got)})
    r0 = 200.0
    ca = save("circ_a.png", synth.circle_image(W, H, 960, 540, r0))
    for d in (5, 20):
        cb = save(f"circ_b_{d}.png", synth.circle_image(W, H, 960 + d, 540, r0))
        lens = 2 * r0 * r0 * math.acos(d / (2 * r0)) - (d / 2) * math.sqrt(4 * r0 * r0 - d * d)
        expect = lens / (2 * math.pi * r0 * r0 - lens)
        got = compare_pair(ca, cb, cfg, base)["silhouette"]["iou"]
        R["iou"].append({"forma": "círculo r=200 (AA, alfa>0.5)", "desloc": [d, 0], "esperado": expect,
                         "medido": got, "erro_abs": abs(expect - got)})
    # modo limiar de fundo (sem alfa): mesma imagem do retângulo sem canal alfa
    a3 = save("rect_a_rgb.png", synth.rect_mask_image(W, H, 700, 200, rw, rh)[..., :3])
    b3 = save("rect_b_rgb.png", synth.rect_mask_image(W, H, 705, 200, rw, rh)[..., :3])
    got = compare_pair(a3, b3, cfg, base)["silhouette"]["iou"]
    R["iou"].append({"forma": "retângulo, modo limiar de fundo (sem alfa)", "desloc": [5, 0],
                     "esperado": 395 / 405, "medido": got, "erro_abs": abs(395 / 405 - got)})

    # 6) xadrez 1px vs invertido (sanidade perceptual)
    cbd = ((np.indices((512, 512)).sum(0) % 2)[..., None] * np.ones(3)).astype(np.float32)
    R["xadrez_vs_invertido"] = {"flip_mean": float(flip_map(cbd, 1 - cbd).mean()),
                                "diff_absoluta_mean": 1.0}

    # 7) custo 1080p
    crease = work / "crease_60.png"
    times = []
    for _ in range(5):
        t = time.perf_counter()
        res = compare_pair(ref, crease, cfg, base)
        times.append(res["timing"])
    med = {k: round(float(np.median([t[k] for t in times])), 1) for k in times[0]}
    t = time.perf_counter()
    res = compare_pair(ref, crease, cfg, base, keep_maps=True)
    write_pair_report(res, work / "out_pair", cfg, digest)
    med["com_relatorio_e_pngs_ms"] = round((time.perf_counter() - t) * 1e3, 1)
    cfg_flip = dict(cfg, metrics=["flip"])
    ft = [compare_pair(ref, crease, cfg_flip, base)["timing"]["total_ms"] for _ in range(3)]
    med["so_flip_total_ms"] = round(float(np.median(ft)), 1)
    R["custo_1080p_ms"] = med

    # 8) sequência de 100 frames (personagem em movimento; vinco nos frames 40-44)
    sr, sc = work / "seq_ref", work / "seq_cur"
    sr.mkdir(exist_ok=True); sc.mkdir(exist_ok=True)
    for i in range(100 if len(list(sr.glob("*.png"))) < 100 else 0):
        dx = 120 * math.sin(2 * math.pi * i / 100)
        name = f"frame_{i:04d}.png"
        cv2.imwrite(str(sr / name), synth.character(W, H, dx=dx), [cv2.IMWRITE_PNG_COMPRESSION, 1])
        cr = dict(x=W / 2 + dx, y=0.43 * H, length=60, width=2, angle_deg=20, darken=0.55) if 40 <= i <= 44 else None
        cv2.imwrite(str(sc / name), synth.character(W, H, dx=dx, crease=cr), [cv2.IMWRITE_PNG_COMPRESSION, 1])
    # máscaras por frame (acompanham o movimento) para o tronco
    md = work / "seq_masks_tronco"
    md.mkdir(exist_ok=True)
    for i in range(100):
        dx = 120 * math.sin(2 * math.pi * i / 100)
        x, y, w, h = synth.regions(W, H)["tronco"]["rect"]
        m = np.zeros((H, W), np.uint8)
        m[int(y):int(y + h), int(x + dx):int(x + dx + w)] = 255
        cv2.imwrite(str(md / f"frame_{i:04d}.png"), m)
    seq_cfg_path = work / "cfg_seq.json"
    regs = synth.regions(W, H)
    regs["tronco"] = {"mask_dir": "seq_masks_tronco"}
    seq_cfg_path.write_text(json.dumps({**json.loads(cfg_path.read_text()), "regions": regs,
                                        "metrics": ["flip"]}, indent=2))
    scfg, sdig, sbase = load_config(str(seq_cfg_path))
    seq_t = {}
    for jobs in (1, 2):
        s = compare_sequence(sr, sc, scfg, sbase, jobs)
        seq_t[f"jobs_{jobs}"] = {"total_s": round(s["timing"]["wall_ms"] / 1e3, 2),
                                 "ms_por_frame": round(s["timing"]["ms_per_frame"], 1)}
    cfg_both = dict(scfg, metrics=["flip", "ssim"])
    s2 = compare_sequence(sr, sc, cfg_both, sbase, 2)
    seq_t["jobs_2_flip+ssim"] = {"total_s": round(s2["timing"]["wall_ms"] / 1e3, 2),
                                 "ms_por_frame": round(s2["timing"]["ms_per_frame"], 1)}
    R["sequencia_100"] = {"tempo": seq_t, "pass": s["pass"],
                          "tronco_frames_reprovados": s["regions"]["tronco"]["failing_frames"],
                          "tronco_pior_frame": s["regions"]["tronco"]["worst_frame"],
                          "outras_regioes_pass": {k: v["pass"] for k, v in s["regions"].items() if k != "tronco"}}

    # 9) códigos de saída da CLI
    def cli(*args):
        return subprocess.run([sys.executable, "-m", "rcompare", *args], cwd=ROOT, capture_output=True).returncode
    R["exit_codes"] = {
        "identica": cli("pair", "--ref", str(ref), "--cur", str(ref), "--config", str(cfg_path), "--out", str(work / "o1")),
        "vinco": cli("pair", "--ref", str(ref), "--cur", str(crease), "--config", str(cfg_path), "--out", str(work / "o2")),
        "arquivo_inexistente": cli("pair", "--ref", str(ref), "--cur", "nao_existe.png", "--out", str(work / "o3")),
        "tamanho_diferente": cli("pair", "--ref", str(ref), "--cur", str(save("small.png", synth.character(640, 360))), "--out", str(work / "o4")),
        "sequencia": cli("seq", "--ref", str(sr), "--cur", str(sc), "--config", str(seq_cfg_path), "--out", str(work / "out_seq")),
    }

    (work / "results.json").write_text(json.dumps(R, indent=2, ensure_ascii=False))
    print(json.dumps(R, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
