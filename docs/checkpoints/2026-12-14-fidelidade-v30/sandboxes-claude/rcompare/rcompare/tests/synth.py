"""Imagens de teste procedurais (nenhum asset): 'boneco' sombreado com alfa, vinco opcional."""
from __future__ import annotations

import numpy as np
import cv2

SHIFT = 4          # bits fracionários do cv2 (subpixel = 1/16 px)
F = 1 << SHIFT


def geometry(w, h, dx=0.0, dy=0.0):
    cx = w / 2 + dx
    g = {
        "head": ((cx, 0.20 * h + dy), 0.075 * h),
        "torso": ((cx, 0.43 * h + dy), (0.11 * h, 0.17 * h)),
        "hips": ((cx, 0.62 * h + dy), (0.12 * h, 0.07 * h)),
        "limbs": [((cx - 0.10 * h, 0.32 * h + dy), (cx - 0.20 * h, 0.55 * h + dy)),
                  ((cx + 0.10 * h, 0.32 * h + dy), (cx + 0.20 * h, 0.55 * h + dy)),
                  ((cx - 0.06 * h, 0.66 * h + dy), (cx - 0.09 * h, 0.95 * h + dy)),
                  ((cx + 0.06 * h, 0.66 * h + dy), (cx + 0.09 * h, 0.95 * h + dy))],
        "limb_w": 0.045 * h,
    }
    return g


def regions(w, h):
    """Retângulos nomeados (px) das partes, na pose de referência."""
    return {
        "rosto": {"rect": [w / 2 - 0.085 * h, 0.115 * h, 0.17 * h, 0.17 * h]},
        "tronco": {"rect": [w / 2 - 0.12 * h, 0.27 * h, 0.24 * h, 0.30 * h]},
        "quadril": {"rect": [w / 2 - 0.13 * h, 0.555 * h, 0.26 * h, 0.13 * h]},
    }


def _p(pt):
    return (int(round(pt[0] * F)), int(round(pt[1] * F)))


def coverage(w, h, dx=0.0, dy=0.0):
    g = geometry(w, h, dx, dy)
    m = np.zeros((h, w), np.uint8)
    for a, b in g["limbs"]:
        cv2.line(m, _p(a), _p(b), 255, int(round(g["limb_w"])), cv2.LINE_AA, SHIFT)
    c, r = g["head"]
    cv2.circle(m, _p(c), int(round(r * F)), 255, -1, cv2.LINE_AA, SHIFT)
    for k in ("torso", "hips"):
        c, ax = g[k]
        cv2.ellipse(m, _p(c), (int(ax[0] * F), int(ax[1] * F)), 0, 0, 360, 255, -1, cv2.LINE_AA, SHIFT)
    return m


_TEX = {}


def _texture(w, h):
    if (w, h) not in _TEX:
        rng = np.random.default_rng(1234)
        n = rng.random((h // 8 + 2, w // 8 + 2)).astype(np.float32)
        _TEX[(w, h)] = cv2.resize(n, (w, h), interpolation=cv2.INTER_CUBIC)[:h, :w]
    return _TEX[(w, h)]


def character(w=1920, h=1080, dx=0.0, dy=0.0, crease=None, bg=(0.18, 0.2, 0.24)):
    """Retorna RGBA uint8 (H,W,4) em ordem BGRA para cv2.imwrite.

    crease: dict(x, y, length, width, angle_deg, darken) em px absolutos.
    """
    a = coverage(w, h, dx, dy).astype(np.float32) / 255.0
    # sombreamento 'domo' via transformada de distância da silhueta
    dist = cv2.distanceTransform((a > 0.5).astype(np.uint8), cv2.DIST_L2, 5)
    dome = np.sqrt(np.clip(dist / (0.06 * h), 0, 1))
    tex = np.roll(_texture(w, h), (int(round(dy)), int(round(dx))), axis=(0, 1))
    base = np.array([0.80, 0.55, 0.42], np.float32)  # tom de pele (RGB)
    shade = (0.35 + 0.65 * dome) * (0.9 + 0.2 * tex)
    rgb = base * shade[..., None]
    if crease:
        cm = np.zeros((h, w), np.uint8)
        ang = np.deg2rad(crease.get("angle_deg", 20))
        L = crease["length"] / 2
        p0 = (crease["x"] - L * np.cos(ang), crease["y"] - L * np.sin(ang))
        p1 = (crease["x"] + L * np.cos(ang), crease["y"] + L * np.sin(ang))
        cv2.line(cm, _p(p0), _p(p1), 255, int(crease.get("width", 2)), cv2.LINE_AA, SHIFT)
        k = 1.0 - (1.0 - crease.get("darken", 0.55)) * (cm.astype(np.float32) / 255.0)
        rgb = rgb * k[..., None]
    out = rgb * a[..., None] + np.asarray(bg, np.float32) * (1 - a[..., None])
    bgra = np.dstack([out[..., ::-1], a])
    return (np.clip(bgra, 0, 1) * 255 + 0.5).astype(np.uint8)


def rect_mask_image(w, h, x, y, rw, rh):
    img = np.zeros((h, w, 4), np.uint8)
    img[..., :3] = 40
    img[y:y + rh, x:x + rw] = (200, 180, 160, 255)
    img[..., 3] = np.where(img[..., 3] == 255, 255, 0)
    return img


def circle_image(w, h, cx, cy, r):
    m = np.zeros((h, w), np.uint8)
    cv2.circle(m, _p((cx, cy)), int(round(r * F)), 255, -1, cv2.LINE_AA, SHIFT)
    img = np.zeros((h, w, 4), np.uint8)
    img[..., :3] = (200, 180, 160)
    img[..., 3] = m
    return img
