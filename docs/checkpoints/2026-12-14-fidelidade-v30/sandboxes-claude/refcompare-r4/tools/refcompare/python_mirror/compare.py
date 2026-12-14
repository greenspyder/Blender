"""Comparador de referência — espelho Python de godot/tools/refcompare/refcompare_core.gd.
Entradas por vista: Y premultiplicado + alfa + rótulos (referência), Y + alfa (+ rótulos opcionais) (candidata)."""
import math
import numpy as np
from scipy import ndimage as ndi
from figure import LABELS, PAIRS

TAU_VIS = 0.04        # erro local visível (pré-declarado)
TAU_SIL = 1.5         # px de silhueta visível (pré-declarado)
BODY_MM = 1650.0      # altura do corpo declarada para conversão px -> mm
GROW = 12             # px de crescimento dos rótulos para fora da silhueta
# regras de tipo (ajustáveis só no DEV)
NARROW_MIN_LEN = 2.5
NARROW_RATIO = 1.5
REGION_GATE = 0.03
ELONG_VINCO = 3.0
MIN_WIDTH = 1.0      # v4 (S1): invasão estreita exige largura média >= 1 px (fita de oclusão não é farpa)
CURV_SPIKE = 1.0
FRAME_MARGIN = 2.0   # px: a menos disso da borda da candidata = fora do quadro (v3)
OUT_COST = 0.5       # custo de alinhamento de pixel fora do quadro, × α_R (v3)
GRAD_EDGE = 0.05     # degrau de luminância por px que conta como borda (faixa de tolerância)


# ---------------------------------------------------------------- utilidades
def bilinear(img, qx, qy):
    """Amostra img (H,W) com centros de pixel em (i+0.5); fora = 0."""
    H, W = img.shape
    fx, fy = qx - 0.5, qy - 0.5
    x0, y0 = np.floor(fx).astype(np.int64), np.floor(fy).astype(np.int64)
    ax, ay = fx - x0, fy - y0
    out = np.zeros(np.shape(qx))
    for dy, wy in ((0, 1 - ay), (1, ay)):
        for dx, wx in ((0, 1 - ax), (1, ax)):
            xx, yy = x0 + dx, y0 + dy
            ok = (xx >= 0) & (xx < W) & (yy >= 0) & (yy < H)
            v = np.zeros(np.shape(qx))
            v[ok] = img[yy[ok], xx[ok]]
            out += wx * wy * v
    return out


def nearest(img, qx, qy):
    H, W = img.shape
    xx, yy = np.floor(qx).astype(np.int64), np.floor(qy).astype(np.int64)
    ok = (xx >= 0) & (xx < W) & (yy >= 0) & (yy < H)
    out = np.zeros(np.shape(qx), dtype=img.dtype)
    out[ok] = img[yy[ok], xx[ok]]
    return out


def moments(a):
    H, W = a.shape
    jj, ii = np.mgrid[0:H, 0:W]
    X, Y = ii + 0.5, jj + 0.5
    m = a.sum()
    cx, cy = (a * X).sum() / m, (a * Y).sum() / m
    mxx = (a * (X - cx) ** 2).sum() / m
    myy = (a * (Y - cy) ** 2).sum() / m
    mxy = (a * (X - cx) * (Y - cy)).sum() / m
    phi = 0.5 * math.atan2(2 * mxy, mxx - myy)
    return m, cx, cy, phi


def box(img, r):
    k = 2 * r + 1
    return ndi.uniform_filter(img, size=k, mode="constant", cval=0.0)


def dilate(mask, r):
    return ndi.binary_dilation(mask, structure=np.ones((2 * r + 1, 2 * r + 1), bool))


# ---------------------------------------------------------------- alinhamento
def _map(params, mref, PX, PY):
    tx, ty, ls, th = params
    s = math.exp(ls)
    c, sn = math.cos(math.radians(th)), math.sin(math.radians(th))
    dx, dy = PX - mref[0], PY - mref[1]
    return s * (c * dx - sn * dy) + mref[0] + tx, s * (sn * dx + c * dy) + mref[1] + ty


