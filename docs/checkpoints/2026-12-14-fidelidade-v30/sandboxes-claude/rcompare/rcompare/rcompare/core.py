"""Comparação de um par e de sequências; veredito PASS/FAIL por região."""
from __future__ import annotations

import hashlib
import json
import os
import time
import tomllib
from pathlib import Path

import numpy as np
import cv2

from .flip import flip_map, DEFAULT_PPD
from . import metrics as M

DEFAULT_CFG = {
    "ppd": DEFAULT_PPD,
    "composite_bg": [0.0, 0.0, 0.0],
    "local_window": 5,
    "frac_tau": 0.3,
    "metrics": ["flip", "ssim"],
    "flip_backend": "auto",
    "silhouette": {"mode": "auto", "tolerance": 0.06, "alpha_threshold": 0.5},
    "regions": {},
    "thresholds": {"default": {"flip_max_local": 0.5}, "silhouette": {"iou_min": 0.98}},
    "sequence": {"rank_by": "flip_max_local"},
}


def load_config(path: str | None, extra_regions: dict | None = None) -> tuple[dict, str, Path]:
    cfg = json.loads(json.dumps(DEFAULT_CFG))
    digest, base = "sem-arquivo", Path.cwd()
    if path:
        p = Path(path)
        data = p.read_bytes()
        digest = hashlib.sha256(data).hexdigest()
        base = p.parent.resolve()
        user = tomllib.loads(data.decode()) if p.suffix == ".toml" else json.loads(data)
        for k, v in user.items():
            if isinstance(v, dict) and isinstance(cfg.get(k), dict) and k not in ("regions", "thresholds"):
                cfg[k].update(v)
            else:
                cfg[k] = v
    if extra_regions:
        cfg["regions"] = {**cfg["regions"], **extra_regions}
    unknown = set(cfg["metrics"]) - {"flip", "ssim", "lpips"}
    if unknown:
        raise ValueError(f"métricas desconhecidas: {unknown}")
    return cfg, digest, base


def thresholds_for(cfg: dict, region: str) -> dict:
    th = dict(cfg["thresholds"].get("default", {}))
    th.update(cfg["thresholds"].get(region, {}))
    return th


def _check(stats: dict, th: dict) -> list:
    """Limiares 'metrica_estat' são limites superiores (valor <= limite passa)."""
    out = []
    for key, limit in sorted(th.items()):
        metric, _, stat = key.partition("_")
        if metric not in stats or stat not in stats[metric]:
            continue
        val = stats[metric][stat]
        out.append({"key": key, "value": val, "limit": limit, "pass": bool(val <= limit)})
    return out


def compute_maps(ref: M.Image, cur: M.Image, cfg: dict) -> dict:
    maps, timing = {}, {}
    t = time.perf_counter()
    if "flip" in cfg["metrics"]:
        maps["flip"] = flip_map(ref.rgb, cur.rgb, cfg["ppd"], cfg["flip_backend"])
        timing["flip_ms"] = (time.perf_counter() - t) * 1e3
    if "ssim" in cfg["metrics"]:
        t = time.perf_counter()
        maps["ssim"] = M.ssim_error_map(ref.rgb, cur.rgb)
        timing["ssim_ms"] = (time.perf_counter() - t) * 1e3
    if "lpips" in cfg["metrics"]:
        t = time.perf_counter()
        maps["lpips"] = M.lpips_error_map(ref.rgb, cur.rgb)
        timing["lpips_ms"] = (time.perf_counter() - t) * 1e3
    return maps, timing


