"""Figura procedural genérica (elipsoides) + defeitos plantados.
Espelho exato de godot/tools/refcompare/refcompare_figure.gd. Nenhum asset externo."""
import math
import numpy as np

W, H = 240, 480
CX, CY = 120.0, 240.0

# rótulos semânticos (E/D = esquerda/direita DA PERSONAGEM)
LABELS = {
    0: "fundo", 1: "cabeca", 2: "cabelo", 3: "peito_E", 4: "peito_D", 5: "barriga",
    6: "nadega_E", 7: "nadega_D", 8: "coxa_E", 9: "coxa_D", 10: "braco_E", 11: "braco_D",
    12: "outros",
}
PAIRS = {3: 4, 4: 3, 6: 7, 7: 6, 8: 9, 9: 8, 10: 11, 11: 10}
LIGHT = np.array([-0.35, -0.45, 0.82])
LIGHT = LIGHT / np.linalg.norm(LIGHT)
SKIN, HAIR = 0.85, 0.45


def base_body():
    """Vista frontal canônica. Esquerda da personagem = x > 120 na imagem."""
    P = []

    def e(label, x, y, z, rx, ry, rz, ang=0.0, alb=SKIN, mirror=False):
        P.append(dict(label=label, c=[x, y, z], r=[rx, ry, rz], ang=ang, alb=alb))
        if mirror:
            ml = {4: 3, 7: 6, 9: 8, 11: 10}.get(label, label)
            P.append(dict(label=ml, c=[240.0 - x, y, z], r=[rx, ry, rz], ang=-ang, alb=alb))

    e(2, 120, 56, -8, 34, 40, 30, alb=HAIR)
    e(2, 120, 112, -22, 28, 46, 10, alb=HAIR)
    e(1, 120, 64, 0, 29, 37, 29)
    e(12, 120, 106, 0, 13, 20, 12)
    e(12, 120, 166, 0, 46, 56, 26)
    e(12, 76, 130, 0, 17, 15, 15, mirror=True)          # ombros
    e(4, 101, 162, 18, 20, 18, 15, mirror=True)         # peito D / E
    e(5, 120, 226, 6, 40, 38, 24)
    e(12, 120, 268, 0, 48, 32, 28)                      # quadril
    e(7, 99, 282, -20, 26, 26, 20, mirror=True)         # nádega D / E
    e(9, 101, 340, 0, 22, 58, 22, ang=3.0, mirror=True)  # coxa D / E
    e(12, 104, 420, 0, 14, 46, 14, ang=1.0, mirror=True)  # canelas
    e(11, 62, 178, 0, 11, 46, 11, ang=9.0, mirror=True)   # braço D / E (superior)
    e(11, 50, 258, 0, 9, 42, 9, ang=5.0, mirror=True)     # antebraço
    return P


def view_transform(P, view):
    if view == "frente":
        return [dict(p, c=list(p["c"]), r=list(p["r"])) for p in P]
    out = []
    for p in P:  # costas: espelha x e inverte z (rótulos anatômicos ficam corretos)
        q = dict(p, c=[240.0 - p["c"][0], p["c"][1], -p["c"][2]], r=list(p["r"]), ang=-p["ang"])
        out.append(q)
    return out


def apply_defects(P, defects):
    """Retorna (primitivas, vincos, entalhes). Defeitos em coordenadas da vista FRONTAL canônica."""
    P = [dict(p, c=list(p["c"]), r=list(p["r"])) for p in P]
    vincos, carves = [], []
    for d in defects:
        k = d["kind"]
        if k in ("massa", "massa+"):  # escala raios da(s) primitiva(s) do rótulo
            for p in P:
                if p["label"] == d["label"]:
                    p["r"] = [p["r"][0] * d["sx"], p["r"][1] * d["sy"], p["r"][2] * d["sz"]]
        elif k == "desloca":
            for p in P:
                if p["label"] == d["label"]:
                    p["c"] = [p["c"][0] + d["dx"], p["c"][1] + d["dy"], p["c"][2] + d.get("dz", 0.0)]
        elif k == "farpa":  # primitiva fina saindo da silhueta
            L, base, ang = d["length"], d["base"], d["ang"]
            a = math.radians(ang)
            # centro: ponto de ancoragem + metade do comprimento na direção
            cx = d["x"] + math.cos(a) * L * 0.5
            cy = d["y"] + math.sin(a) * L * 0.5
            P.append(dict(label=d["label"], c=[cx, cy, d.get("z", 30.0)], r=[L * 0.5 + 1.0, base * 0.5, base * 0.5],
                          ang=ang, alb=d.get("alb", SKIN)))
        elif k == "vinco":
            vincos.append(dict(label=d["label"], a=[d["x0"], d["y0"]], b=[d["x1"], d["y1"]],
                               sigma=d.get("sigma", 1.2), depth=d.get("depth", 0.35)))
        elif k == "dobra":  # entalhe estreito + vinco curto a partir da ponta
            a = math.radians(d["ang"])  # direção para DENTRO
            dep, wid = d["depth"], d["width"]
            cx = d["x"] + math.cos(a) * dep * 0.5
            cy = d["y"] + math.sin(a) * dep * 0.5
            carves.append(dict(label=d["label"], c=[cx, cy], r=[dep * 0.5 + 1.0, wid * 0.5], ang=d["ang"]))
            tipx, tipy = d["x"] + math.cos(a) * dep, d["y"] + math.sin(a) * dep
            vincos.append(dict(label=d["label"], a=[tipx, tipy],
                               b=[tipx + math.cos(a) * dep * 2.0, tipy + math.sin(a) * dep * 2.0],
                               sigma=1.0, depth=0.30))
    return P, vincos, carves