def align(aR, aC):
    """Similaridade (translação, escala, rotação) que leva a referência à candidata.
    Inicializa por momentos e refina minimizando a soma L1 |aR - aC∘T| (robusta a defeitos locais)."""
    H, W = aR.shape
    mR, cxR, cyR, phR = moments(aR)
    mC, cxC, cyC, phC = moments(aC)
    s0 = math.sqrt(mC / mR)
    dth = math.degrees(phC - phR)
    dth = (dth + 90.0) % 180.0 - 90.0
    params = [cxC - cxR, cyC - cyR, math.log(s0), dth]
    mref = (cxR, cyR)
    jj, ii = np.mgrid[0:H, 0:W]
    # estágio grosso: grade a cada 3 px na imagem toda
    g = (jj % 3 == 0) & (ii % 3 == 0)
    stages = []
    stages.append((ii[g] + 0.5, jj[g] + 0.5, aR[g], [4.0, 4.0, 0.02, 1.0], 0.25))
    edge = (aR > 0.01) & (aR < 0.99)
    band = dilate(edge, 8)
    stages.append((ii[band] + 0.5, jj[band] + 0.5, aR[band], [0.5, 0.5, 0.004, 0.2], 0.01))
    evals = 0
    for PX, PY, ref, steps, stop in stages:
        def cost(p):
            qx, qy = _map(p, mref, PX, PY)
            ins = inside_frame(qx, qy, W, H)
            return np.where(ins, np.abs(ref - bilinear(aC, qx, qy)), OUT_COST * ref).sum()
        best = cost(params); evals += 1
        steps = list(steps)
        while steps[0] >= stop:
            improved = False
            for k in range(4):
                for sgn in (1.0, -1.0):
                    trial = list(params)
                    trial[k] += sgn * steps[k]
                    c = cost(trial); evals += 1
                    if c < best - 1e-9:
                        best, params, improved = c, trial, True
                        break
            if not improved:
                steps = [x * 0.5 for x in steps]
    # resíduo: soma |Δα| na faixa / perímetro de referência (px equivalentes)
    PX, PY = ii[band] + 0.5, jj[band] + 0.5
    qx, qy = _map(params, mref, PX, PY)
    ins = inside_frame(qx, qy, W, H)
    l1 = (np.abs(aR[band] - bilinear(aC, qx, qy)) * ins).sum()
    perim = (edge[band] & ins).sum()
    return dict(params=params, mref=mref, residual_px=float(l1 / max(perim, 1)), evals=evals)


def inside_frame(qx, qy, W, H, m=FRAME_MARGIN):
    return (qx >= m) & (qx <= W - m) & (qy >= m) & (qy <= H - m)


def frame_mask(al, H, W):
    jj, ii = np.mgrid[0:H, 0:W]
    qx, qy = _map(al["params"], al["mref"], ii + 0.5, jj + 0.5)
    return inside_frame(qx, qy, W, H)


def to_camera(al):
    """Converte para a convenção da câmera do gerador: Q = s R (P - c) + c + t, c = centro da tela."""
    tx, ty, ls, th = al["params"]
    s = math.exp(ls)
    c, sn = math.cos(math.radians(th)), math.sin(math.radians(th))
    mx, my = al["mref"]
    CX, CY = 120.0, 240.0
    # Q = sR(P - m) + m + t' = sR(P - c) + c + t  =>  t = m + t' - c - sR(m - c)
    rx, ry = s * (c * (mx - CX) - sn * (my - CY)), s * (sn * (mx - CX) + c * (my - CY))
    return (mx + tx - CX - rx, my + ty - CY - ry, s, th)


def warp(al, img, H, W, mode="bilinear"):
    jj, ii = np.mgrid[0:H, 0:W]
    qx, qy = _map(al["params"], al["mref"], ii + 0.5, jj + 0.5)
    return bilinear(img, qx, qy) if mode == "bilinear" else nearest(img, qx, qy)


