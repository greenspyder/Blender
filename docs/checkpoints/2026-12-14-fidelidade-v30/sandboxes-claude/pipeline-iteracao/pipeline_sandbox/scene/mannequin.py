"""Manequim procedural sintético + renderizador ortográfico em CPU (numpy).

Serve de "motor" do sandbox: o mesmo pedido (cena, câmera, pose, resolução)
produz sempre os mesmos bytes. Nada aqui vem de projeto real.

Geometria: cápsulas (interseção analítica raio-cápsula, fórmula de I. Quilez)
e esferas (defeitos injetados). Câmera ortográfica => 1 px = tamanho fixo no mundo,
o que permite injetar defeitos com diâmetro conhecido em pixels.
"""
from __future__ import annotations

import math
import numpy as np
import cv2

WORLD_HEIGHT = 2.0          # metros cobertos pela altura da imagem
WORLD_CENTER_Y = 1.0
BG = np.array([0.18, 0.20, 0.24])
SKIN = np.array([0.86, 0.66, 0.52])
LIGHT = np.array([0.45, 0.75, 0.55]); LIGHT = LIGHT / np.linalg.norm(LIGHT)
BACKLIGHT = np.array([-0.35, 0.45, -0.8]); BACKLIGHT = BACKLIGHT / np.linalg.norm(BACKLIGHT)
AMBIENT = 0.28
SUPERSAMPLE = 2

POSES = {
    "tpose":  dict(arm_raise=88, arm_fwd=0,  elbow=0,  hip_flex=0,  knee=0,  arm_raise_r=None),
    "apose":  dict(arm_raise=45, arm_fwd=0,  elbow=10, hip_flex=0,  knee=0),
    "idle":   dict(arm_raise=8,  arm_fwd=10, elbow=20, hip_flex=5,  knee=6),
    "crouch": dict(arm_raise=20, arm_fwd=45, elbow=40, hip_flex=65, knee=110),
    "reach":  dict(arm_raise=15, arm_fwd=85, elbow=5,  hip_flex=10, knee=10),
}

VIEWS = {  # yaw em graus (0 = frente), elevação em graus
    "frente": (0.0, 5.0), "tres_quartos": (45.0, 5.0), "lado": (90.0, 5.0), "costas": (180.0, 5.0),
}


def _rot_x(v, deg):
    a = math.radians(deg); c, s = math.cos(a), math.sin(a)
    x, y, z = v
    return np.array([x, y * c - z * s, y * s + z * c])


def skeleton(pose: dict, segment_scale: dict | None = None):
    """Lista de primitivas: (nome, pa, pb, raio). Determinística."""
    p = dict(POSES["idle"]); p.update(pose or {})
    sc = segment_scale or {}
    prims = []

    def cap(name, a, b, r):
        prims.append((name, np.asarray(a, float), np.asarray(b, float), r * sc.get(name, 1.0)))

    pelvis = np.array([0.0, 1.0, 0.0]); chest = np.array([0.0, 1.45, 0.0])
    cap("tronco", pelvis, chest, 0.14)
    cap("pescoco", chest, chest + [0, 0.15, 0], 0.05)
    cap("cabeca", chest + [0, 0.24, 0.0], chest + [0, 0.30, 0.0], 0.105)
    cap("ombros", chest + [-0.19, -0.02, 0], chest + [0.19, -0.02, 0], 0.065)
    cap("quadril", pelvis + [-0.10, 0, 0], pelvis + [0.10, 0, 0], 0.09)
    for side, tag in ((1, "d"), (-1, "e")):
        sh = chest + [side * 0.21, -0.03, 0]
        raise_deg = p["arm_raise"]
        a = math.radians(raise_deg)
        up_dir = np.array([side * math.sin(a), -math.cos(a), 0.0])
        up_dir = _rot_x(up_dir, -p["arm_fwd"])           # para frente (+z)
        elbow = sh + up_dir * 0.30
        fo_dir = _rot_x(up_dir, -p["elbow"])
        hand = elbow + fo_dir * 0.28
        cap(f"braco_{tag}", sh, elbow, 0.05)
        cap(f"antebraco_{tag}", elbow, hand, 0.04)
        hip = pelvis + [side * 0.10, -0.02, 0]
        th_dir = _rot_x(np.array([0, -1.0, 0]), -p["hip_flex"])
        knee = hip + th_dir * 0.45
        sh_dir = _rot_x(th_dir, p["knee"])
        foot = knee + sh_dir * 0.43
        cap(f"coxa_{tag}", hip, knee, 0.07)
        cap(f"canela_{tag}", knee, foot, 0.055)
    return prims


def _camera_rays(yaw_deg, elev_deg, n, pan_px=(0.0, 0.0)):
    yaw, el = math.radians(yaw_deg), math.radians(elev_deg)
    fwd = -np.array([math.sin(yaw) * math.cos(el), math.sin(el), math.cos(yaw) * math.cos(el)])
    right = np.array([math.cos(yaw), 0.0, -math.sin(yaw)])
    up = np.cross(right, fwd); up /= np.linalg.norm(up)
    px = WORLD_HEIGHT / n
    coords = (np.arange(n) + 0.5) * px - WORLD_HEIGHT / 2
    u, v = np.meshgrid(coords, -coords)              # v positivo para cima
    center = np.array([0.0, WORLD_CENTER_Y, 0.0]) - fwd * 5.0
    out_px = WORLD_HEIGHT / (n / SUPERSAMPLE)          # pan em pixels da imagem final
    center = center + right * pan_px[0] * out_px + up * pan_px[1] * out_px
    ro = center + u[..., None] * right + v[..., None] * up
    return ro.reshape(-1, 3), fwd


