"""LDR-FLIP (Andersson et al., HPG 2020) em numpy + OpenCV.

Reimplementação a partir do artigo e da implementação de referência da NVIDIA
(github.com/NVlabs/flip). Todos os kernels 2D da referência são separáveis
(produtos de gaussianas e derivadas), então aqui são aplicados com
cv2.sepFilter2D — mesmo resultado matemático, bem mais rápido.

Se o pacote oficial `flip_evaluator` estiver instalado, `flip_map(...,
backend="official")` o usa no lugar desta implementação.
"""
from __future__ import annotations

import math
import numpy as np
import cv2

DEFAULT_PPD = 0.7 * 3840 / 0.7 * math.pi / 180.0  # ~67.02 px/grau (padrão FLIP)

# Parâmetros do filtro de sensibilidade ao contraste (a1, b1, a2, b2) por canal
_CSF = {
    "A": (1.0, 0.0047, 0.0, 1e-5),
    "RG": (1.0, 0.0053, 0.0, 1e-5),
    "BY": (34.1, 0.04, 13.5, 0.025),
}
QC, PC, PT, QF = 0.7, 0.4, 0.95, 0.5
GAUSS_SIGMA_DEG = 0.082

_RGB2XYZ = np.array([[0.4124564, 0.3575761, 0.1804375],
                     [0.2126729, 0.7151522, 0.0721750],
                     [0.0193339, 0.1191920, 0.9503041]], np.float32)
_XYZ2RGB = np.linalg.inv(_RGB2XYZ).astype(np.float32)
_WHITE = _RGB2XYZ.sum(axis=1)  # XYZ do branco D65 (linear rgb = 1,1,1)


def srgb_to_linear(x: np.ndarray) -> np.ndarray:
    return np.where(x <= 0.04045, x / 12.92, ((x + 0.055) / 1.055) ** 2.4).astype(np.float32)


def _mat(img: np.ndarray, m: np.ndarray) -> np.ndarray:
    return cv2.transform(img, m)  # aplica matriz 3x3 por pixel (rápido)


def _xyz_to_ycxcz(xyz):
    n = xyz / _WHITE
    y = 116.0 * n[..., 1] - 16.0
    cx = 500.0 * (n[..., 0] - n[..., 1])
    cz = 200.0 * (n[..., 1] - n[..., 2])
    return np.stack([y, cx, cz], -1).astype(np.float32)


def _ycxcz_to_xyz(ycc):
    yy = (ycc[..., 0] + 16.0) / 116.0
    x = (ycc[..., 1] / 500.0 + yy) * _WHITE[0]
    y = yy * _WHITE[1]
    z = (yy - ycc[..., 2] / 200.0) * _WHITE[2]
    return np.stack([x, y, z], -1).astype(np.float32)


def _xyz_to_lab(xyz):
    n = xyz / _WHITE
    d = 6.0 / 29.0
    f = np.where(n > d ** 3, np.cbrt(n), n / (3 * d * d) + 4.0 / 29.0)
    L = 116.0 * f[..., 1] - 16.0
    a = 500.0 * (f[..., 0] - f[..., 1])
    b = 200.0 * (f[..., 1] - f[..., 2])
    return np.stack([L, a, b], -1).astype(np.float32)


def _csf_kernels(ppd: float):
    r = int(math.ceil(3.0 * math.sqrt(max(p[1] for p in _CSF.values()) / (2 * math.pi ** 2)) * ppd))
    x = np.arange(-r, r + 1, dtype=np.float64) / ppd
    out = {}
    for ch, (a1, b1, a2, b2) in _CSF.items():
        terms = []
        for a, b in ((a1, b1), (a2, b2)):
            if a == 0:
                continue
            g = np.exp(-(math.pi ** 2) * x * x / b)
            terms.append((a * math.sqrt(math.pi / b), g))
        total = sum(c * g.sum() ** 2 for c, g in terms)  # soma do kernel 2D
        out[ch] = [((c * g.sum() ** 2) / total, (g / g.sum()).astype(np.float32)) for c, g in terms]
    return out