# ---------------------------------------------------------------- mapas
def error_map(YR, aR, YC, aC):
    e = np.abs(YR - YC)
    band = ((aR > 0.02) & (aR < 0.98)) | ((aC > 0.02) & (aC < 0.98))
    band = band | (grad_mag(YR) > GRAD_EDGE) | (grad_mag(YC) > GRAD_EDGE)
    band = dilate(band, 1)
    # tolerância simétrica por intervalo: erro = distância de C(p) ao intervalo [mín, máx] de R na 3x3
    # (e vice-versa). Um valor intermediário de AA/reamostragem entre vizinhos não conta como erro.
    Hh, Ww = YR.shape
    pR = np.pad(YR, 1, mode="edge")
    pC = np.pad(YC, 1, mode="edge")
    loR = np.full(YR.shape, np.inf); hiR = np.full(YR.shape, -np.inf)
    loC = np.full(YR.shape, np.inf); hiC = np.full(YR.shape, -np.inf)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            sR = pR[1 + dy:1 + dy + Hh, 1 + dx:1 + dx + Ww]
            sC = pC[1 + dy:1 + dy + Hh, 1 + dx:1 + dx + Ww]
            loR = np.minimum(loR, sR); hiR = np.maximum(hiR, sR)
            loC = np.minimum(loC, sC); hiC = np.maximum(hiC, sC)
    e1 = np.maximum(0.0, np.maximum(loR - YC, YC - hiR))
    e2 = np.maximum(0.0, np.maximum(loC - YR, YR - hiC))
    et = np.maximum(e1, e2)
    e = np.where(band, et, e)
    return e, box(e, 2)


def grad_mag(Y):
    """Maior diferença central (|Y[x+1]-Y[x-1]|/2, idem em y) — degrau de oclusão/AA, não sombreamento suave."""
    p = np.pad(Y, 1, mode="edge")
    gx = np.abs(p[1:-1, 2:] - p[1:-1, :-2]) * 0.5
    gy = np.abs(p[2:, 1:-1] - p[:-2, 1:-1]) * 0.5
    return np.maximum(gx, gy)


def grow_labels(lab, steps=GROW):
    """Crescimento determinístico (ordem: esq, dir, cima, baixo) — igual no GDScript."""
    g = lab.copy()
    for _ in range(steps):
        prev = g.copy()
        for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            sh = np.zeros_like(prev)
            # vizinho em (x+dx, y+dy)
            ys = slice(max(0, dy), prev.shape[0] + min(0, dy))
            yd = slice(max(0, -dy), prev.shape[0] + min(0, -dy))
            xs = slice(max(0, dx), prev.shape[1] + min(0, dx))
            xd = slice(max(0, -dx), prev.shape[1] + min(0, -dx))
            sh[yd, xd] = prev[ys, xs]
            fill = (g == 0) & (sh > 0)
            g[fill] = sh[fill]
    return g


def region_stats(labR, labC):
    st = {}
    for L in range(1, 13):
        mR, mC = labR == L, labC == L
        AR, AC = int(mR.sum()), int(mC.sum())
        if AR == 0:
            continue
        yy, xx = np.nonzero(mR)
        cR = (xx.mean() + 0.5, yy.mean() + 0.5)
        if AC > 0:
            yy, xx = np.nonzero(mC)
            cC = (xx.mean() + 0.5, yy.mean() + 0.5)
        else:
            cC = cR
        req = math.sqrt(AR / math.pi)
        dA = (AC - AR) / AR
        dcx, dcy = cC[0] - cR[0], cC[1] - cR[1]
        st[L] = dict(AR=AR, AC=AC, dA=dA, dcx=dcx, dcy=dcy, cR=cR, cC=cC,
                     size_score=abs(dA) / 2.0, shift_score=math.hypot(dcx, dcy) / req)
    for L, s in st.items():
        o = PAIRS.get(L)
        if o in st:
            sepR = abs(st[o]["cR"][0] - s["cR"][0])
            sepC = abs(st[o]["cC"][0] - s["cC"][0])
            s["dsep"] = sepC - sepR
            # separação da própria região: componente x do deslocamento para longe do par
            away = 1.0 if s["cR"][0] > st[o]["cR"][0] else -1.0
            s["dsep_self"] = s["dcx"] * away
        else:
            s["dsep"] = 0.0
            s["dsep_self"] = 0.0
    return st


def direction_text(s):
    out = []
    if s["size_score"] >= REGION_GATE:
        out.append("maior" if s["dA"] > 0 else "menor")
    if s["shift_score"] >= REGION_GATE:
        if abs(s["dcy"]) >= 0.5:
            out.append("mais baixo" if s["dcy"] > 0 else "mais alto")
        if abs(s.get("dsep_self", 0.0)) >= 0.5 and s.get("dsep_self") is not None:
            out.append("mais separado" if s["dsep_self"] > 0 else "mais junto")
    return out