def _cap_hit(ro, rd, pa, pb, r):
    ba = pb - pa; oa = ro - pa
    baba = ba @ ba; bard = ba @ rd
    baoa = oa @ ba; rdoa = oa @ rd; oaoa = np.einsum("ij,ij->i", oa, oa)
    a = baba - bard * bard
    b = baba * rdoa - baoa * bard
    c = baba * oaoa - baoa * baoa - r * r * baba
    h = b * b - a * c
    t = np.full(ro.shape[0], np.inf)
    ok = h >= 0
    if a > 1e-12:
        tb = (-b - np.sqrt(np.maximum(h, 0))) / a
        y = baoa + tb * bard
        body = ok & (y > 0) & (y < baba)
        t[body] = tb[body]
        rest = ok & ~body
    else:
        rest = np.ones_like(ok)
    if rest.any():
        # tampas esféricas
        yv = baoa + 0.0
        cap_c = np.where((yv <= baba * 0.5)[:, None], pa, pb)
        oc = ro - cap_c
        b2 = np.einsum("ij,j->i", oc, rd)
        c2 = np.einsum("ij,ij->i", oc, oc) - r * r
        h2 = b2 * b2 - c2
        hit2 = rest & (h2 > 0)
        t2 = -b2 - np.sqrt(np.maximum(h2, 0))
        t[hit2] = np.minimum(t[hit2], t2[hit2])
        # a outra tampa também pode ser a mais próxima
        cap_o = np.where((yv <= baba * 0.5)[:, None], pb, pa)
        oc = ro - cap_o
        b3 = np.einsum("ij,j->i", oc, rd)
        c3 = np.einsum("ij,ij->i", oc, oc) - r * r
        h3 = b3 * b3 - c3
        hit3 = rest & (h3 > 0)
        t3 = -b3 - np.sqrt(np.maximum(h3, 0))
        t[hit3] = np.minimum(t[hit3], t3[hit3])
    return t


def _cap_normal(p, pa, pb, r):
    ba = pb - pa; baba = max(ba @ ba, 1e-12)
    h = np.clip(((p - pa) @ ba) / baba, 0, 1)
    n = p - (pa + h[:, None] * ba)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)


def render(scene: dict, camera: dict, resolution: int = 256):
    """Renderiza. Retorna (rgb uint8 HxWx3, idpass uint8 HxW, nomes_por_id)."""
    n = resolution * SUPERSAMPLE
    yaw, el = camera.get("yaw", 0.0), camera.get("elev", 5.0)
    ro, rd = _camera_rays(yaw, el, n, tuple(camera.get("pan_px", (0.0, 0.0))))
    prims = skeleton(scene.get("pose", {}), scene.get("segment_scale"))
    for k, d in enumerate(scene.get("defects", [])):
        c = np.asarray(d["center"], float)
        prims.append((f"defeito_{k}", c, c, float(d["radius"])))
    tbest = np.full(ro.shape[0], np.inf); idb = np.zeros(ro.shape[0], np.int32)
    for i, (_, pa, pb, r) in enumerate(prims):
        t = _cap_hit(ro, rd, pa, pb, r)
        m = t < tbest
        tbest[m] = t[m]; idb[m] = i + 1
    hit = np.isfinite(tbest)
    col = np.tile(BG, (ro.shape[0], 1))
    if hit.any():
        p = ro[hit] + tbest[hit, None] * rd
        nrm = np.zeros_like(p)
        ids = idb[hit]
        for i, (_, pa, pb, r) in enumerate(prims):
            m = ids == i + 1
            if m.any():
                nrm[m] = _cap_normal(p[m], pa, pb, r)
        lam = np.clip(np.clip(nrm @ LIGHT, 0, 1) + 0.55 * np.clip(nrm @ BACKLIGHT, 0, 1), 0, 1)
        col[hit] = SKIN * (AMBIENT + (1 - AMBIENT) * lam)[:, None]
    img = (col.reshape(n, n, 3) * 255.0)
    img = cv2.resize(img.astype(np.float32), (resolution, resolution), interpolation=cv2.INTER_AREA)
    rgb = np.clip(np.rint(img), 0, 255).astype(np.uint8)
    idpass = idb.reshape(n, n)[::SUPERSAMPLE, ::SUPERSAMPLE].astype(np.uint8)
    names = {0: "fundo"}
    names.update({i + 1: prims[i][0] for i in range(len(prims))})
    return rgb, idpass, names


def pixel_size(resolution: int = 256) -> float:
    return WORLD_HEIGHT / resolution


def surface_point(scene: dict, prim_name: str, t: float, around_deg: float):
    """Ponto na superfície de uma cápsula do esqueleto (para injetar defeitos)."""
    for name, pa, pb, r in skeleton(scene.get("pose", {}), scene.get("segment_scale")):
        if name == prim_name:
            ba = pb - pa
            axis = ba / max(np.linalg.norm(ba), 1e-9)
            ref = np.array([0, 0, 1.0]) if abs(axis[2]) < 0.9 else np.array([1.0, 0, 0])
            u = np.cross(axis, ref); u /= np.linalg.norm(u)
            w = np.cross(axis, u)
            a = math.radians(around_deg)
            nrm = math.cos(a) * u + math.sin(a) * w
            return pa + t * ba + r * nrm, nrm
    raise KeyError(prim_name)
