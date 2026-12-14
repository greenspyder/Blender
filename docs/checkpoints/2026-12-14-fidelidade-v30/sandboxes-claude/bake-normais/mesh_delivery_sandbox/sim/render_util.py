"""Render de malhas por canto (fonte procedural, fonte assada, importada), com pose e morph."""
import numpy as np
from core import (project, raster, normalize, srgb_encode, srgb_decode, to8, mip_chain, sample_trilinear,
                  uv_lod, shade, albedo_procedural, lbs, bone_matrices, downsample, KEY_LIGHT)


def raster_corners(Pc, attr, view, res):
    T = len(Pc)
    sv = project(Pc.reshape(-1, 3), view, res)
    return raster(sv, attr.reshape(T * 3, -1), np.arange(T * 3).reshape(T, 3), res, res)


def pose_corners(Pc, Nc, Jc, Wc, skeleton, pose, morph_dpos=None, morph=0.0):
    T = len(Pc)
    P = Pc.reshape(-1, 3).copy()
    if morph_dpos is not None and morph:
        P = P + morph * morph_dpos.reshape(-1, 3)
    if not pose:
        return P.reshape(T, 3, 3), Nc
    mats = bone_matrices(skeleton, pose)
    P2, N2 = lbs(P, Nc.reshape(-1, 3), Jc.reshape(-1, Jc.shape[-1]), Wc.reshape(-1, Wc.shape[-1]), mats)
    return P2.reshape(T, 3, 3), N2.reshape(T, 3, 3)


def render_procedural(Pc, Nc, th_c, h_c, view, res, ss=4, L=KEY_LIGHT, face_kind=None, std_color=None):
    """'Antes' autorado: faces de material shader avaliam o procedural por pixel; faces de material
    padrão usam a cor constante do material."""
    T = len(Pc)
    std = np.zeros((T, 3, 1)) if face_kind is None else np.repeat((face_kind == 1)[:, None, None], 3, 1).astype(float)
    attr = np.concatenate([Nc, th_c[..., None], h_c[..., None], std], -1)
    _, o, tid = raster_corners(Pc, attr, view, res * ss)
    cov = tid >= 0
    lin = np.zeros((res * ss, res * ss, 3))
    n = normalize(o[cov][:, :3])
    alb = albedo_procedural(o[cov][:, 3], o[cov][:, 4])
    if std_color is not None:
        alb = np.where(o[cov][:, 5:6] > 0.5, np.asarray(std_color, float), alb)
    lin[cov] = shade(alb, n, L)
    covf = downsample(cov.astype(float), ss)
    img = downsample(lin, ss)
    return to8(srgb_encode(img)), covf > 0.999


class Prims:
    """Lista de primitivas: dicts com pos/nrm/uv/joints/weights (T,3,…), texture uint8 ou color."""
    def __init__(self, prims):
        self.prims = prims
        self._mips = {}

    def mips(self, tex):
        k = id(tex)
        if k not in self._mips:
            lin = srgb_decode(tex[..., :3].astype(np.float64) / 255.0)   # decodifica ANTES de filtrar
            self._mips[k] = mip_chain(lin)
        return self._mips[k]


def render_prims(pr, view, res, L=KEY_LIGHT, skeleton=None, pose=None, morph=0.0, return_albedo=False, ss=1):
    if ss > 1:
        lin, cov = render_prims(pr, view, res * ss, L, skeleton, pose, morph, return_albedo="linear")
        covf = downsample(cov.astype(float), ss)
        return to8(srgb_encode(downsample(lin, ss))), covf > 0.999
    Ps, attrs = [], []
    for i, p in enumerate(pr.prims):
        Pc, Nc = pose_corners(p["pos"], p["nrm"], p["joints"], p["weights"], skeleton, pose,
                              p.get("morph_dpos"), morph) if (pose or morph) else (p["pos"], p["nrm"])
        T = len(Pc)
        attrs.append(np.concatenate([Nc, p["uv"], np.full((T, 3, 1), i, float)], -1))
        Ps.append(Pc)
    Pc = np.concatenate(Ps); A = np.concatenate(attrs)
    _, o, tid = raster_corners(Pc, A, view, res)
    cov = tid >= 0
    alb = np.zeros((res, res, 3))
    pid = np.round(o[..., 5]).astype(int)
    for i, p in enumerate(pr.prims):
        sel = cov & (pid == i)
        if not sel.any():
            continue
        if p.get("texture") is not None:
            mips = pr.mips(p["texture"])
            R = p["texture"].shape[0]
            lod = uv_lod(o[..., 3:5], cov & (pid == i), R)
            alb[sel] = sample_trilinear(mips, o[..., 3:5][sel], lod[sel])
        else:
            alb[sel] = np.asarray(p["color"], float)
    if return_albedo is True:
        return alb, cov
    lin = np.zeros_like(alb)
    lin[cov] = shade(alb[cov], normalize(o[..., :3][cov]), L)
    if return_albedo == "linear":
        return lin, cov
    return to8(srgb_encode(lin)), cov