# ---------------------------------------------------------------- silhueta
def edge_samples(aR, aC, labG):
    """Varredura por linha (bordas ~verticais) e por coluna (~horizontais), subpixel em alfa = 0,5."""
    samples = []
    gy, gx = np.gradient(aR)
    for axis in ("row", "col"):
        R = aR if axis == "row" else aR.T
        C = aC if axis == "row" else aC.T
        GA = np.abs(gx) if axis == "row" else np.abs(gy).T
        GB = np.abs(gy) if axis == "row" else np.abs(gx).T
        LG = labG if axis == "row" else labG.T
        for j in range(R.shape[0]):
            def edges(v):
                out = []
                for i in range(len(v) - 1):
                    a0, a1 = v[i], v[i + 1]
                    if (a0 < 0.5) != (a1 < 0.5):
                        pos = i + 0.5 + (0.5 - a0) / (a1 - a0)
                        out.append((pos, 1 if a1 > a0 else -1, i))
                return out
            eR, eC = edges(R[j]), edges(C[j])
            usedC = set()
            for pos, pol, i in eR:
                ip = i if pol < 0 else i + 1      # pixel do lado de dentro
                io = i + 1 if pol < 0 else i
                if GA[j, ip] + GA[j, io] < GB[j, ip] + GB[j, io]:
                    continue                      # borda mais transversal: fica para a outra varredura
                best, bk = None, -1
                for k, (pc, plc, _) in enumerate(eC):
                    if plc == pol and abs(pc - pos) <= 20 and (best is None or abs(pc - pos) < abs(best - pos)):
                        best, bk = pc, k
                lab = int(LG[j, ip])
                x, y = (pos, j + 0.5) if axis == "row" else (j + 0.5, pos)
                if best is None:
                    samples.append(dict(axis=axis, x=x, y=y, pol=pol, d=None, label=lab))
                    continue
                usedC.add(bk)
                d = (pos - best) if pol > 0 else (best - pos)   # + = candidata para fora
                samples.append(dict(axis=axis, x=x, y=y, pol=pol, d=d, label=lab))
    return samples


def link_curvature(samples):
    """d''(t) ao longo da borda, ligando amostras em linhas/colunas vizinhas (mesma polaridade, |Δ| ≤ 2 px)."""
    idx = {}
    for k, s in enumerate(samples):
        if s["d"] is None:
            continue
        key = (s["axis"], int(math.floor(s["y"] if s["axis"] == "row" else s["x"])), s["pol"])
        idx.setdefault(key, []).append(k)
    for k, s in enumerate(samples):
        s["curv"] = 0.0
        if s["d"] is None:
            continue
        along = s["y"] if s["axis"] == "row" else s["x"]
        across = s["x"] if s["axis"] == "row" else s["y"]
        nb = []
        for o in (-1, 1):
            cand = idx.get((s["axis"], int(math.floor(along)) + o, s["pol"]), [])
            best = None
            for m in cand:
                t = samples[m]
                ac = t["x"] if t["axis"] == "row" else t["y"]
                if abs(ac - across) <= 2.0 and (best is None or abs(ac - across) < best[0]):
                    best = (abs(ac - across), t["d"])
            nb.append(best[1] if best else None)
        if nb[0] is not None and nb[1] is not None:
            s["curv"] = nb[0] - 2 * s["d"] + nb[1]
    return samples


def height_profile(samples, body_top, body_bot, mm_per_px):
    prof = {}
    for s in samples:
        if s["axis"] != "row" or s["d"] is None:
            continue
        y = int(math.floor(s["y"]))
        p = prof.setdefault(y, dict(y=y, left=None, right=None, left_x=1e9, right_x=-1e9))
        if s["pol"] > 0 and s["x"] < p["left_x"]:
            p["left_x"], p["left"] = s["x"], s["d"]
        if s["pol"] < 0 and s["x"] > p["right_x"]:
            p["right_x"], p["right"] = s["x"], s["d"]
    rows = []
    for y in sorted(prof):
        p = prof[y]
        h = (body_bot - (y + 0.5)) * mm_per_px
        rows.append(dict(y=y, altura_mm=round(h, 1),
                         esq_px=None if p["left"] is None else round(p["left"], 3),
                         dir_px=None if p["right"] is None else round(p["right"], 3)))
    return rows