def _ellipse_cov(px, py, c, rx, ry, ang_deg, s):
    a = math.radians(ang_deg)
    ca, sa = math.cos(a), math.sin(a)
    dx, dy = px - c[0], py - c[1]
    u = ca * dx + sa * dy
    v = -sa * dx + ca * dy
    q = (u / rx) ** 2 + (v / ry) ** 2
    f = np.sqrt(q)
    g = np.sqrt((u / rx ** 2) ** 2 + (v / ry ** 2) ** 2) / np.maximum(f, 1e-6)
    sd = (f - 1.0) / np.maximum(g, 1e-6) * s
    return np.clip(0.5 - sd, 0.0, 1.0), u, v, q


def _seg_dist(px, py, a, b):
    ax, ay = a
    bx, by = b
    vx, vy = bx - ax, by - ay
    L2 = vx * vx + vy * vy
    t = np.clip(((px - ax) * vx + (py - ay) * vy) / max(L2, 1e-9), 0.0, 1.0)
    return np.hypot(px - (ax + t * vx), py - (ay + t * vy))


def render(view="frente", defects=(), cam=(0.0, 0.0, 1.0, 0.0)):
    """Renderiza Y premultiplicado (float), alfa e rótulos. cam=(tx,ty,s,theta_deg):
    ponto canônico p vai para P = s R(theta)(p - c) + c + t."""
    tx, ty, s, th = cam
    P, vincos, carves = apply_defects(base_body(), defects)
    P = view_transform(P, view)
    if view == "costas":
        vincos = [dict(v, a=[240.0 - v["a"][0], v["a"][1]], b=[240.0 - v["b"][0], v["b"][1]]) for v in vincos]
        carves = [dict(k, c=[240.0 - k["c"][0], k["c"][1]], ang=180.0 - k["ang"]) for k in carves]
    jj, ii = np.mgrid[0:H, 0:W].astype(np.float64)
    X, Y = ii + 0.5, jj + 0.5
    t = math.radians(th)
    ct, st = math.cos(t), math.sin(t)
    dx, dy = X - CX - tx, Y - CY - ty
    px = (ct * dx + st * dy) / s + CX      # R(-theta)
    py = (-st * dx + ct * dy) / s + CY
    n = len(P)
    Z = np.full((n, H, W), -1e9)
    COV = np.zeros((n, H, W))
    SH = np.zeros((n, H, W))
    LB = np.zeros(n, dtype=np.int32)
    for k, p in enumerate(P):
        rx, ry, rz = p["r"]
        cov, u, v, q = _ellipse_cov(px, py, p["c"], rx, ry, p["ang"], s)
        for cv in carves:
            if cv["label"] == p["label"]:
                cc, _, _, _ = _ellipse_cov(px, py, cv["c"], cv["r"][0], cv["r"][1], cv["ang"], s)
                cov = cov * (1.0 - cc)
        m = cov > 0.0
        qc = np.minimum(q, 1.0)
        w = np.sqrt(1.0 - qc)
        z = p["c"][2] + rz * w
        a = math.radians(p["ang"])
        ca, sa = math.cos(a), math.sin(a)
        nu, nv, nz = u / rx ** 2, v / ry ** 2, w / rz
        nx = ca * nu - sa * nv
        ny = sa * nu + ca * nv
        nl = np.sqrt(nx * nx + ny * ny + nz * nz) + 1e-9
        lam = np.maximum(0.0, (nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]) / nl)
        sh = p["alb"] * (0.25 + 0.75 * lam)
        for vc in vincos:
            # o vinco é marcado na superfície frontal: só aparece na vista frontal
            if vc["label"] == p["label"] and view == "frente":
                d = _seg_dist(px, py, vc["a"], vc["b"])
                sh = sh * (1.0 - vc["depth"] * np.exp(-d * d / (2.0 * vc["sigma"] ** 2)))
        Z[k][m] = z[m]
        COV[k] = cov
        SH[k] = sh
        LB[k] = p["label"]
    order = np.argsort(-Z, axis=0, kind="stable")
    acc = np.zeros((H, W))
    col = np.zeros((H, W))
    wl = np.zeros((13, H, W))
    for r in range(n):
        idx = order[r]
        cov = np.take_along_axis(COV, idx[None], 0)[0]
        sh = np.take_along_axis(SH, idx[None], 0)[0]
        lab = LB[idx]
        a = cov * (1.0 - acc)
        col += a * sh
        acc += a
        for L in range(1, 13):
            wl[L] += np.where(lab == L, a, 0.0)
    labels = np.argmax(wl, axis=0).astype(np.int32)
    labels[acc < 0.5] = 0
    return col, acc, labels
