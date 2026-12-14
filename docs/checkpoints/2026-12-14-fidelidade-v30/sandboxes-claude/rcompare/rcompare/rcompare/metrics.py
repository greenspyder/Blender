"""Carregamento, silhueta/IoU, máscaras de região e estatísticas de pior caso."""
from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
import numpy as np
import cv2

STATS = ("mean", "p95", "p99", "max", "max_local", "frac_above")


@dataclass
class Image:
    rgb: np.ndarray            # float32 HxWx3 sRGB [0,1] (já composto sobre o fundo, se tinha alfa)
    alpha: np.ndarray | None   # float32 HxW [0,1] ou None
    path: str


def load_image(path: str | Path, composite_bg=(0.0, 0.0, 0.0)) -> Image:
    raw = cv2.imread(str(path), cv2.IMREAD_UNCHANGED)
    if raw is None:
        raise FileNotFoundError(f"não consegui ler a imagem: {path}")
    if raw.dtype == np.uint16:
        raw = raw.astype(np.float32) / 65535.0
    elif raw.dtype == np.uint8:
        raw = raw.astype(np.float32) / 255.0
    else:
        raw = raw.astype(np.float32)
    if raw.ndim == 2:
        raw = np.repeat(raw[..., None], 3, axis=2)
    alpha = None
    if raw.shape[2] == 4:
        alpha = np.ascontiguousarray(raw[..., 3])
        raw = raw[..., :3]
    rgb = np.ascontiguousarray(raw[..., ::-1])  # BGR -> RGB
    if alpha is not None:  # alfa reto (straight); FLIP não lida com alfa
        bg = np.asarray(composite_bg, np.float32)
        rgb = rgb * alpha[..., None] + bg * (1.0 - alpha[..., None])
    return Image(rgb.astype(np.float32), alpha, str(path))


# ---------------------------------------------------------------- silhueta
def silhouette(img: Image, cfg: dict, bg_ref: np.ndarray | None = None) -> np.ndarray:
    """Máscara binária do personagem: por alfa (>limiar) ou distância ao fundo."""
    mode = cfg.get("mode", "auto")
    if mode in ("auto", "alpha") and img.alpha is not None:
        return img.alpha > cfg.get("alpha_threshold", 0.5)
    if mode == "alpha":
        raise ValueError(f"silhouette.mode=alpha mas {img.path} não tem canal alfa")
    bg = np.asarray(cfg["color"], np.float32) if "color" in cfg else bg_ref
    if bg is None:
        bg = estimate_bg(img.rgb)
    dist = np.abs(img.rgb - bg).max(axis=2)
    return dist > cfg.get("tolerance", 0.06)


def estimate_bg(rgb: np.ndarray, border: int = 4) -> np.ndarray:
    edges = np.concatenate([rgb[:border].reshape(-1, 3), rgb[-border:].reshape(-1, 3),
                            rgb[:, :border].reshape(-1, 3), rgb[:, -border:].reshape(-1, 3)])
    return np.median(edges, axis=0).astype(np.float32)


def iou(a: np.ndarray, b: np.ndarray) -> float:
    inter = np.count_nonzero(a & b)
    union = np.count_nonzero(a | b)
    return 1.0 if union == 0 else inter / union


# ---------------------------------------------------------------- regiões
def region_masks(regions: dict, shape, base_dir: Path, frame_name: str | None = None) -> dict:
    """regions: {nome: {"rect":[x,y,w,h], "units":"px"|"norm"} | {"mask": path} | {"mask_dir": dir}}"""
    h, w = shape
    out = {"_imagem_inteira": np.ones((h, w), bool)}
    for name, spec in regions.items():
        m = np.zeros((h, w), bool)
        if "rect" in spec:
            x, y, rw, rh = spec["rect"]
            if spec.get("units", "px") == "norm":
                x, y, rw, rh = x * w, y * h, rw * w, rh * h
            x0, y0 = max(0, int(round(x))), max(0, int(round(y)))
            x1, y1 = min(w, int(round(x + rw))), min(h, int(round(y + rh)))
            m[y0:y1, x0:x1] = True
        elif "mask" in spec or "mask_dir" in spec:
            p = Path(spec["mask"]) if "mask" in spec else Path(spec["mask_dir"]) / frame_name
            if not p.is_absolute():
                p = base_dir / p
            mi = cv2.imread(str(p), cv2.IMREAD_UNCHANGED)
            if mi is None:
                raise FileNotFoundError(f"máscara da região '{name}' não encontrada: {p}")
            if mi.ndim == 3:
                mi = mi[..., 3] if mi.shape[2] == 4 else mi.max(axis=2)
            if mi.shape != (h, w):
                raise ValueError(f"máscara '{name}' tem {mi.shape[::-1]}, imagem tem {(w, h)}")
            m = mi > (127 if mi.dtype == np.uint8 else mi.max() / 2)
        else:
            raise ValueError(f"região '{name}' precisa de rect, mask ou mask_dir")
        if not m.any():
            raise ValueError(f"região '{name}' está vazia")
        out[name] = m
    return out


def region_stats(err: np.ndarray, mask: np.ndarray, local_blur: np.ndarray, tau: float) -> dict:
    v = err[mask]
    n = v.size
    # percentis por partição (O(n)), em vez de ordenar tudo
    k95, k99 = int(np.ceil(0.95 * n)) - 1, int(np.ceil(0.99 * n)) - 1
    part = np.partition(v, (k95, k99))
    return {
        "mean": float(v.mean(dtype=np.float64)),
        "p95": float(part[k95]),
        "p99": float(part[k99]),
        "max": float(v.max()),
        "max_local": float(local_blur[mask].max()),
        "frac_above": float(np.count_nonzero(v > tau) / n),
        "pixels": int(n),
    }


def all_region_stats(err: np.ndarray, masks: dict, window: int, tau: float) -> dict:
    blur = cv2.blur(err, (window, window), borderType=cv2.BORDER_REFLECT_101)
    return {name: region_stats(err, m, blur, tau) for name, m in masks.items()}


def ssim_error_map(ref_rgb: np.ndarray, cur_rgb: np.ndarray) -> np.ndarray:
    """(1-SSIM)/2 por pixel na luminância (Wang et al. 2004: janela gaussiana σ=1.5)."""
    from skimage.metrics import structural_similarity
    w = np.array([0.2126, 0.7152, 0.0722], np.float32)
    a, b = ref_rgb @ w, cur_rgb @ w
    _, smap = structural_similarity(a, b, data_range=1.0, gaussian_weights=True, sigma=1.5,
                                    use_sample_covariance=False, full=True)
    return np.clip((1.0 - smap) / 2.0, 0.0, 1.0).astype(np.float32)


_LPIPS_MODEL = None


def lpips_error_map(ref_rgb: np.ndarray, cur_rgb: np.ndarray) -> np.ndarray:
    """LPIPS espacial (opcional; exige torch + lpips + pesos baixados). Não testado aqui."""
    global _LPIPS_MODEL
    import torch, lpips  # noqa: E401
    if _LPIPS_MODEL is None:
        _LPIPS_MODEL = lpips.LPIPS(net="alex", spatial=True, verbose=False)
    t = lambda x: torch.from_numpy(x).permute(2, 0, 1)[None] * 2 - 1  # noqa: E731
    with torch.no_grad():
        d = _LPIPS_MODEL(t(ref_rgb), t(cur_rgb))[0, 0].numpy()
    return d.astype(np.float32)