def sil_segments(samples, mm_per_px):
    """Trechos contínuos (ao longo da borda) fora/dentro de τ_sil."""
    segs = []
    groups = {}
    for s in samples:
        if s["d"] is None or abs(s["d"]) <= TAU_SIL:
            continue
        sign = "fora" if s["d"] > 0 else "dentro"
        groups.setdefault((s["axis"], s["pol"], sign, s["label"]), []).append(s)
    for (axis, pol, sign, lab), L in groups.items():
        L.sort(key=lambda t: (t["y"] if axis == "row" else t["x"]))
        cur = [L[0]]
        for t in L[1:]:
            pa = cur[-1]
            along_gap = (t["y"] - pa["y"]) if axis == "row" else (t["x"] - pa["x"])
            across_gap = abs((t["x"] - pa["x"]) if axis == "row" else (t["y"] - pa["y"]))
            if along_gap <= 1.5 and across_gap <= 3.0:
                cur.append(t)
            else:
                segs.append((axis, sign, lab, cur)); cur = [t]
        segs.append((axis, sign, lab, cur))
    out = []
    for axis, sign, lab, cur in segs:
        mx = max(abs(t["d"]) for t in cur)
        out.append(dict(regiao=LABELS[lab], lado=sign, eixo="altura" if axis == "row" else "largura",
                        de=round(min(t["y"] if axis == "row" else t["x"] for t in cur), 1),
                        ate=round(max(t["y"] if axis == "row" else t["x"] for t in cur), 1),
                        max_px=round(mx, 2), max_mm=round(mx * mm_per_px, 1),
                        pico_curvatura=round(max(abs(t.get("curv", 0.0)) for t in cur), 2)))
    out.sort(key=lambda d: -d["max_px"])
    return out


# ---------------------------------------------------------------- análise de uma vista
def analyze_view(YR, aR, labR, YC, aC, labC=None):
    H, W = YR.shape
    al = align(aR, aC)
    YCw = warp(al, YC, H, W)
    aCw = warp(al, aC, H, W)
    labCw = warp(al, labC, H, W, "nearest") if labC is not None else None
    e, ew = error_map(YR, aR, YCw, aCw)
    inframe = frame_mask(al, H, W)
    e = np.where(inframe, e, 0.0)
    ew = np.where(inframe, box(e, 2), 0.0)
    labG = grow_labels(labR)
    out_body = (aR >= 0.5) & ~inframe
    fora = dict(px=int(out_body.sum()),
                regioes={LABELS[int(L)]: int((labR[out_body] == L).sum()) for L in np.unique(labR[out_body]) if L > 0})
    ys = np.nonzero((aR > 0.5).any(axis=1))[0]
    body_top, body_bot = float(ys.min()), float(ys.max() + 1)
    mm_per_px = BODY_MM / (body_bot - body_top)
    samples = [s for s in edge_samples(aR, aCw, labG)
               if inframe[min(int(s["y"]), H - 1), min(int(s["x"]), W - 1)]]
    samples = link_curvature(samples)
    stats = region_stats(np.where(inframe, labR, 0), np.where(inframe, labCw, 0)) if labCw is not None else {}
    # EDT de referência (dentro/fora), exata
    fgR = aR >= 0.5
    dist_out = ndi.distance_transform_edt(~fgR)   # distância até o corpo, para pixels fora
    dist_in = ndi.distance_transform_edt(fgR)     # distância até o fundo, para pixels dentro
    vis = ew > TAU_VIS
    cc, n = ndi.label(vis, structure=np.ones((3, 3), int))
    blobs = []
    edt_cache = {}
    for b in range(1, n + 1):
        m = cc == b
        blobs.append(blob_features(m, ew, e, YR, YCw, aR, aCw, labG, samples, stats, dist_out, dist_in, labR, labCw, edt_cache))
    # tabela por região
    regions = []
    for L in range(1, 13):
        zone = labG == L
        if not zone.any():
            continue
        r = dict(regiao=LABELS[L], erro_local_max=round(float(ew[zone].max()), 4),
                 area_afetada_px=int((vis & zone).sum()))
        if L in stats:
            s = stats[L]
            r.update(dA_rel=round(s["dA"], 4), dcy_px=round(s["dcy"], 2), dsep_px=round(s.get("dsep_self", 0.0), 2),
                     direcao=direction_text(s))
        regions.append(r)
    return dict(align=al, camera_est=to_camera(al), fora_do_quadro=fora, ew=ew, e=e, vis=vis, blobs=blobs, regions=regions,
                samples=samples, mm_per_px=mm_per_px,
                profile=height_profile(samples, body_top, body_bot, mm_per_px),
                segments=sil_segments(samples, mm_per_px), ew_max=float(ew.max()), YCw=YCw, aCw=aCw)