def compare_pair(ref_path, cur_path, cfg: dict, base: Path, frame_name: str | None = None,
                 keep_maps: bool = False) -> dict:
    t0 = time.perf_counter()
    ref = M.load_image(ref_path, cfg["composite_bg"])
    cur = M.load_image(cur_path, cfg["composite_bg"])
    if ref.rgb.shape != cur.rgb.shape:
        raise ValueError(f"tamanhos diferentes: {ref.rgb.shape[1::-1]} vs {cur.rgb.shape[1::-1]} "
                         f"({ref_path} / {cur_path}); não redimensiono em silêncio")
    t_load = (time.perf_counter() - t0) * 1e3
    maps, timing = compute_maps(ref, cur, cfg)
    t = time.perf_counter()
    masks = M.region_masks(cfg["regions"], ref.rgb.shape[:2], base, frame_name or Path(ref_path).name)
    per_metric = {k: M.all_region_stats(v, masks, cfg["local_window"], cfg["frac_tau"])
                  for k, v in maps.items()}
    regions = {}
    for name in masks:
        stats = {k: per_metric[k][name] for k in per_metric}
        checks = _check(stats, thresholds_for(cfg, name))
        regions[name] = {"stats": stats, "checks": checks, "pass": all(c["pass"] for c in checks)}
    # silhueta
    bg = M.estimate_bg(ref.rgb) if "color" not in cfg["silhouette"] else None
    s_ref = M.silhouette(ref, cfg["silhouette"], bg)
    s_cur = M.silhouette(cur, cfg["silhouette"], bg)
    iou = M.iou(s_ref, s_cur)
    iou_min = cfg["thresholds"].get("silhouette", {}).get("iou_min")
    sil = {"iou": iou, "limit": iou_min, "pass": bool(iou_min is None or iou >= iou_min),
           "ref_pixels": int(s_ref.sum()), "cur_pixels": int(s_cur.sum())}
    timing["stats_ms"] = (time.perf_counter() - t) * 1e3
    timing["load_ms"] = t_load
    timing["total_ms"] = (time.perf_counter() - t0) * 1e3
    res = {"ref": str(ref_path), "cur": str(cur_path), "regions": regions, "silhouette": sil,
           "pass": bool(sil["pass"] and all(r["pass"] for r in regions.values())), "timing": timing}
    if keep_maps:
        res["_maps"], res["_masks"], res["_ref"], res["_cur"] = maps, masks, ref, cur
        res["_sil"] = (s_ref, s_cur)
    return res


# ---------------------------------------------------------------- sequências
def pair_frames(ref_dir: Path, cur_dir: Path, exts=(".png", ".exr", ".jpg", ".tif", ".tiff")):
    r = {p.name for p in ref_dir.iterdir() if p.suffix.lower() in exts}
    c = {p.name for p in cur_dir.iterdir() if p.suffix.lower() in exts}
    return sorted(r & c), sorted(r - c), sorted(c - r)


def _worker_init():
    cv2.setNumThreads(1)


def _worker(args):
    name, ref_dir, cur_dir, cfg, base = args
    res = compare_pair(Path(ref_dir) / name, Path(cur_dir) / name, cfg, Path(base), name)
    res["frame"] = name
    return res


def compare_sequence(ref_dir, cur_dir, cfg: dict, base: Path, jobs: int = 0) -> dict:
    ref_dir, cur_dir = Path(ref_dir), Path(cur_dir)
    names, only_ref, only_cur = pair_frames(ref_dir, cur_dir)
    if not names:
        raise ValueError("nenhum frame pareado (nomes de arquivo iguais) entre as pastas")
    t0 = time.perf_counter()
    jobs = jobs or min(len(names), os.cpu_count() or 1)
    args = [(n, str(ref_dir), str(cur_dir), cfg, str(base)) for n in names]
    if jobs > 1:
        from multiprocessing import get_context
        with get_context("spawn").Pool(jobs, initializer=_worker_init) as pool:
            frames = pool.map(_worker, args, chunksize=max(1, len(args) // (jobs * 4)))
    else:
        frames = [_worker(a) for a in args]
    wall_ms = (time.perf_counter() - t0) * 1e3

    rank_metric, _, rank_stat = cfg["sequence"]["rank_by"].partition("_")
    regions = {}
    for rname in frames[0]["regions"]:
        series = {}
        for f in frames:
            for metric, st in f["regions"][rname]["stats"].items():
                for sk in M.STATS:
                    series.setdefault(f"{metric}_{sk}", []).append(st[sk])
        failing = [f["frame"] for f in frames if not f["regions"][rname]["pass"]]
        rank = series.get(f"{rank_metric}_{rank_stat}")
        wi = int(np.argmax(rank)) if rank else 0
        regions[rname] = {"series": series, "failing_frames": failing, "pass": not failing,
                          "worst_frame": frames[wi]["frame"], "worst_index": wi,
                          "worst_checks": frames[wi]["regions"][rname]["checks"]}
    ious = [f["silhouette"]["iou"] for f in frames]
    sil_fail = [f["frame"] for f in frames if not f["silhouette"]["pass"]]
    wi = int(np.argmin(ious))
    sil = {"series": ious, "min": ious[wi], "worst_frame": frames[wi]["frame"],
           "limit": frames[0]["silhouette"]["limit"], "failing_frames": sil_fail, "pass": not sil_fail}
    missing_ok = not only_ref and not only_cur
    return {"ref_dir": str(ref_dir), "cur_dir": str(cur_dir), "frames": names,
            "missing_in_current": only_ref, "extra_in_current": only_cur,
            "regions": regions, "silhouette": sil,
            "pass": missing_ok and sil["pass"] and all(r["pass"] for r in regions.values()),
            "timing": {"wall_ms": wall_ms, "frames": len(names), "jobs": jobs,
                       "ms_per_frame": wall_ms / len(names)}}
