"""Bake do shader procedural para textura (espaço UV), com padding e canal de cobertura."""
import time
import numpy as np
from scipy import ndimage
from core import raster, albedo_procedural, uv_layout, srgb_encode, to8


def corner_uv(m, res=1024):
    th, hh, isl = m.corner_theta_h()
    return uv_layout(th, hh, isl, res), th, hh, isl


def bake(m, res=1024, padding_px=16, ss=2):
    """Retorna dict(tex8 RGBA (res,res,4) sRGB em RGB, alfa = cobertura/padding), uv por canto, custo."""
    t0 = time.time()
    uv, th, hh, isl = corner_uv(m, res)
    T = len(m.tris)
    R = res * ss
    sv = np.concatenate([uv.reshape(-1, 2) * R, np.zeros((T * 3, 1))], -1)
    attr = np.stack([th, hh], -1).reshape(-1, 2)
    _, o, tid = raster(sv, attr, np.arange(T * 3).reshape(T, 3), R, R)
    cov = tid >= 0
    col = np.zeros((R, R, 3))
    col[cov] = albedo_procedural(o[cov][:, 0], o[cov][:, 1])
    # supersampling: média só sobre sub-amostras cobertas (sem misturar fundo dentro da ilha)
    c = col.reshape(res, ss, res, ss, 3).sum((1, 3))
    n = cov.reshape(res, ss, res, ss).sum((1, 3))
    inside = n > 0
    lin = np.zeros((res, res, 3))
    lin[inside] = c[inside] / n[inside][:, None]
    rgb8 = to8(srgb_encode(lin))           # armazenamento sRGB 8 bits (cor)
    alpha = inside.copy()
    if padding_px != 0:
        dist, idx = ndimage.distance_transform_edt(~inside, return_indices=True)
        fill = (~inside) & ((dist <= padding_px) if padding_px != np.inf else True)
        rgb8[fill] = rgb8[idx[0][fill], idx[1][fill]]
        alpha = alpha | fill
    tex = np.concatenate([rgb8, to8(alpha.astype(float))[..., None]], -1)
    dt = time.time() - t0
    return {"tex8": tex, "uv": uv, "inside": inside, "seconds": dt, "res": res, "padding_px": padding_px}


def texel_density(m, uv, res):
    """texels/mm por ilha (raiz da razão de áreas UV/mundo)."""
    out = {}
    isl = m.face_island()
    P = m.pos[m.tris]
    wa = 0.5 * np.linalg.norm(np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]), axis=-1)
    U = uv
    ua = 0.5 * np.abs((U[:, 1, 0] - U[:, 0, 0]) * (U[:, 2, 1] - U[:, 0, 1]) -
                      (U[:, 2, 0] - U[:, 0, 0]) * (U[:, 1, 1] - U[:, 0, 1]))
    for k, nm in ((0, "frente(massas)"), (1, "costas")):
        s = isl == k
        out[nm] = float(np.sqrt(ua[s].sum() * res * res / (wa[s].sum() * 1e6)))
    return out