def blob_features(m, ew, e_raw, YR, YC, aR, aC, labG, samples, stats, dist_out, dist_in, labR=None, labC=None, edt_cache=None):
    yy, xx = np.nonzero(m)
    area = len(yy)
    mass = float(ew[m].sum())
    peak = float(ew[m].max())
    labs = labG[m]
    labs = labs[labs > 0]
    region = int(np.bincount(labs, minlength=13).argmax()) if len(labs) else 0
    if labC is not None:
        region = invading_region(m, labR, labC, edt_cache, region)
    if labC is not None and region > 0:
        # massa a mais / a menos medida no espaço de rótulos (pega também bordas internas, ex. sobre o cabelo)
        d_out, d_in = region_edt(labR, region, edt_cache)
        out_m = m & (labC == region) & (labR != region)
        in_m = m & (labR == region) & (labC != region)
    else:
        d_out, d_in = dist_out, dist_in
        out_m = m & (aC - aR > 0.25)
        in_m = m & (aR - aC > 0.25)
    A_out, A_in = int(out_m.sum()), int(in_m.sum())
    P_out = float(d_out[out_m].max()) if A_out else 0.0
    P_in = float(d_in[in_m].max()) if A_in else 0.0
    w_out = A_out / max(P_out, 1e-6) if A_out else 0.0
    w_in = A_in / max(P_in, 1e-6) if A_in else 0.0
    interior = float(((aR[m] > 0.98) & (aC[m] > 0.98)).mean())
    elong = weighted_elongation(m, e_raw)
    md = dilate(m, 2)
    curv = 0.0
    sil_out = sil_in = 0.0
    for s in samples:
        if s["d"] is None:
            continue
        xi, yi = int(s["x"]), int(s["y"])
        if 0 <= yi < m.shape[0] and 0 <= xi < m.shape[1] and md[yi, xi]:
            curv = max(curv, abs(s["curv"]))
            sil_out = max(sil_out, s["d"])
            sil_in = max(sil_in, -s["d"])
    dlum = float((YC[m] - YR[m]).mean())
    # v4: pixels do blob que mudaram de rótulo e quais regiões eles envolvem (para a regra de secundários)
    lab_changed, involve = 0, {}
    if labC is not None:
        ch = m & (labR != labC)
        lab_changed = int(ch.sum())
        if lab_changed:
            a_, b_ = labR[ch], labC[ch]
            for L in range(1, 13):
                k = int(((a_ == L) | (b_ == L)).sum())
                if k:
                    involve[L] = k
    f = dict(area=area, mass=mass, peak=peak, region=region, A_out=A_out, A_in=A_in, P_out=P_out, P_in=P_in,
             w_out=w_out, w_in=w_in, interior=interior, elong=elong, curv=curv, sil_out=sil_out, sil_in=sil_in,
             dlum=dlum, bbox=(int(xx.min()), int(yy.min()), int(xx.max()), int(yy.max())), mask=m,
             lab_changed=lab_changed, involve=involve)
    f["type"], f["type_conf"], f["why"] = classify(f, stats.get(region))
    f["det_conf"] = float(min(1.0, (peak / TAU_VIS - 1.0) / 1.0))
    return f


def region_edt(labR, L, edt_cache):
    if L not in edt_cache:
        rm = labR == L
        edt_cache[L] = (ndi.distance_transform_edt(~rm), ndi.distance_transform_edt(rm))
    return edt_cache[L]


