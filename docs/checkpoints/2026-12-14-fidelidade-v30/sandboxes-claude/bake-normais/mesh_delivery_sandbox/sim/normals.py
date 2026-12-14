"""Técnicas de normal (por canto de triângulo, (T,3,3)) sobre a mesma geometria."""
import math
import numpy as np
from core import (normalize, vertex_normals_angle_weighted, face_normals, smoothstep, Torso, MASS_TC)

GROOVE_BAND_RAD = 0.06   # largura da queda que preserva o sulco (técnica escolhida)


def fit_sphere(p):
    A = np.c_[2 * p, np.ones(len(p))]
    b = (p ** 2).sum(1)
    x, *_ = np.linalg.lstsq(A, b, rcond=None)
    c = x[:3]
    r = math.sqrt(x[3] + c @ c)
    return c, r


def proxies(ref_round=None):
    """Esferas-proxy por massa, ajustadas à geometria REDONDA (intenção do artista)."""
    if ref_round is None:
        ref_round = Torso(shape="round")
    out = []
    for i in range(2):
        sel = (ref_round.mass_id == i) & (ref_round.rho[:, i] < 0.6)
        out.append(fit_sphere(ref_round.pos[sel]))
    return out


def sphere_normals(pos, mass_id, spheres):
    c = np.stack([spheres[i][0] for i in mass_id])
    return normalize(pos - c)


def capsule_normals(pos, spheres):
    a, b = spheres[0][0], spheres[1][0]
    ab = b - a
    t = np.clip(((pos - a) @ ab) / (ab @ ab), 0, 1)
    return normalize(pos - (a + t[:, None] * ab))


def technique(m, name, spheres, groove_band=GROOVE_BAND_RAD, pos=None):
    """Retorna normais por canto (T,3,3). pos permite aplicar em geometria posada (re-transferência)."""
    P = m.pos if pos is None else pos
    vn = vertex_normals_angle_weighted(P, m.tris)
    if name == "smooth":
        return vn[m.tris]
    if name == "flat":
        fn = face_normals(P, m.tris)
        return np.repeat(fn[:, None, :], 3, 1)
    hard = (np.min(m.rho, -1) < 1.0).astype(float)
    if name == "transfer_sphere":
        tn = sphere_normals(P, m.mass_id, spheres)
        w = hard
    elif name == "transfer_capsule":
        tn = capsule_normals(P, spheres)
        w = hard
    elif name == "region_sphere":
        tn = sphere_normals(P, m.mass_id, spheres)
        w = m.mass_w.copy()
        if groove_band > 0:
            w = w * smoothstep(0.0, groove_band, np.abs(m.theta))
    else:
        raise ValueError(name)
    n = normalize(vn * (1 - w[:, None]) + tn * w[:, None])
    return n[m.tris]


def region_weight(m, groove_band=GROOVE_BAND_RAD):
    w = m.mass_w.copy()
    if groove_band > 0:
        w = w * smoothstep(0.0, groove_band, np.abs(m.theta))
    return w


TECHNIQUES = ["smooth", "flat", "transfer_sphere", "transfer_capsule", "region_sphere"]
