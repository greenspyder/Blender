"""Saídas: mapas de erro (PNG), relatório Markdown e JSON."""
from __future__ import annotations

import json
from pathlib import Path
import numpy as np
import cv2

from . import metrics as M

_COLORS = [(255, 255, 255), (0, 255, 255), (255, 0, 255), (0, 255, 0), (255, 128, 0), (0, 128, 255)]


def _to_u8(rgb):
    return cv2.cvtColor((np.clip(rgb, 0, 1) * 255 + 0.5).astype(np.uint8), cv2.COLOR_RGB2BGR)


def heatmap(err: np.ndarray, masks: dict | None = None) -> np.ndarray:
    img = cv2.applyColorMap((np.clip(err, 0, 1) * 255 + 0.5).astype(np.uint8), cv2.COLORMAP_MAGMA)
    if masks:
        for i, (name, m) in enumerate((k, v) for k, v in masks.items() if k != "_imagem_inteira"):
            col = _COLORS[i % len(_COLORS)]
            cs, _ = cv2.findContours(m.astype(np.uint8), cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
            cv2.drawContours(img, cs, -1, col, 2, cv2.LINE_AA)
            x, y, _, _ = cv2.boundingRect(cs[0])
            cv2.putText(img, name, (x + 4, max(18, y + 20)), cv2.FONT_HERSHEY_SIMPLEX, 0.7, col, 2, cv2.LINE_AA)
    return img


def triptych(ref, cur, err, masks, scale=0.5):
    tiles = [_to_u8(ref), _to_u8(cur), heatmap(err, masks)]
    tiles = [cv2.resize(t, None, fx=scale, fy=scale, interpolation=cv2.INTER_AREA) for t in tiles]
    labels = ["referencia", "atual", "FLIP"]
    for t, l in zip(tiles, labels):
        cv2.putText(t, l, (10, 28), cv2.FONT_HERSHEY_SIMPLEX, 0.9, (255, 255, 255), 2, cv2.LINE_AA)
    return np.hstack(tiles)


def silhouette_overlay(s_ref, s_cur):
    img = np.zeros(s_ref.shape + (3,), np.uint8)
    img[s_ref & s_cur] = (160, 160, 160)
    img[s_ref & ~s_cur] = (0, 0, 255)   # só na referência: vermelho
    img[~s_ref & s_cur] = (255, 255, 0)  # só no atual: ciano
    return img


def _write(path: Path, img):
    cv2.imwrite(str(path), img, [cv2.IMWRITE_PNG_COMPRESSION, 1])


def _clean(obj):
    if isinstance(obj, dict):
        return {k: _clean(v) for k, v in obj.items() if not k.startswith("_")}
    if isinstance(obj, (list, tuple)):
        return [_clean(v) for v in obj]
    if isinstance(obj, np.generic):
        return obj.item()
    return obj


def _fmt(v):
    return f"{v:.4f}" if isinstance(v, float) else str(v)


def _stats_table(regions: dict, metric: str) -> list:
    rows = [f"| região | média | p95 | p99 | máx | máx local | frac>τ |", "|---|---|---|---|---|---|---|"]
    for name, r in regions.items():
        s = r["stats"].get(metric)
        if s:
            rows.append("| " + " | ".join([name] + [_fmt(s[k]) for k in M.STATS]) + " |")
    return rows


def write_pair_report(res: dict, out: Path, cfg: dict, digest: str) -> None:
    out.mkdir(parents=True, exist_ok=True)
    maps, masks = res["_maps"], res["_masks"]
    files = []
    for k, m in maps.items():
        _write(out / f"errmap_{k}.png", heatmap(m if k != "lpips" else m / max(m.max(), 1e-6), masks))
        files.append(f"errmap_{k}.png")
    if "flip" in maps:
        _write(out / "triptych.png", triptych(res["_ref"].rgb, res["_cur"].rgb, maps["flip"], masks))
        files.append("triptych.png")
    _write(out / "silhouette.png", silhouette_overlay(*res["_sil"]))
    files.append("silhouette.png")

    j = _clean(res)
    j.update({"config_sha256": digest, "config": cfg, "images": files})
    (out / "report.json").write_text(json.dumps(j, indent=2, ensure_ascii=False))

    L = [f"# Comparação de render — **{'PASS' if res['pass'] else 'FAIL'}**", "",
         f"- referência: `{res['ref']}`", f"- atual: `{res['cur']}`",
         f"- config sha256: `{digest[:16]}…` (limiares fixados antes do teste)",
         f"- tempo: {res['timing']['total_ms']:.0f} ms", "",
         "## Veredito por região", "", "| região | checagem | valor | limite | resultado |", "|---|---|---|---|---|"]
    for name, r in res["regions"].items():
        for c in r["checks"]:
            L.append(f"| {name} | {c['key']} | {_fmt(c['value'])} | ≤ {c['limit']} | {'PASS' if c['pass'] else '**FAIL**'} |")
    s = res["silhouette"]
    L.append(f"| silhueta | IoU | {s['iou']:.4f} | ≥ {s['limit']} | {'PASS' if s['pass'] else '**FAIL**'} |")
    for k in maps:
        L += ["", f"## Estatísticas — {k.upper()}", ""] + _stats_table(res["regions"], k)
    L += ["", "## Imagens", ""] + [f"![{f}]({f})" for f in files]
    (out / "report.md").write_text("\n".join(L) + "\n")


def write_sequence_report(seq: dict, out: Path, cfg: dict, digest: str, base: Path) -> None:
    from .core import compare_pair
    out.mkdir(parents=True, exist_ok=True)
    files = []
    # mapas só dos piores frames (um por região), recalculados aqui
    worst = sorted({r["worst_frame"] for r in seq["regions"].values()} | {seq["silhouette"]["worst_frame"]})
    for name in worst:
        r = compare_pair(Path(seq["ref_dir"]) / name, Path(seq["cur_dir"]) / name, cfg, base, name, keep_maps=True)
        stem = Path(name).stem
        if "flip" in r["_maps"]:
            _write(out / f"worst_{stem}_triptych.png", triptych(r["_ref"].rgb, r["_cur"].rgb, r["_maps"]["flip"], r["_masks"]))
            files.append(f"worst_{stem}_triptych.png")
        _write(out / f"worst_{stem}_silhouette.png", silhouette_overlay(*r["_sil"]))
        files.append(f"worst_{stem}_silhouette.png")
    files.insert(0, _plot_series(seq, cfg, out))

    j = _clean(seq)
    j.update({"config_sha256": digest, "config": cfg, "images": files})
    (out / "report.json").write_text(json.dumps(j, indent=2, ensure_ascii=False))

    t = seq["timing"]
    L = [f"# Comparação de sequência — **{'PASS' if seq['pass'] else 'FAIL'}**", "",
         f"- referência: `{seq['ref_dir']}`  atual: `{seq['cur_dir']}`",
         f"- frames pareados: {t['frames']}  (faltando no atual: {len(seq['missing_in_current'])}, sobrando: {len(seq['extra_in_current'])})",
         f"- config sha256: `{digest[:16]}…`",
         f"- tempo: {t['wall_ms'] / 1e3:.1f} s ({t['ms_per_frame']:.0f} ms/frame, {t['jobs']} processos)", "",
         "## Veredito por região", "",
         "| região | resultado | frames reprovados | pior frame | checagens no pior frame |", "|---|---|---|---|---|"]
    for name, r in seq["regions"].items():
        chk = "; ".join(f"{c['key']}={c['value']:.3f}{'✗' if not c['pass'] else ''}" for c in r["worst_checks"])
        rk = r["series"].get(cfg["sequence"]["rank_by"]) or [0]
        wf = f"`{r['worst_frame']}`" if max(rk) > 0 else "— (erro zero)"
        L.append(f"| {name} | {'PASS' if r['pass'] else '**FAIL**'} | {len(r['failing_frames'])} | {wf} | {chk} |")
    s = seq["silhouette"]
    L.append(f"| silhueta (IoU) | {'PASS' if s['pass'] else '**FAIL**'} | {len(s['failing_frames'])} | `{s['worst_frame']}` | IoU mín={s['min']:.4f} (≥ {s['limit']}) |")
    if seq["missing_in_current"]:
        L += ["", "**Frames ausentes no atual (contam como FAIL):** " + ", ".join(seq["missing_in_current"][:20])]
    L += ["", "## Imagens", ""] + [f"![{f}]({f})" for f in files]
    (out / "report.md").write_text("\n".join(L) + "\n")


def _plot_series(seq, cfg, out: Path) -> str:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from .core import thresholds_for
    names = list(seq["regions"])
    fig, axes = plt.subplots(len(names) + 1, 1, figsize=(10, 2.2 * (len(names) + 1)), sharex=True)
    x = np.arange(len(seq["frames"]))
    for ax, name in zip(axes, names):
        r = seq["regions"][name]
        for key, col in (("flip_mean", "#7a7a7a"), ("flip_p95", "#2a6fdb"), ("flip_max_local", "#d1495b")):
            if key in r["series"]:
                ax.plot(x, r["series"][key], color=col, lw=1.4, label=key)
        for key, lim in thresholds_for(cfg, name).items():
            if key.startswith("flip_"):
                ax.axhline(lim, ls="--", lw=0.8, color="#333", alpha=0.6)
                ax.text(x[-1], lim, f" {key}", fontsize=7, va="bottom", ha="right")
        rk = r["series"].get(cfg["sequence"]["rank_by"])
        if rk and max(rk) > 0:  # sem erro algum, não há "pior frame" a destacar
            ax.axvline(r["worst_index"], color="#d1495b", alpha=0.25, lw=6)
        ax.set_ylabel(name, fontsize=8)
        ax.spines[["top", "right"]].set_visible(False)
    axes[0].legend(fontsize=7, ncol=3, frameon=False, loc="upper left")
    ax = axes[-1]
    ax.plot(x, seq["silhouette"]["series"], color="#1b998b", lw=1.4)
    if seq["silhouette"]["limit"] is not None:
        ax.axhline(seq["silhouette"]["limit"], ls="--", lw=0.8, color="#333")
    ax.set_ylabel("IoU silhueta", fontsize=8)
    ax.set_xlabel("frame")
    ax.spines[["top", "right"]].set_visible(False)
    fig.tight_layout()
    fig.savefig(out / "series.png", dpi=110)
    plt.close(fig)
    return "series.png"