def _feature_kernels(ppd: float):
    sd = 0.5 * GAUSS_SIGMA_DEG * ppd
    r = int(math.ceil(3 * sd))
    x = np.arange(-r, r + 1, dtype=np.float64)
    g = np.exp(-x * x / (2 * sd * sd))

    def signnorm(k):
        k = k.copy()
        k[k > 0] /= k[k > 0].sum()
        k[k < 0] /= -k[k < 0].sum()
        return k.astype(np.float32)

    edge = signnorm(-x * g)
    point = signnorm((x * x / (sd * sd) - 1.0) * g)
    smooth = (g / g.sum()).astype(np.float32)
    return edge, point, smooth


_CACHE: dict = {}


def _kernels(ppd):
    if ppd not in _CACHE:
        _CACHE[ppd] = (_csf_kernels(ppd), _feature_kernels(ppd))
    return _CACHE[ppd]


def _sep(img, kx, ky):
    return cv2.sepFilter2D(img, cv2.CV_32F, kx, ky, borderType=cv2.BORDER_REFLECT_101)


def _hunt_lab(ycc_filtered):
    lin = np.clip(_mat(_ycxcz_to_xyz(ycc_filtered), _XYZ2RGB), 0.0, 1.0)
    lab = _xyz_to_lab(_mat(lin, _RGB2XYZ))
    lab[..., 1] *= 0.01 * lab[..., 0]
    lab[..., 2] *= 0.01 * lab[..., 0]
    return lab


def _hyab(a, b):
    d = a - b
    return np.abs(d[..., 0]) + np.sqrt(d[..., 1] ** 2 + d[..., 2] ** 2)


def _cmax():
    lin = np.array([[[0, 1, 0], [0, 0, 1]]], np.float32)
    lab = _xyz_to_lab(_mat(lin, _RGB2XYZ))
    lab[..., 1] *= 0.01 * lab[..., 0]
    lab[..., 2] *= 0.01 * lab[..., 0]
    return float(_hyab(lab[:, :1], lab[:, 1:2])[0, 0] ** QC)


_CMAX = _cmax()


def _flip_numpy(ref_srgb: np.ndarray, test_srgb: np.ndarray, ppd: float) -> np.ndarray:
    csf, (edge_k, point_k, smooth_k) = _kernels(ppd)
    labs, feats = [], []
    for img in (ref_srgb, test_srgb):
        ycc = _xyz_to_ycxcz(_mat(srgb_to_linear(img), _RGB2XYZ))
        filt = np.empty_like(ycc)
        for i, ch in enumerate(("A", "RG", "BY")):
            c = np.ascontiguousarray(ycc[..., i])
            acc = None
            for w, k in csf[ch]:
                f = _sep(c, k, k) * w
                acc = f if acc is None else acc + f
            filt[..., i] = acc
        labs.append(_hunt_lab(filt))
        y = np.ascontiguousarray((ycc[..., 0] + 16.0) / 116.0)
        ex, ey = _sep(y, edge_k, smooth_k), _sep(y, smooth_k, edge_k)
        px, py = _sep(y, point_k, smooth_k), _sep(y, smooth_k, point_k)
        feats.append((np.sqrt(ex * ex + ey * ey), np.sqrt(px * px + py * py)))

    de_c = _hyab(labs[0], labs[1]) ** QC
    t = PC * _CMAX
    de_c = np.where(de_c < t, de_c * (PT / t), PT + (de_c - t) / (_CMAX - t) * (1.0 - PT))
    df = np.maximum(np.abs(feats[0][0] - feats[1][0]), np.abs(feats[0][1] - feats[1][1]))
    de_f = ((1.0 / math.sqrt(2.0)) * df) ** QF
    return np.power(de_c, 1.0 - de_f).astype(np.float32)


def flip_map(ref_srgb: np.ndarray, test_srgb: np.ndarray, ppd: float = DEFAULT_PPD,
             backend: str = "auto") -> np.ndarray:
    """Mapa de erro LDR-FLIP por pixel em [0,1]. Entradas: float32 HxWx3 sRGB em [0,1]."""
    if backend in ("auto", "official"):
        try:
            import flip_evaluator as fe  # opcional, não testado neste ambiente
            err, _, _ = fe.evaluate(ref_srgb, test_srgb, "LDR", inputsRGB=True,
                                    applyMagma=False, computeMeanError=False,
                                    parameters={"ppd": ppd})
            return np.asarray(err, np.float32).reshape(ref_srgb.shape[:2])
        except Exception:
            if backend == "official":
                raise
    return _flip_numpy(ref_srgb.astype(np.float32), test_srgb.astype(np.float32), ppd)