def invading_region(m, labR, labC, edt_cache, default):
    """v2: se um rótulo ganhou pixels no blob numa invasão estreita (forma de farpa), o blob é dele."""
    gained = m & (labC != labR) & (labC > 0)
    best, bestP = default, -1.0
    for L in np.unique(labC[gained]):
        g = gained & (labC == L)
        A = int(g.sum())
        if (labR == L).sum() == 0:
            continue
        P = float(region_edt(labR, int(L), edt_cache)[0][g].max())
        if P >= NARROW_MIN_LEN and P >= NARROW_RATIO * (A / P) and A / P >= MIN_WIDTH and P > bestP:
            best, bestP = int(L), P
    return best


def weighted_elongation(m, e_raw):
    """Alongamento pelos momentos de 2ª ordem do erro BRUTO (sem a janela 5x5), pesado por e."""
    yy, xx = np.nonzero(m)
    w = e_raw[yy, xx]
    W = w.sum()
    if len(yy) < 3 or W <= 1e-9:
        return 1.0
    mx, my = (w * xx).sum() / W, (w * yy).sum() / W
    sxx = (w * (xx - mx) ** 2).sum() / W
    syy = (w * (yy - my) ** 2).sum() / W
    sxy = (w * (xx - mx) * (yy - my)).sum() / W
    tr, det = sxx + syy, sxx * syy - sxy * sxy
    disc = math.sqrt(max(tr * tr / 4 - det, 0.0))
    l1, l2 = tr / 2 + disc, tr / 2 - disc
    return math.sqrt(max(l1, 1e-9) / max(l2, 1e-2))


def classify(f, st):
    if f["P_out"] >= NARROW_MIN_LEN and f["P_out"] >= NARROW_RATIO * f["w_out"] and f["w_out"] >= MIN_WIDTH:
        return "farpa", _conf(f["P_out"] / max(NARROW_RATIO * f["w_out"], NARROW_MIN_LEN)), \
            f"saliência fina: {f['P_out']:.1f} px para fora, largura média {f['w_out']:.1f} px"
    if f["P_in"] >= NARROW_MIN_LEN and f["P_in"] >= NARROW_RATIO * f["w_in"] and f["w_in"] >= MIN_WIDTH:
        return "dobra", _conf(f["P_in"] / max(NARROW_RATIO * f["w_in"], NARROW_MIN_LEN)), \
            f"entalhe estreito: {f['P_in']:.1f} px para dentro, largura média {f['w_in']:.1f} px"
    if st is not None and max(st["size_score"], st["shift_score"]) >= REGION_GATE:
        if st["shift_score"] > st["size_score"]:
            return "massa_deslocada", _conf(st["shift_score"] / max(st["size_score"], REGION_GATE)), \
                f"centro da região deslocado ({st['dcx']:+.1f}, {st['dcy']:+.1f}) px, área {st['dA']*100:+.1f}%"
        t = "massa_maior" if st["dA"] > 0 else "massa_menor"
        return t, _conf(st["size_score"] / max(st["shift_score"], REGION_GATE)), \
            f"área visível da região {st['dA']*100:+.1f}%"
    if f["A_in"] > 2 * f["A_out"] and f["A_in"] >= 10:
        return "massa_menor", 0.5, "massa para dentro, ampla, sem mudança de região mensurável"
    if f["A_out"] > 2 * f["A_in"] and f["A_out"] >= 10:
        return "massa_maior", 0.5, "massa para fora, ampla, sem mudança de região mensurável"
    if f["A_out"] >= 10 and f["A_in"] >= 10:
        return "massa_deslocada", 0.4, "massa para dentro e para fora na mesma região"
    if f["interior"] >= 0.8 and f["elong"] >= ELONG_VINCO:
        return "vinco", _conf(f["elong"] / ELONG_VINCO), \
            f"linha interna alongada ({f['elong']:.1f}:1), {'mais escura' if f['dlum'] < 0 else 'mais clara'}"
    return "sombreamento", 0.3, "diferença de tom sem mudança de forma mensurável"


def _conf(margin):
    return float(max(0.0, min(1.0, (margin - 1.0) / 2.0 + 0.5)))
